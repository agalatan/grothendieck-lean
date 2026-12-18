import QuantumXY.Cap

/-! Two certificates for the marginal gain. The common denominator depends
affinely on the cross term b uᵢ + a uⱼ, so only its endpoints are needed. -/
noncomputable section
namespace QuantumXY

def charge (t : ℝ) : ℝ := α*(1+t)-1+loss*(1-t)/4
def intercept : ℝ := 2*α-2+loss/2
def gradient : ℝ := 2-loss
def smallCharge (t : ℝ) : ℝ := α*(1+t)-1+smallLoss*(1-t)/4
def smallIntercept : ℝ := 2*α-2+smallLoss/2
def smallGradient : ℝ := 2-smallLoss
def tangent (r t : ℝ) : ℝ :=
  6366/10000*(1+r*(2*t-r)/3 + 4/45*r^3*(4*t-3*r) + 64/1575*r^5*(6*t-5*r))
def phaseFloor (t : ℝ) : ℝ :=
  max (tangent 0 t) (max (tangent (-3/5) t) (tangent (3/5) t))
def reward (t : ℝ) : ℝ := boost * phaseFloor t + 2*loss*charge t

private lemma tangent_le (r t : ℝ) :
    tangent r t ≤ 2/Real.pi * (1+t^2/3+4/45*t^4+64/1575*t^6) := by
  have hp : (6366 : ℝ)/10000 ≤ 2/Real.pi :=
    (le_div_iff₀ Real.pi_pos).mpr (by linarith [Real.pi_lt_d20])
  have h₄ : r^3*(4*t-3*r) ≤ t^4 := by
    linarith only [sq_nonneg (t^2-r^2), mul_nonneg (sq_nonneg r) (sq_nonneg (t-r))]
  have h₆ : r^5*(6*t-5*r) ≤ t^6 := by
    linarith only [mul_nonneg (sq_nonneg (t^2-r^2)) (show 0 ≤ t^2+2*r^2 by positivity),
      mul_nonneg (show 0 ≤ r^4 by positivity) (sq_nonneg (t-r))]
  unfold tangent
  linarith only [sq_nonneg (t-r), h₄, h₆,
    mul_le_mul_of_nonneg_right hp (by positivity : 0 ≤ 1+t^2/3+4/45*t^4+64/1575*t^6)]

theorem phase_floor (t : ℝ) :
    phaseFloor t ≤ 2/Real.pi * (1+t^2/3+4/45*t^4+64/1575*t^6) :=
  max_le (tangent_le _ _) (max_le (tangent_le _ _) (tangent_le _ _))

def smallReward (t : ℝ) : ℝ := smallBoost * phaseFloor t + 2*smallLoss*smallCharge t

def ceiling (t m : ℝ) : ℝ := 1+(beta t+1/1000)*m
def fixedCost : ℝ := smallLoss*(smallIntercept+smallGradient/2)
def pivot : ℝ := loss*gradient/2
def levy : ℝ := loss*(intercept+gradient)

/-- The multipliers l and j pay the zero-gain and pivot inequalities.
The shifted endpoint cap uses the smaller budget v. -/
structure Row where
  t : ℝ
  h : ℝ
  d : ℝ
  w : ℝ
  r : ℝ
  rSmall : ℝ
  l : ℝ
  j : ℝ
  v : ℝ

namespace Row

def mix (x y : Row) (z : ℝ) : Row :=
  ⟨blend x.t y.t z, blend x.h y.h z, blend x.d y.d z, blend x.w y.w z, blend x.r y.r z,
    blend x.rSmall y.rSmall z, blend x.l y.l z, blend x.j y.j z, blend x.v y.v z⟩

def u (x : Row) : ℝ := beta x.t+1/1000
def n (x : Row) : ℝ := x.rSmall + smallLoss*smallGradient*(1-beta x.t) - fixedCost*x.u
def slope (x : Row) : ℝ := x.r + pivot - levy*x.u
def cost (x : Row) (low : Bool) : ℝ := if low then (A+x.h)/2 else x.h
def rate (x : Row) (low : Bool) : ℝ := if low then (A*x.u+x.d)/2 else x.d

def first (x y : Row) (m : ℝ) : ℝ :=
  (x.w - (A*ceiling x.t m + x.h + x.d*m)/2)*(2*ceiling y.t m-3*m)
    + J*((x.r-loss*gradient)*m-loss*intercept*ceiling x.t m)

def a₀ (x : Row) : ℝ := 2*x.w-A-x.h-J*loss*intercept
def a₁ (x y : Row) : ℝ :=
  (x.w-(A+x.h)/2)*(2*y.u-3) - A*x.u-x.d + J*(x.r-loss*gradient-loss*intercept*x.u)
