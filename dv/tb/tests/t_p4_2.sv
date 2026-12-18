// P4.2: Rejection of sub-0.4-bit low glitches (0.30 and 0.39 bit) on RX
task automatic t_p4_2();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  real widths [2] = '{0.30, 0.39};
  set_watchdog(5_000_000.0);
  tb_start();
  uart_setup(c, BAUD_I115200);
  foreach (widths[i]) begin
    utx.glitch(widths[i] * b);
    #(2.0 * b);
    rd_chk(ADDR_STAT, STAT_RESET, $sformatf("STAT 2 bit sau xung %.2f bit", widths[i]));
    #(10.0 * b);
    rd_chk(ADDR_STAT, STAT_RESET, $sformatf("STAT 12 bit sau xung %.2f bit", widths[i]));
  end
  rx_and_check(8'h5A, c, b, "P4.2 khung sau xung nhiễu");
endtask
