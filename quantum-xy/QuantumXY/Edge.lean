import QuantumXY.Allowance

/-! Local edge geometry for both optimal and approximately optimal SDP vectors.
The additive errors are norms of the complementary slackness residuals. -/
noncomputable section
namespace QuantumXY

def share (y q : ℝ) : ℝ := 2*q/(1+y)

/-- The last bound is the squared triangle inequality. The penultimate bound
uses the existence of exact optimal vectors, even when t is approximate. -/
structure EndPoint (y q t e : ℝ) : Prop where
  y0 : 0 ≤ y
  y1 : y ≤ 1
  q0 : 0 ≤ q
  e0 : 0 ≤ e
  e2 : e ≤ 2
  cap : q-y ≤ 1-q
  triangle : y^2+q^2-2*y*q*t ≤ (1-q+e)^2

private structure Side (u a β e : ℝ) : Prop where
  u0 : 0 ≤ u
  u1 : u ≤ 1/2
  a0 : 0 ≤ a
  a1 : a ≤ 1
  e0 : 0 ≤ e
  triangle : 2*u*(1-β*a) ≤ (1-a)+4*e

private lemma side {y q t e : ℝ} (h : EndPoint y q t e) :
    Side (U y) (share y q) (beta t) e := by
  obtain ⟨hu, hu'⟩ := unit_bounds h.y0 h.y1
  have hp : 0 < 1+y := by linarith [h.y0]
  have hq := h.q0
  refine ⟨hu, hu', by unfold share; positivity, ?_, h.e0, ?_⟩
  · exact (div_le_iff₀ hp).mpr (by linarith [h.cap])
  · have he := h.e0
    have he' := mul_le_mul_of_nonneg_left (show 1 ≤ (1+y)^2 by nlinarith [h.y0]) he
    unfold share U beta
    field_simp
    linarith only [h.triangle, mul_nonneg hq he, he',
      mul_le_mul_of_nonneg_right h.e2 he]

