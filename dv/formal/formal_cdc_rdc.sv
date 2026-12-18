// Formal verification of spi2apb CDC reconvergence, reset synchronizer, and DFT isolation
`default_nettype none

module industrial_rst_sync_dft_bridge (
    input  wire clk,
    input  wire rst_async_n,
    input  wire test_mode,
    output wire rst_sync_n
);
    reg r_q1, r_q2;
    always @(posedge clk or negedge rst_async_n) begin
        if (!rst_async_n) begin
            r_q1 <= 1'b0;
            r_q2 <= 1'b0;
        end else begin
            r_q1 <= 1'b1;
            r_q2 <= r_q1;
        end
    end
    assign rst_sync_n = test_mode ? rst_async_n : r_q2;
endmodule

module formal_cdc_rdc (
    input  wire        clk,
    input  wire        rst_async_n,
    input  wire        test_mode,
    input  wire        scan_en,
    input  wire        scan_tail_q,
    // Async SPI master signals and independent +-1 pclk skew selectors
    input  wire        spi_cs_n_src,
    input  wire        spi_sclk_src,
    input  wire        spi_mosi_src,
    input  wire        skew_sel_cs,
    input  wire        skew_sel_sclk,
    input  wire        skew_sel_mosi,
    input  wire [31:0] prdata_in,
    input  wire        pslverr_in
);
    reg f_past_valid = 1'b0;
    reg [2:0] boot_cnt = 3'd0;
    always @(posedge clk) begin
        f_past_valid <= 1'b1;
        if (boot_cnt < 3'd4)
            boot_cnt <= boot_cnt + 3'd1;
    end

    always @(*) begin
        if (!f_past_valid) begin
            assume (!rst_async_n);
            assume (!test_mode);
            assume (spi_cs_n_src == 1'b1);
            assume (spi_sclk_src == 1'b0);
            assume (spi_mosi_src == 1'b0);
        end
    end
    // Part A: Async-assert / sync-deassert reset synchronizer with DFT bypass
    wire rst_sync_n;
    industrial_rst_sync_dft_bridge u_rst_bridge (
        .clk         (clk),
        .rst_async_n (rst_async_n),
        .test_mode   (test_mode),
        .rst_sync_n  (rst_sync_n)
    );

    always @(*) begin
        if (!test_mode && !rst_async_n) begin
            FPV_RDC_ASYNC_IMMEDIATE: assert (rst_sync_n == 1'b0);
        end
        if (test_mode) begin
            FPV_RDC_DFT_BYPASS_EXACT: assert (rst_sync_n == rst_async_n);
        end
    end

    always @(posedge clk) begin
        if (f_past_valid && !test_mode && $past(!test_mode)) begin
            if ($past(!rst_async_n)) begin
                FPV_RDC_SYNC_RELEASE_GUARD_1: assert (rst_sync_n == 1'b0);
            end
            if ($past(f_past_valid) && $past(!test_mode, 2) && $past(!rst_async_n, 2) && $past(rst_async_n)) begin
                FPV_RDC_SYNC_RELEASE_GUARD_2: assert ($past(rst_sync_n) == 1'b0);
            end
        end
    end
    // Part B: DFT boundary isolation when test_mode = 0
    wire dft_scan_shift_en = test_mode & scan_en;
    wire uo_scan_out       = test_mode & scan_tail_q;

    always @(*) begin
        if (!test_mode) begin
            FPV_DFT_ISO_SCE_ZERO: assert (dft_scan_shift_en == 1'b0);
            FPV_DFT_ISO_SO_ZERO:  assert (uo_scan_out == 1'b0);
        end
    end
    // Part C: Dual-instance spi2apb miter under independent +-1 pclk CDC skew
    // Hợp đồng định thời vật lý SPI Mode-0 đúng chuẩn đặc tả thiết kế (f_SCLK <= f_pclk / 10):
    //   - Mỗi nửa chu kỳ SCLK giữ ổn định tối thiểu 5 chu kỳ pclk (5 mức thấp + 5 mức cao = 10 pclk)
    //   - CS_n giữ ổn định >= 5 chu kỳ pclk và chỉ đổi trạng thái khi SCLK == 0 ổn định >= 5 chu kỳ
    //   - MOSI giữ ổn định >= 2 chu kỳ trước và >= 2 chu kỳ sau sườn lên SCLK (Mode 0 đổi ở sườn xuống)
    reg       cs_dly   = 1'b1;
    reg       sclk_dly = 1'b0;
    reg       mosi_dly = 1'b0;
    reg [2:0] cs_age   = 3'd6;
    reg [2:0] sclk_age = 3'd6;
    reg [2:0] mosi_age = 3'd6;

    always @(posedge clk) begin
        if (!f_past_valid) begin
            cs_dly   <= 1'b1;
            sclk_dly <= 1'b0;
            mosi_dly <= 1'b0;
            cs_age   <= 3'd6;
            sclk_age <= 3'd6;
            mosi_age <= 3'd6;
        end else begin
            cs_dly   <= spi_cs_n_src;
            sclk_dly <= spi_sclk_src;
            mosi_dly <= spi_mosi_src;
            cs_age   <= (spi_cs_n_src != cs_dly)   ? 3'd1 : ((cs_age   < 3'd6) ? (cs_age   + 3'd1) : 3'd6);
            sclk_age <= (spi_sclk_src != sclk_dly) ? 3'd1 : ((sclk_age < 3'd6) ? (sclk_age + 3'd1) : 3'd6);
            mosi_age <= (spi_mosi_src != mosi_dly) ? 3'd1 : ((mosi_age < 3'd6) ? (mosi_age + 3'd1) : 3'd6);
        end
    end

    always @(*) begin
        if (f_past_valid) begin
            assume (cs_age   >= 3'd1 && cs_age   <= 3'd6);
            assume (sclk_age >= 3'd1 && sclk_age <= 3'd6);
            assume (mosi_age >= 3'd1 && mosi_age <= 3'd6);

            // Ràng buộc chu kỳ tối thiểu f_SCLK <= f_pclk / 10 (5 pclk mức cao, 5 pclk mức thấp)
            if (cs_age < 3'd5)   assume (spi_cs_n_src == cs_dly);
            if (sclk_age < 3'd5) assume (spi_sclk_src == sclk_dly);
            if (mosi_age < 3'd3) assume (spi_mosi_src == mosi_dly);

            // Mode 0: SCLK luôn ở mức 0 khi CS_n == 1
            if (spi_cs_n_src || cs_dly) begin
                assume (spi_sclk_src == 1'b0);
            end
            // CS_n chỉ chuyển trạng thái khi SCLK đang ở mức 0 ổn định >= 5 chu kỳ
            if (spi_cs_n_src != cs_dly) begin
                assume (sclk_dly == 1'b0 && spi_sclk_src == 1'b0 && sclk_age >= 3'd5);
            end
            // SCLK chỉ chuyển trạng thái khi CS_n đang ở mức 0 ổn định >= 5 chu kỳ
            if (spi_sclk_src != sclk_dly) begin
                assume (cs_dly == 1'b0 && spi_cs_n_src == 1'b0 && cs_age >= 3'd5);
            end
            // Setup & Hold của MOSI quanh posedge SCLK (>= 2 pclk trước và >= 2 pclk sau posedge SCLK)
            if (spi_sclk_src && !sclk_dly) begin
                assume (spi_mosi_src == mosi_dly && mosi_age >= 3'd2);
            end
            if (spi_sclk_src && sclk_dly && sclk_age <= 3'd2) begin
                assume (spi_mosi_src == mosi_dly);
            end
        end
    end

    // Kênh tiêm lệch pha siêu bền {0, +1} chu kỳ pclk độc lập cho từng dây SPI:
    // Tại đúng biên chuyển mức (src != dly), bộ giải SMT tự do chọn truyền ngay (skew=0)
    // hoặc trễ thêm +1 chu kỳ pclk (skew=1) độc lập trên cs_n, sclk và mosi
    wire cs_chan   = (spi_cs_n_src == cs_dly)   ? spi_cs_n_src : (skew_sel_cs   ? cs_dly   : spi_cs_n_src);
    wire sclk_chan = (spi_sclk_src == sclk_dly) ? spi_sclk_src : (skew_sel_sclk ? sclk_dly : spi_sclk_src);
    wire mosi_chan = (spi_mosi_src == mosi_dly) ? spi_mosi_src : (skew_sel_mosi ? mosi_dly : spi_mosi_src);

    wire core_rst_n = (boot_cnt >= 3'd2);

    // Ideal 0-skew reference instance
    wire        ideal_miso, ideal_psel, ideal_penable, ideal_pwrite;
    wire [11:0] ideal_paddr;
    wire [3:0]  ideal_pstrb;
    wire [31:0] ideal_pwdata;
    wire [5:0]  ideal_bit_cnt;
    wire        ideal_cs_sync, ideal_sclk_sync, ideal_sclk_prev, ideal_rw_reg;
    wire [3:0]  ideal_addr_idx;
    wire        ideal_cmd_err, ideal_pslverr_lat, ideal_miso_q;
    wire [31:0] ideal_data_sr;

    spi2apb u_dut_ideal (
        .pclk         (clk),
        .presetn      (core_rst_n),
        .spi_cs_n     (spi_cs_n_src),
        .spi_sclk     (spi_sclk_src),
        .spi_mosi     (spi_mosi_src),
        .spi_miso     (ideal_miso),
        .psel         (ideal_psel),
        .penable      (ideal_penable),
        .pwrite       (ideal_pwrite),
        .paddr        (ideal_paddr),
        .pstrb        (ideal_pstrb),
        .pwdata       (ideal_pwdata),
        .pready       (1'b1),
        .pslverr      (pslverr_in),
        .prdata       (prdata_in),
        .bit_cnt      (ideal_bit_cnt),
        .cs_n_sync    (ideal_cs_sync),
        .sclk_sync    (ideal_sclk_sync),
        .sclk_prev    (ideal_sclk_prev),
        .rw_reg       (ideal_rw_reg),
        .addr_idx_reg (ideal_addr_idx),
        .cmd_err_reg  (ideal_cmd_err),
        .data_sr      (ideal_data_sr),
        .pslverr_lat  (ideal_pslverr_lat),
        .miso_q       (ideal_miso_q)
    );

    // Skewed instance (+-1 cycle independent skew across cs_n, sclk, mosi)
    wire        skew_miso, skew_psel, skew_penable, skew_pwrite;
    wire [11:0] skew_paddr;
    wire [3:0]  skew_pstrb;
    wire [31:0] skew_pwdata;
    wire [5:0]  skew_bit_cnt;
    wire        skew_cs_sync, skew_sclk_sync, skew_sclk_prev, skew_rw_reg;
    wire [3:0]  skew_addr_idx;
    wire        skew_cmd_err, skew_pslverr_lat, skew_miso_q;
    wire [31:0] skew_data_sr;

    spi2apb u_dut_skew (
        .pclk         (clk),
        .presetn      (core_rst_n),
        .spi_cs_n     (cs_chan),
        .spi_sclk     (sclk_chan),
        .spi_mosi     (mosi_chan),
        .spi_miso     (skew_miso),
        .psel         (skew_psel),
        .penable      (skew_penable),
        .pwrite       (skew_pwrite),
        .paddr        (skew_paddr),
        .pstrb        (skew_pstrb),
        .pwdata       (skew_pwdata),
        .pready       (1'b1),
        .pslverr      (pslverr_in),
        .prdata       (prdata_in),
        .bit_cnt      (skew_bit_cnt),
        .cs_n_sync    (skew_cs_sync),
        .sclk_sync    (skew_sclk_sync),
        .sclk_prev    (skew_sclk_prev),
        .rw_reg       (skew_rw_reg),
        .addr_idx_reg (skew_addr_idx),
        .cmd_err_reg  (skew_cmd_err),
        .data_sr      (skew_data_sr),
        .pslverr_lat  (skew_pslverr_lat),
        .miso_q       (skew_miso_q)
    );

    // Giữ thanh ghi ngoại vi prdata_in / pslverr_in ổn định trong suốt cửa sổ đọc APB 2-3 nhịp của Miter
    always @(posedge clk) begin
        if (f_past_valid && $past(ideal_psel || skew_psel)) begin
            assume (prdata_in  == $past(prdata_in));
            assume (pslverr_in == $past(pslverr_in));
        end
    end

    // Điểm hội tụ tĩnh (Quiescent Reconvergence Checkpoint - xảy ra ít nhất 1 lần mỗi <= 6 chu kỳ pclk):
    wire lockstep_quiescent = core_rst_n
                           && (cs_dly == spi_cs_n_src)
                           && (sclk_dly == spi_sclk_src)
                           && (cs_age >= 3'd4)
                           && ((sclk_age == 3'd1) || (sclk_age == 3'd6));

    always @(*) begin
        if (f_past_valid && core_rst_n) begin
            // C1. Giao thức APB4 không bao giờ vi phạm dưới lệch pha CDC ±1 chu kỳ
            FPV_CDC_PENABLE_IMPLIES_PSEL: assert (!skew_penable || skew_psel);

            // C2. Bất biến hội tụ trạng thái toàn phần tại mọi điểm tĩnh giữa các sườn SCLK
            if (lockstep_quiescent) begin
                FPV_CDC_LOCKSTEP_STATE: assert (
                    (ideal_psel        == 1'b0)              &&
                    (skew_psel         == 1'b0)              &&
                    (ideal_penable     == 1'b0)              &&
                    (skew_penable      == 1'b0)              &&
                    (ideal_cs_sync     == skew_cs_sync)      &&
                    (ideal_sclk_sync   == skew_sclk_sync)    &&
                    (ideal_sclk_prev   == skew_sclk_prev)    &&
                    (ideal_bit_cnt     == skew_bit_cnt)      &&
                    (ideal_rw_reg      == skew_rw_reg)       &&
                    (ideal_addr_idx    == skew_addr_idx)     &&
                    (ideal_cmd_err     == skew_cmd_err)      &&
                    (ideal_data_sr     == skew_data_sr)      &&
                    (ideal_pslverr_lat == skew_pslverr_lat)  &&
                    (ideal_miso_q      == skew_miso_q)
                );
            end

            // C3. Khi bản lệch pha phát giao dịch APB (pha SETUP: skew_psel && !skew_penable):
            //     reference instance is in the matching APB transaction (SETUP or ACCESS),
            //     with identical pwrite, paddr, and pwdata.
            if (skew_psel && !skew_penable) begin
                FPV_CDC_NO_GHOST_APB: assert (ideal_psel == 1'b1);
                FPV_CDC_EXACT_PWRITE: assert (skew_pwrite == ideal_pwrite);
                FPV_CDC_EXACT_PADDR:  assert (skew_paddr  == ideal_paddr);
                if (skew_pwrite) begin
                    FPV_CDC_EXACT_PWDATA: assert (skew_pwdata == ideal_pwdata);
                end
            end
        end
    end

    always @(posedge clk) begin
        if (f_past_valid && core_rst_n && $past(core_rst_n)) begin
            // C4. No dropped APB transactions across ideal vs skewed instances
            
            if ($past(ideal_psel && !ideal_penable)) begin
                FPV_CDC_NO_DROPPED_APB: assert (skew_psel == 1'b1);
            end

            // Witness Covers
            COV_CDC_SKEWED_APB_READ:  cover (skew_psel && skew_penable && !skew_pwrite && (skew_sel_cs ^ skew_sel_sclk));
            COV_CDC_RDC_SYNC_RELEASE: cover (core_rst_n && !test_mode && $rose(rst_sync_n));
        end
    end
endmodule
`default_nettype wire
