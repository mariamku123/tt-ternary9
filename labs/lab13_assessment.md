# Lab 13 - GDSII DRC and Netlist-to-Layout LVS (Project 9, GF180, final ECO design)
## GDS
runs/wokwi/final/gds/tt_um_ccen621.gds, 1.1 MB (Magic stream-out step 57; KLayout stream-out 58, render 59).
Final DRT for this run: 73 -> 16 -> 16 -> 1 -> 1 -> 0 (6 iterations; stronger buffers after slew ECO).
## DRC (Magic, step 62)
Tech gf180mcuD, style drc(full): "No errors found", COUNT 0, illegal overlaps 0.
"Cell boundary was redefined" = harmless (die area from DEF and GDS boundary agree).
Limitation: KLayout DRC and XOR not run in the TT GF180 flow -> Magic is the only DRC sign-off.
## LVS (Netgen, step 66 vs Magic extraction 64)
Devices 494 | 494, nets 505 | 505, cell pin lists equivalent, "Final result: Circuits match uniquely".
All 7 LVS metrics 0 (device/net difference, property fail, unmatched device/net/pin, total).
494 = connected std-cell instances; fill/decap/tap/endcap are physical-only and excluded.
## GDS view (p9_lab13_gds.png)
43 top pins, M4 PDN straps, routed logic in right ~60%, fill/decap in left ~40%, 1x1 tile boundary.
