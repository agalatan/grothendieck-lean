import Chaos.ClipProjection
import Chaos.Moments

/-!
# A radial bound for dependent pairs in one Wiener chaos

Any affine upper bound in the variance for the clipped normal transfers to an
affine upper bound in the total energy of a pair. The two components can
share every input. Two orthogonal slices cancel the angular dependence of
their variances before the half-turn integration.

Agent-ID: codex-a6e3 · #1251
-/

open Filter MeasureTheory MvPolynomial Real
open ProbabilityTheory hiding stdGaussian

noncomputable section
namespace Chaos.AngularClip

open Chaos.Core Chaos.Core.Moments

variable {n d : ℕ} {F G : MvPolynomial (Fin n) ℝ}

/-- The variance parameter here is `s²/2`. -/
def NormalBound (m b : ℝ) : Prop :=
  ∀ s : ℝ, 0 ≤ s →
    (∫ z, clip (s * |z| / √2) ∂gaussianReal 0 1) ≤ m * s ^ 2 + b

private lemma excess_int {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {X : Ω → ℝ} (hm : Measurable X) (hi : Integrable (fun x ↦ X x ^ 2) μ) :
    Integrable (fun x ↦ max (|X x| - 1) 0 ^ 2) μ := by
  refine hi.mono' (by fun_prop) (Eventually.of_forall fun x ↦ ?_)
  rw [Real.norm_of_nonneg (sq_nonneg _), ← sq_abs (X x)]
  exact pow_le_pow_left₀ (le_max_right _ _) (max_le (by linarith) (abs_nonneg _)) _

set_option maxHeartbeats 600000 in
private theorem real_clip {m b : ℝ} (h : NormalBound m b) (hd : 0 < d)
    (hF : WienerChaos d F) :
    (∫ x, clip |eval x F| ∂stdGaussian n) ≤ 2 * m * gaussE n (F ^ 2) + b := by
  let σ := √(gaussE n (F ^ 2))
  have hs : 0 ≤ σ := sqrt_nonneg _
  have hs2 : σ ^ 2 = gaussE n (F ^ 2) := sq_sqrt (by
    rw [sq]; exact gaussE_mul_self_nonneg F)
  have he : (∫ z, max (σ * |z| - 1) 0 ^ 2 ∂gaussianReal 0 1) ≤
      ∫ x, max (|eval x F| - 1) 0 ^ 2 ∂stdGaussian n := by
    simpa only [σ, gaussE_apply, map_pow, gaussianMeasure, stdGaussian] using
      real_squared_excess hd (F := F) ⟨hF.1, hF.2⟩ zero_lt_one
  have hx : Integrable (fun x ↦ eval x F ^ 2) (stdGaussian n) := by
    exact (integrable_eval (F ^ 2)).congr (Eventually.of_forall fun x ↦ map_pow (eval x) F 2)
  have hx' := excess_int (X := fun x ↦ eval x F) (MvPolynomial.continuous_eval F).measurable hx
  have hz : Integrable (fun z : ℝ ↦ (σ * |z|) ^ 2) (gaussianReal 0 1) := by
    simp_rw [mul_pow, sq_abs]
    exact normal_sq_integrable.const_mul _
  have hz' : Integrable (fun z : ℝ ↦ max (σ * |z| - 1) 0 ^ 2) (gaussianReal 0 1) := by
    have hu := excess_int (X := fun z : ℝ ↦ σ * |z|) (by fun_prop) hz
    simpa only [abs_mul, abs_of_nonneg hs, abs_abs] using hu
  have hnorm := h (√2 * σ) (by positivity)
  have scale (z : ℝ) : √2 * σ * |z| / √2 = σ * |z| := by field_simp
  simp_rw [scale, clip] at hnorm
  rw [integral_sub hz hz'] at hnorm
  simp_rw [mul_pow, sq_abs, integral_const_mul, normal_second, mul_one, hs2,
    Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)] at hnorm
  simp_rw [clip, sq_abs]
  rw [integral_sub hx hx']
  simp only [gaussE_apply, map_pow] at hnorm ⊢
  linarith only [hnorm, he]

private def proj (F G : MvPolynomial (Fin n) ℝ) (θ : ℝ) :=
  MvPolynomial.C (cos θ) * F - MvPolynomial.C (sin θ) * G

private def mean (F G : MvPolynomial (Fin n) ℝ) (θ : ℝ) :=
  ∫ x, clip (B / A * |eval x (proj F G θ)|) ∂stdGaussian n

private lemma variance_add (F G : MvPolynomial (Fin n) ℝ) (θ : ℝ) :
    gaussE n (proj F G θ ^ 2) + gaussE n (proj F G (θ + π / 2) ^ 2) =
      gaussE n (F ^ 2 + G ^ 2) := by
  rw [← map_add]
  apply congrArg (gaussE n)
  have ht := congrArg (MvPolynomial.C : ℝ →+* MvPolynomial (Fin n) ℝ)
    (cos_sq_add_sin_sq θ)
  simp only [map_add, map_pow, map_one] at ht
  simp only [proj, cos_add_pi_div_two, sin_add_pi_div_two, map_neg]
  linear_combination (F ^ 2 + G ^ 2) * ht

private lemma mean_le {m b : ℝ} (h : NormalBound m b) (hd : 0 < d)
    (hF : WienerChaos d F) (hG : WienerChaos d G) (θ : ℝ) :
    mean F G θ ≤ 2 * m * ((B / A) ^ 2 * gaussE n (proj F G θ ^ 2)) + b := by
  have hp : WienerChaos d (proj F G θ) := (hF.const_mul _).sub (hG.const_mul _)
  have hc := real_clip h hd (hp.const_mul (B / A))
  have hn := div_nonneg B_pos.le A_pos.le
  simpa only [mean, gaussE_apply, map_pow, map_mul, eval_C, abs_mul,
    abs_of_nonneg hn, mul_pow, integral_const_mul] using hc

private lemma mean_projection (F G : MvPolynomial (Fin n) ℝ) (t : ℝ) :
    IntervalIntegrable (fun θ ↦ mean F G (θ + t)) volume 0 π ∧
    π * (B * ∫ x, clip (√(eval x F ^ 2 + eval x G ^ 2)) ∂stdGaussian n) ≤
      ∫ θ in (0 : ℝ)..π, mean F G (θ + t) := by
  let H (θ : ℝ) (x : Fin n → ℝ) :=
    clip (B / A * |cos (θ + t) * eval x F - sin (θ + t) * eval x G|)
  let ν := volume.restrict (Set.uIoc (0 : ℝ) π)
  have hc : Integrable (fun θ ↦ cos (θ + t)) ν :=
    intervalIntegrable_iff.mp ((Real.continuous_cos.comp
      (continuous_id.add continuous_const)).intervalIntegrable 0 π)
  have hs : Integrable (fun θ ↦ sin (θ + t)) ν :=
    intervalIntegrable_iff.mp ((Real.continuous_sin.comp
      (continuous_id.add continuous_const)).intervalIntegrable 0 π)
  have hu := ((hc.mul_prod (integrable_eval F)).sub' (hs.mul_prod (integrable_eval G))).norm
  have hF := MvPolynomial.continuous_eval F
  have hG := MvPolynomial.continuous_eval G
  have hint : Integrable (Function.uncurry H) (ν.prod (stdGaussian n)) := by
    refine (hu.const_mul (2 * (B / A))).mono'
      (Continuous.aestronglyMeasurable (by unfold H Function.uncurry; fun_prop)) ?_
    refine Eventually.of_forall fun ⟨θ,x⟩ ↦ ?_
    simp only [Function.uncurry, H, Real.norm_eq_abs, abs_of_nonneg (clip_nonneg _), mul_assoc]
    have hn := mul_nonneg (div_nonneg B_pos.le A_pos.le)
      (abs_nonneg (cos (θ + t) * eval x F - sin (θ + t) * eval x G))
    generalize B / A * |cos (θ + t) * eval x F - sin (θ + t) * eval x G| = r at *
    unfold clip
    rcases le_total (r - 1) 0 with h | h
    · rw [max_eq_right h]; nlinarith
    · rw [max_eq_left h]; nlinarith
  have he (θ : ℝ) : mean F G (θ + t) = ∫ x, H θ x ∂stdGaussian n := by
    simp only [mean, H, proj, map_mul, map_sub, eval_C]
  simp_rw [he]
  refine ⟨intervalIntegrable_iff.mpr hint.integral_prod_left, ?_⟩
  rw [MeasureTheory.intervalIntegral_integral_swap (a := 0) (b := π) (f := H) hint,
    ← integral_const_mul, ← integral_const_mul]
  have hi : Integrable (fun x ↦ ∫ θ in (0 : ℝ)..π, H θ x) (stdGaussian n) := by
    simp_rw [intervalIntegral.integral_of_le pi_pos.le]
    simpa only [ν, Set.uIoc_of_le pi_pos.le, Function.uncurry] using hint.integral_prod_right
  have hl : Integrable (fun x ↦ π * (B * clip (√(eval x F ^ 2 + eval x G ^ 2))))
      (stdGaussian n) := by
    refine hi.mono' (Continuous.aestronglyMeasurable (by fun_prop))
      (Eventually.of_forall fun x ↦ ?_)
    rw [Real.norm_of_nonneg (mul_nonneg pi_pos.le (mul_nonneg B_pos.le (clip_nonneg _)))]
    exact projection_clipping _ _ _
  exact integral_mono hl hi fun x ↦ projection_clipping _ _ _

/-- The averaged clipping estimate for any two real chaoses of the same
positive order. The Gaussian comparison is applied before averaging. -/
theorem pair_clip_bound {m b : ℝ} (h : NormalBound m b) (hd : 0 < d)
    (hF : IsRealChaos d F) (hG : IsRealChaos d G) :
    B * (∫ x, clip (√(eval x F ^ 2 + eval x G ^ 2)) ∂gaussianMeasure n) ≤
      m * (B / A) ^ 2 * (∫ x, eval x F ^ 2 + eval x G ^ 2 ∂gaussianMeasure n) + b := by
  have hf : WienerChaos d F := ⟨hF.1,hF.2⟩
  have hg : WienerChaos d G := ⟨hG.1,hG.2⟩
  obtain ⟨i₀,h₀⟩ := mean_projection F G 0
  simp only [add_zero] at i₀ h₀
  obtain ⟨i₁,h₁⟩ := mean_projection F G (π / 2)
  let K := m * (B / A) ^ 2 * gaussE n (F ^ 2 + G ^ 2) + b
  have hh (θ : ℝ) : mean F G θ + mean F G (θ + π / 2) ≤ 2 * K := by
    have he := variance_add F G θ
    unfold K
    rw [← he]
    linarith only [mean_le h hd hf hg θ, mean_le h hd hf hg (θ + π / 2)]
  have hh' := intervalIntegral.integral_mono_on pi_pos.le (i₀.add i₁)
    (intervalIntegrable_const (c := 2 * K)) (fun θ _ ↦ hh θ)
  rw [intervalIntegral.integral_add i₀ i₁, intervalIntegral.integral_const,
    smul_eq_mul, sub_zero] at hh'
  have hu := add_le_add h₀ h₁
  have hfinal : B * (∫ x, clip (√(eval x F ^ 2 + eval x G ^ 2)) ∂stdGaussian n) ≤ K := by
    apply (mul_le_mul_iff_right₀ pi_pos).mp
    linarith only [hu, hh']
  unfold K at hfinal
  rw [gaussE_apply] at hfinal
  simpa only [map_add, map_pow, gaussianMeasure, stdGaussian] using hfinal

end Chaos.AngularClip
