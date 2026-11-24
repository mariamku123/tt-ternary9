# Core-level sweep test: any TAPS / ACC_W (from env), random + extreme cases vs reference model
import os, random, cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, ClockCycles
T = int(os.environ.get("TAPS", 3)); A = int(os.environ.get("ACC_W", 12))
VAL = {0: 0, 1: 1, 3: -1, 2: 0}
def sgn(v, n): v = int(v); return v - (1 << n) if v >> (n - 1) else v

async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())
    dut.load_w.value = 0; dut.strobe.value = 0; dut.clear.value = 0; dut.din.value = 0
    dut.rst_n.value = 0; await ClockCycles(dut.clk, 3); dut.rst_n.value = 1
    await FallingEdge(dut.clk)

async def cyc(dut, d, load=0):
    dut.din.value = d & 0xFF; dut.load_w.value = load; dut.strobe.value = 1
    await RisingEdge(dut.clk); dut.strobe.value = 0; dut.load_w.value = 0
    await FallingEdge(dut.clk)

async def load(dut, codes):
    for b in range((T + 3) // 4):
        await cyc(dut, sum(codes[4*b + k] << (2*k) for k in range(4) if 4*b + k < T), load=1)
    assert int(dut.w_ready.value) == 1

async def send(dut, codes, hist, x):
    await cyc(dut, x)
    for _ in range(4):
        if int(dut.out_valid.value) == 1: break
        await RisingEdge(dut.clk); await FallingEdge(dut.clk)
    assert int(dut.out_valid.value) == 1, "no out_valid"
    win = [x] + hist; hist[:] = win[:-1]
    y = sum(VAL[c] * v for c, v in zip(codes, win))
    skip = all(VAL[c] == 0 or v == 0 for c, v in zip(codes, win))
    assert sgn(dut.y.value, A) == y, f"T={T} A={A} x={x}: y={sgn(dut.y.value, A)} exp {y}"
    assert int(dut.all_skip.value) == int(skip), "all_skip wrong"

@cocotb.test()
async def test_sweep(dut):
    await start(dut); rng = random.Random(T * 100 + A); hist = [0] * (T - 1)
    for codes, xs in (([1]*T, [127]*T), ([3]*T, [-128]*T), ([1]*T, [-128]*T)):   # extremes: +127T, +128T, -128T
        await load(dut, codes)
        for x in xs: await send(dut, codes, hist, x)
    for n in range(400):
        if n % 50 == 0:
            codes = [rng.choice([0, 1, 2, 3]) for _ in range(T)]; await load(dut, codes)
        await send(dut, codes, hist, rng.randint(-128, 127))
