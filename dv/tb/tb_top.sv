// Top-level testbench connecting apb_uart (25 MHz pclk), interfaces, and SVA checker
`timescale 1ns/1ps
`default_nettype none
module tb_top;

  logic pclk = 1'b0;
  always #(tb_pkg::T_PCLK_NS / 2.0) pclk = ~pclk;

  apb_if  apb  (.pclk(pclk));
  uart_if uart ();

  apb_uart dut (
    .pclk    (pclk),
    .presetn (apb.presetn),
    .psel    (apb.psel),
    .penable (apb.penable),
    .pwrite  (apb.pwrite),
    .paddr   (apb.paddr),
    .pstrb   (apb.pstrb),
    .pwdata  (apb.pwdata),
    .pready  (apb.pready),
    .pslverr (apb.pslverr),
    .prdata  (apb.prdata),
    .rx      (uart.rx),
    .cts_n   (uart.cts_n),
    .tx      (uart.tx),
    .rts_n   (uart.rts_n),
    .irq     (uart.irq)
  );

  tb_checker chk (
    .pclk    (pclk),
    .presetn (apb.presetn),
    .psel    (apb.psel),
    .penable (apb.penable),
    .pwrite  (apb.pwrite),
    .paddr   (apb.paddr),
    .pstrb   (apb.pstrb),
    .pwdata  (apb.pwdata),
    .pready  (apb.pready),
    .pslverr (apb.pslverr),
    .prdata  (apb.prdata),
    .tx      (uart.tx),
    .rts_n   (uart.rts_n),
    .irq     (uart.irq)
  );

  initial tests_pkg::run(apb, uart);

endmodule
`default_nettype wire
