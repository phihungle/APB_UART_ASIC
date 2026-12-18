# Cocotb simulation Makefile (behavioral RTL, pre-PnR scan netlist in src/, and post-PnR GATES=yes)
SIM ?= icarus
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(CURDIR)/../src
RTL_DIR = $(CURDIR)/../rtl

SKY130_VERILOG_DIR := $(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd/verilog
ifeq ($(wildcard $(SKY130_VERILOG_DIR)/sky130_fd_sc_hd.v),)
    SKY130_VERILOG_DIR := $(CURDIR)/../asic/gls/sky130_cells
endif

ifeq ($(RTL_PURE),yes)
    export RTL_PURE := yes
    COMPILE_ARGS    += -I"$(RTL_DIR)"
    VERILOG_SOURCES += $(RTL_DIR)/sync_2ff.v
    VERILOG_SOURCES += $(RTL_DIR)/baud_gen.v
    VERILOG_SOURCES += $(RTL_DIR)/uart_tx.v
    VERILOG_SOURCES += $(RTL_DIR)/uart_rx.v
    VERILOG_SOURCES += $(RTL_DIR)/apb_regs.v
    VERILOG_SOURCES += $(RTL_DIR)/wrapper/spi2apb.v
    VERILOG_SOURCES += $(RTL_DIR)/wrapper/tt_um_hust_apb_uart.v
else ifneq ($(GATES),yes)
    # Pre-PnR gate-level scan-inserted netlist in src/tt_um_hust_apb_uart.v (unpowered)
    COMPILE_ARGS    += -DFUNCTIONAL
    COMPILE_ARGS    += -DSIM
    COMPILE_ARGS    += -DUNIT_DELAY=\#1
    VERILOG_SOURCES += $(SKY130_VERILOG_DIR)/primitives.v
    VERILOG_SOURCES += $(SKY130_VERILOG_DIR)/sky130_fd_sc_hd.v
    VERILOG_SOURCES += $(SRC_DIR)/tt_um_hust_apb_uart.v
else
    # Post-PnR powered gate-level netlist in test/gate_level_netlist.v
    COMPILE_ARGS    += -DGL_TEST
    COMPILE_ARGS    += -DFUNCTIONAL
    COMPILE_ARGS    += -DUSE_POWER_PINS
    COMPILE_ARGS    += -DSIM
    COMPILE_ARGS    += -DUNIT_DELAY=\#1
    VERILOG_SOURCES += $(SKY130_VERILOG_DIR)/primitives.v
    VERILOG_SOURCES += $(SKY130_VERILOG_DIR)/sky130_fd_sc_hd.v
    VERILOG_SOURCES += $(CURDIR)/gate_level_netlist.v
endif

VERILOG_SOURCES += $(CURDIR)/tb.v
TOPLEVEL = tb
MODULE   = test
COCOTB_TEST_MODULES = test

include $(shell cocotb-config --makefiles)/Makefile.sim
