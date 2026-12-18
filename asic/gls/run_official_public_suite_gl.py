#!/usr/bin/env python3
"""Run the 20 baseline public tests (P1.1..P7.1) on apb_uart_sky130_gl.v across unit-delay and TT/SS/FF SDF."""
from __future__ import annotations

import argparse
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
from concurrent.futures import ThreadPoolExecutor, as_completed

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "dv"))
from run_dv import CANONICAL_PUBLIC_IDS, exe, find_questa_bin, run_one_sim_detailed  # noqa: E402

SDF_CORNERS: tuple[str, ...] = ("tt", "ss", "ff")

TIMING_VIOLATION_RE = re.compile(
    r"(\$(?:setup|hold|setuphold|recovery|removal|recrem|width|period)\s*\("
    r"|Timing violation"
    r"|\*\*\s*(?:Warning|Error):[^\n]*\b(?:\$setup|\$hold|\$recovery|\$removal|setup\s+violation|hold\s+violation|timing\s+violation)\b)",
    re.IGNORECASE,
)


def sha256(p: str) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(65536), b""):
            h.update(b)
    return h.hexdigest()


def _rel_arg(target_path: str, cwd_dir: str) -> str:
    try:
        return os.path.relpath(os.path.abspath(target_path), os.path.abspath(cwd_dir)).replace("\\", "/")
    except ValueError:
        return os.path.abspath(target_path).replace("\\", "/")


def sanitize_log_text(txt: str, out_dir: str) -> str:
    if not txt:
        return txt
    parent_ws = os.path.dirname(os.path.abspath(ROOT))
    tmp_root = os.path.abspath(tempfile.gettempdir())
    home_root = os.path.abspath(os.path.expanduser("~"))
    out_abs = os.path.abspath(out_dir)
    root_abs = os.path.abspath(ROOT)

    candidates: list[tuple[str, str]] = [
        (out_abs.replace("\\", "/") + "/", ""),
        (out_abs + "\\", ""),
        (out_abs.replace("\\", "/"), "<OUT_DIR>"),
        (out_abs, "<OUT_DIR>"),
        (root_abs.replace("\\", "/") + "/", ""),
        (root_abs + "\\", ""),
        (root_abs.replace("\\", "/"), "."),
        (root_abs, "."),
        (tmp_root.replace("\\", "/"), "<TEMP_DIR>"),
        (tmp_root, "<TEMP_DIR>"),
        (home_root.replace("\\", "/"), "<USER_HOME>"),
        (home_root, "<USER_HOME>"),
    ]
    if parent_ws and len(parent_ws) > 3:
        candidates.extend([
            (parent_ws.replace("\\", "/"), "<WORKSPACE>"),
            (parent_ws, "<WORKSPACE>"),
        ])

    res = txt
    for prefix, repl in candidates:
        if prefix:
            res = re.sub(re.escape(prefix), lambda _m, r=repl: r, res, flags=re.IGNORECASE)
    return res


def detect_cdc_meta_ffs(gl_netlist: str) -> list[str]:
    gl_txt = open(gl_netlist, encoding="utf-8", errors="ignore").read()
    insts = sorted({
        m.group(1).strip()
        for m in re.finditer(
            r"sky130_fd_sc_hd__df\w+\s+(\S+)\s*\([^;]*?\.Q\(\s*\\u_sync_(?:rx|cts)\.meta_q\s*\)",
            gl_txt,
            flags=re.S,
        )
    })
    return insts


