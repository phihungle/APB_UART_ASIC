// D2.02: E3 byte-lane sensitivity and CTRL.soft_rst override priority while TX busy
task automatic t_d2_02();
  frame_cfg_t c = mk_cfg(8);
  real b = bit_ns(BAUD_RATE[BAUD_I9600]);
  real fr = frame_ns(c, b);
  logic [31:0] s;
  set_watchdog(20_000_000.0);
  tb_start();

  uart_setup(c, BAUD_I9600);
  tx_char(8'h6A);
  rd_stat(s);
  check(s[ST_TX_DONE] === 1'b0, "D2.02: tx_done = 0 sau start_tx");

  // (1) Ghi TXDATA pstrb[0]=1 -> E3, giá trị giữ nguyên
  wr(ADDR_TXDATA, 32'h0000_0099, 4'b0001, 1'b1);
  cov.sample_err(E3);
  rd_chk(ADDR_TXDATA, 32'h6A, "D2.02: TXDATA không đổi sau E3");
  // Đọc TXDATA lúc tx_done=0 với pstrb=4'h0 chuẩn AMBA APB4 -> đọc không báo E3
  begin
    logic [31:0] rtmp;
    apb.read(ADDR_TXDATA, rtmp, 1'b0, 4'h0);
    check_eq(rtmp, 32'h6A, "D2.02: đọc TXDATA lúc tx_done=0 với pstrb=0 không báo E3");
  end

  // (2) Ghi TXDATA pstrb[0]=0 -> không lỗi
  wr(ADDR_TXDATA, 32'hDEAD_BE99, 4'b1110, 1'b0);
  rd_chk(ADDR_TXDATA, 32'h6A, "D2.02: TXDATA giữ nguyên khi pstrb=1110");

  // (3) Ghi CTRL = 0x0101 nhưng pstrb = 4'b0001 (che lane 1 soft_rst) -> chỉ còn start_tx -> phải báo E3
  wr(ADDR_CTRL, CTRL_SOFT_RST | CTRL_START_TX, 4'b0001, 1'b1);

  // (4) Ghi CTRL = 0x0101 với pstrb = 4'hF -> soft_rst ưu tiên, KHÔNG báo E3
  wr(ADDR_CTRL, CTRL_SOFT_RST | CTRL_START_TX, 4'hF, 1'b0);
  apb.idle(2);
  rm.reset();

  rd_chk(ADDR_STAT,   STAT_RESET, "D2.02: STAT về reset sau soft_rst+start_tx");
  rd_chk(ADDR_BAUD,   BAUD_RESET, "D2.02: BAUD về reset sau soft_rst+start_tx");
  rd_chk(ADDR_TXDATA, 32'h0,      "D2.02: TXDATA về 0 sau soft_rst+start_tx");
  #1;
  check(vuart.tx === 1'b1, "D2.02: tx = 1 sau soft_rst");

  #(2.0 * fr);
  urx.flush();
  // Kiểm tra phát lại bình thường
  uart_setup(c, BAUD_I115200);
  tx_and_check(8'h55, c, bit_ns(BAUD_RATE[BAUD_I115200]), "D2.02 khung sau phục hồi");
endtask
