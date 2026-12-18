#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}/.."
export PDK_ROOT="${PDK_ROOT:-/foss/pdks}"
export PDK="${PDK:-sky130A}"

echo "[0/6] Tool versions"
echo "  yosys   : $(yosys -V | head -n 1)"
echo "  opensta : $(sta -version | head -n 1)"
echo "  eqy     : $(eqy --version 2>&1 | head -n 1 || echo eqy)"
echo "  pdk     : $(cat "${PDK_ROOT}/${PDK}/SOURCES" 2>/dev/null || echo "${PDK}")"

run_eqy_cfg() {
    local cfg="$1" out_dir="$2" log_file="$3"
    local tmp_cfg="${cfg}"
    if [ "${PDK_ROOT}" != "/foss/pdks" ]; then
        tmp_cfg="${out_dir}_cfg.eqy"
        sed "s|/foss/pdks|${PDK_ROOT}|g" "${cfg}" > "${tmp_cfg}"
    fi
    eqy -f "${tmp_cfg}" -d "${out_dir}" --force | tee "${log_file}"
    if [ "${tmp_cfg}" != "${cfg}" ]; then
        rm -f "${tmp_cfg}"
    fi
}

echo "[1/6] Core synthesis (Yosys -> sky130_fd_sc_hd)"
yosys -c asic/syn/synth_sky130.ys | tee asic/syn/yosys_sky130.log

echo "[2/6] Core 3-corner STA & SDF export (OpenSTA)"
sta -no_splash -exit asic/sta/run_opensta.tcl | tee asic/sta/opensta_sky130.log

echo "[3/6] Wrapper pre-PnR STA & SDC sensitivity"
python3 scripts/sync_tt_src.py
bash asic/sta/run_e8_sensitivity.sh

echo "[4/6] Core formal equivalence (Yosys EQY)"
run_eqy_cfg asic/lec/apb_uart.eqy asic/lec/eqy_out asic/lec/eqy_sky130.log
rm -rf asic/lec/eqy_out

EQY_SUMMARY=$(python3 -c '
import re, sys
txt = open("asic/lec/eqy_sky130.log", encoding="utf-8").read()
proved = sorted(set(re.findall(r"Successfully proved equivalence of partition (\S+)", txt)))
running = sorted(set(re.findall(r"Running strategy \x27[^\x27]+\x27 on \x27([^\x27]+)\x27", txt)))
ok = ("DONE (PASS, rc=0)" in txt) and ("Successfully proved designs equivalent" in txt) and len(proved) > 0 and len(proved) == len(running)
print(f"Core EQY partitions proved: {len(proved)}/{len(running)} (DONE_PASS={ok})")
sys.exit(0 if ok else 1)
')
echo "[VERIFIED] $EQY_SUMMARY"

echo "[5/6] Pre-PnR wrapper formal equivalence (ICG lemma + Yosys EQY)"
python3 -B asic/lec/prove_icg_cell_lemma.py
python3 -B asic/lec/prepare_post_pnr_for_eqy.py --input src/tt_um_hust_apb_uart.v asic/lec/pre_pnr_for_eqy.v
run_eqy_cfg asic/lec/tt_wrapper_dft_testmode0.eqy asic/lec/eqy_tm0_out asic/lec/eqy_wrapper_dft_tm0.log
rm -rf asic/lec/eqy_tm0_out asic/lec/pre_pnr_for_eqy.v

EQY_WRAP_SUMMARY=$(python3 -c '
import re, sys
txt = open("asic/lec/eqy_wrapper_dft_tm0.log", encoding="utf-8").read()
proved = sorted(set(re.findall(r"Successfully proved equivalence of partition (\S+)", txt)))
running = sorted(set(re.findall(r"Running strategy \x27[^\x27]+\x27 on \x27([^\x27]+)\x27", txt)))
ok = ("DONE (PASS, rc=0)" in txt) and ("Successfully proved designs equivalent" in txt) and len(proved) > 0 and len(proved) == len(running)
print(f"Pre-PnR Wrapper(test_mode=0) EQY partitions proved: {len(proved)}/{len(running)} (DONE_PASS={ok})")
sys.exit(0 if ok else 1)
')
echo "[VERIFIED] $EQY_WRAP_SUMMARY"

EQY_PNR_SUMMARY="Post-PnR EQY skipped (no test/gate_level_netlist.v)"
if [ -f "test/gate_level_netlist.v" ]; then
    echo "[6/6] Post-PnR netlist formal equivalence (Yosys EQY)"
    python3 -B asic/lec/prepare_post_pnr_for_eqy.py asic/lec/post_pnr_for_eqy.v
    run_eqy_cfg asic/lec/tt_post_pnr_testmode0.eqy asic/lec/eqy_pnr_out asic/lec/eqy_post_pnr_dft_tm0.log
    rm -rf asic/lec/eqy_pnr_out asic/lec/post_pnr_for_eqy.v

    EQY_PNR_SUMMARY=$(python3 -c '
import re, sys
txt = open("asic/lec/eqy_post_pnr_dft_tm0.log", encoding="utf-8").read()
proved = sorted(set(re.findall(r"Successfully proved equivalence of partition (\S+)", txt)))
running = sorted(set(re.findall(r"Running strategy \x27[^\x27]+\x27 on \x27([^\x27]+)\x27", txt)))
ok = ("DONE (PASS, rc=0)" in txt) and ("Successfully proved designs equivalent" in txt) and len(proved) > 0 and len(proved) == len(running)
print(f"Post-PnR Silicon(test_mode=0) EQY partitions proved: {len(proved)}/{len(running)} (DONE_PASS={ok})")
sys.exit(0 if ok else 1)
')
    echo "[VERIFIED] $EQY_PNR_SUMMARY"
fi

echo "[DONE] Synthesis, STA, and EQY equivalence passed ($EQY_SUMMARY | $EQY_WRAP_SUMMARY | $EQY_PNR_SUMMARY)."
