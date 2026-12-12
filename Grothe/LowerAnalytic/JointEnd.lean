-- Grothe/LowerAnalytic/JointEnd.lean
import Grothe.LowerAnalytic.JointBand
import Grothe.LowerAnalytic.HalfTiltRemote

/-!
# Remaining estimates for the 47.6% mixed witness

This is a conditional transfer. The unproved estimates are isolated in
`Remaining`. All are estimates on the same pair in its aligned frame.
The displaced trial uses only one rectangle. The two middle ranges use
different mixtures. Above .81 the prices may depend on the pair, as in
the common grid of the high-amplitude calculation.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Grothe.Lower
namespace Grothe.LowerAnalytic.Joint

/-- The two mixtures use the same quarter and fifth-degree estimates.
The pure cubic allowance and the common peak price depend on the mixture. -/
structure High {m : ℕ} (f g : L2G m) (l pureCap cap : ℝ) : Prop where
  quarter : 690/1000 ≤ tOf m f g → tOf m f g ≤ 75/100 →
    MVOf m (7673/10000) (341/10000) f g ≤ 71301/100000
  pure : 75/100 ≤ tOf m f g → tOf m f g ≤ 81/100 →
    VOf m (7564/10000) 0 f g ≤ pureCap
  fifth : 690/1000 ≤ tOf m f g → tOf m f g ≤ 81/100 →
    MVOf m (4/5) (1364/10000) f g ≤ 1000/1403 - 1/100000
  peaks : 81/100 ≤ tOf m f g → tOf m f g ≤ 887/1000 →
    ∃ a b : ℝ, VOf m (7564/10000) 0 f g ≤ a ∧ MVOf m (4/5) (1364/10000) f g ≤ b ∧
      (1-l)*a + l*b ≤ cap

theorem High.bound {m : ℕ} {f g : L2G m} {l p cap : ℝ} (h : High f g l p cap)
    (hl : 1/4 ≤ l) (hu : l ≤ 1)
    (ha : (4*(1-l)/3)*(71301/100000) + ((4*l-1)/3)*(1000/1403-1/100000) ≤ cap)
    (hb : (1-l)*p + l*(1000/1403-1/100000) ≤ cap)
    (ht : 690/1000 ≤ tOf m f g) (ht' : tOf m f g ≤ 887/1000) :
    MVOf m ((1-l)*(7564/10000)+l*(4/5)) (l*(1364/10000)) f g ≤ cap := by
  rw [MVOf_mix, MVOf_zero]
  have h₁ := sub_nonneg.mpr hu
  have h₂ : 0 ≤ l := by linarith only [hl]
  rcases le_total (tOf m f g) (75/100) with h75 | h75
  · have hq := MVOf_mix m (7564/10000) (4/5) (1364/10000) (1/4) f g
    rw [MVOf_zero] at hq
    rw [show (1-(1:ℝ)/4)*(7564/10000)+1/4*(4/5) = 7673/10000 by norm_num,
      show (1:ℝ)/4*(1364/10000) = 341/10000 by norm_num] at hq
    have hh := h.quarter ht h75
    rw [hq] at hh
    have h₃ : 0 ≤ (4*l-1)/3 := by linarith only [hl]
    linear_combination ha + (4*(1-l)/3)*hh + ((4*l-1)/3)*h.fifth ht (by linarith only [h75])
  rcases le_total (tOf m f g) (81/100) with h81 | h81
  · linear_combination hb + (1-l)*h.pure h75 h81 + l*h.fifth ht h81
  obtain ⟨a,b,hc,hd,he⟩ := h.peaks h81 ht'
  linear_combination he + (1-l)*hc + l*hd

/-- Inputs still required above .666. The final field allows the two
prices to be taken on the same high-amplitude interval. -/
structure Remaining {m : ℕ} (f g : L2G m) (u : ℝ) : Prop extends
    High f g (476/1000) (71310/100000) (712933629/1000000000) where
  displaced : tOf m f g ≤ 690/1000 → 420/1000 ≤ u → u ≤ 580/1000 →
    MVOf m (4/5) (1364/10000) f g ≤
      7127/10000 + (690/1000-tOf m f g) *
        (2*(733/1000 + (15/100)*(1464/10000)) - tOf m f g - 690/1000) +
        (4/5)*(u - 5031/10000)^2

/-- End-to-end transfer with the missing bands explicit. In particular
there is no fifth-degree input on the entire interval [0,.666]. -/
theorem lower_of_remaining (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hrest : ∀ (r : ℕ), 0 < r → ∀ f ∈ Unimod (stdGaussian ((r+1)+(r+1))),
      ∀ g ∈ Unimod (stdGaussian ((r+1)+(r+1))),
      (H10 (r+1)).starProjection (hOf (r+1) f g) = (tOf (r+1) f g : ℂ) • zeta0 r →
      666/1000 < tOf (r+1) f g →
      Remaining f g ‖(HalfTilt.remote r).starProjection (kOf (r+1) f g)‖)
    {K : ℝ} (hK : IsGrothendieckBound K) : 1402655113075/10^12 < K := by
  refine lt_of_lt_of_le (by norm_num : (1402655113075/10^12 : ℝ) < 1 / (712933629/1000000000))
    (lower_of_mixedCap (e := 7771536/10000000) (j := 649264/10000000)
      (by norm_num) (by norm_num) 2 ?_ hK)
  intro n hn
  refine mixedCap_of_pairs n fun f hf g hg => ?_
  rcases le_or_gt (tOf n f g) (666/1000) with ht | ht
  · exact (through_666 hn hcaps hf hg ht).le
  obtain ⟨r,rfl⟩ : ∃ r, n = r+1 := ⟨n-1, by omega⟩
  obtain ⟨U,hp⟩ := move_to_frame f g
  have hu := Cop_unimod U hf
  have hv := Cop_unimod U hg
  have h := hrest r (by omega) _ hu _ hv hp (by rwa [tOf_Cop])
  have hm := measurable_trunc (Lp.stronglyMeasurable (Cop U f)).measurable
  have hm' := measurable_trunc (Lp.stronglyMeasurable (Cop U g)).measurable
  have hb := norm_trunc_le ⇑(Cop U f)
  have hb' := norm_trunc_le ⇑(Cop U g)
  rw [← MVOf_Cop U]
  rcases le_total (tOf (r+1) (Cop U f) (Cop U g)) (690/1000) with ha | ha
  · rw [HalfTilt.remote_norm hm hm' hb hb' _ _ (trunc_ae hu) (trunc_ae hv)] at h
    exact (low_mixed hm hm' hb hb' (by omega) hcaps hu hv (trunc_ae hu) (trunc_ae hv) hp
      (by rw [tOf_Cop]; linarith only [ht]) ha (fun _ => h.displaced ha)).le
  have ht' : tOf (r+1) (Cop U f) (Cop U g) ≤ 887/1000 := by
    have hr := pres_sq_add_tOf_sq_le_pi_div_four hm hm' hb hb' _ _ (trunc_ae hu) (trunc_ae hv) hp
    nlinarith only [hr, Real.pi_lt_d20, sq_nonneg ‖pres hm hm' hb hb'‖]
  convert h.toHigh.bound (by norm_num) (by norm_num) (by norm_num) (by norm_num) ha ht' using 1
  norm_num

end Grothe.LowerAnalytic.Joint
