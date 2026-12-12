-- Grothe/LowerAnalytic/Mixed/Intercept.lean
import Grothe.LowerAnalytic.Mixed.Excess
import Grothe.LowerAnalytic.Mixed.Weighted

/-!
# Conditioning on the intercept before the Janson comparison

Excess §3. Apply the weighted comparison with both signs of the added
normal. This eliminates the cross term before any Gaussian integration
and recovers the maximum that occurs in the definition of noise.

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.Seven

open MeasureTheory ProbabilityTheory Real MvPolynomial
open Grothe.Lower

noncomputable section

theorem map_gaussC_real :
    gaussC.map (fun z ↦ √2 * z.re) = gaussianReal 0 1 := by
  have he : (fun z : ℂ ↦ √2 * z.re) ∘ toC = fun x ↦ x 0 := by
    funext x
    simp only [Function.comp_apply, toC, Complex.div_ofReal_re, Complex.add_re,
      Complex.ofReal_re, Complex.mul_I_re, Complex.ofReal_im, neg_zero, add_zero]
    exact mul_div_cancel₀ _ (by positivity)
  have hm : Measurable (fun z : ℂ ↦ √2 * z.re) := by fun_prop
  rw [gaussC, Measure.map_map hm measurable_toC, he, stdGaussian]
  simpa using Measure.pi_map_eval (μ := fun _ : Fin 2 ↦ gaussianReal 0 1) (0 : Fin 2)

private theorem gaussC_real (f : ℝ → ℝ) (hf : Measurable f) :
    (∫ z, f (√2 * z.re) ∂gaussC) = ∫ x, f x ∂gaussianReal 0 1 := by
  rw [← map_gaussC_real, integral_map (by fun_prop) hf.aestronglyMeasurable]

private theorem abs_pair (x y : ℝ) : |x + y| + |x - y| = 2 * max |x| |y| := by
  simp only [abs_eq_max_neg, max_def]
  split_ifs <;> linarith

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

private def addNormal (F : MvPolynomial (Fin n) ℝ) (s : ℝ) :
    MvPolynomial (Fin (n+1)) ℝ := rename Fin.succ F + C s * X 0

private lemma split_normal (s : ℝ) (x : Fin n → ℝ) (t : ℝ) :
    eval (Fin.cons t x) (addNormal F s) = eval x F + s*t := by
  simp only [addNormal, map_add, map_mul, eval_C, eval_X, Fin.cons_zero, eval_rename]
  congr 1

private lemma split_integral (G : (Fin (n+1) → ℝ) → ℝ) :
    (∫ x, G x ∂stdGaussian (n+1)) =
      ∫ p : (Fin n → ℝ) × ℝ, G (Fin.cons p.2 p.1) ∂(stdGaussian n).prod (gaussianReal 0 1) :=
  Grothe.Janson.Entropy.integral_fresh G

private lemma abs_buffer (hF : Grothe.Janson.WienerChaos d F) (hd : 0 < d) (s : ℝ) :
    π * (∫ x, |eval x (addNormal F s)| ∂stdGaussian (n+1)) ≤
      π/4 + 2 * ∫ x, eval x (addNormal F s) ^ 2 ∂stdGaussian (n+1) := by
  let P := addNormal F s
  let v := ∫ x, eval x P ^ 2 ∂stdGaussian (n+1)
  have hv : 0 ≤ v := integral_nonneg (fun _ ↦ sq_nonneg _)
  have ha := Grothe.Janson.Weighted.buffered_l1_le hF hd s
  rw [Grothe.Janson.gaussE_apply] at ha
  simp_rw [map_pow] at ha
  change (∫ x, |eval x P| ∂stdGaussian (n+1)) ≤ √(2/π)*√v at ha
  refine (mul_le_mul_of_nonneg_left ha pi_pos.le).trans ?_
  change π * (√(2/π)*√v) ≤ π/4 + 2*v
  have he : (π*√(2/π))^2 = 2*π := by
    rw [mul_pow, sq_sqrt (by positivity)]
    field_simp
  nlinarith only [sq_nonneg (π*√(2/π) - 4*√v), sq_sqrt hv, he]

