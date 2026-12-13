import QuantumXY.Cap

/-! Two certificates for the marginal gain. The common denominator depends
affinely on the cross term b uᵢ + a uⱼ, so only its endpoints are needed. -/
noncomputable section
namespace QuantumXY

def charge (t : ℝ) : ℝ := α*(1+t)-1+loss*(1-t)/4
def intercept : ℝ := 2*α-2+loss/2
def gradient : ℝ := 2-loss
def tangent (r t : ℝ) : ℝ := 7/11*(1+r*(2*t-r)/3)
def phaseFloor (t : ℝ) : ℝ :=
  max (tangent 0 t) (max (tangent (-62/100) t) (tangent (62/100) t))
def reward (t : ℝ) : ℝ := boost * phaseFloor t + 2*loss*charge t

private lemma tangent_le (r t : ℝ) : tangent r t ≤ 2/Real.pi * (1+t^2/3) := by
  have hp : (7 : ℝ)/11 ≤ 2/Real.pi :=
    (le_div_iff₀ Real.pi_pos).mpr (by linarith [Real.pi_lt_d4])
  unfold tangent
  linarith only [sq_nonneg (t-r),
    mul_le_mul_of_nonneg_right hp (by positivity : 0 ≤ 1+t^2/3)]

theorem phase_floor (t : ℝ) : phaseFloor t ≤ 2/Real.pi * (1+t^2/3) :=
  max_le (tangent_le _ _) (max_le (tangent_le _ _) (tangent_le _ _))

def ceiling (t m : ℝ) : ℝ := 1+(beta t+1/1000)*m
def width (t m : ℝ) : ℝ := 1+(1-beta t+1/1000)*m
def fixedCost : ℝ := loss*(intercept+gradient/2)
def net (t : ℝ) : ℝ :=
  reward t+loss*gradient*(1-beta t)-fixedCost*(beta t+1/1000)

def cut : ℝ := 45/100

/-- A row of the piecewise affine certificate. The last two coordinates are
lower bounds for 4c plus the angular surplus, and for the paired reward. -/
structure Row where
  t : ℝ
  h : ℝ
  d : ℝ
  w : ℝ
  r : ℝ

namespace Row

def mix (x y : Row) (z : ℝ) : Row :=
  ⟨blend x.t y.t z, blend x.h y.h z, blend x.d y.d z, blend x.w y.w z, blend x.r y.r z⟩

def u (x : Row) : ℝ := beta x.t+1/1000
def v (x : Row) : ℝ := 1-beta x.t+1/1000
def n (x : Row) : ℝ := x.r + loss*gradient*(1-beta x.t) - fixedCost*x.u

/-- The charge for small products is either flat or given by the triangle cap. -/
def q₀ (x : Row) (flat : Bool) : ℝ := if flat then A else x.h
def q₁ (x : Row) (flat : Bool) : ℝ := if flat then A*x.u else x.d

def first (x y : Row) (m : ℝ) : ℝ :=
  (x.w - (A*ceiling x.t m + x.h + x.d*m)/2)*(2*ceiling y.t m-3*m)
    + J*((x.r-loss*gradient)*m-loss*intercept*ceiling x.t m)

def threshold (x y : Row) (f : Bool) : ℝ :=
  (x.w-x.q₀ f)*y.n - x.q₁ f*fixedCost

def second (x y : Row) (f : Bool) (m : ℝ) : ℝ :=
  (x.w-x.q₀ f-x.q₁ f*m)*width y.t m + J*(x.n*m-fixedCost)

/- Coefficients in m of first x y. -/
def a₀ (x : Row) : ℝ := 2*x.w-A-x.h-J*loss*intercept
def a₁ (x y : Row) : ℝ :=
  (x.w-(A+x.h)/2)*(2*y.u-3) - A*x.u-x.d + J*(x.r-loss*gradient-loss*intercept*x.u)
def a₂ (x y : Row) : ℝ := (A*x.u+x.d)*(3-2*y.u)/2

/-- The two diagonal tests and one symmetrized cross test are the three
quadratic Bernstein coefficients in the interpolation variable. -/
def Test (x y : Row) (f : Bool) : Prop :=
  0 < x.a₂ y + y.a₂ x ∧
  (x.a₁ y + y.a₁ x)^2 ≤ 4*(x.a₂ y + y.a₂ x)*(x.a₀+y.a₀) ∧
  fixedCost ≤ x.n*cut ∧
  0 ≤ threshold x y f + threshold y x f ∧
  0 ≤ second x y f cut + second y x f cut ∧
  0 ≤ second x y true cut + second y x true cut ∧
  0 ≤ second x y true 1 + second y x true 1

