#!/usr/bin/env python3
"""Automated 15-mutant fault-injection runner for apb_uart."""
import argparse
import csv
import glob
import json
import os
import re
import shutil
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from run_dv import find_questa_bin, compile_work, run_one_sim_detailed


MUTANTS = [
    {
        "id": "M01",
        "spec": "4.3",
        "file": "baud_gen.v",
        "desc": "Bỏ phần tích luỹ phân số div_frac (ép carry = 0 -> sai số -3,12% ở 115200 baud)",
        "old": "wire             carry   = acc_sum[4];",
        "new": "wire             carry   = 1'b0;",
    },
    {
        "id": "M02",
        "spec": "4.5",
        "file": "apb_regs.v",
        "desc": "Đọc RXDATA quên xoá cờ overrun về 0",
        "old": "            frame_err_nxt  = 1'b0;\n            overrun_nxt    = 1'b0;",
        "new": "            frame_err_nxt  = 1'b0;\n            // MUTANT: khong xoa overrun_nxt",
    },
    {
        "id": "M03",
        "spec": "5.1",
        "file": "apb_regs.v",
        "desc": "Bỏ kiểm tra byte-lane pstrb[0] khi ghi TXDATA",
        "old": "if (sel_txdata && pstrb[0]) begin",
        "new": "if (sel_txdata) begin",
    },
    {
        "id": "M04",
        "spec": "5.2 (E1)",
        "file": "apb_regs.v",
        "desc": "Giải mã địa chỉ thiếu bit cao (chỉ so paddr[4:0] gây alias ở 0x020..0xFFC)",
        "old": "wire sel_txdata = (paddr == ADDR_TXDATA);",
        "new": "wire sel_txdata = (paddr[4:0] == ADDR_TXDATA[4:0]);",
    },
    {
        "id": "M05",
        "spec": "5.2 (E4)",
        "file": "apb_regs.v",
        "desc": "Lỗi E4 quên điều kiện rx_busy (cho phép đổi CFG/BAUD giữa khung đang nhận)",
        "old": "wire err_e4 = pwrite & (~tx_done | rx_busy) & (",
        "new": "wire err_e4 = pwrite & (~tx_done) & (",
    },
    {
        "id": "M06",
        "spec": "5.2 (E5)",
        "file": "apb_regs.v",
        "desc": "Lỗi E5 kiểm trên pwdata[11:0] thay vì baud_b0_zero & baud_b1_zero sau ghép pstrb (sai SI-03)",
        "old": "wire err_e5 = pwrite & sel_baud & baud_b0_zero & baud_b1_zero;",
        "new": "wire err_e5 = pwrite & sel_baud & (pwdata[11:0] == 12'd0);",
    },
    {
        "id": "M07",
        "spec": "6.1",
        "file": "uart_tx.v",
        "desc": "Tính parity TX trên cả 8 bit tx_data chưa che bit cao [7:N] cho khung 5/6/7-bit",
        "old": "wire       par_x   = ^dmasked;",
        "new": "wire       par_x   = ^tx_data;",
    },
    {
        "id": "M08",
        "spec": "6.1",
        "file": "uart_tx.v",
        "desc": "Đảo ngược cực tính parity chẵn và lẻ ở bộ phát TX",
        "old": "parity_bit <= parity_type ? par_x : ~par_x;",
        "new": "parity_bit <= parity_type ? ~par_x : par_x;",
    },
    {
        "id": "M09",
        "spec": "6.2",
        "file": "uart_rx.v",
        "desc": "Bộ thu bỏ qua kiểm tra stop bit thứ hai khi cấu hình 2 stop bit",
        "old": "if (stop_two_q && !second_stop) begin",
        "new": "if (1'b0 && stop_two_q && !second_stop) begin",
    },
    {
        "id": "M10",
        "spec": "6.2",
        "file": "uart_rx.v",
        "desc": "Bộ thu xác nhận Start bit quá sớm (tick 3 ~ 0,19 bit -> không lọc được nhiễu 0,30–0,39 bit)",
        "old": "if (tick_count == 4'd7) begin",
        "new": "if (tick_count == 4'd2) begin",
    },
    {
        "id": "M11",
        "spec": "6.2",
        "file": "apb_regs.v",
        "desc": "Khi overrun ghi đè ký tự mới lên RXDATA thay vì giữ nguyên ký tự đầu tiên",
        "old": "            end else begin\n                overrun_nxt    = 1'b1;",
        "new": "            end else begin\n                rxdata_nxt     = rx_in_data;\n                overrun_nxt    = 1'b1;",
    },
    {
        "id": "M12",
        "spec": "6.3",
        "file": "uart_tx.v",
        "desc": "Bộ phát bỏ qua CFG.tx_dis (vẫn phát khung khi tx_dis = 1)",
        "old": "if (start_tx && !tx_dis) begin",
        "new": "if (start_tx) begin",
    },
    {
        "id": "M13",
        "spec": "6.4",
        "file": "uart_rx.v",
        "desc": "Chân rts_n quên nối cờ CFG.rx_dis (chỉ phản ánh rx_done)",
        "old": "assign rts_n = rts_n_rst | rx_dis | rx_done;",
        "new": "assign rts_n = rts_n_rst | rx_done;",
    },
    {
        "id": "M14",
        "spec": "7",
        "file": "apb_regs.v",
        "desc": "Phương trình ngắt err_ie thiếu cờ overrun (chỉ gộp parity_err | frame_err)",
        "old": "wire err_any_nxt      = parity_err_nxt | frame_err_nxt | overrun_nxt;",
        "new": "wire err_any_nxt      = parity_err_nxt | frame_err_nxt;",
    },
    {
        "id": "M15",
        "spec": "5.2 (E1)",
        "file": "apb_regs.v",
        "desc": "Bộ giải mã riêng TXDATA bỏ sót duy nhất 1 bit địa chỉ paddr[10] (nhận nhầm 0x400 thành 0x000)",
        "old": "wire sel_txdata = (paddr == ADDR_TXDATA);",
        "new": "wire sel_txdata = ((paddr & 12'hBFF) == ADDR_TXDATA);",
    },
]


