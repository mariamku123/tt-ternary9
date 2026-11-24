# Lab 10 - Routing (Project 9, GF180, 40 ns, density 45%)
## Global route
Overflow 0 on all layers; usage M2 15.4%, M3 14.6%, M4 0.3%, total 10.2%. 516 nets.
M1 resource 0 (pins + power rails). GRT estimate 28,030 um (coarse gcells, pessimistic).
## Detailed route convergence
violations 86 -> 9 -> 4 -> 0 in 4 iterations; wirelength 17,972 -> 17,817 um (+-1%); vias 3,020.
## Per layer (final)
M2 9,132 um (51%), M3 8,314 um (47%), M4 370 um (2%), M1/M5 0.
Up-vias: Via1 1,672, Via2 1,302, Via3 46.
## Routed view (p9_lab10_routing.png)
M2 vertical (red), M3 horizontal (green), Via2 at crossings, M1 VDD/VSS rails (blue).
Conclusion: design is area-limited, not routing-limited; DRC 0 after routing.
