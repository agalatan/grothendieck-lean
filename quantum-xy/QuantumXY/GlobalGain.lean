import QuantumXY.ScoreTransfer
import QuantumXY.WeightedGain
import QuantumXY.Edge
import QuantumXY.Primal

/-! From the local covariance test to the gain of the two matchings. The
dual scores and covariance multipliers occur only in the analysis. -/
noncomputable section
namespace QuantumXY.Refined

def Paid (t y v q r : ℝ) : Prop :=
  ∃ f g : ℝ, 0 ≤ f*q + g*r ∧
    deficit y v q r (W q r t (score t q r y v)) (S (score t q r y v)) f g = 0

def Uniform : Prop :=
  ∀ t y v q r : ℝ, -1 ≤ t → t ≤ 1 → 0 ≤ y → y ≤ 1 → 0 ≤ v → v ≤ 1 →
    0 ≤ q → 0 ≤ r → q*r ≤ y*v → 2*q ≤ 1+y → 2*r ≤ 1+v →
    2*q*(1-y*t) ≤ 1-y^2 + 4/100000 → 2*r*(1-v*t) ≤ 1-v^2 + 4/100000 →
    Paid t y v q r

private lemma swap_deficit (t y v q r f g : ℝ) :
    deficit y v q r (W q r t (score t q r y v)) (S (score t q r y v)) f g =
    deficit v y r q (W r q t (score t r q v y)) (S (score t r q v y)) g f := by
  have hs : score t q r y v = score t r q v y := by
    unfold score
    congr 1
    funext k
    unfold bid
    rw [add_comm (charge (lossK k) y / q)]
  have hw : race q r = race r q := by unfold race; rw [mul_comm q r, add_comm q r]
  unfold deficit W
  rw [hs, hw, add_comm (price y q), add_right_comm c (zeta y) (zeta v),
    add_comm (f*q), sub_right_comm _ (f*slope y q), add_right_comm _ (fee y q f)]

/-- Reversing an edge also reverses its two witnesses. -/
theorem Paid.symm {t y v q r : ℝ} (h : Paid t y v q r) : Paid t v y r q := by
  obtain ⟨f, g, hbill, h⟩ := h
  exact ⟨g, f, by linarith only [hbill], (swap_deficit t v y r q g f).trans h⟩

private lemma triangle_slack {y q t e : ℝ} (h : EndPoint y q t e) (he : e ≤ 1/100000) :
    2*q*(1-y*t) ≤ 1-y^2 + 4/100000 := by
  linarith only [h.triangle, mul_le_mul_of_nonneg_right h.e2 h.e0, mul_nonneg h.q0 h.e0, he]

private lemma price_bound {y q t e : ℝ} (h : EndPoint y q t e) : price y q ≤ 2 := by
  have hy := h.y0
  have hq : q ≤ 1 := by linarith only [h.cap,h.y1]
  have hk := K_upper y hy
  unfold L at hk
  unfold price
  rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
  linarith only [mul_le_mul_of_nonneg_right hk h.q0, hq, hy]

/-- At sufficiently small error the interval certificate applies. Otherwise
zero multipliers suffice, charging at most four units to the two endpoints. -/
private lemma local_gain (cert : Uniform) {t y v q r e d : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hv : EndPoint v r t d)
    (hm : q*r ≤ y*v) (hw : 0 ≤ W q r t (score t q r y v)) :
    ∃ f g : ℝ, 0 ≤ f*q + g*r ∧
      deficit y v q r (W q r t (score t q r y v)) (S (score t q r y v)) f g ≤
        400000*(e+d) := by
  rcases le_total (e+d) (1/100000) with h | h
  · obtain ⟨f, g, hbill, he⟩ := cert t y v q r ht ht' hy.y0 hy.y1 hv.y0 hv.y1 hy.q0 hv.q0 hm
      (by linarith only [hy.cap]) (by linarith only [hv.cap])
      (triangle_slack hy (by linarith only [h,hv.e0]))
      (triangle_slack hv (by linarith only [h,hy.e0]))
    refine ⟨f, g, hbill, he.le.trans ?_⟩
    exact mul_nonneg (by norm_num) (add_nonneg hy.e0 hv.e0)
  have hs : 0 ≤ S (score t q r y v) :=
    mul_nonneg (by norm_num [S,J,c,ρ] : 0 ≤ J*ρ) (score_nonneg _ _ _ _ _)
  have hz : 0 ≤ 400000*(e+d) := by linarith only [h]
  refine ⟨0, 0, by simp, ?_⟩
  simp only [deficit, fee, zero_mul, mul_zero, zero_pow (by decide : 2 ≠ 0),
    zero_div, add_zero, sub_zero, zero_sub, max_eq_left (neg_nonpos.mpr hs)]
  apply max_le hz
  rw [sub_le_iff_le_add, max_le_iff]
  refine ⟨add_nonneg hz hw, ?_⟩
  have hzy := (zeta_bounds hy.y0 hy.y1).1
  have hzv := (zeta_bounds hv.y0 hv.y1).1
  unfold c
  linarith only [price_bound hy, price_bound hv, hzy, hzv, hw, h]

