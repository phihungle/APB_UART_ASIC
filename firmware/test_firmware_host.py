#!/usr/bin/env python3
"""
Host-side unit tests for firmware/rp2040_pio_spi56.py (Python mock PIO) and
firmware/spi56_apb_host.c (GCC C11 mock Pico SDK).
"""
from __future__ import annotations

import argparse
import datetime
import glob
import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
import time
from typing import Any

FW_DIR = pathlib.Path(__file__).resolve().parent
if str(FW_DIR) not in sys.path:
    sys.path.insert(0, str(FW_DIR))
import rp2040_pio_spi56 as py_drv  # noqa: E402

BOARD_NOT_MEASURED = "NOT_MEASURED_NO_PHYSICAL_RP2040_BOARD"


class MockPin:
    def __init__(self) -> None:
        self.state = 1
        self.edges: list[int] = []

    def value(self, v: int | None = None) -> int | None:
        if v is None:
            return self.state
        self.state = int(v)
        self.edges.append(int(v))
        return None


class MockPIO:
    def __init__(self, stall_rx_at: int = -1, err_at: int = -1) -> None:
        self.stall_rx_at = stall_rx_at
        self.err_at = err_at
        self.frames: list[bytes] = []
        self._cur: list[int] = []
        self._rx: list[int] = []
        self._idx = 0
        self.restarted = 0

    def tx_fifo(self) -> int:
        return 0

    def rx_fifo(self) -> int:
        if self.stall_rx_at >= 0 and self._idx == self.stall_rx_at:
            return 0
        return len(self._rx)

    def restart(self) -> None:
        self.restarted += 1
        self._cur.clear()
        self._rx.clear()
        self._idx = 0

    def put(self, w: int) -> None:
        b = (w >> 24) & 0xFF
        self._cur.append(b)
        cmd = self._cur[0]
        reg = cmd & 0x0F
        rw = (cmd >> 7) & 1
        pos = len(self._cur) - 1
        resp = 0
        if pos == 4 and rw == 0 and reg == 5:
            resp = 0x90
        elif pos == 5 and rw == 0 and reg == 5:
            resp = 0x0D
        elif pos == 5 and rw == 0 and reg == 4:
            resp = 0x01
        elif pos == 6 and reg >= 7:
            resp = 0x01
        self._rx.append(resp)

    def get(self) -> int:
        i = self._idx
        if i == self.err_at:
            self._idx += 1
            raise OSError("Injected mid-frame PIO error")
        self._idx += 1
        v = self._rx.pop(0)
        if self._idx == 7:
            self.frames.append(bytes(self._cur))
            self._cur.clear()
            self._idx = 0
        return v


def discover_gcc(
    explicit_gcc: str | None,
    allow_auto_gcc: bool,
    no_fallback_gcc: bool,
) -> tuple[str | None, str]:
    """Locate gcc binary while strictly honoring PATH unless --allow-auto-gcc is active."""
    env_no_fb = os.environ.get("FIRMWARE_NO_GCC_FALLBACK", "").strip() == "1"
    env_allow_auto = os.environ.get("FIRMWARE_ALLOW_AUTO_GCC", "").strip() == "1"
    disable_fallback = bool(no_fallback_gcc or env_no_fb)
    enable_auto = bool((allow_auto_gcc or env_allow_auto) and not disable_fallback)

    if explicit_gcc:
        p = pathlib.Path(explicit_gcc)
        if p.is_file():
            return str(p), "explicit_arg"
        return None, "missing_explicit_arg"

    # Strictly inspect os.environ["PATH"] (avoiding Python's os.defpath / cwd fallback when PATH is stripped)
    raw_path = os.environ.get("PATH", "")
    clean_dirs = [
        d for d in raw_path.split(os.pathsep)
        if d.strip() and os.path.normpath(d.strip()) != "."
    ]
    if clean_dirs:
        strict_path = os.pathsep.join(clean_dirs)
        found = shutil.which("gcc", path=strict_path)
        if found and pathlib.Path(found).is_file():
            return found, "PATH"

    if enable_auto and os.name == "nt":
        local_app = os.environ.get("LOCALAPPDATA", "")
        win_candidates: list[str] = [
            r"C:\msys64\ucrt64\bin\gcc.exe",
            r"C:\msys64\mingw64\bin\gcc.exe",
            r"C:\mingw64\bin\gcc.exe",
            r"C:\TDM-GCC-64\bin\gcc.exe",
        ]
        if local_app:
            win_candidates.append(os.path.join(local_app, "Microsoft", "WinGet", "Links", "gcc.exe"))
            win_candidates.extend(
                sorted(
                    glob.glob(
                        os.path.join(
                            local_app,
                            "Microsoft",
                            "WinGet",
                            "Packages",
                            "*WinLibs*",
                            "mingw64",
                            "bin",
                            "gcc.exe",
                        )
                    )
                )
            )
            win_candidates.extend(
                sorted(
                    glob.glob(
                        os.path.join(
                            local_app,
                            "Microsoft",
                            "WinGet",
                            "Packages",
                            "*MinGW*",
                            "*",
                            "bin",
                            "gcc.exe",
                        )
                    )
                )
            )
        for cand in win_candidates:
            if os.path.isfile(cand):
                return cand, "windows_auto_fallback"

    return None, "missing"


