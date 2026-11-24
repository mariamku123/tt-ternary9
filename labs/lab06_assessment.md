# P9 Lab 6: Floorplan, IO Pins and Power Distribution

## Fixed harness geometry (lab06/floorplan_metrics.txt)
Die 346.64 x 160.72 um = 55,712 um2 (TT 1x1 tile, FP_SIZING absolute: harness-fixed, FP_CORE_UTIL ignored).
Core 339.92 x 152.88 um = 51,967 um2. 39 rows of GF018hv5v_mcu_sc7. 348 tap cells (1,528 um2), 1,155 fill cells.
Std-cell area 15,959 um2 -> utilization 30.7% of core, 28.6% of die (both denominators).
Below the proposal's Ugross >= 60% target: design is small for a 1x1 tile; larger TAPS/2 channels would raise it.

## PDN (lab06/pdn_pins.txt)
Nets VPWR / VGND (TT harness names, supplied by PDK/TT config). Per net: 9 vertical Metal4 straps,
20 Metal1 followpin rails, 180 via stacks Metal1-3 (9 straps x 20 rails): every rail tapped by every strap.
Power-grid violations 0 (VPWR, VGND); worst IR drop 63 uV at 3.3 V. No missing-power warnings in flow logs.
Power (tt): 1.32 mW (internal 0.98, switching 0.34, leakage ~0).

## Pins
43 signal pins, all on the top edge (8 ui_in, 8 uo_out, 24 uio, clk, rst_n, ena), fixed by the harness;
outputs on the left half, inputs on the right half. Logic clusters under the input pins (screenshot).

## Routing / congestion (lab06/congestion.txt)
Detailed routing DRC 62 -> 16 -> 7 -> 0 in 4 iterations; 0 antenna violations; wirelength 16,298 um
(estimate 15,818), 3,031 vias, longest net 300 um.

## Congestion-oriented proposal (not applied)
Lower PL_TARGET_DENSITY_PCT 60 -> ~45 to spread cells into the empty left side, reducing local crowding near the
input pins without changing pins or die. Risk: longer wires against +0.65 ns setup slack, so it must be validated
by post-route STA before adoption.

## Pass gate
No missing supply straps, power grid connected (0 violations), harness boundary unchanged.
