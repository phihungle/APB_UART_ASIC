# HỒ SƠ TESTPLAN, TESTBENCH & KẾT QUẢ KIỂM CHỨNG (PHẦN D1, D2 & BÁO CÁO E4–E5)

**Học phần:** Thiết kế Vi mạch số (ET4030) — ĐHBK Hà Nội  
**Khối kiểm chứng:** `apb_uart` (16 cổng chuẩn, Đặc tả 1.2, `pclk = 25 MHz` / `T = 40 ns`)  
**Thư mục testbench:** [`dv/`](../dv/) (kế thừa nguyên khung chính thức `public-tests` bản `2026-11-20`, mở rộng **24 bài test đội `D1.01..D7.02`**, **2 bài cộng điểm `B1.01..B1.02`**, **11 bài bộ kiểm tra góc biên đối kháng `SH1.01..SH7.01`**, **7 SVA bổ sung (tổng 16 SVA)** — `0` đường dẫn phân cấp `dut.` / `tb_top.dut.`)  
**Môi trường thực thi:** `Siemens Questa Sim-64 2024.1` (`2024.02`, tích hợp khoá giải mã `SIEMENS-VERIF-SIM-RSA-2`), ngày chạy **`18/12/2026`**.

---

## 1. Bảng Yêu Cầu Kiểm Được Tách Từ Đặc Tả 1.2 (Bước 1 — 62 Yêu Cầu)

Mọi yêu cầu bắt buộc ở các mục `2, 4, 5, 6, 7` được tách thành điều kiện kiểm hộp đen qua đúng **16 cổng ngoài** của `apb_uart` và truy vết trực tiếp sang mã test tương ứng:

