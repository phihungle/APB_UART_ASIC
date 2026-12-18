#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}/.."
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
export PDK="${PDK:-sky130A}"
export STD_CELL_LIBRARY="${STD_CELL_LIBRARY:-sky130_fd_sc_hd}"

RUN_TAG="${RUN_TAG:-hust_g7}"
RUN_DIR="${RUN_DIR:-asic/pnr/runs/${RUN_TAG}}"

echo "[PnR] LibreLane Place & Route (sky130A 1x1 tile)"
python3 scripts/sync_tt_src.py
librelane --pdk sky130A asic/pnr/config_librelane.json --run-tag "${RUN_TAG}" --overwrite | tee asic/pnr/librelane_g7.log

cp -f "${RUN_DIR}/final/gds/tt_um_hust_apb_uart.gds" asic/pnr/tt_um_hust_apb_uart.gds
cp -f "${RUN_DIR}/final/pnl/tt_um_hust_apb_uart.pnl.v" test/gate_level_netlist.v

python3 -c "
import json, sys
m = json.load(open('${RUN_DIR}/final/metrics.json', encoding='utf-8'))
drc = int(m.get('magic__drc_error__count', -1)) + int(m.get('klayout__drc_error__count', -1))
lvs = int(m.get('design__lvs_error__count', -1))
ant = int(m.get('route__antenna_violation__count', -1))
sc  = m.get('design__instance__count__stdcell')
ut  = m.get('design__instance__utilization')
print(f'[PnR SUMMARY] StdCells={sc}, Util={ut}, DRC={drc}, LVS={lvs}, Antenna={ant}')
sys.exit(0 if (drc == 0 and lvs == 0 and ant == 0) else 1)
"

echo "[DONE] GDSII updated at asic/pnr/tt_um_hust_apb_uart.gds"
