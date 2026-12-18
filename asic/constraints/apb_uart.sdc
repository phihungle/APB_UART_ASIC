# SDC timing constraints for apb_uart (25 MHz, 40.0 ns period)

# Timing Constraints
create_clock -name pclk -period 40.0000 [get_ports {pclk}]
set_clock_transition 0.1500 [get_clocks {pclk}]
set_clock_uncertainty 0.2500 pclk

set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {presetn}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {psel}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {penable}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pwrite}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {paddr[*]}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pstrb[*]}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pwdata[*]}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {rx}]
set_input_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {cts_n}]

set_output_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pready}]
set_output_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pslverr}]
set_output_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {prdata[*]}]
set_output_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {tx}]
set_output_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {rts_n}]
set_output_delay 8.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {irq}]

# Environment
set_load -pin_load 0.0334 [all_outputs]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [all_inputs]
set_timing_derate -early 0.9500
set_timing_derate -late 1.0500

# Design Rules
set_max_transition 0.7500 [current_design]
set_max_capacitance 0.2000 [current_design]
set_max_fanout 10.0000 [current_design]
