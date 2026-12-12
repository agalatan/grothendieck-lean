import Grothe.LowerAnalytic.RadialGame.NormalVariation
import Grothe.LowerAnalytic.RadialGame.ShiftPrice

/-!
# Conditional cost of using a shared normal instead of a fresh one

The intercept can depend arbitrarily on the polynomial coefficient.
The only independence used is that of the last real Gaussian in `noise`.
Its variance is 1/2, from projection of a standard circular Gaussian.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory MvPolynomial Real

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}
  {X : (Fin n → ℝ) → ℝ}

private lemma integrable_noise {B : (Fin n → ℝ) → ℝ}
    (hx : Integrable X (stdGaussian n)) (hb : Integrable B (stdGaussian n)) :
    Integrable (fun y ↦ noise (X y) (B y)) (stdGaussian n) := by
  have h : Integrable (fun p : (Fin n → ℝ) × ℂ ↦ max |X p.1| (B p.1 * |p.2.re|))
      ((stdGaussian n).prod gaussC) :=
    (hx.abs.comp_fst gaussC).sup (hb.mul_prod integrable_id.re.abs)
  exact h.integral_prod_left

lemma increment_integrable (hx : Integrable X (stdGaussian n)) (r : ℝ)
    (F : MvPolynomial (Fin n) ℝ) :
    Integrable (fun y ↦ increment (X y) r (eval y F)) (stdGaussian n) := by
  have hb := integrable_eval F
  have hr : Integrable (fun _ ↦ r) (stdGaussian n) := integrable_const r
  have hv : Integrable (fun y ↦ √(r^2+eval y F^2)) (stdGaussian n) := by
    refine (hr.abs.add hb.abs).mono' (by have he := MvPolynomial.continuous_eval F; fun_prop)
      (Filter.Eventually.of_forall fun y ↦ ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (sqrt_nonneg _), Pi.add_apply]
    apply Real.sqrt_le_iff.mpr
    change 0 ≤ |r| + |eval y F| ∧ r^2 + eval y F^2 ≤ (|r| + |eval y F|)^2
    refine ⟨by positivity, ?_⟩
    rw [add_sq, sq_abs, sq_abs]
    have hn : 0 ≤ 2 * |r| * |eval y F| := by positivity
    linarith only [hn]
  have hu := integrable_noise hx (hr.add hb).abs
  have hw := integrable_noise hx (hr.sub hb).abs
  exact (((hu.add hw).div_const 2).sub (integrable_noise hx hv)).const_mul (π/2)

/-- The change in the conditional average is bounded by the variance of the
coefficient with an explicit additive error, for every positive shift size. -/
theorem conditional_shift (hx : Integrable X (stdGaussian n))
    (hd : 0 < d) (hF : Janson.WienerChaos d F) {r : ℝ} (hr : 0 < r) :
    (∫ y, increment (X y) r (eval y F) ∂stdGaussian n) ≤
      0.142 * gaussE n (F^2)/r + 0.00208*r := by
  have hi : Integrable (fun y ↦ eval y F^2/(r^2+eval y F^2)) (stdGaussian n) := by
    refine (integrable_const (1 : ℝ)).mono' ?_ (Filter.Eventually.of_forall fun y ↦ ?_)
    · have he := (MvPolynomial.continuous_eval F).pow 2
      exact (he.div (continuous_const.add he)
        (fun y ↦ by dsimp; positivity)).aestronglyMeasurable
    · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), div_le_iff₀ (by positivity)]
      linarith only [sq_nonneg r]
  apply le_trans _ (shift_price hd hF hr)
  rw [← integral_const_mul]
  exact integral_mono (increment_integrable hx r F) (hi.const_mul _)
    (fun y ↦ increment_le (X y) (eval y F) hr)

end Grothe.LowerAnalytic.RadialGame
