# MicroPython PIO SPI-56 driver for tt_um_hust_apb_uart (RP2040 / RP2350).
# Validates register indices [0..15] prior to asserting spi_cs_n and enforces
# bounded non-blocking PIO FIFO transfers with guaranteed CS_n recovery.
import time

try:
    from machine import Pin
    import rp2
    _HAS_RP2 = True
except ImportError:  # Allow host-side unit testing on standard CPython
    Pin = None
    rp2 = None
    _HAS_RP2 = False


def _sleep_us(us: int) -> None:
    if hasattr(time, "sleep_us"):
        time.sleep_us(us)
    else:
        time.sleep(us * 1e-6)


def _ticks_ms() -> int:
    if hasattr(time, "ticks_ms"):
        return time.ticks_ms()
    return int(time.monotonic() * 1000)


def _ticks_us() -> int:
    if hasattr(time, "ticks_us"):
        return time.ticks_us()
    return int(time.perf_counter() * 1_000_000)


def _ticks_diff(t1: int, t0: int) -> int:
    if hasattr(time, "ticks_diff"):
        return time.ticks_diff(t1, t0)
    return t1 - t0


if _HAS_RP2:
    @rp2.asm_pio(
        out_init=rp2.PIO.OUT_LOW,
        sideset_init=rp2.PIO.OUT_LOW,
        out_shiftdir=rp2.PIO.SHIFT_LEFT,
        in_shiftdir=rp2.PIO.SHIFT_LEFT,
        autopull=True,
        autopush=True,
        pull_thresh=8,
        push_thresh=8,
    )
    def _pio_spi_mode0():
        wrap_target()
        out(pins, 1)       .side(0) [1]  # Cycles 0..1: SCLK=0, drive MOSI
        nop()              .side(1)      # Cycle 2:     SCLK=1
        in_(pins, 1)       .side(1)      # Cycle 3:     Sample MISO (300 ns window @ 2.5 MHz)
        wrap()
else:
    _pio_spi_mode0 = None


def calc_baud_reg(f_pclk_hz: int, baud: int, max_err_pct: float = 2.0) -> int:
    """Compute Q12.4 BAUD = (div_frac << 12) | div_int and check relative baud error."""
    if baud <= 0 or f_pclk_hz <= 0:
        raise ValueError("f_pclk_hz va baud phai > 0")
    q = (2 * f_pclk_hz + baud) // (2 * baud)
    div_int = q // 16
    div_frac = q % 16
    if div_int < 1 or div_int > 4095:
        raise ValueError(f"He so chia div_int={div_int} ngoai dai hop le [1..4095]")
    # Check relative baud error: |f_pclk / q - baud| / baud <= max_err_pct / 100
    err_pct = abs(f_pclk_hz - baud * q) * 100.0 / (baud * q)
    if err_pct > max_err_pct:
        raise ValueError(
            f"Sai so toc do baud {err_pct:.3f}% vuot nguong an toan {max_err_pct:.2f}% "
            f"(f_pclk={f_pclk_hz}, baud={baud}, q={q})"
        )
    return ((div_frac & 0xF) << 12) | (div_int & 0xFFF)


