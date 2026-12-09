import Grothe.LowerAnalytic.HalfTiltSectorCollect
import Grothe.LowerAnalytic.HalfTiltReflect
import Grothe.LowerAnalytic.HalfTiltSectorCoordinates

/-!
# Fourier polynomials for the reflected fields

Represent the radius, translation and three odd basis functions in the
same rational Fourier algebra as the panel operators.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Fourier

open Grothe.Lower Complex
open scoped ComplexConjugate

def energy (p : Fourier) : Fourier := product p (bar p)

def oneF : Fourier := [{}]
def radius : Fourier := [{radial := 2}]
def visible : Fourier := [{radial := 1, freq := 1}]
def halfRoot : Fourier := [{q := 1/2, half := 1}]
def shiftF : Fourier := [{shift := 1}]
variable (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ)

@[simp] theorem eval_energy (p : Fourier) :
    eval (energy p) x w s z = ((‖eval p x w s z‖^2 : ℝ) : ℂ) := by
  rw [energy, eval_product, eval_bar, Complex.mul_conj, Complex.normSq_eq_norm_sq]

@[simp] theorem eval_oneF : eval oneF x w s z = 1 := by
  simp [oneF, Term.eval, Term.factor, Term.phase]

@[simp] theorem eval_radius : eval radius x w s z = (Complex.normSq z : ℂ) := by
  simp [radius, Term.eval, Term.factor, Term.phase, Complex.normSq_eq_norm_sq]

@[simp] theorem eval_visible : eval visible x w s z = z := by
  simp [visible, Term.eval, Term.factor, Term.phase, Complex.norm_mul_exp_arg_mul_I]

@[simp] theorem eval_halfRoot : eval halfRoot x w s z = (Real.sqrt 2 : ℂ)⁻¹ := by
  have hs : (Real.sqrt 2 : ℂ)^2 = 2 := by
    exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)
  have hn : (Real.sqrt 2 : ℂ) ≠ 0 := by
    exact_mod_cast (show Real.sqrt 2 ≠ 0 by positivity)
  simp [halfRoot, Term.eval, Term.factor, Term.phase]
  field_simp
  linear_combination hs

@[simp] theorem eval_shiftF : eval shiftF x w s z = (w : ℂ) := by
  simp [shiftF, Term.eval, Term.factor, Term.phase]

def oddA (a : TiltRow) : Fourier := scale (frame a).oa visible
def oddB (a : TiltRow) : Fourier :=
  add (scale (frame a).ob visible) (scale (frame a).oc
    (product (product visible (sub radius (scale 2 oneF))) halfRoot))
def oddC (a : TiltRow) : Fourier := scale (frame a).od (bar visible)

end Grothe.LowerAnalytic.HalfTilt.Sector.Fourier
