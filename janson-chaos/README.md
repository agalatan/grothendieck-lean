# janson-chaos

Lean proofs of the sharp `L¹`–`L²` inequality `E|F| < √(2/π) ‖F‖₂` on the real Wiener chaos of
degree 3 and 4, in every dimension, and of `E|Q| < (√π/2) ‖Q‖₂` on the complex chaoses
`H_{2,1}`, `H_{3,1}`, `H_{2,2}` (the case `p = 1` of Janson's problem). Issue #1028.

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
| `Chaos/Core/` | degree-generic Gaussian expectation, Stein/Mehler calculus, complex-to-real transfer |
| `Chaos/SOS/` | shared integer polynomial, Bernstein/Sylvester/Bareiss, `CInt` kernel & BSP tree engine |
| `Chaos/NearGauss/` | shared 1D Mehler–Stein resolvent kernel (`Kernel1D.lean`) |
| `Chaos/Third/` | degree 3; statements in `Statement.lean`, theorems in `MainResult.lean` |
| `Chaos/Fourth/` | degree 4 (Zero-Gram Schur–Sylvester–Bernstein SOS shards); statements in `Statement.lean`, theorems in `MainResult.lean` |
| `data/third-chaos/`, `data/fourth-chaos/` | SHA-256-verified JSON certificate data for the generated modules |
| `tools/` | deterministic generators (`chaos_cert_common.py`, `gen_third_chaos.py`, `gen_fourth_chaos.py`) |
| `scripts/` | unit tests for the generators (`--check`, roundtrip, drift, and SHA-256 tamper checks) |

The modules and their namespaces are `Chaos.*` (they moved here from the root package's
`Grothe/Chaos/`, #1028). The root package still keeps its own copy `Grothe/Chaos/Third` (namespace
`Grothe.Chaos.Third`), because the main lower-bound proof uses it
(`Grothe/LowerAnalytic/ThirdChaosBridge.lean`); the root copy goes when the root depends on this
package (next full-build batch, #1027).

`Chaos/GaussianHilbertCompat/` embeds the finite-dimensional Wiener-chaos & Hermite-eigenfunction
core from `gaussian-hilbert` (upstream pins an older Lean/Mathlib version), ported cleanly to
Lean/Mathlib `v4.36.0` as the shared degree-generic foundation for `d = 3`, `d = 4`, and future
`d = 5` (`Chaos/Fifth/`).
