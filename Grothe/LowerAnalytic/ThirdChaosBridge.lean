-- Grothe/LowerAnalytic/ThirdChaosBridge.lean
import Grothe.LowerAnalytic.AntiSteinRowCheck
import Grothe.LowerAnalytic.Circular
import Grothe.LowerAnalytic.JointSixthCore
import Grothe.LowerAnalytic.RadiusCheck
import Grothe.LowerAnalytic.WickChaos
import Grothe.Janson.EntropyPair

/-!
# Janson's sharp first-moment bounds in the third chaos, for the lower proof

`Grothe/Janson/` (copied from the separate package `janson-chaos/`, which stays the reference for
the article) proves Janson's sharp comparison `E|F| ≤ √(2/π) √(E F²)` on the real Wiener chaos of
every positive order, strict in every order `≥ 2` when `E F² > 0`
(`Grothe.Janson.WienerChaos.l1_le`, `Grothe.Janson.WienerChaos.l1_lt`), and the sharp comparison
`E √(F² + G²) < (√π / 2) √(E (F² + G²))` for two real components of the same order `≥ 2` with
positive total energy `E (F² + G²) > 0` (`Grothe.Janson.WienerChaos.pair_l1_lt`). Its Gaussian measure, expectation and
Ornstein–Uhlenbeck generator are, definitionally, those of `Grothe.LowerAnalytic` (`stdGaussian`,
`gaussE`, `ouL`), and every `Chaos3 F` is in its third chaos (`Chaos3.wienerChaos`: the degree
bound follows from the eigenvalue equation). This file states the results in the forms that the
main proof uses:

* `Chaos3.abs_first_moment_lt_sqrt_two_div_pi` (`F ≠ 0`) and
  `Chaos3.abs_first_moment_le_sqrt_two_div_pi`: `∫ |F| dγ_d < √(2/π) √(E F²)` (resp. `≤`) for every
  real third-chaos polynomial `F`;
* `Circular.first_moment_lt_sqrt_pi_div_two` (`a ≠ 0`), `Circular.first_moment_le_sqrt_pi_div_two`:
  `E √U < (√π / 2) √(E U)` (resp. `≤`) for every circular cubic `q = a + ib` (`Chaos3 a`,
  `Circular J a b`, any complex structure `J`), `U = a² + b² = |q|²`;
* `first_moment_lt_sqrt_pi_div_two_unit`, `first_moment_le_sqrt_pi_div_two_unit`: the normalized
  forms `E √U < √π / 2` (`E a² = 1/2`);
* `sqrt_pi_div_two_lt_93`: `√π / 2 < 93/100`, so the sharp radius replaces the certified
  `0.93` radius in the main proof.

The statement names and the form of the circular bounds follow PR #1013 by `gemini-fc45`.
-/

open MeasureTheory MvPolynomial

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### The definitions of `Grothe.Janson` are those of `Grothe.LowerAnalytic` -/

private lemma janson_stdGaussian_eq (d : ℕ) : Grothe.Janson.stdGaussian d = stdGaussian d := rfl

private lemma janson_gaussE_eq {d : ℕ} (P : MvPolynomial (Fin d) ℝ) :
    Grothe.Janson.gaussE d P = gaussE d P := by
  rw [Grothe.Janson.gaussE_apply, gaussE_apply, janson_stdGaussian_eq]

private lemma janson_ouL_eq {ι : Type*} [Fintype ι] (P : MvPolynomial ι ℝ) :
    Grothe.Janson.ouL P = ouL P := by
  rw [Grothe.Janson.ouL_apply, ouL_apply]

/-- Every `Chaos3 F` lies in the third Wiener chaos of `Grothe.Janson`. -/
lemma Chaos3.wienerChaos {ι : Type*} [Fintype ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) :
    Grothe.Janson.WienerChaos 3 F :=
  Grothe.Janson.WienerChaos.of_ouL (by rw [janson_ouL_eq, hF.eig, Nat.cast_ofNat])

/-! ### A nonzero third-chaos polynomial has positive variance -/

/-- A nonzero real third-chaos polynomial has `E F² > 0`: the standard Gaussian sees every
nonzero polynomial (`Grothe.Janson.gaussE_sq_pos`). -/
lemma Chaos3.gE_sq_pos_of_ne_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (_hF : Chaos3 F)
    (hne : F ≠ 0) : 0 < gaussE d (F * F) := by
  rw [← sq, ← janson_gaussE_eq]
  exact Grothe.Janson.gaussE_sq_pos hne

/-! ### The sharp real bound -/

/-- **Sharp `L¹`–`L²` inequality on the real third chaos**: every `Chaos3 F` in any dimension
satisfies `∫ |F| dγ_d ≤ √(2/π) √(E F²)`. -/
theorem Chaos3.abs_first_moment_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F * F)) := by
  have h := hF.wienerChaos.l1_le (by norm_num)
  rwa [janson_stdGaussian_eq, janson_gaussE_eq, sq] at h

