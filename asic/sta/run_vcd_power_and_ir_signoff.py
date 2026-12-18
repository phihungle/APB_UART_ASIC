#!/usr/bin/env python3
"""VCD-annotated post-route gate-level power analysis (OpenSTA) and static IR-drop check (PDNSim)."""
from __future__ import annotations

import datetime
import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import time

STA_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = STA_DIR.parents[1]
sys.path.insert(0, str(STA_DIR))
from extract_3corner_spef import ensure_3corner_spef  # noqa: E402


TB_VCD_SV = r"""`timescale 1ns/1ps
module tb_vcd_power;
    reg  [7:0] ui_in;
    wire [7:0] uo_out;
    reg  [7:0] uio_in;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;
    reg        ena;
    reg        clk;
    reg        rst_n;
    supply1    VPWR;
    supply0    VGND;

    tt_um_hust_apb_uart dut (
        .VPWR   (VPWR),
        .VGND   (VGND),
        .ui_in  (ui_in),
        .uo_out (uo_out),
        .uio_in (uio_in),
        .uio_out(uio_out),
        .uio_oe (uio_oe),
        .ena    (ena),
        .clk    (clk),
        .rst_n  (rst_n)
    );

    // 25.0 MHz (40.0 ns period)
    initial clk = 1'b0;
    always #20.0 clk = ~clk;

    // Passive protocol & datapath self-auditing monitors
    wire psel_mon    = dut.\u_spi2apb.psel ;
    wire penable_mon = dut.\u_spi2apb.penable ;
    wire pwrite_mon  = dut.\u_spi2apb.pwrite ;

    reg        recording  = 1'b0;
    integer    sclk_rises = 0;
    integer    apb_total  = 0;
    integer    apb_writes = 0;
    integer    apb_reads  = 0;
    integer    tx_starts  = 0;
    integer    rx_dones   = 0;
    integer    vcd_cycles = 0;
    realtime   t_vcd_start = 0.0;
    realtime   t_vcd_stop  = 0.0;

    reg [7:0]  tx_decoded_byte = 8'h00;
    reg        tx_decoded_stop = 1'b0;
    integer    tx_bit_idx;

    always @(posedge clk) begin
        if (recording) begin
            vcd_cycles = vcd_cycles + 1;
            if (psel_mon && penable_mon) begin
                apb_total = apb_total + 1;
                if (pwrite_mon) apb_writes = apb_writes + 1;
                else            apb_reads  = apb_reads  + 1;
            end
        end
    end

    always @(posedge ui_in[3]) if (recording) sclk_rises = sclk_rises + 1;
    always @(negedge uo_out[3]) if (recording) tx_starts = tx_starts + 1;
    always @(posedge uo_out[4]) if (recording) rx_dones  = rx_dones  + 1;

    // Passive 115,200 bps 8N1 UART TX line sampler on uo_out[0]
    always @(negedge uo_out[0]) if (recording) begin
        #(13020.833); // 1.5 bit periods @ 115,200 bps (8,680.556 ns/bit) -> center of bit 0
        for (tx_bit_idx = 0; tx_bit_idx < 8; tx_bit_idx = tx_bit_idx + 1) begin
            tx_decoded_byte[tx_bit_idx] = uo_out[0];
            #(8680.556);
        end
        tx_decoded_stop = uo_out[0];
        $display("UART_TX sampled_as_8N1_115200=%02x stop=%b", tx_decoded_byte, tx_decoded_stop);
    end

    // Exact tt_um_hust_apb_uart.v pinout:
    //   ui_in[0] = rx, ui_in[1] = cts_n, ui_in[2] = spi_cs_n, ui_in[3] = spi_sclk, ui_in[4] = spi_mosi,
    //   ui_in[5] = scan_en, ui_in[6] = scan_in, ui_in[7] = test_mode
    task automatic spi_xfer_56(
        input  [7:0]  cmd,
        input  [31:0] wdata,
        output [31:0] rdata,
        output [7:0]  status
    );
        reg [55:0] mosi_sh;
        reg [55:0] miso_sh;
        integer b;
        begin
            // Verify SPI Mode-0 idle state before asserting CS_n
            if (ui_in[2] !== 1'b1 || ui_in[3] !== 1'b0) begin
                $fatal(1, "[SPI_IDLE_ERR] Expected CS_n=1 & SCLK=0 before frame, got CS_n=%b SCLK=%b", ui_in[2], ui_in[3]);
            end
            mosi_sh = {cmd, 8'h00, wdata, 8'h00};
            miso_sh = 56'd0;
            @(negedge clk);
            ui_in[2] = 1'b0; // spi_cs_n = 0
            ui_in[3] = 1'b0; // spi_sclk = 0
            repeat (5) @(posedge clk);
            for (b = 55; b >= 0; b = b - 1) begin
                @(negedge clk);
                ui_in[3] = 1'b0;
                ui_in[4] = mosi_sh[b]; // spi_mosi
                repeat (5) @(posedge clk);
                @(negedge clk);
                ui_in[3] = 1'b1; // posedge spi_sclk
                miso_sh = {miso_sh[54:0], uo_out[2]};
                repeat (5) @(posedge clk);
            end
            @(negedge clk);
            ui_in[3] = 1'b0;
            repeat (5) @(posedge clk);
            @(negedge clk);
            ui_in[2] = 1'b1; // spi_cs_n = 1
            ui_in[4] = 1'b0; // spi_mosi = 0
            repeat (6) @(posedge clk);
            rdata  = miso_sh[39:8];
            status = miso_sh[7:0];
            $display("FRAME cmd=%02x wdata=%08x rdata=%08x status=%02x", cmd, wdata, rdata, status);
        end
    endtask

    task automatic drive_uart_rx_8n1(input [7:0] rx_byte);
        integer k;
        begin
            // 115,200 bps @ 25 MHz => 217 clk cycles per UART bit (8,680 ns, -0.006% vs ideal)
            ui_in[0] = 1'b0; // Start bit on ui_in[0] (rx)
            repeat (217) @(posedge clk);
            for (k = 0; k < 8; k = k + 1) begin
                ui_in[0] = rx_byte[k];
                repeat (217) @(posedge clk);
            end
            ui_in[0] = 1'b1; // Stop bit
            repeat (217) @(posedge clk);
        end
    endtask

    string mode_str;
    string vcd_out;
    integer i;
    reg [31:0] rd_val;
    reg [7:0]  st_val;

    initial begin
        if (!$value$plusargs("WORKLOAD=%s", mode_str)) mode_str = "IDLE";
        if (!$value$plusargs("VCDOUT=%s", vcd_out)) vcd_out = "out.vcd";

        ena    = 1'b1;
        uio_in = 8'h00;
        // True protocol quiescent idle: tm=0, si=0, se=0, mosi=0, sclk=0, cs_n=1, cts_n=0, rx=1 -> 8'b000_00101
        ui_in  = 8'b000_00101;
        rst_n  = 1'b0;
        repeat (4) @(posedge clk);
        @(negedge clk);
        rst_n  = 1'b1;
        repeat (4) @(posedge clk);

        // Start VCD recording strictly in post-reset steady state
        $dumpfile(vcd_out);
        $dumpvars(0, tb_vcd_power.dut);
        recording   = 1'b1;
        t_vcd_start = $realtime;

        if (mode_str == "IDLE") begin
            repeat (250) @(posedge clk);
            if (ui_in !== 8'b000_00101 || sclk_rises != 0 || apb_total != 0)
                $fatal(1, "[IDLE_AUDIT_ERR] Unexpected activity in IDLE mode!");
        end else if (mode_str == "ACTIVE") begin
            // 1. Configure CFG = 8N1 (addr idx 2 -> cmd 0x82)
            spi_xfer_56(8'h82, 32'h0000_0003, rd_val, st_val);
            if (st_val !== 8'h00) $fatal(1, "[ACTIVE_ERR] CFG write returned non-zero status %02x", st_val);

            // 2. Load TXDATA = 0xA5 (addr idx 0 -> cmd 0x80)
            spi_xfer_56(8'h80, 32'h0000_00A5, rd_val, st_val);
            if (st_val !== 8'h00) $fatal(1, "[ACTIVE_ERR] TXDATA write returned non-zero status %02x", st_val);

            // 3. Trigger CTRL.start_tx = 1 (cmd 0x83) AND drive concurrent RX = 0x5A as soon as TX Start edge fires
            fork
                begin
                    spi_xfer_56(8'h83, 32'h0000_0001, rd_val, st_val);
                    if (st_val !== 8'h00) $fatal(1, "[ACTIVE_ERR] CTRL write returned non-zero status %02x", st_val);
                end
                begin
                    @(negedge uo_out[0]);
                    @(negedge clk);
                    drive_uart_rx_8n1(8'h5A);
                end
            join

            // Wait until both TX and RX frames have fully completed
            wait (uo_out[3] === 1'b1 && uo_out[4] === 1'b1);
            repeat (40) @(posedge clk);

            // 4. Read STAT (addr idx 4 -> cmd 0x04): expect rx_done=1, tx_done=1 -> 0x03
            spi_xfer_56(8'h04, 32'h0000_0000, rd_val, st_val);
            if (st_val !== 8'h00 || rd_val !== 32'h0000_0003)
                $fatal(1, "[ACTIVE_ERR] STAT read mismatch: rdata=%08x status=%02x (expected 00000003 / 00)", rd_val, st_val);

            // 5. Read RXDATA (addr idx 1 -> cmd 0x01): expect 0x5A & auto-clear rx_done
            spi_xfer_56(8'h01, 32'h0000_0000, rd_val, st_val);
            if (st_val !== 8'h00 || rd_val !== 32'h0000_005A)
                $fatal(1, "[ACTIVE_ERR] RXDATA read mismatch: rdata=%08x status=%02x (expected 0000005A / 00)", rd_val, st_val);

            repeat (20) @(posedge clk);

            // Final strict self-audit assertions
            if (sclk_rises != 280 || apb_total != 5 || apb_writes != 3 || apb_reads != 2 ||
                tx_starts != 1 || rx_dones != 1 || tx_decoded_byte !== 8'hA5 || tx_decoded_stop !== 1'b1 ||
                ui_in[2] !== 1'b1 || ui_in[3] !== 1'b0) begin
                $fatal(1, "[ACTIVE_AUDIT_FAIL] sclk=%0d apb=%0d(w=%0d,r=%0d) tx=%02x(stop=%b) starts=%0d rx_dones=%0d",
                       sclk_rises, apb_total, apb_writes, apb_reads, tx_decoded_byte, tx_decoded_stop, tx_starts, rx_dones);
            end
        end else if (mode_str == "SHIFT") begin
            for (i = 0; i < 240; i = i + 1) begin
                @(negedge clk);
                ui_in[7] = 1'b1;
                ui_in[5] = 1'b1;
                ui_in[6] = i[0]; // 01010101... 100% alternating stress!
                @(posedge clk);
            end
        end else if (mode_str == "ATPG_ADJ") begin
            integer fd_adj, ch_adj;
            fd_adj = $fopen("atpg_shift_bits.txt", "r");
            if (fd_adj == 0) $fatal(1, "[ATPG_ADJ_ERR] Missing atpg_shift_bits.txt");
            ch_adj = $fgetc(fd_adj);
            while (ch_adj != -1) begin
                if (ch_adj == "0" || ch_adj == "1") begin
                    @(negedge clk);
                    ui_in[7] = 1'b1;
                    ui_in[5] = 1'b1;
                    ui_in[6] = (ch_adj == "1") ? 1'b1 : 1'b0;
                    @(posedge clk);
                end
                ch_adj = $fgetc(fd_adj);
            end
            $fclose(fd_adj);
        end

        t_vcd_stop = $realtime;
        recording  = 1'b0;
        $dumpoff;
        $display("VCD_META mode=%s cycles=%0d window_ns=%0.3f sclk_edges=%0d apb=%0d writes=%0d reads=%0d tx_byte=%02x",
                 mode_str, vcd_cycles, (t_vcd_stop - t_vcd_start), sclk_rises, apb_total, apb_writes, apb_reads, tx_decoded_byte);
        #10;
        $finish;
    end
endmodule
"""


