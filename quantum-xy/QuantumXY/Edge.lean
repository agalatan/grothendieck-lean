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
    (hβ : 0 ≤ β) (hβ' : β ≤ 39/40) (hm : a*b ≤ 4*u*v) :
    a+b ≤ 1+β*(a*b)+160*(e+d) := by
  have ht := product_bound h k hβ (by linarith) hm
  have hw : a*b ≤ 1 := by nlinarith [h.a0, h.a1, k.a1]
  have hg : 1/40 ≤ 1-β*(a*b) := by nlinarith
  by_cases hs : 0 ≤ a+b-1-β*(a*b)
  · linarith only [ht, mul_le_mul_of_nonneg_right hg hs]
  · linarith [h.e0, k.e0]

private lemma radius_spec {t : ℝ} (ht : t ≤ 1) :
    0 ≤ radius t ∧ radius t ≤ 1 ∧ 2*radius t = 1+beta t*(radius t)^2 := by
  have hn := Real.sqrt_nonneg (1-beta t)
  have he := Real.sq_sqrt (show 0 ≤ 1-beta t by unfold beta; linarith)
  have hp : 0 < 1+Real.sqrt (1-beta t) := by linarith
  unfold radius
  refine ⟨by positivity, (div_le_iff₀ hp).mpr (by linarith), ?_⟩
  field_simp
  linarith only [he]

private lemma radius_bound {a b η t : ℝ} (ha : 0 ≤ a) (ha' : a ≤ 1)
    (hb : 0 ≤ b) (hb' : b ≤ 1) (hη : 0 ≤ η) (ht : -1 ≤ t) (ht' : t ≤ 19/20)
    (hs : a+b ≤ 1+beta t*(a*b)+η) :
    a*b ≤ (radius t)^2+40*η := by
  obtain ⟨hr, hr', hr2⟩ := radius_spec (show t ≤ 1 by linarith)
  let w := Real.sqrt (a*b)
  have hw : 0 ≤ w := Real.sqrt_nonneg _
  have hw2 : w^2 = a*b := Real.sq_sqrt (mul_nonneg ha hb)
  have hw' : w ≤ 1 := by nlinarith
  have ham : 2*w ≤ a+b := by nlinarith [sq_nonneg (a-b)]
  rcases le_total w (radius t) with h | h
  · nlinarith
  have hβ : 0 ≤ beta t := by unfold beta; linarith
  have hβ' : beta t ≤ 39/40 := by unfold beta; linarith
  have hp : 1/20 ≤ 2-beta t*(w+radius t) := by nlinarith
  have hdiff : w-radius t ≤ 20*η := by
    rw [← hw2] at hs
    linarith only [hs, ham, hr2, mul_le_mul_of_nonneg_left hp (sub_nonneg.mpr h)]
  nlinarith [mul_le_mul_of_nonneg_left (show w+radius t ≤ 2 by linarith) (sub_nonneg.mpr h)]

private lemma cost_le {u v a b : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) (ha : 0 ≤ a)
    (hb : 0 ≤ b) (hm : a*b ≤ 4*u*v) :
    K u*a + K v*b ≤ A*(a+b)-B*(a*b) := by
  have ha' : 0 ≤ a*u := mul_nonneg ha hu
  have hb' : 0 ≤ b*v := mul_nonneg hb hv
  have hm' : 0 ≤ a*b := mul_nonneg ha hb
  have h : a*b ≤ a*u+b*v := by
    nlinarith only [ha', hb', hm', sq_nonneg (a*u-b*v), mul_le_mul_of_nonneg_left hm hm']
  unfold K
  linarith only [mul_le_mul_of_nonneg_right (min_le_right L (A-B*u)) ha,
    mul_le_mul_of_nonneg_right (min_le_right L (A-B*v)) hb,
    mul_le_mul_of_nonneg_left h (by norm_num [B] : 0 ≤ B)]

private lemma cost_angle {F : ℝ → ℝ} (hf : Phase F)
    {t a b η : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) (hm : 0 ≤ a*b) (hη : 0 ≤ η)
    (hs : a+b ≤ 1+beta t*(a*b)+η) (hr : a*b ≤ (radius t)^2+40*η) :
    A*(a+b)-B*(a*b) ≤ allowance F t + 41*η := by
  have h := edge_scalar hf ht ht'
  have hu : max (A*beta t-B) 0 ≤ 1 := by unfold A B beta; exact max_le (by linarith) zero_le_one
  linarith only [h, mul_le_mul_of_nonneg_left hs (by norm_num [A] : 0 ≤ A),
    mul_le_mul_of_nonneg_left hr (le_max_right (A*beta t-B) 0),
    mul_le_mul_of_nonneg_right (le_max_left (A*beta t-B) 0) hm,
    mul_le_mul_of_nonneg_right hu hη, mul_le_mul_of_nonneg_right
      (show A ≤ 1 by norm_num [A]) hη]

theorem edge_cost {F : ℝ → ℝ} (hf : Phase F) {t y y' q q' e d : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hminor : q*q' ≤ y*y') :
    K (U y)*share y q + K (U y')*share y' q' ≤ allowance F t + 6560*(e+d) := by
  have h := side hy
  have k := side hy'
  have hm : share y q * share y' q' ≤ 4*U y*U y' := by
    have hp : 0 < 1+y := by linarith [hy.y0]
    have hp' : 0 < 1+y' := by linarith [hy'.y0]
    unfold share U
    field_simp
    linarith only [hminor]
  refine (cost_le h.u0 k.u0 h.a0 k.a0 hm).trans ?_
  rcases le_total t (19/20) with hsmall | hlarge
  · have hs := sum_bound h k (by unfold beta; linarith) (by unfold beta; linarith) hm
    have he : 0 ≤ 160*(e+d) := by linarith [h.e0, k.e0]
    have hr := radius_bound h.a0 h.a1 k.a0 k.a1 he ht hsmall hs
    linarith only [cost_angle hf ht ht' (mul_nonneg h.a0 k.a0) he hs hr]
  · have hcap : A*(share y q + share y' q')-B*(share y q*share y' q') ≤ 2*A-B := by
      unfold A B
      linarith only [h.a1, k.a1, mul_nonneg (sub_nonneg.mpr h.a1) (sub_nonneg.mpr k.a1)]
    linarith only [hcap, endpoint_scalar hf hlarge ht', h.e0, k.e0]

/-- Joint payment from the positive ZZ correlation and Gaussian surplus.
For exact complementary slackness both error terms vanish. -/
theorem edge_loss {F : ℝ → ℝ} (hf : Phase F) {t y y' q q' e d z : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hy' : EndPoint y' q' t d)
    (hminor : q*q' ≤ y*y') (hz : z ≤ 1) :
    (K (U y)*share y q + K (U y')*share y' q')*z/4 ≤
      c*max z 0 + (1-c)*excess F t + 1640*(e+d) := by
  have h := edge_cost hf ht ht' hy hy' hminor
  unfold allowance at h
  have hE := excess_nonneg hf ht ht'
  rcases le_total z 0 with hz' | hz'
  · have h0 := mul_nonneg (K_bounds (side hy).u1).1 (side hy).a0
    have h1 := mul_nonneg (K_bounds (side hy').u1).1 (side hy').a0
    rw [max_eq_right hz']
    unfold c
    linarith only [mul_nonpos_of_nonneg_of_nonpos (add_nonneg h0 h1) hz', hE, hy.e0, hy'.e0]
  · rw [max_eq_left hz']
    unfold c at h ⊢
    linarith only [mul_le_mul_of_nonneg_right h hz', mul_le_mul_of_nonneg_left hz hE,
      mul_le_mul_of_nonneg_left hz (add_nonneg hy.e0 hy'.e0)]

end QuantumXY
