# Lab 12 - Extracted STA and Hold-Time ECO (Project 9, GF180, 40 ns, density 45%)
## SPEF
OpenRCX (step 54), same run as STA (step 55): 516 nets in min/nom/max. Total C 2.36 / 2.62 / 2.95 pF (-10% / +13%).
## Sign-off before ECO (9 corners)
All pass: setup WS +3.34 ns (max_ss), hold WS +0.42 ns (ff), TNS 0. But 68 max-slew violations at ss.
## Slew ECO (flow knob, full re-harden + extracted STA)
Cause: resizer used dlyb_1 (delay cell) as fanout35/fanout37 buffers (slew 4.77 ns vs 3.0 ns limit); sized at tt so ss not seen.
ECO1 EXTRA_EXCLUDED_CELLS dly* -> slew 55, setup +14.06 ns (delay cells removed from critical path).
ECO2 + buf_1 -> slew 4, setup +15.23 ns, hold +0.42 ns, DRC/LVS 0.
Remaining (max_ss only, explained): _419_ xor2_1 slew 3.07 ns (+2.4%); clkbuf_0_clk cap 0.203 pF vs 0.200 (+1.6%).
## Worst paths (after ECO)
Setup max_ss: ui_in[0] (8 ns IO delay) -> buf_2 -> 5-gate OR chain (any/zero-skip) -> ... -> _717_; data 17.8 ns, almost all cell delay; slack +15.2 ns.
Hold max_ff: _691_ (w_ready) -> inv -> nand2 -> _691_; data 0.77 ns; slack +0.43 ns.
## Hold what-if (copy, no real hold violation)
HOLD_SLACK_MARGIN 1.0 ns: hold ff +0.43 -> +1.05 ns; setup -1.22 ns; +223 buffers (46 -> 269); area +19%; WL +12%; power +4%.
Decision: not adopted. Final design = ECO2 config.
