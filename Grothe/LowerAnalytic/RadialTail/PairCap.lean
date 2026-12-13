import Grothe.LowerAnalytic.BufferedCubicRadius
import Grothe.LowerAnalytic.RadialTail.Grid
import Grothe.LowerAnalytic.RadialTail.Together

/-!
# The scalar cap for the identity perturbation

Transfer the low-amplitude and middle-grid constraints to the new objective.
Above the grid, use the signed cubic and phase estimates on the central
intervals. A common rotation preserves the half-difference norm.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory HalfTilt Grothe.Lower

private lemma qk_le {n : ℕ} (k : L2G n) :
    ‖(H21 n).starProjection k‖ ^ 2 ≤ ‖k‖ ^ 2 :=
  pow_le_pow_left₀ (norm_nonneg _) (Submodule.norm_starProjection_apply_le _ _) 2

private theorem shoulder (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hs : SphereComparison) (hn : 0 < n) (f g : L2G (n+1))
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (hl : 0.726 ≤ tOf (n+1) f g) (hu : tOf (n+1) f g ≤ 0.8012)
    (hrad : ‖(remote n).starProjection (kOf (n+1) f g)‖ ^ 2 + tOf (n+1) f g ^ 2 ≤ Real.pi/4) :
    VOf (n+1) profileCoeff 0 f g - 2*nu*‖kOf (n+1) f g‖^2 ≤ (target : ℝ) := by
  have hfm : Measurable (trunc ⇑f) := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hgm : Measurable (trunc ⇑g) := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hfb := norm_trunc_le ⇑f
  have hgb := norm_trunc_le ⇑g
  have hprices := fun a ↦ repriced hfm hgm hfb hgb a hcaps f g hf hg (trunc_ae hf) (trunc_ae hg) hP
  rw [← remote_norm hfm hgm hfb hgb f g (trunc_ae hf) (trunc_ae hg)] at hprices
  have hp := normSq_starProjection_add_le (H10 _) (H21 _) (H21_le_orthogonal _) (hOf (n+1) f g)
  change tOf (n+1) f g ^ 2 + ‖QhOf (n+1) f g‖ ^ 2 ≤ _ at hp
  have hk : ‖kOf (n+1) f g‖ ^ 2 ≤ 1 - tOf (n+1) f g ^ 2 - ‖QhOf (n+1) f g‖ ^ 2 := by
    linarith only [hp, normSq_hOf_add_normSq_kOf (n+1) hf hg]
  have hplanes := RadialGame.planes hn (h := hOf (n+1) f g) (k := kOf (n+1) f g)
    (by rwa [hOf_add_kOf]) (by rwa [hOf_sub_kOf]) (normSq_hOf_add_normSq_kOf _ hf hg)
    (aligned_inner hP) hk
  have hb := middle hl hu (norm_nonneg _) hrad (sq_nonneg ‖PkOf (n+1) f g‖)
    (visible_sq_le (hOf (n+1) f g)) (qk_le (kOf (n+1) f g)) hplanes hprices
    (row04_plane hcaps hn f g hf hg hP) (grid_trials hs hn f g hf hg hP)
  rw [VOf_zero]
  unfold QhOf QkOf profileCoeff
  linarith only [hb]

