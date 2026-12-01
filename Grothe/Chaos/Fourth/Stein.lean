import Grothe.Chaos.Fourth.Moments
import Grothe.Chaos.Fourth.Bernstein

/-!
# Piecewise-`C¹` Gaussian Stein brackets and Sylvester / Schur PSD cones for `Chaos4`

This standalone module bridges the polynomial Ornstein–Uhlenbeck algebra of `Moments.lean` to
analytic `stdGaussian d` integrals of piecewise-polynomial test functions of `r = |F(x)|`, and
proves the `3 × 3`, `4 × 4`, and `6 × 6` diagonal-`(4, 5)` Schur-complement PSD lemmas used by
`Grothe/Chaos/Fourth/SOSSound.lean`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Odd and even `C¹(ℝ)` extensions from `[0, ∞)` via `sgnR` -/

lemma abs_sgnR (t : ℝ) : |sgnR t| = 1 := by
  unfold sgnR; split_ifs <;> norm_num

lemma sgnR_of_pos {t : ℝ} (ht : 0 < t) : sgnR t = 1 := by
  unfold sgnR; split_ifs with h
  · linarith
  · rfl

lemma sgnR_of_neg {t : ℝ} (ht : t < 0) : sgnR t = -1 := by
  unfold sgnR; split_ifs; rfl

/-- Odd extension `t ↦ sgnR(t) * G(|t|)` of `G : ℝ → ℝ` (continuous and `C¹` when `G 0 = 0`). -/
def oddExt (G : ℝ → ℝ) (t : ℝ) : ℝ := sgnR t * G |t|

/-- Even extension `t ↦ H(|t|)` of `H : ℝ → ℝ` (`C¹` when `H' 0 = 0`). -/
def evenExt (H : ℝ → ℝ) (t : ℝ) : ℝ := H |t|

lemma oddExt_of_nonneg {G : ℝ → ℝ} {t : ℝ} (ht : 0 ≤ t) :
    oddExt G t = G t := by
  unfold oddExt sgnR
  split_ifs with h
  · linarith
  · rw [one_mul, abs_of_nonneg ht]

lemma oddExt_of_nonpos {G : ℝ → ℝ} (hG0 : G 0 = 0) {t : ℝ} (ht : t ≤ 0) :
    oddExt G t = -G (-t) := by
  rcases ht.eq_or_lt with rfl | hneg
  · simp [oddExt, hG0]
  · rw [oddExt, sgnR_of_neg hneg, abs_of_neg hneg]; ring

theorem hasDerivAt_oddExt {G φ : ℝ → ℝ} (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0)
    (t : ℝ) : HasDerivAt (oddExt G) (φ |t|) t := by
  rcases lt_trichotomy 0 t with hpos | rfl | hneg
  · rw [abs_of_pos hpos]
    refine (hG t).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds hpos] with y hy
    exact oddExt_of_nonneg (le_of_lt hy)
  · rw [abs_zero]
    have hr : HasDerivWithinAt (oddExt G) (φ 0) (Set.Ici 0) 0 :=
      (hG 0).hasDerivWithinAt.congr (fun y hy ↦ oddExt_of_nonneg hy)
        (oddExt_of_nonneg le_rfl)
    have hneg_d : HasDerivAt (fun y ↦ -G (-y)) (φ 0) 0 := by
      have hc1 : HasDerivAt (fun y ↦ G (-y)) (φ (-0) * -1) 0 :=
        HasDerivAt.comp 0 (hG (-0)) (hasDerivAt_neg 0)
      exact (HasDerivAt.comp 0 (hasDerivAt_neg (G (-0))) hc1).congr_deriv (by norm_num)
    have hl : HasDerivWithinAt (oddExt G) (φ 0) (Set.Iic 0) 0 :=
      hneg_d.hasDerivWithinAt.congr (fun y hy ↦ oddExt_of_nonpos hG0 hy)
        (oddExt_of_nonpos hG0 le_rfl)
    have hu := hl.union hr
    rwa [Set.Iic_union_Ici, hasDerivWithinAt_univ] at hu
  · rw [abs_of_neg hneg]
    have hc : HasDerivAt (fun y ↦ -G (-y)) (φ (-t)) t := by
      have hc1 : HasDerivAt (fun y ↦ G (-y)) (φ (-t) * -1) t :=
        HasDerivAt.comp t (hG (-t)) (hasDerivAt_neg t)
      exact (HasDerivAt.comp t (hasDerivAt_neg (G (-t))) hc1).congr_deriv (by ring)
    refine hc.congr_of_eventuallyEq ?_
    filter_upwards [Iio_mem_nhds hneg] with y hy
    exact oddExt_of_nonpos hG0 (le_of_lt hy)

