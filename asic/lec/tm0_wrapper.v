// Wrapper tying ui_in[7] (test_mode) = 0 with ui_in[6:5] left unconstrained for EQY
module tt_um_hust_apb_uart_tm0 (
    input  wire [6:0] ui_in_low,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    tt_um_hust_apb_uart u_dut (
        .ui_in   ({1'b0, ui_in_low}),
        .uo_out  (uo_out),
        .uio_in  (uio_in),
        .uio_out (uio_out),
        .uio_oe  (uio_oe),
        .ena     (ena),
        .clk     (clk),
        .rst_n   (rst_n)
    );
endmodule
