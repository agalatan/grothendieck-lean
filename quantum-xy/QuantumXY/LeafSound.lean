import QuantumXY.Domain
import QuantumXY.TripletSound
import QuantumXY.SmallRow

/-! Soundness of a single leaf. Narrowing uses the order, triangle and
minor constraints. The last check either pays the whole price from the
matching budget or supplies a triplet witness at each endpoint. -/
namespace QuantumXY.Refined.Cert
noncomputable section

private lemma val_le_iff {a b : ℕ} : val a ≤ val b ↔ a ≤ b := by
  rw [val_eq, val_eq, div_le_div_iff_of_pos_right (by norm_num)]
  exact Nat.cast_le

private lemma val2_le_iff {a b : ℕ} : val2 a ≤ val2 b ↔ a ≤ b := by
  unfold val2
  rw [div_le_div_iff_of_pos_right (by norm_num)]
  exact Nat.cast_le

private lemma val2_mul (a b : ℕ) : val2 (a*b) = val a * val b := by
  rw [val2, Nat.cast_mul, val_eq, val_eq]
  ring

private lemma val2_nonneg (a : ℕ) : 0 ≤ val2 a := by
  unfold val2
  positivity

private lemma le_min_val {x : ℝ} {a b : ℕ} (ha : x ≤ val a) (hb : x ≤ val b) :
    x ≤ val (min a b) := by
  rcases le_total a b with h | h
  · rw [min_eq_left h]; exact ha
  rw [min_eq_right h]; exact hb

private lemma limit_bound {x : ℝ} {a m : ℕ} (hx : x ≤ 1) (hm : x*val a ≤ val2 m) :
    x ≤ val (limit m a) := by
  unfold limit
  split
  · rwa [val_one]
  next h =>
    have ha := Nat.pos_of_ne_zero h
    have hu : m ≤ (1+m/a)*a := by
      rw [add_mul, one_mul, mul_comm (m/a) a]
      have := Nat.mod_lt m ha
      have := Nat.div_add_mod m a
      omega
    have hp : 0 < val a := by rw [val_eq]; positivity
    apply le_of_mul_le_mul_right _ hp
    rw [← val2_mul]
    exact hm.trans (val2_le_iff.mpr hu)

private lemma triangle {q y t : ℝ} {i : ℕ} (hq : 0 ≤ q) (hy : 0 ≤ y)
    (ht : 1+t ≤ val i) (h : 2*q*(1-y*t) ≤ 1-y^2 + 4/100000) :
    2*q*(1-y*(val i-1)) ≤ 1-y^2 + 4/100000 := by
  linarith only [h, mul_le_mul_of_nonneg_left ht (mul_nonneg hq hy)]

private lemma narrow {b : Box} {p : Point} (hp : Inside b p)
    (h₁ : p.q ≤ val (cap b.yl b.yh b.th)) (h₂ : p.r ≤ val (cap b.vl b.vh b.th)) :
    val b.u ≤ p.q ∧ p.q ≤ val b.a ∧ p.r ≤ val b.d ∧ b.u*b.rl ≤ b.yh*b.vh := by
  have hu : val b.u ≤ p.q := by
    unfold Box.u
    rcases le_total b.ql b.rl with h | h
    · rw [max_eq_right h]; exact hp.rl.trans p.order
    rw [max_eq_left h]; exact hp.ql
  have hm : p.q*p.r ≤ val2 (b.yh*b.vh) := by
    rw [val2_mul]
    exact p.minor.trans (mul_le_mul hp.yh hp.vh p.v0 (val_nonneg _))
  have hq : p.q ≤ 1 := by linarith only [p.side, p.y1]
  have ha : p.q ≤ val b.a :=
    le_min_val hp.qh (le_min_val h₁ (limit_bound hq
      ((mul_le_mul_of_nonneg_left hp.rl p.q0).trans hm)))
  have hr : p.r * val b.u ≤ val2 (b.yh*b.vh) := by
    rw [mul_comm]
    exact (mul_le_mul_of_nonneg_right hu p.r0).trans hm
  refine ⟨hu, ha, le_min_val hp.rh (le_min_val (p.order.trans ha)
    (le_min_val h₂ (limit_bound (p.order.trans hq) hr))), val2_le_iff.mp ?_⟩
  rw [val2_mul]
  exact (mul_le_mul hu hp.rl (val_nonneg _) p.q0).trans hm

