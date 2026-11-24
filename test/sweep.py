# Build + test ternary_conv for TAPS 3/5/7 x ACC_W 12/16/20
from cocotb_tools.runner import get_runner
r = get_runner("icarus")
for T in (3, 5, 7):
    for A in (12, 16, 20):
        bd = f"sim_sweep/T{T}_A{A}"
        print(f"######## TAPS={T} ACC_W={A}", flush=True)
        r.build(sources=["../src/ternary_conv.v"], hdl_toplevel="ternary_conv", parameters={"TAPS": T, "ACC_W": A},
                build_dir=bd, timescale=("1ns", "1ps"), always=True)
        r.test(hdl_toplevel="ternary_conv", test_module="test_core", build_dir=bd, test_dir=".",
               extra_env={"TAPS": str(T), "ACC_W": str(A)})
