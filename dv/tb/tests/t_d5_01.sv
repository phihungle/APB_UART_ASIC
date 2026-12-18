// D5.01: Multi-frame RX overrun preserving first-frame payload and error flags
task automatic t_d5_01();
  frame_cfg_t c = mk_cfg(8, 0, 1, 1); // 8E1
  real b = bit_ns(BAUD_RATE[BAUD_I115200]);
  logic [31:0] s, r;
  set_watchdog(10_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I115200);

  // (1) Khung 1 sạch, khung 2 sai parity, khung 3 sai stop -> giữ nguyên khung 1 sạch + overrun=1
  utx.send(8'h11, c, b, 1'b0, 1'b0, 1'b0, 0.5);
  utx.send(8'h22, c, b, 1'b1, 1'b0, 1'b0, 0.5);
  utx.send(8'h33, c, b, 1'b0, 1'b1, 1'b0, 1.5);
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b1 && s[ST_OVERRUN] === 1'b1,
        $sformatf("D5.01 (1): cần rx_done=1, overrun=1 (STAT=0x%02h)", s[7:0]));
  check(s[ST_PARITY_ERR] === 1'b0 && s[ST_FRAME_ERR] === 1'b0,
        $sformatf("D5.01 (1): không được ghi đè parity_err/frame_err từ khung bị bỏ (STAT=0x%02h)", s[7:0]));
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'h11, "D5.01 (1): RXDATA phải giữ khung đầu 0x11");
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b0 && s[ST_OVERRUN] === 1'b0 && s[ST_PARITY_ERR] === 1'b0 && s[ST_FRAME_ERR] === 1'b0,
        $sformatf("D5.01 (1): cờ phải xoá sau đọc RXDATA (STAT=0x%02h)", s[7:0]));

  // (2) Khung 1 sai parity, khung 2 sạch -> giữ nguyên khung 1 + parity_err=1 + overrun=1
  utx.send(8'hA5, c, b, 1'b1, 1'b0, 1'b0, 0.5);
  utx.send(8'h5A, c, b, 1'b0, 1'b0, 1'b0, 1.5);
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b1 && s[ST_OVERRUN] === 1'b1 && s[ST_PARITY_ERR] === 1'b1 && s[ST_FRAME_ERR] === 1'b0,
        $sformatf("D5.01 (2): cần rx_done=1, overrun=1, parity_err=1, frame_err=0 (STAT=0x%02h)", s[7:0]));
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'hA5, "D5.01 (2): RXDATA phải giữ khung đầu 0xA5");
  rd_stat(s);
  check(s[ST_RX_DONE] === 1'b0 && s[ST_OVERRUN] === 1'b0 && s[ST_PARITY_ERR] === 1'b0,
        $sformatf("D5.01 (2): cờ phải xoá sau đọc RXDATA (STAT=0x%02h)", s[7:0]));

  // (3) Quét thời điểm đọc RXDATA của khung 1 sát điểm hoàn tất khung 2 (bước 40 ns = 1 chu kỳ pclk, phủ đủ 1 chu kỳ tick 16x)
  begin
    real fr = frame_ns(c, b);
    for (int step = 0; step <= 18; step++) begin
      fork
        begin
          utx.send(8'hA0 ^ 8'(step), c, b);
          utx.send(8'hB0 ^ 8'(step), c, b, 1'b0, 1'b0, 1'b0, 1.5);
        end
        begin
          #(fr + 10.44 * b + real'(step) * T_PCLK_NS);
          rd(ADDR_RXDATA, r);
          check_eq(r, 32'(8'hA0 ^ 8'(step)), $sformatf("D5.01 (3) step=%0d đọc khung 1", step));
        end
      join
      rd_stat(s);
      if (s[ST_RX_DONE]) begin
        check(s[ST_OVERRUN] === 1'b0, $sformatf("D5.01 (3) step=%0d: nhận khung 2 không overrun", step));
        rd(ADDR_RXDATA, r);
        check_eq(r, 32'(8'hB0 ^ 8'(step)), $sformatf("D5.01 (3) step=%0d: RXDATA khung 2", step));
      end
      rd_stat(s);
      check(s[ST_RX_DONE] === 1'b0 && s[ST_OVERRUN] === 1'b0, "D5.01 (3): sạch cờ cuối lượt");
    end
  end

  // Khung sạch tiếp theo nhận bình thường
  rx_and_check(8'h7E, c, b, "D5.01 khung phục hồi");
endtask
