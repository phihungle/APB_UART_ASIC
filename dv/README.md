# SystemVerilog & Formal Verification (`dv/`)

Black-box SystemVerilog (IEEE 1800-2017) verification environment for `apb_uart` and `tt_um_hust_apb_uart`, covering `20` baseline tests (`P1.1..P7.1`), `24` extended directed/random tests (`D1.01..D7.02`), `6` high-speed/DFT tests (`B1.01, B1.02` up to `1,562,500` bps + `G5.01..G5.04`), `11` corner-case tests (`SH1.01..SH7.01`), `108` encrypted regression tests (`H1.01..H7.04`), `16` port-level SVA assertions, `SymbiYosys` formal verification, code coverage, and `15`-mutant fault testing.

## Directory Structure

```text
dv/
├── Makefile                    # Linux/WSL QuestaSim build, regression, and coverage targets
├── files.f                     # Filelist for 16-port apb_uart core verification
├── files_dft.f                 # Filelist for 181-FF DFT scan verification on tt_um_hust_apb_uart
├── files_hidden.f              # Filelist for encrypted suite hidden-enc/tests_pkg.svp
├── run_dv.py                   # Parallel QuestaSim regression and code-coverage runner
├── run_mutations.py            # Automated 15-mutant fault-injection runner (M01..M15 + control)
├── verified_unr_exclusions.do  # Coverage exclusion file for formally proven unreachable FSM defaults
├── formal/                     # SymbiYosys + yices-smt2 formal suites (63 invariants, 12 cover points)
├── dft/                        # Scan-chain structural fault-injection verification (F1..F4)
├── hidden-enc/tests_pkg.svp    # IEEE 1735 encrypted 108-test regression package
├── suites/                     # Suite definitions: public, doi, doi_only, bonus, dft_g5, shadow_h, hidden, all
└── tb/                         # Interfaces, APB4 master, UART BFMs, scoreboard, coverage, SVA checker, tests
```

## Running Regressions

### Using `run_dv.py` (Windows / Linux)

```bash
# Run core test suite with RTL code coverage
python3 -B dv/run_dv.py --suite doi --seeds 1 --cov --clean-runs

# Multi-seed regression
python3 -B dv/run_dv.py --suite doi --seeds 7 2026 --clean-runs

# High-speed baud (up to 1,562,500 bps, +-3.5% drift) and 181-FF DFT scan tests
python3 -B dv/run_dv.py --suite bonus --seeds 1 --clean-runs

# Corner-case, encrypted 108-test, and 15-mutant fault regressions
python3 -B dv/run_dv.py --suite shadow_h --seeds 1 --clean-runs
python3 -B dv/run_dv.py --suite hidden --files-f files_hidden.f --seeds 1 --jobs 4 --clean-runs
python3 -B dv/run_mutations.py
```

### Using `Makefile` (Linux / WSL)

```bash
cd dv
make sim TEST=P1.1
make regress SUITE=doi SEEDS="1 7 2026"
make regress SUITE=hidden FILES_F=files_hidden.f
make sim TEST=P1.1 RTL=tb/stub/apb_uart.v   # Negative sanity check on empty stub (must FAIL)
```

## Port-Level SVA Assertions (`tb/checker.sv`)

| # | Property | Check |
| :-: | :--- | :--- |
| 1 | `ap_pready_const` | `pready === 1` on every cycle, including reset |
| 2 | `ap_pslverr_only_access` | `pslverr -> (psel && penable)` |
| 3 | `ap_pslverr_zero_in_reset` | `!presetn -> !pslverr` |
| 4 | `ap_prdata_known` | `(psel && penable) -> !$isunknown(prdata)` |
| 5 | `ap_reset_outputs` | `$rose(presetn) -> (tx == 1 && rts_n == 1 && irq == 0)` |
| 6 | `ap_rts_eq` | On `STAT` read: `rts_n == (STAT.rx_dis \|\| STAT.rx_done)` (outside 2 cycles after `soft_rst`) |
| 7 | `ap_penable_after_psel` | `penable -> (psel && $past(psel))` |
| 8 | `ap_stable_in_access` | `(psel && !penable) =>` `paddr, pwrite, pwdata, pstrb` stay stable into Access phase |
| 9 | `ap_psel_hold` | `(psel && !penable) => psel` remains asserted into Access phase |
| 10 | `ap_irq_off` | After `IER == 3'b000` for > 2 cycles, `irq == 0` |
| 11 | `ap_e1_read_zero` | Invalid-offset read (`E1`) asserts `pslverr = 1` and returns `prdata = 32'h0` |
| 12 | `ap_ctrl_reads_zero` | Reading `CTRL (0x00C)` returns `prdata = 32'h0` with `pslverr = 0` |
| 13 | `ap_rfu_zero` | Valid register reads always return `0` on reserved (`rfu`) bits |
| 14 | `ap_outputs_known` | Outside reset, `{tx, rts_n, irq, pready, pslverr}` are never `X/Z` |
| 15 | `ap_soft_rst_outputs` | After valid `soft_rst`, `tx === 1'b1` and `irq === 1'b0` within `<= 2` `pclk` cycles |
| 16 | `ap_tx_no_1pclk_glitch` | No 1-`pclk` spurious low pulse on `tx` |