private lemma owed_bound {b : Box} {p : Point} (ha : p.q ≤ val b.a) (hd : p.r ≤ val b.d)
    (hu : 2*K p.y/(1+p.y) ≤ val (upper b.yl b.yh))
    (hw : 2*K p.v/(1+p.v) ≤ val (upper b.vl b.vh))
    (hzy : val (fourZetaLo b.yh) ≤ 4*zeta p.y)
    (hzv : val (fourZetaLo b.vh) ≤ 4*zeta p.v) :
    price p.y p.q + price p.v p.r - 4*(c + zeta p.y + zeta p.v) ≤ val2 b.owed := by
  have hq := mul_le_mul hu ha p.q0 (val_nonneg _)
  have hr := mul_le_mul hw hd p.r0 (val_nonneg _)
  rw [← val2_mul] at hq hr
  have hh : upper b.yl b.yh * b.a + upper b.vl b.vh * b.d ≤
      b.owed + (278000 + fourZetaLo b.yh + fourZetaLo b.vh)*U := by
    unfold Box.owed
    omega
  have h := val2_le_iff.mpr hh
  unfold price c
  simp only [val2, val_eq, Nat.cast_add, Nat.cast_mul, U] at h hq hr hzy hzv ⊢
  push_cast at h hq hr
  linarith only [h, hq, hr, hzy, hzv]

private lemma reserve_one {u i : ℕ} {q y : ℝ} (hu : val u ≤ q) (hi : y ≤ val i)
    (hy : 0 ≤ y) :
    val (92416*u/(U+i)) ≤ zzCredit y q := by
  have hq := (val_nonneg u).trans hu
  rw [zzCredit_eq y q hq]
  have hp : 0 < 1+y := by linarith
  apply (le_div_iff₀ hp).mpr
  have hh : ((92416*u/(U+i) : ℕ) : ℝ) * (U+i) ≤ ((92416*u : ℕ) : ℝ) := by
    exact_mod_cast Nat.div_mul_le_self (92416*u) (U+i)
  refine (mul_le_mul_of_nonneg_left (add_le_add_right hi 1) (val_nonneg _)).trans ?_
  simp only [val_eq, U] at hu hh ⊢
  push_cast at hh ⊢
  linarith only [hu,hh]

private lemma reserve_bound {b : Box} {p : Point} (hp : Inside b p) (hu : val b.u ≤ p.q) :
    val2 b.reserve ≤ zzCredit p.y p.q + zzCredit p.v p.r := by
  have h := add_le_add (reserve_one hu hp.yh p.y0) (reserve_one hp.rl hp.vh p.v0)
  refine le_trans (le_of_eq ?_) h
  simp only [Box.reserve, val2, val_eq, Nat.cast_mul, Nat.cast_add, U]
  push_cast
  ring

private lemma bid_bound {b : Box} {p : Point} (k : ℕ) (hp : Inside b p)
    (hu : val b.u ≤ p.q) (ha : p.q ≤ val b.a) (hd : p.r ≤ val b.d)
    (hc : val (ph b.tl b.th) ≤ curve p.t) :
    val (b.value k) ≤ score p.t p.q p.r p.y p.v := by
  unfold Box.value
  split
  · next h =>
      have hl := hp.tl
      have hv := hp.vh
      have ht := val_mono h.2.1
      have hq := val_mono h.2.2.1
      have hg := val_mono h.2.2.2
      norm_num [val_eq] at hl ht hq hg hu hv ⊢
      exact small_row_score (by linarith only [hl, ht]) (by linarith only [hu, hq])
        p.r0 p.y1 (by linarith only [hg, hv])
  · exact gain_le_score hp.tl hu ha hp.rl hd hp.yh hp.vh hc

