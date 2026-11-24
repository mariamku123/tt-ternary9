# cocotb tests for the ternary 1-D convolution (pins only -> works for RTL and gate level)
import random
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, ClockCycles, Timer

TAPS = 3
LOAD, STB, CLR, HI = 1, 2, 4, 8               # uio_in bits
VALID, SAT, SKIP, WRDY = 4, 5, 6, 7           # uio_out bits
CODE = {0: 0, 1: 1, -1: 3}                    # weight -> 2-bit code
VAL = {0: 0, 1: 1, 3: -1, 2: 0}               # 2-bit code -> weight (10 = reserved = 0)
bit = lambda v, n: (int(v) >> n) & 1
s8 = lambda v: v - 256 if v & 0x80 else v

class Model:
    def __init__(s): s.codes = [0] * TAPS; s.hist = [0] * (TAPS - 1); s.y = 0
    def load(s, codes): s.codes = list(codes)
    def clear(s): s.hist = [0] * (TAPS - 1); s.y = 0
    def push(s, x):
        win = [x] + s.hist
        s.y = sum(VAL[c] * v for c, v in zip(s.codes, win))
        s.skip = all(VAL[c] == 0 or v == 0 for c, v in zip(s.codes, win))
        s.hist = win[:-1]
        return s.y

async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())
    dut.ena.value = 1; dut.ui_in.value = 0; dut.uio_in.value = 0
    dut.rst_n.value = 0; await ClockCycles(dut.clk, 5); dut.rst_n.value = 1
    await FallingEdge(dut.clk)
    return Model()

async def cyc(dut, data, ctrl):
    dut.ui_in.value = data & 0xFF; dut.uio_in.value = ctrl
    await RisingEdge(dut.clk); dut.uio_in.value = 0
    await FallingEdge(dut.clk)

async def load(dut, m, codes):
    for b in range((TAPS + 3) // 4):
        byte = sum(codes[4*b + k] << (2*k) for k in range(4) if 4*b + k < TAPS)
        await cyc(dut, byte, LOAD | STB)
    m.load(codes)
    assert bit(dut.uio_out.value, WRDY) == 1, "w_ready must be 1 after loading"

async def send(dut, m, x):
    await cyc(dut, x, STB)
    for _ in range(4):                                  # wait for the result (pipeline latency)
        if bit(dut.uio_out.value, VALID): break
        await RisingEdge(dut.clk); await FallingEdge(dut.clk)
    y = m.push(x)
    out = dut.uio_out.value
    exp8 = max(-128, min(127, y))
    assert bit(out, VALID) == 1, "out_valid must pulse"
    assert s8(int(dut.uo_out.value)) == exp8, f"x={x} y={y}: uo={s8(int(dut.uo_out.value))} exp {exp8}"
    assert bit(out, SAT) == int(y != exp8), f"sat flag wrong for y={y}"
    assert bit(out, SKIP) == int(m.skip), f"all_skip wrong for y={y}"
    dut.uio_in.value = HI; await Timer(1, unit="ns")          # read high part
    assert int(dut.uo_out.value) == (y >> 8) & 0xFF, f"hi part wrong for y={y}"
    dut.uio_in.value = 0; await Timer(1, unit="ns")
    return y

@cocotb.test()
async def test_reset(dut):
    m = await start(dut)
    assert int(dut.uio_oe.value) == 0xF0, "uio_oe must be 0xF0"
    assert bit(dut.uio_out.value, WRDY) == 0 and int(dut.uo_out.value) == 0

@cocotb.test()
async def test_all_codes(dut):
    """Every 2-bit code (incl. reserved 10) on every tap, with +/- and zero activations."""
    m = await start(dut)
    for c0 in range(4):
        for c1 in range(4):
            for c2 in range(4):
                await load(dut, m, [c0, c1, c2])
                for x in (5, -7, 0, 100):
                    await send(dut, m, x)

@cocotb.test()
async def test_directed(dut):
    """Boundary (zero-padded start), negative result, zero window, saturation +/-."""
    m = await start(dut)
    await load(dut, m, [CODE[1], CODE[-1], CODE[1]])
    assert await send(dut, m, 10) == 10                 # boundary: older taps are 0
    assert await send(dut, m, 20) == 10                 # 20 - 10
    assert await send(dut, m, 0) == -10                 # negative: 0 - 20 + 10
    await cyc(dut, 0, CLR); m.clear()
    for _ in range(TAPS): await send(dut, m, 0)
    assert m.skip, "zero window must report all_skip"
    await load(dut, m, [CODE[1]] * TAPS)
    for _ in range(TAPS): y = await send(dut, m, 127)
    assert y == 381 and bit(dut.uio_out.value, SAT)     # + saturation -> 0x7F
    await load(dut, m, [CODE[-1]] * TAPS)
    for _ in range(TAPS): y = await send(dut, m, 127)
    assert y == -381                                    # - saturation -> 0x80

@cocotb.test()
async def test_reload(dut):
    """Filter reload mid-stream: new weights apply to the existing window."""
    m = await start(dut)
    await load(dut, m, [CODE[1], 0, 0])
    for x in (1, 2, 3): await send(dut, m, x)
    await load(dut, m, [0, 0, CODE[-1]])
    assert await send(dut, m, 4) == -2

@cocotb.test()
async def test_random(dut):
    """500 random activations, weights reloaded every 50 samples."""
    m = await start(dut)
    rng = random.Random(9)
    for n in range(500):
        if n % 50 == 0:
            await load(dut, m, [rng.choice([0, 1, 3, 2]) for _ in range(TAPS)])
        await send(dut, m, rng.randint(-128, 127))
