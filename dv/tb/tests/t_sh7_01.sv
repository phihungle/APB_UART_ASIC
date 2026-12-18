// SH7.01: Long full-duplex stress (2,100 total TX+RX frames across 115200 and 1,562,500 bps)
task automatic t_sh7_01();
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(1_500_000_000.0);
  tb_start();

  duplex_batch(mk_cfg(8, 0, 0, 0), BAUD_I115200, 500, 10, "SH7.01 500x8N1");
  duplex_batch(mk_cfg(8, 1, 1, 1), BAUD_I115200, 500, 15, "SH7.01 500x8E2");
  duplex_batch(mk_cfg(8, 0, 0, 0), BAUD_I1562500, 100, 10, "SH7.01 MaxBaud 1562500 100x8N1");
  duplex_batch(mk_cfg(8, 1, 1, 1), BAUD_I1562500, 100, 15, "SH7.01 MaxBaud 1562500 100x8E2");

  #(15.0 * b);
  check(urx.pending() == 0, $sformatf("SH7.01: không có khung thừa sau 1000 ký tự song công (thừa %0d)", urx.pending()));
endtask
