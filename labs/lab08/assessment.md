# Lab 8 – Placement (Project 9, GF180, 40 ns)
## Placement steps (d=60%)
428 cells (synth) -> 854 (+348 taps, +78 endcaps) -> 917 (repair after GPL, +63) -> 932 (CTS, +15 clk buffers).
Area 10,928 -> 15,959 um^2 (+46%). Detailed placement max displacement 21.6 um. 0 setup/hold buffers.
## Legality
check_placement: 0 overlaps / off-site / off-row cells.
Most crowded rows at top edge (y=274-298 um, 42-55%) next to the 43 top-edge pins.
Heat map (p9_lab08_placement.png): logic packed in right half near pins, local bins 80-100%, left ~40% empty.
## Density experiment (same RTL, clock, corners)
| metric | 60% | 45% |
| setup WS | +0.65 ns | +3.34 ns |
| setup WS ss 125C | +1.23 ns | +4.03 ns |
| hold WS | +0.45 ns | +0.42 ns |
| wirelength | 16,298 um | 17,817 um (+9%) |
| DRC/LVS | 0/0 | 0/0 |
Decision: keep PL_TARGET_DENSITY_PCT=45 (5x setup margin for +9% wire).
Note: first 45% run accidentally used sky130 (missing --pdk gf180mcuD); discarded and rerun on GF180.
