#!/usr/bin/env python3
"""Static synthesizable RTL design-rule checker for rtl/ and rtl/wrapper/."""
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
RTL_FILES = sorted((ROOT / "rtl").glob("*.v"))
WRAP_FILES = sorted((ROOT / "rtl" / "wrapper").glob("*.v"))
ALL_FILES = RTL_FILES + WRAP_FILES

# Đặc tả Mục 2: Đúng 16 cổng của apb_uart theo (tên, hướng, độ rộng bit)
EXPECTED_APB_UART_PORTS = [
    ("pclk",    "input",  1),
    ("presetn", "input",  1),
    ("psel",    "input",  1),
    ("penable", "input",  1),
    ("pwrite",  "input",  1),
    ("paddr",   "input",  12),
    ("pstrb",   "input",  4),
    ("pwdata",  "input",  32),
    ("pready",  "output", 1),
    ("pslverr", "output", 1),
    ("prdata",  "output", 32),
    ("rx",      "input",  1),
    ("cts_n",   "input",  1),
    ("tx",      "output", 1),
    ("rts_n",   "output", 1),
    ("irq",     "output", 1),
]


def strip_comments(src: str) -> str:
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    src = re.sub(r"//.*", "", src)
    return src


def strip_strings(src: str) -> str:
    return re.sub(r'"(?:\\.|[^"\\])*"', '""', src)


def strip_attributes(src: str) -> str:
    # Không chạm vào always @(*), chỉ xoá attribute dạng (* keep *) hoặc (* attr = val *)
    return re.sub(r"(?<!@)\(\*(?!\s*\)).*?\*\)", " ", src, flags=re.S)


def extract_always_blocks(code: str):
    """Trả về danh sách (header, body) cho mọi khối always (kể cả always @* không ngoặc)."""
    blocks = []
    idx = 0
    always_re = re.compile(r"\balways\b(?:\s*@\s*(?:\(([^)]*)\)|(\*)))?")
    while True:
        m = always_re.search(code[idx:])
        if not m:
            break
        if m.group(1) is not None:
            sens = m.group(1).strip()
        elif m.group(2) is not None:
            sens = "*"
        else:
            sens = "<missing @>"
        pos = idx + m.end()
        while pos < len(code) and code[pos].isspace():
            pos += 1
        if code[pos:].startswith("begin"):
            depth = 0
            tok_re = re.compile(r"\b(begin|end)\b")
            end_pos = pos
            for tm in tok_re.finditer(code[pos:]):
                if tm.group(1) == "begin":
                    depth += 1
                else:
                    depth -= 1
                    if depth == 0:
                        end_pos = pos + tm.end()
                        break
            body = code[pos:end_pos]
            idx = end_pos
        else:
            semi = code.find(";", pos)
            if semi == -1:
                body = code[pos:]
                idx = len(code)
            else:
                body = code[pos : semi + 1]
                idx = semi + 1
        blocks.append((sens, body))
    return blocks


def extract_reset_branch(body: str) -> str | None:
    """Trích thân nhánh if (!presetn) / if (~presetn) hỗ trợ cả begin..end lồng nhau và câu lệnh đơn."""
    m = re.search(r"\bif\s*\(\s*[!~]\s*presetn\s*\)", body)
    if not m:
        return None
    pos = m.end()
    while pos < len(body) and body[pos].isspace():
        pos += 1
    if re.match(r"\bbegin\b", body[pos:]):
        depth = 0
        start_inner = None
        for bm in re.finditer(r"\b(begin|end)\b", body[pos:]):
            if bm.group(1) == "begin":
                depth += 1
                if depth == 1:
                    start_inner = pos + bm.end()
            else:
                depth -= 1
                if depth == 0 and start_inner is not None:
                    return body[start_inner : pos + bm.start()]
        return None
    semi = body.find(";", pos)
    return body[pos : semi + 1] if semi != -1 else None


