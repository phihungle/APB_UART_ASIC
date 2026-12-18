// D2.04: E5 zero-divider checks under partial byte-lane pstrb writes to BAUD
task automatic t_d2_04();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  set_watchdog(5_000_000.0);
  tb_start();

  // Ghi BAUD = 0x5100 (div_frac = 5, div_int = 0x100)
  wr(ADDR_BAUD, 32'h0000_5100, 4'hF, 1'b0);
  rd_chk(ADDR_BAUD, 32'h5100, "D2.04 BAUD=0x5100");

  // Sửa riêng lane 1 thành 0xA0 -> div_int[11:8]=0, div_int[7:0]=0 -> div_int=0 -> E5
  wr(ADDR_BAUD, 32'h0000_A0FF, 4'b0010, 1'b1);
  cov.sample_err(E5);
  rd_chk(ADDR_BAUD, 32'h5100, "D2.04 giữ 0x5100 sau E5 ở lane 1");

  // Sửa riêng lane 1 thành 0xA2 -> div_int=0x200 != 0 -> hợp lệ
  wr(ADDR_BAUD, 32'h0000_A200, 4'b0010, 1'b0);
  rd_chk(ADDR_BAUD, 32'hA200, "D2.04 BAUD=0xA200 sau lane 1 hợp lệ");

  // Ghi lane 2..3 = 0 (pstrb = 4'b1100) -> không đổi div_int -> không lỗi
  wr(ADDR_BAUD, 32'h0000_0000, 4'b1100, 1'b0);
  rd_chk(ADDR_BAUD, 32'hA200, "D2.04 BAUD giữ nguyên khi pstrb=1100");

  // Biên nhỏ nhất 0x0001 và lớn nhất 0xFFFF
  wr(ADDR_BAUD, 32'h0000_0001, 4'hF, 1'b0);
  rd_chk(ADDR_BAUD, 32'h0001, "D2.04 biên nhỏ nhất 0x0001");
  wr(ADDR_BAUD, 32'h0000_FFFF, 4'hF, 1'b0);
  rd_chk(ADDR_BAUD, 32'hFFFF, "D2.04 biên lớn nhất 0xFFFF");

  // Giảm động từ 0xFFFF về 115200 (0x900D) và phát 1 khung kiểm bộ chia không bị treo
  uart_setup(c, BAUD_I115200);
  tx_and_check(8'hA5, c, b, "D2.04 TX sau khi đổi BAUD từ 0xFFFF về 0x900D");
endtask
