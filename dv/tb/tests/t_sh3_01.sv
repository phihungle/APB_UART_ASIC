// SH3.01: Full 24-format TX sweep across standard and maximum (1,562,500 bps) baud rates
task automatic t_sh3_01();
  set_watchdog(1_200_000_000.0);
  tb_start();

  for (int bi = 0; bi < BAUD_MAND; bi++) begin
    tx_sweep(bi, 1, $sformatf("SH3.01 %0d", BAUD_RATE[bi]));
  end
  check(urx.pending() == 0, "SH3.01: không có khung thừa sau 168 khung TX");
endtask
