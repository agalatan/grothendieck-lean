import Grothe.Chaos.Core.Gaussian

/-!
# Shared piecewise-`C¹` spline gluing and degree-generic Gaussian Stein brackets

This module provides the degree-generic `C¹` gluing, half-line even/odd extensions (`halfLineEven`
for odd chaoses `d = 3, 5, ...`), full-line signed tests (`fullLineSigned` for even chaoses
`d = 4, ...`), polynomial growth bounds (`PolyBoundC1`), and the universal Stein integration-by-parts
identities:

* `PolyBoundC1.chaos_stein_F`: for any degree-`k` chaos `ouL F = -(k * F)` and any polynomial `W`,
  `E[(Γ(F, F) g'(F) - k F g(F)) W + Γ(F, W) g(F)] = 0`.
* `PolyBoundC1.stein_ouL`: for any polynomials `F, W`,
  `E[Γ(F, W) g'(F) + (ouL W) g(F)] = 0`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial

namespace Grothe.Chaos.Core

noncomputable section

/-! ### Section 1: Piecewise-`C¹` gluing and odd/even extensions from `[0, ∞)` -/

/-- Two differentiable functions agreeing to first order at `s` glue to a differentiable one. -/
lemma hasDerivAt_glue {f g f' g' : ℝ → ℝ} (s : ℝ) (hf : ∀ u, HasDerivAt f (f' u) u)
    (hg : ∀ u, HasDerivAt g (g' u) u) (hv : f s = g s) (hd : f' s = g' s) (u : ℝ) :
    HasDerivAt (fun u ↦ if u < s then f u else g u) (if u < s then f' u else g' u) u := by
  rcases lt_trichotomy u s with h | h | h
  · simp only [h, ↓reduceIte]
    refine (hf u).congr_of_eventuallyEq ?_
    filter_upwards [Iio_mem_nhds h] with y hy
    have hy' : y < s := hy
    simp only [hy', ↓reduceIte]
  · subst h
    simp only [lt_self_iff_false, ↓reduceIte]
    have hl : HasDerivWithinAt (fun y ↦ if y < u then f y else g y) (g' u) (Set.Iic u) u := by
      refine ((hf u).hasDerivWithinAt.congr_deriv hd).congr (fun y hy ↦ ?_) ?_
      · by_cases h : y < u
        · simp only [h, ↓reduceIte]
        · simp only [h, ↓reduceIte]
          rw [le_antisymm hy (not_lt.1 h)]
          exact hv.symm
      · simp only [lt_self_iff_false, ↓reduceIte]
        exact hv.symm
    have hr : HasDerivWithinAt (fun y ↦ if y < u then f y else g y) (g' u) (Set.Ici u) u := by
      refine (hg u).hasDerivWithinAt.congr (fun y hy ↦ ?_) ?_
      · have hy' : ¬ y < u := not_lt.2 hy
        simp only [hy', ↓reduceIte]
      · simp only [lt_self_iff_false, ↓reduceIte]
    have h := hl.union hr
    rwa [Set.Iic_union_Ici, hasDerivWithinAt_univ] at h
  · have h' : ¬ u < s := not_lt.2 h.le
    simp only [h', ↓reduceIte]
    refine (hg u).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds h] with y hy
    have hy' : ¬ y < s := not_lt.2 (le_of_lt hy)
    simp only [hy', ↓reduceIte]

/-- Sign function taking `-1` on `(-∞, 0)` and `+1` on `[0, ∞)`. -/
def sgnR (t : ℝ) : ℝ := if t < 0 then -1 else 1

lemma abs_sgnR (t : ℝ) : |sgnR t| = 1 := by
  unfold sgnR; split_ifs <;> norm_num

lemma sgnR_of_pos {t : ℝ} (ht : 0 < t) : sgnR t = 1 := by
  unfold sgnR; split_ifs with h
  · linarith
  · rfl

lemma sgnR_of_neg {t : ℝ} (ht : t < 0) : sgnR t = -1 := by
  unfold sgnR; split_ifs; rfl

/-- Odd extension `t ↦ sgnR(t) * G(|t|)` of `G : ℝ → ℝ` (`C¹` when `G 0 = 0`). -/
def oddExt (G : ℝ → ℝ) (t : ℝ) : ℝ := sgnR t * G |t|

/-- Even extension `t ↦ H(|t|)` of `H : ℝ → ℝ` (`C¹` when `H' 0 = 0`). -/
def evenExt (H : ℝ → ℝ) (t : ℝ) : ℝ := H |t|

lemma oddExt_of_nonneg {G : ℝ → ℝ} {t : ℝ} (ht : 0 ≤ t) : oddExt G t = G t := by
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

/-! ### Section 2: Polynomially bounded `C¹` tests and degree-generic Stein IBP -/

/-- A `C¹` test function `g` with derivative `g'` bounded by `M (1 + t^{2k})`. -/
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

/-- **Universal Stein Identity A (degree-generic)**: for any `m : ℕ` with `ouL F = -(m * F)` and
any polynomial `W`, `E[(Γ(F, F) g'(F) - m F g(F)) W + Γ(F, W) g(F)] = 0`. -/
theorem PolyBoundC1.chaos_stein_F {m : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : ouL F = -((m : MvPolynomial (Fin d) ℝ) * F)) (W : MvPolynomial (Fin d) ℝ) :
    ∫ x, ((eval x (gam F F) * g' (eval x F) - (m : ℝ) * eval x F * g (eval x F)) * eval x W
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
  have houL : -((m : ℝ) * eval x F) = ∑ j : Fin d,
      (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F)) := by
    have h1 := congrArg (eval x) hF
    rw [ouL_apply] at h1
    simp only [map_sum, map_sub, map_mul, eval_X, map_neg, map_natCast] at h1
    linarith
  have hgamF : eval x (gam F F) = ∑ j : Fin d, eval x (pderiv j F) ^ 2 := by
    unfold gam; simp only [map_sum, map_mul]
    exact Finset.sum_congr rfl fun _ _ ↦ by ring
  have hgamW : eval x (gam F W) = ∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) := by
    unfold gam; simp only [map_sum, map_mul]
  have hmF : -((m : ℝ) * eval x F) * g (eval x F) * eval x W
      = ∑ j : Fin d, (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F))
          * g (eval x F) * eval x W := by
    rw [houL, Finset.sum_mul, Finset.sum_mul]
  calc (eval x (gam F F) * g' (eval x F) - (m : ℝ) * eval x F * g (eval x F)) * eval x W
        + eval x (gam F W) * g (eval x F)
      = eval x (gam F F) * g' (eval x F) * eval x W
        + (-((m : ℝ) * eval x F) * g (eval x F) * eval x W)
        + eval x (gam F W) * g (eval x F) := by ring
    _ = (∑ j : Fin d, eval x (pderiv j F) ^ 2 * g' (eval x F) * eval x W)
        + (∑ j : Fin d, (eval x (pderiv j (pderiv j F)) - x j * eval x (pderiv j F))
            * g (eval x F) * eval x W)
        + (∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) * g (eval x F)) := by
        rw [hgamF, hmF, hgamW, Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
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
  have hgamW : eval x (gam F W) = ∑ j : Fin d, eval x (pderiv j F) * eval x (pderiv j W) := by
    unfold gam; simp only [map_sum, map_mul]
  have houW : eval x (ouL W) = ∑ j : Fin d,
      (eval x (pderiv j (pderiv j W)) - x j * eval x (pderiv j W)) := by
    rw [ouL_apply]; simp only [map_sum, map_sub, map_mul, eval_X]
  dsimp only
  rw [hgamW, houW, Finset.sum_mul, Finset.sum_mul, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  simp only [map_mul, eval_X]
  ring

end stein_ibp

end

end Grothe.Chaos.Core
