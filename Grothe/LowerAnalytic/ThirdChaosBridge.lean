import Grothe.LowerAnalytic.Circular
import Grothe.Chaos.Third.SharpChaos3

/-!
# The sharp third-chaos bounds of `Grothe/Chaos/Third` for the lower proof

`Grothe/Chaos/Third/` proves the sharp `L¹`–`L²` inequality on the real third Wiener chaos
(`Grothe.Chaos.Third.chaos3_l1_lt_sqrt_two_div_pi`) and its circular consequence `E|q| < √π / 2`
for normalized circular cubics (`Grothe.Chaos.Third.integral_sqrt_radU_lt_sqrt_pi_div_two`), on
the Gaussian and Ornstein–Uhlenbeck definitions of `Grothe.LowerAnalytic` (`stdGaussian`, `gaussE`,
`ouL`, `rotD`, `radU`, `Chaos3`, `Circular`). This file states those results in the forms that the
main proof uses:

* `Chaos3.abs_first_moment_lt_sqrt_two_div_pi` (`F ≠ 0`) and
  `Chaos3.abs_first_moment_le_sqrt_two_div_pi`: `∫ |F| dγ_d < √(2/π) √(E F²)` (resp. `≤`) for every
  real third-chaos polynomial `F`;
* `first_moment_lt_sqrt_pi_div_two_unit`, `first_moment_le_sqrt_pi_div_two_unit`: `E √U < √π / 2`
  for every normalized circular cubic `q = a + ib` (`Chaos3 a`, `E a² = 1/2`, `Circular J a b`,
  any complex structure `J`), `U = a² + b² = |q|²`;
* `Circular.first_moment_lt_sqrt_pi_div_two` (`a ≠ 0`), `Circular.first_moment_le_sqrt_pi_div_two`:
  the homogeneous forms `E √U < (√π / 2) √(E U)` (resp. `≤`), by rescaling to unit variance;
* `sqrt_pi_div_two_lt_93`: `√π / 2 < 93/100`, so the sharp radius replaces the certified
  `0.93` radius in the main proof.

The statement names and the form of the circular bounds follow PR #1013 by `gemini-fc45`
(`RealChaos3Sharp.lean`), which proved the same results on top of these definitions; the
phase-averaging argument used here is the one of `Grothe/Chaos/Third/SharpChaos3.lean` (#1009,
`gemini-753f`), which needs only the real bound.
-/

open MeasureTheory MvPolynomial

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### A nonzero third-chaos polynomial has positive variance -/

private lemma eq_zero_of_C_mul_eq_zero {ι : Type*} {c : ℝ} (hc : c ≠ 0) {P : MvPolynomial ι ℝ}
    (h : C c * P = 0) : P = 0 := by
  have h' := congrArg (fun Q ↦ C c⁻¹ * Q) h
  simp only [mul_zero, ← mul_assoc, ← C_mul, inv_mul_cancel₀ hc, C_1, one_mul] at h'
  exact h'

