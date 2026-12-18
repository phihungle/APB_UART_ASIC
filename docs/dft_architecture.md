# Kiến Trúc Chuỗi Quét DFT Mức Cổng, Khóa Xung `sdlclkp_2` & Kết Quả ATPG (`N = 181` Scan FF)

**Dự án:** Ngoại vi `APB4-UART` (`apb_uart`) & Vi mạch ASIC Tiny Tapeout `sky130A` (`tt_um_hust_apb_uart`)  
**Công nghệ:** `sky130_fd_sc_hd` (`clk = 25,0 MHz`, khuôn `1×1`: `161,00 × 111,52 µm`)

---

## 1. Tổng quan kiến trúc Gate-Level DFT

Để giữ thư mục mã nguồn hành vi [`rtl/`](../rtl) và [`rtl/wrapper/`](../rtl/wrapper) hoàn toàn sạch (không trộn logic mux quét vào mã RTL), toàn bộ hạ tầng kiểm thử sản xuất (DFT) và khóa xung nhịp mức cổng (ICG) được chèn tự động trên netlist tổng hợp thông qua [`asic/dft/insert_gate_scan.py`](../asic/dft/insert_gate_scan.py) để tạo ra [`src/tt_um_hust_apb_uart.v`](../src/tt_um_hust_apb_uart.v):

1. **Chuyển đổi chuỗi quét `181` Flip-Flop & Bảo vệ `10` Flip-Flop CDC:**
   - Toàn bộ **`181/181` Flip-Flop chức năng đồng bộ** được ánh xạ sang cell quét chuẩn `sky130_fd_sc_hd` (`170 × sdfrtp_1` + `11 × sdfstp_1`).
   - Toàn bộ **`10` Flip-Flop đồng bộ miền xung nhịp** (`5` khối `sync_2ff` cho `rx`, `cts_n`, `spi_cs_n`, `spi_sclk`, `spi_mosi`) được giữ nguyên ở cell thường (`4 × dfrtp_1` + `6 × dfstp_1`) theo quy tắc thiết kế `Q6` để không phá vỡ đặc tính chống siêu bền (metastability).
2. **Hợp nhất `8` miền khóa xung `sdlclkp_2` & Cách ly chân `uio_in[0]`:**
   - Gom nhóm điều kiện cho phép xung nhịp thành **`8` cổng khóa xung tích hợp chốt chống gai `sky130_fd_sc_hd__sdlclkp_2`**, khóa xung cho **`177/181` (`97,79%`) Scan FF** khi rỗi (giúp giảm công suất rỗi thực tế đo trên VCD còn **`45,02 µW`** tại `25 MHz`).
   - Chân `uio_in[0]` (`dft_loc_icg_ovr`) đi qua cổng `and2_1` khóa bởi `ui_in[7]` (`test_mode`), đảm bảo khi `test_mode = 0` chân `uio_in[0]` bị cách ly hoàn toàn, còn khi `test_mode = 1` cho phép mở cưỡng bức các cổng ICG trong phép đo Transition Delay kiểu `Pure-LOC`.
3. **Sắp xếp chuỗi quét theo miền xung & `8` chốt khóa `dlxtn_1`:**
   - Thứ tự nối chuỗi `181` Scan FF được gom theo từng miền xung khóa `GCLK_00..07` rồi mới sang miền `clk` gốc, đồng thời tối ưu khoảng cách Manhattan trên mặt bằng đặt cell, rút ngắn chiều dài dây chuỗi quét sau định tuyến còn **`2.791,43 µm`** (`asic/dft/post_route_scan_wirelength.json`).
   - Chèn **`8` chốt mở sườn âm `sky130_fd_sc_hd__dlxtn_1`** (`u_dft_lockup_00..07`) tại ranh giới thoát của `8` miền xung khóa, tạo biên dự trữ Hold liên miền **`+19,89 ns`** mà không làm tăng thêm chu kỳ dịch quét.
4. **Cô lập ngõ ra khi dịch quét (Scan-Shift Output Isolation):**
   - Khi đang dịch chuỗi (`test_mode = 1` và `scan_en = 1`), các ngõ ra chức năng được kẹp về mức nghỉ an toàn (`uo_out[0] = tx = 1`, `uo_out[1] = rts_n = 1`, `uo_out[6:2] = 0`). Khi `test_mode = 0`, cổng `u_dft_so_gate` khóa cứng `uo_out[7] = scan_out = 0`.

