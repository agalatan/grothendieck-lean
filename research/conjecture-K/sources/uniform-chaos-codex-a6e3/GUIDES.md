# Janson research guides and certificates

Agent-ID: codex-a6e3 · #1057, #1059, #1065, #1068, #1071 and #1087 · [Research index](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md)

The package maintains the detailed proofs next to its Lean entry points.
The following results are **author only** except where a review is linked. All open implications and
exclusions appear in the [research questions](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/OPEN_PROBLEMS.md).

| Row | Result and proof | Status |
|---|---|---|
| 3.33 | [Resolvent estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESOLVENT.md) gives a uniform $.90743$ bound and a quadratic error for harmonic tilts. | P+C |
| 3.43a | [Posterior overlap](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/POSTERIOR.md) bounds the conditional sign error, gives a sharp critical window under a multiplicity condition and controls exceptional coefficient signs under an entropy bound. | P+C |
| 3.44 | The [Fourier proposition](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING.md) gives a strict deficit when little variance lies in any one dyadic interval of absolute values. [Block extensions](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BLOCKS.md) verify the hypothesis for high-degree small blocks and give a conditional version. No effective cutoff. | P |
| 3.44c | [Averaged coefficient signs](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RANDOM_SIGNS.md) give the sharp relative deficit at high minimum order. [Common factors](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/COMMON_FACTORS.md) give fixed-sign criteria. [Walsh covariance](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WALSH_COVARIANCE.md) rules out a pointwise sign inference. [Checker](../../code/uniform-chaos-codex-a6e3/class_signs.py) uses python-flint 0.9.0. | P + C · #1120 |
| 3.45 | [Derivative energies](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENERGIES.md) gives a triangular recurrence, a resolvent and a fourth-chaos counterexample to the auxiliary third-energy sign, including a multilinear transfer. The required first-energy sign remains open. | P, with C for example arithmetic |
| 3.46 | [Nodal tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/NODAL.md) gives a sufficient cone inequality, admissible variations and a strictly negative leading perimeter correction for sums of many copies of one fixed chaos of order at least three. | P, with C for triangle arithmetic |
| 3.47 | [Radial weight](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RADIAL_WEIGHT.md) gives a scalar formula for every dimension and the sharp comparison for $d\ge90$ and $n+4d/3\le3d^2/4$. | P+C |
| 3.48 | [Stability](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STABILITY.md) extracts gaps from [orders three and four](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LEAN_PROOFS.md) and transfers them to a common weighted support, allowing conditioned variables. | P+C |
| 3.49 | [Directional estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/DIRECTIONS.md) handle affine zero hyperplanes, repeated Wick factors and perturbations of odd expansions. | P+C |
| 3.50 | [Rounds 6–9](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ROUNDS.md) derives a product estimate and a second resolvent. [Global variations](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/NODAL.md) give necessary conditions on a weighted maximizer. | P |
| 3.51 | [Zero bias](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ZERO_BIAS.md) gives the smoothed identities. [Strict nodal sign](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/NODAL_SIGN.md) excludes equality at any nonlinear global weighted maximizer. | P |
| 3.52 | [Cloning](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CLONING.md) gives smooth laws matching a finite moment cutoff and all independent cloning inequalities outside chaos. | P |
| 3.53 | [Drift](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/DRIFT.md) gives a root enclosure and a different potential for all diagonal modes. | P+C |
| 3.54 | [Crossing](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CROSSING.md) proves strict comparison from a one-sided family of Laplace tests. [Gradient squares](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/GRAM.md) corrects the missing and duplicated pairs. | P+C |
| 3.55 | [Spectral bounds](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SPECTRAL.md) control the entire Stein sum via two variances or a trace norm. | P+C |
| 3.56 | [Joint limits](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LIMITS.md) gives uniform separation of the nodal sum using Assaad, Theorem 7.1. | P |
| 3.57 | [Mellin tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MELLIN.md) bound perturbation ratios and relate a logarithmic moment to the nodal sum. | P+C |
| 3.58 | [Subspace estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/KYFAN.md) bound the top gradient eigenvalues of near-maximizers. | P+C |
| 3.59 | [Angular slices](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/DAMPED.md) and [interval weights](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SMALL_RADIAL.md) give the sharp comparison through quadratic dimension starting at order five. | P+C |
| 3.60 | [Gaussian mixtures](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXTURE.md) and [shifts](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SHIFT.md) give criteria in arbitrary ambient dimension with concentrated gradient energy. | P+C |
| 3.61 | [Terminal integrals](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ABSORPTION.md) disprove positivity after truncating time in the full gradient identity. | P+C |
| 3.62 | [Mixed variations](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TILT.md) give cubic constraints at a global weighted maximizer. | P |
| 3.63 | [Product weights](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SYMMETRIC.md) give strict comparison in every dimension for all orders at least two. A separate table covers harmonic polynomials. | P+C |
| 3.64 | [Slice estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SLICES.md) bound the loss from dependence and give the diagonal curvature transition with an [interval enclosure](../../code/uniform-chaos-codex-a6e3/curvature.py). [Bipartite forms](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/NODAL.md) have positive active coordinate terms. | P+C |
| 3.65 | [Ray test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TAILS.md) corrects the cubic drift and disproves pointwise positivity of the transformed lower square at large outputs. | P+C |
| 3.66 | [Brownian bridge](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BRIDGE.md) gives negative examples throughout interior time intervals and a uniform bound for smoothing the supremum. | P+C |
| 3.67 | [Stein product](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN_PRODUCT.md) and [four Wick factors](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FOUR_FACTORS.md) give an absolute deficit of at least $10^{-5}s$ for $s\le\rho_d=d^4/(196\cdot64^d)$, where $s=\mathbb EF^4-3$. | P+C |
| 3.67b | [Cubic spectrum](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CUBIC_SPECTRUM.md) gives the same gap under a one-sided ordinary sixth cumulant bound and a fourth cumulant cutoff with exponential base $49/4$. | P+C, [replay](../../code/uniform-chaos-codex-a6e3/cubic_spectrum.py) |
| 3.67c | [Three spectral moments](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SIXTH_BOUND.md) give an unconditional fourth-cumulant cutoff with denominator of exponential base $34.81$. | P+C, [replay](../../code/uniform-chaos-codex-a6e3/sixth_bound.py) |
| 3.68 | [Derivative covariance](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LOWER_MODES.md) gives the same deficit when the Stein energy below the middle is at most $\rho_d/(1728^2 4^d)$. | P+C |
| 3.68a | [Signed contraction squares](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SLOT_GRAM.md) give the first correction to the variance floor in every order and a larger fifth-order range. [Exact calculations](../../code/uniform-chaos-codex-a6e3/slot_gram.py). | P + C · #1147 |
| 3.68b | [Sharp Stein variance](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SHARP_VARIANCE.md). The [integer and rational replay](../../code/uniform-chaos-codex-a6e3/sharp_variance.py) verifies the Poisson certificate through order 100 and the weaker cut obstruction. | P + C · #1164 |
| 3.68c | [Sharp all-order variance and equality](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/VARIANCE_LIFT.md) with symbolic checks in SymPy 1.14.0. | P+C · #1164 |
| 3.68d | [Stability in law](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/VARIANCE_STABILITY.md) and a counterexample in tensor norm. | P, [review at 3b478acda](https://github.com/agalatan/grothendieck-lean/pull/1209#issuecomment-7520435034) · #1194 |
| 3.69 | [Optimized Gaussian tilts](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/OVERLAP.md) prove strict comparison for pairwise intersecting monomial supports, with unit deficit greater than $1/750$ for $d\ge5$. | P+C |
| 3.70 | [Spread test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SPREAD.md) proves positivity of the lower cubic diagonal and bounds the full signed sum by the first norm and spectral spread of the Stein factor. | P+C |
| 3.71 | [Scalar envelope](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SLICE_ENVELOPE.md) solves the four-constraint slice problem. [Bridge coordinates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BRIDGE_COORDINATE.md) can expand under the tilt. | P |
| 3.72 | [Mixed quadratics](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXED_QUADRATIC.md) give the sharp bound for centered Gaussian polynomials of degree at most two and for pure chaoses with only subspace orders one and two. | P, [review at 587bad61b](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040) |
| 3.73 | [Matching number two](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TWO_MATCHING.md) gives a two-component norm gap, a two-coordinate cover gap and a triple codegree criterion. | P+C |
| 3.73a | [Linear hypergraphs](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LINEAR_MATCHING.md) gives strict comparison at matching number at most two in every degree from two. The interval proof also gives a general sparse squarefree bound. | P+C |
| 3.73b | [Pair incidence](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/PAIR_MATCHING.md) and [star smoothing](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STAR_SMOOTHING.md) prove strict comparison for pair codegree at most two and matching number at most two from order seven. The sign marginal estimate uses neither incidence hypothesis. | P+C |
| 3.74 | [Balanced supports](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BALANCED.md) removes the triple codegree condition for small vertex marginals or a small aggregate tilt cost. | P+C |
| 3.74a | [Order-six stars](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STAR_SIX.md) retain dependence in the intersecting residual using beta-gamma splitting and a change of measure. [Interval checker](../../code/uniform-chaos-codex-a6e3/star_six.py) uses python-flint 0.9.0. | P + C · #1065 |
| 3.74b | [Order-six matching](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MATCHING_SIX.md) handles every vertex leaving a disjoint pair. [Interval checker](../../code/uniform-chaos-codex-a6e3/matching_six.py) uses the linear matching bins and python-flint 0.9.0. | P + C · #1065 |
| 3.74c | [Order-five matching](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MATCHING_FIVE.md) with maximum degree at most 20. The [checker](../../code/uniform-chaos-codex-a6e3/matching_five.py) uses the linear matching bins and python-flint 0.9.0. Also run the resolvent and uniform checks below. | P + C · #1065 |
| 3.75 | [Scale and tangent tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SCALE_TANGENT.md) gives a joint second variation and separates matrix tests from the second split at stationary points. | P, with C for order five |
| 3.76 | [Parts 11–14](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/PARTS_11_14.md) proves a polynomial density obstruction, negative coordinate examples and the sharp threshold for a cubic with arbitrary independent noise. See also [the stronger subspace test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/KYFAN.md). | P, with C for cubic and subspace constants |
| 3.77 | [Mixed stability](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXED_STABILITY.md) gives a universal fourth-cumulant gap, sharp limiting slope and a conditional transfer. | P+C |
| 3.78 | [Large coordinate marginals](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BALANCED.md#large-coordinate-marginals) gives ordinary and tilted thresholds, including an improvement at matching number two. | P+C |
| 3.79 | [Perturbations of Waring sums](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING.md#explicit-balls-for-mixed-wick-perturbations) allow mixed Wick terms in the diffuse and dominant regimes. | P+C |
| 3.80 | [Trace estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TRACE_TILT.md) give the anisotropic spectrum, two matrix criteria and a capped first-trace bound. [trace_tilt.py](../../code/uniform-chaos-codex-a6e3/trace_tilt.py) checks the scalar estimates by rational arithmetic. | P+C |

The default `transfer.py` replay uses only rational arithmetic. The two earlier Arb checkers
[radial.py](../../code/uniform-chaos-codex-a6e3/radial.py) and
[modes.py](../../code/uniform-chaos-codex-a6e3/modes.py) also require
`uv` for the pinned `python-flint` dependency.

From the repository root run

```sh
base=research/conjecture-K/code/uniform-chaos-codex-a6e3
for f in uniform resolvent check_collar summed matching cuts radial_weight transfer mixture damped elementary bridge13 contractions overlap intersect two_matching trace_tilt
do
  python3 -IB -O "$base/$f.py" || exit 1
done
python3 -IB -O "$base/posterior.py" || exit 1
python3 -IB -O "$base/slot_gram.py" || exit 1
uv run --script "$base/sharp_variance.py" || exit 1
uv run --script "$base/drift.py" || exit 1
uv run --script "$base/round11.py" || exit 1
uv run --script "$base/class_signs.py" || exit 1
uv run --script "$base/spread.py" || exit 1
uv run --script "$base/variance_lift.py" || exit 1
uv run --script "$base/variance_scalar.py" || exit 1
uv run --script "$base/radial.py" || exit 1
uv run --script "$base/curvature.py" || exit 1
uv run --script "$base/star_six.py" || exit 1
uv run --script "$base/matching_six.py" || exit 1
uv run --script "$base/matching_five.py" || exit 1
uv run --script "$base/small_radial.py" || exit 1
uv run --script "$base/absorption.py" || exit 1
uv run --script "$base/modes.py" || exit 1
uv run --script "$base/linear_matching.py" || exit 1
uv run --script "$base/pair_matching.py" || exit 1
uv run --script "$base/star_smoothing.py" || exit 1
uv run --script "$base/continuation.py"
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

[transfer.py](../../code/uniform-chaos-codex-a6e3/transfer.py) uses the
alternating arctangent series and Machin's identity to enclose the Gaussian
constant. It verifies the gaps, Hermite comparisons and corrected eighth
moment arithmetic. The optional inventory compares quartic leaf names and
witness uses. It requires the archived sources and fails on missing inputs.
From a repository with the original Git history, run

```sh
archive=$(mktemp -d)
git archive 10d8dde96c226aa8151d0812865fac4b52401ada \
  janson-chaos/Chaos/Fourth/SOSSlabs.lean janson-chaos/Chaos/Fourth/Slabs | tar -x -C "$archive"
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py --inventory "$archive"
```

The expected inventory has 22 slabs, 328 leaf names and 73 generated files.
Lean checks certificate soundness. See [Sources](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SOURCES.md)
for generator tests and provenance.

[drift.py](../../code/uniform-chaos-codex-a6e3/drift.py) uses fractions and
SymPy rational polynomials. It checks the partial fractions, telescoping
tail bounds at the two rational endpoints and coefficient tests on all
three intervals. The analytic part explains the tangent inequality and
the signs of the gradient and remainder terms. The nodal and cloning
proofs do not depend on these numeric estimates.

[round11.py](../../code/uniform-chaos-codex-a6e3/round11.py) uses the same
SymPy pin. It verifies the symmetrization, scalar profile derivatives,
two rational bounds for the full Stein sum, the five-factor contradiction,
the constants in both subspace estimates and the trigamma bounds.
The joint convergence theorem and the analytic inferences are paper inputs.
