#!/usr/bin/env python3
"""Post-PnR gate-level and 3-corner SDF QuestaSim replay for compacted stuck-at ATPG vectors."""
from __future__ import annotations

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
import time

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "dv"))
from run_dv import find_questa_bin, verify_sdf_ff_annotation  # noqa: E402


def sha256_file(p: pathlib.Path) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(65536), b""):
            h.update(b)
    return h.hexdigest()


def write_vector_txt(pat_json_path: pathlib.Path, dst_txt: pathlib.Path) -> int:
    data = json.loads(pat_json_path.read_text(encoding="utf-8"))
    pats = data["patterns"]
    lines = [str(len(pats))]
    for p in pats:
        s_in = p["scan_in_hex_181b"].replace("0x", "").replace("0X", "")
        ui5 = p["primary_ui_in_4_0"].replace("0x", "").replace("0X", "")
        exp_s = p["expected_capture_scan_hex_181b"].replace("0x", "").replace("0X", "")
        exp_po = p["expected_uo_out_6_0"].replace("0x", "").replace("0X", "")
        lines.append(f"{s_in} {ui5} {exp_s} {exp_po}")
    dst_txt.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return len(pats)


def run_questa_replay_case(
    qbin: str,
    label: str,
    netlist_path: pathlib.Path,
    vec_txt_path: pathlib.Path,
    sdf_path: pathlib.Path | None = None,
) -> dict:
    qenv = {**os.environ, "LC_ALL": "C"}
    lic = r"C:\ProgramData\MentorGraphics\License\license.dat"
    if os.name == "nt" and os.path.isfile(lic):
        qenv.setdefault("SALT_LICENSE_SERVER", lic)
        qenv.setdefault("MGLS_LICENSE_FILE", lic)
        qenv.setdefault("LM_LICENSE_FILE", lic)

    vlib_exe = os.path.join(qbin, "vlib.exe" if os.name == "nt" else "vlib")
    vlog_exe = os.path.join(qbin, "vlog.exe" if os.name == "nt" else "vlog")
    vopt_exe = os.path.join(qbin, "vopt.exe" if os.name == "nt" else "vopt")
    vsim_exe = os.path.join(qbin, "vsim.exe" if os.name == "nt" else "vsim")

    prim_v = ROOT / "asic" / "gls" / "sky130_cells" / "primitives.v"
    cells_v = ROOT / "asic" / "gls" / "sky130_cells" / "sky130_fd_sc_hd.v"
    def_wire_v = ROOT / "asic" / "gls" / "default_wire.v"
    tb_sv = ROOT / "asic" / "dft" / "tb_atpg_replay.sv"

    with tempfile.TemporaryDirectory(prefix=f"atpg_replay_{label}_") as tmp_s:
        tmp = pathlib.Path(tmp_s)
        shutil.copy2(vec_txt_path, tmp / "atpg_vectors.txt")

        r0 = subprocess.run([vlib_exe, "work"], cwd=str(tmp), capture_output=True, text=True, env=qenv)
        if r0.returncode != 0:
            raise RuntimeError(f"[{label}] vlib failed: {r0.stdout}\n{r0.stderr}")

        defs = ["+define+GL_TEST", "+define+USE_POWER_PINS", "+define+SIM"]
        if sdf_path is None:
            defs.extend(["+define+FUNCTIONAL", "+define+UNIT_DELAY=#1"])

        r1 = subprocess.run(
            [
                vlog_exe, "-quiet", "-suppress", "2892", "-work", "work",
                *defs, str(prim_v), str(def_wire_v), str(cells_v), str(def_wire_v), str(netlist_path),
            ],
            cwd=str(tmp), capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
        )
        if r1.returncode != 0:
            raise RuntimeError(f"[{label}] vlog cells/netlist failed:\n{r1.stdout}\n{r1.stderr}")

        r2 = subprocess.run(
            [vlog_exe, "-sv", "-quiet", "-work", "work", *defs, str(tb_sv)],
            cwd=str(tmp), capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv,
        )
        if r2.returncode != 0:
            raise RuntimeError(f"[{label}] vlog tb failed:\n{r2.stdout}\n{r2.stderr}")

        vopt_cmd = [vopt_exe, "-quiet", "-suppress", "2685,2718"]
        if sdf_path is not None:
            vopt_cmd.append("+acc")
        vopt_cmd.extend(["-work", "work", "tb_atpg_replay", "-o", "tb_atpg_replay_opt"])
        ro = subprocess.run(vopt_cmd, cwd=str(tmp), capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv)
        if ro.returncode != 0:
            raise RuntimeError(f"[{label}] vopt failed:\n{ro.stdout}\n{ro.stderr}")

        extra_vsim: list[str] = []
        do_prefix = ""
        if sdf_path is not None:
            shutil.copy2(sdf_path, tmp / "dut.sdf")
            sdf_audit = verify_sdf_ff_annotation(str(netlist_path), str(sdf_path))
            if not sdf_audit["ok"]:
                raise RuntimeError(f"[{label}] SDF FF annotation audit failed: {sdf_audit['errors']}")
            meta_insts = [m["instance"] for m in sdf_audit["cdc_tcheck_off_meta_ffs"]]
            sdf_flag = "-sdfmin" if "min_" in sdf_path.name else "-sdfmax"
            extra_vsim = ["-suppress", "3819,16066", sdf_flag, "/tb_atpg_replay/dut=dut.sdf"]
            do_prefix = "".join(f"quietly tcheck_set /tb_atpg_replay/dut/{inst} off; " for inst in meta_insts)

        do_cmd = (
            f"onfinish stop; {do_prefix}run -all; "
            "set fp [open sim.status r]; set rc [string trim [read $fp]]; close $fp; quit -code $rc"
        )
        quiet_args = [] if sdf_path is not None else ["-quiet"]
        has_obs = 1 if ("u_dft_obs_xor_" in netlist_path.read_text(encoding="utf-8", errors="replace")) else 0
        vsim_cmd = [
            vsim_exe, "-c", *quiet_args, "-suppress", "2685,2718",
            "-lib", "work", "tb_atpg_replay_opt", "+ATPG_VEC_FILE=atpg_vectors.txt", f"+OBS_XOR_CAPTURE={has_obs}",
            *extra_vsim, "-do", do_cmd,
        ]

        t0 = time.time()
        rs = subprocess.run(
            vsim_cmd, cwd=str(tmp), capture_output=True, text=True, encoding="utf-8", errors="replace", env=qenv, timeout=180,
        )
        dt = time.time() - t0
        sim_log = (rs.stdout or "") + (rs.stderr or "")

        metrics_p = tmp / "atpg_replay_metrics.json"
        if not metrics_p.is_file():
            raise RuntimeError(f"[{label}] Missing atpg_replay_metrics.json! vsim rc={rs.returncode}\n{sim_log[-1500:]}")
        metrics = json.loads(metrics_p.read_text(encoding="utf-8"))

        sdf_ok = True
        if sdf_path is not None:
            has_done = "SDF Backannotation Successfully Completed" in sim_log
            has_sdf_err = bool(re.search(r"SDF\s+Error|\*\* Error:.*sdf", sim_log, re.I))
            sdf_ok = has_done and (not has_sdf_err)

        return {
            "label": label,
            "vsim_rc": rs.returncode,
            "elapsed_sec": round(dt, 2),
            "sdf_file": sdf_path.relative_to(ROOT).as_posix() if sdf_path else None,
            "sdf_backannotated_clean": sdf_ok if sdf_path else None,
            "metrics": metrics,
        }


