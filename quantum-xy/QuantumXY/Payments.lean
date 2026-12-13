import QuantumXY.Polynomials

/-! Payment of the upper cross-term endpoint. For a fixed angle the payment
polynomial is concave in the share product on each side of the cut. -/
noncomputable section
namespace QuantumXY.Row

lemma width_ge {t m : ℝ} (ht' : t ≤ 1) (hm : 0 ≤ m) : 1 ≤ width t m := by
  unfold width beta
  linarith only [mul_nonneg (by linarith : 0 ≤ 1-(1+t)/2+1/1000) hm]

private lemma slope_nonneg {x : Row} (ht : -1 ≤ x.t) (hd : 0 ≤ x.d) (f : Bool) :
    0 ≤ x.q₁ f := by
  cases f
  · exact hd
  · change 0 ≤ A*x.u
    unfold A u beta
    linarith

private lemma between {x : Row} {f : Bool} {p q m : ℝ}
    (ht : -1 ≤ x.t) (ht' : x.t ≤ 1) (hd : 0 ≤ x.d)
    (hl : p ≤ m) (hr : m ≤ q) (hp : 0 ≤ x.second x f p) (hq : 0 ≤ x.second x f q) :
    0 ≤ x.second x f m := by
  rcases (hl.trans hr).eq_or_lt with h | h
  · rwa [le_antisymm (hr.trans h.ge) hl]
  apply nonneg_of_mul_nonneg_right _ (sub_pos.mpr h)
  have he := mul_nonneg (mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hr))
    (mul_nonneg (slope_nonneg ht hd f) (by unfold beta; linarith : 0 ≤ 1-beta x.t+1/1000))
  have h₁ := mul_nonneg (sub_nonneg.mpr hr) hp
  have h₂ := mul_nonneg (sub_nonneg.mpr hl) hq
  unfold second width at h₁ h₂ ⊢
  linarith only [h₁, h₂, mul_nonneg (sub_nonneg.mpr h.le) he]

private lemma by_gain {x : Row} {f : Bool} {m G : ℝ} (ht' : x.t ≤ 1) (hm : 0 ≤ m)
    (hp : x.n*m-fixedCost ≤ width x.t m*G) (hs : 0 ≤ x.second x f m) :
    x.q₀ f + x.q₁ f*m ≤ x.w+J*G := by
  apply le_of_mul_le_mul_right _ (by linarith [width_ge ht' hm] : 0 < width x.t m)
  unfold second at hs
  linarith only [hs, mul_le_mul_of_nonneg_left hp (by norm_num [J,c] : 0 ≤ J)]

/-- Above the cut the uniform price always suffices. -/
theorem large_product {x : Row} {f : Bool} (h : Valid x f) {m G : ℝ}
    (ht : -1 ≤ x.t) (ht' : x.t ≤ 1) (hd : 0 ≤ x.d)
    (hm : cut ≤ m) (hm' : m ≤ 1) (hp : x.n*m-fixedCost ≤ width x.t m*G) :
    A*ceiling x.t m ≤ x.w+J*G := by
  have h₁ := between ht ht' hd hm hm' h.2.2.2.2.1 h.2.2.2.2.2
  have h₂ := by_gain ht' ((by norm_num [cut] : 0 ≤ cut).trans hm) hp h₁
  change A + A*x.u*m ≤ _ at h₂
  unfold u at h₂
  unfold ceiling
  linarith only [h₂]

/-- At small products no gain is needed until n m reaches the fixed charge.
After that crossing use concavity up to the cut. -/
lemma small_product {x : Row} {f : Bool} (h : Valid x f) {m G : ℝ}
    (ht : -1 ≤ x.t) (ht' : x.t ≤ 1) (hd : 0 ≤ x.d)
    (hm : 0 ≤ m) (hm' : m ≤ cut) (hg : 0 ≤ G)
    (hp : x.n*m-fixedCost ≤ width x.t m*G) :
    x.q₀ f + x.q₁ f*m ≤ x.w+J*G := by
  have hc := h.2.1
  have hb : 0 < fixedCost := by norm_num [fixedCost, intercept, gradient, α, loss]
  have hn : 0 < x.n := by unfold cut at hc; linarith
  let p := fixedCost/x.n
  have hp0 : 0 ≤ p := div_nonneg hb.le hn.le
  have hpn : x.n*p = fixedCost := mul_div_cancel₀ _ hn.ne'
  have hpp : x.q₀ f + x.q₁ f*p ≤ x.w := by
    have hh := h.2.2.1
    unfold threshold at hh
    apply le_of_mul_le_mul_right _ hn
    linarith only [hh, congrArg (x.q₁ f * ·) hpn]
  rcases le_total m p with hl | hl
  · linarith only [hpp, mul_le_mul_of_nonneg_left hl (slope_nonneg ht hd f),
      mul_nonneg (by norm_num [J,c] : 0 ≤ J) hg]
  have hs : 0 ≤ x.second x f p := by
    unfold second
    rw [hpn, sub_self, mul_zero, add_zero]
    exact mul_nonneg (by linarith only [hpp]) (by linarith [width_ge ht' hp0])
  exact by_gain ht' hm hp (between ht ht' hd hl hm' hs h.2.2.2.1)

end QuantumXY.Row
