import Grothe.Chaos.Third.Moments

/-!
# Piecewise-`C¹` Gaussian Stein calculus and Sylvester PSD cones for real third chaos

This module bridges the polynomial Ornstein–Uhlenbeck algebra of `Chaos3Moments.lean` to analytic
`stdGaussian d` integrals of piecewise-polynomial test functions of `r = |F(x)|`, and proves the
Sylvester positive-semidefiniteness lemmas (`2 × 2`, `3 × 3`, `4 × 4`) used by the collar and bulk
SOS certificates:

* **Two universal Gaussian Stein identities** (`PolyBoundC1.chaos3_stein_F` and
  `PolyBoundC1.stein_ouL`): any polynomially bounded `C¹(ℝ)` test `g` satisfies
  `E[(3 τ g'(F) - 3 F g(F)) W + Γ(F, W) g(F)] = 0` (when `ouL F = -3 F`) and
  `E[Γ(F, W) g'(F) + (ouL W) g(F)] = 0`.
* **Odd and even `C¹` extensions from `[0, ∞)` to `ℝ`** (`hasDerivAt_oddExt`,
  `hasDerivAt_evenExt`): extending `G` with `G(0) = 0` by `sgn(t) G(|t|)` and `H` with `H'(0) = 0`
  by `H(|t|)` yields globally `C¹(ℝ)` tests, proving zero Gaussian expectation for all seven
  Malliavin–Stein brackets (`Br₁, Br₂, Br₃, Br₈, Br₄, Br₇, Br₉`).
* **Sylvester leading-minor PSD completions** (`quad2_nonneg`, `quad3_nonneg`, `quad4_nonneg`):
  exact polynomial Jacobi sum-of-squares identities for symmetric `2 × 2`, `3 × 3`, and `4 × 4`
  forms.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial

namespace Grothe.Chaos.Third


noncomputable section

/-! ### Section 1: Real sign function and `C¹` odd/even extensions -/

/-- Real sign function `sgn(t) ∈ {-1, 0, 1}`. -/
def realSgn (t : ℝ) : ℝ :=
  if 0 < t then 1 else if t < 0 then -1 else 0

@[simp] lemma realSgn_zero : realSgn 0 = 0 := by simp [realSgn]

lemma realSgn_of_pos {t : ℝ} (ht : 0 < t) : realSgn t = 1 := by simp [realSgn, ht]

lemma realSgn_of_neg {t : ℝ} (ht : t < 0) : realSgn t = -1 := by
  have hnp : ¬ 0 < t := not_lt.2 ht.le
  simp [realSgn, hnp, ht]

lemma realSgn_sq_le_one (t : ℝ) : realSgn t ^ 2 ≤ 1 := by
  unfold realSgn; split_ifs <;> norm_num

lemma abs_realSgn_le_one (t : ℝ) : |realSgn t| ≤ 1 := by
  unfold realSgn; split_ifs <;> norm_num

lemma mul_realSgn_self (t : ℝ) : t * realSgn t = |t| := by
  rcases lt_trichotomy 0 t with h | rfl | h
  · rw [realSgn_of_pos h, mul_one, abs_of_pos h]
  · simp
  · rw [realSgn_of_neg h, abs_of_neg h]; ring

/-- Odd extension `t ↦ sgn(t) G(|t|)` of `G : ℝ → ℝ`. -/
def oddExt (G : ℝ → ℝ) (t : ℝ) : ℝ := realSgn t * G |t|

/-- Even extension `t ↦ H(|t|)` of `H : ℝ → ℝ`. -/
def evenExt (H : ℝ → ℝ) (t : ℝ) : ℝ := H |t|

lemma oddExt_of_nonneg {G : ℝ → ℝ} (hG0 : G 0 = 0) {t : ℝ} (ht : 0 ≤ t) :
    oddExt G t = G t := by
  rcases ht.eq_or_lt with rfl | hpos
  · simp [oddExt, hG0]
  · simp [oddExt, realSgn_of_pos hpos, abs_of_pos hpos]

lemma oddExt_of_nonpos {G : ℝ → ℝ} (hG0 : G 0 = 0) {t : ℝ} (ht : t ≤ 0) :
    oddExt G t = -G (-t) := by
  rcases ht.eq_or_lt with rfl | hneg
  · simp [oddExt, hG0]
  · simp [oddExt, realSgn_of_neg hneg, abs_of_neg hneg]

/-- If `G` is everywhere differentiable with derivative `φ` and `G 0 = 0`, then `oddExt G` is
everywhere differentiable on `ℝ` with derivative `t ↦ φ |t|`. -/
theorem hasDerivAt_oddExt {G φ : ℝ → ℝ} (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0)
    (t : ℝ) : HasDerivAt (oddExt G) (φ |t|) t := by
  rcases lt_trichotomy 0 t with hpos | rfl | hneg
  · rw [abs_of_pos hpos]
    refine (hG t).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds hpos] with y hy
    exact oddExt_of_nonneg hG0 (le_of_lt hy)
  · rw [abs_zero]
    have hr : HasDerivWithinAt (oddExt G) (φ 0) (Set.Ici 0) 0 :=
      (hG 0).hasDerivWithinAt.congr (fun y hy ↦ oddExt_of_nonneg hG0 hy)
        (oddExt_of_nonneg hG0 le_rfl)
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

