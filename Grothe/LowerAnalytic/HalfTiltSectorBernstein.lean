import Mathlib.Basic.Real.Basic
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
# Degree elevation on a segment

Expand a power of an affine function in the unnormalized Bernstein
basis of any higher degree. The coefficients require no division.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sextic

open Finset

noncomputable section

/-- Coefficient of t^j (1-t)^(n-j) in ((1-t)a+tb)^k after elevation
to degree n. -/
def control (n k j : ℕ) (a b : ℝ) : ℝ :=
  ∑ r ∈ range (k+1), ∑ l ∈ range (n-k+1),
    if r+l = j then b^r * a^(k-r) * (k.choose r : ℝ) * ((n-k).choose l : ℝ) else 0

theorem control_sum {n k : ℕ} (hk : k ≤ n) (a b t : ℝ) :
    (∑ j ∈ range (n+1), t^j * (1-t)^(n-j) * control n k j a b) =
      ((1-t)*a+t*b)^k := by
  have he : ((1-t)*a+t*b)^k = (t*b+(1-t)*a)^k * (t+(1-t))^(n-k) := by
    rw [add_comm ((1-t)*a), show t+(1-t) = 1 by ring, one_pow, mul_one]
  rw [he, add_pow (t*b), add_pow t, sum_mul]
  simp only [control, Finset.mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun r hr ↦ ?_
  rw [sum_comm]
  refine sum_congr rfl fun l hl ↦ ?_
  have h₁ := Finset.mem_range.mp hr
  have h₂ := Finset.mem_range.mp hl
  have hm : r+l ∈ range (n+1) := Finset.mem_range.mpr (by omega)
  simp only [mul_ite, mul_zero, sum_ite_eq, ite_eq_left hm]
  rw [show n-(r+l) = (k-r)+(n-k-l) by omega, pow_add, pow_add, mul_pow, mul_pow]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.Sextic
