import Grothe.LowerAnalytic.HalfTiltPolarized
import Grothe.LowerAnalytic.HalfTiltProjectionDeficit
import Grothe.LowerAnalytic.HalfTiltProjectionPolynomial
import Grothe.LowerAnalytic.HalfTiltHolomorphicDeficit
import Grothe.LowerAnalytic.HalfTiltHolomorphicExtended
import Grothe.LowerAnalytic.HalfTiltHolomorphicTail

/-!
# Physical identities on the common polarized flow

The two real directions and the deficit use one cubic representative, one flow
and one gradient-square measure. No independence of the directions is required.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory MvPolynomial Real Grothe.Lower Holomorphic

variable {n : ℕ} {q : L2G n} {c : ℝ}

noncomputable def projectionPotential (a : TiltRow) (c x : ℝ) : ℝ :=
  -(∫ z, |(Lf a.l a.β z).re / c + x| ∂gaussC)

private theorem projected_gap (a : TiltRow) (hq : q ∈ H21 n) (hc : 0 < c)
    (hu : ‖q‖^2 = 2*c^2) {F : MvPolynomial (Fin (n+n)) ℝ}
    (he : (fun x ↦ (q x).re / c) =ᵐ[stdGaussian (n+n)] fun x ↦ eval x F) :
    deficit a q = π*c * ((∫ x, projectionPotential a c (eval x F) ∂stdGaussian (n+n)) -
      ∫ x, projectionPotential a c x ∂gaussianReal 0 1) := by
  have hh : (fun x ↦ projectionPotential a c (eval x F)) =ᵐ[stdGaussian (n+n)]
      fun x ↦ projectionPotential a c ((q x).re / c) :=
    he.mono fun _ hx ↦ congrArg (projectionPotential a c) hx.symm
  rw [deficit_projection a hq hc hu, integral_congr_ae hh]
  unfold projectionPotential
  rw [integral_neg, integral_neg]
  ring

private theorem projected_direction (F : MvPolynomial (Fin (n+n)) ℝ)
    (hF : ouL F = -(3 * F)) (hn : (∫ x, eval x F ^ 2 ∂stdGaussian (n+n)) = 1)
    (hc : 0 < c) (he : (fun x ↦ (q x).re / c) =ᵐ[stdGaussian (n+n)] fun x ↦ eval x F)
    (x : L2G n) (hx : ∃ α : Fin (n+n) → ℝ, ∑ i, α i ^ 2 = 1 ∧
      ∀ᵐ y ∂stdGaussian (n+n), (x y).re = ‖x‖ / √2 * eval y (form α))
    (p : Profile) (U : ℝ → ℝ) (k : ℝ → ℝ → ℝ)
    (hs : ∀ s, U s = -2*s*p.h (s^2))
    (hk : ∀ s, 0 ≤ s → k s (2*c^2) = p.physical s (2*c^2)) :
    let r := Holomorphic.reference F hF
    ∃ d : Direction (probeBudget (2*c^2)) (noisyLaw (n+n+1)) c (r.stageA ∘ Prod.fst)
      (r.stageP ∘ Prod.fst) (r.argument c) (fun z ↦ k (r.argument c z) (2*c^2)),
      (∫ y, (x y).re * U (q y).re ∂stdGaussian (n+n)) = ‖x‖ / √2 * (c^2 * d.response) := by
  obtain ⟨α, ha, hx'⟩ := hx
  have hd := response_direction F hF hn α ha p c (probeBudget (2*c^2)) k hk
  dsimp only at hd
  rw [noise_argument] at hd
  obtain ⟨d,hd⟩ := hd
  refine ⟨d, ?_⟩
  rw [← hd, ← integral_const_mul]
  refine integral_congr_ae ?_
  filter_upwards [he, hx'] with y hy hy'
  have hq' : (q y).re = c * eval y F := (div_eq_iff hc.ne').mp hy |>.trans (mul_comm _ _)
  rw [hy', hs, hq', mul_pow]
  ring

/-- Identify the physical probe data using only the sign formulas, the kernel
formulas on the nonnegative axis and the derivatives of the visible potential. -/
theorem polarized_of_projections (a : TiltRow) (hn : 0 < n) (hq : q ∈ H21 n) (hc : 0 < c)
    (hu : ‖q‖^2 = 2*c^2) (k l : ℝ → ℝ → ℝ) (density : ℝ → ℝ)
    (p₁ p₂ p₀ : Profile) (D : ℝ → ℝ)
    (hs₁ : ∀ s, projectionOne a s = -2*s*p₁.h (s^2))
    (hs₂ : ∀ s, projectionTwo a s = -2*s*p₂.h (s^2))
    (hk : ∀ v, 0 ≤ v → k v (2*c^2) = p₁.physical v (2*c^2))
    (hl : ∀ v, 0 ≤ v → l v (2*c^2) = p₂.physical v (2*c^2))
    (h₀ : D 0 = 0) (h₁ : ∀ y, HasDerivAt (projectionPotential a c) (D y) y)
    (h₂ : ∀ y, HasDerivAt D (-2*c*p₀.h (c^2*y^2)) y)
    (hd : ∀ v, 0 ≤ v → p₀.d v = -density v / π) :
    Polarized a k l density q c := by
  obtain ⟨F, hF, hs, he⟩ := projection_cubic hn hq hc hu
  let r := Holomorphic.reference F hF
  obtain ⟨hi, hgap⟩ := deficit_identity F hF hs p₀ c (projectionPotential a c) D density
    h₀ h₁ h₂ hd
  refine ⟨Stage (n+n+1), inferInstance, stageLaw _, r.mass, r.stageA, r.stageP, inferInstance,
    r.controlled_A.meas, r.controlled_P.meas, rfl, ?_⟩
  dsimp only [r]
  rw [noise_argument]
  refine ⟨hi, r.integrable_argument c, tail_identity F hF hs hn hq he,
    fun _ ↦ r.extended_integrable c p₁ p₂ k l hk hl,
    (projected_gap a hq hc hu he).trans hgap, ?_⟩
  intro x hx y hy
  obtain ⟨d₁, h₁'⟩ := projected_direction F hF hs hc he x (projection_linear hn hx)
    p₁ (projectionOne a) k hs₁ hk
  obtain ⟨d₂, h₂'⟩ := projected_direction F hF hs hc he y (projection_conjugate hn hy)
    p₂ (projectionTwo a) l hs₂ hl
  refine ⟨d₁, d₂, ?_⟩
  rw [response_projection a hq hx hy, h₁', h₂']
  change π / 2 * (‖x‖ / √2 * (c^2 * d₁.response) + ‖y‖ / √2 * (c^2 * d₂.response)) =
    π * c^2 / (2 * √2) * (‖x‖ * d₁.response + ‖y‖ * d₂.response)
  ring

end Grothe.LowerAnalytic.HalfTilt
