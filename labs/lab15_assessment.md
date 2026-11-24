# Lab 15 - GDSII Stream-Out, Preflight and Showcase (Project 9, GF180 1x1, 40 ns)
## Frozen release candidate
Commit 06cb29d (clean tree). tt-support-tools 8f7b506. LibreLane 3.0.14 image (digest in provenance.txt).
Yosys 0.62 (7326bb7), OpenROAD dcf3613, Magic 8.3.623, Netgen 1.5.316, Icarus, cocotb 2.1.0, Python 3.12.3.
PDK gf180mcuD (ciel version hash in provenance.txt). Config: CLOCK_PERIOD 40, PL_TARGET_DENSITY_PCT 45,
EXTRA_EXCLUDED_CELLS [dly*, buf_1], TT hold margins 0.1/0.05, KLayout DRC/XOR disabled by TT.
## Regression from scratch (regress.log, 03:03-03:05)
RTL 10/10, bring-up 2/2, sweep 9/9; fresh harden; GL 10/10 + 2/2. Flow warnings: 4 (Yosys memory->registers, intended).
## Manifest
MANIFEST.sha256: GDS (1.1 MB), LEF, pnl/nl netlists, DEF, SPEF min/nom/max, SDC, metrics, sources, docs.
## Dashboard (p9_lab15_dashboard.png)
11/11 hard gates PASS: tests, setup +15.23 ns, hold +0.42 ns, route/Magic DRC 0, LVS 0, antenna 0.
INFO: slew 4 / cap 1 at max_ss (+2.4% / +1.6%, Lab 12); utilization 29.1% (< 60% proposal target, area-limited by 1x1 tile); power 1.32 mW.
## Readiness checklist
[x] RTL + GL regression pass   [x] timing clean all 9 corners   [x] DRC 0 (Magic)   [x] LVS match
[x] antenna 0   [x] TT ports/pins/tie-offs checked   [x] info.yaml + docs/info.md complete   [x] reproducible archive
[ ] KLayout DRC/XOR (disabled by TT flow)   [ ] TT GitHub Actions GDS build + precheck (not run: no GitHub use)
[ ] shuttle slot (needs TT/foundry approval)
Status: coursework-complete, locally ready-to-submit candidate; NOT a confirmed tapeout submission.
## Demo (3 min)
Run test_bringup on GL netlist: load weights 0x31, stream 10/20/30 -> Y 10/20/20 after 2 clocks; show sat/hi_sel; show illegal inputs ignored; show GDS render.
