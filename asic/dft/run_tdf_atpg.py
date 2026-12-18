#!/usr/bin/env python3
"""At-speed (25 MHz) transition delay fault (STR/STF) ATPG and 3-corner SDF replay."""
from __future__ import annotations

import argparse
import datetime
import hashlib
import json
import os
import pathlib
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "asic" / "dft"))
from run_atpg import (  # noqa: E402
    CELLS_V_PATH,
    DFT_MAP_PATH,
    MASK64,
    GateNetlistCircuit,
    Sky130CellLibrary,
    eval_tt_64,
    sha256_file,
    smt_expr_from_tt,
    start_yices_incremental,
)


def eval_good_64(ckt: GateNetlistCircuit, scan_words: list[int], pi_words: list[int]) -> list[int]:
    """Evaluate good circuit across 64 parallel bit-lanes, returning net_vals[net_id].
    pi_words[0..4] = ui_in[0..4], pi_words[5] = uio_in[0] (DC Pure-LOC ICG override @ test_mode=1, scan_en=0).
    """
    nv = [0] * len(ckt.net_list)
    for n, cv in ckt.const_nets.items():
        if n in ckt.net_id:
            nv[ckt.net_id[n]] = MASK64 if cv else 0
    for nm, val in (("clk", 0), ("rst_n", MASK64), ("ena", MASK64), ("ui_in[5]", 0), ("ui_in[6]", 0), ("ui_in[7]", MASK64)):
        if nm in ckt.net_id:
            nv[ckt.net_id[nm]] = val
    for i in range(5):
        nv[ckt.net_id[f"ui_in[{i}]"]] = pi_words[i]
    if "uio_in[0]" in ckt.net_id:
        nv[ckt.net_id["uio_in[0]"]] = pi_words[5] if len(pi_words) > 5 else 0
    for idx, sff in enumerate(ckt.ordered_scan_ffs):
        nv[ckt.net_id[sff["conns"]["Q"]]] = scan_words[idx]

    for _, is_buf, in_ids, out_specs in ckt.fast_ops:
        if is_buf:
            v = nv[in_ids[0]]
            nv[out_specs[0][0]] = v
        else:
            iw = [nv[i] for i in in_ids]
            for oid, tt in out_specs:
                nv[oid] = eval_tt_64(tt, iw)
    return nv


def eval_faulty_capture_64(
    ckt: GateNetlistCircuit,
    base_nv: list[int],
    f_gid: int,
    f_pin_pos: int,
    f_is_out: bool,
    f_net_id: int,
    f_sa: int,
) -> tuple[list[int], int]:
    """Evaluate faulty capture D-inputs (181 Scan-FF D pins only, captured at-speed on T_capture)."""
    forced = MASK64 if f_sa == 1 else 0
    cur_orig = base_nv[f_net_id]
    if f_is_out:
        active_mask = (cur_orig ^ forced) & MASK64
        if active_mask == 0:
            return [base_nv[oid] for oid in ckt.obs_scan_d_ids], 0
    else:
        active_mask = MASK64

    nv = list(base_nv)
    if f_is_out and f_gid < 0:
        nv[f_net_id] = forced

    start_idx = 0 if f_gid < 0 else f_gid
    for gid in range(start_idx, len(ckt.fast_ops)):
        _, is_buf, in_ids, out_specs = ckt.fast_ops[gid]
        if gid == f_gid:
            if f_is_out:
                for oid, tt in out_specs:
                    v = nv[in_ids[0]] if is_buf else eval_tt_64(tt, [nv[i] for i in in_ids])
                    nv[oid] = forced if oid == f_net_id else v
            else:
                iw = [forced if pos == f_pin_pos else nv[i] for pos, i in enumerate(in_ids)]
                if is_buf:
                    nv[out_specs[0][0]] = iw[0]
                else:
                    for oid, tt in out_specs:
                        nv[oid] = eval_tt_64(tt, iw)
        else:
            if is_buf:
                nv[out_specs[0][0]] = nv[in_ids[0]]
            else:
                iw = [nv[i] for i in in_ids]
                for oid, tt in out_specs:
                    nv[oid] = eval_tt_64(tt, iw)

    diff_mask = 0
    obs_d = []
    for oid in ckt.obs_scan_d_ids:
        fv = nv[oid]
        obs_d.append(fv)
        diff_mask |= (fv ^ base_nv[oid])
    return obs_d, (diff_mask & active_mask)


