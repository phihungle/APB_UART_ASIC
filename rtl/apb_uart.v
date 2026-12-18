// Top-level AMBA APB4 UART peripheral (16-port standard interface)
module apb_uart (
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
    output wire [31:0] prdata,
    input  wire        rx,
    input  wire        cts_n,
    output wire        tx,
    output wire        rts_n,
    output wire        irq
);
    wire rx_sync, cts_n_sync, tick, soft_rst, start_tx;
    wire [7:0]  tx_data, rx_data;
    wire [1:0]  data_bits;
    wire        stop_bits, parity_en, parity_type, tx_dis, rx_dis;
    wire [11:0] div_int;
    wire [3:0]  div_frac;
    wire        tx_done, rx_busy, rx_active, rx_valid, rx_perr, rx_ferr, rx_done, parity_err_stat;

    wire baud_en = (~tx_done) | ((~rx_dis) & (rx_active | (~rx_sync)));

    sync_2ff #(.RESET_VALUE(1'b1)) u_sync_rx (
        .pclk(pclk), .presetn(presetn), .async_in(rx), .sync_out(rx_sync)
    );
    sync_2ff #(.RESET_VALUE(1'b1)) u_sync_cts (
        .pclk(pclk), .presetn(presetn), .async_in(cts_n), .sync_out(cts_n_sync)
    );
    baud_gen u_baud_gen (
        .pclk(pclk), .presetn(presetn), .soft_rst(soft_rst), .baud_en(baud_en),
        .div_int(div_int), .div_frac(div_frac), .tick(tick)
    );
    apb_regs u_apb_regs (
        .pclk(pclk), .presetn(presetn),
        .psel(psel), .penable(penable), .pwrite(pwrite),
        .paddr(paddr), .pstrb(pstrb), .pwdata(pwdata),
        .pready(pready), .pslverr(pslverr), .prdata(prdata),
        .soft_rst(soft_rst), .start_tx(start_tx), .tx_data(tx_data),
        .data_bits(data_bits), .stop_bits(stop_bits),
        .parity_en(parity_en), .parity_type(parity_type),
        .tx_dis(tx_dis), .rx_dis(rx_dis),
        .div_int(div_int), .div_frac(div_frac),
        .tx_done(tx_done), .rx_busy(rx_busy),
        .rx_in_data(rx_data), .rx_in_valid(rx_valid),
        .rx_in_perr(rx_perr), .rx_in_ferr(rx_ferr),
        .rx_done(rx_done), .parity_err(parity_err_stat),
        .irq(irq)
    );
    uart_tx u_uart_tx (
        .pclk(pclk), .presetn(presetn), .tick(tick), .soft_rst(soft_rst),
        .start_tx(start_tx), .tx_data(tx_data), .data_bits(data_bits),
        .parity_en(parity_en), .parity_type(parity_type),
        .stop_bits(stop_bits), .tx_dis(tx_dis),
        .cts_n(cts_n_sync), .tx(tx), .tx_done(tx_done)
    );
    uart_rx u_uart_rx (
        .pclk(pclk), .presetn(presetn), .soft_rst(soft_rst),
        .rx(rx_sync), .tick(tick),
        .data_bits(data_bits), .stop_bits(stop_bits),
        .parity_en(parity_en), .parity_type(parity_type),
        .rx_dis(rx_dis), .rx_done(rx_done),
        .rx_data(rx_data), .rx_valid(rx_valid),
        .parity_err(rx_perr), .frame_err(rx_ferr),
        .rx_busy(rx_busy), .rts_n(rts_n), .rx_active(rx_active)
    );
    wire _unused_ok = &{1'b0, parity_err_stat, 1'b0};
endmodule
