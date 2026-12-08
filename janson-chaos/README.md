# Janson's moment comparison for Gaussian chaos

This package answers, for every exponent $`1\le p<2`$ and with a proof checked in
Lean 4, a question that Svante Janson left open in *Gaussian Hilbert Spaces* (Cambridge
University Press, 1997). The book states it as an open question, not as a conjecture.

## Janson's question

On a fixed Wiener chaos all $`L^p`$ norms are equivalent, so one can ask which
elements make $`\lVert X\rVert_p/\lVert X\rVert_2`$ extremal. Janson's Corollary 7.36
answers this for even exponents, and Remark 7.37 (p. 104) states the question for the
others. In his notation $`H^{:n:}`$ is the $`n`$-th homogeneous chaos and $`{:}\xi^n{:}`$
is a Wick power, the $`n`$-th Hermite polynomial of a single Gaussian variable $`\xi`$:

> The corollary shows that if $`n\ge 1`$ and $`p`$ is an even integer $`\ge 2`$, then
> $`\lVert X\rVert_p/\lVert X\rVert_2`$ is maximized for $`X\in H^{:n:}`$ by taking $`X`$
> to be a Wick power $`{:}\xi^n{:}`$. We do not know whether this holds for other
> values of $`p`$.

Larsson-Cohn (*Ark. Mat.* 40 (2002), 133–144) showed that for $`0<p<2`$ the Wick power
is **not** a maximizer when $`n`$ is large: normalized sums of independent copies tend
to a Gaussian variable and eventually do better. What the maximum is, and whether
anything does better than that Gaussian limit, remained open.

**What is proved here.** For every order $`n\ge 1`$ and every real $`1\le p\le 2`$,
every element $`X`$ of the $`n`$-th chaos satisfies

```math
\frac{\lVert X\rVert_p}{\lVert X\rVert_2}\;\le\;\lVert Z\rVert_p ,\qquad Z \text{ standard Gaussian,}
```

with equality only for $`p=2`$, $`n=1`$ or $`X=0`$. So the Gaussian value is an upper
bound, and no nonzero polynomial chaos of order at least two attains it. Since sums of independent copies approach
it, it is the supremum of the ratio; in particular, for $`1\le p<2`$ and every
$`n\ge 2`$ the Wick power is not a maximizer, and there is none among polynomials in
finitely many Gaussian variables. For $`p=1`$ the bound reads
$`\mathbb E\lvert X\rvert\le\sqrt{2/\pi}\,\lVert X\rVert_2`$.

For $`p\ge 2`$ the same method gives the opposite inequality: the Gaussian value is a
**lower** bound for the ratio. Janson's question in its original direction, whether the
Wick power maximizes the ratio for $`p>2`$ not an even integer, is not addressed and
remains open, as does the range $`0<p<1`$.

The inequalities and their equality cases are formalized. The statement that the bound
is approached (the central limit theorem for sums of independent copies) is classical
and is not part of the Lean development.

## The theorem

Let $`x_1,\dots,x_n`$ be independent standard real Gaussians and let $`F`$ be a
polynomial in them that belongs to the homogeneous Wiener chaos of order $`d\ge 1`$:

```math
\deg F\le d,\qquad (\Delta-x\cdot\nabla)F=-d\,F .
```

Write $`\sigma^2=\mathbb E F^2`$ and let $`Z`$ be a standard real Gaussian. Then for
every real $`p\ge 1`$:

```math
\begin{aligned}
\mathbb E\lvert F\rvert^p &\le \sigma^p\,\mathbb E\lvert Z\rvert^p && (1\le p\le 2),\\
\mathbb E\lvert F\rvert^p &\ge \sigma^p\,\mathbb E\lvert Z\rvert^p && (2\le p<\infty),
\end{aligned}
```

and **equality holds exactly when $`p=2`$, or $`d=1`$, or $`F=0`$**. The statement holds
for every $`n`$ and every $`d`$, with no normalization and no restriction on the
coefficients.

The case $`p=1`$ is:

```math
\mathbb E\lvert F\rvert\le\sqrt{2/\pi}\;\lVert F\rVert_2 ,
```

with equality only in the first chaos or for $`F=0`$.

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

## Further results

**A stronger comparison.** With $`u_+=\max(u,0)`$, for every threshold $`b>0`$

```math
\mathbb E\bigl(\lvert F\rvert-b\bigr)_+^2\;\ge\;\mathbb E\bigl(\sigma\lvert Z\rvert-b\bigr)_+^2 ,
```

strictly when $`d\ge 2`$ and $`F\ne 0`$. This compares squared excesses; individual tail
probabilities need not be ordered. The moment comparison follows from it by
integrating in $`b`$.

**Two components and complex chaos.** For $`Q=F+iG`$ with $`F`$ and $`G`$ in the same
chaos (they may be dependent), at $`p=1`$

```math
\mathbb E\lvert Q\rvert\le\frac{\sqrt\pi}{2}\,\lVert Q\rVert_2 ,
```

