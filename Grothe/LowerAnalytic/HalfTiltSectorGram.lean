import Grothe.LowerAnalytic.HalfTiltSectorFrame
import Grothe.LowerAnalytic.HalfTiltSectorPSD

/-!
# Checked Gram lower bounds on the sphere

The candidate Gram matrices, scales and basis polynomials are arbitrary
data. The checker verifies each matrix independently and then charges the
remaining signed polynomial against the reserve. It verifies the complete
rounded identity, so the procedure used to choose the entries is immaterial.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS

variable {n : ℕ}

namespace Poly

def gram (M : Gram.Block n) (basis : Fin n → Poly) : Poly :=
  sum (List.ofFn fun i ↦ sum (List.ofFn fun j ↦
    scale (M i j) (mul (basis i) (basis j))))

theorem eval_gram (M : Gram.Block n) (basis : Fin n → Poly) (x : Fin 10 → ℝ) :
    eval (gram M basis) x = ∑ i, ∑ j, (M i j : ℝ) * eval (basis i) x * eval (basis j) x := by
  simp only [gram, eval_sum, List.map_ofFn, Function.comp_def, eval_scale, eval_mul,
    List.sum_ofFn, Rat.cast_intCast, mul_assoc]

theorem gram_nonneg (M : Gram.Block n) (h : Gram.check M = true)
    (basis : Fin n → Poly) (x : Fin 10 → ℝ) :
    0 ≤ eval (gram M basis) x := by
  rw [eval_gram]
  exact Gram.sound M h (fun i ↦ eval (basis i) x)

end Poly

structure GramPiece where
  size : ℕ
  matrix : Gram.Block size
  basis : Fin size → Poly
  weight : ℚ

namespace GramPiece

def poly (g : GramPiece) : Poly := Poly.scale g.weight (Poly.gram g.matrix g.basis)

def check (g : GramPiece) : Bool := decide (0 ≤ g.weight) && Gram.check g.matrix

theorem nonneg (g : GramPiece) (h : g.check = true) (x : Fin 10 → ℝ) :
    0 ≤ Poly.eval g.poly x := by
  simp only [check, Bool.and_eq_true, decide_eq_true_eq] at h
  rw [poly, Poly.eval_scale]
  exact mul_nonneg (by exact_mod_cast h.1) (Poly.gram_nonneg _ h.2 _ _)

theorem sum_nonneg (blocks : List GramPiece) (h : blocks.all check = true)
    (x : Fin 10 → ℝ) : 0 ≤ Poly.eval (Poly.sum (blocks.map poly)) x := by
  induction blocks with
  | nil => simp [Poly.sum]
  | cons g blocks ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    rw [List.map_cons, show Poly.sum (g.poly :: blocks.map poly) =
      g.poly ++ Poly.sum (blocks.map poly) from rfl, Poly.eval_append]
    exact add_nonneg (g.nonneg h.1 x) (ih h.2)

end GramPiece

namespace Poly

def residual (p : Poly) (r : ℚ) (blocks : List GramPiece) : Poly :=
  collect (reduce (sub (sub p (const r)) (sum (blocks.map GramPiece.poly))))

def check (p : Poly) (r : ℚ) (blocks : List GramPiece) : Bool :=
  let e := residual p r blocks
  blocks.all GramPiece.check && decide (0 ≤ r) && valid e && decide (7 * energy e ≤ r^2)

theorem sound (p : Poly) (r : ℚ) (blocks : List GramPiece)
    (h : check p r blocks = true) (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) :
    0 ≤ eval p x := by
  simp only [check, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hg, hr⟩, hv⟩, he⟩ := h
  have hb := residual_bound (residual p r blocks) r hv hr he x hx
  rw [residual, eval_collect, eval_reduce _ x hx, eval_sub, eval_sub, eval_const] at hb
  linarith only [(abs_le.mp hb).1, GramPiece.sum_nonneg blocks hg x]

end Poly

end Grothe.LowerAnalytic.HalfTilt.SectorSOS
