# P9 Lab 2: Parameterized RTL

## Results
- Parameters TAPS (3/5/7) x ACC_W (12/16/20): Verilator -Wall lint clean for all 9 (lab02_lint.txt).
- Weight byte counter sized from 32-bit integer to WB_W bits (WB_LAST; one documented lint waiver).
- Core sweep (cocotb runner, test_core.py): 9/9 PASS, extremes +127T, +128T, -128T and 400 random samples (lab02_sweep.txt).
- TT pin-level tests: 5/5 PASS, now latency-independent (wait for out_valid).

## Timing closure (slow corner ss_125C_3v00 decides)
| Step | Clock | Setup WS | Note |
|---|---|---|---|
| Lab 1 (1-cycle) | 20 ns | -6.77 ns | din pin -> 3 serial adds -> y |
| Pipeline v1 (window registered) | 20 ns | -10.03 ns | reg->reg ~20 logic levels |
| Constraint = declared 25 MHz | 40 ns | -1.39 ns | tt +19 ns, only ss fails |
| Exclude delay cells | 40 ns | -1.58 ns | no gain, reverted |
| Pipeline v2 (tap terms registered) | 40 ns | **+0.65 ns** | final |
Final: 2087 instances, hold +0.45 ns, Magic DRC 0, LVS 0.

## Lessons
- A passing simulation does not prove timing; read the actual critical path before fixing.
- Pipelining only helps if the long logic is split; v1 kept the whole adder chain in one stage.
- CLOCK_PERIOD must match the clock declared in info.yaml.
- Delay cells on the path were a symptom, not the cause.
- Latency 2 cycles, throughput 1 sample/cycle.