---

## 2. Sơ đồ khối & Bảng chế độ hoạt động

```mermaid
flowchart LR
    subgraph PINS["Chân điều khiển trên Wrapper"]
        CLK["clk (25 MHz)"]
        TM["ui_in[7] (test_mode)"]
        SE["ui_in[5] (scan_en)"]
        SI["ui_in[6] (scan_in)"]
        OVR["uio_in[0] (icg_ovr)"]
        RN["rst_n"]
    end

    SCE_ROOT["u_dft_sce_gate<br/>sce = ui_in[7] &amp; ui_in[5]"]
    ICG_OVR["u_dft_icg_sce<br/>icg_sce = ui_in[7] &amp; (ui_in[5] | uio_in[0])"]
    ICG_BANK["8 × sdlclkp_2<br/>(khóa 177/181 Scan FF)"]
    TM & SE --> SCE_ROOT
    TM & SE & OVR --> ICG_OVR
    CLK --> ICG_BANK
    ICG_OVR -.->|".SCE"| ICG_BANK

    subgraph CHAIN["Chuỗi quét 181 Scan FF"]
        DOM_GCLK["8 cụm GCLK_00..07<br/>S_phys[0..176] (177 FF)"]
        LKP["8 × dlxtn_1<br/>Lockup Latches"]
        DOM_CLK["Cụm clk gốc<br/>S_phys[177..180] (4 FF)"]
        DOM_GCLK --> LKP --> DOM_CLK
    end

    SI --> DOM_GCLK
    ICG_BANK ==> DOM_GCLK
    CLK ==> DOM_CLK
    SCE_ROOT -.->|".SCE"| CHAIN
    RN -.-> CHAIN
    DOM_CLK --> SO_GATE["u_dft_so_gate<br/>uo_out[7] = ui_in[7] &amp; S[180]"]
    TM --> SO_GATE
```

| `rst_n` | `ui_in[7]` (`test_mode`) | `ui_in[5]` (`scan_en`) | `uio_in[0]` (`icg_ovr`) | Chế độ vận hành | Hành vi chuỗi quét & Ngõ ra `uo_out[7]` |
| :---: | :---: | :---: | :---: | :--- | :--- |
| `0` | `X` | `X` | `X` | Reset phần cứng | `170` FF về `0`, `11` FF về `1`; `uo_out[7] = 0` khi `test_mode = 0`. |
| `1` | `0` | `X` | `X` | **Chức năng bình thường** | `.SCE = 0`; `8` ICG đóng/mở tự động theo tải UART/SPI; `uo_out[7] = 0` cố định. |
| `1` | `1` | `0` | `0 / 1` | **Chụp song song (Capture)** | Chốt dữ liệu từ ngõ `.D` (`uio_in[0]=1` mở cưỡng bức `8` ICG cho `Pure-LOC`). |
| `1` | `1` | `1` | `X` | **Dịch chuỗi quét (Scan Shift)** | Dịch nối tiếp `scan_in → S[0..180] → uo_out[7]`; cô lập tĩnh `uo_out[6:0] = 7'b000_0011`. |

---

## 3. Phân bổ phần tử nhớ & Kết quả độ phủ ATPG

### 3.1. Phân bổ `191` Flip-Flop theo từng khối

| Khối chức năng | Scan FF | FF qua `sdlclkp_2` | Hạ tầng ICG & Lockup | CDC FF loại trừ (`Q6`) |
| :--- | :---: | :---: | :---: | :---: |
| `u_spi2apb` | `50` | `49` | `2 × sdlclkp_2` + `2 × dlxtn_1` | `6` (`cs_n, sclk, mosi`) |
| `u_apb_regs` | `47` | `47` | `2 × sdlclkp_2` + `2 × dlxtn_1` | `0` |
| `u_baud_gen` | `17` | `16` | `1 × sdlclkp_2` + `1 × dlxtn_1` | `0` |
| `u_uart_tx` | `25` | `25` | `1 × sdlclkp_2` + `1 × dlxtn_1` | `0` |
| `u_uart_rx` | `42` | `40` | `2 × sdlclkp_2` + `2 × dlxtn_1` | `0` |
| Đỉnh `tt_um_hust_apb_uart` | `0` | `0` | — | `4` (`rx, cts_n`) |
| **Tổng toàn chip** | **`181`** | **`177 / 181` (`97,79%`)** | **`8 × sdlclkp_2` + `8 × dlxtn_1`** | **`10`** |

