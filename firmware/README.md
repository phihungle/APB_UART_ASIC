# RP2040 / RP2350 Host Firmware (`firmware/`)

PIO assembly, MicroPython driver, and Pico C11 SDK library for controlling `tt_um_hust_apb_uart` on the Tiny Tapeout Demo Board over the 56-bit SPI Mode 0 bridge (`f_SCLK <= 2.5 MHz` at `25 MHz` system clock).

## Files

| File | Language | Description |
| :--- | :---: | :--- |
| [`spi56.pio`](spi56.pio) | PIO Assembly | 3-instruction SPI Mode 0 state machine (`300 ns` MISO window at `2.5 MHz`) and synchronous `181`-bit DFT scan shift helper. |
| [`rp2040_pio_spi56.py`](rp2040_pio_spi56.py) | MicroPython | 56-bit SPI-to-APB4 driver supporting all 11 verified baud rates (`2,400..1,562,500` bps at `25 MHz`), register bounds checking (`0..15`), bounded FIFO timeouts with guaranteed `CS_n` recovery, and safe DFT scan exit. |
| [`spi56_apb_host.h`](spi56_apb_host.h) | C11 Header | Register map (`0x00..0x18`), bitmasks (`CFG`, `CTRL`, `STAT`, `BAUD`, `IER`), status flags, and blocking / dual-DMA / IRQ ring-buffer / DFT scan API declarations. |
| [`spi56_apb_host.c`](spi56_apb_host.c) | C11 Source | Pico SDK implementation of 56-bit SPI transfers, Q12.4 `BAUD` calculation (`<= 2.0%` error guard up to `1,562,500` bps = `0x0001`), UART byte helpers, and board-level `181`-bit scan chain testing. |
| [`test_firmware_host.py`](test_firmware_host.py) | Python 3 + GCC | Host-side unit tests using a mock PIO model for MicroPython and `gcc -std=c11 -Wall -Wextra -Werror` with a mock Pico SDK for C11. |

## Host Unit Tests

```bash
python3 -B firmware/test_firmware_host.py --require-c11
# On Windows if MinGW GCC is not on default PATH:
python3 -B firmware/test_firmware_host.py --require-c11 --allow-auto-gcc
```