def pick_4_internal_comb_fault_targets(nl_text: str, dft_map: dict) -> list[dict]:
    """
    Deterministically select 4 internal combinational logic gates (excluding buffers/inverters/ties/FFs/DFT gates)
    whose outputs directly drive a Scan-FF .D input in 4 distinct modules:
      F5 -> u_spi2apb
      F6 -> u_apb_regs
      F7 -> u_baud_gen
      F8 -> u_uart_tx / u_uart_rx
    """
    # Map net -> (module, rtl_signal, scan_index) for Scan-FF .D nets
    inst_re = re.compile(r"\b(sky130_fd_sc_hd__\w+)\s+(\\?\S+)\s*\(([^;]*?)\)\s*;", re.S)
    scan_meta_by_inst = {e["instance_name"]: e for e in dft_map["scan_chain"]}

    d_net_to_scan: dict[str, dict] = {}
    comb_drivers: list[tuple[str, str, str, str, int, int]] = []

    for m in inst_re.finditer(nl_text):
        ctype = m.group(1)
        iname = m.group(2).strip().lstrip("\\")
        body = m.group(3)
        conns = {}
        for pm in re.finditer(r"\.(\w+)\s*\(\s*([^)]*?)\s*\)", body):
            pin, net = pm.group(1), pm.group(2).strip().lstrip("\\").strip()
            conns[pin] = net

        if iname in scan_meta_by_inst and "D" in conns:
            d_net_to_scan[conns["D"]] = scan_meta_by_inst[iname]
        elif (
            not any(k in ctype for k in ("df", "dlclkp", "conb", "decap", "tap", "fill", "diode", "buf", "inv", "dly"))
            and "dft_" not in iname
        ):
            out_pin = "X" if "X" in conns else ("Y" if "Y" in conns else None)
            if out_pin:
                comb_drivers.append((ctype, iname, out_pin, conns[out_pin], m.start(), m.end()))

    wanted_mods = [
        ("F5_INTERNAL_COMB_SPI2APB_SA0", "u_spi2apb", "1'b0"),
        ("F6_INTERNAL_COMB_APB_REGS_SA1", "u_apb_regs", "1'b1"),
        ("F7_INTERNAL_COMB_BAUD_GEN_SA1", "u_baud_gen", "1'b1"),
        ("F8_INTERNAL_COMB_UART_CORE_SA0", "u_uart_rx", "1'b0"),
    ]

    chosen: list[dict] = []
    for case_id, mod_name, stuck_lit in wanted_mods:
        found = None
        for ctype, iname, opin, onet, s_pos, e_pos in comb_drivers:
            meta = d_net_to_scan.get(onet)
            if meta and meta["module"] == mod_name:
                found = {
                    "case_id": case_id,
                    "module": mod_name,
                    "gate_instance": iname,
                    "gate_type": ctype,
                    "out_pin": opin,
                    "driven_net": onet,
                    "feeds_scan_signal": meta["rtl_signal"],
                    "feeds_scan_index": meta["scan_index"],
                    "stuck_at": stuck_lit,
                    "span": (s_pos, e_pos),
                }
                break
        if found is None:
            raise RuntimeError(f"Could not find multi-input combinational driver for {mod_name}")
        chosen.append(found)

    return chosen


