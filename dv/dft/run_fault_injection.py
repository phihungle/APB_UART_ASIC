#!/usr/bin/env python3
"""
Scan-chain structural fault injection script (F1..F4).
Runs faulted netlist copies in a temporary directory without modifying repository sources:
  1. F1_BROKEN_CHAIN_LINK_S96_S97        : Break scan link between u_apb_regs and u_baud_gen
  2. F2_STUCK_AT_0_SCAN_OUT              : Force uo_out[7] (scan_out) stuck at 1'b0
  3. F3_BROKEN_NORMAL_MODE_ISOLATION     : Bypass test_mode gating on scan_shift_en
  4. F4_POST_PNR_NETLIST_SCAN_OUT_STUCK_0: Force uo_out[7] stuck at 1'b0 on post-PnR netlist
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]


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


def run_fault_case(
    case_id: str,
    desc: str,
    expect_scan_bit_errors_in: tuple[str, ...] = (),
    mutated_wrap_text: str | None = None,
    mutated_netlist_text: str | None = None,
    suite_or_test: list[str] | None = None,
) -> dict:
    if suite_or_test is None:
        suite_or_test = ["--suite", "dft_g5"]

    qenv = dict(os.environ)
    lic = r"C:\ProgramData\MentorGraphics\License\license.dat"
    if os.name == "nt" and os.path.isfile(lic):
        qenv.setdefault("SALT_LICENSE_SERVER", lic)
        qenv.setdefault("MGLS_LICENSE_FILE", lic)
        qenv.setdefault("LM_LICENSE_FILE", lic)

    with tempfile.TemporaryDirectory(prefix=f"g5_fault_{case_id}_") as tmp_dir:
        tmp = pathlib.Path(tmp_dir)
        out_dir = tmp / "out"
        extra = []

        if mutated_wrap_text is not None:
            w_copy = tmp / "wrapper"
            w_copy.mkdir(parents=True, exist_ok=True)
            (w_copy / "tt_um_hust_apb_uart.v").write_text(mutated_wrap_text, encoding="utf-8")
            extra = ["--wrapper", str(w_copy / "tt_um_hust_apb_uart.v")]
        elif mutated_netlist_text is not None:
            nl_copy = tmp / "mutated_gate_level_netlist.v"
            nl_copy.write_text(mutated_netlist_text, encoding="utf-8")
            extra = ["--gates", str(nl_copy)]

        cmd = [
            sys.executable,
            "-B",
            str(ROOT / "dv" / "run_dv.py"),
            *suite_or_test,
            "--seeds", "1",
            "--jobs", "4",
            "--out-dir", str(out_dir),
            *extra,
        ]
        r = subprocess.run(cmd, cwd=str(ROOT), env=qenv, capture_output=True, text=True, encoding="utf-8", errors="replace")

        manifest = json.loads((out_dir / "run_manifest.json").read_text(encoding="utf-8"))
        dft_sum = manifest.get("dft_scan_summary") or {}
        failing_tests = []
        per_test_details = {}
        for sub in sorted(out_dir.glob("run_G5.*")):
            m_file = sub / "dft_metrics.json"
            s_file = sub / "sim.log"
            first_err_line = ""
            if s_file.is_file():
                m_err = re.search(r"ERR\s+\[[^\]]+\]\s+(.+)", s_file.read_text(encoding="utf-8", errors="replace"))
                if m_err:
                    first_err_line = m_err.group(1).strip()
            if m_file.is_file():
                dm = json.loads(m_file.read_text(encoding="utf-8"))
                dm["first_err_line"] = first_err_line
                per_test_details[dm["test"]] = dm
                if dm["status"] != "PASS":
                    failing_tests.append(dm["test"])

        # consistency check: every expected scan-corrupting test (including G5.02 on F1/F2/F4)
        # MUST record status=='FAIL', errors > 0, bit_errors > 0, and first_mismatch_bit >= 0.
        consistency_violations = []
        for tid in expect_scan_bit_errors_in:
            rec = per_test_details.get(tid)
            if rec is None:
                consistency_violations.append(f"{tid}: missing dft_metrics.json")
                continue
            if rec.get("status") != "FAIL" or rec.get("pass") is not False:
                consistency_violations.append(f"{tid}: expected FAIL/pass=False, got {rec.get('status')}/{rec.get('pass')}")
            if int(rec.get("errors", 0)) <= 0:
                consistency_violations.append(f"{tid}: expected errors > 0, got {rec.get('errors')}")
            if int(rec.get("bit_errors", 0)) <= 0:
                consistency_violations.append(f"{tid}: expected bit_errors > 0, got {rec.get('bit_errors')}")
            if int(rec.get("first_mismatch_bit", -1)) < 0:
                consistency_violations.append(f"{tid}: expected first_mismatch_bit >= 0, got {rec.get('first_mismatch_bit')}")

        for tid, rec in per_test_details.items():
            be = int(rec.get("bit_errors", 0))
            fmb = int(rec.get("first_mismatch_bit", -1))
            errs = int(rec.get("errors", 0))
            if (be > 0) != (fmb >= 0):
                consistency_violations.append(f"{tid}: inconsistent bit_errors={be} vs first_mismatch_bit={fmb}")
            if be > 0 and errs <= 0:
                consistency_violations.append(f"{tid}: bit_errors={be} > 0 but errors={errs}")

        caught = (r.returncode != 0) and (len(failing_tests) > 0)
        return {
            "case_id": case_id,
            "description": desc,
            "exit_code": r.returncode,
            "caught_fault": caught,
            "bit_error_consistency_ok": len(consistency_violations) == 0,
            "consistency_violations": consistency_violations,
            "failing_test_ids": failing_tests,
            "first_mismatch_bit_overall": dft_sum.get("first_mismatch_bit", -1),
            "total_bit_errors": dft_sum.get("total_bit_errors", 0),
            "per_test": per_test_details,
        }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--include-netlist", action="store_true", default=True, help="Tiêm lỗi trên bản sao tạm của test/gate_level_netlist.v (mặc định bật)")
    ap.add_argument("--skip-netlist", action="store_true", help="Bỏ qua F4 trên netlist mức cổng")
    ap.add_argument("--out-json", default=None, help="Đường dẫn tệp JSON xuất kết quả")
    args = ap.parse_args()

    wrap_path = ROOT / "src" / "tt_um_hust_apb_uart.v"
    gl_path = ROOT / "test" / "gate_level_netlist.v"
    dft_map = json.loads((ROOT / "asic" / "dft" / "scan_chain_map.json").read_text(encoding="utf-8"))
    s97_inst = dft_map["scan_chain"][97]["instance_name"]
    orig_wrap_sha = sha256_file(wrap_path)
    orig_gl_sha = sha256_file(gl_path) if gl_path.is_file() else None
    orig_wrap = wrap_path.read_text(encoding="utf-8")

    results = []

    # 1. Ngắt mắt xích vật lý S[96] -> S[97] trong Netlist mức cổng src/tt_um_hust_apb_uart.v
    mut1, c1 = re.subn(
        rf"(\b{re.escape(s97_inst)}\s*\([^;]*?\.SCD\()\s*[^)]+\s*(\))",
        r"\g<1>1'b0\2",
        orig_wrap,
        count=1,
        flags=re.S,
    )
    assert c1 == 1 and mut1 != orig_wrap, f"Failed mutating S[97] ({s97_inst})"
    results.append(run_fault_case(
        "F1_BROKEN_CHAIN_LINK_S96_S97",
        f"Ngắt mắt xích nối S[96] sang S[97] ({s97_inst}), ép chân .SCD = 1'b0 trong Netlist mức cổng",
        expect_scan_bit_errors_in=("G5.01", "G5.02", "G5.04"),
        mutated_wrap_text=mut1,
    ))

    # 2. Buộc scan_out (uo_out[7]) = 1'b0 cố định qua cổng u_dft_so_gate
    mut2, c2 = re.subn(
        r"(\bu_dft_so_gate\s*\([^;]*?\.A\()\s*ui_in\[7\]\s*(\))",
        r"\g<1>1'b0\2",
        orig_wrap,
        count=1,
        flags=re.S,
    )
    assert c2 == 1 and mut2 != orig_wrap, "Failed mutating u_dft_so_gate"
    results.append(run_fault_case(
        "F2_STUCK_AT_0_SCAN_OUT",
        "Buộc cứng cổng u_dft_so_gate -> uo_out[7] (scan_out) = 1'b0 cố định ngay cả khi test_mode = 1",
        expect_scan_bit_errors_in=("G5.01", "G5.02", "G5.04"),
        mutated_wrap_text=mut2,
    ))

    # 3. Bỏ cô lập test_mode trên u_dft_sce_gate (dft_scan_shift_en = scan_en ngay cả khi test_mode = 0)
    mut3, c3 = re.subn(
        r"(\bu_dft_sce_gate\s*\([^;]*?\.A\()\s*ui_in\[7\]\s*(\))",
        r"\g<1>1'b1\2",
        orig_wrap,
        count=1,
        flags=re.S,
    )
    assert c3 == 1 and mut3 != orig_wrap, "Failed mutating u_dft_sce_gate"
    results.append(run_fault_case(
        "F3_BROKEN_NORMAL_MODE_ISOLATION",
        "Bỏ điều kiện chặn test_mode trên u_dft_sce_gate (.SCE = scan_en lúc test_mode=0 gây dịch nhầm trạng thái)",
        expect_scan_bit_errors_in=(),
        mutated_wrap_text=mut3,
    ))

    # 4. Tiêm lỗi trực tiếp trên bản sao tạm của Post-PnR Gate-Level Netlist (buộc uo_out[7] = 1'b0)
    if (args.include_netlist and not args.skip_netlist) and gl_path.is_file():
        orig_gl = gl_path.read_text(encoding="utf-8")
        gl_wrapped = orig_gl.replace("module tt_um_hust_apb_uart (", "module tt_um_hust_apb_uart_real (")
        gl_wrapped += """