### 3.2. Kết quả sinh mẫu kiểm thử tự động (Post-PnR ATPG)

| Chỉ số ATPG | Netlist trước PnR (`src/`) | Netlist sau PnR (`test/gate_level_netlist.v`) | Ghi chú |
| :--- | :---: | :---: | :--- |
| Tổng lỗi kẹt chân cổng (`Total Faults`) | `6.872` | `7.722` | Tính cả cell CTS, buffer sửa timing và `8` chốt `dlxtn_1`. |
| Lỗi không nối logic (`TI + UU`) | `0` | `54` | Các chân đệm rỗng `uio_in[7:1], ena`. |
| Tổng lỗi khả kiểm cấu trúc (`Testable`) | `6.872` | `7.668` | `7.722 - 54 = 7.668`. |
| Tổng lỗi phát hiện (`Detected = DS + DI`) | `6.820` | `7.610` | `DS = 6.382` (capture) + `DI = 1.228` (shift/isolation). |
| Lỗi dư thừa chứng minh `UNSAT` (`AU`) | `52` | `58` | Chứng minh không ảnh hưởng hàm logic bằng `yices-smt2` (`ND = 0`). |
| **Stuck-At Test Coverage (`Detected / Testable`)** | **`99,24%`** | **`99,24%`** | **`100,00%` Non-Redundant TC**; nén còn **`225` vector** (`Adjacent-Fill`). |
| **At-Speed 25 MHz `Pure-LOC` TDF** | — | **`74,11%`** (`4.439 / 5.990`) | `100,00%` Non-Redundant `LOC`, **`578` vector** phát lại qua 3 góc SDF (`0` lỗi). |
| **At-Speed 25 MHz Hybrid `LOS + LOC` TDF** | — | **`93,26%`** (`5.586 / 5.990`) | `100,00%` Non-Redundant TDF, tổng **`921` vector** (`578 LOC + 343 LOS`). |

---

## 4. Kết quả mô phỏng SDF & Tiêm lỗi phần cứng (`F1..F8`)

- **Kiểm thử giao thức `G5.01..G5.04` sau PnR ([`asic/gls/run_post_pnr_dft_gls.py`](../asic/gls/run_post_pnr_dft_gls.py)):** **`16/16` PASS** (`Functional` + 3 góc SDF `nom_tt, max_ss, min_ff`, `0` lỗi).
- **Replay `225` vector Stuck-At qua 4 chế độ ([`asic/dft/run_atpg_questa_replay.py`](../asic/dft/run_atpg_questa_replay.py)):** **`171.000` bit khớp 100% (`0` lỗi)**.
- **Replay `578` vector `Pure-LOC` TDF ở `25 MHz` qua 3 góc SDF ([`asic/dft/run_tdf_atpg.py`](../asic/dft/run_tdf_atpg.py)):** **`313.854` bit khớp 100% (`0` lỗi)**.
- **Tiêm lỗi đối chứng `F1..F8`:** Phát hiện **`8/8` lỗi** (`F1..F4` đứt/chập chuỗi quét & cách ly chế độ bởi `G5.01..G5.04`; `F5..F8` kẹt cổng tổ hợp nội bộ trên `u_spi2apb`, `u_apb_regs`, `u_baud_gen`, `u_uart_rx` bởi bộ `225` vector ATPG).

---

## 5. Lệnh chạy kiểm chứng DFT & ATPG

```powershell
python -B scripts/sync_tt_src.py
python -B asic/gls/run_post_pnr_dft_gls.py
python -B asic/dft/run_atpg_questa_replay.py
python -B asic/dft/run_tdf_atpg.py --replay-sdf-only
python -B dv/dft/run_fault_injection.py --include-netlist
```
