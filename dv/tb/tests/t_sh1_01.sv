// SH1.01: Mid-access async reset on E1/E2, extended penable cycles, and 500 random APB transfers
task automatic t_sh1_01();
  logic [31:0] d;
  set_watchdog(10_000_000.0);
  tb_start();

  // (1) Kéo presetn = 0 ngay khi psel = penable = 1 trên địa chỉ lỗi E1 (0x020)
  @(vapb.cb);
  vapb.cb.psel    <= 1'b1;
  vapb.cb.penable <= 1'b0;
  vapb.cb.pwrite  <= 1'b1;
  vapb.cb.paddr   <= 12'h020;
  vapb.cb.pstrb   <= 4'hF;
  vapb.cb.pwdata  <= 32'hDEAD_BEEF;
  @(vapb.cb);
  vapb.cb.penable <= 1'b1;
  #5;
  check(vapb.pslverr === 1'b1, "SH1.01: pslverr = 1 trong pha Access E1 trước khi kéo presetn=0");
  apb.assert_reset(); // kéo presetn = 0 trong khi psel = penable = 1 vẫn đang giữ
  #1;
  check(vapb.pslverr === 1'b0, "SH1.01: pslverr phải về 0 ngay khi presetn=0 dù psel=penable=1");
  @(vapb.cb);
  vapb.cb.psel    <= 1'b0;
  vapb.cb.penable <= 1'b0;
  apb.release_reset();
  rm.reset();

  // (2) Kiểm penable_extra = 1 (test A.05 trong apb_master.sv)
  apb.penable_extra = 1;
  wr(ADDR_TXDATA, 32'h5A);
  rd_chk(ADDR_TXDATA, 32'h5A, "SH1.01 penable_extra TXDATA");
  wr(12'h020, 32'h1234, 4'hF, 1'b1);
  check(apb.n_extra_err >= 1, "SH1.01 penable_extra ghi nhận pslverr ở chu kỳ giữ thêm");
  apb.penable_extra = 0;

  // (3) 500 giao dịch ngẫu nhiên qua mọi chế độ idle_mode và setup_cycles
  for (int sc = 1; sc <= 3; sc++) begin
    apb.setup_cycles = sc;
    for (int im = 0; im <= 2; im++) begin
      apb.idle_mode = im;
      random_xfers(55, $sformatf("SH1.01 sc=%0d im=%0d", sc, im));
    end
  end
  apb.setup_cycles = 1;
  apb.idle_mode    = 0;
  rd(ADDR_STAT, d);
endtask
