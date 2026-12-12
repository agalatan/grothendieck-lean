import Chaos.Core.MomentExcess
import Grothe.LowerAnalytic.BufferedCubicRadius
import Grothe.LowerAnalytic.HalfTiltNoise
import Grothe.LowerAnalytic.HalfTiltTrial

/-!
# A conditional Gaussian shift and its application to radial weights

Standalone appendix to Higher-degree 4.62j, RADIAL_GAME.md §2.
See CONDITIONAL_SHIFT.md for the two package imports and the replay command.

The price for any single positive Wiener chaos is unconditional. The projection
estimate assumes the conditional representation and three coefficient identities.
This file does not establish those identities for the degree-five game.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

/-!
## A uniform affine lower bound for the squared excess of a normal variable

For any scale σ the same positive half-line gives a lower bound. On this half-line
we take a tangent in the variance at σ = 0.23 / 0.814. Integrating the tangent
by parts needs just a lower bound on the Gaussian tail and an upper bound on the
density at 0.814. A fourth-degree polynomial suffices for the tail estimate.
-/

namespace Grothe.LowerAnalytic.RadialShift

open MeasureTheory ProbabilityTheory Real Filter Set
open scoped Topology

noncomputable section

private abbrev cut : ℝ := 0.814
private abbrev φ : ℝ → ℝ := gaussianPDFReal 0 1

private lemma pdf (x : ℝ) : φ x = (√(2 * π))⁻¹ * exp (-(x^2/2)) := by
  simp [φ, gaussianPDFReal_def, neg_div]

private lemma normalizer : (√(2 * π))⁻¹ ≤ 0.399 := by
  rw [inv_le_comm₀ (by positivity) (by norm_num)]
  exact (le_sqrt (by norm_num) (by positivity)).mpr (by linarith only [pi_gt_d20])

private lemma density_cut : φ cut ≤ 0.2866 := by
  rw [pdf, exp_neg]
  have h := Real.sum_le_exp_of_nonneg (by positivity : 0 ≤ cut^2 / 2) 4
  norm_num [Finset.sum_range_succ, Nat.factorial, cut] at h
  refine (mul_le_mul_of_nonneg_right normalizer (by positivity)).trans ?_
  rw [← div_eq_mul_inv, div_le_iff₀ (by positivity)]
  unfold cut
  linarith only [h]

private lemma density_le (x : ℝ) :
    φ x ≤ 0.399 * (1 - x^2/2 + x^4/8) := by
  let y := x^2/2
  have hy : 0 ≤ y := by unfold y; positivity
  have hs : 1 + y + y^2/2 ≤ exp y := by
    simpa [Finset.sum_range_succ, Nat.factorial] using Real.sum_le_exp_of_nonneg hy 3
  have hp : 0 ≤ 1 - y + y^2/2 := by nlinarith [sq_nonneg (y-1)]
  have he : exp (-y) ≤ 1 - y + y^2/2 := by
    rw [exp_neg, inv_le_iff_one_le_mul₀ (exp_pos y)]
    nlinarith only [mul_le_mul_of_nonneg_left hs hp, show 0 ≤ y^4 by positivity]
  rw [pdf]
  refine mul_le_mul normalizer ?_ (exp_pos _).le (by norm_num)
  convert he using 1
  unfold y
  ring

private lemma positive_tail : 0.2075 ≤ ∫ t in Ioi cut, φ t := by
  have hi : Integrable φ := integrable_gaussianPDFReal 0 1
  have half : (1 : ℝ) = 2 * ∫ t in Ioi (0 : ℝ), φ t := by
    have h := integral_comp_abs (f := φ)
    have hφ (x : ℝ) : φ |x| = φ x := by rw [pdf, sq_abs, pdf]
    simp_rw [hφ] at h
    rwa [integral_gaussianPDFReal_eq_one 0 one_ne_zero] at h
  rw [← intervalIntegral.integral_interval_add_Ioi (b := cut)
    hi.integrableOn hi.integrableOn] at half
  let p := fun x : ℝ ↦ 0.399 * (1 - x^2/2 + x^4/8)
  let P := fun x : ℝ ↦ 0.399 * (x - x^3/6 + x^5/40)
  have hc : Continuous p := by unfold p; fun_prop
  have hd (x : ℝ) : HasDerivAt P (p x) x := by
    unfold P p
    convert (((hasDerivAt_id' x).sub ((hasDerivAt_pow 3 x).div_const 6)).add
      ((hasDerivAt_pow 5 x).div_const 40)).const_mul 0.399 using 1
    ring
  have hb : (∫ t in (0 : ℝ)..cut, φ t) ≤ ∫ t in (0 : ℝ)..cut, p t :=
    intervalIntegral.integral_mono_on (by norm_num [cut]) hi.intervalIntegrable
      (hc.intervalIntegrable _ _) (fun t _ ↦ density_le t)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ ↦ hd t)
    (hc.intervalIntegrable _ _)] at hb
  norm_num [P, cut] at half hb ⊢
  linarith only [half, hb]

