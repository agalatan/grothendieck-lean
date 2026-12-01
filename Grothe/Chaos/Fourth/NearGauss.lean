import Grothe.Chaos.Fourth.NearGauss1D
import Grothe.Chaos.Fourth.WickProd
import Grothe.Chaos.Fourth.WickSixSym

/-!
# Near-Gaussian two-step Mehler–Stein resolvent on `V₄(ℝᵈ)` (`0 < s ≤ 1 / 66500`)

This module combines the 1D Mehler–Stein calculus and 3-tier dyadic certified kernel envelopes
of `Grothe/Chaos/Fourth/NearGauss1D.lean` with the contraction polytope, Wiener–Itô chaos-product
projections (`Grothe/Chaos/Fourth/WickProd.lean`), and the symmetric diagram sixth-cumulant bound
`Chaos4.sixth_cumulant_le_sym` (`Grothe/Chaos/Fourth/WickSixSym.lean`) to prove the strict Gaussian
`L¹` inequality throughout the near-Gaussian regime `0 < sParam F ≤ 1 / 66500`
(`> 3 / 200000 = sharpS0`):

1. **Clamped-`z` Fubini swap & `(1/4, 1/4, 1/2)` Hölder inequalities**
   (`integral_stdGaussian_intervalIntegral_swap`, `integral_max_sq_abs_eval_mul_le`): swaps
   `stdGaussian d` expectations with compact `[a, b]` `z`-integrals and proves polynomial `L²`,
   `L⁴`, and `(1/4, 1/4, 1/2)` Hölder bounds for `max (7 / 4) (F² - 7 / 4)` without `Lp` spaces.
2. **Two-step `Chaos4` Stein identity, `uTot4P` moments, & `max(7/4, F² - 7/4)` fourth moment**
   (`chaos4_two_step_stein`, `chaos4_eighth_moment_le_113`, `gE_max_seven_quarters_four_le`):
   establishes `gaussE d (F ^ 8) ≤ 113` and `∫ (max (7/4) (F² - 7/4))⁴ ≤ (274 / 100)⁴` across
   `sParam F ≤ 1 / 66500` via two exact rational SOS majorants.
3. **21-mode Ornstein–Uhlenbeck resolvent & `N → ∞` limit** (`chaos4_l1_sub_cGauss_le_two_step`):
   expands `-(1/4) E[steinPhi'Eps4 ε (F) uTot4P(F)]` across
   `(k, ℓ) ∈ {2, 4, 6} × {0, 2, 4, 6, 8, 10, 12}`, kills centered modes `ℓ ∈ {0, 8, 10, 12}` and
   off-diagonal chaos terms by Ornstein–Uhlenbeck orthogonality, and passes to `ε_N → 0`.
4. **25-slab stereographic Bernstein certificate** (`chaos4_l1_lt_sqrt_two_div_pi_of_s_le`):
   evaluates `checkNearGauss4QSlabs` in stereographic coordinates `(u, q)` using
   `Chaos4.sixth_cumulant_le_sym` to prove `∫ |F| < √(2 / π)` for all `sParam F ≤ 1 / 66500`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset Filter MeasureTheory MvPolynomial Real Set
open scoped Topology

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Clamped-`z` Fubini swap and polynomial `L²`/`L⁴`/`(1/4, 1/4, 1/2)` Hölder -/

