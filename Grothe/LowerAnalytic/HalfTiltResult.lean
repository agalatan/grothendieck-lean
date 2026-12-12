-- Grothe/LowerAnalytic/HalfTiltResult.lean
import Grothe.LowerAnalytic.CapNodes
import Grothe.LowerAnalytic.HalfTiltCertified
import Grothe.LowerAnalytic.HalfTiltCore
import Grothe.LowerAnalytic.HalfTiltPhysical
import Grothe.LowerAnalytic.HalfTiltPolarized
import Grothe.LowerAnalytic.HalfTiltRetune
import Grothe.LowerAnalytic.HalfTiltSectorCertified
import Grothe.LowerAnalytic.HalfTiltSectors
import Grothe.LowerAnalytic.HalfTiltSliceResult

/-!
# The pure cubic lower bound

The node caps give the low range and support the fixed-radius estimates.
The ten profile bands reach beyond the Gaussian radius, so the same
estimate handles the whole upper range.

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

theorem remote_radius {n : ℕ} {f g : L2G (n+1)}
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    ‖(remote n).starProjection (kOf (n+1) f g)‖ ^ 2 + tOf (n+1) f g ^ 2 ≤ Real.pi/4 := by
  have hfm : Measurable (trunc ⇑f) := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hgm : Measurable (trunc ⇑g) := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hfb := norm_trunc_le ⇑f
  have hgb := norm_trunc_le ⇑g
  rw [remote_norm hfm hgm hfb hgb f g (trunc_ae hf) (trunc_ae hg)]
  exact pres_sq_add_tOf_sq_le_pi_div_four hfm hgm hfb hgb f g (trunc_ae hf) (trunc_ae hg) hP

private theorem aligned_cap (hs : SphereComparison) (hp : ProfileComparison)
    {n : ℕ} (hn : 0 < n) {f g : L2G (n+1)}
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (ht : 0.746 < tOf (n+1) f g) :
    VOf (n+1) (7543/10000) 0 f g ≤ 71314123/100000000 := by
  have hrad := remote_radius hf hg hP
  rcases le_or_gt (tOf (n+1) f g) 0.795 with hl | hl
  · exact shoulder_bound tailNodeCaps_cert hs hn f g hf hg hP ht.le hl hrad
  have hu : tOf (n+1) f g ≤ 0.887 := by
    apply le_of_sq_le_sq _ (by norm_num)
    linarith only [hrad, sq_nonneg ‖(remote n).starProjection (kOf (n+1) f g)‖, Real.pi_lt_d20]
  apply profile_cap hl.le hu
  intro b hb h₁ _
  have hh := profile_bound hb (h := hOf (n+1) f g) (k := kOf (n+1) f g)
    (by rwa [hOf_add_kOf]) (by rwa [hOf_sub_kOf]) h₁ (remote n) (remote_le n) hrad
    (aligned_profile hp hn hP hb)
  rw [hOf_add_kOf, hOf_sub_kOf] at hh
  exact hh

private theorem real_cap (hs : SphereComparison) (hp : ProfileComparison)
    {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    VOf n (7543/10000) 0 f g ≤ 71314123/100000000 := by
  rcases le_or_gt (tOf n f g) 0.746 with ht | ht
  · exact low_amplitude tailNodeCaps_cert hn hf hg (by linarith only [ht])
  obtain ⟨m, rfl⟩ : ∃ m, n=m+1 := ⟨n-1, by omega⟩
  obtain ⟨ζ, hζ, hζ1, hP⟩ := exists_frame_vector (m+1) (Nat.succ_pos m) (hOf (m+1) f g)
  obtain ⟨W, hW⟩ := exists_Cop_eq (Nat.succ_pos m) hζ hζ1
  have hP' : (H10 (m+1)).starProjection (hOf (m+1) (Cop W f) (Cop W g)) =
      (tOf (m+1) (Cop W f) (Cop W g) : ℂ) • zeta0 m := by
    rw [hOf_Cop, P_Cop, hP, map_smul, hW, tOf_Cop]
    rfl
  rw [← VOf_Cop W]
  exact aligned_cap hs hp (by omega) (Cop_unimod W hf) (Cop_unimod W hg) hP'
    (by rwa [tOf_Cop])

/-- The two Gaussian comparisons imply the exact finite-matrix bound. -/
theorem lower_of_comparisons (hs : SphereComparison) (hp : ProfileComparison)
    {K : ℝ} (hK : IsGrothendieckBound K) : 100000000/71314123 ≤ K := by
  have hcap (n : ℕ) (hn : 2 ≤ n) : WitnessCap n (7543/10000) 0 (71314123/100000000) := by
    intro f hf g hg
    obtain ⟨θ, hθ, hw⟩ := exists_phase (inner ℂ f (witness n (7543/10000) 0 g))
    have h := real_cap hs hp hn hf (smul_mem_unimod n hθ hg)
    rwa [VOf, map_smul, inner_smul_right, hw, Complex.ofReal_re] at h
  have hT := transferInputs_of_witnessCap (by norm_num) (by norm_num) 2 hcap
  exact le_trans (by norm_num) (transfer_lower hT hK)

/-- Only the one-coordinate inequality on six complex numbers and the
directional estimate for a single remote cubic remain as hypotheses.
The numerical Gaussian integrals are certified in Lean. -/
theorem lower_of_sectors (hs : SectorComparison) (hv : VariationComparison)
    {K : ℝ} (hK : IsGrothendieckBound K) : 100000000/71314123 ≤ K := by
  have hc := base_of_sectors hs hv
  have hp := prices_of_samples riceSamples_cert
  exact lower_of_comparisons (spheres_of_base hc hp) (profiles_of_base hc hp) hK

/-- The directional comparison for all three profiles, including zero energy. -/
theorem variation_comparison : VariationComparison :=
  variation_of_flow (flow_of_physical physical_identities)

/-- Insert the directional comparison into the two-comparison reduction. -/
theorem lower_of_sector (hs : SectorComparison) {K : ℝ} (hK : IsGrothendieckBound K) :
    100000000/71314123 ≤ K :=
  lower_of_sectors hs variation_comparison hK

/-- Every admissible complex Grothendieck bound dominates the reciprocal
of the scalar cap of the pure cubic witness. -/
theorem lower_unconditional {K : ℝ} (hK : IsGrothendieckBound K) :
    100000000/71314123 ≤ K :=
  lower_of_sector sector_comparison hK

/-- The pure cubic cap before taking scalar suprema or transferring to matrices.
This form can be combined with a degree-five price on the very same pair. -/
theorem cubic_pair_cap {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    VOf n (7543/10000) 0 f g ≤ 71314123/100000000 := by
  have hc := base_of_sectors sector_comparison variation_comparison
  have hp := prices_of_samples riceSamples_cert
  exact real_cap (spheres_of_base hc hp) (profiles_of_base hc hp) hn hf hg

end Grothe.LowerAnalytic.HalfTilt
