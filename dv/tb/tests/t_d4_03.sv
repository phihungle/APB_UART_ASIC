// D4.03: Back-to-back RX burst reception at -2.0% transmitter baud offset
task automatic t_d4_03();
  frame_cfg_t c12 = mk_cfg(8, 1, 1, 1); // 8E2 (12 bit)
  frame_cfg_t c7  = mk_cfg(5, 0, 0, 0); // 5N1 (7 bit)
  real deltas [3] = '{0.0, 0.02, -0.02};
  set_watchdog(250_000_000.0);
  tb_start();

  for (int bi = 0; bi < BAUD_MAND; bi++) begin
    real b_nom = bit_ns(BAUD_RATE[bi]);
    poll_gap_ns = b_nom / 16.0;

    uart_setup(c12, bi);
    foreach (deltas[k]) begin
      real b = bit_ns(BAUD_RATE[bi], deltas[k]);
      rx_burst(c12, b, 2, $sformatf("D4.03 %0d 8E2 d=%.0f%%", BAUD_RATE[bi], deltas[k] * 100.0));
      cov.sample_frame(c12, bi, deltas[k]);
    end

    uart_setup(c7, bi);
    rx_burst(c7, b_nom, 2, $sformatf("D4.03 %0d 5N1", BAUD_RATE[bi]));
    cov.sample_frame(c7, bi, 0.0);
  end
  poll_gap_ns = 0.0;
endtask
