import Grothe.LowerAnalytic.HalfTiltExterior
import Grothe.LowerAnalytic.HalfTiltPhase
import Grothe.LowerAnalytic.HalfTiltReflect
import Grothe.LowerAnalytic.WitnessCap

/-!
# The bounded core of the six-sector comparison

Reflect the negative sign to fix the translation. Both perturbations
then have the same energy, and their linear terms add to exactly the
two even responses. Rotation makes the translation real and nonnegative.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower Set
open scoped ComplexConjugate

noncomputable section

private theorem signed_exterior {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) (s : ℂ)
    (hs : (∑ j, ‖perturb a d s j‖^2) = power a d)
    (h : (10 ≤ ‖d 0‖ ∨ 64 ≤ power a d) ∨ 49 ≤ ‖d 1‖^2 + ‖d 2‖^2) :
    2 * signedCost a d s - reference a (d 0) - 2 * signedLin a d s ≤ allowance a d := by
  have hid := excess_integral (translated_int a (d 0)) (expansion_int (perturb a d s))
  refine hid.symm.trans_le ?_
  rcases h with h | h
  · have he := exterior_excess ha (d 0) (perturb a d s) (by rwa [hs])
    rw [hs] at he
    exact he.trans (allowance_ge ha d)
  · have he := energy_excess (translated_int a (d 0)) (perturb a d s)
    rw [hs] at he
    linarith only [h, he, allowance_ge ha d, allowance_even ha d]

theorem sector_exterior {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ)
    (h : (10 ≤ ‖d 0‖ ∨ 64 ≤ power a d) ∨ 49 ≤ ‖d 1‖^2 + ‖d 2‖^2) :
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d := by
  have hp := signed_exterior ha d 1 rfl h
  have hm := signed_exterior ha d (-1) (perturb_neg a d) h
  linarith only [hp, hm, signedCost_sum a d, signedLin_sum a d]

/-- Only the bounded region with real nonnegative translation is needed. -/
def SectorCore : Prop :=
  ∀ a ∈ profiles, ∀ d : Fin 6 → ℂ, d 0 = (‖d 0‖ : ℂ) → ‖d 0‖ ≤ 10 → power a d ≤ 64 →
    ‖d 1‖^2 + ‖d 2‖^2 ≤ 49 →
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d

theorem sector_iff_core : SectorComparison ↔ SectorCore := by
  refine ⟨fun h a ha d _ _ _ _ => h a ha d, ?_⟩
  intro h a ha d
  by_cases he : (10 ≤ ‖d 0‖ ∨ 64 ≤ power a d) ∨ 49 ≤ ‖d 1‖^2 + ‖d 2‖^2
  · exact sector_exterior ha d he
  push Not at he
  obtain ⟨c, hc, hq⟩ := exists_phase (d 0)
  have hc' : ‖conj c‖ = 1 := by rwa [Complex.norm_conj]
  have hw : turn (conj c) d 0 = (‖d 0‖ : ℂ) := by
    change conj (conj c) * d 0 = _
    rwa [Complex.conj_conj]
  have hn : ‖turn (conj c) d 0‖ = ‖d 0‖ := by rw [hw, Complex.norm_real, Real.norm_eq_abs, abs_norm]
  exact (turn_sector hc' a d).mp (h a ha (turn (conj c) d) (by rw [hn, hw]) (by rw [hn]; exact he.1.1.le)
    (by rw [turn_power hc']; exact he.1.2.le) (by
      simpa [turn, norm_mul, hc] using he.2.le))

end

end Grothe.LowerAnalytic.HalfTilt
