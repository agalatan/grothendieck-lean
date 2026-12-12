import Grothe.Janson.MomentExcess
import Grothe.LowerAnalytic.RadialGame.NormalExcess

/-!
# Pricing the conditional Gaussian shift

In the radial argument of #1373 the coefficient of a visible real Gaussian is
a real quadratic in the other variables. The price below holds for a polynomial
of any single positive order. The proof uses the squared-excess comparison once,
at the threshold 23/100 after division by the shift size.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

open MeasureTheory MvPolynomial
open ProbabilityTheory hiding stdGaussian

namespace Grothe.LowerAnalytic.RadialGame

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma scale_excess {σ : ℝ} (hσ : 0 < σ) (v b : ℝ) :
    σ ^ 2 * max (v - b / σ) 0 ^ 2 = max (σ * v - b) 0 ^ 2 := by
  rw [← mul_pow, mul_max_of_nonneg _ _ hσ.le, mul_sub, mul_zero,
    mul_div_cancel₀ _ hσ.ne']

/-- Undo variance normalization as in `janson-chaos/Chaos/Moments.lean`. -/
theorem excess_lower (hd : 0 < d) (hF : Janson.WienerChaos d F) :
    0.415 * gaussE n (F ^ 2) - 0.0153 ≤
      ∫ x, max (|eval x F| - 0.23) 0 ^ 2 ∂stdGaussian n := by
  by_cases hz : F = 0
  · norm_num [hz]
  let σ := Real.sqrt (Janson.gaussE n (F ^ 2))
  have hv := Janson.gaussE_sq_pos hz
  have hσ : 0 < σ := Real.sqrt_pos.mpr hv
  have hm := Janson.Moments.squared_excess (hF.const_mul _) hd
    (Janson.normalized_moments F hv).1 (div_pos (by norm_num : (0 : ℝ) < 0.23) hσ)
  have he := mul_le_mul_of_nonneg_left hm (sq_nonneg σ)
  rw [← integral_const_mul, ← integral_const_mul] at he
  have ha (x : Fin n → ℝ) :
      σ * |eval x (C σ⁻¹ * F)| = |eval x F| := by
    rw [map_mul, eval_C, abs_mul, abs_of_pos (inv_pos.mpr hσ), mul_inv_cancel_left₀ hσ.ne']
  have hc : (∫ y, max (σ * |y| - 0.23) 0 ^ 2 ∂gaussianReal 0 1) ≤
      ∫ x, max (|eval x F| - 0.23) 0 ^ 2 ∂stdGaussian n := by
    simpa only [scale_excess hσ, ha, σ, Janson.stdGaussian, stdGaussian] using he
  have hv' : σ ^ 2 = gaussE n (F^2) := by
    rw [show σ^2 = Janson.gaussE n (F^2) from Real.sq_sqrt hv.le,
      Janson.gaussE_apply, gaussE_apply]
    rfl
  rw [← hv']
  exact (normal_excess hσ.le).trans hc

private lemma clip {x : ℝ} (hx : 0.23 ≤ x) :
    0.683*(1+x^2)*(x-0.23)^2 ≤ x^4 := by
  have h := sub_nonneg.mpr hx
  linarith only [h, sq_nonneg (x-0.521),
    mul_nonneg h (sq_nonneg (x-0.521)), sq_nonneg ((x-0.23)*(x-0.521))]

private lemma price (x : ℝ) :
    x^2/(1+x^2) ≤ x^2 - 0.683 * max (|x|-0.23) 0 ^ 2 := by
  rw [div_le_iff₀ (by positivity)]
  rcases le_total 0.23 |x| with h | h
  · rw [max_eq_left (sub_nonneg.mpr h)]
    have hc := clip h
    rw [show |x| ^ 4 = x ^ 4 from by rw [show (4 : ℕ) = 2*2 from rfl, pow_mul, sq_abs, pow_mul], sq_abs] at hc
    linarith only [hc]
  · rw [max_eq_right (sub_nonpos.mpr h)]
    linarith only [show 0 ≤ x^4 by positivity]

/-- The expected fractional energy is controlled by the variance with an
absolute error. These constants also cover the zero polynomial. -/
theorem fraction_bound (hd : 0 < d) (hF : Janson.WienerChaos d F) :
    0.198 * (∫ x, eval x F ^ 2 / (1 + eval x F ^ 2) ∂stdGaussian n) ≤
      0.14188 * gaussE n (F^2) + 0.00207 := by
  have hi : Integrable (fun x ↦ eval x F ^ 2) (stdGaussian n) := by
    exact (integrable_eval (F^2)).congr (Filter.Eventually.of_forall fun x ↦ by
      simp only [map_pow])
  have hx : Integrable (fun x ↦ max (|eval x F| - 0.23) 0 ^ 2) (stdGaussian n) := by
    refine hi.mono' (by have he := MvPolynomial.continuous_eval F; fun_prop)
      (Filter.Eventually.of_forall fun x ↦ ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    exact (pow_le_pow_left₀ (le_max_right _ _)
      (max_le (by linarith : |eval x F| - 0.23 ≤ |eval x F|) (abs_nonneg _)) 2).trans_eq
        (sq_abs _)
  have hr : Integrable (fun x ↦ eval x F ^ 2 / (1 + eval x F ^ 2)) (stdGaussian n) := by
    refine (integrable_const (1 : ℝ)).mono' (by
      have he : Continuous (fun x ↦ eval x F ^ 2) := (MvPolynomial.continuous_eval F).pow 2
      exact (he.div (continuous_const.add he) (fun x ↦ by dsimp; positivity)).aestronglyMeasurable)
      (Filter.Eventually.of_forall fun x ↦ ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), div_le_iff₀ (by positivity)]
    linarith
  have hp := integral_mono hr (hi.sub (hx.const_mul 0.683)) (fun x ↦ price (eval x F))
  simp only [Pi.sub_apply, integral_sub hi (hx.const_mul 0.683), integral_const_mul] at hp
  have hl := excess_lower hd hF
  rw [gaussE_apply] at hl ⊢
  simp only [map_pow] at hl ⊢
  have hn : 0 ≤ ∫ x, eval x F ^ 2 ∂stdGaussian n :=
    integral_nonneg (fun _ ↦ sq_nonneg _)
  linarith only [hp, hl, hn]

/-- The conditional shift price of §2 of the radial game, in the original units. -/
theorem shift_price (hd : 0 < d) (hF : Janson.WienerChaos d F) {r : ℝ} (hr : 0 < r) :
    0.198 * r * (∫ x, eval x F ^ 2 / (r^2 + eval x F ^ 2) ∂stdGaussian n) ≤
      0.142 * gaussE n (F^2) / r + 0.00208 * r := by
  have h := fraction_bound hd (hF.const_mul r⁻¹)
  have he (x : Fin n → ℝ) :
      eval x (C r⁻¹ * F)^2 / (1 + eval x (C r⁻¹ * F)^2) =
        eval x F^2 / (r^2 + eval x F^2) := by
    rw [map_mul, eval_C]
    field_simp
  have hs : gaussE n ((C r⁻¹ * F)^2) = r⁻¹^2 * gaussE n (F^2) := by
    simp only [gaussE_apply, map_pow, map_mul, eval_C, mul_pow, integral_const_mul]
  simp_rw [he, hs] at h
  have hn : 0 ≤ gaussE n (F^2) := by
    simp only [gaussE_apply, map_pow]
    exact integral_nonneg (fun _ ↦ sq_nonneg _)
  have h' := mul_le_mul_of_nonneg_left h hr.le
  rw [mul_add, show r * (0.14188 * (r⁻¹^2 * gaussE n (F^2))) =
      0.14188 * gaussE n (F^2) / r by field_simp] at h'
  rw [mul_div_assoc] at h' ⊢
  linarith only [h', div_nonneg hn hr.le, hr]

end Grothe.LowerAnalytic.RadialGame
