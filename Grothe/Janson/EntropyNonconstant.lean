-- Grothe/Janson/EntropyNonconstant.lean
import Grothe.Janson.Weighted

/-!
# Rigidity of the weighted gradient energy

A weighted eigenspace can contain linear functions even in order greater than
one. Strictness requires a genuinely nonlinear component. If its weighted
energy were constant, every partial derivative would be bounded on every
line, hence constant.

Agent-ID: codex-0ee5 · #1377
-/

open MvPolynomial

namespace Grothe.Janson

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ} {w : Fin n → ℕ}

/-- Some first derivative takes two distinct values. -/
def Nonlinear (F : MvPolynomial (Fin n) ℝ) : Prop :=
  ∃ (i : Fin n) (x y : Fin n → ℝ), eval x (pderiv i F) ≠ eval y (pderiv i F)

lemma Nonlinear.ne_zero (h : Nonlinear F) : F ≠ 0 := by
  rintro rfl
  simp [Nonlinear] at h

lemma Nonlinear.const_mul (h : Nonlinear F) {c : ℝ} (hc : c ≠ 0) : Nonlinear (C c * F) := by
  obtain ⟨i, x, y, hxy⟩ := h
  refine ⟨i, x, y, ?_⟩
  rw [pderiv_C_mul, map_mul, map_mul, eval_C, eval_C]
  exact fun e ↦ hxy (mul_left_cancel₀ hc e)

/-- In ordinary higher chaos a constant first derivative has to vanish. -/
lemma WienerChaos.nonlinear (hF : WienerChaos d F) (hd : 1 < d) (hne : F ≠ 0) :
    Nonlinear F := by
  obtain _ | k := d
  · omega
  by_contra h
  unfold Nonlinear at h
  push Not at h
  have hz (i : Fin n) : MvPolynomial.pderiv i F = 0 := by
    have hc : MvPolynomial.pderiv i F = C (eval 0 (MvPolynomial.pderiv i F)) :=
      MvPolynomial.funext fun x ↦ by rw [eval_C]; exact h i x 0
    have hl : ouL (MvPolynomial.pderiv i F) = 0 := by rw [hc, ouL_C]
    rw [(hF.pderiv i).eig, neg_eq_zero] at hl
    exact (mul_eq_zero.mp hl).resolve_left (by simp [show k ≠ 0 by omega])
  have hzero : ouL F = 0 := by simp [ouL_apply, hz]
  rw [hF.eig, neg_eq_zero] at hzero
  exact hne ((mul_eq_zero.mp hzero).resolve_left (Nat.cast_ne_zero.mpr (Nat.succ_ne_zero _)))

private lemma bounded_polynomial {P : MvPolynomial (Fin n) ℝ} {B : ℝ}
    (hb : ∀ x, |eval x P| ≤ B) (x : Fin n → ℝ) : eval x P = eval 0 P := by
  let f := eval₂Hom Polynomial.C (fun i ↦ Polynomial.C (x i) * Polynomial.X)
  have he (t : ℝ) : Polynomial.eval t (f P) = eval (fun i ↦ x i * t) P := by
    clear hb
    induction P using MvPolynomial.induction_on with
    | C c => simp [f]
    | add A B hA hB => rw [map_add, Polynomial.eval_add, hA, hB, map_add]
    | mul_X A i hA => rw [map_mul, Polynomial.eval_mul, hA, map_mul]; simp [f]
  have hd : (f P).degree ≤ 0 := by
    apply Polynomial.isBoundedUnder_abs_atTop_iff.mp
    refine ⟨B, ?_⟩
    change ∀ᶠ t in Filter.atTop, |Polynomial.eval t (f P)| ≤ B
    refine Filter.Eventually.of_forall fun t ↦ ?_
    rw [he]
    exact hb _
  have heq : Polynomial.eval 1 (f P) = Polynomial.eval 0 (f P) := by
    rw [Polynomial.eq_C_of_degree_le_zero hd, Polynomial.eval_C, Polynomial.eval_C]
  simpa only [he, mul_one, mul_zero, Pi.zero_def] using heq

/-- Constant weighted energy forces every first derivative to be constant. -/
lemma Nonlinear.energy_ne (hn : Nonlinear F) (hw : ∀ i, 0 < w i) (a : ℝ) :
    ∃ x, eval x (weightedEnergy w F) ≠ a := by
  by_contra! h
  obtain ⟨i, x, y, hne⟩ := hn
  have hb (z : Fin n → ℝ) : |eval z (pderiv i F)| ≤ Real.sqrt a := by
    have hi : (1 : ℝ) ≤ w i := by exact_mod_cast hw i
    apply Real.le_sqrt_of_sq_le
    rw [sq_abs, ← h z, weightedEnergy, map_sum]
    simp only [map_mul, eval_C, ← sq, map_pow]
    exact (le_mul_of_one_le_left (sq_nonneg _) hi).trans
      (Finset.single_le_sum (f := fun j ↦ (w j : ℝ) * eval z (pderiv j F) ^ 2)
        (fun _ _ ↦ by positivity) (Finset.mem_univ i))
  exact hne ((bounded_polynomial hb x).trans (bounded_polynomial hb y).symm)

end Grothe.Janson
