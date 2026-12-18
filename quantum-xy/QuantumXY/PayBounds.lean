import QuantumXY.Menu
import QuantumXY.CertUnits

/-! Integer tests for the two covariance multipliers, including signed
shared-x pairs with a negative multiplier on the higher-probability side.
The bill, fees and budgets are all measured in units of 1/U². -/
namespace QuantumXY.Refined.Cert

def pay (a b d e x z f g D W S : ℕ) : Bool :=
  let fee := 2 + f*f*U/(4*d) + g*g*U/(4*e)
  let bill := a*f + b*g
  let paid := W + x*f + z*g
  decide (0 < d) && decide (0 < e) && decide (2*fee + bill ≤ 2*W) &&
    decide (D + fee ≤ paid) && decide (D + fee + bill ≤ paid + S)

def payNeg (u a w b d e xHi z fn g D W S : ℕ) : Bool :=
  let fee := 2 + fn*fn*U/(4*d) + g*g*U/(4*e)
  let bill := b*g - u*fn
  decide (0 < fn) && decide (0 < d) && decide (0 < e) &&
    decide (a*fn ≤ w*g) && decide (2*fee + bill ≤ 2*W) &&
    decide (D + fee + xHi*fn ≤ W + z*g) &&
    decide (D + fee + xHi*fn + bill ≤ W + z*g + S)

noncomputable section

private lemma fee_bound {y : ℝ} {d : ℕ} (f : ℕ)
    (hd : 0 < d) (hy : val d ≤ scale y) :
    (val f)^2 / (4*scale y) ≤ val2 (1 + f*f*U/(4*d)) := by
  have hp : 0 < val d := by rw [val_eq]; positivity
  have hu : f*f*U ≤ (1 + f*f*U/(4*d))*(4*d) := by
    have hr := Nat.mod_lt (f*f*U) (by positivity : 0 < 4*d)
    have hq := Nat.div_add_mod (f*f*U) (4*d)
    rw [add_mul, one_mul, mul_comm (f*f*U/(4*d)) (4*d)]
    omega
  have hc : (f : ℝ)*f*U ≤ ((1 + f*f*U/(4*d) : ℕ) : ℝ)*(4*d) := by
    exact_mod_cast hu
  refine (div_le_div_of_nonneg_left (sq_nonneg (val f))
    (by positivity : 0 < 4*val d) (mul_le_mul_of_nonneg_left hy (by norm_num))).trans ?_
  apply (div_le_iff₀ (by positivity)).mpr
  rw [val_eq, val_eq, val2]
  simp only [U] at hc ⊢
  push_cast at hc ⊢
  linarith only [hc]

