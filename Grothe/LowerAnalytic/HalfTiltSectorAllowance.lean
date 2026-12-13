import Grothe.LowerAnalytic.HalfTiltSectorBlock

/-!
# Paying for a unit vector in the sector coordinates

The allowance splits into two Hermitian forms and a scalar square.
The even form uses the conjugate of the second variable. Both real
and imaginary parts are controlled by the same rational certificates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

private def form (A B C : ℚ) (u v : ℂ) :=
  (A : ℝ)*‖u‖^2 + 2*B*hre u v + C*‖v‖^2

private theorem rat_real (r : ℚ) : (r : ℂ) = ((r : ℝ) : ℂ) := by norm_cast

private theorem block_le {A B C l m n : ℚ} (h : Dominates A B C l m n) (u v : ℂ) :
    99953/100000*(‖u‖^2 + ‖v‖^2) ≤ form A B C ((l : ℂ)*u + (m : ℂ)*v) ((n : ℂ)*v) := by
  rw [rat_real l, rat_real m, rat_real n]
  simp only [form, hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.add_re,
    Complex.add_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
  linear_combination h.le u.re v.re + h.le u.im v.im

private def evenForm (a : TiltRow) : ℂ → ℂ → ℝ :=
  let g := a.price - a.iso * (1+a.ρ^2)
  form (g-1/4) (-a.ρ/4) (g-a.ρ^2/4)

private def oddForm (a : TiltRow) : ℂ → ℂ → ℝ :=
  form a.price a.coupling (a.price + 2*a.coupling*a.α - (a.price+1)*a.α^2)

private theorem separate (a : TiltRow) (d : Fin 6 → ℂ) :
    allowance a d =
      evenForm a (d 1) (conj (d 2)) +
      oddForm a (d 3 - ((a.α : ℝ) : ℂ)*d 4) (d 4) + (a.price : ℝ)*‖d 5‖^2 := by
  simp only [allowance, evenLinear, TiltRow.penalty, TiltRow.cross, evenForm, oddForm, form,
    Fin.sum_univ_six, hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im,
    Complex.sub_re, Complex.sub_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul,
    Complex.conj_re, Complex.conj_im]
  push_cast
  ring

private theorem scalar_le {p m : ℚ} (h : 99953/100000 ≤ p*m^2) (u : ℂ) :
    99953/100000 * ‖u‖^2 ≤ (p : ℝ)*‖(m : ℂ)*u‖^2 := by
  rw [rat_real, norm_mul, Complex.norm_real, Real.norm_eq_abs, mul_pow, sq_abs, ← mul_assoc]
  have hp := (Rat.cast_le (K := ℝ)).mpr h
  push_cast at hp
  exact mul_le_mul_of_nonneg_right hp (sq_nonneg _)

private theorem pair_norm (x : Fin 10 → ℝ) (i j : Fin 10) :
    ‖pair x i j‖^2 = x i^2 + x j^2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  simp [pair, sq]

theorem allowance_unit {a : TiltRow} (ha : a ∈ profiles) (w : ℂ) (x : Fin 10 → ℝ) :
    0.99953 * (∑ i, x i ^ 2) ≤ allowance a (rebuild a w 1 x) := by
  obtain ⟨_,_,_,_,_,he,ho,hs⟩ := frame_valid ha
  have hh := block_le he (pair x 0 2) (conj (pair x 1 3))
  have hi := block_le ho (pair x 4 7) (pair x 5 8)
  have hj := scalar_le hs (pair x 6 9)
  rw [separate, rebuild_one, rebuild_two, rebuild_three, rebuild_four, rebuild_five]
  simp only [Complex.ofReal_one, one_mul, map_mul, map_ratCast, evenForm, oddForm]
  rw [Complex.norm_conj, pair_norm, pair_norm] at hh
  rw [pair_norm, pair_norm] at hi
  rw [pair_norm] at hj
  conv_lhs => simp [Fin.sum_univ_succ]
  linarith only [hh, hi, hj]

end

end Grothe.LowerAnalytic.HalfTilt.Sector
