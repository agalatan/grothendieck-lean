import Grothe.LowerAnalytic.HalfTiltSectors

/-!
# A uniform lower bound for the six-sector allowance

The perturbation has three even coefficients and three odd coefficients.
The two signs have the same energy. The allowance pays for at least half
of this energy on each of the three profiles.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

noncomputable section

def evenCoeffs (a : TiltRow) (d : Fin 6 → ℂ) : Fin 6 → ℂ :=
  ![evenLinear a d / 2, d 1, d 2, 0, 0, 0]

def perturb (a : TiltRow) (d : Fin 6 → ℂ) (s : ℂ) : Fin 6 → ℂ :=
  ![evenLinear a d / 2, d 1, d 2, s * (d 3 - ((a.α : ℝ) : ℂ) * d 4), s * d 4, s * d 5]

def power (a : TiltRow) (d : Fin 6 → ℂ) : ℝ :=
  ∑ j, ‖perturb a d 1 j‖^2

theorem evenCoeffs_le (a : TiltRow) (d : Fin 6 → ℂ) :
    (∑ j, ‖evenCoeffs a d j‖^2) ≤ power a d := by
  simp [power, Fin.sum_univ_six, evenCoeffs, perturb, add_assoc]
  positivity

theorem perturb_neg (a : TiltRow) (d : Fin 6 → ℂ) :
    (∑ j, ‖perturb a d (-1) j‖^2) = power a d := by
  simp [power, Fin.sum_univ_six, perturb]
  exact norm_sub_rev _ _

private theorem profile_bounds {a : TiltRow} (ha : a ∈ profiles) :
    1.32 ≤ (a.price : ℝ) ∧ a.penalty ≤ 0.31 ∧ 1 + (a.ρ : ℝ)^2 ≤ 1.26 ∧
      (a.α : ℝ)^2 ≤ 0.09 ∧ |a.cross| ≤ 1/2 := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;>
    norm_num [TiltRow.penalty, TiltRow.cross, TiltRow.six, TiltRow.seven, TiltRow.peak]

private theorem even_upper (a : TiltRow) (d : Fin 6 → ℂ) (hρ : 1 + (a.ρ : ℝ)^2 ≤ 1.26) :
    ‖evenLinear a d‖^2 ≤ 1.26*(‖d 1‖^2 + ‖d 2‖^2) := by
  unfold evenLinear
  refine (pow_le_pow_left₀ (norm_nonneg _) (norm_add_le _ _) 2).trans ?_
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, Complex.norm_conj]
  refine le_trans ?_ (mul_le_mul_of_nonneg_right hρ (by positivity))
  rw [← sq_abs (a.ρ : ℝ)]
  linarith only [sq_nonneg (|(a.ρ : ℝ)| * ‖d 1‖ - ‖d 2‖)]

private theorem odd_upper (α : ℝ) (u v : ℂ) :
    ‖u - (α : ℂ)*v‖^2 ≤ 3/2*‖u‖^2 + 3*α^2*‖v‖^2 := by
  refine (pow_le_pow_left₀ (norm_nonneg _) (norm_sub_le _ _) 2).trans ?_
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, ← sq_abs α]
  linarith only [sq_nonneg (‖u‖ - 2 * |α| * ‖v‖)]

private theorem cross_lower (c : ℝ) (u v : ℂ) (hc : |c| ≤ 1/2) :
    -(‖u‖^2 + ‖v‖^2)/4 ≤ c * hre u v := by
  have h := mul_le_mul hc (abs_hre_le u v) (abs_nonneg _) (by norm_num)
  rw [← abs_mul] at h
  linarith only [(abs_le.mp h).1, sq_nonneg (‖u‖ - ‖v‖)]

private theorem allowance_bounds {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    power a d / 2 ≤ allowance a d ∧ 0.695*(‖d 1‖^2 + ‖d 2‖^2) ≤ allowance a d := by
  obtain ⟨hp, hi, hρ, hα, hc⟩ := profile_bounds ha
  have hp' := mul_le_mul_of_nonneg_right hp
    (by positivity : 0 ≤ ‖d 1‖^2 + ‖d 2‖^2 + ‖d 3‖^2 + ‖d 4‖^2 + ‖d 5‖^2)
  have hi' := mul_le_mul_of_nonneg_right hi (by positivity : 0 ≤ ‖d 1‖^2 + ‖d 2‖^2)
  have hα' := mul_le_mul_of_nonneg_right hα (sq_nonneg ‖d 4‖)
  have ho := odd_upper a.α (d 3) (d 4)
  simp [power, allowance, Fin.sum_univ_six, perturb] at ho ⊢
  constructor <;> linarith only [hp', hi', hα', even_upper a d hρ, ho,
    cross_lower a.cross (d 3) (d 4) hc, sq_nonneg ‖d 1‖, sq_nonneg ‖d 2‖,
    sq_nonneg ‖d 3‖, sq_nonneg ‖d 4‖, sq_nonneg ‖d 5‖]

theorem allowance_ge {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    power a d / 2 ≤ allowance a d := (allowance_bounds ha d).1

theorem allowance_even {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    0.695*(‖d 1‖^2 + ‖d 2‖^2) ≤ allowance a d := (allowance_bounds ha d).2

end

end Grothe.LowerAnalytic.HalfTilt
