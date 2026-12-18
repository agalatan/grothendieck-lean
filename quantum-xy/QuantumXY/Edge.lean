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

private lemma sum_bound {u v a b t e d : ℝ} (h : Side u a (beta t) e)
    (k : Side v b (beta t) d) (ht : -1 ≤ t) (hm : a*b ≤ 4*u*v) :
    a+b ≤ ceiling t (a*b)+4000*(e+d) := by
  have hw : a*b ≤ 1 := by nlinarith [h.a0, h.a1, k.a1]
  have h₀ := mul_nonneg h.a0 k.a0
  have he := add_nonneg h.e0 k.e0
  unfold ceiling
  rcases le_total (beta t) (999/1000) with hb | hb
  · have hp := product_bound h k (by unfold beta; linarith) (by linarith) hm
    have hg : 1/1000 ≤ 1-beta t*(a*b) := by nlinarith
    by_cases hs : 0 ≤ a+b-1-beta t*(a*b)
    · linarith only [hp, mul_le_mul_of_nonneg_right hg hs, h₀]
    · linarith
  linarith only [mul_nonneg (sub_nonneg.mpr h.a1) (sub_nonneg.mpr k.a1),
    mul_le_mul_of_nonneg_right hb h₀, he]

private lemma cross_bound {u v a b t e d : ℝ} (h : Side u a (beta t) e)
    (k : Side v b (beta t) d) (ht : -1 ≤ t) :
    b*u+a*v ≤ (a+b)/2-(1-beta t)*(a*b)+4000*(e+d) := by
  have hp := mul_nonneg (by unfold beta; linarith : 0 ≤ beta t) (mul_nonneg h.a0 k.a0)
  linarith only [mul_le_mul_of_nonneg_left h.triangle k.a0,
    mul_le_mul_of_nonneg_left k.triangle h.a0, mul_le_mul_of_nonneg_left h.u1 hp,
    mul_le_mul_of_nonneg_left k.u1 hp, mul_le_mul_of_nonneg_right k.a1 h.e0,
    mul_le_mul_of_nonneg_right h.a1 k.e0, h.e0, k.e0]

