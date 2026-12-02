import Grothe.Chaos.Fourth.Moments
import Grothe.Chaos.SOS.Bernstein
import Grothe.Chaos.SOS.Sylvester

/-!
# Piecewise-`C¹` Gaussian Stein brackets and Sylvester / Schur PSD cones for `Chaos4`

Specializes the shared `PolyBoundC1` Gaussian Stein identities from `Grothe.Chaos.Core.Stein` and
the Sylvester PSD completions from `Grothe.Chaos.SOS.Sylvester` to fourth-chaos (`Chaos4`)
polynomials, and provides the `2 × 2` linear-interpolation cone lemma `cone2_interp_nonneg`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial Grothe.Chaos.Core Grothe.Chaos.SOS

namespace Grothe.Chaos.Fourth

export Grothe.Chaos.SOS (
  sym2_nonneg_of_minors sym3_nonneg_of_minors sym4_nonneg_of_minors
  evalInt_pSymMinors4 bareissPosDef_sound schurBlock_ge
)

noncomputable section

/-! ### Section 1: Fourth-chaos specialization of `PolyBoundC1` Gaussian Stein identities -/

section stein_ibp

variable {d : ℕ} {g g' : ℝ → ℝ} {M : ℝ} {k : ℕ} (hg : PolyBoundC1 g g' M k)
include hg

/-- **Universal Stein Identity A (`Chaos4`)**: for `ouL F = -(4 * F)` and any polynomial `W`,
`E[(4 τ₁ g'(F) - 4 F g(F)) W + Γ(F, W) g(F)] = 0`. -/
theorem _root_.Grothe.Chaos.Core.PolyBoundC1.chaos4_stein_F
    {F : MvPolynomial (Fin d) ℝ} (hF : ouL F = -(4 * F))
    (W : MvPolynomial (Fin d) ℝ) :
    ∫ x, ((4 * eval x (tau1 F) * g' (eval x F) - 4 * eval x F * g (eval x F)) * eval x W
        + eval x (gam F W) * g (eval x F)) ∂(stdGaussian d) = 0 := by
  have hF' : ouL F = -((4 : ℕ) * F) := by simpa using hF
  have hst := hg.chaos_stein_F hF' W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  have htau : 4 * eval x (tau1 F) = eval x (gam F F) := by
    unfold tau1; simp only [map_mul, eval_C]; ring
  dsimp only
  rw [htau]
  push_cast
  rfl

end stein_ibp

/-! ### Section 2: Zero-mean Malliavin–Stein brackets on `r = |F(x)|` -/

section brackets

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ}

