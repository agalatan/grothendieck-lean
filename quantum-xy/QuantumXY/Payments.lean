import QuantumXY.Polynomials

/-! Payment at zero gain. Shift the price by the fixed charge times the
multiplier. An affine roof on the price controls the product of the shifted
prices while retaining both endpoint variables. -/
noncomputable section
namespace QuantumXY.Row

def factor (x : Row) (u : ℝ) : ℝ := x.rSmall + smallLoss*smallGradient*(1-(1+x.t)*u)
def square (x : Row) (u : ℝ) : Prop :=
  (roof u + x.l*fixedCost)^2 ≤ x.factor u * (x.v*x.l)

def Tilt (x : Row) : Prop :=
  0 < x.v ∧ x.v ≤ x.w ∧ Knot x.t x.v (x.l*fixedCost) ∧
  (x.t ≤ 98/100 ∨ A+x.l*fixedCost ≤ x.v) ∧ x.square 0 ∧ x.square (1/2)

def Ordered (x y : Row) : Prop :=
  x.v ≤ y.v ∧ y.l ≤ x.l ∧ y.v*y.l ≤ x.v*x.l ∧
  (y.t ≤ 98/100 ∨ (A+x.l*fixedCost ≤ x.v ∧ A+y.l*fixedCost ≤ y.v)) ∧
  0 ≤ x.factor 0 ∧ x.factor 0 ≤ y.factor 0 ∧
  0 ≤ x.factor (1/2) ∧ x.factor (1/2) ≤ y.factor (1/2)

private lemma square_blend {x y : Row} {z u : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (h : Ordered x y)
    (ha : 0 ≤ x.factor u) (hb : x.factor u ≤ y.factor u)
    (hp : x.square u) (hq : y.square u) : (mix x y z).square u := by
  have hh := (blend_mono hz hz' hp hq).trans (blend_product hz hz' hb h.2.2.1)
  have hn := ha.trans (blend_bounds hz hz' hb).1
  have hi := hh.trans (mul_le_mul_of_nonneg_left (blend_product hz hz' h.1 h.2.1) hn)
  unfold square
  simp only [factor, mix, blend] at hi ⊢
  linarith only [hi, mul_nonneg (mul_nonneg hz (sub_nonneg.mpr hz'))
    (sq_nonneg (x.l*fixedCost-y.l*fixedCost))]

lemma tilt_blend {x y : Row} {z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (ht : x.t ≤ y.t)
    (hp : Tilt x) (hq : Tilt y) (h : Ordered x y) : Tilt (mix x y z) := by
  obtain ⟨a,b,c₁,_,d,e⟩ := hp
  obtain ⟨_,b',c₁',_,d',e'⟩ := hq
  have ⟨hv,_,_,hr,ha,hb,hc,hd⟩ := h
  refine ⟨a.trans_le (blend_bounds hz hz' hv).1, blend_mono hz hz' b b', ?_, ?_,
    square_blend hz hz' h ha hb d d', square_blend hz hz' h hc hd e e'⟩
  · have hh := knot_blend hz hz' ht hv c₁ c₁'
    rw [show blend (x.l*fixedCost) (y.l*fixedCost) z = blend x.l y.l z * fixedCost by
      unfold blend; ring] at hh
    exact hh
  · rcases hr with hr | hr
    · exact Or.inl ((blend_bounds hz hz' ht).2.trans hr)
    right
    have hh := blend_mono hz hz' hr.1 hr.2
    simp only [mix,blend] at hh ⊢
    linarith only [hh]

theorem price_square {x : Row} (h : Tilt x) (hl : 0 ≤ x.l)
    {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    (price u + x.l*fixedCost)^2 ≤ x.factor u * (x.v*x.l) := by
  have hc : 0 ≤ fixedCost := by norm_num [fixedCost,smallLoss,smallIntercept,smallGradient,α]
  refine (pow_le_pow_left₀ (add_nonneg (price_nonneg _) (mul_nonneg hl hc))
    (add_le_add_left (price_roof hu') _) 2).trans ?_
  have hi := blend_mono (by linarith : 0 ≤ 2*u) (by linarith : 2*u ≤ 1)
    h.2.2.2.2.1 h.2.2.2.2.2
  unfold blend roof factor at hi
  unfold roof factor
  linarith only [hi, mul_nonneg hu (sub_nonneg.mpr hu')]

theorem price_product {x : Row} (h : Tilt x) (hl : 0 ≤ x.l)
    {u v : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2) (hv : 0 ≤ v) (hv' : v ≤ 1/2) :
    (price u + x.l*fixedCost)*(price v + x.l*fixedCost) ≤
      x.v*(x.l*(x.rSmall+smallLoss*smallGradient*(1-beta x.t*(u+v)))) := by
  have a := price_square h hl hu hu'
  have b := price_square h hl hv hv'
  unfold factor at a b
  unfold beta
  linarith only [a, b, sq_nonneg (price u-price v)]

end QuantumXY.Row