class HUSTApbUartTT:
    """56-bit SPI Mode 0 host driver for tt_um_hust_apb_uart."""

    REG_TXDATA = 0x0  # 0x000 (RW)
    REG_RXDATA = 0x1  # 0x004 (RO - read clears rx_done, parity_err, frame_err, overrun)
    REG_CFG    = 0x2  # 0x008 (RW)
    REG_CTRL   = 0x3  # 0x00C (RW, reads 0 - [0] start_tx, [8] soft_rst)
    REG_STAT   = 0x4  # 0x010 (RO)
    REG_BAUD   = 0x5  # 0x014 (RW - default 0x900D = 115200 @ 25 MHz)
    REG_IER    = 0x6  # 0x018 (RW - [0] tx_done_ie, [1] rx_done_ie, [2] err_ie)

    DEFAULT_XFER_TIMEOUT_US = 5_000  # 5.0 ms per 56-bit frame

    BAUD_TABLE_25MHZ = {
        2400:   0x128B,
        4800:   0x8145,
        9600:   0xC0A2,
        19200:  0x6051,
        38400:  0xB028,
        57600:  0x201B,
        115200: 0x900D,
        230400:  0xD006,
        460800:  0x6003,
        921600:  0xB001,
        1562500: 0x0001,  # Max Baudrate @ 25 MHz (f_pclk / 16, 0.00% error)
    }

    def __init__(
        self,
        pin_cs_n,
        pin_sclk=None,
        pin_mosi=None,
        pin_miso=None,
        pin_irq: int = -1,
        sm_id: int = 0,
        sclk_hz: int = 2_000_000,
        xfer_timeout_us: int = DEFAULT_XFER_TIMEOUT_US,
        sm_override=None,
        cs_override=None,
    ):
        if sclk_hz <= 0 or sclk_hz > 2_500_000:
            raise ValueError("f_SCLK phai trong khoang (0, 2.5 MHz] (<= f_pclk / 10 voi pclk = 25 MHz)")
        if xfer_timeout_us <= 0:
            raise ValueError("xfer_timeout_us phai > 0")

        self.xfer_timeout_us = int(xfer_timeout_us)
        self.cs_hold_us = max(1, (999_999 + int(sclk_hz)) // int(sclk_hz))

        if sm_override is not None and cs_override is not None:
            self.cs_n = cs_override
            self.sm = sm_override
            self.irq_count = 0
            self.irq_pin = None
            return

        if not _HAS_RP2:
            raise RuntimeError("Module machine/rp2 chi co tren vi dieu khien RP2040/RP2350 MicroPython")

        self.cs_n = Pin(pin_cs_n, Pin.OUT, value=1)
        self.sclk = Pin(pin_sclk, Pin.OUT, value=0)
        self.mosi = Pin(pin_mosi, Pin.OUT, value=0)
        self.miso = Pin(pin_miso, Pin.IN)

        self.sm = rp2.StateMachine(
            sm_id,
            _pio_spi_mode0,
            freq=sclk_hz * 4,
            sideset_base=self.sclk,
            out_base=self.mosi,
            in_base=self.miso,
        )
        self.sm.active(1)

        self.irq_count = 0
        self.irq_pin = None
        if pin_irq >= 0:
            self.irq_pin = Pin(pin_irq, Pin.IN)
            self.irq_pin.irq(trigger=Pin.IRQ_RISING, handler=self._irq_isr)

    def _irq_isr(self, _pin):
        self.irq_count += 1

    @staticmethod
    def _validate_reg_idx(reg_idx: int) -> int:
        if isinstance(reg_idx, bool) or not isinstance(reg_idx, int) or reg_idx < 0 or reg_idx > 15:
            raise ValueError(
                f"reg_idx={reg_idx!r} ngoai dai 4-bit hop le [0..15] "
                "(0..6 thanh ghi chuan, 7..15 dia chi du tru kiem thu E1)"
            )
        return reg_idx

    def _pio_put_byte(self, byte_val: int, t0_us: int, limit_us: int, byte_pos: int) -> None:
        if hasattr(self.sm, "tx_fifo"):
            while self.sm.tx_fifo() >= 4:
                if _ticks_diff(_ticks_us(), t0_us) >= limit_us:
                    raise TimeoutError(
                        f"PIO TX FIFO day qua han {limit_us} us tai byte {byte_pos}/7"
                    )
                _sleep_us(5)
        self.sm.put((byte_val & 0xFF) << 24)

    def _pio_get_byte(self, t0_us: int, limit_us: int, byte_pos: int) -> int:
        if hasattr(self.sm, "rx_fifo"):
            while self.sm.rx_fifo() <= 0:
                if _ticks_diff(_ticks_us(), t0_us) >= limit_us:
                    raise TimeoutError(
                        f"PIO RX FIFO rong qua han {limit_us} us tai byte {byte_pos}/7"
                    )
                _sleep_us(5)
        return self.sm.get() & 0xFF

    def xfer56(self, rw: int, reg_idx: int, wdata: int = 0, timeout_us: int | None = None):
        """Execute one 56-bit (7-byte) SPI transaction with CS_n held low across all 56 clocks."""
        idx = self._validate_reg_idx(reg_idx)
        if isinstance(rw, bool):
            rw_bit = 1 if rw else 0
        elif isinstance(rw, int) and rw in (0, 1):
            rw_bit = rw
        else:
            raise ValueError(f"rw={rw!r} khong hop le (chi nhan 0 hoac 1)")
        if isinstance(wdata, bool) or not isinstance(wdata, int):
            raise ValueError(f"wdata={wdata!r} phai la so nguyen")

        eff_timeout_us = self.xfer_timeout_us if timeout_us is None else int(timeout_us)
        if eff_timeout_us <= 0:
            raise ValueError("timeout_us phai > 0")

        cmd = (rw_bit << 7) | idx
        tx_buf = bytes([
            cmd,
            0x00,                     # Byte 1: turnaround
            (wdata >> 24) & 0xFF,     # Byte 2: wdata[31:24]
            (wdata >> 16) & 0xFF,     # Byte 3: wdata[23:16]
            (wdata >> 8)  & 0xFF,     # Byte 4: wdata[15:8]
            wdata & 0xFF,             # Byte 5: wdata[7:0]
            0x00,                     # Byte 6: status {6'd0, cmd_err, pslverr}
        ])
        rx_buf = bytearray(7)

        t0_us = _ticks_us()
        hold_us = self.cs_hold_us
        self.cs_n.value(0)
        try:
            _sleep_us(hold_us)        # Allow 2-FF cs_n_sync to settle before first SCLK edge
            for i in range(7):
                self._pio_put_byte(tx_buf[i], t0_us, eff_timeout_us, i)
                rx_buf[i] = self._pio_get_byte(t0_us, eff_timeout_us, i)
            _sleep_us(hold_us)        # Wait for 56th SCLK falling edge before releasing CS_n
        except Exception:
            if hasattr(self.sm, "restart"):
                try:
                    self.sm.restart()
                except Exception:
                    pass
            raise
        finally:
            self.cs_n.value(1)
            _sleep_us(hold_us)        # Hold cs_n high >= 3 pclk cycles between frames

        rdata = (rx_buf[2] << 24) | (rx_buf[3] << 16) | (rx_buf[4] << 8) | rx_buf[5]
        status = rx_buf[6]
        cmd_err = (status >> 1) & 1
        pslverr = status & 1
        return rdata, cmd_err, pslverr

    def apb_read(self, reg_idx: int, timeout_us: int | None = None) -> int:
        rdata, cmd_err, pslverr = self.xfer56(0, reg_idx, 0, timeout_us=timeout_us)
        if cmd_err or pslverr:
            raise RuntimeError(f"APB Read loi tai reg={reg_idx}: cmd_err={cmd_err}, pslverr={pslverr}")
        return rdata

    def apb_write(self, reg_idx: int, wdata: int, timeout_us: int | None = None) -> None:
        _, cmd_err, pslverr = self.xfer56(1, reg_idx, wdata, timeout_us=timeout_us)
        if cmd_err or pslverr:
            raise RuntimeError(
                f"APB Write loi tai reg={reg_idx} data=0x{wdata:08X}: cmd_err={cmd_err}, pslverr={pslverr}"
            )

    def soft_reset(self) -> None:
        self.apb_write(self.REG_CTRL, 0x0000_0100)

    @staticmethod
    def encode_cfg(
        data_bits: int = 8,
        parity: str = "N",
        stop_bits: int = 1,
        tx_dis: bool = False,
        rx_dis: bool = False,
    ) -> int:
        if data_bits not in (5, 6, 7, 8):
            raise ValueError(f"data_bits={data_bits} khong hop le (chi ho tro 5, 6, 7, 8)")
        if stop_bits not in (1, 2):
            raise ValueError(f"stop_bits={stop_bits} khong hop le (chi ho tro 1, 2)")
        p_norm = parity.upper()
        if p_norm not in ("N", "E", "O"):
            raise ValueError(f"parity='{parity}' khong hop le (chi ho tro 'N', 'E', 'O')")

        db_code = data_bits - 5
        sb_code = 1 if stop_bits == 2 else 0
        p_en = 0 if p_norm == "N" else 1
        p_even = 1 if p_norm == "E" else 0
        return (
            ((1 if rx_dis else 0) << 6)
            | ((1 if tx_dis else 0) << 5)
            | (p_even << 4)
            | (p_en << 3)
            | (sb_code << 2)
            | db_code
        )

    def wait_idle(self, timeout_ms: int = 100) -> None:
        t0 = _ticks_ms()
        per_xfer_us = min(self.xfer_timeout_us, max(500, timeout_ms * 1000))
        while True:
            stat = self.apb_read(self.REG_STAT, timeout_us=per_xfer_us)
            if (stat & 0x01) != 0 and (stat & 0x08) == 0:
                return
            if _ticks_diff(_ticks_ms(), t0) > timeout_ms:
                raise TimeoutError("Het thoi gian cho UART ranh (tx_done = 1, rx_busy = 0)")

    def configure(
        self,
        baud: int = 115200,
        data_bits: int = 8,
        parity: str = "N",
        stop_bits: int = 1,
        f_pclk_hz: int = 25_000_000,
        timeout_ms: int = 100,
    ) -> None:
        if f_pclk_hz == 25_000_000 and baud in self.BAUD_TABLE_25MHZ:
            baud_reg = self.BAUD_TABLE_25MHZ[baud]
        else:
            baud_reg = calc_baud_reg(f_pclk_hz, baud)
        cfg_val = self.encode_cfg(data_bits=data_bits, parity=parity, stop_bits=stop_bits)

        self.wait_idle(timeout_ms=timeout_ms)
        # Temporarily set rx_dis=1 while updating BAUD to prevent E4 pslverr on async RX start edges
        self.apb_write(self.REG_CFG, cfg_val | 0x40)
        self.wait_idle(timeout_ms=timeout_ms)
        self.apb_write(self.REG_BAUD, baud_reg)
        self.apb_write(self.REG_CFG, cfg_val)

    def send_byte(self, byte_val: int, timeout_ms: int = 100) -> None:
        t0 = _ticks_ms()
        per_xfer_us = min(self.xfer_timeout_us, max(500, timeout_ms * 1000))
        while (self.apb_read(self.REG_STAT, timeout_us=per_xfer_us) & 0x01) == 0:
            if _ticks_diff(_ticks_ms(), t0) > timeout_ms:
                raise TimeoutError("Het thoi gian cho tx_done = 1")
        self.apb_write(self.REG_TXDATA, byte_val & 0xFF, timeout_us=per_xfer_us)
        self.apb_write(self.REG_CTRL, 0x01, timeout_us=per_xfer_us)

    def recv_byte(self, timeout_ms: int = 100) -> int:
        t0 = _ticks_ms()
        per_xfer_us = min(self.xfer_timeout_us, max(500, timeout_ms * 1000))
        while (self.apb_read(self.REG_STAT, timeout_us=per_xfer_us) & 0x02) == 0:
            if _ticks_diff(_ticks_ms(), t0) > timeout_ms:
                raise TimeoutError("Het thoi gian cho rx_done = 1")
        return self.apb_read(self.REG_RXDATA, timeout_us=per_xfer_us) & 0xFF


def ate_safe_exit_to_functional(pin_clk, pin_rst_n, pin_test_mode, pin_scan_en, pin_loc_icg_en, reset_cycles: int = 2) -> None:
    """Clear scan state via synchronous reset before deasserting test_mode."""
    pin_scan_en.value(0)
    pin_loc_icg_en.value(0)
    pin_clk.value(0)
    pin_rst_n.value(0)
    _sleep_us(1)
    for _ in range(max(2, int(reset_cycles))):
        pin_clk.value(1)
        _sleep_us(1)
        pin_clk.value(0)
        _sleep_us(1)
    pin_rst_n.value(1)
    _sleep_us(1)
    pin_clk.value(1)
    _sleep_us(1)
    pin_clk.value(0)
    _sleep_us(1)
    pin_test_mode.value(0)


def run_silicon_selftest(uart_tt: HUSTApbUartTT):
    """Quick loopback bring-up self-test."""
    uart_tt.soft_reset()
    baud_def = uart_tt.apb_read(HUSTApbUartTT.REG_BAUD)
    assert baud_def == 0x900D, f"Sai BAUD reset: 0x{baud_def:04X}"

    uart_tt.configure(baud=115200, data_bits=8, parity="N", stop_bits=1)
    uart_tt.apb_write(HUSTApbUartTT.REG_IER, 0x02)
    uart_tt.send_byte(0x41)
    rx_ch = uart_tt.recv_byte()
    assert rx_ch == 0x41, f"Loopback sai: nhan 0x{rx_ch:02X}"
    print("[PASS] Silicon Bring-up Self-Test: BAUD=0x900D, Loopback 'A' (0x41) OK!")
