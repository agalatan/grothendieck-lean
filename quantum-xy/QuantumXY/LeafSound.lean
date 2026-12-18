import QuantumXY.Domain

/-! Soundness of a single leaf. Narrowing uses the order, triangle and
minor constraints. The last check either pays the whole price from the
matching budget or supplies two shared-x covariance multipliers. -/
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
      b.owed + (384000 + fourZetaLo b.yh + fourZetaLo b.vh)*U := by
    unfold Box.owed
    omega
  have h := val2_le_iff.mpr hh
  unfold price c
  simp only [val2, val_eq, Nat.cast_add, Nat.cast_mul, U] at h hq hr hzy hzv ⊢
  push_cast at h hq hr
  linarith only [h, hq, hr, hzy, hzv]

private lemma no_fee {y v q r W S : ℝ} (hw : 0 ≤ W) (hs : 0 ≤ S)
    (h : price y q + price v r - 4*(c + zeta y + zeta v) ≤ W) :
    deficit y v q r W S 0 0 = 0 := by
  have he : max 0 (price y q + price v r - 4*(c + zeta y + zeta v)) ≤ W := max_le hw h
  simpa [deficit, fee, max_eq_left (neg_nonpos.mpr hs)] using
    (max_eq_left (sub_nonpos.mpr he))

/-- Every admissible point in an accepted box has a zero deficit witness.
The three early rejections of the domain are impossible for such a point. -/
theorem leaf_sound {b : Box} {code : ℕ} (h : leaf b code = true) : Valid b := by
  intro p hp
  let k := if code % 8 = 0 then 0 else (code >>> 3) % 512
  let f := (code >>> 12) % 16777216
  let g := (code >>> 36) % 16777216
  simp only [leaf, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hy, hv⟩, ht⟩, h⟩ := h
  obtain ⟨h₁, h₂, h₃, h₃', hzy, h₄⟩ := star_bounds hp.yl hp.yh hy ht p.q0 p.side
    (triangle p.q0 p.y0 hp.th p.tri)
  obtain ⟨h₅, h₆, h₇, _h₇', hzv, h₈⟩ := star_bounds hp.vl hp.vh hv ht p.r0 p.side'
    (triangle p.r0 p.v0 hp.th p.tri')
  obtain ⟨hu, ha, hd, hm⟩ := narrow hp h₄ h₈
  rcases h with ((h|h)|h)|h
  · exact (not_lt_of_ge (val_le_iff.mp (hu.trans ha)) h).elim
  · exact (not_lt_of_ge (val_le_iff.mp (hp.rl.trans hd)) h).elim
  · exact (not_lt_of_ge hm h).elim
  have hq : p.q ≤ 1 := by linarith only [p.side, p.y1]
  have hD := owed_bound ha hd h₁ h₅ hzy hzv
  obtain ⟨hc, he⟩ := phase_bounds hp.tl hp.th ht
  obtain ⟨hw, hs⟩ := score_bounds (k := k) hp.tl hu ha hp.rl hd hq (p.order.trans hq)
    hp.yh hp.vh hc he
  split at h
  · split at h
    · obtain ⟨hbill, hdef⟩ := payNeg_sound hu ha hp.rl hd h₂ h₆ h₃' h₇ hD hw hs h
      exact ⟨-val f, val g, hbill, hdef⟩
    · refine ⟨val f, val g, add_nonneg (mul_nonneg (val_nonneg f) p.q0)
        (mul_nonneg (val_nonneg g) p.r0), ?_⟩
      exact pay_sound p.y0 p.v0 p.q0 p.r0 ha hd h₂ h₆ h₃ h₇ hD hw hs h
  · have hh : b.owed ≤ b.cash k := of_decide_eq_true h
    refine ⟨0, 0, by simp, ?_⟩
    exact no_fee ((val2_nonneg _).trans hw) ((val2_nonneg _).trans hs)
      (hD.trans ((val2_le_iff.mpr hh).trans hw))

end
end QuantumXY.Refined.Cert
