import QuantumXY.Matching

/-! The two possible attenuations are compared before rounding. A matching
uses the larger net gain at each edge. At its two endpoints the affine fees
depend on the actual attenuation chosen there. -/
noncomputable section
namespace QuantumXY.Matching
variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  {G : Graph V} (b : Matching G) (v : V → R)

section Scores
variable (G : Graph V) (x : V → R) (i j : V)

def largeNet :=
  reward (corr x i j) - loss * (charge (G.localX x i)/G.q i j + charge (G.localX x j)/G.q j i)

def smallNet :=
  smallReward (corr x i j) -
    smallLoss * (smallCharge (G.localX x i)/G.q i j + smallCharge (G.localX x j)/G.q j i)

def net := max (largeNet G x i j) (smallNet G x i j)

def chooseSmall : Bool := decide (largeNet G x i j < smallNet G x i j)

def pairLoss := if chooseSmall G x i j then smallLoss else loss
def pairBoost := if chooseSmall G x i j then smallBoost else boost

private lemma largeNet_symm : largeNet G x i j = largeNet G x j i := by
  unfold largeNet corr
  rw [real_inner_comm (x i),add_comm]

private lemma smallNet_symm : smallNet G x i j = smallNet G x j i := by
  unfold smallNet corr
  rw [real_inner_comm (x i),add_comm]

private lemma net_symm : net G x i j = net G x j i := by
  unfold net
  rw [largeNet_symm G x i j,smallNet_symm G x i j]

lemma chooseSmall_symm : chooseSmall G x i j = chooseSmall G x j i := by
  unfold chooseSmall
  rw [largeNet_symm G x i j,smallNet_symm G x i j]

lemma pairLoss_symm : pairLoss G x i j = pairLoss G x j i := by
  unfold pairLoss
  rw [chooseSmall_symm G x i j]

lemma pairBoost_symm : pairBoost G x i j = pairBoost G x j i := by
  unfold pairBoost
  rw [chooseSmall_symm G x i j]

lemma pairLoss_bounds : 0 ≤ pairLoss G x i j ∧ pairLoss G x i j ≤ loss := by
  unfold pairLoss
  split <;> norm_num [loss,smallLoss]

lemma pairBoost_bounds : 0 ≤ pairBoost G x i j ∧ pairBoost G x i j ≤ 1 := by
  unfold pairBoost
  split <;> norm_num [boost,smallBoost]

end Scores

def localLoss (i : V) := ∑ k, b.flag i k * pairLoss G v i k
def outerLoss (i j : V) := b.localLoss v i - b.flag i j * pairLoss G v i j

lemma localLoss_eq (i j : V) (h : b.flag i j = 1) : b.localLoss v i = pairLoss G v i j := by
  classical
  unfold localLoss
  rw [Finset.sum_eq_single j]
  · simp [h]
  · intro k _ hk
    have hh : b.flag i k = 0 := by
      by_contra ht
      exact hk (b.unique ht (by simp [h]))
    rw [hh,zero_mul]
  · simp

lemma outerLoss_zero (i j : V) (h : b.flag i j = 1) : b.outerLoss v i j = 0 := by
  simp [outerLoss,b.localLoss_eq v i j h,h]

lemma outerLoss_bounds (loopless : ∀ i, G.q i i = 0) (i j : V) :
    0 ≤ b.outerLoss v i j ∧ b.outerLoss v i j ≤ loss := by
  have hn (k : V) : 0 ≤ b.flag i k * pairLoss G v i k :=
    mul_nonneg (b.nonneg i k) (pairLoss_bounds G v i k).1
  have hh : b.localLoss v i ≤ loss := calc
    _ ≤ ∑ k, b.flag i k * loss := Finset.sum_le_sum fun k _ ↦
      mul_le_mul_of_nonneg_left (pairLoss_bounds G v i k).2 (b.nonneg i k)
    _ = b.degree i * loss := (Finset.sum_mul _ _ _).symm
    _ ≤ loss := mul_le_of_le_one_left (by norm_num [loss]) (b.degree_le loopless i)
  exact ⟨sub_nonneg.mpr (Finset.single_le_sum (fun k _ ↦ hn k) (Finset.mem_univ j)),
    (sub_le_self _ (hn j)).trans hh⟩

/-- On a selected edge add the internal gain. Between blocks multiply
the signed moment by the polarization retained at each endpoint. -/
def energy : ℝ := G.arc fun i j ↦
  1 + (1-b.outerLoss v i j)*(1-b.outerLoss v j i)*signedMoment (corr v i j) +
    b.flag i j * pairBoost G v i j * absoluteMoment (corr v i j)