def run_one_sdf_public_test(
    qbin: str,
    work_sdf_dir: str,
    out_dir: str,
    corner: str,
    sdf_src_path: str,
    sdf_expected_sha: str,
    meta_insts: list[str],
    test: str,
    seed: int = 1,
    timeout_sec: float = 240.0,
) -> dict:
    qenv = {**os.environ, "LC_ALL": "C"}
    rdir = os.path.join(out_dir, f"run_sdf_{corner}_{test}_{seed}")
    shutil.rmtree(rdir, ignore_errors=True)
    os.makedirs(rdir, exist_ok=True)

    sdf_alias = f"apb_uart_{corner}.sdf"
    staged_sdf = os.path.join(rdir, sdf_alias)
    shutil.copy2(sdf_src_path, staged_sdf)
    if sha256(staged_sdf) != sdf_expected_sha:
        return {
            "corner": corner,
            "test": test,
            "seed": seed,
            "status": "FAIL",
            "checks": 0,
            "errors": 1,
            "sdf_annotated": False,
            "timing_violations": 0,
            "dt": 0.0,
            "log": f"[ERROR] Staged SDF SHA-256 mismatch for {sdf_alias}\n",
        }

    status_file = os.path.join(rdir, "sim.status")
    with open(status_file, "w", encoding="utf-8") as sf:
        sf.write("2\n")

    work_map_arg = _rel_arg(work_sdf_dir, rdir)
    r_vmap = subprocess.run(
        [exe(qbin, "vmap"), "work", work_map_arg],
        cwd=rdir, capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
    )
    if r_vmap.returncode != 0:
        raw_log = sanitize_log_text((r_vmap.stdout or "") + (r_vmap.stderr or ""), out_dir)
        return {
            "corner": corner,
            "test": test,
            "seed": seed,
            "status": "INFRA_ERROR",
            "checks": 0,
            "errors": 1,
            "sdf_annotated": False,
            "timing_violations": 0,
            "dt": 0.0,
            "log": f"[VMAP_ERROR rc={r_vmap.returncode}]\n{raw_log}\n",
        }

    tcheck_cmds = "".join(f"quietly tcheck_set /tb_top/dut/{inst} off; " for inst in meta_insts)
    do_cmd = (
        f"onfinish stop; {tcheck_cmds}run -all; "
        "set fp [open sim.status r]; set rc [string trim [read $fp]]; close $fp; quit -code $rc"
    )
    cmd = [
        exe(qbin, "vsim"),
        "-c",
        "-suppress", "3819,2685,2718,16066",
        "-lib", "work",
        "tb_top_sdf_opt",
        f"+TEST={test}",
        f"+SEED={seed}",
        "-sdfmin" if corner == "ff" else "-sdfmax", f"/tb_top/dut={sdf_alias}",
        "-do", do_cmd,
    ]

    t0 = time.time()
    try:
        r = subprocess.run(
            cmd,
            cwd=rdir,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            env=qenv,
            timeout=timeout_sec,
        )
        dt = time.time() - t0
    except subprocess.TimeoutExpired as te:
        dt = time.time() - t0
        part = ((te.stdout or "") if isinstance(te.stdout, str) else "") + (
            (te.stderr or "") if isinstance(te.stderr, str) else ""
        )
        return {
            "corner": corner,
            "test": test,
            "seed": seed,
            "status": "TIMEOUT",
            "checks": 0,
            "errors": 1,
            "sdf_annotated": False,
            "timing_violations": 0,
            "dt": dt,
            "log": sanitize_log_text(f"[TIMEOUT after {dt:.2f}s]\n{part}\n", out_dir),
        }

    clean_log = sanitize_log_text((r.stdout or "") + (r.stderr or ""), out_dir)
    sim_status = open(status_file, encoding="utf-8").read().strip() if os.path.isfile(status_file) else "2"

    m_sum = re.search(rf"(PASS|FAIL)\s+{re.escape(test)}\s+checks=(\d+)\s+errors=(\d+)", clean_log)
    checks_i = int(m_sum.group(2)) if m_sum else 0
    errors_i = int(m_sum.group(3)) if m_sum else 0
    has_fatal_or_err = bool(re.search(r"^(?:# )?(?:\*\* (?:Error|Fatal)|FAIL )", clean_log, re.M))

    has_sdf_done = "SDF Backannotation Successfully Completed" in clean_log
    has_sdf_load = f"Loading instances from {sdf_alias}" in clean_log
    has_sdf_err = bool(
        re.search(r"(\*\* Error:.*SDF|vsim-SDF-\d+.*Error|Failed to find INSTANCE|Unable to open SDF)", clean_log, re.I)
    )
    sdf_annotated = bool(has_sdf_done and has_sdf_load and not has_sdf_err)

    tviol_lines = [ln for ln in clean_log.splitlines() if TIMING_VIOLATION_RE.search(ln)]
    timing_violations = len(tviol_lines)

    base_ok = (
        m_sum is not None
        and m_sum.group(1) == "PASS"
        and checks_i > 0
        and errors_i == 0
        and r.returncode == 0
        and sim_status == "0"
        and not has_fatal_or_err
    )
    final_status = "PASS" if (base_ok and sdf_annotated and timing_violations == 0) else "FAIL"

    return {
        "corner": corner,
        "test": test,
        "seed": seed,
        "status": final_status,
        "checks": checks_i,
        "errors": errors_i,
        "sdf_annotated": sdf_annotated,
        "timing_violations": timing_violations,
        "dt": dt,
        "log": clean_log,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--out-dir",
        default=os.path.join(ROOT, "dv", "dft", "regressions", "gls_core_public_suite"),
        help="Output directory for summary CSVs, SDF logs, and manifest.json",
    )
    ap.add_argument("--jobs", type=int, default=4, help="Parallel vsim workers (default: 4)")
    args = ap.parse_args()

    qbin = find_questa_bin()
    dv_dir = os.path.join(ROOT, "dv")
    gl_netlist = os.path.join(ROOT, "asic", "syn", "apb_uart_sky130_gl.v")
    gls_dir = os.path.join(ROOT, "asic", "gls")
    cell_dir = os.path.join(gls_dir, "sky130_cells")
    default_wire = os.path.join(gls_dir, "default_wire.v")

    sdf_paths = {c: os.path.join(gls_dir, f"apb_uart_{c}.sdf") for c in SDF_CORNERS}
    for c, sp in sdf_paths.items():
        if not os.path.isfile(sp) or os.path.getsize(sp) == 0:
            print(f"[FAIL] Missing or empty SDF file for corner {c}: {sp}", file=sys.stderr)
            return 1

    meta_insts = detect_cdc_meta_ffs(gl_netlist)
    if len(meta_insts) != 2:
        print(
            f"[FAIL] Expected 2 first-stage CDC meta_q FFs (u_sync_rx.meta_q, u_sync_cts.meta_q) in {gl_netlist}, got {meta_insts}",
            file=sys.stderr,
        )
        return 1
    print(f"[INFO] Detected 2 first-stage CDC synchronizer FFs for tcheck_set off: {meta_insts}")

    pub_file = os.path.join(dv_dir, "suites", "public.txt")
    tests = [l.split()[0] for l in open(pub_file, encoding="utf-8") if l.strip() and not l.strip().startswith("#")]
    if tuple(tests) != CANONICAL_PUBLIC_IDS:
        print(f"[FAIL] Suite public.txt mismatch vs canonical 20 public IDs: {tests}", file=sys.stderr)
        return 1

    out_dir = os.path.abspath(args.out_dir)
    shutil.rmtree(out_dir, ignore_errors=True)
    os.makedirs(out_dir, exist_ok=True)

    qenv = {**os.environ, "LC_ALL": "C"}
    t0_all = time.time()

    # PASS 1: FUNCTIONAL UNIT-DELAY (+define+FUNCTIONAL +define+UNIT_DELAY=#1)
    work_func = os.path.join(out_dir, "_work_func")
    subprocess.run([exe(qbin, "vlib"), _rel_arg(work_func, dv_dir)], cwd=dv_dir, check=True, capture_output=True, env=qenv)

    r_cells_f = subprocess.run(
        [
            exe(qbin, "vlog"), "-quiet", "-work", _rel_arg(work_func, dv_dir),
            "+define+FUNCTIONAL", "+define+UNIT_DELAY=#1",
            _rel_arg(os.path.join(cell_dir, "primitives.v"), dv_dir),
            _rel_arg(os.path.join(cell_dir, "sky130_fd_sc_hd.v"), dv_dir),
            _rel_arg(default_wire, dv_dir),
            _rel_arg(gl_netlist, dv_dir),
        ],
        cwd=dv_dir, capture_output=True, text=True, env=qenv,
    )
    if r_cells_f.returncode != 0:
        print("[FAIL] Compile sky130 functional GL netlist failed:", r_cells_f.stdout, r_cells_f.stderr)
        return 1

    r_tb_f = subprocess.run(
        [exe(qbin, "vlog"), "-sv", "-mfcu", "-quiet", "-work", _rel_arg(work_func, dv_dir), "-f", "files.f"],
        cwd=dv_dir, capture_output=True, text=True, env=qenv,
    )
    if r_tb_f.returncode != 0:
        print("[FAIL] Compile DV TB (functional) failed:", r_tb_f.stdout, r_tb_f.stderr)
        return 1

    r_opt_f = subprocess.run(
        [exe(qbin, "vopt"), "-quiet", "-suppress", "2685,2718", "-work", _rel_arg(work_func, dv_dir), "tb_top", "-o", "tb_top_opt"],
        cwd=dv_dir, capture_output=True, text=True, env=qenv,
    )
    if r_opt_f.returncode != 0:
        print("[FAIL] vopt (functional) failed:", r_opt_f.stdout, r_opt_f.stderr)
        return 1

    func_results: dict[str, dict] = {}
    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        futs = {
            ex.submit(run_one_sim_detailed, qbin, work_func, os.path.join(out_dir, f"run_func_{t}_1"), t, 1, False, 180.0): t
            for t in tests
        }
        for fut in as_completed(futs):
            t = futs[fut]
            res = fut.result()
            func_results[t] = res
            print(f"[GL-FUNC ] {t:6s} {res['status']:10s} checks={res['checks']:<8s} errors={res['errors']:<4s} ({res['dt']:.1f}s)")

    shutil.rmtree(work_func, ignore_errors=True)

    func_csv_path = os.path.join(out_dir, "summary_public_gl_sky130.csv")
    func_pass = 0
    func_checks = 0
    func_errs = 0
    with open(func_csv_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("test,seed,checks,errors,result,seconds\n")
        for t in tests:
            r = func_results[t]
            if r["status"] == "PASS":
                func_pass += 1
            c = int(r["checks"] or 0)
            e = int(r["errors"] or 0)
            func_checks += c
            func_errs += e
            f.write(f"{t},1,{r['checks']},{r['errors']},{r['status']},{int(round(r['dt']))}\n")

    # PASSES 2..4: FULL TIMING SDF GLS ACROSS 3 CORNERS (tt, ss, ff)
    work_sdf = os.path.join(out_dir, "_work_sdf")
    subprocess.run([exe(qbin, "vlib"), _rel_arg(work_sdf, dv_dir)], cwd=dv_dir, check=True, capture_output=True, env=qenv)

    # Compile full timing standard cells (NO +define+FUNCTIONAL) + GL netlist + DV TB
    r_cells_s = subprocess.run(
        [
            exe(qbin, "vlog"), "-quiet", "-work", _rel_arg(work_sdf, dv_dir),
            _rel_arg(os.path.join(cell_dir, "primitives.v"), dv_dir),
            _rel_arg(os.path.join(cell_dir, "sky130_fd_sc_hd.v"), dv_dir),
            _rel_arg(default_wire, dv_dir),
            _rel_arg(gl_netlist, dv_dir),
        ],
        cwd=dv_dir, capture_output=True, text=True, env=qenv,
    )
    if r_cells_s.returncode != 0:
        print("[FAIL] Compile sky130 timing GL netlist failed:", r_cells_s.stdout, r_cells_s.stderr)
        return 1

    r_tb_s = subprocess.run(
        [exe(qbin, "vlog"), "-sv", "-mfcu", "-quiet", "-work", _rel_arg(work_sdf, dv_dir), "-f", "files.f"],
        cwd=dv_dir, capture_output=True, text=True, env=qenv,
    )
    if r_tb_s.returncode != 0:
        print("[FAIL] Compile DV TB (timing SDF) failed:", r_tb_s.stdout, r_tb_s.stderr)
        return 1

    r_opt_s = subprocess.run(
        [exe(qbin, "vopt"), "-quiet", "-suppress", "2685,2718", "+acc", "-work", _rel_arg(work_sdf, dv_dir), "tb_top", "-o", "tb_top_sdf_opt"],
        cwd=dv_dir, capture_output=True, text=True, env=qenv,
    )
    if r_opt_s.returncode != 0:
        print("[FAIL] vopt +acc (timing SDF) failed:", r_opt_s.stdout, r_opt_s.stderr)
        return 1

    sdf_shas = {c: sha256(sdf_paths[c]) for c in SDF_CORNERS}
    sdf_jobs = [(c, t) for c in SDF_CORNERS for t in tests]
    sdf_results: dict[tuple[str, str], dict] = {}

    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        futs_s = {
            ex.submit(
                run_one_sdf_public_test,
                qbin,
                work_sdf,
                out_dir,
                c,
                sdf_paths[c],
                sdf_shas[c],
                meta_insts,
                t,
                1,
                240.0,
            ): (c, t)
            for (c, t) in sdf_jobs
        }
        for fut in as_completed(futs_s):
            c, t = futs_s[fut]
            res = fut.result()
            sdf_results[(c, t)] = res
            print(
                f"[GL-SDF-{c.upper()}] {t:6s} {res['status']:10s} checks={res['checks']:<8d} "
                f"errors={res['errors']:<4d} sdf={str(res['sdf_annotated']):<5s} tviol={res['timing_violations']} ({res['dt']:.1f}s)"
            )

    shutil.rmtree(work_sdf, ignore_errors=True)
    for rtmp in glob.glob(os.path.join(out_dir, "run_*")):
        shutil.rmtree(rtmp, ignore_errors=True)

    sdf_csv_path = os.path.join(out_dir, "summary_public_sdf_3corners.csv")
    sdf_pass = 0
    sdf_checks = 0
    sdf_errs = 0
    sdf_annot_cnt = 0
    sdf_tviol_tot = 0
    per_corner_stats: dict[str, dict] = {}

    with open(sdf_csv_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("corner,test,seed,status,checks,errors,sdf_annotated,timing_violations\n")
        for c in SDF_CORNERS:
            c_pass = 0
            c_checks = 0
            c_errs = 0
            c_annot = 0
            c_tviol = 0
            log_chunks = [
                "======================================================================",
                f" OFFICIAL PUBLIC SUITE (P1.1..P7.1) SKY130 TIMING GLS + SDFMAX ({c.upper()})",
                f" Netlist : asic/syn/apb_uart_sky130_gl.v",
                f" SDF     : asic/gls/apb_uart_{c}.sdf (SHA-256: {sdf_shas[c]})",
                f" Top/DUT : /tb_top/dut (apb_uart)",
                f" CDC FFs : {', '.join('/tb_top/dut/' + m for m in meta_insts)} (tcheck_set off)",
                "======================================================================",
                "",
            ]
            for t in tests:
                r = sdf_results[(c, t)]
                if r["status"] == "PASS":
                    sdf_pass += 1
                    c_pass += 1
                if r["sdf_annotated"]:
                    sdf_annot_cnt += 1
                    c_annot += 1
                sdf_checks += r["checks"]
                c_checks += r["checks"]
                sdf_errs += r["errors"]
                c_errs += r["errors"]
                sdf_tviol_tot += r["timing_violations"]
                c_tviol += r["timing_violations"]
                f.write(
                    f"{c},{t},{r['seed']},{r['status']},{r['checks']},{r['errors']},"
                    f"{r['sdf_annotated']},{r['timing_violations']}\n"
                )
                log_chunks.append(f"----------------------------------------------------------------------")
                log_chunks.append(
                    f"[CORNER={c}] TEST={t} SEED={r['seed']} STATUS={r['status']} "
                    f"CHECKS={r['checks']} ERRORS={r['errors']} SDF_ANNOTATED={r['sdf_annotated']} "
                    f"TIMING_VIOLATIONS={r['timing_violations']}"
                )
                log_chunks.append(f"----------------------------------------------------------------------")
                log_chunks.append(r["log"].rstrip())
                log_chunks.append("")

            log_chunks.append("======================================================================")
            log_chunks.append(
                f"GLS_PUBLIC_SDF_SUMMARY corner={c} sdf=asic/gls/apb_uart_{c}.sdf "
                f"pass={c_pass}/{len(tests)} checks={c_checks} errors={c_errs} "
                f"sdf_annotated={c_annot}/{len(tests)} timing_violations={c_tviol}"
            )
            log_chunks.append("======================================================================")
            corner_log_name = f"public_sdf_{c}.log"
            corner_log_path = os.path.join(out_dir, corner_log_name)
            clean_corner_txt = sanitize_log_text("\n".join(log_chunks) + "\n", out_dir)
            with open(corner_log_path, "w", encoding="utf-8", newline="\n") as lf:
                lf.write(clean_corner_txt)

            per_corner_stats[c] = {
                "sdf_file": f"asic/gls/apb_uart_{c}.sdf",
                "sdf_sha256": sdf_shas[c],
                "log_file": corner_log_name,
                "log_sha256": sha256(corner_log_path),
                "passed": c_pass,
                "total": len(tests),
                "total_checks": c_checks,
                "total_errors": c_errs,
                "sdf_annotated_runs": c_annot,
                "timing_violations": c_tviol,
            }

    elapsed_all = round(time.time() - t0_all, 2)
    outputs_sha256 = {
        "summary_public_gl_sky130.csv": sha256(func_csv_path),
        "summary_public_sdf_3corners.csv": sha256(sdf_csv_path),
        "public_sdf_tt.log": per_corner_stats["tt"]["log_sha256"],
        "public_sdf_ss.log": per_corner_stats["ss"]["log_sha256"],
        "public_sdf_ff.log": per_corner_stats["ff"]["log_sha256"],
    }
    all_passed = (
        func_pass == len(tests)
        and func_errs == 0
        and sdf_pass == len(sdf_jobs)
        and sdf_errs == 0
        and sdf_annot_cnt == len(sdf_jobs)
        and sdf_tviol_tot == 0
    )

    manifest = {
        "suite": "public (P1.1..P7.1 official course public suite)",
        "top_tb": "tb_top",
        "dut_module": "apb_uart",
        "netlist": "asic/syn/apb_uart_sky130_gl.v",
        "netlist_sha256": sha256(gl_netlist),
        "mode": "FUNCTIONAL_UNIT_DELAY (20 runs) + SDF_TIMING_3CORNERS tt/ss(-sdfmax) & ff(-sdfmin) (60 runs)",
        "cdc_first_stage_tcheck_off_ffs": [f"/tb_top/dut/{inst}" for inst in meta_insts],
        "passed": func_pass,
        "total": len(tests),
        "total_checks": func_checks,
        "total_errors": func_errs,
        "functional_unit_delay": {
            "mode": "FUNCTIONAL_UNIT_DELAY (+define+FUNCTIONAL +define+UNIT_DELAY=#1, no SDF)",
            "csv": "summary_public_gl_sky130.csv",
            "csv_sha256": outputs_sha256["summary_public_gl_sky130.csv"],
            "passed": func_pass,
            "total": len(tests),
            "total_checks": func_checks,
            "total_errors": func_errs,
        },
        "sdf_3corners": {
            "mode": "SDF_TIMING_3CORNERS (-sdfmax for tt/ss, -sdfmin for ff on /tb_top/dut=apb_uart_<corner>.sdf, full sky130_fd_sc_hd timing models)",
            "corners": list(SDF_CORNERS),
            "csv": "summary_public_sdf_3corners.csv",
            "csv_sha256": outputs_sha256["summary_public_sdf_3corners.csv"],
            "passed": sdf_pass,
            "total": len(sdf_jobs),
            "total_checks": sdf_checks,
            "total_errors": sdf_errs,
            "sdf_annotated_runs": sdf_annot_cnt,
            "all_sdf_annotated": sdf_annot_cnt == len(sdf_jobs),
            "total_timing_violations": sdf_tviol_tot,
            "per_corner": per_corner_stats,
        },
        "sdf_files_sha256": {
            f"asic/gls/apb_uart_{c}.sdf": sdf_shas[c] for c in SDF_CORNERS
        },
        "outputs_sha256": outputs_sha256,
        "all_passed": all_passed,
        "elapsed_seconds": elapsed_all,
    }
    with open(os.path.join(out_dir, "manifest.json"), "w", encoding="utf-8", newline="\n") as mf:
        json.dump(manifest, mf, indent=2, ensure_ascii=False)
        mf.write("\n")

    print(
        f"\n[DONE] Official Public Suite P1.1..P7.1 on Yosys GL Netlist: "
        f"Functional={func_pass}/{len(tests)} PASS ({func_checks:,} checks, {func_errs} errors) | "
        f"SDF 3-Corner (tt/ss/ff)={sdf_pass}/{len(sdf_jobs)} PASS ({sdf_checks:,} checks, "
        f"annotated={sdf_annot_cnt}/{len(sdf_jobs)}, timing_violations={sdf_tviol_tot}) in {elapsed_all:.1f}s!"
    )
    return 0 if all_passed else 1


if __name__ == "__main__":
    sys.exit(main())
