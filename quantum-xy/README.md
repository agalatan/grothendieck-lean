# Beyond 5/7 for the quantum XY Hamiltonian

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Main Lean theorems](QuantumXY.lean) · [CI workflow](https://github.com/agalatan/grothendieck-lean/blob/master/.github/workflows/quantum-xy.yml) · [License](#license)

The current manuscript proves **0.745**. The earlier published
[0.7210 paper on Zenodo](https://doi.org/10.5281/zenodo.25166177) (13 December 2026)
and its [Lean proof](https://github.com/agalatan/grothendieck-lean/tree/9849070de80ed78ba6964723dc73aa940c5e2d7c/quantum-xy)
remain available separately.

We give a randomized **0.745 approximation** for the antiferromagnetic quantum XY
Hamiltonian. On any finite loopless graph with nonnegative weights, it produces a
pure state on blocks of one or two qubits. Its **expected energy is at least
74.5% of the optimum**. For the Hamiltonian below, Lean proves the comparison
simultaneously for every complex unit input state $\psi$.

```math
H_w = \frac12\sum_{i,j}w_{ij}(I-X_iX_j-Y_iY_j),\qquad
\mathbb E\langle\Phi,H_w\Phi\rangle\ \ge\ \frac{745}{1000}\langle\psi,H_w\psi\rangle.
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
correlation. Both matchings and the magnitude of each planar polarization are fixed
before sampling. The draw sets the directions. Each pair then chooses among
three pure states with those polarizations. The proof derives the weighted spectral inequality directly and uses no maximum-cut oracle.

The use of matched pairs builds on [Lee and Parekh](https://doi.org/10.4230/LIPIcs.ICALP.2024.105)
and [Apte, Lee, Marwaha, Parekh and Sud](https://doi.org/10.4230/LIPIcs.ESA.2025.101)
for Quantum Max Cut. Section 2 of the paper gives the two matching objectives for XY.
Figure 1 shows how pairing changes the energy on the surrounding edges.

[Lean checks the exact differences](QuantumXY.lean) of $43/1400$ above $5/7$
(about **3.0714 percentage points**) and $599/10000$ above
[Eriksson's 0.68510](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/)
(**5.99 percentage points**).

## How the approximation ratio evolved

The rows starting at 0.700 track the development of this proof.

| Date | Result and method | Ratio |
| --- | --- | ---: |
| 2019 | [Gharibian and Parekh, Theorem 6](https://arxiv.org/pdf/1909.08846#page=8) used Gaussian rounding to produce product states. | 0.649 |
| 2025–26 | [Apte, Parekh and Sud, Corollary 7](https://arxiv.org/pdf/2506.03441#page=23) combined product states and a singlet matching. [Bakshi, Basu, Kothari and Li](https://arxiv.org/abs/2605.14994) proved the required spectral conjecture in 2026. | 0.674 |
| 10 Dec 2026 | [Eriksson, working paper v1 (not peer reviewed), Theorem 5.1](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/) reports a bound using two-qubit states with prescribed marginals and the matching theorem. | 0.68510 |
| 13 Dec 2026 | [First proof, §5 of the 0.709 paper](https://github.com/agalatan/grothendieck-lean/blob/5796b19a15216f58bdded7b854b139c3e28f0e65/quantum-xy/main.pdf#page=6) with parameters that can be checked by hand. | 0.700 |
| 13 Dec 2026 | [First Lean certificate, PR #1404](https://github.com/agalatan/grothendieck-lean/pull/1404) coupled the local spin variance to the dual vector SDP. | 0.709 |
| 13 Dec 2026 | [PR #1414](https://github.com/agalatan/grothendieck-lean/pull/1414) added partially entangled pairs to the planar state. | 0.7165 |
| 13 Dec 2026 | [Signed neighbor change](https://github.com/agalatan/grothendieck-lean/blob/64cae3c122823a57ce10851cf8f923160391de5f/quantum-xy/main.pdf#page=10) kept the sign of the change on neighboring edges and chose a separate variance bound at each vertex. | 0.7202 |
| 13 Dec 2026 | [Zenodo paper](https://doi.org/10.5281/zenodo.25166177) reweights the residual inequality, interpolates two edge bounds and proves the finite sampling guarantee. | 0.7210 |
| 13 Dec 2026 | [One strength](https://github.com/agalatan/grothendieck-lean/blob/585aa6b895837b653c414fc03eef48a9f8faffbb/quantum-xy/main.pdf#page=11) retains both endpoint variables in the low-gain estimate and uses a stronger absolute phase bound. | 0.7220 |
| 17 Dec 2026 | [Two strengths](https://github.com/agalatan/grothendieck-lean/blob/6eff84ef41d2d6601bfd8110011e3ec7b26b87e9/quantum-xy/main.pdf#page=11) selects the more profitable of two strengths per edge. | 0.7224 |
| 17 Dec 2026 | [Star covariance](https://github.com/agalatan/grothendieck-lean/blob/e693cd9bd641067a5b9e469366dacceeedadc463/quantum-xy/main.pdf#page=9) combines a covariance bound with two estimates for the same matching and a choice of 261 strengths. | 0.7301 |
| 18 Dec 2026 | [ZZ dual](https://github.com/agalatan/grothendieck-lean/blob/fb6fb79e9519a3193f84ae2f99d86044d0e263d0/quantum-xy/main.pdf#page=9) adds the $-Z_iZ_j$ vector-SDP Schur bound, the $\lvert z_{ij}\rvert$ singlet credit, per-profile quadratic attenuation fees over 270 strengths, and degree-10 absolute-moment bounds. | 0.7336 |
| 18 Dec 2026 | [Clipped moment](https://github.com/agalatan/grothendieck-lean/blob/b2dbfde250090e1ef62b7fae85d33ab0b2235787/quantum-xy/main.pdf#page=6) clips the signed angular moment in the analysis and retains 86.5% of the resulting surplus. | 0.7350 |
| 18 Dec 2026 | [Triplet projection](https://github.com/agalatan/grothendieck-lean/blob/eb7941301aa1e689db4a924e287561bfef9f2944/quantum-xy/main.pdf#page=9) projects the star interaction onto a triplet, keeps diagonal terms in the $ZZ$ bound and reweights the matching argument by $3-2t$. | 0.7401 |
| 18 Dec 2026 | [Cut matching](https://github.com/agalatan/grothendieck-lean/blob/46c8d03b4d0586ceacef9696adebe05f7e68e766/quantum-xy/main.pdf#page=11) uses cuts induced by the input state to bound the profit of a fractional matching and strengthens the variance bound at small dual values. | 0.742 |
| 18 Dec 2026 | [Singlet split](https://github.com/agalatan/grothendieck-lean/blob/030768a55f0a325dc5d65c15bee26d5bbb470eb6/quantum-xy/main.pdf#page=10) splits the singlet contribution between two bounds and keeps the full remainder of the vertex square. | 0.743 |
| 18 Dec 2026 | [This proof](main.pdf#page=5) chooses among three two-qubit states after projection and bounds the extra gain by pairing opposite Gaussian samples. | **0.745** |

## How the proof reaches 0.745

When the projected directions on a pair are orthogonal, the partially
entangled pair state of the 0.743 proof earns no gain on that edge. The new state can gain $2\ell$, where
$\ell$ is the loss of planar polarization, while leaving every neighboring
edge unchanged.

For each edge the algorithm compares **270 rational scores** with
$u=k/1000$, $0\le k\le269$. Each profile fixes
$\ell=2u^2/(1+u^2)$ and pays its own quadratic attenuation cost.
The second matching uses the best score on each edge. After projection
the pair chooses the best of [three states](QuantumXY/EnhancedPair.lean).
A singlet amplitude adjusts each state to the same planar polarization.
[Exact rational comparisons](QuantumXY/EnhancedPairChoice.lean) suffice
even when the normalized angle is irrational.

For a profile with $\delta=2u/(1+u^2)$ and SDP correlation $t$, pairing
opposite Gaussian samples [proves an extra expected gain](QuantumXY/TentDraw.lean)
of at least $\frac7{10}\delta\ell(1-t^2)$ over the previous pair reward.
This term goes into the matching score before the random draw.

The [signed-loss inequality](QuantumXY/FixedPairs.lean) keeps $86.5\%$ of
the angular surplus over $0.9349(1+t)$ after clipping. The ideal singlet
probability is $0.036$. The finite sampler sends 603,980 of the $2^{24}$
coin values to this branch.

The proof uses the [matching of singlets](QuantumXY/TripletBudget.lean) twice.
Of its probability, $0.001$ pays for the mean planar energy and the absolute
$Z$ correlation. The remaining $0.035$ contributes a baseline plus a bonus
wherever the singlet overlap exceeds one half. This split is only in the
analysis. Both parts use the same matching.

* [Projecting onto a triplet](QuantumXY/StarRemainder.lean) bounds how far the interaction at a vertex can cancel on an incident pair. The other neighbors can contribute to this projection only through the opposite $-Z_iZ_j$ eigenspace. The mass in that eigenspace is known.
* [Completing the square](QuantumXY/Refined.lean) retains a nonnegative term at every vertex, including on edges where the partial matching earns nothing. The [interval proof](QuantumXY/StarBounds.lean) bounds the difference between the edge cost and this term directly, keeping their dependence on the same variable.
* [A cut from the input state](QuantumXY/CutPacking.lean) lets us compare a fractional matching with an ordinary one. On an equilateral triangle each edge could claim a half share, but no matching can take more than one edge. Across any cut we can realize all the crossing shares at once. Measuring the input in the $Z$ basis separates the endpoints with probability $(1+z_{ij})/2$. Averaging gives a second bound on the same matching profit as the [weighted singlet bound](QuantumXY/WeightedGain.lean). The algorithm never needs the input state or the cut.

The [local inequality](QuantumXY/Uniform.lean) has five subdivision variables.
Lean checks 2,035,696 boxes and proves that they cover the entire admissible domain.
Section 7 gives a worked example at the symmetric triangle parameters.
The coefficient **0.74501** leaves room for approximate vectors, finite
random words and removal of the padding. The final **0.745** is
**0.20 percentage points** above the previous proof and **2.40 points**
above the circulated Zenodo paper.

## What Lean checks

[Appendix A](main.pdf#page=24) links the main results to their statements in the
[verified proof snapshot](https://github.com/agalatan/grothendieck-lean/tree/d52d69c45c34654e0173381915ef80e5f4b04a53/quantum-xy).
The index that follows links the steps of the argument to individual lines of Lean.
The 0.745 proof rests on
[`Refined.global_gain`](QuantumXY/GlobalGain.lean) and
[`Refined.uniform`](QuantumXY/Uniform.lean).

* [`Weights.finite_guarantee`](QuantumXY.lean) proves that a table for the vertex type exists and that, for every positive-total instance, rational unit vectors and both matchings exist for which the guarantee holds. This is an existence statement. The algorithmic statements are [`Weights.finite_for`](QuantumXY.lean), [`Weights.from_matrix`](QuantumXY.lean) and [`Weights.from_estimates`](QuantumXY.lean) below, which accept any data computed to the stated accuracy. Every draw is normalized and [factors into local unit states](QuantumXY/TensorBlocks.lean) over a [partition into singletons and pairs](QuantumXY/Partition.lean). [`Weights.zero_output`](QuantumXY.lean) covers zero total.
* [`Weights.finite_average`](QuantumXY.lean) expands the expectation into a uniform sum over all bit strings, including the zero-total case. [`Weights.one_block_state`](QuantumXY.lean) proves that a single normalized block state works simultaneously for every unit input on the original weighted graph. This existence argument gives no efficient way to find the best draw.
* For rational weights, [`Weights.from_matrix`](QuantumXY.lean) accepts a feasible unit-diagonal positive semidefinite matrix within $10^{-24}$ of the optimum of the normalized, padded objective and a rational factor whose Gram matrix differs entrywise by at most $10^{-25}$. Lean proves the inner and outer radii for weak optimization, repairs the approximate rows to exact rational unit vectors and controls the objective loss. [`Elliptope.accurate_of_pivots`](QuantumXY/MatrixFactor.lean) translates relative square-root accuracy into the required Gram-matrix accuracy, including zero pivots.
* For rational weights, [`Weights.from_estimates`](QuantumXY.lean) gives an alternative starting from a feasible unit-vector solution. Both versions accept **any** rational estimates within their stated error bounds, any allocation satisfying the ticket counts for the estimated Gaussian cell masses, and any maximizers of the two rational matching objectives. [`Weights.finite_for`](QuantumXY.lean) gives the underlying comparison for real edge weights.
* [`Grid.ticket_error`](QuantumXY/CellEstimates.lean) proves that approximating each one-dimensional Gaussian interval probability to within $1/(8N)$ suffices for the ticket estimates, including the overflow mass at the origin. Here $N$ is the table length.
* [`Qubit.run`](QuantumXY.lean) is the state sampled from the finite law. [`Qubit.meanRun`](QuantumXY.lean) averages its energy over the uniform words. The continuous Gaussian draw is an intermediate proof device.

| Paper | Proof entry points |
| --- | --- |
| §§1–2. Main theorems, graph normalization and physical amplitudes | [Theorems](QuantumXY.lean), [Weights](QuantumXY/Weights.lean), [Qubit](QuantumXY/Qubit.lean), [Blocks](QuantumXY/Blocks.lean), [Amplitude](QuantumXY/Amplitude.lean), [EnhancedPair](QuantumXY/EnhancedPair.lean), [EnhancedBlocks](QuantumXY/EnhancedBlocks.lean), [PartialPair](QuantumXY/PartialPair.lean), [BellState](QuantumXY/BellState.lean) |
| §3. Angular moments, adaptive reward and fixed matching | [Projection](QuantumXY/Projection.lean), [Tilt](QuantumXY/Tilt.lean), [Series](QuantumXY/Series.lean), [GaussianRounding](QuantumXY/GaussianRounding.lean), [TentIntegral](QuantumXY/TentIntegral.lean), [TentCoefficients](QuantumXY/TentCoefficients.lean), [TentDraw](QuantumXY/TentDraw.lean), [FixedPairs](QuantumXY/FixedPairs.lean) |
| §§4–5. Weighted spectral bound, variance and duality | [Spectral](QuantumXY/Spectral.lean), [SpectralArc](QuantumXY/SpectralArc.lean), [Variance](QuantumXY/Variance.lean), [Perturb](QuantumXY/Perturb.lean), [Primal](QuantumXY/Primal.lean) |
| §6. Triplet projection, vertex remainder and matching comparison | [Budgets](QuantumXY/Budgets.lean), [Covariance](QuantumXY/Covariance.lean), [Refined](QuantumXY/Refined.lean), [StarRemainder](QuantumXY/StarRemainder.lean), [CutPacking](QuantumXY/CutPacking.lean), [TiltedCut](QuantumXY/TiltedCut.lean), [TripletBudget](QuantumXY/TripletBudget.lean), [WeightedGain](QuantumXY/WeightedGain.lean), [ScoreTransfer](QuantumXY/ScoreTransfer.lean), [GlobalGain](QuantumXY/GlobalGain.lean) |
| §7. The local inequality over the full real domain | [TiltBound](QuantumXY/TiltBound.lean), [IntegerCheck](QuantumXY/IntegerCheck.lean), [TripletPay](QuantumXY/TripletPay.lean), [TripletSound](QuantumXY/TripletSound.lean), [LeafSound](QuantumXY/LeafSound.lean), [TreeSound](QuantumXY/TreeSound.lean), [FullCover](QuantumXY/FullCover.lean), [Uniform](QuantumXY/Uniform.lean) |
| §§8.1–8.2 and 9. Matrix SDP, rational rows and matching weights | [Chord](QuantumXY/Chord.lean), [RationalRows](QuantumXY/RationalRows.lean), [RationalPrimal](QuantumXY/RationalPrimal.lean), [RationalScores](QuantumXY/RationalScores.lean), [Elliptope](QuantumXY/Elliptope.lean), [MatrixFactor](QuantumXY/MatrixFactor.lean), [FactorRepair](QuantumXY/FactorRepair.lean) |
| §§8.3–8.5. Grid error, finite sampling and original energy | [GridCost](QuantumXY/GridCost.lean), [GridMoments](QuantumXY/GridMoments.lean), [CellEstimates](QuantumXY/CellEstimates.lean), [Tickets](QuantumXY/Tickets.lean), [DyadicLaw](QuantumXY/DyadicLaw.lean), [FiniteLaw](QuantumXY/FiniteLaw.lean), [MixtureCoin](QuantumXY/MixtureCoin.lean), [RawEnergy](QuantumXY/RawEnergy.lean) |

### Computational scope

The result is a randomized reduction with explicit numerical tolerances. It
uses a single vector SDP and two matching problems. The finite sampler has
a polynomial table-size bound and uses exactly $nk+24$ fair bits when all
words are drawn. With the grid scale $\Omega=10^{20}(n+1)$ there are at most
$8\Omega(2\Omega^2+1)^2$ entries in the single-coordinate table. This is a theoretical construction
with very large constants.

Section 9 cites the external algorithms for weak SDP optimization, weighted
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

The following scripts use the Python standard library. The search uses floating point to suggest shifts and projection weights. All acceptance tests use exact arithmetic. The
Lean proof works from the committed subdivisions and needs no Python output.

* [`verify.py`](verify.py) checks the coefficients and error budget, then runs
  [`cover.py --check`](cover.py) to regenerate the entire subdivision in memory
  and compare it with the committed Lean sources (about ten minutes).
* [`audit.py`](audit.py) decodes the subdivision independently and checks every
  leaf with exact rational arithmetic (about ten minutes). It also tests the Pauli and matching
  identities, the article links and the rejection of invalid axiom reports.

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

For a new proof revision, update the revision in the packager (`REV`), in the paper
(`\proofrevision`, and the short hash and line range in Appendix A) and in the snapshot link
under **What Lean checks**. Then run `python3 make_arxiv.py --links` and repeat the checks
above. The check names any of these that is out of date.