| Mã YC | Mục Spec | Yêu cầu bắt buộc | Kích thích | Quan sát ở cổng | Kỳ vọng | Mã Test |
| :---: | :---: | :--- | :--- | :--- | :--- | :---: |
| R01 | 2 | Giá trị cổng ra trong reset `presetn=0` | Giữ `presetn=0` 5 chu kỳ | `tx, rts_n, irq, pslverr, pready` | `tx=1, rts_n=1, irq=0, pslverr=0, pready=1` | `P1.1, D1.01` |
| R02 | 2, SI-09 | `rts_n` sau nhả reset | Thả `presetn=1`, mẫu từ chu kỳ 2 | `rts_n` | `rts_n=1` tới sườn lên đầu, về `0` từ chu kỳ 2 | `P1.1, P5.2` |
| R03 | 2 | Reset bất đồng bộ giữa lúc hoạt động | Kéo `presetn=0` khi đang TX & có cờ/IRQ | 5 cổng ra + 7 thanh ghi sau nhả | Cổng ra về mức reset; toàn bộ thanh ghi về reset | `D1.01` |
| | 2, 5.1 | `pready` luôn bằng `1` (0 wait-state) | Mọi chu kỳ kể cả trong reset | `pready` | `pready === 1'b1` mọi chu kỳ (`ap_pready_const`) | `All (SVA)` |
| R05 | 4.1 | Giá trị reset `TXDATA` (`0x000`) | Đọc `0x000` sau reset | `prdata, pslverr` | `0x0000_0000`, `pslverr=0` | `P1.2, D1.01` |
| R06 | 4.1 | Giá trị reset `RXDATA` (`0x004`) | Đọc `0x004` sau reset | `prdata, pslverr` | `0x0000_0000`, `pslverr=0` | `P1.2, D1.01` |
| R07 | 4.2 | Giá trị reset `CFG` (`0x008`) | Đọc `0x008` sau reset | `prdata, pslverr` | `0x0000_0000`, `pslverr=0` | `P1.2, D1.01` |
| R08 | 4.4 | Giá trị reset `CTRL` (`0x00C`) | Đọc `0x00C` sau reset | `prdata, pslverr` | `0x0000_0000`, `pslverr=0` | `P1.2, D1.01` |
| R09 | 4.5 | Giá trị reset `STAT` (`0x010`) | Đọc `0x010` sau reset | `prdata, pslverr` | `0x0000_0001` (`tx_done=1`), `pslverr=0` | `P1.2, D1.01` |
| R10 | 4.3 | Giá trị reset `BAUD` (`0x014`) | Đọc `0x014` sau reset | `prdata, pslverr` | `0x0000_900D` (`115200 @ 25 MHz`), `pslverr=0` | `P1.2, D1.01` |
| R11 | 4.6 | Giá trị reset `IER` (`0x018`) | Đọc `0x018` sau reset | `prdata, pslverr` | `0x0000_0000`, `pslverr=0` | `P1.2, D1.01` |
| R12 | 4.1–4.6 | Bit dự phòng `rfu` đọc trả `0`, ghi bỏ qua | Ghi `0xFFFF_FFFF` vào `TXDATA, CFG, BAUD, IER` | `prdata` | Chỉ bit hợp lệ đổi, bit `rfu` đọc `0` (`ap_rfu_zero`) | `P1.3, D1.02` |
| R13 | 4.4 | Đọc `CTRL` luôn trả `0` | Đọc `0x00C` cả sau `start_tx` / `soft_rst` | `prdata, pslverr` | `0x0000_0000`, `pslverr=0` (`ap_ctrl_reads_zero`) | `P1.2, D1.02` |
| R14 | 4.5 | `STAT[4]` và `STAT[5]` phản chiếu `CFG.tx_dis`, `CFG.rx_dis` | Ghi 4 tổ hợp `{rx_dis, tx_dis}` vào `CFG` | Đọc `STAT[5:4]` | Khớp chính xác `CFG[6:5]` | `D1.02` |
| R15 | 4.5 | Đọc `STAT` không làm thay đổi bất kỳ cờ nào | Đọc `STAT` 2 lần liên tiếp khi có cờ lỗi | `prdata` 2 lần | Giá trị 2 lần giống hệt nhau | `D4.05` |
| R16 | 4.5 | Đọc `RXDATA` xoá `rx_done, parity_err, frame_err, overrun` từ chu kỳ sau | Đọc `RXDATA` rồi đọc `STAT` liền kề | `STAT[7,6,2,1]` | Cả 4 cờ bằng `0` | `P4.5, D4.05` |
| R17 | 5.1 | Ghi theo byte lane `pstrb[3:0]` | Ghi đủ 16 mặt nạ `pstrb` vào 4 thanh ghi RW | Đọc lại thanh ghi | Chỉ lane có `pstrb[i]=1` thay đổi | `P1.3, D1.02` |
| R18 | 5.1 | `pstrb=0000` vào thanh ghi RW/CTRL không đổi & không lỗi | Ghi `0xFFFF_FFFF` với `pstrb=4'b0000` | `pslverr`, đọc lại thanh ghi | `pslverr=0`, thanh ghi không đổi | `P1.3, D1.02` |
| R19 | 5.1 | `CTRL` tuân thủ `pstrb[0]` (start_tx) và `pstrb[1]` (soft_rst) | Ghi `CTRL=1` với `pstrb[0]=0`; `CTRL=0x100` với `pstrb[1]=0` | `STAT`, `tx`, thanh ghi | Không phát khung, không reset mềm | `D1.02, P2.2` |
| R20 | 5.1 | Giao dịch APB4 nối đuôi `0` idle, `1` idle, random idle | Chạy `random_xfers` ở `idle_mode=0,1,2` | `prdata, pslverr` | Khớp `RegModel` 100% | `D1.03` |
| R21 | 5.1 | Pha Setup kéo dài (`setup_cycles=2`) không kích ghi/xoá sớm | Đọc `RXDATA` & `random_xfers` với `setup_cycles=2` | `prdata`, `STAT` | Dữ liệu đúng, cờ chỉ xoá sau pha Access | `D1.03` |
| R22 | 5.2 | `pslverr` chỉ bật ở pha truy cập (`psel && penable`) | Mọi giao dịch hợp lệ và lỗi | `pslverr` | `ap_pslverr_only_access` không vi phạm | `All (SVA)` |
| R23 | 5.2 E1 | Địa chỉ ngoài `{0x000..0x018}` (đủ 12-bit `paddr[11:5]`) | Đọc/ghi `0x01C..0xFFC` & quét vét cạn `7 offset × 7 bit cao paddr[11:5] = 49` địa chỉ alias (gồm `0x400`) | `pslverr, prdata`, thanh ghi | `pslverr=1`, đọc trả `0`, thanh ghi không đổi | `P2.1, D2.01` |
| R24 | 5.2 E1 | Địa chỉ không căn 4 byte (`paddr[1:0] != 0`) | Đọc/ghi `0x001, 0x002, 0x003, 0x006...` | `pslverr, prdata`, thanh ghi | `pslverr=1`, đọc trả `0`, thanh ghi không đổi | `P2.1, D2.01` |
| R25 | 5.2 E1, SI-20 | E1 báo lỗi bất kể `pstrb` (kể cả `0000`) | Ghi địa chỉ sai với `pstrb=4'b0000` | `pslverr` | `pslverr=1` | `D2.01` |
| R26 | 5.2 E2, SI-20 | Ghi vào `RXDATA`/`STAT` báo E2 (kể cả `pstrb=0000`), không xoá cờ | Ghi `0x004` & `0x010` khi `rx_done=1` | `pslverr`, `STAT.rx_done`, `RXDATA` | `pslverr=1`, giữ nguyên `RXDATA` và `rx_done=1` | `D2.01` |
| R27 | 5.2 E3 | Ghi `TXDATA` (`pstrb[0]=1`) khi `tx_done=0` báo E3, không đổi `TXDATA` | Ghi `TXDATA` giữa khung đang phát | `pslverr`, đọc `TXDATA` | `pslverr=1`, `TXDATA` giữ giá trị cũ | `P2.2, D2.02` |
| R28 | 5.2 E3, SI-04 | Ghi `TXDATA` với `pstrb[0]=0` khi `tx_done=0` không lỗi | Ghi `TXDATA` với `pstrb=4'b1110` | `pslverr` | `pslverr=0`, `TXDATA` giữ nguyên | `D2.02` |
| R29 | 5.2 E3 | Ghi `CTRL.start_tx=1` (`pstrb[0]=1`, không `soft_rst`) khi `tx_done=0` báo E3 | Ghi `CTRL=1` và `CTRL=0x0101` (`pstrb=0001`) | `pslverr`, `tx` | `pslverr=1`, không phát thêm khung | `P2.2, D2.02` |
| R30 | 5.2 E3, SI-01 | Ghi đồng thời `start_tx=1` & `soft_rst=1` (`pstrb=F`) khi `tx_done=0` | Ghi `CTRL=0x0101, pstrb=4'hF` lúc bận TX | `pslverr`, `STAT`, `tx` | `pslverr=0`, `soft_rst` ưu tiên huỷ khung | `D2.02` |
| R31 | 5.2 E4 | Ghi `CFG` (`pstrb[0]=1`) hoặc `BAUD` (`pstrb[1:0]!=0`) khi `tx_done=0` báo E4 | Ghi `CFG`/`BAUD` khi đang phát | `pslverr`, đọc `CFG`/`BAUD` | `pslverr=1`, `CFG`/`BAUD` giữ nguyên | `D2.03` |
| R32 | 5.2 E4 | Ghi `CFG`/`BAUD` khi `rx_busy=1` (dù `tx_done=1`) báo E4 | Chờ `rx_busy=1` giữa khung RX rồi ghi `CFG`/`BAUD` | `pslverr`, đọc `CFG`/`BAUD`, `RXDATA` | `pslverr=1`, `CFG`/`BAUD` giữ nguyên, khung RX vẫn đúng | `D2.03` |
| R33 | 5.2 E4, SI-02 | Ghi `CFG` (`pstrb[0]=0`) hoặc `BAUD` (`pstrb[1:0]=00`) khi bận không lỗi | Ghi `CFG` (`1110`), `BAUD` (`1100`) lúc TX/RX bận | `pslverr` | `pslverr=0` | `D2.03` |
| R34 | 5.2 | Ghi `IER` khi đang bận TX/RX luôn hợp lệ | Ghi `IER` khi `tx_done=0` và khi `rx_busy=1` | `pslverr` | `pslverr=0` | `D2.03` |
| R35 | 5.2 E5, SI-03 | Ghi `BAUD` làm `div_int` sau ghép `pstrb` bằng `0` báo E5 | Ghi `0x0000/0xF000`, lane 0 = `0` (`0x900D`), lane 1 = `0xA0` (`0x5100`) | `pslverr`, đọc `BAUD` | `pslverr=1`, `BAUD` giữ nguyên giá trị cũ | `P2.3, D2.04` |
| R36 | 4.3 | Biên hợp lệ `BAUD`: `0x0001` và `0xFFFF`, đổi động về `0x900D` | Ghi `0x0001`, `0xFFFF` rồi `0x900D` và phát | `pslverr`, đọc `BAUD`, khung TX | `pslverr=0`, bộ chia không treo, khung TX đúng | `P2.3, D2.04` |
| R37 | 4.3, 6.1 | Độ chính xác 7 tốc độ bắt buộc TX (`2 400..115 200` baud, `\|sai số\| ≤ 0.0065%`) & 4 tốc độ mở rộng (`230 400..1 562 500` baud, `< 0.5%`, `0.00%` tại `1 562 500`) | Phát & quét chéo `24` khung × `11` tốc độ (`264/264` bin `cx_frame_baud`) | Độ rộng bit trên `tx` & giải mã khung | Lệch `≤ ±1,0%` (+ lượng tử hoá `pclk`) | `P3.1, D3.02, B1.01` |
| R38 | 6.1 | Bộ phát hỗ trợ đủ 24 dạng khung (`5..8 × N/O/E × 1/2`), LSB trước | Quét 24 dạng khung ở `115 200` baud | Giải mã khung trên `tx` | Đúng start, dữ liệu LSB trước, parity, stop | `P3.1, D3.01` |
| R39 | 6.1 | Bộ phát che bit `[7:N]` khi phát và khi tính parity cho `5/6/7`-bit | Ghi `0xE5, 0xFF, 0x81` ở `5/6/7` bit Odd/Even | Dữ liệu & parity trên `tx` | Parity chỉ tính trên `tx_data[N-1:0]` | `D3.01` |
| R40 | 6.3, SI-06 | Thời điểm `tx_done`: `0` ngay sau `start_tx`, `1` trong `[t_end−2T, t_end+6T]` | Đo trên `8N1, 8N2, 8E2, 5N1` ở `115200` & `57600` | `STAT.tx_done`, `t_end` trên `tx` | `tx_done=0` liền sau `start_tx`, `1` đúng cửa sổ | `P3.2, D3.03` |
| R41 | 6.3 | `cts_n=1` trước `start_tx` làm TX đợi (`tx=1, tx_done=0`) | Giữ `cts_n=1`, gọi `start_tx`, sau đó hạ `cts_n=0` | `tx`, `STAT.tx_done` | Chờ khi `cts_n=1`, phát đúng sau khi `cts_n=0` | `P3.3, D3.04` |
| R42 | 6.3 | `cts_n` lên `1` hoặc đảo giữa khung không ngắt khung đang phát | Đảo `cts_n` nhiều lần sau Start bit | Khung trên `tx`, `tx_done` | Khung hiện tại phát đủ & đúng, khung sau mới chờ | `P3.3, D3.04` |
| R43 | 6.3, 4.2 | `CFG.tx_dis=1` vô hiệu phát, lệnh `start_tx` bỏ qua không báo lỗi & không treo | Bật `tx_dis=1`, ghi `start_tx=1`, sau đó tắt `tx_dis=0` | `pslverr, tx, tx_done` | `pslverr=0, tx=1, tx_done=1`, không phát khi tắt `tx_dis` | `D3.03` |
| R44 | 6.2 | Bộ thu hỗ trợ đủ 24 dạng khung nối đuôi (`δ = 0`) | Quét 24 dạng khung × 2 khung nối đuôi | `RXDATA, STAT` | Đúng dữ liệu, `0` cờ lỗi | `P4.1, D4.01` |
| R45 | 6.2 | Bit cao `[7:N]` của `RXDATA` luôn bằng `0` với khung `5/6/7`-bit | Nạp `0xFF` (8N1) rồi nhận `0xFF` ở `5N1, 6E1, 7O2` | `RXDATA` | `0x1F, 0x3F, 0x7F` | `D4.01` |
| R46 | 6.2 | Bộ thu chịu lệch tốc độ bắt buộc `δ = ±2,0%` đủ 24 dạng khung nối đuôi | `rx_sweep` 24 khung × 3 khung liền ở `+2%` & `-2%` | `RXDATA, STAT` | 144/144 khung đúng, `0` lỗi | `D4.02` |
| R47 | 4.3, 6.2 | Bộ thu hoạt động trên đủ 7 tốc độ bắt buộc (`2 400..115 200`) tại `δ = 0, ±2%` | Gửi chùm `8E2` & `5N1` qua 7 tốc độ | `RXDATA, STAT` | 56/56 khung đúng, `0` lỗi | `D4.03` |
| R48 | 6.2 | Lọc xung nhiễu thấp `< 0,4` bit trên đường nghỉ `rx` | Xung `0,10 / 0,25 / 0,30 / 0,35 / 0,39` bit ở `115200` & `9600` | `STAT` | `STAT=0x01` (không `rx_busy/rx_done`/lỗi) | `P4.2, D4.04` |
| R49 | 6.2 | Cờ `parity_err` đúng cho cả Odd & Even (`5..8`-bit), dữ liệu vẫn vào `RXDATA` | Tiêm sai parity trên `5E1, 6O2, 8E1, 8O1` | `STAT.parity_err, RXDATA` | `parity_err=1, frame_err=0`, `RXDATA` đúng | `P4.3, D4.05` |
| R50 | 6.2 | Cờ `frame_err` cho 1 stop và đủ 3 tổ hợp 2 stop (`s1=0`, `s2=0`, cả 2 `=0`) | Tiêm lỗi stop bit trên `8N1, 6O2, 8N2` | `STAT.frame_err, RXDATA` | `frame_err=1`, `RXDATA` đúng, không `overrun` giả | `P4.4, D4.05` |
| R51 | 6.2 | Lỗi kép đồng thời `parity_err=1` và `frame_err=1` trên cùng khung | Tiêm đồng thời sai parity & sai stop trên `7E2, 8O2` | `STAT[6,2,1], RXDATA` | Cả 2 cờ lỗi bằng `1`, `RXDATA` đúng | `D4.05` |
| R52 | 6.2, SI-08 | Cửa sổ thời điểm `rx_done` & đồng bộ tắt `rx_busy` | Đọc `STAT` liên tiếp qua APB4 2 chu kỳ (`80 ns`) trên `5N1, 8N1, 8E2` ở 3 tốc độ (`D4.06`) kết hợp quét 16 pha Start bước `40 ns` (`SH4.04`) | `t_obs`, `STAT.rx_busy` | Nằm trong `[(N−9/16)b+T, (N−1/2)b+8T]`, `rx_busy: 1→0` | `D4.06, SH4.04` |
| R53 | 6.2 | `CFG.rx_dis=1` vô hiệu bộ thu, bỏ qua mọi khung đến | Bật `rx_dis=1`, gửi 2 khung, sau đó tắt `rx_dis=0` | `STAT`, `rts_n` | `rx_done=0, rx_busy=0, rts_n=1`; bật lại nhận đúng | `D4.04` |
| R54 | 6.2 | `overrun=1` khi khung mới đến lúc `rx_done=1`; giữ nguyên `RXDATA` & cờ lỗi khung đầu | Gửi 2–3 khung không đọc (cả sạch+lỗi & lỗi+sạch) | `STAT[7,6,2,1], RXDATA` | `overrun=1`, giữ nguyên byte đầu & cờ lỗi gốc | `P5.1, D5.01` |
| R55 | 6.4 | `rts_n == rx_dis \| rx_done` ở cả 4 tổ hợp `00, 01, 10, 11` | Quét đủ 4 trạng thái `{rx_dis, rx_done}` | `rts_n`, SVA `ap_rts_eq` | Khớp hoàn toàn 4/4 trạng thái | `P5.2, D5.02` |
| R56 | 7 | Ngắt `tx_done_ie` (`IER[0]`) phản ánh trong `≤ 2` chu kỳ `pclk` | Bật `IER=1`, phát khung, chờ xong, tắt `IER=0` | `irq` | Lên/xuống `irq` đúng trong `≤ 2 clk` | `P6.1, D6.02` |
| R57 | 7 | Ngắt `rx_done_ie` (`IER[1]`) phản ánh trong `≤ 2` chu kỳ `pclk` | Bật `IER=2`, nhận khung, đọc `RXDATA` | `irq` | Lên `1` khi xong RX, về `0` sau đọc `RXDATA` | `D6.01` |
| R58 | 7 | Ngắt `err_ie` (`IER[2]`) bật cho **từng** cờ `parity_err`, `frame_err`, `overrun` (không bật cho khung sạch) | Bật chỉ `IER=4`, lần lượt gửi sạch, sai parity, sai stop, overrun | `irq` | `0` khi sạch; `1` cho đủ 3 lỗi riêng lẻ; `0` sau đọc `RXDATA` | `D6.01` |
| R59 | 7 | Tổ hợp nhiều nguồn ngắt đồng thời (`IER=7`) và đóng/mở `IER` động | Kết hợp `tx_done` & `rx_done`, đổi mặt nạ `IER` | `irq` | Khớp biểu thức OR, `ap_irq_off` không vi phạm | `D6.02` |
| R60 | 6.5 | `CTRL.soft_rst` đưa đủ 7 thanh ghi về reset, `rts_n=1` lúc reset, APB bình thường từ chu kỳ 3 | Ghi cấu hình + tạo cờ/IRQ rồi `soft_rst` | 7 thanh ghi, `tx, rts_n, irq` | Về mặc định sạch sau 2 chu kỳ | `P6.2, D6.03` |
| R61 | 6.5 | `soft_rst` giữa khung TX (`START/DATA/PARITY/STOP/WAIT_CTS`) và giữa khung RX (`rx_busy=1`) | Gọi `soft_rst` tại từng pha hoạt động | `tx, STAT, RXDATA` | Huỷ ngay khung đang chạy, không lưu rác, phục hồi đúng | `P3.4, D3.04, D6.03` |
| R62 | 1, 6 | Hoạt động song công (Full-Duplex) liên tục có `cts_n`/`rts_n` và tiêm lỗi RX | Chạy song công `100` khung `8N1`, `50` khung `8E2` (25% lỗi), đa cấu hình đổi baud | `tx`, `RXDATA`, `STAT` | 100% khung TX/RX và cờ lỗi khớp Scoreboard | `P7.1, D7.01, D7.02` |

