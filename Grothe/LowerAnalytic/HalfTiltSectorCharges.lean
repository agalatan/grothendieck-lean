import Grothe.LowerAnalytic.HalfTiltSectorMomentCheck
import Grothe.LowerAnalytic.HalfTiltSectorNet

/-!
# Charging interval errors in the cost polynomial

The coefficient table is computed once for a pair of prices. Each signed
monomial is charged only its own interval radius, with the absolute value
of its direction monomial retained up to the final sphere estimate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open GrotheKernel Grothe.Interval SectorSOS

def Weighted.charge (T : MomentTable) (v : Weighted) : Entry :=
  let I := v.scalarI T
  let l := I.lo / (D : ℚ)
  let r := I.hi / (D : ℚ)
  ⟨v.t.word, -(l+r)/2, (r-l)/2, v.t.shift, v.t.amp⟩

def Weighted.inRange (v : Weighted) : Bool :=
  decide (v.j ≤ 3 ∧ v.t.radial ≤ 18 ∧ |v.t.freq| ≤ 9)

private theorem lower_mul {l r : ℚ} {v : ℝ} (h : (l : ℝ) ≤ v ∧ v ≤ r) (y : ℝ) :
    ((-(l+r)/2 : ℚ) : ℝ)*y - (((r-l)/2 : ℚ) : ℝ)*|y| ≤ -(v*y) := by
  push_cast
  rcases le_total 0 y with hy | hy
  · rw [abs_of_nonneg hy]
    linarith only [mul_le_mul_of_nonneg_right h.2 hy]
  · rw [abs_of_nonpos hy]
    linarith only [mul_le_mul_of_nonpos_right h.1 hy]

theorem Weighted.charge_le (v : Weighted) (m n : Price) (hv : v.inRange = true)
    (x : Fin 10 → ℝ) {w s : ℝ} (hw : 0 ≤ w) (hs : 0 ≤ s) :
    (v.charge (moments m n)).lower x * w^v.t.shift * s^v.t.amp ≤ -v.value m n x w s := by
  simp only [inRange, decide_eq_true_eq] at hv
  have hh := bounds_of_mem (v.scalar_mem m n hv.1 hv.2.1 hv.2.2)
  have he := lower_mul hh (Word.eval v.t.word x)
  rw [value, ← neg_mul, ← neg_mul]
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right he (pow_nonneg hw _))
    (pow_nonneg hs _)

def charges (p : List Weighted) (m n : Price) : List Entry :=
  let T := moments m n
  p.map (Weighted.charge T)

theorem charges_le (p : List Weighted) (m n : Price) (h : p.all Weighted.inRange = true)
    (x : Fin 10 → ℝ) {w s : ℝ} (hw : 0 ≤ w) (hs : 0 ≤ s) :
    Entry.value (charges p m n) x w s ≤ -total p m n x w s := by
  induction p with
  | nil => simp [charges, Entry.value, total]
  | cons v p ih =>
    rw [List.all_cons, Bool.and_eq_true] at h
    specialize ih h.2
    rw [show total (v :: p) m n x w s = v.value m n x w s + total p m n x w s by
      simp [total], neg_add]
    exact (show Entry.value (charges (v :: p) m n) x w s =
      (v.charge (moments m n)).lower x * w^v.t.shift * s^v.t.amp +
      Entry.value (charges p m n) x w s by simp [Entry.value, charges, Weighted.charge]).trans_le
        (add_le_add (v.charge_le m n h.1 x hw hs) ih)

end Grothe.LowerAnalytic.HalfTilt.Sector
