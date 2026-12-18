#!/usr/bin/env python3
"""Parallel QuestaSim regression, SDF gate-level simulation, and coverage runner."""
from __future__ import annotations

import argparse
import collections
import glob
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import uuid
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime

TB_DUS = {
    "tb_top", "tb_dft_top", "tb_checker", "apb_if", "uart_if",
    "tb_pkg", "apb_master_pkg", "reg_model_pkg",
    "uart_ext_tx_pkg", "uart_ext_rx_pkg", "scoreboard_pkg",
    "coverage_pkg", "tests_pkg",
}

EXPECTED_RTL_DUS = {"apb_uart", "apb_regs", "baud_gen", "sync_2ff", "uart_rx", "uart_tx"}
BRANCHING_RTL_DUS = {"apb_regs", "baud_gen", "sync_2ff", "uart_rx", "uart_tx"}
FSM_REQUIRED_DUS = {"uart_tx", "uart_rx"}
WRAPPER_DUS = {"spi2apb", "tt_um_hust_apb_uart"}

# Danh mục ID bài kiểm tra chuẩn (Test Suite Definitions)
#      Định nghĩa độc lập hoàn toàn với nội dung tệp văn bản dv/suites/*.txt
CANONICAL_PUBLIC_IDS: tuple[str, ...] = (
    "P1.1", "P1.2", "P1.3",
    "P2.1", "P2.2", "P2.3",
    "P3.1", "P3.2", "P3.3", "P3.4",
    "P4.1", "P4.2", "P4.3", "P4.4", "P4.5",
    "P5.1", "P5.2",
    "P6.1", "P6.2",
    "P7.1",
)

CANONICAL_HIDDEN_IDS: tuple[str, ...] = (
    *[f"H1.{i:02d}" for i in range(1, 13)],  # 12
    *[f"H2.{i:02d}" for i in range(1, 11)],  # 10
    *[f"H3.{i:02d}" for i in range(1, 31)],  # 30
    *[f"H4.{i:02d}" for i in range(1, 37)],  # 36
    *[f"H5.{i:02d}" for i in range(1, 9)],   # 8
    *[f"H6.{i:02d}" for i in range(1, 9)],   # 8
    *[f"H7.{i:02d}" for i in range(1, 5)],   # 4
)

CANONICAL_DOI_ONLY_IDS: tuple[str, ...] = (
    "D1.01", "D1.02", "D1.03",
    "D2.01", "D2.02", "D2.03", "D2.04",
    "D3.01", "D3.02", "D3.03", "D3.04",
    "D4.01", "D4.02", "D4.03", "D4.04", "D4.05", "D4.06",
    "D5.01", "D5.02",
    "D6.01", "D6.02", "D6.03",
    "D7.01", "D7.02",
)

CANONICAL_SHADOW_H_IDS: tuple[str, ...] = (
    "SH1.01",
    "SH2.01",
    "SH3.01", "SH3.02",
    "SH4.01", "SH4.02", "SH4.03", "SH4.04",
    "SH5.01",
    "SH6.01",
    "SH7.01",
)

CANONICAL_DFT_G5_IDS: tuple[str, ...] = ("G5.01", "G5.02", "G5.03", "G5.04")
CANONICAL_BONUS_CORE_IDS: tuple[str, ...] = ("B1.01", "B1.02")
CANONICAL_BONUS_IDS: tuple[str, ...] = CANONICAL_BONUS_CORE_IDS + CANONICAL_DFT_G5_IDS

CANONICAL_SUITES: dict[str, tuple[str, ...]] = {
    "public": CANONICAL_PUBLIC_IDS,
    "hidden": CANONICAL_HIDDEN_IDS,
    "doi_only": CANONICAL_DOI_ONLY_IDS,
    "doi": CANONICAL_PUBLIC_IDS + CANONICAL_DOI_ONLY_IDS,
    "all": CANONICAL_PUBLIC_IDS + CANONICAL_HIDDEN_IDS,
    "shadow_h": CANONICAL_SHADOW_H_IDS,
    "dft_g5": CANONICAL_DFT_G5_IDS,
    "bonus_core": CANONICAL_BONUS_CORE_IDS,
    "bonus": CANONICAL_BONUS_IDS,
}

assert len(CANONICAL_SUITES["public"]) == 20
assert len(CANONICAL_SUITES["hidden"]) == 108
assert len(CANONICAL_SUITES["doi_only"]) == 24
assert len(CANONICAL_SUITES["doi"]) == 44
assert len(CANONICAL_SUITES["all"]) == 128
assert len(CANONICAL_SUITES["shadow_h"]) == 11
assert len(CANONICAL_SUITES["dft_g5"]) == 4
assert len(CANONICAL_SUITES["bonus_core"]) == 2
assert len(CANONICAL_SUITES["bonus"]) == 6

ALL_KNOWN_TEST_IDS: frozenset[str] = frozenset(
    tid for ids in CANONICAL_SUITES.values() for tid in ids
)

REQUIRED_DFT_METRICS_KEYS: tuple[str, ...] = (
    "test",
    "seed",
    "mode",
    "pass",
    "status",
    "chain_length",
    "checks",
    "errors",
    "bits_compared",
    "bit_errors",
    "first_mismatch_bit",
    "stim_ab_toggled_bits",
    "normal_mode_scan_out_checks",
    "normal_mode_scan_out_errors",
    "last_expected_hex",
    "last_actual_hex",
)


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            b = f.read(65536)
            if not b:
                break
            h.update(b)
    return h.hexdigest()