def build_tdf_fault_list(ckt: GateNetlistCircuit) -> tuple[list[dict], int]:
    """Build TDF universe (STR + STF) on all non-scan-control combinational/CDC pins."""
    sce_nets = set()
    for sff in ckt.ordered_scan_ffs:
        sce_nets.add(sff["conns"]["SCE"])
    # Exclude static-at-capture DFT & reset/clock buffer cones (ui_in[5..7], rst_n, ena, ICG GCLK CTS trunks, u_dft_sce_*, u_dft_rst_*, u_dft_so_*)
    static_capture_nets = (
        set(ckt.const_nets.keys())
        | {"clk", "rst_n", "ena", "ui_in[5]", "ui_in[6]", "ui_in[7]", "uio_in[0]"}
        | {icg["conns"]["GCLK"] for icg in ckt.icg_cells.values()}
        | {lkp["conns"]["Q"] for lkp in ckt.lockup_latches.values()}
    )
    for op in ckt.topo_ops:
        if op["inputs"] and all(op["conns"][p] in static_capture_nets for p in op["inputs"]):
            for out_p in op["outputs"]:
                static_capture_nets.add(op["conns"][out_p])
    dft_insts = {
        g["inst"] for g in ckt.comb_gates
        if g["inst"].startswith(("u_dft_sce_", "u_dft_rst_", "u_dft_so_", "u_dft_obs_", "u_dft_iso_", "u_dft_icg_sce_"))
    }
    faults: list[dict] = []
    di_shift_tdf = 181 * 4  # S[0..180] SCD & Q STR+STF verified directly by G5.01 0101/1010 at-speed shift

    for gid, op in enumerate(ckt.topo_ops):
        if op["inst"] in dft_insts or op["kind"] in ("assign", "icg_cap_mux"):
            continue
        # Output STR (sa=0) & STF (sa=1)
        for out_p in op["outputs"]:
            nid = ckt.net_id[op["conns"][out_p]]
            if op["conns"][out_p] in static_capture_nets:
                continue
            for sa, ttype in ((0, "STR"), (1, "STF")):
                faults.append({
                    "fid": len(faults),
                    "inst": op["inst"],
                    "pin": out_p,
                    "type": ttype,
                    "sa": sa,
                    "gid": gid,
                    "pin_pos": -1,
                    "is_out": True,
                    "net_id": nid,
                })
        # Input STR & STF for multi-input gates
        if len(op["inputs"]) > 1:
            for pos, in_p in enumerate(op["inputs"]):
                wn = op["conns"][in_p]
                if wn in static_capture_nets:
                    continue
                nid = ckt.net_id[wn]
                for sa, ttype in ((0, "STR"), (1, "STF")):
                    faults.append({
                        "fid": len(faults),
                        "inst": op["inst"],
                        "pin": in_p,
                        "type": ttype,
                        "sa": sa,
                        "gid": gid,
                        "pin_pos": pos,
                        "is_out": False,
                        "net_id": nid,
                    })
    return faults, di_shift_tdf


