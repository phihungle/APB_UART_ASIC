// D1.03: Back-to-back APB4 reads/writes with varied setup cycles and bus idle modes
task automatic t_d1_03();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s, r;
  set_watchdog(5_000_000.0);
  tb_start();

  // Quét random_xfers qua 3 chế độ idle
  apb.idle_mode = 0;
  random_xfers(120, "D1.03 idle0");

  apb.idle_mode = 1;
  random_xfers(80, "D1.03 idle1");

  apb.idle_mode = 2;
  random_xfers(100, "D1.03 idle2");

  // Kiểm tra pha setup dài 2 chu kỳ (setup_cycles = 2)
  apb.idle_mode    = 0;
  apb.setup_cycles = 2;
  random_xfers(60, "D1.03 setup2");

  // Kiểm tra đọc RXDATA với setup_cycles = 2 vẫn trả đúng dữ liệu và chỉ xoá sau pha Access
  uart_setup(c, BAUD_I115200);
  utx.send(8'h6E, c, b, 1'b0, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D1.03 RX setup2", s);
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h6E, "D1.03 RXDATA với setup_cycles=2");
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b0, "D1.03 rx_done = 0 sau khi đọc RXDATA với setup_cycles=2");

  apb.setup_cycles = 1;
endtask
