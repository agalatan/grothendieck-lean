import Grothe.Chaos.Third.NearGauss1D
import Grothe.Chaos.Third.SOSSlabs
import Grothe.Chaos.Third.WickProd

/-!
# Near-Gaussian two-step Stein resolvent on `V₃(ℝᵈ)` (`0 < s ≤ 1 / 1730`)

This module combines the 1D Mehler–Stein calculus and 256-cell certified kernel envelopes of
`Chaos3NearGauss1D.lean` with the Wick chaos-product projections and hypercontractive fourth-moment
bounds of `Chaos3WickProd.lean` to prove the sharp Gaussian `L¹` bound throughout the near-Gaussian
regime `0 < s(F) ≤ 1 / 1730` (`1 / 2000 < 1 / 1730`):

1. **Clamped-`z` Fubini swap & two-step Gaussian Stein identity**
   (`integral_stdGaussian_intervalIntegral_swap`, `chaos3_two_step_stein`): swaps `stdGaussian d`
   expectations with compact `[a, b]` `z`-integrals and proves for any `Chaos3 F`
   (`gaussE d (F * F) = 1`) and `ouL W = -m W` that
   `E[(g''(F) - F g'(F) + (m/3) g(F)) W] = -(1/3) E[g''(F) uTotP(F) W]`.
2. **Mehler expansion & two-step Ornstein–Uhlenbeck resolvent** (`chaos3_stein_eps_decomp`):
   expands `-(1/3) E[steinPhi'Eps ε(F) uTotP(F)]` on `[ε, 1 - ε]` into the exact fourth- and
   sixth-cumulant terms `-c s / 24 + c κ₆ / 240` (up to `1 - O(ε¹²)`) plus the 10 two-step kernel
   expectations `-(1/27) ∑_{j,k,ℓ} E[kernelJ k l ε (F) uTotP(F) prodProj(F, j, k, ℓ)]` and `O(√ε)`
   boundary remainders.
3. **Centered `L²`/`L⁴` envelope & limit `ε_N → 0`** (`chaos3_l1_sub_cGauss_le_nearGauss`):
   kills the `cCenter k l ε` component for `ℓ ∈ {0, 6, 8}` and the mismatched chaos cross-terms for
   `ℓ ∈ {2, 4}` by Ornstein–Uhlenbeck orthogonality, bounds all 10 centered deviations by
   `(29 / 25) s^{3/2}` via `nearGaussP5Scaled` and `segRatStrictOK_sound`, lets `N → ∞` along
   `ε_N = 1 / (N + 262144)` to eliminate all `O(√ε_N)` boundary errors, and combines with
   `Chaos3.wick6_le_67` (`κ₆ ≤ 67 s^{3/2}`) to prove:
   * `chaos3_l1_le_nearGauss_slope`: `s ≤ 1 / 6920 ⟹ ∫ |F| ≤ √(2 / π) * (1 - s / 48)`,
   * `chaos3_l1_lt_sqrt_two_div_pi_of_s_le`: `s ≤ 1 / 1730 ⟹ ∫ |F| < √(2 / π)`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset Filter MeasureTheory MvPolynomial Real Set
open scoped Topology

namespace Grothe.Chaos.Third


noncomputable section

