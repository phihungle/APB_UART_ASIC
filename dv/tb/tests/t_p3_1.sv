// P3.1: UART TX 8N1 and 8E1 framing and bit-width accuracy at 115200 bps
task automatic t_p3_1();
  frame_cfg_t cfgs [2] = '{mk_cfg(8), mk_cfg(8, 0, 1, 1)};
  logic [7:0] pats [3] = '{8'h55, 8'hA3, 8'h00};
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(5_000_000.0);
  tb_start();
  foreach (cfgs[i]) begin
    uart_setup(cfgs[i], BAUD_I115200);
    foreach (pats[j]) begin
      tx_and_check(pats[j], cfgs[i], b, $sformatf("P3.1 %s data 0x%02h", cfg_str(cfgs[i]), pats[j]));
      cov.sample_frame(cfgs[i], BAUD_I115200);
    end
  end
  #(12.0 * b);
  check(urx.pending() == 0, $sformatf("không có khung thừa trên tx, thu được thêm %0d", urx.pending()));
endtask
