// D3.04: CTS holdoff release timing and mid-frame CTS toggling
task automatic t_d3_04();
  frame_cfg_t c = mk_cfg(8, 1, 1, 1); // 8E2
  real b  = bit_ns(BAUD_RATE[BAUD_I115200]);
  real fr = frame_ns(c, b);
  logic [31:0] s;
  rx_frame_t f;
  bit ok;
  set_watchdog(20_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I115200);
  utx.set_cts_n(1'b0);

  // (1) Đảo cts_n liên tục giữa khung 8E2 -> khung đã bắt đầu phải phát trọn vẹn
  fork
    tx_char(8'hA5);
    begin
      @(negedge vuart.tx);
      for (int k = 0; k < 8; k++) begin
        #(0.9 * b);
        utx.set_cts_n(~k[0]);
      end
      utx.set_cts_n(1'b1); // giữ cts_n = 1 ở cuối khung 1 để chặn khung 2
    end
  join
  wait_tx_done(3.0 * fr, "D3.04 (1)");
  get_frame(2.0 * fr, "D3.04 (1)", ok, f);
  if (ok) check_frame(f, 8'hA5, c, b, "D3.04 (1) cts_n đảo giữa khung");

  // (2) Khung 2 phải đợi vì cts_n = 1
  tx_char(8'h5A);
  #(2.5 * fr);
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b0, "D3.04 (2): tx_done = 0 khi chờ cts_n = 1");
  check(vuart.tx === 1'b1 && urx.pending() == 0, "D3.04 (2): chưa phát khi cts_n = 1");

  utx.set_cts_n(1'b0);
  wait_tx_done(3.0 * fr, "D3.04 (2)");
  get_frame(2.0 * fr, "D3.04 (2)", ok, f);
  if (ok) check_frame(f, 8'h5A, c, b, "D3.04 (2) phát sau khi hạ cts_n");

  // (3) soft_rst ngay khi đang chờ trong WAIT_CTS (cts_n = 1)
  utx.set_cts_n(1'b1);
  tx_char(8'h33);
  #(1.0 * fr);
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b0, "D3.04 (3): đang chờ trong WAIT_CTS (tx_done = 0)");

  soft_reset();
  rd_chk(ADDR_STAT, STAT_RESET, "D3.04 (3): STAT.tx_done = 1 sau soft_rst trong WAIT_CTS");
  utx.set_cts_n(1'b0);
  #(2.0 * fr);
  check(urx.pending() == 0, "D3.04 (3): thả cts_n sau soft_rst không được phát khung cũ");
endtask
