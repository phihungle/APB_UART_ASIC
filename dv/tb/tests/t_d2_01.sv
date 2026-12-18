// D2.01: E1 and E2 slave error responses across all 16 pstrb combinations
task automatic t_d2_01();
  logic [11:0] bad_addrs [16] = '{
    12'h001, 12'h002, 12'h003, 12'h005, 12'h00A, 12'h013, 12'h019, 12'h01C,
    12'h020, 12'h040, 12'h080, 12'h100, 12'h200, 12'h404, 12'h810, 12'hFFC
  };
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [11:0] alias_addr;
  logic [31:0] d, s;
  set_watchdog(5_000_000.0);
  tb_start();

  // Ghi giá trị nhận diện cho các thanh ghi RW
  uart_setup(c, BAUD_I115200);
  wr(ADDR_TXDATA, 32'hA7);
  wr(ADDR_IER,    32'h0);

  // Nhận 1 khung để kiểm bảo toàn RXDATA và cờ rx_done khi gặp E1/E2
  utx.send(8'h5D, c, b, 1'b0, 1'b0, 1'b0, 1.0);
  wait_rx_done(15.0 * b, "D2.01 RX", s);

  // 1. E1 trên các địa chỉ lệch 4 byte và mẫu biên ngoài dải (cả pstrb=F lẫn pstrb=0)
  foreach (bad_addrs[i]) begin
    rd(bad_addrs[i], d, 1'b1);
    check_eq(d, 32'h0, $sformatf("D2.01 E1 đọc 0x%03h trả 0", bad_addrs[i]));
    cov.sample_err(E1);
    apb.write(bad_addrs[i], 32'hDEAD_BEEF, 4'hF, 1'b1);
    apb.write(bad_addrs[i], 32'hDEAD_BEEF, 4'h0, 1'b1);
  end

  // 2. E2 ghi vào thanh ghi chỉ đọc RXDATA và STAT (cả pstrb=F lẫn pstrb=0 — SI-20)
  apb.write(ADDR_RXDATA, 32'h1234_5678, 4'hF, 1'b1);
  cov.sample_err(E2);
  apb.write(ADDR_RXDATA, 32'h1234_5678, 4'h0, 1'b1);
  apb.write(ADDR_STAT,   32'hFFFF_FFFF, 4'hF, 1'b1);
  apb.write(ADDR_STAT,   32'h0000_0000, 4'h0, 1'b1);

  // 3. Quét vét cạn 7 offset thanh ghi hợp lệ (0x000..0x018) × 7 bit cao paddr[11:5] = 49 địa chỉ alias
  foreach (REG_ADDR[ri]) begin
    for (int hb = 5; hb <= 11; hb++) begin
      alias_addr = REG_ADDR[ri] | (12'h001 << hb);
      rd(alias_addr, d, 1'b1);
      check_eq(d, 32'h0, $sformatf("D2.01 E1 alias đọc 0x%03h trả 0", alias_addr));
      cov.sample_err(E1);
      apb.write(alias_addr, 32'hFFFF_FFFF, 4'hF, 1'b1);
      apb.write(alias_addr, 32'h0000_0000, 4'hF, 1'b1);
      apb.write(alias_addr, 32'hFFFF_FFFF, 4'h0, 1'b1);
      apb.write(alias_addr, 32'h0000_0000, 4'h0, 1'b1);
    end
  end

  // Kiểm bảo toàn toàn bộ thanh ghi RW, STAT (tx_done = 1, rx_done = 1) và RXDATA = 0x5D sau E1/E2 & 49 alias
  check_model_regs("D2.01 sau E1/E2 và 49 alias");
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b1, "D2.01: tx_done giữ nguyên 1 sau quét 49 alias E1 và E2");
  check(s[ST_RX_DONE] === 1'b1, "D2.01: ghi lỗi E1/E2 vào alias hoặc RXDATA/STAT không được xoá rx_done");
  rd_chk(ADDR_RXDATA, 32'h5D, "D2.01: RXDATA giữ nguyên 0x5D sau E1/E2 và 49 alias");

  // 4. Kéo presetn=0 ngay giữa pha Access đang sinh pslverr_int=1 (E1) -> phủ nhánh FEC presetn_0 & pslverr_int
  apb.sync();
  vapb.cb.psel    <= 1'b1;
  vapb.cb.penable <= 1'b0;
  vapb.cb.pwrite  <= 1'b0;
  vapb.cb.paddr   <= 12'h01C;
  vapb.cb.pstrb   <= 4'h0;
  vapb.cb.pwdata  <= 32'h0;
  @(vapb.cb);
  vapb.cb.penable <= 1'b1;
  #5.0;
  check(vapb.pslverr === 1'b1, "D2.01: pslverr = 1 trước khi hạ presetn giữa pha Access E1");
  apb.assert_reset();
  #2.0;
  check(vapb.pslverr === 1'b0, "D2.01: pslverr phải về 0 tức thì khi presetn = 0 giữa pha Access E1");
  @(vapb.cb);
  vapb.cb.psel    <= 1'b0;
  vapb.cb.penable <= 1'b0;
  repeat (2) @(vapb.cb);
  apb.release_reset();
  rm.reset();
endtask
