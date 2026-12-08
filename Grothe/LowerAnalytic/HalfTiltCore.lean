import Grothe.LowerAnalytic.HalfTiltEllipse
import Grothe.LowerAnalytic.HalfTiltExterior
import Grothe.LowerAnalytic.HalfTiltPhase
import Grothe.LowerAnalytic.HalfTiltReflect
import Grothe.LowerAnalytic.WitnessCap

/-!
# The bounded core of the six-sector comparison

Reflect the negative sign to fix the translation. Both perturbations
then have the same energy, and their linear terms add to exactly the
two even responses. Rotation makes the translation real and nonnegative.
On the bounded region, the confocal inequality reduces the three odd
coefficients to one quadratic form. Its bound must use the same positive
function as the scalar comparison on the remaining five real parameters.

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

def evenField (a : TiltRow) (q A B z : ℂ) : ℂ :=
  translated a q z + ((A + ((a.ρ : ℝ) : ℂ) * conj B) / 2 + A*fibreB 1 z + B*fibreB 2 z)

def oddField (a : TiltRow) (C D E z : ℂ) : ℂ :=
  (C - ((a.α : ℝ) : ℂ) * D) * fibreB 3 z + D * fibreB 4 z + E * fibreB 5 z

def evenBudget (a : TiltRow) (A B : ℂ) : ℝ :=
  ((a.price : ℝ) - a.penalty) * (‖A‖^2 + ‖B‖^2) -
    ‖A + ((a.ρ : ℝ) : ℂ) * conj B‖^2 / 4

def oddBudget (a : TiltRow) (C D E : ℂ) : ℝ :=
  (a.price : ℝ) * (‖C‖^2 + ‖D‖^2 + ‖E‖^2) - (a.α : ℝ)^2 * ‖D‖^2 + a.cross * hre C D

def scalarTerm (X : ℂ → ℂ) (m : ℂ → ℝ) (z : ℂ) : ℝ :=
  m z + ‖X z‖^2 / m z

def matrixTerm (X : ℂ → ℂ) (m : ℂ → ℝ) (Y : ℂ → ℂ) (z : ℂ) : ℝ :=
  (‖Y z‖^2 - hre (X z) (Y z) ^ 2 / (m z ^ 2 + ‖X z‖^2)) / m z

/-- The second integral is a quadratic form on ℝ⁶. The function m
is fixed before choosing any of its vector arguments. -/
structure EllipsePrice (a : TiltRow) (q A B : ℂ) (m : ℂ → ℝ) : Prop where
  positive : ∀ᵐ z ∂gaussC, 0 < m z
  scalar_int : Integrable (scalarTerm (evenField a q A B) m) gaussC
  scalar_bound : (∫ z, scalarTerm (evenField a q A B) m z ∂gaussC) ≤
    reference a q + 2 * variation a q A B + evenBudget a A B
  matrix_int : ∀ C D E, Integrable (matrixTerm (evenField a q A B) m (oddField a C D E)) gaussC
  matrix_bound : ∀ C D E,
    (∫ z, matrixTerm (evenField a q A B) m (oddField a C D E) z ∂gaussC) ≤ oddBudget a C D E

private lemma split_field (a : TiltRow) (d : Fin 6 → ℂ) (s z : ℂ) :
    translated a (d 0) z + expansion (perturb a d s) z =
      evenField a (d 0) (d 1) (d 2) z + s * oddField a (d 3) (d 4) (d 5) z := by
  simp [evenField, oddField, expansion, perturb, Fin.sum_univ_six, evenLinear,
    show fibreB 0 z = 1 from rfl]
  ring

private lemma split_allowance (a : TiltRow) (d : Fin 6 → ℂ) :
    allowance a d = evenBudget a (d 1) (d 2) + oddBudget a (d 3) (d 4) (d 5) := by
  simp only [allowance, evenLinear, evenBudget, oddBudget, Fin.sum_univ_six]
  ring

theorem sector_of_ellipse {a : TiltRow} {d : Fin 6 → ℂ} {m : ℂ → ℝ}
    (h : EllipsePrice a (d 0) (d 1) (d 2) m) :
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d := by
  let X := evenField a (d 0) (d 1) (d 2)
  let Y := oddField a (d 3) (d 4) (d 5)
  have hi (s : ℂ) : Integrable
      (fun z => ‖translated a (d 0) z + expansion (perturb a d s) z‖) gaussC :=
    ((translated_int a (d 0)).add (expansion_int (perturb a d s))).norm
  have hk : Integrable (scalarTerm X m) gaussC := h.scalar_int
  have hj : Integrable (matrixTerm X m Y) gaussC := h.matrix_int _ _ _
  have he : signedCost a d 1 + signedCost a d (-1) ≤
      (∫ z, scalarTerm X m z ∂gaussC) + ∫ z, matrixTerm X m Y z ∂gaussC := by
    unfold signedCost
    rw [← integral_add (hi 1) (hi (-1)), ← integral_add hk hj]
    refine integral_mono_ae ((hi 1).add (hi (-1))) (hk.add hj) ?_
    filter_upwards [h.positive] with z hz
    change ‖translated a (d 0) z + expansion (perturb a d 1) z‖ +
      ‖translated a (d 0) z + expansion (perturb a d (-1)) z‖ ≤
      scalarTerm X m z + matrixTerm X m Y z
    rw [split_field, split_field, one_mul, neg_one_mul, ← sub_eq_add_neg]
    exact ellipse (X z) (Y z) hz
  rw [← signedCost_sum, split_allowance, ← add_assoc]
  exact he.trans (add_le_add h.scalar_bound (h.matrix_bound _ _ _))

/-- A sufficient condition on a compact five-real-parameter set. -/
def EllipseComparison : Prop :=
  ∀ a ∈ profiles, ∀ w ∈ Icc (0 : ℝ) 10, ∀ A B : ℂ, ‖A‖^2 + ‖B‖^2 ≤ 49 →
    ∃ m : ℂ → ℝ, EllipsePrice a w A B m

theorem sector_of_prices (h : EllipseComparison) : SectorComparison := by
  apply sector_iff_core.mpr
  intro a ha d hq hw _ hb
  obtain ⟨m, hm⟩ := h a ha ‖d 0‖ ⟨norm_nonneg _, hw⟩ (d 1) (d 2) hb
  rw [← hq] at hm
  exact sector_of_ellipse hm

end

end Grothe.LowerAnalytic.HalfTilt
