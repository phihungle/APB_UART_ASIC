`timescale 1ns/1ps

// Chip-level DFT scan-chain testbench for tt_um_hust_apb_uart (181 scan FFs)
module tb_dft_top;

    localparam int CHAIN_LEN = 181;
    localparam realtime CLK_HALF_NS = 20.0; // pclk = 25 MHz (40 ns)

`include "../../asic/dft/sv_scan_map.svh"

    logic       clk;
    logic       rst_n;
    logic       ena;
    logic [7:0] ui_in;
    logic [7:0] uio_in;
    wire  [7:0] uo_out;
    wire  [7:0] uio_out;
    wire  [7:0] uio_oe;

    // Tín hiệu thành phần tạo thành ui_in[7:0]
    logic pin_rx;
    logic pin_cts_n;
    logic pin_spi_cs_n;
    logic pin_spi_sclk;
    logic pin_spi_mosi;
    logic pin_scan_en;
    logic pin_scan_in;
    logic pin_test_mode;
    logic uart_loopback_en;

    wire pin_tx         = uo_out[0];
    wire pin_rts_n      = uo_out[1];
    wire pin_spi_miso   = uo_out[2];
    wire pin_tx_done    = uo_out[3];
    wire pin_rx_done    = uo_out[4];
    wire pin_parity_err = uo_out[5];
    wire pin_irq        = uo_out[6];
    wire pin_scan_out   = uo_out[7];

    assign ui_in[0] = uart_loopback_en ? ((pin_tx === 1'b0) ? 1'b0 : 1'b1) : pin_rx;
    assign ui_in[1] = uart_loopback_en ? ((pin_rts_n === 1'b1) ? 1'b1 : 1'b0) : pin_cts_n;
    assign ui_in[2] = pin_spi_cs_n;
    assign ui_in[3] = pin_spi_sclk;
    assign ui_in[4] = pin_spi_mosi;
    assign ui_in[5] = pin_scan_en;
    assign ui_in[6] = pin_scan_in;
    assign ui_in[7] = pin_test_mode;

`ifdef GL_TEST
    supply1 VPWR;
    supply0 VGND;
    localparam string SIM_MODE = "gates";
`else
    localparam string SIM_MODE = "rtl";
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

`ifdef SDF_INLINE_ANNOTATE
    initial begin
        $sdf_annotate(`SDF_FILE, dut);
    end
`endif

    initial begin
        clk = 1'b0;
        forever #(CLK_HALF_NS) clk = ~clk;
    end

    // Bộ đếm kiểm chứng và ghi nhận thông số G5
    int unsigned g_checks              = 0;
    int unsigned g_errors              = 0;
    int unsigned g_bits_compared       = 0;
    int unsigned g_bit_errors          = 0;
    int          g_first_mismatch_bit  = -1;
    int unsigned g_norm_so_checks      = 0;
    int unsigned g_norm_so_errors      = 0;
    int unsigned g_stim_ab_toggled     = 0;
    logic [CHAIN_LEN-1:0] g_last_expected = '0;
    logic [CHAIN_LEN-1:0] g_last_actual   = '0;
    logic [CHAIN_LEN-1:0] g_cap_a         = '0;
    logic [CHAIN_LEN-1:0] g_cap_b         = '0;
    string       g_test_name           = "G5.01";
    int          g_seed                = 1;

    function automatic void check_cond(input bit cond, input string msg);
        g_checks++;
        if (!cond) begin
            g_errors++;
            if (g_errors <= 25) begin
                $display("%0.1f ns ERR [%s] %s", $realtime, g_test_name, msg);
            end
        end
    endfunction

    function automatic void compare_scan_vec(
        input logic [CHAIN_LEN-1:0] exp_v,
        input logic [CHAIN_LEN-1:0] act_v,
        input string                tag
    );
        g_last_expected = exp_v;
        g_last_actual   = act_v;
        // Duyệt từ S[180] xuống S[0] theo đúng thứ tự thời gian bit xuất hiện trên cổng scan_out
        for (int b = CHAIN_LEN - 1; b >= 0; b--) begin
            g_checks++;
            g_bits_compared++;
            if ((act_v[b] !== exp_v[b]) || (act_v[b] === 1'bx) || (act_v[b] === 1'bz)
                || (exp_v[b] === 1'bx) || (exp_v[b] === 1'bz)) begin
                g_errors++;
                g_bit_errors++;
                if (g_first_mismatch_bit < 0) begin
                    g_first_mismatch_bit = b;
                end
                if (g_errors <= 25) begin
                    $display(
                        "%0.1f ns ERR [%s] %s mismatch at scan bit S[%0d]: actual=%b expected=%b",
                        $realtime, g_test_name, tag, b, act_v[b], exp_v[b]
                    );
                end
            end
        end
    endfunction

    function automatic void compare_scan_masked(
        input logic [CHAIN_LEN-1:0] exp_vec,
        input logic [CHAIN_LEN-1:0] act_vec,
        input logic [CHAIN_LEN-1:0] care_mask,
        input string                tag
    );
        for (int i = 0; i < CHAIN_LEN; i++) begin
            if ((care_mask[i] === 1'bx) || (care_mask[i] === 1'bz)) begin
                g_bits_compared++;
                g_bit_errors++;
                if (g_first_mismatch_bit < 0) begin
                    g_first_mismatch_bit = i;
                end
                check_cond(
                    1'b0,
                    $sformatf("%s invalid X/Z in care_mask at S[%0d]: mask=%b actual=%b expected=%b",
                              tag, i, care_mask[i], act_vec[i], exp_vec[i])
                );
                g_last_expected[i] = 1'b0;
                g_last_actual[i]   = 1'b0;
            end else if (care_mask[i] === 1'b1) begin
                bit bit_ok;
                g_bits_compared++;
                bit_ok = (exp_vec[i] !== 1'bx) && (exp_vec[i] !== 1'bz)
                      && (act_vec[i] !== 1'bx) && (act_vec[i] !== 1'bz)
                      && (act_vec[i] === exp_vec[i]);
                if (!bit_ok) begin
                    g_bit_errors++;
                    if (g_first_mismatch_bit < 0) begin
                        g_first_mismatch_bit = i;
                    end
                end
                check_cond(
                    bit_ok,
                    $sformatf("%s mismatch at scan bit S[%0d]: actual=%b expected=%b",
                              tag, i, act_vec[i], exp_vec[i])
                );
                g_last_expected[i] = exp_vec[i];
                g_last_actual[i]   = act_vec[i];
            end else begin
                g_last_expected[i] = 1'b0;
                g_last_actual[i]   = 1'b0;
            end
        end
    endfunction

    // Vector trạng thái kỳ vọng ngay sau reset bất đồng bộ (!presetn) trước bất kỳ chu kỳ chức năng nào
    function automatic logic [CHAIN_LEN-1:0] expected_hw_reset_vec();
        logic [CHAIN_LEN-1:0] v_log;
        v_log          = '0;
        v_log[88:73]   = 16'h900D; // u_apb_regs.baud_reg = BAUD_RST
        v_log[117]     = 1'b1;     // u_uart_tx.tx = 1
        v_log[118]     = 1'b1;     // u_uart_tx.tx_done = 1
        v_log[142]     = 1'b1;     // u_uart_rx.rx_prev = 1
        v_log[143]     = 1'b1;     // u_uart_rx.rts_n_rst = 1
        v_log[148]     = 1'b1;     // u_uart_rx.sample_d2 = 1
        v_log[149]     = 1'b1;     // u_uart_rx.sample_d1 = 1
        return permute_logical_to_phys(v_log);
    endfunction

    // Khởi tạo chân và phát xung reset phần cứng sạch
    // Quy ước định thời thống nhất: mọi tác vụ kết thúc tại (posedge clk + 2 ns) để tác vụ kế tiếp
    // bắt đầu bằng @(negedge clk) luôn rơi đúng vào nửa chu kỳ ngay sau đó (0 xung posedge bị nhảy cóc).
    task automatic apply_hw_reset(input bit hold_scan_shift_on_release);
        uart_loopback_en = 1'b0;
        ena              = 1'b1;
        uio_in           = 8'h00;
        pin_rx           = 1'b1;
        pin_cts_n        = 1'b0;
        pin_spi_cs_n     = 1'b1;
        pin_spi_sclk     = 1'b0;
        pin_spi_mosi     = 1'b0;
        pin_test_mode    = hold_scan_shift_on_release ? 1'b1 : 1'b0;
        pin_scan_en      = hold_scan_shift_on_release ? 1'b1 : 1'b0;
        pin_scan_in      = 1'b0;

        @(negedge clk);
        rst_n = 1'b0;
        repeat (4) @(posedge clk);
        #2.0;
        check_cond(uio_oe === 8'h00, "uio_oe phai bang 8'h00 khi reset");
        check_cond(uio_out === 8'h00, "uio_out phai bang 8'h00 khi reset");
        // Nhả rst_n tại posedge + 2 ns (còn 38 ns recovery trước posedge kế tiếp -> tránh vi phạm recovery SDF)
        rst_n = 1'b1;
        if (!hold_scan_shift_on_release) begin
            repeat (4) @(posedge clk);
            #2.0;
        end
    endtask

    // Dịch đồng thời 181 bit: mỗi vòng đợi @(negedge clk), lấy mẫu C[180-i], lái L[180-i], chốt tại @(posedge clk)
    task automatic scan_shift_181(
        input  logic [CHAIN_LEN-1:0] load_vec,
        output logic [CHAIN_LEN-1:0] cap_vec
    );
        for (int i = 0; i < CHAIN_LEN; i++) begin
            int idx;
            idx = CHAIN_LEN - 1 - i;
            @(negedge clk);
            pin_test_mode = 1'b1;
            pin_scan_en   = 1'b1;
            #5.0;
            cap_vec[idx] = pin_scan_out;
            pin_scan_in  = load_vec[idx];
            @(posedge clk);
            #2.0;
        end
    endtask

    // Xung đúng 1 chu kỳ Capture chức năng (test_mode=1, scan_en=0)
    task automatic scan_capture_one_cycle();
        @(negedge clk);
        pin_test_mode = 1'b1;
        pin_scan_en   = 1'b0;
        pin_scan_in   = 1'b0;
        @(posedge clk);
        #2.0;
    endtask

    // Giao dịch SPI Mode 0 khung 56 bit chuẩn (f_SCLK = 2.5 MHz = 10 chu kỳ pclk)
    // Cho phép nhiễu ngẫu nhiên trên scan_en / scan_in khi noise_on_dft = 1 (test_mode = 0)
    task automatic spi_xfer56(
        input  byte unsigned cmd,
        input  logic [31:0]  wdata,
        output logic [31:0]  rdata,
        output byte unsigned status,
        input  bit           noise_on_dft = 1'b0
    );
        logic [55:0] tx_frame;
        logic [55:0] rx_frame;
        int unsigned lfsr;
        tx_frame = {cmd, 8'h00, wdata, 8'h00};
        rx_frame = '0;
        lfsr     = 32'hA5A5_5A5A ^ {24'd0, cmd} ^ wdata;

        @(negedge clk);
        pin_spi_cs_n = 1'b0;
        pin_spi_sclk = 1'b0;
        pin_spi_mosi = tx_frame[55];

        for (int b = 55; b >= 0; b--) begin
            pin_spi_mosi = tx_frame[b];
            for (int k = 0; k < 5; k++) begin
                @(negedge clk);
                if (noise_on_dft) begin
                    lfsr        = {lfsr[30:0], lfsr[31] ^ lfsr[21] ^ lfsr[1] ^ lfsr[0]};
                    pin_scan_en = lfsr[0];
                    pin_scan_in = lfsr[1];
                end
                #5.0;
                if (!pin_test_mode) begin
                    g_norm_so_checks++;
                    check_cond(pin_scan_out === 1'b0, "scan_out phai bang 0 khi test_mode=0 trong giao dich SPI");
                    if (pin_scan_out !== 1'b0) g_norm_so_errors++;
                end
            end
            pin_spi_sclk = 1'b1;
            @(posedge clk);
            #2.0;
            rx_frame = {rx_frame[54:0], pin_spi_miso};
            for (int k = 0; k < 5; k++) begin
                @(negedge clk);
                if (noise_on_dft) begin
                    lfsr        = {lfsr[30:0], lfsr[31] ^ lfsr[21] ^ lfsr[1] ^ lfsr[0]};
                    pin_scan_en = lfsr[0];
                    pin_scan_in = lfsr[1];
                end
                #5.0;
                if (!pin_test_mode) begin
                    g_norm_so_checks++;
                    check_cond(pin_scan_out === 1'b0, "scan_out phai bang 0 khi test_mode=0 o nua cao SCLK");
                    if (pin_scan_out !== 1'b0) g_norm_so_errors++;
                end
            end
            pin_spi_sclk = 1'b0;
        end

        repeat (4) @(negedge clk);
        pin_spi_cs_n = 1'b1;
        pin_spi_mosi = 1'b0;
        repeat (4) @(negedge clk);
        if (noise_on_dft) begin
            pin_scan_en = 1'b0;
            pin_scan_in = 1'b0;
        end

        rdata  = rx_frame[39:8];
        status = rx_frame[7:0];
    endtask

    // Phát 1 khung UART nối tiếp vào chân pin_rx (ui_in[0]) với độ rộng bit tính bằng chu kỳ pclk
    task automatic drive_uart_rx_frame(
        input logic [7:0] data_byte,
        input int         nbits,
        input bit         par_en,
        input bit         par_even,
        input int         nstop,
        input int         bit_clks,
        input bit         inject_par_err  = 1'b0,
        input bit         inject_stop_err = 1'b0
    );
        bit pbit;
        pbit = 1'b0;
        for (int i = 0; i < nbits; i++) begin
            pbit ^= data_byte[i];
        end
        if (!par_even) begin
            pbit = ~pbit;
        end
        if (inject_par_err) begin
            pbit = ~pbit;
        end

        // Start bit (0)
        @(negedge clk);
        pin_rx = 1'b0;
        repeat (bit_clks) @(posedge clk);

        // Data bits LSB first
        for (int i = 0; i < nbits; i++) begin
            @(negedge clk);
            pin_rx = data_byte[i];
            repeat (bit_clks) @(posedge clk);
        end

        // Optional parity bit
        if (par_en) begin
            @(negedge clk);
            pin_rx = pbit;
            repeat (bit_clks) @(posedge clk);
        end

        // Stop bit(s)
        for (int s = 0; s < nstop; s++) begin
            @(negedge clk);
            if (inject_stop_err && (s == (nstop - 1))) begin
                pin_rx = 1'b0;
            end else begin
                pin_rx = 1'b1;
            end
            repeat (bit_clks) @(posedge clk);
        end

        // Đưa đường truyền về mức nghỉ cao (idle = 1)
        @(negedge clk);
        pin_rx = 1'b1;
        repeat (6) @(posedge clk);
    endtask

    // Bộ sinh PRBS 181-bit tất định từ seed 32-bit
    function automatic logic [CHAIN_LEN-1:0] make_prbs_vec(input int unsigned seed_in);
        logic [CHAIN_LEN-1:0] out_v;
        logic [31:0]          st;
        st = (seed_in == 0) ? 32'h1ACE_B00C : seed_in;
        for (int i = 0; i < CHAIN_LEN; i++) begin
            st       = {st[30:0], st[31] ^ st[21] ^ st[1] ^ st[0]};
            out_v[i] = st[0];
        end
        return out_v;
    endfunction
    // G5.01: Kiểm tra toàn vẹn dịch từng bit (Reset signature, Walking-1, Walking-0, PRBS)
    task automatic run_g5_01();
        logic [CHAIN_LEN-1:0] cap_v;
        logic [CHAIN_LEN-1:0] pat_v;
        logic [CHAIN_LEN-1:0] nxt_v;

        // 1. Đọc chữ ký reset phần cứng 181-bit và nạp đồng thời vector walking-1 đầu tiên (bit 0)
        apply_hw_reset(1'b1);
        pat_v    = '0;
        pat_v[0] = 1'b1;
        scan_shift_181(pat_v, cap_v);
        compare_scan_vec(expected_hw_reset_vec(), cap_v, "HW_RESET_SIGNATURE");

        // 2. Walking-1 đầy đủ qua tất cả 181 vị trí (pos = 0 .. 180) -> 32,761 bit so sánh
        for (int pos = 0; pos < CHAIN_LEN; pos++) begin
            if (pos + 1 < CHAIN_LEN) begin
                nxt_v          = '0;
                nxt_v[pos + 1] = 1'b1;
            end else begin
                nxt_v    = '1;
                nxt_v[0] = 1'b0; // Chuẩn bị sẵn mẫu đầu tiên của Walking-0!
            end

            // Khi pos == 180, S[180] vừa được nạp bằng 1 (tại posedge + 2 ns): kiểm tra khoá tổ hợp uo_out[7] theo test_mode
            if (pos == CHAIN_LEN - 1) begin
                #2.0;
                check_cond(pin_scan_out === 1'b1, "S[180]=1 phai xuat scan_out=1 khi test_mode=1");
                pin_test_mode = 1'b0;
                #2.0;
                check_cond(pin_scan_out === 1'b0, "scan_out phai ve 0 ngay khi ha test_mode=0 du S[180]=1");
                pin_test_mode = 1'b1;
                #2.0;
                check_cond(pin_scan_out === 1'b1, "scan_out phai khoi phuc 1 ngay khi bat lai test_mode=1");
            end

            scan_shift_181(nxt_v, cap_v);
            compare_scan_vec(pat_v, cap_v, $sformatf("WALKING_1_POS_%0d", pos));
            pat_v = nxt_v;
        end

        // 3. Walking-0 đầy đủ qua tất cả 181 vị trí (pos = 0 .. 180) -> 32,761 bit so sánh
        for (int pos = 0; pos < CHAIN_LEN; pos++) begin
            if (pos + 1 < CHAIN_LEN) begin
                nxt_v          = '1;
                nxt_v[pos + 1] = 1'b0;
            end else begin
                nxt_v = 181'h1_5555_5555_5555_5555_5555_5555_5555_5555_5555_5555_5555;
            end
            scan_shift_181(nxt_v, cap_v);
            compare_scan_vec(pat_v, cap_v, $sformatf("WALKING_0_POS_%0d", pos));
            pat_v = nxt_v;
        end

        // 4. Mẫu xen kẽ 0101 / 1010 và 12 mẫu PRBS cố định theo seed -> 14 * 181 = 2,534 bit so sánh
        nxt_v = ~pat_v;
        scan_shift_181(nxt_v, cap_v);
        compare_scan_vec(pat_v, cap_v, "ALT_5555");
        pat_v = nxt_v;

        for (int p = 0; p < 12; p++) begin
            nxt_v = make_prbs_vec(32'hC5DF_2026 ^ (32'(g_seed) * 32'h9E37_79B9) ^ 32'(p));
            scan_shift_181(nxt_v, cap_v);
            compare_scan_vec(pat_v, cap_v, $sformatf("PRBS_VEC_%0d", p));
            pat_v = nxt_v;
        end
        scan_shift_181('0, cap_v);
        compare_scan_vec(pat_v, cap_v, "PRBS_VEC_FINAL");

        $display(
            "[G5.01 SUMMARY] chain_len=%0d bits_compared=%0d bit_errors=%0d first_err_bit=%0d last_exp=0x%046x last_act=0x%046x",
            CHAIN_LEN, g_bits_compared, g_bit_errors, g_first_mismatch_bit, g_last_expected, g_last_actual
        );
    endtask
    // G5.02: Capture trạng thái chức năng thật từ 2 kích thích độc lập (Stimulus A vs B)
    //        & Kiểm chứng chu trình Scan-Load -> 1-Cycle Capture -> Scan-Unload
    task automatic run_g5_02();
        logic [31:0]  rdata;
        byte unsigned st;
        logic [CHAIN_LEN-1:0] exp_a, mask_a;
        logic [CHAIN_LEN-1:0] exp_b, mask_b;
        logic [CHAIN_LEN-1:0] exp_c, mask_c;
        logic [CHAIN_LEN-1:0] delta_ab;
        logic [CHAIN_LEN-1:0] load_c;
        logic [CHAIN_LEN-1:0] cap_c;
        logic [CHAIN_LEN-1:0] dummy_v;

        // ----- Kích thích A (8E1 @ 921600 baud, TXDATA=0xA5 rảnh, nhận sạch RX=0x3C) -----
        apply_hw_reset(1'b0);
        spi_xfer56(8'h82, 32'h0000_001B, rdata, st); // CFG = 7'h1B (8E1)
        check_cond(st == 8'h00, "StimA: ghi CFG=0x1B khong loi");
        spi_xfer56(8'h85, 32'h0000_B001, rdata, st); // BAUD = 16'hB001 (27 pclk/bit)
        check_cond(st == 8'h00, "StimA: ghi BAUD=0xB001 khong loi");
        spi_xfer56(8'h86, 32'h0000_0007, rdata, st); // IER = 3'h7
        check_cond(st == 8'h00, "StimA: ghi IER=0x07 khong loi");
        spi_xfer56(8'h80, 32'h0000_00A5, rdata, st); // TXDATA = 8'hA5 (chưa phát)
        check_cond(st == 8'h00, "StimA: ghi TXDATA=0xA5 khong loi");

        drive_uart_rx_frame(8'h3C, 8, 1'b1, 1'b1, 1, 27, 1'b0, 1'b0);
        check_cond(pin_rx_done === 1'b1, "StimA: uo_out[4] (rx_done) phai len 1 sau khung 0x3C");
        check_cond(pin_parity_err === 1'b0, "StimA: uo_out[5] (parity_err) phai bang 0");
        check_cond(pin_irq === 1'b1, "StimA: uo_out[6] (irq) phai len 1");

        scan_capture_one_cycle();
        scan_shift_181('0, g_cap_a);

        // Đối sánh từng bit có mặt nạ của Stimulus A (135 bit tất định trên u_spi2apb, u_apb_regs, u_uart_tx, u_uart_rx)
        exp_a             = '0;
        mask_a            = '0;
        exp_a[49:0]       = 50'h0000_0000_0008; mask_a[49:0]    = {50{1'b1}}; // u_spi2apb (pwrite=1, addr_idx=0)
        exp_a[57:50]      = 8'hA5;              mask_a[57:50]   = 8'hFF;      // txdata_reg
        exp_a[65:58]      = 8'h3C;              mask_a[65:58]   = 8'hFF;      // rxdata_reg
        exp_a[72:66]      = 7'h1B;              mask_a[72:66]   = 7'h7F;      // cfg_reg
        exp_a[88:73]      = 16'hB001;           mask_a[88:73]   = 16'hFFFF;   // baud_reg
        exp_a[91:89]      = 3'h7;               mask_a[91:89]   = 3'b111;     // ier_reg
        exp_a[96:92]      = 5'b10001;           mask_a[96:92]   = 5'b11111;   // {irq,ovr,ferr,perr,rxd}
        exp_a[118:114]    = 5'b11000;           mask_a[118:114] = 5'b11111;   // {tx_done,tx,state}
        exp_a[138:126]    = 13'd0;              mask_a[138:126] = {13{1'b1}}; // tx_work
        exp_a[160:153]    = 8'h3C;              mask_a[160:153] = 8'hFF;      // rx.data_work
        exp_a[175:168]    = 8'h3C;              mask_a[175:168] = 8'hFF;      // rx.rx_data
        exp_a[178:177]    = 2'b00;              mask_a[178:177] = 2'b11;      // {ferr,perr}
        exp_a[180:179]    = 2'b11;              mask_a[180:179] = 2'b11;      // last_bit[1:0]
        compare_scan_masked(
            permute_logical_to_phys(exp_a),
            g_cap_a,
            permute_logical_to_phys(mask_a),
            "STIM_A_CAPTURE"
        );

        // ----- Kích thích B (8O2 @ 460800 baud, cts_n=1 giữ TX ở WAIT_CTS với 0x5A, RX=0xC3 kèm parity+frame err) -----
        apply_hw_reset(1'b0);
        pin_cts_n = 1'b1; // Giữ cts_n=1 để uart_tx dừng tại WAIT_CTS (state=3'd1, tx_done=0)
        repeat (4) @(posedge clk);

        spi_xfer56(8'h82, 32'h0000_000F, rdata, st); // CFG = 7'h0F (8O2)
        check_cond(st == 8'h00, "StimB: ghi CFG=0x0F khong loi");
        spi_xfer56(8'h85, 32'h0000_6003, rdata, st); // BAUD = 16'h6003 (54 pclk/bit)
        check_cond(st == 8'h00, "StimB: ghi BAUD=0x6003 khong loi");
        spi_xfer56(8'h86, 32'h0000_0002, rdata, st); // IER = 3'h2
        check_cond(st == 8'h00, "StimB: ghi IER=0x02 khong loi");
        spi_xfer56(8'h80, 32'h0000_005A, rdata, st); // TXDATA = 8'h5A
        check_cond(st == 8'h00, "StimB: ghi TXDATA=0x5A khong loi");
        spi_xfer56(8'h83, 32'h0000_0001, rdata, st); // CTRL.start_tx = 1 -> nạp shreg=0x5A, vào WAIT_CTS
        check_cond(st == 8'h00, "StimB: ghi CTRL.start_tx=1 khong loi");

        drive_uart_rx_frame(8'hC3, 8, 1'b1, 1'b0, 2, 54, 1'b1, 1'b1);
        check_cond(pin_tx_done === 1'b0, "StimB: uo_out[3] (tx_done) phai bang 0 khi cho CTS");
        check_cond(pin_rx_done === 1'b1, "StimB: uo_out[4] (rx_done) phai len 1 sau khung 0xC3");
        check_cond(pin_parity_err === 1'b1, "StimB: uo_out[5] (parity_err) phai len 1");
        check_cond(pin_irq === 1'b1, "StimB: uo_out[6] (irq) phai len 1");

        scan_capture_one_cycle();
        scan_shift_181('0, g_cap_b);

        // Đối sánh từng bit có mặt nạ của Stimulus B (133 bit tất định trên u_spi2apb, u_apb_regs, u_uart_tx, u_uart_rx)
        exp_b             = '0;
        mask_b            = '0;
        exp_b[49:0]       = 50'h0000_0000_1808; mask_b[49:0]    = {50{1'b1}}; // u_spi2apb (addr_idx=3, pwrite=1)
        exp_b[57:50]      = 8'h5A;              mask_b[57:50]   = 8'hFF;      // txdata_reg
        exp_b[65:58]      = 8'hC3;              mask_b[65:58]   = 8'hFF;      // rxdata_reg
        exp_b[72:66]      = 7'h0F;              mask_b[72:66]   = 7'h7F;      // cfg_reg
        exp_b[88:73]      = 16'h6003;           mask_b[88:73]   = 16'hFFFF;   // baud_reg
        exp_b[91:89]      = 3'h2;               mask_b[91:89]   = 3'b111;     // ier_reg
        exp_b[96:92]      = 5'b10111;           mask_b[96:92]   = 5'b11111;   // {irq,ovr,ferr,perr,rxd}
        exp_b[118:114]    = 5'b01001;           mask_b[118:114] = 5'b11111;   // {tx_done,tx,state}
        exp_b[133:126]    = 8'h5A;              mask_b[133:126] = 8'hFF;      // tx.shreg
        exp_b[138:134]    = 5'b11111;           mask_b[138:134] = 5'b11111;   // {last_idx,stop2,par_bit,par_en}
        exp_b[160:153]    = 8'hC3;              mask_b[160:153] = 8'hFF;      // rx.data_work
        exp_b[175:168]    = 8'hC3;              mask_b[175:168] = 8'hFF;      // rx.rx_data
        exp_b[178:177]    = 2'b11;              mask_b[178:177] = 2'b11;      // {ferr,perr}
        compare_scan_masked(
            permute_logical_to_phys(exp_b),
            g_cap_b,
            permute_logical_to_phys(mask_b),
            "STIM_B_CAPTURE"
        );

        // Đếm độc lập số bit đảo thực tế giữa Capture A và Capture B (quy chiếu về thanh ghi logic qua unpermute)
        delta_ab = unpermute_phys_to_logical(g_cap_a ^ g_cap_b);
        g_stim_ab_toggled = 0;
        for (int i = 0; i < CHAIN_LEN; i++) begin
            if (((g_cap_a[i] === 1'b0) && (g_cap_b[i] === 1'b1))
                || ((g_cap_a[i] === 1'b1) && (g_cap_b[i] === 1'b0))) begin
                g_stim_ab_toggled++;
            end
        end
        check_cond(
            g_stim_ab_toggled >= 25,
            $sformatf("StimA vs StimB toggled bits=%0d (exp >= 25)", g_stim_ab_toggled)
        );
        check_cond(delta_ab[57:50]   === 8'hFF,   "Delta S[57:50] txdata_reg (0xA5 ^ 0x5A) phai dao ca 8 bit");
        check_cond(delta_ab[65:58]   === 8'hFF,   "Delta S[65:58] rxdata_reg (0x3C ^ 0xC3) phai dao ca 8 bit");
        check_cond(delta_ab[72:66]   === 7'h14,   "Delta S[72:66] cfg_reg (0x1B ^ 0x0F = 0x14) phai dao stop_bits & parity_type");
        check_cond(delta_ab[88:73]   === 16'hD002,"Delta S[88:73] baud_reg (0xB001 ^ 0x6003 = 0xD002) phai khop");
        check_cond(delta_ab[91:89]   === 3'b101,  "Delta S[91:89] ier_reg (0x7 ^ 0x2 = 0x5) phai khop");
        check_cond(delta_ab[94:93]   === 2'b11,   "Delta S[94:93] {frame_err_reg, parity_err_reg} phai dao 00->11");
        check_cond(delta_ab[114]     === 1'b1,    "Delta S[114] tx.state[0] (IDLE 0 -> WAIT_CTS 1) phai dao");
        check_cond(delta_ab[118]     === 1'b1,    "Delta S[118] tx.tx_done (1 -> 0) phai dao");
        check_cond(delta_ab[133:126] === 8'h5A,   "Delta S[133:126] tx.shreg (0x00 ^ 0x5A) phai khop");
        check_cond(delta_ab[138:134] === 5'b11111,"Delta S[138:134] tx snapshot (00000 -> 11111) phai dao ca 5 bit");
        check_cond(delta_ab[160:153] === 8'hFF,   "Delta S[160:153] rx.data_work (0x3C ^ 0xC3) phai dao ca 8 bit");
        check_cond(delta_ab[175:168] === 8'hFF,   "Delta S[175:168] rx.rx_data (0x3C ^ 0xC3) phai dao ca 8 bit");
        check_cond(delta_ab[178:177] === 2'b11,   "Delta S[178:177] rx.{frame_err,parity_err} phai dao 00->11");

        // ----- Chu trình ATPG chuẩn: Scan-Load -> 1-Cycle Functional Capture -> Scan-Unload -----
        load_c          = unpermute_phys_to_logical(expected_hw_reset_vec());
        load_c[88:73]   = 16'h900D; // div_int = 13 -> cnt chưa chạm len (13..14)
        load_c[108:97]  = 12'h005;  // baud_gen.cnt = 5 -> sau 1 xung capture phải tăng lên 6!
        load_c[112:109] = 4'h3;     // baud_gen.acc = 3 -> giữ nguyên 3 khi chưa chạm last
        load_c[91:89]   = 3'b010;   // ier_reg = rx_done_ie
        load_c[92]      = 1'b1;     // rx_done_reg = 1
        load_c[96]      = 1'b0;     // irq = 0 -> sau 1 xung capture phải cập nhật tổ hợp lên 1!
        scan_shift_181(permute_logical_to_phys(load_c), dummy_v);
        scan_capture_one_cycle();
        scan_shift_181('0, cap_c);

        exp_c             = '0;
        mask_c            = '0;
        exp_c[108:97]     = 12'h006; mask_c[108:97]  = 12'hFFF; // baud_gen.cnt (5 -> 6)
        exp_c[112:109]    = 4'h3;    mask_c[112:109] = 4'hF;    // baud_gen.acc (giữ 3)
        exp_c[96]         = 1'b1;    mask_c[96]      = 1'b1;    // apb_regs.irq (0 -> 1)
        compare_scan_masked(
            permute_logical_to_phys(exp_c),
            cap_c,
            permute_logical_to_phys(mask_c),
            "ATPG_1CYCLE_CAPTURE"
        );

        begin
            logic [CHAIN_LEN-1:0] cap_a_log, cap_b_log;
            cap_a_log = unpermute_phys_to_logical(g_cap_a);
            cap_b_log = unpermute_phys_to_logical(g_cap_b);
            $display(
                "[G5.02 SUMMARY] chain_len=%0d bits_compared=%0d bit_errors=%0d first_mismatch_bit=%0d stim_ab_toggled_bits=%0d cap_A_regs=0x%012x cap_B_regs=0x%012x",
                CHAIN_LEN, g_bits_compared, g_bit_errors, g_first_mismatch_bit, g_stim_ab_toggled, cap_a_log[96:50], cap_b_log[96:50]
            );
        end
    endtask
    // G5.03: Cách ly hoàn toàn DFT ở chế độ thường (test_mode=0) khi đảo liên tục scan_en/scan_in
    //        & Kiểm chứng khôi phục sau khi vào/ra test_mode (cả bằng rst_n và scan-restore + soft_rst)
    task automatic run_g5_03();
        logic [31:0]  rdata;
        byte unsigned st;
        byte unsigned test_bytes[4];
        logic [CHAIN_LEN-1:0] cap_tmp;
        int unsigned  noise_lfsr;

        test_bytes = '{8'h55, 8'hAA, 8'h39, 8'hC6};
        noise_lfsr = 32'hF00D_CAFE;

        // 1. Cấu hình vòng lặp 8E1 @ 921600 baud trong khi liên tục đảo scan_en / scan_in (test_mode = 0)
        apply_hw_reset(1'b0);
        uart_loopback_en = 1'b1;
        pin_test_mode    = 1'b0;

        spi_xfer56(8'h85, 32'h0000_B001, rdata, st, 1'b1);
        check_cond(st == 8'h00, "Iso: ghi BAUD=0xB001 voi nhieu scan_en/scan_in");
        spi_xfer56(8'h82, 32'h0000_001B, rdata, st, 1'b1);
        check_cond(st == 8'h00, "Iso: ghi CFG=0x1B (8E1) voi nhieu scan_en/scan_in");
        spi_xfer56(8'h86, 32'h0000_0002, rdata, st, 1'b1);
        check_cond(st == 8'h00, "Iso: ghi IER=0x02 (rx_done_ie) voi nhieu scan_en/scan_in");

        for (int idx = 0; idx < 4; idx++) begin
            spi_xfer56(8'h80, {24'd0, test_bytes[idx]}, rdata, st, 1'b1);
            check_cond(st == 8'h00, $sformatf("Iso byte %0d: ghi TXDATA=0x%02x", idx, test_bytes[idx]));
            spi_xfer56(8'h83, 32'h0000_0001, rdata, st, 1'b1);
            check_cond(st == 8'h00, $sformatf("Iso byte %0d: ghi CTRL.start_tx=1", idx));

            // Trong suốt quá trình truyền nhận UART, đảo scan_en & scan_in ở mỗi chu kỳ clock
            for (int c = 0; c < 420; c++) begin
                @(negedge clk);
                noise_lfsr  = {noise_lfsr[30:0], noise_lfsr[31] ^ noise_lfsr[21] ^ noise_lfsr[1] ^ noise_lfsr[0]};
                pin_scan_en = noise_lfsr[0];
                pin_scan_in = noise_lfsr[1];
                #5.0;
                g_norm_so_checks++;
                check_cond(pin_scan_out === 1'b0, "Iso UART active: scan_out phai giu muc 0 tuyet doi khi test_mode=0");
                if (pin_scan_out !== 1'b0) g_norm_so_errors++;
                if ((pin_rx_done === 1'b1) && (pin_tx_done === 1'b1)) begin
                    break;
                end
            end

            check_cond(pin_rx_done === 1'b1, $sformatf("Iso byte %0d: rx_done phai bang 1", idx));
            check_cond(pin_parity_err === 1'b0, $sformatf("Iso byte %0d: parity_err phai bang 0", idx));
            check_cond(pin_irq === 1'b1, $sformatf("Iso byte %0d: irq phai bang 1", idx));

            spi_xfer56(8'h01, 32'd0, rdata, st, 1'b1);
            check_cond(
                (st == 8'h00) && (rdata[7:0] == test_bytes[idx]),
                $sformatf("Iso byte %0d: RXDATA=0x%02x (exp 0x%02x)", idx, rdata[7:0], test_bytes[idx])
            );
        end
        pin_scan_en = 1'b0;
        pin_scan_in = 1'b0;

        // 2. Xáo trộn toàn bộ 181 FF trong test_mode=1 rồi khôi phục bằng Reset phần cứng (Recovery A)
        scan_shift_181(make_prbs_vec(32'hDEAD_BEEF), cap_tmp);
        @(negedge clk);
        pin_test_mode = 1'b0;
        pin_scan_en   = 1'b0;
        rst_n         = 1'b0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (3) @(posedge clk);

        // Kiểm chứng NGAY giao dịch chức năng đầu tiên sau khi thoát test_mode + reset
        spi_xfer56(8'h05, 32'd0, rdata, st);
        check_cond((st == 8'h00) && (rdata == 32'h0000_900D), "RecoveryA: giao dich dau tien doc BAUD==0x900D");
        spi_xfer56(8'h04, 32'd0, rdata, st);
        check_cond((st == 8'h00) && (rdata == 32'h0000_0001), "RecoveryA: doc STAT==0x01");
        uart_loopback_en = 1'b1;
        spi_xfer56(8'h85, 32'h0000_B001, rdata, st);
        spi_xfer56(8'h82, 32'h0000_0003, rdata, st);
        spi_xfer56(8'h80, 32'h0000_007E, rdata, st);
        spi_xfer56(8'h83, 32'h0000_0001, rdata, st);
        repeat (380) @(posedge clk);
        spi_xfer56(8'h01, 32'd0, rdata, st);
        check_cond((st == 8'h00) && (rdata == 32'h0000_007E), $sformatf("RecoveryA: UART loopback 0x7E -> got 0x%02x", rdata[7:0]));

        // 3. Xáo trộn 181 FF rồi khôi phục bằng Scan-Load trạng thái sạch + CTRL.soft_rst KHÔNG cần rst_n (Recovery B)
        scan_shift_181(make_prbs_vec(32'hBAD0_CAFE), cap_tmp);
        scan_shift_181(expected_hw_reset_vec(), cap_tmp);
        @(negedge clk);
        pin_test_mode = 1'b0;
        pin_scan_en   = 1'b0;
        pin_scan_in   = 1'b0;
        repeat (3) @(posedge clk);

        spi_xfer56(8'h83, 32'h0000_0100, rdata, st); // CTRL.soft_rst = 1 ngay lập tức
        check_cond(st == 8'h00, "RecoveryB: giao dich dau tien CTRL.soft_rst=1 thanh cong");
        spi_xfer56(8'h85, 32'h0000_B001, rdata, st);
        spi_xfer56(8'h82, 32'h0000_0003, rdata, st);
        spi_xfer56(8'h80, 32'h0000_00E7, rdata, st);
        spi_xfer56(8'h83, 32'h0000_0001, rdata, st);
        repeat (380) @(posedge clk);
        spi_xfer56(8'h01, 32'd0, rdata, st);
        check_cond((st == 8'h00) && (rdata == 32'h0000_00E7), $sformatf("RecoveryB: UART loopback 0xE7 -> got 0x%02x", rdata[7:0]));

        $display(
            "[G5.03 SUMMARY] normal_mode_scan_out_checks=%0d violations=%0d",
            g_norm_so_checks, g_norm_so_errors
        );
    endtask
    // G5.04: Cặp chuyển trạng thái kề nhau qua mọi ranh giới module & Reset bất đồng bộ giữa lúc đang Shift
    task automatic run_g5_04();
        logic [CHAIN_LEN-1:0] pats[8];
        logic [CHAIN_LEN-1:0] cap_v;

        for (int i = 0; i < CHAIN_LEN; i++) begin
            pats[0][i] = bit'(i & 1);
            pats[1][i] = ~bit'(i & 1);
            pats[2][i] = bit'((i >> 1) & 1);
            pats[3][i] = ~bit'((i >> 1) & 1);
            pats[4][i] = bit'((i >> 2) & 1);
            pats[5][i] = ~bit'((i >> 2) & 1);
            pats[6][i] = 1'b1;
            pats[7][i] = 1'b0;
        end

        apply_hw_reset(1'b1);
        scan_shift_181(pats[0], cap_v);
        compare_scan_vec(expected_hw_reset_vec(), cap_v, "BOUNDARY_INIT_RST");

        for (int k = 0; k < 7; k++) begin
            scan_shift_181(pats[k + 1], cap_v);
            compare_scan_vec(pats[k], cap_v, $sformatf("BOUNDARY_PAT_%0d", k));
        end
        scan_shift_181('1, cap_v);
        compare_scan_vec(pats[7], cap_v, "BOUNDARY_PAT_7");

        // Đang giữ toàn 1s trong chuỗi với test_mode=1 & scan_en=1, ép rst_n=0 bất đồng bộ
        @(negedge clk);
        pin_test_mode = 1'b1;
        pin_scan_en   = 1'b1;
        pin_scan_in   = 1'b1;
        rst_n         = 1'b0;
        repeat (2) @(posedge clk);
        #2.0;
        pin_scan_in   = 1'b0;
        rst_n         = 1'b1;
        scan_shift_181('0, cap_v);
        compare_scan_vec(expected_hw_reset_vec(), cap_v, "ASYNC_RST_OVERRIDES_SCAN_SHIFT");

        $display(
            "[G5.04 SUMMARY] chain_len=%0d bits_compared=%0d bit_errors=%0d first_err_bit=%0d",
            CHAIN_LEN, g_bits_compared, g_bit_errors, g_first_mismatch_bit
        );
    endtask
    // Điều phối thực thi và xuất báo cáo chuẩn (sim.status + dft_metrics.json)
    initial begin
        int fd_st;
        int fd_js;
        string status_tag;
        bit    pass_ok;

        void'($value$plusargs("TEST=%s", g_test_name));
        void'($value$plusargs("SEED=%d", g_seed));
        $display("SEED %0d TEST %s", g_seed, g_test_name);

        case (g_test_name)
            "G5.01": run_g5_01();
            "G5.02": run_g5_02();
            "G5.03": run_g5_03();
            "G5.04": run_g5_04();
            default: begin
                g_errors++;
                $display("ERR Unknown G5 test ID: %s", g_test_name);
            end
        endcase

        pass_ok    = (g_errors == 0) && (g_bit_errors == 0) && (g_checks > 0);
        status_tag = pass_ok ? "PASS" : "FAIL";
        $display("%s %s checks=%0d errors=%0d", status_tag, g_test_name, g_checks, g_errors);

        fd_st = $fopen("sim.status", "w");
        if (fd_st != 0) begin
            $fdisplay(fd_st, "%0d", pass_ok ? 0 : 1);
            $fclose(fd_st);
        end

        fd_js = $fopen("dft_metrics.json", "w");
        if (fd_js != 0) begin
            $fdisplay(fd_js, "{");
            $fdisplay(fd_js, "  \"test\": \"%s\",", g_test_name);
            $fdisplay(fd_js, "  \"seed\": %0d,", g_seed);
            $fdisplay(fd_js, "  \"mode\": \"%s\",", SIM_MODE);
            $fdisplay(fd_js, "  \"pass\": %s,", pass_ok ? "true" : "false");
            $fdisplay(fd_js, "  \"status\": \"%s\",", status_tag);
            $fdisplay(fd_js, "  \"chain_length\": %0d,", CHAIN_LEN);
            $fdisplay(fd_js, "  \"checks\": %0d,", g_checks);
            $fdisplay(fd_js, "  \"errors\": %0d,", g_errors);
            $fdisplay(fd_js, "  \"bits_compared\": %0d,", g_bits_compared);
            $fdisplay(fd_js, "  \"bit_errors\": %0d,", g_bit_errors);
            $fdisplay(fd_js, "  \"first_mismatch_bit\": %0d,", g_first_mismatch_bit);
            $fdisplay(fd_js, "  \"stim_ab_toggled_bits\": %0d,", g_stim_ab_toggled);
            $fdisplay(fd_js, "  \"flipped_bits_a_vs_b\": %0d,", g_stim_ab_toggled);
            $fdisplay(fd_js, "  \"normal_mode_scan_out_checks\": %0d,", g_norm_so_checks);
            $fdisplay(fd_js, "  \"normal_mode_scan_out_errors\": %0d,", g_norm_so_errors);
            $fdisplay(fd_js, "  \"last_expected_hex\": \"0x%046x\",", g_last_expected);
            $fdisplay(fd_js, "  \"last_actual_hex\": \"0x%046x\"", g_last_actual);
            $fdisplay(fd_js, "}");
            $fclose(fd_js);
        end

        if (!pass_ok) begin
            $fatal(1, "FAIL %s checks=%0d errors=%0d", g_test_name, g_checks, g_errors);
        end
        $finish;
    end

endmodule
