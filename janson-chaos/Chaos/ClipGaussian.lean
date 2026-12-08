import Mathlib

/-!
# An affine upper bound for a clipped Gaussian second moment

The tangent is taken in the variance at scale `20 / 13`. Outside the transition
interval the tangent is affine in the absolute Gaussian. Only a compactly
supported correction needs numerical integration.

Agent-ID: codex-a6e3 · #1251
-/

open Filter MeasureTheory ProbabilityTheory

namespace Chaos.AngularClip

noncomputable section

private def correction (s t : ℝ) :=
  max (1 - 20 / 13 * t) 0 * (1 - 13 / 20 * s ^ 2 * t)

private lemma tangent {s t : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) :
    (s * t) ^ 2 - max (s * t - 1) 0 ^ 2 ≤
      (13 / 20 * s ^ 2 + 20 / 13) * t - 1 + correction s t := by
  unfold correction
  by_cases h : t ≤ 13 / 20
  · rw [max_eq_left (show 0 ≤ 1 - 20 / 13 * t by linarith)]
    linarith only [sq_nonneg (max (s * t - 1) 0)]
  rw [max_eq_right (show 1 - 20 / 13 * t ≤ 0 by linarith), zero_mul, add_zero]
  have hsq := mul_nonneg ht (sq_nonneg (13 / 20 * s - 1))
  by_cases hst : 1 ≤ s * t
  · rw [max_eq_left (sub_nonneg.mpr hst)]
    linarith only [hsq]
  rw [max_eq_right (by linarith : s * t - 1 ≤ 0)]
  have ha : 1 - s * t ≤ 1 - 13 / 20 * s := by nlinarith
  have hb := pow_le_pow_left₀ (by linarith : 0 ≤ 1 - s * t) ha 2
  linarith only [hb, mul_nonneg (by linarith : 0 ≤ t - 13 / 20) (sq_nonneg (1 - 13 / 20 * s))]

private lemma fold_gaussian (g : ℝ → ℝ) :
    (∫ z, g (|z| / √2) ∂gaussianReal 0 1) =
      2 / √Real.pi * ∫ t in Set.Ioi (0 : ℝ), g t * Real.exp (-(t ^ 2)) := by
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
  calc
    _ = (√(2 * Real.pi))⁻¹ *
        ∫ z : ℝ, g |z / √2| * Real.exp (-(|z / √2| ^ 2)) := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun z ↦ ?_)
      simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero, smul_eq_mul,
        abs_div, abs_of_nonneg (Real.sqrt_nonneg _), sq_abs, div_pow, Real.sq_sqrt zero_le_two]
      ring_nf
    _ = _ := by
      rw [Measure.integral_comp_div
          (fun t : ℝ ↦ g |t| * Real.exp (-(|t| ^ 2))) (√2),
        integral_comp_abs (f := fun t : ℝ ↦ g t * Real.exp (-(t ^ 2))),
        abs_of_nonneg (Real.sqrt_nonneg _), smul_eq_mul, Real.sqrt_mul zero_le_two]
      field_simp

private lemma half_mean :
    (∫ z : ℝ, |z| / √2 ∂gaussianReal 0 1) = 1 / √Real.pi := by
  have h := integral_rpow_mul_exp_neg_rpow (p := 2) (q := 1) (by norm_num) (by norm_num)
  rw [show ((1 + 1) / 2 : ℝ) = 1 by norm_num, Real.Gamma_one] at h
  simp only [Real.rpow_one, Real.rpow_two, mul_one] at h
  rw [fold_gaussian (fun t ↦ t), h]
  ring

private def approxExp (t : ℝ) :=
  1 - t ^ 2 + t ^ 4 / 2 - t ^ 6 / 6 + t ^ 8 / 24 - t ^ 10 / 120

