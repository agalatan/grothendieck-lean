import Chaos.AnyOrder
import Chaos.Core.EntropyKernel
import Chaos.Core.HarmonicFourth
import Chaos.Core.ModePairing
import Chaos.Core.PhaseBoundary
import Chaos.Core.QuadraticProjection
import Chaos.Core.EntropyFresh
import Chaos.Third.MainResult
import Chaos.Fourth.MainResult

/-!
# Absolute moments of Wiener chaos

Root of the `janson-chaos` package. For arbitrary positive orders, `Chaos.AnyOrder`
gives radial and harmonic comparison criteria, a fourth-cumulant lower bound and
an estimate of the absolute moment. The sharp comparison in all orders and
dimensions remains open.
The full degree-three and degree-four statements are in `Chaos/Third/Statement.lean` and
`Chaos/Fourth/Statement.lean` (definitions only, `Mathlib` imports only); the theorems are in the two
`MainResult.lean` files. The library also builds every other module under `Chaos/` (`lakefile.toml`).
-/
