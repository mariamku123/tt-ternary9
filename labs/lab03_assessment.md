# P9 Lab 3: Functional Verification and Waveform Coverage

## Environment
cocotb + Icarus, top `tb` -> `tt_um_ccen621`, pins only (same tests run at gate level later).
Reference model `Model` (Python) = scoreboard; deterministic seeds (9, 21).

## Tests (10/10 PASS, lab03_tests.txt)
reset, all_codes (64 weight sets x 4 activations), directed (boundary, negative, zero window, saturation +/-),
reload, random (500 samples), back_to_back (300 samples at 1 sample/cycle), walking-1/0 on all 8 ui_in bits,
clear while pending, reset under load, coverage gate.

## Assertions (monitor, every cycle, every test)
- uio_oe == 0xF0 (host never drives outputs)
- out_valid == (sample strobed 2 cycles earlier AND no clear): exact 2-cycle latency, 1-cycle pulse

## Functional coverage (lab03_coverage.txt): all bins hit
4 codes x 3 taps (incl. reserved 10), zero window, y neg/pos/zero, sat+ 73, sat- 80,
1095 out_valid pulses, 298 back-to-back, clear cancels pending.

## Waveform (p9_lab03_waveform.png)
Weight byte 1D (+1,-1,+1), samples 10,75,EE,73 one per cycle; uo_out 10, 65, 89, 7F two cycles later;
7F with sat flag (uio_out B0) = 250 clipped to 127.

## Assessment
The design is verified self-checking at the pins against an independent model, with protocol assertions
and a coverage gate, so a missed bin or a latency error fails the regression. The waveform is
supporting evidence only.
