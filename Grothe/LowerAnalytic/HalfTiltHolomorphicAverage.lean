import Grothe.LowerAnalytic.GaussianRadial
import Grothe.LowerAnalytic.HalfTiltHolomorphicCost
import Grothe.LowerAnalytic.HalfTiltHolomorphicMoments
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# Averaging the Wick pairing in the direction budget

The additional normal contributes one to the constant part of the weight.
Under the normalized measure 2r dr the average of r² is one half.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) (v : Axis f.w) (c : ℝ) (b : Budget)

private theorem noise_average (z : Stage n) :
    (∫ t, ‖f.stageH z‖^2 * b.weight (f.argument c (z,t)) ∂gaussianReal 0 1) =
      (b.offset + b.slope * c^2) * ‖f.stageH z‖^2 +
      (b.slope * c^2) * (‖f.stageH z‖^2 * ‖f.stageP z‖^2) := by
  have he (t : ℝ) : ‖f.stageH z‖^2 * b.weight (f.argument c (z,t)) =
      ‖f.stageH z‖^2 * (b.offset + b.slope*c^2*‖f.stageP z‖^2) +
      (‖f.stageH z‖^2 * b.slope*c^2)*t^2 := by
    unfold Budget.weight argument
    dsimp only
    ring
  simp only [he]
  rw [integral_add (integrable_const _) ((integrable_pow_gaussian 2).const_mul _),
    integral_const, probReal_univ, one_smul, integral_const_mul, integral_sq_gaussianReal]
  ring

private theorem scale_average (e : ℝ) :
    2 * (∫ r, (b.offset + b.slope * c^2 * (3+e)) * r +
      (b.slope * c^2 * e) * r^3 ∂unitLaw) = b.weight (c^2 * (3 + (1 + 1/2)*e)) := by
  unfold unitLaw
  rw [← intervalIntegral.integral_of_le zero_le_one,
    intervalIntegral.integral_add (by exact Continuous.intervalIntegrable (by fun_prop) _ _)
      (by exact Continuous.intervalIntegrable (by fun_prop) _ _),
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, integral_id,
    integral_pow]
  norm_num [Budget.weight]
  ring

theorem averaged_pairing (hd : WDeg f.w 1 f.H) (hP : f.inner 1 f.P f.P = 2)
    (hH : f.H = v.L) :
    2 * (∫ z, ‖f.stageH z.1‖^2 * b.weight (f.argument c z) ∂noisyLaw n) =
      b.weight (c^2 * (3 + (1 + 1/2)*f.energy v)) := by
  have hi := f.cost_integrable c b (f.controlled_H hd)
  have hh : Integrable (fun z ↦ ‖f.stageH z‖^2) (stageLaw n) := by
    simpa only [pow_zero, mul_one] using f.norm_moment (f.controlled_H hd) 0
  have hp : Integrable (fun z ↦ ‖f.stageH z‖^2 * ‖f.stageP z‖^2) (stageLaw n) := by
    simpa only [pow_one] using f.norm_moment (f.controlled_H hd) 1
  unfold noisyLaw stageLaw at hi ⊢
  unfold stageLaw at hh hp
  rw [integral_prod _ hi, integral_prod _ hi.integral_prod_left, ← scale_average c b]
  refine congrArg ((2 : ℝ) * ·) (integral_congr_ae ?_)
  have hu : ∀ᵐ r ∂unitLaw, r ∈ Set.Ioc (0 : ℝ) 1 := ae_restrict_mem measurableSet_Ioc
  filter_upwards [hu, hh.prod_right_ae, hp.prod_right_ae] with r hr hi₁ hi₂
  simp only [f.noise_average c b]
  rw [integral_add (hi₁.const_mul _) (hi₂.const_mul _), integral_const_mul,
    integral_const_mul, f.moment_H v hr hH, f.moment_HP v hr hP hH]
  ring

/-- All analytic integrability requirements and the averaged Wick identity
for a normalized inserted direction. -/
def direction (p : Profile) (hd : WDeg f.w 1 f.H) (hP : f.inner 1 f.P f.P = 2)
    (hH : f.H = v.L) (he : f.energy v ≤ 3) :
    Direction b (noisyLaw n) c (f.stageA ∘ Prod.fst) (f.stageP ∘ Prod.fst)
      (f.argument c) (fun z ↦ p.physical (f.argument c z) (2*c^2)) where
  H := f.stageH ∘ Prod.fst
  energy := f.energy v
  energy_le := he
  probe_int := f.integrable_realProbe c p hd
  cost_int := f.cost_integrable c b (f.controlled_H hd)
  kernel_int := f.kernel_integrable c p b
  pairing := f.averaged_pairing v c b hd hP hH

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
