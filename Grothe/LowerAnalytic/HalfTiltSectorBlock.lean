import Grothe.LowerAnalytic.HalfTiltSectorCoordinates

/-!
# A lower bound for the allowance in sector coordinates

Each of the two triangular matrices pulls the corresponding quadratic
form back to a matrix at least 0.99953 times the identity. Diagonal dominance of the
difference is verified over the rationals for each row.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

def Dominates (A B C l m n : ℚ) : Prop :=
  let e := A*l^2 - 99953/100000
  let f := A*l*m + B*l*n
  let g := A*m^2 + 2*B*m*n + C*n^2 - 99953/100000
  0 ≤ e-f ∧ 0 ≤ e+f ∧ 0 ≤ g-f ∧ 0 ≤ g+f

instance (A B C l m n : ℚ) : Decidable (Dominates A B C l m n) := by
  unfold Dominates
  infer_instance

private theorem dom_real {A B C l m n : ℝ}
    (h : let e := A*l^2 - 99953/100000
         let f := A*l*m + B*l*n
         let g := A*m^2 + 2*B*m*n + C*n^2 - 99953/100000
         0 ≤ e-f ∧ 0 ≤ e+f ∧ 0 ≤ g-f ∧ 0 ≤ g+f) (x y : ℝ) :
    99953/100000*(x^2 + y^2) ≤ A*(l*x+m*y)^2 + 2*B*(l*x+m*y)*(n*y) + C*(n*y)^2 := by
  let f := A*l*m + B*l*n
  rcases le_total 0 f with hp | hn
  · have hh := mul_nonneg hp (sq_nonneg (x+y))
    unfold f at hh
    linear_combination x^2*h.1 + y^2*h.2.2.1 + hh
  · have hh := mul_nonneg (neg_nonneg.mpr hn) (sq_nonneg (x-y))
    unfold f at hh
    linear_combination x^2*h.2.1 + y^2*h.2.2.2 + hh

theorem Dominates.le {A B C l m n : ℚ} (h : Dominates A B C l m n) (x y : ℝ) :
    99953/100000*(x^2 + y^2) ≤ (A : ℝ)*(l*x+m*y)^2 + 2*B*(l*x+m*y)*(n*y) + C*(n*y)^2 := by
  apply dom_real
  unfold Dominates at h
  dsimp only at h ⊢
  simp only [← Rat.cast_le (K := ℝ)] at h
  push_cast at h
  exact h

def validFrame (a : TiltRow) : Prop :=
  let m := frame a
  let g := a.price - a.iso * (1+a.ρ^2)
  0 < m.ea ∧ 0 < m.ec ∧ 0 < m.oa ∧ 0 < m.oc ∧ 0 < m.od ∧
  Dominates (g-1/4) (-a.ρ/4) (g-a.ρ^2/4) m.ea m.eb m.ec ∧
  Dominates a.price a.coupling
    (a.price + 2*a.coupling*a.α - (a.price+1)*a.α^2) m.oa m.ob m.oc ∧
  99953/100000 ≤ a.price*m.od^2

instance (a : TiltRow) : Decidable (validFrame a) := by
  unfold validFrame
  infer_instance

theorem frame_valid {a : TiltRow} (ha : a ∈ profiles) : validFrame a := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;> decide +kernel

end

end Grothe.LowerAnalytic.HalfTilt.Sector