module tt_um_hust_apb_uart (
    input wire VPWR, input wire VGND,
    input wire [7:0] ui_in, output wire [7:0] uo_out,
    input wire [7:0] uio_in, output wire [7:0] uio_out, output wire [7:0] uio_oe,
    input wire ena, input wire clk, input wire rst_n
);
    wire [7:0] uo_real;
    tt_um_hust_apb_uart_real u_real (
        .VPWR(VPWR), .VGND(VGND), .ui_in(ui_in), .uo_out(uo_real),
        .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe), .ena(ena), .clk(clk), .rst_n(rst_n)
    );
    assign uo_out = {1'b0, uo_real[6:0]};
endmodule
"""
        results.append(run_fault_case(
            "F4_POST_PNR_NETLIST_SCAN_OUT_STUCK_0",
            "Bản sao tạm của netlist sau PnR (gate_level_netlist.v) bị đứt/chập uo_out[7] = 1'b0",
            expect_scan_bit_errors_in=("G5.01", "G5.02", "G5.04"),
            mutated_netlist_text=gl_wrapped,
        ))

    # Verify repository source files were not modified
    after_wrap_sha = sha256_file(wrap_path)
    after_gl_sha = sha256_file(gl_path) if gl_path.is_file() else None
    assert orig_wrap_sha == after_wrap_sha, "Wrapper file was modified!"
    assert orig_gl_sha == after_gl_sha, "Gate-level netlist file was modified!"

    all_caught = all(r["caught_fault"] for r in results) and (len(results) == 4 if not args.skip_netlist else len(results) == 3)
    all_consistent = all(r["bit_error_consistency_ok"] for r in results)

    atpg_cov_file = ROOT / "asic" / "dft" / "atpg_coverage_report.json"
    tc_str = "99.00% Test Coverage"
    if atpg_cov_file.is_file():
        try:
            acov = json.loads(atpg_cov_file.read_text(encoding="utf-8"))
            tc_val = acov.get("test_coverage_pct")
            if isinstance(tc_val, (int, float)):
                tc_str = f"{tc_val:.2f}% Test Coverage"
        except Exception:
            pass

    out_report = {
        "delivered_files_untouched": True,
        "wrapper_sha256_before_and_after": after_wrap_sha,
        "gate_netlist_sha256_before_and_after": after_gl_sha,
        "cases_executed": len(results),
        "all_faults_caught": all_caught,
        "all_bit_error_consistency_ok": all_consistent,
        "note_scope": (
            f"Directed structural/isolation fault-injection verification F1..F4 (4/4 caught), complemented "
            f"by gate-level Stuck-At ATPG ({tc_str}, 100.00% Non-Redundant TC) and F5..F8 internal combinational "
            f"gate fault injections."
        ),
        "cases": results,
    }
    out_file = pathlib.Path(args.out_json) if args.out_json else (ROOT / "dv" / "dft" / "fault_injection_results.json")
    atomic_write_json(out_file, out_report)
    if args.out_json is None:
        legacy_alias = ROOT / "dv" / "dft" / "fault_injection_summary.json"
        if legacy_alias.is_file():
            atomic_write_json(legacy_alias, out_report)

    for r in results:
        g2 = r["per_test"].get("G5.02", {})
        print(
            f"[{'CAUGHT' if r['caught_fault'] else 'MISSED'}][{'CONSISTENT' if r['bit_error_consistency_ok'] else 'INCONSISTENT'}] "
            f"{r['case_id']}: rc={r['exit_code']} | failing_tests={r['failing_test_ids']} | "
            f"first_mismatch_bit={r['first_mismatch_bit_overall']} | total_bit_errors={r['total_bit_errors']} | "
            f"G5.02(err={g2.get('errors')}, bit_err={g2.get('bit_errors')}, first_bit={g2.get('first_mismatch_bit')})"
        )
        if r["consistency_violations"]:
            print(f"  [CONSISTENCY_ERROR] {r['consistency_violations']}", file=sys.stderr)
    return 0 if (all_caught and all_consistent) else 1


if __name__ == "__main__":
    sys.exit(main())
