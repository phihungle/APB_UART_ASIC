// P7.1: Full-duplex 100-byte stress at 115200 bps (8N1)
task automatic t_p7_1();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  localparam int N = 100;
  set_watchdog(60_000_000.0);
  tb_start();
  uart_setup(c, BAUD_I115200);
  utx.set_cts_n(1'b0);
  fork
    begin
      for (int i = 0; i < N; i++) begin
        logic [7:0] d = 8'($urandom);
        tx_and_check(d, c, b, $sformatf("P7.1 TX %0d", i));
      end
    end
    begin
      for (int i = 0; i < N; i++) begin
        logic [7:0] d = 8'($urandom);
        wait (vuart.rts_n === 1'b0);
        rx_and_check(d, c, b, $sformatf("P7.1 RX %0d", i));
      end
    end
  join
  #(12.0 * b);
  check(urx.pending() == 0, $sformatf("không có khung thừa trên tx, thu được thêm %0d", urx.pending()));
  cov.sample_frame(c, BAUD_I115200, 0.0);
endtask