private lemma tangent {σ t : ℝ} (hσ : 0 ≤ σ) (ht : cut ≤ t) :
    (σ^2*t - 0.23^2/cut)*(t-cut) ≤ max (σ*t - 0.23) 0 ^ 2 := by
  have ha : 0 < cut := by norm_num [cut]
  have hb : 0 ≤ t := ha.le.trans ht
  rcases le_total (σ*t) 0.23 with h | h
  · have hs : σ*cut ≤ 0.23 := (mul_le_mul_of_nonneg_left ht hσ).trans h
    have hu := mul_le_mul h hs (by positivity) (by norm_num)
    have he : σ^2*t ≤ 0.23^2/cut := (le_div_iff₀ ha).mpr (by nlinarith only [hu])
    exact (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr he) (sub_nonneg.mpr ht)).trans
      (sq_nonneg _)
  rw [max_eq_left (sub_nonneg.mpr h)]
  unfold cut at *
  linarith only [mul_nonneg hb (sq_nonneg (σ*0.814-0.23))]

private lemma pdf_limit (m : ℕ) :
    Tendsto (fun t : ℝ ↦ t^m * φ t) atTop (𝓝 0) := by
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
    (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero m) ?_ ?_
  · filter_upwards [eventually_ge_atTop (0 : ℝ)] with t ht
    exact mul_nonneg (by positivity) (gaussianPDFReal_nonneg _ _ _)
  · filter_upwards [eventually_ge_atTop (2 : ℝ)] with t ht
    apply mul_le_mul_of_nonneg_left _ (pow_nonneg (by linarith) _)
    rw [pdf]
    exact (mul_le_of_le_one_left (exp_pos _).le (normalizer.trans (by norm_num))).trans
      (exp_le_exp.mpr (by nlinarith))

private def slope (σ t : ℝ) :=
  (σ^2*t - 0.23^2/cut)*(t-cut) - (σ^2+0.23^2)

