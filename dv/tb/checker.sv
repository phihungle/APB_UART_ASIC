// Port-level SystemVerilog assertions (tb_checker) for apb_uart
`timescale 1ns/1ps
`default_nettype none
module tb_checker (
  input wire logic        pclk,
  input wire logic        presetn,
  input wire logic        psel,
  input wire logic        penable,
  input wire logic        pwrite,
  input wire logic [11:0] paddr,
  input wire logic [3:0]  pstrb,
  input wire logic [31:0] pwdata,
  input wire logic        pready,
  input wire logic        pslverr,
  input wire logic [31:0] prdata,
  input wire logic        tx,
  input wire logic        rts_n,
  input wire logic        irq
);
  import tb_pkg::*;
  // APB4 completer and master protocol assertions

  // ----- Phía completer -----
  // Spec mục 2, 5.1: pready luôn bằng 1 ở mọi chu kỳ (kể cả trong reset)
  ap_pready_const: assert property (@(posedge pclk) pready === 1'b1)
    else sva_fail("ap_pready_const");

  // Spec mục 5.2: pslverr chỉ được bật ở pha truy cập (psel && penable)
  ap_pslverr_only_access: assert property (@(posedge pclk) disable iff (!presetn) pslverr |-> (psel && penable))
    else sva_fail("ap_pslverr_only_access");

  // Spec mục 2: trong reset pslverr = 0
  ap_pslverr_zero_in_reset: assert property (@(posedge pclk) !presetn |-> !pslverr)
    else sva_fail("ap_pslverr_zero_in_reset");

  // Spec mục 5.1: prdata không chứa X/Z trong pha truy cập
  ap_prdata_known: assert property (@(posedge pclk) disable iff (!presetn) (psel && penable) |-> !$isunknown(prdata))
    else sva_fail("ap_prdata_known");

  // Spec mục 2: tại sườn lên nhả reset, tx = 1, rts_n = 1, irq = 0
  ap_reset_outputs: assert property (@(posedge pclk) $rose(presetn) |-> (tx && rts_n && !irq))
    else sva_fail("ap_reset_outputs");

  // Spec mục 6.4, 6.5: rts_n = rx_dis | rx_done ở chu kỳ truy cập đọc STAT (trừ 2 chu kỳ sau lệnh ghi soft_rst)
  logic [1:0] srst_sh;
  wire wr_soft = psel && penable && pwrite && (paddr == ADDR_CTRL) && pstrb[1] && pwdata[8];
  always @(posedge pclk or negedge presetn)
    if (!presetn) srst_sh <= 2'b00;
    else          srst_sh <= {srst_sh[0], wr_soft};

  ap_rts_eq: assert property (@(posedge pclk) disable iff (!presetn)
      (psel && penable && !pwrite && paddr == ADDR_STAT && srst_sh == 2'b00) |-> (rts_n == (prdata[ST_RX_DIS] || prdata[ST_RX_DONE])))
    else sva_fail("ap_rts_eq");

  // ----- Phía master (tự kiểm testbench) -----
  ap_penable_after_psel: assert property (@(posedge pclk) disable iff (!presetn) penable |-> (psel && $past(psel)))
    else sva_fail("ap_penable_after_psel");

  ap_stable_in_access: assert property (@(posedge pclk) disable iff (!presetn)
      (psel && !penable) |=> $stable({paddr, pwrite, pwdata, pstrb}))
    else sva_fail("ap_stable_in_access");

  ap_psel_hold: assert property (@(posedge pclk) disable iff (!presetn) (psel && !penable) |=> psel)
    else sva_fail("ap_psel_hold");
  // Additional port-level functional assertions

  // Bản sao IER quan sát qua cổng APB để kiểm ap_irq_off (Spec mục 7)
  logic [2:0] ier_q;
  always @(posedge pclk or negedge presetn) begin
    if (!presetn) begin
      ier_q <= 3'b000;
    end else if (wr_soft && !pslverr) begin
      ier_q <= 3'b000;
    end else if (psel && penable && pwrite && !pslverr && (paddr == ADDR_IER) && pstrb[0]) begin
      ier_q <= pwdata[2:0];
    end
  end

  wire addr_is_valid = (paddr == ADDR_TXDATA) || (paddr == ADDR_RXDATA) || (paddr == ADDR_CFG)  ||
                       (paddr == ADDR_CTRL)   || (paddr == ADDR_STAT)   || (paddr == ADDR_BAUD) ||
                       (paddr == ADDR_IER);

  // Spec mục 7: khi IER = 0 kéo dài đủ 2 chu kỳ phản hồi, irq phải bằng 0
  ap_irq_off: assert property (@(posedge pclk) disable iff (!presetn)
      ((ier_q == 3'b000)[*3]) |-> (irq === 1'b0))
    else sva_fail("ap_irq_off");

  // Spec mục 5.2 E1: đọc địa chỉ ngoài bảng hoặc không căn 4 byte phải báo pslverr = 1 và trả prdata = 0
  ap_e1_read_zero: assert property (@(posedge pclk) disable iff (!presetn)
      (psel && penable && !pwrite && !addr_is_valid) |-> (pslverr === 1'b1 && prdata === 32'h0))
    else sva_fail("ap_e1_read_zero");

  // Spec mục 4.4: đọc CTRL hợp lệ luôn trả 0 và không báo lỗi
  ap_ctrl_reads_zero: assert property (@(posedge pclk) disable iff (!presetn)
      (psel && penable && !pwrite && (paddr == ADDR_CTRL)) |-> (pslverr === 1'b0 && prdata === 32'h0))
    else sva_fail("ap_ctrl_reads_zero");

  // Spec mục 4.1–4.6: mọi bit dự phòng (rfu) của 7 thanh ghi khi đọc phải trả về 0
  ap_rfu_zero: assert property (@(posedge pclk) disable iff (!presetn)
      (psel && penable && !pwrite && addr_is_valid) |-> (
        ((paddr == ADDR_TXDATA || paddr == ADDR_RXDATA || paddr == ADDR_STAT) -> (prdata[31:8]  === 24'h0)) &&
        ((paddr == ADDR_CFG)                                                  -> (prdata[31:7]  === 25'h0)) &&
        ((paddr == ADDR_BAUD)                                                 -> (prdata[31:16] === 16'h0)) &&
        ((paddr == ADDR_IER)                                                  -> (prdata[31:3]  === 29'h0))
      ))
    else sva_fail("ap_rfu_zero");

  // Spec mục 2: mọi đầu ra điều khiển không được chứa X/Z trong vận hành bình thường
  ap_outputs_known: assert property (@(posedge pclk) disable iff (!presetn)
      !$isunknown({tx, rts_n, irq, pready, pslverr}))
    else sva_fail("ap_outputs_known");

  // Spec mục 4.4 / 6.5 / 7: trong vòng tối đa <= 2 chu kỳ pclk sau soft_rst hợp lệ, đường phát tx phải về 1 và irq về 0
  ap_soft_rst_outputs: assert property (@(posedge pclk) disable iff (!presetn)
      wr_soft |-> ##[1:2] (tx === 1'b1 && irq === 1'b0))
    else sva_fail("ap_soft_rst_outputs");

  // Spec mục 6.1 / 6.5: sườn xuống trên tx (ngoài cửa sổ <= 2 pclk của soft_rst) phải giữ mức 0 tối thiểu >= 2 pclk (0 xung kim 1-pclk)
  ap_tx_no_1pclk_glitch: assert property (@(posedge pclk) disable iff (!presetn)
      ($fell(tx) && !wr_soft && (srst_sh == 2'b00)) |=> (wr_soft || (srst_sh != 2'b00) || (tx === 1'b0)))
    else sva_fail("ap_tx_no_1pclk_glitch");

endmodule
`default_nettype wire
