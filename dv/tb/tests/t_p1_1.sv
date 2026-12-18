// P1.1: Output pin states during and immediately after asynchronous reset
task automatic t_p1_1();
  set_watchdog(100_000.0);
  apb.assert_reset();
  #1;   // bỏ sườn X→0 của pclk tại 0 ns: reset không đồng bộ chưa chắc đã lan tới flip-flop trong cùng bước thời gian
  for (int i = 0; i < 5; i++) begin
    @(negedge vapb.pclk);
    check(vuart.tx    === 1'b1, $sformatf("trong reset chu kỳ %0d: tx = %b",    i, vuart.tx));
    check(vuart.rts_n === 1'b1, $sformatf("trong reset chu kỳ %0d: rts_n = %b", i, vuart.rts_n));
    check(vuart.irq   === 1'b0, $sformatf("trong reset chu kỳ %0d: irq = %b",   i, vuart.irq));
    check(vapb.pslverr === 1'b0, $sformatf("trong reset chu kỳ %0d: pslverr = %b", i, vapb.pslverr));
    check(vapb.pready  === 1'b1, $sformatf("trong reset chu kỳ %0d: pready = %b",  i, vapb.pready));
  end
  apb.release_reset();
  for (int i = 0; i < 5; i++) begin
    @(negedge vapb.pclk);
    check(vuart.tx    === 1'b1, $sformatf("sau reset chu kỳ %0d: tx = %b",    i, vuart.tx));
    check(vuart.irq   === 1'b0, $sformatf("sau reset chu kỳ %0d: irq = %b",   i, vuart.irq));
    check(vapb.pslverr === 1'b0, $sformatf("sau reset chu kỳ %0d: pslverr = %b", i, vapb.pslverr));
    check(vapb.pready  === 1'b1, $sformatf("sau reset chu kỳ %0d: pready = %b",  i, vapb.pready));
    if (i >= 1)
      check(vuart.rts_n === 1'b0, $sformatf("sau reset chu kỳ %0d: rts_n = %b (rx_dis = 0, rx_done = 0)", i, vuart.rts_n));
  end
endtask
