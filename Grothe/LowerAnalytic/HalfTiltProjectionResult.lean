import Grothe.LowerAnalytic.HalfTiltProjectionCoord
import Grothe.LowerAnalytic.HalfTiltProjectionPhysical
import Grothe.LowerAnalytic.HalfTiltSliceDeficit
import Grothe.LowerAnalytic.HalfTiltSliceRegular
import Grothe.LowerAnalytic.HalfTiltProjectionIdentities

/-!
# From the two visible profiles to the physical identities

The marginal and its derivatives already supply the deficit potential. The
remaining profile inputs are the two scalar signed projections and the matching
pointwise kernels.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Holomorphic

theorem physical_of_profiles
    (H : ∀ a, ∀ ha : a ∈ profiles,
      let h := SliceParam.good_params ha
      ∃ p₁ p₂ : Profile,
        (∀ s : ℝ, projectionOne a s = -2*s*p₁.h (s^2)) ∧
        (∀ s : ℝ, projectionTwo a s = -2*s*p₂.h (s^2)) ∧
        (∀ v u : ℝ, 0 ≤ v → h.first v u = p₁.physical v u) ∧
        (∀ v u : ℝ, 0 ≤ v → h.second v u = p₂.physical v u)) :
    PhysicalIdentities := by
  intro a ha h n hn q hq c hc hu _
  obtain ⟨p₁, p₂, hs₁, hs₂, hk, hl⟩ := H a ha
  obtain ⟨p₀, hp⟩ := h.marginal_profile
  obtain ⟨D, h₀, h₁, h₂⟩ := h.potential_derivatives a.coord_int hc
  refine polarized_of_projections a hn hq hc hu h.first h.second h.density p₁ p₂ p₀ D
    hs₁ hs₂ (fun v hv ↦ hk v _ hv) (fun v hv ↦ hl v _ hv) h₀ ?_ ?_ (fun v hv ↦ (hp v hv).2)
  · intro y
    unfold projectionPotential
    simpa only [a.coord_eq] using! h₁ y
  · intro y
    rw [(hp _ (by positivity : 0 ≤ c^2*y^2)).1]
    exact h₂ y

end Grothe.LowerAnalytic.HalfTilt
