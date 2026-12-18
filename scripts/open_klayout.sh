#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
export PDK="${PDK:-sky130A}"

GDS_FILE="${ROOT_DIR}/asic/pnr/tt_um_hust_apb_uart.gds"
LYP_FILE="${PDK_ROOT}/${PDK}/libs.tech/klayout/tech/${PDK}.lyp"

if [ -f "${GDS_FILE}" ] && [ -f "${LYP_FILE}" ]; then
    klayout -l "${LYP_FILE}" "${GDS_FILE}" &
elif [ -f "${GDS_FILE}" ]; then
    klayout "${GDS_FILE}" &
else
    klayout &
fi
