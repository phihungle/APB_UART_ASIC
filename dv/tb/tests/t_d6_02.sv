// D6.02: Concurrent interrupt sources (IER = 3'b111) and dynamic IER masking
task automatic t_d6_02();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I9600]);
  real fr = frame_ns(c, b);
  logic [31:0] s, r;
  rx_frame_t f;
  bit ok;
  set_watchdog(25_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I9600);
  utx.send(8'hAA, c, b, 1'b0, 1'b0, 1'b0, 1.0);
  wait_rx_done(2.0 * fr, "D6.02 RX đầu", s);

  // Bật cả 3 nguồn ngắt: tx_done=1 và rx_done=1 -> irq=1
  wr(ADDR_IER, 32'h7);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.02: irq=1 khi IER=7, tx_done=1, rx_done=1");

  // Đọc RXDATA xoá rx_done -> irq vẫn = 1 vì tx_done=1 & tx_done_ie=1
  rd(ADDR_RXDATA, r);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.02: irq vẫn = 1 nhờ tx_done_ie sau khi đọc RXDATA");

  // Kích phát TX -> tx_done=0, rx_done=0, không lỗi -> irq phải về 0
  tx_char(8'h55);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.02: irq = 0 khi cả tx_done=0 và rx_done=0");

  // Đợi TX xong -> tx_done=1 -> irq lên lại 1
  wait_tx_done(3.0 * fr, "D6.02 TX");
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.02: irq = 1 khi TX hoàn tất");
  get_frame(2.0 * fr, "D6.02 TX", ok, f);
  if (ok) check_frame(f, 8'h55, c, b, "D6.02 TX");

  // Đổi động mặt nạ IER: tắt tx_done_ie (chỉ giữ rx_done_ie | err_ie) -> irq = 0
  wr(ADDR_IER, IER_RX_DONE | IER_ERR);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.02: irq = 0 sau khi tắt tx_done_ie");

  // Tắt sạch IER = 0
  wr(ADDR_IER, 32'h0);
  repeat (3) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.02: irq = 0 khi IER = 0");
endtask
