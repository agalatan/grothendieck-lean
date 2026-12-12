-- Grothe/LowerAnalytic/SecondEnd.lean
import Grothe.LowerAnalytic.JointEnd
import Grothe.Lower.JointSecond

/-!
# Transfer for the 51% witness of #1354

On [0,.3295] the projection deficit suffices on its own. On (.3295,.69]
the remaining inputs are the elliptic support and two displaced estimates.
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
    Inputs (projected hm hm' hb hb' f g Y)

structure Remaining51 {r : ℕ} (f g : L2G (r+1)) : Prop extends
    High f g (51/100) (713098/10^6) (712919842/10^9) where
  supports : tOf (r+1) f g ≤ 69/100 → Supports51 f g

set_option maxHeartbeats 800000 in
theorem aligned51 {r : ℕ} (hn : 0 < r) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G (r+1)} (hf : f ∈ Unimod (stdGaussian ((r+1)+(r+1))))
    (hg : g ∈ Unimod (stdGaussian ((r+1)+(r+1))))
    (hp : (H10 (r+1)).starProjection (hOf (r+1) f g) = (tOf (r+1) f g : ℂ) • zeta0 r)
    (ht : 3295/10000 < tOf (r+1) f g) (h : Remaining51 f g) :
    MVOf (r+1) (778636/10^6) (69564/10^6) f g ≤ 712919842/10^9 := by
  have hm := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hm' := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hb := norm_trunc_le ⇑f
  have hb' := norm_trunc_le ⇑g
  have hr := pres_sq_add_tOf_sq_le_pi_div_four hm hm' hb hb' f g (trunc_ae hf) (trunc_ae hg) hp
  rcases le_total (tOf (r+1) f g) (69/100) with h69 | h69
  · obtain ⟨Y,hY,h1,hu⟩ := choose_direction hn (pres_mem hm hm' hb hb')
    have hv := feasible hm hm' hb hb' hf hg (trunc_ae hf) (trunc_ae hg) hY h1
    have ha := planes hm hm' hb hb' hcaps hf hg (trunc_ae hf) (trunc_ae hg) hp hY h1 hu
      (‖ShOf (r+1) f g‖^2) (‖SkOf (r+1) f g‖^2)
    have hrad : tOf (r+1) f g ^ 2 + ‖pres hm hm' hb hb'‖ ^ 2 ≤ (Grothe.Lower.Joint.radiusSq : ℝ) := by
      norm_num [Grothe.Lower.Joint.radiusSq]
      linarith only [Real.pi_lt_d20, hr]
    have hl : 3/10 ≤ tOf (r+1) f g := by linarith only [ht]
    have hlow := Grothe.Lower.Joint.Second.low hv ha (h.supports h69 Y hY h1 hu)
      hrad hl h69 (norm_nonneg _)
    rw [MVOf_eq]
    norm_num [Grothe.Lower.Joint.Point.value, projected, frame, weight,
      Grothe.Lower.Joint.rate, Grothe.Lower.Joint.fifth, cap] at hlow ⊢
    exact hlow.le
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
      3295/10000 < tOf (r+1) f g → Remaining51 f g)
    {K : ℝ} (hK : IsGrothendieckBound K) : 1402682238713/10^12 < K := by
  refine lt_of_lt_of_le (by norm_num : (1402682238713/10^12 : ℝ) < 1 / (712919842/10^9))
    (lower_of_mixedCap (e := 778636/10^6) (j := 69564/10^6)
      (by norm_num) (by norm_num) 2 ?_ hK)
  intro n hn
  refine mixedCap_of_pairs n fun f hf g hg => ?_
  rcases le_or_gt (tOf n f g) (3295/10000) with ht | ht
  · exact (small51 hf hg ht).le
  obtain ⟨r,rfl⟩ : ∃ r, n = r+1 := ⟨n-1, by omega⟩
  obtain ⟨U,hp⟩ := move_to_frame f g
  have hu := Cop_unimod U hf
  have hv := Cop_unimod U hg
  have ht' : 3295/10000 < tOf (r+1) (Cop U f) (Cop U g) := by rwa [tOf_Cop]
  rw [← MVOf_Cop U]
  exact aligned51 (by omega) hcaps hu hv hp ht' (hrest r (by omega) _ hu _ hv hp ht')

end Grothe.LowerAnalytic.Joint
