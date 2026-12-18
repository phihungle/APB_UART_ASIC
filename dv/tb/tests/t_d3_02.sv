// D3.02: Fractional Q12.4 baud divider accuracy across standard baud rates
task automatic t_d3_02();
  set_watchdog(500_000_000.0);
  tb_start();

  for (int bi = 0; bi < BAUD_N; bi++) begin
    tx_sweep(bi, 1, $sformatf("D3.02 %0d", BAUD_RATE[bi]));
  end
  poll_gap_ns = 0.0;
endtask
