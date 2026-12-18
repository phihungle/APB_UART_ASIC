// D2.03: E4 protection on CFG and BAUD writes while tx_done = 0 or rx_busy = 1
task automatic t_d2_03();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I9600]);
  real fr = frame_ns(c, b);
  logic [31:0] s, r;
  rx_frame_t f;
  bit ok;
  set_watchdog(25_000_000.0);
  tb_start();

  //  Pha 1: E4 khi đang phát (tx_done = 0, rx_busy = 0)
  uart_setup(c, BAUD_I9600);
  tx_char(8'h4E);
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b0 && s[ST_RX_BUSY] === 1'b0, "D2.03 pha 1: tx_done=0, rx_busy=0");

  wr(ADDR_CFG,  32'h0000_001F, 4'b0001, 1'b1);
  cov.sample_err(E4);
  wr(ADDR_CFG,  32'hFFFF_FF1F, 4'b1110, 1'b0); // chỉ lane 1..3 -> không lỗi
  wr(ADDR_BAUD, 32'h0000_900D, 4'b0001, 1'b1);
  wr(ADDR_BAUD, 32'h0000_900D, 4'b0010, 1'b1);
  wr(ADDR_BAUD, 32'h0000_900D, 4'b0011, 1'b1);
  wr(ADDR_BAUD, 32'hFFFF_0000, 4'b1100, 1'b0); // chỉ lane 2..3 -> không lỗi
  wr(ADDR_IER,  32'h0000_0002, 4'hF,    1'b0); // IER luôn ghi được khi bận

  rd_chk(ADDR_CFG,  cfg_word(c),                  "D2.03 pha 1: CFG không đổi sau E4");
  rd_chk(ADDR_BAUD, {16'h0, BAUD_REG[BAUD_I9600]}, "D2.03 pha 1: BAUD không đổi sau E4");
  // Đọc CFG và BAUD khi đang bận với pstrb=4'h0 chuẩn AMBA APB4 -> đọc không báo E4
  apb.read(ADDR_CFG,  r, 1'b0, 4'h0);
  check_eq(r, cfg_word(c), "D2.03 pha 1: đọc CFG lúc tx_done=0 với pstrb=0 không báo E4");
  apb.read(ADDR_BAUD, r, 1'b0, 4'h0);
  check_eq(r, {16'h0, BAUD_REG[BAUD_I9600]}, "D2.03 pha 1: đọc BAUD lúc tx_done=0 với pstrb=0 không báo E4");

  wait_tx_done(3.0 * fr, "D2.03 pha 1 TX");
  get_frame(2.0 * fr, "D2.03 pha 1 TX", ok, f);
  if (ok) check_frame(f, 8'h4E, c, b, "D2.03 pha 1 TX");

  //  Pha 2: E4 khi đang nhận (tx_done = 1, rx_busy = 1)
  wr(ADDR_IER, 32'h0);
  fork
    utx.send(8'hB3, c, b, 1'b0, 1'b0, 1'b0, 1.0);
    begin
      bit busy_ok;
      logic [31:0] sb_st;
      wait_stat(ST_RX_BUSY, 1'b1, 3.0 * b, busy_ok, sb_st);
      check(busy_ok && sb_st[ST_TX_DONE] === 1'b1, "D2.03 pha 2: thấy rx_busy=1 khi tx_done=1");
      if (busy_ok) begin
        wr(ADDR_CFG,  32'h0000_001B, 4'b0001, 1'b1); // E4 do rx_busy
        cov.sample_err(E4);
        wr(ADDR_CFG,  32'hAAAA_AA00, 4'b1110, 1'b0);
        wr(ADDR_BAUD, 32'h0000_900D, 4'b0001, 1'b1); // E4 do rx_busy
        wr(ADDR_BAUD, 32'h0000_900D, 4'b0010, 1'b1); // E4 do rx_busy (chỉ sửa byte 1 / div_frac)
        wr(ADDR_BAUD, 32'h5555_0000, 4'b1100, 1'b0); // lane 2..3 -> OK
        wr(ADDR_IER,  32'h0000_0004, 4'hF,    1'b0); // IER -> OK
        rd_chk(ADDR_CFG,  cfg_word(c),                  "D2.03 pha 2: CFG không đổi khi rx_busy=1");
        rd_chk(ADDR_BAUD, {16'h0, BAUD_REG[BAUD_I9600]}, "D2.03 pha 2: BAUD không đổi khi rx_busy=1");
      end
    end
  join

  wait_rx_done(2.0 * fr, "D2.03 pha 2 RX", s);
  rd(ADDR_RXDATA, r);
  check_eq(r, 32'hB3, "D2.03 pha 2: RXDATA vẫn nhận đúng 0xB3 sau khi chặn E4");
  check(s[ST_PARITY_ERR] === 1'b0 && s[ST_FRAME_ERR] === 1'b0, "D2.03 pha 2: không cờ lỗi RX");
endtask
