# P9 Lab 5: SDC Constraints and Initial STA

## TT flow constraints (validated, not overwritten; lab05_tt_sdc.txt)
No custom SDC (PNR/SIGNOFF_SDC_FILE null) -> LibreLane base.sdc: clk 40 ns propagated, uncertainty 0.25 ns,
IO delay 20% of period = 8 ns on all inputs/outputs, driving cell, output load, max fanout/slew/cap, timing derate.
Finding: base.sdc's "all_inputs_wo_clk_rst" removes only clk, so rst_n is timed as data with 8 ns input delay.

## Educational core SDC (lab05/core.sdc, core-only netlist from Lab 4, NOT used by the flow)
40 ns clock, 0.5 ns uncertainty, 2 ns input/output delay on all core ports; rst_n: 0 ns reference delay + false path
(asynchronous reset excluded from data budgeting). check_setup: clean (no unconstrained endpoints, no unclocked
registers, no missing delays). Ideal clock, no wire parasitics.

## Path groups, 40 ns (setup / hold slack, ns)
| Group | tt setup | ss setup | tt hold | ss hold |
|---|---|---|---|---|
| in2reg | 30.84 | 24.08 | 1.71 | 1.95 |
| reg2reg | 31.04 | 22.25 | 0.63 | 1.81 |
| reg2out | 36.26 | 34.95 | 2.40 | 3.32 |

## Sensitivity (lab05/sensitivity.txt)
| Period | tt setup | ss setup | hold tt/ss |
|---|---|---|---|
| 40 ns | 30.84 | 22.25 | 0.63 / 1.81 |
| 20 ns | 10.84 | 2.25 | 0.63 / 1.81 |
Setup slack falls by exactly the period change; hold is period-independent.

## Assumptions and limitations
Source clock ideal (phase 0, zero latency) pre-layout; uncertainty 0.5 ns covers jitter/skew; 2 ns interface budget is
a teaching value (TT uses 8 ns). Pre-layout ss reg2reg arrival is ~16 ns vs ~39 ns post-route (Lab 2): wires, clock
tree, IO budget, derating and buffering are missing. No sign-off is claimed at 20 ns; the design is signed off at
25 MHz from post-route STA (setup +0.65 ns, hold +0.45 ns).