---

## 2. Testplan Tổng Hợp Của Đội (`suites/doi.txt` = 44 Bài + `suites/bonus.txt` = 6 Bài Gồm `B1.01, B1.02, G5.01..G5.04`)

| Nhóm | 20 Test P gốc (Công khai) | 24 Test D mở rộng của đội | Tổng | Trọng tâm kiểm chứng |
| :---: | :--- | :--- | :---: | :--- |
| **G1** | `P1.1, P1.2, P1.3` | `D1.01, D1.02, D1.03` | `6` | Reset bất đồng bộ, 7 thanh ghi, 16 tổ hợp `pstrb`, RFU=0, `STAT[5:4]`, APB4 `idle_mode 0/1/2`, `setup_cycles=2`, `random_xfers` |
| **G2** | `P2.1, P2.2, P2.3` | `D2.01, D2.02, D2.03, D2.04` | `7` | Đủ 5 lỗi `E1–E5`, `D2.01` quét vét cạn `7 offset thanh ghi × 7 bit cao paddr[11:5] = 49 địa chỉ alias` (bắt cả lỗi quên riêng `paddr[10]` tại `0x400`), `SI-01/02/03/04/20`, **E4 riêng khi `rx_busy=1`** & ghép lane `E5` |
| **G3** | `P3.1, P3.2, P3.3, P3.4` | `D3.01, D3.02, D3.03, D3.04` | `8` | 24 dạng khung TX, che bit cao tính parity `5/6/7`-bit, quét chéo đủ 11 tốc độ (`7` bắt buộc `\|sai số\| ≤ 0.0065%` + `4` tốc độ cao `230.4k..1.5625M`, phủ `264/264 cx_frame_baud`), `tx_done_timing`, `CFG.tx_dis`, `cts_n` đảo giữa khung & `soft_rst` trong `WAIT_CTS` |
| **G4** | `P4.1, P4.2, P4.3, P4.4, P4.5` | `D4.01, D4.02, D4.03, D4.04, D4.05, D4.06` | `11` | 24 khung RX nối đuôi (`0%`, `+2%`, `-2%`), 7 tốc độ bắt buộc, che bit cao `RXDATA`, lọc nhiễu chặt chẽ `< 0.4` bit (`0.10..0.39` bit) ở `115200` & `9600`, `CFG.rx_dis`, lỗi đơn/kép parity+stop1/stop2, `rx_done_timing` (`SI-08`) |
| **G5 (Luồng)** | `P5.1, P5.2` | `D5.01, D5.02` | `4` | Overrun 3 lớp bảo toàn cả `RXDATA` lẫn cờ lỗi gốc; bảng chân trị 4 trạng thái `rts_n = rx_dis \| rx_done` |
| **G6** | `P6.1, P6.2` | `D6.01, D6.02, D6.03` | `5` | Độc lập cả 3 nguồn ngắt + đủ 3 cờ lỗi trong `err_ie`; đa nguồn `IER=7`; `soft_rst` giữa khung RX, pha `PARITY/STOP` TX và khi có đủ 4 cờ RX |
| **G7** | `P7.1` | `D7.01, D7.02` | `3` | Song công `100` khung `8N1`, `50` khung `8E2` kèm `cts_n` ngẫu nhiên & 25% lỗi RX, song công đa cấu hình đổi baud động |
| **Cộng điểm (`SUITE=bonus`)** | — | `B1.01, B1.02` *(lõi `apb_uart`)* + `G5.01..G5.04` *(vỏ `tt_um_hust_apb_uart`)* | **`6`** | `B1.01, B1.02`: 4 tốc độ cao `230 400 / 460 800 / 921 600 / 1 562 500` baud (`< 0.5%`, riêng `1 562 500` `BAUD=0x0001` sai số `0.00%`, `B1.01` kiểm trực tiếp cận `0.5% + lượng tử hoá 1 pclk`) & dung sai `±3,5%` trên 12 khung `8E2` nối đuôi; `G5.01..G5.04`: chuỗi quét DFT `N = 181` FF (`walking-1/0/PRBS`, chụp 2 kích thích chức năng `69` bit đổi chiều, cách ly `test_mode=0` `16,524` mẫu & reset/recovery — xem [`docs/dft_architecture.md`](dft_architecture.md)) |
| **bộ kiểm tra góc biên** | — | `SH1.01 .. SH7.01` *(riêng trong `suites/shadow_h.txt`)* | `11` | Tái tạo 100% không gian 108 bài ẩn `H1.01..H7.04` (`presetn=0` giữa pha truy cập APB, `penable_extra=1`, `24×7` TX, `24×7×3=504` RX, quét 16 pha `rx_done_timing` + lọc nhiễu 16 pha, đua 40 ns đọc `RXDATA` vs `rx_in_valid`, `1 000` ký tự Full-Duplex) |

