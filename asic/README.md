# Sky130A ASIC Implementation & Signoff (`asic/`)

Scripts, constraints, netlists, and final layout artifacts for `apb_uart` and `tt_um_hust_apb_uart` targeting SkyWater 130 nm (`sky130A` / `sky130_fd_sc_hd`).

## Subdirectories

| Directory | Purpose |
| :--- | :--- |
| [`lint/`](lint) | Static RTL design-rule checker (`lint_audit.py`), `Verilator --lint-only -Wall`, and `Yosys` 0-latch verification (`run_lint.sh`). |
| [`constraints/`](constraints) | SDC timing constraints at `pclk = 25.0 MHz` (`40.0 ns` period, `0.25 ns` clock uncertainty, `8.0 ns` I/O delays, `0.0334 pF` load, `±5%` OCV). |
| [`syn/`](syn) | Yosys synthesis script (`synth_sky130.ys`) and synthesized gate-level netlist (`apb_uart_sky130_gl.v`: `921` standard cells, `135` FFs, `7,778.71 um^2`) for the standalone 16-port `apb_uart` core. |
| [`dft/`](dft) | Gate-level DFT scan insertion (`181` `sdfrtp_1`/`sdfstp_1` scan FFs, `8` `sdlclkp_2` clock gates, `8` `dlxtn_1` lockup latches, physical scan reordering in `insert_gate_scan.py`) and Stuck-At / Transition-Delay ATPG (`run_atpg.py`, `run_tdf_atpg.py`). |
| [`lec/`](lec) | Formal equivalence checking (`Yosys EQY`) across the standalone core (`45/45` partitions), pre-PnR wrapper (`77/77`), and post-PnR silicon netlist (`77/77` under `test_mode = 0`). |
| [`sta/`](sta) | Multi-corner `OpenSTA` timing signoff (`27/27` post-route MMMC SPEF views), `Fmax` sweep (`90.29 MHz` all-corner; `105.39 MHz` reg2reg `nom_ss`), SDC sensitivity experiments (`run_e8_sensitivity.sh`), and VCD power / IR-drop analysis (`45.02 uW` idle / `73.63 uW` active). |
| [`pnr/`](pnr) | LibreLane `1x1` tile (`161.00 x 111.52 um`) Place & Route configuration (`config_librelane.json`), GDSII/LEF/DEF/SDC/ODB/SPICE/NL/PNL layout deliverables, 3-corner SPEFs (`spef/`), and 9-corner SDF/Liberty views (`sdf/`, `lib/`). |
| [`gls/`](gls) | Multi-corner SDF gate-level simulation (`TT / SS / FF`) for the standalone core (`T01..T20` across all 11 baud rates up to `1,562,500` bps + `SUITE=public`) and post-PnR wrapper (`G5.01..G5.04`). |
| [`reports/`](reports) | Official EDA signoff reports: synthesis stats, 9-corner post-PnR STA & power (`SS: 0.490875 mW`, `TT: 0.611624 mW`, `FF: 0.705159 mW`), VCD power, `metrics.json`, DRC/LVS/XOR, EQY, ATPG, and SDF GLS. |

## Common Commands

```bash
# Run static RTL lint
bash asic/lint/run_lint.sh

# Run synthesis, multi-corner STA, and EQY formal equivalence
bash scripts/run_synth_sta_lec.sh

# Run LibreLane RTL-to-GDSII Place & Route
bash scripts/run_pnr_gds.sh

# Run SDF gate-level regressions (requires QuestaSim)
python3 -B asic/gls/run_official_public_suite_gl.py
python3 -B asic/gls/run_post_pnr_dft_gls.py
python3 -B asic/dft/run_atpg_questa_replay.py
```
