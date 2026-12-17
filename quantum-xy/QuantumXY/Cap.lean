import QuantumXY.Phase

/-! A bound on the amount that one directed edge can charge its vertex.
The endpoint inequalities are cubics. Their interpolation uses only the
concavity of the product of two affine factors with opposite slopes. -/
noncomputable section
namespace QuantumXY

def beta (t : ℝ) : ℝ := (1+t)/2
def Cap (u t h s : ℝ) : Prop :=
  (1-2*u)*(price u+s) ≤ h*(1-(1+t)*u)

/-- A shifted price lets both endpoint inequalities pay for part of the
fixed charge in the matching score. -/
def Knot (t h s : ℝ) : Prop := ∀ u : ℝ, 0 ≤ u → u ≤ 1/2 → Cap u t h s

lemma cap_of_cubic {u t h s : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2)
    (ht : t ≤ 1) (hh : 0 ≤ h) (hs : s ≤ h)
    (hc : (1-2*u)*(2*c-2*γ+L*(1-2*u))^2 ≤
      4*base u * (h*(1-(1+t)*u)+(L-s)*(1-2*u))) : Cap u t h s := by
  unfold Cap price
  rcases le_total ((2*c-2*γ+L*(1-2*u))^2/(4*base u)-L) 0 with hx | hx
  · rw [max_eq_left hx]
    linarith only [mul_le_mul_of_nonneg_right hs (show 0 ≤ 1-2*u by linarith),
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right ht hu) hh]
  rw [max_eq_right hx, mul_add, mul_sub, ← mul_div_assoc]
  have h := (div_le_iff₀ (base_pos u)).mpr
    (show (1-2*u)*(2*c-2*γ+L*(1-2*u))^2 ≤
      (h*(1-(1+t)*u)+(L-s)*(1-2*u))*(4*base u) by linarith only [hc])
  linarith only [h]

theorem knot_top {t h s : ℝ} (ht : t ≤ 1) (hh : 0 ≤ h) (hs : A+s ≤ h) :
    Knot t h s := by
  intro u hu hu'
  unfold Cap
  linarith only [mul_le_mul_of_nonneg_left (show price u+s ≤ h by linarith [price_le u])
    (show 0 ≤ 1-2*u by linarith),
    mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right ht hu) hh]

/-- A second affine bound for the vertex price, used only inside a product. -/
def roof (u : ℝ) : ℝ := 70237/100000 - 193/1000*u

lemma price_roof {u : ℝ} (hu' : u ≤ 1/2) : price u ≤ roof u := by
  refine max_le (by unfold roof; linarith) (sub_le_iff_le_add.mpr
    ((div_le_iff₀ (base_pos u)).mpr ?_))
  unfold base c γ α L roof
  have h := sq_nonneg (u-3749282/10000000)
  linarith only [hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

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

lemma knot_blend {p q h k s r z : ℝ} (hz : 0 ≤ z) (hz' : z ≤ 1) (hpq : p ≤ q) (hh : h ≤ k)
    (hp : Knot p h s) (hq : Knot q k r) : Knot (blend p q z) (blend h k z) (blend s r z) := by
  intro u hu hu'
  have h₁ := blend_mono hz hz' (hp u hu hu') (hq u hu hu')
  have h₂ : 1-(1+q)*u ≤ 1-(1+p)*u := by linarith only [mul_le_mul_of_nonneg_right hpq hu]
  have h₃ := h₁.trans (blend_product hz hz' hh h₂)
  unfold Cap blend
  unfold blend at h₃
  linarith only [h₃]

/-- Away from t = 1 the triangle inequality loses at most 400 e.
At the last two knots the uniform price already suffices. -/
theorem endpoint_cap {t H s u a e : ℝ} (hc : Knot t H s) (h : t ≤ 98/100 ∨ A+s ≤ H)
    (hs : 0 ≤ s) (hs' : s ≤ 3/10)
    (hu : 0 ≤ u) (hu' : u ≤ 1/2) (ha : a ≤ 1) (he : 0 ≤ e)
    (htri : 2*u*(1-beta t*a) ≤ (1-a)+4*e) :
    a * (price u+s) ≤ H + 400*e := by
  have hn := add_nonneg (price_nonneg u) hs
  rcases h with ht | hH
  · have hd : 1/100 ≤ 1-(1+t)*u := by nlinarith
    have hc' := hc u hu hu'
    have h₁ := mul_le_mul_of_nonneg_right htri hn
    have h₂ := mul_le_mul_of_nonneg_left (price_le u) he
    have h₃ := mul_le_mul_of_nonneg_left hd he
    unfold A at h₂
    unfold beta at h₁
    unfold Cap at hc'
    apply le_of_mul_le_mul_right _ (by linarith : 0 < 1-(1+t)*u)
    linarith only [h₁, h₂, h₃, hc', he, mul_le_mul_of_nonneg_left hs' he]
  exact ((mul_le_of_le_one_left hn ha).trans
    (show price u+s ≤ H by linarith [price_le u])).trans (by linarith)

/-- Two endpoint caps and a bound on the product give a bound on the sum. -/
theorem pair_cap {x y m H D η : ℝ} (hm : 0 ≤ m) (hh : 0 < H) (hd : 0 ≤ D)
    (hη : 0 ≤ η) (hx : x ≤ H+η) (hy : y ≤ H+η) (hxy : x*y ≤ H*D*m) :
    x+y ≤ H+D*m+η := by
  apply le_of_mul_le_mul_left _ (by linarith : 0 < H+η)
  linarith only [mul_nonneg (sub_nonneg.mpr hx) (sub_nonneg.mpr hy),
    mul_nonneg (mul_nonneg hη hd) hm, hxy]

end QuantumXY