/-- If `H` is everywhere differentiable with derivative `ψ` and `ψ 0 = 0`, then `evenExt H` is
everywhere differentiable on `ℝ` with derivative `t ↦ sgn(t) ψ |t|`. -/
theorem hasDerivAt_evenExt {H ψ : ℝ → ℝ} (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0)
    (t : ℝ) : HasDerivAt (evenExt H) (realSgn t * ψ |t|) t := by
  rcases lt_trichotomy 0 t with hpos | rfl | hneg
  · rw [realSgn_of_pos hpos, one_mul, abs_of_pos hpos]
    refine (hH t).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds hpos] with y hy
    simp [evenExt, abs_of_pos (Set.mem_Ioi.1 hy)]
  · simp only [realSgn_zero, zero_mul]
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
  · rw [realSgn_of_neg hneg, abs_of_neg hneg]
    have hc : HasDerivAt (fun y ↦ H (-y)) (-1 * ψ (-t)) t :=
      (HasDerivAt.comp t (hH (-t)) (hasDerivAt_neg t)).congr_deriv (by ring)
    refine hc.congr_of_eventuallyEq ?_
    filter_upwards [Iio_mem_nhds hneg] with y hy
    simp [evenExt, abs_of_neg (Set.mem_Iio.1 hy)]

/-! ### Section 2: Polynomially bounded `C¹` test functions and Gaussian Stein IBP -/

/-- A `C¹(ℝ)` test function with polynomial growth of even degree `2 k`. -/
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
    calc |oddExt G t| = |realSgn t| * |G (|t|)| := abs_mul _ _
      _ ≤ 1 * (M * (1 + |t| ^ (2 * k))) :=
        mul_le_mul (abs_realSgn_le_one t) (hb |t| (abs_nonneg t)) (abs_nonneg _) zero_le_one
      _ = M * (1 + t ^ (2 * k)) := by rw [one_mul, hpow]
  bound' t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    simpa [hpow] using hb' |t| (abs_nonneg t)