def clean_questa_utf8(s: str) -> str:
    for bad, good in [
        ("\ufffd?\ufffd? r\ufffd?ng", "độ rộng"),
        ("danh \ufffd?\ufffd?nh", "danh định"),
        ("danh \ufffd?\ufffdnh", "danh định"),
        ("l\ufffd?ch", "lệch"),
        ("\ufffd?ọc", "đọc"),
        ("\ufffd?ầu", "đầu"),
        ("v\ufffd?i", "với"),
    ]:
        s = s.replace(bad, good)
    return s


def extract_verified_assertion_or_sb_error(sim_log: str) -> str | None:
    """Chỉ chấp nhận lỗi khi trích xuất được dòng ERR của scoreboard hoặc vi phạm SVA thực tế."""
    em = re.search(r"ERR\s+(.+)", sim_log)
    if em:
        return clean_questa_utf8(em.group(1).strip())
    sva = re.search(r"(SVA\s+\w+[^\n]*|\*\* Error:.*Assertion[^\n]*)", sim_log)
    if sva:
        return clean_questa_utf8(sva.group(1).strip())
    return None


def run_control_baseline(tmp_root: str, rtl_src: str, dv_dir: str, qbin: str, tests: list[str], sim_timeout: float) -> dict:
    """Chạy mẫu gốc không đột biến cùng điều kiện để xác nhận môi trường mô phỏng và tập test lành mạnh."""
    cdir = os.path.join(tmp_root, "_CONTROL")
    os.makedirs(cdir, exist_ok=True)
    rtl_files = sorted(glob.glob(os.path.join(rtl_src, "*.v")))
    work_dir = os.path.join(cdir, "_work")
    t0 = time.time()
    rc, vlog_log = compile_work(qbin, dv_dir, work_dir, "files.f", rtl_files, cov=False)
    if rc != 0:
        return {
            "status": "COMPILE_ERROR",
            "failed_test": "-",
            "detail": vlog_log[:300],
            "passed_tests": [],
            "seconds": round(time.time() - t0, 2),
        }

    passed_tests = []
    for t in tests:
        rdir = os.path.join(cdir, f"run_{t}")
        info = run_one_sim_detailed(qbin, work_dir, rdir, t, seed=1, cov=False, timeout_sec=sim_timeout)
        if info["status"] != "PASS":
            return {
                "status": info["status"],  # INFRA_ERROR, TIMEOUT, or FAIL
                "failed_test": t,
                "detail": info["first_err"],
                "passed_tests": passed_tests,
                "seconds": round(time.time() - t0, 2),
            }
        passed_tests.append(t)

    return {
        "status": "PASS",
        "failed_test": "-",
        "detail": f"{len(passed_tests)}/{len(tests)} PASS",
        "passed_tests": passed_tests,
        "seconds": round(time.time() - t0, 2),
    }


