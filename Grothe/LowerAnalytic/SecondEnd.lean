-- Grothe/LowerAnalytic/SecondEnd.lean
import Grothe.LowerAnalytic.JointEnd
import Grothe.LowerAnalytic.QuinticSupport
import Grothe.Lower.JointSecond

/-!
# Transfer for the 51% witness of #1354

The projection deficit and the row estimates suffice on [0,.444] and
[.51,.598]. Up to .69 this leaves the elliptic support on (.444,.51) and
the two displaced trials only on their checked remote intervals.
Above .69 use the same intermediate interpolation as for the 47.6% witness,
with the new pure cubic and common peak prices.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Grothe.Lower Grothe.Lower.Joint.Second

namespace Grothe.LowerAnalytic.Joint

private theorem small51_value {t d s : ℝ} (ht : t^2 ≤ (3295/10000)^2)
    (hd : t^2 ≤ d) (hd' : d ≤ 1) (hs : s + Real.pi/4*d^2 ≤ Real.pi/4) :
    t^2 + 778636/10^6*s + 69564/10^6*(d-t^2) < 712919842/10^9 := by
  have hd0 := (sq_nonneg t).trans hd
  have hπ : Real.pi ≤ 31416/10000 := by linarith only [Real.pi_lt_d20]
  have hm := mul_nonneg (sub_nonneg.mpr hπ)
    (sub_nonneg.mpr (show d^2 ≤ (1 : ℝ) by simpa using pow_le_pow_left₀ hd0 hd' 2))
  linarith only [hm,hs,ht,hd,sq_nonneg (d-(3295/10000)^2)]

theorem small51 {n : ℕ} {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 3295/10000) :
    MVOf n (778636/10^6) (69564/10^6) f g < 712919842/10^9 := by
  have hd : tOf n f g ^ 2 ≤ 1-‖kOf n f g‖^2 := by
    unfold tOf
    linarith only [normSq_hOf_add_normSq_kOf n hf hg,
      pow_le_pow_left₀ (norm_nonneg _) ((H10 n).norm_starProjection_apply_le (hOf n f g)) 2]
  have hp := small51_value (pow_le_pow_left₀ (norm_nonneg _) ht 2) hd
    (sub_le_self _ (sq_nonneg _)) (projection_defect n _ (norm_kOf_le n hf hg))
  have hr := MVOf_le_relax n (e := 778636/10^6) (j := 69564/10^6) (by norm_num) hf hg
  unfold QkOf tOf at hr
  linarith only [hr,hp,sq_nonneg ‖QhOf n f g‖,sq_nonneg ‖PkOf n f g‖,sq_nonneg ‖SkOf n f g‖]

/-- All three supports must apply to the same aligned pair and direction.
When the remote projection vanishes any unit direction is allowed. -/
def Supports51 {r : ℕ} (f g : L2G (r+1)) : Prop :=
  let hm := measurable_trunc (Lp.stronglyMeasurable f).measurable
  let hm' := measurable_trunc (Lp.stronglyMeasurable g).measurable
  let hb := norm_trunc_le ⇑f
  let hb' := norm_trunc_le ⇑g
  ∀ Y ∈ H21 r, ‖Y‖ = 1 →
    pres hm hm' hb hb' = (‖pres hm hm' hb hb'‖ : ℂ) • Y →
    Inputs (projected hm hm' hb hb' f g Y) (Quintic.W (trunc ⇑f) (trunc ⇑g))

structure Remaining51 {r : ℕ} (f g : L2G (r+1)) : Prop extends
    High f g (51/100) (713098/10^6) (712919842/10^9) where
  supports : tOf (r+1) f g ≤ 69/100 → Supports51 f g

set_option maxHeartbeats 800000 in
private theorem alignedLow {r : ℕ} (hn : 0 < r) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G (r+1)} (hf : f ∈ Unimod (stdGaussian ((r+1)+(r+1))))
    (hg : g ∈ Unimod (stdGaussian ((r+1)+(r+1))))
    (hp : (H10 (r+1)).starProjection (hOf (r+1) f g) = (tOf (r+1) f g : ℂ) • zeta0 r)
    (ht : 3295/10000 < tOf (r+1) f g) (h69 : tOf (r+1) f g ≤ 69/100)
    (h : Needed (tOf (r+1) f g) → Supports51 f g ∧
      3/4*tOf (r+1) f g - 1/4*(inner ℂ (vL (r+1) 0) (hOf (r+1) f g)).re -
        71022/10^5 ≤ Quintic.W (trunc ⇑f) (trunc ⇑g)) :
    MVOf (r+1) (778636/10^6) (69564/10^6) f g < 712919842/10^9 := by
  have hm := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hm' := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hb := norm_trunc_le ⇑f
  have hb' := norm_trunc_le ⇑g
  have hr := pres_sq_add_tOf_sq_le_pi_div_four hm hm' hb hb' f g (trunc_ae hf) (trunc_ae hg) hp
  obtain ⟨Y,hY,h1,hu⟩ := choose_direction hn (pres_mem hm hm' hb hb')
  have hv := feasible hm hm' hb hb' hf hg (trunc_ae hf) (trunc_ae hg) hY h1
  have ha := planes hm hm' hb hb' hcaps hf hg (trunc_ae hf) (trunc_ae hg) hp hY h1 hu
    (‖ShOf (r+1) f g‖^2) (‖SkOf (r+1) f g‖^2)
  have hrad : tOf (r+1) f g ^ 2 + ‖pres hm hm' hb hb'‖ ^ 2 ≤ (Grothe.Lower.Joint.radiusSq : ℝ) := by
    norm_num [Grothe.Lower.Joint.radiusSq]
    linarith only [Real.pi_lt_d20, hr]
  have hlow : (projected hm hm' hb hb' f g Y).value weight < (cap : ℝ) := by
    by_cases hn' : Needed (tOf (r+1) f g)
    · obtain ⟨hi,hW⟩ := h hn'
      exact Grothe.Lower.Joint.Second.low hv ha (hi Y hY h1 hu) hW hrad hn' h69 (norm_nonneg _)
    have hmass : ‖kOf (r+1) f g‖^2 ≤ 1 := by
      linarith only [normSq_hOf_add_normSq_kOf _ hf hg, sq_nonneg ‖hOf (r+1) f g‖]
    have hdef := projection_defect (r+1) _ (norm_kOf_le _ hf hg)
    have hc : Real.pi/4 ≤ (Grothe.Lower.Joint.radiusSq : ℝ) := by
      norm_num [Grothe.Lower.Joint.radiusSq]
      linarith only [Real.pi_lt_d20]
    have hd : (1-‖kOf (r+1) f g‖^2)^2 ≤ 1 := by
      nlinarith only [hmass, sq_nonneg ‖kOf (r+1) f g‖]
    refine Grothe.Lower.Joint.Second.rows hv ha ?_ hrad
      (show 329/1000 ≤ tOf (r+1) f g by linarith only [ht]) (norm_nonneg _) hn'
    change ‖QkOf (r+1) f g‖^2 + _ * (1-‖kOf (r+1) f g‖^2)^2 ≤ _
    unfold QkOf
    linarith only [hdef, mul_nonneg (sub_nonneg.mpr hc) (sub_nonneg.mpr hd)]
  rw [MVOf_eq]
  norm_num [Grothe.Lower.Joint.Point.value, projected, frame, weight,
    Grothe.Lower.Joint.rate, Grothe.Lower.Joint.fifth, cap] at hlow ⊢
  exact hlow

/-- Two full amplitude bands for arbitrary unimodular pairs. The only
cap hypothesis is the one already supplied by the existing node certificates. -/
theorem bands51 {n : ℕ} (hn : 2 ≤ n) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 444/1000 ∨ (51/100 ≤ tOf n f g ∧ tOf n f g ≤ 598/1000)) :
    MVOf n (778636/10^6) (69564/10^6) f g < 712919842/10^9 := by
  rcases le_or_gt (tOf n f g) (3295/10000) with he | he
  · exact small51 hf hg he
  obtain ⟨r,rfl⟩ : ∃ r, n = r+1 := ⟨n-1, by omega⟩
  obtain ⟨U,hp⟩ := move_to_frame f g
  have hu := Cop_unimod U hf
  have hv := Cop_unimod U hg
  rw [← MVOf_Cop U]
  refine alignedLow (by omega) hcaps hu hv hp ?_ ?_ ?_
  · rwa [tOf_Cop]
  · rw [tOf_Cop]
    rcases ht with h | h <;> linarith
  · intro h
    rw [tOf_Cop] at h
    rcases ht with h₁ | ⟨h₁,h₂⟩
    · exact (h.1.not_ge h₁).elim
    · exact (h.2.elim h₁.not_gt h₂.not_gt).elim

set_option maxHeartbeats 800000 in
theorem aligned51 {r : ℕ} (hn : 0 < r) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G (r+1)} (hf : f ∈ Unimod (stdGaussian ((r+1)+(r+1))))
    (hg : g ∈ Unimod (stdGaussian ((r+1)+(r+1))))
    (hp : (H10 (r+1)).starProjection (hOf (r+1) f g) = (tOf (r+1) f g : ℂ) • zeta0 r)
    (ht : Needed (tOf (r+1) f g)) (h : Remaining51 f g) :
    MVOf (r+1) (778636/10^6) (69564/10^6) f g ≤ 712919842/10^9 := by
  have hm := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hm' := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hb := norm_trunc_le ⇑f
  have hb' := norm_trunc_le ⇑g
  have hr := pres_sq_add_tOf_sq_le_pi_div_four hm hm' hb hb' f g (trunc_ae hf) (trunc_ae hg) hp
  rcases le_total (tOf (r+1) f g) (69/100) with h69 | h69
  · apply le_of_lt
    refine alignedLow hn hcaps hf hg hp (by linarith only [ht.1]) h69 (fun _ => ⟨h.supports h69, ?_⟩)
    have hW := Quintic.lower hm hm' hb hb' (trunc_ae hf) (trunc_ae hg) hp
    linarith only [hW]
  have ht' : tOf (r+1) f g ≤ 887/1000 := by
    nlinarith only [hr, Real.pi_lt_d20, sq_nonneg ‖pres hm hm' hb hb'‖]
  have hbound := h.toHigh.bound (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by linarith only [h69]) ht'
  norm_num at hbound ⊢
  exact hbound

