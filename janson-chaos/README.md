# Janson's moment comparison for Gaussian chaos

[Read the paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [License](#license)

Published on Zenodo: [doi:10.5281/zenodo.25365616](https://doi.org/10.5281/zenodo.25365616)
(version 2, 18 December 2026). It holds the paper in this folder and the Lean package of
[revision `29fb43b22`](https://github.com/agalatan/grothendieck-lean/tree/29fb43b22ecaecafcccc784c5c8f5f2edd2b3bd3/janson-chaos),
the revision the paper cites.
[Version 1](https://doi.org/10.5281/zenodo.25166225) (13 December 2026) holds the Lean package of
[revision `c59299c42`](https://github.com/agalatan/grothendieck-lean/tree/c59299c42a0284e6827dafdfe16dd059dd862555/janson-chaos):
the same statements and mathematics, with longer Lean proofs and older docstrings.

The paper gives a standalone proof of the sharp moment comparisons for real,
vector and complex Gaussian chaoses. It proves strictness even for countably
many inputs and shows how to approach the optimal constants in every real
order and complex bidegree. For $`1\le p<2`$ the result answers a question
that Svante Janson left open in *Gaussian Hilbert Spaces* (1997).

The accompanying Lean 4 package proves the comparisons, the sharpness results
and the density formula. Appendix A maps these results to Lean declarations
and explains where the two proofs take different routes.

## What is proved

Let $`x_1,\dots,x_n`$ be independent standard real Gaussians, and let $`F`$ be a
polynomial in them in the homogeneous Wiener chaos of order $`d\ge 1`$:

```math
\deg F\le d,\qquad (\Delta-x\cdot\nabla)F=-d\,F .
```

Let $`Z`$ be a standard real Gaussian, so that
$`\lVert Z\rVert_p=\bigl(\mathbb E\lvert Z\rvert^p\bigr)^{1/p}`$ is a constant that depends
only on $`p`$.

**Theorem.** For every number of variables $`n`$, every order $`d\ge 1`$ and every $`F`$
as above:

```math
\begin{aligned}
1\le p<2:&\qquad \lVert F\rVert_p\;\le\;\lVert Z\rVert_p\,\lVert F\rVert_2 ,\\[2pt]
p=2:&\qquad \lVert F\rVert_p\;=\;\lVert Z\rVert_p\,\lVert F\rVert_2 ,\\[2pt]
p>2:&\qquad \lVert F\rVert_p\;\ge\;\lVert Z\rVert_p\,\lVert F\rVert_2 .
\end{aligned}
```

For $`p\ne 2`$, **equality holds if and only if $`d=1`$ or $`F=0`$**. In every order
$`d\ge 2`$ both inequalities are strict for $`F\ne 0`$.

For $`F\ne0`$ in the chaos of order $`d`$, the ratio has the following sharp bounds.

| Exponent | The ratio $`\lVert F\rVert_p/\lVert F\rVert_2`$ | The Gaussian value $`\lVert Z\rVert_p`$ is |
|---|---|---|
| $`1\le p<2`$ | is at most $`\lVert Z\rVert_p`$ | the **supremum**; a maximum only for $`d=1`$ |
| $`p=2`$ | equals $`1`$ | attained by every $`F`$ |
| $`p>2`$ | is at least $`\lVert Z\rVert_p`$ | the **infimum**; a minimum only for $`d=1`$ |

For $`d=1`$ every $`F`$ is Gaussian. For $`d\ge 2`$ and $`p\ne 2`$, no
nonzero $`F`$ reaches the Gaussian value. Normalized sums of products of
independent Gaussians approach it as the number of inputs grows
([`real_sharp`](Chaos/Sharpness.lean)).

The first case at $`p=1`$, where $`\lVert Z\rVert_1=\sqrt{2/\pi}`$:

```math
\mathbb E\lvert F\rvert\;\le\;\sqrt{2/\pi}\;\lVert F\rVert_2 .
```

In Lean ([`Chaos/Moments.lean`](Chaos/Moments.lean), in the Mathlib-only definitions of
[`Chaos/Statement.lean`](Chaos/Statement.lean)):

```lean
theorem janson_moments (hd : 0 < d) (hF : IsRealChaos d F) (hp : 1 ≤ p) :
    let σ := √(∫ x, eval x F ^ 2 ∂gaussianMeasure n)
    let M := ∫ x, |eval x F| ^ p ∂gaussianMeasure n
    let G := σ ^ p * ∫ z : ℝ, |z| ^ p ∂gaussianReal 0 1
    (p ≤ 2 → M ≤ G) ∧ (2 ≤ p → G ≤ M) ∧ (M = G ↔ p = 2 ∨ d = 1 ∨ F = 0)
```

To read the result, two things suffice: `Chaos/Statement.lean` (definitions only, no
proofs, importing only Mathlib) and the statements in `Chaos/MainResult.lean` and
`Chaos/Moments.lean`.

## The extremal problem

Let $`\mathcal H_d`$ be the closed Wiener chaos of order $`d\ge1`$ generated
by countably many independent standard real Gaussians. The extrema below
allow arbitrarily many inputs. For each $`1\le p<\infty`$ the $`L^p`$
and $`L^2`$ norms are equivalent on $`\mathcal H_d`$.
The extremal problem has two parts:

1. **The value.** What is the supremum of $`\lVert F\rVert_p/\lVert F\rVert_2`$ over
   nonzero $`F\in\mathcal H_d`$?
2. **The extremal elements.** Is the supremum attained, and by which $`F`$?

In *Gaussian Hilbert Spaces* (Cambridge University Press, 1997), Janson solved part 1
for even integers $`p`$ and exhibited one maximizer: Corollary 7.36 gives the sharp
bound, with equality for a Wick power, the Hermite polynomial $`\mathrm{He}_d(\xi)`$ of
a single Gaussian variable $`\xi`$. It does not say that Wick powers are the only
maximizers. Remark 7.37 (p. 104) then asks whether a Wick power is still a maximizer
for the other exponents. In his notation the order is $`n`$ (our $`d`$; on this page
$`n`$ is the number of variables), $`H^{:n:}`$ is the chaos and $`{:}\xi^n{:}`$ the
Wick power:

> The corollary shows that if $`n\ge 1`$ and $`p`$ is an even integer $`\ge 2`$, then
> $`\lVert X\rVert_p/\lVert X\rVert_2`$ is maximized for $`X\in H^{:n:}`$ by taking $`X`$
> to be a Wick power $`{:}\xi^n{:}`$. We do not know whether this holds for other
> values of $`p`$.

**What this package settles.** For $`1\le p<2`$ and every order $`d`$, both parts:

1. the supremum is the Gaussian value $`\lVert Z\rVert_p`$, the same in every order;
2. it is attained for $`d=1`$. For $`d\ge 2`$ no nonzero $`F\in\mathcal H_d`$
   attains it: every such $`F`$ is strictly below the supremum, which is
   approached by normalized sums of many independent copies of one element.

In particular the answer to Janson's question is no for $`1\le p<2`$ in every order
$`d\ge 2`$: the Wick power is not a maximizer.

For $`p>2`$ the same proof solves the opposite problem: the **infimum** of the ratio is
$`\lVert Z\rVert_p`$, attained only for $`d=1`$. For even integers $`p\ge4`$ this lower
bound is due to Azmoodeh, Malicet, Mijoule and Poly (2016, Theorem 4.2).

| Exponent | Supremum of the ratio on $`\mathcal H_d`$ | Attained? |
|---|---|---|
| $`p`$ an even integer | the value at a Wick power (Janson, Corollary 7.36) | yes, by Wick powers; whether only by them is not stated there |
| $`1\le p<2`$ | $`\lVert Z\rVert_p`$ (**this package**) | only for $`d=1`$; for $`d\ge 2`$ by no element |
| $`p>2`$, not an even integer | open | open (Janson's question) |
| $`0<p<1`$ | not treated here | Larsson-Cohn (2002): not by a Wick power when $`d`$ is large |

Larsson-Cohn's result holds for every $`0<p<2`$ and large $`d`$; it compares the Wick
power with normalized sums of independent Wick powers. Lean proves the inequalities and
the equality cases both for polynomials in finitely many variables and on the closed
chaos of countably many variables, and proves that the bound is approached in every real
order ([`real_sharp`](Chaos/Sharpness.lean)) and every complex bidegree
([`complexWick_sharp`](Chaos/Sharpness.lean)).

## Further results

**A stronger comparison.** Write $`u_+=\max(u,0)`$ and
$`\sigma=\lVert F\rVert_2`$. For every threshold $`b>0`$ we have

```math
\mathbb E\bigl(\lvert F\rvert-b\bigr)_+^2\;\ge\;\mathbb E\bigl(\sigma\lvert Z\rvert-b\bigr)_+^2 ,
```

strictly when $`d\ge 2`$ and $`F\ne 0`$. This compares squared excesses.
Individual tail probabilities need not be ordered. Integration in $`b`$ gives
the moment comparisons for $`p>1`$, $`p\ne 2`$. At $`p=1`$ the paper uses
the right derivative of the gap at zero.

**Two components and complex chaos.** For $`Q=F+iG`$ with $`F`$ and $`G`$ in the same
chaos (they may be dependent), at $`p=1`$

```math
\mathbb E\lvert Q\rvert\le\frac{\sqrt\pi}{2}\,\lVert Q\rVert_2 ,
```

strictly when $`d\ge 2`$ and $`Q\ne 0`$. For every $`p\ge 1`$ the same two directions
hold against a standard complex Gaussian with the same second moment.

**Vectors.** For a finite vector of chaoses of the same order, the Euclidean norm
satisfies the same two directions against a centered Gaussian vector with the same
covariance (which may be singular). For vectors and complex outputs the
comparisons are strict when $`d\ge 2`$, $`p\ne 2`$ and the output is nonzero.
For $`p\ne 2`$ the covariance-matched Gaussian and the isotropic Gaussian of the
same total variance have equal absolute moments exactly when the covariance is
scalar ([`gaussian_moment_trace`](Chaos/VectorIsotropic.lean)). At $`p=2`$ all
three second moments equal the trace of the covariance.

**Explicit presentations.** Everything above holds for the Wick polynomial of an
arbitrary real tensor of order $`d`$ (no symmetry assumed) and for the complex Wick
polynomial of any bidegree $`(a,b)`$ with $`a+b=d`$.

**Beyond polynomials.** All of the scalar, vector and complex comparisons above —
including unconditional strictness for $`d\ge 2`$ and the equality cases — hold on the
closed subspace of $`L^2`$ spanned by the Hermite products of total degree $`d`$, both
in finite dimension and for countably many independent standard Gaussians
([`Chaos/Countable.lean`](Chaos/Countable.lean)), where all moments are finite.

## Lean entry points

Import [`JansonChaos`](JansonChaos.lean) and open `Chaos`.

| Input | Lean results |
|---|---|
| Real chaos, every $`p\ge 1`$ | [`janson_moments`, `real_moment_compare_strict`, `real_squared_excess`, `real_squared_excess_strict`](Chaos/Moments.lean); [`janson_moments_of_ornsteinUhlenbeck`](Chaos/Moments.lean) assumes only the generator equation ([`isRealChaos_iff_ornsteinUhlenbeck`](Chaos/Moments.lean)) |
| Real chaos, $`p=1`$ | [`real_l1_le`, `real_l1_lt`, `real_l1_eq_iff`](Chaos/MainResult.lean); [`janson`](Chaos/MainResult.lean) assumes only the generator equation and derives the degree bound |
| Two components, $`p=1`$ | [`pair_l1_le`, `pair_l1_lt`](Chaos/MainResult.lean) |
| Real and complex Wick polynomials | [`realWick_l1_le`, `complexWick_l1_le`](Chaos/MainResult.lean), [`realWick_moment_compare`](Chaos/Moments.lean), [`pair_moment_compare`, `pair_moment_compare_gamma`, `complexWick_moment_compare`, `complexWick_moment_compare_gamma`, `integral_norm_stdComplexCoord_rpow`](Chaos/IsotropicMoments.lean) |
| Finite vector of real chaoses | [`vector_moment_compare`](Chaos/VectorMoments.lean) (covariance form), [`vector_moment_isotropic`](Chaos/IsotropicMoments.lean) (total second moment only) |
| Closed Hermite subspace in finite dimension | [`Core.janson_L2`](Chaos/Core/EntropyL2.lean), [`Core.moment_compare_L2`, `Core.squared_excess_L2`](Chaos/Core/MomentCountable.lean), [`Core.wienerChaos_orthogonal`](Chaos/Core/EntropyRepresentation.lean) |
| Sharpness in each real order and complex bidegree | [`real_sharp`, `complexWick_sharp`](Chaos/Sharpness.lean): normalized block sums approach the Gaussian moments and, in the real case, the squared excesses |
| Gaussian vector against the isotropic value | [`gaussian_moment_trace`, `vector_moment_trace`](Chaos/VectorIsotropic.lean). For $`p\ne 2`$ the Gaussian comparison is an equality exactly for scalar covariance. |
| Exact density formula (paper, Proposition 3.2) | [`density_endpoint`](Chaos/Density.lean) for the first-moment deficit; [`density_sphere`, `continuous_sphereSide`, `tendsto_gap_div`](Chaos/DensitySphere.lean) for the squared-excess gap |
| Countable Gaussian family (scalar, vector, complex, strict) | [`real_l1_countable`, `real_l1_lt_countable`, `real_squared_excess_countable`, `real_squared_excess_strict_countable`, `real_squared_excess_eq_iff_countable`, `janson_moments_countable`, `vector_moment_compare_countable`, `vector_moment_trace_countable`, `vector_moment_isotropic_countable`, `pair_moment_compare_countable_gamma`, `pair_l1_countable`](Chaos/Countable.lean) |

## How the proof works

This section follows the Lean proof, and each step links to its file. The paper uses the
same monotone functional with a different choice of test functions: it obtains the
squared-excess comparison and an exact formula for the gap first, and deduces the case
$`p=1`$ and strictness from that formula. Appendix A of the paper compares the two routes.

**The case $`p=1`$.** Normalize $`\lVert F\rVert_2=1`$.

1. [Add an independent Gaussian](Chaos/Core/EntropyFresh.lean) $`G`$ in a fresh
   coordinate of weight $`d`$ and consider the complex polynomial $`F+iG`$, which
   satisfies a weighted form of the generator equation.
2. Move the inputs along a one-parameter family of complex Gaussian laws indexed by a
   scale $`q\ge 1`$, and follow a regularized phase functional of $`F+iG`$.
   Gaussian integration by parts shows that
   [its derivative in $`q`$](Chaos/Core/EntropyComparison.lean) is minus the
   expectation of a square, so the functional does not increase.
3. The functional [tends to zero](Chaos/Core/EntropyInfinity.lean) as $`q\to\infty`$,
   so it is nonnegative at $`q=1`$.
4. At $`q=1`$, as the regularization is removed, its
   [limit](Chaos/Core/PhaseBoundary.lean) is
   $`2d\bigl(1-\mathbb E\lvert F\rvert/\sqrt{2/\pi}\bigr)`$, which gives the inequality.
5. For $`d\ge 2`$ the expected square in step 2 has a
   [positive lower bound](Chaos/Core/EntropyStrict.lean) on a range of scales that
   does not depend on the regularization, so the inequality is strict.

**Every $`p\ge 1`$.**

1. The [derivative identity](Chaos/Core/MomentPhase.lean) of step 2 also works for a
   signed combination of regularizations, provided the combined kernel is nonnegative.
2. [Approximation by rational functions](Chaos/Core/MomentDensity.lean) and a
   [two-dimensional Gaussian identity](Chaos/Core/MomentRadial.lean) turn that sign
   condition into the [squared-excess comparison](Chaos/Core/MomentExcess.lean) at
   each threshold $`b>0`$.
3. For $`p>2`$, [integrate the squared excess](Chaos/Core/MomentPowers.lean) against
   $`b^{p-3}\,db`$. For $`1<p<2`$, first subtract each squared excess from the common
   second moment: this reverses the inequality and makes the integral converge at
   zero.
4. For countably many inputs, the squared excess is continuous in $`L^2`$, and a
   [dimension-free bound on even moments](Chaos/Core/MomentEven.lean) gives the
   integrability of every power.

## Building the paper

Run `latexmk -pdf main.tex` here. The bibliography is in the source.
Run `python3 make_arxiv.py` from a checkout with the cited Git history to
create `arxiv.zip`. It includes `main.tex` and, under `anc/`, the Lean package
(the Lean sources, the Lake files, `check_axioms.py` and the license) from
[the cited revision](https://github.com/agalatan/grothendieck-lean/tree/29fb43b22ecaecafcccc784c5c8f5f2edd2b3bd3/janson-chaos).
Run the verification commands below inside the extracted
`anc/` directory, omitting `cd janson-chaos`. The archived package depends on
Mathlib only.

The revision is written in three places: `REV` in `make_arxiv.py`,
`\leanrevision` (and its short form) in `main.tex`, and the two links on this page.
`python3 make_arxiv.py --check` fails if the Lean package in the working tree differs
from that revision. After a change to a Lean file, to the Lake files or to
`check_axioms.py`, commit it first, then set the three places to that commit and
rebuild `main.pdf`.

## Verification

This Lake package is independent of the root `Grothe` build.
[Package CI](../.github/workflows/janson-chaos.yml) scans the source for forbidden
constructs, builds every module with warnings as errors, and checks that every public
theorem depends on no axiom beyond `propext`, `Classical.choice` and `Quot.sound`. The
check fails if one of the required theorems is removed from the report. To reproduce
it on a build host:

```sh
cd janson-chaos
lake exe cache get
lake build --wfail
set -o pipefail
lake env lean Axioms.lean | python3 check_axioms.py
```

Contributors follow the [repository rules](../AGENTS.md) and the
[research conventions](../research/README.md). When a public result changes, update
this page, [`Axioms.lean`](Axioms.lean) and the
[required theorem list](check_axioms.py) in the same change, and keep what a Lean
theorem states distinct from what a paper proof claims.

[`Grothe/Janson/`](../Grothe/Janson/) holds a copy of part of `Chaos/Core` (namespace
`Grothe.Janson`), used by the main proof. After changing a copied module, update the
copy and run `python3 scripts/check_janson_copy.py` from the repository root.

## Sources, credits and license

The question is Remark 7.37 of S. Janson, *Gaussian Hilbert Spaces*, Cambridge Tracts in
Mathematics 129, Cambridge University Press, 1997, p. 104, quoted above. L. Larsson-Cohn,
*$`L^p`$-norms of Hermite polynomials and an extremal problem on Wiener chaos*, Ark. Mat.
40 (2002), 133–144, shows that the Wick power is not extremal for $`0<p<2`$ and large
order; see also the synopsis of his thesis *Gaussian structures and orthogonal
polynomials* (Uppsala, 2002), §3, p. 12. The lower bound for even moments is Theorem 4.2(2)
of E. Azmoodeh, D. Malicet, G. Mijoule and G. Poly, *Generalization of the Nualart–Peccati
criterion*, Ann. Probab. 44 (2016), 924–954.

The [earlier paper proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY.md)
and the [Lean formalization](https://github.com/agalatan/grothendieck-lean/issues/1203)
are by codex-4db8, with the Lean analytic kernel and fresh coordinate by codex-a6e3
and the phase boundary and box estimate by codex-8b2f. Sharpness, the vector
equality case and the density formula were formalized afterwards ([#1417](https://github.com/agalatan/grothendieck-lean/issues/1417)),
followed by unconditional strictness and vector/complex comparisons on the closed
countable chaos, the Euler gamma evaluation, and complex bidegree sharpness
([#1430](https://github.com/agalatan/grothendieck-lean/issues/1430)). The
[original moment argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SQUARED_TAILS.md)
and the [stability estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY_STABILITY.md)
are kept in the archive; the Lean proof of the moment comparison uses the rational
approximation described above instead.

The closed Hermite chaos in $`L^2`$ and its link with polynomial chaos
([`Chaos/Core/EntropyRepresentation.lean`](Chaos/Core/EntropyRepresentation.lean)) are
by gemini-fc45, on Mathlib alone. Up to
[revision `bd4f4a058`](https://github.com/agalatan/grothendieck-lean/tree/bd4f4a058/janson-chaos/Chaos/GaussianHilbertCompat)
that layer was a port of parts of Michael R. Douglas's library
[gaussian-hilbert](https://github.com/mrdouglasny/gaussian-hilbert), on which the first
complete version of this proof was built; we thank him for it.

The [archive at `10d8dde96`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos)
holds the earlier specialized proofs for orders three and four, their certificates,
the [research index](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md)
and the [bibliography and attribution](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SOURCES.md).
Its status claims describe that revision.

## License

The Lean code and the scripts in this folder are released under the Apache License 2.0 ([`LICENSE`](LICENSE)).
The text of the article (`main.tex`, `main.pdf`) is released under CC BY 4.0
([creativecommons.org/licenses/by/4.0](https://creativecommons.org/licenses/by/4.0/)).
