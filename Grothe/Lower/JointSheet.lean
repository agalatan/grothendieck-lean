-- Grothe/Lower/JointSheet.lean
import Grothe.Lower.JointBox

/-!
# Shared elimination with a visible cubic coefficient

The extra support can shift both quintic coordinates. Its visible
coefficient can be affine in t. Take the two endpoints in t while
keeping z fixed, then complete the visible square at each endpoint.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint.Second

def weight : ℚ := 51/100
def cap : ℚ := 712919842/1000000000

structure Sheet where
  A : ℚ
  R : ℚ
  D : ℚ
  F : ℚ
  J : ℚ
  T : ℚ
  L : ℚ
  U : ℚ
  V : ℚ
  B : ℚ
  S : ℚ
  Q : ℚ

noncomputable def Sheet.eval (a : Sheet) (w : Point) : ℝ :=
  a.J + a.T*w.t^2 - 2*(a.L : ℝ)*w.t + a.U*w.u^2 - 2*(a.V : ℝ)*w.u -
    2*((a.B : ℝ) + a.S*w.t)*w.z - a.Q*w.q +
    a.A*(w.cost - 2*(a.D : ℝ)*w.x - 2*(a.F : ℝ)*w.y - a.R*w.directions)

def Sheet.shift (a : Sheet) (p : Plane) : Plane :=
  {p with d := p.d + a.D, f := p.f + a.F}

def Sheet.atT (a : Sheet) (p : Plane) (t : ℚ) : ℚ :=
  a.T*t^2 - 2*(a.L+a.A*p.L)*t + 2*(a.B+a.A*p.B+a.S*t)^2/a.Q

def Sheet.top (a : Sheet) (p : Plane) (d : Box) : ℚ :=
  let v := a.shift p
  a.J + a.A*v.J a.R +
    max (a.atT p d.t₀) (a.atT p d.t₁) +
    quad (a.U + a.A*v.K a.R) (a.V + a.A*v.V a.R) d.u₀ d.u₁

def Sheet.test (a : Sheet) (p : Plane) (d : Box) : Bool :=
  decide (0 < a.A ∧ 0 < a.Q ∧ 0 ≤ a.T ∧ 0 < p.M.m22 + a.R ∧
    0 < p.det a.R ∧ 0 ≤ a.U + a.A*(a.shift p).K a.R ∧ a.top p d < cap)

private theorem visible {z q : ℝ} (hz : z^2 ≤ 2*q) (a : Sheet) (p : Plane)
    (hc : 0 < (a.Q : ℝ)) (x : ℚ) :
    (a.T : ℝ)*x^2 - 2*((a.L : ℝ)+a.A*p.L+a.S*z)*x -
      2*((a.B : ℝ)+a.A*p.B)*z - a.Q*q ≤ (a.atT p x : ℝ) := by
  let b := (a.B : ℝ)+a.A*p.B+a.S*x
  have h : -(a.Q : ℝ)*q - 2*b*z ≤ 2*b^2/a.Q := by
    rw [le_div_iff₀ hc]
    linarith only [sq_nonneg ((a.Q : ℝ)*z + 2*b), mul_le_mul_of_nonneg_left hz (sq_nonneg (a.Q : ℝ))]
  unfold Sheet.atT
  push_cast
  unfold b at h
  linear_combination h

set_option maxHeartbeats 800000 in
theorem Sheet.bound {w : Point} {d : Box} {p : Plane} {a : Sheet}
    (hv : Feasible w) (hd : d.contains w) (hp : w.cost ≤ p.eval w)
    (ha : w.value weight ≤ a.eval w) (h : a.test p d = true) :
    w.value weight < (cap : ℝ) := by
  simp only [test, decide_eq_true_eq] at h
  obtain ⟨hA,hQ,hT,hm,hd',hK,htop⟩ := h
  let v := a.shift p
  have hshift : w.cost - 2*(a.D : ℝ)*w.x - 2*(a.F : ℝ)*w.y ≤ v.eval w := by
    simp only [v, shift, Plane.eval, Rat.cast_add] at hp ⊢
    linear_combination hp
  have hschur := (sub_le_sub hshift le_rfl).trans (v.schur a.R hm hd' w)
  have hu := quad_bound (b := a.V + a.A*v.V a.R) (Rat.cast_nonneg.mpr hK)
    hd.2.2.1 hd.2.2.2
  have ht : (a.T : ℝ)*w.t^2 - 2*((a.L : ℝ)+a.A*p.L+a.S*w.z)*w.t -
      2*((a.B : ℝ)+a.A*p.B)*w.z - a.Q*w.q ≤
      max (a.atT p d.t₀ : ℝ) (a.atT p d.t₁ : ℝ) := by
    have e := ends (b := (a.L : ℝ)+a.A*p.L+a.S*w.z) (Rat.cast_nonneg.mpr hT) hd.1 hd.2.1
    have g := visible hv.visible a p (Rat.cast_pos.mpr hQ)
    rcases le_max_iff.mp e with e | e
    · apply le_max_of_le_left
      linarith only [e, g d.t₀]
    · apply le_max_of_le_right
      linarith only [e, g d.t₁]
  refine lt_of_le_of_lt ?_ (Rat.cast_lt.mpr htop)
  unfold top
  change _ ≤ (((a.J + a.A*v.J a.R + max (a.atT p d.t₀) (a.atT p d.t₁) +
    quad (a.U+a.A*v.K a.R) (a.V+a.A*v.V a.R) d.u₀ d.u₁ : ℚ)) : ℝ)
  simp only [Sheet.eval, Rat.cast_add, Rat.cast_mul, Rat.cast_max] at ha hu ⊢
  change _ ≤ (v.J a.R : ℝ) -
    2*(p.L : ℝ)*w.t - 2*(p.B : ℝ)*w.z + v.K a.R*w.u^2 - 2*(v.V a.R : ℝ)*w.u at hschur
  linear_combination ha + (a.A : ℝ)*hschur + ht + hu

end Grothe.Lower.Joint.Second
