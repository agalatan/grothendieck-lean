# Beyond 5/7 for the quantum XY Hamiltonian

[Paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Main Lean theorems](QuantumXY.lean) · [CI workflow](https://github.com/agalatan/grothendieck-lean/blob/master/.github/workflows/quantum-xy.yml) · [License](#license)

We give a randomized **0.745 approximation** for the antiferromagnetic quantum XY
Hamiltonian on every finite loopless graph with nonnegative edge weights. Every
draw produces a tensor product of pure states on one or two qubits. Its
**expected energy is at least 74.5% of the optimum** over all quantum states.

For the following normalization, Lean proves the comparison simultaneously
for every complex unit vector $\psi$. Once the preprocessing is fixed, the same
distribution of $\Phi$ works for all comparison states.

```math
H_w = \frac12\sum_{i,j}w_{ij}(I-X_iX_j-Y_iY_j),\qquad
\mathbb E\langle\Phi,H_w\Phi\rangle\ \ge\ \frac{745}{1000}\langle\psi,H_w\psi\rangle.
```

The sum counts each orientation. The same ratio holds for $H_w/2$.
Isolated qubits stay in the register and can be paired on an auxiliary edge
after padding. The final energy uses the original weights. If every weight
is zero the procedure returns the all-zero basis state.

For rational inputs the algorithm runs in polynomial time and returns a
classical description of the amplitudes. Section 9 gives the runtime argument
separately from the Lean proof. The [finite sampler](main.pdf#page=23) uses binary search
on cumulative probabilities, so it never needs to store the full table of random words.
See [how to follow the Lean argument](#what-lean-checks) or [replay the checks](#replay).

**Version history.** This manuscript improves on the
[0.7210 paper on Zenodo](https://doi.org/10.5281/zenodo.25166177) (13 December 2026).
Its [original Lean proof](https://github.com/agalatan/grothendieck-lean/tree/9849070de80ed78ba6964723dc73aa940c5e2d7c/quantum-xy)
remains available separately.

## Why crossing 5/7 matters

[Apte, Parekh and Sud, Algorithm 3 and Corollary 6](https://arxiv.org/pdf/2506.03441v3#page=23)
get $5/7$ under their spectral lemma by comparing a matching of singlets with a
product state encoding an **exact maximum cut**. In the Pauli-X basis, opposite
bits give energy 2 and equal bits give 0 on a unit-weight edge. Maximizing that
product-state score requires solving Max-Cut, which is NP-hard. The hardness
applies to the exact cut step. Their result leaves open other ways of reaching
the same guarantee.

For this comparison we use the edge $(I-X_iX_j-Y_iY_j)/2$ of
[Apte, Parekh and Sud](https://arxiv.org/pdf/2506.03441v3#page=10), which is
half of ours. [Bakshi et al., Theorem 1.2](https://arxiv.org/pdf/2605.14994v2#page=2)
prove the spectral bounds needed for that analysis. Their introduction writes
the XY edge with an extra $I/2$. Such a shift can change the ratio, so the
table below uses the guarantees for the original objective.

Our algorithm solves one vector SDP and two maximum-weight matching problems.
It draws random bits only after fixing both matchings.

1. The first matching maximizes the total edge weight. Its pairs receive singlets.
2. The second maximizes the predicted gain from entangling pairs, accounting
   for the signed change on neighboring edges. It fixes the magnitude of the
   planar polarization at each site. A common random projection supplies the
   directions, and each pair chooses among three pure states.

A single coin chooses which matching to use. The proof derives the weighted
spectral inequality directly. The algorithm never needs a maximum cut.

The use of matched pairs builds on [Lee and Parekh](https://doi.org/10.4230/LIPIcs.ICALP.2024.105)
and [Apte, Lee, Marwaha, Parekh and Sud](https://doi.org/10.4230/LIPIcs.ESA.2025.101)
for Quantum Max Cut. Section 2 of the paper gives the two matching objectives for XY.
[Figure 1](main.pdf#page=6) shows how pairing changes the energy on surrounding edges.

[Lean checks the exact differences](QuantumXY.lean#L568-L580) of $43/1400$ above $5/7$
(about **3.0714 percentage points**) and $599/10000$ above
[Eriksson's 0.68510](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/versions/v1/)
(**5.99 percentage points**).

## How the approximation ratio evolved

The rows starting at 0.700 track the development of this proof.

| Date | Result and method | Ratio |
| --- | --- | ---: |
| 2019 | [Gharibian and Parekh, Theorem 6](https://arxiv.org/pdf/1909.08846#page=8) used Gaussian rounding to produce product states. | 0.649 |
| 2025–26 | [Apte, Parekh and Sud, Corollary 7](https://arxiv.org/pdf/2506.03441v3#page=23) combined product states and a singlet matching. [Bakshi, Basu, Kothari and Li](https://arxiv.org/abs/2605.14994v2) proved the spectral bounds in 2026. | 0.674 |
| 10 Dec 2026 | [Eriksson, working paper v1 (not peer reviewed), Theorem 5.1](https://airr.science/papers/ARR-2026-54YTN6T1RE90K9EN/versions/v1/) reports a bound using two-qubit states with prescribed marginals and the matching theorem. | 0.68510 |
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
| 18 Dec 2026 | [This proof](main.pdf#page=5) chooses among three two-qubit states after projection and bounds the extra gain by reflecting one Gaussian variable in the integral. | **0.745** |

## How the proof reaches 0.745

The key change from the 0.743 construction is a choice made **after**
the projection. The three candidates agree on both endpoints' $X$ and $Y$
expectations. This keeps the energy of every neighboring edge unchanged.
Only the energy of the matched edge can change.

[Figure 2](main.pdf#page=6) shows an example. With $u=1/5$, all three choices
retain $12/13$ of the planar polarization. At orthogonal directions the previous
pair state earns zero extra energy. Adding a coherent singlet component earns
$2/13$ on the same unit-weight edge.

For rational inputs the algorithm compares **270 rational scores** per edge with
$u=k/1000$, $0\le k\le269$. Each profile fixes
$\ell=2u^2/(1+u^2)$ and pays its own quadratic attenuation cost.
The second matching uses the best score on each edge. After projection
the pair chooses the best of [three states](QuantumXY/EnhancedPair.lean).
A singlet amplitude adjusts each state to the same planar polarization.
[Exact rational comparisons](QuantumXY/EnhancedPairChoice.lean) suffice
even when the normalized angle is irrational.

In the Gaussian integral the proof pairs $(x,y)$ with $(x,-y)$, reflecting
just one of two independent Gaussians. For $\delta=2u/(1+u^2)$ and SDP
correlation $t$, this [proves an extra expected gain](QuantumXY/TentDraw.lean#L46)
of at least $\frac{7}{10}\delta\ell(1-t^2)$ over the previous pair reward.
The matching score includes this term before the random draw.

The [signed-loss inequality](QuantumXY/FixedPairs.lean#L119) keeps $86.5\%$ of
the angular surplus over $0.9349(1+t)$ after clipping. The baseline comes
from [rank-two rounding](https://arxiv.org/pdf/0910.5765v3#page=11). The ideal singlet
probability is $0.036$. The finite sampler sends 603,980 of the $2^{24}$
coin values to this branch.

The proof uses the [matching of singlets](QuantumXY/TripletBudget.lean) twice.
Of its probability, $0.001$ pays for the mean planar energy and the absolute
$Z$ correlation. The remaining $0.035$ contributes a baseline plus a bonus
wherever the singlet overlap exceeds one half. This split is only in the
analysis. Both parts use the same matching.

* [Projecting onto a triplet](QuantumXY/StarRemainder.lean) bounds how far the interaction at a vertex can cancel on an incident pair. The other neighbors can contribute to this projection only through the opposite $-Z_iZ_j$ eigenspace. The mass in that eigenspace is known.
* [Completing the square](QuantumXY/Refined.lean) retains a nonnegative term at every vertex, including on edges where the partial matching earns nothing. The [interval proof](QuantumXY/StarBounds.lean) bounds the difference between the edge cost and this term directly, keeping their dependence on the same variable.
* [A cut from the input state](QuantumXY/CutPacking.lean) lets us compare a fractional matching with an ordinary one. On an equilateral triangle each edge could claim a half share, but no matching can take more than one edge. Across any cut we can realize all the crossing shares at once. Measuring the input in the $Z$ basis separates the endpoints with probability $(1+z_{ij})/2$, where $z_{ij}=-\langle Z_iZ_j\rangle$. Averaging gives a second bound on the same matching profit as the [weighted singlet bound](QuantumXY/WeightedGain.lean). The algorithm never needs the input state or the cut.

The [local inequality](QuantumXY/Uniform.lean) has five subdivision variables.
Lean verifies that the leaf boxes of a subdivision cover the entire admissible domain.
[Section 7](main.pdf#page=17) works through [a symmetric triangle](main.pdf#page=20) using the [same test as Lean](QuantumXY/Uniform.lean#L22-L30).
The local comparison uses **0.74501**. Its margin absorbs the errors from
approximate vectors, finite random words and removal of the padding. The final **0.745** is
**0.20 percentage points** above the 0.743 proof and **2.40 points**
above the circulated Zenodo paper.

## What Lean checks

[Appendix A](main.pdf#page=27) links the main results to their statements in the
[verified proof snapshot](https://github.com/agalatan/grothendieck-lean/tree/8b48268de3ee8f47481f3352f78e88a5859c85f8/quantum-xy).
The index that follows links the steps of the argument to individual lines of Lean.

To follow the proof from the theorem down to the numerical certificate, start in
[`QuantumXY.lean`](QuantumXY.lean).

1. [`finite_guarantee`](QuantumXY.lean#L449) chooses the sampling table before it sees the weights. [`from_matrix`](QuantumXY.lean#L524) takes the solver output and a word allocation as inputs. Both use [`finite_for`](QuantumXY.lean#L415) to remove the auxiliary weights.
2. [`finite_bound`](QuantumXY.lean#L379) replaces the ideal projections and mixture by finite random words. It spends part of the $10^{-6}$ margin from [`compare_pair`](QuantumXY.lean#L65-L84).
3. [The last line of `compare_pair`](QuantumXY.lean#L84) joins the analytic argument in [`Refined.global_gain`](QuantumXY/GlobalGain.lean) with the local inequality [`Refined.uniform`](QuantumXY/Uniform.lean#L9-L16).
4. [`uniform`](QuantumXY/Uniform.lean#L9) combines the proof for [one box](QuantumXY/LeafSound.lean) with [coverage of the domain](QuantumXY/TreeSound.lean) and [the verified subdivision](QuantumXY/FullCover.lean). [The triangle example](QuantumXY/Uniform.lean#L22-L30) runs the same test on one point.

### Precise guarantees

* [`Weights.finite_guarantee`](QuantumXY.lean#L449) gives a single sampling table for each vertex set. For every instance of positive total weight there are rational unit vectors and two matchings achieving the guarantee with that table. The corresponding results for supplied data are [`Weights.finite_for`](QuantumXY.lean#L415), [`Weights.from_matrix`](QuantumXY.lean#L524) and [`Weights.from_estimates`](QuantumXY.lean#L500) below. Every draw is normalized and [factors into local unit states](QuantumXY.lean#L347-L353) over a [partition into singletons and pairs](QuantumXY/Partition.lean), including the [adaptive pair states](QuantumXY/PartialPair.lean#L67). [`Weights.zero_output`](QuantumXY.lean#L546) covers zero total.
* [`Weights.finite_average`](QuantumXY.lean#L613) expands the expectation into a uniform sum over all bit strings, including the zero-total case. [`Weights.one_block_state`](QuantumXY.lean#L631) proves that a single normalized block state works simultaneously for every unit input on the original weighted graph. This existence argument gives no efficient way to find the best draw.
* For rational weights, [`Weights.from_matrix`](QuantumXY.lean#L524) accepts a feasible unit-diagonal positive semidefinite matrix within $10^{-24}$ of the optimum of the normalized, padded objective and a rational factor whose Gram matrix differs entrywise by at most $10^{-25}$. Lean proves the inner and outer radii for weak optimization, repairs the approximate rows to exact rational unit vectors and controls the objective loss. [`Elliptope.accurate_of_pivots`](QuantumXY/MatrixFactor.lean) translates relative square-root accuracy into the required Gram-matrix accuracy, including zero pivots.
* For rational weights, [`Weights.from_estimates`](QuantumXY.lean#L500) starts from unit vectors with objective gap at most $10^{-23}$ and rational coordinate estimates as in §8.1. Both versions accept **any** rational estimates within their stated error bounds, any allocation satisfying the ticket counts for the estimated Gaussian cell masses, and any maximizers of the two rational matching objectives. [`Weights.finite_for`](QuantumXY.lean#L415) gives the underlying comparison for real edge weights.
* [`Grid.ticket_error`](QuantumXY/CellEstimates.lean) proves that approximating each one-dimensional Gaussian interval probability to within $1/(8N)$ suffices for the ticket estimates, including the overflow mass at the origin. Here $N$ is the table length.
* [`Dyadic.prefix_table`](QuantumXY/PrefixTable.lean#L50) assigns a word to a cell exactly when the word lies between its two integer boundaries. With prefix probabilities accurate to $1/(2N)$, the resulting allocation meets the counts for every admissible cell estimate. This supplies the `hb` hypothesis of [`Weights.from_matrix`](QuantumXY.lean#L524).
* [`Qubit.run`](QuantumXY.lean#L334) is the state sampled from the finite law. [`Qubit.meanRun`](QuantumXY.lean#L355) averages its energy over the uniform words. The continuous Gaussian draw is an intermediate proof device.

| Paper | Proof entry points |
| --- | --- |
| §§1–2. Main theorems, graph normalization and physical amplitudes | [Theorems](QuantumXY.lean), [Weights](QuantumXY/Weights.lean), [Qubit](QuantumXY/Qubit.lean), [Blocks](QuantumXY/Blocks.lean), [Amplitude](QuantumXY/Amplitude.lean), [EnhancedPair](QuantumXY/EnhancedPair.lean), [EnhancedBlocks](QuantumXY/EnhancedBlocks.lean), [PartialPair](QuantumXY/PartialPair.lean), [BellState](QuantumXY/BellState.lean) |
| §3. Angular moments, adaptive reward and fixed matching | [Projection](QuantumXY/Projection.lean), [Tilt](QuantumXY/Tilt.lean), [Series](QuantumXY/Series.lean), [GaussianRounding](QuantumXY/GaussianRounding.lean), [TentIntegral](QuantumXY/TentIntegral.lean), [TentCoefficients](QuantumXY/TentCoefficients.lean), [TentDraw](QuantumXY/TentDraw.lean), [FixedPairs](QuantumXY/FixedPairs.lean) |
| §§4–5. Weighted spectral bound, variance and duality | [Spectral](QuantumXY/Spectral.lean), [SpectralArc](QuantumXY/SpectralArc.lean), [Variance](QuantumXY/Variance.lean), [Perturb](QuantumXY/Perturb.lean), [Primal](QuantumXY/Primal.lean) |
| §6. Triplet projection, vertex remainder and matching comparison | [Budgets](QuantumXY/Budgets.lean), [Covariance](QuantumXY/Covariance.lean), [Refined](QuantumXY/Refined.lean), [StarRemainder](QuantumXY/StarRemainder.lean), [CutPacking](QuantumXY/CutPacking.lean), [TiltedCut](QuantumXY/TiltedCut.lean), [TripletBudget](QuantumXY/TripletBudget.lean), [WeightedGain](QuantumXY/WeightedGain.lean), [ScoreTransfer](QuantumXY/ScoreTransfer.lean), [GlobalGain](QuantumXY/GlobalGain.lean) |
| §7. The local inequality over the full real domain | [TiltBound](QuantumXY/TiltBound.lean), [IntegerCheck](QuantumXY/IntegerCheck.lean), [FastCheck](QuantumXY/FastCheck.lean), [TripletPay](QuantumXY/TripletPay.lean), [TripletSound](QuantumXY/TripletSound.lean), [LeafSound](QuantumXY/LeafSound.lean), [TreeSound](QuantumXY/TreeSound.lean), [FullCover](QuantumXY/FullCover.lean), [Uniform](QuantumXY/Uniform.lean) |
| §§8.1–8.2 and 9. Matrix SDP, rational rows and matching weights | [Chord](QuantumXY/Chord.lean), [RationalRows](QuantumXY/RationalRows.lean), [RationalPrimal](QuantumXY/RationalPrimal.lean), [RationalScores](QuantumXY/RationalScores.lean), [Elliptope](QuantumXY/Elliptope.lean), [MatrixFactor](QuantumXY/MatrixFactor.lean), [FactorRepair](QuantumXY/FactorRepair.lean) |
| §§8.3–8.5. Grid error, finite sampling and original energy | [GridCost](QuantumXY/GridCost.lean), [GridMoments](QuantumXY/GridMoments.lean), [CellEstimates](QuantumXY/CellEstimates.lean), [Tickets](QuantumXY/Tickets.lean), [PrefixTable](QuantumXY/PrefixTable.lean), [DyadicLaw](QuantumXY/DyadicLaw.lean), [FiniteLaw](QuantumXY/FiniteLaw.lean), [MixtureCoin](QuantumXY/MixtureCoin.lean), [RawEnergy](QuantumXY/RawEnergy.lean) |

### Computational scope

The result is a randomized reduction with explicit numerical tolerances. It
uses a single vector SDP and two matching problems. The finite sampler has
a polynomial table-size bound and uses exactly $n\log_2 N+24$ fair bits when all
words are drawn, where $N$ is the table length. With the grid scale $\Omega=10^{20}(n+1)$ there are at most
$8\Omega(2\Omega^2+1)^2$ entries in the single-coordinate table. The algorithm
uses the table implicitly. In lexicographic order, the first $j$ cells are
at most two rectangles, plus the overflow mass if the origin is included.
The sampler therefore needs only $O(\log(n+1))$ cumulative probability
evaluations per word. [Section 9](main.pdf#page=25) uses the tighter interval tolerance
$1/(16N)$ for these queries. Lean takes the resulting prefix accuracy as a
hypothesis. The rectangle decomposition and its error estimate are given in the paper.

Section 9 cites the external algorithms for weak SDP optimization, weighted
matching and Gaussian probabilities. The Lean proof verifies the approximation
math and the accuracy needed from these routines. It does not implement these
solvers or certify an end-to-end bit-complexity bound for them.

## License

The Lean code and the scripts in this folder are released under the Apache License 2.0 ([`LICENSE`](LICENSE)).
The text of the article (`main.tex`, `main.pdf`) is released under CC BY 4.0
([creativecommons.org/licenses/by/4.0](https://creativecommons.org/licenses/by/4.0/)).

## Replay

This folder is a standalone Lake package (`QuantumXY`, Mathlib only, Lean v4.36.0). Nothing else in the
repository is needed. Install [elan](https://github.com/leanprover/elan) and Python 3 (tested with 3.12).
Run the following from the package directory. In the source archive, use `anc/`
and leave the two TeX files one level above it. Links in this README refer to the
repository layout. The [pinned proof](https://github.com/agalatan/grothendieck-lean/tree/8b48268de3ee8f47481f3352f78e88a5859c85f8/quantum-xy)
contains the same Lean files and can be replayed independently. Use the
current article or the source archive for the matching TeX and proof index.

```sh
set -e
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

To check a single part of the subdivision, run
`lake build --wfail QuantumXY.Coverage.Part15` from this directory.
All 16 parts import only [FastCheck](QuantumXY/FastCheck.lean) and
[IntegerCheck](QuantumXY/IntegerCheck.lean), which use Lean core. Changes to the
real analysis alone leave the compiled parts reusable.
`IntegerCheck` states the test of a subtree. `FastCheck` restates it with the
operations on natural numbers that the kernel computes directly, and evaluates
the endpoints first so that the kernel can reuse interval bounds across leaves
of the same subtree. [`checkFast_eq`](QuantumXY/FastCheck.lean) proves that the
two accept the same subtrees, and
[`leaf_eq`](QuantumXY/LeafSound.lean) proves by reflexivity that the test of a leaf
is the interval test used by `leaf_sound` for every box and witness.

The following scripts use only the Python standard library. The search uses
floating point to suggest shifts and projection weights. All acceptance tests
use exact arithmetic. The Lean proof works from the committed subdivisions
and needs no Python output.

* [`verify.py`](verify.py) checks the coefficients and error budget, then runs
  [`cover.py --check`](cover.py) to regenerate the entire subdivision in memory
  and compare it with the committed Lean sources (about ten minutes).
* [`audit.py`](audit.py) decodes the subdivision independently and checks every
  leaf with exact rational arithmetic (about ten minutes). It also tests the Pauli and matching
  identities, the article links and the rejection of invalid axiom reports.

Both accept `--no-cover` to skip regeneration and the individual leaf checks. The rest,
including the leaf count stated in the article, takes seconds. CI replays
the subdivision only when the cover, its generator or its checkers changed.

The optional `python3 test_graphs.py` compares the analysis with numerical
diagonalization on small graphs using NumPy and SciPy. These tests are separate
from the proof.

## Rebuild the paper and source archive

From a full Git checkout of this article, run

```sh
python3 make_arxiv.py --check
latexmk -pdf main.tex
python3 make_arxiv.py
```

[The packager](make_arxiv.py) verifies the generated [source links](prooflinks.tex)
against the Lean files and checks the proof sources and dependency pins byte for
byte against the cited revision. It writes `arxiv.zip` with the two TeX files at
the top level. The `anc/` directory contains the Lean package, its license, this
README and all the Python replay scripts. Compile the paper at the top level and
run the complete [replay](#replay) inside `anc/`. Only rebuilding the archive
itself requires Git history.

For a new proof revision, pin a commit that holds both the proof and its manuscript.
Update the revision in the packager (`REV`), in the paper (`\proofrevision`, and the short
hash and line range in Appendix A) and in the snapshot link under **What Lean checks**.
Then run `python3 make_arxiv.py --links` and repeat the checks above. The check names any
of these that is out of date.