lemma polyBoundC1_evenExt {H ψ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |H r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |ψ r| ≤ M * (1 + r ^ (2 * k))) :
    PolyBoundC1 (evenExt H) (fun t ↦ realSgn t * ψ |t|) M k where
  deriv := hasDerivAt_evenExt hH hψ0
  nonneg := hM
  bound t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    simpa [evenExt, hpow] using hb |t| (abs_nonneg t)
  bound' t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    calc |realSgn t * ψ (|t|)| = |realSgn t| * |ψ (|t|)| := abs_mul _ _
      _ ≤ 1 * (M * (1 + |t| ^ (2 * k))) :=
        mul_le_mul (abs_realSgn_le_one t) (hb' |t| (abs_nonneg t)) (abs_nonneg _) zero_le_one
      _ = M * (1 + t ^ (2 * k)) := by rw [one_mul, hpow]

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

/-- Coordinate Stein identity for `x ↦ P(x) g(F(x))`. -/
lemma PolyBoundC1.stein_coord
    (P F : MvPolynomial (Fin d) ℝ) (j : Fin d) :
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

/-- **Universal Stein Identity A**: for `ouL F = -3 F` and any polynomial `W`,
`E[(3 τ g'(F) - 3 F g(F)) W + Γ(F, W) g(F)] = 0`. -/
theorem PolyBoundC1.chaos3_stein_F
    {F : MvPolynomial (Fin d) ℝ} (hF : ouL F = -(3 * F))
    (W : MvPolynomial (Fin d) ℝ) :
    ∫ x, ((3 * eval x (tauP F) * g' (eval x F) - 3 * eval x F * g (eval x F)) * eval x W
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
  have houL : -3 * eval x F = ∑ j : Fin d,
      (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F)) := by
    have h1 := congrArg (eval x) hF
    rw [ouL_apply] at h1
    simp only [map_sum, map_sub, map_mul, eval_X, map_neg, map_ofNat] at h1
    linarith
  have htau : 3 * eval x (tauP F) = ∑ j : Fin d, eval x (pderiv j F) ^ 2 := by
    unfold tauP gam; simp only [map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ ↦ by ring
  have hgam : eval x (gam F W) = ∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) := by
    unfold gam; simp only [map_sum, map_mul]
  have h3F : -3 * eval x F * g (eval x F) * eval x W
      = ∑ j : Fin d, (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F))
          * g (eval x F) * eval x W := by
    rw [houL, Finset.sum_mul, Finset.sum_mul]
  calc (3 * eval x (tauP F) * g' (eval x F) - 3 * eval x F * g (eval x F)) * eval x W
        + eval x (gam F W) * g (eval x F)
      = (3 * eval x (tauP F)) * g' (eval x F) * eval x W
        + (-3 * eval x F * g (eval x F) * eval x W)
        + eval x (gam F W) * g (eval x F) := by ring
    _ = (∑ j : Fin d, eval x (pderiv j F) ^ 2 * g' (eval x F) * eval x W)
        + (∑ j : Fin d, (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F))
            * g (eval x F) * eval x W)
        + (∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) * g (eval x F)) := by
        rw [htau, h3F, hgam, Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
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

/-- Odd-test Stein bracket identity (`Br₁, Br₂, Br₃, Br₈`): for `ouL F = -3 F`, any polynomial `W`,
and `G` with `G 0 = 0`, `G' = φ`,
`E[(3 τ φ(|F|) - 3 |F| G(|F|)) W + sgn(F) Γ(F, W) G(|F|)] = 0`. -/
theorem chaos3_odd_bracket {G φ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hF : ouL F = -(3 * F)) (W : MvPolynomial (Fin d) ℝ)
    (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |G r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |φ r| ≤ M * (1 + r ^ (2 * k))) :
    ∫ x, ((3 * eval x (tauP F) * φ |eval x F| - 3 * |eval x F| * G |eval x F|) * eval x W
        + realSgn (eval x F) * eval x (gam F W) * G |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg := polyBoundC1_oddExt hG hG0 hM hb hb'
  have hst := hg.chaos3_stein_F hF W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  have hmul : eval x F * oddExt G (eval x F) = |eval x F| * G |eval x F| := by
    unfold oddExt
    rw [← mul_assoc, mul_realSgn_self]
  unfold oddExt at *
  linear_combination 3 * eval x W * hmul

/-- Even-test Stein bracket identity (`Br₄, Br₇, Br₉`): for any polynomials `F, W` and `H` with
`H' = ψ`, `ψ 0 = 0`,
`E[sgn(F) Γ(F, W) ψ(|F|) + (ouL W) H(|F|)] = 0`. -/
theorem chaos3_even_bracket {H ψ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (F W : MvPolynomial (Fin d) ℝ)
    (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |H r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |ψ r| ≤ M * (1 + r ^ (2 * k))) :
    ∫ x, (realSgn (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg := polyBoundC1_evenExt hH hψ0 hM hb hb'
  have hst := hg.stein_ouL F W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  unfold evenExt; ring

end brackets

/-! ### Section 4: Sylvester leading-minor PSD completions (`2 × 2`, `3 × 3`, `4 × 4`) -/

/-- `2 × 2` Sylvester PSD completion: if `0 < a00` and `0 ≤ a00 * a11 - a01²`, then the quadratic
form is nonnegative everywhere. -/
lemma quad2_nonneg {a00 a01 a11 x0 x1 : ℝ} (hd1 : 0 < a00) (hd2 : 0 ≤ a00 * a11 - a01 ^ 2) :
    0 ≤ a00 * x0 ^ 2 + 2 * a01 * (x0 * x1) + a11 * x1 ^ 2 := by
  have hid : a00 * (a00 * x0 ^ 2 + 2 * a01 * (x0 * x1) + a11 * x1 ^ 2)
      = (a00 * x0 + a01 * x1) ^ 2 + (a00 * a11 - a01 ^ 2) * x1 ^ 2 := by ring
  have hnn : 0 ≤ a00 * (a00 * x0 ^ 2 + 2 * a01 * (x0 * x1) + a11 * x1 ^ 2) := by
    rw [hid]; exact add_nonneg (sq_nonneg _) (mul_nonneg hd2 (sq_nonneg _))
  exact nonneg_of_mul_nonneg_right hnn hd1

/-- Exact `3 × 3` determinant of a symmetric matrix. -/
def symDet3 (a00 a01 a02 a11 a12 a22 : ℝ) : ℝ :=
  a00 * (a11 * a22 - a12 ^ 2) - a01 * (a01 * a22 - a12 * a02) + a02 * (a01 * a12 - a11 * a02)

/-- `3 × 3` Sylvester PSD completion via Jacobi's sum-of-squares identity. -/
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

/-- Exact `4 × 4` determinant of a symmetric matrix. -/
def symDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ) : ℝ :=
  a00 * (a11 * (a22 * a33 - a23 ^ 2) - a12 * (a12 * a33 - a23 * a13)
      + a13 * (a12 * a23 - a22 * a13))
    - a01 * (a01 * (a22 * a33 - a23 ^ 2) - a12 * (a02 * a33 - a23 * a03)
      + a13 * (a02 * a23 - a22 * a03))
    + a02 * (a01 * (a12 * a33 - a13 * a23) - a11 * (a02 * a33 - a03 * a23)
      + a13 * (a02 * a13 - a12 * a03))
    - a03 * (a01 * (a12 * a23 - a22 * a13) - a11 * (a02 * a23 - a22 * a03)
      + a12 * (a02 * a13 - a12 * a03))

/-- `4 × 4` Sylvester PSD completion via Jacobi's four-square polynomial identity. -/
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

end

end Grothe.Chaos.Third
