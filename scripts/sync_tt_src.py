#!/usr/bin/env python3
"""
Verify that src/tt_um_hust_apb_uart.v matches the SHA-256 manifest in
asic/dft/scan_chain_map.json for the behavioral RTL sources in rtl/.
Re-runs asic/dft/insert_gate_scan.py if --rebuild is passed or hashes differ.
"""
from __future__ import annotations

import hashlib
import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC_NETLIST = ROOT / "src" / "tt_um_hust_apb_uart.v"
DFT_MAP_JSON = ROOT / "asic" / "dft" / "scan_chain_map.json"
DFT_SCRIPT = ROOT / "asic" / "dft" / "insert_gate_scan.py"

CLEAN_RTL_FILES = [
    ROOT / "rtl" / "sync_2ff.v",
    ROOT / "rtl" / "baud_gen.v",
    ROOT / "rtl" / "uart_tx.v",
    ROOT / "rtl" / "uart_rx.v",
    ROOT / "rtl" / "apb_regs.v",
    ROOT / "rtl" / "wrapper" / "spi2apb.v",
    ROOT / "rtl" / "wrapper" / "tt_um_hust_apb_uart.v",
]


def sha256_file(p: pathlib.Path) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(65536), b""):
            h.update(b)
    return h.hexdigest()


def is_up_to_date() -> bool:
    if not SRC_NETLIST.is_file() or not DFT_MAP_JSON.is_file():
        return False
    extra_v = [p.name for p in (ROOT / "src").glob("*.v") if p.name != "tt_um_hust_apb_uart.v"]
    if extra_v:
        return False
    try:
        meta = json.loads(DFT_MAP_JSON.read_text(encoding="utf-8"))
    except Exception:
        return False
    if meta.get("gate_level_src_sha256") != sha256_file(SRC_NETLIST):
        return False
    exp_rtl = meta.get("clean_rtl_sha256") or {}
    for f in CLEAN_RTL_FILES:
        rel = f.relative_to(ROOT).as_posix()
        if exp_rtl.get(rel) != sha256_file(f):
            return False
    return True


def main() -> int:
    rebuild = "--rebuild" in sys.argv
    if not rebuild and is_up_to_date():
        print(
            f"[SYNC] Verified gate-level scan netlist: src/tt_um_hust_apb_uart.v "
            f"(SHA-256: {sha256_file(SRC_NETLIST)[:16]}...)"
        )
        return 0

    print("[SYNC] Rebuilding gate-level scan netlist...")
    r = subprocess.run([sys.executable, "-B", str(DFT_SCRIPT)])
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
