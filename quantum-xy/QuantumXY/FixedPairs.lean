import QuantumXY.Menu
import QuantumXY.Matching

/-! A rational menu of pair attenuations. Each edge maximizes its own
net score before matching and before sampling the planar directions. -/
namespace QuantumXY.Matching

section Selection
variable {A : Type*} [LinearOrder A] (f : Fin 270 → A)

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

def offer (k : Fin 270) :=
  Refined.bid k (corr x i j) (G.q i j) (G.q j i) (G.localX x i) (G.localX x j)

def net :=
  Refined.score (corr x i j) (G.q i j) (G.q j i) (G.localX x i) (G.localX x j)

def chosen := firstBest (offer G x i j)
def pairLoss := Refined.lossK (chosen G x i j)
def pairBoost := Refined.boostK (chosen G x i j)

lemma offer_symm : offer G x i j = offer G x j i := by
  funext k
  unfold offer Refined.bid corr
  rw [real_inner_comm (x i),
    add_comm (Refined.charge (Refined.lossK k) (G.localX x i) / G.q i j)]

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
    pairBoost G x i j * (Refined.Cert.curve (corr x i j) +
      7/10 * pairLoss G x i j * (1-(corr x i j)^2)) -
    (Refined.charge (pairLoss G x i j) (G.localX x i)/G.q i j +
      Refined.charge (pairLoss G x i j) (G.localX x j)/G.q j i -
      2*Refined.charge (pairLoss G x i j) (corr x i j)) :=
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
    b.flag i j * pairBoost G v i j * (absoluteMoment (corr v i j) +
        7/10 * pairLoss G v i j * (1-(corr v i j)^2))

