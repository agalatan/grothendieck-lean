import Grothe.LowerAnalytic.HalfTiltSliceClass
import Grothe.LowerAnalytic.HalfTiltSliceKernels

/-!
# The scalar density derivative in the Gaussian deficit

The marginal density at horizontal coordinate x is evaluated at
v = x². Its negative derivative in v, multiplied by π, is precisely
the nonnegative column in the numerical comparison.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {P : SliceParam} {v t : ℝ}

noncomputable section

def score (P : SliceParam) (t : ℝ) : ℝ :=
  1 + P.b*(P.A t)⁻¹ + 3*P.b*(P.B t)⁻¹

def slope (P : SliceParam) (t : ℝ) : ℝ := -(P.score t) * P.jac t * P.jac t

def Good.marginal (h : P.Good) (v : ℝ) : ℝ := 2 * h.project P.jac v / π

theorem score_raw (P : SliceParam) : P.RationalPart P.score :=
  ((RationalPart.scalar 1).add ((RationalPart.scalar _).mul .ia)).add
    ((RationalPart.scalar _).mul .ib)

theorem slope_raw (P : SliceParam) : P.RationalPart P.slope := by
  have he : P.slope = fun t => (-1) * P.score t * P.jac t * P.jac t := by
    funext t
    simp [slope]
  rw [he]
  exact (((RationalPart.scalar _).mul (score_raw P)).mul .jac).mul .jac

theorem Good.jac_deriv (h : P.Good) (ht : 0 ≤ t) :
    HasDerivAt P.jac ((1 - P.score t) * P.jac t) t := by
  have ha := (h.A_pos ht).ne'
  have hb := (h.B_pos ht).ne'
  have hd := ((P.deriv_A t).mul (P.deriv_B t)).inv (mul_ne_zero ha hb)
  change HasDerivAt (fun x => (P.A x * P.B x)⁻¹) _ _
  convert hd using 1
  simp only [Pi.mul_apply, score, jac]
  field_simp
  ring

theorem Good.jac_decays (h : P.Good) : P.Decays P.jac P.slope := by
  intro t ht
  refine ⟨_, h.jac_deriv ht, ?_⟩
  unfold slope
  ring

theorem density_eq (P : SliceParam) (t : ℝ) :
    (P.values 0 t).density = -2 * (exp (-t) * P.slope t) := by
  dsimp only [values, formula, slope, score, jac, A, B]
  push_cast
  simp only [one_div, mul_inv]
  ring

theorem Good.density_project (h : P.Good) (v : ℝ) :
    h.density v = -2 * h.project P.slope v := by
  unfold density project eval
  simp_rw [density_eq, integral_const_mul]

theorem Good.marginal_deriv (h : P.Good) (hv : 0 ≤ v) :
    HasDerivWithinAt h.marginal (-h.density v / π) (Ici 0) v := by
  rw [h.density_project, neg_mul, neg_neg]
  exact ((h.project_deriv .jac P.slope_raw h.jac_decays hv).const_mul 2).div_const π

theorem Good.density_continuous (h : P.Good) : ContinuousOn h.density (Ici 0) := by
  rw [show h.density = fun v => -2 * h.project P.slope v from funext h.density_project]
  exact continuousOn_const.mul (h.project_continuous P.slope_raw)

theorem Good.density_bound (h : P.Good) : ∃ C : ℝ, ∀ v, 0 ≤ v → |h.density v| ≤ C := by
  obtain ⟨C,hC⟩ := h.project_bound P.slope_raw
  refine ⟨|-2| * C, fun v hv => ?_⟩
  rw [h.density_project, abs_mul]
  exact mul_le_mul_of_nonneg_left (hC v hv) (abs_nonneg _)

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