/-- Probability of the edge winning its exponential race times its positive
gain. The last two inputs are the primal row means. This evaluates to zero
on an absent edge when both directed transition probabilities vanish. -/
def bonus (t q q' r r' : ℝ) : ℝ :=
  max (max ((q*q'*reward t - loss*(charge r*q'+charge r'*q)) / (q+q'-q*q'))
    ((q*q'*smallReward t - smallLoss*(smallCharge r*q'+smallCharge r'*q)) /
      (q+q'-q*q'))) 0

set_option maxHeartbeats 800000 in
private lemma race {t q q' r r' y y' e d : ℝ}
    (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    reward t*(share y q * share y' q') -
      loss*(intercept*(share y q + share y' q')+gradient*(share y' q'*U y+share y q*U y')) ≤
      (2*(share y q + share y' q')-2*(share y' q'*U y+share y q*U y')-share y q*share y' q') *
      (bonus t q q' r r' + (e+d)) := by
  let G := bonus t q q' r r'
  let D := q+q'-q*q'
  have hq := hy.q0
  have hq' := hy'.q0
  have h₁ : q ≤ D := by unfold D; nlinarith [hy.cap, hy.y1]
  have h₂ : q' ≤ D := by unfold D; nlinarith [hy'.cap, hy'.y1]
  have hn : q*q'*reward t - loss*(charge r*q'+charge r'*q) ≤ D*G := by
    rcases (hq.trans h₁).eq_or_lt with hD | hD
    · have h : q = 0 := by linarith
      have h' : q' = 0 := by linarith
      rw [← hD, h, h']
      simp
    rw [mul_comm D]
    exact (div_le_iff₀ hD).mp ((le_max_left _ _).trans (le_max_left _ _))
  have he := hy.e0
  have he' := hy'.e0
  have hh : q*q'*reward t - loss*(charge y*q'+charge y'*q) ≤ D*(G+(e+d)) := by
    unfold charge loss α at hn ⊢
    linarith only [hn, mul_le_mul_of_nonneg_right hr hq', mul_le_mul_of_nonneg_right hr' hq,
      mul_le_mul_of_nonneg_left h₂ he, mul_le_mul_of_nonneg_left h₁ he',
      mul_nonneg he hq', mul_nonneg he' hq]
  have hp : 0 < 1+y := by linarith [hy.y0]
  have hp' : 0 < 1+y' := by linarith [hy'.y0]
  unfold G D charge loss α at hh
  unfold share U intercept gradient loss α
  field_simp
  linarith only [hh]

set_option maxHeartbeats 800000 in
private lemma race_small {t q q' r r' y y' e d : ℝ}
    (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    smallReward t*(share y q * share y' q') -
      smallLoss*(smallIntercept*(share y q + share y' q')+smallGradient*(share y' q'*U y+share y q*U y')) ≤
      (2*(share y q + share y' q')-2*(share y' q'*U y+share y q*U y')-share y q*share y' q') *
      (bonus t q q' r r' + (e+d)) := by
  let G := bonus t q q' r r'
  let D := q+q'-q*q'
  have hq := hy.q0
  have hq' := hy'.q0
  have h₁ : q ≤ D := by unfold D; nlinarith [hy.cap, hy.y1]
  have h₂ : q' ≤ D := by unfold D; nlinarith [hy'.cap, hy'.y1]
  have hn : q*q'*smallReward t - smallLoss*(smallCharge r*q'+smallCharge r'*q) ≤ D*G := by
    rcases (hq.trans h₁).eq_or_lt with hD | hD
    · have h : q = 0 := by linarith
      have h' : q' = 0 := by linarith
      rw [← hD, h, h']
      simp
    rw [mul_comm D]
    exact (div_le_iff₀ hD).mp ((le_max_right _ _).trans (le_max_left _ _))
  have he := hy.e0
  have he' := hy'.e0
  have hh : q*q'*smallReward t - smallLoss*(smallCharge y*q'+smallCharge y'*q) ≤ D*(G+(e+d)) := by
    unfold smallCharge smallLoss α at hn ⊢
    linarith only [hn, mul_le_mul_of_nonneg_right hr hq', mul_le_mul_of_nonneg_right hr' hq,
      mul_le_mul_of_nonneg_left h₂ he, mul_le_mul_of_nonneg_left h₁ he',
      mul_nonneg he hq', mul_nonneg he' hq]
  have hp : 0 < 1+y := by linarith [hy.y0]
  have hp' : 0 < 1+y' := by linarith [hy'.y0]
  unfold G D smallCharge smallLoss α at hh
  unfold share U smallIntercept smallGradient smallLoss α
  field_simp
  linarith only [hh]

private lemma cost_bounds {F : ℝ → ℝ} {x : Row} {f : Bool} (hc : x.Certified F f)
    {u v a b e d : ℝ} (h : Side u a (beta x.t) e) (k : Side v b (beta x.t) d) :
    a*price u + b*price v ≤ A*(a+b) ∧
    a*price u + b*price v ≤ x.h+x.d*(a*b)+4000*(e+d) := by
  have hp := mul_nonneg h.a0 k.a0
  have he := add_nonneg h.e0 k.e0
  have hmul : a*price u*(b*price v) ≤ A^2*(a*b) := by
    have hh := mul_le_mul (price_le u) (price_le v) (price_nonneg v) (by norm_num [A])
    linarith only [mul_le_mul_of_nonneg_left hh hp]
  constructor
  · linarith only [mul_le_mul_of_nonneg_left (price_le u) h.a0,
      mul_le_mul_of_nonneg_left (price_le v) k.a0]
  have h₁ := endpoint_cap hc.knot hc.right le_rfl (by norm_num) h.u0 h.u1 h.a1 h.e0 h.triangle
  have h₂ := endpoint_cap hc.knot hc.right le_rfl (by norm_num) k.u0 k.u1 k.a1 k.e0 k.triangle
  exact pair_cap hp hc.pos hc.nonneg (by positivity)
    (by linarith only [h₁, h.e0, k.e0]) (by linarith only [h₂, h.e0, k.e0])
    (hmul.trans (mul_le_mul_of_nonneg_right hc.product hp))

/-- Keep u+v in the triangle bound. The resulting product coefficient
is exactly the one paid by the two shifted prices. -/
private lemma shifted_cost {F : ℝ → ℝ} {x : Row} (hc : x.Certified F false)
    {u v a b e d : ℝ} (h : Side u a (beta x.t) e) (k : Side v b (beta x.t) d) :
    a*price u + b*price v ≤ x.w + x.l*smallMargin x (a+b) (a*b) (b*u+a*v) + 2*(4000*(e+d)) := by
  have ht := hc.tilt rfl
  have hl := hc.valid.2.1
  have hj := hc.valid.2.2.1.trans hc.valid.2.2.2.1
  have hs : 0 ≤ x.l*fixedCost :=
    mul_nonneg hl (by norm_num [fixedCost,smallLoss,smallGradient,smallIntercept,α])
  have hs' : x.l*fixedCost ≤ 3/10 := by
    unfold fixedCost smallLoss smallIntercept smallGradient α
    linarith only [hj]
  have h₁ := endpoint_cap ht.2.2.1 ht.2.2.2.1 hs hs' h.u0 h.u1 h.a1 h.e0 h.triangle
  have h₂ := endpoint_cap ht.2.2.1 ht.2.2.2.1 hs hs' k.u0 k.u1 k.a1 k.e0 k.triangle
  have hp := Row.price_product ht hl h.u0 h.u1 k.u0 k.u1
  have hd := nonneg_of_mul_nonneg_right
    ((mul_nonneg (add_nonneg (price_nonneg u) hs)
      (add_nonneg (price_nonneg v) hs)).trans hp) ht.1
  have hm := mul_nonneg h.a0 k.a0
  have he := add_nonneg h.e0 k.e0
  have hh := pair_cap hm ht.1 hd (show 0 ≤ 4000*(e+d) by positivity)
    (show a*(price u+x.l*fixedCost) ≤ x.v+4000*(e+d) by linarith only [h₁,h.e0,k.e0])
    (show b*(price v+x.l*fixedCost) ≤ x.v+4000*(e+d) by linarith only [h₂,h.e0,k.e0])
    (by linarith only [mul_le_mul_of_nonneg_right hp hm])
  have hx : b*u+a*v ≤ (a+b)/2-a*b+beta x.t*(a*b)*(u+v)+2*(e+d) := by
    linarith only [mul_le_mul_of_nonneg_left h.triangle k.a0,
      mul_le_mul_of_nonneg_left k.triangle h.a0,
      mul_le_mul_of_nonneg_right k.a1 h.e0, mul_le_mul_of_nonneg_right h.a1 k.e0]
  simp only [smallMargin, fixedCost, smallIntercept, smallGradient, smallLoss, α] at hh ⊢
  linarith only [hh, ht.2.1, he, mul_le_mul_of_nonneg_left hx hl,
    mul_le_mul_of_nonneg_right hj he]

theorem edge_cost {F : ℝ → ℝ} (hf : Phase F) {t y y' q q' e d r r' : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hminor : q*q' ≤ y*y') (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    share y q * price (U y) + share y' q' * price (U y') ≤
      4*c+surplus F t+J*bonus t q q' r r'+60000*(e+d) := by
  obtain ⟨x, f, rfl, hc⟩ := Row.covered hf ht ht'
  have h := side hy
  have k := side hy'
  have hm : share y q * share y' q' ≤ 4*U y*U y' := by
    have hp : 0 < 1+y := by linarith [hy.y0]
    have hp' : 0 < 1+y' := by linarith [hy'.y0]
    unfold share U
    field_simp
    linarith only [hminor]
  have h₀ := mul_nonneg h.a0 k.a0
  have hX : share y q * share y' q' ≤ share y' q'*U y+share y q*U y' := by
    nlinarith only [h₀, mul_nonneg k.a0 h.u0, mul_nonneg h.a0 k.u0,
      sq_nonneg (share y' q'*U y-share y q*U y'), mul_le_mul_of_nonneg_left hm h₀]
  have he := add_nonneg h.e0 k.e0
  have hG : 0 ≤ bonus x.t q q' r r' := le_max_right _ _
  have ha := mul_le_mul_of_nonneg_left k.a1 h.a0
  have hb := mul_le_mul_of_nonneg_right h.a1 k.a0
  obtain ⟨hfl, hcap⟩ := cost_bounds hc h k
  have hd : 0 ≤ 2*(share y q + share y' q') -
      2*(share y' q'*U y+share y q*U y')-share y q*share y' q' := by
    linarith only [ha,k.a0,mul_le_mul_of_nonneg_left h.u1 k.a0,
      mul_le_mul_of_nonneg_left k.u1 h.a0]
  have hh := edge_scalar hf hc ht ht' h₀ hd (by linarith only [ha,hb])
    (by linarith only [h.a1, k.a1])
    (sum_bound h k ht hm) hX (cross_bound h k ht) (by positivity) (add_nonneg hG he)
    hfl hcap (by intro hf; subst f; exact shifted_cost hc h k) (race_small hy hy' hr hr')
    (race hy hy' hr hr')
  unfold J c at hh ⊢
  linarith only [he, hh]

/-- Joint payment by matching, Gaussian surplus and the entangled-pair gain. -/
theorem edge_loss {F : ℝ → ℝ} (hf : Phase F) {t y y' q q' e d z r r' : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hminor : q*q' ≤ y*y') (hz : z ≤ 1) (hr : r ≤ y+e) (hr' : r' ≤ y'+d) :
    (share y q * price (U y) + share y' q' * price (U y'))*z/4 ≤
      c*max z 0 + (1-c)*(keep * excess F t + bonus t q q' r r') + 15000*(e+d) := by
  have h := edge_cost hf ht ht' hy hy' hminor hr hr'
  have hE := add_nonneg (mul_nonneg (by norm_num [loss] : (0 : ℝ) ≤ 1-2*loss) (excess_nonneg hf ht ht'))
    (show 0 ≤ bonus t q q' r r' from le_max_right _ _)
  have he := add_nonneg hy.e0 hy'.e0
  unfold surplus J keep c at h
  unfold keep c
  rcases le_total z 0 with hz' | hz'
  · have h₀ := add_nonneg (mul_nonneg (side hy).a0 (price_nonneg (U y)))
      (mul_nonneg (side hy').a0 (price_nonneg (U y')))
    rw [max_eq_right hz']
    linarith only [mul_nonpos_of_nonneg_of_nonpos h₀ hz', hE, he]
  · rw [max_eq_left hz']
    linarith only [mul_le_mul_of_nonneg_right h hz', mul_le_mul_of_nonneg_left hz hE,
      mul_le_mul_of_nonneg_left hz he]

end QuantumXY
