-- Grothe/Lower/JointSchur.lean
import Grothe.Lower.JointCharge

/-!
# Eliminate the two common real coordinates after averaging rows

Taking the Schur complement after averaging preserves the information
that the coordinates in both row inequalities are the same.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint

/-- The constant, visible parameters, symmetric three-by-three form,
and vector of linear couplings of a trial. -/
structure Plane where
  price : ℚ
  L : ℚ
  B : ℚ
  M : Sym3
  v : ℚ
  d : ℚ
  f : ℚ

def Plane.ofRow (r : Row) (σ P : ℚ) : Plane :=
  ⟨P + capPad, r.ell, r.beta, r.E, σ*(1+r.b1), σ*r.b2, σ*r.b3⟩

noncomputable def Plane.eval (p : Plane) (w : Point) : ℝ :=
  p.price - 2*(p.L : ℝ)*w.t - 2*(p.B : ℝ)*w.z + ((ε : ℝ) - p.M.m11)*w.u^2 -
    2*(p.v : ℝ)*w.u - 2*(p.M.m12*w.u + p.d)*w.x - 2*(p.M.m13*w.u + p.f)*w.y -
    p.M.m22*w.x^2 - 2*(p.M.m23 : ℝ)*w.x*w.y - p.M.m33*w.y^2

def blend (wt p q : ℚ) := wt*p + (1-wt)*q

def Plane.mix (p q : Plane) (wt : ℚ) : Plane :=
  let m := blend wt
  ⟨m p.price q.price, m p.L q.L, m p.B q.B,
    ⟨m p.M.m11 q.M.m11, m p.M.m12 q.M.m12, m p.M.m13 q.M.m13,
      m p.M.m22 q.M.m22, m p.M.m23 q.M.m23, m p.M.m33 q.M.m33⟩,
    m p.v q.v, m p.d q.d, m p.f q.f⟩

theorem Plane.mix_bound {p q : Plane} {w : Point} {a : ℚ} (ha : 0 ≤ a) (hb : a ≤ 1)
    (hp : w.cost ≤ p.eval w) (hq : w.cost ≤ q.eval w) :
    w.cost ≤ (p.mix q a).eval w := by
  have h0 : 0 ≤ (a : ℝ) := by exact_mod_cast ha
  have h1 : 0 ≤ 1 - (a : ℝ) := sub_nonneg.mpr (by exact_mod_cast hb)
  simp only [Plane.eval, mix, blend, Rat.cast_add, Rat.cast_mul, Rat.cast_sub, Rat.cast_one] at *
  linear_combination (a : ℝ) * hp + (1 - (a : ℝ)) * hq

/-- Completing the two squares with positive leading minor and determinant. -/
private theorem two_squares {a b d : ℝ} (ha : 0 < a) (hd : 0 < a*d-b^2) (x y u v : ℝ) :
    -a*x^2 - 2*b*x*y - d*y^2 - 2*u*x - 2*v*y ≤
      (d*u^2 - 2*b*u*v + a*v^2)/(a*d-b^2) := by
  rw [le_div_iff₀ hd]
  apply (mul_le_mul_iff_right₀ ha).mp
  linear_combination
    (a*d-b^2) * sq_nonneg (a*x + b*y + u) + sq_nonneg ((a*d-b^2)*y + a*v - b*u)

def Plane.det (p : Plane) (r : ℚ) : ℚ :=
  (p.M.m22 + r)*(p.M.m33 + r) - p.M.m23^2

def Plane.pair (p : Plane) (r c d x y : ℚ) : ℚ :=
  ((p.M.m33 + r)*c*x - p.M.m23*(c*y + d*x) + (p.M.m22 + r)*d*y) / p.det r

def Plane.K (p : Plane) (r : ℚ) : ℚ :=
  ε - p.M.m11 + p.pair r p.M.m12 p.M.m13 p.M.m12 p.M.m13

def Plane.V (p : Plane) (r : ℚ) : ℚ := p.v - p.pair r p.M.m12 p.M.m13 p.d p.f

def Plane.J (p : Plane) (r : ℚ) : ℚ := p.price + p.pair r p.d p.f p.d p.f

set_option maxHeartbeats 800000 in
theorem Plane.schur (p : Plane) (r : ℚ) (ha : 0 < p.M.m22 + r) (hd : 0 < p.det r)
    (w : Point) :
    p.eval w - r*w.directions ≤ (p.J r : ℝ) - 2*(p.L : ℝ)*w.t - 2*(p.B : ℝ)*w.z +
      p.K r*w.u^2 - 2*(p.V r : ℝ)*w.u := by
  unfold det at hd
  have h := two_squares (a := (p.M.m22 : ℝ)+r) (b := p.M.m23) (d := (p.M.m33 : ℝ)+r)
    (by exact_mod_cast ha) (by exact_mod_cast hd) w.x w.y
    (p.M.m12*w.u + p.d) (p.M.m13*w.u + p.f)
  unfold eval Point.directions J K V pair det
  push_cast
  linear_combination h

/-- Convex quadratics attain their maximum at one of the endpoints.
This proof includes singleton intervals. -/
theorem ends {a b x lo hi : ℝ} (ha : 0 ≤ a) (hl : lo ≤ x) (hh : x ≤ hi) :
    a*x^2 - 2*b*x ≤ max (a*lo^2 - 2*b*lo) (a*hi^2 - 2*b*hi) := by
  rcases le_total (a*(x+lo)) (2*b) with h | h
  · apply le_max_of_le_left
    linarith only [mul_le_mul_of_nonneg_left h (sub_nonneg.mpr hl)]
  · apply le_max_of_le_right
    have h' := h.trans (mul_le_mul_of_nonneg_left (add_le_add_right (hl.trans hh) x) ha)
    linarith only [mul_le_mul_of_nonneg_left h' (sub_nonneg.mpr hh)]

end Grothe.Lower.Joint
