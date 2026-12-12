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

/-- Inputs still required above .666. The final field allows the two
prices to be taken on the same high-amplitude interval. -/
structure Remaining {m : ℕ} (f g : L2G m) (u : ℝ) : Prop where
  displaced : tOf m f g ≤ 690/1000 → 420/1000 ≤ u → u ≤ 580/1000 →
    MVOf m (4/5) (1364/10000) f g ≤
      7127/10000 + (690/1000-tOf m f g) *
        (2*(733/1000 + (15/100)*(1464/10000)) - tOf m f g - 690/1000) +
        (4/5)*(u - 5031/10000)^2
  quarter : 690/1000 ≤ tOf m f g → tOf m f g ≤ 75/100 →
    MVOf m (7673/10000) (341/10000) f g ≤ 71301/100000
  pure : 75/100 ≤ tOf m f g → tOf m f g ≤ 81/100 →
    VOf m (7564/10000) 0 f g ≤ 71310/100000
  fifth : 690/1000 ≤ tOf m f g → tOf m f g ≤ 81/100 →
    MVOf m (4/5) (1364/10000) f g ≤ 1000/1403 - 1/100000
  peaks : 81/100 ≤ tOf m f g → tOf m f g ≤ 887/1000 →
    ∃ a b : ℝ, VOf m (7564/10000) 0 f g ≤ a ∧ MVOf m (4/5) (1364/10000) f g ≤ b ∧
      (524/1000)*a + (476/1000)*b ≤ 712933629/1000000000

private theorem above {m : ℕ} {f g : L2G m} {u : ℝ} (h : Remaining f g u)
    (ht : 690/1000 ≤ tOf m f g) (ht' : tOf m f g ≤ 887/1000) :
    MVOf m (7771536/10000000) (649264/10000000) f g ≤ 712933629/1000000000 := by
  rcases le_total (tOf m f g) (75/100) with h75 | h75
  · -- Expand both at the pure cubic.
    have hq := MVOf_mix m (7564/10000) (4/5) (1364/10000) (1/4) f g
    have hw := MVOf_mix m (7564/10000) (4/5) (1364/10000) (476/1000) f g
    norm_num at hq hw
    linarith only [hq,hw,h.quarter ht h75,h.fifth ht (by linarith only [h75])]
  have hw := MVOf_mix m (7564/10000) (4/5) (1364/10000) (476/1000) f g
  rw [MVOf_zero] at hw
  norm_num at hw
  rcases le_total (tOf m f g) (81/100) with h81 | h81
  · linarith only [hw,h.pure h75 h81,h.fifth ht h81]
  obtain ⟨a,b,ha,hb,hc⟩ := h.peaks h81 ht'
  linarith only [hw,ha,hb,hc]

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
  apply above h ha
  have hr := pres_sq_add_tOf_sq_le_pi_div_four hm hm' hb hb' _ _ (trunc_ae hu) (trunc_ae hv) hp
  nlinarith only [hr, Real.pi_lt_d20, sq_nonneg ‖pres hm hm' hb hb'‖]

end Grothe.LowerAnalytic.Joint
