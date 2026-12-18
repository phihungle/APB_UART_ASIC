// D4.02: Back-to-back RX burst reception at +2.0% transmitter baud offset
task automatic t_d4_02();
  set_watchdog(80_000_000.0);
  tb_start();

  rx_sweep(BAUD_I115200,  0.02, 3, "D4.02 +2.0%");
  rx_sweep(BAUD_I115200, -0.02, 3, "D4.02 -2.0%");
endtask
