import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Complex bounds for the polynomial times exponential

A polynomial with nonnegative coefficients has a convenient disk
majorant. If a complex perturbation moves each argument by at most
its increase from the centre to a real upper corner, the change in
the polynomial is bounded by the same real increment.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real

noncomputable section

def densityKernel (a b v x y : ℝ) : ℝ :=
  let A := a+b*(y^2+4*v*x^2)
  2*(v+(A+b)*(A+8*b*v*x^2)) * exp (-(y^2+4*x^2*(v+A^2)))

def complexKernel (a b v : ℝ) (x y : ℂ) : ℂ :=
  let A := a+(b:ℂ)*(y^2+4*v*x^2)
  2*((v:ℂ)+(A+b)*(A+8*b*v*x^2)) * Complex.exp (-(y^2+4*x^2*(v+A^2)))

theorem complexKernel_real (a b v x y : ℝ) :
    (complexKernel a b v x y).re = densityKernel a b v x y := by
  have h : complexKernel a b v x y = (densityKernel a b v x y : ℂ) := by
    unfold complexKernel densityKernel
    push_cast
    rfl
  rw [h, Complex.ofReal_re]

private structure Disk (z : ℂ) (c u : ℝ) : Prop where
  nn : 0 ≤ c
  radius : ‖z - c‖ ≤ u - c

namespace Disk

variable {z w : ℂ} {c d u v : ℝ}

private lemma fixed {x : ℝ} (h : 0 ≤ x) : Disk (x : ℂ) x x := ⟨h, by simp⟩

private lemma bound (h : Disk z c u) : ‖z‖ ≤ u := by
  have hh := norm_sub_norm_le z (c : ℂ)
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg h.nn] at hh
  linarith only [hh, h.radius]

private lemma add (h : Disk z c u) (k : Disk w d v) : Disk (z+w) (c+d) (u+v) := by
  refine ⟨add_nonneg h.nn k.nn, ?_⟩
  rw [Complex.ofReal_add, add_sub_add_comm]
  exact (norm_add_le _ _).trans ((add_le_add h.radius k.radius).trans_eq (by ring))

private lemma mul (h : Disk z c u) (k : Disk w d v) : Disk (z*w) (c*d) (u*v) := by
  refine ⟨mul_nonneg h.nn k.nn, ?_⟩
  rw [Complex.ofReal_mul, show z*w - c*d = (z-c)*w + c*(w-d) by ring]
  refine (norm_add_le _ _).trans ?_
  rw [norm_mul, norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg h.nn]
  have hu := (norm_nonneg _).trans h.radius
  exact (add_le_add (mul_le_mul h.radius k.bound (norm_nonneg _) hu)
    (mul_le_mul_of_nonneg_left k.radius h.nn)).trans_eq (by ring)

private lemma sq (h : Disk z c u) : Disk (z^2) (c^2) (u^2) := by
  simpa only [pow_two] using h.mul h

private lemma exp_bound (h : Disk z c u) (he : u - 2*c ≤ 1) : ‖Complex.exp (-z)‖ ≤ 11/4 := by
  have h₁ := (Complex.abs_re_le_norm (z-c)).trans h.radius
  rw [Complex.sub_re, Complex.ofReal_re] at h₁
  rw [Complex.norm_exp, Complex.neg_re]
  exact (Real.exp_le_exp.mpr (by linarith only [(abs_le.mp h₁).1, he])).trans
    (Real.exp_one_lt_d9.le.trans (by norm_num))

end Disk

/-- Uniform bound on the two complex circles used by the quadrature. -/
theorem complexKernel_bound {a b v x y X Y : ℝ} {z w : ℂ}
    (ha : 0 ≤ a) (ha' : a ≤ 3/5) (hb : 0 ≤ b) (hb' : b ≤ 3/20)
    (hv : 0 ≤ v) (hv' : v ≤ 1/10) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hz : ‖z - x‖ ≤ X-x) (hw : ‖w - y‖ ≤ Y-y)
    (hX : X ≤ 63/10) (hY : Y ≤ 33/5)
    (he : Y^2+4*X^2*(v+(a+b*(Y^2+4*v*X^2))^2) -
      2*(y^2+4*x^2*(v+(a+b*(y^2+4*v*x^2))^2)) ≤ 1) :
    ‖complexKernel a b v z w‖ ≤ 780 := by
  have h₂ : Disk 2 2 2 := by simpa using Disk.fixed (by norm_num : (0 : ℝ) ≤ 2)
  have h₄ : Disk 4 4 4 := by simpa using Disk.fixed (by norm_num : (0 : ℝ) ≤ 4)
  have h₈ : Disk 8 8 8 := by simpa using Disk.fixed (by norm_num : (0 : ℝ) ≤ 8)
  have dx : Disk z x X := ⟨hx, hz⟩
  have dy : Disk w y Y := ⟨hy, hw⟩
  have hV := Disk.fixed hv
  have hB := Disk.fixed hb
  have hA := (Disk.fixed ha).add (hB.mul (dy.sq.add ((h₄.mul hV).mul dx.sq)))
  have hP := dy.sq.add ((h₄.mul dx.sq).mul (hV.add hA.sq))
  have hH := h₂.mul (hV.add ((hA.add hB).mul (hA.add (((h₈.mul hB).mul hV).mul dx.sq))))
  have hX₀ := (norm_nonneg _).trans dx.bound
  have hY₀ := (norm_nonneg _).trans dy.bound
  unfold complexKernel
  rw [norm_mul]
  refine (mul_le_mul hH.bound (hP.exp_bound he) (norm_nonneg _)
    ((norm_nonneg _).trans hH.bound)).trans ?_
  have hU : X^2 ≤ 40 := by nlinarith
  have hW : Y^2 ≤ 44 := by nlinarith
  have hA' : a+b*(Y^2+4*v*X^2) ≤ 48/5 := by
    calc
      a+b*(Y^2+4*v*X^2) ≤ (3:ℝ)/5 + 3/20*(44+4*(1/10)*40) := by gcongr
      _ = 48/5 := by norm_num
  calc
    2*(v+(a+b*(Y^2+4*v*X^2)+b)*(a+b*(Y^2+4*v*X^2)+8*b*v*X^2))*(11/4) ≤
        2*((1/10)+(48/5+3/20)*(48/5+8*(3/20)*(1/10)*40))*(11/4) := by gcongr
    _ ≤ 780 := by norm_num

end

end Grothe.LowerAnalytic.HalfTilt
