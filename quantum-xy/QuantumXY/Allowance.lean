import QuantumXY.Cover

/-! Payment of the edge contribution, including perturbations of the SDP.
Large gains are paid by the original discriminant. Smaller gains are
paid by interpolating two affine inequalities with ordered multipliers. -/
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

def margin (a : Row) (s m x : ℝ) : ℝ :=
  a.r*m-loss*(intercept*s+gradient*x)

def smallMargin (a : Row) (s m x : ℝ) : ℝ :=
  a.rSmall*m-smallLoss*(smallIntercept*s+smallGradient*x)

/-- The pivot cancels the cross term exactly. -/
theorem pay_pivot {a : Row} {f : Bool} (h : a.Budgets f)
    {s m Y η : ℝ} (hm : 0 ≤ m) (hs : s ≤ ceiling a.t m+η)
    (hη : 0 ≤ η) (hcost : Y ≤ a.cost f + a.rate f*m + η) (x : ℝ) :
    Y ≤ a.w+J*pivot + a.j*(margin a s m x - (2*s-2*x-m)*pivot) + 2*η := by
  obtain ⟨hl,hlj,hj,hc,hd,_⟩ := h
  have hn := hl.trans hlj
  have hh := mul_le_mul_of_nonneg_right hd hm
  have he := mul_le_mul_of_nonneg_right hj hη
  have hi := mul_le_mul_of_nonneg_left hs hn
  unfold Row.slope Row.u at hh
  unfold ceiling at hi
  simp only [margin, levy, pivot, gradient, intercept, α, loss] at hc hh ⊢
  linarith only [hc,hh,hi,he,hcost,hη]

private lemma pay_low {a : Row} (h : a.Budgets true)
    {s m x Y η : ℝ} (hm : 0 ≤ m) (hs : s ≤ ceiling a.t m+η)
    (hx : x ≤ s/2-(1-beta a.t)*m+η)
    (hη : 0 ≤ η) (hcost : Y ≤ a.cost true + a.rate true*m + η) :
    Y ≤ a.w + a.l*smallMargin a s m x + 2*η := by
  obtain ⟨hl,hlj,hj,_,_,hp⟩ := h
  obtain ⟨hc,hd⟩ := hp rfl
  have hh := mul_le_mul_of_nonneg_right hd hm
  have he := mul_le_mul_of_nonneg_right (hlj.trans hj) hη
  have hi := mul_le_mul_of_nonneg_left hs hl
  have ht := mul_le_mul_of_nonneg_left hx hl
  unfold Row.n Row.u at hh
  unfold ceiling at hi
  simp only [smallMargin, fixedCost, smallGradient, smallIntercept, α, smallLoss] at hc hh ⊢
  linarith only [hc,hh,hi,he,ht,hcost,hη]

/-- At gain G the multiplier is the convex combination of the multipliers
at zero and at the pivot. Each endpoint can use its own score. The error from replacing each endpoint margin
by the actual one is nonpositive because l ≤ j. -/
theorem pay_between {l j M N D G w Y η : ℝ} (hl : 0 ≤ l) (hj : l ≤ j)
    (hd : 0 ≤ D) (hg : 0 ≤ G) (hg' : G ≤ pivot) (hm : M ≤ D*G) (hn : N ≤ D*G)
    (hz : Y ≤ w + l*M + 2*η) (hp : Y ≤ w+J*pivot+j*(N-D*pivot)+2*η) :
    Y ≤ w+J*G+2*η := by
  have he : 0 < pivot := by norm_num [pivot,loss,gradient]
  have hi := sub_nonneg.mpr hg'
  have hj' := sub_nonneg.mpr hj
  apply le_of_mul_le_mul_right _ he
  linarith only [mul_le_mul_of_nonneg_right hz hi, mul_le_mul_of_nonneg_right hp hg,
    mul_le_mul_of_nonneg_left hm (mul_nonneg hl hi),
    mul_le_mul_of_nonneg_left hn (mul_nonneg (hl.trans hj) hg),
    mul_nonneg (mul_nonneg hj' hd) (mul_nonneg hg hi)]

theorem edge_scalar {F : ℝ → ℝ} (hf : Phase F)
    {a : Row} {f : Bool} (hc : a.Certified F f)
    {s m x G Y η : ℝ} (ht : -1 ≤ a.t) (ht' : a.t ≤ 1)
    (hm : 0 ≤ m) (hd : 0 ≤ 2*s-2*x-m) (hs : 2*m ≤ s) (hs2 : s ≤ 2)
    (hs' : s ≤ ceiling a.t m+η) (hx : m ≤ x) (hx' : x ≤ s/2-(1-beta a.t)*m+η)
    (hη : 0 ≤ η) (hg : 0 ≤ G)
    (hflat : Y ≤ A*s) (hcap : Y ≤ a.h+a.d*m+η)
    (hshift : f = false → Y ≤ a.w + a.l*smallMargin a s m x + 2*η)
    (hsmall : smallReward a.t*m-smallLoss*(smallIntercept*s+smallGradient*x) ≤
      (2*s-2*x-m)*G)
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
  have hcost : Y ≤ a.cost f+a.rate f*m+η := by
    cases f
    · exact hcap
    · simp only [Row.cost, Row.rate, ite_true, Row.u]
      unfold ceiling at hfl
      linarith only [hcap,hfl]
  have hv := hc.valid.2
  have hz : Y ≤ a.w+a.l*smallMargin a s m x+2*η := by
    cases f
    · exact hshift rfl
    · exact pay_low hv hm hs' hx' hη hcost
  have hp := pay_pivot hv hm hs' hη hcost x
  have hm' : margin a s m x ≤ (2*s-2*x-m)*G := by
    unfold margin
    linarith only [hgain, mul_le_mul_of_nonneg_right hc.gain hm]
  have hsmall' : smallMargin a s m x ≤ (2*s-2*x-m)*G := by
    unfold smallMargin
    linarith only [hsmall, mul_le_mul_of_nonneg_right hc.gainSmall hm]
  have hh := pay_between hv.1 hv.2.1 hd hg (by unfold pivot; linarith only [h]) hsmall' hm' hz hp
  linarith only [hh, hc.budget, hη]

end QuantumXY
