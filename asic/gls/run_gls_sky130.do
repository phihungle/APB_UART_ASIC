# QuestaSim gate-level simulation script for apb_uart (unit-delay + TT/SS/FF SDF)
transcript on

if {[file isdirectory "sky130_cells"]} {
    set cell_dir "sky130_cells"
} else {
    set pdk_root [expr {[info exists ::env(PDK_ROOT)] ? $::env(PDK_ROOT) : "/foss/pdks"}]
    set cell_dir "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/verilog"
}

if {![file isfile "../syn/apb_uart_sky130_gl.v"]} {
    puts "\[ERROR\] Missing gate-level netlist ../syn/apb_uart_sky130_gl.v"
    quit -code 1
}

# Auto-detect the 2 first-stage Flip-Flops (meta_q) of sync_2ff in gate-level netlist
quietly set fp [open "../syn/apb_uart_sky130_gl.v" r]
quietly set gl_txt [read $fp]
close $fp
quietly set meta_insts {}
foreach match [regexp -all -inline {sky130_fd_sc_hd__df\w+\s+(\S+)\s*\([^;]*?\.Q\(\\u_sync_(?:rx|cts)\.meta_q\s*\)} $gl_txt] {
    if {![string match "sky130_fd_sc_hd*" $match]} {
        lappend meta_insts $match
    }
}
echo "GLS_PROVENANCE top=apb_uart netlist=../syn/apb_uart_sky130_gl.v suite=GLS_SUITE_T01_T20(tb_gls_sky130.sv)"
echo "Detected 2-FF first-stage CDC synchronizer cells: $meta_insts"

# Pass 1: FUNCTIONAL UNIT-DELAY GLS ON YOSYS SKY130_FD_SC_HD NETLIST
puts "================================================================="
puts { (G4) FUNCTIONAL UNIT-DELAY GLS: BO T01..T20 TREN syn/apb_uart_sky130_gl.v}
puts "================================================================="
if {[file exists work_g4_sky]} {
    vdel -lib work_g4_sky -all
}
vlib work_g4_sky

vlog -work work_g4_sky +define+FUNCTIONAL +define+UNIT_DELAY=#1 \
    "$cell_dir/primitives.v" \
    "$cell_dir/sky130_fd_sc_hd.v" \
    default_wire.v \
    ../syn/apb_uart_sky130_gl.v \
    tb_gls_sky130.sv

vsim -voptargs="+acc" -suppress 3819,2685,2718,16066 -onfinish stop work_g4_sky.tb_public_20
run -all
set g4_fails  [examine -radix decimal /tb_public_20/total_fails]
set g4_passes [examine -radix decimal /tb_public_20/pass_tests]
set g4_checks [examine -radix decimal /tb_public_20/total_checks]
echo "GLS_SUMMARY mode=FUNCTIONAL_UNIT_DELAY corner=N/A sdf=NONE top=apb_uart suite=T01_T20 pass=$g4_passes/20 checks=$g4_checks fails=$g4_fails"
quit -sim
vdel -lib work_g4_sky -all
if {$g4_fails != 0 || $g4_passes != 20} {
    puts "\[ERROR\] Functional GLS failed: pass_tests=$g4_passes, total_fails=$g4_fails"
    quit -code 1
}

# Pass 2: TIMING GATE-LEVEL SIMULATION WITH 3-CORNER SDF (TT, SS, FF)
if {[file exists work_gls_sky]} {
    vdel -lib work_gls_sky -all
}
vlib work_gls_sky

vlog -work work_gls_sky \
    "$cell_dir/primitives.v" \
    "$cell_dir/sky130_fd_sc_hd.v" \
    default_wire.v \
    ../syn/apb_uart_sky130_gl.v \
    tb_gls_sky130.sv

foreach corner {tt ss ff} {
    set sdf_file "apb_uart_${corner}.sdf"
    set sdf_flag [expr {$corner eq "ff" ? "-sdfmin" : "-sdfmax"}]
    set sdf_mode [expr {$corner eq "ff" ? "SDFMIN_TIMING" : "SDFMAX_TIMING"}]
    if {![file isfile $sdf_file]} {
        puts "\[ERROR\] Missing SDF file $sdf_file"
        quit -code 1
    }
    echo "================================================================="
    echo " (G8) TIMING GLS + [string toupper [string range $sdf_flag 1 end]] ($sdf_file) GOC: $corner (BO T01..T20)"
    echo "================================================================="
    vsim -voptargs="+acc" -suppress 3819,2685,2718,16066 \
        $sdf_flag /tb_public_20/dut=$sdf_file \
        -onfinish stop \
        work_gls_sky.tb_public_20

    foreach inst $meta_insts {
        quietly tcheck_set /tb_public_20/dut/$inst off
    }

    run -all
    set c_fails  [examine -radix decimal /tb_public_20/total_fails]
    set c_passes [examine -radix decimal /tb_public_20/pass_tests]
    set c_checks [examine -radix decimal /tb_public_20/total_checks]
    echo "GLS_SUMMARY mode=$sdf_mode corner=$corner sdf=$sdf_file top=apb_uart suite=T01_T20 pass=$c_passes/20 checks=$c_checks fails=$c_fails"
    quit -sim
    if {$c_fails != 0 || $c_passes != 20} {
        vdel -lib work_gls_sky -all
        puts "\[ERROR\] SDF GLS ($corner) failed: pass_tests=$c_passes, total_fails=$c_fails"
        quit -code 1
    }
}
vdel -lib work_gls_sky -all

quit -f
