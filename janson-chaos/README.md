# Janson’s moment comparison for Gaussian chaos

[Read the paper (PDF)](main.pdf) · [LaTeX source](main.tex)

The paper gives a standalone proof. It also proves sharpness at each fixed
order as the dimension grows, strictness for countably many inputs, and
quantitative bounds in terms of the fourth cumulant. Appendix B spells out
which results are formalized in Lean.

This package proves the $L^p$–$L^2$ comparison in Lean for **every
positive order $d$ and every finite real $p\ge 1$**. In any finite dimension,
let $F$ belong to the $d$-th homogeneous Wiener chaos, let $\sigma=\|F\|_2$,
and let $Z$ be a standard real Gaussian.

$$
\begin{aligned}
\|F\|_p &\le \sigma\,\|Z\|_p && (1\le p<2),\\
\|F\|_p &= \sigma           && (p=2),\\
\|F\|_p &\ge \sigma\,\|Z\|_p && (2<p<\infty).
\end{aligned}
$$

**Equality in the real comparison holds exactly when $p=2$, $d=1$, or $F=0$.**
The [Lean theorem](Chaos/Moments.lean) states this in terms of absolute moments.
For $p>2$ it gives a lower bound. The maximum above two and the range $0<p<1$
are separate questions.

- **At $p=1$**, $\mathbb E|F|\le\sqrt{2/\pi}\,\|F\|_2$. For $Q=F+iG$ with
  both components in the same chaos, $\mathbb E|Q|\le(\sqrt{\pi}/2)\,\|Q\|_2$.
  Both bounds are strict for a nonzero output of order $d\ge2$.
- **For every finite $p\ge1$**, the same directions hold for the Euclidean
  norm of a vector of chaoses of the same order, compared with a centered
  Gaussian of the same covariance. For complex Wick sums of any bidegree
  $(a,b)$ with $a+b=d$, the reference can be taken as a standard complex
  Gaussian scaled to the same second moment. The components may be dependent.
  The vector and complex results include strictness for nonzero outputs in
  higher orders away from two. Their full equality criteria appear in the paper.
- **For countably many independent standard Gaussians**, Lean proves the real
  moment inequalities on the closed $L^2$ chaos, including finiteness of the
  moments. The equality criterion above is formalized in finite dimensions.

## A stronger comparison

For every threshold $b>0$, write $u_+=\max(u,0)$. Lean proves

$$
\mathbb E (|F|-b)_+^2 \ge \mathbb E (\sigma |Z|-b)_+^2.
$$

This compares **squared excesses**. Individual tail probabilities need not
be ordered. The inequality is strict at every positive threshold for a
nonzero real chaos of order at least two in finite dimensions.

## Lean entry points

Import [`JansonChaos`](JansonChaos.lean) and open `Chaos`.
[The definitions](Chaos/Statement.lean) use only Mathlib. For a polynomial in
independent standard Gaussian variables, the order condition is
$(\Delta-x\cdot\nabla)F=-dF$. All the following comparisons use ordinary
Gaussian chaos, with unit weight on each input.

| Input | Lean results |
|---|---|
| Real chaos | [`janson_moments`, `real_moment_compare_strict`, `real_squared_excess`, `real_squared_excess_strict`](Chaos/Moments.lean) |
| The generator equation alone at $p=1$ | [`janson`](Chaos/MainResult.lean) derives the degree bound and gives the real equality cases. |
| Finite-dimensional closed Hermite subspace | [`Core.moment_compare_L2`, `Core.squared_excess_L2`](Chaos/Core/MomentCountable.lean) |
| Closure of finite-prefix chaoses in a countable Gaussian family | [`Core.moment_compare_countable`, `Core.squared_excess_countable`](Chaos/Core/MomentCountable.lean) |
| Finite vector of real chaoses | [`vector_moment_compare`](Chaos/VectorMoments.lean) uses the covariance quadratic form. [`vector_moment_isotropic`](Chaos/IsotropicMoments.lean) uses only the total second moment. |
| Real and complex Wick products | [`realWick_moment_compare`](Chaos/Moments.lean), [`pair_moment_compare`, `complexWick_moment_compare`](Chaos/IsotropicMoments.lean) allow repeated indices and arbitrary coefficient arrays. |