def mutate_comb_gate_output_stuck(nl_text: str, target: dict) -> str:
    s_pos, e_pos = target["span"]
    inst_str = nl_text[s_pos:e_pos]
    opin = target["out_pin"]
    onet = target["driven_net"]
    # Disconnect gate output pin from driven_net and tie driven_net to stuck_at constant
    new_inst, cnt = re.subn(
        rf"(\.{re.escape(opin)}\s*\()\s*\\?{re.escape(onet)}\s*(\))",
        r"\1\2",
        inst_str,
        count=1,
    )
    assert cnt == 1, f"Failed disconnecting .{opin} on {target['gate_instance']}"
    tie_stmt = f"\n  assign \\{onet} = {target['stuck_at']} ;\n"
    return nl_text[:s_pos] + new_inst + tie_stmt + nl_text[e_pos:]


def main() -> int:
    qbin = find_questa_bin()
    if not qbin:
        print("[ERROR] QuestaSim not found!", file=sys.stderr)
        return 1

    gl_path = ROOT / "test" / "gate_level_netlist.v"
    pat_json = ROOT / "asic" / "dft" / "atpg_patterns.json"
    dft_map_p = ROOT / "asic" / "dft" / "scan_chain_map.json"
    sdf_dir = ROOT / "asic" / "pnr" / "runs" / "hust_g7" / "final" / "sdf"

    orig_gl_sha = sha256_file(gl_path)
    dft_map = json.loads(dft_map_p.read_text(encoding="utf-8"))

    corners = [
        ("func_unit_delay", None),
        ("sdf_nom_tt_025C_1v80", sdf_dir / "nom_tt_025C_1v80" / "tt_um_hust_apb_uart__nom_tt_025C_1v80.sdf"),
        ("sdf_max_ss_100C_1v60", sdf_dir / "max_ss_100C_1v60" / "tt_um_hust_apb_uart__max_ss_100C_1v60.sdf"),
        ("sdf_min_ff_n40C_1v95", sdf_dir / "min_ff_n40C_1v95" / "tt_um_hust_apb_uart__min_ff_n40C_1v95.sdf"),
    ]

    print("======================================================================")
    print("[ATPG Silicon Replay] QuestaSim Post-PnR Gate-Level + 3-Corner SDF Signoff")
    print("======================================================================")

    with tempfile.TemporaryDirectory(prefix="atpg_vec_stage_") as vec_tmp:
        vec_txt = pathlib.Path(vec_tmp) / "atpg_vectors.txt"
        n_pats = write_vector_txt(pat_json, vec_txt)
        print(f"  Loaded {n_pats} compacted ATPG vectors ({n_pats * 189:,} bit assertions per corner)")

        golden_runs: list[dict] = []
        for label, sdf_p in corners:
            res = run_questa_replay_case(qbin, label, gl_path, vec_txt, sdf_path=sdf_p)
            golden_runs.append(res)
            m = res["metrics"]
            ok = (
                res["vsim_rc"] == 0
                and m["status"] == "PASS"
                and m["total_errors"] == 0
                and (res["sdf_backannotated_clean"] in (True, None))
            )
            print(
                f"  [{'PASS' if ok else 'FAIL'}] {label:24s} | patterns={m['patterns_replayed']} | "
                f"bits_checked={m['total_bits_compared']:,} | errors={m['total_errors']} | dt={res['elapsed_sec']:.2f}s"
            )
            if not ok:
                print(f"[FAIL] Golden ATPG replay failed on {label}!", file=sys.stderr)
                return 1

        print("----------------------------------------------------------------------")
        print("[Fault Injection F5..F8] Internal Combinational Logic Gate Defects in %TEMP%")
        print("----------------------------------------------------------------------")
        orig_nl_text = gl_path.read_text(encoding="utf-8")
        comb_targets = pick_4_internal_comb_fault_targets(orig_nl_text, dft_map)
        fault_runs: list[dict] = []

        for tgt in comb_targets:
            mut_text = mutate_comb_gate_output_stuck(orig_nl_text, tgt)
            with tempfile.NamedTemporaryFile(
                mode="w", suffix=".v", prefix=f"{tgt['case_id']}_", encoding="utf-8", delete=False
            ) as mf:
                mf.write(mut_text)
                mut_path = pathlib.Path(mf.name)
            try:
                fres = run_questa_replay_case(qbin, tgt["case_id"], mut_path, vec_txt, sdf_path=None)
            finally:
                try:
                    mut_path.unlink()
                except OSError:
                    pass

            fm = fres["metrics"]
            caught = (fres["vsim_rc"] != 0) and (fm["status"] == "FAIL") and (fm["total_errors"] > 0)
            print(
                f"  [{'CAUGHT' if caught else 'MISSED'}] {tgt['case_id']:34s} | {tgt['gate_type']} {tgt['gate_instance']}.{tgt['out_pin']}={tgt['stuck_at']} "
                f"(-> {tgt['feeds_scan_signal']}) | first_fail_pat={fm['first_failed_pattern']} bit=S[{fm['first_failed_bit']}] | "
                f"bit_errors={fm['total_errors']}"
            )
            fault_runs.append({
                "case_id": tgt["case_id"],
                "module": tgt["module"],
                "gate_instance": tgt["gate_instance"],
                "gate_type": tgt["gate_type"],
                "out_pin": tgt["out_pin"],
                "stuck_at": tgt["stuck_at"],
                "feeds_scan_signal": tgt["feeds_scan_signal"],
                "feeds_scan_index": tgt["feeds_scan_index"],
                "caught_by_atpg_replay": caught,
                "first_failed_pattern": fm["first_failed_pattern"],
                "first_failed_bit": fm["first_failed_bit"],
                "total_bit_errors": fm["total_errors"],
            })
            if not caught:
                print(f"[FAIL] Internal combinational fault {tgt['case_id']} was NOT caught!", file=sys.stderr)
                return 1

    after_gl_sha = sha256_file(gl_path)
    assert after_gl_sha == orig_gl_sha, "Post-PnR gate_level_netlist.v was modified!"

    out_summary = {
        "generated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "netlist_evaluated": "test/gate_level_netlist.v",
        "netlist_sha256": orig_gl_sha,
        "atpg_patterns_sha256": sha256_file(pat_json),
        "patterns_per_corner": n_pats,
        "total_golden_corners_passed": len(golden_runs),
        "total_golden_bits_verified": sum(r["metrics"]["total_bits_compared"] for r in golden_runs),
        "golden_corner_runs": golden_runs,
        "internal_comb_fault_injections_caught": f"{len(fault_runs)}/{len(fault_runs)}",
        "internal_comb_fault_runs": fault_runs,
        "deliverables_untouched_verified": True,
        "all_passed": True,
    }
    out_path = ROOT / "asic" / "dft" / "atpg_questa_replay_summary.json"
    out_path.write_text(json.dumps(out_summary, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print("======================================================================")
    print(
        f"[OK] ATPG QuestaSim Signoff Complete: 4/4 corners PASS ({out_summary['total_golden_bits_verified']:,} bits verified, 0 errors) "
        f"& 4/4 internal combinational faults (F5..F8) CAUGHT!"
    )
    print("======================================================================")
    return 0


if __name__ == "__main__":
    sys.exit(main())
