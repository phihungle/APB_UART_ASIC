#!/usr/bin/env bash
# Run static RTL checks, Verilator -Wall, and Yosys 0-latch verification
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"

echo "[1/4] Running lint_audit.py..."
python3 "${SCRIPT_DIR}/lint_audit.py"

echo "[2/4] Verilator --lint-only -Wall (apb_uart)..."
verilator --lint-only -Wall \
    --top-module apb_uart \
    "${ROOT_DIR}/rtl/sync_2ff.v" \
    "${ROOT_DIR}/rtl/baud_gen.v" \
    "${ROOT_DIR}/rtl/uart_tx.v" \
    "${ROOT_DIR}/rtl/uart_rx.v" \
    "${ROOT_DIR}/rtl/apb_regs.v" \
    "${ROOT_DIR}/rtl/apb_uart.v"

echo "[3/4] Verilator --lint-only -Wall (tt_um_hust_apb_uart)..."
verilator --lint-only -Wall \
    --top-module tt_um_hust_apb_uart \
    "${ROOT_DIR}/rtl/sync_2ff.v" \
    "${ROOT_DIR}/rtl/baud_gen.v" \
    "${ROOT_DIR}/rtl/uart_tx.v" \
    "${ROOT_DIR}/rtl/uart_rx.v" \
    "${ROOT_DIR}/rtl/apb_regs.v" \
    "${ROOT_DIR}/rtl/wrapper/spi2apb.v" \
    "${ROOT_DIR}/rtl/wrapper/tt_um_hust_apb_uart.v"

echo "[4/4] Yosys 0-latch check (apb_uart & tt_um_hust_apb_uart)..."
yosys -q -p "
    read_verilog -sv \
        \"${ROOT_DIR}/rtl/sync_2ff.v\" \
        \"${ROOT_DIR}/rtl/baud_gen.v\" \
        \"${ROOT_DIR}/rtl/uart_tx.v\" \
        \"${ROOT_DIR}/rtl/uart_rx.v\" \
        \"${ROOT_DIR}/rtl/apb_regs.v\" \
        \"${ROOT_DIR}/rtl/apb_uart.v\";
    hierarchy -check -top apb_uart;
    proc;
    select -assert-none t:\$dlatch* t:\$adlatch* t:\$sr*;
    opt_clean;
    select -assert-none t:\$dlatch* t:\$adlatch* t:\$sr*;
    check -assert;
    design -reset;
    read_verilog -sv \
        \"${ROOT_DIR}/rtl/sync_2ff.v\" \
        \"${ROOT_DIR}/rtl/baud_gen.v\" \
        \"${ROOT_DIR}/rtl/uart_tx.v\" \
        \"${ROOT_DIR}/rtl/uart_rx.v\" \
        \"${ROOT_DIR}/rtl/apb_regs.v\" \
        \"${ROOT_DIR}/rtl/wrapper/spi2apb.v\" \
        \"${ROOT_DIR}/rtl/wrapper/tt_um_hust_apb_uart.v\";
    hierarchy -check -top tt_um_hust_apb_uart;
    proc;
    select -assert-none t:\$dlatch* t:\$adlatch* t:\$sr*;
    opt_clean;
    select -assert-none t:\$dlatch* t:\$adlatch* t:\$sr*;
    check -assert
"

echo "[PASS] Static RTL lint completed (0 errors, 0 warnings, 0 latches)."
