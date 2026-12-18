// Formal APB4 master protocol harness for spi2apb
`default_nettype none

module formal_spi2apb (
    input  wire        pclk,
    input  wire        presetn,
    input  wire        spi_cs_n,
    input  wire        spi_sclk,
    input  wire        spi_mosi,
    output wire        spi_miso,
    output wire        psel,
    output wire        penable,
    output wire        pwrite,
    output wire [11:0] paddr,
    output wire [3:0]  pstrb,
    output wire [31:0] pwdata,
    input  wire        pslverr,
    input  wire [31:0] prdata
);

    wire pready = 1'b1;

    wire [5:0] w_bit_cnt;
    wire       w_cs_n_sync;
    wire       w_sclk_prev;
    wire       w_rw_reg;

    spi2apb u_dut (
        .pclk       (pclk),
        .presetn    (presetn),
        .spi_cs_n   (spi_cs_n),
        .spi_sclk   (spi_sclk),
        .spi_mosi   (spi_mosi),
        .spi_miso   (spi_miso),
        .psel       (psel),
        .penable    (penable),
        .pwrite     (pwrite),
        .paddr      (paddr),
        .pstrb      (pstrb),
        .pwdata     (pwdata),
        .pready     (pready),
        .pslverr    (pslverr),
        .prdata     (prdata),
        .bit_cnt    (w_bit_cnt),
        .cs_n_sync  (w_cs_n_sync),
        .sclk_prev  (w_sclk_prev),
        .rw_reg     (w_rw_reg)
    );

    reg f_past_valid = 1'b0;
    always @(posedge pclk) begin
        f_past_valid <= 1'b1;
    end

    always @(*) begin
        if (!f_past_valid) begin
            assume (!presetn);
        end
    end

    always @(*) begin
        if (f_past_valid) begin
            FPV_SPI_NO_ORPHAN_PENABLE: assert (!(penable && !psel));
            FPV_SPI_BIT_CNT_BOUNDED:   assert (w_bit_cnt <= 6'd56);

            if (w_cs_n_sync) begin
                FPV_SPI_MISO_IDLE_LOW: assert (spi_miso == 1'b0);
            end

            FPV_SPI_PADDR_ALIGNED: assert ((paddr[1:0] == 2'b00) && (paddr[11:6] == 6'd0));

            if (psel && !penable) begin
                FPV_SPI_SETUP_LEMMA_SCLK: assert (w_sclk_prev == 1'b1);
                if (pwrite) begin
                    FPV_SPI_SETUP_LEMMA_WR: assert (w_rw_reg || w_cs_n_sync);
                end
            end
        end
    end

    always @(posedge pclk) begin
        if (f_past_valid && presetn && $past(presetn)) begin
            if ($past(psel && !penable)) begin
                FPV_APB_SETUP_TO_ACCESS: assert (psel && penable);
                FPV_APB_PADDR_STABLE:    assert (paddr  == $past(paddr));
                FPV_APB_PWRITE_STABLE:   assert (pwrite == $past(pwrite));
                FPV_APB_PSTRB_STABLE:    assert (pstrb  == $past(pstrb));
                if ($past(pwrite)) begin
                    FPV_APB_PWDATA_STABLE: assert (pwdata == $past(pwdata));
                end
            end

            if ($past(psel && penable)) begin
                FPV_APB_ACCESS_TO_IDLE: assert (!psel && !penable);
            end
        end
    end

    always @(posedge pclk) begin
        if (f_past_valid && presetn) begin
            COV_SPI_APB_READ_ACCESS:  cover (psel && penable && !pwrite);
            COV_SPI_APB_WRITE_ACCESS: cover (psel && penable && pwrite);
            COV_SPI_MISO_DATA_ONE:    cover (!w_cs_n_sync && (spi_miso == 1'b1));
        end
    end

endmodule
`default_nettype wire
