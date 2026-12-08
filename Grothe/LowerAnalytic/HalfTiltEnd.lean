import Grothe.LowerAnalytic.HalfTiltHigh
import Grothe.LowerAnalytic.FirstChaosProfile

/-!
# Removing the identity tail at large amplitudes

The clipped first-chaos test and the existing certified identity-tail witness
give the pure witness its full upper endpoint interval.
Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower

namespace Grothe.LowerAnalytic.HalfTilt

/-- The full energy of the half-difference decays as the visible amplitude
approaches the sharp Gaussian radius. -/
theorem k_energy_clip {n : ℕ} (hn : 0 < n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    ‖kOf n f g‖ ^ 2 ≤ 33/5 * (√π/2 - tOf n f g) + 50/3267 := by
  obtain ⟨ζ, hζ, hζ1, hP⟩ := exists_frame_vector n hn (hOf n f g)
  obtain ⟨W, hW⟩ := exists_Cop_eq hn hζ hζ1
  have hc : Cop W ζ ∈ H10 n := Cop_H10 W hζ
  obtain ⟨c, hc'⟩ := (Submodule.mem_span_range_iff_exists_fun ℂ).1 hc
  have hm : ∫ x, ‖Cop W ζ x‖ ∂(stdGaussian (n+n)) = √π/2 := by
    rw [← hc', integral_norm_linL, hc', LinearIsometry.norm_map, hζ1, mul_one]
  have hr : (inner ℂ (Cop W ζ) (Cop W (hOf n f g))).re = tOf n f g := by
    have hh : inner ℂ ζ (hOf n f g) =
        inner ℂ ζ ((H10 n).starProjection (hOf n f g)) := by
      rw [← Submodule.inner_starProjection_left_eq_right,
        Submodule.starProjection_eq_self_iff.2 hζ]
    rw [LinearIsometry.inner_map_map, hh, hP, inner_smul_right,
      inner_self_eq_norm_sq_to_K, hζ1]
    simp [tOf]
  have he := energy_clip (Cop W ζ) (Cop W (hOf n f g))
    (by rw [hW]; exact coordinate_law _) hm
    (by rw [← hOf_Cop]; exact norm_hOf_le n (Cop_unimod W hf) (Cop_unimod W hg))
  rw [LinearIsometry.norm_map, hr] at he
  linarith only [he, normSq_hOf_add_normSq_kOf n hf hg]

/-- At the high end of the range the existing node caps suffice for the
pure cubic witness with coefficient `7519/10000`. -/
theorem high_amplitude (hcaps : TailNodeCaps (nuHat (47/2000)))
    {n : ℕ} (hn : 2 ≤ n) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : 0.88175 ≤ tOf n f g) :
    VOf n (7519/10000) 0 f g ≤ 713165/1000000 := by
  have h := FirstChaosProfile.phase_budget hcaps hn hf hg
  have hsum : ‖hOf n f g‖ ^ 2 = 1 - ‖kOf n f g‖ ^ 2 := by
    linarith only [normSq_hOf_add_normSq_kOf n hf hg]
  dsimp only [FirstChaos.weight, FirstChaos.cap] at h
  rw [VOf_eq, hsum] at h
  push_cast at h
  rw [VOf_zero]
  exact high_of_energy (sq_nonneg _) ht (tOf_le n hf hg)
    (k_energy_clip (by omega) hf hg) h

end Grothe.LowerAnalytic.HalfTilt
