import Chaos.Core.FourthMoment
import Chaos.Core.Stein
import Chaos.NearGauss.Kernel1D

/-!
# An absolute-moment estimate on every positive Wiener chaos

Centering the derivative of the normal Stein solution halves its uniform bound. This
gives a two-sided estimate in terms of the variance of the squared gradient. The
fourth-moment estimate then makes the bound depend only on the chaos order and
the standardized fourth cumulant. See Nourdin and Peccati, *Normal Approximations
with Malliavin Calculus*, §5.2, and the argument in the research ledger, 3.30.
-/

open Filter MeasureTheory MvPolynomial
open scoped Topology

noncomputable section

namespace Chaos.NearGauss

/-- Each truncated mixture has a nonpositive integrand after multiplication by the prefactor. -/
lemma steinPhi'_nonpos (x : ℝ) : steinPhi' x ≤ 0 := by
  let ε : ℕ → ℝ := fun N ↦ 1 / ((N : ℝ) + 4)
  have hpos : ∀ i, 0 < ε i := fun i ↦ by unfold ε; positivity
  have hlt : ∀ i, ε i < 1 / 2 := fun i ↦ by
    unfold ε
    exact one_div_lt_one_div_of_lt (by norm_num) (by linarith [Nat.cast_nonneg (α := ℝ) i])
  have ht : Tendsto ε atTop (𝓝 0) := by
    have hu : Tendsto (fun i : ℕ ↦ (i : ℝ) + 4) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    simpa [ε, one_div, Function.comp_def] using tendsto_inv_atTop_zero.comp hu
  refine le_of_tendsto (tendsto_steinPhi'EpsPow (p := 1) one_ne_zero hpos hlt ht x)
    (Eventually.of_forall fun i ↦ ?_)
  unfold steinPhi'EpsPow
  apply mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (half_pos cGauss_pos).le)
  rw [intervalIntegral.integral_of_le (show ε i ≤ 1 - ε i by linarith [hlt i])]
  exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ by
    have hz0 : 0 < z := (hpos i).trans hz.1
    positivity

