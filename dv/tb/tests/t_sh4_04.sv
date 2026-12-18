// SH4.04: 16-phase sub-bit RX start alignment, 0.39-bit glitch rejection, and 24-format error injection
task automatic t_sh4_04();
  frame_cfg_t c8n1 = mk_cfg(8, 0, 0, 0);
  frame_cfg_t c8e2 = mk_cfg(8, 1, 1, 1);
  frame_cfg_t c5n1 = mk_cfg(5, 0, 0, 0);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(300_000_000.0);
  tb_start();

  // (1) Quét 16 pha lệch (0..15/16 bit) cho rx_done_timing ở 115200 baud
  for (int ph = 0; ph < 16; ph++) begin
    #((real'(ph) / 16.0) * b);
    rx_done_timing(c8e2, BAUD_I115200, 8'hA5 ^ 8'(ph), $sformatf("SH4.04 phase %0d/16 8E2", ph));
    rx_done_timing(c5n1, BAUD_I115200, 8'h15 ^ 8'(ph), $sformatf("SH4.04 phase %0d/16 5N1", ph));
  end

  // Quét rx_done_timing qua cả 7 tốc độ bắt buộc (2400 .. 115200) + Max Baudrate 1562500
  for (int bi = 0; bi < BAUD_MAND; bi++) begin
    rx_done_timing(c8n1, bi, 8'h5A, $sformatf("SH4.04 %0d 8N1", BAUD_RATE[bi]));
    rx_done_timing(c8e2, bi, 8'h3C, $sformatf("SH4.04 %0d 8E2", BAUD_RATE[bi]));
  end
  rx_done_timing(c8n1, BAUD_I1562500, 8'h5A, "SH4.04 1562500 8N1");
  rx_done_timing(c8e2, BAUD_I1562500, 8'h3C, "SH4.04 1562500 8E2");

  // (2) Xung nhiễu 0,39 bit ở 16 pha, theo sau ngay sau 0,5 bit bởi khung thật
  uart_setup(c8n1, BAUD_I115200);
  for (int ph = 0; ph < 16; ph++) begin
    #((real'(ph) / 16.0) * b);
    utx.glitch(0.39 * b);
    #(0.5 * b);
    rx_and_check(8'hC0 | 8'(ph), c8n1, b, $sformatf("SH4.04 glitch+frame ph=%0d", ph));
  end

  // (3) Tiêm lỗi parity & stop bit qua toàn bộ 24 dạng khung
  for (int i = 0; i < 24; i++) begin
    frame_cfg_t c = cfg_of_index(i);
    uart_setup(c, BAUD_I115200);
    rx_and_check(8'h5B, c, b, $sformatf("SH4.04 err %s", cfg_str(c)), 1'b1, ~c.stop_bits, c.stop_bits);
  end
endtask
