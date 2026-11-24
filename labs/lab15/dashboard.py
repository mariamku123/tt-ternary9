import json, re
m = json.load(open('runs/wokwi/final/metrics.json')); log = open('labs/lab15/regress.log').read()
def t(k): return re.search(k + r'.*?TESTS=(\d+) PASS=(\d+) FAIL=(\d+)', log)
rows = []
for name, k in [('RTL main (10 tests)','RTL main'),('RTL bring-up + illegal','RTL bringup'),('GL main (final netlist)','GL main'),('GL bring-up','GL bringup')]:
    r = t(k); rows.append((name, f"{r[2]}/{r[1]}", r and r[3] == '0'))
sw = re.search(r'sweep configs passed: (\d+)', log); rows.append(('RTL parameter sweep', f"{sw[1]}/9", sw[1] == '9'))
g = lambda k: m.get(k)
rows += [('Setup WS (all corners)', f"{g('timing__setup__ws'):+.2f} ns", g('timing__setup__ws') > 0),
         ('Hold WS (all corners)',  f"{g('timing__hold__ws'):+.2f} ns",  g('timing__hold__ws') > 0),
         ('Route DRC', g('route__drc_errors'), g('route__drc_errors') == 0),
         ('Magic DRC', g('magic__drc_error__count'), g('magic__drc_error__count') == 0),
         ('LVS errors', g('design__lvs_error__count'), g('design__lvs_error__count') == 0),
         ('Antenna nets', g('antenna__violating__nets'), g('antenna__violating__nets') == 0),
         ('Max slew / cap (max_ss)', f"{g('design__max_slew_violation__count')} / {g('design__max_cap_violation__count')}", None),
         ('Utilization (core)', f"{100*g('design__instance__utilization'):.1f} %", None),
         ('Power (nom tt)', f"{1000*g('power__total'):.2f} mW", None)]
print(f"P9 Ternary CNN conv  |  GF180 1x1  |  40 ns  |  commit 06cb29d\n" + "-"*58)
for n, v, ok in rows: print(f"{n:28s} {str(v):>14s}   {'PASS' if ok else ('FAIL' if ok is False else 'INFO')}")
print("-"*58 + "\nINFO = explained in assessment (Lab 12 slew/cap, Lab 6 utilization)")
