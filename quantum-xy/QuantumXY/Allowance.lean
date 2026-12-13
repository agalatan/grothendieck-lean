import QuantumXY.Polynomials

/-! Payment of the edge contribution, including perturbations of the SDP.
The lower endpoint of the cross term pays the uniform price. The upper
endpoint also uses the individual price caps for small products. -/
noncomputable section
namespace QuantumXY

private def lower (t : ℝ) : ℝ := 20335/100000 + 1088/10000*t

private lemma net_lower {t : ℝ} (ht : 0 ≤ t) : lower t ≤ net t := by
  have h : tangent (62/100) t ≤ phaseFloor t :=
    (le_max_right _ _).trans (le_max_right _ _)
  unfold tangent at h
  unfold lower net reward fixedCost charge beta gradient intercept boost loss α
  linarith only [h, ht]

private lemma width_ge {t m : ℝ} (ht' : t ≤ 1) (hm : 0 ≤ m) : 1 ≤ width t m := by
  unfold width beta
  nlinarith only [mul_nonneg (by linarith : 0 ≤ 1-(1+t)/2+1/1000) hm]

private lemma small_high {t m G : ℝ}
    (ht : 45/100 ≤ t) (ht' : t ≤ 1) (hm : 0 ≤ m) (hm' : m ≤ 2/5)
    (hg : 0 ≤ G) (hp : net t*m-fixedCost ≤ width t m*G) :
    band t + slope*m ≤ 4*c+J*G := by
  have hn := net_lower (show 0 ≤ t by linarith)
  have hc : slope*fixedCost ≤ (4*c-band t)*lower t := by
    unfold band slope fixedCost gradient intercept loss c α lower
    rw [max_eq_left (by linarith : 0 ≤ t-45/100)]
    linarith only [ht, ht', mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr ht')]
  have hd : slope*width t m ≤ J*lower t := by
    unfold slope width beta J c lower
    linarith only [ht, hm', mul_le_mul_of_nonneg_left ht hm]
  apply le_of_mul_le_mul_right _ (by unfold lower; linarith : 0 < lower t)
  have h₁ := mul_le_mul_of_nonneg_right hn hm
  have h₂ := mul_le_mul_of_nonneg_right hd hg
  unfold slope at h₂ hc ⊢
  linarith only [h₁, h₂, hc, hp]

private lemma small_mid {F : ℝ → ℝ} (hf : Phase F) {t m G : ℝ}
    (ht : 0 ≤ t) (ht' : t ≤ 45/100) (hm : 0 ≤ m) (hm' : m ≤ 2/5)
    (hg : 0 ≤ G) (hp : net t*m-fixedCost ≤ width t m*G) :
    498/1000 + slope*m ≤ 4*c+surplus F t+J*G := by
  have hw : width t m ≤ 121/100 := by
    unfold width beta
    linarith only [hm', mul_nonneg ht hm]
  have h₁ := mul_le_mul_of_nonneg_right (net_lower ht) hm
  have h₂ := mul_le_mul_of_nonneg_right hw hg
  have h₃ := mul_le_mul_of_nonneg_left hm' (sub_nonneg.mpr ht')
  have he := line45 hf (by linarith) ht'
  unfold lower at h₁
  unfold fixedCost gradient intercept loss α at hp
  unfold slope J c
  linarith only [h₁, h₂, h₃, he, hp, hm', ht']

private lemma small_neg {F : ℝ → ℝ} (hf : Phase F) {t m : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 0) (hm' : m ≤ 2/5) :
    A*ceiling t m ≤ 4*c+surplus F t := by
  have hh := mul_le_mul_of_nonneg_left hm' (show 0 ≤ beta t+1/1000 by unfold beta; linarith)
  unfold A ceiling surplus J c keep loss excess α beta
  unfold beta at hh
  linarith only [hh, ht, negative_phase hf ht ht']

/-- A fixed cap without using any of the Gaussian surplus when t ≤ 0.45
follows by applying the endpoint estimate at 0.45 with a tighter triangle.
Here the premise explicitly carries that stronger cap. -/
private lemma pay_second {F : ℝ → ℝ} (hf : Phase F) {t s m G Y η : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hm : 0 ≤ m) (hm' : m ≤ 1)
    (hs : s ≤ ceiling t m+η) (hη : 0 ≤ η) (hg : 0 ≤ G)
    (hflat : Y ≤ A*s) (hcap : Y ≤ band t + surplus F t + slope*m + η)
    (hmid : t ≤ 45/100 → Y ≤ 498/1000+slope*m+η)
    (hp : net t*m-fixedCost ≤ width t m*G) :
    Y ≤ 4*c+surplus F t+J*G+η := by
  have he := surplus_nonneg hf ht ht'
  have h₀ := mul_nonneg (by norm_num [J,c] : 0 ≤ J) hg
  have h₁ : Y ≤ A*ceiling t m+η := by
    unfold A at hflat ⊢
    linarith only [hs, hflat, hη]
  rcases le_total (2/5) m with hm2 | hm2
  · have hh : A*ceiling t m ≤ 4*c+J*G := by
      apply le_of_mul_le_mul_right _ (by linarith [width_ge ht' hm] : 0 < width t m)
      have h := large_product ht ht' hm2 hm'
      unfold J c at h ⊢
      linarith only [h, hp]
    linarith
  rcases le_total t 0 with h | h
  · linarith only [h₀, h₁, small_neg hf ht h hm2]
  rcases le_total t (45/100) with h' | h'
  · linarith only [hmid h', small_mid hf h h' hm hm2 hg hp]
  linarith only [hcap, small_high h' ht' hm hm2 hg hp]

set_option maxHeartbeats 1000000 in
private lemma pay_first {t s m G η : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) (hm : 0 ≤ m) (hm' : m ≤ 1)
    (hs : 2*m ≤ s) (hs' : s ≤ ceiling t m+η) (hη : 0 ≤ η) (hg : 0 ≤ G)
    (hp : (reward t-loss*gradient)*m-loss*intercept*s ≤ (2*s-3*m)*G) :
    A*s ≤ 4*c+J*G+10*η := by
  let z := ceiling t m
  let D := 2*(z+η)-3*m
  have hz : 1 ≤ z := by
    unfold z ceiling beta
    linarith only [mul_nonneg (show 0 ≤ (1+t)/2+1/1000 by linarith) hm]
  have hz' : z ≤ 3 := by
    unfold z ceiling beta
    linarith only [hm', mul_le_mul_of_nonneg_right ht' hm]
  have hD : 1/2 ≤ D := by
    unfold D z
    unfold z at hz
    linarith
  have h₁ := mul_nonneg (sub_nonneg.mpr hs') hg
  have h₂ := mul_le_mul_of_nonneg_left hD (sub_nonneg.mpr hs')
  have h₃ := mul_le_mul_of_nonneg_left hD hη
  have h₄ := mul_le_mul_of_nonneg_right hz' hη
  have h₅ := first_poly hm ht ht'
  apply le_of_mul_le_mul_left _ (by linarith : 0 < D)
  unfold D z at h₂ h₃ ⊢
  unfold z at h₄
  simp only [A, J, c, intercept, α, loss] at h₅ hp ⊢
  linarith only [h₁, h₂, h₃, h₄, h₅, hp, hs', hη]

theorem edge_scalar {F : ℝ → ℝ} (hf : Phase F)
    {t s m x G Y η : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1)
    (hm : 0 ≤ m) (hm' : m ≤ 1) (hs : 2*m ≤ s) (hs' : s ≤ ceiling t m+η)
    (hx : m ≤ x) (hx' : x ≤ s/2-(1-beta t)*m+η)
    (hη : 0 ≤ η) (hg : 0 ≤ G)
    (hflat : Y ≤ A*s) (hcap : Y ≤ band t + surplus F t + slope*m + η)
    (hmid : t ≤ 45/100 → Y ≤ 498/1000+slope*m+η)
    (hgain : reward t*m-loss*(intercept*s+gradient*x) ≤ (2*s-2*x-m)*G) :
    Y ≤ 4*c+surplus F t+J*G+12*η := by
  have he := surplus_nonneg hf ht ht'
  rcases le_total (loss*gradient) (2*G) with h | h
  · have hp : (reward t-loss*gradient)*m-loss*intercept*s ≤ (2*s-3*m)*G := by
      linarith only [hgain, mul_le_mul_of_nonneg_right h (sub_nonneg.mpr hx)]
    linarith only [pay_first ht ht' hm hm' hs hs' hη hg hp, he, hflat, hη]
  have hp : net t*m-fixedCost ≤ width t m*(G+3*η) := by
    have h₁ := mul_le_mul_of_nonneg_right h (sub_nonneg.mpr hx')
    have h₂ := mul_le_mul_of_nonneg_right hs' hg
    have h₃ := mul_le_mul_of_nonneg_left (width_ge ht' hm) hη
    unfold ceiling at hs' h₂
    unfold width at h₃
    simp only [net, fixedCost, width, gradient, intercept, loss, α] at h₁ hgain ⊢
    linarith only [h₁, h₂, h₃, hgain, hη, hs', mul_nonneg hg hη]
  have hr := pay_second hf ht ht' hm hm' hs' hη (by linarith : 0 ≤ G+3*η)
    hflat hcap hmid hp
  unfold J c at hr ⊢
  linarith only [hr, hη]

end QuantumXY
