# Cocotb verification suite for tt_um_hust_apb_uart across three targets:
#   - Behavioral RTL (RTL_PURE=yes)
#   - Pre-PnR gate-level scan netlist (src/tt_um_hust_apb_uart.v)
#   - Post-PnR powered gate-level netlist (GATES=yes)
#
# Covers reset defaults, 56-bit SPI Mode 0 framing and cmd_err detection,
# APB4 slave error responses (E1..E5), full-duplex UART loopback up to
# 1,562,500 bps (BAUD=0x0001), and 181-FF DFT scan-chain shift/capture/isolation.
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer

_COCOTB_V2 = int(cocotb.__version__.split(".")[0]) >= 2
_NS_KW = {"unit": "ns"} if _COCOTB_V2 else {"units": "ns"}


def _drive_ui_in(dut, spi_state: dict) -> None:
    """Compose ui_in[7:0] from active SPI signals and either loopback or manual ext_rx/ext_cts_n."""
    if spi_state["loopback"]:
        try:
            uo_val = int(dut.uo_out.value)
            rx_bit = uo_val & 0x1
            cts_bit = (uo_val >> 1) & 0x1
        except ValueError:
            rx_bit = 1
            cts_bit = 0
    else:
        rx_bit = spi_state["ext_rx"]
        cts_bit = spi_state["ext_cts_n"]

    dut.ui_in.value = (
        (spi_state.get("test_mode", 0) << 7)
        | (spi_state.get("scan_in", 0) << 6)
        | (spi_state.get("scan_en", 0) << 5)
        | (spi_state["mosi"] << 4)
        | (spi_state["sclk"] << 3)
        | (spi_state["cs_n"] << 2)
        | (cts_bit << 1)
        | rx_bit
    )


async def _uart_loopback_daemon(dut, spi_state: dict):
    """Mirror tx -> rx and rts_n -> cts_n on every RisingEdge(dut.clk) when loopback=True."""
    while True:
        await RisingEdge(dut.clk)
        _drive_ui_in(dut, spi_state)


async def spi_xfer56(dut, spi_state: dict, cmd: int, wdata: int = 0):
    """56-bit SPI Mode 0 transaction at f_SCLK = 2.5 MHz (400 ns period = 10 clk)."""
    tx_val = ((cmd & 0xFF) << 48) | ((wdata & 0xFFFFFFFF) << 8)
    rx_val = 0

    def set_spi_pins(cs_n: int, sclk: int, mosi: int):
        spi_state["cs_n"] = cs_n
        spi_state["sclk"] = sclk
        spi_state["mosi"] = mosi
        _drive_ui_in(dut, spi_state)

    set_spi_pins(0, 0, (tx_val >> 55) & 1)
    await Timer(200, **_NS_KW)

    for i in range(55, -1, -1):
        mosi = (tx_val >> i) & 1
        set_spi_pins(0, 0, mosi)
        await Timer(200, **_NS_KW)
        set_spi_pins(0, 1, mosi)
        miso = (int(dut.uo_out.value) >> 2) & 1
        rx_val = (rx_val << 1) | miso
        await Timer(200, **_NS_KW)
        set_spi_pins(0, 0, mosi)

    await Timer(200, **_NS_KW)
    set_spi_pins(1, 0, 0)
    await Timer(200, **_NS_KW)

    rdata = (rx_val >> 8) & 0xFFFFFFFF
    status = rx_val & 0xFF
    return rdata, status


