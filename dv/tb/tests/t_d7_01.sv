// D7.01: Full-duplex 8E2 traffic (50 frames/dir) with random CTS gating and 25% RX errors
task automatic t_d7_01();
  frame_cfg_t c = mk_cfg(8, 1, 1, 1); // 8E2
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(80_000_000.0);
  tb_start();

  duplex_batch(c, BAUD_I115200, 50, 25, "D7.01 8E2");
  #(14.0 * b);
  check(urx.pending() == 0, $sformatf("D7.01: không có khung thừa trên tx (thừa %0d)", urx.pending()));
endtask