theorem hasDerivAt_evenExt {H ψ : ℝ → ℝ} (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0)
    (t : ℝ) : HasDerivAt (evenExt H) (sgnR t * ψ |t|) t := by
  rcases lt_trichotomy 0 t with hpos | rfl | hneg
  · rw [sgnR_of_pos hpos, one_mul, abs_of_pos hpos]
    refine (hH t).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds hpos] with y hy
    simp [evenExt, abs_of_pos (Set.mem_Ioi.1 hy)]
  · rw [abs_zero, hψ0, mul_zero]
    have hr : HasDerivWithinAt (evenExt H) 0 (Set.Ici 0) 0 := by
      have h1 : HasDerivWithinAt H (ψ 0) (Set.Ici 0) 0 := (hH 0).hasDerivWithinAt
      rw [hψ0] at h1
      exact h1.congr (fun y hy ↦ by simp [evenExt, abs_of_nonneg (Set.mem_Ici.1 hy)])
        (by simp [evenExt])
    have hneg_d : HasDerivAt (fun y ↦ H (-y)) 0 0 :=
      (HasDerivAt.comp 0 (hH (-0)) (hasDerivAt_neg 0)).congr_deriv (by simp [hψ0])
    have hl : HasDerivWithinAt (evenExt H) 0 (Set.Iic 0) 0 :=
      hneg_d.hasDerivWithinAt.congr
        (fun y hy ↦ by simp [evenExt, abs_of_nonpos (Set.mem_Iic.1 hy)])
        (by simp [evenExt])
    have hu := hl.union hr
    rwa [Set.Iic_union_Ici, hasDerivWithinAt_univ] at hu
  · rw [sgnR_of_neg hneg, abs_of_neg hneg]
    have hc : HasDerivAt (fun y ↦ H (-y)) (-1 * ψ (-t)) t :=
      (HasDerivAt.comp t (hH (-t)) (hasDerivAt_neg t)).congr_deriv (by ring)
    refine hc.congr_of_eventuallyEq ?_
    filter_upwards [Iio_mem_nhds hneg] with y hy
    simp [evenExt, abs_of_neg (Set.mem_Iio.1 hy)]

/-! ### Section 2: Polynomially bounded `C¹` tests and Gaussian Stein IBP -/

structure PolyBoundC1 (g g' : ℝ → ℝ) (M : ℝ) (k : ℕ) : Prop where
  deriv : ∀ t, HasDerivAt g (g' t) t
  nonneg : 0 ≤ M
  bound : ∀ t, |g t| ≤ M * (1 + t ^ (2 * k))
  bound' : ∀ t, |g' t| ≤ M * (1 + t ^ (2 * k))

lemma polyBoundC1_oddExt {G φ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |G r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |φ r| ≤ M * (1 + r ^ (2 * k))) :
    PolyBoundC1 (oddExt G) (fun t ↦ φ |t|) M k where
  deriv := hasDerivAt_oddExt hG hG0
  nonneg := hM
  bound t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    calc |oddExt G t| = |sgnR t| * |G (|t|)| := abs_mul _ _
      _ = |G (|t|)| := by rw [abs_sgnR, one_mul]
      _ ≤ M * (1 + |t| ^ (2 * k)) := hb |t| (abs_nonneg t)
      _ = M * (1 + t ^ (2 * k)) := by rw [hpow]
  bound' t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    simpa [hpow] using hb' |t| (abs_nonneg t)

lemma polyBoundC1_evenExt {H ψ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |H r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |ψ r| ≤ M * (1 + r ^ (2 * k))) :
    PolyBoundC1 (evenExt H) (fun t ↦ sgnR t * ψ |t|) M k where
  deriv := hasDerivAt_evenExt hH hψ0
  nonneg := hM
  bound t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    simpa [evenExt, hpow] using hb |t| (abs_nonneg t)
  bound' t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    calc |sgnR t * ψ (|t|)| = |sgnR t| * |ψ (|t|)| := abs_mul _ _
      _ = |ψ (|t|)| := by rw [abs_sgnR, one_mul]
      _ ≤ M * (1 + |t| ^ (2 * k)) := hb' |t| (abs_nonneg t)
      _ = M * (1 + t ^ (2 * k)) := by rw [hpow]

section stein_ibp

variable {d : ℕ} {g g' : ℝ → ℝ} {M : ℝ} {k : ℕ} (hg : PolyBoundC1 g g' M k)
include hg

lemma PolyBoundC1.integrable (P F : MvPolynomial (Fin d) ℝ) :
    Integrable (fun x ↦ eval x P * g (eval x F)) (stdGaussian d) := by
  have hgc : Continuous g := continuous_iff_continuousAt.2 fun t ↦ (hg.deriv t).continuousAt
  refine integrable_of_abs_le_eval
    ((continuous_eval P).mul (hgc.comp (continuous_eval F))).aestronglyMeasurable
    (C M * (1 + F ^ (2 * k)) * (1 + P * P)) fun x ↦ ?_
  have hP : |eval x P| ≤ 1 + eval x P * eval x P := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval x P - 1), sq_nonneg (eval x P + 1)]
  have hgb := hg.bound (eval x F)
  have hM := hg.nonneg
  have hprod : |eval x P * g (eval x F)|
      ≤ (1 + eval x P * eval x P) * (M * (1 + eval x F ^ (2 * k))) := by
    rw [abs_mul]
    exact mul_le_mul hP hgb (abs_nonneg _) (add_nonneg zero_le_one (mul_self_nonneg _))
  simp only [map_mul, map_add, map_one, map_pow, eval_C]
  linarith

