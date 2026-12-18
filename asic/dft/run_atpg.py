#!/usr/bin/env python3
"""Pin-level stuck-at (SA0/SA1) ATPG, 64-bit parallel fault simulator, and yices-smt2 redundancy prover."""
from __future__ import annotations

import argparse
import collections
import datetime
import hashlib
import json
import pathlib
import random
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
CELLS_V_PATH = ROOT / "asic" / "gls" / "sky130_cells" / "sky130_fd_sc_hd.v"
DFT_MAP_PATH = ROOT / "asic" / "dft" / "scan_chain_map.json"
MASK64 = (1 << 64) - 1

POWER_PINS = {"VPWR", "VGND", "VPB", "VNB", "KAPWR"}


def sha256_file(p: pathlib.Path) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


class Sky130CellLibrary:
    """Builds exact truth tables for Sky130 combinational cells directly from sky130_fd_sc_hd.v."""

    def __init__(self, cells_v_path: pathlib.Path) -> None:
        self.raw_v = cells_v_path.read_text(encoding="utf-8", errors="ignore")
        self.mod_bodies: dict[str, str] = {}
        for m in re.finditer(r"\bmodule\s+(sky130_fd_sc_hd__\w+)\b(.*?)\bendmodule\b", self.raw_v, re.S):
            self.mod_bodies[m.group(1)] = m.group(2)
        self.cache: dict[str, dict] = {}

    def get_comb_model(self, cell_type: str) -> dict:
        if cell_type in self.cache:
            return self.cache[cell_type]
        if cell_type not in self.mod_bodies:
            raise RuntimeError(f"Cell type {cell_type} not found in {CELLS_V_PATH}")

        body = re.sub(r"//.*", "", self.mod_bodies[cell_type])
        body = re.sub(r"/\*.*?\*/", "", body, flags=re.S)

        inputs: list[str] = []
        outputs: list[str] = []
        for m in re.finditer(r"\b(input|output)\b([^;]+);", body):
            pdir = m.group(1)
            names = [
                tok.strip()
                for tok in re.sub(r"\b(?:wire|reg|supply0|supply1)\b", "", m.group(2)).split(",")
                if tok.strip()
            ]
            for n in names:
                if n in POWER_PINS:
                    continue
                if pdir == "input" and n not in inputs:
                    inputs.append(n)
                elif pdir == "output" and n not in outputs:
                    outputs.append(n)

        prims: list[tuple[str, str, list[str]]] = []
        prim_re = re.compile(
            r"\b(not|buf|and|nand|or|nor|xor|xnor"
            r"|sky130_fd_sc_hd__udp_mux_2to1_N"
            r"|sky130_fd_sc_hd__udp_mux_2to1"
            r"|sky130_fd_sc_hd__udp_mux_4to2"
            r"|sky130_fd_sc_hd__udp_pwrgood\S*)"
            r"(?:\s+`\w+)?"
            r"\s+\w+\s*\(([^;]+?)\)\s*;",
            re.S,
        )
        for pm in prim_re.finditer(body):
            gtype = pm.group(1)
            args = [a.strip() for a in pm.group(2).split(",") if a.strip()]
            prims.append((gtype, args[0], args[1:]))

        if cell_type.startswith("sky130_fd_sc_hd__conb_"):
            model = {"inputs": [], "outputs": outputs, "is_const": True}
            self.cache[cell_type] = model
            return model

        k = len(inputs)
        if k > 8:
            raise RuntimeError(f"Unexpectedly wide combinational cell {cell_type}: inputs={inputs}")

        tt: dict[str, list[int]] = {o: [0] * (1 << k) for o in outputs}
        for mask in range(1 << k):
            vals: dict[str, int] = {"VPWR": 1, "VGND": 0, "VPB": 1, "VNB": 0, "1'b0": 0, "1'b1": 1}
            for idx, inp in enumerate(inputs):
                vals[inp] = (mask >> idx) & 1

            for _ in range(len(prims) + 2):
                changed = False
                for gtype, out_w, in_ws in prims:
                    if any(w not in vals for w in in_ws):
                        continue
                    iv = [vals[w] for w in in_ws]
                    if gtype == "not":
                        ov = 1 - iv[0]
                    elif gtype == "buf" or gtype.startswith("sky130_fd_sc_hd__udp_pwrgood"):
                        ov = iv[0]
                    elif gtype == "and":
                        ov = 1 if all(iv) else 0
                    elif gtype == "nand":
                        ov = 0 if all(iv) else 1
                    elif gtype == "or":
                        ov = 1 if any(iv) else 0
                    elif gtype == "nor":
                        ov = 0 if any(iv) else 1
                    elif gtype == "xor":
                        ov = 0
                        for x in iv:
                            ov ^= x
                    elif gtype == "xnor":
                        ov = 1
                        for x in iv:
                            ov ^= x
                    elif gtype == "sky130_fd_sc_hd__udp_mux_2to1":
                        ov = iv[1] if iv[2] == 1 else iv[0]
                    elif gtype == "sky130_fd_sc_hd__udp_mux_2to1_N":
                        ov = 1 - (iv[1] if iv[2] == 1 else iv[0])
                    elif gtype == "sky130_fd_sc_hd__udp_mux_4to2":
                        sel = (iv[5] << 1) | iv[4]
                        ov = iv[sel]
                    else:
                        raise RuntimeError(f"Unsupported primitive {gtype} in {cell_type}")
                    if vals.get(out_w) != ov:
                        vals[out_w] = ov
                        changed = True
                if not changed:
                    break

            for o in outputs:
                if o not in vals:
                    raise RuntimeError(f"Output {o} unresolved in {cell_type} (vals={vals})")
                tt[o][mask] = vals[o]

        model = {"inputs": inputs, "outputs": outputs, "is_const": False, "truth_tables": tt}
        self.cache[cell_type] = model
        return model


def eval_tt_64(tt_list: list[int], in_words: list[int]) -> int:
    """Evaluate k-input truth table across 64 parallel bit-lanes simultaneously."""
    k = len(in_words)
    if k == 0:
        return MASK64 if tt_list[0] else 0
    if k == 1:
        a0 = in_words[0]
        res = 0
        if tt_list[0]:
            res |= (~a0) & MASK64
        if tt_list[1]:
            res |= a0
        return res

    def rec(bit_idx: int, offset: int) -> int:
        if bit_idx == 0:
            v0, v1 = tt_list[offset], tt_list[offset + 1]
            if v0 == v1:
                return MASK64 if v0 else 0
            w0 = in_words[0]
            return w0 if v1 else ((~w0) & MASK64)
        lo = rec(bit_idx - 1, offset)
        hi = rec(bit_idx - 1, offset + (1 << bit_idx))
        if lo == hi:
            return lo
        wb = in_words[bit_idx]
        return (lo & ((~wb) & MASK64)) | (hi & wb)

    return rec(k - 1, 0)


def smt_expr_from_tt(tt_list: list[int], in_syms: list[str]) -> str:
    """Build exact, minimal SMT-LIB2 Boolean expression for any k-input truth table."""
    k = len(in_syms)
    n_rows = 1 << k
    ones = [m for m, v in enumerate(tt_list) if v == 1]
    if not ones:
        return "false"
    if len(ones) == n_rows:
        return "true"
    zeros = [m for m, v in enumerate(tt_list) if v == 0]

    if len(ones) <= len(zeros):
        # Sum of minterms (DNF)
        cubes: list[str] = []
        for m in ones:
            lits = [in_syms[i] if ((m >> i) & 1) else f"(not {in_syms[i]})" for i in range(k)]
            cubes.append(lits[0] if len(lits) == 1 else f"(and {' '.join(lits)})")
        return cubes[0] if len(cubes) == 1 else f"(or {' '.join(cubes)})"
    else:
        # Product of maxterms (CNF)
        clauses: list[str] = []
        for m in zeros:
            lits = [f"(not {in_syms[i]})" if ((m >> i) & 1) else in_syms[i] for i in range(k)]
            clauses.append(lits[0] if len(lits) == 1 else f"(or {' '.join(lits)})")
        return clauses[0] if len(clauses) == 1 else f"(and {' '.join(clauses)})"