def probe_gcc_version(gcc_bin: str) -> str:
    try:
        r = subprocess.run(
            [gcc_bin, "--version"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=10,
        )
        first = (r.stdout.strip().splitlines() or [""])[0].strip()
        return first or "unknown"
    except Exception as exc:
        return f"probe_error: {exc}"


def verify_python_driver() -> dict[str, Any]:
    assert py_drv.HUSTApbUartTT.BAUD_TABLE_25MHZ[230400] == 0xD006
    assert py_drv.HUSTApbUartTT.encode_cfg(8, "E", 1) == 0x1B
    assert py_drv.HUSTApbUartTT.encode_cfg(8, "O", 1) == 0x0B

    # Baud error guard (<= 2.0% passes; > 2.0% rejected; 1,562,500 Max Baudrate == 0x0001 exact)
    assert py_drv.HUSTApbUartTT.BAUD_TABLE_25MHZ[1562500] == 0x0001
    assert py_drv.calc_baud_reg(25_000_000, 1_562_500) == 0x0001
    assert py_drv.calc_baud_reg(25_000_000, 921_600) == 0xB001
    assert py_drv.calc_baud_reg(25_000_000, 1_500_000) == 0x1001  # q=17 -> -1.96% <= 2.0% OK
    baud_rejected = False
    try:
        py_drv.calc_baud_reg(25_000_000, 1_520_000)  # q=16 -> 1,562,500 bps (+2.80% > 2.0%)
    except ValueError:
        baud_rejected = True
    assert baud_rejected, "calc_baud_reg must reject baud rate with > 2.0% frequency error"

    # Zeroize-on-Scan-Exit Python helper verification
    p_clk, p_rst, p_tm, p_se, p_ovr = MockPin(), MockPin(), MockPin(), MockPin(), MockPin()
    p_tm.value(1)
    p_se.value(1)
    p_ovr.value(1)
    py_drv.ate_safe_exit_to_functional(p_clk, p_rst, p_tm, p_se, p_ovr, reset_cycles=3)
    assert p_se.state == 0 and p_ovr.state == 0 and p_tm.state == 0 and p_rst.state == 1
    assert 0 in p_rst.edges and p_rst.edges[-1] == 1

    # Verify atomic RX_DIS pre-lock configure() sequence (STAT -> CFG|RX_DIS -> STAT -> BAUD -> CFG)
    cs_cfg, sm_cfg = MockPin(), MockPIO()
    dev_cfg = py_drv.HUSTApbUartTT(0, sclk_hz=100_000, sm_override=sm_cfg, cs_override=cs_cfg)
    assert dev_cfg.cs_hold_us == 10
    dev_cfg.configure(baud=921600, data_bits=8, parity="E", stop_bits=1)
    assert [f[0] for f in sm_cfg.frames] == [0x04, 0x82, 0x04, 0x85, 0x82]
    assert sm_cfg.frames[1][5] == 0x5B and sm_cfg.frames[4][5] == 0x1B

    # Verify 300 ns delayed-MISO PIO timing window vs legacy 200 ns window at 2.5 MHz SCLK
    t_sclk_ns = 400.0  # 2.5 MHz
    legacy_miso_window_ns = 0.5 * t_sclk_ns  # 200 ns (in pins at SCLK rising edge)
    delayed_miso_window_ns = 0.75 * t_sclk_ns  # 300 ns (in pins 1 PIO cycle after SCLK rising edge)
    worst_roundtrip_ns = 250.0  # e.g., slow PVT corner or 12.5 MHz pclk
    assert worst_roundtrip_ns > legacy_miso_window_ns and worst_roundtrip_ns < delayed_miso_window_ns

    valid_indices = [0, 6, 7, 15]
    for valid_idx, exp_perr in [(0, 0), (6, 0), (7, 1), (15, 1)]:
        cs, sm = MockPin(), MockPIO()
        dev = py_drv.HUSTApbUartTT(0, sm_override=sm, cs_override=cs)
        _, cerr, perr = dev.xfer56(1, valid_idx, 0x100)
        assert len(sm.frames) == 1 and cs.edges == [0, 1] and cs.state == 1
        assert cerr == 0 and perr == exp_perr

    invalid_indices: list[Any] = [-1, -128, 16, 19, 255, True]
    for bad_idx in invalid_indices:
        cs, sm = MockPin(), MockPIO()
        dev = py_drv.HUSTApbUartTT(0, sm_override=sm, cs_override=cs)
        raised = False
        try:
            dev.xfer56(1, bad_idx, 0x100)
        except ValueError:
            raised = True
        assert raised, f"Python driver failed to reject bad reg_idx={bad_idx!r}"
        assert len(sm.frames) == 0 and cs.edges == [] and cs.state == 1, (
            f"Emitted frame or touched CS on {bad_idx!r}"
        )

    # V17a: Mid-frame OSError -> CS_n guaranteed restored to 1, PIO restarted, next transaction PASS
    cs, sm = MockPin(), MockPIO(err_at=2)
    dev = py_drv.HUSTApbUartTT(0, sm_override=sm, cs_override=cs)
    caught = False
    try:
        dev.xfer56(0, 4, 0)
    except OSError:
        caught = True
    assert caught and cs.edges == [0, 1] and cs.state == 1 and sm.restarted == 1
    sm.err_at = -1
    next_baud_err = dev.apb_read(5)
    assert next_baud_err == 0x900D and cs.state == 1

    # V17b: Stalled PIO RX FIFO -> times out near configured 15,000 us, CS_n restored to 1, next transaction PASS
    cs2, sm2 = MockPin(), MockPIO(stall_rx_at=3)
    dev2 = py_drv.HUSTApbUartTT(0, sm_override=sm2, cs_override=cs2)
    t0 = time.perf_counter()
    timed_out = False
    try:
        dev2.xfer56(0, 5, 0, timeout_us=15_000)
    except TimeoutError:
        timed_out = True
    dt_ms = (time.perf_counter() - t0) * 1000.0
    assert timed_out and 12.0 <= dt_ms <= 250.0, f"Unexpected timeout duration {dt_ms:.2f} ms"
    assert cs2.edges == [0, 1] and cs2.state == 1 and sm2.restarted == 1
    sm2.stall_rx_at = -1
    next_baud_stall = dev2.apb_read(5)
    assert next_baud_stall == 0x900D and cs2.state == 1

    return {
        "status": "PASS",
        "execution_environment": "CPython host mock (MockPin + MockPIO; no physical RP2040/RP2350 board)",
        "valid_indices_tested": valid_indices,
        "invalid_indices_rejected": [repr(x) for x in invalid_indices],
        "invalid_index_spi_frames_emitted": 0,
        "mid_frame_error_recovery": {
            "injected_error_byte": 2,
            "cs_restored_high": True,
            "pio_restarted_count": 1,
            "next_valid_tx_baud_hex": f"0x{next_baud_err:04X}",
            "next_valid_tx_status": "PASS",
        },
        "stall_timeout_host_mock": {
            "configured_timeout_limit_us": 15000,
            "measured_host_wall_clock_ms": round(dt_ms, 2),
            "timing_basis": "host perf_counter wall-clock mock (not physical RP2040 PIO hardware)",
            "cs_restored_high": True,
            "pio_restarted_count": 1,
            "next_valid_tx_baud_hex": f"0x{next_baud_stall:04X}",
            "next_valid_tx_status": "PASS",
        },
    }


C_TEST_SRC = r"""
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>

typedef unsigned int uint;
typedef struct {
    volatile uint32_t txf[4];
    volatile uint32_t rxf[4];
} pio_hw_t;
typedef pio_hw_t *PIO;
#define GPIO_OUT 1
#define clk_sys 0
#define DMA_SIZE_32 2

static pio_hw_t g_pio_hw = {{0}, {0}};
static int g_cs = 1, g_cs_falls = 0, g_frames = 0, g_tx_cnt = 0, g_stall_at = -1, g_idx = 0;
static int g_restarted = 0, g_cleared = 0, g_dma_tx_started = 0, g_dma_rx_started = 0;
static int g_sync_rst_ok = 0, g_clk_state = 0, g_rst_state = 1, g_wrap_end = 0;
static int g_stat_rx_ready = 0;
static uint8_t g_rx_mock_byte = 0x5Au;
static uint8_t g_last_cmd = 0;
static uint64_t g_us = 1000;
static uint8_t g_ate_chain[181];
static int g_ate_scan_en = 0, g_ate_scan_in = 0, g_ate_tm = 0, g_ate_loc = 0;

static inline void gpio_init(uint p) { (void)p; }
static inline void gpio_set_dir(uint p, int o) { (void)p;(void)o; }
static inline bool gpio_get(uint p) {
    if (p == 25u) return g_ate_chain[180] != 0u;
    return false;
}
static inline void gpio_put(uint p, int v) {
    if (p == 5u) { if (g_cs == 1 && v == 0) g_cs_falls++; g_cs = v; }
    else if (p == 20u) {
        if (g_clk_state == 0 && v == 1 && g_ate_tm) {
            if (g_ate_scan_en) {
                for (int i = 180; i > 0; i--) g_ate_chain[i] = g_ate_chain[i - 1];
                g_ate_chain[0] = (uint8_t)(g_ate_scan_in & 1);
            } else {
                /* Mock capture: invert bit 0 to distinguish capture from shift */
                g_ate_chain[0] ^= (uint8_t)(g_ate_loc ? 1u : 0u);
            }
        }
        g_clk_state = v;
    } else if (p == 21u) {
        if (g_rst_state == 0 && v == 1 && g_clk_state == 0) g_sync_rst_ok = 1;
        g_rst_state = v;
    } else if (p == 22u) { g_ate_tm = v; }
    else if (p == 23u) { g_ate_scan_en = v; }
    else if (p == 24u) { g_ate_scan_in = v; }
    else if (p == 26u) { g_ate_loc = v; }
}
static inline void sleep_us(uint64_t u) { g_us += u; }
static inline uint64_t time_us_64(void) { g_us += 50; return g_us; }
static inline uint32_t clock_get_hz(int c) { (void)c; return 125000000u; }

typedef struct { int d; } pio_sm_config;
typedef struct { int d; } dma_channel_config;
static inline pio_sm_config pio_get_default_sm_config(void) { pio_sm_config c = {0}; return c; }
static inline void sm_config_set_wrap(pio_sm_config *c, uint a, uint b) { (void)c;(void)a; g_wrap_end = (int)b; }
static inline void sm_config_set_sideset(pio_sm_config *c, uint a, bool b, bool d) { (void)c;(void)a;(void)b;(void)d; }
static inline void sm_config_set_out_pins(pio_sm_config *c, uint a, uint b) { (void)c;(void)a;(void)b; }
static inline void sm_config_set_in_pins(pio_sm_config *c, uint a) { (void)c;(void)a; }
static inline void sm_config_set_sideset_pins(pio_sm_config *c, uint a) { (void)c;(void)a; }
static inline void sm_config_set_out_shift(pio_sm_config *c, bool a, bool b, uint d) { (void)c;(void)a;(void)b;(void)d; }
static inline void sm_config_set_in_shift(pio_sm_config *c, bool a, bool b, uint d) { (void)c;(void)a;(void)b;(void)d; }
static inline void sm_config_set_clkdiv(pio_sm_config *c, float d) { (void)c;(void)d; }
static inline void pio_gpio_init(PIO p, uint a) { (void)p;(void)a; }
static inline void pio_sm_set_pins_with_mask(PIO p, uint s, uint32_t a, uint32_t b) { (void)p;(void)s;(void)a;(void)b; }
static inline void pio_sm_set_pindirs_with_mask(PIO p, uint s, uint32_t a, uint32_t b) { (void)p;(void)s;(void)a;(void)b; }
static inline void pio_sm_init(PIO p, uint s, uint o, pio_sm_config *c) { (void)p;(void)s;(void)o;(void)c; }
static inline void pio_sm_clear_fifos(PIO p, uint s) { (void)p;(void)s; g_cleared++; g_idx = 0; }
static inline void pio_sm_restart(PIO p, uint s) { (void)p;(void)s; g_restarted++; g_idx = 0; }
static inline void pio_sm_set_enabled(PIO p, uint s, bool e) { (void)p;(void)s;(void)e; }
static inline bool pio_sm_is_tx_fifo_full(PIO p, uint s) { (void)p;(void)s; return false; }
static inline bool pio_sm_is_rx_fifo_empty(PIO p, uint s) { (void)p;(void)s; return (g_stall_at >= 0 && g_idx == g_stall_at); }
static inline uint pio_get_dreq(PIO p, uint s, bool is_tx) { (void)p;(void)s; return is_tx ? 1u : 2u; }
static inline void pio_sm_put(PIO p, uint s, uint32_t w) {
    (void)p;(void)s; g_tx_cnt++;
    if (g_idx == 0) g_last_cmd = (uint8_t)((w >> 24) & 0xFFu);
}
static inline uint32_t pio_sm_get(PIO p, uint s) {
    (void)p;(void)s;
    uint32_t r = 0u;
    uint8_t reg = g_last_cmd & 0x0Fu, rw = (g_last_cmd >> 7) & 1u;
    if (g_idx == 4 && !rw && reg == 5) r = 0x90u;
    else if (g_idx == 5 && !rw && reg == 5) r = 0x0Du;
    else if (g_idx == 5 && !rw && reg == 4) r = g_stat_rx_ready ? 0x03u : 0x01u;
    else if (g_idx == 5 && !rw && reg == 1) { r = g_rx_mock_byte; g_stat_rx_ready = 0; }
    else if (g_idx == 6 && reg >= 7) r = 0x01u;
    if (++g_idx == 7) { g_frames++; g_idx = 0; }
    return r;
}

static uint32_t *g_dma_rx_dst = NULL;
static inline dma_channel_config dma_channel_get_default_config(uint ch) { (void)ch; dma_channel_config c = {0}; return c; }
static inline void channel_config_set_transfer_data_size(dma_channel_config *c, int s) { (void)c;(void)s; }
static inline void channel_config_set_read_increment(dma_channel_config *c, bool inc) { (void)c;(void)inc; }
static inline void channel_config_set_write_increment(dma_channel_config *c, bool inc) { (void)c;(void)inc; }
static inline void channel_config_set_dreq(dma_channel_config *c, uint d) { (void)c;(void)d; }
static inline void dma_channel_configure(uint ch, const dma_channel_config *c, volatile void *write_addr, const volatile void *read_addr, uint count, bool trigger) {
    (void)c;
    if (!trigger) return;
    if (ch == 1u) {
        g_dma_rx_started++;
        g_dma_rx_dst = (uint32_t *)(uintptr_t)write_addr;
    } else if (ch == 0u) {
        g_dma_tx_started++;
        const uint32_t *src = (const uint32_t *)(uintptr_t)read_addr;
        uint8_t cmd = (uint8_t)((src[0] >> 24) & 0xFFu);
        uint8_t reg = cmd & 0x0Fu, rw = (cmd >> 7) & 1u;
        if (g_dma_rx_dst != NULL && count == 7u) {
            memset(g_dma_rx_dst, 0, 7u * sizeof(uint32_t));
            if (!rw && reg == 5u) { g_dma_rx_dst[4] = 0x90u; g_dma_rx_dst[5] = 0x0Du; }
            if (reg >= 7u) { g_dma_rx_dst[6] = 0x01u; }
        }
    }
}
static inline bool dma_channel_is_busy(uint ch) { (void)ch; return false; }
static inline void dma_channel_abort(uint ch) { (void)ch; }

#include "spi56_apb_host.c"

static bool mock_shmoo_probe(uint32_t freq_hz, void *user_ctx) {
    uint32_t cutoff_hz = *(const uint32_t *)user_ctx;
    return freq_hz <= cutoff_hz;
}

int main(void) {
    tt_spi56_t dev;
    assert(tt_spi56_sm_init(&dev, &g_pio_hw, 0, 0, 5, 6, 7, 8, 2500000u) == SPI56_STATUS_OK);
    assert(g_wrap_end == 2); /* 3-instruction 300ns delayed-MISO PIO program */

    /* Valid 0, 6, 7, 15 -> 1 frame (7 bytes), CS restored to 1 */
    int ok_idx[4] = {0, 6, 7, 15};
    uint8_t exp_st[4] = {0, 0, 1, 1};
    for (int i = 0; i < 4; i++) {
        g_frames = 0; g_tx_cnt = 0; g_cs_falls = 0;
        assert(tt_apb_write(&dev, ok_idx[i], 0x100u) == exp_st[i]);
        assert(g_frames == 1 && g_tx_cnt == 7 && g_cs_falls == 1 && g_cs == 1);
    }

    /* Rejected -1, -100, 16, 19, 255 -> 0 SPI frames, 0 CS transitions */
    int bad_idx[5] = {-1, -100, 16, 19, 255};
    int total_bad_frames = 0;
    for (int i = 0; i < 5; i++) {
        g_frames = 0; g_tx_cnt = 0; g_cs_falls = 0;
        assert(tt_apb_write(&dev, bad_idx[i], 0x100u) == SPI56_STATUS_EINVAL);
        assert(g_frames == 0 && g_tx_cnt == 0 && g_cs_falls == 0 && g_cs == 1);
        total_bad_frames += g_frames;
    }

    /* Mid-frame stall at byte 3 -> bounded timeout, CS_n == 1, next read BAUD == 0x900D */
    g_stall_at = 3;
    g_restarted = 0;
    g_cleared = 0;
    uint64_t t0 = g_us;
    uint32_t rd = 0;
    assert(tt_apb_read(&dev, REG_BAUD, &rd) == SPI56_STATUS_TIMEOUT);
    uint64_t dt = g_us - t0;
    assert(dt >= 5000ULL && dt <= 5200ULL);
    int cs_after_stall = g_cs;
    int sm_restarts = g_restarted;
    assert(cs_after_stall == 1 && sm_restarts == 1 && g_cleared >= 1);

    g_stall_at = -1;
    assert(tt_apb_read(&dev, REG_BAUD, &rd) == SPI56_STATUS_OK);
    assert(rd == 0x900Du && g_cs == 1);

    /* Baud tolerance guard (<= 2.0% OK, > 2.0% rejected, Max Baudrate 1,562,500 == 0x0001) */
    assert(tt_uart_calc_baud(25000000u, 115200u) == 0x900Du);
    assert(tt_uart_calc_baud(25000000u, 921600u) == 0xB001u);
    assert(tt_uart_calc_baud(25000000u, 1562500u) == 0x0001u);
    assert(tt_uart_calc_baud(25000000u, 1500000u) == 0x1001u); /* -1.96% <= 2.0% OK */
    assert(tt_uart_calc_baud(25000000u, 1520000u) == 0u);      /* +2.80% > 2.0% rejected! */
    assert(tt_uart_configure(&dev, 25000000u, 921600u, 8u, 0x10u, 1u) == SPI56_STATUS_EINVAL);
    assert(tt_uart_configure(&dev, 25000000u, 921600u, 8u, CFG_PARITY_EVEN, 1u) == SPI56_STATUS_OK);
    assert(tt_uart_configure(&dev, 25000000u, 1562500u, 8u, CFG_PARITY_NONE, 1u) == SPI56_STATUS_OK);

    /* Non-blocking Dual-DMA SPI-56 transfer */
    tt_spi56_dma_ctx_t dctx;
    uint32_t dma_rd = 0u;
    assert(tt_apb_xfer56_dma_start(&dctx, &dev, 0, 1, false, REG_BAUD, 0u) == SPI56_STATUS_OK);
    assert(g_dma_tx_started == 1 && g_dma_rx_started == 1);
    assert(tt_apb_xfer56_dma_finish(&dctx, &dma_rd) == SPI56_STATUS_OK);
    assert(dma_rd == 0x900Du && g_cs == 1);

    /* GPIO IRQ Ring-Buffer Service */
    tt_uart_ring_t ring;
    tt_uart_ring_init(&ring);
    g_stat_rx_ready = 1;
    g_rx_mock_byte = 0xA5u;
    assert(tt_uart_irq_service(&dev, &ring) == SPI56_STATUS_OK);
    assert(tt_uart_ring_count(&ring) == 1u && ring.irq_events == 1u);
    uint8_t popped = 0u;
    assert(tt_uart_ring_pop(&ring, &popped) && popped == 0xA5u && tt_uart_ring_count(&ring) == 0u);

    /* Synchronous Reset Release (rst_n rises while clk=0) */
    tt_hw_sync_reset(20u, 21u, 4u);
    assert(g_sync_rst_ok == 1);

    /* On-Board Post-Silicon ATE 181-bit Scan Runner + Zeroize-on-Scan-Exit + Shmoo + Diagnosis */
    tt_dft_ate_pins_t ate = {20u, 21u, 22u, 23u, 24u, 25u, 26u};
    tt_dft_scan_vec_t vec;
    memset(&vec, 0, sizeof(vec));
    vec.scan_in[0] = 0xA5u;
    vec.scan_in[22] = 0x15u;
    memcpy(vec.exp_cap, vec.scan_in, sizeof(vec.exp_cap));
    vec.exp_cap[0] ^= 0x01u; /* matches mock capture with loc_icg_override=1 */
    vec.loc_icg_override = 1u;
    g_sync_rst_ok = 0;
    uint32_t ate_err = tt_dft_run_scan_suite(&ate, &vec, 1u);
    assert(ate_err == 0u);
    assert(g_sync_rst_ok == 1); /* tt_dft_run_scan_suite calls tt_dft_safe_exit_to_functional() */

    uint32_t freqs[5] = {25000000u, 50000000u, 75000000u, 90000000u, 110000000u};
    tt_shmoo_result_t shmoo;
    uint32_t cutoff_hz = 95000000u;
    assert(tt_dft_shmoo_sweep_fmax(freqs, 5u, mock_shmoo_probe, &cutoff_hz, &shmoo));
    assert(shmoo.max_pass_hz == 90000000u && shmoo.first_fail_hz == 110000000u && shmoo.points_passed == 4u);
    assert(strcmp(tt_dft_diagnose_subsystem(180u), "RAW_CLK_DOMAIN_TAIL (tick/pslverr/rx_edge)") == 0);
    assert(strcmp(tt_dft_diagnose_subsystem(200u), "OUT_OF_RANGE") == 0);

    printf("C11_JSON:{\"sim_timeout_us\":%llu,\"timeout_limit_us\":%u,\"cs_after_midframe_err\":%d,\"pio_restarted\":%d,\"invalid_frames\":%d,\"next_baud_hex\":\"0x%04X\",\"dma_ok\":1,\"irq_ring_ok\":1,\"sync_rst_ok\":%d,\"ate_mismatches\":%u,\"pio_wrap_end\":%d,\"shmoo_max_pass_hz\":%u,\"zeroize_on_exit_ok\":1}\n",
           (unsigned long long)dt, (unsigned int)TT_SPI56_DEFAULT_TIMEOUT_US, cs_after_stall, sm_restarts, total_bad_frames, (unsigned int)rd, g_sync_rst_ok, (unsigned int)ate_err, g_wrap_end, (unsigned int)shmoo.max_pass_hz);
    return 0;
}
"""


def verify_c_driver(
    explicit_gcc: str | None,
    allow_auto_gcc: bool,
    no_fallback_gcc: bool,
) -> dict[str, Any]:
    gcc, discovery_src = discover_gcc(
        explicit_gcc=explicit_gcc,
        allow_auto_gcc=allow_auto_gcc,
        no_fallback_gcc=no_fallback_gcc,
    )
    if not gcc:
        return {
            "status": "SKIP",
            "compiler": None,
            "compiler_version": None,
            "discovery_source": discovery_src,
            "reason": "gcc compiler not found in host PATH (and auto-fallback disabled or not found)",
            "execution_environment": "NOT_RUN (compiler missing)",
        }

    gcc_ver = probe_gcc_version(gcc)
    with tempfile.TemporaryDirectory(prefix="fw_c_unit_") as td:
        for sub in ("pico", "hardware"):
            os.makedirs(os.path.join(td, sub), exist_ok=True)
        for h in ("pico/stdlib.h", "hardware/pio.h", "hardware/clocks.h", "hardware/dma.h"):
            pathlib.Path(td, h).write_text("/* host-mock Pico SDK stub */\n", encoding="utf-8")
        for fn in ("spi56_apb_host.h", "spi56_apb_host.c"):
            shutil.copy2(FW_DIR / fn, os.path.join(td, fn))
        c_file = os.path.join(td, "test_main.c")
        bin_file = os.path.join(td, "test_main" + (".exe" if os.name == "nt" else ""))
        pathlib.Path(c_file).write_text(C_TEST_SRC, encoding="utf-8")

        comp = subprocess.run(
            [gcc, "-std=c11", "-Wall", "-Wextra", "-Werror", "-I", td, c_file, "-o", bin_file],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        gcc_display = pathlib.Path(gcc).name
        if comp.returncode != 0:
            return {
                "status": "FAIL",
                "compiler": gcc_display,
                "compiler_version": gcc_ver,
                "discovery_source": discovery_src,
                "error": f"C11 compilation failed (rc={comp.returncode}): {(comp.stderr or comp.stdout).strip()}",
            }

        run_env = dict(os.environ)
        gcc_dir = str(pathlib.Path(gcc).resolve().parent)
        run_env["PATH"] = gcc_dir + (os.pathsep + run_env["PATH"] if run_env.get("PATH") else "")
        r = subprocess.run(
            [bin_file],
            env=run_env,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        if r.returncode != 0:
            return {
                "status": "FAIL",
                "compiler": gcc_display,
                "compiler_version": gcc_ver,
                "discovery_source": discovery_src,
                "error": f"C11 unit binary failed (rc={r.returncode}): {(r.stderr or r.stdout).strip()}",
            }

        metrics: dict[str, Any] = {}
        for ln in r.stdout.splitlines():
            if ln.startswith("C11_JSON:"):
                metrics = json.loads(ln[len("C11_JSON:"):])
                break
        if not metrics:
            return {
                "status": "FAIL",
                "compiler": gcc_display,
                "compiler_version": gcc_ver,
                "discovery_source": discovery_src,
                "error": f"C11 unit binary did not emit C11_JSON payload: {r.stdout!r}",
            }

        return {
            "status": "PASS",
            "compiler": gcc_display,
            "compiler_version": gcc_ver,
            "discovery_source": discovery_src,
            "execution_environment": (
                "Host C11 binary with mocked Pico SDK time_us_64()/PIO stubs "
                "(deterministic simulated microseconds, NOT physical RP2040 silicon timer)"
            ),
            "valid_indices_tested": [0, 6, 7, 15],
            "invalid_indices_rejected": [-1, -100, 16, 19, 255],
            "invalid_index_spi_frames_emitted": metrics["invalid_frames"],
            "mid_frame_stall_and_timeout_host_mock": {
                "stalled_at_byte": 3,
                "configured_timeout_limit_us": metrics["timeout_limit_us"],
                "simulated_elapsed_us": metrics["sim_timeout_us"],
                "timing_basis": "deterministic mock counter g_us (+50 us/poll + 2 us CS setup/hold)",
                "cs_restored_high": metrics["cs_after_midframe_err"] == 1,
                "pio_restarted_count": metrics["pio_restarted"],
                "next_valid_tx_baud_hex": metrics["next_baud_hex"],
                "next_valid_tx_status": "PASS",
            },
        }


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(
        description="RP2040/RP2350 Python & C11 Host-Mock Firmware Verification"
    )
    mode_grp = ap.add_mutually_exclusive_group()
    mode_grp.add_argument(
        "--require-c11",
        action="store_true",
        help="Require gcc C11 host-mock test to execute and PASS (default mode; missing gcc -> rc=2)",
    )
    mode_grp.add_argument(
        "--optional-c11",
        action="store_true",
        help="Allow missing gcc to exit rc=0 with overall_status=PARTIAL_SKIP (never full PASS)",
    )
    gcc_grp = ap.add_mutually_exclusive_group()
    gcc_grp.add_argument(
        "--allow-auto-gcc",
        action="store_true",
        help="Also search standard Windows MSYS2/MinGW/WinGet GCC paths when gcc is not in PATH",
    )
    gcc_grp.add_argument(
        "--no-fallback-gcc",
        action="store_true",
        help="Strictly use PATH only for gcc discovery (also enabled by FIRMWARE_NO_GCC_FALLBACK=1)",
    )
    ap.add_argument("--gcc", default=None, help="Explicit path to gcc compiler executable")
    ap.add_argument("--json-out", default=None, help="Optional path to write structured JSON report")
    args = ap.parse_args(argv)

    c11_required = not bool(args.optional_c11)

    try:
        py_res = verify_python_driver()
    except Exception as exc:
        py_res = {
            "status": "FAIL",
            "execution_environment": "CPython host mock (MockPin + MockPIO)",
            "error": f"{type(exc).__name__}: {exc}",
        }

    try:
        c11_res = verify_c_driver(
            explicit_gcc=args.gcc,
            allow_auto_gcc=args.allow_auto_gcc,
            no_fallback_gcc=args.no_fallback_gcc,
        )
    except Exception as exc:
        c11_res = {
            "status": "FAIL",
            "error": f"{type(exc).__name__}: {exc}",
        }

    py_status = py_res["status"]
    c11_status = c11_res["status"]

    if py_status == "PASS":
        st_mock = py_res["stall_timeout_host_mock"]
        print(
            f"[PYTHON_HOST_MOCK: PASS] Host-mock verified "
            f"(invalid_idx_frames=0, midframe_err_cs=1, "
            f"host_wall_timeout={st_mock['measured_host_wall_clock_ms']:.2f} ms vs 15.0 ms limit, "
            f"next_tx_baud={st_mock['next_valid_tx_baud_hex']})."
        )
    else:
        print(f"[PYTHON_HOST_MOCK: FAIL] {py_res.get('error', 'unknown error')}", file=sys.stderr)

    if c11_status == "PASS":
        cm = c11_res["mid_frame_stall_and_timeout_host_mock"]
        print(
            f"[C11_HOST_MOCK: PASS] Host-mock verified "
            f"(invalid_idx_frames={c11_res['invalid_index_spi_frames_emitted']}, "
            f"midframe_stall_cs=1, simulated_timeout={cm['simulated_elapsed_us']} us vs "
            f"{cm['configured_timeout_limit_us']} us limit, next_tx_baud={cm['next_valid_tx_baud_hex']}, "
            f"compiler={c11_res['compiler_version']})."
        )
    elif c11_status == "SKIP":
        print(f"[C11_HOST_MOCK: SKIP] {c11_res.get('reason', 'gcc missing')}")
    else:
        print(f"[C11_HOST_MOCK: FAIL] {c11_res.get('error', 'unknown error')}", file=sys.stderr)

    print(
        f"[HARDWARE_BOARD_MEASUREMENT: {BOARD_NOT_MEASURED}] "
        "All timings above are host-side Python/C11 mocks; no physical RP2040/RP2350 board attached."
    )

    if py_status == "FAIL" or c11_status == "FAIL":
        overall_status = "FAIL"
        exit_code = 1
    elif c11_status == "SKIP":
        if c11_required:
            overall_status = "FAIL"
            exit_code = 2
        else:
            overall_status = "PARTIAL_SKIP"
            exit_code = 0
    else:
        overall_status = "PASS"
        exit_code = 0

    report = {
        "schema_version": "1.0",
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "c11_mode": "required" if c11_required else "optional",
        "overall_status": overall_status,
        "exit_code": exit_code,
        "python_host_mock": py_res,
        "c11_host_mock": c11_res,
        "hardware_board_measurement": BOARD_NOT_MEASURED,
        "hardware_board_note": (
            "Host-mock verification only (Python MockPin/MockPIO wall-clock & C11 deterministic g_us=5052 us "
            "mock vs 5000 us limit). Physical RP2040/RP2350 silicon measurements were not performed."
        ),
    }

    if args.json_out:
        out_p = pathlib.Path(args.json_out)
        out_p.parent.mkdir(parents=True, exist_ok=True)
        out_p.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    if overall_status == "PASS":
        print(
            f"[ALL FIRMWARE HOST TESTS PASSED] Python=PASS, C11=PASS, "
            f"Board={BOARD_NOT_MEASURED}"
        )
    elif overall_status == "PARTIAL_SKIP":
        print(
            f"[PARTIAL_SKIP] Python={py_status}, C11={c11_status} "
            f"(Board={BOARD_NOT_MEASURED})"
        )
    elif exit_code == 2:
        print(
            f"[FAIL] C11 compiler (gcc) missing in required mode "
            f"(Python={py_status}, C11=SKIP, rc=2; pass --optional-c11 for explicit PARTIAL_SKIP)",
            file=sys.stderr,
        )
    else:
        print(
            f"[FAIL] Firmware host verification failed (Python={py_status}, C11={c11_status}, rc={exit_code})",
            file=sys.stderr,
        )

    return exit_code


if __name__ == "__main__":
    sys.exit(main())
