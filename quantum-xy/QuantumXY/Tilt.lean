import QuantumXY.Gaussian
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-! Conditional Gaussian translations and scaling. The exponential kernel
is relative to the product of two independent complex normals. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory Real

def cosine (x y : ℂ) : ℝ := inner ℝ x y / (‖x‖ * ‖y‖)

lemma cosine_meas : Measurable (fun p : ℂ × ℂ => cosine p.1 p.2) := by
  unfold cosine
  exact (continuous_fst.inner continuous_snd).measurable.div
    (measurable_fst.norm.mul measurable_snd.norm)

lemma cosine_le (x y : ℂ) : |cosine x y| ≤ 1 :=
  abs_real_inner_div_norm_mul_norm_le_one x y

lemma cosine_scale {s : ℝ} (hs : 0 < s) (x y : ℂ) :
    cosine (s • x) (s • y) = cosine x y := by
  unfold cosine
  rw [real_inner_smul_left,real_inner_smul_right,norm_smul,norm_smul,
    Real.norm_eq_abs,abs_of_pos hs,show s*‖x‖*(s*‖y‖) = s^2*(‖x‖*‖y‖) by ring,
    ← mul_assoc,← sq,mul_div_mul_left _ _ (by positivity : s^2 ≠ 0)]

lemma translate (a : ℂ) (f : ℂ → ℝ) (hf : Measurable f) :
    (∫ y, f (a+y) ∂gaussC) =
      ∫ y, Real.exp (2*inner ℝ a y-‖a‖^2)*f y ∂gaussC := by
  rw [integral_gaussC_eq_volume (fun y => f (a+y)) (by fun_prop),
    integral_gaussC_eq_volume _ (by fun_prop)]
  rw [← integral_add_left_eq_self a (f := fun y : ℂ =>
    π⁻¹ * Real.exp (-Complex.normSq y) * (Real.exp (2*inner ℝ a y-‖a‖^2)*f y))]
  congr 1
  funext y
  conv_rhs => rw [← mul_assoc,mul_assoc (π⁻¹),← Real.exp_add]
  rw [Complex.normSq_eq_norm_sq,
    Complex.normSq_eq_norm_sq, norm_add_sq_real,inner_add_right,real_inner_self_eq_norm_sq]
  ring_nf

lemma dilate {s : ℝ} (hs : 0 < s) (f : ℂ → ℝ) (hf : Measurable f) :
    (∫ x, f x ∂gaussC) =
      s^2 * ∫ x, Real.exp ((1-s^2)*‖x‖^2)*f (s • x) ∂gaussC := by
  rw [integral_gaussC_eq_volume _ hf,integral_gaussC_eq_volume _ (by fun_prop)]
  have he := Measure.integral_comp_smul (μ := (volume : Measure ℂ))
    (fun z : ℂ => π⁻¹ * Real.exp (-Complex.normSq z) * f z) s
  rw [Complex.finrank_real_complex,abs_of_pos (by positivity),smul_eq_mul] at he
  rw [← mul_inv_cancel_left₀ (by positivity : s^2 ≠ 0)
    (∫ z : ℂ, π⁻¹ * Real.exp (-Complex.normSq z) * f z),← he]
  congr 2
  funext x
  conv_rhs => rw [← mul_assoc,mul_assoc (π⁻¹),← Real.exp_add]
  rw [Complex.normSq_eq_norm_sq,
    Complex.normSq_eq_norm_sq,norm_smul,Real.norm_eq_abs,abs_of_pos hs]
  ring_nf

def kernel (t : ℝ) (p : ℂ × ℂ) := Real.exp (2*t*inner ℝ p.1 p.2)

lemma kernel_meas (t : ℝ) : Measurable (kernel t) := by unfold kernel; fun_prop

lemma conditional (t : ℝ) (x : ℂ) (g : ℂ → ℝ) (hg : Measurable g) :
    (∫ y, kernel t (x,y) * g y ∂gaussC) =
      Real.exp (t^2*‖x‖^2) * ∫ y, g (t • x + y) ∂gaussC := by
  rw [translate _ _ hg,← integral_const_mul]
  congr 1
  funext y
  simp only [kernel, real_inner_smul_left, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
  rw [← mul_assoc,← Real.exp_add]
  ring_nf

lemma integrable_exp {a : ℝ} (ha : a < 1) :
    Integrable (fun x : ℂ => Real.exp (a*‖x‖^2)) gaussC := by
  have he := dilate (Real.sqrt_pos.mpr (sub_pos.mpr ha)) (fun _ => 1) measurable_const
  rw [Real.sq_sqrt (by linarith),sub_sub_cancel] at he
  simp only [mul_one,integral_const,probReal_univ,one_smul] at he
  apply Integrable.of_integral_ne_zero
  intro h
  rw [h,mul_zero] at he
  exact one_ne_zero he

lemma integrable_kernel {t : ℝ} (ht : |t| < 1) : Integrable (kernel t) mu2 := by
  have hi := integrable_exp ht
  refine (hi.mul_prod hi).mono' (kernel_meas t).aestronglyMeasurable
    (Filter.Eventually.of_forall fun ⟨x,y⟩ => ?_)
  simp only [kernel, Real.norm_of_nonneg (Real.exp_pos _).le,← Real.exp_add]
  apply Real.exp_le_exp.mpr
  have h := mul_le_mul_of_nonneg_left (abs_real_inner_le_norm x y) (abs_nonneg t)
  rw [← abs_mul] at h
  nlinarith only [le_abs_self (t * inner ℝ x y),h,
    mul_nonneg (abs_nonneg t) (sq_nonneg (‖x‖-‖y‖))]

end QuantumXY.Gaussian
