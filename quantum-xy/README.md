# A 0.7210 approximation for the antiferromagnetic quantum XY Hamiltonian

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Main Lean theorem](QuantumXY.lean) · [CI workflow](../.github/workflows/quantum-xy.yml)

For a finite loopless graph with nonnegative rational weights, consider

```math
H = \sum_{ij\in E} w_{ij}(I-X_i X_j-Y_i Y_j).
```

The paper gives a randomized classical polynomial-time algorithm that describes a
state made of one- and two-qubit blocks. Its expected energy is at least **72.10%**
of the maximum eigenvalue. [Appendix C](main.pdf#page=22) gives a direct proof
of the weighted spectral bound. The guarantee
applies to $H$ and $H/2$. An additive shift changes the approximation ratio.

**The fixed target is 0.7210.** [Weights.guarantee](QuantumXY.lean) proves
the expected-energy bound for the actual output states and the supplied
edge weights. It includes isolated qubits. Lean constructs the SDP and
matching witnesses, derives both Gaussian expectations and checks the
state amplitudes. The proof uses only `propext`, `Classical.choice` and
`Quot.sound`. The finite-bit implementation and its running time are
paper arguments. [Appendix D](main.pdf#page=25) traces the proof.

## How the approximation ratio evolved

These are worst-case guarantees for efficient algorithms on general graphs.
Higher is better. The last five rows trace the development in this repository.

| Date | Result and method | Ratio |
| --- | --- | ---: |
| 2019 | [Gharibian and Parekh, Theorem 6](https://arxiv.org/pdf/1909.08846#page=8) used Gaussian rounding to produce product states. | 0.649 |
| 2025–26 | [Apte, Parekh and Sud, Corollary 7](https://arxiv.org/pdf/2506.03441#page=23) combined product states and a singlet matching. [Bakshi, Basu, Kothari and Li](https://arxiv.org/abs/2605.14994) proved the required spectral conjecture in 2026. | 0.674 |
| 10 Dec 2026 | [Eriksson, working paper v1, Theorem 5.1](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/) reports a bound using two-qubit states with prescribed marginals and the matching theorem. | 0.68510 |
| 13 Dec 2026 | [First proof, §5](https://github.com/agalatan/grothendieck-lean/blob/5796b19a15216f58bdded7b854b139c3e28f0e65/quantum-xy/main.pdf#page=6) with parameters that can be checked by hand. | 0.700 |
| 13 Dec 2026 | [First Lean certificate, PR #1404](https://github.com/agalatan/grothendieck-lean/pull/1404) coupled the local spin variance to the dual vector SDP. | 0.709 |
| 13 Dec 2026 | [PR #1414](https://github.com/agalatan/grothendieck-lean/pull/1414) added partially entangled pairs to the planar state. | 0.7165 |
| 13 Dec 2026 | [This paper](main.pdf) keeps the sign of the change on neighboring edges and chooses a separate variance bound at each vertex. | 0.7202 |
| 13 Dec 2026 | [Appendix A](main.pdf#page=14) reweights the SDP trace inequality and interpolates two bounds on the same edge. | **0.7210** |

The spectral bound is [Apte, Parekh and Sud, Lemma 2, Eq. (6)](https://arxiv.org/pdf/2506.03441#page=5).
It follows from their **Conjecture 1**, proved by [Bakshi et al., Theorem 1.2](https://arxiv.org/pdf/2605.14994#page=2).
Their [table of XY results](https://arxiv.org/pdf/2605.14994#page=3) also lists 5/7 and 0.674.
The refutation of [Conjecture 7](https://arxiv.org/pdf/2506.03441#page=8) in the earlier paper
does not affect this argument.

## Why crossing 5/7 matters

[Apte, Parekh and Sud, Algorithm 3 and Corollary 6](https://arxiv.org/pdf/2506.03441#page=23)
already showed that a state on blocks of at most two qubits can achieve
$5/7 \approx 0.714286$. Their construction compares a singlet matching with a
product state encoding an **exact maximum cut**. In the Pauli-X basis, opposite
bits give energy 2 and equal bits give 0 on a unit-weight edge. So the energy
of that product state is twice the weight of the cut.

Finding the exact maximum cut is **NP-hard**. Maximum-weight matching is
polynomial-time. Replacing the exact cut with an efficient product-state
approximation gave their 0.674 guarantee.

Here the algorithm first rounds a vector semidefinite program (SDP) to planar
qubit directions. On selected disjoint edges it entangles the two qubits just
enough to gain energy while retaining most of each qubit's original polarization.
It mixes that candidate with a maximum-weight singlet matching. This gives
**0.7210 in polynomial time**. The gain is **0.45 percentage points** over
our earlier 0.7165 and about **0.67 percentage points** over $5/7$.
The algorithm approximates the quantum energy without finding an exact maximum
cut. The hardness statement concerns that step of the earlier construction.

## How the bound improved

On a selected pair the Schmidt amplitudes are now $6/\sqrt{37}$ and $1/\sqrt{37}$.
Each qubit keeps $35/37$ of its original polarization. On a neighboring edge,
reducing a negative correlation contribution **raises** the energy. The new
selection score credits that gain. It keeps $33/37$ of the nonnegative remainder
in the Gaussian rounding bound even when both endpoints have other partners.

The proof also chooses the smallest coefficient $K_i$ that makes the local
variance comparison work at vertex $i$. This matters when an edge accounts for
a large fraction of one endpoint's weighted degree and a small fraction of the
other's. [Sections 5–6](main.pdf#page=6) show how the SDP geometry and the
probability of selecting that edge pay for its two endpoint contributions.

The 0.7210 refinement changes only the proof. It weights the trace inequality
by $0.75$ and bounds the edge contribution in two ways. Averaging the bounds
in one case and selecting between them in the other gives the extra margin.

## What Lean checks

[Weights.guarantee](QuantumXY.lean) starts with symmetric, nonnegative
[edge weights](QuantumXY/Weights.lean) with zero diagonal and positive
total weight. It chooses the SDP vectors and two matchings before sampling.
For a common Gaussian draw $g$, let $B(g)$ be the partially entangled block
state and $A$ the singlet matching state. The same choices work for **every**
unit vector $\psi$ of the complex qubit register.

```math
0.7210\,\langle\psi,H\psi\rangle
\le \frac{21}{25}\mathbb{E}_g\langle B(g),H B(g)\rangle
  + \frac4{25}\langle A,H A\rangle.
```

Here $H$ uses the original weights. A small positive perturbation lets the
proof keep isolated qubits. Lean bounds its cost on the input and both
outputs. [Weights.zero_energy](QuantumXY/RawEnergy.lean) covers zero total
weight. The Hamiltonian sums both orientations with half weight.

[Qubit.guarantee](QuantumXY.lean) gives the normalized comparison with
$10^{-6}$ to spare. [Qubit.for_matchings](QuantumXY.lean) applies to any
unit primal family within $10^{-22}$ of optimal and **any** maximizers of
the two specified matching objectives. The first uses edge weights and
the second uses edge weights times the net gain in Section 2.
[Qubit.block_state](QuantumXY.lean) also proves that one pure block state
achieves the guarantee against every input.

The angular identities hold for every correlation in $[-1,1]$.
[Qubit.gaussian_expectation](QuantumXY.lean) equates the integral of the
actual energy with the series used by [Qubit.simultaneous](QuantumXY.lean).
The final theorem requires no spectral, optimization or moment hypotheses.

| Step | Proof |
| --- | --- |
| Raw weights, normalization and the perturbation bound | [Weights](QuantumXY/Weights.lean), [RawEnergy](QuantumXY/RawEnergy.lean) |
| The common Gaussian projection and its joint distribution | [Gaussian](QuantumXY/Gaussian.lean), [Projection](QuantumXY/Projection.lean) |
| Change of variables, domination and exchange of the integral with the series | [Tilt](QuantumXY/Tilt.lean), [Expansion](QuantumXY/Expansion.lean) |
| Radial and angular integrals and both coefficient sequences | [Angle](QuantumXY/Angle.lean), [Radial](QuantumXY/Radial.lean), [Parity](QuantumXY/Parity.lean), [AngularCoefficients](QuantumXY/AngularCoefficients.lean) |
| Exact signed and absolute expectations, including parallel and antiparallel vectors | [PairIntegrals](QuantumXY/PairIntegrals.lean), [Endpoints](QuantumXY/Endpoints.lean), [GaussianRounding](QuantumXY/GaussianRounding.lean) |
| Normalized amplitudes and the two-site matrix element | [Blocks](QuantumXY/Blocks.lean), [FlipSum](QuantumXY/FlipSum.lean), [Amplitude](QuantumXY/Amplitude.lean) |
| Partial entanglement, singlet states and the expectation over directions | [BlockGain](QuantumXY/BlockGain.lean), [PartialPair](QuantumXY/PartialPair.lean), [BellState](QuantumXY/BellState.lean), [AngularLaw](QuantumXY/AngularLaw.lean) |
| Complex amplitudes indexed by bit strings, Pauli gates and the normalized Hamiltonian | [Qubit](QuantumXY/Qubit.lean), [expectation](QuantumXY.lean) |
| The weighted spectral bound by induction on the edge set | [Axes](QuantumXY/Axes.lean), [Singlet](QuantumXY/Singlet.lean), [Spectral](QuantumXY/Spectral.lean), [SpectralArc](QuantumXY/SpectralArc.lean) |
| SDP attainment and construction of the complementary dual | [Compact](QuantumXY/Compact.lean), [Perturb](QuantumXY/Perturb.lean), [Diagonal](QuantumXY/Diagonal.lean), [Primal](QuantumXY/Primal.lean) |
| Two deterministic matchings and their energy in the moment model | [Packing](QuantumXY/Packing.lean), [Matching](QuantumXY/Matching.lean), [FixedPairs](QuantumXY/FixedPairs.lean) |
| Real Gram vectors, Bell positivity and the square of a weighted star | [Pauli](QuantumXY/Pauli.lean), [Variance](QuantumXY/Variance.lean), [Gram construction](QuantumXY.lean) |
| Dual residual inequality, complementary slackness and sensitivity to the SDP gap | [Dual](QuantumXY/Dual.lean), [SDP](QuantumXY/SDP.lean) |
| Exact rational inequalities and lower bounds from the first eight Gaussian series terms | [Vertex](QuantumXY/Vertex.lean), [Phase](QuantumXY/Phase.lean) |
| Endpoint caps and interpolation | [Cap](QuantumXY/Cap.lean), [Polynomials](QuantumXY/Polynomials.lean) |
| The nine intervals of Appendix A.2 | [Bands](QuantumXY/Bands.lean), [Cover](QuantumXY/Cover.lean) |
| Payment at both endpoints of the cross term | [Payments](QuantumXY/Payments.lean), [Allowance](QuantumXY/Allowance.lean) |
| Perturbed edge geometry and the two averaged budgets | [Edge](QuantumXY/Edge.lean), [Budgets](QuantumXY/Budgets.lean) |
| Angular moments, pair-selection probabilities and the loss on neighboring edges | [Pairing](QuantumXY/Pairing.lean) |
| Normalization and convergence of both angular series on the closed interval | [Series](QuantumXY/Series.lean) |
| Ideal ratio 0.72101 and the finite-precision ratio 0.7210 | [Guarantee](QuantumXY/Guarantee.lean) |

[Appendix C](main.pdf#page=22) explains why the singlet projections on
two edges meeting at a vertex have squared overlap $1/4$. That fact and
induction on disjoint edges give a direct weighted proof. A separate
norm-preserving variation of the optimal vectors gives the SDP dual.
Finally, a deterministic greedy matching earns the same lower bound as the
clock procedure in Section 2.

The original [Pauli.approximation](QuantumXY.lean) still accepts the
probabilistic interface in Section 9. The graph-only proof uses deterministic
matchings and exact Gaussian integration. [Qubit.sampled](QuantumXY.lean)
also tolerates a one-sided error of $10^{-7}$ in each of the two moments.
Lean does not implement a finite-bit sampler, an SDP solver or a matching
solver, or prove their running times.

## A candidate above 0.73

[Appendix B](main.pdf#page=17) describes a different matching algorithm.
A new [covariance estimate](QuantumXY/Covariance.lean) controls edges with a
large $ZZ$ correlation. On the rounding side each pair gets its own Schmidt
amplitudes and the algorithm maximizes the resulting total gain over matchings.

The candidate ratio is **0.7308**. The [Lean comparison](QuantumXY.lean) for
this variant, `Pauli.covariance_primal`, takes local certificates, symmetric scores,
matching comparisons and exact and approximate primal data. Lean derives both
weighted spectral inequalities and the SDP dual. The [integer checker](covariance.cpp) verifies the uniform
scalar estimate separately. Lean does not yet verify the subdivision or
produce these witnesses for every graph. The 0.7210 comparison above is
independent of this experiment.

| Step | Proof |
| --- | --- |
| Centered Pauli covariance and moving the center of the vertex square | [Covariance](QuantumXY/Covariance.lean), [Refined](QuantumXY/Refined.lean) |
| State-independent edge estimate and three sufficient tests per box | [Deficit](QuantumXY/Deficit.lean), [Leaf](QuantumXY/Leaf.lean) |
| Averaging both orientations and combining the two matching witnesses | [CovarianceBudget](QuantumXY/CovarianceBudget.lean), [MatchingGain](QuantumXY/MatchingGain.lean) |
| Deterministic proof of the clock bound and explicit paired states in the moment model | [Packing](QuantumXY/Packing.lean), [Pairs](QuantumXY/Pairs.lean) |
| Adaptive losses, switching from dual to computed scores, finite precision | [Adaptive](QuantumXY/Adaptive.lean), [LocalCheck](QuantumXY/LocalCheck.lean) |

To replay the separate interval check after the standalone build, run

```sh
c++ -std=c++17 -O3 -ftrapv covariance.cpp -o .lake/covariance
.lake/covariance
```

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

The [axiom audit](check_axioms.py) checks the [named theorems](Axioms.lean) and every declaration in every package module. It allows
only `propext`, `Classical.choice` and `Quot.sound`. The Python code uses the standard
library. The interval replay invoked by the audit also needs a C++17 compiler. [verify.py](verify.py) uses rational Bernstein subdivision,
while Lean uses tangent lines, interpolation between endpoints and exact squares.
[audit.py](audit.py) checks Pauli matrix identities, the entangled pair and the matching law, tests the audit against a missing module and an extra axiom, then runs [refinement.py](refinement.py).

An optional numerical diagnostic, `python3 test_graphs.py`, uses NumPy and SciPy to
compare the inequalities with direct diagonalization on small graphs. The test uses
a fixed random seed and a floating-point tolerance. It is separate from the proof.

To reproduce the paper, run `pdflatex -halt-on-error main.tex` twice.
