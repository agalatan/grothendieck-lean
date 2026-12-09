import Mathlib.Basic.Real.Basic
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
# Certifying a polynomial family on a rectangle

The two variables are translation and amplitude. Each monomial receives
its own exponents, so coefficients may still depend on a unit direction.
Use unnormalized Bernstein coefficients to avoid divisions. At degree
six it takes seven controls per interval and forty-nine per rectangle.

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

variable {ι : Type*}

theorem segment_nonneg (S : Finset ι) (p : ι → ℝ) (e : ι → ℕ)
    {n : ℕ} (he : ∀ i ∈ S, e i ≤ n) {a b t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1)
    (hc : ∀ j ∈ range (n+1), 0 ≤ ∑ i ∈ S, p i * control n (e i) j a b) :
    0 ≤ ∑ i ∈ S, p i * ((1-t)*a+t*b)^(e i) := by
  have h := Finset.sum_nonneg (s := range (n+1)) (fun j hj ↦
    mul_nonneg (mul_nonneg (pow_nonneg ht j) (pow_nonneg (sub_nonneg.mpr ht') (n-j))) (hc j hj))
  simp only [Finset.mul_sum] at h
  rw [sum_comm] at h
  refine h.trans_eq (sum_congr rfl fun i hi ↦ ?_)
  rw [← control_sum (he i hi), Finset.mul_sum]
  refine sum_congr rfl fun j _ ↦ ?_
  ring

/-- Two independent degree bounds. The index set can be sparse. -/
theorem rectangle_nonneg (S : Finset ι) (p : ι → ℝ) (e f : ι → ℕ)
    {m n : ℕ} (he : ∀ i ∈ S, e i ≤ m) (hf : ∀ i ∈ S, f i ≤ n)
    {a b c d t u : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) (hu : 0 ≤ u) (hu' : u ≤ 1)
    (hc : ∀ j ∈ range (m+1), ∀ k ∈ range (n+1),
      0 ≤ ∑ i ∈ S, p i * control m (e i) j a b * control n (f i) k c d) :
    0 ≤ ∑ i ∈ S, p i * ((1-t)*a+t*b)^(e i) * ((1-u)*c+u*d)^(f i) := by
  refine segment_nonneg S (fun i ↦ p i * ((1-t)*a+t*b)^(e i)) f hf hu hu' ?_
  intro k hk
  have h := segment_nonneg S (fun i ↦ p i * control n (f i) k c d) e he
    (a := a) (b := b) ht ht' (fun j hj ↦ by
      refine (hc j hj k hk).trans_eq (sum_congr rfl fun i _ ↦ ?_)
      ring)
  refine h.trans_eq (sum_congr rfl fun i _ ↦ ?_)
  ring

end

end Grothe.LowerAnalytic.HalfTilt.Sextic
