# ĐẶC TẢ KỸ THUẬT TOÀN DIỆN, VI KIẾN TRÚC & KẾ HOẠCH KIỂM CHỨNG (`apb_uart` & `tt_um_hust_apb_uart`)
**Học phần:** Thiết kế Vi mạch số (ET4030) — Trường Điện - Điện tử, Đại học Bách khoa Hà Nội (HUST)  
**Đề tài:** Bộ truyền nhận nối tiếp không đồng bộ chuẩn bus AMBA APB4 (`apb_uart`) & Vỏ bọc ASIC Tiny Tapeout `sky130A` (`tt_um_hust_apb_uart`)  
**Phiên bản Đặc tả:** Hợp nhất Chuẩn 1.1 & 1.2 (`02-SPEC-APB-UART-DDAS.md`, `SI-01..SI-22`, `30` đính chính kỹ thuật & Tiêu chí chấm `03-tieu-chi-cham.md`)  
**Tần số Xung nhịp Hệ thống:** `pclk = 25.0 MHz` (`T_pclk = 40.0 ns`), một miền xung nhịp đồng bộ duy nhất  
**Công nghệ Đích:** `SkyWater 130 nm` (`sky130A` / thư viện cell chuẩn `sky130_fd_sc_hd`), kích thước khuôn **1 ô `1×1` Tiny Tapeout (`161.00 × 111.52 µm`)**

---