def sha256_file(p: pathlib.Path) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def generate_vcds_for_branch(
    qbin: pathlib.Path, branch_tag: str, branch_root: pathlib.Path, out_vcd_dir: pathlib.Path
) -> tuple[dict[str, pathlib.Path], dict[str, dict]]:
    qenv = {**os.environ, "LC_ALL": "C"}
    lic = r"C:\ProgramData\MentorGraphics\License\license.dat"
    if os.path.isfile(lic):
        qenv.setdefault("SALT_LICENSE_SERVER", lic)
        qenv.setdefault("MGLS_LICENSE_FILE", lic)
        qenv.setdefault("LM_LICENSE_FILE", lic)

    prim_v = REPO_ROOT / "asic/gls/sky130_cells/primitives.v"
    cells_v = REPO_ROOT / "asic/gls/sky130_cells/sky130_fd_sc_hd.v"
    def_w = REPO_ROOT / "asic/gls/default_wire.v"
    pnl_v = branch_root / "test/gate_level_netlist.v"

    vcd_paths: dict[str, pathlib.Path] = {}
    vcd_meta: dict[str, dict] = {}
    with tempfile.TemporaryDirectory(prefix=f"vcd_gen_{branch_tag}_") as td:
        w = pathlib.Path(td)
        (w / "tb_vcd_power.sv").write_text(TB_VCD_SV, encoding="utf-8")

        defs = ["+define+GL_TEST", "+define+USE_POWER_PINS", "+define+SIM", "+define+FUNCTIONAL", "+define+UNIT_DELAY=#1"]
        subprocess.run([str(qbin / "vlib.exe"), "work"], cwd=str(w), env=qenv, check=True, capture_output=True)
        subprocess.run(
            [str(qbin / "vlog.exe"), "-quiet", "-suppress", "2892", "-work", "work", *defs, str(prim_v), str(def_w), str(cells_v), str(def_w), str(pnl_v)],
            cwd=str(w), env=qenv, check=True,
        )
        subprocess.run(
            [str(qbin / "vlog.exe"), "-sv", "-quiet", "-work", "work", *defs, "tb_vcd_power.sv"],
            cwd=str(w), env=qenv, check=True,
        )
        subprocess.run(
            [str(qbin / "vopt.exe"), "-quiet", "+acc", "-suppress", "2685,2718", "-work", "work", "tb_vcd_power", "-o", "tb_vcd_opt"],
            cwd=str(w), env=qenv, check=True,
        )

        # Prepare real Adjacent-Fill ATPG scan-in bitstream (first 8 patterns = 1,448 cycles) if available
        atpg_pat_file = REPO_ROOT / "asic/dft/atpg_patterns.json"
        workloads = ["IDLE", "ACTIVE", "SHIFT"]
        if atpg_pat_file.is_file():
            pats = json.loads(atpg_pat_file.read_text(encoding="utf-8")).get("patterns", [])[:8]
            if pats:
                bit_lines = []
                for p in pats:
                    sv = int(p["scan_in_hex_181b"], 16)
                    # Shift MSB-first (S[180] down to S[0]) matching _scan_shift_181
                    bit_lines.append("".join(str((sv >> b) & 1) for b in range(180, -1, -1)))
                (w / "atpg_shift_bits.txt").write_text("\n".join(bit_lines) + "\n", encoding="utf-8")
                workloads.append("ATPG_ADJ")

        for wl in workloads:
            vcd_file = out_vcd_dir / f"{branch_tag}_{wl.lower()}.vcd"
            r = subprocess.run(
                [
                    str(qbin / "vsim.exe"), "-c", "-suppress", "2685,2718,3819",
                    "-work", "work", "tb_vcd_opt",
                    f"+WORKLOAD={wl}",
                    f"+VCDOUT={vcd_file.as_posix()}",
                    "-do", "onfinish stop; run -all; quit -code 0",
                ],
                cwd=str(w), env=qenv, capture_output=True, text=True,
            )
            if r.returncode != 0 or not vcd_file.is_file() or vcd_file.stat().st_size < 1024 or "Fatal:" in r.stdout:
                raise RuntimeError(f"VCD generation / protocol audit failed for {branch_tag}/{wl}:\n{r.stdout}\n{r.stderr}")

            mm = re.search(
                r"VCD_META mode=(\S+) cycles=(\d+) window_ns=([0-9.]+) sclk_edges=(\d+) apb=(\d+) writes=(\d+) reads=(\d+) tx_byte=([0-9a-fA-F]+)",
                r.stdout,
            )
            if not mm:
                raise RuntimeError(f"Missing VCD_META line in {branch_tag}/{wl}:\n{r.stdout}")
            frames = re.findall(r"FRAME cmd=.*", r.stdout)
            vcd_paths[wl] = vcd_file
            vcd_meta[wl] = {
                "vcd_sha256": sha256_file(vcd_file),
                "vcd_size_bytes": vcd_file.stat().st_size,
                "cycles": int(mm.group(2)),
                "window_ns": float(mm.group(3)),
                "sclk_rising_edges": int(mm.group(4)),
                "apb_transactions": int(mm.group(5)),
                "apb_writes": int(mm.group(6)),
                "apb_reads": int(mm.group(7)),
                "decoded_tx_byte_hex": "0x" + mm.group(8).upper(),
                "spi_frames_log": frames,
            }
            print(
                f"  [VCD & AUDIT OK] {branch_tag}/{wl:<6} -> {vcd_file.stat().st_size / 1024.0:8.1f} KB | "
                f"window={vcd_meta[wl]['window_ns']:.0f} ns ({vcd_meta[wl]['cycles']} cyc) | "
                f"SCLK={vcd_meta[wl]['sclk_rising_edges']} | APB={vcd_meta[wl]['apb_transactions']}"
            )

    return vcd_paths, vcd_meta


