import Grothe.LowerAnalytic.HalfTiltPolarized
import Grothe.LowerAnalytic.HalfTiltSliceKernels
import Grothe.LowerAnalytic.HalfTiltSliceParams

/-!
# The physical identities for the three explicit profiles

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- The interpolation identities specialize to one fixed, explicit triple of
integrals per profile. No scalar enclosure is an input to this statement. -/
def PhysicalIdentities : Prop :=
  ∀ a, ∀ ha : a ∈ profiles,
    let h := SliceParam.good_params ha
    ∀ n : ℕ, 0 < n → ∀ q ∈ H21 n, ∀ c : ℝ, 0 < c → ‖q‖^2 = 2*c^2 →
      2*c^2 ≤ a.limit → Polarized a h.first h.second h.density q c

end Grothe.LowerAnalytic.HalfTilt
