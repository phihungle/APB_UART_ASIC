// UART transmitter with 16x baud tick timing and active-low CTS flow control
module uart_tx (
    input  wire       pclk,
    input  wire       presetn,
    input  wire       tick,
    input  wire       soft_rst,
    input  wire       start_tx,
    input  wire [7:0] tx_data,
    input  wire [1:0] data_bits,
    input  wire       parity_en,
    input  wire       parity_type,
    input  wire       stop_bits,
    input  wire       tx_dis,
    input  wire       cts_n,
    output reg        tx,
    output reg        tx_done
);
    wire [7:0] mask    = { &data_bits, data_bits[1], |data_bits, 5'b11111 };
    wire [7:0] dmasked = tx_data & mask;
    wire       par_x   = ^dmasked;

    localparam [2:0] IDLE     = 3'd0,
                     WAIT_CTS = 3'd1,
                     START    = 3'd2,
                     DATA     = 3'd3,
                     PARITY   = 3'd4,
                     STOP     = 3'd5;
    (* fsm_encoding = "none" *) reg [2:0] state;
    reg [3:0] tick_cnt;
    reg [2:0] bit_idx;

    reg [7:0] shreg;
    reg       par_en_r;
    reg       parity_bit;
    reg       stop2_r;
    reg [2:0] last_idx;

    wire bit_end = tick && (tick_cnt == 4'd15);

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            state      <= IDLE;
            tx         <= 1'b1;
            tx_done    <= 1'b1;
            tick_cnt   <= 4'd0;
            bit_idx    <= 3'd0;
            shreg      <= 8'd0;
            par_en_r   <= 1'b0;
            parity_bit <= 1'b0;
            stop2_r    <= 1'b0;
            last_idx   <= 3'd4;
        end else if (soft_rst) begin
            state      <= IDLE;
            tx         <= 1'b1;
            tx_done    <= 1'b1;
            tick_cnt   <= 4'd0;
            bit_idx    <= 3'd0;
            shreg      <= 8'd0;
            par_en_r   <= 1'b0;
            parity_bit <= 1'b0;
            stop2_r    <= 1'b0;
            last_idx   <= 3'd4;
        end else begin
            case (state)
                IDLE: begin
                    if (start_tx && !tx_dis) begin
                        shreg      <= dmasked;
                        par_en_r   <= parity_en;
                        parity_bit <= parity_type ? par_x : ~par_x;
                        stop2_r    <= stop_bits;
                        last_idx   <= {1'b1, data_bits};
                        tx_done    <= 1'b0;
                        state      <= WAIT_CTS;
                    end
                end

                WAIT_CTS: begin
                    if (tick && !cts_n) begin
                        tick_cnt <= 4'd0;
                        tx       <= 1'b0;
                        state    <= START;
                    end
                end

                START: begin
                    if (bit_end) begin
                        tick_cnt <= 4'd0;
                        bit_idx  <= 3'd0;
                        tx       <= shreg[0];
                        shreg    <= {1'b0, shreg[7:1]};
                        state    <= DATA;
                    end else if (tick) begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                DATA: begin
                    if (bit_end) begin
                        tick_cnt <= 4'd0;
                        if (bit_idx == last_idx) begin
                            if (par_en_r) begin
                                tx    <= parity_bit;
                                state <= PARITY;
                            end else begin
                                tx    <= 1'b1;
                                state <= STOP;
                            end
                        end else begin
                            bit_idx <= bit_idx + 3'd1;
                            tx      <= shreg[0];
                            shreg   <= {1'b0, shreg[7:1]};
                        end
                    end else if (tick) begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                PARITY: begin
                    if (bit_end) begin
                        tick_cnt <= 4'd0;
                        tx       <= 1'b1;
                        state    <= STOP;
                    end else if (tick) begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                STOP: begin
                    if (bit_end) begin
                        tick_cnt <= 4'd0;
                        if (stop2_r) begin
                            stop2_r <= 1'b0;
                        end else begin
                            tx_done <= 1'b1;
                            state   <= IDLE;
                        end
                    end else if (tick) begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                default: begin
                    state   <= IDLE;
                    tx      <= 1'b1;
                    tx_done <= 1'b1;
                end
            endcase
        end
    end
endmodule
