`timescale 1ns/1ps

// Gate-level and SDF replay testbench for compacted stuck-at ATPG patterns
module tb_atpg_replay;

    localparam int CHAIN_LEN  = 181;
    localparam int MAX_PATS   = 2048;
    localparam realtime CLK_HALF_NS = 20.0; // 25 MHz (40.0 ns period)

    logic       clk;
    logic       rst_n;
    logic       ena;
    logic [7:0] ui_in;
    logic [7:0] uio_in;
    wire  [7:0] uo_out;
    wire  [7:0] uio_out;
    wire  [7:0] uio_oe;

`ifdef GL_TEST
    supply1 VPWR;
    supply0 VGND;
`endif

    tt_um_hust_apb_uart dut (
`ifdef GL_TEST
        .VPWR    (VPWR),
        .VGND    (VGND),
`endif
        .ui_in   (ui_in),
        .uo_out  (uo_out),
        .uio_in  (uio_in),
        .uio_out (uio_out),
        .uio_oe  (uio_oe),
        .ena     (ena),
        .clk     (clk),
        .rst_n   (rst_n)
    );

    initial begin
        clk = 1'b0;
        forever #(CLK_HALF_NS) clk = ~clk;
    end

    logic [CHAIN_LEN-1:0] pat_scan_in  [0:MAX_PATS-1];
    logic [4:0]           pat_ui5      [0:MAX_PATS-1];
    logic [CHAIN_LEN-1:0] pat_exp_scan [0:MAX_PATS-1];
    logic [7:0]           pat_exp_po   [0:MAX_PATS-1];

    int unsigned obs_xor_capture    = 0;
    int unsigned n_patterns         = 0;
    int unsigned scan_bits_compared = 0;
    int unsigned po_bits_compared   = 0;
    int unsigned scan_bit_errors    = 0;
    int unsigned po_bit_errors      = 0;
    int unsigned iso_errors         = 0;
    int          first_fail_pat     = -1;
    int          first_fail_bit     = -1;

    task automatic shift_181_overlap(
        input  logic [CHAIN_LEN-1:0] load_vec,
        input  logic [4:0]           next_ui5,
        output logic [CHAIN_LEN-1:0] unload_vec
    );
        for (int i = 0; i < CHAIN_LEN; i++) begin
            int idx;
            idx = CHAIN_LEN - 1 - i;
            @(negedge clk);
            ui_in[4:0] = next_ui5;
            ui_in[5]   = 1'b1; // scan_en = 1
            ui_in[7]   = 1'b1; // test_mode = 1
            #5.0;
            unload_vec[idx] = uo_out[7];
            ui_in[6]        = load_vec[idx]; // scan_in
            @(posedge clk);
            #2.0;
        end
    endtask

    initial begin
        string vec_file;
        int fd, r_cnt, st_fd, js_fd;
        logic [CHAIN_LEN-1:0] dummy_unload;
        logic [CHAIN_LEN-1:0] act_scan;
        logic [CHAIN_LEN-1:0] next_s;
        logic [4:0]           next_u;
        int unsigned          total_errs;

        void'($value$plusargs("OBS_XOR_CAPTURE=%d", obs_xor_capture));
        if (!$value$plusargs("ATPG_VEC_FILE=%s", vec_file)) begin
            vec_file = "atpg_vectors.txt";
        end

        fd = $fopen(vec_file, "r");
        if (fd == 0) begin
            $display("FATAL [ATPG_REPLAY] Cannot open vector file: %s", vec_file);
            st_fd = $fopen("sim.status", "w");
            $fdisplay(st_fd, "2");
            $fclose(st_fd);
            $finish;
        end

        r_cnt = $fscanf(fd, "%d\n", n_patterns);
        if (r_cnt != 1 || n_patterns == 0 || n_patterns > MAX_PATS) begin
            $display("FATAL [ATPG_REPLAY] Invalid pattern count in %s: %0d", vec_file, n_patterns);
            $fclose(fd);
            st_fd = $fopen("sim.status", "w");
            $fdisplay(st_fd, "2");
            $fclose(st_fd);
            $finish;
        end

        for (int p = 0; p < n_patterns; p++) begin
            r_cnt = $fscanf(fd, "%h %h %h %h\n", pat_scan_in[p], pat_ui5[p], pat_exp_scan[p], pat_exp_po[p]);
            if (r_cnt != 4) begin
                $display("FATAL [ATPG_REPLAY] Malformed vector line %0d in %s", p, vec_file);
                $fclose(fd);
                st_fd = $fopen("sim.status", "w");
                $fdisplay(st_fd, "2");
                $fclose(st_fd);
                $finish;
            end
        end
        $fclose(fd);

        // Clean hardware reset
        ena    = 1'b1;
        uio_in = 8'h00;
        ui_in  = 8'h01; // idle rx=1, cts_n=0, test_mode=0
        rst_n  = 1'b1;
        @(negedge clk);
        rst_n  = 1'b0;
        repeat (4) @(posedge clk);
        #2.0;
        rst_n  = 1'b1;
        repeat (2) @(posedge clk);
        #2.0;

        // Pre-load Pattern 0 (with steady ui_in[4:0] = pat_ui5[0] across all 181 shift cycles)
        shift_181_overlap(pat_scan_in[0], pat_ui5[0], dummy_unload);

        // Pipelined ATE Capture + Overlapped Unload(p)/Load(p+1)
        for (int p = 0; p < n_patterns; p++) begin
            // 1. Verify normal-mode scan_out isolation (test_mode=0 -> uo_out[7] === 0)
            @(negedge clk);
            ui_in[7:5] = 3'b000;
            ui_in[4:0] = pat_ui5[p];
            #7.0;
            po_bits_compared++;
            if (uo_out[7] !== 1'b0) begin
                iso_errors++;
                if (first_fail_pat < 0) begin
                    first_fail_pat = p;
                    first_fail_bit = 188;
                end
                if ((scan_bit_errors + po_bit_errors + iso_errors) <= 15) begin
                    $display("%0.1f ns ERR [ATPG_REPLAY] pat=%0d uo_out[7] isolation fail: got=%b exp=0", $realtime, p, uo_out[7]);
                end
            end

            // 2. If Spatial Observation XOR capture is enabled, switch to DFT Capture (test_mode=1, scan_en=0)
            if (obs_xor_capture != 0) begin
                ui_in[7:5] = 3'b100;
            end
            #10.0; // Strobe PO 37 ns after previous posedge (3 ns before capture posedge)

            // Check primary outputs uo_out[6:0] (and uo_out[7] when obs_xor_capture == 1)
            for (int b = 0; b < ((obs_xor_capture != 0) ? 8 : 7); b++) begin
                po_bits_compared++;
                if ((uo_out[b] !== pat_exp_po[p][b]) || (uo_out[b] === 1'bx) || (uo_out[b] === 1'bz)) begin
                    po_bit_errors++;
                    if (first_fail_pat < 0) begin
                        first_fail_pat = p;
                        first_fail_bit = 181 + b;
                    end
                    if ((scan_bit_errors + po_bit_errors + iso_errors) <= 15) begin
                        $display("%0.1f ns ERR [ATPG_REPLAY] pat=%0d PO uo_out[%0d] mismatch: got=%b exp=%b",
                                 $realtime, p, b, uo_out[b], pat_exp_po[p][b]);
                    end
                end
            end

            // Capture rising clock edge latches all 181 Scan-FF .D inputs
            @(posedge clk);
            #2.0;

            // Unload captured pattern p while overlapping Load of pattern p+1
            next_s = ((p + 1) < n_patterns) ? pat_scan_in[p + 1] : '0;
            next_u = ((p + 1) < n_patterns) ? pat_ui5[p + 1]     : 5'd0;
            shift_181_overlap(next_s, next_u, act_scan);

            for (int b = CHAIN_LEN - 1; b >= 0; b--) begin
                scan_bits_compared++;
                if ((act_scan[b] !== pat_exp_scan[p][b]) || (act_scan[b] === 1'bx) || (act_scan[b] === 1'bz)) begin
                    scan_bit_errors++;
                    if (first_fail_pat < 0) begin
                        first_fail_pat = p;
                        first_fail_bit = b;
                    end
                    if ((scan_bit_errors + po_bit_errors + iso_errors) <= 15) begin
                        $display("%0.1f ns ERR [ATPG_REPLAY] pat=%0d scan S[%0d] mismatch: got=%b exp=%b",
                                 $realtime, p, b, act_scan[b], pat_exp_scan[p][b]);
                    end
                end
            end
        end

        total_errs = scan_bit_errors + po_bit_errors + iso_errors;
        $display(
            "ATPG_REPLAY_SUMMARY patterns=%0d scan_bits=%0d po_bits=%0d total_errors=%0d (scan_err=%0d po_err=%0d iso_err=%0d) status=%s",
            n_patterns, scan_bits_compared, po_bits_compared, total_errs,
            scan_bit_errors, po_bit_errors, iso_errors,
            (total_errs == 0) ? "PASS" : "FAIL"
        );

        js_fd = $fopen("atpg_replay_metrics.json", "w");
        $fdisplay(js_fd, "{");
        $fdisplay(js_fd, "  \"status\": \"%s\",", (total_errs == 0) ? "PASS" : "FAIL");
        $fdisplay(js_fd, "  \"pass\": %s,", (total_errs == 0) ? "true" : "false");
        $fdisplay(js_fd, "  \"patterns_replayed\": %0d,", n_patterns);
        $fdisplay(js_fd, "  \"scan_bits_compared\": %0d,", scan_bits_compared);
        $fdisplay(js_fd, "  \"po_bits_compared\": %0d,", po_bits_compared);
        $fdisplay(js_fd, "  \"total_bits_compared\": %0d,", scan_bits_compared + po_bits_compared);
        $fdisplay(js_fd, "  \"scan_bit_errors\": %0d,", scan_bit_errors);
        $fdisplay(js_fd, "  \"po_bit_errors\": %0d,", po_bit_errors);
        $fdisplay(js_fd, "  \"isolation_errors\": %0d,", iso_errors);
        $fdisplay(js_fd, "  \"total_errors\": %0d,", total_errs);
        $fdisplay(js_fd, "  \"first_failed_pattern\": %0d,", first_fail_pat);
        $fdisplay(js_fd, "  \"first_failed_bit\": %0d", first_fail_bit);
        $fdisplay(js_fd, "}");
        $fclose(js_fd);

        st_fd = $fopen("sim.status", "w");
        $fdisplay(st_fd, "%0d", (total_errs == 0) ? 0 : 1);
        $fclose(st_fd);
        $finish;
    end

endmodule
