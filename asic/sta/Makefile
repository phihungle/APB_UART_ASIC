# Pre-PnR synthesis and 3-corner OpenSTA Makefile
SHELL    := /bin/bash
PDK_ROOT ?= /foss/pdks
SKY130A  ?= $(PDK_ROOT)/sky130A
PDK_HD   := $(SKY130A)/libs.ref/sky130_fd_sc_hd
DU_FILES := $(wildcard $(SKY130A)/libs.tech/openlane/sky130_fd_sc_hd/no_synth.cells \
                       $(SKY130A)/libs.tech/openlane/sky130_fd_sc_hd/drc_exclude.cells \
                       $(SKY130A)/libs.tech/librelane/sky130_fd_sc_hd/synth_excluded.cells \
                       $(SKY130A)/libs.tech/librelane/sky130_fd_sc_hd/pnr_excluded.cells)
LIB_tt   := $(PDK_HD)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
LIB_ss   := $(PDK_HD)/lib/sky130_fd_sc_hd__ss_100C_1v60.lib
LIB_ff   := $(PDK_HD)/lib/sky130_fd_sc_hd__ff_n40C_1v95.lib
YOSYS    ?= yosys
STA      ?= sta
TOP      ?= tt_um_hust_apb_uart
SRCS     ?= $(wildcard ../../src/*.v)
CORNER   ?= ss
SDC      ?= tt_wrapper.sdc
NL        = out/$(TOP).v

.PHONY: synth sta all clean

out/dont_use.txt: $(DU_FILES)
	@mkdir -p out
	cat $^ | sed -E 's/#.*//; s/[[:space:]]+//g' | grep -v '^$$' | LC_ALL=C sort -u > $@
	@echo "dont_use: $$(wc -l < $@) ô (excluded cells của PDK, như LibreLane)"

synth: out/dont_use.txt
	@test -n "$(TOP)" || { echo "thiếu TOP=tt_um_<đội>"; exit 2; }
	@test -n "$(SRCS)" || { echo "thiếu SRCS=\"<các tệp RTL>\""; exit 2; }
	TOP=$(TOP) LIB=$(LIB_tt) DONT_USE=$(abspath out/dont_use.txt) OUT_V=$(NL) SRCS="$(SRCS)" \
	  $(YOSYS) -q -l out/synth_$(TOP).log -c synth.tcl
	@grep -E "Chip area|cells$$" out/$(TOP).stat.txt | tail -2

sta:
	@test -n "$(TOP)" || { echo "thiếu TOP=tt_um_<đội>"; exit 2; }
	@test -f $(NL) || { echo "chưa có $(NL): chạy make synth trước"; exit 2; }
	@test -n "$(LIB_$(CORNER))" || { echo "CORNER phải là tt, ss hoặc ff"; exit 2; }
	CORNER=$(CORNER) LIB=$(LIB_$(CORNER)) NETLIST=$(NL) SDC=$(SDC) OUT=out/$(CORNER) TOP=$(TOP) \
	  $(STA) -no_splash -exit sta.tcl > out/sta_$(CORNER).log 2>&1
	@cat out/$(CORNER)/summary.txt

all: synth
	@for c in tt ss ff; do $(MAKE) --no-print-directory sta TOP=$(TOP) CORNER=$$c || exit 1; done

clean:
	rm -rf out
