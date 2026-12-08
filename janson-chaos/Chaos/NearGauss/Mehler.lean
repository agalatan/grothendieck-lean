import Chaos.Core.Stein
import Chaos.NearGauss.Kernel1D

/-!
# Mehler remainders for the two-step Stein resolvent

The cubic and quartic resolvents use the same functions of the variance parameter `θ`.
Their derivatives, polynomial growth bounds and small-`θ` estimates hold before the
degree-specific substitutions `θ = z⁶` and `θ = z⁸`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset Filter MeasureTheory Real Set Chaos.Core
open scoped Topology

namespace Chaos.NearGauss.Mehler

set_option Elab.async false

noncomputable section

lemma hda_id (x : ℝ) : HasDerivAt (fun u : ℝ ↦ u) 1 x := hasDerivAt_id' x
lemma hda_const (c x : ℝ) : HasDerivAt (fun _ : ℝ ↦ c) 0 x := hasDerivAt_const x c
lemma hda_pow (n : ℕ) (x : ℝ) :
    HasDerivAt (fun u : ℝ ↦ u ^ n) ((n : ℝ) * x ^ (n - 1)) x := hasDerivAt_pow n x
lemma hda_neg {f : ℝ → ℝ} {f' x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun u ↦ -f u) (-f') x := h.neg
lemma hda_add {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u + g u) (f' + g') x := hf.add hg
lemma hda_sub {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u - g u) (f' - g') x := hf.sub hg
lemma hda_mul {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u * g u) (f' * g x + f x * g') x := hf.mul hg
lemma hda_div {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) (hg0 : g x ≠ 0) :
    HasDerivAt (fun u ↦ f u / g u) ((f' * g x - f x * g') / g x ^ 2) x := hf.div hg hg0

/-- Fourth Hermite-Gaussian profile `h₄(u) = (u² - 6 u + 3) exp(-u / 2)`. -/
def h4Hermite (u : ℝ) : ℝ :=
  (u ^ 2 - 6 * u + 3) * Real.exp (-u / 2)

/-- Mehler Gaussian scale-mixture kernel `E_θ(x) = (1 - θ)^{-1/2} exp(-θ x² / (2(1 - θ)))`. -/
def mehlerE (θ x : ℝ) : ℝ :=
  (1 / √(1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))

/-- Rank-`≥ 6` Mehler remainder `ψ_θ(x) = E_θ(x) - 1 + (θ/2)(x² - 1) - (θ²/8)(x⁴ - 6 x² + 3)`. -/
def psiTheta (θ x : ℝ) : ℝ :=
  mehlerE θ x - 1 + (θ / 2) * (x ^ 2 - 1) - (θ ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3)

/-- First `x`-derivative `∂_x ψ_θ(x)`. -/
def psiTheta' (θ x : ℝ) : ℝ :=
  -(θ * x / (1 - θ)) * mehlerE θ x + θ * x - (θ ^ 2 / 2) * (x ^ 3 - 3 * x)

/-- Scaled second `x`-derivative `χ_θ(x) = θ⁻¹ ∂_x² ψ_θ(x)`. -/
def chiTheta (θ x : ℝ) : ℝ :=
  (1 / √(1 - θ) ^ 3) * (θ * x ^ 2 / (1 - θ) - 1)
    * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) + 1 - (3 / 2) * θ * (x ^ 2 - 1)

/-- First `x`-derivative `∂_x χ_θ(x)`. -/
def chiTheta' (θ x : ℝ) : ℝ :=
  (1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - θ * x ^ 2 / (1 - θ))
    * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) - 3 * θ * x

/-- Second `x`-derivative `∂_x² χ_θ(x) = θ ((1 - θ)^{-5/2} h₄(θ x² / (1 - θ)) - 3)`. -/
def chiTheta'' (θ x : ℝ) : ℝ :=
  θ * ((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3)

lemma exp_ge_quad {t : ℝ} (ht : 0 ≤ t) : 1 + t + t ^ 2 / 2 ≤ Real.exp t := by
  have hd : ∀ u : ℝ, HasDerivAt (fun v ↦ Real.exp v - (1 + v + v ^ 2 / 2))
      (Real.exp u - (1 + u)) u := fun u ↦ by
    have hq : HasDerivAt (fun v : ℝ ↦ 1 + v + v ^ 2 / 2) (1 + u) u :=
      (hda_add (hda_add (hda_const 1 u) (hda_id u))
        ((hda_pow 2 u).div_const 2)).congr_deriv (by push_cast; ring)
    exact hda_sub (Real.hasDerivAt_exp u) hq
  have hcont : Continuous (fun u : ℝ ↦ Real.exp u - (1 + u)) := by fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := t)
    (f := fun v : ℝ ↦ Real.exp v - (1 + v + v ^ 2 / 2))
    (fun u _ ↦ hd u) (hcont.intervalIntegrable 0 t)
  have hnn : 0 ≤ ∫ u in (0 : ℝ)..t, (Real.exp u - (1 + u)) := by
    rw [intervalIntegral.integral_of_le ht]
    exact setIntegral_nonneg measurableSet_Ioc fun u _ ↦
      sub_nonneg.2 (by linarith [Real.add_one_le_exp u])
  simp only [Real.exp_zero, sq, mul_zero, zero_div, add_zero, sub_self, sub_zero] at hftc
  linarith only [hftc, hnn]

