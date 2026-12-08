import Mathlib.Analysis.Complex.Liouville
import Mathlib.Analysis.Complex.TaylorSeries
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic.Linarith

/-!
# Certified quadrature on a normalized panel

For a function bounded by `M` on the complex circle of radius two, the
Taylor coefficient of order `k` is bounded by `M / 2^k`. We charge each
polynomial term only for the actual discrepancy of the rational rule on
its monomial. The integral and the quadrature average each contribute at
most one geometric tail.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Finset MeasureTheory

variable {n : ℕ}

/-- Signed difference between the normalized integral and the quadrature
average of a single monomial. -/
def momentDiff (t w : Fin n → ℚ) (k : ℕ) : ℚ :=
  (1 - (-1 : ℚ) ^ (k + 1)) / (k + 1 : ℚ) / 2 - ∑ i, w i * t i ^ k

/-- Error factor from the first `N` moments and both geometric tails. -/
def momentError (t w : Fin n → ℚ) (N : ℕ) : ℚ :=
  (∑ k ∈ range N, |momentDiff t w k| / 2 ^ k) + 4 / 2 ^ N

private noncomputable def coeff (f : ℂ → ℂ) (k : ℕ) : ℝ :=
  ((k.factorial : ℂ)⁻¹ * iteratedDeriv k f 0).re

private theorem coeff_bound {f : ℂ → ℂ} (hf : Differentiable ℂ f) {M : ℝ}
    (hbound : ∀ z ∈ Metric.sphere (0 : ℂ) 2, ‖f z‖ ≤ M) (k : ℕ) :
    |coeff f k| ≤ M / 2 ^ k := by
  refine (Complex.abs_re_le_norm _).trans ?_
  rw [norm_mul, norm_inv, Complex.norm_natCast]
  have h := Complex.norm_iteratedDeriv_le_of_forall_mem_sphere_norm_le k
    (by norm_num : (0 : ℝ) < 2) hf.diffContOnCl hbound
  have hp : (0 : ℝ) < k.factorial := by positivity
  rw [inv_mul_le_iff₀ hp, ← mul_div_assoc]
  exact h

private theorem coeff_sum {f : ℂ → ℂ} (hf : Differentiable ℂ f) (x : ℝ) :
    HasSum (fun k ↦ coeff f k * x ^ k) (f x).re := by
  have hs := Complex.hasSum_re (Complex.hasSum_taylorSeries_of_entire hf 0 x)
  refine hs.congr_fun fun k ↦ ?_
  simp only [coeff, sub_zero, smul_eq_mul]
  rw [mul_left_comm, ← Complex.ofReal_pow, Complex.re_ofReal_mul, mul_comm]