lemma PolyBoundC1.integrable' (P F : MvPolynomial (Fin d) ℝ) :
    Integrable (fun x ↦ eval x P * g' (eval x F)) (stdGaussian d) := by
  have hg'_eq : g' = _root_.deriv g := funext fun t ↦ (hg.deriv t).deriv.symm
  have hm : Measurable g' := hg'_eq ▸ measurable_deriv g
  refine integrable_of_abs_le_eval
    ((continuous_eval P).measurable.mul
      (hm.comp (continuous_eval F).measurable)).aestronglyMeasurable
    (C M * (1 + F ^ (2 * k)) * (1 + P * P)) fun x ↦ ?_
  have hP : |eval x P| ≤ 1 + eval x P * eval x P := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval x P - 1), sq_nonneg (eval x P + 1)]
  have hgb := hg.bound' (eval x F)
  have hM := hg.nonneg
  have hprod : |eval x P * g' (eval x F)|
      ≤ (1 + eval x P * eval x P) * (M * (1 + eval x F ^ (2 * k))) := by
    rw [abs_mul]
    exact mul_le_mul hP hgb (abs_nonneg _) (add_nonneg zero_le_one (mul_self_nonneg _))
  simp only [map_mul, map_add, map_one, map_pow, eval_C]
  linarith

