import QuantumXY.Cover
import QuantumXY.Payments

/-! Payment of the edge contribution, including perturbations of the SDP.
The lower endpoint pays the average of both caps. The upper endpoint uses
one cap at a time, with the choice depending on the share product. -/
noncomputable section
namespace QuantumXY

private lemma pay_first {F : ℝ → ℝ} {a : Row} {f : Bool} (hc : a.Certified F f)
    {s m G Y η : ℝ} (ht : -1 ≤ a.t) (hm : 0 ≤ m)
    (hs : 2*m ≤ s) (hs' : s ≤ ceiling a.t m+η)
    (hη : 0 ≤ η) (hη' : η ≤ 1/8) (hg : G ≤ 1/5) (h : loss*gradient ≤ 2*G)
    (hflat : Y ≤ A*ceiling a.t m+η) (hcap : Y ≤ a.h+a.d*m+η)
    (hp : (reward a.t-loss*gradient)*m-loss*intercept*s ≤ (2*s-3*m)*G) :
    Y ≤ 4*c+surplus F a.t+J*G+12*η := by
  have hz : 1 ≤ ceiling a.t m := by
    unfold ceiling beta
    linarith only [mul_nonneg (show 0 ≤ (1+a.t)/2+1/1000 by linarith) hm]
  have hD : 1/4 ≤ 2*ceiling a.t m-3*m := by linarith
  have hlo : 0 ≤ 2*G+loss*intercept := by
    unfold gradient loss at h
    unfold intercept loss α
    linarith
  have hhi : 2*G+loss*intercept ≤ 2/5 := by unfold intercept loss α; linarith
  have hp' : (a.r-loss*gradient)*m-loss*intercept*ceiling a.t m ≤
      (2*ceiling a.t m-3*m)*(G+3*η) := by
    linarith only [hp, mul_le_mul_of_nonneg_right hc.gain hm,
      mul_le_mul_of_nonneg_left hs' hlo, mul_le_mul_of_nonneg_right hhi hη,
      mul_le_mul_of_nonneg_right hD hη, hη]
  have h₁ := hc.valid.1 m
  unfold Row.first at h₁
  have hh : (A*ceiling a.t m + a.h + a.d*m)/2 ≤ a.w+J*(G+3*η) := by
    apply le_of_mul_le_mul_right _ (by linarith : 0 < 2*ceiling a.t m-3*m)
    linarith only [h₁, mul_le_mul_of_nonneg_left hp' (by norm_num [J,c] : 0 ≤ J)]
  unfold J c at hh ⊢
  have hw := hc.budget
  unfold c at hw
  linarith only [hh, hflat, hcap, hw, hη]

private lemma pay_second {F : ℝ → ℝ} {a : Row} {f : Bool} (hc : a.Certified F f)
    {m G Y η : ℝ} (ht : -1 ≤ a.t) (ht' : a.t ≤ 1) (hm : 0 ≤ m) (hm' : m ≤ 1)
    (hη : 0 ≤ η) (hg : 0 ≤ G)
    (hflat : Y ≤ A*ceiling a.t m+η) (hcap : Y ≤ a.h+a.d*m+η)
    (hp : net a.t*m-fixedCost ≤ width a.t m*(G+3*η)) :
    Y ≤ 4*c+surplus F a.t+J*G+12*η := by
  have hp' : a.n*m-fixedCost ≤ width a.t m*(G+3*η) := by
    unfold Row.n Row.u
    unfold net at hp
    linarith only [hp, mul_le_mul_of_nonneg_right hc.gain hm]
  have hh : Y ≤ a.w+J*(G+3*η)+η := by
    rcases le_total cut m with h | h
    · linarith only [hflat, Row.large_product hc.valid ht ht' hc.nonneg h hm' hp']
    have h₁ := Row.small_product hc.valid ht ht' hc.nonneg hm h (by linarith) hp'
    have h₂ : Y ≤ a.q₀ f + a.q₁ f*m + η := by
      cases f
      · exact hcap
      · change Y ≤ A+A*a.u*m+η
        unfold Row.u
        unfold ceiling at hflat
        linarith only [hflat]
    linarith only [h₁, h₂]
  have hw := hc.budget
  unfold J c at hh ⊢
  unfold c at hw
  linarith only [hh, hw, hη]

theorem edge_scalar {F : ℝ → ℝ} (hf : Phase F)
    {a : Row} {f : Bool} (hc : a.Certified F f)
    {s m x G Y η : ℝ} (ht : -1 ≤ a.t) (ht' : a.t ≤ 1)
    (hm : 0 ≤ m) (hm' : m ≤ 1) (hs : 2*m ≤ s) (hs2 : s ≤ 2)
    (hs' : s ≤ ceiling a.t m+η) (hx : m ≤ x) (hx' : x ≤ s/2-(1-beta a.t)*m+η)
    (hη : 0 ≤ η) (hg : 0 ≤ G)
    (hflat : Y ≤ A*s) (hcap : Y ≤ a.h+a.d*m+η)
    (hgain : reward a.t*m-loss*(intercept*s+gradient*x) ≤ (2*s-2*x-m)*G) :
    Y ≤ 4*c+surplus F a.t+J*G+12*η := by
  have he := surplus_nonneg hf ht ht'
  have hfl : Y ≤ A*ceiling a.t m+η := by
    unfold A at hflat ⊢
    linarith only [hs', hflat, hη]
  rcases le_total (loss*gradient) (2*G) with h | h
  · rcases le_total G (1/5) with hg' | hg'
    · rcases le_total η (1/8) with hη' | hη'
      · apply pay_first hc ht hm hs hs' hη hη' hg' h hfl hcap
        linarith only [hgain, mul_le_mul_of_nonneg_right h (sub_nonneg.mpr hx)]
      unfold A at hflat
      unfold J c
      linarith only [hflat, hs2, hg, hη', he]
    unfold A at hflat
    unfold J c
    linarith only [hflat, hs2, hg', hη, he]
  apply pay_second hc ht ht' hm hm' hη hg hfl hcap
  have h₁ := mul_le_mul_of_nonneg_right h (sub_nonneg.mpr hx')
  have h₂ := mul_le_mul_of_nonneg_right hs' hg
  have h₃ := mul_le_mul_of_nonneg_left (Row.width_ge ht' hm) hη
  unfold ceiling at hs' h₂
  unfold width at h₃
  simp only [net, fixedCost, width, gradient, intercept, loss, α] at h₁ hgain ⊢
  linarith only [h₁, h₂, h₃, hgain, hη, hs', mul_nonneg hg hη]

end QuantumXY
