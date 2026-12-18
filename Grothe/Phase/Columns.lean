-- Grothe/Phase/Columns.lean
import Grothe.Statement
import Grothe.Transfer

/-!
# Eliminating the column phases

The two row coefficients can have *any common modulus*. This homogeneous form
lets the circle argument pass through a zero without choosing a phase there.
-/

namespace Grothe.Phase

open scoped ComplexConjugate

variable {n : ℕ}

private lemma phase_align (z : ℂ) :
    ∃ d : ℂ, ‖d‖ = 1 ∧ z * d = (‖z‖ : ℂ) := by
  refine ⟨Complex.exp (-(z.arg * Complex.I)), ?_, ?_⟩
  · simp [Complex.norm_exp]
  · rw [Complex.exp_neg, ← div_eq_mul_inv, div_eq_iff (Complex.exp_ne_zero _)]
    exact (Complex.norm_mul_exp_arg_mul_I z).symm

/-- Each column can be optimized independently after fixing the two row phases. -/
theorem columns (A : Fin 2 → Fin n → ℂ) {u v : ℂ} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    ∑ j, ‖A 0 j * u + A 1 j * v‖ ≤ Statement.scalarOpt A := by
  choose d hd he using fun j => phase_align (A 0 j * u + A 1 j * v)
  have he' (j : Fin n) : A 0 j * (u * d j) + A 1 j * (v * d j) =
      (‖A 0 j * u + A 1 j * v‖ : ℂ) := by
    simpa only [add_mul, mul_assoc] using he j
  have h := le_scalarOpt A (ε := ![conj u, conj v]) (δ := d)
    (by intro i; fin_cases i <;> simp [hu, hv]) hd
  rw [Fin.sum_univ_two, ← Finset.sum_add_distrib] at h
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, starRingEnd_self_apply,
    he', ← Complex.ofReal_sum, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (Finset.sum_nonneg fun j _ => norm_nonneg _)] at h
  exact h

theorem columns_scaled (A : Fin 2 → Fin n → ℂ) (u v : ℂ) (h : ‖v‖ = ‖u‖) :
    ∑ j, ‖A 0 j * u + A 1 j * v‖ ≤ Statement.scalarOpt A * ‖u‖ := by
  by_cases hu : u = 0
  · have hv := norm_eq_zero.mp (h.trans (by simp [hu]))
    simp [hu, hv]
  have h₀ : 0 < ‖u‖ := norm_pos_iff.mpr hu
  have hc := columns A (u := u / ‖u‖) (v := v / ‖u‖)
    (by simp [h₀.ne']) (by simp [h, h₀.ne'])
  simp only [← mul_div_assoc, ← add_div, norm_div, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (norm_nonneg _), ← Finset.sum_div] at hc
  exact (div_le_iff₀ h₀).mp hc

end Grothe.Phase
