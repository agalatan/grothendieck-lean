import Grothe.LowerAnalytic.HalfTiltHolomorphicSecondIntegral
import Grothe.LowerAnalytic.HalfTiltHolomorphicCost

/-!
# The gradient-square measure and its radial tests

The interpolation measure is the probability law of the scale and the
two real Gaussian samples tilted by the squared stage gradient. Its
product with a fresh normal is used for both tail and density tests.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory Filter
open scoped ENNReal

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n)

def mass : Measure (Stage n) :=
  (stageLaw n).withDensity (fun z ↦ ENNReal.ofReal (‖f.stageA z‖^2))

theorem measurable_density :
    Measurable (fun z ↦ ENNReal.ofReal (‖f.stageA z‖^2)) := by
  have := f.controlled_A.meas
  fun_prop

instance : IsFiniteMeasure f.mass := by
  have hi : Integrable (fun z ↦ ‖f.stageA z‖^2) (stageLaw n) := by
    simpa only [pow_zero, mul_one] using f.norm_moment f.controlled_A 0
  exact isFiniteMeasure_withDensity_ofReal hi.2

def sigma := f.mass.prod (gaussianReal 0 1)

instance : IsFiniteMeasure f.sigma := by unfold sigma; infer_instance

theorem sigma_eq :
    f.sigma = (noisyLaw n).withDensity (fun z ↦ ENNReal.ofReal (‖f.stageA z.1‖^2)) := by
  unfold sigma noisyLaw mass
  rw [prod_withDensity_left f.measurable_density]

theorem integrable_argument_pow (c : ℝ) (k : ℕ) :
    Integrable (fun z ↦ f.argument c z ^ k) f.sigma := by
  have hm : Measurable (fun z : Stage n × ℝ ↦ ENNReal.ofReal (‖f.stageA z.1‖^2)) :=
    f.measurable_density.comp measurable_fst
  rw [f.sigma_eq, integrable_withDensity_iff_integrable_smul'
    hm (Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top)]
  simpa only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul] using!
    f.argument_moment c f.controlled_A k

theorem integrable_argument (c : ℝ) : Integrable (f.argument c) f.sigma := by
  simpa only [pow_one] using f.integrable_argument_pow c 1

theorem stage_moment (k : ℕ) :
    Integrable (fun z ↦ (‖f.stageP z‖^2)^k) f.mass := by
  rw [mass, integrable_withDensity_iff_integrable_smul' f.measurable_density
    (Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top)]
  simp only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul]
  exact f.norm_moment f.controlled_A k

theorem mass_test (h : f.test.Bounded) (hd : f.h = f.A)
    (hi : Integrable (fun z ↦ f.test.kernel₂ (‖f.stageP z‖^2)) f.mass) :
    (∫ x, f.G₂ 1 x ∂law n) =
      ((∫ z, f.test.kernel₂ (‖f.stageP z‖^2) ∂f.mass : ℝ) : ℂ) := by
  have hfin : ∀ᵐ z ∂stageLaw n, ENNReal.ofReal (‖f.stageA z‖^2) < ∞ :=
    Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
  rw [mass, integrable_withDensity_iff_integrable_smul' f.measurable_density hfin] at hi
  simp only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul] at hi
  rw [f.integrated₂ h hd, intervalIntegral.integral_of_le zero_le_one,
    mass, integral_withDensity_eq_integral_toReal_smul f.measurable_density hfin]
  simp only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul]
  unfold stageLaw at hi ⊢
  rw [integral_prod _ hi, ← integral_complex_ofReal]
  refine integral_congr_ae ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
  rw [f.density₂_eq hd hr.1, ← integral_complex_ofReal]

/-- Add one independent real normal to the argument of a radial test. -/
theorem mass_smoothed (h : f.test.Bounded) (hd : f.h = f.A) {k : ℝ → ℝ}
    (hi : Integrable (fun z ↦ k (‖f.stageP z.1‖^2 + z.2^2)) f.sigma)
    (hk : ∀ s, 0 ≤ s → f.test.kernel₂ s = smooth k s) :
    (∫ x, f.G₂ 1 x ∂law n) =
      ((∫ z, k (‖f.stageP z.1‖^2 + z.2^2) ∂f.sigma : ℝ) : ℂ) := by
  have he : (fun z ↦ f.test.kernel₂ (‖f.stageP z‖^2)) =
      fun z ↦ ∫ t, k (‖f.stageP z‖^2 + t^2) ∂gaussianReal 0 1 :=
    funext fun _ ↦ hk _ (sq_nonneg _)
  unfold sigma at hi ⊢
  rw [f.mass_test h hd (by rw [he]; exact hi.integral_prod_left), he, integral_prod _ hi]

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