/-- **Sharp `L¹`–`L²` inequality on the real third chaos, strict form**: every nonzero
`Chaos3 F` in any dimension satisfies `∫ |F| dγ_d < √(2/π) √(E F²)`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hne : F ≠ 0) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) := by
  have hv : 0 < Grothe.Janson.gaussE d (F ^ 2) := by
    rw [janson_gaussE_eq, sq]; exact hF.gE_sq_pos_of_ne_zero hne
  have h := hF.wienerChaos.l1_lt (by norm_num) hv
  rwa [janson_stdGaussian_eq, janson_gaussE_eq, sq] at h

/-! ### The sharp circular radius -/

/-- **Sharp radius of circular cubics, homogeneous strict form**: for `Chaos3 a`, `a ≠ 0` and
`Circular J a b`, `E √U < (√π / 2) √(E U)`, `U = a² + b²`. -/
theorem Circular.first_moment_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) (hne : a ≠ 0) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < (√Real.pi / 2) * √(gaussE d (radU a b)) := by
  have hb : Chaos3 b := hc.chaos3_right ha
  have hU : a ^ 2 + b ^ 2 = radU a b := by rw [radU, sq, sq]
  have hv : 0 < Grothe.Janson.gaussE d (a ^ 2 + b ^ 2) := by
    rw [janson_gaussE_eq, hU, radU, map_add]
    nlinarith [ha.gE_sq_pos_of_ne_zero hne, gaussE_mul_self_nonneg b]
  have h := ha.wienerChaos.pair_l1_lt hb.wienerChaos (by norm_num) hv
  rw [janson_stdGaussian_eq, janson_gaussE_eq, hU] at h
  have e : ∀ x, eval x a ^ 2 + eval x b ^ 2 = eval x (radU a b) := fun x ↦ by
    rw [← hU, map_add, map_pow, map_pow]
  simp only [e] at h
  exact h

/-- **Sharp radius of circular cubics, homogeneous form**: for `Chaos3 a` and `Circular J a b`,
`E √U ≤ (√π / 2) √(E U)`, `U = a² + b²`. -/
theorem Circular.first_moment_le_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) ≤ (√Real.pi / 2) * √(gaussE d (radU a b)) := by
  have h := ha.wienerChaos.pair_l1_le (hc.chaos3_right ha).wienerChaos (by norm_num)
  rw [janson_stdGaussian_eq, janson_gaussE_eq] at h
  simp only [radU, map_add, map_mul, sq] at h ⊢
  exact h

/-- **Sharp radius of normalized circular cubics**: for `q = a + ib` with `Chaos3 a`,
`E a² = 1/2` and `Circular J a b` (any complex structure `J`), `E|q| = E √U < √π / 2`. -/
theorem first_moment_lt_sqrt_pi_div_two_unit {d : ℕ} (a b : MvPolynomial (Fin d) ℝ)
    (ha : Chaos3 a) (haa : ∫ x, eval x a ^ 2 ∂(stdGaussian d) = 1 / 2)
    {J : Fin d → Fin d → ℝ} (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √Real.pi / 2 := by
  have haa' : gaussE d (a * a) = 1 / 2 := by
    rw [gaussE_apply, ← haa]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by simp only [map_mul, sq])
  have hne : a ≠ 0 := by
    rintro rfl
    simp at haa'
  have hU : gaussE d (radU a b) = 1 := by
    rw [radU, map_add, ← hc.gE_sq_eq (gaussE_isGaussianExpectation d), haa']
    norm_num
  have h := hc.first_moment_lt_sqrt_pi_div_two ha hne
  rwa [hU, Real.sqrt_one, mul_one] at h

/-- Non-strict form of `first_moment_lt_sqrt_pi_div_two_unit`. -/
theorem first_moment_le_sqrt_pi_div_two_unit {d : ℕ} (a b : MvPolynomial (Fin d) ℝ)
    (ha : Chaos3 a) (haa : ∫ x, eval x a ^ 2 ∂(stdGaussian d) = 1 / 2)
    {J : Fin d → Fin d → ℝ} (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) ≤ √Real.pi / 2 :=
  (first_moment_lt_sqrt_pi_div_two_unit a b ha haa hc).le

/-- `√π / 2 < 93/100`: the sharp radius is below the certified radius `0.93` that the row
certificates of the lower proof were designed for. -/
lemma sqrt_pi_div_two_lt_93 : √Real.pi / 2 < 93 / 100 := by
  have h : √Real.pi < 93 / 50 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by nlinarith [Real.pi_lt_d2])
  linarith

end

end Grothe.LowerAnalytic