def check_comb_unconditional_defaults(body: str, filename: str, errors: list[str]) -> None:
    """
    Kiểm tra tĩnh khối always @(*): mọi biến LHS được gán '=' trong thân phải có phép gán mặc định
    vô điều kiện ở mức đỉnh của khối (trước các nhánh if/case/for), trừ biến đếm vòng for cục bộ.
    """
    inner = body.strip()
    if inner.startswith("begin") and inner.endswith("end"):
        inner = inner[len("begin") : -len("end")].strip()

    for_vars = set(re.findall(r"\bfor\s*\(\s*([A-Za-z_]\w*)\s*=", inner))
    all_lhs = set(
        re.findall(r"\b([A-Za-z_]\w*)\s*(?:\[[^\]]+\])?\s*(?<![=!<>])=(?![=])", inner)
    ) - for_vars
    if not all_lhs:
        return

    # Trích phần câu lệnh mức đỉnh (ngoài mọi khối if / case / for / begin..end lồng nhau)
    top_stmts = []
    i = 0
    n = len(inner)
    while i < n:
        while i < n and inner[i].isspace():
            i += 1
        if i >= n:
            break
        if re.match(r"\b(?:if|case|for)\b", inner[i:]):
            # Nhảy qua điều kiện (...) rồi qua thân câu lệnh (begin..end hoặc tới ;)
            m_kw = re.match(r"\b(if|case|for)\b", inner[i:])
            kw = m_kw.group(1)
            i += m_kw.end()
            if kw == "case":
                depth_c = 1
                for cm in re.finditer(r"\b(case|endcase)\b", inner[i:]):
                    depth_c += 1 if cm.group(1) == "case" else -1
                    if depth_c == 0:
                        i += cm.end()
                        break
                continue
            # Nhảy qua (...) của if/for
            while i < n and inner[i] != "(":
                i += 1
            if i < n and inner[i] == "(":
                pdepth = 0
                while i < n:
                    if inner[i] == "(":
                        pdepth += 1
                    elif inner[i] == ")":
                        pdepth -= 1
                        if pdepth == 0:
                            i += 1
                            break
                    i += 1
            # Nhảy qua thân if (và nhánh else nếu có)
            while True:
                while i < n and inner[i].isspace():
                    i += 1
                if inner[i:].startswith("begin"):
                    bdepth = 0
                    for bm in re.finditer(r"\b(begin|end)\b", inner[i:]):
                        bdepth += 1 if bm.group(1) == "begin" else -1
                        if bdepth == 0:
                            i += bm.end()
                            break
                else:
                    semi = inner.find(";", i)
                    i = n if semi == -1 else semi + 1
                while i < n and inner[i].isspace():
                    i += 1
                if re.match(r"\belse\b", inner[i:]):
                    i += 4
                    while i < n and inner[i].isspace():
                        i += 1
                    if re.match(r"\bif\b", inner[i:]):
                        i += 2
                        while i < n and inner[i] != "(":
                            i += 1
                        if i < n and inner[i] == "(":
                            pdepth = 0
                            while i < n:
                                if inner[i] == "(":
                                    pdepth += 1
                                elif inner[i] == ")":
                                    pdepth -= 1
                                    if pdepth == 0:
                                        i += 1
                                        break
                                i += 1
                    continue
                break
        else:
            semi = inner.find(";", i)
            if semi == -1:
                top_stmts.append(inner[i:])
                break
            top_stmts.append(inner[i : semi + 1])
            i = semi + 1

    top_code = "\n".join(top_stmts)
    uncond_lhs = set(
        re.findall(r"\b([A-Za-z_]\w*)\s*(?:\[[^\]]+\])?\s*(?<![=!<>])=(?![=])", top_code)
    )
    missing_default = sorted(all_lhs - uncond_lhs)
    if missing_default:
        errors.append(
            f"{filename}: Khối tổ hợp always @(*) có biến thiếu phép gán mặc định vô điều kiện "
            f"(nguy cơ suy diễn chốt latch - vi phạm Q5): {missing_default}"
        )


