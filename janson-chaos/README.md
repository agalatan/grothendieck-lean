# janson-chaos

This package studies the sharp `L¹`–`L²` comparison in Janson’s problem at `p = 1`.

* In every dimension, the Lean proofs give `E|F| < √(2/π) ‖F‖₂` for nonzero real chaos
  of order 2, 3 or 4. The complex bound `E|Q| < (√π/2) ‖Q‖₂` holds for nonzero pairs
  of real quadratic chaoses and for nonzero complex chaos of bidegree
  [`(1,1)`](Chaos/NearGauss/Wick11.lean), `(2,1)`, `(3,1)` or `(2,2)`
  ([#1028](https://github.com/agalatan/grothendieck-lean/issues/1028)).
  At order 2 the [signed Stein identity](STEIN.md#the-signed-identity-in-lean) also gives
  an explicit lower bound on the real deficit in terms of the fourth cumulant.
* For arbitrary positive orders, [Chaos.AnyOrder](Chaos/AnyOrder.lean) gives sufficient
  dimension and harmonicity conditions, a lower bound for the fourth cumulant and an
  absolute-moment estimate. For example, the strict real comparison holds for
  `1 ≤ n < d` and for `1 ≤ n ≤ 2d` when `d ≥ 112`
  ([#1057](https://github.com/agalatan/grothendieck-lean/issues/1057)).

The unrestricted real comparison for all orders `d ≥ 5` remains open.
[Research notes](RESEARCH.md) distinguish the Lean theorems from paper arguments,
computational certificates and [open questions](OPEN_PROBLEMS.md).

A self-contained Lake package with its own `lakefile.toml`, `lean-toolchain` and `lake-manifest.json`,
independent of the root `Grothe` package. CI: `.github/workflows/janson-chaos.yml`.

```sh
cd janson-chaos
lake exe cache get                      # Mathlib's compiled files
lake build --wfail                      # the library JansonChaos (every module under Chaos/)
lake env lean Axioms.lean | python3 check_axioms.py
python3 tools/gen_third_chaos.py --check
python3 tools/gen_fourth_chaos.py --check
for t in scripts/test_*.py; do python3 "$t"; done
```

| Path | Content |
|---|---|
| `Chaos/GaussianHilbertCompat/` | finite-dimensional `gaussian-hilbert` Wiener-chaos & OU eigenfunction core (`v4.36.0`) |
| [`Chaos/AnyOrder.lean`](Chaos/AnyOrder.lean) | arbitrary-order radial, harmonic and moment bounds |
| `Chaos/Core/` | degree-generic Gaussian expectation, Stein/Mehler calculus, complex-to-real transfer |
| `Chaos/SOS/` | shared integer polynomial, Bernstein/Sylvester/Bareiss, `CInt` kernel & BSP tree engine |
| `Chaos/NearGauss/` | shared 1D Mehler–Stein resolvent kernel (`Kernel1D.lean`) |
| `Chaos/Third/` | degree 3; statements in `Statement.lean`, theorems in `MainResult.lean` |
| `Chaos/Fourth/` | degree 4 (Zero-Gram Schur–Sylvester–Bernstein SOS shards); statements in `Statement.lean`, theorems in `MainResult.lean` |
| `data/third-chaos/`, `data/fourth-chaos/` | SHA-256-verified JSON certificate data for the generated modules |
| `tools/` | deterministic generators (`chaos_cert_common.py`, `gen_third_chaos.py`, `gen_fourth_chaos.py`) |
| `scripts/` | unit tests for the generators (`--check`, roundtrip, drift, and SHA-256 tamper checks) |

### Research & documentation map

| Entry point | Scope |
|---|---|
| [`RESEARCH.md`](RESEARCH.md) | Master thematic index of all `[Lean]`, `[P]`, and `[P+C]` results across all orders $d$ |
| [`LEAN_PROOFS.md`](LEAN_PROOFS.md) · [`STABILITY.md`](STABILITY.md) | Walkthrough of the $d = 3, 4$ Lean formalizations and cumulant-gap transfer to common weighted supports |
| [`WARING_ALL_DEGREES.md`](WARING_ALL_DEGREES.md) · [`WARING.md`](WARING.md) · [`BLOCKS.md`](BLOCKS.md) | Orthogonal Waring estimates (higher orders under review), disjoint Hermite products (`P`), and shared-coefficient blocks (`P`) |
| [`SYMMETRIC.md`](SYMMETRIC.md) · [`TRANSVERSAL_AND_SEMIGROUP.md`](TRANSVERSAL_AND_SEMIGROUP.md) · [`DIRECTIONS.md`](DIRECTIONS.md) | Weighted elementary symmetric chaos, 1-transversal hypergraphs, Rademacher–ChiSquare tilts, exact planar $n=2$ proof, derivative-free semigroup kernel $K_\lambda$, and affine zero hyperplanes |
| [`SMALL_RADIAL.md`](SMALL_RADIAL.md) · [`DAMPED.md`](DAMPED.md) · [`SHIFT.md`](SHIFT.md) · [`MIXTURE.md`](MIXTURE.md) · [`KYFAN.md`](KYFAN.md) | Quadratic dimension ranges ($n \le \frac{6}{5}d^2$ from $d=5$, $n \le \frac{3}{2}d^2$ from $d=13$, closing all fixed $1 \le n \le 30$) and subspace gradient concentration |
| [`STEIN.md`](STEIN.md) · [`SPECTRAL.md`](SPECTRAL.md) · [`GRAM.md`](GRAM.md) · [`TENSORS.md`](TENSORS.md) · [`SLICES.md`](SLICES.md) | Near-Gaussian collars, joint summed-mode & spectral bounds, asymmetric tensor flattenings, and multilinear slices |
| [`PROJECTIONS.md`](PROJECTIONS.md) · [`NODAL.md`](NODAL.md) · [`NODAL_SIGN.md`](NODAL_SIGN.md) · [`LIMITS.md`](LIMITS.md) · [`MELLIN.md`](MELLIN.md) · [`TILT.md`](TILT.md) | Projection duality, nodal perimeter / Kac–Rice Crofton, graded-closure maximizer attainment, and strict nodal sign $S > 0$ |
| [`BARRIERS.md`](BARRIERS.md) · [`OPEN_PROBLEMS.md`](OPEN_PROBLEMS.md) · [`SOURCES.md`](SOURCES.md) | Unified catalogue of 14 disproved shortcuts (`False`), remaining open problems for $d \ge 5$, and replay commands |

The modules and their namespaces are `Chaos.*` (they moved here from the root package's
`Grothe/Chaos/`, #1028). The root package still keeps its own copy `Grothe/Chaos/Third` (namespace
`Grothe.Chaos.Third`), because the main lower-bound proof uses it
(`Grothe/LowerAnalytic/ThirdChaosBridge.lean`); the root copy goes when the root depends on this
package (next full-build batch, #1027).

`Chaos/GaussianHilbertCompat/` embeds the finite-dimensional Wiener-chaos & Hermite-eigenfunction
core from `gaussian-hilbert` (upstream pins an older Lean/Mathlib version), ported cleanly to
Lean/Mathlib `v4.36.0` as the shared degree-generic foundation for `d = 3`, `d = 4`, and the
arbitrary-order results.
