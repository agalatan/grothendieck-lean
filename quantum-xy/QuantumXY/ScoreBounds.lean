import QuantumXY.Menu
import QuantumXY.CertUnits

/-! Lower bounds on the selected score and the two matching contributions.
The certificate may choose any one of the 261 bids, independently on each box.
Integer subtraction clips a losing bid to zero, which is itself available. -/
namespace QuantumXY.Refined.Cert

def chargeUp (y q : ℕ) : ℕ := 1+U*(90315*y-3335*U)/(100000*q)

def gain (p l u w y v k : ℕ) : ℕ :=
  if u == 0 || w == 0 || 260 < k then 0 else
    (k*(200000000*p+2*k*180630*l-2*k*(100000*(chargeUp y u+chargeUp v w)+187300*U))) /
      (100000*(1000000+k*k))

def prob (u w : ℕ) : ℕ := u*w*U/(U*(u+w)-u*w)
def cashLo (e u w sc : ℕ) : ℕ := U*e+2346*prob u w*sc/1000
def specLo (sc : ℕ) : ℕ := 1054*U*sc/1000

noncomputable section

private lemma floor_le (n d : ℕ) : ((n/d : ℕ) : ℝ) * d ≤ (n : ℝ) := by
  exact_mod_cast Nat.div_mul_le_self n d

private lemma le_ceil (n d : ℕ) (hd : 0 < d) :
    (n : ℝ) ≤ ((1+n/d : ℕ) : ℝ) * d := by
  have hn : n ≤ (1+n/d)*d := by
    rw [add_mul, one_mul, mul_comm (n/d) d]
    have := Nat.mod_lt n hd
    have := Nat.div_add_mod n d
    omega
  exact_mod_cast hn

private lemma val_pos {u : ℕ} (h : 0 < u) : 0 < val u := by
  rw [val_eq]
  positivity

private lemma charge_bound {u a : ℕ} {q y : ℝ} (hu : 0 < u)
    (hq : val u ≤ q) (hy : y ≤ val a) : cost y/q ≤ val (chargeUp a u) := by
  refine (div_le_iff₀ ((val_pos hu).trans_le hq)).mpr ?_
  refine le_trans ?_ (mul_le_mul_of_nonneg_left hq (val_nonneg _))
  have hs : (90315*a : ℕ) ≤ 90315*a-3335*U+3335*U := by omega
  have hc : ((90315*a : ℕ) : ℝ) ≤ ((90315*a-3335*U+3335*U : ℕ) : ℝ) := by
    exact_mod_cast hs
  have hh := le_ceil (U*(90315*a-3335*U)) (100000*u) (by positivity)
  change ((U*(90315*a-3335*U) : ℕ) : ℝ) ≤ (chargeUp a u : ℝ) * (↑(100000*u : ℕ) : ℝ) at hh
  unfold cost α δ
  simp only [U, val_eq] at hy hh hc ⊢
  push_cast at hh hc
  linarith only [hy, hh, hc]

private lemma bid_floor {k p l A B : ℕ} {σ : ℝ} (hs : 0 ≤ σ)
    (hb : 2000*(k:ℝ)/(1000000+(k:ℝ)^2)*val p -
      2*(k:ℝ)^2/(1000000+(k:ℝ)^2)*(val A+val B-(180630*val l-187300)/100000) ≤ σ) :
    val (k*(200000000*p+2*k*180630*l-2*k*(100000*(A+B)+187300*U)) /
      (100000*(1000000+k*k))) ≤ σ := by
  let n := 200000000*p+2*k*180630*l
  let m := 2*k*(100000*(A+B)+187300*U)
  let d := 100000*(1000000+k*k)
  change val (k*(n-m)/d) ≤ σ
  rcases le_total m n with h | h
  · have hm := floor_le (k*(n-m)) d
    have hcast : ((k*(n-m) : ℕ) : ℝ) = (k:ℝ) * ((n:ℝ)-m) := by
      rw [Nat.cast_mul, Nat.cast_sub h]
    rw [hcast] at hm
    field_simp at hb
    apply le_of_mul_le_mul_left _ (show (0:ℝ) < 1000000+(k:ℝ)^2 by positivity)
    simp only [val_eq] at hb ⊢
    generalize k*(n-m)/d = sc at hm ⊢
    simp only [n, m, d, U] at hm
    push_cast at hm
    linarith only [hm, hb]
  rw [Nat.sub_eq_zero_of_le h, Nat.mul_zero, Nat.zero_div, val_zero]
  exact hs

