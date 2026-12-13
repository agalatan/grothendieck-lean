import QuantumXY.Tilt
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! Scale a correlated pair to the exponential tilt of two independent
normals, then exchange integration with the exponential series. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory Real

def sample (t : ℝ) (p : ℂ × ℂ) : ℝ :=
  cosine p.1 (t • p.1 + (√(1-t^2)) • p.2)

lemma sample_meas (t : ℝ) : Measurable (sample t) :=
  by
    have hm : Continuous (fun p : ℂ × ℂ => (p.1,t • p.1 + (√(1-t^2)) • p.2)) := by fun_prop
    unfold sample
    simpa only [Function.comp_def] using! cosine_meas.comp hm.measurable

lemma sample_le (t : ℝ) (p : ℂ × ℂ) : |sample t p| ≤ 1 := cosine_le _ _

variable {t : ℝ} {f : ℝ → ℝ}

lemma sq_lt (ht : |t| < 1) : t^2 < 1 := by
  obtain ⟨hl,hu⟩ := abs_lt.mp ht
  nlinarith

lemma bounded_integral {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {g : Ω → ℝ} (hg : Measurable g)
    (hb : ∀ p, |g p| ≤ 1) : Integrable g μ :=
  (integrable_const (1:ℝ)).mono' hg.aestronglyMeasurable
    (Filter.Eventually.of_forall fun p => by rw [Real.norm_eq_abs]; exact hb p)

set_option maxHeartbeats 650000 in
lemma tilt (ht : |t| < 1) (hf : Measurable f) (hb : ∀ r, |r| ≤ 1 → |f r| ≤ 1) :
    (∫ p, f (sample t p) ∂mu2) =
      (1-t^2) * ∫ p, kernel t p * f (cosine p.1 p.2) ∂mu2 := by
  have hi : Integrable (fun p => f (sample t p)) mu2 := bounded_integral (μ := mu2) (hf.comp (sample_meas t))
    (fun p => hb _ (sample_le t p))
  have hk : Integrable (fun p => kernel t p * f (cosine p.1 p.2)) mu2 := by
    refine (integrable_kernel ht).mono'
      ((kernel_meas t).mul (hf.comp cosine_meas)).aestronglyMeasurable
        (Filter.Eventually.of_forall fun p => ?_)
    rw [Real.norm_eq_abs,abs_mul,abs_of_pos (show 0 < kernel t p from Real.exp_pos _)]
    exact mul_le_of_le_one_right (Real.exp_pos _).le (hb _ (cosine_le _ _))
  have hpos := Real.sqrt_pos.mpr (sub_pos.mpr (sq_lt ht))
  have hm : Measurable (fun x => ∫ y, f (sample t (x,y)) ∂gaussC) :=
    (hf.comp (sample_meas t)).stronglyMeasurable.integral_prod_right'.measurable
  rw [integral_prod _ hi,integral_prod _ hk,dilate hpos _ hm,
    Real.sq_sqrt (sub_nonneg.mpr (sq_lt ht).le)]
  congr 2
  funext x
  rw [conditional t x (fun y => f (cosine x y))
    (hf.comp (cosine_meas.comp (measurable_const.prodMk measurable_id))),sub_sub_cancel]
  congr 2
  funext y
  unfold sample
  rw [smul_comm t,← smul_add,cosine_scale hpos]

lemma exp_power (u : ℝ) :
    HasSum (fun n : ℕ => u ^ n / n.factorial) (Real.exp u) := by
  rw [Real.exp_eq_exp_ℝ]
  exact NormedSpace.expSeries_div_hasSum_exp u

def component (f : ℝ → ℝ) (n : ℕ) (p : ℂ × ℂ) :=
  inner ℝ p.1 p.2 ^ n * f (cosine p.1 p.2)

lemma component_meas (hf : Measurable f) (n : ℕ) : Measurable (component f n) :=
  ((continuous_fst.inner continuous_snd).pow n).measurable.mul (hf.comp cosine_meas)

lemma expansion (ht : |t| < 1) (hf : Measurable f) (hb : ∀ r, |r| ≤ 1 → |f r| ≤ 1) :
    HasSum (fun n : ℕ => ((2*t)^n / n.factorial) * ∫ p, component f n p ∂mu2)
      (∫ p, kernel t p * f (cosine p.1 p.2) ∂mu2) := by
  let u := fun p : ℂ × ℂ => 2*t*inner ℝ p.1 p.2
  have he : Integrable (fun p => Real.exp |u p|) mu2 := by
    have hu : Measurable u := by unfold u; fun_prop
    refine ((integrable_kernel ht).add (integrable_kernel (t := -t) (by rwa [abs_neg]))).mono'
      (continuous_abs.measurable.comp hu).exp.aestronglyMeasurable (Filter.Eventually.of_forall fun p => ?_)
    simp only [Pi.add_apply,Real.norm_of_nonneg (Real.exp_pos _).le,kernel,mul_neg,neg_mul]
    rcases le_total 0 (u p) with h | h
    · rw [abs_of_nonneg h]
      exact le_add_of_nonneg_right (Real.exp_pos _).le
    rw [abs_of_nonpos h]
    exact le_add_of_nonneg_left (Real.exp_pos _).le
  simp_rw [← integral_const_mul]
  apply hasSum_integral_of_dominated_convergence (fun n p => |u p| ^ n / n.factorial)
  · exact fun n => (measurable_const.mul (component_meas hf n)).aestronglyMeasurable
  · intro n
    refine Filter.Eventually.of_forall fun p => ?_
    unfold component
    rw [← mul_assoc,Real.norm_eq_abs,abs_mul]
    refine (mul_le_of_le_one_right (abs_nonneg _) (hb _ (cosine_le _ _))).trans_eq ?_
    unfold u
    rw [div_mul_eq_mul_div,← mul_pow,abs_div,abs_pow,abs_of_nonneg (by positivity :
      0 ≤ (n.factorial:ℝ))]
  · exact Filter.Eventually.of_forall fun p => (exp_power |u p|).summable
  · simp_rw [(exp_power _).tsum_eq]
    exact he
  · refine Filter.Eventually.of_forall fun p => ?_
    simp only [component,← mul_assoc,div_mul_eq_mul_div,← mul_pow]
    simpa only [div_mul_eq_mul_div,kernel,u] using! (exp_power (u p)).mul_right (f (cosine p.1 p.2))

end QuantumXY.Gaussian
