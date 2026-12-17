# Beyond 5/7 for the quantum XY Hamiltonian

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Main Lean theorems](QuantumXY.lean) · [CI workflow](https://github.com/agalatan/grothendieck-lean/blob/master/.github/workflows/quantum-xy.yml) · [License](#license)

This branch contains a stronger **0.7224** result under review. The published
[0.7210 paper on Zenodo](https://doi.org/10.5281/zenodo.25166177) (13 December 2026)
and its [Lean proof](https://github.com/agalatan/grothendieck-lean/tree/9849070de80ed78ba6964723dc73aa940c5e2d7c/quantum-xy)
remain available separately.

We give a randomized **0.7224 approximation** for the antiferromagnetic quantum XY
Hamiltonian. On any finite loopless graph with nonnegative weights, it produces a
pure state on blocks of one or two qubits. Its **expected energy is at least
72.24% of the optimum**. For the Hamiltonian below, Lean proves the comparison
simultaneously for every complex unit input state $\psi$.

```math
H_w = \frac12\sum_{i,j}w_{ij}(I-X_iX_j-Y_iY_j),\qquad
\mathbb E\langle\Phi,H_w\Phi\rangle\ \ge\ \frac{7224}{10000}\langle\psi,H_w\psi\rangle.
```

The sum counts each orientation. The same ratio holds for $H_w/2$.
Isolated qubits stay in the register and can be paired on an auxiliary edge
after padding. The final energy uses the original weights. If every weight
is zero the procedure returns the all-zero basis state.

## Why crossing 5/7 matters

[Apte, Parekh and Sud, Algorithm 3 and Corollary 6](https://arxiv.org/pdf/2506.03441#page=23)
get $5/7$ under their spectral lemma by comparing a matching of singlets with a
product state encoding an **exact maximum cut**. In the Pauli-X basis, opposite
bits give energy 2 and equal bits give 0 on a unit-weight edge. Maximizing that
product-state score requires solving Max-Cut, which is NP-hard. The hardness
applies to the exact cut step. Their result leaves open other ways of reaching
the same guarantee.

Our algorithm uses a vector SDP, two maximum-weight matchings and finite random
words. One matching carries singlets. The other entangles selected pairs after
a common planar projection. Its score subtracts the loss on neighboring edges
from the gain on the pair, preserving the benefit of reducing a negative
correlation. Both matchings and the strength on each selected pair are fixed
before sampling. The proof
derives the weighted spectral inequality directly and uses no maximum-cut oracle.

The use of matched pairs builds on [Lee and Parekh](https://doi.org/10.4230/LIPIcs.ICALP.2024.105)
and [Apte, Lee, Marwaha, Parekh and Sud](https://doi.org/10.4230/LIPIcs.ESA.2025.101)
for Quantum Max Cut. Section 2 of the paper gives the two matching objectives for XY.
Figure 1 shows how pairing changes the energy on the surrounding edges.

[Lean checks the exact differences](QuantumXY.lean) of $71/8750$ above $5/7$
(about **0.8114 percentage points**) and $373/10000$ above
[Eriksson's 0.68510](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/)
(**3.73 percentage points**).

## How the approximation ratio evolved

The final seven rows track the development of this proof.

| Date | Result and method | Ratio |
| --- | --- | ---: |
| 2019 | [Gharibian and Parekh, Theorem 6](https://arxiv.org/pdf/1909.08846#page=8) used Gaussian rounding to produce product states. | 0.649 |
| 2025–26 | [Apte, Parekh and Sud, Corollary 7](https://arxiv.org/pdf/2506.03441#page=23) combined product states and a singlet matching. [Bakshi, Basu, Kothari and Li](https://arxiv.org/abs/2605.14994) proved the required spectral conjecture in 2026. | 0.674 |
| 10 Dec 2026 | [Eriksson, working paper v1 (not peer reviewed), Theorem 5.1](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/) reports a bound using two-qubit states with prescribed marginals and the matching theorem. | 0.68510 |
| 13 Dec 2026 | [First proof, §5](https://github.com/agalatan/grothendieck-lean/blob/5796b19a15216f58bdded7b854b139c3e28f0e65/quantum-xy/main.pdf#page=6) with parameters that can be checked by hand. | 0.700 |
| 13 Dec 2026 | [First Lean certificate, PR #1404](https://github.com/agalatan/grothendieck-lean/pull/1404) coupled the local spin variance to the dual vector SDP. | 0.709 |
| 13 Dec 2026 | [PR #1414](https://github.com/agalatan/grothendieck-lean/pull/1414) added partially entangled pairs to the planar state. | 0.7165 |
| 13 Dec 2026 | [Previous analysis](https://github.com/agalatan/grothendieck-lean/blob/64cae3c122823a57ce10851cf8f923160391de5f/quantum-xy/main.pdf#page=10) kept the sign of the change on neighboring edges and chose a separate variance bound at each vertex. | 0.7202 |
| 13 Dec 2026 | [Zenodo paper](https://doi.org/10.5281/zenodo.25166177) reweights the residual inequality, interpolates two edge bounds and proves the finite sampling guarantee. | 0.7210 |
| 13 Dec 2026 | [One strength](https://github.com/agalatan/grothendieck-lean/blob/585aa6b895837b653c414fc03eef48a9f8faffbb/quantum-xy/main.pdf#page=11) retains both endpoint variables in the low-gain estimate and uses a stronger absolute phase bound. | 0.7220 |
| 17 Dec 2026 | [This proof](main.pdf#page=11) chooses between two entanglement strengths on every edge before computing the matching. | **0.7224** |

## How the second strength helps

Entangling a pair can increase its energy while reducing favorable correlations
on neighboring edges. The [matching score](QuantumXY/FixedPairs.lean) estimates
that tradeoff at two strengths, using amplitudes proportional to $29\pm5s$
and $16\pm3s$. It takes the larger net gain on each edge and selects the
latter on a tie. For rational weights the [comparison](QuantumXY/RationalScores.lean)
uses only rational arithmetic.
This still takes one SDP and two matching calls in total.

A neighboring edge can now meet two pairs of different strengths.
[The signed loss bound](QuantumXY/FixedPairs.lean) charges the endpoints
separately using $2ad\le a^2+d^2$ for the two polarization losses.
The [interpolation proof](QuantumXY/Allowance.lean) uses the weaker choice at
zero gain and the stronger choice where a cross term vanishes. The maximum
of the scores dominates both. The [eleven intervals](QuantumXY/Bands.lean)
certify **0.72241** before finite rounding, leaving the margin needed for
**0.7224**. That is **0.04 percentage points** above the one-strength proof
and **0.14 points** above the circulated paper.

## What Lean checks

[Appendix A](main.pdf#page=18) links the main results to their statements in the
[verified proof snapshot](https://github.com/agalatan/grothendieck-lean/tree/29969104c873ac1f182e63aff67f5dcaade12fc7/quantum-xy).
The index that follows links the steps of the argument to individual lines of Lean.

* [`Weights.finite_guarantee`](QuantumXY.lean) proves that a table for the vertex type exists and that, for every positive-total instance, rational unit vectors and both matchings exist for which the guarantee holds. This is an existence statement. The algorithmic statements are [`Weights.finite_for`](QuantumXY.lean), [`Weights.from_matrix`](QuantumXY.lean) and [`Weights.from_estimates`](QuantumXY.lean) below, which accept any data computed to the stated accuracy. Every draw is normalized and [factors into local unit states](QuantumXY/TensorBlocks.lean) over a [partition into singletons and pairs](QuantumXY/Partition.lean). [`Weights.zero_output`](QuantumXY.lean) covers zero total.
* For rational weights, [`Weights.from_matrix`](QuantumXY.lean) accepts a feasible unit-diagonal positive semidefinite matrix within $10^{-24}$ of the optimum of the normalized, padded objective and a rational factor whose Gram matrix differs entrywise by at most $10^{-25}$. Lean proves the inner and outer radii for weak optimization, repairs the approximate rows to exact rational unit vectors and controls the objective loss. [`Elliptope.accurate_of_pivots`](QuantumXY/MatrixFactor.lean) translates relative square-root accuracy into the required Gram-matrix accuracy, including zero pivots.
* For rational weights, [`Weights.from_estimates`](QuantumXY.lean) gives an alternative starting from a feasible unit-vector solution. Both versions accept **any** rational estimates within their stated error bounds, any allocation satisfying the ticket counts for the estimated Gaussian cell masses, and any maximizers of the two rational matching objectives. [`Weights.finite_for`](QuantumXY.lean) gives the underlying comparison for real edge weights.
* [`Grid.ticket_error`](QuantumXY/CellEstimates.lean) proves that approximating each one-dimensional Gaussian interval probability to within $1/(8N)$ suffices for the ticket estimates, including the overflow mass at the origin. Here $N$ is the table length.
* [`Qubit.run`](QuantumXY.lean) is the state sampled from the finite law. [`Qubit.meanRun`](QuantumXY.lean) averages its energy over the uniform words. The continuous Gaussian draw is an intermediate proof device.

| Paper | Proof entry points |
| --- | --- |
| §§1–2. Main theorems, graph normalization and physical amplitudes | [Theorems](QuantumXY.lean), [Weights](QuantumXY/Weights.lean), [Qubit](QuantumXY/Qubit.lean), [Blocks](QuantumXY/Blocks.lean), [Amplitude](QuantumXY/Amplitude.lean), [PartialPair](QuantumXY/PartialPair.lean), [BellState](QuantumXY/BellState.lean) |
| §3. The two angular moments and the fixed matching | [Projection](QuantumXY/Projection.lean), [Tilt](QuantumXY/Tilt.lean), [Series](QuantumXY/Series.lean), [GaussianRounding](QuantumXY/GaussianRounding.lean), [FixedPairs](QuantumXY/FixedPairs.lean) |
| §§4–5. Weighted spectral bound, variance and duality | [Spectral](QuantumXY/Spectral.lean), [SpectralArc](QuantumXY/SpectralArc.lean), [Variance](QuantumXY/Variance.lean), [Perturb](QuantumXY/Perturb.lean), [Primal](QuantumXY/Primal.lean) |
| §§5–6. Vertex and edge inequalities | [Vertex](QuantumXY/Vertex.lean), [Cap](QuantumXY/Cap.lean), [Payments](QuantumXY/Payments.lean), [Bands](QuantumXY/Bands.lean), [Allowance](QuantumXY/Allowance.lean), [Cover](QuantumXY/Cover.lean), [Edge](QuantumXY/Edge.lean), [Guarantee](QuantumXY/Guarantee.lean) |
| §§7.1–7.2 and 8. Matrix SDP, rational rows and matching weights | [Chord](QuantumXY/Chord.lean), [RationalRows](QuantumXY/RationalRows.lean), [RationalPrimal](QuantumXY/RationalPrimal.lean), [RationalScores](QuantumXY/RationalScores.lean), [Elliptope](QuantumXY/Elliptope.lean), [MatrixFactor](QuantumXY/MatrixFactor.lean), [FactorRepair](QuantumXY/FactorRepair.lean) |
| §§7.3–7.5. Grid error, finite sampling and original energy | [GridCost](QuantumXY/GridCost.lean), [GridMoments](QuantumXY/GridMoments.lean), [CellEstimates](QuantumXY/CellEstimates.lean), [Tickets](QuantumXY/Tickets.lean), [DyadicLaw](QuantumXY/DyadicLaw.lean), [FiniteLaw](QuantumXY/FiniteLaw.lean), [MixtureCoin](QuantumXY/MixtureCoin.lean), [RawEnergy](QuantumXY/RawEnergy.lean) |

### Computational scope

The result is a randomized reduction with explicit numerical tolerances. It
uses a single vector SDP and two matching problems. The finite sampler has
a polynomial table-size bound and uses exactly $nk+24$ fair bits when all
words are drawn. With the grid scale $\Omega=10^{20}(n+1)$ there are at most
$8\Omega(2\Omega^2+1)^2$ entries in the single-coordinate table. This is a theoretical construction
with very large constants.

Section 8 cites the external algorithms for weak SDP optimization, weighted
matching and Gaussian probabilities. The Lean proof verifies the approximation
math and the accuracy needed from these routines. It does not implement these
solvers or certify an end-to-end bit-complexity bound for them.

## License

The Lean code and the scripts in this folder are released under the Apache License 2.0 ([`LICENSE`](LICENSE)).
The text of the article (`main.tex`, `main.pdf`) is released under CC BY 4.0
([creativecommons.org/licenses/by/4.0](https://creativecommons.org/licenses/by/4.0/)).

## Replay

The folder is a self-contained Lake package (`QuantumXY`, Mathlib only, Lean v4.36.0). Nothing else in the
repository is needed. To build it from a fresh copy of the folder, install
[elan](https://github.com/leanprover/elan), then run from the folder

```sh
lake exe cache get
lake build --wfail QuantumXY
lake env lean Axioms.lean > axioms.txt
python3 check_axioms.py axioms.txt
python3 verify.py
python3 audit.py
```

`lake exe cache get` downloads the compiled Mathlib of the pinned revision (`lake-manifest.json`), so only the
package's own modules are compiled. The last line of `check_axioms.py` reads
`OK: … standard axioms only`.

[The audit](Axioms.lean) checks every declaration in every package module,
including private lemmas. Only `propext`, `Classical.choice` and `Quot.sound`
are allowed. [The report checker](check_axioms.py) checks the proof references in the
mathematical sections and rejects untracked names. The links help
readers compare statements with the prose. The checker does not interpret
natural language.

The Python scripts use exact rational arithmetic and the standard library only. They are independent
diagnostics, not premises of the Lean proof.

* [`verify.py`](verify.py) checks the phase coefficients, the vertex bounds and the finite
  error budget, then runs `refinement.py`.
* [`refinement.py`](refinement.py) independently verifies the eleven intervals in Section 6
  using rational subdivision for the endpoint cubics and exact tests for the two gain regimes.
* [`audit.py`](audit.py) checks the Pauli algebra, the pair states, the matching marginals and the scalar
  identities of the dual edge geometry, tests the article's proof references and the axiom-report checker on
  synthetic input, and runs `refinement.py`.

The optional `python3 test_graphs.py` compares
small graphs with numerical diagonalization using NumPy and SciPy.

## Rebuild the paper and source archive

From a full checkout with the cited revision available, run

```sh
python3 make_arxiv.py --check
latexmk -pdf main.tex
python3 make_arxiv.py
```

[The packager](make_arxiv.py) verifies the generated [source links](prooflinks.tex)
against the Lean files and checks the proof sources and dependency pins byte for
byte against the cited revision. It writes `arxiv.zip` with the two TeX files at
the top level and the self-contained Lean package, its checker and `LICENSE` in `anc/`.
To replay from the archive, compile the paper at the top level and run the first
four commands under **Replay** inside `anc/`. The Lean replay downloads the pinned
dependencies. The independent Python diagnostics need this folder, not the archive.

For a new proof revision, update the revision in the paper and packager, run
`python3 make_arxiv.py --links`, then repeat the checks above.
