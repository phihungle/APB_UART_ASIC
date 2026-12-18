// D3.03: tx_done timing window, CFG.tx_dis gating, and STAT.tx_dis reflection
task automatic t_d3_03();
  frame_cfg_t c8n1 = mk_cfg(8, 0, 0, 0);
  frame_cfg_t c8n2 = mk_cfg(8, 1, 0, 0);
  frame_cfg_t c8e2 = mk_cfg(8, 1, 1, 1);
  frame_cfg_t c5n1 = mk_cfg(5, 0, 0, 0);
  frame_cfg_t cdis = mk_cfg(8, 0, 0, 0, 1'b1, 1'b0); // tx_dis = 1
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s;
  set_watchdog(20_000_000.0);
  tb_start();

  // 1. Đo thời điểm tx_done chính xác theo SI-06
  tx_done_timing(c8n1, BAUD_I115200, 8'h55, "D3.03 115200 8N1");
  tx_done_timing(c8n2, BAUD_I115200, 8'hA5, "D3.03 115200 8N2");
  tx_done_timing(c8e2, BAUD_I115200, 8'h3C, "D3.03 115200 8E2");
  tx_done_timing(c5n1, BAUD_I115200, 8'h15, "D3.03 115200 5N1");
  tx_done_timing(c8e2, 5,            8'hC3, "D3.03 57600 8E2");

  // 2. Kiểm tra CFG.tx_dis = 1
  uart_setup(cdis, BAUD_I115200);
  rd_stat(s);
  check(s[ST_TX_DIS] === 1'b1 && s[ST_TX_DONE] === 1'b1, "D3.03: STAT.tx_dis=1, tx_done=1");

  // Ghi start_tx khi tx_dis=1 -> pslverr=0, không phát, tx_done vẫn bằng 1
  wr(ADDR_TXDATA, 32'h0000_00AA);
  wr(ADDR_CTRL,   CTRL_START_TX, 4'hF, 1'b0);
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b1, "D3.03: tx_done vẫn bằng 1 khi start_tx lúc tx_dis=1");
  #(15.0 * b);
  check(vuart.tx === 1'b1, "D3.03: tx giữ 1 khi tx_dis=1");
  check(urx.pending() == 0, "D3.03: không có khung nào khi tx_dis=1");

  // Tắt tx_dis=0 -> không được tự ý phát khung cũ bị bỏ qua
  uart_setup(c8n1, BAUD_I115200);
  #(15.0 * b);
  check(urx.pending() == 0, "D3.03: tắt tx_dis không được phát lại lệnh cũ");

  // Phát khung mới sau khi bật lại bộ phát
  tx_and_check(8'h5A, c8n1, b, "D3.03 khung mới sau bật lại TX");
endtask