variable {V H R : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R]

/-- Give an edge one orientation, so the two entries of a single witness
are used together. The diagonal has zero weight. -/
private lemma remainder_bound (cert : Uniform) {G : Graph V} {v w : V → R} {y : V → ℝ}
    (loopless : ∀ i, G.q i i = 0) (D : G.Dual y w) (hv : ∀ i, ‖v i‖ = 1) :
    ∃ f : V → V → ℝ, (∀ i j, 0 ≤ f i j * G.q i j + f j i * G.q j i) ∧
      remainder G y v (dualScore G y v) f ≤ 800000*mean G.μ (G.err y v) := by
  classical
  have hw := cash_nonneg G hv (σ := dualScore G y v) (fun _ _ ↦ score_nonneg _ _ _ _ _)
  have hrev (i j : V) : EndPoint (y j) (G.q j i) (corr v i j) (G.err y v j) := by
    rw [show corr v i j = corr v j i by unfold corr; rw [real_inner_comm]]
    exact D.endpoint hv j i
  choose p q hbill h using fun i j ↦
    local_gain cert (corr_bounds hv i j).1 (corr_bounds hv i j).2
      (D.endpoint hv i j) (hrev i j) (D.minor i j) (hw i j)
  let r := Fintype.equivFin V
  let f := fun i j ↦ if r i < r j then p i j else q j i
  refine ⟨f, fun i j ↦ ?_, ?_⟩
  · by_cases hij : i = j
    · subst j
      simp [loopless]
    have hn : r i ≠ r j := fun he ↦ hij (r.injective he)
    dsimp only [f]
    rcases lt_or_gt_of_ne hn with hl | hl
    · rw [ite_eq_left hl, ite_eq_right (not_lt.mpr hl.le)]
      exact hbill i j
    · rw [ite_eq_right (not_lt.mpr hl.le), ite_eq_left hl]
      linarith only [hbill j i]
  have ht : G.arc (fun i j ↦ 400000*(G.err y v i + G.err y v j)) =
      800000*mean G.μ (G.err y v) := by
    rw [Graph.arc_mul, Graph.arc_add, G.left, G.right]
    ring
  unfold remainder
  rw [← ht, arc_sum, arc_sum]
  refine Finset.sum_le_sum ?_
  rintro ⟨i,j⟩ _
  rcases (weight_nonneg G (i,j)).eq_or_lt with hz | hz
  · rw [← hz, zero_mul, zero_mul]
  have hn : r i ≠ r j := by
    intro he
    have hij := r.injective he
    subst j
    simp [weight, loopless] at hz
  apply mul_le_mul_of_nonneg_left _ hz.le
  dsimp only [f, cash, dualScore]
  rcases lt_or_gt_of_ne hn with hl | hl
  · rw [ite_eq_left hl, ite_eq_right (not_lt.mpr hl.le)]
    exact h i j
  · rw [ite_eq_right (not_lt.mpr hl.le), ite_eq_left hl, swap_deficit,
      add_comm (G.err y v i), show corr v i j = corr v j i by unfold corr; rw [real_inner_comm]]
    exact h j i

/-- The matching for the dual scores is used in the analysis alone. Both
its clock and singlet bounds transfer to the primal-score matching. -/
theorem global_gain (cert : Uniform) (P : Pauli V H) (G : Graph V)
    {ψ : H} {g v : V → EuclideanSpace ℝ V} (hμ : ∀ i, 0 < G.μ i)
    (loopless : ∀ i, G.q i i = 0) (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g)
    (hv : G.Primal v (1/10^22)) (a b : Matching G)
    (ha : ∀ d : Matching G, d.mass ≤ a.mass)
    (hb : ∀ d : Matching G, d.profit (Matching.net G v) ≤ b.profit (Matching.net G v)) :
    7350/10000 * G.energy g ≤ (1-c)*b.energy v + c*(1+2*a.mass) - 1/10^6 := by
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
  obtain ⟨p,hclock⟩ := Matching.pack G (dualScore G (G.localX w) v)
  simp only [max_eq_left (hσ _ _)] at hclock
  have hsing := P.singlet_profit G loopless hψ hg hσ (dualScore_symm G _ _) (b := d) hd
  obtain ⟨f,hf,hr⟩ := remainder_bound cert loopless D hv.1
  have hgain := gain_bound P hψ hg loopless hspin D hu hzu hv.1 gap hσ hf
    (hclock.trans (hd p)) hsing
  have hnet := score_transfer G (G.localX w) v b d loopless hv.1 hb
  have herr := (D.stability hv.1 gap).trans (show Real.sqrt (2*(1/10^22)) ≤ 3/(2*10^11)
    from Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩)
  unfold lower γ c at hgain
  unfold α at hgain henergy
  unfold c
  unfold δ at hnet
  linarith only [hgain, hnet, henergy, hr, herr, h]

end QuantumXY.Refined