def a₂ (x y : Row) : ℝ := (A*x.u+x.d)*(3-2*y.u)/2

def Test (x y : Row) : Prop :=
  0 < x.a₂ y + y.a₂ x ∧
  (x.a₁ y + y.a₁ x)^2 ≤ 4*(x.a₂ y + y.a₂ x)*(x.a₀+y.a₀)

def Anti (a b p q : ℝ) : Prop := 0 ≤ (a-b)*(q-p)

/-- Linear budgets at the two gain endpoints. Below t = 0.30 the
average cap works at both endpoints. Elsewhere we shift the price. -/
def Budgets (x : Row) (f : Bool) : Prop :=
  0 ≤ x.l ∧ x.l ≤ x.j ∧ x.j ≤ 5 ∧
  x.cost f + x.j*levy ≤ x.w+J*pivot ∧ x.rate f ≤ x.j*x.slope ∧
  (f = true → x.cost f + x.l*fixedCost ≤ x.w ∧ x.rate f ≤ x.l*x.n)

def Checks (x y : Row) (f : Bool) : Prop :=
  Test x x ∧ Test x y ∧ Test y y ∧ Budgets x f ∧ Budgets y f ∧
  Anti x.j y.j x.slope y.slope ∧ (f = true → Anti x.l y.l x.n y.n)

def Valid (x : Row) (f : Bool) : Prop := (∀ m : ℝ, 0 ≤ first x x m) ∧ Budgets x f

private lemma quad {a b d : ℝ} (ha : 0 < a) (h : b^2 ≤ 4*a*d) (m : ℝ) :
    0 ≤ d+b*m+a*m^2 := by
  apply nonneg_of_mul_nonneg_right _ ha
  linarith only [sq_nonneg (2*a*m+b), h]

private lemma first_cross {x y : Row} (h : Test x y) (m : ℝ) :
    0 ≤ first x y m + first y x m := by
  refine (quad h.1 h.2 m).trans ?_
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
  refine (bern hz hz' (first_cross h.1 m) (first_cross h.2.1 m) (first_cross h.2.2.1 m)).trans ?_
  simp only [first, mix, blend, ceiling, beta]
  exact le_of_eq (by ring)

private lemma mix_rate {a b p q d e z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (ha : Anti a b p q)
    (hx : d ≤ a*p) (hy : e ≤ b*q) : blend d e z ≤ blend a b z * blend p q z := by
  refine (blend_mono hz hz' hx hy).trans ?_
  unfold Anti at ha
  unfold blend
  linarith only [mul_nonneg (mul_nonneg hz (sub_nonneg.mpr hz')) ha]

private lemma mix_cost (x y : Row) (z : ℝ) (f : Bool) :
    (mix x y z).cost f = blend (x.cost f) (y.cost f) z ∧
    (mix x y z).rate f = blend (x.rate f) (y.rate f) z := by
  cases f <;> simp [cost, rate, u, beta, mix, blend]
  constructor <;> ring

lemma valid_mix {x y : Row} {f : Bool} (h : Checks x y f) {z : ℝ}
    (hz : 0 ≤ z) (hz' : z ≤ 1) : Valid (mix x y z) f := by
  refine ⟨first_poly h hz hz', ?_⟩
  obtain ⟨_,_,_,⟨a,b,c₁,d,e,g⟩,⟨a',b',c₁',d',e',g'⟩,hj,hl⟩ := h
  obtain ⟨hc,hr⟩ := mix_cost x y z f
  unfold Budgets
  rw [hc, hr]
  refine ⟨?_, blend_mono hz hz' b b', ?_, ?_, ?_, ?_⟩
  · simpa only [mix,blend_const] using blend_mono hz hz' a a'
  · simpa only [mix,blend_const] using blend_mono hz hz' c₁ c₁'
  · have hh := blend_mono hz hz' d d'
    simp only [mix, blend] at hh ⊢
    linarith only [hh]
  · refine (mix_rate hz hz' hj e e').trans ?_
    simp only [mix, blend, slope, u, beta]
    exact le_of_eq (by ring)
  · intro hf
    have hh := blend_mono hz hz' (g hf).1 (g' hf).1
    constructor
    · simp only [mix, blend] at hh ⊢
      linarith only [hh]
    refine (mix_rate hz hz' (hl hf) (g hf).2 (g' hf).2).trans ?_
    simp only [mix, blend, n, u, beta]
    exact le_of_eq (by ring)

end Row
end QuantumXY
