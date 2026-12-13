import QuantumXY.Matching

/-! A deterministic matching alternative to the clock distribution.
Use the same Schmidt coefficients and the same two angular moments as in the
original comparison. No probabilities of simultaneous selections are needed. -/
noncomputable section
namespace QuantumXY.Matching
variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  {G : Graph V} (b : Matching G) (v : V → R)

/-- On a selected edge add the internal gain. Between blocks multiply
the signed moment by the polarization retained at each endpoint. -/
def energy : ℝ := G.arc fun i j =>
  1 + (1-loss*b.outside i j)*(1-loss*b.outside j i)*signedMoment (corr v i j) +
    b.flag i j * boost * absoluteMoment (corr v i j)

def net (G : Graph V) (x : V → R) (i j : V) :=
  reward (corr x i j) - loss * (charge (G.localX x i)/G.q i j + charge (G.localX x j)/G.q j i)

private lemma net_symm (G : Graph V) (i j : V) : net G v i j = net G v j i := by
  unfold net corr
  rw [real_inner_comm (v i),add_comm]

private lemma bonus_eq {q r : ℝ} (t a d : ℝ) (hq : 0 < q) (hr : 0 < r) (hr' : r ≤ 1) :
    bonus t q r a d = Refined.race q r *
      max (reward t - loss * (charge a/q + charge d/r)) 0 := by
  have hp := (Refined.race_bounds hq.le hr.le hr').1
  rw [mul_max_of_nonneg _ _ hp,mul_zero]
  unfold bonus Refined.race
  congr 1
  have hh : 0 < q+r-q*r := by nlinarith
  field_simp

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
    exact Finset.single_le_sum (fun k _ => G.q0 j k) (Finset.mem_univ i)
  exact bonus_eq _ _ _ h hr hu

private def transfer (i j : V) :=
  b.flag i j * (charge (G.localX v i)/G.q i j) - b.degree i * charge (corr v i j)

private lemma transfer_zero : G.arc (b.transfer v) = 0 := by
  have he : ∀ i, mean (G.q i) (b.transfer v i) = 0 := by
    intro i
    have hc : mean (G.q i) (fun j => charge (corr v i j)) = charge (G.localX v i) := by
      unfold charge Graph.localX
      simp only [mean_add,mean_sub,mean_mul,mean_const (G.row i),
        show ∀ x : ℝ, loss*(1-x)/4 = (loss/4)*(1-x) from fun x => by ring]
    unfold transfer
    rw [mean_sub,mean_mul _ _ (b.degree i),hc,sub_eq_zero]
    unfold mean degree
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun j _ => ?_
    by_cases h : G.q i j = 0
    · simp [b.supported i j h]
    field_simp
  unfold Graph.arc
  simp only [he,mean_const G.total]

private lemma single_edge (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    1+signedMoment (corr v i j)-(1-keep)*excess signedMoment (corr v i j) +
      b.flag i j * net G v i j + loss*(b.transfer v i j+b.transfer v j i) ≤
    1 + (1-loss*b.outside i j)*(1-loss*b.outside j i)*signedMoment (corr v i j) +
      b.flag i j * boost * absoluteMoment (corr v i j) := by
  obtain ⟨hl,hu⟩ := corr_bounds hv i j
  obtain ⟨ha,ha'⟩ := b.bounds loopless i j
  obtain ⟨hb,hb'⟩ := b.bounds loopless j i
  have hs := Graph.signed_loss signed_phase hl hu
    (by linarith : b.outside i j + b.outside j i ≤ 2) (mul_nonneg ha hb)
    (by linarith only [mul_le_mul_of_nonneg_right ha' hb,mul_le_mul_of_nonneg_left hb' ha])
  have hg := mul_le_mul_of_nonneg_left (absolute_phase.lower hl hu) (b.nonneg i j)
  have ht : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  unfold outside at hs
  rw [← b.symm i j] at hs
  unfold outside transfer net reward
  rw [ht,← b.symm i j]
  unfold boost
  linarith only [hs,hg]

theorem lower (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) :
    G.planar signedMoment v - (1-keep)*G.arc (fun i j => excess signedMoment (corr v i j)) +
      b.profit (net G v) ≤ b.energy v := by
  have h := G.arc_mono (b.single_edge v loopless hv)
  rw [Graph.arc_add,Graph.arc_add,Graph.arc_sub,Graph.arc_mul _ _ (1-keep),
    Graph.arc_mul _ _ loss,Graph.arc_add _ (b.transfer v),
    G.swap (b.transfer v),b.transfer_zero] at h
  rw [b.profit_eq (net_symm v G)]
  simpa only [Graph.planar,energy,add_zero,mul_zero] using h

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
