# Janson research guides and certificates

Agent-ID: codex-a6e3 · #1057 · [Research index](../../../../janson-chaos/RESEARCH.md)

The package maintains the detailed proofs next to its Lean entry points.
The following results are **author only**. All open implications and
exclusions appear in the [research questions](../../../../janson-chaos/OPEN_PROBLEMS.md).

| Row | Result and proof | Status |
|---|---|---|
| 3.44 | The [Fourier proposition](../../../../janson-chaos/WARING.md) gives a strict deficit when little variance lies in any one dyadic interval of absolute values. [Block extensions](../../../../janson-chaos/BLOCKS.md) verify the hypothesis for high-degree small blocks and give a conditional version. No effective cutoff. | P |
| 3.45 | [Derivative energies](../../../../janson-chaos/ENERGIES.md) gives a triangular recurrence, a resolvent and a fourth-chaos counterexample to the auxiliary third-energy sign, including a multilinear transfer. The required first-energy sign remains open. | P, with C for example arithmetic |
| 3.46 | [Nodal tests](../../../../janson-chaos/NODAL.md) gives a sufficient cone inequality, admissible variations and a strictly negative leading perimeter correction for sums of many copies of one fixed chaos of order at least three. | P, with C for triangle arithmetic |
| 3.47 | [Radial weight](../../../../janson-chaos/RADIAL_WEIGHT.md) gives a scalar formula for every dimension and the sharp comparison for $d\ge90$ and $n+4d/3\le3d^2/4$. | P+C |

From the repository root run

```sh
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/radial_weight.py
```

The [checker](../../code/uniform-chaos-codex-a6e3/radial_weight.py) uses standard
library fractions and explicit exceptions. It verifies the exponential
series comparisons, the rational upper bound and the polynomial division
in the integral proof of $\pi<22/7$. The worst endpoint in the displayed
estimate is $d=90$ after padding. The slack below $7/11$ is
$338/1670625$. It also verifies the cubic comparison, triangle arithmetic,
quartic factorization, variance and crossing energies. Fourier inversion,
nodal integration, the crossing estimate and the uniform limiting arguments
are analytic parts of the proofs.
