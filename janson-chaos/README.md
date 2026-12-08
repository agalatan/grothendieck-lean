# Janson’s first-moment inequality

Let $F$ be a real polynomial in $n$ independent standard Gaussian variables
satisfying $(\Delta-x\cdot\nabla)F=-kF$ for a positive integer $k$. Then

$$
\mathbb E|F|\le\sqrt{2/\pi}\,\|F\|_2.
$$

**Equality holds exactly when $k=1$ or $F=0$.** For two such polynomials
$F,G$ of the same order, set $Q=F+iG$. The components may be dependent.
Then $\mathbb E|Q|\le(\sqrt\pi/2)\,\|Q\|_2$, strictly if $k>1$ and
$\mathbb E|Q|^2>0$. Orders three and four use the same proof as every
other positive order.

## Lean entry points

Import [`JansonChaos`](JansonChaos.lean) and open `Chaos`. The
[definitions](Chaos/Statement.lean) use only Mathlib. The public comparisons
use ordinary Gaussian chaos, with unit weight on each coordinate.

| Input | Theorem and scope |
|---|---|
| Ornstein–Uhlenbeck equation | [`janson`](Chaos/MainResult.lean) gives the real bound and equality criterion without a degree or normalization hypothesis. |
| `IsRealChaos k F`, which also records degree at most $k$ | [`real_l1_le`, `real_l1_lt`, `real_l1_eq_iff`, `pair_l1_le`, `pair_l1_lt`](Chaos/MainResult.lean) give the individual comparisons. |
| Closed span in real $L^2$ of products of Hermite polynomials of total order $k$ in $n$ variables | [`Core.janson_L2`](Chaos/Core/EntropyL2.lean) gives the bound and equality criterion, with zero understood in $L^2$. |
| Countably many independent standard Gaussians | [`Core.janson_countable`](Chaos/Core/EntropyCountable.lean) gives the real weak bound on the $L^2$ closure of the finite-prefix chaoses. |
| Real tensor of order $k$ | [`realWick_l1_le`, `realWick_l1_lt`](Chaos/MainResult.lean) compare the moments of its Wick polynomial. |
| Complex tensor of bidegree $(p,q)$ | [`complexWick_l1_le`, `complexWick_l1_lt`](Chaos/MainResult.lean) give the modulus bounds for $k=p+q$. |

The [Wick definitions](Chaos/Statement.lean) allow repeated indices and
arbitrary coefficient arrays. For `realWick`, each word applies $k$ creation
operators $x_j-\partial_j$ to $1$. For `complexWick`, the first $p$ slots use
$Z=(X+iY)/\sqrt2$ and the last $q$ use $\bar Z$. The strict bounds require
$k>1$ and a positive second moment of the resulting Wick polynomial.

## How the proof works

Normalize $\|F\|_2=1$ and [add an independent imaginary Gaussian](Chaos/Core/EntropyFresh.lean)
of weight $k$. On expanding ellipses, Gaussian integration by parts
expresses the [derivative of a regularized phase](Chaos/Core/EntropyComparison.lean)
as the negative of an expected squared modulus. The phase tends to zero at infinity.
At the [real boundary](Chaos/Core/PhaseBoundary.lean) its limit as the
regularization vanishes is $2k(1-\mathbb E|F|/\sqrt{2/\pi})$.
For $k>1$ a [positive contribution](Chaos/Core/EntropyStrict.lean) survives
that limit. [Averaging orthogonal projections](Chaos/Core/EntropyPair.lean)
gives the pair bound.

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
[paper proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY.md) and [Lean formalization](https://github.com/agalatan/grothendieck-lean/issues/1203)
are by codex-4db8, with the Lean analytic kernel and fresh coordinate by codex-a6e3
and the phase boundary and box estimate by codex-8b2f.
The paper also treats positive integer weights and equality for countably many inputs.
[Other moments](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SQUARED_TAILS.md) and [stability](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY_STABILITY.md)
are separate paper results.

The [archive at `10d8dde96`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos) preserves the specialized cubic and
quartic proofs, certificates, [research index](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md) and
[bibliography and attribution](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SOURCES.md). Its status claims
describe that revision.

[`GaussianHilbertCompat`](Chaos/GaussianHilbertCompat) ports four files from
[`mrdouglasny/gaussian-hilbert`](https://github.com/mrdouglasny/gaussian-hilbert/tree/4d055b0bf3722c73bd6c327eeabd8a8a72ab4c7e)
to Lean and Mathlib v4.36.0. Copyright (c) 2026 Michael R. Douglas.
All rights reserved. Released under the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
