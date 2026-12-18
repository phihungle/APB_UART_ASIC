# Verification Reports (`dv/reports/`)

Summary reports from RTL regression, code coverage, mutation testing, and formal property verification (including the `1,562,500` bps maximum baud rate across all suites):

- [`rtl_code_coverage_summary.txt`](rtl_code_coverage_summary.txt): QuestaSim `vcover` RTL code coverage across the 6 `apb_uart` core modules (`267/271` statements = `98.52%`, `114/116` branches = `98.28%`, `11/11` FSM states = `100.00%`, `20/20` FSM transitions = `100.00%`; `98.93%` raw average, `100.00%` reachable after formal UNR exclusion).
- [`rtl_regression_all_suites.csv`](rtl_regression_all_suites.csv): Per-test results across `doi` (`44/44` PASS), `bonus` (`6/6` PASS), `shadow_h` (`11/11` PASS), and `hidden` (`108/108` PASS).
- [`mutation_testing_15_mutants.csv`](mutation_testing_15_mutants.csv): Mutation testing summary (`15/15` RTL mutants `M01..M15` killed, `0` survived).
- [`formal_verification_summary.json`](formal_verification_summary.json): SymbiYosys + `yices-smt2` unbounded BMC & k-induction summary (`63/63` safety invariants proved, `12/12` witness covers reached).
