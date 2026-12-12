-- janson-chaos/Chaos/Core/EntropyNonconstant.lean and Grothe/Janson/EntropyNonconstant.lean
import Grothe.Janson.Weighted

/-!
# Rigidity of the weighted gradient energy

Copied from `janson-chaos/Chaos/Core/EntropyNonconstant.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.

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

private theorem mean_laplacian_sq {a : ℝ} (he : ouL F = C a * F) :
    (∑ i, gaussE n (pderiv i (pderiv i (F * F)))) = -2 * a * gaussE n (F * F) := by
  have hE := gaussE_isGaussianExpectation n
  have ho (i : Fin n) : gaussE n (F * pderiv i (pderiv i F)) = 0 := by
    refine hE.ortho_eigen (show a ≠ a + 2 by linarith) he ?_
    rw [ouL_pderiv, ouL_pderiv, he, pderiv_C_mul, map_add, pderiv_C_mul, map_add, map_ofNat]
    ring
  have hterm (i : Fin n) : gaussE n (pderiv i (pderiv i (F * F))) =
      gaussE n (pderiv i F * pderiv i F) + gaussE n (pderiv i F * pderiv i F) := by
    rw [pderiv_mul, map_add, pderiv_mul, pderiv_mul, mul_comm (pderiv i (pderiv i F)) F]
    simp only [map_add, ho, zero_add, add_zero]
  have hg := hE.ibp_ouL F F
  rw [he, mul_left_comm F, C_mul_apply, gam, map_sum] at hg
  simp only [hterm, Finset.sum_add_distrib]
  linarith

/-- At some input the gradient energy of a normalized higher chaos differs from its mean. -/
theorem WienerChaos.exists_gamma_ne (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) : ∃ x : Fin n → ℝ, eval x (gam F F) ≠ (d : ℝ) := by
  have he : ouL F = C (-(d : ℝ)) * F := by
    rw [map_neg, map_natCast, neg_mul]
    exact hF.eig
  have hi (i : Fin n) : ouL (MvPolynomial.pderiv i F) =
      C (1 - (d : ℝ)) * MvPolynomial.pderiv i F := by
    rw [ouL_pderiv, he, pderiv_C_mul, map_sub, map_one, map_neg]
    ring
  have hmean : gaussE n (gam F F) = d := by
    have hg := (gaussE_isGaussianExpectation n).ibp_ouL F F
    rw [he, mul_left_comm F, C_mul_apply, ← sq, hv] at hg
    linarith
  have hlap : (∑ j, gaussE n (MvPolynomial.pderiv j (MvPolynomial.pderiv j (gam F F)))) =
      -2 * (1 - (d : ℝ)) * gaussE n (gam F F) := by
    simp only [gam, map_sum]
    rw [Finset.sum_comm, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ mean_laplacian_sq (hi i)
  by_contra! h
  have hc : gam F F = C (d : ℝ) := MvPolynomial.funext fun x ↦ by rw [h, eval_C]
  rw [hmean, hc] at hlap
  simp only [pderiv_C, map_zero, Finset.sum_const_zero] at hlap
  have hd' : 1 < (d : ℝ) := by exact_mod_cast hd
  linarith [mul_pos (sub_pos.mpr hd') (zero_lt_one.trans hd')]

end Grothe.Janson