class GateNetlistCircuit:
    """Topological 64-bit parallel simulator & SMT miter builder for a mapped sky130_fd_sc_hd netlist."""

    def __init__(self, nl_path: pathlib.Path, lib: Sky130CellLibrary, dft_map: dict) -> None:
        self.nl_path = nl_path
        self.lib = lib
        self.dft_map = dft_map
        self._parse_netlist()

    def _parse_netlist(self) -> None:
        txt = self.nl_path.read_text(encoding="utf-8")
        txt = re.sub(r"//.*", "", txt)
        txt = re.sub(r"/\*.*?\*/", "", txt, flags=re.S)

        def _expand_assign_side(expr: str) -> list[str]:
            expr = expr.strip()
            parts = [p.strip() for p in expr[1:-1].split(",") if p.strip()] if (expr.startswith("{") and expr.endswith("}")) else [expr]
            res: list[str] = []
            for p in parts:
                pc = p.lstrip("\\").strip()
                mr = re.fullmatch(r"(\S+)\[(\d+):(\d+)\]", pc)
                if mr:
                    base, hi, lo = mr.group(1), int(mr.group(2)), int(mr.group(3))
                    st = -1 if hi >= lo else 1
                    for b in range(hi, lo + st, st):
                        res.append(f"{base}[{b}]")
                elif pc in ("ui_in", "uo_out", "uio_in", "uio_out", "uio_oe"):
                    for b in range(7, -1, -1):
                        res.append(f"{pc}[{b}]")
                else:
                    res.append(pc)
            return res

        self.assigns: list[tuple[str, str]] = []
        for m in re.finditer(r"\bassign\s+([^=;]+?)\s*=\s*([^;]+?)\s*;", txt):
            l_bits = _expand_assign_side(m.group(1))
            r_bits = _expand_assign_side(m.group(2))
            for lb, rb in zip(l_bits, r_bits):
                if lb not in POWER_PINS and rb not in POWER_PINS:
                    self.assigns.append((lb, rb))

        inst_re = re.compile(r"\b(sky130_fd_sc_hd__\w+)\s+(\\?\S+)\s*\(([^;]*?)\)\s*;", re.S)
        self.comb_gates: list[dict] = []
        self.icg_cells: dict[str, dict] = {}
        self.lockup_latches: dict[str, dict] = {}
        self.scan_ffs: dict[str, dict] = {}
        self.cdc_ffs: dict[str, dict] = {}
        self.const_nets: dict[str, int] = {"1'b0": 0, "1'b1": 1}

        for m in inst_re.finditer(txt):
            ctype = m.group(1)
            iname = m.group(2).strip().lstrip("\\")
            body = m.group(3)
            if any(
                ctype.startswith(p)
                for p in (
                    "sky130_fd_sc_hd__decap",
                    "sky130_fd_sc_hd__tap",
                    "sky130_fd_sc_hd__fill",
                    "sky130_fd_sc_hd__diode",
                )
            ):
                continue

            conns: dict[str, str] = {}
            for pm in re.finditer(r"\.(\w+)\s*\(\s*([^)]*?)\s*\)", body):
                pin, net = pm.group(1), pm.group(2).strip()
                if pin in POWER_PINS or not net:
                    continue
                if net.startswith("\\"):
                    net = net[1:].strip()
                conns[pin] = net

            if ctype.startswith("sky130_fd_sc_hd__conb_"):
                if "HI" in conns:
                    self.const_nets[conns["HI"]] = 1
                if "LO" in conns:
                    self.const_nets[conns["LO"]] = 0
                continue

            if ctype in (
                "sky130_fd_sc_hd__sdfrtp_1", "sky130_fd_sc_hd__sdfrtp_2", "sky130_fd_sc_hd__sdfrtp_4",
                "sky130_fd_sc_hd__sdfstp_1", "sky130_fd_sc_hd__sdfstp_2", "sky130_fd_sc_hd__sdfstp_4",
            ):
                self.scan_ffs[iname] = {"inst": iname, "ctype": ctype, "conns": conns}
            elif ctype in (
                "sky130_fd_sc_hd__dfrtp_1", "sky130_fd_sc_hd__dfrtp_2", "sky130_fd_sc_hd__dfrtp_4",
                "sky130_fd_sc_hd__dfstp_1", "sky130_fd_sc_hd__dfstp_2", "sky130_fd_sc_hd__dfstp_4",
            ):
                self.cdc_ffs[iname] = {"inst": iname, "ctype": ctype, "conns": conns}
            elif ctype.startswith("sky130_fd_sc_hd__sdlclkp_"):
                self.icg_cells[iname] = {"inst": iname, "ctype": ctype, "conns": conns}
            elif ctype.startswith("sky130_fd_sc_hd__dlxtn_"):
                self.lockup_latches[iname] = {"inst": iname, "ctype": ctype, "conns": conns}
            else:
                model = self.lib.get_comb_model(ctype)
                self.comb_gates.append({
                    "inst": iname,
                    "ctype": ctype,
                    "conns": conns,
                    "model": model,
                })

        map_entries = self.dft_map["scan_chain"]
        assert len(self.scan_ffs) == 181, f"Expected 181 scan FFs (sdfrtp/sdfstp), found {len(self.scan_ffs)}"
        assert len(self.cdc_ffs) == 10, f"Expected 10 CDC FFs (dfrtp/dfstp), found {len(self.cdc_ffs)}"

        self.ordered_scan_ffs: list[dict] = []
        for entry in map_entries:
            inst = entry["instance_name"]
            if inst not in self.scan_ffs:
                raise RuntimeError(f"Scan FF instance {inst} missing in {self.nl_path}")
            self.ordered_scan_ffs.append({**self.scan_ffs[inst], "meta": entry})

        # Trace CDC stages & CTS clock buffers (including clkbuf/clkinv trees)
        net_driver_buf: dict[str, str] = {}
        clk_driver_buf: dict[str, str] = {}
        for dst, src in self.assigns:
            net_driver_buf[dst.lstrip("\\")] = src.lstrip("\\")
            clk_driver_buf[dst.lstrip("\\")] = src.lstrip("\\")
        for g in self.comb_gates:
            if g["ctype"].startswith(("sky130_fd_sc_hd__buf_", "sky130_fd_sc_hd__clkbuf_", "sky130_fd_sc_hd__dly")):
                if "X" in g["conns"] and "A" in g["conns"]:
                    net_driver_buf[g["conns"]["X"]] = g["conns"]["A"]
                    clk_driver_buf[g["conns"]["X"]] = g["conns"]["A"]
            elif g["ctype"].startswith(("sky130_fd_sc_hd__clkinv_", "sky130_fd_sc_hd__inv_")):
                if "Y" in g["conns"] and "A" in g["conns"]:
                    clk_driver_buf[g["conns"]["Y"]] = g["conns"]["A"]

        def trace_root(net_name: str) -> str:
            cur = net_name
            seen = set()
            while cur in net_driver_buf and cur not in seen:
                seen.add(cur)
                cur = net_driver_buf[cur]
            return cur

        def trace_clk_root(net_name: str) -> str:
            cur = net_name
            seen = set()
            while cur in clk_driver_buf and cur not in seen:
                seen.add(cur)
                cur = clk_driver_buf[cur]
            return cur

        gclk_to_icg = {icg["conns"]["GCLK"]: inm for inm, icg in self.icg_cells.items()}
        for sff in self.ordered_scan_ffs:
            c_root = trace_clk_root(sff["conns"]["CLK"])
            sff["icg_inst"] = gclk_to_icg.get(c_root)

        meta_q_to_ui: dict[str, int] = {}
        for cdc in self.cdc_ffs.values():
            d_root = trace_root(cdc["conns"]["D"])
            m_ui = re.fullmatch(r"ui_in\[(\d+)\]", d_root)
            if m_ui:
                ui_idx = int(m_ui.group(1))
                cdc["ui_idx"] = ui_idx
                cdc["stage"] = 1
                meta_q_to_ui[trace_root(cdc["conns"]["Q"])] = ui_idx
                meta_q_to_ui[cdc["conns"]["Q"]] = ui_idx
        for cdc in self.cdc_ffs.values():
            if "ui_idx" not in cdc:
                d_root = trace_root(cdc["conns"]["D"])
                ui_idx = meta_q_to_ui.get(d_root, meta_q_to_ui.get(cdc["conns"]["D"], -1))
                if ui_idx < 0:
                    raise RuntimeError(f"Could not trace CDC 2nd-stage FF {cdc['inst']} back to ui_in[0..4]")
                cdc["ui_idx"] = ui_idx
                cdc["stage"] = 2

        self._toposort_comb()

    def _toposort_comb(self) -> None:
        ready_nets: set[str] = set(self.const_nets.keys())
        ready_nets.update({"clk", "rst_n", "ena"})
        for icg in self.icg_cells.values():
            ready_nets.add(icg["conns"]["GCLK"])
        for lkp in self.lockup_latches.values():
            ready_nets.add(lkp["conns"]["Q"])
        for i in range(8):
            ready_nets.add(f"ui_in[{i}]")
            ready_nets.add(f"uio_in[{i}]")
        for sff in self.ordered_scan_ffs:
            ready_nets.add(sff["conns"]["Q"])

        # Represent assigns, combinational gates, AND steady-PI 2-cycle CDC synchronizer FFs in one unified DAG
        # Because ui_in[4:0] is held steady for >= 2 shift clocks before capture, stage-1 meta_q latches D->Q
        # at T-2 and stage-2 sync_out latches D->Q at T-1, propagating any IO-buffer or CDC-FF stuck-at fault
        # directly into the combinational core at capture T0
        all_ops: list[dict] = []
        for idx, (dst, src) in enumerate(self.assigns):
            d_clean = dst.lstrip("\\")
            s_clean = src.lstrip("\\")
            all_ops.append({
                "kind": "assign",
                "inst": f"_assign_{idx}_",
                "ctype": "assign",
                "inputs": ["A"],
                "conns": {"A": s_clean, "X": d_clean},
                "outputs": ["X"],
            })
        for cdc in sorted(self.cdc_ffs.values(), key=lambda x: (x["stage"], x["inst"])):
            all_ops.append({
                "kind": "cdc_ff",
                "inst": cdc["inst"],
                "ctype": cdc["ctype"],
                "stage": cdc["stage"],
                "ui_idx": cdc["ui_idx"],
                "inputs": ["D"],
                "outputs": ["Q"],
                "conns": dict(cdc["conns"]),
                "tt": {"Q": [0, 1]},
            })
        for g in self.comb_gates:
            m = g["model"]
            in_pins = [p for p in m["inputs"] if p in g["conns"]]
            out_pins = [p for p in m["outputs"] if p in g["conns"]]
            all_ops.append({
                "kind": "gate",
                "inst": g["inst"],
                "ctype": g["ctype"],
                "inputs": in_pins,
                "outputs": out_pins,
                "conns": g["conns"],
                "tt": m["truth_tables"],
            })
        for inm, icg in sorted(self.icg_cells.items()):
            en_net = f"__icg_en_{inm}"
            icg["en_net"] = en_net
            all_ops.append({
                "kind": "icg",
                "inst": inm,
                "ctype": icg["ctype"],
                "inputs": ["GATE", "SCE"],
                "outputs": ["GCLK"],
                "conns": {"GATE": icg["conns"]["GATE"], "SCE": icg["conns"]["SCE"], "GCLK": en_net},
                "tt": {"GCLK": [0, 1, 1, 1]},
            })
        for sff in self.ordered_scan_ffs:
            if sff.get("icg_inst"):
                en_net = self.icg_cells[sff["icg_inst"]]["en_net"]
                cap_net = f"__icg_cap_{sff['inst']}"
                sff["cap_net"] = cap_net
                all_ops.append({
                    "kind": "icg_cap_mux",
                    "inst": f"_icg_cap_{sff['inst']}_",
                    "ctype": "icg_cap_mux",
                    "inputs": ["Q", "D", "EN"],
                    "outputs": ["X"],
                    "conns": {"Q": sff["conns"]["Q"], "D": sff["conns"]["D"], "EN": en_net, "X": cap_net},
                    "tt": {"X": [0, 1, 0, 1, 0, 0, 1, 1]},
                })

        ordered: list[dict] = []
        rem = list(all_ops)
        while rem:
            progressed = False
            next_rem: list[dict] = []
            for op in rem:
                req = [op["conns"][p] for p in op["inputs"]]
                if all(n in ready_nets for n in req):
                    ordered.append(op)
                    for op_out in op["outputs"]:
                        ready_nets.add(op["conns"][op_out])
                    progressed = True
                else:
                    next_rem.append(op)
            if not progressed:
                unresolved = [(x["inst"], x["conns"]) for x in next_rem[:5]]
                raise RuntimeError(f"Combinational loop or undriven net in netlist! Sample: {unresolved}")
            rem = next_rem

        self.topo_ops = ordered

        net_set: set[str] = set(ready_nets)
        for icg in self.icg_cells.values():
            for n in icg["conns"].values():
                net_set.add(n)
        for lkp in self.lockup_latches.values():
            for n in lkp["conns"].values():
                net_set.add(n)
        for sff in self.ordered_scan_ffs:
            for n in sff["conns"].values():
                net_set.add(n)
        for cdc in self.cdc_ffs.values():
            for n in cdc["conns"].values():
                net_set.add(n)
        for i in range(8):
            net_set.add(f"uo_out[{i}]")
            net_set.add(f"uio_out[{i}]")
            net_set.add(f"uio_oe[{i}]")

        self.net_list = sorted(net_set)
        self.net_id = {n: i for i, n in enumerate(self.net_list)}

        self.fast_ops = []
        for gid, op in enumerate(self.topo_ops):
            if op["kind"] in ("assign", "cdc_ff"):
                in_pin = op["inputs"][0]
                out_pin = op["outputs"][0]
                self.fast_ops.append((
                    gid,
                    True,
                    [self.net_id[op["conns"][in_pin]]],
                    [(self.net_id[op["conns"][out_pin]], [0, 1])],
                ))
            else:
                in_ids = [self.net_id[op["conns"][p]] for p in op["inputs"]]
                out_specs = [(self.net_id[op["conns"][p]], op["tt"][p]) for p in op["outputs"]]
                self.fast_ops.append((gid, False, in_ids, out_specs))

        # Observation endpoints during Launch/Capture:
        #   - All 181 Scan-FF captured next-state nets (for ICG-gated FFs: (GATE|SCE) ? D : Q; for ungated FFs: D)
        #   - Primary outputs uo_out[6:0], PLUS uo_out[7] when Balanced Observation XOR (u_dft_obs_xor_*) is present
        self.has_obs_xor = any(op["inst"].startswith("u_dft_obs_xor_") for op in self.topo_ops)
        self.obs_scan_d_ids = [self.net_id[sff.get("cap_net", sff["conns"]["D"])] for sff in self.ordered_scan_ffs]
        self.obs_po_ids = [self.net_id[f"uo_out[{i}]"] for i in range(8 if self.has_obs_xor else 7)]
        self.all_obs_ids = self.obs_scan_d_ids + self.obs_po_ids

        net_consumers: dict[int, list[int]] = collections.defaultdict(list)
        for gid, _, in_ids, _ in self.fast_ops:
            for nid in in_ids:
                net_consumers[nid].append(gid)
        self.net_consumers = net_consumers

    def build_fault_universe(self) -> list[dict]:
        """Enumerate complete uncollapsed pin-level Stuck-At-0 and Stuck-At-1 fault universe."""
        faults: list[dict] = []
        fid = 0

        const_val_by_id: dict[int, int] = {}
        for n, v in self.const_nets.items():
            if n in self.net_id:
                const_val_by_id[self.net_id[n]] = v
        for gid, is_buf, in_ids, out_specs in self.fast_ops:
            if self.topo_ops[gid]["kind"] == "assign" and in_ids[0] in const_val_by_id:
                const_val_by_id[out_specs[0][0]] = const_val_by_id[in_ids[0]]

        # Transitive observability cones:
        #   - comb_obs_cone: reaches at least one Scan-FF .D or functional PO uo_out[6:0] during capture
        #   - di_tree_nets : reaches dedicated Scan-Shift (.SCD, .SCE, uo_out[7]), Clock (.CLK), or Reset (.RESET_B/.SET_B) trees
        obs_capable: set[int] = set(self.all_obs_ids)
        obs_capable.add(self.net_id["uo_out[7]"])
        di_tree_nets: set[int] = {self.net_id["clk"], self.net_id["rst_n"], self.net_id["uo_out[7]"]}
        for sff in self.ordered_scan_ffs:
            obs_capable.add(self.net_id[sff["conns"]["SCD"]])
            obs_capable.add(self.net_id[sff["conns"]["SCE"]])
            di_tree_nets.add(self.net_id[sff["conns"]["SCD"]])
            di_tree_nets.add(self.net_id[sff["conns"]["SCE"]])
            di_tree_nets.add(self.net_id[sff["conns"]["CLK"]])
            for rpin in ("RESET_B", "SET_B"):
                if rpin in sff["conns"]:
                    obs_capable.add(self.net_id[sff["conns"][rpin]])
                    di_tree_nets.add(self.net_id[sff["conns"][rpin]])
        for cdc in self.cdc_ffs.values():
            di_tree_nets.add(self.net_id[cdc["conns"]["CLK"]])
            for rpin in ("RESET_B", "SET_B"):
                if rpin in cdc["conns"]:
                    obs_capable.add(self.net_id[cdc["conns"][rpin]])
                    di_tree_nets.add(self.net_id[cdc["conns"][rpin]])

        for icg in self.icg_cells.values():
            obs_capable.add(self.net_id[icg["conns"]["CLK"]])
            obs_capable.add(self.net_id[icg["conns"]["GCLK"]])
            obs_capable.add(self.net_id[icg["conns"]["SCE"]])
            di_tree_nets.add(self.net_id[icg["conns"]["CLK"]])
            di_tree_nets.add(self.net_id[icg["conns"]["GCLK"]])
            di_tree_nets.add(self.net_id[icg["conns"]["SCE"]])
        for lkp in self.lockup_latches.values():
            for lp in ("D", "GATE_N", "Q"):
                obs_capable.add(self.net_id[lkp["conns"][lp]])
                di_tree_nets.add(self.net_id[lkp["conns"][lp]])
        for op in self.topo_ops:
            if "dft_iso_uo" in op["inst"]:
                ctrl_pin = "B" if "or2" in op["ctype"] else "A_N"
                if ctrl_pin in op["conns"]:
                    ctrl_nid = self.net_id[op["conns"][ctrl_pin]]
                    obs_capable.add(ctrl_nid)
                    di_tree_nets.add(ctrl_nid)

        comb_obs_cone: set[int] = set(self.all_obs_ids)
        for gid, _, in_ids, out_specs in reversed(self.fast_ops):
            op = self.topo_ops[gid]
            if any(oid in comb_obs_cone for oid, _ in out_specs):
                if "dft_iso_uo" in op["inst"]:
                    data_pin = "A" if "or2" in op["ctype"] else "B"
                    if data_pin in op["conns"]:
                        comb_obs_cone.add(self.net_id[op["conns"][data_pin]])
                else:
                    for iid in in_ids:
                        comb_obs_cone.add(iid)
            if any(oid in obs_capable for oid, _ in out_specs):
                for iid in in_ids:
                    obs_capable.add(iid)
            if any(oid in di_tree_nets for oid, _ in out_specs) and not any(oid in comb_obs_cone for oid, _ in out_specs):
                for iid in in_ids:
                    di_tree_nets.add(iid)
                    obs_capable.add(iid)

        # 1. Combinational gates, DFT-aware ICG cells, DFT control gates, and 10 CDC synchronizer FFs
        for gid, op in enumerate(self.topo_ops):
            if op["kind"] in ("assign", "icg_cap_mux"):
                continue
            inst = op["inst"]
            ctype = op["ctype"]
            is_cdc = (op["kind"] == "cdc_ff")
            is_icg = (op["kind"] == "icg")
            is_dft_gate = ("dft_sce" in inst or "dft_so" in inst or "dft_icg_sce" in inst or "dft_icg_loc" in inst or "dft_iso_sce" in inst)
            out_nids = [self.net_id[op["conns"][op_o]] for op_o in op["outputs"]]

            for pin_idx, p in enumerate(op["inputs"]):
                nid = self.net_id[op["conns"][p]]
                for sa in (0, 1):
                    cat = None
                    is_iso_ctrl_sa0 = (
                        "dft_iso_uo" in inst
                        and sa == 0
                        and ((p == "B" and "or2" in ctype) or (p == "A_N" and "and2b" in ctype))
                    )
                    if nid in const_val_by_id and const_val_by_id[nid] == sa:
                        cat = "TI"
                    elif (is_icg and p == "SCE" and sa == 0) or is_iso_ctrl_sa0:
                        cat = "DI"
                    elif nid not in obs_capable:
                        cat = "UU"
                    elif is_dft_gate or all((onid in di_tree_nets) and (onid not in comb_obs_cone) for onid in out_nids):
                        cat = "DI"
                    faults.append({
                        "fid": fid,
                        "site": f"{inst}/{p}",
                        "kind": "gate_in",
                        "subkind": "cdc_ff_d" if is_cdc else ("icg_in" if is_icg else "comb_in"),
                        "gid": gid,
                        "pin_pos": pin_idx,
                        "nid": nid,
                        "sa": sa,
                        "ctype": ctype,
                        "status": cat,
                    })
                    fid += 1

            for out_pos, p in enumerate(op["outputs"]):
                nid = self.net_id[op["conns"][p]]
                for sa in (0, 1):
                    cat = None
                    if is_icg:
                        # GCLK SA0 and SA1 both freeze the scan chain during G5.01 Walking-1/Walking-0 shift
                        cat = "DI"
                    elif nid in const_val_by_id and const_val_by_id[nid] == sa:
                        cat = "TI"
                    elif nid not in obs_capable:
                        cat = "UU"
                    elif is_dft_gate or ((nid in di_tree_nets) and (nid not in comb_obs_cone)):
                        cat = "DI"
                    faults.append({
                        "fid": fid,
                        "site": f"{inst}/{p}",
                        "kind": "gate_out",
                        "subkind": "cdc_ff_q" if is_cdc else ("icg_gclk" if is_icg else "comb_out"),
                        "gid": gid,
                        "out_pos": out_pos,
                        "nid": nid,
                        "sa": sa,
                        "ctype": ctype,
                        "status": cat,
                    })
                    fid += 1

        # 2. 181 Scan Flip-Flop pins (D, Q, SCD, SCE)
        for s_idx, sff in enumerate(self.ordered_scan_ffs):
            inst = sff["inst"]
            ctype = sff["ctype"]
            icg_en_nid = self.net_id[self.icg_cells[sff["icg_inst"]]["en_net"]] if sff.get("icg_inst") else None
            for pin in ("D", "Q", "SCD", "SCE"):
                nid = self.net_id[sff["conns"][pin]]
                for sa in (0, 1):
                    cat = "DI" if pin in ("SCD", "SCE") else None
                    faults.append({
                        "fid": fid,
                        "site": f"{inst}/{pin}",
                        "kind": f"scan_ff_{pin.lower()}",
                        "scan_idx": s_idx,
                        "nid": nid,
                        "icg_en_nid": icg_en_nid if pin == "D" else None,
                        "sa": sa,
                        "ctype": ctype,
                        "status": cat,
                    })
                    fid += 1

        # 3. 12 Negative-Edge Lockup Latches (dlxtn_1: D, Q, GATE_N SA1 -> DI by G5.01 scan flush; GATE_N SA0 -> AU hold-guard transparent)
        for inm, lkp in sorted(self.lockup_latches.items()):
            ctype = lkp["ctype"]
            for pin in ("D", "Q", "GATE_N"):
                nid = self.net_id[lkp["conns"][pin]]
                for sa in (0, 1):
                    if pin == "GATE_N" and sa == 0:
                        cat = "AU"
                        au_prf = "Boolean-redundant Lockup Hold-Guard fault: dlxtn_1 with GATE_N=0 stays permanently transparent (D->Q wire)"
                    else:
                        cat = "DI"
                        au_prf = ""
                    rec_f = {
                        "fid": fid,
                        "site": f"{inm}/{pin}",
                        "kind": f"lockup_{pin.lower()}",
                        "nid": nid,
                        "sa": sa,
                        "ctype": ctype,
                        "status": cat,
                    }
                    if au_prf:
                        rec_f["au_proof"] = au_prf
                    faults.append(rec_f)
                    fid += 1

        return faults

    def eval_good_batch64(self, patterns: list[tuple[int, int]]) -> list[int]:
        """Simulate up to 64 patterns in bit-parallel (functional capture: test_mode=0, scan_en=0, steady ui_in[4:0])."""
        k_pats = len(patterns)
        valid_mask = (1 << k_pats) - 1
        nets = [0] * len(self.net_list)

        for n, v in self.const_nets.items():
            if v and n in self.net_id:
                nets[self.net_id[n]] = valid_mask
        nets[self.net_id["clk"]] = 0
        nets[self.net_id["rst_n"]] = valid_mask
        nets[self.net_id["ena"]] = valid_mask
        if getattr(self, "has_obs_xor", False):
            nets[self.net_id["ui_in[7]"]] = valid_mask

        for b in range(5):
            w = 0
            for lane, (_, ui5) in enumerate(patterns):
                if (ui5 >> b) & 1:
                    w |= (1 << lane)
            nets[self.net_id[f"ui_in[{b}]"]] = w

        for s_idx, sff in enumerate(self.ordered_scan_ffs):
            w = 0
            bit_mask = 1 << s_idx
            for lane, (svec, _) in enumerate(patterns):
                if svec & bit_mask:
                    w |= (1 << lane)
            nets[self.net_id[sff["conns"]["Q"]]] = w

        for _, is_buf, in_ids, out_specs in self.fast_ops:
            if is_buf:
                nets[out_specs[0][0]] = nets[in_ids[0]]
            else:
                in_words = [nets[iid] for iid in in_ids]
                for oid, tt in out_specs:
                    nets[oid] = eval_tt_64(tt, in_words) & valid_mask

        return nets

    def sim_faults_batch64(
        self,
        patterns: list[tuple[int, int]],
        active_faults: list[dict],
        good_nets: list[int] | None = None,
    ) -> dict[int, int]:
        """Event-driven 64-lane parallel fault simulator."""
        k_pats = len(patterns)
        valid_mask = (1 << k_pats) - 1
        if good_nets is None:
            good_nets = self.eval_good_batch64(patterns)

        detected: dict[int, int] = {}
        n_ops = len(self.fast_ops)

        for f in active_faults:
            fid = f["fid"]
            sa = f["sa"]
            stuck_word = valid_mask if sa == 1 else 0
            kind = f["kind"]

            if kind == "scan_ff_d":
                diff = (good_nets[f["nid"]] ^ stuck_word) & valid_mask
                if f.get("icg_en_nid") is not None:
                    diff &= good_nets[f["icg_en_nid"]]
                if diff:
                    detected[fid] = diff
                continue

            overrides: dict[int, int] = {}
            dirty_gids: set[int] = set()

            if kind in ("gate_out", "scan_ff_q"):
                nid = f["nid"]
                if good_nets[nid] == stuck_word:
                    continue
                overrides[nid] = stuck_word
                for c_gid in self.net_consumers.get(nid, ()):
                    dirty_gids.add(c_gid)
            elif kind == "gate_in":
                gid = f["gid"]
                pin_pos = f["pin_pos"]
                _, is_buf, in_ids, out_specs = self.fast_ops[gid]
                if good_nets[in_ids[pin_pos]] == stuck_word:
                    continue
                in_words = [good_nets[iid] for iid in in_ids]
                in_words[pin_pos] = stuck_word
                any_out_diff = False
                for oid, tt in out_specs:
                    new_v = (in_words[0] if is_buf else eval_tt_64(tt, in_words)) & valid_mask
                    if new_v != good_nets[oid]:
                        overrides[oid] = new_v
                        any_out_diff = True
                        for c_gid in self.net_consumers.get(oid, ()):
                            dirty_gids.add(c_gid)
                if not any_out_diff:
                    continue
            else:
                continue

            if dirty_gids:
                min_g = min(dirty_gids)
                for gid in range(min_g, n_ops):
                    if gid not in dirty_gids:
                        continue
                    _, is_buf, in_ids, out_specs = self.fast_ops[gid]
                    if is_buf:
                        src_id = in_ids[0]
                        oid = out_specs[0][0]
                        new_v = overrides.get(src_id, good_nets[src_id])
                        if new_v != good_nets[oid]:
                            overrides[oid] = new_v
                            for c_gid in self.net_consumers.get(oid, ()):
                                dirty_gids.add(c_gid)
                        elif oid in overrides:
                            del overrides[oid]
                    else:
                        in_words = [overrides.get(iid, good_nets[iid]) for iid in in_ids]
                        for oid, tt in out_specs:
                            nv = eval_tt_64(tt, in_words) & valid_mask
                            if nv != good_nets[oid]:
                                overrides[oid] = nv
                                for c_gid in self.net_consumers.get(oid, ()):
                                    dirty_gids.add(c_gid)
                            elif oid in overrides:
                                del overrides[oid]

            obs_diff = 0
            for oid in self.all_obs_ids:
                if oid in overrides:
                    obs_diff |= (overrides[oid] ^ good_nets[oid])
            if kind == "scan_ff_q":
                obs_diff |= (good_nets[f["nid"]] ^ stuck_word) & valid_mask

            obs_diff &= valid_mask
            if obs_diff:
                detected[fid] = obs_diff

        return detected


