// P4.3: Even and odd parity_err detection and RXDATA capture
task automatic t_p4_3();
  frame_cfg_t cfgs [2] = '{mk_cfg(8, 0, 1, 1), mk_cfg(8, 0, 1, 0)};
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [7:0] d;
  set_watchdog(5_000_000.0);
  tb_start();
  foreach (cfgs[i]) begin
    uart_setup(cfgs[i], BAUD_I115200);
    d = 8'($urandom);
    rx_and_check(d, cfgs[i], b, $sformatf("P4.3 %s sai parity", cfg_str(cfgs[i])), 1'b1);
    d = 8'($urandom);
    rx_and_check(d, cfgs[i], b, $sformatf("P4.3 %s đúng parity", cfg_str(cfgs[i])));
  end
endtask
