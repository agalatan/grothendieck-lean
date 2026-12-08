import Chaos.MainResult
import Chaos.Core.EntropyCountable

/-!
# Janson's sharp Gaussian comparison

In every positive order, E|F| ≤ √(2/π) ‖F‖₂ for real chaos, including countably many inputs.
For two finite-dimensional components the factor is √π/2. Both bounds are strict for
nonzero finite-dimensional chaoses of order at least two.

See `Chaos.Statement` for the Gaussian law and generator, `Chaos.MainResult` for the
integral statements, `Chaos.Core.EntropyL2` for the closed Hermite subspace, and
`Chaos.Core.EntropyCountable` for the weak inequality on a countable Gaussian family.
All public comparisons use ordinary (unit-weight) chaos.
-/
