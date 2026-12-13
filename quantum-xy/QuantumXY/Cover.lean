import QuantumXY.Bands

/-! A certificate row for every correlation, with its endpoint cap and the
lower angular estimates needed to use the two polynomial inequalities. -/
noncomputable section
namespace QuantumXY.Row

structure Certified (F : ℝ → ℝ) (x : Row) (f : Bool) : Prop where
  knot : Knot x.t x.h 0
  right : x.t ≤ 98/100 ∨ A+0 ≤ x.h
  pos : 0 < x.h
  nonneg : 0 ≤ x.d
  product : A^2 ≤ x.h*x.d
  budget : x.w ≤ 4*c+surplus F x.t
  gain : x.r ≤ reward x.t
  valid : Valid x f
  tilt : f = false → Tilt x

def Covered (F : ℝ → ℝ) (t : ℝ) : Prop :=
  ∃ (x : Row) (f : Bool), x.t = t ∧ Certified F x f

set_option maxHeartbeats 1200000 in
private lemma cover {p q h k a b r l l' j j' v v' t : ℝ} {f : Bool} {F : ℝ → ℝ}
    (hs : Strip p q h k a b r l l' j j' v v' f) (hp : Knot p h 0) (hq : Knot q k 0)
    (hpq : p < q) (hh : 0 < h) (hhk : h ≤ k) (hr : q ≤ 98/100 ∨ A+0 ≤ h)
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
  have hb := knot_blend hz hz' hpq.le hhk hp hq
  rw [blend_const] at hb
  refine ⟨mix (node p h a b r l j v) (node q k a b r l' j' v') z, f, ht,
    hb, ?_, hh.trans_le hH, ?_, ?_, ?_, ?_, valid_mix hs.1 hz hz', ?_⟩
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
  · intro hf
    obtain ⟨hx,hy,ho⟩ := hs.2 hf
    exact tilt_blend hz hz' hpq.le hx hy ho

set_option maxHeartbeats 2000000 in
theorem covered {F : ℝ → ℝ} (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    Covered F t := by
  have hm : tangent (-3/5) t ≤ phaseFloor t :=
    (le_max_left _ _).trans (le_max_right _ _)
  have he : tangent (0/5) t ≤ phaseFloor t := by
    rw [zero_div]
    exact le_max_left _ _
  have hp : tangent (3/5) t ≤ phaseFloor t :=
    (le_max_right _ _).trans (le_max_right _ _)
  have hl : -100/100 ≤ t := by linarith
  have hr : t ≤ 100/100 := by linarith
  rcases le_total t (0/100) with h0 | h0
  · refine cover strip0 knotNeg100_4100 knot0_4100 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) hl h0 ?_ hm
    have hn := negative_phase hf ht (by linarith : t ≤ 0)
    unfold surplus J keep c loss excess α
    linarith
  rcases le_total t (30/100) with h1 | h1
  · refine cover strip1 knot0_4450 knot30_4450 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h0 h1 ?_ he
    exact line265 hf h0 h1
  rcases le_total t (42/100) with h2 | h2
  · refine cover strip2 knot30_4420 knot42_4614 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h1 h2 ?_ hp
    exact line360 hf h1 h2
  rcases le_total t (51/100) with h3 | h3
  · refine cover strip3 knot42_4614 knot51_4777 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h2 h3 ?_ hp
    exact line470 hf h2 h3
  rcases le_total t (59/100) with h4 | h4
  · refine cover strip4 knot51_4777 knot59_4939 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h3 h4 ?_ hp
    exact line550 hf h3 h4
  rcases le_total t (64/100) with h5 | h5
  · refine cover strip5 knot59_4939 knot64_5050 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h4 h5 ?_ hp
    linarith [surplus_nonneg hf ht ht']
  rcases le_total t (69/100) with h6 | h6
  · refine cover strip6 knot64_5050 knot69_5169 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h5 h6 ?_ hp
    exact line665 hf h5 h6
  rcases le_total t (75/100) with h7 | h7
  · refine cover strip7 knot69_5169 knot75_5327 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h6 h7 ?_ hp
    exact line715 hf h6 h7
  rcases le_total t (85/100) with h8 | h8
  · refine cover strip8 knot75_5327 knot85_5635 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h7 h8 ?_ hp
    exact line800 hf (by linarith) (by linarith)
  rcases le_total t (98/100) with h9 | h9
  · refine cover strip9 knot85_5635 knot98_6321 (by norm_num)
      (by norm_num) (by norm_num) (by norm_num [A]) h8 h9 ?_ hp
    exact line800 hf (by linarith) (by linarith)
  refine cover strip10 knot98_6321 knot100_6321 (by norm_num)
    (by norm_num) (by norm_num) (by norm_num [A]) h9 hr ?_ hp
  exact line800 hf (by linarith) (by linarith)

end QuantumXY.Row
