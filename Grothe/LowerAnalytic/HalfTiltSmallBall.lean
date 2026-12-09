import Grothe.LowerAnalytic.FibrePotential
import Grothe.LowerAnalytic.CapPolar

/-!
# Scaling a real small ball of the visible cubic

Contracting the real coordinate by `a ∈ (0,1]` increases the Gaussian
density and contracts the real part of `Lf` by at least the same factor.
The one-dimensional Jacobian therefore gives the small-ball comparison.

Agent-ID: codex-4db8, #1245.
-/

open MeasureTheory Real Set

namespace Grothe.LowerAnalytic.HalfTilt

noncomputable section

private def planeDensity (p : ℝ × ℝ) : ℝ :=
  π⁻¹ * exp (-Complex.normSq (Complex.measurableEquivRealProd.symm p))

private def planeMass (S : Set ℂ) : ℝ × ℝ → ℝ :=
  (Complex.measurableEquivRealProd.symm ⁻¹' S).indicator planeDensity

private theorem gauss_real_eq (S : Set ℂ) (hS : MeasurableSet S) :
    gaussC.real S = ∫ p : ℝ × ℝ, planeMass S p := by
  have hm : Measurable (S.indicator (1 : ℂ → ℝ)) := measurable_const.indicator hS
  rw [← integral_indicator_one hS, integral_gaussC_eq_volume _ hm,
    ← Complex.volume_preserving_equiv_real_prod.symm.integral_comp
      Complex.measurableEquivRealProd.symm.measurableEmbedding]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  change planeDensity p * S.indicator 1 (Complex.measurableEquivRealProd.symm p) =
    (Complex.measurableEquivRealProd.symm ⁻¹' S).indicator planeDensity p
  by_cases hp : Complex.measurableEquivRealProd.symm p ∈ S
  · rw [indicator_of_mem hp, indicator_of_mem (show p ∈ Complex.measurableEquivRealProd.symm ⁻¹' S from hp), Pi.one_apply, mul_one]
  · rw [indicator_of_notMem hp, indicator_of_notMem (show p ∉ Complex.measurableEquivRealProd.symm ⁻¹' S from hp), mul_zero]

private theorem planeMass_integrable {S : Set ℂ} (hS : MeasurableSet S) :
    Integrable (planeMass S) ((volume : Measure ℝ).prod volume) := by
  have hd : Integrable planeDensity := by
    apply Integrable.of_integral_ne_zero
    have h := gauss_real_eq Set.univ MeasurableSet.univ
    simp only [planeMass, preimage_univ, indicator_univ, probReal_univ] at h
    rw [← h]
    exact one_ne_zero
  exact hd.indicator (Complex.measurableEquivRealProd.symm.measurable hS)

/-- Only the real coordinate is changed. The two outer marginals and the
almost-everywhere integrable inner sections are supplied by Fubini. -/
private theorem contract_integral {f g : ℝ × ℝ → ℝ}
    (hf : Integrable f ((volume : Measure ℝ).prod volume))
    (hg : Integrable g ((volume : Measure ℝ).prod volume))
    {a : ℝ} (ha : 0 < a) (hle : ∀ x y, f (x,y) ≤ g (a*x,y)) :
    a * (∫ p, f p) ≤ ∫ p, g p := by
  rw [Measure.volume_eq_prod, integral_prod_symm f hf, integral_prod_symm g hg,
    ← integral_const_mul]
  refine integral_mono_ae (hf.integral_prod_right.const_mul a) hg.integral_prod_right ?_
  filter_upwards [hf.prod_left_ae, hg.prod_left_ae] with y hy hy'
  have h := integral_mono hy (hy'.comp_mul_left' ha.ne') (fun x ↦ hle x y)
  rw [Measure.integral_comp_mul_left (fun x ↦ g (x,y)) a,
    abs_of_pos (inv_pos.mpr ha), smul_eq_mul] at h
  exact (le_inv_mul_iff₀ ha).mp h

private theorem real_abs_Lf {l b : ℝ} (hl : 0 ≤ l - 2*b) (hb : 0 ≤ b) (z : ℂ) :
    |(Lf l b z).re| = |z.re| * (l + b * (Complex.normSq z - 2)) := by
  have h : 0 ≤ l + b * (Complex.normSq z - 2) := by
    linarith only [hl, mul_nonneg hb (Complex.normSq_nonneg z)]
  rw [Lf, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero,
    sub_zero, abs_mul, abs_of_nonneg h]

private theorem plane_contract {l b a s t : ℝ} (hl : 0 ≤ l - 2*b) (hb : 0 ≤ b)
    (ha : 0 < a) (ha' : a ≤ 1) (hat : a*t = s) (x y : ℝ) :
    planeMass {z : ℂ | |(Lf l b z).re| ≤ t} (x,y) ≤
      planeMass {z : ℂ | |(Lf l b z).re| ≤ s} (a*x,y) := by
  let e := Complex.measurableEquivRealProd.symm
  have hnorm : Complex.normSq (e (a*x,y)) ≤ Complex.normSq (e (x,y)) := by
    change (a*x)*(a*x) + y*y ≤ x*x + y*y
    have ha₂ : a^2 ≤ 1 := by nlinarith
    linarith only [mul_le_mul_of_nonneg_right ha₂ (sq_nonneg x)]
  unfold planeMass
  by_cases ht : |(Lf l b (e (x,y))).re| ≤ t
  · have hs : |(Lf l b (e (a*x,y))).re| ≤ s := by
      rw [real_abs_Lf hl hb] at ht ⊢
      change |a*x| * _ ≤ s
      rw [abs_mul, abs_of_pos ha, mul_assoc, ← hat]
      exact mul_le_mul_of_nonneg_left ((mul_le_mul_of_nonneg_left
        (add_le_add le_rfl (mul_le_mul_of_nonneg_left (sub_le_sub hnorm le_rfl) hb))
        (abs_nonneg x)).trans ht) ha.le
    rw [Set.indicator_of_mem ht, Set.indicator_of_mem hs]
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (neg_le_neg hnorm)) (by positivity)
  · rw [Set.indicator_of_notMem ht]
    exact Set.indicator_nonneg (fun _ _ ↦ by unfold planeDensity; positivity) _

/-- For a visible profile with nonnegative radial coefficients, the probability
that its real part lies in a centered interval grows at most linearly in its radius. -/
theorem small_ball_scale {l b : ℝ} (hl : 0 ≤ l - 2*b) (hb : 0 ≤ b)
    {s t : ℝ} (hs : 0 < s) (hst : s ≤ t) :
    s * gaussC.real {z : ℂ | |(Lf l b z).re| ≤ t} ≤
      t * gaussC.real {z : ℂ | |(Lf l b z).re| ≤ s} := by
  have hM (u : ℝ) : MeasurableSet {z : ℂ | |(Lf l b z).re| ≤ u} :=
    measurableSet_le (Complex.continuous_re.comp (continuous_Lf l b)).abs.measurable measurable_const
  have ht := hs.trans_le hst
  rw [gauss_real_eq _ (hM t), gauss_real_eq _ (hM s), ← div_le_iff₀' ht, mul_div_right_comm]
  exact contract_integral (planeMass_integrable (hM t)) (planeMass_integrable (hM s))
    (div_pos hs ht) (plane_contract hl hb (div_pos hs ht) ((div_le_one ht).mpr hst)
      (div_mul_cancel₀ _ ht.ne'))

end

end Grothe.LowerAnalytic.HalfTilt