@cocotb.test()
async def test_tt_apb_uart(dut):
    clock = Clock(dut.clk, 40, **_NS_KW)  # 25 MHz
    cocotb.start_soon(clock.start())

    spi_state = {"cs_n": 1, "sclk": 0, "mosi": 0, "loopback": False, "ext_rx": 1, "ext_cts_n": 0}

    dut.ena.value = 1
    dut.uio_in.value = 0
    _drive_ui_in(dut, spi_state)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)

    assert int(dut.uio_oe.value) == 0x00
    assert int(dut.uio_out.value) == 0x00

    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)
    cocotb.start_soon(_uart_loopback_daemon(dut, spi_state))

    # 1. Default reset values: BAUD = 0x900D, STAT = 0x01 (tx_done = 1)
    rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
    assert rdata == 0x0000900D and st == 0x00
    rdata, st = await spi_xfer56(dut, spi_state, 0x04, 0)
    assert rdata == 0x00000001 and st == 0x00

    # 2. SPI cmd_err when cmd[6:4] != 000 -> status == 0x02 & zero side effect on BAUD
    _, st = await spi_xfer56(dut, spi_state, 0x95, 0x00001234)
    assert st == 0x02
    rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
    assert rdata == 0x0000900D and st == 0x00

    # 3. E1 over SPI: reserved indices 7 (0x01C) & 15 (0x03C) read/write -> status == 0x01, read rdata == 0
    rdata, st = await spi_xfer56(dut, spi_state, 0x07, 0)
    assert st == 0x01 and rdata == 0x00000000
    _, st = await spi_xfer56(dut, spi_state, 0x87, 0xDEADBEEF)
    assert st == 0x01
    rdata, st = await spi_xfer56(dut, spi_state, 0x0F, 0)
    assert st == 0x01 and rdata == 0x00000000

    # 4. E2 over SPI: write to RO registers RXDATA (idx 1) and STAT (idx 4) -> status == 0x01, no side effects
    _, st = await spi_xfer56(dut, spi_state, 0x81, 0x000000AA)
    assert st == 0x01
    _, st = await spi_xfer56(dut, spi_state, 0x84, 0x000000FF)
    assert st == 0x01
    rdata, st = await spi_xfer56(dut, spi_state, 0x01, 0)
    assert rdata == 0x00000000 and st == 0x00
    rdata, st = await spi_xfer56(dut, spi_state, 0x04, 0)
    assert rdata == 0x00000001 and st == 0x00

    # 5. E5 over SPI: write BAUD with div_int[11:0] == 0 (0x9000 & 0x0000) -> status == 0x01, BAUD preserved
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00009000)
    assert st == 0x01
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00000000)
    assert st == 0x01
    rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
    assert rdata == 0x0000900D and st == 0x00

    # 6. E3 & E4 (when tx_done == 0) over SPI: hold cts_n = 1 so TX stays in WAIT_CTS (tx_done = 0)
    spi_state["loopback"] = False
    spi_state["ext_cts_n"] = 1
    spi_state["ext_rx"] = 1
    await ClockCycles(dut.clk, 4)

    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000003)  # CFG = 8N1
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x0000005A)  # TXDATA = 0x5A
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)  # CTRL.start_tx = 1 -> tx_done drops to 0
    assert st == 0x00
    rdata, st = await spi_xfer56(dut, spi_state, 0x04, 0)
    assert st == 0x00 and (rdata & 0x01) == 0, f"Expected tx_done=0 in WAIT_CTS, got STAT=0x{rdata:02X}"

    # E3a: write TXDATA while tx_done == 0 -> status == 0x01 & TXDATA stays 0x5A
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x00000099)
    assert st == 0x01, "Expected E3 pslverr when writing TXDATA with tx_done=0"
    rdata, st = await spi_xfer56(dut, spi_state, 0x00, 0)
    assert st == 0x00 and rdata == 0x0000005A, "TXDATA must remain 0x5A after E3 rejection"

    # E3b: write CTRL.start_tx = 1 while tx_done == 0 (without soft_rst) -> status == 0x01
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
    assert st == 0x01, "Expected E3 pslverr when writing CTRL.start_tx=1 with tx_done=0"

    # E4a: write CFG and BAUD while tx_done == 0 -> status == 0x01 & CFG/BAUD preserved
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x0000001F)
    assert st == 0x01, "Expected E4 pslverr when writing CFG with tx_done=0"
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00006003)
    assert st == 0x01, "Expected E4 pslverr when writing BAUD with tx_done=0"
    rdata, st = await spi_xfer56(dut, spi_state, 0x02, 0)
    assert st == 0x00 and rdata == 0x00000003, "CFG must remain 0x03 after E4 rejection"
    rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
    assert st == 0x00 and rdata == 0x0000900D, "BAUD must remain 0x900D after E4 rejection"

    # Verify CTRL.soft_rst = 1 (0x0101) while tx_done == 0 succeeds without E3
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000101)
    assert st == 0x00, "CTRL.soft_rst=1 must override E3 and return pslverr=0"
    spi_state["ext_cts_n"] = 0

    # 7. E4 (when rx_busy == 1 and tx_done == 1) over SPI:
    # At default BAUD=0x900D (115200 baud, ~217 clk/bit), holding ext_rx=0 for ~300 clk enters S_DATA (rx_busy=1)
    # and stays in frame (~2170 clk total) long enough for two 560-clk SPI transactions.
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000003)  # CFG = 8N1
    assert st == 0x00
    spi_state["ext_rx"] = 0
    _drive_ui_in(dut, spi_state)
    await ClockCycles(dut.clk, 300)

    rdata, st = await spi_xfer56(dut, spi_state, 0x04, 0)
    assert st == 0x00 and (rdata & 0x09) == 0x09, f"Expected rx_busy=1 & tx_done=1, got STAT=0x{rdata:02X}"
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000000)
    assert st == 0x01, "Expected E4 pslverr when writing CFG with rx_busy=1"
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00006003)
    assert st == 0x01, "Expected E4 pslverr when writing BAUD with rx_busy=1"

    spi_state["ext_rx"] = 1
    _drive_ui_in(dut, spi_state)
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000100)  # soft_rst cleanup
    assert st == 0x00
    await ClockCycles(dut.clk, 5)

    # 8. 8N1 Loopback @ 921600 baud (BAUD=0xB001) with IRQ & uo_out[7:0] checks
    spi_state["loopback"] = True
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x0000B001)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000003)  # 8N1
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x86, 0x00000002)  # rx_done_ie=1
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x00000041)  # 'A'
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)  # start_tx=1
    assert st == 0x00

    for _ in range(600):
        await RisingEdge(dut.clk)
        if (int(dut.uo_out.value) >> 6) & 1:
            break

    uo_at_rx_done = int(dut.uo_out.value)
    assert ((uo_at_rx_done >> 4) & 1) == 1, "uo_out[4] (rx_done) must be 1 at Stop-bit midpoint"
    assert ((uo_at_rx_done >> 5) & 1) == 0, "uo_out[5] (parity_err) must be 0 on clean 8N1 frame"
    assert ((uo_at_rx_done >> 6) & 1) == 1, "uo_out[6] (irq) must assert on rx_done"
    assert ((uo_at_rx_done >> 7) & 1) == 0, "uo_out[7] (scan_out reserved) must be tied to 0"

    await ClockCycles(dut.clk, 20)
    uo_before_read = int(dut.uo_out.value)
    assert ((uo_before_read >> 3) & 1) == 1, "uo_out[3] (tx_done) must be 1 at Stop-bit end"
    assert ((uo_before_read >> 4) & 1) == 1, "uo_out[4] (rx_done) must stay 1 before RXDATA read"

    rdata, st = await spi_xfer56(dut, spi_state, 0x01, 0)
    assert rdata == 0x00000041 and st == 0x00
    await ClockCycles(dut.clk, 3)

    uo_after_read = int(dut.uo_out.value)
    assert ((uo_after_read >> 3) & 1) == 1, "uo_out[3] (tx_done) must stay 1 in idle"
    assert ((uo_after_read >> 4) & 1) == 0, "uo_out[4] (rx_done) must clear after RXDATA read"
    assert ((uo_after_read >> 6) & 1) == 0, "uo_out[6] (irq) must clear after RXDATA read"
    assert ((uo_after_read >> 7) & 1) == 0, "uo_out[7] (scan_out) must stay 0 when test_mode=0"

    # 9. Max Baudrate 1,562,500 baud (BAUD=0x0001: div_int=1, div_frac=0 -> 16 clk/bit) 8N1 & 8E2 Loopback
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00000001)
    assert st == 0x00
    rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
    assert rdata == 0x00000001 and st == 0x00
    for cfg_val, pat_val in [(0x00000003, 0x55), (0x0000001F, 0xA3)]:
        _, st = await spi_xfer56(dut, spi_state, 0x82, cfg_val)
        assert st == 0x00
        _, st = await spi_xfer56(dut, spi_state, 0x80, pat_val)
        assert st == 0x00
        _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
        assert st == 0x00
        for _ in range(400):
            await RisingEdge(dut.clk)
            if ((int(dut.uo_out.value) >> 6) & 1) and ((int(dut.uo_out.value) >> 3) & 1):
                break
        uo_max = int(dut.uo_out.value)
        assert ((uo_max >> 3) & 1) == 1 and ((uo_max >> 4) & 1) == 1 and ((uo_max >> 5) & 1) == 0 and ((uo_max >> 6) & 1) == 1
        rdata, st = await spi_xfer56(dut, spi_state, 0x01, 0)
        assert rdata == pat_val and st == 0x00


