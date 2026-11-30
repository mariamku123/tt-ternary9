# P9 Lab 7: SRAM Macro and Tap/Endcap Integration Study

## Views (lab07/sram_views.txt): gf180mcu_fd_ip_sram
| Macro | LEF | Liberty | GDS | Verilog | SPICE/CDL | Magic |
|---|---|---|---|---|---|---|
| 64x8, 128x8, 256x8, 512x8 (m8wm1) | yes | yes (15 corners) | yes | yes | yes | yes |

## Footprint vs TT 1x1 tile (lab07/sram_footprint.txt; die 346.64 x 160.72 um, core 51,967 um2)
| Macro | Bits | W x H um | Area um2 | x core | Fits |
|---|---|---|---|---|---|
| 64x8 | 512 | 431.9 x 232.9 | 100,572 | 1.94 | NO |
| 128x8 | 1,024 | 431.9 x 268.9 | 116,119 | 2.23 | NO |
| 256x8 | 2,048 | 431.9 x 340.9 | 147,212 | 2.83 | NO |
| 512x8 | 4,096 | 431.9 x 484.9 | 209,400 | 4.03 | NO |
Even the smallest macro is wider than the tile in both orientations.

## Integration requirements, 64x8 (lab07/sram_pins.txt)
CLASS BLOCK, symmetry X Y R90. Power VDD/VSS on Metal2/3 (TT uses VPWR/VGND on Metal4: needs PDN connect rules
and via stacks). 33 signal pins A, D, Q, CLK, CEN, GWEN, WEN on Metal1-3. OBS on Metal1-3 and Nwell over the
whole macro: needs a pin-access halo, increasing the footprint further.

## Design need
Storage = 6 weight bits + 16 window bits + 27 pipeline bits (~49 bits) in 65 flip-flops = 4,850 um2 (Lab 4).
The smallest SRAM is 512 bits at ~21x that area, single-port 8 bits/access: it cannot supply 3 taps per cycle.

## Tap / endcap check (lab07/tap_config.txt, p9_lab07_taps.png)
Step 19 tapendcapinsertion (before placement): 348 well taps (filltie), staggered ~9 per row, and
78 endcaps = 39 rows x 2. Taps bias N-well/substrate to VPWR/VGND (latch-up protection); tie cells
(tieh/tiel) are different: they drive logic constants.

## Decision: NO-GO for physical SRAM integration
Reasons: does not fit the tile (1.9-4x core), incompatible supply names/layers, routing blockage, and no
functional need (49 bits, parallel access). Flip-flop storage is retained for all downstream labs.