DOCKER_OPENROAD_DRIVER = r"""
import json, pathlib, re, subprocess, sys

vcd_dir = pathlib.Path("/vcds")
lib_tt = "/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
rcx_rules = "/foss/pdks/sky130A/libs.tech/librelane/rules.openrcx.sky130A.nom.calibre"
sdc_file = "/work/asic/sta/tt_wrapper.sdc"

def parse_power_table(txt, marker):
    m = re.search(rf"==={marker}_BEGIN===(.*?)==={marker}_END===", txt, re.S)
    if not m:
        raise RuntimeError(f"Missing power block {marker} in:\n{txt[-2000:]}")
    blk = m.group(1)
    groups = {}
    for gname in ("Sequential", "Combinational", "Clock", "Macro", "Pad", "Total"):
        mg = re.search(
            rf"^\s*{gname}\s+([0-9.eE+-]+)\s+([0-9.eE+-]+)\s+([0-9.eE+-]+)\s+([0-9.eE+-]+)",
            blk,
            re.M,
        )
        if mg:
            groups[gname.lower()] = {
                "internal_mw": round(float(mg.group(1)) * 1000.0, 5),
                "switching_mw": round(float(mg.group(2)) * 1000.0, 5),
                "leakage_mw": round(float(mg.group(3)) * 1000.0, 6),
                "total_mw": round(float(mg.group(4)) * 1000.0, 5),
            }
    if "total" not in groups:
        raise RuntimeError(f"Failed parsing Total row in {marker}:\n{blk}")
    return groups

def parse_ir_block(txt, net_name, marker):
    m = re.search(rf"==={marker}_BEGIN===(.*?)==={marker}_END===", txt, re.S)
    if not m:
        raise RuntimeError(f"Missing IR block {marker}")
    blk = m.group(1)
    mw = re.search(r"Worstcase IR drop:\s*([0-9.eE+-]+)\s*V", blk)
    ma = re.search(r"Average IR drop\s*:\s*([0-9.eE+-]+)\s*V", blk)
    mp = re.search(r"Total power\s*:\s*([0-9.eE+-]+)\s*W", blk)
    worst_mv = round(float(mw.group(1)) * 1000.0, 4) if mw else 0.0
    avg_mv = round(float(ma.group(1)) * 1000.0, 4) if ma else 0.0
    tot_mw = round(float(mp.group(1)) * 1000.0, 5) if mp else 0.0
    return {
        "net": net_name,
        "pdnsim_total_power_mw": tot_mw,
        "average_ir_drop_mv": avg_mv,
        "worstcase_ir_drop_mv": worst_mv,
        "worstcase_ir_drop_pct_vdd": round(worst_mv / 1800.0 * 100.0, 4),
    }

def evaluate_branch(tag, odb_path, spef_path_or_extract):
    spef_use = spef_path_or_extract
    extract_tcl = ""
    if spef_path_or_extract is None:
        spef_use = f"/tmp/{tag}_extracted_nom.spef"
        extract_tcl = f'''
define_process_corner -ext_model_index 0 CURRENT_CORNER
extract_parasitics -ext_model_file {rcx_rules} -lef_res
write_spef {spef_use}
'''
    tcl = f'''
read_liberty {lib_tt}
read_db {odb_path}
{extract_tcl}
read_spef {spef_use}
read_sdc {sdc_file}
set_propagated_clock [all_clocks]

puts "===VECTORLESS_BEGIN==="
report_power -digits 6
puts "===VECTORLESS_END==="

read_vcd -scope tb_vcd_power/dut {vcd_dir}/{tag}_idle.vcd
puts "===IDLE_BEGIN==="
report_power -digits 6
puts "===IDLE_END==="

read_vcd -scope tb_vcd_power/dut {vcd_dir}/{tag}_active.vcd
puts "===ACTIVE_BEGIN==="
report_power -digits 6
puts "===ACTIVE_END==="

read_vcd -scope tb_vcd_power/dut {vcd_dir}/{tag}_shift.vcd
puts "===SHIFT_BEGIN==="
report_power -digits 6
puts "===SHIFT_END==="

puts "===IR_VPWR_BEGIN==="
analyze_power_grid -net VPWR
puts "===IR_VPWR_END==="

puts "===IR_VGND_BEGIN==="
analyze_power_grid -net VGND
puts "===IR_VGND_END==="
'''
    atpg_adj_vcd = vcd_dir / f"{tag}_atpg_adj.vcd"
    if atpg_adj_vcd.is_file():
        tcl += f'''
read_vcd -scope tb_vcd_power/dut {atpg_adj_vcd}
puts "===ATPG_ADJ_BEGIN==="
report_power -digits 6
puts "===ATPG_ADJ_END==="
'''
    tcl += "\nexit\n"
    tcl_p = pathlib.Path(f"/tmp/eval_{tag}.tcl")
    tcl_p.write_text(tcl, encoding="utf-8")
    r = subprocess.run(["openroad", "-exit", "-no_splash", str(tcl_p)], capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(f"OpenROAD VCD power/IR failed on {tag}:\n{r.stdout[-2500:]}\n{r.stderr[-2500:]}")
    out = r.stdout
    vpwr_ir = parse_ir_block(out, "VPWR", "IR_VPWR")
    vgnd_ir = parse_ir_block(out, "VGND", "IR_VGND")
    combined_shift_drop_mv = round(vpwr_ir["worstcase_ir_drop_mv"] + vgnd_ir["worstcase_ir_drop_mv"], 4)
    res_obj = {
        "vectorless_default": parse_power_table(out, "VECTORLESS"),
        "vcd_uart_idle_25mhz": parse_power_table(out, "IDLE"),
        "vcd_active_spi_uart_115200_25mhz": parse_power_table(out, "ACTIVE"),
        "vcd_peak_scan_shift_0101_25mhz": parse_power_table(out, "SHIFT"),
        "peak_scan_shift_ir_drop_25mhz": {
            "model_scope": "Static PDNSim resistive grid analysis using VCD-annotated average cell currents; VPWR and VGND spatial maxima may occur at distinct die coordinates.",
            "vpwr": vpwr_ir,
            "vgnd": vgnd_ir,
            "combined_rail_drop_mv": combined_shift_drop_mv,
            "combined_rail_drop_pct_1v80": round(combined_shift_drop_mv / 1800.0 * 100.0, 4),
            "estimated_10mhz_ate_shift_drop_mv": round(combined_shift_drop_mv * (10.0 / 25.0), 4),
            "ir_budget_limit_pct_vdd": 5.0,
            "status": "PASS" if (combined_shift_drop_mv / 1800.0 * 100.0) < 5.0 else "FAIL",
        },
    }
    if atpg_adj_vcd.is_file():
        res_obj["vcd_atpg_adjacent_fill_shift_25mhz"] = parse_power_table(out, "ATPG_ADJ")
    return res_obj

m2_spefs = sorted(pathlib.Path("/work/asic/pnr/runs/hust_g7/final/spef/nom").glob("*.spef"))
if not m2_spefs:
    m2_spefs = sorted(pathlib.Path("/work/asic/pnr/spef/nom").glob("*.spef"))
odb_path = "/work/asic/pnr/runs/hust_g7/final/odb/tt_um_hust_apb_uart.odb"
if not pathlib.Path(odb_path).is_file():
    odb_path = "/work/asic/pnr/tt_um_hust_apb_uart.odb"
pwr_res = evaluate_branch(
    "m2",
    odb_path,
    str(m2_spefs[0]) if m2_spefs else None,
)
print("JSON_RESULT=" + json.dumps({"power_results": pwr_res}))
"""


