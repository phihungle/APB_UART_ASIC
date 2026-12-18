# Validate pre-route gate-level netlist and buffer high-fanout nets via OpenROAD
yosys -import

set top    $::env(TOP)
set lib    $::env(LIB)
set out_v  $::env(OUT_V)
set srcs   $::env(SRCS)
set du_args {}
if {[info exists ::env(DONT_USE)] && $::env(DONT_USE) ne ""} {
    set fh [open $::env(DONT_USE) r]
    foreach c [split [read $fh] "\n"] {
        set c [string trim $c]
        if {$c ne ""} { lappend du_args -dont_use $c }
    }
    close $fh
}

set is_premapped 0
foreach s $srcs {
    if {[file exists $s]} {
        set fsrc [open $s r]
        set stxt [read $fsrc]
        close $fsrc
        if {[string first "sky130_fd_sc_hd__sdfrtp_" $stxt] >= 0} {
            set is_premapped 1
        }
    }
}

if {$is_premapped && [catch {exec which openroad} or_bin] == 0 && $or_bin ne ""} {
    puts "synth.tcl (Gate-Level Mode): Validating & Placement-Aware Pre-Route Buffering for $top..."
    set stage_v "[file rootname $out_v].pre_rsz.v"
    read_liberty -lib $lib
    read_verilog -sv {*}$srcs
    hierarchy -check -top $top
    setundef -zero
    hilomap -hicell sky130_fd_sc_hd__conb_1 HI -locell sky130_fd_sc_hd__conb_1 LO
    opt_clean
    check -assert
    write_verilog -noattr -noexpr $stage_v

    set pdk_root [expr {[info exists ::env(PDK_ROOT)] ? $::env(PDK_ROOT) : "/foss/pdks"}]
    set lib_ss   "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ss_100C_1v60.lib"
    set lib_ff   "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ff_n40C_1v95.lib"
    set tlef     "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef"
    set clef1    "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef"
    set clef2    "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/lef/sky130_ef_sc_hd.lef"
    set fp_src   "../pnr/tt_block_1x1_pg.def"
    set fp_tmp   "[file rootname $out_v].fp.def"
    set or_tcl   "[file rootname $out_v].rsz.tcl"
    set rsz_v    "[file rootname $out_v].post_rsz.v"

    set fdef_in [open $fp_src r]
    set def_txt [string map [list "DESIGN tt_um_template ;" "DESIGN $top ;"] [read $fdef_in]]
    close $fdef_in
    set fdef_out [open $fp_tmp w]
    puts -nonewline $fdef_out $def_txt
    close $fdef_out

    set for_tcl [open $or_tcl w]
    puts $for_tcl "define_corners ss ff"
    puts $for_tcl "read_liberty -corner ss $lib_ss"
    puts $for_tcl "read_liberty -corner ff $lib_ff"
    puts $for_tcl "read_lef $tlef"
    puts $for_tcl "read_lef $clef1"
    puts $for_tcl "read_lef $clef2"
    puts $for_tcl "read_verilog $stage_v"
    puts $for_tcl "link_design $top"
    puts $for_tcl "read_def -floorplan_initialize $fp_tmp"
    puts $for_tcl "read_sdc tt_wrapper.sdc"
    puts $for_tcl "set_dont_use {sky130_fd_sc_hd__clkdlybuf* sky130_fd_sc_hd__*_0 sky130_fd_sc_hd__dlygate* sky130_fd_sc_hd__dlymetal* sky130_fd_sc_hd__probec_p_8 sky130_fd_sc_hd__lpflow* sky130_fd_sc_hd__clkinvlp* sky130_fd_sc_hd__a222oi_1 sky130_fd_sc_hd__o222ai_1 sky130_fd_sc_hd__o41ai_1 sky130_fd_sc_hd__a41oi_1 sky130_fd_sc_hd__a2111oi* sky130_fd_sc_hd__o2111ai* sky130_fd_sc_hd__a311oi* sky130_fd_sc_hd__o311ai* sky130_fd_sc_hd__nor4_1 sky130_fd_sc_hd__nor4b* sky130_fd_sc_hd__nor4bb* sky130_fd_sc_hd__clkbuf* sky130_fd_sc_hd__clkinv* sky130_fd_sc_hd__bufinv* sky130_fd_sc_hd__bufbuf*}"
    puts $for_tcl "set_wire_rc -signal -layer met2"
    puts $for_tcl "set_wire_rc -clock -layer met3"
    puts $for_tcl "global_placement -density 0.68"
    puts $for_tcl "detailed_placement"
    puts $for_tcl "repair_design -slew_margin 35 -cap_margin 20"
    puts $for_tcl "repair_timing -hold -hold_margin 0.03"
    puts $for_tcl "write_verilog $rsz_v"
    puts $for_tcl "exit"
    close $for_tcl

    set or_log   "[file rootname $out_v].openroad_rsz.log"
    exec openroad -exit -no_splash $or_tcl > $or_log 2>@1

    design -reset
    read_liberty -lib $lib
    read_verilog -sv $rsz_v
    hierarchy -check -top $top
    opt_clean
    tee -o [file rootname $out_v].stat.txt stat -liberty $lib
    check -assert
    write_verilog -noattr -noexpr $out_v
    file delete -force $stage_v $fp_tmp $or_tcl $rsz_v $or_log
} else {
    puts "synth.tcl: TOP=$top LIB=$lib dont_use=[expr {[llength $du_args] / 2}] ô"
    read_liberty -lib $lib
    read_verilog -sv {*}$srcs
    hierarchy -check -top $top
    synth -top $top -flatten
    dfflibmap -liberty $lib {*}$du_args
    abc -liberty $lib {*}$du_args
    setundef -zero
    opt_clean
    hilomap -hicell sky130_fd_sc_hd__conb_1 HI -locell sky130_fd_sc_hd__conb_1 LO
    tee -o [file rootname $out_v].stat.txt stat -liberty $lib
    check -assert
    write_verilog -noattr -noexpr $out_v
}
