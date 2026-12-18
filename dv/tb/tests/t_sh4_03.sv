// SH4.03: Back-to-back 24-format RX sweep across baud rates at -2.0% clock drift
task automatic t_sh4_03();
  set_watchdog(2_000_000_000.0);
  tb_start();

  for (int bi = 0; bi < BAUD_MAND; bi++) begin
    rx_sweep(bi, -0.02, 2, $sformatf("SH4.03 %0d d=-2%%", BAUD_RATE[bi]));
  end
  rx_sweep(BAUD_I1562500, -0.02, 2, "SH4.03 1562500 d=-2%");
endtask