/-! ### Section 1: Clamped-`z` Fubini swap and polynomial `L²`/`L⁴` Cauchy–Schwarz -/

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
    have hUU' : U ^ 2 ≤ U' ^ 2 := by dsimp only [U']; nlinarith
    have hVV' : V ^ 2 ≤ V' ^ 2 := by dsimp only [V']; nlinarith
    have hsum : V' ^ 2 * gaussE d (P ^ 2) + U' ^ 2 * gaussE d (Q ^ 2) ≤ 2 * U' ^ 2 * V' ^ 2 := by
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
  exact (abs_integral_le_integral_abs).trans (integral_abs_eval_mul_le P Q hU hV hP hQ)

/-- Binomial `L²` triangle inequality for `gaussE d`. -/
lemma gE_add_sq_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {a b : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hP : gaussE d (P ^ 2) ≤ a ^ 2) (hQ : gaussE d (Q ^ 2) ≤ b ^ 2) :
    gaussE d ((P + Q) ^ 2) ≤ (a + b) ^ 2 := by
  have hPQ := (le_abs_self _).trans (gE_mul_le_of_sq_le P Q ha hb hP hQ)
  have hexp : (P + Q) ^ 2 = P ^ 2 + 2 * (P * Q) + Q ^ 2 := by ring
  rw [hexp, map_add, map_add, ofNat_mul_apply]
  nlinarith

/-- Binomial `L⁴` Minkowski inequality for `gaussE d` via pure polynomial Cauchy–Schwarz. -/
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
  have hPQ_sq : gaussE d ((P * Q) ^ 2) ≤ (a * b) ^ 2 := by
    simpa [mul_pow] using h22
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

/-! ### Section 2: Two-step Gaussian Stein identity and polynomial moments against `uTotP` -/

lemma eval_three_tauP_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF2 : gaussE d (F * F) = 1) (ω : Fin d → ℝ) :
    3 * eval ω (tauP F) = 3 + eval ω (uTotP F) := by
  unfold uTotP
  simp only [hF2, map_mul, map_sub, map_ofNat, eval_C]
  ring

/-- **Two-step Gaussian Stein identity**: for `Chaos3 F` with `gaussE d (F * F) = 1`, any
polynomial `W` with `ouL W = -m W`, and `C²` polynomially bounded `g`,
`E[(g''(F) - F g'(F) + (m/3) g(F)) W] = -(1/3) E[g''(F) uTotP(F) W]`. -/
theorem chaos3_two_step_stein {d : ℕ} {F W : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) {m : ℝ}
    (houW : ouL W = -(C m * W))
    {g g' g'' : ℝ → ℝ} {M₁ M₂ : ℝ} {k₁ k₂ : ℕ}
    (hg : PolyBoundC1 g g' M₁ k₁) (hg' : PolyBoundC1 g' g'' M₂ k₂) :
    ∫ ω, (g'' (eval ω F) - eval ω F * g' (eval ω F) + (m / 3) * g (eval ω F)) * eval ω W
        ∂(stdGaussian d)
      = -(1 / 3) * ∫ ω, g'' (eval ω F) * eval ω (uTotP F) * eval ω W ∂(stdGaussian d) := by
  have hA := hg'.chaos3_stein_F hF.eig W
  have hB := hg.stein_ouL F W
  have hiA : Integrable (fun ω ↦
      ((3 * eval ω (tauP F) * g'' (eval ω F) - 3 * eval ω F * g' (eval ω F)) * eval ω W
        + eval ω (gam F W) * g' (eval ω F))) (stdGaussian d) := by
    have h1 : Integrable (fun ω ↦ eval ω (3 * tauP F * W) * g'' (eval ω F)
        - eval ω (3 * F * W) * g' (eval ω F)
        + eval ω (gam F W) * g' (eval ω F)) (stdGaussian d) :=
      ((hg'.integrable' (3 * tauP F * W) F).sub (hg'.integrable (3 * F * W) F)).add
        (hg'.integrable (gam F W) F)
    exact h1.congr (Eventually.of_forall fun ω ↦ by simp only [map_mul, map_ofNat]; ring)
  have hiB : Integrable (fun ω ↦ eval ω (gam F W) * g' (eval ω F)
      + eval ω (ouL W) * g (eval ω F)) (stdGaussian d) :=
    (hg'.integrable (gam F W) F).add (hg.integrable (ouL W) F)
  have hiL : Integrable (fun ω ↦
      (g'' (eval ω F) - eval ω F * g' (eval ω F) + (m / 3) * g (eval ω F)) * eval ω W)
      (stdGaussian d) := by
    have h1 : Integrable (fun ω ↦ eval ω W * g'' (eval ω F)
        - eval ω (F * W) * g' (eval ω F)
        + (m / 3) * (eval ω W * g (eval ω F))) (stdGaussian d) :=
      ((hg'.integrable' W F).sub (hg'.integrable (F * W) F)).add
        ((hg.integrable W F).const_mul (m / 3))
    exact h1.congr (Eventually.of_forall fun ω ↦ by simp only [map_mul]; ring)
  have hiR : Integrable (fun ω ↦ g'' (eval ω F) * eval ω (uTotP F) * eval ω W)
      (stdGaussian d) :=
    (hg'.integrable' (uTotP F * W) F).congr (Eventually.of_forall fun ω ↦ by
      simp only [map_mul]; ring)
  have hdiff : ∫ ω, (3 * ((g'' (eval ω F) - eval ω F * g' (eval ω F)
          + (m / 3) * g (eval ω F)) * eval ω W)
        + g'' (eval ω F) * eval ω (uTotP F) * eval ω W) ∂(stdGaussian d) = 0 := by
    have hsub := integral_sub hiA hiB
    rw [hA, hB, sub_zero] at hsub
    refine Eq.trans (integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)) hsub
    have htau := eval_three_tauP_eq hF2 ω
    have hou : eval ω (ouL W) = -m * eval ω W := by
      rw [houW]; simp only [map_neg, map_mul, eval_C]; ring
    rw [hou]
    linear_combination -htau * g'' (eval ω F) * eval ω W
  rw [integral_add (hiL.const_mul 3) hiR, integral_const_mul] at hdiff
  linarith

/-- First-step Stein identity for `∫ |F| - cGauss` via `steinPhi`, and `N → ∞` limit along
`ε_N = 1 / (N + 262144)`. -/
lemma chaos3_l1_sub_cGauss_tendsto {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    Tendsto (fun N : ℕ ↦
        -(1 / 3) * ∫ ω, steinPhi'Eps (1 / ((N : ℝ) + 262144)) (eval ω F) * eval ω (uTotP F)
          ∂(stdGaussian d))
      atTop (nhds ((∫ ω, |eval ω F| ∂(stdGaussian d)) - cGauss)) := by
  have hst := polyBoundC1_steinPhi.chaos3_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by
    unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hi_abs : Integrable (fun ω ↦ |eval ω F|) (stdGaussian d) :=
    (integrable_eval F).norm
  have hi_sub : Integrable (fun ω ↦ |eval ω F| - cGauss) (stdGaussian d) :=
    hi_abs.sub (integrable_const cGauss)
  have hi_u : Integrable (fun ω ↦ steinPhi' (eval ω F) * eval ω (uTotP F)) (stdGaussian d) :=
    (polyBoundC1_steinPhi.integrable' (uTotP F) F).congr (Eventually.of_forall fun ω ↦ mul_comm _ _)
  have hpt : ∀ ω : Fin d → ℝ,
      3 * eval ω (tauP F) * steinPhi' (eval ω F) - 3 * eval ω F * steinPhi (eval ω F)
        = 3 * (|eval ω F| - cGauss) + steinPhi' (eval ω F) * eval ω (uTotP F) := fun ω ↦ by
    have htau := eval_three_tauP_eq hF2 ω
    have hode : steinPhi' (eval ω F) - eval ω F * steinPhi (eval ω F)
        = |eval ω F| - cGauss := by unfold steinPhi'; ring
    linear_combination htau * steinPhi' (eval ω F) + 3 * hode
  simp_rw [hpt] at hst
  rw [integral_add (hi_sub.const_mul 3) hi_u, integral_const_mul,
    integral_sub hi_abs (integrable_const cGauss), integral_const, probReal_univ, one_smul] at hst
  have hexact : (∫ ω, |eval ω F| ∂(stdGaussian d)) - cGauss
      = -(1 / 3) * ∫ ω, steinPhi' (eval ω F) * eval ω (uTotP F) ∂(stdGaussian d) := by
    linarith
  rw [hexact]
  refine Filter.Tendsto.const_mul (-(1 / 3)) ?_
  refine tendsto_integral_of_dominated_convergence
    (bound := fun ω ↦ cGauss * |eval ω (uTotP F)|) ?_ ?_ ?_ ?_
  · intro N
    have hε0 : (0 : ℝ) < 1 / ((N : ℝ) + 262144) := by positivity
    have hε1 : (1 / ((N : ℝ) + 262144) : ℝ) < 1 / 2 := by
      rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
      linarith [Nat.cast_nonneg (α := ℝ) N]
    exact (((continuous_steinPhi'Eps hε0 hε1).comp (continuous_eval F)).mul
      (continuous_eval (uTotP F))).aestronglyMeasurable
  · exact (integrable_eval (uTotP F)).norm.const_mul cGauss
  · intro N
    have hε0 : (0 : ℝ) < 1 / ((N : ℝ) + 262144) := by positivity
    have hε1 : (1 / ((N : ℝ) + 262144) : ℝ) < 1 / 2 := by
      rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
      linarith [Nat.cast_nonneg (α := ℝ) N]
    exact Eventually.of_forall fun ω ↦ by
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul_of_nonneg_right (abs_steinPhi'Eps_le hε0 hε1 (eval ω F)) (abs_nonneg _)
  · exact Eventually.of_forall fun ω ↦ (tendsto_steinPhi'Eps (eval ω F)).mul_const _

lemma Chaos3.gE_uTotP_zero
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (uTotP F) = 0 := by
  have hE := gaussE_isGaussianExpectation d
  have hou1 : ouL (1 : MvPolynomial (Fin d) ℝ) = -(C 0 * 1) := by
    rw [show (1 : MvPolynomial (Fin d) ℝ) = C 1 from rfl, ouL_C]; simp
  have h2 := ouL_eigen_orthog hE hF.ouL_u2P hou1 (by norm_num)
  have h4 := ouL_eigen_orthog hE hF.ouL_u4P hou1 (by norm_num)
  rw [mul_one] at h2 h4
  rw [uTotP_eq_add, map_add, h2, h4, add_zero]

lemma Chaos3.gE_h2_mul_uTotP {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    gaussE d ((F ^ 2 - 1) * uTotP F) = gaussE d (F ^ 4) - 3 := by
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
  have hst := hg.chaos3_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hcongr : (∫ ω, (3 * eval ω (tauP F) * (eval ω F ^ 2 - 1)
          - 3 * eval ω F * (eval ω F ^ 3 / 3 - eval ω F)) ∂(stdGaussian d))
      = gaussE d (C 6 * (F * F) - F ^ 4 - C 3 * 1 + (F ^ 2 - 1) * uTotP F) := by
    rw [gaussE_apply]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    have htau := eval_three_tauP_eq hF2 ω
    simp only [map_add, map_sub, map_mul, map_pow, map_one, eval_C]
    linear_combination (eval ω F ^ 2 - 1) * htau
  rw [hcongr] at hst
  have hexp : gaussE d (C 6 * (F * F) - F ^ 4 - C 3 * 1 + (F ^ 2 - 1) * uTotP F)
      = 6 * gaussE d (F * F) - gaussE d (F ^ 4) - 3 * gaussE d 1
        + gaussE d ((F ^ 2 - 1) * uTotP F) := by
    simp only [map_add, map_sub, C_mul_apply]
  have h1 : gaussE d 1 = 1 := (gaussE_isGaussianExpectation d).one
  rw [hexp, hF2, h1] at hst
  linarith

lemma Chaos3.gE_h4_mul_uTotP {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    gaussE d ((F ^ 4 - 6 * F ^ 2 + 3) * uTotP F)
      = (3 / 5) * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) := by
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
        · exact ⟨(h1.trans (by linarith)),
            ((abs_pow t 3).trans_le ((pow_le_one₀ (abs_nonneg t) h1).trans (by linarith))),
            ((abs_pow t 5).trans_le ((pow_le_one₀ (abs_nonneg t) h1).trans (by linarith)))⟩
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
  have hst := hg.chaos3_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hcongr : (∫ ω, (3 * eval ω (tauP F) * (eval ω F ^ 4 - 6 * eval ω F ^ 2 + 3)
          - 3 * eval ω F * (eval ω F ^ 5 / 5 - 2 * eval ω F ^ 3 + 3 * eval ω F)) ∂(stdGaussian d))
      = gaussE d (C (-3 / 5) * F ^ 6 + C 9 * F ^ 4 - C 27 * (F * F) + C 9 * 1
          + (F ^ 4 - 6 * F ^ 2 + 3) * uTotP F) := by
    rw [gaussE_apply]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    have htau := eval_three_tauP_eq hF2 ω
    simp only [map_add, map_sub, map_mul, map_pow, map_ofNat, map_one, eval_C]
    linear_combination (eval ω F ^ 4 - 6 * eval ω F ^ 2 + 3) * htau
  rw [hcongr] at hst
  have hexp : gaussE d (C (-3 / 5) * F ^ 6 + C 9 * F ^ 4 - C 27 * (F * F) + C 9 * 1
        + (F ^ 4 - 6 * F ^ 2 + 3) * uTotP F)
      = (-3 / 5) * gaussE d (F ^ 6) + 9 * gaussE d (F ^ 4) - 27 * gaussE d (F * F)
        + 9 * gaussE d 1 + gaussE d ((F ^ 4 - 6 * F ^ 2 + 3) * uTotP F) := by
    simp only [map_add, map_sub, C_mul_apply]
  have h1 : gaussE d 1 = 1 := (gaussE_isGaussianExpectation d).one
  rw [hexp, hF2, h1] at hst
  linarith

/-! ### Section 3: Two-step Ornstein–Uhlenbeck resolvent decomposition on `[ε, 1 - ε]` -/

private def clampEps (ε z : ℝ) : ℝ := max ε (min (1 - ε) z)

private lemma clampEps_mem {ε : ℝ} (hab : ε ≤ 1 - ε) (z : ℝ) :
    clampEps ε z ∈ Set.Icc ε (1 - ε) :=
  ⟨le_max_left _ _, max_le hab (min_le_left _ _)⟩

private lemma clampEps_eq {ε z : ℝ} (hz : z ∈ Set.Icc ε (1 - ε)) : clampEps ε z = z := by
  unfold clampEps; rw [min_eq_right hz.2, max_eq_right hz.1]

private lemma clampEps_pos {ε : ℝ} (hε0 : 0 < ε) (z : ℝ) : 0 < clampEps ε z :=
  lt_of_lt_of_le hε0 (le_max_left _ _)

private lemma one_sub_clampEps_pow6_pos {ε : ℝ} (hε0 : 0 < ε) (hab : ε ≤ 1 - ε) (z : ℝ) :
    0 < 1 - (clampEps ε z) ^ 6 :=
  sub_pos.2 (pow_lt_one₀ (clampEps_pos hε0 z).le
    (by linarith [(clampEps_mem hab z).2]) (by decide))

private lemma continuous_clampEps (ε : ℝ) : Continuous (clampEps ε) := by
  unfold clampEps; fun_prop

private lemma one_sub_z6_ge_eps {ε z : ℝ} (hε0 : 0 < ε) (hz : z ∈ Set.Icc ε (1 - ε)) :
    ε ≤ 1 - z ^ 6 := by
  have hz0 : 0 ≤ z := hε0.le.trans hz.1
  have hfac : 1 - z ^ 6 = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) := by ring
  have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by
    have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by positivity
    linarith
  rw [hfac]
  exact (by linarith [hz.2] : ε ≤ 1 - z).trans (le_mul_of_one_le_right (by linarith [hz.2]) hsum)

private lemma poly_growth_four_six (y : ℝ) :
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

private lemma continuous_mehlerE_comp {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ mehlerE (θ a) (y a) := by
  unfold mehlerE
  have h1 : Continuous fun a ↦ 1 - θ a := continuous_const.sub hθ
  exact (Continuous.div continuous_const (Continuous.sqrt h1) fun a ↦
    (Real.sqrt_pos.2 (hθ1 a)).ne').mul
    (Real.continuous_exp.comp (Continuous.div (hθ.mul (hy.pow 2)).neg (continuous_const.mul h1)
      fun a ↦ mul_ne_zero two_ne_zero (hθ1 a).ne'))

private lemma continuous_psiTheta_comp {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ psiTheta (θ a) (y a) := by
  unfold psiTheta
  exact (((continuous_mehlerE_comp hθ hy hθ1).sub continuous_const).add
    ((hθ.div_const 2).mul ((hy.pow 2).sub continuous_const))).sub
    (((hθ.pow 2).div_const 8).mul
      (((hy.pow 4).sub (continuous_const.mul (hy.pow 2))).add continuous_const))

private lemma continuous_psiTheta'_comp {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
    (hθ : Continuous θ) (hy : Continuous y) (hθ1 : ∀ a, 0 < 1 - θ a) :
    Continuous fun a ↦ psiTheta' (θ a) (y a) := by
  unfold psiTheta'
  have hq : Continuous fun a ↦ θ a * y a / (1 - θ a) :=
    Continuous.div (hθ.mul hy) (continuous_const.sub hθ) fun a ↦ (hθ1 a).ne'
  exact ((hq.neg.mul (continuous_mehlerE_comp hθ hy hθ1)).add (hθ.mul hy)).sub
    (((hθ.pow 2).div_const 2).mul ((hy.pow 3).sub (continuous_const.mul hy)))

private lemma continuous_chiTheta_comp {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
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

private lemma continuous_chiTheta'_comp {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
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

private lemma continuous_chiTheta''_comp {α : Type*} [TopologicalSpace α] {θ y : α → ℝ}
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

private lemma continuous_multM_comp {α : Type*} [TopologicalSpace α] (k : ℕ) {ζ : α → ℝ}
    (hζ : Continuous ζ) (hζ0 : ∀ a, 0 < ζ a) :
    Continuous fun a ↦ multM k (ζ a) := by
  unfold multM
  exact continuous_const.mul ((Continuous.div continuous_const (hζ.pow (k + 6)) fun a ↦
    pow_ne_zero _ (hζ0 a).ne').sub continuous_const)

private lemma continuous_multQ_comp {α : Type*} [TopologicalSpace α] (k l : ℕ) {ζ : α → ℝ}
    (hζ : Continuous ζ) (hζ0 : ∀ a, 0 < ζ a) :
    Continuous fun a ↦ multQ k l (ζ a) := by
  unfold multQ multW
  exact ((hζ.pow 6).neg).mul (continuous_const.mul
    ((((Continuous.div continuous_const (hζ.pow (l + 12)) fun a ↦
        pow_ne_zero _ (hζ0 a).ne').sub continuous_const).div_const _).sub
      (((Continuous.div continuous_const (hζ.pow (k + 6)) fun a ↦
        pow_ne_zero _ (hζ0 a).ne').sub continuous_const).div_const _)))

private lemma continuous_bdryStep1_comp {α : Type*} [TopologicalSpace α] (k : ℕ) {ε : ℝ}
    (hε0 : 0 < ε) (hab : ε ≤ 1 - ε) {y : α → ℝ} (hy : Continuous y) :
    Continuous fun a ↦ bdryStep1 k ε (y a) := by
  unfold bdryStep1
  have h1 : 0 < 1 - (1 - ε) ^ 6 := sub_pos.2 (pow_lt_one₀ (by linarith) (by linarith) (by decide))
  have h0 : 0 < 1 - ε ^ 6 := sub_pos.2 (pow_lt_one₀ hε0.le (by linarith) (by decide))
  exact (continuous_const.mul (continuous_psiTheta_comp continuous_const hy fun _ ↦ h1)).sub
    (continuous_const.mul (continuous_psiTheta_comp continuous_const hy fun _ ↦ h0))

private lemma continuous_bdryStep2_comp {α : Type*} [TopologicalSpace α] (k l : ℕ) {ε : ℝ}
    (hε0 : 0 < ε) (hab : ε ≤ 1 - ε) {y : α → ℝ} (hy : Continuous y) :
    Continuous fun a ↦ bdryStep2 k l ε (y a) := by
  unfold bdryStep2
  have h1 : 0 < 1 - (1 - ε) ^ 6 := sub_pos.2 (pow_lt_one₀ (by linarith) (by linarith) (by decide))
  have h0 : 0 < 1 - ε ^ 6 := sub_pos.2 (pow_lt_one₀ hε0.le (by linarith) (by decide))
  exact (continuous_const.mul (continuous_chiTheta_comp continuous_const hy fun _ ↦ h1)).sub
    (continuous_const.mul (continuous_chiTheta_comp continuous_const hy fun _ ↦ h0))

/-- Step-1 `[ε, 1 - ε]` ODE + Stein reduction for `k ∈ {2, 4}`. -/
private lemma step1_psi_decomp {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    {k : ℕ} (hk : k = 2 ∨ k = 4) {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    let uk := if k = 2 then u2P F else u4P F
    ∫ z in ε..(1 - ε), 6 * z ^ 5 * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω uk ∂(stdGaussian d))
      = (∫ ω, bdryStep1 k ε (eval ω F) * eval ω uk ∂(stdGaussian d))
        + (1 / 3) * ∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
            * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (uTotP F * uk) ∂(stdGaussian d)) := by
  intro uk
  have hab : ε ≤ 1 - ε := by linarith
  have hou_uk : ouL uk = -(C (k : ℝ) * uk) := by
    dsimp only [uk]; rcases hk with rfl | rfl
    · simpa using hF.ouL_u2P
    · simpa using hF.ouL_u4P
  have hmultM_le : ∀ z ∈ Set.Icc ε (1 - ε), |6 * z ^ 5 * multM k z| ≤ 6 / ε ^ (k + 6) :=
      fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z ≤ 1 := by linarith [hz.2]
    unfold multM
    rw [abs_mul, abs_of_pos (by positivity : 0 < 6 * z ^ 5), abs_mul, abs_neg,
      abs_of_pos (by positivity : (0 : ℝ) < 3 / ((k : ℝ) + 6))]
    have hz5 : 6 * z ^ 5 ≤ 6 := by linarith [pow_le_one₀ hz0.le hz1 (n := 5)]
    have hfac : 3 / ((k : ℝ) + 6) ≤ 1 := by rcases hk with rfl | rfl <;> norm_num
    have hsub_nn : 0 ≤ 1 / z ^ (k + 6) - 1 :=
      sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1))
    rw [abs_of_nonneg hsub_nn]
    have hinv : 1 / z ^ (k + 6) - 1 ≤ 1 / ε ^ (k + 6) := by
      linarith [one_div_le_one_div_of_le (pow_pos hε0 _) (pow_le_pow_left₀ hε0.le hz.1 (k + 6))]
    calc (6 * z ^ 5) * ((3 / ((k : ℝ) + 6)) * (1 / z ^ (k + 6) - 1))
        ≤ 6 * (1 * (1 / ε ^ (k + 6))) :=
          mul_le_mul hz5 (mul_le_mul hfac hinv hsub_nn zero_le_one) (by positivity) (by norm_num)
      _ = 6 / ε ^ (k + 6) := by ring
  let H1 (ω : Fin d → ℝ) (z : ℝ) : ℝ := 6 * z ^ 5 * psiTheta (z ^ 6) (eval ω F) * eval ω uk
  let H2 (ω : Fin d → ℝ) (z : ℝ) : ℝ := 6 * z ^ 5 * multM k z
    * (z ^ 6 * chiTheta (z ^ 6) (eval ω F) - eval ω F * psiTheta' (z ^ 6) (eval ω F)
        + ((k : ℝ) / 3) * psiTheta (z ^ 6) (eval ω F)) * eval ω uk
  have hH1_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ H1 p.1 (clampEps ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps ε p.2 :=
      (continuous_clampEps ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    exact (((continuous_const.mul (hζ.pow 5)).mul
      (continuous_psiTheta_comp (hζ.pow 6) hy fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2)).mul
      ((continuous_eval uk).comp continuous_fst))
  have hH2_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ H2 p.1 (clampEps ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps ε p.2 :=
      (continuous_clampEps ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    have h1 : ∀ p : (Fin d → ℝ) × ℝ, 0 < 1 - (clampEps ε p.2) ^ 6 :=
      fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2
    exact ((((continuous_const.mul (hζ.pow 5)).mul
      (continuous_multM_comp k hζ fun p ↦ clampEps_pos hε0 p.2)).mul
      ((((hζ.pow 6).mul (continuous_chiTheta_comp (hζ.pow 6) hy h1)).sub
        (hy.mul (continuous_psiTheta'_comp (hζ.pow 6) hy h1))).add
        (continuous_const.mul (continuous_psiTheta_comp (hζ.pow 6) hy h1)))).mul
      ((continuous_eval uk).comp continuous_fst))
  have hH1_bnd : ∀ (ω : Fin d → ℝ), ∀ z ∈ Set.Icc ε (1 - ε),
      |H1 ω z| ≤ (120 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)) := fun ω z hz ↦ by
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hp := (polyBoundC1_psiTheta (pow_nonneg hz0 6)
      (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hp
    have hs5 : 20 / √(1 - z ^ 6) ^ 5 ≤ 20 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z6_ge_eps hε0 hz)) 5)
    have hz5 : |6 * z ^ 5| ≤ 6 := by
      rw [abs_of_nonneg (by positivity)]; linarith [pow_le_one₀ hz0 hz1.le (n := 5)]
    have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    dsimp only [H1]; rw [abs_mul, abs_mul]
    have h1 := mul_le_mul hz5 (hp.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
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
      (C₀ := 1080 / (ε ^ (k + 6) * √ε ^ 5)) hH2_clamp_c fun ω z hz ↦ ?_
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hb_p := (polyBoundC1_psiTheta (pow_nonneg hz0 6) hz6_lt1).bound (eval ω F)
    have hb_p' := (polyBoundC1_psiTheta' (pow_nonneg hz0 6) hz6_lt1).bound (eval ω F)
    have hb_c := (polyBoundC1_psiTheta' (pow_nonneg hz0 6) hz6_lt1).bound' (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_p hb_p' hb_c
    have hs5 : 20 / √(1 - z ^ 6) ^ 5 ≤ 20 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z6_ge_eps hε0 hz)) 5)
    set y := eval ω F
    obtain ⟨hy4_6, hy1_4⟩ := poly_growth_four_six y
    have hy4_nn : 0 ≤ y ^ 4 := Even.pow_nonneg (by decide) y
    have hy6_nn : 0 ≤ y ^ 6 := Even.pow_nonneg (by decide) y
    have hk3 : (k : ℝ) / 3 ≤ 2 := by rcases hk with rfl | rfl <;> norm_num
    have hsum_mid : |z ^ 6 * chiTheta (z ^ 6) y - y * psiTheta' (z ^ 6) y
        + ((k : ℝ) / 3) * psiTheta (z ^ 6) y| ≤ (180 / √ε ^ 5) * (1 + y ^ 6) := by
      have ht1 : |z ^ 6 * chiTheta (z ^ 6) y| ≤ (40 / √ε ^ 5) * (1 + y ^ 6) :=
        (hb_c.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity))).trans_eq (by ring)
      have ht2 : |y * psiTheta' (z ^ 6) y| ≤ (60 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, mul_comm |y|]
        calc |psiTheta' (z ^ 6) y| * |y|
            ≤ ((20 / √(1 - z ^ 6) ^ 5) * (1 + y ^ 4)) * |y| :=
              mul_le_mul_of_nonneg_right hb_p' (abs_nonneg y)
          _ = (20 / √(1 - z ^ 6) ^ 5) * (|y| * (1 + y ^ 4)) := by ring
          _ ≤ (20 / √ε ^ 5) * (3 * (1 + y ^ 6)) :=
              mul_le_mul hs5 hy1_4 (by positivity) (by positivity)
          _ = (60 / √ε ^ 5) * (1 + y ^ 6) := by ring
      have ht3 : |((k : ℝ) / 3) * psiTheta (z ^ 6) y| ≤ (80 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, abs_of_nonneg (by positivity)]
        exact (mul_le_mul hk3 (hb_p.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity)))
          (abs_nonneg _) (by norm_num)).trans_eq (by ring)
      have hsA := abs_add_le (z ^ 6 * chiTheta (z ^ 6) y - y * psiTheta' (z ^ 6) y)
        (((k : ℝ) / 3) * psiTheta (z ^ 6) y)
      have hsB := abs_sub_le (z ^ 6 * chiTheta (z ^ 6) y) 0 (y * psiTheta' (z ^ 6) y)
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
      bdryStep1 k ε (eval ω F) * eval ω uk = (∫ z in ε..(1 - ε), H1 ω z)
        - ∫ z in ε..(1 - ε), H2 ω z := fun ω ↦ by
    have hcont1 : ContinuousOn (H1 ω) (Set.Icc ε (1 - ε)) :=
      (hH1_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps_eq hz]
    have hcont2 : ContinuousOn (H2 ω) (Set.Icc ε (1 - ε)) :=
      (hH2_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps_eq hz]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
      (f := fun z : ℝ ↦ 2 * z ^ 6 * multM k z * psiTheta (z ^ 6) (eval ω F) * eval ω uk)
      (f' := fun z : ℝ ↦ H1 ω z - H2 ω z)
      (fun z hz ↦ by
        rw [Set.uIcc_of_le hab] at hz
        exact ((hasDerivAt_multM_psi k (lt_of_lt_of_le hε0 hz.1)
          (by linarith [hz.2]) (eval ω F)).mul_const (eval ω uk)).congr_deriv
          (by dsimp only [H1, H2]; ring))
      ((hcont1.intervalIntegrable_of_Icc hab).sub (hcont2.intervalIntegrable_of_Icc hab))
    rw [intervalIntegral.integral_sub (hcont1.intervalIntegrable_of_Icc hab)
      (hcont2.intervalIntegrable_of_Icc hab)] at hftc
    unfold bdryStep1
    linarith
  have hi_bdry : Integrable (fun ω ↦ bdryStep1 k ε (eval ω F) * eval ω uk) (stdGaussian d) := by
    refine integrable_of_abs_le_eval
      (((continuous_bdryStep1_comp k hε0 hab (continuous_eval F)).mul
        (continuous_eval uk)).aestronglyMeasurable)
      (C (5200 * √ε) * (1 + F ^ 6) * (1 + uk ^ 2)) fun ω ↦ ?_
    have hb := abs_bdryStep1_le hk hε0 (by linarith) (eval ω F)
    have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
    have hy6_nn : 0 ≤ eval ω F ^ 6 := Even.pow_nonneg (by decide) _
    rw [abs_mul]
    have hm := mul_le_mul hb huk_b (abs_nonneg _) (by positivity)
    refine hm.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow, eval_C]
  have hi_H1 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), H1 ω z) (stdGaussian d) := by
    refine integrable_of_abs_le_eval ?_
      (C (120 / √ε ^ 5) * ((1 + F ^ 4) * (1 + uk ^ 2))) fun ω ↦ ?_
    · have hcongr_c : (fun ω : Fin d → ℝ ↦ ∫ z in ε..(1 - ε), H1 ω z)
          = fun ω ↦ ∫ z in ε..(1 - ε), H1 ω (clampEps ε z) := by
        ext ω; refine intervalIntegral.integral_congr fun z hz ↦ ?_
        rw [Set.uIcc_of_le hab] at hz; rw [clampEps_eq hz]
      rw [hcongr_c]
      exact (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        (f := fun (ω : Fin d → ℝ) (z : ℝ) ↦ H1 ω (clampEps ε z))
        hH1_clamp_c ε (1 - ε)).aestronglyMeasurable
    · have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const (a := ε) (b := 1 - ε)
        (f := H1 ω) (C := (120 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2))) fun z hz ↦ by
          rw [Set.uIoc_of_le hab] at hz
          rw [Real.norm_eq_abs]
          exact hH1_bnd ω z ⟨hz.1.le, hz.2⟩
      rw [Real.norm_eq_abs] at hnorm
      have hlen : |(1 - ε) - ε| ≤ 1 := by rw [abs_of_nonneg (by linarith)]; linarith
      have hpos_C : 0 ≤ (120 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)) := by
        simp only [map_mul, map_add, map_one, map_pow]
        have : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
        positivity
      calc |∫ z in ε..(1 - ε), H1 ω z|
          ≤ (120 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2)) :=
            hnorm.trans (mul_le_of_le_one_right hpos_C hlen)
        _ = eval ω (C (120 / √ε ^ 5) * ((1 + F ^ 4) * (1 + uk ^ 2))) := by
            simp only [map_mul, eval_C]
  have hi_H2 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), H2 ω z) (stdGaussian d) := by
    have hEq : (fun ω ↦ ∫ z in ε..(1 - ε), H2 ω z)
        = fun ω ↦ (∫ z in ε..(1 - ε), H1 ω z) - bdryStep1 k ε (eval ω F) * eval ω uk :=
      funext fun ω ↦ by linarith [hftc_ω ω]
    rw [hEq]; exact hi_H1.sub hi_bdry
  have hint_eq : (∫ ω, bdryStep1 k ε (eval ω F) * eval ω uk ∂(stdGaussian d))
      = (∫ ω, (∫ z in ε..(1 - ε), H1 ω z) ∂(stdGaussian d))
        - ∫ ω, (∫ z in ε..(1 - ε), H2 ω z) ∂(stdGaussian d) := by
    rw [← integral_sub hi_H1 hi_H2]
    exact integral_congr_ae (Eventually.of_forall hftc_ω)
  rw [hswap1, hswap2] at hint_eq
  have hH1_congr : (∫ z in ε..(1 - ε), (∫ ω, H1 ω z ∂(stdGaussian d)))
      = ∫ z in ε..(1 - ε), 6 * z ^ 5
          * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω uk ∂(stdGaussian d)) := by
    refine intervalIntegral.integral_congr fun z _ ↦ ?_
    dsimp only [H1]
    simp_rw [mul_assoc (6 * z ^ 5)]
    exact integral_const_mul (6 * z ^ 5) _
  have hH2_congr : (∫ z in ε..(1 - ε), (∫ ω, H2 ω z ∂(stdGaussian d)))
      = (1 / 3) * ∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
          * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (uTotP F * uk) ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hst := chaos3_two_step_stein hF hF2 hou_uk
      (polyBoundC1_psiTheta (pow_nonneg hz0 6) hz6_lt1)
      (polyBoundC1_psiTheta' (pow_nonneg hz0 6) hz6_lt1)
    dsimp only [H2]
    have hpull1 : (∫ ω, 6 * z ^ 5 * multM k z
          * (z ^ 6 * chiTheta (z ^ 6) (eval ω F) - eval ω F * psiTheta' (z ^ 6) (eval ω F)
            + ((k : ℝ) / 3) * psiTheta (z ^ 6) (eval ω F)) * eval ω uk ∂(stdGaussian d))
        = (6 * z ^ 5 * multM k z) * ∫ ω,
            (z ^ 6 * chiTheta (z ^ 6) (eval ω F) - eval ω F * psiTheta' (z ^ 6) (eval ω F)
              + ((k : ℝ) / 3) * psiTheta (z ^ 6) (eval ω F)) * eval ω uk ∂(stdGaussian d) := by
      simp_rw [mul_assoc (6 * z ^ 5 * multM k z)]
      exact integral_const_mul _ _
    have hpull2 : (∫ ω, z ^ 6 * chiTheta (z ^ 6) (eval ω F) * eval ω (uTotP F) * eval ω uk
          ∂(stdGaussian d))
        = z ^ 6 * ∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (uTotP F * uk) ∂(stdGaussian d) := by
      rw [← integral_const_mul]
      exact integral_congr_ae (Eventually.of_forall fun ω ↦ by simp only [map_mul]; ring)
    rw [hpull1, hst, hpull2]
    ring
  rw [hH1_congr, hH2_congr] at hint_eq
  linarith

/-- Step-2 `[ε, 1 - ε]` ODE + Stein reduction for `(k, ℓ)` and any polynomial `W` with
`ouL W = -ℓ W`. -/
private lemma step2_chi_decomp {d : ℕ} {F W : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    (houW : ouL W = -(C (l : ℝ) * W))
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    (cGauss / 18) * (∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
        * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω W ∂(stdGaussian d)))
      = (cGauss / 18) * (∫ ω, bdryStep2 k l ε (eval ω F) * eval ω W ∂(stdGaussian d))
        - (1 / 27) * ∫ ω, kernelJ k l ε (eval ω F) * eval ω (uTotP F * W) ∂(stdGaussian d) := by
  have hab : ε ≤ 1 - ε := by linarith
  have hmultM_le : ∀ z ∈ Set.Icc ε (1 - ε), |6 * z ^ 5 * (-z ^ 6 * multM k z)|
      ≤ 6 / ε ^ (k + 6) := fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z ≤ 1 := by linarith [hz.2]
    unfold multM
    rw [abs_mul, abs_of_pos (by positivity : 0 < 6 * z ^ 5), abs_mul, abs_neg,
      abs_of_pos (pow_pos hz0 6), abs_mul, abs_neg,
      abs_of_pos (by positivity : (0 : ℝ) < 3 / ((k : ℝ) + 6))]
    have hz5 : 6 * z ^ 5 ≤ 6 := by linarith [pow_le_one₀ hz0.le hz1 (n := 5)]
    have hz6 : z ^ 6 ≤ 1 := pow_le_one₀ hz0.le hz1
    have hfac : 3 / ((k : ℝ) + 6) ≤ 1 := by rcases hk with rfl | rfl <;> norm_num
    have hsub_nn : 0 ≤ 1 / z ^ (k + 6) - 1 :=
      sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1))
    rw [abs_of_nonneg hsub_nn]
    have hinv : 1 / z ^ (k + 6) - 1 ≤ 1 / ε ^ (k + 6) := by
      linarith [one_div_le_one_div_of_le (pow_pos hε0 _) (pow_le_pow_left₀ hε0.le hz.1 (k + 6))]
    calc 6 * z ^ 5 * (z ^ 6 * (3 / ((k : ℝ) + 6) * (1 / z ^ (k + 6) - 1)))
        ≤ 6 * (1 * (1 * (1 / ε ^ (k + 6)))) :=
          mul_le_mul hz5 (mul_le_mul hz6 (mul_le_mul hfac hinv hsub_nn zero_le_one)
            (by positivity) zero_le_one) (by positivity) (by norm_num)
      _ = 6 / ε ^ (k + 6) := by ring
  have hmultQ_le : ∀ z ∈ Set.Icc ε (1 - ε), |6 * z ^ 5 * multQ k l z| ≤ 54 / ε ^ (l + 12) :=
      fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z ≤ 1 := by linarith [hz.2]
    have hkl : (2 : ℝ) ≤ (l : ℝ) + 6 - (k : ℝ) := by
      rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
    unfold multQ multW
    rw [abs_mul, abs_of_pos (by positivity : 0 < 6 * z ^ 5), abs_mul, abs_neg,
      abs_of_pos (pow_pos hz0 6), abs_mul,
      abs_of_pos (div_pos (by norm_num : (0 : ℝ) < 9) (by linarith))]
    have hz5 : 6 * z ^ 5 ≤ 6 := by linarith [pow_le_one₀ hz0.le hz1 (n := 5)]
    have hz6 : z ^ 6 ≤ 1 := pow_le_one₀ hz0.le hz1
    have h9 : 9 / ((l : ℝ) + 6 - (k : ℝ)) ≤ 9 / 2 := by
      rw [div_le_div_iff₀ (by linarith) (by norm_num)]; linarith
    have hs1 : 0 ≤ (1 / z ^ (l + 12) - 1) / ((l : ℝ) + 12) :=
      div_nonneg (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1)))
        (by positivity)
    have hs2 : 0 ≤ (1 / z ^ (k + 6) - 1) / ((k : ℝ) + 6) :=
      div_nonneg (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1)))
        (by positivity)
    have hb1 : (1 / z ^ (l + 12) - 1) / ((l : ℝ) + 12) ≤ 1 / ε ^ (l + 12) := by
      have h1 : 1 / z ^ (l + 12) - 1 ≤ 1 / ε ^ (l + 12) := by
        linarith [one_div_le_one_div_of_le (pow_pos hε0 _) (pow_le_pow_left₀ hε0.le hz.1 (l + 12))]
      exact (div_le_self (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _)
        (pow_le_one₀ hz0.le hz1))) (by linarith [Nat.cast_nonneg (α := ℝ) l])).trans h1
    have hb2 : (1 / z ^ (k + 6) - 1) / ((k : ℝ) + 6) ≤ 1 / ε ^ (l + 12) := by
      have hk_le : k + 6 ≤ l + 12 := by omega
      have h1 : 1 / z ^ (k + 6) ≤ 1 / ε ^ (l + 12) :=
        one_div_le_one_div_of_le (pow_pos hε0 _)
          ((pow_le_pow_of_le_one hε0.le (by linarith) hk_le).trans
            (pow_le_pow_left₀ hε0.le hz.1 _))
      have h2 : (1 / z ^ (k + 6) - 1) / ((k : ℝ) + 6) ≤ 1 / z ^ (k + 6) - 1 :=
        div_le_self (sub_nonneg.2 (one_le_one_div (pow_pos hz0 _) (pow_le_one₀ hz0.le hz1)))
          (by linarith [Nat.cast_nonneg (α := ℝ) k])
      linarith
    have hdiff : |(1 / z ^ (l + 12) - 1) / ((l : ℝ) + 12)
        - (1 / z ^ (k + 6) - 1) / ((k : ℝ) + 6)| ≤ 2 / ε ^ (l + 12) := by
      have hM_nn : 0 ≤ 1 / ε ^ (l + 12) := by positivity
      have h2M : 2 / ε ^ (l + 12) = 2 * (1 / ε ^ (l + 12)) := by ring
      rw [abs_le, h2M]; constructor <;> linarith
    calc 6 * z ^ 5 * (z ^ 6 * (9 / ((l : ℝ) + 6 - (k : ℝ))
            * |(1 / z ^ (l + 12) - 1) / ((l : ℝ) + 12)
              - (1 / z ^ (k + 6) - 1) / ((k : ℝ) + 6)|))
        ≤ 6 * (1 * ((9 / 2) * (2 / ε ^ (l + 12)))) :=
          mul_le_mul hz5 (mul_le_mul hz6 (mul_le_mul h9 hdiff (abs_nonneg _) (by norm_num))
            (by positivity) zero_le_one) (by positivity) (by norm_num)
      _ = 54 / ε ^ (l + 12) := by ring
  let G1 (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
    6 * z ^ 5 * (-z ^ 6 * multM k z) * chiTheta (z ^ 6) (eval ω F) * eval ω W
  let G2 (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
    6 * z ^ 5 * multQ k l z
      * (chiTheta'' (z ^ 6) (eval ω F) - eval ω F * chiTheta' (z ^ 6) (eval ω F)
          + ((l : ℝ) / 3) * chiTheta (z ^ 6) (eval ω F)) * eval ω W
  let G3 (ω : Fin d → ℝ) (z : ℝ) : ℝ :=
    6 * z ^ 5 * multQ k l z * chiTheta'' (z ^ 6) (eval ω F) * eval ω (uTotP F * W)
  have hG1_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ G1 p.1 (clampEps ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps ε p.2 :=
      (continuous_clampEps ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    exact ((((continuous_const.mul (hζ.pow 5)).mul
      (((hζ.pow 6).neg).mul (continuous_multM_comp k hζ fun p ↦ clampEps_pos hε0 p.2))).mul
      (continuous_chiTheta_comp (hζ.pow 6) hy fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2)).mul
      ((continuous_eval W).comp continuous_fst))
  have hG2_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ G2 p.1 (clampEps ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps ε p.2 :=
      (continuous_clampEps ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    have h1 : ∀ p : (Fin d → ℝ) × ℝ, 0 < 1 - (clampEps ε p.2) ^ 6 :=
      fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2
    exact ((((continuous_const.mul (hζ.pow 5)).mul
      (continuous_multQ_comp k l hζ fun p ↦ clampEps_pos hε0 p.2)).mul
      (((continuous_chiTheta''_comp (hζ.pow 6) hy h1).sub
        (hy.mul (continuous_chiTheta'_comp (hζ.pow 6) hy h1))).add
        (continuous_const.mul (continuous_chiTheta_comp (hζ.pow 6) hy h1)))).mul
      ((continuous_eval W).comp continuous_fst))
  have hG3_clamp_c : Continuous fun p : (Fin d → ℝ) × ℝ ↦ G3 p.1 (clampEps ε p.2) := by
    have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps ε p.2 :=
      (continuous_clampEps ε).comp continuous_snd
    have hy : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 F :=
      (continuous_eval F).comp continuous_fst
    exact ((((continuous_const.mul (hζ.pow 5)).mul
      (continuous_multQ_comp k l hζ fun p ↦ clampEps_pos hε0 p.2)).mul
      (continuous_chiTheta''_comp (hζ.pow 6) hy fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2)).mul
      ((continuous_eval (uTotP F * W)).comp continuous_fst))
  have hG1_bnd : ∀ (ω : Fin d → ℝ), ∀ z ∈ Set.Icc ε (1 - ε),
      |G1 ω z| ≤ (180 / (ε ^ (k + 6) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)) :=
      fun ω z hz ↦ by
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hb_c := (polyBoundC1_chiTheta (pow_nonneg hz0 6)
      (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_c
    have hs5 : 30 / √(1 - z ^ 6) ^ 5 ≤ 30 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z6_ge_eps hε0 hz)) 5)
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
      (C₀ := 17820 / (ε ^ (l + 12) * √ε ^ 5)) hG2_clamp_c fun ω z hz ↦ ?_
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hb_0 := (polyBoundC1_chiTheta (pow_nonneg hz0 6) hz6_lt1).bound (eval ω F)
    have hb_1 := (polyBoundC1_chiTheta' (pow_nonneg hz0 6) hz6_lt1).bound (eval ω F)
    have hb_2 := (polyBoundC1_chiTheta' (pow_nonneg hz0 6) hz6_lt1).bound' (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_0 hb_1 hb_2
    have hs5 : 30 / √(1 - z ^ 6) ^ 5 ≤ 30 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z6_ge_eps hε0 hz)) 5)
    set y := eval ω F
    obtain ⟨hy4_6, hy1_4⟩ := poly_growth_four_six y
    have hy4_nn : 0 ≤ y ^ 4 := Even.pow_nonneg (by decide) y
    have hy6_nn : 0 ≤ y ^ 6 := Even.pow_nonneg (by decide) y
    have hl3 : (l : ℝ) / 3 ≤ 3 := by rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
    have hsum_mid : |chiTheta'' (z ^ 6) y - y * chiTheta' (z ^ 6) y
        + ((l : ℝ) / 3) * chiTheta (z ^ 6) y| ≤ (330 / √ε ^ 5) * (1 + y ^ 6) := by
      have ht1 : |chiTheta'' (z ^ 6) y| ≤ (60 / √ε ^ 5) * (1 + y ^ 6) :=
        (hb_2.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity))).trans_eq (by ring)
      have ht2 : |y * chiTheta' (z ^ 6) y| ≤ (90 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, mul_comm |y|]
        calc |chiTheta' (z ^ 6) y| * |y|
            ≤ ((30 / √(1 - z ^ 6) ^ 5) * (1 + y ^ 4)) * |y| :=
              mul_le_mul_of_nonneg_right hb_1 (abs_nonneg y)
          _ = (30 / √(1 - z ^ 6) ^ 5) * (|y| * (1 + y ^ 4)) := by ring
          _ ≤ (30 / √ε ^ 5) * (3 * (1 + y ^ 6)) :=
              mul_le_mul hs5 hy1_4 (by positivity) (by positivity)
          _ = (90 / √ε ^ 5) * (1 + y ^ 6) := by ring
      have ht3 : |((l : ℝ) / 3) * chiTheta (z ^ 6) y| ≤ (180 / √ε ^ 5) * (1 + y ^ 6) := by
        rw [abs_mul, abs_of_nonneg (by positivity)]
        exact (mul_le_mul hl3 (hb_0.trans (mul_le_mul hs5 hy4_6 (by positivity) (by positivity)))
          (abs_nonneg _) (by norm_num)).trans_eq (by ring)
      have hsA := abs_add_le (chiTheta'' (z ^ 6) y - y * chiTheta' (z ^ 6) y)
        (((l : ℝ) / 3) * chiTheta (z ^ 6) y)
      have hsB := abs_sub_le (chiTheta'' (z ^ 6) y) 0 (y * chiTheta' (z ^ 6) y)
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
    refine integral_stdGaussian_intervalIntegral_swap hab ((1 + F ^ 4) * (1 + (uTotP F * W) ^ 2))
      (C₀ := 1620 / (ε ^ (l + 12) * √ε ^ 5)) hG3_clamp_c fun ω z hz ↦ ?_
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hb_2 := (polyBoundC1_chiTheta' (pow_nonneg hz0 6)
      (pow_lt_one₀ hz0 hz1 (by decide))).bound' (eval ω F)
    rw [show (2 * 2 : ℕ) = 4 from rfl] at hb_2
    have hs5 : 30 / √(1 - z ^ 6) ^ 5 ≤ 30 / √ε ^ 5 :=
      div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
        (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (one_sub_z6_ge_eps hε0 hz)) 5)
    have hq_b := hmultQ_le z hz
    have hUW_b : |eval ω (uTotP F * W)| ≤ 1 + eval ω (uTotP F * W) ^ 2 := by
      rw [abs_le]; constructor <;>
        nlinarith [sq_nonneg (eval ω (uTotP F * W) - 1), sq_nonneg (eval ω (uTotP F * W) + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    dsimp only [G3]; rw [abs_mul, abs_mul]
    have h12 := mul_le_mul hq_b (hb_2.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
      (abs_nonneg _) (by positivity)
    have h123 := mul_le_mul h12 hUW_b (by positivity) (by positivity)
    refine h123.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow] at h123 ⊢; ring
  have hftc_ω : ∀ ω : Fin d → ℝ,
      bdryStep2 k l ε (eval ω F) * eval ω W = (∫ z in ε..(1 - ε), G1 ω z)
        - ∫ z in ε..(1 - ε), G2 ω z := fun ω ↦ by
    have hcont1 : ContinuousOn (G1 ω) (Set.Icc ε (1 - ε)) :=
      (hG1_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps_eq hz]
    have hcont2 : ContinuousOn (G2 ω) (Set.Icc ε (1 - ε)) :=
      (hG2_clamp_c.comp (Continuous.prodMk_right ω)).continuousOn.congr fun z hz ↦ by
        dsimp only [Function.comp_def]; rw [clampEps_eq hz]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
      (f := fun z : ℝ ↦ 2 * z ^ 6 * multQ k l z * chiTheta (z ^ 6) (eval ω F) * eval ω W)
      (f' := fun z : ℝ ↦ G1 ω z - G2 ω z)
      (fun z hz ↦ by
        rw [Set.uIcc_of_le hab] at hz
        exact ((hasDerivAt_multQ_chi hk hl (lt_of_lt_of_le hε0 hz.1)
          (by linarith [hz.2]) (eval ω F)).mul_const (eval ω W)).congr_deriv
          (by dsimp only [G1, G2]; ring))
      ((hcont1.intervalIntegrable_of_Icc hab).sub (hcont2.intervalIntegrable_of_Icc hab))
    rw [intervalIntegral.integral_sub (hcont1.intervalIntegrable_of_Icc hab)
      (hcont2.intervalIntegrable_of_Icc hab)] at hftc
    unfold bdryStep2
    linarith
  have hi_bdry : Integrable (fun ω ↦ bdryStep2 k l ε (eval ω F) * eval ω W) (stdGaussian d) := by
    refine integrable_of_abs_le_eval
      (((continuous_bdryStep2_comp k l hε0 hab (continuous_eval F)).mul
        (continuous_eval W)).aestronglyMeasurable)
      (C (4000000 * √ε) * (1 + F ^ 4) * (1 + W ^ 2)) fun ω ↦ ?_
    have hb := abs_bdryStep2_le hk hl hε0 (by linarith) (eval ω F)
    have hW_b : |eval ω W| ≤ 1 + eval ω W ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω W - 1), sq_nonneg (eval ω W + 1)]
    have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
    rw [abs_mul]
    have hm := mul_le_mul hb hW_b (abs_nonneg _) (by positivity)
    refine hm.trans (le_of_eq ?_)
    simp only [map_mul, map_add, map_one, map_pow, eval_C]
  have hi_G1 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), G1 ω z) (stdGaussian d) := by
    refine integrable_of_abs_le_eval ?_
      (C (180 / (ε ^ (k + 6) * √ε ^ 5)) * ((1 + F ^ 4) * (1 + W ^ 2))) fun ω ↦ ?_
    · have hcongr_c : (fun ω : Fin d → ℝ ↦ ∫ z in ε..(1 - ε), G1 ω z)
          = fun ω ↦ ∫ z in ε..(1 - ε), G1 ω (clampEps ε z) := by
        ext ω; refine intervalIntegral.integral_congr fun z hz ↦ ?_
        rw [Set.uIcc_of_le hab] at hz; rw [clampEps_eq hz]
      rw [hcongr_c]
      exact (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
        (f := fun (ω : Fin d → ℝ) (z : ℝ) ↦ G1 ω (clampEps ε z))
        hG1_clamp_c ε (1 - ε)).aestronglyMeasurable
    · have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const (a := ε) (b := 1 - ε)
        (f := G1 ω) (C := (180 / (ε ^ (k + 6) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)))
        fun z hz ↦ by
          rw [Set.uIoc_of_le hab] at hz
          rw [Real.norm_eq_abs]
          exact hG1_bnd ω z ⟨hz.1.le, hz.2⟩
      rw [Real.norm_eq_abs] at hnorm
      have hlen : |(1 - ε) - ε| ≤ 1 := by rw [abs_of_nonneg (by linarith)]; linarith
      have hpos_C : 0 ≤ (180 / (ε ^ (k + 6) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)) := by
        simp only [map_mul, map_add, map_one, map_pow]
        have : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
        positivity
      calc |∫ z in ε..(1 - ε), G1 ω z|
          ≤ (180 / (ε ^ (k + 6) * √ε ^ 5)) * eval ω ((1 + F ^ 4) * (1 + W ^ 2)) :=
            hnorm.trans (mul_le_of_le_one_right hpos_C hlen)
        _ = eval ω (C (180 / (ε ^ (k + 6) * √ε ^ 5)) * ((1 + F ^ 4) * (1 + W ^ 2))) := by
            simp only [map_mul, eval_C]
  have hi_G2 : Integrable (fun ω ↦ ∫ z in ε..(1 - ε), G2 ω z) (stdGaussian d) := by
    have hEq : (fun ω ↦ ∫ z in ε..(1 - ε), G2 ω z)
        = fun ω ↦ (∫ z in ε..(1 - ε), G1 ω z) - bdryStep2 k l ε (eval ω F) * eval ω W :=
      funext fun ω ↦ by linarith [hftc_ω ω]
    rw [hEq]; exact hi_G1.sub hi_bdry
  have hint_eq : (∫ ω, bdryStep2 k l ε (eval ω F) * eval ω W ∂(stdGaussian d))
      = (∫ ω, (∫ z in ε..(1 - ε), G1 ω z) ∂(stdGaussian d))
        - ∫ ω, (∫ z in ε..(1 - ε), G2 ω z) ∂(stdGaussian d) := by
    rw [← integral_sub hi_G1 hi_G2]
    exact integral_congr_ae (Eventually.of_forall hftc_ω)
  rw [hswap1, hswap2] at hint_eq
  have hG1_congr : (∫ z in ε..(1 - ε), (∫ ω, G1 ω z ∂(stdGaussian d)))
      = ∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
          * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω W ∂(stdGaussian d)) := by
    refine intervalIntegral.integral_congr fun z _ ↦ ?_
    dsimp only [G1]
    simp_rw [mul_assoc (6 * z ^ 5 * (-z ^ 6 * multM k z))]
    exact integral_const_mul _ _
  have hG2_congr : (∫ z in ε..(1 - ε), (∫ ω, G2 ω z ∂(stdGaussian d)))
      = -(1 / 3) * ∫ z in ε..(1 - ε), (∫ ω, G3 ω z ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hst := chaos3_two_step_stein hF hF2 houW
      (polyBoundC1_chiTheta (pow_nonneg hz0 6) hz6_lt1)
      (polyBoundC1_chiTheta' (pow_nonneg hz0 6) hz6_lt1)
    dsimp only [G2, G3]
    have hp1 : (∫ ω, 6 * z ^ 5 * multQ k l z
          * (chiTheta'' (z ^ 6) (eval ω F) - eval ω F * chiTheta' (z ^ 6) (eval ω F)
            + ((l : ℝ) / 3) * chiTheta (z ^ 6) (eval ω F)) * eval ω W ∂(stdGaussian d))
        = (6 * z ^ 5 * multQ k l z) * ∫ ω,
            (chiTheta'' (z ^ 6) (eval ω F) - eval ω F * chiTheta' (z ^ 6) (eval ω F)
              + ((l : ℝ) / 3) * chiTheta (z ^ 6) (eval ω F)) * eval ω W ∂(stdGaussian d) := by
      simp_rw [mul_assoc (6 * z ^ 5 * multQ k l z)]
      exact integral_const_mul _ _
    have hp2 : (∫ ω, 6 * z ^ 5 * multQ k l z * chiTheta'' (z ^ 6) (eval ω F)
          * eval ω (uTotP F * W) ∂(stdGaussian d))
        = (6 * z ^ 5 * multQ k l z) * ∫ ω,
            chiTheta'' (z ^ 6) (eval ω F) * eval ω (uTotP F) * eval ω W ∂(stdGaussian d) := by
      rw [← integral_const_mul]
      exact integral_congr_ae (Eventually.of_forall fun ω ↦ by simp only [map_mul]; ring)
    rw [hp1, hst, hp2]
    ring
  have hG3_ker : (cGauss / 2) * (∫ ω, (∫ z in ε..(1 - ε), G3 ω z) ∂(stdGaussian d))
      = ∫ ω, kernelJ k l ε (eval ω F) * eval ω (uTotP F * W) ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    dsimp only [G3]; unfold kernelJ
    rw [intervalIntegral.integral_mul_const]
    ring
  rw [hG1_congr, hG2_congr, ← hswap3] at hint_eq
  linear_combination -(cGauss / 18) * hint_eq - (1 / 27) * hG3_ker

/-! ### Section 4: Single-mode `(k, ℓ)` centered linear envelope vs `nearGaussP5Term` -/

private lemma nearGaussP5Term_eval_eq {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) (α y : ℝ) :
    let yFac : ℕ → List Int := fun m ↦ if m == 2 then [1] else [0, 1]
    let cFac : List Int := if l == 2 then [1] else if l == 4 then [0, 1] else []
    let wP : List Int :=
      pAdd (pScale (nearGaussContrUb100 2 k l) (pMul (yFac 2) (yFac k)))
           (pScale (nearGaussContrUb100 4 k l) (pMul (yFac 4) (yFac k)))
    let env := nearGaussEnv k l
    let cAbs : Int := ↑(Int.natAbs env.2.2)
    α ^ 3 * evalInt (nearGaussP5Term k l) y / 2500000000000
      = ((25000 * cAbs : ℝ) * evalInt cFac y * α * ((α ^ 2 / 100) * evalInt wP y)) / 25000000000
        + ((env.1 : ℝ) / 1000000)
          * (α * (evalInt [1000, 373] y / 1000) * ((α ^ 2 / 100) * evalInt wP y))
        + ((env.2.1 : ℝ) / 1000000)
          * (((33 / 25 : ℝ) * α * (evalInt [1970, 5030] y / 1000))
            * ((α ^ 2 / 100) * evalInt wP y)) := by
  intro yFac cFac wP env cAbs
  dsimp only [env, cAbs]
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
    (unfold nearGaussP5Term nearGaussEnv
     dsimp only [cFac, wP, yFac]
     rw [evalInt_mul, evalInt_add, evalInt_add, evalInt_scale, evalInt_scale, evalInt_scale]
     push_cast; ring)

set_option maxHeartbeats 800000 in
/-- Exact bound on a single `(k, ℓ)` two-step kernel mode against
`prodProj F 2 k l + prodProj F 4 k l` in terms of `nearGaussP5Term k l` (`s ≤ 1 / 100`). -/
private lemma single_mode_kernelJ_bound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs100 : gaussE d (F ^ 4) - 3 ≤ 1 / 100)
    {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    let α := √(gaussE d (u2P F ^ 2))
    let β := √(gaussE d (u4P F ^ 2))
    let y := β / α
    let W := prodProj F 2 k l + prodProj F 4 k l
    |∫ ω, kernelJ k l ε (eval ω F) * eval ω (uTotP F * W) ∂(stdGaussian d)|
      ≤ α ^ 3 * evalInt (nearGaussP5Term k l) y / 2500000000000
        + 20000 * √ε * ∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * W)| ∂(stdGaussian d) := by
  intro α β y W
  have hE := gaussE_isGaussianExpectation d
  -- Positivity of `α` and `y ∈ [0, 8661 / 10000]`:
  have hα2_nn : 0 ≤ gaussE d (u2P F ^ 2) := by
    rw [sq]; exact gaussE_mul_self_nonneg _
  have hβ2_nn : 0 ≤ gaussE d (u4P F ^ 2) := by
    rw [sq]; exact gaussE_mul_self_nonneg _
  have hα_pos : 0 < α := by
    have hs_pos := (hF.fourth_cumulant_mem hF2).1
    have hk4 := hF.kappa4_eq_u2_u4
    rw [sq F, hF2, one_pow, mul_one] at hk4
    have hu4_le := hF.u4P_sq_le
    have hu2_pos : 0 < gaussE d (u2P F ^ 2) := by linarith
    exact Real.sqrt_pos.2 hu2_pos
  have hβ_nn : 0 ≤ β := Real.sqrt_nonneg _
  have hy_nn : 0 ≤ y := div_nonneg hβ_nn hα_pos.le
  have hβ_eq : β = α * y := by dsimp only [y]; field_simp [hα_pos.ne']
  have hy_hi : y ≤ 8661 / 10000 := by
    have hu4_le := hF.u4P_sq_le
    have hy2 : y ^ 2 ≤ 3 / 4 := by
      dsimp only [y, α, β]
      rw [div_pow, Real.sq_sqrt hβ2_nn, Real.sq_sqrt hα2_nn, div_le_iff₀ (Real.sqrt_pos.1 hα_pos)]
      linarith
    have hsq : y ^ 2 ≤ (8661 / 10000 : ℝ) ^ 2 := hy2.trans (by norm_num)
    nlinarith [sq_nonneg ((8661 / 10000 : ℝ) + y)]
  -- Contraction bound `gaussE d (W ^ 2) ≤ (α ^ 2 / 100 * evalInt wP y) ^ 2`:
  set yFac : ℕ → List Int := fun m ↦ if m == 2 then [1] else [0, 1]
  set wP : List Int :=
    pAdd (pScale (nearGaussContrUb100 2 k l) (pMul (yFac 2) (yFac k)))
         (pScale (nearGaussContrUb100 4 k l) (pMul (yFac 4) (yFac k)))
  have hcontr_chk : ∀ j ∈ ([2, 4] : List ℕ),
      0 ≤ nearGaussContrUb100 j k l ∧
      10000 * nearGaussContrSqExact j k l ≤ (nearGaussContrUb100 j k l) ^ 2 := by
    intro j hj
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hj
    rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl <;> decide
  set w2 := (nearGaussContrUb100 2 k l : ℝ) / 100 * α * (if k = 2 then α else β)
  set w4 := (nearGaussContrUb100 4 k l : ℝ) / 100 * β * (if k = 2 then α else β)
  have hw2_nn : 0 ≤ w2 := by
    have hc0 : (0 : ℝ) ≤ nearGaussContrUb100 2 k l := by
      exact_mod_cast (hcontr_chk 2 (by simp)).1
    have hif_nn : 0 ≤ (if k = 2 then α else β) := by split_ifs <;> positivity
    dsimp only [w2]; positivity
  have hw4_nn : 0 ≤ w4 := by
    have hc0 : (0 : ℝ) ≤ nearGaussContrUb100 4 k l := by
      exact_mod_cast (hcontr_chk 4 (by simp)).1
    have hif_nn : 0 ≤ (if k = 2 then α else β) := by split_ifs <;> positivity
    dsimp only [w4]; positivity
  have hp2_sq : gaussE d (prodProj F 2 k l ^ 2) ≤ w2 ^ 2 := by
    have hb := hF.gE_prodProj_sq_le (Or.inl rfl) hk hl
    simp only [↓reduceIte] at hb
    have hsq_ub : (nearGaussContrSqExact 2 k l : ℝ)
        ≤ ((nearGaussContrUb100 2 k l : ℝ) / 100) ^ 2 := by
      rw [div_pow, le_div_iff₀ (by norm_num)]
      have hc2 : (10000 * nearGaussContrSqExact 2 k l : ℝ)
          ≤ (nearGaussContrUb100 2 k l : ℝ) ^ 2 := by
        exact_mod_cast (hcontr_chk 2 (by simp)).2
      linarith
    have hif_sq : gaussE d ((if k = 2 then u2P F else u4P F) ^ 2)
        = (if k = 2 then α else β) ^ 2 := by
      rcases hk with rfl | rfl
      · simp [α, Real.sq_sqrt hα2_nn]
      · simp [β, Real.sq_sqrt hβ2_nn]
    rw [hif_sq] at hb
    have hα_sq : gaussE d (u2P F ^ 2) = α ^ 2 := (Real.sq_sqrt hα2_nn).symm
    rw [hα_sq] at hb
    refine hb.trans ?_
    dsimp only [w2]
    have hmul : (nearGaussContrSqExact 2 k l : ℝ) * α ^ 2 * (if k = 2 then α else β) ^ 2
        ≤ ((nearGaussContrUb100 2 k l : ℝ) / 100) ^ 2 * α ^ 2 * (if k = 2 then α else β) ^ 2 :=
      mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right hsq_ub (sq_nonneg α)) (sq_nonneg _)
    exact hmul.trans_eq (by ring)
  have hp4_sq : gaussE d (prodProj F 4 k l ^ 2) ≤ w4 ^ 2 := by
    have hb := hF.gE_prodProj_sq_le (Or.inr rfl) hk hl
    simp only [show ¬ (4 = 2) by decide, ↓reduceIte] at hb
    have hsq_ub : (nearGaussContrSqExact 4 k l : ℝ)
        ≤ ((nearGaussContrUb100 4 k l : ℝ) / 100) ^ 2 := by
      rw [div_pow, le_div_iff₀ (by norm_num)]
      have hc2 : (10000 * nearGaussContrSqExact 4 k l : ℝ)
          ≤ (nearGaussContrUb100 4 k l : ℝ) ^ 2 := by
        exact_mod_cast (hcontr_chk 4 (by simp)).2
      linarith
    have hif_sq : gaussE d ((if k = 2 then u2P F else u4P F) ^ 2)
        = (if k = 2 then α else β) ^ 2 := by
      rcases hk with rfl | rfl
      · simp [α, Real.sq_sqrt hα2_nn]
      · simp [β, Real.sq_sqrt hβ2_nn]
    rw [hif_sq] at hb
    have hβ_sq : gaussE d (u4P F ^ 2) = β ^ 2 := (Real.sq_sqrt hβ2_nn).symm
    rw [hβ_sq] at hb
    refine hb.trans ?_
    dsimp only [w4]
    have hmul : (nearGaussContrSqExact 4 k l : ℝ) * β ^ 2 * (if k = 2 then α else β) ^ 2
        ≤ ((nearGaussContrUb100 4 k l : ℝ) / 100) ^ 2 * β ^ 2 * (if k = 2 then α else β) ^ 2 :=
      mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right hsq_ub (sq_nonneg β)) (sq_nonneg _)
    exact hmul.trans_eq (by ring)
  have hw_sum_eq : w2 + w4 = (α ^ 2 / 100) * evalInt wP y := by
    dsimp only [wP, w2, w4, yFac]
    rw [evalInt_add, evalInt_scale, evalInt_scale, evalInt_mul, evalInt_mul]
    rcases hk with rfl | rfl <;> simp [evalInt, hβ_eq] <;> ring
  have hW_sq : gaussE d (W ^ 2) ≤ ((α ^ 2 / 100) * evalInt wP y) ^ 2 := by
    rw [← hw_sum_eq]
    exact gE_add_sq_le _ _ hw2_nn hw4_nn hp2_sq hp4_sq
  have hw_nn : 0 ≤ (α ^ 2 / 100) * evalInt wP y := by linarith
  have houW : ouL W = -(C (l : ℝ) * W) := by
    dsimp only [W]; rw [map_add, ouL_prodProj, ouL_prodProj]; ring
  -- Split `kernelJ k l ε` into `cCenter k l ε` + `(kernelJ - cCenter)`:
  have hi_ker : Integrable (fun ω ↦
      (kernelJ k l ε (eval ω F) - cCenter k l ε) * eval ω (uTotP F * W)) (stdGaussian d) := by
    set env := nearGaussEnv k l
    refine integrable_of_abs_le_eval ?_
      ((C ((env.1 : ℝ) / (nearGaussScale6 : ℝ)) + C ((env.2.1 : ℝ) / (nearGaussScale6 : ℝ))
          * (1 + F ^ 2) + C (20000 * √ε) * (1 + F ^ 2)) * (1 + (uTotP F * W) ^ 2)) fun ω ↦ ?_
    · have hab : ε ≤ 1 - ε := by linarith
      have hker_c : Continuous (kernelJ k l ε) := by
        have hcongr_k : kernelJ k l ε = fun x : ℝ ↦ (cGauss / 2) * ∫ z in ε..(1 - ε),
            6 * (clampEps ε z) ^ 5 * multQ k l (clampEps ε z)
              * chiTheta'' ((clampEps ε z) ^ 6) x := by
          ext x; unfold kernelJ; congr 1
          refine intervalIntegral.integral_congr fun z hz ↦ ?_
          rw [Set.uIcc_of_le hab] at hz; rw [clampEps_eq hz]
        rw [hcongr_k]
        refine continuous_const.mul
          (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
            (f := fun (x : ℝ) (z : ℝ) ↦
              6 * (clampEps ε z) ^ 5 * multQ k l (clampEps ε z)
                * chiTheta'' ((clampEps ε z) ^ 6) x) ?_ ε (1 - ε))
        have hζ : Continuous fun p : ℝ × ℝ ↦ clampEps ε p.2 :=
          (continuous_clampEps ε).comp continuous_snd
        exact (((continuous_const.mul (hζ.pow 5)).mul
          (continuous_multQ_comp k l hζ fun p ↦ clampEps_pos hε0 p.2)).mul
          (continuous_chiTheta''_comp (hζ.pow 6) continuous_fst
            fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2))
      exact (((hker_c.comp (continuous_eval F)).sub continuous_const).mul
        (continuous_eval (uTotP F * W))).aestronglyMeasurable
    · have henv := kernelJ_envelope hk hl hε0 hε_hi (eval ω F)
      have hA_nn : (0 : ℝ) ≤ (env.1 : ℝ) / (nearGaussScale6 : ℝ) := by
        dsimp only [env]; unfold nearGaussEnv nearGaussScale6
        rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
      have hB_nn : (0 : ℝ) ≤ (env.2.1 : ℝ) / (nearGaussScale6 : ℝ) := by
        dsimp only [env]; unfold nearGaussEnv nearGaussScale6
        rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
      have hF_abs : |eval ω F| ≤ 1 + eval ω F ^ 2 := by
        rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval ω F - 1), sq_nonneg (eval ω F + 1)]
      have hUW_abs : |eval ω (uTotP F * W)| ≤ 1 + eval ω (uTotP F * W) ^ 2 := by
        rw [abs_le]; constructor <;>
          nlinarith [sq_nonneg (eval ω (uTotP F * W) - 1), sq_nonneg (eval ω (uTotP F * W) + 1)]
      have henv' : |kernelJ k l ε (eval ω F) - cCenter k l ε|
          ≤ (env.1 : ℝ) / (nearGaussScale6 : ℝ)
            + ((env.2.1 : ℝ) / (nearGaussScale6 : ℝ)) * (1 + eval ω F ^ 2)
            + (20000 * √ε) * (1 + eval ω F ^ 2) := by
        rw [add_div] at henv
        have hmB := mul_le_mul_of_nonneg_left hF_abs hB_nn
        have hmul_eq : ((env.2.1 : ℝ) * |eval ω F|) / (nearGaussScale6 : ℝ)
            = ((env.2.1 : ℝ) / (nearGaussScale6 : ℝ)) * |eval ω F| := by ring
        linarith
      rw [abs_mul]
      have hprod := mul_le_mul henv' hUW_abs (abs_nonneg _) (by positivity)
      refine hprod.trans (le_of_eq ?_)
      simp only [map_mul, map_add, map_one, map_pow, eval_C] at hprod ⊢
  have hsplit_int : (∫ ω, kernelJ k l ε (eval ω F) * eval ω (uTotP F * W) ∂(stdGaussian d))
      = cCenter k l ε * gaussE d (uTotP F * W)
        + ∫ ω, (kernelJ k l ε (eval ω F) - cCenter k l ε) * eval ω (uTotP F * W)
            ∂(stdGaussian d) := by
    have hc_int : Integrable (fun ω ↦ cCenter k l ε * eval ω (uTotP F * W)) (stdGaussian d) :=
      (integrable_eval (uTotP F * W)).const_mul (cCenter k l ε)
    have hadd := integral_add hc_int hi_ker
    rw [integral_const_mul, ← gaussE_apply] at hadd
    refine Eq.trans ?_ hadd
    exact integral_congr_ae (Eventually.of_forall fun ω ↦ by ring)
  -- 1. Bound `|cCenter k l ε * gaussE d (uTotP F * W)|`:
  set cFac : List Int := if l == 2 then [1] else if l == 4 then [0, 1] else []
  set env := nearGaussEnv k l
  set cAbs : Int := ↑(Int.natAbs env.2.2)
  have hc_term : |cCenter k l ε * gaussE d (uTotP F * W)|
      ≤ ((25000 * cAbs : ℝ) * evalInt cFac y * α * ((α ^ 2 / 100) * evalInt wP y))
          / 25000000000 := by
    rw [uTotP_eq_add, add_mul, map_add]
    rcases hl with rfl | rfl | rfl | rfl | rfl
    · have o2 := ouL_eigen_orthog hE hF.ouL_u2P houW (by norm_num)
      have o4 := ouL_eigen_orthog hE hF.ouL_u4P houW (by norm_num)
      dsimp only [cFac]; simp [o2, o4]
    · have o4 := ouL_eigen_orthog hE hF.ouL_u4P houW (by norm_num)
      rw [o4, add_zero, cCenter_eq_of_mem_24 k (Or.inl rfl) ε, abs_mul, abs_div]
      have hS6 : |(nearGaussScale6 : ℝ)| = 1000000 := by unfold nearGaussScale6; norm_num
      have hcA : |(env.2.2 : ℝ)| = (cAbs : ℝ) := by
        dsimp only [cAbs]; exact_mod_cast Int.abs_eq_natAbs env.2.2
      rw [hS6, hcA]
      have hcs := gE_mul_le_of_sq_le (u2P F) W hα_pos.le hw_nn
        (Real.sq_sqrt hα2_nn).ge hW_sq
      have hmul := mul_le_mul_of_nonneg_left hcs (by positivity : 0 ≤ (cAbs : ℝ) / 1000000)
      dsimp only [cFac, env] at hmul ⊢
      simp only [beq_self_eq_true, ↓reduceIte, evalInt_cons, evalInt_nil]
      exact hmul.trans_eq (by ring)
    · have o2 := ouL_eigen_orthog hE hF.ouL_u2P houW (by norm_num)
      rw [o2, zero_add, cCenter_eq_of_mem_24 k (Or.inr rfl) ε, abs_mul, abs_div]
      have hS6 : |(nearGaussScale6 : ℝ)| = 1000000 := by unfold nearGaussScale6; norm_num
      have hcA : |(env.2.2 : ℝ)| = (cAbs : ℝ) := by
        dsimp only [cAbs]; exact_mod_cast Int.abs_eq_natAbs env.2.2
      rw [hS6, hcA]
      have hcs := gE_mul_le_of_sq_le (u4P F) W hβ_nn hw_nn
        (Real.sq_sqrt hβ2_nn).ge hW_sq
      have hmul := mul_le_mul_of_nonneg_left hcs (by positivity : 0 ≤ (cAbs : ℝ) / 1000000)
      dsimp only [cFac, env] at hmul ⊢
      simp only [show (4 == 2) = False by decide, ↓reduceIte,
        beq_self_eq_true, evalInt_cons, evalInt_nil, Int.cast_zero, Int.cast_one]
      rw [hβ_eq] at hmul
      exact hmul.trans_eq (by ring)
    · have o2 := ouL_eigen_orthog hE hF.ouL_u2P houW (by norm_num)
      have o4 := ouL_eigen_orthog hE hF.ouL_u4P houW (by norm_num)
      dsimp only [cFac]; simp [o2, o4]
    · have o2 := ouL_eigen_orthog hE hF.ouL_u2P houW (by norm_num)
      have o4 := ouL_eigen_orthog hE hF.ouL_u4P houW (by norm_num)
      dsimp only [cFac]; simp [o2, o4]
  -- 2. Bound `|∫ (kernelJ - cCenter) * uTotP * W|` via `A` (`u2P`), `B` (`u4P`), and `O(√ε)`:
  have hA_nn : (0 : ℝ) ≤ (env.1 : ℝ) := by
    dsimp only [env]; unfold nearGaussEnv
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  have hB_nn : (0 : ℝ) ≤ (env.2.1 : ℝ) := by
    dsimp only [env]; unfold nearGaussEnv
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  have huTot_sq : gaussE d (uTotP F ^ 2) ≤ (α * (evalInt [1000, 373] y / 1000)) ^ 2 := by
    rw [hF.gE_uTotP_sq, show gaussE d (u2P F ^ 2) = α ^ 2 from (Real.sq_sqrt hα2_nn).symm,
      show gaussE d (u4P F ^ 2) = β ^ 2 from (Real.sq_sqrt hβ2_nn).symm, hβ_eq]
    have hpoly : 1 + y ^ 2 ≤ ((1000 + 373 * y) / 1000) ^ 2 := by
      have hdiff : ((1000 + 373 * y) / 1000) ^ 2 - (1 + y ^ 2)
          = y * (746000 - 860871 * y) / 1000000 := by ring
      have hpos : 0 ≤ 746000 - 860871 * y := by linarith only [hy_hi]
      have hmul_y : 0 ≤ y * (746000 - 860871 * y) := mul_nonneg hy_nn hpos
      linarith only [hdiff, hmul_y]
    simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_ofNat]
    have hm := mul_le_mul_of_nonneg_left hpoly (sq_nonneg α)
    calc α ^ 2 + (α * y) ^ 2 = α ^ 2 * (1 + y ^ 2) := by ring
      _ ≤ α ^ 2 * ((1000 + 373 * y) / 1000) ^ 2 := hm
      _ = (α * ((1000 + y * 373) / 1000)) ^ 2 := by ring
  have huTot_lin_nn : 0 ≤ α * (evalInt [1000, 373] y / 1000) := by
    simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_ofNat]
    positivity
  have hA_int : ∫ ω, |eval ω (uTotP F * W)| ∂(stdGaussian d)
      ≤ α * (evalInt [1000, 373] y / 1000) * ((α ^ 2 / 100) * evalInt wP y) :=
    integral_abs_eval_mul_le (uTotP F) W huTot_lin_nn hw_nn huTot_sq hW_sq
  have hFuTot_sq : gaussE d ((F * uTotP F) ^ 2)
      ≤ ((33 / 25 : ℝ) * α * (evalInt [1970, 5030] y / 1000)) ^ 2 := by
    have hF4_le : gaussE d ((F ^ 2) ^ 2) ≤ ((33 / 25 : ℝ) ^ 2) ^ 2 := by
      rw [show (F ^ 2) ^ 2 = F ^ 4 by ring]
      linarith [show (3 : ℝ) + 1 / 100 ≤ ((33 / 25 : ℝ) ^ 2) ^ 2 by norm_num]
    have hu2_4 : gaussE d (u2P F ^ 4) ≤ ((1970 / 1000 : ℝ) * α) ^ 4 := by
      have hb := hF.gE_u2P_four_le
      rw [show gaussE d (u2P F ^ 2) = α ^ 2 from (Real.sq_sqrt hα2_nn).symm] at hb
      refine hb.trans ?_
      have h15 : (15 : ℝ) ≤ (1970 / 1000 : ℝ) ^ 4 := by norm_num
      calc 15 * (α ^ 2) ^ 2 = 15 * α ^ 4 := by ring
        _ ≤ (1970 / 1000 : ℝ) ^ 4 * α ^ 4 := mul_le_mul_of_nonneg_right h15 (by positivity)
        _ = ((1970 / 1000 : ℝ) * α) ^ 4 := by ring
    have hu4_4 : gaussE d (u4P F ^ 4) ≤ ((5030 / 1000 : ℝ) * β) ^ 4 := by
      have hb := hF.gE_u4P_four_le
      rw [show gaussE d (u4P F ^ 2) = β ^ 2 from (Real.sq_sqrt hβ2_nn).symm] at hb
      refine hb.trans ?_
      have h639 : (639 : ℝ) ≤ (5030 / 1000 : ℝ) ^ 4 := by norm_num
      calc 639 * (β ^ 2) ^ 2 = 639 * β ^ 4 := by ring
        _ ≤ (5030 / 1000 : ℝ) ^ 4 * β ^ 4 := mul_le_mul_of_nonneg_right h639 (by positivity)
        _ = ((5030 / 1000 : ℝ) * β) ^ 4 := by ring
    have huTot_4 : gaussE d ((uTotP F ^ 2) ^ 2)
        ≤ ((α * (evalInt [1970, 5030] y / 1000)) ^ 2) ^ 2 := by
      rw [show (uTotP F ^ 2) ^ 2 = uTotP F ^ 4 by ring, uTotP_eq_add]
      have hm := gE_add_four_le (u2P F) (u4P F) (by positivity) (by positivity) hu2_4 hu4_4
      refine hm.trans_eq ?_
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_ofNat]
      rw [hβ_eq]; ring
    rw [mul_pow]
    have hcs := (le_abs_self _).trans (gE_mul_le_of_sq_le (F ^ 2) (uTotP F ^ 2)
      (by norm_num) (sq_nonneg _) hF4_le huTot_4)
    exact hcs.trans_eq (by ring)
  have hFuTot_nn : 0 ≤ (33 / 25 : ℝ) * α * (evalInt [1970, 5030] y / 1000) := by
    simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_ofNat]
    positivity
  have hB_int : ∫ ω, |eval ω (F * uTotP F * W)| ∂(stdGaussian d)
      ≤ ((33 / 25 : ℝ) * α * (evalInt [1970, 5030] y / 1000))
        * ((α ^ 2 / 100) * evalInt wP y) := by
    rw [mul_assoc F (uTotP F) W]
    simpa only [← mul_assoc] using
      integral_abs_eval_mul_le (F * uTotP F) W hFuTot_nn hw_nn hFuTot_sq hW_sq
  -- Pointwise envelope bound on `|(kernelJ - cCenter) * uTotP * W|`:
  have hdev_int : |∫ ω, (kernelJ k l ε (eval ω F) - cCenter k l ε) * eval ω (uTotP F * W)
        ∂(stdGaussian d)|
      ≤ ((env.1 : ℝ) / 1000000) * (∫ ω, |eval ω (uTotP F * W)| ∂(stdGaussian d))
        + ((env.2.1 : ℝ) / 1000000) * (∫ ω, |eval ω (F * uTotP F * W)| ∂(stdGaussian d))
        + 20000 * √ε * ∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * W)| ∂(stdGaussian d) := by
    refine abs_integral_le_integral_abs.trans ?_
    have hiR1 : Integrable (fun ω ↦ ((env.1 : ℝ) / 1000000) * |eval ω (uTotP F * W)|)
        (stdGaussian d) := (integrable_eval (uTotP F * W)).norm.const_mul _
    have hiR2 : Integrable (fun ω ↦ ((env.2.1 : ℝ) / 1000000) * |eval ω (F * uTotP F * W)|)
        (stdGaussian d) := (integrable_eval (F * uTotP F * W)).norm.const_mul _
    have hiR3 : Integrable (fun ω ↦ (20000 * √ε) * |eval ω ((1 + F ^ 2) * uTotP F * W)|)
        (stdGaussian d) := (integrable_eval ((1 + F ^ 2) * uTotP F * W)).norm.const_mul _
    have hiR12 : Integrable (fun ω ↦ ((env.1 : ℝ) / 1000000) * |eval ω (uTotP F * W)|
        + ((env.2.1 : ℝ) / 1000000) * |eval ω (F * uTotP F * W)|) (stdGaussian d) :=
      hiR1.add hiR2
    have hm := integral_mono hi_ker.abs (hiR12.add hiR3) fun ω ↦ by
      dsimp only [Pi.abs_apply, Pi.add_apply]
      rw [abs_mul]
      have henv := kernelJ_envelope hk hl hε0 hε_hi (eval ω F)
      have hS6 : (nearGaussScale6 : ℝ) = 1000000 := by unfold nearGaussScale6; norm_num
      rw [hS6, add_div] at henv
      have hmul := mul_le_mul_of_nonneg_right henv (abs_nonneg (eval ω (uTotP F * W)))
      have heq1 : ((env.2.1 : ℝ) * |eval ω F|) / 1000000 * |eval ω (uTotP F * W)|
          = ((env.2.1 : ℝ) / 1000000) * |eval ω (F * uTotP F * W)| := by
        simp only [map_mul, abs_mul]; ring
      have heq2 : 20000 * √ε * (1 + eval ω F ^ 2) * |eval ω (uTotP F * W)|
          = 20000 * √ε * |eval ω ((1 + F ^ 2) * uTotP F * W)| := by
        have h1F2 : 0 ≤ 1 + eval ω F ^ 2 := by positivity
        simp only [map_mul, map_add, map_one, map_pow, abs_mul, abs_of_nonneg h1F2]
        ring
      have hadd_dist : (((nearGaussEnv k l).1 : ℝ) / 1000000
            + ((nearGaussEnv k l).2.1 : ℝ) * |eval ω F| / 1000000
            + 20000 * √ε * (1 + eval ω F ^ 2)) * |eval ω (uTotP F * W)|
          = ((env.1 : ℝ) / 1000000) * |eval ω (uTotP F * W)|
            + ((env.2.1 : ℝ) * |eval ω F| / 1000000 * |eval ω (uTotP F * W)|)
            + (20000 * √ε * (1 + eval ω F ^ 2) * |eval ω (uTotP F * W)|) := by
        dsimp only [env]; ring
      linarith only [hmul, hadd_dist, heq1, heq2]
    dsimp only [Pi.add_apply] at hm
    rw [integral_add hiR12 hiR3, integral_add hiR1 hiR2,
      integral_const_mul, integral_const_mul, integral_const_mul] at hm
    exact hm
  -- Combine `hc_term`, `hA_int`, `hB_int`, and match `evalInt (nearGaussP5Term k l) y`:
  have hp5_eq := nearGaussP5Term_eval_eq hk hl α y
  dsimp only at hp5_eq
  rw [hsplit_int, hp5_eq]
  have htri := abs_add_le (cCenter k l ε * gaussE d (uTotP F * W))
    (∫ ω, (kernelJ k l ε (eval ω F) - cCenter k l ε) * eval ω (uTotP F * W) ∂(stdGaussian d))
  have hmA := mul_le_mul_of_nonneg_left hA_int (by positivity : 0 ≤ (env.1 : ℝ) / 1000000)
  have hmB := mul_le_mul_of_nonneg_left hB_int (by positivity : 0 ≤ (env.2.1 : ℝ) / 1000000)
  linarith only [htri, hc_term, hdev_int, hmA, hmB]

/-! ### Section 5: Master near-Gaussian inequality and certified thresholds -/

private lemma step12_mode_upper {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs100 : gaussE d (F ^ 4) - 3 ≤ 1 / 100)
    {k : ℕ} (hk : k = 2 ∨ k = 4) {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) :
    let α := √(gaussE d (u2P F ^ 2))
    let β := √(gaussE d (u4P F ^ 2))
    let y := β / α
    let Wkl (m l : ℕ) : MvPolynomial (Fin d) ℝ := prodProj F 2 m l + prodProj F 4 m l
    (cGauss / 6) * (∫ z in ε..(1 - ε), 6 * z ^ 5 * (∫ ω, psiTheta (z ^ 6) (eval ω F)
        * eval ω (if k = 2 then u2P F else u4P F) ∂(stdGaussian d)))
      ≤ (cGauss / 6) * 5200 * (∫ ω,
            |eval ω ((1 + F ^ 6) * (if k = 2 then u2P F else u4P F))| ∂(stdGaussian d)) * √ε
        + ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            (α ^ 3 * evalInt (nearGaussP5Term k l) y / (27 * 2500000000000)
              + ((cGauss / 18) * 4000000
                  * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl k l)| ∂(stdGaussian d))
                + (20000 / 27)
                  * (∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl k l)|
                      ∂(stdGaussian d))) * √ε) := by
  intro α β y Wkl
  have hab : ε ≤ 1 - ε := by linarith
  set uk := if k = 2 then u2P F else u4P F
  rw [step1_psi_decomp hF hF2 hk hε0 hε_hi]
  have hu_prod : uTotP F * uk = Wkl k 0 + Wkl k 2 + Wkl k 4 + Wkl k 6 + Wkl k 8 := by
    rw [uTotP_eq_add, add_mul]
    have hm2 := hF.u_mul_eq_sum_prodProj (Or.inl rfl) hk
    have hm4 := hF.u_mul_eq_sum_prodProj (Or.inr rfl) hk
    simp only [↓reduceIte, show ¬ (4 = 2) by decide] at hm2 hm4
    dsimp only [uk, Wkl]
    rw [hm2, hm4]; ring
  have hb1_le : (cGauss / 6) * (∫ ω, bdryStep1 k ε (eval ω F) * eval ω uk ∂(stdGaussian d))
      ≤ (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * uk)| ∂(stdGaussian d)) * √ε := by
    have h1 : |∫ ω, bdryStep1 k ε (eval ω F) * eval ω uk ∂(stdGaussian d)|
        ≤ 5200 * √ε * ∫ ω, |eval ω ((1 + F ^ 6) * uk)| ∂(stdGaussian d) := by
      refine abs_integral_le_integral_abs.trans ?_
      rw [← integral_const_mul]
      refine integral_mono ?_ ((integrable_eval ((1 + F ^ 6) * uk)).norm.const_mul _)
        fun ω ↦ ?_
      · refine (integrable_of_abs_le_eval
          (((continuous_bdryStep1_comp k hε0 hab (continuous_eval F)).mul
            (continuous_eval uk)).aestronglyMeasurable)
          (C (5200 * √ε) * ((1 + F ^ 6) * (1 + uk ^ 2))) fun x ↦ ?_).norm
        have hb := abs_bdryStep1_le hk hε0 (by linarith) (eval x F)
        have huk_b : |eval x uk| ≤ 1 + eval x uk ^ 2 := by
          rw [abs_le]; constructor <;>
            nlinarith [sq_nonneg (eval x uk - 1), sq_nonneg (eval x uk + 1)]
        have hy6_nn : 0 ≤ eval x F ^ 6 := Even.pow_nonneg (by decide) _
        dsimp only [Pi.mul_apply]
        rw [abs_mul]
        have hm := mul_le_mul hb huk_b (abs_nonneg _) (by positivity)
        refine hm.trans (le_of_eq ?_)
        simp only [map_mul, map_add, map_one, map_pow, eval_C]; ring
      · dsimp only
        simp only [abs_mul]
        have hb := abs_bdryStep1_le hk hε0 (by linarith) (eval ω F)
        have h1F6 : 0 ≤ 1 + eval ω F ^ 6 := by
          have : 0 ≤ eval ω F ^ 6 := Even.pow_nonneg (by decide) _; positivity
        have hm := mul_le_mul_of_nonneg_right hb (abs_nonneg (eval ω uk))
        simp only [map_mul, map_add, map_one, map_pow, abs_mul, abs_of_nonneg h1F6]
        linarith
    have hc_nn : 0 ≤ cGauss / 6 := div_nonneg cGauss_pos.le (by norm_num)
    have h2 := mul_le_mul_of_nonneg_left ((le_abs_self _).trans h1) hc_nn
    linarith
  have hcont_chi_W : ∀ W : MvPolynomial (Fin d) ℝ,
      ContinuousOn (fun z : ℝ ↦ 6 * z ^ 5 * (-z ^ 6 * multM k z)
        * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω W ∂(stdGaussian d)))
        (Set.Icc ε (1 - ε)) := fun W ↦ by
    refine (Continuous.continuousOn (f := fun z : ℝ ↦
        6 * (clampEps ε z) ^ 5 * (-(clampEps ε z) ^ 6 * multM k (clampEps ε z))
          * ∫ ω, chiTheta ((clampEps ε z) ^ 6) (eval ω F) * eval ω W ∂(stdGaussian d)) ?_).congr
      fun z hz ↦ by dsimp only; rw [clampEps_eq hz]
    have hζ : Continuous (clampEps ε) := continuous_clampEps ε
    refine (((continuous_const.mul (hζ.pow 5)).mul
      (((hζ.pow 6).neg).mul (continuous_multM_comp k hζ (clampEps_pos hε0)))).mul ?_)
    refine continuous_of_dominated
      (bound := fun ω ↦ (30 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + W ^ 2))) ?_ ?_ ?_ ?_
    · intro z
      exact ((continuous_chiTheta_comp continuous_const (continuous_eval F)
        fun _ ↦ one_sub_clampEps_pow6_pos hε0 hab z).mul (continuous_eval W)).aestronglyMeasurable
    · intro z
      have hzI := clampEps_mem hab z
      have hz0 : 0 ≤ clampEps ε z := hε0.le.trans hzI.1
      have hz1 : clampEps ε z < 1 := by linarith [hzI.2]
      have h1z6 := one_sub_z6_ge_eps hε0 hzI
      exact Eventually.of_forall fun ω ↦ by
        rw [Real.norm_eq_abs, abs_mul]
        have hc := (polyBoundC1_chiTheta (pow_nonneg hz0 6)
          (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
        rw [show (2 * 2 : ℕ) = 4 from rfl] at hc
        have hs5 : 30 / √(1 - (clampEps ε z) ^ 6) ^ 5 ≤ 30 / √ε ^ 5 :=
          div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
            (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z6) 5)
        have hW_b : |eval ω W| ≤ 1 + eval ω W ^ 2 := by
          rw [abs_le]; constructor <;>
            nlinarith [sq_nonneg (eval ω W - 1), sq_nonneg (eval ω W + 1)]
        have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
        have hm := mul_le_mul (hc.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
          hW_b (abs_nonneg _) (by positivity)
        refine hm.trans (le_of_eq ?_)
        simp only [map_mul, map_add, map_one, map_pow]; ring
    · exact (integrable_eval ((1 + F ^ 4) * (1 + W ^ 2))).const_mul _
    · exact Eventually.of_forall fun ω ↦
        (continuous_chiTheta_comp (hζ.pow 6) continuous_const
          (one_sub_clampEps_pow6_pos hε0 hab)).mul continuous_const
  have hsum_chi : (∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
        * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (uTotP F * uk) ∂(stdGaussian d)))
      = ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
          ∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
            * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k l) ∂(stdGaussian d)) := by
    have hi : ∀ l : ℕ, IntervalIntegrable
        (fun z : ℝ ↦ 6 * z ^ 5 * (-z ^ 6 * multM k z)
          * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k l) ∂(stdGaussian d)))
        volume ε (1 - ε) := fun l ↦ (hcont_chi_W (Wkl k l)).intervalIntegrable_of_Icc hab
    have hsum_f : ∀ g : ℕ → ℝ, (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), g l)
        = g 0 + (g 2 + (g 4 + (g 6 + g 8))) := fun _ ↦ by simp
    rw [hsum_f]
    rw [← intervalIntegral.integral_add (hi 6) (hi 8),
      ← intervalIntegral.integral_add (hi 4) ((hi 6).add (hi 8)),
      ← intervalIntegral.integral_add (hi 2) ((hi 4).add ((hi 6).add (hi 8))),
      ← intervalIntegral.integral_add (hi 0) ((hi 2).add ((hi 4).add ((hi 6).add (hi 8))))]
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hz0 : 0 ≤ z := hε0.le.trans hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
    have hint_W : ∀ l : ℕ, Integrable (fun ω ↦ chiTheta (z ^ 6) (eval ω F)
        * eval ω (Wkl k l)) (stdGaussian d) := fun l ↦
      ((polyBoundC1_chiTheta (pow_nonneg hz0 6) hz6_lt1).integrable (Wkl k l) F).congr
        (Eventually.of_forall fun ω ↦ mul_comm _ _)
    rw [← mul_add, ← mul_add, ← mul_add, ← mul_add]
    congr 1
    have h68 : Integrable (fun ω ↦ chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 6)
        + chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 8)) (stdGaussian d) :=
      (hint_W 6).add (hint_W 8)
    have h48 : Integrable (fun ω ↦ chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 4)
        + (chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 6)
          + chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 8))) (stdGaussian d) :=
      (hint_W 4).add h68
    have h28 : Integrable (fun ω ↦ chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 2)
        + (chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 4)
          + (chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 6)
            + chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k 8)))) (stdGaussian d) :=
      (hint_W 2).add h48
    rw [← integral_add (hint_W 6) (hint_W 8), ← integral_add (hint_W 4) h68,
      ← integral_add (hint_W 2) h48, ← integral_add (hint_W 0) h28]
    refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
    dsimp only
    rw [hu_prod]
    simp only [map_add]; ring
  have hl_bound : ∀ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
      (cGauss / 18) * (∫ z in ε..(1 - ε), 6 * z ^ 5 * (-z ^ 6 * multM k z)
          * (∫ ω, chiTheta (z ^ 6) (eval ω F) * eval ω (Wkl k l) ∂(stdGaussian d)))
        ≤ α ^ 3 * evalInt (nearGaussP5Term k l) y / (27 * 2500000000000)
          + ((cGauss / 18) * 4000000
              * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl k l)| ∂(stdGaussian d))
            + (20000 / 27)
              * (∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl k l)|
                  ∂(stdGaussian d))) * √ε := by
    intro l hl_mem
    have hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 := by
      simpa using hl_mem
    have houW : ouL (Wkl k l) = -(C (l : ℝ) * Wkl k l) := by
      dsimp only [Wkl]; rw [map_add, ouL_prodProj, ouL_prodProj]; ring
    rw [step2_chi_decomp hF hF2 hk hl houW hε0 hε_hi]
    have hb2 : |(cGauss / 18) * ∫ ω, bdryStep2 k l ε (eval ω F) * eval ω (Wkl k l)
          ∂(stdGaussian d)|
        ≤ (cGauss / 18) * 4000000
            * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl k l)| ∂(stdGaussian d)) * √ε := by
      rw [abs_mul, abs_of_pos (div_pos cGauss_pos (by norm_num))]
      have h1 : |∫ ω, bdryStep2 k l ε (eval ω F) * eval ω (Wkl k l) ∂(stdGaussian d)|
          ≤ 4000000 * √ε * ∫ ω, |eval ω ((1 + F ^ 4) * Wkl k l)| ∂(stdGaussian d) := by
        refine abs_integral_le_integral_abs.trans ?_
        rw [← integral_const_mul]
        refine integral_mono ?_
          ((integrable_eval ((1 + F ^ 4) * Wkl k l)).norm.const_mul _) fun ω ↦ ?_
        · refine (integrable_of_abs_le_eval
            (((continuous_bdryStep2_comp k l hε0 hab (continuous_eval F)).mul
              (continuous_eval (Wkl k l))).aestronglyMeasurable)
            (C (4000000 * √ε) * ((1 + F ^ 4) * (1 + Wkl k l ^ 2))) fun x ↦ ?_).norm
          have hb := abs_bdryStep2_le hk hl hε0 (by linarith) (eval x F)
          have hW_b : |eval x (Wkl k l)| ≤ 1 + eval x (Wkl k l) ^ 2 := by
            rw [abs_le]; constructor <;>
              nlinarith [sq_nonneg (eval x (Wkl k l) - 1), sq_nonneg (eval x (Wkl k l) + 1)]
          have hy4_nn : 0 ≤ eval x F ^ 4 := Even.pow_nonneg (by decide) _
          dsimp only [Pi.mul_apply]
          rw [abs_mul]
          have hm := mul_le_mul hb hW_b (abs_nonneg _) (by positivity)
          refine hm.trans (le_of_eq ?_)
          simp only [map_mul, map_add, map_one, map_pow, eval_C]; ring
        · dsimp only
          simp only [abs_mul]
          have hb := abs_bdryStep2_le hk hl hε0 (by linarith) (eval ω F)
          have h1F4 : 0 ≤ 1 + eval ω F ^ 4 := by
            have : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _; positivity
          have hm := mul_le_mul_of_nonneg_right hb (abs_nonneg (eval ω (Wkl k l)))
          simp only [map_mul, map_add, map_one, map_pow, abs_mul, abs_of_nonneg h1F4]
          linarith
      exact (mul_le_mul_of_nonneg_left h1 (div_nonneg cGauss_pos.le (by norm_num))).trans_eq
        (by ring)
    have hker := single_mode_kernelJ_bound hF hF2 hs100 hk hl hε0 hε_hi
    dsimp only [α, β, y, Wkl] at hker ⊢
    have hneg_le := (neg_le_abs _).trans hker
    have hb2_le := (le_abs_self _).trans hb2
    linarith
  have hsum_le := Finset.sum_le_sum hl_bound
  rw [← Finset.mul_sum, ← hsum_chi] at hsum_le
  linarith