def parse_apb_uart_ports(clean_mod: str, errors: list[str]) -> None:
    """Phân tích đầy đủ danh sách cổng của apb_uart: (tên, hướng, độ rộng bit [msb:0])."""
    hdr_m = re.search(r"\bmodule\s+apb_uart\s*\((.*?)\)\s*;", clean_mod, flags=re.S)
    if not hdr_m:
        errors.append("apb_uart.v: Không tìm thấy khai báo module apb_uart (vi phạm Q7)")
        return

    hdr_body = strip_attributes(hdr_m.group(1))
    items = [it.strip() for it in hdr_body.split(",") if it.strip()]
    parsed_ports = []

    cur_dir = None
    cur_width = 1
    cur_signed = False
    decl_re = re.compile(
        r"^(?:(input|output|inout)\b)?\s*(?:(?:wire|reg|logic)\b)?\s*(signed\b)?\s*(?:\[\s*(\d+)\s*:\s*(\d+)\s*\])?\s*([A-Za-z_]\w*)$"
    )

    for item in items:
        m = decl_re.match(item)
        if not m:
            errors.append(f"apb_uart.v: Cú pháp khai báo cổng không hợp lệ '{item}' (vi phạm Q7)")
            return
        pdir, psigned, msb_s, lsb_s, pname = m.groups()
        if pdir is not None:
            cur_dir = pdir
            cur_signed = bool(psigned)
            if msb_s is not None:
                msb, lsb = int(msb_s), int(lsb_s)
                if lsb != 0 or msb < 0:
                    errors.append(
                        f"apb_uart.v: Cổng '{pname}' có dải chỉ số [{msb}:{lsb}] khác chuẩn [W-1:0] (vi phạm Q7)"
                    )
                cur_width = abs(msb - lsb) + 1
            else:
                cur_width = 1
        else:
            if msb_s is not None:
                msb, lsb = int(msb_s), int(lsb_s)
                cur_width = abs(msb - lsb) + 1
        if cur_signed:
            errors.append(f"apb_uart.v: Cổng '{pname}' khai báo 'signed' không khớp đặc tả (vi phạm Q7)")
        if cur_dir is None:
            errors.append(f"apb_uart.v: Cổng '{pname}' thiếu khai báo hướng input/output (vi phạm Q7)")
            return
        parsed_ports.append((pname, cur_dir, cur_width))

    if len(parsed_ports) != len(EXPECTED_APB_UART_PORTS):
        errors.append(
            f"apb_uart.v: Số lượng cổng là {len(parsed_ports)} (yêu cầu đúng {len(EXPECTED_APB_UART_PORTS)} cổng chuẩn - vi phạm Q7)"
        )

    exp_map = {n: (d, w) for n, d, w in EXPECTED_APB_UART_PORTS}
    got_names = [p[0] for p in parsed_ports]
    exp_names = [p[0] for p in EXPECTED_APB_UART_PORTS]
    if got_names != exp_names:
        errors.append(
            f"apb_uart.v: Danh sách/thứ tự tên cổng {got_names} khác chuẩn {exp_names} (vi phạm Q7)"
        )

    for pname, pdir, pwidth in parsed_ports:
        if pname in exp_map:
            exp_dir, exp_w = exp_map[pname]
            if pdir != exp_dir:
                errors.append(
                    f"apb_uart.v: Cổng '{pname}' sai hướng '{pdir}' (đặc tả yêu cầu '{exp_dir}' - vi phạm Q7)"
                )
            if pwidth != exp_w:
                errors.append(
                    f"apb_uart.v: Cổng '{pname}' sai độ rộng {pwidth} bit (đặc tả yêu cầu {exp_w} bit - vi phạm Q7)"
                )


