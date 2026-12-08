import Grothe.LowerAnalytic.CapNodes
import Grothe.LowerAnalytic.HalfTiltEnd
import Grothe.LowerAnalytic.HalfTiltMiddle
import Grothe.LowerAnalytic.HalfTiltProfiles
import Grothe.LowerAnalytic.HalfTiltRetune

/-!
# Reduction to the two interior Gaussian comparisons

The two outer intervals use only the existing certificate. The shoulder
requires two supporting planes and a weighted Gram estimate. Above it the
remaining input is a bound for expected moduli on bounded cubic tests.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- On the two outer intervals the pure witness bound is unconditional. -/
theorem exterior_bound {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 0.75881 ∨ 0.88175 ≤ tOf n f g) :
    VOf n (7519/10000) 0 f g ≤ 713165/1000000 := by
  rcases ht with hl | hu
  · exact low_amplitude tailNodeCaps_cert hn hf hg (by linarith only [hl])
  · exact high_amplitude tailNodeCaps_cert hn hf hg hu

/-- Two old supporting planes share the same visible cubic. The Gram estimate
uses the energy x in the remote coordinates. -/
def ShoulderComparison : Prop :=
  ∀ (n : ℕ), 2 ≤ n → ∀ f g : L2G n,
    f ∈ Unimod (stdGaussian (n+n)) → g ∈ Unimod (stdGaussian (n+n)) →
    0.75881 < tOf n f g → tOf n f g ≤ 0.7963 →
    ∃ z x : ℝ, z^2 ≤ 2 * ‖QhOf n f g‖ ^ 2 ∧ x + tOf n f g ^ 2 ≤ Real.pi/4 ∧
      ArchivedPlanes (tOf n f g) (‖PkOf n f g‖ ^ 2) (‖QkOf n f g‖ ^ 2) z ∧
      RemoteGram (tOf n f g) (‖QkOf n f g‖ ^ 2) x

/-- The expected-modulus input for the clipped and dilated profiles. -/
def ProfileComparison : Prop :=
  ∀ (n : ℕ), 2 ≤ n → ∀ f g : L2G n,
    f ∈ Unimod (stdGaussian (n+n)) → g ∈ Unimod (stdGaussian (n+n)) →
    0.7963 < tOf n f g → tOf n f g < 0.88175 →
    ∃ (R : Submodule ℂ (L2G n)) (_ : R.HasOrthogonalProjection), R ≤ H21 n ∧
      ‖R.starProjection (kOf n f g)‖ ^ 2 + tOf n f g ^ 2 ≤ Real.pi/4 ∧
      ∀ b ∈ bands.drop 12, (b.lo : ℝ) ≤ tOf n f g → tOf n f g ≤ b.hi →
        ModulusEstimate b (hOf n f g) R

private theorem real_cap (hs : ShoulderComparison) (hp : ProfileComparison)
    {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    VOf n (7519/10000) 0 f g ≤ 713165/1000000 := by
  by_cases ht : tOf n f g ≤ 0.75881 ∨ 0.88175 ≤ tOf n f g
  · exact exterior_bound hn hf hg ht
  push Not at ht
  rcases le_or_gt (tOf n f g) 0.7963 with hl | hl
  · obtain ⟨z, x, hz, hx, hr, hg'⟩ := hs n hn f g hf hg ht.1 hl
    rw [VOf_zero]
    linarith only [middle_bound ht.1.le hl hz hx hr hg']
  obtain ⟨R, hR, hle, hrad, hm⟩ := hp n hn f g hf hg hl ht.2
  apply profile_cap hl.le (by linarith only [ht.2])
  intro b hb h₁ h₂
  have hh := profile_bound hb (h := hOf n f g) (k := kOf n f g)
    (by rwa [hOf_add_kOf]) (by rwa [hOf_sub_kOf]) h₁ R hle hrad (hm b hb h₁ h₂)
  rw [hOf_add_kOf, hOf_sub_kOf] at hh
  exact hh

/-- The two remaining interior comparisons imply the exact finite-matrix bound. -/
theorem lower_of_comparisons (hs : ShoulderComparison) (hp : ProfileComparison)
    {K : ℝ} (hK : IsGrothendieckBound K) : 200000/142633 ≤ K := by
  have hcap (n : ℕ) (hn : 2 ≤ n) : WitnessCap n (7519/10000) 0 (713165/1000000) := by
    intro f hf g hg
    obtain ⟨θ, hθ, hw⟩ := exists_phase (inner ℂ f (witness n (7519/10000) 0 g))
    have h := real_cap hs hp hn hf (smul_mem_unimod n hθ hg)
    rwa [VOf, map_smul, inner_smul_right, hw, Complex.ofReal_re] at h
  have hT := transferInputs_of_witnessCap (by norm_num) (by norm_num) 2 hcap
  exact le_trans (by norm_num) (transfer_lower hT hK)

end Grothe.LowerAnalytic.HalfTilt
