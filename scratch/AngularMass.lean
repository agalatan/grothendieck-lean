import AngularReserve
import Grothe.LowerAnalytic.MassRowFrame
import Grothe.LowerAnalytic.FirstChaosProfile

/-!
# Cross-package test of angular clipping on the actual lower-bound witness

Run `bash scripts/check_angular_clipping.sh` after building the imported root
modules and Chaos.AngularClipping in their own packages. Neither package
depends on the other. The angular comparison supplies both a mass bound and
the alternate row-06 estimate used to reach the same finite-matrix endpoint.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory MvPolynomial Grothe.Lower

namespace AngularWitness

open Grothe.LowerAnalytic

/-- Direct application of the all-order comparison to the Wick representative.
The zero polynomial and dimension zero need no normalization. -/
theorem projection_mass {n : ℕ} {q : L2G n} (hq : q ∈ H21 n) :
    Integrable (fun x ↦ phiMass (25/31) (1/2 + 94/1953) ‖q x‖) (stdGaussian (n+n)) ∧
    (∫ x, phiMass (25/31) (1/2 + 94/1953) ‖q x‖ ∂stdGaussian (n+n)) -
      25/31 * ‖q‖ ^ 2 ≤ 1479/10000 := by
  obtain ⟨c, he⟩ := exists_wick_repr n hq
  have him : Chaos3 (imP n c) := Chaos3.finset_sum _ fun _ _ ↦
    ((chaos3_imW n _ _ _).const_mul _).add ((chaos3_reW n _ _ _).const_mul _)
  have heq : ⇑q =ᵐ[stdGaussian (n+n)] fun x ↦
      (⟨eval x (reP n c), eval x (imP n c)⟩ : ℂ) := by
    rw [he]
    exact repr_ae n c
  have hs : (fun x ↦ ‖q x‖ ^ 2) =ᵐ[stdGaussian (n+n)]
      fun x ↦ eval x (reP n c) ^ 2 + eval x (imP n c) ^ 2 := by
    filter_upwards [heq] with x hx
    rw [hx, Complex.sq_norm, Complex.normSq_mk]
    simp [pow_two]
  have hr : (fun x ↦ phiMass (25/31) (1/2 + 94/1953) ‖q x‖) =ᵐ[stdGaussian (n+n)]
      fun x ↦ Chaos.AngularClip.massPotential (25/31) (1/2 + 94/1953)
        (√(eval x (reP n c) ^ 2 + eval x (imP n c) ^ 2)) := by
    filter_upwards [hs] with x hx
    rw [← hx, Real.sqrt_sq (norm_nonneg _)]
    rfl
  have hi := Chaos.AngularClip.mass_integrable (reP n c) (imP n c)
    (by norm_num : (0 : ℝ) < 25/31) (by norm_num : (0 : ℝ) < 1/2 + 94/1953)
  refine ⟨hi.congr hr.symm, ?_⟩
  rw [integral_congr_ae hr, norm_sq_eq_integral q, integral_congr_ae hs]
  exact Chaos.AngularClip.mass_le (by decide : 0 < 3) (third (chaos3_reP n c)) (third him)

/-- The original mass row with its smaller constant and its retained square. -/
theorem mass_row {n : ℕ} {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n))) :
    VhatOf n (191/250) (47/2000) f g ≤
      tOf n f g ^ 2 / 2 + 1/2 + 1479/10000 - 25/31 * ‖QhOf n f g‖ ^ 2 := by
  obtain ⟨hi, hq⟩ := projection_mass (q := QkOf n f g)
    ((H21 n).starProjection_apply_mem (kOf n f g))
  have hk := twice_normSq_QkOf_le n (by norm_num : (0 : ℝ) < 25/31)
    (by norm_num : (0 : ℝ) < 1/2 + 94/1953) hf hg hi
  rw [VhatOf, epsHat, nuHat]
  linarith only [normSq_kOf_le n hf hg, hk, hq, sq_nonneg ‖PkOf n f g‖]

/-- The angular estimate alone pays for the actual scalar payoff through
amplitude 0.342, without any node caps. -/
theorem small_amplitude {n : ℕ} {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n))) (ht : tOf n f g ≤ 342/1000) :
    let w : ℝ := FirstChaos.weight
    VOf n ((1-w)*(191/250)) ((1-w)*(47/2000)) f g ≤ (FirstChaos.cap : ℝ) := by
  dsimp only
  rw [FirstChaosProfile.payoff_split, VOf_eq_hat n _ (by norm_num) hf hg]
  have ht' := pow_le_pow_left₀ (show 0 ≤ tOf n f g from norm_nonneg _) ht 2
  norm_num [FirstChaos.weight, FirstChaos.cap]
  linarith only [ht', mass_row hf hg, sq_nonneg ‖PkOf n f g‖, sq_nonneg ‖QhOf n f g‖]

set_option maxHeartbeats 2000000 in
/-- The angular estimate by itself supplies the entire extra law reserve.
All Gaussian scales are covered, without the row-06 chord repricing. -/
theorem angular_reserve : FirstChaosProfile.Reserve := by
  refine ⟨130828/100000, 10934/10000, ?_, by decide +kernel,
    by decide +kernel, by decide +kernel⟩
  intro d F G x σ Ψ hF hG hM _ hσ _ hc hi
  push_cast
  exact clipped_law (Ψ := fun s ↦ Ψ s-capPad) hF hG hM hσ hc hi

/-- This uses exactly the two inputs supplied by the root entry point. -/
theorem angular_endpoint (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hne : ∃ K, Grothe.Statement.IsBound K) :
    (140205530623 / 100000000000 : ℝ) < Grothe.Statement.complexGrothendieckConstant := by
  refine lt_of_lt_of_le ?_ (Grothe.Statement.firstChaosEndpoint_of_reserve angular_reserve hcaps hne)
  simpa only [Rat.cast_div, Rat.cast_ofNat] using
    (Rat.cast_lt (K := ℝ)).mpr FirstChaos.rounded_lt

#print axioms angular_reserve
#print axioms angular_endpoint
#print axioms projection_mass
#print axioms mass_row
#print axioms small_amplitude

end AngularWitness
