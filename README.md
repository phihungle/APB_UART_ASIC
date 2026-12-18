# AMBA APB4 UART with 56-bit SPI Bridge and DFT Scan Chain (Sky130A)

Full-duplex AMBA APB4 UART peripheral (`apb_uart`) and Tiny Tapeout `1x1` ASIC wrapper (`tt_um_hust_apb_uart`) implemented in SkyWater 130 nm (`sky130_fd_sc_hd`) at `25 MHz` (`40 ns` single synchronous clock domain).

## Overview

The design is packaged at two integration levels:

1. **Core Peripheral (`rtl/apb_uart.v`):** Zero-wait-state 32-bit AMBA APB4 slave (`pready = 1`) with 16 standard ports:
   - **Q12.4 Fractional Baud Generator (`baud_gen.v`):** `16x` oversampling across 11 verified baud rates from `2,400` to `1,562,500` bps at `25 MHz` (`<= 0.0065%` divider error across `2,400..115,200` bps; `< 0.5%` at `230,400 / 460,800 / 921,600` bps; `0.00%` at the `1,562,500` bps hardware limit with `BAUD = 0x0001`, `16 pclk/bit`). Automatically parks when both TX and RX are idle.
   - **Full-Duplex Transceiver (`uart_tx.v`, `uart_rx.v`):** All 24 frame formats (`5..8` data bits, `None/Odd/Even` parity, `1..2` stop bits), hardware `rts_n` / `cts_n` flow control, 2-FF input synchronizers (`sync_2ff.v`), `< 0.4`-bit start-bit glitch rejection, and 3-sample majority voting (`±3.5%` baud mismatch tolerance).
   - **APB4 Register File (`apb_regs.v`):** 7 memory-mapped registers (`TXDATA`, `RXDATA`, `CFG`, `CTRL`, `STAT`, `BAUD`, `IER` at offsets `0x000..0x018`), byte-lane strobe (`pstrb[3:0]`) support, slave error generation (`pslverr` conditions `E1..E5`), synchronous `CTRL.soft_rst`, and a registered active-high `irq` output.
2. **Tiny Tapeout ASIC Wrapper (`rtl/wrapper/tt_um_hust_apb_uart.v` & `src/tt_um_hust_apb_uart.v`):**
   - **56-bit SPI-to-APB4 Bridge (`spi2apb.v`):** SPI Mode 0 slave (`CPOL=0, CPHA=0`, MSB-first, `f_SCLK <= 2.5 MHz`) paired with RP2040/RP2350 PIO MicroPython and Pico C11 SDK host drivers (`firmware/`).
   - **Gate-Level DFT Scan Chain:** Behavioral `rtl/` remains scan-free while `src/tt_um_hust_apb_uart.v` chains all `181` non-CDC flip-flops (`sdfrtp_1` / `sdfstp_1`) with physical scan reordering, `8` `sdlclkp_2` clock-gating cells (`177/181` FFs gated), `8` `dlxtn_1` inter-domain lockup latches, and scan-shift output isolation.

## Repository Layout

```text
.
├── rtl/            # Behavioral Verilog RTL (apb_uart core + wrapper/spi2apb, tt_um_hust_apb_uart)
├── src/            # Gate-level scan-inserted netlist (tt_um_hust_apb_uart.v) and Tiny Tapeout config.json
├── dv/             # SystemVerilog verification environment, SVA, SymbiYosys formal, DFT, mutations & dv/reports/
├── test/           # Cocotb testbench (behavioral RTL, pre-PnR src/, and post-PnR GATES=yes)
├── asic/           # Sky130A ASIC flow (lint/, constraints/, syn/, dft/, lec/, sta/, pnr/, gls/) & asic/reports/
├── firmware/       # RP2040 / RP2350 56-bit PIO SPI drivers (MicroPython and Pico C11 SDK)
├── docs/           # Specification, verification plan, DFT architecture, ASIC report, and diagrams
├── scripts/        # Netlist sync and EDA automation scripts (Yosys, OpenSTA, EQY, LibreLane, KLayout)
├── Makefile        # Top-level build and verification targets
├── info.yaml       # Tiny Tapeout project metadata (yaml_version: 6)
└── LICENSE         # Apache-2.0 License
```

## Implementation & Verification Summary

