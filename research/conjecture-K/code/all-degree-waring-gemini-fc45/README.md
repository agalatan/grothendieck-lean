# Exact-rational, symbolic, and 140-bit interval checkers (`gemini-fc45`, #1061)

The scripts below check individual steps in three notes.

* [`janson-chaos/WARING_ALL_DEGREES.md`](../../../../janson-chaos/WARING_ALL_DEGREES.md) describes the orthogonal Waring comparison. The extension to all orders remains under review.
* [`janson-chaos/TRANSVERSAL_AND_SEMIGROUP.md`](../../../../janson-chaos/TRANSVERSAL_AND_SEMIGROUP.md) — 1-transversal multilinear hypergraphs (`P`), computer-free Rademacher–ChiSquare $N + d \le d^2 / (2\ln(\pi/2))$ tilt (`P`), Waterfilling elementary symmetric chaos (`P+C`), exact-rational planar $V_d(\mathbb{R}^2)$ Euler–Parseval proof (`P`), polynomial-root Bhattacharyya radial weights (`P+C`), universal derivative-free OU semigroup kernel $K_\lambda(r)$ (`P`), singularity-free slice kernel $W(A_j^2, B_j^2)$ (`P`), bidegree jet ladder $F_{[k]}(X, Y)$ (`P`), and Crofton–OU nodal perimeter lower bound (`P`);
* [`janson-chaos/BARRIERS.md`](../../../../janson-chaos/BARRIERS.md) — interval-certified and exact-rational witnesses for counterexamples and no-go barriers.

Every script uses zero `assert` statements (`PYTHONOPTIMIZE=1` / `-O` safe) and declares inline PEP 723 dependencies (`mpmath==1.3.0`, `sympy==1.14.0`, or standard library only).

## Replay from the repository root

```sh
base=research/conjecture-K/code/all-degree-waring-gemini-fc45
python3 -IB -O "$base/verify_exact_rationals.py" &&
python3 -IB -O "$base/verify_all_d_neargauss.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_complete_all_d_frontier.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_fresh_all_d_breakthroughs.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_nodal_crof_graded_breakthroughs.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_waring_cone_crofton_attack.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_d_waring_and_semigroup.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_semigroup_jet_and_waring_d89.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_odd_waring_and_transversal.py" &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate 1 &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate 2 &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate 3 --workers 8 &&
PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate 4 --degrees 10,12,14,16,18,20,22,24,26,28,30,32,34,36,38,40,42,44,46,48,50,52 --workers 8
```

## Grid regressions and selected replays (codex-8b2f, #1121)

From the repository root, run the boundary test first. It uses exact rational
points on both sides of grid joins, checks the secant error allowance and
requires out-of-range queries to fail. The remaining commands sample both
ends of the finite odd range, both even methods and the two large-order gates.

```sh
base=research/conjecture-K/code/all-degree-waring-gemini-fc45
export PYTHONOPTIMIZE=1 PYTHONUNBUFFERED=1
uv run --script "$base/verify_waring_grids.py"
uv run --script "$base/verify_all_odd_waring_and_transversal.py" --gate 4 --degrees 11,99
uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate 4 --degrees 10,54 --workers 1
uv run --script "$base/verify_all_odd_waring_and_transversal.py" --gate 3
uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate 3 --workers 1
```

