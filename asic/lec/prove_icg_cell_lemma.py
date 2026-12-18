#!/usr/bin/env python3
"""Two-phase SymbiYosys formal equivalence proof for sky130 sdlclkp clock gates and dlxtn lockup latches."""
from __future__ import annotations

import pathlib
import subprocess
import sys
import tempfile

LEC_DIR = pathlib.Path(__file__).resolve().parent

HARNESS_SV = r"""
`default_nettype none

module sky130_sdlclkp_exact (
    input  wire CLK,
    input  wire GATE,
    input  wire SCE,
    output wire GCLK
);
    // Exact gate/latch topology of sky130_fd_sc_hd__sdlclkp_1/_2 from sky130_fd_sc_hd.v:
    //   not(clkn, CLK); nor(sce_gate, GATE, SCE); dlatch_p(m0, sce_gate, clkn); not(m0n, m0); and(GCLK, m0n, CLK);
    wire clkn     = ~CLK;
    wire sce_gate = ~(GATE | SCE);
    reg  m0;
    always @(*) begin
        if (clkn) m0 = sce_gate;
    end
    wire m0n = ~m0;
    assign GCLK = m0n & CLK;
endmodule

module sky130_dlxtn_exact (
    input  wire D,
    input  wire GATE_N,
    output wire Q
);
    // Exact active-low transparent latch topology of sky130_fd_sc_hd__dlxtn_1:
    //   Transparent when GATE_N == 0 (CLK == 0); latched/frozen when GATE_N == 1 (GCLK == 1)
    reg iq;
    always @(*) begin
        if (!GATE_N) iq = D;
    end
    assign Q = iq;
endmodule

module icg_cell_lemma_miter (
    input wire subcycle_tick,
    input wire in_gate,
    input wire in_sce,
    input wire in_d,
    input wire in_d2,
    input wire in_scd,
    input wire in_rst_n
);
    // Explicit 2-phase physical clock waveform: CLK toggles 0 -> 1 -> 0 -> 1 on each subcycle_tick
    reg r_clk = 1'b0;
    reg f_init = 1'b0;
    always @(posedge subcycle_tick) begin
        f_init <= 1'b1;
        r_clk  <= ~r_clk;
    end

    always @(*) begin
        if (!f_init) begin
            assume (r_clk == 1'b0);
            assume (in_rst_n == 1'b0);
        end
    end

    // Synchronous inputs (GATE, SCE, D, D2, SCD) transition at posedge CLK (when r_clk: 0 -> 1)
    // and hold steady across the CLK=0 transparent latch setup phase (guaranteed by STA setup/hold checks)
    reg sync_gate = 1'b0;
    reg sync_sce  = 1'b0;
    reg sync_d    = 1'b0;
    reg sync_d2   = 1'b0;
    reg sync_scd  = 1'b0;
    always @(posedge subcycle_tick) begin
        if (!in_rst_n) begin
            sync_gate <= 1'b0;
            sync_sce  <= 1'b0;
            sync_d    <= 1'b0;
            sync_d2   <= 1'b0;
            sync_scd  <= 1'b0;
        end else if (!r_clk) begin
            sync_gate <= in_gate;
            sync_sce  <= in_sce;
            sync_d    <= in_d;
            sync_d2   <= in_d2;
            sync_scd  <= in_scd;
        end
    end

    wire gclk;
    sky130_sdlclkp_exact u_icg (
        .CLK  (r_clk),
        .GATE (sync_gate),
        .SCE  (sync_sce),
        .GCLK (gclk)
    );

    // 1. Gate-level ICG + sdfrtp_1 & sdfstp_1 (clocked by physical gated wire gclk)
    reg q_gate_r = 1'b0;
    always @(posedge gclk or negedge in_rst_n) begin
        if (!in_rst_n) q_gate_r <= 1'b0;
        else           q_gate_r <= sync_sce ? sync_scd : sync_d;
    end

    reg q_gate_s = 1'b1;
    always @(posedge gclk or negedge in_rst_n) begin
        if (!in_rst_n) q_gate_s <= 1'b1;
        else           q_gate_s <= sync_sce ? sync_scd : sync_d;
    end

    // 2. Folded synchronous reference (clocked directly by primary r_clk with mux2_1 enable on D)
    wire d_fold_r = sync_gate ? sync_d : q_gold_r;
    reg  q_gold_r = 1'b0;
    always @(posedge r_clk or negedge in_rst_n) begin
        if (!in_rst_n) q_gold_r <= 1'b0;
        else           q_gold_r <= sync_sce ? sync_scd : d_fold_r;
    end

    wire d_fold_s = sync_gate ? sync_d : q_gold_s;
    reg  q_gold_s = 1'b1;
    always @(posedge r_clk or negedge in_rst_n) begin
        if (!in_rst_n) q_gold_s <= 1'b1;
        else           q_gold_s <= sync_sce ? sync_scd : d_fold_s;
    end

    // 3. Negative-Edge Lockup Latch (dlxtn_1) between GCLK domain (q_gate_r) and root CLK domain
    wire lkp_q;
    sky130_dlxtn_exact u_lockup (
        .D      (q_gate_r),
        .GATE_N (gclk),
        .Q      (lkp_q)
    );

    reg q_next_with_lkp = 1'b0;
    always @(posedge r_clk or negedge in_rst_n) begin
        if (!in_rst_n) q_next_with_lkp <= 1'b0;
        else           q_next_with_lkp <= sync_sce ? lkp_q : sync_d2;
    end

    reg q_next_ideal = 1'b0;
    always @(posedge r_clk or negedge in_rst_n) begin
        if (!in_rst_n) q_next_ideal <= 1'b0;
        else           q_next_ideal <= sync_sce ? q_gold_r : sync_d2;
    end

    always @(*) begin
        if (f_init) begin
            LEMMA_ICG_SDFRTP_EQ:       assert (q_gate_r == q_gold_r);
            LEMMA_ICG_SDFSTP_EQ:       assert (q_gate_s == q_gold_s);
            LEMMA_LOCKUP_DOWNSTREAM_EQ: assert (q_next_with_lkp == q_next_ideal);
            // Glitch-free & transparent-before-posedge invariants when r_clk == 0
            if (!r_clk) begin
                LEMMA_ICG_GLITCH_FREE_LOW:     assert (gclk == 1'b0);
                LEMMA_LOCKUP_TRANSPARENT_LOW:  assert (lkp_q == q_gate_r);
            end
        end
    end
endmodule
`default_nettype wire
"""