import json
import os
import pathlib

CHAIN_LEN = 181
_DFT_MAP_FILE = pathlib.Path(__file__).resolve().parent.parent / "asic" / "dft" / "scan_chain_map.json"
_DFT_MAP_DATA = json.loads(_DFT_MAP_FILE.read_text(encoding="utf-8"))
_LOG_TO_PHYS = {int(e["logical_index"]): int(e["scan_index"]) for e in _DFT_MAP_DATA["scan_chain"]}


def _permute_logical_to_phys(log_vec: int) -> int:
    out_v = 0
    for k, phys_idx in _LOG_TO_PHYS.items():
        if (log_vec >> k) & 1:
            out_v |= (1 << phys_idx)
    return out_v


def _unpermute_phys_to_logical(phys_vec: int) -> int:
    out_v = 0
    for k, phys_idx in _LOG_TO_PHYS.items():
        if (phys_vec >> phys_idx) & 1:
            out_v |= (1 << k)
    return out_v


def _expected_reset_vec_int() -> int:
    v_log = 0
    v_log |= (0x900D << 73)   # logical S[88:73]  baud_reg = 0x900D
    v_log |= (1 << 117)       # logical S[117]    uart_tx.tx = 1
    v_log |= (1 << 118)       # logical S[118]    uart_tx.tx_done = 1
    v_log |= (1 << 142)       # logical S[142]    uart_rx.rx_prev = 1
    v_log |= (1 << 143)       # logical S[143]    uart_rx.rts_n_rst = 1
    v_log |= (1 << 148)       # logical S[148]    uart_rx.sample_d2 = 1
    v_log |= (1 << 149)       # logical S[149]    uart_rx.sample_d1 = 1
    return _permute_logical_to_phys(v_log)