/-- Exact `[ε, 1 - ε]` Stein decomposition + `N → ∞` limit proving
`∫ |F| - cGauss ≤ -cGauss * s / 24 + cGauss * κ₆ / 240 + (29 / 25) * s * √s`
for every normalized `Chaos3 F` with `s = gaussE d (F ^ 4) - 3 ≤ 1 / 100`. -/
theorem chaos3_l1_sub_cGauss_le_nearGauss {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs100 : gaussE d (F ^ 4) - 3 ≤ 1 / 100) :
    (∫ ω, |eval ω F| ∂(stdGaussian d)) - cGauss
      ≤ -cGauss * (gaussE d (F ^ 4) - 3) / 24
        + cGauss * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) / 240
        + (29 / 25) * (gaussE d (F ^ 4) - 3) * √(gaussE d (F ^ 4) - 3) := by
  set s := gaussE d (F ^ 4) - 3
  set κ6 := gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30
  set α := √(gaussE d (u2P F ^ 2))
  set β := √(gaussE d (u4P F ^ 2))
  set y := β / α
  have hs_pos : 0 < s := (hF.fourth_cumulant_mem hF2).1
  have hα2_nn : 0 ≤ gaussE d (u2P F ^ 2) := by rw [sq]; exact gaussE_mul_self_nonneg _
  have hβ2_nn : 0 ≤ gaussE d (u4P F ^ 2) := by rw [sq]; exact gaussE_mul_self_nonneg _
  have hα_pos : 0 < α := by
    have hk4 := hF.kappa4_eq_u2_u4
    rw [sq F, hF2, one_pow, mul_one] at hk4
    have hu4_le := hF.u4P_sq_le
    dsimp only [s] at hs_pos
    exact Real.sqrt_pos.2 (by linarith)
  have hβ_eq : β = α * y := by dsimp only [y]; field_simp [hα_pos.ne']
  have hy_nn : 0 ≤ y := div_nonneg (Real.sqrt_nonneg _) hα_pos.le
  have hy_hi : y ≤ 8661 / 10000 := by
    have hy2 : y ^ 2 ≤ 3 / 4 := by
      dsimp only [y, α, β]
      rw [div_pow, Real.sq_sqrt hβ2_nn, Real.sq_sqrt hα2_nn, div_le_iff₀ (Real.sqrt_pos.1 hα_pos)]
      linarith [hF.u4P_sq_le]
    have hsq : y ^ 2 ≤ (8661 / 10000 : ℝ) ^ 2 := hy2.trans (by norm_num)
    nlinarith [sq_nonneg ((8661 / 10000 : ℝ) + y)]
  -- Step A: For any `0 < ε ≤ 1 / 262144`, bound `-(1/3) * ∫ steinPhi'Eps ε (F) * uTotP(F)`:
  let Wkl (k l : ℕ) : MvPolynomial (Fin d) ℝ := prodProj F 2 k l + prodProj F 4 k l
  let C_F : ℝ :=
    (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * u2P F)| ∂(stdGaussian d))
    + (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * u4P F)| ∂(stdGaussian d))
    + ∑ k ∈ ({2, 4} : Finset ℕ), ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
        ((cGauss / 18) * 4000000 * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl k l)| ∂(stdGaussian d))
          + (20000 / 27) * ∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl k l)| ∂(stdGaussian d))
  have hbound_eps : ∀ {ε : ℝ}, 0 < ε → ε ≤ 1 / 262144 →
      -(1 / 3) * (∫ ω, steinPhi'Eps ε (eval ω F) * eval ω (uTotP F) ∂(stdGaussian d))
        ≤ -cGauss * ((1 - ε) ^ 12 - ε ^ 12) / 24 * s
          + cGauss * ((1 - ε) ^ 18 - ε ^ 18) / 240 * κ6
          + (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000
          + C_F * √ε := by
    intro ε hε0 hε_hi
    have hab : ε ≤ 1 - ε := by linarith
    -- Swap `∫ ω` and `∫ z` on `steinPhi'Eps`:
    let HM (ω : Fin d → ℝ) (z : ℝ) : ℝ := 6 * z ^ 5 * mehlerE (z ^ 6) (eval ω F) * eval ω (uTotP F)
    have hswapM : ∫ ω, (∫ z in ε..(1 - ε), HM ω z) ∂(stdGaussian d)
        = ∫ z in ε..(1 - ε), (∫ ω, HM ω z ∂(stdGaussian d)) := by
      refine integral_stdGaussian_intervalIntegral_swap hab (1 + uTotP F ^ 2)
        (C₀ := 6 / √ε) ?_ fun ω z hz ↦ ?_
      · have hζ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ clampEps ε p.2 :=
          (continuous_clampEps ε).comp continuous_snd
        exact (((continuous_const.mul (hζ.pow 5)).mul
          (continuous_mehlerE_comp (hζ.pow 6) ((continuous_eval F).comp continuous_fst)
            fun p ↦ one_sub_clampEps_pow6_pos hε0 hab p.2)).mul
          ((continuous_eval (uTotP F)).comp continuous_fst))
      · have hz0 : 0 ≤ z := hε0.le.trans hz.1
        have hz1 : z < 1 := by linarith [hz.2]
        have h1z6 := one_sub_z6_ge_eps hε0 hz
        have he1 : Real.exp (-(z ^ 6 * eval ω F ^ 2) / (2 * (1 - z ^ 6))) ≤ 1 :=
          Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
            (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 6) (sq_nonneg _)))
            (by linarith))
        have hme : |mehlerE (z ^ 6) (eval ω F)| ≤ 1 / √ε := by
          unfold mehlerE
          rw [abs_of_nonneg (by positivity)]
          exact (mul_le_of_le_one_right (by positivity) he1).trans
            (one_div_le_one_div_of_le (Real.sqrt_pos.2 hε0) (Real.sqrt_le_sqrt h1z6))
        have hz5 : |6 * z ^ 5| ≤ 6 := by
          rw [abs_of_nonneg (by positivity)]
          linarith [pow_le_one₀ hz0 hz1.le (n := 5)]
        have hU_b : |eval ω (uTotP F)| ≤ 1 + eval ω (uTotP F) ^ 2 := by
          rw [abs_le]; constructor <;>
            nlinarith [sq_nonneg (eval ω (uTotP F) - 1), sq_nonneg (eval ω (uTotP F) + 1)]
        dsimp only [HM]; rw [abs_mul, abs_mul]
        have h1 := mul_le_mul hz5 hme (abs_nonneg _) (by norm_num)
        have h2 := mul_le_mul h1 hU_b (by positivity) (by positivity)
        refine h2.trans (le_of_eq ?_)
        simp only [map_add, map_one, map_pow]; ring
    have hphi_eq : -(1 / 3) * (∫ ω, steinPhi'Eps ε (eval ω F) * eval ω (uTotP F) ∂(stdGaussian d))
        = (cGauss / 6) * ∫ z in ε..(1 - ε), (∫ ω, HM ω z ∂(stdGaussian d)) := by
      rw [← hswapM, ← integral_const_mul, ← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun ω ↦ ?_)
      dsimp only [HM]
      unfold steinPhi'Eps mehlerE
      have hint_pull : (∫ z in ε..(1 - ε),
            6 * z ^ 5 * ((1 / √(1 - z ^ 6))
              * Real.exp (-(z ^ 6 * eval ω F ^ 2) / (2 * (1 - z ^ 6)))) * eval ω (uTotP F))
          = (∫ z in ε..(1 - ε), (6 * z ^ 5 / √(1 - z ^ 6))
              * Real.exp (-(z ^ 6 * eval ω F ^ 2) / (2 * (1 - z ^ 6)))) * eval ω (uTotP F) := by
        rw [← intervalIntegral.integral_mul_const]
        exact intervalIntegral.integral_congr fun z _ ↦ by ring
      rw [hint_pull]; ring
    -- Expand `HM ω z` via `psiTheta`:
    have hHM_z : ∀ z ∈ Set.uIcc ε (1 - ε),
        (∫ ω, HM ω z ∂(stdGaussian d))
          = (-3 * z ^ 11 * s) + ((9 / 20) * z ^ 17 * κ6)
            + 6 * z ^ 5 * ((∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F) ∂(stdGaussian d))
              + ∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F) ∂(stdGaussian d)) := by
      intro z hz
      rw [Set.uIcc_of_le hab] at hz
      have hz0 : 0 ≤ z := hε0.le.trans hz.1
      have hz1 : z < 1 := by linarith [hz.2]
      have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0 hz1 (by decide)
      have hp_int2 : Integrable (fun ω ↦ psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F))
          (stdGaussian d) :=
        ((polyBoundC1_psiTheta (pow_nonneg hz0 6) hz6_lt1).integrable (u2P F) F).congr
          (Eventually.of_forall fun ω ↦ mul_comm _ _)
      have hp_int4 : Integrable (fun ω ↦ psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F))
          (stdGaussian d) :=
        ((polyBoundC1_psiTheta (pow_nonneg hz0 6) hz6_lt1).integrable (u4P F) F).congr
          (Eventually.of_forall fun ω ↦ mul_comm _ _)
      have hp_int24 : Integrable (fun ω ↦ psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F)
          + psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F)) (stdGaussian d) :=
        hp_int2.add hp_int4
      let Pz : MvPolynomial (Fin d) ℝ :=
        C (6 * z ^ 5) * uTotP F - C (3 * z ^ 11) * ((F ^ 2 - 1) * uTotP F)
          + C ((3 / 4) * z ^ 17) * ((F ^ 4 - 6 * F ^ 2 + 3) * uTotP F)
      have hcongr_ω : (fun ω ↦ HM ω z) = fun ω ↦ eval ω Pz
          + 6 * z ^ 5 * (psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F)
            + psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F)) := by
        ext ω
        dsimp only [HM, Pz]
        have hu := congrArg (eval ω) (uTotP_eq_add F)
        rw [map_add] at hu
        simp only [map_add, map_sub, map_mul, map_pow, map_ofNat, map_one, eval_C]
        rw [hu]; unfold psiTheta; ring
      rw [hcongr_ω, integral_add (integrable_eval Pz) (hp_int24.const_mul _),
        integral_const_mul, integral_add hp_int2 hp_int4, ← gaussE_apply]
      dsimp only [Pz]
      simp only [map_add, map_sub, C_mul_apply, hF.gE_uTotP_zero,
        hF.gE_h2_mul_uTotP hF2, hF.gE_h4_mul_uTotP hF2]
      dsimp only [s, κ6]; ring
    -- Integrate polynomial parts and `psiTheta` parts on `[ε, 1 - ε]`:
    have hi_s : IntervalIntegrable (fun z : ℝ ↦ -3 * z ^ 11 * s) volume ε (1 - ε) :=
      (by fun_prop : Continuous fun z : ℝ ↦ -3 * z ^ 11 * s).intervalIntegrable _ _
    have hi_k6 : IntervalIntegrable (fun z : ℝ ↦ (9 / 20) * z ^ 17 * κ6) volume ε (1 - ε) :=
      (by fun_prop : Continuous fun z : ℝ ↦ (9 / 20) * z ^ 17 * κ6).intervalIntegrable _ _
    have hcont_psi_u : ∀ uk : MvPolynomial (Fin d) ℝ,
        ContinuousOn (fun z : ℝ ↦ 6 * z ^ 5
          * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω uk ∂(stdGaussian d)))
          (Set.Icc ε (1 - ε)) := fun uk ↦ by
      refine (Continuous.continuousOn (f := fun z : ℝ ↦ 6 * (clampEps ε z) ^ 5
          * ∫ ω, psiTheta ((clampEps ε z) ^ 6) (eval ω F) * eval ω uk ∂(stdGaussian d)) ?_).congr
        fun z hz ↦ by dsimp only; rw [clampEps_eq hz]
      have hζ : Continuous (clampEps ε) := continuous_clampEps ε
      refine (continuous_const.mul (hζ.pow 5)).mul ?_
      refine continuous_of_dominated
        (bound := fun ω ↦ (20 / √ε ^ 5) * eval ω ((1 + F ^ 4) * (1 + uk ^ 2))) ?_ ?_ ?_ ?_
      · intro z
        exact ((continuous_psiTheta_comp continuous_const (continuous_eval F)
          fun _ ↦ one_sub_clampEps_pow6_pos hε0 hab z).mul
            (continuous_eval uk)).aestronglyMeasurable
      · intro z
        have hzI := clampEps_mem hab z
        have hz0 : 0 ≤ clampEps ε z := hε0.le.trans hzI.1
        have hz1 : clampEps ε z < 1 := by linarith [hzI.2]
        have h1z6 := one_sub_z6_ge_eps hε0 hzI
        exact Eventually.of_forall fun ω ↦ by
          rw [Real.norm_eq_abs, abs_mul]
          have hp := (polyBoundC1_psiTheta (pow_nonneg hz0 6)
            (pow_lt_one₀ hz0 hz1 (by decide))).bound (eval ω F)
          rw [show (2 * 2 : ℕ) = 4 from rfl] at hp
          have hs5 : 20 / √(1 - (clampEps ε z) ^ 6) ^ 5 ≤ 20 / √ε ^ 5 :=
            div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 5)
              (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z6) 5)
          have huk_b : |eval ω uk| ≤ 1 + eval ω uk ^ 2 := by
            rw [abs_le]; constructor <;>
              nlinarith [sq_nonneg (eval ω uk - 1), sq_nonneg (eval ω uk + 1)]
          have hy4_nn : 0 ≤ eval ω F ^ 4 := Even.pow_nonneg (by decide) _
          have hm := mul_le_mul (hp.trans (mul_le_mul_of_nonneg_right hs5 (by positivity)))
            huk_b (abs_nonneg _) (by positivity)
          refine hm.trans (le_of_eq ?_)
          simp only [map_mul, map_add, map_one, map_pow]; ring
      · exact (integrable_eval ((1 + F ^ 4) * (1 + uk ^ 2))).const_mul _
      · exact Eventually.of_forall fun ω ↦
          (continuous_psiTheta_comp (hζ.pow 6) continuous_const
            (one_sub_clampEps_pow6_pos hε0 hab)).mul continuous_const
    have hi_psi2 := (hcont_psi_u (u2P F)).intervalIntegrable_of_Icc (μ := volume) hab
    have hi_psi4 := (hcont_psi_u (u4P F)).intervalIntegrable_of_Icc (μ := volume) hab
    have hint_s : ∫ z in ε..(1 - ε), (-3 * z ^ 11 * s) = -(((1 - ε) ^ 12 - ε ^ 12) / 4) * s := by
      have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
        (f := fun z : ℝ ↦ -(z ^ 12 / 4) * s)
        (fun z _ ↦ (((hasDerivAt_pow 12 z).div_const 4).neg.mul_const s).congr_deriv
          (by push_cast; ring)) hi_s
      rw [h]; ring
    have hint_k6 : ∫ z in ε..(1 - ε), ((9 / 20) * z ^ 17 * κ6)
        = (((1 - ε) ^ 18 - ε ^ 18) / 40) * κ6 := by
      have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
        (f := fun z : ℝ ↦ (z ^ 18 / 40) * κ6)
        (fun z _ ↦ (((hasDerivAt_pow 18 z).div_const 40).mul_const κ6).congr_deriv
          (by push_cast; ring)) hi_k6
      rw [h]; ring
    have hHM_split : (∫ z in ε..(1 - ε), (∫ ω, HM ω z ∂(stdGaussian d)))
        = -(((1 - ε) ^ 12 - ε ^ 12) / 4) * s + (((1 - ε) ^ 18 - ε ^ 18) / 40) * κ6
          + (∫ z in ε..(1 - ε), 6 * z ^ 5
              * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F) ∂(stdGaussian d)))
          + ∫ z in ε..(1 - ε), 6 * z ^ 5
              * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F) ∂(stdGaussian d)) := by
      have hHM_z' : ∀ z ∈ Set.uIcc ε (1 - ε),
          ∫ ω, HM ω z ∂(stdGaussian d)
            = (-3 * z ^ 11 * s + (9 / 20) * z ^ 17 * κ6)
              + (6 * z ^ 5 * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F) ∂(stdGaussian d))
                + 6 * z ^ 5
                  * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F) ∂(stdGaussian d))) :=
        fun z hz ↦ by rw [hHM_z z hz]; ring
      rw [intervalIntegral.integral_congr hHM_z',
        intervalIntegral.integral_add (hi_s.add hi_k6) (hi_psi2.add hi_psi4),
        intervalIntegral.integral_add hi_s hi_k6,
        intervalIntegral.integral_add hi_psi2 hi_psi4, hint_s, hint_k6]
      ring
    -- Sum `k = 2` and `k = 4` and match `nearGaussP5Scaled` and `C_F`:
    have sum_modes5 : ∀ f : ℕ → ℝ,
        ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), f l = f 0 + f 2 + f 4 + f 6 + f 8 := fun f ↦ by
      rw [Finset.sum_insert (by decide), Finset.sum_insert (by decide),
        Finset.sum_insert (by decide), Finset.sum_insert (by decide), Finset.sum_singleton]
      ring
    have sum_modes2 : ∀ f : ℕ → ℝ,
        ∑ k ∈ ({2, 4} : Finset ℕ), f k = f 2 + f 4 := fun f ↦ by
      rw [Finset.sum_insert (by decide), Finset.sum_singleton]
    have hk2 : (cGauss / 6) * (∫ z in ε..(1 - ε), 6 * z ^ 5
          * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u2P F) ∂(stdGaussian d)))
        ≤ (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * u2P F)| ∂(stdGaussian d)) * √ε
          + ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
              (α ^ 3 * evalInt (nearGaussP5Term 2 l) y / (27 * 2500000000000)
                + ((cGauss / 18) * 4000000
                    * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl 2 l)| ∂(stdGaussian d))
                  + (20000 / 27)
                    * (∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl 2 l)| ∂(stdGaussian d)))
                  * √ε) := by
      simpa only [↓reduceIte] using step12_mode_upper hF hF2 hs100 (Or.inl rfl) hε0 hε_hi
    have hk4 : (cGauss / 6) * (∫ z in ε..(1 - ε), 6 * z ^ 5
          * (∫ ω, psiTheta (z ^ 6) (eval ω F) * eval ω (u4P F) ∂(stdGaussian d)))
        ≤ (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * u4P F)| ∂(stdGaussian d)) * √ε
          + ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
              (α ^ 3 * evalInt (nearGaussP5Term 4 l) y / (27 * 2500000000000)
                + ((cGauss / 18) * 4000000
                    * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl 4 l)| ∂(stdGaussian d))
                  + (20000 / 27)
                    * (∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl 4 l)| ∂(stdGaussian d)))
                  * √ε) := by
      simpa only [show ¬ (4 = 2) by decide, ↓reduceIte] using
        step12_mode_upper hF hF2 hs100 (Or.inr rfl) hε0 hε_hi
    have hp5_sum : (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
          α ^ 3 * evalInt (nearGaussP5Term 2 l) y / (27 * 2500000000000))
        + (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
          α ^ 3 * evalInt (nearGaussP5Term 4 l) y / (27 * 2500000000000))
        = (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000 := by
      rw [sum_modes5, sum_modes5]
      unfold nearGaussP5Scaled
      simp only [evalInt_add]
      ring
    have hCF_eq : (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * u2P F)| ∂(stdGaussian d)) * √ε
        + (cGauss / 6) * 5200 * (∫ ω, |eval ω ((1 + F ^ 6) * u4P F)| ∂(stdGaussian d)) * √ε
        + ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            ((cGauss / 18) * 4000000 * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl 2 l)| ∂(stdGaussian d))
              + (20000 / 27)
                * ∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl 2 l)| ∂(stdGaussian d)) * √ε
        + ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            ((cGauss / 18) * 4000000 * (∫ ω, |eval ω ((1 + F ^ 4) * Wkl 4 l)| ∂(stdGaussian d))
              + (20000 / 27)
                * ∫ ω, |eval ω ((1 + F ^ 2) * uTotP F * Wkl 4 l)| ∂(stdGaussian d)) * √ε
        = C_F * √ε := by
      dsimp only [C_F]
      rw [sum_modes2, sum_modes5, sum_modes5, sum_modes5, sum_modes5]
      ring
    rw [Finset.sum_add_distrib] at hk2 hk4
    rw [hphi_eq, hHM_split]
    linarith [hk2, hk4, hp5_sum, hCF_eq]
  -- Step B: Let `N → ∞` along `ε_N = 1 / (N + 262144)`:
  set εN : ℕ → ℝ := fun N ↦ 1 / ((N : ℝ) + 262144)
  have hεN_tend0 : Tendsto εN atTop (nhds 0) := by
    have h1 : Tendsto (fun N : ℕ ↦ (N : ℝ) + 262144) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    simpa [εN, one_div, Function.comp_def] using tendsto_inv_atTop_zero.comp h1
  have hrhs_tend : Tendsto (fun N : ℕ ↦
        -cGauss * ((1 - εN N) ^ 12 - (εN N) ^ 12) / 24 * s
          + cGauss * ((1 - εN N) ^ 18 - (εN N) ^ 18) / 240 * κ6
          + (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000
          + C_F * √(εN N))
      atTop (nhds (-cGauss * s / 24 + cGauss * κ6 / 240
        + (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000)) := by
    let gLim (u : ℝ) : ℝ :=
      -cGauss * ((1 - u) ^ 12 - u ^ 12) / 24 * s
        + cGauss * ((1 - u) ^ 18 - u ^ 18) / 240 * κ6
        + (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000
        + C_F * √u
    have hg_cont : Continuous gLim := by dsimp only [gLim]; fun_prop
    have hg0 : gLim 0 = -cGauss * s / 24 + cGauss * κ6 / 240
        + (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000 := by
      dsimp only [gLim]; norm_num; ring
    rw [← hg0]
    exact (hg_cont.tendsto 0).comp hεN_tend0
  have hlim_le := le_of_tendsto_of_tendsto (chaos3_l1_sub_cGauss_tendsto hF hF2) hrhs_tend
    (Eventually.of_forall fun N ↦ hbound_eps (by positivity) (by
      rw [div_le_div_iff₀ (by positivity) (by norm_num)]
      linarith [Nat.cast_nonneg (α := ℝ) N]))
  -- Step C: Bound `(1/27) * α^3 * evalInt nearGaussP5Scaled y / 2500000000000 ≤ (29/25) * s * √s`
  -- via `segRatStrictOK_sound` on `checkNearGaussPolyAndThresholds_ok`:
  have hp5_bound : (1 / 27) * α ^ 3 * evalInt nearGaussP5Scaled y / 2500000000000
      ≤ (29 / 25) * s * √s := by
    have hchk := checkNearGaussPolyAndThresholds_ok
    unfold checkNearGaussPolyAndThresholds at hchk
    dsimp only at hchk
    simp only [Bool.and_eq_true] at hchk
    have hbern := segRatStrictOK_sound hchk.1.1.2
      (by norm_num; exact hy_nn) (by norm_num; exact hy_hi)
    rw [evalInt_sub, evalInt_scale, evalInt_mul] at hbern
    have hpoly6 : evalInt [1, 0, 6, 0, 12, 0, 8] y = 8 * (1 / 2 + y ^ 2) ^ 3 := by
      simp [evalInt]; ring
    rw [hpoly6] at hbern
    have hlhs_scale : ((729 * 841 * ((2500000000000 * 2500000000000) / 5000) : Int) : ℝ) * 8
        = ((27 * 29 / 25 : ℝ) * 2500000000000) ^ 2 := by norm_num
    have hsq_lt : (evalInt nearGaussP5Scaled y) ^ 2
        < ((27 * 29 / 25 : ℝ) * 2500000000000) ^ 2 * (1 / 2 + y ^ 2) ^ 3 := by
      have : ((729 * 841 * ((2500000000000 * 2500000000000) / 5000) : Int) : ℝ)
            * (8 * (1 / 2 + y ^ 2) ^ 3)
          = ((27 * 29 / 25 : ℝ) * 2500000000000) ^ 2 * (1 / 2 + y ^ 2) ^ 3 := by
        rw [← mul_assoc, hlhs_scale]
      linarith [sq (evalInt nearGaussP5Scaled y)]
    have hs_eq : s = α ^ 2 * (1 / 2 + y ^ 2) := by
      have hk4 := hF.kappa4_eq_u2_u4
      rw [sq F, hF2, one_pow, mul_one,
        show gaussE d (u2P F ^ 2) = α ^ 2 from (Real.sq_sqrt hα2_nn).symm,
        show gaussE d (u4P F ^ 2) = β ^ 2 from (Real.sq_sqrt hβ2_nn).symm, hβ_eq] at hk4
      dsimp only [s]; linear_combination hk4
    have hs3_eq : α ^ 6 * (1 / 2 + y ^ 2) ^ 3 = (s * √s) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hs_pos.le, hs_eq]; ring
    have hmul_α6 := mul_lt_mul_of_pos_left hsq_lt (pow_pos hα_pos 6)
    have hrhs_sq : α ^ 6 * (((27 * 29 / 25 : ℝ) * 2500000000000) ^ 2 * (1 / 2 + y ^ 2) ^ 3)
        = ((27 * 29 / 25 : ℝ) * 2500000000000 * (s * √s)) ^ 2 := by
      calc α ^ 6 * (((27 * 29 / 25 : ℝ) * 2500000000000) ^ 2 * (1 / 2 + y ^ 2) ^ 3)
          = ((27 * 29 / 25 : ℝ) * 2500000000000) ^ 2 * (α ^ 6 * (1 / 2 + y ^ 2) ^ 3) := by ring
        _ = ((27 * 29 / 25 : ℝ) * 2500000000000 * (s * √s)) ^ 2 := by rw [hs3_eq]; ring
    have hlhs_sq : α ^ 6 * (evalInt nearGaussP5Scaled y) ^ 2
        = (α ^ 3 * evalInt nearGaussP5Scaled y) ^ 2 := by ring
    rw [hlhs_sq, hrhs_sq] at hmul_α6
    have hrhs_nn : 0 ≤ (27 * 29 / 25 : ℝ) * 2500000000000 * (s * √s) := by positivity
    have hle_prod : α ^ 3 * evalInt nearGaussP5Scaled y
        ≤ (27 * 29 / 25 : ℝ) * 2500000000000 * (s * √s) := by
      nlinarith [sq_nonneg ((27 * 29 / 25 : ℝ) * 2500000000000 * (s * √s)
        + α ^ 3 * evalInt nearGaussP5Scaled y)]
    linarith
  linarith

/-- **Near-Gaussian linear-slope bound on `(0, 1 / 6920]`**: every normalized `F ∈ V₃(ℝᵈ)`
(`Chaos3 F`, `gaussE d (F * F) = 1`) with `s = gaussE d (F ^ 4) - 3 ≤ 1 / 6920` satisfies
`∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / π) * (1 - s / 48)`. -/
theorem chaos3_l1_le_nearGauss_slope {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs : gaussE d (F ^ 4) - 3 ≤ 1 / 6920) :
    ∫ x, |eval x F| ∂(stdGaussian d)
      ≤ √(2 / Real.pi) * (1 - (gaussE d (F ^ 4) - 3) / 48) := by
  set s := gaussE d (F ^ 4) - 3
  have hs_pos : 0 < s := (hF.fourth_cumulant_mem hF2).1
  have hmain := chaos3_l1_sub_cGauss_le_nearGauss hF hF2 (by linarith)
  have hw6 := hF.wick6_le_67 (gaussE_isGaussianExpectation d)
  rw [sq F, hF2] at hw6; norm_num at hw6
  have hc_pos : 0 < cGauss := cGauss_pos
  have hc_gt : (nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ) < cGauss := cGauss_gt
  have hc_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := cGauss_lt
  have hchk := checkNearGaussPolyAndThresholds_ok
  unfold checkNearGaussPolyAndThresholds at hchk
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hchk
  have hthresh : ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ) ^ 2
      < 6920 * ((25 * nearGaussCLo : Int) : ℝ) ^ 2 := by
    exact_mod_cast hchk.2
  set c32 := ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ)
    / (1200 * (nearGaussScale8 : ℝ))
  set c48 := ((25 * nearGaussCLo : Int) : ℝ) / (1200 * (nearGaussScale8 : ℝ))
  have hc48_lt : c48 < cGauss / 48 := by
    dsimp only [c48]; unfold nearGaussCLo nearGaussScale8 at hc_gt ⊢; push_cast; linarith
  have hc32_ge : cGauss * (67 / 240) + 29 / 25 ≤ c32 := by
    dsimp only [c32]; unfold nearGaussCHi nearGaussScale8 at hc_lt ⊢; push_cast; linarith
  have hk6_le : cGauss * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) / 240
        + (29 / 25) * s * √s
      ≤ c32 * (s * √s) := by
    have h1 : cGauss * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) / 240
        ≤ (cGauss * (67 / 240)) * (s * √s) := by
      have hm := mul_le_mul_of_nonneg_left hw6 (div_nonneg hc_pos.le (by norm_num : (0 : ℝ) ≤ 240))
      linarith
    have h2 := mul_le_mul_of_nonneg_right hc32_ge (by positivity : 0 ≤ s * √s)
    linarith
  have hs_sqrt : c32 * √s < c48 := by
    have hden_pos : (0 : ℝ) < 1200 * (nearGaussScale8 : ℝ) := by
      unfold nearGaussScale8; norm_num
    have hc48_pos : 0 < c48 := by
      dsimp only [c48]; unfold nearGaussCLo nearGaussScale8; norm_num
    have hsq : (c32 * √s) ^ 2 < c48 ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hs_pos.le]
      dsimp only [c32, c48]
      rw [div_pow, div_pow, div_mul_eq_mul_div]
      simp only [div_eq_mul_inv]
      refine mul_lt_mul_of_pos_right ?_ (inv_pos.2 (sq_pos_of_pos hden_pos))
      have hle_s : ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ) ^ 2 * s
          ≤ ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ) ^ 2 * (1 / 6920) :=
        mul_le_mul_of_nonneg_left hs (sq_nonneg _)
      linarith
    nlinarith [sq_nonneg (c48 + c32 * √s)]
  have hrem_lt : c32 * (s * √s) < (cGauss / 48) * s := by
    have h1 : (c32 * √s) * s < (cGauss / 48) * s :=
      mul_lt_mul_of_pos_right (hs_sqrt.trans hc48_lt) hs_pos
    linarith
  change ∫ x, |eval x F| ∂(stdGaussian d) ≤ cGauss * (1 - s / 48)
  linarith