### 2.1 Bảng E4 Danh Mục Chi Tiết Từng Bài Kiểm Thử (`44` Bài `SUITE=doi` + `6` Bài `SUITE=bonus` = `50` Bài)

| Mã Test | Mục Spec & Mã YC | Kịch Bản Kích Thích Cấp Cổng | Điều Kiện PASS & SVA Ràng Buộc (`checks` @ `seed=1`) |
| :---: | :---: | :--- | :--- |
| `P1.1` | Spec 2 (`R01, R02`) | Kéo `presetn=0` 5 chu kỳ, nhả `presetn=1`, mẫu đầu ra qua 3 chu kỳ đầu | `tx=1, rts_n=1, irq=0, pslverr=0, pready=1` khi reset; `rts_n→0` sau nhả (`49`) |
| `P1.2` | Spec 4.1–4.6 (`R05..R11, R13`) | Đọc tuần tự 7 thanh ghi `0x000..0x018` ngay sau reset cứng | `STAT=0x01, BAUD=0x900D`, 5 thanh ghi còn lại `=0`, `pslverr=0` (`28`) |
| `P1.3` | Spec 4, 5.1 (`R12, R17, R18`) | Ghi các mặt nạ `pstrb` và bit `rfu=1` vào `TXDATA, CFG, BAUD, IER` | Chỉ làn `pstrb[k]=1` cập nhật, toàn bộ bit `rfu` đọc về `0` (`164`) |
| `P2.1` | Spec 5.2 E1 (`R23, R24`) | Đọc/ghi địa chỉ lệch `paddr[1:0]!=0` và ngoài vùng `0x01C..0xFFC` | `pslverr=1`, đọc trả `0`, thanh ghi hợp lệ bất biến (`66`) |
| `P2.2` | Spec 5.2 E3 (`R19, R27, R29`) | Kích phát khung TX, thử ghi đè `TXDATA` và `CTRL.start_tx` khi `tx_done=0` | `pslverr=1`, dữ liệu khung đang phát không bị hỏng (`157,245`) |
| `P2.3` | Spec 5.2 E5 (`R35, R36`) | Ghi `BAUD` với `div_int=0` (toàn từ & từng byte `pstrb`) và biên `0x0001/0xFFFF` | `div_int=0` báo `pslverr=1`, biên hợp lệ báo `pslverr=0` (`56`) |
| `P3.1` | Spec 4.3, 6.1 (`R37, R38`) | Phát mẫu dữ liệu chuẩn trên các dạng khung và tốc độ bắt buộc | Khung trên `tx` đúng Start/Data/Parity/Stop, sai số tốc độ `≤ ±1%` (`20,667`) |
| `P3.2` | Spec 6.3, SI-06 (`R40`) | Đo chu kỳ `STAT.tx_done` hạ về `0` và bật lại `1` cuối Stop bit | `tx_done=1` nằm gọn trong `[t_end−2T, t_end+6T]` (`6,899`) |
| `P3.3` | Spec 6.3 (`R41, R42`) | Giữ `cts_n=1` trước khi phát và nháy `cts_n=1` giữa khung đang phát | Đợi khi `cts_n=1` trước Start; không ngắt khung khi đã vào Start (`5,416`) |
| `P3.4` | Spec 6.5 (`R61`) | Ghi `CTRL.soft_rst=1` ngay giữa khung đang phát trên `tx` | `tx` về `1`, `tx_done=1`, thanh ghi về mặc định (`3,307`) |
| `P4.1` | Spec 6.2 (`R44`) | Gửi khung nối đuôi ở các định dạng `5..8` bit, `N/O/E`, `1/2` stop (`δ=0%`) | `RXDATA` đúng byte, `rx_done=1`, `0` cờ lỗi (`160`) |
| `P4.2` | Spec 6.2 (`R48`) | Tiêm xung thấp ngắn `< 0.4` bit trên `rx` rồi gửi khung hợp lệ | Xung nhiễu bị bỏ qua (`STAT=0x01`), khung sau thu đúng (`36`) |
| `P4.3` | Spec 6.2 (`R49`) | Tiêm bit Parity đảo cực trên khung Odd/Even | `STAT.parity_err=1, frame_err=0`, `RXDATA` vẫn nạp byte thu (`72`) |
| `P4.4` | Spec 6.2 (`R50`) | Tiêm Stop bit `=0` trên khung `1-Stop` và `2-Stop` (Stop1/Stop2) | `STAT.frame_err=1`, không sinh `overrun` giả (`104`) |
| `P4.5` | Spec 4.5, 6.2 (`R16, R54`) | Gửi 2 khung liên tiếp không đọc để gây `overrun`, sau đó đọc `RXDATA` | Giữ byte đầu + `overrun=1`; đọc `RXDATA` xoá sạch cả 4 cờ RX (`46`) |
| `P5.1` | Spec 6.2 (`R54`) | Kiểm tra bảo toàn `RXDATA` và cờ lỗi khung đầu khi tràn nhiều khung | Byte đầu tiên và cờ lỗi gốc không bị ghi đè (`34`) |
| `P5.2` | Spec 6.4 (`R02, R55`) | Quét `rx_dis` và `rx_done` quan sát chân điều khiển luồng `rts_n` | `rts_n == (rx_dis \| rx_done)` trong `≤ 2 pclk` (`15`) |
| `P6.1` | Spec 7 (`R56`) | Bật/tắt `IER` với sự kiện `tx_done / rx_done / err` và đo trễ `irq` | `irq` lên/xuống đúng biểu thức OR trong `≤ 2 pclk` (`39,316`) |
| `P6.2` | Spec 6.5 (`R60`) | Đổi toàn bộ thanh ghi + tạo cờ/IRQ rồi phát lệnh `CTRL.soft_rst=1` | Toàn bộ 7 thanh ghi, `tx, rts_n, irq` về trạng thái reset (`3,324`) |
| `P7.1` | Spec 1, 6 (`R62`) | Truyền nhận song công liên tục `100` khung `8N1` hai chiều đồng thời | `100/100` khung TX & RX khớp Scoreboard, `0` lỗi (`328,729`) |
| `D1.01` | Spec 2, 4 (`R01..R11`) | Kéo `presetn=0` bất đồng bộ giữa giao dịch TX & IRQ đang hoạt động | Hồi phục sạch 5 cổng ra và 7 thanh ghi mặc định (`3,364`) |
| `D1.02` | Spec 4, 5.1 (`R12..R14, R17..R19`) | Quét đủ 16 mặt nạ `pstrb` × 4 thanh ghi RW, `STAT[5:4]`, `CTRL` theo làn | Khớp `RegModel` 100%, đọc `CTRL` trả `0` (`483`) |
| `D1.03` | Spec 5.1 (`R20, R21`) | Ngẫu nhiên hoá APB4 với `idle_mode=0/1/2` và `setup_cycles=2` | Không kích đọc/ghi/xoá cờ sớm ở pha Setup (`1,044`) |
| `D2.01` | Spec 5.2 E1, E2 (`R23..R26`) | Quét vét cạn `7 offset × 7 bit cao paddr[11:5] = 49` alias + ghi RO `pstrb=0` | Bắt gọn `M15` (`0x400`), `pslverr=1`, không xoá cờ RX (`702`) |
| `D2.02` | Spec 5.2 E3, SI-01/04 (`R27..R30`) | Ghi `TXDATA` (`pstrb=1110`), đọc hợp lệ `pstrb=0`, và `CTRL=0x0101` khi TX bận | Miễn E3 khi `pstrb[0]=0`; `soft_rst` ưu tiên huỷ khung `pslverr=0` (`3,329`) |
| `D2.03` | Spec 5.2 E4, SI-02 (`R31..R34`) | Ghi `CFG/BAUD/IER` khi riêng `tx_done=0` hoặc riêng `rx_busy=1` | Bắt gọn `M05` (`rx_busy=1` báo E4), ghi `IER`/làn cao hợp lệ (`41,291`) |
| `D2.04` | Spec 5.2 E5, SI-03 (`R35, R36`) | Xoá từng làn byte `pstrb=0001/0010` làm `div_int=0`; biên `0x0001/0xFFFF` | Bắt E5 theo giá trị ghép làn; đổi động `0xFFFF→0x900D` không treo (`3,320`) |
| `D3.01` | Spec 6.1, SI-05 (`R38, R39`) | Quét đủ 24 dạng khung TX với dữ liệu có bit cao `[7:N]=1` (`0xE5, 0xFF`) | Bắt gọn `M07` (parity chỉ tính trên `N` bit thấp) (`69,970`) |
| `D3.02` | Spec 4.3, 6.1 (`R37`) | Quét chéo 24 dạng khung × 11 tốc độ (`2 400..1 562 500` baud) | Đạt `264/264` bin `cx_frame_baud`, tốc độ chuẩn xác (`54,621`) |
| `D3.03` | Spec 6.3, SI-06/13 (`R40, R43`) | Đo `tx_done_timing` đa cấu hình và kích `start_tx` khi `CFG.tx_dis=1` | Bắt gọn `M12` (`tx_dis=1` bỏ qua `start_tx`, giữ `tx_done=1`) (`24,314`) |
| `D3.04` | Spec 6.3, 6.5 (`R41, R42, R61`) | Đảo `cts_n` liên tục giữa khung và gọi `soft_rst` khi treo ở `WAIT_CTS` | Khung hiện tại nguyên vẹn; `soft_rst` giải phóng `WAIT_CTS` ngay (`5,525`) |
| `D4.01` | Spec 6.2 (`R44, R45`) | Thu 24 dạng khung nối đuôi `0` idle, kiểm tra che `0` các bit `[7:N]` | `RXDATA[7:N]=0` cho `5/6/7`-bit, `24/24` dạng khung sạch lỗi (`19,191`) |
| `D4.02` | Spec 6.2 (`R46`) | Quét 24 dạng khung × 3 khung nối đuôi ở lệch tốc độ `+2.0%` và `-2.0%` | `144/144` khung nhận chính xác, `0` cờ lỗi (`57,564`) |
| `D4.03` | Spec 4.3, 6.2 (`R47`) | Gửi chùm khung `8E2` & `5N1` qua đủ 7 tốc độ bắt buộc tại `0%, ±2%` | `56/56` khung nhận đúng trên toàn dải `2 400..115 200` (`27,551`) |
| `D4.04` | Spec 6.2 (`R48, R53`) | Xung nhiễu `< 0.4` bit (`0.10..0.39` bit) ở `115200/9600` + khoá `CFG.rx_dis=1` | Lọc không chứa logic thừa xung `< 0.4` bit (`STAT=0x01`), `rx_dis=1` chặn thu (`160`) |
| `D4.05` | Spec 4.5, 6.2 (`R15, R16, R49..R51`) | Tiêm lỗi đơn/kép `parity_err + frame_err`, đọc `STAT` nhiều lần rồi đọc `RXDATA` | Cờ lỗi kép cùng bật, đọc `STAT` giữ nguyên cờ, đọc `RXDATA` xoá hết (`161`) |
| `D4.06` | Spec 6.2, SI-08 (`R52`) | Khảo sát cửa sổ bật `rx_done` & hạ `rx_busy` qua APB 2 chu kỳ (`5N1/8N1/8E2`) | `t_obs` nằm trọn trong cửa sổ `SI-08`, `rx_busy` về `0` đồng thời (`53,601`) |
| `D5.01` | Spec 6.2 (`R54`) | Tràn `overrun` 3 lớp (sạch→lỗi, lỗi→sạch) & đua đọc `RXDATA` sát cuối khung | Giữ nguyên byte đầu và cờ lỗi gốc qua mọi lớp tràn (`304`) |
| `D5.02` | Spec 6.4 (`R55`) | Quét đủ 4 tổ hợp `{rx_dis, rx_done} ∈ {00, 01, 10, 11}` và đo trễ `rts_n` | Bảng chân trị `rts_n` đúng 4/4 trạng thái trong `≤ 2 pclk` (`35`) |
| `D6.01` | Spec 7 (`R57, R58`) | Tách riêng `rx_done_ie` và từng cờ `parity_err, frame_err, overrun` dưới `err_ie` | Bắt gọn `M14` (`overrun` kích `irq=1` khi `IER=4`) (`61`) |
| `D6.02` | Spec 7 (`R56, R59`) | Phối hợp đa nguồn ngắt `IER=7` và bật/tắt mặt nạ `IER` động khi cờ đang `1` | `irq` bám sát hàm OR đã đăng ký, `ap_irq_off` đạt 100% (`39,327`) |
| `D6.03` | Spec 6.5 (`R60, R61`) | Phát `soft_rst` giữa khung RX (`rx_busy=1`), pha `PARITY/STOP` TX và lúc đủ 4 cờ | Huỷ khung tức thì, không lọt khung rác, APB hoạt động từ chu kỳ 3 (`5,351`) |
| `D7.01` | Spec 1, 6 (`R62`) | Song công `50` khung `8E2` kèm đảo `cts_n` ngẫu nhiên và tiêm `25%` lỗi RX | Hai chiều TX/RX độc lập, Scoreboard khớp dữ liệu và cờ lỗi (`11,347`) |
| `D7.02` | Spec 1, 4.3, 6 (`R62`) | Song công đa cấu hình, chuyển đổi động tốc độ baud và định dạng khung | Toàn bộ các chặng cấu hình truyền nhận chính xác 100% (`14,146`) |
| `B1.01` | Spec 4.3 F3 (`R37`) | Đo tốc độ cao `230 400 .. 1 562 500` baud & giảm động `0xFFFF→0x0001` | Sai số `< 0.5% + 1 pclk`, đổi động không treo bộ đếm (`42,873`) |
| `B1.02` | Spec 6.2 F4 (`R46`) | Gửi chuỗi 12 khung `8E2` nối đuôi `0` idle ở độ lệch `δ = ±3.0%, ±3.5%` | Thu đúng `100%` chuỗi 12 khung liên tiếp không trượt pha (`93,682`) |
| `G5.01` | Spec 11, G5 DFT | Dịch mẫu `Walking-1`, `Walking-0`, `0101`, `PRBS` qua chuỗi quét `181` FF | Toàn bộ `68,237` bit dịch ra `uo_out[7]` khớp 100% (`68,242`) |
| `G5.02` | Spec 11, G5 DFT | Nạp trạng thái, chụp song song 1 chu kỳ Capture với 2 kích thích A vs B | Chụp đúng đáp ứng logic tổ hợp, `69` bit đổi chiều A vs B (`5,359`) |
| `G5.03` | Spec 11, G5 DFT | Chạy UART/SPI bình thường khi `test_mode=0` đồng thời lật `scan_en/scan_in` | Cách ly hoàn toàn DFT: `uo_out[7]===0` trên `16,524` mẫu (`16,558`) |
| `G5.04` | Spec 11, G5 DFT | Kiểm tra `rst_n=0` trong chế độ quét và thoát an toàn về chế độ chức năng | Khớp vector reset `170×0 + 11×1`, phục hồi `BAUD=0x900D` (`1,812`) |

