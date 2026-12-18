import QuantumXY.Menu
import QuantumXY.CertUnits

/-! Lower bounds on the selected score and the two matching contributions.
The certificate may choose any one of the 270 bids, independently on each box.
When an endpoint's per-profile unit cost is negative, dividing by the upper
probability bound preserves the credit. -/
namespace QuantumXY.Refined.Cert

private def dk (k : ℕ) : ℕ := 1000000 + k*k
private def slk (k : ℕ) : ℕ := 2 * dk k * 9349 - 10000 * (k*k)
private def mk (k : ℕ) : ℕ := 2 * dk k * 651 * U

private def cPos (k yh u : ℕ) : ℕ :=
  let py := slk k * yh + 10000 * U * k*k
  if mk k ≤ py then 1 + U * (py - mk k) / (20000 * dk k * u) else 0

private def cNeg (k yh a : ℕ) : ℕ :=
  let py := slk k * yh + 10000 * U * k*k
  if mk k ≤ py then 0 else U * (mk k - py) / (20000 * dk k * a)

def gain (p l u a yh w b vh k : ℕ) : ℕ :=
  if u == 0 || w == 0 || k == 0 || 269 < k then 0 else
    let d := dk k
    let kk2 := 2*k*k
    let n := 20000000*k*d*p +
      kk2*(10000*d*(cNeg k yh a + cNeg k vh b) + slk k * l + 20000*U*k*k)
    let m := kk2*(10000*d*(cPos k yh u + cPos k vh w) + 20000*d*U)
    (n - m) / (10000*d*d)

def prob (u w : ℕ) : ℕ := u*w*U/(U*(u+w)-u*w)
def cashLo (e u w sc : ℕ) : ℕ := U*e + 1853*prob u w*sc/1250
def specLo (sc : ℕ) : ℕ := 5559*U*sc/2500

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

private lemma slk_eq {k : ℕ} (hk : k ≤ 269) :
    (slk k : ℝ) = 2 * (dk k : ℝ) * 9349 - 10000 * (k : ℝ)^2 := by
  have hsub : 10000*(k*k) ≤ 2*dk k*9349 := by
    unfold dk
    have : k*k ≤ 269*269 := Nat.mul_le_mul hk hk
    omega
  unfold slk
  rw [Nat.cast_sub hsub]
  push_cast
  ring

