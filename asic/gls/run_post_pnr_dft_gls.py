#!/usr/bin/env python3
"""Post-PnR gate-level and 3-corner SDF simulation runner for DFT scan tests (G5.01..G5.04)."""
from __future__ import annotations

import argparse
import collections
import csv
import datetime
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import uuid

ROOT = pathlib.Path(__file__).resolve().parents[2]
HEX64_RE = re.compile(r"^[0-9a-f]{64}$")
sys.path.insert(0, str(ROOT / "dv"))
from run_dv import (  # noqa: E402
    CANONICAL_DFT_G5_IDS,
    REQUIRED_DFT_METRICS_KEYS,
    is_strict_int,
    parse_and_validate_sdf_sim_log,
    verify_sdf_ff_annotation,
)


def sha256_file(p: pathlib.Path) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(65536), b""):
            h.update(b)
    return h.hexdigest()


def atomic_write_json(dst: pathlib.Path, obj: dict) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_p = tempfile.mkstemp(prefix=dst.stem + "_", suffix=".tmp", dir=str(dst.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
            json.dump(obj, f, indent=2, ensure_ascii=False)
            f.write("\n")
        os.replace(tmp_p, dst)
    finally:
        if os.path.exists(tmp_p):
            try:
                os.remove(tmp_p)
            except OSError:
                pass


def has_existing_published_pass_summary(summary_path: pathlib.Path) -> bool:
    if not summary_path.is_file():
        return False
    try:
        obj = json.loads(summary_path.read_text(encoding="utf-8"))
        return isinstance(obj, dict) and obj.get("all_passed") is True
    except Exception:
        return False


def replace_dir_atomic(src_dir: pathlib.Path, dst_dir: pathlib.Path, run_id: str) -> None:
    dst_dir.parent.mkdir(parents=True, exist_ok=True)
    tmp_copy = dst_dir.parent / f".pub_{dst_dir.name}_{run_id}"
    if tmp_copy.exists():
        shutil.rmtree(tmp_copy, ignore_errors=True)
    shutil.copytree(src_dir, tmp_copy)
    old_bak = dst_dir.parent / f".old_{dst_dir.name}_{run_id}"
    moved_old = False
    if dst_dir.exists():
        os.replace(dst_dir, old_bak)
        moved_old = True
    try:
        os.replace(tmp_copy, dst_dir)
    except Exception:
        if moved_old and old_bak.exists() and not dst_dir.exists():
            os.replace(old_bak, dst_dir)
        raise
    finally:
        if moved_old and old_bak.exists():
            shutil.rmtree(old_bak, ignore_errors=True)
        if tmp_copy.exists():
            shutil.rmtree(tmp_copy, ignore_errors=True)


def verify_provenance_for_gls_mode(
    root_dir: pathlib.Path,
    mode: str,
    gl_netlist: pathlib.Path,
    corner: str | None = None,
    sdf_p: pathlib.Path | None = None,
) -> tuple[bool, str]:
    prov_script = root_dir / "scripts" / "verify_netlist_provenance.py"
    if not prov_script.is_file():
        if not gl_netlist.is_file():
            return False, f"Missing gate-level netlist: {gl_netlist}"
        if sdf_p is not None and not sdf_p.is_file():
            return False, f"Missing SDF file for {corner}: {sdf_p}"
        return True, "OK (direct file check)"

    cmd = [sys.executable, "-B", str(prov_script), "--verify", "--mode", mode]
    if corner:
        cmd.extend(["--corner", corner])
    r = subprocess.run(cmd, cwd=str(root_dir), capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode == 2 and "unrecognized arguments" in (r.stderr or ""):
        # Tương thích an toàn nếu chạy trên cây %TEMP% cũ chưa có cờ --mode
        r = subprocess.run(
            [sys.executable, "-B", str(prov_script), "--verify"],
            cwd=str(root_dir), capture_output=True, text=True, encoding="utf-8", errors="replace",
        )
    if r.returncode != 0:
        detail = ((r.stderr or "") + "\n" + (r.stdout or "")).strip()
        return False, f"verify_netlist_provenance.py failed (rc={r.returncode}): {detail[:500]}"

    # Kiểm chứng bổ sung trực tiếp đối chiếu asic/pnr/netlist_manifest.json để không bao giờ bỏ lọt thiếu manifest/PNL/SDF
    manifest_p = root_dir / "asic" / "pnr" / "netlist_manifest.json"
    if not manifest_p.is_file():
        return False, f"Missing required provenance manifest: {manifest_p}"
    try:
        mf = json.loads(manifest_p.read_text(encoding="utf-8"))
    except Exception as exc:
        return False, f"Invalid JSON in {manifest_p}: {exc}"

    if not gl_netlist.is_file():
        return False, f"Missing gate-level netlist: {gl_netlist}"
    gl_sha = sha256_file(gl_netlist)
    if mf.get("pnl_sha256") != gl_sha:
        return False, f"Netlist SHA-256 ({gl_sha}) != manifest pnl_sha256 ({mf.get('pnl_sha256')})"

    pnl_rel = mf.get("pnl_path", "asic/pnr/runs/hust_g7/final/pnl/tt_um_hust_apb_uart.pnl.v")
    pnl_p = root_dir / pnl_rel
    if not pnl_p.is_file() or sha256_file(pnl_p) != gl_sha:
        return False, f"Missing or mismatched source PNL artifact: {pnl_p}"

    if sdf_p is not None:
        if not sdf_p.is_file():
            return False, f"Missing SDF file for {corner}: {sdf_p}"
        sdf_sha = sha256_file(sdf_p)
        sdf_map = mf.get("postroute_sdf_sha256") or {}
        sdf_corner_map = mf.get("sdf_sha256") if isinstance(mf.get("sdf_sha256"), dict) else {}
        rel_sdf = sdf_p.relative_to(root_dir).as_posix() if sdf_p.is_relative_to(root_dir) else sdf_p.name
        exp_sdf_sha = sdf_map.get(rel_sdf) or (sdf_corner_map.get(corner) if corner else None)
        if not exp_sdf_sha:
            return False, f"Manifest missing published SHA-256 entry for SDF {rel_sdf}"
        if sdf_sha != exp_sdf_sha:
            return False, f"SDF SHA-256 mismatch for {rel_sdf}: actual={sdf_sha} != manifest={exp_sdf_sha}"

    return True, "OK"


def validate_g5_subrun_dir(
    pass_dir: pathlib.Path,
    label: str,
    expected_mode: str,
    expected_seed: int = 1,
    expected_netlist_sha: str | None = None,
    expected_sdf_sha: str | None = None,
    sdf_path: pathlib.Path | None = None,
    gl_netlist_path: pathlib.Path | None = None,
    corner_name: str | None = None,
    require_csv_and_logs: bool = True,
) -> tuple[bool, list[str], dict]:
    errors: list[str] = []
    mf_path = pass_dir / "run_manifest.json"
    dft_path = pass_dir / "dft_scan_summary.json"
    csv_path = pass_dir / "summary.csv"

    if not mf_path.is_file():
        return False, [f"[{label}] Missing run_manifest.json in {pass_dir}"], {}
    try:
        mf = json.loads(mf_path.read_text(encoding="utf-8"))
    except Exception as exc:
        return False, [f"[{label}] Corrupt run_manifest.json: {exc}"], {}
    if not isinstance(mf, dict):
        return False, [f"[{label}] run_manifest.json root is not an object"], {}

    if mf.get("exit_code") != 0:
        errors.append(f"[{label}] Sub-manifest exit_code={mf.get('exit_code')} (expected 0)")
    if mf.get("partial_suite") is True:
        errors.append(f"[{label}] Partial suite run ('partial_suite': true) cannot be used for full G5 signoff")

    counts = mf.get("counts") if isinstance(mf.get("counts"), dict) else {}
    if counts.get("PASS") != 4 or counts.get("FAIL", 0) != 0 or counts.get("INFRA_ERROR", 0) != 0 or counts.get("TIMEOUT", 0) != 0:
        errors.append(f"[{label}] Invalid sub-manifest counts={counts} (expected PASS=4, FAIL=0, INFRA_ERROR=0, TIMEOUT=0)")
    if "total_runs" in mf and mf.get("total_runs") != 4:
        errors.append(f"[{label}] Invalid total_runs={mf.get('total_runs')} (expected 4)")

    eff_corner_display = corner_name or label
    expected_sdf_corner = corner_name
    sdf_corner_disp = expected_sdf_corner if expected_sdf_corner is not None else "none"
    mf_run_id = mf.get("run_id")
    rid_disp = mf_run_id.strip() if (isinstance(mf_run_id, str) and mf_run_id.strip()) else "UNKNOWN_RUN_ID"

    aux_map = mf.get("auxiliary_outputs") if isinstance(mf.get("auxiliary_outputs"), dict) else {}
    if require_csv_and_logs:
        for aux_name, aux_meta in sorted(aux_map.items()):
            if not isinstance(aux_meta, dict):
                continue
            exp_aux_sha = aux_meta.get("sha256")
            if isinstance(exp_aux_sha, str) and HEX64_RE.match(exp_aux_sha):
                aux_p = pass_dir / aux_name
                if not aux_p.is_file():
                    errors.append(
                        f"[{label}] [MISSING_AUXILIARY_EVIDENCE] run_id={rid_disp} sdf_corner={sdf_corner_disp} corner={eff_corner_display}: "
                        f"missing required auxiliary evidence file {aux_name} declared with SHA-256 in run_manifest.json: "
                        f"expected_sha256={exp_aux_sha} != observed_sha256=MISSING ({aux_p})"
                    )
                else:
                    obs_aux_sha = sha256_file(aux_p)
                    if obs_aux_sha != exp_aux_sha:
                        errors.append(
                            f"[{label}] [AUXILIARY_EVIDENCE_SHA256_MISMATCH] run_id={rid_disp} sdf_corner={sdf_corner_disp} corner={eff_corner_display}: "
                            f"{aux_name} SHA-256 mismatch vs run_manifest.json auxiliary_outputs: "
                            f"expected_sha256={exp_aux_sha} != observed_sha256={obs_aux_sha} ({aux_p})"
                        )

    dft_sum = None
    if dft_path.is_file():
        try:
            dft_sum = json.loads(dft_path.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"[{label}] Corrupt dft_scan_summary.json: {exc}")
    else:
        if require_csv_and_logs:
            errors.append(
                f"[{label}] [MISSING_DFT_SCAN_SUMMARY] run_id={rid_disp} sdf_corner={sdf_corner_disp} corner={eff_corner_display}: "
                f"missing required dft_scan_summary.json at {dft_path}"
            )
        dft_sum = mf.get("dft_scan_summary")
        if dft_sum is None:
            errors.append(f"[{label}] Missing dft_scan_summary.json and manifest dft_scan_summary is null")

    if not isinstance(dft_sum, dict):
        errors.append(f"[{label}] dft_scan_summary is missing or invalid")
        dft_sum = {}

    if expected_mode == "gates":
        if expected_netlist_sha and dft_sum.get("gates_netlist_sha256") != expected_netlist_sha:
            errors.append(
                f"[{label}] gates_netlist_sha256 mismatch: {dft_sum.get('gates_netlist_sha256')} != {expected_netlist_sha}"
            )
    if expected_sdf_sha is not None:
        if dft_sum.get("sdf_sha256") != expected_sdf_sha:
            errors.append(f"[{label}] sdf_sha256 mismatch: {dft_sum.get('sdf_sha256')} != {expected_sdf_sha}")
    elif expected_mode == "gates" and dft_sum.get("sdf_sha256") is not None:
        errors.append(f"[{label}] Expected functional mode sdf_sha256=None, got {dft_sum.get('sdf_sha256')}")

    per_test = dft_sum.get("per_test")
    if not isinstance(per_test, list):
        errors.append(f"[{label}] dft_scan_summary.per_test is missing or not a list")
        per_test = []

    if len(per_test) != 4:
        errors.append(f"[{label}] Expected len(per_test)==4, got {len(per_test)}")

    test_ids = [rec.get("test") for rec in per_test if isinstance(rec, dict)]
    id_counter = collections.Counter(test_ids)
    dups = [tid for tid, cnt in id_counter.items() if cnt > 1]
    missing_ids = [tid for tid in CANONICAL_DFT_G5_IDS if tid not in id_counter]
    extra_ids = [tid for tid in test_ids if tid not in CANONICAL_DFT_G5_IDS]
    if dups:
        errors.append(f"[{label}] Duplicate test IDs in per_test: { {k: id_counter[k] for k in dups} }")
    if missing_ids:
        errors.append(f"[{label}] Missing mandatory G5 test IDs: {missing_ids}")
    if extra_ids:
        errors.append(f"[{label}] Unexpected extra test IDs in per_test: {list(dict.fromkeys(extra_ids))}")

    checks_by_id: dict[str, int] = {}
    for idx, rec in enumerate(per_test):
        if not isinstance(rec, dict):
            errors.append(f"[{label}] per_test[{idx}] is not an object")
            continue
        tid = str(rec.get("test", f"#{idx}"))
        missing_k = [k for k in REQUIRED_DFT_METRICS_KEYS if k not in rec or rec[k] is None]
        if missing_k:
            errors.append(f"[{label}] {tid} missing required dft_metrics keys: {missing_k}")
            continue
        if rec.get("mode") != expected_mode:
            errors.append(f"[{label}] {tid} mode={rec.get('mode')!r} != expected {expected_mode!r}")
        if not is_strict_int(rec.get("seed")) or int(rec["seed"]) != int(expected_seed):
            errors.append(f"[{label}] {tid} seed={rec.get('seed')!r} != expected {expected_seed}")
        if rec.get("status") != "PASS" or rec.get("pass") is not True:
            errors.append(f"[{label}] {tid} did not pass cleanly (status={rec.get('status')!r}, pass={rec.get('pass')!r})")
        if not is_strict_int(rec.get("chain_length")) or int(rec["chain_length"]) != 181:
            errors.append(f"[{label}] {tid} chain_length={rec.get('chain_length')!r} != 181")
        if not is_strict_int(rec.get("checks")) or int(rec["checks"]) <= 0:
            errors.append(f"[{label}] {tid} checks={rec.get('checks')!r} must be > 0")
        else:
            checks_by_id[tid] = int(rec["checks"])
        if not is_strict_int(rec.get("errors")) or int(rec["errors"]) != 0:
            errors.append(f"[{label}] {tid} errors={rec.get('errors')!r} != 0")
        if not is_strict_int(rec.get("bit_errors")) or int(rec["bit_errors"]) != 0:
            errors.append(f"[{label}] {tid} bit_errors={rec.get('bit_errors')!r} != 0")
        if not is_strict_int(rec.get("first_mismatch_bit")) or int(rec["first_mismatch_bit"]) != -1:
            errors.append(f"[{label}] {tid} first_mismatch_bit={rec.get('first_mismatch_bit')!r} != -1")
        if not is_strict_int(rec.get("normal_mode_scan_out_errors")) or int(rec["normal_mode_scan_out_errors"]) != 0:
            errors.append(f"[{label}] {tid} normal_mode_scan_out_errors={rec.get('normal_mode_scan_out_errors')!r} != 0")
        if tid in ("G5.01", "G5.02", "G5.04") and int(rec.get("bits_compared", 0)) <= 0:
            errors.append(f"[{label}] {tid} bits_compared={rec.get('bits_compared')} must be > 0")
        if tid == "G5.02" and int(rec.get("stim_ab_toggled_bits", 0)) < 25:
            errors.append(f"[{label}] G5.02 stim_ab_toggled_bits={rec.get('stim_ab_toggled_bits')} < 25")
        if tid == "G5.03" and int(rec.get("normal_mode_scan_out_checks", 0)) <= 0:
            errors.append(f"[{label}] G5.03 normal_mode_scan_out_checks={rec.get('normal_mode_scan_out_checks')} must be > 0")

    if csv_path.is_file():
        rows = list(csv.DictReader(csv_path.open(encoding="utf-8")))
        if len(rows) != 4:
            errors.append(f"[{label}] summary.csv has {len(rows)} rows (expected 4)")
        csv_ids = [r.get("test", "") for r in rows]
        if collections.Counter(csv_ids) != collections.Counter(CANONICAL_DFT_G5_IDS):
            errors.append(f"[{label}] summary.csv test IDs {csv_ids} != canonical {list(CANONICAL_DFT_G5_IDS)}")
        for r in rows:
            rt = r.get("test", "")
            if r.get("result") != "PASS" or int(r.get("errors") or -1) != 0 or int(r.get("checks") or 0) <= 0:
                errors.append(f"[{label}] summary.csv row {rt} invalid: {r}")
            if int(r.get("seed") or -1) != int(expected_seed):
                errors.append(f"[{label}] summary.csv row {rt} seed={r.get('seed')} != {expected_seed}")
            if rt in checks_by_id and int(r.get("checks") or 0) != checks_by_id[rt]:
                errors.append(f"[{label}] summary.csv checks={r.get('checks')} != dft_metrics checks={checks_by_id[rt]} for {rt}")
    elif require_csv_and_logs:
        errors.append(f"[{label}] Missing required summary.csv in {pass_dir}")

    # Per-run per-(run_id, mode, sdf_corner, test_id, seed)
    # SHA-256 provenance & existence gate for sim.log, sim.status, and dft_metrics.json
    verified_log_evidence: dict[str, dict] = {}
    ev_map = mf.get("per_test_log_evidence")

    if require_csv_and_logs:
        for tid in CANONICAL_DFT_G5_IDS:
            pair_key = f"{tid}@{int(expected_seed)}"
            lp = pass_dir / f"run_{tid}_{expected_seed}" / "sim.log"
            sp = pass_dir / f"run_{tid}_{expected_seed}" / "sim.status"
            dmp = pass_dir / f"run_{tid}_{expected_seed}" / "dft_metrics.json"
            ctx_prefix = (
                f"run_id={rid_disp} sdf_corner={sdf_corner_disp} "
                f"corner={eff_corner_display} test_id={tid} seed={expected_seed}"
            )

            exp_log_sha: str | None = None
            obs_log_sha: str | None = None
            obs_log_bytes: int | None = None
            ev_rec: dict | None = None
            pair_ok = True

            if not isinstance(ev_map, dict) or not isinstance(ev_map.get(pair_key), dict):
                pair_ok = False
                errors.append(
                    f"[{label}] [MISSING_SIM_LOG_HASH_EVIDENCE] {ctx_prefix}: "
                    f"run_manifest.json missing per_test_log_evidence[{pair_key!r}] "
                    f"(legacy pre-fix bundle limitation: cryptographic per-(run_id, corner, test_id, seed) sim.log SHA-256 was not recorded, "
                    f"so offline log provenance cannot be certified)"
                )
            else:
                ev_rec = ev_map[pair_key]
                raw_sha = ev_rec.get("sim_log_sha256")
                has_valid_sha = isinstance(raw_sha, str) and bool(HEX64_RE.match(raw_sha))
                has_valid_rid = isinstance(mf_run_id, str) and bool(mf_run_id.strip()) and ev_rec.get("run_id") == mf_run_id
                has_valid_mode = ev_rec.get("mode") == expected_mode
                has_valid_corner = ev_rec.get("sdf_corner") == expected_sdf_corner
                has_valid_tid = ev_rec.get("test_id") == tid
                has_valid_seed = is_strict_int(ev_rec.get("seed")) and int(ev_rec["seed"]) == int(expected_seed)
                exp_rel = f"run_{tid}_{int(expected_seed)}/sim.log"
                has_valid_rel = ev_rec.get("sim_log_relpath") in (None, exp_rel)

                if not (
                    has_valid_sha
                    and has_valid_rid
                    and has_valid_mode
                    and has_valid_corner
                    and has_valid_tid
                    and has_valid_seed
                    and has_valid_rel
                ):
                    pair_ok = False
                    errors.append(
                        f"[{label}] [MISSING_SIM_LOG_HASH_EVIDENCE] {ctx_prefix}: "
                        f"invalid or unbound per_test_log_evidence[{pair_key!r}] "
                        f"(run_id={ev_rec.get('run_id')!r} vs manifest={mf_run_id!r}, "
                        f"mode={ev_rec.get('mode')!r} vs {expected_mode!r}, "
                        f"sdf_corner={ev_rec.get('sdf_corner')!r} vs {expected_sdf_corner!r}, "
                        f"test_id={ev_rec.get('test_id')!r}, seed={ev_rec.get('seed')!r}, "
                        f"sim_log_sha256={raw_sha!r}; legacy pre-fix bundle limitation when bound hash evidence is absent)"
                    )
                else:
                    exp_log_sha = raw_sha

            if not lp.is_file():
                pair_ok = False
                errors.append(
                    f"[{label}] [MISSING_SIM_LOG] {ctx_prefix}: "
                    f"missing required sim.log on disk at {lp} "
                    f"(expected_sha256={exp_log_sha or 'UNDECLARED'}, observed_sha256=MISSING)"
                )
            elif exp_log_sha is not None:
                obs_log_sha = sha256_file(lp)
                obs_log_bytes = lp.stat().st_size
                if obs_log_sha != exp_log_sha:
                    pair_ok = False
                    errors.append(
                        f"[{label}] [SIM_LOG_SHA256_MISMATCH] {ctx_prefix}: "
                        f"expected_sha256={exp_log_sha} != observed_sha256={obs_log_sha} ({lp})"
                    )

            if ev_rec is not None:
                exp_st_sha = ev_rec.get("sim_status_sha256")
                if isinstance(exp_st_sha, str) and HEX64_RE.match(exp_st_sha):
                    if not sp.is_file():
                        pair_ok = False
                        errors.append(
                            f"[{label}] [MISSING_SIM_STATUS] {ctx_prefix}: "
                            f"missing required evidence file sim.status declared with SHA-256 in run_manifest.json: "
                            f"expected_sha256={exp_st_sha} != observed_sha256=MISSING ({sp})"
                        )
                    else:
                        obs_st_sha = sha256_file(sp)
                        if obs_st_sha != exp_st_sha:
                            pair_ok = False
                            errors.append(
                                f"[{label}] [SIM_STATUS_SHA256_MISMATCH] {ctx_prefix}: "
                                f"expected_sha256={exp_st_sha} != observed_sha256={obs_st_sha} ({sp})"
                            )
                elif exp_st_sha is not None:
                    pair_ok = False
                    errors.append(
                        f"[{label}] [INVALID_SIM_STATUS_HASH_EVIDENCE] {ctx_prefix}: "
                        f"invalid non-null sim_status_sha256={exp_st_sha!r} in run_manifest.json ({sp})"
                    )

                exp_dm_sha = ev_rec.get("dft_metrics_sha256")
                if isinstance(exp_dm_sha, str) and HEX64_RE.match(exp_dm_sha):
                    if not dmp.is_file():
                        pair_ok = False
                        errors.append(
                            f"[{label}] [MISSING_DFT_METRICS] {ctx_prefix}: "
                            f"missing required evidence file dft_metrics.json declared with SHA-256 in run_manifest.json: "
                            f"expected_sha256={exp_dm_sha} != observed_sha256=MISSING ({dmp})"
                        )
                    else:
                        obs_dm_sha = sha256_file(dmp)
                        if obs_dm_sha != exp_dm_sha:
                            pair_ok = False
                            errors.append(
                                f"[{label}] [DFT_METRICS_SHA256_MISMATCH] {ctx_prefix}: "
                                f"expected_sha256={exp_dm_sha} != observed_sha256={obs_dm_sha} ({dmp})"
                            )
                elif exp_dm_sha is not None:
                    pair_ok = False
                    errors.append(
                        f"[{label}] [INVALID_DFT_METRICS_HASH_EVIDENCE] {ctx_prefix}: "
                        f"invalid non-null dft_metrics_sha256={exp_dm_sha!r} in run_manifest.json ({dmp})"
                    )
                elif tid.startswith("G5."):
                    pair_ok = False
                    errors.append(
                        f"[{label}] [MISSING_DFT_METRICS_HASH_EVIDENCE] {ctx_prefix}: "
                        f"G5 test requires valid 64-hex dft_metrics_sha256 in run_manifest.json (got None, path={dmp})"
                    )

            if pair_ok and exp_log_sha is not None and obs_log_sha is not None and ev_rec is not None:
                verified_log_evidence[pair_key] = {
                    **ev_rec,
                    "verified_live_sha256": obs_log_sha,
                    "verified_live_bytes": obs_log_bytes,
                    "sha256_verified": True,
                }

    sdf_corner_audit = None
    if sdf_path is not None and gl_netlist_path is not None:
        static_ff = verify_sdf_ff_annotation(str(gl_netlist_path), str(sdf_path))
        if not static_ff["ok"]:
            for se in static_ff["errors"]:
                errors.append(f"[{label}] [SDF_ERROR] {se}")
        expected_source_sdf_rel = (
            sdf_path.relative_to(ROOT).as_posix()
            if sdf_path.is_relative_to(ROOT)
            else str(sdf_path).replace("\\", "/")
        )
        eff_sdf_sha = expected_sdf_sha or (sha256_file(sdf_path) if sdf_path.is_file() else None)
        eff_corner = corner_name or label

        mf_binding = mf.get("sdf_binding")
        bound_expected_sdf_file = "dut.sdf"
        if mf_binding is not None:
            if not isinstance(mf_binding, dict):
                errors.append(f"[{label}] [SDF_BINDING_ERROR] run_manifest.json sdf_binding must be an object")
            else:
                raw_exp_alias = mf_binding.get("expected_sdf_file")
                if not isinstance(raw_exp_alias, str) or not raw_exp_alias.strip():
                    errors.append(f"[{label}] [SDF_BINDING_ERROR] sdf_binding missing non-empty expected_sdf_file")
                else:
                    bound_expected_sdf_file = raw_exp_alias.strip()
                if mf_binding.get("sdf_corner") != eff_corner:
                    errors.append(
                        f"[{label}] [SDF_BINDING_ERROR] sdf_binding.sdf_corner={mf_binding.get('sdf_corner')!r} != {eff_corner!r}"
                    )
                if eff_sdf_sha and mf_binding.get("sdf_sha256") != eff_sdf_sha:
                    errors.append(
                        f"[{label}] [SDF_BINDING_ERROR] sdf_binding.sdf_sha256={mf_binding.get('sdf_sha256')!r} != {eff_sdf_sha!r}"
                    )
                if mf_binding.get("source_sdf_path") != expected_source_sdf_rel:
                    errors.append(
                        f"[{label}] [SDF_BINDING_ERROR] sdf_binding.source_sdf_path={mf_binding.get('source_sdf_path')!r} != {expected_source_sdf_rel!r}"
                    )
                if mf_binding.get("staged_sdf_sha256_verified") is not True:
                    errors.append(
                        f"[{label}] [SDF_BINDING_ERROR] sdf_binding.staged_sdf_sha256_verified={mf_binding.get('staged_sdf_sha256_verified')!r} != True"
                    )
        else:
            mf_sdf_raw = mf.get("sdf_file")
            if isinstance(mf_sdf_raw, str) and mf_sdf_raw.strip():
                if pathlib.Path(mf_sdf_raw).is_absolute():
                    mf_sdf_abs = pathlib.Path(mf_sdf_raw)
                elif (ROOT / mf_sdf_raw).is_file():
                    mf_sdf_abs = ROOT / mf_sdf_raw
                else:
                    mf_sdf_abs = ROOT / "dv" / mf_sdf_raw
                try:
                    mf_sdf_rel = mf_sdf_abs.resolve().relative_to(ROOT.resolve()).as_posix()
                except ValueError:
                    mf_sdf_rel = str(mf_sdf_abs).replace("\\", "/")
                if mf_sdf_rel != expected_source_sdf_rel:
                    errors.append(
                        f"[{label}] [SDF_BINDING_ERROR] run_manifest.json sdf_file={mf_sdf_rel!r} != {expected_source_sdf_rel!r}"
                    )

        sdf_lines = sdf_path.read_text(encoding="utf-8", errors="replace").splitlines() if sdf_path.is_file() else []
        per_test_logs: dict[str, dict] = {}
        corner_acc_warns: list[dict] = []
        corner_rej_warns: list[dict] = []
        corner_rej_reasons: dict[str, int] = collections.Counter()
        for tid in CANONICAL_DFT_G5_IDS:
            lp = pass_dir / f"run_{tid}_{expected_seed}" / "sim.log"
            if lp.is_file():
                la = parse_and_validate_sdf_sim_log(
                    lp.read_text(encoding="utf-8", errors="replace"),
                    eff_corner,
                    sdf_lines=sdf_lines,
                    expected_sdf_file=bound_expected_sdf_file,
                    source_sdf_path=expected_source_sdf_rel,
                    sdf_sha256=eff_sdf_sha,
                )
                if isinstance(mf_binding, dict):
                    loaded_files = (la.get("sdf_binding") or {}).get("observed_loaded_instances_from") or []
                    if bound_expected_sdf_file not in loaded_files:
                        load_err = (
                            f"MISSING_SDF_LOAD_CONFIRMATION: sim.log missing 'Loading instances from {bound_expected_sdf_file}' "
                            f"(observed={loaded_files})"
                        )
                        la["validation_errors"].append(load_err)
                        la["ok"] = False
                per_test_logs[tid] = la
                for aw in la.get("accepted_warnings", []):
                    corner_acc_warns.append({"test": tid, **aw})
                for rw in la.get("rejected_warnings", []):
                    corner_rej_warns.append({"test": tid, **rw})
                for rc_k, rc_v in la.get("rejected_by_reason_code", {}).items():
                    corner_rej_reasons[rc_k] += int(rc_v)
                if not la["ok"]:
                    errors.append(f"[{label}] {tid} [SDF_ERROR] {la['validation_errors'][0]}")

        sdf_corner_audit = {
            "corner": eff_corner,
            "sdf_binding": (
                mf_binding
                if isinstance(mf_binding, dict)
                else {
                    "expected_sdf_file": bound_expected_sdf_file,
                    "source_sdf_path": expected_source_sdf_rel,
                    "sdf_corner": eff_corner,
                    "sdf_sha256": eff_sdf_sha,
                }
            ),
            "static_ff_annotation": static_ff,
            "accepted_count": len(corner_acc_warns),
            "rejected_count": len(corner_rej_warns),
            "rejected_by_reason_code": dict(corner_rej_reasons),
            "accepted_warnings": corner_acc_warns,
            "rejected_warnings": corner_rej_warns,
            "per_test_sim_logs": per_test_logs,
        }

    return (
        len(errors) == 0,
        errors,
        {
            "manifest": mf,
            "dft_scan_summary": dft_sum,
            "sdf_corner_audit": sdf_corner_audit,
            "per_test_log_evidence": verified_log_evidence,
        },
    )


def build_r11_sdf_master_summary(pass_records: list[dict]) -> dict:
    total_logs_expected = 0
    total_logs_backannotated = 0
    total_sdf_errors = 0
    total_accepted = 0
    total_unwhitelisted = 0
    totals_by_code: dict[str, int] = collections.Counter()
    rejected_by_reason: dict[str, int] = collections.Counter()
    accepted_warnings_all: list[dict] = []
    rejected_warnings_all: list[dict] = []
    grouped_cat: dict[tuple[str, str, str], dict] = {}
    unique_global_loci: dict[str, dict] = {}
    cdc_meta_ffs: list[dict] = []
    ff_cov_summary: dict | None = None
    sdf_bindings_by_corner: dict[str, dict] = {}

    rationale_by_category = {
        "uo_out_buf_to_top_port_interconnect": (
            "OpenSTA emits non-zero (0.002 ns at nom_tt/max_ss; 0.000 ns at min_ff) INTERCONNECT delays from output "
            "buffers _2100_.._2107_.X (sky130_fd_sc_hd__buf_2) to top-level output ports uo_out[0..7]. Per QuestaSim "
            "vsim-3438, the interconnect delay is folded onto the driving buffer cell, preserving full timing accuracy "
            "on all uo_out[7:0] paths including uo_out[7]=scan_out."
        ),
        "unused_uio_tie_low_conb_to_port": (
            "All 16 bidirectional Tiny Tapeout ports uio_oe[7:0] and uio_out[7:0] are permanently tied to constant 0 "
            "(sky130_fd_sc_hd__conb_1/LO, 0.000 ns) via net aliases; QuestaSim replaces the zero-delay INTERCONNECT "
            "entry with a 0.000 ns destination port annotation. No functional or DFT scan path uses uio_oe/uio_out."
        ),
    }

    for pr in pass_records:
        sca = pr.get("sdf_corner_audit")
        if not sca:
            continue
        corner = sca["corner"]
        if isinstance(sca.get("sdf_binding"), dict):
            sdf_bindings_by_corner[corner] = sca["sdf_binding"]
        st = sca["static_ff_annotation"]
        if not cdc_meta_ffs and st.get("cdc_tcheck_off_meta_ffs"):
            cdc_meta_ffs = st["cdc_tcheck_off_meta_ffs"]
        if ff_cov_summary is None:
            ff_cov_summary = {
                "netlist_total_ffs": st["netlist_total_ffs"],
                "annotated_total_ffs": st["annotated_total_ffs"],
                "netlist_scan_ffs": st["netlist_scan_ffs"],
                "annotated_scan_ffs": st["annotated_scan_ffs"],
                "all_scan_ffs_annotated": (
                    st["ok"] and st["netlist_scan_ffs"] == 181 and st["annotated_scan_ffs"] == 181
                ),
            }
        elif not st["ok"]:
            ff_cov_summary["all_scan_ffs_annotated"] = False

        total_logs_expected += 4
        for tid, la in sca["per_test_sim_logs"].items():
            if la["backannotation_completed"]:
                total_logs_backannotated += 1
            total_sdf_errors += la["sdf_error_count"]
            total_accepted += int(la.get("accepted_count", 0))
            total_unwhitelisted += la["unwhitelisted_warning_count"]
            for rk, rv in la.get("rejected_by_reason_code", {}).items():
                rejected_by_reason[rk] += int(rv)
            for aw in la.get("accepted_warnings", []):
                accepted_warnings_all.append({"corner": corner, "test": tid, **aw})
            for rw in la.get("rejected_warnings", []):
                rejected_warnings_all.append({"corner": corner, "test": tid, **rw})
            for code, cnt in la["warnings_by_code"].items():
                totals_by_code[code] += cnt

            for loc in la["unique_warning_locations"]:
                key_cat = (loc["code"], corner, loc["path_category"])
                g = grouped_cat.setdefault(key_cat, {
                    "code": loc["code"],
                    "corner": corner,
                    "path_category": loc["path_category"],
                    "whitelisted": loc["whitelisted"],
                    "per_test_counts": {t: 0 for t in CANONICAL_DFT_G5_IDS},
                    "corner_total_count": 0,
                    "unique_loci_set": set(),
                    "engineering_rationale": rationale_by_category.get(loc["path_category"], "UNWHITELISTED"),
                })
                g["per_test_counts"][tid] = g["per_test_counts"].get(tid, 0) + loc["count"]
                g["corner_total_count"] += loc["count"]
                struct_p = loc.get("structural_path") or loc["sdf_statement"] or loc["message"]
                loc_id = f"{loc['code']}|line:{loc['sdf_line']}|{struct_p}"
                g["unique_loci_set"].add(loc_id)

                ug = unique_global_loci.setdefault(loc_id, {
                    "code": loc["code"],
                    "sdf_line": loc["sdf_line"],
                    "structural_path": struct_p,
                    "sdf_statements_by_corner": {},
                    "path_category": loc["path_category"],
                    "whitelisted": loc["whitelisted"],
                    "corners_present": [],
                    "total_occurrences": 0,
                })
                if loc.get("sdf_statement"):
                    ug["sdf_statements_by_corner"][corner] = loc["sdf_statement"]
                if corner not in ug["corners_present"]:
                    ug["corners_present"].append(corner)
                ug["total_occurrences"] += loc["count"]

    classified_rows = []
    for (_, _, _), g in sorted(grouped_cat.items()):
        classified_rows.append({
            "code": g["code"],
            "corner": g["corner"],
            "path_category": g["path_category"],
            "whitelisted": g["whitelisted"],
            "per_test_counts": g["per_test_counts"],
            "unique_location_count": len(g["unique_loci_set"]),
            "corner_total_count": g["corner_total_count"],
            "engineering_rationale": g["engineering_rationale"],
        })

    return {
        "vsim_sdf_flags_policy": "Strict mode: -sdfnoerror and +nowarnSDFNEP removed; 0 SDF errors and 0 unwhitelisted SDF warnings required",
        "suppressed_non_sdf_vsim_codes": {
            "3819": "Inertial glitch pulse cancellation notice on combinational net",
            "16066": "Negative SDF delay value clamped to zero by simulator",
        },
        "sdf_logs_expected": total_logs_expected,
        "sdf_logs_with_backannotation_completed": total_logs_backannotated,
        "sdf_bindings_by_corner": sdf_bindings_by_corner,
        "total_sdf_errors": total_sdf_errors,
        "accepted_count": total_accepted,
        "rejected_count": total_unwhitelisted,
        "unwhitelisted_sdf_warning_count": total_unwhitelisted,
        "rejected_by_reason_code": dict(rejected_by_reason),
        "accepted_warnings": accepted_warnings_all,
        "rejected_warnings": rejected_warnings_all,
        "ff_sdf_annotation_coverage": ff_cov_summary,
        "cdc_first_stage_tcheck_off_exemptions": {
            "exempt_ff_count": len(cdc_meta_ffs),
            "scan_chain_ffs_exempted": 0,
            "scope_explanation": (
                "Timing checks are disabled ONLY on the 5 first-stage synchronizer flip-flops (*.meta_q) of the "
                "five 2-FF asynchronous input synchronizers (rx, cts_n, spi_cs_n, spi_sclk, spi_mosi), which sample "
                "external asynchronous pins by architectural definition and are excluded from the 181-FF scan chain. "
                "All 5 second-stage synchronizer FFs and all 181/181 scan-chain FFs retain full SDF timing checks."
            ),
            "instances": cdc_meta_ffs,
        },
        "total_sdf_warnings": sum(totals_by_code.values()),
        "totals_by_code": dict(sorted(totals_by_code.items())),
        "unique_sdf_warning_locations_total": len(unique_global_loci),
        "classified_by_code_corner_category": classified_rows,
        "unique_locations_detail": sorted(
            unique_global_loci.values(),
            key=lambda x: (x["code"], x["sdf_line"] if isinstance(x.get("sdf_line"), int) else -1),
        ),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Post-PnR Gate-Level + 3-Corner SDF DFT GLS Runner & Verifier")
    ap.add_argument("--seeds", type=int, default=1, help="Seed kiểm thử G5 (mặc định: 1)")
    ap.add_argument("--jobs", type=int, default=4, help="Số luồng vsim song song (mặc định: 4)")
    ap.add_argument("--gates", default=None, help="Đường dẫn netlist mức cổng (mặc định: test/gate_level_netlist.v)")
    ap.add_argument("--sdf-dir", default=None, help="Directory containing post-PnR SDF corners (default: asic/pnr/sdf)")
    ap.add_argument("--out-dir", default=None, help="Output directory for GLS regression artifacts (default: dv/dft/regressions/post_pnr_dft_gls)")
    ap.add_argument("--summary-out", default=None, help="Đường dẫn tệp JSON tổng hợp (mặc định: asic/gls/post_pnr_dft_gls_summary.json)")
    ap.add_argument("--verify-manifests-dir", default=None, help="Chỉ kiểm định các thư mục kết quả/fixture sẵn có mà không gọi vsim")
    ap.add_argument("--skip-provenance-in-fixture", action="store_true", help="Tùy chọn chỉ dành cho kiểm thử đơn vị parser manifest độc lập")
    args = ap.parse_args()

    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    run_id = f"gls_{ts}_p{os.getpid()}_{uuid.uuid4().hex[:8]}"

    gl_netlist = pathlib.Path(args.gates).resolve() if args.gates else (ROOT / "test" / "gate_level_netlist.v")
    default_sdf = ROOT / "asic" / "pnr" / "runs" / "hust_g7" / "final" / "sdf"
    if not default_sdf.is_dir():
        default_sdf = ROOT / "asic" / "pnr" / "sdf"
    sdf_base = pathlib.Path(args.sdf_dir).resolve() if args.sdf_dir else default_sdf
    passes = [
        ("functional", None, None),
        ("sdf_nom_tt_025C_1v80", "nom_tt_025C_1v80", sdf_base / "nom_tt_025C_1v80" / "tt_um_hust_apb_uart__nom_tt_025C_1v80.sdf"),
        ("sdf_max_ss_100C_1v60", "max_ss_100C_1v60", sdf_base / "max_ss_100C_1v60" / "tt_um_hust_apb_uart__max_ss_100C_1v60.sdf"),
        ("sdf_min_ff_n40C_1v95", "min_ff_n40C_1v95", sdf_base / "min_ff_n40C_1v95" / "tt_um_hust_apb_uart__min_ff_n40C_1v95.sdf"),
    ]

    all_errors: list[str] = []
    if not gl_netlist.is_file():
        msg = f"[FAIL] Missing required post-PnR gate-level netlist: {gl_netlist}"
        print(msg)
        print(msg, file=sys.stderr)
        return 1
    gl_sha = sha256_file(gl_netlist)

    # 1. Kiểm chứng provenance cho functional và từng góc SDF (trừ khi cố ý test parser độc lập)
    if not args.skip_provenance_in_fixture:
        ok_func, msg_func = verify_provenance_for_gls_mode(ROOT, "gls-func", gl_netlist)
        if not ok_func:
            err_m = f"[FAIL] Provenance check failed (gls-func): {msg_func}"
            print(err_m)
            print(err_m, file=sys.stderr)
            return 1
        for tag, corner_name, sdf_p in passes:
            if sdf_p is not None:
                ok_sdf, msg_sdf = verify_provenance_for_gls_mode(ROOT, "gls-sdf", gl_netlist, corner=corner_name, sdf_p=sdf_p)
                if not ok_sdf:
                    err_m = f"[FAIL] Provenance check failed (gls-sdf {corner_name}): {msg_sdf}"
                    print(err_m)
                    print(err_m, file=sys.stderr)
                    return 1

    out_root = pathlib.Path(args.out_dir).resolve() if args.out_dir else (ROOT / "dv" / "dft" / "regressions" / "post_pnr_dft_gls")
    summary_file = pathlib.Path(args.summary_out).resolve() if args.summary_out else (ROOT / "asic" / "gls" / "post_pnr_dft_gls_summary.json")

    verify_mode = args.verify_manifests_dir is not None
    if verify_mode:
        vroot = pathlib.Path(args.verify_manifests_dir).resolve()
        stage_run_root = None
        published_logs_root = (
            vroot.relative_to(ROOT).as_posix()
            if vroot.is_relative_to(ROOT)
            else "dv/dft/regressions/post_pnr_dft_gls"
        )
    else:
        stage_run_root = out_root / "runs" / run_id
        stage_run_root.mkdir(parents=True, exist_ok=True)
        vroot = stage_run_root
        published_logs_root = (
            out_root.relative_to(ROOT).as_posix()
            if out_root.is_relative_to(ROOT)
            else "dv/dft/regressions/post_pnr_dft_gls"
        )

    pass_results: list[dict] = []
    internal_records: list[dict] = []
    master_log_evidence: dict[str, dict] = {}

    for tag, corner_name, sdf_p in passes:
        sdf_sha = None
        if sdf_p is not None:
            if not sdf_p.is_file():
                all_errors.append(f"[{tag}] Missing required post-route SDF file: {sdf_p}")
                continue
            sdf_sha = sha256_file(sdf_p)

        # Hỗ trợ cả cây 4 thư mục con (vroot/<tag>) lẫn fixture đơn thư mục chứa trực tiếp run_manifest.json
        if verify_mode and not (vroot / tag).is_dir() and (vroot / "run_manifest.json").is_file():
            p_out = vroot
        else:
            p_out = vroot / tag

        sub_rc = 0
        if not verify_mode:
            gates_cli = gl_netlist.relative_to(ROOT).as_posix() if gl_netlist.is_relative_to(ROOT) else str(gl_netlist)
            cmd = [
                sys.executable,
                "-B",
                "dv/run_dv.py",
                "--suite", "dft_g5",
                "--seeds", str(args.seeds),
                "--jobs", str(args.jobs),
                "--gates", gates_cli,
                "--out-dir", str(p_out),
                "--clean-runs",
            ]
            if sdf_p is not None:
                sdf_cli = sdf_p.relative_to(ROOT).as_posix() if sdf_p.is_relative_to(ROOT) else str(sdf_p)
                cmd.extend(["--sdf", sdf_cli])

            print(f"=== [Post-PnR G5 GLS: {tag} | run_id={run_id}] ===")
            r = subprocess.run(cmd, cwd=str(ROOT))
            sub_rc = r.returncode
            if sub_rc != 0:
                all_errors.append(f"[{tag}] dv/run_dv.py exited with rc={sub_rc}")

        valid_ok, val_errs, parsed = validate_g5_subrun_dir(
            pass_dir=p_out,
            label=tag,
            expected_mode="gates",
            expected_seed=args.seeds,
            expected_netlist_sha=gl_sha,
            expected_sdf_sha=sdf_sha,
            sdf_path=sdf_p,
            gl_netlist_path=gl_netlist,
            corner_name=corner_name,
            require_csv_and_logs=True,
        )
        if not valid_ok:
            all_errors.extend(val_errs)

        mf_obj = parsed.get("manifest") or {}
        dft_obj = parsed.get("dft_scan_summary")
        sca_obj = parsed.get("sdf_corner_audit")
        raw_ev_obj = parsed.get("per_test_log_evidence") or {}
        ev_obj: dict[str, dict] = {}
        for pk, pv in raw_ev_obj.items():
            tid_ev = pv.get("test_id") or pk.split("@")[0]
            seed_ev = pv.get("seed", args.seeds)
            pub_sim_log = f"{published_logs_root}/{tag}/run_{tid_ev}_{seed_ev}/sim.log"
            ev_with_pub = {
                **pv,
                "published_sim_log_path": pub_sim_log,
            }
            ev_obj[pk] = ev_with_pub
            master_log_evidence[f"{tag}/{pk}"] = {
                "corner_mode": tag,
                **ev_with_pub,
            }
        pass_ok = (sub_rc == 0) and valid_ok and len(ev_obj) == len(CANONICAL_DFT_G5_IDS)
        pass_results.append({
            "corner_mode": tag,
            "sdf_path": (sdf_p.relative_to(ROOT).as_posix() if (sdf_p and sdf_p.is_relative_to(ROOT)) else (str(sdf_p) if sdf_p else None)),
            "sdf_sha256": sdf_sha,
            "pass_verified": pass_ok,
            "validation_errors": val_errs,
            "counts": mf_obj.get("counts", {}),
            "per_test_log_evidence": ev_obj,
            "dft_scan_summary": dft_obj,
            "sdf_warning_summary": (
                {
                    "sdf_binding": sca_obj.get("sdf_binding"),
                    "accepted_count": sca_obj["accepted_count"],
                    "rejected_count": sca_obj["rejected_count"],
                    "rejected_by_reason_code": sca_obj["rejected_by_reason_code"],
                    "accepted_warnings": sca_obj["accepted_warnings"],
                    "rejected_warnings": sca_obj["rejected_warnings"],
                }
                if sca_obj is not None
                else None
            ),
            "exit_code": sub_rc if sub_rc != 0 else (0 if pass_ok else 1),
        })
        internal_records.append(parsed)

    sdf_master_summary = build_r11_sdf_master_summary(internal_records)
    if (
        sdf_master_summary["total_sdf_errors"] > 0
        or sdf_master_summary["unwhitelisted_sdf_warning_count"] > 0
        or sdf_master_summary["rejected_count"] > 0
    ):
        all_errors.append("SDF audit reported SDF errors or unwhitelisted/rejected warnings")
    if sdf_master_summary["sdf_logs_with_backannotation_completed"] != 12:
        all_errors.append(
            f"Expected 12/12 SDF logs with completed backannotation, got {sdf_master_summary['sdf_logs_with_backannotation_completed']}/12"
        )
    if len(master_log_evidence) != 16:
        all_errors.append(
            f"Expected 16/16 verified per-test sim.log SHA-256 entries across 4 GLS passes, got {len(master_log_evidence)}/16"
        )

    all_passed = (
        len(all_errors) == 0
        and len(pass_results) == 4
        and len(master_log_evidence) == 16
        and all(p["pass_verified"] and p["exit_code"] == 0 for p in pass_results)
    )

    master = {
        "run_id": run_id,
        "generated_at": datetime.datetime.now().isoformat(),
        "top_module": "tt_um_hust_apb_uart",
        "gate_level_netlist": (gl_netlist.relative_to(ROOT).as_posix() if gl_netlist.is_relative_to(ROOT) else str(gl_netlist)),
        "gate_level_netlist_sha256": gl_sha,
        "published_logs_root": published_logs_root,
        "passes_expected": 4,
        "passes_executed": len(pass_results),
        "all_passed": all_passed,
        "validation_errors": all_errors,
        "per_test_log_evidence_count": len(master_log_evidence),
        "per_test_log_evidence": master_log_evidence,
        "sdf_backannotation_and_warnings_summary": sdf_master_summary,
        "passes": pass_results,
    }

    if stage_run_root is not None:
        atomic_write_json(stage_run_root / "post_pnr_dft_gls_summary.json", master)

    # Chỉ công bố vào đường dẫn chính thức khi all_passed==True (và không ghi đè khi chỉ chạy --verify-manifests-dir không kèm --summary-out)
    if all_passed:
        if stage_run_root is not None:
            for tag, _, _ in passes:
                replace_dir_atomic(stage_run_root / tag, out_root / tag, run_id)
            shutil.rmtree(out_root / "runs", ignore_errors=True)
        if not verify_mode or args.summary_out is not None:
            atomic_write_json(summary_file, master)
            print(f"[OK] All 4 Post-PnR G5 DFT GLS passes (Functional + 3 SDF corners, 16/16 PASS) PASSED -> {summary_file}")
        else:
            print(f"[OK] Verified all 4 Post-PnR G5 DFT GLS manifests & 16/16 sim.log SHA-256 in {vroot}")
        return 0

    if not verify_mode or args.summary_out is not None:
        if args.summary_out or not has_existing_published_pass_summary(summary_file):
            atomic_write_json(summary_file, master)
        else:
            failed_summary = summary_file.parent / f"{summary_file.stem}.failed_{run_id}.json"
            atomic_write_json(failed_summary, master)
            print(f"[R09_ISOLATION] Preserved published PASS summary at {summary_file}; wrote failed summary to {failed_summary}", file=sys.stderr)

    fail_msg = f"[FAIL] Post-PnR G5 DFT GLS FAILED ({len(all_errors)} validation error(s)): {all_errors[0] if all_errors else 'incomplete passes'}"
    print(fail_msg)
    print(fail_msg, file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
