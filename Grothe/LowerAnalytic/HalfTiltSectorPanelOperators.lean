import Grothe.LowerAnalytic.HalfTiltSectorPanelOps
import Grothe.LowerAnalytic.HalfTiltSectorPanelPricing
import Grothe.LowerAnalytic.HalfTiltSectorFields

/-!
# Four Fourier operators for the paired panel price

A block with index i applies the three weights numbered 3i, 3i+1, 3i+2
to a multiplier times 1, |X|², |X|⁴. Here X is the translated reference.
Only the multipliers differ between the four operators. Collecting each
product first keeps the moment computation independent of the number of
leaves in the integration tree.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Grothe.Lower Grothe.LowerAnalytic.HalfTilt.Sector.Fourier
open scoped ComplexConjugate

def attachWeight (i : ℕ) (f : Fourier) : Op := f.map (i, ·)

def blockOp (i : ℕ) (u f : Fourier) : Op :=
  attachWeight (3*i) f ++ attachWeight (3*i+1) (product u f) ++
    attachWeight (3*i+2) (product (square u) f)

def refField (a : TiltRow) : Fourier :=
  add (product Fourier.visible (add (scale (a.l-2*a.β) oneF) (scale a.β radius))) shiftF

def envelope (B : Slab) : Fourier :=
  scale (B.S^2/1000) (add (scale 356 oneF) (product radius (add (scale 1351 oneF)
    (product radius (add (scale 950 oneF) (scale 417 radius))))))

def assemble (x V : Fourier) : Ops :=
  let u := energy x
  let v := add u V
  let y := bar x
  let yy := square y
  let yyy := product yy y
  ⟨blockOp 0 u oneF ++ blockOp 1 u (scale (-1) u) ++
      blockOp 2 u (scale (1/2) (product u v)),
    blockOp 1 u (scale (-1) yy) ++ blockOp 2 u (scale (1/2) (product yy v)),
    blockOp 1 u (scale (-1) y) ++ blockOp 2 u (scale (3/2) (product y u)) ++
      blockOp 3 u (scale (-3/4) (product y (square u))),
    blockOp 2 u (scale (1/2) yyy) ++ blockOp 3 u (scale (-1/4) (product yyy u))⟩

def ops (a : TiltRow) (B : Slab) : Ops := assemble (refField a) (envelope B)

noncomputable section

variable (t : Tree) (w : ℝ) (z : ℂ)

theorem kernel_append (p q : Op) :
    kernel t (p ++ q) w z = kernel t p w z + kernel t q w z := by
  simp [kernel]

theorem kernel_attach (i : ℕ) (f : Fourier) :
    kernel t (attachWeight i f) w z =
      (t.weight i z : ℂ) * Fourier.eval f (fun _ ↦ 1) w 1 z := by
  induction f with
  | nil => simp [kernel, attachWeight]
  | cons a f ih =>
    change kernel t ([(i,a)] ++ attachWeight i f) w z = _
    rw [kernel_append, ih, eval_cons, mul_add]
    simp [kernel]

private theorem block (i : ℕ) (u f : Fourier) {r : ℝ}
    (hu : Fourier.eval u (fun _ ↦ 1) w 1 z = (r : ℂ)) :
    kernel t (blockOp i u f) w z =
      (t.param i r z : ℂ) * Fourier.eval f (fun _ ↦ 1) w 1 z := by
  simp only [blockOp, kernel_append, kernel_attach, eval_product, eval_square, hu, Tree.param]
  push_cast
  ring

theorem ref_eval (a : TiltRow) :
    Fourier.eval (refField a) (fun _ ↦ 1) w 1 z = translated a w z := by
  simp only [refField, eval_add, eval_product, eval_scale, eval_oneF, eval_radius,
    eval_visible, eval_shiftF, translated, Lf]
  push_cast
  ring

private theorem env_eval (B : Slab) :
    Fourier.eval (envelope B) (fun _ ↦ 1) w 1 z =
      (((B.S : ℝ)^2 * radiusCap (Complex.normSq z) : ℝ) : ℂ) := by
  simp only [envelope, eval_scale, eval_add, eval_product, eval_oneF, eval_radius, radiusCap]
  norm_num
  ring

def fourCoeffs (A B C D : ℝ) (x : ℂ) : Kernels :=
  ⟨((A+B*‖x‖^2/2 : ℝ) : ℂ), ((B/2 : ℝ) : ℂ) * conj x ^ 2,
    ((C+3*D*‖x‖^2/4 : ℝ) : ℂ) * conj x, ((D/4 : ℝ) : ℂ) * conj x ^ 3⟩

theorem worth_coeff (A B C D : ℝ) (x d : ℂ) :
    (fourCoeffs A B C D x).worth d = panelForm A B C D x d := by
  simp only [fourCoeffs, Kernels.worth, panelForm, Complex.sq_norm, Complex.normSq_apply]
  simp only [pow_succ, pow_zero, one_mul, Complex.add_re, Complex.mul_re, Complex.mul_im,
    Complex.conj_re, Complex.conj_im, Complex.ofReal_re, Complex.ofReal_im]
  ring

private theorem assemble_eq (x v : Fourier) (X : ℂ) (V : ℝ)
    (hx : Fourier.eval x (fun _ ↦ 1) w 1 z = X)
    (hv : Fourier.eval v (fun _ ↦ 1) w 1 z = (V : ℂ)) :
    let u := ‖X‖^2
    let A := t.param 0 u z
    let G := t.param 1 u z
    let H := t.param 2 u z
    let L := t.param 3 u z
    (assemble x v).apply t w z = fourCoeffs A (-2*G+(u+V)*H) (-G) (2*H-u*L) X := by
  have hu : Fourier.eval (energy x) (fun _ ↦ 1) w 1 z = ((‖X‖^2 : ℝ) : ℂ) := by
    rw [eval_energy, hx]
  dsimp only [Ops.apply, assemble, fourCoeffs]
  simp only [kernel_append, block t w z _ _ _ hu, eval_bar, eval_oneF, eval_product, eval_square,
    eval_add, eval_scale, hu, hx, hv, Kernels.mk.injEq]
  push_cast
  exact ⟨by ring, by ring, by ring, by ring⟩

theorem price_ops (a : TiltRow) (B : Slab) (d e : ℂ) :
    t.price B (translated a w z) d e z =
      (((ops a B).apply t w z).worth d + ((ops a B).apply t w z).worth e)/2 := by
  rw [ops, assemble_eq t w z _ _ _ _ (ref_eval w z a) (env_eval w z B),
    worth_coeff, worth_coeff]
  rfl

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
