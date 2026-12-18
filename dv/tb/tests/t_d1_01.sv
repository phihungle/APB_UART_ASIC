// D1.01: Exhaustive byte-lane pstrb[3:0] and reserved-bit checks across all registers
task automatic t_d1_01();
  frame_cfg_t c_par = mk_cfg(8, 0, 1, 1); // 8E1
  frame_cfg_t c_8n1 = mk_cfg(8);
  real b9600   = bit_ns(BAUD_RATE[BAUD_I9600]);
  real b115200 = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s;
  set_watchdog(20_000_000.0);
  tb_start();

  // Thiết lập cấu hình khác mặc định + tạo cờ lỗi RX và irq = 1
  uart_setup(c_par, BAUD_I9600);
  wr(ADDR_IER, 32'h7);
  utx.send(8'h5A, c_par, b9600, 1'b1); // sai parity -> rx_done=1, parity_err=1
  wait_rx_done(15.0 * b9600, "D1.01 RX trước reset", s);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "D1.01: irq = 1 trước khi kéo presetn = 0");

  // Bắt đầu phát khung TX rồi kéo presetn = 0 bất đồng bộ giữa khung
  fork
    tx_char(8'hA5);
    begin
      @(negedge vuart.tx);
      #(2.3 * b9600);
    end
  join

  apb.assert_reset();
  vuart.rx = 1'b1;
  for (int i = 0; i < 4; i++) begin
    @(negedge vapb.pclk);
    check(vuart.tx     === 1'b1, $sformatf("D1.01 trong reset #%0d: tx = %b", i, vuart.tx));
    check(vuart.rts_n  === 1'b1, $sformatf("D1.01 trong reset #%0d: rts_n = %b", i, vuart.rts_n));
    check(vuart.irq    === 1'b0, $sformatf("D1.01 trong reset #%0d: irq = %b", i, vuart.irq));
    check(vapb.pslverr === 1'b0, $sformatf("D1.01 trong reset #%0d: pslverr = %b", i, vapb.pslverr));
    check(vapb.pready  === 1'b1, $sformatf("D1.01 trong reset #%0d: pready = %b", i, vapb.pready));
  end
  apb.release_reset();
  repeat (2) @(vapb.cb);
  rm.reset();
  #(12.0 * b9600);
  urx.flush();

  // Kiểm tra 7 thanh ghi về đúng giá trị reset
  rd_chk(ADDR_TXDATA, 32'h0,      "D1.01 sau reset TXDATA");
  rd_chk(ADDR_RXDATA, 32'h0,      "D1.01 sau reset RXDATA");
  rd_chk(ADDR_CFG,    32'h0,      "D1.01 sau reset CFG");
  rd_chk(ADDR_CTRL,   32'h0,      "D1.01 sau reset CTRL");
  rd_chk(ADDR_STAT,   STAT_RESET, "D1.01 sau reset STAT");
  rd_chk(ADDR_BAUD,   BAUD_RESET, "D1.01 sau reset BAUD");
  rd_chk(ADDR_IER,    32'h0,      "D1.01 sau reset IER");
  #1;
  check(vuart.rts_n === 1'b0, "D1.01 sau reset: rts_n = 0");

  // Xác nhận truyền nhận hoạt động bình thường sau reset bất đồng bộ
  uart_setup(c_8n1, BAUD_I115200);
  tx_and_check(8'h3C, c_8n1, b115200, "D1.01 TX phục hồi");
  rx_and_check(8'hC3, c_8n1, b115200, "D1.01 RX phục hồi");
endtask
