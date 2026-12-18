# ASIC Signoff Reports (`asic/reports/`)

Official EDA tool reports generated for `apb_uart` and `tt_um_hust_apb_uart` (`sky130A` / `sky130_fd_sc_hd`, `1x1` tile, with `181`-FF gate-level DFT scan chain and `8` `sdlclkp_2` clock gates).

## Key Signoff Metrics Summary

| Metric | Value | Source Report |
| :--- | :--- | :--- |
| **Max Baudrate (`25 MHz`)** | `1,562,500` bps (`BAUD = 0x0001`, `16 pclk/bit`, `0.00%` error) | [`lec_dft_gls/gls_core_sdf_3corners.rpt`](lec_dft_gls/gls_core_sdf_3corners.rpt) |
| **Post-Route `Fmax`** | **`105.39 MHz`** (`nom_ss` reg2reg) · `216.22 MHz` (`nom_tt`) · `90.29 MHz` (9-corner I/O) | [`sta_postpnr/fmax_sweep_postroute.json`](sta_postpnr/fmax_sweep_postroute.json) |
| **Post-PnR Power — `SS` (`nom_ss_100C_1v60`)** | **`0.490875 mW`** (`4.908752e-04 W`) | [`sta_postpnr/nom_ss_100C_1v60/power.rpt`](sta_postpnr/nom_ss_100C_1v60/power.rpt) |
| **Post-PnR Power — `TT` (`nom_tt_025C_1v80`)** | **`0.611624 mW`** (`6.116240e-04 W`) | [`sta_postpnr/nom_tt_025C_1v80/power.rpt`](sta_postpnr/nom_tt_025C_1v80/power.rpt) |
| **Post-PnR Power — `FF` (`nom_ff_n40C_1v95`)** | **`0.705159 mW`** (`7.051587e-04 W`) | [`sta_postpnr/nom_ff_n40C_1v95/power.rpt`](sta_postpnr/nom_ff_n40C_1v95/power.rpt) |
| **VCD-Annotated Power (`nom_tt`, `25 MHz`)** | **`45.02 uW` (Idle)** · **`73.63 uW` (Active 115.2 kbps)** | [`sta_postpnr/vcd_power_and_ir.json`](sta_postpnr/vcd_power_and_ir.json) |
| **Die Area (`1x1` Tile)** | **`17,954.7 um^2`** (`161.00 x 111.52 um`) | [`physical_signoff/metrics.json`](physical_signoff/metrics.json) |
| **Core Area** | **`16,493.3 um^2`** (`155.48 x 106.08 um`) | [`physical_signoff/metrics.json`](physical_signoff/metrics.json) |
| **Standard Cell Area (With DFT)** | **`12,134.1 um^2`** (`1,412` active standard cells, `73.57%` utilization) | [`physical_signoff/metrics.json`](physical_signoff/metrics.json) |
| **Physical Verification** | `0` Magic DRC · `0` KLayout DRC · `0` Netgen LVS · `0` GDS XOR · `0` Antenna | [`physical_signoff/`](physical_signoff) |

## Report Subdirectories

- [`synthesis/`](synthesis): Yosys cell statistics (`core_apb_uart_stat.rpt`, `wrapper_yosys_stat.rpt`), hierarchy check, and `0`-latch check.
- [`sta_prepnr/`](sta_prepnr): Standalone core 3-corner OpenSTA report, LibreLane pre-PnR 3-corner summary/power reports, and 6-case SDC sensitivity results.
- [`sta_postpnr/`](sta_postpnr): Post-route OpenRCX SPEF 9-corner OpenSTA reports (`summary_9corners.rpt` and per-corner `power.rpt`, `checks.rpt`, `clock.rpt`, `skew`, `wns/tns/ws`, `violator_list.rpt`), 27-view MMMC STA (`mmmc_27views.json`), `Fmax` sweep (`fmax_sweep_postroute.json`), and VCD power/IR analysis (`vcd_power_and_ir.json`).
- [`physical_signoff/`](physical_signoff): Complete 80-step LibreLane `metrics.json` & `metrics.csv`, PDNSim static IR drop (`irdrop.rpt`), Magic DRC (`drc.magic.rpt`), KLayout DRC (`drc.klayout.lyrdb`), KLayout GDS XOR (`klayout_xor.xml`), Netgen LVS (`lvs.netgen.rpt`), antenna report (`antenna_check.rpt`), and `manufacturability.rpt`.
- [`lec_dft_gls/`](lec_dft_gls): 3-stage Yosys EQY equivalence summary (`45/45`, `77/77`, `77/77`), Stuck-At ATPG (`99.24%` TC, `225` vectors), Transition-Delay ATPG (`93.26%` hybrid / `74.11%` pure LOC), and 3-corner SDF Gate-Level Simulation summaries.