private theorem aligned_cap (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hc : BaseComparison) (hp : RicePrices)
    {n : ℕ} (hn : 0 < n) {f g : L2G (n+1)}
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (ht : 0.726 < tOf (n+1) f g) :
    VOf (n+1) profileCoeff 0 f g - 2*nu*‖kOf (n+1) f g‖^2 ≤ (target : ℝ) := by
  have hrad : ‖(remote n).starProjection (kOf (n+1) f g)‖^2 + tOf (n+1) f g ^ 2 ≤ Real.pi/4 := by
    have hfm : Measurable (trunc ⇑f) := measurable_trunc (Lp.stronglyMeasurable f).measurable
    have hgm : Measurable (trunc ⇑g) := measurable_trunc (Lp.stronglyMeasurable g).measurable
    have hfb := norm_trunc_le ⇑f
    have hgb := norm_trunc_le ⇑g
    rw [remote_norm hfm hgm hfb hgb f g (trunc_ae hf) (trunc_ae hg)]
    exact pres_sq_add_tOf_sq_le_pi_div_four hfm hgm hfb hgb f g (trunc_ae hf) (trunc_ae hg) hP
  rcases le_or_gt (tOf (n+1) f g) 0.8012 with hl | hl
  · exact shoulder hcaps (spheres_of_base hc hp) hn f g hf hg hP ht.le hl hrad
  have hu : tOf (n+1) f g ≤ 0.887 := by
    apply le_of_sq_le_sq _ (by norm_num)
    linarith only [hrad, sq_nonneg ‖(remote n).starProjection (kOf (n+1) f g)‖, Real.pi_lt_d20]
  refine high_bound hl.le hu (visible_sq_le (hOf (n+1) f g))
    (shellEnergy_nonneg (kOf (n+1) f g)) (sq_nonneg _) ?_
    (simultaneous hc hp hn hf hg hP hrad)
  intro b hb hbt
  have h := aligned_profile (profiles_of_base hc hp) hn hf hg hP hrad b hb hbt
  rw [upper, base, coeff_eq]
  unfold RawProfile at h
  unfold QhOf profileCoeff at *
  linarith only [h]

/-- The same node, sector and Rice certificates as in the pure cubic proof
suffice for the perturbed witness. -/
theorem pair_cap (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hsmall : ∀ {n : ℕ}, 2 ≤ n → ∀ {f g : L2G n}, f ∈ Unimod (stdGaussian (n+n)) →
      g ∈ Unimod (stdGaussian (n+n)) → tOf n f g ≤ 726/1000 →
      VOf n profileCoeff 0 f g ≤ 17828386647/25000000000)
    (hc : BaseComparison) (hp : RicePrices) : PairCap := by
  intro n hn f hf g hg
  rw [separation_norm hf hg, coeff_eq]
  change VOf n profileCoeff 0 f g - 2*nu*‖kOf n f g‖^2 ≤ (target : ℝ)
  rcases le_or_gt (tOf n f g) 0.726 with ht | ht
  · have hm := hsmall hn hf hg (by linarith only [ht])
    rw [VOf_zero] at hm ⊢
    unfold profileCoeff at hm
    have h := low (show 0 ≤ tOf n f g from norm_nonneg _) ht
      (sq_nonneg ‖PkOf n f g‖) (sq_nonneg ‖QhOf n f g‖) (qk_le (kOf n f g))
      (by unfold QkOf at hm; linarith only [hm])
    unfold profileCoeff QkOf
    linarith only [h]
  obtain ⟨m, rfl⟩ : ∃ m, n=m+1 := ⟨n-1, by omega⟩
  obtain ⟨ζ, hζ, hζ1, hP⟩ := exists_frame_vector (m+1) (Nat.succ_pos m) (hOf (m+1) f g)
  obtain ⟨W, hW⟩ := exists_Cop_eq (Nat.succ_pos m) hζ hζ1
  have hP' : (H10 (m+1)).starProjection (hOf (m+1) (Cop W f) (Cop W g)) =
      (tOf (m+1) (Cop W f) (Cop W g) : ℂ) • zeta0 m := by
    rw [hOf_Cop, P_Cop, hP, map_smul, hW, tOf_Cop]
    rfl
  rw [← VOf_Cop W, ← (Cop W).norm_map (kOf (m+1) f g), ← kOf_Cop]
  exact aligned_cap hcaps hc hp (by omega) (Cop_unimod W hf) (Cop_unimod W hg) hP'
    (by rwa [tOf_Cop])

end Grothe.LowerAnalytic.RadialTail
