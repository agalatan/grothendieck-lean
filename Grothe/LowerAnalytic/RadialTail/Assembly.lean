import Grothe.LowerAnalytic.RadialTail.Cover

/-!
# Scalar assembly of the identity perturbation for large first-chaos amplitudes

The two support estimates use the same visible cubic and the same remote
variance. Each row gives the expectations before the variance is eliminated.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

open Grothe.Lower HalfTilt

noncomputable section

def base (b : Band) (t q z : ℝ) :=
  t^2 - 2*(b.linear : ℝ)*t - 2*b.cubic*z - e*q

def upper (b : Band) (t q z H y : ℝ) : Prop :=
  y ≤ base b t q z + b.cost + b.residual*H

def priceAt (b : Band) (v y : ℝ) : Prop :=
  y - (b.scale : ℝ)/e*v ≤ b.peakPrice

def raw (i : Central) (t q z v Y : ℝ) :=
  base i.b t q z + i.b.scale*(Y - (i.b.scale : ℝ)/e*v)

/-- The three Rice estimates constrain a single value Y at variance v. -/
def supports (i : Central) (t q z H k y : ℝ) : Prop :=
  ∃ v Y G : ℝ, priceAt i.b v Y ∧ priceAt inside v Y ∧ priceAt outer v Y ∧
    (0.04 ≤ v → 0.14487 ≤ G) ∧ (0.0406 ≤ v → 0.14623 ≤ G) ∧
    y ≤ raw i t q z v Y + i.b.residual*H ∧
    y - (i.b.scale : ℝ)*i.alpha*k ≤ raw i t q z v Y + H/e -
      i.b.scale*i.alpha*(G - 0.0001 - (i.alpha : ℝ)*3.18/4)

private theorem ep : (0 : ℝ) < e := by norm_num [e]

private theorem sq {q z : ℝ} (hz : z^2 ≤ 2*q) (b : ℝ) :
    -2*b*z - e*q ≤ 2*b^2/e := by
  rw [le_div_iff₀ ep]
  linarith only [sq_nonneg (2*b+(e : ℝ)*z), mul_le_mul_of_nonneg_left hz (sq_nonneg (e : ℝ))]

private theorem cut_price {i : Central} {v Y : ℝ} {a : Band} {v₀ : ℚ}
    (hm : 0 ≤ (i.b.scale : ℝ)) (h : priceAt a v Y)
    (hu : i.b.scale ≤ a.scale) (hv : v ≤ v₀) :
    i.b.scale*(Y - (i.b.scale : ℝ)/e*v) ≤ (i.b.cost : ℝ) - i.gain a v₀ := by
  simp only [Band.cost, Central.gain, Rat.cast_mul, Rat.cast_div, Rat.cast_sub]
  exact price_gain hm (Rat.cast_le.mpr hu) ep hv h

