-- Grothe/MainResult.lean
import Grothe.StatementBridges
import Grothe.Upper.Result
import Grothe.Lower.Cert.HalfTilt
import Grothe.LowerAnalytic.RadialTail.PairCap
import Grothe.LowerAnalytic.HalfTiltResult

/-!
# The main result `1.402258124 < K_G^ℂ ≤ 1.4044791474`

The double inequality of the repository's goal, stated for the constant `K_G^ℂ` of `Grothe/Statement.lean`, without
hypotheses: `main_bounds`.

* The witness `(P₁,₀ − (756372/1000000) P₂,₁ + ν I)/(1 + ν)` with `ν = 975/10000000000`
  has scalar cap `71313546549/100000000000`. The finite-matrix transfer gives the
  exact lower endpoint `100000000000/71313546549`.
* **The upper bound** is `Grothe.Upper.constant_le` (`Grothe/Upper/Result.lean`), from a mixture of Gaussian rounding
  channels with bivariate polynomial preprocessors: `Grothe.Upper.bound` gives `V(A) ≤ 1.4044791473011… · C(A)` for
  every finite complex matrix `A`. The lower proof takes the existence of an admissible bound from the same theorem.

That this upper bound is below Haagerup's value `1/γ†` is proved in the article's own Lean package
(`haagerup-article/anc`, theorem `Haagerup.constant_lt_inv_gammaDagger`), not in this target.
-/

namespace Grothe.LowerAnalytic.RadialTail

/-- The perturbed pair estimate with the node, sector and Rice certificates inserted. -/
theorem pair_cap_cert : PairCap :=
  pair_cap tailNodeCaps_cert (HalfTilt.low_amplitude tailNodeCaps_cert)
    (HalfTilt.base_of_sectors HalfTilt.sector_comparison HalfTilt.variation_comparison)
    (HalfTilt.prices_of_samples HalfTilt.riceSamples_cert)

/-- Every admissible finite-matrix bound dominates the perturbed endpoint. -/
theorem lower_unconditional {K : ℝ} (hK : IsGrothendieckBound K) :
    100000000000/71313546549 ≤ K :=
  lower_of_pair_cap pair_cap_cert hK

end Grothe.LowerAnalytic.RadialTail

namespace Grothe.Statement

open Grothe.LowerAnalytic

/-- The exact endpoint from the identity perturbation and phase separation. -/
theorem half_tilt_endpoint :
    (Grothe.Lower.HalfTilt.endpoint : ℝ) ≤ complexGrothendieckConstant := by
  simp only [Grothe.Lower.HalfTilt.endpoint_eq, Rat.cast_div, Rat.cast_ofNat]
  have hne : ∃ K, IsBound K := ⟨_, Grothe.Upper.bound⟩
  exact le_csInf hne fun _ hK ↦
    RadialTail.lower_unconditional (isBound_iff.mp hK)

/-- **The main result**: the exact lower endpoint rounded strictly downward, and the upper bound of the channel
mixture rounded up. -/
theorem main_bounds :
    (14022581240 / 10000000000 : ℝ) < complexGrothendieckConstant ∧
      complexGrothendieckConstant ≤ 14044791474 / 10000000000 := by
  have hlo : (14022581240 / 10000000000 : ℝ) < complexGrothendieckConstant := by
    refine lt_of_lt_of_le ?_ half_tilt_endpoint
    simpa only [Rat.cast_div, Rat.cast_ofNat] using
      (Rat.cast_lt (K := ℝ)).mpr Grothe.Lower.HalfTilt.rounded_lt
  exact ⟨hlo, Grothe.Upper.constant_le⟩

end Grothe.Statement
