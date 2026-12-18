# Place & Route (`asic/pnr/` — Sky130A `1x1` Tile)

LibreLane Place & Route configuration, power-grid DEF template, and final GDSII layout for `tt_um_hust_apb_uart` (`sky130_fd_sc_hd`).

## Files

- [`config_librelane.json`](config_librelane.json): LibreLane flow configuration (synchronized with [`../../src/config.json`](../../src/config.json)).
- [`tt_block_1x1_pg.def`](tt_block_1x1_pg.def): Tiny Tapeout `1x1` tile DEF template (`161.00 x 111.52 um`).
- [`tt_um_hust_apb_uart.gds`](tt_um_hust_apb_uart.gds): Final post-route GDSII layout.
- [`tt_um_hust_apb_uart.lef`](tt_um_hust_apb_uart.lef) · [`tt_um_hust_apb_uart.def`](tt_um_hust_apb_uart.def) · [`tt_um_hust_apb_uart.sdc`](tt_um_hust_apb_uart.sdc) · [`tt_um_hust_apb_uart.odb`](tt_um_hust_apb_uart.odb) · [`tt_um_hust_apb_uart.png`](tt_um_hust_apb_uart.png): Final post-route LEF macro, routed DEF, post-PnR SDC, OpenROAD database, and rendered layout preview.
- [`tt_um_hust_apb_uart.nl.v`](tt_um_hust_apb_uart.nl.v) · [`tt_um_hust_apb_uart.pnl.v`](tt_um_hust_apb_uart.pnl.v) · [`tt_um_hust_apb_uart.spice`](tt_um_hust_apb_uart.spice): Post-PnR unpowered/powered gate-level Verilog netlists and extracted SPICE netlist for LVS.
- [`spef/`](spef) · [`sdf/`](sdf) · [`lib/`](lib): 3-corner OpenRCX extracted parasitics (`nom`, `min`, `max` `.spef`), 9-corner post-route SDF delay files, and 9-corner Liberty timing models.
- [`../reports/physical_signoff/`](../reports/physical_signoff) & [`../reports/sta_postpnr/`](../reports/sta_postpnr): Full `metrics.json`, 9-corner `power.rpt` (`SS: 0.490875 mW`, `TT: 0.611624 mW`, `FF: 0.705159 mW`), DRC, LVS, XOR, and IR-drop reports.

## Physical Implementation Summary

| Metric | Value |
| :--- | :--- |
| **Die / Core Area (`1x1` Tile)** | `161.00 x 111.52 um` (`17,954.72 um^2` die; `16,493.30 um^2` core; `RT_MAX_LAYER = met4`) |
| **Standard Cells & Utilization** | `1,412` active standard cells (`12,134.10 um^2`, `73.57%` utilization; plus `927` fill/decap cells) |
| **Sequential & DFT Elements** | `191` flip-flops (`181` scan FFs + `10` CDC FFs), `8` `sdlclkp_2` clock gates, `8` `dlxtn_1` lockup latches |
| **CTS & Routing** | `57` CTS buffers, `77` hold buffers, `28,419 um` routed wirelength, `9,193` vias |
| **Post-Route STA (`25 MHz`)** | Setup WNS `+26.855 ns` (`max_ss`), hold WNS `+0.0685 ns` (`max_ff`), `0` DRV violations; 9-corner `Fmax = 90.29 MHz` |
| **VCD Power (`25 MHz`, `nom_tt`)** | `45.02 uW` idle / `73.63 uW` active; static `VPWR + VGND` IR drop `0.0769 mV` |
| **Physical Signoff** | `0` Magic DRC, `0` KLayout DRC, `0` GDS XOR, `0` Netgen LVS, `0` antenna violations |

## Rebuild & Inspect Layout

```bash
bash scripts/run_pnr_gds.sh
bash scripts/open_klayout.sh
```
