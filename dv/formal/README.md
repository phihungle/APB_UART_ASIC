# Formal Verification (`dv/formal/` — `SymbiYosys + yices-smt2`)

Unbounded formal property verification (`BMC + k-induction` and `cover`) for the RTL modules in `rtl/` and `rtl/wrapper/spi2apb.v`.

## Formal Suites (`63/63` invariants, `12/12` cover points)

| Suite | Config & Harness | Target Modules | Invariants | Cover | Scope |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **1. `apb_uart` Core** | [`apb_uart_core.sby`](apb_uart_core.sby) · [`formal_apb_uart.sv`](formal_apb_uart.sv) | `apb_uart`, `apb_regs`, `baud_gen`, `uart_tx`, `uart_rx`, `sync_2ff` | `21/21` | `4/4` | Unreachability of unused FSM encodings (`uart_tx` `{6,7}`, `uart_rx` `{5,6,7}`), idle `baud_gen` clock parking (`tick == 0`), `baud_reg[11:0] != 0`, `E1..E5` `pslverr` rules, `soft_rst` priority, and simultaneous `RXDATA` read + frame completion. |
| **2. `spi2apb` Bridge** | [`spi2apb_bridge.sby`](spi2apb_bridge.sby) · [`formal_spi2apb.sv`](formal_spi2apb.sv) | `spi2apb`, `sync_2ff` | `12/12` | `3/3` | AMBA APB4 master protocol compliance (no `{psel, penable} == 2'b01`, stable `paddr/pwrite/pstrb/pwdata` from `SETUP` to `ACCESS`, `spi_miso == 0` when `cs_n_sync == 1`). |
| **3. CDC & DFT Isolation** | [`cdc_rdc_signoff.sby`](cdc_rdc_signoff.sby) · [`formal_cdc_rdc.sv`](formal_cdc_rdc.sv) | Dual-instance `spi2apb` miter & DFT boundary | `13/13` | `2/2` | Zero dropped or duplicated APB transactions under `±1` `pclk` synchronizer skew across `cs_n, sclk, mosi` ($f_{\text{SCLK}} \le f_{\text{pclk}}/10$); scan shift and `uo_out[7]` locked to `0` when `test_mode = 0`. |
| **4. End-to-End `SPI56 -> APB4 -> UART`** | [`e2e_uart_spi.sby`](e2e_uart_spi.sby) · [`formal_e2e_uart_spi.sv`](formal_e2e_uart_spi.sv) | `spi2apb` + `apb_uart` | `17/17` | `3/3` | Full 56-bit SPI to APB4 to UART TX/RX datapath: status byte `B6` `pslverr` reporting, write blocking on `cmd_err = 1`, TX framing, and `< 0.4`-bit RX start glitch filtering. |

## Usage

```bash
python3 -B dv/formal/run_formal_sby.py
```
