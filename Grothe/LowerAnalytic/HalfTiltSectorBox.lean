import Grothe.LowerAnalytic.HalfTiltSectorGram

/-!
# Interval errors in Gram certificates

The target need not be a polynomial. It suffices to control the difference
from the rational midpoint by a polynomial at the absolute coordinates.
Combine those errors with absolute residual coefficients before applying
the seven-degree estimate, so that both use the same reserve.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS

theorem Word.eval_abs (w : Word) (x : Fin 10 → ℝ) :
    Word.eval w (fun i ↦ |x i|) = |Word.eval w x| := by
  induction w with
  | nil => simp
  | cons i w ih => simp only [Word.eval_cons, ih, abs_mul]

namespace Poly

def absolute (p : Poly) : Poly := p.map fun t ↦ (t.1, |t.2|)

theorem abs_eval_le (p : Poly) (x : Fin 10 → ℝ) :
    |eval p x| ≤ eval (absolute p) (fun i ↦ |x i|) := by
  induction p with
  | nil => simp [absolute]
  | cons t p ih =>
    rw [show absolute (t :: p) = (t.1, |t.2|) :: absolute p from rfl, eval_cons, eval_cons]
    refine (abs_add_le _ _).trans (add_le_add ?_ ih)
    rw [abs_mul, Word.eval_abs, Rat.cast_abs]

def envelope (mid err : Poly) (r : ℚ) (blocks : List GramPiece) : Poly :=
  collect (add (absolute (residual mid r blocks)) err)

def checkBox (mid err : Poly) (r : ℚ) (blocks : List GramPiece) : Bool :=
  let e := envelope mid err r blocks
  blocks.all GramPiece.check && decide (0 ≤ r) && valid e && decide (7 * energy e ≤ r^2)

theorem soundBox (mid err : Poly) (r : ℚ) (blocks : List GramPiece)
    (h : checkBox mid err r blocks = true) (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1)
    (target : ℝ) (ht : |target - eval mid x| ≤ eval err (fun i ↦ |x i|)) :
    0 ≤ target := by
  simp only [checkBox, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hg, hr⟩, hv⟩, he⟩ := h
  have hb := residual_bound (envelope mid err r blocks) r hv hr he (fun i ↦ |x i|)
    (by simpa only [sq_abs] using hx)
  rw [envelope, eval_collect, eval_add] at hb
  have ha := abs_eval_le (residual mid r blocks) x
  have hl := (abs_le.mp ha).1
  conv_rhs at hl => rw [residual, eval_collect, eval_reduce _ x hx, eval_sub, eval_sub, eval_const]
  linarith only [hl, (abs_le.mp hb).2, (abs_le.mp ht).1, GramPiece.sum_nonneg blocks hg x]

end Poly

end Grothe.LowerAnalytic.HalfTilt.SectorSOS
