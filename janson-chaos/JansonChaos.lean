import Chaos.AnyOrder
import Chaos.Core.HarmonicFourth
import Chaos.Core.HermiteAffineChaos
import Chaos.Core.HermiteInterval
import Chaos.Core.ModePairing
import Chaos.Core.QuadraticProjection
import Chaos.Third.MainResult
import Chaos.Fourth.MainResult

/-!
# Absolute moments of Wiener chaos

Root of the `janson-chaos` package. For arbitrary positive orders, `Chaos.AnyOrder`
gives radial and harmonic comparison criteria, a fourth-cumulant lower bound and
an estimate of the absolute moment. `Chaos.Core.HermiteAffineChaos` proves strict
comparison for an active expansion in a direction with an affine zero.
`Chaos.Core.HermiteNorm` gives the exact maximum over single Hermites of order
at least two. The sharp comparison in all orders and dimensions remains open.
The full degree-three and degree-four statements are in `Chaos/Third/Statement.lean` and
`Chaos/Fourth/Statement.lean` (definitions only, `Mathlib` imports only); the theorems are in the two
`MainResult.lean` files. The library also builds every other module under `Chaos/` (`lakefile.toml`).
-/
