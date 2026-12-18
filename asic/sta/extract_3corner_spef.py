#!/usr/bin/env python3
"""Extract post-route nom/min/max SPEF parasitics from OpenROAD database via OpenRCX."""
from __future__ import annotations

import pathlib
import shutil
import subprocess
import sys
import tempfile

STA_DIR = pathlib.Path(__file__).resolve().parent
ROOT = STA_DIR.parents[1]
PNR_DIR = ROOT / "asic" / "pnr"
FINAL_DIR = PNR_DIR / "runs" / "hust_g7" / "final"

RCX_CORNERS = (
    ("nom", "/foss/pdks/sky130A/libs.tech/librelane/rules.openrcx.sky130A.nom.calibre"),
    ("min", "/foss/pdks/sky130A/libs.tech/librelane/rules.openrcx.sky130A.min.calibre"),
    ("max", "/foss/pdks/sky130A/libs.tech/librelane/rules.openrcx.sky130A.max.calibre"),
)


def _extract_inside_container() -> int:
    odb_candidates = [
        FINAL_DIR / "odb" / "tt_um_hust_apb_uart.odb",
        PNR_DIR / "tt_um_hust_apb_uart.odb",
    ]
    odb_p = next((p for p in odb_candidates if p.is_file()), odb_candidates[-1])
    if not odb_p.is_file():
        raise FileNotFoundError(f"Missing post-route ODB: {odb_p}")

    out_base = FINAL_DIR if (FINAL_DIR / "odb").is_dir() else PNR_DIR
    lib_tt = "/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
    out_nl = (out_base / "nl" / "tt_um_hust_apb_uart.nl.v") if out_base == FINAL_DIR else (PNR_DIR / "tt_um_hust_apb_uart.nl.v")
    out_nl.parent.mkdir(parents=True, exist_ok=True)

    for idx, (tag, rules_p) in enumerate(RCX_CORNERS):
        out_dir = out_base / "spef" / tag
        out_dir.mkdir(parents=True, exist_ok=True)
        out_spef = out_dir / f"tt_um_hust_apb_uart.{tag}.spef"
        write_nl_cmd = f"write_verilog {out_nl.as_posix()}" if idx == 0 else ""
        tcl = f"""
read_liberty {lib_tt}
read_db {odb_p.as_posix()}
{write_nl_cmd}
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file {rules_p} -lef_res
write_spef {out_spef.as_posix()}
exit
"""
        with tempfile.NamedTemporaryFile("w", suffix=f"_{tag}.tcl", delete=False, encoding="utf-8") as tf:
            tf.write(tcl)
            tcl_path = pathlib.Path(tf.name)
        try:
            r = subprocess.run(["openroad", "-exit", "-no_splash", str(tcl_path)], capture_output=True, text=True)
            if r.returncode != 0 or not out_spef.is_file() or out_spef.stat().st_size < 1024:
                raise RuntimeError(f"OpenRCX extraction failed for corner '{tag}':\n{r.stdout[-2000:]}\n{r.stderr[-2000:]}")
            print(f"  [SPEF OK] {out_spef.relative_to(ROOT)} ({out_spef.stat().st_size / 1024.0:.1f} KB)")
        finally:
            tcl_path.unlink(missing_ok=True)
    return 0


def ensure_3corner_spef(force: bool = False) -> dict[str, pathlib.Path]:
    nl_candidates = [
        FINAL_DIR / "nl" / "tt_um_hust_apb_uart.nl.v",
        PNR_DIR / "tt_um_hust_apb_uart.nl.v",
    ]
    nl_p = next((p for p in nl_candidates if p.is_file() and p.stat().st_size > 1024), nl_candidates[-1])
    existing = {}
    for tag, _ in RCX_CORNERS:
        for base in (FINAL_DIR, PNR_DIR):
            d = base / "spef" / tag
            found = sorted(d.glob("*.spef")) if d.is_dir() else []
            if found and found[0].stat().st_size > 1024:
                existing[tag] = found[0]
                break
    if len(existing) == 3 and nl_p.is_file() and nl_p.stat().st_size > 1024 and not force:
        return existing

    if shutil.which("openroad"):
        _extract_inside_container()
    else:
        cmd = [
            "docker", "run", "--rm",
            "-v", f"{ROOT.as_posix()}:/work",
            "-w", "/work",
            "hpretl/iic-osic-tools:latest",
            "--skip", "python3", "asic/sta/extract_3corner_spef.py", "--force",
        ]
        r = subprocess.run(cmd, text=True)
        if r.returncode != 0:
            raise RuntimeError("Docker OpenROAD SPEF extraction failed")

    out = {}
    for tag, _ in RCX_CORNERS:
        found = []
        for base in (FINAL_DIR, PNR_DIR):
            d = base / "spef" / tag
            if d.is_dir():
                found = sorted(d.glob("*.spef"))
                if found:
                    break
        if not found:
            raise FileNotFoundError(f"Expected SPEF missing after extraction for corner '{tag}'")
        out[tag] = found[0]
    return out


if __name__ == "__main__":
    force_flag = "--force" in sys.argv
    print("[OpenRCX] Extracting 3-corner post-route SPEFs...")
    ensure_3corner_spef(force=force_flag)
    print("[OK] All 3 SPEF corners (nom, min, max) verified on disk.")
