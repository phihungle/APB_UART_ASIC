#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}/.."
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
export PDK="${PDK:-sky130A}"

echo "[1/5] Sync & verify RTL / src netlist..."
python3 scripts/sync_tt_src.py

echo "[2/5] Static Lint (Q1..Q7 + Verilator -Wall + Yosys 0-latch)..."
bash asic/lint/run_lint.sh

echo "[3/5] Cocotb on pure behavioral RTL (RTL_PURE=yes)..."
make -C test -B RTL_PURE=yes

echo "[4/5] Cocotb on pre-PnR gate-level scan netlist (src/)..."
make -C test -B

if [ "${ALLOW_SKIP_GLS:-0}" = "1" ] && [ ! -f "test/gate_level_netlist.v" ]; then
    rm -rf test/sim_build test/__pycache__ test/results.xml test/tb.vcd
    echo "[DONE] Lint + Cocotb (RTL_PURE & src/) PASS; GLS skipped."
    exit 0
fi

echo "[5/5] Cocotb on post-PnR powered gate-level netlist (GATES=yes)..."
make -C test -B GATES=yes
rm -rf test/sim_build test/__pycache__ test/results.xml test/tb.vcd

echo "[DONE] Lint + 3-mode Cocotb simulation PASS!"
