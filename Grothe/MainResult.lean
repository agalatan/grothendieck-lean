-- Grothe/MainResult.lean
import Grothe.Upper.Result
import Grothe.LowerAnalytic.CapNodes
import Grothe.LowerAnalytic.FirstChaosProfile

/-!
# The main result: `1.4020554349 < K_G^ℂ ≤ 1.4044933607`

The double inequality of the repository's goal, stated for the constant `K_G^ℂ` of `Grothe/Statement.lean`, without
hypotheses: `main_bounds`.

* The lower proof retunes the identity-tail witness with the first-chaos projector.
  Synchronized transported Stein cuts priced at the sharp cubic first-moment cap `√π/2` and the
  sharp all-buffer PVD remote cubic energy cap (`τ^2 + t^2 ≤ π/4`) couple rows `06`, `07`, `09`,
  and `13` across the upper physical amplitude range up to `√π/2`. The verified node caps give
  the exact reciprocal in `first_chaos_endpoint`.
* **The upper bound** is `Grothe.Upper.constant_le` (`Grothe/Upper/Result.lean`), from a mixture of Gaussian rounding
  channels with bivariate polynomial preprocessors: `Grothe.Upper.bound` gives `V(A) ≤ 1.4044933606974… · C(A)` for
  every finite complex matrix `A`. The lower proof takes the existence of an admissible bound from the same theorem.

That this upper bound is below Haagerup's value `1/γ†` is proved in the article's own Lean package
(`haagerup-article/anc`, theorem `Haagerup.constant_lt_inv_gammaDagger`), not in this target.
-/

namespace Grothe.Statement

open Grothe.LowerAnalytic

/-- The exact finite-matrix lower endpoint of the first-chaos retuning. -/
theorem first_chaos_endpoint :
    (Grothe.Lower.FirstChaos.endpoint : ℝ) ≤ complexGrothendieckConstant :=
  firstChaosEndpoint_le_of_tailNodeCaps tailNodeCaps_cert ⟨_, Grothe.Upper.bound⟩

/-- **The main result**: the exact lower endpoint rounded strictly downward, and the upper bound of the channel
mixture rounded up. -/
theorem main_bounds :
    (14020554349 / 10000000000 : ℝ) < complexGrothendieckConstant ∧
      complexGrothendieckConstant ≤ 14044933607 / 10000000000 := by
  have hlo : (14020554349 / 10000000000 : ℝ) < complexGrothendieckConstant := by
    refine lt_of_lt_of_le ?_ first_chaos_endpoint
    simpa only [Rat.cast_div, Rat.cast_ofNat] using
      (Rat.cast_lt (K := ℝ)).mpr Grothe.Lower.FirstChaos.rounded_lt
  exact ⟨hlo, Grothe.Upper.constant_le⟩

end Grothe.Statement
