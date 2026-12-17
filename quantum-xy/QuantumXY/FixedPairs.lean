import QuantumXY.Menu
import QuantumXY.Matching

/-! A rational menu of pair attenuations. Each edge maximizes its own
net score before matching and before sampling the planar directions. -/
namespace QuantumXY.Matching

section Selection
variable {A : Type*} [LinearOrder A] (f : Fin 261 → A)

def winners := Finset.univ.filter fun k ↦ f k = Finset.univ.sup' Finset.univ_nonempty f

lemma winners_nonempty : (winners f).Nonempty := by
  obtain ⟨k,hk,h⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty f
  exact ⟨k,Finset.mem_filter.mpr ⟨hk,h.symm⟩⟩

/-- Among all maximizing indices use the least one. -/
def firstBest := (winners f).min' (winners_nonempty f)

lemma firstBest_eq : f (firstBest f) = Finset.univ.sup' Finset.univ_nonempty f :=
  (Finset.mem_filter.mp (Finset.min'_mem _ (winners_nonempty f))).2

end Selection

noncomputable section

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  {G : Graph V} (b : Matching G) (v : V → R)

section Scores
variable (G : Graph V) (x : V → R) (i j : V)

def offer (k : Fin 261) :=
  Refined.bid k (corr x i j) (G.q i j) (G.q j i) (G.localX x i) (G.localX x j)

def net :=
  Refined.score (corr x i j) (G.q i j) (G.q j i) (G.localX x i) (G.localX x j)

def chosen := firstBest (offer G x i j)
def pairLoss := Refined.lossK (chosen G x i j)
def pairBoost := Refined.boostK (chosen G x i j)

lemma offer_symm : offer G x i j = offer G x j i := by
  funext k
  unfold offer Refined.bid corr
  rw [real_inner_comm (x i),add_comm (Refined.cost (G.localX x i) / G.q i j)]

lemma net_symm : net G x i j = net G x j i := by
  change Finset.univ.sup' Finset.univ_nonempty (offer G x i j) =
    Finset.univ.sup' Finset.univ_nonempty (offer G x j i)
  rw [offer_symm G x i j]

lemma net_nonneg : 0 ≤ net G x i j := Refined.score_nonneg _ _ _ _ _

lemma chosen_symm : chosen G x i j = chosen G x j i := by
  unfold chosen
  rw [offer_symm G x i j]

lemma pairLoss_symm : pairLoss G x i j = pairLoss G x j i := by
  unfold pairLoss
  rw [chosen_symm G x i j]

lemma pairBoost_symm : pairBoost G x i j = pairBoost G x j i := by
  unfold pairBoost
  rw [chosen_symm G x i j]

lemma pairLoss_bounds : 0 ≤ pairLoss G x i j ∧ pairLoss G x i j ≤ Refined.δ :=
  Refined.lossK_bounds _

lemma pairBoost_bounds : 0 ≤ pairBoost G x i j ∧ pairBoost G x i j ≤ 1 :=
  Refined.boostK_bounds _

lemma net_eq : net G x i j =
    pairBoost G x i j * Refined.Cert.curve (corr x i j) -
    pairLoss G x i j * (Refined.cost (G.localX x i)/G.q i j +
      Refined.cost (G.localX x j)/G.q j i - 2*Refined.cost (corr x i j)) :=
  (firstBest_eq (offer G x i j)).symm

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
    0 ≤ b.outerLoss v i j ∧ b.outerLoss v i j ≤ Refined.δ := by
  have hn (k : V) : 0 ≤ b.flag i k * pairLoss G v i k :=
    mul_nonneg (b.nonneg i k) (pairLoss_bounds G v i k).1
  have hh : b.localLoss v i ≤ Refined.δ := calc
    _ ≤ ∑ k, b.flag i k * Refined.δ := Finset.sum_le_sum fun k _ ↦
      mul_le_mul_of_nonneg_left (pairLoss_bounds G v i k).2 (b.nonneg i k)
    _ = b.degree i * Refined.δ := (Finset.sum_mul _ _ _).symm
    _ ≤ Refined.δ := mul_le_of_le_one_left (by norm_num [Refined.δ]) (b.degree_le loopless i)
  exact ⟨sub_nonneg.mpr (Finset.single_le_sum (fun k _ ↦ hn k) (Finset.mem_univ j)),
    (sub_le_self _ (hn j)).trans hh⟩

/-- On a selected edge add the internal gain. Between blocks multiply
the signed moment by the polarization retained at each endpoint. -/
def energy : ℝ := G.arc fun i j ↦
  1 + (1-b.outerLoss v i j)*(1-b.outerLoss v j i)*signedMoment (corr v i j) +
    b.flag i j * pairBoost G v i j * absoluteMoment (corr v i j)

/-- Two attenuated endpoints may use different menu entries. Their
product is at most half the sum of their losses times the common cap. -/
theorem signed_loss {F : ℝ → ℝ} (hf : Phase F) {t a d : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (ha : 0 ≤ a) (ha' : a ≤ Refined.δ)
    (hd : 0 ≤ d) (hd' : d ≤ Refined.δ) :
    (a+d-a*d)*F t ≤ (a+d)*Refined.cost t + (1-Refined.θ)*excess F t := by
  have he := mul_nonneg (show 0 ≤ 2*Refined.δ-a-d+a*d by linarith [mul_nonneg ha hd])
    (excess_nonneg hf ht ht')
  have hp := mul_nonneg (mul_nonneg ha hd)
    (show 0 ≤ α*(1+t)-1+(1-t)/2 by unfold α; linarith)
  have hs := mul_nonneg (show 0 ≤ Refined.δ*(a+d)-2*a*d by
    linarith only [mul_le_mul_of_nonneg_right ha' hd,mul_le_mul_of_nonneg_left hd' ha])
    (sub_nonneg.mpr ht')
  unfold excess at he
  unfold Refined.cost Refined.θ excess
  linarith only [he,hp,hs]

private def transfer (i j : V) :=
  b.flag i j * (pairLoss G v i j * (Refined.cost (G.localX v i)/G.q i j)) -
    b.localLoss v i * Refined.cost (corr v i j)

private lemma transfer_zero : G.arc (b.transfer v) = 0 := by
  have he : ∀ i, mean (G.q i) (b.transfer v i) = 0 := by
    intro i
    have hc : mean (G.q i) (fun j ↦ Refined.cost (corr v i j)) =
        Refined.cost (G.localX v i) := by
      unfold Refined.cost Graph.localX
      simp only [mean_add,mean_sub,mean_mul,mean_const (G.row i),
        show ∀ x : ℝ, Refined.δ*(1-x)/4 = (Refined.δ/4)*(1-x) from fun x ↦ by ring]
    unfold transfer
    rw [mean_sub,mean_mul _ _ (b.localLoss v i),hc,sub_eq_zero]
    unfold mean localLoss
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    by_cases h : G.q i j = 0
    · simp [b.supported i j h]
    field_simp

  unfold Graph.arc
  simp only [he,mean_const G.total]

private lemma single_edge (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    1+signedMoment (corr v i j)-(1-Refined.θ)*excess signedMoment (corr v i j) +
      b.flag i j * net G v i j + (b.transfer v i j+b.transfer v j i) ≤
    1 + (1-b.outerLoss v i j)*(1-b.outerLoss v j i)*signedMoment (corr v i j) +
      b.flag i j * pairBoost G v i j * absoluteMoment (corr v i j) := by
  obtain ⟨hl,hu⟩ := corr_bounds hv i j
  obtain ⟨ha,ha'⟩ := b.outerLoss_bounds v loopless i j
  obtain ⟨hd,hd'⟩ := b.outerLoss_bounds v loopless j i
  have hs := signed_loss signed_phase hl hu ha ha' hd hd'
  have hg := mul_le_mul_of_nonneg_left (Refined.curve_le hl hu)
    (mul_nonneg (b.nonneg i j) (pairBoost_bounds G v i j).1)
  have ht : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  unfold outerLoss at hs ⊢
  rw [← b.symm i j,← pairLoss_symm G v i j] at hs
  unfold transfer
  rw [net_eq,ht,← b.symm i j,← pairLoss_symm G v i j]
  linarith only [hs,hg]

/-- Every matching pays its menu profit in addition to the planar baseline
and the guaranteed fraction of the signed Gaussian surplus. -/
theorem lower (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) :
    α*(1+G.arc (corr v)) + Refined.θ*G.arc (fun i j ↦ excess signedMoment (corr v i j)) +
      b.profit (net G v) ≤ b.energy v := by
  have h := G.arc_mono (b.single_edge v loopless hv)
  rw [Graph.arc_add,Graph.arc_add,Graph.arc_sub,Graph.arc_mul _ _ (1-Refined.θ),
    Graph.arc_add _ (b.transfer v),G.swap (b.transfer v),b.transfer_zero v] at h
  rw [b.profit_eq (net_symm G v)]
  change G.planar signedMoment v - _ + _ + (0+0) ≤ b.energy v at h
  rw [Graph.planar_eq] at h
  linarith only [h]

end
end QuantumXY.Matching
