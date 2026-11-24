#!/bin/bash
# Lab 15 full regression: RTL -> harden -> GL. Run from repo root.
set -o pipefail; L=labs/lab15/regress.log; : > $L
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a $L; }
G="GATES=yes PDK_ROOT=$HOME/ccen621/pdk/ciel/gf180mcu/versions/54435919abffb937387ec956209f9cf5fd2dfbee"
log "commit $(git rev-parse --short HEAD)"
(cd test && make -B 2>&1 | grep "TESTS=" ) | sed 's/^/RTL main: /' | tee -a $L
(cd test && make -B MODULE=test_bringup COCOTB_TEST_MODULES=test_bringup 2>&1 | grep "TESTS=") | sed 's/^/RTL bringup: /' | tee -a $L
(cd test && python3 sweep.py 2>&1 | tail -2) | sed 's/^/RTL sweep: /' | tee -a $L
log "harden start"; ./tt/tt_tool.py --create-user-config --pdk gf180mcuD && ./tt/tt_tool.py --harden --pdk gf180mcuD 2>&1 | tail -1 | tee -a $L
./tt/tt_tool.py --print-warnings --pdk gf180mcuD > labs/lab15/flow_warnings.txt 2>&1; log "warnings: $(grep -c WARNING labs/lab15/flow_warnings.txt)"
cp runs/wokwi/final/pnl/tt_um_ccen621.pnl.v test/gate_level_netlist.v
(cd test && make -B $G 2>&1 | grep "TESTS=") | sed 's/^/GL main: /' | tee -a $L
(cd test && make -B $G MODULE=test_bringup COCOTB_TEST_MODULES=test_bringup 2>&1 | grep "TESTS=") | sed 's/^/GL bringup: /' | tee -a $L
log "done"