set_option maxHeartbeats 800000 in
private theorem central_bound {t q z H k y : ℝ}
    (hz : z^2 ≤ 2*q) (hH : 0 ≤ H) (hk : 0 ≤ k)
    {i : Central} (hi : i.valid) (hl : (i.lo : ℝ) ≤ t) (hr : t ≤ i.hi)
    (h : supports i t q z H k y) :
    y - 2*nu*k ≤ (target : ℝ) := by
  obtain ⟨_,_,hm,hw,hw',_,_,hc,hδ,hout,hin,hmax⟩ := hi
  obtain ⟨v,Y,G,hp,h₁,h₂,hg,hg',hpure,htail⟩ := h
  have hm' : (0 : ℝ) ≤ i.b.scale := by exact_mod_cast (zero_le_one.trans hm)
  have hc' := congrArg (Rat.cast (K := ℝ)) hc
  have hδ' := (Rat.cast_le (K := ℝ)).mpr hδ
  push_cast at hc' hδ'
  have hw₁ : (0 : ℝ) ≤ i.share := by exact_mod_cast hw
  have hw₂ : (i.share : ℝ) ≤ 1 := by exact_mod_cast hw'
  have hmix := mix_tests hH hw₁ hw₂ hc' hδ' hpure htail
  have hn : (0 : ℝ) ≤ 2*nu := by norm_num [nu]
  have h0 : y - 2*nu*k ≤ raw i t q z v Y := by
    linarith only [hpure, mul_nonneg hn hk, mul_nonpos_of_nonpos_of_nonneg
      (show (i.b.residual : ℝ) ≤ 0 by
        by_contra! hpos
        have h1 := mul_nonneg (sub_nonneg.mpr hw₂) hpos.le
        have h2 := div_nonneg hw₁ ep.le
        have h3 : (i.share : ℝ) = 0 := by
          exact (div_eq_zero_iff.mp (show (i.share : ℝ)/e = 0 by linarith)).resolve_right ep.ne'
        rw [h3] at hδ'
        exact hpos.not_ge (by simpa using hδ')) hH]
  have hd : (raw i t q z v Y) ≤ base i.b t q z + i.b.cost := by
    unfold raw
    rw [Band.cost, Rat.cast_mul]
    exact add_le_add_right (mul_le_mul_of_nonneg_left hp hm') _
  have hx : y - 2*nu*k ≤ base i.b t q z + i.b.cost - (i.bonus : ℝ) := by
    rw [Central.bonus, Rat.cast_min, apply_ite Rat.cast, Rat.cast_min, Rat.cast_add]
    apply variance_cases (v := v) i.split
    · intro hv
      have hcut := cut_price (i := i) (v₀ := 0.04) hm' h₂ hout (by push_cast; linarith only [hv])
      unfold raw at h0
      linarith only [hcut, h0]
    · intro hv
      unfold Central.mass
      push_cast
      linarith only [hmix, hd, mul_le_mul_of_nonneg_left (hg hv) hn]
    · intro hv hv'
      have hcut := cut_price (i := i) (v₀ := 0.0406) hm' h₁ hin (by push_cast; linarith only [hv'])
      unfold Central.mass
      push_cast
      unfold raw at hmix
      linarith only [hcut, hmix, mul_le_mul_of_nonneg_left (hg hv) hn]
    · intro hv
      unfold Central.mass
      push_cast
      linarith only [hmix, hd, mul_le_mul_of_nonneg_left (hg' hv) hn]
  have hq := quadVal_le_quadMax i.intercept (-2*i.b.linear) 1 i.lo i.hi t hl hr
  refine le_trans ?_ (hq.trans (Rat.cast_le.mpr hmax))
  unfold Central.intercept
  push_cast
  unfold base at hx
  linarith only [hx, sq hz i.b.cubic]

private theorem ordinary_bound {t q z H k y : ℝ} (hz : z^2 ≤ 2*q) (hH : 0 ≤ H) (hk : 0 ≤ k)
    {i : Interval} (hi : ordinaryOK i) (hl : (i.lo : ℝ) ≤ t) (hr : t ≤ i.hi)
    (h₁ : upper i.first t q z H y) (h₂ : upper i.second t q z H y) :
    y - 2*nu*k ≤ (target : ℝ) := by
  obtain ⟨h0,h1,_,_,hδ,hmax⟩ := hi
  have hw : (0 : ℝ) ≤ i.weight := by exact_mod_cast h0
  have hw' : (i.weight : ℝ) ≤ 1 := by exact_mod_cast h1
  have hm : y ≤ t^2 - 2*(i.mix Band.linear : ℝ)*t + i.mix Band.cost -
      2*i.mix Band.cubic*z - e*q + i.mix Band.residual*H := by
    unfold upper base at h₁ h₂
    simp only [Interval.mix, Rat.cast_add, Rat.cast_mul, Rat.cast_sub, Rat.cast_one]
    linarith only [mul_le_mul_of_nonneg_left h₁ hw,
      mul_le_mul_of_nonneg_left h₂ (sub_nonneg.mpr hw')]
  have hδ' : (i.mix Band.residual : ℝ) ≤ 0 := by exact_mod_cast hδ
  have hn : (0 : ℝ) ≤ 2*nu := by norm_num [nu]
  have hq := quadVal_le_quadMax i.intercept i.slope 1 i.lo i.hi t hl hr
  refine le_trans ?_ (hq.trans (Rat.cast_le.mpr hmax))
  unfold Interval.intercept Interval.slope
  have hx := sq hz (i.mix Band.cubic)
  norm_num [e] at hx hm ⊢
  linarith only [hm, hx, mul_nonpos_of_nonpos_of_nonneg hδ' hH, mul_nonneg hn hk]

/-- It suffices to supply the two physical support bounds and three Rice estimates on each
central interval, together with the signed estimates from the existing cubic proof. -/
theorem high_bound {t q z H k y : ℝ} (ht : 0.8012 ≤ t) (hu : t ≤ 0.887)
    (hz : z^2 ≤ 2*q) (hH : 0 ≤ H) (hk : 0 ≤ k)
    (hold : ∀ b ∈ bands, (b.lo : ℝ) ≤ t → upper b t q z H y)
    (hnew : ∀ i ∈ central, (i.lo : ℝ) ≤ t → supports i t q z H k y) :
    y - 2*nu*k ≤ (target : ℝ) := by
  rcases coverage ht hu with ⟨i,hi,hl,hr⟩ | ⟨i,hi,hl,hr⟩
  · have hc := of_decide_eq_true (List.all_eq_true.mp arithmetic.2 i hi)
    obtain ⟨hm,hn⟩ := ordinary_mem hi
    have ha := hold i.first hm ((Rat.cast_le.mpr hc.2.2.1).trans hl)
    have hb := hold i.second hn ((Rat.cast_le.mpr hc.2.2.2.1).trans hl)
    exact ordinary_bound hz hH hk hc hl hr ha hb
  · have hc := of_decide_eq_true (List.all_eq_true.mp arithmetic.1 i hi)
    exact central_bound hz hH hk hc hl hr (hnew i hi hl)

end

end Grothe.LowerAnalytic.RadialTail