/-- Passing all three integer tests covers the outer maximum and both
branches of the inner maximum in the edge deficit. -/
theorem pay_sound {a b d e x z f g D w s : ℕ} {y v q r W S : ℝ}
    (_hy : 0 ≤ y) (_hv : 0 ≤ v) (_hq : 0 ≤ q) (_hr : 0 ≤ r)
    (ha : q ≤ val a) (hb : r ≤ val b)
    (hd : val d ≤ scale y) (he : val e ≤ scale v)
    (hx : val x ≤ center y) (hz : val z ≤ center v)
    (hD : price y q + price v r - 4*(c + zeta y + zeta v) ≤ val2 D)
    (hw : val2 w ≤ W) (hs : val2 s ≤ S)
    (hp : pay a b d e x z f g D w s = true) :
    deficit y v q r W S (val f) (val g) = 0 := by
  simp only [pay, Bool.and_eq_true, decide_eq_true_eq] at hp
  obtain ⟨⟨⟨⟨hd0, he0⟩, h₀⟩, h₁⟩, h₂⟩ := hp
  have hf := fee_bound f hd0 hd
  have hg := fee_bound g he0 he
  have hq := mul_le_mul_of_nonneg_right ha (val_nonneg f)
  have hr := mul_le_mul_of_nonneg_right hb (val_nonneg g)
  have hy := mul_le_mul_of_nonneg_right hx (val_nonneg f)
  have hv := mul_le_mul_of_nonneg_right hz (val_nonneg g)
  have u := Nat.cast_le (α := ℝ) |>.mpr h₀
  have v' := Nat.cast_le (α := ℝ) |>.mpr h₁
  have w' := Nat.cast_le (α := ℝ) |>.mpr h₂
  push_cast at u v' w'
  unfold deficit
  apply max_eq_left
  rw [sub_nonpos, ← le_sub_iff_add_le, ← le_sub_iff_add_le, max_le_iff]
  unfold fee slope
  simp only [val_eq, val2] at hf hg hq hr hy hv hD hw hs ⊢
  push_cast at hf hg
  constructor
  · linarith only [u, hw, hf, hg, hq, hr]
  rw [← le_sub_iff_add_le', max_le_iff]
  constructor
  · linarith only [v', hD, hw, hf, hg, hy, hv]
  · linarith only [w', hD, hw, hs, hf, hg, hy, hv, hq, hr]

/-- Soundness of the signed multiplier test f_real = -val fn, g_real = val g. -/
theorem payNeg_sound {u a w b d e xHi z fn g D w0 s0 : ℕ} {y v q r W S : ℝ}
    (huq : val u ≤ q) (ha : q ≤ val a)
    (hwr : val w ≤ r) (hb : r ≤ val b)
    (hd : val d ≤ scale y) (he : val e ≤ scale v)
    (hx : center y ≤ val xHi) (hz : val z ≤ center v)
    (hD : price y q + price v r - 4*(c + zeta y + zeta v) ≤ val2 D)
    (hw : val2 w0 ≤ W) (hs : val2 s0 ≤ S)
    (hp : payNeg u a w b d e xHi z fn g D w0 s0 = true) :
    0 ≤ (-val fn)*q + val g*r ∧
      deficit y v q r W S (-val fn) (val g) = 0 := by
  simp only [payNeg, Bool.and_eq_true, decide_eq_true_eq] at hp
  obtain ⟨⟨⟨⟨⟨⟨_hfn, hd0⟩, he0⟩, hbill0⟩, h₀⟩, h₁⟩, h₂⟩ := hp
  have hf := fee_bound fn hd0 hd
  have hg := fee_bound g he0 he
  have hua : u ≤ a := by
    have h1 := huq.trans ha
    rw [val_eq, val_eq] at h1
    have : (u : ℝ) ≤ (a : ℝ) := by linarith only [h1]
    exact_mod_cast this
  have hwb : w ≤ b := by
    have h1 := hwr.trans hb
    rw [val_eq, val_eq] at h1
    have : (w : ℝ) ≤ (b : ℝ) := by linarith only [h1]
    exact_mod_cast this
  have hsub : u*fn ≤ b*g :=
    (Nat.mul_le_mul_right fn hua).trans (hbill0.trans (Nat.mul_le_mul_right g hwb))
  have hbill_nonneg : 0 ≤ (-val fn)*q + val g*r := by
    have hq_hi := mul_le_mul_of_nonneg_left ha (val_nonneg fn)
    have hr_lo := mul_le_mul_of_nonneg_left hwr (val_nonneg g)
    have hc : (a : ℝ) * fn ≤ (w : ℝ) * g := by exact_mod_cast hbill0
    simp only [val_eq] at hq_hi hr_lo ⊢
    linarith only [hq_hi, hr_lo, hc]
  refine ⟨hbill_nonneg, ?_⟩
  have hq_lo := mul_le_mul_of_nonneg_left huq (val_nonneg fn)
  have hr_hi := mul_le_mul_of_nonneg_left hb (val_nonneg g)
  have hy := mul_le_mul_of_nonneg_right hx (val_nonneg fn)
  have hv := mul_le_mul_of_nonneg_right hz (val_nonneg g)
  have u' := Nat.cast_le (α := ℝ) |>.mpr h₀
  have v' := Nat.cast_le (α := ℝ) |>.mpr h₁
  have w' := Nat.cast_le (α := ℝ) |>.mpr h₂
  rw [Nat.cast_add, Nat.cast_sub hsub] at u'
  rw [Nat.cast_add, Nat.cast_sub hsub] at w'
  push_cast at u' v' w'
  unfold deficit
  apply max_eq_left
  rw [sub_nonpos, ← le_sub_iff_add_le, ← le_sub_iff_add_le, max_le_iff]
  unfold fee slope
  rw [neg_sq]
  simp only [val_eq, val2] at hf hg hq_lo hr_hi hy hv hD hw hs ⊢
  push_cast at hf hg
  constructor
  · linarith only [u', hw, hf, hg, hq_lo, hr_hi]
  rw [← le_sub_iff_add_le', max_le_iff]
  constructor
  · linarith only [v', hD, hw, hf, hg, hy, hv]
  · linarith only [w', hD, hw, hs, hf, hg, hy, hv, hq_lo, hr_hi]

end
end QuantumXY.Refined.Cert
