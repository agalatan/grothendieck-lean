import Grothe.LowerAnalytic.HalfTiltOrdinate
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Floor
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Tactic.FieldSimp

/-!
# Integer bounds on all horizontal cross sections of an annulus

Only the endpoint ordinates are rounded. The sign of a difference of
successive heights will choose which endpoint to charge.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set

def levelQ (P : SliceParam) (t : ℚ) : ℚ := t * (P.a + P.b * max t 0)^2

theorem levelQ_cast (P : SliceParam) (t : ℚ) : (P.levelQ t : ℝ) = P.level t := by
  simp only [levelQ, level, Rat.cast_mul, Rat.cast_add, Rat.cast_pow, Rat.cast_max, Rat.cast_zero]

def scale24 (x : ℚ) : ℤ := ⌊x * 10^24⌋

theorem scale24_le (x : ℚ) : (scale24 x : ℝ) ≤ (x : ℝ) * 10^24 ∧
    (x : ℝ) * 10^24 ≤ (scale24 x : ℝ) + 1 := by
  have h : (scale24 x : ℚ) ≤ x * 10^24 ∧ x * 10^24 ≤ (scale24 x : ℚ) + 1 :=
    ⟨Int.floor_le _, (Int.lt_floor_add_one _).le⟩
  exact_mod_cast h

structure Width where
  lo : ℕ
  hi : ℕ

def width (l r x : ℤ) : Width :=
  ⟨(x-r-1).toNat.sqrt, (x+1-l).toNat.sqrt + 1⟩

private theorem sqrt_low {i : ℤ} {x : ℝ} (h : (i : ℝ) ≤ x * 10^24) :
    (i.toNat.sqrt : ℝ) ≤ √x * 10^12 := by
  rcases le_or_gt i 0 with hi | hi
  · rw [Int.toNat_of_nonpos hi, Nat.sqrt_zero, Nat.cast_zero]
    positivity
  have h0 : 0 ≤ x := by
    have he : 0 < (i : ℝ) := by exact_mod_cast hi
    linarith
  have he : (i.toNat.sqrt : ℝ)^2 ≤ (i.toNat : ℝ) := by exact_mod_cast Nat.sqrt_le' i.toNat
  rw [← Int.cast_natCast i.toNat, Int.toNat_of_nonneg hi.le] at he
  apply le_of_sq_le_sq _ (by positivity)
  rw [mul_pow, Real.sq_sqrt h0]
  linarith

private theorem sqrt_high {i : ℤ} {x : ℝ} (h : x * 10^24 ≤ (i : ℝ)) :
    √x * 10^12 ≤ ((i.toNat.sqrt + 1 : ℕ) : ℝ) := by
  rcases le_or_gt x 0 with hx | hx
  · rw [Real.sqrt_eq_zero_of_nonpos hx, zero_mul]
    positivity
  have hi : (i : ℝ) ≤ (i.toNat : ℝ) := by exact_mod_cast Int.self_le_toNat i
  have he : (i.toNat : ℝ) ≤ ((i.toNat.sqrt + 1 : ℕ) : ℝ)^2 := by
    exact_mod_cast (Nat.lt_succ_sqrt' i.toNat).le
  apply le_of_sq_le_sq _ (by positivity)
  rw [mul_pow, Real.sq_sqrt hx.le]
  linarith

theorem width_ok (P : SliceParam) (l r t : ℚ) {v : ℝ} (hv : v ∈ Icc (l : ℝ) r) :
    let w := width (scale24 l) (scale24 r) (scale24 (P.levelQ t))
    (w.lo : ℝ) ≤ P.edge v t * 10^12 ∧ P.edge v t * 10^12 ≤ w.hi := by
  have h := scale24_le (P.levelQ t)
  rw [levelQ_cast] at h
  constructor
  · apply sqrt_low
    push_cast
    linarith only [h.1, (scale24_le r).2, hv.2]
  · apply sqrt_high
    push_cast
    linarith only [h.2, (scale24_le l).1, hv.1]

def Width.charge (w : Width) (d : ℤ) : ℤ :=
  if 0 ≤ d then d * w.hi else d * w.lo

theorem Width.charge_le {w : Width} {x : ℝ} (h : (w.lo : ℝ) ≤ x ∧ x ≤ w.hi) (d : ℤ) :
    (d : ℝ) * x ≤ w.charge d := by
  unfold charge
  split
  next hd =>
    push_cast
    exact mul_le_mul_of_nonneg_left h.2 (by exact_mod_cast hd)
  next hd =>
    push_cast
    exact mul_le_mul_of_nonpos_left h.1 (by exact_mod_cast le_of_not_ge hd)

end Grothe.LowerAnalytic.HalfTilt.SliceParam