/-- Swap `∫ ω ∂(stdGaussian d)` and `∫ z in a..b` (`a ≤ b`) for a function `H ω z` whose clamped
extension `(ω, z) ↦ H ω (max a (min b z))` is jointly continuous and polynomially bounded. -/
lemma integral_stdGaussian_intervalIntegral_swap {d : ℕ} {a b : ℝ} (hab : a ≤ b)
    {H : (Fin d → ℝ) → ℝ → ℝ} (Q : MvPolynomial (Fin d) ℝ) {C₀ : ℝ}
    (hcont : Continuous fun p : (Fin d → ℝ) × ℝ ↦ H p.1 (max a (min b p.2)))
    (hbnd : ∀ (ω : Fin d → ℝ) (z : ℝ), z ∈ Set.Icc a b → |H ω z| ≤ C₀ * eval ω Q) :
    ∫ ω, (∫ z in a..b, H ω z) ∂(stdGaussian d)
      = ∫ z in a..b, (∫ ω, H ω z ∂(stdGaussian d)) := by
  let zc (z : ℝ) : ℝ := max a (min b z)
  let Hc (ω : Fin d → ℝ) (z : ℝ) : ℝ := H ω (zc z)
  have hzc_mem : ∀ z : ℝ, zc z ∈ Set.Icc a b := fun z ↦
    ⟨le_max_left _ _, max_le hab (min_le_left _ _)⟩
  have hzc_eq : ∀ {z : ℝ}, z ∈ Set.Icc a b → zc z = z := fun hz ↦ by
    dsimp only [zc]; rw [min_eq_right hz.2, max_eq_right hz.1]
  let ν : Measure ℝ := MeasureTheory.volume.restrict (Set.Ioc a b)
  have : IsFiniteMeasure ν := ⟨by simp [ν, Real.volume_Ioc]⟩
  have hdom_int : Integrable (fun p : (Fin d → ℝ) × ℝ ↦ (C₀ * eval p.1 Q) * (1 : ℝ))
      ((stdGaussian d).prod ν) :=
    Integrable.mul_prod ((integrable_eval Q).const_mul C₀) (integrable_const (1 : ℝ))
  have hHc_int : Integrable (Function.uncurry Hc) ((stdGaussian d).prod ν) :=
    hdom_int.mono' hcont.aestronglyMeasurable (Eventually.of_forall fun p ↦ by
      rw [Real.norm_eq_abs, mul_one]
      exact hbnd p.1 (zc p.2) (hzc_mem p.2))
  have hswap := MeasureTheory.integral_integral_swap hHc_int
  have hlhs : (∫ ω, (∫ z in a..b, H ω z) ∂(stdGaussian d))
      = ∫ ω, (∫ z, Hc ω z ∂ν) ∂(stdGaussian d) := by
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    dsimp only
    rw [intervalIntegral.integral_of_le hab]
    exact setIntegral_congr_fun measurableSet_Ioc fun z hz ↦ by
      dsimp only [Hc]; rw [hzc_eq ⟨hz.1.le, hz.2⟩]
  have hrhs : (∫ z in a..b, (∫ ω, H ω z ∂(stdGaussian d)))
      = ∫ z, (∫ ω, Hc ω z ∂(stdGaussian d)) ∂ν := by
    rw [intervalIntegral.integral_of_le hab]
    refine setIntegral_congr_fun measurableSet_Ioc fun z hz ↦ ?_
    have hz' : zc z = z := hzc_eq ⟨hz.1.le, hz.2⟩
    simp_rw [Hc, hz']
  rw [hlhs, hrhs]
  exact hswap

/-- Polynomial `L¹` Cauchy–Schwarz: if `gaussE d (P²) ≤ U²` and `gaussE d (Q²) ≤ V²` (`U, V ≥ 0`),
then `∫ ω, |eval ω (P * Q)| ∂(stdGaussian d) ≤ U * V`. -/
lemma integral_abs_eval_mul_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {U V : ℝ}
    (hU : 0 ≤ U) (hV : 0 ≤ V)
    (hP : gaussE d (P ^ 2) ≤ U ^ 2) (hQ : gaussE d (Q ^ 2) ≤ V ^ 2) :
    ∫ ω, |eval ω (P * Q)| ∂(stdGaussian d) ≤ U * V := by
  set I := ∫ ω, |eval ω (P * Q)| ∂(stdGaussian d)
  have hε_all : ∀ ε : ℝ, 0 < ε → I ≤ (U + ε) * (V + ε) := fun ε hε ↦ by
    set U' := U + ε
    set V' := V + ε
    have hU' : 0 < U' := by dsimp only [U']; linarith
    have hV' : 0 < V' := by dsimp only [V']; linarith
    have hpt : ∀ ω : Fin d → ℝ,
        2 * U' * V' * |eval ω (P * Q)|
          ≤ V' ^ 2 * eval ω (P ^ 2) + U' ^ 2 * eval ω (Q ^ 2) := fun ω ↦ by
      rw [map_mul, abs_mul, map_pow, map_pow]
      nlinarith [sq_nonneg (V' * |eval ω P| - U' * |eval ω Q|), sq_abs (eval ω P),
        sq_abs (eval ω Q)]
    have hiL : Integrable (fun ω ↦ 2 * U' * V' * |eval ω (P * Q)|) (stdGaussian d) :=
      (integrable_eval (P * Q)).norm.const_mul (2 * U' * V')
    have hiR : Integrable (fun ω ↦ V' ^ 2 * eval ω (P ^ 2) + U' ^ 2 * eval ω (Q ^ 2))
        (stdGaussian d) :=
      ((integrable_eval (P ^ 2)).const_mul (V' ^ 2)).add
        ((integrable_eval (Q ^ 2)).const_mul (U' ^ 2))
    have hm := integral_mono hiL hiR hpt
    rw [integral_const_mul, integral_add ((integrable_eval (P ^ 2)).const_mul _)
      ((integrable_eval (Q ^ 2)).const_mul _), integral_const_mul, integral_const_mul,
      ← gaussE_apply, ← gaussE_apply] at hm
    have hsum : V' ^ 2 * gaussE d (P ^ 2) + U' ^ 2 * gaussE d (Q ^ 2) ≤ 2 * U' ^ 2 * V' ^ 2 := by
      have hUU' : U ^ 2 ≤ U' ^ 2 := by dsimp only [U']; nlinarith
      have hVV' : V ^ 2 ≤ V' ^ 2 := by dsimp only [V']; nlinarith
      nlinarith [mul_le_mul_of_nonneg_left hP (sq_nonneg V'),
        mul_le_mul_of_nonneg_left hQ (sq_nonneg U')]
    have hprod_pos : 0 < 2 * U' * V' := by positivity
    have hle : (2 * U' * V') * I ≤ (2 * U' * V') * (U' * V') := by linarith
    exact le_of_mul_le_mul_left hle hprod_pos
  by_contra hlt
  push Not at hlt
  set δ := I - U * V
  have hδ : 0 < δ := sub_pos.2 hlt
  set ε := min 1 (δ / (2 * (U + V + 1)))
  have hε_pos : 0 < ε := lt_min zero_lt_one (div_pos hδ (by positivity))
  have hε1 : ε ≤ 1 := min_le_left _ _
  have hε2 : ε ≤ δ / (2 * (U + V + 1)) := min_le_right _ _
  have hmul_ε : ε * (2 * (U + V + 1)) ≤ δ := (le_div_iff₀ (by positivity)).1 hε2
  have hbound := hε_all ε hε_pos
  have hε_sq : ε ^ 2 ≤ ε := by nlinarith
  nlinarith

lemma gE_mul_le_of_sq_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {U V : ℝ}
    (hU : 0 ≤ U) (hV : 0 ≤ V)
    (hP : gaussE d (P ^ 2) ≤ U ^ 2) (hQ : gaussE d (Q ^ 2) ≤ V ^ 2) :
    |gaussE d (P * Q)| ≤ U * V := by
  rw [gaussE_apply]
  exact abs_integral_le_integral_abs.trans (integral_abs_eval_mul_le P Q hU hV hP hQ)

/-- Binomial `L²` triangle inequality for `gaussE d`. -/
lemma gE_add_sq_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {a b : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hP : gaussE d (P ^ 2) ≤ a ^ 2) (hQ : gaussE d (Q ^ 2) ≤ b ^ 2) :
    gaussE d ((P + Q) ^ 2) ≤ (a + b) ^ 2 := by
  have hPQ := (le_abs_self _).trans (gE_mul_le_of_sq_le P Q ha hb hP hQ)
  have hexp : (P + Q) ^ 2 = P ^ 2 + 2 * (P * Q) + Q ^ 2 := by ring
  rw [hexp, map_add, map_add, ofNat_mul_apply]
  nlinarith

lemma gE_add3_sq_le {d : ℕ} (P Q R : MvPolynomial (Fin d) ℝ) {a b c : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (hP : gaussE d (P ^ 2) ≤ a ^ 2) (hQ : gaussE d (Q ^ 2) ≤ b ^ 2)
    (hR : gaussE d (R ^ 2) ≤ c ^ 2) :
    gaussE d ((P + Q + R) ^ 2) ≤ (a + b + c) ^ 2 :=
  gE_add_sq_le (P + Q) R (add_nonneg ha hb) hc (gE_add_sq_le P Q ha hb hP hQ) hR

/-- Binomial `L⁴` Minkowski inequality for `gaussE d` via polynomial Cauchy–Schwarz. -/
lemma gE_add_four_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {a b : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hP : gaussE d (P ^ 4) ≤ a ^ 4) (hQ : gaussE d (Q ^ 4) ≤ b ^ 4) :
    gaussE d ((P + Q) ^ 4) ≤ (a + b) ^ 4 := by
  have hP2 : gaussE d ((P ^ 2) ^ 2) ≤ (a ^ 2) ^ 2 := by
    simpa [show (P ^ 2) ^ 2 = P ^ 4 by ring, show (a ^ 2) ^ 2 = a ^ 4 by ring] using hP
  have hQ2 : gaussE d ((Q ^ 2) ^ 2) ≤ (b ^ 2) ^ 2 := by
    simpa [show (Q ^ 2) ^ 2 = Q ^ 4 by ring, show (b ^ 2) ^ 2 = b ^ 4 by ring] using hQ
  have h22_abs := gE_mul_le_of_sq_le (P ^ 2) (Q ^ 2) (sq_nonneg a) (sq_nonneg b) hP2 hQ2
  have h22 : gaussE d (P ^ 2 * Q ^ 2) ≤ a ^ 2 * b ^ 2 := (le_abs_self _).trans h22_abs
  have hPQ_sq : gaussE d ((P * Q) ^ 2) ≤ (a * b) ^ 2 := by simpa [mul_pow] using h22
  have h31 : gaussE d (P ^ 3 * Q) ≤ a ^ 3 * b := by
    rw [show P ^ 3 * Q = P ^ 2 * (P * Q) by ring, show a ^ 3 * b = a ^ 2 * (a * b) by ring]
    exact (le_abs_self _).trans
      (gE_mul_le_of_sq_le (P ^ 2) (P * Q) (sq_nonneg a) (mul_nonneg ha hb) hP2 hPQ_sq)
  have h13 : gaussE d (P * Q ^ 3) ≤ a * b ^ 3 := by
    rw [show P * Q ^ 3 = (P * Q) * Q ^ 2 by ring, show a * b ^ 3 = (a * b) * b ^ 2 by ring]
    exact (le_abs_self _).trans
      (gE_mul_le_of_sq_le (P * Q) (Q ^ 2) (mul_nonneg ha hb) (sq_nonneg b) hPQ_sq hQ2)
  have hexp : (P + Q) ^ 4 = P ^ 4 + C 4 * (P ^ 3 * Q) + C 6 * (P ^ 2 * Q ^ 2)
      + C 4 * (P * Q ^ 3) + Q ^ 4 := by simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply]
  linarith [show (a + b) ^ 4 = a ^ 4 + 4 * (a ^ 3 * b) + 6 * (a ^ 2 * b ^ 2)
    + 4 * (a * b ^ 3) + b ^ 4 by ring]

lemma gE_add3_four_le {d : ℕ} (P Q R : MvPolynomial (Fin d) ℝ) {a b c : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (hP : gaussE d (P ^ 4) ≤ a ^ 4) (hQ : gaussE d (Q ^ 4) ≤ b ^ 4)
    (hR : gaussE d (R ^ 4) ≤ c ^ 4) :
    gaussE d ((P + Q + R) ^ 4) ≤ (a + b + c) ^ 4 :=
  gE_add_four_le (P + Q) R (add_nonneg ha hb) hc (gE_add_four_le P Q ha hb hP hQ) hR

/-- `(1/4, 1/4, 1/2)` Hölder inequality for `max (7 / 4) (F(ω)² - 7 / 4)`: if
`∫ (max (7/4) (F² - 7/4))⁴ ≤ F8⁴`, `E[U⁴] ≤ U4⁴`, and `E[W²] ≤ W2²` (`F8, U4, W2 ≥ 0`), then
`∫ max (7/4) (F² - 7/4) · |U · W| ≤ F8 · U4 · W2`. -/
lemma integral_max_sq_abs_eval_mul_le {d : ℕ} (F U W : MvPolynomial (Fin d) ℝ) {F8 U4 W2 : ℝ}
    (hF8 : 0 ≤ F8) (hU4 : 0 ≤ U4) (hW2 : 0 ≤ W2)
    (hF : ∫ ω, (max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4)) ^ 4 ∂(stdGaussian d) ≤ F8 ^ 4)
    (hU : gaussE d (U ^ 4) ≤ U4 ^ 4)
    (hW : gaussE d (W ^ 2) ≤ W2 ^ 2) :
    ∫ ω, max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (U * W)| ∂(stdGaussian d)
      ≤ F8 * U4 * W2 := by
  let gF (ω : Fin d → ℝ) : ℝ := max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4)
  have hgF_cont : Continuous gF :=
    continuous_const.max (((continuous_eval F).pow 2).sub continuous_const)
  have hgF_nn : ∀ ω, 0 ≤ gF ω := fun _ ↦ (by norm_num : (0 : ℝ) ≤ 7 / 4).trans (le_max_left _ _)
  have hgF_ub : ∀ ω, gF ω ≤ 7 / 4 + eval ω F ^ 2 := fun ω ↦
    max_le (by linarith [sq_nonneg (eval ω F)]) (by linarith)
  have hi_lhs : Integrable (fun ω ↦ gF ω * |eval ω (U * W)|) (stdGaussian d) := by
    refine (integrable_eval ((C (7 / 4) + F ^ 2) * (U * W))).norm.mono'
      (hgF_cont.mul (continuous_eval (U * W)).abs).aestronglyMeasurable
      (Eventually.of_forall fun ω ↦ ?_)
    have hnn : 0 ≤ gF ω * |eval ω (U * W)| := mul_nonneg (hgF_nn ω) (abs_nonneg _)
    have h1 : 0 ≤ (7 / 4 : ℝ) + eval ω F ^ 2 := by positivity
    rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg hnn,
      map_mul (eval ω) (C (7 / 4) + F ^ 2), abs_mul, map_add, eval_C, map_pow, abs_of_nonneg h1]
    exact mul_le_mul_of_nonneg_right (hgF_ub ω) (abs_nonneg _)
  have hi_g4 : Integrable (fun ω ↦ (gF ω) ^ 4) (stdGaussian d) := by
    refine integrable_of_abs_le_eval (hgF_cont.pow 4).aestronglyMeasurable
      ((C (7 / 4) + F ^ 2) ^ 4) fun ω ↦ ?_
    rw [abs_of_nonneg (pow_nonneg (hgF_nn ω) 4)]
    exact (pow_le_pow_left₀ (hgF_nn ω) (hgF_ub ω) 4).trans_eq
      (by simp only [map_pow, map_add, eval_C])
  set I := ∫ ω, gF ω * |eval ω (U * W)| ∂(stdGaussian d)
  have hε_all : ∀ ε : ℝ, 0 < ε → I ≤ (F8 + ε) * (U4 + ε) * (W2 + ε) := fun ε hε ↦ by
    set X := F8 + ε
    set Y := U4 + ε
    set Z := W2 + ε
    have hX : 0 < X := by dsimp only [X]; linarith
    have hY : 0 < Y := by dsimp only [Y]; linarith
    have hZ : 0 < Z := by dsimp only [Z]; linarith
    have hpt : ∀ ω : Fin d → ℝ,
        (4 * X ^ 3 * Y ^ 3 * Z) * (gF ω * |eval ω (U * W)|)
          ≤ Y ^ 4 * Z ^ 2 * (gF ω) ^ 4 + X ^ 4 * Z ^ 2 * eval ω (U ^ 4)
            + 2 * X ^ 4 * Y ^ 4 * eval ω (W ^ 2) := fun ω ↦ by
      rw [map_mul, abs_mul, map_pow, map_pow]
      set g := gF ω
      set u := |eval ω U|
      set w := |eval ω W|
      have hu4 : eval ω U ^ 4 = u ^ 4 := by
        dsimp only [u]
        calc eval ω U ^ 4 = (eval ω U ^ 2) ^ 2 := by ring
          _ = (|eval ω U| ^ 2) ^ 2 := by rw [sq_abs]
          _ = |eval ω U| ^ 4 := by ring
      have hw2 : eval ω W ^ 2 = w ^ 2 := (sq_abs _).symm
      rw [hu4, hw2]
      have hdiff : Y ^ 4 * Z ^ 2 * g ^ 4 + X ^ 4 * Z ^ 2 * u ^ 4 + 2 * X ^ 4 * Y ^ 4 * w ^ 2
            - (4 * X ^ 3 * Y ^ 3 * Z) * (g * (u * w))
          = Z ^ 2 * (Y ^ 2 * g ^ 2 - X ^ 2 * u ^ 2) ^ 2
            + 2 * X ^ 2 * Y ^ 2 * (Z * g * u - X * Y * w) ^ 2 := by ring
      have hnn : 0 ≤ Z ^ 2 * (Y ^ 2 * g ^ 2 - X ^ 2 * u ^ 2) ^ 2
          + 2 * X ^ 2 * Y ^ 2 * (Z * g * u - X * Y * w) ^ 2 := by positivity
      linarith
    have hiR1 := hi_g4.const_mul (Y ^ 4 * Z ^ 2)
    have hiR2 := (integrable_eval (U ^ 4)).const_mul (X ^ 4 * Z ^ 2)
    have hiR3 := (integrable_eval (W ^ 2)).const_mul (2 * X ^ 4 * Y ^ 4)
    have hm := integral_mono (hi_lhs.const_mul (4 * X ^ 3 * Y ^ 3 * Z))
      ((hiR1.fun_add hiR2).fun_add hiR3) hpt
    rw [integral_const_mul, integral_add (hiR1.fun_add hiR2) hiR3, integral_add hiR1 hiR2,
      integral_const_mul, integral_const_mul, integral_const_mul,
      ← gaussE_apply, ← gaussE_apply] at hm
    have hFX : ∫ ω, (gF ω) ^ 4 ∂(stdGaussian d) ≤ X ^ 4 :=
      hF.trans (pow_le_pow_left₀ hF8 (by dsimp only [X]; linarith) 4)
    have hUY : gaussE d (U ^ 4) ≤ Y ^ 4 :=
      hU.trans (pow_le_pow_left₀ hU4 (by dsimp only [Y]; linarith) 4)
    have hWZ : gaussE d (W ^ 2) ≤ Z ^ 2 :=
      hW.trans (pow_le_pow_left₀ hW2 (by dsimp only [Z]; linarith) 2)
    have hsum : Y ^ 4 * Z ^ 2 * (∫ ω, (gF ω) ^ 4 ∂(stdGaussian d))
          + X ^ 4 * Z ^ 2 * gaussE d (U ^ 4) + 2 * X ^ 4 * Y ^ 4 * gaussE d (W ^ 2)
        ≤ (4 * X ^ 3 * Y ^ 3 * Z) * (X * Y * Z) := by
      have m1 := mul_le_mul_of_nonneg_left hFX (by positivity : 0 ≤ Y ^ 4 * Z ^ 2)
      have m2 := mul_le_mul_of_nonneg_left hUY (by positivity : 0 ≤ X ^ 4 * Z ^ 2)
      have m3 := mul_le_mul_of_nonneg_left hWZ (by positivity : 0 ≤ 2 * X ^ 4 * Y ^ 4)
      linarith [show Y ^ 4 * Z ^ 2 * X ^ 4 + X ^ 4 * Z ^ 2 * Y ^ 4 + 2 * X ^ 4 * Y ^ 4 * Z ^ 2
        = (4 * X ^ 3 * Y ^ 3 * Z) * (X * Y * Z) by ring]
    exact le_of_mul_le_mul_left (hm.trans hsum) (by positivity : 0 < 4 * X ^ 3 * Y ^ 3 * Z)
  have ht0 : Tendsto (fun n : ℕ ↦ 1 / ((n : ℝ) + 1)) atTop (nhds 0) := by
    have h1 : Tendsto (fun n : ℕ ↦ (n : ℝ) + 1) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    simpa [one_div, Function.comp_def] using tendsto_inv_atTop_zero.comp h1
  have ht_prod : Tendsto (fun n : ℕ ↦
      (F8 + 1 / ((n : ℝ) + 1)) * (U4 + 1 / ((n : ℝ) + 1)) * (W2 + 1 / ((n : ℝ) + 1)))
      atTop (nhds (F8 * U4 * W2)) := by
    have hc : Continuous fun x : ℝ ↦ (F8 + x) * (U4 + x) * (W2 + x) := by fun_prop
    simpa only [Function.comp_def, add_zero] using (hc.tendsto 0).comp ht0
  exact le_of_tendsto_of_tendsto' tendsto_const_nhds ht_prod fun n ↦ hε_all _ (by positivity)

/-! ### Section 2: Two-step `Chaos4` Stein identity, `uTot4P` moments, and higher moments -/

lemma eval_four_tau1_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (ω : Fin d → ℝ) :
    4 * eval ω (tau1 F) = 4 + eval ω (uTot4P F) := by
  have h1 : gaussE d (F * F) = 1 := by rwa [← sq]
  unfold uTot4P
  simp only [h1, map_mul, map_sub, map_ofNat, map_one]
  ring

/-- **Two-step Gaussian Stein identity on `Chaos4`**: for `Chaos4 F` with `gaussE d (F ^ 2) = 1`,
any polynomial `W` with `ouL W = -m W`, and `C²` polynomially bounded `g`,
`E[(g''(F) - F g'(F) + (m/4) g(F)) W] = -(1/4) E[g''(F) uTot4P(F) W]`. -/
theorem chaos4_two_step_stein {d : ℕ} {F W : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) {m : ℝ}
    (houW : ouL W = -(C m * W))
    {g g' g'' : ℝ → ℝ} {M₁ M₂ : ℝ} {k₁ k₂ : ℕ}
    (hg : PolyBoundC1 g g' M₁ k₁) (hg' : PolyBoundC1 g' g'' M₂ k₂) :
    ∫ ω, (g'' (eval ω F) - eval ω F * g' (eval ω F) + (m / 4) * g (eval ω F)) * eval ω W
        ∂(stdGaussian d)
      = -(1 / 4) * ∫ ω, g'' (eval ω F) * eval ω (uTot4P F) * eval ω W ∂(stdGaussian d) := by
  have hA := hg'.chaos4_stein_F hF.eig W
  have hB := hg.stein_ouL F W
  have hiA : Integrable (fun ω ↦
      ((4 * eval ω (tau1 F) * g'' (eval ω F) - 4 * eval ω F * g' (eval ω F)) * eval ω W
        + eval ω (gam F W) * g' (eval ω F))) (stdGaussian d) := by
    have h1 : Integrable (fun ω ↦ eval ω (4 * tau1 F * W) * g'' (eval ω F)
        - eval ω (4 * F * W) * g' (eval ω F)
        + eval ω (gam F W) * g' (eval ω F)) (stdGaussian d) :=
      ((hg'.integrable' (4 * tau1 F * W) F).sub (hg'.integrable (4 * F * W) F)).add
        (hg'.integrable (gam F W) F)
    exact h1.congr (Eventually.of_forall fun ω ↦ by simp only [map_mul, map_ofNat]; ring)
  have hiB : Integrable (fun ω ↦ eval ω (gam F W) * g' (eval ω F)
      + eval ω (ouL W) * g (eval ω F)) (stdGaussian d) :=
    (hg'.integrable (gam F W) F).add (hg.integrable (ouL W) F)
  have hiL : Integrable (fun ω ↦
      (g'' (eval ω F) - eval ω F * g' (eval ω F) + (m / 4) * g (eval ω F)) * eval ω W)
      (stdGaussian d) := by
    have h1 : Integrable (fun ω ↦ eval ω W * g'' (eval ω F)
        - eval ω (F * W) * g' (eval ω F)
        + (m / 4) * (eval ω W * g (eval ω F))) (stdGaussian d) :=
      ((hg'.integrable' W F).sub (hg'.integrable (F * W) F)).add
        ((hg.integrable W F).const_mul (m / 4))
    exact h1.congr (Eventually.of_forall fun ω ↦ by simp only [map_mul]; ring)
  have hiR : Integrable (fun ω ↦ g'' (eval ω F) * eval ω (uTot4P F) * eval ω W)
      (stdGaussian d) :=
    (hg'.integrable' (uTot4P F * W) F).congr (Eventually.of_forall fun ω ↦ by
      simp only [map_mul]; ring)
  have hdiff : ∫ ω, (4 * ((g'' (eval ω F) - eval ω F * g' (eval ω F)
          + (m / 4) * g (eval ω F)) * eval ω W)
        + g'' (eval ω F) * eval ω (uTot4P F) * eval ω W) ∂(stdGaussian d) = 0 := by
    have hsub := integral_sub hiA hiB
    rw [hA, hB, sub_zero] at hsub
    refine Eq.trans (integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)) hsub
    have htau := eval_four_tau1_eq hunit ω
    have hou : eval ω (ouL W) = -m * eval ω W := by
      rw [houW]; simp only [map_neg, map_mul, eval_C]; ring
    rw [hou]
    linear_combination -htau * g'' (eval ω F) * eval ω W
  rw [integral_add (hiL.const_mul 4) hiR, integral_const_mul] at hdiff
  linarith

/-- First-step Stein identity for `∫ |F| - cGauss` via `steinPhi`, and `N → ∞` limit along
`ε_N = 1 / (N + 262144)`. -/
lemma chaos4_l1_sub_cGauss_tendsto {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    Tendsto (fun N : ℕ ↦
        -(1 / 4) * ∫ ω, steinPhi'Eps4 (1 / ((N : ℝ) + 262144)) (eval ω F) * eval ω (uTot4P F)
          ∂(stdGaussian d))
      atTop (nhds ((∫ ω, |eval ω F| ∂(stdGaussian d)) - cGauss)) := by
  have hst := polyBoundC1_steinPhi.chaos4_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hi_abs : Integrable (fun ω ↦ |eval ω F|) (stdGaussian d) :=
    (integrable_eval F).norm
  have hi_sub : Integrable (fun ω ↦ |eval ω F| - cGauss) (stdGaussian d) :=
    hi_abs.sub (integrable_const cGauss)
  have hi_u : Integrable (fun ω ↦ steinPhi' (eval ω F) * eval ω (uTot4P F)) (stdGaussian d) :=
    (polyBoundC1_steinPhi.integrable' (uTot4P F) F).congr
      (Eventually.of_forall fun ω ↦ mul_comm _ _)
  have hpt : ∀ ω : Fin d → ℝ,
      4 * eval ω (tau1 F) * steinPhi' (eval ω F) - 4 * eval ω F * steinPhi (eval ω F)
        = 4 * (|eval ω F| - cGauss) + steinPhi' (eval ω F) * eval ω (uTot4P F) := fun ω ↦ by
    have htau := eval_four_tau1_eq hunit ω
    have hode : steinPhi' (eval ω F) - eval ω F * steinPhi (eval ω F)
        = |eval ω F| - cGauss := by unfold steinPhi'; ring
    linear_combination htau * steinPhi' (eval ω F) + 4 * hode
  simp_rw [hpt] at hst
  have hprob : (stdGaussian d).real Set.univ = 1 := by simp
  rw [integral_add (hi_sub.const_mul 4) hi_u, integral_const_mul,
    integral_sub hi_abs (integrable_const cGauss), integral_const, hprob, one_smul] at hst
  have hexact : (∫ ω, |eval ω F| ∂(stdGaussian d)) - cGauss
      = -(1 / 4) * ∫ ω, steinPhi' (eval ω F) * eval ω (uTot4P F) ∂(stdGaussian d) := by
    linarith
  rw [hexact]
  refine Filter.Tendsto.const_mul (-(1 / 4)) ?_
  refine tendsto_integral_of_dominated_convergence
    (bound := fun ω ↦ cGauss * |eval ω (uTot4P F)|) ?_ ?_ ?_ ?_
  · intro N
    have hε0 : (0 : ℝ) < 1 / ((N : ℝ) + 262144) := by positivity
    have hε1 : (1 / ((N : ℝ) + 262144) : ℝ) < 1 / 2 := by
      rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
      linarith [Nat.cast_nonneg (α := ℝ) N]
    exact (((continuous_steinPhi'Eps4 hε0 hε1).comp (continuous_eval F)).mul
      (continuous_eval (uTot4P F))).aestronglyMeasurable
  · exact (integrable_eval (uTot4P F)).norm.const_mul cGauss
  · intro N
    have hε0 : (0 : ℝ) < 1 / ((N : ℝ) + 262144) := by positivity
    have hε1 : (1 / ((N : ℝ) + 262144) : ℝ) < 1 / 2 := by
      rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
      linarith [Nat.cast_nonneg (α := ℝ) N]
    exact Eventually.of_forall fun ω ↦ by
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul_of_nonneg_right (abs_steinPhi'Eps4_le hε0 hε1 (eval ω F)) (abs_nonneg _)
  · exact Eventually.of_forall fun ω ↦ (tendsto_steinPhi'Eps4 (eval ω F)).mul_const _

lemma Chaos4.gE_uTot4P_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gaussE d (uTot4P F) = 0 := by
  have hE := gaussE_isGaussianExpectation d
  have z2 : gaussE d (u2cP F) = 0 := by
    simpa [uMode4P] using gE_eq_zero_of_ouL hE (hF.ouL_uMode4P 2) (by norm_num)
  have z4 : gaussE d (u4cP F) = 0 := by
    simpa [uMode4P] using gE_eq_zero_of_ouL hE (hF.ouL_uMode4P 4) (by norm_num)
  have z6 : gaussE d (u6cP F) = 0 := by
    simpa [uMode4P] using gE_eq_zero_of_ouL hE (hF.ouL_uMode4P 6) (by norm_num)
  rw [uTot4P_eq_sum, map_add, map_add, z2, z4, z6, add_zero, add_zero]

lemma Chaos4.gE_uTot4P_sq_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gaussE d (uTot4P F ^ 2) = 9 * a1Param F + 4 * a2Param F + a3Param F := by
  have hE := gaussE_isGaussianExpectation d
  have o24 : gaussE d (u2cP F * u4cP F) = 0 := by
    simpa [uMode4P] using gE_orthog_of_ouL hE (hF.ouL_uMode4P 2) (hF.ouL_uMode4P 4) (by norm_num)
  have o26 : gaussE d (u2cP F * u6cP F) = 0 := by
    simpa [uMode4P] using gE_orthog_of_ouL hE (hF.ouL_uMode4P 2) (hF.ouL_uMode4P 6) (by norm_num)
  have o46 : gaussE d (u4cP F * u6cP F) = 0 := by
    simpa [uMode4P] using gE_orthog_of_ouL hE (hF.ouL_uMode4P 4) (hF.ouL_uMode4P 6) (by norm_num)
  have hexp : uTot4P F ^ 2
      = u2cP F ^ 2 + u4cP F ^ 2 + u6cP F ^ 2
        + C 2 * (u2cP F * u4cP F + u2cP F * u6cP F + u4cP F * u6cP F) := by
    rw [uTot4P_eq_sum]; simp only [map_ofNat]; ring
  rw [hexp, map_add, map_add, map_add, C_mul_apply, map_add, map_add, o24, o26, o46,
    gE_u2cP_sq, gE_u4cP_sq, gE_u6cP_sq]
  ring

lemma Chaos4.gE_uTot4P_sq_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (hunit : gaussE d (F ^ 2) = 1) :
    gaussE d (uTot4P F ^ 2) ≤ (2 * √(sParam F)) ^ 2 := by
  have hs_pos : 0 < sParam F := by
    have hp := hF.fourth_cumulant_pos (by rw [hunit]; norm_num)
    rw [hunit] at hp; unfold sParam; linarith
  obtain ⟨_, _, ha2_nn, _, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  have hseq := sParam_eq hF hunit
  rw [hF.gE_uTot4P_sq_eq, mul_pow, Real.sq_sqrt hs_pos.le]
  linarith

lemma Chaos4.gE_h2_mul_uTot4P {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    gaussE d ((F ^ 2 - 1) * uTot4P F) = (4 / 3) * sParam F := by
  have hg : PolyBoundC1 (fun x : ℝ ↦ x ^ 3 / 3 - x) (fun x : ℝ ↦ x ^ 2 - 1) 2 2 := by
    refine ⟨fun t ↦ ?_, by norm_num, fun t ↦ ?_, fun t ↦ ?_⟩
    · exact (((hasDerivAt_pow 3 t).div_const 3).sub (hasDerivAt_id' t)).congr_deriv
        (by push_cast; ring)
    · have : t ^ (2 * 2) = t ^ 4 := rfl
      rw [this, abs_le]
      by_cases h1 : |t| ≤ 1
      · have ht1 : -1 ≤ t ∧ t ≤ 1 := abs_le.1 h1
        have ht3 : -1 ≤ t ^ 3 ∧ t ^ 3 ≤ 1 :=
          ⟨by nlinarith [sq_nonneg t], by nlinarith [sq_nonneg t]⟩
        constructor <;> nlinarith [Even.pow_nonneg (by decide : Even 4) t]
      · push Not at h1
        have ht4 : |t| ^ 3 ≤ t ^ 4 := by
          have h4 : |t| ^ 4 = t ^ 4 := by
            calc |t| ^ 4 = (|t| ^ 2) ^ 2 := by ring
              _ = t ^ 4 := by rw [sq_abs]; ring
          rw [← h4]; nlinarith [pow_nonneg (abs_nonneg t) 3]
        have ht3_le : |t ^ 3| ≤ t ^ 4 := by rwa [abs_pow]
        have ht_le : |t| ≤ 1 + t ^ 4 := by
          rw [abs_le]
          constructor <;> nlinarith [sq_nonneg (t - 1), sq_nonneg (t + 1), sq_nonneg (t ^ 2)]
        constructor <;> linarith [le_abs_self (t ^ 3), neg_abs_le (t ^ 3),
          le_abs_self t, neg_abs_le t]
    · have : t ^ (2 * 2) = t ^ 4 := rfl
      rw [this, abs_le]
      constructor <;> nlinarith [sq_nonneg (t ^ 2 - 1), sq_nonneg t]
  have hst := hg.chaos4_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hcongr : (∫ ω, (4 * eval ω (tau1 F) * (eval ω F ^ 2 - 1)
          - 4 * eval ω F * (eval ω F ^ 3 / 3 - eval ω F)) ∂(stdGaussian d))
      = gaussE d (C (-4 / 3) * F ^ 4 + C 8 * F ^ 2 - C 4 * 1 + (F ^ 2 - 1) * uTot4P F) := by
    rw [gaussE_apply]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    have htau := eval_four_tau1_eq hunit ω
    simp only [map_add, map_sub, map_mul, map_pow, map_one, eval_C]
    linear_combination (eval ω F ^ 2 - 1) * htau
  rw [hcongr] at hst
  have hexp : gaussE d (C (-4 / 3) * F ^ 4 + C 8 * F ^ 2 - C 4 * 1 + (F ^ 2 - 1) * uTot4P F)
      = (-4 / 3) * gaussE d (F ^ 4) + 8 * gaussE d (F ^ 2) - 4 * gaussE d 1
        + gaussE d ((F ^ 2 - 1) * uTot4P F) := by
    simp only [map_add, map_sub, C_mul_apply]
  have h1 : gaussE d 1 = 1 := (gaussE_isGaussianExpectation d).one
  rw [hexp, hunit, h1] at hst
  unfold sParam; linarith

lemma Chaos4.gE_h4_mul_uTot4P {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    gaussE d ((F ^ 4 - 6 * F ^ 2 + 3) * uTot4P F)
      = (4 / 5) * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) := by
  have hg : PolyBoundC1 (fun x : ℝ ↦ x ^ 5 / 5 - 2 * x ^ 3 + 3 * x)
      (fun x : ℝ ↦ x ^ 4 - 6 * x ^ 2 + 3) 10 3 := by
    refine ⟨fun t ↦ ?_, by norm_num, fun t ↦ ?_, fun t ↦ ?_⟩
    · exact ((((hasDerivAt_pow 5 t).div_const 5).sub ((hasDerivAt_pow 3 t).const_mul 2)).add
        ((hasDerivAt_id' t).const_mul 3)).congr_deriv (by push_cast; ring)
    · have : t ^ (2 * 3) = t ^ 6 := rfl
      rw [this]
      have ht6_nn : 0 ≤ t ^ 6 := Even.pow_nonneg (by decide) t
      have hp : |t| ≤ 1 + t ^ 6 ∧ |t ^ 3| ≤ 1 + t ^ 6 ∧ |t ^ 5| ≤ 1 + t ^ 6 := by
        by_cases h1 : |t| ≤ 1
        · exact ⟨h1.trans (by linarith),
            (abs_pow t 3).trans_le ((pow_le_one₀ (abs_nonneg t) h1).trans (by linarith)),
            (abs_pow t 5).trans_le ((pow_le_one₀ (abs_nonneg t) h1).trans (by linarith))⟩
        · push Not at h1
          have h6_abs : |t| ^ 6 = t ^ 6 := by
            calc |t| ^ 6 = (|t| ^ 2) ^ 3 := by ring
              _ = t ^ 6 := by rw [sq_abs]; ring
          have hle1 : |t| ≤ |t| ^ 6 := by
            have h2 : 1 ≤ |t| ^ 5 := one_le_pow₀ h1.le
            nlinarith
          have hle3 : |t| ^ 3 ≤ |t| ^ 6 := by
            have h3 : 1 ≤ |t| ^ 3 := one_le_pow₀ h1.le
            nlinarith
          have hle5 : |t| ^ 5 ≤ |t| ^ 6 := by nlinarith [pow_nonneg (abs_nonneg t) 5]
          rw [h6_abs] at hle1 hle3 hle5
          exact ⟨hle1.trans (by linarith), (abs_pow t 3).trans_le (hle3.trans (by linarith)),
            (abs_pow t 5).trans_le (hle5.trans (by linarith))⟩
      rw [abs_le]
      constructor <;> linarith [le_abs_self (t ^ 5), neg_abs_le (t ^ 5),
        le_abs_self (t ^ 3), neg_abs_le (t ^ 3), le_abs_self t, neg_abs_le t, hp.1, hp.2.1, hp.2.2]
    · have : t ^ (2 * 3) = t ^ 6 := rfl
      rw [this]
      have ht2 : t ^ 2 ≤ 1 + t ^ 6 := by
        nlinarith [sq_nonneg (t ^ 3 - t), sq_nonneg (t ^ 2 - 1),
          Even.pow_nonneg (by decide : Even 6) t]
      have ht4 : t ^ 4 ≤ 1 + t ^ 6 := by
        nlinarith [sq_nonneg (t ^ 3 - t), sq_nonneg (t ^ 2 - 1),
          Even.pow_nonneg (by decide : Even 6) t]
      rw [abs_le]
      constructor <;> linarith [sq_nonneg t, Even.pow_nonneg (by decide : Even 4) t,
        Even.pow_nonneg (by decide : Even 6) t]
  have hst := hg.chaos4_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hcongr : (∫ ω, (4 * eval ω (tau1 F) * (eval ω F ^ 4 - 6 * eval ω F ^ 2 + 3)
          - 4 * eval ω F * (eval ω F ^ 5 / 5 - 2 * eval ω F ^ 3 + 3 * eval ω F)) ∂(stdGaussian d))
      = gaussE d (C (-4 / 5) * F ^ 6 + C 12 * F ^ 4 - C 36 * F ^ 2 + C 12 * 1
          + (F ^ 4 - 6 * F ^ 2 + 3) * uTot4P F) := by
    rw [gaussE_apply]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    have htau := eval_four_tau1_eq hunit ω
    simp only [map_add, map_sub, map_mul, map_pow, map_ofNat, map_one, eval_C]
    linear_combination (eval ω F ^ 4 - 6 * eval ω F ^ 2 + 3) * htau
  rw [hcongr] at hst
  have hexp : gaussE d (C (-4 / 5) * F ^ 6 + C 12 * F ^ 4 - C 36 * F ^ 2 + C 12 * 1
        + (F ^ 4 - 6 * F ^ 2 + 3) * uTot4P F)
      = (-4 / 5) * gaussE d (F ^ 6) + 12 * gaussE d (F ^ 4) - 36 * gaussE d (F ^ 2)
        + 12 * gaussE d 1 + gaussE d ((F ^ 4 - 6 * F ^ 2 + 3) * uTot4P F) := by
    simp only [map_add, map_sub, C_mul_apply]
  have h1 : gaussE d 1 = 1 := (gaussE_isGaussianExpectation d).one
  rw [hexp, hunit, h1] at hst
  linarith

/-- Exact Stein eighth-moment identity `E[F⁸] = 7 E[F⁶] + (7 / 4) E[F⁶ uTot4P]` on `Chaos4`. -/
lemma Chaos4.gE_pow8_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    gaussE d (F ^ 8) = 7 * gaussE d (F ^ 6) + (7 / 4) * gaussE d (F ^ 6 * uTot4P F) := by
  have hg : PolyBoundC1 (fun x : ℝ ↦ x ^ 7 / 7) (fun x : ℝ ↦ x ^ 6) 1 4 := by
    refine ⟨fun t ↦ ?_, by norm_num, fun t ↦ ?_, fun t ↦ ?_⟩
    · exact ((hasDerivAt_pow 7 t).div_const 7).congr_deriv (by push_cast; ring)
    · have : t ^ (2 * 4) = t ^ 8 := rfl
      rw [this]
      have ht8_nn : 0 ≤ t ^ 8 := Even.pow_nonneg (by decide) t
      have ht7_le : |t ^ 7| ≤ 1 + t ^ 8 := by
        rw [abs_pow]
        by_cases h1 : |t| ≤ 1
        · exact (pow_le_one₀ (abs_nonneg t) h1).trans (by linarith)
        · push Not at h1
          have h8 : |t| ^ 8 = t ^ 8 := by
            calc |t| ^ 8 = (|t| ^ 2) ^ 4 := by ring
              _ = t ^ 8 := by rw [sq_abs]; ring
          have h78 : |t| ^ 7 ≤ t ^ 8 := by rw [← h8]; nlinarith [pow_nonneg (abs_nonneg t) 7]
          linarith
      rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 7)]
      linarith
    · have : t ^ (2 * 4) = t ^ 8 := rfl
      rw [this, abs_of_nonneg (Even.pow_nonneg (by decide : Even 6) t)]
      nlinarith [sq_nonneg (t ^ 4 - t ^ 2), sq_nonneg (t ^ 2 - 1),
        Even.pow_nonneg (by decide : Even 8) t]
  have hst := hg.chaos4_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hcongr : (∫ ω, (4 * eval ω (tau1 F) * eval ω F ^ 6
          - 4 * eval ω F * (eval ω F ^ 7 / 7)) ∂(stdGaussian d))
      = gaussE d (C (-4 / 7) * F ^ 8 + C 4 * F ^ 6 + F ^ 6 * uTot4P F) := by
    rw [gaussE_apply]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    have htau := eval_four_tau1_eq hunit ω
    simp only [map_add, map_mul, map_pow, eval_C]
    linear_combination eval ω F ^ 6 * htau
  rw [hcongr, map_add, map_add, C_mul_apply, C_mul_apply] at hst
  linarith

private lemma chaos4_sixth_and_uTot4_bounds {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500) :
    gaussE d (F ^ 6) ≤ 1501 / 100 ∧ gaussE d (uTot4P F ^ 4) ≤ (103 / 1000 : ℝ) ^ 4 := by
  obtain ⟨ha1_nn, _, ha2_nn, _, ha3_nn, ha3_le10⟩ := a_polytope_bounds hF hunit
  have hseq := sParam_eq hF hunit
  have hn3_le : n3Param F ≤ 1 / 8000 := by unfold n3Param; linarith
  have hn2_le : n2Param F ≤ 1 / 12000 := by unfold n2Param; linarith
  have hsn3 : √(n3Param F) ≤ 1 / 89 := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 89)]
    exact Real.sqrt_le_sqrt (hn3_le.trans (by norm_num))
  have hsn2 : √(n2Param F) ≤ 1 / 100 := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 100)]
    exact Real.sqrt_le_sqrt (hn2_le.trans (by norm_num))
  have hk6 := hF.sixth_cumulant_le_cell hunit
  have hm3 := hF.third_moment_sq_le_a2
  rw [hunit, mul_one] at hm3
  have hF6_le : gaussE d (F ^ 6) ≤ 1501 / 100 := by
    have t1 : n3Param F * √(n3Param F) ≤ (1 / 8000) * (1 / 89) :=
      mul_le_mul hn3_le hsn3 (Real.sqrt_nonneg _) (by norm_num)
    have t2 : n3Param F * √(n2Param F) ≤ (1 / 8000) * (1 / 100) :=
      mul_le_mul hn3_le hsn2 (Real.sqrt_nonneg _) (by norm_num)
    have t3 : √(n3Param F) * n2Param F ≤ (1 / 89) * (1 / 12000) :=
      mul_le_mul hsn3 hn2_le hF.n2Param_nonneg (by norm_num)
    have t4 : n2Param F * √(n2Param F) ≤ (1 / 12000) * (1 / 100) :=
      mul_le_mul hn2_le hsn2 (Real.sqrt_nonneg _) (by norm_num)
    linarith
  obtain ⟨hu2_4, hu4_4, hu6_4⟩ := hF.uMode4P_pow4_le
  rw [gE_u2cP_sq] at hu2_4
  rw [gE_u4cP_sq] at hu4_4
  rw [gE_u6cP_sq] at hu6_4
  have hb2 : 9 * a1Param F ≤ 4 / 66500 := by linarith
  have hb4 : 4 * a2Param F ≤ 8 / 199500 := by linarith
  have hb6 : a3Param F ≤ 40 / (39 * 66500) := by linarith
  have hu2_b : gaussE d (u2cP F ^ 4) ≤ (16 / 1000 : ℝ) ^ 4 := by
    have hsq : (9 * a1Param F) ^ 2 ≤ (4 / 66500 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (by positivity) hb2 2
    linarith
  have hu4_b : gaussE d (u4cP F ^ 4) ≤ (32 / 1000 : ℝ) ^ 4 := by
    have hsq : (4 * a2Param F) ^ 2 ≤ (8 / 199500 : ℝ) ^ 2 :=
      pow_le_pow_left₀ (by positivity) hb4 2
    linarith
  have hu6_b : gaussE d (u6cP F ^ 4) ≤ (55 / 1000 : ℝ) ^ 4 := by
    have hsq : (a3Param F) ^ 2 ≤ (40 / (39 * 66500) : ℝ) ^ 2 :=
      pow_le_pow_left₀ ha3_nn hb6 2
    linarith
  have hut_4 : gaussE d (uTot4P F ^ 4) ≤ (103 / 1000 : ℝ) ^ 4 := by
    rw [uTot4P_eq_sum]
    exact (gE_add3_four_le (a := 16 / 1000) (b := 32 / 1000) (c := 55 / 1000)
      (u2cP F) (u4cP F) (u6cP F) (by norm_num) (by norm_num) (by norm_num)
      hu2_b hu4_b hu6_b).trans_eq (by norm_num)
  exact ⟨hF6_le, hut_4⟩

/-- Uniform eighth-moment bound `E[F⁸] ≤ 113` across `sParam F ≤ 1 / 66500`
(`N(0, 1)` has `105`). -/
lemma chaos4_eighth_moment_le_113 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500) :
    gaussE d (F ^ 8) ≤ 113 := by
  have hF8_id := hF.gE_pow8_eq hunit
  obtain ⟨hF6_le, hut_4⟩ := chaos4_sixth_and_uTot4_bounds hF hunit hs
  have hyoung_int : (7 / 4 : ℝ) * gaussE d (F ^ 6 * uTot4P F)
      ≤ (243 / 4096 : ℝ) * gaussE d (F ^ 8) + (224 / 27 : ℝ) ^ 4 * gaussE d (uTot4P F ^ 4) := by
    have hpt : ∀ ω : Fin d → ℝ,
        eval ω (C (7 / 4) * (F ^ 6 * uTot4P F))
          ≤ eval ω (C (243 / 4096) * F ^ 8 + C ((224 / 27 : ℝ) ^ 4) * uTot4P F ^ 4) := fun ω ↦ by
      simp only [map_add, map_mul, map_pow, eval_C]
      set a : ℝ := (3 / 8) * eval ω F ^ 2
      set b : ℝ := (224 / 27) * eval ω (uTot4P F)
      have hid : (243 / 4096 : ℝ) * eval ω F ^ 8 + (224 / 27 : ℝ) ^ 4 * eval ω (uTot4P F) ^ 4
            - (7 / 4 : ℝ) * (eval ω F ^ 6 * eval ω (uTot4P F))
          = (a - b) ^ 2 * (2 * a ^ 2 + (a + b) ^ 2) := by
        dsimp only [a, b]; ring
      nlinarith [sq_nonneg (a - b), sq_nonneg a, sq_nonneg (a + b)]
    have hm := integral_mono (integrable_eval _) (integrable_eval _) hpt
    rw [← gaussE_apply, ← gaussE_apply, C_mul_apply, map_add, C_mul_apply, C_mul_apply] at hm
    exact hm
  linarith

/-- Sharp fourth-moment SOS majorant `∫ (max (7/4) (F² - 7/4))⁴ ≤ (274 / 100)⁴` across
`sParam F ≤ 1 / 66500` (`N(0, 1)` has `≈ (2.7386)⁴ = 56.25 < 56.364 = (274 / 100)⁴`). -/
lemma gE_max_seven_quarters_four_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500) :
    ∫ ω, (max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4)) ^ 4 ∂(stdGaussian d)
      ≤ (274 / 100 : ℝ) ^ 4 := by
  let P4 : MvPolynomial (Fin d) ℝ :=
    F ^ 8 - C (13 / 2) * F ^ 6 + C (213 / 16) * F ^ 4 - C (71 / 8) * F ^ 2 + C (181 / 16)
  let gF (ω : Fin d → ℝ) : ℝ := max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4)
  have hgF_cont : Continuous gF :=
    continuous_const.max (((continuous_eval F).pow 2).sub continuous_const)
  have hi_g4 : Integrable (fun ω ↦ (gF ω) ^ 4) (stdGaussian d) := by
    refine integrable_of_abs_le_eval (hgF_cont.pow 4).aestronglyMeasurable
      ((C (7 / 4) + F ^ 2) ^ 4) fun ω ↦ ?_
    have hnn : 0 ≤ gF ω := (by norm_num : (0 : ℝ) ≤ 7 / 4).trans (le_max_left _ _)
    have hub : gF ω ≤ 7 / 4 + eval ω F ^ 2 :=
      max_le (by linarith [sq_nonneg (eval ω F)]) (by linarith)
    rw [abs_of_nonneg (pow_nonneg hnn 4)]
    exact (pow_le_pow_left₀ hnn hub 4).trans_eq (by simp only [map_pow, map_add, eval_C])
  have hpt : ∀ ω : Fin d → ℝ, (gF ω) ^ 4 ≤ eval ω P4 := fun ω ↦ by
    set y : ℝ := eval ω F ^ 2
    have hy0 : 0 ≤ y := sq_nonneg _
    have hevP : eval ω P4
        = y ^ 4 - (13 / 2) * y ^ 3 + (213 / 16) * y ^ 2 - (71 / 8) * y + 181 / 16 := by
      dsimp only [P4, y]; simp only [map_add, map_sub, map_mul, map_pow, eval_C]; ring
    dsimp only [gF]; change (max (7 / 4 : ℝ) (y - 7 / 4)) ^ 4 ≤ eval ω P4
    rw [hevP]
    rcases le_total y (7 / 2) with hy | hy
    · rw [max_eq_left (by linarith)]
      have hsos1 : y ^ 4 - (13 / 2) * y ^ 3 + (213 / 16) * y ^ 2 - (71 / 8) * y + 181 / 16
            - (7 / 4 : ℝ) ^ 4
          = (y ^ 2 - (13 / 4) * y + 11 / 8) ^ 2 + (1 / 16) * y + 11 / 256 := by ring
      have hnn : 0 ≤ (y ^ 2 - (13 / 4) * y + 11 / 8) ^ 2 + (1 / 16) * y + 11 / 256 := by
        positivity
      linarith
    · rw [max_eq_right (by linarith)]
      have hy35 : 0 ≤ y - 7 / 2 := by linarith
      have hsos2 : y ^ 4 - (13 / 2) * y ^ 3 + (213 / 16) * y ^ 2 - (71 / 8) * y + 181 / 16
            - (y - 7 / 4) ^ 4
          = (1 / 2) * (y - 7 / 2) * (y - 89 / 16) ^ 2
            + ((3 / 2) * (y - 7 / 2) - 1131 / 512) ^ 2 + 116551 / 262144 := by ring
      have hnn : 0 ≤ (1 / 2) * (y - 7 / 2) * (y - 89 / 16) ^ 2
          + ((3 / 2) * (y - 7 / 2) - 1131 / 512) ^ 2 + 116551 / 262144 := by positivity
      linarith
  have hm := integral_mono hi_g4 (integrable_eval P4) hpt
  rw [← gaussE_apply] at hm
  have h1 : gaussE d 1 = 1 := (gaussE_isGaussianExpectation d).one
  have hF4_eq : gaussE d (F ^ 4) = 3 + sParam F := by
    unfold sParam; ring
  have hP4_ev : gaussE d P4
      = gaussE d (F ^ 8) - (13 / 2) * gaussE d (F ^ 6) + (213 / 16) * (3 + sParam F)
        - 71 / 8 + 181 / 16 := by
    dsimp only [P4]
    have hc : C (181 / 16 : ℝ) = C (181 / 16 : ℝ) * (1 : MvPolynomial (Fin d) ℝ) :=
      (mul_one _).symm
    rw [hc]
    simp only [map_add, map_sub, C_mul_apply, hF4_eq, hunit, h1]
    ring
  have hF8_id := hF.gE_pow8_eq hunit
  have hyoung2 : (7 / 4 : ℝ) * gaussE d (F ^ 6 * uTot4P F)
      ≤ 3 * (1 / 3 : ℝ) ^ 4 * gaussE d (F ^ 8)
        + (189 / 16 : ℝ) ^ 4 * gaussE d (uTot4P F ^ 4) := by
    have hptY : ∀ ω : Fin d → ℝ,
        eval ω (C (7 / 4) * (F ^ 6 * uTot4P F))
          ≤ eval ω (C (3 * (1 / 3 : ℝ) ^ 4) * F ^ 8
              + C ((189 / 16 : ℝ) ^ 4) * uTot4P F ^ 4) := fun ω ↦ by
      simp only [map_add, map_mul, map_pow, eval_C]
      set a : ℝ := (1 / 3) * eval ω F ^ 2
      set b : ℝ := (189 / 16) * eval ω (uTot4P F)
      have hid : 3 * (1 / 3 : ℝ) ^ 4 * eval ω F ^ 8
            + (189 / 16 : ℝ) ^ 4 * eval ω (uTot4P F) ^ 4
            - (7 / 4 : ℝ) * (eval ω F ^ 6 * eval ω (uTot4P F))
          = (a - b) ^ 2 * (2 * a ^ 2 + (a + b) ^ 2) := by
        dsimp only [a, b]; ring
      nlinarith [sq_nonneg (a - b), sq_nonneg a, sq_nonneg (a + b)]
    have hmY := integral_mono (integrable_eval _) (integrable_eval _) hptY
    rw [← gaussE_apply, ← gaussE_apply, C_mul_apply, map_add, C_mul_apply, C_mul_apply] at hmY
    exact hmY
  have hF8_le := chaos4_eighth_moment_le_113 hF hunit hs
  obtain ⟨hF6_le, hut_4⟩ := chaos4_sixth_and_uTot4_bounds hF hunit hs
  dsimp only [gF] at hm
  linarith

/-! ### Section 3: Two-step Ornstein–Uhlenbeck resolvent on `[ε, 1 - ε]` (`θ = z⁸`) -/

private def clampEps4 (ε z : ℝ) : ℝ := max ε (min (1 - ε) z)

private lemma clampEps4_mem {ε : ℝ} (hab : ε ≤ 1 - ε) (z : ℝ) :
    clampEps4 ε z ∈ Set.Icc ε (1 - ε) :=
  ⟨le_max_left _ _, max_le hab (min_le_left _ _)⟩

private lemma clampEps4_eq {ε z : ℝ} (hz : z ∈ Set.Icc ε (1 - ε)) : clampEps4 ε z = z := by
  unfold clampEps4; rw [min_eq_right hz.2, max_eq_right hz.1]

private lemma clampEps4_pos {ε : ℝ} (hε0 : 0 < ε) (z : ℝ) : 0 < clampEps4 ε z :=
  lt_of_lt_of_le hε0 (le_max_left _ _)

private lemma one_sub_clampEps4_pow8_pos {ε : ℝ} (hε0 : 0 < ε) (hab : ε ≤ 1 - ε) (z : ℝ) :
    0 < 1 - (clampEps4 ε z) ^ 8 :=
  sub_pos.2 (pow_lt_one₀ (clampEps4_pos hε0 z).le
    (by linarith [(clampEps4_mem hab z).2]) (by decide))

private lemma continuous_clampEps4 (ε : ℝ) : Continuous (clampEps4 ε) := by
  unfold clampEps4; fun_prop

private lemma one_sub_z8_ge_eps {ε z : ℝ} (hε0 : 0 < ε) (hz : z ∈ Set.Icc ε (1 - ε)) :
    ε ≤ 1 - z ^ 8 := by
  have hz0 : 0 ≤ z := hε0.le.trans hz.1
  have hfac : 1 - z ^ 8
      = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7) := by ring
  have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by
    have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by positivity
    linarith
  rw [hfac]
  exact (by linarith [hz.2] : ε ≤ 1 - z).trans (le_mul_of_one_le_right (by linarith [hz.2]) hsum)

private lemma poly_growth_four_six4 (y : ℝ) :
    1 + y ^ 4 ≤ 2 * (1 + y ^ 6) ∧ |y| * (1 + y ^ 4) ≤ 3 * (1 + y ^ 6) := by
  have hy6_nn : 0 ≤ y ^ 6 := Even.pow_nonneg (by decide) y
  refine ⟨by nlinarith [sq_nonneg (y ^ 3 - y), sq_nonneg (y ^ 2 - 1)], ?_⟩
  by_cases h1 : |y| ≤ 1
  · have hy4 : y ^ 4 ≤ 1 := by
      have h14 : |y| ^ 4 ≤ 1 := pow_le_one₀ (abs_nonneg y) h1
      have h4 : y ^ 4 = |y| ^ 4 := by
        calc y ^ 4 = (y ^ 2) ^ 2 := by ring
          _ = (|y| ^ 2) ^ 2 := by rw [sq_abs]
          _ = |y| ^ 4 := by ring
      linarith
    nlinarith [abs_nonneg y]
  · push Not at h1
    have h6 : |y| ^ 6 = y ^ 6 := by
      calc |y| ^ 6 = (|y| ^ 2) ^ 3 := by ring
        _ = y ^ 6 := by rw [sq_abs]; ring
    have h5 : |y| ^ 5 ≤ y ^ 6 := by rw [← h6]; nlinarith [pow_nonneg (abs_nonneg y) 5]
    have h16 : |y| ≤ y ^ 6 := by
      rw [← h6]; have : 1 ≤ |y| ^ 5 := one_le_pow₀ h1.le; nlinarith
    have h4 : |y| * y ^ 4 = |y| ^ 5 := by
      have : y ^ 4 = |y| ^ 4 := by
        calc y ^ 4 = (y ^ 2) ^ 2 := by ring
          _ = (|y| ^ 2) ^ 2 := by rw [sq_abs]
          _ = |y| ^ 4 := by ring
      rw [this]; ring
    linarith

private lemma continuous_mehlerE_comp4 {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ mehlerE (θ a) (y a) := by
  unfold mehlerE
  have h1 : Continuous fun a ↦ 1 - θ a := continuous_const.sub hθ
  exact (Continuous.div continuous_const (Continuous.sqrt h1) fun a ↦
    (Real.sqrt_pos.2 (hθ1 a)).ne').mul
    (Real.continuous_exp.comp (Continuous.div (hθ.mul (hy.pow 2)).neg (continuous_const.mul h1)
      fun a ↦ mul_ne_zero two_ne_zero (hθ1 a).ne'))

private lemma continuous_psiTheta_comp4 {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ psiTheta (θ a) (y a) := by
  unfold psiTheta
  exact (((continuous_mehlerE_comp4 hθ hy hθ1).sub continuous_const).add
    ((hθ.div_const 2).mul ((hy.pow 2).sub continuous_const))).sub
    (((hθ.pow 2).div_const 8).mul
      (((hy.pow 4).sub (continuous_const.mul (hy.pow 2))).add continuous_const))

private lemma continuous_psiTheta'_comp4 {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ psiTheta' (θ a) (y a) := by
  unfold psiTheta'
  have hq : Continuous fun a ↦ θ a * y a / (1 - θ a) :=
    Continuous.div (hθ.mul hy) (continuous_const.sub hθ) fun a ↦ (hθ1 a).ne'
  exact ((hq.neg.mul (continuous_mehlerE_comp4 hθ hy hθ1)).add (hθ.mul hy)).sub
    (((hθ.pow 2).div_const 2).mul ((hy.pow 3).sub (continuous_const.mul hy)))

private lemma continuous_chiTheta_comp4 {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ chiTheta (θ a) (y a) := by
  unfold chiTheta
  have h1 : Continuous fun a ↦ 1 - θ a := continuous_const.sub hθ
  have hs3 : Continuous fun a ↦ 1 / √(1 - θ a) ^ 3 :=
    Continuous.div continuous_const ((Continuous.sqrt h1).pow 3) fun a ↦
      pow_ne_zero 3 (Real.sqrt_pos.2 (hθ1 a)).ne'
  have hu : Continuous fun a ↦ θ a * y a ^ 2 / (1 - θ a) :=
    Continuous.div (hθ.mul (hy.pow 2)) h1 fun a ↦ (hθ1 a).ne'
  have he : Continuous fun a ↦ Real.exp (-(θ a * y a ^ 2) / (2 * (1 - θ a))) :=
    Real.continuous_exp.comp (Continuous.div (hθ.mul (hy.pow 2)).neg (continuous_const.mul h1)
      fun a ↦ mul_ne_zero two_ne_zero (hθ1 a).ne')
  exact (((hs3.mul (hu.sub continuous_const)).mul he).add continuous_const).sub
    ((continuous_const.mul hθ).mul ((hy.pow 2).sub continuous_const))

private lemma continuous_chiTheta'_comp4 {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ chiTheta' (θ a) (y a) := by
  unfold chiTheta'
  have h1 : Continuous fun a ↦ 1 - θ a := continuous_const.sub hθ
  have hs3 : Continuous fun a ↦ 1 / √(1 - θ a) ^ 3 :=
    Continuous.div continuous_const ((Continuous.sqrt h1).pow 3) fun a ↦
      pow_ne_zero 3 (Real.sqrt_pos.2 (hθ1 a)).ne'
  have hq : Continuous fun a ↦ θ a * y a / (1 - θ a) :=
    Continuous.div (hθ.mul hy) h1 fun a ↦ (hθ1 a).ne'
  have hu : Continuous fun a ↦ θ a * y a ^ 2 / (1 - θ a) :=
    Continuous.div (hθ.mul (hy.pow 2)) h1 fun a ↦ (hθ1 a).ne'
  have he : Continuous fun a ↦ Real.exp (-(θ a * y a ^ 2) / (2 * (1 - θ a))) :=
    Real.continuous_exp.comp (Continuous.div (hθ.mul (hy.pow 2)).neg (continuous_const.mul h1)
      fun a ↦ mul_ne_zero two_ne_zero (hθ1 a).ne')
  exact (((hs3.mul hq).mul (continuous_const.sub hu)).mul he).sub
    ((continuous_const.mul hθ).mul hy)

private lemma continuous_chiTheta''_comp4 {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ chiTheta'' (θ a) (y a) := by
  unfold chiTheta'' h4Hermite
  have h1 : Continuous fun a ↦ 1 - θ a := continuous_const.sub hθ
  have hs5 : Continuous fun a ↦ 1 / √(1 - θ a) ^ 5 :=
    Continuous.div continuous_const ((Continuous.sqrt h1).pow 5) fun a ↦
      pow_ne_zero 5 (Real.sqrt_pos.2 (hθ1 a)).ne'
  let u (a : α) : ℝ := θ a * y a ^ 2 / (1 - θ a)
  have hu : Continuous u := Continuous.div (hθ.mul (hy.pow 2)) h1 fun a ↦ (hθ1 a).ne'
  have hh4 : Continuous fun a ↦ (u a ^ 2 - 6 * u a + 3) * Real.exp (-u a / 2) :=
    (((hu.pow 2).sub (continuous_const.mul hu)).add continuous_const).mul
      (Real.continuous_exp.comp (hu.neg.div_const 2))
  exact hθ.mul ((hs5.mul hh4).sub continuous_const)

private lemma continuous_multM4_comp {α : Type*} [TopologicalSpace α] (k : ℕ) {ζ : α → ℝ}
    (hζ : Continuous ζ) (hζ0 : ∀ a, 0 < ζ a) :
    Continuous fun a ↦ multM4 k (ζ a) := by
  unfold multM4
  exact continuous_const.mul ((Continuous.div continuous_const (hζ.pow (k + 8)) fun a ↦
    pow_ne_zero _ (hζ0 a).ne').sub continuous_const)

private lemma continuous_multQ4_comp {α : Type*} [TopologicalSpace α] (k l : ℕ) {ζ : α → ℝ}
    (hζ : Continuous ζ) (hζ0 : ∀ a, 0 < ζ a) :
    Continuous fun a ↦ multQ4 k l (ζ a) := by
  unfold multQ4 multW4
  exact ((hζ.pow 8).neg).mul (continuous_const.mul
    ((((Continuous.div continuous_const (hζ.pow (l + 16)) fun a ↦
        pow_ne_zero _ (hζ0 a).ne').sub continuous_const).div_const _).sub
      (((Continuous.div continuous_const (hζ.pow (k + 8)) fun a ↦
        pow_ne_zero _ (hζ0 a).ne').sub continuous_const).div_const _)))

private lemma continuous_bdryStep1_4_comp {α : Type*} [TopologicalSpace α] (k : ℕ) {ε : ℝ}
    (hε0 : 0 < ε) (hab : ε ≤ 1 - ε) {y : α → ℝ} (hy : Continuous y) :
    Continuous fun a ↦ bdryStep1_4 k ε (y a) := by
  unfold bdryStep1_4
  have h1 : 0 < 1 - (1 - ε) ^ 8 := sub_pos.2 (pow_lt_one₀ (by linarith) (by linarith) (by decide))
  have h0 : 0 < 1 - ε ^ 8 := sub_pos.2 (pow_lt_one₀ hε0.le (by linarith) (by decide))
  exact (continuous_const.mul (continuous_psiTheta_comp4 continuous_const hy fun _ ↦ h1)).sub
    (continuous_const.mul (continuous_psiTheta_comp4 continuous_const hy fun _ ↦ h0))

private lemma continuous_bdryStep2_4_comp {α : Type*} [TopologicalSpace α] (k l : ℕ) {ε : ℝ}
    (hε0 : 0 < ε) (hab : ε ≤ 1 - ε) {y : α → ℝ} (hy : Continuous y) :
    Continuous fun a ↦ bdryStep2_4 k l ε (y a) := by
  unfold bdryStep2_4
  have h1 : 0 < 1 - (1 - ε) ^ 8 := sub_pos.2 (pow_lt_one₀ (by linarith) (by linarith) (by decide))
  have h0 : 0 < 1 - ε ^ 8 := sub_pos.2 (pow_lt_one₀ hε0.le (by linarith) (by decide))
  exact (continuous_const.mul (continuous_chiTheta_comp4 continuous_const hy fun _ ↦ h1)).sub
    (continuous_const.mul (continuous_chiTheta_comp4 continuous_const hy fun _ ↦ h0))

/-- Step-1 `[ε, 1 - ε]` ODE + Stein reduction (`θ = z⁸`) for `k ∈ {2, 4, 6}`. -/
private lemma step1_psi4_decomp {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    {k : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6) {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    let uk := uMode4P F k
    ∫ z in ε..(1 - ε), 8 * z ^ 7 * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω uk ∂(stdGaussian d))
      = (∫ ω, bdryStep1_4 k ε (eval ω F) * eval ω uk ∂(stdGaussian d))
        + (1 / 4) * ∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
            * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (uTot4P F * uk) ∂(stdGaussian d)) := by
  intro uk
  have hab : ε ≤ 1 - ε := by linarith
  have hou_uk : ouL uk = -(C (k : ℝ) * uk) := hF.ouL_uMode4P k
  have hmultM_le : ∀ z ∈ Set.Icc ε (1 - ε), |8 * z ^ 7 * multM4 k z| ≤ 8 / ε ^ (k + 8) :=
      fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z ≤ 1 := by linarith [hz.2]
    unfold multM4
    rw [abs_mul, abs_of_pos (by positivity : 0 < 8 * z ^ 7), abs_mul, abs_neg,
      abs_of_pos (by positivity : (0 : ℝ) < 4 / ((k : ℝ) + 8))]
    have hz7 : 8 * z ^ 7 ≤ 8 := by linarith [pow_le_one₀ hz0.le hz1 (n := 7)]
    have hfac : 4 / ((k : ℝ) + 8) ≤ 1 := by rcases hk with rfl | rfl | rfl <;> norm_num
    have hsub_nn : 0 ≤ 1 / z ^ (k + 8) - 1 :=
      sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1))
    rw [abs_of_nonneg hsub_nn]
    have hinv : 1 / z ^ (k + 8) - 1 ≤ 1 / ε ^ (k + 8) := by
      linarith [one_div_le_one_div_of_le (pow_pos hε0 _) (pow_le_pow_left₀ hε0.le hz.1 (k + 8))]
    calc (8 * z ^ 7) * ((4 / ((k : ℝ) + 8)) * (1 / z ^ (k + 8) - 1))
        ≤ 8 * (1 * (1 / ε ^ (k + 8))) :=
          mul_le_mul hz7 (mul_le_mul hfac hinv hsub_nn zero_le_one) (by positivity) (by norm_num)
      _ = 8 / ε ^ (k + 8) := by ring
  let H1 (ω : Fin d → ℝ) (z : ℝ) : ℝ := 8 * z ^ 7 * psiTheta (z ^ 8) (eval ω F) * eval ω uk
  let H2 (ω : Fin d → ℝ) (z : ℝ) : ℝ := 8 * z ^ 7 * multM4 k z
    * (z ^ 8 * chiTheta (z ^ 8) (eval ω F) - eval ω F * psiTheta' (z ^ 8) (eval ω F)
        + ((k : ℝ) / 4) * psiTheta (z ^ 8) (eval ω F)) * eval ω uk
  have hH1_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ H1 p.1 (clampEps4 ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps4 ε p.2 :=
      (continuous_clampEps4 ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    exact (((continuous_const.mul (hζ.pow 7)).mul
      (continuous_psiTheta_comp4 (hζ.pow 8) hy fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2)).mul
      ((continuous_eval uk).comp continuous_fst))
  have hH2_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ H2 p.1 (clampEps4 ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps4 ε p.2 :=
      (continuous_clampEps4 ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    have h1 : ∀ p : (Fin d → ℝ) × ℝ, 0 < 1 - (clampEps4 ε p.2) ^ 8 :=
      fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2
    exact ((((continuous_const.mul (hζ.pow 7)).mul
      (continuous_multM4_comp k hζ fun p ↦ clampEps4_pos hε0 p.2)).mul
      ((((hζ.pow 8).mul (continuous_chiTheta_comp4 (hζ.pow 8) hy h1)).sub
        (hy.mul (continuous_psiTheta'_comp4 (hζ.pow 8) hy h1))).add
        (continuous_const.mul (continuous_psiTheta_comp4 (hζ.pow 8) hy h1)))).mul
      ((continuous_eval uk).comp continuous_fst))
  have hH1_bnd : ∀ (ω : Fin d → ℝ), ∀ z ∈ Set.Icc ε (1 - ε),
      |H1 ω z| ≤ (160 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)) := fun ω z hz ↦ by
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hp := (polyBoundC1_psiTheta (pow_nonneg hz0 8)
      (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hp
    have hs5 : 20 / √(1 - z ^ 8) ^ 5 ≤ 20 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z8_ge_eps hε0 hz)) 5)
    have hz7 : |8 * z ^ 7| ≤ 8 := by
      rw [abs_of_nonneg (by positivity)]; linarith [pow_le_one₀ hz0 hz1.le (n := 7)]
    have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    dsimp only [H1]; rw [abs_mul, abs_mul]
    have h1 := mul_le_mul hz7 (hp.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
      (abs_nonneg _) (by norm_num)
    have h2 := mul_le_mul h1 huk_b (by positivity) (by positivity)
    refine h2.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow]; ring
  have hswap1 : ∫ ω, (∫ z in ε..(1 - ε), H1 ω z) ∂(stdGaussian d)
      = ∫ z in ε..(1 - ε), (∫ ω, H1 ω z ∂(stdGaussian d)) :=
    integral_stdGaussian_intervalIntegral_swap hab ((1 + F ^ 4) * (1 + uk ^ 2))
      hH1_clamp_c hH1_bnd
  have hswap2 : ∫ ω, (∫ z in ε..(1 - ε), H2 ω z) ∂(stdGaussian d)
      = ∫ z in ε..(1 - ε), (∫ ω, H2 ω z ∂(stdGaussian d)) := by
    refine integral_stdGaussian_intervalIntegral_swap hab ((1 + F ^ 6) * (1 + uk ^ 2))
      (C₀ := 1440 / (ε ^ (k + 8) * √ε ^ 5)) hH2_clamp_c fun ω z hz ↦ ?_
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hb_p := (polyBoundC1_psiTheta (pow_nonneg hz0 8) hz8_lt1).bound (eval ω F)
    have hb_p' := (polyBoundC1_psiTheta' (pow_nonneg hz0 8) hz8_lt1).bound (eval ω F)
    have hb_c := (polyBoundC1_psiTheta' (pow_nonneg hz0 8) hz8_lt1).bound' (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_p hb_p' hb_c
    have hs5 : 20 / √(1 - z ^ 8) ^ 5 ≤ 20 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z8_ge_eps hε0 hz)) 5)
    set y := eval ω F
    obtain ⟨hy4_6, hy1_4⟩ := poly_growth_four_six4 y
    have hy4_nn : 0 ≤ y ^ 4 := Even.pow_nonneg (by decide) y
    have hy6_nn : 0 ≤ y ^ 6 := Even.pow_nonneg (by decide) y
    have hk4 : (k : ℝ) / 4 ≤ 2 := by rcases hk with rfl | rfl | rfl <;> norm_num
    have hsum_mid : |z ^ 8 * chiTheta (z ^ 8) y - y * psiTheta' (z ^ 8) y
        + ((k : ℝ) / 4) * psiTheta (z ^ 8) y| ≤ (180 / √ε ^ 5) * (1 + y ^ 6) := by
      have ht1 : |z ^ 8 * chiTheta (z ^ 8) y| ≤ (40 / √ε ^ 5) * (1 + y ^ 6) :=
        (hb_c.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity))).trans_eq (by ring)
      have ht2 : |y * psiTheta' (z ^ 8) y| ≤ (60 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, mul_comm |y|]
        calc |psiTheta' (z ^ 8) y| * |y|
            ≤ ((20 / √(1 - z ^ 8) ^ 5) * (1 + y ^ 4)) * |y| :=
              mul_le_mul_of_nonneg_right hb_p' (abs_nonneg y)
          _ = (20 / √(1 - z ^ 8) ^ 5) * (|y| * (1 + y ^ 4)) := by ring
          _ ≤ (20 / √ε ^ 5) * (3 * (1 + y ^ 6)) :=
              mul_le_mul hs5 hy1_4 (by positivity) (by positivity)
          _ = (60 / √ε ^ 5) * (1 + y ^ 6) := by ring
      have ht3 : |((k : ℝ) / 4) * psiTheta (z ^ 8) y| ≤ (80 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, abs_of_nonneg (by positivity)]
        exact (mul_le_mul hk4 (hb_p.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity)))
          (abs_nonneg _) (by norm_num)).trans_eq (by ring)
      have hsA := abs_add_le (z ^ 8 * chiTheta (z ^ 8) y - y * psiTheta' (z ^ 8) y)
        (((k : ℝ) / 4) * psiTheta (z ^ 8) y)
      have hsB := abs_sub_le (z ^ 8 * chiTheta (z ^ 8) y) 0 (y * psiTheta' (z ^ 8) y)
      rw [sub_zero, zero_sub, abs_neg] at hsB
      set S := (1 / √ε ^ 5) * (1 + y ^ 6)
      have h40 : (40 / √ε ^ 5) * (1 + y ^ 6) = 40 * S := by dsimp only [S]; ring
      have h60 : (60 / √ε ^ 5) * (1 + y ^ 6) = 60 * S := by dsimp only [S]; ring
      have h80 : (80 / √ε ^ 5) * (1 + y ^ 6) = 80 * S := by dsimp only [S]; ring
      have h180 : (180 / √ε ^ 5) * (1 + y ^ 6) = 180 * S := by dsimp only [S]; ring
      linarith
    have hm_b := hmultM_le z hz
    have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
    dsimp only [H2]; rw [abs_mul, abs_mul]
    have h12 := mul_le_mul hm_b hsum_mid (abs_nonneg _) (by positivity)
    have h123 := mul_le_mul h12 huk_b (by positivity) (by positivity)
    refine h123.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow]; dsimp only [y]; ring
  have hftc_ω : ∀ ω : Fin d → ℝ,
      bdryStep1_4 k ε (eval ω F) * eval ω uk = (∫ z in ε..(1 - ε), H1 ω z)
        - ∫ z in ε..(1 - ε), H2 ω z := fun ω ↦ by
    have hcont1 : ContinuousOn (H1 ω) (Set.Icc ε (1 - ε)) :=
      (hH1_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps4_eq hz]
    have hcont2 : ContinuousOn (H2 ω) (Set.Icc ε (1 - ε)) :=
      (hH2_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps4_eq hz]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
      (f := fun z : ℝ ↦ 2 * z ^ 8 * multM4 k z * psiTheta (z ^ 8) (eval ω F) * eval ω uk)
      (f' := fun z : ℝ ↦ H1 ω z - H2 ω z)
      (fun z hz ↦ by
        rw [Set.uIcc_of_le hab] at hz
        exact ((hasDerivAt_multM4_psi k (lt_of_lt_of_le hε0 hz.1)
          (by linarith [hz.2]) (eval ω F)).mul_const (eval ω uk)).congr_deriv
          (by dsimp only [H1, H2]; ring))
      ((hcont1.intervalIntegrable_of_Icc hab).sub (hcont2.intervalIntegrable_of_Icc hab))
    rw [intervalIntegral.integral_sub (hcont1.intervalIntegrable_of_Icc hab)
      (hcont2.intervalIntegrable_of_Icc hab)] at hftc
    unfold bdryStep1_4
    linarith
  have hi_bdry : Integrable (fun ω ↦ bdryStep1_4 k ε (eval ω F) * eval ω uk) (stdGaussian d) := by
    refine integrable_of_abs_le_eval
      (((continuous_bdryStep1_4_comp k hε0 hab (continuous_eval F)).mul
        (continuous_eval uk)).aestronglyMeasurable)
      (C (8500 * √ε) * (1 + F ^ 6) * (1 + uk ^ 2)) fun ω ↦ ?_
    have hb := abs_bdryStep1_4_le hk hε0 (by linarith) (eval ω F)
    have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
    have hy6_nn : 0 ≤ eval ω F ^ 6 := Even.pow_nonneg (by decide) _
    rw [abs_mul]
    have hm := mul_le_mul hb huk_b (abs_nonneg _) (by positivity)
    refine hm.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow, eval_C]
  have hi_H1 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), H1 ω z) (stdGaussian d) := by
    refine integrable_of_abs_le_eval ?_
      (C (160 / √ε ^ 5) * ((1 + F ^ 4) * (1 + uk ^ 2))) fun ω ↦ ?_
    · have hcongr_c : (fun ω : Fin d → ℝ ↦ ∫ z in ε..(1 - ε), H1 ω z)
          = fun ω ↦ ∫ z in ε..(1 - ε), H1 ω (clampEps4 ε z) := by
        ext ω; refine intervalIntegral.integral_congr fun z hz ↦ ?_
        rw [Set.uIcc_of_le hab] at hz; rw [clampEps4_eq hz]
      rw [hcongr_c]
      exact (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        (f := fun (ω : Fin d → ℝ) (z : ℝ) ↦ H1 ω (clampEps4 ε z))
        hH1_clamp_c ε (1 - ε)).aestronglyMeasurable
    · have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const (a := ε) (b := 1 - ε)
        (f := H1 ω) (C := (160 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)))
        fun z hz ↦ by
          rw [Set.uIoc_of_le hab] at hz
          rw [Real.norm_eq_abs]
          exact hH1_bnd ω z ⟨hz.1.le, hz.2⟩
      rw [Real.norm_eq_abs] at hnorm
      have hlen : |(1 - ε) - ε| ≤ 1 := by rw [abs_of_nonneg (by linarith)]; linarith
      have hpos_C : 0 ≤ (160 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)) := by
        simp only [map_mul, map_add, map_one, map_pow]
        have : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
        positivity
      calc |∫ z in ε..(1 - ε), H1 ω z|
          ≤ (160 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)) :=
            hnorm.trans (mul_le_of_le_one_right hpos_C hlen)
        _ = eval ω (C (160 / √ε ^ 5) * ((1 + F ^ 4) * (1 + uk ^ 2))) := by
            simp only [map_mul, eval_C]
  have hi_H2 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), H2 ω z) (stdGaussian d) := by
    have hEq : (fun ω ↦ ∫ z in ε..(1 - ε), H2 ω z)
        = fun ω ↦ (∫ z in ε..(1 - ε), H1 ω z) - bdryStep1_4 k ε (eval ω F) * eval ω uk :=
      funext fun ω ↦ by linarith [hftc_ω ω]
    rw [hEq]; exact hi_H1.sub hi_bdry
  have hint_eq : (∫ ω, bdryStep1_4 k ε (eval ω F) * eval ω uk ∂(stdGaussian d))
      = (∫ ω, (∫ z in ε..(1 - ε), H1 ω z) ∂(stdGaussian d))
        - ∫ ω, (∫ z in ε..(1 - ε), H2 ω z) ∂(stdGaussian d) := by
    rw [← integral_sub hi_H1 hi_H2]
    exact integral_congr_ae (Eventually.of_forall hftc_ω)
  rw [hswap1, hswap2] at hint_eq
  have hH1_congr : (∫ z in ε..(1 - ε), (∫ ω, H1 ω z ∂(stdGaussian d)))
      = ∫ z in ε..(1 - ε), 8 * z ^ 7
          * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω uk ∂(stdGaussian d)) := by
    refine intervalIntegral.integral_congr fun z _ ↦ ?_
    dsimp only [H1]
    simp_rw [mul_assoc (8 * z ^ 7)]
    exact integral_const_mul (8 * z ^ 7) _
  have hH2_congr : (∫ z in ε..(1 - ε), (∫ ω, H2 ω z ∂(stdGaussian d)))
      = (1 / 4) * ∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
          * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (uTot4P F * uk) ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hst := chaos4_two_step_stein hF hunit hou_uk
      (polyBoundC1_psiTheta (pow_nonneg hz0 8) hz8_lt1)
      (polyBoundC1_psiTheta' (pow_nonneg hz0 8) hz8_lt1)
    dsimp only [H2]
    have hpull1 : (∫ ω, 8 * z ^ 7 * multM4 k z
          * (z ^ 8 * chiTheta (z ^ 8) (eval ω F) - eval ω F * psiTheta' (z ^ 8) (eval ω F)
            + ((k : ℝ) / 4) * psiTheta (z ^ 8) (eval ω F)) * eval ω uk ∂(stdGaussian d))
        = (8 * z ^ 7 * multM4 k z) * ∫ ω,
            (z ^ 8 * chiTheta (z ^ 8) (eval ω F) - eval ω F * psiTheta' (z ^ 8) (eval ω F)
              + ((k : ℝ) / 4) * psiTheta (z ^ 8) (eval ω F)) * eval ω uk ∂(stdGaussian d) := by
      simp_rw [mul_assoc (8 * z ^ 7 * multM4 k z)]
      exact integral_const_mul _ _
    have hpull2 : (∫ ω, z ^ 8 * chiTheta (z ^ 8) (eval ω F) * eval ω (uTot4P F) * eval ω uk
          ∂(stdGaussian d))
        = z ^ 8 * ∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (uTot4P F * uk) ∂(stdGaussian d) := by
      rw [← integral_const_mul]
      exact integral_congr_ae (Eventually.of_forall fun ω ↦ by simp only [map_mul]; ring)
    rw [hpull1, hst, hpull2]
    ring
  rw [hH1_congr, hH2_congr] at hint_eq
  linarith

/-- Step-2 `[ε, 1 - ε]` ODE + Stein reduction (`θ = z⁸`) for `(k, ℓ)` and `ouL W = -ℓ W`. -/
private lemma step2_chi4_decomp {d : ℕ} {F W : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    (houW : ouL W = -(C (l : ℝ) * W))
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    (cGauss / 32) * (∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
        * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω W ∂(stdGaussian d)))
      = (cGauss / 32) * (∫ ω, bdryStep2_4 k l ε (eval ω F) * eval ω W ∂(stdGaussian d))
        - (1 / 64) * ∫ ω, kernelJ4 k l ε (eval ω F) * eval ω (uTot4P F * W) ∂(stdGaussian d) := by
  have hab : ε ≤ 1 - ε := by linarith
  have hmultM_le : ∀ z ∈ Set.Icc ε (1 - ε), |8 * z ^ 7 * (-z ^ 8 * multM4 k z)|
      ≤ 8 / ε ^ (k + 8) := fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z ≤ 1 := by linarith [hz.2]
    unfold multM4
    rw [abs_mul, abs_of_pos (by positivity : 0 < 8 * z ^ 7), abs_mul, abs_neg,
      abs_of_pos (pow_pos hz0 8), abs_mul, abs_neg,
      abs_of_pos (by positivity : (0 : ℝ) < 4 / ((k : ℝ) + 8))]
    have hz7 : 8 * z ^ 7 ≤ 8 := by linarith [pow_le_one₀ hz0.le hz1 (n := 7)]
    have hz8 : z ^ 8 ≤ 1 := pow_le_one₀ hz0.le hz1
    have hfac : 4 / ((k : ℝ) + 8) ≤ 1 := by rcases hk with rfl | rfl | rfl <;> norm_num
    have hsub_nn : 0 ≤ 1 / z ^ (k + 8) - 1 :=
      sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1))
    rw [abs_of_nonneg hsub_nn]
    have hinv : 1 / z ^ (k + 8) - 1 ≤ 1 / ε ^ (k + 8) := by
      linarith [one_div_le_one_div_of_le (pow_pos hε0 _) (pow_le_pow_left₀ hε0.le hz.1 (k + 8))]
    calc 8 * z ^ 7 * (z ^ 8 * (4 / ((k : ℝ) + 8) * (1 / z ^ (k + 8) - 1)))
        ≤ 8 * (1 * (1 * (1 / ε ^ (k + 8)))) :=
          mul_le_mul hz7 (mul_le_mul hz8 (mul_le_mul hfac hinv hsub_nn zero_le_one)
            (by positivity) zero_le_one) (by positivity) (by norm_num)
      _ = 8 / ε ^ (k + 8) := by ring
  have hmultQ_le : ∀ z ∈ Set.Icc ε (1 - ε), |8 * z ^ 7 * multQ4 k l z| ≤ 128 / ε ^ (l + 16) :=
      fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z ≤ 1 := by linarith [hz.2]
    have hkl : (2 : ℝ) ≤ (l : ℝ) + 8 - (k : ℝ) := by
      rcases hk with rfl | rfl | rfl <;>
        rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
    unfold multQ4 multW4
    rw [abs_mul, abs_of_pos (by positivity : 0 < 8 * z ^ 7), abs_mul, abs_neg,
      abs_of_pos (pow_pos hz0 8), abs_mul,
      abs_of_pos (div_pos (by norm_num : (0 : ℝ) < 16) (by linarith))]
    have hz7 : 8 * z ^ 7 ≤ 8 := by linarith [pow_le_one₀ hz0.le hz1 (n := 7)]
    have hz8 : z ^ 8 ≤ 1 := pow_le_one₀ hz0.le hz1
    have h16 : 16 / ((l : ℝ) + 8 - (k : ℝ)) ≤ 8 := by
      rw [div_le_iff₀ (by linarith)]; linarith
    have hs1 : 0 ≤ (1 / z ^ (l + 16) - 1) / ((l : ℝ) + 16) :=
      div_nonneg (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1)))
        (by positivity)
    have hs2 : 0 ≤ (1 / z ^ (k + 8) - 1) / ((k : ℝ) + 8) :=
      div_nonneg (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1)))
        (by positivity)
    have hb1 : (1 / z ^ (l + 16) - 1) / ((l : ℝ) + 16) ≤ 1 / ε ^ (l + 16) := by
      have h1 : 1 / z ^ (l + 16) - 1 ≤ 1 / ε ^ (l + 16) := by
        linarith [one_div_le_one_div_of_le (pow_pos hε0 _) (pow_le_pow_left₀ hε0.le hz.1 (l + 16))]
      exact (div_le_self (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _)
        (pow_le_one₀ hz0.le hz1))) (by linarith [Nat.cast_nonneg (α := ℝ) l])).trans h1
    have hb2 : (1 / z ^ (k + 8) - 1) / ((k : ℝ) + 8) ≤ 1 / ε ^ (l + 16) := by
      have hk_le : k + 8 ≤ l + 16 := by omega
      have h1 : 1 / z ^ (k + 8) ≤ 1 / ε ^ (l + 16) :=
        one_div_le_one_div_of_le (pow_pos hε0 _)
          ((pow_le_pow_of_le_one hε0.le (by linarith) hk_le).trans
            (pow_le_pow_left₀ hε0.le hz.1 _))
      have h2 : (1 / z ^ (k + 8) - 1) / ((k : ℝ) + 8) ≤ 1 / z ^ (k + 8) - 1 :=
        div_le_self (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1)))
          (by linarith [Nat.cast_nonneg (α := ℝ) k])
      linarith
    have hdiff : |(1 / z ^ (l + 16) - 1) / ((l : ℝ) + 16)
        - (1 / z ^ (k + 8) - 1) / ((k : ℝ) + 8)| ≤ 2 / ε ^ (l + 16) := by
      have hM_nn : 0 ≤ 1 / ε ^ (l + 16) := by positivity
      have h2M : 2 / ε ^ (l + 16) = 2 * (1 / ε ^ (l + 16)) := by ring
      rw [abs_le, h2M]; constructor <;> linarith
    calc 8 * z ^ 7 * (z ^ 8 * (16 / ((l : ℝ) + 8 - (k : ℝ))
            * |(1 / z ^ (l + 16) - 1) / ((l : ℝ) + 16)
              - (1 / z ^ (k + 8) - 1) / ((k : ℝ) + 8)|))
        ≤ 8 * (1 * (8 * (2 / ε ^ (l + 16)))) :=
          mul_le_mul hz7 (mul_le_mul hz8 (mul_le_mul h16 hdiff (abs_nonneg _) (by norm_num))
            (by positivity) zero_le_one) (by positivity) (by norm_num)
      _ = 128 / ε ^ (l + 16) := by ring
  let G1 (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
    8 * z ^ 7 * (-z ^ 8 * multM4 k z) * chiTheta (z ^ 8) (eval ω F) * eval ω W
  let G2 (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
    8 * z ^ 7 * multQ4 k l z
      * (chiTheta'' (z ^ 8) (eval ω F) - eval ω F * chiTheta' (z ^ 8) (eval ω F)
          + ((l : ℝ) / 4) * chiTheta (z ^ 8) (eval ω F)) * eval ω W
  let G3 (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
    8 * z ^ 7 * multQ4 k l z * chiTheta'' (z ^ 8) (eval ω F) * eval ω (uTot4P F * W)
  have hG1_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ G1 p.1 (clampEps4 ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps4 ε p.2 :=
      (continuous_clampEps4 ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    exact ((((continuous_const.mul (hζ.pow 7)).mul
      (((hζ.pow 8).neg).mul (continuous_multM4_comp k hζ fun p ↦ clampEps4_pos hε0 p.2))).mul
      (continuous_chiTheta_comp4 (hζ.pow 8) hy fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2)).mul
      ((continuous_eval W).comp continuous_fst))
  have hG2_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ G2 p.1 (clampEps4 ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps4 ε p.2 :=
      (continuous_clampEps4 ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    have h1 : ∀ p : (Fin d → ℝ) × ℝ, 0 < 1 - (clampEps4 ε p.2) ^ 8 :=
      fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2
    exact ((((continuous_const.mul (hζ.pow 7)).mul
      (continuous_multQ4_comp k l hζ fun p ↦ clampEps4_pos hε0 p.2)).mul
      (((continuous_chiTheta''_comp4 (hζ.pow 8) hy h1).sub
        (hy.mul (continuous_chiTheta'_comp4 (hζ.pow 8) hy h1))).add
        (continuous_const.mul (continuous_chiTheta_comp4 (hζ.pow 8) hy h1)))).mul
      ((continuous_eval W).comp continuous_fst))
  have hG3_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ G3 p.1 (clampEps4 ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps4 ε p.2 :=
      (continuous_clampEps4 ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    exact ((((continuous_const.mul (hζ.pow 7)).mul
      (continuous_multQ4_comp k l hζ fun p ↦ clampEps4_pos hε0 p.2)).mul
      (continuous_chiTheta''_comp4 (hζ.pow 8) hy
        fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2)).mul
      ((continuous_eval (uTot4P F * W)).comp continuous_fst))
  have hG1_bnd : ∀ (ω : Fin d → ℝ), ∀ z ∈ Set.Icc ε (1 - ε),
      |G1 ω z| ≤ (240 / (ε ^ (k + 8) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)) :=
      fun ω z hz ↦ by
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hb_c := (polyBoundC1_chiTheta (pow_nonneg hz0 8)
      (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_c
    have hs5 : 30 / √(1 - z ^ 8) ^ 5 ≤ 30 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z8_ge_eps hε0 hz)) 5)
    have hm_b := hmultM_le z hz
    have hW_b : |eval ω W| ≤ 1 + eval ω W ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω W - 1), sq_nonneg (eval ω W + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    dsimp only [G1]; rw [abs_mul, abs_mul]
    have h1 := mul_le_mul hm_b (hb_c.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
      (abs_nonneg _) (by positivity)
    have h2 := mul_le_mul h1 hW_b (by positivity) (by positivity)
    refine h2.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow]; ring
  have hswap1 : ∫ ω, (∫ z in ε..(1 - ε), G1 ω z) ∂(stdGaussian d)
      = ∫ z in ε..(1 - ε), (∫ ω, G1 ω z ∂(stdGaussian d)) :=
    integral_stdGaussian_intervalIntegral_swap hab ((1 + F ^ 4) * (1 + W ^ 2))
      hG1_clamp_c hG1_bnd
  have hswap2 : ∫ ω, (∫ z in ε..(1 - ε), G2 ω z) ∂(stdGaussian d)
      = ∫ z in ε..(1 - ε), (∫ ω, G2 ω z ∂(stdGaussian d)) := by
    refine integral_stdGaussian_intervalIntegral_swap hab ((1 + F ^ 6) * (1 + W ^ 2))
      (C₀ := 42240 / (ε ^ (l + 16) * √ε ^ 5)) hG2_clamp_c fun ω z hz ↦ ?_
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hb_0 := (polyBoundC1_chiTheta (pow_nonneg hz0 8) hz8_lt1).bound (eval ω F)
    have hb_1 := (polyBoundC1_chiTheta' (pow_nonneg hz0 8) hz8_lt1).bound (eval ω F)
    have hb_2 := (polyBoundC1_chiTheta' (pow_nonneg hz0 8) hz8_lt1).bound' (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_0 hb_1 hb_2
    have hs5 : 30 / √(1 - z ^ 8) ^ 5 ≤ 30 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z8_ge_eps hε0 hz)) 5)
    set y := eval ω F
    obtain ⟨hy4_6, hy1_4⟩ := poly_growth_four_six4 y
    have hy4_nn : 0 ≤ y ^ 4 := Even.pow_nonneg (by decide) y
    have hy6_nn : 0 ≤ y ^ 6 := Even.pow_nonneg (by decide) y
    have hl4 : (l : ℝ) / 4 ≤ 3 := by
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
    have hsum_mid : |chiTheta'' (z ^ 8) y - y * chiTheta' (z ^ 8) y
        + ((l : ℝ) / 4) * chiTheta (z ^ 8) y| ≤ (330 / √ε ^ 5) * (1 + y ^ 6) := by
      have ht1 : |chiTheta'' (z ^ 8) y| ≤ (60 / √ε ^ 5) * (1 + y ^ 6) :=
        (hb_2.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity))).trans_eq (by ring)
      have ht2 : |y * chiTheta' (z ^ 8) y| ≤ (90 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, mul_comm |y|]
        calc |chiTheta' (z ^ 8) y| * |y|
            ≤ ((30 / √(1 - z ^ 8) ^ 5) * (1 + y ^ 4)) * |y| :=
              mul_le_mul_of_nonneg_right hb_1 (abs_nonneg y)
          _ = (30 / √(1 - z ^ 8) ^ 5) * (|y| * (1 + y ^ 4)) := by ring
          _ ≤ (30 / √ε ^ 5) * (3 * (1 + y ^ 6)) :=
              mul_le_mul hs5 hy1_4 (by positivity) (by positivity)
          _ = (90 / √ε ^ 5) * (1 + y ^ 6) := by ring
      have ht3 : |((l : ℝ) / 4) * chiTheta (z ^ 8) y| ≤ (180 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, abs_of_nonneg (by positivity)]
        exact (mul_le_mul hl4 (hb_0.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity)))
          (abs_nonneg _) (by norm_num)).trans_eq (by ring)
      have hsA := abs_add_le (chiTheta'' (z ^ 8) y - y * chiTheta' (z ^ 8) y)
        (((l : ℝ) / 4) * chiTheta (z ^ 8) y)
      have hsB := abs_sub_le (chiTheta'' (z ^ 8) y) 0 (y * chiTheta' (z ^ 8) y)
      rw [sub_zero, zero_sub, abs_neg] at hsB
      set S := (1 / √ε ^ 5) * (1 + y ^ 6)
      have h60 : (60 / √ε ^ 5) * (1 + y ^ 6) = 60 * S := by dsimp only [S]; ring
      have h90 : (90 / √ε ^ 5) * (1 + y ^ 6) = 90 * S := by dsimp only [S]; ring
      have h180 : (180 / √ε ^ 5) * (1 + y ^ 6) = 180 * S := by dsimp only [S]; ring
      have h330 : (330 / √ε ^ 5) * (1 + y ^ 6) = 330 * S := by dsimp only [S]; ring
      linarith
    have hq_b := hmultQ_le z hz
    have hW_b : |eval ω W| ≤ 1 + eval ω W ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω W - 1), sq_nonneg (eval ω W + 1)]
    dsimp only [G2]; rw [abs_mul, abs_mul]
    have h12 := mul_le_mul hq_b hsum_mid (abs_nonneg _) (by positivity)
    have h123 := mul_le_mul h12 hW_b (by positivity) (by positivity)
    refine h123.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow]; dsimp only [y]; ring
  have hswap3 : ∫ ω, (∫ z in ε..(1 - ε), G3 ω z) ∂(stdGaussian d)
      = ∫ z in ε..(1 - ε), (∫ ω, G3 ω z ∂(stdGaussian d)) := by
    refine integral_stdGaussian_intervalIntegral_swap hab ((1 + F ^ 4) * (1 + (uTot4P F * W) ^ 2))
      (C₀ := 3840 / (ε ^ (l + 16) * √ε ^ 5)) hG3_clamp_c fun ω z hz ↦ ?_
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hb_2 := (polyBoundC1_chiTheta' (pow_nonneg hz0 8)
      (pow_lt_one₀ hz0 hz1 (by decide))).bound' (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_2
    have hs5 : 30 / √(1 - z ^ 8) ^ 5 ≤ 30 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z8_ge_eps hε0 hz)) 5)
    have hq_b := hmultQ_le z hz
    have hUW_b : |eval ω (uTot4P F * W)| ≤ 1 + eval ω (uTot4P F * W) ^ 2 := by
      rw [abs_le]; constructor <;>
        nlinarith [sq_nonneg (eval ω (uTot4P F * W) - 1), sq_nonneg (eval ω (uTot4P F * W) + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    dsimp only [G3]; rw [abs_mul, abs_mul]
    have h12 := mul_le_mul hq_b (hb_2.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
      (abs_nonneg _) (by positivity)
    have h123 := mul_le_mul h12 hUW_b (by positivity) (by positivity)
    refine h123.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow] at h123 ⊢; ring
  have hftc_ω : ∀ ω : Fin d → ℝ,
      bdryStep2_4 k l ε (eval ω F) * eval ω W = (∫ z in ε..(1 - ε), G1 ω z)
        - ∫ z in ε..(1 - ε), G2 ω z := fun ω ↦ by
    have hcont1 : ContinuousOn (G1 ω) (Set.Icc ε (1 - ε)) :=
      (hG1_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps4_eq hz]
    have hcont2 : ContinuousOn (G2 ω) (Set.Icc ε (1 - ε)) :=
      (hG2_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps4_eq hz]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
      (f := fun z : ℝ ↦ 2 * z ^ 8 * multQ4 k l z * chiTheta (z ^ 8) (eval ω F) * eval ω W)
      (f' := fun z : ℝ ↦ G1 ω z - G2 ω z)
      (fun z hz ↦ by
        rw [Set.uIcc_of_le hab] at hz
        exact ((hasDerivAt_multQ4_chi hk hl (lt_of_lt_of_le hε0 hz.1)
          (by linarith [hz.2]) (eval ω F)).mul_const (eval ω W)).congr_deriv
          (by dsimp only [G1, G2]; ring))
      ((hcont1.intervalIntegrable_of_Icc hab).sub (hcont2.intervalIntegrable_of_Icc hab))
    rw [intervalIntegral.integral_sub (hcont1.intervalIntegrable_of_Icc hab)
      (hcont2.intervalIntegrable_of_Icc hab)] at hftc
    unfold bdryStep2_4
    linarith
  have hi_bdry : Integrable (fun ω ↦ bdryStep2_4 k l ε (eval ω F) * eval ω W) (stdGaussian d) := by
    refine integrable_of_abs_le_eval
      (((continuous_bdryStep2_4_comp k l hε0 hab (continuous_eval F)).mul
        (continuous_eval W)).aestronglyMeasurable)
      (C (65000000 * √ε) * (1 + F ^ 4) * (1 + W ^ 2)) fun ω ↦ ?_
    have hb := abs_bdryStep2_4_le hk hl hε0 (by linarith) (eval ω F)
    have hW_b : |eval ω W| ≤ 1 + eval ω W ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω W - 1), sq_nonneg (eval ω W + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    rw [abs_mul]
    have hm := mul_le_mul hb hW_b (abs_nonneg _) (by positivity)
    refine hm.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow, eval_C]
  have hi_G1 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), G1 ω z) (stdGaussian d) := by
    refine integrable_of_abs_le_eval ?_
      (C (240 / (ε ^ (k + 8) * √ε ^ 5)) * ((1 + F ^ 4) * (1 + W ^ 2))) fun ω ↦ ?_
    · have hcongr_c : (fun ω : Fin d → ℝ ↦ ∫ z in ε..(1 - ε), G1 ω z)
          = fun ω ↦ ∫ z in ε..(1 - ε), G1 ω (clampEps4 ε z) := by
        ext ω; refine intervalIntegral.integral_congr fun z hz ↦ ?_
        rw [Set.uIcc_of_le hab] at hz; rw [clampEps4_eq hz]
      rw [hcongr_c]
      exact (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        (f := fun (ω : Fin d → ℝ) (z : ℝ) ↦ G1 ω (clampEps4 ε z))
        hG1_clamp_c ε (1 - ε)).aestronglyMeasurable
    · have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const (a := ε) (b := 1 - ε)
        (f := G1 ω) (C := (240 / (ε ^ (k + 8) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)))
        fun z hz ↦ by
          rw [Set.uIoc_of_le hab] at hz
          rw [Real.norm_eq_abs]
          exact hG1_bnd ω z ⟨hz.1.le, hz.2⟩
      rw [Real.norm_eq_abs] at hnorm
      have hlen : |(1 - ε) - ε| ≤ 1 := by rw [abs_of_nonneg (by linarith)]; linarith
      have hpos_C : 0 ≤ (240 / (ε ^ (k + 8) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)) := by
        simp only [map_mul, map_add, map_one, map_pow]
        have : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
        positivity
      calc |∫ z in ε..(1 - ε), G1 ω z|
          ≤ (240 / (ε ^ (k + 8) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)) :=
            hnorm.trans (mul_le_of_le_one_right hpos_C hlen)
        _ = eval ω (C (240 / (ε ^ (k + 8) * √ε ^ 5)) * ((1 + F ^ 4) * (1 + W ^ 2))) := by
            simp only [map_mul, eval_C]
  have hi_G2 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), G2 ω z) (stdGaussian d) := by
    have hEq : (fun ω ↦ ∫ z in ε..(1 - ε), G2 ω z)
        = fun ω ↦ (∫ z in ε..(1 - ε), G1 ω z) - bdryStep2_4 k l ε (eval ω F) * eval ω W :=
      funext fun ω ↦ by linarith [hftc_ω ω]
    rw [hEq]; exact hi_G1.sub hi_bdry
  have hint_eq : (∫ ω, bdryStep2_4 k l ε (eval ω F) * eval ω W ∂(stdGaussian d))
      = (∫ ω, (∫ z in ε..(1 - ε), G1 ω z) ∂(stdGaussian d))
        - ∫ ω, (∫ z in ε..(1 - ε), G2 ω z) ∂(stdGaussian d) := by
    rw [← integral_sub hi_G1 hi_G2]
    exact integral_congr_ae (Eventually.of_forall hftc_ω)
  rw [hswap1, hswap2] at hint_eq
  have hG1_congr : (∫ z in ε..(1 - ε), (∫ ω, G1 ω z ∂(stdGaussian d)))
      = ∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
          * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω W ∂(stdGaussian d)) := by
    refine intervalIntegral.integral_congr fun z _ ↦ ?_
    dsimp only [G1]
    simp_rw [mul_assoc (8 * z ^ 7 * (-z ^ 8 * multM4 k z))]
    exact integral_const_mul _ _
  have hG2_congr : (∫ z in ε..(1 - ε), (∫ ω, G2 ω z ∂(stdGaussian d)))
      = -(1 / 4) * ∫ z in ε..(1 - ε), (∫ ω, G3 ω z ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hst := chaos4_two_step_stein hF hunit houW
      (polyBoundC1_chiTheta (pow_nonneg hz0 8) hz8_lt1)
      (polyBoundC1_chiTheta' (pow_nonneg hz0 8) hz8_lt1)
    dsimp only [G2, G3]
    have hp1 : (∫ ω, 8 * z ^ 7 * multQ4 k l z
          * (chiTheta'' (z ^ 8) (eval ω F) - eval ω F * chiTheta' (z ^ 8) (eval ω F)
            + ((l : ℝ) / 4) * chiTheta (z ^ 8) (eval ω F)) * eval ω W ∂(stdGaussian d))
        = (8 * z ^ 7 * multQ4 k l z) * ∫ ω,
            (chiTheta'' (z ^ 8) (eval ω F) - eval ω F * chiTheta' (z ^ 8) (eval ω F)
              + ((l : ℝ) / 4) * chiTheta (z ^ 8) (eval ω F)) * eval ω W ∂(stdGaussian d) := by
      simp_rw [mul_assoc (8 * z ^ 7 * multQ4 k l z)]
      exact integral_const_mul _ _
    have hp2 : (∫ ω, 8 * z ^ 7 * multQ4 k l z * chiTheta'' (z ^ 8) (eval ω F)
          * eval ω (uTot4P F * W) ∂(stdGaussian d))
        = (8 * z ^ 7 * multQ4 k l z) * ∫ ω,
            chiTheta'' (z ^ 8) (eval ω F) * eval ω (uTot4P F) * eval ω W ∂(stdGaussian d) := by
      rw [← integral_const_mul]
      exact integral_congr_ae (Eventually.of_forall fun ω ↦ by simp only [map_mul]; ring)
    rw [hp1, hst, hp2]
    ring
  have hG3_ker : (cGauss / 2) * (∫ ω, (∫ z in ε..(1 - ε), G3 ω z) ∂(stdGaussian d))
      = ∫ ω, kernelJ4 k l ε (eval ω F) * eval ω (uTot4P F * W) ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    dsimp only [G3]; unfold kernelJ4
    rw [intervalIntegral.integral_mul_const]
    ring
  rw [hG1_congr, hG2_congr, ← hswap3] at hint_eq
  linear_combination -(cGauss / 32) * hint_eq - (1 / 64) * hG3_ker

private lemma contr_ub1000_sq_ge :
    ∀ j ∈ ([2, 4, 6] : List ℕ), ∀ k ∈ ([2, 4, 6] : List ℕ),
    ∀ l ∈ ([0, 2, 4, 6, 8, 10, 12] : List ℕ),
      0 ≤ nearGauss4ContrUb1000 j k l ∧
      1000000 * (contrSqExact4 j k l : Int) ≤ (nearGauss4ContrUb1000 j k l) ^ 2 := by
  decide +kernel

private lemma nearGauss4Tri_eq :
    ∀ j ∈ ([2, 4, 6] : List ℕ), ∀ k ∈ ([2, 4, 6] : List ℕ),
      nearGauss4TriA j k
        = (nearGauss4Env k 0).1 * nearGauss4ContrUb1000 j k 0
          + (nearGauss4Env k 2).1 * nearGauss4ContrUb1000 j k 2
          + (nearGauss4Env k 4).1 * nearGauss4ContrUb1000 j k 4
          + (nearGauss4Env k 6).1 * nearGauss4ContrUb1000 j k 6
          + (nearGauss4Env k 8).1 * nearGauss4ContrUb1000 j k 8
          + (nearGauss4Env k 10).1 * nearGauss4ContrUb1000 j k 10
          + (nearGauss4Env k 12).1 * nearGauss4ContrUb1000 j k 12 ∧
      nearGauss4TriD j k
        = (nearGauss4Env k 0).2.1 * nearGauss4ContrUb1000 j k 0
          + (nearGauss4Env k 2).2.1 * nearGauss4ContrUb1000 j k 2
          + (nearGauss4Env k 4).2.1 * nearGauss4ContrUb1000 j k 4
          + (nearGauss4Env k 6).2.1 * nearGauss4ContrUb1000 j k 6
          + (nearGauss4Env k 8).2.1 * nearGauss4ContrUb1000 j k 8
          + (nearGauss4Env k 10).2.1 * nearGauss4ContrUb1000 j k 10
          + (nearGauss4Env k 12).2.1 * nearGauss4ContrUb1000 j k 12 := by
  decide +kernel

/-- Sum of `prodProj4 F j k l` across `j ∈ {2, 4, 6}`. -/
private def Wkl4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k l : ℕ) : MvPolynomial (Fin d) ℝ :=
  prodProj4 F 2 k l + prodProj4 F 4 k l + prodProj4 F 6 k l

set_option maxHeartbeats 800000 in
/-- Bound on a single `(k, ℓ)` two-step kernel mode against `Wkl4 F k l` for any upper bounds
`U2, U4, U6, UT2 ≥ 0` on the `L²` norms of `u2cP, u4cP, u6cP, uTot4P`. -/
private lemma single_mode_kernelJ4_bound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500)
    {U2 U4 U6 UT2 : ℝ} (hU2 : 0 ≤ U2) (hU4 : 0 ≤ U4) (hU6 : 0 ≤ U6) (hUT2 : 0 ≤ UT2)
    (hu2_sq : gaussE d (u2cP F ^ 2) ≤ U2 ^ 2)
    (hu4_sq : gaussE d (u4cP F ^ 2) ≤ U4 ^ 2)
    (hu6_sq : gaussE d (u6cP F ^ 2) ≤ U6 ^ 2)
    (hut2_sq : gaussE d (uTot4P F ^ 2) ≤ UT2 ^ 2)
    {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    let U (m : ℕ) : ℝ := if m = 2 then U2 else if m = 4 then U4 else U6
    let UT4 : ℝ := (1968 / 1000) * U2 + (5028 / 1000) * U4 + (13695 / 1000) * U6
    let WSum : ℝ := ((nearGauss4ContrUb1000 2 k l : ℝ) / 1000) * U2 * U k
      + ((nearGauss4ContrUb1000 4 k l : ℝ) / 1000) * U4 * U k
      + ((nearGauss4ContrUb1000 6 k l : ℝ) / 1000) * U6 * U k
    let cTerm : ℝ := if l = 2 ∨ l = 4 ∨ l = 6 then
      ((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000 * U l * WSum else 0
    |∫ ω, kernelJ4 k l ε (eval ω F) * eval ω (uTot4P F * Wkl4 F k l) ∂(stdGaussian d)|
      ≤ cTerm
        + (((nearGauss4Env k l).1 : ℝ) / 10000000) * UT2 * WSum
        + (((nearGauss4Env k l).2.1 : ℝ) / 10000000) * (274 / 100) * UT4 * WSum
        + 100000 * √ε * ∫ ω, |eval ω ((1 + F ^ 2) * uTot4P F * Wkl4 F k l)| ∂(stdGaussian d) := by
  intro U UT4 WSum cTerm
  have hE := gaussE_isGaussianExpectation d
  have hUk_nn : ∀ m : ℕ, 0 ≤ U m := fun m ↦ by dsimp only [U]; split_ifs <;> assumption
  have hUk_sq : ∀ {m : ℕ}, m = 2 ∨ m = 4 ∨ m = 6 → gaussE d (uMode4P F m ^ 2) ≤ (U m) ^ 2 := by
    intro m hm; rcases hm with rfl | rfl | rfl <;> simp [uMode4P, U, hu2_sq, hu4_sq, hu6_sq]
  have hk_m : k ∈ ([2, 4, 6] : List ℕ) := by rcases hk with rfl | rfl | rfl <;> decide
  have hl_m : l ∈ ([0, 2, 4, 6, 8, 10, 12] : List ℕ) := by
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  have hproj_sq : ∀ {j : ℕ}, (hj : j = 2 ∨ j = 4 ∨ j = 6) →
      0 ≤ ((nearGauss4ContrUb1000 j k l : ℝ) / 1000) * U j * U k ∧
      gaussE d (prodProj4 F j k l ^ 2)
        ≤ (((nearGauss4ContrUb1000 j k l : ℝ) / 1000) * U j * U k) ^ 2 := by
    intro j hj
    have hj_m : j ∈ ([2, 4, 6] : List ℕ) := by rcases hj with rfl | rfl | rfl <;> decide
    obtain ⟨hc_nn, hc_sq⟩ := contr_ub1000_sq_ge j hj_m k hk_m l hl_m
    have hc_nnR : (0 : ℝ) ≤ (nearGauss4ContrUb1000 j k l : ℝ) := by exact_mod_cast hc_nn
    have hc_sqR : (contrSqExact4 j k l : ℝ)
        ≤ ((nearGauss4ContrUb1000 j k l : ℝ) / 1000) ^ 2 := by
      rw [div_pow, le_div_iff₀ (by norm_num)]
      have hcast : (1000000 * (contrSqExact4 j k l : Int) : ℝ)
          ≤ ((nearGauss4ContrUb1000 j k l) ^ 2 : ℝ) := by exact_mod_cast hc_sq
      push_cast at hcast; linarith
    refine ⟨mul_nonneg (mul_nonneg (div_nonneg hc_nnR (by norm_num)) (hUk_nn j)) (hUk_nn k), ?_⟩
    have hb := hF.gE_prodProj4_sq_le hj hk hl
    have hm1 := mul_le_mul hc_sqR (hUk_sq hj) (gaussE_sq_nonneg _) (sq_nonneg _)
    have hm2 := mul_le_mul hm1 (hUk_sq hk) (gaussE_sq_nonneg _)
      (mul_nonneg (sq_nonneg _) (sq_nonneg _))
    exact hb.trans (hm2.trans_eq (by ring))
  obtain ⟨hw2_nn, hp2_sq⟩ := hproj_sq (Or.inl rfl)
  obtain ⟨hw4_nn, hp4_sq⟩ := hproj_sq (Or.inr (Or.inl rfl))
  obtain ⟨hw6_nn, hp6_sq⟩ := hproj_sq (Or.inr (Or.inr rfl))
  have hW_sq : gaussE d (Wkl4 F k l ^ 2) ≤ WSum ^ 2 := by
    dsimp only [Wkl4, WSum, U] at hp2_sq hp4_sq hp6_sq hw2_nn hw4_nn hw6_nn ⊢
    simp only [↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
      show ¬(6 = 4) by decide] at hp2_sq hp4_sq hp6_sq hw2_nn hw4_nn hw6_nn
    exact gE_add3_sq_le _ _ _ hw2_nn hw4_nn hw6_nn hp2_sq hp4_sq hp6_sq
  have hWSum_nn : 0 ≤ WSum := by
    dsimp only [WSum, U] at hw2_nn hw4_nn hw6_nn ⊢
    simp only [↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
      show ¬(6 = 4) by decide] at hw2_nn hw4_nn hw6_nn
    linarith
  have houW : ouL (Wkl4 F k l) = -(C (l : ℝ) * Wkl4 F k l) := by
    unfold Wkl4; rw [map_add, map_add, ouL_prodProj4, ouL_prodProj4, ouL_prodProj4]; ring
  set W := Wkl4 F k l
  set env := nearGauss4Env k l
  have hA_nn : (0 : ℝ) ≤ (env.1 : ℝ) := by
    dsimp only [env]; unfold nearGauss4Env
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  have hD_nn : (0 : ℝ) ≤ (env.2.1 : ℝ) := by
    dsimp only [env]; unfold nearGauss4Env
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  have hi_ker : Integrable (fun ω ↦
      (kernelJ4 k l ε (eval ω F) - cCenter4 k l ε) * eval ω (uTot4P F * W)) (stdGaussian d) := by
    refine integrable_of_abs_le_eval ?_
      ((C ((env.1 : ℝ) / 10000000) + C ((env.2.1 : ℝ) / 10000000) * (C (7 / 4) + F ^ 2)
          + C (100000 * √ε) * (1 + F ^ 2)) * (1 + (uTot4P F * W) ^ 2)) fun ω ↦ ?_
    · have hab : ε ≤ 1 - ε := by linarith
      have hker_c : Continuous (kernelJ4 k l ε) := by
        have hcongr_k : kernelJ4 k l ε = fun x : ℝ ↦ (cGauss / 2) * ∫ z in ε..(1 - ε),
            8 * (clampEps4 ε z) ^ 7 * multQ4 k l (clampEps4 ε z)
              * chiTheta'' ((clampEps4 ε z) ^ 8) x := by
          ext x; unfold kernelJ4; congr 1
          refine intervalIntegral.integral_congr fun z hz ↦ ?_
          rw [Set.uIcc_of_le hab] at hz; rw [clampEps4_eq hz]
        rw [hcongr_k]
        refine continuous_const.mul
          (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
            (f := fun (x : ℝ) (z : ℝ) ↦
              8 * (clampEps4 ε z) ^ 7 * multQ4 k l (clampEps4 ε z)
                * chiTheta'' ((clampEps4 ε z) ^ 8) x) ?_ ε (1 - ε))
        have hζ : Continuous fun p : ℝ × ℝ ↦ clampEps4 ε p.2 :=
          (continuous_clampEps4 ε).comp continuous_snd
        exact (((continuous_const.mul (hζ.pow 7)).mul
          (continuous_multQ4_comp k l hζ fun p ↦ clampEps4_pos hε0 p.2)).mul
          (continuous_chiTheta''_comp4 (hζ.pow 8) continuous_fst
            fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2))
      exact (((hker_c.comp (continuous_eval F)).sub continuous_const).mul
        (continuous_eval (uTot4P F * W))).aestronglyMeasurable
    · have henv := kernelJ4_envelope hk hl hε0 hε_hi (eval ω F)
      have hS7 : (nearGauss4Scale7 : ℝ) = 10000000 := by unfold nearGauss4Scale7; norm_num
      rw [hS7, add_div] at henv
      have hmax_le : max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) ≤ 7 / 4 + eval ω F ^ 2 :=
        max_le (by linarith [sq_nonneg (eval ω F)]) (by linarith)
      have hD_step : ((env.2.1 : ℝ) * max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4)) / 10000000
          ≤ ((env.2.1 : ℝ) / 10000000) * (7 / 4 + eval ω F ^ 2) := by
        rw [mul_div_right_comm]
        exact mul_le_mul_of_nonneg_left hmax_le (div_nonneg hD_nn (by norm_num))
      dsimp only [env] at hD_step
      have henv' : |kernelJ4 k l ε (eval ω F) - cCenter4 k l ε|
          ≤ ((env.1 : ℝ) / 10000000 + ((env.2.1 : ℝ) / 10000000) * (7 / 4 + eval ω F ^ 2)
              + 100000 * √ε * (1 + eval ω F ^ 2)) := by
        dsimp only [env]; linarith
      have hUW_abs : |eval ω (uTot4P F * W)| ≤ 1 + eval ω (uTot4P F * W) ^ 2 := by
        rw [abs_le]; constructor <;>
          nlinarith [sq_nonneg (eval ω (uTot4P F * W) - 1), sq_nonneg (eval ω (uTot4P F * W) + 1)]
      rw [abs_mul]
      have hprod := mul_le_mul henv' hUW_abs (abs_nonneg _) (by positivity)
      refine hprod.trans (le_of_eq ?_)
      simp only [map_mul, map_add, map_one, map_pow, eval_C]
  have hsplit_int : (∫ ω, kernelJ4 k l ε (eval ω F) * eval ω (uTot4P F * W) ∂(stdGaussian d))
      = cCenter4 k l ε * gaussE d (uTot4P F * W)
        + ∫ ω, (kernelJ4 k l ε (eval ω F) - cCenter4 k l ε) * eval ω (uTot4P F * W)
            ∂(stdGaussian d) := by
    have hc_int : Integrable (fun ω ↦ cCenter4 k l ε * eval ω (uTot4P F * W)) (stdGaussian d) :=
      (integrable_eval (uTot4P F * W)).const_mul (cCenter4 k l ε)
    have hadd := integral_add hc_int hi_ker
    rw [integral_const_mul, ← gaussE_apply] at hadd
    exact Eq.trans (integral_congr_ae (Eventually.of_forall fun _ ↦ by ring)) hadd
  -- 1. Centering term `|cCenter4 k l ε * gaussE d (uTot4P F * W)| ≤ cTerm`:
  have hc_bound : |cCenter4 k l ε * gaussE d (uTot4P F * W)| ≤ cTerm := by
    rw [uTot4P_eq_sum, add_mul, add_mul, map_add, map_add]
    have h2 : ouL (u2cP F) = -(C 2 * u2cP F) := by simpa [uMode4P] using hF.ouL_uMode4P 2
    have h4 : ouL (u4cP F) = -(C 4 * u4cP F) := by simpa [uMode4P] using hF.ouL_uMode4P 4
    have h6 : ouL (u6cP F) = -(C 6 * u6cP F) := by simpa [uMode4P] using hF.ouL_uMode4P 6
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · have o2 := gE_orthog_of_ouL hE h2 houW (by norm_num)
      have o4 := gE_orthog_of_ouL hE h4 houW (by norm_num)
      have o6 := gE_orthog_of_ouL hE h6 houW (by norm_num)
      dsimp only [cTerm]; simp [o2, o4, o6]
    · have o4 := gE_orthog_of_ouL hE h4 houW (by norm_num)
      have o6 := gE_orthog_of_ouL hE h6 houW (by norm_num)
      rw [o4, o6, add_zero, add_zero, cCenter4_eq_of_mem_246 hk (Or.inl rfl) ε, abs_mul, abs_div]
      have hS7 : |(nearGauss4Scale7 : ℝ)| = 10000000 := by unfold nearGauss4Scale7; norm_num
      have hcA : |((nearGauss4Env k 2).2.2 : ℝ)|
          = ((Int.natAbs (nearGauss4Env k 2).2.2 : Int) : ℝ) := by
        exact_mod_cast Int.abs_eq_natAbs _
      rw [hS7, hcA]
      have hcs := gE_mul_le_of_sq_le (u2cP F) W hU2 hWSum_nn hu2_sq hW_sq
      dsimp only [cTerm, U]
      simp only [true_or, ↓reduceIte]
      exact (mul_le_mul_of_nonneg_left hcs (by positivity)).trans_eq (by ring)
    · have o2 := gE_orthog_of_ouL hE h2 houW (by norm_num)
      have o6 := gE_orthog_of_ouL hE h6 houW (by norm_num)
      rw [o2, o6, zero_add, add_zero, cCenter4_eq_of_mem_246 hk (Or.inr (Or.inl rfl)) ε,
        abs_mul, abs_div]
      have hS7 : |(nearGauss4Scale7 : ℝ)| = 10000000 := by unfold nearGauss4Scale7; norm_num
      have hcA : |((nearGauss4Env k 4).2.2 : ℝ)|
          = ((Int.natAbs (nearGauss4Env k 4).2.2 : Int) : ℝ) := by
        exact_mod_cast Int.abs_eq_natAbs _
      rw [hS7, hcA]
      have hcs := gE_mul_le_of_sq_le (u4cP F) W hU4 hWSum_nn hu4_sq hW_sq
      dsimp only [cTerm, U]
      simp only [or_true, true_or, ↓reduceIte, show ¬(4 = 2) by decide]
      exact (mul_le_mul_of_nonneg_left hcs (by positivity)).trans_eq (by ring)
    · have o2 := gE_orthog_of_ouL hE h2 houW (by norm_num)
      have o4 := gE_orthog_of_ouL hE h4 houW (by norm_num)
      rw [o2, o4, add_zero, zero_add, cCenter4_eq_of_mem_246 hk (Or.inr (Or.inr rfl)) ε,
        abs_mul, abs_div]
      have hS7 : |(nearGauss4Scale7 : ℝ)| = 10000000 := by unfold nearGauss4Scale7; norm_num
      have hcA : |((nearGauss4Env k 6).2.2 : ℝ)|
          = ((Int.natAbs (nearGauss4Env k 6).2.2 : Int) : ℝ) := by
        exact_mod_cast Int.abs_eq_natAbs _
      rw [hS7, hcA]
      have hcs := gE_mul_le_of_sq_le (u6cP F) W hU6 hWSum_nn hu6_sq hW_sq
      dsimp only [cTerm, U]
      simp only [or_true, ↓reduceIte, show ¬(6 = 2) by decide, show ¬(6 = 4) by decide]
      exact (mul_le_mul_of_nonneg_left hcs (by positivity)).trans_eq (by ring)
    · have o2 := gE_orthog_of_ouL hE h2 houW (by norm_num)
      have o4 := gE_orthog_of_ouL hE h4 houW (by norm_num)
      have o6 := gE_orthog_of_ouL hE h6 houW (by norm_num)
      dsimp only [cTerm]; simp [o2, o4, o6]
    · have o2 := gE_orthog_of_ouL hE h2 houW (by norm_num)
      have o4 := gE_orthog_of_ouL hE h4 houW (by norm_num)
      have o6 := gE_orthog_of_ouL hE h6 houW (by norm_num)
      dsimp only [cTerm]; simp [o2, o4, o6]
    · have o2 := gE_orthog_of_ouL hE h2 houW (by norm_num)
      have o4 := gE_orthog_of_ouL hE h4 houW (by norm_num)
      have o6 := gE_orthog_of_ouL hE h6 houW (by norm_num)
      dsimp only [cTerm]; simp [o2, o4, o6]
  -- 2. Constant `A` and shifted `D_kl * max (7/4) (x^2 - 7/4)` envelope integrals:
  have hA_int : ∫ ω, |eval ω (uTot4P F * W)| ∂(stdGaussian d) ≤ UT2 * WSum :=
    integral_abs_eval_mul_le (uTot4P F) W hUT2 hWSum_nn hut2_sq hW_sq
  have hD_int : ∫ ω, max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (uTot4P F * W)|
        ∂(stdGaussian d)
      ≤ (274 / 100) * UT4 * WSum := by
    have hF8 := gE_max_seven_quarters_four_le hF hunit hs
    obtain ⟨m2, m4, m6⟩ := hF.uMode4P_pow4_le
    have u2_4 : gaussE d (u2cP F ^ 4) ≤ ((1968 / 1000) * U2) ^ 4 := by
      have h1 : (gaussE d (u2cP F ^ 2)) ^ 2 ≤ (U2 ^ 2) ^ 2 :=
        pow_le_pow_left₀ (gaussE_sq_nonneg _) hu2_sq 2
      have h2 : (15 : ℝ) * (U2 ^ 2) ^ 2 ≤ ((1968 / 1000) * U2) ^ 4 := by
        rw [mul_pow, show (U2 ^ 2) ^ 2 = U2 ^ 4 by ring]
        exact mul_le_mul_of_nonneg_right (by norm_num) (by positivity)
      linarith
    have u4_4 : gaussE d (u4cP F ^ 4) ≤ ((5028 / 1000) * U4) ^ 4 := by
      have h1 : (gaussE d (u4cP F ^ 2)) ^ 2 ≤ (U4 ^ 2) ^ 2 :=
        pow_le_pow_left₀ (gaussE_sq_nonneg _) hu4_sq 2
      have h2 : (639 : ℝ) * (U4 ^ 2) ^ 2 ≤ ((5028 / 1000) * U4) ^ 4 := by
        rw [mul_pow, show (U4 ^ 2) ^ 2 = U4 ^ 4 by ring]
        exact mul_le_mul_of_nonneg_right (by norm_num) (by positivity)
      linarith
    have u6_4 : gaussE d (u6cP F ^ 4) ≤ ((13695 / 1000) * U6) ^ 4 := by
      have h1 : (gaussE d (u6cP F ^ 2)) ^ 2 ≤ (U6 ^ 2) ^ 2 :=
        pow_le_pow_left₀ (gaussE_sq_nonneg _) hu6_sq 2
      have h2 : (35169 : ℝ) * (U6 ^ 2) ^ 2 ≤ ((13695 / 1000) * U6) ^ 4 := by
        rw [mul_pow, show (U6 ^ 2) ^ 2 = U6 ^ 4 by ring]
        exact mul_le_mul_of_nonneg_right (by norm_num) (by positivity)
      linarith
    have hut4_le : gaussE d (uTot4P F ^ 4) ≤ UT4 ^ 4 := by
      rw [uTot4P_eq_sum]
      exact gE_add3_four_le (u2cP F) (u4cP F) (u6cP F)
        (by positivity) (by positivity) (by positivity) u2_4 u4_4 u6_4
    have hUT4_nn : 0 ≤ UT4 := by dsimp only [UT4]; positivity
    exact integral_max_sq_abs_eval_mul_le F (uTot4P F) W (by norm_num) hUT4_nn hWSum_nn
      hF8 hut4_le hW_sq
  have hi_max_UW : Integrable
      (fun ω ↦ max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (uTot4P F * W)|)
      (stdGaussian d) := by
    refine (integrable_eval ((C (7 / 4) + F ^ 2) * (uTot4P F * W))).norm.mono'
      ((continuous_const.max (((continuous_eval F).pow 2).sub continuous_const)).mul
        (continuous_eval (uTot4P F * W)).abs).aestronglyMeasurable
      (Eventually.of_forall fun ω ↦ ?_)
    have hnn : 0 ≤ max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (uTot4P F * W)| :=
      mul_nonneg ((by norm_num : (0 : ℝ) ≤ 7 / 4).trans (le_max_left _ _)) (abs_nonneg _)
    have hub : max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) ≤ 7 / 4 + eval ω F ^ 2 :=
      max_le (by linarith [sq_nonneg (eval ω F)]) (by linarith)
    have h1 : 0 ≤ (7 / 4 : ℝ) + eval ω F ^ 2 := by positivity
    rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg hnn,
      map_mul (eval ω) (C (7 / 4) + F ^ 2), abs_mul, map_add, eval_C, map_pow, abs_of_nonneg h1]
    exact mul_le_mul_of_nonneg_right hub (abs_nonneg _)
  have hdev_int : |∫ ω, (kernelJ4 k l ε (eval ω F) - cCenter4 k l ε) * eval ω (uTot4P F * W)
        ∂(stdGaussian d)|
      ≤ ((env.1 : ℝ) / 10000000) * (∫ ω, |eval ω (uTot4P F * W)| ∂(stdGaussian d))
        + ((env.2.1 : ℝ) / 10000000)
          * (∫ ω, max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (uTot4P F * W)| ∂(stdGaussian d))
        + 100000 * √ε * ∫ ω, |eval ω ((1 + F ^ 2) * uTot4P F * W)| ∂(stdGaussian d) := by
    refine abs_integral_le_integral_abs.trans ?_
    have hiR1 : Integrable (fun ω ↦ ((env.1 : ℝ) / 10000000) * |eval ω (uTot4P F * W)|)
        (stdGaussian d) := (integrable_eval (uTot4P F * W)).norm.const_mul _
    have hiR2 : Integrable (fun ω ↦ ((env.2.1 : ℝ) / 10000000)
        * (max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (uTot4P F * W)|))
        (stdGaussian d) := hi_max_UW.const_mul _
    have hiR3 : Integrable (fun ω ↦ (100000 * √ε) * |eval ω ((1 + F ^ 2) * uTot4P F * W)|)
        (stdGaussian d) := (integrable_eval ((1 + F ^ 2) * uTot4P F * W)).norm.const_mul _
    have hiR12 := hiR1.fun_add hiR2
    have hm := integral_mono hi_ker.abs (hiR12.fun_add hiR3) fun ω ↦ by
      dsimp only [Pi.abs_apply]
      rw [abs_mul]
      have henv := kernelJ4_envelope hk hl hε0 hε_hi (eval ω F)
      have hS7 : (nearGauss4Scale7 : ℝ) = 10000000 := by unfold nearGauss4Scale7; norm_num
      rw [hS7, add_div] at henv
      have hmul := mul_le_mul_of_nonneg_right henv (abs_nonneg (eval ω (uTot4P F * W)))
      have heq1 : ((env.2.1 : ℝ) * max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4)) / 10000000
            * |eval ω (uTot4P F * W)|
          = ((env.2.1 : ℝ) / 10000000)
            * (max (7 / 4 : ℝ) (eval ω F ^ 2 - 7 / 4) * |eval ω (uTot4P F * W)|) := by ring
      have heq2 : 100000 * √ε * (1 + eval ω F ^ 2) * |eval ω (uTot4P F * W)|
          = 100000 * √ε * |eval ω ((1 + F ^ 2) * uTot4P F * W)| := by
        have h1F2 : 0 ≤ 1 + eval ω F ^ 2 := by positivity
        simp only [map_mul, map_add, map_one, map_pow, abs_mul, abs_of_nonneg h1F2]
        ring
      dsimp only [env] at hmul heq1 ⊢
      linarith
    rw [integral_add hiR12 hiR3, integral_add hiR1 hiR2,
      integral_const_mul, integral_const_mul, integral_const_mul] at hm
    exact hm
  rw [hsplit_int]
  have htri := abs_add_le (cCenter4 k l ε * gaussE d (uTot4P F * W))
    (∫ ω, (kernelJ4 k l ε (eval ω F) - cCenter4 k l ε) * eval ω (uTot4P F * W) ∂(stdGaussian d))
  have hmA := mul_le_mul_of_nonneg_left hA_int (div_nonneg hA_nn (by norm_num : (0 : ℝ) ≤ 10000000))
  have hmD := mul_le_mul_of_nonneg_left hD_int (div_nonneg hD_nn (by norm_num : (0 : ℝ) ≤ 10000000))
  rw [← mul_assoc] at hmA
  rw [← mul_assoc, ← mul_assoc] at hmD
  dsimp only [env] at hdev_int hmA hmD
  linarith

set_option maxHeartbeats 800000 in
private lemma step12_mode4_upper {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500)
    {U2 U4 U6 UT2 : ℝ} (hU2 : 0 ≤ U2) (hU4 : 0 ≤ U4) (hU6 : 0 ≤ U6) (hUT2 : 0 ≤ UT2)
    (hu2_sq : gaussE d (u2cP F ^ 2) ≤ U2 ^ 2)
    (hu4_sq : gaussE d (u4cP F ^ 2) ≤ U4 ^ 2)
    (hu6_sq : gaussE d (u6cP F ^ 2) ≤ U6 ^ 2)
    (hut2_sq : gaussE d (uTot4P F ^ 2) ≤ UT2 ^ 2)
    {k : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    let U (m : ℕ) : ℝ := if m = 2 then U2 else if m = 4 then U4 else U6
    let UT4 : ℝ := (1968 / 1000) * U2 + (5028 / 1000) * U4 + (13695 / 1000) * U6
    let WSum (l : ℕ) : ℝ := ((nearGauss4ContrUb1000 2 k l : ℝ) / 1000) * U2 * U k
      + ((nearGauss4ContrUb1000 4 k l : ℝ) / 1000) * U4 * U k
      + ((nearGauss4ContrUb1000 6 k l : ℝ) / 1000) * U6 * U k
    let modeTerm (l : ℕ) : ℝ :=
      (if l = 2 ∨ l = 4 ∨ l = 6 then
        ((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000 * U l * WSum l else 0)
      + (((nearGauss4Env k l).1 : ℝ) / 10000000) * UT2 * WSum l
      + (((nearGauss4Env k l).2.1 : ℝ) / 10000000) * (274 / 100) * UT4 * WSum l
    let bdryK : ℝ := (cGauss / 8) * 8500
        * (∫ ω, |eval ω ((1 + F ^ 6) * uMode4P F k)| ∂(stdGaussian d))
      + ∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ),
          ((cGauss / 32) * 65000000 * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl4 F k l)| ∂(stdGaussian d))
            + (100000 / 64)
              * ∫ ω, |eval ω ((1 + F ^ 2) * uTot4P F * Wkl4 F k l)| ∂(stdGaussian d))
    (cGauss / 8) * (∫ z in ε..(1 - ε), 8 * z ^ 7
        * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (uMode4P F k) ∂(stdGaussian d)))
      ≤ (1 / 64) * (∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), modeTerm l)
        + bdryK * √ε := by
  intro U UT4 WSum modeTerm bdryK
  have hab : ε ≤ 1 - ε := by linarith
  set uk := uMode4P F k
  rw [step1_psi4_decomp hF hunit hk hε0 hε_hi]
  have hu_prod : uTot4P F * uk
      = Wkl4 F k 0 + Wkl4 F k 2 + Wkl4 F k 4 + Wkl4 F k 6
        + Wkl4 F k 8 + Wkl4 F k 10 + Wkl4 F k 12 := by
    have hm2 := hF.uMode4P_mul_eq_sum_prodProj4 (Or.inl rfl) hk
    have hm4 := hF.uMode4P_mul_eq_sum_prodProj4 (Or.inr (Or.inl rfl)) hk
    have hm6 := hF.uMode4P_mul_eq_sum_prodProj4 (Or.inr (Or.inr rfl)) hk
    simp only [uMode4P, ↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
      show ¬(6 = 4) by decide] at hm2 hm4 hm6
    have hut : uTot4P F * uk = u2cP F * uk + u4cP F * uk + u6cP F * uk := by
      rw [uTot4P_eq_sum]; ring
    dsimp only [uk, uMode4P] at hut ⊢
    rw [hut, hm2, hm4, hm6]
    unfold Wkl4; ring
  have hb1_le : (cGauss / 8) * (∫ ω, bdryStep1_4 k ε (eval ω F) * eval ω uk ∂(stdGaussian d))
      ≤ (cGauss / 8) * 8500 * (∫ ω, |eval ω ((1 + F ^ 6) * uk)| ∂(stdGaussian d)) * √ε := by
    have h1 : |∫ ω, bdryStep1_4 k ε (eval ω F) * eval ω uk ∂(stdGaussian d)|
        ≤ 8500 * √ε * ∫ ω, |eval ω ((1 + F ^ 6) * uk)| ∂(stdGaussian d) := by
      refine abs_integral_le_integral_abs.trans ?_
      rw [← integral_const_mul]
      refine integral_mono ?_ ((integrable_eval ((1 + F ^ 6) * uk)).norm.const_mul _) fun ω ↦ ?_
      · refine (integrable_of_abs_le_eval
          (((continuous_bdryStep1_4_comp k hε0 hab (continuous_eval F)).mul
            (continuous_eval uk)).aestronglyMeasurable)
          (C (8500 * √ε) * ((1 + F ^ 6) * (1 + uk ^ 2))) fun x ↦ ?_).norm
        have hb := abs_bdryStep1_4_le hk hε0 (by linarith) (eval x F)
        have huk_b : |eval x uk| ≤ 1 + eval x uk ^ 2 := by
          rw [abs_le]; constructor <;>
            nlinarith [sq_nonneg (eval x uk - 1), sq_nonneg (eval x uk + 1)]
        have hy6_nn : 0 ≤ eval x F ^ 6 := Even.pow_nonneg (by decide) _
        dsimp only [Pi.mul_apply]; rw [abs_mul]
        exact (mul_le_mul hb huk_b (abs_nonneg _) (by positivity)).trans_eq
          (by simp only [map_mul, map_add, map_one, map_pow, eval_C]; ring)
      · dsimp only; simp only [abs_mul]
        have hb := abs_bdryStep1_4_le hk hε0 (by linarith) (eval ω F)
        have h1F6 : 0 ≤ 1 + eval ω F ^ 6 := by
          have : 0 ≤ eval ω F ^ 6 := Even.pow_nonneg (by decide) _; positivity
        have hm := mul_le_mul_of_nonneg_right hb (abs_nonneg (eval ω uk))
        simp only [map_mul, map_add, map_one, map_pow, abs_mul, abs_of_nonneg h1F6]
        linarith
    have hc_nn : 0 ≤ cGauss / 8 := div_nonneg cGauss_pos.le (by norm_num)
    linarith [mul_le_mul_of_nonneg_left ((le_abs_self _).trans h1) hc_nn]
  have hcont_chi_W : ∀ W : MvPolynomial (Fin d) ℝ,
      ContinuousOn (fun z : ℝ ↦ 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
        * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω W ∂(stdGaussian d)))
        (Set.Icc ε (1 - ε)) := fun W ↦ by
    refine (Continuous.continuousOn (f := fun z : ℝ ↦
        8 * (clampEps4 ε z) ^ 7 * (-(clampEps4 ε z) ^ 8 * multM4 k (clampEps4 ε z))
          * ∫ ω, chiTheta ((clampEps4 ε z) ^ 8) (eval ω F) * eval ω W ∂(stdGaussian d)) ?_).congr
      fun z hz ↦ by dsimp only; rw [clampEps4_eq hz]
    have hζ : Continuous (clampEps4 ε) := continuous_clampEps4 ε
    refine (((continuous_const.mul (hζ.pow 7)).mul
      (((hζ.pow 8).neg).mul (continuous_multM4_comp k hζ (clampEps4_pos hε0)))).mul ?_)
    refine continuous_of_dominated
      (bound := fun ω ↦ (30 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + W ^ 2))) ?_ ?_ ?_ ?_
    · intro z
      exact ((continuous_chiTheta_comp4 continuous_const (continuous_eval F)
        fun _ ↦ one_sub_clampEps4_pow8_pos hε0 hab z).mul (continuous_eval W)).aestronglyMeasurable
    · intro z
      have hzI := clampEps4_mem hab z
      have hz0 : 0 ≤ clampEps4 ε z := hε0.le.trans hzI.1
      have hz1 : clampEps4 ε z < 1 := by linarith [hzI.2]
      have h1z8 := one_sub_z8_ge_eps hε0 hzI
      exact Eventually.of_forall fun ω ↦ by
        rw [Real.norm_eq_abs, abs_mul]
        have hc := (polyBoundC1_chiTheta (pow_nonneg hz0 8)
          (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
        rw [show (2 * 2 : ℕ) = 4 from rfl] at hc
        have hs5 : 30 / √(1 - (clampEps4 ε z) ^ 8) ^ 5 ≤ 30 / √ε ^ 5 :=
          div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
            (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z8) 5)
        have hW_b : |eval ω W| ≤ 1 + eval ω W ^ 2 := by
          rw [abs_le]; constructor <;>
            nlinarith [sq_nonneg (eval ω W - 1), sq_nonneg (eval ω W + 1)]
        have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
        have hm := mul_le_mul (hc.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
          hW_b (abs_nonneg _) (by positivity)
        exact hm.trans_eq (by simp only [map_mul, map_add, map_one, map_pow]; ring)
    · exact (integrable_eval ((1 + F ^ 4) * (1 + W ^ 2))).const_mul _
    · exact Eventually.of_forall fun ω ↦
        (continuous_chiTheta_comp4 (hζ.pow 8) continuous_const
          (one_sub_clampEps4_pow8_pos hε0 hab)).mul continuous_const
  have hsum_chi : (∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
        * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (uTot4P F * uk) ∂(stdGaussian d)))
      = ∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ),
          ∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
            * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (Wkl4 F k l) ∂(stdGaussian d)) := by
    have hi : ∀ l : ℕ, IntervalIntegrable
        (fun z : ℝ ↦ 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
          * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (Wkl4 F k l) ∂(stdGaussian d)))
        volume ε (1 - ε) := fun l ↦ (hcont_chi_W (Wkl4 F k l)).intervalIntegrable_of_Icc hab
    have hsum7 : ∀ g : ℕ → ℝ, (∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), g l)
        = g 0 + (g 2 + (g 4 + (g 6 + (g 8 + (g 10 + g 12))))) := fun _ ↦ by simp
    rw [hsum7]
    rw [← intervalIntegral.integral_add (hi 10) (hi 12),
      ← intervalIntegral.integral_add (hi 8) ((hi 10).add (hi 12)),
      ← intervalIntegral.integral_add (hi 6) ((hi 8).add ((hi 10).add (hi 12))),
      ← intervalIntegral.integral_add (hi 4) ((hi 6).add ((hi 8).add ((hi 10).add (hi 12)))),
      ← intervalIntegral.integral_add (hi 2)
          ((hi 4).add ((hi 6).add ((hi 8).add ((hi 10).add (hi 12))))),
      ← intervalIntegral.integral_add (hi 0)
          ((hi 2).add ((hi 4).add ((hi 6).add ((hi 8).add ((hi 10).add (hi 12))))))]
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hint_W : ∀ P : MvPolynomial (Fin d) ℝ, Integrable (fun ω ↦ chiTheta (z ^ 8) (eval ω F)
        * eval ω P) (stdGaussian d) := fun P ↦
      ((polyBoundC1_chiTheta (pow_nonneg hz0 8) hz8_lt1).integrable P F).congr
        (Eventually.of_forall fun ω ↦ mul_comm _ _)
    rw [← mul_add, ← mul_add, ← mul_add, ← mul_add, ← mul_add, ← mul_add]
    congr 1
    rw [hu_prod]
    simp only [map_add, mul_add]
    have h02 := (hint_W (Wkl4 F k 0)).fun_add (hint_W (Wkl4 F k 2))
    have h04 := h02.fun_add (hint_W (Wkl4 F k 4))
    have h06 := h04.fun_add (hint_W (Wkl4 F k 6))
    have h08 := h06.fun_add (hint_W (Wkl4 F k 8))
    have h010 := h08.fun_add (hint_W (Wkl4 F k 10))
    rw [integral_add h010 (hint_W (Wkl4 F k 12)),
      integral_add h08 (hint_W (Wkl4 F k 10)),
      integral_add h06 (hint_W (Wkl4 F k 8)),
      integral_add h04 (hint_W (Wkl4 F k 6)),
      integral_add h02 (hint_W (Wkl4 F k 4)),
      integral_add (hint_W (Wkl4 F k 0)) (hint_W (Wkl4 F k 2))]
    ring
  have hl_bound : ∀ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ),
      (cGauss / 32) * (∫ z in ε..(1 - ε), 8 * z ^ 7 * (-z ^ 8 * multM4 k z)
          * (∫ ω, chiTheta (z ^ 8) (eval ω F) * eval ω (Wkl4 F k l) ∂(stdGaussian d)))
        ≤ (1 / 64) * modeTerm l
          + ((cGauss / 32) * 65000000
              * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl4 F k l)| ∂(stdGaussian d))
            + (100000 / 64)
              * ∫ ω, |eval ω ((1 + F ^ 2) * uTot4P F * Wkl4 F k l)| ∂(stdGaussian d)) * √ε := by
    intro l hl_mem
    have hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12 := by simpa using hl_mem
    have houW : ouL (Wkl4 F k l) = -(C (l : ℝ) * Wkl4 F k l) := by
      unfold Wkl4; rw [map_add, map_add, ouL_prodProj4, ouL_prodProj4, ouL_prodProj4]; ring
    rw [step2_chi4_decomp hF hunit hk hl houW hε0 hε_hi]
    have hb2 : |(cGauss / 32) * ∫ ω, bdryStep2_4 k l ε (eval ω F) * eval ω (Wkl4 F k l)
          ∂(stdGaussian d)|
        ≤ (cGauss / 32) * 65000000
            * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl4 F k l)| ∂(stdGaussian d)) * √ε := by
      rw [abs_mul, abs_of_pos (div_pos cGauss_pos (by norm_num))]
      have h1 : |∫ ω, bdryStep2_4 k l ε (eval ω F) * eval ω (Wkl4 F k l) ∂(stdGaussian d)|
          ≤ 65000000 * √ε * ∫ ω, |eval ω ((1 + F ^ 4) * Wkl4 F k l)| ∂(stdGaussian d) := by
        refine abs_integral_le_integral_abs.trans ?_
        rw [← integral_const_mul]
        refine integral_mono ?_
          ((integrable_eval ((1 + F ^ 4) * Wkl4 F k l)).norm.const_mul _) fun ω ↦ ?_
        · refine (integrable_of_abs_le_eval
            (((continuous_bdryStep2_4_comp k l hε0 hab (continuous_eval F)).mul
              (continuous_eval (Wkl4 F k l))).aestronglyMeasurable)
            (C (65000000 * √ε) * ((1 + F ^ 4) * (1 + Wkl4 F k l ^ 2))) fun x ↦ ?_).norm
          have hb := abs_bdryStep2_4_le hk hl hε0 (by linarith) (eval x F)
          have hW_b : |eval x (Wkl4 F k l)| ≤ 1 + eval x (Wkl4 F k l) ^ 2 := by
            rw [abs_le]; constructor <;>
              nlinarith [sq_nonneg (eval x (Wkl4 F k l) - 1), sq_nonneg (eval x (Wkl4 F k l) + 1)]
          have hy4_nn : 0 ≤ eval x F ^ 4 := Even.pow_nonneg (by decide) _
          dsimp only [Pi.mul_apply]; rw [abs_mul]
          exact (mul_le_mul hb hW_b (abs_nonneg _) (by positivity)).trans_eq
            (by simp only [map_mul, map_add, map_one, map_pow, eval_C]; ring)
        · dsimp only; simp only [abs_mul]
          have hb := abs_bdryStep2_4_le hk hl hε0 (by linarith) (eval ω F)
          have h1F4 : 0 ≤ 1 + eval ω F ^ 4 := by
            have : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _; positivity
          have hm := mul_le_mul_of_nonneg_right hb (abs_nonneg (eval ω (Wkl4 F k l)))
          simp only [map_mul, map_add, map_one, map_pow, abs_mul, abs_of_nonneg h1F4]
          linarith
      exact (mul_le_mul_of_nonneg_left h1 (div_nonneg cGauss_pos.le (by norm_num))).trans_eq
        (by ring)
    have hker := single_mode_kernelJ4_bound hF hunit hs hU2 hU4 hU6 hUT2
      hu2_sq hu4_sq hu6_sq hut2_sq hk hl hε0 hε_hi
    dsimp only [modeTerm, WSum, UT4, U] at hker ⊢
    have hneg_le := (neg_le_abs _).trans hker
    have hb2_le := (le_abs_self _).trans hb2
    linarith
  have hsum_le := Finset.sum_le_sum hl_bound
  rw [← Finset.mul_sum, ← hsum_chi, Finset.sum_add_distrib, ← Finset.mul_sum,
    ← Finset.sum_mul] at hsum_le
  dsimp only [bdryK, uk] at hb1_le hsum_le ⊢
  linarith

set_option maxHeartbeats 800000 in
/-- **Master `ε → 0` near-Gaussian two-step Stein inequality on `V₄(ℝᵈ)`**: bounds
`∫ |F| - cGauss` by `-c (s - E[F³]²) / 24 + c κ₆ / 240` plus the pre-summed `21`-mode two-step
polynomial in any `L²` upper bounds `(U2, U4, U6, UT2)` on `(u2cP, u4cP, u6cP, uTot4P)`. -/
theorem chaos4_l1_sub_cGauss_le_two_step {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500)
    {U2 U4 U6 UT2 : ℝ} (hU2 : 0 ≤ U2) (hU4 : 0 ≤ U4) (hU6 : 0 ≤ U6) (hUT2 : 0 ≤ UT2)
    (hu2_sq : gaussE d (u2cP F ^ 2) ≤ U2 ^ 2)
    (hu4_sq : gaussE d (u4cP F ^ 2) ≤ U4 ^ 2)
    (hu6_sq : gaussE d (u6cP F ^ 2) ≤ U6 ^ 2)
    (hut2_sq : gaussE d (uTot4P F ^ 2) ≤ UT2 ^ 2) :
    let U (m : ℕ) : ℝ := if m = 2 then U2 else if m = 4 then U4 else U6
    let UT4 : ℝ := (1968 / 1000) * U2 + (5028 / 1000) * U4 + (13695 / 1000) * U6
    let κ6 : ℝ := gaussE d (F ^ 6) - 15 - 15 * sParam F - 10 * (gaussE d (F ^ 3)) ^ 2
    (∫ ω, |eval ω F| ∂(stdGaussian d)) - cGauss
      ≤ -cGauss * (sParam F - (gaussE d (F ^ 3)) ^ 2) / 24 + cGauss * κ6 / 240
        + (1 / 64) * ∑ k ∈ ({2, 4, 6} : Finset ℕ),
            ((∑ l ∈ ({2, 4, 6} : Finset ℕ), ∑ j ∈ ({2, 4, 6} : Finset ℕ),
                (((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000)
                  * U l * (((nearGauss4ContrUb1000 j k l : ℝ) / 1000) * U j * U k))
              + ∑ j ∈ ({2, 4, 6} : Finset ℕ),
                  (((nearGauss4TriA j k : ℝ) / 10000000000) * UT2
                    + ((nearGauss4TriD j k : ℝ) / 10000000000) * (274 / 100) * UT4)
                    * U j * U k) := by
  intro U UT4 κ6
  set s := sParam F
  set m6raw := gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30
  let WSum (k l : ℕ) : ℝ := ((nearGauss4ContrUb1000 2 k l : ℝ) / 1000) * U2 * U k
    + ((nearGauss4ContrUb1000 4 k l : ℝ) / 1000) * U4 * U k
    + ((nearGauss4ContrUb1000 6 k l : ℝ) / 1000) * U6 * U k
  let modeTerm (k l : ℕ) : ℝ :=
    (if l = 2 ∨ l = 4 ∨ l = 6 then
      ((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000 * U l * WSum k l else 0)
    + (((nearGauss4Env k l).1 : ℝ) / 10000000) * UT2 * WSum k l
    + (((nearGauss4Env k l).2.1 : ℝ) / 10000000) * (274 / 100) * UT4 * WSum k l
  let bdryK (k : ℕ) : ℝ := (cGauss / 8) * 8500
      * (∫ ω, |eval ω ((1 + F ^ 6) * uMode4P F k)| ∂(stdGaussian d))
    + ∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ),
        ((cGauss / 32) * 65000000 * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl4 F k l)| ∂(stdGaussian d))
          + (100000 / 64)
            * ∫ ω, |eval ω ((1 + F ^ 2) * uTot4P F * Wkl4 F k l)| ∂(stdGaussian d))
  let R_tot : ℝ := (1 / 64) * ∑ k ∈ ({2, 4, 6} : Finset ℕ),
    ∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), modeTerm k l
  let C_F : ℝ := bdryK 2 + bdryK 4 + bdryK 6
  have hbound_eps : ∀ {ε : ℝ}, 0 < ε → ε ≤ 1 / 262144 →
      -(1 / 4) * (∫ ω, steinPhi'Eps4 ε (eval ω F) * eval ω (uTot4P F) ∂(stdGaussian d))
        ≤ -cGauss * ((1 - ε) ^ 16 - ε ^ 16) / 24 * s
          + cGauss * ((1 - ε) ^ 24 - ε ^ 24) / 240 * m6raw
          + R_tot + C_F * √ε := by
    intro ε hε0 hε_hi
    have hab : ε ≤ 1 - ε := by linarith
    let HM (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
      8 * z ^ 7 * mehlerE (z ^ 8) (eval ω F) * eval ω (uTot4P F)
    have hswapM : ∫ ω, (∫ z in ε..(1 - ε), HM ω z) ∂(stdGaussian d)
        = ∫ z in ε..(1 - ε), (∫ ω, HM ω z ∂(stdGaussian d)) := by
      refine integral_stdGaussian_intervalIntegral_swap hab (1 + uTot4P F ^ 2)
        (C₀ := 8 / √ε) ?_ fun ω z hz ↦ ?_
      · have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps4 ε p.2 :=
          (continuous_clampEps4 ε).comp continuous_snd
        exact (((continuous_const.mul (hζ.pow 7)).mul
          (continuous_mehlerE_comp4 (hζ.pow 8) ((continuous_eval F).comp continuous_fst)
            fun p ↦ one_sub_clampEps4_pow8_pos hε0 hab p.2)).mul
          ((continuous_eval (uTot4P F)).comp continuous_fst))
      · have hz0 : 0 ≤ z := hε0.le.trans hz.1
        have hz1 : z < 1 := by linarith [hz.2]
        have h1z8 := one_sub_z8_ge_eps hε0 hz
        have he1 : Real.exp (-(z ^ 8 * eval ω F ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 :=
          Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
            (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 8) (sq_nonneg _))) (by linarith))
        have hme : |mehlerE (z ^ 8) (eval ω F)| ≤ 1 / √ε := by
          unfold mehlerE; rw [abs_of_nonneg (by positivity)]
          exact (mul_le_of_le_one_right (by positivity) he1).trans
            (one_div_le_one_div_of_le (Real.sqrt_pos.2 hε0) (Real.sqrt_le_sqrt h1z8))
        have hz7 : |8 * z ^ 7| ≤ 8 := by
          rw [abs_of_nonneg (by positivity)]; linarith [pow_le_one₀ hz0 hz1.le (n := 7)]
        have hU_b : |eval ω (uTot4P F)| ≤ 1 + eval ω (uTot4P F) ^ 2 := by
          rw [abs_le]; constructor <;>
            nlinarith [sq_nonneg (eval ω (uTot4P F) - 1), sq_nonneg (eval ω (uTot4P F) + 1)]
        dsimp only [HM]; rw [abs_mul, abs_mul]
        have h1 := mul_le_mul hz7 hme (abs_nonneg _) (by norm_num)
        exact (mul_le_mul h1 hU_b (by positivity) (by positivity)).trans_eq
          (by simp only [map_add, map_one, map_pow]; ring)
    have hphi_eq : -(1 / 4) * (∫ ω, steinPhi'Eps4 ε (eval ω F) * eval ω (uTot4P F) ∂(stdGaussian d))
        = (cGauss / 8) * ∫ z in ε..(1 - ε), (∫ ω, HM ω z ∂(stdGaussian d)) := by
      rw [← hswapM, ← integral_const_mul, ← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
      dsimp only [HM]; unfold steinPhi'Eps4 mehlerE
      have hint_pull : (∫ z in ε..(1 - ε),
            8 * z ^ 7 * ((1 / √(1 - z ^ 8))
              * Real.exp (-(z ^ 8 * eval ω F ^ 2) / (2 * (1 - z ^ 8)))) * eval ω (uTot4P F))
          = (∫ z in ε..(1 - ε), (8 * z ^ 7 / √(1 - z ^ 8))
              * Real.exp (-(z ^ 8 * eval ω F ^ 2) / (2 * (1 - z ^ 8)))) * eval ω (uTot4P F) := by
        rw [← intervalIntegral.integral_mul_const]
        exact intervalIntegral.integral_congr fun z _ ↦ by ring
      rw [hint_pull]; ring
    have hHM_z : ∀ z ∈ Set.uIcc ε (1 - ε),
        (∫ ω, HM ω z ∂(stdGaussian d))
          = (-(16 / 3) * z ^ 15 * s) + ((4 / 5) * z ^ 23 * m6raw)
            + 8 * z ^ 7 * ((∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u2cP F) ∂(stdGaussian d))
              + (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u4cP F) ∂(stdGaussian d))
              + ∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u6cP F) ∂(stdGaussian d)) := by
      intro z hz
      rw [Set.uIcc_of_le hab] at hz
      have hz0 : 0 ≤ z := hε0.le.trans hz.1
      have hz1 : z < 1 := by linarith [hz.2]
      have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
      have hp_int : ∀ P : MvPolynomial (Fin d) ℝ,
          Integrable (fun ω ↦ psiTheta (z ^ 8) (eval ω F) * eval ω P) (stdGaussian d) := fun P ↦
        ((polyBoundC1_psiTheta (pow_nonneg hz0 8) hz8_lt1).integrable P F).congr
          (Eventually.of_forall fun ω ↦ mul_comm _ _)
      let Pz : MvPolynomial (Fin d) ℝ :=
        C (8 * z ^ 7) * uTot4P F - C (4 * z ^ 15) * ((F ^ 2 - 1) * uTot4P F)
          + C (z ^ 23) * ((F ^ 4 - 6 * F ^ 2 + 3) * uTot4P F)
      have hcongr_ω : (fun ω ↦ HM ω z) = fun ω ↦ eval ω Pz
          + 8 * z ^ 7 * ((psiTheta (z ^ 8) (eval ω F) * eval ω (u2cP F)
            + psiTheta (z ^ 8) (eval ω F) * eval ω (u4cP F))
            + psiTheta (z ^ 8) (eval ω F) * eval ω (u6cP F)) := by
        ext ω; dsimp only [HM, Pz]
        have hu := congrArg (eval ω) (uTot4P_eq_sum F)
        rw [map_add, map_add] at hu
        simp only [map_add, map_sub, map_mul, map_pow, map_ofNat, map_one, eval_C]
        rw [hu]; unfold psiTheta; ring
      have hp24 := (hp_int (u2cP F)).fun_add (hp_int (u4cP F))
      have hp246 := hp24.fun_add (hp_int (u6cP F))
      rw [hcongr_ω, integral_add (integrable_eval Pz) (hp246.const_mul _),
        integral_const_mul, integral_add hp24 (hp_int (u6cP F)),
        integral_add (hp_int (u2cP F)) (hp_int (u4cP F)), ← gaussE_apply]
      dsimp only [Pz]
      simp only [map_add, map_sub, C_mul_apply, hF.gE_uTot4P_zero,
        hF.gE_h2_mul_uTot4P hunit, hF.gE_h4_mul_uTot4P hunit]
      dsimp only [s, m6raw]; ring
    have hi_s : IntervalIntegrable (fun z : ℝ ↦ -(16 / 3) * z ^ 15 * s) volume ε (1 - ε) :=
      (by fun_prop : Continuous fun z : ℝ ↦ -(16 / 3) * z ^ 15 * s).intervalIntegrable _ _
    have hi_k6 : IntervalIntegrable (fun z : ℝ ↦ (4 / 5) * z ^ 23 * m6raw) volume ε (1 - ε) :=
      (by fun_prop : Continuous fun z : ℝ ↦ (4 / 5) * z ^ 23 * m6raw).intervalIntegrable _ _
    have hcont_psi_u : ∀ uk : MvPolynomial (Fin d) ℝ,
        ContinuousOn (fun z : ℝ ↦ 8 * z ^ 7
          * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω uk ∂(stdGaussian d)))
          (Set.Icc ε (1 - ε)) := fun uk ↦ by
      refine (Continuous.continuousOn (f := fun z : ℝ ↦ 8 * (clampEps4 ε z) ^ 7
          * ∫ ω, psiTheta ((clampEps4 ε z) ^ 8) (eval ω F) * eval ω uk ∂(stdGaussian d)) ?_).congr
        fun z hz ↦ by dsimp only; rw [clampEps4_eq hz]
      have hζ : Continuous (clampEps4 ε) := continuous_clampEps4 ε
      refine (continuous_const.mul (hζ.pow 7)).mul ?_
      refine continuous_of_dominated
        (bound := fun ω ↦ (20 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2))) ?_ ?_ ?_ ?_
      · intro z
        exact ((continuous_psiTheta_comp4 continuous_const (continuous_eval F)
          fun _ ↦ one_sub_clampEps4_pow8_pos hε0 hab z).mul
            (continuous_eval uk)).aestronglyMeasurable
      · intro z
        have hzI := clampEps4_mem hab z
        have hz0 : 0 ≤ clampEps4 ε z := hε0.le.trans hzI.1
        have hz1 : clampEps4 ε z < 1 := by linarith [hzI.2]
        have h1z8 := one_sub_z8_ge_eps hε0 hzI
        exact Eventually.of_forall fun ω ↦ by
          rw [Real.norm_eq_abs, abs_mul]
          have hp := (polyBoundC1_psiTheta (pow_nonneg hz0 8)
            (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
          rw [show (2 * 2 : ℕ) = 4 from rfl] at hp
          have hs5 : 20 / √(1 - (clampEps4 ε z) ^ 8) ^ 5 ≤ 20 / √ε ^ 5 :=
            div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
              (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z8) 5)
          have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
            rw [abs_le]; constructor <;>
              nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
          have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
          have hm := mul_le_mul (hp.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
            huk_b (abs_nonneg _) (by positivity)
          exact hm.trans_eq (by simp only [map_mul, map_add, map_one, map_pow]; ring)
      · exact (integrable_eval ((1 + F ^ 4) * (1 + uk ^ 2))).const_mul _
      · exact Eventually.of_forall fun ω ↦
          (continuous_psiTheta_comp4 (hζ.pow 8) continuous_const
            (one_sub_clampEps4_pow8_pos hε0 hab)).mul continuous_const
    have hi_p2 := (hcont_psi_u (u2cP F)).intervalIntegrable_of_Icc (μ := volume) hab
    have hi_p4 := (hcont_psi_u (u4cP F)).intervalIntegrable_of_Icc (μ := volume) hab
    have hi_p6 := (hcont_psi_u (u6cP F)).intervalIntegrable_of_Icc (μ := volume) hab
    have hint_s : ∫ z in ε..(1 - ε), (-(16 / 3) * z ^ 15 * s)
        = -(((1 - ε) ^ 16 - ε ^ 16) / 3) * s := by
      have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
        (f := fun z : ℝ ↦ -(z ^ 16 / 3) * s)
        (fun z _ ↦ (((hasDerivAt_pow 16 z).div_const 3).neg.mul_const s).congr_deriv
          (by push_cast; ring)) hi_s
      rw [h]; ring
    have hint_k6 : ∫ z in ε..(1 - ε), ((4 / 5) * z ^ 23 * m6raw)
        = (((1 - ε) ^ 24 - ε ^ 24) / 30) * m6raw := by
      have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
        (f := fun z : ℝ ↦ (z ^ 24 / 30) * m6raw)
        (fun z _ ↦ (((hasDerivAt_pow 24 z).div_const 30).mul_const m6raw).congr_deriv
          (by push_cast; ring)) hi_k6
      rw [h]; ring
    have hHM_split : (∫ z in ε..(1 - ε), (∫ ω, HM ω z ∂(stdGaussian d)))
        = -(((1 - ε) ^ 16 - ε ^ 16) / 3) * s + (((1 - ε) ^ 24 - ε ^ 24) / 30) * m6raw
          + (∫ z in ε..(1 - ε), 8 * z ^ 7
              * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u2cP F) ∂(stdGaussian d)))
          + (∫ z in ε..(1 - ε), 8 * z ^ 7
              * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u4cP F) ∂(stdGaussian d)))
          + ∫ z in ε..(1 - ε), 8 * z ^ 7
              * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u6cP F) ∂(stdGaussian d)) := by
      have hHM_z' : ∀ z ∈ Set.uIcc ε (1 - ε),
          ∫ ω, HM ω z ∂(stdGaussian d)
            = (-(16 / 3) * z ^ 15 * s + (4 / 5) * z ^ 23 * m6raw)
              + ((8 * z ^ 7
                    * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u2cP F) ∂(stdGaussian d))
                  + 8 * z ^ 7
                    * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u4cP F) ∂(stdGaussian d)))
                + 8 * z ^ 7
                  * (∫ ω, psiTheta (z ^ 8) (eval ω F) * eval ω (u6cP F) ∂(stdGaussian d))) :=
        fun z hz ↦ by rw [hHM_z z hz]; ring
      rw [intervalIntegral.integral_congr hHM_z',
        intervalIntegral.integral_add (hi_s.add hi_k6) ((hi_p2.add hi_p4).add hi_p6),
        intervalIntegral.integral_add hi_s hi_k6,
        intervalIntegral.integral_add (hi_p2.add hi_p4) hi_p6,
        intervalIntegral.integral_add hi_p2 hi_p4, hint_s, hint_k6]
      ring
    have b2 := step12_mode4_upper hF hunit hs hU2 hU4 hU6 hUT2
      hu2_sq hu4_sq hu6_sq hut2_sq (Or.inl rfl) hε0 hε_hi
    have b4 := step12_mode4_upper hF hunit hs hU2 hU4 hU6 hUT2
      hu2_sq hu4_sq hu6_sq hut2_sq (Or.inr (Or.inl rfl)) hε0 hε_hi
    have b6 := step12_mode4_upper hF hunit hs hU2 hU4 hU6 hUT2
      hu2_sq hu4_sq hu6_sq hut2_sq (Or.inr (Or.inr rfl)) hε0 hε_hi
    have hu2_eq : uMode4P F 2 = u2cP F := by simp [uMode4P]
    have hu4_eq : uMode4P F 4 = u4cP F := by simp [uMode4P]
    have hu6_eq : uMode4P F 6 = u6cP F := by simp [uMode4P]
    dsimp only at b2 b4 b6
    rw [hu2_eq] at b2; rw [hu4_eq] at b4; rw [hu6_eq] at b6
    have hR_eq : R_tot
        = (1 / 64) * (∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), modeTerm 2 l)
          + (1 / 64) * (∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), modeTerm 4 l)
          + (1 / 64) * (∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), modeTerm 6 l) := by
      dsimp only [R_tot]
      have h3 : ∀ g : ℕ → ℝ, ∑ k ∈ ({2, 4, 6} : Finset ℕ), g k = g 2 + g 4 + g 6 := fun _ ↦ by
        simp [add_assoc]
      rw [h3]; ring
    dsimp only [C_F, bdryK, modeTerm, WSum, UT4, U, s] at hR_eq b2 b4 b6 ⊢
    rw [hu2_eq, hu4_eq, hu6_eq]
    rw [hphi_eq, hHM_split]
    linarith
  -- Pass to `N → ∞` along `ε_N = 1 / (N + 262144)`:
  set εN : ℕ → ℝ := fun N ↦ 1 / ((N : ℝ) + 262144)
  have hεN_tend0 : Tendsto εN atTop (nhds 0) := by
    have h1 : Tendsto (fun N : ℕ ↦ (N : ℝ) + 262144) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    simpa [εN, one_div, Function.comp_def] using tendsto_inv_atTop_zero.comp h1
  have hrhs_tend : Tendsto (fun N : ℕ ↦
        -cGauss * ((1 - εN N) ^ 16 - (εN N) ^ 16) / 24 * s
          + cGauss * ((1 - εN N) ^ 24 - (εN N) ^ 24) / 240 * m6raw
          + R_tot + C_F * √(εN N))
      atTop (nhds (-cGauss * s / 24 + cGauss * m6raw / 240 + R_tot)) := by
    let gLim (u : ℝ) : ℝ :=
      -cGauss * ((1 - u) ^ 16 - u ^ 16) / 24 * s
        + cGauss * ((1 - u) ^ 24 - u ^ 24) / 240 * m6raw
        + R_tot + C_F * √u
    have hg_cont : Continuous gLim := by dsimp only [gLim]; fun_prop
    have hg0 : gLim 0 = -cGauss * s / 24 + cGauss * m6raw / 240 + R_tot := by
      dsimp only [gLim]; norm_num; ring
    rw [← hg0]
    exact (hg_cont.tendsto 0).comp hεN_tend0
  have hlim_le := le_of_tendsto_of_tendsto (chaos4_l1_sub_cGauss_tendsto hF hunit) hrhs_tend
    (Eventually.of_forall fun N ↦ hbound_eps (by positivity) (by
      rw [div_le_div_iff₀ (by positivity) (by norm_num)]
      linarith [Nat.cast_nonneg (α := ℝ) N]))
  have hm6_split : -cGauss * s / 24 + cGauss * m6raw / 240
      = -cGauss * (s - (gaussE d (F ^ 3)) ^ 2) / 24 + cGauss * κ6 / 240 := by
    dsimp only [m6raw, κ6, s]; unfold sParam; ring
  have hR_collapse : R_tot = (1 / 64) * ∑ k ∈ ({2, 4, 6} : Finset ℕ),
      ((∑ l ∈ ({2, 4, 6} : Finset ℕ), ∑ j ∈ ({2, 4, 6} : Finset ℕ),
          (((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000)
            * U l * (((nearGauss4ContrUb1000 j k l : ℝ) / 1000) * U j * U k))
        + ∑ j ∈ ({2, 4, 6} : Finset ℕ),
            (((nearGauss4TriA j k : ℝ) / 10000000000) * UT2
              + ((nearGauss4TriD j k : ℝ) / 10000000000) * (274 / 100) * UT4)
              * U j * U k) := by
    dsimp only [R_tot]
    congr 1
    refine Finset.sum_congr rfl fun k hk_f ↦ ?_
    have hk_m : k ∈ ([2, 4, 6] : List ℕ) := by
      rcases (by simpa using hk_f : k = 2 ∨ k = 4 ∨ k = 6) with rfl | rfl | rfl <;> decide
    obtain ⟨t2A, t2D⟩ := nearGauss4Tri_eq 2 (by decide) k hk_m
    obtain ⟨t4A, t4D⟩ := nearGauss4Tri_eq 4 (by decide) k hk_m
    obtain ⟨t6A, t6D⟩ := nearGauss4Tri_eq 6 (by decide) k hk_m
    have t2AR := congrArg (Int.cast (R := ℝ)) t2A; push_cast at t2AR
    have t2DR := congrArg (Int.cast (R := ℝ)) t2D; push_cast at t2DR
    have t4AR := congrArg (Int.cast (R := ℝ)) t4A; push_cast at t4AR
    have t4DR := congrArg (Int.cast (R := ℝ)) t4D; push_cast at t4DR
    have t6AR := congrArg (Int.cast (R := ℝ)) t6A; push_cast at t6AR
    have t6DR := congrArg (Int.cast (R := ℝ)) t6D; push_cast at t6DR
    have hs7 : ∀ g : ℕ → ℝ, ∑ l ∈ ({0, 2, 4, 6, 8, 10, 12} : Finset ℕ), g l
        = g 0 + g 2 + g 4 + g 6 + g 8 + g 10 + g 12 := fun _ ↦ by simp [add_assoc]
    have hs3 : ∀ g : ℕ → ℝ, ∑ m ∈ ({2, 4, 6} : Finset ℕ), g m = g 2 + g 4 + g 6 := fun _ ↦ by
      simp [add_assoc]
    rw [hs7, hs3, hs3, hs3, hs3, hs3]
    dsimp only [modeTerm, WSum, U]
    simp only [↓reduceIte, or_true, true_or, show ¬(0 = 2 ∨ 0 = 4 ∨ 0 = 6) by decide,
      show ¬(8 = 2 ∨ 8 = 4 ∨ 8 = 6) by decide, show ¬(10 = 2 ∨ 10 = 4 ∨ 10 = 6) by decide,
      show ¬(12 = 2 ∨ 12 = 4 ∨ 12 = 6) by decide, show ¬(4 = 2) by decide,
      show ¬(6 = 2) by decide, show ¬(6 = 4) by decide]
    rw [t2AR, t2DR, t4AR, t4DR, t6AR, t6DR]
    ring
  linarith

/-! ### Section 4: 25-slab stereographic Bernstein certificate (`0 < s ≤ 1 / 66500`) -/

private lemma evalInt_pPow4 (p : List Int) : ∀ (n : ℕ) (x : ℝ),
    evalInt (pPow4 p n) x = (evalInt p x) ^ n
  | 0, _ => by simp [pPow4, evalInt]
  | n + 1, x => by simp only [pPow4, evalInt_mul, evalInt_pPow4 p n x, pow_succ']

private lemma evalInt_pCompLinSum4 (p : List Int) (a b d : Int) (deg : ℕ) : ∀ (n : ℕ) (v : ℝ),
    evalInt (pCompLinSum4 p a b d deg n) v
      = ∑ k ∈ Finset.range n,
          (p.getD k 0 : ℝ) * (d : ℝ) ^ (deg - k) * ((a : ℝ) + (b : ℝ) * v) ^ k
  | 0, _ => by simp [pCompLinSum4]
  | n + 1, v => by
    simp only [pCompLinSum4, evalInt_add, evalInt_scale, evalInt_pPow4,
      evalInt_pCompLinSum4 p a b d deg n v, Finset.sum_range_succ, evalInt_cons, evalInt_nil,
      mul_zero, add_zero, Int.cast_mul, Int.cast_pow]
    ring

private lemma evalInt_pCompLin4 {deg : ℕ} {p : List Int} (ht : pTrimOK deg p = true)
    (a b d : Int) (hd0 : (d : ℝ) ≠ 0) (v : ℝ) :
    evalInt (pCompLin4 deg a b d p) v
      = (d : ℝ) ^ deg * evalInt p (((a : ℝ) + (b : ℝ) * v) / (d : ℝ)) := by
  unfold pCompLin4
  rw [evalInt_pCompLinSum4, evalInt_eq_sum_of_trim ht, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hk_le : k ≤ deg := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hd_split : (d : ℝ) ^ deg = (d : ℝ) ^ (deg - k) * (d : ℝ) ^ k := by
    rw [← pow_add, Nat.sub_add_cancel hk_le]
  rw [hd_split, div_pow]
  have hdk : (d : ℝ) ^ k ≠ 0 := pow_ne_zero k hd0
  field_simp [hdk]

private lemma unitSegStrictOK_pCompLin4_sound {deg depth : ℕ} {a b d : Int} {p : List Int}
    (ht : pTrimOK deg p = true) (hd_pos : 0 < d) (hb_pos : 0 < b)
    (hok : unitSegStrictOK deg (pCompLin4 deg a b d p) depth = true)
    {u : ℝ} (hu_lo : (a : ℝ) / (d : ℝ) ≤ u) (hu_hi : u ≤ ((a : ℝ) + (b : ℝ)) / (d : ℝ)) :
    0 < evalInt p u := by
  have hdR : (0 : ℝ) < (d : ℝ) := by exact_mod_cast hd_pos
  have hbR : (0 : ℝ) < (b : ℝ) := by exact_mod_cast hb_pos
  set v : ℝ := (u * (d : ℝ) - (a : ℝ)) / (b : ℝ)
  have hv0 : 0 ≤ v := div_nonneg (by linarith [(div_le_iff₀ hdR).1 hu_lo]) hbR.le
  have hv1 : v ≤ 1 := (div_le_one hbR).2 (by linarith [(le_div_iff₀ hdR).1 hu_hi])
  have hp := unitSegStrictOK_sound hok hv0 hv1
  rw [evalInt_pCompLin4 ht a b d hdR.ne' v] at hp
  have huv : ((a : ℝ) + (b : ℝ) * v) / (d : ℝ) = u := by
    dsimp only [v]; field_simp [hbR.ne', hdR.ne']; ring
  rw [huv] at hp
  exact pos_of_mul_pos_right hp (pow_pos hdR deg).le

private lemma nearGauss4QSlabs_trim_ok :
    nearGauss4QSlabs.all (fun s ↦
      let radN2 := pAdd (pScale (100000 * (100000 - 4 * s.qL)) [1, 0, -2, 0, 1])
        (pScale (100000 * 1200000) [0, 0, 1])
      let qN2Diff := pSub (pMul s.pN2 s.pN2) radN2
      let radUt2 := pAdd (pScale (400000 * (300000 - 2 * s.qL)) [1, 0, -2, 0, 1])
        (pScale (400000 * 800000) [0, 0, 1])
      let qUt2Diff := pSub (pScale 3 (pMul s.pUt2 s.pUt2)) radUt2
      let diffMain := pSub (pScale nearGauss4M10 nearGauss4DriftPoly)
        (pScale 10 (nearGauss4SlabRemPoly s))
      pTrimOK 4 s.pN2 && pTrimOK 8 qN2Diff &&
        pTrimOK 4 s.pUt2 && pTrimOK 8 qUt2Diff && pTrimOK 12 diffMain) = true := by
  decide +kernel

private lemma exists_slab_of_chain :
    ∀ (L : List NearGauss4QSlab) (cur : Int),
      checkSlabChain4 cur L = true →
      L.all checkNearGauss4OneSlab = true →
      ∀ {q : ℝ}, (cur : ℝ) / 100000 ≤ q → q ≤ 76924 / 100000 →
        cur = 76924 ∨ ∃ s ∈ L, checkNearGauss4OneSlab s = true ∧
          (s.qL : ℝ) / 100000 ≤ q ∧ q ≤ (s.qR : ℝ) / 100000
  | [], cur, hchain, _, _, _, _ => by
    unfold checkSlabChain4 at hchain
    simp only [decide_eq_true_eq, beq_iff_eq] at hchain
    exact Or.inl hchain
  | s :: rest, cur, hchain, hall, q, hq_lo, hq_hi => by
    unfold checkSlabChain4 at hchain
    simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hchain
    simp only [List.all_cons, Bool.and_eq_true] at hall
    rcases le_total q ((s.qR : ℝ) / 100000) with hq_sR | hq_sR
    · exact Or.inr ⟨s, List.mem_cons_self, hall.1, by rwa [hchain.1], hq_sR⟩
    · rcases exists_slab_of_chain rest s.qR hchain.2 hall.2 hq_sR hq_hi with hr | ⟨s', hs', hok⟩
      · have hq_eq : q ≤ (s.qR : ℝ) / 100000 := by rw [hr]; exact hq_hi
        exact Or.inr ⟨s, List.mem_cons_self, hall.1, by rwa [hchain.1], hq_eq⟩
      · exact Or.inr ⟨s', List.mem_cons_of_mem s hs', hok⟩

set_option maxHeartbeats 800000 in
/-- Exact polynomial identity matching `nearGauss4SlabRemPoly sl` to `sixth_cumulant_le_sym`
(`ρ = sl.rho4 / 4`) + 21-mode two-step remainder (`DEN = 5184 · 10³⁰ · (1 + u²)³`). -/
private lemma evalInt_nearGauss4SlabRemPoly (sl : NearGauss4QSlab) (rs u : ℝ) :
    let q1v := 1 + u ^ 2
    let Tv := (1 - u ^ 2) / q1v
    let Wv := (2 * u) / q1v
    let U2 := rs * ((sl.u2Fac : ℝ) / 100000 * Tv)
    let U4 := rs * ((163300 : ℝ) / 100000 * Wv)
    let U6 := rs * ((sl.u6Fac : ℝ) / 100000 * Tv)
    let U (m : ℕ) : ℝ := if m = 2 then U2 else if m = 4 then U4 else U6
    let UT2 := rs * evalInt sl.pUt2 u / (100000 * q1v)
    let UT4 : ℝ := (1968 / 1000) * U2 + (5028 / 1000) * U4 + (13695 / 1000) * U6
    let Mub := (sl.mFac : ℝ) / 100000 * Tv
    let Btub := Wv / 18
    let Ctub := (sl.ctFac : ℝ) / 100000 * Tv
    let Bub := evalInt sl.pN2 u / (1800000 * q1v)
    let rho := (sl.rho4 : ℝ) / 4
    let invRho360R := (((4 * 360) / sl.rho4 : Int) : ℝ)
    let twoStep := (1 / 64 : ℝ) * ∑ k ∈ ({2, 4, 6} : Finset ℕ),
      ((∑ l ∈ ({2, 4, 6} : Finset ℕ), ∑ j ∈ ({2, 4, 6} : Finset ℕ),
          (((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000)
            * U l * (((nearGauss4ContrUb1000 j k l : ℝ) / 1000) * U j * U k))
        + ∑ j ∈ ({2, 4, 6} : Finset ℕ),
            (((nearGauss4TriA j k : ℝ) / 10000000000) * UT2
              + ((nearGauss4TriD j k : ℝ) / 10000000000) * (274 / 100) * UT4)
              * U j * U k)
    let k6Sym := rs ^ 3 * (34560 * Mub ^ 2 * Btub + 302400 * Mub * Btub ^ 2
      + 259200 * Mub * Btub * Ctub + 345600 * Mub * Ctub ^ 2
      + 725760 * Btub ^ 2 * Ctub + 1209600 * Btub * Ctub ^ 2 + 768000 * Ctub ^ 3
      + 5760 * Mub ^ 2 * Bub + 116640 * Btub ^ 2 * Bub + 259200 * Ctub ^ 2 * Bub
      + 46080 * Mub ^ 2 * Ctub
      + 190080 * rho * Btub * Ctub * Mub + 528 * invRho360R * Btub * Ctub * Bub)
    ((nearGauss4CHi : ℝ) / (240 * 100000000)) * k6Sym + twoStep
      = rs ^ 3 * evalInt (nearGauss4SlabRemPoly sl) u / (5184 * 10 ^ 30 * q1v ^ 3) := by
  intro q1v Tv Wv U2 U4 U6 U UT2 UT4 Mub Btub Ctub Bub rho invRho360R twoStep k6Sym
  have hs3 : ∀ g : ℕ → ℝ, ∑ m ∈ ({2, 4, 6} : Finset ℕ), g m = g 2 + g 4 + g 6 := fun _ ↦ by
    simp [add_assoc]
  have hev_t : evalInt [1, 0, -1] u = 1 - u ^ 2 := by simp [evalInt]; ring
  have hev_w : evalInt [0, 2] u = 2 * u := by simp [evalInt]; ring
  dsimp only [twoStep, k6Sym, UT4, UT2, U, U2, U4, U6, Mub, Btub, Ctub, Bub, rho, invRho360R,
    Tv, Wv, q1v]
  rw [hs3]
  simp only [hs3, ↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
    show ¬(6 = 4) by decide]
  dsimp only [nearGauss4SlabRemPoly, List.foldl, nearGauss4ContrUb1000, nearGauss4Env,
    nearGauss4TriA, nearGauss4TriD, nearGauss4CHi]
  simp +decide only [↓reduceIte, evalInt_add, evalInt_mul, evalInt_scale, hev_t, hev_w]
  push_cast
  norm_num
  simp only [div_eq_mul_inv, mul_inv, ← inv_pow]
  ring

private lemma slab_scalars_of_ok {sl : NearGauss4QSlab}
    (hsl_ok : checkNearGauss4OneSlab sl = true) :
    0 ≤ sl.qL ∧ 0 < sl.u2Fac ∧ 400000 * (100000 - sl.qL) ≤ sl.u2Fac ^ 2 ∧
    0 < sl.u6Fac ∧ 400000 * sl.qR ≤ 3 * sl.u6Fac ^ 2 ∧
    0 < sl.mFac ∧ 100000 * (100000 - sl.qL) ≤ 72 * sl.mFac ^ 2 ∧
    0 < sl.ctFac ∧ 100000 * sl.qR ≤ 240 * sl.ctFac ^ 2 ∧
    0 < sl.rho4 ∧ (360 : Int) % sl.rho4 = 0 ∧
    0 ≤ sl.uLo ∧ sl.uLo < 100000 ∧
    (if sl.uLo == 0 then true
     else decide (4 * sl.qL > 100000) &&
       decide ((4 * sl.qL - 100000) * (100000 ^ 2 - sl.uLo ^ 2) ^ 2
         > 800000 * 100000 ^ 2 * sl.uLo ^ 2)) = true := by
  unfold checkNearGauss4OneSlab at hsl_ok
  dsimp only at hsl_ok
  rw [Bool.and_eq_true] at hsl_ok
  have h1 := hsl_ok.1; rw [Bool.and_eq_true] at h1
  have h2 := h1.1; rw [Bool.and_eq_true] at h2
  have h3 := h2.1; rw [Bool.and_eq_true] at h3
  have h4 := h3.1; rw [Bool.and_eq_true] at h4
  have h5 := h4.1; rw [Bool.and_eq_true] at h5
  have h6 := h5.1; rw [Bool.and_eq_true] at h6
  have hsc := h6.1
  clear hsl_ok h1 h2 h3 h4 h5 h6
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hsc
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hqL_nn, _⟩, _⟩, hu2F_pos⟩, hu2F_sq⟩, hu6F_pos⟩, hu6F_sq⟩,
    hmF_pos⟩, hmF_sq⟩, hctF_pos⟩, hctF_sq⟩, hrho_pos⟩, hrho_mod⟩, huLo_nn⟩, huLo_lt⟩,
    huLo_cond⟩ := hsc
  exact ⟨hqL_nn, hu2F_pos, hu2F_sq, hu6F_pos, hu6F_sq, hmF_pos, hmF_sq,
    hctF_pos, hctF_sq, hrho_pos, beq_iff_eq.mp hrho_mod, huLo_nn, huLo_lt, huLo_cond⟩

private lemma slab_pN2_pos_of_ok {sl : NearGauss4QSlab}
    (hsl_mem : sl ∈ nearGauss4QSlabs) (hsl_ok : checkNearGauss4OneSlab sl = true)
    {u : ℝ} (hu_lo : (sl.uLo : ℝ) / 100000 ≤ u) (hu_hi : u ≤ 1) :
    0 < evalInt sl.pN2 u := by
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, huLo_lt, _⟩ := slab_scalars_of_ok hsl_ok
  have htrim_all := nearGauss4QSlabs_trim_ok
  rw [List.all_eq_true] at htrim_all
  have ht := htrim_all sl hsl_mem
  dsimp only at ht
  simp only [Bool.and_eq_true] at ht
  unfold checkNearGauss4OneSlab at hsl_ok
  dsimp only at hsl_ok
  rw [Bool.and_eq_true] at hsl_ok
  have h1 := hsl_ok.1; rw [Bool.and_eq_true] at h1
  have h2 := h1.1; rw [Bool.and_eq_true] at h2
  have h3 := h2.1; rw [Bool.and_eq_true] at h3
  have h4 := h3.1; rw [Bool.and_eq_true] at h4
  have hp_chk := h4.2
  clear hsl_ok h1 h2 h3 h4
  exact unitSegStrictOK_pCompLin4_sound ht.1.1.1.1 (by decide) (by omega) hp_chk
    hu_lo (by push_cast; linarith)

private lemma slab_radN2_lt_of_ok {sl : NearGauss4QSlab}
    (hsl_mem : sl ∈ nearGauss4QSlabs) (hsl_ok : checkNearGauss4OneSlab sl = true)
    {u : ℝ} (hu_lo : (sl.uLo : ℝ) / 100000 ≤ u) (hu_hi : u ≤ 1) :
    100000 * ((100000 - 4 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 1200000 * u ^ 2)
      < (evalInt sl.pN2 u) ^ 2 := by
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, huLo_lt, _⟩ := slab_scalars_of_ok hsl_ok
  have htrim_all := nearGauss4QSlabs_trim_ok
  rw [List.all_eq_true] at htrim_all
  have ht := htrim_all sl hsl_mem
  dsimp only at ht
  simp only [Bool.and_eq_true] at ht
  unfold checkNearGauss4OneSlab at hsl_ok
  dsimp only at hsl_ok
  rw [Bool.and_eq_true] at hsl_ok
  have h1 := hsl_ok.1; rw [Bool.and_eq_true] at h1
  have h2 := h1.1; rw [Bool.and_eq_true] at h2
  have h3 := h2.1; rw [Bool.and_eq_true] at h3
  have hr_chk := h3.2
  clear hsl_ok h1 h2 h3
  have hpos := unitSegStrictOK_pCompLin4_sound ht.1.1.1.2 (by decide) (by omega) hr_chk
    hu_lo (by push_cast; linarith)
  rw [evalInt_sub, evalInt_mul, ← sq] at hpos
  have hlt := sub_pos.mp hpos
  have hrad_ev : evalInt (pAdd (pScale (100000 * (100000 - 4 * sl.qL)) [1, 0, -2, 0, 1])
        (pScale (100000 * 1200000) [0, 0, 1])) u
      = 100000 * ((100000 - 4 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 1200000 * u ^ 2) := by
    simp only [evalInt_add, evalInt_scale, evalInt_cons, evalInt_nil]
    push_cast; ring
  rwa [hrad_ev] at hlt

private lemma slab_pUt2_pos_of_ok {sl : NearGauss4QSlab}
    (hsl_mem : sl ∈ nearGauss4QSlabs) (hsl_ok : checkNearGauss4OneSlab sl = true)
    {u : ℝ} (hu_lo : (sl.uLo : ℝ) / 100000 ≤ u) (hu_hi : u ≤ 1) :
    0 < evalInt sl.pUt2 u := by
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, huLo_lt, _⟩ := slab_scalars_of_ok hsl_ok
  have htrim_all := nearGauss4QSlabs_trim_ok
  rw [List.all_eq_true] at htrim_all
  have ht := htrim_all sl hsl_mem
  dsimp only at ht
  simp only [Bool.and_eq_true] at ht
  unfold checkNearGauss4OneSlab at hsl_ok
  dsimp only at hsl_ok
  rw [Bool.and_eq_true] at hsl_ok
  have h1 := hsl_ok.1; rw [Bool.and_eq_true] at h1
  have h2 := h1.1; rw [Bool.and_eq_true] at h2
  have hp_chk := h2.2
  clear hsl_ok h1 h2
  exact unitSegStrictOK_pCompLin4_sound ht.1.1.2 (by decide) (by omega) hp_chk
    hu_lo (by push_cast; linarith)

private lemma slab_radUt2_lt_of_ok {sl : NearGauss4QSlab}
    (hsl_mem : sl ∈ nearGauss4QSlabs) (hsl_ok : checkNearGauss4OneSlab sl = true)
    {u : ℝ} (hu_lo : (sl.uLo : ℝ) / 100000 ≤ u) (hu_hi : u ≤ 1) :
    400000 * ((300000 - 2 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 800000 * u ^ 2)
      < 3 * (evalInt sl.pUt2 u) ^ 2 := by
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, huLo_lt, _⟩ := slab_scalars_of_ok hsl_ok
  have htrim_all := nearGauss4QSlabs_trim_ok
  rw [List.all_eq_true] at htrim_all
  have ht := htrim_all sl hsl_mem
  dsimp only at ht
  simp only [Bool.and_eq_true] at ht
  unfold checkNearGauss4OneSlab at hsl_ok
  dsimp only at hsl_ok
  rw [Bool.and_eq_true] at hsl_ok
  have h1 := hsl_ok.1; rw [Bool.and_eq_true] at h1
  have hr_chk := h1.2
  clear hsl_ok h1
  have hpos := unitSegStrictOK_pCompLin4_sound ht.1.2 (by decide) (by omega) hr_chk
    hu_lo (by push_cast; linarith)
  rw [evalInt_sub, evalInt_scale, evalInt_mul, ← sq] at hpos
  have hlt := sub_pos.mp hpos
  have hrad_ev : evalInt (pAdd (pScale (400000 * (300000 - 2 * sl.qL)) [1, 0, -2, 0, 1])
        (pScale (400000 * 800000) [0, 0, 1])) u
      = 400000 * ((300000 - 2 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 800000 * u ^ 2) := by
    simp only [evalInt_add, evalInt_scale, evalInt_cons, evalInt_nil]
    push_cast; ring
  rw [hrad_ev] at hlt
  push_cast at hlt
  exact hlt

private lemma slab_rem_lt_of_ok {sl : NearGauss4QSlab}
    (hsl_mem : sl ∈ nearGauss4QSlabs) (hsl_ok : checkNearGauss4OneSlab sl = true)
    {u : ℝ} (hu_lo : (sl.uLo : ℝ) / 100000 ≤ u) (hu_hi : u ≤ 1) :
    10 * evalInt (nearGauss4SlabRemPoly sl) u
      < (nearGauss4M10 : ℝ) * evalInt nearGauss4DriftPoly u := by
  obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, huLo_lt, _⟩ := slab_scalars_of_ok hsl_ok
  have htrim_all := nearGauss4QSlabs_trim_ok
  rw [List.all_eq_true] at htrim_all
  have ht := htrim_all sl hsl_mem
  dsimp only at ht
  simp only [Bool.and_eq_true] at ht
  unfold checkNearGauss4OneSlab at hsl_ok
  dsimp only at hsl_ok
  rw [Bool.and_eq_true] at hsl_ok
  have hdiff_chk := hsl_ok.2
  clear hsl_ok
  have hpos := unitSegStrictOK_pCompLin4_sound ht.2 (by decide) (by omega) hdiff_chk
    hu_lo (by push_cast; linarith)
  rw [evalInt_sub, evalInt_scale, evalInt_scale] at hpos
  push_cast at hpos
  exact sub_pos.mp hpos

set_option maxHeartbeats 1600000 in
/-- **Main Regime I (Near-Gaussian) Theorem on `V₄(ℝᵈ)`**: every unit-variance fourth-chaos
polynomial `F` (`Chaos4 F`, `gaussE d (F ^ 2) = 1`) with `sParam F ≤ 1 / 66500`
(`> 3 / 200000 = sharpS0`) satisfies `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π)`. -/
theorem chaos4_l1_lt_sqrt_two_div_pi_of_s_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hs : sParam F ≤ 1 / 66500) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  set s := sParam F
  set a1 := a1Param F
  set a2 := a2Param F
  set a3 := a3Param F
  have hs_pos : 0 < s := by
    have hp := hF.fourth_cumulant_pos (by rw [hunit]; norm_num)
    rw [hunit] at hp; dsimp only [s]; unfold sParam; linarith
  have hrs_pos : 0 < √s := Real.sqrt_pos.2 hs_pos
  have hrs_sq : √s ^ 2 = s := Real.sq_sqrt hs_pos.le
  obtain ⟨ha1_nn, _, ha2_nn, _, ha3_nn, ha3_le10⟩ := a_polytope_bounds hF hunit
  have ha1_pos : 0 < a1 := by
    have hj2 := hF.J2_sq_pos_of_sq_pos (by rw [hunit]; norm_num)
    dsimp only [a1]; unfold a1Param; linarith
  have hseq := sParam_eq hF hunit
  -- Stereographic coordinates `(Wc, Tc, u, q)`:
  set Wc : ℝ := √((3 * a2) / (2 * s))
  have hWc_nn : 0 ≤ Wc := Real.sqrt_nonneg _
  have hWc_sq : Wc ^ 2 = (3 * a2) / (2 * s) :=
    Real.sq_sqrt (div_nonneg (by linarith) (by linarith))
  have hWc_lt1 : Wc ^ 2 < 1 := by
    rw [hWc_sq, div_lt_one (by linarith)]; linarith
  set Tc : ℝ := √(1 - Wc ^ 2)
  have hTc_pos : 0 < Tc := Real.sqrt_pos.2 (sub_pos.2 hWc_lt1)
  have hTc_sq : Tc ^ 2 = 1 - Wc ^ 2 := Real.sq_sqrt (sub_pos.2 hWc_lt1).le
  have hsTc_eq : 4 * s * Tc ^ 2 = 9 * a1 + 3 * a3 := by
    rw [hTc_sq, hWc_sq]
    have hs_ne : s ≠ 0 := hs_pos.ne'
    have h4s : 4 * s = 9 * a1 + 6 * a2 + 3 * a3 := by dsimp only [s, a1, a2, a3]; linarith
    field_simp [hs_ne]; linarith
  have hsTc_pos : 0 < 4 * s * Tc ^ 2 := by linarith
  set u : ℝ := Wc / (1 + Tc)
  have h1Tc_pos : 0 < 1 + Tc := by linarith
  have hu_nn : 0 ≤ u := div_nonneg hWc_nn h1Tc_pos.le
  have hu_le1 : u ≤ 1 := by
    rw [div_le_one h1Tc_pos]
    have hsq : Wc ^ 2 ≤ (1 + Tc) ^ 2 := by nlinarith [hTc_sq, sq_nonneg Tc]
    nlinarith [sq_nonneg (1 + Tc + Wc)]
  have hq1_pos : 0 < 1 + u ^ 2 := by positivity
  have h1u_eq : 1 + u ^ 2 = 2 / (1 + Tc) := by
    dsimp only [u]; rw [div_pow]; field_simp [h1Tc_pos.ne']; linarith [hTc_sq]
  have hTc_u : (1 - u ^ 2) / (1 + u ^ 2) = Tc := by
    rw [h1u_eq]; dsimp only [u]; rw [div_pow]
    field_simp [h1Tc_pos.ne']; linarith [hTc_sq]
  have hWc_u : (2 * u) / (1 + u ^ 2) = Wc := by
    rw [h1u_eq]; dsimp only [u]; field_simp [h1Tc_pos.ne']
  set q : ℝ := (3 * a3) / (4 * s * Tc ^ 2)
  have hq_nn : 0 ≤ q := div_nonneg (by linarith) hsTc_pos.le
  have hq_hi : q ≤ 76924 / 100000 := by
    have h13 : q ≤ 10 / 13 := by
      dsimp only [q]; rw [div_le_div_iff₀ hsTc_pos (by norm_num)]
      linarith [hsTc_eq, ha3_le10]
    exact h13.trans (by norm_num)
  have ha3_eq : a3 = (4 / 3) * s * Tc ^ 2 * q := by
    dsimp only [q]; field_simp [hsTc_pos.ne']
  have ha1_eq : 9 * a1 = 4 * s * Tc ^ 2 * (1 - q) := by
    dsimp only [q]; field_simp [hsTc_pos.ne']; linarith [hsTc_eq]
  have ha2_eq : a2 = (2 / 3) * s * Wc ^ 2 := by
    rw [hWc_sq]; field_simp [hs_pos.ne']
  -- Locate covering `q`-slab `sl ∈ nearGauss4QSlabs`:
  obtain ⟨sl, hsl_mem, hsl_ok, hqL, hqR⟩ :
      ∃ sl ∈ nearGauss4QSlabs, checkNearGauss4OneSlab sl = true ∧
        (sl.qL : ℝ) / 100000 ≤ q ∧ q ≤ (sl.qR : ℝ) / 100000 := by
    have hqslabs := checkNearGauss4QSlabs_ok
    unfold checkNearGauss4QSlabs at hqslabs
    simp only [Bool.and_eq_true] at hqslabs
    exact (exists_slab_of_chain nearGauss4QSlabs 0 hqslabs.1 hqslabs.2
      (by simpa using hq_nn) hq_hi).resolve_left (by decide)
  obtain ⟨_, hu2F_pos, hu2F_sq, hu6F_pos, hu6F_sq, hmF_pos, hmF_sq,
    hctF_pos, hctF_sq, hrho_pos, hrho_mod, _, huLo_lt, huLo_cond⟩ := slab_scalars_of_ok hsl_ok
  -- Active stereographic `u`-range `sl.uLo / 100000 ≤ u`:
  have hu_ge_uLo : (sl.uLo : ℝ) / 100000 ≤ u := by
    have hfacet := hF.three_a3_le
    have hq_ineq : 4 * (sl.qL : ℝ) * (1 - u ^ 2) ^ 2
        ≤ 100000 * (1 - u ^ 2) ^ 2 + 800000 * u ^ 2 := by
      have h1 : 4 * q * Tc ^ 2 ≤ Tc ^ 2 + 2 * Wc ^ 2 := by
        have hfacR : 3 * a3 ≤ 3 * a1 + 4 * a2 := hfacet
        have hmul : 9 * a3 ≤ 9 * a1 + 12 * a2 := by linarith
        rw [ha3_eq, ha1_eq, ha2_eq] at hmul
        exact le_of_mul_le_mul_left (a := 4 * s) (by linarith) (by positivity)
      have h2 : 4 * ((sl.qL : ℝ) / 100000) * Tc ^ 2 ≤ Tc ^ 2 + 2 * Wc ^ 2 :=
        (mul_le_mul_of_nonneg_right (by linarith) (sq_nonneg Tc)).trans h1
      rw [← hTc_u, ← hWc_u] at h2
      have h3 := mul_le_mul_of_nonneg_left h2 (by positivity : 0 ≤ 100000 * (1 + u ^ 2) ^ 2)
      field_simp [hq1_pos.ne'] at h3
      linarith
    cases h0 : sl.uLo == 0
    · simp only [h0, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
        decide_eq_true_eq] at huLo_cond
      obtain ⟨hqL_gt, huLo_strict⟩ := huLo_cond
      have hqL_gtR : (100000 : ℝ) < 4 * (sl.qL : ℝ) := by exact_mod_cast hqL_gt
      have huLo_stR : (800000 : ℝ) * 100000 ^ 2 * (sl.uLo : ℝ) ^ 2
          < (4 * (sl.qL : ℝ) - 100000) * ((100000 : ℝ) ^ 2 - (sl.uLo : ℝ) ^ 2) ^ 2 := by
        exact_mod_cast huLo_strict
      by_contra hlt
      push Not at hlt
      have huLo_le1 : (sl.uLo : ℝ) / 100000 < 1 := by
        rw [div_lt_one (by norm_num)]; exact_mod_cast huLo_lt
      have hu2_lt : u ^ 2 < ((sl.uLo : ℝ) / 100000) ^ 2 :=
        pow_lt_pow_left₀ hlt hu_nn two_ne_zero
      have h1u2_gt : (1 - ((sl.uLo : ℝ) / 100000) ^ 2) ^ 2 < (1 - u ^ 2) ^ 2 := by
        refine pow_lt_pow_left₀ (by linarith) ?_ two_ne_zero
        have : ((sl.uLo : ℝ) / 100000) ^ 2 < 1 :=
          pow_lt_one₀ (by linarith) huLo_le1 two_ne_zero
        linarith
      have hdiv_st : 800000 * ((sl.uLo : ℝ) / 100000) ^ 2
          < (4 * (sl.qL : ℝ) - 100000) * (1 - ((sl.uLo : ℝ) / 100000) ^ 2) ^ 2 := by
        have hm := div_lt_div_of_pos_right huLo_stR (by norm_num : (0 : ℝ) < 100000 ^ 4)
        convert hm using 1 <;> ring
      have hm_gt := mul_lt_mul_of_pos_left h1u2_gt (sub_pos.2 hqL_gtR)
      have hsub : (4 * (sl.qL : ℝ) - 100000) * (1 - u ^ 2) ^ 2 ≤ 800000 * u ^ 2 := by
        linarith [hq_ineq]
      linarith
    · have hz : sl.uLo = 0 := beq_iff_eq.mp h0
      rw [hz]; simpa using hu_nn
  -- Upper bounds `U2, U4, U6, UT2` on `[sl.uLo / 100000, 1]`:
  set Tv := (1 - u ^ 2) / (1 + u ^ 2)
  set Wv := (2 * u) / (1 + u ^ 2)
  set U2 : ℝ := √s * ((sl.u2Fac : ℝ) / 100000 * Tv)
  set U4 : ℝ := √s * ((163300 : ℝ) / 100000 * Wv)
  set U6 : ℝ := √s * ((sl.u6Fac : ℝ) / 100000 * Tv)
  set UT2 : ℝ := √s * evalInt sl.pUt2 u / (100000 * (1 + u ^ 2))
  have hu2F_posR : (0 : ℝ) < (sl.u2Fac : ℝ) := by exact_mod_cast hu2F_pos
  have hu6F_posR : (0 : ℝ) < (sl.u6Fac : ℝ) := by exact_mod_cast hu6F_pos
  have hmF_posR : (0 : ℝ) < (sl.mFac : ℝ) := by exact_mod_cast hmF_pos
  have hctF_posR : (0 : ℝ) < (sl.ctFac : ℝ) := by exact_mod_cast hctF_pos
  have hpUt2_pos : 0 < evalInt sl.pUt2 u := slab_pUt2_pos_of_ok hsl_mem hsl_ok hu_ge_uLo hu_le1
  have hU2_nn : 0 ≤ U2 := by dsimp only [U2]; rw [hTc_u]; positivity
  have hU4_nn : 0 ≤ U4 := by dsimp only [U4]; rw [hWc_u]; positivity
  have hU6_nn : 0 ≤ U6 := by dsimp only [U6]; rw [hTc_u]; positivity
  have hUT2_nn : 0 ≤ UT2 := by dsimp only [UT2]; positivity
  have hu2_sq : gaussE d (u2cP F ^ 2) ≤ U2 ^ 2 := by
    rw [gE_u2cP_sq]; change 9 * a1 ≤ U2 ^ 2
    rw [ha1_eq]; dsimp only [U2]; rw [hTc_u, mul_pow, hrs_sq]
    have hfac : 4 * (1 - q) ≤ ((sl.u2Fac : ℝ) / 100000) ^ 2 := by
      have hcast : (400000 * (100000 - sl.qL) : ℝ) ≤ (sl.u2Fac : ℝ) ^ 2 := by
        exact_mod_cast hu2F_sq
      rw [div_pow, le_div_iff₀ (by norm_num)]; linarith
    have hm := mul_le_mul_of_nonneg_left hfac (mul_nonneg hs_pos.le (sq_nonneg Tc))
    linarith [show s * Tc ^ 2 * (((sl.u2Fac : ℝ) / 100000) ^ 2)
      = s * ((sl.u2Fac : ℝ) / 100000 * Tc) ^ 2 by ring]
  have hu4_sq : gaussE d (u4cP F ^ 2) ≤ U4 ^ 2 := by
    rw [gE_u4cP_sq]; change 4 * a2 ≤ U4 ^ 2
    rw [ha2_eq]; dsimp only [U4]; rw [hWc_u, mul_pow, hrs_sq]
    have hfac : (8 / 3 : ℝ) ≤ ((163300 : ℝ) / 100000) ^ 2 := by norm_num
    have hm := mul_le_mul_of_nonneg_left hfac (mul_nonneg hs_pos.le (sq_nonneg Wc))
    linarith [show s * Wc ^ 2 * (((163300 : ℝ) / 100000) ^ 2)
      = s * ((163300 : ℝ) / 100000 * Wc) ^ 2 by ring]
  have hu6_sq : gaussE d (u6cP F ^ 2) ≤ U6 ^ 2 := by
    rw [gE_u6cP_sq]; change a3 ≤ U6 ^ 2
    rw [ha3_eq]; dsimp only [U6]; rw [hTc_u, mul_pow, hrs_sq]
    have hfac : (4 / 3 : ℝ) * q ≤ ((sl.u6Fac : ℝ) / 100000) ^ 2 := by
      have hcast : (400000 * (sl.qR : ℝ)) ≤ 3 * (sl.u6Fac : ℝ) ^ 2 := by exact_mod_cast hu6F_sq
      rw [div_pow, le_div_iff₀ (by norm_num)]; linarith
    have hm := mul_le_mul_of_nonneg_left hfac (mul_nonneg hs_pos.le (sq_nonneg Tc))
    linarith [show s * Tc ^ 2 * (((sl.u6Fac : ℝ) / 100000) ^ 2)
      = s * ((sl.u6Fac : ℝ) / 100000 * Tc) ^ 2 by ring]
  have hut2_sq : gaussE d (uTot4P F ^ 2) ≤ UT2 ^ 2 := by
    have hrad_ut := slab_radUt2_lt_of_ok hsl_mem hsl_ok hu_ge_uLo hu_le1
    rw [hF.gE_uTot4P_sq_eq]; change 9 * a1 + 4 * a2 + a3 ≤ UT2 ^ 2
    have hid : 9 * a1 + 4 * a2 + a3 = (4 / 3) * s * ((3 - 2 * q) * Tc ^ 2 + 2 * Wc ^ 2) := by
      linarith [ha1_eq, ha2_eq, ha3_eq]
    rw [hid]
    have hq_le : (3 - 2 * q) * Tc ^ 2 + 2 * Wc ^ 2
        ≤ ((300000 - 2 * (sl.qL : ℝ)) / 100000) * Tc ^ 2 + 2 * Wc ^ 2 := by
      have hm := mul_le_mul_of_nonneg_right
        (by linarith : 3 - 2 * q ≤ (300000 - 2 * (sl.qL : ℝ)) / 100000) (sq_nonneg Tc)
      linarith
    have h_u : ((300000 - 2 * (sl.qL : ℝ)) / 100000) * Tc ^ 2 + 2 * Wc ^ 2
        = ((300000 - 2 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 800000 * u ^ 2)
            / (100000 * (1 + u ^ 2) ^ 2) := by
      rw [← hTc_u, ← hWc_u]; dsimp only [Tv, Wv]; field_simp [hq1_pos.ne']; ring
    have hp_le : ((300000 - 2 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 800000 * u ^ 2)
          / (100000 * (1 + u ^ 2) ^ 2)
        ≤ 3 * (evalInt sl.pUt2 u) ^ 2 / (40000000000 * (1 + u ^ 2) ^ 2) := by
      have h1 : (300000 - 2 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 800000 * u ^ 2
          ≤ 3 * (evalInt sl.pUt2 u) ^ 2 / 400000 := by linarith
      refine (div_le_div_of_nonneg_right h1 (by positivity)).trans_eq ?_
      rw [div_div]; ring
    dsimp only [UT2]; rw [div_pow, mul_pow, hrs_sq]
    have hm := mul_le_mul_of_nonneg_left (hq_le.trans (h_u.trans_le hp_le))
      (mul_nonneg (by norm_num : (0 : ℝ) ≤ 4 / 3) hs_pos.le)
    refine hm.trans_eq ?_
    field_simp [hq1_pos.ne']; ring
  -- Bounds on `(M, Bt, Ct, B)` in `Chaos4.sixth_cumulant_le_sym`:
  set Mub : ℝ := (sl.mFac : ℝ) / 100000 * Tv
  set Btub : ℝ := Wv / 18
  set Ctub : ℝ := (sl.ctFac : ℝ) / 100000 * Tv
  set Bub : ℝ := evalInt sl.pN2 u / (1800000 * (1 + u ^ 2))
  have hpN2_pos : 0 < evalInt sl.pN2 u := slab_pN2_pos_of_ok hsl_mem hsl_ok hu_ge_uLo hu_le1
  have hMub_nn : 0 ≤ Mub := by dsimp only [Mub]; rw [hTc_u]; positivity
  have hBtub_nn : 0 ≤ Btub := by dsimp only [Btub]; rw [hWc_u]; positivity
  have hCtub_nn : 0 ≤ Ctub := by dsimp only [Ctub]; rw [hTc_u]; positivity
  have hBub_nn : 0 ≤ Bub := by dsimp only [Bub]; positivity
  set M0 : ℝ := √(a1 / 32)
  set Bt0 : ℝ := √(a2 / 216)
  set Ct0 : ℝ := √(a3 / 320)
  set B0 : ℝ := √((a1 + 2 * a2 - a3) / 144)
  have hM0_nn : 0 ≤ M0 := Real.sqrt_nonneg _
  have hBt0_nn : 0 ≤ Bt0 := Real.sqrt_nonneg _
  have hCt0_nn : 0 ≤ Ct0 := Real.sqrt_nonneg _
  have hB0_nn : 0 ≤ B0 := Real.sqrt_nonneg _
  have hM0_le : M0 ≤ √s * Mub := by
    have hsq : a1 / 32 ≤ (√s * Mub) ^ 2 := by
      have hid : a1 / 32 = s * Tc ^ 2 * ((1 - q) / 72) := by linarith [ha1_eq]
      rw [hid]; dsimp only [Mub]; rw [hTc_u, mul_pow, hrs_sq]
      have hfac : (1 - q) / 72 ≤ ((sl.mFac : ℝ) / 100000) ^ 2 := by
        have hcast : (100000 * (100000 - sl.qL) : ℝ) ≤ 72 * (sl.mFac : ℝ) ^ 2 := by
          exact_mod_cast hmF_sq
        rw [div_pow, div_le_div_iff₀ (by norm_num) (by norm_num)]; linarith
      have hm := mul_le_mul_of_nonneg_left hfac (mul_nonneg hs_pos.le (sq_nonneg Tc))
      linarith [show s * Tc ^ 2 * (((sl.mFac : ℝ) / 100000) ^ 2)
        = s * ((sl.mFac : ℝ) / 100000 * Tc) ^ 2 by ring]
    rw [← Real.sqrt_sq (mul_nonneg hrs_pos.le hMub_nn)]
    exact Real.sqrt_le_sqrt hsq
  have hBt0_le : Bt0 ≤ √s * Btub := by
    have hsq : a2 / 216 ≤ (√s * Btub) ^ 2 := by
      rw [ha2_eq]; dsimp only [Btub]; rw [hWc_u, mul_pow, hrs_sq]
      linarith [show (2 / 3 * s * Wc ^ 2) / 216 = s * (Wc / 18) ^ 2 by ring]
    rw [← Real.sqrt_sq (mul_nonneg hrs_pos.le hBtub_nn)]
    exact Real.sqrt_le_sqrt hsq
  have hCt0_le : Ct0 ≤ √s * Ctub := by
    have hsq : a3 / 320 ≤ (√s * Ctub) ^ 2 := by
      have hid : a3 / 320 = s * Tc ^ 2 * (q / 240) := by linarith [ha3_eq]
      rw [hid]; dsimp only [Ctub]; rw [hTc_u, mul_pow, hrs_sq]
      have hfac : q / 240 ≤ ((sl.ctFac : ℝ) / 100000) ^ 2 := by
        have hcast : (100000 * (sl.qR : ℝ)) ≤ 240 * (sl.ctFac : ℝ) ^ 2 := by
          exact_mod_cast hctF_sq
        rw [div_pow, div_le_div_iff₀ (by norm_num) (by norm_num)]; linarith
      have hm := mul_le_mul_of_nonneg_left hfac (mul_nonneg hs_pos.le (sq_nonneg Tc))
      linarith [show s * Tc ^ 2 * (((sl.ctFac : ℝ) / 100000) ^ 2)
        = s * ((sl.ctFac : ℝ) / 100000 * Tc) ^ 2 by ring]
    rw [← Real.sqrt_sq (mul_nonneg hrs_pos.le hCtub_nn)]
    exact Real.sqrt_le_sqrt hsq
  have hB0_le : B0 ≤ √s * Bub := by
    have hrad_lt := slab_radN2_lt_of_ok hsl_mem hsl_ok hu_ge_uLo hu_le1
    have hsq : (a1 + 2 * a2 - a3) / 144 ≤ (√s * Bub) ^ 2 := by
      have hid : (a1 + 2 * a2 - a3) / 144
          = (1 / 324) * s * ((1 - 4 * q) * Tc ^ 2 + 3 * Wc ^ 2) := by
        linarith [ha1_eq, ha2_eq, ha3_eq]
      rw [hid]
      have hq_le : (1 - 4 * q) * Tc ^ 2 + 3 * Wc ^ 2
          ≤ ((100000 - 4 * (sl.qL : ℝ)) / 100000) * Tc ^ 2 + 3 * Wc ^ 2 := by
        have hm := mul_le_mul_of_nonneg_right
          (by linarith : 1 - 4 * q ≤ (100000 - 4 * (sl.qL : ℝ)) / 100000) (sq_nonneg Tc)
        linarith
      have h_u : ((100000 - 4 * (sl.qL : ℝ)) / 100000) * Tc ^ 2 + 3 * Wc ^ 2
          = ((100000 - 4 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 1200000 * u ^ 2)
              / (100000 * (1 + u ^ 2) ^ 2) := by
        rw [← hTc_u, ← hWc_u]; dsimp only [Tv, Wv]; field_simp [hq1_pos.ne']; ring
      have hp_le : ((100000 - 4 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 1200000 * u ^ 2)
            / (100000 * (1 + u ^ 2) ^ 2)
          ≤ (evalInt sl.pN2 u) ^ 2 / (10000000000 * (1 + u ^ 2) ^ 2) := by
        have h1 : (100000 - 4 * (sl.qL : ℝ)) * (1 - u ^ 2) ^ 2 + 1200000 * u ^ 2
            ≤ (evalInt sl.pN2 u) ^ 2 / 100000 := by linarith
        refine (div_le_div_of_nonneg_right h1 (by positivity)).trans_eq ?_
        rw [div_div]; ring
      dsimp only [Bub]; rw [mul_pow, hrs_sq]
      have hm := mul_le_mul_of_nonneg_left (hq_le.trans (h_u.trans_le hp_le))
        (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 324) hs_pos.le)
      refine hm.trans_eq ?_
      field_simp [hq1_pos.ne']; ring
    rw [← Real.sqrt_sq (mul_nonneg hrs_pos.le hBub_nn)]
    exact Real.sqrt_le_sqrt hsq
  -- Apply `Chaos4.sixth_cumulant_le_sym` and weighted AM-GM with `ρ = sl.rho4 / 4`:
  set κ6 : ℝ := gaussE d (F ^ 6) - 15 - 15 * s - 10 * (gaussE d (F ^ 3)) ^ 2
  set rho : ℝ := (sl.rho4 : ℝ) / 4
  set invRho360R : ℝ := (((4 * 360) / sl.rho4 : Int) : ℝ)
  have hrho_posR : 0 < (sl.rho4 : ℝ) := by exact_mod_cast hrho_pos
  have hrho_pos' : 0 < rho := by dsimp only [rho]; positivity
  have hinv_eq : 190080 / rho = 528 * invRho360R := by
    have hdvd : sl.rho4 ∣ 4 * 360 := by
      have hd360 : sl.rho4 ∣ 360 := Int.dvd_of_emod_eq_zero hrho_mod
      exact dvd_mul_of_dvd_right hd360 4
    have hmulI : ((4 * 360) / sl.rho4) * sl.rho4 = 1440 := Int.ediv_mul_cancel hdvd
    have hmulR : invRho360R * (sl.rho4 : ℝ) = 1440 := by
      dsimp only [invRho360R]; exact_mod_cast hmulI
    dsimp only [rho]
    field_simp [hrho_posR.ne']
    linarith
  have hinv_nn : 0 ≤ invRho360R := by
    have : 0 < 528 * invRho360R := by rw [← hinv_eq]; positivity
    linarith
  have hk6_sym : κ6 ≤ √s ^ 3 * (34560 * Mub ^ 2 * Btub + 302400 * Mub * Btub ^ 2
        + 259200 * Mub * Btub * Ctub + 345600 * Mub * Ctub ^ 2
        + 725760 * Btub ^ 2 * Ctub + 1209600 * Btub * Ctub ^ 2 + 768000 * Ctub ^ 3
        + 5760 * Mub ^ 2 * Bub + 116640 * Btub ^ 2 * Bub + 259200 * Ctub ^ 2 * Bub
        + 46080 * Mub ^ 2 * Ctub
        + 190080 * rho * Btub * Ctub * Mub + 528 * invRho360R * Btub * Ctub * Bub) := by
    have hraw := hF.sixth_cumulant_le_sym hunit
    dsimp only at hraw
    change κ6 ≤ 34560 * M0 ^ 2 * Bt0 + 69120 * M0 * Bt0 ^ 2 + 259200 * M0 * Bt0 * Ct0
        + 115200 * M0 * Ct0 ^ 2 + 725760 * Bt0 ^ 2 * Ct0 + 1209600 * Bt0 * Ct0 ^ 2
        + 768000 * Ct0 ^ 3 + 5760 * (M0 * √B0) ^ 2 + 233280 * (Bt0 * √M0) ^ 2
        + 345600 * (Bt0 * √M0) * (Ct0 * √B0) + 116640 * (Bt0 * √B0) ^ 2
        + 34560 * (Bt0 * √B0) * (Ct0 * √M0) + 259200 * (Ct0 * √B0) ^ 2
        + 46080 * (Ct0 * √M0) * (M0 * √M0) + 230400 * (Ct0 * √M0) ^ 2 at hraw
    have hMh_sq : √M0 ^ 2 = M0 := Real.sq_sqrt hM0_nn
    have hBh_sq : √B0 ^ 2 = B0 := Real.sq_sqrt hB0_nn
    have h_amgm : 380160 * (Bt0 * Ct0 * (√M0 * √B0))
        ≤ 190080 * rho * (Bt0 * Ct0 * M0) + 528 * invRho360R * (Bt0 * Ct0 * B0) := by
      have hsq : 2 * rho * (√M0 * √B0) ≤ rho ^ 2 * M0 + B0 := by
        have hnn : 0 ≤ (rho * √M0 - √B0) ^ 2 := sq_nonneg _
        have hid : (rho * √M0 - √B0) ^ 2
            = rho ^ 2 * √M0 ^ 2 - 2 * rho * (√M0 * √B0) + √B0 ^ 2 := by ring
        rw [hMh_sq, hBh_sq] at hid
        linarith only [hnn, hid]
      have hdiv : √M0 * √B0 ≤ (rho / 2) * M0 + B0 / (2 * rho) := by
        rw [← sub_nonneg]
        have : (rho / 2) * M0 + B0 / (2 * rho) - √M0 * √B0
            = (rho ^ 2 * M0 + B0 - 2 * rho * (√M0 * √B0)) / (2 * rho) := by
          field_simp [hrho_pos'.ne']
        rw [this]
        exact div_nonneg (by linarith only [hsq]) (by positivity)
      have hm := mul_le_mul_of_nonneg_left hdiv
        (by positivity : 0 ≤ 380160 * (Bt0 * Ct0))
      have heq : 380160 * (Bt0 * Ct0) * ((rho / 2) * M0 + B0 / (2 * rho))
          = 190080 * rho * (Bt0 * Ct0 * M0) + (190080 / rho) * (Bt0 * Ct0 * B0) := by ring
      rw [heq, hinv_eq] at hm
      exact (by ring : 380160 * (Bt0 * Ct0 * (√M0 * √B0))
        = 380160 * (Bt0 * Ct0) * (√M0 * √B0)).trans_le hm
    have hcomb : κ6 ≤ 34560 * M0 ^ 2 * Bt0 + 302400 * M0 * Bt0 ^ 2
        + 259200 * M0 * Bt0 * Ct0 + 345600 * M0 * Ct0 ^ 2
        + 725760 * Bt0 ^ 2 * Ct0 + 1209600 * Bt0 * Ct0 ^ 2 + 768000 * Ct0 ^ 3
        + 5760 * M0 ^ 2 * B0 + 116640 * Bt0 ^ 2 * B0 + 259200 * Ct0 ^ 2 * B0
        + 46080 * M0 ^ 2 * Ct0
        + 190080 * rho * (Bt0 * Ct0 * M0) + 528 * invRho360R * (Bt0 * Ct0 * B0) := by
      have hR_eq : 34560 * M0 ^ 2 * Bt0 + 69120 * M0 * Bt0 ^ 2 + 259200 * M0 * Bt0 * Ct0
            + 115200 * M0 * Ct0 ^ 2 + 725760 * Bt0 ^ 2 * Ct0 + 1209600 * Bt0 * Ct0 ^ 2
            + 768000 * Ct0 ^ 3 + 5760 * (M0 * √B0) ^ 2 + 233280 * (Bt0 * √M0) ^ 2
            + 345600 * (Bt0 * √M0) * (Ct0 * √B0) + 116640 * (Bt0 * √B0) ^ 2
            + 34560 * (Bt0 * √B0) * (Ct0 * √M0) + 259200 * (Ct0 * √B0) ^ 2
            + 46080 * (Ct0 * √M0) * (M0 * √M0) + 230400 * (Ct0 * √M0) ^ 2
          = (34560 * M0 ^ 2 * Bt0 + 302400 * M0 * Bt0 ^ 2
            + 259200 * M0 * Bt0 * Ct0 + 345600 * M0 * Ct0 ^ 2
            + 725760 * Bt0 ^ 2 * Ct0 + 1209600 * Bt0 * Ct0 ^ 2 + 768000 * Ct0 ^ 3
            + 5760 * M0 ^ 2 * B0 + 116640 * Bt0 ^ 2 * B0 + 259200 * Ct0 ^ 2 * B0
            + 46080 * M0 ^ 2 * Ct0)
            + 380160 * (Bt0 * Ct0 * (√M0 * √B0)) := by
        linear_combination (5760 * M0 ^ 2 + 116640 * Bt0 ^ 2 + 259200 * Ct0 ^ 2) * hBh_sq
          + (233280 * Bt0 ^ 2 + 46080 * M0 * Ct0 + 230400 * Ct0 ^ 2) * hMh_sq
      rw [hR_eq] at hraw
      exact (hraw.trans (add_le_add le_rfl h_amgm)).trans_eq (add_assoc _ _ _).symm
    have m3 {x y z X Y Z : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z)
        (hX : x ≤ √s * X) (hY : y ≤ √s * Y) (hZ : z ≤ √s * Z) :
        x * y * z ≤ √s ^ 3 * (X * Y * Z) := by
      have hXY : 0 ≤ (√s * X) * (√s * Y) :=
        mul_nonneg (hx.trans hX) (hy.trans hY)
      have h12 := mul_le_mul hX hY hy (hx.trans hX)
      exact (mul_le_mul h12 hZ hz hXY).trans_eq (by ring)
    have m21 {x y X Y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (hX : x ≤ √s * X) (hY : y ≤ √s * Y) :
        x ^ 2 * y ≤ √s ^ 3 * (X ^ 2 * Y) := by
      simpa only [sq] using m3 hx hx hy hX hX hY
    have m12 {x y X Y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (hX : x ≤ √s * X) (hY : y ≤ √s * Y) :
        x * y ^ 2 ≤ √s ^ 3 * (X * Y ^ 2) := by
      have h := m3 hx hy hy hX hY hY
      rwa [show x * y * y = x * y ^ 2 by ring, show X * Y * Y = X * Y ^ 2 by ring] at h
    have m30 {x X : ℝ} (hx : 0 ≤ x) (hX : x ≤ √s * X) :
        x ^ 3 ≤ √s ^ 3 * X ^ 3 := by
      have h := m3 hx hx hx hX hX hX
      rwa [show x * x * x = x ^ 3 by ring, show X * X * X = X ^ 3 by ring] at h
    have t1 := m21 hM0_nn hBt0_nn hM0_le hBt0_le
    have t2 := m12 hM0_nn hBt0_nn hM0_le hBt0_le
    have t3 := m3 hM0_nn hBt0_nn hCt0_nn hM0_le hBt0_le hCt0_le
    have t4 := m12 hM0_nn hCt0_nn hM0_le hCt0_le
    have t5 := m21 hBt0_nn hCt0_nn hBt0_le hCt0_le
    have t6 := m12 hBt0_nn hCt0_nn hBt0_le hCt0_le
    have t7 := m30 hCt0_nn hCt0_le
    have t8 := m21 hM0_nn hB0_nn hM0_le hB0_le
    have t9 := m21 hBt0_nn hB0_nn hBt0_le hB0_le
    have t10 := m21 hCt0_nn hB0_nn hCt0_le hB0_le
    have t11 := m21 hM0_nn hCt0_nn hM0_le hCt0_le
    have t12 : 190080 * rho * (Bt0 * Ct0 * M0) ≤ √s ^ 3 * (190080 * rho * Btub * Ctub * Mub) :=
      (mul_le_mul_of_nonneg_left (m3 hBt0_nn hCt0_nn hM0_nn hBt0_le hCt0_le hM0_le)
        (by positivity : 0 ≤ 190080 * rho)).trans_eq (by ring)
    have t13 : 528 * invRho360R * (Bt0 * Ct0 * B0)
        ≤ √s ^ 3 * (528 * invRho360R * Btub * Ctub * Bub) :=
      (mul_le_mul_of_nonneg_left (m3 hBt0_nn hCt0_nn hB0_nn hBt0_le hCt0_le hB0_le)
        (by positivity : 0 ≤ 528 * invRho360R)).trans_eq (by ring)
    have hrhs_eq : √s ^ 3 * (34560 * Mub ^ 2 * Btub + 302400 * Mub * Btub ^ 2
          + 259200 * Mub * Btub * Ctub + 345600 * Mub * Ctub ^ 2
          + 725760 * Btub ^ 2 * Ctub + 1209600 * Btub * Ctub ^ 2 + 768000 * Ctub ^ 3
          + 5760 * Mub ^ 2 * Bub + 116640 * Btub ^ 2 * Bub + 259200 * Ctub ^ 2 * Bub
          + 46080 * Mub ^ 2 * Ctub
          + 190080 * rho * Btub * Ctub * Mub + 528 * invRho360R * Btub * Ctub * Bub)
        = 34560 * (√s ^ 3 * (Mub ^ 2 * Btub)) + 302400 * (√s ^ 3 * (Mub * Btub ^ 2))
          + 259200 * (√s ^ 3 * (Mub * Btub * Ctub)) + 345600 * (√s ^ 3 * (Mub * Ctub ^ 2))
          + 725760 * (√s ^ 3 * (Btub ^ 2 * Ctub)) + 1209600 * (√s ^ 3 * (Btub * Ctub ^ 2))
          + 768000 * (√s ^ 3 * Ctub ^ 3) + 5760 * (√s ^ 3 * (Mub ^ 2 * Bub))
          + 116640 * (√s ^ 3 * (Btub ^ 2 * Bub)) + 259200 * (√s ^ 3 * (Ctub ^ 2 * Bub))
          + 46080 * (√s ^ 3 * (Mub ^ 2 * Ctub))
          + √s ^ 3 * (190080 * rho * Btub * Ctub * Mub)
          + √s ^ 3 * (528 * invRho360R * Btub * Ctub * Bub) := by ring
    rw [hrhs_eq]
    linarith only [hcomb, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13]
  -- Apply `chaos4_l1_sub_cGauss_le_two_step`:
  have hmain := chaos4_l1_sub_cGauss_le_two_step hF hunit hs hU2_nn hU4_nn hU6_nn hUT2_nn
    hu2_sq hu4_sq hu6_sq hut2_sq
  dsimp only at hmain
  -- Bound `-cGauss * (s - E[F³]²) / 24`:
  have hdrift_ev : evalInt nearGauss4DriftPoly u
      = (nearGauss4CLo : ℝ) * (72 * 10 ^ 22) * (3 - 2 * u ^ 2 + 3 * u ^ 4) * (1 + u ^ 2) := by
    unfold nearGauss4DriftPoly
    simp only [evalInt_scale, evalInt_mul, evalInt_cons, evalInt_nil]
    push_cast; ring
  have hq4_pos : 0 < 3 - 2 * u ^ 2 + 3 * u ^ 4 := by
    have hid : 3 - 2 * u ^ 2 + 3 * u ^ 4 = 2 + (1 - u ^ 2) ^ 2 + 2 * u ^ 4 := by ring
    have hu4_nn : 0 ≤ u ^ 4 := pow_nonneg hu_nn 4
    linarith only [hid, hu4_nn, sq_nonneg (1 - u ^ 2)]
  have hdrift_pos : 0 < evalInt nearGauss4DriftPoly u := by
    rw [hdrift_ev]; unfold nearGauss4CLo; positivity
  have hdrift_le : -cGauss * (s - (gaussE d (F ^ 3)) ^ 2) / 24
      ≤ -(s * evalInt nearGauss4DriftPoly u / (5184 * 10 ^ 30 * (1 + u ^ 2) ^ 3)) := by
    have hm3 := hF.third_moment_sq_le_a2
    rw [hunit, mul_one] at hm3
    have hs_sub : s * ((3 - 2 * u ^ 2 + 3 * u ^ 4) / (3 * (1 + u ^ 2) ^ 2))
        ≤ s - (gaussE d (F ^ 3)) ^ 2 := by
      have h1 : s - a2 = s * ((3 - 2 * u ^ 2 + 3 * u ^ 4) / (3 * (1 + u ^ 2) ^ 2)) := by
        rw [ha2_eq, ← hWc_u]; dsimp only [Wv]; field_simp [hq1_pos.ne']; ring
      linarith only [hm3, h1]
    have hc_gt : (nearGauss4CLo : ℝ) / 100000000 < cGauss := by
      simpa [nearGauss4Scale8] using cGauss_gt
    have h1 : ((nearGauss4CLo : ℝ) / 100000000)
          * (s * ((3 - 2 * u ^ 2 + 3 * u ^ 4) / (3 * (1 + u ^ 2) ^ 2))) / 24
        ≤ cGauss * (s - (gaussE d (F ^ 3)) ^ 2) / 24 := by
      refine div_le_div_of_nonneg_right ?_ (by norm_num)
      exact mul_le_mul hc_gt.le hs_sub
        (mul_nonneg hs_pos.le (div_nonneg hq4_pos.le (by positivity))) cGauss_pos.le
    have hid : ((nearGauss4CLo : ℝ) / 100000000)
          * (s * ((3 - 2 * u ^ 2 + 3 * u ^ 4) / (3 * (1 + u ^ 2) ^ 2))) / 24
        = s * evalInt nearGauss4DriftPoly u / (5184 * 10 ^ 30 * (1 + u ^ 2) ^ 3) := by
      rw [hdrift_ev]; field_simp [hq1_pos.ne']; ring
    linarith only [h1, hid]
  -- Strict inequality `cGauss * κ₆ / 240 + twoStep < s * evalInt nearGauss4DriftPoly u / DEN`:
  have hc_lt : cGauss < (nearGauss4CHi : ℝ) / 100000000 := by
    simpa [nearGauss4Scale8] using cGauss_lt
  have hMrs_lt1 : ((nearGauss4M10 : ℝ) / 10) * √s < 1 := by
    unfold nearGauss4M10; push_cast
    have hsq : ((2578 / 10 : ℝ) * √s) ^ 2 < 1 ^ 2 := by
      rw [mul_pow, hrs_sq]
      have hs' : s ≤ 1 / 66500 := hs
      linarith only [hs']
    by_contra hge
    push Not at hge
    have h1 := pow_le_pow_left₀ zero_le_one hge 2
    linarith only [hsq, h1]
  set twoStepVal : ℝ := (1 / 64 : ℝ) * ∑ k ∈ ({2, 4, 6} : Finset ℕ),
      ((∑ l ∈ ({2, 4, 6} : Finset ℕ), ∑ j ∈ ({2, 4, 6} : Finset ℕ),
          (((Int.natAbs (nearGauss4Env k l).2.2 : Int) : ℝ) / 10000000)
            * (if l = 2 then U2 else if l = 4 then U4 else U6)
            * (((nearGauss4ContrUb1000 j k l : ℝ) / 1000)
              * (if j = 2 then U2 else if j = 4 then U4 else U6)
              * (if k = 2 then U2 else if k = 4 then U4 else U6)))
        + ∑ j ∈ ({2, 4, 6} : Finset ℕ),
            (((nearGauss4TriA j k : ℝ) / 10000000000) * UT2
              + ((nearGauss4TriD j k : ℝ) / 10000000000) * (274 / 100)
                * ((1968 / 1000) * U2 + (5028 / 1000) * U4 + (13695 / 1000) * U6))
              * (if j = 2 then U2 else if j = 4 then U4 else U6)
              * (if k = 2 then U2 else if k = 4 then U4 else U6))
  have hrem_strict : cGauss * κ6 / 240 + twoStepVal
      < s * evalInt nearGauss4DriftPoly u / (5184 * 10 ^ 30 * (1 + u ^ 2) ^ 3) := by
    have hrem_lt10 := slab_rem_lt_of_ok hsl_mem hsl_ok hu_ge_uLo hu_le1
    have hrem_lt : evalInt (nearGauss4SlabRemPoly sl) u
        < ((nearGauss4M10 : ℝ) / 10) * evalInt nearGauss4DriftPoly u := by
      linarith only [hrem_lt10]
    have hpoly_bound : √s ^ 3 * evalInt (nearGauss4SlabRemPoly sl) u
          / (5184 * 10 ^ 30 * (1 + u ^ 2) ^ 3)
        < s * evalInt nearGauss4DriftPoly u / (5184 * 10 ^ 30 * (1 + u ^ 2) ^ 3) := by
      refine div_lt_div_of_pos_right ?_ (by positivity)
      have hs3_eq : √s ^ 3 = s * √s := by
        calc √s ^ 3 = √s ^ 2 * √s := by ring
          _ = s * √s := by rw [hrs_sq]
      rw [hs3_eq]
      calc (s * √s) * evalInt (nearGauss4SlabRemPoly sl) u
          < (s * √s) * (((nearGauss4M10 : ℝ) / 10) * evalInt nearGauss4DriftPoly u) :=
            mul_lt_mul_of_pos_left hrem_lt (mul_pos hs_pos hrs_pos)
        _ = s * ((((nearGauss4M10 : ℝ) / 10) * √s) * evalInt nearGauss4DriftPoly u) := by ring
        _ < s * (1 * evalInt nearGauss4DriftPoly u) :=
            mul_lt_mul_of_pos_left (mul_lt_mul_of_pos_right hMrs_lt1 hdrift_pos) hs_pos
        _ = s * evalInt nearGauss4DriftPoly u := by ring
    set K_ub : ℝ := √s ^ 3 * (34560 * Mub ^ 2 * Btub + 302400 * Mub * Btub ^ 2
      + 259200 * Mub * Btub * Ctub + 345600 * Mub * Ctub ^ 2
      + 725760 * Btub ^ 2 * Ctub + 1209600 * Btub * Ctub ^ 2 + 768000 * Ctub ^ 3
      + 5760 * Mub ^ 2 * Bub + 116640 * Btub ^ 2 * Bub + 259200 * Ctub ^ 2 * Bub
      + 46080 * Mub ^ 2 * Ctub
      + 190080 * rho * Btub * Ctub * Mub + 528 * invRho360R * Btub * Ctub * Bub)
    have hK_nn : 0 ≤ K_ub := by dsimp only [K_ub]; positivity
    have hk6_c : cGauss * κ6 / 240 ≤ ((nearGauss4CHi : ℝ) / (240 * 100000000)) * K_ub := by
      have hc240 : cGauss / 240 ≤ (nearGauss4CHi : ℝ) / (240 * 100000000) :=
        (div_le_div_of_nonneg_right hc_lt.le (by norm_num : (0 : ℝ) ≤ 240)).trans_eq
          (by rw [div_div]; ring)
      calc cGauss * κ6 / 240 = (cGauss / 240) * κ6 := by ring
        _ ≤ (cGauss / 240) * K_ub :=
            mul_le_mul_of_nonneg_left hk6_sym (div_nonneg cGauss_pos.le (by norm_num))
        _ ≤ ((nearGauss4CHi : ℝ) / (240 * 100000000)) * K_ub :=
            mul_le_mul_of_nonneg_right hc240 hK_nn
    exact ((add_le_add hk6_c le_rfl).trans_eq
      (evalInt_nearGauss4SlabRemPoly sl √s u)).trans_lt hpoly_bound
  have hmain' : (∫ x, |eval x F| ∂(stdGaussian d)) - cGauss
      ≤ -cGauss * (s - (gaussE d (F ^ 3)) ^ 2) / 24 + (cGauss * κ6 / 240 + twoStepVal) := by
    rw [← add_assoc]; exact hmain
  have hfin : (∫ x, |eval x F| ∂(stdGaussian d)) - cGauss < 0 :=
    hmain'.trans_lt ((add_lt_add_of_le_of_lt hdrift_le hrem_strict).trans_eq (neg_add_cancel _))
  exact sub_neg.mp hfin

end

end Grothe.Chaos.Fourth
