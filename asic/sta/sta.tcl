# Pre-route OpenSTA timing script for tt_um_hust_apb_uart
foreach v {CORNER LIB NETLIST SDC OUT} {
    if {![info exists ::env($v)] || $::env($v) eq ""} { puts "sta.tcl: thiếu biến môi trường $v"; exit 2 }
}
set corner    $::env(CORNER)
set out       $::env(OUT)
set top       [expr {[info exists ::env(TOP)] && $::env(TOP) ne "" ? $::env(TOP) : "tt_um_hust_apb_uart"}]
set gate_mode [expr {[info exists ::env(STA_GATE_MODE)] ? $::env(STA_GATE_MODE) : "exploratory"}]
file mkdir $out

read_liberty $::env(LIB)
read_verilog $::env(NETLIST)
link_design $top
read_sdc $::env(SDC)

set fields {slew cap input_pins fanout}
report_units
check_setup -verbose > $out/check_setup.rpt
report_checks -path_delay max -group_path_count 10 -fields $fields -digits 4 > $out/setup.rpt
if {[llength [get_cells -quiet u_scan_*]] > 0} {
    report_checks -path_delay max -from [get_cells u_scan_*] -to [get_pins u_scan_*/D] -group_path_count 5 -fields $fields -digits 4 > $out/setup_func_r2r.rpt
}
report_checks -path_delay min -group_path_count 10 -fields $fields -digits 4 > $out/hold.rpt
report_check_types -max_slew -max_capacitance -max_fanout -violators -digits 4 > $out/checks.rpt

set fp_c [open $out/check_setup.rpt r]
set c_txt [read $fp_c]
close $fp_c
set nunc 0
if {[regexp {There are (\d+) unconstrained endpoints} $c_txt -> u_n]} {
    set nunc $u_n
} elseif {[string match "*unconstrained endpoint*" $c_txt]} {
    set nunc 1
}

set sws   [worst_slack -max]
set htns  [total_negative_slack -min]
set hws   [worst_slack -min]
set stns  [total_negative_slack -max]
set nslew [sta::max_slew_violation_count]
set ncap  [sta::max_capacitance_violation_count]
set nfan  [sta::max_fanout_violation_count]
set line [format "CORNER=%s setup_ws=%.4f setup_tns=%.4f hold_ws=%.4f hold_tns=%.4f max_slew=%d max_cap=%d max_fanout=%d" \
              $corner $sws $stns $hws $htns $nslew $ncap $nfan]
set fh [open $out/summary.txt w]; puts $fh $line; close $fh
puts "$line (top=$top unconstrained=$nunc)"
report_worst_slack -max -digits 4
report_worst_slack -min -digits 4
report_tns -max -digits 4
report_tns -min -digits 4

if {$gate_mode eq "preroute_baseline"} {
    if {$nunc != 0} {
        puts "\[FAIL\] Pre-route wrapper STA gate failed: unconstrained_endpoints=$nunc != 0"
        exit 1
    }
    if {$sws < 0.0 || $stns < 0.0} {
        puts [format "\[FAIL\] Pre-route wrapper STA gate failed: corner=%s setup_ws=%.4f setup_tns=%.4f" $corner $sws $stns]
        exit 1
    }
    if {$hws < -0.050} {
        puts [format "\[FAIL\] Pre-route wrapper hold exceeded pre-CTS allowance (-0.050 ns): corner=%s hold_ws=%.4f" $corner $hws]
        exit 1
    }
}
