<!---
This file is used to generate the Tiny Tapeout project datasheet.
--->

## How it works

`tt_um_hust_apb_uart` integrates an **AMBA APB4 UART peripheral** (`apb_uart` core) with a **56-bit SPI Mode 0 Slave-to-APB4 Master bridge** (`spi2apb`), operating in a single synchronous `25 MHz` (`40 ns`) clock domain (`clk`) with asynchronous active-low reset (`rst_n`):

- **16-bit Q12.4 Fractional Baud Generator (`baud_gen`):** Supports 11 verified baud rates from `2,400` to `1,562,500` bps at `25 MHz` using a 12-bit integer divider `div_int[11:0]` and 4-bit fractional divider `div_frac[3:0]`. Mandatory rates (`2,400..115,200` bps, default `BAUD = 0x900D` for `115,200` bps) achieve `|error| <= 0.0065%`, high-speed rates (`230,400 / 460,800 / 921,600` bps) stay within `< 0.5%`, and the maximum hardware rate `1,562,500` bps (`BAUD = 0x0001`, `16 clk/bit`) operates with `0.00%` divider error. When both TX and RX are idle, the counter parks cleanly to save dynamic power.
- **Full-Duplex UART TX & RX (`uart_tx`, `uart_rx`):** Supports all 24 frame configurations (`5/6/7/8` data bits, `None/Even/Odd` parity, `1/2` stop bits), hardware `RTS_n`/`CTS_n` flow control, 2-FF CDC synchronizers (`sync_2ff`), `< 0.4`-bit start-bit glitch filtering, and 3-sample majority voting across intra-bit ticks (`±3.5%` clock mismatch tolerance on back-to-back `8E2` frames).
- **APB4 Register File (`apb_regs`):** 7 memory-mapped 32-bit registers (`TXDATA`, `RXDATA`, `CFG`, `CTRL`, `STAT`, `BAUD`, `IER`) at offsets `0x00..0x18`, byte-lane strobe (`pstrb[3:0]`) support, protocol/configuration error checking (`pslverr` conditions `E1`–`E5`), synchronous `CTRL.soft_rst`, and a registered interrupt output (`irq`).
- **56-bit SPI-to-APB4 Bridge (`spi2apb`):** SPI Mode 0 (`CPOL=0, CPHA=0`, MSB-first, `f_SCLK <= 2.5 MHz`). Each 7-byte frame transfers `[B0: {rw, 3'b000, addr[5:2]}] [B1: turnaround] [B2..B5: 32-bit data] [B6: {6'd0, cmd_err, pslverr}]` with `spi_cs_n` held low across all 56 bits.
- **Gate-Level DFT Scan Chain & Physical Implementation:** Behavioral `rtl/` remains clean and scan-free, while `src/tt_um_hust_apb_uart.v` maps all `181` non-CDC flip-flops into a physically ordered scan chain (`sdfrtp_1` / `sdfstp_1`) with `8` `sdlclkp_2` clock-gating cells (`177/181` FFs gated), `8` `dlxtn_1` inter-domain lockup latches, and scan-shift output isolation (`99.24%` Stuck-At coverage, `225` vectors; `93.26%` Transition Delay coverage). Implemented on a `1x1` Sky130A tile (`161.00 x 111.52 um`, `1,412` standard cells, `73.57%` utilization, `45.0 uW` VCD idle / `73.6 uW` VCD active power at `25 MHz`, `Fmax = 90.29 MHz` across all 9 post-route PVT/RC corners, `0` DRC / `0` LVS / `0` Antenna violations).

## How to test

1. Drive `clk = 25 MHz`, assert `rst_n = 0` for at least 3 clock cycles, then release `rst_n = 1`. Keep `ui[7:5] = 3'b000` (`test_mode = 0`) for normal operation.
2. Connect an RP2040/RP2350 controller running the PIO SPI-56 driver (`firmware/rp2040_pio_spi56.py` for MicroPython or `firmware/spi56_apb_host.c` + `firmware/spi56.pio` for the Pico C11 SDK) to `ui[2]=spi_cs_n`, `ui[3]=spi_sclk`, `ui[4]=spi_mosi`, and `uo[2]=spi_miso`.
3. Read `BAUD` (`cmd = 0x05`) and check `rdata = 0x0000900D`, `status = 0x00` (or write `BAUD = 0x0001` via `cmd = 0x85` to run at the `1,562,500` bps maximum baud rate).
4. Write `CFG = 0x03` (`8N1`, `cmd = 0x82`), `IER = 0x02` (`rx_done_ie`, `cmd = 0x86`), `TXDATA = 0x41` (`'A'`, `cmd = 0x80`), and `CTRL = 0x01` (`start_tx`, `cmd = 0x83`). With `uo[0] (tx)` looped back to `ui[0] (rx)` and `uo[1] (rts_n)` to `ui[1] (cts_n)`, `uo[6] (irq)` asserts upon reception; reading `RXDATA` (`cmd = 0x01`) returns `0x41` and clears `irq`.

## External hardware

- RP2040 / RP2350 microcontroller on the Tiny Tapeout Demo Board (PIO SPI56 + GPIO interrupt).
- Optional `3.3 V` USB-UART adapter (e.g., FT232H / CP2102N) connected to `ui[0]` (`rx`), `uo[0]` (`tx`), `ui[1]` (`cts_n`), and `uo[1]` (`rts_n`).
