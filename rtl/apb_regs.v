// APB4 slave register file, address decoder, error checker (pslverr), and IRQ logic
module apb_regs (
    input  wire        pclk,
    input  wire        presetn,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [11:0] paddr,
    input  wire [3:0]  pstrb,
    input  wire [31:0] pwdata,
    output wire        pready,
    output wire        pslverr,
    output reg  [31:0] prdata,
    output wire        soft_rst,
    output wire        start_tx,
    output wire [7:0]  tx_data,
    output wire [1:0]  data_bits,
    output wire        stop_bits,
    output wire        parity_en,
    output wire        parity_type,
    output wire        tx_dis,
    output wire        rx_dis,
    output wire [11:0] div_int,
    output wire [3:0]  div_frac,
    input  wire        tx_done,
    input  wire        rx_busy,
    input  wire [7:0]  rx_in_data,
    input  wire        rx_in_valid,
    input  wire        rx_in_perr,
    input  wire        rx_in_ferr,
    output wire        rx_done,
    output wire        parity_err,
    output reg         irq
);
    localparam [11:0] ADDR_TXDATA = 12'h000,
                      ADDR_RXDATA = 12'h004,
                      ADDR_CFG    = 12'h008,
                      ADDR_CTRL   = 12'h00C,
                      ADDR_STAT   = 12'h010,
                      ADDR_BAUD   = 12'h014,
                      ADDR_IER    = 12'h018;

    localparam [15:0] BAUD_RST    = 16'h900D;

    reg [7:0]  txdata_reg;
    reg [7:0]  rxdata_reg;
    reg [6:0]  cfg_reg;
    reg [15:0] baud_reg;
    reg [2:0]  ier_reg;

    reg        rx_done_reg;
    reg        parity_err_reg;
    reg        frame_err_reg;
    reg        overrun_reg;

    wire sel_txdata = (paddr == ADDR_TXDATA);
    wire sel_rxdata = (paddr == ADDR_RXDATA);
    wire sel_cfg    = (paddr == ADDR_CFG);
    wire sel_ctrl   = (paddr == ADDR_CTRL);
    wire sel_stat   = (paddr == ADDR_STAT);
    wire sel_baud   = (paddr == ADDR_BAUD);
    wire sel_ier    = (paddr == ADDR_IER);

    wire addr_valid = sel_txdata | sel_rxdata | sel_cfg | sel_ctrl
                    | sel_stat   | sel_baud   | sel_ier;

    wire apb_access = psel & penable;
    wire apb_write  = apb_access & pwrite;
    wire apb_read   = apb_access & ~pwrite;

    wire ctrl_soft_rst_req = sel_ctrl & pstrb[1] & pwdata[8];
    wire ctrl_start_tx_req = sel_ctrl & pstrb[0] & pwdata[0];

    wire baud_b0_zero = pstrb[0] ? (pwdata[7:0]  == 8'd0) : (baud_reg[7:0]  == 8'd0);
    wire baud_b1_zero = pstrb[1] ? (pwdata[11:8] == 4'd0) : (baud_reg[11:8] == 4'd0);

    wire err_e1 = ~addr_valid;
    wire err_e2 = pwrite & (sel_rxdata | sel_stat);
    wire err_e3 = pwrite & ~tx_done & (
                      (sel_txdata & pstrb[0]) |
                      (ctrl_start_tx_req & ~ctrl_soft_rst_req)
                  );
    wire err_e4 = pwrite & (~tx_done | rx_busy) & (
                      (sel_cfg  & pstrb[0]) |
                      (sel_baud & (pstrb[0] | pstrb[1]))
                  );
    wire err_e5 = pwrite & sel_baud & baud_b0_zero & baud_b1_zero;

    wire pslverr_int = apb_access & (err_e1 | err_e2 | err_e3 | err_e4 | err_e5);
    wire wr_valid    = apb_write & ~pslverr_int;

    assign pready  = 1'b1;
    assign pslverr = pslverr_int & presetn;

    // Break false combinational loop rx_busy -> err_e4 -> pslverr_int -> soft_rst
    wire soft_rst_cmd = apb_write & ctrl_soft_rst_req;
    wire start_tx_cmd = wr_valid & ctrl_start_tx_req & ~ctrl_soft_rst_req;

    assign soft_rst = soft_rst_cmd;
    assign start_tx = start_tx_cmd;

    wire rxdata_rd = apb_read & sel_rxdata;

    reg [7:0] rxdata_nxt;
    reg       rx_done_nxt;
    reg       parity_err_nxt;
    reg       frame_err_nxt;
    reg       overrun_nxt;

    always @(*) begin
        rxdata_nxt     = rxdata_reg;
        rx_done_nxt    = rx_done_reg;
        parity_err_nxt = parity_err_reg;
        frame_err_nxt  = frame_err_reg;
        overrun_nxt    = overrun_reg;

        if (rxdata_rd) begin
            rx_done_nxt    = 1'b0;
            parity_err_nxt = 1'b0;
            frame_err_nxt  = 1'b0;
            overrun_nxt    = 1'b0;
        end

        if (rx_in_valid) begin
            if (!rx_done_reg || rxdata_rd) begin
                rxdata_nxt     = rx_in_data;
                rx_done_nxt    = 1'b1;
                parity_err_nxt = rx_in_perr;
                frame_err_nxt  = rx_in_ferr;
            end else begin
                overrun_nxt    = 1'b1;
            end
        end
    end

    wire [2:0] ier_nxt = (wr_valid && sel_ier && pstrb[0]) ? pwdata[2:0] : ier_reg;
    wire tx_done_AfterCmd = tx_done & ~(start_tx_cmd & ~cfg_reg[5]);
    wire err_any_nxt      = parity_err_nxt | frame_err_nxt | overrun_nxt;
    wire irq_nxt          = (ier_nxt[0] & tx_done_AfterCmd)
                          | (ier_nxt[1] & rx_done_nxt)
                          | (ier_nxt[2] & err_any_nxt);

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            txdata_reg     <= 8'd0;
            rxdata_reg     <= 8'd0;
            cfg_reg        <= 7'd0;
            baud_reg       <= BAUD_RST;
            ier_reg        <= 3'd0;
            rx_done_reg    <= 1'b0;
            parity_err_reg <= 1'b0;
            frame_err_reg  <= 1'b0;
            overrun_reg    <= 1'b0;
            irq            <= 1'b0;
        end else if (soft_rst_cmd) begin
            txdata_reg     <= 8'd0;
            rxdata_reg     <= 8'd0;
            cfg_reg        <= 7'd0;
            baud_reg       <= BAUD_RST;
            ier_reg        <= 3'd0;
            rx_done_reg    <= 1'b0;
            parity_err_reg <= 1'b0;
            frame_err_reg  <= 1'b0;
            overrun_reg    <= 1'b0;
            irq            <= 1'b0;
        end else begin
            if (wr_valid) begin
                if (sel_txdata && pstrb[0]) begin
                    txdata_reg <= pwdata[7:0];
                end
                if (sel_cfg && pstrb[0]) begin
                    cfg_reg <= pwdata[6:0];
                end
                if (sel_baud && pstrb[0]) begin
                    baud_reg[7:0] <= pwdata[7:0];
                end
                if (sel_baud && pstrb[1]) begin
                    baud_reg[15:8] <= pwdata[15:8];
                end
                if (sel_ier && pstrb[0]) begin
                    ier_reg <= pwdata[2:0];
                end
            end

            if (rxdata_rd || rx_in_valid) begin
                rxdata_reg     <= rxdata_nxt;
                rx_done_reg    <= rx_done_nxt;
                parity_err_reg <= parity_err_nxt;
                frame_err_reg  <= frame_err_nxt;
                overrun_reg    <= overrun_nxt;
            end

            if (irq != irq_nxt) begin
                irq <= irq_nxt;
            end
        end
    end

    wire [31:0] stat_val = {
        24'd0,
        overrun_reg,
        frame_err_reg,
        cfg_reg[6],
        cfg_reg[5],
        rx_busy,
        parity_err_reg,
        rx_done_reg,
        tx_done
    };

    always @(*) begin
        prdata = 32'd0;
        if (apb_read) begin
            prdata = ({32{sel_txdata}} & {24'd0, txdata_reg})
                   | ({32{sel_rxdata}} & {24'd0, rxdata_reg})
                   | ({32{sel_cfg}}    & {25'd0, cfg_reg})
                   | ({32{sel_stat}}   & stat_val)
                   | ({32{sel_baud}}   & {16'd0, baud_reg})
                   | ({32{sel_ier}}    & {29'd0, ier_reg});
        end
    end

    assign tx_data     = txdata_reg;
    assign data_bits   = cfg_reg[1:0];
    assign stop_bits   = cfg_reg[2];
    assign parity_en   = cfg_reg[3];
    assign parity_type = cfg_reg[4];
    assign tx_dis      = cfg_reg[5];
    assign rx_dis      = cfg_reg[6];
    assign div_int     = baud_reg[11:0];
    assign div_frac    = baud_reg[15:12];
    assign rx_done     = rx_done_reg;
    assign parity_err  = parity_err_reg;

    wire _unused_ok = &{1'b0, pstrb[3:2], pwdata[31:16], 1'b0};
endmodule