def start_yices_incremental() -> subprocess.Popen:
    """Launch yices-smt2 --incremental locally or via Docker container."""
    local_bin = shutil.which("yices-smt2")
    if local_bin:
        cmd = [local_bin, "--incremental"]
    else:
        cmd = [
            "docker", "run", "--rm", "-i", "--entrypoint", "/foss/tools/bin/yices-smt2",
            "hpretl/iic-osic-tools:latest", "--incremental",
        ]
    return subprocess.Popen(
        cmd,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        bufsize=0,
    )


def solve_remaining_with_smt(
    circuit: GateNetlistCircuit,
    remaining: dict[int, dict],
) -> tuple[list[tuple[int, int]], int, int]:
    """
    Exact Complete ATPG Stage B3 using yices-smt2 incremental Boolean miter!
    Returns (new_witness_patterns, sat_detected_count, unsat_proved_count).
    """
    if not remaining:
        return [], 0, 0

    header_lines: list[str] = [
        "(set-option :produce-models true)",
        "(set-logic QF_UF)",
    ]

    defined_good: set[int] = set()

    def def_const(nid: int, val: bool) -> None:
        if nid not in defined_good:
            header_lines.append(f"(define-fun g_{nid} () Bool {'true' if val else 'false'})")
            defined_good.add(nid)

    for n, v in circuit.const_nets.items():
        if n in circuit.net_id:
            def_const(circuit.net_id[n], bool(v))
    def_const(circuit.net_id["clk"], False)
    for icg in circuit.icg_cells.values():
        def_const(circuit.net_id[icg["conns"]["GCLK"]], False)
    for lkp in circuit.lockup_latches.values():
        def_const(circuit.net_id[lkp["conns"]["Q"]], False)
    def_const(circuit.net_id["rst_n"], True)
    def_const(circuit.net_id["ena"], True)
    def_const(circuit.net_id["ui_in[5]"], False)
    def_const(circuit.net_id["ui_in[6]"], False)
    def_const(circuit.net_id["ui_in[7]"], bool(getattr(circuit, "has_obs_xor", False)))
    for b in range(8):
        def_const(circuit.net_id[f"uio_in[{b}]"], False)

    for b in range(5):
        nid = circuit.net_id[f"ui_in[{b}]"]
        header_lines.append(f"(declare-fun ui_{b} () Bool)")
        header_lines.append(f"(define-fun g_{nid} () Bool ui_{b})")
        defined_good.add(nid)

    for s_idx, sff in enumerate(circuit.ordered_scan_ffs):
        nid = circuit.net_id[sff["conns"]["Q"]]
        header_lines.append(f"(declare-fun s_{s_idx} () Bool)")
        header_lines.append(f"(define-fun g_{nid} () Bool s_{s_idx})")
        defined_good.add(nid)

    for gid, is_buf, in_ids, out_specs in circuit.fast_ops:
        if is_buf:
            oid = out_specs[0][0]
            header_lines.append(f"(define-fun g_{oid} () Bool g_{in_ids[0]})")
            defined_good.add(oid)
        else:
            in_syms = [f"g_{iid}" for iid in in_ids]
            for oid, tt in out_specs:
                expr = smt_expr_from_tt(tt, in_syms)
                header_lines.append(f"(define-fun g_{oid} () Bool {expr})")
                defined_good.add(oid)

    var_list_str = " ".join([f"s_{i}" for i in range(181)] + [f"ui_{b}" for b in range(5)])
    get_val_cmd = f"(get-value ({var_list_str}))\n"

    proc = start_yices_incremental()
    assert proc.stdin is not None and proc.stdout is not None

    def send_smt(s: str) -> None:
        proc.stdin.write(s.encode("utf-8"))
        proc.stdin.flush()

    def read_line() -> str:
        line = proc.stdout.readline()
        if not line:
            err = proc.stderr.read().decode("utf-8", errors="replace") if proc.stderr else ""
            raise RuntimeError(f"yices-smt2 terminated unexpectedly! stderr: {err}")
        return line.decode("utf-8", errors="replace").strip()

    def read_balanced_sexpr() -> str:
        buf: list[str] = []
        depth = 0
        started = False
        while True:
            line = read_line()
            buf.append(line)
            for ch in line:
                if ch == "(":
                    depth += 1
                    started = True
                elif ch == ")":
                    depth -= 1
            if started and depth <= 0:
                break
        return " ".join(buf)

    send_smt("\n".join(header_lines) + "\n")

    new_patterns: list[tuple[int, int]] = []
    sat_detected = 0
    unsat_proved = 0
    n_ops = len(circuit.fast_ops)

    try:
        for fid in list(remaining.keys()):
            if fid not in remaining:
                continue
            f = remaining[fid]
            sa_lit = "true" if f["sa"] == 1 else "false"
            kind = f["kind"]

            miter_lines: list[str] = ["(push 1)"]
            obs_diffs: list[str] = []

            if kind == "scan_ff_d":
                if f.get("icg_en_nid") is not None:
                    obs_diffs.append(f"(and g_{f['icg_en_nid']} (distinct g_{f['nid']} {sa_lit}))")
                else:
                    obs_diffs.append(f"(distinct g_{f['nid']} {sa_lit})")
            else:
                overridden: dict[int, str] = {}
                dirty_gids: set[int] = set()

                if kind in ("gate_out", "scan_ff_q"):
                    nid = f["nid"]
                    overridden[nid] = sa_lit
                    for c_gid in circuit.net_consumers.get(nid, ()):
                        dirty_gids.add(c_gid)
                    if kind == "scan_ff_q":
                        obs_diffs.append(f"(distinct g_{nid} {sa_lit})")
                elif kind == "gate_in":
                    gid = f["gid"]
                    pin_pos = f["pin_pos"]
                    _, is_buf, in_ids, out_specs = circuit.fast_ops[gid]
                    in_syms = [f"g_{iid}" for iid in in_ids]
                    in_syms[pin_pos] = sa_lit
                    for oid, tt in out_specs:
                        bsym = f"b_{fid}_{gid}_{oid}"
                        expr = in_syms[0] if is_buf else smt_expr_from_tt(tt, in_syms)
                        miter_lines.append(f"(define-fun {bsym} () Bool {expr})")
                        overridden[oid] = bsym
                        for c_gid in circuit.net_consumers.get(oid, ()):
                            dirty_gids.add(c_gid)

                if dirty_gids:
                    min_g = min(dirty_gids)
                    for gid in range(min_g, n_ops):
                        if gid not in dirty_gids:
                            continue
                        _, is_buf, in_ids, out_specs = circuit.fast_ops[gid]
                        in_syms = [overridden.get(iid, f"g_{iid}") for iid in in_ids]
                        for oid, tt in out_specs:
                            bsym = f"b_{fid}_{gid}_{oid}"
                            expr = in_syms[0] if is_buf else smt_expr_from_tt(tt, in_syms)
                            miter_lines.append(f"(define-fun {bsym} () Bool {expr})")
                            overridden[oid] = bsym
                            for c_gid in circuit.net_consumers.get(oid, ()):
                                dirty_gids.add(c_gid)

                for oid in circuit.all_obs_ids:
                    if oid in overridden:
                        obs_diffs.append(f"(distinct g_{oid} {overridden[oid]})")

            if not obs_diffs:
                f["status"] = "AU"
                f["au_proof"] = "STRUCTURALLY_BLOCKED_AT_TESTMODE_0"
                del remaining[fid]
                unsat_proved += 1
                continue

            diff_expr = obs_diffs[0] if len(obs_diffs) == 1 else f"(or {' '.join(obs_diffs)})"
            miter_lines.append(f"(assert {diff_expr})")
            miter_lines.append("(check-sat)")
            send_smt("\n".join(miter_lines) + "\n")

            res = read_line()
            if res == "sat":
                send_smt(get_val_cmd)
                model_str = read_balanced_sexpr()
                send_smt("(pop 1)\n")

                svec = 0
                ui5 = 0
                for m_s in re.finditer(r"\(\s*s_(\d+)\s+(true|false)\s*\)", model_str):
                    if m_s.group(2) == "true":
                        svec |= (1 << int(m_s.group(1)))
                for m_u in re.finditer(r"\(\s*ui_(\d+)\s+(true|false)\s*\)", model_str):
                    if m_u.group(2) == "true":
                        ui5 |= (1 << int(m_u.group(1)))

                # Independent fault-simulation verification + opportunistic fault dropping
                det = circuit.sim_faults_batch64([(svec, ui5)], list(remaining.values()))
                if fid not in det:
                    raise RuntimeError(
                        f"Internal ATPG consistency error: SMT witness for fault {fid} ({f['site']} SA{f['sa']}) "
                        f"did not trigger simulator!"
                    )
                new_patterns.append((svec, ui5))
                for dfid in det:
                    remaining[dfid]["status"] = "DS"
                    del remaining[dfid]
                    sat_detected += 1
            elif res == "unsat":
                send_smt("(pop 1)\n")
                f["status"] = "AU"
                f["au_proof"] = "UNSAT_PROVED_BY_YICES_SMT2"
                del remaining[fid]
                unsat_proved += 1
            else:
                raise RuntimeError(f"Unexpected yices-smt2 response for fault {fid}: {res!r}")

        send_smt("(exit)\n")
    finally:
        try:
            proc.stdin.close()
        except Exception:
            pass
        proc.wait(timeout=10)

    return new_patterns, sat_detected, unsat_proved


