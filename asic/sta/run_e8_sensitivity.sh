#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
LIB_DIR="${PDK_ROOT}/sky130A/libs.ref/sky130_fd_sc_hd/lib"

echo "=== [1] Baseline Pre-PnR Wrapper STA (make all: synth + tt/ss/ff, STA_GATE_MODE=preroute_baseline) ==="
STA_GATE_MODE=preroute_baseline make all PDK_ROOT="${PDK_ROOT}" TOP=tt_um_hust_apb_uart SRCS="$(echo ../../src/*.v)"

rm -rf out/e8
mkdir -p out/e8

# Exp 1: setup clock uncertainty 0.25 -> 1.00 ns (hold = 0.25 ns)
sed 's/set_clock_uncertainty 0.2500 clk/set_clock_uncertainty -setup 1.0000 clk\nset_clock_uncertainty -hold 0.2500 clk/' tt_wrapper.sdc > out/e8/exp1_unc_setup_1ns.sdc
STA_GATE_MODE=exploratory CORNER=ss LIB="${LIB_DIR}/sky130_fd_sc_hd__ss_100C_1v60.lib" \
  NETLIST=out/tt_um_hust_apb_uart.v SDC=out/e8/exp1_unc_setup_1ns.sdc OUT=out/e8/exp1_ss TOP=tt_um_hust_apb_uart \
  sta -no_splash -exit sta.tcl > out/e8/exp1_ss.log 2>&1

# Exp 2: hold clock uncertainty 0.25 -> 0.00 ns (setup = 0.25 ns)
sed 's/set_clock_uncertainty 0.2500 clk/set_clock_uncertainty -setup 0.2500 clk\nset_clock_uncertainty -hold 0.0000 clk/' tt_wrapper.sdc > out/e8/exp2_unc_hold_0ns.sdc
STA_GATE_MODE=exploratory CORNER=ff LIB="${LIB_DIR}/sky130_fd_sc_hd__ff_n40C_1v95.lib" \
  NETLIST=out/tt_um_hust_apb_uart.v SDC=out/e8/exp2_unc_hold_0ns.sdc OUT=out/e8/exp2_ff TOP=tt_um_hust_apb_uart \
  sta -no_splash -exit sta.tcl > out/e8/exp2_ff.log 2>&1

# Exp 3: input/output delay 8.0 -> 20.0 ns (50% of 40 ns period)
sed -E 's/set_(input|output)_delay 8\.0000/set_\1_delay 20.0000/g' tt_wrapper.sdc > out/e8/exp3_io_20ns.sdc
STA_GATE_MODE=exploratory CORNER=ss LIB="${LIB_DIR}/sky130_fd_sc_hd__ss_100C_1v60.lib" \
  NETLIST=out/tt_um_hust_apb_uart.v SDC=out/e8/exp3_io_20ns.sdc OUT=out/e8/exp3_ss TOP=tt_um_hust_apb_uart \
  sta -no_splash -exit sta.tcl > out/e8/exp3_ss.log 2>&1

# Exp 4: set_load 0.0334 -> 0.1000 pF
sed 's/set_load -pin_load 0\.0334/set_load -pin_load 0.1000/g' tt_wrapper.sdc > out/e8/exp4_load_0p1.sdc
STA_GATE_MODE=exploratory CORNER=ss LIB="${LIB_DIR}/sky130_fd_sc_hd__ss_100C_1v60.lib" \
  NETLIST=out/tt_um_hust_apb_uart.v SDC=out/e8/exp4_load_0p1.sdc OUT=out/e8/exp4_ss TOP=tt_um_hust_apb_uart \
  sta -no_splash -exit sta.tcl > out/e8/exp4_ss.log 2>&1

# Exp 5: set_input_delay 8.0 -> 0.0 ns at corner ff
sed 's/set_input_delay 8\.0000/set_input_delay 0.0000/g' tt_wrapper.sdc > out/e8/exp5_in_0ns.sdc
STA_GATE_MODE=exploratory CORNER=ff LIB="${LIB_DIR}/sky130_fd_sc_hd__ff_n40C_1v95.lib" \
  NETLIST=out/tt_um_hust_apb_uart.v SDC=out/e8/exp5_in_0ns.sdc OUT=out/e8/exp5_ff TOP=tt_um_hust_apb_uart \
  sta -no_splash -exit sta.tcl > out/e8/exp5_ff.log 2>&1

# Exp 6: append set_input_transition 2.0000 [all_inputs -no_clocks] alongside set_driving_cell inv_2
{
  cat tt_wrapper.sdc
  echo "set_input_transition 2.0000 [all_inputs -no_clocks]"
} > out/e8/exp6_in_tran_2ns.sdc
STA_GATE_MODE=exploratory CORNER=ss LIB="${LIB_DIR}/sky130_fd_sc_hd__ss_100C_1v60.lib" \
  NETLIST=out/tt_um_hust_apb_uart.v SDC=out/e8/exp6_in_tran_2ns.sdc OUT=out/e8/exp6_ss TOP=tt_um_hust_apb_uart \
  sta -no_splash -exit sta.tcl > out/e8/exp6_ss.log 2>&1

{
  echo "=== BASELINE 3 CORNERS (PRE-ROUTE WRAPPER tt_um_hust_apb_uart, IDEAL CLOCK) ==="
  cat out/tt/summary.txt
  cat out/ss/summary.txt
  cat out/ff/summary.txt
  echo "=== EXP1 (unc setup 1.0ns @ ss, SDC=asic/sta/out/e8/exp1_unc_setup_1ns.sdc, RPT=asic/sta/out/e8/exp1_ss/setup.rpt) ==="
  cat out/e8/exp1_ss/summary.txt
  echo "=== EXP2 (unc hold 0.0ns @ ff -> verifies exact +0.2500ns hold shift, SDC=asic/sta/out/e8/exp2_unc_hold_0ns.sdc, RPT=asic/sta/out/e8/exp2_ff/hold.rpt) ==="
  cat out/e8/exp2_ff/summary.txt
  echo "=== EXP3 (in/out delay 20.0ns @ ss, SDC=asic/sta/out/e8/exp3_io_20ns.sdc, RPT=asic/sta/out/e8/exp3_ss/setup.rpt) ==="
  cat out/e8/exp3_ss/summary.txt
  echo "=== EXP4 (set_load 0.1000pF @ ss, SDC=asic/sta/out/e8/exp4_load_0p1.sdc, RPT=asic/sta/out/e8/exp4_ss/checks.rpt) ==="
  cat out/e8/exp4_ss/summary.txt
  echo "=== EXP5 (input_delay 0.0ns @ ff, SDC=asic/sta/out/e8/exp5_in_0ns.sdc, RPT=asic/sta/out/e8/exp5_ff/hold.rpt) ==="
  cat out/e8/exp5_ff/summary.txt
  echo "=== EXP6 (set_input_transition 2.0ns alongside set_driving_cell inv_2 @ ss, SDC=asic/sta/out/e8/exp6_in_tran_2ns.sdc, RPT=asic/sta/out/e8/exp6_ss/setup.rpt) ==="
  cat out/e8/exp6_ss/summary.txt
} | tee out/e8_sensitivity.txt