def solve_remaining_tdf_with_smt(
    ckt: GateNetlistCircuit, faults: list[dict], remaining: set[int], pure_loc_only: bool = False
) -> tuple[list[tuple[str, int, int, int]], int]:
    """Exact 2-Timeframe (Pure LOC when pure_loc_only=True, else LOS union LOC) incremental yices-smt2 solver."""
    if not remaining or not (shutil.which("yices-smt2") or shutil.which("docker")):
        return [], 0

    hdr: list[str] = ["(set-option :produce-models true)", "(set-logic QF_UF)"]
    for i in range(181):
        hdr.append(f"(declare-fun v1_{i} () Bool)")
    hdr.append("(declare-fun si () Bool)")
    hdr.append("(declare-fun is_loc () Bool)")
    if pure_loc_only:
        hdr.append("(assert is_loc)")
    for b in range(6):
        hdr.append(f"(declare-fun pi_{b} () Bool)")

    def emit_tf(prefix: str, state_exprs: list[str]) -> None:
        defined: set[int] = set()

        def dc(nid: int, val: bool) -> None:
            if nid not in defined:
                hdr.append(f"(define-fun {prefix}_{nid} () Bool {'true' if val else 'false'})")
                defined.add(nid)

        for n, v in ckt.const_nets.items():
            if n in ckt.net_id:
                dc(ckt.net_id[n], bool(v))
        dc(ckt.net_id["clk"], False)
        for icg in ckt.icg_cells.values():
            dc(ckt.net_id[icg["conns"]["GCLK"]], False)
        for lkp in ckt.lockup_latches.values():
            dc(ckt.net_id[lkp["conns"]["Q"]], False)
        dc(ckt.net_id["rst_n"], True)
        dc(ckt.net_id["ena"], True)
        dc(ckt.net_id["ui_in[5]"], False)
        dc(ckt.net_id["ui_in[6]"], False)
        dc(ckt.net_id["ui_in[7]"], True)
        if "uio_in[0]" in ckt.net_id:
            nid_u0 = ckt.net_id["uio_in[0]"]
            hdr.append(f"(define-fun {prefix}_{nid_u0} () Bool pi_5)")
            defined.add(nid_u0)
        for b in range(1, 8):
            dc(ckt.net_id[f"uio_in[{b}]"], False)
        for b in range(5):
            nid = ckt.net_id[f"ui_in[{b}]"]
            hdr.append(f"(define-fun {prefix}_{nid} () Bool pi_{b})")
            defined.add(nid)
        for idx, sff in enumerate(ckt.ordered_scan_ffs):
            nid = ckt.net_id[sff["conns"]["Q"]]
            hdr.append(f"(define-fun {prefix}_{nid} () Bool {state_exprs[idx]})")
            defined.add(nid)
        for _, is_buf, in_ids, out_specs in ckt.fast_ops:
            if is_buf:
                oid = out_specs[0][0]
                hdr.append(f"(define-fun {prefix}_{oid} () Bool {prefix}_{in_ids[0]})")
                defined.add(oid)
            else:
                in_syms = [f"{prefix}_{iid}" for iid in in_ids]
                for oid, tt in out_specs:
                    hdr.append(f"(define-fun {prefix}_{oid} () Bool {smt_expr_from_tt(tt, in_syms)})")
                    defined.add(oid)

    emit_tf("g1", [f"v1_{i}" for i in range(181)])
    v2_syms: list[str] = []
    for i in range(181):
        los_src = "si" if i == 0 else f"v1_{i - 1}"
        loc_src = f"g1_{ckt.obs_scan_d_ids[i]}"
        hdr.append(f"(define-fun v2_{i} () Bool (ite is_loc {loc_src} {los_src}))")
        v2_syms.append(f"v2_{i}")
    emit_tf("g2", v2_syms)

    var_list = " ".join(["is_loc", "si"] + [f"v1_{i}" for i in range(181)] + [f"pi_{b}" for b in range(6)])
    get_val_cmd = f"(get-value ({var_list}))\n"

    proc = start_yices_incremental()
    assert proc.stdin is not None and proc.stdout is not None

    def send_s(s: str) -> None:
        proc.stdin.write(s.encode("utf-8"))
        proc.stdin.flush()

    def read_l() -> str:
        ln = proc.stdout.readline()
        if not ln:
            err = proc.stderr.read().decode("utf-8", errors="replace") if proc.stderr else ""
            raise RuntimeError(f"yices-smt2 TDF terminated unexpectedly: {err}")
        return ln.decode("utf-8", errors="replace").strip()

    def read_sexpr() -> str:
        buf: list[str] = []
        depth, started = 0, False
        while True:
            ln = read_l()
            buf.append(ln)
            for ch in ln:
                if ch == "(":
                    depth += 1
                    started = True
                elif ch == ")":
                    depth -= 1
            if started and depth <= 0:
                break
        return " ".join(buf)

    send_s("\n".join(hdr) + "\n")
    found_vecs: list[tuple[str, int, int, int]] = []
    unsat_cnt = 0
    n_ops = len(ckt.fast_ops)

    try:
        for fid in sorted(list(remaining)):
            if fid not in remaining:
                continue
            f = faults[fid]
            nid = f["net_id"]
            sa_lit = "true" if f["sa"] == 1 else "false"
            trans_expr = f"(and (not g1_{nid}) g2_{nid})" if f["sa"] == 0 else f"(and g1_{nid} (not g2_{nid}))"

            overridden: dict[int, str] = {}
            dirty_gids: set[int] = set()
            mlines = ["(push 1)", f"(assert {trans_expr})"]

            if f["is_out"]:
                overridden[nid] = sa_lit
                for c_gid in ckt.net_consumers.get(nid, ()):
                    dirty_gids.add(c_gid)
            else:
                gid = f["gid"]
                _, is_buf, in_ids, out_specs = ckt.fast_ops[gid]
                in_syms = [f"g2_{iid}" for iid in in_ids]
                in_syms[f["pin_pos"]] = sa_lit
                for oid, tt in out_specs:
                    bsym = f"tb_{fid}_{gid}_{oid}"
                    expr = in_syms[0] if is_buf else smt_expr_from_tt(tt, in_syms)
                    mlines.append(f"(define-fun {bsym} () Bool {expr})")
                    overridden[oid] = bsym
                    for c_gid in ckt.net_consumers.get(oid, ()):
                        dirty_gids.add(c_gid)

            if dirty_gids:
                for gid in range(min(dirty_gids), n_ops):
                    if gid not in dirty_gids:
                        continue
                    _, is_buf, in_ids, out_specs = ckt.fast_ops[gid]
                    in_syms = [overridden.get(iid, f"g2_{iid}") for iid in in_ids]
                    for oid, tt in out_specs:
                        bsym = f"tb_{fid}_{gid}_{oid}"
                        expr = in_syms[0] if is_buf else smt_expr_from_tt(tt, in_syms)
                        mlines.append(f"(define-fun {bsym} () Bool {expr})")
                        overridden[oid] = bsym
                        for c_gid in ckt.net_consumers.get(oid, ()):
                            dirty_gids.add(c_gid)

            obs_diffs = [f"(distinct g2_{oid} {overridden[oid]})" for oid in ckt.obs_scan_d_ids if oid in overridden]
            if not obs_diffs:
                remaining.remove(fid)
                unsat_cnt += 1
                continue

            diff_expr = obs_diffs[0] if len(obs_diffs) == 1 else f"(or {' '.join(obs_diffs)})"
            mlines.append(f"(assert {diff_expr})")
            mlines.append("(check-sat)")
            send_s("\n".join(mlines) + "\n")

            res = read_l()
            if res == "sat":
                send_s(get_val_cmd)
                mstr = read_sexpr()
                send_s("(pop 1)\n")
                is_loc = bool(re.search(r"\(\s*is_loc\s+true\s*\)", mstr))
                si_b = 1 if re.search(r"\(\s*si\s+true\s*\)", mstr) else 0
                v1 = 0
                for m_v in re.finditer(r"\(\s*v1_(\d+)\s+true\s*\)", mstr):
                    v1 |= 1 << int(m_v.group(1))
                pi_v = 0
                for m_p in re.finditer(r"\(\s*pi_(\d+)\s+true\s*\)", mstr):
                    pi_v |= 1 << int(m_p.group(1))
                mode = "LOC" if is_loc else "LOS"
                found_vecs.append((mode, v1, 0 if is_loc else si_b, pi_v))

                # Fault-simulate this newly discovered SMT vector immediately to drop collateral faults
                v1_w = [1 if ((v1 >> i) & 1) else 0 for i in range(181)]
                pi_w = [1 if ((pi_v >> b) & 1) else 0 for b in range(6)]
                nv1_s = eval_good_64(ckt, v1_w, pi_w)
                if is_loc:
                    v2_w = [nv1_s[oid] & 1 for oid in ckt.obs_scan_d_ids]
                else:
                    v2_w = [si_b] + v1_w[:180]
                nv2_s = eval_good_64(ckt, v2_w, pi_w)
                for cfid in list(remaining):
                    cf = faults[cfid]
                    cnid = cf["net_id"]
                    tm = ((~nv1_s[cnid]) & nv2_s[cnid] & 1) if cf["sa"] == 0 else (nv1_s[cnid] & (~nv2_s[cnid]) & 1)
                    if not tm:
                        continue
                    _, pm = eval_faulty_capture_64(ckt, nv2_s, cf["gid"], cf["pin_pos"], cf["is_out"], cnid, cf["sa"])
                    if pm & 1:
                        remaining.remove(cfid)
            elif res == "unsat":
                send_s("(pop 1)\n")
                remaining.remove(fid)
                unsat_cnt += 1
            else:
                raise RuntimeError(f"Unexpected yices-smt2 response: {res}")
        send_s("(exit)\n")
    finally:
        proc.kill()
        proc.wait()

    return found_vecs, unsat_cnt


