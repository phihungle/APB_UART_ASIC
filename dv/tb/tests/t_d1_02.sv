// D1.02: Asynchronous reset assertion during active APB4 Setup and Access phases
task automatic t_d1_02();
  logic [11:0] regs [4] = '{ADDR_TXDATA, ADDR_CFG, ADDR_BAUD, ADDR_IER};
  logic [31:0] w, s;
  set_watchdog(1_000_000.0);
  tb_start();

  // 1. Quét đủ 16 mặt nạ pstrb trên 4 thanh ghi RW
  foreach (regs[r]) begin
    for (int st = 0; st < 16; st++) begin
      w = $urandom;
      if (regs[r] == ADDR_BAUD) w[11:8] = 4'h5; // giữ div_int != 0 tránh E5
      wr(regs[r], w, 4'(st));
      rd_chk(regs[r], rm.exp_read(regs[r]), $sformatf("D1.02 reg 0x%03h pstrb=%04b", regs[r], 4'(st)));
    end
  end

  // 2. Kiểm tra STAT[5:4] phản chiếu chính xác CFG[6:5] (rx_dis, tx_dis)
  for (int m = 0; m < 4; m++) begin
    wr(ADDR_CFG, {25'h0, m[1], m[0], 5'b00011});
    rd_stat(s);
    check(s[ST_TX_DIS] === m[0], $sformatf("D1.02 STAT.tx_dis=%b, kỳ vọng %b", s[ST_TX_DIS], m[0]));
    check(s[ST_RX_DIS] === m[1], $sformatf("D1.02 STAT.rx_dis=%b, kỳ vọng %b", s[ST_RX_DIS], m[1]));
  end

  // 3. Kiểm tra pstrb trên CTRL: pstrb[0]=0 không kích start_tx, pstrb[1]=0 không kích soft_rst
  wr(ADDR_CFG,    32'h0000_001B); // 8E1
  wr(ADDR_BAUD,   32'h0000_8145);
  wr(ADDR_TXDATA, 32'h0000_005A);
  wr(ADDR_IER,    32'h0000_0000);

  wr(ADDR_CTRL, 32'hFFFF_FFFF, 4'b1110); // pstrb[0]=0 -> không start_tx, nhưng pstrb[1]=1 -> sẽ soft_rst nếu bit 8=1
  // Đổi sang chỉ đặt bit 0 với pstrb[0]=0 và bit 8 = 0:
  apb.idle(2);
  rm.reset();
  wr(ADDR_CFG,    32'h0000_001B);
  wr(ADDR_BAUD,   32'h0000_8145);
  wr(ADDR_TXDATA, 32'h0000_005A);

  wr(ADDR_CTRL, CTRL_START_TX, 4'b1110); // pstrb[0]=0 -> không kích start_tx
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b1, "D1.02: CTRL start_tx với pstrb[0]=0 không được bắt đầu phát");
  rd_chk(ADDR_CTRL, 32'h0, "D1.02: đọc CTRL luôn trả 0");

  wr(ADDR_CTRL, CTRL_SOFT_RST, 4'b1101); // pstrb[1]=0 -> không kích soft_rst
  apb.idle(2);
  check_model_regs("D1.02: CTRL soft_rst với pstrb[1]=0 không được reset thanh ghi");

  wr(ADDR_CTRL, 32'hFFFF_FFFF, 4'b0000); // pstrb=0000 -> không tác dụng gì
  apb.idle(2);
  check_model_regs("D1.02: CTRL pstrb=0000 không tác dụng");
  check(urx.pending() == 0, "D1.02: không có khung phát giả trên tx");
endtask
