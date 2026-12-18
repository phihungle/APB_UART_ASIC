// D7.02: Multi-format full-duplex batches with dynamic baud rate switching
task automatic t_d7_02();
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(120_000_000.0);
  tb_start();

  duplex_batch(mk_cfg(5, 0, 1, 0), 5,            25, 10, "D7.02 5O1 57600");
  duplex_batch(mk_cfg(7, 1, 1, 1), BAUD_I115200, 25, 15, "D7.02 7E2 115200");
  duplex_batch(mk_cfg(8, 0, 0, 0), BAUD_I115200, 25,  0, "D7.02 8N1 115200");

  #(14.0 * b);
  check(urx.pending() == 0, $sformatf("D7.02: không có khung thừa trên tx (thừa %0d)", urx.pending()));
endtask
