import Chaos.IsotropicMoments
import Chaos.VectorIsotropic
import Chaos.Polarized
import Chaos.Core.MomentCountable
import Chaos.Sharpness
import Chaos.Density
import Chaos.DensitySphere

/-!
# Gaussian chaos comparisons for all orders and moments

In every positive order the Gaussian with matching variance bounds real absolute
moments from above for 1 ≤ p ≤ 2 and from below for p ≥ 2. In finite dimensions
equality holds exactly at p = 2, in the first chaos, or for zero.

Read `Chaos.Statement` and `Chaos.Moments` for the real theorem and squared excesses,
`Chaos.MainResult` for the first absolute moment, `Chaos.VectorMoments`,
`Chaos.IsotropicMoments` and `Chaos.VectorIsotropic` for vector and complex outputs,
`Chaos.Core.MomentCountable` for the real closed Hermite subspaces, including the
weak inequalities for countably many Gaussian inputs, and `Chaos.Density` for an exact
positive formula for the first-moment deficit, with `Chaos.DensitySphere` for its
version on spheres for the squared-excess gap. All inputs have unit weight.
`Chaos.Sharpness` shows that the constants cannot be improved in any fixed order.
-/