/-- The product (δ-a)(δ-d) pays for unequal attenuation. The remaining
cross term is covered by the upper bound on the clipped surplus. -/
theorem signed_loss {F : ℝ → ℝ} (hf : Phase F) {t a d : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (ha : 0 ≤ a) (ha' : a ≤ Refined.δ)
    (hd : 0 ≤ d) (hd' : d ≤ Refined.δ) :
    min (F t) t - (1-a)*(1-d)*F t ≤ Refined.charge a t + Refined.charge d t +
      (1-Refined.θ)*Refined.excess F t := by
  have he := mul_nonneg (mul_nonneg (sub_nonneg.mpr ha') (sub_nonneg.mpr hd'))
    (Refined.excess_nonneg hf ht ht')
  have hp := mul_nonneg (mul_nonneg ha hd)
    (show 0 ≤ Refined.δ*(Refined.α*(1+t)-1+(1-t)/2) - (1-Refined.δ)*Refined.excess F t by
      unfold Refined.excess Refined.α Refined.δ
      linarith only [ht, min_le_right (F t) t])
  have hs := mul_nonneg (sq_nonneg (a-d)) (sub_nonneg.mpr ht')
  have hδ : Refined.δ ≤ 1 := by norm_num [Refined.δ]
  have hc := mul_le_mul_of_nonneg_left (min_le_left (F t) t)
    (mul_nonneg (sub_nonneg.mpr (ha'.trans hδ)) (sub_nonneg.mpr (hd'.trans hδ)))
  unfold Refined.charge Refined.unitCost Refined.θ
  unfold Refined.excess Refined.δ at he hp ⊢
  linarith only [he, hp, hs, hc]

private def transfer (i j : V) :=
  b.flag i j * (Refined.charge (pairLoss G v i j) (G.localX v i)/G.q i j) -
    Refined.charge (b.localLoss v i) (corr v i j)

private lemma transfer_zero (loopless : ∀ i, G.q i i = 0) : G.arc (b.transfer v) = 0 := by
  have he : ∀ i, mean (G.q i) (b.transfer v i) = 0 := by
    intro i
    have hc (s : ℝ) : mean (G.q i) (fun j ↦ Refined.charge s (corr v i j)) =
        Refined.charge s (G.localX v i) := by
      have haff (x : ℝ) : Refined.charge s x =
          s*(Refined.α - 1 + s/4) + s*(Refined.α - s/4)*x := by
        unfold Refined.charge Refined.unitCost; ring
      simp only [haff, mean_add, mean_mul, mean_const (G.row i)]
      rfl
    unfold transfer
    rw [mean_sub, hc, sub_eq_zero]
    have hsum : mean (G.q i) (fun j ↦ b.flag i j *
        (Refined.charge (pairLoss G v i j) (G.localX v i)/G.q i j)) =
        ∑ j, b.flag i j * Refined.charge (pairLoss G v i j) (G.localX v i) := by
      unfold mean
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      by_cases h : G.q i j = 0
      · simp [b.supported i j h]
      field_simp
    rw [hsum]
    by_cases hex : ∃ j, b.flag i j ≠ 0
    · classical
      obtain ⟨j₀, hj₀⟩ := hex
      have hf : b.flag i j₀ = 1 := (b.capacity loopless i j₀).resolve_left hj₀
      rw [b.localLoss_eq v i j₀ hf, Finset.sum_eq_single j₀]
      · simp [hf]
      · intro k _ hk
        have hk0 : b.flag i k = 0 := by
          by_contra ht
          exact hk (b.unique ht hj₀)
        simp [hk0]
      · simp
    · have hall : ∀ j, b.flag i j = 0 := fun j ↦ by
        by_contra hj
        exact hex ⟨j, hj⟩
      simp [localLoss, hall, Refined.charge]
  unfold Graph.arc
  simp only [he, mean_const G.total]

private lemma single_edge (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    1+min (signedMoment (corr v i j)) (corr v i j)-(1-Refined.θ)*Refined.excess signedMoment (corr v i j) +
      b.flag i j * net G v i j + (b.transfer v i j+b.transfer v j i) ≤
    1 + (1-b.outerLoss v i j)*(1-b.outerLoss v j i)*signedMoment (corr v i j) +
      b.flag i j * pairBoost G v i j * (absoluteMoment (corr v i j) +
        7/10 * pairLoss G v i j * (1-(corr v i j)^2)) := by
  obtain ⟨hl,hu⟩ := corr_bounds hv i j
  have ht : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  by_cases h : b.flag i j = 0
  · have hj : b.flag j i = 0 := (b.symm j i).trans h
    obtain ⟨ha,ha'⟩ := b.outerLoss_bounds v loopless i j
    obtain ⟨hd,hd'⟩ := b.outerLoss_bounds v loopless j i
    have hs := signed_loss signed_phase hl hu ha ha' hd hd'
    have hoi : b.outerLoss v i j = b.localLoss v i := by simp [outerLoss, h]
    have hoj : b.outerLoss v j i = b.localLoss v j := by simp [outerLoss, hj]
    rw [hoi, hoj] at hs ⊢
    simp only [transfer, h, hj, zero_mul, zero_sub, ht]
    linarith only [hs]
  · have hf : b.flag i j = 1 := (b.capacity loopless i j).resolve_left h
    have hfj : b.flag j i = 1 := (b.symm j i).trans hf
    rw [b.outerLoss_zero v i j hf, b.outerLoss_zero v j i hfj]
    have hli := b.localLoss_eq v i j hf
    have hlj : b.localLoss v j = pairLoss G v i j :=
      (b.localLoss_eq v j i hfj).trans (pairLoss_symm G v j i)
    have hg := mul_le_mul_of_nonneg_left (Refined.curve_le hl hu)
      (pairBoost_bounds G v i j).1
    have he := mul_nonneg (show 0 ≤ 1-Refined.θ by norm_num [Refined.θ, Refined.δ])
      (Refined.excess_nonneg signed_phase hl hu)
    unfold transfer
    rw [hf, hfj, hli, hlj, pairLoss_symm G v j i, net_eq, ht]
    linarith only [hg, he, min_le_left (signedMoment (corr v i j)) (corr v i j)]

/-- Every matching pays its menu profit in addition to the planar baseline
and the guaranteed fraction of the signed Gaussian surplus. -/
theorem lower (loopless : ∀ i, G.q i i = 0) (hv : ∀ i, ‖v i‖ = 1) :
    Refined.α*(1+G.arc (corr v)) +
      Refined.θ*G.arc (fun i j ↦ Refined.excess signedMoment (corr v i j)) +
      b.profit (net G v) ≤ b.energy v := by
  have h := G.arc_mono (b.single_edge v loopless hv)
  rw [Graph.arc_add, Graph.arc_add, Graph.arc_sub, Graph.arc_mul _ _ (1-Refined.θ),
    Graph.arc_add _ (b.transfer v), G.swap (b.transfer v), b.transfer_zero v loopless] at h
  rw [b.profit_eq (net_symm G v)]
  have hp : G.arc (fun i j ↦ 1 + min (signedMoment (corr v i j)) (corr v i j)) =
      Refined.α*(1+G.arc (corr v)) +
      G.arc (fun i j ↦ Refined.excess signedMoment (corr v i j)) := by
    unfold Refined.excess
    rw [Graph.arc_sub, Graph.arc_mul, Graph.arc_add _ (fun _ _ ↦ 1) (corr v), Graph.arc_const]
    ring
  rw [hp] at h
  unfold energy
  linarith only [h]

end
end QuantumXY.Matching
