import QuantumXY.Phase

/-! A bound on the amount that one directed edge can charge its vertex.
The endpoint inequalities are cubics. Their interpolation uses only the
concavity of the product of two affine factors with opposite slopes. -/
noncomputable section
namespace QuantumXY

def beta (t : ℝ) : ℝ := (1+t)/2
def Cap (u t h : ℝ) : Prop :=
  (1-2*u)*price u ≤ h*(1-(1+t)*u)

private lemma cap_of_cubic {u t h : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2)
    (ht : t ≤ 1) (hh : 0 ≤ h)
    (hc : (1-2*u)*(2*c-2*γ+L*(1-2*u))^2 ≤
      4*base u * (h*(1-(1+t)*u)+L*(1-2*u))) : Cap u t h := by
  have hn : 0 ≤ 1-(1+t)*u := by nlinarith
  unfold Cap price
  rcases le_total ((2*c-2*γ+L*(1-2*u))^2/(4*base u)-L) 0 with hx | hx
  · rw [max_eq_left hx, mul_zero]
    exact mul_nonneg hh hn
  rw [max_eq_right hx, mul_sub, ← mul_div_assoc]
  apply sub_le_iff_le_add.mpr
  apply (div_le_iff₀ (base_pos u)).mpr
  linarith only [hc]

/-- A cap valid uniformly in the vertex dual variable. -/
def Knot (t h : ℝ) : Prop := ∀ u : ℝ, 0 ≤ u → u ≤ 1/2 → Cap u t h

theorem knot_top {t : ℝ} (ht : t ≤ 1) : Knot t A := by
  intro u hu hu'
  unfold Cap
  have hh := mul_le_mul_of_nonneg_left (price_le u) (by linarith : 0 ≤ 1-2*u)
  unfold A at hh ⊢
  linarith only [hh, mul_le_mul_of_nonneg_right ht hu]

lemma knot58 : Knot (58/100) (49/100) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-25467/100000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot64 : Knot (64/100) (503/1000) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-25973/100000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot70 : Knot (70/100) (5175/10000) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-26558/100000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot78 : Knot (78/100) (539/1000) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-27514/100000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot86 : Knot (86/100) (565/1000) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-28800/100000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot_low {p : ℝ} (hp : p ≤ 58/100) : Knot p (49/100) := by
  intro u hu hu'
  have hc := knot58 u hu hu'
  unfold Cap at hc ⊢
  linarith only [hc, mul_le_mul_of_nonneg_right hp hu]

def blend (p q z : ℝ) : ℝ := (1-z)*p+z*q

lemma blend_mono {p q x y z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (hp : p ≤ x) (hq : q ≤ y) :
    blend p q z ≤ blend x y z :=
  add_le_add (mul_le_mul_of_nonneg_left hp (sub_nonneg.mpr hz')) (mul_le_mul_of_nonneg_left hq hz)

lemma blend_const (p z : ℝ) : blend p p z = p := by unfold blend; ring

lemma blend_bounds {p q z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (hp : p ≤ q) :
    p ≤ blend p q z ∧ blend p q z ≤ q := by
  constructor
  · simpa only [blend_const] using blend_mono hz hz' (le_refl p) hp
  · simpa only [blend_const] using blend_mono hz hz' hp (le_refl q)

/-- Oppositely ordered affine factors have a concave product. -/
lemma blend_product {p q x y z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (hp : p ≤ q) (hx : y ≤ x) :
    blend (p*x) (q*y) z ≤ blend p q z * blend x y z := by
  unfold blend
  linarith only [mul_nonneg (mul_nonneg hz (sub_nonneg.mpr hz'))
    (mul_nonneg (sub_nonneg.mpr hp) (sub_nonneg.mpr hx))]

lemma knot_blend {p q h k z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (hpq : p ≤ q) (hh : h ≤ k)
    (hp : Knot p h) (hq : Knot q k) : Knot (blend p q z) (blend h k z) := by
  intro u hu hu'
  have h₁ := blend_mono hz hz' (hp u hu hu') (hq u hu hu')
  rw [blend_const] at h₁
  refine h₁.trans ?_
  have h₂ : 1-(1+q)*u ≤ 1-(1+p)*u := by linarith only [mul_le_mul_of_nonneg_right hpq hu]
  refine (blend_product hz hz' hh h₂).trans ?_
  unfold blend
  exact le_of_eq (by ring)

/-- Away from t = 1 the triangle inequality loses at most 400 e.
At the last two knots the uniform price already suffices. -/
theorem endpoint_cap {t H u a e : ℝ} (hc : Knot t H) (h : t ≤ 98/100 ∨ A ≤ H)
    (hu : 0 ≤ u) (hu' : u ≤ 1/2) (ha : a ≤ 1) (he : 0 ≤ e)
    (htri : 2*u*(1-beta t*a) ≤ (1-a)+4*e) :
    a * price u ≤ H + 400*e := by
  rcases h with ht | hH
  · have hd : 1/100 ≤ 1-(1+t)*u := by nlinarith
    have hc' := hc u hu hu'
    have h₁ := mul_le_mul_of_nonneg_right htri (price_nonneg u)
    have h₂ := mul_le_mul_of_nonneg_left (price_le u) he
    have h₃ := mul_le_mul_of_nonneg_left hd he
    unfold A at h₂
    unfold beta at h₁
    unfold Cap at hc'
    apply le_of_mul_le_mul_right _ (by linarith : 0 < 1-(1+t)*u)
    linarith only [h₁, h₂, h₃, hc', he]
  exact ((mul_le_of_le_one_left (price_nonneg u) ha).trans
    ((price_le u).trans hH)).trans (by linarith)

/-- Two endpoint caps and a bound on the product give a bound on the sum. -/
theorem pair_cap {x y m H D η : ℝ} (hm : 0 ≤ m) (hh : 0 < H) (hd : 0 ≤ D)
    (hη : 0 ≤ η) (hHD : A^2 ≤ H*D)
    (hx : x ≤ H+η) (hy : y ≤ H+η) (hxy : x*y ≤ A^2*m) :
    x+y ≤ H+D*m+η := by
  apply le_of_mul_le_mul_left _ (by linarith : 0 < H+η)
  linarith only [mul_nonneg (sub_nonneg.mpr hx) (sub_nonneg.mpr hy),
    mul_le_mul_of_nonneg_right hHD hm, mul_nonneg (mul_nonneg hη hd) hm, hxy]

end QuantumXY