async def _scan_shift_181(dut, spi_state: dict, load_vec: int) -> int:
    """Shift 181 bits into ui_in[6] (scan_in) while sampling uo_out[7] (scan_out) cleanly before posedge clk."""
    cap_vec = 0
    spi_state["test_mode"] = 1
    spi_state["scan_en"] = 1
    for i in range(CHAIN_LEN):
        idx = CHAIN_LEN - 1 - i
        await Timer(20, **_NS_KW)  # Move from posedge to negedge window
        spi_state["test_mode"] = 1
        spi_state["scan_en"] = 1
        spi_state["scan_in"] = (load_vec >> idx) & 1
        _drive_ui_in(dut, spi_state)
        await Timer(5, **_NS_KW)
        uo_val = int(dut.uo_out.value)
        assert (uo_val & 0x7F) == 0x03, (
            f"Scan-Shift Output Isolation violation at shift bit {i}: uo_out[6:0]=0x{uo_val & 0x7F:02X}, expected 0x03 (tx=1, rts_n=1, others=0)"
        )
        so_bit = (uo_val >> 7) & 1
        cap_vec |= (so_bit << idx)
        await RisingEdge(dut.clk)
        await Timer(2, **_NS_KW)
    return cap_vec


@cocotb.test()
async def test_g5_dft_scan_chain(dut):
    """DFT scan chain verification on tt_um_hust_apb_uart (Pre-PnR Gate-Level src/ and Post-PnR GATES=yes; pre-DFT isolation check when RTL_PURE=yes)."""
    clock = Clock(dut.clk, 40, **_NS_KW)
    cocotb.start_soon(clock.start())

    if os.environ.get("RTL_PURE") == "yes":
        # Pure pre-DFT behavioral RTL (rtl/ + rtl/wrapper/): verify ui_in[7:5] are completely ignored and uo_out[7] stays 0
        spi_state = {
            "cs_n": 1, "sclk": 0, "mosi": 0, "loopback": True,
            "ext_rx": 1, "ext_cts_n": 0,
            "scan_en": 1, "scan_in": 1, "test_mode": 1,
        }
        dut.ena.value = 1
        dut.uio_in.value = 0
        _drive_ui_in(dut, spi_state)
        dut.rst_n.value = 0
        await ClockCycles(dut.clk, 4)
        dut.rst_n.value = 1
        await ClockCycles(dut.clk, 4)
        loop_task = cocotb.start_soon(_uart_loopback_daemon(dut, spi_state))
        _, st = await spi_xfer56(dut, spi_state, 0x85, 0x0000B001)
        assert st == 0x00 and ((int(dut.uo_out.value) >> 7) & 1) == 0
        _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000003)
        assert st == 0x00
        _, st = await spi_xfer56(dut, spi_state, 0x80, 0x0000005A)
        assert st == 0x00
        _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
        assert st == 0x00
        for cyc in range(420):
            spi_state["test_mode"] = cyc & 1
            spi_state["scan_en"] = (cyc >> 1) & 1
            spi_state["scan_in"] = (cyc >> 2) & 1
            await RisingEdge(dut.clk)
            assert ((int(dut.uo_out.value) >> 7) & 1) == 0, "Pre-DFT pure RTL uo_out[7] must always be 0"
        loop_task.cancel()
        rdata, st = await spi_xfer56(dut, spi_state, 0x01, 0)
        assert st == 0x00 and rdata == 0x0000005A
        return

    spi_state = {
        "cs_n": 1, "sclk": 0, "mosi": 0, "loopback": False,
        "ext_rx": 1, "ext_cts_n": 0,
        "scan_en": 1, "scan_in": 0, "test_mode": 1,
    }
    dut.ena.value = 1
    dut.uio_in.value = 0
    _drive_ui_in(dut, spi_state)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 4)
    await Timer(2, **_NS_KW)
    dut.rst_n.value = 1

    # 1. Verify exact 181-bit hardware reset signature & representative Walking-1 / Walking-0 / PRBS patterns
    exp_rst = _expected_reset_vec_int()
    test_vectors = [
        (1 << 0),
        (1 << 49),
        (1 << 50),
        (1 << 96),
        (1 << 97),
        (1 << 113),
        (1 << 114),
        (1 << 138),
        (1 << 139),
        (1 << 180),
        ((1 << CHAIN_LEN) - 1) ^ (1 << 0),
        ((1 << CHAIN_LEN) - 1) ^ (1 << 96),
        ((1 << CHAIN_LEN) - 1) ^ (1 << 180),
        int("1555555555555555555555555555555555555555555555", 16),
        int("0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA", 16),
        int("13C6EF372FE94F82BE7190A55A3C96E1D24B7810F0E1D2", 16) & ((1 << CHAIN_LEN) - 1),
    ]

    prev_exp = exp_rst
    for k, vec in enumerate(test_vectors):
        got = await _scan_shift_181(dut, spi_state, vec)
        assert got == prev_exp, f"Scan vector #{k} mismatch:\n  got = 0x{got:046X}\n  exp = 0x{prev_exp:046X}"
        prev_exp = vec

    # Check uo_out[7] gating when S[180] == 1: load bit 180 = 1, toggle test_mode 1 -> 0 -> 1
    got = await _scan_shift_181(dut, spi_state, (1 << 180))
    assert got == prev_exp
    await Timer(3, **_NS_KW)
    assert ((int(dut.uo_out.value) >> 7) & 1) == 1, "scan_out must be 1 when S[180]=1 and test_mode=1"
    spi_state["test_mode"] = 0
    _drive_ui_in(dut, spi_state)
    await Timer(3, **_NS_KW)
    assert ((int(dut.uo_out.value) >> 7) & 1) == 0, "scan_out must be forced 0 immediately when test_mode=0"

    # 2. Functional State Capture Delta (Stimulus A vs Stimulus B) + Post-DFT Recovery
    dut.rst_n.value = 0
    spi_state.update({"test_mode": 0, "scan_en": 0, "scan_in": 0, "loopback": True})
    _drive_ui_in(dut, spi_state)
    await ClockCycles(dut.clk, 4)
    await Timer(2, **_NS_KW)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 4)
    loop_task = cocotb.start_soon(_uart_loopback_daemon(dut, spi_state))

    # Stimulus A: BAUD=0xB001, CFG=0x1B (8E1), IER=0x07, loopback byte 0x3C, then TXDATA=0xA5
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x0000B001)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x0000001B)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x86, 0x00000007)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x0000003C)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
    assert st == 0x00
    await ClockCycles(dut.clk, 420)
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x000000A5)
    assert st == 0x00

    loop_task.cancel()
    spi_state["loopback"] = False
    await RisingEdge(dut.clk)
    await Timer(2, **_NS_KW)
    cap_a = await _scan_shift_181(dut, spi_state, 0)
    cap_a_log = _unpermute_phys_to_logical(cap_a)
    assert ((cap_a_log >> 50) & 0xFF) == 0xA5, "StimA captured txdata_reg must be 0xA5"
    assert ((cap_a_log >> 58) & 0xFF) == 0x3C, "StimA captured rxdata_reg must be 0x3C"
    assert ((cap_a_log >> 66) & 0x7F) == 0x1B, "StimA captured cfg_reg must be 0x1B"
    assert ((cap_a_log >> 73) & 0xFFFF) == 0xB001, "StimA captured baud_reg must be 0xB001"

    # Stimulus B + Normal-mode scan_en/scan_in toggling isolation + Recovery
    dut.rst_n.value = 0
    spi_state.update({"test_mode": 0, "scan_en": 1, "scan_in": 1, "loopback": True})
    _drive_ui_in(dut, spi_state)
    await ClockCycles(dut.clk, 4)
    await Timer(2, **_NS_KW)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 4)
    loop_task2 = cocotb.start_soon(_uart_loopback_daemon(dut, spi_state))

    # Keep scan_en=1, scan_in=1 while test_mode=0 during full SPI + UART transaction
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00006003)
    assert st == 0x00 and ((int(dut.uo_out.value) >> 7) & 1) == 0
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000003)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x000000C3)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
    assert st == 0x00
    for cyc in range(680):
        spi_state["scan_en"] = cyc & 1
        spi_state["scan_in"] = (cyc >> 1) & 1
        await RisingEdge(dut.clk)
        assert ((int(dut.uo_out.value) >> 7) & 1) == 0, "scan_out must remain 0 when test_mode=0"
    _, st = await spi_xfer56(dut, spi_state, 0x80, 0x0000005A)
    assert st == 0x00

    loop_task2.cancel()
    spi_state["loopback"] = False
    await RisingEdge(dut.clk)
    await Timer(2, **_NS_KW)
    cap_b = await _scan_shift_181(dut, spi_state, exp_rst)
    cap_b_log = _unpermute_phys_to_logical(cap_b)
    assert ((cap_b_log >> 50) & 0xFF) == 0x5A, "StimB captured txdata_reg must be 0x5A"
    assert ((cap_b_log >> 58) & 0xFF) == 0xC3, "StimB captured rxdata_reg must be 0xC3"
    assert ((cap_b_log >> 73) & 0xFFFF) == 0x6003, "StimB captured baud_reg must be 0x6003"
    assert (((cap_a_log ^ cap_b_log) >> 50) & 0xFFFF) == 0xFFFF, "All 16 bits of TXDATA+RXDATA must flip between StimA and StimB"

    # Exit test_mode=0 after scan-restoring exp_rst and verify immediate first SPI transaction
    spi_state.update({"test_mode": 0, "scan_en": 0, "scan_in": 0})
    _drive_ui_in(dut, spi_state)
    await ClockCycles(dut.clk, 3)
    rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
    assert st == 0x00 and rdata == 0x0000900D, f"Post-DFT recovery first SPI read failed: rdata=0x{rdata:08X} st=0x{st:02X}"


