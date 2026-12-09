import Grothe.LowerAnalytic.HalfTiltSectorPanelOperators
import Grothe.LowerAnalytic.HalfTiltSectorPanelBasis
import Grothe.LowerAnalytic.HalfTiltSectorPanelMajor
import Grothe.LowerAnalytic.HalfTiltSectorPanelAssembly

/-!
# Resolving the shifted cubic into its six Fourier kernels

The first two kernels are the constant and the linear coefficient.
The last four are evaluated by the same quadratic and cubic matrix
machinery as for the clipped prices. Reflection removes the odd part
of the linear coefficient.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

open Grothe.Lower Grothe.LowerAnalytic.HalfTilt.Sector.Fourier
open scoped ComplexConjugate

def constantOp (a : TiltRow) : Op :=
  attachWeight 0 (add (energy (refField a)) oneF) ++ attachWeight 1 oneF

def linearOp (a : TiltRow) : Op :=
  let x := refField a
  let y := bar x
  attachWeight 0 (scale 2 y) ++ attachWeight 2 y ++
    attachWeight 3 (scale (-1) (product (energy x) y))

def higherOps (a : TiltRow) : Ops :=
  let x := refField a
  let u := energy x
  let y := bar x
  let yy := square y
  let b := fun f ↦ attachWeight 4 (scale (1/2) f) ++ attachWeight 3 (scale (-1) f)
  ⟨attachWeight 0 oneF ++ b u, b yy,
    attachWeight 3 (scale (-1) y) ++ attachWeight 5 (scale (3/4) (product u y)),
    attachWeight 5 (scale (1/4) (product yy y))⟩

noncomputable section

variable (t : Tree) (a : TiltRow) (w : ℝ) (z : ℂ)

theorem constant_eval :
    (kernel t (constantOp a) w z * probe oneF z).re =
      base (fun i ↦ t.weight i z) (translated a w z) := by
  simp only [constantOp, kernel_append, kernel_attach, eval_add, eval_energy, ref_eval, probe,
    eval_oneF, mul_one, Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.ofReal_im,
    zero_mul, sub_zero, Complex.one_re, base]

theorem linear_eval (u : ℂ) :
    (kernel t (linearOp a) w z * u).re =
      slope (fun i ↦ t.weight i z) (translated a w z) * hre (translated a w z) u := by
  have he : kernel t (linearOp a) w z =
      (slope (fun i ↦ t.weight i z) (translated a w z) : ℂ) * conj (translated a w z) := by
    simp only [linearOp, kernel_append, kernel_attach, eval_scale, eval_product, eval_energy,
      eval_bar, ref_eval, slope]
    push_cast
    ring
  rw [he, mul_assoc, Complex.re_ofReal_mul]
  rfl

theorem higher_eval (d : ℂ) :
    ((higherOps a).apply t w z).worth d =
      higher (fun i ↦ t.weight i z) (translated a w z) d := by
  have he : (higherOps a).apply t w z =
      fourCoeffs (t.weight 0 z) (t.weight 4 z-2*t.weight 3 z)
        (-t.weight 3 z) (t.weight 5 z) (translated a w z) := by
    dsimp only [Ops.apply, higherOps, fourCoeffs]
    simp only [kernel_append, kernel_attach, eval_bar, eval_oneF, eval_product, eval_square,
      eval_scale, eval_energy, ref_eval, Kernels.mk.injEq]
    push_cast
    exact ⟨by ring, by ring, by ring, by ring⟩
  rw [he, worth_coeff]
  rfl

def total (s : ℝ) (x : Fin 10 → ℝ) (u : ℂ) : ℝ :=
  (kernel t (constantOp a) w u * probe oneF u).re +
    s * (∑ k, evenX x k * (kernel t (linearOp a) w u * probe (evenBasis a k) u).re) +
    paired ((higherOps a).apply t w) (fun i ↦ probe (evenBasis a i))
      (fun i ↦ probe (oddBasis a i)) s (evenX x) (oddX x) u

private theorem lin_pair (X U V : ℂ) (s : ℝ) :
    hre X (s*(U+V)) + hre X (s*(U-V)) = 2*s*hre X U := by
  simp only [hre, mul_add, mul_sub, ← mul_assoc, Complex.add_re, Complex.sub_re]
  simp only [Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im]
  ring

private theorem lin_expand (X : ℂ) (x : Fin 4 → ℝ) (e : Fin 4 → ℂ) :
    hre X (expansion x e) = ∑ i, x i * hre X (e i) := by
  simp only [hre, expansion, Finset.mul_sum, Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [mul_left_comm, Complex.re_ofReal_mul]

theorem total_eq (s : ℝ) (x : Fin 10 → ℝ) :
    let d := rebuild a w s x
    let P := fun σ ↦ major (fun i ↦ t.weight i z) (translated a w z)
      (HalfTilt.expansion (perturb a d σ) z)
    total t a w s x z = (P 1 + P (-1))/2 := by
  dsimp only
  rw [perturb_eq, perturb_eq, one_mul, neg_one_mul, ← sub_eq_add_neg]
  simp only [total, constant_eval, linear_eval, paired, higher_eval, major]
  have hl := lin_pair (translated a w z)
    (expansion (evenX x) (fun i ↦ probe (evenBasis a i) z))
    (expansion (oddX x) (fun i ↦ probe (oddBasis a i) z)) s
  rw [lin_expand] at hl
  simp_rw [mul_left_comm (evenX x _) (slope _ _), ← Finset.mul_sum]
  linear_combination -(slope (fun i ↦ t.weight i z) (translated a w z))/2 * hl

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