/-- A real third-chaos polynomial with `E F² = 0` is zero: its kernel vanishes, so its third
derivatives vanish, and the eigenvalue equations `L ∂²F = -∂²F`, `L ∂F = -2 ∂F`, `L F = -3 F`
then kill the second derivatives, the first derivatives and `F` in turn. -/
lemma Chaos3.gE_sq_pos_of_ne_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    (hne : F ≠ 0) : 0 < gaussE d (F * F) := by
  have hker := hF.gE_sq_eq_kernel (gaussE_isGaussianExpectation d)
  refine lt_of_le_of_ne (gaussE_mul_self_nonneg F) fun h0 ↦ hne ?_
  have hnn : 0 ≤ ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 := by positivity
  have hsum : ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 = 0 := by
    linarith
  have h3 : ∀ i j k : Fin d, pderiv i (pderiv j (pderiv k F)) = 0 := by
    intro i j k
    have h1 : cubicKernel F i j k ^ 2
        ≤ ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 := by
      refine le_trans ?_ (Finset.single_le_sum (f := fun i ↦ ∑ j, ∑ k,
        cubicKernel F i j k ^ 2)
        (fun _ _ ↦ by positivity) (Finset.mem_univ i))
      refine le_trans ?_ (Finset.single_le_sum (f := fun j ↦ ∑ k,
        cubicKernel F i j k ^ 2)
        (fun _ _ ↦ by positivity) (Finset.mem_univ j))
      exact Finset.single_le_sum (f := fun k ↦ cubicKernel F i j k ^ 2)
        (fun _ _ ↦ by positivity) (Finset.mem_univ k)
    have hk0 : cubicKernel F i j k = 0 := by
      have := sq_nonneg (cubicKernel F i j k)
      exact pow_eq_zero_iff (two_ne_zero) |>.mp (by linarith)
    have hkern : kern F i j k = 0 := by
      unfold cubicKernel at hk0; linarith
    rw [hF.pderiv3_eq, hkern, map_zero]
  have h2 : ∀ j k : Fin d, pderiv j (pderiv k F) = 0 := by
    intro j k
    have e := hF.ouL_pderiv2 j k
    rw [ouL_apply] at e
    simp only [h3, map_zero, mul_zero, sub_zero, Finset.sum_const_zero] at e
    exact neg_eq_zero.mp e.symm
  have h1 : ∀ k : Fin d, pderiv k F = 0 := by
    intro k
    have e := hF.ouL_pderiv k
    rw [ouL_apply] at e
    simp only [h2, map_zero, mul_zero, sub_zero, Finset.sum_const_zero] at e
    refine eq_zero_of_C_mul_eq_zero (c := 2) two_ne_zero ?_
    rw [map_ofNat]
    exact neg_eq_zero.mp e.symm
  have e := hF.eig
  rw [ouL_apply] at e
  simp only [h1, map_zero, mul_zero, sub_zero, Finset.sum_const_zero] at e
  refine eq_zero_of_C_mul_eq_zero (c := 3) three_ne_zero ?_
  rw [map_ofNat]
  exact neg_eq_zero.mp e.symm

/-! ### The sharp real bound -/

/-- **Sharp `L¹`–`L²` inequality on the real third chaos, strict form**: every nonzero
`Chaos3 F` in any dimension satisfies `∫ |F| dγ_d < √(2/π) √(E F²)`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hne : F ≠ 0) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) := by
  have hpos := hF.gE_sq_pos_of_ne_zero hne
  exact Grothe.Chaos.Third.chaos3_l1_lt_sqrt_two_div_pi hF hpos

/-- **Sharp `L¹`–`L²` inequality on the real third chaos**: every `Chaos3 F` in any dimension
satisfies `∫ |F| dγ_d ≤ √(2/π) √(E F²)`. -/
theorem Chaos3.abs_first_moment_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F * F)) :=
  Grothe.Chaos.Third.chaos3_l1_le_sqrt_two_div_pi hF

/-! ### The sharp circular radius -/

/-- **Sharp radius of normalized circular cubics**: for `q = a + ib` with `Chaos3 a`,
`E a² = 1/2` and `Circular J a b` (any complex structure `J`), `E|q| = E √U < √π / 2`. -/
theorem first_moment_lt_sqrt_pi_div_two_unit {d : ℕ} (a b : MvPolynomial (Fin d) ℝ)
    (ha : Chaos3 a) (haa : ∫ x, eval x a ^ 2 ∂(stdGaussian d) = 1 / 2)
    {J : Fin d → Fin d → ℝ} (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √Real.pi / 2 := by
  have haa' : gaussE d (a * a) = 1 / 2 := by
    rw [gaussE_apply, ← haa]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by simp only [map_mul, sq])
  exact Grothe.Chaos.Third.integral_sqrt_radU_lt_sqrt_pi_div_two ha haa' hc

/-- Non-strict form of `first_moment_lt_sqrt_pi_div_two_unit`. -/
theorem first_moment_le_sqrt_pi_div_two_unit {d : ℕ} (a b : MvPolynomial (Fin d) ℝ)
    (ha : Chaos3 a) (haa : ∫ x, eval x a ^ 2 ∂(stdGaussian d) = 1 / 2)
    {J : Fin d → Fin d → ℝ} (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) ≤ √Real.pi / 2 :=
  (first_moment_lt_sqrt_pi_div_two_unit a b ha haa hc).le

