// D4.05: Single and combined parity_err/frame_err flags and non-destructive STAT reads
task automatic t_d4_05();
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  frame_cfg_t c_5e1 = mk_cfg(5, 0, 1, 1);
  frame_cfg_t c_6o2 = mk_cfg(6, 1, 1, 0);
  frame_cfg_t c_7e2 = mk_cfg(7, 1, 1, 1);
  frame_cfg_t c_8o2 = mk_cfg(8, 1, 1, 0);
  logic [31:0] s1, s2, r;
  set_watchdog(20_000_000.0);
  tb_start();

  // 1. Parity sai trên 5E1, 6O2, 7E2 (kiểm che bit cao + cả chẵn/lẻ)
  uart_setup(c_5e1, BAUD_I115200);
  rx_and_check(8'h1D, c_5e1, b, "D4.05 5E1 sai parity", 1'b1, 1'b0, 1'b0);
  rx_and_check(8'h12, c_5e1, b, "D4.05 5E1 đúng parity");

  uart_setup(c_6o2, BAUD_I115200);
  rx_and_check(8'h2B, c_6o2, b, "D4.05 6O2 sai parity", 1'b1, 1'b0, 1'b0);
  rx_and_check(8'h34, c_6o2, b, "D4.05 6O2 stop1=0 stop2=1", 1'b0, 1'b1, 1'b0);
  rx_and_check(8'h19, c_6o2, b, "D4.05 6O2 stop1=1 stop2=0", 1'b0, 1'b0, 1'b1);
  rx_and_check(8'h25, c_6o2, b, "D4.05 6O2 cả 2 stop=0",     1'b0, 1'b1, 1'b1);

  // 2. Lỗi kép đồng thời: sai cả parity lẫn stop bit trên 7E2 và 8O2
  uart_setup(c_7e2, BAUD_I115200);
  rx_and_check(8'h5B, c_7e2, b, "D4.05 7E2 lỗi kép parity+stop2", 1'b1, 1'b0, 1'b1);
  rx_and_check(8'h4A, c_7e2, b, "D4.05 7E2 lỗi kép parity+stop1", 1'b1, 1'b1, 1'b0);

  // 3. Đọc STAT nhiều lần không được xoá cờ lỗi, và stop=0 không gây overrun giả
  uart_setup(c_8o2, BAUD_I115200);
  utx.send(8'h9C, c_8o2, b, 1'b1, 1'b0, 1'b1, 2.0); // sai parity + sai stop2, nghỉ 2 bit
  wait_rx_done(15.0 * b, "D4.05 8O2 lỗi kép", s1);
  rd_stat(s2);
  check(s1[ST_RX_DONE] === 1'b1 && s1[ST_PARITY_ERR] === 1'b1 && s1[ST_FRAME_ERR] === 1'b1 && s1[ST_OVERRUN] === 1'b0,
        $sformatf("D4.05: lần đọc STAT 1 sai cờ (0x%02h)", s1[7:0]));
  check_eq(s2, s1, "D4.05: đọc STAT lần 2 không được làm thay đổi bất kỳ cờ nào");

  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h9C, "D4.05: RXDATA vẫn nhận đủ 0x9C khi lỗi kép");
  rd_stat(s1);
  check(s1[ST_RX_DONE] === 1'b0 && s1[ST_PARITY_ERR] === 1'b0 && s1[ST_FRAME_ERR] === 1'b0 && s1[ST_OVERRUN] === 1'b0,
        $sformatf("D4.05: đọc RXDATA phải xoá sạch cờ (STAT=0x%02h)", s1[7:0]));
endtask