def generate_architectural_atpg_seeds(dft_map: dict) -> list[tuple[int, int]]:
    """Generate deterministic sensitization patterns targeting comparators, carry chains, and APB/SPI/UART decoders."""
    sig_to_sidx = {e["rtl_signal"]: e["scan_index"] for e in dft_map["scan_chain"]}

    def set_bus(vec: int, prefix: str, width: int, val: int) -> int:
        for i in range(width):
            s = f"{prefix}[{i}]" if width > 1 else prefix
            idx = sig_to_sidx[s]
            if (val >> i) & 1:
                vec |= (1 << idx)
            else:
                vec &= ~(1 << idx)
        return vec

    pats: list[tuple[int, int]] = []
    all1 = (1 << 181) - 1
    alt5 = int("1555555555555555555555555555555555555555555555", 16) & all1
    alta = all1 ^ alt5
    for ui in (0x00, 0x1F, 0x0A, 0x15, 0x03, 0x1C):
        pats.extend([(0, ui), (all1, ui), (alt5, ui), (alta, ui)])

    for addr_idx in range(16):
        for pwrite in (0, 1):
            for tx_done in (0, 1):
                for rx_busy_st in (0, 2, 4):
                    v = 0
                    v = set_bus(v, "u_spi2apb.psel", 1, 1)
                    v = set_bus(v, "u_spi2apb.penable", 1, 1)
                    v = set_bus(v, "u_spi2apb.pwrite", 1, pwrite)
                    v = set_bus(v, "u_spi2apb.addr_idx_reg", 4, addr_idx)
                    v = set_bus(v, "u_uart_tx.tx_done", 1, tx_done)
                    v = set_bus(v, "u_uart_rx.state", 3, rx_busy_st)
                    for wdata in (0x0000_0000, 0xFFFF_FFFF, 0x0000_0101, 0x0000_0001, 0x0000_9000, 0x5555_AAAA, 0xAAAA_5555):
                        v2 = set_bus(v, "u_spi2apb.data_sr", 32, wdata)
                        v2 = set_bus(v2, "u_apb_regs.baud_reg", 16, 0x0000 if (wdata & 1) else 0x900D)
                        pats.append((v2, 0x03))

    for bit_b in range(12):
        for carry_in in (0, 1):
            div_val = (1 << bit_b)
            for delta in (-1, 0, 1):
                cnt_val = (div_val - 1 + delta) & 0xFFF
                v = 0
                v = set_bus(v, "u_apb_regs.baud_reg", 16, ((0xF if carry_in else 0x0) << 12) | div_val)
                v = set_bus(v, "u_baud_gen.acc", 4, 0xF if carry_in else 0x0)
                v = set_bus(v, "u_baud_gen.cnt", 12, cnt_val)
                pats.append((v, 0x01))
                pats.append((all1 ^ v, 0x1E))

    for bcnt in list(range(10)) + [15, 16, 17, 31, 32, 46, 47, 48, 53, 54, 55, 56, 57, 63]:
        for sclk_prev in (0, 1):
            for rw in (0, 1):
                for cerr in (0, 1):
                    v = 0
                    v = set_bus(v, "u_spi2apb.bit_cnt", 6, bcnt)
                    v = set_bus(v, "u_spi2apb.sclk_prev", 1, sclk_prev)
                    v = set_bus(v, "u_spi2apb.rw_reg", 1, rw)
                    v = set_bus(v, "u_spi2apb.cmd_err_reg", 1, cerr)
                    v = set_bus(v, "u_spi2apb.pslverr_lat", 1, bcnt & 1)
                    v = set_bus(v, "u_spi2apb.data_sr", 32, 0x8000_0005 if (bcnt & 1) else 0x7FFF_FFFA)
                    ui = ((bcnt & 1) << 4) | ((1 - sclk_prev) << 3) | (0 << 2) | 0x01
                    pats.append((v, ui))

    for st_val in range(8):
        for tick_v in (0, 1):
            for tcnt in (0, 6, 7, 13, 14, 15):
                for bidx in range(8):
                    v = 0
                    v = set_bus(v, "u_baud_gen.tick", 1, tick_v)
                    v = set_bus(v, "u_uart_tx.state", 3, st_val)
                    v = set_bus(v, "u_uart_tx.tick_cnt", 4, tcnt)
                    v = set_bus(v, "u_uart_tx.bit_idx", 3, bidx)
                    v = set_bus(v, "u_uart_tx.last_idx", 2, bidx & 3)
                    v = set_bus(v, "u_uart_tx.par_en_r", 1, bidx & 1)
                    v = set_bus(v, "u_uart_tx.stop2_r", 1, (bidx >> 1) & 1)
                    v = set_bus(v, "u_uart_rx.state", 3, st_val)
                    v = set_bus(v, "u_uart_rx.tick_count", 4, tcnt)
                    v = set_bus(v, "u_uart_rx.bit_index", 3, bidx)
                    v = set_bus(v, "u_uart_rx.last_bit", 2, bidx & 3)
                    v = set_bus(v, "u_uart_rx.rx_prev", 1, (tcnt & 1))
                    v = set_bus(v, "u_uart_rx.sample_d2", 1, (bidx & 1))
                    v = set_bus(v, "u_uart_rx.sample_d1", 1, ((bidx >> 1) & 1))
                    v = set_bus(v, "u_uart_rx.stop_two_q", 1, (st_val & 1))
                    v = set_bus(v, "u_uart_rx.second_stop", 1, ((st_val >> 1) & 1))
                    pats.append((v, (bidx & 3)))

    for i in range(181):
        pats.append(((1 << i), i % 32))
        pats.append((all1 ^ (1 << i), (31 - (i % 32))))

    return pats