/-- Every admissible point in an accepted box has a valid edge comparison.
The three early rejections of the domain are impossible for such a point. -/
theorem leaf_sound {b : Box} {code : ℕ} (h : leaf b code = true) : Valid b := by
  intro p hp
  let k := if code % 8 = 0 then 0 else (code >>> 3) % 512
  simp only [leaf, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hy, hv⟩, ht⟩, h⟩ := h
  obtain ⟨h₁, h₂, h₃, h₃', hzy, h₄⟩ := star_bounds hp.yl hp.yh hy ht p.q0 p.side
    (triangle p.q0 p.y0 hp.th p.tri)
  obtain ⟨h₅, h₆, h₇, h₇', hzv, h₈⟩ := star_bounds hp.vl hp.vh hv ht p.r0 p.side'
    (triangle p.r0 p.v0 hp.th p.tri')
  obtain ⟨hu, ha, hd, hm⟩ := narrow hp h₄ h₈
  rcases h with ((h|h)|h)|h
  · exact (not_lt_of_ge (val_le_iff.mp (hu.trans ha)) h).elim
  · exact (not_lt_of_ge (val_le_iff.mp (hp.rl.trans hd)) h).elim
  · exact (not_lt_of_ge hm h).elim
  have hq : p.q ≤ 1 := by linarith only [p.side, p.y1]
  have hD := owed_bound ha hd h₁ h₅ hzy hzv
  obtain ⟨hc, he⟩ := phase_bounds hp.tl hp.th ht
  intro a v ha1 hv1 ha0 hv0 x z V Y hz hz1 hx hV hY
  have hj : b.yl ≤ U := (val_le_iff.mp (hp.yl.trans hp.yh)).trans hy
  have hk : b.vl ≤ U := (val_le_iff.mp (hp.vl.trans hp.vh)).trans hv
  have htlt := tiltLo_le hp.th hp.yl hp.vl hu hp.rl ha0 hv0 ht hj hk ha1 hv1
  obtain ⟨hw, hs⟩ := pot_bounds he htlt (bid_bound k hp hu ha hd hc) hz
  change val2 (b.cash k) + val2 (b.cut k)*z ≤ _ at hw
  have hdue : val2 b.owed ≤ val2 (b.due k) + val2 (b.cut k) := by
    have hh : b.owed ≤ b.due k + b.cut k := by unfold Box.due; omega
    simpa only [val2, Nat.cast_add, add_div] using val2_le_iff.mpr hh
  have hcut := mul_le_mul_of_nonneg_right hdue hz
  have hZ := reserve_bound hp hu
  have hD' := mul_le_mul_of_nonneg_right hD hz
  have hr := mul_le_mul_of_nonneg_right hZ (sub_nonneg.mpr hz1)
  have hs' := mul_le_mul_of_nonneg_right hs (singlet_bounds hx).1
  split at h
  · have hF : Fits (b.first code) p.y p.q := ⟨hu, ha, h₂, h₃, h₃', hq, p.y0⟩
    have hG : Fits (b.second code) p.v p.r :=
      ⟨hp.rl, hd, h₆, h₇, h₇', p.order.trans hq, p.v0⟩
    have hm := triplet_sound (D := b.due k) (W := b.cash k) (S := specLo (b.value k))
      hF hG hz hz1 hx hV hY h
    linarith only [hm,hD',hr,hs',hw,hcut]
  · have hh : b.due k ≤ b.cash k := of_decide_eq_true h
    have hV0 : 0 ≤ V := by simpa using hV 0 0 le_rfl zero_lt_one
    have hY0 : 0 ≤ Y := by simpa using hY 0 0 le_rfl zero_lt_one
    have hsz := mul_nonneg (val2_nonneg (specLo (b.value k))) (singlet_bounds hx).1
    linarith only [hD', hcut, mul_le_of_le_one_right (val2_nonneg (b.due k)) hz1,
      val2_le_iff.mpr hh, hw, hr, hs', hsz, mul_nonneg (scale_pos p.y0).le hV0,
      mul_nonneg (scale_pos p.v0).le hY0, mul_nonneg (val2_nonneg b.reserve) (sub_nonneg.mpr hz1)]

end
end QuantumXY.Refined.Cert
