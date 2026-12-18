// B1.01: High-speed TX/RX verification at 230400, 460800, and 921600 bps
task automatic t_b1_01();
  frame_cfg_t cfgs [3] = '{mk_cfg(8, 0, 0, 0), mk_cfg(8, 1, 1, 1), mk_cfg(5, 0, 1, 0)};
  logic [7:0] pats [3] = '{8'h55, 8'hA3, 8'h15};
  set_watchdog(30_000_000.0);
  tb_start();

  for (int bi = BAUD_MAND; bi < BAUD_N; bi++) begin
    real b = bit_ns(BAUD_RATE[bi]);
    foreach (cfgs[i]) begin
      rx_frame_t f;
      bit ok;
      real fr = real'(frame_bits(cfgs[i])) * b;
      string htag = $sformatf("B1.01 TX<0.5%% %0d %s", BAUD_RATE[bi], cfg_str(cfgs[i]));

      uart_setup(cfgs[i], bi);
      tx_and_check(pats[i], cfgs[i], b, $sformatf("B1.01 TX %0d %s", BAUD_RATE[bi], cfg_str(cfgs[i])));

      // Kiểm tra tường minh cận chặt độ lệch tốc độ bit < 0.5% (+ lượng tử hoá 1 pclk) trên khung thu trực tiếp
      tx_char(~pats[i]);
      wait_tx_done(3.0 * fr + 10_000.0, htag);
      get_frame(2.0 * fr, htag, ok, f);
      if (ok) begin
        real dev    = (f.bit_avg - b) / b;
        real tol_hi = 0.005 + ((f.k_last > 0) ? T_PCLK_NS / (real'(f.k_last) * b) : 0.0);
        check_frame(f, ~pats[i], cfgs[i], b, htag);
        check(f.k_last > 0 && dev >= -tol_hi && dev <= tol_hi,
              $sformatf("%s: độ rộng bit trung bình %.2f ns, danh định %.2f ns, lệch %.4f %% (k=%0d, ngưỡng chặt %.4f %%)",
                        htag, f.bit_avg, b, 100.0 * dev, f.k_last, 100.0 * tol_hi));
      end

      rx_burst(cfgs[i], b, 3, $sformatf("B1.01 RX %0d %s", BAUD_RATE[bi], cfg_str(cfgs[i])));
      cov.sample_frame(cfgs[i], bi);
    end
  end
endtask