def atomic_write_json(path: str, obj: dict) -> None:
    parent = os.path.dirname(os.path.abspath(path))
    os.makedirs(parent, exist_ok=True)
    fd, tmp_p = tempfile.mkstemp(prefix=".tmp_json_", suffix=".json", dir=parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
            json.dump(obj, f, indent=2, ensure_ascii=False)
            f.write("\n")
        os.replace(tmp_p, path)
    finally:
        if os.path.exists(tmp_p):
            try:
                os.remove(tmp_p)
            except OSError:
                pass


def is_strict_int(val: object) -> bool:
    return isinstance(val, int) and not isinstance(val, bool)


def exe(qbin: str, name: str) -> str:
    p = os.path.join(qbin, name + (".exe" if os.name == "nt" else ""))
    return p if os.path.isfile(p) else os.path.join(qbin, name)


def find_questa_bin() -> str:
    vsim_name = "vsim.exe" if os.name == "nt" else "vsim"
    env_bin = os.environ.get("QUESTA_BIN")
    if env_bin and (os.path.isfile(os.path.join(env_bin, vsim_name)) or os.path.isfile(os.path.join(env_bin, "vsim"))):
        selected = env_bin
    else:
        patterns = [
            r"C:\questasim*\win64", r"D:\questasim*\win64", r"E:\questasim*\win64",
            r"C:\Siemens\**\win64", r"D:\Siemens\**\win64",
            r"C:\mentor*\**\win64", r"D:\mentor*\**\win64",
            r"C:\intelFPGA*\**\win64", r"D:\intelFPGA*\**\win64",
            r"C:\modeltech*\win64", r"D:\modeltech*\win64",
            "/tools/**/bin", "/opt/**/bin", "/cad/**/bin", "/eda/**/bin",
        ]
        found = []
        for pat in patterns:
            for d in glob.glob(pat, recursive=True):
                if os.path.isfile(os.path.join(d, vsim_name)):
                    found.append(d)
        vsim_path = shutil.which("vsim")
        if vsim_path:
            found.append(os.path.dirname(vsim_path))
        if not found:
            raise RuntimeError("Không tìm thấy QuestaSim (vsim). Hãy nạp PATH hoặc đặt QUESTA_BIN.")
        found.sort(key=lambda p: ("2025" in p, "2024" in p, p), reverse=True)
        selected = found[0]

    lic_2024 = r"C:\ProgramData\MentorGraphics\License\license.dat"
    if os.name == "nt" and os.path.isfile(lic_2024):
        os.environ.setdefault("SALT_LICENSE_SERVER", lic_2024)
        os.environ.setdefault("MGLS_LICENSE_FILE", lic_2024)
        os.environ.setdefault("LM_LICENSE_FILE", lic_2024)
    return selected


# Kiểm tra tính đầy đủ & duy nhất của danh sách bài test và tập (test, seed)
def parse_suite_file_lines(sfile: str) -> list[str]:
    tests: list[str] = []
    with open(sfile, encoding="utf-8") as f:
        for line in f:
            s = line.strip()
            if not s or s.startswith("#"):
                continue
            # Tách phần tử trước dấu # chú thích cuối dòng nếu có
            s_clean = s.split("#", 1)[0].strip()
            if s_clean:
                tests.extend(s_clean.split())
    return tests


def validate_suite_test_list(
    suite_name: str,
    tests: list[str],
    canonical_ids: tuple[str, ...] | None,
) -> list[str]:
    errors: list[str] = []
    if len(tests) == 0:
        if canonical_ids:
            errors.append(
                f"EMPTY_SUITE ({suite_name}): 0 tests found; missing all {len(canonical_ids)} mandatory IDs: {list(canonical_ids)}"
            )
        else:
            errors.append(f"EMPTY_SUITE ({suite_name}): 0 tests found")
        return errors

    counts = collections.Counter(tests)
    dup_ids = [tid for tid, cnt in counts.items() if cnt > 1]
    if dup_ids:
        dup_desc = {tid: counts[tid] for tid in dup_ids}
        errors.append(f"DUPLICATE_TEST_IDS ({suite_name}): duplicate IDs {dup_desc}")

    if canonical_ids is not None:
        seen = set(tests)
        canon_set = set(canonical_ids)
        missing = [tid for tid in canonical_ids if tid not in seen]
        extra = [tid for tid in tests if tid not in canon_set]
        if missing:
            errors.append(
                f"MISSING_MANDATORY_TESTS ({suite_name}): missing {len(missing)}/{len(canonical_ids)} IDs: {missing}"
            )
        if extra:
            unique_extra = list(dict.fromkeys(extra))
            errors.append(
                f"UNEXPECTED_EXTRA_TESTS ({suite_name}): extra IDs not in canonical suite: {unique_extra}"
            )
    return errors


def validate_executed_pairs(
    suite_name: str,
    expected_tests: list[str],
    seeds: list[int],
    executed_pairs: list[tuple[str, int]],
) -> list[str]:
    errors: list[str] = []
    expected_pairs = [(t, int(sd)) for sd in seeds for t in expected_tests]
    if len(expected_pairs) == 0:
        errors.append(f"EMPTY_EXECUTION_PLAN ({suite_name}): 0 (test_id, seed) pairs scheduled")
        return errors

    pair_counts = collections.Counter(executed_pairs)
    dup_pairs = [f"{t}@seed{sd}(x{cnt})" for (t, sd), cnt in pair_counts.items() if cnt > 1]
    if dup_pairs:
        errors.append(f"DUPLICATE_EXECUTED_PAIRS ({suite_name}): {dup_pairs}")

    exec_set = set(executed_pairs)
    exp_set = set(expected_pairs)
    missing_pairs = [f"{t}@seed{sd}" for (t, sd) in expected_pairs if (t, sd) not in exec_set]
    extra_pairs = [f"{t}@seed{sd}" for (t, sd) in executed_pairs if (t, sd) not in exp_set]
    if missing_pairs:
        errors.append(
            f"MISSING_EXECUTED_PAIRS ({suite_name}): missing {len(missing_pairs)}/{len(expected_pairs)} pairs: {missing_pairs}"
        )
    if extra_pairs:
        errors.append(f"UNEXPECTED_EXECUTED_PAIRS ({suite_name}): extra pairs: {list(dict.fromkeys(extra_pairs))}")
    return errors


# Kiểm tra dft_metrics.json mới cho từng lượt G5.*
def validate_dft_metrics_file(
    dft_json_path: str,
    test_id: str,
    expected_seed: int,
    expected_mode: str,
    log_status: str,
    log_checks: str,
    log_errors: str,
    min_mtime: float | None = None,
) -> tuple[bool, dict | None, str]:
    if not os.path.isfile(dft_json_path):
        return False, None, f"Missing fresh dft_metrics.json for {test_id}@seed{expected_seed}"

    if min_mtime is not None:
        try:
            f_mtime = os.path.getmtime(dft_json_path)
            if f_mtime < min_mtime - 2.0:
                return (
                    False,
                    None,
                    f"Stale dft_metrics.json mtime={f_mtime:.3f} < launch={min_mtime:.3f} for {test_id}@seed{expected_seed}",
                )
        except OSError as exc:
            return False, None, f"Cannot stat dft_metrics.json: {exc}"

    try:
        raw_txt = open(dft_json_path, encoding="utf-8").read()
        dm = json.loads(raw_txt)
    except Exception as exc:
        return False, None, f"Corrupt/invalid JSON in dft_metrics.json for {test_id}@seed{expected_seed}: {exc}"

    if not isinstance(dm, dict):
        return False, None, f"dft_metrics.json root must be JSON object for {test_id}@seed{expected_seed}"

    missing_keys = [k for k in REQUIRED_DFT_METRICS_KEYS if k not in dm or dm[k] is None]
    if missing_keys:
        return False, None, f"Incomplete dft_metrics.json schema (missing {missing_keys}) for {test_id}@seed{expected_seed}"

    int_keys = (
        "seed",
        "chain_length",
        "checks",
        "errors",
        "bits_compared",
        "bit_errors",
        "first_mismatch_bit",
        "stim_ab_toggled_bits",
        "normal_mode_scan_out_checks",
        "normal_mode_scan_out_errors",
    )
    for ik in int_keys:
        if not is_strict_int(dm[ik]):
            return False, None, f"Field '{ik}' must be integer in dft_metrics.json, got {dm[ik]!r}"

    if not isinstance(dm["pass"], bool):
        return False, None, f"Field 'pass' must be boolean in dft_metrics.json, got {dm['pass']!r}"

    if dm["test"] != test_id:
        return False, None, f"Test ID mismatch in dft_metrics.json: got {dm['test']!r}, expected {test_id!r}"

    if int(dm["seed"]) != int(expected_seed):
        return False, None, f"Seed mismatch in dft_metrics.json: got {dm['seed']!r}, expected {expected_seed}"

    if dm["mode"] != expected_mode:
        return False, None, f"Mode mismatch in dft_metrics.json: got {dm['mode']!r}, expected {expected_mode!r}"

    if int(dm["chain_length"]) != 181:
        return False, None, f"chain_length mismatch in dft_metrics.json: got {dm['chain_length']}, expected 181"

    for hk in ("last_expected_hex", "last_actual_hex"):
        if not isinstance(dm[hk], str) or not re.match(r"^0x[0-9a-fA-F]+$", dm[hk]):
            return False, None, f"Invalid hex field '{hk}'={dm[hk]!r} in dft_metrics.json"

    if log_checks != "":
        if int(dm["checks"]) != int(log_checks):
            return False, None, f"checks mismatch: dft_metrics.json={dm['checks']} vs sim.log={log_checks}"
    if log_errors != "":
        if int(dm["errors"]) != int(log_errors):
            return False, None, f"errors mismatch: dft_metrics.json={dm['errors']} vs sim.log={log_errors}"

    be = int(dm["bit_errors"])
    fmb = int(dm["first_mismatch_bit"])
    errs = int(dm["errors"])
    if (be > 0) != (fmb >= 0):
        return False, None, f"Inconsistent bit_errors={be} vs first_mismatch_bit={fmb} in dft_metrics.json"
    if be > 0 and errs <= 0:
        return False, None, f"bit_errors={be} > 0 while errors={errs} in dft_metrics.json"

    if log_status == "PASS":
        if dm["status"] != "PASS" or dm["pass"] is not True:
            return False, None, f"PASS log contradicted by dft_metrics.json status={dm['status']!r}, pass={dm['pass']!r}"
        if errs != 0 or be != 0 or fmb != -1 or int(dm["normal_mode_scan_out_errors"]) != 0:
            return (
                False,
                None,
                f"Non-zero error counters in dft_metrics.json on PASS: errors={errs}, bit_errors={be}, first_mismatch_bit={fmb}",
            )
        if test_id in ("G5.01", "G5.02", "G5.04") and int(dm["bits_compared"]) <= 0:
            return False, None, f"Expected bits_compared > 0 for {test_id}, got {dm['bits_compared']}"
        if test_id == "G5.02" and int(dm["stim_ab_toggled_bits"]) < 25:
            return False, None, f"Expected stim_ab_toggled_bits >= 25 for G5.02, got {dm['stim_ab_toggled_bits']}"
        if test_id == "G5.03" and int(dm["normal_mode_scan_out_checks"]) <= 0:
            return False, None, f"Expected normal_mode_scan_out_checks > 0 for G5.03, got {dm['normal_mode_scan_out_checks']}"
    else:
        # Với lượt lỗi phần cứng thật (ví dụ F1..F4), dft_metrics.json phải phản ánh đúng trạng thái FAIL
        if dm["status"] == "PASS" or dm["pass"] is True:
            return False, None, f"Non-PASS log ({log_status}) contradicted by dft_metrics.json PASS/pass=True"

    return True, dm, ""


# Kiểm chứng chú thích SDF của toàn bộ FF chuỗi quét & phân loại cảnh báo SDF
def extract_netlist_ff_inventory(nl_path: str) -> dict:
    nl_txt = open(nl_path, encoding="utf-8", errors="ignore").read()
    ff_matches = re.findall(
        r"(sky130_fd_sc_hd__s?df\w+)\s+(\\?\S+)\s*\(([^;]*?)\);",
        nl_txt,
        flags=re.S,
    )
    all_ffs: dict[str, dict] = {}
    cdc_meta_ffs: list[dict] = []
    cdc_sync_ffs: list[dict] = []
    scan_ffs: list[str] = []

    for cell_type, inst_raw, body in ff_matches:
        inst_name = inst_raw.lstrip("\\")
        qm = re.search(r"\.Q\(\s*([^)]+?)\s*\)", body)
        q_net = qm.group(1).strip() if qm else ""
        entry = {"instance": inst_name, "cell_type": cell_type, "q_net": q_net}
        all_ffs[inst_name] = entry
        if ("meta_q" in q_net) or ("meta_q" in inst_name):
            cdc_meta_ffs.append({
                "dut_path": f"/tb_dft_top/dut/{inst_name}",
                "instance": inst_name,
                "cell_type": cell_type,
                "rtl_signal": q_net,
                "reason": "1st-stage 2-FF asynchronous CDC synchronizer input FF (excluded from G5 scan chain by design)",
            })
        elif ("u_sync_" in q_net) or ("u_cdc_sync_" in inst_name) or (not cell_type.startswith("sky130_fd_sc_hd__sdf")):
            cdc_sync_ffs.append(entry)
        else:
            scan_ffs.append(inst_name)

    cdc_meta_ffs.sort(key=lambda x: x["instance"])
    scan_ffs.sort()
    return {
        "total_ff_count": len(all_ffs),
        "scan_ff_count": len(scan_ffs),
        "cdc_meta_ff_count": len(cdc_meta_ffs),
        "cdc_second_stage_ff_count": len(cdc_sync_ffs),
        "all_ff_instances": all_ffs,
        "scan_ff_instances": scan_ffs,
        "cdc_tcheck_off_meta_ffs": cdc_meta_ffs,
    }


def verify_sdf_ff_annotation(nl_path: str, sdf_path: str) -> dict:
    inv = extract_netlist_ff_inventory(nl_path)
    errors: list[str] = []
    if inv["total_ff_count"] != 191 or inv["scan_ff_count"] != 181 or inv["cdc_meta_ff_count"] != 5:
        errors.append(
            f"Unexpected netlist FF inventory: total={inv['total_ff_count']} (exp 191), "
            f"scan={inv['scan_ff_count']} (exp 181), cdc_meta={inv['cdc_meta_ff_count']} (exp 5)"
        )

    if not os.path.isfile(sdf_path) or os.path.getsize(sdf_path) == 0:
        return {
            "ok": False,
            "errors": [f"Missing or empty SDF file: {sdf_path}"],
            "netlist_total_ffs": inv["total_ff_count"],
            "netlist_scan_ffs": inv["scan_ff_count"],
            "annotated_total_ffs": 0,
            "annotated_scan_ffs": 0,
            "cdc_tcheck_off_meta_ffs": inv["cdc_tcheck_off_meta_ffs"],
        }

    sdf_txt = open(sdf_path, encoding="utf-8", errors="replace").read()
    # Trích xuất từng khối (CELL (CELLTYPE "sky130_fd_sc_hd__(s)df...") (INSTANCE <inst>) ... (TIMINGCHECK ...))
    cell_iter = re.finditer(
        r'\(CELL\s*\(CELLTYPE\s+"(sky130_fd_sc_hd__s?df\w+)"\)\s*\(INSTANCE\s+([^\)\s]+)\)(.*?)(?=\n\s*\(CELL\b|\Z)',
        sdf_txt,
        flags=re.S,
    )
    sdf_ff_map: dict[str, dict] = {}
    for m in cell_iter:
        ctype, inst_raw, cbody = m.group(1), m.group(2).strip(), m.group(3)
        inst = inst_raw.replace("\\", "")
        has_iopath = "(IOPATH CLK Q" in cbody
        has_tcheck = "(TIMINGCHECK" in cbody and ("(SETUPHOLD" in cbody or "(SETUP" in cbody or "(HOLD" in cbody)
        sdf_ff_map[inst] = {"cell_type": ctype, "has_iopath_clk_q": has_iopath, "has_timingcheck": has_tcheck}

    nl_all_set = set(inv["all_ff_instances"].keys())
    nl_scan_set = set(inv["scan_ff_instances"])
    sdf_all_set = set(sdf_ff_map.keys())

    missing_scan = sorted(nl_scan_set - sdf_all_set)
    missing_other = sorted((nl_all_set - nl_scan_set) - sdf_all_set)
    extra_unknown = sorted(sdf_all_set - nl_all_set)
    incomplete_scan = sorted(
        inst for inst in (nl_scan_set & sdf_all_set)
        if not (sdf_ff_map[inst]["has_iopath_clk_q"] and sdf_ff_map[inst]["has_timingcheck"])
    )
    type_mismatch = sorted(
        inst for inst in (nl_all_set & sdf_all_set)
        if sdf_ff_map[inst]["cell_type"] != inv["all_ff_instances"][inst]["cell_type"]
    )

    if missing_scan:
        errors.append(
            f"Missing SDF CELL annotation for {len(missing_scan)}/{len(nl_scan_set)} scan FFs (sample: {missing_scan[:10]})"
        )
    if incomplete_scan:
        errors.append(
            f"Scan FFs missing IOPATH CLK->Q or TIMINGCHECK in SDF ({len(incomplete_scan)} FFs, sample: {incomplete_scan[:10]})"
        )
    if missing_other:
        errors.append(f"Missing SDF CELL annotation for {len(missing_other)} CDC FFs: {missing_other}")
    if extra_unknown:
        errors.append(
            f"SDF references {len(extra_unknown)} FF instances absent from netlist (wrong-netlist SDF, sample: {extra_unknown[:10]})"
        )
    if type_mismatch:
        errors.append(f"SDF FF celltype mismatch vs netlist on {len(type_mismatch)} instances (sample: {type_mismatch[:10]})")

    annotated_scan = len(nl_scan_set & sdf_all_set) - len(incomplete_scan)
    return {
        "ok": len(errors) == 0,
        "errors": errors,
        "netlist_total_ffs": inv["total_ff_count"],
        "netlist_scan_ffs": inv["scan_ff_count"],
        "annotated_total_ffs": len(nl_all_set & sdf_all_set),
        "annotated_scan_ffs": annotated_scan,
        "cdc_tcheck_off_meta_ffs": inv["cdc_tcheck_off_meta_ffs"],
    }


def build_sdf_cell_line_index(sdf_lines: list[str]) -> list[tuple[str, str]]:
    """
    Ánh xạ 0-based mỗi dòng SDF -> (enclosing_celltype, enclosing_instance).
    Ví dụ:
      - Khối đỉnh (CELL (CELLTYPE "tt_um_hust_apb_uart") (INSTANCE) ...) -> ("tt_um_hust_apb_uart", "")
      - Khối FF   (CELL (CELLTYPE "sky130_fd_sc_hd__dfrtp_1") (INSTANCE _1893_) ...) -> ("sky130_fd_sc_hd__dfrtp_1", "_1893_")
    """
    n = len(sdf_lines)
    index: list[tuple[str, str]] = [("", "")] * n
    cur_ctype = ""
    cur_inst = ""
    in_cell = False
    cell_depth = 0

    for i, raw_ln in enumerate(sdf_lines):
        stripped = raw_ln.strip()
        if not in_cell and re.match(r"^\(CELL\b", stripped):
            in_cell = True
            cell_depth = 0
            cur_ctype = ""
            cur_inst = ""
            lookahead = "\n".join(sdf_lines[i : min(n, i + 6)])
            mc = re.search(r'\(CELLTYPE\s+"([^"]+)"\)', lookahead)
            if mc:
                cur_ctype = mc.group(1).strip()
            mi = re.search(r"\(INSTANCE(?:\s+([^\)\s]+))?\s*\)", lookahead)
            if mi:
                cur_inst = (mi.group(1) or "").strip().replace("\\", "")

        if in_cell:
            index[i] = (cur_ctype, cur_inst)
            # Đếm ngoặc đơn ngoài chuỗi trích dẫn để biết khi nào đóng khối (CELL ...)
            no_quotes = re.sub(r'"[^"]*"', '""', raw_ln)
            cell_depth += no_quotes.count("(") - no_quotes.count(")")
            if cell_depth <= 0:
                in_cell = False
                cur_ctype = ""
                cur_inst = ""

    return index


def normalize_sdf_ref_path(raw_path: str | None) -> str:
    """
    Chuẩn hóa đường dẫn/bí danh SDF trong thông điệp cảnh báo vsim:
      - Đổi '\\' -> '/'
      - Chỉ lược bỏ tiền tố './' ở thư mục hiện hành (ví dụ './dut.sdf' -> 'dut.sdf')
      - Luôn giữ nguyên '../' và mọi thành phần thư mục ('../older/dut.sdf' != 'dut.sdf').
    """
    if raw_path is None:
        return ""
    s = str(raw_path).strip().strip("\"'").replace("\\", "/")
    while s.startswith("./"):
        s = s[2:]
    return s


def extract_sdf_warning_locus(rest: str) -> tuple[str, str | None, str]:
    """
    Tách (raw_sdf_file, line_tok_or_none, message) từ phần thân cảnh báo sau '** Warning: (<code>) ':
      1) '<file>(<line_tok>): <msg>' -> (file, line_tok, msg)  [kể cả 'dut.sdf(): <msg>']
      2) '<file.sdf>: <msg>'         -> (file, None, msg)      [không có ngoặc số dòng, ví dụ 'dut.sdf: <msg>']
      3) '<msg>'                     -> ('', None, rest)       [mất hoàn toàn phần '<file>(<line>):']
    """
    m_paren = re.match(r"^(?P<sdf_file>(?:[A-Za-z]:)?[^\s:()]+)\((?P<line_tok>[^)]*)\):\s*(?P<msg>.+)$", rest)
    if m_paren:
        return (
            m_paren.group("sdf_file").strip(),
            m_paren.group("line_tok").strip(),
            m_paren.group("msg").strip(),
        )
    m_bare_sdf = re.match(r"^(?P<sdf_file>(?:[A-Za-z]:)?[^\s:()]+\.sdf):\s*(?P<msg>.+)$", rest, re.I)
    if m_bare_sdf:
        return (
            m_bare_sdf.group("sdf_file").strip(),
            None,
            m_bare_sdf.group("msg").strip(),
        )
    return "", None, rest


def classify_sdf_warning_detailed(
    code: str,
    sdf_line: int,
    msg: str,
    sdf_stmt: str = "",
    *,
    observed_sdf_file: str = "",
    expected_sdf_file: str = "dut.sdf",
    has_valid_sdf_lines: bool = True,
    sdf_total_lines: int = 0,
    has_line_number: bool = True,
    enclosing_celltype: str = "",
    enclosing_instance: str = "",
) -> tuple[bool, str, str, str]:
    """
    Trả về (whitelisted, path_category, reason_code, reason_detail).
    Quy tắc (kiểm tra danh tính tệp SDF TRƯỚC số dòng):
      0. Bắt buộc kiểm tra danh tính tệp/bí danh SDF TRƯỚC TIÊN (SDF_WARNING_WRONG_FILE):
         Nếu cảnh báo trỏ tới tệp khác expected_sdf_file (ví dụ 'old_build.sdf' hoặc '../older/dut.sdf'
         thay vì 'dut.sdf'), từ chối ngay lập tức trước khi xét số dòng!
      1. Bắt buộc có danh sách dòng SDF thật khác rỗng (MISSING_SDF_LINES -> từ chối).
      2. Bắt buộc thông báo cảnh báo có số dòng nguyên dương <sdf_file>(<line_no>) (MISSING_SDF_LINE_NUMBER -> từ chối).
      3. Bắt buộc 1 <= line_no <= len(sdf_lines) (SDF_LINE_OUT_OF_RANGE -> từ chối).
      4. Truy xuất câu lệnh thật sdf_lines[line_no - 1] và khối (CELL ...) bao quanh, đối chiếu chéo với thông điệp cảnh báo:
         - vsim-SDF-3438: bắt buộc nằm trong CELL đỉnh tt_um_hust_apb_uart (INSTANCE rỗng) và là câu lệnh
           (INTERCONNECT <buf_inst>.X uo_out[0..7] ...) khớp cổng/driver trong thông điệp.
         - vsim-SDF-16107: bắt buộc nằm trong CELL đỉnh tt_um_hust_apb_uart (INSTANCE rỗng) và là câu lệnh
           (INTERCONNECT <tie_inst>.LO uio_(oe|out)[0..7] ...) khớp chính xác <tie_inst> và nhánh uio_oe/uio_out trong thông điệp.
    """
    exp_sdf_norm = normalize_sdf_ref_path(expected_sdf_file)
    obs_sdf_norm = normalize_sdf_ref_path(observed_sdf_file)
    if not exp_sdf_norm:
        return (
            False,
            "unwhitelisted_sdf_warning",
            "MISSING_EXPECTED_SDF_BINDING",
            "Expected SDF file/alias binding is missing or empty",
        )
    if obs_sdf_norm and obs_sdf_norm != exp_sdf_norm:
        return (
            False,
            "unwhitelisted_sdf_warning",
            "SDF_WARNING_WRONG_FILE",
            f"SDF warning ({code}) references file {obs_sdf_norm!r} instead of bound SDF alias {exp_sdf_norm!r}",
        )

    if not has_valid_sdf_lines or sdf_total_lines <= 0:
        return (
            False,
            "unwhitelisted_sdf_warning",
            "MISSING_SDF_LINES",
            "Non-empty sdf_lines loaded from the actual SDF file are required to classify SDF warnings",
        )

    if not has_line_number or sdf_line < 1:
        return (
            False,
            "unwhitelisted_sdf_warning",
            "MISSING_SDF_LINE_NUMBER",
            f"SDF warning ({code}) is missing an explicit positive integer <sdf_file>(<line_no>) reference",
        )

    if sdf_line > sdf_total_lines:
        return (
            False,
            "unwhitelisted_sdf_warning",
            "SDF_LINE_OUT_OF_RANGE",
            f"SDF line {sdf_line} is out of range (1..{sdf_total_lines})",
        )

    stmt = sdf_stmt.strip()
    if not stmt:
        return (
            False,
            "unwhitelisted_sdf_warning",
            "EMPTY_SDF_STATEMENT",
            f"SDF line {sdf_line} resolved to an empty statement",
        )

    if code == "vsim-SDF-3438":
        if "Annotating cell drivers of INTERCONNECT source port" not in msg:
            return (
                False,
                "unwhitelisted_sdf_warning",
                "SDF_WARNING_MESSAGE_MISMATCH",
                f"vsim-SDF-3438 message does not match expected cell-driver annotation notice: {msg}",
            )
        if not stmt.startswith("(INTERCONNECT "):
            return (
                False,
                "unwhitelisted_sdf_warning",
                "NON_EXEMPT_SDF_STATEMENT",
                f"vsim-SDF-3438 at line {sdf_line} points to non-INTERCONNECT statement '{stmt}' "
                f"(cell={enclosing_celltype or 'unknown'}, instance={enclosing_instance or '-'})",
            )
        if enclosing_celltype and (enclosing_celltype != "tt_um_hust_apb_uart" or enclosing_instance != ""):
            return (
                False,
                "unwhitelisted_sdf_warning",
                "NON_EXEMPT_ENCLOSING_CELL",
                f"vsim-SDF-3438 at line {sdf_line} is inside ({enclosing_celltype} {enclosing_instance}) instead of top tt_um_hust_apb_uart",
            )
        m_3438 = re.match(
            r"^\(INTERCONNECT\s+(?P<src_inst>[A-Za-z0-9_\\]+)\.(?P<src_pin>X)\s+"
            r"(?P<dst_port>uo_out\[(?P<dst_bit>[0-7])\])\s+\([^)]*\)(?:\s+\([^)]*\))?\)$",
            stmt,
        )
        if not m_3438:
            return (
                False,
                "unwhitelisted_sdf_warning",
                "NON_EXEMPT_SDF_PATH",
                f"vsim-SDF-3438 at line {sdf_line} targets non-exempted interconnect '{stmt}' "
                "(only output buffer <inst>.X -> uo_out[0..7] is permitted)",
            )
        src_inst_clean = m_3438.group("src_inst").replace("\\", "")
        dst_port = m_3438.group("dst_port")
        # Nếu thông điệp vsim có nêu cụ thể đường dẫn instance/cổng thì bắt buộc khớp chéo
        m_msg_port = re.search(r"uo_out\[(\d+)\]", msg)
        if m_msg_port and f"uo_out[{m_msg_port.group(1)}]" != dst_port:
            return (
                False,
                "unwhitelisted_sdf_warning",
                "SDF_WARNING_INSTANCE_PORT_MISMATCH",
                f"vsim-SDF-3438 port mismatch at line {sdf_line}: msg={m_msg_port.group(0)} vs sdf={dst_port}",
            )
        m_msg_inst = re.search(r"/tb_dft_top/dut/([A-Za-z0-9_]+)(?:/|\.)", msg)
        if m_msg_inst and m_msg_inst.group(1) != src_inst_clean:
            return (
                False,
                "unwhitelisted_sdf_warning",
                "SDF_WARNING_INSTANCE_PORT_MISMATCH",
                f"vsim-SDF-3438 driver mismatch at line {sdf_line}: msg={m_msg_inst.group(1)} vs sdf={src_inst_clean}",
            )
        return (
            True,
            "uo_out_buf_to_top_port_interconnect",
            "WHITELISTED_BENIGN_PATH",
            f"Verified {src_inst_clean}.X -> {dst_port} at SDF line {sdf_line}",
        )

    if code == "vsim-SDF-16107":
        m_msg = re.search(
            r"The interconnect '/tb_dft_top/dut/(?P<msg_inst>[A-Za-z0-9_]+)/LO' "
            r"is not connected to the destination '/tb_dft_top/dut/(?P<msg_bus>uio_(?:oe|out))(?:\[(?P<msg_bit>\d+)\])?'\.",
            msg,
        )
        if not m_msg:
            return (
                False,
                "unwhitelisted_sdf_warning",
                "SDF_WARNING_MESSAGE_MISMATCH",
                f"vsim-SDF-16107 message does not match permitted tie-low .LO -> uio_oe/uio_out pattern: {msg}",
            )
        if not stmt.startswith("(INTERCONNECT "):
            return (
                False,
                "unwhitelisted_sdf_warning",
                "NON_EXEMPT_SDF_STATEMENT",
                f"vsim-SDF-16107 at line {sdf_line} points to non-INTERCONNECT statement '{stmt}' "
                f"(cell={enclosing_celltype or 'unknown'}, instance={enclosing_instance or '-'})",
            )
        if enclosing_celltype and (enclosing_celltype != "tt_um_hust_apb_uart" or enclosing_instance != ""):
            return (
                False,
                "unwhitelisted_sdf_warning",
                "NON_EXEMPT_ENCLOSING_CELL",
                f"vsim-SDF-16107 at line {sdf_line} is inside ({enclosing_celltype} {enclosing_instance}) instead of top tt_um_hust_apb_uart",
            )
        m_16107 = re.match(
            r"^\(INTERCONNECT\s+(?P<sdf_inst>[A-Za-z0-9_\\]+)\.LO\s+"
            r"(?P<sdf_bus>uio_(?:oe|out))\[(?P<sdf_bit>[0-7])\]\s+\([^)]*\)(?:\s+\([^)]*\))?\)$",
            stmt,
        )
        if not m_16107:
            return (
                False,
                "unwhitelisted_sdf_warning",
                "NON_EXEMPT_SDF_PATH",
                f"vsim-SDF-16107 at line {sdf_line} targets non-exempted interconnect '{stmt}' "
                "(only tie-low <tie_inst>.LO -> uio_oe/uio_out[0..7] is permitted)",
            )
        sdf_inst_clean = m_16107.group("sdf_inst").replace("\\", "")
        sdf_bus = m_16107.group("sdf_bus")
        sdf_bit = m_16107.group("sdf_bit")
        msg_inst = m_msg.group("msg_inst")
        msg_bus = m_msg.group("msg_bus")
        msg_bit = m_msg.group("msg_bit")
        if sdf_inst_clean != msg_inst or sdf_bus != msg_bus or (msg_bit is not None and msg_bit != sdf_bit):
            return (
                False,
                "unwhitelisted_sdf_warning",
                "SDF_WARNING_INSTANCE_PORT_MISMATCH",
                f"vsim-SDF-16107 instance/port mismatch at line {sdf_line}: "
                f"warning references {msg_inst}.LO -> {msg_bus}{f'[{msg_bit}]' if msg_bit is not None else ''}, "
                f"but SDF line has {sdf_inst_clean}.LO -> {sdf_bus}[{sdf_bit}]",
            )
        return (
            True,
            "unused_uio_tie_low_conb_to_port",
            "WHITELISTED_BENIGN_PATH",
            f"Verified {sdf_inst_clean}.LO -> {sdf_bus}[{sdf_bit}] at SDF line {sdf_line}",
        )

    return (
        False,
        "unwhitelisted_sdf_warning",
        "UNWHITELISTED_SDF_WARNING_CODE",
        f"SDF warning code '{code}' is not in the permitted whitelist",
    )


def classify_sdf_warning(code: str, sdf_line: int, msg: str, sdf_stmt: str = "") -> tuple[bool, str]:
    """
    Hàm tương thích trả về (whitelisted, path_category); bắt buộc có sdf_line >= 1 và sdf_stmt hợp lệ!
    """
    has_stmt = bool(sdf_stmt and sdf_stmt.strip())
    wl_ok, category, _, _ = classify_sdf_warning_detailed(
        code=code,
        sdf_line=sdf_line,
        msg=msg,
        sdf_stmt=sdf_stmt,
        has_valid_sdf_lines=has_stmt,
        sdf_total_lines=max(sdf_line, 1) if (sdf_line >= 1 and has_stmt) else 0,
        has_line_number=(sdf_line >= 1),
    )
    return wl_ok, category


def loaded_sdf_instances_clean(raw_list: list[str]) -> list[str]:
    out: list[str] = []
    for item in raw_list:
        cleaned = normalize_sdf_ref_path(item).rstrip(":;,")
        if cleaned and cleaned not in out:
            out.append(cleaned)
    return out


def parse_and_validate_sdf_sim_log(
    log_txt: str,
    corner_name: str,
    sdf_lines: list[str] | None = None,
    *,
    expected_sdf_file: str = "dut.sdf",
    source_sdf_path: str | None = None,
    sdf_sha256: str | None = None,
) -> dict:
    exp_sdf_norm = normalize_sdf_ref_path(expected_sdf_file)
    has_valid_sdf_lines = (
        isinstance(sdf_lines, (list, tuple))
        and len(sdf_lines) > 0
        and any(isinstance(s, str) and s.strip() for s in sdf_lines)
    )
    eff_sdf_lines: list[str] = list(sdf_lines) if has_valid_sdf_lines and sdf_lines is not None else []
    sdf_total_lines = len(eff_sdf_lines)
    cell_line_idx = build_sdf_cell_line_index(eff_sdf_lines) if has_valid_sdf_lines else []

    backannotated = "SDF Backannotation Successfully Completed" in log_txt
    loaded_instances_files = [
        normalize_sdf_ref_path(m.group(1))
        for m in re.finditer(r"Loading instances from\s+([^\s\"']+)", log_txt)
    ]
    vsim_sdf_targets = [
        normalize_sdf_ref_path(m.group(1))
        for m in re.finditer(r'-sdf(?:max|min|typ)\s+"?(?:[^"=\s]+?=)?([^"\s]+)"?', log_txt)
    ]

    sdf_err_lines = [
        ln.strip()
        for ln in log_txt.splitlines()
        if re.search(r"(\*\* Error:.*SDF|vsim-SDF-\d+.*Error|Failed to find INSTANCE|Unable to open SDF|SDF Compiler.*Error)", ln, re.I)
        or (re.search(r"^\*\* Error:", ln.lstrip("# ").strip()) and "SDF" in ln)
    ]
    # Bắt cả lỗi sdfcom / vsim tổng quát quanh pha nạp SDF trước khi chạy
    for ln in log_txt.splitlines():
        s = ln.lstrip("# ").strip()
        if s.startswith("** Error:") and s not in sdf_err_lines:
            sdf_err_lines.append(s)

    warn_outer_re = re.compile(r"\*\* Warning:\s*\(([^)]+)\)\s*(.+)")

    by_category: dict[str, int] = collections.Counter()
    by_code: dict[str, int] = collections.Counter()
    rejected_by_reason: dict[str, int] = collections.Counter()
    unique_loci: dict[str, dict] = {}
    accepted_warnings: list[dict] = []
    rejected_warnings: list[dict] = []
    unwhitelisted: list[dict] = []

    for ln in log_txt.splitlines():
        mw = warn_outer_re.search(ln)
        if not mw:
            continue
        code = mw.group(1).strip()
        rest = mw.group(2).strip()
        if "SDF" not in code.upper() and ".sdf" not in rest.lower():
            continue

        raw_sdf_file, line_tok, msg = extract_sdf_warning_locus(rest)
        obs_sdf_norm = normalize_sdf_ref_path(raw_sdf_file)
        has_line_number = False
        line_no = -1
        if line_tok is not None and re.match(r"^\d+$", line_tok):
            line_no = int(line_tok)
            has_line_number = line_no >= 1

        sdf_stmt = ""
        enc_ctype = ""
        enc_inst = ""
        # Chỉ truy xuất nội dung dòng SDF khi TỆP QUAN SÁT KHỚP đúng expected_sdf_file
        if (
            obs_sdf_norm == exp_sdf_norm
            and has_valid_sdf_lines
            and has_line_number
            and 1 <= line_no <= sdf_total_lines
        ):
            sdf_stmt = eff_sdf_lines[line_no - 1].strip()
            enc_ctype, enc_inst = cell_line_idx[line_no - 1]

        wl_ok, category, reason_code, reason_detail = classify_sdf_warning_detailed(
            code=code,
            sdf_line=line_no,
            msg=msg,
            sdf_stmt=sdf_stmt,
            observed_sdf_file=obs_sdf_norm,
            expected_sdf_file=exp_sdf_norm,
            has_valid_sdf_lines=has_valid_sdf_lines,
            sdf_total_lines=sdf_total_lines,
            has_line_number=has_line_number,
            enclosing_celltype=enc_ctype,
            enclosing_instance=enc_inst,
        )

        rejection_reason = None if wl_ok else reason_code
        by_code[code] += 1
        cat_key = f"{code}|{corner_name}|{category}"
        by_category[cat_key] += 1
        m_ic = re.match(r"^\(INTERCONNECT\s+(\S+)\s+(\S+)", sdf_stmt)
        struct_path = f"INTERCONNECT {m_ic.group(1)} -> {m_ic.group(2)}" if m_ic else (sdf_stmt or msg)
        locus_key = f"{code}|file:{obs_sdf_norm or 'MISSING'}|line:{line_no}|{struct_path}|{reason_code}"
        if locus_key not in unique_loci:
            unique_loci[locus_key] = {
                "code": code,
                "warning_code": code,
                "corner": corner_name,
                "path_category": category,
                "reason_code": reason_code,
                "rejection_reason": rejection_reason,
                "reason_detail": reason_detail,
                "sdf_file": obs_sdf_norm or None,
                "observed_sdf_file": obs_sdf_norm or None,
                "expected_sdf_file": exp_sdf_norm or None,
                "source_sdf_path": source_sdf_path,
                "sdf_sha256": sdf_sha256,
                "sdf_line": line_no,
                "enclosing_celltype": enc_ctype or None,
                "enclosing_instance": enc_inst or None,
                "structural_path": struct_path,
                "sdf_statement": sdf_stmt,
                "message": msg,
                "whitelisted": wl_ok,
                "count": 0,
            }
        unique_loci[locus_key]["count"] += 1

        warn_rec = {
            "code": code,
            "warning_code": code,
            "corner": corner_name,
            "sdf_file": obs_sdf_norm or None,
            "observed_sdf_file": obs_sdf_norm or None,
            "expected_sdf_file": exp_sdf_norm or None,
            "source_sdf_path": source_sdf_path,
            "sdf_sha256": sdf_sha256,
            "sdf_line": line_no,
            "enclosing_celltype": enc_ctype or None,
            "enclosing_instance": enc_inst or None,
            "structural_path": struct_path,
            "sdf_statement": sdf_stmt,
            "path_category": category,
            "reason_code": reason_code,
            "rejection_reason": rejection_reason,
            "reason_detail": reason_detail,
            "message": msg,
        }
        if wl_ok:
            accepted_warnings.append(warn_rec)
        else:
            rejected_by_reason[reason_code] += 1
            rejected_warnings.append(warn_rec)
            unwhitelisted.append({
                "code": code,
                "warning_code": code,
                "corner": corner_name,
                "observed_sdf_file": obs_sdf_norm or None,
                "expected_sdf_file": exp_sdf_norm or None,
                "source_sdf_path": source_sdf_path,
                "sdf_sha256": sdf_sha256,
                "sdf_line": line_no,
                "sdf_statement": sdf_stmt,
                "reason_code": reason_code,
                "rejection_reason": rejection_reason,
                "reason_detail": reason_detail,
                "message": msg,
            })

    errors: list[str] = []
    if not exp_sdf_norm:
        errors.append("MISSING_EXPECTED_SDF_BINDING: expected_sdf_file must be a non-empty SDF filename/alias")
    if not has_valid_sdf_lines:
        errors.append(
            "MISSING_SDF_LINES: Non-empty sdf_lines loaded from the actual SDF file are required to validate SDF sim.log"
        )
    if not backannotated:
        errors.append("Missing 'SDF Backannotation Successfully Completed' (vsim-3587) in sim.log")
    mismatched_loaded = [f for f in loaded_sdf_instances_clean(loaded_instances_files) if f != exp_sdf_norm]
    if mismatched_loaded:
        errors.append(
            f"SDF_LOADED_FILE_MISMATCH: sim.log 'Loading instances from' loaded {mismatched_loaded} != expected {exp_sdf_norm!r}"
        )
    mismatched_vsim_targets = [f for f in vsim_sdf_targets if f != exp_sdf_norm]
    if mismatched_vsim_targets:
        errors.append(
            f"SDF_VSIM_TARGET_MISMATCH: sim.log vsim -sdf flag targets {mismatched_vsim_targets} != expected {exp_sdf_norm!r}"
        )
    if sdf_err_lines:
        errors.append(f"SDF/vsim errors ({len(sdf_err_lines)}): {sdf_err_lines[0]}")
    if rejected_warnings:
        u0 = rejected_warnings[0]
        errors.append(
            f"Unwhitelisted SDF warning ({len(rejected_warnings)} total) [{u0['reason_code']}]: "
            f"({u0['code']}) observed_file={u0['observed_sdf_file']!r} expected_file={u0['expected_sdf_file']!r} "
            f"line={u0['sdf_line']} {u0['reason_detail']} | msg='{u0['message']}'"
        )

    return {
        "ok": len(errors) == 0,
        "corner": corner_name,
        "sdf_binding": {
            "expected_sdf_file": exp_sdf_norm or None,
            "source_sdf_path": source_sdf_path,
            "sdf_corner": corner_name,
            "sdf_sha256": sdf_sha256,
            "observed_loaded_instances_from": loaded_sdf_instances_clean(loaded_instances_files),
            "observed_vsim_sdf_targets": vsim_sdf_targets,
        },
        "sdf_lines_provided": has_valid_sdf_lines,
        "sdf_line_count": sdf_total_lines,
        "backannotation_completed": backannotated,
        "sdf_error_count": len(sdf_err_lines),
        "sdf_errors": sdf_err_lines[:10],
        "total_sdf_warnings": sum(by_code.values()),
        "accepted_count": len(accepted_warnings),
        "rejected_count": len(rejected_warnings),
        "accepted_warnings": accepted_warnings,
        "rejected_warnings": rejected_warnings,
        "rejected_by_reason_code": dict(rejected_by_reason),
        "warnings_by_code": dict(by_code),
        "warnings_by_code_corner_category": dict(by_category),
        "unique_warning_locations_count": len(unique_loci),
        "unique_warning_locations": list(unique_loci.values()),
        "unwhitelisted_warning_count": len(rejected_warnings),
        "unwhitelisted_warnings": unwhitelisted[:25],
        "validation_errors": errors,
    }


# Chuẩn hoá đường dẫn tương đối POSIX & Băm SHA-256 TOÀN BỘ đầu vào biên dịch
def _resolve_input_path(raw_path: str, dv_dir: str) -> str:
    if os.path.isabs(raw_path):
        return os.path.abspath(raw_path)
    repo_root = os.path.abspath(os.path.join(dv_dir, ".."))
    cand_cwd = os.path.abspath(raw_path)
    if os.path.exists(cand_cwd):
        return cand_cwd
    cand_repo = os.path.abspath(os.path.join(repo_root, raw_path))
    if os.path.exists(cand_repo):
        return cand_repo
    cand_dv = os.path.abspath(os.path.join(dv_dir, raw_path))
    if os.path.exists(cand_dv):
        return cand_dv
    norm_raw = raw_path.replace("\\", "/")
    if norm_raw.startswith(("dv/", "test/", "asic/", "rtl/", "src/", "docs/", "scripts/")):
        return cand_repo
    return cand_dv


def _to_manifest_posix_path(raw_path: str | None, dv_dir: str, *, default_base: str = "repo") -> str | None:
    if raw_path is None or not str(raw_path).strip():
        return None
    s = str(raw_path).strip()
    repo_root = os.path.abspath(os.path.join(dv_dir, ".."))
    if os.path.isabs(s):
        ap = os.path.abspath(s)
    elif default_base == "dv" and not s.replace("\\", "/").startswith(("dv/", "test/", "asic/", "rtl/", "src/")):
        cand_dv = os.path.abspath(os.path.join(dv_dir, s))
        ap = cand_dv if os.path.exists(cand_dv) else _resolve_input_path(s, dv_dir)
    else:
        ap = _resolve_input_path(s, dv_dir)

    for root_base, prefix in (
        (repo_root, ""),
        (os.path.abspath(tempfile.gettempdir()), "<TEMP_DIR>/"),
        (os.path.abspath(os.path.expanduser("~")), "<USER_HOME>/"),
    ):
        try:
            rel = os.path.relpath(ap, root_base).replace("\\", "/")
            if rel == ".":
                return prefix.rstrip("/") or "."
            if not rel.startswith(".."):
                return f"{prefix}{rel}"
        except ValueError:
            pass
    return ap.replace("\\", "/")


def _arg_rel_to_cwd(target_path: str, cwd_dir: str) -> str:
    ap = os.path.abspath(target_path)
    cp = os.path.abspath(cwd_dir)
    try:
        return os.path.relpath(ap, cp).replace("\\", "/")
    except ValueError:
        return ap.replace("\\", "/")


def _sanitize_sim_log_text(txt: str) -> str:
    if not txt:
        return txt
    repo_root_abs = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    tmp_root_abs = os.path.abspath(tempfile.gettempdir())
    home_root_abs = os.path.abspath(os.path.expanduser("~"))
    res = txt
    for prefix, repl in (
        (repo_root_abs.replace("\\", "/") + "/", ""),
        (repo_root_abs + "\\", ""),
        (repo_root_abs.replace("\\", "/"), "."),
        (repo_root_abs, "."),
        (tmp_root_abs.replace("\\", "/"), "<TEMP_DIR>"),
        (tmp_root_abs, "<TEMP_DIR>"),
        (home_root_abs.replace("\\", "/"), "<USER_HOME>"),
        (home_root_abs, "<USER_HOME>"),
    ):
        if prefix:
            res = re.sub(re.escape(prefix), lambda _m, r=repl: r, res, flags=re.IGNORECASE)
    return res


def collect_compiled_inputs_sha256(
    dv_dir: str,
    rtl_files: list[str],
    core_tests: list[str],
    dft_tests: list[str],
    files_f: str,
    wrapper_files: list[str] | None,
    gates_netlist: str | None,
    sdf_file: str | None,
    suite_files: list[str],
    questa_version: str,
) -> tuple[dict[str, dict[str, str]], str]:
    def rel_key(p: str) -> str:
        return _to_manifest_posix_path(p, dv_dir) or os.path.basename(p)

    grouped: dict[str, dict[str, str]] = {
        "rtl": {},
        "wrapper": {},
        "gates_and_sdf": {},
        "tb_files": {},
        "suite_files": {},
        "runner": {},
    }

    runner_self = os.path.abspath(__file__)
    if os.path.isfile(runner_self):
        grouped["runner"][rel_key(runner_self)] = sha256_file(runner_self)

    for rf in sorted(rtl_files):
        if os.path.isfile(rf):
            grouped["rtl"][rel_key(rf)] = sha256_file(rf)

    if dft_tests:
        tb_dft = os.path.join(dv_dir, "tb", "tb_dft_top.sv")
        if os.path.isfile(tb_dft):
            grouped["tb_files"][rel_key(tb_dft)] = sha256_file(tb_dft)
        if gates_netlist:
            nl_abs = _resolve_input_path(gates_netlist, dv_dir)
            if os.path.isfile(nl_abs):
                grouped["gates_and_sdf"][rel_key(nl_abs)] = sha256_file(nl_abs)
            for cell_p in (
                os.path.join(dv_dir, "..", "asic", "gls", "sky130_cells", "primitives.v"),
                os.path.join(dv_dir, "..", "asic", "gls", "sky130_cells", "sky130_fd_sc_hd.v"),
                os.path.join(dv_dir, "..", "asic", "gls", "default_wire.v"),
            ):
                if os.path.isfile(cell_p):
                    grouped["gates_and_sdf"][rel_key(cell_p)] = sha256_file(cell_p)
            if sdf_file:
                sdf_abs = _resolve_input_path(sdf_file, dv_dir)
                if os.path.isfile(sdf_abs):
                    grouped["gates_and_sdf"][rel_key(sdf_abs)] = sha256_file(sdf_abs)
        else:
            w_list = wrapper_files
            if w_list is None:
                w_list = [os.path.join(dv_dir, "..", "src", "tt_um_hust_apb_uart.v")]
            else:
                resolved_w = []
                for pat in w_list:
                    p = _resolve_input_path(pat, dv_dir)
                    matched = sorted(glob.glob(p))
                    resolved_w.extend(matched if matched else [p])
                w_list = resolved_w
            for wf in sorted(w_list):
                if os.path.isfile(wf):
                    grouped["wrapper"][rel_key(wf)] = sha256_file(wf)
            dft_svh = os.path.join(dv_dir, "..", "asic", "dft", "sv_scan_map.svh")
            if os.path.isfile(dft_svh):
                grouped["tb_files"][rel_key(dft_svh)] = sha256_file(dft_svh)

    if core_tests:
        ff_path = _resolve_input_path(files_f, dv_dir)
        if os.path.isfile(ff_path):
            grouped["tb_files"][rel_key(ff_path)] = sha256_file(ff_path)
            for ln in open(ff_path, encoding="utf-8"):
                tok = ln.strip()
                if not tok or tok.startswith("#") or tok.startswith("+") or tok.startswith("-"):
                    continue
                tp = tok if os.path.isabs(tok) else os.path.join(dv_dir, tok)
                if os.path.isfile(tp):
                    grouped["tb_files"][rel_key(tp)] = sha256_file(tp)
        # Băm toàn bộ các tệp .sv / .svh được `include trong dv/tb/ (không lấy dv/tb/stub/)
        tb_root = os.path.join(dv_dir, "tb")
        if os.path.isdir(tb_root):
            for root_d, dirs, fnames in os.walk(tb_root):
                dirs[:] = [d for d in sorted(dirs) if d != "stub"]
                for fn in sorted(fnames):
                    if fn.endswith((".sv", ".svh")):
                        fp = os.path.join(root_d, fn)
                        if fn == "tb_dft_top.sv" and not dft_tests:
                            continue
                        grouped["tb_files"][rel_key(fp)] = sha256_file(fp)

    for sf in sorted(set(suite_files)):
        if sf and os.path.isfile(sf):
            grouped["suite_files"][rel_key(sf)] = sha256_file(sf)

    comb = hashlib.sha256()
    comb.update(f"questa_version={questa_version}\n".encode("utf-8"))
    for cat in sorted(grouped.keys()):
        for k in sorted(grouped[cat].keys()):
            comb.update(f"{cat}:{k}={grouped[cat][k]}\n".encode("utf-8"))
    return grouped, comb.hexdigest()


def is_svp_decryption_error(log: str) -> bool:
    """Xác định lỗi giải mã gói IEEE-1735 (khác với lỗi cú pháp RTL/TB thông thường)."""
    svp_patterns = [
        r"hidden-enc[/\\]tests_pkg\.svp.*protected region",
        r"decryption envelope",
        r"vlog-13205.*<protected>",
        r"vlog-14205",
        r"key_keyname|decrypt|unrecognized key",
    ]
    return any(re.search(pat, log, re.I) for pat in svp_patterns)


def check_hidden_svp_support(qbin: str, dv_dir: str, rtl_files: list[str]) -> tuple[str, str]:
    qenv = {**os.environ, "LC_ALL": "C"}
    tmp_pub = tempfile.mkdtemp(prefix=f"_chk_pub_p{os.getpid()}_")
    tmp_hid = tempfile.mkdtemp(prefix=f"_chk_svp_p{os.getpid()}_")
    try:
        r_lib1 = subprocess.run([exe(qbin, "vlib"), tmp_pub], capture_output=True, text=True, env=qenv)
        if r_lib1.returncode != 0:
            return "COMPILE_ERROR", r_lib1.stdout + r_lib1.stderr
        r_pub = subprocess.run(
            [exe(qbin, "vlog"), "-sv", "-mfcu", "-work", tmp_pub, "-f", "files.f", *rtl_files],
            cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
        )
        pub_log = (r_pub.stdout or "") + (r_pub.stderr or "")
        if r_pub.returncode != 0 or re.search(r"^\*\* Error", pub_log, re.M):
            return "COMPILE_ERROR", pub_log

        svp_file = os.path.join(dv_dir, "hidden-enc", "tests_pkg.svp")
        if not os.path.isfile(svp_file):
            return "MISSING_RSA_KEY", f"Missing encrypted package: {svp_file}"
        r_lib2 = subprocess.run([exe(qbin, "vlib"), tmp_hid], capture_output=True, text=True, env=qenv)
        if r_lib2.returncode != 0:
            return "COMPILE_ERROR", r_lib2.stdout + r_lib2.stderr
        r_hid = subprocess.run(
            [exe(qbin, "vlog"), "-sv", "-mfcu", "-work", tmp_hid, "-f", "files_hidden.f", *rtl_files],
            cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
        )
        hid_log = (r_hid.stdout or "") + (r_hid.stderr or "")
        ok = (r_hid.returncode == 0) and not bool(re.search(r"^\*\* Error", hid_log, re.M))
        if ok:
            return "OK", hid_log
        if is_svp_decryption_error(hid_log):
            return "MISSING_RSA_KEY", hid_log
        return "COMPILE_ERROR", hid_log
    finally:
        shutil.rmtree(tmp_pub, ignore_errors=True)
        shutil.rmtree(tmp_hid, ignore_errors=True)


def print_part_a_score(results: dict[tuple[str, int], dict], seeds: list[int]) -> None:
    g_cfg = {1: (12, 6.0), 2: (10, 5.0), 3: (30, 9.0), 4: (36, 10.0), 5: (8, 4.0), 6: (8, 3.0), 7: (4, 3.0)}
    for sd in seeds:
        h_rows = {t: (info["status"] == "PASS") for (t, s), info in results.items() if s == sd and re.match(r"^H[1-7]\.\d\d$", t)}
        if not h_rows:
            continue
        print(f"\n=== BANG DIEM PHAN A (108 TEST AN H1.01..H7.04 - SEED {sd}) ===")
        print(f"{'Nhom':6s} {'PASS / Tong':>14s} {'Trong so':>10s} {'Diem dat':>12s}")
        total_a = 0.0
        for g in range(1, 8):
            n_g, w_g = g_cfg[g]
            p_g = sum(1 for t, ok in h_rows.items() if int(t[1]) == g and ok)
            sc = w_g * p_g / n_g
            total_a += sc
            print(f"G{g:<5d} {p_g:>5d} / {n_g:<6d} {w_g:>10.2f} {sc:>12.2f}")
        print("-" * 46)
        print(f"TONG DIEM PHAN A (Seed {sd}): {total_a:.2f} / 40.00")


def resolve_rtl(dv_dir: str, rtl_args: list[str] | None) -> list[str]:
    repo_root = os.path.abspath(os.path.join(dv_dir, ".."))
    if not rtl_args:
        files = sorted(glob.glob(os.path.join(repo_root, "rtl", "*.v")))
    else:
        files = []
        for pat in rtl_args:
            if os.path.isabs(pat):
                matched = sorted(glob.glob(pat))
                files.extend(matched if matched else [pat])
            else:
                # Ưu tiên khớp từ thư mục hiện tại / gốc dự án trước, sau đó mới thử tương đối từ dv_dir
                matched = sorted(glob.glob(os.path.abspath(pat)))
                if not matched:
                    matched = sorted(glob.glob(os.path.join(repo_root, pat)))
                if not matched:
                    p_dv = os.path.join(dv_dir, pat)
                    matched = sorted(glob.glob(p_dv))
                    files.extend(matched if matched else [os.path.abspath(pat)])
                else:
                    files.extend(matched)
    if not files:
        raise RuntimeError("Không tìm thấy tệp RTL nào.")
    for f in files:
        if not os.path.isfile(f):
            raise RuntimeError(f"Thiếu tệp RTL: {f}")
    return files


def compile_work(qbin: str, dv_dir: str, work_dir: str, files_f: str, rtl_files: list[str], cov: bool) -> tuple[int, str]:
    qenv = {**os.environ, "LC_ALL": "C"}
    if os.path.exists(work_dir):
        shutil.rmtree(work_dir)
    os.makedirs(os.path.dirname(work_dir), exist_ok=True)
    work_arg = _arg_rel_to_cwd(work_dir, dv_dir)
    ff_abs = _resolve_input_path(files_f, dv_dir)
    ff_arg = _arg_rel_to_cwd(ff_abs, dv_dir)
    rtl_args = [_arg_rel_to_cwd(p, dv_dir) for p in rtl_files]
    r_vlib = subprocess.run([exe(qbin, "vlib"), work_arg], cwd=dv_dir, capture_output=True, text=True, env=qenv)
    if r_vlib.returncode != 0:
        return r_vlib.returncode, (r_vlib.stdout or "") + (r_vlib.stderr or "")

    cmd = [
        exe(qbin, "vlog"), "-sv", "-mfcu", "-lint", "-quiet",
        "-work", work_arg,
    ]
    if cov:
        cmd.append("+cover=sbfec")
    cmd.extend(["-f", ff_arg])
    cmd.extend(rtl_args)
    r = subprocess.run(cmd, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
    log = (r.stdout or "") + (r.stderr or "")
    has_warn_err = bool(re.search(r"^\*\* (Warning|Error)", log, re.M))
    rc = r.returncode if r.returncode != 0 else (1 if has_warn_err else 0)
    if rc == 0:
        vopt_cmd = [
            exe(qbin, "vopt"), "-quiet", "-suppress", "2685,2718",
            "-work", work_arg, "tb_top", "-o", "tb_top_opt",
        ]
        if cov:
            vopt_cmd.extend(["+cover=sbfec", "-coveropt", "1"])
        ro = subprocess.run(vopt_cmd, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        olog = (ro.stdout or "") + (ro.stderr or "")
        log += olog
        if ro.returncode != 0 or bool(re.search(r"^\*\* (Warning|Error)", olog, re.M)):
            rc = ro.returncode if ro.returncode != 0 else 1
    return rc, log


def compile_dft_work(
    qbin: str,
    dv_dir: str,
    work_dir: str,
    rtl_files: list[str],
    cov: bool,
    wrapper_files: list[str] | None = None,
    gates_netlist: str | None = None,
    sdf_file: str | None = None,
) -> tuple[int, str]:
    """Biên dịch tb_dft_top (đỉnh kiểm thử tt_um_hust_apb_uart cho G5 DFT Scan Chain) ở chế độ RTL hoặc Gate-Level (+SDF)."""
    qenv = {**os.environ, "LC_ALL": "C"}
    if os.path.exists(work_dir):
        shutil.rmtree(work_dir)
    os.makedirs(os.path.dirname(work_dir), exist_ok=True)
    work_arg = _arg_rel_to_cwd(work_dir, dv_dir)
    r_vlib = subprocess.run([exe(qbin, "vlib"), work_arg], cwd=dv_dir, capture_output=True, text=True, env=qenv)
    if r_vlib.returncode != 0:
        return r_vlib.returncode, (r_vlib.stdout or "") + (r_vlib.stderr or "")

    tb_dft_sv = os.path.join(dv_dir, "tb", "tb_dft_top.sv")
    if not os.path.isfile(tb_dft_sv):
        return 1, f"Missing required G5 testbench file: {tb_dft_sv}"
    tb_dft_arg = _arg_rel_to_cwd(tb_dft_sv, dv_dir)

    if gates_netlist:
        nl_abs = _resolve_input_path(gates_netlist, dv_dir)
        if not os.path.isfile(nl_abs):
            return 1, f"MISSING_NETLIST: Không tìm thấy netlist mức cổng cho G5: {nl_abs}"
        prim_v = os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "sky130_cells", "primitives.v"))
        cells_v_cand = os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "sky130_cells", "sky130_fd_sc_hd.v"))
        cells_v = (
            cells_v_cand
            if os.path.isfile(cells_v_cand)
            else os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "sky130_fd_sc_hd.v"))
        )
        def_wire_v = os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "default_wire.v"))
        if not (os.path.isfile(prim_v) and os.path.isfile(cells_v) and os.path.isfile(def_wire_v)):
            return 1, f"Missing sky130 cell models: {prim_v}, {cells_v}, {def_wire_v}"
        if sdf_file:
            sdf_abs = _resolve_input_path(sdf_file, dv_dir)
            if not os.path.isfile(sdf_abs):
                return 1, f"MISSING_SDF: Không tìm thấy tệp SDF cho G5: {sdf_abs}"
        common_defs = ["+define+GL_TEST", "+define+USE_POWER_PINS", "+define+SIM"]
        if not sdf_file:
            common_defs.extend(["+define+FUNCTIONAL", "+define+UNIT_DELAY=#1"])
        prim_arg = _arg_rel_to_cwd(prim_v, dv_dir)
        cells_arg = _arg_rel_to_cwd(cells_v, dv_dir)
        def_wire_arg = _arg_rel_to_cwd(def_wire_v, dv_dir)
        nl_arg = _arg_rel_to_cwd(nl_abs, dv_dir)
        cmd_cells = [
            exe(qbin, "vlog"), "-quiet", "-suppress", "2892", "-work", work_arg,
            *common_defs, prim_arg, def_wire_arg, cells_arg, def_wire_arg, nl_arg,
        ]
        r1 = subprocess.run(cmd_cells, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        log = (r1.stdout or "") + (r1.stderr or "")
        if r1.returncode != 0 or bool(re.search(r"^\*\* Error", log, re.M)):
            return (r1.returncode or 1), log
        cmd_tb = [
            exe(qbin, "vlog"), "-sv", "-quiet", "-work", work_arg,
            *common_defs, tb_dft_arg,
        ]
        r2 = subprocess.run(cmd_tb, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        log2 = (r2.stdout or "") + (r2.stderr or "")
        log += log2
        rc = r2.returncode if r2.returncode != 0 else (1 if bool(re.search(r"^\*\* Error", log2, re.M)) else 0)
        if rc == 0:
            vopt_cmd = [exe(qbin, "vopt"), "-quiet", "-suppress", "2685,2718"]
            if sdf_file:
                vopt_cmd.append("+acc")
            vopt_cmd.extend(["-work", work_arg, "tb_dft_top", "-o", "tb_dft_top_opt"])
            ro = subprocess.run(vopt_cmd, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
            olog = (ro.stdout or "") + (ro.stderr or "")
            log += olog
            if ro.returncode != 0 or bool(re.search(r"^\*\* Error", olog, re.M)):
                rc = ro.returncode if ro.returncode != 0 else 1
        return rc, log

    if wrapper_files is None:
        wrapper_files = [
            os.path.join(dv_dir, "..", "src", "tt_um_hust_apb_uart.v"),
        ]
    else:
        resolved_w = []
        for pat in wrapper_files:
            p = _resolve_input_path(pat, dv_dir)
            matched = sorted(glob.glob(p))
            resolved_w.extend(matched if matched else [p])
        wrapper_files = resolved_w

    for wf in wrapper_files:
        if not os.path.isfile(wf):
            return 1, f"Missing wrapper/netlist file for G5 suite: {wf}"

    # src/tt_um_hust_apb_uart.v (hoặc bản sao tiêm lỗi F1..F3) là Netlist mức cổng chưa gắn nguồn (unpowered)
    is_gate_wrapper = any(
        "sky130_fd_sc_hd__" in open(wf, encoding="utf-8", errors="ignore").read()
        for wf in wrapper_files
    )
    if is_gate_wrapper:
        prim_v = os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "sky130_cells", "primitives.v"))
        cells_v = os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "sky130_cells", "sky130_fd_sc_hd.v"))
        def_wire_v = os.path.abspath(os.path.join(dv_dir, "..", "asic", "gls", "default_wire.v"))
        pre_defs = ["+define+FUNCTIONAL", "+define+UNIT_DELAY=#1", "+define+SIM"]
        wrap_args = [_arg_rel_to_cwd(p, dv_dir) for p in wrapper_files]
        cmd_cells = [
            exe(qbin, "vlog"), "-quiet", "-suppress", "2892", "-work", work_arg,
            *pre_defs,
            _arg_rel_to_cwd(prim_v, dv_dir),
            _arg_rel_to_cwd(def_wire_v, dv_dir),
            _arg_rel_to_cwd(cells_v, dv_dir),
            _arg_rel_to_cwd(def_wire_v, dv_dir),
            *wrap_args,
        ]
        r1 = subprocess.run(cmd_cells, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        log = (r1.stdout or "") + (r1.stderr or "")
        if r1.returncode != 0 or bool(re.search(r"^\*\* Error", log, re.M)):
            return (r1.returncode or 1), log
        cmd_tb = [exe(qbin, "vlog"), "-sv", "-quiet", "-work", work_arg, *pre_defs, tb_dft_arg]
        if cov:
            cmd_tb.append("+cover=sbfec")
        r2 = subprocess.run(cmd_tb, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        log2 = (r2.stdout or "") + (r2.stderr or "")
        log += log2
        rc = r2.returncode if r2.returncode != 0 else (1 if bool(re.search(r"^\*\* Error", log2, re.M)) else 0)
        if rc == 0:
            vopt_cmd = [exe(qbin, "vopt"), "-quiet", "-suppress", "2685,2718", "-work", work_arg, "tb_dft_top", "-o", "tb_dft_top_opt"]
            if cov:
                vopt_cmd.extend(["+cover=sbfec", "-coveropt", "1"])
            ro = subprocess.run(vopt_cmd, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
            olog = (ro.stdout or "") + (ro.stderr or "")
            log += olog
            if ro.returncode != 0 or bool(re.search(r"^\*\* Error", olog, re.M)):
                rc = ro.returncode if ro.returncode != 0 else 1
        return rc, log

    leaf_rtl = [p for p in rtl_files if os.path.basename(p) != "apb_uart.v"]
    wrap_args = [_arg_rel_to_cwd(p, dv_dir) for p in wrapper_files]
    leaf_args = [_arg_rel_to_cwd(p, dv_dir) for p in leaf_rtl]
    cmd = [
        exe(qbin, "vlog"), "-sv", "-mfcu", "-lint", "-quiet",
        "-work", work_arg,
    ]
    if cov:
        cmd.append("+cover=sbfec")
    cmd.extend([tb_dft_arg, *wrap_args, *leaf_args])
    r = subprocess.run(cmd, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
    log = (r.stdout or "") + (r.stderr or "")
    has_warn_err = bool(re.search(r"^\*\* (Warning|Error)", log, re.M))
    rc = r.returncode if r.returncode != 0 else (1 if has_warn_err else 0)
    if rc == 0:
        vopt_cmd = [
            exe(qbin, "vopt"), "-quiet", "-suppress", "2685,2718",
            "-work", work_arg, "tb_dft_top", "-o", "tb_dft_top_opt",
        ]
        if cov:
            vopt_cmd.extend(["+cover=sbfec", "-coveropt", "1"])
        ro = subprocess.run(vopt_cmd, cwd=dv_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        olog = (ro.stdout or "") + (ro.stderr or "")
        log += olog
        if ro.returncode != 0 or bool(re.search(r"^\*\* (Warning|Error)", olog, re.M)):
            rc = ro.returncode if ro.returncode != 0 else 1
    return rc, log


def _build_sim_log_evidence(
    run_dir: str,
    run_id: str,
    test: str,
    seed: int,
    gates_mode: bool,
    expect_sdf: bool,
    sdf_corner_name: str,
) -> dict:
    sim_log_p = os.path.join(run_dir, "sim.log")
    sim_status_p = os.path.join(run_dir, "sim.status")
    dft_metrics_p = os.path.join(run_dir, "dft_metrics.json")
    has_log = os.path.isfile(sim_log_p)
    has_status = os.path.isfile(sim_status_p)
    has_dft = test.startswith("G5.") and os.path.isfile(dft_metrics_p)
    return {
        "run_id": run_id,
        "mode": "gates" if gates_mode else "rtl",
        "sdf_corner": (sdf_corner_name if (expect_sdf and sdf_corner_name) else None),
        "test_id": test,
        "seed": int(seed),
        "sim_log_relpath": f"run_{test}_{int(seed)}/sim.log",
        "sim_log_sha256": sha256_file(sim_log_p) if has_log else None,
        "sim_log_bytes": os.path.getsize(sim_log_p) if has_log else None,
        "sim_status_sha256": sha256_file(sim_status_p) if has_status else None,
        "dft_metrics_sha256": sha256_file(dft_metrics_p) if has_dft else None,
    }


def run_one_sim_detailed(
    qbin: str,
    work_dir: str,
    run_dir: str,
    test: str,
    seed: int,
    cov: bool,
    timeout_sec: float | None = None,
    opt_top: str = "tb_top_opt",
    extra_vsim_args: list[str] | None = None,
    extra_do_prefix: str = "",
    gates_mode: bool = False,
    expect_sdf: bool = False,
    sdf_corner_name: str = "",
    sdf_lines: list[str] | None = None,
    expected_sdf_file: str = "dut.sdf",
    source_sdf_path: str | None = None,
    sdf_sha256: str | None = None,
    run_id: str = "",
) -> dict:
    """
    Thực thi 1 cặp (test, seed) và phân loại rõ:
      - PASS        : hoàn tất test, checks > 0, errors == 0, sim.status == 0, vsim rc == 0,
                      kèm dft_metrics.json mới hợp lệ (cho G5.*) và SDF sạch (khi expect_sdf=True)
      - FAIL        : lỗi chức năng/SVA hoặc lỗi DFT JSON / SDF backannotation
      - INFRA_ERROR : lỗi vmap, lỗi khởi động vsim/license, thiếu dòng tổng kết hoặc 0 checks + 0 errors
      - TIMEOUT     : quá thời gian timeout_sec
    """
    qenv = {**os.environ, "LC_ALL": "C"}
    os.makedirs(run_dir, exist_ok=True)

    # Dọn sạch mọi tệp dft_metrics*.json, sim.status, sim.log cũ trước khi chạy vsim
    for stale_pat in ("dft_metrics*.json", "sim.status", "sim.log"):
        for sp in glob.glob(os.path.join(run_dir, stale_pat)):
            try:
                os.remove(sp)
            except OSError:
                pass

    status_file = os.path.join(run_dir, "sim.status")
    with open(status_file, "w", encoding="utf-8") as f:
        f.write("2\n")

    work_map_arg = _arg_rel_to_cwd(work_dir, run_dir)
    r_vmap = subprocess.run(
        [exe(qbin, "vmap"), "work", work_map_arg],
        cwd=run_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
    )
    if r_vmap.returncode != 0:
        vmap_log = (r_vmap.stdout or "") + (r_vmap.stderr or "")
        with open(os.path.join(run_dir, "sim.log"), "w", encoding="utf-8") as f:
            f.write(f"[VMAP_ERROR rc={r_vmap.returncode}]\n{vmap_log}\n")
        return {
            "ok": False,
            "status": "INFRA_ERROR",
            "checks": "",
            "errors": "",
            "vrc": r_vmap.returncode,
            "dt": 0.0,
            "first_err": f"vmap failed (rc={r_vmap.returncode})",
            "dft_metrics": None,
            "dft_json_valid": not test.startswith("G5."),
            "sdf_audit": None,
            "log_evidence": _build_sim_log_evidence(
                run_dir, run_id, test, seed, gates_mode, expect_sdf, sdf_corner_name
            ),
        }

    do_cov = "coverage save cov.ucdb; " if cov else ""
    do_cmd = (
        f"onfinish stop; {extra_do_prefix}run -all; {do_cov}"
        "set fp [open sim.status r]; set rc [string trim [read $fp]]; close $fp; quit -code $rc"
    )
    # Khi expect_sdf=True, không dùng -quiet để vsim ghi rõ 'Loading instances from dut.sdf' vào sim.log
    vsim_quiet_flags = [] if expect_sdf else ["-quiet"]
    cmd = [
        exe(qbin, "vsim"), "-c", *vsim_quiet_flags, "-suppress", "2685,2718",
        "-lib", "work", opt_top, f"+TEST={test}", f"+SEED={seed}",
    ]
    if extra_vsim_args:
        cmd.extend(extra_vsim_args)
    if cov:
        cmd.append("-coverage")
    cmd.extend(["-do", do_cmd])

    t0 = time.time()
    try:
        r = subprocess.run(
            cmd, cwd=run_dir, capture_output=True, text=True,
            encoding="utf-8", errors="replace", env=qenv, timeout=timeout_sec,
        )
        dt = time.time() - t0
    except subprocess.TimeoutExpired as te:
        dt = time.time() - t0
        part_out = ((te.stdout or "") if isinstance(te.stdout, str) else "") + ((te.stderr or "") if isinstance(te.stderr, str) else "")
        part_out = _sanitize_sim_log_text(part_out)
        with open(os.path.join(run_dir, "sim.log"), "w", encoding="utf-8") as f:
            f.write(f"[TIMEOUT after {dt:.2f}s (limit={timeout_sec}s)]\n{part_out}\n")
        return {
            "ok": False,
            "status": "TIMEOUT",
            "checks": "",
            "errors": "",
            "vrc": 124,
            "dt": dt,
            "first_err": f"Simulation timed out after {dt:.2f}s (limit={timeout_sec}s)",
            "dft_metrics": None,
            "dft_json_valid": not test.startswith("G5."),
            "sdf_audit": None,
            "log_evidence": _build_sim_log_evidence(
                run_dir, run_id, test, seed, gates_mode, expect_sdf, sdf_corner_name
            ),
        }

    log = _sanitize_sim_log_text((r.stdout or "") + (r.stderr or ""))
    with open(os.path.join(run_dir, "sim.log"), "w", encoding="utf-8") as f:
        f.write(log)

    sim_status = "2"
    if os.path.isfile(status_file):
        sim_status = open(status_file, encoding="utf-8").read().strip()

    m = re.search(rf"(PASS|FAIL)\s+{re.escape(test)}\s+checks=(\d+)\s+errors=(\d+)", log)
    checks = m.group(2) if m else ""
    errors = m.group(3) if m else ""
    has_fatal = bool(re.search(r"^(?:# )?(?:\*\* (?:Error|Fatal)|FAIL )", log, re.M))

    em = re.search(r"ERR\s+(.+)", log)
    first_err = em.group(1).strip() if em else ""

    if m is None:
        status = "INFRA_ERROR"
        if not first_err:
            err_l = re.search(r"(?:\*\* (?:Error|Fatal)[^\n]*)", log)
            first_err = err_l.group(0).strip() if err_l else f"Missing test summary line (vsim rc={r.returncode}, checks=0)"
    else:
        chk_i = int(checks)
        err_i = int(errors)
        if m.group(1) == "PASS" and err_i == 0 and chk_i > 0 and r.returncode == 0 and sim_status == "0" and not has_fatal:
            status = "PASS"
        elif m.group(1) == "FAIL" and err_i > 0:
            status = "FAIL"
            if not first_err:
                first_err = f"FAIL {test} checks={chk_i} errors={err_i}"
        else:
            status = "INFRA_ERROR"
            if not first_err:
                first_err = f"Abnormal exit/zero-error mismatch: tag={m.group(1)} checks={chk_i} errors={err_i} rc={r.returncode} sim.status={sim_status}"

    # Nếu chạy kèm SDF, kiểm tra bắt buộc hoàn tất backannotation, khớp tệp SDF nạp thực tế, 0 lỗi SDF và mọi cảnh báo nằm trong whitelist
    sdf_audit = None
    if expect_sdf:
        sdf_audit = parse_and_validate_sdf_sim_log(
            log,
            sdf_corner_name or "sdf",
            sdf_lines=sdf_lines,
            expected_sdf_file=expected_sdf_file,
            source_sdf_path=source_sdf_path,
            sdf_sha256=sdf_sha256,
        )
        loaded_from_log = (sdf_audit.get("sdf_binding") or {}).get("observed_loaded_instances_from") or []
        exp_norm = normalize_sdf_ref_path(expected_sdf_file)
        if exp_norm not in loaded_from_log:
            load_err = (
                f"MISSING_SDF_LOAD_CONFIRMATION: sim.log missing 'Loading instances from {exp_norm}' "
                f"(observed={loaded_from_log})"
            )
            sdf_audit["validation_errors"].append(load_err)
            sdf_audit["ok"] = False
        if not sdf_audit["ok"]:
            status = "FAIL"
            first_err = f"[SDF_ERROR] {sdf_audit['validation_errors'][0]}"

    # Kiểm tra dft_metrics.json cho mọi bài G5.* (các bài UART thường không dùng DFT JSON)
    dft_metrics = None
    dft_json_valid = True
    if test.startswith("G5."):
        dft_json_path = os.path.join(run_dir, "dft_metrics.json")
        expected_mode = "gates" if gates_mode else "rtl"
        # Khi status đã bị đánh FAIL bởi lỗi SDF/INFRA nhưng TB lúc chạy in PASS, truyền log_status theo m.group(1) nếu m tồn tại
        tb_log_status = m.group(1) if (m and m.group(1) in ("PASS", "FAIL")) else status
        dft_json_valid, dft_metrics, dft_err = validate_dft_metrics_file(
            dft_json_path=dft_json_path,
            test_id=test,
            expected_seed=seed,
            expected_mode=expected_mode,
            log_status=tb_log_status if status != "PASS" else "PASS",
            log_checks=checks,
            log_errors=errors,
            min_mtime=t0,
        )
        if not dft_json_valid:
            status = "FAIL"
            dft_metrics = None
            first_err = f"[DFT_JSON_ERROR] {dft_err}"

    log_evidence = _build_sim_log_evidence(
        run_dir, run_id, test, seed, gates_mode, expect_sdf, sdf_corner_name
    )

    return {
        "ok": status == "PASS",
        "status": status,
        "checks": checks,
        "errors": errors,
        "vrc": r.returncode,
        "dt": dt,
        "first_err": first_err,
        "dft_metrics": dft_metrics,
        "dft_json_valid": dft_json_valid,
        "sdf_audit": sdf_audit,
        "log_evidence": log_evidence,
    }


def run_one_sim(
    qbin: str, work_dir: str, run_dir: str, test: str, seed: int, cov: bool, timeout_sec: float | None = None
) -> tuple[bool, str, str, int, float]:
    """Hàm tương thích ngược trả tuple 5 phần tử."""
    d = run_one_sim_detailed(qbin, work_dir, run_dir, test, seed, cov, timeout_sec=timeout_sec)
    return d["ok"], d["checks"], d["errors"], d["vrc"], d["dt"]


def extract_uncovered_rtl_bins(cov_txt: str) -> list[dict]:
    """Trích xuất chính xác từng bin chưa phủ (Count == 0 / ZERO) của các tệp ../rtl/*.v từ cov.txt."""
    uncovered = []
    cur_inst = ""
    cur_du = ""
    cur_section = ""
    cur_file = ""

    for line in cov_txt.splitlines():
        m_inst = re.match(r"^=== Instance:\s+(\S+)", line)
        if m_inst:
            cur_inst = m_inst.group(1)
            continue
        m_du = re.match(r"^=== Design Unit:\s+\S+\.(\S+)", line)
        if m_du:
            cur_du = m_du.group(1)
            cur_section = ""
            cur_file = ""
            continue
        if cur_du not in EXPECTED_RTL_DUS:
            continue
        if "Branch Details" in line:
            cur_section = "Branch"
            continue
        if "Statement Details" in line:
            cur_section = "Statement"
            continue
        if "FSM Details" in line:
            cur_section = "FSM"
            continue
        if "Condition Details" in line or "Expression Details" in line or "Toggle Details" in line:
            cur_section = "Other"
            continue
        m_file = re.match(r"^\s*File\s+(.+?)\s*$", line)
        if m_file:
            cur_file = m_file.group(1)
            continue
        if cur_section in ("Branch", "Statement") and "***0***" in line:
            uncovered.append({
                "instance": cur_inst,
                "du": cur_du,
                "type": cur_section,
                "file": cur_file,
                "detail": line.strip(),
            })
        elif cur_section in ("Branch", "Statement"):
            m_zero = re.match(r"^\s*(\d+)\s+(\d+)\s+\*\*\*0\*\*\*", line)
            if m_zero and not any(u["detail"] == line.strip() and u["instance"] == cur_inst for u in uncovered):
                uncovered.append({
                    "instance": cur_inst,
                    "du": cur_du,
                    "type": cur_section,
                    "file": cur_file,
                    "detail": f"line={m_zero.group(1)} item={m_zero.group(2)} count=0",
                })
    return uncovered


def run_coverage_report(
    qbin: str,
    dv_dir: str,
    ucdbs: list[str],
    out_dir: str,
    expect_wrapper_dus: bool = False,
) -> dict:
    qenv = {**os.environ, "LC_ALL": "C"}
    merged = os.path.join(out_dir, "merged.ucdb")
    r_merge = subprocess.run(
        [exe(qbin, "vcover"), "merge", merged] + ucdbs,
        capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
    )
    if r_merge.returncode != 0 or not os.path.isfile(merged):
        raise RuntimeError(f"COV_EXPORT_ERROR: vcover merge failed (rc={r_merge.returncode}): {r_merge.stdout} {r_merge.stderr}")

    repo_root_abs = os.path.abspath(os.path.join(dv_dir, ".."))
    out_dir_abs = os.path.abspath(out_dir)
    tmp_root_abs = os.path.abspath(tempfile.gettempdir())

    def _sanitize_vcover_paths(txt: str) -> str:
        res = txt
        for prefix, repl in (
            (repo_root_abs.replace("\\", "/") + "/", ""),
            (repo_root_abs + "\\", ""),
            (repo_root_abs.replace("\\", "/"), "."),
            (repo_root_abs, "."),
            (out_dir_abs.replace("\\", "/") + "/", ""),
            (out_dir_abs + "\\", ""),
            (tmp_root_abs.replace("\\", "/"), "<TEMP_DIR>"),
            (tmp_root_abs, "<TEMP_DIR>"),
        ):
            res = re.sub(re.escape(prefix), lambda _m, r=repl: r, res, flags=re.IGNORECASE)
        return res

    det = subprocess.run(
        [exe(qbin, "vcover"), "report", "-details", "-codeAll", "merged.ucdb"],
        cwd=out_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
    )
    if det.returncode != 0 or not det.stdout.strip() or re.search(r"^\*\* Error", det.stdout + det.stderr, re.M):
        raise RuntimeError(f"COV_EXPORT_ERROR: vcover report -details failed (rc={det.returncode}): {det.stderr or det.stdout[:300]}")
    det_clean = _sanitize_vcover_paths(det.stdout)
    with open(os.path.join(out_dir, "cov.txt"), "w", encoding="utf-8") as f:
        f.write(det_clean)

    bydu = subprocess.run(
        [exe(qbin, "vcover"), "report", "-du=*", "-code", "bfs", "merged.ucdb"],
        cwd=out_dir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
    )
    if bydu.returncode != 0 or not bydu.stdout.strip() or re.search(r"^\*\* Error", bydu.stdout + bydu.stderr, re.M):
        raise RuntimeError(f"COV_EXPORT_ERROR: vcover report -du=* failed (rc={bydu.returncode}): {bydu.stderr or bydu.stdout[:300]}")
    bydu_clean = _sanitize_vcover_paths(bydu.stdout)
    with open(os.path.join(out_dir, "cov_summary.txt"), "w", encoding="utf-8") as f:
        f.write(bydu_clean)

    stats: dict[str, dict] = {}
    seen_all_dus: set[str] = set()
    cur_du = None
    in_fsm = False
    for line in bydu.stdout.splitlines():
        m = re.match(r"^=== Design Unit:\s+\S+\.(\S+)", line)
        if m:
            cur_du = m.group(1)
            seen_all_dus.add(cur_du)
            in_fsm = False
            continue
        if not cur_du or cur_du in TB_DUS:
            continue
        ms = re.match(r"^\s*(?:Stmts|Statements)\s+(\d+)\s+(\d+)\s+(\d+)\s+([0-9.]+)", line)
        if ms:
            stats.setdefault(cur_du, {})["stmt"] = (int(ms.group(1)), int(ms.group(2)), float(ms.group(4)))
        mb = re.match(r"^\s*Branches\s+(\d+)\s+(\d+)\s+(\d+)\s+([0-9.]+)", line)
        if mb:
            stats.setdefault(cur_du, {})["branch"] = (int(mb.group(1)), int(mb.group(2)), float(mb.group(4)))
        mf_new = re.match(r"^\s*FSM States\s+(\d+)\s+(\d+)\s+(\d+)\s+([0-9.]+)", line)
        if mf_new:
            stats.setdefault(cur_du, {})["fsm_state"] = (int(mf_new.group(1)), int(mf_new.group(2)), float(mf_new.group(4)))
        mt_new = re.match(r"^\s*FSM Transitions\s+(\d+)\s+(\d+)\s+(\d+)\s+([0-9.]+)", line)
        if mt_new:
            stats.setdefault(cur_du, {})["fsm_trans"] = (int(mt_new.group(1)), int(mt_new.group(2)), float(mt_new.group(4)))
        if re.match(r"^\s*FSMs\b", line):
            in_fsm = True
        elif in_fsm:
            mf = re.match(r"^\s*States\s+(\d+)\s+(\d+)\s+(\d+)\s+([0-9.]+)", line)
            if mf:
                stats.setdefault(cur_du, {})["fsm_state"] = (int(mf.group(1)), int(mf.group(2)), float(mf.group(4)))
            mt = re.match(r"^\s*Transitions\s+(\d+)\s+(\d+)\s+(\d+)\s+([0-9.]+)", line)
            if mt:
                stats.setdefault(cur_du, {})["fsm_trans"] = (int(mt.group(1)), int(mt.group(2)), float(mt.group(4)))

    # Kiểm tra mẫu số bắt buộc trên từng module RTL, wrapper (khi full-chip) và FSM của CẢ uart_tx & uart_rx
    cov_errors: list[str] = []
    missing_dus = sorted(EXPECTED_RTL_DUS - set(stats.keys()))
    if missing_dus:
        cov_errors.append(f"Missing expected core RTL design units: {missing_dus}")

    is_full_chip_cov = bool(WRAPPER_DUS <= set(stats.keys()))
    if is_full_chip_cov:
        missing_wrap = sorted(WRAPPER_DUS - set(stats.keys()))
        if missing_wrap:
            cov_errors.append(f"Missing expected wrapper design units in full-chip coverage: {missing_wrap}")
        for wmod in sorted(WRAPPER_DUS & set(stats.keys())):
            wd = stats[wmod]
            if "stmt" not in wd or wd["stmt"][0] <= 0:
                cov_errors.append(f"Wrapper DU '{wmod}' missing positive statement denominator")
            if "branch" not in wd or wd["branch"][0] <= 0:
                cov_errors.append(f"Wrapper DU '{wmod}' missing positive branch denominator")

    for mod in sorted(EXPECTED_RTL_DUS & set(stats.keys())):
        d = stats[mod]
        if "stmt" not in d or d["stmt"][0] <= 0:
            cov_errors.append(f"Core DU '{mod}' missing positive statement denominator")
        if mod in BRANCHING_RTL_DUS and ("branch" not in d or d["branch"][0] <= 0):
            cov_errors.append(f"Core DU '{mod}' missing positive branch denominator")

    for fsm_mod in sorted(FSM_REQUIRED_DUS):
        fd = stats.get(fsm_mod, {})
        if "fsm_state" not in fd or fd["fsm_state"][0] <= 0:
            cov_errors.append(f"Required FSM DU '{fsm_mod}' missing positive fsm_state_total denominator")
        if "fsm_trans" not in fd or fd["fsm_trans"][0] <= 0:
            cov_errors.append(f"Required FSM DU '{fsm_mod}' missing positive fsm_trans_total denominator")

    print("\n=== DO PHU MA NGUON RTL (vcover -du=* -code bfs, TU SO / MAU SO) ===")
    print(f"{'module':14s} {'statement':>20s} {'branch':>20s} {'fsm_state':>18s} {'fsm_trans':>18s}")
    tot_s_a = tot_s_h = tot_b_a = tot_b_h = tot_f_a = tot_f_h = tot_t_a = tot_t_h = 0
    core_stats = {mod: stats.get(mod, {}) for mod in sorted(EXPECTED_RTL_DUS)}
    wrapper_stats = {mod: stats[mod] for mod in sorted(stats) if mod not in EXPECTED_RTL_DUS}
    for mod in sorted(EXPECTED_RTL_DUS):
        d = core_stats[mod]
        s_str = f"{d['stmt'][1]}/{d['stmt'][0]} ({d['stmt'][2]:.2f}%)" if "stmt" in d else "-"
        b_str = f"{d['branch'][1]}/{d['branch'][0]} ({d['branch'][2]:.2f}%)" if "branch" in d else "-"
        f_str = f"{d['fsm_state'][1]}/{d['fsm_state'][0]} ({d['fsm_state'][2]:.2f}%)" if "fsm_state" in d else "-"
        t_str = f"{d['fsm_trans'][1]}/{d['fsm_trans'][0]} ({d['fsm_trans'][2]:.2f}%)" if "fsm_trans" in d else "-"
        print(f"{mod:14s} {s_str:>20s} {b_str:>20s} {f_str:>18s} {t_str:>18s}")
        if "stmt" in d:
            tot_s_a += d["stmt"][0]; tot_s_h += d["stmt"][1]
        if "branch" in d:
            tot_b_a += d["branch"][0]; tot_b_h += d["branch"][1]
        if "fsm_state" in d:
            tot_f_a += d["fsm_state"][0]; tot_f_h += d["fsm_state"][1]
        if "fsm_trans" in d:
            tot_t_a += d["fsm_trans"][0]; tot_t_h += d["fsm_trans"][1]

    s_pct = 100.0 * tot_s_h / tot_s_a if tot_s_a > 0 else 0.0
    b_pct = 100.0 * tot_b_h / tot_b_a if tot_b_a > 0 else 0.0
    f_pct = 100.0 * tot_f_h / tot_f_a if tot_f_a > 0 else 0.0
    t_pct = 100.0 * tot_t_h / tot_t_a if tot_t_a > 0 else 0.0

    coverage_complete = len(cov_errors) == 0
    if coverage_complete:
        # Không bao giờ rơi về trung bình chia 2 khi mất FSM 
        avg_d1 = round((s_pct + b_pct + f_pct) / 3.0, 2)
        d1_score = round(6.0 * min((s_pct + b_pct + f_pct) / 3.0, 95.0) / 95.0, 2)
    else:
        avg_d1 = None
        d1_score = None

    print("-" * 94)
    print(
        f"{'TONG RTL':14s} {f'{tot_s_h}/{tot_s_a} ({s_pct:.2f}%)':>20s} "
        f"{f'{tot_b_h}/{tot_b_a} ({b_pct:.2f}%)':>20s} "
        f"{f'{tot_f_h}/{tot_f_a} ({f_pct:.2f}%)':>18s} "
        f"{f'{tot_t_h}/{tot_t_a} ({t_pct:.2f}%)':>18s}"
    )
    if coverage_complete:
        print(f"   => Trung binh D1 (Stmt+Branch+FSM_State)/3 = {avg_d1:.2f}% (Diem D1 = {d1_score:.2f}/6.00)")
    else:
        for cerr in cov_errors:
            print(f"[COV_ERROR] {cerr}")

    uncovered_bins = extract_uncovered_rtl_bins(det_clean)
    print(f"   => So bin chua phu tren 6 module RTL (chua tinh mien tru): {len(uncovered_bins)} muc")
    for ub in uncovered_bins:
        print(f"      [UNCOVERED] {ub['du']} ({ub['file']}) [{ub['type']}]: {ub['detail']}")

    cov_summary_obj = {
        "coverage_mode": "core+G5_wrapper" if is_full_chip_cov else "core_only",
        "coverage_complete": coverage_complete,
        "cov_errors": cov_errors,
        "per_module": core_stats,
        "wrapper_modules": wrapper_stats,
        "totals": {
            "coverage_complete": coverage_complete,
            "stmt_hits": tot_s_h, "stmt_bins": tot_s_a, "stmt_pct": round(s_pct, 2),
            "branch_hits": tot_b_h, "branch_bins": tot_b_a, "branch_pct": round(b_pct, 2),
            "fsm_state_hits": tot_f_h, "fsm_state_bins": tot_f_a, "fsm_state_pct": round(f_pct, 2),
            "fsm_trans_hits": tot_t_h, "fsm_trans_bins": tot_t_a, "fsm_trans_pct": round(t_pct, 2),
            "avg_d1_pct": avg_d1,
            "d1_score_of_6": d1_score,
        },
        "uncovered_bins_raw": uncovered_bins,
        "exemption_note": (
            f"Lý do kỹ thuật tách riêng khỏi số hits: Mã nguồn RTL trong rtl/*.v không chứa logic DFT ({tot_s_a} statements & "
            f"{tot_b_a} branches); tổng cộng có {tot_s_a - tot_s_h} statement misses và {tot_b_a - tot_b_h} branch misses "
            f"(trong đó 4 statements [3 tại uart_tx, 1 tại uart_rx] và 2 branches [1 tại uart_tx, 1 tại uart_rx] thuộc "
            f"nhánh default phòng vệ Q5 đã chứng minh toán học UNSAT bằng SymbiYosys) -> Độ phủ trung bình D1 thô = {avg_d1:.2f}%."
        ),
    }
    atomic_write_json(os.path.join(out_dir, "cov_d1_summary.json"), cov_summary_obj)

    if not coverage_complete:
        raise RuntimeError("[COV_ERROR] Incomplete coverage denominators: " + "; ".join(cov_errors))
    return cov_summary_obj


def has_existing_published_pass(final_out_dir: str) -> bool:
    mf_path = os.path.join(final_out_dir, "run_manifest.json")
    if not os.path.isfile(mf_path):
        return False
    try:
        mf = json.loads(open(mf_path, encoding="utf-8").read())
        return isinstance(mf, dict) and mf.get("exit_code") == 0 and mf.get("partial_suite") is not True
    except Exception:
        return False


def publish_stage_dir(stage_dir: str, final_out_dir: str, run_id: str, allow_overwrite_existing_pass: bool) -> str:
    """
    Công bố nguyên tử thư mục staging sang final_out_dir.
    Nếu final_out_dir đã có bản nghiệm thu PASS hoàn chỉnh mà lượt mới thất bại (allow_overwrite_existing_pass=False),
    bảo toàn nguyên vẹn final_out_dir và đổi tên stage_dir thành <final_out_dir>_failed_<run_id>.
    """
    if os.path.abspath(stage_dir) == os.path.abspath(final_out_dir):
        return final_out_dir

    if not allow_overwrite_existing_pass and has_existing_published_pass(final_out_dir):
        failed_dst = f"{final_out_dir}_failed_{run_id}"
        os.replace(stage_dir, failed_dst)
        print(f"[R09_ISOLATION] Preserved existing PASS evidence at {final_out_dir}; saved failed run at {failed_dst}", file=sys.stderr)
        return failed_dst

    os.makedirs(os.path.dirname(os.path.abspath(final_out_dir)), exist_ok=True)
    backup_dir = f"{final_out_dir}.old_{run_id}"
    moved_old = False
    if os.path.exists(final_out_dir):
        os.replace(final_out_dir, backup_dir)
        moved_old = True
    try:
        os.replace(stage_dir, final_out_dir)
    except Exception:
        if moved_old and os.path.exists(backup_dir) and not os.path.exists(final_out_dir):
            os.replace(backup_dir, final_out_dir)
        raise
    finally:
        if moved_old and os.path.exists(backup_dir):
            shutil.rmtree(backup_dir, ignore_errors=True)
    return final_out_dir


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--suite", default="doi", help="Tên suite chuẩn (doi, doi_only, public, bonus, bonus_core, dft_g5, shadow_h, hidden, all)")
    ap.add_argument("--test", default=None, help="Chạy riêng 1 mã test (đánh dấu partial_suite=true)")
    ap.add_argument("--tests", nargs="+", default=None, help="Chạy danh sách mã test chỉ định (đánh dấu partial_suite=true)")
    ap.add_argument("--allow-custom-test", action="store_true", help="Cho phép mã test ngoài danh mục chuẩn khi dùng --test/--tests")
    ap.add_argument("--seeds", nargs="+", type=int, default=[1], help="Danh sách seed")
    ap.add_argument("--files-f", default="files.f")
    ap.add_argument("--rtl", nargs="+", default=None)
    ap.add_argument("--wrapper", nargs="+", default=None, help="Tệp wrapper tuỳ chỉnh cho kiểm thử G5")
    ap.add_argument("--gates", default=None, help="Đường dẫn netlist mức cổng sau PnR cho kiểm thử G5 (tt_um_hust_apb_uart)")
    ap.add_argument("--sdf", default=None, help="Đường dẫn tệp SDF sau PnR cho kiểm thử G5 mức cổng định thời")
    ap.add_argument("--cov", action="store_true")
    ap.add_argument("--with-dft-cov", action="store_true", help="Khi bật --cov, gộp thêm UCDB từ suite wrapper dft_g5 (G5.01..G5.04)")
    ap.add_argument("--tag", default="")
    ap.add_argument("--stop-on-fail", action="store_true")
    ap.add_argument("--out-dir", default=None)
    ap.add_argument("--jobs", type=int, default=4, help="Số luồng vsim chạy song song (mặc định 4)")
    ap.add_argument("--sim-timeout", type=float, default=None, help="Giới hạn giây tối đa cho mỗi lượt vsim")
    ap.add_argument("--clean-runs", action="store_true", help="Xoá thư mục nhị phân _work/merged.ucdb sau khi lưu đủ log & manifest")
    ap.add_argument("--keep-sim-logs", action="store_true", default=True, help="Giữ lại sim.log để truy vết")
    ap.add_argument("--allow-skip-hidden", action="store_true", help="Cho phép báo trạng thái SKIP rõ ràng khi thiếu khoá RSA giải mã hidden")
    ap.add_argument("--check-env", action="store_true", help="Kiểm tra QuestaSim, biên dịch RTL và khoá RSA 108 test ẩn")
    args = ap.parse_args()

    dv_dir = os.path.dirname(os.path.abspath(__file__))
    qbin = find_questa_bin()
    rtl_files = resolve_rtl(dv_dir, args.rtl)
    vsim_ver = subprocess.run([exe(qbin, "vsim"), "-version"], capture_output=True, text=True, errors="replace").stdout.strip()

    if args.check_env:
        print(f"[OK] Tim thay QuestaSim tai: {qbin}")
        print(f"[OK] Phien ban: {vsim_ver}")
        svp_state, svp_log = check_hidden_svp_support(qbin, dv_dir, rtl_files)
        if svp_state == "OK":
            print("[OK] Kiem tra bien dich RTL & giai ma 108 test an (hidden-enc/tests_pkg.svp): OK")
            sys.exit(0)
        elif svp_state == "MISSING_RSA_KEY":
            print("[MISSING_RSA_KEY] RTL bien dich tot, nhung phien ban Questa nay thieu khoa giai ma IEEE-1735 cho hidden-enc/tests_pkg.svp.")
            sys.exit(2)
        else:
            print("[COMPILE_ERROR] Loi bien dich RTL hoac testbench thong thuong (KHONG phai do thieu khoa RSA):")
            print(svp_log[:2000])
            sys.exit(1)

    ts = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    run_id = f"dv_{ts}_p{os.getpid()}_{uuid.uuid4().hex[:8]}"
    t_start_iso = datetime.now().isoformat()

    # Kiểm tra danh sách seed không rỗng, không trùng
    seed_errors: list[str] = []
    if not args.seeds:
        seed_errors.append("EMPTY_SEEDS: --seeds must specify at least 1 integer seed")
    else:
        sc = collections.Counter(args.seeds)
        dup_s = [s for s, cnt in sc.items() if cnt > 1]
        if dup_s:
            seed_errors.append(f"DUPLICATE_SEEDS: duplicate seeds {dup_s}")

    partial_suite = bool(args.test is not None or args.tests is not None)
    suite_files_used: list[str] = []
    suite_errors: list[str] = list(seed_errors)
    tests: list[str] = []

    if partial_suite:
        raw_req: list[str] = []
        if args.test is not None:
            raw_req.extend(t.strip() for t in re.split(r"[,\s]+", args.test.strip()) if t.strip())
        if args.tests:
            for item in args.tests:
                raw_req.extend(t.strip() for t in re.split(r"[,\s]+", item.strip()) if t.strip())
        tests = raw_req
        suite_name = "+".join(tests) if tests else "EMPTY_FILTER"
        if len(tests) == 0:
            suite_errors.append("EMPTY_TEST_FILTER: --test/--tests matched 0 test IDs")
        else:
            tc = collections.Counter(tests)
            dups = [t for t, cnt in tc.items() if cnt > 1]
            if dups:
                suite_errors.append(f"DUPLICATE_TEST_FILTER: duplicate test IDs {dups}")
            if not args.allow_custom_test:
                unknown = [t for t in tests if t not in ALL_KNOWN_TEST_IDS]
                if unknown:
                    suite_errors.append(f"UNKNOWN_TEST_IDS: {unknown} not in canonical test catalog")
    else:
        suite_name = args.suite
        sfile = os.path.join(dv_dir, "suites", f"{suite_name}.txt")
        canonical_ids = CANONICAL_SUITES.get(suite_name)
        if os.path.isfile(sfile):
            suite_files_used.append(sfile)
            tests = parse_suite_file_lines(sfile)
            suite_errors.extend(validate_suite_test_list(suite_name, tests, canonical_ids))
        elif suite_name == "bonus_core":
            tests = list(CANONICAL_BONUS_CORE_IDS)
            suite_errors.extend(validate_suite_test_list(suite_name, tests, canonical_ids))
        else:
            suite_errors.append(f"MISSING_SUITE: Required suite file not found: {sfile}")

    if args.cov and args.with_dft_cov and not partial_suite:
        dft_sfile = os.path.join(dv_dir, "suites", "dft_g5.txt")
        if not os.path.isfile(dft_sfile):
            suite_errors.append(f"MISSING_SUITE: Required {dft_sfile} for --with-dft-cov not found")
        else:
            suite_files_used.append(dft_sfile)
            dft_from_file = parse_suite_file_lines(dft_sfile)
            suite_errors.extend(validate_suite_test_list("dft_g5(--with-dft-cov)", dft_from_file, CANONICAL_DFT_G5_IDS))
            for gt in dft_from_file:
                if gt not in tests:
                    tests.append(gt)

    final_out_dir = (
        os.path.abspath(args.out_dir)
        if args.out_dir
        else os.path.join(dv_dir, f"run_regress_{run_id}_{re.sub(r'[^A-Za-z0-9_.-]+', '_', suite_name)}{args.tag}")
    )
    if args.out_dir:
        out_parent = os.path.dirname(final_out_dir)
        os.makedirs(out_parent, exist_ok=True)
        out_dir = os.path.join(out_parent, f".stage_{os.path.basename(final_out_dir)}_{run_id}")
    else:
        out_dir = final_out_dir
    os.makedirs(out_dir, exist_ok=True)

    runner_sha256 = sha256_file(os.path.abspath(__file__))

    # Nếu danh sách suite/test không khớp tập bài chuẩn ngay từ đầu -> ghi biên bản lỗi và thoát rc = 1 != 0
    if suite_errors:
        for serr in suite_errors:
            msg = f"[SUITE_ERROR] {serr}"
            print(msg)
            print(msg, file=sys.stderr)
        core_t = [t for t in tests if not t.startswith("G5.")]
        dft_t = [t for t in tests if t.startswith("G5.")]
        comp_sha, comb_sha = collect_compiled_inputs_sha256(
            dv_dir, rtl_files, core_t, dft_t, args.files_f,
            args.wrapper, args.gates, args.sdf, suite_files_used, vsim_ver,
        )
        with open(os.path.join(out_dir, "summary.csv"), "w", encoding="utf-8", newline="\n") as csvf:
            csvf.write("test,seed,checks,errors,result,seconds\n")
        err_manifest = {
            "run_id": run_id,
            "suite": suite_name,
            "partial_suite": partial_suite,
            "status": "SUITE_ERROR",
            "suite_errors": suite_errors,
            "seeds": args.seeds,
            "questa_bin": _to_manifest_posix_path(qbin, dv_dir),
            "questa_version": vsim_ver,
            "runner_script_sha256": runner_sha256,
            "rtl_sha256": {os.path.basename(p): sha256_file(p) for p in rtl_files},
            "compiled_inputs_sha256": comp_sha,
            "inputs_combined_sha256": comb_sha,
            "started_at": t_start_iso,
            "completed_at": datetime.now().isoformat(),
            "counts": {"PASS": 0, "FAIL": 0, "INFRA_ERROR": 0, "TIMEOUT": 0},
            "total_runs": 0,
            "dft_scan_summary": None,
            "coverage_d1": None,
            "auxiliary_outputs": {},
            "exit_code": 1,
        }
        atomic_write_json(os.path.join(out_dir, "run_manifest.json"), err_manifest)
        publish_stage_dir(out_dir, final_out_dir, run_id, allow_overwrite_existing_pass=False)
        sys.exit(1)

    core_tests = [t for t in tests if not t.startswith("G5.")]
    dft_tests = [t for t in tests if t.startswith("G5.")]

    is_hidden_run = (suite_name == "hidden") or any(t.startswith("H") for t in tests)
    if args.files_f == "files.f" and is_hidden_run:
        args.files_f = "files_hidden.f"

    compiled_inputs_sha, inputs_combined_sha = collect_compiled_inputs_sha256(
        dv_dir, rtl_files, core_tests, dft_tests, args.files_f,
        args.wrapper, args.gates, args.sdf, suite_files_used, vsim_ver,
    )

    work_dir = os.path.join(out_dir, "_work")
    work_dft_dir = os.path.join(out_dir, "_work_dft")

    if is_hidden_run:
        svp_state, svp_log = check_hidden_svp_support(qbin, dv_dir, rtl_files)
        if svp_state == "MISSING_RSA_KEY":
            with open(os.path.join(out_dir, "vlog.log"), "w", encoding="utf-8") as f:
                f.write(svp_log)
            manifest = {
                "run_id": run_id,
                "suite": suite_name,
                "partial_suite": partial_suite,
                "status": "SKIP" if args.allow_skip_hidden else "MISSING_RSA_KEY",
                "reason": "MISSING_RSA_KEY",
                "started_at": t_start_iso,
                "completed_at": datetime.now().isoformat(),
                "questa_version": vsim_ver,
                "runner_script_sha256": runner_sha256,
                "rtl_sha256": {os.path.basename(p): sha256_file(p) for p in rtl_files},
                "compiled_inputs_sha256": compiled_inputs_sha,
                "inputs_combined_sha256": inputs_combined_sha,
                "auxiliary_outputs": {},
                "exit_code": 0 if args.allow_skip_hidden else 2,
            }
            atomic_write_json(os.path.join(out_dir, "run_manifest.json"), manifest)
            publish_stage_dir(out_dir, final_out_dir, run_id, allow_overwrite_existing_pass=False)
            if args.allow_skip_hidden:
                print(f"[SKIP] Bo qua SUITE={suite_name} do thieu khoa giai ma IEEE-1735 (MISSING_RSA_KEY). Da ghi run_manifest.json.")
                sys.exit(0)
            print(f"[FAIL] MISSING_RSA_KEY: Khong the giai ma hidden-enc/tests_pkg.svp cho SUITE={suite_name} bat buoc!")
            print(svp_log[:1500])
            sys.exit(2)

    combined_vlog_log = ""
    if core_tests:
        if args.gates:
            print("[FAIL] --gates chỉ áp dụng cho kiểm thử wrapper G5 (tt_um_hust_apb_uart); hãy dùng --suite dft_g5 hoặc --test G5.xx!", file=sys.stderr)
            shutil.rmtree(out_dir, ignore_errors=True)
            sys.exit(1)
        print(f"[COMPILE CORE] Questa={qbin} | top=tb_top (apb_uart) | files={args.files_f} | cov={args.cov} | run_id={run_id}")
        rc, vlog_log = compile_work(qbin, dv_dir, work_dir, args.files_f, rtl_files, args.cov)
        combined_vlog_log += "=== CORE COMPILE ===\n" + vlog_log + "\n"
        if rc != 0:
            with open(os.path.join(out_dir, "vlog.log"), "w", encoding="utf-8") as f:
                f.write(combined_vlog_log)
            atomic_write_json(os.path.join(out_dir, "run_manifest.json"), {
                "run_id": run_id, "suite": suite_name, "partial_suite": partial_suite,
                "status": "COMPILE_ERROR", "runner_script_sha256": runner_sha256,
                "compiled_inputs_sha256": compiled_inputs_sha,
                "inputs_combined_sha256": inputs_combined_sha, "auxiliary_outputs": {}, "exit_code": 1,
            })
            publish_stage_dir(out_dir, final_out_dir, run_id, allow_overwrite_existing_pass=False)
            print("[FAIL] COMPILE_ERROR (CORE): Biên dịch vlog/vopt lõi thất bại! Xem vlog.log:")
            print(vlog_log[:2500])
            sys.exit(1)
        print("[COMPILE CORE] PASS (0 errors, 0 warnings)")

    sdf_static_audit = None
    sdf_src_abs = None
    sdf_lines_cached: list[str] | None = None
    sdf_corner_name = ""
    sdf_source_relpath: str | None = None
    sdf_source_sha256: str | None = None
    sdf_manifest_sha256_verified: bool | None = None
    expected_sdf_alias = "dut.sdf"
    if dft_tests:
        if args.sdf and not args.gates:
            print("[FAIL] --sdf requires --gates netlist!", file=sys.stderr)
            shutil.rmtree(out_dir, ignore_errors=True)
            sys.exit(1)
        if args.sdf and args.gates:
            sdf_src_abs = _resolve_input_path(args.sdf, dv_dir)
            nl_abs = _resolve_input_path(args.gates, dv_dir)
            if not os.path.isfile(nl_abs) or not os.path.isfile(sdf_src_abs):
                print(f"[SDF_ERROR] Missing netlist ({nl_abs}) or SDF ({sdf_src_abs})!", file=sys.stderr)
                shutil.rmtree(out_dir, ignore_errors=True)
                sys.exit(1)
            sdf_source_relpath = _to_manifest_posix_path(sdf_src_abs, dv_dir)
            sdf_source_sha256 = sha256_file(sdf_src_abs)
            sdf_corner_name = os.path.basename(os.path.dirname(sdf_src_abs)) or os.path.splitext(os.path.basename(sdf_src_abs))[0]

            # Đối chiếu SHA-256 tệp nguồn SDF với asic/pnr/netlist_manifest.json nếu thuộc cây bàn giao PnR
            repo_root_abs = os.path.abspath(os.path.join(dv_dir, ".."))
            pnr_mf_path = os.path.join(repo_root_abs, "asic", "pnr", "netlist_manifest.json")
            if os.path.isfile(pnr_mf_path):
                try:
                    pnr_mf = json.loads(open(pnr_mf_path, encoding="utf-8").read())
                    postroute_sdf_map = pnr_mf.get("postroute_sdf_sha256") or {}
                    if sdf_source_relpath in postroute_sdf_map:
                        exp_mf_sdf_sha = postroute_sdf_map[sdf_source_relpath]
                        if exp_mf_sdf_sha != sdf_source_sha256:
                            err_sha = (
                                f"[SDF_ERROR] Source SDF SHA-256 mismatch vs asic/pnr/netlist_manifest.json for {sdf_source_relpath}: "
                                f"disk={sdf_source_sha256} != manifest={exp_mf_sdf_sha}"
                            )
                            print(err_sha, file=sys.stderr)
                            shutil.rmtree(out_dir, ignore_errors=True)
                            sys.exit(1)
                        sdf_manifest_sha256_verified = True
                except Exception as exc:
                    print(f"[SDF_ERROR] Corrupt asic/pnr/netlist_manifest.json ({pnr_mf_path}): {exc}", file=sys.stderr)
                    shutil.rmtree(out_dir, ignore_errors=True)
                    sys.exit(1)

            sdf_static_audit = verify_sdf_ff_annotation(nl_abs, sdf_src_abs)
            if not sdf_static_audit["ok"]:
                for se in sdf_static_audit["errors"]:
                    print(f"[SDF_ERROR] {se}")
                    print(f"[SDF_ERROR] {se}", file=sys.stderr)
                atomic_write_json(os.path.join(out_dir, "run_manifest.json"), {
                    "run_id": run_id, "suite": suite_name, "partial_suite": partial_suite,
                    "status": "SDF_ANNOTATION_ERROR", "runner_script_sha256": runner_sha256,
                    "sdf_static_audit": sdf_static_audit,
                    "compiled_inputs_sha256": compiled_inputs_sha, "inputs_combined_sha256": inputs_combined_sha,
                    "auxiliary_outputs": {},
                    "exit_code": 1,
                })
                publish_stage_dir(out_dir, final_out_dir, run_id, allow_overwrite_existing_pass=False)
                sys.exit(1)
            sdf_lines_cached = open(sdf_src_abs, encoding="utf-8", errors="replace").read().splitlines()

        mode_desc = (
            f"GATES={args.gates}" + (f" + SDF={args.sdf}" if args.sdf else " (FUNCTIONAL)")
            if args.gates
            else ("CUSTOM_WRAPPER=" + ",".join(args.wrapper) if args.wrapper else "PRE_PNR_GATES (src/tt_um_hust_apb_uart.v)")
        )
        print(f"[COMPILE DFT]  Questa={qbin} | top=tb_dft_top (tt_um_hust_apb_uart) | mode={mode_desc} | cov={args.cov} | run_id={run_id}")
        rc_d, vlog_log_d = compile_dft_work(
            qbin, dv_dir, work_dft_dir, rtl_files, args.cov,
            wrapper_files=args.wrapper, gates_netlist=args.gates, sdf_file=args.sdf,
        )
        combined_vlog_log += "=== DFT WRAPPER COMPILE ===\n" + vlog_log_d + "\n"
        if rc_d != 0:
            with open(os.path.join(out_dir, "vlog.log"), "w", encoding="utf-8") as f:
                f.write(combined_vlog_log)
            atomic_write_json(os.path.join(out_dir, "run_manifest.json"), {
                "run_id": run_id, "suite": suite_name, "partial_suite": partial_suite,
                "status": "COMPILE_ERROR", "runner_script_sha256": runner_sha256,
                "compiled_inputs_sha256": compiled_inputs_sha,
                "inputs_combined_sha256": inputs_combined_sha, "auxiliary_outputs": {}, "exit_code": 1,
            })
            publish_stage_dir(out_dir, final_out_dir, run_id, allow_overwrite_existing_pass=False)
            print("[FAIL] COMPILE_ERROR (DFT WRAPPER): Biên dịch vlog/vopt wrapper G5 thất bại! Xem vlog.log:")
            print(vlog_log_d[:2500])
            sys.exit(1)
        print("[COMPILE DFT]  PASS")

    with open(os.path.join(out_dir, "vlog.log"), "w", encoding="utf-8") as f:
        f.write(combined_vlog_log)

    job_list = [(t, sd) for sd in args.seeds for t in tests]
    results: dict[tuple[str, int], dict] = {}
    executed_pairs: list[tuple[str, int]] = []
    t_all = time.time()

    dft_extra_vsim = None
    dft_do_prefix = ""
    sdf_vsim_flag: str | None = None
    sdf_vsim_target: str | None = None
    if sdf_src_abs and args.gates and sdf_static_audit:
        meta_insts = [m["instance"] for m in sdf_static_audit["cdc_tcheck_off_meta_ffs"]]
        sdf_vsim_flag = "-sdfmin" if "min_" in os.path.basename(sdf_src_abs) else "-sdfmax"
        sdf_vsim_target = f"/tb_dft_top/dut={expected_sdf_alias}"
        # KHÔNG dùng -sdfnoerror hoặc +nowarnSDFNEP để mọi lỗi/cảnh báo lệch netlist-SDF bị phơi bày thật
        dft_extra_vsim = ["-suppress", "3819,16066", sdf_vsim_flag, sdf_vsim_target]
        dft_do_prefix = "".join(f"quietly tcheck_set /tb_dft_top/dut/{inst} off; " for inst in meta_insts)

    staged_sdf_sha_checks: dict[str, bool] = {}

    def _dispatch_one(t: str, sd: int) -> dict:
        rdir = os.path.join(out_dir, f"run_{t}_{sd}")
        if t.startswith("G5."):
            if sdf_src_abs:
                os.makedirs(rdir, exist_ok=True)
                staged_sdf_p = os.path.join(rdir, expected_sdf_alias)
                shutil.copy2(sdf_src_abs, staged_sdf_p)
                staged_sha = sha256_file(staged_sdf_p)
                staged_ok = bool(sdf_source_sha256 and staged_sha == sdf_source_sha256)
                staged_sdf_sha_checks[f"{t}@seed{sd}"] = staged_ok
                if not staged_ok:
                    return {
                        "ok": False,
                        "status": "FAIL",
                        "checks": "",
                        "errors": "",
                        "vrc": 1,
                        "dt": 0.0,
                        "first_err": (
                            f"[SDF_ERROR] Staged {expected_sdf_alias} SHA-256 ({staged_sha}) "
                            f"!= source SDF SHA-256 ({sdf_source_sha256})"
                        ),
                        "dft_metrics": None,
                        "dft_json_valid": False,
                        "sdf_audit": None,
                        "log_evidence": None,
                    }
            try:
                return run_one_sim_detailed(
                    qbin, work_dft_dir, rdir, t, sd, args.cov and (not args.gates),
                    timeout_sec=args.sim_timeout, opt_top="tb_dft_top_opt",
                    extra_vsim_args=dft_extra_vsim, extra_do_prefix=dft_do_prefix,
                    gates_mode=bool(args.gates),
                    expect_sdf=bool(sdf_src_abs),
                    sdf_corner_name=sdf_corner_name,
                    sdf_lines=sdf_lines_cached,
                    expected_sdf_file=expected_sdf_alias,
                    source_sdf_path=sdf_source_relpath,
                    sdf_sha256=sdf_source_sha256,
                    run_id=run_id,
                )
            finally:
                if sdf_src_abs:
                    for p in glob.glob(os.path.join(rdir, "dut.sdf*")):
                        try:
                            os.remove(p)
                        except OSError:
                            pass
        return run_one_sim_detailed(
            qbin, work_dir, rdir, t, sd, args.cov,
            timeout_sec=args.sim_timeout, opt_top="tb_top_opt",
            run_id=run_id,
        )

    if args.jobs <= 1 or args.stop_on_fail:
        for t, sd in job_list:
            res = _dispatch_one(t, sd)
            results[(t, sd)] = res
            executed_pairs.append((t, sd))
            print(f"{t:8s} seed={sd:<5d} {res['status']:11s} checks={res['checks']:<8s} err={res['errors']:<5s} {res['dt']:5.1f}s")
            if not res["ok"] and args.stop_on_fail:
                break
    else:
        with ThreadPoolExecutor(max_workers=args.jobs) as ex:
            futs = {ex.submit(_dispatch_one, t, sd): (t, sd) for (t, sd) in job_list}
            for fut in as_completed(futs):
                t, sd = futs[fut]
                res = fut.result()
                results[(t, sd)] = res
                executed_pairs.append((t, sd))
                print(f"{t:8s} seed={sd:<5d} {res['status']:11s} checks={res['checks']:<8s} err={res['errors']:<5s} {res['dt']:5.1f}s")

    # Đối chiếu tập cặp (test_id, seed) thực thi với kế hoạch chuẩn
    post_suite_errors = validate_executed_pairs(suite_name, tests, args.seeds, executed_pairs)
    for perr in post_suite_errors:
        print(f"[SUITE_ERROR] {perr}")
        print(f"[SUITE_ERROR] {perr}", file=sys.stderr)

    csv_path = os.path.join(out_dir, "summary.csv")
    ucdbs = []
    missing_ucdbs = []
    counts = {"PASS": 0, "FAIL": 0, "INFRA_ERROR": 0, "TIMEOUT": 0}
    first_errors = {}

    with open(csv_path, "w", encoding="utf-8", newline="\n") as csvf:
        csvf.write("test,seed,checks,errors,result,seconds\n")
        for t, sd in job_list:
            if (t, sd) not in results:
                continue
            info = results[(t, sd)]
            st = info["status"]
            counts[st] = counts.get(st, 0) + 1
            if st != "PASS" and info["first_err"]:
                first_errors[f"{t}@seed{sd}"] = info["first_err"]
            csvf.write(f"{t},{sd},{info['checks']},{info['errors']},{st},{int(round(info['dt']))}\n")
            if args.cov:
                ucdb = os.path.join(out_dir, f"run_{t}_{sd}", "cov.ucdb")
                if os.path.isfile(ucdb) and os.path.getsize(ucdb) > 0:
                    ucdbs.append(ucdb)
                else:
                    missing_ucdbs.append(f"{t}@seed{sd}")

    elapsed_s = round(time.time() - t_all, 2)
    cov_error = None
    cov_summary_obj = None
    if args.cov:
        expected_ucdbs = len(job_list)
        if len(missing_ucdbs) > 0 or len(ucdbs) != expected_ucdbs or expected_ucdbs == 0:
            cov_error = (
                f"MISSING_UCDB: Thiếu {len(missing_ucdbs)}/{expected_ucdbs} tệp UCDB "
                f"(found={len(ucdbs)}, missing={missing_ucdbs})"
            )
            print(f"[FAIL] {cov_error}")
        else:
            try:
                cov_summary_obj = run_coverage_report(
                    qbin, dv_dir, ucdbs, out_dir,
                    expect_wrapper_dus=bool(args.with_dft_cov or dft_tests),
                )
            except Exception as ce:
                cov_error = str(ce)
                print(f"[FAIL] {cov_error}")
                cov_json_p = os.path.join(out_dir, "cov_d1_summary.json")
                if os.path.isfile(cov_json_p):
                    try:
                        cov_summary_obj = json.loads(open(cov_json_p, encoding="utf-8").read())
                    except Exception:
                        cov_summary_obj = None

    dft_json_failures = [
        f"{t}@seed{sd}"
        for (t, sd) in job_list
        if t.startswith("G5.") and ((t, sd) not in results or not results[(t, sd)].get("dft_json_valid", False))
    ]

    if post_suite_errors:
        final_rc = 1
    elif counts["INFRA_ERROR"] > 0 or counts["TIMEOUT"] > 0:
        final_rc = 2
    elif cov_error is not None:
        final_rc = 3
    elif counts["FAIL"] > 0 or len(dft_json_failures) > 0 or counts["PASS"] != len(job_list) or len(job_list) == 0:
        final_rc = 1
    else:
        final_rc = 0

    dft_records = []
    sdf_per_test_audits = {}
    per_test_log_evidence: dict[str, dict] = {}
    for t, sd in job_list:
        if (t, sd) in results:
            if results[(t, sd)].get("dft_json_valid") and results[(t, sd)].get("dft_metrics") is not None:
                dft_records.append(results[(t, sd)]["dft_metrics"])
            if results[(t, sd)].get("sdf_audit") is not None:
                sdf_per_test_audits[f"{t}@seed{sd}"] = results[(t, sd)]["sdf_audit"]
            if results[(t, sd)].get("log_evidence") is not None:
                per_test_log_evidence[f"{t}@{int(sd)}"] = results[(t, sd)]["log_evidence"]

    sdf_binding_manifest = None
    sdf_warning_audit = None
    if sdf_static_audit is not None:
        all_staged_ok = len(staged_sdf_sha_checks) > 0 and all(staged_sdf_sha_checks.values())
        sdf_binding_manifest = {
            "expected_sdf_file": expected_sdf_alias,
            "vsim_sdf_flag": sdf_vsim_flag,
            "vsim_sdf_target": sdf_vsim_target,
            "source_sdf_path": sdf_source_relpath,
            "sdf_corner": sdf_corner_name,
            "sdf_sha256": sdf_source_sha256,
            "staged_sdf_sha256_verified": all_staged_ok,
            "staged_per_test_sha256_verified": dict(staged_sdf_sha_checks),
            "manifest_sdf_sha256_verified": sdf_manifest_sha256_verified,
        }
        agg_acc_warns: list[dict] = []
        agg_rej_warns: list[dict] = []
        agg_rej_reasons: dict[str, int] = collections.Counter()
        for pair_key, sa in sdf_per_test_audits.items():
            for aw in sa.get("accepted_warnings", []):
                agg_acc_warns.append({"pair": pair_key, **aw})
            for rw in sa.get("rejected_warnings", []):
                agg_rej_warns.append({"pair": pair_key, **rw})
            for rk, rv in sa.get("rejected_by_reason_code", {}).items():
                agg_rej_reasons[rk] += int(rv)
        all_sdf_ok = (
            sdf_static_audit["ok"]
            and all_staged_ok
            and len(agg_rej_warns) == 0
            and all(a["ok"] for a in sdf_per_test_audits.values())
        )
        sdf_warning_audit = {
            "corner": sdf_corner_name,
            "sdf_binding": sdf_binding_manifest,
            "all_sdf_checks_ok": all_sdf_ok,
            "accepted_count": len(agg_acc_warns),
            "rejected_count": len(agg_rej_warns),
            "rejected_by_reason_code": dict(agg_rej_reasons),
            "accepted_warnings": agg_acc_warns,
            "rejected_warnings": agg_rej_warns,
            "static_ff_annotation": sdf_static_audit,
            "per_test_sim_logs": sdf_per_test_audits,
        }

    dft_scan_summary = None
    expected_dft_runs = sum(1 for (t, _) in job_list if t.startswith("G5."))
    if dft_records and len(dft_records) == expected_dft_runs and len(dft_json_failures) == 0:
        all_g5_passed = (
            all(r.get("status") == "PASS" and r.get("pass") is True and int(r.get("bit_errors", 0)) == 0 and int(r.get("errors", 0)) == 0 for r in dft_records)
            and (sdf_warning_audit is None or sdf_warning_audit["all_sdf_checks_ok"])
        )
        nl_resolved = _resolve_input_path(args.gates, dv_dir) if args.gates else None
        sdf_resolved = _resolve_input_path(args.sdf, dv_dir) if args.sdf else None
        dft_scan_summary = {
            "top_module": "tt_um_hust_apb_uart",
            "mode": f"GATES ({os.path.basename(args.gates)})" + (f" + SDF ({os.path.basename(args.sdf)})" if args.sdf else " [FUNCTIONAL]") if args.gates else "RTL",
            "sim_mode": "gates" if args.gates else "rtl",
            "status": "PASS" if all_g5_passed else "FAIL",
            "all_passed": all_g5_passed,
            "gates_netlist_sha256": sha256_file(nl_resolved) if (nl_resolved and os.path.isfile(nl_resolved)) else None,
            "sdf_sha256": sha256_file(sdf_resolved) if (sdf_resolved and os.path.isfile(sdf_resolved)) else None,
            "sdf_binding": sdf_binding_manifest,
            "chain_length": dft_records[0].get("chain_length", 181),
            "all_dft_metrics_valid": True,
            "total_checks": sum(int(r.get("checks", 0)) for r in dft_records),
            "total_errors": sum(int(r.get("errors", 0)) for r in dft_records),
            "total_bits_compared": sum(int(r.get("bits_compared", 0)) for r in dft_records),
            "total_bit_errors": sum(int(r.get("bit_errors", 0)) for r in dft_records),
            "first_mismatch_bit": next((r["first_mismatch_bit"] for r in dft_records if int(r.get("first_mismatch_bit", -1)) >= 0), -1),
            "per_test": dft_records,
            "sdf_backannotation_audit": sdf_warning_audit,
        }
        atomic_write_json(os.path.join(out_dir, "dft_scan_summary.json"), dft_scan_summary)

    auxiliary_outputs: dict[str, dict] = {}
    if os.path.isfile(csv_path):
        total_chk_csv = sum(int(results[p]["checks"]) for p in job_list if p in results and str(results[p]["checks"]).isdigit())
        total_err_csv = sum(int(results[p]["errors"]) for p in job_list if p in results and str(results[p]["errors"]).isdigit())
        auxiliary_outputs["summary.csv"] = {
            "sha256": sha256_file(csv_path),
            "size_bytes": os.path.getsize(csv_path),
            "total_rows": len(executed_pairs),
            "pass_rows": counts.get("PASS", 0),
            "fail_rows": counts.get("FAIL", 0),
            "total_checks": total_chk_csv,
            "total_errors": total_err_csv,
        }
    cov_json_file = os.path.join(out_dir, "cov_d1_summary.json")
    if os.path.isfile(cov_json_file) and cov_summary_obj is not None:
        ctot = cov_summary_obj.get("totals", {})
        cov_aux_entry = {
            "sha256": sha256_file(cov_json_file),
            "size_bytes": os.path.getsize(cov_json_file),
            "coverage_mode": cov_summary_obj.get("coverage_mode"),
            "coverage_complete": cov_summary_obj.get("coverage_complete"),
            "stmt_hits": ctot.get("stmt_hits"),
            "stmt_bins": ctot.get("stmt_bins"),
            "stmt_pct": ctot.get("stmt_pct"),
            "branch_hits": ctot.get("branch_hits"),
            "branch_bins": ctot.get("branch_bins"),
            "branch_pct": ctot.get("branch_pct"),
            "fsm_state_hits": ctot.get("fsm_state_hits"),
            "fsm_state_bins": ctot.get("fsm_state_bins"),
            "fsm_state_pct": ctot.get("fsm_state_pct"),
            "fsm_trans_hits": ctot.get("fsm_trans_hits"),
            "fsm_trans_bins": ctot.get("fsm_trans_bins"),
            "fsm_trans_pct": ctot.get("fsm_trans_pct"),
            "avg_d1_pct": ctot.get("avg_d1_pct"),
            "d1_score_of_6": ctot.get("d1_score_of_6"),
        }
        auxiliary_outputs["cov_d1_summary.json"] = cov_aux_entry
        if cov_summary_obj.get("coverage_mode") == "core_only":
            cov_core_alias = os.path.join(out_dir, "cov_d1_core_only_summary.json")
            shutil.copy2(cov_json_file, cov_core_alias)
            auxiliary_outputs["cov_d1_core_only_summary.json"] = {
                **cov_aux_entry,
                "sha256": sha256_file(cov_core_alias),
                "size_bytes": os.path.getsize(cov_core_alias),
            }
    dft_json_file = os.path.join(out_dir, "dft_scan_summary.json")
    if os.path.isfile(dft_json_file) and dft_scan_summary is not None:
        auxiliary_outputs["dft_scan_summary.json"] = {
            "sha256": sha256_file(dft_json_file),
            "size_bytes": os.path.getsize(dft_json_file),
            "sim_mode": dft_scan_summary.get("sim_mode"),
            "status": dft_scan_summary.get("status"),
            "all_passed": dft_scan_summary.get("all_passed"),
            "all_dft_metrics_valid": dft_scan_summary.get("all_dft_metrics_valid"),
            "chain_length": dft_scan_summary.get("chain_length"),
            "test_ids": [r.get("test") for r in dft_records],
            "total_checks": dft_scan_summary.get("total_checks"),
            "total_errors": dft_scan_summary.get("total_errors"),
            "total_bits_compared": dft_scan_summary.get("total_bits_compared"),
            "total_bit_errors": dft_scan_summary.get("total_bit_errors"),
            "first_mismatch_bit": dft_scan_summary.get("first_mismatch_bit"),
        }
    for extra_mut_name in ("mutation_summary.json", "mutation_results.json"):
        extra_mut_p = os.path.join(out_dir, extra_mut_name)
        if os.path.isfile(extra_mut_p):
            auxiliary_outputs[extra_mut_name] = {
                "sha256": sha256_file(extra_mut_p),
                "size_bytes": os.path.getsize(extra_mut_p),
            }

    manifest = {
        "run_id": run_id,
        "suite": suite_name,
        "partial_suite": partial_suite,
        "canonical_expected_tests": list(tests),
        "suite_errors": post_suite_errors,
        "seeds": args.seeds,
        "files_f": _to_manifest_posix_path(args.files_f, dv_dir, default_base="dv"),
        "gates_netlist": _to_manifest_posix_path(args.gates, dv_dir),
        "sdf_file": _to_manifest_posix_path(args.sdf, dv_dir),
        "questa_bin": _to_manifest_posix_path(qbin, dv_dir),
        "questa_version": vsim_ver,
        "runner_script_sha256": runner_sha256,
        "rtl_sha256": {os.path.basename(p): sha256_file(p) for p in rtl_files},
        "compiled_inputs_sha256": compiled_inputs_sha,
        "inputs_combined_sha256": inputs_combined_sha,
        "started_at": t_start_iso,
        "completed_at": datetime.now().isoformat(),
        "elapsed_seconds": elapsed_s,
        "counts": counts,
        "total_runs": len(executed_pairs),
        "first_errors": first_errors,
        "dft_json_failures": dft_json_failures,
        "dft_scan_summary": dft_scan_summary,
        "sdf_binding": sdf_binding_manifest,
        "sdf_static_audit": sdf_static_audit,
        "sdf_warning_audit": sdf_warning_audit,
        "per_test_log_evidence": per_test_log_evidence,
        "cov_enabled": args.cov,
        "ucdb_expected": len(job_list) if args.cov else 0,
        "ucdb_found": len(ucdbs) if args.cov else 0,
        "missing_ucdbs": missing_ucdbs,
        "cov_error": cov_error,
        "coverage_d1": cov_summary_obj["totals"] if cov_summary_obj else None,
        "auxiliary_outputs": auxiliary_outputs,
        "exit_code": final_rc,
    }
    atomic_write_json(os.path.join(out_dir, "run_manifest.json"), manifest)

    if args.clean_runs and final_rc == 0:
        shutil.rmtree(work_dir, ignore_errors=True)
        shutil.rmtree(work_dft_dir, ignore_errors=True)
        vlog_p = os.path.join(out_dir, "vlog.log")
        if os.path.isfile(vlog_p):
            os.remove(vlog_p)
        for t, sd in job_list:
            rdir = os.path.join(out_dir, f"run_{t}_{sd}")
            for bin_f in ("cov.ucdb", "modelsim.ini", "vsim.wlf", "transcript"):
                bp = os.path.join(rdir, bin_f)
                if os.path.isfile(bp):
                    os.remove(bp)
            for sdf_tmp in glob.glob(os.path.join(rdir, "dut.sdf*")):
                if os.path.isfile(sdf_tmp):
                    os.remove(sdf_tmp)
        merged_p = os.path.join(out_dir, "merged.ucdb")
        if os.path.isfile(merged_p):
            os.remove(merged_p)

    published_dir = publish_stage_dir(
        out_dir, final_out_dir, run_id, allow_overwrite_existing_pass=(final_rc == 0)
    )
    published_csv = os.path.join(published_dir, "summary.csv")
    print(
        f"\nregress SUITE={suite_name} PARTIAL={partial_suite} SEEDS={args.seeds}: "
        f"PASS={counts['PASS']} FAIL={counts['FAIL']} INFRA_ERROR={counts['INFRA_ERROR']} TIMEOUT={counts['TIMEOUT']} "
        f"rc={final_rc} tong {elapsed_s:.1f}s -> {published_csv}"
    )
    print_part_a_score(results, args.seeds)
    sys.exit(final_rc)


if __name__ == "__main__":
    main()