private lemma gain_le {t q r y v : ℝ} {p l u w a b k : ℕ}
    (ht : val l ≤ 1+t) (hq : val u ≤ q) (hr : val w ≤ r)
    (hy : y ≤ val a) (hv : v ≤ val b) (hp : val p ≤ curve t) :
    val (gain p l u w a b k) ≤ score t q r y v := by
  have hs := score_nonneg t q r y v
  unfold gain
  split
  · rw [val_zero]
    exact hs
  next h =>
    simp only [Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq, not_or] at h
    let j : Fin 261 := ⟨k, by omega⟩
    have h₁ := charge_bound (by omega : 0 < u) hq hy
    have h₂ := charge_bound (by omega : 0 < w) hr hv
    have h₃ : (180630*val l-187300)/100000 ≤ 2*cost t := by
      unfold cost α δ
      linarith only [ht]
    apply bid_floor hs
    refine le_trans ?_ (bid_le j t q r y v)
    exact sub_le_sub (mul_le_mul_of_nonneg_left hp (boostK_bounds j).1)
      (mul_le_mul_of_nonneg_left (sub_le_sub (add_le_add h₁ h₂) h₃) (lossK_bounds j).1)

private lemma racing {a b q r : ℝ} (ha : 0 < a) (hb : 0 < b)
    (hq : a ≤ q) (hr : b ≤ r) (hq' : q ≤ 1) : race a b ≤ race q r := by
  have h₁ : 0 < a+b-a*b := by
    linarith only [ha, mul_le_mul_of_nonneg_right (hq.trans hq') hb.le]
  have h₂ : 0 < q+r-q*r := by
    linarith only [ha.trans_le hq, mul_le_mul_of_nonneg_right hq' (hb.le.trans hr)]
  refine (div_le_div_iff₀ h₁ h₂).mpr ?_
  have h₃ := mul_nonneg (sub_nonneg.mpr hq) (mul_nonneg hb.le (hb.le.trans hr))
  have h₄ := mul_nonneg (sub_nonneg.mpr hr) (mul_nonneg ha.le (ha.le.trans hq))
  linarith only [h₃, h₄]

private lemma prob_le {u w : ℕ} {q r : ℝ} (hq : val u ≤ q) (hr : val w ≤ r)
    (hq' : q ≤ 1) (hr' : r ≤ 1) : val (prob u w) ≤ race q r := by
  have hz := (race_bounds ((val_nonneg _).trans hq) ((val_nonneg _).trans hr) hr').1
  rcases Nat.eq_zero_or_pos u with h | hu
  · simpa [prob, h] using hz
  rcases Nat.eq_zero_or_pos w with h | hw
  · simpa [prob, h] using hz
  refine le_trans ?_ (racing (val_pos hu) (val_pos hw) hq hr hq')
  have hd : 0 < val u + val w - val u * val w := by
    linarith only [val_pos hu, mul_le_mul_of_nonneg_right (hq.trans hq') (val_nonneg w)]
  have hu' : u ≤ U := by
    have hi := hq.trans hq'
    rw [val_eq] at hi
    have : (u:ℝ) ≤ 1000000 := by linarith only [hi]
    unfold U
    exact_mod_cast this
  have hn : u*w ≤ U*(u+w) := Nat.mul_le_mul hu' (Nat.le_add_left _ _)
  have he := floor_le (u*w*U) (U*(u+w)-u*w)
  change (prob u w : ℝ) * ((U*(u+w)-u*w : ℕ) : ℝ) ≤ ((u*w*U : ℕ) : ℝ) at he
  rw [Nat.cast_sub hn] at he
  refine (le_div_iff₀ hd).mpr ?_
  simp only [U, val_eq] at he ⊢
  push_cast at he
  linarith only [he]

private lemma cash_bound (e u w sc : ℕ) :
    val2 (cashLo e u w sc) ≤ val e + 2346/1000 * (val (prob u w) * val sc) := by
  have hm := floor_le (2346*prob u w*sc) 1000
  simp only [cashLo, U, val2, val_eq]
  push_cast at hm ⊢
  linarith only [hm]

private lemma spec_bound (sc : ℕ) : val2 (specLo sc) ≤ 1054/1000 * val sc := by
  have hm := floor_le (1054*U*sc) 1000
  simp only [specLo, U, val2, val_eq] at hm ⊢
  push_cast at hm
  linarith only [hm]

/-- Certified lower bounds from a single menu index and lower probability
endpoints. Zero endpoints require no division by the true probabilities. -/
theorem score_bounds {t q r y v : ℝ} {p l u w a b k e : ℕ}
    (ht : val l ≤ 1+t) (hq : val u ≤ q) (hr : val w ≤ r)
    (hq' : q ≤ 1) (hr' : r ≤ 1) (hy : y ≤ val a) (hv : v ≤ val b)
    (hp : val p ≤ curve t) (he : val e ≤ J*θ*excess signedMoment t) :
    val2 (cashLo e u w (gain p l u w a b k)) ≤ W q r t (score t q r y v) ∧
    val2 (specLo (gain p l u w a b k)) ≤ S (score t q r y v) := by
  have hg := gain_le (k := k) ht hq hr hy hv hp
  have hm := prob_le hq hr hq' hr'
  have hc := mul_le_mul hm hg (val_nonneg _) ((val_nonneg _).trans hm)
  refine ⟨(cash_bound ..).trans ?_, (spec_bound ..).trans ?_⟩
  · unfold W J c ρ
    unfold J c at he
    linarith only [he, hc]
  · unfold S J c ρ
    linarith only [hg]

end
end QuantumXY.Refined.Cert
