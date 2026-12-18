// D3.01: TX framing and upper-bit masking across all 24 frame configurations
task automatic t_d3_01();
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  frame_cfg_t c;
  logic [7:0] hi_pats [3] = '{8'hE5, 8'hFF, 8'h81};
  set_watchdog(30_000_000.0);
  tb_start();

  // 1. Quét trọn 24 dạng khung × 2 mẫu ở 115200 baud
  tx_sweep(BAUD_I115200, 2, "D3.01");

  // 2. Kiểm chuyên sâu che bit cao trên 5/6/7-bit với cả Odd và Even parity
  for (int db = 5; db <= 7; db++) begin
    for (int pe = 0; pe <= 1; pe++) begin
      c = mk_cfg(db, 1'b1, 1'b1, pe[0]); // 5O2, 5E2, 6O2, 6E2, 7O2, 7E2
      uart_setup(c, BAUD_I115200);
      foreach (hi_pats[k]) begin
        tx_and_check(hi_pats[k], c, b, $sformatf("D3.01 mask %s 0x%02h", cfg_str(c), hi_pats[k]));
      end
    end
  end

  #(12.0 * b);
  check(urx.pending() == 0, $sformatf("D3.01: không có khung thừa trên tx (thừa %0d)", urx.pending()));
endtask