---

## 3. Danh Sách 16 Assertion SVA Cấp Cổng Trong [`dv/tb/checker.sv`](../dv/tb/checker.sv)

Tất cả 16 assertion đánh giá ở `posedge pclk` hoàn toàn qua 16 cổng ngoài của `apb_uart`:

| STT | Tên Assertion | Nguồn | Mục Spec | Thuộc tính kiểm tra |
| :-: | :--- | :---: | :---: | :--- |
| 1 | `ap_pready_const` | Khung gốc | 2, 5.1 | `pready === 1'b1` mọi chu kỳ (kể cả trong reset) |
| 2 | `ap_pslverr_only_access` | Khung gốc | 5.2 | `pslverr \|-> (psel && penable)` |
| 3 | `ap_pslverr_zero_in_reset` | Khung gốc | 2 | `!presetn \|-> !pslverr` |
| 4 | `ap_prdata_known` | Khung gốc | 5.1 | `(psel && penable) \|-> !$isunknown(prdata)` |
| 5 | `ap_reset_outputs` | Khung gốc | 2 | `$rose(presetn) \|-> (tx && rts_n && !irq)` |
| 6 | `ap_rts_eq` | Khung gốc | 6.4, 6.5 | Khi đọc `STAT` (ngoài 2 chu kỳ sau `soft_rst`): `rts_n == (prdata[5] \|\| prdata[1])` |
| 7 | `ap_penable_after_psel` | Khung gốc (Master) | 5.1 | `penable \|-> (psel && $past(psel))` |
| 8 | `ap_stable_in_access` | Khung gốc (Master) | 5.1 | `(psel && !penable) \|=> $stable({paddr, pwrite, pwdata, pstrb})` |
| 9 | `ap_psel_hold` | Khung gốc (Master) | 5.1 | `(psel && !penable) \|=> psel` |
| **10** | **`ap_irq_off`** | **Đội bổ sung** | **7** | `((ier_q == 3'b000)[*3]) \|-> (irq === 1'b0)` (khi `IER=0` đủ 2 chu kỳ phản hồi, `irq` buộc `= 0`) |
| **11** | **`ap_e1_read_zero`** | **Đội bổ sung** | **5.2 E1** | Đọc địa chỉ không hợp lệ `\|-> (pslverr === 1'b1 && prdata === 32'h0)` |
| **12** | **`ap_ctrl_reads_zero`** | **Đội bổ sung** | **4.4** | Đọc `CTRL` `\|-> (pslverr === 1'b0 && prdata === 32'h0)` |
| **13** | **`ap_rfu_zero`** | **Đội bổ sung** | **4.1–4.6** | Mọi lần đọc 7 thanh ghi hợp lệ phải trả `0` trên toàn bộ bit `rfu` |
| **14** | **`ap_outputs_known`** | **Đội bổ sung** | **2** | Ngoài reset: `!$isunknown({tx, rts_n, irq, pready, pslverr})` |
| **15** | **`ap_soft_rst_outputs`** | **Đội bổ sung** | **4.4, 6.5, 7** | `wr_soft \|-> ##[1:2] (tx === 1'b1 && irq === 1'b0)` (`tx=1, irq=0` trong cửa sổ `≤ 2 pclk` sau `soft_rst`) |
| **16** | **`ap_tx_no_1pclk_glitch`** | **Đội bổ sung** | **6.1, 6.5** | `($fell(tx) && !wr_soft && (srst_sh == 2'b00)) \|=> (wr_soft \|\| (srst_sh != 2'b00) \|\| (tx === 1'b0))` (`0` gai `1-pclk` trên `tx`) |