def run_yosys_latch_check(errors: list[str]) -> str:
    """Nếu có yosys trong PATH, kiểm chứng 0 latch trực tiếp bằng pass tổng hợp proc trên cả lõi và wrapper."""
    yosys_bin = shutil.which("yosys")
    if not yosys_bin:
        return "SKIP_NO_YOSYS_IN_PATH (đã kiểm tĩnh phép gán mặc định always @*)"

    rtl_args = " ".join(f'"{p.as_posix()}"' for p in RTL_FILES)
    wrap_only = [p for p in RTL_FILES if p.name != "apb_uart.v"] + WRAP_FILES
    wrap_args = " ".join(f'"{p.as_posix()}"' for p in wrap_only)

    ys_cmd = (
        f"read_verilog -sv {rtl_args}; hierarchy -check -top apb_uart; proc; "
        f"select -assert-none t:$dlatch* t:$adlatch* t:$sr*; check -assert; "
        f"design -reset; read_verilog -sv {wrap_args}; hierarchy -check -top tt_um_hust_apb_uart; proc; "
        f"select -assert-none t:$dlatch* t:$adlatch* t:$sr*; check -assert"
    )
    r = subprocess.run([yosys_bin, "-q", "-p", ys_cmd], capture_output=True, text=True)
    if r.returncode != 0:
        msg = (r.stderr or r.stdout or "Yosys latch check failed").strip().splitlines()[-1]
        errors.append(f"Yosys proc/check phát hiện suy diễn chốt latch hoặc lỗi cấu trúc (vi phạm Q5): {msg}")
        return "FAIL"
    return "PASS (Yosys proc: 0 $dlatch/$adlatch/$sr trên cả apb_uart và tt_um_hust_apb_uart)"


def check_async_only_to_sync2ff(clean_mod: str, mod_name: str, async_ports, errors) -> None:
    """Đảm bảo tín hiệu bất đồng bộ chỉ nối duy nhất vào cổng .async_in của sync_2ff."""
    hdr = re.search(rf"module\s+{mod_name}\b.*?\)\s*;", clean_mod, flags=re.S)
    body_after_hdr = clean_mod[hdr.end() :] if hdr else clean_mod
    for sig in async_ports:
        uses = re.findall(rf"\.\w+\s*\(\s*{re.escape(sig)}\s*\)", body_after_hdr)
        all_refs = re.findall(rf"(?<!\.)\b{re.escape(sig)}\b", body_after_hdr)
        if len(uses) != 1 or not any("async_in" in u for u in uses) or len(all_refs) != 1:
            errors.append(
                f"{mod_name}.v: Tín hiệu bất đồng bộ '{sig}' không đi duy nhất vào cổng .async_in của sync_2ff "
                f"(uses={uses}, refs={len(all_refs)})"
            )


