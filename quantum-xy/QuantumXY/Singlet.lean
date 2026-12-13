import QuantumXY.Axes
import Mathlib.Tactic.Module

/-! Local singlet projections. On disjoint edges they commute. If two
edges have just one common vertex the compression of one projection to
the other's range is one quarter of the identity in quadratic form. -/
noncomputable section
namespace QuantumXY.Pauli
open Refined
variable {V H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] (P : Pauli V H)

def sing (e : V × V) : H →ₗ[ℝ] H :=
  (1/4 : ℝ) • (LinearMap.id - P.XX e - P.YY e + (P.XX e).comp (P.YY e))

lemma sing_apply (e : V × V) (x : H) :
    P.sing e x = (1/4 : ℝ) • (x - P.XX e x - P.YY e x + P.XX e (P.YY e x)) := rfl

variable {e f : V × V}

lemma sing_adj (he : e.1 ≠ e.2) (x y : H) :
    inner ℝ (P.sing e x) y = inner ℝ x (P.sing e y) := by
  simp only [sing_apply,real_inner_smul_left,real_inner_smul_right,inner_add_left,inner_sub_left,
    inner_add_right,inner_sub_right,P.XX_adj,P.YY_adj,P.axis_same he]

lemma sing_X (e : V × V) (x : H) : P.XX e (P.sing e x) = -P.sing e x := by
  simp only [sing_apply,map_smul,map_add,map_sub,P.XX_sq]
  module

lemma sing_Y (he : e.1 ≠ e.2) (x : H) : P.YY e (P.sing e x) = -P.sing e x := by
  simp only [sing_apply,map_smul,map_add,map_sub,← P.axis_same he,P.YY_sq]
  module

lemma sing_sq (he : e.1 ≠ e.2) (x : H) : P.sing e (P.sing e x) = P.sing e x := by
  rw [P.sing_apply e (P.sing e x),P.sing_Y he,P.sing_X,map_neg,P.sing_X]
  module

lemma sing_norm (he : e.1 ≠ e.2) (x : H) : ‖P.sing e x‖^2 = inner ℝ x (P.sing e x) := by
  rw [← real_inner_self_eq_norm_sq,P.sing_adj he,P.sing_sq he]

theorem sing_energy {i j : V} (h : i ≠ j) (x : H) :
    4*‖P.sing (i,j) x‖^2 = ‖x‖^2 - inner ℝ x (P.pair x i j) + P.z x i j := by
  have hh : inner ℝ x (P.XX (i,j) (P.YY (i,j) x)) = P.z x i j := by
    rw [← P.XX_adj]
    exact P.cross x h j
  rw [P.sing_norm (e := (i,j)) h, P.sing_apply, real_inner_smul_right,inner_add_right,
    inner_sub_right,inner_sub_right,hh,real_inner_self_eq_norm_sq]
  change _ = _ - inner ℝ x (P.XX (i,j) x + P.YY (i,j) x) + _
  rw [inner_add_right]
  ring

lemma sing_apart (h : ¬ touch e f) (x : H) : P.sing e (P.sing f x) = P.sing f (P.sing e x) := by
  have hr : ¬ touch f e := by unfold touch at *; grind
  have ha : ∀ a, P.XX e (P.sing f a) = P.sing f (P.XX e a) := by
    intro a
    simp only [sing_apply,map_smul,map_add,map_sub,P.XX_comm e f,P.axis_apart h]
  have hb : ∀ a, P.YY e (P.sing f a) = P.sing f (P.YY e a) := by
    intro a
    simp only [sing_apply,map_smul,map_add,map_sub,P.YY_comm e f,← P.axis_apart hr]
  rw [P.sing_apply e, P.sing_apply e]
  simp only [map_smul,map_add,map_sub,ha,hb]

theorem sing_overlap (he : e.1 ≠ e.2) (hf : f.1 ≠ f.2)
    (ht : touch e f) (hne : e ≠ f) (hr : e ≠ f.swap) (x : H) :
    ‖P.sing f (P.sing e x)‖^2 = ‖P.sing e x‖^2/4 := by
  let a := P.sing e x
  have hx : P.XX e a = -a := P.sing_X e x
  have hy : P.YY e a = -a := P.sing_Y he x
  have ht' : touch f e := by unfold touch at *; grind
  have hr' : f ≠ e.swap := fun h => hr (by rw [h,Prod.swap_swap])
  have ha := P.axis_near he hf ht hne hr a
  have hb := P.axis_near hf he ht' hne.symm hr' a
  have hz : inner ℝ a (P.XX f a) = 0 := by
    have hh := P.YY_adj e a (P.XX f a)
    rw [← neg_eq_iff_eq_neg.mpr hb,hy,map_neg] at hh
    simp only [inner_neg_left,inner_neg_right] at hh
    linarith only [hh]
  have hw : inner ℝ a (P.YY f a) = 0 := by
    have hh := P.XX_adj e a (P.YY f a)
    rw [ha,hx,map_neg] at hh
    simp only [inner_neg_left,inner_neg_right] at hh
    linarith only [hh]
  have hu : inner ℝ a (P.XX f (P.YY f a)) = 0 := by
    have hh := P.XX_adj e a (P.XX f (P.YY f a))
    rw [P.XX_comm e f,ha,hx] at hh
    simp only [map_neg,inner_neg_left,inner_neg_right] at hh
    linarith only [hh]
  change ‖P.sing f a‖^2 = ‖a‖^2/4
  rw [P.sing_norm hf,P.sing_apply,real_inner_smul_right,inner_add_right,inner_sub_right,
    inner_sub_right,real_inner_self_eq_norm_sq,hz,hw,hu]
  ring

theorem sing_cross (he : e.1 ≠ e.2) (hf : f.1 ≠ f.2)
    (ht : touch e f) (hne : e ≠ f) (hr : e ≠ f.swap) (x : H) :
    inner ℝ (P.sing e x) (P.sing f x) ≤ (‖P.sing e x‖^2+‖P.sing f x‖^2)/4 := by
  have hn : ‖P.sing f (P.sing e x)‖ = ‖P.sing e x‖/2 := by
    nlinarith [P.sing_overlap he hf ht hne hr x,norm_nonneg (P.sing e x),
      norm_nonneg (P.sing f (P.sing e x))]
  have hh := real_inner_le_norm (P.sing f (P.sing e x)) (P.sing f x)
  rw [P.sing_adj hf,P.sing_sq hf,hn] at hh
  linarith only [hh,sq_nonneg (‖P.sing e x‖-‖P.sing f x‖)]

end QuantumXY.Pauli
