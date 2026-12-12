-- Grothe/Lower/Blaschke.lean
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

/-!
# A lower estimate for translation by circular noise

At a disk point k, test the translated random variable against the disk
automorphism with constant coefficient k and linear coefficient 1 - |k|².
Rotation invariance kills every higher Fourier coefficient. We prove the
cancellation by a recurrence, without selecting a measurable argument.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Filter
open scoped ComplexConjugate Topology
noncomputable section

namespace Grothe.Lower.Blaschke

private def p (z : ℂ) := conj z / (‖z‖ : ℂ)

private lemma p_norm {z : ℂ} (hz : z ≠ 0) : ‖p z‖ = 1 := by
  rw [p, norm_div, Complex.norm_conj, Complex.norm_real, Real.norm_eq_abs, abs_norm,
    div_self (norm_ne_zero_iff.mpr hz)]

private lemma p_le (z : ℂ) : ‖p z‖ ≤ 1 := by
  by_cases h : z = 0
  · simp [p,h]
  · exact (p_norm h).le

private lemma p_mul (z : ℂ) : p z * z = (‖z‖ : ℂ) := by
  by_cases h : z = 0
  · simp [h]
  have hn : (‖z‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.mpr h
  rw [p, div_mul_eq_mul_div, Complex.conj_mul', sq, mul_div_cancel_right₀ _ hn]

private def test (k z : ℂ) := (conj k + p z) / (1 + k*p z)

private lemma test_le {k : ℂ} (hk : ‖k‖ < 1) (z : ℂ) : ‖test k z‖ ≤ 1 := by
  by_cases h : z = 0
  · simpa [test,p,h] using hk.le
  have hp := p_norm h
  have he : conj k + p z = p z * conj (1 + k*p z) := by
    have hh := Complex.mul_conj' (p z)
    rw [hp, Complex.ofReal_one, one_pow] at hh
    rw [map_add, map_one, map_mul]
    linear_combination -(conj k) * hh
  rw [test, he, norm_div, norm_mul, hp, one_mul, Complex.norm_conj]
  exact div_self_le_one _

variable {μ : Measure ℂ}
  (rot : ∀ c : ℂ, ‖c‖ = 1 → ∀ f : ℂ → ℂ, (∫ z, f (c*z) ∂μ) = ∫ z, f z ∂μ)

include rot in
private theorem cancel {k : ℂ} (hk : ‖k‖ < 1) {G : ℂ → ℂ} (hi : Integrable G μ)
    (D : ℝ → ℂ) (hG : ∀ z, (1+k*p z)*G z = p z * D ‖z‖) : (∫ z, G z ∂μ) = 0 := by
  let W (n : ℕ) (z : ℂ) := p z ^ n * G z
  have hw (n : ℕ) (z : ℂ) : ‖W n z‖ ≤ ‖G z‖ := by
    unfold W
    rw [norm_mul, norm_pow]
    exact mul_le_of_le_one_left (norm_nonneg _) (pow_le_one₀ (norm_nonneg _) (p_le z))
  have ih (n : ℕ) : Integrable (W n) μ :=
    hi.bdd_mul (by apply Measurable.aestronglyMeasurable; unfold p; fun_prop) (Filter.Eventually.of_forall fun z => by
      rw [norm_pow]; exact pow_le_one₀ (norm_nonneg _) (p_le z))
  have step (n : ℕ) :
      (∫ z, W n z ∂μ) = -k * (∫ z, W (n+1) z ∂μ) := by
    let c := Complex.exp ((Real.pi / (n+1) : ℝ) * Complex.I)
    have hc : ‖c‖ = 1 := Complex.norm_exp_ofReal_mul_I _
    have hpow : conj c ^ (n+1) = -1 := by
      rw [← map_pow]
      have h : c ^ (n+1) = -1 := by
        unfold c
        rw [← Complex.exp_nat_mul]
        convert Complex.exp_pi_mul_I using 2
        push_cast
        have hne : (n : ℂ)+1 ≠ 0 := by exact_mod_cast Nat.succ_ne_zero n
        field_simp
      rw [h, map_neg, map_one]
    let F (z : ℂ) := W n z + k*W (n+1) z
    have he (z : ℂ) : F z = p z^(n+1)*D ‖z‖ := by
      unfold F W
      rw [pow_succ]
      linear_combination p z ^ n * hG z
    have hz : (∫ z, F z ∂μ) = 0 := by
      have hh := rot c hc F
      have hr (z : ℂ) : F (c*z) = -F z := by
        have hp : p (c*z) = conj c * p z := by
          rw [p,p,map_mul,norm_mul,hc,one_mul,mul_div_assoc]
        rw [he, he, hp, mul_pow, hpow, norm_mul, hc, one_mul]
        ring
      simp_rw [hr, integral_neg] at hh
      exact (mul_eq_zero.mp (show (2 : ℂ)*(∫ z, F z ∂μ) = 0 by linear_combination -hh)).resolve_left
        two_ne_zero
    unfold F at hz
    rw [integral_add (ih n) ((ih _).const_mul k), integral_const_mul] at hz
    rw [neg_mul]
    exact eq_neg_of_add_eq_zero_left hz
  have recu (n : ℕ) : (∫ z, G z ∂μ) = (-k)^n * (∫ z, W n z ∂μ) := by
    induction n with
    | zero => simp [W]
    | succ n h => rw [h, step n, pow_succ, mul_assoc]
  have lim := (tendsto_pow_atTop_nhds_zero_of_lt_one (norm_nonneg _) hk).mul_const
    (∫ z, ‖G z‖ ∂μ)
  rw [zero_mul] at lim
  apply norm_le_zero_iff.mp
  refine le_of_tendsto_of_tendsto tendsto_const_nhds lim (Filter.Eventually.of_forall fun n => ?_)
  rw [recu n, norm_mul, norm_pow, norm_neg]
  exact mul_le_mul_of_nonneg_left ((norm_integral_le_integral_norm _).trans
    (integral_mono (ih n).norm hi.norm (hw n))) (pow_nonneg (norm_nonneg _) _)

include rot in
/-- The constant and first coefficients of the disk automorphism give a
pointwise support inequality for any rotation-invariant noise law. -/
theorem translate [IsProbabilityMeasure μ] (hi : Integrable (fun z => z) μ) {k : ℂ} (hk : ‖k‖ ≤ 1) (a : ℂ) (σ : ℝ) :
    (conj k * a).re + σ*(1-‖k‖^2)*(∫ z, ‖z‖ ∂μ) ≤
      ∫ z : ℂ, ‖a + (σ : ℂ)*z‖ ∂μ := by
  have hz : (∫ z : ℂ, z ∂μ) = 0 := by
    have hh := rot (-1) (by simp) id
    simp only [id_eq, neg_one_mul] at hh
    rw [integral_neg (fun z : ℂ => z)] at hh
    exact (mul_eq_zero.mp (show (2 : ℂ)*(∫ z : ℂ, z ∂μ) = 0 by
      linear_combination -hh)).resolve_left two_ne_zero
  have ia : Integrable (fun z : ℂ => a + (σ : ℂ)*z) μ :=
    (integrable_const a).add (hi.const_mul _)
  rcases hk.eq_or_lt with he | hk
  · have h := norm_integral_le_integral_norm (μ := μ) (fun z : ℂ => a + (σ : ℂ)*z)
    rw [integral_add (integrable_const _) (hi.const_mul _), integral_const_mul, hz,
      mul_zero, add_zero, integral_const, probReal_univ, one_smul] at h
    simpa [he, norm_mul] using (Complex.re_le_norm (conj k*a)).trans
      (show ‖conj k*a‖ ≤ ∫ z : ℂ, ‖a + (σ : ℂ)*z‖ ∂μ by
        rwa [norm_mul, Complex.norm_conj, he, one_mul])
  let b := ((σ*(1-‖k‖^2) : ℝ) : ℂ)
  let V (z : ℂ) := test k z * (a + σ*z)
  let L (z : ℂ) := conj k*a + b*(‖z‖ : ℂ) + conj k*σ*z
  have iv : Integrable V μ := ia.bdd_mul (by apply Measurable.aestronglyMeasurable; unfold test p; fun_prop)
    (Filter.Eventually.of_forall (test_le hk))
  have ih : Integrable (fun z => (‖z‖ : ℂ)) μ :=
    hi.mono (by fun_prop) (by simp)
  have il : Integrable L μ :=
    ((integrable_const _).add (ih.const_mul _)).add (hi.const_mul _)
  have hzero : (∫ z, V z - L z ∂μ) = 0 := by
    apply cancel rot hk (iv.sub il)
      (fun r => (1 - (‖k‖ : ℂ)^2)*(a-(σ : ℂ)*r*k))
    intro z
    have hd : 1 + k*p z ≠ 0 := by
      have hh : ‖k*p z‖ < 1 := by
        rw [norm_mul]
        exact lt_of_le_of_lt (mul_le_of_le_one_right (norm_nonneg _) (p_le z)) hk
      intro he
      rw [eq_neg_of_add_eq_zero_right he, norm_neg, norm_one] at hh
      exact lt_irrefl _ hh
    have he : (1+k*p z)*test k z = conj k + p z := by
      rw [test, mul_div_cancel₀ _ hd]
    rw [Pi.sub_apply]
    unfold L V b
    push_cast
    rw [mul_sub, ← mul_assoc, he]
    linear_combination (σ : ℂ) * (1-(‖k‖ : ℂ)^2) * (p_mul z) -
      (a + (σ : ℂ)*z) * p z * (Complex.mul_conj' k)
  rw [integral_sub iv il, sub_eq_zero] at hzero
  have h : ‖∫ z, V z ∂μ‖ ≤ ∫ z : ℂ, ‖a + (σ : ℂ)*z‖ ∂μ := by
    refine (norm_integral_le_integral_norm V).trans (integral_mono iv.norm ia.norm ?_)
    intro z
    change ‖test k z * (a + σ*z)‖ ≤ _
    rw [norm_mul]
    exact mul_le_of_le_one_left (norm_nonneg _) (test_le hk _)
  rw [hzero] at h
  unfold L at h
  have il' : Integrable (fun z => conj k*a + b*(‖z‖ : ℂ)) μ :=
    (integrable_const _).add (ih.const_mul _)
  rw [integral_add il' (hi.const_mul _),
    integral_add (integrable_const _) (ih.const_mul _), integral_const_mul b, integral_const_mul (conj k*σ),
    hz, mul_zero, add_zero, integral_const, probReal_univ, one_smul, integral_complex_ofReal] at h
  have hr := (Complex.re_le_norm _).trans h
  unfold b at hr
  rwa [Complex.add_re, ← Complex.ofReal_mul, Complex.ofReal_re] at hr

end Grothe.Lower.Blaschke