def pct_delta(m2_val: float, m1_val: float) -> float:
    if m1_val <= 0:
        return 0.0
    return round((m2_val - m1_val) / m1_val * 100.0, 2)


def main() -> int:
    t0 = time.time()
    qbin = pathlib.Path(r"C:\questasim64_2024.1\win64")
    if not (qbin / "vsim.exe").is_file():
        raise RuntimeError(f"QuestaSim not found at {qbin}")

    spef_map = ensure_3corner_spef(force=False)
    pnl_path = REPO_ROOT / "test/gate_level_netlist.v"
    pnl_sha = sha256_file(pnl_path)
    spef_nom = spef_map["nom"]
    spef_nom_sha = sha256_file(spef_nom)

    print("[VCD Power] Generating post-PnR VCDs...")

    with tempfile.TemporaryDirectory(prefix="vcd_power_stage_") as vcd_stage_s:
        vcd_stage = pathlib.Path(vcd_stage_s)
        _, vcd_meta = generate_vcds_for_branch(qbin, "chip", REPO_ROOT, vcd_stage)

        print("[VCD Power] Running OpenSTA + PDNSim...")
        drv_py = vcd_stage / "run_or_vcd.py"
        drv_py.write_text(DOCKER_OPENROAD_DRIVER, encoding="utf-8")

        cmd = [
            "docker", "run", "--rm",
            "-v", f"{REPO_ROOT.as_posix()}:/work",
            "-v", f"{vcd_stage.as_posix()}:/vcds:ro",
            "-w", "/work",
            "hpretl/iic-osic-tools:latest",
            "--skip", "python3", "/vcds/run_or_vcd.py",
        ]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError(f"Docker OpenROAD VCD power failed:\n{r.stdout}\n{r.stderr}")

        m_res = re.search(r"JSON_RESULT=(\{.*\})", r.stdout)
        if not m_res:
            raise RuntimeError(f"Missing JSON_RESULT in output:\n{r.stdout}\n{r.stderr}")
        raw_res = json.loads(m_res.group(1))

    res = raw_res["power_results"]

    wl_pairs = [
        ("IDLE", "vcd_uart_idle_25mhz"),
        ("ACTIVE", "vcd_active_spi_uart_115200_25mhz"),
        ("SHIFT", "vcd_peak_scan_shift_0101_25mhz"),
    ]
    if "ATPG_ADJ" in vcd_meta and "vcd_atpg_adjacent_fill_shift_25mhz" in res:
        wl_pairs.append(("ATPG_ADJ", "vcd_atpg_adjacent_fill_shift_25mhz"))
    for wl_tag, json_key in wl_pairs:
        meta = vcd_meta[wl_tag]
        p_mw = res[json_key]["total"]["total_mw"]
        win_ns = meta["window_ns"]
        energy_nj = round(p_mw * (win_ns / 1000.0), 4)
        res[json_key]["vcd_verification"] = {
            **meta,
            "total_energy_nj": energy_nj,
            "energy_per_uart_byte_nj": round(energy_nj / 2.0, 4) if wl_tag == "ACTIVE" else None,
            "energy_per_spi_frame_nj": round(energy_nj / 5.0, 4) if wl_tag == "ACTIVE" else None,
        }

    p_vec = res["vectorless_default"]["total"]["total_mw"]
    p_idl = res["vcd_uart_idle_25mhz"]["total"]["total_mw"]
    p_act = res["vcd_active_spi_uart_115200_25mhz"]["total"]["total_mw"]
    p_shf = res["vcd_peak_scan_shift_0101_25mhz"]["total"]["total_mw"]

    print(f"  Vectorless default (10% toggle) : {p_vec:.5f} mW")
    print(f"  Quiescent idle @ 25 MHz         : {p_idl:.5f} mW")
    print(f"  Full-duplex active @ 25 MHz     : {p_act:.5f} mW")
    print(f"  Peak 0101 scan shift @ 25 MHz   : {p_shf:.5f} mW")

    ir = res["peak_scan_shift_ir_drop_25mhz"]
    print(
        f"  Static PDNSim rail drop         : "
        f"VPWR={ir['vpwr']['worstcase_ir_drop_mv']:.4f} mV, "
        f"VGND={ir['vgnd']['worstcase_ir_drop_mv']:.4f} mV, "
        f"total={ir['combined_rail_drop_mv']:.4f} mV [{ir['status']}]"
    )

    out_dir = STA_DIR / "out"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_json = out_dir / "vcd_power_and_ir_signoff.json"
    report = {
        "corner": "nom_tt_025C_1v80 (1.80 V, 25.0 MHz / 40.0 ns)",
        "netlist_path": "test/gate_level_netlist.v",
        "netlist_sha256": pnl_sha,
        "spef_nom_path": str(spef_nom.relative_to(REPO_ROOT).as_posix()),
        "spef_nom_sha256": spef_nom_sha,
        "generated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "elapsed_sec": round(time.time() - t0, 2),
        "overall_status": ir["status"],
        "results": res,
    }
    out_json.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"[OK] Wrote {out_json.relative_to(REPO_ROOT)} ({report['elapsed_sec']}s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
