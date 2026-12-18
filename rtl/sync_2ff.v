// Two-stage flip-flop synchronizer for asynchronous inputs
module sync_2ff #(
    parameter [0:0] RESET_VALUE = 1'b1
) (
    input  wire pclk,
    input  wire presetn,
    input  wire async_in,
    (* ASYNC_REG = "TRUE" *) output reg sync_out
);
    (* ASYNC_REG = "TRUE" *) reg meta_q;
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            meta_q   <= RESET_VALUE;
            sync_out <= RESET_VALUE;
        end else begin
            meta_q   <= async_in;
            sync_out <= meta_q;
        end
    end
endmodule
