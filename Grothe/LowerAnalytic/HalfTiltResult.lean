import Grothe.LowerAnalytic.CapNodes
import Grothe.LowerAnalytic.HalfTiltCertified
import Grothe.LowerAnalytic.HalfTiltCore
import Grothe.LowerAnalytic.HalfTiltEnd
import Grothe.LowerAnalytic.HalfTiltPhysical
import Grothe.LowerAnalytic.HalfTiltPolarized
import Grothe.LowerAnalytic.HalfTiltRetune
import Grothe.LowerAnalytic.HalfTiltSectorCertified
import Grothe.LowerAnalytic.HalfTiltSectors
import Grothe.LowerAnalytic.HalfTiltSliceResult

/-!
# The pure cubic lower bound

The two outer intervals use only the existing certificate. The interior
uses the same remote projection in both ranges. The two modulus comparisons
are statements on cubics independent of the original unimodular pair.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

/-- On the two outer intervals the pure witness bound is unconditional. -/
theorem exterior_bound {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 0.75881 ∨ 0.88175 ≤ tOf n f g) :
    VOf n (7519/10000) 0 f g ≤ 713165/1000000 := by
  rcases ht with hl | hu
  · exact low_amplitude tailNodeCaps_cert hn hf hg (by linarith only [hl])
  · exact high_amplitude tailNodeCaps_cert hn hf hg hu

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

private theorem interior (hs : SphereComparison) (hp : ProfileComparison)
    {n : ℕ} (hn : 0 < n) {f g : L2G (n+1)}
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1)))) (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (ht : 0.75881 < tOf (n+1) f g ∧ tOf (n+1) f g < 0.88175) :
    VOf (n+1) (7519/10000) 0 f g ≤ 713165/1000000 := by
  have hrad := remote_radius hf hg hP
  rcases le_or_gt (tOf (n+1) f g) 0.7963 with hl | hl
  · exact shoulder_bound tailNodeCaps_cert hs hn f g hf hg hP ht.1.le hl hrad
  apply profile_cap hl.le (by linarith only [ht.2])
  intro b hb h₁ _
  have hh := profile_bound hb (h := hOf (n+1) f g) (k := kOf (n+1) f g)
    (by rwa [hOf_add_kOf]) (by rwa [hOf_sub_kOf]) h₁ (remote n) (remote_le n) hrad
    (aligned_profile hp hn hP hb)
  rw [hOf_add_kOf, hOf_sub_kOf] at hh
  exact hh

private theorem real_cap (hs : SphereComparison) (hp : ProfileComparison)
    {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    VOf n (7519/10000) 0 f g ≤ 713165/1000000 := by
  by_cases ht : tOf n f g ≤ 0.75881 ∨ 0.88175 ≤ tOf n f g
  · exact exterior_bound hn hf hg ht
  push Not at ht
  obtain ⟨m, rfl⟩ : ∃ m, n=m+1 := ⟨n-1, by omega⟩
  obtain ⟨ζ, hζ, hζ1, hP⟩ := exists_frame_vector (m+1) (Nat.succ_pos m) (hOf (m+1) f g)
  obtain ⟨W, hW⟩ := exists_Cop_eq (Nat.succ_pos m) hζ hζ1
  have hP' : (H10 (m+1)).starProjection (hOf (m+1) (Cop W f) (Cop W g)) =
      (tOf (m+1) (Cop W f) (Cop W g) : ℂ) • zeta0 m := by
    rw [hOf_Cop, P_Cop, hP, map_smul, hW, tOf_Cop]
    rfl
  rw [← VOf_Cop W]
  exact interior hs hp (by omega) (Cop_unimod W hf) (Cop_unimod W hg) hP'
    (by rwa [tOf_Cop])

/-- The two remaining interior comparisons imply the exact finite-matrix bound. -/
theorem lower_of_comparisons (hs : SphereComparison) (hp : ProfileComparison)
    {K : ℝ} (hK : IsGrothendieckBound K) : 200000/142633 ≤ K := by
  have hcap (n : ℕ) (hn : 2 ≤ n) : WitnessCap n (7519/10000) 0 (713165/1000000) := by
    intro f hf g hg
    obtain ⟨θ, hθ, hw⟩ := exists_phase (inner ℂ f (witness n (7519/10000) 0 g))
    have h := real_cap hs hp hn hf (smul_mem_unimod n hθ hg)
    rwa [VOf, map_smul, inner_smul_right, hw, Complex.ofReal_re] at h
  have hT := transferInputs_of_witnessCap (by norm_num) (by norm_num) 2 hcap
  exact le_trans (by norm_num) (transfer_lower hT hK)

/-- Only the one-coordinate inequality on six complex numbers and the
directional estimate for a single remote cubic remain as hypotheses.
The numerical Gaussian integrals are certified in Lean. -/
theorem lower_of_sectors (hs : SectorComparison) (hv : VariationComparison)
    {K : ℝ} (hK : IsGrothendieckBound K) : 200000/142633 ≤ K := by
  have hc := base_of_sectors hs hv
  have hp := prices_of_samples riceSamples_cert
  exact lower_of_comparisons (spheres_of_base hc hp) (profiles_of_base hc hp) hK

/-- It suffices to supply the bounded family of scalar and quadratic
enclosures and the directional estimate for a remote cubic. -/
theorem lower_of_ellipse (hs : EllipseComparison) (hv : VariationComparison)
    {K : ℝ} (hK : IsGrothendieckBound K) : 200000/142633 ≤ K :=
  lower_of_sectors (sector_of_prices hs) hv hK

/-- The polarized integral identities and scalar kernel enclosures suffice
for the directional inequality for every profile, including zero energy. -/
theorem lower_of_flow (hs : SectorComparison) (hf : FlowInputs)
    {K : ℝ} (hK : IsGrothendieckBound K) : 200000/142633 ≤ K :=
  lower_of_sectors hs (variation_of_flow hf) hK

/-- The scalar estimates hold for the concrete kernels. Only the sector
inequality and the physical Gaussian identities are used here. -/
theorem lower_of_physical (hs : SectorComparison) (he : PhysicalIdentities)
    {K : ℝ} (hK : IsGrothendieckBound K) : 200000/142633 ≤ K :=
  lower_of_flow hs (flow_of_physical he) hK

/-- The directional comparison for all three profiles, including zero energy. -/
theorem variation_comparison : VariationComparison :=
  variation_of_flow (flow_of_physical physical_identities)

/-- Insert the directional comparison into the two-comparison reduction. -/
theorem lower_of_sector (hs : SectorComparison) {K : ℝ} (hK : IsGrothendieckBound K) :
    200000/142633 ≤ K :=
  lower_of_sectors hs variation_comparison hK

/-- Every admissible complex Grothendieck bound dominates the reciprocal
of the scalar cap of the pure cubic witness. -/
theorem lower_unconditional {K : ℝ} (hK : IsGrothendieckBound K) :
    200000/142633 ≤ K :=
  lower_of_sector sector_comparison hK

end Grothe.LowerAnalytic.HalfTilt