@cocotb.test()
async def test_constrained_random_wrapper_stress(dut):
    """Constrained-random stress on full tt_um_hust_apb_uart: mid-frame CS_n aborts, variable SCLK timing, E1/E2/E5 & concurrent UART."""
    import random

    rng = random.Random(20261206)
    clock = Clock(dut.clk, 40, **_NS_KW)
    cocotb.start_soon(clock.start())

    spi_state = {"cs_n": 1, "sclk": 0, "mosi": 0, "loopback": True, "ext_rx": 1, "ext_cts_n": 0}
    dut.ena.value = 1
    dut.uio_in.value = 0
    _drive_ui_in(dut, spi_state)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)
    cocotb.start_soon(_uart_loopback_daemon(dut, spi_state))

    # Configure fast 921600 baud (8N1) for concurrent full-duplex stress
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x0000B001)
    assert st == 0x00
    _, st = await spi_xfer56(dut, spi_state, 0x82, 0x00000003)
    assert st == 0x00

    # 1. 15 random mid-frame CS_n aborts strictly before 48th SCLK rising edge (bits 1..47) with varying SCLK half-periods
    for k in range(15):
        abort_bits = rng.randint(1, 47)
        half_ns = rng.choice([200, 240, 280, 320])
        tx_val = ((0x80 | rng.randint(0, 15)) << 48) | (rng.getrandbits(32) << 8)
        spi_state["cs_n"] = 0
        spi_state["sclk"] = 0
        spi_state["mosi"] = (tx_val >> 55) & 1
        _drive_ui_in(dut, spi_state)
        await Timer(half_ns, **_NS_KW)
        for bit_idx in range(abort_bits):
            mosi = (tx_val >> (55 - bit_idx)) & 1
            spi_state["sclk"] = 1
            spi_state["mosi"] = mosi
            _drive_ui_in(dut, spi_state)
            await Timer(half_ns, **_NS_KW)
            spi_state["sclk"] = 0
            _drive_ui_in(dut, spi_state)
            await Timer(half_ns, **_NS_KW)
        spi_state["cs_n"] = 1
        spi_state["sclk"] = 0
        spi_state["mosi"] = 0
        _drive_ui_in(dut, spi_state)
        await ClockCycles(dut.clk, 5)
        # Immediately verify clean recovery via BAUD readback
        rdata, st = await spi_xfer56(dut, spi_state, 0x05, 0)
        assert st == 0x00 and rdata == 0x0000B001, f"Mid-frame abort #{k} ({abort_bits}b) corrupted BAUD: 0x{rdata:08X}"

    # 2. 12 random full-duplex UART frames interleaved with random E1/E2 reads/writes
    for k in range(12):
        byte_val = rng.getrandbits(8)
        _, st = await spi_xfer56(dut, spi_state, 0x80, byte_val)
        assert st == 0x00
        _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
        assert st == 0x00
        # Interleave an invalid E1 write (reg_idx 7..15) while UART frame is in flight
        bad_reg = rng.randint(7, 15)
        _, st_e1 = await spi_xfer56(dut, spi_state, 0x80 | bad_reg, rng.getrandbits(32))
        assert st_e1 == 0x01, f"Expected E1 pslverr on idx={bad_reg} during active UART"
        for _ in range(500):
            await RisingEdge(dut.clk)
            if (int(dut.uo_out.value) >> 4) & 1:
                break
        rdata, st = await spi_xfer56(dut, spi_state, 0x01, 0)
        assert st == 0x00 and (rdata & 0xFF) == byte_val, f"Random frame #{k}: exp=0x{byte_val:02X}, got=0x{rdata:02X}"
        for _ in range(100):
            await RisingEdge(dut.clk)
            if (int(dut.uo_out.value) >> 3) & 1:
                break

    # 3. 6 random frames at Max Baudrate 1,562,500 (BAUD=0x0001) interleaved with E1 writes
    _, st = await spi_xfer56(dut, spi_state, 0x85, 0x00000001)
    assert st == 0x00
    for k in range(6):
        byte_val = rng.getrandbits(8)
        _, st = await spi_xfer56(dut, spi_state, 0x80, byte_val)
        assert st == 0x00
        _, st = await spi_xfer56(dut, spi_state, 0x83, 0x00000001)
        assert st == 0x00
        bad_reg = rng.randint(7, 15)
        _, st_e1 = await spi_xfer56(dut, spi_state, 0x80 | bad_reg, rng.getrandbits(32))
        assert st_e1 == 0x01
        for _ in range(350):
            await RisingEdge(dut.clk)
            if (int(dut.uo_out.value) >> 4) & 1:
                break
        rdata, st = await spi_xfer56(dut, spi_state, 0x01, 0)
        assert st == 0x00 and (rdata & 0xFF) == byte_val, f"MaxBaud random frame #{k}: exp=0x{byte_val:02X}, got=0x{rdata:02X}"
        for _ in range(80):
            await RisingEdge(dut.clk)
            if (int(dut.uo_out.value) >> 3) & 1:
                break

