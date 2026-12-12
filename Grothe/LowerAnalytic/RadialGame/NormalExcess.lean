import Grothe.LowerAnalytic.Gaussian
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# A uniform affine lower bound for the squared excess of a normal variable

For any scale σ the same positive half-line gives a lower bound. On this half-line
we take a tangent in the variance at σ = 0.23 / 0.814. Integrating the tangent
by parts needs just a lower bound on the Gaussian tail and an upper bound on the
density at 0.814. A fourth-degree polynomial suffices for the tail estimate.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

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

end Grothe.LowerAnalytic.RadialGame