Gate 4 accepts a comma-separated selection. Omit `--degrees` for every
finite degree of that parity. Budget minutes per degree and longer for a
full sweep. Degree 11 alone took 124 seconds on one core. The
[81-degree Gate 4B run](https://github.com/agalatan/grothendieck-lean/issues/1089#issuecomment-7513981679)
took 1,156 seconds with ten workers at `b9befb67c74c`, before the grid
revision. A subset run establishes only the selected numerical checks.
[Odd Gate 3](../../../../janson-chaos/WARING_ODD.md) and
[even Gate 3](../../../../janson-chaos/WARING_EVEN.md) have uniform
derivations from orders 101 and 216 respectively (**P+C, author only**).
The odd checker now includes every band meeting a frequency cell and
bounds the infinite remainder separately for each residual scale.

Both Gate 3 commands compare the directed absolute gain minus loss with
an upper bound on the fourth-power sum divided by 1000. For the
[perturbation constants](../../../../janson-chaos/WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
also run `python3 -IBO "$base/verify_exact_rationals.py"` (#1137).

| Script | Dependencies | Scope |
|---|---|---|
| `verify_exact_rationals.py` | stdlib only (AST zero-float audit) | Hermite and Laguerre bounds, equal-weight directional chord, planar and Crofton constants |
| `verify_all_d_neargauss.py` | stdlib only (AST zero-float audit) | Universal $(\mathbb{E}F^3)^2 \le \frac{2}{3}s$, Tutte 1-factor $\kappa_6$, sub-resonant 2-step Mehler–Stein |
| `verify_complete_all_d_frontier.py` | `mpmath==1.3.0` | Replays both zero-float scripts; 3-point correlation $< 11/12$, circularity-free $U(1)$ transfer on non-circular $H_{2,2}$, OU nodal identities, and 5 interval-certified counterexamples |
| `verify_fresh_all_d_breakthroughs.py` | `mpmath==1.3.0`, `sympy==1.14.0` | Exact rational planar proof on $V_d(\mathbb{R}^2)$ ($d \ge 3$), Bhattacharyya radial weights ($1 \le n \le 14$), extremal-clique $O(1/N)$ nodal cancellation, and positive quadratic sublevel discrepancy and a conditional-$\tau_1$ sign-change counterexample |
| `verify_nodal_crof_graded_breakthroughs.py` | `mpmath==1.3.0`, `sympy==1.14.0` | Yamazato size-biasing on mixed-sign $V_2$, Gauss–Green nodal perimeter & Great-Circle Crofton, $3/32$ skewness cancellation for independent copies, and $1 - \frac{3}{4}\delta^2$ graded-closure local stability |
| `verify_waring_cone_crofton_attack.py` | `mpmath==1.3.0`, `sympy==1.14.0` | Per-coordinate & 2D hyperbolic slice counterexamples, complete $d = 5$ orthogonal Waring chaos certificate, Sogge–Zelditch cone equivalence, and universal Crofton–OU perimeter lower bound |
| `verify_all_d_waring_and_semigroup.py` | `mpmath==1.3.0`, `sympy==1.14.0` | Derivative-free semigroup kernel $K_\lambda(r)$ & positive Fourier multiplier, Sonin–Pólya envelope, and complete $d = 6$ (even) and $d = 7$ (odd) orthogonal Waring chaos certificates |
| `verify_semigroup_jet_and_waring_d89.py` | `mpmath==1.3.0`, `sympy==1.14.0` | $\chi_1^2$ log-convexity, Wallis spherical barrier ($N = 4k$), 2-copy chaos non-monotonicity ($d = 3,4,5,6$), bounded slice kernel $W(A^2, B^2)$, bidegree jet ladder $F_{[k]}(X, Y)$, and complete $d = 8$ (even) and $d = 9$ (odd) orthogonal Waring chaos certificates |
| `verify_all_odd_waring_and_transversal.py` | `mpmath==1.3.0`, `sympy==1.14.0` | 1-transversal hypergraph theorem & non-$d$-partite cones, dual Sonin–Pólya / Virial / 3-point shift / Huber-cosine algebra, all odd $d \in \{11, \dots, 99\}$, and all odd $d \ge 101 \to \infty$ |
| `verify_all_even_waring_and_nontransversal.py` | `mpmath==1.3.0`, `sympy==1.14.0` | Rademacher–ChiSquare $N + d \le d^2/(2\ln(\pi/2))$ tilt, $V_5^{\mathrm{mult}}(\mathbb{R}^{24})$ weight, Waterfilling elementary symmetric chaos, global Hermite energy & Huber-sine/cosine envelopes, all even $d \in \{10, \dots, 214\}$, and all even $d \ge 216 \to \infty$ |
| `verify_waring_grids.py` | `mpmath==1.3.0`, `sympy==1.14.0` | Directed endpoint and grid coverage regressions for both parities |
