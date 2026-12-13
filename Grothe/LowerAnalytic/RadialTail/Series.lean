import Grothe.Lower.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Algebra.BigOperators.NatAntidiagonal

/-!
# A square root of the geometric series and its diagonal

The coefficients are the central binomial coefficients divided by 4ⁿ.
Their convolution is one. This characterizes the squared modulus of
the sum without a choice of branch of a complex square root.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open Finset

def coef : ℕ → ℝ
  | 0 => 1
  | n+1 => coef n * (n + 1/2 : ℝ) / (n+1)

lemma coef_nonneg (n : ℕ) : 0 ≤ coef n := by
  induction n with
  | zero => simp [coef]
  | succ n ih => rw [coef]; positivity

theorem coef_anti : Antitone coef := by
  refine antitone_nat_of_succ_le fun n ↦ ?_
  rw [coef, div_le_iff₀ (by positivity)]
  exact mul_le_mul_of_nonneg_left (by linarith) (coef_nonneg n)

private lemma rec_eq (n : ℕ) : ((n+1 : ℕ) : ℝ) * coef (n+1) = ((n:ℝ)+1/2)*coef n := by
  rw [coef, Nat.cast_succ]
  field_simp

theorem convolution (n : ℕ) : (∑ p ∈ antidiagonal n, coef p.1 * coef p.2) = 1 := by
  induction n with
  | zero => simp [coef]
  | succ n ih =>
    apply mul_left_cancel₀ (show ((n+1 : ℕ) : ℝ) ≠ 0 by positivity)
    let f (p : ℕ × ℕ) : ℝ := p.1 * coef p.1 * coef p.2
    let g (p : ℕ × ℕ) : ℝ := p.2 * coef p.2 * coef p.1
    calc
      _ = (∑ p ∈ antidiagonal (n+1), f p) + ∑ p ∈ antidiagonal (n+1), g p := by
        rw [mul_sum, ← sum_add_distrib]
        refine sum_congr rfl fun p hp ↦ ?_
        have h : (p.1 : ℝ) + p.2 = ((n+1 : ℕ) : ℝ) := by
          exact_mod_cast (Finset.mem_antidiagonal.mp hp)
        rw [← h]
        dsimp only [f,g]
        ring
      _ = ((n+1 : ℕ) : ℝ) * ∑ p ∈ antidiagonal n, coef p.1 * coef p.2 := by
        rw [Finset.Nat.sum_antidiagonal_succ (f := f),
          Finset.Nat.sum_antidiagonal_succ' (f := g),
          show f (0,n+1) = 0 by simp [f], show g (n+1,0) = 0 by simp [g],
          zero_add, zero_add, ← sum_add_distrib, mul_sum]
        refine sum_congr rfl fun p hp ↦ ?_
        have h : (p.1 : ℝ) + p.2 = n := by exact_mod_cast (Finset.mem_antidiagonal.mp hp)
        dsimp only [f,g]
        rw [rec_eq, rec_eq, Nat.cast_succ, ← h]
        ring
      _ = _ := by rw [ih]

def term (z : ℂ) (n : ℕ) : ℂ := coef n * z^n

theorem norm_term (z : ℂ) (n : ℕ) : ‖term z n‖ = coef n * ‖z‖^n := by
  rw [term, Complex.norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (coef_nonneg n),
    norm_pow]

theorem summable_term {z : ℂ} (hz : ‖z‖ < 1) : Summable fun n ↦ ‖term z n‖ := by
  refine Summable.of_nonneg_of_le (fun n ↦ norm_nonneg _) (fun n ↦ ?_)
    (summable_geometric_of_lt_one (norm_nonneg z) hz)
  rw [norm_term]
  exact mul_le_of_le_one_left (by positivity) (coef_anti (Nat.zero_le n))

theorem square {z : ℂ} (hz : ‖z‖ < 1) : ‖∑' n, term z n‖^2 = ‖1-z‖⁻¹ := by
  rw [sq, ← norm_mul, tsum_mul_tsum_eq_tsum_sum_antidiagonal_of_summable_norm
    (summable_term hz) (summable_term hz), ← norm_inv, ← tsum_geometric_of_norm_lt_one hz]
  congr 1
  refine tsum_congr fun n ↦ ?_
  have h : (∑ p ∈ antidiagonal n, (coef p.1 : ℂ) * coef p.2) = 1 := by
    exact_mod_cast convolution n
  calc
    _ = (∑ p ∈ antidiagonal n, (coef p.1 : ℂ) * coef p.2)*z^n := by
      rw [sum_mul]
      refine sum_congr rfl fun p hp ↦ ?_
      rw [← Finset.mem_antidiagonal.mp hp, pow_add]
      unfold term
      ring
    _ = _ := by rw [h, one_mul]

end Grothe.LowerAnalytic.RadialTail.Angle
