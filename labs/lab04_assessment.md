# P9 Lab 4: Yosys Synthesis and GF180 Technology Mapping
Library/corner: gf180mcu_fd_sc_mcu7t5v0, tt_025C_3v30 (Yosys 0.62, LibreLane 3.0.14). TAPS=3, ACC_W=12.

## Checks (lab04/check.log)
hierarchy -check: top tt_um_ccen621 -> ternary_conv, no unresolved references.
check -assert: 0 problems (no multiple drivers, undriven nets, loops). No latches, no tri-states, no memories:
arrays w, x, t (and comb tn) become flip-flops/wires; no SRAM macro (far too small; an SRAM macro would add
fixed area, its own timing model and placement constraints, worthwhile only for KB-scale storage).

## Generic vs GF180 (lab04/generic_vs_gf180.txt, mapped netlists lab04/*_gf180.v)
| Design | Generic gates | GF180 cells | Area um2 |
|---|---|---|---|
| ternary_conv | 378 | 368 | 9,786 |
| conv_int4_base (INT4 multiplier) | 761 | 731 | 16,387 |
| tt_um_ccen621 (top) | 449 | 390 | 10,469 |
| top, official LibreLane synthesis | - | 428 | 10,928 |

## Sequential vs combinational (lab04/seq_comb_fanout.txt)
| Design | Seq cells / um2 | Comb cells / um2 |
|---|---|---|
| ternary_conv | 65 / 4,850 (49.6%) | 303 / 4,935 |
| conv_int4_base | 43 / 3,210 (19.6%) | 688 / 13,177 |
Ternary core 1.67x smaller overall, combinational logic 2.7x smaller. Caveat: ternary has 22 extra pipeline
flip-flops (Lab 2 timing fix); the single-cycle baseline would need similar registers at 25 MHz.

## Fanout
clk and rst_n: 66 loads each (all flip-flops) -> clock tree and reset buffering in the flow;
next: internal enables (43 and 23 loads, strobe/load enables of window, t and weight registers).

## Flow warnings (lab04/flow_warnings.txt)
4 synthesis warnings, all memory-to-register conversions (expected).

## Assessment
The ternary datapath removes the multiplier's partial-product and adder-tree logic, so area becomes dominated by
storage. Hand mapping is pedagogical; the official LibreLane timing-driven mapping is 4% larger.
