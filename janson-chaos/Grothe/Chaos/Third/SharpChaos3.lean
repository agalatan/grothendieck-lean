import Grothe.Chaos.Third.NearGauss
import Grothe.Chaos.Core.ComplexTransfer

/-!
# Sharp `L¹`–`L²` inequalities on real third Wiener chaos `V₃(ℝᵈ)` and circular cubics

Assembles the near-Gaussian two-step Stein resolvent on `(0, 1 / 1730]`
(`Grothe/Chaos/Third/NearGauss.lean`) and the collar + bulk piecewise-polynomial SOS slabs on
`[1 / 2000, 90]` (`Grothe/Chaos/Third/SOSSlabs.lean`), and transfers the sharp real bound to
circular cubic pairs via `Grothe.Chaos.Core.chaos_pair_l1_lt_sqrt_pi_div_two`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Filter MeasureTheory MvPolynomial Real Set
open scoped Topology

namespace Grothe.Chaos.Third

noncomputable section

/-! ### Section 1: Sharp `L¹`–`L²` inequality on real third Wiener chaos `V₃(ℝᵈ)` -/

/-- **Sharp Gaussian `L¹` strict inequality on unit `V₃(ℝᵈ)`**: every normalized real third-chaos
polynomial `F ∈ V₃(ℝᵈ)` (`Chaos3 F`, `gaussE d (F * F) = 1`) satisfies
`∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π)`. -/
theorem chaos3_l1_lt_sqrt_two_div_pi_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  by_cases hs : gaussE d (F ^ 4) - 3 ≤ 1 / 2000
  · exact chaos3_l1_lt_sqrt_two_div_pi_of_s_le hF hF2 (hs.trans (by norm_num))
  · exact chaos3_l1_lt_sqrt_two_div_pi_of_s_ge hF hF2 (by linarith)

/-- **Sharp homogeneous strict `L¹`–`L²` inequality on `V₃(ℝᵈ)`**: for every `F ∈ V₃(ℝᵈ)` with
`0 < gaussE d (F * F)`, `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π) * √(gaussE d (F * F))`. -/
theorem chaos3_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hpos : 0 < gaussE d (F * F)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) :=
  chaos3_l1_lt_of_unit_lt (fun _ hG hG2 ↦ chaos3_l1_lt_sqrt_two_div_pi_unit hG hG2) hF hpos

/-- **Sharp global `L¹`–`L²` inequality on `V₃(ℝᵈ)`**: for every `d : ℕ` and `F ∈ V₃(ℝᵈ)`,
`∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / π) * √(gaussE d (F * F))`. -/
theorem chaos3_l1_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F * F)) :=
  chaos3_l1_le_of_unit_lt (fun _ hG hG2 ↦ chaos3_l1_lt_sqrt_two_div_pi_unit hG hG2) hF

/-! ### Section 2: Sharp circular cubic `L¹` bound via `Core.chaos_pair_l1_lt_sqrt_pi_div_two` -/

/-- **Sharp circular cubic `L¹` inequality**: for every normalized circular third-chaos pair
`(a, b)` (`Chaos3 a`, `Circular J a b`, `gaussE d (a * a) = 1 / 2`),
`∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √π / 2`. -/
theorem integral_sqrt_radU_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos3 a)
    (haa : gaussE d (a * a) = 1 / 2) (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √Real.pi / 2 := by
  have hb : Chaos3 b := hc.chaos3_right ha
  have hE := gaussE_isGaussianExpectation d
  have hbb : gaussE d (b * b) = 1 / 2 := by
    rw [← hc.gE_sq_eq hE, haa]
  have hU1 : gaussE d (a ^ 2 + b ^ 2) = 1 := by
    rw [map_add, sq, sq, haa, hbb]; norm_num
  have h := Core.chaos_pair_l1_lt_sqrt_pi_div_two (a := a) (b := b)
    (fun θ hθ ↦ by
      have hFθ : Chaos3 (C (Real.cos θ) * a - C (Real.sin θ) * b) :=
        (hb.const_mul (Real.sin θ)).sub (ha.const_mul (Real.cos θ))
      simpa only [sq] using chaos3_l1_lt_sqrt_two_div_pi hFθ (by simpa only [sq] using hθ))
    (by linarith)
  rw [hU1, Real.sqrt_one, mul_one] at h
  refine Eq.trans_lt ?_ h
  refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
  unfold radU
  simp only [map_add, map_mul, sq]

end

end Grothe.Chaos.Third
