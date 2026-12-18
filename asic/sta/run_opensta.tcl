# Multi-corner OpenSTA timing check and SDF generation for apb_uart
set pdk_root [expr {[info exists ::env(PDK_ROOT)] ? $::env(PDK_ROOT) : "/usr/share/pdk"}]
set lib_dir  "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/lib"

define_corners ss tt ff
read_liberty -corner ss "$lib_dir/sky130_fd_sc_hd__ss_100C_1v60.lib"
read_liberty -corner tt "$lib_dir/sky130_fd_sc_hd__tt_025C_1v80.lib"
read_liberty -corner ff "$lib_dir/sky130_fd_sc_hd__ff_n40C_1v95.lib"

read_verilog asic/syn/apb_uart_sky130_gl.v
link_design apb_uart

read_sdc asic/constraints/apb_uart.sdc

puts "================================================================="
puts " KIỂM TRA RÀNG BUỘC SDC (0 UNCONSTRAINED ENDPOINTS)"
puts "================================================================="
file mkdir asic/sta
set chk_file "asic/sta/core_check_setup.rpt"
check_setup -verbose > $chk_file
set fp_chk [open $chk_file r]
set chk_txt [read $fp_chk]
close $fp_chk
file delete -force $chk_file
puts -nonewline $chk_txt

set unconstrained_cnt 0
if {[regexp {There are (\d+) unconstrained endpoints} $chk_txt -> unc_n]} {
    set unconstrained_cnt $unc_n
} elseif {[string match "*unconstrained endpoint*" $chk_txt]} {
    set unconstrained_cnt 1
}

set gate_failures {}
if {$unconstrained_cnt != 0} {
    lappend gate_failures "unconstrained_endpoints=$unconstrained_cnt (must be 0)"
}

foreach c {ss tt ff} {
    puts "================================================================="
    puts " GÓC PVT: $c (top = apb_uart, clock = pclk 40.0 ns / 25 MHz)"
    puts "================================================================="
    set max_rpt "asic/sta/core_${c}_max.rpt"
    set min_rpt "asic/sta/core_${c}_min.rpt"
    set rec_rpt "asic/sta/core_${c}_rec.rpt"
    set rem_rpt "asic/sta/core_${c}_rem.rpt"
    report_checks -corner $c -path_group pclk -path_delay max -digits 3 > $max_rpt
    report_checks -corner $c -path_group pclk -path_delay min -digits 3 > $min_rpt
    report_checks -corner $c -path_group asynchronous -path_delay max -digits 3 > $rec_rpt
    report_checks -corner $c -path_group asynchronous -path_delay min -digits 3 > $rem_rpt
    set fp_mx [open $max_rpt r]; set mx_txt [read $fp_mx]; close $fp_mx; puts -nonewline $mx_txt
    set fp_rc [open $rec_rpt r]; set rc_txt [read $fp_rc]; close $fp_rc; puts -nonewline $rc_txt
    set fp_mn [open $min_rpt r]; set mn_txt [read $fp_mn]; close $fp_mn; puts -nonewline $mn_txt
    set fp_rm [open $rem_rpt r]; set rm_txt [read $fp_rm]; close $fp_rm; puts -nonewline $rm_txt
    file delete -force $max_rpt $min_rpt $rec_rpt $rem_rpt

    report_check_types -corner $c -max_slew -max_capacitance -max_fanout -digits 3
    report_check_types -corner $c -max_slew -max_capacitance -max_fanout -violators -digits 3

    if {![regexp {([-0-9.]+)\s+slack} $mx_txt -> c_sws]} {
        lappend gate_failures "corner=$c missing setup slack in report_checks"
        set c_sws -999.0
    }
    if {[regexp {([-0-9.]+)\s+slack} $rc_txt -> c_rec] && $c_rec < $c_sws} {
        set c_sws $c_rec
    }
    if {![regexp {([-0-9.]+)\s+slack} $mn_txt -> c_hws]} {
        lappend gate_failures "corner=$c missing hold slack in report_checks"
        set c_hws -999.0
    }
    if {[regexp {([-0-9.]+)\s+slack} $rm_txt -> c_rem] && $c_rem < $c_hws} {
        set c_hws $c_rem
    }
    puts [format "CORE_CORNER_SUMMARY corner=%s top=apb_uart clock=pclk(40.0ns) setup_ws=%.3f hold_ws=%.3f unconstrained=%d" \
          $c $c_sws $c_hws $unconstrained_cnt]

    if {$c_sws < 0.0} {
        lappend gate_failures [format "corner=%s setup_ws=%.3f < 0.0 ns" $c $c_sws]
    }
    if {$c_hws < 0.0} {
        lappend gate_failures [format "corner=%s hold_ws=%.3f < 0.0 ns" $c $c_hws]
    }
}

