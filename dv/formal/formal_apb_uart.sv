// Formal property verification harness for apb_uart (SymbiYosys BMC + k-induction)
`default_nettype none

module formal_apb_uart (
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

    wire [2:0]  w_tx_state;
    wire [2:0]  w_rx_state;
    wire [2:0]  w_tx_last_idx;
    wire [2:0]  w_rx_last_bit;
    wire [7:0]  w_txdata_reg;
    wire [7:0]  w_rxdata_reg;
    wire [6:0]  w_cfg_reg;
    wire [15:0] w_baud_reg;
    wire [2:0]  w_ier_reg;
    wire        w_rx_done_reg;
    wire        w_overrun_reg;
    wire        w_start_tx;
    wire        w_soft_rst;
    wire        w_rx_valid;
    wire [7:0]  w_rx_data;
    wire        w_tick;
    wire [11:0] w_baud_cnt;
    wire [3:0]  w_baud_acc;
    wire        w_baud_en;

    apb_uart u_dut (
        .pclk                       (pclk),
        .presetn                    (presetn),
        .psel                       (psel),
        .penable                    (penable),
        .pwrite                     (pwrite),
        .paddr                      (paddr),
        .pstrb                      (pstrb),
        .pwdata                     (pwdata),
        .pready                     (pready),
        .pslverr                    (pslverr),
        .prdata                     (prdata),
        .rx                         (rx),
        .cts_n                      (cts_n),
        .tx                         (tx),
        .rts_n                      (rts_n),
        .irq                        (irq),
        .\u_uart_tx.state           (w_tx_state),
        .\u_uart_rx.state           (w_rx_state),
        .\u_uart_tx.last_idx        (w_tx_last_idx),
        .\u_uart_rx.last_bit        (w_rx_last_bit),
        .\u_apb_regs.txdata_reg     (w_txdata_reg),
        .\u_apb_regs.rxdata_reg     (w_rxdata_reg),
        .\u_apb_regs.cfg_reg        (w_cfg_reg),
        .\u_apb_regs.baud_reg       (w_baud_reg),
        .\u_apb_regs.ier_reg        (w_ier_reg),
        .\u_apb_regs.rx_done_reg    (w_rx_done_reg),
        .\u_apb_regs.overrun_reg    (w_overrun_reg),
        .start_tx                   (w_start_tx),
        .soft_rst                   (w_soft_rst),
        .rx_valid                   (w_rx_valid),
        .rx_data                    (w_rx_data),
        .tick                       (w_tick),
        .\u_baud_gen.cnt            (w_baud_cnt),
        .\u_baud_gen.acc            (w_baud_acc),
        .baud_en                    (w_baud_en)
    );

    reg f_past_valid = 1'b0;
    always @(posedge pclk) begin
        f_past_valid <= 1'b1;
    end

    // Khởi tạo trạng thái gốc t = 0 ở mức reset tích cực thấp (!presetn);
    // từ t >= 1 trở đi, mọi đầu vào (kể cả presetn) hoàn toàn tự do không ràng buộc
    always @(*) begin
        if (!f_past_valid) begin
            assume (!presetn);
        end
    end
    // Group A: Unreachable FSM state proofs
    always @(*) begin
        if (f_past_valid) begin
            FPV_DEAD_TX_STATE:     assert (w_tx_state <= 3'd5);
            FPV_DEAD_RX_STATE:     assert (w_rx_state <= 3'd4);
            FPV_BOUND_TX_LAST_IDX: assert (w_tx_last_idx >= 3'd4);
            FPV_BOUND_RX_LAST_BIT: assert (w_rx_last_bit >= 3'd4);
        end
    end
    // Group B: APB4 protocol and E1..E5 error invariants
    always @(*) begin
        FPV_APB_ZERO_WAIT: assert (pready == 1'b1);

        if (f_past_valid) begin
            FPV_E5_BAUD_NONZERO: assert (w_baud_reg[11:0] != 12'd0);

            if (w_cfg_reg[6] || w_rx_done_reg) begin
                FPV_RTS_DEASSERT_WHEN_FULL_OR_DIS: assert (rts_n == 1'b1);
            end

            if (presetn && psel && penable && pslverr) begin
                FPV_ERR_BLOCKS_CMDS: assert (!w_start_tx && !w_soft_rst);
            end
        end
    end

    always @(posedge pclk) begin
        if (f_past_valid && presetn && $past(presetn)) begin
            if ($past(psel && penable && pwrite && pslverr)) begin
                FPV_ERR_PRESERVES_TXDATA: assert (w_txdata_reg == $past(w_txdata_reg));
                FPV_ERR_PRESERVES_CFG:    assert (w_cfg_reg    == $past(w_cfg_reg));
                FPV_ERR_PRESERVES_BAUD:   assert (w_baud_reg   == $past(w_baud_reg));
                FPV_ERR_PRESERVES_IER:    assert (w_ier_reg    == $past(w_ier_reg));
            end

            if ($past(psel && penable && pwrite && (paddr == 12'h00C) && pstrb[1] && pwdata[8])) begin
                FPV_SOFTRST_NO_PSLVERR: assert (!$past(pslverr));
                FPV_SOFTRST_RESETS_ALL: assert (
                    (w_cfg_reg     == 7'd0) &&
                    (w_baud_reg    == 16'h900D) &&
                    (w_ier_reg     == 3'd0) &&
                    (w_rx_done_reg == 1'b0) &&
                    (w_tx_state    == 3'd0) &&
                    (w_rx_state    == 3'd0) &&
                    (tx            == 1'b1) &&
                    (irq           == 1'b0)
                );
            end

            if (!$past(w_soft_rst) &&
                $past(psel && penable && !pwrite && (paddr == 12'h004)) &&
                $past(w_rx_valid)) begin
                FPV_SIMUL_RD_RX_CAPTURES:   assert (w_rx_done_reg == 1'b1);
                FPV_SIMUL_RD_RX_DATA_EXACT: assert (w_rxdata_reg  == $past(w_rx_data));
                FPV_SIMUL_RD_RX_NO_OVERRUN: assert (w_overrun_reg == 1'b0);
            end

            if (!$past(w_soft_rst) &&
                !$past(psel && penable && !pwrite && (paddr == 12'h004)) &&
                $past(w_rx_done_reg) &&
                $past(w_rx_valid)) begin
                FPV_OVERRUN_SETS_FLAG:      assert (w_overrun_reg == 1'b1);
                FPV_OVERRUN_KEEPS_OLD_BYTE: assert (w_rxdata_reg  == $past(w_rxdata_reg));
            end
            if (!$past(w_soft_rst) && !$past(w_baud_en)) begin
                FPV_BAUD_SLEEP_PARKS_SIX:   assert (w_baud_cnt == 12'd6);
                FPV_BAUD_SLEEP_CLEARS_TICK: assert (w_tick == 1'b0);
            end
        end
    end
    // Group C: Witness cover points
    always @(posedge pclk) begin
        if (f_past_valid && presetn) begin
            COV_TX_ACTIVE_DATA:  cover ((w_tx_state == 3'd3) && (tx == 1'b0));
            COV_E5_REJECTED:     cover (psel && penable && pwrite && (paddr == 12'h014) && pslverr);
            COV_IRQ_ASSERTED:    cover (irq == 1'b1);
            COV_BAUD_TICK_PULSE: cover (w_tick == 1'b1);
        end
    end

endmodule
`default_nettype wire
