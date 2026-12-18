// Tiny Tapeout 1x1 top-level wrapper integrating spi2apb and apb_uart (sky130A)
module tt_um_hust_apb_uart (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // Always 1 when the design is powered
    input  wire       clk,      // System clock (25 MHz -> 40 ns)
    input  wire       rst_n     // Active-low reset (presetn)
);

    wire        psel;
    wire        penable;
    wire        pwrite;
    wire [11:0] paddr;
    wire [3:0]  pstrb;
    wire [31:0] pwdata;
    wire        pready;
    wire        pslverr;
    wire [31:0] prdata;

    wire        rx_sync;
    wire        cts_n_sync;
    wire        tick;
    wire        soft_rst;
    wire        start_tx;
    wire [7:0]  tx_data;
    wire [1:0]  data_bits;
    wire        stop_bits;
    wire        parity_en;
    wire        parity_type;
    wire        tx_dis;
    wire        rx_dis;
    wire [11:0] div_int;
    wire [3:0]  div_frac;
    wire        tx_done;
    wire        rx_busy;
    wire        rx_active;
    wire [7:0]  rx_in_data;
    wire        rx_in_valid;
    wire        rx_in_perr;
    wire        rx_in_ferr;
    wire        rx_done;
    wire        parity_err;
    wire        tx;
    wire        rts_n;
    wire        irq;
    wire        spi_miso;

    wire baud_en = (~tx_done) | ((~rx_dis) & (rx_active | (~rx_sync)));

    spi2apb u_spi2apb (
        .pclk     (clk),
        .presetn  (rst_n),
        .spi_cs_n (ui_in[2]),
        .spi_sclk (ui_in[3]),
        .spi_mosi (ui_in[4]),
        .spi_miso (spi_miso),
        .psel     (psel),
        .penable  (penable),
        .pwrite   (pwrite),
        .paddr    (paddr),
        .pstrb    (pstrb),
        .pwdata   (pwdata),
        .pready   (pready),
        .pslverr  (pslverr),
        .prdata   (prdata)
    );

    sync_2ff #(.RESET_VALUE(1'b1)) u_sync_rx (
        .pclk     (clk),
        .presetn  (rst_n),
        .async_in (ui_in[0]),
        .sync_out (rx_sync)
    );

    sync_2ff #(.RESET_VALUE(1'b1)) u_sync_cts (
        .pclk     (clk),
        .presetn  (rst_n),
        .async_in (ui_in[1]),
        .sync_out (cts_n_sync)
    );

    apb_regs u_apb_regs (
        .pclk        (clk),
        .presetn     (rst_n),
        .psel        (psel),
        .penable     (penable),
        .pwrite      (pwrite),
        .paddr       (paddr),
        .pstrb       (pstrb),
        .pwdata      (pwdata),
        .pready      (pready),
        .pslverr     (pslverr),
        .prdata      (prdata),
        .soft_rst    (soft_rst),
        .start_tx    (start_tx),
        .tx_data     (tx_data),
        .data_bits   (data_bits),
        .stop_bits   (stop_bits),
        .parity_en   (parity_en),
        .parity_type (parity_type),
        .tx_dis      (tx_dis),
        .rx_dis      (rx_dis),
        .div_int     (div_int),
        .div_frac    (div_frac),
        .tx_done     (tx_done),
        .rx_busy     (rx_busy),
        .rx_in_data  (rx_in_data),
        .rx_in_valid (rx_in_valid),
        .rx_in_perr  (rx_in_perr),
        .rx_in_ferr  (rx_in_ferr),
        .rx_done     (rx_done),
        .parity_err  (parity_err),
        .irq         (irq)
    );

    baud_gen u_baud_gen (
        .pclk     (clk),
        .presetn  (rst_n),
        .soft_rst (soft_rst),
        .baud_en  (baud_en),
        .div_int  (div_int),
        .div_frac (div_frac),
        .tick     (tick)
    );

    uart_tx u_uart_tx (
        .pclk        (clk),
        .presetn     (rst_n),
        .tick        (tick),
        .soft_rst    (soft_rst),
        .start_tx    (start_tx),
        .tx_data     (tx_data),
        .data_bits   (data_bits),
        .parity_en   (parity_en),
        .parity_type (parity_type),
        .stop_bits   (stop_bits),
        .tx_dis      (tx_dis),
        .cts_n       (cts_n_sync),
        .tx          (tx),
        .tx_done     (tx_done)
    );

    uart_rx u_uart_rx (
        .pclk        (clk),
        .presetn     (rst_n),
        .soft_rst    (soft_rst),
        .rx          (rx_sync),
        .tick        (tick),
        .data_bits   (data_bits),
        .stop_bits   (stop_bits),
        .parity_en   (parity_en),
        .parity_type (parity_type),
        .rx_dis      (rx_dis),
        .rx_done     (rx_done),
        .rx_data     (rx_in_data),
        .rx_valid    (rx_in_valid),
        .parity_err  (rx_in_perr),
        .frame_err   (rx_in_ferr),
        .rx_busy     (rx_busy),
        .rts_n       (rts_n),
        .rx_active   (rx_active)
    );

    assign uo_out  = {1'b0, irq, parity_err, rx_done, tx_done, spi_miso, rts_n, tx};
    assign uio_out = 8'h00;
    assign uio_oe  = 8'h00;

    wire _unused_ok = &{1'b0, ena, ui_in[7:5], uio_in, 1'b0};

endmodule
