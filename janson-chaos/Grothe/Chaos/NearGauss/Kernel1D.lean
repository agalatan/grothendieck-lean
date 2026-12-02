import Grothe.Chaos.Core.Gaussian
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Shared 1D Gaussian–Stein potential and degree-generic compact-`z` scale mixture

This module factors out the degree-independent 1D real analysis shared by the near-Gaussian
Stein resolvents for `Third/` (`p = 6`), `Fourth/` (`p = 8`), and `Fifth/` (`p = 10`):

1. **Gaussian absolute-moment constant `cGauss = √(2 / π)`** and exact half-line Gaussian
   integrals (`integral_exp_half_Ioi`, `tendsto_integral_exp_half`).
2. **Normal Stein potential `steinPhi` for `|x| - √(2 / π)`** (`hasDerivAt_steinPhi`,
   `steinPhi_neg`, `steinPhi'_even`): solves `ϕ'(x) - x ϕ(x) = |x| - cGauss` without improper
   integrals.
3. **Degree-generic compact-`z` Gaussian scale mixture `steinPhi'EpsPow p ε x`** (`θ = z^p`,
   `p ≥ 1`): proves evenness, continuity, exact `x = 0` value, uniform bound
   `|steinPhi'EpsPow p ε x| ≤ cGauss`, and pointwise convergence
   `steinPhi'EpsPow p ε_N x → steinPhi' x` as `ε_N → 0⁺` for every positive exponent `p`
   (`p = 6` for `d = 3`, `p = 8` for `d = 4`, `p = 10` for `d = 5`).
4. **Elementary `HasDerivAt` / square-root power helpers** (`sqrt_pows`, `le_of_sq_le_sq_of_nonneg`)
   and the exact 1D Gaussian-mixture Ornstein–Uhlenbeck PDE identity.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset Filter MeasureTheory ProbabilityTheory Real Set
open scoped Topology NNReal

namespace Grothe.Chaos.NearGauss

noncomputable section

/-! ### Section 1: Elementary helpers and `cGauss = √(2 / π)` -/

lemma integrable_pow_mul_exp (k : ℕ) :
    Integrable (fun r : ℝ ↦ r ^ k * Real.exp (-r ^ 2 / 2)) := by
  have hiff : Integrable (fun t : ℝ ↦ t ^ k) (gaussianReal 0 1) ↔
      Integrable (fun t : ℝ ↦ gaussianPDFReal 0 1 t * t ^ k) := by
    rw [gaussianReal_of_var_ne_zero 0 (by norm_num : (1 : ℝ≥0) ≠ 0)]
    rw [integrable_withDensity_iff (measurable_gaussianPDF 0 1)
      (Filter.Eventually.of_forall fun x ↦ gaussianPDF_lt_top (μ := 0) (v := 1) (x := x))]
    simp only [toReal_gaussianPDF, mul_comm]
  have h := hiff.mp (Core.integrable_pow_gaussian k)
  refine (h.const_mul (Real.sqrt (2 * Real.pi))).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
  have : Real.sqrt (2 * Real.pi) ≠ 0 := by positivity
  field_simp

lemma le_of_sq_le_sq_of_nonneg {a b : ℝ} (hb : 0 ≤ b) (h : a ^ 2 ≤ b ^ 2) : a ≤ b := by
  nlinarith [sq_nonneg (b + a)]

lemma sqrt_pows {a : ℝ} (ha : 0 ≤ a) :
    √a ^ 2 = a ∧ √a ^ 3 = a * √a ∧ √a ^ 4 = a ^ 2 ∧ √a ^ 5 = a ^ 2 * √a ∧
    √a ^ 6 = a ^ 3 ∧ √a ^ 7 = a ^ 3 * √a ∧ √a ^ 8 = a ^ 4 := by
  have h2 : √a ^ 2 = a := Real.sq_sqrt ha
  refine ⟨h2, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · calc √a ^ 3 = √a ^ 2 * √a := by ring
      _ = a * √a := by rw [h2]
  · calc √a ^ 4 = (√a ^ 2) ^ 2 := by ring
      _ = a ^ 2 := by rw [h2]
  · calc √a ^ 5 = (√a ^ 2) ^ 2 * √a := by ring
      _ = a ^ 2 * √a := by rw [h2]
  · calc √a ^ 6 = (√a ^ 2) ^ 3 := by ring
      _ = a ^ 3 := by rw [h2]
  · calc √a ^ 7 = (√a ^ 2) ^ 3 * √a := by ring
      _ = a ^ 3 * √a := by rw [h2]
  · calc √a ^ 8 = (√a ^ 2) ^ 4 := by ring
      _ = a ^ 4 := by rw [h2]

/-- Gaussian absolute-moment constant `c = √(2 / π) = E|N(0, 1)|`. -/
def cGauss : ℝ := √(2 / Real.pi)

lemma cGauss_pos : 0 < cGauss := by unfold cGauss; positivity

lemma cGauss_sq : cGauss ^ 2 = 2 / Real.pi :=
  Real.sq_sqrt (by positivity)

/-! ### Section 2: Normal Stein potential `steinPhi` for `|x| - cGauss` -/

