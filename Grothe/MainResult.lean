-- Grothe/MainResult.lean
import Grothe.Upper.Result
import Grothe.Lower.Cert.HalfTilt
import Grothe.LowerAnalytic.HalfTiltResult
import Grothe.LowerAnalytic.FirstChaosProfile

/-!
# The main result: `1.4022000518 < K_G^ℂ ≤ 1.4044916624`

The double inequality of the repository's goal, stated for the constant `K_G^ℂ` of `Grothe/Statement.lean`, without
hypotheses: `main_bounds`.

* The witness `P₁,₀ − (7519/10000) P₂,₁` has scalar cap `713165/1000000`.
  The sector and variation comparisons yield the exact lower endpoint
  `200000/142633` by finite-matrix transfer.
* **The upper bound** is `Grothe.Upper.constant_le` (`Grothe/Upper/Result.lean`), from a mixture of Gaussian rounding
  channels with bivariate polynomial preprocessors: `Grothe.Upper.bound` gives `V(A) ≤ 1.4044916623522… · C(A)` for
  every finite complex matrix `A`. The lower proof takes the existence of an admissible bound from the same theorem.

That this upper bound is below Haagerup's value `1/γ†` is proved in the article's own Lean package
(`haagerup-article/anc`, theorem `Haagerup.constant_lt_inv_gammaDagger`), not in this target.
-/

namespace Grothe.Statement

open Grothe.LowerAnalytic

/-- The earlier first-chaos endpoint. The high-amplitude part of the pure cubic
proof reuses its scalar estimate `FirstChaosProfile.phase_budget`. -/
theorem first_chaos_endpoint :
    (Grothe.Lower.FirstChaos.endpoint : ℝ) ≤ complexGrothendieckConstant :=
  firstChaosEndpoint_le_of_tailNodeCaps tailNodeCaps_cert ⟨_, Grothe.Upper.bound⟩

/-- Every admissible matrix bound dominates the reciprocal of the pure cubic cap. -/
theorem half_tilt_endpoint :
    (Grothe.Lower.HalfTilt.endpoint : ℝ) ≤ complexGrothendieckConstant := by
  simp only [Grothe.Lower.HalfTilt.endpoint_eq, Rat.cast_div, Rat.cast_ofNat]
  have hne : ∃ K, IsBound K := ⟨_, Grothe.Upper.bound⟩
  exact le_csInf hne fun _ hK ↦
    HalfTilt.lower_unconditional (isBound_iff.mp hK)

/-- **The main result**: the exact lower endpoint rounded strictly downward, and the upper bound of the channel
mixture rounded up. -/
theorem main_bounds :
    (14022000518 / 10000000000 : ℝ) < complexGrothendieckConstant ∧
      complexGrothendieckConstant ≤ 14044916624 / 10000000000 := by
  have hlo : (14022000518 / 10000000000 : ℝ) < complexGrothendieckConstant := by
    refine lt_of_lt_of_le ?_ half_tilt_endpoint
    simpa only [Rat.cast_div, Rat.cast_ofNat] using
      (Rat.cast_lt (K := ℝ)).mpr Grothe.Lower.HalfTilt.rounded_lt
  exact ⟨hlo, Grothe.Upper.constant_le⟩

end Grothe.Statement