def find_structural_fanin_controls(circuit: GateNetlistCircuit, target_nid: int) -> tuple[list[int], list[int]]:
    """Trace backward from target_nid to find controlling scan-FF indices (0..180) and ui_in[0..4] bits."""
    net_driver_op: dict[int, int] = {}
    for gid, _, _, out_specs in circuit.fast_ops:
        for oid, _ in out_specs:
            net_driver_op[oid] = gid

    q_to_sidx = {circuit.net_id[sff["conns"]["Q"]]: i for i, sff in enumerate(circuit.ordered_scan_ffs)}
    q_to_ui = {circuit.net_id[f"ui_in[{b}]"]: b for b in range(5)}

    visited = {target_nid}
    stack = [target_nid]
    s_indices: set[int] = set()
    ui_indices: set[int] = set()

    while stack:
        nid = stack.pop()
        if nid in q_to_sidx:
            s_indices.add(q_to_sidx[nid])
        if nid in q_to_ui:
            ui_indices.add(q_to_ui[nid])
        if nid in net_driver_op:
            gid = net_driver_op[nid]
            for iid in circuit.fast_ops[gid][2]:
                if iid not in visited:
                    visited.add(iid)
                    stack.append(iid)

    return sorted(s_indices), sorted(ui_indices)


def run_atpg_on_netlist(nl_path: pathlib.Path, lib: Sky130CellLibrary, dft_map: dict, export_patterns: bool = True) -> tuple[dict, list[dict]]:
    print("======================================================================")
    print(f"[ATPG Gate-Level DFT] Gate-Level Stuck-At Fault Analysis on {nl_path.relative_to(ROOT)}")
    print("======================================================================")

    circuit = GateNetlistCircuit(nl_path, lib, dft_map)
    faults = circuit.build_fault_universe()

    total_faults = len(faults)
    ti_faults = [f for f in faults if f["status"] == "TI"]
    uu_faults = [f for f in faults if f["status"] == "UU"]
    di_faults = [f for f in faults if f["status"] == "DI"]
    atpg_candidates = [f for f in faults if f["status"] is None]

    print(
        f"[1/5] Fault Universe: Total = {total_faults} single stuck-at pin faults | "
        f"DI (Scan/Ctrl) = {len(di_faults)} | TI (Tied) = {len(ti_faults)} | "
        f"UU (Unused) = {len(uu_faults)} | Combinational/CDC ATPG Targets = {len(atpg_candidates)}"
    )

    rng = random.Random(20261129)
    seed_patterns = generate_architectural_atpg_seeds(dft_map)
    for _ in range(1024):
        seed_patterns.append((rng.getrandbits(181), rng.getrandbits(5)))

    seen_pats: set[tuple[int, int]] = set()
    cand_patterns: list[tuple[int, int]] = []
    for p in seed_patterns:
        if p not in seen_pats:
            seen_pats.add(p)
            cand_patterns.append(p)

    remaining: dict[int, dict] = {f["fid"]: f for f in atpg_candidates}
    useful_patterns: list[tuple[int, int]] = []

    print(f"[2/5] Stage A/B1: Running 64-bit parallel fault simulation over {len(cand_patterns)} initial patterns...")
    for b_start in range(0, len(cand_patterns), 64):
        if not remaining:
            break
        batch = cand_patterns[b_start : b_start + 64]
        det = circuit.sim_faults_batch64(batch, list(remaining.values()))
        if det:
            used_lanes: set[int] = set()
            for fid, lmask in det.items():
                lane = (lmask & -lmask).bit_length() - 1
                used_lanes.add(lane)
                remaining[fid]["status"] = "DS"
                del remaining[fid]
            for lane in sorted(used_lanes):
                useful_patterns.append(batch[lane])

    print(f"      -> After Stage A/B1: {len(atpg_candidates) - len(remaining)}/{len(atpg_candidates)} DS detected ({len(remaining)} remaining)")

    if remaining:
        print(f"[3/5] Stage B2: Running targeted fanin-cone ATPG search on {len(remaining)} remaining faults...")
        for f in list(remaining.values()):
            fid = f["fid"]
            if fid not in remaining:
                continue
            s_cone, ui_cone = find_structural_fanin_controls(circuit, f["nid"])
            targeted_batch: list[tuple[int, int]] = []
            if len(s_cone) + len(ui_cone) <= 10:
                k_tot = len(s_cone) + len(ui_cone)
                for m in range(1 << k_tot):
                    sv = 0
                    uv = 0
                    for idx_b, s_i in enumerate(s_cone):
                        if (m >> idx_b) & 1:
                            sv |= (1 << s_i)
                    for idx_b, u_i in enumerate(ui_cone):
                        if (m >> (len(s_cone) + idx_b)) & 1:
                            uv |= (1 << u_i)
                    for bg in (0, (1 << 181) - 1, rng.getrandbits(181), rng.getrandbits(181)):
                        bg_masked = bg
                        for s_i in s_cone:
                            bg_masked &= ~(1 << s_i)
                        targeted_batch.append((bg_masked | sv, uv))
            else:
                for _ in range(128):
                    sv = rng.getrandbits(181) if rng.random() < 0.5 else 0
                    for s_i in s_cone:
                        if rng.random() < 0.5:
                            sv ^= (1 << s_i)
                    targeted_batch.append((sv, rng.getrandbits(5)))

            for b_start in range(0, len(targeted_batch), 64):
                sub = targeted_batch[b_start : b_start + 64]
                det = circuit.sim_faults_batch64(sub, list(remaining.values()))
                if det:
                    used_lanes = set()
                    for dfid, lmask in det.items():
                        lane = (lmask & -lmask).bit_length() - 1
                        used_lanes.add(lane)
                        remaining[dfid]["status"] = "DS"
                        del remaining[dfid]
                    for lane in sorted(used_lanes):
                        if sub[lane] not in seen_pats:
                            seen_pats.add(sub[lane])
                            useful_patterns.append(sub[lane])
                    if fid not in remaining:
                        break
        print(f"      -> After Stage B2  : {len(atpg_candidates) - len(remaining)}/{len(atpg_candidates)} DS detected ({len(remaining)} remaining)")

    # Stage B3: Complete Exact SMT/SAT Boolean Miter Prover via yices-smt2
    smt_sat_detected = 0
    smt_unsat_proved = 0
    if remaining:
        print(f"[4/5] Stage B3: Running exact incremental SMT/SAT Boolean miter (yices-smt2) on {len(remaining)} hard faults...")
        smt_pats, smt_sat_detected, smt_unsat_proved = solve_remaining_with_smt(circuit, remaining)
        for p in smt_pats:
            if p not in seen_pats:
                seen_pats.add(p)
                useful_patterns.append(p)
        print(
            f"      -> Exact SMT Result: +{smt_sat_detected} deep comparator faults DETECTED (SAT) | "
            f"{smt_unsat_proved} faults formally PROVED REDUNDANT (UNSAT) | {len(remaining)} aborted (ND=0!)"
        )

    assert len(remaining) == 0, f"Expected 0 unclassified ND faults after exact SMT, found {len(remaining)}"

    # Stage C: Global Greedy Set-Cover Pattern Compaction across the entire useful_patterns pool
    print(f"[5/6] Stage C: Global Greedy Set-Cover compaction ({len(useful_patterns)} candidate patterns)...")
    ds_targets = [f for f in atpg_candidates if f["status"] == "DS"]
    au_faults = [f for f in faults if f["status"] == "AU"]
    uncompacted_cnt = len(useful_patterns)

    def _shift_transitions(svec: int) -> int:
        return ((svec ^ (svec >> 1)) & ((1 << 180) - 1)).bit_count()

    # Build full global detection matrix (pat_idx -> set of fids detected)
    pat_hits: list[set[int]] = [set() for _ in range(len(useful_patterns))]
    for b_start in range(0, len(useful_patterns), 64):
        batch = useful_patterns[b_start : b_start + 64]
        det = circuit.sim_faults_batch64(batch, ds_targets)
        for fid, lm in det.items():
            m = lm
            while m:
                lsb = m & -m
                lane = lsb.bit_length() - 1
                pat_hits[b_start + lane].add(fid)
                m ^= lsb

    unexplained_ids: set[int] = {f["fid"] for f in ds_targets}
    ds_by_fid: dict[int, dict] = {f["fid"]: f for f in ds_targets}
    compacted_patterns: list[tuple[int, int]] = []
    pattern_assigned_fids: list[list[int]] = []
    used_pat_indices: set[int] = set()

    while unexplained_ids:
        best_idx = -1
        best_cov = 0
        best_trans = 999
        for pi in range(len(useful_patterns)):
            if pi in used_pat_indices:
                continue
            cov_cnt = len(pat_hits[pi] & unexplained_ids)
            if cov_cnt > best_cov or (cov_cnt == best_cov and cov_cnt > 0 and _shift_transitions(useful_patterns[pi][0]) < best_trans):
                best_cov = cov_cnt
                best_idx = pi
                best_trans = _shift_transitions(useful_patterns[pi][0])
        if best_idx < 0 or best_cov == 0:
            break
        used_pat_indices.add(best_idx)
        newly_cov = sorted(pat_hits[best_idx] & unexplained_ids)
        compacted_patterns.append(useful_patterns[best_idx])
        pattern_assigned_fids.append(newly_cov)
        p_out_idx = len(compacted_patterns) - 1
        for fid in newly_cov:
            ds_by_fid[fid]["detecting_pattern_idx"] = p_out_idx
            unexplained_ids.remove(fid)

    assert len(unexplained_ids) == 0, f"Global compaction lost {len(unexplained_ids)} DS faults!"

    # Stage D: Low-Power Adjacent-Fill Care-Bit Relaxation (cuts scan-shift toggle power with 0% TC loss)
    raw_avg_toggle_pct = (
        sum(_shift_transitions(sv) for sv, _ in compacted_patterns) / (len(compacted_patterns) * 180.0) * 100.0
        if compacted_patterns
        else 0.0
    )
    print(
        f"[6/6] Stage D: Low-Power Adjacent-Fill Care-Bit Relaxation on {len(compacted_patterns)} patterns "
        f"(raw avg shift toggle = {raw_avg_toggle_pct:.2f}%)..."
    )
    relaxed_patterns: list[tuple[int, int]] = []
    for p_idx, (orig_sv, ui5) in enumerate(compacted_patterns):
        req_faults = [ds_by_fid[fid] for fid in pattern_assigned_fids[p_idx]]
        req_fids = set(pattern_assigned_fids[p_idx])
        # Probe all 181 single-bit flips in 3 batched 64-lane calls to find non-essential (X) bits
        x_bits: list[int] = []
        for k0 in range(0, 181, 64):
            k1 = min(181, k0 + 64)
            probes = [(orig_sv ^ (1 << k), ui5) for k in range(k0, k1)]
            det = circuit.sim_faults_batch64(probes, req_faults)
            all_det_mask = (1 << len(probes)) - 1
            for fid in req_fids:
                all_det_mask &= det.get(fid, 0)
            for off in range(len(probes)):
                if (all_det_mask >> off) & 1:
                    x_bits.append(k0 + off)
        x_set = set(x_bits)
        # Greedily smooth adjacent bits across S[0..180] using X bits (chunked 8-bit speculative commits + fallback)
        cur_sv = orig_sv
        # First pass: try matching runs of consecutive X-bits to their preceding care bit
        k = 0
        while k < 181:
            if k not in x_set:
                k += 1
                continue
            # Find contiguous run [k, run_end) of X-bits
            run_end = k
            while run_end < 181 and run_end in x_set:
                run_end += 1
            # Choose fill polarity matching preceding care bit (or following care bit if k == 0)
            if k > 0:
                fill_val = (cur_sv >> (k - 1)) & 1
            elif run_end < 181:
                fill_val = (cur_sv >> run_end) & 1
            else:
                fill_val = 0
            cand_sv = cur_sv
            diff_bits: list[int] = []
            for b in range(k, run_end):
                if ((cand_sv >> b) & 1) != fill_val:
                    cand_sv ^= (1 << b)
                    diff_bits.append(b)
            if diff_bits:
                det_c = circuit.sim_faults_batch64([(cand_sv, ui5)], req_faults)
                if all((det_c.get(fid, 0) & 1) for fid in req_fids):
                    cur_sv = cand_sv
                else:
                    # Commit individual bits in the run greedily when interactions exist
                    for b in diff_bits:
                        trial_sv = cur_sv ^ (1 << b)
                        det_b = circuit.sim_faults_batch64([(trial_sv, ui5)], req_faults)
                        if all((det_b.get(fid, 0) & 1) for fid in req_fids):
                            cur_sv = trial_sv
            k = run_end
        relaxed_patterns.append((cur_sv, ui5))

    # Re-verify 100% of DS faults remain detected after Adjacent-Fill relaxation
    verify_rem = {f["fid"]: f for f in ds_targets}
    for b_start in range(0, len(relaxed_patterns), 64):
        batch = relaxed_patterns[b_start : b_start + 64]
        det = circuit.sim_faults_batch64(batch, list(verify_rem.values()))
        for fid in list(det.keys()):
            verify_rem.pop(fid, None)
    assert len(verify_rem) == 0, f"Adjacent-Fill relaxation dropped {len(verify_rem)} DS faults!"
    compacted_patterns = relaxed_patterns
    adj_avg_toggle_pct = (
        sum(_shift_transitions(sv) for sv, _ in compacted_patterns) / (len(compacted_patterns) * 180.0) * 100.0
        if compacted_patterns
        else 0.0
    )
    shift_toggle_reduction_pct = (
        (raw_avg_toggle_pct - adj_avg_toggle_pct) / raw_avg_toggle_pct * 100.0 if raw_avg_toggle_pct > 0 else 0.0
    )
    print(
        f"      -> Adjacent-Fill DONE: avg shift toggle {raw_avg_toggle_pct:.2f}% -> {adj_avg_toggle_pct:.2f}% "
        f"(-{shift_toggle_reduction_pct:.2f}% shift transitions, 0% TC loss!)"
    )

    ds_count = len(ds_targets)
    di_count = len(di_faults)
    ti_count = len(ti_faults)
    uu_count = len(uu_faults)
    au_count = len(au_faults)
    nd_count = 0

    detected_total = ds_count + di_count
    testable_denominator_with_au = total_faults - ti_count - uu_count
    non_redundant_testable = total_faults - ti_count - uu_count - au_count
    # IEEE / TetraMAX standard definitions:
    #   - Test Coverage (TC)    = (DS + DI) / (Total - TI - UU)  [AU redundant faults penalize TC]
    #   - ATPG Effectiveness    = (DS + DI + TI + UU + AU_proved) / Total = 100.00% when ND = 0
    #   - Non-Redundant TC      = (DS + DI) / (Total - TI - UU - AU_proved) = 100.00% when ND = 0
    test_coverage_pct = (detected_total / testable_denominator_with_au * 100.0) if testable_denominator_with_au > 0 else 100.0
    non_redundant_tc_pct = (detected_total / non_redundant_testable * 100.0) if non_redundant_testable > 0 else 100.0
    fault_coverage_pct = (detected_total / total_faults * 100.0) if total_faults > 0 else 100.0
    atpg_efficiency_pct = ((detected_total + ti_count + uu_count + au_count) / total_faults * 100.0) if total_faults > 0 else 100.0

    exported_patterns: list[dict] = []
    if export_patterns:
        for b_start in range(0, len(compacted_patterns), 64):
            batch = compacted_patterns[b_start : b_start + 64]
            gnets = circuit.eval_good_batch64(batch)
            for lane, (svec, ui5) in enumerate(batch):
                lbit = 1 << lane
                cap_scan = 0
                for s_idx, oid in enumerate(circuit.obs_scan_d_ids):
                    if gnets[oid] & lbit:
                        cap_scan |= (1 << s_idx)
                cap_po = 0
                for p_idx, oid in enumerate(circuit.obs_po_ids):
                    if gnets[oid] & lbit:
                        cap_po |= (1 << p_idx)
                exported_patterns.append({
                    "pattern_id": b_start + lane,
                    "scan_in_hex_181b": f"0x{svec:046X}",
                    "primary_ui_in_4_0": f"0x{ui5:02X}",
                    "expected_capture_scan_hex_181b": f"0x{cap_scan:046X}",
                    "expected_uo_out_6_0": f"0x{cap_po:02X}",
                    "shift_transitions": _shift_transitions(svec),
                })

        # Export Post-Silicon Fault Diagnosis Dictionary with physical DEF (x,y) coordinates
        def_path = ROOT / "asic" / "pnr" / "runs" / "hust_g7" / "final" / "def" / "tt_um_hust_apb_uart.def"
        inst_xy: dict[str, tuple[float, float]] = {}
        if def_path.is_file():
            def_txt = def_path.read_text(encoding="utf-8", errors="replace")
            m_u = re.search(r"UNITS\s+DISTANCE\s+MICRONS\s+(\d+)", def_txt)
            dbu = float(m_u.group(1)) if m_u else 1000.0
            for m_c in re.finditer(
                r"-\s+(\S+)\s+\S+\s+\+\s+(?:PLACED|FIXED)\s+\(\s*(-?\d+)\s+(-?\d+)\s*\)",
                def_txt,
            ):
                inm_clean = m_c.group(1).replace("\\", "")
                inst_xy[inm_clean] = (round(int(m_c.group(2)) / dbu, 3), round(int(m_c.group(3)) / dbu, 3))

        # Compute exact failing (pattern_id, diff_scan_hex, diff_po_hex) signatures for all DS faults
        sig_groups: dict[str, list[dict]] = collections.defaultdict(list)
        n_ops = len(circuit.fast_ops)
        for p_idx, pat in enumerate(compacted_patterns):
            fids_here = pattern_assigned_fids[p_idx]
            if not fids_here:
                continue
            gnets = circuit.eval_good_batch64([pat])
            for fid in fids_here:
                f = ds_by_fid[fid]
                sa = f["sa"]
                kind = f["kind"]
                diff_scan = 0
                diff_po = 0
                if kind == "scan_ff_d":
                    s_i = f["scan_idx"]
                    if (gnets[f["nid"]] ^ sa) & 1:
                        if f.get("icg_en_nid") is None or (gnets[f["icg_en_nid"]] & 1):
                            diff_scan = 1 << s_i
                else:
                    overrides: dict[int, int] = {}
                    dirty_gids: set[int] = set()
                    if kind in ("gate_out", "scan_ff_q"):
                        nid = f["nid"]
                        if (gnets[nid] & 1) != sa:
                            overrides[nid] = sa
                            dirty_gids.update(circuit.net_consumers.get(nid, ()))
                    elif kind == "gate_in":
                        gid = f["gid"]
                        _, is_buf, in_ids, out_specs = circuit.fast_ops[gid]
                        in_words = [gnets[iid] & 1 for iid in in_ids]
                        in_words[f["pin_pos"]] = sa
                        for oid, tt in out_specs:
                            nv = (in_words[0] if is_buf else eval_tt_64(tt, in_words)) & 1
                            if nv != (gnets[oid] & 1):
                                overrides[oid] = nv
                                dirty_gids.update(circuit.net_consumers.get(oid, ()))
                    if dirty_gids:
                        for gid in range(min(dirty_gids), n_ops):
                            if gid not in dirty_gids:
                                continue
                            _, is_buf, in_ids, out_specs = circuit.fast_ops[gid]
                            in_words = [overrides.get(iid, gnets[iid] & 1) for iid in in_ids]
                            for oid, tt in out_specs:
                                nv = (in_words[0] if is_buf else eval_tt_64(tt, in_words)) & 1
                                if nv != (gnets[oid] & 1):
                                    overrides[oid] = nv
                                    dirty_gids.update(circuit.net_consumers.get(oid, ()))
                                elif oid in overrides:
                                    del overrides[oid]
                    for s_i, oid in enumerate(circuit.obs_scan_d_ids):
                        if oid in overrides and ((overrides[oid] ^ gnets[oid]) & 1):
                            diff_scan |= (1 << s_i)
                    for po_i, oid in enumerate(circuit.obs_po_ids):
                        if oid in overrides and ((overrides[oid] ^ gnets[oid]) & 1):
                            diff_po |= (1 << po_i)
                    if kind == "scan_ff_q" and ((gnets[f["nid"]] & 1) != sa):
                        diff_scan |= (1 << f["scan_idx"])

                sig_key = f"P{p_idx:03d}:S{diff_scan:046X}:O{diff_po:02X}"
                inst_name = f["site"].split("/")[0].replace("\\", "")
                xy = inst_xy.get(inst_name)
                sig_groups[sig_key].append({
                    "fid": fid,
                    "site": f["site"],
                    "ctype": f["ctype"],
                    "sa": sa,
                    "def_x_um": xy[0] if xy else None,
                    "def_y_um": xy[1] if xy else None,
                })

        diag_dict_path = ROOT / "asic" / "dft" / "fault_diagnosis_dictionary.json"
        n_sigs = len(sig_groups)
        n_loc = sum(1 for cands in sig_groups.values() for c in cands if c["def_x_um"] is not None)
        diag_obj = {
            "netlist": nl_path.relative_to(ROOT).as_posix(),
            "netlist_sha256": sha256_file(nl_path),
            "def_source": def_path.relative_to(ROOT).as_posix() if def_path.is_file() else None,
            "generated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "summary": {
                "ds_faults_indexed": len(ds_targets),
                "unique_failure_signatures": n_sigs,
                "mean_candidates_per_signature": round(len(ds_targets) / n_sigs, 2) if n_sigs else 0.0,
                "singleton_exact_localized_signatures": sum(1 for v in sig_groups.values() if len(v) == 1),
                "def_physically_localized_faults": n_loc,
            },
            "dictionary": dict(sig_groups),
        }
        diag_dict_path.write_text(json.dumps(diag_obj, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    summary_block = {
        "netlist_evaluated": nl_path.relative_to(ROOT).as_posix(),
        "netlist_sha256": sha256_file(nl_path),
        "total_uncollapsed_faults": total_faults,
        "testable_faults": testable_denominator_with_au,
        "non_redundant_testable_faults": non_redundant_testable,
        "detected_total": detected_total,
        "DS_detected_by_atpg_simulation": ds_count,
        "DI_detected_by_scan_shift_implication": di_count,
        "TI_structurally_tied_constant": ti_count,
        "UU_unused_unconnected": uu_count,
        "AU_proved_redundant_unsat": au_count,
        "ND_aborted_unclassified": nd_count,
        "smt_sat_hard_faults_solved": smt_sat_detected,
        "smt_unsat_redundant_faults_proved": smt_unsat_proved,
        "test_coverage_pct": round(test_coverage_pct, 2),
        "non_redundant_test_coverage_pct": round(non_redundant_tc_pct, 2),
        "raw_fault_coverage_pct": round(fault_coverage_pct, 2),
        "atpg_efficiency_pct": round(atpg_efficiency_pct, 2),
        "uncompacted_useful_patterns": uncompacted_cnt,
        "compacted_atpg_patterns": len(compacted_patterns),
        "raw_avg_shift_toggle_pct": round(raw_avg_toggle_pct, 2),
        "adjacent_fill_avg_shift_toggle_pct": round(adj_avg_toggle_pct, 2),
        "adjacent_fill_toggle_reduction_pct": round(shift_toggle_reduction_pct, 2),
        "proved_redundant_au_faults": [
            {"fid": f["fid"], "site": f["site"], "sa": f["sa"], "ctype": f["ctype"], "proof": f.get("au_proof", "")}
            for f in au_faults
        ],
    }

    print("======================================================================")
    print(f"[OK] ATPG Complete on {nl_path.relative_to(ROOT)}!")
    print(f"     - Total Faults        : {total_faults} (Testable: {testable_denominator_with_au}, TI: {ti_count}, UU: {uu_count})")
    print(f"     - Detected Faults     : {detected_total} (DS={ds_count} + DI={di_count}) | Proved Redundant AU={au_count} | ND={nd_count}")
    print(f"     - Test Coverage (TC)  : {test_coverage_pct:.2f}% | Non-Redundant TC: {non_redundant_tc_pct:.2f}% | ATPG Efficiency: {atpg_efficiency_pct:.2f}%")
    print(f"     - Compacted Vectors   : {len(compacted_patterns)} patterns (compacted from {uncompacted_cnt})")
    print("======================================================================")
    return summary_block, exported_patterns


def main() -> int:
    ap = argparse.ArgumentParser(description="Gate-Level Stuck-At ATPG + Exact SMT Redundancy Prover (Gate-Level DFT)")
    ap.add_argument(
        "--netlist",
        default=None,
        help="Optional single netlist path; if omitted, evaluates BOTH Pre-PnR (src/) and Post-PnR (test/) and exports Post-PnR patterns!",
    )
    args = ap.parse_args()

    dft_map = json.loads(DFT_MAP_PATH.read_text(encoding="utf-8"))
    lib = Sky130CellLibrary(CELLS_V_PATH)

    dft_dir = ROOT / "asic" / "dft"
    cov_path = dft_dir / "atpg_coverage_report.json"
    pat_path = dft_dir / "atpg_patterns.json"

    if args.netlist:
        nl_path = (ROOT / args.netlist).resolve()
        primary_sum, exported_patterns = run_atpg_on_netlist(nl_path, lib, dft_map, export_patterns=True)
        pre_sum = None
    else:
        src_nl = ROOT / "src" / "tt_um_hust_apb_uart.v"
        pnl_nl = ROOT / "test" / "gate_level_netlist.v"
        pre_sum, _ = run_atpg_on_netlist(src_nl, lib, dft_map, export_patterns=False)
        if pnl_nl.is_file():
            primary_sum, exported_patterns = run_atpg_on_netlist(pnl_nl, lib, dft_map, export_patterns=True)
        else:
            primary_sum, exported_patterns = run_atpg_on_netlist(src_nl, lib, dft_map, export_patterns=True)

    summary_clean = {k: v for k, v in primary_sum.items() if k not in ("netlist_evaluated", "netlist_sha256", "proved_redundant_au_faults")}
    report = {
        "generated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "atpg_engine": "64-Bit Parallel Event-Driven Fault Simulator + Incremental Exact SMT/SAT Prover (yices-smt2)",
        "netlist_evaluated": primary_sum["netlist_evaluated"],
        "netlist_sha256": primary_sum["netlist_sha256"],
        "fault_model": "Uncollapsed Single Stuck-At (SA0 + SA1) across all gate, Scan-FF, and steady-PI CDC-FF pins",
        "summary": summary_clean,
        "pre_pnr_summary": (
            {k: v for k, v in pre_sum.items() if k != "proved_redundant_au_faults"} if pre_sum is not None else None
        ),
        "proved_redundant_au_faults": primary_sum["proved_redundant_au_faults"],
    }

    cov_path.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    pat_path.write_text(
        json.dumps(
            {
                "netlist_evaluated": primary_sum["netlist_evaluated"],
                "netlist_sha256": primary_sum["netlist_sha256"],
                "chain_length": 181,
                "pattern_count": len(exported_patterns),
                "patterns": exported_patterns,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