private lemma density_error {t : ℝ} (ht : t ∈ Set.Icc (0 : ℝ) (13 / 20)) :
    |Real.exp (-(t ^ 2)) - approxExp t| ≤ 1 / 100000 := by
  have ht2 : |-(t ^ 2)| ≤ (13 / 20 : ℝ) ^ 2 := by
    rw [abs_neg, abs_of_nonneg (sq_nonneg _)]
    exact pow_le_pow_left₀ ht.1 ht.2 2
  have h := Real.exp_bound (ht2.trans (by norm_num)) (by decide : 0 < 6)
  have he : (∑ i ∈ Finset.range 6, (-(t ^ 2)) ^ i / (i.factorial : ℝ)) = approxExp t := by
    norm_num [Finset.sum_range_succ, Nat.factorial, approxExp]
    ring
  rw [he] at h
  refine h.trans ?_
  have h6 := pow_le_pow_left₀ (abs_nonneg _) ht2 6
  norm_num [Nat.factorial] at h6 ⊢
  linarith only [h6]

private def mon (s : ℝ) (n : ℕ) (t : ℝ) :=
  t ^ n - (20 / 13 + 13 / 20 * s ^ 2) * t ^ (n + 1) + s ^ 2 * t ^ (n + 2)

private def area (s : ℝ) (n : ℕ) : ℝ :=
  (13 / 20 : ℝ) ^ (n + 1) / (n + 1) -
    (20 / 13 + 13 / 20 * s ^ 2) * ((13 / 20 : ℝ) ^ (n + 2) / ((n + 1 : ℕ) + 1)) +
    s ^ 2 * ((13 / 20 : ℝ) ^ (n + 3) / ((n + 2 : ℕ) + 1))

private lemma mon_area (s : ℝ) (n : ℕ) :
    (∫ t in (0 : ℝ)..13 / 20, mon s n t) = area s n := by
  unfold mon area
  simp (disch := exact Continuous.intervalIntegrable (by fun_prop) _ _)
    only [intervalIntegral.integral_sub, intervalIntegral.integral_add,
      intervalIntegral.integral_const_mul, integral_pow, zero_pow (Nat.succ_ne_zero _), sub_zero]

private def envelope (s t : ℝ) :=
  mon s 0 t - mon s 2 t + mon s 4 t / 2 - mon s 6 t / 6 +
    mon s 8 t / 24 - mon s 10 t / 120 + (1 + 169 / 400 * s ^ 2) / 100000

private lemma envelope_bound (s : ℝ) {t : ℝ} (ht : t ∈ Set.Icc (0 : ℝ) (13 / 20)) :
    correction s t * Real.exp (-(t ^ 2)) ≤ envelope s t := by
  have ht0 := ht.1
  have ht1 := ht.2
  have hc : |correction s t| ≤ 1 + 169 / 400 * s ^ 2 := by
    unfold correction
    rw [abs_mul, abs_of_nonneg (le_max_right _ _)]
    refine (mul_le_of_le_one_left (abs_nonneg _) (max_le (by linarith) zero_le_one)).trans ?_
    have h := mul_le_mul_of_nonneg_left ht1 (sq_nonneg s)
    rw [abs_le]
    constructor <;> nlinarith
  have he := (le_abs_self (correction s t * (Real.exp (-(t ^ 2)) - approxExp t))).trans
    ((abs_mul _ _).le.trans (mul_le_mul hc (density_error ht) (abs_nonneg _) (by positivity)))
  have hid : envelope s t =
      correction s t * approxExp t + (1 + 169 / 400 * s ^ 2) / 100000 := by
    unfold envelope mon correction approxExp
    rw [max_eq_left (by linarith : 0 ≤ 1 - 20 / 13 * t)]
    ring
  rw [hid]
  linarith only [he]

private lemma correction_bound (s : ℝ) :
    (∫ z, correction s (|z| / √2) ∂gaussianReal 0 1) ≤
      2 / √Real.pi * ∫ t in (0 : ℝ)..13 / 20, envelope s t := by
  rw [fold_gaussian]
  refine mul_le_mul_of_nonneg_left ?_ (by positivity)
  have he : (fun t ↦ correction s t * Real.exp (-(t ^ 2))) =
      (Set.Iic (13 / 20 : ℝ)).indicator (fun t ↦ correction s t * Real.exp (-(t ^ 2))) := by
    ext t
    by_cases ht : t ∈ Set.Iic (13 / 20 : ℝ)
    · rw [Set.indicator_of_mem ht]
    rw [Set.indicator_of_notMem ht]
    have ht' : 13 / 20 < t := not_le.mp ht
    simp [correction, max_eq_right (by linarith : 1 - 20 / 13 * t ≤ 0)]
  rw [he, setIntegral_indicator measurableSet_Iic, Set.Ioi_inter_Iic,
    ← intervalIntegral.integral_of_le (by norm_num : (0 : ℝ) ≤ 13 / 20)]
  refine intervalIntegral.integral_mono_on (by norm_num) ?_ ?_ (fun _ ht ↦ envelope_bound s ht)
  · exact Continuous.intervalIntegrable (by unfold correction; fun_prop) _ _
  · exact Continuous.intervalIntegrable (by unfold envelope mon; fun_prop) _ _

