import QuantumXY.Matching

/-! Tilt the edge weights by 3−2t for the greedy packing argument.
Dividing the scores by the same factors leaves every matching profit
unchanged. Only the marginal lower bound on that profit changes. -/
noncomputable section
namespace QuantumXY.Refined

/-- Race probability with tilted edge weights and original row means y and v. -/
def tiltRace (t y v q r : ℝ) : ℝ :=
  (3-2*t)*q*r / ((3-2*y)*r + (3-2*v)*q - (3-2*t)*q*r)

private lemma race_identity {x y z : ℝ} (hx : 0 < x) (hy : 0 < y) (hz : 0 < z)
    (q r : ℝ) :
    race (q*x/y) (r*x/z) = x*q*r / (y*r + z*q - x*q*r) := by
  have hn : q*x/y * (r*x/z) = (x*q*r)/(y*z/x) := by field_simp
  have hd : q*x/y + r*x/z - q*x/y*(r*x/z) = (y*r + z*q - x*q*r)/(y*z/x) := by
    field_simp
    ring
  unfold race
  rw [hd, hn, div_div_div_cancel_right₀ (by positivity : y*z/x ≠ 0)]

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) {v : V → R}

/-- The auxiliary graph has the same positive edges, with an explicit
change of measure on arcs. Its construction allows zero vertex mass. -/
private lemma tilted_graph (hv : ∀ i, ‖v i‖ = 1) :
    ∃ (H : Graph V) (w : V → V → ℝ), (∀ i j, 0 < w i j) ∧
      (∀ i j, weight H (i,j) = weight G (i,j)*w i j) ∧
      ∀ i j, race (H.q i j) (H.q j i) =
        tiltRace (corr v i j) (G.localX v i) (G.localX v j) (G.q i j) (G.q j i) := by
  let f := fun i j => 3 - 2*corr v i j
  let d := fun i => 3 - 2*G.localX v i
  let Z := mean G.μ d
  have hf (i j : V) : 1 ≤ f i j := by
    unfold f
    linarith only [(corr_bounds hv i j).2]
  have hs (i j : V) : f i j = f j i := by
    unfold f corr
    rw [real_inner_comm]
  have hd (i : V) : mean (G.q i) (f i) = d i := by
    unfold f d Graph.localX
    rw [mean_sub, mean_const (G.row i), mean_mul]
  have hd1 (i : V) : 1 ≤ d i := by
    have h := mean_mono (G.q0 i) (f := fun _ => 1) (hf i)
    rwa [mean_const (G.row i), hd i] at h
  have hd0 (i : V) : 0 < d i := lt_of_lt_of_le zero_lt_one (hd1 i)
  have hz : 0 < Z := by
    have h := mean_mono G.μ0 (f := fun _ => 1) hd1
    rw [mean_const G.total] at h
    exact lt_of_lt_of_le zero_lt_one h
  let m := fun i => G.μ i*d i/Z
  let q := fun i j => G.q i j*f i j/d i
  have hw (i j : V) : m i*q i j = G.μ i*G.q i j*(f i j/Z) := by
    have := hd0 i
    unfold m q
    field_simp
  let H : Graph V := {
    μ := m
    q := q
    μ0 := fun i => div_nonneg (mul_nonneg (G.μ0 i) (hd0 i).le) hz.le
    q0 := fun i j => div_nonneg (mul_nonneg (G.q0 i j) (zero_le_one.trans (hf i j))) (hd0 i).le
    total := by
      unfold m
      rw [← Finset.sum_div]
      exact div_self hz.ne'
    row := by
      intro i
      unfold q
      rw [← Finset.sum_div]
      change mean (G.q i) (f i) / d i = 1
      rw [hd, div_self (hd0 i).ne']
    balance := by
      intro i j
      rw [hw, hw, G.balance i j, hs i j] }
  refine ⟨H, fun i j => f i j/Z, fun i j => div_pos (zero_lt_one.trans_le (hf i j)) hz, hw, ?_⟩
  intro i j
  change race (G.q i j*f i j/d i) (G.q j i*f j i/d j) = _
  rw [hs j i]
  exact race_identity (zero_lt_one.trans_le (hf i j)) (hd0 i) (hd0 j) _ _

lemma tiltRace_nonneg (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    0 ≤ tiltRace (corr v i j) (G.localX v i) (G.localX v j) (G.q i j) (G.q j i) := by
  obtain ⟨H, _, _, _, he⟩ := tilted_graph G hv
  have hr : H.q j i ≤ 1 := by
    rw [← H.row j]
    exact Finset.single_le_sum (fun k _ => H.q0 j k) (Finset.mem_univ i)
  rw [← he]
  exact (race_bounds (H.q0 i j) (H.q0 j i) hr).1

/-- Greedy packing with clocks tilted toward less favorable planar correlations.
The resulting matching is evaluated with the original edge weights and scores. -/
theorem tilted_pack (hv : ∀ i, ‖v i‖ = 1) (σ : V → V → ℝ) (hσ : ∀ i j, 0 ≤ σ i j) :
    ∃ b : Matching G, G.arc (fun i j =>
      tiltRace (corr v i j) (G.localX v i) (G.localX v j) (G.q i j) (G.q j i) * σ i j)
      ≤ b.profit σ := by
  obtain ⟨H, w, hw, hweight, hrace⟩ := tilted_graph G hv
  obtain ⟨E, hp, hd, h⟩ := packing H (σ := fun i j => σ i j / w i j)
    (fun i j => div_nonneg (hσ i j) (hw i j).le)
  have hpos : ∀ e ∈ E, 0 < weight G e := by
    rintro ⟨i,j⟩ he
    have h' := hp (i,j) he
    rw [hweight] at h'
    exact pos_of_mul_pos_left h' (hw i j).le
  refine ⟨⟨E,hpos,hd⟩, ?_⟩
  rw [arc_sum] at h ⊢
  refine le_trans (le_of_eq ?_) (h.trans (le_of_eq ?_))
  · refine Finset.sum_congr rfl ?_
    rintro ⟨i,j⟩ _
    rw [hweight, hrace]
    have := hw i j
    field_simp
  · change _ = ∑ e ∈ E, 2 * weight G e * σ e.1 e.2
    refine Finset.sum_congr rfl ?_
    rintro ⟨i,j⟩ _
    rw [hweight]
    have := hw i j
    field_simp

end QuantumXY.Refined
