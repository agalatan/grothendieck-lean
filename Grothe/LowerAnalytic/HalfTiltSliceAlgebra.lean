import Grothe.LowerAnalytic.HalfTiltSliceDerivative
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Inv

/-!
# An algebra for the differentiated slice densities

Polynomial combinations of the radius and the two inverse stretches are
closed under differentiation in the input and output coordinates. Each
derivative has at most polynomial growth before multiplication by the
Gaussian density.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set

inductive RationalPart (P : SliceParam) : (ℝ → ℝ) → Prop
  | scalar (c : ℝ) : RationalPart P (fun _ => c)
  | radius : RationalPart P (fun t => t)
  | ia : RationalPart P (fun t => (P.A t)⁻¹)
  | ib : RationalPart P (fun t => (P.B t)⁻¹)
  | add {f g} : RationalPart P f → RationalPart P g → RationalPart P (fun t => f t + g t)
  | mul {f g} : RationalPart P f → RationalPart P g → RationalPart P (fun t => f t * g t)

variable {P : SliceParam} {f g : ℝ → ℝ}

namespace RationalPart

theorem sub (hf : RationalPart P f) (hg : RationalPart P g) :
    RationalPart P (fun t => f t - g t) := by
  simpa only [neg_one_mul, sub_eq_add_neg] using hf.add ((scalar (-1)).mul hg)

theorem jac : RationalPart P P.jac := by
  have he : P.jac = fun t => (P.A t)⁻¹ * (P.B t)⁻¹ := by
    funext t
    rw [SliceParam.jac, mul_inv]
  rw [he]
  exact ia.mul ib

theorem derivative (h : P.Good) (hf : RationalPart P f) :
    ∃ g, RationalPart P g ∧ ∀ t, 0 ≤ t → HasDerivAt f (g t) t := by
  induction hf with
  | scalar c => exact ⟨_, scalar 0, fun t _ => hasDerivAt_const t c⟩
  | radius => exact ⟨_, scalar 1, fun t _ => hasDerivAt_id' t⟩
  | ia =>
    refine ⟨_, ((scalar (-(P.b : ℝ))).mul ia).mul ia, ?_⟩
    intro t ht
    convert (P.deriv_A t).inv (h.A_pos ht).ne' using 1
    rw [div_eq_mul_inv, ← inv_pow]
    ring
  | ib =>
    refine ⟨_, ((scalar (-(3*(P.b : ℝ)))).mul ib).mul ib, ?_⟩
    intro t ht
    convert (P.deriv_B t).inv (h.B_pos ht).ne' using 1
    rw [div_eq_mul_inv, ← inv_pow]
    ring
  | add hf hg ihf ihg =>
    obtain ⟨_, hf', hdf⟩ := ihf
    obtain ⟨_, hg', hdg⟩ := ihg
    exact ⟨_, hf'.add hg', fun t ht => (hdf t ht).add (hdg t ht)⟩
  | mul hf hg ihf ihg =>
    obtain ⟨_, hf', hdf⟩ := ihf
    obtain ⟨_, hg', hdg⟩ := ihg
    exact ⟨_, (hf'.mul hg).add (hf.mul hg'), fun t ht => (hdf t ht).mul (hdg t ht)⟩

theorem growth (h : P.Good) (hf : RationalPart P f) :
    ∃ (C : ℝ) (n : ℕ), 0 ≤ C ∧ ∀ t, 0 ≤ t → |f t| ≤ C * (1+t)^n := by
  induction hf with
  | scalar c => exact ⟨|c|, 0, abs_nonneg _, fun t _ => by simp⟩
  | radius => exact ⟨1, 1, zero_le_one, fun t ht => by rw [abs_of_nonneg ht]; simp⟩
  | ia =>
    refine ⟨(P.a : ℝ)⁻¹, 0, inv_nonneg.mpr h.a_pos.le, fun t ht => ?_⟩
    rw [abs_of_pos (inv_pos.mpr (h.A_pos ht)), pow_zero, mul_one]
    exact inv_anti₀ h.a_pos (le_add_of_nonneg_right (mul_nonneg h.b_pos.le ht))
  | ib =>
    refine ⟨(P.a : ℝ)⁻¹, 0, inv_nonneg.mpr h.a_pos.le, fun t ht => ?_⟩
    rw [abs_of_pos (inv_pos.mpr (h.B_pos ht)), pow_zero, mul_one]
    exact inv_anti₀ h.a_pos (le_add_of_nonneg_right
      (mul_nonneg (mul_nonneg (by norm_num) h.b_pos.le) ht))
  | add _ _ ihf ihg =>
    obtain ⟨C,m,hC,hf⟩ := ihf
    obtain ⟨D,n,hD,hg⟩ := ihg
    refine ⟨C+D, m+n, add_nonneg hC hD, fun t ht => ?_⟩
    rw [add_mul]
    refine (abs_add_le _ _).trans ((add_le_add (hf t ht) (hg t ht)).trans ?_)
    have hone : 1 ≤ 1+t := le_add_of_nonneg_right ht
    gcongr <;> omega
  | mul _ _ ihf ihg =>
    obtain ⟨C,m,hC,hf⟩ := ihf
    obtain ⟨D,n,hD,hg⟩ := ihg
    refine ⟨C*D, m+n, mul_nonneg hC hD, fun t ht => ?_⟩
    rw [abs_mul, pow_add, mul_mul_mul_comm C D]
    exact mul_le_mul (hf t ht) (hg t ht) (abs_nonneg _) (by positivity)

theorem gaussian_bound (h : P.Good) (hf : RationalPart P f) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ t, 0 ≤ t → |exp (-t) * f t| ≤ C := by
  obtain ⟨C,n,hC,hf⟩ := growth h hf
  refine ⟨C * (n.factorial : ℝ) * exp 1, by positivity, fun t ht => ?_⟩
  have he := (div_le_iff₀ (by positivity : 0 < (n.factorial : ℝ))).mp
    (Real.pow_div_factorial_le_exp (1+t) (by positivity) n)
  rw [abs_mul, abs_of_pos (exp_pos _)]
  refine (mul_le_mul_of_nonneg_left ((hf t ht).trans (mul_le_mul_of_nonneg_left he hC))
    (exp_pos (-t)).le).trans_eq ?_
  rw [exp_add, exp_neg]
  field_simp

end RationalPart

end Grothe.LowerAnalytic.HalfTilt.SliceParam