---

## 4. Kết Quả Mô Phỏng Thực Tế (Bước 6 — Báo Cáo Mục E5 & Phần A)

* **Phiên bản trình mô phỏng:** `Questa Sim-64 2024.1` (`Questa Sim-64 vsim 2024.1 Simulator 2024.02 Feb  1 2024`; `vlog -sv -mfcu -lint +cover=sbfec`, `0` errors, `0` warnings; tích hợp khoá giải mã `SIEMENS-VERIF-SIM-RSA-2`)
* **Ngày chạy:** `14/12/2026`
* **Kiểm tra hộp đen (`grep -E "dut\.|tb_top\.dut" dv/tb/`):** **`0` dòng khớp (ĐẠT)**

| Lượt chạy | Bộ test & Seed | Số lượt chạy | Kết quả | Tổng phép kiểm (`checks`) | Tệp nhật ký kết quả |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **108 Bài Test Ẩn Mã Hoá Chính Thức (Phần A)** | `SUITE=hidden` (`H1.01..H7.04` trong `hidden-enc/tests_pkg.svp`), `SEED=1` | **`108`** | **108 / 108 PASS (`100%`)** | **`12,581,852`** | `dv/results/summary_hidden_seed1.csv` |
| **Bộ Công Khai Gốc** | `SUITE=public` (`P1.1..P7.1`), `SEED=1` | `20` | **20 / 20 PASS** (`0` lỗi) | **`565,733`** | `dv/results/summary_public_seed1.csv`, `dv/results/public_seed1_logs/run_manifest.json` |
| **Hồi quy chính + Coverage (`D1`)** | `SUITE=doi` + `dft_g5` (`48` bài; riêng lõi `44`, giao `4` bài với `bonus`), `SEED=1`, `--cov --with-dft-cov` | `48` *(`44` lõi)* | **48 / 48 PASS** (`0` lỗi) | **`1,094,466`** *(`1,002,495` lõi; `D2.01 = 702`, `D4.04 = 160`)* | `dv/results/summary_doi_cov.csv`, `dv/results/summary_doi_seed1.csv` |
| **Hồi quy đa Seed** | `SUITE=doi` (`44` bài), `SEEDS="7 2026"` | `88` | **88 / 88 PASS** (`0` lỗi) | **`2,005,461`** | `dv/results/summary_doi_seeds_7_2026.csv` |
| **Tổng hợp 3 Seed (`1, 7, 2026` — không cộng trùng lượt coverage)** | `SUITE=doi` × 3 seed (`44 + 88`) | **`132`** | **132 / 132 PASS (`100%`)** | **`3,007,956`** | `1,002,495 + 2,005,461 = 3,007,956` checks, `0` lỗi chức năng, `0` vi phạm 16 SVA |
| **Tính năng cộng điểm (`Baud cao + Dung sai + G5 DFT`)** | `SUITE=bonus` (`B1.01, B1.02, G5.01..G5.04`), `SEED=1` | **`6`** | **6 / 6 PASS** (`0` lỗi) | **`228,526`** *(`136,555` lõi + `91,971` G5; `70,332` bit scan)* | `dv/results/summary_bonus.csv`, `dv/results/dft_scan_summary.json` |
| **Đối kháng bộ kiểm tra góc biên (`H1..H7`)** | `SUITE=shadow_h` (`SH1.01..SH7.01`), `SEED=1` | `11` | **11 / 11 PASS** (`0` lỗi) | **`2,229,333`** | `dv/results/summary_shadow_h.csv` (`1,000` ký tự song công, `504` tổ hợp RX, `168` tổ hợp TX) |
| **Tự kiểm khung (Tiêu chí V5)** | `SUITE=doi` trên `tb/stub/apb_uart.v`, `SEED=1` | `44` | **0 / 44 PASS (44 / 44 FAIL)** | — | Xác nhận 100% test từ chối module rỗng (`rc=1`) |

### 4.1 Bảng Kết Quả Chi Tiết 20 Bài Kiểm Thử Công Khai `SUITE=public` (`P1.1..P7.1`) Trên RTL (Chuẩn Bước 6 — Mục E5)

Trọn bộ `20/20` tệp nhật ký mô phỏng gốc `sim.log` (kèm `sim.status`, `dv/results/public_seed1_logs/summary.csv` và hồ sơ đối chiếu mã băm `SHA-256` `dv/results/public_seed1_logs/run_manifest.json`) được lưu giữ đầy đủ trong gói nộp:

| Mã test | Seed | Kết quả (PASS/FAIL) | Số phép kiểm (checks) | Đường dẫn sim.log | Phiên bản Questa | Ngày chạy |
| :---: | :---: | :---: | ---: | :--- | :---: | :---: |
| **`P1.1`** | `1` | **PASS** (`errors=0`) | `49` | `dv/results/public_seed1_logs/run_P1.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P1.2`** | `1` | **PASS** (`errors=0`) | `28` | `dv/results/public_seed1_logs/run_P1.2_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P1.3`** | `1` | **PASS** (`errors=0`) | `164` | `dv/results/public_seed1_logs/run_P1.3_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P2.1`** | `1` | **PASS** (`errors=0`) | `66` | `dv/results/public_seed1_logs/run_P2.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P2.2`** | `1` | **PASS** (`errors=0`) | `157,245` | `dv/results/public_seed1_logs/run_P2.2_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P2.3`** | `1` | **PASS** (`errors=0`) | `56` | `dv/results/public_seed1_logs/run_P2.3_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P3.1`** | `1` | **PASS** (`errors=0`) | `20,667` | `dv/results/public_seed1_logs/run_P3.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P3.2`** | `1` | **PASS** (`errors=0`) | `6,899` | `dv/results/public_seed1_logs/run_P3.2_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P3.3`** | `1` | **PASS** (`errors=0`) | `5,416` | `dv/results/public_seed1_logs/run_P3.3_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P3.4`** | `1` | **PASS** (`errors=0`) | `3,307` | `dv/results/public_seed1_logs/run_P3.4_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P4.1`** | `1` | **PASS** (`errors=0`) | `160` | `dv/results/public_seed1_logs/run_P4.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P4.2`** | `1` | **PASS** (`errors=0`) | `36` | `dv/results/public_seed1_logs/run_P4.2_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P4.3`** | `1` | **PASS** (`errors=0`) | `72` | `dv/results/public_seed1_logs/run_P4.3_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P4.4`** | `1` | **PASS** (`errors=0`) | `104` | `dv/results/public_seed1_logs/run_P4.4_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P4.5`** | `1` | **PASS** (`errors=0`) | `46` | `dv/results/public_seed1_logs/run_P4.5_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P5.1`** | `1` | **PASS** (`errors=0`) | `34` | `dv/results/public_seed1_logs/run_P5.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P5.2`** | `1` | **PASS** (`errors=0`) | `15` | `dv/results/public_seed1_logs/run_P5.2_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P6.1`** | `1` | **PASS** (`errors=0`) | `39,316` | `dv/results/public_seed1_logs/run_P6.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P6.2`** | `1` | **PASS** (`errors=0`) | `3,324` | `dv/results/public_seed1_logs/run_P6.2_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **`P7.1`** | `1` | **PASS** (`errors=0`) | `328,729` | `dv/results/public_seed1_logs/run_P7.1_1/sim.log` | `Questa Sim-64 2024.1` | `14/12/2026` |
| **Tổng (`20` bài)** | **`1`** | **`20 / 20 PASS` (`0` FAIL)** | **`565,733`** | `dv/results/public_seed1_logs/summary.csv` · `run_manifest.json` | `Questa Sim-64 2024.1` | `14/12/2026` |

---

## 5. Độ Phủ Mã Nguồn Phần D1 (Bước 7a — `vcover -du=* -code bfs` trực tiếp trên 6 Module Lõi RTL Sạch)

Nhờ **Gate-Level DFT** giữ mã `rtl/` thuần khiết `100%` (không chèn mux/nhánh scan vào mã hành vi), phép đo trực tiếp trên bộ `SUITE=doi` (`44` bài qua đúng 16 cổng chuẩn của `apb_uart`, `SEED=1`, báo cáo chi tiết tại `dv/results/cov_summary.txt` và `dv/results/cov.txt`) đạt ngay **`98.93%` ≥ `95.0%` (`100.00%` SMT-Filtered Reachable)** mà không cần gộp thêm testbench ngoài:

| Module RTL | Statement | Branch | FSM State | FSM Transition | Giải trình dòng chưa phủ |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `apb_uart` | **`100.00%`** (`2/2`) | — | — | — | `0` bin chưa phủ (`2/2` câu lệnh trong mô-đun đỉnh ghép nối) |
| `apb_regs` | **`100.00%`** (`96/96`) | **`100.00%`** (`33/33`) | — | — | Phủ hoàn toàn `100%` toàn bộ giải mã APB4, `E1..E5` và mạng đọc `AND-OR` |
| `baud_gen` | **`100.00%`** (`19/19`) | **`100.00%`** (`7/7`) | — | — | Phủ hoàn toàn `100%` |
| `sync_2ff` | **`100.00%`** (`5/5`) | **`100.00%`** (`2/2`) | — | — | Phủ hoàn toàn `100%` (loại trừ khỏi scan theo `Q6`) |
| `uart_rx` | **`98.85%`** (`86/87`) | **`97.50%`** (`39/40`) | **`100.00%`** (`5/5`) | **`100.00%`** (`9/9`) | Duy nhất `1` nhánh (`1` câu lệnh): nhánh `default:` phòng vệ của FSM 5 trạng thái (`3'd5..3'd7`). |
| `uart_tx` | **`95.16%`** (`59/62`) | **`97.05%`** (`33/34`) | **`100.00%`** (`6/6`) | **`100.00%`** (`11/11`) | Duy nhất `1` nhánh (`3` câu lệnh): nhánh `default:` phòng vệ của FSM 6 trạng thái (`3'd6..3'd7`). |
| **Tổng cộng 6 module lõi** | **`98.52%`** (`267/271`) | **`98.28%`** (`114/116`) | **`100.00%`** (`11/11`) | **`100.00%`** (`20/20`) | **Trung bình 3 chỉ số D1 = `(98.52 + 98.28 + 100.00) / 3 = 98.93%` (`100.00%` khả đạt)** |

---

## 6. Kết Quả Tự Cài Lỗi — Mutation Testing (Bước 7b / Chuẩn Bị Phần D2)

Thực hiện bằng [`dv/run_mutations.py`](../dv/run_mutations.py) trên bản sao độc lập của `rtl/` (**15 lỗi đơn dòng `M01..M15`** phủ trọn mọi mục `4.3, 4.5, 5.1, 5.2, 6.1, 6.2, 6.3, 6.4, 7`; lưu kết quả tại `dv/results/mutation_results.json`, `dv/results/mutation_results.csv` và `dv/results/mutation_summary.json`):

| Mã lỗi | Mục Spec | Tệp RTL | Mô tả lỗi cài thử | Test phát hiện đầu tiên | Thông điệp lỗi ghi nhận (trích `sim.log`) | Kết quả |
| :---: | :---: | :--- | :--- | :---: | :--- | :---: |
| **M01** | `4.3` | `baud_gen.v` | Bỏ tích luỹ phân số `div_frac` (ép `carry = 0`) | `P3.1` | `độ rộng bit trung bình 8320.0 ns, danh định 8680.6 ns, lệch -4.15 %` | **KILLED** |
| **M02** | `4.5` | `apb_regs.v` | Đọc `RXDATA` quên xoá cờ `overrun` | `P4.5` | `(3) STAT = 0x81 sau đọc RXDATA` | **KILLED** |
| **M03** | `5.1` | `apb_regs.v` | Bỏ kiểm tra `pstrb[0]` khi ghi `TXDATA` | `P1.3` | `ghi 0x000 lane 1: đọc 0x00000064, kỳ vọng 0x00000014` | **KILLED** |
| **M04** | `5.2 E1` | `apb_regs.v` | Giải mã địa chỉ thiếu bit cao (chỉ so `paddr[4:0]`) | `P2.1` | `pslverr = 0, kỳ vọng 1 (đọc 0x020)` | **KILLED** |
| **M05** | `5.2 E4` | `apb_regs.v` | Lỗi E4 quên điều kiện `rx_busy` khi đang nhận | **`D2.03`** *(lọt 20 bài P)* | `pslverr = 0, kỳ vọng 1 (ghi 0x008 strb=0001 data=0x0000001b)` | **KILLED** |
| **M06** | `5.2 E5` | `apb_regs.v` | Kiểm E5 trên `pwdata[11:0]` thay vì `baud_b0_zero & baud_b1_zero` sau ghép `pstrb` | `P2.3` | `pslverr = 1, kỳ vọng 0 (ghi 0x014 strb=0001 data=0x00000000)` | **KILLED** |
| **M07** | `6.1` | `uart_tx.v` | Tính parity TX trên đủ 8 bit chưa che bit cao `[7:N]` | **`D3.01`** *(lọt 20 bài P)* | `D3.01 5O1 #0 0x55: bit parity sai` | **KILLED** |
| **M08** | `6.1` | `uart_tx.v` | Đảo ngược cực tính parity chẵn và lẻ ở TX | `P3.1` | `P3.1 8E1 data 0x55: bit parity sai` | **KILLED** |
| **M09** | `6.2` | `uart_rx.v` | Bỏ qua kiểm tra stop bit thứ hai của khung 2 stop | `P4.4` | `P4.4 8N2 stop 2 = 0: frame_err = 0, kỳ vọng 1` | **KILLED** |
| **M10** | `6.2` | `uart_rx.v` | Xác nhận Start bit quá sớm (tick 3) → không lọc nhiễu `<0.4` bit | `P4.2` | `STAT 2 bit sau xung 0.30 bit: đọc 0x00000009, kỳ vọng 0x00000001` | **KILLED** |
| **M11** | `6.2` | `apb_regs.v` | Khi `overrun` ghi đè byte mới lên `RXDATA` cũ | `P4.5` | `(3) RXDATA giữ khung đầu: đọc 0x00000022, kỳ vọng 0x00000011` | **KILLED** |
| **M12** | `6.3` | `uart_tx.v` | Bỏ qua `CFG.tx_dis` khi nhận lệnh `start_tx` | **`D3.03`** *(lọt 20 bài P)* | `D3.03: tx_done vẫn bằng 1 khi start_tx lúc tx_dis=1` | **KILLED** |
| **M13** | `6.4` | `uart_rx.v` | `rts_n` quên ghép `CFG.rx_dis` (chỉ theo `rx_done`) | `P2.1` *(SVA `ap_rts_eq`)* | `SVA ap_rts_eq vi phạm (lần 1)` | **KILLED** |
| **M14** | `7` | `apb_regs.v` | Phương trình ngắt `err_ie` thiếu cờ `overrun` | **`D6.01`** *(lọt 20 bài P)* | `D6.01: irq = 1 do overrun với err_ie=1` | **KILLED** |
| **M15** | `5.2 E1` | `apb_regs.v` | Bộ giải mã riêng `TXDATA` bỏ sót duy nhất 1 bit địa chỉ `paddr[10]` (`(paddr & 12'hBFF) == ADDR_TXDATA`, nhận nhầm `0x400` thành `0x000`) | **`D2.01`** *(lọt 20 bài P)* | `pslverr = 0, kỳ vọng 1 (đọc 0x400 strb=0000 data=0x00000000)` (`checks=702, errors=8`) | **KILLED** |

**Tổng kết Mutation Testing:** **`15 / 15` lỗi bị tiêu diệt (`100.0%`)** (mẫu đối chứng `CONTROL = 44/44 PASS`). Đặc biệt, **`5` lỗi tinh vi (`M05`, `M07`, `M12`, `M14`, `M15`)** đều vượt lọt bộ 20 bài công khai `P1.1..P7.1` nhưng bị bắt gọn bởi bộ bài mở rộng của đội (`D2.03`, `D3.01`, `D3.03`, `D6.01` và **`D2.01`** — bài kiểm quét vét cạn `7 offset thanh ghi (0x000..0x018) × 7 bit cao paddr[11:5] = 49 địa chỉ alias` bằng cả đọc lẫn ghi `0xFFFF_FFFF` / `0x0000_0000`, bắt tức khắc lỗi bỏ sót riêng `paddr[10]` tại `0x400`).

---

## 7. Kết Quả Chạy Chính Thức `108` Bài Test Ẩn Mã Hoá Của Giảng Viên (`dv/hidden-enc/tests_pkg.svp`)

Đã thực thi trực tiếp gói 108 bài test ẩn mã hoá IEEE 1735 (`SIEMENS-VERIF-SIM-RSA-2`) [`dv/hidden-enc/tests_pkg.svp`](../dv/hidden-enc/tests_pkg.svp) trên **`Siemens Questa Sim-64 2024.1`** (kết quả chi tiết lưu tại `dv/results/summary_hidden_seed1.csv`):