/-- Normal Stein solution `ϕ(x) = exp(x²/2) ∫₀ˣ (|t| - c) exp(-t²/2) dt` solving
`ϕ'(x) - x ϕ(x) = |x| - c` without improper integrals. -/
def steinPhi (x : ℝ) : ℝ :=
  Real.exp (x ^ 2 / 2) * ∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2)

/-- Derivative `ϕ'(x) = x ϕ(x) + |x| - c`. -/
def steinPhi' (x : ℝ) : ℝ :=
  x * steinPhi x + |x| - cGauss

lemma steinPhi_zero : steinPhi 0 = 0 := by simp [steinPhi]
lemma steinPhi'_zero : steinPhi' 0 = -cGauss := by simp [steinPhi', steinPhi_zero]

lemma steinPhi_neg (x : ℝ) : steinPhi (-x) = -steinPhi x := by
  unfold steinPhi
  rw [neg_sq]
  have hcomp := intervalIntegral.integral_comp_neg (a := 0) (b := x)
    (fun t : ℝ ↦ (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
  simp only [neg_zero, abs_neg, neg_sq] at hcomp
  rw [intervalIntegral.integral_symm (-x) 0, ← hcomp]
  ring

lemma steinPhi'_even (x : ℝ) : steinPhi' (-x) = steinPhi' x := by
  unfold steinPhi'; rw [steinPhi_neg, abs_neg]; ring

lemma hasDerivAt_steinPhi (x : ℝ) : HasDerivAt steinPhi (steinPhi' x) x := by
  have hcont : Continuous (fun t : ℝ ↦ (|t| - cGauss) * Real.exp (-t ^ 2 / 2)) := by fun_prop
  have hint_d : HasDerivAt (fun y ↦ ∫ t in (0 : ℝ)..y, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
      ((|x| - cGauss) * Real.exp (-x ^ 2 / 2)) x :=
    intervalIntegral.integral_hasDerivAt_right (hcont.intervalIntegrable 0 x)
      (hcont.stronglyMeasurableAtFilter volume (nhds x)) hcont.continuousAt
  have hexp_d : HasDerivAt (fun y : ℝ ↦ Real.exp (y ^ 2 / 2))
      (Real.exp (x ^ 2 / 2) * x) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ y ^ 2 / 2) x x := by
      simpa using (hasDerivAt_pow 2 x).div_const 2
    exact hq.exp
  refine (hexp_d.mul hint_d).congr_deriv ?_
  have hcancel : Real.exp (x ^ 2 / 2) * Real.exp (-x ^ 2 / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  unfold steinPhi' steinPhi
  calc Real.exp (x ^ 2 / 2) * x
        * (∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
        + Real.exp (x ^ 2 / 2) * ((|x| - cGauss) * Real.exp (-x ^ 2 / 2))
      = x * (Real.exp (x ^ 2 / 2)
          * ∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
        + (|x| - cGauss) * (Real.exp (x ^ 2 / 2) * Real.exp (-x ^ 2 / 2)) := by ring
    _ = x * (Real.exp (x ^ 2 / 2)
          * ∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
        + |x| - cGauss := by rw [hcancel]; ring

/-- Half-line Gaussian integral `∫₀^∞ exp(-t²/2) dt = 1 / cGauss`. -/
lemma integral_exp_half_Ioi :
    ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) = 1 / cGauss := by
  have hint : Integrable (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp 0
  have hfull : ∫ t : ℝ, Real.exp (-t ^ 2 / 2) = √(2 * Real.pi) := by
    have hg := integral_gaussian (1 / 2 : ℝ)
    have hcongr : (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
        = fun t : ℝ ↦ Real.exp (-(1 / 2 : ℝ) * t ^ 2) := by ext t; ring_nf
    rw [hcongr, hg]
    congr 1; ring
  have heven : ∫ t in Iic (0 : ℝ), Real.exp (-t ^ 2 / 2)
      = ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) := by
    have h := integral_comp_neg_Ioi 0 (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
    simp only [neg_zero, neg_sq] at h
    exact h.symm
  have hadd := intervalIntegral.integral_Iic_add_Ioi (b := 0) hint.integrableOn hint.integrableOn
  rw [heven, hfull] at hadd
  have hval : ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) = √(2 * Real.pi) / 2 := by linarith
  rw [hval]
  unfold cGauss
  rw [Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 2), Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2)]
  have hpi : √Real.pi ≠ 0 := (Real.sqrt_pos.2 Real.pi_pos).ne'
  have h2 : (√2 : ℝ) ≠ 0 := by positivity
  field_simp [hpi, h2]
  rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

lemma tendsto_integral_exp_half :
    Tendsto (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
      atTop (nhds (1 / cGauss)) := by
  rw [← integral_exp_half_Ioi]
  have hint : Integrable (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp 0
  have hint1 : Integrable (fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp 1
  have htail_eq : ∀ R : ℝ, 1 ≤ R →
      ∫ t in Ioi R, t * Real.exp (-t ^ 2 / 2) = Real.exp (-R ^ 2 / 2) := fun R _ ↦ by
    have h := integral_Ioi_of_hasDerivAt_of_tendsto (a := R)
      (f := fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2))
      (f' := fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)) (m := 0)
      ((by fun_prop : Continuous fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2)).continuousWithinAt)
      (fun t _ ↦ by
        have hq : HasDerivAt (fun u : ℝ ↦ -u ^ 2 / 2) (-t) t :=
          (((hasDerivAt_pow 2 t).neg).div_const 2).congr_deriv (by push_cast; ring)
        exact (hq.exp.neg).congr_deriv (by ring))
      hint1.integrableOn
      (by
        have h1 : Tendsto (fun t : ℝ ↦ t ^ 2 / 2) atTop atTop :=
          (tendsto_pow_atTop two_ne_zero).atTop_div_const (by norm_num)
        have h2 : Tendsto (fun u : ℝ ↦ -Real.exp (-u)) atTop (nhds 0) := by
          simpa using Real.tendsto_exp_neg_atTop_nhds_zero.neg
        exact (h2.comp h1).congr fun t ↦ by simp [Function.comp, neg_div])
    linarith only [h]
  have hdiff_le : ∀ᶠ R : ℝ in atTop,
      ‖(∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
        - ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2)‖ ≤ Real.exp (-R ^ 2 / 2) := by
    filter_upwards [Filter.Ici_mem_atTop (1 : ℝ)] with R hR1
    have hR0 : 0 ≤ R := by linarith [Set.mem_Ici.1 hR1]
    rw [intervalIntegral.integral_of_le hR0,
      ← Ioc_union_Ioi_eq_Ioi hR0,
      setIntegral_union (Set.disjoint_left.2 fun x hx hx' ↦ (hx.2.trans_lt hx').false)
        measurableSet_Ioi hint.integrableOn hint.integrableOn]
    have hsub : (∫ t in Ioc 0 R, Real.exp (-t ^ 2 / 2))
        - ((∫ t in Ioc 0 R, Real.exp (-t ^ 2 / 2)) + ∫ t in Ioi R, Real.exp (-t ^ 2 / 2))
        = -∫ t in Ioi R, Real.exp (-t ^ 2 / 2) := by ring
    rw [hsub, norm_neg, Real.norm_eq_abs,
      abs_of_nonneg (setIntegral_nonneg measurableSet_Ioi fun _ _ ↦ (Real.exp_pos _).le)]
    calc ∫ t in Ioi R, Real.exp (-t ^ 2 / 2)
        ≤ ∫ t in Ioi R, t * Real.exp (-t ^ 2 / 2) := by
          refine setIntegral_mono_on hint.integrableOn hint1.integrableOn measurableSet_Ioi
            fun t ht ↦ ?_
          have ht1 : 1 ≤ t := (Set.mem_Ici.1 hR1).trans (Set.mem_Ioi.1 ht).le
          nlinarith [Real.exp_pos (-t ^ 2 / 2)]
      _ = Real.exp (-R ^ 2 / 2) := htail_eq R hR1
  have htend0 : Tendsto (fun R : ℝ ↦ Real.exp (-R ^ 2 / 2)) atTop (nhds 0) := by
    have h1 : Tendsto (fun R : ℝ ↦ R ^ 2 / 2) atTop atTop :=
      (tendsto_pow_atTop two_ne_zero).atTop_div_const (by norm_num)
    exact (Real.tendsto_exp_neg_atTop_nhds_zero.comp h1).congr fun R ↦ by
      simp [Function.comp, neg_div]
  rw [tendsto_iff_norm_sub_tendsto_zero]
  exact squeeze_zero' (Eventually.of_forall fun _ ↦ norm_nonneg _) hdiff_le htend0

/-! ### Section 3: Degree-generic compact-`z` Gaussian scale mixture (`θ = z^p`) -/

/-- Compact-`z` Gaussian scale mixture approximating `steinPhi' x` under substitution `θ = z^p`
(`p = 6` for `d = 3`, `p = 8` for `d = 4`, `p = 10` for `d = 5`). -/
def steinPhi'EpsPow (p : ℕ) (ε x : ℝ) : ℝ :=
  -(cGauss / 2) * ∫ z in ε..(1 - ε),
    ((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
      * Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p)))

lemma steinPhi'EpsPow_even (p : ℕ) (ε x : ℝ) :
    steinPhi'EpsPow p ε (-x) = steinPhi'EpsPow p ε x := by
  unfold steinPhi'EpsPow; simp

lemma continuous_steinPhi'EpsPow {p : ℕ} (hp : p ≠ 0) {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) :
    Continuous (steinPhi'EpsPow p ε) := by
  have hab : ε ≤ 1 - ε := by linarith
  let zc (z : ℝ) : ℝ := max ε (min (1 - ε) z)
  have hzc_pos : ∀ z : ℝ, 0 < 1 - (zc z) ^ p := fun z ↦ by
    have hlo : 0 ≤ zc z := le_trans hε0.le (le_max_left _ _)
    have hhi : zc z ≤ 1 - ε := max_le hab (min_le_left _ _)
    exact sub_pos.2 (pow_lt_one₀ hlo (by linarith) hp)
  have hcongr : steinPhi'EpsPow p ε = fun x : ℝ ↦ -(cGauss / 2) * ∫ z in ε..(1 - ε),
      ((p : ℝ) * (zc z) ^ (p - 1) / √(1 - (zc z) ^ p))
        * Real.exp (-((zc z) ^ p * x ^ 2) / (2 * (1 - (zc z) ^ p))) := by
    ext x; unfold steinPhi'EpsPow; congr 1
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hzc_eq : zc z = z := by
      dsimp only [zc]; rw [min_eq_right hz.2, max_eq_right hz.1]
    rw [hzc_eq]
  rw [hcongr]
  refine continuous_const.mul ?_
  refine intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun (x : ℝ) (z : ℝ) ↦ ((p : ℝ) * (zc z) ^ (p - 1) / √(1 - (zc z) ^ p))
      * Real.exp (-((zc z) ^ p * x ^ 2) / (2 * (1 - (zc z) ^ p)))) ?_ ε (1 - ε)
  have hzc_cont : Continuous (fun q : ℝ × ℝ ↦ zc q.2) := by
    dsimp only [zc]; fun_prop
  refine Continuous.mul ?_ ?_
  · refine Continuous.div (by fun_prop) (Continuous.sqrt (by fun_prop)) fun q ↦
      (Real.sqrt_pos.2 (hzc_pos q.2)).ne'
  · refine Real.continuous_exp.comp (Continuous.div (by fun_prop) (by fun_prop) fun q ↦
      mul_ne_zero two_ne_zero (hzc_pos q.2).ne')

lemma hasDerivAt_sqrt_one_sub_pow {p : ℕ} (hp : p ≠ 0) {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) :
    HasDerivAt (fun u : ℝ ↦ √(1 - u ^ p)) (-((p : ℝ) * z ^ (p - 1)) / (2 * √(1 - z ^ p))) z := by
  have hpos : 0 < 1 - z ^ p := sub_pos.2 (pow_lt_one₀ hz0 hz1 hp)
  have hd1 : HasDerivAt (fun u : ℝ ↦ 1 - u ^ p) (-((p : ℝ) * z ^ (p - 1))) z :=
    ((hasDerivAt_const z (1 : ℝ)).sub (hasDerivAt_pow p z)).congr_deriv (by ring)
  exact (hd1.sqrt hpos.ne').congr_deriv (by ring)

lemma steinPhi'EpsPow_zero_val {p : ℕ} (hp : p ≠ 0) {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) :
    steinPhi'EpsPow p ε 0 = cGauss * (√(1 - (1 - ε) ^ p) - √(1 - ε ^ p)) := by
  unfold steinPhi'EpsPow
  simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one]
  have hab : ε ≤ 1 - ε := by linarith
  have hftc : ∫ z in ε..(1 - ε), (p : ℝ) * z ^ (p - 1) / √(1 - z ^ p)
      = (-2 * √(1 - (1 - ε) ^ p)) - (-2 * √(1 - ε ^ p)) := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun z : ℝ ↦ -2 * √(1 - z ^ p)) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      exact ((hasDerivAt_sqrt_one_sub_pow hp (by linarith [hz.1])
        (by linarith [hz.2])).const_mul (-2)).congr_deriv (by ring)
    · refine (ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop))
        fun z hz ↦ ?_).intervalIntegrable_of_Icc hab
      exact (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) hp))).ne'
  rw [hftc]; ring

lemma abs_steinPhi'EpsPow_le {p : ℕ} (hp : p ≠ 0) {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2)
    (x : ℝ) :
    |steinPhi'EpsPow p ε x| ≤ cGauss := by
  have hab : ε ≤ 1 - ε := by linarith
  have hcont_x : ContinuousOn
      (fun z : ℝ ↦ ((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
        * Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p))))
      (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul ?_ ?_
    · refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
      exact (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) hp))).ne'
    · refine ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦ ?_)
      exact mul_ne_zero two_ne_zero
        (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) hp)).ne'
  have hcont_0 : ContinuousOn (fun z : ℝ ↦ (p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
      (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    exact (Real.sqrt_pos.2 (sub_pos.2
      (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) hp))).ne'
  have hint_nn : 0 ≤ ∫ z in ε..(1 - ε),
      ((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
        * Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p))) := by
    rw [intervalIntegral.integral_of_le hab]
    refine setIntegral_nonneg measurableSet_Ioc fun z hz ↦ ?_
    have hz0 : 0 ≤ z := by linarith [hz.1]
    positivity
  have hint_le : ∫ z in ε..(1 - ε),
      ((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
        * Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p)))
      ≤ ∫ z in ε..(1 - ε), (p : ℝ) * z ^ (p - 1) / √(1 - z ^ p) := by
    refine intervalIntegral.integral_mono_on hab (hcont_x.intervalIntegrable_of_Icc hab)
      (hcont_0.intervalIntegrable_of_Icc hab) fun z hz ↦ ?_
    have hz0 : 0 ≤ z := by linarith [hz.1]
    have hz1 : z < 1 := by linarith [hz.2]
    have h1z : 0 < 1 - z ^ p := sub_pos.2 (pow_lt_one₀ hz0 hz1 hp)
    have hexp_le : Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 p) (sq_nonneg x))) (by positivity))
    exact mul_le_of_le_one_right (by positivity) hexp_le
  have hval0 := steinPhi'EpsPow_zero_val hp hε0 hε1
  unfold steinPhi'EpsPow at hval0 ⊢
  simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one] at hval0
  have hc_nn : 0 ≤ cGauss := cGauss_pos.le
  have hnonpos : -(cGauss / 2) * ∫ z in ε..(1 - ε),
      ((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
        * Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p))) ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg (by linarith) hint_nn
  rw [abs_of_nonpos hnonpos]
  have hge : -(cGauss / 2) * ∫ z in ε..(1 - ε), (p : ℝ) * z ^ (p - 1) / √(1 - z ^ p)
      ≤ -(cGauss / 2) * ∫ z in ε..(1 - ε),
          ((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
            * Real.exp (-(z ^ p * x ^ 2) / (2 * (1 - z ^ p))) := by
    nlinarith only [hc_nn, hint_le]
  rw [hval0] at hge
  have hsq1 : 0 ≤ √(1 - (1 - ε) ^ p) := Real.sqrt_nonneg _
  have hsq2 : √(1 - ε ^ p) ≤ 1 :=
    Real.sqrt_le_one.2 (by nlinarith [pow_pos hε0 p])
  nlinarith only [hc_nn, hge, hsq1, hsq2]

/-- Pointwise convergence `steinPhi'EpsPow p (ε N) x → steinPhi' x` for any sequence `ε N ∈ (0, 1/2)`
tending to `0`. -/
theorem tendsto_steinPhi'EpsPow {p : ℕ} (hp : p ≠ 0) {ε : ℕ → ℝ}
    (hε_pos : ∀ N, 0 < ε N) (hε_lt : ∀ N, ε N < 1 / 2)
    (hε_tend : Tendsto ε atTop (nhds 0)) (x : ℝ) :
    Tendsto (fun N : ℕ ↦ steinPhi'EpsPow p (ε N) x) atTop (nhds (steinPhi' x)) := by
  suffices hpos_case : ∀ y : ℝ, 0 < y →
      Tendsto (fun N : ℕ ↦ steinPhi'EpsPow p (ε N) y) atTop (nhds (steinPhi' y)) by
    rcases lt_trichotomy 0 x with hx | rfl | hx
    · exact hpos_case x hx
    · have h0 : (fun N : ℕ ↦ steinPhi'EpsPow p (ε N) 0)
          = fun N : ℕ ↦ cGauss * (√(1 - (1 - ε N) ^ p) - √(1 - (ε N) ^ p)) :=
        funext fun N ↦ steinPhi'EpsPow_zero_val hp (hε_pos N) (hε_lt N)
      rw [h0, steinPhi'_zero]
      have ht1 : Tendsto (fun N : ℕ ↦ √(1 - (1 - ε N) ^ p)) atTop (nhds 0) := by
        have hc : Continuous (fun u : ℝ ↦ √(1 - (1 - u) ^ p)) := by fun_prop
        simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
      have ht2 : Tendsto (fun N : ℕ ↦ √(1 - (ε N) ^ p)) atTop (nhds 1) := by
        have hc : Continuous (fun u : ℝ ↦ √(1 - u ^ p)) := by fun_prop
        have h0p : (0 : ℝ) ^ p = 0 := zero_pow hp
        simpa [Function.comp_def, h0p] using (hc.tendsto 0).comp hε_tend
      simpa using (ht1.sub ht2).const_mul cGauss
    · have hneg := hpos_case (-x) (neg_pos.2 hx)
      simpa only [steinPhi'EpsPow_even, steinPhi'_even] using hneg
  intro y hy
  let Fy (z : ℝ) : ℝ :=
    cGauss * √(1 - z ^ p) * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p)))
      + cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - z ^ p)), Real.exp (-t ^ 2 / 2)
  have hFy_deriv : ∀ z : ℝ, 0 < z → z < 1 →
      HasDerivAt Fy (-(cGauss / 2) * (((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
        * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p))))) z := by
    intro z hz0 hz1
    have h1z : 0 < 1 - z ^ p := sub_pos.2 (pow_lt_one₀ hz0.le hz1 hp)
    have hsq_pos : 0 < √(1 - z ^ p) := Real.sqrt_pos.2 h1z
    have hds : HasDerivAt (fun u : ℝ ↦ √(1 - u ^ p))
        (-((p : ℝ) * z ^ (p - 1)) / (2 * √(1 - z ^ p))) z :=
      hasDerivAt_sqrt_one_sub_pow hp hz0.le hz1
    have hquot : HasDerivAt (fun u : ℝ ↦ -(u ^ p * y ^ 2) / (2 * (1 - u ^ p)))
        (-((p : ℝ) * z ^ (p - 1) * y ^ 2) / (2 * (1 - z ^ p) ^ 2)) z := by
      have hn : HasDerivAt (fun u : ℝ ↦ -(u ^ p * y ^ 2))
          (-((p : ℝ) * z ^ (p - 1) * y ^ 2)) z :=
        (((hasDerivAt_pow p z).mul_const (y ^ 2)).neg).congr_deriv (by ring)
      have hd : HasDerivAt (fun u : ℝ ↦ 2 * (1 - u ^ p))
          (-(2 * (p : ℝ) * z ^ (p - 1))) z :=
        (((hasDerivAt_const z (1 : ℝ)).sub (hasDerivAt_pow p z)).const_mul 2).congr_deriv
          (by ring)
      exact (hn.div hd (by positivity)).congr_deriv (by field_simp [h1z.ne']; ring)
    have hterm1 : HasDerivAt
        (fun u : ℝ ↦ cGauss * √(1 - u ^ p) * Real.exp (-(u ^ p * y ^ 2) / (2 * (1 - u ^ p))))
        ((cGauss * (-((p : ℝ) * z ^ (p - 1)) / (2 * √(1 - z ^ p)))
          + cGauss * √(1 - z ^ p)
              * (-((p : ℝ) * z ^ (p - 1) * y ^ 2) / (2 * (1 - z ^ p) ^ 2)))
            * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p)))) z :=
      ((hds.const_mul cGauss).mul hquot.exp).congr_deriv (by ring)
    have hupper : HasDerivAt (fun u : ℝ ↦ y / √(1 - u ^ p))
        ((p : ℝ) * z ^ (p - 1) * y / (2 * (1 - z ^ p) * √(1 - z ^ p))) z := by
      refine ((hasDerivAt_const z y).div hds hsq_pos.ne').congr_deriv ?_
      have hsq2 : √(1 - z ^ p) ^ 2 = 1 - z ^ p := Real.sq_sqrt h1z.le
      field_simp [hsq_pos.ne', h1z.ne']
      rw [hsq2]; ring
    have hcont_g : Continuous (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by fun_prop
    have hint_g : HasDerivAt (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
        (Real.exp (-(y / √(1 - z ^ p)) ^ 2 / 2)) (y / √(1 - z ^ p)) :=
      intervalIntegral.integral_hasDerivAt_right (hcont_g.intervalIntegrable _ _)
        (hcont_g.stronglyMeasurableAtFilter volume _) hcont_g.continuousAt
    have hterm2 := (hint_g.comp z hupper).const_mul (cGauss * y * Real.exp (y ^ 2 / 2))
    refine (hterm1.add hterm2).congr_deriv ?_
    have hexp_split : Real.exp (y ^ 2 / 2) * Real.exp (-(y / √(1 - z ^ p)) ^ 2 / 2)
        = Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p))) := by
      rw [← Real.exp_add, div_pow, Real.sq_sqrt h1z.le]
      congr 1; field_simp [h1z.ne']; ring
    have hs2 : √(1 - z ^ p) ^ 2 = 1 - z ^ p := Real.sq_sqrt h1z.le
    calc (cGauss * (-((p : ℝ) * z ^ (p - 1)) / (2 * √(1 - z ^ p)))
            + cGauss * √(1 - z ^ p)
                * (-((p : ℝ) * z ^ (p - 1) * y ^ 2) / (2 * (1 - z ^ p) ^ 2)))
          * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p)))
          + cGauss * y * Real.exp (y ^ 2 / 2)
            * (Real.exp (-(y / √(1 - z ^ p)) ^ 2 / 2)
              * ((p : ℝ) * z ^ (p - 1) * y / (2 * (1 - z ^ p) * √(1 - z ^ p))))
        = (cGauss * (-((p : ℝ) * z ^ (p - 1)) / (2 * √(1 - z ^ p)))
            + cGauss * √(1 - z ^ p)
                * (-((p : ℝ) * z ^ (p - 1) * y ^ 2) / (2 * (1 - z ^ p) ^ 2))
            + cGauss * y * ((p : ℝ) * z ^ (p - 1) * y / (2 * (1 - z ^ p) * √(1 - z ^ p))))
          * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p))) := by
          have hex : cGauss * y * Real.exp (y ^ 2 / 2)
                * (Real.exp (-(y / √(1 - z ^ p)) ^ 2 / 2)
                  * ((p : ℝ) * z ^ (p - 1) * y / (2 * (1 - z ^ p) * √(1 - z ^ p))))
              = cGauss * y * ((p : ℝ) * z ^ (p - 1) * y / (2 * (1 - z ^ p) * √(1 - z ^ p)))
                * (Real.exp (y ^ 2 / 2) * Real.exp (-(y / √(1 - z ^ p)) ^ 2 / 2)) := by ring
          rw [hex, hexp_split]; ring
      _ = -(cGauss / 2) * (((p : ℝ) * z ^ (p - 1) / √(1 - z ^ p))
            * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p)))) := by
          field_simp [hsq_pos.ne', h1z.ne']
          ring_nf
          rw [hs2]
          ring
  have hval_N : ∀ N : ℕ, steinPhi'EpsPow p (ε N) y = Fy (1 - ε N) - Fy (ε N) := fun N ↦ by
    have hab : ε N ≤ 1 - ε N := by linarith [hε_lt N]
    unfold steinPhi'EpsPow
    rw [← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt (f := Fy) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      exact hFy_deriv z (lt_of_lt_of_le (hε_pos N) hz.1) (by linarith [hε_pos N, hz.2])
    · refine (continuousOn_const.mul (ContinuousOn.mul ?_ ?_)).intervalIntegrable_of_Icc hab
      · refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
        exact (Real.sqrt_pos.2 (sub_pos.2
          (pow_lt_one₀ (by linarith [hε_pos N, hz.1])
            (by linarith [hε_pos N, hz.2]) hp))).ne'
      · refine ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦ ?_)
        exact mul_ne_zero two_ne_zero
          (sub_pos.2 (pow_lt_one₀ (by linarith [hε_pos N, hz.1])
            (by linarith [hε_pos N, hz.2]) hp)).ne'
  simp_rw [hval_N]
  have hs_tend0 : Tendsto (fun N : ℕ ↦ √(1 - (1 - ε N) ^ p)) atTop (nhds 0) := by
    have hc : Continuous (fun u : ℝ ↦ √(1 - (1 - u) ^ p)) := by fun_prop
    simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
  have hs_pos : ∀ N : ℕ, 0 < √(1 - (1 - ε N) ^ p) := fun N ↦ by
    have h1 : 0 ≤ 1 - ε N := by linarith [hε_lt N]
    have h2 : 1 - ε N < 1 := by linarith [hε_pos N]
    exact Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ h1 h2 hp))
  have hR_atTop : Tendsto (fun N : ℕ ↦ y / √(1 - (1 - ε N) ^ p)) atTop atTop := by
    have hinv : Tendsto (fun N : ℕ ↦ (√(1 - (1 - ε N) ^ p))⁻¹) atTop atTop :=
      Filter.Tendsto.inv_tendsto_nhdsGT_zero
        (tendsto_nhdsWithin_iff.2 ⟨hs_tend0, Eventually.of_forall fun N ↦ hs_pos N⟩)
    simpa [div_eq_mul_inv, mul_comm] using hinv.const_mul_atTop hy
  have hFy1 : Tendsto (fun N : ℕ ↦ Fy (1 - ε N)) atTop (nhds (y * Real.exp (y ^ 2 / 2))) := by
    have ht1 : Tendsto (fun N : ℕ ↦ cGauss * √(1 - (1 - ε N) ^ p)
        * Real.exp (-((1 - ε N) ^ p * y ^ 2) / (2 * (1 - (1 - ε N) ^ p)))) atTop (nhds 0) := by
      refine squeeze_zero_norm (fun N ↦ ?_) (by simpa using hs_tend0.const_mul cGauss)
      have h1 : 0 ≤ 1 - ε N := by linarith [hε_lt N]
      have h2 : 0 < 1 - (1 - ε N) ^ p := Real.sqrt_pos.1 (hs_pos N)
      have hcG : 0 < cGauss := cGauss_pos
      have hsN : 0 < √(1 - (1 - ε N) ^ p) := hs_pos N
      have hexp_le : Real.exp (-((1 - ε N) ^ p * y ^ 2) / (2 * (1 - (1 - ε N) ^ p))) ≤ 1 :=
        Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
          (neg_nonpos.2 (mul_nonneg (pow_nonneg h1 p) (sq_nonneg y))) (by positivity))
      rw [Real.norm_eq_abs, abs_of_pos (by positivity)]
      exact mul_le_of_le_one_right (mul_nonneg hcG.le hsN.le) hexp_le
    have ht2 : Tendsto (fun N : ℕ ↦ cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - (1 - ε N) ^ p)), Real.exp (-t ^ 2 / 2))
        atTop (nhds (y * Real.exp (y ^ 2 / 2))) := by
      have hcomp := tendsto_integral_exp_half.comp hR_atTop
      have hmul := hcomp.const_mul (cGauss * y * Real.exp (y ^ 2 / 2))
      have hval : cGauss * y * Real.exp (y ^ 2 / 2) * (1 / cGauss)
          = y * Real.exp (y ^ 2 / 2) := by
        field_simp [cGauss_pos.ne']
      rw [hval] at hmul
      simpa [Function.comp_def] using hmul
    simpa [Fy] using ht1.add ht2
  have hFy0 : Tendsto (fun N : ℕ ↦ Fy (ε N)) atTop
      (nhds (cGauss + cGauss * y * Real.exp (y ^ 2 / 2)
        * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2))) := by
    have h0p : (0 : ℝ) ^ p = 0 := zero_pow hp
    have hcont_Fy : ContinuousAt Fy 0 := by
      have hc1 : ContinuousAt (fun z : ℝ ↦
          cGauss * √(1 - z ^ p) * Real.exp (-(z ^ p * y ^ 2) / (2 * (1 - z ^ p)))) 0 := by
        refine ContinuousAt.mul (by fun_prop) (ContinuousAt.rexp ?_)
        exact ContinuousAt.div (by fun_prop) (by fun_prop) (by simp [h0p])
      have hcont_int : Continuous (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2)) :=
        intervalIntegral.continuous_primitive
          (fun a b ↦ (by fun_prop : Continuous fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
            |>.intervalIntegrable a b) 0
      have hc_up : ContinuousAt (fun z : ℝ ↦ y / √(1 - z ^ p)) 0 :=
        ContinuousAt.div continuousAt_const (by fun_prop) (by simp [h0p])
      have hc2 : ContinuousAt (fun z : ℝ ↦ cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - z ^ p)), Real.exp (-t ^ 2 / 2)) 0 :=
        continuousAt_const.mul (hcont_int.continuousAt.comp hc_up)
      exact hc1.add hc2
    have hFy_at0 : Fy 0 = cGauss + cGauss * y * Real.exp (y ^ 2 / 2)
        * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2) := by simp [Fy, h0p]
    rw [← hFy_at0]
    exact hcont_Fy.tendsto.comp hε_tend
  have hid_y : y * Real.exp (y ^ 2 / 2)
      - (cGauss + cGauss * y * Real.exp (y ^ 2 / 2) * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2))
      = steinPhi' y := by
    unfold steinPhi' steinPhi
    rw [abs_of_pos hy]
    have hsplit : ∫ t in (0 : ℝ)..y, (|t| - cGauss) * Real.exp (-t ^ 2 / 2)
        = (∫ t in (0 : ℝ)..y, t * Real.exp (-t ^ 2 / 2))
          - cGauss * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2) := by
      have hcongr : ∀ t ∈ Set.uIcc (0 : ℝ) y,
          (|t| - cGauss) * Real.exp (-t ^ 2 / 2)
            = t * Real.exp (-t ^ 2 / 2) - cGauss * Real.exp (-t ^ 2 / 2) := fun t ht ↦ by
        rw [Set.uIcc_of_le hy.le] at ht
        rw [abs_of_nonneg ht.1]; ring
      rw [intervalIntegral.integral_congr hcongr,
        intervalIntegral.integral_sub
          ((by fun_prop : Continuous fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)).intervalIntegrable 0 y)
          ((by fun_prop : Continuous fun t : ℝ ↦ cGauss * Real.exp (-t ^ 2 / 2))
            |>.intervalIntegrable 0 y),
        intervalIntegral.integral_const_mul]
    have ht_exp : ∫ t in (0 : ℝ)..y, t * Real.exp (-t ^ 2 / 2) = 1 - Real.exp (-y ^ 2 / 2) := by
      have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := y)
        (f := fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2))
        (fun t _ ↦ by
          have hq : HasDerivAt (fun u : ℝ ↦ -u ^ 2 / 2) (-t) t :=
            (((hasDerivAt_pow 2 t).neg).div_const 2).congr_deriv (by push_cast; ring)
          exact (hq.exp.neg).congr_deriv (by ring))
        ((by fun_prop : Continuous fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)).intervalIntegrable 0 y)
      norm_num at h
      linarith only [h]
    have hexp_cancel : Real.exp (y ^ 2 / 2) * Real.exp (-y ^ 2 / 2) = 1 := by
      rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
    rw [hsplit, ht_exp]
    linear_combination y * hexp_cancel
  rw [← hid_y]
  exact hFy1.sub hFy0