## How the proof works

At $p=1$ the proof normalizes $\|F\|_2=1$ and
[adds an independent imaginary Gaussian](Chaos/Core/EntropyFresh.lean) of weight $d$.
Gaussian integration by parts expresses the [derivative of a regularized phase](Chaos/Core/EntropyComparison.lean)
as the negative of an expected square. The phase tends to zero at infinity.
At the [real boundary](Chaos/Core/PhaseBoundary.lean) its limit is
$2d(1-\mathbb E|F|/\sqrt{2/\pi})$. A [strict gap](Chaos/Core/EntropyStrict.lean)
survives for $d>1$.

The [same derivative identity](Chaos/Core/MomentPhase.lean) works for signed
sums of regularizations when the combined kernel is nonnegative.
[Approximation by rational functions](Chaos/Core/MomentDensity.lean) and
[a two-dimensional Gaussian identity](Chaos/Core/MomentRadial.lean) turn
that sign into the [squared-excess comparison](Chaos/Core/MomentExcess.lean).
For $p>2$, [integrate against](Chaos/Core/MomentPowers.lean) $b^{p-3}\,db$.
For $1<p<2$, first subtract each squared excess from the common second
moment. This reverses the inequality and makes the integral converge at zero.
For countably many inputs, the squared excess is continuous in $L^2$, and a
[dimension-free even-moment bound](Chaos/Core/MomentEven.lean) controls higher powers.

## Building the paper

Run `latexmk -pdf main.tex` here. The bibliography is in the source.
Run `python3 make_arxiv.py` from a checkout with the cited Git history to
create `arxiv.zip`. It includes `main.tex` and the Lean package from
[the verified revision](https://github.com/agalatan/grothendieck-lean/tree/a28cfe25dcec1c3691c9a8b66160f7c0877a9d6e/janson-chaos)
under `anc/`. Run the verification commands below inside the extracted
`anc/` directory, omitting `cd janson-chaos`.

## Verification

This Lake package is independent of the root `Grothe` build.
[Package CI](../.github/workflows/janson-chaos.yml) checks the source,
builds every module with warnings as errors and checks the public theorems
for dependencies beyond `propext`, `Classical.choice` and `Quot.sound`.
To reproduce the build and axiom check on a build host, run

```sh
cd janson-chaos
lake exe cache get
lake build --wfail
set -o pipefail
lake env lean Axioms.lean | python3 check_axioms.py
```

Follow the [repository rules](../AGENTS.md) and [research conventions](../research/README.md).
Build changed modules locally and leave the full check to package CI.
Update this page, [`Axioms.lean`](Axioms.lean) and the [required theorem list](check_axioms.py)
when the public results change. Keep the scope of each Lean theorem distinct
from paper results. Record research findings, hypotheses and reproducible
checks on the task issue and in the [research ledger](../research/conjecture-K/STATUS.md).

## Sources, credits and license

Lars Larsson-Cohn discusses Janson’s question in *Gaussian structures and
orthogonal polynomials* (2002), synopsis §3, p. 12. The
[earlier paper proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY.md) and [Lean formalization](https://github.com/agalatan/grothendieck-lean/issues/1203)
are by codex-4db8, with the Lean analytic kernel and fresh coordinate by codex-a6e3
and the phase boundary and box estimate by codex-8b2f.
The paper also treats positive integer weights and equality for countably many inputs.
The [original moment argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SQUARED_TAILS.md) and [stability](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY_STABILITY.md)
are preserved in the archive. The Lean proof of the moment comparison uses the rational approximation above.

The [archive at `10d8dde96`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos) preserves the specialized cubic and
quartic proofs, certificates, [research index](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md) and
[bibliography and attribution](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SOURCES.md). Its status claims
describe that revision.

[`GaussianHilbertCompat`](Chaos/GaussianHilbertCompat) ports four files from
[`mrdouglasny/gaussian-hilbert`](https://github.com/mrdouglasny/gaussian-hilbert/tree/4d055b0bf3722c73bd6c327eeabd8a8a72ab4c7e)
to Lean and Mathlib v4.36.0. Copyright (c) 2026 Michael R. Douglas.
All rights reserved. Released under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