private lemma shrink {u a β e : ℝ} (h : Side u a β e) (hβ : 0 ≤ β) (hβ' : β ≤ 1) :
    0 ≤ 1-β*a ∧ 0 ≤ 2*u*(1-β*a) ∧ 2*u*(1-β*a) ≤ 1 := by
  have hh : 0 ≤ 1-β*a := by nlinarith [h.a0, h.a1]
  exact ⟨hh, mul_nonneg (by linarith [h.u0]) hh, by
    nlinarith [h.u0, h.u1, mul_nonneg hβ h.a0]⟩

private lemma product_bound {u v a b β e d : ℝ} (h : Side u a β e) (k : Side v b β d)
    (hβ : 0 ≤ β) (hβ' : β ≤ 1) (hm : a*b ≤ 4*u*v) :
    (1-β*(a*b))*(a+b-1-β*(a*b)) ≤ 4*(e+d) := by
  obtain ⟨p, _, _⟩ := shrink h hβ hβ'
  obtain ⟨q, hY, hY'⟩ := shrink k hβ hβ'
  have ha := sub_nonneg.mpr h.a1
  linarith only [mul_le_mul_of_nonneg_right hm (mul_nonneg p q),
    mul_le_mul_of_nonneg_right h.triangle hY, mul_le_mul_of_nonneg_left k.triangle ha,
    mul_le_mul_of_nonneg_left hY' h.e0,
    mul_le_mul_of_nonneg_right (show 1-a ≤ 1 by linarith [h.a0]) k.e0]

private lemma sum_bound {u v a b β e d : ℝ} (h : Side u a β e) (k : Side v b β d)
    (hβ : 0 ≤ β) (hβ' : β ≤ 99/100) (hm : a*b ≤ 4*u*v) :
    a+b ≤ 1+β*(a*b)+400*(e+d) := by
  have ht := product_bound h k hβ (by linarith) hm
  have hw : a*b ≤ 1 := by nlinarith [h.a0, h.a1, k.a1]
  have hg : 1/100 ≤ 1-β*(a*b) := by nlinarith
  by_cases hs : 0 ≤ a+b-1-β*(a*b)
  · linarith only [ht, mul_le_mul_of_nonneg_right hg hs]
  · linarith [h.e0, k.e0]

/-- Probability of the edge winning its exponential race times its positive
gain. The last two inputs are the primal row means. This evaluates to zero
on an absent edge when both directed transition probabilities vanish. -/
def bonus (t q q' r r' : ℝ) : ℝ :=
  max ((q*q'*reward t - loss/2*((1+r)*q'+(1+r')*q)) / (q+q'-q*q')) 0

private lemma race {t q q' r r' y y' e d : ℝ}
    (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hyq : q*q' ≤ y*y') (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    reward t*(share y q * share y' q') - loss*(share y q + share y' q') ≤
      (2*(share y q + share y' q') - 3*(share y q * share y' q')) *
      (bonus t q q' r r' + (e+d)) := by
  let G := bonus t q q' r r'
  let D := q+q'-q*q'
  have hq := hy.q0
  have hq' := hy'.q0
  have h₁ : q ≤ D := by unfold D; nlinarith [hy.cap, hy.y1]
  have h₂ : q' ≤ D := by unfold D; nlinarith [hy'.cap, hy'.y1]
  have hg : 0 ≤ G := le_max_right _ _
  have hn : q*q'*reward t - loss/2*((1+r)*q'+(1+r')*q) ≤ D*G := by
    rcases (hq.trans h₁).eq_or_lt with hD | hD
    · have h : q = 0 := by linarith
      have h' : q' = 0 := by linarith
      rw [← hD, h, h']
      simp
    rw [mul_comm D]
    exact (div_le_iff₀ hD).mp (le_max_left _ _)
  have he := hy.e0
  have he' := hy'.e0
  have hh : q*q'*reward t - loss/2*((1+y)*q'+(1+y')*q) ≤ D*(G+(e+d)) := by
    unfold loss at hn ⊢
    linarith only [hn, mul_le_mul_of_nonneg_right hr hq', mul_le_mul_of_nonneg_right hr' hq,
      mul_le_mul_of_nonneg_left h₂ he, mul_le_mul_of_nonneg_left h₁ he',
      mul_nonneg he hq', mul_nonneg he' hq]
  have hx : 2*q*q' ≤ q*y'+q'*y := by
    have h := mul_nonneg hq hq'
    nlinarith only [h, mul_nonneg hq hy'.y0, mul_nonneg hq' hy.y0,
      sq_nonneg (q*y'-q'*y), mul_le_mul_of_nonneg_left hyq h]
  have hbig : D ≤ q*(1+y')+q'*(1+y)-3*q*q' := by unfold D; linarith only [hx]
  have hfinal := hh.trans (mul_le_mul_of_nonneg_right hbig (add_nonneg hg (add_nonneg he he')))
  have hp : 0 < 1+y := by linarith [hy.y0]
  have hp' : 0 < 1+y' := by linarith [hy'.y0]
  unfold G at hfinal
  unfold share
  field_simp
  linarith only [hfinal]

theorem edge_cost {F : ℝ → ℝ} (hf : Phase F) {t y y' q q' e d r r' : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hminor : q*q' ≤ y*y') (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    A*(share y q + share y' q') ≤
      4*c+4*(1-c)*(excess F t + bonus t q q' r r')+2804*(e+d) := by
  have h := side hy
  have k := side hy'
  have hm : share y q * share y' q' ≤ 4*U y*U y' := by
    have hp : 0 < 1+y := by linarith [hy.y0]
    have hp' : 0 < 1+y' := by linarith [hy'.y0]
    unfold share U
    field_simp
    linarith only [hminor]
  have hs : t ≤ 49/50 → share y q + share y' q' ≤
      1+beta t*(share y q * share y' q')+400*(e+d) := by
    intro ht2
    exact sum_bound h k (by unfold beta; linarith) (by unfold beta; linarith) hm
  have he := add_nonneg h.e0 k.e0
  have hG : 0 ≤ bonus t q q' r r' := le_max_right _ _
  have ha := mul_le_mul_of_nonneg_left k.a1 h.a0
  have hb := mul_le_mul_of_nonneg_right h.a1 k.a0
  have hc := mul_nonneg (sub_nonneg.mpr h.a1) (sub_nonneg.mpr k.a1)
  have H := edge_scalar hf ht ht' (mul_nonneg h.a0 k.a0)
    (by linarith [h.a1]) (by linarith) (by linarith) (by positivity) hs
    (add_nonneg hG he) (race hy hy' hminor hr hr')
  unfold c at H ⊢
  linarith only [he, H]

/-- Joint payment by matching, Gaussian surplus and the entangled-pair gain. -/
theorem edge_loss {F : ℝ → ℝ} (hf : Phase F) {t y y' q q' e d z r r' : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hminor : q*q' ≤ y*y') (hz : z ≤ 1) (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    A*(share y q + share y' q')*z/4 ≤
      c*max z 0 + (1-c)*(excess F t + bonus t q q' r r') + 701*(e+d) := by
  have h := edge_cost hf ht ht' hy hy' hminor hr hr'
  have hE := add_nonneg (excess_nonneg hf ht ht')
    (show 0 ≤ bonus t q q' r r' from le_max_right _ _)
  have he := add_nonneg hy.e0 hy'.e0
  rcases le_total z 0 with hz' | hz'
  · have h0 := mul_nonneg (by norm_num [A] : 0 ≤ A) (add_nonneg (side hy).a0 (side hy').a0)
    rw [max_eq_right hz']
    unfold c
    linarith only [mul_nonpos_of_nonneg_of_nonpos h0 hz', hE, he]
  · rw [max_eq_left hz']
    unfold c at h ⊢
    linarith only [mul_le_mul_of_nonneg_right h hz', mul_le_mul_of_nonneg_left hz hE,
      mul_le_mul_of_nonneg_left hz he]

end QuantumXY
