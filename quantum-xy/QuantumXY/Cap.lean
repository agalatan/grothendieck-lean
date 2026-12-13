import QuantumXY.Phase

/-! A bound on the amount that one directed edge can charge its vertex.
The endpoint inequalities are cubics. Their interpolation uses only the
concavity of the product of two affine factors with opposite slopes. -/
noncomputable section
namespace QuantumXY

def beta (t : ℝ) : ℝ := (1+t)/2
def band (t : ℝ) : ℝ := 498/1000 + 48/1000 * max (t-45/100) 0
def slope : ℝ := 761/1000

private def Cap (u t h : ℝ) : Prop :=
  (1-2*u)*price u ≤ h*(1-(1+t)*u)

private lemma cap_of_cubic {u t h : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2)
    (ht : t ≤ 1) (hh : 0 ≤ h)
    (hc : (1-2*u)*(γ-2*c+2*γ*u)^2 ≤
      4*base u * (h*(1-(1+t)*u)+γ*(1-2*u))) : Cap u t h := by
  have hn : 0 ≤ 1-(1+t)*u := by nlinarith
  unfold Cap price
  rcases le_total ((γ-2*c+2*γ*u)^2/(4*base u)-γ) 0 with hx | hx
  · rw [max_eq_left hx, mul_zero]
    exact mul_nonneg hh hn
  rw [max_eq_right hx, mul_sub, ← mul_div_assoc]
  apply sub_le_iff_le_add.mpr
  apply (div_le_iff₀ (base_pos u)).mpr
  linarith only [hc]

private lemma cap45 {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    Cap u (45/100) (498/1000) := by
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α
  have h := sq_nonneg (u-2311/10000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

private lemma cap65 {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    Cap u (65/100) (505/1000) := by
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α
  have h := sq_nonneg (u-2486/10000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

private lemma cap78 {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    Cap u (78/100) (536/1000) := by
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
  unfold base c γ α
  have h := sq_nonneg (u-2634/10000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

private lemma interpolate {u p q h k t : ℝ} (hu : 0 ≤ u) (hp : Cap u p h)
    (hq : Cap u q k) (hh : h ≤ k) (hpq : p < q) (hl : p ≤ t) (hr : t ≤ q) :
    Cap u t (h+(k-h)*(t-p)/(q-p)) := by
  have hd := sub_pos.mpr hpq
  have h₁ := mul_le_mul_of_nonneg_left hp (sub_nonneg.mpr hr)
  have h₂ := mul_le_mul_of_nonneg_left hq (sub_nonneg.mpr hl)
  have h₃ := mul_nonneg (mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hr))
    (mul_nonneg (sub_nonneg.mpr hh) hu)
  unfold Cap
  field_simp
  linarith only [h₁, h₂, h₃]

private lemma cap_main {F : ℝ → ℝ} (hf : Phase F) {t u : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 90/100) (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    Cap u t (band t + surplus F t) := by
  have he := surplus_nonneg hf ht (by linarith)
  have hn : 0 ≤ 1-(1+t)*u := by nlinarith
  rcases le_total t (45/100) with h | h
  · have hc := cap45 hu hu'
    unfold Cap at hc ⊢
    unfold band
    rw [max_eq_right (by linarith : t-45/100 ≤ 0)]
    linarith only [hc, mul_nonneg he hn, mul_le_mul_of_nonneg_right h hu]
  unfold band
  rw [max_eq_left (by linarith : 0 ≤ t-45/100)]
  rcases le_total t (65/100) with h₁ | h₁
  · exact (interpolate hu (cap45 hu hu') (cap65 hu hu') (by norm_num)
      (by norm_num) h h₁).trans (mul_le_mul_of_nonneg_right (by norm_num; linarith) hn)
  rcases le_total t (78/100) with h₂ | h₂
  · exact (interpolate hu (cap65 hu hu') (cap78 hu hu') (by norm_num)
      (by norm_num) h₁ h₂).trans (mul_le_mul_of_nonneg_right
        (by norm_num; linarith [line70 hf h₁ h₂]) hn)
  have hc : Cap u (90/100) A := by
    unfold Cap
    have hh := mul_le_mul_of_nonneg_left (price_le u) (by linarith : 0 ≤ 1-2*u)
    unfold A at hh ⊢
    linarith
  exact (interpolate hu (cap78 hu hu') hc (by norm_num [A])
    (by norm_num) h₂ ht').trans (mul_le_mul_of_nonneg_right
      (by norm_num [A]; linarith [line80 hf h₂ (by linarith)]) hn)

/-- Large shares are only possible at vertices with a small price, unless the
Gaussian excess itself is large. The additive term covers approximate vectors. -/
theorem endpoint_cap {F : ℝ → ℝ} (hf : Phase F) {t u a e : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hu : 0 ≤ u) (hu' : u ≤ 1/2)
    (ha : a ≤ 1) (he : 0 ≤ e) (htri : 2*u*(1-beta t*a) ≤ (1-a)+4*e) :
    a * price u ≤ band t + surplus F t + 50*e := by
  rcases le_total t (90/100) with h | h
  · have hd : 1/20 ≤ 1-(1+t)*u := by nlinarith
    have hc := cap_main hf ht h hu hu'
    have h₁ := mul_le_mul_of_nonneg_right htri (price_nonneg u)
    have h₂ := mul_le_mul_of_nonneg_left (price_le u) he
    have h₃ := mul_le_mul_of_nonneg_left hd he
    unfold A at h₂
    unfold beta at h₁
    unfold Cap at hc
    apply le_of_mul_le_mul_right _ (by linarith : 0 < 1-(1+t)*u)
    linarith only [h₁, h₂, h₃, hc, he]
  have h₁ := (mul_le_of_le_one_left (price_nonneg u) ha).trans (price_le u)
  unfold band
  rw [max_eq_left (by linarith : 0 ≤ t-45/100)]
  unfold A at h₁
  linarith [line80 hf (by linarith : 78/100 ≤ t) (by linarith)]

theorem endpoint_mid {t u a e : ℝ} (ht : t ≤ 45/100) (hu : 0 ≤ u) (hu' : u ≤ 1/2)
    (he : 0 ≤ e) (htri : 2*u*(1-beta t*a) ≤ (1-a)+4*e) :
    a * price u ≤ 498/1000 + 50*e := by
  have hd : 1/20 ≤ 1-(1+t)*u := by nlinarith
  have hc := cap45 hu hu'
  have h₁ := mul_le_mul_of_nonneg_right htri (price_nonneg u)
  have h₂ := mul_le_mul_of_nonneg_left (price_le u) he
  have h₃ := mul_le_mul_of_nonneg_left hd he
  unfold A at h₂
  unfold beta at h₁
  unfold Cap at hc
  apply le_of_mul_le_mul_right _ (by linarith : 0 < 1-(1+t)*u)
  linarith only [h₁, h₂, h₃, hc, he, mul_le_mul_of_nonneg_right ht hu]

/-- If two nonnegative numbers are bounded by H and their product by D H m,
then their sum is at most H + D m. -/
theorem pair_cap {x y m H : ℝ} (hm : 0 ≤ m) (hh : 498/1000 ≤ H)
    (hx : x ≤ H) (hy : y ≤ H) (hxy : x*y ≤ A^2*m) :
    x+y ≤ H+slope*m := by
  apply le_of_mul_le_mul_left _ (by linarith : 0 < H)
  unfold A at hxy
  unfold slope
  linarith only [mul_nonneg (sub_nonneg.mpr hx) (sub_nonneg.mpr hy),
    mul_le_mul_of_nonneg_right hh hm, hm, hxy]

end QuantumXY
