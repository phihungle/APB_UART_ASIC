// D4.06: rx_done assertion window and rx_busy deassertion across frame formats
task automatic t_d4_06();
  frame_cfg_t c5n1 = mk_cfg(5, 0, 0, 0);
  frame_cfg_t c8n1 = mk_cfg(8, 0, 0, 0);
  frame_cfg_t c8e2 = mk_cfg(8, 1, 1, 1);
  set_watchdog(30_000_000.0);
  tb_start();

  rx_done_timing(c5n1, BAUD_I115200, 8'h15, "D4.06 115200 5N1");
  rx_done_timing(c8n1, BAUD_I115200, 8'h5A, "D4.06 115200 8N1");
  rx_done_timing(c8e2, BAUD_I115200, 8'hA3, "D4.06 115200 8E2");
  rx_done_timing(c8e2, 5,            8'hC6, "D4.06 57600 8E2");
  rx_done_timing(c8n1, BAUD_I9600,   8'h39, "D4.06 9600 8N1");
endtask