private theorem tail_error {f : ℂ → ℂ} (hf : Differentiable ℂ f) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ z ∈ Metric.sphere (0 : ℂ) 2, ‖f z‖ ≤ M) (N : ℕ) {x : ℝ} (hx : |x| ≤ 1) :
    |(f x).re - ∑ k ∈ range N, coeff f k * x ^ k| ≤ M / 2 ^ N * 2 := by
  have hs := (hasSum_nat_add_iff' N).mpr (coeff_sum hf x)
  have hg : HasSum (fun k : ℕ ↦ M / 2 ^ N * (1 / 2 : ℝ) ^ k) (M / 2 ^ N * 2) := by
    simpa only [show (1 - (1 : ℝ)/2)⁻¹ = 2 by norm_num] using
      (hasSum_geometric_of_lt_one (by norm_num : (0 : ℝ) ≤ 1/2)
      (by norm_num : (1 : ℝ)/2 < 1)).mul_left (M / 2 ^ N)
  rw [← Real.norm_eq_abs]
  refine hs.norm_le_of_bounded hg fun k ↦ ?_
  simp only [Real.norm_eq_abs, abs_mul, abs_pow]
  calc
    _ ≤ M / 2 ^ (k + N) * 1 := mul_le_mul (coeff_bound hf hbound _)
      (pow_le_one₀ (abs_nonneg _) hx) (by positivity) (by positivity)
    _ = _ := by rw [pow_add, div_pow, one_pow]; ring

private theorem polynomial_error (t w : Fin n → ℚ) (N : ℕ) (a : ℕ → ℝ)
    {M : ℝ} (ha : ∀ k, |a k| ≤ M / 2 ^ k) :
    |(∫ x : ℝ in (-1 : ℝ)..1, ∑ k ∈ range N, a k * x ^ k) / 2 -
      ∑ i, (w i : ℝ) * ∑ k ∈ range N, a k * (t i : ℝ) ^ k| ≤
      M * ∑ k ∈ range N, |(momentDiff t w k : ℝ)| / 2 ^ k := by
  have hi (k : ℕ) (_ : k ∈ range N) :
      IntervalIntegrable (fun x : ℝ ↦ a k * x ^ k) volume (-1) 1 :=
    (continuous_const.mul (continuous_pow k)).intervalIntegrable _ _
  rw [intervalIntegral.integral_finsetSum hi, Finset.sum_div]
  simp_rw [intervalIntegral.integral_const_mul, integral_pow, one_pow, Finset.mul_sum]
  rw [Finset.sum_comm (s := Finset.univ), ← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun k _ ↦ ?_)
  have hid : a k * ((1 - (-1 : ℝ) ^ (k+1)) / (k+1 : ℝ)) / 2 -
      ∑ i, (w i : ℝ) * (a k * (t i : ℝ) ^ k) = a k * (momentDiff t w k : ℝ) := by
    unfold momentDiff
    push_cast
    rw [mul_sub, Finset.mul_sum]
    simp_rw [mul_left_comm (a k) (w _ : ℝ)]
    ring
  rw [hid, abs_mul]
  refine (mul_le_mul_of_nonneg_right (ha k) (abs_nonneg _)).trans_eq ?_
  ring

/-- Error in a normalized panel average, using the real part of an entire
extension and a uniform bound on the circle of radius two. -/
theorem quadrature_error (t w : Fin n → ℚ) (N : ℕ)
    (ht : ∀ i, |t i| ≤ 1) (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1)
    {f : ℂ → ℂ} (hf : Differentiable ℂ f) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ z ∈ Metric.sphere (0 : ℂ) 2, ‖f z‖ ≤ M) :
    |(∫ x : ℝ in (-1 : ℝ)..1, (f x).re) / 2 - ∑ i, (w i : ℝ) * (f (t i : ℝ)).re| ≤
      M * (momentError t w N : ℝ) := by
  let p (x : ℝ) := ∑ k ∈ range N, coeff f k * x ^ k
  let E := M / 2 ^ N * 2
  have hp : Continuous p := by unfold p; fun_prop
  have hf' : Continuous (fun x : ℝ ↦ (f x).re) :=
    Complex.continuous_re.comp (hf.continuous.comp Complex.continuous_ofReal)
  have ha : |(∫ x : ℝ in (-1 : ℝ)..1, (f x).re) / 2 -
      (∫ x : ℝ in (-1 : ℝ)..1, p x) / 2| ≤ E := by
    rw [← sub_div, ← intervalIntegral.integral_sub (hf'.intervalIntegrable _ _)
      (hp.intervalIntegrable _ _), abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2),
      div_le_iff₀ (by norm_num : (0 : ℝ) < 2), ← Real.norm_eq_abs]
    have he (x : ℝ) (hx : x ∈ Set.uIoc (-1 : ℝ) 1) : ‖(f x).re - p x‖ ≤ E := by
      rw [Set.uIoc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] at hx
      rw [Real.norm_eq_abs]
      exact tail_error hf hM hbound N (abs_le.mpr ⟨hx.1.le, hx.2⟩)
    simpa only [show |(1 : ℝ) - -1| = 2 by norm_num] using
      intervalIntegral.norm_integral_le_of_norm_le_const he
  have hb : |(∑ i, (w i : ℝ) * (f (t i : ℝ)).re) - ∑ i, (w i : ℝ) * p (t i)| ≤ E := by
    rw [← sum_sub_distrib]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    have hs' : ∑ i, (w i : ℝ) = 1 := by exact_mod_cast hs
    calc
      _ ≤ ∑ i, (w i : ℝ) * E := by
        refine Finset.sum_le_sum fun i _ ↦ ?_
        have hw' : 0 ≤ (w i : ℝ) := by exact_mod_cast hw i
        rw [← mul_sub, abs_mul, abs_of_nonneg hw']
        exact mul_le_mul_of_nonneg_left (tail_error hf hM hbound N (by exact_mod_cast ht i)) hw'
      _ = E := by rw [← Finset.sum_mul, hs', one_mul]
  have hc := polynomial_error t w N (coeff f) (coeff_bound hf hbound)
  change |(∫ x : ℝ in (-1 : ℝ)..1, p x) / 2 - ∑ i, (w i : ℝ) * p (t i)| ≤ _ at hc
  have hval : (momentError t w N : ℝ) =
      (∑ k ∈ range N, |(momentDiff t w k : ℝ)| / 2 ^ k) + 4 / 2 ^ N := by
    unfold momentError
    push_cast
    rfl
  rw [hval]
  have hscale : M * (4 / 2^N) = E + E := by unfold E; ring
  rw [mul_add, hscale]
  rw [abs_le] at ha hb hc ⊢
  exact ⟨by linarith only [ha.1, hb.2, hc.1], by linarith only [ha.2, hb.1, hc.2]⟩

end Grothe.LowerAnalytic.HalfTilt
