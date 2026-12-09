import Grothe.LowerAnalytic.HalfTiltHolomorphicMass
import Grothe.LowerAnalytic.HalfTiltExtended

/-!
# Integrability of the extended radial kernel

The common weight is positive at the physical argument. Each of the two
summands is therefore bounded by its cost with the noisy argument in
place of the lower, unperturbed squared radius.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory Filter Real

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) (c : ℝ)

private theorem component_integrable (p : Profile) (b : Budget) :
    Integrable (fun z ↦ c^2*‖f.stageP z.1‖^2 * p.physical (f.argument c z) (2*c^2)^2 /
      b.weight (f.argument c z)) f.sigma := by
  have hm : Measurable (fun z : Stage n × ℝ ↦ ENNReal.ofReal (‖f.stageA z.1‖^2)) :=
    f.measurable_density.comp measurable_fst
  rw [f.sigma_eq, integrable_withDensity_iff_integrable_smul' hm
    (Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top)]
  simp only [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul]
  refine (f.kernel_integrable c p b).mono' ?_ (Eventually.of_forall fun z ↦ ?_)
  · have hm' := f.measurable_argument c
    have ha := f.controlled_A.meas
    have hp := f.controlled_P.meas
    have hc : Continuous (fun t ↦ p.physical t (2*c^2)) := by
      have := p.cont_d
      have := p.cont_d₂
      have := p.cont
      unfold Profile.physical Profile.ell' Profile.ell''
      fun_prop
    have hk := hc.measurable.comp hm'
    unfold Budget.weight
    exact (by fun_prop : Measurable _).aestronglyMeasurable
  · have ht : c^2*‖f.stageP z.1‖^2 ≤ f.argument c z :=
      mul_le_mul_of_nonneg_left (le_add_of_nonneg_right (sq_nonneg _)) (sq_nonneg _)
    have hw := b.weight_pos ((by positivity : 0 ≤ c^2*‖f.stageP z.1‖^2).trans ht)
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    exact mul_le_mul_of_nonneg_left (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right ht (sq_nonneg _)) hw.le) (sq_nonneg _)

theorem extended_integrable (p q : Profile) (k l : ℝ → ℝ → ℝ)
    (hk : ∀ s, 0 ≤ s → k s (2*c^2) = p.physical s (2*c^2))
    (hl : ∀ s, 0 ≤ s → l s (2*c^2) = q.physical s (2*c^2)) :
    Integrable (fun z ↦ c^2*‖f.stageP z.1‖^2 *
      extendedKernel (f.argument c z) (k (f.argument c z) (2*c^2))
        (l (f.argument c z) (2*c^2))) f.sigma := by
  have hi := (f.component_integrable c p Budget.extended).fun_add
    (f.component_integrable c q Budget.extended)
  refine (hi.const_mul (3*π^2/16)).congr (Eventually.of_forall fun z ↦ ?_)
  have hv : 0 ≤ f.argument c z := by unfold argument; positivity
  dsimp only
  rw [hk _ hv, hl _ hv]
  unfold extendedKernel
  ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
