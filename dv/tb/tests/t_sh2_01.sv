// SH2.01: Overlapping error conditions (E4+E5, E3/E4+soft_rst) and all 16 pstrb values
task automatic t_sh2_01();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I9600]);
  logic [31:0] d, s;
  set_watchdog(30_000_000.0);
  tb_start();

  // (1) Đủ 16 pstrb trên E1 và E2
  for (int st = 0; st < 16; st++) begin
    apb.write(12'h01C, 32'hFFFF_FFFF, 4'(st), 1'b1);
    apb.read(12'h01C, d, 1'b1, 4'(st));
    check_eq(d, 32'h0, "SH2.01 E1 đọc trả 0");
    apb.write(ADDR_RXDATA, 32'hFFFF_FFFF, 4'(st), 1'b1);
    apb.write(ADDR_STAT,   32'hFFFF_FFFF, 4'(st), 1'b1);
  end

  // (2) Chồng lấn tx_done=0 VÀ rx_busy=1 cùng lúc
  uart_setup(c, BAUD_I9600);
  tx_char(8'h55); // tx_done = 0
  fork
    utx.send(8'hFF, c, b, 1'b0, 1'b0, 1'b0, 2.0);
    begin
      bit ok_b;
      wait_stat(ST_RX_BUSY, 1'b1, 3.0 * b, ok_b, s);
      check(ok_b && s[ST_TX_DONE] === 1'b0, "SH2.01: đồng thời tx_done=0 và rx_busy=1");
      // Ghi BAUD = 0x0000 khi đang bận (chồng E4 + E5)
      wr(ADDR_BAUD, 32'h0000_0000, 4'hF, 1'b1);
      rd_chk(ADDR_BAUD, {16'h0, BAUD_REG[BAUD_I9600]}, "SH2.01: BAUD giữ nguyên sau E4+E5");
      // Ghi CFG khi cả TX và RX đang bận
      wr(ADDR_CFG, 32'h0000_001F, 4'b0001, 1'b1);
      // Chờ qua start bit của 0xFF (để rx = 1) rồi ghi đồng thời start_tx + soft_rst
      #(1.0 * b);
      wr(ADDR_CTRL, CTRL_SOFT_RST | CTRL_START_TX, 4'hF, 1'b0);
      apb.idle(2);
      rm.reset();
    end
  join

  rd_chk(ADDR_STAT, STAT_RESET, "SH2.01: STAT về 0x01 sau soft_rst+start_tx lúc song công");
  rd_chk(ADDR_BAUD, BAUD_RESET, "SH2.01: BAUD về 0x900D");
endtask