def main() -> int:
    errors = []
    checked_blocks = 0
    checked_cases = 0

    for path in ALL_FILES:
        raw = path.read_bytes()
        if raw.startswith(b"\xef\xbb\xbf"):
            errors.append(f"{path.name}: Có UTF-8 BOM (vi phạm chuẩn công cụ EDA Linux)")
        text = raw.decode("utf-8")
        clean = strip_attributes(strip_strings(strip_comments(text)))

        # Q2: Cấm initial, #delay, system tasks mô phỏng ($display/$finish/$stop/...) và cell công nghệ sky130_
        if re.search(r"\binitial\b", clean):
            errors.append(f"{path.name}: Chứa khối 'initial' trong RTL tổng hợp (vi phạm Q2)")
        if re.search(r"#\s*(?:\d|[A-Za-z_])|(?:<=|=|;|begin)\s*#\s*\(", clean):
            errors.append(f"{path.name}: Chứa '#delay' trong RTL tổng hợp (vi phạm Q2)")
        sys_tasks = re.findall(
            r"\$(?:display|write|strobe|monitor|finish|stop|fatal|error|warning|info|"
            r"dump\w*|time|realtime|random|urandom\w*|readmem[bh]|writemem[bh]|fopen|fclose)\b",
            clean,
        )
        if sys_tasks:
            errors.append(
                f"{path.name}: Chứa system task mô phỏng {sorted(set(sys_tasks))} trong RTL tổng hợp (vi phạm Q2)"
            )
        sky_cells = re.findall(r"\bsky130_\w*", clean)
        if sky_cells:
            errors.append(
                f"{path.name}: Chứa cell công nghệ cứng {sorted(set(sky_cells))} trong RTL tổng hợp"
            )
        if re.search(r"===\s*|!==\s*", clean):
            errors.append(f"{path.name}: Dùng toán tử 4-trạng thái ===/!== trong RTL tổng hợp")
        if re.search(r"\bcasex\b|\bcasez\b", clean):
            errors.append(f"{path.name}: Dùng casex/casez dễ che khuất X trong RTL tổng hợp")
        if re.search(r"\bu_[A-Za-z0-9_]*\s*\.", clean):
            errors.append(f"{path.name}: Chứa truy cập phân cấp nội bộ u_*.* trong RTL tổng hợp")

        blocks = extract_always_blocks(clean)
        for sens, body in blocks:
            checked_blocks += 1
            is_comb = sens == "*"
            is_seq = bool(re.fullmatch(r"posedge\s+pclk\s+or\s+negedge\s+presetn", sens))

            if not (is_comb or is_seq):
                errors.append(
                    f"{path.name}: Danh sách nhạy không chuẩn 'always @({sens})' "
                    f"(vi phạm Q3: chỉ cho phép '*' hoặc 'posedge pclk or negedge presetn')"
                )

            has_nba = bool(re.search(r"(?<![=!<>])<=(?!=)", body))
            has_ba = bool(re.search(r"(?<![=!<>])=(?![=])", body))

            if is_seq:
                if has_ba:
                    errors.append(f"{path.name}: Dùng phép gán chặn '=' trong khối tuần tự (vi phạm Q1)")
                lhs_all = set(
                    re.findall(r"\b([A-Za-z_]\w*)\s*(?:\[[^\]]+\])?\s*<=", body)
                )
                for concat_lhs in re.findall(r"\{([^{}]+)\}\s*<=", body):
                    lhs_all.update(
                        re.findall(r"\b([A-Za-z_]\w*)\b", re.sub(r"\[[^\]]+\]", "", concat_lhs))
                    )
                rst_body = extract_reset_branch(body)
                if rst_body is None:
                    errors.append(f"{path.name}: Khối tuần tự thiếu nhánh 'if (!presetn)'")
                else:
                    lhs_rst = set(
                        re.findall(r"\b([A-Za-z_]\w*)\s*(?:\[[^\]]+\])?\s*<=", rst_body)
                    )
                    for concat_rst in re.findall(r"\{([^{}]+)\}\s*<=", rst_body):
                        lhs_rst.update(
                            re.findall(r"\b([A-Za-z_]\w*)\b", re.sub(r"\[[^\]]+\]", "", concat_rst))
                        )
                    missing_rst = lhs_all - lhs_rst
                    if missing_rst:
                        errors.append(
                            f"{path.name}: Thanh ghi thiếu khởi tạo trong !presetn (nguy cơ X ở GLS): "
                            f"{sorted(missing_rst)}"
                        )

            if is_comb:
                if has_nba:
                    errors.append(f"{path.name}: Dùng phép gán '<=' trong khối tổ hợp always @(*) (vi phạm Q1)")
                check_comb_unconditional_defaults(body, path.name, errors)

            # Q5: Mọi lệnh case (cả tổ hợp và tuần tự) đều phải có nhánh default
            num_case = len(re.findall(r"\bcase\b", body))
            num_default = len(re.findall(r"\bdefault\s*:", body))
            checked_cases += num_case
            if num_case != num_default:
                errors.append(
                    f"{path.name}: Khối always có {num_case} case nhưng {num_default} default (vi phạm Q5)"
                )

    # Q7: Kiểm tra đầy đủ tên, hướng và độ rộng 16 cổng của apb_uart.v
    apb_uart_clean = strip_strings(strip_comments((ROOT / "rtl" / "apb_uart.v").read_text(encoding="utf-8")))
    parse_apb_uart_ports(apb_uart_clean, errors)

    # Q6: Kiểm tra toàn bộ 5 đầu vào bất đồng bộ (rx, cts_n và spi_cs_n, spi_sclk, spi_mosi) đi qua sync_2ff
    check_async_only_to_sync2ff(apb_uart_clean, "apb_uart", ("rx", "cts_n"), errors)
    spi2apb_clean = strip_strings(strip_comments((ROOT / "rtl" / "wrapper" / "spi2apb.v").read_text(encoding="utf-8")))
    check_async_only_to_sync2ff(spi2apb_clean, "spi2apb", ("spi_cs_n", "spi_sclk", "spi_mosi"), errors)

    tt_wrap_clean = strip_strings(
        strip_comments((ROOT / "rtl" / "wrapper" / "tt_um_hust_apb_uart.v").read_text(encoding="utf-8"))
    )
    for ui_bit in ("ui_in[0]", "ui_in[1]"):
        uses = re.findall(rf"\.\w+\s*\(\s*{re.escape(ui_bit)}\s*\)", tt_wrap_clean)
        if len(uses) != 1 or not any("async_in" in u for u in uses):
            errors.append(
                f"tt_um_hust_apb_uart.v: Chân bất đồng bộ '{ui_bit}' không đi duy nhất vào sync_2ff: {uses}"
            )
    for ui_bit, exp_port in (("ui_in[2]", "spi_cs_n"), ("ui_in[3]", "spi_sclk"), ("ui_in[4]", "spi_mosi")):
        uses = re.findall(rf"\.\w+\s*\(\s*{re.escape(ui_bit)}\s*\)", tt_wrap_clean)
        if len(uses) != 1 or not any(exp_port in u for u in uses):
            errors.append(
                f"tt_um_hust_apb_uart.v: Chân SPI '{ui_bit}' không nối duy nhất vào .{exp_port} của u_spi2apb: {uses}"
            )
    for z_bus in ("uio_out", "uio_oe"):
        if not re.search(rf"\bassign\s+{z_bus}\s*=\s*8'(?:b0+|h0+|d0)\s*;", tt_wrap_clean):
            errors.append(f"tt_um_hust_apb_uart.v: '{z_bus}' phải được gán hằng số 0 trong RTL hành vi")
    if not (
        re.search(r"\bassign\s+uo_out\s*=\s*\{\s*1'b0\s*,", tt_wrap_clean)
        or re.search(r"\bassign\s+uo_out\s*\[\s*7\s*\]\s*=\s*1'b0\s*;", tt_wrap_clean)
    ):
        errors.append("tt_um_hust_apb_uart.v: 'uo_out[7]' phải được gán hằng số 1'b0 trong RTL hành vi")

    yosys_latch_status = run_yosys_latch_check(errors)

    print("[LINT] RTL Static Rule Check (Q1..Q7)")
    print(f" Số file kiểm tra      : {len(ALL_FILES)} ({len(RTL_FILES)} RTL lõi + {len(WRAP_FILES)} Wrapper)")
    print(f" Số khối always đã quét: {checked_blocks} (số lệnh case kiểm tra: {checked_cases})")
    print(f" Kiểm chứng Yosys Latch: {yosys_latch_status}")
    if errors:
        print(f" KẾT QUẢ: THẤT BẠI ({len(errors)} lỗi):")
        for e in errors:
            print(f"   [FAIL] {e}")
        return 1

    print("  [PASS] Q1: Combinational '=' and sequential '<=' properly separated")
    print("  [PASS] Q2: No initial, #delay, sim system tasks, sky130 hard cells, or ===/!==")
    print("  [PASS] Q3: Sequential blocks use @(posedge pclk or negedge presetn)")
    print("  [PASS] Q4: All sequential registers initialized under !presetn")
    print(f"  [PASS] Q5: {checked_cases}/{checked_cases} case defaults present, {yosys_latch_status}")
    print("  [PASS] Q6: All 5 async inputs routed exclusively through sync_2ff")
    print("  [PASS] Q7: apb_uart matches 16-port specification")
    return 0


if __name__ == "__main__":
    sys.exit(main())