def eval_mutant(
    m: dict,
    tmp_root: str,
    rtl_src: str,
    dv_dir: str,
    qbin: str,
    fast_first: list[str],
    control_info: dict,
    sim_timeout: float,
) -> dict:
    mid = m["id"]
    mdir = os.path.join(tmp_root, mid)
    m_rtl = os.path.join(mdir, "rtl")
    shutil.copytree(rtl_src, m_rtl)
    target_path = os.path.join(m_rtl, m["file"])
    src_txt = open(target_path, encoding="utf-8").read()
    if m["old"] not in src_txt:
        raise RuntimeError(f"Mutant {mid}: không tìm thấy đoạn mã gốc trong {m['file']}")
    mut_txt = src_txt.replace(m["old"], m["new"], 1)
    open(target_path, "w", encoding="utf-8", newline="\n").write(mut_txt)

    rtl_files = sorted(glob.glob(os.path.join(m_rtl, "*.v")))
    work_dir = os.path.join(mdir, "_work")
    t0 = time.time()
    rc, vlog_log = compile_work(qbin, dv_dir, work_dir, "files.f", rtl_files, cov=False)
    if rc != 0:
        elapsed = round(time.time() - t0, 2)
        print(f"{mid} [{m['spec']}]: COMPILE_ERROR\n{vlog_log[:300]}")
        return {
            "id": mid,
            "spec": m["spec"],
            "file": m["file"],
            "desc": m["desc"],
            "status": "COMPILE_ERROR",
            "killer": "-",
            "checks": 0,
            "errors": 0,
            "err_sample": vlog_log.strip()[:240],
            "control_status": control_info["status"],
            "seconds": elapsed,
        }

    # Nếu chính mẫu gốc CONTROL đã gặp lỗi hạ tầng / timeout / fail, không được phép chấm KILLED
    if control_info["status"] != "PASS":
        c_st = control_info["status"]
        mapped = c_st if c_st in ("INFRA_ERROR", "TIMEOUT", "COMPILE_ERROR") else "INFRA_ERROR"
        elapsed = round(time.time() - t0, 2)
        msg = f"Control baseline failed ({c_st} on {control_info['failed_test']}): {control_info['detail']}"
        print(f"{mid} | Spec {m['spec']:8s} | {mapped:13s} | killer=-      | {msg[:90]}")
        return {
            "id": mid,
            "spec": m["spec"],
            "file": m["file"],
            "desc": m["desc"],
            "status": mapped,
            "killer": "-",
            "checks": 0,
            "errors": 0,
            "err_sample": msg[:240],
            "control_status": c_st,
            "seconds": elapsed,
        }

    killer = None
    err_sample = ""
    hit_checks = 0
    hit_errors = 0
    final_status = "SURVIVED"
    n_run = 0

    for t in fast_first:
        n_run += 1
        rdir = os.path.join(mdir, f"run_{t}")
        info = run_one_sim_detailed(qbin, work_dir, rdir, t, seed=1, cov=False, timeout_sec=sim_timeout)
        st = info["status"]
        if st == "PASS":
            continue
        if st == "TIMEOUT":
            final_status = "TIMEOUT"
            err_sample = info["first_err"]
            break
        if st == "INFRA_ERROR":
            final_status = "INFRA_ERROR"
            err_sample = info["first_err"]
            break
        if st == "FAIL":
            sim_log = open(os.path.join(rdir, "sim.log"), encoding="utf-8", errors="replace").read()
            verified_msg = extract_verified_assertion_or_sb_error(sim_log)
            err_cnt = int(info["errors"]) if str(info["errors"]).isdigit() else 0
            chk_cnt = int(info["checks"]) if str(info["checks"]).isdigit() else 0
            if err_cnt > 0 and chk_cnt > 0 and verified_msg:
                final_status = "KILLED"
                killer = t
                hit_checks = chk_cnt
                hit_errors = err_cnt
                err_sample = verified_msg
            else:
                final_status = "INFRA_ERROR"
                err_sample = f"Unverified failure without scoreboard/SVA error on {t} (checks={info['checks']}, errors={info['errors']})"
            break

    elapsed = round(time.time() - t0, 2)
    print(
        f"{mid} | Spec {m['spec']:8s} | {final_status:13s} | killer={str(killer or '-'):6s} "
        f"({n_run:2d} tests, {elapsed:4.1f}s) | {err_sample[:80]}"
    )
    return {
        "id": mid,
        "spec": m["spec"],
        "file": m["file"],
        "desc": m["desc"],
        "status": final_status,
        "killer": killer or "-",
        "checks": hit_checks,
        "errors": hit_errors,
        "err_sample": err_sample,
        "control_status": control_info["status"],
        "seconds": elapsed,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sim-timeout", type=float, default=180.0, help="Giới hạn thời gian mỗi lượt vsim (giây)")
    ap.add_argument("--jobs", type=int, default=4, help="Số luồng đánh giá mutant song song")
    ap.add_argument("--keep-logs-dir", default=None, help="Thư mục lưu lại log lỗi đầu tiên nếu cần")
    args = ap.parse_args()

    dv_dir = os.path.dirname(os.path.abspath(__file__))
    rtl_src = os.path.abspath(os.path.join(dv_dir, "..", "rtl"))
    qbin = find_questa_bin()

    doi_file = os.path.join(dv_dir, "suites", "doi.txt")
    all_tests = [l.split()[0] for l in open(doi_file, encoding="utf-8") if l.strip() and not l.strip().startswith("#")]
    fast_first = [t for t in all_tests if t not in ("P7.1", "D3.02", "D4.02", "D4.03", "D7.01", "D7.02")] + [
        t for t in ("D3.02", "D4.02", "D4.03", "D7.01", "D7.02", "P7.1") if t in all_tests
    ]

    tmp_root = tempfile.mkdtemp(prefix=f"apb_uart_mut_p{os.getpid()}_")
    t_all = time.time()

    try:
        print(f"[CONTROL] Dang chay mau goc khong dot bien tren {len(fast_first)} bai test (timeout={args.sim_timeout}s)...")
        # Chạy nhanh kiểm chứng control trên test đầu + toàn bộ các test có thể làm killer (hoặc đủ fast_first)
        control_info = run_control_baseline(tmp_root, rtl_src, dv_dir, qbin, fast_first, args.sim_timeout)
        print(f"[CONTROL] Status={control_info['status']} ({control_info['detail']}) in {control_info['seconds']}s")

        with ThreadPoolExecutor(max_workers=args.jobs) as ex:
            results = list(
                ex.map(
                    lambda m: eval_mutant(m, tmp_root, rtl_src, dv_dir, qbin, fast_first, control_info, args.sim_timeout),
                    MUTANTS,
                )
            )

        if args.keep_logs_dir:
            os.makedirs(args.keep_logs_dir, exist_ok=True)
            for r in results:
                if r["status"] == "KILLED" and r["killer"] != "-":
                    src_log = os.path.join(tmp_root, r["id"], f"run_{r['killer']}", "sim.log")
                    if os.path.isfile(src_log):
                        shutil.copy2(src_log, os.path.join(args.keep_logs_dir, f"{r['id']}_{r['killer']}_sim.log"))
    finally:
        shutil.rmtree(tmp_root, ignore_errors=True)

    total = len(results)
    killed = sum(1 for r in results if r["status"] == "KILLED")
    survived = sum(1 for r in results if r["status"] == "SURVIVED")
    comp_err = sum(1 for r in results if r["status"] == "COMPILE_ERROR")
    infra_err = sum(1 for r in results if r["status"] == "INFRA_ERROR")
    timeouts = sum(1 for r in results if r["status"] == "TIMEOUT")
    valid_denom = killed + survived

    print(
        f"\n=== MUTATION SUMMARY: KILLED={killed}/{total} (valid={killed}/{valid_denom}) | "
        f"SURVIVED={survived} | COMPILE_ERROR={comp_err} | INFRA_ERROR={infra_err} | TIMEOUT={timeouts} "
        f"in {time.time()-t_all:.1f}s ==="
    )

    res_dir = os.path.join(dv_dir, "results")
    os.makedirs(res_dir, exist_ok=True)
    out_json = os.path.join(res_dir, "mutation_results.json")
    open(out_json, "w", encoding="utf-8", newline="\n").write(json.dumps(results, ensure_ascii=False, indent=2) + "\n")

    out_csv = os.path.join(res_dir, "mutation_results.csv")
    with open(out_csv, "w", encoding="utf-8", newline="\n") as cf:
        writer = csv.writer(cf)
        writer.writerow(["id", "spec", "file", "status", "killer", "checks", "errors", "seconds", "desc", "err_sample"])
        for r in results:
            writer.writerow([
                r["id"],
                r["spec"],
                r["file"],
                r["status"],
                r["killer"],
                r["checks"],
                r["errors"],
                r["seconds"],
                r["desc"],
                r["err_sample"],
            ])

    summary_json = os.path.join(res_dir, "mutation_summary.json")
    summary_obj = {
        "control": control_info,
        "total_mutants": total,
        "valid_evaluated_mutants": valid_denom,
        "killed": killed,
        "survived": survived,
        "compile_error": comp_err,
        "infra_error": infra_err,
        "timeout": timeouts,
        "ratio_str": f"{killed}/{total}",
    }
    open(summary_json, "w", encoding="utf-8", newline="\n").write(json.dumps(summary_obj, ensure_ascii=False, indent=2) + "\n")
    print("Saved:", out_json, "and", out_csv)

    if control_info["status"] != "PASS" or comp_err > 0 or infra_err > 0 or timeouts > 0:
        sys.exit(2)
    if survived > 0 or killed != total:
        sys.exit(1)
    sys.exit(0)


if __name__ == "__main__":
    main()
