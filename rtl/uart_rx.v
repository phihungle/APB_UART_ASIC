// UART receiver with 16x oversampling, start-bit glitch filter, and 3-sample majority vote
module uart_rx (
    input  wire       pclk,
    input  wire       presetn,
    input  wire       soft_rst,
    input  wire       rx,
    input  wire       tick,
    input  wire [1:0] data_bits,
    input  wire       stop_bits,
    input  wire       parity_en,
    input  wire       parity_type,
    input  wire       rx_dis,
    input  wire       rx_done,
    output reg  [7:0] rx_data,
    output reg        rx_valid,
    output reg        parity_err,
    output reg        frame_err,
    output wire       rx_busy,
    output wire       rts_n,
    output wire       rx_active
);
    localparam [2:0] S_IDLE   = 3'd0,
                     S_START  = 3'd1,
                     S_DATA   = 3'd2,
                     S_PARITY = 3'd3,
                     S_STOP   = 3'd4;
    (* fsm_encoding = "none" *) reg [2:0] state;
    reg       rx_prev;
    reg       rts_n_rst;
    reg [3:0] tick_count;
    reg       sample_d2;
    reg       sample_d1;
    reg [2:0] bit_index;
    reg [2:0] last_bit;
    reg [7:0] data_work;
    reg       parity_acc;
    reg       parity_err_work;
    reg       frame_err_work;
    reg       parity_en_q;
    reg       parity_type_q;
    reg       stop_two_q;
    reg       second_stop;

    wire sampled_bit = (sample_d2 & sample_d1)
                     | (sample_d2 & rx)
                     | (sample_d1 & rx);

    wire expected_parity = parity_type_q ? parity_acc : ~parity_acc;

    assign rx_busy = (state == S_DATA) || (state == S_PARITY) || (state == S_STOP) || rx_valid;
    assign rx_active = rx_busy || (state == S_START || state[2]);
    assign rts_n = rts_n_rst | rx_dis | rx_done;

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            state           <= S_IDLE;
            rx_prev         <= 1'b1;
            tick_count      <= 4'd0;
            sample_d2       <= 1'b1;
            sample_d1       <= 1'b1;
            bit_index       <= 3'd0;
            last_bit        <= 3'd4;
            data_work       <= 8'd0;
            parity_acc      <= 1'b0;
            parity_err_work <= 1'b0;
            frame_err_work  <= 1'b0;
            parity_en_q     <= 1'b0;
            parity_type_q   <= 1'b0;
            stop_two_q      <= 1'b0;
            second_stop     <= 1'b0;
            rx_data         <= 8'd0;
            rx_valid        <= 1'b0;
            parity_err      <= 1'b0;
            frame_err       <= 1'b0;
            rts_n_rst       <= 1'b1;
        end else if (soft_rst) begin
            state           <= S_IDLE;
            rx_prev         <= rx;
            tick_count      <= 4'd0;
            sample_d2       <= 1'b1;
            sample_d1       <= 1'b1;
            bit_index       <= 3'd0;
            last_bit        <= 3'd4;
            data_work       <= 8'd0;
            parity_acc      <= 1'b0;
            parity_err_work <= 1'b0;
            frame_err_work  <= 1'b0;
            parity_en_q     <= 1'b0;
            parity_type_q   <= 1'b0;
            stop_two_q      <= 1'b0;
            second_stop     <= 1'b0;
            rx_data         <= 8'd0;
            rx_valid        <= 1'b0;
            parity_err      <= 1'b0;
            frame_err       <= 1'b0;
            rts_n_rst       <= 1'b1;
        end else begin
            if (rx_prev != rx) rx_prev   <= rx;
            if (rx_valid)      rx_valid  <= 1'b0;
            if (rts_n_rst)     rts_n_rst <= 1'b0;

            if (rx_dis) begin
                state      <= S_IDLE;
                tick_count <= 4'd0;
            end else if (state == S_IDLE) begin
                if (rx_prev && !rx) begin
                    tick_count <= 4'd0;
                    state      <= S_START;
                end
            end else if ((state == S_START) && (tick_count < 4'd7) && rx && rx_prev) begin
                tick_count <= 4'd0;
                state      <= S_IDLE;
            end else if (tick) begin
                if (state == S_START) begin
                    if (tick_count == 4'd7) begin
                        tick_count <= 4'd0;
                        if (!rx) begin
                            last_bit        <= {1'b1, data_bits};
                            bit_index       <= 3'd0;
                            data_work       <= 8'd0;
                            parity_acc      <= 1'b0;
                            parity_err_work <= 1'b0;
                            frame_err_work  <= 1'b0;
                            parity_en_q     <= parity_en;
                            parity_type_q   <= parity_type;
                            stop_two_q      <= stop_bits;
                            second_stop     <= 1'b0;
                            state           <= S_DATA;
                        end else begin
                            state           <= S_IDLE;
                        end
                    end else begin
                        tick_count <= tick_count + 4'd1;
                    end
                end else begin
                    if (tick_count == 4'd13) sample_d2 <= rx;
                    if (tick_count == 4'd14) sample_d1 <= rx;

                    if (tick_count == 4'd15) begin
                        tick_count <= 4'd0;
                        case (state)
                            S_DATA: begin
                                data_work[bit_index] <= sampled_bit;
                                parity_acc           <= parity_acc ^ sampled_bit;
                                if (bit_index == last_bit) begin
                                    state <= parity_en_q ? S_PARITY : S_STOP;
                                end else begin
                                    bit_index <= bit_index + 3'd1;
                                end
                            end

                            S_PARITY: begin
                                parity_err_work <= sampled_bit ^ expected_parity;
                                state           <= S_STOP;
                            end

                            S_STOP: begin
                                if (stop_two_q && !second_stop) begin
                                    frame_err_work <= !sampled_bit;
                                    second_stop    <= 1'b1;
                                end else begin
                                    rx_data    <= data_work;
                                    parity_err <= parity_err_work;
                                    frame_err  <= frame_err_work | !sampled_bit;
                                    rx_valid   <= 1'b1;
                                    state      <= S_IDLE;
                                end
                            end

                            default: begin
                                state <= S_IDLE;
                            end
                        endcase
                    end else begin
                        tick_count <= tick_count + 4'd1;
                    end
                end
            end
        end
    end
endmodule
