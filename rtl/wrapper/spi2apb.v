// 56-bit SPI Mode 0 slave to AMBA APB4 master bridge
module spi2apb (
    input  wire        pclk,
    input  wire        presetn,

    // SPI Mode 0 slave interface
    input  wire        spi_cs_n,
    input  wire        spi_sclk,
    input  wire        spi_mosi,
    output wire        spi_miso,

    // APB4 master interface
    output reg         psel,
    output reg         penable,
    output reg         pwrite,
    output wire [11:0] paddr,
    output wire [3:0]  pstrb,
    output wire [31:0] pwdata,
    input  wire        pready,
    input  wire        pslverr,
    input  wire [31:0] prdata
);

    wire cs_n_sync;
    wire sclk_sync;
    wire mosi_sync;

    sync_2ff #(.RESET_VALUE(1'b1)) u_sync_cs (
        .pclk     (pclk),
        .presetn  (presetn),
        .async_in (spi_cs_n),
        .sync_out (cs_n_sync)
    );

    sync_2ff #(.RESET_VALUE(1'b0)) u_sync_sclk (
        .pclk     (pclk),
        .presetn  (presetn),
        .async_in (spi_sclk),
        .sync_out (sclk_sync)
    );

    sync_2ff #(.RESET_VALUE(1'b0)) u_sync_mosi (
        .pclk     (pclk),
        .presetn  (presetn),
        .async_in (spi_mosi),
        .sync_out (mosi_sync)
    );

    reg sclk_prev;
    wire sclk_rise = (~cs_n_sync) && (~sclk_prev) && sclk_sync;
    wire sclk_fall = (~cs_n_sync) && sclk_prev && (~sclk_sync);

    reg [5:0]  bit_cnt;
    reg        rw_reg;
    reg [3:0]  addr_idx_reg;
    reg        cmd_err_reg;
    reg [31:0] data_sr;
    reg        pslverr_lat;
    reg        miso_q;

    wire [7:0] cmd_nxt     = {data_sr[6:0], mosi_sync};
    wire       apb_trig_rd = sclk_rise && (bit_cnt == 6'd7)  && (!cmd_nxt[7]) && (cmd_nxt[6:4] == 3'b000);
    wire       apb_trig_wr = sclk_rise && (bit_cnt == 6'd47) && rw_reg && (!cmd_err_reg);

    wire apb_done          = psel && penable && pready;
    wire data_sr_cmd_clr   = sclk_rise && (bit_cnt == 6'd7);
    wire data_sr_shift_in  = sclk_rise && ((bit_cnt < 6'd7) || (rw_reg && (!cmd_err_reg) && (bit_cnt >= 6'd16) && (bit_cnt <= 6'd47)));
    wire data_sr_shift_out = sclk_fall && (!rw_reg) && (!cmd_err_reg) && (bit_cnt >= 6'd16) && (bit_cnt <= 6'd47);

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            sclk_prev    <= 1'b0;
            psel         <= 1'b0;
            penable      <= 1'b0;
            pwrite       <= 1'b0;
            bit_cnt      <= 6'd0;
            rw_reg       <= 1'b0;
            addr_idx_reg <= 4'd0;
            cmd_err_reg  <= 1'b0;
            data_sr      <= 32'd0;
            pslverr_lat  <= 1'b0;
            miso_q       <= 1'b0;
        end else begin
            if (sclk_prev != sclk_sync) begin
                sclk_prev <= sclk_sync;
            end

            // 56-bit SPI frame tracking (idle when cs_n_sync is high)
            if (cs_n_sync) begin
                if (|{bit_cnt, rw_reg, cmd_err_reg, miso_q}) begin
                    bit_cnt     <= 6'd0;
                    rw_reg      <= 1'b0;
                    cmd_err_reg <= 1'b0;
                    miso_q      <= 1'b0;
                end
            end else begin
                if (sclk_rise && (bit_cnt < 6'd56)) begin
                    bit_cnt <= bit_cnt + 6'd1;
                    if (bit_cnt == 6'd7) begin
                        rw_reg       <= cmd_nxt[7];
                        addr_idx_reg <= cmd_nxt[3:0];
                        cmd_err_reg  <= (cmd_nxt[6:4] != 3'b000);
                    end
                end

                if (sclk_fall) begin
                    if ((!rw_reg) && (!cmd_err_reg) && (bit_cnt >= 6'd16) && (bit_cnt <= 6'd47)) begin
                        miso_q <= data_sr[31];
                    end else if (bit_cnt == 6'd54) begin
                        miso_q <= cmd_err_reg;
                    end else if (bit_cnt == 6'd55) begin
                        miso_q <= pslverr_lat;
                    end else begin
                        miso_q <= 1'b0;
                    end
                end
            end

            // Shared 32-bit shift/capture register
            if (apb_done) begin
                data_sr <= pwrite ? 32'd0 : prdata;
            end else if (data_sr_cmd_clr) begin
                data_sr <= 32'd0;
            end else if (data_sr_shift_in || data_sr_shift_out) begin
                data_sr <= {data_sr[30:0], data_sr_shift_in ? mosi_sync : 1'b0};
            end

            // Latch APB slave error flag for status byte B6
            if (apb_done) begin
                pslverr_lat <= pslverr;
            end else if (cs_n_sync || data_sr_cmd_clr) begin
                if (pslverr_lat) pslverr_lat <= 1'b0;
            end

            // APB4 master state machine encoded on {psel, penable}
            if (psel || penable || apb_trig_rd || apb_trig_wr) begin
                if (!psel) begin
                    penable <= 1'b0;
                    if (apb_trig_rd || apb_trig_wr) begin
                        psel   <= 1'b1;
                        pwrite <= apb_trig_wr;
                    end
                end else if (!penable) begin
                    penable <= 1'b1;
                end else if (pready) begin
                    psel    <= 1'b0;
                    penable <= 1'b0;
                end
            end
        end
    end

    assign paddr    = {6'd0, addr_idx_reg, 2'b00};
    assign pstrb    = {4{pwrite}};
    assign pwdata   = data_sr;
    assign spi_miso = cs_n_sync ? 1'b0 : miso_q;

endmodule