private lemma bonus_eq {q r : ℝ} (t a d : ℝ) (hq : 0 < q) (hr : 0 < r) (hr' : r ≤ 1) :
    bonus t q r a d = Refined.race q r *
      max (max (reward t - loss * (charge a/q + charge d/r))
        (smallReward t - smallLoss * (smallCharge a/q + smallCharge d/r))) 0 := by
  have hp := (Refined.race_bounds hq.le hr.le hr').1
  rw [mul_max_of_nonneg _ _ hp,mul_zero,mul_max_of_nonneg _ _ hp]
  unfold bonus Refined.race
  have hh : 0 < q+r-q*r := by nlinarith
  congr 2 <;> field_simp

lemma improvement_eq (hμ : ∀ i, 0 < G.μ i) (i j : V) :
    G.improvement v i j = Refined.race (G.q i j) (G.q j i) * max (net G v i j) 0 := by
  have hb := G.balance i j
  rcases (G.q0 i j).eq_or_lt with h | h
  · have hh : G.q j i = 0 := by
      rw [← h,mul_zero] at hb
      exact (mul_eq_zero.mp hb.symm).resolve_left (hμ j).ne'
    simp [Graph.improvement,bonus,Refined.race,← h,hh]
  have hr : 0 < G.q j i := pos_of_mul_pos_right (hb ▸ mul_pos (hμ i) h) (G.μ0 j)
  have hu : G.q j i ≤ 1 := by
    rw [← G.row j]
    exact Finset.single_le_sum (fun k _ ↦ G.q0 j k) (Finset.mem_univ i)
  exact bonus_eq _ _ _ h hr hu

/-- A single endpoint's fee is affine in the correlation. Its quadratic term
in the attenuation pays for the product of two possibly unequal losses. -/
def fee (s t : ℝ) := s*(α*(1+t)-1+s*(1-t)/4)

private lemma net_eq (G : Graph V) (i j : V) :
    net G v i j = pairBoost G v i j * phaseFloor (corr v i j) +
      2 * fee (pairLoss G v i j) (corr v i j) -
      (fee (pairLoss G v i j) (G.localX v i)/G.q i j +
       fee (pairLoss G v i j) (G.localX v j)/G.q j i) := by
  by_cases h : largeNet G v i j < smallNet G v i j
  · simp only [net,max_eq_right h.le,pairBoost,pairLoss,chooseSmall,h,decide_true,↓reduceIte]
    unfold smallNet smallReward smallCharge fee
    ring
  · simp only [net,max_eq_left (not_lt.mp h),pairBoost,pairLoss,chooseSmall,h,decide_false,
      Bool.false_eq_true,↓reduceIte]
    unfold largeNet reward charge fee
    ring

theorem signed_loss {F : ℝ → ℝ} (hf : Phase F) {t a d : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (ha : 0 ≤ a) (ha' : a ≤ loss)
    (hd : 0 ≤ d) (hd' : d ≤ loss) :
    (a+d-a*d)*F t ≤ fee a t + fee d t + (1-keep)*excess F t := by
  have he := mul_nonneg (show 0 ≤ 2*loss-a-d+a*d by linarith [mul_nonneg ha hd])
    (excess_nonneg hf ht ht')
  have hp := mul_nonneg (mul_nonneg ha hd)
    (show 0 ≤ α*(1+t)-1+(1-t)/2 by unfold α; linarith)
  have hs := mul_nonneg (sq_nonneg (a-d)) (sub_nonneg.mpr ht')
  unfold excess at he
  unfold fee keep excess
  linarith only [he,hp,hs]

private def transfer (i j : V) :=
  b.flag i j * (fee (pairLoss G v i j) (G.localX v i)/G.q i j) -
    fee (b.localLoss v i) (corr v i j)

private lemma fee_sum (loopless : ∀ i, G.q i i = 0) (i : V) (t : ℝ) :
    (∑ j, b.flag i j * fee (pairLoss G v i j) t) = fee (b.localLoss v i) t := by
  classical
  by_cases h : ∃ j, b.flag i j ≠ 0
  · obtain ⟨j,hj⟩ := h
    have he := (b.capacity loopless i j).resolve_left hj
    rw [Finset.sum_eq_single j]
    · rw [b.localLoss_eq v i j he,he,one_mul]
    · intro k _ hk
      have hh : b.flag i k = 0 := by
        by_contra ht
        exact hk (b.unique ht hj)
      rw [hh,zero_mul]
    · simp
  simp only [not_exists,not_not] at h
  simp [localLoss,fee,h]

private lemma transfer_zero (loopless : ∀ i, G.q i i = 0) : G.arc (b.transfer v) = 0 := by
  have he : ∀ i, mean (G.q i) (b.transfer v i) = 0 := by
    intro i
    have hc : mean (G.q i) (fun j ↦ fee (b.localLoss v i) (corr v i j)) =
        fee (b.localLoss v i) (G.localX v i) := by
      unfold fee Graph.localX
      simp only [mean_add,mean_sub,mean_mul,mean_const (G.row i),
        show ∀ s x : ℝ, s*(1-x)/4 = (s/4)*(1-x) from fun s x ↦ by ring]
    unfold transfer
    rw [mean_sub,hc,sub_eq_zero,← b.fee_sum v loopless]
    unfold mean
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    by_cases h : G.q i j = 0
    · simp [b.supported i j h]
    field_simp
  unfold Graph.arc
  simp only [he,mean_const G.total]

private lemma fee_outer (loopless : ∀ i, G.q i i = 0) (i j : V) (t : ℝ) :
    fee (b.outerLoss v i j) t =
      fee (b.localLoss v i) t - b.flag i j * fee (pairLoss G v i j) t := by
  rcases b.capacity loopless i j with h | h
  · simp [outerLoss,h]
  · rw [b.outerLoss_zero v i j h,b.localLoss_eq v i j h,h]
    simp [fee]

private lemma single_edge (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    1+signedMoment (corr v i j)-(1-keep)*excess signedMoment (corr v i j) +
      b.flag i j * net G v i j + (b.transfer v i j+b.transfer v j i) ≤
    1 + (1-b.outerLoss v i j)*(1-b.outerLoss v j i)*signedMoment (corr v i j) +
      b.flag i j * pairBoost G v i j * absoluteMoment (corr v i j) := by
  obtain ⟨hl,hu⟩ := corr_bounds hv i j
  obtain ⟨ha,ha'⟩ := b.outerLoss_bounds v loopless i j
  obtain ⟨hd,hd'⟩ := b.outerLoss_bounds v loopless j i
  have hs := signed_loss signed_phase hl hu ha ha' hd hd'
  have hg := mul_le_mul_of_nonneg_left (absolute_phase.lower hl hu)
    (mul_nonneg (b.nonneg i j) (pairBoost_bounds G v i j).1)
  have ht : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  rw [b.fee_outer v loopless i j,b.fee_outer v loopless j i,
    ← b.symm i j,← pairLoss_symm G v i j] at hs
  unfold transfer
  rw [net_eq,ht,← b.symm i j,← pairLoss_symm G v i j]
  linarith only [hs,hg]

theorem lower (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) :
    G.planar signedMoment v - (1-keep)*G.arc (fun i j ↦ excess signedMoment (corr v i j)) +
      b.profit (net G v) ≤ b.energy v := by
  have h := G.arc_mono (b.single_edge v loopless hv)
  rw [Graph.arc_add,Graph.arc_add,Graph.arc_sub,Graph.arc_mul _ _ (1-keep),
    Graph.arc_add _ (b.transfer v),G.swap (b.transfer v),b.transfer_zero v loopless] at h
  rw [b.profit_eq (net_symm G v)]
  simpa only [Graph.planar,energy,add_zero] using h

/-- Any matching maximizing the explicit net profit works, independently
of tie breaking. Its profit dominates the one from the packing argument. -/
theorem optimal (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (hv : ∀ i, ‖v i‖ = 1) (best : ∀ d : Matching G, d.profit (net G v) ≤ b.profit (net G v)) :
    G.enhanced signedMoment v ≤ b.energy v := by
  obtain ⟨d,hd⟩ := pack G (net G v)
  have he : G.improvement v = fun i j =>
      Refined.race (G.q i j) (G.q j i) * max (net G v i j) 0 :=
    funext fun i => funext (improvement_eq v hμ i)
  refine le_trans ?_ (b.lower v loopless hv)
  unfold Graph.enhanced
  rw [he]
  exact add_le_add le_rfl (hd.trans (best d))

/-- This matching depends only on the graph and feasible primal vectors. -/
theorem deterministic (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    (hv : ∀ i, ‖v i‖ = 1) :
    ∃ b : Matching G, G.enhanced signedMoment v ≤ b.energy v := by
  obtain ⟨b,hb⟩ := maximum G (net G v)
  exact ⟨b,b.optimal v hμ loopless hv hb⟩

end QuantumXY.Matching
