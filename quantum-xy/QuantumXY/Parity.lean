import QuantumXY.Radial
import QuantumXY.Expansion

/-! The two possible parities of the angular observable leave complementary
terms of the same exponential series. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory

private lemma vanish (f : ℝ → ℝ) (n : ℕ)
    (h : ∀ x y, component f n (x,-y) = -component f n (x,y)) :
    (∫ p, component f n p ∂mu2) = 0 := by
  by_cases hi : Integrable (component f n) mu2
  · rw [integral_prod _ hi]
    have he (x : ℂ) : (∫ y, component f n (x,y) ∂gaussC) = 0 := by
      have ht := integral_rot_gaussC (-1) (by simp) (fun y => component f n (x,y))
      simp only [neg_one_mul,h,integral_neg] at ht
      linarith
    simp_rw [he,integral_zero]
  exact integral_undef hi

lemma signed_even (k : ℕ) : (∫ p, component id (2*k) p ∂mu2) = 0 := by
  apply vanish
  intro x y
  simp only [component,id_eq,cosine,inner_neg_right,norm_neg,pow_mul,neg_sq,neg_div,mul_neg]

lemma absolute_odd (k : ℕ) : (∫ p, component abs (2*k+1) p ∂mu2) = 0 := by
  apply vanish
  intro x y
  simp only [component,cosine,inner_neg_right,norm_neg,pow_succ _ (2*k),pow_mul,neg_sq,
    neg_div,abs_neg,mul_neg,neg_mul]

lemma factor (x y : ℂ) : inner ℝ x y = ‖x‖ * ‖y‖ * cosine x y := by
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  rw [cosine,mul_div_cancel₀ _ (by simp [hx,hy])]

lemma signed_odd (k : ℕ) : (∫ p, component id (2*k+1) p ∂mu2) =
    radius (2*k+1)^2 * circle (2*k+2) := by
  rw [← radial_pair]
  congr 1
  funext p
  rw [component,id_eq,factor,mul_pow,mul_pow,mul_assoc _ (cosine _ _ ^ _),← pow_succ]
  rw [show 2*k+1+1 = 2*k+2 by omega,show 2*k+2 = 2*(k+1) by omega]
  simp only [pow_mul,sq_abs]

lemma absolute_even (k : ℕ) : (∫ p, component abs (2*k) p ∂mu2) =
    radius (2*k)^2 * circle (2*k+1) := by
  rw [← radial_pair]
  congr 1
  funext p
  rw [component,factor,mul_pow,mul_pow,pow_succ]
  simp only [pow_mul,sq_abs,mul_assoc]

end QuantumXY.Gaussian