lemma abs_steinPhi'_le (x : ℝ) : |steinPhi' x| ≤ cGauss := by
  let ε : ℕ → ℝ := fun N ↦ 1 / ((N : ℝ) + 4)
  have hε_pos : ∀ N, 0 < ε N := fun N ↦ by dsimp only [ε]; positivity
  have hε_lt : ∀ N, ε N < 1 / 2 := fun N ↦ by
    dsimp only [ε]
    rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
    have : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
    linarith
  have hε_tend : Tendsto ε atTop (nhds 0) := by
    have h1 : Tendsto (fun N : ℕ ↦ (N : ℝ) + 4) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    simpa [ε, one_div, Function.comp_def] using tendsto_inv_atTop_zero.comp h1
  exact le_of_tendsto (tendsto_steinPhi'EpsPow (p := 1) one_ne_zero hε_pos hε_lt hε_tend x).abs
    (Eventually.of_forall fun N ↦ abs_steinPhi'EpsPow_le one_ne_zero (hε_pos N) (hε_lt N) x)

lemma abs_steinPhi_le (x : ℝ) : |steinPhi x| ≤ cGauss * (1 + x ^ 2) := by
  have hcont : Continuous steinPhi' :=
    continuous_iff_continuousAt.2 fun t ↦ by
      unfold steinPhi'
      have hc_phi : Continuous steinPhi :=
        continuous_iff_continuousAt.2 fun u ↦ (hasDerivAt_steinPhi u).continuousAt
      exact ((continuous_id.mul hc_phi).add continuous_abs |>.sub continuous_const).continuousAt
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := x)
    (f := steinPhi) (fun t _ ↦ hasDerivAt_steinPhi t) (hcont.intervalIntegrable 0 x)
  rw [steinPhi_zero, sub_zero] at hftc
  rw [← hftc]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const
    (a := 0) (b := x) (f := steinPhi')
    (C := cGauss) fun t _ ↦ by simpa [Real.norm_eq_abs] using abs_steinPhi'_le t
  have h1 : |∫ t in (0 : ℝ)..x, steinPhi' t| ≤ cGauss * |x| := by
    simpa [Real.norm_eq_abs, sub_zero] using hnorm
  have hx_le : |x| ≤ 1 + x ^ 2 := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (x - 1), sq_nonneg (x + 1)]
  exact h1.trans (mul_le_mul_of_nonneg_left hx_le cGauss_pos.le)

end

end Grothe.Chaos.NearGauss
