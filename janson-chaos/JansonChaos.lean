import Chaos.AngularClipping
import Chaos.IsotropicMoments
import Chaos.Core.MomentCountable

/-!
# Gaussian chaos comparisons for all orders and moments

In every positive order the Gaussian with matching variance bounds real absolute
moments from above for 1 ≤ p ≤ 2 and from below for p ≥ 2. In finite dimensions
equality holds exactly at p = 2, in the first chaos, or for zero.

Read `Chaos.Statement` and `Chaos.Moments` for the real theorem and squared excesses,
`Chaos.MainResult` for the first absolute moment, `Chaos.VectorMoments` and
`Chaos.IsotropicMoments` for vector and complex outputs, and
`Chaos.Core.MomentCountable` for the real closed Hermite subspaces, including the
weak inequalities for countably many Gaussian inputs. All inputs have unit weight.
`Chaos.AngularClipping` bounds a clipped radial quadratic for a pair of components.
-/