private lemma integrated_slope (σ : ℝ) :
    Integrable (fun t ↦ φ t * slope σ t) ∧
    (∫ t in Ioi cut, φ t * slope σ t) = -(φ cut * (0.23^2/cut)) := by
  let F (t : ℝ) := φ t * (σ^2 * (cut-t) + 0.23^2/cut)
  have hd (t : ℝ) : HasDerivAt F (φ t * slope σ t) t := by
    have hd' : HasDerivAt (fun z : ℝ ↦ σ^2*(cut-z)+0.23^2/cut) (σ^2 * (-1)) t :=
      (((hasDerivAt_id' t).const_sub cut).const_mul (σ^2)).add_const _
    convert (hasDerivAt_gaussianPDFReal t).mul hd' using 1
    unfold slope φ
    ring
  have hi : Integrable (fun t ↦ φ t * slope σ t) := by
    apply (integrable_gaussian_iff (slope σ)).mp
    have h₁ : Integrable (fun t ↦ t) (gaussianReal 0 1) := by
      simpa using integrable_pow_gaussian 1
    have h := (((integrable_pow_gaussian 2).const_mul (σ^2)).sub
      (h₁.const_mul (σ^2*cut+0.23^2/cut))).sub (integrable_const (σ^2))
    refine h.congr (Eventually.of_forall fun x ↦ ?_)
    simp only [slope, cut, Pi.sub_apply]
    ring
  have hf : Tendsto F atTop (𝓝 0) := by
    have h := ((pdf_limit 0).mul_const (σ^2*cut + 0.23^2/cut)).sub
      ((pdf_limit 1).mul_const (σ^2))
    rw [zero_mul, zero_mul, sub_zero] at h
    apply h.congr'
    filter_upwards with x
    simp only [F]
    ring
  refine ⟨hi, ?_⟩
  rw [integral_Ioi_of_hasDerivAt_of_tendsto' (fun t _ ↦ hd t) hi.integrableOn hf]
  simp [F]

/-- At fixed threshold the squared excess admits this affine lower bound
in the variance, including for a degenerate Gaussian. -/
theorem normal_excess {σ : ℝ} (hσ : 0 ≤ σ) :
    0.415 * σ^2 - 0.0153 ≤
      ∫ t, max (σ * |t| - 0.23) 0 ^ 2 ∂gaussianReal 0 1 := by
  let f (t : ℝ) := φ t * max (σ*t - 0.23) 0 ^ 2
  have hf : Integrable f := by
    apply (integrable_gaussian_iff (fun t ↦ max (σ*t - 0.23) 0 ^ 2)).mp
    refine ((integrable_pow_gaussian 2).const_mul (σ^2)).mono' (by fun_prop)
      (Eventually.of_forall fun t ↦ ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), ← mul_pow]
    rcases le_total 0 (σ*t - 0.23) with h | h
    · rw [max_eq_left h]
      exact pow_le_pow_left₀ h (by linarith) 2
    · rw [max_eq_right h, zero_pow (by decide : 2 ≠ 0)]
      exact sq_nonneg _
  have he : (∫ t, max (σ * |t| - 0.23) 0 ^ 2 ∂gaussianReal 0 1) =
      2 * ∫ t in Ioi (0 : ℝ), f t := by
    rw [integral_gaussianReal_eq_integral_smul one_ne_zero, ← integral_comp_abs (f := f)]
    refine integral_congr_ae (Eventually.of_forall fun t ↦ ?_)
    have hφ : φ |t| = φ t := by rw [pdf, sq_abs, pdf]
    simp only [f, hφ, smul_eq_mul, φ]
  obtain ⟨hi, hval⟩ := integrated_slope σ
  have hφ : Integrable φ := integrable_gaussianPDFReal 0 1
  have hm : (∫ t in Ioi cut, (φ t * slope σ t + (σ^2+0.23^2)*φ t)) ≤
      ∫ t in Ioi cut, f t := by
    apply setIntegral_mono_on (hi.add (hφ.const_mul _)).integrableOn hf.integrableOn
      measurableSet_Ioi
    intro t ht
    have h := mul_le_mul_of_nonneg_left (tangent hσ (le_of_lt ht))
      (gaussianPDFReal_nonneg 0 1 t)
    rw [Pi.add_apply]
    unfold f slope φ
    linarith only [h]
  rw [integral_add hi.integrableOn (hφ.const_mul _).integrableOn, hval, integral_const_mul] at hm
  have htail := mul_le_mul_of_nonneg_left positive_tail (show 0 ≤ σ^2 + 0.23^2 by positivity)
  have hs : 0 ≤ ∫ t in (0 : ℝ)..cut, f t :=
    intervalIntegral.integral_nonneg (by norm_num [cut]) fun t _ ↦
      mul_nonneg (gaussianPDFReal_nonneg 0 1 t) (sq_nonneg _)
  rw [he, ← intervalIntegral.integral_interval_add_Ioi (b := cut) hf.integrableOn hf.integrableOn]
  have hd := density_cut
  unfold cut at hm htail hs hd ⊢
  linarith only [hm, htail, hs, hd]

end

end Grothe.LowerAnalytic.RadialShift

/-!
## Pricing the conditional Gaussian shift

In the radial argument of #1373 the coefficient of a visible real Gaussian is
a real quadratic in the other variables. The price below holds for a polynomial
of any single positive order. The proof uses the squared-excess comparison once,
at the threshold 23/100 after division by the shift size.
-/

namespace Grothe.LowerAnalytic.RadialShift

open MeasureTheory MvPolynomial
open ProbabilityTheory hiding stdGaussian

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private lemma scale_excess {σ : ℝ} (hσ : 0 < σ) (v b : ℝ) :
    σ ^ 2 * max (v - b / σ) 0 ^ 2 = max (σ * v - b) 0 ^ 2 := by
  rw [← mul_pow, mul_max_of_nonneg _ _ hσ.le, mul_sub, mul_zero,
    mul_div_cancel₀ _ hσ.ne']

/-- Undo variance normalization as in `janson-chaos/Chaos/Moments.lean`. -/
theorem excess_lower (hd : 0 < d) (hF : Chaos.Core.WienerChaos d F) :
    0.415 * gaussE n (F ^ 2) - 0.0153 ≤
      ∫ x, max (|eval x F| - 0.23) 0 ^ 2 ∂stdGaussian n := by
  by_cases hz : F = 0
  · norm_num [hz]
  let σ := Real.sqrt (Chaos.Core.gaussE n (F ^ 2))
  have hv := Chaos.Core.gaussE_sq_pos hz
  have hσ : 0 < σ := Real.sqrt_pos.mpr hv
  have hm := Chaos.Core.Moments.squared_excess (hF.const_mul _) hd
    (Chaos.Core.normalized_moments F hv).1 (div_pos (by norm_num : (0 : ℝ) < 0.23) hσ)
  have he := mul_le_mul_of_nonneg_left hm (sq_nonneg σ)
  rw [← integral_const_mul, ← integral_const_mul] at he
  have ha (x : Fin n → ℝ) :
      σ * |eval x (C σ⁻¹ * F)| = |eval x F| := by
    rw [map_mul, eval_C, abs_mul, abs_of_pos (inv_pos.mpr hσ), mul_inv_cancel_left₀ hσ.ne']
  have hc : (∫ y, max (σ * |y| - 0.23) 0 ^ 2 ∂gaussianReal 0 1) ≤
      ∫ x, max (|eval x F| - 0.23) 0 ^ 2 ∂stdGaussian n := by
    simpa only [scale_excess hσ, ha, σ, Chaos.Core.stdGaussian, stdGaussian] using he
  have hv' : σ ^ 2 = gaussE n (F^2) := by
    rw [show σ^2 = Chaos.Core.gaussE n (F^2) from Real.sq_sqrt hv.le,
      Chaos.Core.gaussE_apply, gaussE_apply]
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
theorem fraction_bound (hd : 0 < d) (hF : Chaos.Core.WienerChaos d F) :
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
theorem shift_price (hd : 0 < d) (hF : Chaos.Core.WienerChaos d F) {r : ℝ} (hr : 0 < r) :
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

end Grothe.LowerAnalytic.RadialShift

/-!
## Comparing two Gaussian densities

The difference of the densities at fixed spatial coordinate is a difference
of two exponentials. After multiplying each logarithm by its variance the
spatial terms cancel exactly. Concavity of the logarithm then gives a bound
uniform in the spatial coordinate.
-/

namespace Grothe.LowerAnalytic.RadialShift

open Real Set

noncomputable section

private def gap (u : ℝ) :=
  (3 + 2*u)*log (1+u) - (3 - 2*u)*log (1-u) - 6*u

private lemma gap_deriv {u : ℝ} (hu : 0 ≤ u) (hv : u < 1) :
    HasDerivAt gap (2*(log ((1+u)*(1-u)) - (1-((1+u)*(1-u))⁻¹))) u := by
  have ha : 0 < 1+u := by linarith
  have hb : 0 < 1-u := by linarith
  have hi := hasDerivAt_id' u
  have h₁ := ((hi.const_mul 2).const_add 3).mul ((hi.const_add 1).log ha.ne')
  have h₂ := ((hi.const_mul 2).const_sub 3).mul ((hi.const_sub 1).log hb.ne')
  convert (h₁.sub h₂).sub (hi.const_mul 6) using 1
  · rfl
  rw [Real.log_mul ha.ne' hb.ne']
  field_simp
  ring

private lemma gap_nonneg {u : ℝ} (hu : 0 ≤ u) (hv : u < 1) : 0 ≤ gap u := by
  have hd (x : ℝ) (hx : x ∈ Icc 0 u) := gap_deriv hx.1 (hx.2.trans_lt hv)
  have hm : MonotoneOn gap (Icc 0 u) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 u)
      (fun x hx ↦ (hd x hx).continuousAt.continuousWithinAt)
      (fun x hx ↦ (hd x (interior_subset hx)).differentiableAt.differentiableWithinAt) ?_
    intro x hx
    have h : x ∈ Icc 0 u := interior_subset hx
    rw [(hd x h).deriv]
    have h₁ : 0 < 1+x := by linarith [h.1]
    have h₂ : 0 < 1-x := by linarith [h.2]
    exact mul_nonneg (by norm_num)
      (sub_nonneg.mpr (one_sub_inv_le_log_of_pos (mul_pos h₁ h₂)))
  have hz : gap 0 = 0 := by simp [gap]
  exact hz ▸ hm (left_mem_Icc.mpr hu) (right_mem_Icc.mpr hu) hu

private lemma log_support {p q : ℝ} (hp : 0 < p) (hq : 0 < q) :
    p*(log q - log p) ≤ q-p := by
  have h := log_le_sub_one_of_pos (div_pos hq hp)
  rw [log_div hq.ne' hp.ne'] at h
  have h' := mul_le_mul_of_nonneg_left h hp.le
  rwa [mul_sub p (q/p), mul_div_cancel₀ _ hp.ne', mul_one] at h'

private lemma difference {a b p q c : ℝ} (hb : 0 < b) (hab : b ≤ a)
    (hp : 0 < p) (hq : 0 < q) (hc : 0 < c)
    (h : a*log p - b*log q ≤ (a-b)*log c) :
    a*p - b*q ≤ (a-b)*c := by
  linarith only [mul_le_mul_of_nonneg_left h hp.le,
    mul_le_mul_of_nonneg_left (log_support hp hq) hb.le,
    mul_le_mul_of_nonneg_left (log_support hp hc) (sub_nonneg.mpr hab)]

private def profile (z a : ℝ) := exp (-z/a) / √a / a

private lemma profile_log (z : ℝ) {a : ℝ} (ha : 0 < a) :
    a*log (profile z a) = -z - 3/2 * a * log a := by
  rw [profile, log_div (by positivity) ha.ne', log_div (by positivity) (by positivity),
    log_exp, Real.log_sqrt ha.le]
  field_simp
  ring

/-- Uniform in the exponent. The factor at u = 0 is sharp in the limit. -/
theorem density_difference (z : ℝ) {u : ℝ} (hu : 0 ≤ u) (hv : u < 1) :
    exp (-z/(1+u)) / √(1+u) - exp (-z/(1-u)) / √(1-u) ≤
      2*u * (exp (-(3/2)) / √(√((1+u)*(1-u)))) := by
  have ha : 0 < 1+u := by linarith
  have hb : 0 < 1-u := by linarith
  let c := exp (-(3/2)) / √(√((1+u)*(1-u)))
  have hl : log c = -(3/2) - (log (1+u) + log (1-u))/4 := by
    unfold c
    rw [log_div (by positivity) (by positivity), log_exp,
      Real.log_sqrt (by positivity), Real.log_sqrt (by positivity), log_mul ha.ne' hb.ne']
    ring
  have hh : (1+u)*log (profile z (1+u)) - (1-u)*log (profile z (1-u)) ≤
      ((1+u)-(1-u))*log c := by
    rw [profile_log z ha, profile_log z hb, hl]
    have hg := gap_nonneg hu hv
    unfold gap at hg
    linarith only [hg]
  have h := difference hb (by linarith) (by unfold profile; positivity)
    (by unfold profile; positivity) (by unfold c; positivity) hh
  rw [profile, profile, mul_div_cancel₀ _ ha.ne', mul_div_cancel₀ _ hb.ne',
    show 1+u-(1-u)=2*u by ring] at h
  exact h

end

end Grothe.LowerAnalytic.RadialShift

/-!
## Cost of splitting the variance of a real Gaussian

Use the real part of a circular Gaussian, so that its variance is 1/2.
At fixed total scale v we compare v√(1+u) and v√(1-u) with v. Writing
u = 2s/(1+s²) makes a simple majorant of the derivative integrable all
the way to the singular endpoint s = 1.
-/

namespace Grothe.LowerAnalytic.RadialShift

open MeasureTheory Real Set Filter HalfTilt
open scoped Topology

noncomputable section

def noise (x r : ℝ) := ∫ w : ℂ, max |x| (r * |w.re|) ∂gaussC

private lemma noise_cont (x : ℝ) : Continuous (noise x) := by
  refine continuous_iff_continuousAt.mpr fun r ↦ ?_
  let K := r + 1
  have hi := (integrable_const (μ := gaussC) |x|).add (integrable_id.re.abs.const_mul |K|)
  refine continuousAt_of_dominated (F := fun u (w : ℂ) ↦ max |x| (u*|w.re|))
    (Eventually.of_forall fun _ ↦ by fun_prop) ?_ hi
    (Eventually.of_forall fun _ ↦ by fun_prop)
  filter_upwards [gt_mem_nhds (show r < K by unfold K; linarith)] with u hu
  refine Eventually.of_forall fun w ↦ ?_
  rw [Real.norm_eq_abs, abs_of_nonneg ((abs_nonneg x).trans (le_max_left _ _)), Pi.add_apply]
  apply max_le (le_add_of_nonneg_right (by positivity))
  exact (mul_le_mul_of_nonneg_right (hu.le.trans (le_abs_self K)) (abs_nonneg _)).trans
    (le_add_of_nonneg_left (abs_nonneg _))

private lemma noise_deriv (x : ℝ) {r : ℝ} (hr : 0 < r) :
    HasDerivAt (noise x) ((√π)⁻¹ * exp (-(x/r)^2)) r := by
  have h := (hasDerivAt_const r x).fun_div (hasDerivAt_id' r) hr.ne'
  have he := (hasDerivAt_id' r).mul ((h.fun_pow 2).neg.exp)
  have hp := ((primitive_deriv (x/r)).comp r h).const_mul (2*x)
  refine (((he.add hp).const_mul (√π)⁻¹).congr_of_eventuallyEq ?_).congr_deriv ?_
  · filter_upwards [lt_mem_nhds hr] with s hs
    exact noise_max x hs
  · norm_num
    field_simp
    ring_nf
    simp

private def spread (x v u : ℝ) :=
  (noise x (v * √(1+u)) + noise x (v * √(1-u))) / 2 - noise x v

private lemma spread_cont (x v : ℝ) : Continuous (spread x v) := by
  have hn := noise_cont x
  unfold spread
  fun_prop

private lemma branch_deriv (x : ℝ) {v a : ℝ} (hv : 0 < v) (ha : 0 < a) :
    HasDerivAt (fun t ↦ noise x (v * √t))
      (v / (2 * √π) * (exp (-((x/v)^2)/a) / √a)) a := by
  have hr := ((hasDerivAt_id' a).sqrt ha.ne').const_mul v
  refine ((noise_deriv x (by positivity : 0 < v*√a)).comp a hr).congr_deriv ?_
  rw [div_mul_eq_div_div, div_pow, sq_sqrt ha.le, neg_div]
  field_simp

private def splitRate (x v u : ℝ) := v / (4 * √π) *
  (exp (-((x/v)^2)/(1+u)) / √(1+u) - exp (-((x/v)^2)/(1-u)) / √(1-u))

private lemma spread_deriv (x : ℝ) {v u : ℝ} (hv : 0 < v) (hu : 0 ≤ u) (hh : u < 1) :
    HasDerivAt (spread x v) (splitRate x v u) u := by
  have hi := hasDerivAt_id' u
  have h₁ := (branch_deriv x hv (by linarith : 0 < 1+u)).comp u (hi.const_add 1)
  have h₂ := (branch_deriv x hv (by linarith : 0 < 1-u)).comp u (hi.const_sub 1)
  refine (((h₁.add h₂).div_const 2).sub_const (noise x v)).congr_deriv ?_
  unfold splitRate
  ring

private def turn (s : ℝ) := 2*s/(1+s^2)

private lemma turn_deriv (s : ℝ) :
    HasDerivAt turn (2*(1-s^2)/(1+s^2)^2) s := by
  refine (((hasDerivAt_id' s).const_mul 2).div ((hasDerivAt_pow 2 s).const_add 1)
    (by positivity)).congr_deriv ?_
  ring

private def envelope (s : ℝ) := s^2 / (1+s^2) / √(1+s^2)

private lemma envelope_deriv (s : ℝ) :
    HasDerivAt envelope (s * (2-s^2) / (1+s^2)^2 / √(1+s^2)) s := by
  have ha : 0 < 1+s^2 := by positivity
  have hb : 0 < √(1+s^2) := by positivity
  have h := hasDerivAt_pow 2 s
  refine ((h.div (h.const_add 1) ha.ne').div ((h.const_add 1).sqrt ha.ne') hb.ne').congr_deriv ?_
  norm_num
  field_simp
  ring_nf
  simp only [sq_sqrt ha.le]
  ring

private lemma rate_bound (x : ℝ) {v s : ℝ} (hv : 0 < v) (hs : 0 ≤ s) (ht : s < 1) :
    splitRate x v (turn s) * (2*(1-s^2)/(1+s^2)^2) ≤
      v / √π * exp (-(3/2)) * (s * (2-s^2) / (1+s^2)^2 / √(1+s^2)) := by
  have ha : 0 < 1+s^2 := by positivity
  have hb : 0 < 1-s^2 := by nlinarith
  have hc : 0 < √(1-s^2) := by positivity
  have hu : 0 ≤ turn s := by unfold turn; positivity
  have hh : turn s < 1 := by
    unfold turn
    rw [div_lt_iff₀ ha]
    nlinarith [sq_pos_of_pos (sub_pos.mpr ht)]
  have he : √(√((1+turn s)*(1-turn s))) = √(1-s^2) / √(1+s^2) := by
    have h : (1+turn s)*(1-turn s) = ((1-s^2)/(1+s^2))^2 := by
      unfold turn
      field_simp
      ring
    rw [h, Real.sqrt_sq (by positivity), Real.sqrt_div hb.le]
  have h := density_difference ((x/v)^2) hu hh
  rw [he] at h
  unfold splitRate
  apply (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left h (show 0 ≤ v / (4*√π) by positivity))
    (show 0 ≤ 2*(1-s^2)/(1+s^2)^2 by positivity)).trans
  have ht' : 2*√(1-s^2) ≤ 2-s^2 := by
    nlinarith [sq_sqrt hb.le, sq_nonneg (√(1-s^2)-1)]
  calc
    _ = v / √π * exp (-(3/2)) * (s * (2*√(1-s^2)) / (1+s^2)^2 / √(1+s^2)) := by
      unfold turn
      field_simp
      simp only [sq_sqrt ha.le, sq_sqrt hb.le]
      ring
    _ ≤ _ := by gcongr

private lemma spread_bound (x : ℝ) {v s : ℝ} (hv : 0 < v) (hs : 0 ≤ s) (ht : s ≤ 1) :
    spread x v (turn s) ≤ v / √π * exp (-(3/2)) * envelope s := by
  let c := v / √π * exp (-(3/2))
  let D := fun t ↦ c * envelope t - spread x v (turn t)
  have hc : Continuous D := by
    have he : Continuous envelope := by
      unfold envelope
      fun_prop (disch := intros; positivity)
    have hu : Continuous turn := by
      unfold turn
      fun_prop (disch := intros; positivity)
    exact (continuous_const.mul he).sub ((spread_cont x v).comp hu)
  have hd (t : ℝ) (h : t ∈ interior (Icc (0 : ℝ) 1)) :
      ∃ d : ℝ, HasDerivAt D d t ∧ 0 ≤ d := by
    rw [interior_Icc] at h
    have h₁ := h.1.le
    have h₂ := h.2
    have hu : 0 ≤ turn t := by unfold turn; positivity
    have hh : turn t < 1 := by
      unfold turn
      rw [div_lt_iff₀ (by positivity)]
      nlinarith [sq_pos_of_pos (sub_pos.mpr h₂)]
    have dr := (spread_deriv x hv hu hh).comp t (turn_deriv t)
    exact ⟨_, ((envelope_deriv t).const_mul c).sub dr, sub_nonneg.mpr (rate_bound x hv h₁ h₂)⟩
  have hm := monotoneOn_of_deriv_nonneg (convex_Icc 0 1) hc.continuousOn
    (fun t h ↦ (hd t h).choose_spec.1.differentiableAt.differentiableWithinAt)
    (fun t h ↦ by rw [(hd t h).choose_spec.1.deriv]; exact (hd t h).choose_spec.2)
  have hz : D 0 = 0 := by
    simp [D, envelope, spread, turn]
  exact sub_nonneg.mp (hz ▸ hm (left_mem_Icc.mpr zero_le_one) ⟨hs,ht⟩ hs)

private lemma leading : √π / 2 * exp (-(3/2)) ≤ 0.198 := by
  have hp : √π ≤ 1.773 :=
    (sqrt_le_iff).mpr ⟨by norm_num, by linarith only [pi_lt_d20]⟩
  have he := Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 3/2) 7
  norm_num [Finset.sum_range_succ, Nat.factorial] at he
  rw [exp_neg, ← div_eq_mul_inv, div_le_iff₀ (by positivity)]
  linarith only [he, hp]

/-- Difference between the mean cost at the two shared scales and the
cost at the single independent scale, with the circular projection factor. -/
def increment (x r b : ℝ) := π / 2 *
  ((noise x |r+b| + noise x |r-b|) / 2 - noise x (√(r^2+b^2)))

private lemma small_increment (x : ℝ) {r b : ℝ} (hr : 0 < r) (hb : 0 ≤ b) (hbr : b ≤ r) :
    increment x r b ≤ 0.198 * r * (b^2 / (r^2+b^2)) := by
  let s := b/r
  let v := √(r^2+b^2)
  have hs : 0 ≤ s := div_nonneg hb hr.le
  have ht : s ≤ 1 := (div_le_one hr).mpr hbr
  have hv : 0 < v := by unfold v; positivity
  have hv' : v^2 = r^2+b^2 := sq_sqrt (by positivity)
  have hu : turn s = 2*r*b/(r^2+b^2) := by
    unfold turn s
    field_simp
  have H := spread_bound x hv hs ht
  have plus : v*√(1+turn s) = |r+b| := by
    have hu' : 0 ≤ turn s := by unfold turn; positivity
    rw [← sqrt_sq_eq_abs, ← Real.sqrt_sq hv.le, ← sqrt_mul (sq_nonneg _), hv', hu]
    congr 1
    field_simp
    ring
  have minus : v*√(1-turn s) = |r-b| := by
    rw [← sqrt_sq_eq_abs, ← Real.sqrt_sq hv.le, ← sqrt_mul (sq_nonneg _), hv', hu]
    congr 1
    field_simp
    ring
  have scale : v / √(1+s^2) = r := by
    rw [div_eq_iff (by positivity)]
    apply (sq_eq_sq₀ hv.le (by positivity)).mp
    rw [hv', mul_pow, sq_sqrt (by positivity)]
    unfold s
    field_simp
  have env : v * envelope s = r * (b^2 / (r^2+b^2)) := by
    rw [envelope, ← mul_div_assoc, mul_comm v, mul_div_assoc, scale]
    unfold s
    field_simp
  have eq : increment x r b = π/2 * spread x v (turn s) := by
    rw [spread, plus, minus]
    rfl
  rw [eq]
  calc
    _ ≤ π/2 * (v / √π * exp (-(3/2)) * envelope s) :=
      mul_le_mul_of_nonneg_left H (by positivity)
    _ = √π / 2 * exp (-(3/2)) * (v * envelope s) := by
      field_simp
      rw [sq_sqrt pi_pos.le]
    _ ≤ _ := by
      rw [env, mul_assoc (0.198 : ℝ)]
      exact mul_le_mul_of_nonneg_right leading (by positivity)

/-- The conditional Gaussian comparison, uniform in the intercept and valid
also at the degenerate scale where one of the variances vanishes. -/
theorem increment_le (x b : ℝ) {r : ℝ} (hr : 0 < r) :
    increment x r b ≤ 0.198 * r * (b^2 / (r^2+b^2)) := by
  have he : increment x r b = increment x r |b| := by
    rcases le_total 0 b with h | h
    · rw [abs_of_nonneg h]
    rw [abs_of_nonpos h]
    simp only [increment, sub_neg_eq_add, ← sub_eq_add_neg, neg_sq]
    rw [add_comm (noise x |r-b|)]
  rw [he]
  rcases le_total |b| r with h | h
  · simpa only [sq_abs] using small_increment x hr (abs_nonneg b) h
  have hs : increment x r |b| = increment x |b| r := by
    rw [increment, increment, add_comm r |b|, abs_sub_comm r |b|, add_comm (r^2) (|b|^2)]
  rw [hs]
  apply (small_increment x (hr.trans_le h) hr.le h).trans
  rw [add_comm (|b|^2), ← sq_abs b]
  have ho : 0 < |b| := hr.trans_le h
  field_simp
  linarith

end

end Grothe.LowerAnalytic.RadialShift

/-!
## Conditional cost of using a shared normal instead of a fresh one

The intercept can depend arbitrarily on the polynomial coefficient.
The only independence used is that of the last real Gaussian in `noise`.
Its variance is 1/2, from projection of a standard circular Gaussian.
-/

namespace Grothe.LowerAnalytic.RadialShift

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
    (hd : 0 < d) (hF : Chaos.Core.WienerChaos d F) {r : ℝ} (hr : 0 < r) :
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

end Grothe.LowerAnalytic.RadialShift

/-!
## Projection estimate from the conditional representation of the cubic

This is the reduction in §2 of the radial argument. A proof for an actual
cubic decomposition must still identify the real conditional coefficient,
the shared and independent Gaussian integrals, and the three Hilbert-space
identities in `projection_of_model`. No inequality on those fields is assumed.
-/

namespace Grothe.LowerAnalytic.RadialShift

open MeasureTheory MvPolynomial Real Grothe.Lower HalfTilt

noncomputable section

variable {n m d : ℕ} {h k Z V : L2G n} {r : ℝ}
  {F : MvPolynomial (Fin m) ℝ} {X : (Fin m → ℝ) → ℝ}

-- The support estimate in HalfTiltTrial is file-private. Prove it here from inner_L2.
private theorem support_le (A f : L2G n) (hf : f ∈ Unimod (stdGaussian (n + n))) :
    (inner ℂ A f).re ≤ ∫ x, ‖A x‖ ∂(stdGaussian (n + n)) := by
  have hf' : ∀ᵐ x ∂(stdGaussian (n + n)), ‖f x‖ = 1 := hf
  refine (Complex.re_le_norm _).trans ?_
  rw [inner_L2]
  refine (norm_integral_le_integral_norm _).trans_eq (integral_congr_ae ?_)
  filter_upwards [hf'] with x hx
  rw [norm_mul, Complex.norm_conj, hx, mul_one]

/-- Test the sum and the difference against the same unimodular pair. -/
private theorem moduli_le {h k : L2G n} (hf : h + k ∈ Unimod (stdGaussian (n + n)))
    (hg : h - k ∈ Unimod (stdGaussian (n + n))) (L D : L2G n) :
    2 * ((inner ℂ L h).re + (inner ℂ D k).re) ≤ trialModuli L D := by
  refine le_trans (le_of_eq ?_) (add_le_add (support_le (L + D) _ hf) (support_le (L - D) _ hg))
  simp only [inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    Complex.add_re, Complex.sub_re]
  ring

/-- The shared trial minus its independent Gaussian version, expressed
in terms of the intercept X and slope F in a single real coordinate. -/
def ConditionalModel (Z V : L2G n) (r : ℝ) (X : (Fin m → ℝ) → ℝ)
    (F : MvPolynomial (Fin m) ℝ) : Prop :=
  trialModuli ((r : ℂ) • Z) V / 2 -
    (∫ y, ∫ z : ℂ, ‖V y + (r : ℂ) * z‖ ∂gaussC ∂stdGaussian (n+n)) =
      ∫ y, increment (X y) r (eval y F) ∂stdGaussian m

/-- Test the two phases with the same cubic. The variance penalty uses
only the real slope of the conditional representation. -/
theorem shared_trial (hf : h+k ∈ Unimod (stdGaussian (n+n)))
    (hg : h-k ∈ Unimod (stdGaussian (n+n))) (hr : 0 < r)
    (hV : V ∈ H21 n) (hX : Integrable X (stdGaussian m)) (hd : 0 < d)
    (hF : Chaos.Core.WienerChaos d F) (hm : ConditionalModel Z V r X F) :
    2 * (r * (inner ℂ Z h).re + (inner ℂ V k).re) ≤
      π/4 + r^2 + ‖V‖^2 + 2 * (0.142 * gaussE m (F^2)/r + 0.00208*r) := by
  have ht := moduli_le hf hg ((r : ℂ) • Z) V
  rw [inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul] at ht
  have hs := conditional_shift hX hd hF hr
  unfold ConditionalModel at hm
  rw [← hm] at hs
  have hb := buffered_norm_H21_le_sqrt_pi_div_two n hV r
  have hp := sq_nonneg (√π/2 - √(‖V‖^2+r^2))
  linarith only [ht, hs, hb, hp, sq_sqrt pi_pos.le, sq_sqrt (by positivity : 0 ≤ ‖V‖^2+r^2)]

def realWeight (r : ℝ) := r/(r+2*0.142)
def pureWeight (r : ℝ) := r/(r+0.142)
def linearWeight (r : ℝ) := r/(3*r+2*0.142)

/-- In the visible decomposition M is the combined energy of the remote
cubic and the imaginary Hermitian part. A and B are the energies of the real
Hermitian and holomorphic quadratics, and J is the squared norm of L − √2 M₁.
Only exact identities for the test cubic and its slope are needed here. -/
theorem projection_of_model (hf : h+k ∈ Unimod (stdGaussian (n+n)))
    (hg : h-k ∈ Unimod (stdGaussian (n+n))) (hr : 0 < r)
    (hV : V ∈ H21 n) (hX : Integrable X (stdGaussian m))
    (hF : Chaos.Core.WienerChaos 2 F) (hm : ConditionalModel Z V r X F)
    {M A B J : ℝ}
    (hpair : (inner ℂ V k).re =
      M + realWeight r * A + pureWeight r * B + linearWeight r * J)
    (hnorm : ‖V‖^2 =
      M + realWeight r ^ 2 * A + pureWeight r ^ 2 * B + 3 * linearWeight r ^ 2 * J)
    (hvar : gaussE m (F^2) =
      realWeight r ^ 2 * A + pureWeight r ^ 2 * B/2 + linearWeight r ^ 2 * J) :
    M + realWeight r * A + pureWeight r * B + linearWeight r * J ≤
      π/4 + r^2 - 2*r*(inner ℂ Z h).re + 2*0.00208*r := by
  have ht := shared_trial hf hg hr hV hX (by decide : 0 < 2) hF hm
  rw [hpair, hnorm, hvar] at ht
  have h₁ : (r+2*0.142)*realWeight r = r := by
    unfold realWeight
    exact mul_div_cancel₀ _ (by positivity)
  have h₂ : (r+0.142)*pureWeight r = r := by
    unfold pureWeight
    exact mul_div_cancel₀ _ (by positivity)
  have h₃ : (3*r+2*0.142)*linearWeight r = r := by
    unfold linearWeight
    exact mul_div_cancel₀ _ (by positivity)
  apply le_of_mul_le_mul_left _ hr
  have hu := mul_le_mul_of_nonneg_left ht hr.le
  have cancel (x y : ℝ) :
      r * (x + 2 * (y / r + 0.00208*r)) = r*x + 2 * (y+0.00208*r^2) := by
    field_simp
  rw [cancel] at hu
  linarith only [hu, congrArg (fun z ↦ realWeight r*A*z) h₁,
    congrArg (fun z ↦ pureWeight r*B*z) h₂, congrArg (fun z ↦ linearWeight r*J*z) h₃]

end

end Grothe.LowerAnalytic.RadialShift

#print axioms Chaos.Core.Moments.squared_excess
#print axioms Grothe.LowerAnalytic.RadialShift.normal_excess
#print axioms Grothe.LowerAnalytic.RadialShift.excess_lower
#print axioms Grothe.LowerAnalytic.RadialShift.fraction_bound
#print axioms Grothe.LowerAnalytic.RadialShift.shift_price
#print axioms Grothe.LowerAnalytic.RadialShift.density_difference
#print axioms Grothe.LowerAnalytic.RadialShift.increment_le
#print axioms Grothe.LowerAnalytic.RadialShift.conditional_shift
#print axioms Grothe.LowerAnalytic.RadialShift.shared_trial
#print axioms Grothe.LowerAnalytic.RadialShift.projection_of_model
