-- Grothe/Lower/JointBox.lean
import Grothe.Lower.JointSchur

/-!
# Endpoint bounds for the mixed witness on one rectangle
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint

structure Box where
  t₀ : ℚ
  t₁ : ℚ
  u₀ : ℚ
  u₁ : ℚ

def Box.contains (d : Box) (w : Point) : Prop :=
  d.t₀ ≤ w.t ∧ w.t ≤ d.t₁ ∧ d.u₀ ≤ w.u ∧ w.u ≤ d.u₁

def quad (a b x y : ℚ) : ℚ := max (a*x^2 - 2*b*x) (a*y^2 - 2*b*y)

theorem quad_bound {a b x y : ℚ} {t : ℝ} (ha : 0 ≤ (a : ℝ))
    (hl : (x : ℝ) ≤ t) (hh : t ≤ (y : ℝ)) :
    a*t^2 - 2*(b : ℝ)*t ≤ (quad a b x y : ℝ) := by
  unfold quad
  push_cast
  exact ends ha hl hh

private theorem visible_cost {z q c : ℝ} (hc : 0 < c) (hz : z^2 ≤ 2*q) (b : ℝ) :
    -c*q - 2*b*z ≤ 2*b^2/c := by
  rw [le_div_iff₀ hc]
  linarith only [sq_nonneg (c*z + 2*b), mul_le_mul_of_nonneg_left hz (sq_nonneg c)]

def Plane.upper (p : Plane) (l : ℚ) (b : Bool) (d : Box) : ℚ :=
  let A := factor l b
  let r := reserve l b
  fifth l + fee l b + A*p.J r + 2*(A*p.B)^2 / (rate l + fifth l) +
    quad (1-fifth l) (A*p.L) d.t₀ d.t₁ + A * quad (p.K r) (p.V r) d.u₀ d.u₁

def Plane.accept (p : Plane) (l : ℚ) (b : Bool) (d : Box) (cap : ℚ) : Bool :=
  let r := reserve l b
  chargeOK l b && decide (0 < p.M.m22 + r ∧ 0 < p.det r ∧ 0 ≤ p.K r ∧ p.upper l b d < cap)

theorem Plane.bound {p : Plane} {l cap : ℚ} {b : Bool} {d : Box} {w : Point}
    (hv : Feasible w) (hd : d.contains w) (hp : w.cost ≤ p.eval w)
    (h : p.accept l b d cap = true) : w.value l < cap := by
  simp only [accept, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨hok,ha,hdet,hk,hcap⟩ := h
  obtain ⟨hA,_,_,_,hj,hc,_,_⟩ := charge_facts hok
  have hschur := (sub_le_sub hp le_rfl).trans (p.schur _ ha hdet w)
  have hu := quad_bound (b := p.V (reserve l b)) (Rat.cast_nonneg.mpr hk) hd.2.2.1 hd.2.2.2
  have ht := quad_bound (a := 1-fifth l) (b := factor l b * p.L)
    (by push_cast; exact sub_nonneg.mpr hj) hd.1 hd.2.1
  have hz := visible_cost hc hv.visible (factor l b * (p.B : ℝ))
  refine lt_of_le_of_lt ?_ (Rat.cast_lt.mpr hcap)
  unfold upper
  simp only [Rat.cast_add, Rat.cast_sub, Rat.cast_one, Rat.cast_mul, Rat.cast_div, Rat.cast_pow, Rat.cast_ofNat] at ht ⊢
  linear_combination hv.charge hok + (factor l b : ℝ) * hschur + hz + ht + (factor l b : ℝ) * hu

end Grothe.Lower.Joint
