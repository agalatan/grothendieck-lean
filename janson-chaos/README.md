# Janson’s first-moment inequality

For a real polynomial $F$ in $n$ independent standard Gaussian variables, assume
$(\Delta-x\cdot\nabla)F=-dF$ for a positive integer $d$. Then
$$
\mathbb E |F| \le \sqrt{2/\pi}\,(\mathbb E F^2)^{1/2}.
$$
[`Chaos.Core.janson`](Chaos/Core/EntropyEquality.lean) proves this for every
$n$ and $d$. **Equality holds exactly when $d=1$ or $F=0$.** There is no
normalization or extra degree assumption.

For two such polynomials $F,G$ of the same order, set $Q=F+iG$. The
[pair theorem](Chaos/Core/EntropyPair.lean) gives
$\mathbb E|Q|\le(\sqrt\pi/2)(\mathbb E|Q|^2)^{1/2}$.
It is strict for $d\ge2$ when the second moment is positive.
No independence between the components is required.

## Using the proof

Import `JansonChaos` and open `Chaos.Core`. The polynomial predicate
[`WienerChaos d F`](Chaos/Core/Gaussian.lean) records a degree bound as well as
the eigenvalue equation. Given `hF : WienerChaos d F`, the methods
`hF.l1_le`, `hF.l1_lt` and `hF.l1_eq_iff` give the real results.
Use `hF.pair_l1_le hG` and `hF.pair_l1_lt hG` for pairs. The
[cubic and quartic cases](LEAN_PROOFS.md) specialize the same theorems.

This Lake package is independent of the root `Grothe` proof. Its
[workflow](../.github/workflows/janson-chaos.yml) builds every module and
checks the [axiom report](Axioms.lean). To reproduce the package check on a build host, run

```sh
cd janson-chaos
lake exe cache get
lake build --wfail
lake env lean Axioms.lean | python3 check_axioms.py
```

The [paper proof](ENTROPY.md) also treats countably many inputs and positive
integer weights. The [extensions to other moments](SQUARED_TAILS.md) and
[quantitative stability](ENTROPY_STABILITY.md) are separate paper results.
The [previous package](https://github.com/agalatan/grothendieck-lean/tree/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos)
preserves the specialized Wick APIs, certificates, and their replay tools.

### Research & documentation map

| Entry point | Scope |
|---|---|
| [`RESEARCH.md`](RESEARCH.md) | Master thematic index of all `[Lean]`, `[P]`, and `[P+C]` results across all orders $d$ |
| [`LEAN_PROOFS.md`](LEAN_PROOFS.md) · [`STABILITY.md`](STABILITY.md) | All-order proof, historical cubic and quartic arguments and cumulant-gap transfer to common weighted supports |
| [`WARING_ALL_DEGREES.md`](WARING_ALL_DEGREES.md) · [`WARING.md`](WARING.md) · [`BLOCKS.md`](BLOCKS.md) | Orthogonal Waring estimates (higher orders under review), disjoint Hermite products (`P`), and shared-coefficient blocks (`P`) |
| [`SYMMETRIC.md`](SYMMETRIC.md) · [`TRANSVERSAL_AND_SEMIGROUP.md`](TRANSVERSAL_AND_SEMIGROUP.md) · [`DIRECTIONS.md`](DIRECTIONS.md) | Weighted elementary symmetric chaos, 1-transversal hypergraphs, Rademacher–ChiSquare tilts, exact planar $n=2$ proof, derivative-free semigroup kernel $K_\lambda$, and affine zero hyperplanes |
| [`SMALL_RADIAL.md`](SMALL_RADIAL.md) · [`DAMPED.md`](DAMPED.md) · [`SHIFT.md`](SHIFT.md) · [`MIXTURE.md`](MIXTURE.md) · [`KYFAN.md`](KYFAN.md) | Quadratic dimension ranges ($n \le \frac{6}{5}d^2$ from $d=5$, $n \le \frac{3}{2}d^2$ from $d=13$, closing all fixed $1 \le n \le 30$) and subspace gradient concentration |
| [`STEIN.md`](STEIN.md) · [`SPECTRAL.md`](SPECTRAL.md) · [`GRAM.md`](GRAM.md) · [`TENSORS.md`](TENSORS.md) · [`SLICES.md`](SLICES.md) | Near-Gaussian collars, joint summed-mode & spectral bounds, asymmetric tensor flattenings, and multilinear slices |
| [`PROJECTIONS.md`](PROJECTIONS.md) · [`NODAL.md`](NODAL.md) · [`NODAL_SIGN.md`](NODAL_SIGN.md) · [`LIMITS.md`](LIMITS.md) · [`MELLIN.md`](MELLIN.md) · [`TILT.md`](TILT.md) | Projection duality, nodal perimeter / Kac–Rice Crofton, graded-closure maximizer attainment, and strict nodal sign $S > 0$ |
| [`BARRIERS.md`](BARRIERS.md) · [`OPEN_PROBLEMS.md`](OPEN_PROBLEMS.md) · [`SOURCES.md`](SOURCES.md) | Unified catalogue of 14 disproved shortcuts (`False`), remaining questions, and replay commands |
