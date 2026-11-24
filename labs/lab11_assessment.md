# Lab 11 - Detailed Routing and Antenna Repair (Project 9, GF180, 40 ns, density 45%)
## Detailed route (TritonRoute, from step 39 global-route checkpoint)
violations 86 -> 9 -> 4 -> 0 (4 iterations); final wirelength 17,817 um, 3,020 vias.
## DRC classification (iteration 0)
Short 43 (M2 41, M3 2); Metal spacing 21 (M2 18, M4 3); Recheck 22 (re-verify markers, not geometry).
No width/via/min-area/antenna errors. Iterations 1-2: M2 shorts only (9, 4). M2 is the busiest layer (51% wire, all Via1 landings).
## Antenna
Checked after GRT (step 40) and after DRT (step 46): 0 net / 0 pin violations.
Repair step 42 ran check only; diodes on ports (41) and repair inserted 0 diodes.
Reason: short nets (max ~50 fF) and frequent layer changes keep metal/gate area ratios below limit.
## Pass gate
Route complete, 0 remaining route DRCs, antenna status documented (0). No manual geometry edits; only flow knob changed was PL_TARGET_DENSITY_PCT (Lab 8).
Evidence: p9_lab11_drc_antenna.png, drt_viol_types.txt, antenna_reports.txt, antenna_metrics.txt.
