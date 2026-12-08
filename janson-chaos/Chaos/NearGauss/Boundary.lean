import Mathlib

/-!
# Scalar boundary estimates for the Mehler multipliers

The Taylor and power bounds hold before choosing the cubic or quartic
exponents in the integral. Agent-ID: codex-15dd · #1126
-/

open MeasureTheory Set

namespace Chaos.NearGauss.Boundary

/-- Second-order Taylor bound at `z = 1`: if `f 1 = f' 1 = 0` and `|f'' t| ≤ M` on `[1/2, 1]`,
then `|f z| ≤ M * (1 - z)²` for all `z ∈ [1/2, 1]`. -/
lemma abs_le_sq_one_sub_of_deriv2 {f f' f'' : ℝ → ℝ} {M : ℝ}
    (hM : 0 ≤ M) (hf1 : f 1 = 0) (hf'1 : f' 1 = 0)
    (hd1 : ∀ t ∈ Set.Icc (1 / 2 : ℝ) 1, HasDerivAt f (f' t) t)
    (hd2 : ∀ t ∈ Set.Icc (1 / 2 : ℝ) 1, HasDerivAt f' (f'' t) t)
    (hcont2 : ContinuousOn f'' (Set.Icc (1 / 2 : ℝ) 1))
    (hb2 : ∀ t ∈ Set.Icc (1 / 2 : ℝ) 1, |f'' t| ≤ M)
    {z : ℝ} (hz_lo : 1 / 2 ≤ z) (hz_hi : z ≤ 1) :
    |f z| ≤ M * (1 - z) ^ 2 := by
  have hf'_le : ∀ y ∈ Set.Icc z 1, |f' y| ≤ M * (1 - z) := fun y hy ↦ by
    have hy_sub : Set.Icc y 1 ⊆ Set.Icc (1 / 2 : ℝ) 1 :=
      fun t ht ↦ ⟨hz_lo.trans (hy.1.trans ht.1), ht.2⟩
    have hftc' := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := y) (b := 1) (f := f')
      (fun t ht ↦ by rw [Set.uIcc_of_le hy.2] at ht; exact hd2 t (hy_sub ht))
      ((hcont2.mono hy_sub).intervalIntegrable_of_Icc hy.2)
    rw [hf'1, zero_sub] at hftc'
    have hb' : ∀ t ∈ Set.uIoc y 1, ‖f'' t‖ ≤ M := fun t ht ↦ by
      rw [Set.uIoc_of_le hy.2] at ht
      rw [Real.norm_eq_abs]
      exact hb2 t ⟨hz_lo.trans (hy.1.trans ht.1.le), ht.2⟩
    have hnorm' := intervalIntegral.norm_integral_le_of_norm_le_const hb'
    rw [hftc', norm_neg, Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.2 hy.2)] at hnorm'
    exact hnorm'.trans (mul_le_mul_of_nonneg_left (by linarith [hy.1]) hM)
  have hz_sub : Set.Icc z 1 ⊆ Set.Icc (1 / 2 : ℝ) 1 :=
    fun t ht ↦ ⟨hz_lo.trans ht.1, ht.2⟩
  have hcont1 : ContinuousOn f' (Set.Icc z 1) :=
    fun t ht ↦ (hd2 t (hz_sub ht)).continuousAt.continuousWithinAt
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := z) (b := 1) (f := f)
    (fun t ht ↦ by rw [Set.uIcc_of_le hz_hi] at ht; exact hd1 t (hz_sub ht))
    (hcont1.intervalIntegrable_of_Icc hz_hi)
  rw [hf1, zero_sub] at hftc
  have hb1 : ∀ y ∈ Set.uIoc z 1, ‖f' y‖ ≤ M * (1 - z) := fun y hy ↦ by
    rw [Set.uIoc_of_le hz_hi] at hy
    rw [Real.norm_eq_abs]
    exact hf'_le y ⟨hy.1.le, hy.2⟩
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb1
  rw [hftc, norm_neg, Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.2 hz_hi)] at hnorm
  exact hnorm.trans_eq (by ring)

/-- A uniform first-order bound for a natural power on the unit interval. -/
lemma one_sub_pow_le {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z ≤ 1) :
    ∀ n : ℕ, 1 - z ^ n ≤ (n : ℝ) * (1 - z)
  | 0 => by simp
  | n + 1 => by
    have ih := one_sub_pow_le hz0 hz1 n
    have hzn : z ^ n ≤ 1 := pow_le_one₀ hz0 hz1
    have hsplit : 1 - z ^ (n + 1) = (1 - z ^ n) + z ^ n * (1 - z) := by ring
    rw [hsplit, Nat.cast_succ]
    have h2 : z ^ n * (1 - z) ≤ 1 * (1 - z) := mul_le_mul_of_nonneg_right hzn (sub_nonneg.2 hz1)
    linarith

end Chaos.NearGauss.Boundary