theorem chaos4_odd_bracket {G φ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hF : ouL F = -(4 * F)) (W : MvPolynomial (Fin d) ℝ)
    (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |G r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |φ r| ≤ M * (1 + r ^ (2 * k))) :
    ∫ x, ((4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * eval x W
        + sgnR (eval x F) * eval x (gam F W) * G |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg := polyBoundC1_oddExt hG hG0 hM hb hb'
  have hst := hg.chaos4_stein_F hF W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  have hmul : eval x F * oddExt G (eval x F) = |eval x F| * G |eval x F| := by
    unfold oddExt
    rw [← mul_assoc, mul_sgnR_eq_abs]
  unfold oddExt at *
  linear_combination 4 * eval x W * hmul

theorem chaos4_even_bracket {H ψ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (F W : MvPolynomial (Fin d) ℝ)
    (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |H r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |ψ r| ≤ M * (1 + r ^ (2 * k))) :
    ∫ x, (sgnR (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg := polyBoundC1_evenExt hH hψ0 hM hb hb'
  have hst := hg.stein_ouL F W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  unfold evenExt; ring

/-- Combined `(Br_8 + OU_9)` identity cancelling `sgnR(F) Γ(F, W^2) G(|F|)` identically. -/
theorem chaos4_combined_sq_bracket {G φ H : ℝ → ℝ} {M₁ M₂ : ℝ} {k : ℕ}
    (hF : ouL F = -(4 * F)) (W : MvPolynomial (Fin d) ℝ)
    (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0)
    (hH : ∀ r, HasDerivAt H (G r) r)
    (hM₁ : 0 ≤ M₁) (hM₂ : 0 ≤ M₂)
    (hbG : ∀ r, 0 ≤ r → |G r| ≤ M₁ * (1 + r ^ (2 * k)))
    (hbφ : ∀ r, 0 ≤ r → |φ r| ≤ M₁ * (1 + r ^ (2 * k)))
    (hbH : ∀ r, 0 ≤ r → |H r| ≤ M₂ * (1 + r ^ (2 * k)))
    (hbG2 : ∀ r, 0 ≤ r → |G r| ≤ M₂ * (1 + r ^ (2 * k))) :
    ∫ x, ((4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * (eval x W) ^ 2
        - eval x (ouL (W ^ 2)) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg1 := polyBoundC1_oddExt hG hG0 hM₁ hbG hbφ
  have hg2 := polyBoundC1_evenExt hH hG0 hM₂ hbH hbG2
  have hi1 : Integrable (fun x ↦
      (4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * eval x (W ^ 2)
        + sgnR (eval x F) * eval x (gam F (W ^ 2)) * G |eval x F|) (stdGaussian d) := by
    have a1 := hg1.integrable' (4 * tau1 F * W ^ 2) F
    have a2 := hg1.integrable (4 * F * W ^ 2) F
    have a3 := hg1.integrable (gam F (W ^ 2)) F
    refine ((a1.sub a2).add a3).congr (Filter.Eventually.of_forall fun x ↦ ?_)
    have hmul : eval x F * oddExt G (eval x F) = |eval x F| * G |eval x F| := by
      unfold oddExt; rw [← mul_assoc, mul_sgnR_eq_abs]
    simp only [Pi.add_apply, Pi.sub_apply, map_mul, map_ofNat]
    unfold oddExt at *
    linear_combination -4 * eval x (W ^ 2) * hmul
  have hi2 : Integrable (fun x ↦
      sgnR (eval x F) * eval x (gam F (W ^ 2)) * G |eval x F|
        + eval x (ouL (W ^ 2)) * H |eval x F|) (stdGaussian d) := by
    have b1 := hg2.integrable' (gam F (W ^ 2)) F
    have b2 := hg2.integrable (ouL (W ^ 2)) F
    refine (b1.add b2).congr (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [Pi.add_apply, evenExt]; ring
  have h1 := chaos4_odd_bracket hF (W ^ 2) hG hG0 hM₁ hbG hbφ
  have h2 := chaos4_even_bracket F (W ^ 2) hH hG0 hM₂ hbH hbG2
  have hsub := integral_sub hi1 hi2
  rw [h1, h2, sub_zero] at hsub
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hsub
  simp only [map_pow]; ring

end brackets

/-! ### Section 3: Convex `2 × 2` cone interpolation -/

/-- Convexity of the `2 × 2` rotated cone `{(a, b, l) : 0 ≤ a, 0 ≤ b, c l^2 ≤ a b}` along linear
interpolation `z(w) = z_0 + (z_1 - z_0) w` for `w ∈ [0, 1]`, combined with `cone2_nonneg`. -/
theorem cone2_interp_nonneg
    {a0 b0 l0 a1 b1 l1 c w X Y S : ℝ}
    (hc : 0 ≤ c) (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (ha0 : 0 ≤ a0) (hb0 : 0 ≤ b0) (hl0 : c * l0 ^ 2 ≤ a0 * b0)
    (ha1 : 0 ≤ a1) (hb1 : 0 ≤ b1) (hl1 : c * l1 ^ 2 ≤ a1 * b1)
    (hX : 0 ≤ X) (hY : 0 ≤ Y) (hS : S ^ 2 ≤ c * X * Y) :
    0 ≤ (a0 + (a1 - a0) * w) * X + (b0 + (b1 - b0) * w) * Y
      - 2 * (l0 + (l1 - l0) * w) * S := by
  have hw1' : 0 ≤ 1 - w := sub_nonneg.2 hw1
  have ha : 0 ≤ a0 + (a1 - a0) * w := by
    have : a0 + (a1 - a0) * w = (1 - w) * a0 + w * a1 := by ring
    rw [this]; positivity
  have hb : 0 ≤ b0 + (b1 - b0) * w := by
    have : b0 + (b1 - b0) * w = (1 - w) * b0 + w * b1 := by ring
    rw [this]; positivity
  have hcross : 2 * c * l0 * l1 ≤ a0 * b1 + a1 * b0 := by
    have hsq : (2 * c * l0 * l1) ^ 2 ≤ (a0 * b1 + a1 * b0) ^ 2 := by
      have hprod : 4 * ((c * l0 ^ 2) * (c * l1 ^ 2)) ≤ 4 * ((a0 * b0) * (a1 * b1)) :=
        mul_le_mul_of_nonneg_left
          (mul_le_mul hl0 hl1 (by positivity) (mul_nonneg ha0 hb0)) (by norm_num)
      have hamgm : 4 * ((a0 * b0) * (a1 * b1)) ≤ (a0 * b1 + a1 * b0) ^ 2 := by
        nlinarith [sq_nonneg (a0 * b1 - a1 * b0)]
      have hlhs : (2 * c * l0 * l1) ^ 2 = 4 * ((c * l0 ^ 2) * (c * l1 ^ 2)) := by ring
      linarith
    have hsum_nn : 0 ≤ a0 * b1 + a1 * b0 := by positivity
    have habs : |2 * c * l0 * l1| ≤ a0 * b1 + a1 * b0 := by
      rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hsum_nn]
      exact Real.sqrt_le_sqrt hsq
    linarith [le_abs_self (2 * c * l0 * l1)]
  have hab : c * (l0 + (l1 - l0) * w) ^ 2 ≤ (a0 + (a1 - a0) * w) * (b0 + (b1 - b0) * w) := by
    have t0 : (1 - w) ^ 2 * (c * l0 ^ 2) ≤ (1 - w) ^ 2 * (a0 * b0) :=
      mul_le_mul_of_nonneg_left hl0 (sq_nonneg _)
    have t1 : w ^ 2 * (c * l1 ^ 2) ≤ w ^ 2 * (a1 * b1) :=
      mul_le_mul_of_nonneg_left hl1 (sq_nonneg _)
    have t2 : ((1 - w) * w) * (2 * c * l0 * l1) ≤ ((1 - w) * w) * (a0 * b1 + a1 * b0) :=
      mul_le_mul_of_nonneg_left hcross (mul_nonneg hw1' hw0)
    have heqL : c * (l0 + (l1 - l0) * w) ^ 2 = (1 - w) ^ 2 * (c * l0 ^ 2)
        + w ^ 2 * (c * l1 ^ 2) + ((1 - w) * w) * (2 * c * l0 * l1) := by ring
    have heqR : (a0 + (a1 - a0) * w) * (b0 + (b1 - b0) * w) = (1 - w) ^ 2 * (a0 * b0)
        + w ^ 2 * (a1 * b1) + ((1 - w) * w) * (a0 * b1 + a1 * b0) := by ring
    linarith
  exact cone2_nonneg ha hb hX hY hS hab

end

end Grothe.Chaos.Fourth