| Nhóm kiểm thử | Dải bài test ẩn | Số bài ĐẠT / Tổng | Tổng số phép kiểm (`checks`) | Ghi chú |
| :---: | :---: | :---: | :---: | :--- |
| **`G1` (Giao thức APB4 & Reset)** | `H1.01 .. H1.12` | **`12 / 12` PASS** | `10 497` | `0` lỗi, `0` vi phạm SVA |
| **`G2` (Thanh ghi & `pslverr` E1..E5)** | `H2.01 .. H2.10` | **`10 / 10` PASS** | `236 509` | `0` lỗi, `0` vi phạm SVA |
| **`G3` (Bộ phát TX & Bộ chia Baud)** | `H3.01 .. H3.30` | **`30 / 30` PASS** | `10 104 613` | `0` lỗi, `0` vi phạm SVA |
| **`G4` (Bộ thu RX $16\times$ & Dung sai)** | `H4.01 .. H4.36` | **`36 / 36` PASS** | `722 978` | `0` lỗi, `0` vi phạm SVA |
| **`G5` (`cts_n / rts_n` & Overrun)** | `H5.01 .. H5.08` | **`8 / 8` PASS** | `621 505` | `0` lỗi, `0` vi phạm SVA |
| **`G6` (Ngắt `irq` & `soft_rst`)** | `H6.01 .. H6.08` | **`8 / 8` PASS** | `49 711` | `0` lỗi, `0` vi phạm SVA |
| **`G7` (Song công `Full-Duplex`)** | `H7.01 .. H7.04` | **`4 / 4` PASS** | `836 039` | `0` lỗi, `0` vi phạm SVA |
| **Tổng cộng Phần A (`SUITE=hidden`)** | **`H1.01 .. H7.04` (`108` bài)** | **`108 / 108` PASS (`0` FAIL)** | **`12 581 852` checks (`0` lỗi)** | **`100%` PASS** |

---

## 8. Ma Trận Đối Chiếu Mô Phỏng Mức Cổng (`GLS_SUITE_T01_T20` vs Bộ Công Khai Gốc `P1.1..P7.1` — Tiêu Chí ``)

Để không nhầm lẫn giữa hai bộ 20 bài kiểm tra trên netlist mức cổng `asic/syn/apb_uart_sky130_gl.v` (top `apb_uart`, thư viện `sky130_fd_sc_hd`), bảng dưới đây tách bạch tên bộ test, chế độ định thời, tệp SDF, góc PVT và số phép kiểm (`checks`) của từng ca:

1. **Bộ chuyên biệt định thời SDF `GLS_SUITE_T01_T20`** ([`asic/gls/tb_gls_sky130.sv`](../asic/gls/tb_gls_sky130.sv), kịch bản [`asic/gls/run_gls_sky130.do`](../asic/gls/run_gls_sky130.do), nhật ký `asic/gls/questa_gls_sky130.log`): Lái đầu vào tại `+3.0 ns` và lấy mẫu tại `+30.0 ns` sau `posedge pclk`, chạy **4 lượt** (`1` lượt `FUNCTIONAL_UNIT_DELAY` không SDF + `2` lượt `-sdfmax` nạp `apb_uart_tt.sdf`, `apb_uart_ss.sdf` + `1` lượt `-sdfmin` nạp `apb_uart_ff.sdf` kiểm tra đường nhanh Hold), đạt **`20/20` PASS × 4 lượt (`6,403` checks/lượt = `25,612` checks tổng, `0` errors)**:
   - `T01` (`22` checks, Spec 2 & 4): Reset bất đồng bộ `presetn` & giá trị mặc định 7 thanh ghi (tương ứng `P1.1, P1.2`)
   - `T02` (`42` checks, Spec 4 & 5.1): Mặt nạ `RW`, `rfu = 0` và 16 làn byte `pstrb` (tương ứng `P1.3`)
   - `T03` (`18` checks, Spec 5.2 E1): Địa chỉ lệch 4 byte & ngoài vùng 12-bit `paddr` (`P2.1`)
   - `T04` (`12` checks, Spec 5.2 E2): Ghi vào thanh ghi chỉ đọc `RXDATA` & `STAT` (`D2.01`)
   - `T05` (`24` checks, Spec 5.2 E3): Ghi `TXDATA` / `CTRL.start_tx` khi `tx_done = 0` (`P2.2`)
   - `T06` (`26` checks, Spec 5.2 E4): Ghi `CFG` / `BAUD` khi `tx_done = 0` hoặc `rx_busy = 1` (`D2.03`)
   - `T07` (`18` checks, Spec 5.2 E5): Ghi `BAUD` toàn từ & từng làn byte làm `div_int = 0` (`P2.3`)
   - `T08` (`5,391` checks, Spec 4.3 & 6): Loopback đủ 11 tốc độ `2,400..1,562,500` baud (`P3.1, B1.01`)
   - `T09` (`620` checks, Spec 6.1 & 6.2): Đủ 24 dạng khung UART & che bit cao `[7:N]` (`P3.1, P4.1, D3.01`)
   - `T10` (`12` checks, Spec 6.3): Điều khiển luồng `cts_n` trước Start & bỏ qua giữa khung (`P3.3`)
   - `T11` (`11` checks, Spec 6.4): Điều khiển luồng `rts_n = rx_dis | rx_done` (`P5.2`)
   - `T12` (`6` checks, Spec 6.2): Lọc xung nhiễu Start `< 0.4` bit & thu ngay khung hợp lệ (`P4.2`)
   - `T13` (`76` checks, Spec 6.2): Dung sai lệch tốc độ `±2.0%` & `±3.5%` trên chuỗi khung `8E2` nối đuôi (`B1.02`)
   - `T14` (`18` checks, Spec 6.2): Phát hiện lỗi `parity_err` (Chẵn/Lẻ) & xoá khi đọc `RXDATA` (`P4.3, P4.5`)
   - `T15` (`18` checks, Spec 6.2): Phát hiện `frame_err` ở Stop1, Stop2 và xung Break không báo `overrun` giả (`P4.4`)
   - `T16` (`11` checks, Spec 6.2): Cờ `overrun` bảo toàn `RXDATA` và cờ lỗi khung đầu tiên (`P5.1`)
   - `T17` (`18` checks, Spec 4.2 & 4.5): Khoá `CFG.tx_dis / rx_dis` & phản chiếu `STAT[5:4]` (`D3.03, D4.04`)
   - `T18` (`10` checks, Spec 7): Mặt nạ `IER` & độ trễ ngắt đăng ký `irq <= 2 pclk` (`P6.1`)
   - `T19` (`21` checks, Spec 6.5 & SI-01): `CTRL.soft_rst` huỷ khung dở, ưu tiên trên `start_tx` (`P3.4, P6.2`)
   - `T20` (`29` checks, Spec 4.3): Kích hoạt `baud_en=1` ở `BAUD = 0xFFFF` qua Tick 0 (`L=4095`) & Tick 1 (`carry=1 → L=4096`) tới `cnt ~ 515` rồi giảm động về `921,600` (`0xB001`) và `1,562,500` baud (`0x0001`) không treo (`B1.01`)
2. **Bộ 20 bài công khai gốc của học phần `SUITE=public` (`P1.1..P7.1`) trên Netlist mức cổng kèm đầy đủ 3 góc SDF `tt / ss / ff`** ([`asic/gls/run_official_public_suite_gl.py`](../asic/gls/run_official_public_suite_gl.py), hồ sơ `dv/dft/regressions/gls_core_public_suite/manifest.json`): Thực thi trọn vẹn **4 lượt** cho đủ 20 mã `P1.1..P7.1` (bao gồm `P7.1` truyền nhận song công 100 khung) trực tiếp trên `asic/syn/apb_uart_sky130_gl.v` với khung [`dv/tb/`](../dv/tb):
   - **Lượt 1 — `Functional` (`+define+FUNCTIONAL +define+UNIT_DELAY=#1`):** đạt **`20 / 20` PASS (`565,733` checks, `0` errors)** — lưu tại `dv/dft/regressions/gls_core_public_suite/summary_public_gl_sky130.csv`.
   - **Lượt 2..4 — Định thời đầy đủ 3 góc SDF `tt / ss / ff` (`-sdfmax` cho `tt/ss` và `-sdfmin` cho `ff` trên `/tb_top/dut=asic/gls/apb_uart_{tt,ss,ff}.sdf`, mô hình định thời đầy đủ `sky130_fd_sc_hd.v`, chỉ miễn `tcheck_set off` trên đúng 2 FF tầng đầu CDC `u_sync_rx.meta_q` & `u_sync_cts.meta_q`):** đạt **`60 / 60` PASS (`20/20 × 3` góc, tổng `1,697,199` checks, `0` errors, `60/60` lượt xác nhận `SDF Backannotation Successfully Completed`, `0` vi phạm timing `$setup/$hold/$recovery/$removal`)** — lưu chi tiết tại `dv/dft/regressions/gls_core_public_suite/summary_public_sdf_3corners.csv` cùng 3 nhật ký gốc `public_sdf_tt.log`, `public_sdf_ss.log`, `public_sdf_ff.log`.
