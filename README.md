# Ternary CNN 1-D Convolution Processor (Tiny Tapeout GF180)

A multiplier-free ternary CNN convolution processor, designed, verified and hardened for the
GF180MCU (gf180mcuD) Tiny Tapeout tile as Project 9 of CCEN 621/785 Open-Source ASIC Design
(Khalifa University, Fall 2026).

- **Datasheet / pinout:** [docs/info.md](docs/info.md)
- **3D chip viewer:** https://mariamku123.github.io/tt-ternary9/
- **Signed-off release:** tag `p9-rc1` (commit `bfe5740`)

## Results (final sign-off)

| Check | Result |
|---|---|
| RTL simulation | 10/10 pass (+ bring-up 2/2, sweep 9/9) |
| Gate-level simulation | 10/10 pass (+ bring-up 2/2) |
| Clock | 40 ns (25 MHz) |
| Setup / hold slack (all 9 corners) | +15.23 ns / +0.42 ns |
| DRC (route + Magic) / antenna | 0 / 0 |
| LVS | Match |
| Utilization / power | 29.1 % / 1.32 mW |
| Tiny Tapeout precheck (GitHub Actions) | 13/13 pass |

## Repository layout

| Path | Contents |
|---|---|
| `src/` | Verilog RTL and `config.json` (LibreLane settings) |
| `test/` | cocotb testbench (RTL and gate-level) |
| `docs/info.md` | Tiny Tapeout datasheet |
| `info.yaml` | Tiny Tapeout project metadata and pin map |
| `labs/lab01` … `labs/lab15` | Per-lab evidence: `assessment.md`, logs, reports, screenshots |
| `.github/workflows/` | Tiny Tapeout GDS, test and docs builds |

## Reproduce

```bash
# RTL simulation
cd test && make -B

# Harden locally (GF180)
./tt/tt_tool.py --create-user-config --pdk gf180mcuD
./tt/tt_tool.py --harden --pdk gf180mcuD
```

The GitHub Actions `gds` workflow rebuilds the GDS, runs the precheck and gate-level tests on every push.

## AI use

Claude (Anthropic) was used as a learning aid to explain each step of the flow, answer questions,
and help structure the documentation. All tool runs were done by the author.

## License

Apache 2.0 (see [LICENSE](LICENSE)).
