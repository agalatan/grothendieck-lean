import Grothe.LowerAnalytic.HalfTiltHolomorphicAxis
import Grothe.LowerAnalytic.HalfTiltHolomorphicStage

/-!
# Pointwise Wick costs at a fixed scale

For the normalized cubic lift P and a unit real axis L, put
E = E|D P|² at the real endpoint. At scale r the two moments that enter
the affine budget are r and r(2 + (1+r²)E), respectively.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial Complex
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) (v : Axis f.w)

def energy : ℝ := ∫ x, ‖f.val (v.D f.P) 1 x‖^2 ∂law n

theorem inner_norm (q : ℝ) (P : MvPolynomial (Fin n) ℂ) :
    f.inner q P P = ((∫ x, ‖f.val P q x‖^2 ∂law n : ℝ) : ℂ) := by
  rw [← integral_complex_ofReal, inner]
  simp only [ofReal_pow, ← mul_conj']

theorem inner_axis_unit {q : ℝ} (hq : 1 ≤ q) :
    f.inner q v.L v.L = q := by
  have h := f.inner_axis v hq 1 v.L
  rw [mul_one, v.D_L, show v.D 1 = 0 by simp [Axis.D]] at h
  simpa [inner, val] using h

theorem cubic_eigen : Eigen f.w 3 f.P := by
  simpa [Eigen, generator] using f.eigen

theorem insert_inner {q : ℝ} (hq : 1 ≤ q) (hP : f.inner 1 f.P f.P = 2)
    (hH : f.H = v.L) :
    f.inner q (f.H * f.P) (f.H * f.P) =
      ((q * (q^3 * 2) + (1 + q^2) * (q^2 * f.energy v) : ℝ) : ℂ) := by
  have he : Eigen f.w 2 (v.D f.P) := v.D_eigen f.cubic_eigen
  rw [hH, f.axis_square v hq f.cubic_eigen, f.inner_scale hq f.cubic_eigen,
    f.inner_scale hq he, hP, inner_norm]
  simp only [energy, ofReal_add, ofReal_mul, ofReal_pow, ofReal_ofNat, ofReal_one]

private theorem stageH_norm {r : ℝ} (hr : 0 ≤ r) (x : Sample n) :
    ‖f.stageH (r,x)‖^2 = r^2 * ‖f.val f.H r⁻¹ x‖^2 := by
  simp only [stageH, liftedH, h, ← mul_assoc, ← sq, ← ofReal_pow, Real.sq_sqrt hr,
    norm_mul, norm_real, Real.norm_eq_abs, mul_pow, sq_abs]

private theorem stageP_norm {r : ℝ} (hr : 0 ≤ r) (x : Sample n) :
    ‖f.stageP (r,x)‖^2 = r^3 * ‖f.val f.P r⁻¹ x‖^2 := by
  simp only [stageP, liftedP, p]
  rw [norm_mul, norm_pow, norm_real, Real.norm_eq_abs,
    abs_of_nonneg (Real.sqrt_nonneg _), mul_pow, ← pow_mul, Nat.mul_comm 3 2,
    pow_mul, Real.sq_sqrt hr]

theorem moment_H {r : ℝ} (hr : r ∈ Set.Ioc (0 : ℝ) 1) (hH : f.H = v.L) :
    (∫ x, ‖f.stageH (r,x)‖^2 ∂law n) = r := by
  have he := f.inner_axis_unit v ((one_le_inv₀ hr.1).mpr hr.2)
  rw [inner_norm, ofReal_inj] at he
  simp only [f.stageH_norm hr.1.le, hH, integral_const_mul, he]
  have := hr.1
  field_simp

theorem moment_HP {r : ℝ} (hr : r ∈ Set.Ioc (0 : ℝ) 1)
    (hP : f.inner 1 f.P f.P = 2) (hH : f.H = v.L) :
    (∫ x, ‖f.stageH (r,x)‖^2 * ‖f.stageP (r,x)‖^2 ∂law n) =
      r * (2 + (1+r^2) * f.energy v) := by
  have he := f.insert_inner v ((one_le_inv₀ hr.1).mpr hr.2) hP hH
  rw [inner_norm, ofReal_inj] at he
  have hm (x : Sample n) : ‖f.stageH (r,x)‖^2 * ‖f.stageP (r,x)‖^2 =
      r^5 * ‖f.val (f.H * f.P) r⁻¹ x‖^2 := by
    rw [f.stageH_norm hr.1.le, f.stageP_norm hr.1.le]
    simp only [val, map_mul, norm_mul]
    ring
  simp only [hm, integral_const_mul, he]
  have := hr.1
  field_simp
  ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
