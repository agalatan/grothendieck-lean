import Grothe.LowerAnalytic.HalfTiltOrdinate
import Mathlib.Analysis.Calculus.Deriv.Inverse
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Shift
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Differentiating the radial change of variables

The straight continuation of the level below zero has the same
derivative at zero as the visible cubic. Thus no singular inverse
derivative occurs at the origin.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Set Filter Topology

noncomputable section

def A (P : SliceParam) (t : ℝ) : ℝ := P.a + P.b*t
def B (P : SliceParam) (t : ℝ) : ℝ := P.a + 3*P.b*t
def jac (P : SliceParam) (t : ℝ) : ℝ := (P.A t * P.B t)⁻¹

variable {P : SliceParam} {v t : ℝ}

theorem Good.A_pos (h : P.Good) (ht : 0 ≤ t) : 0 < P.A t :=
  add_pos_of_pos_of_nonneg h.a_pos (mul_nonneg h.b_pos.le ht)

theorem Good.B_pos (h : P.Good) (ht : 0 ≤ t) : 0 < P.B t :=
  add_pos_of_pos_of_nonneg h.a_pos (mul_nonneg (mul_nonneg (by norm_num) h.b_pos.le) ht)

theorem deriv_A (P : SliceParam) (t : ℝ) : HasDerivAt P.A (P.b : ℝ) t := by
  simpa only [mul_one] using! ((hasDerivAt_id' t).const_mul (P.b : ℝ)).const_add (P.a : ℝ)

theorem deriv_B (P : SliceParam) (t : ℝ) : HasDerivAt P.B (3*(P.b : ℝ)) t := by
  simpa only [mul_one] using! ((hasDerivAt_id' t).const_mul (3*(P.b : ℝ))).const_add (P.a : ℝ)

theorem deriv_level (P : SliceParam) (ht : 0 ≤ t) : HasDerivAt P.level (P.A t * P.B t) t := by
  have hd : HasDerivAt (fun x => x * P.A x ^ 2) (P.A t * P.B t) t := by
    convert (hasDerivAt_id' t).mul ((deriv_A P t).pow 2) using 1
    unfold A B
    simp only [Pi.pow_apply]
    push_cast
    ring
  have hr : HasDerivWithinAt P.level (P.A t * P.B t) (Ici 0) t :=
    hd.hasDerivWithinAt.congr (fun x hx => by rw [level, max_eq_left hx]; rfl)
      (by rw [level, max_eq_left ht]; rfl)
  rcases ht.eq_or_lt with he | hp
  · subst t
    have hl : HasDerivWithinAt P.level (P.A 0 * P.B 0) (Iic 0) 0 := by
      have hh : HasDerivAt (fun x : ℝ => x * (P.a : ℝ)^2) (P.A 0 * P.B 0) 0 := by
        convert (hasDerivAt_id' (0 : ℝ)).mul_const ((P.a : ℝ)^2) using 1
        simp [A, B, sq]
      exact hh.hasDerivWithinAt.congr
        (fun x hx => by simp only [level, max_eq_right (mem_Iic.mp hx), mul_zero, add_zero])
        (by simp)
    have hu : Ici (0 : ℝ) ∪ Iic 0 = univ := Set.eq_univ_of_forall (fun x => le_total 0 x)
    rw [← hasDerivWithinAt_univ, ← hu]
    exact hr.union hl
  · exact hr.hasDerivAt (Ici_mem_nhds hp)

theorem Good.deriv_inverse (h : P.Good) (hv : 0 ≤ v) :
    HasDerivAt h.order.symm (P.jac (h.order.symm v)) v := by
  have hn : 0 ≤ h.order.symm v := by
    rw [← h.level_strict.le_iff_le, level_zero]
    exact hv.trans_eq (h.order.apply_symm_apply v).symm
  exact (P.deriv_level hn).of_local_left_inverse h.order.symm.continuous.continuousAt
    (mul_pos (h.A_pos hn) (h.B_pos hn)).ne' (Eventually.of_forall h.order.apply_symm_apply)

theorem Good.deriv_radius (h : P.Good) (hv : 0 ≤ v) (y : ℝ) :
    HasDerivAt (fun x => h.radius x y) (P.jac (h.radius v y)) v :=
  HasDerivAt.comp_add_const v (y^2) (h.deriv_inverse (by positivity))

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
