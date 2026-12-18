# Top-level Makefile for APB4-UART (Sky130A)
PYTHON ?= python3

.PHONY: all sync lint test-fw test-rtl test-src test-gl test synth pnr klayout clean

all: lint test-fw test

sync:
	$(PYTHON) -B scripts/sync_tt_src.py

lint: sync
	bash asic/lint/run_lint.sh

test-fw:
	$(PYTHON) -B firmware/test_firmware_host.py --require-c11

test-rtl:
	$(MAKE) -C test -B RTL_PURE=yes

test-src: sync
	$(MAKE) -C test -B

test-gl:
	$(MAKE) -C test -B GATES=yes

test: sync
	bash scripts/run_lint_cocotb.sh

synth:
	bash scripts/run_synth_sta_lec.sh

pnr:
	bash scripts/run_pnr_gds.sh

klayout:
	bash scripts/open_klayout.sh

clean:
	rm -rf test/sim_build test/__pycache__ test/results.xml test/tb.vcd
	$(MAKE) -C dv clean
