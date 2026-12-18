# Automation Scripts (`scripts/`)

Helper scripts for synchronizing the gate-level scan netlist and running the Sky130A open-source EDA flow (`Verilator`, `Yosys`, `OpenSTA`, `EQY`, `Cocotb`, `LibreLane`, `KLayout`).

## Files

| Script | Purpose |
| :--- | :--- |
| [`sync_tt_src.py`](sync_tt_src.py) | Verifies SHA-256 consistency between behavioral `rtl/`, `asic/dft/scan_chain_map.json`, and `src/tt_um_hust_apb_uart.v` (rebuilds via `insert_gate_scan.py` when `--rebuild` is passed). |
| [`run_lint_cocotb.sh`](run_lint_cocotb.sh) | Runs static RTL lint (`lint_audit.py`, `Verilator -Wall`, `Yosys` 0-latch check) and 3-mode Cocotb simulation (`RTL_PURE=yes`, pre-PnR `src/`, and post-PnR `GATES=yes`). |
| [`run_synth_sta_lec.sh`](run_synth_sta_lec.sh) | Runs Yosys `sky130_fd_sc_hd` core synthesis, multi-corner OpenSTA timing analysis, SDC sensitivity checks, and 3-stage Yosys EQY equivalence proofs. |
| [`run_pnr_gds.sh`](run_pnr_gds.sh) | Runs LibreLane RTL-to-GDSII Place & Route on the `1x1` Sky130A tile and updates `asic/pnr/tt_um_hust_apb_uart.gds` and `test/gate_level_netlist.v`. |
| [`open_klayout.sh`](open_klayout.sh) | Opens `asic/pnr/tt_um_hust_apb_uart.gds` with the Sky130A layer properties file in KLayout. |
