// D4.04: Start-bit glitch filtering (< 0.4 bit), transition region recovery, and CFG.rx_dis
task automatic t_d4_04();
  frame_cfg_t c_en  = mk_cfg(8, 0, 0, 0, 1'b0, 1'b0);
  frame_cfg_t c_dis = mk_cfg(8, 0, 0, 0, 1'b0, 1'b1);
  real widths [5]   = '{0.10, 0.25, 0.30, 0.35, 0.39};
  int  bauds  [2]   = '{BAUD_I115200, BAUD_I9600};
  logic [31:0] s;
  set_watchdog(50_000_000.0);
  tb_start();

  // 1. Lọc nhiễu < 0.4 bit ở cả 115200 và 9600 baud
  foreach (bauds[bi]) begin
    real b = bit_ns(BAUD_RATE[bauds[bi]]);
    uart_setup(c_en, bauds[bi]);
    foreach (widths[w]) begin
      utx.glitch(widths[w] * b);
      #(2.0 * b);
      rd_chk(ADDR_STAT, STAT_RESET, $sformatf("D4.04 %0d STAT 2 bit sau nhiễu %.2f bit", BAUD_RATE[bauds[bi]], widths[w]));
      #(10.0 * b);
      rd_chk(ADDR_STAT, STAT_RESET, $sformatf("D4.04 %0d STAT 12 bit sau nhiễu %.2f bit", BAUD_RATE[bauds[bi]], widths[w]));
    end
    // Thăm dò vùng quá độ giữa bit Start (0,45 bit): đặc tả cho phép từ chối hoặc nhận tuỳ pha bộ chia,
    // nhưng sau 12 bit bắt buộc FSM phải về rỗi (rx_busy = 0) và xả sạch nếu có rx_done trước khi thu khung thật.
    begin
      logic [31:0] rtmp;
      utx.glitch(0.45 * b);
      #(12.0 * b);
      rd_stat(s);
      if (s[ST_RX_DONE] === 1'b1) rd(ADDR_RXDATA, rtmp);
    end
    rx_and_check(8'h6C, c_en, b, $sformatf("D4.04 %0d khung thật sau nhiễu", BAUD_RATE[bauds[bi]]));
  end

  // 2. Kiểm tra vô hiệu bộ thu CFG.rx_dis = 1
  begin
    real b = bit_ns(BAUD_RATE[BAUD_I115200]);
    uart_setup(c_dis, BAUD_I115200);
    rd_stat(s);
    check(s[ST_RX_DIS] === 1'b1 && s[ST_RX_DONE] === 1'b0, "D4.04: STAT.rx_dis=1, rx_done=0");
    #1;
    check(vuart.rts_n === 1'b1, "D4.04: rts_n = 1 khi rx_dis = 1");

    // Gửi 2 khung trong lúc rx_dis = 1 -> bị bỏ qua hoàn toàn
    utx.send(8'h11, c_en, b, 1'b0, 1'b0, 1'b0, 1.0);
    utx.send(8'h22, c_en, b, 1'b0, 1'b0, 1'b0, 2.0);
    rd_stat(s);
    check(s[ST_RX_DONE] === 1'b0 && s[ST_RX_BUSY] === 1'b0 && s[ST_OVERRUN] === 1'b0 &&
          s[ST_PARITY_ERR] === 1'b0 && s[ST_FRAME_ERR] === 1'b0,
          $sformatf("D4.04: khung gửi lúc rx_dis=1 phải bị bỏ qua (STAT=0x%02h)", s[7:0]));

    // Bật lại RX -> rts_n = 0 và nhận khung mới
    uart_setup(c_en, BAUD_I115200);
    repeat (2) @(vapb.cb);
    #1;
    check(vuart.rts_n === 1'b0, "D4.04: rts_n = 0 sau khi tắt rx_dis");
    rx_and_check(8'h77, c_en, b, "D4.04 khung sau khi bật lại RX");
  end
endtask