private lemma unitCost_bound {k u a yh : ℕ} {q y : ℝ}
    (hk : k < 270) (hu : 0 < u) (hq : val u ≤ q) (hqa : q ≤ val a) (hy : y ≤ val yh) :
    unitCost (lossK ⟨k, hk⟩) y / q ≤ val (cPos k yh u) - val (cNeg k yh a) := by
  have hk' : k ≤ 269 := by omega
  have hq0 : 0 < q := (val_pos hu).trans_le hq
  have hd0 : 0 < dk k := by unfold dk; positivity
  have hdR : (0 : ℝ) < dk k := by exact_mod_cast hd0
  have hU0 : (0 : ℝ) < U := by unfold U; positivity
  have hsl : 0 ≤ (slk k : ℝ) := Nat.cast_nonneg _
  have huc : 20000 * (dk k : ℝ) * U * unitCost (lossK ⟨k, hk⟩) y =
      (slk k : ℝ) * (y * U) + 10000 * U * (k : ℝ)^2 - (mk k : ℝ) := by
    have hdk : (dk k : ℝ) ≠ 0 := hdR.ne'
    unfold unitCost α lossK mk
    rw [slk_eq hk']
    unfold dk at hdk ⊢
    push_cast at hdk ⊢
    field_simp
    ring
  have hpy : 20000 * (dk k : ℝ) * U * unitCost (lossK ⟨k, hk⟩) y ≤
      (slk k * yh + 10000 * U * k*k : ℕ) - (mk k : ℝ) := by
    rw [huc]
    have hy' : y * U ≤ (yh : ℝ) := by
      simp only [val_eq, U] at hy ⊢
      push_cast
      linarith only [hy]
    push_cast
    linarith only [mul_le_mul_of_nonneg_left hy' hsl]
  unfold cPos cNeg
  dsimp only
  by_cases hcmp : mk k ≤ slk k * yh + 10000 * U * k*k
  · rw [ite_eq_left hcmp, ite_eq_left hcmp, val_zero, sub_zero]
    refine (div_le_iff₀ hq0).mpr ?_
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hq (val_nonneg _))
    have hc := le_ceil (U * (slk k * yh + 10000 * U * k*k - mk k)) (20000 * dk k * u)
      (by positivity)
    change ((U * (slk k * yh + 10000 * U * k*k - mk k) : ℕ) : ℝ) ≤ _ at hc
    rw [Nat.cast_mul, Nat.cast_sub hcmp] at hc
    apply le_of_mul_le_mul_left _ (show (0 : ℝ) < 20000 * (dk k : ℝ) * U by positivity)
    simp only [val_eq, U] at hc hpy ⊢
    push_cast at hc hpy ⊢
    linarith only [hc, hpy]
  · rw [ite_eq_right hcmp, ite_eq_right hcmp, val_zero, zero_sub]
    have hcmp' : slk k * yh + 10000 * U * k*k ≤ mk k := le_of_not_ge hcmp
    have hf := floor_le (U * (mk k - (slk k * yh + 10000 * U * k*k))) (20000 * dk k * a)
    rw [Nat.cast_mul U (mk k - (slk k * yh + 10000 * U * k*k)), Nat.cast_sub hcmp'] at hf
    refine (div_le_iff₀ hq0).mpr ?_
    have hneg : -val (U * (mk k - (slk k * yh + 10000 * U * k*k)) / (20000 * dk k * a)) ≤ 0 :=
      neg_nonpos.mpr (val_nonneg _)
    refine le_trans ?_ (mul_le_mul_of_nonpos_left hqa hneg)
    apply le_of_mul_le_mul_left _ (show (0 : ℝ) < 20000 * (dk k : ℝ) * U by positivity)
    simp only [val_eq, U] at hf hpy ⊢
    push_cast at hf hpy ⊢
    linarith only [hf, hpy]

/-- A single menu choice gives a lower bound for the best score throughout the box. -/
theorem gain_le_score {t q r y v : ℝ} {p l u a yh w b vh k : ℕ}
    (ht : val l ≤ 1+t) (hq : val u ≤ q) (hqa : q ≤ val a)
    (hr : val w ≤ r) (hrb : r ≤ val b)
    (hy : y ≤ val yh) (hv : v ≤ val vh) (hp : val p ≤ curve t) :
    val (gain p l u a yh w b vh k) ≤ score t q r y v := by
  have hs := score_nonneg t q r y v
  unfold gain
  split
  · rw [val_zero]
    exact hs
  next h =>
    simp only [Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq, not_or] at h
    have hk : k < 270 := by omega
    have hk' : k ≤ 269 := by omega
    let j : Fin 270 := ⟨k, hk⟩
    have h₁ := unitCost_bound hk (by omega : 0 < u) hq hqa hy
    have h₂ := unitCost_bound hk (by omega : 0 < w) hr hrb hv
    have hd0 : 0 < dk k := by unfold dk; positivity
    have hdR : (0 : ℝ) < dk k := by exact_mod_cast hd0
    have hU0 : (0 : ℝ) < U := by unfold U; positivity
    have hdk : (dk k : ℝ) ≠ 0 := hdR.ne'
    have h₃ : ((slk k : ℝ) * val l + 20000 * (k : ℝ)^2 - 20000 * (dk k : ℝ)) /
        (10000 * (dk k : ℝ)) ≤ 2 * unitCost (lossK j) t := by
      have hsl : 0 ≤ (slk k : ℝ) := Nat.cast_nonneg _
      have hlin := mul_le_mul_of_nonneg_left ht hsl
      apply (div_le_iff₀ (by positivity : 0 < 10000 * (dk k : ℝ))).mpr
      unfold unitCost α lossK j
      rw [slk_eq hk'] at hlin ⊢
      unfold dk at hdk hlin ⊢
      push_cast at hdk hlin ⊢
      field_simp
      linarith only [hlin]
    have hbid : bid j t q r y v ≤ score t q r y v := bid_le j t q r y v
    have hlow : boostK j * val p - lossK j * ((val (cPos k yh u) - val (cNeg k yh a)) +
        (val (cPos k vh w) - val (cNeg k vh b)) -
        ((slk k : ℝ) * val l + 20000 * (k : ℝ)^2 - 20000 * (dk k : ℝ)) /
        (10000 * (dk k : ℝ))) ≤ score t q r y v := by
      refine le_trans ?_ hbid
      have hrew : bid j t q r y v = boostK j * curve t -
          lossK j * (unitCost (lossK j) y / q + unitCost (lossK j) v / r -
            2 * unitCost (lossK j) t) := by
        unfold bid charge; ring
      rw [hrew]
      exact sub_le_sub (mul_le_mul_of_nonneg_left hp (boostK_bounds j).1)
        (mul_le_mul_of_nonneg_left (sub_le_sub (add_le_add h₁ h₂) h₃) (lossK_bounds j).1)
    dsimp only
    let n := 20000000*k*dk k*p +
      2*k*k*(10000*dk k*(cNeg k yh a + cNeg k vh b) + slk k * l + 20000*U*k*k)
    let m := 2*k*k*(10000*dk k*(cPos k yh u + cPos k vh w) + 20000*dk k*U)
    let den := 10000*dk k*dk k
    change val ((n - m) / den) ≤ score t q r y v
    rcases le_total m n with hmn | hmn
    · have hf := floor_le (n - m) den
      rw [Nat.cast_sub hmn] at hf
      refine le_trans ?_ hlow
      have hden_eq : (dk k : ℝ) = 1000000 + (k : ℝ)^2 := by unfold dk; push_cast; ring
      have hboost : boostK j = 2000*(k : ℝ)/(dk k : ℝ) := by
        unfold boostK j; rw [hden_eq]
      have hloss : lossK j = 2*(k : ℝ)^2/(dk k : ℝ) := by
        unfold lossK j; rw [hden_eq]
      rw [hboost, hloss]
      apply le_of_mul_le_mul_left _ (show (0 : ℝ) < 10000 * (dk k : ℝ)^2 * 1000000 by positivity)
      have hprod : 10000 * (dk k : ℝ)^2 * 1000000 *
          (2000*(k : ℝ)/(dk k : ℝ) * val p -
            2*(k : ℝ)^2/(dk k : ℝ) * ((val (cPos k yh u) - val (cNeg k yh a)) +
              (val (cPos k vh w) - val (cNeg k vh b)) -
              ((slk k : ℝ) * val l + 20000 * (k : ℝ)^2 - 20000 * (dk k : ℝ)) /
              (10000 * (dk k : ℝ)))) = (n : ℝ) - (m : ℝ) := by
        simp only [n, m, val_eq, U]
        push_cast
        field_simp [hdk]
        ring
      rw [hprod]
      generalize (n - m) / den = sc at hf ⊢
      simp only [den, val_eq] at hf ⊢
      push_cast at hf
      linarith only [hf]
    · rw [Nat.sub_eq_zero_of_le hmn, Nat.zero_div, val_zero]
      exact hs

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
    val2 (cashLo e u w sc) ≤ val e + 1853/1250 * (val (prob u w) * val sc) := by
  have hm := floor_le (1853*prob u w*sc) 1250
  simp only [cashLo, U, val2, val_eq]
  push_cast at hm ⊢
  linarith only [hm]

theorem spec_bound (sc : ℕ) : val2 (specLo sc) ≤ 5559/2500 * val sc := by
  have hm := floor_le (5559*U*sc) 2500
  simp only [specLo, U, val2, val_eq] at hm ⊢
  push_cast at hm
  linarith only [hm]

/-- Certified lower bounds from a single menu index and probability bounds.
Zero lower endpoints require no division by the true probabilities. -/
theorem score_bounds {t q r y v : ℝ} {p l u a yh w b vh k e : ℕ}
    (ht : val l ≤ 1+t) (hq : val u ≤ q) (hqa : q ≤ val a)
    (hr : val w ≤ r) (hrb : r ≤ val b)
    (hq' : q ≤ 1) (hr' : r ≤ 1) (hy : y ≤ val yh) (hv : v ≤ val vh)
    (hp : val p ≤ curve t) (he : val e ≤ J*θ*excess signedMoment t) :
    val2 (cashLo e u w (gain p l u a yh w b vh k)) ≤ W q r t (score t q r y v) ∧
    val2 (specLo (gain p l u a yh w b vh k)) ≤ S (score t q r y v) := by
  have hg := gain_le_score (k := k) ht hq hqa hr hrb hy hv hp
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
