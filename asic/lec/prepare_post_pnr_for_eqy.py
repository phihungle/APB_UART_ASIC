#!/usr/bin/env python3
"""Verify ICG/lockup structural preconditions and prepare gate-level netlists for Yosys EQY."""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
POWER_PINS = {"VPWR", "VGND", "VPB", "VNB", "KAPWR"}


def verilog_ident(name: str) -> str:
    if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_$]*", name):
        return name
    return f"\\{name} "


def expand_verilog_lhs_rhs(expr: str) -> list[str]:
    expr = expr.strip()
    if expr.startswith("{") and expr.endswith("}"):
        parts = [p.strip() for p in expr[1:-1].split(",") if p.strip()]
    else:
        parts = [expr]
    out: list[str] = []
    for p in parts:
        p_clean = p.lstrip("\\").strip()
        m_rng = re.fullmatch(r"(\S+)\[(\d+):(\d+)\]", p_clean)
        if m_rng:
            base, hi, lo = m_rng.group(1), int(m_rng.group(2)), int(m_rng.group(3))
            step = -1 if hi >= lo else 1
            for b in range(hi, lo + step, step):
                out.append(f"{base}[{b}]")
        elif p_clean in ("ui_in", "uo_out", "uio_in", "uio_out", "uio_oe"):
            for b in range(7, -1, -1):
                out.append(f"{p_clean}[{b}]")
        else:
            out.append(p_clean)
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", default=None, help="Input gate-level netlist (defaults to test/gate_level_netlist.v)")
    ap.add_argument("output", nargs="?", default=None, help="Output EQY-ready Verilog path")
    args = ap.parse_args()

    in_path = pathlib.Path(args.input) if args.input else (ROOT / "test" / "gate_level_netlist.v")
    if not in_path.is_absolute():
        in_path = ROOT / in_path
    out_path = pathlib.Path(args.output) if args.output else (ROOT / "asic" / "lec" / "post_pnr_for_eqy.v")
    if not out_path.is_absolute():
        out_path = ROOT / out_path

    map_path = ROOT / "asic" / "dft" / "scan_chain_map.json"
    dft_map = json.loads(map_path.read_text(encoding="utf-8"))
    inst_to_rtl_q: dict[str, str] = {}
    for e in dft_map["scan_chain"]:
        inst_to_rtl_q[e["instance_name"]] = e["rtl_signal"]
    for c in dft_map["cdc_excluded_ffs"]:
        inst_to_rtl_q[c["instance_name"]] = c["rtl_signal"]

    raw = in_path.read_text(encoding="utf-8")
    raw = re.sub(r"//.*", "", raw)
    raw = re.sub(r"/\*.*?\*/", "", raw, flags=re.S)

    inst_re = re.compile(r"\b(sky130_fd_sc_hd__\w+)\s+(\\?\S+)\s*\(([^;]*?)\)\s*;", re.S)
    assign_re = re.compile(r"\bassign\s+([^=;]+?)\s*=\s*([^;]+?)\s*;")
    port_expr_re = re.compile(r"^(?:ui_in|uo_out|uio_in|uio_out|uio_oe)\[\d+\]$|^(?:clk|rst_n|ena)$")

    parsed_cells: list[tuple[str, str, dict[str, str]]] = []
    q_net_remap: dict[str, str] = {}
    port_q_assigns: list[tuple[str, str]] = []

    for m in inst_re.finditer(raw):
        ctype = m.group(1)
        iname = m.group(2).strip().lstrip("\\")
        body = m.group(3)
        if any(
            ctype.startswith(p)
            for p in (
                "sky130_fd_sc_hd__decap",
                "sky130_fd_sc_hd__fill",
                "sky130_fd_sc_hd__tap",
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
        if iname in inst_to_rtl_q and "Q" in conns:
            orig_q = conns["Q"]
            rtl_q = inst_to_rtl_q[iname]
            if port_expr_re.match(orig_q):
                conns["Q"] = rtl_q
                port_q_assigns.append((orig_q, rtl_q))
            else:
                q_net_remap[orig_q] = rtl_q
        parsed_cells.append((ctype, iname, conns))

    assigns: list[tuple[str, str]] = list(port_q_assigns)
    for am in assign_re.finditer(raw):
        lhs_bits = expand_verilog_lhs_rhs(am.group(1))
        rhs_bits = expand_verilog_lhs_rhs(am.group(2))
        if len(lhs_bits) != len(rhs_bits):
            raise RuntimeError(f"Mismatched assign width: {am.group(0)!r} ({len(lhs_bits)} vs {len(rhs_bits)})")
        for lhs, rhs in zip(lhs_bits, rhs_bits):
            if lhs in POWER_PINS or rhs in POWER_PINS:
                continue
            assigns.append((q_net_remap.get(lhs, lhs), q_net_remap.get(rhs, rhs)))

    # Apply q_net_remap uniformly across all cell pin connections
    norm_cells: list[tuple[str, str, dict[str, str]]] = []
    for ctype, iname, conns in parsed_cells:
        norm_cells.append((ctype, iname, {p: q_net_remap.get(n, n) for p, n in conns.items()}))

    # Build buffer/inverter trace table & combinational fanin graph for structural precondition verification
    buf_parent: dict[str, tuple[str, int]] = {}  # net -> (src_net, polarity +1/-1)
    comb_fanin: dict[str, list[str]] = {}
    for lhs, rhs in assigns:
        buf_parent[lhs] = (rhs, 1)
        comb_fanin[lhs] = [rhs]

    icg_by_gclk: dict[str, dict] = {}
    for ctype, iname, conns in norm_cells:
        if ctype.startswith(("sky130_fd_sc_hd__buf_", "sky130_fd_sc_hd__clkbuf_", "sky130_fd_sc_hd__dly")):
            if "X" in conns and "A" in conns:
                buf_parent[conns["X"]] = (conns["A"], 1)
        elif ctype.startswith(("sky130_fd_sc_hd__inv_", "sky130_fd_sc_hd__clkinv_")):
            if "Y" in conns and "A" in conns:
                buf_parent[conns["Y"]] = (conns["A"], -1)
        if not ctype.startswith((
            "sky130_fd_sc_hd__df",
            "sky130_fd_sc_hd__sdf",
            "sky130_fd_sc_hd__sdlclkp_",
            "sky130_fd_sc_hd__dlxtn_",
        )):
            outs = [conns[p] for p in ("X", "Y", "HI", "LO") if p in conns]
            ins = [v for p, v in conns.items() if p not in ("X", "Y", "HI", "LO")]
            for o in outs:
                comb_fanin[o] = ins

    def trace_buf_root(net: str) -> tuple[str, int]:
        cur = net
        pol = 1
        seen: set[str] = set()
        while cur in buf_parent and cur not in seen:
            seen.add(cur)
            src, p = buf_parent[cur]
            pol *= p
            cur = src
        return cur, pol

    def cone_contains_clk(start_net: str) -> bool:
        stack = [start_net]
        seen: set[str] = set()
        while stack:
            n = stack.pop()
            if n == "clk":
                return True
            for inp in comb_fanin.get(n, ()):
                if inp not in seen:
                    seen.add(inp)
                    stack.append(inp)
        return False

    def is_tm0_zero_sce(root_net: str, pol: int, depth: int = 0) -> bool:
        """Verify structurally that root_net is forced to 0 identically when ui_in[7]==0
        (either directly AND-gated by ui_in[7], or an OR2 of two nets that are each ui_in[7]-gated)."""
        if pol != 1 or depth > 4:
            return False
        for ctype, iname, conns in norm_cells:
            if conns.get("X") != root_net:
                continue
            if ctype.startswith("sky130_fd_sc_hd__and2_"):
                a_r, a_p = trace_buf_root(conns.get("A", ""))
                b_r, b_p = trace_buf_root(conns.get("B", ""))
                if (a_r == "ui_in[7]" and a_p == 1) or (b_r == "ui_in[7]" and b_p == 1):
                    return True
            elif ctype.startswith("sky130_fd_sc_hd__or2_"):
                a_r, a_p = trace_buf_root(conns.get("A", ""))
                b_r, b_p = trace_buf_root(conns.get("B", ""))
                if is_tm0_zero_sce(a_r, a_p, depth + 1) and is_tm0_zero_sce(b_r, b_p, depth + 1):
                    return True
        return False

    for ctype, iname, conns in norm_cells:
        if ctype.startswith("sky130_fd_sc_hd__sdlclkp_"):
            clk_root, clk_pol = trace_buf_root(conns["CLK"])
            if clk_root != "clk" or clk_pol != 1:
                raise RuntimeError(
                    f"[EQY ICG PRECONDITION FAIL] {iname}.CLK traces to ({clk_root!r}, pol={clk_pol}), expected ('clk', +1)"
                )
            if cone_contains_clk(conns["GATE"]) or cone_contains_clk(conns["SCE"]):
                raise RuntimeError(f"[EQY ICG PRECONDITION FAIL] {iname} GATE/SCE has combinational path from clk!")
            sce_root, sce_pol = trace_buf_root(conns["SCE"])
            icg_by_gclk[conns["GCLK"]] = {
                "inst": iname,
                "gate": conns["GATE"],
                "sce_root": sce_root,
                "sce_pol": sce_pol,
                "sce_tm0_zero": is_tm0_zero_sce(sce_root, sce_pol),
            }

    # Build forward fanout table to verify Lockup Latches (dlxtn_*) ONLY drive .SCD scan pins
    net_fanout: dict[str, list[tuple[str, str, str]]] = {}  # net -> [(ctype, iname, pin)]
    assign_children: dict[str, list[str]] = {}
    for lhs, rhs in assigns:
        assign_children.setdefault(rhs, []).append(lhs)
    for ctype, iname, conns in norm_cells:
        for p, n in conns.items():
            if p not in ("X", "Y", "HI", "LO", "Q", "GCLK"):
                net_fanout.setdefault(n, []).append((ctype, iname, p))

    def verify_only_scd_fanout(start_net: str, lkp_name: str) -> None:
        stack = [start_net]
        seen: set[str] = set()
        scd_hits = 0
        while stack:
            cur = stack.pop()
            if cur in seen:
                continue
            seen.add(cur)
            if port_expr_re.match(cur):
                raise RuntimeError(f"[EQY LOCKUP FAIL] {lkp_name}.Q reaches top-level port {cur}!")
            for ch in assign_children.get(cur, ()):
                stack.append(ch)
            for c_t, c_i, c_p in net_fanout.get(cur, ()):
                if c_t.startswith(("sky130_fd_sc_hd__buf_", "sky130_fd_sc_hd__clkbuf_", "sky130_fd_sc_hd__dly")):
                    # Follow buffer chain (e.g. if resizer buffered .SCD)
                    for _, ci2, cn2 in norm_cells:
                        if ci2 == c_i and "X" in cn2:
                            stack.append(cn2["X"])
                            break
                elif c_t.startswith(("sky130_fd_sc_hd__sdfrtp_", "sky130_fd_sc_hd__sdfstp_")) and c_p == "SCD":
                    scd_hits += 1
                else:
                    raise RuntimeError(
                        f"[EQY LOCKUP FAIL] {lkp_name}.Q reaches non-SCD sink {c_i}.{c_p} ({c_t})!"
                    )
        if scd_hits != 1:
            raise RuntimeError(f"[EQY LOCKUP FAIL] {lkp_name}.Q expected 1 .SCD sink, found {scd_hits}")

    kept_cells: list[tuple[str, str, dict[str, str]]] = []
    net_set: set[str] = set()
    folded_ff_count = 0
    verified_lockup_count = 0

    def reg_net(n: str) -> None:
        if not port_expr_re.match(n) and n not in ("1'b0", "1'b1"):
            net_set.add(n)

    for lhs, rhs in assigns:
        reg_net(lhs)
        reg_net(rhs)

    for ctype, iname, conns in norm_cells:
        if ctype.startswith("sky130_fd_sc_hd__sdlclkp_"):
            # Verified above; folded into downstream synchronous FFs below
            continue
        if ctype.startswith("sky130_fd_sc_hd__dlxtn_"):
            g_root, g_pol = trace_buf_root(conns["GATE_N"])
            if g_pol != 1 or (g_root not in icg_by_gclk and g_root != "clk"):
                raise RuntimeError(
                    f"[EQY LOCKUP CLK FAIL] {iname}.GATE_N traces to ({g_root!r}, pol={g_pol})"
                )
            verify_only_scd_fanout(conns["Q"], iname)
            reg_net(conns["Q"])
            reg_net(conns["D"])
            kept_cells.append(("sky130_fd_sc_hd__buf_1", f"_eqy_lkp_buf_{iname}_", {"A": conns["D"], "X": conns["Q"]}))
            verified_lockup_count += 1
            continue
        if ctype.startswith(("sky130_fd_sc_hd__sdfrtp_", "sky130_fd_sc_hd__sdfstp_")):
            c_root, c_pol = trace_buf_root(conns["CLK"])
            if c_pol != 1:
                raise RuntimeError(f"[EQY CLK POLARITY FAIL] {iname}.CLK inverted (root={c_root})")
            if c_root in icg_by_gclk:
                icg_info = icg_by_gclk[c_root]
                ff_sce_root, ff_sce_pol = trace_buf_root(conns["SCE"])
                same_sce = (ff_sce_root, ff_sce_pol) == (icg_info["sce_root"], icg_info["sce_pol"])
                both_tm0_zero = icg_info.get("sce_tm0_zero", False) and is_tm0_zero_sce(ff_sce_root, ff_sce_pol)
                if not (same_sce or both_tm0_zero):
                    raise RuntimeError(
                        f"[EQY ICG SCE MISMATCH] {iname}.SCE ({ff_sce_root}) != {icg_info['inst']}.SCE ({icg_info['sce_root']}) and not both ui_in[7]-gated"
                    )
                mux_out = f"_eqy_icg_d_{iname}_"
                mux_conns = {
                    "A0": conns["Q"],
                    "A1": conns["D"],
                    "S": icg_info["gate"],
                    "X": mux_out,
                }
                for v in mux_conns.values():
                    reg_net(v)
                kept_cells.append(("sky130_fd_sc_hd__mux2_1", f"_eqy_icg_mux_{iname}_", mux_conns))
                new_conns = dict(conns)
                new_conns["CLK"] = "clk"
                new_conns["D"] = mux_out
                for v in new_conns.values():
                    reg_net(v)
                kept_cells.append((ctype, iname, new_conns))
                folded_ff_count += 1
                continue
        elif ctype.startswith(("sky130_fd_sc_hd__dfrtp_", "sky130_fd_sc_hd__dfstp_")):
            c_root, c_pol = trace_buf_root(conns["CLK"])
            if c_root != "clk" or c_pol != 1:
                raise RuntimeError(f"[EQY CDC CLK FAIL] {iname}.CLK traces to ({c_root}, pol={c_pol})")

        for v in conns.values():
            reg_net(v)
        kept_cells.append((ctype, iname, conns))

    def fmt_expr(n: str) -> str:
        if port_expr_re.match(n) or n in ("1'b0", "1'b1"):
            return n
        return verilog_ident(n)

    lines = [
        "module tt_um_hust_apb_uart (",
        "    input  wire [7:0] ui_in,",
        "    output wire [7:0] uo_out,",
        "    input  wire [7:0] uio_in,",
        "    output wire [7:0] uio_out,",
        "    output wire [7:0] uio_oe,",
        "    input  wire       ena,",
        "    input  wire       clk,",
        "    input  wire       rst_n",
        ");",
    ]
    for w in sorted(net_set):
        lines.append(f"    wire {verilog_ident(w)};")
    for lhs, rhs in assigns:
        lines.append(f"    assign {fmt_expr(lhs)} = {fmt_expr(rhs)};")
    for ctype, iname, conns in kept_cells:
        p_strs = [f".{p}({fmt_expr(n)})" for p, n in sorted(conns.items())]
        lines.append(f"    {ctype} {verilog_ident(iname)} ( {', '.join(p_strs)} );")
    lines.append("endmodule")

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(
        f"[EQY PREP OK] {in_path.relative_to(ROOT)} -> {out_path.relative_to(ROOT)} | "
        f"Verified {len(icg_by_gclk)} sdlclkp ICGs, {verified_lockup_count} dlxtn Lockups & {folded_ff_count} gated Scan FFs (0 structural violations)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
