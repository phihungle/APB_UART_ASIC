// D6.01: Independent interrupt generation for rx_done_ie and err_ie sources
task automatic t_d6_01();
  frame_cfg_t c = mk_cfg(8, 0, 1, 1); // 8E1
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s, r;
  set_watchdog(20_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I115200);

  //  1. Nguồn rx_done_ie (IER[1])
  wr(ADDR_IER, IER_RX_DONE);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 khi rx_done=0 và chỉ bật rx_done_ie");

  utx.send(8'h21, c, b, 1'b0, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D6.01 rx_done_ie", s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.01: irq = 1 khi rx_done=1 và rx_done_ie=1");
  cov.sample_irq(2);

  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h21, "D6.01 RXDATA (rx_done_ie)");
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 sau khi đọc RXDATA");

  //  2. Nguồn err_ie (IER[2]) kiểm độc lập từng cờ lỗi
  wr(ADDR_IER, IER_ERR);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 khi chỉ bật err_ie và chưa có lỗi");

  // 2a. Khung sạch -> rx_done=1 nhưng không lỗi -> irq phải bằng 0
  utx.send(8'h32, c, b, 1'b0, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D6.01 err_ie khung sạch", s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: khung sạch không được bật irq khi chỉ có err_ie=1");
  rd(ADDR_RXDATA, r);

  // 2b. Chỉ parity_err = 1 -> irq = 1
  utx.send(8'h43, c, b, 1'b1, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D6.01 err_ie parity_err", s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.01: irq = 1 do parity_err với err_ie=1");
  cov.sample_irq(3);
  rd(ADDR_RXDATA, r);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 sau đọc RXDATA (xoá parity_err)");

  // 2c. Chỉ frame_err = 1 -> irq = 1
  utx.send(8'h54, c, b, 1'b0, 1'b1, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D6.01 err_ie frame_err", s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.01: irq = 1 do frame_err với err_ie=1");
  rd(ADDR_RXDATA, r);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 sau đọc RXDATA (xoá frame_err)");

  // 2d. Chỉ overrun = 1 (2 khung sạch liên tiếp) -> khung 1 irq = 0, khung 2 irq = 1
  utx.send(8'h65, c, b, 1'b0, 1'b0, 1'b0, 0.5);
  wait_rx_done(15.0 * b, "D6.01 overrun khung 1", s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 sau khung 1 sạch");

  utx.send(8'h76, c, b, 1'b0, 1'b0, 1'b0, 1.5);
  rd_stat(s);
  check(s[ST_OVERRUN] === 1'b1 && s[ST_PARITY_ERR] === 1'b0 && s[ST_FRAME_ERR] === 1'b0,
        $sformatf("D6.01: cần chỉ overrun=1 (STAT=0x%02h)", s[7:0]));
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D6.01: irq = 1 do overrun với err_ie=1");
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h65, "D6.01: RXDATA giữ 0x65");
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "D6.01: irq = 0 sau đọc RXDATA (xoá overrun)");
endtask
