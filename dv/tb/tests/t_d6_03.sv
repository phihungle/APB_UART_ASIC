// D6.03: CTRL.soft_rst during active RX/TX phases and latched error/IRQ states
task automatic t_d6_03();
  frame_cfg_t c8n1 = mk_cfg(8);
  frame_cfg_t c8e2 = mk_cfg(8, 1, 1, 1);
  real b9600   = bit_ns(BAUD_RATE[BAUD_I9600]);
  real b115200 = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s;
  set_watchdog(50_000_000.0);
  tb_start();

  //  (1) soft_rst giữa khung RX (gửi 0xFF để sau start bit đường rx giữ 1, không tạo start giả sau reset)
  uart_setup(c8n1, BAUD_I9600);
  fork
    utx.send(8'hFF, c8n1, b9600, 1'b0, 1'b0, 1'b0, 2.0);
    begin
      bit ok_busy;
      logic [31:0] st;
      wait_stat(ST_RX_BUSY, 1'b1, 3.0 * b9600, ok_busy, st);
      check(ok_busy, "D6.03 (1): quan sát được rx_busy=1 giữa khung RX");
      #(1.0 * b9600); // chắc chắn đã qua start bit (rx đang = 1)
      soft_reset();
    end
  join
  rd_chk(ADDR_STAT,   STAT_RESET, "D6.03 (1): STAT=0x01 (rx_busy=0, rx_done=0) sau soft_rst giữa khung RX");
  rd_chk(ADDR_RXDATA, 32'h0,      "D6.03 (1): RXDATA=0 sau soft_rst giữa khung RX");

  //  (1b) soft_rst đúng pha S_PARITY (9.0 bit) của khung RX 8E2
  uart_setup(c8e2, BAUD_I9600);
  fork
    utx.send(8'hFE, c8e2, b9600, 1'b0, 1'b0, 1'b0, 2.0); // 0xFE (7 bit 1) -> parity chẵn = 1 (rx giữ 1 ở pha PARITY)
    begin
      #(9.0 * b9600); // chính giữa bit PARITY (8.5 .. 9.5 bit) của khung RX
      soft_reset();
    end
  join
  rd_chk(ADDR_STAT,   STAT_RESET, "D6.03 (1b): STAT=0x01 sau soft_rst tại S_PARITY của RX");
  rd_chk(ADDR_RXDATA, 32'h0,      "D6.03 (1b): RXDATA=0 sau soft_rst tại S_PARITY của RX");

  //  (2) soft_rst xoá sạch RXDATA, parity_err, frame_err, overrun và irq=1
  uart_setup(c8e2, BAUD_I115200);
  wr(ADDR_IER, 32'h7);
  utx.send(8'h5A, c8e2, b115200, 1'b1, 1'b1, 1'b0, 0.5);
  utx.send(8'hA5, c8e2, b115200, 1'b0, 1'b0, 1'b0, 1.5);
  rd_stat(s);
  check(s[ST_RX_DONE] && s[ST_PARITY_ERR] && s[ST_FRAME_ERR] && s[ST_OVERRUN],
        $sformatf("D6.03 (2): trước soft_rst cần đủ 4 cờ RX (STAT=0x%02h)", s[7:0]));
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.03 (2): irq=1 trước soft_rst");

  soft_reset();
  rd_chk(ADDR_STAT,   STAT_RESET, "D6.03 (2): STAT xoá sạch về 0x01");
  rd_chk(ADDR_RXDATA, 32'h0,      "D6.03 (2): RXDATA xoá về 0");
  rd_chk(ADDR_BAUD,   BAUD_RESET, "D6.03 (2): BAUD về 0x900D");
  rd_chk(ADDR_IER,    32'h0,      "D6.03 (2): IER về 0");
  #1;
  check(vuart.irq === 1'b0 && vuart.rts_n === 1'b0 && vuart.tx === 1'b1, "D6.03 (2): irq=0, rts_n=0, tx=1 sau soft_rst");

  //  (3) soft_rst đúng pha START (0.5 bit), PARITY (9.5 bit) và STOP (10.5 bit) của khung TX 8E2
  uart_setup(c8e2, BAUD_I9600);
  fork
    tx_char(8'h55);
    begin @(negedge vuart.tx); #(0.5 * b9600); end
  join
  soft_reset_settle(14.0 * b9600);
  rd_chk(ADDR_STAT, STAT_RESET, "D6.03 (3-start): STAT=0x01 sau soft_rst tại START");

  uart_setup(c8e2, BAUD_I9600);
  fork
    tx_char(8'h55); // 8E2: 0(start) + 8 data + 1 parity(bit 9) + 2 stop(bit 10..11)
    begin @(negedge vuart.tx); #(9.5 * b9600); end
  join
  soft_reset_settle(14.0 * b9600);
  rd_chk(ADDR_STAT, STAT_RESET, "D6.03 (3a): STAT=0x01 sau soft_rst tại PARITY");

  uart_setup(c8e2, BAUD_I9600);
  fork
    tx_char(8'h55);
    begin @(negedge vuart.tx); #(10.5 * b9600); end
  join
  soft_reset_settle(14.0 * b9600);
  rd_chk(ADDR_STAT, STAT_RESET, "D6.03 (3b): STAT=0x01 sau soft_rst tại STOP");

  // Phục hồi truyền nhận chuẩn
  uart_setup(c8n1, BAUD_I115200);
  tx_and_check(8'h69, c8n1, b115200, "D6.03 TX phục hồi");
  rx_and_check(8'h96, c8n1, b115200, "D6.03 RX phục hồi");
endtask
