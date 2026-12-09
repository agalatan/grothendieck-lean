import Grothe.LowerAnalytic.HalfTiltHolomorphicRealStein

/-!
# The scalar deficit identity

The potential has second derivative −2c h(c²x²) and h′ = −density/π.
The second insertion with the profile dilated by −c yields the deficit
on exactly the same measure and physical argument as the response.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory MvPolynomial Filter Real

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

namespace Profile

variable (p : Profile)

private theorem potential_mean {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {Y : Ω → ℝ} (hi : Integrable (fun x ↦ p.R (Y x)) μ)
    (hs : Integrable (fun x ↦ Y x^2) μ) (hn : (∫ x, Y x^2 ∂μ) = 1)
    (Φ D : ℝ → ℝ) (h₀ : D 0 = 0)
    (h₁ : ∀ y, HasDerivAt Φ (D y) y) (h₂ : ∀ y, HasDerivAt D (2*p.h (y^2)) y) :
    (∫ x, Φ (Y x) ∂μ) = (∫ x, p.R (Y x) ∂μ) + smooth p.h 0 + (Φ 0 - p.R 0) := by
  rw [show (fun x ↦ Φ (Y x)) = fun x ↦ p.R (Y x) + smooth p.h 0 * (Y x)^2 + (Φ 0 - p.R 0)
    from funext fun x ↦ p.R_potential Φ D h₀ h₁ h₂ (Y x)]
  rw [integral_add (hi.fun_add (hs.const_mul _)) (integrable_const _),
    integral_add hi (hs.const_mul _), integral_const_mul, hn, mul_one,
    integral_const, probReal_univ, one_smul]

set_option maxHeartbeats 600000 in
theorem potential_gap {n : ℕ} (F : MvPolynomial (Fin n) ℝ)
    (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1) (Φ D : ℝ → ℝ) (h₀ : D 0 = 0)
    (h₁ : ∀ y, HasDerivAt Φ (D y) y) (h₂ : ∀ y, HasDerivAt D (2*p.h (y^2)) y) :
    (∫ x, Φ (eval x F) ∂stdGaussian n) - (∫ x, Φ x ∂gaussianReal 0 1) =
      ∫ x, p.R (eval x F) ∂stdGaussian n := by
  have hb : Integrable (fun x ↦ p.primitive.boundary (eval x F)) (stdGaussian n) := by
    simpa only [map_one, one_mul] using p.B_int 1 F
  have hi : Integrable (fun x ↦ p.R (eval x F)) (stdGaussian n) := (p.J_int F F).sub hb
  have hs : Integrable (fun x ↦ eval x F ^ 2) (stdGaussian n) := by
    exact (integrable_eval (F^2)).congr (Eventually.of_forall fun x ↦ map_pow (eval x) F 2)
  obtain ⟨hg, he⟩ := p.normal_stein
  rw [p.potential_mean (Y := fun x ↦ eval x F) hi hs hn Φ D h₀ h₁ h₂,
    p.potential_mean (Y := fun x ↦ x) hg (integrable_pow_gaussian 2)
      integral_sq_gaussianReal Φ D h₀ h₁ h₂, he]
  ring

end Profile

set_option maxHeartbeats 600000 in
theorem deficit_identity {n : ℕ} (F : MvPolynomial (Fin n) ℝ)
    (hF : ouL F = -(3 * F)) (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)
    (p : Profile) (c : ℝ) (Φ D density : ℝ → ℝ) (h₀ : D 0 = 0)
    (h₁ : ∀ y, HasDerivAt Φ (D y) y)
    (h₂ : ∀ y, HasDerivAt D (-2*c*p.h (c^2*y^2)) y)
    (hd : ∀ v, 0 ≤ v → p.d v = -density v / π) :
    let f := reference F hF
    Integrable (density ∘ f.argument c) f.sigma ∧
    π*c*((∫ x, Φ (eval x F) ∂stdGaussian n) - ∫ x, Φ x ∂gaussianReal 0 1) =
      c^4 / 3 * ∫ z, density (f.argument c z) ∂f.sigma := by
  let f := reference F hF
  let a := p.dilate (-c)
  have he (z : Stage (n+1) × ℝ) : p.d (f.argument c z) = -density (f.argument c z) / π :=
    hd _ (by unfold Flow.argument; positivity)
  have hi : Integrable (fun z ↦ p.d (f.argument c z)) f.sigma :=
    (integrable_const p.bound).mono'
      (p.cont_d.measurable.comp (f.measurable_argument c)).aestronglyMeasurable
      (Eventually.of_forall fun z ↦ by rw [Real.norm_eq_abs]; exact p.b₁ _)
  have hj : Integrable (density ∘ f.argument c) f.sigma := by
    refine (hi.const_mul (-π)).congr (Eventually.of_forall fun z ↦ ?_)
    dsimp only [Function.comp_apply]
    rw [he]
    field_simp
  refine ⟨hj, ?_⟩
  have hh (y : ℝ) : HasDerivAt D (2*a.h (y^2)) y := by
    refine (h₂ y).congr_deriv ?_
    simp only [a, Profile.dilate, neg_sq]
    ring
  have hk : (fun z : Stage (n+1) × ℝ ↦ a.d (‖f.stageP z.1‖^2 + z.2^2)) =
      fun z ↦ c^3/π * density (f.argument c z) := by
    funext z
    simp only [a, Profile.dilate, neg_sq]
    change (-c)^3*p.d (f.argument c z) = _
    rw [he]
    ring
  have hk' : Integrable (fun z ↦ a.d (‖f.stageP z.1‖^2 + z.2^2)) f.sigma := by
    rw [hk]
    exact hj.const_mul _
  have hs := gradient_test F hF a.primitive a.primitive_bounded (k := a.d)
    hk' (fun s _ ↦ a.primitive_kernel s)
  rw [a.chaos_stein F hF, hk, integral_const_mul] at hs
  rw [a.potential_gap F hn Φ D h₀ h₁ hh]
  have hπ := Real.pi_ne_zero
  field_simp at hs
  linear_combination (c/3) * hs

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
