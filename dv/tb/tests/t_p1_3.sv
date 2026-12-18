// P1.3: Byte-lane pstrb[3:0] writes and reserved-bit masking
task automatic t_p1_3();
  logic [11:0] regs [4] = '{ADDR_TXDATA, ADDR_CFG, ADDR_BAUD, ADDR_IER};
  logic [31:0] w;
  set_watchdog(200_000.0);
  tb_start();
  foreach (regs[r]) begin
    for (int lane = 0; lane < 4; lane++) begin
      w = $urandom;
      if (regs[r] == ADDR_BAUD) w[11:8] = 4'h9;
      wr(regs[r], w, 4'(1 << lane));
      rd_chk(regs[r], rm.exp_read(regs[r]), $sformatf("ghi 0x%03h lane %0d", regs[r], lane));
    end
    wr(regs[r], 32'hFFFF_FFFF, 4'hF);
    rd_chk(regs[r], rm.exp_read(regs[r]), $sformatf("ghi 0x%03h đủ 4 lane toàn 1 (bit rfu đọc 0)", regs[r]));
  end
  foreach (regs[r]) begin
    wr(regs[r], 32'hFFFF_FFFF, 4'h0);
    rd_chk(regs[r], rm.exp_read(regs[r]), $sformatf("ghi 0x%03h pstrb = 0000 không đổi", regs[r]));
  end
  check_model_regs("cuối P1.3");
endtask
