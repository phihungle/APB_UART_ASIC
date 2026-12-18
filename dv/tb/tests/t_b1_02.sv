// B1.02: High-speed baud rates up to 1,562,500 bps and +-3.5% RX clock mismatch on back-to-back 8E2 frames
task automatic t_b1_02();
  frame_cfg_t c = mk_cfg(8, 1, 1, 1); // 8E2
  set_watchdog(30_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I115200);
  rx_burst(c, bit_ns(BAUD_RATE[BAUD_I115200],  0.035), 12, "B1.02 115200 8E2 +3.5%");
  rx_burst(c, bit_ns(BAUD_RATE[BAUD_I115200], -0.035), 12, "B1.02 115200 8E2 -3.5%");

  uart_setup(c, BAUD_I1562500);
  rx_burst(c, bit_ns(BAUD_RATE[BAUD_I1562500],  0.035), 12, "B1.02 MaxBaud 1562500 8E2 +3.5%");
  rx_burst(c, bit_ns(BAUD_RATE[BAUD_I1562500], -0.035), 12, "B1.02 MaxBaud 1562500 8E2 -3.5%");
endtask
