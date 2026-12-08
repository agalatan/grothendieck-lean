import ClipRowSix
import Chaos.AngularClipping
import Grothe.Lower.Law
import Grothe.LowerAnalytic.RadialParts

/-!
# Apply angular clipping to the projected cubic in row 06

The law of the radius is arbitrary apart from the chaos assumptions and
the normalization. The price below needs no particular Stein cuts.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory MvPolynomial Grothe.Lower Grothe.LowerAnalytic
open Chaos.AngularClip

namespace AngularWitness

theorem third {n : ℕ} {P : MvPolynomial (Fin n) ℝ} (h : Chaos3 P) :
    Chaos.IsRealChaos 3 P := by
  apply Chaos.isRealChaos_iff_ornsteinUhlenbeck.mpr
  simpa only [ouL_apply, Chaos.ornsteinUhlenbeck, Nat.cast_ofNat] using h.eig

private lemma rewrite_clip {u σ : ℝ} (hu : 0 ≤ u) :
    1306662/1000000 + (113162/100000) * (σ * √u)^2 -
        11843/100000 * max (σ * √u - 22446/100000) 0 ^ 2 =
      1306662/1000000 + ((113162/100000 - 11843/100000) * σ^2)*u +
        (11843/100000 * (22446/100000)^2) * clip (σ / (22446/100000) * √u) := by
  have he : σ / (22446/100000) * √u - 1 = (100000 / 22446) * (σ * √u - 22446/100000) := by
    ring
  unfold clip
  rw [he, ← mul_zero (100000/22446 : ℝ),
    ← mul_max_of_nonneg _ _ (by norm_num : (0:ℝ) ≤ 100000/22446), mul_zero]
  linear_combination (113162/100000 - 11843/100000) * σ^2 * Real.sq_sqrt hu

set_option maxHeartbeats 800000 in
/-- The angular estimate applies to every radius scale, including zero. -/
theorem clipped_law {d : ℕ} {F G : MvPolynomial (Fin d) ℝ} {x σ : ℝ} {Ψ : ℝ → ℝ}
    (hF : Chaos3 F) (hG : Chaos3 G)
    (hM : Moments (stdGaussian d) (fun y ↦ eval y (radU F G)) x) (hσ : 0 ≤ σ)
    (hc : CapsHold Ψ row06.nodeList row06.smax)
    (hi : Integrable (fun y ↦ Ψ (σ * √(eval y (radU F G)))) (stdGaussian d)) :
    (∫ y, Ψ (σ * √(eval y (radU F G))) ∂stdGaussian d) ≤ 130828/100000 + (10934/10000)*σ^2 := by
  let k := σ / (22446/100000)
  let U := fun y ↦ eval y (radU F G)
  have he (y) : eval y F ^ 2 + eval y G ^ 2 = U y := by simp only [U, eval_radU, sq]
  have hb := radial_clip_scaled_le (by decide : 0 < 3) (third hF) (third hG)
    (show 0 ≤ k by unfold k; positivity)
  have hi' := radial_clip_scaled_integrable F G k
  simp_rw [he] at hb hi'
  let W := fun y ↦ clip (k * √(U y))
  change Integrable W (stdGaussian d) at hi'
  change (∫ y, W y ∂stdGaussian d) ≤ 67727/100000 * k^2 *
    (∫ y, U y ∂stdGaussian d) + 26983/100000 at hb
  have h1 : (∫ y, U y ∂stdGaussian d) = 1 := hM.m1
  rw [h1] at hb
  let a : ℝ := 1306662/1000000
  let b : ℝ := (113162/100000 - 11843/100000) * σ^2
  let c : ℝ := 11843/100000 * (22446/100000)^2
  have hi₂ : Integrable (fun y ↦ a + b*U y) (stdGaussian d) :=
    (integrable_const a).add (hM.i1.const_mul _)
  calc
    _ ≤ ∫ y, (a + b*U y + c*W y) ∂stdGaussian d := by
      apply integral_mono hi (hi₂.add (hi'.const_mul c))
      intro y
      exact (SparseOuter.cap6_clip hc (mul_nonneg hσ (Real.sqrt_nonneg _))).trans_eq
        (rewrite_clip (hM.nonneg y))
    _ ≤ _ := by
      rw [integral_add hi₂ (hi'.const_mul c), integral_add (integrable_const a) (hM.i1.const_mul b),
        integral_const, probReal_univ, one_smul, integral_const_mul, integral_const_mul, h1]
      dsimp only [a,b,c,k] at hb ⊢
      linarith only [hb, sq_nonneg σ]

#print axioms clipped_law

end AngularWitness
