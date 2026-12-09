import Grothe.LowerAnalytic.HalfTiltSectorPanelSchur
import Grothe.LowerAnalytic.HalfTiltSectorPSD
import Grothe.LowerAnalytic.IntervalSound

/-!
# An interval matrix test without a symmetry assumption

Take the symmetric part of the midpoint matrix and pay both row and
column radii on the diagonal. Scaling by four times the fixed-point
denominator makes the final Schur complement test entirely integral.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval SectorSOS Finset

abbrev Mat (n : ℕ) (α : Type) := Fin n → Fin n → α

variable {n : ℕ}

def middle (a : Ival) : ℤ := a.lo + a.hi
def width (a : Ival) : ℤ := a.hi - a.lo

def lowMatrix (B : Mat n Ival) : Gram.Block n :=
  fun i j ↦ middle (B i j) + middle (B j i) -
    if i = j then ∑ k, (width (B i k) + width (B k i)) else 0

private theorem pair_gap {a : Ival} {u : ℝ} (h : mem u a) (x y : ℝ) :
    0 ≤ 4*(D : ℝ)*(u*x*y) - 2*middle a*x*y + width a*(x^2+y^2) := by
  have hp := mul_nonneg (sub_nonneg.mpr h.1) (sq_nonneg (x+y))
  have hm := mul_nonneg (sub_nonneg.mpr h.2) (sq_nonneg (x-y))
  simp only [middle, width, Int.cast_add, Int.cast_sub]
  linarith only [hp,hm]

private theorem low_form (B : Mat n Ival) (y : Fin n → ℝ) :
    Gram.form (lowMatrix B) y =
      ∑ i, ∑ j, (((middle (B i j) : ℝ) + middle (B j i))*y i*y j -
        ((width (B i j) : ℝ) + width (B j i))*y i^2) := by
  unfold Gram.form
  refine sum_congr rfl fun i _ ↦ ?_
  simp only [lowMatrix, Int.cast_sub, Int.cast_add, Int.cast_ite, Int.cast_sum, Int.cast_zero,
    sub_mul, ite_mul, zero_mul, sum_sub_distrib, sum_ite_eq, mem_univ, ite_true]
  rw [← sum_mul, sq, ← mul_assoc]

theorem low_sound {B : Mat n Ival} {M : Mat n ℝ} (he : ∀ i j, mem (M i j) (B i j))
    (hc : Gram.check (lowMatrix B) = true) (y : Fin n → ℝ) :
    0 ≤ form2 M y := by
  let f (i j : Fin n) : ℝ := 4*D*(M i j*y i*y j) -
    (((middle (B i j) : ℝ)+middle (B j i))*y i*y j -
      ((width (B i j) : ℝ)+width (B j i))*y i^2)
  have hf (i j : Fin n) : 0 ≤ f i j + f j i := by
    unfold f
    linarith only [pair_gap (he i j) (y i) (y j), pair_gap (he j i) (y j) (y i)]
  have hp : 0 ≤ ∑ i, ∑ j, f i j := by
    have hu : 0 ≤ ∑ i, ∑ j, (f i j + f j i) :=
      sum_nonneg fun i _ ↦ sum_nonneg fun j _ ↦ hf i j
    simp only [sum_add_distrib] at hu
    rw [sum_comm (f := fun i j ↦ f j i)] at hu
    exact nonneg_of_mul_nonneg_right (by rw [two_mul]; exact hu) (by norm_num : (0 : ℝ) < 2)
  have hg : 0 ≤ Gram.form (lowMatrix B) y := Gram.sound _ hc y
  have ht : 4*(D : ℝ)*form2 M y - Gram.form (lowMatrix B) y = ∑ i, ∑ j, f i j := by
    rw [low_form, form2, mul_sum, ← sum_sub_distrib]
    refine sum_congr rfl fun i _ ↦ ?_
    rw [mul_sum, mul_sum, ← sum_sub_distrib]
    refine sum_congr rfl fun j _ ↦ ?_
    unfold f
    ring
  apply nonneg_of_mul_nonneg_right _ (mul_pos (by norm_num : (0 : ℝ) < 4) D_pos)
  exact hg.trans (sub_nonneg.mp (ht.symm ▸ hp))

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