lemma PolyBoundC1.stein_coord (P F : MvPolynomial (Fin d) ℝ) (j : Fin d) :
    ∫ x, eval x (X j * P) * g (eval x F) ∂(stdGaussian d)
      = ∫ x, (eval x (pderiv j P) * g (eval x F)
          + eval x (P * pderiv j F) * g' (eval x F)) ∂(stdGaussian d) := by
  have h1 := hg.integrable (pderiv j P) F
  have h2 := hg.integrable' (P * pderiv j F) F
  have hxP : Integrable (fun x ↦ x j * (eval x P * g (eval x F))) (stdGaussian d) :=
    (hg.integrable (X j * P) F).congr (Filter.Eventually.of_forall fun x ↦ by
      simp only [map_mul, eval_X]; ring)
  have hsc := stein_coordinate j (fun x ↦ eval x P * g (eval x F))
    (fun x ↦ eval x (pderiv j P) * g (eval x F) + eval x (P * pderiv j F) * g' (eval x F))
    (hg.integrable P F) (h1.add h2) hxP fun x ↦ by
      have hp := hasDerivAt_eval_update P x j (x j)
      have hf := hasDerivAt_eval_update F x j (x j)
      rw [Function.update_eq_self] at hp hf
      have hdg : HasDerivAt g (g' (eval x F)) (eval (Function.update x j (x j)) F) := by
        rw [Function.update_eq_self]; exact hg.deriv _
      refine (hp.mul (hdg.comp (x j) hf)).congr_deriv ?_
      dsimp only [Function.comp_apply]
      rw [Function.update_eq_self]
      simp only [map_mul]; ring
  rw [hsc]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by
    simp only [map_mul, eval_X]; ring)

/-- **Universal Stein Identity A (`Chaos4`)**: for `ouL F = -(4 * F)` and any polynomial `W`,
`E[(4 τ₁ g'(F) - 4 F g(F)) W + Γ(F, W) g(F)] = 0`. -/
theorem PolyBoundC1.chaos4_stein_F
    {F : MvPolynomial (Fin d) ℝ} (hF : ouL F = -(4 * F))
    (W : MvPolynomial (Fin d) ℝ) :
    ∫ x, ((4 * eval x (tau1 F) * g' (eval x F) - 4 * eval x F * g (eval x F)) * eval x W
        + eval x (gam F W) * g (eval x F)) ∂(stdGaussian d) = 0 := by
  have hsum : ∑ j : Fin d, ∫ x, (eval x (pderiv j (pderiv j F * W)) * g (eval x F)
        + eval x (pderiv j F * W * pderiv j F) * g' (eval x F)
        - eval x (X j * (pderiv j F * W)) * g (eval x F)) ∂(stdGaussian d) = 0 := by
    refine Finset.sum_eq_zero fun j _ ↦ ?_
    have hi1 : Integrable (fun x ↦ eval x (pderiv j (pderiv j F * W)) * g (eval x F)
        + eval x (pderiv j F * W * pderiv j F) * g' (eval x F)) (stdGaussian d) :=
      (hg.integrable (pderiv j (pderiv j F * W)) F).add
        (hg.integrable' (pderiv j F * W * pderiv j F) F)
    have hi2 := hg.integrable (X j * (pderiv j F * W)) F
    rw [integral_sub hi1 hi2, hg.stein_coord (pderiv j F * W) F j, sub_self]
  have hint : ∀ j : Fin d, Integrable (fun x ↦
      eval x (pderiv j (pderiv j F * W)) * g (eval x F)
        + eval x (pderiv j F * W * pderiv j F) * g' (eval x F)
        - eval x (X j * (pderiv j F * W)) * g (eval x F)) (stdGaussian d) := fun j ↦
    ((hg.integrable (pderiv j (pderiv j F * W)) F).add
      (hg.integrable' (pderiv j F * W * pderiv j F) F)).sub
      (hg.integrable (X j * (pderiv j F * W)) F)
  rw [← integral_finsetSum Finset.univ (fun j _ ↦ hint j)] at hsum
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hsum
  have houL : -4 * eval x F = ∑ j : Fin d,
      (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F)) := by
    have h1 := congrArg (eval x) hF
    rw [ouL_apply] at h1
    simp only [map_sum, map_sub, map_mul, eval_X, map_neg, map_ofNat] at h1
    linarith
  have htau : 4 * eval x (tau1 F) = ∑ j : Fin d, eval x (pderiv j F) ^ 2 := by
    unfold tau1 gam; simp only [map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ ↦ by ring
  have hgam : eval x (gam F W) = ∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) := by
    unfold gam; simp only [map_sum, map_mul]
  have h4F : -4 * eval x F * g (eval x F) * eval x W
      = ∑ j : Fin d, (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F))
          * g (eval x F) * eval x W := by
    rw [houL, Finset.sum_mul, Finset.sum_mul]
  calc (4 * eval x (tau1 F) * g' (eval x F) - 4 * eval x F * g (eval x F)) * eval x W
        + eval x (gam F W) * g (eval x F)
      = (4 * eval x (tau1 F)) * g' (eval x F) * eval x W
        + (-4 * eval x F * g (eval x F) * eval x W)
        + eval x (gam F W) * g (eval x F) := by ring
    _ = (∑ j : Fin d, eval x (pderiv j F) ^ 2 * g' (eval x F) * eval x W)
        + (∑ j : Fin d, (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F))
            * g (eval x F) * eval x W)
        + (∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) * g (eval x F)) := by
        rw [htau, h4F, hgam, Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
    _ = ∑ j : Fin d, (eval x (pderiv j (pderiv j F * W)) * g (eval x F)
        + eval x (pderiv j F * W * pderiv j F) * g' (eval x F)
        - eval x (X j * (pderiv j F * W)) * g (eval x F)) := by
        rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun j _ ↦ ?_
        simp only [pderiv_mul, map_add, map_mul, eval_X]
        ring

/-- **Universal Stein Identity B**: for any polynomials `F, W`,
`E[Γ(F, W) g'(F) + (ouL W) g(F)] = 0`. -/
theorem PolyBoundC1.stein_ouL (F W : MvPolynomial (Fin d) ℝ) :
    ∫ x, (eval x (gam F W) * g' (eval x F) + eval x (ouL W) * g (eval x F))
      ∂(stdGaussian d) = 0 := by
  have hsum : ∑ j : Fin d, ∫ x, (eval x (pderiv j (pderiv j W)) * g (eval x F)
        + eval x (pderiv j W * pderiv j F) * g' (eval x F)
        - eval x (X j * pderiv j W) * g (eval x F)) ∂(stdGaussian d) = 0 := by
    refine Finset.sum_eq_zero fun j _ ↦ ?_
    have hi1 : Integrable (fun x ↦ eval x (pderiv j (pderiv j W)) * g (eval x F)
        + eval x (pderiv j W * pderiv j F) * g' (eval x F)) (stdGaussian d) :=
      (hg.integrable (pderiv j (pderiv j W)) F).add
        (hg.integrable' (pderiv j W * pderiv j F) F)
    have hi2 := hg.integrable (X j * pderiv j W) F
    rw [integral_sub hi1 hi2, hg.stein_coord (pderiv j W) F j, sub_self]
  have hint : ∀ j : Fin d, Integrable (fun x ↦
      eval x (pderiv j (pderiv j W)) * g (eval x F)
        + eval x (pderiv j W * pderiv j F) * g' (eval x F)
        - eval x (X j * pderiv j W) * g (eval x F)) (stdGaussian d) := fun j ↦
    ((hg.integrable (pderiv j (pderiv j W)) F).add
      (hg.integrable' (pderiv j W * pderiv j F) F)).sub
      (hg.integrable (X j * pderiv j W) F)
  rw [← integral_finsetSum Finset.univ (fun j _ ↦ hint j)] at hsum
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hsum
  unfold gam
  rw [ouL_apply]
  simp only [map_sum, map_sub, map_mul, eval_X, Finset.sum_mul, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ ↦ by ring

end stein_ibp

/-! ### Section 3: Zero-mean Malliavin–Stein brackets on `r = |F(x)|` -/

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

/-! ### Section 4: Sylvester (`3 × 3`, `4 × 4`) and `6 × 6` Schur PSD completions -/

def symDet3 (a00 a01 a02 a11 a12 a22 : ℝ) : ℝ :=
  a00 * (a11 * a22 - a12 ^ 2) - a01 * (a01 * a22 - a12 * a02) + a02 * (a01 * a12 - a11 * a02)

def symDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ) : ℝ :=
  a00 * symDet3 a11 a12 a13 a22 a23 a33
    - a01 * (a01 * (a22 * a33 - a23 ^ 2) - a12 * (a02 * a33 - a23 * a03)
      + a13 * (a02 * a23 - a22 * a03))
    + a02 * (a01 * (a12 * a33 - a13 * a23) - a11 * (a02 * a33 - a03 * a23)
      + a13 * (a02 * a13 - a12 * a03))
    - a03 * (a01 * (a12 * a23 - a22 * a13) - a11 * (a02 * a23 - a22 * a03)
      + a12 * (a02 * a13 - a12 * a03))

lemma evalInt_eq_symDet3 (a00 a01 a02 a11 a12 a22 : List Int) (x : ℝ) :
    evalInt (pSymDet3 a00 a01 a02 a11 a12 a22) x
      = symDet3 (evalInt a00 x) (evalInt a01 x) (evalInt a02 x)
          (evalInt a11 x) (evalInt a12 x) (evalInt a22 x) := by
  rw [evalInt_pSymDet3]; rfl

lemma evalInt_eq_symDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) (x : ℝ) :
    evalInt (pSymDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) x
      = symDet4 (evalInt a00 x) (evalInt a01 x) (evalInt a02 x) (evalInt a03 x)
          (evalInt a11 x) (evalInt a12 x) (evalInt a13 x)
          (evalInt a22 x) (evalInt a23 x) (evalInt a33 x) := by
  rw [evalInt_pSymDet4, evalInt_eq_symDet3]; rfl

lemma quad3_nonneg {a00 a01 a02 a11 a12 a22 x0 x1 x2 : ℝ}
    (hd1 : 0 < a00) (hd2 : 0 < a00 * a11 - a01 ^ 2)
    (hd3 : 0 ≤ symDet3 a00 a01 a02 a11 a12 a22) :
    0 ≤ a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a12 * (x1 * x2) := by
  set d2 := a00 * a11 - a01 ^ 2
  set d3 := symDet3 a00 a01 a02 a11 a12 a22
  have hpos : 0 < a00 * d2 := mul_pos hd1 hd2
  have hid : a00 * d2 * (a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2
        + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a12 * (x1 * x2))
      = d2 * (a00 * x0 + a01 * x1 + a02 * x2) ^ 2
        + (d2 * x1 + (a00 * a12 - a01 * a02) * x2) ^ 2
        + a00 * d3 * x2 ^ 2 := by
    simp only [d2, d3, symDet3]; ring
  have hnn : 0 ≤ a00 * d2 * (a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a12 * (x1 * x2)) := by
    rw [hid]
    have h3 : 0 ≤ a00 * d3 * x2 ^ 2 := mul_nonneg (mul_nonneg hd1.le hd3) (sq_nonneg _)
    positivity
  exact nonneg_of_mul_nonneg_right hnn hpos

lemma quad4_nonneg {a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 x0 x1 x2 x3 : ℝ}
    (hd1 : 0 < a00) (hd2 : 0 < a00 * a11 - a01 ^ 2)
    (hd3 : 0 < symDet3 a00 a01 a02 a11 a12 a22)
    (hd4 : 0 ≤ symDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) :
    0 ≤ a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2 + a33 * x3 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a03 * (x0 * x3)
      + 2 * a12 * (x1 * x2) + 2 * a13 * (x1 * x3) + 2 * a23 * (x2 * x3) := by
  set d2 := a00 * a11 - a01 ^ 2
  set d3 := symDet3 a00 a01 a02 a11 a12 a22
  set d4 := symDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33
  set m12 := a00 * a12 - a01 * a02
  set m13 := a00 * a13 - a01 * a03
  set m23 := a00 * (a11 * a23 - a13 * a12) - a01 * (a01 * a23 - a13 * a02)
      + a03 * (a01 * a12 - a11 * a02)
  have hpos : 0 < a00 * d2 * d3 := mul_pos (mul_pos hd1 hd2) hd3
  have hid : a00 * d2 * d3 * (a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2 + a33 * x3 ^ 2
        + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a03 * (x0 * x3)
        + 2 * a12 * (x1 * x2) + 2 * a13 * (x1 * x3) + 2 * a23 * (x2 * x3))
      = d2 * d3 * (a00 * x0 + a01 * x1 + a02 * x2 + a03 * x3) ^ 2
        + d3 * (d2 * x1 + m12 * x2 + m13 * x3) ^ 2
        + a00 * (d3 * x2 + m23 * x3) ^ 2
        + a00 * d2 * d4 * x3 ^ 2 := by
    simp only [d2, d3, d4, m12, m13, m23, symDet3, symDet4]; ring
  have hnn : 0 ≤ a00 * d2 * d3 * (a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2 + a33 * x3 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a03 * (x0 * x3)
      + 2 * a12 * (x1 * x2) + 2 * a13 * (x1 * x3) + 2 * a23 * (x2 * x3)) := by
    rw [hid]
    have h4 : 0 ≤ a00 * d2 * d4 * x3 ^ 2 :=
      mul_nonneg (mul_nonneg (mul_pos hd1 hd2).le hd4) (sq_nonneg _)
    positivity
  exact nonneg_of_mul_nonneg_right hnn hpos

/-- `4 × 4` Sylvester PSD completion in pivot order `(1, 2, 3, 0)`. -/
theorem quad4_perm1230_nonneg {a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 x0 x1 x2 x3 : ℝ}
    (hd1 : 0 < a11) (hd2 : 0 < a11 * a22 - a12 ^ 2)
    (hd3 : 0 < symDet3 a11 a12 a13 a22 a23 a33)
    (hd4 : 0 ≤ symDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) :
    0 ≤ a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2 + a33 * x3 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a03 * (x0 * x3)
      + 2 * a12 * (x1 * x2) + 2 * a13 * (x1 * x3) + 2 * a23 * (x2 * x3) := by
  have hd4' : 0 ≤ symDet4 a11 a12 a13 a01 a22 a23 a02 a33 a03 a00 := by
    refine hd4.trans_eq ?_
    unfold symDet4 symDet3
    ring
  have h := quad4_nonneg (x0 := x1) (x1 := x2) (x2 := x3) (x3 := x0) hd1 hd2 hd3 hd4'
  linarith

/-- Pointwise nonnegativity of the `4 × 4` gradient Gram form `(sgnR(F) DF, Du_1, Du_2, Du_3)`. -/
theorem gram4_eval_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ)
    {a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ}
    (hd1 : 0 < a11) (hd2 : 0 < a11 * a22 - a12 ^ 2)
    (hd3 : 0 < symDet3 a11 a12 a13 a22 a23 a33)
    (hd4 : 0 ≤ symDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) :
    0 ≤ 4 * a00 * eval x (tau1 F)
      + 4 * a01 * s1Val F x + 4 * a02 * s2Val F x + 4 * a03 * s3Val F x
      + a11 * eval x (gam (u1Poly F) (u1Poly F))
      + 2 * a12 * eval x (gam (u1Poly F) (u2Poly F))
      + a22 * eval x (gam (u2Poly F) (u2Poly F))
      + 2 * a13 * eval x (gam (u1Poly F) (u3Poly F))
      + 2 * a23 * eval x (gam (u2Poly F) (u3Poly F))
      + a33 * eval x (gam (u3Poly F) (u3Poly F)) := by
  set v0 : Fin d → ℝ := fun j ↦ sgnR (eval x F) * eval x (pderiv j F)
  set v1 : Fin d → ℝ := fun j ↦ eval x (pderiv j (u1Poly F))
  set v2 : Fin d → ℝ := fun j ↦ eval x (pderiv j (u2Poly F))
  set v3 : Fin d → ℝ := fun j ↦ eval x (pderiv j (u3Poly F))
  have hsum : 0 ≤ ∑ j : Fin d,
      (a00 * (v0 j) ^ 2 + a11 * (v1 j) ^ 2 + a22 * (v2 j) ^ 2 + a33 * (v3 j) ^ 2
        + 2 * a01 * (v0 j * v1 j) + 2 * a02 * (v0 j * v2 j) + 2 * a03 * (v0 j * v3 j)
        + 2 * a12 * (v1 j * v2 j) + 2 * a13 * (v1 j * v3 j) + 2 * a23 * (v2 j * v3 j)) :=
    Finset.sum_nonneg fun j _ ↦ quad4_perm1230_nonneg hd1 hd2 hd3 hd4
  refine hsum.trans_eq ?_
  have hv0_sq : ∀ j : Fin d, (v0 j) ^ 2 = (eval x (pderiv j F)) ^ 2 := fun j ↦ by
    simp only [v0, mul_pow, sgnR_sq, one_mul]
  unfold tau1 s1Val s2Val s3Val gam
  simp only [map_mul, eval_C, map_sum, Finset.mul_sum, ← Finset.sum_add_distrib, hv0_sq, v0, v1, v2,
    v3]
  exact Finset.sum_congr rfl fun j _ ↦ by ring

/-- Pointwise nonnegativity of the `3 × 3` `(Du_1, Du_2, Du_3)` tail Gram form. -/
theorem gram3_eval_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ)
    {m0 m1 m2 m3 m4 m5 : ℝ}
    (hd1 : 0 < m0) (hd2 : 0 < m0 * m2 - m1 ^ 2) (hd3 : 0 ≤ symDet3 m0 m1 m3 m2 m4 m5) :
    0 ≤ m0 * eval x (gam (u1Poly F) (u1Poly F))
      + 2 * m1 * eval x (gam (u1Poly F) (u2Poly F))
      + m2 * eval x (gam (u2Poly F) (u2Poly F))
      + 2 * m3 * eval x (gam (u1Poly F) (u3Poly F))
      + 2 * m4 * eval x (gam (u2Poly F) (u3Poly F))
      + m5 * eval x (gam (u3Poly F) (u3Poly F)) := by
  have hsum : 0 ≤ ∑ j : Fin d,
      (m0 * (eval x (pderiv j (u1Poly F))) ^ 2
        + m2 * (eval x (pderiv j (u2Poly F))) ^ 2
        + m5 * (eval x (pderiv j (u3Poly F))) ^ 2
        + 2 * m1 * (eval x (pderiv j (u1Poly F)) * eval x (pderiv j (u2Poly F)))
        + 2 * m3 * (eval x (pderiv j (u1Poly F)) * eval x (pderiv j (u3Poly F)))
        + 2 * m4 * (eval x (pderiv j (u2Poly F)) * eval x (pderiv j (u3Poly F)))) :=
    Finset.sum_nonneg fun j _ ↦ quad3_nonneg hd1 hd2 hd3
  refine hsum.trans_eq ?_
  unfold gam
  simp only [map_sum, map_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ ↦ by ring

/-- Diagonal-`(4, 5)` Schur-complement reduction from `6 × 6` to `4 × 4` (matching `schur4From6`,
where `M` is scaled by `M_Q` and `q4Two, q5Two, qu24, qu34` are unscaled by `M_Q`, with
`halfScale = M_Q / 4`). -/
theorem schur6_quad_nonneg
    {m00 m01 m02 m03 m11 m12 m13 m22 m23 m33 : ℝ}
    {c40 c41 c42 c43 c50 c51 c52 c53 qu24 qu34 mq : ℝ}
    {z0 z1 z2 z3 z4 z5 : ℝ}
    (hmq : 0 < mq) (hqu24 : 0 < qu24) (hqu34 : 0 < qu34)
    (hschur : 0 ≤
      (qu24 * qu34 * m00 - (mq / 4) * (qu34 * c40 * c40 + qu24 * c50 * c50)) * z0 ^ 2
      + (qu24 * qu34 * m11 - (mq / 4) * (qu34 * c41 * c41 + qu24 * c51 * c51)) * z1 ^ 2
      + (qu24 * qu34 * m22 - (mq / 4) * (qu34 * c42 * c42 + qu24 * c52 * c52)) * z2 ^ 2
      + (qu24 * qu34 * m33 - (mq / 4) * (qu34 * c43 * c43 + qu24 * c53 * c53)) * z3 ^ 2
      + 2 * (qu24 * qu34 * m01 - (mq / 4) * (qu34 * c40 * c41 + qu24 * c50 * c51)) * (z0 * z1)
      + 2 * (qu24 * qu34 * m02 - (mq / 4) * (qu34 * c40 * c42 + qu24 * c50 * c52)) * (z0 * z2)
      + 2 * (qu24 * qu34 * m03 - (mq / 4) * (qu34 * c40 * c43 + qu24 * c50 * c53)) * (z0 * z3)
      + 2 * (qu24 * qu34 * m12 - (mq / 4) * (qu34 * c41 * c42 + qu24 * c51 * c52)) * (z1 * z2)
      + 2 * (qu24 * qu34 * m13 - (mq / 4) * (qu34 * c41 * c43 + qu24 * c51 * c53)) * (z1 * z3)
      + 2 * (qu24 * qu34 * m23 - (mq / 4) * (qu34 * c42 * c43 + qu24 * c52 * c53)) * (z2 * z3)) :
    0 ≤ (m00 * z0 ^ 2 + m11 * z1 ^ 2 + m22 * z2 ^ 2 + m33 * z3 ^ 2
          + 2 * m01 * (z0 * z1) + 2 * m02 * (z0 * z2) + 2 * m03 * (z0 * z3)
          + 2 * m12 * (z1 * z2) + 2 * m13 * (z1 * z3) + 2 * m23 * (z2 * z3))
      + mq * ((c40 * z0 + c41 * z1 + c42 * z2 + c43 * z3) * z4 + qu24 * z4 ^ 2
            + (c50 * z0 + c51 * z1 + c52 * z2 + c53 * z3) * z5 + qu34 * z5 ^ 2) := by
  have hpos : 0 < qu24 * qu34 := mul_pos hqu24 hqu34
  set L4 := c40 * z0 + c41 * z1 + c42 * z2 + c43 * z3
  set L5 := c50 * z0 + c51 * z1 + c52 * z2 + c53 * z3
  have hid : (qu24 * qu34) * ((m00 * z0 ^ 2 + m11 * z1 ^ 2 + m22 * z2 ^ 2 + m33 * z3 ^ 2
          + 2 * m01 * (z0 * z1) + 2 * m02 * (z0 * z2) + 2 * m03 * (z0 * z3)
          + 2 * m12 * (z1 * z2) + 2 * m13 * (z1 * z3) + 2 * m23 * (z2 * z3))
        + mq * (L4 * z4 + qu24 * z4 ^ 2 + L5 * z5 + qu34 * z5 ^ 2))
      = (mq / 4) * qu34 * (2 * qu24 * z4 + L4) ^ 2
        + (mq / 4) * qu24 * (2 * qu34 * z5 + L5) ^ 2
        + ((qu24 * qu34 * m00 - (mq / 4) * (qu34 * c40 * c40 + qu24 * c50 * c50)) * z0 ^ 2
          + (qu24 * qu34 * m11 - (mq / 4) * (qu34 * c41 * c41 + qu24 * c51 * c51)) * z1 ^ 2
          + (qu24 * qu34 * m22 - (mq / 4) * (qu34 * c42 * c42 + qu24 * c52 * c52)) * z2 ^ 2
          + (qu24 * qu34 * m33 - (mq / 4) * (qu34 * c43 * c43 + qu24 * c53 * c53)) * z3 ^ 2
          + 2 * (qu24 * qu34 * m01 - (mq / 4) * (qu34 * c40 * c41 + qu24 * c50 * c51)) * (z0 * z1)
          + 2 * (qu24 * qu34 * m02 - (mq / 4) * (qu34 * c40 * c42 + qu24 * c50 * c52)) * (z0 * z2)
          + 2 * (qu24 * qu34 * m03 - (mq / 4) * (qu34 * c40 * c43 + qu24 * c50 * c53)) * (z0 * z3)
          + 2 * (qu24 * qu34 * m12 - (mq / 4) * (qu34 * c41 * c42 + qu24 * c51 * c52)) * (z1 * z2)
          + 2 * (qu24 * qu34 * m13 - (mq / 4) * (qu34 * c41 * c43 + qu24 * c51 * c53)) * (z1 * z3)
          + 2 * (qu24 * qu34 * m23 - (mq / 4) * (qu34 * c42 * c43 + qu24 * c52 * c53)) * (z2 * z3))
        := by
    simp only [L4, L5]; ring
  have hnn : 0 ≤ (qu24 * qu34) * ((m00 * z0 ^ 2 + m11 * z1 ^ 2 + m22 * z2 ^ 2 + m33 * z3 ^ 2
          + 2 * m01 * (z0 * z1) + 2 * m02 * (z0 * z2) + 2 * m03 * (z0 * z3)
          + 2 * m12 * (z1 * z2) + 2 * m13 * (z1 * z3) + 2 * m23 * (z2 * z3))
        + mq * (L4 * z4 + qu24 * z4 ^ 2 + L5 * z5 + qu34 * z5 ^ 2)) := by
    rw [hid]
    have hsq1 : 0 ≤ (mq / 4) * qu34 * (2 * qu24 * z4 + L4) ^ 2 := by positivity
    have hsq2 : 0 ≤ (mq / 4) * qu24 * (2 * qu34 * z5 + L5) ^ 2 := by positivity
    linarith
  exact nonneg_of_mul_nonneg_right hnn hpos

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