lemma abs_steinPhi'_centered_le (x : ℝ) :
    |steinPhi' x + cGauss / 2| ≤ cGauss / 2 := by
  exact abs_le.mpr ⟨by linarith [(abs_le.mp (abs_steinPhi'_le x)).1],
    by linarith [steinPhi'_nonpos x]⟩

/-- Polynomial growth bounds for the absolute-moment Stein solution. -/
lemma stein_test : Core.PolyBoundC1 steinPhi steinPhi' cGauss 1 where
  deriv := hasDerivAt_steinPhi
  nonneg := cGauss_pos.le
  bound := abs_steinPhi_le
  bound' x := (abs_steinPhi'_le x).trans
    (le_mul_of_one_le_right cGauss_pos.le (le_add_of_nonneg_right (sq_nonneg x)))

end Chaos.NearGauss

namespace Chaos.Core

open Chaos.NearGauss

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

/-- Squared form of the centered Stein bound. The factor `d` is kept on the left. -/
theorem WienerChaos.abs_moment_sq_le_gamma (hF : WienerChaos d F)
    (hmean : gaussE n (gam F F) = d) :
    ((d : ℝ) * ((∫ x, |eval x F| ∂stdGaussian n) - cGauss)) ^ 2 ≤
      (cGauss / 2) ^ 2 * gaussE n ((gam F F - C (d : ℝ)) ^ 2) := by
  let G := gam F F - C (d : ℝ)
  let H := fun x ↦ eval x G * (steinPhi' (eval x F) + cGauss / 2)
  have hG : gaussE n G = 0 := by
    unfold G
    rw [map_sub, hmean, (gaussE_isGaussianExpectation n).const, sub_self]
  have hi : Integrable H (stdGaussian n) := by
    simp only [H, mul_add]
    exact (stein_test.integrable' G F).add ((integrable_eval G).mul_const _)
  have hstein := stein_test.chaos_stein_F hF.eig 1
  have hg1 : gam F 1 = 0 := by simp [gam]
  simp only [hg1, map_one, map_zero, mul_one, zero_mul, add_zero] at hstein
  have hid : (∫ x, H x ∂stdGaussian n) =
      -((d : ℝ) * ((∫ x, |eval x F| ∂stdGaussian n) - cGauss)) := by
    have hpt : ∀ x, H x =
        (eval x (gam F F) * steinPhi' (eval x F) - (d : ℝ) * eval x F * steinPhi (eval x F))
        + eval x G * (cGauss / 2) - (d : ℝ) * (|eval x F| - cGauss) := by
      intro x
      simp only [H, G, map_sub, eval_C, steinPhi']
      ring
    have hs := (stein_test.integrable' (gam F F) F).sub
      ((stein_test.integrable F F).const_mul (d : ℝ))
    simp only [← mul_assoc] at hs
    have hs' : Integrable (fun x ↦
        (eval x (gam F F) * steinPhi' (eval x F) - (d : ℝ) * eval x F * steinPhi (eval x F)) +
        eval x G * (cGauss / 2)) (stdGaussian n) := hs.add ((integrable_eval G).mul_const _)
    have ht : Integrable (fun x ↦ (d : ℝ) * (|eval x F| - cGauss)) (stdGaussian n) :=
      ((integrable_eval F).abs.sub (integrable_const _)).const_mul _
    change Integrable (fun x ↦ eval x (gam F F) * steinPhi' (eval x F) -
        (d : ℝ) * eval x F * steinPhi (eval x F)) (stdGaussian n) at hs
    simp_rw [hpt]
    rw [integral_sub hs' ht,
      integral_add hs ((integrable_eval G).mul_const _), hstein, integral_mul_const,
      ← gaussE_apply, hG, integral_const_mul,
      integral_sub (integrable_eval F).abs (integrable_const _)]
    simp
  have hbound : ∀ x, (H x) ^ 2 ≤ (cGauss / 2) ^ 2 * eval x (G ^ 2) := by
    intro x
    unfold H
    rw [map_pow, mul_pow, mul_comm]
    exact mul_le_mul_of_nonneg_right (sq_le_sq.mpr
      ((abs_steinPhi'_centered_le _).trans (le_abs_self _))) (sq_nonneg _)
  have hdom := (integrable_eval (G ^ 2)).const_mul ((cGauss / 2) ^ 2)
  have hi2 : Integrable (fun x ↦ H x ^ 2) (stdGaussian n) :=
    hdom.mono' (hi.aestronglyMeasurable.pow 2) (Eventually.of_forall fun x ↦ by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact hbound x)
  have hj := (even_two.convexOn_pow (𝕜 := ℝ)).map_integral_le
    (by fun_prop) isClosed_univ (Eventually.of_forall fun _ ↦ Set.mem_univ _) hi hi2
  have hle := hj.trans (integral_mono hi2 hdom hbound)
  rw [hid, neg_sq, integral_const_mul] at hle
  exact hle


/-- The third moment reduces the squared error bound in every order above two. -/
theorem WienerChaos.abs_moment_sq_le_fourth_skew (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    ((∫ x, |eval x F| ∂stdGaussian n) - √(2 / Real.pi)) ^ 2 ≤
      ((d : ℝ) - 1) / (6 * Real.pi * d) * (gaussE n (F ^ 4) - 3) -
      ((d : ℝ) - 2) / (8 * Real.pi * d) * gaussE n (F ^ 3) ^ 2 := by
  have hd' : 0 < (d : ℝ) := by exact_mod_cast hd
  apply le_of_mul_le_mul_left _ (sq_pos_of_pos hd')
  rw [← mul_pow]
  refine (hF.abs_moment_sq_le_gamma (hF.gamma_mean hv)).trans ?_
  refine (mul_le_mul_of_nonneg_left (hF.gamma_variance_le_skew hd hv) (sq_nonneg _)).trans_eq ?_
  rw [div_pow, cGauss_sq]
  field_simp
  ring

/-- Two-sided fourth-moment estimate on unit-variance chaos, including the linear case. -/
theorem WienerChaos.abs_moment_sq_le_fourth (hF : WienerChaos d F) (hd : 0 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    ((∫ x, |eval x F| ∂stdGaussian n) - √(2 / Real.pi)) ^ 2 ≤
      ((d : ℝ) - 1) / (6 * Real.pi * d) * (gaussE n (F ^ 4) - 3) := by
  have hd' : 0 < (d : ℝ) := by exact_mod_cast hd
  apply le_of_mul_le_mul_left _ (sq_pos_of_pos hd')
  rw [← mul_pow]
  refine (hF.abs_moment_sq_le_gamma (hF.gamma_mean hv)).trans ?_
  refine (mul_le_mul_of_nonneg_left (hF.gamma_variance_le hd hv) (sq_nonneg _)).trans_eq ?_
  rw [div_pow, cGauss_sq]
  field_simp
  ring

/-- All positive orders and all dimensions, with no normalization of the input polynomial. -/
theorem WienerChaos.abs_moment_ratio_le (hF : WienerChaos d F) (hd : 0 < d)
    (hv : 0 < gaussE n (F ^ 2)) :
    |(∫ x, |eval x F| ∂stdGaussian n) / √(gaussE n (F ^ 2)) - √(2 / Real.pi)| ≤
      √(((d : ℝ) - 1) / (6 * Real.pi * d) *
        (gaussE n (F ^ 4) / gaussE n (F ^ 2) ^ 2 - 3)) := by
  let r := √(gaussE n (F ^ 2))
  have hr : 0 < r := Real.sqrt_pos.mpr hv
  have hr2 : r ^ 2 = gaussE n (F ^ 2) := Real.sq_sqrt hv.le
  have hnorm : gaussE n ((C r⁻¹ * F) ^ 2) = 1 := by
    rw [mul_pow, ← map_pow, C_mul_apply, inv_pow, hr2, inv_mul_cancel₀ hv.ne']
  have h := (hF.const_mul r⁻¹).abs_moment_sq_le_fourth hd hnorm
  have h4 : r ^ 4 = gaussE n (F ^ 2) ^ 2 := by rw [← hr2]; ring
  simp only [map_mul, eval_C, abs_mul, abs_inv, abs_of_pos hr, integral_const_mul,
    mul_pow, ← map_pow, C_mul_apply, inv_pow, h4] at h
  rw [div_eq_inv_mul, div_eq_inv_mul (gaussE n (F ^ 4))]
  exact Real.abs_le_sqrt h

/-- A rational near-Gaussian regime sufficient for the `√17 / 5` target. -/
theorem WienerChaos.l1_lt_sqrt17_div_five (hF : WienerChaos d F) (hd : 0 < d)
    (hv : 0 < gaussE n (F ^ 2))
    (hs : ((d : ℝ) - 1) * (gaussE n (F ^ 4) / gaussE n (F ^ 2) ^ 2 - 3) ≤
      0.013474 * d) :
    (∫ x, |eval x F| ∂stdGaussian n) < √17 / 5 * √(gaussE n (F ^ 2)) := by
  have hd' : 0 < (d : ℝ) := by exact_mod_cast hd
  have hc : √(2 / Real.pi) < 0.79788457 := by
    rw [Real.sqrt_lt' (by norm_num), div_lt_iff₀ Real.pi_pos]
    linarith only [Real.pi_gt_d20]
  have ht : 0.82462112 < √17 / 5 := by
    rw [lt_div_iff₀ (by norm_num), Real.lt_sqrt (by norm_num)]
    norm_num
  have he : √(((d : ℝ) - 1) / (6 * Real.pi * d) *
      (gaussE n (F ^ 4) / gaussE n (F ^ 2) ^ 2 - 3)) < 0.02673655 := by
    rw [Real.sqrt_lt' (by norm_num), div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]
    linarith only [hs, mul_lt_mul_of_pos_right Real.pi_gt_d20 hd']
  rw [← div_lt_iff₀ (Real.sqrt_pos.mpr hv)]
  linarith only [hc, ht, he, (abs_le.mp (hF.abs_moment_ratio_le hd hv)).2]

end Chaos.Core
