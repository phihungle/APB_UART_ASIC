// SH6.01: CTRL.soft_rst during continuous RX break, cycle-3 APB recovery, and <=2-pclk IRQ latency
task automatic t_sh6_01();
  frame_cfg_t c = mk_cfg(8, 0, 1, 1); // 8E1
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s, r;
  set_watchdog(30_000_000.0);
  tb_start();

  // (1) soft_rst khi đường rx đang bị giữ ở mức 0 (Break) -> không được sinh khung giả sau soft_rst
  uart_setup(c, BAUD_I115200);
  vuart.rx = 1'b0;
  #(2.5 * b); // đang ở giữa khung nhận với rx = 0
  soft_reset();
  // Giữ tiếp rx = 0 suốt 15 bit sau soft_rst
  #(15.0 * b);
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b0 && s[ST_RX_BUSY] === 1'b0 && s[ST_FRAME_ERR] === 1'b0,
        $sformatf("SH6.01 (1): giữ rx=0 qua soft_rst không được tạo khung giả (STAT=0x%02h)", s[7:0]));
  vuart.rx = 1'b1;
  #(2.0 * b);

  // (2) Giao dịch APB ngay tại chu kỳ thứ 3 sau soft_rst (idle_mode = 0)
  apb.idle_mode = 0;
  wr(ADDR_CFG, 32'h0000_001B);
  wr(ADDR_CTRL, CTRL_SOFT_RST);
  apb.idle(2); // để trống đúng 2 chu kỳ, lệnh kế tiếp rơi vào chu kỳ thứ 3
  rm.reset();
  wr(ADDR_TXDATA, 32'h0000_007A);
  rd_chk(ADDR_TXDATA, 32'h7A, "SH6.01 (2): ghi/đọc TXDATA ngay ở chu kỳ thứ 3 sau soft_rst");

  // (3) Kiểm chính xác trễ ≤ 2 chu kỳ pclk của irq trên từng cạnh lên/xuống
  uart_setup(c, BAUD_I115200);
  wr(ADDR_IER, IER_TX_DONE);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b1, "SH6.01 (3): irq lên 1 trong ≤ 2 chu kỳ khi bật tx_done_ie");

  wr(ADDR_IER, 32'h0);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "SH6.01 (3): irq về 0 trong ≤ 2 chu kỳ khi tắt IER");

  wr(ADDR_IER, IER_RX_DONE | IER_ERR);
  utx.send(8'hE1, c, b, 1'b1, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "SH6.01 RX", s);
  #1;
  check(vuart.irq === 1'b1, "SH6.01 (3): irq=1 ngay khi thấy rx_done=1");
  rd(ADDR_RXDATA, r);
  repeat (2) @(vapb.cb);
  #1;
  check(vuart.irq === 1'b0, "SH6.01 (3): irq về 0 trong ≤ 2 chu kỳ sau khi đọc RXDATA");
endtask
