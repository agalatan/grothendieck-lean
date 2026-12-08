import Grothe.LowerAnalytic.HalfTiltFamily
import Grothe.LowerAnalytic.HalfTiltFixed
import Grothe.LowerAnalytic.HalfTiltPrices
import Grothe.LowerAnalytic.HalfTiltScale

/-!
# Reduction to three undilated comparisons and scalar Rice prices

All twenty-three uses of the modulus estimate factor through the same
base assertion. The scalar prices concern just two complex Gaussians.
Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

/-- The expected values at the fourteen radii and supporting lines on the
other nine bands. No arbitrary-dimensional Gaussian space occurs here. -/
structure RicePrices : Prop where
  sphere : ∀ j ∈ gridTrials, rice 0.8129036 0.1346442 ((j.w : ℝ)^2) ≤ (j.B : ℝ)
  ball : ∀ b ∈ bands.drop 12, TangentEstimate b (rice b.baseLinear b.baseCubic)

def Band.profile (b : Band) : TiltRow :=
  if b.lo < 83/100 then .six else if b.lo < 21/25 then .seven else .peak

private def Band.matching (b : Band) : Prop :=
  b.profile ∈ profiles ∧ b.profile.l = b.baseLinear ∧ b.profile.β = b.baseCubic ∧
  b.profile.price = b.price ∧ b.energy ≤ b.profile.limit ∧
  b.linear = b.scale * b.baseLinear ∧ b.cubic = b.scale * b.baseCubic

private instance (b : Band) : Decidable b.matching := by unfold Band.matching; infer_instance

private theorem matching_checked : (bands.drop 12).all (fun b => decide b.matching) = true := by
  decide +kernel

set_option maxHeartbeats 1000000 in
theorem spheres_of_base (hc : BaseComparison) (hp : RicePrices) : SphereComparison := by
  intro n hn j hj G hG hnorm
  have hm : 0 < factor := by norm_num [factor]
  have hprice : 0.315 * max (factor - 1) 0 ≤ factor / 0.7519 - 125/94 := by norm_num [factor]
  have hr : ‖(remote n).starProjection G‖ / factor = j.w := by
    rw [hnorm, mul_div_cancel_left₀ _ hm.ne']
  have hb := hc .six (List.mem_cons_self ..) n hn
  have hl : (TiltRow.six.l : ℝ) = 0.8129036 := by norm_num [TiltRow.six]
  have hβ : (TiltRow.six.β : ℝ) = 0.1346442 := by norm_num [TiltRow.six]
  have hp₀ : (TiltRow.six.price : ℝ) = 125/94 := by norm_num [TiltRow.six]
  have hu : (TiltRow.six.limit : ℝ) = 0.098 := by norm_num [TiltRow.six]
  rw [hl, hβ, hp₀, hu] at hb
  obtain ⟨ξ, hξ, hcost⟩ := scale_trial (remote n) (by norm_num : (0 : ℝ) < 0.7519)
    hm hprice (visible n 0.8129036 0.1346442) G hG (B := j.B) (by
      intro g hg hrad
      rw [hr] at hrad
      obtain ⟨ξ, hξ, hcharge, htrial⟩ := hb g hg (by
        rw [hrad]
        exact (gridTrial_range hj).2)
      refine ⟨ξ, hξ, hcharge, ?_⟩
      rw [hrad] at htrial ⊢
      have ht := hp.sphere j hj
      linarith only [htrial, ht])
  refine ⟨ξ, hξ, ?_⟩
  rw [hr, visible_scale] at hcost
  rw [show factor / 0.7519 = 1 / 0.752 by norm_num [factor],
    one_div, inv_mul_eq_div] at hcost
  exact hcost

private theorem energy_and_rim {b : Band} (hb : b ∈ bands.drop 12) {x : ℝ}
    (hx : 0 ≤ x) (h : x ≤ √(b.limit : ℝ)) :
    (x / (b.scale : ℝ))^2 ≤ b.energy ∧
    (b.rim x = 0 ∨ (x / (b.scale : ℝ))^2 = b.energy ∧
      (b.rim x)^2 ≤ ((b.stretch : ℝ)-1)^2 * b.limit) := by
  have hm := scale_pos hb
  have hu := energy_pos hb
  have hl : 0 ≤ (b.limit : ℝ) := by rw [limit_eq_scale hb]; positivity
  have hv := Real.sq_sqrt hl
  constructor
  · rw [div_pow, div_le_iff₀ (by positivity)]
    exact (pow_le_pow_left₀ hx h 2).trans_eq (hv.trans ((limit_eq_scale hb).trans (mul_comm _ _)))
  by_cases he : x = √(b.limit : ℝ)
  · right
    rw [Band.rim, ite_eq_left he, he, mul_pow, hv, div_pow, hv]
    exact ⟨by rw [limit_eq_scale hb, mul_div_cancel_left₀ _ (by positivity)], le_rfl⟩
  · exact Or.inl (by rw [Band.rim, ite_eq_right he])

set_option maxHeartbeats 800000 in
theorem profiles_of_base (hc : BaseComparison) (hp : RicePrices) : ProfileComparison := by
  intro n hn b hb G hG hnorm
  obtain ⟨ha, hl, hβ, hp₀, hu, hl', hβ'⟩ :=
    of_decide_eq_true (List.all_eq_true.mp matching_checked b hb)
  obtain ⟨hv, hr⟩ := energy_and_rim hb (norm_nonneg _) hnorm
  have ht := profile_price hb (hp.ball b hb) (sq_nonneg _) hv hr
  have hbase := hc b.profile ha n hn
  rw [hl, hβ, hp₀] at hbase
  obtain ⟨ξ, hξ, hcost⟩ := scale_trial (remote n) (by norm_num : (0 : ℝ) < 7519/10000)
    (scale_pos hb) (scale_price hb) (visible n b.baseLinear b.baseCubic) G hG
    (B := rice b.baseLinear b.baseCubic ((‖(remote n).starProjection G‖ / (b.scale : ℝ))^2)) (by
      intro g hg he
      have h := hbase g hg (by rw [he]; exact hv.trans (Rat.cast_le.mpr hu))
      rw [← he]
      exact h)
  refine ⟨ξ, hξ, ?_⟩
  rw [visible_scale] at hcost
  rw [hl', hβ', Rat.cast_mul, Rat.cast_mul]
  linarith only [ht, hcost]

end Grothe.LowerAnalytic.HalfTilt