private lemma pair_abs (F : MvPolynomial (Fin n) ℝ) {r : ℝ} (hr : 0 < r) :
    (∫ x, |eval x (addNormal F (r/√2))| ∂stdGaussian (n+1)) +
    (∫ x, |eval x (addNormal F (-(r/√2)))| ∂stdGaussian (n+1)) =
      2 * ∫ y, noise (eval y F) r ∂stdGaussian n := by
  rw [← integral_add (integrable_eval (addNormal F (r/√2))).abs
    (integrable_eval (addNormal F (-(r/√2)))).abs,
    split_integral]
  simp_rw [split_normal, neg_mul, ← sub_eq_add_neg, abs_pair]
  have hi : Integrable (fun p : (Fin n → ℝ) × ℝ ↦
      max |eval p.1 F| |r/√2*p.2|) ((stdGaussian n).prod (gaussianReal 0 1)) := by
    have hg : Integrable (fun t : ℝ ↦ t) (gaussianReal 0 1) := by
      simpa using integrable_pow_gaussian 1
    exact ((integrable_eval F).abs.comp_fst _).sup (((hg.const_mul _).abs).comp_snd _)
  rw [integral_const_mul, integral_prod _ hi]
  congr 1
  refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
  change (∫ t, max |eval y F| |r/√2*t| ∂gaussianReal 0 1) = noise (eval y F) r
  rw [← gaussC_real (fun t ↦ max |eval y F| |r/√2*t|) (by fun_prop)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  change max |eval y F| |r/√2*(√2*z.re)| = max |eval y F| (r*|z.re|)
  rw [← mul_assoc, div_mul_cancel₀ _ (by positivity), abs_mul, abs_of_pos hr]

set_option maxHeartbeats 600000 in
private lemma pair_variance (F : MvPolynomial (Fin n) ℝ) (s : ℝ) :
    (∫ x, eval x (addNormal F s) ^ 2 ∂stdGaussian (n+1)) +
    (∫ x, eval x (addNormal F (-s)) ^ 2 ∂stdGaussian (n+1)) =
      2 * ((∫ y, eval y F ^ 2 ∂stdGaussian n) + s^2) := by
  have hi {m : ℕ} (P : MvPolynomial (Fin m) ℝ) :
      Integrable (fun x ↦ eval x P ^ 2) (stdGaussian m) := by
    exact (integrable_eval (P^2)).congr (Filter.Eventually.of_forall fun x ↦ map_pow (eval x) P 2)
  rw [← integral_add (hi (addNormal F s)) (hi (addNormal F (-s))), split_integral]
  have he (a t : ℝ) : (a + s*t)^2 + (a + -s*t)^2 = 2*(a^2 + s^2*t^2) := by ring
  simp_rw [split_normal, he]
  rw [integral_const_mul, integral_add ((hi F).comp_fst _)
    (((integrable_pow_gaussian 2).const_mul (s^2)).comp_snd _),
    integral_fun_fst (fun x ↦ eval x F ^ 2), integral_fun_snd (fun t : ℝ ↦ s^2*t^2),
    integral_const_mul (s^2), integral_sq_gaussianReal]
  norm_num

/-- The buffered real moment needed after removing the slope. -/
theorem intercept (hF : Grothe.Janson.WienerChaos d F) (hd : 0 < d) {r : ℝ} (hr : 0 < r) :
    π * (∫ y, noise (eval y F) r ∂stdGaussian n) ≤
      π/4 + 2 * (∫ y, eval y F ^ 2 ∂stdGaussian n) + r^2 := by
  have h := add_le_add (abs_buffer hF hd (r/√2)) (abs_buffer hF hd (-(r/√2)))
  rw [← mul_add, pair_abs F hr] at h
  have hv := pair_variance F (r/√2)
  rw [div_pow, sq_sqrt (by norm_num)] at hv
  linarith only [h, hv]

/-- Combined slope comparison for every polynomial intercept of a single
positive order and an arbitrary square-integrable, possibly dependent slope. -/
theorem conditional_trial (hF : Grothe.Janson.WienerChaos d F) (hd : 0 < d)
    {B : (Fin n → ℝ) → ℝ} (hb : Integrable B (stdGaussian n))
    (hs : Integrable (fun y ↦ B y ^ 2) (stdGaussian n)) {r : ℝ} (hr : 0 < r) :
    π * (∫ y, (noise (eval y F) |r+B y| + noise (eval y F) |r-B y|)/2 ∂stdGaussian n) ≤
      π/4 + 2 * (∫ y, eval y F ^ 2 ∂stdGaussian n) + r^2 +
      0.65205/r * (∫ y, B y ^ 2 ∂stdGaussian n) := by
  have h := conditional_slope (integrable_eval F) hb hs hr
  rw [show (0.65205:ℝ)/r = 2*(0.326025/r) by ring]
  linarith only [h, intercept hF hd hr]

end

end Grothe.LowerAnalytic.Seven
