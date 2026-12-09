import Grothe.LowerAnalytic.HalfTiltSectorCollect
import Grothe.LowerAnalytic.HalfTiltSectorParts
import Grothe.LowerAnalytic.HalfTiltSectorCoordinates

/-!
# The reflected fields as sparse polynomials

The three complex odd coefficients are paired with three complex basis
values. Their squared norm is the unused part of the unit sphere, which
keeps the cap quadratic in the four even coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Fourier

open Grothe.Lower Complex
open scoped ComplexConjugate

def energy (p : Fourier) : Fourier := product p (bar p)

def pairing (p q : Fourier) : Fourier :=
  let v := product (bar p) q
  scale (1/2) (add v (bar v))

def oneF : Fourier := [{}]
def coord (i : Fin 10) : Fourier := [{word := [i]}]
def plane (i j : Fin 10) : Fourier := [{word := [i]}, {word := [j], imag := 1}]
def radius : Fourier := [{radial := 2}]
def visible : Fourier := [{radial := 1, freq := 1}]
def halfRoot : Fourier := [{q := 1/2, half := 1}]
def shiftF : Fourier := [{shift := 1}]
def ampF : Fourier := [{amp := 1}]

variable (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ)

@[simp] theorem eval_energy (p : Fourier) :
    eval (energy p) x w s z = ((‖eval p x w s z‖^2 : ℝ) : ℂ) := by
  rw [energy, eval_product, eval_bar, Complex.mul_conj, Complex.normSq_eq_norm_sq]

@[simp] theorem eval_pairing (p q : Fourier) :
    eval (pairing p q) x w s z = (hre (eval p x w s z) (eval q x w s z) : ℂ) := by
  simp only [pairing, eval_scale, eval_add, eval_product, eval_bar]
  rw [hre, Complex.re_eq_add_conj]
  push_cast
  ring

@[simp] theorem eval_oneF : eval oneF x w s z = 1 := by
  simp [oneF, Term.eval, Term.factor, Term.phase]

@[simp] theorem eval_coord (i : Fin 10) : eval (coord i) x w s z = (x i : ℂ) := by
  simp [coord, Term.eval, Term.factor, Term.phase]

@[simp] theorem eval_plane (i j : Fin 10) : eval (plane i j) x w s z = pair x i j := by
  simp [plane, pair, Term.eval, Term.factor, Term.phase]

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

@[simp] theorem eval_ampF : eval ampF x w s z = (s : ℂ) := by
  simp [ampF, Term.eval, Term.factor, Term.phase]

def evenA (a : TiltRow) : Fourier :=
  product ampF (add (scale (frame a).ea (plane 0 2)) (scale (frame a).eb (bar (plane 1 3))))

def evenB (a : TiltRow) : Fourier := product ampF (scale (frame a).ec (plane 1 3))

def evenF (a : TiltRow) : Fourier :=
  let b := scale (1/2) (add (evenA a) (scale a.ρ (bar (evenB a))))
  let f := product visible (add (scale (a.l-2*a.β) oneF) (scale a.β radius))
  add (add f shiftF) (add (add b (product (evenA a) (sub radius oneF)))
    (product (evenB a) (product (square visible) halfRoot)))

def oddA (a : TiltRow) : Fourier := scale (frame a).oa visible
def oddB (a : TiltRow) : Fourier :=
  add (scale (frame a).ob visible) (scale (frame a).oc
    (product (product visible (sub radius (scale 2 oneF))) halfRoot))
def oddC (a : TiltRow) : Fourier := scale (frame a).od (bar visible)

def oddF (a : TiltRow) : Fourier :=
  product ampF (add (add (product (plane 4 7) (oddA a)) (product (plane 5 8) (oddB a)))
    (product (plane 6 9) (oddC a)))

def unused : Fourier :=
  sub oneF (add (add (square (coord 0)) (square (coord 1)))
    (add (square (coord 2)) (square (coord 3))))

def cap (a : TiltRow) : Fourier :=
  product (product (square ampF) unused)
    (add (add (energy (oddA a)) (energy (oddB a))) (energy (oddC a)))

theorem eval_evenA (a : TiltRow) :
    eval (evenA a) x w s z = rebuild a w s x 1 := by simp [evenA, rebuild_one]

theorem eval_evenB (a : TiltRow) :
    eval (evenB a) x w s z = rebuild a w s x 2 := by simp [evenB, rebuild_two]

theorem eval_evenF (a : TiltRow) :
    eval (evenF a) x w s z = evenPart a (rebuild a w s x) z := by
  simp only [evenF, eval_add, eval_product, eval_shiftF, eval_scale, eval_visible,
    eval_oneF, eval_radius, eval_bar, eval_evenB, eval_evenA, eval_sub, eval_square, eval_halfRoot]
  simp [evenPart, translated, Lf, expansion, evenCoeffs, Fin.sum_univ_six, fibreB,
    fB1, fB2, evenLinear, rebuild_zero, div_eq_mul_inv]
  ring

theorem eval_oddF (a : TiltRow) :
    eval (oddF a) x w s z = oddPart a (rebuild a w s x) z := by
  have h (d : Fin 6 → ℂ) : oddPart a d z =
      (d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + d 4 * fB4 z + d 5 * conj z := by
    simp [oddPart, expansion, perturb, evenCoeffs, Fin.sum_univ_six, fibreB]
    ring
  rw [h, rebuild_three, rebuild_four, rebuild_five]
  simp [oddF, oddA, oddB, oddC, fB4, div_eq_mul_inv]
  ring

noncomputable def capValue (a : TiltRow) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) : ℝ :=
  s^2 * (1 - (x 0^2+x 1^2+(x 2^2+x 3^2))) *
    (‖eval (oddA a) x w s z‖^2 + ‖eval (oddB a) x w s z‖^2 + ‖eval (oddC a) x w s z‖^2)

theorem eval_cap (a : TiltRow) :
    eval (cap a) x w s z = (capValue a x w s z : ℂ) := by
  simp only [cap, unused, eval_product, eval_square, eval_ampF, eval_sub, eval_oneF, eval_add,
    eval_coord, eval_energy, capValue]
  push_cast
  rfl

theorem cap_bound (a : TiltRow) (hx : ∑ i, x i^2 = 1) :
    ‖oddPart a (rebuild a w s x) z‖^2 ≤ capValue a x w s z := by
  let u : Fin 3 → ℂ := ![pair x 4 7, pair x 5 8, pair x 6 9]
  let f : Fin 3 → ℂ := ![eval (oddA a) x w s z, eval (oddB a) x w s z, eval (oddC a) x w s z]
  have hu : ∑ i, ‖u i‖^2 = 1 - (x 0^2+x 1^2+(x 2^2+x 3^2)) := by
    rw [← hx]
    simp [u, Fin.sum_univ_succ, pair, Complex.sq_norm, Complex.normSq_apply]
    ring
  have hc := linear_cap u f
  rw [hu, Fin.sum_univ_three, Fin.sum_univ_three] at hc
  rw [← eval_oddF, oddF, eval_product, eval_ampF, norm_mul, mul_pow, Complex.norm_real,
    Real.norm_eq_abs, sq_abs, capValue, mul_assoc (s^2)]
  simp only [eval_add, eval_product, eval_plane]
  exact mul_le_mul_of_nonneg_left hc (sq_nonneg _)

end Grothe.LowerAnalytic.HalfTilt.Sector.Fourier