## MỤC LỤC
1. [Tổng quan Hệ thống & Luồng Thiết kế – Kiểm chứng (`G1 → G9`)](#1-tổng-quan-hệ-thống--luồng-thiết-kế--kiểm-chứng-g1--g9)
2. [Đặc tả Giao diện Cấp Cổng, Hợp đồng Reset & Đồng bộ Miền Xung nhịp (`CDC`)](#2-đặc-tả-giao-diện-cấp-cổng-hợp-đồng-reset--đồng-bộ-miền-xung-nhịp-cdc)
3. [Phân rã Vi kiến trúc & Ngân sách Tài nguyên Phần cứng (`Flip-Flop` & Diện tích)](#3-phân-rã-vi-kiến-trúc--ngân-sách-tài-nguyên-phần-cứng-flip-flop--diện-tích)
4. [Đặc tả Bản đồ 7 Thanh ghi (`0x000..0x018`), Làn Byte `pstrb[3:0]` & Giải thích Đặc tả (`SI-01..SI-22`)](#4-đặc-tả-bản-đồ-7-thanh-ghi-0x0000x018-làn-byte-pstrb30--giải-thích-đặc-tả-si-01si-22)
5. [Đặc tả Giao thức Bus AMBA APB4 & Logic Xét lỗi Tổ hợp `pslverr` (`E1..E5`)](#5-đặc-tả-giao-thức-bus-amba-apb4--logic-xét-lỗi-tổ-hợp-pslverr-e1e5)
6. [Đặc tả Toán học Bộ Tạo Baud Phân số 16-bit Q12.4 (`baud_gen.v`)](#6-đặc-tả-toán-học-bộ-tạo-baud-phân-số-16-bit-q124-baud_genv)
7. [Đặc tả Vi kiến trúc Bộ Phát `uart_tx.v` & Điều khiển Luồng `cts_n`](#7-đặc-tả-vi-kiến-trúc-bộ-phát-uart_txv--điều-khiển-luồng-cts_n)
8. [Đặc tả Vi kiến trúc Bộ Thu `uart_rx.v`, Lọc Nhiễu, Dung sai Baud & Điều khiển Luồng `rts_n`](#8-đặc-tả-vi-kiến-trúc-bộ-thu-uart_rxv-lọc-nhiễu-dung-sai-baud--điều-khiển-luồng-rts_n)
9. [Đặc tả Ngắt Đăng ký `irq` & Cơ chế Reset Mềm `CTRL.soft_rst`](#9-đặc-tả-ngắt-đăng-ký-irq--cơ-chế-reset-mềm-ctrlsoft_rst)
10. [Đặc tả Cầu Chuyển đổi `spi2apb.v` (56-bit SPI Mode 0) & Giải pháp Firmware PIO trên RP2040/RP2350](#10-đặc-tả-cầu-chuyển-đổi-spi2apbv-56-bit-spi-mode-0--giải-pháp-firmware-pio-trên-rp2040rp2350)
11. [Đặc tả Ràng buộc Tổng hợp, Kiểm tra Tĩnh (`Q1..Q7`), STA Đa góc (`E7–E8`), LEC (`EQY`), Vật lý `LibreLane` & GLS](#11-đặc-tả-ràng-buộc-tổng-hợp-kiểm-tra-tĩnh-q1q7-sta-đa-góc-e7e8-lec-eqy-vật-lý-librelane--gls)
12. [Kế hoạch Kiểm chứng Toàn diện (`62` Yêu cầu `R01..R62`), `16` SVA, Ma trận Truy vết & Đột biến (`15/15` Mutants)](#12-kế-hoạch-kiểm-chứng-toàn-diện-62-yêu-cầu-r01r62-16-sva-ma-trận-truy-vết--đột-biến-1515-mutants)

---

## 1. Tổng quan Hệ thống & Luồng Thiết kế – Kiểm chứng (`G1 → G9`)

### 1.1 Mục tiêu Thiết kế
Dự án xây dựng hoàn chỉnh từ mức **Đặc tả Vi kiến trúc → Mã nguồn RTL Verilog-2001 → Kiểm chứng Hộp đen SystemVerilog (`dv/`) & Cocotb (`test/`) → Tổng hợp Logic & Kiểm chứng Tương đương Hình thức (`Yosys + EQY`) → Phân tích Định thời Tĩnh Đa góc (`OpenSTA`) → Thiết kế Vật lý `RTL-to-GDSII` (`LibreLane` / `OpenROAD`) → Mô phỏng Mức cổng có SDF (`GLS`)** cho hai cấp độ đóng gói:
1. **Lõi IP Chuẩn `apb_uart` (`rtl/`):** Giao tiếp trực tiếp với bus AMBA APB4 32-bit (`0` chu kỳ đợi, `pready = 1`) với đúng **16 cổng bắt buộc** của Đặc tả 1.1 / 1.2 để chạy bộ kiểm chứng tự động 128 bài (`20 P + 108 H`) của Ban tổ chức.
2. **Vỏ bọc ASIC Tiny Tapeout `tt_um_hust_apb_uart` (`wrapper/`):** Tích hợp cầu chuyển đổi `spi2apb` (SPI Slave Mode 0 khung 56 bit $\rightarrow$ APB4 Master) cùng lõi `apb_uart` vào khuôn mẫu chuẩn 24 chân của Tiny Tapeout trên **1 ô `1×1` (`161.00 × 111.52 µm`)** công nghệ `sky130A`.

### 1.2 Lộ trình 9 Cổng Kỹ thuật (`G1 → G9`) & Phân Tách Rõ Cổng `G5` (DFT) Với `Phần D2` (Mutation)

```mermaid
flowchart LR
    G1["G1: Đặc tả & Testplan<br/>(62 yêu cầu R01..R62)"] --> G2["G2: RTL Sạch & Lint Q1..Q7<br/>(0 Warning, 0 Latch)"]
    G2 --> G3["G3: Kiểm chứng RTL & Formal<br/>(Hidden 108/108, FPV 63/63,<br/>Cov D1 = 98.93% / 100% Reachable)"]
    G3 --> G4["G4: Tổng hợp Yosys & EQY<br/>(45/45 Core + 77/77 Wrapper)"]
    G3 --> D2["Phần D2: Diệt Đột biến<br/>(15/15 Mutants = 100%)"]
    G4 --> G5["G5: Gate-Level Scan + ATPG<br/>(181 Scan FF, TC = 99.24%)"]
    G5 --> G6["G6: OpenSTA 3 Góc<br/>(E7 & E8, Setup/Hold > 0)"]
    G6 --> G7["G7: LibreLane 1x1 Tile<br/>(80/80 bước, 1,412 stdcells, 9 góc)"]
    G7 --> G8["G8: GLS + SDF Đa Góc<br/>(Core + Public + G5 + ATPG)"]
    G8 --> G9["G9: Signoff DRC/LVS/GDS<br/>& Báo cáo Phần E"]
```

---

## 2. Đặc tả Giao diện Cấp Cổng, Hợp đồng Reset & Đồng bộ Miền Xung nhịp (`CDC`)

### 2.1 Giao diện 16 Cổng Bắt buộc của Lõi `apb_uart` ([`rtl/apb_uart.v`](../rtl/apb_uart.v))

Mô-đun đỉnh của lõi IP bắt buộc mang tên `apb_uart` và có **đúng 16 cổng chuẩn** với tên, hướng và độ rộng bit không được phép sai lệch (mọi cổng dư thừa sẽ làm bộ chấm tự động `files_hidden.f` báo lỗi biên dịch; khi đóng gói vỏ ASIC Tiny Tapeout `tt_um_hust_apb_uart`, các khối con của lõi được ghép trực tiếp cùng `spi2apb` để xuất thêm các cờ trạng thái ra chân quan sát mà không cần sửa đổi giao diện 16 cổng của `apb_uart`):

| STT | Tên cổng | Hướng | Độ rộng | Miền xung nhịp | Mức nghỉ / Khi `presetn = 0` | Đặc tả chức năng & Ràng buộc giao thức |
| :-: | :--- | :---: | :---: | :---: | :---: | :--- |
| 1 | `pclk` | `input` | `1` | Gốc (`25 MHz`) | — | Xung nhịp hệ thống duy nhất (`T = 40.0 ns`), mọi thanh ghi hoạt động tại sườn lên `posedge pclk`. |
| 2 | `presetn` | `input` | `1` | Bất đồng bộ cạnh xuống | `0` (Tích cực mức thấp) | Reset phần cứng bất đồng bộ tích cực mức thấp (`negedge presetn`). Giữ `presetn = 0` tối thiểu `2` chu kỳ `pclk` để khởi tạo toàn bộ mạch. |
| 3 | `psel` | `input` | `1` | Đồng bộ `pclk` | `0` | Tín hiệu chọn thiết bị APB4 Completer. Bật lên `1` ở pha Setup và giữ `1` sang pha Access. |
| 4 | `penable` | `input` | `1` | Đồng bộ `pclk` | `0` | Tín hiệu định thời pha Access của APB4 (`psel && !penable` = Setup; `psel && penable` = Access). |
| 5 | `pwrite` | `input` | `1` | Đồng bộ `pclk` | `0` | Hướng giao dịch APB4: `1` = Ghi (`Write`), `0` = Đọc (`Read`). Giữ ổn định suốt Setup và Access. |
| 6 | `paddr` | `input` | `[11:0]` | Đồng bộ `pclk` | `12'h000` | Địa chỉ byte 12-bit trên bus APB4. Bắt buộc giải mã đủ cả 12 bit `paddr[11:0]` (không được chỉ cắt `paddr[4:2]`). |
| 7 | `pstrb` | `input` | `[3:0]` | Đồng bộ `pclk` | `4'b0000` | Mặt nạ chọn làn byte ghi APB4 (`pstrb[k] = 1` cho phép cập nhật `pwdata[8k+7 : 8k]`). Khi đọc (`pwrite = 0`), master phát `pstrb = 4'b0000` và DUT không phụ thuộc `pstrb`. |
| 8 | `pwdata` | `input` | `[31:0]` | Đồng bộ `pclk` | `32'h0000_0000` | Dữ liệu ghi 32-bit từ APB4 Master. Các bit `[31:16]` không dùng phải được gom vào dây khử cảnh báo `unused_ok`. |
| 9 | `pready` | `output` | `1` | Đồng bộ `pclk` | **`1'b1`** | Tín hiệu sẵn sàng kết thúc pha Access. **Gán cứng `1'b1` (`0` wait-state)** trong mọi chu kỳ kể cả khi `presetn = 0`. |
| 10 | `pslverr` | `output` | `1` | Tổ hợp có cổng `presetn` | **`1'b0`** | Cờ báo lỗi giao dịch APB4 (`E1..E5`). **Chỉ được phép bằng `1` khi `presetn && psel && penable`** (`SI-22`, `ap_pslverr_only_access`, `ap_pslverr_zero_in_reset`). |
| 11 | `prdata` | `output` | `[31:0]` | Tổ hợp sạch X/Z | **`32'h0000_0000`** | Dữ liệu đọc 32-bit trả về APB4 Master. Khi không đọc hợp lệ hoặc địa chỉ lỗi `E1`, trả về `32'h0000_0000` (không bao giờ xuất `X` hoặc `Z`). |
| 12 | `rx` | `input` | `1` | Bất đồng bộ | `1'b1` (Mark) | Đường dữ liệu nối tiếp nhận vào từ thiết bị ngoài. Phải đi qua bộ đồng bộ `sync_2ff #(.RESET_VALUE(1'b1))`. |
| 13 | `cts_n` | `input` | `1` | Bất đồng bộ | `1'b1` (Không cho phát) | Tín hiệu điều khiển luồng Clear-To-Send tích cực mức thấp (`0` = được phép phát). Phải đi qua `sync_2ff #(.RESET_VALUE(1'b1))`. |
| 14 | `tx` | `output` | `1` | Đồng bộ `pclk` (FF) | **`1'b1`** (Mark) | Đường dữ liệu nối tiếp phát ra từ Flip-Flop `tx` của `uart_tx`. Khi nghỉ, khi `presetn = 0`, khi `soft_rst = 1` hoặc khi `CFG.tx_dis = 1`, `tx` luôn bằng `1`. |
| 15 | `rts_n` | `output` | `1` | Tổ hợp từ 3 FF (`rts_n_rst \| rx_dis \| rx_done`) | **`1'b1`** (Ngừng gửi) | Tín hiệu điều khiển luồng Request-To-Send tích cực mức thấp, hợp tuyển từ 3 thanh ghi không gai. Bằng **`1`** trong suốt `presetn = 0` và ngay sau `soft_rst = 1` (nhờ `rts_n_rst = 1`); chuyển sang `rx_dis \| rx_done` ở sườn lên `pclk` đầu tiên sau khi nhả reset (`SI-09`). |
| 16 | `irq` | `output` | `1` | Đồng bộ `pclk` (FF) | **`1'b0`** | Tín hiệu yêu cầu ngắt gộp tích cực mức cao, xuất trực tiếp từ Flip-Flop trong `apb_regs` (trễ `1` chu kỳ `pclk ≤ 2 pclk`). |

> [!IMPORTANT]
> **Hợp đồng Reset Cấp Cổng (`SI-09`, `SI-22`, `H1.04`):**
> 1. Trong suốt thời gian `presetn = 0` (kể cả khi `psel = 1, penable = 1` đang giữ ở mức cao giữa một giao dịch APB bị cắt ngang bởi reset): `tx = 1`, `rts_n = 1`, `irq = 0`, **`pslverr = 0`**, `pready = 1`. Để đảm bảo `pslverr = 0` tức thì ngay khi `presetn` hạ xuống `0` mà không tạo đường tổ hợp từ `presetn` vào logic ghi thanh ghi, [`rtl/apb_regs.v`](../rtl/apb_regs.v#L93) thực hiện cổng hóa trực tiếp tại đầu ra: `assign pslverr = pslverr_int & presetn;`.
> 2. Ngay tại sườn lên của `presetn` (`$rose(presetn)` — được kiểm bởi SVA `ap_reset_outputs`): do các Flip-Flop vừa giữ giá trị reset bất đồng bộ, tại thời điểm kiểm đầu tiên `tx == 1`, `rts_n == 1`, `irq == 0`. Ở sườn lên `pclk` kế tiếp (sau `1` chu kỳ `pclk ≤ 2 pclk`), vì `CFG.rx_dis = 0` và `STAT.rx_done = 0`, `rts_n` tự động hạ xuống `0` để báo sẵn sàng nhận dữ liệu.

### 2.2 Giao diện 24 Chân Chuẩn Tiny Tapeout của Vỏ `tt_um_hust_apb_uart` ([`rtl/wrapper/tt_um_hust_apb_uart.v`](../rtl/wrapper/tt_um_hust_apb_uart.v))

Theo Mục 2 và Mục 11 Đặc tả 1.1, mô-đun đỉnh nộp lên Tiny Tapeout có tên `tt_um_hust_apb_uart` và ánh xạ chính xác các chân như sau:

| Nhóm chân Tiny Tapeout | Chân con | Hướng | Tín hiệu ánh xạ trong thiết kế | Quy tắc bắt buộc khi tổng hợp & P&R |
| :--- | :---: | :---: | :--- | :--- |
| **Hệ thống** | `clk` | `input` | `pclk` (`25 MHz`) | Kết nối trực tiếp vào mạng clock duy nhất cho cả `spi2apb` và lõi UART. |
| **Hệ thống** | `rst_n` | `input` | `presetn` | Reset bất đồng bộ tích cực mức thấp. |
| **Hệ thống** | `ena` | `input` | *(Luôn bằng `1` khi chip được chọn)* | Không dùng trong logic; đưa vào `_unused_ok` để khử cảnh báo Verilator `UNUSED`. |
| **Đầu vào chuyên dụng `ui_in[7:0]`** | `ui_in[0]` | `input` | `rx` | Đường thu UART nối tiếp (qua `sync_2ff`, `RESET_VALUE = 1`). |
| | `ui_in[1]` | `input` | `cts_n` | Tín hiệu điều khiển luồng Clear-To-Send tích cực mức thấp (qua `sync_2ff`, `RESET_VALUE = 1`). |
| | `ui_in[2]` | `input` | `spi_cs_n` | Chân chọn chip SPI Slave tích cực mức thấp (qua `sync_2ff`, `RESET_VALUE = 1`). |
| | `ui_in[3]` | `input` | `spi_sclk` | Xung nhịp SPI Mode 0, $f_{\text{SCLK}} \le 2.5\text{ MHz}$ (qua `sync_2ff`, `RESET_VALUE = 0`). |
| | `ui_in[4]` | `input` | `spi_mosi` | Dữ liệu nối tiếp Master-Out Slave-In (qua `sync_2ff`, `RESET_VALUE = 0`). |
| | `ui_in[5]` | `input` | `scan_en` *(DFT G5)* | Cho phép dịch chuỗi quét khi `test_mode = 1` (`scan_shift_en = test_mode & scan_en`). |
| | `ui_in[6]` | `input` | `scan_in` *(DFT G5)* | Dữ liệu nối tiếp dịch vào phần tử đầu chuỗi `S[0]` (`u_spi2apb.sclk_prev`). |
| | `ui_in[7]` | `input` | `test_mode` *(DFT G5)* | Chọn chế độ kiểm thử sản xuất (`0` = cách ly hoàn toàn DFT; `1` = bật chuỗi quét `N = 181` FF). |
| **Đầu ra chuyên dụng `uo_out[7:0]`** | `uo_out[0]` | `output` | `tx` | Đường phát UART nối tiếp (mặc định mức nghỉ = `1`). |
| | `uo_out[1]` | `output` | `rts_n` | Tín hiệu Request-To-Send tích cực mức thấp (`rts_n_rst \| rx_dis \| rx_done`, reset = `1`). |
| | `uo_out[2]` | `output` | `spi_miso` | Dữ liệu nối tiếp Master-In Slave-Out (từ `spi2apb`; khi `spi_cs_n = 1` xuất `0`). |
| | `uo_out[3]` | `output` | `tx_done` | Bản sao trực tiếp của cờ `STAT[0]` phục vụ quan sát phần cứng nhanh. |
| | `uo_out[4]` | `output` | `rx_done` | Bản sao trực tiếp của cờ `STAT[1]` phục vụ quan sát phần cứng nhanh. |
| | `uo_out[5]` | `output` | `parity_err` | Bản sao trực tiếp của cờ `STAT[2]` phục vụ quan sát phần cứng nhanh. |
| | `uo_out[6]` | `output` | `irq` | Đường yêu cầu ngắt gộp tích cực mức cao (xuất từ Flip-Flop). |
| | `uo_out[7]` | `output` | **`scan_out`** *(DFT G5)* | Xuất `S[180]` (`u_uart_rx.rts_n_rst`) khi dịch quét `ui_in[7:5] = 1_x_1` và `Obs-XOR` khi chụp `ui_in[7:5] = 1_x_0`; **buộc cứng `1'b0`** ở chế độ thường `test_mode = 0`. |
| **Chân hai chiều `uio[7:0]`** | `uio_in[7:0]` *(riêng `uio_in[0] = dft_loc_icg_ovr` chỉ kích hoạt vượt quyền ICG khi `ui_in[7] = test_mode = 1` qua cổng cắt chuỗi zero-crowbar `and2_1`; khi `test_mode = 0` toàn bộ `uio_in[7:0]` không dùng và `uio_oe = 8'h00`)* | `input` | *(Không sử dụng)* | Đưa vào `_unused_ok` để khử cảnh báo `UNUSED`. |
| | `uio_out[7:0]` | `output` | **`8'b0000_0000`** | **Bắt buộc gán cứng `8'b0000_0000`**. |
| | `uio_oe[7:0]` | `output` | **`8'b0000_0000`** | **Bắt buộc gán cứng `8'b0000_0000`** (đặt toàn bộ 8 chân `uio` ở chế độ Input). |

> [!WARNING]
> **Quy tắc Cấm Trỏ Xuyên Phân cấp (`No Hierarchical Reference`):**
> Vỏ `tt_um_hust_apb_uart` hoàn toàn **không được viết `u_apb_uart.tx_done` hay `u_apb_uart.u_regs.rx_done`**, vì khi Yosys/LibreLane thực hiện làm phẳng (`flatten`) netlist mức cổng để chạy P&R và GLS (`GATES=yes`), các tên phân cấp nội bộ sẽ biến mất hoặc đổi tên. Trong [`rtl/wrapper/tt_um_hust_apb_uart.v`](../rtl/wrapper/tt_um_hust_apb_uart.v), vỏ bọc khởi tạo trực tiếp cầu `u_spi2apb` cùng các mô-đun con của lõi (`u_sync_rx`, `u_sync_cts`, `u_apb_regs`, `u_baud_gen`, `u_uart_tx`, `u_uart_rx`) để nối tường minh `tx_done`, `rx_done`, `parity_err` ra `uo_out[5:3]` đồng thời giữ `apb_uart.v` khóa cứng đúng 16 cổng chuẩn.

### 2.3 Quy tắc Miền Xung nhịp Duy nhất & Bộ Đồng bộ 2 Flip-Flop ([`rtl/sync_2ff.v`](../rtl/sync_2ff.v))

1. **Một miền xung nhịp duy nhất (`Single Clock Domain`):**
   - Toàn bộ Flip-Flop trong `apb_uart` và `tt_um_hust_apb_uart` chỉ được kích hoạt bởi đúng một cạnh xung nhịp `posedge pclk` (và reset bất đồng bộ `negedge presetn`).
   - Xung `tick` từ `baud_gen` và xung `sclk_rise` / `sclk_fall` từ `spi2apb` chỉ được phép dùng làm tín hiệu cho phép (`if (tick)` / `if (sclk_rise)`) bên trong khối `always @(posedge pclk ...)`. Tuyệt đối không dùng tín hiệu chia tần hay cổng tổ hợp làm xung nhịp cho bất kỳ Flip-Flop nào.
2. **Cấu trúc Bộ Đồng bộ 2-FF (`sync_2ff.v`):**
   - Mọi tín hiệu đi từ thế giới bên ngoài không đồng bộ với `pclk` (`rx`, `cts_n`, `spi_cs_n`, `spi_sclk`, `spi_mosi`) bắt buộc đi qua 2 tầng D-Flip-Flop nối tiếp (`meta_q -> sync_out`) có thuộc tính `(* ASYNC_REG = "TRUE" *)` trước khi tham gia vào bất kỳ phép toán tổ hợp hay FSM nào.
   - Giá trị `RESET_VALUE` của `sync_2ff` phải khớp với trạng thái nghỉ (Idle) của từng đường dây nhằm ngăn chặn việc tạo ra cạnh chuyển mức giả ngay sau khi nhả reset:
     - `rx`, `cts_n`, `spi_cs_n`: `RESET_VALUE = 1'b1`.
     - `spi_sclk`, `spi_mosi`: `RESET_VALUE = 1'b0` (do SPI Mode 0 có `CPOL = 0`).
3. **Bảo vệ `sync_2ff` khi thực thi `CTRL.soft_rst = 1`:**
   - Khi phần mềm ghi `CTRL.soft_rst = 1`, tín hiệu `soft_rst` **không được phép** nối vào chân reset của `sync_2ff`. Lý do: nếu thiết bị ngoài đang giữ đường `rx = 0` (trạng thái Break kéo dài) hoặc giữ `cts_n = 0`, việc ép `sync_2ff` về `1` bằng `soft_rst` sẽ tạo ra một sườn xuống giả `1 → 0` trên `rx_sync` ở chu kỳ `pclk` kế tiếp, làm `uart_rx` tưởng nhầm có bit Start mới và thu một khung rác `0x00` kèm `frame_err = 1` (`H6.05` / `SH6.01`).

---

## 3. Phân rã Vi kiến trúc & Ngân sách Tài nguyên Phần cứng (`Flip-Flop` & Diện tích)

### 3.1 Sơ đồ Khối Vi kiến trúc Toàn Hệ thống

```mermaid
flowchart TB
    subgraph WRAP["Vỏ Tiny Tapeout Hậu-DFT: tt_um_hust_apb_uart (1 ô 1x1 = 161.00 x 111.52 µm, 191 DFF sau PnR: 181 Scan + 10 CDC)"]
        direction LR
        subgraph SPI_BLK["Cầu SPI -> APB4: spi2apb.v (56 DFF: 50 Scan + 6 CDC)"]
            S_SYNC["3x sync_2ff<br/>spi_cs_n (RST=1)<br/>spi_sclk (RST=0)<br/>spi_mosi (RST=0)"]
            S_EDGE["Phát hiện cạnh<br/>sclk_prev<br/>sclk_rise / sclk_fall"]
            S_FSM["FSM 3 trạng thái trên {psel, penable}<br/>2'b00=IDLE, 2'b10=SETUP,<br/>2'b11=ACCESS<br/>bit_cnt[5:0], data_sr[31:0]<br/>rw_reg, addr_idx_reg[3:0],<br/>cmd_err_reg, pslverr_lat, miso_q"]
            S_SYNC --> S_EDGE --> S_FSM
        end

        subgraph CORE["Lõi Chuẩn 16 Cổng apb_uart.v (135 FF tổng hợp / 921 ô = 7,778.71 µm²)"]
            direction TB
            C_SYNC["2x sync_2ff (4 FF CDC)<br/>u_sync_rx (RST=1)<br/>u_sync_cts (RST=1)"]
            C_REGS["apb_regs.v (47 FF Scan)<br/>Giải mã One-Hot sel_*, đọc AND-OR<br/>7 thanh ghi, xét lỗi E1..E5<br/>Ưu tiên soft_rst, thanh ghi irq"]
            C_BAUD["baud_gen.v (17 FF Scan)<br/>cnt[11:0], acc[3:0], tick<br/>So sánh 13-bit cnt_nxt >= len"]
            C_TX["uart_tx.v (25 FF Scan tổng hợp)<br/>FSM 6 trạng thái, mask 1 AND2+1 OR2<br/>last_idx[2]=1 gộp hằng, đợi cts_n"]
            C_RX["uart_rx.v (42 FF Scan tổng hợp)<br/>FSM 5 trạng thái, lọc nhiễu <0.4 bit<br/>Bỏ phiếu 3 mẫu tick 6-7-8, rts_n"]

            C_SYNC -->|"rx_sync"| C_RX
            C_SYNC -->|"cts_n_sync"| C_TX
            C_REGS -->|"div_int[11:0], div_frac[3:0], soft_rst"| C_BAUD
            C_BAUD -->|"tick (16x Baud)"| C_TX
            C_BAUD -->|"tick (16x Baud)"| C_RX
            C_REGS -->|"tx_data[7:0], start_tx, CFG[5:0], soft_rst"| C_TX
            C_TX -->|"tx_done, tx"| C_REGS
            C_REGS -->|"CFG[6:0], rx_done, soft_rst"| C_RX
            C_RX -->|"rx_in_data[7:0], rx_in_valid,<br/>parity_err, frame_err, rx_busy, rts_n"| C_REGS
        end

        S_FSM <==>|"Bus APB4 nội bộ 32-bit<br/>(psel, penable, pwrite, paddr[11:0],<br/>pstrb[3:0], pwdata[31:0], prdata[31:0],<br/>pready=1, pslverr)"| C_REGS
    end
```

### 3.2 Ngân sách Flip-Flop Chi tiết Từng Mô-đun (Lõi `apb_uart` & Vỏ ASIC Hậu-DFT)

Ngân sách Flip-Flop của từng mô-đun trong lõi `apb_uart` (`135` DFF tổng hợp, `921` cell `sky130_fd_sc_hd`, `7 778.71 µm²`) và toàn chip `tt_um_hust_apb_uart` (`181` Scan FF + `10` CDC FF = `191` DFF trên khuôn `1×1` `161.00 × 111.52 µm`, mật độ `73.57%`):

| Mô-đun | Tệp nguồn | Kê khai chính xác từng thanh ghi Flip-Flop trong RTL | Số bit RTL | Số DFF sau Yosys | Ghi chú tối ưu hóa & Phân rã chuỗi quét G5 |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **Đồng bộ CDC lõi** | [`rtl/sync_2ff.v`](../rtl/sync_2ff.v) (`×2`) | `u_sync_rx`: `meta_q(1) + sync_out(1)`; `u_sync_cts`: `meta_q(1) + sync_out(1)` | `4` | **`4`** (`4 × dfstp_1`) | Loại trừ chủ đích khỏi chuỗi quét theo `Q6` để bảo vệ MTBF chống siêu ổn định. |
| **Bộ chia Baud** | [`rtl/baud_gen.v`](../rtl/baud_gen.v) | `cnt[11:0](12) + acc[3:0](4) + tick(1)` | `17` | **`17`** (`17` Scan FF) | Dùng bộ đếm tiến 12-bit + so sánh tổ hợp 13-bit thay vì bộ đếm 32-bit/13-bit; `17/17` FF chuyển sang `sdfrtp_1` ở mức cổng. |
| **Bộ phát UART** | [`rtl/uart_tx.v`](../rtl/uart_tx.v) | `state[2:0](3) + tick_cnt[3:0](4) + bit_idx[2:0](3) + shreg[7:0](8) + par_en_r(1) + parity_bit(1) + stop2_r(1) + last_idx[2:0](3) + tx(1) + tx_done(1)` | `26` | **`25`** (`25` Scan FF) | Chuẩn hoá reset `last_idx <= 3'd4` khớp `{1'b1, data_bits}` giúp Yosys gộp hằng số `last_idx[2]=1` (`conb_1.HI`) còn `25` Scan FF (`23 sdfrtp_1 + 2 sdfstp_1`). |
| **Bộ thu UART** | [`rtl/uart_rx.v`](../rtl/uart_rx.v) | `state[2:0](3) + rx_prev(1) + rts_n_rst(1) + tick_count[3:0](4) + sample_d2(1) + sample_d1(1) + bit_index[2:0](3) + last_bit[2:0](3) + data_work[7:0](8) + parity_acc(1) + parity_err_work(1) + frame_err_work(1) + parity_en_q(1) + parity_type_q(1) + stop_two_q(1) + second_stop(1) + rx_data[7:0](8) + rx_valid(1) + parity_err(1) + frame_err(1)` | `43` | **`42`** (`42` Scan FF) | Bit `last_bit[2]` luôn bằng `1` (`conb_1.HI`) còn `42` Scan FF (`38 sdfrtp_1 + 4 sdfstp_1`); bỏ nhánh chết `S_STOP->S_START` đạt `100%` FSM Transition Coverage. |
| **Thanh ghi APB4** | [`rtl/apb_regs.v`](../rtl/apb_regs.v) | `txdata_reg[7:0](8) + rxdata_reg[7:0](8) + cfg_reg[6:0](7) + baud_reg[15:0](16) + ier_reg[2:0](3) + rx_done_reg(1) + parity_err_reg(1) + frame_err_reg(1) + overrun_reg(1) + irq(1)` | `47` | **`47`** (`47` Scan FF) | Chỉ lưu đúng các trường bit hữu ích (`42 sdfrtp_1 + 5 sdfstp_1`), giải mã One-Hot `sel_*` + đọc `AND-OR` + 2 mux cờ 1-bit `E5`. |
| **Tổng Lõi `apb_uart`** | [`rtl/apb_uart.v`](../rtl/apb_uart.v) | `4 + 17 + 26 + 43 + 47 = 137` bit RTL (**`135` DFF vật lý: `120 dfrtp_1 + 15 dfstp_1`** = `131` non-CDC + `4` CDC) | `137` | **`135`** | Lõi sản phẩm sạch: **`921` ô `sky130_fd_sc_hd` = `7 778.71 µm²`**, `0` latches, `0` ô cấm. |
| **Cầu SPI $\rightarrow$ APB4** | [`rtl/wrapper/spi2apb.v`](../rtl/wrapper/spi2apb.v) | `3 × sync_2ff(6 CDC) + sclk_prev(1) + psel(1) + penable(1) + pwrite(1) + bit_cnt[5:0](6) + rw_reg(1) + addr_idx_reg[3:0](4) + cmd_err_reg(1) + data_sr[31:0](32) + pslverr_lat(1) + miso_q(1)` | `56` | **`56`** (`50` Scan + `6` CDC) | Mã hoá 3 trạng thái APB4 trên `{psel, penable}` (`-2` FF) và hợp nhất thanh ghi dịch 32-bit `data_sr[31:0]`, tiết kiệm `50` DFF. |
| **Tổng Toàn Chip Hậu-DFT** | [`src/tt_um_hust_apb_uart.v`](../src/tt_um_hust_apb_uart.v) | Lõi `apb_uart` (`135` DFF) + Cầu `spi2apb` (`56` DFF) = **`181` Scan FF (`170 sdfrtp_1 + 11 sdfstp_1`) + `10` FF CDC (`4 dfrtp_1 + 6 dfstp_1`)** | `193` (`191` hiệu dụng) | **`191`** (`181` Scan + `10` CDC) | Trước P&R (`E7`): **`1 001` cells (`10 998.05 µm²`; `src/` pre-OpenROAD: `966` cells)**. Sau P&R LibreLane: **`1 412` stdcells (`12 134.1 µm²` = `73.57%` vùng lõi `16 493.3 µm²`; cộng `927` `fill/decap` = `2 339` thực thể vật lý)**. |

---

## 4. Đặc tả Bản đồ 7 Thanh ghi (`0x000..0x018`), Làn Byte `pstrb[3:0]` & Giải thích Đặc tả (`SI-01..SI-22`)

### 4.1 Bảng Tổng quan 7 Thanh ghi (`paddr[11:0]`)

Không gian địa chỉ APB4 rộng 12 bit (`0x000` đến `0xFFC`). Chỉ đúng **7 địa chỉ căn 4 byte (`paddr[1:0] == 2'b00` và `paddr[11:5] == 7'd0`, `paddr[4:2] <= 3'd6`)** dưới đây là hợp lệ. Mọi bit dự phòng (`rfu`) khi đọc trả về `0`, khi ghi bị bỏ qua.

| Địa chỉ `paddr[11:0]` | Tên thanh ghi | Quyền | Giá trị Reset (`presetn=0` / `soft_rst=1`) | Các làn `pstrb` có bit hiệu lực | Tác vụ phần cứng đặc biệt khi Đọc / Ghi hợp lệ (`pslverr = 0`) |
| :---: | :--- | :---: | :---: | :---: | :--- |
| `0x000` | **`TXDATA`** | `RW` | `0x0000_0000` | `pstrb[0]` (`[7:0]`) | Lưu byte dữ liệu sắp phát. Ghi không tự kích hoạt phát (phải ghi `CTRL.start_tx = 1`). |
| `0x004` | **`RXDATA`** | `RO` | `0x0000_0000` | *(Không cho phép ghi — lỗi **E2**)* | Đọc ở pha Access (`psel && penable && !pwrite`) trả về byte thu hợp lệ đầu tiên chưa đọc và **tự động xoá cả 4 cờ `rx_done, parity_err, frame_err, overrun` về `0` ở sườn lên `pclk` kết thúc pha Access**. |
| `0x008` | **`CFG`** | `RW` | `0x0000_0000` | `pstrb[0]` (`[6:0]`) | Cấu hình khung (`5..8` bit, `1..2` Stop, Parity) và cờ khoá `tx_dis`, `rx_dis`. Mặc định sau reset: **`5N1`, `tx_dis = 0`, `rx_dis = 0`**. |
| `0x00C` | **`CTRL`** | `RW` (`W1P`) | `0x0000_0000` | `pstrb[0]` (`[0] start_tx`), `pstrb[1]` (`[8] soft_rst`) | Các bit điều khiển tạo xung 1 chu kỳ `pclk` rồi tự xoá về `0`. **Đọc `CTRL` luôn trả về `0x0000_0000` với `pslverr = 0`**. |
| `0x010` | **`STAT`** | `RO` | **`0x0000_0001`** | *(Không cho phép ghi — lỗi **E2**)* | Phản ánh 8 cờ trạng thái thời gian thực (`tx_done = 1` sau reset). **Đọc `STAT` không làm thay đổi hay xoá bất kỳ cờ nào**. |
| `0x014` | **`BAUD`** | `RW` | **`0x0000_900D`** | `pstrb[0]` (`[7:0]`), `pstrb[1]` (`[15:8]`) | Hệ số chia baud phân số Q12.4 (`div_int[11:0] = 13`, `div_frac[3:0] = 9` $\Rightarrow$ mặc định **`115 200` baud** @ `25 MHz`). |
| `0x018` | **`IER`** | `RW` | `0x0000_0000` | `pstrb[0]` (`[2:0]`) | Mặt nạ cho phép 3 nguồn ngắt (`tx_done_ie`, `rx_done_ie`, `err_ie`). Được phép ghi động bất kỳ lúc nào kể cả khi TX/RX đang bận. |

### 4.2 Đặc tả Chi tiết Từng Trường Bit của 7 Thanh ghi

#### (1) `TXDATA` — Địa chỉ `0x000` (`RW`, Reset = `0x0000_0000`)
- **Bit `[7:0]` (`tx_data`, `RW`, làn `pstrb[0]`):** Dữ liệu cần phát.
  - Khi ghi hợp lệ với `pstrb[0] = 1` và `STAT.tx_done = 1`: cập nhật `tx_data <= pwdata[7:0]`.
  - Khi ghi với `pstrb[0] = 0` (ví dụ `pstrb = 4'b0000` hoặc `4'b1110`): giữ nguyên `tx_data`, **không báo lỗi `pslverr`** kể cả khi `tx_done = 0` (`SI-04`).
  - Khi đọc: trả về `{24'h00_0000, tx_data}`. Nếu khung cấu hình ít hơn 8 bit (`5/6/7` bit), thanh ghi `TXDATA` vẫn lưu và trả về đủ cả 8 bit đã ghi; việc cắt bỏ các bit cao `[7:N]` chỉ thực hiện bên trong `uart_tx` khi nạp khung phát (`SI-05`).
- **Bit `[31:8]` (`rfu`, `RO`):** Luôn đọc là `0`, ghi bị bỏ qua.

#### (2) `RXDATA` — Địa chỉ `0x004` (`RO`, Reset = `0x0000_0000`)
- **Bit `[7:0]` (`rx_data`, `RO`):** Dữ liệu nhận được từ `uart_rx`.
  - Với khung `5`, `6`, `7` bit, dữ liệu thu nằm ở các bit thấp `[N-1:0]` và các bit cao `[7:N]` luôn bằng `0`.
  - Khi đọc hợp lệ ở pha Access (`psel && penable && !pwrite && paddr == 12'h004`):
    1. Trả về `{24'h00_0000, rx_data}` hiện tại trên `prdata`.
    2. Tại sườn lên `pclk` kết thúc pha Access đó, xoá đồng thời cả 4 cờ trạng thái RX: `rx_done <= 0`, `parity_err <= 0`, `frame_err <= 0`, `overrun <= 0`. (Bản thân giá trị `rx_data` vẫn giữ nguyên cho đến khi có khung mới hợp lệ hoặc reset).
    3. **Trường hợp đua 1 chu kỳ (`Simultaneous Read & Frame Completion`):** Nếu lệnh đọc `RXDATA` diễn ra đúng vào chu kỳ `pclk` mà `uart_rx` bật `rx_in_valid = 1` (hoàn tất khung mới), `prdata` trả về byte cũ trong `rx_data`, đồng thời tại sườn lên `pclk` đó thanh ghi `rx_data` nạp luôn byte mới `rx_in_data`, đặt `rx_done <= 1`, cập nhật `parity_err <= rx_in_parity_err`, `frame_err <= rx_in_frame_err` và đặt `overrun <= 0` (không mất byte mới và không báo `overrun` oan).
- **Bit `[31:8]` (`rfu`, `RO`):** Luôn đọc là `0`.

#### (3) `CFG` — Địa chỉ `0x008` (`RW`, Reset = `0x0000_0000`)
- **Bit `[1:0]` (`data_bits`, `RW`, làn `pstrb[0]`):** Số bit dữ liệu mỗi khung UART:
  - `2'b00`: `5` bit dữ liệu (mặc định sau reset).
  - `2'b01`: `6` bit dữ liệu.
  - `2'b10`: `7` bit dữ liệu.
  - `2'b11`: `8` bit dữ liệu.
- **Bit `[2]` (`stop_bits`, `RW`, làn `pstrb[0]`):** Số bit Stop: `1'b0` = `1` bit Stop; `1'b1` = `2` bit Stop.
- **Bit `[3]` (`parity_en`, `RW`, làn `pstrb[0]`):** Cho phép bit Parity: `1'b0` = Không có bit Parity (`N`); `1'b1` = Có 1 bit Parity theo sau bit dữ liệu MSB.
- **Bit `[4]` (`parity_type`, `RW`, làn `pstrb[0]`):** Kiểu Parity (chỉ có ý nghĩa khi `parity_en = 1`, nhưng thanh ghi vẫn lưu và đọc lại đúng bit đã ghi ngay cả khi `parity_en = 0`):
  - `1'b0`: **Parity Lẻ (`Odd` / `O`)** — tổng số bit `1` của (các bit dữ liệu hợp lệ + bit parity) là một số lẻ (`parity_bit = ~(^data_masked)`).
  - `1'b1`: **Parity Chẵn (`Even` / `E`)** — tổng số bit `1` của (các bit dữ liệu hợp lệ + bit parity) là một số chẵn (`parity_bit = ^data_masked`).
- **Bit `[5]` (`tx_dis`, `RW`, làn `pstrb[0]`):** Vô hiệu hoá bộ phát (`1'b1` = khoá TX, giữ `tx = 1, tx_done = 1`; `1'b0` = cho phép TX hoạt động). Phản ánh trực tiếp lên `STAT[4]`.
- **Bit `[6]` (`rx_dis`, `RW`, làn `pstrb[0]`):** Vô hiệu hoá bộ thu (`1'b1` = khoá RX, buộc `rts_n = 1` và bỏ qua mọi sườn xuống trên `rx`; `1'b0` = cho phép RX hoạt động). Phản ánh trực tiếp lên `STAT[5]`.
- **Bit `[31:7]` (`rfu`, `RO`):** Luôn đọc là `0`, ghi bị bỏ qua.

#### (4) `CTRL` — Địa chỉ `0x00C` (`RW` tự xoá, Reset = `0x0000_0000`)
- **Bit `[0]` (`start_tx`, `W1P` tự xoá, làn `pstrb[0]`):**
  - Ghi `1` (`pstrb[0] = 1, pwdata[0] = 1`) khi `STAT.tx_done = 1` và `CFG.tx_dis = 0` (và không kèm `soft_rst = 1`) sẽ phát xung `start_tx` rộng 1 chu kỳ `pclk` sang `uart_tx`, làm `tx_done` hạ xuống `0` ở chu kỳ `pclk` kế tiếp.
  - Ghi `1` khi `STAT.tx_done = 1` nhưng `CFG.tx_dis = 1`: lệnh bị bỏ qua êm (không phát khung, `tx_done` vẫn bằng `1`, **`pslverr = 0`**, và không được lưu treo lệnh phát khi sau đó phần mềm mở lại `tx_dis = 0`).
  - Ghi `0` (`pwdata[0] = 0`) hoặc `pstrb[0] = 0`: không có tác dụng, `pslverr = 0` kể cả khi `tx_done = 0`.
- **Bit `[8]` (`soft_rst`, `W1P` tự xoá, làn `pstrb[1]`):**
  - Ghi `1` (`pstrb[1] = 1, pwdata[8] = 1`) kích hoạt xung reset mềm đồng bộ trong 1 chu kỳ `pclk`, có **quyền ưu tiên cao nhất** trong toàn bộ khối `apb_regs`.
  - Nếu trong cùng một giao dịch ghi `CTRL` vừa có `soft_rst = 1` (`pstrb[1] = 1, pwdata[8] = 1`) vừa có `start_tx = 1` (`pstrb[0] = 1, pwdata[0] = 1`), bất kể lúc đó `tx_done` đang bằng `0` hay `1`, mạch **chỉ thực hiện `soft_rst`**, huỷ bỏ `start_tx` và **không báo `pslverr` (`pslverr = 0`)** (`SI-01`).
- **Đọc `CTRL`:** Luôn trả về `32'h0000_0000` với `pslverr = 0`.

#### (5) `STAT` — Địa chỉ `0x010` (`RO`, Reset = `0x0000_0001`)
- **Bit `[0]` (`tx_done`, Reset = `1'b1`):** Bằng `1` khi bộ phát rảnh hoặc hoàn tất bit Stop cuối (hoặc khi `CFG.tx_dis = 1`); bằng `0` từ chu kỳ `pclk` ngay sau lệnh `start_tx` hợp lệ cho tới hết bit Stop cuối.
- **Bit `[1]` (`rx_done`, Reset = `1'b0`):** Bằng `1` khi có ít nhất 1 khung dữ liệu đã thu xong trong `RXDATA` (dù khung đó đúng hay bị lỗi `parity_err` / `frame_err`) mà CPU chưa đọc `RXDATA`. Tự xoá về `0` khi đọc `RXDATA` hoặc `soft_rst`.
- **Bit `[2]` (`parity_err`, Reset = `1'b0`):** Bằng `1` nếu khung đang lưu trong `RXDATA` có lỗi Parity (hoặc được chốt giữ từ một khung bị lỗi trước khi đọc `RXDATA`, nhưng khi đã có `rx_done = 1` mà xảy ra `overrun` ở khung sau thì `parity_err` của khung đầu tiên được bảo toàn, không bị khung overrun ghi đè).
- **Bit `[3]` (`rx_busy`, Reset = `1'b0`):** Bằng `1` từ khi `uart_rx` phát hiện sườn xuống bit Start hợp lệ cho tới khi lấy mẫu xong giữa bit Stop cuối cùng. Khi `rx_done` chuyển `0 → 1` ở giữa bit Stop cuối, `rx_busy` chuyển `1 → 0` ở **cùng chu kỳ `pclk` đó** (`SI-08`).
- **Bit `[4]` (`tx_dis`, Reset = `1'b0`):** Phản chiếu trực tiếp `CFG[5]`.
- **Bit `[5]` (`rx_dis`, Reset = `1'b0`):** Phản chiếu trực tiếp `CFG[6]`.
- **Bit `[6]` (`frame_err`, Reset = `1'b0`):** Bằng `1` nếu khung đang lưu trong `RXDATA` có ít nhất một bit Stop bị lấy mẫu bằng `0`. Bảo toàn giá trị của khung đầu tiên khi xảy ra `overrun`.
- **Bit `[7]` (`overrun`, Reset = `1'b0`):** Bằng `1` nếu một khung mới hoàn tất (`rx_in_valid = 1`) trong lúc `rx_done` vẫn đang bằng `1` (và không được đọc `RXDATA` ở cùng chu kỳ `pclk` đó).
- **Bit `[31:8]` (`rfu`, `RO`):** Luôn đọc là `0`.

#### (6) `BAUD` — Địa chỉ `0x014` (`RW`, Reset = `0x0000_900D`)
- **Bit `[11:0]` (`div_int`, `RW`, ghép từ `pstrb[0]` cho `[7:0]` và `pstrb[1]` cho `[11:8]`, Reset = `12'h00D = 13`):** Phần nguyên của hệ số chia baud ($1 \le \text{div\_int} \le 4095$).
- **Bit `[15:12]` (`div_frac`, `RW`, làn `pstrb[1]`, Reset = `4'h9 = 9`):** Tử số phần phân số $1/16$ của hệ số chia baud ($0 \le \text{div\_frac} \le 15$).
- **Quy tắc ghép làn byte `pstrb` khi ghi `BAUD` (`SI-03`):**
  Trong `rtl/apb_regs.v`, điều kiện `div_int == 12'h000` sau khi áp mặt nạ `pstrb[1:0]` lên `baud_reg` hiện tại được rút gọn thành tích của **2 mux cờ 1-bit `baud_b0_zero & baud_b1_zero`** (loại bỏ hoàn toàn bus mux trung gian 12-bit):
  ```verilog
  wire baud_b0_zero = pstrb[0] ? (pwdata[7:0]  == 8'd0) : (baud_reg[7:0]  == 8'd0);
  wire baud_b1_zero = pstrb[1] ? (pwdata[11:8] == 4'd0) : (baud_reg[11:8] == 4'd0);
  wire err_e5       = pwrite & sel_baud & baud_b0_zero & baud_b1_zero;
  ```
  Vì `baud_reg[11:0]` tại trạng thái hợp lệ luôn khác `0`, nên khi `pstrb[1:0] == 2'b00`, `baud_b0_zero & baud_b1_zero` tự động bằng `0`; ngược lại nếu `(pstrb[0] || pstrb[1])` làm cả 2 phần `[7:0]` và `[11:8]` cùng bằng `0` (`baud_b0_zero & baud_b1_zero == 1`), mạch báo lỗi **`E5` (`pslverr = 1`)** và giữ nguyên `baud_reg` cũ.
- **Bit `[31:16]` (`rfu`, `RO`):** Luôn đọc là `0`, ghi với `pstrb[3:2]` bị bỏ qua.

#### (7) `IER` — Địa chỉ `0x018` (`RW`, Reset = `0x0000_0000`)
- **Bit `[0]` (`tx_done_ie`, `RW`, làn `pstrb[0]`):** Cho phép ngắt khi `STAT.tx_done == 1`.
- **Bit `[1]` (`rx_done_ie`, `RW`, làn `pstrb[0]`):** Cho phép ngắt khi `STAT.rx_done == 1`.
- **Bit `[2]` (`err_ie`, `RW`, làn `pstrb[0]`):** Cho phép ngắt khi có bất kỳ cờ lỗi nào trong 3 cờ `(STAT.parity_err | STAT.frame_err | STAT.overrun)`.
- **Bit `[31:3]` (`rfu`, `RO`):** Luôn đọc là `0`, ghi bị bỏ qua.

### 4.3 Bảng Tổng hợp 22 Giải thích Đặc tả Chính thức (`SI-01..SI-22`)

Tất cả các tình huống biên trong bộ kiểm chứng `public-tests` và `hidden-enc` đều tuân theo 22 quy ước chuẩn hoá `SI-01..SI-22` sau đây, được cài đặt chính xác 100% trong RTL của dự án:

| Mã SI | Mục Đặc tả | Nội dung quy định chuẩn hoá & Cách xử lý trong RTL |
| :---: | :---: | :--- |
| **`SI-01`** | `4.4, 5.2, 6.5` | Khi ghi `CTRL` có đồng thời `soft_rst = 1` (`pstrb[1] && pwdata[8]`) và `start_tx = 1` (`pstrb[0] && pwdata[0]`), **`soft_rst` thắng hoàn toàn**: huỷ lệnh phát, reset toàn bộ mạch và trả về **`pslverr = 0`** kể cả khi `tx_done` đang bằng `0`. |
| **`SI-02`** | `5.1, 5.2 E4` | Lỗi `E4` khi `(tx_done == 0 \|\| rx_busy == 1)` chỉ xảy ra nếu làn byte ghi chạm vào các bit thực tế của thanh ghi: với `CFG` là **`pstrb[0] == 1`**, với `BAUD` là **`(pstrb[0] \|\| pstrb[1]) == 1`**. Ghi các làn cao `pstrb[3:1]` của `CFG` hoặc `pstrb[3:2]` của `BAUD` (hoặc `pstrb = 4'b0000`) khi đang bận là thao tác rỗng hợp lệ (**`pslverr = 0`**). |
| **`SI-03`** | `4.6, 5.1, 5.2 E5` | Điều kiện `div_int == 0` của lỗi `E5` phải được xét trên **giá trị 12-bit ghép sau mặt nạ `pstrb[1:0]`**, không được xét trực tiếp trên `pwdata[11:0]`. Ví dụ: khi `BAUD = 0x900D`, ghi `pwdata = 0x0000` với `pstrb = 4'b0001` làm cả `baud_b0_zero = 1` và `baud_b1_zero = 1` $\Rightarrow$ báo **`E5`**; ngược lại khi `BAUD = 0x9100`, ghi `pwdata = 0x0000` với `pstrb = 4'b0001` có `baud_b1_zero = 0` (`div_int = 0x100 != 0`) $\Rightarrow$ hợp lệ (**`pslverr = 0`**). |
| **`SI-04`** | `5.1, 5.2 E3` | Ghi `TXDATA` khi `tx_done == 0` với **`pstrb[0] == 0`** (ví dụ `pstrb = 4'b0000` hoặc `4'b1110`) không chạm tới `TXDATA[7:0]` nên **không báo lỗi `E3` (`pslverr = 0`)**. Tương tự, ghi `CTRL` khi `tx_done == 0` với `pstrb[0] == 0` hoặc `pwdata[0] == 0` không kích hoạt `start_tx` nên **`pslverr = 0`**. |
| **`SI-05`** | `4.1, 6.1` | Thanh ghi `TXDATA[7:0]` luôn lưu trữ và cho đọc lại đầy đủ cả 8 bit đã ghi. Khi phát khung 5, 6 hoặc 7 bit, bộ phát `uart_tx` chỉ dịch $N$ bit thấp `TXDATA[N-1:0]` ra chân `tx` và chỉ tính Parity trên $N$ bit thấp đó. |
| **`SI-06`** | `6.1, 6.3` | Nếu `cts_n = 0` suốt từ trước lệnh `start_tx`, thời điểm `tx_done` quay lại `1` ($t_{\text{end}}$) tính từ sườn lên `pclk` của pha Access ghi `CTRL.start_tx` ($t_{\text{start}}$) với tổng số bit của khung $N = 1 + n_{\text{data}} + n_{\text{parity}} + n_{\text{stop}}$ và độ dài 1 bit $b = (16 \cdot \text{div\_int} + \text{div\_frac}) \cdot T_{\text{pclk}}$ phải nằm trong cửa sổ: $$t_{\text{start}} + N \cdot b - 2 T_{\text{pclk}} \le t_{\text{end}} \le t_{\text{start}} + N \cdot b + 6 T_{\text{pclk}}$$ |
| **`SI-07`** | `6.3` | Nếu `cts_n = 1` khi nhận `start_tx`, `tx_done` vẫn hạ xuống `0` ngay chu kỳ sau, chân `tx` giữ mức nghỉ `1`, và thời điểm bắt đầu hạ bit Start ($t_0$) được tính từ lúc `cts_n` hạ xuống `0` cộng thêm trễ đồng bộ 2-FF và căn pha xung `tick` kế tiếp. |
| **`SI-08`** | `6.2` | Gọi $t_{\text{fall}}$ là thời điểm đường `rx` chuyển `1 → 0` ở đầu bit Start của khung $N$ bit ($N \in [7, 12]$). Cờ `rx_done` phải bật lên `1` tại thời điểm lấy mẫu giữa bit Stop cuối cùng, nằm trong cửa sổ: $$t_{\text{fall}} + \left(N - \frac{9}{16}\right) b + T_{\text{pclk}} \le t_{\text{rx\_done}} \le t_{\text{fall}} + \left(N - \frac{1}{2}\right) b + 8 T_{\text{pclk}}$$ và `STAT.rx_busy` phải chuyển từ `1` về `0` ở **cùng chu kỳ `pclk`** mà `rx_done` chuyển lên `1`. |
| **`SI-09`** | `2, 6.4` | Trong suốt `presetn = 0` và ngay tại sườn lên nhả reset (`$rose(presetn)`), chân `rts_n` phải bằng **`1`**. Sau khi nhả `presetn = 1` (hoặc sau `soft_rst = 1`), vì mặc định `CFG.rx_dis = 0` và `STAT.rx_done = 0`, `rts_n` chuyển về **`0` trong vòng $\le 2$ chu kỳ `pclk`** (thiết kế đạt đúng `1` chu kỳ `pclk`). |
| **`SI-10`** | `6.2` | Khi một khung nhận bị lỗi `parity_err` hoặc `frame_err` và trước đó `rx_done == 0`, byte dữ liệu thu được **vẫn phải nạp vào `RXDATA`**, cờ `rx_done` vẫn bật lên `1` cùng với cờ lỗi tương ứng. |
| **`SI-11`** | `6.2` | Khi `rx_done == 1` (CPU chưa đọc `RXDATA`) và một khung thứ hai hoàn tất (`overrun`), DUT bật `STAT.overrun = 1`, đồng thời **giữ nguyên bất biến `RXDATA`, `STAT.parity_err` và `STAT.frame_err` của khung thứ nhất** (kể cả khi khung thứ hai có lỗi parity/framing khác hoặc có thêm khung thứ 3, thứ 4 đè tiếp). |
| **`SI-12`** | `4.2, 6.2` | Một giao dịch đọc `RXDATA` hợp lệ duy nhất (`paddr = 0x004, pwrite = 0`) xoá đồng thời cả 4 cờ `rx_done, parity_err, frame_err, overrun` về `0` tại sườn lên `pclk` kết thúc pha Access. |
| **`SI-13`** | `6.1` | Khi `CFG.tx_dis = 1`: nếu đang không phát thì giữ `tx = 1, tx_done = 1`, mọi lệnh ghi `CTRL.start_tx = 1` bị bỏ qua với `pslverr = 0` và không được lưu lệnh phát chờ; khi sau đó phần mềm đổi `CFG.tx_dis` từ `1` về `0`, bộ phát không được tự động phát khung cũ nếu không có lệnh `CTRL.start_tx = 1` mới. |
| **`SI-14`** | `6.2, 6.4` | Khi `CFG.rx_dis = 1`: `rts_n` lên `1` sau $\le 2$ chu kỳ `pclk`, mọi hoạt động trên đường `rx` bị bỏ qua hoàn toàn (không bật `rx_busy`, `rx_done`, `parity_err`, `frame_err`, `overrun` và không đổi `RXDATA`). |
| **`SI-15`** | `6.2` | Với cấu hình 2 bit Stop (`CFG.stop_bits = 1`), bộ thu `uart_rx` bắt buộc kiểm tra **cả bit Stop thứ nhất lẫn bit Stop thứ hai** tại tâm mỗi bit (`tick #8`). Nếu bit Stop thứ nhất bằng `0` và bit Stop thứ hai bằng `1` (hoặc ngược lại), đều phải bật `STAT.frame_err = 1`. |
| **`SI-16`** | `6.2` | Mọi xung mức thấp trên đường `rx` đang nghỉ có độ rộng $< 0.4 \cdot b$ (`< 6.4 tick`) đều bị lọc bỏ như xung nhiễu: không tạo khung, không bật `rx_done`, `parity_err`, `frame_err`, `overrun` và khi xung nhiễu đã kết thúc thì `rx_busy = 0`. |
| **`SI-17`** | `6.5` | Lệnh `CTRL.soft_rst = 1` hoàn tất trong $\le 2$ chu kỳ `pclk`: đưa `TXDATA, RXDATA, CFG, IER` về `0`, `STAT` về `0x0000_0001`, `BAUD` về `0x0000_900D`, `tx = 1`, `rts_n = 1` (rồi `rts_n` về `0` ở chu kỳ kế tiếp do `rx_dis = 0, rx_done = 0`), `irq = 0`. Ngay từ chu kỳ `pclk` thứ 3 sau pha Access ghi `soft_rst`, DUT sẵn sàng nhận giao dịch APB bình thường. |
| **`SI-18`** | `7` | Ngắt `irq` là hàm tổ hợp được chốt qua Flip-Flop của 3 nguồn: `(IER[0] & tx_done) \| (IER[1] & rx_done) \| (IER[2] & (parity_err \| frame_err \| overrun))`. Mọi sự thay đổi của `IER` hoặc các cờ `STAT` phải phản ánh lên chân `irq` trong vòng **$\le 2$ chu kỳ `pclk`**. |
| **`SI-19`** | `5.1` | Giao diện APB4 phải hoạt động đúng với cả 3 chế độ giữ bus khi rảnh (`idle_mode = 0`: đưa địa chỉ/dữ liệu về `0`; `idle_mode = 1`: giữ nguyên giá trị cũ; `idle_mode = 2`: đưa giá trị ngẫu nhiên lên bus khi `psel = 0`), với số chu kỳ Setup `setup_cycles ∈ {1, 2, 3}` (khi `psel = 1, penable = 0` kéo dài nhiều chu kỳ) và khi có giao dịch APB nối đuôi liên tiếp (`back-to-back`, `0` chu kỳ nghỉ). |
| **`SI-20`** | `5.1, 5.2` | Các lỗi cấp địa chỉ/quyền truy cập thanh ghi là **`E1` (sai địa chỉ)** và **`E2` (ghi vào thanh ghi chỉ đọc `RXDATA` hoặc `STAT`)** luôn phải báo **`pslverr = 1` bất kể giá trị `pstrb`**, kể cả khi `pstrb = 4'b0000`. |
| **`SI-21`** | `5.2` | Khi một giao dịch ghi bị từ chối với `pslverr = 1` (do bất kỳ lỗi nào trong `E1..E5`), **không một thanh ghi, cờ trạng thái hay tác vụ nào được phép thay đổi** (ví dụ: ghi vào `RXDATA` gây lỗi `E2` hoàn toàn không được xoá các cờ `rx_done, parity_err, frame_err, overrun`). |
| **`SI-22`** | `2, 5.1, 5.2` | Chân `pslverr` bắt buộc bằng `0` trong suốt pha Setup (`psel = 1, penable = 0`), khi bus rảnh (`psel = 0`), và trong suốt thời gian `presetn = 0`. Chân `prdata` không bao giờ được chứa giá trị bất định `X/Z` ở pha Access (`psel && penable`). |

---

## 5. Đặc tả Giao thức Bus AMBA APB4 & Logic Xét lỗi Tổ hợp `pslverr` (`E1..E5`)

### 5.1 Định thời Giao dịch APB4 (`0` Wait-State)
- `pready` được gán cứng bằng `1'b1`.
- Một giao dịch hợp lệ chỉ được chốt tại sườn lên `posedge pclk` khi tổ hợp pha Access thỏa mãn:
  ```verilog
  apb_access = psel & penable;
  apb_write  = apb_access & pwrite;
  apb_read   = apb_access & (~pwrite);
  ```
- Kể cả khi Master giữ `psel = 1, penable = 0` trong `1, 2` hoặc `3` chu kỳ `pclk` (`setup_cycles = 1..3` trong `SH1.01`), DUT hoàn toàn không thực hiện đọc/ghi hay bật `pslverr` cho tới khi `penable` lên `1`.

### 5.2 Phương trình Logic Chính xác của 5 Mã lỗi `E1..E5` ([`rtl/apb_regs.v`](../rtl/apb_regs.v))

Theo kỹ thuật tách cờ giải mã dùng chung và mạng đọc **`One-Hot AND-OR`** địa chỉ 12-bit `paddr[11:0]` chỉ được so sánh đúng 1 lần để tạo 7 cờ chọn thanh ghi loại trừ nhau đôi một:
```verilog
wire sel_txdata = (paddr == ADDR_TXDATA);
wire sel_rxdata = (paddr == ADDR_RXDATA);
wire sel_cfg    = (paddr == ADDR_CFG);
wire sel_ctrl   = (paddr == ADDR_CTRL);
wire sel_stat   = (paddr == ADDR_STAT);
wire sel_baud   = (paddr == ADDR_BAUD);
wire sel_ier    = (paddr == ADDR_IER);
wire addr_valid = sel_txdata | sel_rxdata | sel_cfg | sel_ctrl | sel_stat | sel_baud | sel_ier;
```
Các tín hiệu điều khiển trong lệnh ghi vào `CTRL` (`0x00C`) và 2 cờ kiểm tra `div_int == 0` theo làn byte của `BAUD` (`0x014`):
```verilog
wire ctrl_soft_rst_req = sel_ctrl & pstrb[1] & pwdata[8];
wire ctrl_start_tx_req = sel_ctrl & pstrb[0] & pwdata[0];
wire baud_b0_zero      = pstrb[0] ? (pwdata[7:0]  == 8'd0) : (baud_reg[7:0]  == 8'd0);
wire baud_b1_zero      = pstrb[1] ? (pwdata[11:8] == 4'd0) : (baud_reg[11:8] == 4'd0);
```
Năm điều kiện lỗi `E1..E5` được định nghĩa tường minh như sau:

| Mã lỗi | Tên điều kiện lỗi | Biểu thức Boolean chính xác trong `apb_regs.v` | Ghi chú & Trường hợp biên |
| :---: | :--- | :--- | :--- |
| **`E1`** | **Địa chỉ không hợp lệ** | `err_e1 = ~addr_valid;` | Bắt cả địa chỉ không chia hết cho 4 (`paddr[1:0] != 2'b00`) lẫn địa chỉ vượt quá `0x018` (`0x01C..0xFFC`), áp dụng cho cả Đọc và Ghi, bất kể `pstrb`. Khi Đọc bị `E1`, mạng `One-Hot AND-OR` tự động trả `prdata = 32'h0000_0000`. |
| **`E2`** | **Ghi vào thanh ghi Chỉ đọc (`RO`)** | `err_e2 = pwrite & (sel_rxdata \| sel_stat);` | Áp dụng cho `RXDATA (0x004)` và `STAT (0x010)` bất kể `pstrb` (kể cả `pstrb = 4'b0000`, `SI-20`). Không làm ảnh hưởng tới `rx_done` hay các cờ lỗi. |
| **`E3`** | **Ghi phát khi bộ phát đang bận (`tx_done == 0`)** | `err_e3 = pwrite & (~tx_done) & ((sel_txdata & pstrb[0]) \| (ctrl_start_tx_req & (~ctrl_soft_rst_req)));` | Nếu `sel_txdata` nhưng `pstrb[0] == 0` $\Rightarrow$ `err_e3 = 0` (`SI-04`). Nếu `sel_ctrl` có cả `ctrl_start_tx_req` và `ctrl_soft_rst_req` $\Rightarrow$ `~ctrl_soft_rst_req = 0` nên **`err_e3 = 0`** (`SI-01`). |
| **`E4`** | **Đổi cấu hình khi TX hoặc RX đang bận** | `err_e4 = pwrite & ((~tx_done) \| rx_busy) & ((sel_cfg & pstrb[0]) \| (sel_baud & (pstrb[0] \| pstrb[1])));` | Ghi `IER` khi đang bận luôn hợp lệ (`err_e4 = 0`). Ghi các làn cao `pstrb[3:1]` của `CFG` hoặc `pstrb[3:2]` của `BAUD` khi đang bận cũng hợp lệ (`err_e4 = 0`, `SI-02`). |
| **`E5`** | **Hệ số chia nguyên sau ghép làn bằng `0`** | `err_e5 = pwrite & sel_baud & baud_b0_zero & baud_b1_zero;` | Nếu ghi `BAUD` lúc đang bận mà đồng thời `baud_b0_zero & baud_b1_zero == 1`, cả `err_e4` và `err_e5` đều bằng `1`, tổng hợp thành `pslverr = 1` và giữ nguyên `baud_reg`. |

Tín hiệu lỗi tổng hợp, khóa ghi trạng thái và cổng hóa `presetn` trực tiếp trong `apb_regs.v`:
```verilog
wire pslverr_int = apb_access & (err_e1 | err_e2 | err_e3 | err_e4 | err_e5);
wire wr_valid    = apb_write & (~pslverr_int);
assign pready    = 1'b1;
assign pslverr   = pslverr_int & presetn;
```

---

## 6. Đặc tả Toán học Bộ Tạo Baud Phân số 16-bit Q12.4 (`baud_gen.v`)

### 6.1 Mô hình Toán học & Tích luỹ Phân số 4-bit
Tốc độ truyền nhận UART được dẫn xuất từ xung nhịp hệ thống `f_pclk = 25.0 MHz` với hệ số lấy mẫu quá mức (oversampling) cố định là **`16` xung `tick` trên mỗi bit UART**. Hệ số chia trung bình trên mỗi `tick` được lập trình qua thanh ghi `BAUD = {16'd0, div_frac[3:0], div_int[11:0]}` theo định dạng dấu phẩy tĩnh **Q12.4**:

$$D = \text{div\_int} + \frac{\text{div\_frac}}{16} = \frac{f_{\text{pclk}}}{16 \times f_{\text{Baud}}}, \qquad 1 \le \text{div\_int} \le 4095, \quad 0 \le \text{div\_frac} \le 15$$

Trong [`rtl/baud_gen.v`](../rtl/baud_gen.v):
- Bộ tích luỹ phân số 4-bit `acc[3:0]` cộng dồn `div_frac[3:0]` sau mỗi xung `tick` thông qua bộ cộng 5-bit:
  ```verilog
  wire [4:0] acc_sum = {1'b0, acc} + {1'b0, div_frac};
  wire       carry   = acc_sum[4];
  ```
- Độ dài chu kỳ `tick` hiện tại (tính theo số chu kỳ `pclk`) là một số **13-bit** $L \in [1, 4096]$:
  ```verilog
  wire [12:0] len     = {1'b0, div_int} + {12'd0, carry};
  wire [12:0] cnt_nxt = {1'b0, cnt} + 13'd1;
  wire        last    = (cnt_nxt >= len);
  ```
- Khi `last == 1` (tức `cnt` đã đếm đủ $L$ chu kỳ `pclk` từ `0` đến $L - 1$):
  - Đặt `cnt <= 12'd0`
  - Cập nhật `acc <= acc_sum[3:0]`
  - Phát xung `tick <= 1'b1` rộng đúng `1` chu kỳ `pclk` (các chu kỳ khác `tick <= 1'b0`).
- Vì $\gcd(16, 1) = 1$, sau đúng `16` xung `tick` (tương ứng trọn **1 bit UART**), bộ tích luỹ `acc` tràn đúng `div_frac` lần (`carry = 1`) và không tràn đúng `16 - div_frac` lần (`carry = 0`). Do đó, tổng độ dài của 1 bit UART tính theo chu kỳ `pclk` là một hằng số nguyên hoàn toàn, không hề có sai số tích luỹ qua thời gian:

$$N_{\text{bit}} = \sum_{k=1}^{16} L_k = \text{div\_frac} \cdot (\text{div\_int} + 1) + (16 - \text{div\_frac}) \cdot \text{div\_int} = 16 \cdot \text{div\_int} + \text{div\_frac} \quad (\text{chu kỳ } pclk)$$

### 6.2 Xử lý Hai Trường hợp Biên Quan trọng trong `baud_gen.v`
1. **Biên trên `BAUD = 0xFFFF` (`div_int = 4095`, `div_frac = 15`, `carry = 1` $\Rightarrow L = 4096$):**
   - Nếu dùng phép cộng 12-bit `div_int + carry`, khi `div_int = 12'hFFF (4095)` và `carry = 1`, tổng 12-bit sẽ bị tràn số học về **`12'h000` (`0`)**, làm xung `tick` phát liên tục ở mọi chu kỳ `pclk` (sai số `4096×`).
   - Bằng cách mở rộng `len` và `cnt_nxt` lên **13-bit** (`{1'b0, div_int} + {12'd0, carry}`), giá trị $L = 4096$ (`13'd4096`) được so sánh chính xác khi `cnt = 4095` (`cnt_nxt = 4096 >= 4096`), không cần tốn thêm FF thứ 13 cho `cnt`.
2. **Đổi `BAUD` động từ hệ số chia lớn xuống hệ số chia nhỏ (`cnt_nxt >= len` thay vì `cnt_nxt == len`):**
   - Giả sử `BAUD` đang ở `0xFFFF` (`div_int = 4095`) và bộ đếm `cnt` đã đếm tới `1200`. Khi TX và RX đều rảnh, phần mềm ghi đổi `BAUD` sang `0xB001` (`921 600` baud, `div_int = 1`, `len = 1` hoặc `2`).
   - Nhờ dùng phép so sánh lớn hơn hoặc bằng **`cnt_nxt >= len`**, ngay ở sườn `pclk` kế tiếp (`1201 >= 2`), `last` lập tức bằng `1`, đưa `cnt` về `0` thay vì phải chờ `cnt` đếm vòng qua `4095` (tiết kiệm hơn `115 µs` thời gian chết).
3. **Cơ chế Ngủ Tiết Kiệm Năng Lượng Căn Pha Sẵn (`Constant-Lead Auto-Sleep` `baud_en` & `PARK_CNT = 12'd6`, ):**
   - Tín hiệu cho phép `baud_en = (~tx_done) | ((~rx_dis) & (rx_active | (~rx_sync)))` (với `rx_active = rx_busy || (state == S_START || state[2])`) chỉ mở bộ đếm `baud_gen` khi đang phát (`~tx_done`), đang thu hoặc có cạnh Start (`~rx_sync`), hoặc khi FSM RX rơi vào bất kỳ trạng thái bất hợp lệ SEU nào (`state[2] == 1`). Khi cả TX và RX đều rỗi (`baud_en = 0`), `baud_gen` đỗ tĩnh tại `cnt <= 12'd6`, `acc <= 4'd0`, `tick <= 1'b0` để tiết kiệm công suất động và bù khớp sẵn độ trễ đồng bộ 2-FF CDC khi cạnh Start kế tiếp tới.

### 6.3 Bảng 11 Tốc độ Baud Hỗ trợ (`7` Tốc độ Bắt buộc + `4` Tốc độ Cao tới Max Baudrate `1 562 500` bps) ở `pclk = 25.0 MHz`

| STT | Phân loại | Baud danh định ($f_{\text{nom}}$) | $D_{\text{ideal}} = \frac{25\times 10^6}{16 \cdot f_{\text{nom}}}$ | `div_int` (Thập phân / Hex) | `div_frac` (Thập phân / Hex) | Giá trị `BAUD` (`16-bit Hex`) | Độ dài 1 bit $N_{\text{bit}}$ (`pclk`) | Chu kỳ bit thực tế $T_{\text{bit}}$ (`ns`) | Baud thực tế ($f_{\text{act}}$) | Sai số tương đối $\frac{f_{\text{act}} - f_{\text{nom}}}{f_{\text{nom}}}$ |
| :-: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | Bắt buộc | `2 400` | `651.04167` | `651` (`0x28B`) | `1` (`0x1`) | **`0x128B`** | `10 417` | `416 680.0` | `2 399.92` | **`-0.0032%`** |
| 2 | Bắt buộc | `4 800` | `325.52083` | `325` (`0x145`) | `8` (`0x8`) | **`0x8145`** | `5 208` | `208 320.0` | `4 800.31` | **`+0.0064%`** |
| 3 | Bắt buộc | `9 600` | `162.76042` | `162` (`0x0A2`) | `12` (`0xC`) | **`0xC0A2`** | `2 604` | `104 160.0` | `9 600.61` | **`+0.0064%`** |
| 4 | Bắt buộc | `19 200` | `81.38021` | `81` (`0x051`) | `6` (`0x6`) | **`0x6051`** | `1 302` | `52 080.0` | `19 201.23` | **`+0.0064%`** |
| 5 | Bắt buộc | `38 400` | `40.69010` | `40` (`0x028`) | `11` (`0xB`) | **`0xB028`** | `651` | `26 040.0` | `38 402.46` | **`+0.0064%`** |
| 6 | Bắt buộc | `57 600` | `27.12674` | `27` (`0x01B`) | `2` (`0x2`) | **`0x201B`** | `434` | `17 360.0` | `57 603.69` | **`+0.0064%`** |
| 7 | **Mặc định** | **`115 200`** | `13.56337` | `13` (`0x00D`) | `9` (`0x9`) | **`0x900D`** | `217` | `8 680.0` | `115 207.37` | **`+0.0064%`** *(`+0.0064004%`)* |
| 8 | Cộng điểm F3 | `230 400` | `6.78168` | `6` (`0x006`) | `13` (`0xD`) | **`0xD006`** | `109` | `4 360.0` | `229 357.80` | **`-0.4523%`** (`< 0.5%`) |
| 9 | Cộng điểm F3 | `460 800` | `3.39084` | `3` (`0x003`) | `6` (`0x6`) | **`0x6003`** | `54` | `2 160.0` | `462 962.96` | **`+0.4694%`** (`< 0.5%`) |
| 10 | Cộng điểm F3 | `921 600` | `1.69542` | `1` (`0x001`) | `11` (`0xB`) | **`0xB001`** | `27` | `1 080.0` | `925 925.93` | **`+0.4694%`** (`< 0.5%`) |
| 11 | **Max Baudrate** | **`1 562 500`** | `1.00000` | `1` (`0x001`) | `0` (`0x0`) | **`0x0001`** | `16` | `640.0` | `1 562 500.00` | **`0.0000%`** |

> *Ghi chú độ chính xác:* Trên toàn bộ 7 tốc độ bắt buộc (`2 400..115 200` baud), sai số bộ chia nội tại thoả mãn **`|sai số| ≤ 0.0065%`** (cụ thể `-0.0032%` tại `2 400` baud và `+0.0064%` — chính xác `+1/15 624 = +0.0064004%` — tại `4 800..115 200` baud với mặc định `BAUD = 0x900D`). Ba tốc độ cao `230 400 / 460 800 / 921 600` baud đạt sai số bộ chia **`-0.4523% / +0.4694% / +0.4694%` (`< 0.5%`)**, và tốc độ trần phần cứng **`1 562 500` baud (`BAUD = 0x0001`, `16 pclk/bit`) đạt sai số `0.0000%`**, đều được kiểm chứng trực tiếp trong `B1.01` và `B1.02` (`±3.5%`).

---

## 7. Đặc tả Vi kiến trúc Bộ Phát `uart_tx.v` & Điều khiển Luồng `cts_n`

### 7.1 Máy Trạng thái Phát 6 Trạng thái ([`rtl/uart_tx.v`](../rtl/uart_tx.v))

```mermaid
stateDiagram-v2
    [*] --> IDLE : presetn=0 / soft_rst=1 (tx=1, tx_done=1, last_idx=3'd4)
    IDLE --> WAIT_CTS : start_tx=1 & !tx_dis (chốt shreg<=dmasked, par_en_r, parity_bit, stop2_r, last_idx<={1'b1,data_bits}; tx_done<=0)
    WAIT_CTS --> START : tick=1 & !cts_n (tx<=0, tick_cnt<=0)
    START --> DATA : tick=1 & tick_cnt==15 (tx<=shreg[0], shreg>>1, bit_idx<=0)
    DATA --> DATA : tick=1 & tick_cnt==15 & bit_idx!=last_idx (tx<=shreg[0], shreg>>1, bit_idx++)
    DATA --> PARITY : tick=1 & tick_cnt==15 & bit_idx==last_idx & par_en_r==1 (tx<=parity_bit)
    DATA --> STOP : tick=1 & tick_cnt==15 & bit_idx==last_idx & par_en_r==0 (tx<=1)
    PARITY --> STOP : tick=1 & tick_cnt==15 (tx<=1)
    STOP --> STOP : tick=1 & tick_cnt==15 & stop2_r==1 (stop2_r<=0, phát Stop bit #2)
    STOP --> IDLE : tick=1 & tick_cnt==15 & stop2_r==0 (tx_done<=1)
```

### 7.2 Các Quy tắc Thiết kế Cốt lõi của `uart_tx.v`
1. **Che mặt nạ bit cao `dmasked` cho khung `5 / 6 / 7` bit bằng 1 cổng `AND2` + 1 cổng `OR2` (`SI-05`, chống lỗi `H3.09`):**
   Khi `CFG.data_bits` chọn `5`, `6` hoặc `7` bit, nếu phần mềm ghi một byte 8-bit bất kỳ vào `TXDATA` (ví dụ `0xFF` cho khung `5E1`), các bit cao `[7:5]` không thuộc khung dữ liệu. Thay vì dùng bộ dịch biến tốn diện tích `8'hFF >> (2'd3 - data_bits)`, mạch tổng hợp mặt nạ `mask[7:0]` chỉ bằng 1 cổng `AND2` và 1 cổng `OR2` trước khi nạp `shreg` và tính XOR Parity (`par_x = ^dmasked`):
   ```verilog
   wire [7:0] mask    = { &data_bits, data_bits[1], |data_bits, 5'b11111 };
   wire [7:0] dmasked = tx_data & mask;
   wire       par_x   = ^dmasked;
   ```
2. **Căn pha xung `tick` trong trạng thái `WAIT_CTS` & Miễn nhiễm `cts_n` giữa khung (`SI-06`, `SI-07`):**
   - Khi nhận `start_tx = 1` ở `IDLE` (với `tx_dis = 0`), `tx_done` hạ xuống `0` ngay ở sườn lên `pclk` kế tiếp, và FSM chuyển sang `WAIT_CTS` (giữ `tx = 1`).
   - Tại `WAIT_CTS`, bộ phát đợi sự kiện đồng thời **`tick && (!cts_n)`** mới hạ `tx <= 1'b0` và chuyển sang `START` với `tick_cnt <= 4'd0`. Việc đợi đúng sườn `tick` để bắt đầu bit Start đảm bảo độ rộng của bit Start luôn tròn **đúng `16` xung `tick`** (không bị cắt cụt mất phần dư của chu kỳ `tick` đang chạy dở).
   - Một khi đã rời `WAIT_CTS` sang `START`, bộ phát **không kiểm tra `cts_n` nữa** cho tới khi phát xong toàn bộ bit Stop cuối cùng. Nếu `cts_n` bị kéo lên `1` giữa khung, khung hiện tại vẫn được phát trọn vẹn không biến dạng; chỉ khung kế tiếp mới phải đợi ở `WAIT_CTS`.
3. **Định thời `tx_done` tại cuối bit Stop cuối cùng không cần bộ cộng `last_frame_idx` (`SI-06`):**
   - Bộ đếm 3-bit `bit_idx[2:0]` đếm từ `0` (bit dữ liệu `D0`) tới `last_idx = {1'b1, data_bits}` (`4..7`, bit dữ liệu `D[N-1]`, với giá trị reset `last_idx <= 3'd4` giúp Yosys gộp hằng số `last_idx[2] = 1'b1`).
   - Khi sang trạng thái `STOP`, nếu cấu hình 2 bit Stop (`stop2_r == 1`), tại cuối bit Stop thứ nhất (`bit_end`) mạch chỉ cần hạ `stop2_r <= 1'b0` để đếm tiếp 16 xung `tick` của bit Stop thứ hai; khi `bit_end` xảy ra với `stop2_r == 0`, bộ phát bật `tx_done <= 1'b1` và trở về `IDLE`. Cách thiết kế này loại bỏ hoàn toàn bộ cộng 4-bit `last_frame_idx` mà vẫn đảm bảo tổng thời gian khung dài đúng $16 \cdot N$ khoảng `tick` $= N \cdot b$ (khớp hoàn toàn cửa sổ $[t_{\text{start}} + N \cdot b - 2T_{\text{pclk}}, t_{\text{start}} + N \cdot b + 6T_{\text{pclk}}]$ của `SI-06`).

---

## 8. Đặc tả Vi kiến trúc Bộ Thu `uart_rx.v`, Lọc Nhiễu, Dung sai Baud & Điều khiển Luồng `rts_n`

### 8.1 Máy Trạng thái Thu 5 Trạng thái ([`rtl/uart_rx.v`](../rtl/uart_rx.v))

```mermaid
stateDiagram-v2
    [*] --> S_IDLE : presetn=0 / soft_rst=1 / rx_dis=1 (rx_busy=0)
    S_IDLE --> S_START : !rx_dis & (rx_prev & !rx) [Bắt sườn xuống 1->0, tick_count<=0]
    S_START --> S_IDLE : (tick_count < 7 & rx & rx_prev) | (tick & tick_count==7 & rx==1) [Lọc nhiễu <0.4 bit]
    S_START --> S_DATA : tick & tick_count==7 & !rx [Xác nhận tâm Start bit: tick_count<=0, bit_index<=0, rx_busy=1]
    S_DATA --> S_DATA : tick & tick_count==15 & bit_index!=last_bit (bit_index++)
    S_DATA --> S_PARITY : tick & tick_count==15 & bit_index==last_bit & parity_en_q
    S_DATA --> S_STOP : tick & tick_count==15 & bit_index==last_bit & !parity_en_q
    S_PARITY --> S_STOP : tick & tick_count==15 (parity_err_work <= sampled_bit ^ expected_parity)
    S_STOP --> S_STOP : tick & tick_count==15 & stop_two_q & !second_stop (frame_err_work<=!sampled_bit, second_stop<=1)
    S_STOP --> S_IDLE : tick & tick_count==15 & (!stop_two_q | second_stop) [Chốt tâm Stop cuối: rx_valid<=1, sớm 0.5 bit!]
```

### 8.2 Năm Cơ chế Kỹ thuật Bảo vệ Bộ Thu `uart_rx.v`

1. **Bắt Sườn xuống `rx_prev && (~rx)` ở `S_IDLE` (Chống `overrun` giả khi gặp Break / `stop_bit = 0`):**
   - Thanh ghi `rx_prev` lưu giá trị `rx_sync` của chu kỳ `pclk` trước (khởi tạo bằng `1'b1` khi `!presetn`, và gán `rx_prev <= rx` khi `soft_rst`).
   - Tại `S_IDLE`, bộ thu chỉ kích hoạt chuyển sang `S_START` khi phát hiện **sườn xuống thực sự `rx_prev && (~rx)`** (tức đường `rx_sync` phải ở mức nghỉ `1` ít nhất 1 chu kỳ `pclk` rồi mới xuống `0`).
   - Nhờ đó, khi bên phát giữ đường `rx = 0` liên tục qua nhiều khung (tình huống Break 15–20 bit hoặc lỗi framing `stop_bit = 0` kéo dài), sau khi mẫu tâm bit Stop cuối cùng bằng `0` báo `frame_err = 1` và đưa FSM về `S_IDLE`, vì `rx_prev == 0 && rx == 0` nên `S_IDLE` nằm yên chờ tới khi đường dây phục hồi lên `1` rồi mới bắt sườn xuống của khung tiếp theo — hoàn toàn không thu thêm khung rác thứ hai và không gây lỗi `overrun` giả (`D4.06`, `SH6.01`).
2. **Lọc Xung Nhiễu Kép `< 0.4` bit (`< 6.4 tick`, `SI-16`):**
   - **Tầng 1 (Trong miền `pclk` liên tục):** Trong trạng thái `S_START`, trước khi đến tâm bit Start (`tick_count < 4'd7`), nếu đường `rx_sync` quay trở lại mức cao `1` trong 2 chu kỳ `pclk` liên tiếp (`rx && rx_prev`), FSM lập tức huỷ trạng thái `S_START`, đặt `tick_count <= 4'd0` và quay về `S_IDLE` mà không cần đợi tới `tick_count == 7`.
   - **Tầng 2 (Kiểm tra tại tâm bit Start):** Tại `tick && (tick_count == 4'd7)` (xung `tick` thứ 8 kể từ sườn xuống, tương ứng $[7/16, 8/16]$ bit), nếu `rx == 1'b1`, FSM từ chối bit Start giả và quay về `S_IDLE`; chỉ khi `!rx` mới xác nhận bit Start hợp lệ, chốt cấu hình khung (`last_bit`, `parity_en_q`, `parity_type_q`, `stop_two_q`), đặt `tick_count <= 4'd0` và chuyển sang `S_DATA`.
   - Sự kết hợp 2 tầng này đảm bảo 100% xung nhiễu mức thấp có độ rộng $\le 0.39..0.40\text{ bit}$ trên đường nghỉ bị triệt tiêu hoàn toàn, không tạo khung và không bật `rx_busy`.
3. **Bỏ phiếu Đa số 3 Mẫu (`Majority Voting` tại `tick_count == 13, 14, 15`, tức tick nội bit `6, 7, 8`) & Chứng minh Toán học Dung sai `(-3.61%, +4.35%)` (`> ±3.5%`):**
   - Sau khi xác nhận đơn mẫu `if (!rx)` ở giữa bit Start tại `tick_count == 4'd7` (tức $\frac{7+u}{16}$ bit với $u \in (0, 1]$) và đặt `tick_count <= 4'd0`, trong mỗi bit tiếp theo (`S_DATA`, `S_PARITY`, `S_STOP`) bộ đếm `tick_count` đếm từ `0` đến `15`. `uart_rx` chốt mẫu thứ nhất tại `tick_count == 4'd13` vào `sample_d2` ($\frac{5+u}{16}$ bit), mẫu thứ hai tại `tick_count == 4'd14` vào `sample_d1` (mẫu trung vị $\frac{6+u}{16}$ bit), và tại `tick_count == 4'd15` ($\frac{7+u}{16}$ bit — ứng với ba **tick nội bit `6, 7, 8`**) tính biểu quyết đa số 3 mẫu liên tiếp với `rx`:
     ```verilog
     wire sampled_bit = (sample_d2 & sample_d1)
                      | (sample_d2 & rx)
                      | (sample_d1 & rx);
     ```
   - **Chứng minh giải tích dung sai lệch tốc độ baud ($\varepsilon = \frac{f_{\text{tx}} - f_{\text{rx}}}{f_{\text{rx}}}$) trên luồng khung hợp lệ dài nhất 12 bit (`8E2` / `8O2`):**
     - Với tín hiệu đơn điệu qua biên bit, kết quả đa số 2/3 của ba mẫu tại $\tau_1 = 16k + 5 + u$, $\tau_2 = 16k + 6 + u$, $\tau_3 = 16k + 7 + u$ đúng khi và chỉ khi mẫu trung vị $\tau_2$ rơi vào bên trong ô bit thứ $k \in \{1, \dots, 11\}$ của máy phát:
       $$k < \frac{16k + 6 + u}{16} \cdot (1 + \varepsilon) < k + 1 \qquad \forall u \in (0, 1]$$
     - **Biên âm ($\varepsilon < 0$, máy phát chậm hơn máy thu):** Trên luồng khung hợp lệ `8E2`, cả `Stop1` ($k=10$) lẫn `Stop2` ($k=11$) đều mang mức `1`, nên ranh giới chuyển mức cuối cùng là từ `Parity` ($k=9$) sang `Stop1` ($k=10$) ở pha bất lợi nhất $u \to 0^+$:
       $$\frac{160 + 6}{16}(1 + \varepsilon) > 10 \iff 166(1 + \varepsilon) > 160 \iff \varepsilon > -\frac{6}{166} = \mathbf{-3.614\%}$$
     - **Biên dương ($\varepsilon > 0$, máy phát nhanh hơn máy thu, nối đuôi không nghỉ `idle = 0`):** Để cả mẫu trung vị lẫn mẫu thứ ba $\tau_3 = 183 + u$ của `Stop2` ($k=11$, xấu nhất $u = 1 \Rightarrow \tau_3 = 184$) hoàn tất trước khi sang bit `Start = 0` của khung kế tiếp (bắt đầu tại vị trí phát $12$):
       $$\frac{184}{16}(1 + \varepsilon) < 12 \iff \varepsilon < +\frac{8}{184} = \mathbf{+4.348\%}$$
     - Khoảng dung sai thực tế của RTL đạt **`(-3.61%, +4.35%)`**, bao phủ chặt chẽ yêu cầu **`±3.5%`** trên chuỗi **12 khung `8E2` nối đuôi liên tiếp (`0` thời gian nghỉ)** do ngay sau `tick_count == 15` của `S_STOP`, FSM xuất `rx_valid <= 1'b1` và quay thẳng về `S_IDLE`, dành nguyên nửa sau bit Stop (`~8` tick) để tái đồng bộ sườn xuống của khung kế tiếp (`B1.02`, `D4.02`, `SH4.01..SH4.03`).
4. **Kiểm tra Đủ Mọi Bit Stop & Đồng bộ Cửa sổ `rx_done` / `rx_busy` (`SI-08`, `SI-15`):**
   - Trong `S_STOP`, cờ `second_stop` khởi tạo bằng `1'b0`.
   - Nếu `stop_two_q && !second_stop` (đang ở giữa bit Stop thứ nhất của khung 2-Stop):
     - Tại `tick && (tick_count == 4'd15)`, ghi nhận `frame_err_work <= !sampled_bit;` và đặt `second_stop <= 1'b1;` để đếm tiếp 16 `tick` sang bit Stop thứ hai.
   - Khi `!stop_two_q || second_stop` (đang ở bit Stop cuối cùng — tức bit Stop #1 của khung 1-Stop hoặc bit Stop #2 của khung 2-Stop):
     - Ngay tại **`tick && (tick_count == 4'd15)`** ($\frac{7+u}{16}$ của bit Stop cuối cùng):
       1. Chốt dữ liệu và cờ lỗi: `rx_data <= data_work;`, `parity_err <= parity_err_work;`, `frame_err <= frame_err_work | !sampled_bit;`.
       2. Phát xung `rx_valid <= 1'b1` (rộng 1 chu kỳ `pclk`) và chuyển `state <= S_IDLE`.
     - Tín hiệu `rx_busy` được định nghĩa tổ hợp giữ mức `1` suốt từ `S_DATA` đến hết chu kỳ bàn giao `rx_valid`:
       ```verilog
       assign rx_busy = (state == S_DATA) || (state == S_PARITY) || (state == S_STOP) || rx_valid;
       ```
     - Ở sườn lên `pclk` kết thúc chu kỳ `rx_valid == 1`, `rx_valid` hạ về `0` (kéo `rx_busy` từ `1` về `0`) **đúng cùng sườn xung nhịp** mà `apb_regs` chốt `rx_done_reg` từ `0` lên `1`. Nhờ vậy, thời điểm `rx_done` lên `1` rơi chính xác vào giữa cửa sổ $[t_{\text{fall}} + (N - 9/16)b + T_{\text{pclk}}, t_{\text{fall}} + (N - 1/2)b + 8T_{\text{pclk}}]$ của `SI-08`, đồng thời chuyển tiếp giữa `rx_busy` và `rx_done` liền mạch hoàn toàn (`0` chu kỳ hở, `0` chu kỳ chồng lấn).
5. **Điều khiển Luồng `rts_n` Khớp Tức Thời `STAT` (`SI-09`, `ap_rts_eq`):**
   - Trong `uart_rx.v`, thanh ghi `rts_n_rst` được đặt lên `1'b1` khi `!presetn` hoặc `soft_rst`, và hạ về `1'b0` ở sườn lên `pclk` đầu tiên sau khi nhả reset. Đầu ra `rts_n` được ghép trực tiếp từ 3 Flip-Flop (`rts_n_rst`, `cfg_reg[6]`, `rx_done_reg`):
     ```verilog
     assign rts_n = rts_n_rst | rx_dis | rx_done;
     ```
   - Nhờ cấu trúc này, `rts_n` luôn bằng `1` trong suốt `presetn = 0`, ngay tại `$rose(presetn)` (`ap_reset_outputs`) và ngay sau `soft_rst`, đồng thời trong vận hành bình thường (`rts_n_rst = 0`) luôn khớp tức thời `rx_dis | rx_done` ở mọi chu kỳ `pclk` mà không trễ lệch 1 chu kỳ so với `STAT`, thỏa mãn hoàn toàn SVA `ap_rts_eq` trong `checker.sv`.

---

## 9. Đặc tả Ngắt Đăng ký `irq` & Cơ chế Reset Mềm `CTRL.soft_rst`

### 9.1 Kiến trúc Ngắt Gộp 3 Nguồn (`irq`, Đặc tả Mục 7, `SI-18`)
- Để chân `irq` vừa xuất trực tiếp từ Flip-Flop (chống xung kim `glitch`) vừa phản ứng nhanh chỉ sau **`1` chu kỳ `pclk`** ($\le 2$ chu kỳ `pclk`), `apb_regs.v` tính tổ hợp trạng thái kế tiếp `irq_nxt` từ các giá trị sắp nạp vào thanh ghi:
  ```verilog
  wire [2:0] ier_nxt          = (wr_valid && sel_ier && pstrb[0]) ? pwdata[2:0] : ier_reg;
  wire       tx_done_AfterCmd = tx_done & ~(start_tx_cmd & ~cfg_reg[5]);
  wire       err_any_nxt      = parity_err_nxt | frame_err_nxt | overrun_nxt;
  wire       irq_nxt          = (ier_nxt[0] & tx_done_AfterCmd)
                              | (ier_nxt[1] & rx_done_nxt)
                              | (ier_nxt[2] & err_any_nxt);
  ```
- Tại mỗi sườn lên `posedge pclk`:
  ```verilog
  if (!presetn)          irq <= 1'b0;
  else if (soft_rst_cmd) irq <= 1'b0;
  else                   irq <= irq_nxt;
  ```

### 9.2 Cơ chế Reset Mềm Đồng bộ `CTRL.soft_rst` (Đặc tả Mục 6.5, `SI-01`, `SI-17`)
- Khi Master thực hiện giao dịch ghi hợp lệ vào `CTRL` (`0x00C`) với `pstrb[1] = 1` và `pwdata[8] = 1`, tín hiệu tổ hợp `soft_rst` (`soft_rst_cmd`) trong `apb_regs.v` bật lên `1` tại đúng sườn lên `pclk` kết thúc pha Access.
- Ngay tại sườn lên `pclk` đó (tức hoàn tất chỉ sau **`1` chu kỳ `pclk ≤ 2 pclk`**):
  1. Trong `apb_regs.v`: `txdata_reg <= 8'd0`, `rxdata_reg <= 8'd0`, `cfg_reg <= 7'd0`, `baud_reg <= 16'h900D`, `ier_reg <= 3'd0`, `rx_done_reg <= 1'b0`, `parity_err_reg <= 1'b0`, `frame_err_reg <= 1'b0`, `overrun_reg <= 1'b0`, `irq <= 1'b0`.
  2. Trong `baud_gen.v`: `cnt <= 12'd0`, `acc <= 4'd0`, `tick <= 1'b0`.
  3. Trong `uart_tx.v`: `state <= IDLE`, `tx <= 1'b1`, `tx_done <= 1'b1`, huỷ ngay lập tức mọi khung đang phát dở.
  4. Trong `uart_rx.v`: `state <= S_IDLE`, `rts_n_rst <= 1'b1` (kéo `rts_n = 1`, sau đó `rts_n_rst` tự hạ về `0` ở chu kỳ kế tiếp nên `rts_n` về `0` vì `rx_dis = 0, rx_done = 0`), `rx_prev <= rx` (giữ mức hiện tại để không bắt nhầm sườn xuống giả nếu `rx` đang bằng `0`), `rx_valid <= 1'b0`, huỷ ngay lập tức mọi khung đang thu dở.
  5. Trong `sync_2ff.v`: **giữ nguyên** trạng thái 2 Flip-Flop đồng bộ để phản ánh trung thực mức logic thực tế trên chân `rx` và `cts_n`.
- Ngay từ chu kỳ `pclk` tiếp theo (và tại chu kỳ #3 theo bài kiểm `H6.06` / `SH6.01`), khối `apb_uart` đã hoàn toàn ở trạng thái mặc định và sẵn sàng thực thi giao dịch APB mới.

---

## 10. Đặc tả Cầu Chuyển đổi `spi2apb.v` (56-bit SPI Mode 0) & Giải pháp Firmware PIO trên RP2040/RP2350

### 10.1 Cấu trúc Khung SPI Mode 0 Cố định 56 bit (`7 Byte B0..B6`)
Vì khuôn Tiny Tapeout chỉ cung cấp 8 chân vào chuyên dụng (`ui_in[7:0]`) và 8 chân ra chuyên dụng (`uo_out[7:0]`), không đủ 85 chân cho bus APB4 32-bit song song, mô-đun [`rtl/wrapper/spi2apb.v`](../rtl/wrapper/spi2apb.v) đóng vai trò cầu nối chuyển đổi từ giao diện **SPI Slave Mode 0 (`CPOL = 0, CPHA = 0`, MSB trước, $f_{\text{SCLK}} \le 2.5\text{ MHz} = f_{\text{pclk}}/10$)** sang **APB4 Master** nội bộ. Mỗi giao dịch SPI khi `spi_cs_n = 0` có độ dài cố định **56 xung `SCLK` (`7 byte B0..B6`, bit `0..55`)** theo đúng Mục 9 & Mục 11 Đặc tả 1.1:

| Thứ tự Byte | Chỉ số bit (`bit_cnt`) | Sườn lên `SCLK` thứ | MOSI (`Master → Slave`) | MISO (`Slave → Master`) | Hành vi của cầu `spi2apb.v` |
| :---: | :---: | :---: | :--- | :--- | :--- |
| **`B0`** (`cmd`) | `0 .. 7` | `1 .. 8` | `{rw, 3'b000, paddr[5:2]}` (`rw=1`: Ghi, `rw=0`: Đọc) | `8'h00` | Tại sườn lên #8 (`bit_cnt == 7`): chốt `rw_reg <= cmd_nxt[7]`, `addr_idx_reg <= cmd_nxt[3:0]`, `cmd_err_reg <= (cmd_nxt[6:4] != 3'b000)`. Nếu `cmd_err_reg == 1`: khoá không phát giao dịch APB. |
| **`B1`** (Turnaround) | `8 .. 15` | `9 .. 16` | `8'h00` | `8'h00` | Nếu là lệnh **ĐỌC hợp lệ (`rw=0, cmd[6:4]==3'b000`)**: kích hoạt giao dịch APB Read (`pstrb = 4'b0000`) ngay sau sườn lên #8 (`bit_cnt == 7`), chốt `data_sr <= prdata` và `pslverr_lat <= pslverr` chỉ sau 2 chu kỳ `pclk`. |
| **`B2`** (Data MSB) | `16 .. 23` | `17 .. 24` | Ghi: `pwdata[31:24]`; Đọc: `8'h00` | Đọc: `prdata[31:24]`; Ghi: `8'h00` | Dịch 32-bit dữ liệu MSB trước qua thanh ghi dùng chung `data_sr[31:0]`. |
| **`B3`** | `24 .. 31` | `25 .. 32` | Ghi: `pwdata[23:16]`; Đọc: `8'h00` | Đọc: `prdata[23:16]`; Ghi: `8'h00` | Tiếp tục dịch `pwdata[23:16]` (khi Ghi) hoặc `prdata[23:16]` (khi Đọc). |
| **`B4`** | `32 .. 39` | `33 .. 40` | Ghi: `pwdata[15:8]`; Đọc: `8'h00` | Đọc: `prdata[15:8]`; Ghi: `8'h00` | Tiếp tục dịch `pwdata[15:8]` (khi Ghi) hoặc `prdata[15:8]` (khi Đọc). |
| **`B5`** (Data LSB) | `40 .. 47` | `41 .. 48` | Ghi: `pwdata[7:0]`; Đọc: `8'h00` | Đọc: `prdata[7:0]`; Ghi: `8'h00` | Nếu là lệnh **GHI hợp lệ (`rw=1, cmd_err_reg==0`)**: ngay tại sườn lên #48 (`bit_cnt == 47`), đủ 32-bit `pwdata[31:0]` đã vào `data_sr`, lập tức kích hoạt giao dịch APB Write (`pstrb = 4'b1111`). |
| **`B6`** (Status) | `48 .. 55` | `49 .. 56` | `8'h00` | **`{6'b000000, cmd_err, pslverr}`** | Tại sườn xuống #54 (`bit_cnt == 54`) xuất `miso_q <= cmd_err_reg` (`B6[1]`); tại sườn xuống #55 (`bit_cnt == 55`) xuất `miso_q <= pslverr_lat` (`B6[0]`). |

*(Quy tắc ánh xạ bus APB4 nội bộ trong `rtl/wrapper/spi2apb.v:161-164`: `assign paddr = {6'd0, addr_idx_reg, 2'b00};`, `assign pstrb = {4{pwrite}};`, `assign pwdata = data_sr;`, `assign spi_miso = cs_n_sync ? 1'b0 : miso_q;` — khi `cmd_err_reg == 1`, FSM khoá không bật `psel` nên không phát sinh giao dịch APB; dùng `pstrb = 4'b1111` khi ghi và `4'b0000` khi đọc theo chuẩn Arm IHI 0024C Mục 2.2 — phủ trọn 7 thanh ghi `0x000..0x018` ứng với `addr_idx_reg = 0..6` cùng các chỉ số `7..15` để kiểm chứng lỗi `E1` qua SPI).*

### 10.2 Định thời Đồng bộ & Ngân sách Chu kỳ Giữa Sườn Lên và Sườn Xuống `SCLK`
- Ở `f_pclk = 25 MHz` (`T_pclk = 40 ns`) và `f_SCLK <= 2.5 MHz` (`T_SCLK >= 400 ns`), một chu kỳ `SCLK` dài ít nhất **`10` chu kỳ `pclk`** và nửa chu kỳ `SCLK` dài ít nhất **`5` chu kỳ `pclk`**.
- **Với lệnh ĐỌC (`rw = 0, cmd[6:4] = 3'b000`):**
  - Tại sườn lên `SCLK` thứ 8 (`bit_cnt == 6'd7`), `spi2apb` chốt xong byte lệnh `B0` và kích hoạt `apb_trig_rd = 1'b1`:
    - Chu kỳ `pclk` $+1$: `APB_SETUP` (`psel <= 1, penable <= 0, pwrite <= 0`).
    - Chu kỳ `pclk` $+2$: `APB_ACCESS` (`psel <= 1, penable <= 1`), chốt ngay `data_sr <= prdata` và `pslverr_lat <= pslverr` rồi về `APB_IDLE`.
  - Suốt byte `B1` (`bit_cnt = 8..15`, kéo dài $\ge 80$ chu kỳ `pclk`), `prdata[31:0]` đã nằm sẵn trong `data_sr`. Tại sườn xuống `SCLK` thứ 16 (`bit_cnt == 6'd16`), bit MSB `data_sr[31]` (`prdata[31]`) được đẩy ra `miso_q` kịp trước sườn lên `SCLK` thứ 17 (bit 16, đầu byte `B2`).
- **Với lệnh GHI (`rw = 1, cmd[6:4] = 3'b000`):**
  - Tại sườn lên `SCLK` thứ 48 (`bit_cnt == 6'd47`, kết thúc byte `B5`), đủ 32 bit `pwdata[31:0]` đã dịch vào `data_sr[31:0]`. Tín hiệu `apb_trig_wr = 1'b1` kích hoạt `APB_SETUP -> APB_ACCESS` (hoàn tất chỉ sau `2` chu kỳ `pclk`), thực hiện ghi APB4 với `pstrb = 4'b1111` và chốt `pslverr_lat <= pslverr`.
  - Cờ `pslverr_lat` nằm ở bit cuối cùng của khung (bit 55, chuẩn bị tại sườn xuống `SCLK` thứ 55 `bit_cnt == 6'd55`), nên có tới **7.5 chu kỳ `SCLK` ($\ge 75$ chu kỳ `pclk`)** thời gian dự phòng.
- **Bảo vệ Huỷ Khung khi `spi_cs_n` Nhả Sớm (`Early CS_n Deassertion`):**
  - Nếu `spi_cs_n` bị kéo về `1` trước sườn lên `SCLK` thứ 48 của lệnh Ghi (`bit_cnt < 47`), `cs_n_sync == 1` lập tức reset `bit_cnt <= 0, rw_reg <= 0, cmd_err_reg <= 0` nên `apb_trig_wr` không bao giờ kích hoạt, **huỷ bỏ hoàn toàn lệnh ghi APB** và bảo vệ các thanh ghi trong `apb_uart`.

### 10.3 Phân tích Giới hạn Phần cứng trên `tt-demo-pcb` (RP2040/RP2350) & Giải pháp Firmware `PIO`

Khi triển khai chip thật lên bo mạch demo Tiny Tapeout (`tt-demo-pcb` dùng vi điều khiển **RP2040 / RP2350**), việc dùng ngoại vi `hardware SPI0` mặc định của RP2040 sẽ thất bại do **2 nguyên nhân phần cứng thực tế**:
1. **Lỗi tự nháy `CSn` của khối IP ARM PrimeCell SSP (`PL022`):** Ở chế độ SPI Mode 0 (`SPO = 0, SPH = 0` tức `CPOL = 0, CPHA = 0`), phần cứng `PL022` tích hợp trong RP2040/RP2350 bắt buộc kéo chân `SPI_CSn` lên mức cao `1` trong `1` chu kỳ `SCLK` sau mỗi khung dữ liệu `4..16` bit để tái đồng bộ thanh ghi dịch. Trong khi đó, `spi2apb` yêu cầu `spi_cs_n = 0` giữ liên tục suốt **56 bit (`7 byte`)** và dùng điều kiện `if (cs_n_sync)` để reset `bit_cnt <= 0`. Nếu `CSn` tự nháy lên `1` sau mỗi 8 hoặc 16 bit, `spi2apb` sẽ bị reset sau từng byte và không bao giờ đếm tới bit thứ 48 để phát giao dịch APB.
2. **Xung đột ma trận chân (`Pin Muxing`) trên `tt-demo-pcb`:** Trên bo mạch Tiny Tapeout, các đường SPI của thiết kế được gán vào `ui_in[2] (spi_cs_n)`, `ui_in[3] (spi_sclk)`, `ui_in[4] (spi_mosi)` và `uo_out[2] (spi_miso)` (trong khi `ui_in[0] = rx, ui_in[1] = cts_n, uo_out[0] = tx, uo_out[1] = rts_n`), nên không khớp với mux cứng `SPI0` (`GPIO17..20 = ui_in[0..3]`) của kênh `PL022` trên RP2040/RP2350.

> [!TIP]
> **Giải pháp Chuẩn Xác trên Bo mạch Thực tế (Mục E1 Báo cáo):**
> Sử dụng máy trạng thái **Programmable I/O (`PIO`)** của RP2040/RP2350 kết hợp điều khiển chân `CSn` bằng `GPIO` phần mềm tách rời khỏi `PL022` ([`firmware/spi56.pio`](../firmware/spi56.pio), [`firmware/spi56_apb_host.c`](../firmware/spi56_apb_host.c), [`firmware/rp2040_pio_spi56.py`](../firmware/rp2040_pio_spi56.py)). Chân `CSn` được hạ xuống `0` sau khi kiểm biên hợp lệ `0 <= reg_idx <= 15`, máy trạng thái `PIO` cấu hình `autopull = autopush = true` với ngưỡng **`threshold = 8` bit** để truyền/nhận liên tục **`7 × 8 bit = 56 bit`** (`B0..B6`) ở tần số mặc định $f_{\text{SCLK}} = 2.0\text{ MHz}$ ($\le 2.5\text{ MHz}$) mà không tạo bất kỳ khe hở nào trên `CSn`, sau đó mới nâng `CSn` lên `1` (kèm timeout từng byte và khôi phục `CSn = 1` an toàn). Chi tiết xem tại Mục 6 của [`docs/asic_implementation.md`](asic_implementation.md).

---

## 11. Đặc tả Ràng buộc Tổng hợp, Kiểm tra Tĩnh (`Q1..Q7`), STA Đa góc (`E7–E8`), LEC (`EQY`), Vật lý `LibreLane` & GLS

### 11.1 Bảy Quy tắc Kiểm tra Tĩnh & Viết Mã Tổng hợp (`Q1..Q7` — Tiêu chí B1 & B2)

Mọi tệp `.v` trong `rtl/` và `wrapper/` bắt buộc vượt qua bộ kiểm định tự động [`asic/lint/lint_audit.py`](../asic/lint/lint_audit.py), `Verilator 5.052 --lint-only -Wall` và `Yosys 0.70`:

| Mã Quy tắc | Tên Quy tắc Thiết kế Vi mạch Số | Yêu cầu Kỹ thuật Bắt buộc | Kết quả Kiểm định Thực tế |
| :---: | :--- | :--- | :--- |
| **`Q1`** | **Sạch cảnh báo `Verilator -Wall`** | `verilator --lint-only -Wall` trên cả `apb_uart` và `tt_um_hust_apb_uart` phải trả về **`0` lỗi, `0` cảnh báo** (đã khử sạch `UNUSED`, `WIDTH`, `CASEINCOMPLETE`, `BLKSEQ`). | **PASS (`0` Errors, `0` Warnings)** |
| **`Q2`** | **Cấm suy diễn Latch (`No Inferred Latch`)** | Mọi khối `always @(*)` tổ hợp phải gán giá trị mặc định ở đầu khối và mọi `case` đều có `default`. Lệnh `yosys proc` và `synth` phải báo **`0` phần tử `$_DLATCH_*` / `dlxtp`**. | **PASS (`0` Latches)** |
| **`Q3`** | **Phân tách phép gán `=` và `<=`** | Khối tuần tự `always @(posedge pclk or negedge presetn)` chỉ dùng phép gán không chặn (`<=`); khối tổ hợp `always @(*)` chỉ dùng phép gán chặn (`=`). | **PASS (`100%` tuân thủ)** |
| **`Q4`** | **Một miền xung nhịp & Reset đồng nhất** | Toàn bộ Flip-Flop dùng chung `posedge pclk` và `negedge presetn`; cấm dùng tín hiệu logic nội bộ làm clock hoặc dùng reset bất đồng bộ từ tín hiệu tổ hợp. | **PASS (`1` clock net `pclk`)** |
| **`Q5`** | **Đồng bộ 2-FF cho mọi đầu vào bất đồng bộ** | Tất cả 5 đầu vào bất đồng bộ (`rx`, `cts_n`, `spi_cs_n`, `spi_sclk`, `spi_mosi`) đều đi qua `sync_2ff` trước khi vào logic nội bộ. | **PASS (`5 / 5` đường có `sync_2ff`)** |
| **`Q6`** | **Cấm cấu trúc phi tổng hợp & Cấm gọi cell thư viện** | Cấm hoàn toàn `initial`, `#delay`, `wait`, `fork/join`, `$display`, `real` hoặc khởi tạo trực tiếp cell `sky130_fd_sc_hd__*` trong `rtl/` và `wrapper/`. | **PASS (`0` vi phạm)** |
| **`Q7`** | **Chống thả nổi chân Tiny Tapeout & Cấm trỏ phân cấp** | Ở RTL sạch `rtl/wrapper/`, `uio_out = 8'b0`, `uio_oe = 8'b0`, `uo_out[7] = 1'b0`; ở netlist mức cổng `src/`, `u_dft_so_gate` khoá cứng `uo_out[7] = ui_in[7] & S_phys[180].Q` (`0` khi `test_mode = 0`); không dùng tên phân cấp `u_apb_uart.xxx`. | **PASS (`100%` tuân thủ)** |

### 11.2 Đặc tả Ràng buộc Định thời Tĩnh Chuẩn (`SDC` — Phân Tách Rõ Cấp Lõi và Cấp Vỏ Tiny Tapeout)

Hai tệp ràng buộc [`asic/constraints/apb_uart.sdc`](../asic/constraints/apb_uart.sdc) (cho lõi `apb_uart` độc lập) và [`asic/sta/tt_wrapper.sdc`](../asic/sta/tt_wrapper.sdc) (cho vỏ `tt_um_hust_apb_uart`) được **đồng bộ chuẩn hóa 100% theo tài liệu hướng dẫn & `base.sdc` của LibreLane**:
- **Xung nhịp gốc (`25.0 MHz`, `40.0 ns`):** Cả `apb_uart.sdc` (`pclk = 40.0000 ns`) và `tt_wrapper.sdc` (`clk = 40.0000 ns`) đều đặt `set_clock_uncertainty 0.2500` dùng chung cho cả Setup và Hold, `set_clock_transition 0.1500`, kèm OCV `set_timing_derate -early 0.9500 / -late 1.0500`.
- **Trễ đầu vào / đầu ra (`I/O Delay`):** Cả hai tệp SDC đều đặt `input_delay = 8.0000 ns` và `output_delay = 8.0000 ns` (`20%` chu kỳ) trên **100% các cổng vào/ra không trừ cổng nào** (kể cả `presetn` / `rst_n` và các chân bất đồng bộ `rx, cts_n, ui_in[4:0]`, tuân thủ đúng cảnh báo Bước 8 của tài liệu hướng dẫn để tránh vi phạm Hold giả khi `input_delay = 0`).
- **Năng lực lái, tải ngõ ra & DRV:** Cả hai tệp SDC đều dùng `set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y}` cho toàn bộ `[all_inputs]`, `set_load -pin_load 0.0334` pF (`33.4 fF`) cho `[all_outputs]`, và kiểm trần DRV chặt chẽ `set_max_transition 0.7500`, `set_max_capacitance 0.2000`, `set_max_fanout 10.0000 [current_design]`.
- **Chính sách ngoại lệ (`Zero False Path` trong SDC cơ sở):** Cả `apb_uart.sdc`, `tt_wrapper.sdc` và luồng P&R LibreLane đều **không cắt bất kỳ `set_false_path`, `set_ideal_network` hay `set_disable_timing` nào trên đường reset và CDC**, nhờ đó cây đệm `presetn / rst_n` được kiểm tra đầy đủ Recovery/Removal và toàn bộ điểm cuối đạt `unconstrained_endpoints = 0`, `DRV = 0/0/0` và Hold dương ở cả 3 góc `ss/tt/ff`! (Riêng trong phân tích MMMC 27-view sau định tuyến, từng chế độ `FUNC_NORMAL`, `ATSPEED_CAPTURE_LOC`, `SCAN_SHIFT` tách riêng `set_case_analysis` trên `ui_in[7], ui_in[5]` để đo chính xác `Fmax` chức năng và biên dịch quét).

### 11.3 Tổng hợp Chỉ số Thực chứng Toàn Luồng ASIC Hậu-DFT (`G2 → G8`, `E7 & E8`)

| Cổng / Hạng mục | Đối tượng & Công cụ Kiểm định | Chỉ số Kỹ thuật Đạt được (Sản phẩm Hậu-DFT Hiện Hành) | Tệp Báo cáo / Minh chứng trong Kho |
| :--- | :--- | :--- | :--- |
| **G4 — Tổng hợp & Compositional Triple-LEC** | `apb_uart` & `tt_um_hust_apb_uart` (`Yosys 0.70` + `SymbiYosys` + `EQY`) | • Lõi sản phẩm sạch `apb_uart`: **`921` ô chuẩn `sky130_fd_sc_hd` (`904` cổng logic/đệm/FF + `17 conb_1`, `0` ô cấm `EXTRA_EXCLUDED_CELLS`)**, diện tích **`7 778.71 µm²`**, **`135` DFF (`120 dfrtp_1 + 15 dfstp_1`)**, **`0` latches**<br>• **Compositional Triple-LEC:** Bổ đề `sdlclkp + dlxtn_1` **`PASS`** + Lõi **`45 / 45` PASS** + Vỏ trước PnR `@ test_mode=0` **`77 / 77` PASS** + **Netlist Silicon sau PnR `@ test_mode=0` `77 / 77` PASS** (`rc=0`) | [`asic/syn/apb_uart_sky130_gl.v`](../asic/syn/apb_uart_sky130_gl.v), [`asic/reports/synthesis/`](../asic/reports/synthesis), [`asic/reports/lec_dft_gls/`](../asic/reports/lec_dft_gls) |
| **G6 (Phần 1) — STA Lõi** | `apb_uart` (`OpenSTA 3.1.0`, 3 góc PVT, chuẩn tài liệu hướng dẫn) | • Setup WS: **`+19.526 ns` (`ss`)**, **`+21.655 ns` (`tt`)**, **`+22.447 ns` (`ff`)**<br>• Hold WS: **`+0.644 ns` (`ss`)**, **`+0.199 ns` (`tt`)**, **`+0.042 ns` (`ff`)**; Recovery **`+30.268..+31.169 ns`**, Removal **`+7.298..+7.632 ns`**<br>• **`0` vi phạm DRV (`max_slew = 0, max_cap = 0, max_fanout = 0`), `0` unconstrained** | `asic/sta/opensta_sky130.log` |
| **G6 (Phần 2) / E7 — STA Vỏ Trước P&R** | `tt_um_hust_apb_uart` (`asic/sta/Makefile`, `OpenSTA` pre-CTS trên `src/tt_um_hust_apb_uart.v`) | • Vỏ hậu-Gate-Level DFT: **`1 001` cells** (`0` `EXTRA_EXCLUDED_CELLS`), diện tích **`10 998.05 µm²`** (`src/` trước OpenROAD: `966` cells), **`191` DFF (`181` Scan FF `170 sdfrtp_1 + 11 sdfstp_1` + `10` CDC)** + **`8 × sdlclkp_2` ICG (`177/181` FF = `97.79%`)** + **`8` `dlxtn_1` Lockup**, **`0 / 0 / 0` DRV cả 3 góc** *(đã tích hợp cây đệm `SCE/RST_N` 2 tầng)*<br>• Góc `ss` (`100 °C, 1.60 V`): **`setup_ws = +18.3566 ns`** *(bán chu kỳ Lockup; đường găng chức năng `FF→FF` đạt **`+31.6352 ns`**)*, **`hold_ws = +0.6204 ns`**<br>• Góc `tt` (`25 °C, 1.80 V`): `setup_ws = +19.0657 ns`, `hold_ws = +0.1894 ns`<br>• Góc `ff` (`-40 °C, 1.95 V`): `setup_ws = +19.3148 ns`, **`hold_ws = +0.0303 ns` (`TNS = 0.0000 ns`, dương ngay trước CTS!)** | `asic/sta/out/ss/summary.txt`, `asic/sta/out/ss/setup_func_r2r.rpt`, `asic/sta/out/tt_um_hust_apb_uart.stat.txt` |
| **Tiêu chí E8 — 6 Thí nghiệm Độ nhạy SDC** | `asic/sta/run_e8_sensitivity.sh` (`EXP1..EXP6` trên vỏ pre-route) | • **EXP1 (`unc_setup 0.25 → 1.00 ns` @ `ss`):** `setup_ws` giảm tuyến tính `-0.7500 ns` (`+18.3566 → +17.6066 ns`, `0/0/0` DRV)<br>• **EXP2 (`unc_hold 0.25 → 0.00 ns` @ `ff`):** `hold_ws` tăng đúng `+0.2500 ns` (`+0.0303 → +0.2803 ns`, `hold_tns = 0`, `0/0/0` DRV)<br>• **EXP3 (`in/out delay 8.0 → 20.0 ns` @ `ss`):** `setup_ws` giảm xuống `-1.8421 ns` (`setup_tns = -12.2150 ns`) do ngân sách I/O `20+20 = 40 ns` chiếm trọn chu kỳ<br>• **EXP4 (`set_load 0.0334 → 0.1000 pF` @ `ss`):** đường găng nội bộ Lockup `+18.3566 ns` giữ nguyên, xuất hiện `max_slew: 0 → 12` ở chân ngõ ra (`max_cap = 0, max_fanout = 0`)<br>• **EXP5 (`input_delay 8.0 → 0.0 ns` @ `ff`):** `setup_ws = +19.3148 ns`, lộ vi phạm Hold I/O `-0.2521 ns` (`hold_tns = -36.4202 ns`)<br>• **EXP6 (`set_input_transition 2.0 ns` cạnh `inv_2` @ `ss`):** kết quả không đổi (`+18.3566 / +0.6204 ns, 0/0/0 DRV`), xác nhận `set_driving_cell` ghi đè `set_input_transition` | `asic/sta/out/e8_sensitivity.txt` |
| **G7 / Phần C — Layout Vật lý `LibreLane`** | `tt_um_hust_apb_uart` (`LibreLane v3.1.0.dev3`, `80/80` bước, Build `g7_hust_g7_20261210T030359Z_1`) | • Khuôn **1 ô `1×1` (`161.00 × 111.52 µm` = `17 954.7 µm²`)**, **`1 412` stdcells** (`stdcell_area = 12 134.1 µm²` trên `core_area = 16 493.3 µm²`, mật độ **`73.57%`**; cộng `927` `fill/decap` = `2 339` thực thể vật lý), **`191` DFF** (`181` Scan FF + `10` CDC), **`77` hold buffers (`0 × dlygate*`)**, `163` timing buffers, `53 clock buffers` (`+ 4 clk_inv` = `57` CTS cells), `225` tap cells, `1` antenna diode, **`28 419 µm` dây** (dây chuỗi quét OpenDB **`2 791.43 µm`**), **`9 193` vias**, công suất Post-PnR 3 góc (`nom_{ss,tt,ff}_*/power.rpt`): **`SS = 0.490875 mW`, `TT = 0.611624 mW`, `FF = 0.705159 mW`** (VCD `@ 25 MHz`: **`45.02 µW` Idle / `73.63 µW` Active**), IR drop tĩnh **`0.0623 mV`** (`VPWR`; `0.0590 mV` `VGND`; Peak Scan-Shift VCD = **`0.0769 mV`**), `0` Lint Warning<br>• STA Sau Định tuyến (`9` góc LibreLane & **`27/27` góc nhìn MMMC SPEF PASS**): LibreLane Worst Setup = **`+17.9049 ns` @ `max_ss_100C_1v60`** (MMMC `Func/LOC` `+26.8552 ns` / **`Fmax = 105.39 MHz`** `nom_ss` reg2reg; `216.22 MHz` `nom_tt`), **Worst Hold = `+0.0695 ns` @ `max_ff_n40C_1v95` (`+0.0722 ns` @ `min_ff_n40C_1v95`; MMMC `Func/LOC` `+0.0685 ns`, `SCAN_SHIFT` `+0.0788 ns`)**, **`0` DRV trên toàn bộ `27/27` góc nhìn**<br>• Signoff Vật lý: **`Magic DRC = 0`, `KLayout DRC = 0`, `GDS XOR = 0`, `Netgen LVS = 0`, `Antenna = 0`** | [`asic/reports/physical_signoff/metrics.json`](../asic/reports/physical_signoff/metrics.json), [`asic/reports/sta_postpnr/`](../asic/reports/sta_postpnr), [`asic/pnr/tt_um_hust_apb_uart.gds`](../asic/pnr/tt_um_hust_apb_uart.gds) |
| **G8 — Mô phỏng Mức cổng có SDF (`GLS`) & ATPG Replay** | `QuestaSim 2024.1` & `Cocotb 2.1` (`GATES=yes`) | • Lõi `apb_uart` (`asic/syn/apb_uart_sky130_gl.v`): (1) `GLS_SUITE_T01_T20` đạt **`80 / 80` PASS** (`20/20 × 4` lượt functional + SDF `tt/ss` `-sdfmax` + `ff` `-sdfmin`, `25 612` checks); (2) `SUITE=public` (`P1.1..P7.1`) đạt **`20 / 20` PASS (`565 733` checks) Functional VÀ `60 / 60` PASS (`1 697 199` checks, `0` lỗi timing) ở 3 góc SDF `tt, ss, ff`**<br>• Vỏ sau PnR (`test/gate_level_netlist.v` SHA-256 `a9397186...`, GDS `8491f918...`): Cocotb `GATES=yes` **`3 / 3` PASS (`9/9` bài + CI JUnit `3/3`)** + QuestaSim Post-PnR `SUITE=dft_g5` **`16 / 16` PASS** (`367 884` checks, `281 328` bit scan) + **Exact-SAT ATPG (`99.24%` TC, `100.00%` Non-Redundant TC) `225`-Vector Replay 3 góc SDF (`171 000` bit, `0` lỗi) + bắt `8/8` lỗi `F1..F8`** | `asic/gls/post_pnr_dft_gls_summary.json`, `asic/dft/atpg_questa_replay_summary.json`, `asic/gls/questa_gls_sky130.log`, [`test/test.py`](../test/test.py) |

---

## 12. Kế hoạch Kiểm chứng Toàn diện (`62` Yêu cầu `R01..R62`), `16` SVA, Ma trận Truy vết & Đột biến (`15/15` Mutants)

### 12.1 Kiến trúc Khung Kiểm chứng Hộp đen Chuẩn [`dv/`](../dv) (`0` Tham chiếu Phân cấp)

Khung kiểm chứng [`dv/`](../dv) tuân thủ chặt chẽ quy chuẩn tài liệu hướng dẫn:
- **100% Hộp đen (`Black-Box`):** Chỉ kết nối với `apb_uart` thông qua đúng **16 cổng chuẩn** tại [`dv/tb/tb_top.sv`](../dv/tb/tb_top.sv). Lệnh `grep -E "dut\.|tb_top\.dut" dv/tb/` trả về **`0` dòng**, đảm bảo tương thích 100% với mọi bản RTL cài lỗi (Mutants) của Ban tổ chức ở Phần D2.
- **Định dạng Đầu ra Chuẩn Chấm Tự động:** Mỗi bài test kết thúc bằng hàm `tb_pkg::report()` in ra đúng một dòng `PASS <mã> checks=<n> errors=0` (mã thoát `0`) hoặc `FAIL <mã> checks=<n> errors=<m>` (mã thoát khác `0`).
- **Tự Kiểm Khung (`Tiêu chí V5`):** Khi chạy `SUITE=doi` trên module rỗng [`dv/tb/stub/apb_uart.v`](../dv/tb/stub/apb_uart.v), toàn bộ **`44 / 44` bài test đều báo `FAIL` (`0 / 44` PASS)**.

### 12.2 Danh sách `16` Assertion SVA Cấp Cổng trong [`dv/tb/checker.sv`](../dv/tb/checker.sv)

Bộ giám sát giao thức `tb_checker` chạy thường trực ở mọi chu kỳ `pclk` trong suốt tất cả các bài test (`P`, `D`, `B`, `SH`):

| STT | Tên Assertion SVA | Phân loại | Biểu thức Thuộc tính (`SystemVerilog Assertion`) | Mục Đặc tả Kiểm chứng |
| :-: | :--- | :---: | :--- | :--- |
| 1 | `ap_pready_const` | Completer (Gốc) | `@(posedge pclk) pready === 1'b1` *(không dùng `disable iff`, kiểm cả trong reset)* | Mục 2, 5.1: `pready` luôn bằng `1` (`0` wait-state). |
| 2 | `ap_pslverr_only_access` | Completer (Gốc) | `@(posedge pclk) disable iff (!presetn) pslverr \|-> (psel && penable)` | Mục 5.2, `SI-22`: `pslverr` chỉ được bật ở pha Access. |
| 3 | `ap_pslverr_zero_in_reset` | Completer (Gốc) | `@(posedge pclk) !presetn \|-> !pslverr` | Mục 2, `SI-22`, `H1.04`: `pslverr = 0` trong suốt `presetn = 0`. |
| 4 | `ap_prdata_known` | Completer (Gốc) | `@(posedge pclk) disable iff (!presetn) (psel && penable) \|-> !$isunknown(prdata)` | Mục 5.1, `SI-22`: `prdata` không bao giờ chứa `X/Z` trong pha Access. |
| 5 | `ap_reset_outputs` | Completer (Gốc) | `@(posedge pclk) $rose(presetn) \|-> (tx && rts_n && !irq)` | Mục 2, `SI-09`: Đầu ra đúng trạng thái nghỉ ngay khi nhả reset. |
| 6 | `ap_rts_eq` | Completer (Gốc) | `@(posedge pclk) disable iff (!presetn) (psel && penable && !pwrite && paddr == ADDR_STAT && srst_sh == 2'b00) \|-> (rts_n == (prdata[ST_RX_DIS] \|\| prdata[ST_RX_DONE]))` | Mục 6.4, 6.5: `rts_n` khớp `rx_dis \| rx_done` ở chu kỳ đọc `STAT` (trừ 2 chu kỳ sau `soft_rst`). |
| 7 | `ap_penable_after_psel` | Master (Gốc) | `@(posedge pclk) disable iff (!presetn) penable \|-> (psel && $past(psel))` | Mục 5.1: Pha Access (`penable = 1`) phải đi sau pha Setup (`psel = 1`). |
| 8 | `ap_stable_in_access` | Master (Gốc) | `@(posedge pclk) disable iff (!presetn) (psel && !penable) \|=> $stable({paddr, pwrite, pwdata, pstrb})` | Mục 5.1: Địa chỉ và điều khiển APB giữ ổn định từ Setup sang Access. |
| 9 | `ap_psel_hold` | Master (Gốc) | `@(posedge pclk) disable iff (!presetn) (psel && !penable) \|=> psel` | Mục 5.1: `psel` không được tự rớt trước khi hoàn tất pha Access. |
| 10 | **`ap_irq_off`** | Completer (**Đội +1**) | `@(posedge pclk) disable iff (!presetn) ((ier_q == 3'b000)[*3]) \|-> (irq === 1'b0)` | Mục 7, `SI-18`: Khi `IER == 0` đủ 2 chu kỳ phản hồi, chân `irq` buộc bằng `0`. |
| 11 | **`ap_e1_read_zero`** | Completer (**Đội +2**) | `@(posedge pclk) disable iff (!presetn) (psel && penable && !pwrite && !addr_is_valid) \|-> (pslverr === 1'b1 && prdata === 32'h0)` | Mục 5.2 E1: Đọc địa chỉ không hợp lệ phải báo `pslverr = 1` và trả `prdata = 0`. |
| 12 | **`ap_ctrl_reads_zero`** | Completer (**Đội +3**) | `@(posedge pclk) disable iff (!presetn) (psel && penable && !pwrite && (paddr == ADDR_CTRL)) \|-> (pslverr === 1'b0 && prdata === 32'h0)` | Mục 4.4: Đọc `CTRL` (`0x00C`) luôn trả `0x0000_0000` và `pslverr = 0`. |
| 13 | **`ap_rfu_zero`** | Completer (**Đội +4**) | `@(posedge pclk) disable iff (!presetn) (psel && penable && !pwrite && addr_is_valid) \|-> (prdata[rfu] === 0)` | Mục 4.1–4.6: Mọi lần đọc 7 thanh ghi hợp lệ đều trả `0` trên toàn bộ các bit dự phòng `rfu`. |
| 14 | **`ap_outputs_known`** | Completer (**Đội +5**) | `@(posedge pclk) disable iff (!presetn) !$isunknown({tx, rts_n, irq, pready, pslverr})` | Mục 2: Toàn bộ 5 chân điều khiển ra không bao giờ chứa giá trị bất định `X/Z`. |
| 15 | **`ap_soft_rst_outputs`** | Completer (**Đội +6**) | `@(posedge pclk) disable iff (!presetn) wr_soft \|-> ##[1:2] (tx === 1'b1 && irq === 1'b0)` | Mục 4.4, 6.5, 7: Trong cửa sổ `≤ 2 pclk` sau `soft_rst` hợp lệ, `tx` về `1` và `irq` về `0`. |
| 16 | **`ap_tx_no_1pclk_glitch`** | Completer (**Đội +7**) | `@(posedge pclk) disable iff (!presetn) ($fell(tx) && !wr_soft && (srst_sh == 2'b00)) \|=> (wr_soft \|\| (srst_sh != 2'b00) \|\| (tx === 1'b0))` | Mục 6.1, 6.5: Sườn xuống trên `tx` (ngoài cửa sổ `soft_rst`) giữ mức `0` tối thiểu `>= 2 pclk` (`0` gai `1-pclk`). |

### 12.3 Bảng Tách `62` Yêu cầu Kiểm chứng Đơn nguyên (`R01..R62`) & Ma trận Truy vết

Mỗi câu chứa từ **"phải"** trong Đặc tả 1.1 / 1.2 và `SI-01..SI-22` được tách thành một yêu cầu kiểm chứng đơn nguyên `R01..R62` bao trùm toàn hệ thống (từ lõi `apb_uart` `R01..R51`, vỏ `spi2apb/tt_um` `R52..R55` đến luồng ASIC `G2..G9` `R56..R62`; đối ứng với bảng 62 yêu cầu hộp đen chuyên biệt trên riêng 16 cổng lõi `apb_uart` tại Mục 1 của [`docs/verification_plan.md`](verification_plan.md)):

| Mã YC | Mục Đặc tả | Nhóm | Nội dung Yêu cầu Bắt buộc ("Phải...") | Kích thích Kiểm chứng | Quan sát tại 16 Cổng & Giá trị Kỳ vọng | Bài Test & SVA Ánh xạ |
| :---: | :---: | :---: | :--- | :--- | :--- | :--- |
| **`R01`** | `2` | `G1` | Trong suốt `presetn = 0`: `tx = 1, rts_n = 1, irq = 0, pslverr = 0, pready = 1`. | Giữ `presetn = 0` trong 3–5 chu kỳ `pclk` (cả khi bus rảnh và khi ép `psel=1, penable=1`). | `tx===1, rts_n===1, irq===0, pslverr===0, pready===1` ở mọi chu kỳ `presetn=0`. | `P1.1`, `D1.01`, `SH1.01`, `ap_pslverr_zero_in_reset` |
| **`R02`** | `2, SI-09` | `G1` | Ngay tại sườn lên nhả reset `$rose(presetn)`: `tx = 1, rts_n = 1, irq = 0`; sau $\le 2$ chu kỳ `pclk`, `rts_n` chuyển về `0`. | Nhả `presetn` từ `0 → 1`, quan sát tại `$rose(presetn)` và 2 chu kỳ kế tiếp. | Tại `$rose(presetn)`: `tx=1, rts_n=1, irq=0`; sau $\le 2$ `pclk`: `rts_n=0`. | `P1.1`, `D5.02`, `SH1.01`, `ap_reset_outputs` |
| **`R03`** | `4.1..4.7` | `G1` | Giá trị mặc định sau reset của 7 thanh ghi: `STAT = 0x0000_0001`, `BAUD = 0x0000_900D`, 5 thanh ghi còn lại `= 0x0000_0000`. | Sau `tb_start()`, đọc lần lượt 7 địa chỉ `0x000..0x018`. | `prdata` khớp 7 giá trị mặc định, `pslverr = 0`. | `P1.2`, `D1.01`, `SH1.01` |
| **`R04`** | `4` | `G1` | Mọi bit dự phòng (`rfu`) của 7 thanh ghi khi đọc trả về `0`, khi ghi bị bỏ qua. | Ghi `32'hFFFF_FFFF` (với `BAUD` giữ `div_int != 0`) vào `TXDATA, CFG, BAUD, IER`, đọc lại. | `TXDATA[31:8]=0`, `CFG[31:7]=0`, `BAUD[31:16]=0`, `IER[31:3]=0`, `STAT[31:8]=0`, `RXDATA[31:8]=0`. | `P1.3`, `D1.01`, `SH1.01`, `ap_rfu_zero` |
| **`R05`** | `4.4` | `G1` | Đọc `CTRL (0x00C)` luôn trả về `0x0000_0000` với `pslverr = 0`; các bit `start_tx`, `soft_rst` tự xoá về `0`. | Ghi `CTRL` rồi đọc lại `0x00C` nhiều lần ở các trạng thái khác nhau. | `prdata === 32'h0000_0000`, `pslverr === 0`. | `P1.2`, `D1.01`, `SH1.01`, `ap_ctrl_reads_zero` |
| **`R06`** | `4.3, 4.5` | `G1` | Hai bit `CFG.tx_dis (CFG[5])` và `CFG.rx_dis (CFG[6])` phải phản chiếu tức thời lên `STAT[4]` và `STAT[5]`. | Ghi tất cả 4 tổ hợp `{rx_dis, tx_dis} ∈ {00, 01, 10, 11}` vào `CFG`, đọc `STAT`. | `STAT[5:4] === CFG[6:5]` ngay ở giao dịch đọc kế tiếp. | `D1.01`, `D3.03`, `D4.03`, `SH1.01` |
| **`R07`** | `5.1` | `G1` | Ghi theo mặt nạ làn byte `pstrb[3:0]` cho `TXDATA, CFG, BAUD, IER`: chỉ những làn có `pstrb[k] = 1` mới được cập nhật. | Quét tất cả 16 giá trị `pstrb ∈ 4'b0000..4'b1111` trên `TXDATA, CFG, BAUD, IER`. | Dữ liệu đọc lại khớp hoàn toàn mô hình ghép làn `RegModel`. | `P1.3`, `D1.02`, `SH1.01` (Bắt Mutant `M03`) |
| **`R08`** | `5.1` | `G1` | Ghi vào thanh ghi `RW` hợp lệ với `pstrb = 4'b0000` là thao tác rỗng (`no-op`), không đổi thanh ghi và `pslverr = 0`. | Ghi `pstrb = 4'b0000` với dữ liệu ngẫu nhiên vào `TXDATA, CFG, CTRL, BAUD, IER`. | Thanh ghi giữ nguyên giá trị cũ, `pslverr = 0`. | `P1.3`, `D1.02`, `SH1.01` |
| **`R09`** | `5.1` | `G1` | Khi đọc (`pwrite = 0`), giá trị trả về `prdata` không phụ thuộc vào `pstrb`. | Đọc 7 thanh ghi hợp lệ khi bus lái các giá trị `pstrb` khác nhau. | `prdata` luôn trả đủ 32 bit chuẩn của thanh ghi. | `D1.02`, `SH1.01` |
| **`R10`** | `5.1, SI-19` | `G1` | Giao diện APB4 phải chịu được `setup_cycles ∈ {1, 2, 3}`, `penable_extra = 1`, giao dịch nối đuôi `0` chu kỳ nghỉ và cả 3 chế độ `idle_mode ∈ {0, 1, 2}`. | Chạy chuỗi 500 giao dịch APB ngẫu nhiên đổi `idle_mode`, `setup_cycles`, `penable_extra`. | `100%` giao dịch khớp `RegModel`, không phát sinh ghi lặp hay lỗi giả. | `D1.03`, `SH1.01` |
| **`R11`** | `5.2 E1` | `G2` | **Lỗi E1 (Không căn 4 byte):** Mọi địa chỉ có `paddr[1:0] != 2'b00` (cả Đọc và Ghi, bất kể `pstrb`) phải báo `pslverr = 1`. | Đọc và ghi các địa chỉ lệch `0x001, 0x002, 0x003, 0x005..0x01B` với `pstrb` bất kỳ. | `pslverr = 1` ở pha Access; khi đọc `prdata = 0`; mọi thanh ghi không đổi. | `P2.1`, `D2.01`, `SH2.01`, `ap_e1_read_zero` |
| **`R12`** | `5.2 E1` | `G2` | **Lỗi E1 (Ngoài vùng `0x01C..0xFFC`):** Mọi địa chỉ căn 4 byte từ `0x01C` đến `0xFFC` phải báo `pslverr = 1` (nhờ giải mã đủ 12 bit `paddr[11:0]`). | Đọc/ghi `0x01C, 0x020, 0x040, 0x100, 0x400, 0x800, 0xFFC` và quét vét cạn `7 offset thanh ghi (0x000..0x018) × 7 bit cao paddr[11:5] = 49 địa chỉ alias` (cả ghi `0xFFFF_FFFF` & `0x0000_0000`). | `pslverr = 1`, `prdata = 0` khi đọc, các thanh ghi `0x000..0x018` bất biến. | `P2.1`, `D2.01`, `SH2.01` (Bắt Mutant `M04`, `M15`) |
| **`R13`** | `5.2 E2, SI-20` | `G2` | **Lỗi E2:** Ghi (`pwrite = 1`) vào `RXDATA (0x004)` hoặc `STAT (0x010)` luôn báo `pslverr = 1` kể cả khi `pstrb = 4'b0000`, và không được xoá các cờ RX. | Khi đang có `rx_done = 1, parity_err = 1`, thực hiện ghi vào `RXDATA` và `STAT` với `pstrb = 4'h0` và `4'hF`. | `pslverr = 1`; đọc lại `STAT` thấy `rx_done = 1, parity_err = 1` và `RXDATA` còn nguyên. | `D2.01`, `SH2.01` |
| **`R14`** | `5.2 E3` | `G2` | **Lỗi E3:** Khi `STAT.tx_done == 0`, ghi `TXDATA` với `pstrb[0] = 1` hoặc ghi `CTRL` với `pstrb[0] = 1, pwdata[0] = 1` (không kèm `soft_rst`) báo `pslverr = 1`. | Kích hoạt phát khung dài, trong lúc `tx_done = 0` ghi đè `TXDATA` và `CTRL.start_tx = 1`. | `pslverr = 1`, `TXDATA` giữ giá trị cũ, khung đang phát trên chân `tx` không bị hỏng. | `P2.2`, `D2.02`, `SH2.01` |
| **`R15`** | `5.2 E3, SI-04` | `G2` | **Miễn lỗi E3 theo làn byte:** Khi `tx_done == 0`, ghi `TXDATA` với `pstrb[0] = 0` hoặc ghi `CTRL` với `pwdata[0] = 0` / `pstrb[0] = 0` phải đạt `pslverr = 0`. | Trong lúc `tx_done = 0`, ghi `TXDATA` với `pstrb ∈ {4'b0000, 4'b1110}` và ghi `CTRL` với `pwdata = 0`. | `pslverr = 0`, `TXDATA` giữ nguyên. | `D2.02`, `SH2.01` |
| **`R16`** | `5.2 E3, SI-01` | `G2` | **Ưu tiên `soft_rst` trước E3:** Khi `tx_done == 0`, ghi `CTRL` có đồng thời `soft_rst = 1` và `start_tx = 1` (`pstrb = 4'b0011, pwdata = 32'h0000_0101`) phải thực thi `soft_rst` với `pslverr = 0`. | Phát khung đang giữa chừng (`tx_done = 0`), ghi `CTRL = 0x0101` với `pstrb = 4'h3`. | `pslverr = 0`, khung phát dừng ngay (`tx = 1, tx_done = 1`), toàn bộ thanh ghi về reset. | `D2.02`, `SH2.01` |
| **`R17`** | `5.2 E4` | `G2` | **Lỗi E4 khi TX bận hoặc RX bận:** Khi `tx_done == 0` hoặc `rx_busy == 1`, ghi `CFG` (`pstrb[0]=1`) hoặc `BAUD` (`pstrb[0]\|pstrb[1]`) báo `pslverr = 1`. | Lần lượt tạo trạng thái chỉ TX bận, chỉ RX bận (`rx_busy = 1`), và cả hai cùng bận; thử ghi `CFG` và `BAUD`. | `pslverr = 1`, `CFG` và `BAUD` giữ nguyên giá trị cũ. | `D2.03`, `SH2.01` (Bắt Mutant `M05`) |
| **`R18`** | `5.2 E4, SI-02` | `G2` | **Miễn lỗi E4 cho `IER` và làn cao:** Khi TX hoặc RX đang bận, ghi `IER` hoặc ghi `CFG` với `pstrb[0]=0`, ghi `BAUD` với `pstrb[1:0]=2'b00` luôn đạt `pslverr = 0`. | Trong lúc `tx_done = 0` và `rx_busy = 1`, ghi đổi `IER`, ghi `CFG` với `pstrb = 4'b1110`, ghi `BAUD` với `pstrb = 4'b1100`. | `pslverr = 0`; `IER` cập nhật mới; `CFG` và `BAUD` giữ nguyên. | `D2.03`, `SH2.01` |
| **`R19`** | `5.2 E5, SI-03` | `G2` | **Lỗi E5 theo giá trị ghép `pstrb`:** Khi rảnh, ghi `BAUD` làm giá trị 12-bit ghép `div_int == 0` (`baud_b0_zero & baud_b1_zero == 1`) báo `pslverr = 1` (kể cả xoá từng byte qua `pstrb[0]` hoặc `pstrb[1]`). | Từ `BAUD = 0x900D`, ghi `pstrb=4'b0001, pwdata=0` ($\Rightarrow$ `div_int=0` $\Rightarrow$ `E5`); từ `BAUD = 0x9100`, ghi `pstrb=4'b0001, pwdata=0` ($\Rightarrow$ `div_int=0x100` $\Rightarrow$ OK), rồi tiếp tục ghi `pstrb=4'b0010, pwdata=0x9000` ($\Rightarrow$ `div_int=0` $\Rightarrow$ `E5`). | Lần 1 báo `pslverr = 1`; lần 2 `pslverr = 0` (`BAUD = 0x9100`); lần 3 báo `pslverr = 1` (`BAUD` giữ `0x9100`). | `P2.3`, `D2.04`, `SH2.01` (Bắt Mutant `M06`) |
| **`R20`** | `5.2, SI-21` | `G2` | **Bất biến trạng thái khi lỗi:** Trong mọi giao dịch trả về `pslverr = 1` (kể cả chồng lấn `E4 + E5`), không một thanh ghi hay cờ trạng thái nào bị biến đổi. | Thực hiện chuỗi ghi gây lỗi `E1..E5` và chồng lấn `E4+E5`, đọc lại toàn bộ 7 thanh ghi sau mỗi lần. | Toàn bộ 7 thanh ghi khớp hoàn toàn trạng thái trước giao dịch lỗi. | `P2.1..P2.3`, `D2.01..D2.04`, `SH2.01` |
| **`R21`** | `6.1` | `G3` | Bộ phát `uart_tx` phải phát đúng cấu trúc khung (Start = `0`, $5..8$ bit dữ liệu LSB trước, Parity tùy chọn, $1..2$ bit Stop = `1`) trên **đủ 24 dạng khung**. | Quét toàn bộ 24 dạng khung (`{5,6,7,8} × {N,O,E} × {1,2}`) với các mẫu dữ liệu biên (`0x00, 0x55, 0xAA, 0xFF`, ngẫu nhiên). | `UartExtRx` giải mã đúng 100% dữ liệu, bit Parity và số bit Stop trên chân `tx`. | `P3.1`, `D3.01`, `SH3.01` (Bắt Mutant `M08`) |
| **`R22`** | `4.3, 6.1` | `G3` | Tốc độ bit phát thực tế trên chân `tx` ở cả **7 tốc độ bắt buộc (`2 400..115 200` baud)** phải có độ rộng bit trung bình nằm trong phạm vi $\pm 1.0\%$ danh định. | Đo độ rộng bit trung bình từ sườn xuống bit Start trên `UartExtRx` cho tất cả `24 × 7 = 168` tổ hợp cấu hình × tốc độ. | Sai số độ rộng bit đo được $< 0.05\%$ (nhỏ hơn 20 lần ngưỡng $\pm 1.0\%$). | `P3.1`, `D3.01`, `D3.02`, `SH3.01` (Bắt Mutant `M01`) |
| **`R23`** | `6.1, SI-05` | `G3` | Với khung `5, 6, 7` bit có Parity (`O` hoặc `E`), bit Parity phát ra chỉ được tính trên $N$ bit thấp `TXDATA[N-1:0]`, bỏ qua các bit cao `TXDATA[7:N]`. | Ghi `TXDATA` có các bit cao `[7:N] = 1` (ví dụ `0xE0..0xFF`) ở các cấu hình `5O1, 5E1, 6O1, 6E1, 7O1, 7E1`. | Bit Parity trên chân `tx` khớp hoàn toàn phép XOR của $N$ bit thấp. | `D3.01`, `SH3.01` (Bắt Mutant `M07`) |
| **`R24`** | `6.1, 6.3, SI-06` | `G3` | Thời điểm `STAT.tx_done` chuyển `0 → 1` sau lệnh `start_tx` (khi `cts_n = 0`) phải nằm trong cửa sổ $[t_{\text{start}} + N \cdot b - 2T_{\text{pclk}}, t_{\text{start}} + N \cdot b + 6T_{\text{pclk}}]$ cho cả `1` và `2` bit Stop. | Đo chu kỳ `pclk` chính xác mà `STAT.tx_done` lên `1` trên các khung `5N1..8E2` ở nhiều tốc độ baud (`4 800..115 200`). | Thời điểm `tx_done = 1` nằm trọn trong cửa sổ `SI-06` với cả 1 và 2 bit Stop. | `P3.2`, `D3.03`, `SH3.02` |
| **`R25`** | `6.3, SI-07` | `G3` | Khi `cts_n = 1` trước lúc phát, bộ phát giữ `tx = 1`, `tx_done = 0` và đợi tới khi `cts_n` hạ xuống `0` mới phát bit Start đủ độ rộng 16 `tick`. | Giữ `cts_n = 1`, ghi `start_tx = 1`, chờ 5–20 chu kỳ bit rồi hạ `cts_n = 0` ở các pha lệch `pclk` khác nhau. | `tx === 1` suốt lúc `cts_n = 1`; sau khi `cts_n = 0`, khung phát ra nguyên vẹn với bit Start rộng đúng $1.0 \cdot b$. | `P3.3`, `D3.04`, `SH3.02` |
| **`R26`** | `6.3` | `G3` | Nếu `cts_n` chuyển từ `0 → 1` sau khi bit Start đã bắt đầu, khung đang phát vẫn phải phát hết trọn vẹn; khung kế tiếp mới bị chặn. | Kéo `cts_n` lên `1` tại giữa bit Start, giữa bit Data và giữa bit Parity; đồng thời nạp sẵn khung thứ hai. | Khung thứ nhất hoàn tất 100% đúng dữ liệu; khung thứ hai đợi tới khi `cts_n` hạ về `0`. | `P3.3`, `D3.04`, `SH3.02` |
| **`R27`** | `6.1, SI-13` | `G3` | Khi `CFG.tx_dis = 1`: `tx = 1, tx_done = 1`; ghi `CTRL.start_tx = 1` bị bỏ qua với `pslverr = 0` và khi mở lại `tx_dis = 0` không được tự phát khung cũ. | Đặt `tx_dis = 1`, ghi `TXDATA = 0xA5` và `CTRL.start_tx = 1`; sau đó xoá `tx_dis = 0` và quan sát `tx`, `STAT.tx_done`. | `pslverr = 0`, `tx` giữ mức `1` liên tục, `tx_done = 1`, không có khung nào phát ra khi mở `tx_dis = 0`. | `D3.03`, `SH3.02` (Bắt Mutant `M12`) |
| **`R28`** | `6.1` | `G3` | Chốt cấu hình khung phát khi nhận `start_tx`: mọi dữ liệu và cấu hình của khung đang phát không bị biến dạng cho tới khi `tx_done = 1`. | Phát chuỗi khung nối đuôi liên tiếp, đổi `TXDATA` ngay tại chu kỳ `tx_done` vừa lên `1`. | Không một khung nào bị trộn bit giữa byte cũ và byte mới. | `D3.01`, `SH3.01` |
| **`R29`** | `6.2` | `G4` | Bộ thu `uart_rx` phải thu đúng **đủ 24 dạng khung** ở tốc độ danh định ($\delta = 0\%$), căn phải dữ liệu `5..8` bit vào `RXDATA` với các bit cao `[7:N] = 0`. | Phát từ `UartExtTx` đủ 24 dạng khung ở `115 200` baud và các tốc độ bắt buộc với $\delta = 0\%$. | `RXDATA` khớp 100% dữ liệu đã che mặt nạ $N$ bit, `rx_done = 1, parity_err = 0, frame_err = 0`. | `P4.1`, `D4.01`, `SH4.01` |
| **`R30`** | `6.2` | `G4` | Bộ thu phải thu đúng không lỗi trên toàn bộ không gian **`24 dạng khung × 7 tốc độ bắt buộc × δ ∈ {0%, +2.0%, -2.0%} = 504` tổ hợp**. | Quét trọn vẹn 504 tổ hợp cấu hình × tốc độ × độ lệch $\delta \in \{0, +2\%, -2\%\}$ (bao gồm các khung nối đuôi). | `100%` khung thu đúng dữ liệu, `parity_err = 0, frame_err = 0, overrun = 0`. | `D4.01`, `D4.02`, `SH4.01`, `SH4.02`, `SH4.03` |
| **`R31`** | `6.2, SI-16` | `G4` | Mọi xung mức thấp trên đường `rx` đang nghỉ có độ rộng $< 0.4$ bit (`0.10, 0.25, 0.30, 0.37, 0.39` bit) phải bị lọc bỏ, không tạo khung và không bật cờ. | Tiêm các xung thấp `0.10..0.39` bit ở nhiều tốc độ baud và nhiều pha `pclk`, sau đó gửi ngay 1 khung hợp lệ. | Sau xung nhiễu: `rx_done = 0, rx_busy = 0, parity_err = 0, frame_err = 0`; khung hợp lệ theo sau thu đúng 100%. | `P4.2`, `D4.04`, `SH4.04` (Bắt Mutant `M10`) |
| **`R32`** | `6.2, SI-10` | `G4` | Khi khung nhận bị sai Parity (với cả Parity Chẵn và Lẻ trên `5..8` bit), DUT phải bật `STAT.parity_err = 1, rx_done = 1` và vẫn nạp byte dữ liệu vào `RXDATA`. | Tiêm lỗi đảo bit Parity cho các khung `5O1..8E2`, kiểm tra `STAT` và `RXDATA`, sau đó gửi khung đúng Parity. | Khung lỗi: `rx_done = 1, parity_err = 1, frame_err = 0`, `RXDATA` chứa đúng byte đã gửi; khung sau: `parity_err = 0`. | `P4.3`, `D4.05`, `SH4.04` |
| **`R33`** | `6.2, SI-15` | `G4` | Khi khung nhận có bit Stop bằng `0` (ở khung 1-Stop, hoặc chỉ Stop #1 = `0`, hoặc chỉ Stop #2 = `0`, hoặc cả 2 Stop = `0` ở khung 2-Stop), DUT phải bật `STAT.frame_err = 1`. | Tiêm lỗi `inj_s1 = 1, inj_s2 = 0` và `inj_s1 = 0, inj_s2 = 1` và `inj_s1 = 1, inj_s2 = 1` vào khung 2 bit Stop. | Tất cả các trường hợp đều bật `STAT.frame_err = 1, rx_done = 1` và dữ liệu vẫn vào `RXDATA`. | `P4.4`, `D4.05`, `SH4.04` (Bắt Mutant `M09`) |
| **`R34`** | `6.2` | `G4` | Khi một khung vừa sai Parity vừa có bit Stop bằng `0`, cả hai cờ `STAT.parity_err = 1` và `STAT.frame_err = 1` phải cùng bật đồng thời. | Tiêm đồng thời `inj_par = 1` và `inj_s1 = 1` trên cùng một khung. | `STAT.rx_done = 1, parity_err = 1, frame_err = 1`, `RXDATA` nhận đúng byte dữ liệu. | `D4.05`, `SH4.04` |
| **`R35`** | `4.2, 6.2, SI-12` | `G4` | Đọc `RXDATA (0x004)` hợp lệ xoá đồng thời cả 4 cờ `rx_done, parity_err, frame_err, overrun` từ chu kỳ `pclk` kế tiếp; đọc `STAT (0x010)` không xoá cờ nào. | Tạo trạng thái cả 4 cờ `rx_done, parity_err, frame_err, overrun` đều bằng `1`; đọc `STAT` 3 lần liên tiếp rồi đọc `RXDATA` 1 lần. | Sau 3 lần đọc `STAT`: cả 4 cờ vẫn bằng `1`; ngay chu kỳ sau khi đọc `RXDATA`: cả 4 cờ đều về `0`. | `P4.5`, `D4.05`, `D5.01`, `SH4.04` (Bắt Mutant `M02`) |
| **`R36`** | `6.2, SI-08` | `G4` | Thời điểm `rx_done` lên `1` phải nằm trong cửa sổ $[t_{\text{fall}} + (N - 9/16)b + T_{\text{pclk}}, t_{\text{fall}} + (N - 1/2)b + 8T_{\text{pclk}}]$ và `rx_busy` phải về `0` ở cùng chu kỳ đó. | Đọc `STAT` liên tiếp qua giao dịch APB4 2 chu kỳ (`SETUP + ACCESS = 2 T_pclk = 80 ns`, theo `SI-06`/`SI-08`) quanh tâm bit Stop cuối kết hợp quét 16 pha sườn xuống bit Start dịch từng bước `1 T_pclk = 40 ns` (`h_lib.sv`). | `rx_done` bật lên `1` đúng trong cửa sổ `SI-08` ở cả 16 pha, và khi `rx_done == 1` thì `rx_busy == 0`. | `D4.06`, `SH4.04` |
| **`R37`** | `6.2, SI-14` | `G4` | Khi `CFG.rx_dis = 1`: mọi khung phát vào chân `rx` đều bị bỏ qua (`rx_busy = 0, rx_done = 0`, `RXDATA` và cờ lỗi không đổi). | Đặt `CFG.rx_dis = 1`, gửi các khung hợp lệ và khung cài lỗi Parity/Framing trên `rx`; sau đó mở lại `rx_dis = 0` và gửi khung mới. | Suốt lúc `rx_dis = 1`: `STAT` giữ nguyên `rx_busy = 0, rx_done = 0`; sau khi mở `rx_dis = 0`: thu đúng khung mới. | `D4.04`, `SH4.04` |
| **`R38`** | `6.2` | `G4` | Khi đường `rx` bị kéo xuống `0` kéo dài (Break 15–20 bit), DUT chỉ thu **đúng 1 khung `0x00` kèm `frame_err = 1`**, không được tự kích hoạt thu khung thứ hai giả (`overrun = 0`). | Kéo `rx = 0` liên tục trong thời gian 18 bit mà không đọc `RXDATA`, sau đó trả `rx = 1` và kiểm tra `STAT`. | `rx_done = 1, frame_err = 1`, **`overrun = 0`**, `RXDATA = 0x00`; sau khi đọc `RXDATA`, thu khung bình thường kế tiếp đạt `100%`. | `P4.4`, `D4.05`, `SH6.01` |
| **`R39`** | `6.2, SI-11` | `G5` | Khi `rx_done == 1` và khung thứ hai hoàn tất trước khi đọc `RXDATA`: bật `STAT.overrun = 1` và **bảo toàn `RXDATA` của khung thứ nhất**. | Gửi khung #1 (`0xA5`) không đọc `RXDATA`, gửi tiếp khung #2 (`0x3C`), rồi mới đọc `STAT` và `RXDATA`. | `STAT.rx_done = 1, STAT.overrun = 1`, `RXDATA === 0xA5` (byte thứ nhất). | `P4.5`, `P5.1`, `D5.01`, `SH5.01` (Bắt Mutant `M11`) |
| **`R40`** | `6.2, SI-11` | `G5` | Khi xảy ra `overrun` nhiều lớp (3–4 khung đè liên tiếp), ngoài `RXDATA`, cả hai cờ **`parity_err` và `frame_err` của khung đầu tiên cũng phải được bảo toàn**, không bị các khung sau ghi đè. | Kịch bản A: Khung #1 có `parity_err=1, frame_err=0`, khung #2 có `parity_err=0, frame_err=1`, khung #3 sạch. Kịch bản B: Khung #1 sạch (`0, 0`), khung #2 và #3 có lỗi (`1, 1`). | Kịch bản A: `STAT` giữ `parity_err=1, frame_err=0, overrun=1`. Kịch bản B: `STAT` giữ `parity_err=0, frame_err=0, overrun=1`. | `D5.01`, `SH5.01` |
| **`R41`** | `4.2, 6.2` | `G5` | **Đua 1 chu kỳ (`Read RXDATA` đồng thời với `rx_in_valid`):** Nếu đọc `RXDATA` đúng chu kỳ khung thứ hai hoàn tất, lệnh đọc trả về byte #1 và nạp ngay byte #2 vào `RXDATA` với `rx_done = 1, overrun = 0`. | Quét thời điểm đọc `RXDATA` từng bước `1` chu kỳ `pclk` (`40 ns`) đi qua thời điểm tâm bit Stop cuối của khung #2. | Không có điểm quét nào làm mất cả 2 byte; tại đúng điểm trùng chu kỳ, đọc lần 1 ra byte #1, đọc lần 2 ra byte #2 với `overrun = 0`. | `D5.01`, `SH5.01` |
| **`R42`** | `6.4, SI-09` | `G5` | Chân `rts_n` phải thoả mãn bảng chân trị `rts_n = CFG.rx_dis \| STAT.rx_done` trong vòng $\le 2$ chu kỳ `pclk` ở mọi chuyển trạng thái (nhận xong khung, đọc `RXDATA`, bật/tắt `rx_dis`). | Kiểm tra cả 4 tổ hợp `(rx_dis, rx_done) ∈ {00, 01, 10, 11}` và đo số chu kỳ `pclk` từ lúc đọc `RXDATA` / đổi `CFG.rx_dis` tới lúc `rts_n` đổi mức. | `rts_n === (rx_dis \| rx_done)` chỉ sau `1` chu kỳ `pclk` ($\le 2$ `pclk`). | `P5.2`, `D5.02`, `SH5.01`, `ap_rts_eq` (Bắt Mutant `M13`) |
| **`R43`** | `7, SI-18` | `G6` | Ngắt `tx_done_ie (IER[0])`: khi `tx_done = 1`, bật `IER[0] = 1` làm `irq` lên `1` sau $\le 2$ `pclk`; khi bắt đầu phát (`tx_done = 0`), `irq` về `0`; khi phát xong (`tx_done = 1`), `irq` lên `1`. | Bật/tắt `IER[0]` khi rảnh và trong suốt chu trình phát 1 khung UART, đo trễ `irq` theo chu kỳ `pclk`. | `irq` phản ứng đúng sau `1` chu kỳ `pclk` ($\le 2$ `pclk`). | `P6.1`, `D6.02`, `SH6.01`, `ap_irq_off` |
| **`R44`** | `7, SI-18` | `G6` | Ngắt `rx_done_ie (IER[1])`: khi nhận xong khung (`rx_done = 1`) với `IER[1] = 1`, `irq` lên `1` sau $\le 2$ `pclk`; khi đọc `RXDATA` (`rx_done = 0`), `irq` về `0` sau $\le 2$ `pclk`. | Bật `IER = 3'b010`, gửi 1 khung vào `rx`, kiểm tra `irq` trước và ngay sau khi đọc `RXDATA`. | `irq = 1` khi `rx_done = 1`; `irq = 0` sau `1` chu kỳ `pclk` kể từ lệnh đọc `RXDATA`. | `D6.01`, `SH6.01`, `ap_irq_off` |
| **`R45`** | `7, SI-18` | `G6` | Ngắt lỗi gộp `err_ie (IER[2])`: phải kích hoạt `irq = 1` cho **từng cờ riêng biệt** trong cả 3 cờ `parity_err`, `frame_err` và **`overrun`**. | Đặt `IER = 3'b100` (tắt `rx_done_ie`), kích hoạt riêng lẻ từng lỗi: (1) chỉ `parity_err`, (2) chỉ `frame_err`, (3) chỉ `overrun` (2 khung sạch đè nhau). | Cả 3 trường hợp riêng biệt đều làm `irq === 1` sau `1` `pclk`, và `irq` về `0` sau khi đọc `RXDATA`. | `D6.01`, `SH6.01` (Bắt Mutant `M14`) |
| **`R46`** | `6.5, SI-17` | `G6` | `CTRL.soft_rst = 1` khi đang rảnh hoặc đang phát/nhận dở khung phải đưa toàn bộ 7 thanh ghi, `tx = 1, rts_n = 1, irq = 0` về trạng thái mặc định trong $\le 2$ `pclk`. | Đổi tất cả `CFG, BAUD, IER, TXDATA` khác mặc định, tạo cờ lỗi và phát/thu dở khung; ghi `CTRL.soft_rst = 1`. | Sau $\le 2$ `pclk`: `tx=1, irq=0`, 7 thanh ghi đều về đúng giá trị reset mặc định. | `P3.4`, `P6.2`, `D6.03`, `SH6.01`, `ap_outputs_known` |
| **`R47`** | `6.5, SI-17` | `G6` | `CTRL.soft_rst = 1` phải reset cả bộ chia `baud_gen` và sẵn sàng nhận giao dịch APB bình thường ngay từ **chu kỳ `pclk` thứ 3**, đồng thời không tạo khung rác nếu thực hiện `soft_rst` giữa lúc đường `rx = 0` (Break). | Kéo `rx = 0` (Break), ghi `CTRL.soft_rst = 1`, thực hiện đọc/ghi APB ngay tại chu kỳ `pclk` thứ 3 và kiểm tra không có `rx_busy` / `rx_done` giả. | Giao dịch APB ở chu kỳ #3 thành công (`pslverr = 0`), `rx_busy = 0, rx_done = 0` suốt phần còn lại của xung Break. | `D3.04`, `D6.03`, `SH6.01` |
| **`R48`** | `1, 6` | `G7` | Hoạt động **Song công Toàn phần (`Full-Duplex`)**: bộ phát và bộ thu chạy đồng thời hoàn toàn độc lập ở nhiều cấu hình khung, nhiều tốc độ baud kèm điều khiển luồng `cts_n / rts_n` và tiêm lỗi RX. | Truyền nhận song công liên tục `100` ký tự (`P7.1`), đa cấu hình kèm nháy `cts_n` & tiêm lỗi (`D7.01, D7.02`), và **`1 000` ký tự mỗi chiều = `2 000` khung (`SH7.01`)**. | `100%` ký tự cả hai chiều TX và RX khớp hoàn toàn Scoreboard, không rớt hay trễ khung. | `P7.1`, `D7.01`, `D7.02`, `SH7.01` |
| **`R49`** | `4.3 (F3)` | `Bonus` | Hỗ trợ chính xác 4 tốc độ mở rộng **`230 400`, `460 800`, `921 600`, `1 562 500` baud** ở `pclk = 25 MHz` với sai số bộ chia lần lượt `-0.4523% / +0.4694% / +0.4694%` (`< 0.5%`). | Truyền nhận cả hai chiều TX và RX ở `230 400 (0xD006)`, `460 800 (0x6003)` và `921 600 (0xB001)` baud trên nhiều dạng khung và kiểm trực tiếp cận `0.5% + lượng tử hoá 1 pclk`. | `100%` khung thu/phát chính xác, độ lệch tốc độ bit trung bình đo thực tế thoả mãn cận chặt `0.5% + 1 pclk` (`-0.4523% / +0.4694% / +0.4694% < 0.5%`). | `B1.01` |
| **`R50`** | `4.3` | `Bonus` | Bộ chia `baud_gen` không bị tràn số học tại biên `BAUD = 0xFFFF` ($L = 4096$) và không bị treo khi giảm `BAUD` động từ `0xFFFF` xuống `0xB001`. | Ghi `BAUD = 0xFFFF`, đánh thức `baud_en = 1` qua Tick 0 ($L = 4095$) & Tick 1 ($L = 4096$) tới vùng `cnt > 500`, sau đó đổi động `BAUD = 0xB001` và phát/thu khung ở `921 600` baud ngay lập tức. | Khung đầu tiên sau khi đổi `BAUD` bắt đầu ngay không trễ (`< 600` `pclk`) và đạt độ chính xác `100%`. | `B1.01`, `T20 (GLS)` |
| **`R51`** | `6.2 (F4)` | `Bonus` | Bộ thu `uart_rx` phải nhận đúng chuỗi khung dài nhất **12-bit (`8E2`, `8O2`) nối đuôi liên tiếp (`0` thời gian nghỉ)** khi bên phát lệch tốc độ tới **$\delta = \pm 3.0\%..\pm 3.5\%$**. | Phát chuỗi 12 khung `8E2` và `8O2` nối đuôi liên tiếp (`0` idle gap) ở các mức lệch $\delta \in \{-3.5\%, -3.0\%, +3.0\%, +3.5\%\}$. | Toàn bộ 12/12 khung liên tiếp ở mọi mức $\delta$ đều thu đúng `100%`, `parity_err = 0, frame_err = 0`. | `B1.02` |
| **`R52`** | `11` | `Wrapper` | Cầu `spi2apb` giải mã đúng khung 56-bit SPI Mode 0 (`B0 = {rw, 3'b000, paddr[5:2]}`) cho lệnh Ghi (`rw=1`) và lệnh Đọc (`rw=0`), phản hồi đúng `prdata[31:0]` ở `B2..B5` và byte trạng thái `B6 = {6'd0, cmd_err, pslverr}`. | Thực hiện đọc/ghi các thanh ghi qua giao diện SPI 56-bit trong Cocotb (`test/test.py`). | `MISO` (`uo_out[2]`) trả về đúng 32-bit `prdata` ở `B2..B5` và đúng cờ `pslverr` ở `B6[0]`. | `test/test.py` (`RTL` & `GATES=yes`) |
| **`R53`** | `11` | `Wrapper` | Khi byte Header `B0` của khung SPI có `cmd[6:4] != 3'b000`, `spi2apb` phải bật `cmd_err = 1` (`B6 = 0x02`) và không được phát giao dịch APB. | Gửi khung SPI 56-bit với `cmd = 0x95` (`cmd[6:4] = 3'b001`), kiểm tra byte `B6` trên `MISO` và đọc lại thanh ghi. | `B6 === 8'h02` (`cmd_err = 1, pslverr = 0`), không thanh ghi nào bị ghi đè. | `test/test.py` (`test_tt_apb_uart`) |
| **`R54`** | `11` | `Wrapper` | Khi `spi_cs_n` (`ui_in[2]`) bị nhả về `1` sớm giữa khung SPI (`< 48` xung `SCLK`), giao dịch ghi đang dở phải bị huỷ bỏ an toàn. | Nhả `spi_cs_n = 1` trước sườn lên `SCLK` thứ 48 của lệnh Ghi SPI; kiểm tra trạng thái thanh ghi. | `bit_cnt` và `rw_reg` reset về `0`, không phát sinh xung `apb_trig_wr`. | `rtl/wrapper/spi2apb.v`, `test/test.py` |
| **`R55`** | `11, G5` | `Wrapper` | Các chân đầu ra trên `tt_um_hust_apb_uart` (`uo_out[0] = tx`, `uo_out[1] = rts_n`, `uo_out[2] = spi_miso`, `uo_out[5:3] = {parity_err, rx_done, tx_done}`, `uo_out[6] = irq`, `uo_out[7] = test_mode ? scan_out : 1'b0`) phản ánh đúng trạng thái thời gian thực và cách ly hoàn toàn DFT khi `test_mode = 0`. | Kiểm tra trực tiếp `uo_out[7:0]`, `uio_out[7:0]`, `uio_oe[7:0]` trong bài test loopback 921 600 baud trên Cocotb và bài `G5.01..G5.04` trên QuestaSim. | Khi `test_mode = 0`: `uo_out[7] === 0` (`16 524` mẫu ở `G5.03`, `77/77` EQY), `uio_out === 8'h00`, `uio_oe === 8'h00`; khi `test_mode = 1`: dịch chính xác `181` FF chuỗi quét. | `test/test.py` (`RTL` & `GATES=yes`), `G5.01..G5.04` |
| **`R56`** | `B1` | `ASIC` | Mã nguồn RTL đạt `0` cảnh báo `Verilator -Wall` và vượt qua 7 quy tắc `Q1..Q7`. | Chạy `asic/lint/lint_audit.py` và `asic/lint/run_lint.sh`. | `0` lỗi, `0` cảnh báo trên cả 8 tệp RTL/Wrapper. | Cổng `G2` (`asic/lint/lint_audit.py`, `asic/lint/run_lint.sh`) |
| **`R57`** | `B2, B3, G5` | `ASIC` | Tổng hợp `Yosys` sang `sky130_fd_sc_hd` đạt `0` latch (`921` ô `sky130`, `135` FF, `7 778.71 µm²`, `0` ô cấm `EXTRA_EXCLUDED_CELLS` cho lõi sạch) và chứng minh tương đương hình thức hợp thành bằng `EQY`. | Chạy `asic/syn/synth_sky130.ys`, `eqy -f asic/lec/apb_uart.eqy` và `eqy -f asic/lec/tt_wrapper_dft_testmode0.eqy`. | `0` latches, **`45 / 45` partitions lõi** và **`77 / 77` partitions vỏ ở `test_mode=0`** tương đương hoàn toàn (`DONE PASS, rc=0`). | Cổng `G4, G5` (`asic/syn/apb_uart_sky130_gl.v`, `asic/reports/synthesis/core_apb_uart_stat.rpt`, `asic/reports/lec_dft_gls/eqy_equivalence_summary.json`) |
| **`R58`** | `C1, E7` | `ASIC` | Phân tích `OpenSTA` đa góc (`tt, ss, ff`) cho cả lõi `apb_uart` và vỏ `tt_um_hust_apb_uart` đạt `Setup WNS >= 0` ở `ss` (`40 ns`). | Chạy `asic/sta/run_opensta.tcl` và `make -C sta all`. | Lõi sạch `apb_uart`: `Setup(ss) = +19.526 ns`, `Hold(ff) = +0.042 ns`, `Recovery(ss) = +30.268 ns`; Vỏ hậu-Gate-Level DFT trước route (`1 001` cells, `191` FF, `10 998.05 µm²`, `0` ô cấm): `Setup(ss) = +18.3566 ns` (chức năng `FF→FF` `+31.6352 ns`), `Setup(tt) = +19.0657 ns`, `Hold(ff) = +0.0303 ns`. | Cổng `G6`, Tiêu chí `E7` (`asic/sta/opensta_sky130.log`, `asic/sta/out/ss/summary.txt`) |
| **`R59`** | `E8` | `ASIC` | Thực hiện và giải thích đầy đủ 6 thí nghiệm độ nhạy ràng buộc `SDC` (`EXP1..EXP6`), phân biệt rõ mạng pre-route với sau P&R. | Chạy `asic/sta/run_e8_sensitivity.sh` trên netlist `tt_um_hust_apb_uart`. | Định lượng đầy đủ ảnh hưởng của `clock_uncertainty` (setup/hold), `input/output_delay` (`-1.8421 ns` ở `20+20 ns`), `set_load`, và `set_input_transition` cạnh `set_driving_cell`. | Tiêu chí `E8` (`asic/sta/out/e8_sensitivity.txt`) |
| **`R60`** | `C2` | `ASIC` | Hoàn tất luồng vật lý `LibreLane` `80/80` bước đặt vừa khít **1 ô `1×1` (`161.00 × 111.52 µm`)** với `Setup WNS >= 0` và `Hold WNS >= 0` sau định tuyến ở cả 9 góc. | Chạy `scripts/run_pnr_gds.sh`. | Vỏ sản phẩm hậu-Gate-Level DFT: mật độ **`73.57%`** (`1 412` stdcells = `12 134.1 µm²` trên `16 493.3 µm²` core, `17 954.7 µm²` die, cộng `927` `fill/decap` = `2 339` thực thể, `191` FF [`181` Scan FF + `10` CDC], `28 419 µm` dây, `9 193` vias, công suất 3 góc `SS: 0.490875 mW / TT: 0.611624 mW / FF: 0.705159 mW`), Post-Route 9 góc `Setup(max_ss) = +17.905 ns` (`fmax = 105.39 MHz`), `Hold(max_ff) = +0.0695 ns` (`min_ff = +0.0722 ns`), `WNS = TNS = 0`, `0` Max Slew / `0` Max Cap / `0` Max Fanout (`MAX_FANOUT_CONSTRAINT = 10`, `9/9` góc). | Cổng `G7` ([`asic/reports/physical_signoff/metrics.json`](../asic/reports/physical_signoff/metrics.json), [`asic/reports/sta_postpnr/`](../asic/reports/sta_postpnr)) |
| **`R61`** | `C3` | `ASIC` | Signoff vật lý đạt `Magic DRC = 0`, `KLayout DRC = 0`, `GDS XOR = 0`, `Netgen LVS = 0`, `Antenna = 0`. | Kiểm tra `asic/reports/physical_signoff/metrics.json` và các báo cáo DRC/LVS/XOR trong `asic/reports/physical_signoff/`. | Toàn bộ 5 chỉ số kiểm tra vật lý bằng **`0`**, khớp SHA-256 GDS `8491f918...` & PNL `a9397186...`. | Cổng `G7, G9` ([`asic/reports/physical_signoff/`](../asic/reports/physical_signoff)) |
| **`R62`** | `C3, G5, G8` | `ASIC` | Mô phỏng mức cổng (`GLS`) có nạp `SDF` ở cả 3 góc cho lõi (`20/20` P Functional + `60/60` P SDF 3 góc + `80/80` T01..T20), vỏ sau PnR (`16/16` G5 DFT = `367 884` checks + `225`-Vector ATPG SDF Replay = `171 000` bit) và Cocotb `GATES=yes` (`3/3` PASS (`9/9` bài + CI JUnit `3/3`)). | Chạy `vsim -c -do asic/gls/run_gls_sky130.do`, `python asic/gls/run_official_public_suite_gl.py`, `python asic/gls/run_post_pnr_dft_gls.py`, `python asic/dft/run_atpg_questa_replay.py` và `make -C test -B GATES=yes`. | `80/80` GLS lõi + `20/20` `public` GL + **`60/60` `public` SDF `tt/ss/ff` (`1 697 199` checks, `0` lỗi timing)** + **`16/16` Post-PnR G5 SDF GLS** + **`900` lượt mẫu ATPG 4 góc (`225 × 4`, `99.24%` TC, `0` lỗi)** + Cocotb `GATES=yes` `3/3` PASS (`9/9` bài + CI JUnit `3/3`). | Cổng `G8` (`asic/gls/questa_gls_sky130.log`, `asic/dft/atpg_questa_replay_summary.json`, `asic/gls/post_pnr_dft_gls_summary.json`) |

*(Tổng hợp các quy ước giải thích đặc tả `SI-01..SI-22` và kết luận kỹ thuật toàn luồng được trình bày đầy đủ tại Mục 4 ở trên và trong [`docs/asic_implementation.md`](asic_implementation.md)).*

### 12.4 Kết quả Kiểm thử Đột biến (`15 / 15` Mutants Bị Tiêu diệt)

Để chứng minh năng lực bắt lỗi của bộ test `SUITE=doi` (`44` bài = `20 P + 24 D`), kịch bản [`dv/run_mutations.py`](../dv/run_mutations.py) tự động tiêm **15 lỗi đột biến đơn dòng (`M01..M15`)** trải đều qua toàn bộ các mục Đặc tả `4.3, 4.5, 5.1, 5.2, 6.1, 6.2, 6.3, 6.4, 7` (lưu nhật ký tại `dv/results/mutation_results.json` và `dv/results/mutation_results.csv`). Đặc biệt, có **5 lỗi tinh vi (`M05, M07, M12, M14, M15`) lọt qua toàn bộ 20 bài test công khai `P1.1..P7.1`** nhưng bị bộ test mở rộng `D` của đội bắt gọn:

| Mã Mutant | Tệp RTL & Vị trí Cài lỗi | Mục Đặc tả Vi phạm | Mô tả Lỗi Đột biến được Tiêm vào RTL | Kết quả trên 20 Test P | Bài Test `SUITE=doi` Bắt Lỗi Đầu tiên | Kết luận D2 |
| :---: | :--- | :---: | :--- | :---: | :---: | :---: |
| **`M01`** | `rtl/baud_gen.v` (`carry`) | `4.3` | Bỏ phần tích luỹ phân số `div_frac` (ép `carry = 1'b0` $\Rightarrow$ sai số `-3.12%` ở `115 200` baud). | Bị bắt bởi `P3.1` | **`P3.1`** | **KILLED** |
| **`M02`** | `rtl/apb_regs.v` (`overrun_nxt`) | `4.5` | Khi đọc `RXDATA`, quên xoá cờ `overrun_nxt` về `0`. | Bị bắt bởi `P4.5` | **`P4.5`** | **KILLED** |
| **`M03`** | `rtl/apb_regs.v` (`sel_txdata`) | `5.1` | Bỏ kiểm tra làn byte `pstrb[0]` khi ghi `TXDATA` (`if (sel_txdata)` thay vì `if (sel_txdata && pstrb[0])`). | Bị bắt bởi `P1.3` | **`P1.3`** | **KILLED** |
| **`M04`** | `rtl/apb_regs.v` (`sel_txdata`) | `5.2 E1` | Giải mã địa chỉ thiếu bit cao (`paddr[4:0] == ADDR_TXDATA[4:0]` gây lặp địa chỉ ở `0x020..0xFFC`). | Bị bắt bởi `P2.1` | **`P2.1`** | **KILLED** |
| **`M05`** | `rtl/apb_regs.v` (`err_e4`) | `5.2 E4` | Lỗi `E4` quên điều kiện `rx_busy` (cho phép ghi đổi `CFG/BAUD` giữa khung đang nhận khi `tx_done = 1`). | *Lọt qua cả 20 test P!* | **`D2.03`** | **KILLED (Nhờ Test D)** |
| **`M06`** | `rtl/apb_regs.v` (`err_e5`) | `5.2 E5, SI-03` | Kiểm tra lỗi `E5` trên `pwdata[11:0] == 12'd0` thay vì giá trị ghép làn `baud_b0_zero & baud_b1_zero`. | Bị bắt bởi `P2.3` | **`P2.3`** | **KILLED** |
| **`M07`** | `rtl/uart_tx.v` (`par_x`) | `6.1, SI-05` | Tính Parity phát bằng `^tx_data` (trên cả 8 bit chưa che bit cao `[7:N]`) thay vì `^dmasked` cho khung `5/6/7` bit (`H3.09`). | *Lọt qua cả 20 test P!* | **`D3.01`** | **KILLED (Nhờ Test D)** |
| **`M08`** | `rtl/uart_tx.v` (`parity_bit`) | `6.1` | Đảo ngược cực tính Parity Chẵn và Lẻ ở bộ phát TX (`parity_type ? ~par_x : par_x`). | Bị bắt bởi `P3.1` | **`P3.1`** | **KILLED** |
| **`M09`** | `rtl/uart_rx.v` (`S_STOP`) | `6.2, SI-15` | Bộ thu bỏ qua kiểm tra bit Stop thứ hai khi cấu hình 2 bit Stop (`if (1'b0 && stop_two_q && !second_stop)`). | Bị bắt bởi `P4.4` | **`P4.4`** | **KILLED** |
| **`M10`** | `rtl/uart_rx.v` (`S_START`) | `6.2, SI-16` | Bộ thu xác nhận Start bit quá sớm (`tick_count == 4'd2` $\sim 0.19$ bit) nên không lọc được xung nhiễu `0.30..0.39` bit. | Bị bắt bởi `P4.2` | **`P4.2`** | **KILLED** |
| **`M11`** | `rtl/apb_regs.v` (`rxdata_nxt`) | `6.2, SI-11` | Khi xảy ra `overrun`, ghi đè byte mới `rx_in_data` lên `RXDATA` thay vì bảo toàn byte đầu tiên. | Bị bắt bởi `P4.5` | **`P4.5`** | **KILLED** |
| **`M12`** | `rtl/uart_tx.v` (`IDLE`) | `6.3, SI-13` | Bộ phát bỏ qua `CFG.tx_dis` khi nhận lệnh `start_tx` (vẫn phát khung khi `tx_dis = 1`). | *Lọt qua cả 20 test P!* | **`D3.03`** | **KILLED (Nhờ Test D)** |
| **`M13`** | `rtl/uart_rx.v` (`rts_n`) | `6.4, SI-09` | Chân `rts_n` quên ghép cờ `CFG.rx_dis` (`assign rts_n = rts_n_rst \| rx_done;`). | Bị bắt bởi `P2.1` (SVA `ap_rts_eq`) | **`P2.1`** | **KILLED** |
| **`M14`** | `rtl/apb_regs.v` (`err_any_nxt`) | `7, SI-18` | Phương trình ngắt `err_ie (IER[2])` thiếu cờ `overrun_nxt` (chỉ gộp `parity_err_nxt \| frame_err_nxt`). | *Lọt qua cả 20 test P!* | **`D6.01`** | **KILLED (Nhờ Test D)** |
| **`M15`** | `rtl/apb_regs.v` (`sel_txdata`) | `5.2 E1` | Bộ giải mã riêng `TXDATA` bỏ sót duy nhất 1 bit địa chỉ `paddr[10]` (`((paddr & 12'hBFF) == ADDR_TXDATA)`, nhận nhầm `0x400` thành `0x000`). | *Lọt qua cả 20 test P!* | **`D2.01`** | **KILLED (Nhờ Test D)** |

---

### 12.5 Tổng kết Điểm Độ Phủ Mã nguồn Phần D1 (`C = 98.93% ≥ 95.0%` Thô ≡ `100.00%` Khả Đạt)

Nhờ kiến trúc **Gate-Level DFT** giữ thư mục `rtl/` hoàn toàn sạch mã scan, kết quả trích xuất từ `vcover report -du=* -code bfs` trực tiếp trên `SUITE=doi` (`44` bài hộp đen qua đúng 16 cổng chuẩn `apb_uart`, `dv/results/cov_summary.txt` và `dv/results/cov_d1_summary.json`) đạt ngay **`98.93% ≥ 95.00%` (`100.00%` SMT-Filtered Reachable)** mà không cần `--with-dft-cov`:

| Mô-đun RTL | Độ phủ Câu lệnh (`Statement`) | Độ phủ Nhánh (`Branch`) | Độ phủ Trạng thái FSM (`FSM State`) | Độ phủ Chuyển trạng thái (`FSM Trans`) | Giải thích kỹ thuật cho các nhánh mặc định an toàn còn lại |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `apb_uart` | **`100.00%` (`2 / 2`)** | — | — | — | Phủ hoàn toàn `100%` (`2/2` câu lệnh trong mô-đun đỉnh ghép nối). |
| `apb_regs` | **`100.00%` (`96 / 96`)** | **`100.00%` (`33 / 33`)** | — | — | Phủ hoàn toàn `100%` cả Statement và Branch toàn bộ 7 thanh ghi, `E1..E5` và mạng đọc `AND-OR`. |
| `baud_gen` | **`100.00%` (`19 / 19`)** | **`100.00%` (`7 / 7`)** | — | — | Phủ hoàn toàn `100%` (bao gồm biên $L = 4096$ và đổi `BAUD` động). |
| `sync_2ff` | **`100.00%` (`5 / 5`)** | **`100.00%` (`2 / 2`)** | — | — | Phủ hoàn toàn `100%` (loại trừ khỏi scan theo `Q6`). |
| `uart_rx` | **`98.85%` (`86 / 87`)** | **`97.50%` (`39 / 40`)** | **`100.00%` (`5 / 5`)** | **`100.00%` (`9 / 9`)** | Duy nhất `1` nhánh (`1` câu lệnh): nhánh `default:` phòng vệ của FSM 5 trạng thái (`3'd5..3'd7`). |
| `uart_tx` | **`95.16%` (`59 / 62`)** | **`97.05%` (`33 / 34`)** | **`100.00%` (`6 / 6`)** | **`100.00%` (`11 / 11`)** | Duy nhất `1` nhánh (`3` câu lệnh): nhánh `default:` phòng vệ của FSM 6 trạng thái (`3'd6..3'd7`). |
| **Toàn Lõi `apb_uart`** | **`98.52%` (`267 / 271`)** | **`98.28%` (`114 / 116`)** | **`100.00%` (`11 / 11`)** | **`100.00%` (`20 / 20`)** | **Trung bình cộng $C = \frac{98.52\% + 98.28\% + 100.00\%}{3} = \mathbf{98.93\% \ge 95.0\%}$ (`100.00%` khả đạt)** |

---

### 12.6 Kết quả Thực thi Chính thức 108 Bài Test Ẩn Mã hoá (`H1.01..H7.04`)

Thực thi trực tiếp gói mã hoá `protect` version 2 [`dv/hidden-enc/tests_pkg.svp`](../dv/hidden-enc/tests_pkg.svp) qua [`dv/files_hidden.f`](../dv/files_hidden.f) trên **`Siemens Questa Sim-64 2024.1`** (`SIEMENS-VERIF-SIM-RSA-2`, nhật ký kết quả lưu tại `dv/results/summary_hidden_seed1.csv`):

| Nhóm kiểm thử | Dải bài test ẩn | Số bài ĐẠT / Tổng số | Tổng số phép kiểm (`checks`) | Ghi chú |
| :---: | :---: | :---: | :---: | :---: |
| **`G1` — Giao thức APB4** | `H1.01..H1.12` | **`12 / 12` PASS (`100%`)** | `10 497` | `0` lỗi, `0` vi phạm SVA |
| **`G2` — Không gian thanh ghi & `pslverr`** | `H2.01..H2.10` | **`10 / 10` PASS (`100%`)** | `236 509` | `0` lỗi, `0` vi phạm SVA |
| **`G3` — Bộ phát TX & Bộ sinh Baud** | `H3.01..H3.30` | **`30 / 30` PASS (`100%`)** | `10 104 613` | `0` lỗi, `0` vi phạm SVA |
| **`G4` — Bộ thu RX & Lấy mẫu $16\times$** | `H4.01..H4.36` | **`36 / 36` PASS (`100%`)** | `722 978` | `0` lỗi, `0` vi phạm SVA |
| **`G5` — Điều khiển luồng `cts_n / rts_n` & Overrun** | `H5.01..H5.08` | **`8 / 8` PASS (`100%`)** | `621 505` | `0` lỗi, `0` vi phạm SVA |
| **`G6` — Ngắt `irq` & `soft_rst`** | `H6.01..H6.08` | **`8 / 8` PASS (`100%`)** | `49 711` | `0` lỗi, `0` vi phạm SVA |
| **`G7` — Song công (`Full-Duplex`) & Tích hợp** | `H7.01..H7.04` | **`4 / 4` PASS (`100%`)** | `836 039` | `0` lỗi, `0` vi phạm SVA |
| **Tổng cộng Phần A (`SUITE=hidden`)** | **`H1.01..H7.04` (`108` bài)** | **`108 / 108` PASS (`100%`, `0` FAIL)** | **`12 581 852` checks (`0` errors)** | `0` lỗi, `0` vi phạm SVA |