lemma mul_exp_neg_half_le {u : ℝ} (hu : 0 ≤ u) : u * Real.exp (-u / 2) ≤ 2 := by
  have h1 := exp_ge_quad (by linarith : 0 ≤ u / 2)
  have hinv : Real.exp (-u / 2) * Real.exp (u / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  have h2 : u ≤ 2 * Real.exp (u / 2) := by nlinarith [sq_nonneg u]
  calc u * Real.exp (-u / 2)
      ≤ (2 * Real.exp (u / 2)) * Real.exp (-u / 2) :=
        mul_le_mul_of_nonneg_right h2 (Real.exp_pos _).le
    _ = 2 * (Real.exp (-u / 2) * Real.exp (u / 2)) := by ring
    _ = 2 := by rw [hinv, mul_one]

lemma sq_mul_exp_neg_half_le {u : ℝ} (hu : 0 ≤ u) : u ^ 2 * Real.exp (-u / 2) ≤ 8 := by
  have h1 := exp_ge_quad (by linarith : 0 ≤ u / 2)
  have hinv : Real.exp (-u / 2) * Real.exp (u / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  have h2 : u ^ 2 ≤ 8 * Real.exp (u / 2) := by nlinarith
  calc u ^ 2 * Real.exp (-u / 2)
      ≤ (8 * Real.exp (u / 2)) * Real.exp (-u / 2) :=
        mul_le_mul_of_nonneg_right h2 (Real.exp_pos _).le
    _ = 8 * (Real.exp (-u / 2) * Real.exp (u / 2)) := by ring
    _ = 8 := by rw [hinv, mul_one]

lemma abs_h4Hermite_le {u : ℝ} (hu : 0 ≤ u) : |h4Hermite u| ≤ 23 := by
  unfold h4Hermite
  have he_le : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
  have he_nn : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
  have h1 := mul_exp_neg_half_le hu
  have h2 := sq_mul_exp_neg_half_le hu
  have hexp : (u ^ 2 - 6 * u + 3) * Real.exp (-u / 2)
      = u ^ 2 * Real.exp (-u / 2) - 6 * (u * Real.exp (-u / 2)) + 3 * Real.exp (-u / 2) := by
    ring
  rw [hexp, abs_le]
  constructor <;> nlinarith [mul_nonneg hu he_nn, mul_nonneg (sq_nonneg u) he_nn]

lemma abs_h4Hermite_sub_three_le {u : ℝ} (hu : 0 ≤ u) : |h4Hermite u - 3| ≤ 22 * u := by
  have hd : ∀ t : ℝ, HasDerivAt h4Hermite
      ((-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)) t := fun t ↦ by
    unfold h4Hermite
    have hp : HasDerivAt (fun v : ℝ ↦ v ^ 2 - 6 * v + 3) (2 * t - 6) t :=
      (hda_add (hda_sub (hda_pow 2 t) ((hda_id t).const_mul 6))
        (hda_const 3 t)).congr_deriv (by push_cast; ring)
    have he : HasDerivAt (fun v : ℝ ↦ Real.exp (-v / 2)) (-1 / 2 * Real.exp (-t / 2)) t := by
      have hlin : HasDerivAt (fun v : ℝ ↦ -v / 2) (-1 / 2) t :=
        ((hda_neg (hda_id t)).div_const 2).congr_deriv (by ring)
      exact hlin.exp.congr_deriv (by ring)
    exact (hp.mul he).congr_deriv (by ring)
  have hcont : Continuous (fun t : ℝ ↦ (-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)) := by
    fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := u)
    (f := h4Hermite) (fun t _ ↦ hd t) (hcont.intervalIntegrable 0 u)
  have h0 : h4Hermite 0 = 3 := by simp [h4Hermite]
  rw [h0] at hftc
  rw [← hftc]
  have hb : ∀ t ∈ Set.uIoc 0 u,
      ‖(-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)‖ ≤ 22 := fun t ht ↦ by
    rw [Set.uIoc_of_le hu] at ht
    have ht0 : 0 ≤ t := ht.1.le
    have he_le : Real.exp (-t / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    have he_nn : 0 ≤ Real.exp (-t / 2) := (Real.exp_pos _).le
    have h1 := mul_exp_neg_half_le ht0
    have h2 := sq_mul_exp_neg_half_le ht0
    rw [Real.norm_eq_abs]
    have hexp : (-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)
        = -(1 / 2) * (t ^ 2 * Real.exp (-t / 2)) + 5 * (t * Real.exp (-t / 2))
          - (15 / 2) * Real.exp (-t / 2) := by ring
    rw [hexp, abs_le]
    constructor <;> nlinarith [mul_nonneg ht0 he_nn, mul_nonneg (sq_nonneg t) he_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb
  simpa [Real.norm_eq_abs, sub_zero, abs_of_nonneg hu] using hnorm

lemma abs_three_sub_exp_sub_three_le {u : ℝ} (hu : 0 ≤ u) :
    |(3 - u) * Real.exp (-u / 2) - 3| ≤ 4 * u := by
  let g (t : ℝ) : ℝ := (3 - t) * Real.exp (-t / 2)
  have hd : ∀ t : ℝ, HasDerivAt g ((t / 2 - 5 / 2) * Real.exp (-t / 2)) t := fun t ↦ by
    dsimp only [g]
    have hp : HasDerivAt (fun v : ℝ ↦ 3 - v) (-1) t :=
      (hda_sub (hda_const 3 t) (hda_id t)).congr_deriv (by ring)
    have he : HasDerivAt (fun v : ℝ ↦ Real.exp (-v / 2)) (-1 / 2 * Real.exp (-t / 2)) t := by
      have hlin : HasDerivAt (fun v : ℝ ↦ -v / 2) (-1 / 2) t :=
        ((hda_neg (hda_id t)).div_const 2).congr_deriv (by ring)
      exact hlin.exp.congr_deriv (by ring)
    exact (hp.mul he).congr_deriv (by ring)
  have hcont : Continuous (fun t : ℝ ↦ (t / 2 - 5 / 2) * Real.exp (-t / 2)) := by fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := u)
    (f := g) (fun t _ ↦ hd t) (hcont.intervalIntegrable 0 u)
  have h0 : g 0 = 3 := by simp [g]
  rw [h0] at hftc
  change |g u - 3| ≤ 4 * u
  rw [← hftc]
  have hb : ∀ t ∈ Set.uIoc 0 u, ‖(t / 2 - 5 / 2) * Real.exp (-t / 2)‖ ≤ 4 := fun t ht ↦ by
    rw [Set.uIoc_of_le hu] at ht
    have ht0 : 0 ≤ t := ht.1.le
    have he_le : Real.exp (-t / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    have he_nn : 0 ≤ Real.exp (-t / 2) := (Real.exp_pos _).le
    have h1 := mul_exp_neg_half_le ht0
    rw [Real.norm_eq_abs]
    have hexp : (t / 2 - 5 / 2) * Real.exp (-t / 2)
        = (1 / 2) * (t * Real.exp (-t / 2)) - (5 / 2) * Real.exp (-t / 2) := by ring
    rw [hexp, abs_le]
    constructor <;> nlinarith [mul_nonneg ht0 he_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb
  simpa [Real.norm_eq_abs, sub_zero, abs_of_nonneg hu] using hnorm

lemma hasDerivAt_mehlerE_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (mehlerE θ) (-(θ * x / (1 - θ)) * mehlerE θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  unfold mehlerE
  have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
      (-(θ * x / (1 - θ))) x :=
    ((hda_neg ((hda_pow 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
      (by field_simp [h1θ.ne']; push_cast; ring)
  exact (hq.exp.const_mul (1 / √(1 - θ))).congr_deriv (by ring)

lemma hasDerivAt_psiTheta_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (psiTheta θ) (psiTheta' θ x) x := by
  unfold psiTheta psiTheta'
  have hm := hasDerivAt_mehlerE_x hθ1 x
  have hp2 : HasDerivAt (fun y : ℝ ↦ (θ / 2) * (y ^ 2 - 1)) (θ * x) x :=
    ((hda_sub (hda_pow 2 x) (hda_const 1 x)).const_mul (θ / 2)).congr_deriv (by push_cast; ring)
  have hp4 : HasDerivAt (fun y : ℝ ↦ (θ ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3))
      ((θ ^ 2 / 2) * (x ^ 3 - 3 * x)) x :=
    ((hda_add (hda_sub (hda_pow 4 x) ((hda_pow 2 x).const_mul 6))
      (hda_const 3 x)).const_mul (θ ^ 2 / 8)).congr_deriv (by push_cast; ring)
  exact (hda_sub (hda_add (hda_sub hm (hda_const 1 x)) hp2) hp4).congr_deriv (by ring)

lemma hasDerivAt_psiTheta'_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (psiTheta' θ) (θ * chiTheta θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hsq : √(1 - θ) ≠ 0 := (Real.sqrt_pos.2 h1θ).ne'
  obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows h1θ.le
  unfold psiTheta' chiTheta
  have hfac : HasDerivAt (fun y : ℝ ↦ -(θ * y / (1 - θ))) (-(θ / (1 - θ))) x :=
    (hda_neg (((hda_id x).const_mul θ).div_const (1 - θ))).congr_deriv (by ring)
  have hm := hasDerivAt_mehlerE_x hθ1 x
  have hp1 : HasDerivAt (fun y : ℝ ↦ θ * y) θ x :=
    ((hda_id x).const_mul θ).congr_deriv (by ring)
  have hp3 : HasDerivAt (fun y : ℝ ↦ (θ ^ 2 / 2) * (y ^ 3 - 3 * y))
      ((3 / 2) * θ ^ 2 * (x ^ 2 - 1)) x :=
    ((hda_sub (hda_pow 3 x) ((hda_id x).const_mul 3)).const_mul (θ ^ 2 / 2)).congr_deriv
      (by push_cast; ring)
  refine (hda_sub (hda_add (hfac.mul hm) hp1) hp3).congr_deriv ?_
  unfold mehlerE
  rw [hs3]
  field_simp [h1θ.ne', hsq]
  ring

lemma hasDerivAt_chiTheta_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (chiTheta θ) (chiTheta' θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  unfold chiTheta chiTheta'
  have hp : HasDerivAt (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y ^ 2 / (1 - θ) - 1))
      ((1 / √(1 - θ) ^ 3) * (2 * θ * x / (1 - θ))) x :=
    ((hda_sub (((hda_pow 2 x).const_mul θ).div_const (1 - θ))
      (hda_const 1 x)).const_mul (1 / √(1 - θ) ^ 3)).congr_deriv (by push_cast; ring)
  have he : HasDerivAt (fun y : ℝ ↦ Real.exp (-(θ * y ^ 2) / (2 * (1 - θ))))
      (-(θ * x / (1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
        (-(θ * x / (1 - θ))) x :=
      ((hda_neg ((hda_pow 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
        (by field_simp [h1θ.ne']; push_cast; ring)
    exact hq.exp.congr_deriv (by ring)
  have hquad : HasDerivAt (fun y : ℝ ↦ (3 / 2) * θ * (y ^ 2 - 1)) (3 * θ * x) x :=
    ((hda_sub (hda_pow 2 x) (hda_const 1 x)).const_mul ((3 / 2) * θ)).congr_deriv
      (by push_cast; ring)
  exact (hda_sub (hda_add (hp.mul he) (hda_const 1 x)) hquad).congr_deriv
    (by field_simp [h1θ.ne']; ring)

lemma hasDerivAt_chiTheta'_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (chiTheta' θ) (chiTheta'' θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hsq : √(1 - θ) ≠ 0 := (Real.sqrt_pos.2 h1θ).ne'
  obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows h1θ.le
  unfold chiTheta' chiTheta'' h4Hermite
  have hp : HasDerivAt
      (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y / (1 - θ)) * (3 - θ * y ^ 2 / (1 - θ)))
      ((1 / √(1 - θ) ^ 3) * (3 * θ / (1 - θ) - 3 * θ ^ 2 * x ^ 2 / (1 - θ) ^ 2)) x := by
    have hlin : HasDerivAt (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y / (1 - θ)))
        ((1 / √(1 - θ) ^ 3) * (θ / (1 - θ))) x :=
      ((((hda_id x).const_mul θ).div_const (1 - θ)).const_mul
        (1 / √(1 - θ) ^ 3)).congr_deriv (by ring)
    have hq : HasDerivAt (fun y : ℝ ↦ 3 - θ * y ^ 2 / (1 - θ))
        (-(2 * θ * x / (1 - θ))) x :=
      (hda_sub (hda_const 3 x)
        (((hda_pow 2 x).const_mul θ).div_const (1 - θ))).congr_deriv (by push_cast; ring)
    exact (hlin.mul hq).congr_deriv (by field_simp [h1θ.ne']; ring)
  have he : HasDerivAt (fun y : ℝ ↦ Real.exp (-(θ * y ^ 2) / (2 * (1 - θ))))
      (-(θ * x / (1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
        (-(θ * x / (1 - θ))) x :=
      ((hda_neg ((hda_pow 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
        (by field_simp [h1θ.ne']; push_cast; ring)
    exact hq.exp.congr_deriv (by ring)
  have hl : HasDerivAt (fun y : ℝ ↦ 3 * θ * y) (3 * θ) x :=
    ((hda_id x).const_mul (3 * θ)).congr_deriv (by ring)
  refine (hda_sub (hp.mul he) hl).congr_deriv ?_
  have hexp_eq : Real.exp (-(θ * x ^ 2 / (1 - θ)) / 2)
      = Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
    congr 1; field_simp [h1θ.ne']
  rw [hexp_eq, hs3, hs5]
  field_simp [h1θ.ne', hsq]
  ring

private lemma abs_pow_le_one_add_four (x : ℝ) :
    |x| ≤ 1 + x ^ 4 ∧ x ^ 2 ≤ 1 + x ^ 4 ∧ |x ^ 3| ≤ 2 * (1 + x ^ 4) := by
  have hx2 : x ^ 2 ≤ 1 + x ^ 4 := by nlinarith [sq_nonneg (x ^ 2 - 1)]
  have hx1 : |x| ≤ 1 + x ^ 4 := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (x - 1), sq_nonneg (x + 1), sq_nonneg (x ^ 2)]
  have hx3 : |x ^ 3| ≤ 2 * (1 + x ^ 4) := by
    rw [abs_pow]
    by_cases h1 : |x| ≤ 1
    · have hp : |x| ^ 3 ≤ 1 := pow_le_one₀ (abs_nonneg x) h1
      nlinarith [pow_nonneg (sq_nonneg x) 2]
    · have hp : |x| ^ 3 ≤ |x| ^ 4 := by nlinarith [pow_nonneg (abs_nonneg x) 3]
      have h4 : |x| ^ 4 = x ^ 4 := by
        calc |x| ^ 4 = (|x| ^ 2) ^ 2 := by ring
          _ = (x ^ 2) ^ 2 := by rw [sq_abs]
          _ = x ^ 4 := by ring
      nlinarith
  exact ⟨hx1, hx2, hx3⟩

lemma polyBoundC1_psiTheta {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (psiTheta θ) (psiTheta' θ) (20 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_psiTheta_x hθ1
  nonneg := by have : 0 < 1 - θ := sub_pos.2 hθ1; positivity
  bound x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    have hs_inv_le : 1 / √(1 - θ) ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) := by
        have h4 : √(1 - θ) ^ 4 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith
      exact one_div_le_one_div_of_le (by positivity) hp
    have he_le : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg hθ0 (sq_nonneg x))) (by positivity))
    have hm_le : |mehlerE θ x| ≤ 1 / √(1 - θ) ^ 5 := by
      unfold mehlerE
      rw [abs_of_pos (by positivity)]
      exact (mul_le_of_le_one_right (by positivity) he_le).trans hs_inv_le
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
    unfold psiTheta
    have htri : |mehlerE θ x - 1 + (θ / 2) * (x ^ 2 - 1) - (θ ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3)|
        ≤ |mehlerE θ x| + 1 + (1 / 2) * (x ^ 2 + 1) + (1 / 8) * (x ^ 4 + 6 * x ^ 2 + 3) := by
      have hθ_sq : θ ^ 2 ≤ 1 := by nlinarith
      rw [abs_le]
      constructor <;> nlinarith [le_abs_self (mehlerE θ x), neg_abs_le (mehlerE θ x),
        sq_nonneg x, pow_nonneg (sq_nonneg x) 2, mul_nonneg hθ0 (sq_nonneg x),
        mul_nonneg (sq_nonneg θ) (sq_nonneg x),
        mul_nonneg (sq_nonneg θ) (pow_nonneg (sq_nonneg x) 2)]
    calc |mehlerE θ x - 1 + (θ / 2) * (x ^ 2 - 1) - (θ ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3)|
        ≤ 1 / √(1 - θ) ^ 5 + 3 * (1 + x ^ 4) := by nlinarith
      _ ≤ (20 / √(1 - θ) ^ 5) * (1 + x ^ (2 * 2)) := by
          have : x ^ (2 * 2) = x ^ 4 := rfl
          rw [this]
          have : 20 / √(1 - θ) ^ 5 = 20 * (1 / √(1 - θ) ^ 5) := by ring
          rw [this]
          have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
          have h1_5 : 1 + x ^ 4 ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) :=
            le_mul_of_one_le_left (by linarith) hs1_le
          nlinarith [mul_nonneg (by positivity : 0 ≤ 1 / √(1 - θ) ^ 5) hx4_nn]
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    have hs3_le : 1 / √(1 - θ) ^ 3 ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) ^ 3 := by
        have h2 : √(1 - θ) ^ 2 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith [pow_pos hs_pos 3]
      exact one_div_le_one_div_of_le (by positivity) hp
    have he_le : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg hθ0 (sq_nonneg x))) (by positivity))
    have ht1 : |-(θ * x / (1 - θ)) * mehlerE θ x| ≤ |x| * (1 / √(1 - θ) ^ 5) := by
      unfold mehlerE
      obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows h1θ.le
      have heq : |-(θ * x / (1 - θ)) * ((1 / √(1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))))|
          = θ * |x| * (1 / √(1 - θ) ^ 3) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
        have he_pos : 0 < Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := Real.exp_pos _
        rw [abs_mul, abs_neg, abs_div, abs_mul, abs_of_nonneg hθ0, abs_of_pos h1θ,
          abs_of_pos (mul_pos (one_div_pos.2 hs_pos) he_pos), hs3]
        field_simp [h1θ.ne', hs_pos.ne']
      rw [heq]
      have hle1 : θ * |x| * (1 / √(1 - θ) ^ 3) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))
          ≤ 1 * |x| * (1 / √(1 - θ) ^ 3) * 1 := by
        have hp1 : θ * |x| ≤ 1 * |x| := mul_le_mul_of_nonneg_right hθ1.le (abs_nonneg x)
        have hp2 : θ * |x| * (1 / √(1 - θ) ^ 3) ≤ 1 * |x| * (1 / √(1 - θ) ^ 3) :=
          mul_le_mul_of_nonneg_right hp1 (by positivity)
        exact mul_le_mul hp2 he_le (Real.exp_pos _).le (by positivity)
      exact hle1.trans (by simpa using mul_le_mul_of_nonneg_left hs3_le (abs_nonneg x))
    obtain ⟨hx1, _, hx3⟩ := abs_pow_le_one_add_four x
    unfold psiTheta'
    have htri : |-(θ * x / (1 - θ)) * mehlerE θ x + θ * x - (θ ^ 2 / 2) * (x ^ 3 - 3 * x)|
        ≤ |-(θ * x / (1 - θ)) * mehlerE θ x| + |x| + (1 / 2) * (|x ^ 3| + 3 * |x|) := by
      have hθ_sq : θ ^ 2 ≤ 1 := by nlinarith
      have h1 : |θ * x| ≤ |x| := by
        rw [abs_mul, abs_of_nonneg hθ0]; exact mul_le_of_le_one_left (abs_nonneg x) hθ1.le
      have h2 : |(θ ^ 2 / 2) * (x ^ 3 - 3 * x)| ≤ (1 / 2) * (|x ^ 3| + 3 * |x|) := by
        rw [abs_mul, abs_of_nonneg (by positivity)]
        have hsub : |x ^ 3 - 3 * x| ≤ |x ^ 3| + 3 * |x| := by
          have hs0 := abs_sub_le (x ^ 3) 0 (3 * x)
          rw [sub_zero, zero_sub, abs_neg, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)] at hs0
          exact hs0
        exact mul_le_mul (by linarith) hsub (abs_nonneg _) (by norm_num)
      have hsA := abs_sub_le (-(θ * x / (1 - θ)) * mehlerE θ x + θ * x) 0
        ((θ ^ 2 / 2) * (x ^ 3 - 3 * x))
      rw [sub_zero, zero_sub, abs_neg] at hsA
      have hsB := abs_add_le (-(θ * x / (1 - θ)) * mehlerE θ x) (θ * x)
      linarith
    have h4 : |x| * (1 / √(1 - θ) ^ 5) ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) := by
      rw [mul_comm]; exact mul_le_mul_of_nonneg_left hx1 (by positivity)
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h20 : 20 / √(1 - θ) ^ 5 = 20 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h20]
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have h1_5 : 1 + x ^ 4 ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) :=
      le_mul_of_one_le_left (by linarith) hs1_le
    nlinarith [mul_nonneg (by positivity : 0 ≤ 1 / √(1 - θ) ^ 5) hx4_nn]

lemma abs_chiTheta_le_rough {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) (x : ℝ) :
    |chiTheta θ x| ≤ (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
  have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 3 :=
    one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
  set u := θ * x ^ 2 / (1 - θ)
  have hu : 0 ≤ u := by dsimp only [u]; positivity
  have hu_exp : |(u - 1) * Real.exp (-u / 2)| ≤ 3 := by
    have he_le : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    have he_nn : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
    have hm := mul_exp_neg_half_le hu
    have hexp : (u - 1) * Real.exp (-u / 2) = u * Real.exp (-u / 2) - Real.exp (-u / 2) := by ring
    rw [hexp, abs_le]; constructor <;> nlinarith [mul_nonneg hu he_nn]
  have he_eq : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) = Real.exp (-u / 2) := by
    dsimp only [u]; congr 1; field_simp [h1θ.ne']
  unfold chiTheta
  rw [he_eq]
  have ht1 : |(1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2)| ≤ 3 * (1 / √(1 - θ) ^ 3) := by
    rw [mul_assoc, abs_mul, abs_of_pos (by positivity), mul_comm]
    exact mul_le_mul_of_nonneg_right hu_exp (by positivity)
  have ht2 : |1 - (3 / 2) * θ * (x ^ 2 - 1)| ≤ 4 * (1 + x ^ 2) := by
    rw [abs_le]
    constructor <;> nlinarith [sq_nonneg x, mul_nonneg hθ0 (sq_nonneg x)]
  have hsum := abs_add_le ((1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2))
    (1 - (3 / 2) * θ * (x ^ 2 - 1))
  have hrew : (1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2) + 1 - (3 / 2) * θ * (x ^ 2 - 1)
      = (1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2) + (1 - (3 / 2) * θ * (x ^ 2 - 1)) := by
    ring
  rw [hrew]
  have h7 : 7 / √(1 - θ) ^ 3 = 7 * (1 / √(1 - θ) ^ 3) := by ring
  rw [h7]
  nlinarith [sq_nonneg x, mul_le_mul_of_nonneg_right hs1_le (by positivity : 0 ≤ 1 + x ^ 2)]

lemma polyBoundC1_psiTheta' {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (psiTheta' θ) (fun x ↦ θ * chiTheta θ x) (20 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_psiTheta'_x hθ1
  nonneg := (polyBoundC1_psiTheta hθ0 hθ1).nonneg
  bound := (polyBoundC1_psiTheta hθ0 hθ1).bound'
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs3_le : 1 / √(1 - θ) ^ 3 ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) ^ 3 := by
        have h2 : √(1 - θ) ^ 2 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith [pow_pos hs_pos 3]
      exact one_div_le_one_div_of_le (by positivity) hp
    have hc := abs_chiTheta_le_rough hθ0 hθ1 x
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
    rw [abs_mul, abs_of_nonneg hθ0]
    have h1 : θ * |chiTheta θ x| ≤ (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) :=
      (mul_le_of_le_one_left (abs_nonneg _) hθ1.le).trans hc
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h7 : 7 / √(1 - θ) ^ 3 ≤ 7 * (1 / √(1 - θ) ^ 5) := by
      simpa [div_eq_mul_inv] using mul_le_mul_of_nonneg_left hs3_le (by norm_num : (0 : ℝ) ≤ 7)
    have h20 : 20 / √(1 - θ) ^ 5 = 20 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h20]
    have h14 : 1 + x ^ 2 ≤ 2 + x ^ 4 := by linarith
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have h7' : (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) ≤ 7 * (1 / √(1 - θ) ^ 5) * (2 + x ^ 4) :=
      mul_le_mul h7 h14 (by positivity) (by positivity)
    nlinarith [mul_nonneg h5_nn hx4_nn]

lemma polyBoundC1_chiTheta {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (chiTheta θ) (chiTheta' θ) (30 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_chiTheta_x hθ1
  nonneg := by have : 0 < 1 - θ := sub_pos.2 hθ1; positivity
  bound x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs3_le : 1 / √(1 - θ) ^ 3 ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) ^ 3 := by
        have h2 : √(1 - θ) ^ 2 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith [pow_pos hs_pos 3]
      exact one_div_le_one_div_of_le (by positivity) hp
    have hc := abs_chiTheta_le_rough hθ0 hθ1 x
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h7 : 7 / √(1 - θ) ^ 3 ≤ 7 * (1 / √(1 - θ) ^ 5) := by
      simpa [div_eq_mul_inv] using mul_le_mul_of_nonneg_left hs3_le (by norm_num : (0 : ℝ) ≤ 7)
    have h30 : 30 / √(1 - θ) ^ 5 = 30 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h30]
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have h14 : 1 + x ^ 2 ≤ 2 + x ^ 4 := by linarith
    have h7' : (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) ≤ 7 * (1 / √(1 - θ) ^ 5) * (2 + x ^ 4) :=
      mul_le_mul h7 h14 (by positivity) (by positivity)
    nlinarith [mul_nonneg h5_nn hx4_nn]
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    set u := θ * x ^ 2 / (1 - θ)
    have hu : 0 ≤ u := by dsimp only [u]; positivity
    have hu_exp : |(3 - u) * Real.exp (-u / 2)| ≤ 3 := by
      have he_le : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
      have he_nn : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
      have hm := mul_exp_neg_half_le hu
      have hexp : (3 - u) * Real.exp (-u / 2)
          = 3 * Real.exp (-u / 2) - u * Real.exp (-u / 2) := by ring
      rw [hexp, abs_le]; constructor <;> nlinarith [mul_nonneg hu he_nn]
    have he_eq : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [h1θ.ne']
    unfold chiTheta'
    rw [show θ * x ^ 2 / (1 - θ) = u from rfl, he_eq]
    obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows h1θ.le
    have ht1 : |(1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - u) * Real.exp (-u / 2)|
        ≤ 3 * |x| * (1 / √(1 - θ) ^ 5) := by
      have hrew : |(1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - u) * Real.exp (-u / 2)|
          = θ * |x| * (1 / √(1 - θ) ^ 5) * |(3 - u) * Real.exp (-u / 2)| := by
        have he_pos : 0 < Real.exp (-u / 2) := Real.exp_pos _
        rw [mul_assoc ((1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ))), abs_mul, abs_mul,
          abs_of_pos (one_div_pos.2 (pow_pos hs_pos 3)), abs_div, abs_mul,
          abs_of_nonneg hθ0, abs_of_pos h1θ, abs_mul, abs_of_pos he_pos, hs3, hs5]
        field_simp [h1θ.ne', hs_pos.ne']
      rw [hrew]
      have hp1 : θ * |x| * (1 / √(1 - θ) ^ 5) ≤ 1 * |x| * (1 / √(1 - θ) ^ 5) :=
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_right hθ1.le (abs_nonneg x)) (by positivity)
      calc θ * |x| * (1 / √(1 - θ) ^ 5) * |(3 - u) * Real.exp (-u / 2)|
          ≤ (1 * |x| * (1 / √(1 - θ) ^ 5)) * 3 :=
            mul_le_mul hp1 hu_exp (abs_nonneg _) (by positivity)
        _ = 3 * |x| * (1 / √(1 - θ) ^ 5) := by ring
    have ht2 : |3 * θ * x| ≤ 3 * |x| := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num), abs_of_nonneg hθ0]
      nlinarith [abs_nonneg x]
    obtain ⟨hx1, _, _⟩ := abs_pow_le_one_add_four x
    have hsub := abs_sub_le ((1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - u) * Real.exp (-u / 2))
      0 (3 * θ * x)
    rw [sub_zero, zero_sub, abs_neg] at hsub
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h30 : 30 / √(1 - θ) ^ 5 = 30 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h30]
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have hx_5 : |x| * (1 / √(1 - θ) ^ 5) ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) := by
      rw [mul_comm]; exact mul_le_mul_of_nonneg_left hx1 h5_nn
    have hx_1 : |x| ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) :=
      hx1.trans (le_mul_of_one_le_left (by positivity) hs1_le)
    linarith [mul_nonneg h5_nn hx4_nn]

lemma polyBoundC1_chiTheta' {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (chiTheta' θ) (chiTheta'' θ) (30 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_chiTheta'_x hθ1
  nonneg := (polyBoundC1_chiTheta hθ0 hθ1).nonneg
  bound := (polyBoundC1_chiTheta hθ0 hθ1).bound'
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    have hh4 := abs_h4Hermite_le (by positivity : 0 ≤ θ * x ^ 2 / (1 - θ))
    unfold chiTheta''
    rw [abs_mul, abs_of_nonneg hθ0]
    have h1 : |(1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3|
        ≤ 26 * (1 / √(1 - θ) ^ 5) := by
      have ha : |(1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ))|
          ≤ 23 * (1 / √(1 - θ) ^ 5) := by
        rw [abs_mul, abs_of_pos (by positivity), mul_comm]
        exact mul_le_mul_of_nonneg_right hh4 (by positivity)
      have hsub := abs_sub_le ((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ))) 0 3
      rw [sub_zero, zero_sub, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 3)] at hsub
      linarith
    have h2 : θ * |(1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3|
        ≤ 26 * (1 / √(1 - θ) ^ 5) :=
      (mul_le_of_le_one_left (abs_nonneg _) hθ1.le).trans h1
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h30 : 30 / √(1 - θ) ^ 5 = 30 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h30]
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    nlinarith [mul_nonneg h5_nn hx4_nn]

/-- `θ`-derivative of `mehlerE θ x` for `θ < 1`. -/
lemma hasDerivAt_mehlerE_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ mehlerE t x)
      ((1 / (2 * (1 - θ)) - x ^ 2 / (2 * (1 - θ) ^ 2)) * mehlerE θ x) θ := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  obtain ⟨hs2, _, _, _, _, _, _⟩ := sqrt_pows h1θ.le
  unfold mehlerE
  have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) θ :=
    (hda_sub (hda_const 1 θ) (hda_id θ)).congr_deriv (by ring)
  have hinv_s : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t)) (1 / (2 * (1 - θ) * √(1 - θ))) θ := by
    refine ((hda_const 1 θ).div (hd1.sqrt h1θ.ne') hs_pos.ne').congr_deriv ?_
    simp only [zero_mul, zero_sub, one_mul]
    rw [hs2]
    field_simp [hs_pos.ne', h1θ.ne']
  have hquot : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2) / (2 * (1 - t)))
      (-(x ^ 2 / (2 * (1 - θ) ^ 2))) θ := by
    have hn : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2)) (-x ^ 2) θ :=
      (hda_neg ((hda_id θ).mul_const (x ^ 2))).congr_deriv (by ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t)) (-2) θ :=
      (hd1.const_mul 2).congr_deriv (by ring)
    exact (hn.div hd (by positivity)).congr_deriv (by field_simp [h1θ.ne']; ring)
  exact (hinv_s.mul hquot.exp).congr_deriv (by field_simp [hs_pos.ne', h1θ.ne']; ring)

/-- `θ`-derivative of `psiTheta θ x` for `θ < 1`. -/
lemma hasDerivAt_psiTheta_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ psiTheta t x)
      ((1 / (2 * (1 - θ)) - x ^ 2 / (2 * (1 - θ) ^ 2)) * mehlerE θ x
        + (1 / 2) * (x ^ 2 - 1) - (θ / 4) * (x ^ 4 - 6 * x ^ 2 + 3)) θ := by
  unfold psiTheta
  have hm := hasDerivAt_mehlerE_theta hθ1 x
  have hp1 : HasDerivAt (fun t : ℝ ↦ (t / 2) * (x ^ 2 - 1)) ((1 / 2) * (x ^ 2 - 1)) θ :=
    (((hda_id θ).div_const 2).mul_const (x ^ 2 - 1)).congr_deriv (by ring)
  have hp2 : HasDerivAt (fun t : ℝ ↦ (t ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3))
      ((θ / 4) * (x ^ 4 - 6 * x ^ 2 + 3)) θ :=
    (((hda_pow 2 θ).div_const 8).mul_const (x ^ 4 - 6 * x ^ 2 + 3)).congr_deriv (by push_cast; ring)
  exact (hda_sub (hda_add (hda_sub hm (hda_const 1 θ)) hp1) hp2).congr_deriv (by ring)

/-- Exact `θ`-derivative of `chiTheta θ x` for all `θ < 1` (including `θ = 0`). -/
lemma hasDerivAt_chiTheta_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ chiTheta t x)
      (-(1 / 2) * (((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3)
        - x ^ 2 * ((1 / √(1 - θ) ^ 5) * (3 - θ * x ^ 2 / (1 - θ))
            * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) - 3))) θ := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  obtain ⟨hs2, hs3, _, hs5, hs6, _, _⟩ := sqrt_pows h1θ.le
  unfold chiTheta h4Hermite
  have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) θ :=
    (hda_sub (hda_const 1 θ) (hda_id θ)).congr_deriv (by ring)
  have hs3_d : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t) ^ 3)
      (3 / (2 * √(1 - θ) ^ 5)) θ := by
    have hp3 := (hd1.sqrt h1θ.ne').pow 3
    refine ((hda_const 1 θ).div hp3 (pow_ne_zero 3 hs_pos.ne')).congr_deriv ?_
    simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
    rw [show (3 - 1 : ℕ) = 2 from rfl, show (√(1 - θ) ^ 3) ^ 2 = √(1 - θ) ^ 6 by ring,
      hs2, hs5, hs6]
    push_cast
    field_simp [hs_pos.ne', h1θ.ne']
  have hu_d : HasDerivAt (fun t : ℝ ↦ t * x ^ 2 / (1 - t) - 1)
      (x ^ 2 / (1 - θ) ^ 2) θ := by
    have hq := ((hda_id θ).mul_const (x ^ 2)).div hd1 h1θ.ne'
    exact (hda_sub hq (hda_const 1 θ)).congr_deriv (by field_simp [h1θ.ne']; ring)
  have he_d : HasDerivAt (fun t : ℝ ↦ Real.exp (-(t * x ^ 2) / (2 * (1 - t))))
      (-(x ^ 2 / (2 * (1 - θ) ^ 2)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) θ := by
    have hn : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2)) (-x ^ 2) θ :=
      (hda_neg ((hda_id θ).mul_const (x ^ 2))).congr_deriv (by ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t)) (-2) θ :=
      (hd1.const_mul 2).congr_deriv (by ring)
    exact (hn.div hd (by positivity)).exp.congr_deriv
      (by simp only [Pi.div_apply]; field_simp [h1θ.ne']; ring)
  have hlin : HasDerivAt (fun t : ℝ ↦ (3 / 2) * t * (x ^ 2 - 1))
      ((3 / 2) * (x ^ 2 - 1)) θ :=
    (((hda_id θ).const_mul (3 / 2)).mul_const (x ^ 2 - 1)).congr_deriv (by ring)
  refine (hda_sub (hda_add ((hs3_d.mul hu_d).mul he_d) (hda_const 1 θ)) hlin).congr_deriv ?_
  have hexp_eq : Real.exp (-(θ * x ^ 2 / (1 - θ)) / 2)
      = Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
    congr 1; field_simp [h1θ.ne']
  simp only [Pi.mul_apply]
  rw [hexp_eq, hs3, hs5]
  field_simp [hs_pos.ne', h1θ.ne']
  ring

/-- Small-`θ` bound `|chiTheta θ x| ≤ 1800 * θ² * (1 + x⁴)` for `θ ∈ [0, 1 / 2]`. -/
lemma abs_chiTheta_le_small {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ_half : θ ≤ 1 / 2) (x : ℝ) :
    |chiTheta θ x| ≤ 1800 * θ ^ 2 * (1 + x ^ 4) := by
  have hs_bound : ∀ t : ℝ, 0 ≤ t → t ≤ 1 / 2 →
      1 / √(1 - t) ^ 5 ≤ 32 ∧ |1 / √(1 - t) ^ 5 - 1| ≤ 320 * t := fun t ht0 ht_half ↦ by
    have hquarter : (1 / 2 : ℝ) ^ 2 ≤ 1 - t := by linarith
    have hs_ge : (1 / 2 : ℝ) ≤ √(1 - t) := by
      rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
      exact Real.sqrt_le_sqrt hquarter
    have hs5_ge : (1 / 32 : ℝ) ≤ √(1 - t) ^ 5 := by
      have : (1 / 32 : ℝ) = (1 / 2 : ℝ) ^ 5 := by norm_num
      rw [this]; exact pow_le_pow_left₀ (by norm_num) hs_ge 5
    have hle32 : 1 / √(1 - t) ^ 5 ≤ 32 := by
      have h1v : 0 < 1 - t := by linarith
      have hs5_pos : 0 < √(1 - t) ^ 5 := pow_pos (Real.sqrt_pos.2 h1v) 5
      rw [div_le_iff₀ hs5_pos]; linarith
    have hd_s5 : ∀ v ∈ Set.Icc (0 : ℝ) t,
        HasDerivAt (fun w : ℝ ↦ 1 / √(1 - w) ^ 5) (5 / (2 * √(1 - v) ^ 7)) v := fun v hv ↦ by
      have hv1 : v < 1 := by linarith [hv.2]
      have h1v : 0 < 1 - v := sub_pos.2 hv1
      have hsv : 0 < √(1 - v) := Real.sqrt_pos.2 h1v
      obtain ⟨hs2, _, hs4, _, _, hs7, hs8⟩ := sqrt_pows h1v.le
      have hd1 : HasDerivAt (fun w : ℝ ↦ 1 - w) (-1) v :=
        (hda_sub (hda_const 1 v) (hda_id v)).congr_deriv (by ring)
      have hp5 := (hd1.sqrt h1v.ne').pow 5
      refine ((hda_const 1 v).div hp5 (pow_ne_zero 5 hsv.ne')).congr_deriv ?_
      simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
      rw [show (5 - 1 : ℕ) = 4 from rfl,
        show (√(1 - v) ^ 5) ^ 2 = √(1 - v) ^ 8 * √(1 - v) ^ 2 by ring,
        hs4, hs7, hs8, hs2]
      push_cast
      field_simp [hsv.ne', h1v.ne']
    have hcont5 : ContinuousOn (fun v : ℝ ↦ 5 / (2 * √(1 - v) ^ 7)) (Set.Icc 0 t) := by
      refine ContinuousOn.div continuousOn_const
        (continuousOn_const.mul ((ContinuousOn.sqrt (by fun_prop)).pow 7)) fun v hv ↦ ?_
      have h1v : 0 < 1 - v := by linarith [hv.2]
      exact mul_ne_zero two_ne_zero (pow_ne_zero 7 (Real.sqrt_pos.2 h1v).ne')
    have hftc5 := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := 0) (b := t) (f := fun w : ℝ ↦ 1 / √(1 - w) ^ 5)
      (fun v hv ↦ by rw [Set.uIcc_of_le ht0] at hv; exact hd_s5 v hv)
      (hcont5.intervalIntegrable_of_Icc ht0)
    simp only [sub_zero, Real.sqrt_one, one_pow, div_one] at hftc5
    have hb5 : ∀ v ∈ Set.uIoc 0 t, ‖5 / (2 * √(1 - v) ^ 7)‖ ≤ 320 := fun v hv ↦ by
      rw [Set.uIoc_of_le ht0] at hv
      have hq_v : (1 / 2 : ℝ) ^ 2 ≤ 1 - v := by linarith [hv.2]
      have hsv : (1 / 2 : ℝ) ≤ √(1 - v) := by
        rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
        exact Real.sqrt_le_sqrt hq_v
      have hs7 : (1 / 128 : ℝ) ≤ √(1 - v) ^ 7 := by
        have : (1 / 128 : ℝ) = (1 / 2 : ℝ) ^ 7 := by norm_num
        rw [this]; exact pow_le_pow_left₀ (by norm_num) hsv 7
      rw [Real.norm_eq_abs, abs_of_pos (by positivity)]
      rw [div_le_iff₀ (by positivity)]
      linarith
    have hnorm5 := intervalIntegral.norm_integral_le_of_norm_le_const hb5
    rw [← hftc5]
    exact ⟨hle32, by simpa [Real.norm_eq_abs, sub_zero, abs_of_nonneg ht0] using hnorm5⟩
  let dChi (t : ℝ) : ℝ :=
    -(1 / 2) * (((1 / √(1 - t) ^ 5) * h4Hermite (t * x ^ 2 / (1 - t)) - 3)
      - x ^ 2 * ((1 / √(1 - t) ^ 5) * (3 - t * x ^ 2 / (1 - t))
          * Real.exp (-(t * x ^ 2) / (2 * (1 - t))) - 3))
  have hcont_d : ContinuousOn dChi (Set.Icc 0 θ) := by
    dsimp only [dChi, h4Hermite]
    refine continuousOn_const.mul (ContinuousOn.sub ?_ (continuousOn_const.mul ?_))
    · refine (ContinuousOn.mul ?_ ?_).sub continuousOn_const
      · refine ContinuousOn.div continuousOn_const ((ContinuousOn.sqrt (by fun_prop)).pow 5)
          fun t ht ↦ pow_ne_zero 5 (Real.sqrt_pos.2 (by linarith [ht.2])).ne'
      · refine ContinuousOn.mul ?_ (ContinuousOn.rexp ?_)
        · have hu_c : ContinuousOn (fun t : ℝ ↦ t * x ^ 2 / (1 - t)) (Set.Icc 0 θ) :=
            ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2]
          exact ((hu_c.pow 2).sub (continuousOn_const.mul hu_c)).add continuousOn_const
        · exact ContinuousOn.div (ContinuousOn.neg
            (ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2]))
            continuousOn_const fun _ _ ↦ two_ne_zero
    · refine (ContinuousOn.mul (ContinuousOn.mul ?_ ?_) (ContinuousOn.rexp ?_)).sub
        continuousOn_const
      · refine ContinuousOn.div continuousOn_const ((ContinuousOn.sqrt (by fun_prop)).pow 5)
          fun t ht ↦ pow_ne_zero 5 (Real.sqrt_pos.2 (by linarith [ht.2])).ne'
      · exact continuousOn_const.sub
          (ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2])
      · exact ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2]
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := θ)
    (f := fun t : ℝ ↦ chiTheta t x)
    (fun t ht ↦ by
      rw [Set.uIcc_of_le hθ0] at ht
      exact hasDerivAt_chiTheta_theta (by linarith [ht.2]) x)
    (hcont_d.intervalIntegrable_of_Icc hθ0)
  have hchi0 : chiTheta 0 x = 0 := by simp [chiTheta]
  rw [hchi0, sub_zero] at hftc
  rw [← hftc]
  have hb_d : ∀ t ∈ Set.uIoc 0 θ, ‖dChi t‖ ≤ 1800 * θ * (1 + x ^ 4) := fun t ht ↦ by
    rw [Set.uIoc_of_le hθ0] at ht
    have ht0 : 0 ≤ t := ht.1.le
    have ht_le : t ≤ θ := ht.2
    have ht_half : t ≤ 1 / 2 := ht_le.trans hθ_half
    obtain ⟨hs32, hs_diff⟩ := hs_bound t ht0 ht_half
    set u := t * x ^ 2 / (1 - t)
    have h1t_pos : 0 < 1 - t := by linarith
    have hs5_pos : 0 < 1 / √(1 - t) ^ 5 := one_div_pos.2 (pow_pos (Real.sqrt_pos.2 h1t_pos) 5)
    have hu0 : 0 ≤ u := by dsimp only [u]; positivity
    have hu_le : u ≤ 2 * t * x ^ 2 := by
      dsimp only [u]
      rw [div_le_iff₀ h1t_pos]
      nlinarith [mul_nonneg ht0 (sq_nonneg x)]
    have hh4_diff := abs_h4Hermite_sub_three_le hu0
    have h3_diff := abs_three_sub_exp_sub_three_le hu0
    have he_eq : Real.exp (-(t * x ^ 2) / (2 * (1 - t))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [h1t_pos.ne']
    have hp1 : |(1 / √(1 - t) ^ 5) * h4Hermite u - 3| ≤ 960 * t + 1408 * t * x ^ 2 := by
      have hsplit : (1 / √(1 - t) ^ 5) * h4Hermite u - 3
          = (1 / √(1 - t) ^ 5 - 1) * 3 + (1 / √(1 - t) ^ 5) * (h4Hermite u - 3) := by ring
      rw [hsplit]
      have ha : |(1 / √(1 - t) ^ 5 - 1) * 3| ≤ 960 * t := by
        rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)]; linarith
      have hb : |(1 / √(1 - t) ^ 5) * (h4Hermite u - 3)| ≤ 32 * (22 * u) := by
        rw [abs_mul, abs_of_pos hs5_pos]
        exact mul_le_mul hs32 hh4_diff (abs_nonneg _) (by norm_num)
      linarith [abs_add_le ((1 / √(1 - t) ^ 5 - 1) * 3) ((1 / √(1 - t) ^ 5) * (h4Hermite u - 3))]
    have hp2 : |(1 / √(1 - t) ^ 5) * (3 - u) * Real.exp (-u / 2) - 3|
        ≤ 960 * t + 256 * t * x ^ 2 := by
      have hsplit : (1 / √(1 - t) ^ 5) * (3 - u) * Real.exp (-u / 2) - 3
          = (1 / √(1 - t) ^ 5 - 1) * 3
            + (1 / √(1 - t) ^ 5) * ((3 - u) * Real.exp (-u / 2) - 3) := by ring
      rw [hsplit]
      have ha : |(1 / √(1 - t) ^ 5 - 1) * 3| ≤ 960 * t := by
        rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)]; linarith
      have hb : |(1 / √(1 - t) ^ 5) * ((3 - u) * Real.exp (-u / 2) - 3)| ≤ 32 * (4 * u) := by
        rw [abs_mul, abs_of_pos hs5_pos]
        exact mul_le_mul hs32 h3_diff (abs_nonneg _) (by norm_num)
      linarith [abs_add_le ((1 / √(1 - t) ^ 5 - 1) * 3)
        ((1 / √(1 - t) ^ 5) * ((3 - u) * Real.exp (-u / 2) - 3))]
    rw [Real.norm_eq_abs]
    dsimp only [dChi]
    rw [show t * x ^ 2 / (1 - t) = u from rfl, he_eq, abs_mul, abs_neg,
      abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
    have hsub := abs_sub_le ((1 / √(1 - t) ^ 5) * h4Hermite u - 3) 0
      (x ^ 2 * ((1 / √(1 - t) ^ 5) * (3 - u) * Real.exp (-u / 2) - 3))
    rw [sub_zero, zero_sub, abs_neg, abs_mul, abs_of_nonneg (sq_nonneg x)] at hsub
    have hx2_mul := mul_le_mul_of_nonneg_left hp2 (sq_nonneg x)
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have ht_x2 : t * x ^ 2 ≤ θ * x ^ 2 := mul_le_mul_of_nonneg_right ht_le (sq_nonneg x)
    have ht_x4 : t * x ^ 4 ≤ θ * x ^ 4 := mul_le_mul_of_nonneg_right ht_le hx4_nn
    nlinarith [mul_nonneg hθ0 hx4_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb_d
  have hnorm' : |∫ t in (0 : ℝ)..θ, dChi t| ≤ 1800 * θ * (1 + x ^ 4) * |θ| := by
    simpa [Real.norm_eq_abs, sub_zero] using hnorm
  exact hnorm'.trans_eq (by rw [abs_of_nonneg hθ0]; ring)

/-- Small-`θ` bound `|psiTheta θ x| ≤ 4500 * θ³ * (1 + x⁶)` for `θ ∈ [0, 1 / 2]`. -/
lemma abs_psiTheta_le_small {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ_half : θ ≤ 1 / 2) (x : ℝ) :
    |psiTheta θ x| ≤ 4500 * θ ^ 3 * (1 + x ^ 6) := by
  have hθ1 : θ < 1 := by linarith
  have hpsi0 : |psiTheta θ 0| ≤ 900 * θ ^ 3 := by
    let g0 (t : ℝ) : ℝ := psiTheta t 0
    let g0' (t : ℝ) : ℝ := (1 / (2 * (1 - t))) * mehlerE t 0 - 1 / 2 - (3 / 4) * t
    have hd_g0 : ∀ t ∈ Set.Icc (0 : ℝ) θ, HasDerivAt g0 (g0' t) t := fun t ht ↦ by
      refine (hasDerivAt_psiTheta_theta (by linarith [ht.2]) 0).congr_deriv ?_
      dsimp only [g0']; ring
    have hg0'_eq : ∀ t : ℝ, t < 1 → g0' t = -(1 / 2) * chiTheta t 0 := fun t ht1 ↦ by
      have h1t : 0 < 1 - t := sub_pos.2 ht1
      have hs_pos : 0 < √(1 - t) := Real.sqrt_pos.2 h1t
      obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows h1t.le
      dsimp only [g0', mehlerE, chiTheta]
      simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one, zero_sub]
      rw [hs3]
      field_simp [h1t.ne', hs_pos.ne']
      ring
    have hcont_g0' : ContinuousOn g0' (Set.Icc 0 θ) := by
      dsimp only [g0', mehlerE]
      refine ((ContinuousOn.div continuousOn_const (by fun_prop) fun t ht ↦ by linarith [ht.2]).mul
        (ContinuousOn.mul (ContinuousOn.div continuousOn_const
          (ContinuousOn.sqrt (by fun_prop)) fun t ht ↦
            (Real.sqrt_pos.2 (by linarith [ht.2])).ne')
          (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
            fun t ht ↦ by linarith [ht.2])))).sub continuousOn_const |>.sub (by fun_prop)
    have hftc0 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := θ) (f := g0)
      (fun t ht ↦ by rw [Set.uIcc_of_le hθ0] at ht; exact hd_g0 t ht)
      (hcont_g0'.intervalIntegrable_of_Icc hθ0)
    have hg0_zero : g0 0 = 0 := by simp [g0, psiTheta, mehlerE]
    rw [hg0_zero, sub_zero] at hftc0
    change |g0 θ| ≤ 900 * θ ^ 3
    rw [← hftc0]
    have hb0 : ∀ t ∈ Set.uIoc 0 θ, ‖g0' t‖ ≤ 900 * θ ^ 2 := fun t ht ↦ by
      rw [Set.uIoc_of_le hθ0] at ht
      have ht0 : 0 ≤ t := ht.1.le
      have ht_le : t ≤ θ := ht.2
      rw [hg0'_eq t (by linarith), Real.norm_eq_abs, abs_mul, abs_neg,
        abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      have hc := abs_chiTheta_le_small ht0 (ht_le.trans hθ_half) 0
      simp only [zero_pow (by decide : 4 ≠ 0), add_zero, mul_one] at hc
      have ht2 : t ^ 2 ≤ θ ^ 2 := pow_le_pow_left₀ ht0 ht_le 2
      linarith
    have hnorm0 := intervalIntegral.norm_integral_le_of_norm_le_const hb0
    have hnorm0' : |∫ t in (0 : ℝ)..θ, g0' t| ≤ 900 * θ ^ 2 * |θ| := by
      simpa [Real.norm_eq_abs, sub_zero] using hnorm0
    exact hnorm0'.trans_eq (by rw [abs_of_nonneg hθ0]; ring)
  suffices hnonneg : ∀ y : ℝ, 0 ≤ y → |psiTheta θ y| ≤ 4500 * θ ^ 3 * (1 + y ^ 6) by
    rcases le_total 0 x with hx | hx
    · exact hnonneg x hx
    · have heven : psiTheta θ (-x) = psiTheta θ x := by
        unfold psiTheta mehlerE
        have h4 : (-x) ^ 4 = x ^ 4 := by ring
        rw [neg_sq, h4]
      have hpow6 : (-x) ^ 6 = x ^ 6 := by ring
      simpa only [heven, hpow6] using hnonneg (-x) (neg_nonneg.2 hx)
  intro y hy0
  have hpsi'_le : ∀ u : ℝ, 0 ≤ u → |psiTheta' θ u| ≤ 1800 * θ ^ 3 * u * (1 + u ^ 4) :=
      fun u hu0 ↦ by
    have hcont_c : Continuous (fun t : ℝ ↦ θ * chiTheta θ t) :=
      continuous_const.mul
        (continuous_iff_continuousAt.2 fun t ↦ (hasDerivAt_chiTheta_x hθ1 t).continuousAt)
    have hftc1 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := u)
      (f := psiTheta' θ) (fun t _ ↦ hasDerivAt_psiTheta'_x hθ1 t) (hcont_c.intervalIntegrable 0 u)
    have hp0 : psiTheta' θ 0 = 0 := by unfold psiTheta'; ring
    rw [hp0, sub_zero] at hftc1
    rw [← hftc1]
    have hb1 : ∀ t ∈ Set.uIoc 0 u, ‖θ * chiTheta θ t‖ ≤ 1800 * θ ^ 3 * (1 + u ^ 4) :=
        fun t ht ↦ by
      rw [Set.uIoc_of_le hu0] at ht
      rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg hθ0]
      have hc := abs_chiTheta_le_small hθ0 hθ_half t
      have ht4 : t ^ 4 ≤ u ^ 4 := pow_le_pow_left₀ ht.1.le ht.2 4
      have hc' : |chiTheta θ t| ≤ 1800 * θ ^ 2 * (1 + u ^ 4) :=
        hc.trans (mul_le_mul_of_nonneg_left (by linarith) (by positivity))
      calc θ * |chiTheta θ t| ≤ θ * (1800 * θ ^ 2 * (1 + u ^ 4)) :=
            mul_le_mul_of_nonneg_left hc' hθ0
        _ = 1800 * θ ^ 3 * (1 + u ^ 4) := by ring
    have hnorm1 := intervalIntegral.norm_integral_le_of_norm_le_const hb1
    rw [Real.norm_eq_abs, sub_zero, abs_of_nonneg hu0] at hnorm1
    exact hnorm1.trans_eq (by ring)
  have hcont_p' : Continuous (psiTheta' θ) :=
    continuous_iff_continuousAt.2 fun t ↦ (hasDerivAt_psiTheta'_x hθ1 t).continuousAt
  have hftc2 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := y)
    (f := psiTheta θ) (fun t _ ↦ hasDerivAt_psiTheta_x hθ1 t) (hcont_p'.intervalIntegrable 0 y)
  have hb2 : ∀ u ∈ Set.uIoc 0 y, ‖psiTheta' θ u‖ ≤ 1800 * θ ^ 3 * y * (1 + y ^ 4) := fun u hu ↦ by
    rw [Set.uIoc_of_le hy0] at hu
    rw [Real.norm_eq_abs]
    have hu_b := hpsi'_le u hu.1.le
    have hu4 : u ^ 4 ≤ y ^ 4 := pow_le_pow_left₀ hu.1.le hu.2 4
    calc |psiTheta' θ u| ≤ 1800 * θ ^ 3 * u * (1 + u ^ 4) := hu_b
      _ ≤ 1800 * θ ^ 3 * y * (1 + y ^ 4) := by
        have h1 : 1800 * θ ^ 3 * u ≤ 1800 * θ ^ 3 * y :=
          mul_le_mul_of_nonneg_left hu.2 (by positivity)
        exact mul_le_mul h1 (by linarith) (by positivity) (by positivity)
  have hnorm2 := intervalIntegral.norm_integral_le_of_norm_le_const hb2
  rw [hftc2, Real.norm_eq_abs, sub_zero, abs_of_nonneg hy0] at hnorm2
  have hsub := abs_sub_le (psiTheta θ y) (psiTheta θ 0) 0
  simp only [sub_zero] at hsub
  have hy2_le : y ^ 2 ≤ 1 + y ^ 6 := by
    by_cases h1 : y ≤ 1
    · have : y ^ 2 ≤ 1 := pow_le_one₀ hy0 h1
      nlinarith [pow_nonneg hy0 6]
    · have : y ^ 2 ≤ y ^ 6 := by
        have hy2 : 1 ≤ y ^ 2 := by nlinarith
        nlinarith [sq_nonneg (y ^ 2 - 1), pow_nonneg hy0 2]
      linarith
  have hθ3_nn : 0 ≤ θ ^ 3 := pow_nonneg hθ0 3
  have hmul_y2 := mul_le_mul_of_nonneg_left hy2_le hθ3_nn
  nlinarith [mul_nonneg hθ3_nn (pow_nonneg hy0 6)]

end

end Chaos.NearGauss.Mehler