theorem lower51_of_remaining (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hrest : ∀ (r : ℕ), 0 < r → ∀ f ∈ Unimod (stdGaussian ((r+1)+(r+1))),
      ∀ g ∈ Unimod (stdGaussian ((r+1)+(r+1))),
      (H10 (r+1)).starProjection (hOf (r+1) f g) = (tOf (r+1) f g : ℂ) • zeta0 r →
      Needed (tOf (r+1) f g) → Remaining51 f g)
    {K : ℝ} (hK : IsGrothendieckBound K) : 1402682238713/10^12 < K := by
  refine lt_of_lt_of_le (by norm_num : (1402682238713/10^12 : ℝ) < 1 / (712919842/10^9))
    (lower_of_mixedCap (e := 778636/10^6) (j := 69564/10^6)
      (by norm_num) (by norm_num) 2 ?_ hK)
  intro n hn
  refine mixedCap_of_pairs n fun f hf g hg => ?_
  by_cases ht : Needed (tOf n f g)
  · obtain ⟨r,rfl⟩ : ∃ r, n = r+1 := ⟨n-1, by omega⟩
    obtain ⟨U,hp⟩ := move_to_frame f g
    have hu := Cop_unimod U hf
    have hv := Cop_unimod U hg
    have ht' : Needed (tOf (r+1) (Cop U f) (Cop U g)) := by rwa [tOf_Cop]
    rw [← MVOf_Cop U]
    exact aligned51 (by omega) hcaps hu hv hp ht' (hrest r (by omega) _ hu _ hv hp ht')

  apply le_of_lt
  apply bands51 hn hcaps hf hg
  rcases le_or_gt (tOf n f g) (444/1000) with h | h
  · exact .inl h
  · exact .inr ⟨le_of_not_gt fun a => ht ⟨h,.inl a⟩,le_of_not_gt fun a => ht ⟨h,.inr a⟩⟩

end Grothe.LowerAnalytic.Joint
