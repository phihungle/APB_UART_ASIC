`timescale 1ns/1ps
// Gate-level simulation testbench (T01..T20) for standalone apb_uart
module tb_public_20;

    localparam real PCLK_NS = 40.0; // 25 MHz

    reg         pclk;
    reg         presetn;
    reg         psel;
    reg         penable;
    reg         pwrite;
    reg  [11:0] paddr;
    reg  [3:0]  pstrb;
    reg  [31:0] pwdata;
    wire        pready;
    wire        pslverr;
    wire [31:0] prdata;

    reg         loopback_en;
    reg         ext_rx;
    reg         ext_cts_n;
    wire        tx;
    wire        rts_n;
    wire        irq;

    wire        rx_pin    = loopback_en ? tx    : ext_rx;
    wire        cts_n_pin = loopback_en ? rts_n : ext_cts_n;

    apb_uart dut (
        .pclk    (pclk),
        .presetn (presetn),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .paddr   (paddr),
        .pstrb   (pstrb),
        .pwdata  (pwdata),
        .pready  (pready),
        .pslverr (pslverr),
        .prdata  (prdata),
        .rx      (rx_pin),
        .cts_n   (cts_n_pin),
        .tx      (tx),
        .rts_n   (rts_n),
        .irq     (irq)
    );

    initial pclk = 1'b0;
    always #(PCLK_NS / 2.0) pclk = ~pclk;

    integer total_checks = 0;
    integer total_fails  = 0;
    integer cur_fails    = 0;
    integer cur_checks   = 0;
    integer pass_tests   = 0;

    task begin_test(input integer tid, input [767:0] tname);
        begin
            cur_fails  = 0;
            cur_checks = total_checks;
            $display("----------------------------------------------------------------");
            $display("[RUN ] T%02d: %0s", tid, tname);
        end
    endtask

    task end_test(input integer tid);
        integer t_chks;
        begin
            t_chks = total_checks - cur_checks;
            if (cur_fails == 0) begin
                pass_tests = pass_tests + 1;
                $display("[PASS] T%02d (checks=%0d, errors=0)", tid, t_chks);
            end else begin
                $display("[FAIL] T%02d (checks=%0d, errors=%0d)", tid, t_chks, cur_fails);
            end
        end
    endtask

    task chk(input cond, input [767:0] msg);
        begin
            total_checks = total_checks + 1;
            if (cond !== 1'b1) begin
                cur_fails   = cur_fails + 1;
                total_fails = total_fails + 1;
                $display("  [ERROR @ %0t ns] %0s", $time, msg);
            end
        end
    endtask

    // Giao dịch ghi APB4 an toàn cho cả RTL và SDF GLS
    task apb_write(
        input  [11:0] addr,
        input  [31:0] data,
        input  [3:0]  strb,
        output        err_out
    );
        begin
            @(posedge pclk);
            #3.0;
            psel    = 1'b1;
            penable = 1'b0;
            pwrite  = 1'b1;
            paddr   = addr;
            pwdata  = data;
            pstrb   = strb;
            #27.0;
            chk(pslverr === 1'b0, "APB Setup phase must keep pslverr = 0");

            @(posedge pclk);
            #3.0;
            penable = 1'b1;
            #27.0;
            chk(pready === 1'b1, "APB Access phase must keep pready = 1");
            err_out = pslverr;

            @(posedge pclk);
            #3.0;
            psel    = 1'b0;
            penable = 1'b0;
            pwrite  = 1'b0;
            pstrb   = 4'b0000;
        end
    endtask

    // Giao dịch đọc APB4 an toàn cho cả RTL và SDF GLS
    task apb_read(
        input  [11:0] addr,
        output [31:0] data_out,
        output        err_out
    );
        begin
            @(posedge pclk);
            #3.0;
            psel    = 1'b1;
            penable = 1'b0;
            pwrite  = 1'b0;
            paddr   = addr;
            pstrb   = 4'b0000;
            #27.0;
            chk(pslverr === 1'b0, "APB Read Setup phase must keep pslverr = 0");

            @(posedge pclk);
            #3.0;
            penable = 1'b1;
            #27.0;
            chk(pready === 1'b1, "APB Read Access phase must keep pready = 1");
            data_out = prdata;
            err_out  = pslverr;

            @(posedge pclk);
            #3.0;
            psel    = 1'b0;
            penable = 1'b0;
        end
    endtask

    task send_uart_rx(
        input [7:0]   data,
        input integer n_bits,
        input         par_en,
        input         par_even,
        input         bad_par,
        input integer n_stop,
        input [1:0]   stop_pat,
        input real    bit_ns
    );
        integer i;
        reg pbit;
        begin
            pbit = 1'b0;
            for (i = 0; i < n_bits; i = i + 1)
                pbit = pbit ^ data[i];
            if (!par_even) pbit = ~pbit;
            if (bad_par)   pbit = ~pbit;

            ext_rx = 1'b0;
            #(bit_ns);
            for (i = 0; i < n_bits; i = i + 1) begin
                ext_rx = data[i];
                #(bit_ns);
            end
            if (par_en) begin
                ext_rx = pbit;
                #(bit_ns);
            end
            ext_rx = stop_pat[0];
            #(bit_ns);
            if (n_stop == 2) begin
                ext_rx = stop_pat[1];
                #(bit_ns);
            end
            ext_rx = 1'b1;
        end
    endtask

    task hard_reset;
        begin
            presetn     = 1'b0;
            psel        = 1'b0;
            penable     = 1'b0;
            pwrite      = 1'b0;
            paddr       = 12'd0;
            pstrb       = 4'd0;
            pwdata      = 32'd0;
            loopback_en = 1'b0;
            ext_rx      = 1'b1;
            ext_cts_n   = 1'b0;
            repeat (4) @(posedge pclk);
            #10.0;
        end
    endtask

    reg [31:0] rd;
    reg        err;
    integer    db, sb, pe, pt, i;
    reg [7:0]  pat, mask8;
    real       bit_ns;
    integer    baud_tbl [0:10];

    initial begin
        baud_tbl[0]  = 16'h128B; // 2400
        baud_tbl[1]  = 16'h8145; // 4800
        baud_tbl[2]  = 16'hC0A2; // 9600
        baud_tbl[3]  = 16'h6051; // 19200
        baud_tbl[4]  = 16'hB028; // 38400
        baud_tbl[5]  = 16'h201B; // 57600
        baud_tbl[6]  = 16'h900D; // 115200
        baud_tbl[7]  = 16'hD006; // 230400
        baud_tbl[8]  = 16'h6003; // 460800
        baud_tbl[9]  = 16'hB001; // 921600
        baud_tbl[10] = 16'h0001; // 1562500 (Max Baudrate = f_pclk / 16)
        // T01: Reset bất đồng bộ presetn & giá trị mặc định của 7 thanh ghi
        begin_test(1, "Async presetn pin defaults & 7-register reset values");
        hard_reset();
        chk(tx === 1'b1 && rts_n === 1'b1 && irq === 1'b0 && pslverr === 1'b0 && pready === 1'b1,
            "Pins during presetn=0 must match Spec Sec 2");
        @(posedge pclk); #5.0; presetn = 1'b1;
        repeat (3) @(posedge pclk);
        apb_read(12'h000, rd, err); chk(!err && rd === 32'h0000_0000, "TXDATA reset = 0");
        apb_read(12'h004, rd, err); chk(!err && rd === 32'h0000_0000, "RXDATA reset = 0");
        apb_read(12'h008, rd, err); chk(!err && rd === 32'h0000_0000, "CFG reset = 0");
        apb_read(12'h00C, rd, err); chk(!err && rd === 32'h0000_0000, "CTRL reset = 0");
        apb_read(12'h010, rd, err); chk(!err && rd === 32'h0000_0001, "STAT reset = 1 (tx_done=1)");
        apb_read(12'h014, rd, err); chk(!err && rd === 32'h0000_900D, "BAUD reset = 0x900D");
        apb_read(12'h018, rd, err); chk(!err && rd === 32'h0000_0000, "IER reset = 0");
        end_test(1);
        // T02: Quyền RW, mặt nạ rfu = 0 và byte-lane pstrb[3:0]
        begin_test(2, "RW bitmasks, rfu zero-readback, and pstrb byte lanes");
        apb_write(12'h000, 32'hFFFF_FFA5, 4'b1111, err); chk(!err, "Write TXDATA");
        apb_write(12'h000, 32'h0000_003C, 4'b1110, err); chk(!err, "Masked pstrb[0]=0 on TXDATA");
        apb_read (12'h000, rd, err); chk(rd === 32'h0000_00A5, "TXDATA keeps 0xA5 and rfu=0");

        apb_write(12'h008, 32'hFFFF_FFFF, 4'b0001, err); chk(!err, "Write CFG all 1s");
        apb_read (12'h008, rd, err); chk(rd === 32'h0000_007F, "CFG 7 bits & rfu=0");
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); chk(!err, "Restore CFG 8N1");

        apb_write(12'h014, 32'hFFFF_1234, 4'b0001, err); chk(!err, "BAUD byte0 write");
        apb_read (12'h014, rd, err); chk(rd === 32'h0000_9034, "BAUD byte0 only updated");
        apb_write(12'h014, 32'hFFFF_5678, 4'b0010, err); chk(!err, "BAUD byte1 write");
        apb_read (12'h014, rd, err); chk(rd === 32'h0000_5634, "BAUD byte1 only updated");
        apb_write(12'h014, 32'h0000_900D, 4'b1111, err); chk(!err, "Restore BAUD 0x900D");

        apb_write(12'h018, 32'hFFFF_FFFF, 4'b0001, err); chk(!err, "Write IER all 1s");
        apb_read (12'h018, rd, err); chk(rd === 32'h0000_0007, "IER 3 bits & rfu=0");
        apb_write(12'h018, 32'h0000_0000, 4'b0001, err); chk(!err, "Clear IER");
        end_test(2);
        // T03: Lỗi APB E1 - Địa chỉ ngoài bảng & không căn 4 byte
        begin_test(3, "APB pslverr E1: unaligned & out-of-range 12-bit paddr");
        apb_read (12'h001, rd, err); chk(err && rd === 32'd0, "Read unaligned 0x001 -> E1, prdata=0");
        apb_read (12'h002, rd, err); chk(err && rd === 32'd0, "Read unaligned 0x002 -> E1, prdata=0");
        apb_write(12'h006, 32'h12, 4'b1111, err); chk(err, "Write unaligned 0x006 -> E1");
        apb_read (12'h01C, rd, err); chk(err && rd === 32'd0, "Read 0x01C -> E1");
        apb_write(12'h020, 32'h55, 4'b1111, err); chk(err, "Write 0x020 -> E1");
        apb_read (12'h800, rd, err); chk(err && rd === 32'd0, "Read alias 0x800 -> E1");
        end_test(3);
        // T04: Lỗi APB E2 - Ghi vào thanh ghi chỉ đọc (RXDATA, STAT)
        begin_test(4, "APB pslverr E2: writes to RO registers RXDATA & STAT");
        apb_write(12'h004, 32'h0000_00FF, 4'b1111, err); chk(err, "Write RXDATA strb=1111 -> E2");
        apb_write(12'h004, 32'h0000_0000, 4'b0000, err); chk(err, "Write RXDATA strb=0000 -> E2");
        apb_write(12'h010, 32'h0000_0000, 4'b1111, err); chk(err, "Write STAT strb=1111 -> E2");
        apb_write(12'h010, 32'h0000_0000, 4'b0000, err); chk(err, "Write STAT strb=0000 -> E2");
        end_test(4);
        // T05: Lỗi APB E3 - Ghi TXDATA / CTRL.start_tx khi tx_done = 0
        begin_test(5, "APB pslverr E3: write TXDATA or start_tx while tx_done=0");
        ext_cts_n = 1'b1; // Giữ bộ phát ở WAIT_CTS (tx_done = 0)
        apb_write(12'h000, 32'h0000_0042, 4'b0001, err); chk(!err, "Load TXDATA=0x42");
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err); chk(!err, "Start TX -> tx_done=0");
        apb_read (12'h010, rd, err); chk(rd[0] === 1'b0, "Confirm tx_done=0");

        apb_write(12'h000, 32'h0000_0099, 4'b0001, err); chk(err, "Write TXDATA while busy -> E3");
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err); chk(err, "Write start_tx=1 while busy -> E3");
        apb_write(12'h000, 32'h0000_0099, 4'b0000, err); chk(!err, "Write TXDATA strb=0000 -> no E3");
        apb_read (12'h000, rd, err); chk(rd === 32'h0000_0042, "TXDATA still 0x42");
        apb_write(12'h00C, 32'h0000_0100, 4'b0010, err); chk(!err, "Clean up via soft_rst");
        ext_cts_n = 1'b0;
        end_test(5);
        // T06: Lỗi APB E4 - Đổi CFG / BAUD khi tx_done = 0 hoặc rx_busy = 1
        begin_test(6, "APB pslverr E4: write CFG or BAUD while TX busy or RX busy");
        ext_cts_n = 1'b1;
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err); chk(!err, "Enter WAIT_CTS (tx_done=0)");
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); chk(err, "Write CFG while tx_done=0 -> E4");
        apb_write(12'h014, 32'h0000_6003, 4'b1111, err); chk(err, "Write BAUD while tx_done=0 -> E4");
        apb_write(12'h00C, 32'h0000_0100, 4'b0010, err); chk(!err, "soft_rst");
        ext_cts_n = 1'b0;

        // Kích hoạt đang nhận khung (rx_busy = 1, tx_done = 1)
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); // 8N1 @ 115200
        ext_rx = 1'b0;
        #(8680.555 * 1.5); // Đã vào vùng S_DATA -> rx_busy = 1
        apb_read (12'h010, rd, err); chk(rd[3] === 1'b1 && rd[0] === 1'b1, "Confirm rx_busy=1 & tx_done=1");
        apb_write(12'h008, 32'h0000_0000, 4'b0001, err); chk(err, "Write CFG while rx_busy=1 -> E4");
        apb_write(12'h014, 32'h0000_6003, 4'b0001, err); chk(err, "Write BAUD while rx_busy=1 -> E4");
        ext_rx = 1'b1;
        apb_write(12'h00C, 32'h0000_0100, 4'b0010, err); chk(!err, "soft_rst clean up");
        repeat (4) @(posedge pclk);
        end_test(6);
        // T07: Lỗi APB E5 - Ghi BAUD làm div_int[11:0] == 0
        begin_test(7, "APB pslverr E5: full & byte-lane writes zeroing div_int");
        apb_write(12'h014, 32'h0000_9000, 4'b1111, err); chk(err, "Full write div_int=0 -> E5");
        apb_write(12'h014, 32'h0000_0000, 4'b0001, err); chk(err, "Byte0 write zeroing 0x00D -> E5");
        apb_write(12'h014, 32'h0000_9100, 4'b1111, err); chk(!err, "Set BAUD=0x9100");
        apb_write(12'h014, 32'h0000_A0FF, 4'b0010, err); chk(err, "Byte1 write zeroing 0x100 -> E5");
        apb_read (12'h014, rd, err); chk(rd === 32'h0000_9100, "BAUD preserved on E5");
        apb_write(12'h014, 32'h0000_900D, 4'b1111, err); chk(!err, "Restore BAUD 0x900D");
        end_test(7);
        // T08: Quét cả 11 tốc độ Baud (7 bắt buộc + 3 cộng điểm + Max 1562500: 2400..1562500)
        begin_test(8, "All 11 baud rates (2400..1562500 Max Baudrate) loopback TX->RX");
        loopback_en = 1'b1;
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); // 8N1
        apb_write(12'h018, 32'h0000_0002, 4'b0001, err); // rx_done_ie
        for (i = 0; i < 11; i = i + 1) begin
            apb_write(12'h014, baud_tbl[i], 4'b1111, err); chk(!err, "Set BAUD");
            pat = 8'h30 + i[7:0];
            apb_write(12'h000, {24'd0, pat}, 4'b0001, err);
            apb_write(12'h00C, 32'h01, 4'b0001, err);
            begin : w_b8
                integer g;
                g = 0;
                while (irq !== 1'b1 && g < 200000) begin @(posedge pclk); g = g + 1; end
            end
            chk(irq === 1'b1, "RX done IRQ asserted");
            begin : w_t8
                integer gt;
                gt = 0;
                apb_read(12'h010, rd, err);
                while (rd[0] !== 1'b1 && gt < 20000) begin @(posedge pclk); apb_read(12'h010, rd, err); gt = gt + 1; end
            end
            apb_read(12'h004, rd, err);
            chk(rd[7:0] === pat, "Received byte matches at current baud rate");
        end
        end_test(8);
        // T09: Đủ 24 dạng khung (5..8 bit x None/Odd/Even x 1..2 stop) & che bit cao
        begin_test(9, "All 24 UART frame formats & upper-bit masking");
        apb_write(12'h014, 32'h0000_6003, 4'b1111, err); // 460800 baud cho nhanh
        for (db = 0; db < 4; db = db + 1) begin
            for (sb = 0; sb < 2; sb = sb + 1) begin
                for (pe = 0; pe < 2; pe = pe + 1) begin
                    for (pt = 0; pt < (pe ? 2 : 1); pt = pt + 1) begin
                        apb_write(12'h008, {25'd0, 2'b00, pt[0], pe[0], sb[0], db[1:0]}, 4'b0001, err);
                        pat   = 8'hF3 ^ {db[1:0], sb[0], pe[0], pt[0], 3'b010};
                        mask8 = 8'hFF >> (3 - db);
                        apb_write(12'h000, {24'd0, pat}, 4'b0001, err);
                        apb_write(12'h00C, 32'h01, 4'b0001, err);
                        begin : w_f24
                            integer g;
                            g = 0;
                            while (irq !== 1'b1 && g < 6000) begin @(posedge pclk); g = g + 1; end
                        end
                        begin : w_ftx
                            integer gt;
                            gt = 0;
                            apb_read(12'h010, rd, err);
                            while (rd[0] !== 1'b1 && gt < 500) begin @(posedge pclk); apb_read(12'h010, rd, err); gt = gt + 1; end
                        end
                        chk(rd[2] === 1'b0 && rd[6] === 1'b0 && rd[7] === 1'b0, "Zero RX errors");
                        apb_read(12'h004, rd, err);
                        chk(rd === {24'd0, (pat & mask8)}, "Masked RXDATA exact match");
                        apb_read(12'h000, rd, err);
                        chk(rd === {24'd0, pat}, "TXDATA retains unmasked 8-bit value");
                    end
                end
            end
        end
        loopback_en = 1'b0;
        end_test(9);
        // T10: Điều khiển luồng phát cts_n (chờ trước Start, không ngắt giữa khung)
        begin_test(10, "CTS_n flow control: wait before Start & ignore mid-frame rise");
        apb_write(12'h014, 32'h0000_900D, 4'b1111, err); // 115200
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); // 8N1
        bit_ns = 8680.555;
        ext_cts_n = 1'b1;
        apb_write(12'h000, 32'h0000_0055, 4'b0001, err);
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err);
        repeat (400) @(posedge pclk);
        chk(tx === 1'b1, "tx stays 1 while cts_n=1 in WAIT_CTS");
        ext_cts_n = 1'b0;
        wait (tx === 1'b0);
        #(bit_ns * 3.0);
        ext_cts_n = 1'b1; // Kéo cts_n lên 1 giữa khung -> vẫn phải phát hết!
        #(bit_ns * 8.0);
        apb_read(12'h010, rd, err);
        chk(rd[0] === 1'b1 && tx === 1'b1, "Frame completed cleanly despite mid-frame cts_n=1");
        ext_cts_n = 1'b0;
        end_test(10);
        // T11: Điều khiển luồng nhận rts_n
        begin_test(11, "RTS_n flow control transitions on RXDATA full/read & rx_dis");
        chk(rts_n === 1'b0, "rts_n=0 when ready (rx_dis=0, rx_done=0)");
        send_uart_rx(8'hA5, 8, 1'b0, 1'b0, 1'b0, 1, 2'b01, bit_ns);
        repeat (5) @(posedge pclk);
        chk(rts_n === 1'b1, "rts_n=1 immediately when RXDATA holds unread byte");
        apb_read(12'h004, rd, err);
        repeat (3) @(posedge pclk);
        chk(rts_n === 1'b0 && rd[7:0] === 8'hA5, "rts_n returns to 0 after RXDATA read");
        apb_write(12'h008, 32'h0000_0043, 4'b0001, err); // rx_dis = 1
        repeat (3) @(posedge pclk);
        chk(rts_n === 1'b1, "rts_n forced to 1 when CFG.rx_dis=1");
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); // rx_dis = 0
        repeat (3) @(posedge pclk);
        chk(rts_n === 1'b0, "rts_n=0 again when rx_dis=0");
        end_test(11);
        // T12: Lọc xung nhiễu thấp < 0.4 bit trên rx & nhận ngay khung thật kế tiếp
        begin_test(12, "Start-bit glitch filter (< 0.4 bit) & immediate valid frame");
        ext_rx = 1'b0; #(bit_ns * 0.10); ext_rx = 1'b1; #(200.0);
        ext_rx = 1'b0; #(bit_ns * 0.25); ext_rx = 1'b1; #(200.0);
        ext_rx = 1'b0; #(bit_ns * 0.36); ext_rx = 1'b1; #(200.0);
        apb_read(12'h010, rd, err);
        chk(rd[1] === 1'b0 && rd[3] === 1'b0, "Pulses < 0.4 bit do not trigger rx_busy or rx_done");
        send_uart_rx(8'hC9, 8, 1'b0, 1'b0, 1'b0, 1, 2'b01, bit_ns);
        repeat (6) @(posedge pclk);
        apb_read(12'h004, rd, err);
        chk(rd[7:0] === 8'hC9, "Immediate valid frame 0xC9 captured cleanly after glitches");
        end_test(12);
        // T13: Dung sai lệch tốc độ ±2.0% (bắt buộc) & ±3.5% (cộng điểm F4)
        //      với chuỗi 6 khung 8E2 (n=12) nối đuôi liên tiếp không nghỉ
        begin_test(13, "Baud mismatch ±2.0% & ±3.5% on 6x back-to-back 8E2 bursts");
        apb_write(12'h008, 32'h0000_001F, 4'b0001, err); // 8E2 (12 bits)
        apb_write(12'h018, 32'h0000_0002, 4'b0001, err); // rx_done_ie
        fork
            begin : tx_fast_burst
                integer k;
                for (k = 0; k < 6; k = k + 1)
                    send_uart_rx(8'h40 + k[7:0], 8, 1'b1, 1'b1, 1'b0, 2, 2'b11, bit_ns / 1.035);
            end
            begin : rx_fast_burst
                integer k;
                for (k = 0; k < 6; k = k + 1) begin
                    wait (irq === 1'b1);
                    apb_read(12'h010, rd, err);
                    chk(rd[2] === 1'b0 && rd[6] === 1'b0 && rd[7] === 1'b0, "+3.5% burst zero errors");
                    apb_read(12'h004, rd, err);
                    chk(rd[7:0] === (8'h40 + k[7:0]), "+3.5% 6-frame back-to-back byte match");
                    wait (irq === 1'b0);
                end
            end
        join
        #(bit_ns);
        fork
            begin : tx_slow_burst
                integer k;
                for (k = 0; k < 6; k = k + 1)
                    send_uart_rx(8'h80 + k[7:0], 8, 1'b1, 1'b1, 1'b0, 2, 2'b11, bit_ns / 0.965);
            end
            begin : rx_slow_burst
                integer k;
                for (k = 0; k < 6; k = k + 1) begin
                    wait (irq === 1'b1);
                    apb_read(12'h010, rd, err);
                    chk(rd[2] === 1'b0 && rd[6] === 1'b0 && rd[7] === 1'b0, "-3.5% burst zero errors");
                    apb_read(12'h004, rd, err);
                    chk(rd[7:0] === (8'h80 + k[7:0]), "-3.5% 6-frame back-to-back byte match");
                    wait (irq === 1'b0);
                end
            end
        join
        end_test(13);
        // T14: Phát hiện và xoá cờ parity_err (cả chẵn & lẻ)
        begin_test(14, "Parity error detection (Even & Odd) and clear on RXDATA read");
        apb_write(12'h008, 32'h0000_001B, 4'b0001, err); // 8E1
        send_uart_rx(8'h37, 8, 1'b1, 1'b1, 1'b1, 1, 2'b01, bit_ns);
        repeat (6) @(posedge pclk);
        apb_read(12'h010, rd, err); chk(rd[2] === 1'b1 && rd[6] === 1'b0, "Even parity_err=1");
        apb_read(12'h004, rd, err); chk(rd[7:0] === 8'h37, "Corrupted parity byte still readable");
        apb_read(12'h010, rd, err); chk(rd[2] === 1'b0, "parity_err cleared after RXDATA read");

        apb_write(12'h008, 32'h0000_000B, 4'b0001, err); // 8O1
        send_uart_rx(8'h6E, 8, 1'b1, 1'b0, 1'b1, 1, 2'b01, bit_ns);
        repeat (6) @(posedge pclk);
        apb_read(12'h010, rd, err); chk(rd[2] === 1'b1, "Odd parity_err=1");
        apb_read(12'h004, rd, err);
        end_test(14);
        // T15: Phát hiện frame_err (cả Stop 1, Stop 2 và xung Break dài không gây overrun giả)
        begin_test(15, "Framing error on Stop1, Stop2, and Break without false overrun");
        apb_write(12'h008, 32'h0000_0007, 4'b0001, err); // 8N2
        // Stop1 = 0, Stop2 = 1
        send_uart_rx(8'h12, 8, 1'b0, 1'b0, 1'b0, 2, 2'b10, bit_ns);
        repeat (6) @(posedge pclk);
        apb_read(12'h010, rd, err); chk(rd[6] === 1'b1 && rd[7] === 1'b0, "Stop1=0 sets frame_err=1");
        apb_read(12'h004, rd, err);

        // Stop1 = 1, Stop2 = 0
        send_uart_rx(8'h34, 8, 1'b0, 1'b0, 1'b0, 2, 2'b01, bit_ns);
        #(bit_ns);
        apb_read(12'h010, rd, err); chk(rd[6] === 1'b1 && rd[7] === 1'b0, "Stop2=0 sets frame_err=1");
        apb_read(12'h004, rd, err);

        // Xung Break: giữ ext_rx = 0 suốt 30 bit liên tục -> chỉ nhận 1 khung 0x00 + frame_err=1, overrun == 0
        ext_rx = 1'b0;
        #(bit_ns * 30.0);
        ext_rx = 1'b1;
        #(bit_ns * 2.0);
        apb_read(12'h010, rd, err);
        chk(rd[1] === 1'b1 && rd[6] === 1'b1 && rd[7] === 1'b0, "Long Break sets frame_err=1 WITHOUT false overrun");
        apb_read(12'h004, rd, err);
        chk(rd[7:0] === 8'h00, "Break data = 0x00");
        end_test(15);
        // T16: Cờ overrun bảo toàn ký tự cũ & cờ lỗi cũ
        begin_test(16, "Overrun preserves first unread RXDATA and its error flags");
        apb_write(12'h008, 32'h0000_001B, 4'b0001, err); // 8E1
        send_uart_rx(8'hB4, 8, 1'b1, 1'b1, 1'b1, 1, 2'b01, bit_ns); // Ký tự 1: 0xB4 có parity_err=1
        repeat (6) @(posedge pclk);
        send_uart_rx(8'hEE, 8, 1'b1, 1'b1, 1'b0, 1, 2'b00, bit_ns); // Ký tự 2: 0xEE có frame_err=1 (bị bỏ)
        #(bit_ns);
        apb_read(12'h010, rd, err);
        chk(rd[7] === 1'b1 && rd[2] === 1'b1 && rd[6] === 1'b0,
            "Overrun=1 while preserving byte1 parity_err=1, frame_err=0");
        apb_read(12'h004, rd, err);
        chk(rd[7:0] === 8'hB4, "RXDATA preserved first unread byte 0xB4");
        apb_read(12'h010, rd, err);
        chk(rd[7:0] === 8'h01, "All 4 RX flags cleared after single RXDATA read");
        end_test(16);
        // T17: Tắt bộ phát / bộ thu (CFG.tx_dis, CFG.rx_dis) & phản chiếu STAT[5:4]
        begin_test(17, "CFG.tx_dis & CFG.rx_dis functional disable and STAT[5:4] mirror");
        apb_write(12'h008, 32'h0000_0063, 4'b0001, err); // tx_dis=1, rx_dis=1
        apb_read (12'h010, rd, err); chk(rd[5:4] === 2'b11, "STAT[5:4] mirrors rx_dis/tx_dis");
        apb_write(12'h000, 32'h0000_0077, 4'b0001, err);
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err); chk(!err, "start_tx while tx_dis=1 gives no pslverr");
        repeat (100) @(posedge pclk);
        apb_read (12'h010, rd, err); chk(rd[0] === 1'b1 && tx === 1'b1, "TX stays idle when tx_dis=1");
        send_uart_rx(8'h55, 8, 1'b0, 1'b0, 1'b0, 1, 2'b01, bit_ns);
        apb_read (12'h010, rd, err); chk(rd[1] === 1'b0, "RX ignores incoming frame when rx_dis=1");
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err); // Bật lại 8N1
        end_test(17);
        // T18: Bộ điều khiển ngắt IER & trễ <= 2 chu kỳ pclk trên chân irq
        begin_test(18, "IER mask combinations & <= 2 pclk latency on registered irq");
        apb_write(12'h018, 32'h0000_0001, 4'b0001, err); // tx_done_ie = 1 (tx_done đang = 1)
        #12.0; // Chờ lan truyền qua đệm chân ra trong SDF GLS (tổng 15 ns < 0.5 chu kỳ pclk)
        chk(irq === 1'b1, "irq=1 within <=2 pclk when tx_done_ie=1 & tx_done=1");
        apb_write(12'h018, 32'h0000_0004, 4'b0001, err); // Chỉ bật err_ie = 1
        #12.0;
        chk(irq === 1'b0, "irq=0 when no error flags set");
        send_uart_rx(8'h99, 8, 1'b0, 1'b0, 1'b0, 1, 2'b00, bit_ns); // frame_err=1
        #(bit_ns);
        chk(irq === 1'b1, "err_ie triggers irq=1 on frame_err even with rx_done_ie=0");
        apb_read(12'h004, rd, err);
        #12.0;
        chk(irq === 1'b0, "irq drops to 0 right after RXDATA read");
        end_test(18);
        // T19: Reset mềm CTRL.soft_rst (huỷ khung giữa chừng, ưu tiên hơn start_tx, ko pslverr)
        begin_test(19, "CTRL.soft_rst mid-frame abort, priority over start_tx, <=2 pclk");
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err);
        apb_write(12'h018, 32'h0000_0007, 4'b0001, err);
        apb_write(12'h000, 32'h0000_0000, 4'b0001, err);
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err);
        ext_rx = 1'b0;
        #(bit_ns * 2.0);
        chk(tx === 1'b0, "TX actively driving 0 mid-frame");
        // Ghi đồng thời soft_rst=1 và start_tx=1 khi tx_done=0
        apb_write(12'h00C, 32'h0000_0101, 4'b1111, err);
        #12.0; // Tổng 15 ns sau sườn lên Access (< 0.5 chu kỳ pclk): kịp qua đệm I/O trong SDF GLS
        chk(!err && tx === 1'b1 && rts_n === 1'b1 && irq === 1'b0,
            "soft_rst+start_tx gives pslverr=0 and resets pins immediately");
        ext_rx = 1'b1;
        // Ngay từ chu kỳ kế tiếp đã nhận giao dịch APB bình thường
        apb_read(12'h014, rd, err); chk(!err && rd === 32'h0000_900D, "BAUD restored to 0x900D");
        apb_read(12'h008, rd, err); chk(!err && rd === 32'h0000_0000, "CFG restored to 0");
        apb_read(12'h018, rd, err); chk(!err && rd === 32'h0000_0000, "IER restored to 0");
        end_test(19);
        // T20: Căng tải: biên L=4096 (0xFFFF) -> giảm động về 0xB001 & APB sát nhau
        begin_test(20, "Boundary BAUD=0xFFFF (L=4096) dynamic downshift to 921600 without stall");
        loopback_en = 1'b0;
        ext_rx = 1'b1;
        apb_write(12'h008, 32'h0000_0003, 4'b0001, err);
        apb_write(12'h014, 32'h0000_FFFF, 4'b1111, err); chk(!err, "Set max BAUD=0xFFFF (div_int=4095, frac=15)");
        // Kéo ext_rx=0 để đánh thức baud_gen (rx_active=1 -> baud_en=1) mà vẫn giữ rx_busy=0 trong S_START (< 7 tick)
        ext_rx = 1'b0;
        // Chờ 8700 pclk: Tick 0 (acc=0+15=15, L=4095), Tick 1 (acc=15+15=30, carry=1 -> L=4096), và cnt đếm tới ~515 >> 2
        repeat (8700) @(posedge pclk);
        // Giảm đột ngột về 921600 (0xB001 -> div_int=1) ngay khi baud_gen đang chạy dở ở cnt~515
        apb_write(12'h014, 32'h0000_B001, 4'b1111, err); chk(!err, "Downshift BAUD to 0xB001");
        // Nhả ext_rx=1 để S_START hủy glitch sạch về S_IDLE rồi bật loopback phát 0xE7
        ext_rx = 1'b1;
        repeat (10) @(posedge pclk);
        loopback_en = 1'b1;
        apb_write(12'h018, 32'h0000_0002, 4'b0001, err);
        apb_write(12'h000, 32'h0000_00E7, 4'b0001, err);
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err);
        begin : w_t20
            integer g;
            g = 0;
            // Ở 921600 baud, 10 bit chỉ mất 270 chu kỳ pclk (nếu bị kẹt cnt==len sẽ mất > 4000 chu kỳ)
            while (irq !== 1'b1 && g < 600) begin @(posedge pclk); g = g + 1; end
        end
        chk(irq === 1'b1, "No counter wraparound stall (< 600 pclk for full 921600 frame)");
        repeat (30) @(posedge pclk);
        apb_read(12'h004, rd, err);
        chk(rd[7:0] === 8'hE7, "Fast 921600 byte 0xE7 received cleanly");

        // Giảm động tiếp về Max Baudrate 1,562,500 (0x0001 -> div_int=1, div_frac=0, 16 pclk/bit)
        apb_write(12'h014, 32'h0000_0001, 4'b1111, err); chk(!err, "Set Max BAUD=0x0001 (1,562,500)");
        apb_write(12'h000, 32'h0000_00A5, 4'b0001, err);
        apb_write(12'h00C, 32'h0000_0001, 4'b0001, err);
        begin : w_t20_max
            integer gm;
            gm = 0;
            while (irq !== 1'b1 && gm < 400) begin @(posedge pclk); gm = gm + 1; end
        end
        chk(irq === 1'b1, "Max Baudrate 1,562,500 frame completed in < 400 pclk");
        repeat (20) @(posedge pclk);
        apb_read(12'h004, rd, err);
        chk(rd[7:0] === 8'hA5, "Max Baudrate 1,562,500 byte 0xA5 received cleanly");
        end_test(20);

        $display("================================================================");
        if (total_fails == 0 && pass_tests == 20)
            $display("=== [PASS] GLS_SUITE_T01_T20 (tb_gls_sky130.sv, top=apb_uart): 20/20 PASSED (%0d checks, 0 errors)! ===", total_checks);
        else
            $display("=== [FAIL] GLS_SUITE_T01_T20 (tb_gls_sky130.sv, top=apb_uart): %0d/20 PASSED (%0d checks, %0d failed)! ===", pass_tests, total_checks, total_fails);
        $display("================================================================");
        $finish;
    end

endmodule