private lemma envelope_area (s : ℝ) :
    (∫ t in (0 : ℝ)..13 / 20, envelope s t) =
      area s 0 - area s 2 + area s 4 / 2 - area s 6 / 6 +
        area s 8 / 24 - area s 10 / 120 + 13 / 20 * ((1 + 169 / 400 * s ^ 2) / 100000) := by
  unfold envelope
  simp (disch := exact Continuous.intervalIntegrable (by first | exact continuous_const | unfold mon; fun_prop) _ _)
    only [intervalIntegral.integral_sub, intervalIntegral.integral_add, intervalIntegral.integral_div,
      intervalIntegral.integral_const, mon_area, sub_zero, smul_eq_mul]
  ring

private lemma scalar_bound (s : ℝ) :
    (13 / 20 * s ^ 2 + 20 / 13) * (1 / √Real.pi) - 1 +
      2 / √Real.pi * (∫ t in (0 : ℝ)..13 / 20, envelope s t) ≤
      32102 / 100000 * s ^ 2 + 211 / 1000 := by
  rw [envelope_area]
  have hp : (177245 / 100000 : ℝ) ≤ √Real.pi := by
    rw [Real.le_sqrt (by norm_num) Real.pi_pos.le]
    linarith [Real.pi_gt_d6]
  have hp' := mul_le_mul_of_nonneg_right hp (sq_nonneg s)
  unfold area
  norm_num
  field_simp
  linarith only [hp, hp', sq_nonneg s]

/-- A global affine envelope in the input variance, for the squared clip at one. -/
theorem gaussian_clip_le {s : ℝ} (hs : 0 ≤ s) :
    (∫ z : ℝ, ((s * |z| / √2) ^ 2 - max (s * |z| / √2 - 1) 0 ^ 2) ∂gaussianReal 0 1) ≤
      32102 / 100000 * s ^ 2 + 211 / 1000 := by
  have hi : Integrable (fun z : ℝ ↦ |z| / √2) (gaussianReal 0 1) :=
    ((memLp_id_gaussianReal (μ := 0) (v := 1) 1).integrable (by norm_num)).abs.div_const _
  have hc : Integrable (fun z ↦ correction s (|z| / √2)) (gaussianReal 0 1) := by
    refine ((integrable_const (1 : ℝ)).sub' (hi.const_mul (13 / 20 * s ^ 2))).abs.mono'
      (by unfold correction; fun_prop) (Eventually.of_forall fun z ↦ ?_)
    rw [Real.norm_eq_abs, correction, abs_mul, abs_of_nonneg (le_max_right _ (0 : ℝ))]
    exact mul_le_of_le_one_left (abs_nonneg _) (max_le
      (sub_le_self _ (by positivity)) zero_le_one)
  have ht := (hi.const_mul (13 / 20 * s ^ 2 + 20 / 13)).sub' (integrable_const (1 : ℝ))
  by_cases hf : Integrable (fun z : ℝ ↦ (s * |z| / √2) ^ 2 -
      max (s * |z| / √2 - 1) 0 ^ 2) (gaussianReal 0 1)
  · refine (integral_mono hf (ht.fun_add hc) (fun z ↦ ?_)).trans ?_
    · simp only [mul_div_assoc]
      exact tangent hs (by positivity : 0 ≤ |z| / √2)
    rw [integral_add ht hc, integral_sub (hi.const_mul _) (integrable_const _),
      integral_const_mul, half_mean, integral_const, probReal_univ, one_smul]
    exact (add_le_add_right (correction_bound s) _).trans (scalar_bound s)
  rw [integral_undef hf]
  positivity

end

end Chaos.AngularClip