/-- **Sharp radius of circular cubics, homogeneous strict form**: for `Chaos3 a`, `a ≠ 0` and
`Circular J a b`, `E √U < (√π / 2) √(E U)`, `U = a² + b²`. -/
theorem Circular.first_moment_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) (hne : a ≠ 0) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < (√Real.pi / 2) * √(gaussE d (radU a b)) := by
  have hE := gaussE_isGaussianExpectation d
  have hpos : 0 < gaussE d (a * a) := ha.gE_sq_pos_of_ne_zero hne
  have hU : gaussE d (radU a b) = 2 * gaussE d (a * a) := by
    unfold radU; rw [map_add, ← hc.gE_sq_eq hE]; ring
  set s : ℝ := √(2 * gaussE d (a * a)) with hs_def
  have hs_pos : 0 < s := Real.sqrt_pos.mpr (by linarith)
  have hs_sq : s ^ 2 = 2 * gaussE d (a * a) := Real.sq_sqrt (by linarith)
  set c : ℝ := s⁻¹ with hc_def
  have hc_pos : 0 < c := inv_pos.mpr hs_pos
  -- the rescaled pair `(c a, c b)` is a normalized circular cubic
  have hc' : Circular J (C c * a) (C c * b) :=
    { anti := hc.anti, sq_diag := hc.sq_diag, sq_off := hc.sq_off
      da := by
        rw [rotD_C_mul, hc.da, mul_neg]
      db := by
        rw [rotD_C_mul, hc.db] }
  have ha' : Chaos3 (C c * a) := ha.const_mul c
  have haa' : ∫ x, eval x (C c * a) ^ 2 ∂(stdGaussian d) = 1 / 2 := by
    have e : ∀ x, eval x (C c * a) ^ 2 = c ^ 2 * eval x (a * a) := fun x ↦ by
      simp only [map_mul, eval_C]; ring
    simp only [e]
    rw [integral_const_mul, ← gaussE_apply, hc_def, inv_pow, hs_sq]
    field_simp
  have hunit := first_moment_lt_sqrt_pi_div_two_unit _ _ ha' haa' hc'
  have hpt : ∀ x, √(eval x (radU (C c * a) (C c * b))) = c * √(eval x (radU a b)) := fun x ↦ by
    have e : eval x (radU (C c * a) (C c * b)) = c ^ 2 * eval x (radU a b) := by
      simp only [radU, map_add, map_mul, eval_C]; ring
    rw [e, Real.sqrt_mul (sq_nonneg c), Real.sqrt_sq hc_pos.le]
  simp only [hpt] at hunit
  rw [integral_const_mul] at hunit
  have hsU : √(gaussE d (radU a b)) = s := by rw [hU]
  rw [hsU]
  have h := mul_lt_mul_of_pos_left hunit hs_pos
  rw [← mul_assoc, hc_def, mul_inv_cancel₀ hs_pos.ne', one_mul] at h
  linarith

/-- **Sharp radius of circular cubics, homogeneous form**: for `Chaos3 a` and `Circular J a b`,
`E √U ≤ (√π / 2) √(E U)`, `U = a² + b²`. -/
theorem Circular.first_moment_le_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) ≤ (√Real.pi / 2) * √(gaussE d (radU a b)) := by
  by_cases hne : a = 0
  · have hb0 : b = 0 := by
      have hda := hc.da
      rw [hne, rotD_zero] at hda
      exact neg_eq_zero.mp hda.symm
    subst hne hb0
    simp [radU]
  · exact (hc.first_moment_lt_sqrt_pi_div_two ha hne).le

/-- `√π / 2 < 93/100`: the sharp radius is below the certified radius `0.93` that the row
certificates of the lower proof were designed for. -/
lemma sqrt_pi_div_two_lt_93 : √Real.pi / 2 < 93 / 100 := by
  have h : √Real.pi < 93 / 50 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by nlinarith [Real.pi_lt_d2])
  linarith

end

end Grothe.LowerAnalytic