SBY_CFG = """[options]
mode prove
depth 16
multiclock on

[engines]
smtbmc yices

[script]
read -formal lemma.sv
prep -top icg_cell_lemma_miter

[files]
lemma.sv
"""


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="sby_icg_lemma_") as td:
        tw = pathlib.Path(td)
        (tw / "lemma.sv").write_text(HARNESS_SV, encoding="utf-8")
        sby_p = tw / "lemma.sby"
        sby_p.write_text(SBY_CFG, encoding="utf-8")
        r = subprocess.run(["sby", "-f", "-d", str(tw / "work"), str(sby_p)], cwd=str(tw), capture_output=True, text=True)
        log_txt = ((r.stdout or "") + "\n" + (r.stderr or "")).replace(str(tw), "/tmp/icg_lemma")
        (LEC_DIR / "eqy_icg_cell_lemma.log").write_text(log_txt, encoding="utf-8")
        if r.returncode != 0 or not (tw / "work" / "PASS").is_file():
            print(log_txt)
            raise RuntimeError(f"ICG + Lockup sub-cycle formal lemma failed (rc={r.returncode})")
    print("[VERIFIED] Sub-Cycle Dual-Phase ICG + Lockup Latch Lemma (sdlclkp + dlxtn_1 + sdfrtp/sdfstp): PROVED UNBOUNDED (rc=0)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