def run_tdf_atpg(nl_path: pathlib.Path) -> dict:
    t0 = time.time()
    lib = Sky130CellLibrary(CELLS_V_PATH)
    dft_map = json.loads(DFT_MAP_PATH.read_text(encoding="utf-8"))
    ckt = GateNetlistCircuit(nl_path, lib, dft_map)
    faults, di_shift_tdf = build_tdf_fault_list(ckt)

    rng = random.Random(20261129)
    atpg_sa_path = ROOT / "asic" / "dft" / "atpg_patterns.json"
    loc_seeds: list[tuple[str, int, int, int]] = []
    los_seeds: list[tuple[str, int, int, int]] = []

    if atpg_sa_path.is_file():
        sa_pats = json.loads(atpg_sa_path.read_text(encoding="utf-8")).get("patterns", [])
        for p in sa_pats:
            v_target = int(p.get("scan_in_hex_181b") or p["scan_in_hex"], 16)
            raw_pi = p.get("primary_ui_in_4_0", p.get("pi_ui_in_4_0", "0"))
            pi_v = int(raw_pi, 0) if isinstance(raw_pi, str) and raw_pi.startswith("0x") else (int(raw_pi, 2) if isinstance(raw_pi, str) else int(raw_pi))
            loc_seeds.append(("LOC", v_target, 0, pi_v))
            loc_seeds.append(("LOC", v_target, 0, pi_v | 0x20))  # uio_in[0]=1 DC Pure-LOC ICG override
            si_b = v_target & 1
            los_seeds.append(("LOS", v_target >> 1, si_b, pi_v))
            los_seeds.append(("LOS", v_target >> 1, si_b, pi_v | 0x20))
            los_seeds.append(("LOS", (v_target >> 1) | (1 << 180), si_b, pi_v | 0x20))

    for _ in range(384):
        rv = rng.getrandbits(181)
        pi_v = rng.getrandbits(6)
        loc_seeds.append(("LOC", rv, 0, pi_v))
        los_seeds.append(("LOS", rv, rng.getrandbits(1), pi_v))

    def _sim_batches(vec_list: list[tuple[str, int, int, int]], rem_set: set[int]) -> tuple[list[dict], int]:
        out_pats: list[dict] = []
        tot_det = 0
        for b_start in range(0, len(vec_list), 64):
            if not rem_set:
                break
            batch = vec_list[b_start : b_start + 64]
            nb = len(batch)
            lane_mask = (1 << nb) - 1
            v1_words = [0] * 181
            pi_words = [0] * 6
            si_word = 0
            is_loc_mask = 0
            for lane, (mode, v1, si_b, pi_v) in enumerate(batch):
                bit = 1 << lane
                if mode == "LOC":
                    is_loc_mask |= bit
                if si_b:
                    si_word |= bit
                for i in range(181):
                    if (v1 >> i) & 1:
                        v1_words[i] |= bit
                for j in range(6):
                    if (pi_v >> j) & 1:
                        pi_words[j] |= bit
            nv1 = eval_good_64(ckt, v1_words, pi_words)
            loc_d_words = [nv1[oid] for oid in ckt.obs_scan_d_ids]
            los_d_words = [si_word] + v1_words[:180]
            v2_words = [
                ((loc_d_words[i] & is_loc_mask) | (los_d_words[i] & (~is_loc_mask & lane_mask)))
                for i in range(181)
            ]
            nv2 = eval_good_64(ckt, v2_words, pi_words)
            lane_hits: list[list[int]] = [[] for _ in range(nb)]
            newly_det: list[int] = []
            for fid in list(rem_set):
                f = faults[fid]
                nid = f["net_id"]
                trans_mask = ((~nv1[nid]) & nv2[nid] & lane_mask) if f["sa"] == 0 else (nv1[nid] & (~nv2[nid]) & lane_mask)
                if not trans_mask:
                    continue
                _, prop_mask = eval_faulty_capture_64(ckt, nv2, f["gid"], f["pin_pos"], f["is_out"], nid, f["sa"])
                det_mask = trans_mask & prop_mask
                if det_mask:
                    newly_det.append(fid)
                    first_lane = (det_mask & -det_mask).bit_length() - 1
                    lane_hits[first_lane].append(fid)
            for fid in newly_det:
                rem_set.remove(fid)
            tot_det += len(newly_det)
            for lane in range(nb):
                if lane_hits[lane]:
                    mode, v1, si_b, pi_v = batch[lane]
                    exp_cap, v2_int = 0, 0
                    for i in range(181):
                        if (v2_words[i] >> lane) & 1:
                            v2_int |= 1 << i
                        if (nv2[ckt.obs_scan_d_ids[i]] >> lane) & 1:
                            exp_cap |= 1 << i
                    out_pats.append({
                        "mode": mode,
                        "v1_hex": f"0x{v1:046X}",
                        "v2_launch_hex": f"0x{v2_int:046X}",
                        "si_launch": si_b,
                        "pi_ui_in_4_0": f"{pi_v & 0x1F:05b}",
                        "loc_icg_uio0": (pi_v >> 5) & 1,
                        "expected_capture_hex": f"0x{exp_cap:046X}",
                        "detected_count": len(lane_hits[lane]),
                    })
        return out_pats, tot_det

    # Phase 1: Complete Wafer-ATE-Ready Pure-LOC (Broadside, ui_in[5]=0 steady) ATPG + Exact yices-smt2 Prover
    rem_loc = set(range(len(faults)))
    loc_pats_seed, _ = _sim_batches(loc_seeds, rem_loc)
    rem_loc_before_smt = set(rem_loc)
    loc_smt_vecs, au_loc_unsat = solve_remaining_tdf_with_smt(ckt, faults, rem_loc, pure_loc_only=True)
    loc_pats_smt, loc_smt_det = _sim_batches(loc_smt_vecs, rem_loc_before_smt) if loc_smt_vecs else ([], 0)
    assert len(rem_loc) == 0, f"Expected ND_loc == 0 after exact Pure-LOC SMT, got {len(rem_loc)}"

    pure_loc_patterns = loc_pats_seed + loc_pats_smt
    det_comb_loc = len(faults) - au_loc_unsat
    tot_tdf = len(faults) + di_shift_tdf
    det_tot_loc = det_comb_loc + di_shift_tdf
    loc_tc_pct = round(100.0 * det_tot_loc / tot_tdf, 2)
    loc_non_red_tot = tot_tdf - au_loc_unsat
    loc_non_red_pct = round(100.0 * det_tot_loc / loc_non_red_tot, 2) if loc_non_red_tot > 0 else 100.0
    loc_eff_pct = round(100.0 * (det_tot_loc + au_loc_unsat) / tot_tdf, 2)

    # Phase 2: Supplemental LOS Exact 2-Timeframe ATPG on the AU_loc subset (for Hybrid LOS U LOC ceiling)
    detected_by_loc = {fid for fid in range(len(faults))} - rem_loc_before_smt if not loc_smt_vecs else (
        set(range(len(faults))) - {fid for fid in rem_loc_before_smt}
    )
    # Recompute exact set of faults NOT detected by pure_loc_patterns:
    rem_after_loc = set(range(len(faults)))
    _, _ = _sim_batches(
        [(p["mode"], int(p["v1_hex"], 16), p["si_launch"], int(p["pi_ui_in_4_0"], 2) | (int(p.get("loc_icg_uio0", 0)) << 5)) for p in pure_loc_patterns],
        rem_after_loc,
    )
    assert len(rem_after_loc) == au_loc_unsat, f"Pure-LOC accounting mismatch: {len(rem_after_loc)} vs {au_loc_unsat}"

    remaining = set(rem_after_loc)
    los_pats_seed, _ = _sim_batches(los_seeds, remaining)
    unsim_before_smt = set(remaining)
    smt_vecs, au_tdf_unsat = solve_remaining_tdf_with_smt(ckt, faults, remaining, pure_loc_only=False)
    los_pats_smt, smt_los_det = _sim_batches(smt_vecs, unsim_before_smt) if smt_vecs else ([], 0)
    assert len(remaining) == 0, f"Expected ND == 0 after exact LOS U LOC SMT, got {len(remaining)}"

    selected_patterns = pure_loc_patterns + los_pats_seed + los_pats_smt
    smt_detected_total = loc_smt_det + smt_los_det

    det_comb = len(faults) - au_tdf_unsat
    det_tot = det_comb + di_shift_tdf
    tc_pct = round(100.0 * det_tot / tot_tdf, 2)
    non_red_tot = tot_tdf - au_tdf_unsat
    non_red_tc_pct = round(100.0 * det_tot / non_red_tot, 2) if non_red_tot > 0 else 100.0
    eff_pct = round(100.0 * (det_tot + au_tdf_unsat) / tot_tdf, 2)
    los_cnt = sum(1 for p in selected_patterns if p["mode"] == "LOS")
    loc_cnt = sum(1 for p in selected_patterns if p["mode"] == "LOC")

    rep = {
        "netlist": nl_path.relative_to(ROOT).as_posix(),
        "netlist_sha256": sha256_file(nl_path),
        "generated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "at_speed_clock_mhz": 25.0,
        "at_speed_period_ns": 40.0,
        "total_tdf_faults": tot_tdf,
        "combinational_tdf_targets": len(faults),
        "scan_chain_shift_di_tdf": di_shift_tdf,
        "pure_loc_wafer_ate": {
            "protocol": "Broadside Launch-on-Capture (ui_in[5]=0 steady across T_launch & T_capture; 0 fast scan_en toggles)",
            "total_tdf_faults": tot_tdf,
            "detected_tdf_faults": det_tot_loc,
            "detected_combinational_tdf": det_comb_loc,
            "scan_chain_shift_di_tdf": di_shift_tdf,
            "smt_2timeframe_loc_sat_detected": loc_smt_det,
            "AU_2timeframe_loc_proved_unsat": au_loc_unsat,
            "ND_loc_aborted": 0,
            "pure_loc_test_coverage_pct": loc_tc_pct,
            "pure_loc_non_redundant_coverage_pct": loc_non_red_pct,
            "pure_loc_atpg_efficiency_pct": loc_eff_pct,
            "pure_loc_pattern_count": len(pure_loc_patterns),
        },
        "detected_tdf_faults": det_tot,
        "detected_combinational_tdf": det_comb,
        "smt_2timeframe_sat_detected": smt_detected_total,
        "AU_2timeframe_proved_unsat": au_tdf_unsat,
        "ND_aborted_unclassified": len(remaining),
        "untested_structural_sequential_constraints": au_tdf_unsat + len(remaining),
        "transition_test_coverage_pct": tc_pct,
        "non_redundant_tdf_coverage_pct": non_red_tc_pct,
        "tdf_atpg_efficiency_pct": eff_pct,
        "pattern_count": len(selected_patterns),
        "los_pattern_count": los_cnt,
        "loc_pattern_count": loc_cnt,
        "elapsed_sec": round(time.time() - t0, 2),
        "patterns": selected_patterns,
    }
    return rep


