import Grothe.LowerAnalytic.HalfTiltSectors

/-!
# The variation comparison at zero remote energy

Reflection of the visible Gaussian negates the reference field and
fixes the two even perturbations. At zero translation the first
variation therefore vanishes separately on every fibre.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

theorem variation_zero (a : TiltRow) (u v : ℂ) : variation a 0 u v = 0 := by
  let f (z : ℂ) := hre (Lf a.l a.β z)
    (u * fibreB 1 z + v * fibreB 2 z + (u + ((a.ρ : ℝ) : ℂ) * conj v) / 2) / ‖Lf a.l a.β z‖
  have he (z : ℂ) : f (-1 * z) = -f z := by
    have hL : Lf a.l a.β (-z) = -Lf a.l a.β z := by simp [Lf]
    have h₁ : fibreB 1 (-z) = fibreB 1 z := by simp [fibreB, fB1]
    have h₂ : fibreB 2 (-z) = fibreB 2 z := by simp [fibreB, fB2]
    unfold f
    rw [neg_one_mul, hL, h₁, h₂, norm_neg, hre, hre, map_neg, neg_mul, Complex.neg_re, neg_div]
  have h := integral_rot_gaussC (-1) (by simp) f
  simp_rw [he, integral_neg] at h
  simp only [variation, add_zero]
  change (∫ z, f z ∂gaussC) = 0
  linarith only [h]

theorem response_zero {n : ℕ} (a : TiltRow) (u v : L2G n) : response a 0 u v = 0 := by
  unfold response
  refine integral_eq_zero_of_ae ?_
  filter_upwards [Lp.coeFn_zero ℂ 2 (stdGaussian (n+n))] with x hx
  simp only [hx, Pi.zero_apply, variation_zero]

theorem deficit_zero {n : ℕ} (a : TiltRow) : deficit a (0 : L2G n) = 0 := by
  have he : (fun x ↦ reference a ((0 : L2G n) x)) =ᵐ[stdGaussian (n+n)]
      fun _ ↦ reference a 0 := by
    filter_upwards [Lp.coeFn_zero ℂ 2 (stdGaussian (n+n))] with x hx
    rw [hx, Pi.zero_apply]
  rw [deficit, integral_congr_ae he, integral_const, probReal_univ, one_smul]
  simp [reference, rice]

end Grothe.LowerAnalytic.HalfTilt
