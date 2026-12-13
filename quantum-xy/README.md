# A 0.709 approximation for the antiferromagnetic quantum XY Hamiltonian

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Main Lean theorem](QuantumXY.lean) · [CI workflow](../.github/workflows/quantum-xy.yml)

For a finite loopless graph with nonnegative rational weights, consider

```math
H = \sum_{ij\in E} w_{ij}(I-X_i X_j-Y_i Y_j).
```

The paper gives a randomized classical algorithm for producing a description of a state
with expected energy at least **0.709** times the maximum eigenvalue. The guarantee
also applies to a positive rescaling of this Hamiltonian. Adding a multiple of the
identity changes the ratio.

The algorithm takes a singlet matching with probability 0.201 and a planar Gaussian
rounding of the ordinary vector SDP otherwise. The proof couples the two candidates
through the same ZZ correlation. A local variance bound and the dual SDP constrain
how much of the matching contribution is needed on each edge. The excess in the
Gaussian rounding bound covers the remaining cost.

## What Lean checks

[QuantumXY.Pauli.approximation](QuantumXY.lean) compares the normalized XY energy of
a unit vector with an output energy. The input state can be a maximizing eigenvector.
Energies are divided by total weight. The paper handles zero total weight separately.
For the [graph representation](QuantumXY/Graph.lean) use vertex weights
$\mu_i=d_i/(2W)$ and transition probabilities $q_{ij}=w_{ij}/d_i$ after removing isolated vertices.

| Step | Proof |
| --- | --- |
| Real Gram vectors, Bell positivity and the square of a weighted star | [Pauli](QuantumXY/Pauli.lean), [Variance](QuantumXY/Variance.lean), [Gram construction](QuantumXY.lean) |
| Dual residual inequality, complementary slackness and sensitivity to the SDP gap | [Dual](QuantumXY/Dual.lean), [SDP](QuantumXY/SDP.lean) |
| Exact rational inequalities and lower bounds from the first eight Gaussian series terms | [Vertex](QuantumXY/Vertex.lean), [Phase](QuantumXY/Phase.lean), [Allowance](QuantumXY/Allowance.lean) |
| Perturbed edge geometry and the two averaged budgets | [Edge](QuantumXY/Edge.lean), [Budgets](QuantumXY/Budgets.lean) |
| Ideal ratio 0.709005 and the finite-precision ratio 0.709 | [Guarantee](QuantumXY/Guarantee.lean) |

The formal result is conditional. The following inputs are explicit in the statements.

- Self-adjoint Pauli involutions on a real inner product space, with the stated same-site and different-site relations. The reference energy is at least one.
- The [weighted quantum Max-Cut bound](https://arxiv.org/abs/2506.03441) on every edge subset, using the [Kikuchi graph theorem](https://arxiv.org/abs/2605.14994). The parameter $m$ is the maximum matching weight divided by $W$.
- The [Gaussian phase series identity](https://theoryofcomputing.org/articles/v010a004/v010a004.pdf), including normalization at one.
- An optimal primal and dual SDP certificate, including the two-by-two minor inequalities. The approximate unit vectors have objective gap at most $10^{-22}$.
- An output whose expected normalized energy is at least the fixed mixture minus $10^{-6}$.

The paper supplies the reduction from the qubit model, construction of the two states,
sampling argument and running-time analysis. The Lean proof does not implement a
classical SDP solver, a sampler or a quantum circuit. Section 6 of the paper describes
the interface between those arguments and the formal comparison theorem.

## Replay

Run the following inside `quantum-xy/`. The standalone Lake package pins Lean and Mathlib
independently of the repository's root package.

```sh
lake exe cache get
lake build --wfail QuantumXY
lake env lean Axioms.lean > axioms.txt
python3 check_axioms.py axioms.txt
python3 verify.py
python3 audit.py
```

The [axiom audit](check_axioms.py) checks the [theorem list](Axioms.lean) and allows
only `propext`, `Classical.choice` and `Quot.sound`. The two Python checks need only
the standard library. [verify.py](verify.py) uses rational Bernstein subdivision,
while Lean uses tangent lines, factored polynomial identities and exact inequalities.
[audit.py](audit.py) checks Pauli matrix identities and the shorter 0.70 calculation.

An optional numerical diagnostic, `python3 test_graphs.py`, uses NumPy and SciPy to
compare the inequalities with direct diagonalization on small graphs. The test uses
a fixed random seed and a floating-point tolerance. It is separate from the proof.

To reproduce the paper, run `pdflatex -halt-on-error main.tex` twice.