| Stage | Toolchain | Result |
| :--- | :--- | :--- |
| **Static RTL Lint** | `Verilator`, `Yosys`, `lint_audit.py` | `8/8` RTL files clean (`0` errors, `0` warnings, `0` inferred latches). |
| **Functional & Formal Verification** | `QuestaSim`, `SymbiYosys`, `Cocotb` | SystemVerilog suites (`public` `20/20`, `doi` `44/44`, `bonus` `6/6`, `shadow_h` `11/11`, `hidden` `108/108` across `11 x 24 = 264` frame/baud combinations up to `1,562,500` bps); 3-target Cocotb `9/9` PASS; Formal BMC + k-induction `63/63` safety properties (`12/12` cover). |
| **Code Coverage & Mutation** | `QuestaSim vcover`, `run_mutations.py` | `apb_uart` core raw coverage `98.93%` (`267/271` statements, `114/116` branches, `11/11` FSM states, `20/20` transitions; `100%` after formal UNR exclusion); `15/15` RTL mutants killed (`100%`). |
| **Synthesis & Formal Equivalence** | `Yosys 0.70`, `Yosys EQY` | `apb_uart` core: `921` `sky130_fd_sc_hd` cells (`135` FFs, `7,778.71 um^2`). EQY equivalence proven on core (`45/45`), pre-PnR wrapper (`77/77`), and post-PnR netlist (`77/77` at `test_mode = 0`). |
| **DFT Scan Chain & ATPG** | `insert_gate_scan.py`, `run_atpg.py`, `run_tdf_atpg.py` | `181` scan FFs, `8` `sdlclkp_2` ICGs, `8` `dlxtn_1` lockup latches (`2,791.4 um` routed scan wirelength). Stuck-at coverage: `99.24%` (`100%` non-redundant, `225` vectors). Transition delay coverage (`25 MHz`): `74.11%` pure LOC (`578` vectors) / `93.26%` hybrid LOS+LOC (`921` vectors). |
| **Post-Route STA & Power** | `OpenSTA` | • 27-view MMMC (`3` modes x `9` SPEF corners, `±5%` OCV) at `25 MHz`: setup WNS `+26.86 ns` (`max_ss`), hold WNS `+0.0685 ns` (`max_ff`), `0` DRV violations; **`Fmax = 105.39 MHz`** (`nom_ss` reg2reg; `216.22 MHz` `nom_tt`; `90.29 MHz` 9-corner I/O).<br>• Post-PnR 3-corner power (`25 MHz` vectorless): **`SS: 0.490875 mW`**, **`TT: 0.611624 mW`**, **`FF: 0.705159 mW`** ([`asic/reports/sta_postpnr/`](asic/reports/sta_postpnr)).<br>• VCD-annotated power (`nom_tt`, `25 MHz`): **`45.02 uW` idle** / **`73.63 uW` active**. |
| **Physical Layout (GDSII)** | `LibreLane`, `Magic`, `KLayout`, `Netgen` | • `1x1` tile: **Die area `17,954.7 um^2`** (`161.00 x 111.52 um`), **Core area `16,493.3 um^2`**, **Standard cell area `12,134.1 um^2`** (`1,412` cells, `73.57%` utilization, with DFT), `28,419 um` wirelength, `9,193` vias.<br>• `0` Magic DRC, `0` KLayout DRC, `0` Netgen LVS, `0` GDS XOR, `0` antenna violations ([`asic/pnr/tt_um_hust_apb_uart.gds`](asic/pnr/tt_um_hust_apb_uart.gds), [`asic/reports/physical_signoff/`](asic/reports/physical_signoff)). |
| **Post-Layout SDF GLS & Firmware** | `QuestaSim SDF`, `GCC C11` | Core GLS `T01..T20` x 4 passes + `SUITE=public` across `TT/SS/FF` SDF (`60/60` PASS, `0` timing violations); post-PnR wrapper `G5.01..G5.04` (`16/16` PASS); Python & GCC C11 host firmware tests (`100%` PASS). |

## Quick Start

```bash
# 1. Verify scan-netlist SHA-256 sync, static RTL lint, and host firmware unit tests
make sync
python3 -B asic/lint/lint_audit.py
python3 -B firmware/test_firmware_host.py --require-c11

# 2. Run Verilator/Yosys lint and 3-mode Cocotb regression (RTL_PURE, src/, GATES=yes)
make test

# 3. Run SystemVerilog testbench and mutation testing (requires QuestaSim)
python3 -B dv/run_dv.py --suite doi --seeds 1 --cov --clean-runs
python3 -B dv/run_dv.py --suite bonus --seeds 1 --clean-runs
python3 -B dv/run_mutations.py

# 4. Run Yosys synthesis + OpenSTA + EQY LEC and LibreLane Place & Route
make synth
make pnr
```

## Documentation

- [`asic/reports/`](asic/reports): Complete post-synthesis, 9-corner post-PnR STA/power (`power.rpt`), DRC/LVS/XOR, EQY, ATPG, and SDF GLS reports.
- [`dv/reports/`](dv/reports): RTL code coverage, full suite regression CSVs, 15-mutant results, and formal verification summary.
- [`docs/info.md`](docs/info.md): Tiny Tapeout datasheet and pinout guide.
- [`docs/specification.md`](docs/specification.md): Microarchitecture specification, register map, Q12.4 baud table (`2,400..1,562,500` bps), and verification plan.
- [`docs/verification_plan.md`](docs/verification_plan.md): Requirement traceability matrix (`R01..R62`), SystemVerilog testbench, SVA assertions, code coverage, and mutation results.
- [`docs/dft_architecture.md`](docs/dft_architecture.md): Gate-level `181-FF` scan chain architecture, clock gating, lockup latches, and ATPG results.
- [`docs/asic_implementation.md`](docs/asic_implementation.md): Sky130A synthesis, STA, LEC, Place & Route, and post-layout signoff report.
- [`docs/register_map.xlsx`](docs/register_map.xlsx): Signal list and APB4 register map spreadsheet.
- [`docs/diagrams/architecture.drawio`](docs/diagrams/architecture.drawio): Block diagrams, FSM state diagrams, and physical floorplan schematics.
