# Project 9: Ternary CNN 1-D convolution processor (tt_um_ccen621, GF180 1x1 tile)

## Function
Streaming 1-D convolution: y[n] = sum_{i=0..TAPS-1} w_i * x[n-i]
Weights are ternary w_i in {-1, 0, +1}, so each tap is ADD x, SUBTRACT x or SKIP (no multiplier).
Zero-skipping: a tap is skipped when w_i = 0 OR x[n-i] = 0 (no add/sub, no switching); latency stays fixed.

## Parameters
| Name | Default | Sweep |
|---|---|---|
| TAPS | 3 | 3 / 5 / 7 |
| ACC_W (accumulator width) | 12 | 12 / 16 / 20 |
| Activation x | 8-bit signed (two's complement) | - |
| Output channels | 1 | 1 / 2 (optional) |

## Weight code (2 bits per tap, 4 taps per byte, tap 0 in bits [1:0])
00 = 0, 01 = +1, 11 = -1, 10 = 0 (reserved, treated as 0)
Load: hold load_w=1 and send ceil(TAPS/4) bytes with strobe pulses (tap 0 first byte).

## Pins (uio_oe = 8'hF0)
| Pin | Dir | Name | Meaning |
|---|---|---|---|
| ui[7:0] | in | DATA | weight byte (load_w=1) or activation x (load_w=0) |
| uo[7:0] | out | Y | result: y saturated to 8-bit signed (hi_sel=0) or y[ACC_W-1:8] (hi_sel=1) |
| uio[0] | in | load_w | 1 = bytes on ui_in are weights |
| uio[1] | in | strobe | 1-cycle pulse: accept the byte on ui_in |
| uio[2] | in | clear | clear activation window, result and status (weights kept) |
| uio[3] | in | hi_sel | select which part of y appears on uo |
| uio[4] | out | out_valid | 1-cycle pulse: new y on uo |
| uio[5] | out | sat | the 8-bit output was saturated |
| uio[6] | out | all_skip | every tap was skipped for this sample (zero window or zero weights) |
| uio[7] | out | w_ready | all TAPS weights loaded |
clk 25 MHz; rst_n active low (clears weights too); ena unused.

## Timing
One activation strobe -> shift x into window -> 2-stage pipeline: tap terms registered, then summed; out_valid=1 with y 2 clocks after the strobe (fixed 2-cycle latency).
Window starts as zeros (zero padding at the boundary). Throughput: 1 sample per strobe (up to 1/cycle).

## Baseline for comparison
Same convolution with signed INT4 weights (-8..+7) and real multipliers, same TAPS/ACC_W, to compare area/power.

## Required tests (from proposal)
All ternary codes; negative results; zero activation windows; filter reload; boundary (first TAPS samples); saturation;
plus random vectors vs a Python reference model.

## Evaluation
Samples/cycle, approximation error vs full-precision weights, area vs INT4 multiplier baseline, transition count (VCD).
