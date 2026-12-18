// D4.01: RX reception across all 24 frame formats with 0% clock offset
task automatic t_d4_01();
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  frame_cfg_t c8 = mk_cfg(8, 0, 0, 0);
  frame_cfg_t c5 = mk_cfg(5, 0, 0, 0);
  frame_cfg_t c6 = mk_cfg(6, 0, 1, 1);
  frame_cfg_t c7 = mk_cfg(7, 1, 1, 0);
  set_watchdog(40_000_000.0);
  tb_start();

  // 1. Quét trọn 24 dạng khung × 2 khung nối đuôi ở 115200 baud, δ = 0
  rx_sweep(BAUD_I115200, 0.0, 2, "D4.01");

  // 2. Kiểm tra bit cao [7:N] của RXDATA được xoá về 0 sau khi RXDATA từng mang 0xFF
  uart_setup(c8, BAUD_I115200);
  rx_and_check(8'hFF, c8, b, "D4.01 nạp trước 0xFF (8N1)");

  uart_setup(c5, BAUD_I115200);
  rx_and_check(8'hFF, c5, b, "D4.01 che bit cao 5N1 -> 0x1F");

  uart_setup(c8, BAUD_I115200);
  rx_and_check(8'hFF, c8, b, "D4.01 nạp lại 0xFF");
  uart_setup(c6, BAUD_I115200);
  rx_and_check(8'hFF, c6, b, "D4.01 che bit cao 6E1 -> 0x3F");

  uart_setup(c8, BAUD_I115200);
  rx_and_check(8'hFF, c8, b, "D4.01 nạp lại 0xFF");
  uart_setup(c7, BAUD_I115200);
  rx_and_check(8'hFF, c7, b, "D4.01 che bit cao 7O2 -> 0x7F");
endtask
