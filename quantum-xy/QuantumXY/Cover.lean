import QuantumXY.Bands

/-! A certificate row for every correlation, with its endpoint cap and the
lower angular estimates needed to use the two polynomial inequalities. -/
noncomputable section
namespace QuantumXY.Row

structure Certified (F : ℝ → ℝ) (x : Row) (f : Bool) : Prop where
  knot : Knot x.t x.h
  right : x.t ≤ 98/100 ∨ A ≤ x.h
  pos : 0 < x.h
  nonneg : 0 ≤ x.d
  product : A^2 ≤ x.h*x.d
  budget : x.w ≤ 4*c+surplus F x.t
  gain : x.r ≤ reward x.t
  valid : Valid x f

def Covered (F : ℝ → ℝ) (t : ℝ) : Prop :=
  ∃ (x : Row) (f : Bool), x.t = t ∧ Certified F x f

set_option maxHeartbeats 600000 in
private lemma cover {p q h k a b r t : ℝ} {f : Bool} {F : ℝ → ℝ}
    (hs : Strip p q h k a b r f) (hp : Knot p h) (hq : Knot q k)
    (hpq : p < q) (hh : 0 < h) (hhk : h ≤ k) (hr : q ≤ 98/100 ∨ A ≤ h)
    (hl : p ≤ t) (hu : t ≤ q) (he : a+b*t ≤ surplus F t)
    (hrw : tangent r t ≤ phaseFloor t) : Covered F t := by
  let z := (t-p)/(q-p)
  have hz : 0 ≤ z := div_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hpq.le)
  have hz' : z ≤ 1 := (div_le_iff₀ (sub_pos.mpr hpq)).mpr (by linarith)
  have ht : blend p q z = t := by
    have hd := sub_pos.mpr hpq
    unfold blend z
    field_simp
    ring
  have hk := hh.trans_le hhk
  have hd : A^2/k ≤ A^2/h := div_le_div_of_nonneg_left (sq_nonneg _) hh hhk
  have hH := (blend_bounds hz hz' hhk).1
  refine ⟨mix (node p h a b r) (node q k a b r) z, f, ht,
    knot_blend hz hz' hpq.le hhk hp hq, ?_, hh.trans_le hH, ?_, ?_, ?_, ?_, valid_mix hs hz hz'⟩
  · exact hr.imp (fun hp' => (blend_bounds hz hz' hpq.le).2.trans hp') (fun hk' => hk'.trans hH)
  · change 0 ≤ blend (A^2/h) (A^2/k) z
    unfold blend
    have := sub_nonneg.mpr hz'
    positivity
  · refine le_trans ?_ (blend_product hz hz' hhk hd)
    simp only [node]
    rw [mul_div_cancel₀ _ hh.ne', mul_div_cancel₀ _ hk.ne', blend_const]
  · simp only [mix, node, ht]
    unfold blend at ht ⊢
    linarith only [he, congrArg (b * ·) ht]
  · simp only [mix, node, ht]
    have hw := mul_le_mul_of_nonneg_left hrw (by norm_num [boost] : 0 ≤ boost)
    unfold reward
    rw [← ht] at hw ⊢
    unfold charge
    unfold tangent blend at hw ⊢
    linarith only [hw]

set_option maxHeartbeats 1000000 in
theorem covered {F : ℝ → ℝ} (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    Covered F t := by
  have hm : tangent (-62/100) t ≤ phaseFloor t :=
    (le_max_left _ _).trans (le_max_right _ _)
  have hp : tangent (62/100) t ≤ phaseFloor t :=
    (le_max_right _ _).trans (le_max_right _ _)
  rcases le_total t 0 with h0 | h0
  · refine cover strip0 (knot_low (by norm_num)) (knot_low (by norm_num)) (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) ht h0 ?_ hm
    have hn := negative_phase hf ht h0
    unfold surplus J keep c loss excess α
    linarith
  rcases le_total t (45/100) with h1 | h1
  · refine cover strip1 (knot_low (by norm_num)) (knot_low (by norm_num)) (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h0 h1 ?_ hp
    linarith [line45 hf (by linarith : 0/100 ≤ t) (by linarith)]
  rcases le_total t (58/100) with h2 | h2
  · refine cover strip2 (knot_low (by norm_num)) knot58 (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h1 h2 ?_ hp
    linarith [line52 hf (by linarith : 45/100 ≤ t) (by linarith)]
  rcases le_total t (64/100) with h3 | h3
  · refine cover strip3 knot58 knot64 (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h2 h3 ?_ hp
    linarith [surplus_nonneg hf (by linarith : -1 ≤ t) (by linarith)]
  rcases le_total t (70/100) with h4 | h4
  · refine cover strip4 knot64 knot70 (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h3 h4 ?_ hp
    linarith [line665 hf (by linarith : 64/100 ≤ t) (by linarith)]
  rcases le_total t (78/100) with h5 | h5
  · refine cover strip5 knot70 knot78 (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h4 h5 ?_ hp
    linarith [line70 hf (by linarith : 65/100 ≤ t) (by linarith)]
  rcases le_total t (86/100) with h6 | h6
  · refine cover strip6 knot78 knot86 (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h5 h6 ?_ hp
    linarith [line80 hf (by linarith : 78/100 ≤ t) (by linarith)]
  rcases le_total t (98/100) with h7 | h7
  · refine cover strip7 knot86 (knot_top (by norm_num)) (by norm_num)
      (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h6 h7 ?_ hp
    linarith [line80 hf (by linarith : 78/100 ≤ t) (by linarith)]
  refine cover strip8 (knot_top (by norm_num)) (knot_top (by norm_num)) (by norm_num)
    (by norm_num [A]) (by norm_num [A]) (by norm_num [A]) h7 ht' ?_ hp
  linarith [line80 hf (by linarith : 78/100 ≤ t) (by linarith)]

end QuantumXY.Row
