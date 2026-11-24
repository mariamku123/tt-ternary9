# Lab 1 Assessment (Project 9: ternary convolution) - Environment setup and GF180 tool check

## Setup (evidence/versions.txt)
Repo ~/ccen621/ternary9 (local git) from ttgf-verilog-template e0d770f; tt-support-tools pinned to 8f7b506 (same as FIFO sign-off);
PDK gf180mcuD 54435919; LibreLane 3.0.14 image; Docker 29.9.3; Icarus 12.0; Yosys 0.33 (host) / LibreLane yosys (mapping).

## Warm-up cell: one ternary tap (ternary_tap.v, tb_ternary_tap.v)
Self-checking test, 4 weight codes x 5 activations (incl. 0, +127, -128 -> +128 edge case): PASS 20/20 (evidence/tap_sim.txt).

## Generic vs GF180-mapped synthesis (evidence/*_generic.txt, *_gf180.txt)
| One tap | Generic Yosys gates (no area) | GF180 cells | GF180 area |
|---|---|---|---|
| Ternary (add/sub/skip) | 49 ($_MUX_ 8, $_XOR_ 8, ...) | 30 | 586 um2 |
| INT4 x 8-bit multiplier | 203 ($_XOR_ 52, $_ANDNOT_ 54, ...) | 164 | 3,128 um2 |
Ternary tap is 5.3x smaller than a multiplier tap. Generic counts are logic complexity only, not GF180 area;
abc maps several generic gates into complex GF180 cells (oai21, aoi211, xor3), so mapped counts are lower.

## GF180 library (evidence/liberty_info.txt)
gf180mcu_fd_sc_mcu7t5v0 (7-track, 229 cells), selected corner tt_025C_3v30 (typical, 25 C, 3.3 V, 1 ns unit);
15 corners available (ff/tt/ss x -40/25/125 C x 1.8/3.3/5.0 V); 3.3 V sign-off uses ss_125C_3v00 / tt_025C_3v30 / ff_n40C_3v60.
LEF: gf180mcu_fd_sc_mcu7t5v0.lef. Only gf180mcuD used.

## Flow smoke test on the real design (evidence/smoke_harden.txt)
info.yaml filled (top tt_um_ccen621, project.v + ternary_conv.v, 24/24 pin labels, 25 MHz, 1x1).
First harden failed: Yosys CHECK "drivers conflicting with constant driver" - loop variable `integer i` shared by the
always @* datapath and the clocked block (multiple drivers). Simulation tolerated it; synthesis did not.
Fix: separate comb loop variable j. RTL tests still 5/5 PASS.
Second harden completed: Magic DRC 0, LVS 0 errors, hold WS +0.46 ns, 2,298 instances.
KNOWN ISSUE: setup WS -6.77 ns (20 ns clock, ss corner) - single-cycle path ui_in -> 3 serial 12-bit add/sub -> y.
Planned fix in Lab 5: pipeline (compute from registered window, fixed 2-cycle latency).

## Pass gate
Inverter-equivalent warm-up correct (20/20), zero HDL parse errors, version manifest, mapped-cell report: PASS.
