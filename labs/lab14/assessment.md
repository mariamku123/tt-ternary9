# Lab 14 - Harness Integration and Interface Validation (Project 9, GF180)
## Core vs harness
Core ternary_conv: clk, rst_n, load_w, strobe, clear, din[7:0] -> y[11:0], out_valid, all_skip, w_ready.
Harness tt_um_ccen621: ui_in=din; uio_in[0..3]=load_w/strobe/clear/hi_sel; uo_out = hi_sel ? y>>>8 : sat8(y);
uio_out[7:4]=w_ready/all_skip/sat/out_valid, [3:0]=0; uio_oe=F0; ena unused. Adapter (saturator, hi_sel mux, sat flag) lives in harness.
## Pin map / docs
info.yaml: 2 source files, top tt_um_ccen621, 1x1, 25 MHz, all 24 pins labelled.
docs/info.md written (how it works, pin table, 7-step bring-up procedure). spec.md latency corrected 1 -> 2 cycles.
## Host-driven tests (test/test_bringup.py, TT pins only)
RTL: bringup_procedure + illegal_transactions 2/2 PASS. Y = 10, 20, 20; out_valid 2 edges after strobe; all_skip, sat, hi_sel=1 (381>>>8=1), clear keeps weights.
Negative: DATA without strobe, load_w without strobe, host driving uio[7:4] -> all ignored; uio_oe stays F0.
Gate level (final ECO .pnl.v, GF180 cells): bring-up 2/2 PASS, Lab 3 suite 10/10 PASS.
## Top-level netlist / physical
Ports exactly TT interface + VPWR/VGND; 12 tie cells drive the 12 constant outputs; ena only in port list; DEF 45 pins (43 IO + 2 power).
