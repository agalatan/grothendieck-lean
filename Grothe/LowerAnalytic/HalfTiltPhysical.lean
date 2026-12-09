import Grothe.LowerAnalytic.HalfTiltProjectionResult
import Grothe.LowerAnalytic.HalfTiltSlicePhysical
import Grothe.LowerAnalytic.HalfTiltSliceSigned

/-!
# Gaussian identities for the actual half-tilt kernels

The two profiles found by vertical integration by parts satisfy the
endpoint response and kernel identities simultaneously. The same
profiles enter both directions of the polarized interpolation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

theorem physical_identities : PhysicalIdentities := by
  apply physical_of_profiles
  intro a ha h
  obtain ⟨p,q,hpq⟩ := h.quadratic_profiles
  have hp := fun t ht => (hpq t ht).1
  have hq := fun t ht => (hpq t ht).2.1
  exact ⟨p, q, h.projection₁ p hp, h.projection₂ q hq,
    h.physical₁ p hp (fun t ht => (hpq t ht).2.2.1),
    h.physical₂ q hq (fun t ht => (hpq t ht).2.2.2)⟩

end Grothe.LowerAnalytic.HalfTilt
