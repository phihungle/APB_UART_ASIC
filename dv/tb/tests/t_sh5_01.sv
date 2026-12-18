// SH5.01: 4-frame overrun and cycle-stepped simultaneous RXDATA read vs frame completion
task automatic t_sh5_01();
  frame_cfg_t c = mk_cfg(8, 0, 1, 1); // 8E1 (11 bit)
  real b  = bit_ns(BAUD_RATE[BAUD_I115200]);
  real fr = frame_ns(c, b);
  logic [31:0] s, r;
  set_watchdog(50_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I115200);

  // (1) Overrun 4 khung liên tiếp
  utx.send(8'h11, c, b, 1'b0, 1'b0, 1'b0, 0.2);
  utx.send(8'h22, c, b, 1'b1, 1'b0, 1'b0, 0.2);
  utx.send(8'h33, c, b, 1'b0, 1'b1, 1'b0, 0.2);
  utx.send(8'h44, c, b, 1'b1, 1'b1, 1'b0, 1.5);
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b1 && s[ST_OVERRUN] === 1'b1 && s[ST_PARITY_ERR] === 1'b0 && s[ST_FRAME_ERR] === 1'b0,
        $sformatf("SH5.01 (1): overrun 4 lớp sai cờ STAT=0x%02h", s[7:0]));
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h11, "SH5.01 (1): RXDATA giữ khung 1 (0x11)");
  rd_stat(s);
  check(s[7:1] == 7'd0, "SH5.01 (1): xoá sạch cờ sau đọc RXDATA");

  // (2) Quét thời điểm đọc RXDATA sát điểm kết thúc khung 2 (bước 40 ns quanh 10.45 * b của khung 2)
  for (int step = -4; step <= 4; step++) begin
    fork
      begin
        utx.send(8'hA0 | 8'(step + 4), c, b);
        utx.send(8'hB0 | 8'(step + 4), c, b, 1'b0, 1'b0, 1'b0, 1.5);
      end
      begin
        // Chờ khung 1 hoàn tất + đi gần tới điểm hoàn tất khung 2 (10.45 bit vào khung 2)
        #(fr + 10.45 * b + real'(step) * T_PCLK_NS);
        rd(ADDR_RXDATA, r);
        check_eq(r, 32'hA0 | 32'(step + 4), $sformatf("SH5.01 (2) step=%0d đọc khung 1", step));
      end
    join
    // Sau khi cả 2 khung đã gửi xong, đọc STAT:
    // - Nếu đọc trước hoặc đúng lúc khung 2 xong: rx_done=1, overrun=0, RXDATA = khung 2
    // - Nếu đọc sau lúc khung 2 xong: rx_done=0, overrun=0 (vì lệnh đọc đã xoá cả overrun)
    rd_stat(s);
    if (s[ST_RX_DONE]) begin
      check(s[ST_OVERRUN] === 1'b0, $sformatf("SH5.01 (2) step=%0d: nhận tiếp khung 2 không được có overrun", step));
      rd(ADDR_RXDATA, r);
      check_eq(r, 32'hB0 | 32'(step + 4), $sformatf("SH5.01 (2) step=%0d: RXDATA khung 2", step));
    end
    rd_stat(s);
    check(s[ST_RX_DONE] === 1'b0 && s[ST_OVERRUN] === 1'b0, "SH5.01 (2): sạch cờ cuối lượt");
  end
endtask