def Checks (x y : Row) (f : Bool) : Prop := Test x x f ∧ Test x y f ∧ Test y y f

def Valid (x : Row) (f : Bool) : Prop :=
  (∀ m : ℝ, 0 ≤ first x x m) ∧ fixedCost ≤ x.n*cut ∧
  0 ≤ threshold x x f ∧ 0 ≤ second x x f cut ∧
  0 ≤ second x x true cut ∧ 0 ≤ second x x true 1

private lemma quad {a b d : ℝ} (ha : 0 < a) (h : b^2 ≤ 4*a*d) (m : ℝ) :
    0 ≤ d+b*m+a*m^2 := by
  apply nonneg_of_mul_nonneg_right _ ha
  linarith only [sq_nonneg (2*a*m+b), h]

private lemma first_cross {x y : Row} {f : Bool} (h : Test x y f) (m : ℝ) :
    0 ≤ first x y m + first y x m := by
  refine (quad h.1 h.2.1 m).trans ?_
  unfold first a₀ a₁ a₂ u ceiling
  exact le_of_eq (by ring)

private lemma bern {a b c z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (ha : 0 ≤ a+a)
    (hb : 0 ≤ b) (hc : 0 ≤ c+c) :
    0 ≤ (1-z)^2*a+(1-z)*z*b+z^2*c :=
  add_nonneg (add_nonneg (mul_nonneg (sq_nonneg _) (by linarith only [ha]))
    (mul_nonneg (mul_nonneg (sub_nonneg.mpr hz') hz) hb))
    (mul_nonneg (sq_nonneg _) (by linarith only [hc]))

set_option maxHeartbeats 1500000 in
theorem first_poly {x y : Row} {f : Bool} (h : Checks x y f) {z : ℝ}
    (hz : 0 ≤ z) (hz' : z ≤ 1) (m : ℝ) :
    0 ≤ first (mix x y z) (mix x y z) m := by
  refine (bern hz hz' (first_cross h.1 m) (first_cross h.2.1 m) (first_cross h.2.2 m)).trans ?_
  simp only [first, mix, blend, ceiling, beta]
  exact le_of_eq (by ring)

set_option maxHeartbeats 1500000 in
private lemma threshold_mix {x y : Row} {f : Bool} (h : Checks x y f) {z : ℝ}
    (hz : 0 ≤ z) (hz' : z ≤ 1) : 0 ≤ threshold (mix x y z) (mix x y z) f := by
  refine (bern hz hz' h.1.2.2.2.1 h.2.1.2.2.2.1 h.2.2.2.2.2.1).trans ?_
  cases f <;> simp only [threshold, mix, q₀, q₁, n, u, beta, blend, Bool.false_eq_true,
    ite_false, ite_true] <;> exact le_of_eq (by ring)

set_option maxHeartbeats 1500000 in
private lemma second_mix {x y : Row} {f : Bool} {z m : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1)
    (h₁ : 0 ≤ second x x f m + second x x f m)
    (h₂ : 0 ≤ second x y f m + second y x f m)
    (h₃ : 0 ≤ second y y f m + second y y f m) :
    0 ≤ second (mix x y z) (mix x y z) f m := by
  refine (bern hz hz' h₁ h₂ h₃).trans ?_
  cases f <;> simp only [second, mix, q₀, q₁, n, u, width, beta, blend, Bool.false_eq_true,
    ite_false, ite_true] <;> exact le_of_eq (by ring)

lemma valid_mix {x y : Row} {f : Bool} (h : Checks x y f) {z : ℝ}
    (hz : 0 ≤ z) (hz' : z ≤ 1) : Valid (mix x y z) f := by
  have hc := h
  obtain ⟨⟨_,_,a,_,b,d,e⟩,⟨_,_,_,_,b',d',e'⟩,⟨_,_,a'',_,b'',d'',e''⟩⟩ := h
  refine ⟨first_poly hc hz hz', ?_, threshold_mix hc hz hz', second_mix hz hz' b b' b'',
    second_mix hz hz' d d' d'', second_mix hz hz' e e' e''⟩
  have ha := blend_mono hz hz' a a''
  rw [blend_const] at ha
  refine ha.trans ?_
  simp only [mix, n, u, beta, blend]
  exact le_of_eq (by ring)

end Row
end QuantumXY
