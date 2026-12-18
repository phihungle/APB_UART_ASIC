// End-to-end formal harness connecting spi2apb and apb_uart
`default_nettype none

module formal_e2e_uart_spi (
    input  wire pclk,
    input  wire presetn,
    input  wire spi_cs_n,
    input  wire spi_sclk,
    input  wire spi_mosi,
    input  wire rx,
    input  wire cts_n,
    output wire spi_miso,
    output wire tx,
    output wire rts_n,
    output wire irq
);
    wire        psel, penable, pwrite, pready, pslverr;
    wire [11:0] paddr;
    wire [3:0]  pstrb;
    wire [31:0] pwdata, prdata;

    wire [5:0]  w_spi_bit_cnt;
    wire [3:0]  w_spi_addr_idx;
    wire        w_spi_rw;
    wire        w_spi_cmd_err;
    wire [31:0] w_spi_data_sr;
    wire        w_spi_pslverr_lat;
    wire        w_spi_cs_n_sync;
    wire        w_spi_sclk_prev;

    spi2apb u_spi (
        .pclk        (pclk),
        .presetn     (presetn),
        .spi_cs_n    (spi_cs_n),
        .spi_sclk    (spi_sclk),
        .spi_mosi    (spi_mosi),
        .spi_miso    (spi_miso),
        .psel        (psel),
        .penable     (penable),
        .pwrite      (pwrite),
        .paddr       (paddr),
        .pstrb       (pstrb),
        .pwdata      (pwdata),
        .pready      (pready),
        .pslverr     (pslverr),
        .prdata      (prdata),
        .bit_cnt     (w_spi_bit_cnt),
        .addr_idx_reg(w_spi_addr_idx),
        .rw_reg      (w_spi_rw),
        .cmd_err_reg (w_spi_cmd_err),
        .data_sr     (w_spi_data_sr),
        .pslverr_lat (w_spi_pslverr_lat),
        .cs_n_sync   (w_spi_cs_n_sync),
        .sclk_prev   (w_spi_sclk_prev)
    );

    wire [2:0] w_tx_state;
    wire [7:0] w_tx_shreg;
    wire [2:0] w_tx_bit_idx;
    wire [2:0] w_tx_last_idx;
    wire       w_tx_par_en;
    wire       w_tx_par_bit;
    wire [3:0] w_tx_tick_cnt;
    wire [2:0] w_rx_state;
    wire [3:0] w_rx_tick_cnt;
    wire       w_rx_d2;
    wire       w_rx_d1;
    wire       w_rx_prev;
    wire [2:0] w_rx_bit_idx;
    wire [7:0] w_rx_data_work;
    wire       w_rx_par_acc;
    wire       w_rx_dis;
    wire       w_rx_sync;
    wire       w_tick;
    wire       w_soft_rst;

    apb_uart u_core (
        .pclk                    (pclk),
        .presetn                 (presetn),
        .psel                    (psel),
        .penable                 (penable),
        .pwrite                  (pwrite),
        .paddr                   (paddr),
        .pstrb                   (pstrb),
        .pwdata                  (pwdata),
        .pready                  (pready),
        .pslverr                 (pslverr),
        .prdata                  (prdata),
        .rx                      (rx),
        .cts_n                   (cts_n),
        .tx                      (tx),
        .rts_n                   (rts_n),
        .irq                     (irq),
        .\u_uart_tx.state        (w_tx_state),
        .\u_uart_tx.shreg        (w_tx_shreg),
        .\u_uart_tx.bit_idx      (w_tx_bit_idx),
        .\u_uart_tx.last_idx     (w_tx_last_idx),
        .\u_uart_tx.par_en_r     (w_tx_par_en),
        .\u_uart_tx.parity_bit   (w_tx_par_bit),
        .\u_uart_tx.tick_cnt     (w_tx_tick_cnt),
        .\u_uart_rx.state        (w_rx_state),
        .\u_uart_rx.tick_count   (w_rx_tick_cnt),
        .\u_uart_rx.sample_d2    (w_rx_d2),
        .\u_uart_rx.sample_d1    (w_rx_d1),
        .\u_uart_rx.rx_prev      (w_rx_prev),
        .\u_uart_rx.bit_index    (w_rx_bit_idx),
        .\u_uart_rx.data_work    (w_rx_data_work),
        .\u_uart_rx.parity_acc   (w_rx_par_acc),
        .\u_uart_rx.rx_dis       (w_rx_dis),
        .rx_sync                 (w_rx_sync),
        .tick                    (w_tick),
        .soft_rst                (w_soft_rst)
    );

    localparam [2:0] TX_IDLE = 3'd0, TX_WAIT = 3'd1, TX_START = 3'd2, TX_DATA = 3'd3, TX_PAR = 3'd4, TX_STOP = 3'd5;
    localparam [2:0] RX_IDLE = 3'd0, RX_START = 3'd1, RX_DATA = 3'd2, RX_PAR = 3'd3, RX_STOP = 3'd4;

    reg f_past_valid = 1'b0;
    always @(posedge pclk) f_past_valid <= 1'b1;

    always @(*) begin
        if (!f_past_valid) assume (!presetn);
    end

    // Bất biến tích hợp spi2apb + apb_uart & mức đường dây TX
    always @(*) begin
        if (f_past_valid) begin
            FPV_E2E_NO_ORPHAN_ACCESS:  assert (!(penable && !psel));
            FPV_E2E_ZERO_WAIT_PREADY:  assert (pready == 1'b1);
            if (w_tx_state == TX_START) begin
                FPV_E2E_TX_START_LOW:  assert (tx == 1'b0);
            end
            if ((w_tx_state == TX_IDLE) || (w_tx_state == TX_WAIT) || (w_tx_state == TX_STOP)) begin
                FPV_E2E_TX_MARK_HIGH:  assert (tx == 1'b1);
            end
        end
    end

    wire cur_data_maj  = (w_rx_d2 & w_rx_d1)
                       | (w_rx_d2 & w_rx_sync)
                       | (w_rx_d1 & w_rx_sync);

    always @(posedge pclk) begin
        if (f_past_valid && presetn && $past(presetn)) begin
            // 1. Liên thông spi2apb -> apb_uart: chốt pslverr & không treo giao dịch
            if ($past(psel && penable && pready)) begin
                FPV_E2E_SPI_LATCH_PSLVERR: assert (w_spi_pslverr_lat == $past(pslverr));
                FPV_E2E_SPI_FINISH_ACCESS: assert (!psel && !penable);
            end

            // 2. Khi lệnh SPI lỗi (cmd_err_reg=1), không dịch/lật 32 bit data_sr trong pha dữ liệu 16..47
            if (!$past(psel && penable) && $past(w_spi_cmd_err && (w_spi_bit_cnt >= 6'd16) && (w_spi_bit_cnt <= 6'd47))) begin
                FPV_E2E_SPI_CMDERR_GATES_DATASR: assert (w_spi_data_sr == $past(w_spi_data_sr));
            end

            // 3. Toàn vẹn truyền bit nối tiếp LSB-first, Parity và Stop của uart_tx
            if (!$past(w_soft_rst) && $past(w_tick && (w_tx_tick_cnt == 4'd15))) begin
                if ($past(w_tx_state == TX_START)) begin
                    FPV_E2E_TX_BIT0_EXACT:   assert (tx == $past(w_tx_shreg[0]));
                    FPV_E2E_TX_ENTER_DATA:   assert (w_tx_state == TX_DATA);
                end
                if ($past(w_tx_state == TX_DATA) && $past(w_tx_bit_idx != w_tx_last_idx)) begin
                    FPV_E2E_TX_NEXT_BIT_LSB: assert (tx == $past(w_tx_shreg[0]));
                end
                if ($past(w_tx_state == TX_DATA) && $past(w_tx_bit_idx == w_tx_last_idx)) begin
                    if ($past(w_tx_par_en)) begin
                        FPV_E2E_TX_PARITY_EXACT: assert ((w_tx_state == TX_PAR) && (tx == $past(w_tx_par_bit)));
                    end else begin
                        FPV_E2E_TX_STOP_EXACT:   assert ((w_tx_state == TX_STOP) && (tx == 1'b1));
                    end
                end
            end

            // 4. Toàn vẹn lọc nhiễu sớm + điểm giữa Start bit & bầu chọn 3 mẫu Data bit của uart_rx
            if (!$past(w_soft_rst) && !$past(w_rx_dis)) begin
                if ($past((w_rx_state == RX_START) && (w_rx_tick_cnt < 4'd7) && w_rx_sync && w_rx_prev)) begin
                    FPV_E2E_RX_EARLY_GLITCH_REJECT: assert ((w_rx_state == RX_IDLE) && (w_rx_tick_cnt == 4'd0));
                end
                if ($past(w_tick)) begin
                    if ($past(w_rx_state == RX_START) && $past(w_rx_tick_cnt == 4'd7)) begin
                        if (!$past(w_rx_sync)) begin
                            FPV_E2E_RX_START_ACCEPT: assert (w_rx_state == RX_DATA);
                        end else begin
                            FPV_E2E_RX_START_REJECT: assert (w_rx_state == RX_IDLE);
                        end
                    end
                    if ($past(w_rx_state == RX_DATA) && $past(w_rx_tick_cnt == 4'd15)) begin
                        FPV_E2E_RX_DATA_MAJ_BIT: assert (w_rx_data_work[$past(w_rx_bit_idx)] == $past(cur_data_maj));
                        FPV_E2E_RX_PAR_ACC_XOR:  assert (w_rx_par_acc == ($past(w_rx_par_acc) ^ $past(cur_data_maj)));
                    end
                end
            end
        end
    end

    // Witness Covers (đều đạt trong <= 40 chu kỳ pclk)
    always @(posedge pclk) begin
        if (f_past_valid && presetn) begin
            COV_E2E_SPI_RD_TO_CORE:   cover (psel && penable && !pwrite && !pslverr);
            COV_E2E_SPI_E1_RD_ERR:    cover (psel && penable && !pwrite && pslverr && (w_spi_addr_idx > 4'd6));
            COV_E2E_RX_ENTER_START:   cover ((w_rx_state == RX_START) && $past(w_rx_state == RX_IDLE));
        end
    end
endmodule
`default_nettype wire
