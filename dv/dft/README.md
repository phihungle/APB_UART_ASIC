# DFT Scan-Chain Fault Injection (`dv/dft/`)

Structural fault-injection verification (`F1..F4`) for the `181`-FF gate-level scan chain in `tt_um_hust_apb_uart`:

- [`run_fault_injection.py`](run_fault_injection.py): Injects 4 structural scan/isolation faults (`F1` broken scan link, `F2` `scan_out` stuck-at-0, `F3` `scan_en` leakage under `test_mode = 0`, `F4` post-PnR `scan_out` stuck-at-0) on temporary netlist copies outside the repository tree and verifies `4/4` detection by `G5.01..G5.04`.

## Usage

```bash
python3 -B dv/run_dv.py --suite dft_g5 --files-f files_dft.f --seeds 1 --clean-runs
python3 -B dv/dft/run_fault_injection.py --include-netlist
```
