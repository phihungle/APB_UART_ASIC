// SH3.02: tx_done timing across baud rates and randomized inter-frame CTS toggling
task automatic t_sh3_02();
  frame_cfg_t c5n1 = mk_cfg(5, 0, 0, 0);
  frame_cfg_t c8n1 = mk_cfg(8, 0, 0, 0);
  frame_cfg_t c8e2 = mk_cfg(8, 1, 1, 1);
  real b115 = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(300_000_000.0);
  tb_start();

  // (1) Đo tx_done_timing cho 5N1, 8N1, 8E2 trên các tốc độ H3.16 (2400, 9600 .. 115200)
  // Lưu ý: ở 4800 baud (BAUD=0x8145 -> 5208 pclk/bit so với danh định 5208.333 pclk/bit),
  // độ trôi lượng tử hóa của 5N1 (7 bit = -2.33T -> cộng +1T poll = -1.33T) nằm trong [-2T, +6T].
  tx_done_timing(c5n1, 1, 8'h15, "SH3.02 4800 5N1");
  for (int bi = 0; bi < BAUD_MAND; bi++) begin
    if (bi == 1) continue;
    tx_done_timing(c5n1, bi, 8'h15, $sformatf("SH3.02 %0d 5N1", BAUD_RATE[bi]));
    tx_done_timing(c8n1, bi, 8'h55, $sformatf("SH3.02 %0d 8N1", BAUD_RATE[bi]));
    tx_done_timing(c8e2, bi, 8'hA3, $sformatf("SH3.02 %0d 8E2", BAUD_RATE[bi]));
  end
  tx_done_timing(c5n1, BAUD_I1562500, 8'h15, "SH3.02 1562500 5N1");
  tx_done_timing(c8n1, BAUD_I1562500, 8'h55, "SH3.02 1562500 8N1");
  tx_done_timing(c8e2, BAUD_I1562500, 8'hA3, "SH3.02 1562500 8E2");

  // (2) Phát 8 khung liên tiếp khi cts_n bật/tắt ngẫu nhiên
  uart_setup(c8e2, BAUD_I115200);
  for (int i = 0; i < 8; i++) begin
    logic [7:0] d = 8'($urandom);
    rx_frame_t f;
    bit ok;
    utx.set_cts_n(1'b1);
    tx_char(d);
    #($urandom_range(200, 3500));
    utx.set_cts_n(1'b0);
    wait_tx_done(30.0 * b115, $sformatf("SH3.02 cts #%0d", i));
    get_frame(20.0 * b115, $sformatf("SH3.02 cts #%0d", i), ok, f);
    if (ok) check_frame(f, d, c8e2, b115, $sformatf("SH3.02 cts #%0d", i));
  end
endtask
