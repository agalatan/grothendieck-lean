import QuantumXY.TripletBudget
import QuantumXY.TiltedCut
import QuantumXY.StarRemainder
import QuantumXY.WeightedGain
import QuantumXY.Primal

/-! From the local triplet test to the gain of the two matchings. The
dual scores and the projection parameters occur only in the analysis. -/
noncomputable section
namespace QuantumXY.Refined

variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- The matching for the dual scores is used in the analysis alone. Both
its cut and singlet bounds transfer to the primal-score matching. -/
theorem global_gain (cert : Uniform) (P : Pauli V H) (G : Graph V)
    {ψ : H} {g v : V → EuclideanSpace ℝ V} (hμ : ∀ i, 0 < G.μ i)
    (loopless : ∀ i, G.q i i = 0) (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g)
    (hv : G.Primal v (1/10^22)) (a b : Matching G)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass)
    (hb : ∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) :
    742/1000 * G.energy g ≤ (1-c)*b.energy v + c*(1+2*a.mass) - 1/10^6 := by
  obtain ⟨w,D⟩ := G.exists_dual hμ loopless
  have gap := hv.2 w D.unit
  rw [D.value] at gap
  have henergy := b.lower v loopless hv.1
  rcases le_total (G.energy g) 1 with h | h
  · have hy : 0 ≤ mean G.μ (G.localX w) :=
      Finset.sum_nonneg fun i _ ↦ mul_nonneg (G.μ0 i) (D.nonneg i)
    have hm : 0 ≤ a.mass := Finset.sum_nonneg fun e _ ↦
      mul_nonneg (mul_nonneg (by norm_num) (weight_nonneg G e)) zero_le_one
    have hn : 0 ≤ b.profit (Matching.net G v) := Finset.sum_nonneg fun e _ ↦
      mul_nonneg (mul_nonneg (by norm_num) (weight_nonneg G e)) (Matching.net_nonneg G v _ _)
    have he := G.arc_mono (f := fun _ _ ↦ 0)
      (g := fun i j ↦ excess signedMoment (corr v i j))
      (fun i j ↦ excess_nonneg signed_phase (corr_bounds hv.1 i j).1 (corr_bounds hv.1 i j).2)
    rw [Graph.arc_const] at he
    unfold α θ δ at henergy
    unfold c
    linarith only [h, gap, hy, hm, hn, he, henergy]
  have hspec := P.spectral G loopless (m := a.mass) ha hψ
  simp only [P.expectation hg, neg_mul, neg_neg] at hspec
  have hspin := P.spin G hψ hg loopless hspec
  obtain ⟨u, hu_norm, hu_inner⟩ := Graph.compress (fun i ↦ P.J i ψ)
  have hu : ∀ i, ‖u i‖ = 1 := fun i ↦ (hu_norm i).trans ((P.normJ i ψ).trans hψ)
  have hzu : corr u = P.z ψ := by
    ext i j
    simp only [corr, Pauli.z, hu_inner]
  have hσ (i j : V) : 0 ≤ dualScore G (G.localX w) v i j := score_nonneg _ _ _ _ _
  obtain ⟨d,hd⟩ := Matching.maximum G (dualScore G (G.localX w) v)
  have hcut := tilted_pack P G hψ hv.1 (dualScore G (G.localX w) v) hd
  have hsing := P.singlet_profit G loopless hψ hg hσ (dualScore_symm G _ _) (b := d) hd
  have hgain := triplet_gain_bound cert P hψ loopless hspin D hu hzu hv.1 gap
    (fun i j hij κ l hl hl' => P.triplet G hψ hg loopless hij (center (G.localX w i)) κ l hl hl')
    hcut hsing
  have hnet := score_transfer G (G.localX w) v b d loopless hv.1 hb
  have herr := (D.stability hv.1 gap).trans (show Real.sqrt (2*(1/10^22)) ≤ 3/(2*10^11)
    from Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩)
  unfold lower γ c at hgain
  unfold α at hgain henergy
  unfold c
  unfold δ at hnet
  linarith only [hgain, hnet, henergy, herr, h]

end QuantumXY.Refined
