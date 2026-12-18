// D5.02: Exhaustive truth-table check for rts_n = rx_dis | rx_done
task automatic t_d5_02();
  frame_cfg_t c_en  = mk_cfg(8, 0, 0, 0, 1'b0, 1'b0);
  frame_cfg_t c_dis = mk_cfg(8, 0, 0, 0, 1'b0, 1'b1);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s, r;
  set_watchdog(5_000_000.0);
  tb_start();

  // (00) rx_dis=0, rx_done=0 -> rts_n=0
  uart_setup(c_en, BAUD_I115200);
  rd_stat(s);
  #1;
  check(vuart.rts_n === 1'b0, "D5.02 (00): rts_n = 0 khi rx_dis=0, rx_done=0");

  // (01) Nhận 1 khung -> rx_done=1, rx_dis=0 -> rts_n=1
  utx.send(8'h42, c_en, b, 1'b0, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D5.02 RX", s);
  #1;
  check(vuart.rts_n === 1'b1, "D5.02 (01): rts_n = 1 khi rx_done=1");

  // (11) Bật rx_dis=1 trong khi rx_done=1 (rx_busy=0 nên ghi CFG hợp lệ) -> rts_n=1
  wr(ADDR_CFG, cfg_word(c_dis));
  rd_stat(s);
  check(s[ST_RX_DIS] === 1'b1 && s[ST_RX_DONE] === 1'b1, "D5.02 (11): STAT có cả rx_dis=1 và rx_done=1");
  #1;
  check(vuart.rts_n === 1'b1, "D5.02 (11): rts_n = 1 khi rx_dis=1 và rx_done=1");

  // (10) Đọc RXDATA xoá rx_done nhưng rx_dis vẫn = 1 -> rts_n phải giữ 1
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h42, "D5.02: RXDATA = 0x42");
  rd_stat(s);
  check(s[ST_RX_DIS] === 1'b1 && s[ST_RX_DONE] === 1'b0, "D5.02 (10): rx_done đã xoá, rx_dis còn 1");
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.rts_n === 1'b1, "D5.02 (10): rts_n vẫn phải = 1 khi rx_dis=1 dù rx_done=0");

  // (00) Hạ rx_dis=0 -> rts_n về 0
  wr(ADDR_CFG, cfg_word(c_en));
  rd_stat(s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.rts_n === 1'b0, "D5.02 (00): rts_n = 0 sau khi hạ rx_dis=0");
endtask
