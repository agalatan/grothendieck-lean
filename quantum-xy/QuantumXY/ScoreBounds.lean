import QuantumXY.Menu
import QuantumXY.CertUnits

/-! Lower bounds on the selected score and the singlet contribution.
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

/-- The extra angular reward is smallest at the endpoint farthest from zero.
Intervals are stored in the shifted coordinate 1+t. -/
def bonus (l h k : ℕ) : ℕ :=
  let r := max (U-l) (h-U)
  7*(2*k*k)*(U*U-r*r)/(10*dk k*U)

def gain (p l u a yh w b vh k : ℕ) : ℕ :=
  if u == 0 || w == 0 || k == 0 || 269 < k then 0 else
    let d := dk k
    let kk2 := 2*k*k
    let n := 20000000*k*d*p +
      kk2*(10000*d*(cNeg k yh a + cNeg k vh b) + slk k * l + 20000*U*k*k)
    let m := kk2*(10000*d*(cPos k yh u + cPos k vh w) + 20000*d*U)
    (n - m) / (10000*d*d)

def specLo (sc : ℕ) : ℕ := 401024*U*sc/250000 + 280000*U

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

theorem bonus_bound {t : ℝ} {l h p : ℕ} (k : ℕ)
    (hl : val l ≤ 1+t) (hh : 1+t ≤ val h) (hh' : h ≤ 2*U) (hp : val p ≤ curve t) :
    val (p + bonus l h k) ≤ curve t +
      7/10 * (2*(k:ℝ)^2/(1000000+(k:ℝ)^2)) * (1-t^2) := by
  let r := max (U-l) (h-U)
  have hr : r ≤ U := by unfold r; omega
  have ha : U ≤ l+r := by unfold r; omega
  have hb : h ≤ U+r := by unfold r; omega
  have hv : t^2 ≤ (val r)^2 := by
    have hu := val_mono ha
    have hw := val_mono hb
    simp only [val_eq, U, Nat.cast_add] at hl hh hu hw ⊢
    norm_num at hu hw
    exact sq_le_sq' (by linarith only [hu,hl]) (by linarith only [hw,hh])
  have hf := floor_le (7*(2*k*k)*(U*U-r*r)) (10*dk k*U)
  change ((bonus l h k:ℕ):ℝ) * _ ≤ _ at hf
  simp only [Nat.cast_mul, Nat.cast_sub (Nat.mul_le_mul hr hr)] at hf
  have he : val (bonus l h k) ≤
      7/10 * (2*(k:ℝ)^2/(1000000+(k:ℝ)^2)) * (1-(val r)^2) := by
    simp only [val_eq, dk, U] at hf ⊢
    push_cast at hf
    field_simp
    linarith only [hf]
  rw [show val (p + bonus l h k) = val p + val (bonus l h k) by
    simp only [val_eq,Nat.cast_add,add_div]]
  exact add_le_add hp (he.trans (mul_le_mul_of_nonneg_left (sub_le_sub_left hv _) (by positivity)))

/-- A single menu choice gives a lower bound for the best score throughout the box. -/
theorem gain_le_score {t q r y v : ℝ} {p l u a yh w b vh k : ℕ}
    (ht : val l ≤ 1+t) (hq : val u ≤ q) (hqa : q ≤ val a)
    (hr : val w ≤ r) (hrb : r ≤ val b)
    (hy : y ≤ val yh) (hv : v ≤ val vh) (hp : val p ≤ curve t +
      7/10 * (2*(k:ℝ)^2/(1000000+(k:ℝ)^2)) * (1-t^2)) :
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
      have hrew : bid j t q r y v = boostK j * (curve t + 7/10 * lossK j * (1-t^2)) -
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

theorem spec_bound (sc : ℕ) : val2 (specLo sc) ≤ 401024/250000 * val sc + 280/1000 := by
  have hm := floor_le (401024*U*sc) 250000
  simp only [specLo, U, val2, val_eq, Nat.cast_add, Nat.cast_mul] at hm ⊢
  push_cast at hm
  linarith only [hm]

end
end QuantumXY.Refined.Cert