puts "================================================================="
puts " TỔNG HỢP WNS / TNS & DRV TOÀN CỤC (LÕI apb_uart - MỌI GÓC PVT)"
puts "================================================================="
report_wns -max -digits 3
report_wns -min -digits 3
report_tns -max -digits 3
report_tns -min -digits 3
report_check_types -max_slew -max_capacitance -max_fanout -violators -digits 3

set g_sws  [worst_slack -max]
set g_hws  [worst_slack -min]
set g_stns [total_negative_slack -max]
set g_htns [total_negative_slack -min]
set g_slew [sta::max_slew_violation_count]
set g_cap  [sta::max_capacitance_violation_count]
set g_fan  [sta::max_fanout_violation_count]

puts [format "CORE_GLOBAL_GATE setup_ws=%.3f setup_tns=%.3f hold_ws=%.3f hold_tns=%.3f max_slew=%d max_cap=%d max_fanout=%d unconstrained=%d" \
      $g_sws $g_stns $g_hws $g_htns $g_slew $g_cap $g_fan $unconstrained_cnt]

if {$g_sws < 0.0 || $g_stns < 0.0} {
    lappend gate_failures [format "global setup violated (ws=%.3f, tns=%.3f)" $g_sws $g_stns]
}
if {$g_hws < 0.0 || $g_htns < 0.0} {
    lappend gate_failures [format "global hold violated (ws=%.3f, tns=%.3f)" $g_hws $g_htns]
}
if {$g_slew > 0} {
    lappend gate_failures "max_slew_violation_count=$g_slew (must be 0)"
}
if {$g_cap > 0} {
    lappend gate_failures "max_capacitance_violation_count=$g_cap (must be 0)"
}
if {$g_fan > 0} {
    lappend gate_failures "max_fanout_violation_count=$g_fan (must be 0)"
}

if {[llength $gate_failures] > 0} {
    puts "================================================================="
    puts " \[FAIL\] CORE STA SIGNOFF GATE THẤT BẠI ([llength $gate_failures] vi phạm):"
    foreach gf $gate_failures {
        puts "   - $gf"
    }
    puts "================================================================="
    exit 1
}

# Set pclk ideal prior to write_sdf on pre-CTS core netlist
set fp_sdc_in [open "asic/constraints/apb_uart.sdc" r]
set sdc_sdf_txt [read $fp_sdc_in]
close $fp_sdc_in
regsub -all {\[all_inputs\]} $sdc_sdf_txt {[all_inputs -no_clocks]} sdc_sdf_txt
append sdc_sdf_txt "\nset_input_transition 0.1500 \[get_ports {pclk}\]\n"
set tmp_sdf_sdc "asic/sta/apb_uart_prects_sdf_tmp.sdc"
set fp_sdc_out [open $tmp_sdf_sdc w]
puts -nonewline $fp_sdc_out $sdc_sdf_txt
close $fp_sdc_out
read_verilog asic/syn/apb_uart_sky130_gl.v
link_design apb_uart
read_sdc $tmp_sdf_sdc
file delete -force $tmp_sdf_sdc

file mkdir asic/gls
write_sdf -corner tt asic/gls/apb_uart_tt.sdf
write_sdf -corner ss asic/gls/apb_uart_ss.sdf
write_sdf -corner ff asic/gls/apb_uart_ff.sdf
puts "\[PASS\] Core 3-corner STA check passed (ss/tt/ff setup/hold >= 0, DRV = 0)"
