# Lab 9 - Clock Tree Synthesis (Project 9, GF180, 40 ns, density 45%)
## Tree
66 sinks (all flip-flops), 1 root, 3 levels: 1 buffer -> 8 leaf buffers (max 10 sinks/leaf), 9 CTS buffers.
15 clock buffers total after repair (1,093 um^2).
Clock Tree Viewer (p9_lab09_clock_tree.png): tt arrival 1.07-1.10 ns at all flops.
## Sign-off skew (post-route)
| corner | latency | raw skew | reported setup / hold skew (incl. 0.25 ns uncertainty, CRPR) |
| ss 125C | 1.87-2.08 ns | 0.21 ns | 0.34 / -0.65 ns |
| tt 25C | 0.97-1.08 ns | 0.11 ns | 0.30 / -0.46 ns |
CRPR credit: 0.06 (tt) to 0.12 ns (ss).
## Ideal vs propagated clock (tt)
setup 20.54 -> 19.49 ns (-1.05 ns after CTS) -> 17.87 ns final; hold 0.89 -> 0.91 -> 0.93 ns.
Mid-flow STA reports tt only; ss frozen until post-route.
Final ss: setup +4.03 ns, hold +2.14 ns. No setup/hold violations, no hold buffers needed.
