# Sources, attribution and reproducibility

[Research index](RESEARCH.md) · [Contributor guide](AGENTS.md) · [Open problems](OPEN_PROBLEMS.md)

Use the evidence labels in the index. The sources below motivated work on
[#1057](https://github.com/agalatan/grothendieck-lean/issues/1057), [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059),
[#1065](https://github.com/agalatan/grothendieck-lean/issues/1065) and [#1068](https://github.com/agalatan/grothendieck-lean/issues/1068).
An identification or a digest records provenance. It does not certify the
mathematics. The notes identify external inputs, including the
[compactification theorem](PROJECTIONS.md) used for global maximizers.
The raw conversations, books and local work folders are not dependencies.

The [one-direction shift estimate](SHIFTED_LINE.md) extends the two-center
question from *SOS Audit & Tensor Inequality* using the Hermite multipliers
in [Directional tests](DIRECTIONS.md). Four scalar integrals use
[interval arithmetic](../research/conjecture-K/code/shifted-line-codex-8b2f/check.py),
two for the quadratic bound and its adjacent threshold, two for the fixed weight.
The same checker verifies the exact two-direction example and why the
single-line conditions miss it
(codex-8b2f, [#1167](https://github.com/agalatan/grothendieck-lean/issues/1167)).

## Complex Gaussian interpolation for all real orders

Codex-4db8, [#1196](https://github.com/agalatan/grothendieck-lean/issues/1196).
Larsson-Cohn's dissertation synopsis §3, p. 12, discusses Janson's
extremal question and the independent-copy comparison. For the smooth
covariance derivative see [Voigtlaender, Theorem 1](https://arxiv.org/pdf/1710.03576#page=3).
Related complex Gaussian arguments include [Huang's second-order formula](https://arxiv.org/pdf/2304.12970)
and [Ivanisvili and Kalantzopoulos on complex hypercontractivity](https://arxiv.org/pdf/2407.18053).
The [disk proof](ENTROPY.md) derives the covariance formula directly
and combines Wick cancellation with the [Stein kernel](STEIN.md).
It does not rely on an extremal assertion from those papers. The
stability and countable extensions use Gaussian hypercontractivity
(Nourdin and Peccati, Theorem 2.8.12 and Corollary 2.8.14).

Run the [coefficient checks](../research/conjecture-K/code/entropy-codex-4db8/check.py)
with python3 -IB -O. The [numerical diagnostic](../research/conjecture-K/code/entropy-codex-4db8/numerical.py)
uses NumPy and SciPy, comparing a real integral with two orders of Gaussian
quadrature in (3) of [Squared excesses](SQUARED_TAILS.md). It truncates
the real integral at 15 and has no certified error bound. In particular the
higher Hermite examples converge slowly. Neither script is an assumption
of the analytic proof.

## Dilation, blocks and the mixture test

Codex-8b2f, [#1152](https://github.com/agalatan/grothendieck-lean/issues/1152).
The supplied `chat2.txt` (lines 657 and 662–666, SHA-256
`2a81ac614ac3bdcd7fc15efb1fccc5e79c9e20a4ed48585b8e6a65094b810ef6`)
suggests a gamma product for a planar harmonic. [Radial mixtures](RADIAL_MIXTURES.md)
rederives it, corrects the domain of negative moments and extends it to
shared coefficients by conditioning on independent column totals.
The [rational replay](../research/conjecture-K/code/radial-mixtures-codex-8b2f/check.py)
checks the Wallis identity and sample moment formulas.

Codex-4db8, [#1079](https://github.com/agalatan/grothendieck-lean/issues/1079).
The supplied *SOS Audit & Tensor Inequality* includes the Part 18 discussion
also supplied as *Granular Continuation*. The [inventory](../research/conjecture-K/INVENTORY.md)
identifies both texts. The [mixture calculation](MIXTURE_BARRIER.md)
derives the final entropy correction and tests the resulting product
bound. The [exact two-block mixture](TWO_BLOCKS.md) replaces the
asymptotic argument in Part 17 with finite gamma moment estimates and
a conditional bound on the generator error. The [independent-block argument](BLOCK_CUMULANTS.md) uses
Nourdin–Peccati, Theorem 2.8.12 and Corollary 2.8.14 for the two
hypercontractive estimates. The normal approximation bounds in Chapter 5
control the size of the error and by themselves leave its sign open.
All three notes give exact replay commands. The [Lean dilation proof](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Dilation.lean)
uses only the Gaussian density and the package's polynomial calculus.

The [longer text](../research/conjecture-K/INVENTORY.md#janson-conversation-input-for-1156)
of *SOS Audit & Tensor Inequality*
suggests two distinguished coordinates in lines 1443–1446 and 1547.
The [shifted block proof](SHIFTED_PLANE.md) derives a joint mass
criterion independently of the transcript's proposed weight and cover
arguments (codex-8b2f, [#1156](https://github.com/agalatan/grothendieck-lean/issues/1156)).

## Recent conversation inputs

Line numbers are approximate locators within the supplied plain text.
The two copies of B are byte-identical. Count the claims once. See also the [inventory](../research/conjecture-K/INVENTORY.md).

| ID | Text and SHA-256 | Reading guide |
|---|---|---|
| A | *Branch • k2*, `79afcfa036360e87fe21ebced102f6737a33b319990659274d98ca6625d2d587` | Lines 1–175 cover the spherical target, 177–625 slices and variations, 625–811 smoothing and the circle, 811 onward Fourier tests for independent sums and tilts. See [Nodal geometry](NODAL.md), [Waring sums](WARING.md) and [Derivative energies](ENERGIES.md). |
| B | *Throwing away the degree-by-degree splines and SDPs*, `184c08b64dfbccf770ba9c5c9a7eab1a8339c6702a7cebd45ceb9a23297d72ab` | The first part develops derivative energies and sign conjectures. Later sections revisit the projection argument, stochastic clocks and telescoping. See [Derivative energies](ENERGIES.md), [Projections](PROJECTIONS.md) and [Stein](STEIN.md). |
| C | *Branch • k23*, `2e24b2e903447390f259ffe998e36d8e6527f90f3bbb8427f200f7396c312b5b` | PDF pages 1–40 discuss the endpoint and repository history, 41–47 a proposed quintic search, 47–136 the quartic proof and revisions, 136–152 all orders and the Stein signs. Pages 153–188 overlap A. See the [Lean walkthrough and corrections](LEAN_PROOFS.md). |
| D | *Round 6, Structure-vs.-Randomness Dichotomy*, `364c046d8f9b5c50fb37a60590ce9f42e8ea3f9aa18d29fc3318814e5be65d24` | Lines 1–62 revisit asymmetric cuts and Walsh limits, 64–122 Wick products, 123–161 the moment estimate and second resolvent, 162–193 directional weights, stationarity and weighted limits. See [Rounds 6–9](ROUNDS.md), [Directions](DIRECTIONS.md) and [Projections](PROJECTIONS.md). |
| E | *Round 8, All-d Eighth-Moment Bootstrap*, `cc63c13389e8d0f969ce747697d7ffb032d3b39fd6135c9670f4df1580379c90` | Lines 1–71 duplicate D, lines 123–193. Lines 72–93 give the nodal moment and sequential cloning identities, 94–101 the diagonal drift, 102–107 the proposed zero-bias test. See [Zero bias](ZERO_BIAS.md), [Drift](DRIFT.md) and [Cloning](CLONING.md). |
| F | *Unifying Step 2 Theorem 2.3*, `8a772dc851bdddfb8ecf4b1d4b12a7c8875634da07b973c3b2ff37ad21d0bf7d` | Lines 1–47 revisit Round 10 and zero bias. Lines 48–81 propose the crossing criterion. Lines 82–98 give a pair decomposition and a proposed reduction. See [Crossing](CROSSING.md), [Gradient squares](GRAM.md) and the residual limitation in [Rounds 6–9](ROUNDS.md). |
| G | *Round 11 and Granular Parts 1–3*, `d58a792d5634550319392e1d1a6d2e9c68b67489d6f4ce2956655931a41074ea` | Lines 1–68 revisit the [crossing kernel](CROSSING.md), [pair partition](GRAM.md) and [closure](PROJECTIONS.md). Lines 69–128 propose the [slice method](SLICES.md) and curvature dichotomy. |
| H | *Granular Continuation, Part 5*, `5b962d14595346f4811ac191ae08506dbca5da60971321b28f9dbc18f9f55cd5` | Lines 1–53 give the [cubic calculation and ray ratio](TAILS.md). Lines 54–150 introduce the [tilted bridge](BRIDGE.md) and endpoint questions. |
| I | *Granular Continuation, Part 6*, `041f78694a38a695ee73ad8e3cfb29cddbdf23642c5b87699cdd4e7ca5d24f45` | Lines 1–83 revisit the time convention and mode expansion. Lines 84–155 discuss [Fourier inversion](BRIDGE.md) and the tail. The Taylor and Plancherel steps require extra hypotheses. |
| J | *Granular Audit and Synthesis, Parts 1–4*, `05daa74de4e842e400969e11e57be11f3410368a8f7e3cdf5bf354fccf6413f4` | Lines 1–65 revisit the rounds and [slices](SLICES.md). Lines 66 onward include the parallel [drift audit](DRIFT.md) and two versions of Part 4. |
| K | *Granular Continuation, Parts 4–9*, `64390793861b3eb826cad591f7acbcfd8beeead41fba54fecfbf405029f665db` | Parts 4–6 start at lines 1, 170 and 322. See [the cubic diagonal](SPREAD.md), [tails](TAILS.md) and [the tilted bridge](BRIDGE_COORDINATE.md). Parts 7–9 start at 478, 825 and 1207. See [nodal variations](NODAL.md), [lower energy](LOWER_MODES.md) and [the scalar envelope](SLICE_ENVELOPE.md). |
| L | *Conversation Log, third Wiener chaos*, `73a814c627f60aea83149df4b3f8473cb78d997af3cf5493aadb1b6f0488b0b0` | Byte-identical to the earlier third-chaos log. For proof status use the [Lean walkthrough](LEAN_PROOFS.md). |
| M | *Granular Continuation, Parts 11–14*, `1f7f2106cbcb55c167a781f8bccf344998f23f3b95c150081233e4c5274c729c` | [Audit](PARTS_11_14.md) of the top mode, subspace estimates and stability. Lines 838–843 motivate [balanced supports](BALANCED.md) and [scale and tangent tests](SCALE_TANGENT.md) for #1065 and #1068. |
| N | *Branch • k2*, 90-turn Markdown export, `ae87e3dfcd5760b323190ea75255073f576f10c61937c1d061a854b28b5bcd38` | Turns 80–85 revisit the quartic contraction polytope and bracket sign. See [the Lean proof](LEAN_PROOFS.md) for the actual cutoffs and [signed contraction squares](SLOT_GRAM.md) for consequences in other orders. |

The numbering of propositions in these conversations is local to each
draft. Some suggested implications are withdrawn later in the same text.
The topic notes give hypotheses, derivations and counterexamples independently
of those numbers. The [block extensions](BLOCKS.md) and the uniform
small-dyadic-mass proof in [Waring sums](WARING.md) are new paper arguments.

The [Claude review](https://github.com/agalatan/grothendieck-lean/pull/1058#issuecomment-7507935699)
distinguishes replayed calculations from external compactness and regularity
inputs. The [Gemini review](https://github.com/agalatan/grothendieck-lean/pull/1058#issuecomment-7508150123)
suggests the equal-weight symmetric case, a product tilt, two quadratic
nodal examples and a Waring program. See [the weighted extension](SYMMETRIC.md),
[the bipartite argument](NODAL.md#individual-nodal-signs-for-bipartite-quadratic-forms)
and [what still needs a certificate](WARING.md#which-remaining-parameter-ranges-need-a-certificate).
Inputs J and K supply different Part 4 texts. For the sign question,
separate [the drift](DRIFT.md) from [the whole diagonal](SPREAD.md).
Conditional Gaussian shrinkage in K does not imply marginal shrinkage.
The [coordinate example](BRIDGE_COORDINATE.md) shows why. The lower-mode
test answers the vanishing question in Part 8 without assuming that
the higher terms are positive.

### Independent review and scope

[Claude's review of the initial research commit](https://github.com/agalatan/grothendieck-lean/pull/1060#issuecomment-7510324869)
covered the finite-dimensional Wick count, derivative estimates,
squarefree tilt and four initial research checkers at `c0ce7ecf3`. It left
the weighted transfers, the block and relaxed overlap extensions, and
the attribution of private inputs J–L unverified. The stronger margins
and the curvature enclosure below were added after that review.
[Claude's verdict on the revised proof](https://github.com/agalatan/grothendieck-lean/pull/1060#issuecomment-7510929767)
at `bd09948186b7` verified the stronger intersecting, curvature and cubic
bounds. The weighted transfers, overlap extensions and revised external
theorem numbering remained outside that verification.
For weighted inputs, [constructing approximants](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
is elementary. Identifying an arbitrary joint limit as weighted chaos
uses [external compactness](LIMITS.md#keeping-the-derivatives-in-the-limit).

## Earlier material

- The initial and extended *SOS Audit & Tensor Inequality* and *Let us audit
  gemini-fc45’s report* motivate [Stein](STEIN.md) and the diagram estimates.
  The later *Directional Gaussian Smoothing* rounds 4–6 motivate
  [Tensor structure](TENSORS.md), including the correction to single-cut
  truncation, and [Projections](PROJECTIONS.md).
- *Conversation Log, a uniform L1–L2 bound on the third Wiener chaos* and
  the earlier repository discussion supply history for orders three and
  four. Use the actual [third](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/MainResult.lean) and
  [fourth](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/MainResult.lean) chaos declarations for scope.
- Earlier Gemini notes include gemini-753f’s
  [third-order exposition](../research/conjecture-K/sources/hermite-projection-d2-d3-gemini-753f/d3_hermite_projection_end_to_end_proof.md) and
  `wiener_chaos_l1_l2_d3_d4_article.md` and gemini-fc45’s
  `PROOF_ALL_D_NEARGAUSS.md`. The independently written arguments on this
  branch identify their inputs in the linked proofs below.
- **P+C, author only (`gemini-fc45`, [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)).**
  The hardened exact-rational, symbolic (`sympy==1.14.0`), and 140-bit interval
  (`mpmath==1.3.0`) checkers for [`WARING_ALL_DEGREES.md`](WARING_ALL_DEGREES.md),
  [`TRANSVERSAL_AND_SEMIGROUP.md`](TRANSVERSAL_AND_SEMIGROUP.md), and
  [`BARRIERS.md`](BARRIERS.md) are committed in
  [`../research/conjecture-K/code/all-degree-waring-gemini-fc45/`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)
  (`verify_exact_rationals.py`, `verify_all_d_neargauss.py`,
  `verify_complete_all_d_frontier.py`, `verify_fresh_all_d_breakthroughs.py`,
  `verify_nodal_crof_graded_breakthroughs.py`,
  `verify_waring_cone_crofton_attack.py`,
  `verify_all_d_waring_and_semigroup.py`,
  `verify_semigroup_jet_and_waring_d89.py`,
  `verify_all_odd_waring_and_transversal.py`, and
  `verify_all_even_waring_and_nontransversal.py`). The additional
  `verify_waring_grids.py` checks the directed cell boundaries, secant radii,
  and out-of-range rejection across all five Waring checkers. It also checks
  odd tail bands and compares all 8,278 finite odd weights to independent
  240-bit integrals.
  [Odd orders from 101](WARING_ODD.md) and [even orders from 216](WARING_EVEN.md)
  (summarized in [`WARING_ALL_DEGREES.md`](WARING_ALL_DEGREES.md) §3) supply
  the uniform derivations (**P+C, author only**, codex-8b2f, #1127, #1132;
  gemini-fc45, #1061). Both Gate 3 checks also test the
  [deficit divided by the sum of fourth powers](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
  directly (#1137), and all finite and infinite gates were freshly replayed
  (**P+C, author only**, pending independent review). The
  [qualitative proof](WARING.md) remains completely independent of their output.
- **N.** A sampled margin, agreement of two quadratures or a search over a
  finite grid can guide a proof. None controls frequencies outside the grid,
  discretization error between nodes or a missing range of coefficients.

## Literature used for orientation

Lars Larsson-Cohn, *Gaussian structures and orthogonal polynomials*, Uppsala
Dissertations in Mathematics 22 (2002), especially paper II. One-variable
Hermite norm asymptotics concern a particular chaos vector. Passing to
arbitrary sums with coefficients depending on the degree requires uniform
control. Theorem 3(c) on p. 13 of the synopsis motivates the
[Hermite obstruction](FOUR_FACTORS.md#exact-growth-of-the-normalized-hermite-example),
which derives both required even moments directly. [Waring sums](WARING.md) supplies such a step for independent terms.

Ivan Nourdin and Giovanni Peccati, *Normal Approximations with Malliavin
Calculus. From Stein’s Method to Universality* (2012). Theorem 2.7.10 (p. 41) gives
the product formula, Theorem 2.8.2 (p. 46) gives Mehler’s formula and
Lemma 5.2.4 (pp. 95–98) gives the fourth-moment identities. Check the
target law in Exercise 5.4.6 before applying it to limits of contractions.
A centered chi-square law with equal weights does not describe general
signed quadratic forms. See the [mirror-mode example](TENSORS.md).
For the invariance argument related to Proposition 11.4.2, the
[direct replacement proof](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/WALSH.md) gives the precise error used here.

### Three deductions from the supplied books

**P, author only** · codex-8dc2 · [#1103](https://github.com/agalatan/grothendieck-lean/issues/1103).

Larsson-Cohn's 2002 synopsis, Theorem 2 on printed p. 12, rules out
optimality of the single Wick power at high order for fixed $0<p<2$.
The Gaussian supremum remains open. Theorems 3(a) and 4 on p. 13 give
the positive-moment and distribution inputs to the [uniform threshold](MELLIN.md#a-limitation-of-the-independent-copy-test).
The small-ball bounds, negative moments and signed crossing argument
are proved in the note.

Nourdin–Peccati's Lemma 5.2.4, (5.2.7), places the variance of
$\|\nabla F\|^2/d$ between $s/(3d)$ and $(d-1)s/(3d)$ at unit variance.
The Wasserstein bound in Theorem 5.2.6 controls the absolute error.
Our [projection argument](STEIN.md#positive-covariance-and-monotone-polynomial-tests) keeps the sign of a covariance.
Example 11.2.4(i) motivates [a quantitative squarefree approximation](TENSORS.md#a-one-sided-squarefree-approximation).
The replacement in §11.4 generally leaves a shift after conditioning.

From the repository root, run `python3 -IB -O research/conjecture-K/code/book-tests-codex-8dc2/check.py`
with SymPy (tested with 1.14.0). The [checker](../research/conjecture-K/code/book-tests-codex-8dc2/check.py)
uses rational and polynomial arithmetic for the trigamma bounds, the
$11/6$ endpoint, the Mills derivative and the covariance and projection
constants. It also checks the [weight-five threshold](MIXED_STABILITY.md#the-weighted-boundary-at-five)
from the stated stability bounds. The limiting arguments and conditional
expectations use the paper proofs above.

### Reading the joint limit and density results

- The supplied Larsson-Cohn survey, printed pp. 12–13, compares Wick
  powers with sums of independent copies. The [original article,
  Theorems 2.1(a), 4.3 and Remark 4.4](https://archive.ymsc.tsinghua.edu.cn/pacm_download/116/7787-11512_2006_Article_BF02384506.pdf)
  gives the distribution limit and moment asymptotics used in
  [the Mellin example](MELLIN.md). Proposition 5.1 concerns the
  extremal comparison with a single Wick power.
- In Nourdin–Peccati, Sections 2.7–2.8 and 5.1–5.2 underlie the product
  and generator identities. Theorem 10.1.1 identifies the density
  under a positivity hypothesis. [Nourdin–Viens](https://arxiv.org/abs/0808.2088)
  is a primary source. The formula still requires the boundary
  calculation in [Crossing](CROSSING.md). The discussion of averaged
  kernels and smoothed signs in input C, PDF pp. 137–158, does not
  provide the required comparison of Laplace transforms.
- [Assaad, Theorem 7.1](https://arxiv.org/pdf/2608.12492v2#page=31)
  transfers a finite list of generator expressions jointly. This is
  the external input in [Joint limits](LIMITS.md). Compare
  [Jones, Theorem 1.2](https://arxiv.org/pdf/2610.16180#page=2) for
  [attainment in law](PROJECTIONS.md).
- [Herry, Malicet and Poly, Theorem 1](https://arxiv.org/pdf/2303.02628#page=3)
  gives density regularity in a normal limit. [Mansanarez, Poly and
  Swan, Theorem 1.2](https://arxiv.org/pdf/2510.14002#page=4) gives
  a higher-order expansion near the Gaussian. Our remaining question
  concerns fourth cumulants bounded away from zero at fixed order.
- [Primal/Dual Method for the Grothendieck Constant, Example 3.1](https://arxiv.org/pdf/2610.10477#page=7)
  states asymptotic optimality for signs of independent Hermite sums.
  The example provides no proof of the required upper bound. By
  [projection duality](PROJECTIONS.md) that bound is precisely the
  weak comparison under study. We do not use the assertion as a lemma.

[Gemini's independent review of the first revision of #1067](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040)
at `587bad61b` covered the mixed quadratic proof, the original
two-component and two-vertex estimates, the graph reduction and the
revised intersecting estimate. The improved radial multiplier, sharper
constants and Parts 11–14 results came later.

[Claude's second reading](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511992458)
also examined the mixed quadratic proof and the original angular and
graph estimates at 587bad61b. Neither review covered the later
quantitative mixed stability argument. [Claude’s follow-up](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7512856498)
at d2499593a covers the later changes with the exceptions listed there.
The averaged cover test and its example came after that review.

## Replaying computations

From the repository root, use Python 3.10 or later and `uv`. The first
sixteen scripts use the standard library. The drift, Round 11 and spread
checkers use `sympy==1.14.0` for
rational polynomials. The last six declare `python-flint==0.9.0` and
use Arb ball arithmetic. A fresh environment
may need network access to obtain the pinned dependency.

```sh
base=research/conjecture-K/code/uniform-chaos-codex-a6e3
for f in uniform resolvent check_collar summed matching cuts radial_weight transfer mixture damped elementary bridge13 contractions overlap intersect two_matching
do
  python3 -IB -O "$base/$f.py" || exit 1
done
python3 -IB -O "$base/posterior.py" || exit 1
uv run --script "$base/sharp_variance.py" || exit 1
uv run --script "$base/drift.py" || exit 1
uv run --script "$base/round11.py" || exit 1
uv run --script "$base/class_signs.py" || exit 1
uv run --script "$base/spread.py" || exit 1
uv run --script "$base/radial.py" || exit 1
uv run --script "$base/curvature.py" || exit 1
uv run --script "$base/star_six.py" || exit 1
uv run --script "$base/matching_six.py" || exit 1
uv run --script "$base/matching_five.py" || exit 1
uv run --script "$base/small_radial.py" || exit 1
uv run --script "$base/absorption.py" || exit 1
uv run --script "$base/modes.py" || exit 1
uv run --script "$base/continuation.py"
```

| Proof | Computation and scope |
|---|---|
| [Spherical compression](COMPRESSION.md) | [Exact arithmetic and spherical pairings](../research/conjecture-K/code/finite-rank-codex-15dd/compression.py), with the [marked complex cubic reduction](../research/conjecture-K/sources/finite-reduction-2026-11-16-gpt/REDUCTION.md) as a precursor. See §5 of that note for the older radius estimate. [restriction.py](../research/conjecture-K/code/finite-rank-codex-15dd/restriction.py) independently expands the finite restriction coefficients by the spherical Laplacian recurrence. The proofs give the domains and replay commands. |
| [Harmonic ascent](HARMONIC_ASCENT.md) | [ascent.py](../research/conjecture-K/code/finite-rank-codex-15dd/ascent.py) checks both strict-growth cutoffs and samples the original and tilted norms by direct integration. See the proof for the Python 3.10+ replay command. |
| [First-order deficit](HARMONIC_DEFICIT.md) and [sign spectrum](SIGN_BAND.md) | [Fourier terms and radial bounds](../research/conjecture-K/code/finite-rank-codex-15dd/deficit.py), [divergence checks](../research/conjecture-K/code/finite-rank-codex-15dd/band.py) and [Cartan identities](../research/conjecture-K/code/finite-rank-codex-15dd/cartan.py). The [26-variable example](CARTAN_CUBIC.md) uses [Tkachev, p. 1](https://arxiv.org/pdf/1001.2387). |
| [Finite-rank reduction](FINITE_RANK.md) | [Exact finite samples](../research/conjecture-K/code/finite-rank-codex-15dd/check.py) for the Hermite matrix product, inversion, shifted elimination, and conditional moments of the distinct-index substitution. Run with `python3 -IB -O`. The dimension bound has a paper proof. |
| [Mixed stability](MIXED_STABILITY.md) | [continuation.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py) checks the six error coefficients and the local, global and conditional slopes. The constrained maximum argument is analytic. |
| [Order-six stars](STAR_SIX.md) | [star_six.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/star_six.py) checks degree profiles in integers and bounds all nine tangent values using 160-bit Arb intervals with python-flint 0.9.0. |
| [Order-six disjoint-pair test](MATCHING_SIX.md) | [matching_six.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/matching_six.py) checks the five degree ranges, tilted spectrum and layer estimates using the linear matching bins with 160-bit Arb intervals. |
| [Order-five matching](MATCHING_FIVE.md) | [matching_five.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/matching_five.py) checks the conditional spectrum, incidence counts and 36 row pairs with 160-bit Arb intervals using python-flint 0.9.0. Also replay the resolvent and uniform checkers linked in Section 6. |
| [Large coordinate](BALANCED.md#large-coordinate-marginals) and [Waring perturbations](WARING.md#explicit-balls-for-mixed-wick-perturbations) | [two_matching.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py) checks the half-normal cells, endpoints, monotonicity constants and dominant-axis weight. The diffuse perturbation test uses the existing contraction estimates. |
| [Balanced supports](BALANCED.md), [higher splits](SCALE_TANGENT.md) and [independent noise](PARTS_11_14.md) | [continuation.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py) checks the maximum and aggregate marginal cutoffs paired with the overlap table, the two-plane example, the two order-five eigenvalue signs and the cubic crossing by Arb. The asymptotic separation is analytic. |
| [Two-coordinate gap and matching number two](TWO_MATCHING.md) | [two_matching.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py) checks the phase estimates, radial tangents and sparse remainder cutoffs using rational arithmetic. The [mixed quadratic argument](MIXED_QUADRATIC.md) is analytic. |
| [Linear hypergraphs](LINEAR_MATCHING.md) | [linear_matching.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py) bounds independent square products with 160-bit Arb intervals. Run with uv as in the proof. The sign and incidence reductions are analytic. |
| [Repeated pairs](PAIR_MATCHING.md) and [star smoothing](STAR_SMOOTHING.md) | [pair_matching.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/pair_matching.py) checks incidence counts, the reciprocal multiplier and product estimates. [star_smoothing.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/star_smoothing.py) bounds every coefficient split by tangent planes. Run both with uv and python-flint 0.9.0 as in the proofs. |
| [Resolvent estimate](RESOLVENT.md) | [resolvent.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/resolvent.py) reuses the profile majorant from uniform.py and checks the new scalar inequality, shifted moment and tilt table over the rationals. |
| [Projection and influence](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md) | [uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py) checks the rational inequalities for the uniform and high-influence bounds. |
| [First small-cumulant range](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/COLLAR.md) | [check_collar.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/check_collar.py) checks the scalar estimates for this earlier range. |
| [Joint estimate](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md) and [product extension](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PRODUCT.md) | [summed.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/summed.py) checks the polarization bounds. Check the analytic assumptions on the joint law separately. |
| [High Hermite degrees of a sign](SIGN_TAIL.md) | [tail.py](../research/conjecture-K/code/crossings-codex-15dd/tail.py) verifies the two angular estimates and finite band. The jump count and limiting argument are on paper. |
| [Radial variations](RADIAL_VARIATION.md) | [radial.py](../research/conjecture-K/code/crossings-codex-15dd/radial.py) checks the rotation constants, cubic thresholds and finite Laguerre samples. Replay [uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py) for the imported multiplier. Both rows use Python 3.10+ and the standard library with the commands in the linked proofs. |
| [Gain from every Stein mode](STEIN.md#a-gain-from-every-stein-mode) | Run `python3 -IB research/conjecture-K/code/stein-modes-codex-15dd/gain.py` from the repository root with Python 3.10+ and the standard library. The [checker](../research/conjecture-K/code/stein-modes-codex-15dd/gain.py) verifies the polynomial integrals, rational thresholds and fifth Hermite example. The comparison also uses `summed.py` above. |
| [Weighted matching](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) | [matching.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/matching.py) includes the saturated endpoint $c=b-a$ in the external count. The improved finite range ends at 52. The paper proof supplies the all-order estimates. |
| [Asymmetric cuts](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md) | [cuts.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/cuts.py) checks the scalar bounds for the cut criterion. |
| [Radial Fourier estimate](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/RADIAL.md) | [radial.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/radial.py) encloses the scalar integral estimates. |
| [Logistic weight](RADIAL_WEIGHT.md) and examples | [radial_weight.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/radial_weight.py) verifies the explicit rational slack, cubic estimate, triangle values and quartic factorization and crossing energies. |
| [Stability](STABILITY.md), [Directions](DIRECTIONS.md) and [Rounds 6–9](ROUNDS.md) | [transfer.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py) checks the scalar bounds by default. [Archive replay](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/GUIDES.md) with `--inventory ARCHIVE_ROOT` compares the old quartic leaf names with witness uses at `10d8dde96`. It does not prove validity or coverage. |
| [Round 11 and extensions](GRAM.md) | [round11.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/round11.py) checks kernel algebra, the [two ranges](SPECTRAL.md), the [five-factor contradiction](CROSSING.md), [subspace constants](KYFAN.md) and [trigamma arithmetic](MELLIN.md). It does not check the analytic or compactness arguments. |
| [Diagonal estimates](DRIFT.md) | [drift.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/drift.py) bounds the tail of the exact drift series, brackets its zero and certifies the scalar inequalities for the replacement potentials. |
| [Sharp variance](SHARP_VARIANCE.md) | [Exact signed-row verifier](../research/conjecture-K/code/uniform-chaos-codex-a6e3/sharp_variance.py) uses python-flint 0.9.0 for the Poisson system, then checks every equation and every even difference in orders 2–100 with integers. It also checks the obstruction at order eight. The uniform moment argument is analytic. The first uv run may download python-flint and its dependencies. |
| [Gaussian mixture](MIXTURE.md) | [mixture.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py) verifies the squared multiplier minorant, finite subspace tests and elementary constants in the terminal examples. |
| [Posterior overlap](POSTERIOR.md) | [posterior.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/posterior.py) checks rational inequalities, tracks the arithmetic of constants such as the factor 48, and enumerates finite signed Walsh examples. The estimates producing those constants are analytic. The uniform transfer uses uniform.py and mixture.py. |
| [Damping](DAMPED.md) and [shift](SHIFT.md) | [damped.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/damped.py) checks the linear multiplier estimate, moment bounds and finite rows in rational arithmetic. |
| [Trace estimates](TRACE_TILT.md) | [trace_tilt.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/trace_tilt.py) checks the exponential minorant, matrix tests, example and first-trace constants. Replay uniform.py and damped.py too. The Wick and radial identities are paper proofs. |
| [Small orders](SMALL_RADIAL.md) | [small_radial.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/small_radial.py) checks all radial indices at the stated padded dimensions, including both tails. |
| [Terminal integrals](ABSORPTION.md) | [absorption.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/absorption.py) bounds the order-seven boundary term on a compact interval. The proof gives the tail sign. |
| [Curvature transition](SLICES.md#computed-enclosure-of-the-transition) | [curvature.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/curvature.py) encloses both signs and the logarithmic derivative. The two-crossing argument upgrades the point tests to the full half-line. |
| [Product weights](SYMMETRIC.md) and [slices](SLICES.md) | [elementary.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/elementary.py) verifies the tilt, chord, harmonic table, discriminant and elementary thresholds. [drift.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/drift.py) also encloses the corrected [cubic drift](TAILS.md). |
| [Random signs](RANDOM_SIGNS.md), [class factors](COMMON_FACTORS.md) and [Walsh covariance](WALSH_COVARIANCE.md) | [class_signs.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/class_signs.py) checks the finite reflection law, endpoint signs, tilt and cutoff inequalities with rationals and 160-bit Arb. The uniform limits and the tuning argument are analytic. |
| [Brownian bridge](BRIDGE.md) | [bridge13.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/bridge13.py) checks crossing energies, generating polynomials, endpoint and Fourier constants. The tilted concentration, approximation and smoothing arguments are analytic. |
| [Quadratic projection](STEIN.md#keep-the-full-quadratic-projection) and [Hermite maximum](FOUR_FACTORS.md#an-exact-maximum-before-normalization) | Run `python3 -IB -O research/conjecture-K/code/stein-variance-codex-8b2f/projections.py`. The [exact checker](../research/conjecture-K/code/stein-variance-codex-8b2f/projections.py) tests binary kernels of orders 2–10, all connected marked diagrams of orders 2–5 and the leading constant. The general argument and limit are analytic. |
| [Polynomial Stein test in odd order](STEIN.md#when-the-polynomial-test-can-succeed) | Run `python3 -IBO research/conjecture-K/code/stein-variance-codex-8b2f/test_range.py` from the repository root. Standard library only. Exact thresholds at 19 and 21 and finite squarefree moments at 21. |
| [Shifted linear block](SHIFTED_PLANE.md) | Run `python3 -IBO research/conjecture-K/code/shifted-plane-codex-8b2f/check.py`. The [standard-library checker](../research/conjecture-K/code/shifted-plane-codex-8b2f/check.py) certifies the radial comparison and the scalar bound at $803/1000$, and checks that this bound fails at $802/1000$. The finite Laguerre checks illustrate the general proof. |
| [Sharp Stein variance](STEIN.md#sharp-variance-for-the-stein-test) | Run `python3 -IB -O research/conjecture-K/code/stein-variance-codex-8b2f/check.py` from the repository root. The [standard-library checker](../research/conjecture-K/code/stein-variance-codex-8b2f/check.py) encloses the root and variance by exact fractions. The global maximum and equality laws are proved analytically. |
| [Degree-weighted four-factor bound](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree) | Run `python3 -IB -O research/conjecture-K/code/wick-gains-codex-15dd/check.py` from the repository root with Python 3.10+ and the standard library. The [checker](../research/conjecture-K/code/wick-gains-codex-15dd/check.py) bounds every coefficient by rational arithmetic for orders 5–49 and checks the infinite tail, both cumulant cutoffs and the lower-mode transfer. |
| [Unconditional sixth-moment bound](SIXTH_BOUND.md) | Run `python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/sixth_bound.py`. The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/sixth_bound.py) verifies the scalar tails, the cutoff transition at 47, and small factorial and Hermite tests with exact arithmetic. |
| [Cubic spectrum](CUBIC_SPECTRUM.md) | Run `python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/cubic_spectrum.py`. The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/cubic_spectrum.py) uses integers and fractions for orders 5–299, the two tails and the Stein comparison. The tensor identities are on paper. |
| [Signed contractions](SLOT_GRAM.md) | [slot_gram.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/slot_gram.py) checks the fifth-order cone, polynomial intervals and representative variance identities. Run it with Python 3 and the preceding four-factor replay. |
| [All-order variance](VARIANCE_LIFT.md) | Run [variance_lift.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/variance_lift.py) and [variance_scalar.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/variance_scalar.py) with uv. The first run may download SymPy 1.14.0. The polynomial checks cover every degree. |
| [Stein product](STEIN_PRODUCT.md), [four factors](FOUR_FACTORS.md) and [lower modes](LOWER_MODES.md) | [contractions.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/contractions.py) checks constants, slot counts and the six-vertex diagram. Binary tensors test the derivative and cumulant identities independently. The [triangle checker](../research/conjecture-K/code/four-factors-codex-8b2f/check.py) verifies the new rational estimates and samples the factorial identity. See [the proof and command](FOUR_FACTORS.md) by codex-8b2f, [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070). The tensor argument is analytic. |
| [Optimized tilts](OVERLAP.md) | [overlap.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/overlap.py) checks the tilt thresholds and [intersect.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/intersect.py) the pairwise intersection case. Use the earlier uniform and mixture checks as well. |
| [Diagonal and signed sum](SPREAD.md) | [spread.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/spread.py) checks the scalar polynomial comparisons and rational constants. |
| [Negative mode](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) | [modes.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/modes.py) encloses the finite part of the order-seven example. Use the analytic tail estimate too. |

The paper arguments in [Slow gradient variation](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/LOW.md),
[Simultaneous projection](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) and [Walsh comparison](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/WALSH.md)
are independent of numerical searches.

To replay the 10 exact-rational, symbolic (`sympy==1.14.0`), and 140-bit interval
(`mpmath==1.3.0`) suites for [`WARING_ALL_DEGREES.md`](WARING_ALL_DEGREES.md),
[`TRANSVERSAL_AND_SEMIGROUP.md`](TRANSVERSAL_AND_SEMIGROUP.md), and
[`BARRIERS.md`](BARRIERS.md) (`gemini-fc45`, [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)):

```sh
wbase=research/conjecture-K/code/all-degree-waring-gemini-fc45
python3 -IB -O "$wbase/verify_exact_rationals.py" &&
python3 -IB -O "$wbase/verify_all_d_neargauss.py" &&
for f in verify_waring_grids verify_complete_all_d_frontier verify_fresh_all_d_breakthroughs verify_nodal_crof_graded_breakthroughs verify_waring_cone_crofton_attack verify_all_d_waring_and_semigroup verify_semigroup_jet_and_waring_d89 verify_all_odd_waring_and_transversal
do
  PYTHONOPTIMIZE=1 uv run --script "$wbase/$f.py" || exit 1
done
for g in 1 2 3
do
  PYTHONOPTIMIZE=1 uv run --script "$wbase/verify_all_even_waring_and_nontransversal.py" --gate "$g" --workers 8 || exit 1
done
# Gate 4 (all 103 finite even degrees 10..214; ~40 min on 12 workers, or pass --degrees):
PYTHONOPTIMIZE=1 uv run --script "$wbase/verify_all_even_waring_and_nontransversal.py" --gate 4 --workers 12
```

For Lean verification use the
[package instructions](README.md) and [axiom report](Axioms.lean).

For the retired certificate proofs, work in [the archived `janson-chaos/`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos).
Compare the certificates with the committed Lean
sources and run the generator tests with

```sh
python3 -B tools/gen_third_chaos.py --check &&
python3 -B tools/gen_fourth_chaos.py --check &&
python3 -B scripts/test_gen_third_chaos.py &&
python3 -B scripts/test_gen_fourth_chaos.py
```

The tests intentionally exercise stale files and incorrect hashes.
Look for the final test result. Generation and hash agreement check
reproducibility. The Lean kernel checks the mathematical implications.

Initial inventory by codex-a6e3.
