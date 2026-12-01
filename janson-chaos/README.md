# janson-chaos

Lean proofs of the sharp `L¹`–`L²` inequality `E|F| < √(2/π) ‖F‖₂` on the real Wiener chaos of degree 3 and 4,
in every dimension, and of `E|Q| < (√π/2) ‖Q‖₂` on the complex chaoses `H_{2,1}`, `H_{3,1}`, `H_{2,2}`
(the case `p = 1` of Janson's problem). Issue #1028.

A self-contained Lake package with its own `lakefile.toml`, `lean-toolchain` and `lake-manifest.json`, independent of
the root `Grothe` package. CI: `.github/workflows/janson-chaos.yml`.

```sh
cd janson-chaos
lake exe cache get                      # Mathlib's compiled files
lake build                              # the library JansonChaos (every module under Grothe/Chaos/)
lake env lean Axioms.lean | python3 check_axioms.py
python3 tools/gen_third_chaos.py --check
python3 tools/gen_fourth_chaos.py --check
```

| Path | Content |
|---|---|
| `Grothe/Chaos/Third/` | degree 3; statements in `Statement.lean`, theorems in `MainResult.lean` |
| `Grothe/Chaos/Fourth/` | degree 4; statements in `Statement.lean`, theorems in `MainResult.lean` |
| `data/third-chaos/`, `data/fourth-chaos/` | certificate data of the generated modules |
| `tools/` | generators of those modules (`--check` verifies them byte for byte) |
| `scripts/` | tests of the generators |

The modules keep the names they had in the root package (`Grothe.Chaos.*`). `Grothe/Chaos/Third` also stays in the
root package for now, because the main lower-bound proof uses it (`Grothe/LowerAnalytic/ThirdChaosBridge.lean`); the
root copy goes when the root depends on this package (next full-build batch, #1027).

`gaussian-hilbert` and `gaussian-field` are required but not imported yet (#1028, Phase 2).
