import Grothe.LowerAnalytic.HalfTiltHingeIntegral
import Grothe.LowerAnalytic.HalfTiltNormal
import Grothe.LowerAnalytic.HalfTiltProjected

/-!
# The two polynomial tests of the cubic interpolation measure

The interpolation identity with tests 1 and s specifies the mass and
the first moment by the difference of two squared positive parts. Their
integrals are the fourth and sixth moments of the real projection, divided
by 6 and 30. Circularity recovers the corresponding radial moments, so
the existing fourth- and sixth-moment theorems apply to the actual cubic.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Set Grothe.Lower

variable {Ω : Type*} [MeasurableSpace Ω] {σ : Measure Ω} {n : ℕ}

/-- The degree-three measure identity restricted to the test functions
1 and s. The argument v has already been rescaled by c². -/
def TailIdentity (σ : Measure Ω) (v : Ω → ℝ) (q : L2G n) (c : ℝ) : Prop :=
  ∀ k : ℕ, k ≤ 1 →
    (∫ y, v y ^ k ∂σ) = 3 * (c^2)^k * ∫ z in Ioi (0 : ℝ), z^k *
      (hingeProfile (stdGaussian (n+n)) (fun x => (q x).re / c) z -
        hingeProfile (gaussianReal 0 1) id z)

/-- The only remaining measure input is the two-test interpolation identity.
In particular the bound remains valid when the measure has zero mass. -/
theorem TailIdentity.moments {q : L2G n} {v : Ω → ℝ} {c : ℝ}
    (h : TailIdentity σ v q c) (hn : 0 < n) (hq : q ∈ H21 n)
    (hc : 0 < c) (hu : ‖q‖^2 = 2*c^2) :
    ∃ m₄ m₆ : ℝ, 2 ≤ m₄ ∧ m₄ ≤ 44 ∧
      m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2) ∧
      σ.real univ = 3 * (3 * (m₄ - 2) / 2) / 6 ∧
      (∫ y, v y ∂σ) = 2 * c ^ 2 / 2 * (3 * (5 * (m₆ - 6) / 2) / 30) := by
  obtain ⟨m₄, m₆, hhi, h₆, h₄r, h₆r⟩ := projected_moments hn hq hc hu
  have hm : Measurable (fun x => (q x).re / c) :=
    (Complex.continuous_re.measurable.comp (Lp.stronglyMeasurable q).measurable).div_const c
  obtain ⟨i₀, e₀⟩ := hingeProfile_mass hm (projected_int hn hq c 4)
  obtain ⟨i₁, e₁⟩ := hingeProfile_first hm (projected_int hn hq c 6)
  obtain ⟨j₀, f₀⟩ := hingeProfile_mass measurable_id normal_four_int
  obtain ⟨j₁, f₁⟩ := hingeProfile_first measurable_id normal_six_int
  simp only [id_eq, normal_four] at f₀
  simp only [id_eq, normal_six] at f₁
  have hmass := h 0 (by decide)
  simp only [pow_zero, one_mul, mul_one, integral_const, smul_eq_mul] at hmass
  rw [integral_sub i₀ j₀, e₀, f₀, h₄r] at hmass
  have hmoment := h 1 le_rfl
  simp only [pow_one, mul_sub] at hmoment
  rw [integral_sub i₁ j₁, e₁, f₁, h₆r] at hmoment
  refine ⟨m₄, m₆, ?_, hhi, h₆, ?_, ?_⟩
  · linarith only [hmass, measureReal_nonneg (μ := σ) (s := univ)]
  · linarith only [hmass]
  · rw [hmoment]
    ring

end Grothe.LowerAnalytic.HalfTilt