def replay_loc_at_speed_sdf_questa(rep: dict) -> dict:
    """
    Replay LOC (Launch-on-Capture Broadside) At-Speed (40.0 ns = 25.0 MHz) patterns on QuestaSim
    with real post-PnR SDF backannotation across nom_tt_025C_1v80, max_ss_100C_1v60, min_ff_n40C_1v95!
    Note: LOC requires zero fast scan_en switching — T_launch -> T_capture is a pure 40.0 ns functional
    at-speed clock cycle on the routed silicon netlist!
    """
    loc_pats = [p for p in rep["patterns"] if p["mode"] == "LOC"]
    qbin = pathlib.Path(r"C:\questasim64_2024.1\win64")
    if not (qbin / "vsim.exe").is_file():
        return {"skipped": True, "reason": "QuestaSim not found"}

    dft_map = json.loads(DFT_MAP_PATH.read_text(encoding="utf-8"))
    meta_insts = [c["instance_name"] for c in dft_map["cdc_excluded_ffs"] if c["is_meta_q"]]

    sdf_root = ROOT / "asic/pnr/runs/hust_g7/final/sdf"
    if not sdf_root.is_dir():
        sdf_root = ROOT / "asic/pnr/sdf"
    corners = [
        ("sdf_nom_tt_025C_1v80", "-sdfmax", sdf_root / "nom_tt_025C_1v80/tt_um_hust_apb_uart__nom_tt_025C_1v80.sdf"),
        ("sdf_max_ss_100C_1v60", "-sdfmax", sdf_root / "max_ss_100C_1v60/tt_um_hust_apb_uart__max_ss_100C_1v60.sdf"),
        ("sdf_min_ff_n40C_1v95", "-sdfmin", sdf_root / "min_ff_n40C_1v95/tt_um_hust_apb_uart__min_ff_n40C_1v95.sdf"),
    ]

    vec_lines = []
    for p in loc_pats:
        v1_h = p["v1_hex"][2:]
        exp_h = p["expected_capture_hex"][2:]
        pi_b = p["pi_ui_in_4_0"]
        u0_b = int(p.get("loc_icg_uio0", 0))
        vec_lines.append(f"{v1_h} {pi_b} {u0_b} {exp_h}")

    tb_sv = """`timescale 1ns/1ps
module tb_tdf_loc_at_speed;
    logic [7:0] ui_in, uio_in;
    wire  [7:0] uo_out, uio_out, uio_oe;
    logic       ena, clk, rst_n;
    supply1 VPWR;
    supply0 VGND;

    tt_um_hust_apb_uart dut (
        .VPWR(VPWR), .VGND(VGND),
        .ui_in(ui_in), .uo_out(uo_out),
        .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe),
        .ena(ena), .clk(clk), .rst_n(rst_n)
    );

    // Exact 25.0 MHz (40.0 ns period) continuous at-speed clock
    initial clk = 1'b0;
    always #20.0 clk = ~clk;

    integer fd, rc, pat_idx, bit_idx, err_cnt, bits_chk;
    reg [180:0] v1_vec, exp_vec, got_vec;
    reg [4:0]   pi_vec;
    reg         u0_bit;

    initial begin
        err_cnt = 0;
        bits_chk = 0;
        pat_idx = 0;
        ena = 1'b1;
        uio_in = 8'h00;
        ui_in = 8'b101_00001;
        rst_n = 1'b0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        fd = $fopen("loc_vectors.txt", "r");
        if (fd == 0) begin
            $display("FATAL: missing loc_vectors.txt");
            $finish(2);
        end

        while (!$feof(fd)) begin
            rc = $fscanf(fd, "%h %b %b %h\\n", v1_vec, pi_vec, u0_bit, exp_vec);
            if (rc == 4) begin
                // 1. Shift in 181-bit V1 state (test_mode=1, scan_en=1), holding PI & DC uio_in[0] steady
                for (bit_idx = 180; bit_idx >= 0; bit_idx = bit_idx - 1) begin
                    @(negedge clk);
                    ui_in[7]   = 1'b1;
                    ui_in[6]   = v1_vec[bit_idx];
                    ui_in[5]   = 1'b1;
                    ui_in[4:0] = pi_vec;
                    uio_in     = {7'd0, u0_bit};
                    @(posedge clk);
                end
                // 2. Switch to Pure-LOC Broadside capture (test_mode=1, scan_en=0, uio_in[0]=u0_bit DC steady):
                //    - dft_scan_shift_en = 0 -> all 181 Scan FFs capture functional D, u_dft_iso_* transparent
                //    - dft_icg_sce = u0_bit (DC steady across both T_launch & T_capture -> 0 fast pad toggles)
                @(negedge clk);
                ui_in[7]   = 1'b1;
                ui_in[6]   = 1'b0;
                ui_in[5]   = 1'b0;
                ui_in[4:0] = pi_vec;
                uio_in     = {7'd0, u0_bit};
                @(posedge clk); // T_launch!
                @(posedge clk); // T_capture (exact 40.0 ns at-speed functional cycle)!

                // 3. Unload & verify 181-bit captured response
                for (bit_idx = 180; bit_idx >= 0; bit_idx = bit_idx - 1) begin
                    @(negedge clk);
                    ui_in[7]   = 1'b1;
                    ui_in[6]   = 1'b0;
                    ui_in[5]   = 1'b1;
                    ui_in[4:0] = pi_vec;
                    #5.0;
                    got_vec[bit_idx] = uo_out[7];
                    bits_chk = bits_chk + 1;
                    if (uo_out[7] !== exp_vec[bit_idx]) begin
                        err_cnt = err_cnt + 1;
                        if (err_cnt <= 5)
                            $display("ERR pat=%0d bit=%0d exp=%b got=%b", pat_idx, bit_idx, exp_vec[bit_idx], uo_out[7]);
                    end
                    @(posedge clk);
                end
                pat_idx = pat_idx + 1;
            end
        end
        $fclose(fd);
        $display("AT_SPEED_LOC_SUMMARY patterns=%0d bits_checked=%0d errors=%0d", pat_idx, bits_chk, err_cnt);
        $finish;
    end
endmodule
"""
    qenv = {**os.environ, "LC_ALL": "C"}
    lic = r"C:\ProgramData\MentorGraphics\License\license.dat"
    if os.path.isfile(lic):
        qenv.setdefault("SALT_LICENSE_SERVER", lic)
        qenv.setdefault("MGLS_LICENSE_FILE", lic)
        qenv.setdefault("LM_LICENSE_FILE", lic)

    corner_results = []
    with tempfile.TemporaryDirectory(prefix="tdf_loc_sdf_") as td:
        w = pathlib.Path(td)
        (w / "tb_tdf_loc_at_speed.sv").write_text(tb_sv, encoding="utf-8")
        (w / "loc_vectors.txt").write_text("\n".join(vec_lines) + "\n", encoding="utf-8")

        prim_v = ROOT / "asic/gls/sky130_cells/primitives.v"
        cells_v = ROOT / "asic/gls/sky130_cells/sky130_fd_sc_hd.v"
        def_w = ROOT / "asic/gls/default_wire.v"
        pnl_v = ROOT / "test/gate_level_netlist.v"

        subprocess.run(
            [
                str(qbin / "vlog.exe"), "-quiet", "-suppress", "2892", "-work", str(w / "work"),
                "+define+GL_TEST", "+define+USE_POWER_PINS", "+define+SIM",
                str(prim_v), str(def_w), str(cells_v), str(def_w), str(pnl_v),
            ],
            cwd=str(w), env=qenv, check=True,
        )
        subprocess.run(
            [str(qbin / "vlog.exe"), "-sv", "-quiet", "-work", str(w / "work"), "tb_tdf_loc_at_speed.sv"],
            cwd=str(w), env=qenv, check=True,
        )
        subprocess.run(
            [str(qbin / "vopt.exe"), "-quiet", "+acc", "-suppress", "2685,2718", "-work", str(w / "work"), "tb_tdf_loc_at_speed", "-o", "tb_opt"],
            cwd=str(w), env=qenv, check=True,
        )
        subprocess.run([str(qbin / "vmap.exe"), "work", str(w / "work")], cwd=str(w), env=qenv, check=True, capture_output=True)

        tcheck_off = "".join(f"quietly tcheck_set /tb_tdf_loc_at_speed/dut/{m} off; " for m in meta_insts)

        for cname, sdf_flag, sdf_p in corners:
            t_c = time.time()
            shutil.copy2(sdf_p, w / "dut.sdf")
            r = subprocess.run(
                [
                    str(qbin / "vsim.exe"), "-c", "-quiet", "-suppress", "2685,2718,3819,16066",
                    "-lib", "work", "tb_opt", sdf_flag, "/tb_tdf_loc_at_speed/dut=dut.sdf",
                    "-do", f"onfinish stop; {tcheck_off}run -all; quit -code 0",
                ],
                cwd=str(w), env=qenv, capture_output=True, text=True,
            )
            dt = round(time.time() - t_c, 2)
            m = re.search(r"AT_SPEED_LOC_SUMMARY patterns=(\d+) bits_checked=(\d+) errors=(\d+)", r.stdout)
            if not m or int(m.group(3)) != 0:
                raise RuntimeError(f"At-Speed LOC SDF replay failed on {cname}:\n{r.stdout[-1500:]}\n{r.stderr[-1500:]}")
            rec = {
                "corner": cname,
                "sdf_flag": sdf_flag,
                "patterns_replayed": int(m.group(1)),
                "bits_checked": int(m.group(2)),
                "bit_errors": int(m.group(3)),
                "elapsed_sec": dt,
                "status": "PASS",
            }
            corner_results.append(rec)
            print(f"  [AT-SPEED 25MHz SDF PASS] {cname:22s} | LOC patterns={rec['patterns_replayed']} | bits={rec['bits_checked']:,} | err=0 | {dt:.2f}s")

    return {
        "all_passed": True,
        "at_speed_clock_period_ns": 40.0,
        "loc_patterns_per_corner": len(loc_pats),
        "total_bits_verified_3corners": sum(x["bits_checked"] for x in corner_results),
        "total_bit_errors": 0,
        "corners": corner_results,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--replay-sdf", action="store_true", help="Replay LOC at-speed patterns across 3 post-PnR SDF corners")
    ap.add_argument("--replay-sdf-only", action="store_true", help="Replay existing tdf_atpg_report.json LOC patterns on QuestaSim")
    args = ap.parse_args()

    out_json = ROOT / "asic/dft/tdf_atpg_report.json"
    pnl_path = ROOT / "test/gate_level_netlist.v"
    if args.replay_sdf_only:
        rep = json.loads(out_json.read_text(encoding="utf-8"))
        rep["questa_at_speed_3corner_sdf_replay"] = replay_loc_at_speed_sdf_questa(rep)
        out_json.write_text(json.dumps(rep, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        return 0

    print("======================================================================")
    print(f"[At-Speed TDF ATPG] Running 25 MHz Transition Delay Fault (STR/STF) Analysis on {pnl_path.name}")
    print("======================================================================")
    rep = run_tdf_atpg(pnl_path)
    print(
        f"[OK] TDF Coverage: {rep['transition_test_coverage_pct']}% | Non-Redundant TDF: {rep['non_redundant_tdf_coverage_pct']}% | "
        f"Efficiency: {rep['tdf_atpg_efficiency_pct']}% ({rep['detected_tdf_faults']}/{rep['total_tdf_faults']} STR+STF, "
        f"AU_unsat={rep['AU_2timeframe_proved_unsat']}, ND={rep['ND_aborted_unclassified']}) | "
        f"Patterns: {rep['pattern_count']} (LOS={rep['los_pattern_count']}, LOC={rep['loc_pattern_count']}) in {rep['elapsed_sec']}s"
    )

    if args.replay_sdf:
        rep["questa_at_speed_3corner_sdf_replay"] = replay_loc_at_speed_sdf_questa(rep)

    out_json.write_text(json.dumps(rep, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