/-- **Sharp near-Gaussian strict inequality on `(0, 1 / 1730]`**: every normalized `F ∈ V₃(ℝᵈ)`
(`Chaos3 F`, `gaussE d (F * F) = 1`) with `s = gaussE d (F ^ 4) - 3 ≤ 1 / 1730` satisfies
`∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π)`. -/
theorem chaos3_l1_lt_sqrt_two_div_pi_of_s_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs : gaussE d (F ^ 4) - 3 ≤ 1 / 1730) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  set s := gaussE d (F ^ 4) - 3
  have hs_pos : 0 < s := (hF.fourth_cumulant_mem hF2).1
  have hmain := chaos3_l1_sub_cGauss_le_nearGauss hF hF2 (by linarith)
  have hw6 := hF.wick6_le_67 (gaussE_isGaussianExpectation d)
  rw [sq F, hF2] at hw6; norm_num at hw6
  have hc_pos : 0 < cGauss := cGauss_pos
  have hc_gt : (nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ) < cGauss := cGauss_gt
  have hc_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := cGauss_lt
  have hchk := checkNearGaussPolyAndThresholds_ok
  unfold checkNearGaussPolyAndThresholds at hchk
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hchk
  have hthresh : ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ) ^ 2
      < 1730 * ((50 * nearGaussCLo : Int) : ℝ) ^ 2 := by
    exact_mod_cast hchk.1.2
  set c32 := ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ)
    / (1200 * (nearGaussScale8 : ℝ))
  set c24 := ((50 * nearGaussCLo : Int) : ℝ) / (1200 * (nearGaussScale8 : ℝ))
  have hc24_lt : c24 < cGauss / 24 := by
    dsimp only [c24]; unfold nearGaussCLo nearGaussScale8 at hc_gt ⊢; push_cast; linarith
  have hc32_ge : cGauss * (67 / 240) + 29 / 25 ≤ c32 := by
    dsimp only [c32]; unfold nearGaussCHi nearGaussScale8 at hc_lt ⊢; push_cast; linarith
  have hk6_le : cGauss * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) / 240
        + (29 / 25) * s * √s
      ≤ c32 * (s * √s) := by
    have h1 : cGauss * (gaussE d (F ^ 6) - 15 * gaussE d (F ^ 4) + 30) / 240
        ≤ (cGauss * (67 / 240)) * (s * √s) := by
      have hm := mul_le_mul_of_nonneg_left hw6 (div_nonneg hc_pos.le (by norm_num : (0 : ℝ) ≤ 240))
      linarith
    have h2 := mul_le_mul_of_nonneg_right hc32_ge (by positivity : 0 ≤ s * √s)
    linarith
  have hs_sqrt : c32 * √s < c24 := by
    have hden_pos : (0 : ℝ) < 1200 * (nearGaussScale8 : ℝ) := by
      unfold nearGaussScale8; norm_num
    have hc24_pos : 0 < c24 := by
      dsimp only [c24]; unfold nearGaussCLo nearGaussScale8; norm_num
    have hsq : (c32 * √s) ^ 2 < c24 ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hs_pos.le]
      dsimp only [c32, c24]
      rw [div_pow, div_pow, div_mul_eq_mul_div]
      simp only [div_eq_mul_inv]
      refine mul_lt_mul_of_pos_right ?_ (inv_pos.2 (sq_pos_of_pos hden_pos))
      have hle_s : ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ) ^ 2 * s
          ≤ ((335 * nearGaussCHi + 1392 * nearGaussScale8 : Int) : ℝ) ^ 2 * (1 / 1730) :=
        mul_le_mul_of_nonneg_left hs (sq_nonneg _)
      linarith
    nlinarith [sq_nonneg (c24 + c32 * √s)]
  have hrem_lt : c32 * (s * √s) < (cGauss / 24) * s := by
    have h1 : (c32 * √s) * s < (cGauss / 24) * s :=
      mul_lt_mul_of_pos_right (hs_sqrt.trans hc24_lt) hs_pos
    linarith
  change ∫ x, |eval x F| ∂(stdGaussian d) < cGauss
  linarith

end

end Grothe.Chaos.Third
