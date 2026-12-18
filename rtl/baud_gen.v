// 16-bit Q12.4 fractional baud tick generator (16x oversampling)
module baud_gen (
    input  wire        pclk,
    input  wire        presetn,
    input  wire        soft_rst,
    input  wire        baud_en,
    input  wire [11:0] div_int,
    input  wire [3:0]  div_frac,
    output reg         tick
);
    localparam LEN_W = 13;
    localparam [11:0] PARK_CNT = 12'd6;

    reg  [11:0]      cnt;
    reg  [3:0]       acc;

    wire [4:0]       acc_sum = {1'b0, acc} + {1'b0, div_frac};
    wire             carry   = acc_sum[4];
    wire [LEN_W-1:0] len     = {1'b0, div_int} + {{(LEN_W-1){1'b0}}, carry};
    wire [LEN_W-1:0] cnt_nxt = {1'b0, cnt} + {{(LEN_W-1){1'b0}}, 1'b1};
    wire             last    = (cnt_nxt >= len);
    wire             need_park = (cnt != PARK_CNT) | tick;

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            cnt  <= 12'd0;
            acc  <= 4'd0;
            tick <= 1'b0;
        end else if (soft_rst) begin
            cnt  <= 12'd0;
            acc  <= 4'd0;
            tick <= 1'b0;
        end else if (baud_en) begin
            tick <= last;
            if (last) begin
                cnt <= 12'd0;
                acc <= acc_sum[3:0];
            end else begin
                cnt <= cnt_nxt[11:0];
            end
        end else if (need_park) begin
            cnt  <= PARK_CNT;
            tick <= 1'b0;
        end
    end
endmodule
