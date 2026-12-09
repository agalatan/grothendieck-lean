import Grothe.LowerAnalytic.HalfTiltRule

/-!
# Integer accumulation of the composite quadrature rule

Both panel widths and every node have a common coordinate denominator.
The weight denominators can likewise be factored out of both sums,
so the evaluator needs no rational reductions at its inner nodes.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

def axisPoint {n : ℕ} (i : Fin n) (j : Fin 13) : ℕ :=
  (60 / n) * (((2 * (i.val : ℤ) + 1) * 2^52 + nodeNum j).toNat)

def weighted (n : ℕ) (F : ℕ → ℕ) : ℕ :=
  ∑ i : Fin n, ∑ j : Fin 13, (weightNum j).toNat * F (axisPoint i j)

private theorem data_signs : ∀ j, -(2:ℤ)^52 ≤ nodeNum j ∧ 0 ≤ weightNum j := by
  decide +kernel

theorem axisPoint_eq {n : ℕ} (hn : 60 / n * n = 60) (i : Fin n) (j : Fin 13) :
    (axisPoint i j : ℝ) / (20*2^52) = panelPoint n i (node j) := by
  have hp : (0 : ℝ) < n := by exact_mod_cast Nat.zero_lt_of_lt i.isLt
  have h : (0:ℤ) ≤ (2 * (i.val : ℤ) + 1) * 2^52 + nodeNum j := by
    linarith only [(data_signs j).1, Int.natCast_nonneg i.val]
  have hi : ((60 / n : ℕ) : ℝ) * n = 60 := by exact_mod_cast hn
  unfold axisPoint panelPoint node
  have hcast (m : ℤ) (hm : 0 ≤ m) : (m.toNat : ℝ) = m := by
    rw [← Int.cast_natCast, Int.toNat_of_nonneg hm]
  rw [Nat.cast_mul, hcast _ h, (eq_div_iff hp.ne').mpr hi]
  push_cast
  ring

private theorem w_eq (j : Fin 13) :
    ((weightNum j).toNat : ℝ) / 2^52 = (weight j : ℝ) := by
  rw [← Int.cast_natCast, Int.toNat_of_nonneg (data_signs j).2]
  unfold weight
  push_cast
  rfl

private theorem weighted_eq (n : ℕ) (F : ℕ → ℕ) (d : ℕ) :
    (weighted n F : ℝ) / (n * 2^52 * d : ℕ) =
      (∑ i : Fin n, ∑ j, (weight j : ℝ) * ((F (axisPoint i j) : ℝ) / d)) / n := by
  simp only [weighted, Nat.cast_mul, Nat.cast_sum, Nat.cast_pow, Nat.cast_ofNat,
    Finset.sum_div]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [← w_eq]
  simp only [div_eq_mul_inv, mul_inv_rev]
  ring

theorem weighted_error {n : ℕ} (hn : 0 < n) {F : ℕ → ℕ} {d : ℕ} {G : ℝ → ℝ} {ε : ℝ}
    (h : ∀ (i : Fin n) (j : Fin 13),
      |(F (axisPoint i j) : ℝ) / d - G (panelPoint n i (node j))| ≤ ε) :
    |(weighted n F : ℝ) / (n * 2^52 * d : ℕ) - rule n G| ≤ ε := by
  rw [weighted_eq, rule, panelMean]
  have hp : (0 : ℝ) < n := by exact_mod_cast hn
  rw [← sub_div, ← Finset.sum_sub_distrib, abs_div, abs_of_pos hp, div_le_iff₀ hp]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  rw [mul_comm ε]
  have hs : ∑ j, (weight j : ℝ) = 1 := by exact_mod_cast weight_sum
  have ht : (∑ _ : Fin n, ε) = (n:ℝ)*ε := by simp
  rw [← ht]
  refine Finset.sum_le_sum fun i _ => ?_
  rw [← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  calc
    _ ≤ ∑ j, (weight j : ℝ) * ε := by
      refine Finset.sum_le_sum fun j _ => ?_
      have hw : 0 ≤ (weight j : ℝ) := by exact_mod_cast weight_nonneg j
      rw [← mul_sub, abs_mul, abs_of_nonneg hw]
      exact mul_le_mul_of_nonneg_left (h i j) hw
    _ = ε := by rw [← Finset.sum_mul, hs, one_mul]

end Grothe.LowerAnalytic.HalfTilt