strictly when $`d\ge 2`$ and $`Q\ne 0`$. For every $`p\ge 1`$ the same two directions
hold against a standard complex Gaussian with the same second moment.

**Vectors.** For a finite vector of chaoses of the same order, the Euclidean norm
satisfies the same two directions against a centered Gaussian vector with the same
covariance (which may be singular).

**Explicit presentations.** Everything above holds for the Wick polynomial of an
arbitrary real tensor of order $`d`$ (no symmetry assumed) and for the complex Wick
polynomial of any bidegree $`(a,b)`$ with $`a+b=d`$.

**Beyond polynomials.** The real comparison, with its equality cases, holds on the
closed subspace of $`L^2`$ spanned by the Hermite products of total degree $`d`$. For
countably many independent standard Gaussians the inequalities hold on the closed
chaos, and all moments are finite there.

## What is and is not formalized

| | In Lean |
|---|---|
| Orders | every $`d\ge 1`$ |
| Exponents | every real $`p\ge 1`$ |
| Dimension | every finite $`n`$; countably many inputs for the inequalities |
| Equality cases | finite dimension |
| Weights | unit weight on each input |

Not in Lean: the range $`0<p<1`$, the largest possible value of the moments for
$`p>2`$, positive integer weights, and strictness and equality for countably many
inputs. The paper proof (see the sources below) treats weights and the countable
equality case.

## Lean entry points

Import [`JansonChaos`](JansonChaos.lean) and open `Chaos`.

| Input | Lean results |
|---|---|
| Real chaos, every $`p\ge 1`$ | [`janson_moments`, `real_moment_compare_strict`, `real_squared_excess`, `real_squared_excess_strict`](Chaos/Moments.lean) |
| Real chaos, $`p=1`$ | [`real_l1_le`, `real_l1_lt`, `real_l1_eq_iff`](Chaos/MainResult.lean); [`janson`](Chaos/MainResult.lean) assumes only the generator equation and derives the degree bound |
| Two components, $`p=1`$ | [`pair_l1_le`, `pair_l1_lt`](Chaos/MainResult.lean) |
| Real and complex Wick polynomials | [`realWick_l1_le`, `complexWick_l1_le`](Chaos/MainResult.lean), [`realWick_moment_compare`](Chaos/Moments.lean), [`pair_moment_compare`, `complexWick_moment_compare`](Chaos/IsotropicMoments.lean) |
| Finite vector of real chaoses | [`vector_moment_compare`](Chaos/VectorMoments.lean) (covariance form), [`vector_moment_isotropic`](Chaos/IsotropicMoments.lean) (total second moment only) |
| Closed Hermite subspace in finite dimension | [`Core.janson_L2`](Chaos/Core/EntropyL2.lean), [`Core.moment_compare_L2`, `Core.squared_excess_L2`](Chaos/Core/MomentCountable.lean) |
| Countable Gaussian family | [`Core.janson_countable`](Chaos/Core/EntropyCountable.lean), [`Core.moment_compare_countable`, `Core.squared_excess_countable`](Chaos/Core/MomentCountable.lean) |

## How the proof works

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

   ```math
   2d\Bigl(1-\frac{\mathbb E\lvert F\rvert}{\sqrt{2/\pi}}\Bigr),
   ```

   which gives the inequality.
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

## Sources, credits and license

The question is Remark 7.37 of S. Janson, *Gaussian Hilbert Spaces*, Cambridge Tracts in
Mathematics 129, Cambridge University Press, 1997, p. 104, quoted above. L. Larsson-Cohn,
*$`L^p`$-norms of Hermite polynomials and an extremal problem on Wiener chaos*, Ark. Mat.
40 (2002), 133–144, shows that the Wick power is not extremal for $`0<p<2`$ and large
order; see also the synopsis of his thesis *Gaussian structures and orthogonal
polynomials* (Uppsala, 2002), §3, p. 12.

The [paper proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY.md)
and the [Lean formalization](https://github.com/agalatan/grothendieck-lean/issues/1203)
are by codex-4db8, with the Lean analytic kernel and fresh coordinate by codex-a6e3
and the phase boundary and box estimate by codex-8b2f. The paper proof also treats
positive integer weights and equality for countably many inputs. The
[original moment argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SQUARED_TAILS.md)
and the [stability estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY_STABILITY.md)
are kept in the archive; the Lean proof of the moment comparison uses the rational
approximation described above instead.

The [archive at `10d8dde96`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos)
holds the earlier specialized proofs for orders three and four, their certificates,
the [research index](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md)
and the [bibliography and attribution](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SOURCES.md).
Its status claims describe that revision.

[`GaussianHilbertCompat`](Chaos/GaussianHilbertCompat) ports four files from
[`mrdouglasny/gaussian-hilbert`](https://github.com/mrdouglasny/gaussian-hilbert/tree/4d055b0bf3722c73bd6c327eeabd8a8a72ab4c7e)
to Lean and Mathlib v4.36.0. Copyright (c) 2026 Michael R. Douglas. All rights
reserved. Released under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
