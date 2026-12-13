import Grothe.Upper.Weighted.ContourKernel
import Grothe.Upper.Weighted.PhaseSplit
import Grothe.Upper.Rounding.SchurHardy
import Mathlib.Analysis.Complex.AbsMax

set_option warningAsError true

/-!
# Holomorphic continuation, Q1 contour soundness, and projected quartic & reflected Hardy tails

Connects the weighted `L²` Schur inequalities (`OneCoord`, `Anisotropic`, `Rectangular`),
the weighted Wick decompositions (`PhaseSplit`), and the Mathlib-free Q1 degree-2 Taylor-model
contour checkers (`ContourKernel`) to certified Hardy tail bounds on `bivarKernel`:

1. Quarter-circle (`s ∈ [0, 1]`) symmetry reduction, scalar/matrix Maximum Modulus upgrades from
   `Metric.sphere (0 : ℂ) ρ` to an open disk `Metric.ball (0 : ℂ) r'` (`r' > ρ`), algebraic
   reflected-cubic circle bounds (`reflCubic`), and soundness of `weightedQ1Block{1,2,3}OK`;
2. `L²`-weighted holomorphy of `Hhol1`, `Hhol21`, `HholPair`, `HholPair ⟨a₁, 0, a₂⟩`, and
   `wick1Pair` without `L^∞` hypotheses;
3. Real-`t` (`t ∈ (0, 1)`) Gaussian marginal identifications for `1 × 1`, `2 × 1` (both mixed
   orientations), `2 × 2`, and anisotropic diagonal/mixed-Wick pairings;
4. Master projected-quartic and two-radius reflected Hardy tail theorems.
-/

namespace Grothe.Upper.Weighted

open MeasureTheory ProbabilityTheory Complex Real Metric Filter Topology Finset
open Grothe.Upper.Kernel Grothe.Upper.Kernel.Hardy Grothe.Upper.Kernel.TaylorHardy
open Grothe.Upper.Weighted.ContourKernel
open _root_.Grothe.Upper.Sym2R SchurKernel SchurBound SchurIntegrability SchurMain
open scoped Real ComplexConjugate ENNReal InnerProductSpace Polynomial Matrix ComplexOrder

noncomputable section

/-! ### 1. Symmetry, Q1 chart → sphere, Maximum Modulus disk upgrade, and `ContourKernel` -/

/-- First-quadrant rational circle chart parameterization of `⟨|t.re|, |t.im|⟩` for `‖t‖ = r`
(`r > 0`). -/
lemma exists_chartPt_Q1_of_mem_sphere {r : ℝ} (hr : 0 < r) {t : ℂ}
    (ht : t ∈ Metric.sphere (0 : ℂ) r) :
    ∃ s ∈ Set.Icc (0 : ℝ) 1, (⟨|t.re|, |t.im|⟩ : ℂ) = chartPt r false s := by
  rw [Metric.mem_sphere, dist_zero_right] at ht
  have hnorm : t.re ^ 2 + t.im ^ 2 = r ^ 2 := by
    have h1 := Complex.normSq_eq_norm_sq t
    rw [Complex.normSq_apply, ht] at h1
    linarith
  let t0 : ℂ := ⟨|t.re|, |t.im|⟩
  have ht0_norm : t0.re ^ 2 + t0.im ^ 2 = r ^ 2 := by simp [t0, sq_abs, hnorm]
  let s : ℝ := t0.im / (r + t0.re)
  have hden : 0 < r + t0.re := by dsimp only [t0]; linarith [abs_nonneg t.re]
  have hs0 : 0 ≤ s := div_nonneg (abs_nonneg t.im) hden.le
  have hs1 : s ≤ 1 := by
    rw [div_le_one hden]
    have h1 : t0.im ≤ r := by nlinarith [sq_nonneg t0.re, abs_nonneg t.im]
    linarith [show (0 : ℝ) ≤ t0.re from abs_nonneg t.re]
  refine ⟨s, ⟨hs0, hs1⟩, ?_⟩
  have h1s2 : 1 + s ^ 2 = 2 * r / (r + t0.re) := by
    dsimp only [s]; field_simp [hden.ne']; nlinarith [ht0_norm]
  have h1ms2 : 1 - s ^ 2 = 2 * t0.re / (r + t0.re) := by
    dsimp only [s]; field_simp [hden.ne']; nlinarith [ht0_norm]
  apply Complex.ext
  · simp only [chartPt, sigB, Bool.false_eq_true, ↓reduceIte, one_mul, Complex.add_re,
      Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im, Complex.ofReal_im,
      mul_zero, mul_one, sub_zero, add_zero]
    rw [h1ms2, h1s2]; dsimp only [t0]; field_simp [hden.ne', hr.ne']
  · simp only [chartPt, sigB, Bool.false_eq_true, ↓reduceIte, one_mul, Complex.add_im,
      Complex.ofReal_re, Complex.mul_im, Complex.I_re, Complex.I_im, Complex.ofReal_im,
      mul_zero, mul_one, zero_add, add_zero]
    rw [h1s2]; dsimp only [s, t0]; field_simp [hden.ne', hr.ne']

lemma admissible1_neg {α : ℝ} {a : ℂ} (h : Admissible1 α a) : Admissible1 α (-a) := by
  unfold Admissible1 at h ⊢
  rw [mul_neg, ← sub_eq_add_neg, sub_neg_eq_add]
  exact ⟨h.2, h.1⟩

lemma admissible1_conj {α : ℝ} {a : ℂ} (h : Admissible1 α a) : Admissible1 α (conj a) := by
  unfold Admissible1 at h ⊢
  have hp : ((1 - α : ℝ) : ℂ) + (α : ℂ) * conj a = conj (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) := by
    simp [Complex.conj_ofReal]
  have hm : ((1 - α : ℝ) : ℂ) - (α : ℂ) * conj a = conj (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) := by
    simp [Complex.conj_ofReal]
  rw [hp, hm, Complex.norm_conj, Complex.norm_conj]
  exact h

lemma admissible21_neg {α : ℝ} {a : ℂ × ℂ} (h : Admissible21 α a) :
    Admissible21 α (-a.1, -a.2) := by
  unfold Admissible21 at h ⊢
  dsimp only at h ⊢
  have hzc : -(conj ((α : ℂ) * -a.1) * ((α : ℂ) * -a.2)) =
      -(conj ((α : ℂ) * a.1) * ((α : ℂ) * a.2)) := by
    rw [mul_neg, mul_neg, map_neg, neg_mul_neg]
  rw [hzc]
  simp only [mul_neg, norm_neg]
  simp only [Complex.neg_re, norm_neg] at h ⊢
  refine ⟨h.1, ?_, ?_⟩
  · convert h.2.1 using 1; ring
  · convert h.2.2 using 1; ring

lemma admissible21_conj {α : ℝ} {a : ℂ × ℂ} (h : Admissible21 α a) :
    Admissible21 α (conj a.1, conj a.2) := by
  unfold Admissible21 at h ⊢
  dsimp only at h ⊢
  have hp : (α : ℂ) * conj a.1 = conj ((α : ℂ) * a.1) := by simp [Complex.conj_ofReal]
  have hq : (α : ℂ) * conj a.2 = conj ((α : ℂ) * a.2) := by simp [Complex.conj_ofReal]
  have hzc : -(conj (conj ((α : ℂ) * a.1)) * conj ((α : ℂ) * a.2)) =
      conj (-(conj ((α : ℂ) * a.1) * ((α : ℂ) * a.2))) := by
    simp
  rw [hp, hq, hzc]
  simp only [Complex.norm_conj, Complex.conj_re]
  exact h

lemma detCost21_neg (α : ℝ) (a : ℂ × ℂ) :
    detCost21 α (-a.1, -a.2) = detCost21 α a := by
  simp [detCost21, detG21]

lemma detCost21_conj (α : ℝ) (a : ℂ × ℂ) :
    detCost21 α (conj a.1, conj a.2) = detCost21 α a := by
  simp [detCost21, detG21]

lemma contractive2_conj {S : Sym2C} (h : Contractive2 S) :
    Contractive2 ⟨conj S.a, conj S.b, conj S.c⟩ := by
  unfold Contractive2 at h ⊢
  dsimp only
  have hw : conj (conj S.a) * conj S.b + conj (conj S.b) * conj S.c =
      conj (conj S.a * S.b + conj S.b * S.c) := by simp
  rw [hw]
  simpa only [Complex.norm_conj] using h

lemma contractive2_neg {S : Sym2C} (h : Contractive2 S) :
    Contractive2 ⟨S.a, -S.b, S.c⟩ := by
  unfold Contractive2 at h ⊢
  dsimp only
  have hw : conj S.a * (-S.b) + conj (-S.b) * S.c = -(conj S.a * S.b + conj S.b * S.c) := by
    rw [map_neg]; ring
  rw [hw, norm_neg, norm_neg]
  exact h

lemma admissible22_neg {α : ℝ} {R : Sym2C} (h : Admissible22 α R) :
    Admissible22 α ⟨-R.a, -R.b, -R.c⟩ := by
  obtain ⟨hp, hm⟩ := h
  refine ⟨?_, ?_⟩
  · simpa only [mul_neg, ← sub_eq_add_neg] using hm
  · simpa only [mul_neg, sub_neg_eq_add, neg_neg] using hp

lemma admissible22_conj {α : ℝ} {R : Sym2C} (h : Admissible22 α R) :
    Admissible22 α ⟨conj R.a, conj R.b, conj R.c⟩ := by
  unfold Admissible22 at h ⊢
  dsimp only at h ⊢
  obtain ⟨hp, hm⟩ := h
  have hc1 : ∀ z : ℂ, ((1 - α : ℝ) : ℂ) + (α : ℂ) * conj z =
      conj (((1 - α : ℝ) : ℂ) + (α : ℂ) * z) := fun _ ↦ by simp [Complex.conj_ofReal]
  have hc2 : ∀ z : ℂ, ((1 - α : ℝ) : ℂ) - (α : ℂ) * conj z =
      conj (((1 - α : ℝ) : ℂ) - (α : ℂ) * z) := fun _ ↦ by simp [Complex.conj_ofReal]
  have hc3 : ∀ z : ℂ, (α : ℂ) * conj z = conj ((α : ℂ) * z) :=
    fun _ ↦ by simp [Complex.conj_ofReal]
  have hc4 : ∀ z : ℂ, -((α : ℂ) * conj z) = conj (-((α : ℂ) * z)) :=
    fun _ ↦ by simp [Complex.conj_ofReal]
  have hp' := contractive2_conj hp
  have hm' := contractive2_conj hm
  dsimp only at hp' hm'
  rw [← hc1 R.a, ← hc3 R.b, ← hc1 R.c] at hp'
  rw [← hc2 R.a, ← hc4 R.b, ← hc2 R.c] at hm'
  exact ⟨hp', hm'⟩

lemma detCost22_neg (α : ℝ) (R : Sym2C) :
    detCost22 α ⟨-R.a, -R.b, -R.c⟩ = detCost22 α R := by
  simp [detCost22, detG22]

lemma detCost22_conj (α : ℝ) (R : Sym2C) :
    detCost22 α ⟨conj R.a, conj R.b, conj R.c⟩ = detCost22 α R := by
  have hd : ‖conj R.a * conj R.c - conj R.b ^ 2‖ = ‖R.a * R.c - R.b ^ 2‖ := by
    rw [← Complex.norm_conj (R.a * R.c - R.b ^ 2)]; simp
  unfold detCost22 detG22
  simp [hd]

/-- Projected `2 × 1` column `R(t) e` where `e = (ct, st)`. -/
def projVec21 (ct st : ℝ) (R : Sym2C) : ℂ × ℂ :=
  ((ct : ℂ) * R.a + (st : ℂ) * R.b, (ct : ℂ) * R.b + (st : ℂ) * R.c)

/-- Projected `1 × 1` scalar `eᵀ R(t) e` where `e = (ct, st)`. -/
def projScal1 (ct st : ℝ) (R : Sym2C) : ℂ :=
  (ct : ℂ) * (projVec21 ct st R).1 + (st : ℂ) * (projVec21 ct st R).2

private lemma aeval_conj_real' (P : ℝ[X]) (z : ℂ) :
    Polynomial.aeval (conj z) P = conj (Polynomial.aeval z P) := by
  induction P using Polynomial.induction_on' with
  | add p q hp hq => simp [map_add, hp, hq]
  | monomial n a =>
    simp only [Polynomial.aeval_monomial, Complex.coe_algebraMap, map_mul, map_pow,
      Complex.conj_ofReal]

lemma RtGen_neg' (m00 m01 m11 : ℝ) (P Q : ℝ[X]) (t : ℂ) :
    let R := RtGen m00 m01 m11 P Q t
    RtGen m00 m01 m11 P Q (-t) = ⟨-R.a, -R.b, -R.c⟩ := by
  simp only [RtGen, neg_sq]
  congr 1 <;> ring

lemma RtGen_conj' (m00 m01 m11 : ℝ) (P Q : ℝ[X]) (t : ℂ) :
    let R := RtGen m00 m01 m11 P Q t
    RtGen m00 m01 m11 P Q (conj t) = ⟨conj R.a, conj R.b, conj R.c⟩ := by
  have hP : Polynomial.aeval ((conj t) ^ 2) P = conj (Polynomial.aeval (t ^ 2) P) := by
    rw [← map_pow (starRingEnd ℂ) t 2, aeval_conj_real']
  have hQ : Polynomial.aeval ((conj t) ^ 2) Q = conj (Polynomial.aeval (t ^ 2) Q) := by
    rw [← map_pow (starRingEnd ℂ) t 2, aeval_conj_real']
  simp only [RtGen, map_add, map_mul, map_pow, hP, hQ, Complex.conj_ofReal]

private lemma projVec21_neg (ct st : ℝ) (R : Sym2C) :
    projVec21 ct st ⟨-R.a, -R.b, -R.c⟩ = (-(projVec21 ct st R).1, -(projVec21 ct st R).2) := by
  ext <;> simp [projVec21] <;> ring

private lemma projVec21_conj (ct st : ℝ) (R : Sym2C) :
    projVec21 ct st ⟨conj R.a, conj R.b, conj R.c⟩ =
      (conj (projVec21 ct st R).1, conj (projVec21 ct st R).2) := by
  ext <;> simp [projVec21, Complex.conj_ofReal]

private lemma projScal1_neg (ct st : ℝ) (R : Sym2C) :
    projScal1 ct st ⟨-R.a, -R.b, -R.c⟩ = -projScal1 ct st R := by
  simp only [projScal1, projVec21_neg]; ring

private lemma projScal1_conj (ct st : ℝ) (R : Sym2C) :
    projScal1 ct st ⟨conj R.a, conj R.b, conj R.c⟩ = conj (projScal1 ct st R) := by
  simp [projScal1, projVec21_conj, Complex.conj_ofReal]

/-- Extend any `Sym2C` property invariant under negation and conjugation from the Q1 chart
`s ∈ [0, 1]` to the full circle `Metric.sphere (0 : ℂ) r`. -/
lemma sphere_RtGen_of_Q1 {m00 m01 m11 r : ℝ} (hr : 0 < r) (P Q : ℝ[X])
    {Φ : Sym2C → Prop}
    (hneg : ∀ R, Φ R → Φ ⟨-R.a, -R.b, -R.c⟩)
    (hconj : ∀ R, Φ R → Φ ⟨conj R.a, conj R.b, conj R.c⟩)
    (hQ1 : ∀ s ∈ Set.Icc (0 : ℝ) 1, Φ (RtGen m00 m01 m11 P Q (chartPt r false s))) :
    ∀ t ∈ Metric.sphere (0 : ℂ) r, Φ (RtGen m00 m01 m11 P Q t) := by
  intro t ht
  obtain ⟨s, hs, ht0_eq⟩ := exists_chartPt_Q1_of_mem_sphere hr ht
  let t0 : ℂ := ⟨|t.re|, |t.im|⟩
  have h0 : Φ (RtGen m00 m01 m11 P Q t0) := by
    change Φ (RtGen m00 m01 m11 P Q ⟨|t.re|, |t.im|⟩)
    rw [ht0_eq]; exact hQ1 s hs
  rcases le_total 0 t.re with hre | hre <;> rcases le_total 0 t.im with him | him
  · have ht_eq : t = t0 :=
      Complex.ext (by simp [t0, abs_of_nonneg hre]) (by simp [t0, abs_of_nonneg him])
    rwa [ht_eq]
  · have ht_eq : t = conj t0 :=
      Complex.ext (by simp [t0, abs_of_nonneg hre]) (by simp [t0, abs_of_nonpos him])
    rw [ht_eq, RtGen_conj']; exact hconj _ h0
  · have ht_eq : t = -conj t0 :=
      Complex.ext (by simp [t0, abs_of_nonpos hre]) (by simp [t0, abs_of_nonneg him])
    rw [ht_eq, RtGen_neg', RtGen_conj']; exact hneg _ (hconj _ h0)
  · have ht_eq : t = -t0 :=
      Complex.ext (by simp [t0, abs_of_nonpos hre]) (by simp [t0, abs_of_nonpos him])
    rw [ht_eq, RtGen_neg']; exact hneg _ h0

/-- Open thickening of `closedBall (0 : ℂ) ρ`: any open set containing `closedBall 0 ρ` (`0 < ρ`)
contains `ball 0 r'` for some `r' > ρ`. -/
lemma exists_gt_ball_subset_of_closedBall_subset_isOpen {ρ : ℝ} (_hρ : 0 < ρ)
    {U : Set ℂ} (hU : IsOpen U) (hsub : Metric.closedBall (0 : ℂ) ρ ⊆ U) :
    ∃ r' > ρ, Metric.ball (0 : ℂ) r' ⊆ U := by
  let K : Set ℂ := Metric.closedBall (0 : ℂ) (ρ + 1) \ U
  have hKc : IsCompact K := (isCompact_closedBall (0 : ℂ) (ρ + 1)).diff hU
  by_cases hKne : K.Nonempty
  · obtain ⟨z0, hz0K, hz0min⟩ := hKc.exists_isMinOn hKne continuous_norm.continuousOn
    have hz0_gt : ρ < ‖z0‖ := by
      by_contra hle
      push Not at hle
      have hmem : z0 ∈ Metric.closedBall (0 : ℂ) ρ := by
        rwa [Metric.mem_closedBall, dist_zero_right]
      exact hz0K.2 (hsub hmem)
    let r' : ℝ := min (ρ + 1) ‖z0‖
    refine ⟨r', lt_min (by linarith) hz0_gt, fun z hz ↦ ?_⟩
    rw [Metric.mem_ball, dist_zero_right] at hz
    by_contra hzU
    have hzK : z ∈ K := ⟨by
      rw [Metric.mem_closedBall, dist_zero_right]
      exact (lt_of_lt_of_le hz (min_le_left _ _)).le, hzU⟩
    have hge : ‖z0‖ ≤ ‖z‖ := hz0min hzK
    exact not_lt_of_ge hge (lt_of_lt_of_le hz (min_le_right _ _))
  · rw [Set.not_nonempty_iff_eq_empty, Set.sdiff_eq_empty] at hKne
    exact ⟨ρ + 1, by linarith, Metric.ball_subset_closedBall.trans hKne⟩

/-- **Matrix Maximum Modulus Contraction Principle**: if `M : ℂ → Matrix (Fin m) (Fin m) ℂ` is
entrywise holomorphic and `1 - (M t)ᴴ * M t` is positive definite on `Metric.sphere (0 : ℂ) ρ`
(`0 < ρ`), then `1 - (M z)ᴴ * M z` is positive definite on `Metric.closedBall (0 : ℂ) ρ`. -/
private lemma posDef_one_sub_on_closedBall {m : ℕ} {ρ : ℝ} (hρ : 0 < ρ)
    {M : ℂ → Matrix (Fin m) (Fin m) ℂ}
    (hM : ∀ i k, Differentiable ℂ fun z ↦ M z i k)
    (hsph : ∀ t ∈ Metric.sphere (0 : ℂ) ρ,
      ((1 : Matrix (Fin m) (Fin m) ℂ) - (M t)ᴴ * M t).PosDef) :
    ∀ z ∈ Metric.closedBall (0 : ℂ) ρ,
      ((1 : Matrix (Fin m) (Fin m) ℂ) - (M z)ᴴ * M z).PosDef := by
  have hre_quad : ∀ (A : Matrix (Fin m) (Fin m) ℂ) (v : Fin m → ℂ),
      (star v ⬝ᵥ ((1 - Aᴴ * A) *ᵥ v)).re =
        (∑ i, ‖v i‖ ^ 2) - ∑ i, ‖(A *ᵥ v) i‖ ^ 2 := fun A v ↦ by
    have h1 : star v ⬝ᵥ ((1 - Aᴴ * A) *ᵥ v) =
        (star v ⬝ᵥ v) - star (A *ᵥ v) ⬝ᵥ (A *ᵥ v) := by
      rw [Matrix.sub_mulVec, Matrix.one_mulVec, dotProduct_sub, ← Matrix.mulVec_mulVec,
        Matrix.dotProduct_mulVec, Matrix.vecMul_conjTranspose, star_star]
    have hnorm_dot : ∀ w : Fin m → ℂ, (star w ⬝ᵥ w).re = ∑ i, ‖w i‖ ^ 2 := fun w ↦ by
      simp only [dotProduct, Pi.star_apply, Complex.star_def]
      have hpt : ∀ i, conj (w i) * w i = ((‖w i‖ ^ 2 : ℝ) : ℂ) := fun i ↦ by
        rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
      simp_rw [hpt]
      rw [← Complex.ofReal_sum, Complex.ofReal_re]
    rw [h1, Complex.sub_re, hnorm_dot, hnorm_dot]
  have hdiff_mv : ∀ (v : Fin m → ℂ) (i : Fin m),
      Differentiable ℂ (fun z ↦ (M z *ᵥ v) i) := fun v i ↦ by
    simp only [Matrix.mulVec, dotProduct]
    exact Differentiable.fun_sum fun k _ ↦ (hM i k).mul_const (v k)
  intro z hz
  have hherm : ((1 : Matrix (Fin m) (Fin m) ℂ) - (M z)ᴴ * M z).IsHermitian := by
    change ((1 : Matrix (Fin m) (Fin m) ℂ) - (M z)ᴴ * M z)ᴴ = _
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_one, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_conjTranspose]
  refine Matrix.PosDef.of_dotProduct_mulVec_pos hherm fun v hv ↦ ?_
  let nv : ℝ := ∑ i, ‖v i‖ ^ 2
  let g : ℂ → ℝ := fun w ↦ ∑ i, ‖(M w *ᵥ v) i‖ ^ 2
  have hg_cont : Continuous g := by
    dsimp only [g]
    refine Finset.induction_on Finset.univ (by simpa using continuous_const) fun i s hi hs ↦ ?_
    simp_rw [Finset.sum_insert hi]
    exact (((hdiff_mv v i).continuous.norm.pow 2).add hs)
  have hne_sph : (Metric.sphere (0 : ℂ) ρ).Nonempty :=
    ⟨(ρ : ℂ), by rw [Metric.mem_sphere, dist_zero_right, Complex.norm_of_nonneg hρ.le]⟩
  obtain ⟨t0, ht0, ht0max⟩ :=
    (isCompact_sphere (0 : ℂ) ρ).exists_isMaxOn hne_sph hg_cont.continuousOn
  let Kv : ℝ := g t0
  have hKv_nn : 0 ≤ Kv := Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hKv_lt : Kv < nv := by
    have hpos_c := (hsph t0 ht0).dotProduct_mulVec_pos hv
    have hpos_r : 0 < (star v ⬝ᵥ (((1 : Matrix (Fin m) (Fin m) ℂ) - (M t0)ᴴ * M t0) *ᵥ v)).re :=
      (Complex.pos_iff.1 hpos_c).1
    rw [hre_quad] at hpos_r
    dsimp only [Kv, g, nv]
    linarith
  -- Apply scalar Maximum Modulus to `f(w) = ∑ i, conj (u i) * (M w *ᵥ v) i` at `u = M z *ᵥ v`
  let u : Fin m → ℂ := M z *ᵥ v
  let nu : ℝ := ∑ i, ‖u i‖ ^ 2
  have hnu_nn : 0 ≤ nu := Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  let f : ℂ → ℂ := fun w ↦ ∑ i, conj (u i) * (M w *ᵥ v) i
  have hdf : Differentiable ℂ f :=
    Differentiable.fun_sum fun i _ ↦ (hdiff_mv v i).const_mul (conj (u i))
  have hfront : ∀ w ∈ frontier (Metric.ball (0 : ℂ) ρ), ‖f w‖ ≤ √(nu * Kv) := by
    intro w hw
    have hws : w ∈ Metric.sphere (0 : ℂ) ρ := frontier_ball_subset_sphere hw
    have hgw : g w ≤ Kv := ht0max hws
    have hcs : ‖f w‖ ^ 2 ≤ nu * Kv := by
      calc ‖f w‖ ^ 2
          ≤ (∑ i, ‖conj (u i) * (M w *ᵥ v) i‖) ^ 2 :=
            pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le _ _) 2
        _ = (∑ i, ‖u i‖ * ‖(M w *ᵥ v) i‖) ^ 2 := by
            congr 1; exact Finset.sum_congr rfl fun i _ ↦ by rw [norm_mul, Complex.norm_conj]
        _ ≤ (∑ i, ‖u i‖ ^ 2) * ∑ i, ‖(M w *ᵥ v) i‖ ^ 2 :=
            Finset.sum_mul_sq_le_sq_mul_sq _ _ _
        _ ≤ nu * Kv := mul_le_mul_of_nonneg_left hgw hnu_nn
    exact (Real.le_sqrt (norm_nonneg _) (mul_nonneg hnu_nn hKv_nn)).2 hcs
  have hcl : z ∈ closure (Metric.ball (0 : ℂ) ρ) := by
    rwa [closure_ball (0 : ℂ) hρ.ne']
  have hmax := Complex.norm_le_of_forall_mem_frontier_norm_le Metric.isBounded_ball
    hdf.diffContOnCl hfront hcl
  have hfz : f z = ((nu : ℝ) : ℂ) := by
    dsimp only [f, u, nu]
    rw [Complex.ofReal_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  rw [hfz, Complex.norm_of_nonneg hnu_nn] at hmax
  have hnu_sq : nu ^ 2 ≤ nu * Kv := by
    have h1 := pow_le_pow_left₀ hnu_nn hmax 2
    rwa [Real.sq_sqrt (mul_nonneg hnu_nn hKv_nn)] at h1
  have hgz_lt : g z < nv := by
    change nu < nv
    rcases hnu_nn.eq_or_lt with h0 | hpos
    · rw [← h0]; exact lt_of_le_of_lt hKv_nn hKv_lt
    · have hle : nu ≤ Kv := le_of_mul_le_mul_left (by simpa [sq] using hnu_sq) hpos
      exact lt_of_le_of_lt hle hKv_lt
  have him0 : (star v ⬝ᵥ (((1 : Matrix (Fin m) (Fin m) ℂ) - (M z)ᴴ * M z) *ᵥ v)).im = 0 :=
    hherm.im_star_dotProduct_mulVec_self v
  rw [Complex.pos_iff]
  refine ⟨?_, him0.symm⟩
  rw [hre_quad]
  exact sub_pos.2 hgz_lt

private def sym2CMat' (S : Sym2C) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![S.a, S.b; S.b, S.c]

private lemma contractive2_iff_posDef (S : Sym2C) :
    Contractive2 S ↔
      ((1 : Matrix (Fin 2) (Fin 2) ℂ) - (sym2CMat' S)ᴴ * sym2CMat' S).PosDef := by
  let x : ℝ := 1 - ‖S.a‖ ^ 2 - ‖S.b‖ ^ 2
  let y : ℝ := 1 - ‖S.c‖ ^ 2 - ‖S.b‖ ^ 2
  let w : ℂ := -(conj S.a * S.b + conj S.b * S.c)
  have heq : (1 : Matrix (Fin 2) (Fin 2) ℂ) - (sym2CMat' S)ᴴ * sym2CMat' S =
      !![(x : ℂ), w; conj w, (y : ℂ)] := by
    ext i k
    fin_cases i <;> fin_cases k
    · simp [sym2CMat', x, Matrix.mul_apply, Fin.sum_univ_two, Complex.conj_mul',
        ← Complex.ofReal_pow]
      push_cast; ring
    · simp [sym2CMat', w, Matrix.mul_apply, Fin.sum_univ_two]
    · simp [sym2CMat', w, Matrix.mul_apply, Fin.sum_univ_two]; ring
    · simp [sym2CMat', y, Matrix.mul_apply, Fin.sum_univ_two, Complex.conj_mul',
        ← Complex.ofReal_pow]
      push_cast; ring
  rw [heq]
  let H : Matrix (Fin 2) (Fin 2) ℂ := !![(x : ℂ), w; conj w, (y : ℂ)]
  change Contractive2 S ↔ H.PosDef
  have hdetH : H.det = ((x * y - ‖w‖ ^ 2 : ℝ) : ℂ) := by
    rw [Matrix.det_fin_two]
    simp only [H, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_fin_one, Fin.isValue]
    rw [Complex.mul_conj, Complex.normSq_eq_norm_sq]
    push_cast; ring
  have hw_norm : ‖w‖ = ‖conj S.a * S.b + conj S.b * S.c‖ := norm_neg _
  constructor
  · rintro ⟨hx, hxy⟩
    have hherm : H.IsHermitian := by
      ext i k; fin_cases i <;> fin_cases k <;> simp [H, Complex.conj_ofReal]
    refine Matrix.PosDef.of_dotProduct_mulVec_pos hherm fun v hv ↦ ?_
    have hdot : star v ⬝ᵥ (H *ᵥ v) =
        ((x * ‖v 0‖ ^ 2 + y * ‖v 1‖ ^ 2 + 2 * (conj (v 0) * w * v 1).re : ℝ) : ℂ) := by
      simp only [H, Matrix.mulVec, dotProduct, Fin.sum_univ_two, Pi.star_apply, Complex.star_def,
        Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one,
        Fin.isValue]
      apply Complex.ext
      · simp only [Complex.add_re, Complex.mul_re, Complex.add_im, Complex.mul_im,
          Complex.ofReal_re, Complex.ofReal_im, Complex.conj_re, Complex.conj_im,
          ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
        ring
      · simp only [Complex.add_re, Complex.add_im, Complex.mul_im, Complex.mul_re,
          Complex.ofReal_re, Complex.ofReal_im, Complex.conj_re, Complex.conj_im]
        ring
    rw [hdot, Complex.pos_iff]
    refine ⟨?_, (Complex.ofReal_im _).symm⟩
    simp only [Complex.ofReal_re]
    have hre : -2 * (‖v 0‖ * ‖w‖ * ‖v 1‖) ≤ 2 * (conj (v 0) * w * v 1).re := by
      have hab : |(conj (v 0) * w * v 1).re| ≤ ‖v 0‖ * ‖w‖ * ‖v 1‖ :=
        (Complex.abs_re_le_norm _).trans_eq (by simp)
      linarith [(abs_le.1 hab).1]
    have hdet_pos : 0 < x * y - ‖w‖ ^ 2 := by rw [hw_norm]; linarith
    have hx_mul : x * (x * ‖v 0‖ ^ 2 + y * ‖v 1‖ ^ 2 - 2 * (‖v 0‖ * ‖w‖ * ‖v 1‖)) =
        (x * ‖v 0‖ - ‖w‖ * ‖v 1‖) ^ 2 + (x * y - ‖w‖ ^ 2) * ‖v 1‖ ^ 2 := by ring
    by_cases hv1 : v 1 = 0
    · have hv0 : v 0 ≠ 0 := by
        intro hv0; apply hv; ext i; fin_cases i <;> simp [hv0, hv1]
      have h0p : 0 < ‖v 0‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.2 hv0)
      simp only [hv1, norm_zero, zero_pow two_ne_zero, mul_zero, add_zero] at hre ⊢
      linarith [mul_pos hx h0p]
    · have h1p : 0 < ‖v 1‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.2 hv1)
      have hxp : 0 < x * (x * ‖v 0‖ ^ 2 + y * ‖v 1‖ ^ 2 - 2 * (‖v 0‖ * ‖w‖ * ‖v 1‖)) := by
        rw [hx_mul]; positivity
      have hsum_p : 0 < x * ‖v 0‖ ^ 2 + y * ‖v 1‖ ^ 2 - 2 * (‖v 0‖ * ‖w‖ * ‖v 1‖) :=
        (pos_iff_pos_of_mul_pos hxp).1 hx
      linarith
  · intro hpd
    have hx_c : (0 : ℂ) < H 0 0 := hpd.diag_pos (i := 0)
    have hx_p : 0 < x := by simpa [H] using (Complex.pos_iff.1 hx_c).1
    have hd_p : 0 < H.det.re := by
      rw [hpd.isHermitian.det_eq_prod_eigenvalues]
      change 0 < (∏ i : Fin 2, ((hpd.isHermitian.eigenvalues i : ℝ) : ℂ)).re
      rw [← Complex.ofReal_prod, Complex.ofReal_re]
      exact Finset.prod_pos fun i _ ↦ hpd.eigenvalues_pos i
    rw [hdetH, Complex.ofReal_re, hw_norm] at hd_p
    exact ⟨hx_p, by linarith⟩

private def mat3_21 (α : ℝ) (a : ℂ × ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  !![((1 - α : ℝ) : ℂ), -((α : ℂ) * a.1), -((α : ℂ) * a.2);
     -((α : ℂ) * a.1), ((1 - α : ℝ) : ℂ), 0;
     -((α : ℂ) * a.2), 0, ((1 - α : ℝ) : ℂ)]

private lemma admissible21_iff_posDef (α : ℝ) (a : ℂ × ℂ) :
    Admissible21 α a ↔
      ((1 : Matrix (Fin 3) (Fin 3) ℂ) - (mat3_21 α a)ᴴ * mat3_21 α a).PosDef := by
  let g : ℝ := 1 - α
  let p : ℂ := (α : ℂ) * a.1
  let q : ℂ := (α : ℂ) * a.2
  let Ar : ℝ := 1 - g ^ 2 - ‖p‖ ^ 2 - ‖q‖ ^ 2
  let Br : ℝ := 1 - g ^ 2 - ‖p‖ ^ 2
  let Cr : ℝ := 1 - g ^ 2 - ‖q‖ ^ 2
  let Xr : ℝ := 2 * g * p.re
  let Yr : ℝ := 2 * g * q.re
  let Zc : ℂ := -(conj p * q)
  let Q3 : Matrix (Fin 3) (Fin 3) ℂ :=
    !![(Ar : ℂ), (Xr : ℂ), (Yr : ℂ);
       (Xr : ℂ), (Br : ℂ), Zc;
       (Yr : ℂ), conj Zc, (Cr : ℂ)]
  have heq : (1 : Matrix (Fin 3) (Fin 3) ℂ) - (mat3_21 α a)ᴴ * mat3_21 α a = Q3 := by
    have hnp : ‖p‖ ^ 2 = p.re ^ 2 + p.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    have hnq : ‖q‖ ^ 2 = q.re ^ 2 + q.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    ext i k
    fin_cases i <;> fin_cases k <;>
      (simp only [mat3_21, Q3, Ar, Br, Cr, Xr, Yr, Zc, g, p, q, hnp, hnq,
        Matrix.sub_apply, Matrix.one_apply, Matrix.mul_apply, Matrix.conjTranspose_apply,
        Fin.sum_univ_three]
       apply Complex.ext <;> simp [sq, Complex.mul_re, Complex.mul_im] <;> ring)
  rw [heq]
  have hdet3 : Q3.det =
      ((Ar * Br * Cr - Ar * ‖Zc‖ ^ 2 - Br * Yr ^ 2 - Cr * Xr ^ 2 +
        2 * Xr * Yr * Zc.re : ℝ) : ℂ) := by
    rw [Matrix.det_fin_three]
    have hzn : ‖Zc‖ ^ 2 = Zc.re ^ 2 + Zc.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    rw [hzn]
    simp only [Q3, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val,
      Fin.isValue]
    apply Complex.ext <;> simp [sq] <;> ring
  constructor
  · intro hadm
    obtain ⟨hA, hAB, hdet⟩ := hadm
    have hA0 : Ar ≠ 0 := hA.ne'
    have hD2 : 0 < Ar * Br - Xr ^ 2 := sub_pos.2 hAB
    have hD2_ne : Ar * Br - Xr ^ 2 ≠ 0 := hD2.ne'
    let D3 : ℝ :=
      Ar * Br * Cr - Ar * ‖Zc‖ ^ 2 - Br * Yr ^ 2 - Cr * Xr ^ 2 + 2 * Xr * Yr * Zc.re
    have hD3 : 0 < D3 := hdet
    have hherm : Q3.IsHermitian := by
      ext i k; fin_cases i <;> fin_cases k <;> simp [Q3, Complex.conj_ofReal]
    refine Matrix.PosDef.of_dotProduct_mulVec_pos hherm fun v hv ↦ ?_
    have hdot_im : (star v ⬝ᵥ (Q3 *ᵥ v)).im = 0 :=
      hherm.im_star_dotProduct_mulVec_self v
    rw [Complex.pos_iff]
    refine ⟨?_, hdot_im.symm⟩
    let w1 : ℂ := v 0 + ((Xr / Ar : ℝ) : ℂ) * v 1 + ((Yr / Ar : ℝ) : ℂ) * v 2
    let w2 : ℂ := v 1 + ((Ar : ℂ) * Zc - ((Xr * Yr : ℝ) : ℂ)) /
      (((Ar * Br - Xr ^ 2 : ℝ) : ℂ)) * v 2
    have hA_c : (Ar : ℂ) ≠ 0 := by exact_mod_cast hA0
    have hD2_c : ((Ar * Br - Xr ^ 2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hD2_ne
    have hsos : (star v ⬝ᵥ (Q3 *ᵥ v)).re =
        Ar * ‖w1‖ ^ 2 + ((Ar * Br - Xr ^ 2) / Ar) * ‖w2‖ ^ 2 +
          (D3 / (Ar * Br - Xr ^ 2)) * ‖v 2‖ ^ 2 := by
      simp only [Q3, Matrix.mulVec, dotProduct, Fin.sum_univ_three, Pi.star_apply,
        Complex.star_def, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val, Fin.isValue, ← Complex.normSq_eq_norm_sq, w1, w2, D3]
      rw [Complex.normSq_apply Zc]
      simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.sub_re,
        Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.div_ofReal_re,
        Complex.div_ofReal_im, Complex.ofReal_re, Complex.ofReal_im, Complex.conj_re,
        Complex.conj_im]
      field_simp [hA0, hD2_ne]
      ring
    rw [hsos]
    have hc1 : 0 < (Ar * Br - Xr ^ 2) / Ar := div_pos hD2 hA
    have hc2 : 0 < D3 / (Ar * Br - Xr ^ 2) := div_pos hD3 hD2
    by_cases hv2 : v 2 ≠ 0
    · have hp : 0 < ‖v 2‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.2 hv2)
      positivity
    · push Not at hv2
      by_cases hv1 : v 1 ≠ 0
      · have hw2 : w2 ≠ 0 := by simp [w2, hv2, hv1]
        have hp : 0 < ‖w2‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.2 hw2)
        positivity
      · push Not at hv1
        have hv0 : v 0 ≠ 0 := by
          intro hv0; apply hv; ext i; fin_cases i <;> simp [hv0, hv1, hv2]
        have hw1 : w1 ≠ 0 := by simp [w1, hv1, hv2, hv0]
        have hp : 0 < ‖w1‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.2 hw1)
        positivity
  · intro hpd
    have hA_c : (0 : ℂ) < Q3 0 0 := hpd.diag_pos (i := 0)
    have hA : 0 < Ar := by simpa [Q3] using (Complex.pos_iff.1 hA_c).1
    let emb2 : Fin 2 → Fin 3 := ![0, 1]
    have hemb : Function.Injective emb2 := by
      intro i j hij; fin_cases i <;> fin_cases j <;> simp [emb2] at hij ⊢
    have hpd2 : (Q3.submatrix emb2 emb2).PosDef := hpd.submatrix hemb
    have hdet2 : (Q3.submatrix emb2 emb2).det = ((Ar * Br - Xr ^ 2 : ℝ) : ℂ) := by
      rw [Matrix.det_fin_two]
      simp [Q3, emb2, sq]
    have hd2_p : 0 < (Q3.submatrix emb2 emb2).det.re := by
      rw [hpd2.isHermitian.det_eq_prod_eigenvalues]
      change 0 < (∏ i : Fin 2, ((hpd2.isHermitian.eigenvalues i : ℝ) : ℂ)).re
      rw [← Complex.ofReal_prod, Complex.ofReal_re]
      exact Finset.prod_pos fun i _ ↦ hpd2.eigenvalues_pos i
    rw [hdet2, Complex.ofReal_re] at hd2_p
    have hd3_p : 0 < Q3.det.re := by
      rw [hpd.isHermitian.det_eq_prod_eigenvalues]
      change 0 < (∏ i : Fin 3, ((hpd.isHermitian.eigenvalues i : ℝ) : ℂ)).re
      rw [← Complex.ofReal_prod, Complex.ofReal_re]
      exact Finset.prod_pos fun i _ ↦ hpd.eigenvalues_pos i
    rw [hdet3, Complex.ofReal_re] at hd3_p
    exact ⟨hA, by linarith, hd3_p⟩

/-- Upgrade `Admissible1 α (a t)` from `Metric.sphere (0 : ℂ) ρ` to an open disk `ball 0 r'`
(`r' > ρ`) for holomorphic `a : ℂ → ℂ`. -/
theorem exists_ball_admissible1_of_sphere {α ρ : ℝ} (hρ : 0 < ρ) {a : ℂ → ℂ}
    (ha : Differentiable ℂ a)
    (hsph : ∀ t ∈ Metric.sphere (0 : ℂ) ρ, Admissible1 α (a t)) :
    ∃ r' > ρ, ∀ z ∈ Metric.ball (0 : ℂ) r', Admissible1 α (a z) := by
  let Mp : ℂ → Matrix (Fin 1) (Fin 1) ℂ := fun z ↦ !![((1 - α : ℝ) : ℂ) + (α : ℂ) * a z]
  let Mm : ℂ → Matrix (Fin 1) (Fin 1) ℂ := fun z ↦ !![((1 - α : ℝ) : ℂ) - (α : ℂ) * a z]
  have hiff : ∀ z : ℂ, Admissible1 α (a z) ↔
      ((1 : Matrix (Fin 1) (Fin 1) ℂ) - (Mp z)ᴴ * Mp z).PosDef ∧
      ((1 : Matrix (Fin 1) (Fin 1) ℂ) - (Mm z)ᴴ * Mm z).PosDef := by
    intro z
    have h1 : ∀ w : ℂ, ‖w‖ < 1 ↔
        ((1 : Matrix (Fin 1) (Fin 1) ℂ) - (!![w] : Matrix (Fin 1) (Fin 1) ℂ)ᴴ * !![w]).PosDef := by
      intro w
      constructor
      · intro hw
        have hherm : ((1 : Matrix (Fin 1) (Fin 1) ℂ) - (!![w] : Matrix (Fin 1) (Fin 1) ℂ)ᴴ *
            !![w]).IsHermitian := by
          ext i k; fin_cases i; fin_cases k; simp [Matrix.mul_apply, mul_comm]
        refine Matrix.PosDef.of_dotProduct_mulVec_pos hherm fun v hv ↦ ?_
        have hv0 : v 0 ≠ 0 := fun h0 ↦ hv (by ext i; fin_cases i; exact h0)
        have hdot : star v ⬝ᵥ (((1 : Matrix (Fin 1) (Fin 1) ℂ) -
            (!![w] : Matrix (Fin 1) (Fin 1) ℂ)ᴴ * !![w]) *ᵥ v) =
            (((1 - ‖w‖ ^ 2) * ‖v 0‖ ^ 2 : ℝ) : ℂ) := by
          have hn1 : ‖w‖ ^ 2 = w.re ^ 2 + w.im ^ 2 := by
            rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
          have hn2 : ‖v 0‖ ^ 2 = (v 0).re ^ 2 + (v 0).im ^ 2 := by
            rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
          rw [hn1, hn2]
          apply Complex.ext <;> simp [Matrix.mulVec, dotProduct, Matrix.mul_apply, sq] <;> ring
        rw [hdot, Complex.pos_iff]
        refine ⟨?_, (Complex.ofReal_im _).symm⟩
        simp only [Complex.ofReal_re]
        have hw2 : 0 < 1 - ‖w‖ ^ 2 := by nlinarith [norm_nonneg w]
        exact mul_pos hw2 (sq_pos_of_pos (norm_pos_iff.2 hv0))
      · intro hpd
        have hd := (Complex.pos_iff.1 (hpd.diag_pos (i := 0))).1
        have hd0 : ((1 : Matrix (Fin 1) (Fin 1) ℂ) -
            (!![w] : Matrix (Fin 1) (Fin 1) ℂ)ᴴ * !![w]) 0 0 = ((1 - ‖w‖ ^ 2 : ℝ) : ℂ) := by
          have hn1 : ‖w‖ ^ 2 = w.re ^ 2 + w.im ^ 2 := by
            rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
          rw [hn1]
          apply Complex.ext <;> simp [Matrix.mul_apply, sq]; ring
        rw [hd0, Complex.ofReal_re] at hd
        nlinarith [norm_nonneg w]
    exact ⟨fun ⟨hp, hm⟩ ↦ ⟨(h1 _).1 hp, (h1 _).1 hm⟩,
      fun ⟨hp, hm⟩ ↦ ⟨(h1 _).2 hp, (h1 _).2 hm⟩⟩
  have hcb_p := posDef_one_sub_on_closedBall (M := Mp) hρ
    (fun i k ↦ by fin_cases i; fin_cases k; dsimp [Mp]; exact (ha.const_mul _).const_add _)
    (fun t ht ↦ ((hiff t).1 (hsph t ht)).1)
  have hcb_m := posDef_one_sub_on_closedBall (M := Mm) hρ
    (fun i k ↦ by fin_cases i; fin_cases k; dsimp [Mm]; exact ((ha.const_mul _).neg).const_add _)
    (fun t ht ↦ ((hiff t).1 (hsph t ht)).2)
  have hopen : IsOpen {z : ℂ | Admissible1 α (a z)} := by
    unfold Admissible1
    exact (isOpen_lt ((ha.continuous.const_mul _).const_add _).norm continuous_const).inter
      (isOpen_lt ((continuous_const.sub (ha.continuous.const_mul _))).norm continuous_const)
  exact exists_gt_ball_subset_of_closedBall_subset_isOpen hρ hopen
    fun z hz ↦ (hiff z).2 ⟨hcb_p z hz, hcb_m z hz⟩

/-- Upgrade `Admissible21 α (a t)` from `Metric.sphere (0 : ℂ) ρ` to an open disk `ball 0 r'`
(`r' > ρ`) for holomorphic `a : ℂ → ℂ × ℂ`. -/
theorem exists_ball_admissible21_of_sphere {α ρ : ℝ} (hρ : 0 < ρ) {a : ℂ → ℂ × ℂ}
    (ha1 : Differentiable ℂ fun z ↦ (a z).1) (ha2 : Differentiable ℂ fun z ↦ (a z).2)
    (hsph : ∀ t ∈ Metric.sphere (0 : ℂ) ρ, Admissible21 α (a t)) :
    ∃ r' > ρ, ∀ z ∈ Metric.ball (0 : ℂ) r', Admissible21 α (a z) := by
  let M : ℂ → Matrix (Fin 3) (Fin 3) ℂ := fun z ↦ mat3_21 α (a z)
  have hM : ∀ i k, Differentiable ℂ fun z ↦ M z i k := by
    intro i k
    fin_cases i <;> fin_cases k <;> dsimp [M, mat3_21]
    · exact differentiable_const _
    · exact (ha1.const_mul _).neg
    · exact (ha2.const_mul _).neg
    · exact (ha1.const_mul _).neg
    · exact differentiable_const _
    · exact differentiable_const _
    · exact (ha2.const_mul _).neg
    · exact differentiable_const _
    · exact differentiable_const _
  have hcb := posDef_one_sub_on_closedBall hρ hM
    fun t ht ↦ (admissible21_iff_posDef α (a t)).1 (hsph t ht)
  have hc1 := ha1.continuous; have hc2 := ha2.continuous
  have hopen : IsOpen {z : ℂ | Admissible21 α (a z)} := by
    have hp1 : Continuous fun z ↦ (α : ℂ) * (a z).1 := hc1.const_mul _
    have hp2 : Continuous fun z ↦ (α : ℂ) * (a z).2 := hc2.const_mul _
    have hzc : Continuous fun z ↦ -(conj ((α : ℂ) * (a z).1) * ((α : ℂ) * (a z).2)) :=
      ((Complex.continuous_conj.comp hp1).mul hp2).neg
    have h1 : IsOpen {z : ℂ |
        0 < 1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2 - ‖(α : ℂ) * (a z).2‖ ^ 2} :=
      isOpen_lt continuous_const (by fun_prop)
    have h2 : IsOpen {z : ℂ |
        (2 * (1 - α) * ((α : ℂ) * (a z).1).re) ^ 2 <
          (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2 - ‖(α : ℂ) * (a z).2‖ ^ 2) *
            (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2)} :=
      isOpen_lt (by fun_prop) (by fun_prop)
    have h3 : IsOpen {z : ℂ |
        0 < (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2 - ‖(α : ℂ) * (a z).2‖ ^ 2) *
              (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2) *
              (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).2‖ ^ 2) -
            (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2 - ‖(α : ℂ) * (a z).2‖ ^ 2) *
              ‖-(conj ((α : ℂ) * (a z).1) * ((α : ℂ) * (a z).2))‖ ^ 2 -
            (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).1‖ ^ 2) *
              (2 * (1 - α) * ((α : ℂ) * (a z).2).re) ^ 2 -
            (1 - (1 - α) ^ 2 - ‖(α : ℂ) * (a z).2‖ ^ 2) *
              (2 * (1 - α) * ((α : ℂ) * (a z).1).re) ^ 2 +
            2 * (2 * (1 - α) * ((α : ℂ) * (a z).1).re) *
              (2 * (1 - α) * ((α : ℂ) * (a z).2).re) *
              (-(conj ((α : ℂ) * (a z).1) * ((α : ℂ) * (a z).2))).re} :=
      isOpen_lt continuous_const (by fun_prop)
    exact h1.inter (h2.inter h3)
  exact exists_gt_ball_subset_of_closedBall_subset_isOpen hρ hopen
    fun z hz ↦ (admissible21_iff_posDef α (a z)).2 (hcb z hz)

private lemma isOpen_contractive2 {S : ℂ → Sym2C}
    (ha : Continuous fun z ↦ (S z).a)
    (hb : Continuous fun z ↦ (S z).b)
    (hc : Continuous fun z ↦ (S z).c) :
    IsOpen {z : ℂ | Contractive2 (S z)} := by
  have hw : Continuous fun z ↦ conj (S z).a * (S z).b + conj (S z).b * (S z).c :=
    ((Complex.continuous_conj.comp ha).mul hb).add ((Complex.continuous_conj.comp hb).mul hc)
  have h1 : IsOpen {z : ℂ | 0 < 1 - ‖(S z).a‖ ^ 2 - ‖(S z).b‖ ^ 2} :=
    isOpen_lt continuous_const (by fun_prop)
  have h2 : IsOpen {z : ℂ |
      ‖conj (S z).a * (S z).b + conj (S z).b * (S z).c‖ ^ 2 <
        (1 - ‖(S z).a‖ ^ 2 - ‖(S z).b‖ ^ 2) * (1 - ‖(S z).c‖ ^ 2 - ‖(S z).b‖ ^ 2)} :=
    isOpen_lt (by fun_prop) (by fun_prop)
  exact h1.inter h2

/-- Upgrade `Admissible22 α (R t)` from `Metric.sphere (0 : ℂ) ρ` to an open disk `ball 0 r'`
(`r' > ρ`) for entrywise holomorphic `R : ℂ → Sym2C`. -/
theorem exists_ball_admissible22_of_sphere {α ρ : ℝ} (hρ : 0 < ρ) {R : ℂ → Sym2C}
    (hRa : Differentiable ℂ fun z ↦ (R z).a)
    (hRb : Differentiable ℂ fun z ↦ (R z).b)
    (hRc : Differentiable ℂ fun z ↦ (R z).c)
    (hsph : ∀ t ∈ Metric.sphere (0 : ℂ) ρ, Admissible22 α (R t)) :
    ∃ r' > ρ, ∀ z ∈ Metric.ball (0 : ℂ) r', Admissible22 α (R z) := by
  let Sp : ℂ → Sym2C := fun z ↦
    ⟨((1 - α : ℝ) : ℂ) + (α : ℂ) * (R z).a, (α : ℂ) * (R z).b,
     ((1 - α : ℝ) : ℂ) + (α : ℂ) * (R z).c⟩
  let Sm : ℂ → Sym2C := fun z ↦
    ⟨((1 - α : ℝ) : ℂ) - (α : ℂ) * (R z).a, -((α : ℂ) * (R z).b),
     ((1 - α : ℝ) : ℂ) - (α : ℂ) * (R z).c⟩
  have hMp : ∀ i k, Differentiable ℂ fun z ↦ sym2CMat' (Sp z) i k := by
    intro i k; fin_cases i <;> fin_cases k <;> dsimp [sym2CMat', Sp]
    · exact (hRa.const_mul _).const_add _
    · exact hRb.const_mul _
    · exact hRb.const_mul _
    · exact (hRc.const_mul _).const_add _
  have hMm : ∀ i k, Differentiable ℂ fun z ↦ sym2CMat' (Sm z) i k := by
    intro i k; fin_cases i <;> fin_cases k <;> dsimp [sym2CMat', Sm]
    · exact ((hRa.const_mul _).neg).const_add _
    · exact (hRb.const_mul _).neg
    · exact (hRb.const_mul _).neg
    · exact ((hRc.const_mul _).neg).const_add _
  have hcb_p := posDef_one_sub_on_closedBall hρ hMp
    fun t ht ↦ (contractive2_iff_posDef (Sp t)).1 (hsph t ht).1
  have hcb_m := posDef_one_sub_on_closedBall hρ hMm
    fun t ht ↦ (contractive2_iff_posDef (Sm t)).1 (hsph t ht).2
  have hca := hRa.continuous; have hcb := hRb.continuous; have hcc := hRc.continuous
  have hopen : IsOpen {z : ℂ | Admissible22 α (R z)} :=
    (isOpen_contractive2 (S := Sp) ((hca.const_mul _).const_add _) (hcb.const_mul _)
      ((hcc.const_mul _).const_add _)).inter
    (isOpen_contractive2 (S := Sm) (continuous_const.sub (hca.const_mul _))
      (hcb.const_mul _).neg (continuous_const.sub (hcc.const_mul _)))
  exact exists_gt_ball_subset_of_closedBall_subset_isOpen hρ hopen
    fun z hz ↦ ⟨(contractive2_iff_posDef (Sp z)).2 (hcb_p z hz),
      (contractive2_iff_posDef (Sm z)).2 (hcb_m z hz)⟩

/-- Reflected cubic covariance `R_s(t) = s t - (1 - s) t³`. -/
def reflCubic (s : ℝ) (t : ℂ) : ℂ :=
  (s : ℂ) * t - ((1 - s : ℝ) : ℂ) * t ^ 3

lemma differentiable_reflCubic (s : ℝ) : Differentiable ℂ (reflCubic s) := by
  unfold reflCubic; fun_prop

/-- Algebraic circle test for the reflected cubic `reflCubic s` (`deeper §1`, `check.py`
`contour_det`): if `0 < α < 1`, `0 < ρ`, `a = s * ρ`, `b = (1 - s) * ρ³`, `0 < b < a`, `a - b < 1`,
and `4 α a b ≤ (1 - α)(a - 9 b)`, then on `Metric.sphere (0 : ℂ) ρ` both `±reflCubic s t` satisfy
`Admissible1 α` and `detCost1 α ‖reflCubic s t‖ ≤ detCost1 α (a - b)`. -/
theorem reflCubic_sphere_admissible1_and_detCost1 {s α ρ : ℝ}
    (hα0 : 0 < α) (hα1 : α < 1) (hρ : 0 < ρ)
    (hb0 : 0 < (1 - s) * ρ ^ 3) (hba : (1 - s) * ρ ^ 3 < s * ρ)
    (hab1 : s * ρ - (1 - s) * ρ ^ 3 < 1)
    (hgate : 4 * α * (s * ρ) * ((1 - s) * ρ ^ 3) ≤
      (1 - α) * (s * ρ - 9 * ((1 - s) * ρ ^ 3))) :
    ∀ t ∈ Metric.sphere (0 : ℂ) ρ,
      Admissible1 α (reflCubic s t) ∧
      Admissible1 α (-reflCubic s t) ∧
      detCost1 α ‖reflCubic s t‖ ≤ detCost1 α (s * ρ - (1 - s) * ρ ^ 3) := by
  let a : ℝ := s * ρ
  let b : ℝ := (1 - s) * ρ ^ 3
  have ha0 : 0 < a := hb0.trans hba
  have hs0 : 0 < s := (pos_iff_pos_of_mul_pos ha0).2 hρ
  have h1s0 : 0 < 1 - s := (pos_iff_pos_of_mul_pos hb0).2 (pow_pos hρ 3)
  have hplus : ∀ t ∈ Metric.sphere (0 : ℂ) ρ,
      ‖((1 - α : ℝ) : ℂ) + (α : ℂ) * reflCubic s t‖ < 1 := by
    intro t ht
    rw [Metric.mem_sphere, dist_zero_right] at ht
    have hnorm : t.re ^ 2 + t.im ^ 2 = ρ ^ 2 := by
      have h1 := Complex.normSq_eq_norm_sq t
      rw [Complex.normSq_apply, ht] at h1; linarith
    let x : ℝ := t.re / ρ
    have hx_re : t.re = ρ * x := by dsimp only [x]; field_simp [hρ.ne']
    have him2 : t.im ^ 2 = ρ ^ 2 * (1 - x ^ 2) := by
      rw [hx_re] at hnorm; nlinarith
    have hx2_le1 : x ^ 2 ≤ 1 := by
      have hnn : 0 ≤ ρ ^ 2 * (1 - x ^ 2) := by rw [← him2]; exact sq_nonneg t.im
      linarith [nonneg_of_mul_nonneg_right hnn (sq_pos_of_pos hρ)]
    have hx_le1 : x ≤ 1 := by nlinarith
    have hx_ge1 : -1 ≤ x := by nlinarith
    have him4 : t.im ^ 4 = (ρ ^ 2 * (1 - x ^ 2)) ^ 2 := by rw [← him2]; ring
    have him6 : t.im ^ 6 = (ρ ^ 2 * (1 - x ^ 2)) ^ 3 := by rw [← him2]; ring
    have hid :
        ((1 - α) + α * (a - b)) ^ 2 -
          Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * reflCubic s t) =
        2 * α * (1 - x) * ((1 - α) * (a - b * (2 * x + 1) ^ 2) - 2 * α * a * b * (1 + x)) := by
      dsimp only [reflCubic, a, b]
      have ht3 : t ^ 3 = t * (t * t) := by ring
      rw [ht3]
      simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.sub_re,
        Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im]
      ring_nf
      rw [hx_re, him6, him4, him2]
      ring
    have h2x1 : (2 * x + 1) ^ 2 ≤ 9 := by nlinarith
    have hbr : 0 ≤ (1 - α) * (a - b * (2 * x + 1) ^ 2) - 2 * α * a * b * (1 + x) := by
      have h1 : b * (2 * x + 1) ^ 2 ≤ 9 * b :=
        mul_le_mul_of_nonneg_left h2x1 hb0.le |>.trans_eq (mul_comm _ _)
      have h2 : (1 - α) * (a - 9 * b) ≤ (1 - α) * (a - b * (2 * x + 1) ^ 2) :=
        mul_le_mul_of_nonneg_left (by linarith) (by linarith)
      have h3 : 2 * α * a * b * (1 + x) ≤ 4 * α * a * b := by
        have hpos : 0 ≤ 2 * α * a * b := by positivity
        have h1x : 1 + x ≤ 2 := by linarith
        calc 2 * α * a * b * (1 + x) ≤ 2 * α * a * b * 2 :=
            mul_le_mul_of_nonneg_left h1x hpos
          _ = 4 * α * a * b := by ring
      dsimp only [a, b] at h2 h3 ⊢
      linarith
    have hdiff_nn : 0 ≤ ((1 - α) + α * (a - b)) ^ 2 -
        Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * reflCubic s t) := by
      rw [hid]
      exact mul_nonneg (mul_nonneg (by positivity) (by linarith)) hbr
    have hend_lt : ((1 - α) + α * (a - b)) ^ 2 < 1 := by
      have hpos_end : 0 ≤ (1 - α) + α * (a - b) := by
        have : 0 < a - b := sub_pos.2 hba
        positivity
      have hlt1 : (1 - α) + α * (a - b) < 1 := by
        have hab_lt : α * (a - b) < α * 1 := mul_lt_mul_of_pos_left hab1 hα0
        linarith
      exact (sq_lt_one_iff₀ hpos_end).2 hlt1
    have hns_lt : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * reflCubic s t) < 1 := by
      linarith [hdiff_nn, hend_lt]
    rw [Complex.normSq_eq_norm_sq] at hns_lt
    exact (sq_lt_one_iff₀ (norm_nonneg _)).1 hns_lt
  intro t ht
  have hnt : -t ∈ Metric.sphere (0 : ℂ) ρ := by
    rw [Metric.mem_sphere, dist_zero_right, norm_neg]
    rwa [Metric.mem_sphere, dist_zero_right] at ht
  have hrc_neg : reflCubic s (-t) = -reflCubic s t := by
    unfold reflCubic; ring
  have hadm : Admissible1 α (reflCubic s t) := by
    refine ⟨hplus t ht, ?_⟩
    have hm := hplus (-t) hnt
    rwa [hrc_neg, mul_neg, ← sub_eq_add_neg] at hm
  refine ⟨hadm, admissible1_neg hadm, ?_⟩
  rw [Metric.mem_sphere, dist_zero_right] at ht
  have hnorm_ge : a - b ≤ ‖reflCubic s t‖ := by
    have htri := norm_sub_norm_le ((s : ℂ) * t) (((1 - s : ℝ) : ℂ) * t ^ 3)
    have hn1 : ‖(s : ℂ) * t‖ = a := by
      rw [norm_mul, Complex.norm_of_nonneg hs0.le, ht]
    have hn2 : ‖((1 - s : ℝ) : ℂ) * t ^ 3‖ = b := by
      rw [norm_mul, Complex.norm_of_nonneg h1s0.le, norm_pow, ht]
    rw [hn1, hn2] at htri
    exact htri
  unfold detCost1
  have hab_pos : 0 < a - b := sub_pos.2 hba
  have hsq_le : (a - b) ^ 2 ≤ ‖reflCubic s t‖ ^ 2 :=
    pow_le_pow_left₀ hab_pos.le hnorm_ge 2
  have hden_pos : 0 < α * (1 - α / 2 + α / 2 * (a - b) ^ 2) := by
    have : 0 < 1 - α / 2 := by linarith
    positivity
  refine one_div_le_one_div_of_le hden_pos (mul_le_mul_of_nonneg_left ?_ hα0.le)
  nlinarith

/-! #### `TM2` leaf and Q1 partition soundness for `ContourKernel` -/

private lemma nat_add_eq' (a b : ℕ) : Nat.add a b = a + b := rfl
private lemma nat_mul_eq' (a b : ℕ) : Nat.mul a b = a * b := rfl
private lemma nat_div_eq' (a b : ℕ) : Nat.div a b = a / b := rfl
private lemma nat_pow_eq' (a b : ℕ) : Nat.pow a b = a ^ b := rfl
private lemma int_add_eq' (a b : ℤ) : Int.add a b = a + b := rfl
private lemma int_sub_eq' (a b : ℤ) : Int.sub a b = a - b := rfl
private lemma int_mul_eq' (a b : ℤ) : Int.mul a b = a * b := rfl
private lemma int_neg_eq' (a : ℤ) : Int.neg a = -a := rfl

private lemma D64_pos_int' : (0 : ℤ) < D64 := by unfold D64; positivity
private lemma D64_pos' : (0 : ℝ) < (D64 : ℝ) := by exact_mod_cast D64_pos_int'
private lemma D64N_eq_R' : (D64N : ℝ) = (D64 : ℝ) := by norm_num [D64N, D64]

private lemma iAbs_cast' (a : ℤ) : ((iAbs a : ℕ) : ℝ) = |(a : ℝ)| := by
  have h : iAbs a = a.natAbs := by cases a <;> rfl
  rw [h, ← Int.cast_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]

private lemma iPos_iff' (a : ℤ) : iPos a = true ↔ (0 : ℤ) < a := by
  cases a with
  | ofNat n => cases n <;> simp [iPos]
  | negSucc n => simp [iPos]

private lemma fDown_abs_err' (x : ℤ) : |(x : ℝ) / (D64 : ℝ) - (fDown x : ℝ)| ≤ 1 := by
  have heq : fDown x = x / D64 := by cases x <;> rfl
  rw [heq]
  have hD := D64_pos'
  have h1 : ((x / D64 : ℤ) : ℝ) * (D64 : ℝ) ≤ (x : ℝ) := by
    exact_mod_cast Int.ediv_mul_le x D64_pos_int'.ne'
  have h2 : (x : ℝ) < ((x / D64 + 1 : ℤ) : ℝ) * (D64 : ℝ) := by
    exact_mod_cast Int.lt_ediv_add_one_mul_self x D64_pos_int'
  have h1' : (x / D64 : ℤ) ≤ (x : ℝ) / (D64 : ℝ) := (le_div_iff₀ hD).2 h1
  have h2' : (x : ℝ) / (D64 : ℝ) < ((x / D64 : ℤ) : ℝ) + 1 := by
    rw [div_lt_iff₀ hD]; push_cast at h2; exact h2
  exact abs_le.2 ⟨by linarith, by linarith⟩

private lemma divUpNat_ge' (n d : ℕ) (hd : 0 < d) : (n : ℝ) / (d : ℝ) ≤ (divUpNat n d : ℝ) := by
  have hdR : (0 : ℝ) < (d : ℝ) := by exact_mod_cast hd
  rw [div_le_iff₀ hdR]
  cases n with
  | zero => simp [divUpNat]
  | succ m =>
    simp only [divUpNat]
    have hdm := Nat.div_add_mod m d
    have hlt := Nat.mod_lt m hd
    have h1 : m + 1 ≤ (m / d + 1) * d := by nlinarith
    exact_mod_cast h1

private lemma fUpNat_ge' (n : ℕ) : (n : ℝ) / (D64 : ℝ) ≤ (fUpNat n : ℝ) := by
  have h : fUpNat n = divUpNat n D64N := by cases n <;> rfl
  rw [h, ← D64N_eq_R']
  exact divUpNat_ge' n D64N (by unfold D64N; positivity)

private def memTM2 (f : ℝ → ℝ) (a : TM2) : Prop :=
  ∀ u : ℝ, |u| ≤ 1 →
    |f u - ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ)| ≤
      (a.r : ℝ) / (D64 : ℝ)

private def memTMC (f : ℝ → ℂ) (Z : TMC) : Prop :=
  memTM2 (fun u ↦ (f u).re) Z.re ∧ memTM2 (fun u ↦ (f u).im) Z.im

private def memSCT (R : ℝ → Sym2C) (RT : SCT) : Prop :=
  memTMC (fun u ↦ (R u).a) RT.a ∧ memTMC (fun u ↦ (R u).b) RT.b ∧ memTMC (fun u ↦ (R u).c) RT.c

private lemma memTM2_zero' : memTM2 (fun _ ↦ (0 : ℝ)) tmZero := fun _ _ ↦ by simp [tmZero]

private lemma memTM2_one' : memTM2 (fun _ ↦ (1 : ℝ)) tmOne := fun _ _ ↦ by
  simp only [tmOne, Int.cast_zero, zero_mul, add_zero, Nat.cast_zero, zero_div,
    div_self D64_pos'.ne', sub_self, abs_zero, le_refl]

private lemma memTM2_ofRatTM' (q : ℚ) : memTM2 (fun _ ↦ (q : ℝ)) (ofRatTM q) := by
  intro u _
  have hD := D64_pos'
  have h1 : (ofRatDown64 q : ℝ) ≤ (q : ℝ) * (D64 : ℝ) := by
    have hq : ((ofRatDown64 q : ℤ) : ℚ) ≤ q * (D64 : ℚ) := Rat.le_floor_iff.1 le_rfl
    exact_mod_cast hq
  have h2 : (q : ℝ) * (D64 : ℝ) < (ofRatDown64 q : ℝ) + 1 := by
    have hq : q * (D64 : ℚ) < ((ofRatDown64 q : ℤ) : ℚ) + 1 := by
      unfold ofRatDown64
      simpa [Int.cast_add, Int.cast_one] using Rat.lt_floor_add_one (q * (D64 : ℚ))
    exact_mod_cast hq
  simp only [ofRatTM, Int.cast_zero, zero_mul, add_zero, Nat.cast_one]
  have h1' : (ofRatDown64 q : ℝ) / (D64 : ℝ) ≤ (q : ℝ) := (div_le_iff₀ hD).2 h1
  have h2' : (q : ℝ) < ((ofRatDown64 q : ℝ) + 1) / (D64 : ℝ) := (lt_div_iff₀ hD).2 h2
  have hdiv := add_div (ofRatDown64 q : ℝ) 1 (D64 : ℝ)
  exact abs_le.2 ⟨by linarith, by linarith⟩

private lemma memTM2_add' {f g : ℝ → ℝ} {a b : TM2} (hf : memTM2 f a) (hg : memTM2 g b) :
    memTM2 (fun u ↦ f u + g u) (tmAdd a b) := by
  intro u hu
  have h1 := hf u hu; have h2 := hg u hu
  simp only [tmAdd, iAdd, int_add_eq', nat_add_eq']
  have heq : f u + g u -
      (((a.c + b.c : ℤ) : ℝ) + ((a.d + b.d : ℤ) : ℝ) * u + ((a.q + b.q : ℤ) : ℝ) * u ^ 2) /
        (D64 : ℝ) =
      (f u - ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ)) +
      (g u - ((b.c : ℝ) + (b.d : ℝ) * u + (b.q : ℝ) * u ^ 2) / (D64 : ℝ)) := by
    push_cast; ring
  rw [heq]
  calc _ ≤ _ + _ := abs_add_le _ _
    _ ≤ (a.r : ℝ) / (D64 : ℝ) + (b.r : ℝ) / (D64 : ℝ) := add_le_add h1 h2
    _ = ((a.r + b.r : ℕ) : ℝ) / (D64 : ℝ) := by push_cast; ring

private lemma memTM2_neg' {f : ℝ → ℝ} {a : TM2} (hf : memTM2 f a) :
    memTM2 (fun u ↦ -f u) (tmNeg a) := by
  intro u hu
  have h1 := hf u hu
  simp only [tmNeg, iNeg, int_neg_eq']
  have heq : -f u -
      (((-a.c : ℤ) : ℝ) + ((-a.d : ℤ) : ℝ) * u + ((-a.q : ℤ) : ℝ) * u ^ 2) / (D64 : ℝ) =
      -(f u - ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ)) := by
    push_cast; ring
  rw [heq, abs_neg]; exact h1

private lemma memTM2_sub' {f g : ℝ → ℝ} {a b : TM2} (hf : memTM2 f a) (hg : memTM2 g b) :
    memTM2 (fun u ↦ f u - g u) (tmSub a b) := by
  have h := memTM2_add' hf (memTM2_neg' hg)
  intro u hu
  have h' := h u hu
  simp only [tmSub, iSub, tmAdd, tmNeg, iAdd, iNeg, int_add_eq', int_sub_eq', int_neg_eq',
    nat_add_eq', ← sub_eq_add_neg] at h' ⊢
  exact h'

private lemma memTM2_double' {f : ℝ → ℝ} {a : TM2} (hf : memTM2 f a) :
    memTM2 (fun u ↦ 2 * f u) (tmDouble a) := by
  simpa only [two_mul, tmDouble, tmAdd] using memTM2_add' hf hf

private lemma memTM2_mul' {f g : ℝ → ℝ} {a b : TM2} (hf : memTM2 f a) (hg : memTM2 g b) :
    memTM2 (fun u ↦ f u * g u) (tmMul a b) := by
  intro u hu
  have hD := D64_pos'
  have hu2 : |u ^ 2| ≤ 1 := by rw [abs_pow]; exact pow_le_one₀ (abs_nonneg u) hu
  have hu3 : |u ^ 3| ≤ 1 := by rw [abs_pow]; exact pow_le_one₀ (abs_nonneg u) hu
  have hu4 : |u ^ 4| ≤ 1 := by rw [abs_pow]; exact pow_le_one₀ (abs_nonneg u) hu
  let p1 : ℝ := ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ)
  let p2 : ℝ := ((b.c : ℝ) + (b.d : ℝ) * u + (b.q : ℝ) * u ^ 2) / (D64 : ℝ)
  let e1 : ℝ := f u - p1
  let e2 : ℝ := g u - p2
  have he1 : |e1| ≤ (a.r : ℝ) / (D64 : ℝ) := hf u hu
  have he2 : |e2| ≤ (b.r : ℝ) / (D64 : ℝ) := hg u hu
  have hp1 : |p1| ≤ (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|) / (D64 : ℝ) := by
    dsimp only [p1]; rw [abs_div, abs_of_pos hD]
    apply div_le_div_of_nonneg_right _ hD.le
    have hdu : |(a.d : ℝ) * u| ≤ |(a.d : ℝ)| := by
      rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu
    have hqu : |(a.q : ℝ) * u ^ 2| ≤ |(a.q : ℝ)| := by
      rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu2
    linarith [abs_add_le ((a.c : ℝ) + (a.d : ℝ) * u) ((a.q : ℝ) * u ^ 2),
      abs_add_le (a.c : ℝ) ((a.d : ℝ) * u)]
  have hp2 : |p2| ≤ (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|) / (D64 : ℝ) := by
    dsimp only [p2]; rw [abs_div, abs_of_pos hD]
    apply div_le_div_of_nonneg_right _ hD.le
    have hdu : |(b.d : ℝ) * u| ≤ |(b.d : ℝ)| := by
      rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu
    have hqu : |(b.q : ℝ) * u ^ 2| ≤ |(b.q : ℝ)| := by
      rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu2
    linarith [abs_add_le ((b.c : ℝ) + (b.d : ℝ) * u) ((b.q : ℝ) * u ^ 2),
      abs_add_le (b.c : ℝ) ((b.d : ℝ) * u)]
  let cZ : ℤ := iMul a.c b.c
  let dZ : ℤ := iAdd (iMul a.c b.d) (iMul a.d b.c)
  let qZ : ℤ := iAdd (iAdd (iMul a.c b.q) (iMul a.d b.d)) (iMul a.q b.c)
  have hfg :
      f u * g u - ((fDown cZ : ℝ) + (fDown dZ : ℝ) * u + (fDown qZ : ℝ) * u ^ 2) / (D64 : ℝ) =
      (((cZ : ℝ) / (D64 : ℝ) - (fDown cZ : ℝ)) +
       ((dZ : ℝ) / (D64 : ℝ) - (fDown dZ : ℝ)) * u +
       ((qZ : ℝ) / (D64 : ℝ) - (fDown qZ : ℝ)) * u ^ 2) / (D64 : ℝ) +
      ((((a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)) * u ^ 3 +
        ((a.q : ℝ) * (b.q : ℝ)) * u ^ 4) / (D64 : ℝ) ^ 2 +
       (e1 * p2 + e2 * p1 + e1 * e2)) := by
    have hfu : f u = p1 + e1 := by dsimp only [e1]; ring
    have hgu : g u = p2 + e2 := by dsimp only [e2]; ring
    rw [hfu, hgu]
    simp only [cZ, dZ, qZ, iAdd, iMul, int_add_eq', int_mul_eq', p1, p2]
    push_cast; field_simp; ring
  have hround :
      |(((cZ : ℝ) / (D64 : ℝ) - (fDown cZ : ℝ)) +
        ((dZ : ℝ) / (D64 : ℝ) - (fDown dZ : ℝ)) * u +
        ((qZ : ℝ) / (D64 : ℝ) - (fDown qZ : ℝ)) * u ^ 2) / (D64 : ℝ)| ≤ 3 / (D64 : ℝ) := by
    rw [abs_div, abs_of_pos hD]
    apply div_le_div_of_nonneg_right _ hD.le
    have h1 := fDown_abs_err' cZ
    have h2 : |((dZ : ℝ) / (D64 : ℝ) - (fDown dZ : ℝ)) * u| ≤ 1 := by
      rw [abs_mul]
      exact (mul_le_mul (fDown_abs_err' dZ) hu (abs_nonneg _) zero_le_one).trans_eq (mul_one _)
    have h3 : |((qZ : ℝ) / (D64 : ℝ) - (fDown qZ : ℝ)) * u ^ 2| ≤ 1 := by
      rw [abs_mul]
      exact (mul_le_mul (fDown_abs_err' qZ) hu2 (abs_nonneg _) zero_le_one).trans_eq (mul_one _)
    linarith [abs_add_le (((cZ : ℝ) / (D64 : ℝ) - (fDown cZ : ℝ)) +
        ((dZ : ℝ) / (D64 : ℝ) - (fDown dZ : ℝ)) * u)
      (((qZ : ℝ) / (D64 : ℝ) - (fDown qZ : ℝ)) * u ^ 2),
      abs_add_le ((cZ : ℝ) / (D64 : ℝ) - (fDown cZ : ℝ))
        (((dZ : ℝ) / (D64 : ℝ) - (fDown dZ : ℝ)) * u)]
  let b1N := Nat.add (Nat.add (iAbs a.c) (iAbs a.d)) (iAbs a.q)
  let b2N := Nat.add (Nat.add (iAbs b.c) (iAbs b.d)) (iAbs b.q)
  let t3N := iAbs (iAdd (iMul a.d b.q) (iMul a.q b.d))
  let t4N := Nat.mul (iAbs a.q) (iAbs b.q)
  let trN := Nat.add (Nat.add t3N t4N)
    (Nat.add (Nat.add (Nat.mul a.r b2N) (Nat.mul b.r b1N)) (Nat.mul a.r b.r))
  have htrR : (trN : ℝ) =
      |(a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)| + |(a.q : ℝ)| * |(b.q : ℝ)| +
      ((a.r : ℝ) * (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|) +
       (b.r : ℝ) * (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|) + (a.r : ℝ) * (b.r : ℝ)) := by
    simp only [trN, t3N, t4N, b1N, b2N, nat_add_eq', nat_mul_eq']
    push_cast
    rw [iAbs_cast', iAbs_cast', iAbs_cast', iAbs_cast', iAbs_cast', iAbs_cast', iAbs_cast']
    simp only [iAdd, iMul, int_add_eq', int_mul_eq']; push_cast; ring
  have htail :
      |(((a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)) * u ^ 3 +
        ((a.q : ℝ) * (b.q : ℝ)) * u ^ 4) / (D64 : ℝ) ^ 2 +
       (e1 * p2 + e2 * p1 + e1 * e2)| ≤ (trN : ℝ) / (D64 : ℝ) ^ 2 := by
    have hA : |((a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)) * u ^ 3| ≤
        |(a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)| := by
      rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu3
    have hB : |((a.q : ℝ) * (b.q : ℝ)) * u ^ 4| ≤ |(a.q : ℝ)| * |(b.q : ℝ)| := by
      rw [abs_mul, abs_mul]; exact mul_le_of_le_one_right (by positivity) hu4
    have hAB : |(((a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)) * u ^ 3 +
        ((a.q : ℝ) * (b.q : ℝ)) * u ^ 4) / (D64 : ℝ) ^ 2| ≤
        (|(a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)| +
          |(a.q : ℝ)| * |(b.q : ℝ)|) / (D64 : ℝ) ^ 2 := by
      rw [abs_div, abs_of_pos (pow_pos hD 2)]
      exact div_le_div_of_nonneg_right ((abs_add_le _ _).trans (add_le_add hA hB))
        (pow_pos hD 2).le
    have hC1 : |e1 * p2| ≤
        ((a.r : ℝ) * (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|)) / (D64 : ℝ) ^ 2 := by
      rw [abs_mul]
      exact (mul_le_mul he1 hp2 (abs_nonneg _) (by positivity)).trans_eq (by ring)
    have hC2 : |e2 * p1| ≤
        ((b.r : ℝ) * (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|)) / (D64 : ℝ) ^ 2 := by
      rw [abs_mul]
      exact (mul_le_mul he2 hp1 (abs_nonneg _) (by positivity)).trans_eq (by ring)
    have hC3 : |e1 * e2| ≤ ((a.r : ℝ) * (b.r : ℝ)) / (D64 : ℝ) ^ 2 := by
      rw [abs_mul]
      exact (mul_le_mul he1 he2 (abs_nonneg _) (by positivity)).trans_eq (by ring)
    have hd1 := add_div ((a.r : ℝ) * (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|))
      ((b.r : ℝ) * (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|)) ((D64 : ℝ) ^ 2)
    have hd2 := add_div ((a.r : ℝ) * (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|) +
      (b.r : ℝ) * (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|)) ((a.r : ℝ) * (b.r : ℝ)) ((D64 : ℝ) ^ 2)
    have hC : |e1 * p2 + e2 * p1 + e1 * e2| ≤
        ((a.r : ℝ) * (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|) +
         (b.r : ℝ) * (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|) +
         (a.r : ℝ) * (b.r : ℝ)) / (D64 : ℝ) ^ 2 := by
      have htri1 := abs_add_le (e1 * p2 + e2 * p1) (e1 * e2)
      have htri2 := abs_add_le (e1 * p2) (e2 * p1)
      linarith
    rw [htrR]
    have hd3 := add_div (|(a.d : ℝ) * (b.q : ℝ) + (a.q : ℝ) * (b.d : ℝ)| +
        |(a.q : ℝ)| * |(b.q : ℝ)|)
      ((a.r : ℝ) * (|(b.c : ℝ)| + |(b.d : ℝ)| + |(b.q : ℝ)|) +
       (b.r : ℝ) * (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|) +
       (a.r : ℝ) * (b.r : ℝ)) ((D64 : ℝ) ^ 2)
    exact (abs_add_le _ _).trans (by linarith)
  have hup : (trN : ℝ) / (D64 : ℝ) ^ 2 ≤ (fUpNat trN : ℝ) / (D64 : ℝ) := by
    have h2 := div_le_div_of_nonneg_right (fUpNat_ge' trN) hD.le
    simpa [div_div, sq] using h2
  change |f u * g u -
      ((fDown cZ : ℝ) + (fDown dZ : ℝ) * u + (fDown qZ : ℝ) * u ^ 2) / (D64 : ℝ)| ≤
    ((Nat.add (fUpNat trN) 3 : ℕ) : ℝ) / (D64 : ℝ)
  rw [hfg]
  calc _ ≤ _ + _ := abs_add_le _ _
    _ ≤ 3 / (D64 : ℝ) + (trN : ℝ) / (D64 : ℝ) ^ 2 := add_le_add hround htail
    _ ≤ 3 / (D64 : ℝ) + (fUpNat trN : ℝ) / (D64 : ℝ) := add_le_add le_rfl hup
    _ = ((Nat.add (fUpNat trN) 3 : ℕ) : ℝ) / (D64 : ℝ) := by
        simp only [nat_add_eq']; push_cast; ring

private lemma memTM2_lo' {f : ℝ → ℝ} {a : TM2} (hf : memTM2 f a) {u : ℝ} (hu : |u| ≤ 1) :
    (tmLo a : ℝ) / (D64 : ℝ) ≤ f u := by
  have h1 := (abs_le.1 (hf u hu)).1
  have hu2 : |u ^ 2| ≤ 1 := by rw [abs_pow]; exact pow_le_one₀ (abs_nonneg u) hu
  have hdu : -|(a.d : ℝ)| ≤ (a.d : ℝ) * u :=
    (abs_le.1 (by rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu)).1
  have hqu : -|(a.q : ℝ)| ≤ (a.q : ℝ) * u ^ 2 :=
    (abs_le.1 (by rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu2)).1
  have hlo : (tmLo a : ℝ) = (a.c : ℝ) - (|(a.d : ℝ)| + |(a.q : ℝ)| + (a.r : ℝ)) := by
    simp only [tmLo, iSub, int_sub_eq', Int.ofNat_eq_natCast, nat_add_eq']
    push_cast; rw [iAbs_cast', iAbs_cast']
  rw [hlo]
  have hdiv := div_le_div_of_nonneg_right
    (show (a.c : ℝ) - (|(a.d : ℝ)| + |(a.q : ℝ)| + (a.r : ℝ)) ≤
      (a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2 - (a.r : ℝ) by linarith) D64_pos'.le
  linarith [sub_div ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) (a.r : ℝ) (D64 : ℝ)]

private lemma pos_of_tmLo_pos' {f : ℝ → ℝ} {a : TM2} (hf : memTM2 f a)
    (hp : iPos (tmLo a) = true) {u : ℝ} (hu : |u| ≤ 1) : 0 < f u := by
  have hposR : (0 : ℝ) < (tmLo a : ℝ) := by exact_mod_cast (iPos_iff' _).1 hp
  exact lt_of_lt_of_le (div_pos hposR D64_pos') (memTM2_lo' hf hu)

private lemma memTM2_absHi' {f : ℝ → ℝ} {a : TM2} (hf : memTM2 f a) {u : ℝ} (hu : |u| ≤ 1) :
    |f u| ≤ (tmAbsHi a : ℝ) / (D64 : ℝ) := by
  have h1 := hf u hu
  have hu2 : |u ^ 2| ≤ 1 := by rw [abs_pow]; exact pow_le_one₀ (abs_nonneg u) hu
  have hdu : |(a.d : ℝ) * u| ≤ |(a.d : ℝ)| := by
    rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu
  have hqu : |(a.q : ℝ) * u ^ 2| ≤ |(a.q : ℝ)| := by
    rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg _) hu2
  have hp : |((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ)| ≤
      (|(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)|) / (D64 : ℝ) := by
    rw [abs_div, abs_of_pos D64_pos']
    apply div_le_div_of_nonneg_right _ D64_pos'.le
    linarith [abs_add_le ((a.c : ℝ) + (a.d : ℝ) * u) ((a.q : ℝ) * u ^ 2),
      abs_add_le (a.c : ℝ) ((a.d : ℝ) * u)]
  have heq : (tmAbsHi a : ℝ) = |(a.c : ℝ)| + |(a.d : ℝ)| + |(a.q : ℝ)| + (a.r : ℝ) := by
    simp only [tmAbsHi, nat_add_eq']; push_cast; rw [iAbs_cast', iAbs_cast', iAbs_cast']
  have hf_split : f u = (f u - ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ)) +
      ((a.c : ℝ) + (a.d : ℝ) * u + (a.q : ℝ) * u ^ 2) / (D64 : ℝ) := by ring
  rw [hf_split, heq]
  exact (abs_add_le _ _).trans ((add_le_add h1 hp).trans_eq (by ring))

private lemma memTM2_invPos' {f : ℝ → ℝ} {a b : TM2} (hf : memTM2 f a)
    (hi : tmInvPos a = some b) :
    memTM2 (fun u ↦ (f u)⁻¹) b := by
  unfold tmInvPos at hi
  dsimp only at hi
  cases hc : a.c with
  | negSucc _ => rw [hc] at hi; simp at hi
  | ofNat cN =>
    rw [hc] at hi
    cases hlo : iSub (Int.ofNat cN) (Int.ofNat (Nat.add (Nat.add (iAbs a.d) (iAbs a.q)) a.r)) with
    | negSucc _ => rw [hlo] at hi; simp at hi
    | ofNat loVal =>
      rw [hlo] at hi
      cases loVal with
      | zero => simp at hi
      | succ loM =>
        dsimp only at hi
        injection hi with hb; subst hb
        let loN := Nat.succ loM
        have hlo_eq : tmLo a = Int.ofNat loN := by unfold tmLo; rw [hc]; exact hlo
        have hlo_pos : 0 < loN := Nat.succ_pos loM
        have hlo_posR : (0 : ℝ) < (loN : ℝ) := by exact_mod_cast hlo_pos
        have hf_ge : ∀ u : ℝ, |u| ≤ 1 → (loN : ℝ) / (D64 : ℝ) ≤ f u := fun u hu ↦ by
          have h := memTM2_lo' hf hu
          rwa [hlo_eq, Int.ofNat_eq_natCast, Int.cast_natCast] at h
        intro u hu
        have hfu_pos : 0 < f u := lt_of_lt_of_le (div_pos hlo_posR D64_pos') (hf_ge u hu)
        let ic := Int.ofNat (Nat.div D64SqN cN)
        let ic2 := fDown (iMul ic ic)
        let d2 := fDown (iMul (iNeg a.d) ic2)
        let d2c := fDown (iMul (fDown (iMul a.d a.d)) ic)
        let q2 := fDown (iMul (iSub d2c a.q) ic2)
        let p : TM2 := ⟨ic, d2, q2, 0⟩
        let pFun : ℝ → ℝ := fun t ↦ ((ic : ℝ) + (d2 : ℝ) * t + (q2 : ℝ) * t ^ 2) / (D64 : ℝ)
        have hp : memTM2 pFun p := fun _ _ ↦ by simp [pFun, p]
        have hres : memTM2 (fun t ↦ 1 - f t * pFun t) (tmSub tmOne (tmMul a p)) :=
          memTM2_sub' memTM2_one' (memTM2_mul' hf hp)
        have hres_bd := memTM2_absHi' hres hu
        let ah := tmAbsHi (tmSub tmOne (tmMul a p))
        rw [show ((ic : ℝ) + (d2 : ℝ) * u + (q2 : ℝ) * u ^ 2) / (D64 : ℝ) = pFun u from rfl,
          show (f u)⁻¹ - pFun u = (1 - f u * pFun u) / f u by field_simp [hfu_pos.ne'],
          abs_div, abs_of_pos hfu_pos]
        have hD := D64_pos'
        calc |1 - f u * pFun u| / f u
            ≤ ((ah : ℝ) / (D64 : ℝ)) / ((loN : ℝ) / (D64 : ℝ)) :=
              div_le_div₀ (by positivity) hres_bd (div_pos hlo_posR hD) (hf_ge u hu)
          _ = (((Nat.mul ah D64N : ℕ) : ℝ) / (loN : ℝ)) / (D64 : ℝ) := by
              simp only [nat_mul_eq']; push_cast; rw [D64N_eq_R']; field_simp [hD.ne']
          _ ≤ (divUpNat (Nat.mul ah D64N) loN : ℝ) / (D64 : ℝ) :=
              div_le_div_of_nonneg_right (divUpNat_ge' (Nat.mul ah D64N) loN hlo_pos) hD.le

private lemma memTMC_add' {f g : ℝ → ℂ} {Z W : TMC} (hf : memTMC f Z) (hg : memTMC g W) :
    memTMC (fun u ↦ f u + g u) (tmcAdd Z W) :=
  ⟨by simpa [tmcAdd] using memTM2_add' hf.1 hg.1, by simpa [tmcAdd] using memTM2_add' hf.2 hg.2⟩

private lemma memTMC_sub' {f g : ℝ → ℂ} {Z W : TMC} (hf : memTMC f Z) (hg : memTMC g W) :
    memTMC (fun u ↦ f u - g u) (tmcSub Z W) :=
  ⟨by simpa [tmcSub] using memTM2_sub' hf.1 hg.1, by simpa [tmcSub] using memTM2_sub' hf.2 hg.2⟩

private lemma memTMC_neg' {f : ℝ → ℂ} {Z : TMC} (hf : memTMC f Z) :
    memTMC (fun u ↦ -f u) (tmcNeg Z) :=
  ⟨by simpa [tmcNeg] using memTM2_neg' hf.1, by simpa [tmcNeg] using memTM2_neg' hf.2⟩

private lemma memTMC_conj' {f : ℝ → ℂ} {Z : TMC} (hf : memTMC f Z) :
    memTMC (fun u ↦ conj (f u)) ⟨Z.re, tmNeg Z.im⟩ :=
  ⟨by simpa using hf.1, by simpa using memTM2_neg' hf.2⟩

private lemma memTMC_ofR' {f : ℝ → ℝ} {a : TM2} (hf : memTM2 f a) :
    memTMC (fun u ↦ (f u : ℂ)) (tmcOfR a) :=
  ⟨by simpa [tmcOfR] using hf, by simpa [tmcOfR] using memTM2_zero'⟩

private lemma memTMC_mul' {f g : ℝ → ℂ} {Z W : TMC} (hf : memTMC f Z) (hg : memTMC g W) :
    memTMC (fun u ↦ f u * g u) (tmcMul Z W) :=
  ⟨by simpa [tmcMul, Complex.mul_re] using
      memTM2_sub' (memTM2_mul' hf.1 hg.1) (memTM2_mul' hf.2 hg.2),
   by simpa [tmcMul, Complex.mul_im] using
      memTM2_add' (memTM2_mul' hf.1 hg.2) (memTM2_mul' hf.2 hg.1)⟩

private lemma memTM2_normSq' {f : ℝ → ℂ} {Z : TMC} (hf : memTMC f Z) :
    memTM2 (fun u ↦ ‖f u‖ ^ 2) (tmcNormSq Z) := by
  unfold tmcNormSq
  have h := memTM2_add' (memTM2_mul' hf.1 hf.1) (memTM2_mul' hf.2 hf.2)
  convert h using 1; funext u
  rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]

private lemma memTMC_horner' {x : ℝ → ℂ} {X : TMC} (hx : memTMC x X) :
    ∀ (pl : List ℚ),
      memTMC (fun u ↦ Polynomial.aeval (x u) (ofListQ pl)) (tmcHorner X (pl.map ofRatTM))
  | [] => by
    simp only [List.map_nil, tmcHorner, ofListQ, map_zero]
    exact ⟨memTM2_zero', memTM2_zero'⟩
  | c :: cs => by
    simp only [List.map_cons, tmcHorner, ofListQ, map_add, map_mul, Polynomial.aeval_C,
      Polynomial.aeval_X, Complex.coe_algebraMap]
    exact memTMC_add' (memTMC_ofR' (memTM2_ofRatTM' c)) (memTMC_mul' hx (memTMC_horner' hx cs))

private lemma splitEvenOdd_map {α β : Type} (f : α → β) :
    ∀ (l : List α),
      splitEvenOdd (l.map f) = ((splitEvenOdd l).1.map f, (splitEvenOdd l).2.map f)
  | [] => rfl
  | [_] => rfl
  | a :: b :: rest => by
    simp only [List.map_cons, splitEvenOdd, splitEvenOdd_map f rest]

private lemma aeval_ofListQ_splitEvenOdd (z : ℂ) :
    ∀ (l : List ℚ),
      Polynomial.aeval z (ofListQ l) =
        Polynomial.aeval (z ^ 2) (ofListQ (splitEvenOdd l).1) +
          z * Polynomial.aeval (z ^ 2) (ofListQ (splitEvenOdd l).2)
  | [] => by simp [splitEvenOdd, ofListQ]
  | [a] => by simp [splitEvenOdd, ofListQ]
  | a :: b :: rest => by
    simp only [splitEvenOdd, ofListQ, map_add, map_mul, Polynomial.aeval_C,
      Polynomial.aeval_X, Complex.coe_algebraMap]
    rw [aeval_ofListQ_splitEvenOdd z rest]
    ring

private lemma memTMC_estrin' :
    ∀ (d : ℕ) {x : ℝ → ℂ} {X : TMC}, memTMC x X →
      ∀ (pl : List ℚ),
        memTMC (fun u ↦ Polynomial.aeval (x u) (ofListQ pl)) (tmcEstrin d X (pl.map ofRatTM))
  | _, _, _, _, [] => by
    simp only [List.map_nil, tmcEstrin, ofListQ, map_zero]
    exact ⟨memTM2_zero', memTM2_zero'⟩
  | _, _, _, _, [c] => by
    simp only [List.map_cons, List.map_nil, tmcEstrin, ofListQ,
      mul_zero, add_zero, Polynomial.aeval_C, Complex.coe_algebraMap]
    exact memTMC_ofR' (memTM2_ofRatTM' c)
  | 0, _, _, hx, c1 :: c2 :: cs => by
    change memTMC (fun u ↦ Polynomial.aeval _ (ofListQ (c1 :: c2 :: cs)))
      (tmcHorner _ ((c1 :: c2 :: cs).map ofRatTM))
    exact memTMC_horner' hx (c1 :: c2 :: cs)
  | d + 1, x, X, hx, c1 :: c2 :: cs => by
    set pl := c1 :: c2 :: cs
    have hmap : splitEvenOdd (pl.map ofRatTM) =
        ((splitEvenOdd pl).1.map ofRatTM, (splitEvenOdd pl).2.map ofRatTM) :=
      splitEvenOdd_map ofRatTM pl
    have hx2 : memTMC (fun u ↦ x u ^ 2) (tmcMul X X) := by
      simpa only [sq] using memTMC_mul' hx hx
    have hev := memTMC_estrin' d hx2 (splitEvenOdd pl).1
    have hod := memTMC_estrin' d hx2 (splitEvenOdd pl).2
    have hcomb := memTMC_add' hev (memTMC_mul' hx hod)
    have htm : tmcEstrin (d + 1) X (pl.map ofRatTM) =
        tmcAdd (tmcEstrin d (tmcMul X X) ((splitEvenOdd pl).1.map ofRatTM))
          (tmcMul X (tmcEstrin d (tmcMul X X) ((splitEvenOdd pl).2.map ofRatTM))) := by
      dsimp only [pl, List.map_cons, tmcEstrin]
      change tmcAdd (tmcEstrin d (tmcMul X X) (splitEvenOdd (pl.map ofRatTM)).1)
        (tmcMul X (tmcEstrin d (tmcMul X X) (splitEvenOdd (pl.map ofRatTM)).2)) = _
      rw [hmap]
    rw [htm]
    convert hcomb using 1; funext u
    exact aeval_ofListQ_splitEvenOdd (x u) pl

private lemma memSCT_evalRSmoothed' {ctQ stQ seQ : ℚ} {pl ql : List ℚ} {t : ℝ → ℂ} {T : TMC}
    (ht : memTMC t T) :
    memSCT (fun u ↦ RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
        (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
        (ofListQ pl) (ofListQ ql) (t u))
      (evalRSmoothedEstrin (mkSmoothedTMData ctQ stQ seQ pl ql) T) := by
  let m00Q : ℚ := ctQ * ctQ + seQ * stQ * stQ
  let m01Q : ℚ := ctQ * stQ * (1 - seQ)
  let m11Q : ℚ := stQ * stQ + seQ * ctQ * ctQ
  have hm00 : (m00Q : ℝ) = m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) := by simp [m00Q, m00Sym]; ring
  have hm01 : (m01Q : ℝ) = m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) := by simp [m01Q, m01Sym]
  have hm11 : (m11Q : ℝ) = m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) := by simp [m11Q, m11Sym]; ring
  have hp : memTMC (fun u ↦ t u * Polynomial.aeval (t u ^ 2) (ofListQ pl))
      (tmcMul T (tmcEstrin 10 (tmcMul T T) (pl.map ofRatTM))) := by
    simpa only [sq] using memTMC_mul' ht (memTMC_estrin' 10 (memTMC_mul' ht ht) pl)
  have hq : memTMC (fun u ↦ t u * Polynomial.aeval (t u ^ 2) (ofListQ ql))
      (tmcMul T (tmcEstrin 10 (tmcMul T T) (ql.map ofRatTM))) := by
    simpa only [sq] using memTMC_mul' ht (memTMC_estrin' 10 (memTMC_mul' ht ht) ql)
  have hlc : ∀ {c1 c2 : ℚ} {a b : TM2} {pF qF : ℝ → ℂ} {pT qT : TMC},
      memTM2 (fun _ ↦ (c1 : ℝ)) a → memTM2 (fun _ ↦ (c2 : ℝ)) b →
      memTMC pF pT → memTMC qF qT →
      memTMC (fun u ↦ ((c1 : ℝ) : ℂ) * pF u + ((c2 : ℝ) : ℂ) * qF u)
        ⟨tmAdd (tmMul a pT.re) (tmMul b qT.re), tmAdd (tmMul a pT.im) (tmMul b qT.im)⟩ :=
    fun hc1 hc2 hp' hq' ↦
      ⟨by simpa only [Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
            zero_mul, sub_zero] using memTM2_add' (memTM2_mul' hc1 hp'.1) (memTM2_mul' hc2 hq'.1),
       by simpa only [Complex.add_im, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
            zero_mul, add_zero] using memTM2_add' (memTM2_mul' hc1 hp'.2) (memTM2_mul' hc2 hq'.2)⟩
  have h00 := hlc (memTM2_ofRatTM' (m00Q * m00Q)) (memTM2_ofRatTM' (m01Q * m01Q)) hp hq
  have h01 := hlc (memTM2_ofRatTM' (m00Q * m01Q)) (memTM2_ofRatTM' (m01Q * m11Q)) hp hq
  have h11 := hlc (memTM2_ofRatTM' (m01Q * m01Q)) (memTM2_ofRatTM' (m11Q * m11Q)) hp hq
  unfold memSCT evalRSmoothedEstrin mkSmoothedTMData; dsimp only
  refine ⟨?_, ?_, ?_⟩
  · convert h00 using 1; funext u; simp only [RtGen, ← hm00, ← hm01]; push_cast; ring
  · convert h01 using 1; funext u; simp only [RtGen, ← hm00, ← hm01, ← hm11]; push_cast; ring
  · convert h11 using 1; funext u; simp only [RtGen, ← hm01, ← hm11]; push_cast; ring

private lemma memTMC_circleTM' {rhoQ : ℚ} {sm h : ℤ} {tT : TMC} {onePs2T : TM2}
    (hc : circleTM (ofRatTM rhoQ) sm h = some (tT, onePs2T)) :
    memTMC (fun u ↦ chartPt (rhoQ : ℝ) false (((sm : ℝ) + (h : ℝ) * u) / (D64 : ℝ))) tT := by
  let sFun : ℝ → ℝ := fun u ↦ ((sm : ℝ) + (h : ℝ) * u) / (D64 : ℝ)
  unfold circleTM at hc; dsimp only at hc
  let sTM : TM2 := ⟨sm, h, 0, 0⟩
  have hs : memTM2 sFun sTM := fun _ _ ↦ by
    simp only [sFun, sTM, Int.cast_zero, zero_mul, add_zero, Nat.cast_zero, zero_div, sub_self,
      abs_zero, le_refl]
  have hs2 : memTM2 (fun u ↦ (sFun u) ^ 2) (tmMul sTM sTM) := by
    simpa only [sq] using memTM2_mul' hs hs
  have h1s2 : memTM2 (fun u ↦ 1 + (sFun u) ^ 2) (tmAdd tmOne (tmMul sTM sTM)) :=
    memTM2_add' memTM2_one' hs2
  cases hdi : tmInvPos (tmAdd tmOne (tmMul sTM sTM)) with
  | none => rw [hdi] at hc; simp at hc
  | some di =>
    rw [hdi] at hc
    injection hc with hpair
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hpair
    have hinv := memTM2_invPos' h1s2 hdi
    have hrho := memTM2_ofRatTM' rhoQ
    have hx := memTM2_mul' (memTM2_mul' hrho (memTM2_sub' memTM2_one' hs2)) hinv
    have hy := memTM2_mul' (memTM2_mul' hrho (memTM2_double' hs)) hinv
    refine ⟨?_, ?_⟩
    · convert hx using 1; funext u
      simp only [sFun, chartPt, sigB, Bool.false_eq_true, ↓reduceIte, one_mul, Complex.add_re,
        Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im, Complex.ofReal_im,
        mul_zero, mul_one, sub_zero, add_zero, div_eq_mul_inv]
    · convert hy using 1; funext u
      simp only [sFun, chartPt, sigB, Bool.false_eq_true, ↓reduceIte, one_mul, Complex.add_im,
        Complex.ofReal_re, Complex.mul_im, Complex.I_re, Complex.I_im, Complex.ofReal_im,
        mul_zero, mul_one, zero_add, add_zero, div_eq_mul_inv]

private lemma checkPartBool_sound' (unit : ℕ) (leafOK : ℤ → ℤ → Bool) (P : ℝ → Prop)
    (hleaf : ∀ (pos w : ℕ), leafOK (Int.ofNat (Nat.mul (Nat.add (Nat.add pos pos) w) unit))
        (Int.ofNat (Nat.mul w unit)) = true →
      ∀ s : ℝ, ((pos : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) ≤ s →
        s ≤ (((pos + w : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) → P s) :
    ∀ (steps : List ℕ) (pos : ℕ),
      steps ≠ [] →
      checkPartBool unit leafOK pos steps = true →
      ∀ s : ℝ, ((pos : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) ≤ s →
        s ≤ (((pos + sumNatList steps : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) → P s
  | [], _, hne, _, _, _, _ => absurd rfl hne
  | [w], pos, _, hok, s, h1, h2 => by
    simp only [checkPartBool, Bool.and_true] at hok
    simp only [sumNatList, nat_add_eq', add_zero] at h2
    exact hleaf pos w hok s h1 h2
  | w :: w2 :: rest, pos, _, hok, s, h1, h2 => by
    unfold checkPartBool at hok; dsimp only at hok; rw [Bool.and_eq_true] at hok
    let mid : ℝ := (((pos + w : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ)
    rcases le_total s mid with hsm | hms
    · exact hleaf pos w hok.1 s h1 hsm
    · have h2' : s ≤
          ((((pos + w) + sumNatList (w2 :: rest) : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) := by
        simpa only [sumNatList, nat_add_eq', Nat.add_assoc] using h2
      exact checkPartBool_sound' unit leafOK P hleaf (w2 :: rest) (pos + w)
        (List.cons_ne_nil _ _) hok.2 s hms h2'

private lemma unit_mul_pow2' {k : ℕ} (hk : k ≤ 63) :
    2 * 2 ^ k * (Nat.div D64N (Nat.mul 2 (Nat.pow 2 k))) = D64N := by
  have hD : D64N = 2 ^ 64 := by norm_num [D64N]
  have hpow : Nat.mul 2 (Nat.pow 2 k) = 2 ^ (k + 1) := by
    simp only [nat_mul_eq', nat_pow_eq', pow_succ']
  rw [hpow, hD, nat_div_eq', Nat.pow_div (by omega) (by norm_num),
    show 2 * 2 ^ k = 2 ^ (k + 1) by rw [pow_succ'], ← pow_add]
  congr 1; omega

private lemma exists_u_of_leaf' {unit pos w : ℕ} {s : ℝ} (hu_pos : 0 < unit)
    (h1 : ((pos : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) ≤ s)
    (h2 : s ≤ (((pos + w : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ)) :
    ∃ u : ℝ, |u| ≤ 1 ∧
      s = (((Int.ofNat (Nat.mul (Nat.add (Nat.add pos pos) w) unit) : ℤ) : ℝ) +
           ((Int.ofNat (Nat.mul w unit) : ℤ) : ℝ) * u) / (D64 : ℝ) := by
  rcases Nat.eq_zero_or_pos w with rfl | hw
  · refine ⟨0, by norm_num, ?_⟩
    have hs : s = ((pos : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) := le_antisymm (by simpa using h2) h1
    rw [hs]; simp only [Int.ofNat_eq_natCast, nat_add_eq', nat_mul_eq']; push_cast; ring
  · let sm : ℝ := (((2 * pos + w) * unit : ℕ) : ℝ)
    let h : ℝ := ((w * unit : ℕ) : ℝ)
    have hh : 0 < h := by dsimp only [h]; positivity
    let u : ℝ := (s * (D64 : ℝ) - sm) / h
    have hD := D64_pos'
    have h1' : (pos : ℝ) * 2 * (unit : ℝ) ≤ s * (D64 : ℝ) := (div_le_iff₀ hD).1 h1
    have h2' : s * (D64 : ℝ) ≤ ((pos + w : ℕ) : ℝ) * 2 * (unit : ℝ) := (le_div_iff₀ hD).1 h2
    have hsm_h : sm - h = (pos : ℝ) * 2 * (unit : ℝ) := by dsimp only [sm, h]; push_cast; ring
    have hsm_ph : sm + h = ((pos + w : ℕ) : ℝ) * 2 * (unit : ℝ) := by
      dsimp only [sm, h]; push_cast; ring
    refine ⟨u, abs_le.2 ⟨?_, ?_⟩, ?_⟩
    · dsimp only [u]; rw [le_div_iff₀ hh]; linarith
    · dsimp only [u]; rw [div_le_iff₀ hh]; linarith
    · dsimp only [u, sm, h]
      simp only [Int.ofNat_eq_natCast, nat_add_eq', nat_mul_eq']
      push_cast; field_simp [hh.ne', hD.ne']; ring

private lemma memTMC_real_lc {c1 c2 : ℝ} {a b : TM2} {f g : ℝ → ℂ} {F G : TMC}
    (ha : memTM2 (fun _ ↦ c1) a) (hb : memTM2 (fun _ ↦ c2) b)
    (hf : memTMC f F) (hg : memTMC g G) :
    memTMC (fun u ↦ (c1 : ℂ) * f u + (c2 : ℂ) * g u)
      ⟨tmAdd (tmMul a F.re) (tmMul b G.re), tmAdd (tmMul a F.im) (tmMul b G.im)⟩ :=
  ⟨by simpa only [Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        zero_mul, sub_zero] using memTM2_add' (memTM2_mul' ha hf.1) (memTM2_mul' hb hg.1),
   by simpa only [Complex.add_im, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
        zero_mul, add_zero] using memTM2_add' (memTM2_mul' ha hf.2) (memTM2_mul' hb hg.2)⟩

private lemma memTMC_real_mul {c : ℝ} {a : TM2} {f : ℝ → ℂ} {F : TMC}
    (ha : memTM2 (fun _ ↦ c) a) (hf : memTMC f F) :
    memTMC (fun u ↦ (c : ℂ) * f u) ⟨tmMul a F.re, tmMul a F.im⟩ :=
  ⟨by simpa only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
      using memTM2_mul' ha hf.1,
   by simpa only [Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, zero_mul, add_zero]
      using memTM2_mul' ha hf.2⟩

private lemma memTMC_real_add {c : ℝ} {a : TM2} {f : ℝ → ℂ} {F : TMC}
    (ha : memTM2 (fun _ ↦ c) a) (hf : memTMC f F) :
    memTMC (fun u ↦ (c : ℂ) + f u) ⟨tmAdd a F.re, F.im⟩ :=
  ⟨by simpa using memTM2_add' ha hf.1, by simpa using hf.2⟩

private lemma memTMC_real_sub {c : ℝ} {a : TM2} {f : ℝ → ℂ} {F : TMC}
    (ha : memTM2 (fun _ ↦ c) a) (hf : memTMC f F) :
    memTMC (fun u ↦ (c : ℂ) - f u) ⟨tmSub a F.re, tmNeg F.im⟩ :=
  ⟨by simpa using memTM2_sub' ha hf.1, by simpa using memTM2_neg' hf.2⟩

/-- Soundness of `weightedQ1Block1OK`: certifies `Admissible1 (2 * jQ)` and
`detCost1 (2 * jQ) ≤ mQ` on the entire circle `Metric.sphere (0 : ℂ) rhoQ`. -/
theorem sphere_of_weightedQ1Block1OK {ctQ stQ seQ : ℚ} {pl ql : List ℚ} {rhoQ jQ mQ : ℚ}
    {k : ℕ} {steps : List ℕ} (hrho : 0 < (rhoQ : ℝ)) (hj0 : 0 < (jQ : ℝ)) (hj1 : (jQ : ℝ) < 1)
    (hok : weightedQ1Block1OK ctQ stQ seQ pl ql rhoQ jQ mQ k steps = true) :
    ∀ t ∈ Metric.sphere (0 : ℂ) (rhoQ : ℝ),
      let z := projScal1 (ctQ : ℝ) (stQ : ℝ)
        (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
          (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql) t)
      Admissible1 (2 * (jQ : ℝ)) z ∧ detCost1 (2 * (jQ : ℝ)) ‖z‖ ≤ (mQ : ℝ) := by
  unfold weightedQ1Block1OK at hok
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨hk, hsum⟩, hpart⟩ := hok
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  have hMpos : 0 < sumNatList steps := by
    rw [hsum, nat_pow_eq']; positivity
  have hne : steps ≠ [] := by rintro rfl; simp [sumNatList] at hMpos
  have hunit_mul : 2 * M * unit = D64N := by simpa [M, unit, nat_pow_eq'] using unit_mul_pow2' hk
  have hunit_pos : 0 < unit := by
    by_contra h0; push Not at h0
    have hu0 : unit = 0 := by omega
    rw [hu0, mul_zero] at hunit_mul; norm_num [D64N] at hunit_mul
  let PSym : Sym2C → Prop := fun R ↦
    Admissible1 (2 * (jQ : ℝ)) (projScal1 (ctQ : ℝ) (stQ : ℝ) R) ∧
      detCost1 (2 * (jQ : ℝ)) ‖projScal1 (ctQ : ℝ) (stQ : ℝ) R‖ ≤ (mQ : ℝ)
  refine sphere_RtGen_of_Q1 hrho (ofListQ pl) (ofListQ ql) (Φ := PSym)
    (fun R ⟨ha, hd⟩ ↦ by
      dsimp only [PSym]; rw [projScal1_neg, norm_neg]; exact ⟨admissible1_neg ha, hd⟩)
    (fun R ⟨ha, hd⟩ ↦ by
      dsimp only [PSym]; rw [projScal1_conj, Complex.norm_conj]; exact ⟨admissible1_conj ha, hd⟩)
    fun s hs ↦ ?_
  have hs0 : ((0 : ℕ) * 2 * (unit : ℝ)) / (D64 : ℝ) ≤ s := by simpa using hs.1
  have hs1 : s ≤ (((0 + sumNatList steps : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) := by
    rw [zero_add, hsum]
    have hmulR : (M : ℝ) * 2 * (unit : ℝ) = (D64 : ℝ) := by
      rw [← D64N_eq_R', ← hunit_mul]; push_cast; ring
    rw [hmulR, div_self D64_pos'.ne']; exact hs.2
  refine checkPartBool_sound' unit _
    (fun s0 ↦ PSym (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (ofListQ pl) (ofListQ ql) (chartPt (rhoQ : ℝ) false s0)))
    (fun pos w hleaf s' h1 h2 ↦ ?_) steps 0 hne hpart s hs0 hs1
  obtain ⟨u, hu, hs'_eq⟩ := exists_u_of_leaf' hunit_pos h1 h2
  cases hc : circleTM (ofRatTM rhoQ) (Int.ofNat (Nat.mul (Nat.add (Nat.add pos pos) w) unit))
      (Int.ofNat (Nat.mul w unit)) with
  | none => rw [hc] at hleaf; simp at hleaf
  | some p =>
    obtain ⟨tT, onePs2T⟩ := p
    rw [hc] at hleaf
    simp only [weightedBlock1LeafOK, Bool.and_eq_true] at hleaf
    obtain ⟨⟨hp_ok, hm_ok⟩, hdet_ok⟩ := hleaf
    have hRt := memSCT_evalRSmoothed' (ctQ := ctQ) (stQ := stQ) (seQ := seQ)
      (pl := pl) (ql := ql) (memTMC_circleTM' hc)
    have hct := memTM2_ofRatTM' ctQ
    have hst := memTM2_ofRatTM' stQ
    have hj := memTM2_ofRatTM' jQ
    have hg : memTM2 (fun _ ↦ 1 - 2 * (jQ : ℝ)) (ofRatTM (1 - 2 * jQ)) := by
      simpa using memTM2_ofRatTM' (1 - 2 * jQ)
    have hu_tm : memTM2 (fun _ ↦ 1 - (jQ : ℝ)) (ofRatTM (1 - jQ)) := by
      simpa using memTM2_ofRatTM' (1 - jQ)
    have h2j : memTM2 (fun _ ↦ 2 * (jQ : ℝ)) (ofRatTM (2 * jQ)) := by
      simpa using memTM2_ofRatTM' (2 * jQ)
    have hm := memTM2_ofRatTM' mQ
    have hx := memTMC_real_lc hct hst hRt.1 hRt.2.1
    have hy := memTMC_real_lc hct hst hRt.2.1 hRt.2.2
    have hz := memTMC_real_lc hct hst hx hy
    have h2jz := memTMC_real_mul h2j hz
    have hzp := memTMC_real_add hg h2jz
    have hzm := memTMC_real_sub hg h2jz
    have hp_pos := pos_of_tmLo_pos' (memTM2_sub' memTM2_one' (memTM2_normSq' hzp)) hp_ok hu
    have hm_pos := pos_of_tmLo_pos' (memTM2_sub' memTM2_one' (memTM2_normSq' hzm)) hm_ok hu
    have hdet1 := memTM2_add' hu_tm (memTM2_mul' hj (memTM2_normSq' hz))
    have hlhs1 := memTM2_mul' hm (memTM2_mul' h2j hdet1)
    have hcost_pos := pos_of_tmLo_pos' (memTM2_sub' hlhs1 memTM2_one') hdet_ok hu
    dsimp only at hp_pos hm_pos hcost_pos
    rw [← hs'_eq] at hp_pos hm_pos hcost_pos
    let zVal := projScal1 (ctQ : ℝ) (stQ : ℝ)
      (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
        (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql)
        (chartPt (rhoQ : ℝ) false s'))
    change 0 < 1 - ‖((1 - 2 * (jQ : ℝ) : ℝ) : ℂ) + ((2 * (jQ : ℝ) : ℝ) : ℂ) * zVal‖ ^ 2 at hp_pos
    change 0 < 1 - ‖((1 - 2 * (jQ : ℝ) : ℝ) : ℂ) - ((2 * (jQ : ℝ) : ℝ) : ℂ) * zVal‖ ^ 2 at hm_pos
    change 0 < (mQ : ℝ) * (2 * (jQ : ℝ) * (1 - (jQ : ℝ) + (jQ : ℝ) * ‖zVal‖ ^ 2)) - 1 at hcost_pos
    refine ⟨⟨?_, ?_⟩, ?_⟩
    · nlinarith [norm_nonneg (((1 - 2 * (jQ : ℝ) : ℝ) : ℂ) + ((2 * (jQ : ℝ) : ℝ) : ℂ) * zVal)]
    · nlinarith [norm_nonneg (((1 - 2 * (jQ : ℝ) : ℝ) : ℂ) - ((2 * (jQ : ℝ) : ℝ) : ℂ) * zVal)]
    · unfold detCost1
      have hhalf : 2 * (jQ : ℝ) / 2 = (jQ : ℝ) := by ring
      rw [hhalf]
      have hden : 0 < 2 * (jQ : ℝ) * (1 - (jQ : ℝ) + (jQ : ℝ) * ‖zVal‖ ^ 2) := by
        have : 0 < 1 - (jQ : ℝ) := sub_pos.2 hj1
        positivity
      rw [div_le_iff₀ hden]
      linarith

/-- Soundness of `weightedQ1Block2OK`: certifies `Admissible21 (2 * jQ)` and
`detCost21 (2 * jQ) ≤ mQ` on the entire circle `Metric.sphere (0 : ℂ) rhoQ`. -/
theorem sphere_of_weightedQ1Block2OK {ctQ stQ seQ : ℚ} {pl ql : List ℚ} {rhoQ jQ mQ : ℚ}
    {k : ℕ} {steps : List ℕ} (hrho : 0 < (rhoQ : ℝ)) (hj0 : 0 < (jQ : ℝ)) (hj1 : (jQ : ℝ) < 1)
    (hm0 : 0 ≤ (mQ : ℝ))
    (hok : weightedQ1Block2OK ctQ stQ seQ pl ql rhoQ jQ mQ k steps = true) :
    ∀ t ∈ Metric.sphere (0 : ℂ) (rhoQ : ℝ),
      let xy := projVec21 (ctQ : ℝ) (stQ : ℝ)
        (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
          (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql) t)
      Admissible21 (2 * (jQ : ℝ)) xy ∧ detCost21 (2 * (jQ : ℝ)) xy ≤ (mQ : ℝ) := by
  unfold weightedQ1Block2OK at hok
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨hk, hsum⟩, hpart⟩ := hok
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  have hMpos : 0 < sumNatList steps := by
    rw [hsum, nat_pow_eq']; positivity
  have hne : steps ≠ [] := by rintro rfl; simp [sumNatList] at hMpos
  have hunit_mul : 2 * M * unit = D64N := by simpa [M, unit, nat_pow_eq'] using unit_mul_pow2' hk
  have hunit_pos : 0 < unit := by
    by_contra h0; push Not at h0
    have hu0 : unit = 0 := by omega
    rw [hu0, mul_zero] at hunit_mul; norm_num [D64N] at hunit_mul
  let PSym : Sym2C → Prop := fun R ↦
    Admissible21 (2 * (jQ : ℝ)) (projVec21 (ctQ : ℝ) (stQ : ℝ) R) ∧
      detCost21 (2 * (jQ : ℝ)) (projVec21 (ctQ : ℝ) (stQ : ℝ) R) ≤ (mQ : ℝ)
  refine sphere_RtGen_of_Q1 hrho (ofListQ pl) (ofListQ ql) (Φ := PSym)
    (fun R ⟨ha, hd⟩ ↦ by
      dsimp only [PSym]; rw [projVec21_neg]
      exact ⟨admissible21_neg ha, (detCost21_neg _ _).trans_le hd⟩)
    (fun R ⟨ha, hd⟩ ↦ by
      dsimp only [PSym]; rw [projVec21_conj]
      exact ⟨admissible21_conj ha, (detCost21_conj _ _).trans_le hd⟩)
    fun s hs ↦ ?_
  have hs0 : ((0 : ℕ) * 2 * (unit : ℝ)) / (D64 : ℝ) ≤ s := by simpa using hs.1
  have hs1 : s ≤ (((0 + sumNatList steps : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) := by
    rw [zero_add, hsum]
    have hmulR : (M : ℝ) * 2 * (unit : ℝ) = (D64 : ℝ) := by
      rw [← D64N_eq_R', ← hunit_mul]; push_cast; ring
    rw [hmulR, div_self D64_pos'.ne']; exact hs.2
  refine checkPartBool_sound' unit _
    (fun s0 ↦ PSym (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (ofListQ pl) (ofListQ ql) (chartPt (rhoQ : ℝ) false s0)))
    (fun pos w hleaf s' h1 h2 ↦ ?_) steps 0 hne hpart s hs0 hs1
  obtain ⟨u, hu, hs'_eq⟩ := exists_u_of_leaf' hunit_pos h1 h2
  cases hc : circleTM (ofRatTM rhoQ) (Int.ofNat (Nat.mul (Nat.add (Nat.add pos pos) w) unit))
      (Int.ofNat (Nat.mul w unit)) with
  | none => rw [hc] at hleaf; simp at hleaf
  | some p =>
    obtain ⟨tT, onePs2T⟩ := p
    rw [hc] at hleaf
    simp only [weightedBlock2LeafOK, Bool.and_eq_true] at hleaf
    obtain ⟨⟨⟨hA_ok, hAB_ok⟩, hdet3_ok⟩, hcost_ok⟩ := hleaf
    have hRt := memSCT_evalRSmoothed' (ctQ := ctQ) (stQ := stQ) (seQ := seQ)
      (pl := pl) (ql := ql) (memTMC_circleTM' hc)
    have hct := memTM2_ofRatTM' ctQ
    have hst := memTM2_ofRatTM' stQ
    have hj := memTM2_ofRatTM' jQ
    have hg : memTM2 (fun _ ↦ 1 - 2 * (jQ : ℝ)) (ofRatTM (1 - 2 * jQ)) := by
      simpa using memTM2_ofRatTM' (1 - 2 * jQ)
    have hu_tm : memTM2 (fun _ ↦ 1 - (jQ : ℝ)) (ofRatTM (1 - jQ)) := by
      simpa using memTM2_ofRatTM' (1 - jQ)
    have h2j : memTM2 (fun _ ↦ 2 * (jQ : ℝ)) (ofRatTM (2 * jQ)) := by
      simpa using memTM2_ofRatTM' (2 * jQ)
    have hm := memTM2_ofRatTM' mQ
    have hx := memTMC_real_lc hct hst hRt.1 hRt.2.1
    have hy := memTMC_real_lc hct hst hRt.2.1 hRt.2.2
    have hp := memTMC_real_mul h2j hx
    have hq := memTMC_real_mul h2j hy
    have hg2 := memTM2_mul' hg hg
    have hnp := memTM2_normSq' hp
    have hnq := memTM2_normSq' hq
    have hA := memTM2_sub' (memTM2_sub' (memTM2_sub' memTM2_one' hg2) hnp) hnq
    have hBm := memTM2_sub' (memTM2_sub' memTM2_one' hg2) hnp
    have hCm := memTM2_sub' (memTM2_sub' memTM2_one' hg2) hnq
    have hX := memTM2_double' (memTM2_mul' hg hp.1)
    have hY := memTM2_double' (memTM2_mul' hg hq.1)
    have hZre := memTM2_neg' (memTM2_add' (memTM2_mul' hp.1 hq.1) (memTM2_mul' hp.2 hq.2))
    have hZim := memTM2_sub' (memTM2_mul' hp.2 hq.1) (memTM2_mul' hp.1 hq.2)
    have hnZ := memTM2_add' (memTM2_mul' hZre hZre) (memTM2_mul' hZim hZim)
    have hdet3 := memTM2_add'
      (memTM2_sub'
        (memTM2_sub'
          (memTM2_sub' (memTM2_mul' (memTM2_mul' hA hBm) hCm) (memTM2_mul' hA hnZ))
          (memTM2_mul' hBm (memTM2_mul' hY hY)))
        (memTM2_mul' hCm (memTM2_mul' hX hX)))
      (memTM2_double' (memTM2_mul' (memTM2_mul' hX hY) hZre))
    have hA_pos := pos_of_tmLo_pos' hA hA_ok hu
    have hAB_pos := pos_of_tmLo_pos' (memTM2_sub' (memTM2_mul' hA hBm) (memTM2_mul' hX hX))
      hAB_ok hu
    have hd3_pos := pos_of_tmLo_pos' hdet3 hdet3_ok hu
    have hg21 := memTM2_add' hu_tm
      (memTM2_mul' hj (memTM2_add' (memTM2_normSq' hx) (memTM2_normSq' hy)))
    have hdetG := memTM2_mul' hu_tm (memTM2_mul' hg21 hg21)
    have hlhs2 := memTM2_mul' (memTM2_mul' hm hm)
      (memTM2_mul' (memTM2_mul' h2j (memTM2_mul' h2j h2j)) hdetG)
    have hcost_pos := pos_of_tmLo_pos' (memTM2_sub' hlhs2 memTM2_one') hcost_ok hu
    dsimp only at hA_pos hAB_pos hd3_pos hcost_pos
    rw [← hs'_eq] at hA_pos hAB_pos hd3_pos hcost_pos
    dsimp only [PSym, projVec21]
    generalize
      ((ctQ : ℝ) : ℂ) *
          (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
            (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql)
            (chartPt (rhoQ : ℝ) false s')).a +
        ((stQ : ℝ) : ℂ) *
          (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
            (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql)
            (chartPt (rhoQ : ℝ) false s')).b = x0 at hA_pos hAB_pos hd3_pos hcost_pos ⊢
    generalize
      ((ctQ : ℝ) : ℂ) *
          (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
            (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql)
            (chartPt (rhoQ : ℝ) false s')).b +
        ((stQ : ℝ) : ℂ) *
          (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
            (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql)
            (chartPt (rhoQ : ℝ) false s')).c = y0 at hA_pos hAB_pos hd3_pos hcost_pos ⊢
    let pVal : ℂ := ((2 * (jQ : ℝ) : ℝ) : ℂ) * x0
    let qVal : ℂ := ((2 * (jQ : ℝ) : ℝ) : ℂ) * y0
    let zcVal : ℂ := -(conj pVal * qVal)
    have hzc_re : zcVal.re = -(pVal.re * qVal.re + pVal.im * qVal.im) := by
      simp [zcVal, Complex.mul_re]
    have hzc_norm : ‖zcVal‖ ^ 2 =
        (-(pVal.re * qVal.re + pVal.im * qVal.im)) ^ 2 +
          (pVal.im * qVal.re - pVal.re * qVal.im) ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
      simp only [zcVal, Complex.neg_re, Complex.neg_im, Complex.mul_re, Complex.mul_im,
        Complex.conj_re, Complex.conj_im]
      ring
    refine ⟨?_, ?_⟩
    · unfold Admissible21
      dsimp only
      change 0 < 1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2 ∧
        (2 * (1 - 2 * (jQ : ℝ)) * pVal.re) ^ 2 <
          (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2) *
            (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2) ∧
        0 < (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2) *
              (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2) *
              (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖qVal‖ ^ 2) -
            (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2) * ‖zcVal‖ ^ 2 -
            (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖pVal‖ ^ 2) *
              (2 * (1 - 2 * (jQ : ℝ)) * qVal.re) ^ 2 -
            (1 - (1 - 2 * (jQ : ℝ)) ^ 2 - ‖qVal‖ ^ 2) *
              (2 * (1 - 2 * (jQ : ℝ)) * pVal.re) ^ 2 +
            2 * (2 * (1 - 2 * (jQ : ℝ)) * pVal.re) * (2 * (1 - 2 * (jQ : ℝ)) * qVal.re) *
              zcVal.re
      change 0 < 1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2 at hA_pos
      change 0 < (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2) *
          (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2) -
          (2 * ((1 - 2 * (jQ : ℝ)) * pVal.re)) * (2 * ((1 - 2 * (jQ : ℝ)) * pVal.re)) at hAB_pos
      change 0 < ((1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2) *
            (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2) *
            (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖qVal‖ ^ 2) -
          (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2 - ‖qVal‖ ^ 2) *
            ((-(pVal.re * qVal.re + pVal.im * qVal.im)) *
                (-(pVal.re * qVal.re + pVal.im * qVal.im)) +
              (pVal.im * qVal.re - pVal.re * qVal.im) *
                (pVal.im * qVal.re - pVal.re * qVal.im)) -
          (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖pVal‖ ^ 2) *
            ((2 * ((1 - 2 * (jQ : ℝ)) * qVal.re)) * (2 * ((1 - 2 * (jQ : ℝ)) * qVal.re))) -
          (1 - (1 - 2 * (jQ : ℝ)) * (1 - 2 * (jQ : ℝ)) - ‖qVal‖ ^ 2) *
            ((2 * ((1 - 2 * (jQ : ℝ)) * pVal.re)) * (2 * ((1 - 2 * (jQ : ℝ)) * pVal.re)))) +
          2 * ((2 * ((1 - 2 * (jQ : ℝ)) * pVal.re)) * (2 * ((1 - 2 * (jQ : ℝ)) * qVal.re)) *
            (-(pVal.re * qVal.re + pVal.im * qVal.im))) at hd3_pos
      refine ⟨by simpa only [sq] using hA_pos, ?_, ?_⟩
      · convert sub_pos.1 hAB_pos using 1 <;> ring
      · rw [hzc_norm, hzc_re]
        convert hd3_pos using 1; ring
    · unfold detCost21 detG21
      dsimp only
      have hhalf : 2 * (jQ : ℝ) / 2 = (jQ : ℝ) := by ring
      rw [hhalf]
      have hden_in : 0 < (2 * (jQ : ℝ)) ^ 3 *
          ((1 - (jQ : ℝ)) * (1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2)) ^ 2) := by
        have : 0 < 1 - (jQ : ℝ) := sub_pos.2 hj1
        have : 0 < 1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2) := by positivity
        positivity
      rw [div_le_iff₀ (Real.sqrt_pos.2 hden_in)]
      have hsq_gt : 1 < ((mQ : ℝ) * √((2 * (jQ : ℝ)) ^ 3 *
          ((1 - (jQ : ℝ)) * (1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2)) ^ 2))) ^ 2 := by
        rw [mul_pow, Real.sq_sqrt hden_in.le]
        have hcost_eq : ((mQ : ℝ) ^ 2) * ((2 * (jQ : ℝ)) ^ 3 *
            ((1 - (jQ : ℝ)) * (1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2)) ^ 2)) =
            ((mQ : ℝ) * (mQ : ℝ)) * ((2 * (jQ : ℝ)) * ((2 * (jQ : ℝ)) * (2 * (jQ : ℝ))) *
              ((1 - (jQ : ℝ)) * ((1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2)) *
                (1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2))))) := by ring
        rw [hcost_eq]
        linarith [hcost_pos]
      have hrhs_nn : 0 ≤ (mQ : ℝ) * √((2 * (jQ : ℝ)) ^ 3 *
          ((1 - (jQ : ℝ)) * (1 - (jQ : ℝ) + (jQ : ℝ) * (‖x0‖ ^ 2 + ‖y0‖ ^ 2)) ^ 2)) :=
        mul_nonneg hm0 (Real.sqrt_nonneg _)
      by_contra hlt
      push Not at hlt
      exact absurd hsq_gt (not_lt_of_ge ((sq_lt_one_iff₀ hrhs_nn).2 hlt).le)

private lemma contractive2TM_sound {fa fb fc : ℝ → ℂ} {aT bT cT : TMC}
    (ha : memTMC fa aT) (hb : memTMC fb bT) (hc : memTMC fc cT)
    (hok : contractive2TM aT bT cT = true) {u : ℝ} (hu : |u| ≤ 1) :
    Contractive2 ⟨fa u, fb u, fc u⟩ := by
  simp only [contractive2TM, Bool.and_eq_true] at hok
  obtain ⟨hx_ok, hxy_ok⟩ := hok
  have hna := memTM2_normSq' ha
  have hnb := memTM2_normSq' hb
  have hnc := memTM2_normSq' hc
  have hx0 := memTM2_sub' (memTM2_sub' memTM2_one' hna) hnb
  have hy0 := memTM2_sub' (memTM2_sub' memTM2_one' hnc) hnb
  have hw := memTMC_add' (memTMC_mul' (memTMC_conj' ha) hb) (memTMC_mul' (memTMC_conj' hb) hc)
  have hx_p := pos_of_tmLo_pos' hx0 hx_ok hu
  have hxy_p := pos_of_tmLo_pos' (memTM2_sub' (memTM2_mul' hx0 hy0) (memTM2_normSq' hw)) hxy_ok hu
  exact ⟨hx_p, sub_pos.1 hxy_p⟩

/-- Soundness of `weightedQ1Block3OK`: certifies `Admissible22 (2 * jQ)` and
`detCost22 (2 * jQ) ≤ mQ` on the entire circle `Metric.sphere (0 : ℂ) rhoQ`. -/
theorem sphere_of_weightedQ1Block3OK {ctQ stQ seQ : ℚ} {pl ql : List ℚ} {rhoQ jQ mQ : ℚ}
    {k : ℕ} {steps : List ℕ} (hrho : 0 < (rhoQ : ℝ)) (hj0 : 0 < (jQ : ℝ)) (hj1 : (jQ : ℝ) < 1)
    (hok : weightedQ1Block3OK ctQ stQ seQ pl ql rhoQ jQ mQ k steps = true) :
    ∀ t ∈ Metric.sphere (0 : ℂ) (rhoQ : ℝ),
      let R := RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
        (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (ofListQ pl) (ofListQ ql) t
      Admissible22 (2 * (jQ : ℝ)) R ∧ detCost22 (2 * (jQ : ℝ)) R ≤ (mQ : ℝ) := by
  unfold weightedQ1Block3OK at hok
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨hk, hsum⟩, hpart⟩ := hok
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  have hMpos : 0 < sumNatList steps := by
    rw [hsum, nat_pow_eq']; positivity
  have hne : steps ≠ [] := by rintro rfl; simp [sumNatList] at hMpos
  have hunit_mul : 2 * M * unit = D64N := by simpa [M, unit, nat_pow_eq'] using unit_mul_pow2' hk
  have hunit_pos : 0 < unit := by
    by_contra h0; push Not at h0
    have hu0 : unit = 0 := by omega
    rw [hu0, mul_zero] at hunit_mul; norm_num [D64N] at hunit_mul
  let PSym : Sym2C → Prop := fun R ↦
    Admissible22 (2 * (jQ : ℝ)) R ∧ detCost22 (2 * (jQ : ℝ)) R ≤ (mQ : ℝ)
  refine sphere_RtGen_of_Q1 hrho (ofListQ pl) (ofListQ ql) (Φ := PSym)
    (fun R ⟨ha, hd⟩ ↦ ⟨admissible22_neg ha, (detCost22_neg _ _).trans_le hd⟩)
    (fun R ⟨ha, hd⟩ ↦ ⟨admissible22_conj ha, (detCost22_conj _ _).trans_le hd⟩)
    fun s hs ↦ ?_
  have hs0 : ((0 : ℕ) * 2 * (unit : ℝ)) / (D64 : ℝ) ≤ s := by simpa using hs.1
  have hs1 : s ≤ (((0 + sumNatList steps : ℕ) : ℝ) * 2 * (unit : ℝ)) / (D64 : ℝ) := by
    rw [zero_add, hsum]
    have hmulR : (M : ℝ) * 2 * (unit : ℝ) = (D64 : ℝ) := by
      rw [← D64N_eq_R', ← hunit_mul]; push_cast; ring
    rw [hmulR, div_self D64_pos'.ne']; exact hs.2
  refine checkPartBool_sound' unit _
    (fun s0 ↦ PSym (RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (ofListQ pl) (ofListQ ql) (chartPt (rhoQ : ℝ) false s0)))
    (fun pos w hleaf s' h1 h2 ↦ ?_) steps 0 hne hpart s hs0 hs1
  obtain ⟨u, hu, hs'_eq⟩ := exists_u_of_leaf' hunit_pos h1 h2
  cases hc : circleTM (ofRatTM rhoQ) (Int.ofNat (Nat.mul (Nat.add (Nat.add pos pos) w) unit))
      (Int.ofNat (Nat.mul w unit)) with
  | none => rw [hc] at hleaf; simp at hleaf
  | some p =>
    obtain ⟨tT, onePs2T⟩ := p
    rw [hc] at hleaf
    simp only [weightedBlock3LeafOK, Bool.and_eq_true] at hleaf
    obtain ⟨⟨hsp_ok, hsm_ok⟩, hcost_ok⟩ := hleaf
    have hRt := memSCT_evalRSmoothed' (ctQ := ctQ) (stQ := stQ) (seQ := seQ)
      (pl := pl) (ql := ql) (memTMC_circleTM' hc)
    have hj := memTM2_ofRatTM' jQ
    have hg : memTM2 (fun _ ↦ 1 - 2 * (jQ : ℝ)) (ofRatTM (1 - 2 * jQ)) := by
      simpa using memTM2_ofRatTM' (1 - 2 * jQ)
    have hu_tm : memTM2 (fun _ ↦ 1 - (jQ : ℝ)) (ofRatTM (1 - jQ)) := by
      simpa using memTM2_ofRatTM' (1 - jQ)
    have h2j : memTM2 (fun _ ↦ 2 * (jQ : ℝ)) (ofRatTM (2 * jQ)) := by
      simpa using memTM2_ofRatTM' (2 * jQ)
    have hm := memTM2_ofRatTM' mQ
    have hma := memTMC_real_mul h2j hRt.1
    have hmb := memTMC_real_mul h2j hRt.2.1
    have hmc := memTMC_real_mul h2j hRt.2.2
    have hsp_a := memTMC_real_add hg hma
    have hsp_c := memTMC_real_add hg hmc
    have hsm_a := memTMC_real_sub hg hma
    have hsm_c := memTMC_real_sub hg hmc
    have hcp := contractive2TM_sound hsp_a hmb hsp_c hsp_ok hu
    have hcm := contractive2TM_sound hsm_a (memTMC_neg' hmb) hsm_c hsm_ok hu
    have hdetR := memTMC_sub' (memTMC_mul' hRt.1 hRt.2.2) (memTMC_mul' hRt.2.1 hRt.2.1)
    have htrR2 := memTM2_add' (memTM2_add' (memTM2_normSq' hRt.1)
      (memTM2_double' (memTM2_normSq' hRt.2.1))) (memTM2_normSq' hRt.2.2)
    have hdetG := memTM2_add'
      (memTM2_add' (memTM2_mul' hu_tm hu_tm) (memTM2_mul' (memTM2_mul' hu_tm hj) htrR2))
      (memTM2_mul' (memTM2_mul' hj hj) (memTM2_normSq' hdetR))
    have hlhs3 := memTM2_mul' hm (memTM2_mul' (memTM2_mul' h2j h2j) hdetG)
    have hcost_pos := pos_of_tmLo_pos' (memTM2_sub' hlhs3 memTM2_one') hcost_ok hu
    dsimp only at hcp hcm hcost_pos
    rw [← hs'_eq] at hcp hcm hcost_pos
    let RVal := RtGen (m00Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (m01Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ)) (m11Sym (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ))
      (ofListQ pl) (ofListQ ql) (chartPt (rhoQ : ℝ) false s')
    refine ⟨⟨hcp, hcm⟩, ?_⟩
    unfold detCost22 detG22
    have hhalf : 2 * (jQ : ℝ) / 2 = (jQ : ℝ) := by ring
    rw [hhalf]
    have hden : 0 < (2 * (jQ : ℝ)) ^ 2 *
        ((1 - (jQ : ℝ)) ^ 2 +
          (1 - (jQ : ℝ)) * (jQ : ℝ) * (‖RVal.a‖ ^ 2 + 2 * ‖RVal.b‖ ^ 2 + ‖RVal.c‖ ^ 2) +
          (jQ : ℝ) ^ 2 * ‖RVal.a * RVal.c - RVal.b ^ 2‖ ^ 2) := by
      have : 0 < 1 - (jQ : ℝ) := sub_pos.2 hj1
      have : 0 ≤ (1 - (jQ : ℝ)) * (jQ : ℝ) * (‖RVal.a‖ ^ 2 + 2 * ‖RVal.b‖ ^ 2 + ‖RVal.c‖ ^ 2) :=
        mul_nonneg (mul_nonneg (by linarith) hj0.le) (by positivity)
      positivity
    rw [div_le_iff₀ hden]
    have h1 : 1 < (mQ : ℝ) * ((2 * (jQ : ℝ)) * (2 * (jQ : ℝ)) *
        ((1 - (jQ : ℝ)) * (1 - (jQ : ℝ)) +
          (1 - (jQ : ℝ)) * (jQ : ℝ) * (‖RVal.a‖ ^ 2 + 2 * ‖RVal.b‖ ^ 2 + ‖RVal.c‖ ^ 2) +
          (jQ : ℝ) * (jQ : ℝ) * ‖RVal.a * RVal.c - RVal.b * RVal.b‖ ^ 2)) := by
      linarith [hcost_pos]
    simpa only [sq] using h1.le

/-! ### 2. `L²`-weighted holomorphy of `Hhol1`, `Hhol21`, `HholPair`, and `wick1Pair` -/

/-- Any continuous homogeneous degree-2 function `Q : EuclideanSpace ℝ (Fin d) → ℝ` (`d > 0`) that
is strictly positive away from `0` satisfies `l * ‖v‖² ≤ Q v` for some `l > 0`. -/
private lemma exists_pos_lower_of_homog2 {d : ℕ} (hd : 0 < d)
    {Q : EuclideanSpace ℝ (Fin d) → ℝ} (hQc : Continuous Q)
    (hhom : ∀ (r : ℝ) (v : EuclideanSpace ℝ (Fin d)), Q (r • v) = r ^ 2 * Q v)
    (hpos : ∀ v : EuclideanSpace ℝ (Fin d), v ≠ 0 → 0 < Q v) :
    ∃ l > 0, ∀ v : EuclideanSpace ℝ (Fin d), l * ‖v‖ ^ 2 ≤ Q v := by
  let e0 : EuclideanSpace ℝ (Fin d) := EuclideanSpace.single ⟨0, hd⟩ 1
  have he0_sph : e0 ∈ Metric.sphere (0 : EuclideanSpace ℝ (Fin d)) 1 := by
    rw [Metric.mem_sphere, dist_zero_right]
    simp [e0]
  obtain ⟨v0, hv0_sph, hv0_min⟩ :=
    (isCompact_sphere (0 : EuclideanSpace ℝ (Fin d)) 1).exists_isMinOn
      ⟨e0, he0_sph⟩ hQc.continuousOn
  have hv0_norm : ‖v0‖ = 1 := by simpa [Metric.mem_sphere, dist_zero_right] using hv0_sph
  have hv0_ne : v0 ≠ 0 := by intro h0; rw [h0, norm_zero] at hv0_norm; norm_num at hv0_norm
  refine ⟨Q v0, hpos v0 hv0_ne, fun v ↦ ?_⟩
  by_cases hv : v = 0
  · subst hv
    have hQ0 : Q 0 = 0 := by simpa using hhom 0 e0
    simp [hQ0]
  · have hn : 0 < ‖v‖ := norm_pos_iff.2 hv
    let u : EuclideanSpace ℝ (Fin d) := ‖v‖⁻¹ • v
    have hu_sph : u ∈ Metric.sphere (0 : EuclideanSpace ℝ (Fin d)) 1 := by
      rw [Metric.mem_sphere, dist_zero_right, norm_smul, Real.norm_of_nonneg (inv_nonneg.2 hn.le),
        inv_mul_cancel₀ hn.ne']
    have hle : Q v0 ≤ Q u := hv0_min hu_sph
    have hv_eq : v = ‖v‖ • u := by
      dsimp only [u]; rw [smul_smul, mul_inv_cancel₀ hn.ne', one_smul]
    calc Q v0 * ‖v‖ ^ 2
        = ‖v‖ ^ 2 * Q v0 := mul_comm _ _
      _ ≤ ‖v‖ ^ 2 * Q u := mul_le_mul_of_nonneg_left hle (sq_nonneg _)
      _ = Q v := by conv_rhs => rw [hv_eq, hhom]

/-- Shared `withDensity` holomorphy wrapper around `SchurHardy.differentiableOn_integral_exp` for
`L² × L²` weights `c₀(q) = conj (f₁ q.1) * f₂ q.2` on Euclidean products `Ω₁ × Ω₂`. -/
private lemma differentiableOn_L2_prod_exp
    {Ω₁ Ω₂ : Type*} [MeasurableSpace Ω₁] [MeasurableSpace Ω₂]
    {μ₁ : Measure Ω₁} {μ₂ : Measure Ω₂} [SFinite μ₁] [SFinite μ₂]
    {n : ℕ} {U : Set ℂ} (hU : IsOpen U)
    {α : Fin n → ℂ → ℂ} (hα : ∀ k, DifferentiableOn ℂ (α k) U)
    {g : ℂ → ℂ} (hg : DifferentiableOn ℂ g U)
    {m : Fin n → Ω₁ × Ω₂ → ℝ} (hm : ∀ k, Measurable (m k))
    {N₁ : Ω₁ → ℝ} {N₂ : Ω₂ → ℝ}
    (hN₁ : Measurable N₁) (hN₂ : Measurable N₂)
    (hN₁0 : ∀ x, 0 ≤ N₁ x) (hN₂0 : ∀ y, 0 ≤ N₂ y)
    (hmN : ∀ k q, |m k q| ≤ N₁ q.1 + N₂ q.2)
    (hpos : ∀ t ∈ U, ∃ l > 0, ∀ q, (∑ k, α k t * (m k q : ℂ)).re ≤ -(l * (N₁ q.1 + N₂ q.2)))
    (hgauss₁ : ∀ l > 0, Integrable (fun x ↦ Real.exp (-(l * N₁ x))) μ₁)
    (hgauss₂ : ∀ l > 0, Integrable (fun y ↦ Real.exp (-(l * N₂ y))) μ₂)
    {f₁ : Ω₁ → ℂ} {f₂ : Ω₂ → ℂ}
    (hf₁m : Measurable f₁) (hf₂m : Measurable f₂)
    (hf₁i : Integrable (fun x ↦ ‖f₁ x‖ ^ 2) μ₁)
    (hf₂i : Integrable (fun y ↦ ‖f₂ y‖ ^ 2) μ₂) :
    DifferentiableOn ℂ
      (fun t ↦ ∫ q : Ω₁ × Ω₂,
        (conj (f₁ q.1) * f₂ q.2) * (g t * cexp (∑ k, α k t * (m k q : ℂ))) ∂(μ₁.prod μ₂)) U := by
  let c0 : Ω₁ × Ω₂ → ℂ := fun q ↦ conj (f₁ q.1) * f₂ q.2
  have hc0m : Measurable c0 :=
    (Complex.continuous_conj.measurable.comp (hf₁m.comp measurable_fst)).mul
      (hf₂m.comp measurable_snd)
  let μw : Measure (Ω₁ × Ω₂) := (μ₁.prod μ₂).withDensity (fun q ↦ ENNReal.ofReal ‖c0 q‖)
  let c : Ω₁ × Ω₂ → ℂ := fun q ↦ if c0 q = 0 then 0 else c0 q / ((‖c0 q‖ : ℝ) : ℂ)
  have hcm : Measurable c :=
    Measurable.ite (hc0m (measurableSet_singleton 0)) measurable_const
      (hc0m.div (Complex.measurable_ofReal.comp hc0m.norm))
  have hcb : ∀ q, ‖c q‖ ≤ 1 := fun q ↦ by
    dsimp only [c]
    split_ifs with h0
    · simp
    · rw [norm_div, Complex.norm_of_nonneg (norm_nonneg _), div_self (norm_ne_zero_iff.2 h0)]
  let N : Ω₁ × Ω₂ → ℝ := fun q ↦ N₁ q.1 + N₂ q.2
  have hNm : Measurable N := (hN₁.comp measurable_fst).add (hN₂.comp measurable_snd)
  have hN0 : ∀ q, 0 ≤ N q := fun q ↦ add_nonneg (hN₁0 q.1) (hN₂0 q.2)
  have hint_exp : ∀ l > 0, Integrable (fun q ↦ Real.exp (-(l * N q))) μw := by
    intro l hl
    have hm_wd : Measurable fun q : Ω₁ × Ω₂ ↦ ENNReal.ofReal ‖c0 q‖ := hc0m.norm.ennreal_ofReal
    have hlt_wd : ∀ᵐ q ∂(μ₁.prod μ₂), ENNReal.ofReal ‖c0 q‖ < ⊤ :=
      Filter.Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
    rw [integrable_withDensity_iff_integrable_smul' hm_wd hlt_wd]
    have hdom1 : Integrable (fun q : Ω₁ × Ω₂ ↦ ‖f₁ q.1‖ ^ 2 * Real.exp (-(l * N₂ q.2)))
        (μ₁.prod μ₂) := hf₁i.mul_prod (hgauss₂ l hl)
    have hdom2 : Integrable (fun q : Ω₁ × Ω₂ ↦ Real.exp (-(l * N₁ q.1)) * ‖f₂ q.2‖ ^ 2)
        (μ₁.prod μ₂) := (hgauss₁ l hl).mul_prod hf₂i
    have hsm_meas : Measurable fun q : Ω₁ × Ω₂ ↦
        (ENNReal.ofReal ‖c0 q‖).toReal • Real.exp (-(l * N q)) :=
      hm_wd.ennreal_toReal.smul (Real.continuous_exp.measurable.comp (hNm.const_mul l).neg)
    refine ((hdom1.add hdom2).div_const 2).mono' hsm_meas.aestronglyMeasurable
      (Filter.Eventually.of_forall fun q ↦ ?_)
    dsimp only [Function.comp_apply, Pi.add_apply, c0, N]
    rw [ENNReal.toReal_ofReal (norm_nonneg _), smul_eq_mul,
      Real.norm_of_nonneg (mul_nonneg (norm_nonneg _) (Real.exp_pos _).le),
      norm_mul, Complex.norm_conj,
      show -(l * (N₁ q.1 + N₂ q.2)) = -(l * N₁ q.1) + -(l * N₂ q.2) by ring, Real.exp_add]
    have he1 : Real.exp (-(l * N₁ q.1)) ≤ 1 :=
      Real.exp_le_one_iff.2 (by nlinarith [hN₁0 q.1])
    have he2 : Real.exp (-(l * N₂ q.2)) ≤ 1 :=
      Real.exp_le_one_iff.2 (by nlinarith [hN₂0 q.2])
    set a1 := ‖f₁ q.1‖
    set a2 := ‖f₂ q.2‖
    set e1 := Real.exp (-(l * N₁ q.1))
    set e2 := Real.exp (-(l * N₂ q.2))
    have he1_0 : 0 ≤ e1 := (Real.exp_pos _).le
    have he2_0 : 0 ≤ e2 := (Real.exp_pos _).le
    have hprod : 2 * (a1 * a2) * (e1 * e2) ≤ (a1 ^ 2 + a2 ^ 2) * (e1 * e2) :=
      mul_le_mul_of_nonneg_right (by nlinarith [sq_nonneg (a1 - a2)]) (mul_nonneg he1_0 he2_0)
    have hp1 : a1 ^ 2 * (e1 * e2) ≤ a1 ^ 2 * e2 := by
      have : e1 * e2 ≤ 1 * e2 := mul_le_mul_of_nonneg_right he1 he2_0
      nlinarith [sq_nonneg a1]
    have hp2 : a2 ^ 2 * (e1 * e2) ≤ e1 * a2 ^ 2 := by
      have : e1 * e2 ≤ e1 * 1 := mul_le_mul_of_nonneg_left he2 he1_0
      nlinarith [sq_nonneg a2]
    linarith
  have hint_Nexp : ∀ l > 0, Integrable (fun q ↦ N q * Real.exp (-(l * N q))) μw := by
    intro l hl
    have hl2 : 0 < l / 2 := half_pos hl
    have hNexp_m : Measurable fun q : Ω₁ × Ω₂ ↦ N q * Real.exp (-(l * N q)) :=
      hNm.mul (Real.continuous_exp.measurable.comp (hNm.const_mul l).neg)
    refine ((hint_exp (l / 2) hl2).const_mul (2 / l)).mono' hNexp_m.aestronglyMeasurable
      (Filter.Eventually.of_forall fun q ↦ ?_)
    have hNq := hN0 q
    rw [Real.norm_of_nonneg (mul_nonneg hNq (Real.exp_pos _).le)]
    have hexp_le : (l / 2) * N q * Real.exp (-((l / 2) * N q)) ≤ 1 := by
      have h1 : (l / 2) * N q ≤ Real.exp ((l / 2) * N q) :=
        (add_one_le_exp ((l / 2) * N q)).trans' (by linarith)
      have h2 := mul_le_mul_of_nonneg_right h1 (Real.exp_pos (-((l / 2) * N q))).le
      rwa [← Real.exp_add, add_neg_cancel, Real.exp_zero] at h2
    have hsplit : N q * Real.exp (-(l * N q)) =
        (2 / l) * ((l / 2) * N q * Real.exp (-((l / 2) * N q))) *
          Real.exp (-((l / 2) * N q)) := by
      have : -(l * N q) = -((l / 2) * N q) + -((l / 2) * N q) := by ring
      rw [this, Real.exp_add]
      field_simp [hl.ne']
    rw [hsplit]
    have hpos2l : 0 ≤ 2 / l := by positivity
    have hpose : 0 ≤ Real.exp (-((l / 2) * N q)) := (Real.exp_pos _).le
    calc (2 / l) * ((l / 2) * N q * Real.exp (-((l / 2) * N q))) * Real.exp (-((l / 2) * N q))
        ≤ (2 / l) * 1 * Real.exp (-((l / 2) * N q)) :=
          mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hexp_le hpos2l) hpose
      _ = (2 / l) * Real.exp (-((l / 2) * N q)) := by ring
  have hdiff := Grothe.Upper.differentiableOn_integral_exp (μ := μw) hU hα hg hm
    hcm.aestronglyMeasurable hcb hN0 hmN hpos hint_exp hint_Nexp
  refine hdiff.congr fun t _ ↦ ?_
  have hm_wd : Measurable fun q : Ω₁ × Ω₂ ↦ ENNReal.ofReal ‖c0 q‖ := hc0m.norm.ennreal_ofReal
  have hlt_wd : ∀ᵐ q ∂(μ₁.prod μ₂), ENNReal.ofReal ‖c0 q‖ < ⊤ :=
    Filter.Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
  dsimp only [μw]
  rw [integral_withDensity_eq_integral_toReal_smul hm_wd hlt_wd]
  refine integral_congr_ae (Filter.Eventually.of_forall fun q ↦ ?_)
  have hc_mul : ((‖c0 q‖ : ℝ) : ℂ) * c q = c0 q := by
    dsimp only [c]
    split_ifs with h0
    · simp [h0]
    · have hn : ((‖c0 q‖ : ℝ) : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.2 h0
      exact mul_div_cancel₀ _ hn
  dsimp only
  rw [ENNReal.toReal_ofReal (norm_nonneg _), Complex.real_smul,
    ← mul_assoc ((‖c0 q‖ : ℝ) : ℂ) (c q), hc_mul]

private lemma abs_mul_le_add_sq (u v : ℝ) : |u * v| ≤ u ^ 2 + v ^ 2 :=
  abs_le.2 ⟨by nlinarith [sq_nonneg (u + v), sq_nonneg u, sq_nonneg v],
    by nlinarith [sq_nonneg (u - v), sq_nonneg u, sq_nonneg v]⟩

private lemma abs_mul_le_half_add_sq (u v : ℝ) : |u * v| ≤ (u ^ 2 + v ^ 2) / 2 :=
  abs_le.2 ⟨by nlinarith [sq_nonneg (u + v)], by nlinarith [sq_nonneg (u - v)]⟩

private lemma integrable_exp_neg_sum_sq_pair {l : ℝ} (hl : 0 < l) :
    Integrable (fun p : ℝ × ℝ ↦ Real.exp (-(l * (p.1 ^ 2 + p.2 ^ 2)))) := by
  have h1 : Integrable (fun x : ℝ ↦ Real.exp (-l * x ^ 2)) :=
    integrable_exp_neg_mul_sq hl
  rw [Measure.volume_eq_prod]
  refine (h1.mul_prod h1).congr (Filter.Eventually.of_forall fun p ↦ ?_)
  dsimp only
  rw [← Real.exp_add]
  congr 1; ring

private lemma integrable_exp_neg_sum_sq_V4 {l : ℝ} (hl : 0 < l) :
    Integrable
      (fun X : V4 ↦ Real.exp (-(l * (X.1.1 ^ 2 + X.1.2 ^ 2 + X.2.1 ^ 2 + X.2.2 ^ 2)))) := by
  have hp := integrable_exp_neg_sum_sq_pair hl
  rw [Measure.volume_eq_prod]
  refine (hp.mul_prod hp).congr (Filter.Eventually.of_forall fun X ↦ ?_)
  dsimp only
  rw [← Real.exp_add]
  congr 1; ring

/-- `L²`-weighted holomorphy of `Hhol1 f g (a t)` on any open set `U` where `Admissible1 α (a t)`
holds (`f, g ∈ L²(muAlpha α)`). -/
theorem differentiableOn_Hhol1_weighted {α : ℝ} (hα : 0 < α) {U : Set ℂ} (hU : IsOpen U)
    {a : ℂ → ℂ} (ha : DifferentiableOn ℂ a U) (hadm : ∀ t ∈ U, Admissible1 α (a t))
    {f g : ℂ → ℂ} (hfm : Measurable f) (hgm : Measurable g)
    (hfi : Integrable (fun z ↦ ‖f z‖ ^ 2) (muAlpha α))
    (hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha α)) :
    DifferentiableOn ℂ (fun t ↦ Hhol1 f g (a t)) U := by
  let j := α / 2
  have hj : 0 < j := half_pos hα
  have hgw_sq : ∀ (h : ℂ → ℂ) (y : ℝ × ℝ),
      ‖gw1 j h y‖ ^ 2 = phi1 j y ^ 2 * ‖h (toC' y)‖ ^ 2 := fun h y ↦ by
    simp only [gw1, norm_mul, Complex.norm_of_nonneg (phi1_nonneg y)]; ring
  have hfi_p : Integrable (fun x : ℝ × ℝ ↦ ‖gw1 j f x‖ ^ 2) := by
    simp_rw [hgw_sq]; exact (integrable_muAlpha_iff (hfm.norm.pow_const 2)).1 hfi
  have hgi_p : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2) := by
    simp_rw [hgw_sq]; exact (integrable_muAlpha_iff (hgm.norm.pow_const 2)).1 hgi
  have hfwm : Measurable (gw1 j f) :=
    (hfm.comp measurable_toC').mul (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hgwm : Measurable (gw1 j g) :=
    (hgm.comp measurable_toC').mul (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have h1m_ne : ∀ t ∈ U, 1 - a t ^ 2 ≠ 0 := fun t ht ↦ (hadm t ht).one_sub_sq_ne_zero
  have h1m_diff : DifferentiableOn ℂ (fun t ↦ (1 - a t ^ 2)⁻¹) U :=
    (differentiableOn_const 1 |>.sub (ha.pow 2)).inv h1m_ne
  let αf : Fin 2 → ℂ → ℂ
    | 0 => fun t ↦ -(((1 - a t ^ 2)⁻¹ - (j : ℂ)) / 2)
    | 1 => fun t ↦ a t * (1 - a t ^ 2)⁻¹
  let mf : Fin 2 → (ℝ × ℝ) × (ℝ × ℝ) → ℝ
    | 0 => fun q ↦ q.1.1 ^ 2 + q.1.2 ^ 2 + q.2.1 ^ 2 + q.2.2 ^ 2
    | 1 => fun q ↦ q.1.1 * q.2.1 + q.1.2 * q.2.2
  have hα_diff : ∀ k, DifferentiableOn ℂ (αf k) U := by
    intro k; fin_cases k
    · exact ((h1m_diff.sub (differentiableOn_const _)).div_const 2).neg
    · exact ha.mul h1m_diff
  have hm_meas : ∀ k, Measurable (mf k) := by
    intro k; fin_cases k <;> (dsimp [mf]; fun_prop)
  have hmN : ∀ k (q : (ℝ × ℝ) × (ℝ × ℝ)),
      |mf k q| ≤ (q.1.1 ^ 2 + q.1.2 ^ 2) + (q.2.1 ^ 2 + q.2.2 ^ 2) := by
    intro k q
    fin_cases k
    · dsimp [mf]
      rw [abs_of_nonneg (by positivity)]
      linarith
    · dsimp [mf]
      rw [abs_le]
      constructor <;>
        nlinarith [sq_nonneg (q.1.1 - q.2.1), sq_nonneg (q.1.1 + q.2.1),
          sq_nonneg (q.1.2 - q.2.2), sq_nonneg (q.1.2 + q.2.2)]
  have hpos : ∀ t ∈ U, ∃ l > 0, ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
      (∑ k, αf k t * (mf k q : ℂ)).re ≤
        -(l * ((q.1.1 ^ 2 + q.1.2 ^ 2) + (q.2.1 ^ 2 + q.2.2 ^ 2))) := by
    intro t ht
    have hZ : 0 < Z1 (a t) j := (hadm t ht).Z1_pos hα
    have hT : 0 < T1 (a t) j := (hadm t ht).T1_pos hα
    have hCre_lt : |(C1 (a t)).re| < Z1 (a t) j := by
      have hZT : 0 < Z1 (a t) j * T1 (a t) j := mul_pos hZ hT
      have hid : Z1 (a t) j * T1 (a t) j = Z1 (a t) j ^ 2 - (C1 (a t)).re ^ 2 := by
        unfold T1 Kr1; field_simp [hZ.ne']
      rw [hid, ← sq_abs (C1 (a t)).re] at hZT
      nlinarith [abs_nonneg (C1 (a t)).re]
    refine ⟨(Z1 (a t) j - |(C1 (a t)).re|) / 2, by linarith, fun q ↦ ?_⟩
    rw [Fin.sum_univ_two]
    dsimp only [αf, mf]
    have hre0 : (-(((1 - a t ^ 2)⁻¹ - (j : ℂ)) / 2)).re = -(Z1 (a t) j / 2) := by
      unfold Z1 A1; simp [div_eq_inv_mul]
    have hre1 : (a t * (1 - a t ^ 2)⁻¹).re = (C1 (a t)).re := by
      unfold C1; simp [div_eq_mul_inv]
    simp only [Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      mul_zero, sub_zero, hre0, hre1]
    have hc1 : (C1 (a t)).re * (q.1.1 * q.2.1) ≤
        |(C1 (a t)).re| * ((q.1.1 ^ 2 + q.2.1 ^ 2) / 2) := by
      have hab : |q.1.1 * q.2.1| ≤ (q.1.1 ^ 2 + q.2.1 ^ 2) / 2 := by
        rw [abs_le]
        exact ⟨by nlinarith [sq_nonneg (q.1.1 + q.2.1)],
          by nlinarith [sq_nonneg (q.1.1 - q.2.1)]⟩
      calc (C1 (a t)).re * (q.1.1 * q.2.1)
          ≤ |(C1 (a t)).re * (q.1.1 * q.2.1)| := le_abs_self _
        _ = |(C1 (a t)).re| * |q.1.1 * q.2.1| := abs_mul _ _
        _ ≤ |(C1 (a t)).re| * ((q.1.1 ^ 2 + q.2.1 ^ 2) / 2) :=
            mul_le_mul_of_nonneg_left hab (abs_nonneg _)
    have hc2 : (C1 (a t)).re * (q.1.2 * q.2.2) ≤
        |(C1 (a t)).re| * ((q.1.2 ^ 2 + q.2.2 ^ 2) / 2) := by
      have hab : |q.1.2 * q.2.2| ≤ (q.1.2 ^ 2 + q.2.2 ^ 2) / 2 := by
        rw [abs_le]
        exact ⟨by nlinarith [sq_nonneg (q.1.2 + q.2.2)],
          by nlinarith [sq_nonneg (q.1.2 - q.2.2)]⟩
      calc (C1 (a t)).re * (q.1.2 * q.2.2)
          ≤ |(C1 (a t)).re * (q.1.2 * q.2.2)| := le_abs_self _
        _ = |(C1 (a t)).re| * |q.1.2 * q.2.2| := abs_mul _ _
        _ ≤ |(C1 (a t)).re| * ((q.1.2 ^ 2 + q.2.2 ^ 2) / 2) :=
            mul_le_mul_of_nonneg_left hab (abs_nonneg _)
    linarith
  let gf : ℂ → ℂ := fun t ↦ cst1 (a t) j
  have hgf_diff : DifferentiableOn ℂ gf U := by
    dsimp only [gf, cst1]
    exact ((differentiableOn_const _).mul h1m_diff).mul (differentiableOn_const _)
  have hmain := differentiableOn_L2_prod_exp (μ₁ := (volume : Measure (ℝ × ℝ)))
    (μ₂ := (volume : Measure (ℝ × ℝ))) hU hα_diff hgf_diff hm_meas
    (by fun_prop) (by fun_prop) (fun _ ↦ by positivity) (fun _ ↦ by positivity)
    hmN hpos (fun _ hl ↦ integrable_exp_neg_sum_sq_pair hl)
    (fun _ hl ↦ integrable_exp_neg_sum_sq_pair hl) hfwm hgwm hfi_p hgi_p
  refine hmain.congr fun t _ ↦ ?_
  rw [Hhol1_eq (a t) hj f g, ← Measure.volume_eq_prod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun q ↦ ?_)
  dsimp only
  simp only [L2, L1s, A1, C1, gf, αf, mf, Fin.sum_univ_two, ← Complex.exp_add]
  push_cast
  ring_nf

/-- `L²`-weighted holomorphy of `Hhol21 F g (a t)` on any open set `U` where `Admissible21 α (a t)`
holds (`0 < α < 2`, `F ∈ L²(muAlpha2 α α)`, `g ∈ L²(muAlpha α)`). -/
theorem differentiableOn_Hhol21_weighted {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {U : Set ℂ} (hU : IsOpen U) {a : ℂ → ℂ × ℂ}
    (ha1 : DifferentiableOn ℂ (fun t ↦ (a t).1) U)
    (ha2 : DifferentiableOn ℂ (fun t ↦ (a t).2) U)
    (hadm : ∀ t ∈ U, Admissible21 α (a t))
    {F : ℂ × ℂ → ℂ} {g : ℂ → ℂ} (hFm : Measurable F) (hgm : Measurable g)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α α))
    (hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha α)) :
    DifferentiableOn ℂ (fun t ↦ Hhol21 F g (a t)) U := by
  let j := α / 2
  have hj : 0 < j := half_pos hα0
  have hFi_gw := (integral_norm_gw_sq_eq hα0 hFm hFi).1
  have hgw1_sq : ∀ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 = phi1 j y ^ 2 * ‖g (toC' y)‖ ^ 2 := fun y ↦ by
    simp only [gw1, norm_mul, Complex.norm_of_nonneg (phi1_nonneg y)]; ring
  have hgi_p : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2) := by
    simp_rw [hgw1_sq]; exact (integrable_muAlpha_iff (hgm.norm.pow_const 2)).1 hgi
  have hgmF := measurable_gw j hFm
  have hgwm : Measurable (gw1 j g) :=
    (hgm.comp measurable_toC').mul (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hdet_ne : ∀ t ∈ U, detIm21 (a t) ≠ 0 :=
    fun t ht ↦ ((hadm t ht).regular_and_det hα0 hα2).1
  have hdet_diff : DifferentiableOn ℂ (fun t ↦ (detIm21 (a t))⁻¹) U :=
    (((differentiableOn_const 1).sub (ha1.pow 2)).sub (ha2.pow 2)).inv hdet_ne
  let αf : Fin 6 → ℂ → ℂ
    | 0 => fun t ↦ -((Bj21 (a t) j).a / 2)
    | 1 => fun t ↦ -(Bj21 (a t) j).b
    | 2 => fun t ↦ -((Bj21 (a t) j).c / 2)
    | 3 => fun t ↦ -((D21 (a t) - (j : ℂ)) / 2)
    | 4 => fun t ↦ (C21 (a t)).1
    | 5 => fun t ↦ (C21 (a t)).2
  let mf : Fin 6 → Pt6 → ℝ
    | 0 => fun q ↦ q.1.1.1 ^ 2 + q.1.2.1 ^ 2
    | 1 => fun q ↦ q.1.1.1 * q.1.1.2 + q.1.2.1 * q.1.2.2
    | 2 => fun q ↦ q.1.1.2 ^ 2 + q.1.2.2 ^ 2
    | 3 => fun q ↦ q.2.1 ^ 2 + q.2.2 ^ 2
    | 4 => fun q ↦ q.1.1.1 * q.2.1 + q.1.2.1 * q.2.2
    | 5 => fun q ↦ q.1.1.2 * q.2.1 + q.1.2.2 * q.2.2
  have hα_diff : ∀ k, DifferentiableOn ℂ (αf k) U := by
    intro k; fin_cases k
    · dsimp [αf, Bj21, Amat21, div_eq_mul_inv]
      exact (((((differentiableOn_const 1).sub (ha2.pow 2)).mul hdet_diff).sub
        (differentiableOn_const _)).div_const 2).neg
    · dsimp [αf, Bj21, Amat21, div_eq_mul_inv]
      exact ((ha1.mul ha2).mul hdet_diff).neg
    · dsimp [αf, Bj21, Amat21, div_eq_mul_inv]
      exact (((((differentiableOn_const 1).sub (ha1.pow 2)).mul hdet_diff).sub
        (differentiableOn_const _)).div_const 2).neg
    · dsimp [αf, D21]
      exact ((hdet_diff.sub (differentiableOn_const _)).div_const 2).neg
    · dsimp [αf, C21, div_eq_mul_inv]; exact ha1.mul hdet_diff
    · dsimp [αf, C21, div_eq_mul_inv]; exact ha2.mul hdet_diff
  have hm_meas : ∀ k, Measurable (mf k) := by
    intro k; fin_cases k <;> (dsimp [mf]; fun_prop)
  let N₁ : V4 → ℝ := fun X ↦ X.1.1 ^ 2 + X.1.2 ^ 2 + X.2.1 ^ 2 + X.2.2 ^ 2
  let N₂ : ℝ × ℝ → ℝ := fun y ↦ y.1 ^ 2 + y.2 ^ 2
  have hmN : ∀ k (q : Pt6), |mf k q| ≤ N₁ q.1 + N₂ q.2 := by
    intro k q
    dsimp only [N₁, N₂]
    have h0 : ∀ x1 x2 x3 x4 y1 y2 : ℝ,
        0 ≤ x1 ^ 2 ∧ 0 ≤ x2 ^ 2 ∧ 0 ≤ x3 ^ 2 ∧ 0 ≤ x4 ^ 2 ∧ 0 ≤ y1 ^ 2 ∧ 0 ≤ y2 ^ 2 :=
      fun _ _ _ _ _ _ ↦ ⟨sq_nonneg _, sq_nonneg _, sq_nonneg _, sq_nonneg _,
        sq_nonneg _, sq_nonneg _⟩
    have hsq := h0 q.1.1.1 q.1.1.2 q.1.2.1 q.1.2.2 q.2.1 q.2.2
    fin_cases k <;> dsimp only [mf]
    · rw [abs_of_nonneg (by positivity)]; linarith
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.1.1 q.1.1.2, abs_mul_le_add_sq q.1.2.1 q.1.2.2])
    · rw [abs_of_nonneg (by positivity)]; linarith
    · rw [abs_of_nonneg (by positivity)]; linarith
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.1.1 q.2.1, abs_mul_le_add_sq q.1.2.1 q.2.2])
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.1.2 q.2.1, abs_mul_le_add_sq q.1.2.2 q.2.2])
  have hpos : ∀ t ∈ U, ∃ l > 0, ∀ q : Pt6,
      (∑ k, αf k t * (mf k q : ℂ)).re ≤ -(l * (N₁ q.1 + N₂ q.2)) := by
    intro t ht
    obtain ⟨-, hZ, hT, -⟩ := (hadm t ht).regular_and_det hα0 hα2
    let Q3 : EuclideanSpace ℝ (Fin 3) → ℝ := fun v ↦
      (Z21 (a t) j).q (v 0, v 1) / 2 + W21 (a t) j * (v 2) ^ 2 / 2 -
        ((reC21 (a t)).1 * v 0 + (reC21 (a t)).2 * v 1) * v 2
    have hQ3c : Continuous Q3 := by unfold Q3 q bil; fun_prop
    have hQ3h : ∀ (r : ℝ) (v : EuclideanSpace ℝ (Fin 3)), Q3 (r • v) = r ^ 2 * Q3 v := by
      intro r v; simp only [Q3, PiLp.smul_apply, smul_eq_mul, q, bil]; ring
    have hQ3p : ∀ v : EuclideanSpace ℝ (Fin 3), v ≠ 0 → 0 < Q3 v := by
      intro v hv
      have hZd : 0 < (Z21 (a t) j).det := hZ.2
      let s1 : ℝ := (Z21 (a t) j).det⁻¹ *
        ((Z21 (a t) j).c * (reC21 (a t)).1 - (Z21 (a t) j).b * (reC21 (a t)).2)
      let s2 : ℝ := (Z21 (a t) j).det⁻¹ *
        (-(Z21 (a t) j).b * (reC21 (a t)).1 + (Z21 (a t) j).a * (reC21 (a t)).2)
      have hcs : Q3 v =
          (Z21 (a t) j).q (v 0 - s1 * v 2, v 1 - s2 * v 2) / 2 +
            T21 (a t) j * (v 2) ^ 2 / 2 := by
        dsimp only [Q3, s1, s2]
        unfold T21 Kr21
        simp only [q, bil, Sym2R.adj, Sym2R.det] at hZd ⊢
        field_simp [hZd.ne']; ring
      rw [hcs]
      by_cases hv2 : v 2 ≠ 0
      · have hq0 := q_nonneg_of_PD hZ (v 0 - s1 * v 2, v 1 - s2 * v 2)
        have ht2 : 0 < T21 (a t) j * (v 2) ^ 2 / 2 := by
          have : 0 < (v 2) ^ 2 := sq_pos_of_ne_zero hv2; positivity
        linarith
      · push Not at hv2
        have hv01 : v 0 ≠ 0 ∨ v 1 ≠ 0 := by
          by_contra h0; push Not at h0
          apply hv; ext i; fin_cases i <;> simp [h0.1, h0.2, hv2]
        simp only [hv2, mul_zero, sub_zero, zero_pow two_ne_zero, zero_div, add_zero]
        have hqp : 0 < (Z21 (a t) j).q (v 0, v 1) := by
          have hid : (Z21 (a t) j).a * (Z21 (a t) j).q (v 0, v 1) =
              ((Z21 (a t) j).a * v 0 + (Z21 (a t) j).b * v 1) ^ 2 +
                (Z21 (a t) j).det * (v 1) ^ 2 := by simp only [q, bil, Sym2R.det]; ring
          rcases hv01 with h0 | h1
          · by_cases h1' : v 1 = 0
            · have hq0 : (Z21 (a t) j).q (v 0, 0) = (Z21 (a t) j).a * (v 0) ^ 2 := by
                simp [q, bil]; ring
              rw [h1', hq0]
              exact mul_pos hZ.1 (sq_pos_of_ne_zero h0)
            · have : 0 < (Z21 (a t) j).a * (Z21 (a t) j).q (v 0, v 1) := by
                rw [hid]; have : 0 < (v 1) ^ 2 := sq_pos_of_ne_zero h1'; positivity
              exact (pos_iff_pos_of_mul_pos this).1 hZ.1
          · have : 0 < (Z21 (a t) j).a * (Z21 (a t) j).q (v 0, v 1) := by
              rw [hid]; have : 0 < (v 1) ^ 2 := sq_pos_of_ne_zero h1; positivity
            exact (pos_iff_pos_of_mul_pos this).1 hZ.1
        linarith
    obtain ⟨l, hl, hlow⟩ := exists_pos_lower_of_homog2 (by decide) hQ3c hQ3h hQ3p
    refine ⟨l, hl, fun q ↦ ?_⟩
    let v1 : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![q.1.1.1, q.1.1.2, q.2.1]
    let v2 : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![q.1.2.1, q.1.2.2, q.2.2]
    have hn1 : ‖v1‖ ^ 2 = q.1.1.1 ^ 2 + q.1.1.2 ^ 2 + q.2.1 ^ 2 := by
      rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_three]
      simp [v1]
    have hn2 : ‖v2‖ ^ 2 = q.1.2.1 ^ 2 + q.1.2.2 ^ 2 + q.2.2 ^ 2 := by
      rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_three]
      simp [v2]
    have h1 := hlow v1
    have h2 := hlow v2
    rw [hn1] at h1
    rw [hn2] at h2
    have hre_eq : (∑ k, αf k t * (mf k q : ℂ)).re = -(Q3 v1 + Q3 v2) := by
      rw [Fin.sum_univ_six]
      simp only [αf, mf, Q3, v1, v2, Z21, Z, SchurKernel.re, W21, reC21, Sym2R.q, bil,
        Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val,
        Complex.add_re, Complex.sub_re, Complex.neg_re, Complex.mul_re, Complex.div_ofNat_re,
        Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero]
      ring
    rw [hre_eq]
    dsimp only [N₁, N₂]
    linarith
  let gf : ℂ → ℂ := fun t ↦ cst21 (a t) j
  have hgf_diff : DifferentiableOn ℂ gf U := by
    dsimp only [gf, cst21]
    exact ((differentiableOn_const _).mul hdet_diff).mul (differentiableOn_const _)
  have hmain := differentiableOn_L2_prod_exp (μ₁ := (volume : Measure V4))
    (μ₂ := (volume : Measure (ℝ × ℝ))) hU hα_diff hgf_diff hm_meas
    (by dsimp [N₁]; fun_prop) (by dsimp [N₂]; fun_prop)
    (fun _ ↦ by dsimp [N₁]; positivity) (fun _ ↦ by dsimp [N₂]; positivity)
    hmN hpos (fun _ hl ↦ integrable_exp_neg_sum_sq_V4 hl)
    (fun _ hl ↦ integrable_exp_neg_sum_sq_pair hl) hgmF hgwm hFi_gw hgi_p
  refine hmain.congr fun t _ ↦ ?_
  rw [Hhol21_eq (a t) hj F g, ← Measure.volume_eq_prod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun q ↦ ?_)
  simp only [L21, L21s, Sym2C.form, gf, αf, mf, Fin.sum_univ_six, ← Complex.exp_add]
  push_cast
  ring_nf

/-- `L²`-weighted holomorphy of `HholPair F G (R t)` on any open set `U` where
`Admissible22 α (R t)` holds (`0 < α < 2`, `F, G ∈ L²(muAlpha2 α α)`). -/
theorem differentiableOn_HholPair_weighted {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {U : Set ℂ} (hU : IsOpen U) {R : ℂ → Sym2C}
    (hRa : DifferentiableOn ℂ (fun t ↦ (R t).a) U)
    (hRb : DifferentiableOn ℂ (fun t ↦ (R t).b) U)
    (hRc : DifferentiableOn ℂ (fun t ↦ (R t).c) U)
    (hadm : ∀ t ∈ U, Admissible22 α (R t))
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α α))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α α)) :
    DifferentiableOn ℂ (fun t ↦ HholPair F G (R t)) U := by
  let j := α / 2
  have hj : 0 < j := half_pos hα0
  have hFi_gw := (integral_norm_gw_sq_eq hα0 hFm hFi).1
  have hGi_gw := (integral_norm_gw_sq_eq hα0 hGm hGi).1
  have hgmF := measurable_gw j hFm
  have hgmG := measurable_gw j hGm
  have hdet_ne : ∀ t ∈ U, (R t).detIm ≠ 0 :=
    fun t ht ↦ ((hadm t ht).regular_and_det hα0 hα2).1
  have hsq1 : DifferentiableOn ℂ (fun t ↦ ((R t).sq).1) U :=
    (hRa.mul hRa).add (hRb.mul hRb)
  have hsq2 : DifferentiableOn ℂ (fun t ↦ ((R t).sq).2.1) U :=
    (hRa.mul hRb).add (hRb.mul hRc)
  have hsq3 : DifferentiableOn ℂ (fun t ↦ ((R t).sq).2.2.1) U :=
    (hRb.mul hRa).add (hRc.mul hRb)
  have hsq4 : DifferentiableOn ℂ (fun t ↦ ((R t).sq).2.2.2) U :=
    (hRb.mul hRb).add (hRc.mul hRc)
  have hdet_diff : DifferentiableOn ℂ (fun t ↦ ((R t).detIm)⁻¹) U := by
    have hd : DifferentiableOn ℂ (fun t ↦ (R t).detIm) U :=
      (((differentiableOn_const 1).sub hsq1).mul ((differentiableOn_const 1).sub hsq4)).sub
        (hsq2.mul hsq3)
    exact hd.inv hdet_ne
  have hAa : DifferentiableOn ℂ (fun t ↦ (R t).Amat.a) U := by
    change DifferentiableOn ℂ (fun t ↦ (1 - ((R t).sq).2.2.2) / (R t).detIm) U
    simp_rw [div_eq_mul_inv]; exact ((differentiableOn_const 1).sub hsq4).mul hdet_diff
  have hAb : DifferentiableOn ℂ (fun t ↦ (R t).Amat.b) U := by
    change DifferentiableOn ℂ (fun t ↦ ((R t).sq).2.1 / (R t).detIm) U
    simp_rw [div_eq_mul_inv]; exact hsq2.mul hdet_diff
  have hAc : DifferentiableOn ℂ (fun t ↦ (R t).Amat.c) U := by
    change DifferentiableOn ℂ (fun t ↦ (1 - ((R t).sq).1) / (R t).detIm) U
    simp_rw [div_eq_mul_inv]; exact ((differentiableOn_const 1).sub hsq1).mul hdet_diff
  have hCa : DifferentiableOn ℂ (fun t ↦ (R t).Cmat.a) U :=
    (hRa.mul hAa).add (hRb.mul hAb)
  have hCb : DifferentiableOn ℂ (fun t ↦ (R t).Cmat.b) U :=
    (hRa.mul hAb).add (hRb.mul hAc)
  have hCc : DifferentiableOn ℂ (fun t ↦ (R t).Cmat.c) U :=
    (hRb.mul hAb).add (hRc.mul hAc)
  let αf : Fin 6 → ℂ → ℂ
    | 0 => fun t ↦ -((Bj (R t) j).a / 2)
    | 1 => fun t ↦ -(Bj (R t) j).b
    | 2 => fun t ↦ -((Bj (R t) j).c / 2)
    | 3 => fun t ↦ (R t).Cmat.a
    | 4 => fun t ↦ (R t).Cmat.b
    | 5 => fun t ↦ (R t).Cmat.c
  let mf : Fin 6 → Pt8 → ℝ
    | 0 => fun q ↦ q.1.1.1 ^ 2 + q.1.2.1 ^ 2 + q.2.1.1 ^ 2 + q.2.2.1 ^ 2
    | 1 => fun q ↦ q.1.1.1 * q.1.1.2 + q.1.2.1 * q.1.2.2 + q.2.1.1 * q.2.1.2 + q.2.2.1 * q.2.2.2
    | 2 => fun q ↦ q.1.1.2 ^ 2 + q.1.2.2 ^ 2 + q.2.1.2 ^ 2 + q.2.2.2 ^ 2
    | 3 => fun q ↦ q.1.1.1 * q.2.1.1 + q.1.2.1 * q.2.2.1
    | 4 => fun q ↦ q.1.1.1 * q.2.1.2 + q.1.1.2 * q.2.1.1 + q.1.2.1 * q.2.2.2 + q.1.2.2 * q.2.2.1
    | 5 => fun q ↦ q.1.1.2 * q.2.1.2 + q.1.2.2 * q.2.2.2
  have hα_diff : ∀ k, DifferentiableOn ℂ (αf k) U := by
    intro k; fin_cases k
    · dsimp [αf, Bj]; exact ((hAa.sub (differentiableOn_const _)).div_const 2).neg
    · dsimp [αf, Bj]; exact hAb.neg
    · dsimp [αf, Bj]; exact ((hAc.sub (differentiableOn_const _)).div_const 2).neg
    · exact hCa
    · exact hCb
    · exact hCc
  have hm_meas : ∀ k, Measurable (mf k) := by
    intro k; fin_cases k <;> (dsimp [mf]; fun_prop)
  let N₄ : V4 → ℝ := fun X ↦ X.1.1 ^ 2 + X.1.2 ^ 2 + X.2.1 ^ 2 + X.2.2 ^ 2
  have hmN : ∀ k (q : Pt8), |mf k q| ≤ N₄ q.1 + N₄ q.2 := by
    intro k q
    dsimp only [N₄]
    have h11 := sq_nonneg q.1.1.1; have h12 := sq_nonneg q.1.1.2
    have h21 := sq_nonneg q.1.2.1; have h22 := sq_nonneg q.1.2.2
    have g11 := sq_nonneg q.2.1.1; have g12 := sq_nonneg q.2.1.2
    have g21 := sq_nonneg q.2.2.1; have g22 := sq_nonneg q.2.2.2
    fin_cases k <;> dsimp only [mf]
    · rw [abs_of_nonneg (by positivity)]; linarith
    · have htri : |q.1.1.1 * q.1.1.2 + q.1.2.1 * q.1.2.2 + q.2.1.1 * q.2.1.2 + q.2.2.1 * q.2.2.2| ≤
          |q.1.1.1 * q.1.1.2| + |q.1.2.1 * q.1.2.2| +
            |q.2.1.1 * q.2.1.2| + |q.2.2.1 * q.2.2.2| := by
        linarith [abs_add_le (q.1.1.1 * q.1.1.2 + q.1.2.1 * q.1.2.2 + q.2.1.1 * q.2.1.2)
            (q.2.2.1 * q.2.2.2),
          abs_add_le (q.1.1.1 * q.1.1.2 + q.1.2.1 * q.1.2.2) (q.2.1.1 * q.2.1.2),
          abs_add_le (q.1.1.1 * q.1.1.2) (q.1.2.1 * q.1.2.2)]
      linarith [abs_mul_le_add_sq q.1.1.1 q.1.1.2, abs_mul_le_add_sq q.1.2.1 q.1.2.2,
        abs_mul_le_add_sq q.2.1.1 q.2.1.2, abs_mul_le_add_sq q.2.2.1 q.2.2.2]
    · rw [abs_of_nonneg (by positivity)]; linarith
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.1.1 q.2.1.1, abs_mul_le_add_sq q.1.2.1 q.2.2.1])
    · have htri : |q.1.1.1 * q.2.1.2 + q.1.1.2 * q.2.1.1 + q.1.2.1 * q.2.2.2 + q.1.2.2 * q.2.2.1| ≤
          |q.1.1.1 * q.2.1.2| + |q.1.1.2 * q.2.1.1| +
            |q.1.2.1 * q.2.2.2| + |q.1.2.2 * q.2.2.1| := by
        linarith [abs_add_le (q.1.1.1 * q.2.1.2 + q.1.1.2 * q.2.1.1 + q.1.2.1 * q.2.2.2)
            (q.1.2.2 * q.2.2.1),
          abs_add_le (q.1.1.1 * q.2.1.2 + q.1.1.2 * q.2.1.1) (q.1.2.1 * q.2.2.2),
          abs_add_le (q.1.1.1 * q.2.1.2) (q.1.1.2 * q.2.1.1)]
      linarith [abs_mul_le_half_add_sq q.1.1.1 q.2.1.2, abs_mul_le_half_add_sq q.1.1.2 q.2.1.1,
        abs_mul_le_half_add_sq q.1.2.1 q.2.2.2, abs_mul_le_half_add_sq q.1.2.2 q.2.2.1]
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.1.2 q.2.1.2, abs_mul_le_add_sq q.1.2.2 q.2.2.2])
  have hpos : ∀ t ∈ U, ∃ l > 0, ∀ q : Pt8,
      (∑ k, αf k t * (mf k q : ℂ)).re ≤ -(l * (N₄ q.1 + N₄ q.2)) := by
    intro t ht
    obtain ⟨-, hZ, hT, -⟩ := (hadm t ht).regular_and_det hα0 hα2
    let B := Bj (R t) j
    let C := (R t).Cmat
    let Q4 : EuclideanSpace ℝ (Fin 4) → ℝ := fun v ↦
      (Z B).q (v 0, v 1) / 2 + (Z B).q (v 2, v 3) / 2 -
        (SchurKernel.re C).bil (v 0, v 1) (v 2, v 3)
    have hQ4c : Continuous Q4 := by unfold Q4 q bil; fun_prop
    have hQ4h : ∀ (r : ℝ) (v : EuclideanSpace ℝ (Fin 4)), Q4 (r • v) = r ^ 2 * Q4 v := by
      intro r v; simp only [Q4, PiLp.smul_apply, smul_eq_mul, q, bil]; ring
    have hQ4p : ∀ v : EuclideanSpace ℝ (Fin 4), v ≠ 0 → 0 < Q4 v := by
      intro v hv
      have hZd : 0 < (Z B).det := hZ.2
      let CR := SchurKernel.re C
      let w0 : ℝ := (Z B).det⁻¹ *
        ((Z B).c * (CR.a * v 2 + CR.b * v 3) - (Z B).b * (CR.b * v 2 + CR.c * v 3))
      let w1 : ℝ := (Z B).det⁻¹ *
        (-(Z B).b * (CR.a * v 2 + CR.b * v 3) + (Z B).a * (CR.b * v 2 + CR.c * v 3))
      have hcs : Q4 v = (Z B).q (v 0 - w0, v 1 - w1) / 2 + (T B C).q (v 2, v 3) / 2 := by
        dsimp only [Q4, w0, w1, CR]
        unfold T Kr
        simp only [q, bil, sand, Sym2R.smul, Sym2R.adj, Sym2R.add, Sym2R.det] at hZd ⊢
        field_simp [hZd.ne']; ring
      rw [hcs]
      have hpd_pos : ∀ {S : Sym2R}, S.PD → ∀ x1 x2 : ℝ, (x1 ≠ 0 ∨ x2 ≠ 0) → 0 < S.q (x1, x2) := by
        intro S hS x1 x2 hx
        have hid : S.a * S.q (x1, x2) = (S.a * x1 + S.b * x2) ^ 2 + S.det * x2 ^ 2 := by
          simp only [q, bil, Sym2R.det]; ring
        by_cases hx2 : x2 ≠ 0
        · have hSd : 0 < S.det := hS.2
          have hp : 0 < S.a * S.q (x1, x2) := by
            rw [hid]; have : 0 < x2 ^ 2 := sq_pos_of_ne_zero hx2; positivity
          exact (pos_iff_pos_of_mul_pos hp).1 hS.1
        · push Not at hx2
          have hx1 : x1 ≠ 0 := hx.resolve_right (not_not.2 hx2)
          have hq0 : S.q (x1, 0) = S.a * x1 ^ 2 := by simp [q, bil]; ring
          rw [hx2, hq0]
          exact mul_pos hS.1 (sq_pos_of_ne_zero hx1)
      by_cases hv23 : v 2 ≠ 0 ∨ v 3 ≠ 0
      · have hq1 := q_nonneg_of_PD hZ (v 0 - w0, v 1 - w1)
        have hq2 := hpd_pos hT (v 2) (v 3) hv23
        linarith
      · push Not at hv23
        have hv01 : v 0 ≠ 0 ∨ v 1 ≠ 0 := by
          by_contra h0; push Not at h0
          apply hv; ext i; fin_cases i <;> simp [h0.1, h0.2, hv23.1, hv23.2]
        have hw00 : w0 = 0 := by simp [w0, hv23.1, hv23.2]
        have hw10 : w1 = 0 := by simp [w1, hv23.1, hv23.2]
        rw [hw00, hw10, sub_zero, sub_zero]
        have hq1 := hpd_pos hZ (v 0) (v 1) hv01
        have hq2 := q_nonneg_of_PD hT (v 2, v 3)
        linarith
    obtain ⟨l, hl, hlow⟩ := exists_pos_lower_of_homog2 (by decide) hQ4c hQ4h hQ4p
    refine ⟨l, hl, fun q ↦ ?_⟩
    let v1 : EuclideanSpace ℝ (Fin 4) := WithLp.toLp 2 ![q.1.1.1, q.1.1.2, q.2.1.1, q.2.1.2]
    let v2 : EuclideanSpace ℝ (Fin 4) := WithLp.toLp 2 ![q.1.2.1, q.1.2.2, q.2.2.1, q.2.2.2]
    have h1 := hlow v1; have h2 := hlow v2
    rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_four] at h1 h2
    simp only [v1, v2, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val, Real.norm_eq_abs, sq_abs] at h1 h2
    have hre_eq : (∑ k, αf k t * (mf k q : ℂ)).re = -(Q4 v1 + Q4 v2) := by
      rw [Fin.sum_univ_six]
      simp only [αf, mf, Q4, B, C, v1, v2, Z, SchurKernel.re, Sym2R.q, bil,
        Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, Complex.add_re,
        Complex.neg_re, Complex.mul_re, Complex.div_ofNat_re, Complex.ofReal_re,
        Complex.ofReal_im, mul_zero, sub_zero]
      ring
    rw [hre_eq]
    dsimp only [N₄]
    linarith
  let gf : ℂ → ℂ := fun t ↦ cst (R t) j
  have hgf_diff : DifferentiableOn ℂ gf U := by
    dsimp only [gf, cst]
    exact ((differentiableOn_const _).mul hdet_diff).mul (differentiableOn_const _)
  have hmain := differentiableOn_L2_prod_exp (μ₁ := (volume : Measure V4))
    (μ₂ := (volume : Measure V4)) hU hα_diff hgf_diff hm_meas
    (by dsimp [N₄]; fun_prop) (by dsimp [N₄]; fun_prop)
    (fun _ ↦ by dsimp [N₄]; positivity) (fun _ ↦ by dsimp [N₄]; positivity)
    hmN hpos (fun _ hl ↦ integrable_exp_neg_sum_sq_V4 hl)
    (fun _ hl ↦ integrable_exp_neg_sum_sq_V4 hl) hgmF hgmG hFi_gw hGi_gw
  refine hmain.congr fun t _ ↦ ?_
  rw [SchurMain.HholPair_eq (R t) j hj F G, ← Measure.volume_eq_prod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun q ↦ ?_)
  simp only [L4, L1, Sym2C.form, gf, αf, mf, Fin.sum_univ_six, ← Complex.exp_add]
  push_cast
  ring_nf

/-- `L²`-weighted holomorphy of `HholPair F G ⟨a₁ t, 0, a₂ t⟩` on `L²(muAlpha2 α₁ α₂)` when
`Admissible1 α₁ (a₁ t)` and `Admissible1 α₂ (a₂ t)` hold on `U`. -/
theorem differentiableOn_HholPair_diag_weighted {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    {U : Set ℂ} (hU : IsOpen U) {a₁ a₂ : ℂ → ℂ}
    (ha₁ : DifferentiableOn ℂ a₁ U) (ha₂ : DifferentiableOn ℂ a₂ U)
    (hadm₁ : ∀ t ∈ U, Admissible1 α₁ (a₁ t)) (hadm₂ : ∀ t ∈ U, Admissible1 α₂ (a₂ t))
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    DifferentiableOn ℂ (fun t ↦ HholPair F G ⟨a₁ t, 0, a₂ t⟩) U := by
  let j₁ := α₁ / 2
  let j₂ := α₂ / 2
  have hj₁ : 0 < j₁ := half_pos hα₁
  have hj₂ : 0 < j₂ := half_pos hα₂
  have hgw_sq : ∀ (H : ℂ × ℂ → ℂ) (Y : V4),
      ‖gw2 j₁ j₂ H Y‖ ^ 2 = (phi1 j₁ Y.1 ^ 2 * phi1 j₂ Y.2 ^ 2) * ‖H (toC2Pair Y)‖ ^ 2 :=
    fun H Y ↦ by
      simp only [gw2, norm_mul,
        Complex.norm_of_nonneg (mul_nonneg (phi1_nonneg Y.1) (phi1_nonneg Y.2))]
      ring
  have hFi_p : Integrable (fun X : V4 ↦ ‖gw2 j₁ j₂ F X‖ ^ 2) := by
    simp_rw [hgw_sq]; exact (integrable_muAlpha2_iff (hFm.norm.pow_const 2)).1 hFi
  have hGi_p : Integrable (fun Y : V4 ↦ ‖gw2 j₁ j₂ G Y‖ ^ 2) := by
    simp_rw [hgw_sq]; exact (integrable_muAlpha2_iff (hGm.norm.pow_const 2)).1 hGi
  have hgmF : Measurable (gw2 j₁ j₂ F) := by
    unfold gw2 toC2Pair
    exact (hFm.comp ((measurable_toC'.comp measurable_fst).prodMk
      (measurable_toC'.comp measurable_snd))).mul
      (Complex.measurable_ofReal.comp
        (((measurable_phi1 j₁).comp measurable_fst).mul
          ((measurable_phi1 j₂).comp measurable_snd)))
  have hgmG : Measurable (gw2 j₁ j₂ G) := by
    unfold gw2 toC2Pair
    exact (hGm.comp ((measurable_toC'.comp measurable_fst).prodMk
      (measurable_toC'.comp measurable_snd))).mul
      (Complex.measurable_ofReal.comp
        (((measurable_phi1 j₁).comp measurable_fst).mul
          ((measurable_phi1 j₂).comp measurable_snd)))
  have h1m1 : DifferentiableOn ℂ (fun t ↦ (1 - a₁ t ^ 2)⁻¹) U :=
    ((differentiableOn_const 1).sub (ha₁.pow 2)).inv fun t ht ↦ (hadm₁ t ht).one_sub_sq_ne_zero
  have h1m2 : DifferentiableOn ℂ (fun t ↦ (1 - a₂ t ^ 2)⁻¹) U :=
    ((differentiableOn_const 1).sub (ha₂.pow 2)).inv fun t ht ↦ (hadm₂ t ht).one_sub_sq_ne_zero
  let αf : Fin 4 → ℂ → ℂ
    | 0 => fun t ↦ -(((1 - a₁ t ^ 2)⁻¹ - (j₁ : ℂ)) / 2)
    | 1 => fun t ↦ a₁ t * (1 - a₁ t ^ 2)⁻¹
    | 2 => fun t ↦ -(((1 - a₂ t ^ 2)⁻¹ - (j₂ : ℂ)) / 2)
    | 3 => fun t ↦ a₂ t * (1 - a₂ t ^ 2)⁻¹
  let mf : Fin 4 → V4 × V4 → ℝ
    | 0 => fun q ↦ q.1.1.1 ^ 2 + q.1.1.2 ^ 2 + q.2.1.1 ^ 2 + q.2.1.2 ^ 2
    | 1 => fun q ↦ q.1.1.1 * q.2.1.1 + q.1.1.2 * q.2.1.2
    | 2 => fun q ↦ q.1.2.1 ^ 2 + q.1.2.2 ^ 2 + q.2.2.1 ^ 2 + q.2.2.2 ^ 2
    | 3 => fun q ↦ q.1.2.1 * q.2.2.1 + q.1.2.2 * q.2.2.2
  have hα_diff : ∀ k, DifferentiableOn ℂ (αf k) U := by
    intro k; fin_cases k
    · exact ((h1m1.sub (differentiableOn_const _)).div_const 2).neg
    · exact ha₁.mul h1m1
    · exact ((h1m2.sub (differentiableOn_const _)).div_const 2).neg
    · exact ha₂.mul h1m2
  have hm_meas : ∀ k, Measurable (mf k) := by
    intro k; fin_cases k <;> (dsimp [mf]; fun_prop)
  let N₄ : V4 → ℝ := fun X ↦ X.1.1 ^ 2 + X.1.2 ^ 2 + X.2.1 ^ 2 + X.2.2 ^ 2
  have hmN : ∀ k (q : V4 × V4), |mf k q| ≤ N₄ q.1 + N₄ q.2 := by
    intro k q; dsimp only [N₄]
    have h11 := sq_nonneg q.1.1.1; have h12 := sq_nonneg q.1.1.2
    have h21 := sq_nonneg q.1.2.1; have h22 := sq_nonneg q.1.2.2
    have g11 := sq_nonneg q.2.1.1; have g12 := sq_nonneg q.2.1.2
    have g21 := sq_nonneg q.2.2.1; have g22 := sq_nonneg q.2.2.2
    fin_cases k <;> dsimp only [mf]
    · rw [abs_of_nonneg (by positivity)]; linarith
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.1.1 q.2.1.1, abs_mul_le_add_sq q.1.1.2 q.2.1.2])
    · rw [abs_of_nonneg (by positivity)]; linarith
    · exact (abs_add_le _ _).trans
        (by linarith [abs_mul_le_add_sq q.1.2.1 q.2.2.1, abs_mul_le_add_sq q.1.2.2 q.2.2.2])
  have hpos : ∀ t ∈ U, ∃ l > 0, ∀ q : V4 × V4,
      (∑ k, αf k t * (mf k q : ℂ)).re ≤ -(l * (N₄ q.1 + N₄ q.2)) := by
    intro t ht
    have hZ₁ := (hadm₁ t ht).Z1_pos hα₁; have hT₁ := (hadm₁ t ht).T1_pos hα₁
    have hZ₂ := (hadm₂ t ht).Z1_pos hα₂; have hT₂ := (hadm₂ t ht).T1_pos hα₂
    have hlt1 : |(C1 (a₁ t)).re| < Z1 (a₁ t) j₁ := by
      have hZT : 0 < Z1 (a₁ t) j₁ ^ 2 - (C1 (a₁ t)).re ^ 2 := by
        have := mul_pos hZ₁ hT₁; unfold T1 Kr1 at this; field_simp [hZ₁.ne'] at this; exact this
      rw [← sq_abs (C1 (a₁ t)).re] at hZT; nlinarith [abs_nonneg (C1 (a₁ t)).re]
    have hlt2 : |(C1 (a₂ t)).re| < Z1 (a₂ t) j₂ := by
      have hZT : 0 < Z1 (a₂ t) j₂ ^ 2 - (C1 (a₂ t)).re ^ 2 := by
        have := mul_pos hZ₂ hT₂; unfold T1 Kr1 at this; field_simp [hZ₂.ne'] at this; exact this
      rw [← sq_abs (C1 (a₂ t)).re] at hZT; nlinarith [abs_nonneg (C1 (a₂ t)).re]
    let l1 := (Z1 (a₁ t) j₁ - |(C1 (a₁ t)).re|) / 2
    let l2 := (Z1 (a₂ t) j₂ - |(C1 (a₂ t)).re|) / 2
    refine ⟨min l1 l2, lt_min (by dsimp [l1]; linarith) (by dsimp [l2]; linarith), fun q ↦ ?_⟩
    rw [Fin.sum_univ_four]
    dsimp only [αf, mf, N₄]
    have hr0 : (-(((1 - a₁ t ^ 2)⁻¹ - (j₁ : ℂ)) / 2)).re = -(Z1 (a₁ t) j₁ / 2) := by
      unfold Z1 A1; simp [div_eq_inv_mul]
    have hr1 : (a₁ t * (1 - a₁ t ^ 2)⁻¹).re = (C1 (a₁ t)).re := by
      unfold C1; simp [div_eq_mul_inv]
    have hr2 : (-(((1 - a₂ t ^ 2)⁻¹ - (j₂ : ℂ)) / 2)).re = -(Z1 (a₂ t) j₂ / 2) := by
      unfold Z1 A1; simp [div_eq_inv_mul]
    have hr3 : (a₂ t * (1 - a₂ t ^ 2)⁻¹).re = (C1 (a₂ t)).re := by
      unfold C1; simp [div_eq_mul_inv]
    simp only [Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      mul_zero, sub_zero, hr0, hr1, hr2, hr3]
    have hpair : ∀ (c : ℝ) (u v : ℝ), c * (u * v) ≤ |c| * ((u ^ 2 + v ^ 2) / 2) := fun c u v ↦ by
      have hab : |u * v| ≤ (u ^ 2 + v ^ 2) / 2 :=
        abs_le.2 ⟨by nlinarith [sq_nonneg (u + v)], by nlinarith [sq_nonneg (u - v)]⟩
      exact (le_abs_self _).trans ((abs_mul _ _).le.trans
        (mul_le_mul_of_nonneg_left hab (abs_nonneg _)))
    have hp1 := hpair (C1 (a₁ t)).re q.1.1.1 q.2.1.1
    have hp2 := hpair (C1 (a₁ t)).re q.1.1.2 q.2.1.2
    have hp3 := hpair (C1 (a₂ t)).re q.1.2.1 q.2.2.1
    have hp4 := hpair (C1 (a₂ t)).re q.1.2.2 q.2.2.2
    have hm1 : min l1 l2 * (q.1.1.1 ^ 2 + q.1.1.2 ^ 2 + q.2.1.1 ^ 2 + q.2.1.2 ^ 2) ≤
        l1 * (q.1.1.1 ^ 2 + q.1.1.2 ^ 2 + q.2.1.1 ^ 2 + q.2.1.2 ^ 2) :=
      mul_le_mul_of_nonneg_right (min_le_left _ _) (by positivity)
    have hm2 : min l1 l2 * (q.1.2.1 ^ 2 + q.1.2.2 ^ 2 + q.2.2.1 ^ 2 + q.2.2.2 ^ 2) ≤
        l2 * (q.1.2.1 ^ 2 + q.1.2.2 ^ 2 + q.2.2.1 ^ 2 + q.2.2.2 ^ 2) :=
      mul_le_mul_of_nonneg_right (min_le_right _ _) (by positivity)
    dsimp only [l1, l2] at hm1 hm2
    linarith
  let gf : ℂ → ℂ := fun t ↦ cst1 (a₁ t) j₁ * cst1 (a₂ t) j₂
  have hgf_diff : DifferentiableOn ℂ gf U := by
    dsimp only [gf, cst1]
    exact (((differentiableOn_const _).mul h1m1).mul (differentiableOn_const _)).mul
      (((differentiableOn_const _).mul h1m2).mul (differentiableOn_const _))
  have hmain := differentiableOn_L2_prod_exp (μ₁ := (volume : Measure V4))
    (μ₂ := (volume : Measure V4)) hU hα_diff hgf_diff hm_meas
    (by dsimp [N₄]; fun_prop) (by dsimp [N₄]; fun_prop)
    (fun _ ↦ by dsimp [N₄]; positivity) (fun _ ↦ by dsimp [N₄]; positivity)
    hmN hpos (fun _ hl ↦ integrable_exp_neg_sum_sq_V4 hl)
    (fun _ hl ↦ integrable_exp_neg_sum_sq_V4 hl) hgmF hgmG hFi_p hGi_p
  refine hmain.congr fun t ht ↦ ?_
  rw [HholPair_diag_eq (hadm₁ t ht).one_sub_sq_ne_zero (hadm₂ t ht).one_sub_sq_ne_zero hj₁ hj₂ F G,
    ← Measure.volume_eq_prod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun q ↦ ?_)
  dsimp only [L4d, L2, L1s, gf]
  have hmul : ∀ (w1 w2 c1 c2 e1 e2 e3 e4 : ℂ),
      w1 * ((c1 * (cexp e1 * cexp e2)) * (c2 * (cexp e3 * cexp e4)) * w2) =
        (w1 * w2) * ((c1 * c2) * cexp (e1 + e2 + e3 + e4)) :=
    fun _ _ _ _ _ _ _ _ ↦ by simp only [Complex.exp_add]; ring
  rw [hmul]
  congr 3
  rw [Fin.sum_univ_four]
  simp only [A1, C1, αf, mf]
  push_cast
  ring

/-- `L²`-weighted holomorphy of `wick1Pair S F G (a₁ t) (a₂ t)` on `U` when `0 < α₁ ≤ 1`,
`0 < α₂`, `Admissible1 α₂ (a₂ t)`, and `F, G ∈ L²(muAlpha2 α₁ α₂)`. -/
theorem differentiableOn_wick1Pair_weighted {α₁ α₂ : ℝ} (hα₁0 : 0 < α₁) (hα₁1 : α₁ ≤ 1)
    (hα₂ : 0 < α₂) {U : Set ℂ} (hU : IsOpen U) (S : Finset (ℕ × ℕ))
    {a₁ a₂ : ℂ → ℂ} (ha₁ : DifferentiableOn ℂ a₁ U) (ha₂ : DifferentiableOn ℂ a₂ U)
    (hadm₂ : ∀ t ∈ U, Admissible1 α₂ (a₂ t))
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    DifferentiableOn ℂ (fun t ↦ wick1Pair S F G (a₁ t) (a₂ t)) U := by
  obtain ⟨hiF, _⟩ := sum_norm_wickCoeff1_sq_le hα₁0 hα₁1 S hFm hFi
  obtain ⟨hiG, _⟩ := sum_norm_wickCoeff1_sq_le hα₁0 hα₁1 S hGm hGi
  unfold wick1Pair
  exact DifferentiableOn.fun_sum fun i _ ↦
    (ha₁.pow (i.1 + i.2)).mul
      (differentiableOn_Hhol1_weighted hα₂ hU ha₂ hadm₂
        (measurable_wickCoeff1 i hFm) (measurable_wickCoeff1 i hGm) (hiF i) (hiG i))

/-! ### 3. `L²` smoothing, polarized Mehler series, and real-`t` Gaussian identifications -/

lemma measurePreserving_uRot {ct st : ℝ} (hd : ct ^ 2 + st ^ 2 = 1) :
    MeasurePreserving (uRot ct st) mu2 mu2 :=
  ⟨by unfold uRot; fun_prop, map_orth_mu2 hd⟩

lemma measurePreserving_uRotInv {ct st : ℝ} (hd : ct ^ 2 + st ^ 2 = 1) :
    MeasurePreserving (uRotInv ct st) mu2 mu2 := by
  have hd' : ct ^ 2 + (-st) ^ 2 = 1 := by linarith
  refine ⟨by unfold uRotInv; fun_prop, ?_⟩
  convert map_orth_mu2 hd' using 2
  ext u
  · simp [uRotInv]; ring
  · simp [uRotInv]

lemma measurePreserving_uRot_muAlpha2 {α ct st : ℝ} (hα : 0 < α) (hd : ct ^ 2 + st ^ 2 = 1) :
    MeasurePreserving (uRot ct st) (muAlpha2 α α) (muAlpha2 α α) := by
  let e1 := scaleC_MeasurableEquiv hα
  let f2 : ℂ × ℂ → ℂ × ℂ := Prod.map e1 e1
  let g2 : ℂ × ℂ → ℂ × ℂ := Prod.map e1.symm e1.symm
  have hf2_m : Measurable f2 := e1.measurable.prodMap e1.measurable
  have hg2_m : Measurable g2 := e1.symm.measurable.prodMap e1.symm.measurable
  have hmap1 : (muAlpha2 α α).map f2 = mu2 := by
    rw [muAlpha2]
    change ((muAlpha α).prod (muAlpha α)).map (Prod.map e1 e1) = gaussC.prod gaussC
    rw [← Measure.map_prod_map _ _ e1.measurable e1.measurable, map_scaleC_MeasurableEquiv hα]
  have hgf : g2 ∘ f2 = id := by
    funext u; ext <;> simp [g2, f2]
  have hmap2 : mu2.map g2 = muAlpha2 α α := by
    rw [← hmap1, Measure.map_map hg2_m hf2_m, hgf, Measure.map_id]
  have hmp1 : MeasurePreserving f2 (muAlpha2 α α) mu2 := ⟨hf2_m, hmap1⟩
  have hmp2 : MeasurePreserving g2 mu2 (muAlpha2 α α) := ⟨hg2_m, hmap2⟩
  have hcomm : (g2 ∘ uRot ct st ∘ f2) = uRot ct st := by
    funext u
    have hs : √α ≠ 0 := (Real.sqrt_pos.2 hα).ne'
    have hsC : ((√α : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hs
    have hinv : (((√α)⁻¹ : ℝ) : ℂ) = ((√α : ℝ) : ℂ)⁻¹ := by push_cast; rfl
    dsimp only [Function.comp_apply, g2, f2, Prod.map, e1, scaleC_MeasurableEquiv,
      MeasurableEquiv.coe_mk, Equiv.coe_fn_mk, MeasurableEquiv.symm_mk, Equiv.coe_fn_symm_mk,
      uRot, scaleC]
    ext <;> simp only [hinv] <;> field_simp [hsC]
  rw [← hcomm]
  exact hmp2.comp ((measurePreserving_uRot hd).comp hmp1)

lemma map_rot_muAlpha {α : ℝ} (hα : 0 < α) {c : ℂ} (hc : ‖c‖ = 1) :
    (muAlpha α).map (fun z ↦ c * z) = muAlpha α := by
  let e1 := scaleC_MeasurableEquiv hα
  let rotc : ℂ → ℂ := fun z ↦ c * z
  have hmr : Measurable rotc := measurable_const.mul measurable_id
  have hmap : (muAlpha α).map e1 = gaussC := map_scaleC_MeasurableEquiv hα
  have hcomm : (e1.symm ∘ rotc ∘ e1) = rotc := by
    funext z
    have hs : √α ≠ 0 := (Real.sqrt_pos.2 hα).ne'
    have hsC : ((√α : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hs
    have hinv : (((√α)⁻¹ : ℝ) : ℂ) = ((√α : ℝ) : ℂ)⁻¹ := by push_cast; rfl
    dsimp only [Function.comp_apply, rotc, e1, scaleC_MeasurableEquiv, MeasurableEquiv.coe_mk,
      Equiv.coe_fn_mk, MeasurableEquiv.symm_mk, Equiv.coe_fn_symm_mk, scaleC]
    rw [hinv]; field_simp [hsC]
  change (muAlpha α).map rotc = muAlpha α
  rw [← hcomm, ← Measure.map_map e1.symm.measurable (hmr.comp e1.measurable),
    ← Measure.map_map hmr e1.measurable, hmap, map_rot_gaussC c hc, ← hmap,
    Measure.map_map e1.symm.measurable e1.measurable]
  have hid : (e1.symm ∘ e1) = id := by funext z; simp
  rw [hid, Measure.map_id]

lemma condProj1_rot2 {α₁ : ℝ} (hα₁ : 0 < α₁) (S₁ : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ}
    (hch : ∀ c u, ‖c‖ = 1 → F (rot2 c u) = c * F u) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    condProj1 α₁ S₁ F (rot2 c u) = c * condProj1 α₁ S₁ F u := by
  have hcc : conj c * c = 1 := by
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hc]; simp
  let erot : ℂ ≃ᵐ ℂ :=
    { toFun := fun w ↦ c * w
      invFun := fun w ↦ conj c * w
      left_inv := fun w ↦ by dsimp only; rw [← mul_assoc, hcc, one_mul]
      right_inv := fun w ↦ by dsimp only; rw [← mul_assoc, mul_comm c (conj c), hcc, one_mul]
      measurable_toFun := measurable_const.mul measurable_id
      measurable_invFun := measurable_const.mul measurable_id }
  have hmap : (muAlpha α₁).map erot = muAlpha α₁ := map_rot_muAlpha hα₁ hc
  have hcoeff : ∀ i : ℕ × ℕ,
      condCoeff1 α₁ i F (c * u.2) =
        (c * conj (c ^ i.1 * conj c ^ i.2)) * condCoeff1 α₁ i F u.2 := fun i ↦ by
    unfold condCoeff1
    have hrot := integral_map_equiv erot
      (fun z₁ ↦ conj (hfunAlpha α₁ i z₁) * F (z₁, c * u.2)) (μ := muAlpha α₁)
    rw [hmap] at hrot
    rw [hrot]
    have hpt : ∀ z₁, conj (hfunAlpha α₁ i (c * z₁)) * F (c * z₁, c * u.2) =
        (c * conj (c ^ i.1 * conj c ^ i.2)) * (conj (hfunAlpha α₁ i z₁) * F (z₁, u.2)) :=
      fun z₁ ↦ by
        have hF_rot : F (c * z₁, c * u.2) = c * F (z₁, u.2) := hch c (z₁, u.2) hc
        rw [hfunAlpha_rot α₁ i hc z₁, hF_rot, map_mul]; ring
    change (∫ z₁, conj (hfunAlpha α₁ i (c * z₁)) * F (c * z₁, c * u.2) ∂muAlpha α₁) = _
    simp_rw [hpt]
    exact integral_const_mul _ _
  unfold condProj1
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  dsimp only [rot2]
  rw [hcoeff i, hfunAlpha_rot α₁ i hc u.1]
  have hunit : conj (c ^ i.1 * conj c ^ i.2) * (c ^ i.1 * conj c ^ i.2) = 1 := by
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, norm_mul, norm_pow,
      norm_pow, Complex.norm_conj, hc]; simp
  calc c * conj (c ^ i.1 * conj c ^ i.2) * condCoeff1 α₁ i F u.2 *
        (c ^ i.1 * conj c ^ i.2 * hfunAlpha α₁ i u.1)
      = c * (conj (c ^ i.1 * conj c ^ i.2) * (c ^ i.1 * conj c ^ i.2)) *
          (condCoeff1 α₁ i F u.2 * hfunAlpha α₁ i u.1) := by ring
    _ = c * (condCoeff1 α₁ i F u.2 * hfunAlpha α₁ i u.1) := by rw [hunit, mul_one]

lemma condRes1_rot2 {α₁ : ℝ} (hα₁ : 0 < α₁) (S₁ : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ}
    (hch : ∀ c u, ‖c‖ = 1 → F (rot2 c u) = c * F u) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    condRes1 α₁ S₁ F (rot2 c u) = c * condRes1 α₁ S₁ F u := by
  simp only [condRes1, hch c u hc, condProj1_rot2 hα₁ S₁ hch hc, mul_sub]

private def smoothEffCLM (ct st se ce : ℝ) : (ℂ × ℂ) × (ℂ × ℂ) →L[ℝ] ℂ × ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun p ↦ smoothEff ct st se ce p.1 p.2
      map_add' := fun _ _ ↦ by ext <;> simp [smoothEff] <;> ring
      map_smul' := fun _ _ ↦ by ext <;> simp [smoothEff] <;> ring }

lemma measurePreserving_smoothEff {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) :
    MeasurePreserving (fun p : (ℂ × ℂ) × (ℂ × ℂ) ↦ smoothEff ct st se ce p.1 p.2)
      (mu2.prod mu2) mu2 := by
  refine ⟨(smoothEffCLM ct st se ce).continuous.measurable, ?_⟩
  change (mu2.prod mu2).map (smoothEffCLM ct st se ce) = mu2
  apply Measure.ext_of_charFunDual
  ext L
  rw [charFunDual_map, HardyReal.charFunDual_mu2prod, HardyReal.charFunDual_mu2]
  set L₁ : StrongDual ℝ ℂ := L.comp (.inl ℝ ℂ ℂ)
  set L₂ : StrongDual ℝ ℂ := L.comp (.inr ℝ ℂ ℂ)
  have hL : ∀ p : ℂ × ℂ, L p = L₁ p.1 + L₂ p.2 := fun p ↦ by
    conv_lhs => rw [show p = (p.1, 0) + (0, p.2) by ext <;> simp]
    rw [map_add]; rfl
  have hid : ∀ a b : ℝ,
      (ct * a + -(se * st) * b) ^ 2 + (st * a + (se * ct) * b) ^ 2 +
        (0 : ℝ) ^ 2 + (ce * b) ^ 2 = a ^ 2 + b ^ 2 := fun a b ↦ by
    linear_combination (a ^ 2 + se ^ 2 * b ^ 2) * hd + b ^ 2 * he
  have h1 := hid (L₁ 1) (L₂ 1)
  have hI := hid (L₁ I) (L₂ I)
  have hq :
      HardyReal.Qform (((L.comp (smoothEffCLM ct st se ce)).comp (.inl ℝ (ℂ × ℂ) (ℂ × ℂ))).comp
          (.inl ℝ ℂ ℂ)) +
        HardyReal.Qform (((L.comp (smoothEffCLM ct st se ce)).comp (.inl ℝ (ℂ × ℂ) (ℂ × ℂ))).comp
          (.inr ℝ ℂ ℂ)) +
        HardyReal.Qform (((L.comp (smoothEffCLM ct st se ce)).comp (.inr ℝ (ℂ × ℂ) (ℂ × ℂ))).comp
          (.inl ℝ ℂ ℂ)) +
        HardyReal.Qform (((L.comp (smoothEffCLM ct st se ce)).comp (.inr ℝ (ℂ × ℂ) (ℂ × ℂ))).comp
          (.inr ℝ ℂ ℂ)) =
      HardyReal.Qform L₁ + HardyReal.Qform L₂ := by
    simp only [HardyReal.Qform, ContinuousLinearMap.comp_apply, ContinuousLinearMap.inl_apply,
      ContinuousLinearMap.inr_apply, smoothEffCLM, LinearMap.coe_toContinuousLinearMap',
      LinearMap.coe_mk, AddHom.coe_mk, smoothEff, hL, Prod.fst_zero, Prod.snd_zero, mul_zero,
      add_zero, zero_add, map_zero, neg_zero, neg_mul, map_neg, HardyReal.dual_ofReal_mul,
      HardyReal.dual_ofReal, mul_one]
    linarith [h1, hI]
  rw [hq]

private lemma norm_integral_prob_sq_le {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {g : Ω → ℂ} (hgm : Measurable g)
    (hg2 : Integrable (fun z ↦ ‖g z‖ ^ 2) μ) :
    ‖∫ z, g z ∂μ‖ ^ 2 ≤ ∫ z, ‖g z‖ ^ 2 ∂μ := by
  have hgL : MemLp g 2 μ := (memLp_two_iff_integrable_sq_norm hgm.aestronglyMeasurable).2 hg2
  have hg1 : Integrable (fun z ↦ ‖g z‖) μ := (hgL.integrable one_le_two).norm
  let M : ℝ := ∫ z, ‖g z‖ ∂μ
  have hleM : ‖∫ z, g z ∂μ‖ ^ 2 ≤ M ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) (norm_integral_le_integral_norm g) 2
  have hvar : 0 ≤ ∫ z, (‖g z‖ - M) ^ 2 ∂μ := integral_nonneg fun _ ↦ sq_nonneg _
  have hexp : ∫ z, (‖g z‖ - M) ^ 2 ∂μ = (∫ z, ‖g z‖ ^ 2 ∂μ) - M ^ 2 := by
    have heq : (fun z ↦ (‖g z‖ - M) ^ 2) = fun z ↦ (‖g z‖ ^ 2 + M ^ 2) - (2 * M) * ‖g z‖ := by
      funext z; ring
    simp_rw [heq]
    have hc : Integrable (fun _ : Ω ↦ M ^ 2) μ := integrable_const (M ^ 2)
    have hm1 : Integrable (fun z ↦ (2 * M) * ‖g z‖) μ := hg1.const_mul (2 * M)
    rw [integral_sub (f := fun z ↦ ‖g z‖ ^ 2 + M ^ 2) (g := fun z ↦ (2 * M) * ‖g z‖)
        (hg2.add hc) hm1,
      integral_add (f := fun z ↦ ‖g z‖ ^ 2) (g := fun _ ↦ M ^ 2) hg2 hc,
      integral_const, probReal_univ, smul_eq_mul, one_mul, integral_const_mul]
    change (∫ z, ‖g z‖ ^ 2 ∂μ) + M ^ 2 - 2 * M * M = _
    ring
  linarith

/-- `L²(mu2)` contractivity of `smoothMap ct st se ce` without any `L^∞` hypothesis. -/
theorem memLp_smoothMap_of_memLp {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {F : ℂ × ℂ → ℂ} (hFm : Measurable F) (hFL : MemLp F 2 mu2) :
    MemLp (smoothMap ct st se ce F) 2 mu2 ∧
      ∫ x, ‖smoothMap ct st se ce F x‖ ^ 2 ∂mu2 ≤ ∫ u, ‖F u‖ ^ 2 ∂mu2 := by
  have hmp := measurePreserving_smoothEff hd he
  have hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) mu2 := hFL.integrable_norm_pow (by norm_num)
  have hcomp_i : Integrable (fun p : (ℂ × ℂ) × (ℂ × ℂ) ↦
      ‖F (smoothEff ct st se ce p.1 p.2)‖ ^ 2) (mu2.prod mu2) :=
    (hmp.integrable_comp (hFm.norm.pow_const 2).aestronglyMeasurable).2 hFi
  have hcomp_eq : ∫ p : (ℂ × ℂ) × (ℂ × ℂ), ‖F (smoothEff ct st se ce p.1 p.2)‖ ^ 2
      ∂(mu2.prod mu2) = ∫ u, ‖F u‖ ^ 2 ∂mu2 := by
    have hm_eq := hmp.map_eq
    have hFi' : AEStronglyMeasurable (fun u ↦ ‖F u‖ ^ 2)
        ((mu2.prod mu2).map (fun p : (ℂ × ℂ) × (ℂ × ℂ) ↦ smoothEff ct st se ce p.1 p.2)) := by
      rw [hm_eq]; exact hFi.aestronglyMeasurable
    rw [← integral_map hmp.measurable.aemeasurable hFi', hm_eq]
  have hae_z : ∀ᵐ x ∂mu2, Integrable (fun z ↦ ‖F (smoothEff ct st se ce x z)‖ ^ 2) mu2 :=
    hcomp_i.prod_right_ae
  have hae_le : ∀ᵐ x ∂mu2,
      ‖smoothMap ct st se ce F x‖ ^ 2 ≤ ∫ z, ‖F (smoothEff ct st se ce x z)‖ ^ 2 ∂mu2 := by
    filter_upwards [hae_z] with x hx
    exact norm_integral_prob_sq_le (hFm.comp (by unfold smoothEff; fun_prop)) hx
  have hmaj : Integrable (fun x ↦ ∫ z, ‖F (smoothEff ct st se ce x z)‖ ^ 2 ∂mu2) mu2 :=
    hcomp_i.integral_prod_left
  have hsm_m := measurable_smoothMap ct st se ce hFm
  have hsm_i : Integrable (fun x ↦ ‖smoothMap ct st se ce F x‖ ^ 2) mu2 := by
    refine hmaj.mono' (hsm_m.norm.pow_const 2).aestronglyMeasurable ?_
    filter_upwards [hae_le] with x hx
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    exact hx
  refine ⟨(memLp_two_iff_integrable_sq_norm hsm_m.aestronglyMeasurable).2 hsm_i, ?_⟩
  refine (integral_mono_ae hsm_i hmaj hae_le).trans ?_
  rw [← integral_prod _ hcomp_i, hcomp_eq]

lemma norm_toLp_le_of_integral_sq_le {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {f : Ω → ℂ} (hf : MemLp f 2 μ) {C : ℝ} (hC0 : 0 ≤ C)
    (hle : ∫ x, ‖f x‖ ^ 2 ∂μ ≤ C ^ 2) :
    ‖hf.toLp f‖ ≤ C := by
  have hsq : ‖hf.toLp f‖ ^ 2 = ∫ x, ‖f x‖ ^ 2 ∂μ := by
    calc ‖hf.toLp f‖ ^ 2
        = RCLike.re ⟪hf.toLp f, hf.toLp f⟫_ℂ := norm_sq_eq_re_inner (𝕜 := ℂ) _
      _ = ∫ x, ‖f x‖ ^ 2 ∂μ := by
          rw [L2.inner_def, ← integral_re (L2.integrable_inner (𝕜 := ℂ) _ _)]
          refine integral_congr_ae ?_
          filter_upwards [hf.coeFn_toLp] with x hx
          rw [hx, ← norm_sq_eq_re_inner]
  have h1 : ‖hf.toLp f‖ ^ 2 ≤ C ^ 2 := hsq.trans_le hle
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) hC0 (by norm_num)).1 h1

lemma smoothMap_add_ae {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1) (he : se ^ 2 + ce ^ 2 = 1)
    {F G : ℂ × ℂ → ℂ} (hFL : MemLp F 2 mu2) (hGL : MemLp G 2 mu2) :
    smoothMap ct st se ce (fun u ↦ F u + G u) =ᵐ[mu2]
      fun x ↦ smoothMap ct st se ce F x + smoothMap ct st se ce G x := by
  have hmp := measurePreserving_smoothEff hd he
  have hiF : Integrable (fun p : (ℂ × ℂ) × (ℂ × ℂ) ↦ F (smoothEff ct st se ce p.1 p.2))
      (mu2.prod mu2) := (hFL.comp_measurePreserving hmp).integrable one_le_two
  have hiG : Integrable (fun p : (ℂ × ℂ) × (ℂ × ℂ) ↦ G (smoothEff ct st se ce p.1 p.2))
      (mu2.prod mu2) := (hGL.comp_measurePreserving hmp).integrable one_le_two
  filter_upwards [hiF.prod_right_ae, hiG.prod_right_ae] with x hxF hxG
  exact integral_add hxF hxG

lemma toLp_smoothMap_add {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1) (he : se ^ 2 + ce ^ 2 = 1)
    {F G : ℂ × ℂ → ℂ} (hFL : MemLp F 2 mu2) (hGL : MemLp G 2 mu2)
    (hFsm : MemLp (smoothMap ct st se ce F) 2 mu2)
    (hGsm : MemLp (smoothMap ct st se ce G) 2 mu2)
    (hFGsm : MemLp (smoothMap ct st se ce (fun u ↦ F u + G u)) 2 mu2) :
    hFGsm.toLp (smoothMap ct st se ce (fun u ↦ F u + G u)) =
      hFsm.toLp (smoothMap ct st se ce F) + hGsm.toLp (smoothMap ct st se ce G) := by
  rw [← MemLp.toLp_add hFsm hGsm]
  exact MemLp.toLp_congr hFGsm (hFsm.add hGsm) (smoothMap_add_ae hd he hFL hGL)

lemma chargeOne_add {F G : Lp ℂ 2 mu2} (hF : ChargeOne F) (hG : ChargeOne G) :
    ChargeOne (F + G) := fun i hi ↦ by
  rw [inner_add_right, hF i hi, hG i hi, add_zero]

lemma hasSum_radialKernel_real {h : ℕ → ℝ} (hs : Summable fun n ↦ |h n|) {t : ℝ}
    (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    HasSum (fun j ↦ (h j : ℂ) * (t : ℂ) ^ (2 * j + 1)) (radialKernel h (t : ℂ)) := by
  rw [radialKernel]
  have e : ∀ n : ℕ, ((h n : ℝ) : ℂ) * ((t : ℂ) * ((‖(t : ℂ)‖ : ℝ) : ℂ) ^ (2 * n)) =
      (h n : ℂ) * (t : ℂ) ^ (2 * n + 1) := fun n ↦ by
    rw [Complex.norm_real, Real.norm_of_nonneg ht0]; ring
  rw [tsum_congr e]
  refine (Summable.of_norm_bounded hs fun n ↦ ?_).hasSum
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, norm_pow, Complex.norm_real,
    Real.norm_of_nonneg ht0]
  exact mul_le_of_le_one_right (abs_nonneg _) (pow_le_one₀ ht0 ht1)

lemma Bm_real_swap {p q : ℝ} (hp : ‖(p : ℂ)‖ ≤ 1) (hq : ‖(q : ℂ)‖ ≤ 1)
    (F G : Lp ℂ 2 mu2) :
    Bm hp hq G F = conj (Bm hp hq F G) := by
  have h1 := Complex.hasSum_conj'.2 (mehler_L2 hp hq F G)
  have h2 := mehler_L2 hp hq G F
  refine h2.unique (h1.congr_fun fun i ↦ ?_)
  dsimp only [Function.comp_apply, lam]
  simp only [map_mul, map_pow, Complex.conj_conj, Complex.conj_ofReal]
  ring

/-- Polarized `Bm_polyKernel` for `polyCross S (R + S)` at real `t ∈ (0, 1)`. -/
theorem hasSum_bivarKernel_polyCross_real {R S : Lp ℂ 2 mu2}
    (hR : ChargeOne R) (hS : ChargeOne S) {P Q : ℝ[X]} (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (hp : ‖polyKernel P (t : ℂ)‖ ≤ 1) (hq : ‖polyKernel Q (t : ℂ)‖ ≤ 1) :
    HasSum (fun j ↦ (bivarKernel P Q (polyCross S (R + S)) j : ℂ) * (t : ℂ) ^ (2 * j + 1))
      (Bm hp hq S (R + S) + Bm hp hq (R + S) S - Bm hp hq S S) := by
  have hz : ‖(t : ℂ)‖ ≤ 1 := by rw [Complex.norm_real, Real.norm_of_nonneg ht0]; exact ht1
  have hBRS := Bm_polyKernel (chargeOne_add hR hS) hP hQ hz hp hq
  have hBR := Bm_polyKernel hR hP hQ hz hp hq
  have hsR := hasSum_radialKernel_real
    (summable_abs_bivarKernel P Q hP hQ _ (summable_abs_energy R)) ht0 ht1
  have hsPC := hasSum_radialKernel_real
    (summable_abs_bivarKernel P Q hP hQ _ (summable_abs_polyCross S (R + S)).1) ht0 ht1
  have hsRS := hasSum_radialKernel_real
    (summable_abs_bivarKernel P Q hP hQ _ (summable_abs_energy (R + S))) ht0 ht1
  have hrad_add : radialKernel (bivarKernel P Q (energy R)) (t : ℂ) +
      radialKernel (bivarKernel P Q (polyCross S (R + S))) (t : ℂ) =
      radialKernel (bivarKernel P Q (energy (R + S))) (t : ℂ) := by
    refine (hsR.add hsPC).unique (hsRS.congr_fun fun j ↦ ?_)
    rw [bivarKernel_energy_add P Q hP hQ R S j]; push_cast; ring
  have hBm_alg : Bm hp hq (R + S) (R + S) - Bm hp hq R R =
      Bm hp hq S (R + S) + Bm hp hq (R + S) S - Bm hp hq S S := by
    simp only [Bm, map_add, inner_add_left, inner_add_right]
    ring
  have hval : radialKernel (bivarKernel P Q (polyCross S (R + S))) (t : ℂ) =
      Bm hp hq S (R + S) + Bm hp hq (R + S) S - Bm hp hq S S := by
    rw [← hBm_alg, hBRS, hBR, ← hrad_add]; ring
  rwa [← hval]

/-- Polarized `Bm_polyKernel` for `2 * symCross E U` at real `t ∈ (0, 1)`. -/
theorem hasSum_bivarKernel_two_symCross_real {E U : Lp ℂ 2 mu2}
    (hE : ChargeOne E) (hU : ChargeOne U) {P Q : ℝ[X]} (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (hp : ‖polyKernel P (t : ℂ)‖ ≤ 1) (hq : ‖polyKernel Q (t : ℂ)‖ ≤ 1) :
    (∀ j, bivarKernel P Q (energy (U + E)) j =
      bivarKernel P Q (energy U) j +
        bivarKernel P Q (fun nm ↦ 2 * symCross E U nm) j +
        bivarKernel P Q (energy E) j) ∧
    HasSum (fun j ↦ (bivarKernel P Q (fun nm ↦ 2 * symCross E U nm) j : ℂ) *
        (t : ℂ) ^ (2 * j + 1))
      (Bm hp hq E U + Bm hp hq U E) := by
  have hpc_eq : ∀ nm, polyCross E (U + E) nm = 2 * symCross E U nm + energy E nm := fun nm ↦ by
    have h1 := energy_add_eq_polyCross U E nm
    have h2 := energy_add_eq_polyCross (U + E) (-E) nm
    have hsum : (U + E) + (-E) = U := by abel
    rw [hsum] at h2
    have hnegE : energy (-E) nm = energy E nm := by
      unfold energy
      refine tsum_congr fun i ↦ ?_
      rw [inner_neg_right, norm_neg]
    have hnegSC : symCross (-E) U nm = -symCross E U nm := by
      unfold symCross
      have hpt : ∀ i : bideg ⁻¹' {nm},
          (conj ⟪hvec2 i, -E⟫_ℂ * ⟪hvec2 i, U⟫_ℂ).re =
            -(conj ⟪hvec2 i, E⟫_ℂ * ⟪hvec2 i, U⟫_ℂ).re := fun i ↦ by
        rw [inner_neg_right, map_neg, neg_mul, Complex.neg_re]
      simp_rw [hpt]
      exact tsum_neg
    unfold polyCross at h2
    rw [hnegE, hnegSC] at h2
    linarith
  have hs2 : Summable fun nm ↦ |2 * symCross E U nm| := by
    simpa only [abs_mul, Nat.abs_ofNat] using (summable_abs_symCross E U).1.mul_left 2
  have hbk_pc : ∀ j, bivarKernel P Q (polyCross E (U + E)) j =
      bivarKernel P Q (fun nm ↦ 2 * symCross E U nm) j + bivarKernel P Q (energy E) j := fun j ↦ by
    have hbd : ∀ {μ : ℕ × ℕ → ℝ}, Summable (fun p ↦ |μ p|) →
        Summable (fun p ↦ μ p * (termOf P Q p).coeff j) := fun {μ} hμ ↦
      Summable.of_norm (Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _)
        (fun p ↦ by
          rw [Real.norm_eq_abs, abs_mul]
          exact mul_le_of_le_one_right (abs_nonneg _)
            ((abs_coeff_le_l1 _ j).trans (l1_termOf_le_one hP hQ p))) hμ)
    unfold bivarKernel
    simp_rw [hpc_eq, add_mul]
    exact (hbd hs2).tsum_add (hbd (summable_abs_energy E))
  refine ⟨fun j ↦ by rw [bivarKernel_energy_add P Q hP hQ U E j, hbk_pc]; ring, ?_⟩
  have hPC := hasSum_bivarKernel_polyCross_real hU hE hP hQ ht0 ht1 hp hq
  have hz : ‖(t : ℂ)‖ ≤ 1 := by rw [Complex.norm_real, Real.norm_of_nonneg ht0]; exact ht1
  have hBE := Bm_polyKernel hE hP hQ hz hp hq
  have hsE := hasSum_radialKernel_real
    (summable_abs_bivarKernel P Q hP hQ _ (summable_abs_energy E)) ht0 ht1
  rw [← hBE] at hsE
  have hsub : HasSum
      (fun j ↦ (bivarKernel P Q (fun nm ↦ 2 * symCross E U nm) j : ℂ) * (t : ℂ) ^ (2 * j + 1))
      ((Bm hp hq E (U + E) + Bm hp hq (U + E) E - Bm hp hq E E) - Bm hp hq E E) :=
    (hPC.sub hsE).congr_fun fun j ↦ by rw [hbk_pc j]; push_cast; ring
  have hBm_eq : (Bm hp hq E (U + E) + Bm hp hq (U + E) E - Bm hp hq E E) - Bm hp hq E E =
      Bm hp hq E U + Bm hp hq U E := by
    simp only [Bm, map_add, inner_add_left, inner_add_right]
    ring
  rwa [hBm_eq] at hsub

private def pairMapSndCLM (a b c : ℝ) : (ℂ × ℂ) × (ℂ × ℂ) →L[ℝ] ℂ × ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun v ↦ HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2
      map_add' := fun _ _ ↦ by ext <;> simp [HardyReal.mulRc, HardyReal.mulSc] <;> ring
      map_smul' := fun _ _ ↦ by ext <;> simp [HardyReal.mulRc, HardyReal.mulSc] <;> ring }

private lemma measurePreserving_pairMap_snd {a b c : ℝ}
    (hk11 : 0 < HardyReal.k11 a b) (hkdet : 0 < HardyReal.kdet a b c) :
    MeasurePreserving (fun v : (ℂ × ℂ) × (ℂ × ℂ) ↦
      HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2) (mu2.prod mu2) mu2 := by
  let Φ := pairMapSndCLM a b c
  refine ⟨Φ.continuous.measurable, ?_⟩
  change (mu2.prod mu2).map Φ = mu2
  apply Measure.ext_of_charFunDual
  ext L
  rw [charFunDual_map, HardyReal.charFunDual_mu2prod, HardyReal.charFunDual_mu2]
  set L₁ : StrongDual ℝ ℂ := L.comp (.inl ℝ ℂ ℂ)
  set L₂ : StrongDual ℝ ℂ := L.comp (.inr ℝ ℂ ℂ)
  have hL : ∀ p : ℂ × ℂ, L p = L₁ p.1 + L₂ p.2 := fun p ↦ by
    conv_lhs => rw [show p = (p.1, 0) + (0, p.2) by ext <;> simp]
    rw [map_add]; rfl
  have e11 := HardyReal.s11_sq hk11
  have e22 := HardyReal.s22_sq hk11 hkdet
  have h1 := (HardyReal.s11_pos hk11).ne'
  have e21 : HardyReal.s11 a b * HardyReal.s21 a b c = HardyReal.k12 a b c := by
    rw [HardyReal.s21]; field_simp
  have e2122 : HardyReal.s21 a b c ^ 2 + HardyReal.s22 a b c ^ 2 = HardyReal.k22 b c := by
    rw [e22, HardyReal.s21, div_pow, e11]; field_simp; simp only [HardyReal.kdet]; ring
  have hid : ∀ x y : ℝ,
      (a * x + b * y) ^ 2 + (b * x + c * y) ^ 2 +
        (HardyReal.s11 a b * x + HardyReal.s21 a b c * y) ^ 2 +
        (HardyReal.s22 a b c * y) ^ 2 = x ^ 2 + y ^ 2 := fun x y ↦ by
    have key : (HardyReal.s11 a b * x + HardyReal.s21 a b c * y) ^ 2 +
        (HardyReal.s22 a b c * y) ^ 2 =
        HardyReal.k11 a b * x ^ 2 + 2 * HardyReal.k12 a b c * x * y +
          HardyReal.k22 b c * y ^ 2 := by
      linear_combination x ^ 2 * e11 + 2 * x * y * e21 + y ^ 2 * e2122
    have hpoly : (a * x + b * y) ^ 2 + (b * x + c * y) ^ 2 +
        (HardyReal.k11 a b * x ^ 2 + 2 * HardyReal.k12 a b c * x * y +
          HardyReal.k22 b c * y ^ 2) = x ^ 2 + y ^ 2 := by
      simp only [HardyReal.k11, HardyReal.k12, HardyReal.k22]; ring
    linarith
  have h1_id := hid (L₁ 1) (L₂ 1)
  have hI_id := hid (L₁ I) (L₂ I)
  have hq :
      HardyReal.Qform (((L.comp Φ).comp (.inl ℝ (ℂ × ℂ) (ℂ × ℂ))).comp (.inl ℝ ℂ ℂ)) +
        HardyReal.Qform (((L.comp Φ).comp (.inl ℝ (ℂ × ℂ) (ℂ × ℂ))).comp (.inr ℝ ℂ ℂ)) +
        HardyReal.Qform (((L.comp Φ).comp (.inr ℝ (ℂ × ℂ) (ℂ × ℂ))).comp (.inl ℝ ℂ ℂ)) +
        HardyReal.Qform (((L.comp Φ).comp (.inr ℝ (ℂ × ℂ) (ℂ × ℂ))).comp (.inr ℝ ℂ ℂ)) =
      HardyReal.Qform L₁ + HardyReal.Qform L₂ := by
    simp only [HardyReal.Qform, ContinuousLinearMap.comp_apply, ContinuousLinearMap.inl_apply,
      ContinuousLinearMap.inr_apply, Φ, pairMapSndCLM, LinearMap.coe_toContinuousLinearMap',
      LinearMap.coe_mk, AddHom.coe_mk, HardyReal.mulRc, HardyReal.mulSc, hL, Prod.mk_add_mk,
      Prod.fst_zero, Prod.snd_zero, mul_zero, add_zero, zero_add, map_zero,
      HardyReal.dual_ofReal_mul, HardyReal.dual_ofReal, mul_one]
    linarith [h1_id, hI_id]
  rw [hq]

/-- Real-`t` (`t ∈ (0, 1)`) Gaussian law swap for `Bm` on `smoothMap` without `L^∞` caps. -/
theorem Bm_smoothMap_eq_pairMap {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFL : MemLp F 2 mu2) (hGL : MemLp G 2 mu2)
    (hFsm : MemLp (smoothMap ct st se ce F) 2 mu2)
    (hGsm : MemLp (smoothMap ct st se ce G) 2 mu2)
    {ρ₁ ρ₂ : ℂ} (h₁ : ‖ρ₁‖ ≤ 1) (h₂ : ‖ρ₂‖ ≤ 1)
    {p q t : ℝ} (hρ₁ : ρ₁ = (p : ℂ)) (hρ₂ : ρ₂ = (q : ℂ))
    (ht0 : 0 < t) (ht1 : t < 1) (hp_t : |p| ≤ t) (hq_t : |q| ≤ t) :
    let m00 := m00Sym ct st se
    let m01 := m01Sym ct st se
    let m11 := m11Sym ct st se
    let a := m00 ^ 2 * p + m01 ^ 2 * q
    let b := m00 * m01 * p + m01 * m11 * q
    let c := m01 ^ 2 * p + m11 ^ 2 * q
    0 < HardyReal.k11 a b ∧ 0 < HardyReal.kdet a b c ∧
      Integrable (fun v : (ℂ × ℂ) × (ℂ × ℂ) ↦
        conj (F (uRot ct st v.1)) *
          G (uRot ct st (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2)))
        (mu2.prod mu2) ∧
      Bm h₁ h₂ (hFsm.toLp (smoothMap ct st se ce F))
        (hGsm.toLp (smoothMap ct st se ce G)) =
      ∫ v, conj (F (uRot ct st v.1)) *
        G (uRot ct st (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2))
        ∂(mu2.prod mu2) := by
  subst hρ₁ hρ₂
  let m00 := m00Sym ct st se; let m01 := m01Sym ct st se; let m11 := m11Sym ct st se
  let n00 := n00Sym st ce; let n01 := n01Sym ct st ce; let n11 := n11Sym ct ce
  obtain ⟨hM00, hM01, hM11⟩ := sym_mn_identities hd he
  let a := m00 ^ 2 * p + m01 ^ 2 * q
  let b := m00 * m01 * p + m01 * m11 * q
  let c := m01 ^ 2 * p + m11 ^ 2 * q
  have hK : ∀ x₁ x₂ : ℝ, (1 - t ^ 2) * (x₁ ^ 2 + x₂ ^ 2) ≤
      HardyReal.k11 a b * x₁ ^ 2 + 2 * HardyReal.k12 a b c * x₁ * x₂ +
        HardyReal.k22 b c * x₂ ^ 2 := fun x₁ x₂ ↦ by
    have := HardyReal.normR_le_gen hM00 hM01 hM11 hp_t hq_t x₁ x₂
    simp only [HardyReal.k11, HardyReal.k12, HardyReal.k22, a, b, c] at *; nlinarith
  have hk11 : 0 < HardyReal.k11 a b := by have := hK 1 0; nlinarith
  have hkdet : 0 < HardyReal.kdet a b c := by
    have h := hK (-HardyReal.k12 a b c) (HardyReal.k11 a b)
    have e : HardyReal.k11 a b * (-HardyReal.k12 a b c) ^ 2 +
        2 * HardyReal.k12 a b c * (-HardyReal.k12 a b c) * HardyReal.k11 a b +
        HardyReal.k22 b c * HardyReal.k11 a b ^ 2 =
        HardyReal.k11 a b * HardyReal.kdet a b c := by simp only [HardyReal.kdet]; ring
    rw [e] at h
    have hpos : 0 < (1 - t ^ 2) * ((-HardyReal.k12 a b c) ^ 2 + HardyReal.k11 a b ^ 2) := by
      have : 0 < 1 - t ^ 2 := by nlinarith
      positivity
    exact (pos_iff_pos_of_mul_pos (hpos.trans_le h)).1 hk11
  let Frot : ℂ × ℂ → ℂ := fun u ↦ F (uRot ct st u)
  let Grot : ℂ × ℂ → ℂ := fun u ↦ G (uRot ct st u)
  have hFrot_m : Measurable Frot := hFm.comp (by unfold uRot; fun_prop)
  have hGrot_m : Measurable Grot := hGm.comp (by unfold uRot; fun_prop)
  have hFrotL : MemLp Frot 2 mu2 := hFL.comp_measurePreserving (measurePreserving_uRot hd)
  have hGrotL : MemLp Grot 2 mu2 := hGL.comp_measurePreserving (measurePreserving_uRot hd)
  let hPair : (ℂ × ℂ) × (ℂ × ℂ) → ℂ := fun z ↦ conj (Frot z.1) * Grot z.2
  have hm_pair : Measurable hPair :=
    (Complex.continuous_conj.measurable.comp (hFrot_m.comp measurable_fst)).mul
      (hGrot_m.comp measurable_snd)
  have hint_pair : Integrable (fun v ↦ hPair (HardyReal.pairMap a b c v)) (mu2.prod mu2) := by
    have h1 : MemLp (fun v : (ℂ × ℂ) × (ℂ × ℂ) ↦ Frot v.1) 2 (mu2.prod mu2) :=
      hFrotL.comp_measurePreserving measurePreserving_fst
    have h2 : MemLp (fun v : (ℂ × ℂ) × (ℂ × ℂ) ↦
        Grot (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2)) 2 (mu2.prod mu2) :=
      hGrotL.comp_measurePreserving (measurePreserving_pairMap_snd hk11 hkdet)
    exact h1.star.integrable_mul h2
  have hp_le1 : |p| ≤ 1 := hp_t.trans ht1.le
  have hq_le1 : |q| ≤ 1 := hq_t.trans ht1.le
  have hlaw := HardyReal.law_swap_gen hM00 hM01 hM11 hp_le1 hq_le1 rfl rfl rfl hk11 hkdet
  have hint_map : Integrable hPair ((mu2.prod mu2).map (HardyReal.pairMap a b c)) :=
    (integrable_map_measure hm_pair.aestronglyMeasurable
      (HardyReal.pairMap a b c).continuous.measurable.aemeasurable).2 hint_pair
  have hint_mehler : Integrable
      (fun v ↦ hPair (HardyReal.mehlerPairGen m00 m01 m11 n00 n01 n11 p q v))
      (mu4.prod (mu2.prod mu2)) := by
    rw [← hlaw] at hint_map
    exact (integrable_map_measure hm_pair.aestronglyMeasurable
      (HardyReal.mehlerPairGen m00 m01 m11 n00 n01 n11 p q).continuous.measurable.aemeasurable).1
      hint_map
  refine ⟨hk11, hkdet, hint_pair, ?_⟩
  have hBm_int : Bm h₁ h₂ (hFsm.toLp (smoothMap ct st se ce F))
      (hGsm.toLp (smoothMap ct st se ce G)) =
      ∫ ω, conj (smoothMap ct st se ce F (Xof ω)) *
        smoothMap ct st se ce G (Yof (p : ℂ) (q : ℂ) ω) ∂mu4 := by
    rw [Bm_eq_integral]
    refine integral_congr_ae ?_
    filter_upwards [mp_X.quasiMeasurePreserving.ae_eq_comp hFsm.coeFn_toLp,
      (mp_Y h₁ h₂).quasiMeasurePreserving.ae_eq_comp hGsm.coeFn_toLp] with _ hx hy
    simp only [Function.comp_apply] at hx hy; rw [hx, hy]
  rw [hBm_int]
  have hsm_unfold : ∫ ω, conj (smoothMap ct st se ce F (Xof ω)) *
        smoothMap ct st se ce G (Yof (p : ℂ) (q : ℂ) ω) ∂mu4 =
      ∫ v, hPair (HardyReal.mehlerPairGen m00 m01 m11 n00 n01 n11 p q v)
        ∂(mu4.prod (mu2.prod mu2)) := by
    rw [integral_prod _ hint_mehler]
    congr 1; ext ω; symm
    simp only [hPair, Frot, Grot, HardyReal.mehlerPairGen, LinearMap.coe_toContinuousLinearMap',
      LinearMap.coe_mk, AddHom.coe_mk]
    rw [integral_prod_mul
      (fun Z ↦ conj (F (uRot ct st (smoothSym m00 m01 m11 n00 n01 n11 (Xof ω) Z))))
      (fun Z ↦ G (uRot ct st (smoothSym m00 m01 m11 n00 n01 n11 (Yof (p : ℂ) (q : ℂ) ω) Z))),
      integral_conj, ← smoothMap_eq_sym hd hFm (Xof ω),
      ← smoothMap_eq_sym hd hGm (Yof (p : ℂ) (q : ℂ) ω)]
  rw [hsm_unfold,
    ← integral_map
      (HardyReal.mehlerPairGen m00 m01 m11 n00 n01 n11 p q).continuous.measurable.aemeasurable
      hm_pair.aestronglyMeasurable,
    hlaw,
    integral_map (HardyReal.pairMap a b c).continuous.measurable.aemeasurable
      hm_pair.aestronglyMeasurable]
  rfl

private lemma contractive2_Rre {a b c : ℝ}
    (hk11 : 0 < HardyReal.k11 a b) (hkdet : 0 < HardyReal.kdet a b c) :
    Contractive2 (HardyReal.Rre a b c) := by
  unfold Contractive2 HardyReal.Rre
  dsimp only
  have hw : ‖conj (a : ℂ) * (b : ℂ) + conj (b : ℂ) * (c : ℂ)‖ ^ 2 = (a * b + b * c) ^ 2 := by
    have h1 : conj (a : ℂ) * (b : ℂ) + conj (b : ℂ) * (c : ℂ) = ((a * b + b * c : ℝ) : ℂ) := by
      simp [Complex.conj_ofReal]
    rw [h1, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  rw [hw]
  simp only [Complex.norm_real, Real.norm_eq_abs, sq_abs]
  refine ⟨by unfold HardyReal.k11 at hk11; linarith, ?_⟩
  unfold HardyReal.kdet HardyReal.k11 HardyReal.k22 HardyReal.k12 at hkdet
  linarith

private lemma admissible22_one_of_k11_kdet {a b c : ℝ}
    (hk11 : 0 < HardyReal.k11 a b) (hkdet : 0 < HardyReal.kdet a b c) :
    Admissible22 1 (HardyReal.Rre a b c) := by
  have hk11' : 0 < HardyReal.k11 (-a) (-b) := by
    simpa [HardyReal.k11] using hk11
  have hkdet' : 0 < HardyReal.kdet (-a) (-b) (-c) := by
    simpa [HardyReal.kdet, HardyReal.k11, HardyReal.k22, HardyReal.k12] using hkdet
  unfold Admissible22
  simp only [sub_self, Complex.ofReal_zero, Complex.ofReal_one, zero_add, zero_sub, one_mul]
  refine ⟨contractive2_Rre hk11 hkdet, ?_⟩
  simpa [HardyReal.Rre] using contractive2_Rre hk11' hkdet'

private lemma integral_pair_eq_kHol_of_integrable {a b c : ℝ}
    (h : 0 < HardyReal.k11 a b) (hd : 0 < HardyReal.kdet a b c)
    {f : (ℂ × ℂ) × (ℂ × ℂ) → ℂ} (hf : Measurable f)
    (hint_k : Integrable (fun q : Pt8 ↦
      f (toC2 q.1.1 q.1.2, toC2 q.2.1 q.2.2) *
        kHol (HardyReal.Rre a b c) q.1.1 q.1.2 q.2.1 q.2.2)) :
    ∫ u, (∫ w, f (u, HardyReal.mulRc a b c u + HardyReal.mulSc a b c w) ∂mu2) ∂mu2 =
      ∫ q : Pt8, f (toC2 q.1.1 q.1.2, toC2 q.2.1 q.2.2) *
        kHol (HardyReal.Rre a b c) q.1.1 q.1.2 q.2.1 q.2.2 := by
  have hRc : Measurable (HardyReal.mulRc a b c) := by unfold HardyReal.mulRc; fun_prop
  have hSc : Measurable (HardyReal.mulSc a b c) := by unfold HardyReal.mulSc; fun_prop
  have hF2 : Measurable fun z : (ℂ × ℂ) × (ℂ × ℂ) ↦
      f (z.1, HardyReal.mulRc a b c z.1 + HardyReal.mulSc a b c z.2) :=
    hf.comp (measurable_fst.prodMk ((hRc.comp measurable_fst).add (hSc.comp measurable_snd)))
  have inner : ∀ p : HardyReal.Pt4,
      ∫ w, f (toC2 p.1 p.2,
          HardyReal.mulRc a b c (toC2 p.1 p.2) + HardyReal.mulSc a b c w) ∂mu2 =
        (((HardyReal.s11 a b * HardyReal.s22 a b c) ^ 2)⁻¹ : ℝ) *
          ∫ s : HardyReal.Pt4,
            (HardyReal.psi (HardyReal.solve4 a b c (s - HardyReal.mulR4 a b c p)) : ℂ) *
              f (toC2 p.1 p.2, toC2 s.1 s.2) := by
    intro p
    rw [HardyReal.integral_mu2_eq
      (g := fun w ↦ f (toC2 p.1 p.2,
        HardyReal.mulRc a b c (toC2 p.1 p.2) + HardyReal.mulSc a b c w))
      ((hf.comp (measurable_const.prodMk (measurable_const.add hSc))).aestronglyMeasurable)]
    simp only [HardyReal.toC2_affine]
    exact HardyReal.integral_subst4 h hd p (g := fun s ↦ f (toC2 p.1 p.2, toC2 s.1 s.2))
      (hf.comp (measurable_const.prodMk (by unfold toC2; fun_prop)))
  have houter : AEStronglyMeasurable
      (fun u ↦ ∫ w, f (u, HardyReal.mulRc a b c u + HardyReal.mulSc a b c w) ∂mu2) mu2 :=
    (StronglyMeasurable.integral_prod_right' hF2.stronglyMeasurable).aestronglyMeasurable
  rw [HardyReal.integral_mu2_eq houter]
  have hint_prod : Integrable
      (fun q : HardyReal.Pt4 × HardyReal.Pt4 ↦ (HardyReal.dens a b c q : ℂ) *
        f (toC2 q.1.1 q.1.2, toC2 q.2.1 q.2.2))
      ((volume : Measure HardyReal.Pt4).prod volume) := by
    rw [Measure.volume_eq_prod] at hint_k
    refine hint_k.congr (Filter.Eventually.of_forall fun q ↦ ?_)
    dsimp only
    rw [HardyReal.kHol_real h hd q.1 q.2, HardyReal.dens, mul_comm]
  have hR : ∫ q : Pt8, f (toC2 q.1.1 q.1.2, toC2 q.2.1 q.2.2) *
        kHol (HardyReal.Rre a b c) q.1.1 q.1.2 q.2.1 q.2.2 =
      ∫ q : HardyReal.Pt4 × HardyReal.Pt4, (HardyReal.dens a b c q : ℂ) *
        f (toC2 q.1.1 q.1.2, toC2 q.2.1 q.2.2) ∂(volume.prod volume) := by
    rw [← Measure.volume_eq_prod]; congr 1; ext q
    rw [HardyReal.kHol_real h hd q.1 q.2, HardyReal.dens, mul_comm]
  rw [hR, integral_prod _ hint_prod]; congr 1; ext p
  rw [inner p, ← mul_assoc, ← MeasureTheory.integral_const_mul]; congr 1; ext s
  simp only [HardyReal.dens, HardyReal.psi]; push_cast; ring

/-- Real-`t` (`t ∈ (0, 1)`) identification of `Bm` on `smoothMap` with `HholPair` (`k = 3`),
requiring only `F, G ∈ L²(mu2)`. -/
theorem Bm_smoothMap_eq_HholPair {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFL : MemLp F 2 mu2) (hGL : MemLp G 2 mu2)
    (hFsm : MemLp (smoothMap ct st se ce F) 2 mu2)
    (hGsm : MemLp (smoothMap ct st se ce G) 2 mu2)
    {P Q : ℝ[X]} (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1)
    (hp : ‖polyKernel P (t : ℂ)‖ ≤ 1) (hq : ‖polyKernel Q (t : ℂ)‖ ≤ 1) :
    Bm hp hq (hFsm.toLp (smoothMap ct st se ce F)) (hGsm.toLp (smoothMap ct st se ce G)) =
      HholPair (fun u ↦ F (uRot ct st u)) (fun u ↦ G (uRot ct st u))
        (RtGen (m00Sym ct st se) (m01Sym ct st se) (m11Sym ct st se) P Q (t : ℂ)) := by
  have hp_t : |t * P.eval (t ^ 2)| ≤ t := HardyReal.abs_mul_eval_le hP ht0.le ht1.le
  have hq_t : |t * Q.eval (t ^ 2)| ≤ t := HardyReal.abs_mul_eval_le hQ ht0.le ht1.le
  obtain ⟨hk11, hkdet, hint_pair, hpair⟩ :=
    Bm_smoothMap_eq_pairMap hd he hFm hGm hFL hGL hFsm hGsm hp hq
      (HardyReal.polyKernel_real P ht0.le) (HardyReal.polyKernel_real Q ht0.le)
      ht0 ht1 hp_t hq_t
  rw [hpair, integral_prod _ hint_pair]
  let Frot : ℂ × ℂ → ℂ := fun u ↦ F (uRot ct st u)
  let Grot : ℂ × ℂ → ℂ := fun u ↦ G (uRot ct st u)
  have hFrot_m : Measurable Frot := hFm.comp (by unfold uRot; fun_prop)
  have hGrot_m : Measurable Grot := hGm.comp (by unfold uRot; fun_prop)
  have hFrot_i : Integrable (fun u ↦ ‖Frot u‖ ^ 2) (muAlpha2 1 1) := by
    rw [muAlpha2_one_one]
    exact (hFL.comp_measurePreserving (measurePreserving_uRot hd)).integrable_norm_pow (by norm_num)
  have hGrot_i : Integrable (fun u ↦ ‖Grot u‖ ^ 2) (muAlpha2 1 1) := by
    rw [muAlpha2_one_one]
    exact (hGL.comp_measurePreserving (measurePreserving_uRot hd)).integrable_norm_pow (by norm_num)
  have hint_k := integrable_HholPair_weighted zero_lt_one one_lt_two
    (admissible22_one_of_k11_kdet hk11 hkdet) hFrot_m hGrot_m hFrot_i hGrot_i
  have hm_pair : Measurable fun z : (ℂ × ℂ) × (ℂ × ℂ) ↦ conj (Frot z.1) * Grot z.2 :=
    (Complex.continuous_conj.measurable.comp (hFrot_m.comp measurable_fst)).mul
      (hGrot_m.comp measurable_snd)
  rw [integral_pair_eq_kHol_of_integrable hk11 hkdet hm_pair hint_k, RtGen_real]; rfl

/-- Unsmoothed (`ct = 1, st = 0, se = 1, ce = 0`) specialization of `Bm_smoothMap_eq_HholPair`. -/
theorem Bm_eq_HholPair_unsmoothed {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFL : MemLp F 2 mu2) (hGL : MemLp G 2 mu2)
    {P Q : ℝ[X]} (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1)
    (hp : ‖polyKernel P (t : ℂ)‖ ≤ 1) (hq : ‖polyKernel Q (t : ℂ)‖ ≤ 1) :
    Bm hp hq (hFL.toLp F) (hGL.toLp G) = HholPair F G (RtGen 1 0 1 P Q (t : ℂ)) := by
  have hd : (1 : ℝ) ^ 2 + 0 ^ 2 = 1 := by norm_num
  have he : (1 : ℝ) ^ 2 + 0 ^ 2 = 1 := by norm_num
  have hsm : ∀ H : ℂ × ℂ → ℂ, smoothMap 1 0 1 0 H = H := fun H ↦ by
    funext x; unfold smoothMap
    have hz : ∀ z : ℂ × ℂ, H (smoothEff 1 0 1 0 x z) = H x := fun z ↦ by
      congr 1; ext <;> simp [smoothEff]
    simp_rw [hz]
    rw [MeasureTheory.integral_const, probReal_univ, one_smul]
  have hu : ∀ H : ℂ × ℂ → ℂ, (fun u ↦ H (uRot 1 0 u)) = H := fun H ↦ by
    funext u; congr 1; ext <;> simp [uRot]
  have hFsm : MemLp (smoothMap 1 0 1 0 F) 2 mu2 := by rwa [hsm F]
  have hGsm : MemLp (smoothMap 1 0 1 0 G) 2 mu2 := by rwa [hsm G]
  have h0 := Bm_smoothMap_eq_HholPair hd he hFm hGm hFL hGL hFsm hGsm hP hQ ht0 ht1 hp hq
  have hLp : ∀ (H' H : ℂ × ℂ → ℂ) (hH' : MemLp H' 2 mu2) (hH : MemLp H 2 mu2),
      H' = H → hH'.toLp H' = hH.toLp H := by rintro _ _ _ _ rfl; rfl
  rw [hLp _ _ hFsm hFL (hsm F), hLp _ _ hGsm hGL (hsm G), hu F, hu G] at h0
  simpa only [m00Sym, m01Sym, m11Sym, one_pow, zero_pow two_ne_zero, mul_zero, add_zero,
    zero_add, sub_self, mul_one] using h0

/-! #### 2D Haar scaling on `ℝ × ℝ` and real-`t` bridges for `Hhol21`, `Hhol1`, `wick1Pair` -/

private lemma integral_gaussC_eq_phi2 {g : ℂ → ℂ} (hg : AEStronglyMeasurable g gaussC) :
    ∫ z, g z ∂gaussC = ∫ r : ℝ × ℝ, (HardyReal.phi2 r : ℂ) * g (toC' r) := by
  rw [← muAlpha_one] at hg ⊢
  rw [integral_muAlpha_eq_phi1 hg]
  refine integral_congr_ae (Filter.Eventually.of_forall fun r ↦ ?_)
  dsimp only
  rw [Complex.real_smul]
  congr 2
  rw [phi1_sq (by norm_num), HardyReal.phi2, gaussianPDFReal_mul]
  simp only [Gauss2.gR]
  congr 1
  · ring
  · congr 1; ring

private lemma integral_subst2_real {σ : ℝ} (hσ : 0 < σ) (μ : ℝ × ℝ)
    {g : ℝ × ℝ → ℂ} (hg : Measurable g) :
    ∫ r : ℝ × ℝ, (HardyReal.phi2 r : ℂ) * g (μ.1 + σ * r.1, μ.2 + σ * r.2) =
      ((σ ^ 2)⁻¹ : ℝ) *
        ∫ y : ℝ × ℝ, (HardyReal.phi2 ((y.1 - μ.1) / σ, (y.2 - μ.2) / σ) : ℂ) * g y := by
  let L1 : ℝ →ₗ[ℝ] ℝ := σ • LinearMap.id
  let L2 : (ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ) := L1.prodMap L1
  have hdet1 : LinearMap.det L1 = σ := by
    dsimp only [L1]
    rw [LinearMap.det_smul, Module.finrank_self, pow_one, LinearMap.det_id, mul_one]
  have hdet2 : LinearMap.det L2 = σ ^ 2 := by
    dsimp only [L2]; rw [LinearMap.det_prodMap, hdet1, sq]
  have hpos : 0 < σ ^ 2 := sq_pos_of_pos hσ
  have hdet_ne : LinearMap.det L2 ≠ 0 := by rw [hdet2]; exact hpos.ne'
  let G : ℝ × ℝ → ℂ := fun v ↦
    (HardyReal.phi2 (v.1 / σ, v.2 / σ) : ℂ) * g (μ.1 + v.1, μ.2 + v.2)
  have e1 : (fun r : ℝ × ℝ ↦ (HardyReal.phi2 r : ℂ) * g (μ.1 + σ * r.1, μ.2 + σ * r.2)) =
      fun r ↦ G (L2 r) := by
    ext r
    dsimp only [G, L2, L1, LinearMap.prodMap_apply, LinearMap.smul_apply, LinearMap.id_apply,
      smul_eq_mul]
    rw [mul_div_cancel_left₀ _ hσ.ne', mul_div_cancel_left₀ _ hσ.ne']
  have hmL : Measurable L2 := L2.continuous_of_finiteDimensional.measurable
  have hGm : AEStronglyMeasurable G (Measure.map L2 volume) :=
    ((HardyReal.measurable_phi2.comp (by fun_prop)).complex_ofReal.mul
      (hg.comp (by fun_prop))).aestronglyMeasurable
  have hmap := Measure.map_linearMap_addHaar_eq_smul_addHaar (volume : Measure (ℝ × ℝ)) hdet_ne
  have e2 : ∫ r, G (L2 r) = ((σ ^ 2)⁻¹ : ℝ) * ∫ v, G v := by
    rw [← integral_map hmL.aemeasurable hGm, hmap, MeasureTheory.integral_smul_measure, hdet2,
      ENNReal.toReal_ofReal (abs_nonneg _), abs_of_pos (inv_pos.2 hpos), Complex.real_smul]
  rw [e1, e2]
  refine congrArg (_ * ·) ?_
  rw [← integral_add_right_eq_self (μ := volume)
    (fun y : ℝ × ℝ ↦ (HardyReal.phi2 ((y.1 - μ.1) / σ, (y.2 - μ.2) / σ) : ℂ) * g y) μ]
  refine congrArg (integral _) ?_
  ext v
  dsimp only [G]
  have hvp : (μ.1 + v.1, μ.2 + v.2) = v + μ := by ext <;> simp [add_comm]
  rw [show (v + μ).1 - μ.1 = v.1 by simp, show (v + μ).2 - μ.2 = v.2 by simp, hvp]

private lemma map_linear_mu2_gaussC {α β σ : ℝ} (hσ : 0 < σ) (hab : α ^ 2 + β ^ 2 = σ ^ 2) :
    mu2.map (fun w : ℂ × ℂ ↦ (α : ℂ) * w.1 + (β : ℂ) * w.2) =
      gaussC.map (fun z : ℂ ↦ (σ : ℂ) * z) := by
  let a' := α / σ; let b' := β / σ
  have hab' : a' ^ 2 + b' ^ 2 = 1 := by
    dsimp only [a', b']; field_simp [hσ.ne']; exact hab
  have horth := map_orth_mu2 hab'
  have hfst : mu2.map (Prod.fst : ℂ × ℂ → ℂ) = gaussC := by
    simp [mu2]
  let orth : ℂ × ℂ → ℂ × ℂ :=
    fun w ↦ ((a' : ℂ) * w.1 + (b' : ℂ) * w.2, -(b' : ℂ) * w.1 + (a' : ℂ) * w.2)
  let mulσ : ℂ → ℂ := fun z ↦ (σ : ℂ) * z
  have horth_m : Measurable orth := by unfold orth; fun_prop
  have hmulσ_m : Measurable mulσ := measurable_const.mul measurable_id
  have hcomp : (fun w : ℂ × ℂ ↦ (α : ℂ) * w.1 + (β : ℂ) * w.2) =
      mulσ ∘ Prod.fst ∘ orth := by
    funext w
    have hσC : (σ : ℂ) ≠ 0 := by exact_mod_cast hσ.ne'
    dsimp only [Function.comp_apply, mulσ, orth, a', b']
    push_cast; field_simp [hσC]
  change mu2.map (fun w : ℂ × ℂ ↦ (α : ℂ) * w.1 + (β : ℂ) * w.2) = gaussC.map mulσ
  rw [hcomp, ← Measure.map_map hmulσ_m (measurable_fst.comp horth_m),
    ← Measure.map_map measurable_fst horth_m, horth, hfst]

private lemma kHol1_real {a : ℝ} (ha : a ^ 2 < 1) (x y : ℝ × ℝ) :
    kHol1 (a : ℂ) x y =
      ((HardyReal.phi2 x *
          HardyReal.phi2 ((y.1 - a * x.1) / √(1 - a ^ 2), (y.2 - a * x.2) / √(1 - a ^ 2)) /
          (1 - a ^ 2) : ℝ) : ℂ) := by
  have hd : 0 < 1 - a ^ 2 := sub_pos.2 ha
  have hσ2 : √(1 - a ^ 2) ^ 2 = 1 - a ^ 2 := Real.sq_sqrt hd.le
  have hq : ∀ u v : ℝ,
      -(u ^ 2 / 2) - ((v - a * u) / √(1 - a ^ 2)) ^ 2 / 2 =
        -((1 - a ^ 2)⁻¹ * (u ^ 2 + v ^ 2) / 2) + (a * (1 - a ^ 2)⁻¹) * (u * v) := fun u v ↦ by
    rw [div_pow, hσ2]; field_simp [hd.ne']; ring
  have hexp : kExp1 (a : ℂ) x.1 y.1 + kExp1 (a : ℂ) x.2 y.2 =
      (((-(x.1 ^ 2 + x.2 ^ 2) / 2) +
        (-(((y.1 - a * x.1) / √(1 - a ^ 2)) ^ 2 +
            ((y.2 - a * x.2) / √(1 - a ^ 2)) ^ 2) / 2) : ℝ) : ℂ) := by
    have h1 := hq x.1 y.1; have h2 := hq x.2 y.2
    simp only [kExp1, A1, C1]
    have h3 : -((1 - a ^ 2)⁻¹ * (x.1 ^ 2 + y.1 ^ 2) / 2) + a * (1 - a ^ 2)⁻¹ * (x.1 * y.1) +
        (-((1 - a ^ 2)⁻¹ * (x.2 ^ 2 + y.2 ^ 2) / 2) + a * (1 - a ^ 2)⁻¹ * (x.2 * y.2)) =
        -(x.1 ^ 2 + x.2 ^ 2) / 2 +
          (-(((y.1 - a * x.1) / √(1 - a ^ 2)) ^ 2 +
              ((y.2 - a * x.2) / √(1 - a ^ 2)) ^ 2) / 2) := by linarith
    rw [← h3]; push_cast; ring
  rw [kHol1, hexp, HardyReal.phi2_eq, HardyReal.phi2_eq]
  have hd_sub : ((1 : ℂ) - (a : ℂ) ^ 2) = ((1 - a ^ 2 : ℝ) : ℂ) := by push_cast; ring
  rw [hd_sub, ← Complex.ofReal_exp, ← Complex.ofReal_inv, ← Complex.ofReal_inv,
    ← Complex.ofReal_mul, ← Complex.ofReal_mul]
  congr 1
  rw [Real.exp_add, div_eq_mul_inv]
  ring

/-- 1D real Mehler identification with `Hhol1 f g (a : ℂ)` for `|a| < 1` and `f, g ∈ L²(gaussC)`. -/
theorem integral_mehler1_eq_Hhol1 {a : ℝ} (ha : |a| < 1)
    {f g : ℂ → ℂ} (hfm : Measurable f) (hgm : Measurable g)
    (hfL : MemLp f 2 gaussC) (hgL : MemLp g 2 gaussC) :
    ∫ u : ℂ × ℂ, conj (f u.1) * g ((a : ℂ) * u.1 + (√(1 - a ^ 2) : ℂ) * u.2) ∂mu2 =
      Hhol1 f g (a : ℂ) := by
  have ha2 : a ^ 2 < 1 := by rw [← sq_abs]; exact (sq_lt_one_iff₀ (abs_nonneg a)).2 ha
  have hd : 0 < 1 - a ^ 2 := sub_pos.2 ha2
  let σ := √(1 - a ^ 2)
  have hσ : 0 < σ := Real.sqrt_pos.2 hd
  have hσ2 : σ ^ 2 = 1 - a ^ 2 := Real.sq_sqrt hd.le
  have hadm1 : Admissible1 1 (a : ℂ) := by
    unfold Admissible1
    simp only [sub_self, Complex.ofReal_zero, Complex.ofReal_one, zero_add, zero_sub, one_mul,
      norm_neg, Complex.norm_real, Real.norm_eq_abs]
    exact ⟨ha, ha⟩
  have hfi : Integrable (fun z ↦ ‖f z‖ ^ 2) (muAlpha 1) := by
    rw [muAlpha_one]; exact hfL.integrable_norm_pow (by norm_num)
  have hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha 1) := by
    rw [muAlpha_one]; exact hgL.integrable_norm_pow (by norm_num)
  have hint_H := integrable_Hhol1 zero_lt_one hadm1 hfm hgm hfi hgi
  have ha_le1 : ‖(a : ℂ)‖ ≤ 1 := by
    rw [Complex.norm_real, Real.norm_eq_abs]; exact ha.le
  have hsig_eq : sig (a : ℂ) = (σ : ℂ) := by
    simp [sig, σ, Complex.norm_real, sq_abs]
  have hmp_mY : MeasurePreserving (fun u : ℂ × ℂ ↦ (a : ℂ) * u.1 + (σ : ℂ) * u.2) mu2 gaussC := by
    refine ⟨by fun_prop, ?_⟩
    have := map_mehlerY ha_le1
    rwa [hsig_eq] at this
  have hint_mu2 : Integrable
      (fun u : ℂ × ℂ ↦ conj (f u.1) * g ((a : ℂ) * u.1 + (σ : ℂ) * u.2)) mu2 :=
    (hfL.comp_measurePreserving measurePreserving_fst).star.integrable_mul
      (hgL.comp_measurePreserving hmp_mY)
  rw [show mu2 = gaussC.prod gaussC from rfl, integral_prod _ hint_mu2]
  have hm_aff : Measurable (fun p : ℂ × ℂ ↦ (a : ℂ) * p.1 + (σ : ℂ) * p.2) := by fun_prop
  have houter_m : AEStronglyMeasurable
      (fun z₁ ↦ ∫ z₂, conj (f z₁) * g ((a : ℂ) * z₁ + (σ : ℂ) * z₂) ∂gaussC) gaussC :=
    ((Complex.continuous_conj.measurable.comp (hfm.comp measurable_fst)).mul
      (hgm.comp hm_aff)).stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
  rw [integral_gaussC_eq_phi2 houter_m]
  have hinner : ∀ x : ℝ × ℝ,
      ∫ z₂, conj (f (toC' x)) * g ((a : ℂ) * toC' x + (σ : ℂ) * z₂) ∂gaussC =
        ((1 - a ^ 2)⁻¹ : ℝ) *
          ∫ y : ℝ × ℝ,
            (HardyReal.phi2 ((y.1 - a * x.1) / σ, (y.2 - a * x.2) / σ) : ℂ) *
              (conj (f (toC' x)) * g (toC' y)) := by
    intro x
    have hm_aff1 : Measurable (fun z₂ : ℂ ↦ (a : ℂ) * toC' x + (σ : ℂ) * z₂) := by fun_prop
    rw [integral_gaussC_eq_phi2
      (g := fun z₂ ↦ conj (f (toC' x)) * g ((a : ℂ) * toC' x + (σ : ℂ) * z₂))
      ((measurable_const.mul (hgm.comp hm_aff1)).aestronglyMeasurable)]
    have hto : ∀ r : ℝ × ℝ, (a : ℂ) * toC' x + (σ : ℂ) * toC' r =
        toC' (a * x.1 + σ * r.1, a * x.2 + σ * r.2) := fun r ↦ by
      simp only [toC']; push_cast; ring
    simp_rw [hto]
    have hs := integral_subst2_real hσ (a * x.1, a * x.2)
      (g := fun y ↦ conj (f (toC' x)) * g (toC' y))
      (measurable_const.mul (hgm.comp measurable_toC'))
    dsimp only at hs
    rwa [hσ2] at hs
  simp_rw [hinner]
  have hint_prod : Integrable
      (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
        conj (f (toC' q.1)) * g (toC' q.2) * kHol1 (a : ℂ) q.1 q.2)
      ((volume : Measure (ℝ × ℝ)).prod volume) := by
    rwa [← Measure.volume_eq_prod]
  have hH_eq : Hhol1 f g (a : ℂ) =
      ∫ x : ℝ × ℝ, ∫ y : ℝ × ℝ,
        conj (f (toC' x)) * g (toC' y) * kHol1 (a : ℂ) x y := by
    unfold Hhol1
    rw [Measure.volume_eq_prod, integral_prod _ hint_prod]
  rw [hH_eq]
  congr 1; ext x
  rw [← mul_assoc, ← MeasureTheory.integral_const_mul]
  congr 1; ext y
  rw [kHol1_real ha2 x y]
  dsimp only [σ]
  push_cast; ring

private lemma kHol21_real {xr yr : ℝ} (hd : 0 < 1 - xr ^ 2 - yr ^ 2)
    (p : HardyReal.Pt4) (y : ℝ × ℝ) :
    kHol21 ((xr : ℂ), (yr : ℂ)) p.1 p.2 y =
      ((HardyReal.psi p *
          HardyReal.phi2
            ((y.1 - (xr * p.1.1 + yr * p.1.2)) / √(1 - xr ^ 2 - yr ^ 2),
             (y.2 - (xr * p.2.1 + yr * p.2.2)) / √(1 - xr ^ 2 - yr ^ 2)) /
          (1 - xr ^ 2 - yr ^ 2) : ℝ) : ℂ) := by
  let d := 1 - xr ^ 2 - yr ^ 2
  have hσ2 : √d ^ 2 = d := Real.sq_sqrt hd.le
  have hdet : detIm21 ((xr : ℂ), (yr : ℂ)) = (d : ℂ) := by
    simp only [detIm21, d]; push_cast; ring
  have hq : ∀ (x : ℝ × ℝ) (v : ℝ),
      -(x.1 ^ 2 + x.2 ^ 2) / 2 - ((v - (xr * x.1 + yr * x.2)) / √d) ^ 2 / 2 =
        -(((1 - yr ^ 2) / d) * x.1 * x.1 + ((xr * yr) / d) * (x.1 * x.2 + x.2 * x.1) +
            ((1 - xr ^ 2) / d) * x.2 * x.2) / 2 -
          d⁻¹ * v ^ 2 / 2 + ((xr / d) * x.1 + (yr / d) * x.2) * v := fun x v ↦ by
    rw [div_pow, hσ2]; dsimp only [d]; field_simp [hd.ne']; ring
  have hexp : kExp21 ((xr : ℂ), (yr : ℂ)) p.1 y.1 + kExp21 ((xr : ℂ), (yr : ℂ)) p.2 y.2 =
      (((-(p.1.1 ^ 2 + p.1.2 ^ 2) / 2 + -(p.2.1 ^ 2 + p.2.2 ^ 2) / 2) +
        (-(((y.1 - (xr * p.1.1 + yr * p.1.2)) / √d) ^ 2 +
            ((y.2 - (xr * p.2.1 + yr * p.2.2)) / √d) ^ 2) / 2) : ℝ) : ℂ) := by
    have h1 := hq p.1 y.1; have h2 := hq p.2 y.2
    simp only [kExp21, Amat21, C21, D21, Sym2C.form, hdet]
    have h3 :
        (-(((1 - yr ^ 2) / d) * p.1.1 * p.1.1 +
              ((xr * yr) / d) * (p.1.1 * p.1.2 + p.1.2 * p.1.1) +
              ((1 - xr ^ 2) / d) * p.1.2 * p.1.2) / 2 -
            d⁻¹ * y.1 ^ 2 / 2 + ((xr / d) * p.1.1 + (yr / d) * p.1.2) * y.1) +
          (-(((1 - yr ^ 2) / d) * p.2.1 * p.2.1 +
              ((xr * yr) / d) * (p.2.1 * p.2.2 + p.2.2 * p.2.1) +
              ((1 - xr ^ 2) / d) * p.2.2 * p.2.2) / 2 -
            d⁻¹ * y.2 ^ 2 / 2 + ((xr / d) * p.2.1 + (yr / d) * p.2.2) * y.2) =
        (-(p.1.1 ^ 2 + p.1.2 ^ 2) / 2 + -(p.2.1 ^ 2 + p.2.2 ^ 2) / 2) +
          (-(((y.1 - (xr * p.1.1 + yr * p.1.2)) / √d) ^ 2 +
              ((y.2 - (xr * p.2.1 + yr * p.2.2)) / √d) ^ 2) / 2) := by linarith
    rw [← h3]; push_cast; ring
  rw [kHol21, hdet, hexp, HardyReal.psi, HardyReal.phi2_eq, HardyReal.phi2_eq, HardyReal.phi2_eq,
    ← Complex.ofReal_exp, ← Complex.ofReal_inv, ← Complex.ofReal_inv,
    ← Complex.ofReal_mul, ← Complex.ofReal_mul]
  dsimp only [d]
  congr 1
  rw [Real.exp_add, Real.exp_add, div_eq_mul_inv]
  ring

private lemma admissible21_one_of_pos {xr yr : ℝ} (hd : 0 < 1 - xr ^ 2 - yr ^ 2) :
    Admissible21 1 ((xr : ℂ), (yr : ℂ)) := by
  unfold Admissible21
  dsimp only
  simp only [sub_self, zero_pow two_ne_zero, sub_zero, Complex.ofReal_one, one_mul,
    Complex.norm_real, Real.norm_eq_abs, sq_abs, mul_zero, zero_mul, add_zero]
  have hzc : -(conj (xr : ℂ) * (yr : ℂ)) = ((-(xr * yr) : ℝ) : ℂ) := by simp
  rw [hzc, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  refine ⟨hd, mul_pos hd (by nlinarith [sq_nonneg yr]), ?_⟩
  have hid : (1 - xr ^ 2 - yr ^ 2) * (1 - xr ^ 2) * (1 - yr ^ 2) -
      (1 - xr ^ 2 - yr ^ 2) * (-(xr * yr)) ^ 2 = (1 - xr ^ 2 - yr ^ 2) ^ 2 := by ring
  rw [hid]
  exact sq_pos_of_pos hd

private lemma uRot_mulSc_norm_sq {ct st a b c : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (hk11 : 0 < HardyReal.k11 a b) (hkdet : 0 < HardyReal.kdet a b c) :
    (ct * HardyReal.s11 a b + st * HardyReal.s21 a b c) ^ 2 +
      (st * HardyReal.s22 a b c) ^ 2 =
        1 - (ct * a + st * b) ^ 2 - (ct * b + st * c) ^ 2 ∧
    0 < 1 - (ct * a + st * b) ^ 2 - (ct * b + st * c) ^ 2 := by
  have e11 := HardyReal.s11_sq hk11
  have e22 := HardyReal.s22_sq hk11 hkdet
  have h1 := (HardyReal.s11_pos hk11).ne'
  have e21 : HardyReal.s11 a b * HardyReal.s21 a b c = HardyReal.k12 a b c := by
    rw [HardyReal.s21]; field_simp
  have e2122 : HardyReal.s21 a b c ^ 2 + HardyReal.s22 a b c ^ 2 = HardyReal.k22 b c := by
    rw [e22, HardyReal.s21, div_pow, e11]; field_simp; simp only [HardyReal.kdet]; ring
  have hsq : (ct * HardyReal.s11 a b + st * HardyReal.s21 a b c) ^ 2 +
      (st * HardyReal.s22 a b c) ^ 2 =
        1 - (ct * a + st * b) ^ 2 - (ct * b + st * c) ^ 2 := by
    have key : (ct * HardyReal.s11 a b + st * HardyReal.s21 a b c) ^ 2 +
        (st * HardyReal.s22 a b c) ^ 2 =
        HardyReal.k11 a b * ct ^ 2 + 2 * HardyReal.k12 a b c * ct * st +
          HardyReal.k22 b c * st ^ 2 := by
      linear_combination ct ^ 2 * e11 + 2 * ct * st * e21 + st ^ 2 * e2122
    have hpoly : HardyReal.k11 a b * ct ^ 2 + 2 * HardyReal.k12 a b c * ct * st +
        HardyReal.k22 b c * st ^ 2 =
        1 - (ct * a + st * b) ^ 2 - (ct * b + st * c) ^ 2 := by
      simp only [HardyReal.k11, HardyReal.k12, HardyReal.k22]
      linear_combination hd
    exact key.trans hpoly
  refine ⟨hsq, ?_⟩
  rw [← hsq]
  by_cases hst : st = 0
  · have hct2 : ct ^ 2 = 1 := by rw [hst] at hd; linarith
    have hα_pos : 0 < (ct * HardyReal.s11 a b + st * HardyReal.s21 a b c) ^ 2 := by
      rw [hst, zero_mul, add_zero, mul_pow, hct2, one_mul, e11]; exact hk11
    nlinarith [sq_nonneg (st * HardyReal.s22 a b c)]
  · have hs22_pos := HardyReal.s22_pos hk11 hkdet
    have hβ_pos : 0 < (st * HardyReal.s22 a b c) ^ 2 :=
      sq_pos_of_ne_zero (mul_ne_zero hst hs22_pos.ne')
    nlinarith [sq_nonneg (ct * HardyReal.s11 a b + st * HardyReal.s21 a b c)]

private lemma pairMap_fst_eq_Hhol21 {ct st a b c : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (hk11 : 0 < HardyReal.k11 a b) (hkdet : 0 < HardyReal.kdet a b c)
    {F : ℂ × ℂ → ℂ} {u₁ : ℂ → ℂ} (hFm : Measurable F) (hu₁m : Measurable u₁)
    (hFL : MemLp F 2 mu2) (hu₁L : MemLp u₁ 2 gaussC)
    (hint_pair : Integrable (fun v : (ℂ × ℂ) × (ℂ × ℂ) ↦
      conj (F (uRot ct st v.1)) *
        u₁ (uRot ct st (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2)).1)
      (mu2.prod mu2)) :
    ∫ v, conj (F (uRot ct st v.1)) *
        u₁ (uRot ct st (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2)).1
        ∂(mu2.prod mu2) =
      Hhol21 (fun u ↦ F (uRot ct st u)) u₁
        (((ct * a + st * b : ℝ) : ℂ), ((ct * b + st * c : ℝ) : ℂ)) := by
  let xr := ct * a + st * b
  let yr := ct * b + st * c
  let αw := ct * HardyReal.s11 a b + st * HardyReal.s21 a b c
  let βw := st * HardyReal.s22 a b c
  obtain ⟨hαβ_sq, hd_pos⟩ := uRot_mulSc_norm_sq hd hk11 hkdet
  change αw ^ 2 + βw ^ 2 = 1 - xr ^ 2 - yr ^ 2 at hαβ_sq
  change 0 < 1 - xr ^ 2 - yr ^ 2 at hd_pos
  let σ := √(1 - xr ^ 2 - yr ^ 2)
  have hσ : 0 < σ := Real.sqrt_pos.2 hd_pos
  have hσ2 : σ ^ 2 = 1 - xr ^ 2 - yr ^ 2 := Real.sq_sqrt hd_pos.le
  let Frot : ℂ × ℂ → ℂ := fun u ↦ F (uRot ct st u)
  have hFrot_m : Measurable Frot := hFm.comp (by unfold uRot; fun_prop)
  have hFrot_i : Integrable (fun u ↦ ‖Frot u‖ ^ 2) (muAlpha2 1 1) := by
    rw [muAlpha2_one_one]
    exact (hFL.comp_measurePreserving (measurePreserving_uRot hd)).integrable_norm_pow (by norm_num)
  have hu₁_i : Integrable (fun z ↦ ‖u₁ z‖ ^ 2) (muAlpha 1) := by
    rw [muAlpha_one]; exact hu₁L.integrable_norm_pow (by norm_num)
  have hint_H21 := integrable_Hhol21 zero_lt_one one_lt_two (admissible21_one_of_pos hd_pos)
    hFrot_m hu₁m hFrot_i hu₁_i
  have hfst_id : ∀ u w : ℂ × ℂ,
      (uRot ct st (HardyReal.mulRc a b c u + HardyReal.mulSc a b c w)).1 =
        ((xr : ℂ) * u.1 + (yr : ℂ) * u.2) + ((αw : ℂ) * w.1 + (βw : ℂ) * w.2) := fun u w ↦ by
    simp only [uRot, HardyReal.mulRc, HardyReal.mulSc, xr, yr, αw, βw, Prod.fst_add, Prod.snd_add]
    push_cast; ring
  have hmap_w := map_linear_mu2_gaussC hσ (hαβ_sq.trans hσ2.symm)
  rw [integral_prod _ hint_pair]
  have hm_aff2 : Measurable (fun z : (ℂ × ℂ) × (ℂ × ℂ) ↦
      (uRot ct st (HardyReal.mulRc a b c z.1 + HardyReal.mulSc a b c z.2)).1) := by
    unfold uRot HardyReal.mulRc HardyReal.mulSc; fun_prop
  have houter : AEStronglyMeasurable
      (fun u ↦ ∫ w, conj (Frot u) *
        u₁ (uRot ct st (HardyReal.mulRc a b c u + HardyReal.mulSc a b c w)).1 ∂mu2) mu2 :=
    ((Complex.continuous_conj.measurable.comp (hFrot_m.comp measurable_fst)).mul
      (hu₁m.comp hm_aff2)).stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
  rw [HardyReal.integral_mu2_eq houter]
  have hinner : ∀ p : HardyReal.Pt4,
      ∫ w, conj (Frot (toC2 p.1 p.2)) *
          u₁ (uRot ct st (HardyReal.mulRc a b c (toC2 p.1 p.2) + HardyReal.mulSc a b c w)).1 ∂mu2 =
        ((1 - xr ^ 2 - yr ^ 2)⁻¹ : ℝ) *
          ∫ y : ℝ × ℝ,
            (HardyReal.phi2
              ((y.1 - (xr * p.1.1 + yr * p.1.2)) / σ,
               (y.2 - (xr * p.2.1 + yr * p.2.2)) / σ) : ℂ) *
            (conj (Frot (toC2 p.1 p.2)) * u₁ (toC' y)) := by
    intro p
    simp_rw [hfst_id (toC2 p.1 p.2)]
    let c0 : ℂ := (xr : ℂ) * (toC2 p.1 p.2).1 + (yr : ℂ) * (toC2 p.1 p.2).2
    let hfun_z : ℂ → ℂ := fun ζ ↦ conj (Frot (toC2 p.1 p.2)) * u₁ (c0 + ζ)
    have hhm : Measurable hfun_z :=
      measurable_const.mul (hu₁m.comp (measurable_const.add measurable_id))
    change ∫ w, hfun_z ((αw : ℂ) * w.1 + (βw : ℂ) * w.2) ∂mu2 = _
    let mulσ : ℂ → ℂ := fun z ↦ (σ : ℂ) * z
    have hmulσ_m : Measurable mulσ := measurable_const.mul measurable_id
    have hmap_w' : mu2.map (fun w : ℂ × ℂ ↦ (αw : ℂ) * w.1 + (βw : ℂ) * w.2) =
        gaussC.map mulσ := hmap_w
    rw [← integral_map (by fun_prop) hhm.aestronglyMeasurable, hmap_w',
      integral_map hmulσ_m.aemeasurable hhm.aestronglyMeasurable,
      integral_gaussC_eq_phi2 (g := fun z ↦ hfun_z (mulσ z))
        (hhm.comp hmulσ_m).aestronglyMeasurable]
    have hto : ∀ r : ℝ × ℝ, c0 + (σ : ℂ) * toC' r =
        toC' ((xr * p.1.1 + yr * p.1.2) + σ * r.1,
              (xr * p.2.1 + yr * p.2.2) + σ * r.2) := fun r ↦ by
      dsimp only [c0, toC2, toC']; push_cast; ring
    dsimp only [hfun_z, mulσ]
    simp_rw [hto]
    have hs := integral_subst2_real hσ (xr * p.1.1 + yr * p.1.2, xr * p.2.1 + yr * p.2.2)
      (g := fun y ↦ conj (Frot (toC2 p.1 p.2)) * u₁ (toC' y))
      (measurable_const.mul (hu₁m.comp measurable_toC'))
    dsimp only at hs
    rwa [hσ2] at hs
  simp_rw [hinner]
  have hint_prod : Integrable
      (fun q : V4 × (ℝ × ℝ) ↦
        conj (Frot (toC2 q.1.1 q.1.2)) * u₁ (toC' q.2) *
          kHol21 ((xr : ℂ), (yr : ℂ)) q.1.1 q.1.2 q.2)
      ((volume : Measure V4).prod volume) := by
    rwa [← Measure.volume_eq_prod]
  have hH21_eq : Hhol21 Frot u₁ ((xr : ℂ), (yr : ℂ)) =
      ∫ p : V4, ∫ y : ℝ × ℝ,
        conj (Frot (toC2 p.1 p.2)) * u₁ (toC' y) *
          kHol21 ((xr : ℂ), (yr : ℂ)) p.1 p.2 y := by
    unfold Hhol21
    rw [Measure.volume_eq_prod, integral_prod _ hint_prod]
  rw [hH21_eq]
  congr 1; ext p
  rw [← mul_assoc, ← MeasureTheory.integral_const_mul]
  congr 1; ext y
  rw [kHol21_real hd_pos p y]
  dsimp only [HardyReal.psi, σ]
  push_cast; ring

/-- Real-`t` (`t ∈ (0, 1)`) identification of `Bm` between `smoothMap F` and `smoothMap (u₁ ∘ fst)`
with `Hhol21` in both mixed orientations (`k = 2`), requiring only `F ∈ L²(mu2)` and
`u₁ ∈ L²(gaussC)`. -/
theorem Bm_smoothMap_fst_eq_Hhol21 {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {F : ℂ × ℂ → ℂ} {u₁ : ℂ → ℂ}
    (hFm : Measurable F) (hu₁m : Measurable u₁)
    (hFL : MemLp F 2 mu2) (hu₁L : MemLp u₁ 2 gaussC)
    (hFsm : MemLp (smoothMap ct st se ce F) 2 mu2)
    (hUsm : MemLp (smoothMap ct st se ce (fun v : ℂ × ℂ ↦ u₁ v.1)) 2 mu2)
    {P Q : ℝ[X]} (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1)
    (hp : ‖polyKernel P (t : ℂ)‖ ≤ 1) (hq : ‖polyKernel Q (t : ℂ)‖ ≤ 1) :
    let xy := projVec21 ct st
      (RtGen (m00Sym ct st se) (m01Sym ct st se) (m11Sym ct st se) P Q (t : ℂ))
    Bm hp hq (hFsm.toLp (smoothMap ct st se ce F))
        (hUsm.toLp (smoothMap ct st se ce (fun v : ℂ × ℂ ↦ u₁ v.1))) =
      Hhol21 (fun u ↦ F (uRot ct st u)) u₁ xy ∧
    Bm hp hq (hUsm.toLp (smoothMap ct st se ce (fun v : ℂ × ℂ ↦ u₁ v.1)))
        (hFsm.toLp (smoothMap ct st se ce F)) =
      Hhol21 (fun u ↦ conj (F (uRot ct st u))) (fun z ↦ conj (u₁ z)) xy := by
  let U : ℂ × ℂ → ℂ := fun v ↦ u₁ v.1
  have hUm : Measurable U := hu₁m.comp measurable_fst
  have hUL : MemLp U 2 mu2 := hu₁L.comp_measurePreserving measurePreserving_fst
  have hp_t : |t * P.eval (t ^ 2)| ≤ t := HardyReal.abs_mul_eval_le hP ht0.le ht1.le
  have hq_t : |t * Q.eval (t ^ 2)| ≤ t := HardyReal.abs_mul_eval_le hQ ht0.le ht1.le
  have hpR := HardyReal.polyKernel_real P ht0.le
  have hqR := HardyReal.polyKernel_real Q ht0.le
  obtain ⟨hk11, hkdet, hint_pair, hpair⟩ :=
    Bm_smoothMap_eq_pairMap hd he hFm hUm hFL hUL hFsm hUsm hp hq hpR hqR ht0 ht1 hp_t hq_t
  let m00 := m00Sym ct st se; let m01 := m01Sym ct st se; let m11 := m11Sym ct st se
  let a := m00 ^ 2 * (t * P.eval (t ^ 2)) + m01 ^ 2 * (t * Q.eval (t ^ 2))
  let b := m00 * m01 * (t * P.eval (t ^ 2)) + m01 * m11 * (t * Q.eval (t ^ 2))
  let c := m01 ^ 2 * (t * P.eval (t ^ 2)) + m11 ^ 2 * (t * Q.eval (t ^ 2))
  have hxy_eq : projVec21 ct st (RtGen m00 m01 m11 P Q (t : ℂ)) =
      (((ct * a + st * b : ℝ) : ℂ), ((ct * b + st * c : ℝ) : ℂ)) := by
    rw [RtGen_real]
    simp only [projVec21, HardyReal.Rre, a, b, c]
    ext <;> simp
  have hmain1 : Bm hp hq (hFsm.toLp (smoothMap ct st se ce F))
      (hUsm.toLp (smoothMap ct st se ce U)) =
      Hhol21 (fun u ↦ F (uRot ct st u)) u₁
        (((ct * a + st * b : ℝ) : ℂ), ((ct * b + st * c : ℝ) : ℂ)) := by
    rw [hpair]
    exact pairMap_fst_eq_Hhol21 hd hk11 hkdet hFm hu₁m hFL hu₁L hint_pair
  refine ⟨?_, ?_⟩
  · rw [hxy_eq, hmain1]
  · have hswap : Bm hp hq (hUsm.toLp (smoothMap ct st se ce U))
        (hFsm.toLp (smoothMap ct st se ce F)) =
        conj (Bm hp hq (hFsm.toLp (smoothMap ct st se ce F))
          (hUsm.toLp (smoothMap ct st se ce U))) := by
      have h1 := Complex.hasSum_conj'.2
        (mehler_L2 hp hq (hFsm.toLp (smoothMap ct st se ce F))
          (hUsm.toLp (smoothMap ct st se ce U)))
      have h2 := mehler_L2 hp hq (hUsm.toLp (smoothMap ct st se ce U))
        (hFsm.toLp (smoothMap ct st se ce F))
      refine h2.unique (h1.congr_fun fun i ↦ ?_)
      dsimp only [Function.comp_apply, lam]
      rw [hpR, hqR]
      simp only [map_mul, map_pow, Complex.conj_conj, Complex.conj_ofReal]
      ring
    rw [hxy_eq, hswap, hmain1]
    obtain ⟨_, hd_pos⟩ := uRot_mulSc_norm_sq hd hk11 hkdet
    unfold Hhol21
    rw [← integral_conj]
    refine congrArg (integral _) (funext fun q ↦ ?_)
    rw [kHol21_real hd_pos q.1 q.2, map_mul, map_mul, Complex.conj_conj, Complex.conj_ofReal]

private lemma pairMap_fst_fst_eq_Hhol1 {ct st a b c : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (hk11 : 0 < HardyReal.k11 a b) (hkdet : 0 < HardyReal.kdet a b c)
    {u₁ : ℂ → ℂ} (hu₁m : Measurable u₁) (hu₁L : MemLp u₁ 2 gaussC)
    (hint_pair : Integrable (fun v : (ℂ × ℂ) × (ℂ × ℂ) ↦
      conj (u₁ (uRot ct st v.1).1) *
        u₁ (uRot ct st (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2)).1)
      (mu2.prod mu2)) :
    ∫ v, conj (u₁ (uRot ct st v.1).1) *
        u₁ (uRot ct st (HardyReal.mulRc a b c v.1 + HardyReal.mulSc a b c v.2)).1
        ∂(mu2.prod mu2) =
      Hhol1 u₁ u₁
        (((ct * (ct * a + st * b) + st * (ct * b + st * c) : ℝ) : ℂ)) := by
  let xr := ct * a + st * b
  let yr := ct * b + st * c
  let zr := ct * xr + st * yr
  let wr := -st * xr + ct * yr
  let αw := ct * HardyReal.s11 a b + st * HardyReal.s21 a b c
  let βw := st * HardyReal.s22 a b c
  obtain ⟨hαβ_sq, hd_pos⟩ := uRot_mulSc_norm_sq hd hk11 hkdet
  change αw ^ 2 + βw ^ 2 = 1 - xr ^ 2 - yr ^ 2 at hαβ_sq
  change 0 < 1 - xr ^ 2 - yr ^ 2 at hd_pos
  let σ := √(1 - xr ^ 2 - yr ^ 2)
  have hσ : 0 < σ := Real.sqrt_pos.2 hd_pos
  have hσ2 : σ ^ 2 = 1 - xr ^ 2 - yr ^ 2 := Real.sq_sqrt hd_pos.le
  have hzw_sq : zr ^ 2 + wr ^ 2 = xr ^ 2 + yr ^ 2 := by
    dsimp only [zr, wr]; linear_combination (xr ^ 2 + yr ^ 2) * hd
  have hzr_lt : |zr| < 1 := by
    have hzr2 : zr ^ 2 < 1 := by nlinarith [sq_nonneg wr, hzw_sq, hd_pos]
    rw [← sq_abs] at hzr2
    exact (sq_lt_one_iff₀ (abs_nonneg zr)).1 hzr2
  have h1mzr : 0 < 1 - zr ^ 2 := by nlinarith [hzw_sq, hd_pos, sq_nonneg wr]
  let σ₁ := √(1 - zr ^ 2)
  have hσ₁ : 0 < σ₁ := Real.sqrt_pos.2 h1mzr
  have hσ₁2 : wr ^ 2 + σ ^ 2 = σ₁ ^ 2 := by
    dsimp only [σ₁]; rw [Real.sq_sqrt h1mzr.le, hσ2]; linarith [hzw_sq]
  rw [integral_prod _ hint_pair]
  have hfst_id : ∀ u w : ℂ × ℂ,
      (uRot ct st (HardyReal.mulRc a b c u + HardyReal.mulSc a b c w)).1 =
        ((xr : ℂ) * u.1 + (yr : ℂ) * u.2) + ((αw : ℂ) * w.1 + (βw : ℂ) * w.2) := fun u w ↦ by
    simp only [uRot, HardyReal.mulRc, HardyReal.mulSc, xr, yr, αw, βw, Prod.fst_add, Prod.snd_add]
    push_cast; ring
  have hmap_w := map_linear_mu2_gaussC hσ (hαβ_sq.trans hσ2.symm)
  have hstep_w : ∀ u : ℂ × ℂ,
      ∫ w, conj (u₁ (uRot ct st u).1) *
          u₁ (uRot ct st (HardyReal.mulRc a b c u + HardyReal.mulSc a b c w)).1 ∂mu2 =
        ∫ z, conj (u₁ ((ct : ℂ) * u.1 + (st : ℂ) * u.2)) *
          u₁ (((xr : ℂ) * u.1 + (yr : ℂ) * u.2) + (σ : ℂ) * z) ∂gaussC := by
    intro u
    simp_rw [hfst_id u]
    have hu1 : (uRot ct st u).1 = (ct : ℂ) * u.1 + (st : ℂ) * u.2 := rfl
    rw [hu1]
    let c0 := (xr : ℂ) * u.1 + (yr : ℂ) * u.2
    let hfun_z : ℂ → ℂ := fun ζ ↦ conj (u₁ ((ct : ℂ) * u.1 + (st : ℂ) * u.2)) * u₁ (c0 + ζ)
    have hhm : Measurable hfun_z :=
      measurable_const.mul (hu₁m.comp (measurable_const.add measurable_id))
    change ∫ w, hfun_z ((αw : ℂ) * w.1 + (βw : ℂ) * w.2) ∂mu2 = _
    let mulσ : ℂ → ℂ := fun z ↦ (σ : ℂ) * z
    have hmulσ_m : Measurable mulσ := measurable_const.mul measurable_id
    have hmap_w' : mu2.map (fun w : ℂ × ℂ ↦ (αw : ℂ) * w.1 + (βw : ℂ) * w.2) =
        gaussC.map mulσ := hmap_w
    rw [← integral_map (by fun_prop) hhm.aestronglyMeasurable, hmap_w',
      integral_map hmulσ_m.aemeasurable hhm.aestronglyMeasurable]
  simp_rw [hstep_w]
  let Φu : ℂ × ℂ → ℂ := fun u ↦
    ∫ z, conj (u₁ ((ct : ℂ) * u.1 + (st : ℂ) * u.2)) *
      u₁ (((xr : ℂ) * u.1 + (yr : ℂ) * u.2) + (σ : ℂ) * z) ∂gaussC
  have hΦm : Measurable Φu := by
    have hm2 : Measurable fun p : (ℂ × ℂ) × ℂ ↦
        conj (u₁ ((ct : ℂ) * p.1.1 + (st : ℂ) * p.1.2)) *
          u₁ (((xr : ℂ) * p.1.1 + (yr : ℂ) * p.1.2) + (σ : ℂ) * p.2) :=
      (Complex.continuous_conj.measurable.comp (hu₁m.comp (by fun_prop))).mul
        (hu₁m.comp (by fun_prop))
    exact hm2.stronglyMeasurable.integral_prod_right'.measurable
  have hmp_inv := measurePreserving_uRotInv hd
  have hrot_int : (∫ u, Φu u ∂mu2) = ∫ v, Φu (uRotInv ct st v) ∂mu2 := by
    conv_lhs => rw [← hmp_inv.map_eq]
    exact integral_map hmp_inv.measurable.aemeasurable
      (by rw [hmp_inv.map_eq]; exact hΦm.aestronglyMeasurable)
  rw [hrot_int]
  have hΦ_rot : ∀ v : ℂ × ℂ,
      Φu (uRotInv ct st v) =
        ∫ z, conj (u₁ v.1) * u₁ ((zr : ℂ) * v.1 + ((wr : ℂ) * v.2 + (σ : ℂ) * z)) ∂gaussC := by
    intro v
    dsimp only [Φu]
    have hdC : (ct : ℂ) ^ 2 + (st : ℂ) ^ 2 = 1 := by exact_mod_cast hd
    have h1_v : (ct : ℂ) * (uRotInv ct st v).1 + (st : ℂ) * (uRotInv ct st v).2 = v.1 := by
      dsimp only [uRotInv]; linear_combination v.1 * hdC
    have h2_v : (xr : ℂ) * (uRotInv ct st v).1 + (yr : ℂ) * (uRotInv ct st v).2 =
        (zr : ℂ) * v.1 + (wr : ℂ) * v.2 := by
      dsimp only [uRotInv, zr, wr]; push_cast; ring
    simp_rw [h1_v, h2_v, add_assoc]
  simp_rw [hΦ_rot]
  have hint_3 : Integrable
      (fun p : ℂ × (ℂ × ℂ) ↦
        conj (u₁ p.1) * u₁ ((zr : ℂ) * p.1 + ((wr : ℂ) * p.2.1 + (σ : ℂ) * p.2.2)))
      (gaussC.prod mu2) := by
    have hmp_lin : MeasurePreserving
        (fun p : ℂ × (ℂ × ℂ) ↦ (zr : ℂ) * p.1 + ((wr : ℂ) * p.2.1 + (σ : ℂ) * p.2.2))
        (gaussC.prod mu2) gaussC := by
      have hmap_2 := map_linear_mu2_gaussC hσ₁ hσ₁2
      have hzr_norm : ‖(zr : ℂ)‖ ≤ 1 := by
        rw [Complex.norm_real, Real.norm_eq_abs]; exact hzr_lt.le
      have hsig_zr : sig (zr : ℂ) = (σ₁ : ℂ) := by
        simp [sig, σ₁, Complex.norm_real, sq_abs]
      refine ⟨by fun_prop, ?_⟩
      let rawLin : ℂ × ℂ → ℂ := fun q ↦ (wr : ℂ) * q.1 + (σ : ℂ) * q.2
      let invσ₁ : ℂ → ℂ := fun w ↦ (σ₁⁻¹ : ℂ) * w
      let mulσ₁ : ℂ → ℂ := fun z ↦ (σ₁ : ℂ) * z
      have hraw_m : Measurable rawLin := by unfold rawLin; fun_prop
      have hinv_m : Measurable invσ₁ := measurable_const.mul measurable_id
      have hmul₁_m : Measurable mulσ₁ := measurable_const.mul measurable_id
      let normLin : ℂ × ℂ → ℂ := invσ₁ ∘ rawLin
      have hnormLin_m : Measurable normLin := hinv_m.comp hraw_m
      have hcomp : (fun p : ℂ × (ℂ × ℂ) ↦
            (zr : ℂ) * p.1 + ((wr : ℂ) * p.2.1 + (σ : ℂ) * p.2.2)) =
          (fun u : ℂ × ℂ ↦ (zr : ℂ) * u.1 + sig (zr : ℂ) * u.2) ∘
            Prod.map id normLin := by
        funext p
        have hσ₁C : (σ₁ : ℂ) ≠ 0 := by exact_mod_cast hσ₁.ne'
        dsimp only [Function.comp_apply, Prod.map, id, normLin, invσ₁, rawLin]
        rw [hsig_zr]; field_simp [hσ₁C]
      have hmap_2' : mu2.map rawLin = gaussC.map mulσ₁ := hmap_2
      have hmap_norm : mu2.map normLin = gaussC := by
        dsimp only [normLin]
        rw [← Measure.map_map hinv_m hraw_m, hmap_2', Measure.map_map hinv_m hmul₁_m]
        have hid_z : (invσ₁ ∘ mulσ₁) = id := by
          funext z; dsimp only [Function.comp_apply, invσ₁, mulσ₁, id]
          have hσ₁C : (σ₁ : ℂ) ≠ 0 := by exact_mod_cast hσ₁.ne'
          field_simp [hσ₁C]
        rw [hid_z, Measure.map_id]
      rw [hcomp, ← Measure.map_map (by fun_prop) (measurable_id.prodMap hnormLin_m),
        ← Measure.map_prod_map _ _ measurable_id hnormLin_m, Measure.map_id, hmap_norm]
      exact map_mehlerY hzr_norm
    exact (hu₁L.comp_measurePreserving measurePreserving_fst).star.integrable_mul
      (hu₁L.comp_measurePreserving hmp_lin)
  rw [show mu2 = gaussC.prod gaussC from rfl]
  have hlhs_eq : ∫ v : ℂ × ℂ,
        (∫ z, conj (u₁ v.1) * u₁ ((zr : ℂ) * v.1 + ((wr : ℂ) * v.2 + (σ : ℂ) * z)) ∂gaussC)
          ∂(gaussC.prod gaussC) =
      ∫ v₁, (∫ q : ℂ × ℂ,
        conj (u₁ v₁) * u₁ ((zr : ℂ) * v₁ + ((wr : ℂ) * q.1 + (σ : ℂ) * q.2)) ∂mu2) ∂gaussC := by
    let G3 : ℂ × (ℂ × ℂ) → ℂ := fun p ↦
      conj (u₁ p.1) * u₁ ((zr : ℂ) * p.1 + ((wr : ℂ) * p.2.1 + (σ : ℂ) * p.2.2))
    have hmp_a := measurePreserving_prodAssoc gaussC gaussC gaussC
    have hassoc : Integrable (fun t0 : (ℂ × ℂ) × ℂ ↦ G3 (MeasurableEquiv.prodAssoc t0))
        ((gaussC.prod gaussC).prod gaussC) :=
      (hmp_a.integrable_comp_emb MeasurableEquiv.prodAssoc.measurableEmbedding).2 hint_3
    calc ∫ v : ℂ × ℂ,
          (∫ z, conj (u₁ v.1) * u₁ ((zr : ℂ) * v.1 + ((wr : ℂ) * v.2 + (σ : ℂ) * z)) ∂gaussC)
            ∂(gaussC.prod gaussC)
        = ∫ t0 : (ℂ × ℂ) × ℂ, G3 (MeasurableEquiv.prodAssoc t0)
            ∂((gaussC.prod gaussC).prod gaussC) := (integral_prod _ hassoc).symm
      _ = ∫ p : ℂ × (ℂ × ℂ), G3 p ∂(gaussC.prod (gaussC.prod gaussC)) := by
          rw [← hmp_a.map_eq]
          exact (integral_map MeasurableEquiv.prodAssoc.measurable.aemeasurable
            (by rw [hmp_a.map_eq]; exact hint_3.aestronglyMeasurable)).symm
      _ = ∫ v₁, (∫ q : ℂ × ℂ,
            conj (u₁ v₁) * u₁ ((zr : ℂ) * v₁ + ((wr : ℂ) * q.1 + (σ : ℂ) * q.2)) ∂mu2) ∂gaussC :=
          integral_prod _ hint_3
  rw [hlhs_eq]
  have hmap_2 := map_linear_mu2_gaussC hσ₁ hσ₁2
  have hcollapse : ∀ v₁ : ℂ,
      ∫ q : ℂ × ℂ, conj (u₁ v₁) * u₁ ((zr : ℂ) * v₁ + ((wr : ℂ) * q.1 + (σ : ℂ) * q.2)) ∂mu2 =
        ∫ w₁ : ℂ, conj (u₁ v₁) * u₁ ((zr : ℂ) * v₁ + (σ₁ : ℂ) * w₁) ∂gaussC := by
    intro v₁
    let hfun_z : ℂ → ℂ := fun ζ ↦ conj (u₁ v₁) * u₁ ((zr : ℂ) * v₁ + ζ)
    have hhm : Measurable hfun_z :=
      measurable_const.mul (hu₁m.comp (measurable_const.add measurable_id))
    let mulσ₁ : ℂ → ℂ := fun z ↦ (σ₁ : ℂ) * z
    have hmul₁_m : Measurable mulσ₁ := measurable_const.mul measurable_id
    have hmap_2' : mu2.map (fun w : ℂ × ℂ ↦ (wr : ℂ) * w.1 + (σ : ℂ) * w.2) =
        gaussC.map mulσ₁ := hmap_2
    change ∫ q, hfun_z ((wr : ℂ) * q.1 + (σ : ℂ) * q.2) ∂mu2 = _
    rw [← integral_map (by fun_prop) hhm.aestronglyMeasurable, hmap_2',
      integral_map hmul₁_m.aemeasurable hhm.aestronglyMeasurable]
  simp_rw [hcollapse]
  have hint_m1 : Integrable
      (fun u : ℂ × ℂ ↦ conj (u₁ u.1) * u₁ ((zr : ℂ) * u.1 + (σ₁ : ℂ) * u.2))
      (gaussC.prod gaussC) := by
    have hzr_norm : ‖(zr : ℂ)‖ ≤ 1 := by
      rw [Complex.norm_real, Real.norm_eq_abs]; exact hzr_lt.le
    have hsig_zr : sig (zr : ℂ) = (σ₁ : ℂ) := by
      simp [sig, σ₁, Complex.norm_real, sq_abs]
    have hmp_mY : MeasurePreserving
        (fun u : ℂ × ℂ ↦ (zr : ℂ) * u.1 + (σ₁ : ℂ) * u.2) mu2 gaussC := by
      refine ⟨by fun_prop, ?_⟩
      have := map_mehlerY hzr_norm
      rwa [hsig_zr] at this
    exact (hu₁L.comp_measurePreserving measurePreserving_fst).star.integrable_mul
      (hu₁L.comp_measurePreserving hmp_mY)
  rw [← integral_prod _ hint_m1]
  exact integral_mehler1_eq_Hhol1 hzr_lt hu₁m hu₁m hu₁L hu₁L

/-- Real-`t` (`t ∈ (0, 1)`) identification of `Bm` on `smoothMap (u₁ ∘ fst)` with `Hhol1`
(`k = 1`), requiring only `u₁ ∈ L²(gaussC)`. -/
theorem Bm_smoothMap_fst_fst_eq_Hhol1 {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {u₁ : ℂ → ℂ} (hu₁m : Measurable u₁) (hu₁L : MemLp u₁ 2 gaussC)
    (hUsm : MemLp (smoothMap ct st se ce (fun v : ℂ × ℂ ↦ u₁ v.1)) 2 mu2)
    {P Q : ℝ[X]} (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1)
    (hp : ‖polyKernel P (t : ℂ)‖ ≤ 1) (hq : ‖polyKernel Q (t : ℂ)‖ ≤ 1) :
    Bm hp hq (hUsm.toLp (smoothMap ct st se ce (fun v : ℂ × ℂ ↦ u₁ v.1)))
        (hUsm.toLp (smoothMap ct st se ce (fun v : ℂ × ℂ ↦ u₁ v.1))) =
      Hhol1 u₁ u₁ (projScal1 ct st
        (RtGen (m00Sym ct st se) (m01Sym ct st se) (m11Sym ct st se) P Q (t : ℂ))) := by
  let U : ℂ × ℂ → ℂ := fun v ↦ u₁ v.1
  have hUm : Measurable U := hu₁m.comp measurable_fst
  have hUL : MemLp U 2 mu2 := hu₁L.comp_measurePreserving measurePreserving_fst
  have hp_t : |t * P.eval (t ^ 2)| ≤ t := HardyReal.abs_mul_eval_le hP ht0.le ht1.le
  have hq_t : |t * Q.eval (t ^ 2)| ≤ t := HardyReal.abs_mul_eval_le hQ ht0.le ht1.le
  obtain ⟨hk11, hkdet, hint_pair, hpair⟩ :=
    Bm_smoothMap_eq_pairMap hd he hUm hUm hUL hUL hUsm hUsm hp hq
      (HardyReal.polyKernel_real P ht0.le) (HardyReal.polyKernel_real Q ht0.le)
      ht0 ht1 hp_t hq_t
  let m00 := m00Sym ct st se; let m01 := m01Sym ct st se; let m11 := m11Sym ct st se
  let a := m00 ^ 2 * (t * P.eval (t ^ 2)) + m01 ^ 2 * (t * Q.eval (t ^ 2))
  let b := m00 * m01 * (t * P.eval (t ^ 2)) + m01 * m11 * (t * Q.eval (t ^ 2))
  let c := m01 ^ 2 * (t * P.eval (t ^ 2)) + m11 ^ 2 * (t * Q.eval (t ^ 2))
  have hzr_eq : projScal1 ct st (RtGen m00 m01 m11 P Q (t : ℂ)) =
      (((ct * (ct * a + st * b) + st * (ct * b + st * c) : ℝ) : ℂ)) := by
    rw [RtGen_real]
    simp only [projScal1, projVec21, HardyReal.Rre, a, b, c]
    push_cast; ring
  rw [hzr_eq, hpair]
  exact pairMap_fst_fst_eq_Hhol1 hd hk11 hkdet hu₁m hu₁L hint_pair

/-- Finite 1st-coordinate index set `{j : ℕ × ℕ | j.1 + j.2 ≤ d}` for `wick1Pair`. -/
def deg1Finset (d : ℕ) : Finset (ℕ × ℕ) :=
  (range (d + 1) ×ˢ range (d + 1)).filter fun j ↦ j.1 + j.2 ≤ d

lemma mem_deg1Finset_iff {d : ℕ} {j : ℕ × ℕ} :
    j ∈ deg1Finset d ↔ j.1 + j.2 ≤ d := by
  simp only [deg1Finset, Finset.mem_filter, Finset.mem_product, Finset.mem_range]
  exact ⟨fun h ↦ h.2, fun h ↦ ⟨⟨by omega, by omega⟩, h⟩⟩

private lemma inner_hvec2_eq_wickCoeff1 (j k : ℕ × ℕ) {H : ℂ × ℂ → ℂ}
    (hHL : MemLp H 2 mu2) (hwL : MemLp (wickCoeff1 j H) 2 gaussC) :
    ⟪hvec2 (j, k), hHL.toLp H⟫_ℂ = ⟪hvec k, hwL.toLp (wickCoeff1 j H)⟫_ℂ := by
  rw [hvec2, inner_toLp, hvec, inner_toLp]
  have hint : Integrable (fun u : ℂ × ℂ ↦ conj (hfun2 (j, k) u) * H u) (gaussC.prod gaussC) :=
    (memLp_hfun2 (j, k)).star.integrable_mul hHL
  rw [show mu2 = gaussC.prod gaussC from rfl, integral_prod_symm _ hint]
  refine congrArg (integral _) (funext fun z₂ ↦ ?_)
  have hpt : ∀ z₁ : ℂ, conj (hfun2 (j, k) (z₁, z₂)) * H (z₁, z₂) =
      conj (hfun k z₂) * (conj (hfun j z₁) * H (z₁, z₂)) := fun z₁ ↦ by
    simp only [hfun2, H2, nrm2, hfun, map_mul, Complex.conj_ofReal]
    have hn : √((j.1.factorial * j.2.factorial * (k.1.factorial * k.2.factorial) : ℕ) : ℝ) =
        √((j.1.factorial * j.2.factorial : ℕ) : ℝ) *
          √((k.1.factorial * k.2.factorial : ℕ) : ℝ) := by
      rw [Nat.cast_mul, Real.sqrt_mul (Nat.cast_nonneg _)]
    simp only [fac2, nrm]
    rw [hn, mul_inv]
    push_cast; ring
  simp_rw [hpt]
  rw [integral_const_mul]; rfl

private lemma inner_hvec2_fst {f : ℂ → ℂ} (hfL : MemLp f 2 gaussC)
    (hFL : MemLp (fun u : ℂ × ℂ ↦ f u.1) 2 mu2) (k m : ℕ × ℕ) :
    ⟪hvec2 (k, m), hFL.toLp (fun u ↦ f u.1)⟫_ℂ =
      if m = (0, 0) then ⟪hvec k, hfL.toLp f⟫_ℂ else 0 := by
  rw [hvec2, inner_toLp, hvec, inner_toLp]
  have hpt : ∀ u : ℂ × ℂ, conj (hfun2 (k, m) u) * f u.1 =
      (conj (hfun k u.1) * f u.1) * (conj (hfun m u.2) * hfun (0, 0) u.2) := fun u ↦ by
    have h00 : hfun (0, 0) u.2 = 1 := by
      simp [hfun, nrm, H_zero_zero, ev]
    rw [h00, mul_one]
    simp only [hfun2, H2, nrm2, fac2, hfun, nrm, map_mul, Complex.conj_ofReal]
    have hn : √((k.1.factorial * k.2.factorial * (m.1.factorial * m.2.factorial) : ℕ) : ℝ) =
        √((k.1.factorial * k.2.factorial : ℕ) : ℝ) *
          √((m.1.factorial * m.2.factorial : ℕ) : ℝ) := by
      rw [Nat.cast_mul, Real.sqrt_mul (Nat.cast_nonneg _)]
    rw [hn, mul_inv]; push_cast; ring
  simp_rw [hpt]
  rw [show mu2 = gaussC.prod gaussC from rfl,
    integral_prod_mul (fun z₁ ↦ conj (hfun k z₁) * f z₁)
      (fun z₂ ↦ conj (hfun m z₂) * hfun (0, 0) z₂)]
  have horth : ∫ z₂, conj (hfun m z₂) * hfun (0, 0) z₂ ∂gaussC = if m = (0, 0) then 1 else 0 := by
    have := inner_hvec m (0, 0)
    rwa [hvec, hvec, inner_toLp] at this
  rw [horth]
  split_ifs <;> ring

/-- Real-`(p, q)` identification of `Bm` with `wick1Pair (deg1Finset d)` in both orientations when
`L` has vanishing 1st-coordinate Wick coefficients above degree `d`. -/
theorem Bm_eq_wick1Pair_real {d : ℕ} {L G : ℂ × ℂ → ℂ}
    (hLm : Measurable L) (hGm : Measurable G)
    (hLL : MemLp L 2 mu2) (hGL : MemLp G 2 mu2)
    (hvan : ∀ j : ℕ × ℕ, d < j.1 + j.2 → ∀ z₂, wickCoeff1 j L z₂ = 0)
    {p q : ℝ} (hp : ‖(p : ℂ)‖ ≤ 1) (hq_lt : |q| < 1) (hq : ‖(q : ℂ)‖ ≤ 1) :
    Bm hp hq (hLL.toLp L) (hGL.toLp G) = wick1Pair (deg1Finset d) L G (p : ℂ) (q : ℂ) ∧
      Bm hp hq (hGL.toLp G) (hLL.toLp L) = wick1Pair (deg1Finset d) G L (p : ℂ) (q : ℂ) := by
  have hLi_1 : Integrable (fun u ↦ ‖L u‖ ^ 2) (muAlpha2 1 1) := by
    rw [muAlpha2_one_one]; exact hLL.integrable_norm_pow (by norm_num)
  have hGi_1 : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 1 1) := by
    rw [muAlpha2_one_one]; exact hGL.integrable_norm_pow (by norm_num)
  obtain ⟨hwLi, _⟩ := sum_norm_wickCoeff1_sq_le zero_lt_one le_rfl (deg1Finset d) hLm hLi_1
  obtain ⟨hwGi, _⟩ := sum_norm_wickCoeff1_sq_le zero_lt_one le_rfl (deg1Finset d) hGm hGi_1
  rw [muAlpha_one] at hwLi hwGi
  have hwLL : ∀ j, MemLp (wickCoeff1 j L) 2 gaussC := fun j ↦
    (memLp_two_iff_integrable_sq_norm (measurable_wickCoeff1 j hLm).aestronglyMeasurable).2 (hwLi j)
  have hwGL : ∀ j, MemLp (wickCoeff1 j G) 2 gaussC := fun j ↦
    (memLp_two_iff_integrable_sq_norm (measurable_wickCoeff1 j hGm).aestronglyMeasurable).2 (hwGi j)
  have h1D_mehler : ∀ (f g : ℂ → ℂ) (hfm : Measurable f) (hgm : Measurable g)
      (hfL : MemLp f 2 gaussC) (hgL : MemLp g 2 gaussC),
      HasSum (fun k : ℕ × ℕ ↦
        conj ⟪hvec k, hfL.toLp f⟫_ℂ * (q : ℂ) ^ (k.1 + k.2) * ⟪hvec k, hgL.toLp g⟫_ℂ)
      (Hhol1 f g (q : ℂ)) := by
    intro f g hfm hgm hfL hgL
    let F1 : ℂ × ℂ → ℂ := fun u ↦ f u.1
    let G1 : ℂ × ℂ → ℂ := fun u ↦ g u.1
    have hF1L : MemLp F1 2 mu2 := hfL.comp_measurePreserving measurePreserving_fst
    have hG1L : MemLp G1 2 mu2 := hgL.comp_measurePreserving measurePreserving_fst
    have h0_le : ‖(0 : ℂ)‖ ≤ 1 := by simp
    have hm2 := mehler_L2 hq h0_le (hF1L.toLp F1) (hG1L.toLp G1)
    have hfib := hm2.prod_fiberwise (g := fun k ↦
      conj ⟪hvec k, hfL.toLp f⟫_ℂ * (q : ℂ) ^ (k.1 + k.2) * ⟪hvec k, hgL.toLp g⟫_ℂ) fun k ↦ by
      have hterm : (fun m : ℕ × ℕ ↦
          conj ⟪hvec2 (k, m), hF1L.toLp F1⟫_ℂ * lam (q : ℂ) 0 (k, m) *
            ⟪hvec2 (k, m), hG1L.toLp G1⟫_ℂ) =
          fun m ↦ if m = (0, 0) then
            conj ⟪hvec k, hfL.toLp f⟫_ℂ * (q : ℂ) ^ (k.1 + k.2) * ⟪hvec k, hgL.toLp g⟫_ℂ
          else 0 := by
        funext m
        rw [inner_hvec2_fst hfL hF1L k m, inner_hvec2_fst hgL hG1L k m]
        split_ifs with hm0
        · subst hm0
          simp only [lam, Complex.conj_ofReal, pow_zero, mul_one, pow_add]
        · simp
      rw [hterm]
      exact hasSum_ite_eq (0, 0) _
    have hBm1 : Bm hq h0_le (hF1L.toLp F1) (hG1L.toLp G1) = Hhol1 f g (q : ℂ) := by
      rw [Bm_eq_integral]
      have hcongr : ∫ ω, conj ((hF1L.toLp F1) (Xof ω)) * (hG1L.toLp G1) (Yof (q : ℂ) 0 ω) ∂mu4 =
          ∫ ω, conj (F1 (Xof ω)) * G1 (Yof (q : ℂ) 0 ω) ∂(mu2.prod mu2) := by
        refine integral_congr_ae ?_
        filter_upwards [mp_X.quasiMeasurePreserving.ae_eq_comp hF1L.coeFn_toLp,
          (mp_Y hq h0_le).quasiMeasurePreserving.ae_eq_comp hG1L.coeFn_toLp] with _ hx hy
        simp only [Function.comp_apply] at hx hy; rw [hx, hy]
      rw [hcongr]
      have hprod : ∫ ω : (ℂ × ℂ) × (ℂ × ℂ),
            conj (F1 (Xof ω)) * G1 (Yof (q : ℂ) 0 ω) ∂(mu2.prod mu2) =
          (∫ u : ℂ × ℂ, conj (f u.1) * g ((q : ℂ) * u.1 + (√(1 - q ^ 2) : ℂ) * u.2) ∂mu2) *
            ∫ _v : ℂ × ℂ, (1 : ℂ) ∂mu2 := by
        have hsig_q : sig (q : ℂ) = (√(1 - q ^ 2) : ℂ) := by
          simp [sig, Complex.norm_real, sq_abs]
        have hpt : ∀ ω : (ℂ × ℂ) × (ℂ × ℂ),
            conj (F1 (Xof ω)) * G1 (Yof (q : ℂ) 0 ω) =
              (conj (f ω.1.1) * g ((q : ℂ) * ω.1.1 + (√(1 - q ^ 2) : ℂ) * ω.1.2)) *
                (fun _ : ℂ × ℂ ↦ (1 : ℂ)) ω.2 :=
          fun ω ↦ by simp only [F1, G1, Xof, Yof, mY, hsig_q, mul_one]
        simp_rw [hpt]
        exact integral_prod_mul
          (f := fun u : ℂ × ℂ ↦ conj (f u.1) * g ((q : ℂ) * u.1 + (√(1 - q ^ 2) : ℂ) * u.2))
          (g := fun _ : ℂ × ℂ ↦ (1 : ℂ))
      rw [hprod, integral_const, probReal_univ, one_smul, mul_one]
      exact integral_mehler1_eq_Hhol1 hq_lt hfm hgm hfL hgL
    rwa [← hBm1]
  have hmain_LG : Bm hp hq (hLL.toLp L) (hGL.toLp G) =
      wick1Pair (deg1Finset d) L G (p : ℂ) (q : ℂ) := by
    have hm := mehler_L2 hp hq (hLL.toLp L) (hGL.toLp G)
    let g_row : ℕ × ℕ → ℂ := fun j ↦
      if j ∈ deg1Finset d then
        (p : ℂ) ^ (j.1 + j.2) * Hhol1 (wickCoeff1 j L) (wickCoeff1 j G) (q : ℂ)
      else 0
    have hfib := hm.prod_fiberwise (g := g_row) fun j ↦ by
      by_cases hj : j ∈ deg1Finset d
      · simp only [g_row, hj, ↓reduceIte]
        have h1 := (h1D_mehler (wickCoeff1 j L) (wickCoeff1 j G)
          (measurable_wickCoeff1 j hLm) (measurable_wickCoeff1 j hGm) (hwLL j) (hwGL j)).mul_left
          ((p : ℂ) ^ (j.1 + j.2))
        refine h1.congr_fun fun k ↦ ?_
        rw [inner_hvec2_eq_wickCoeff1 j k hLL (hwLL j),
          inner_hvec2_eq_wickCoeff1 j k hGL (hwGL j)]
        simp only [lam, Complex.conj_ofReal, pow_add]; ring
      · simp only [g_row, hj, ↓reduceIte]
        have hgt : d < j.1 + j.2 := by
          have := mt mem_deg1Finset_iff.2 hj; omega
        have h0 : ∀ k : ℕ × ℕ,
            conj ⟪hvec2 (j, k), hLL.toLp L⟫_ℂ * lam (p : ℂ) (q : ℂ) (j, k) *
              ⟪hvec2 (j, k), hGL.toLp G⟫_ℂ = 0 := fun k ↦ by
          rw [inner_hvec2_eq_wickCoeff1 j k hLL (hwLL j)]
          have hzeq : (hwLL j).toLp (wickCoeff1 j L) = 0 := by
            have hae : wickCoeff1 j L =ᵐ[gaussC] (0 : ℂ → ℂ) :=
              Filter.Eventually.of_forall fun z₂ ↦ hvan j hgt z₂
            simpa using MemLp.toLp_congr (hwLL j) (MemLp.zero) hae
          rw [hzeq, inner_zero_right, map_zero, zero_mul, zero_mul]
        simp_rw [h0]
        exact hasSum_zero
    have hfin : HasSum g_row (∑ j ∈ deg1Finset d, g_row j) :=
      hasSum_sum_of_ne_finset_zero fun j hj ↦ by simp only [g_row, hj, ↓reduceIte]
    have heq := hfib.unique hfin
    rw [heq]; unfold wick1Pair
    exact Finset.sum_congr rfl fun j hj ↦ by simp only [g_row, hj, ↓reduceIte]
  refine ⟨hmain_LG, ?_⟩
  rw [Bm_real_swap hp hq, hmain_LG]
  unfold wick1Pair
  rw [map_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [map_mul, map_pow, Complex.conj_ofReal]
  congr 1
  unfold Hhol1
  rw [← integral_conj]
  have ha2 : q ^ 2 < 1 := by rw [← sq_abs]; exact (sq_lt_one_iff₀ (abs_nonneg q)).2 hq_lt
  have hsymm_k : ∀ x y : ℝ × ℝ, kHol1 (q : ℂ) y x = kHol1 (q : ℂ) x y := fun x y ↦ by
    simp only [kHol1, kExp1]; push_cast; congr 2; ring
  let esw : ((ℝ × ℝ) × (ℝ × ℝ)) ≃ᵐ ((ℝ × ℝ) × (ℝ × ℝ)) := MeasurableEquiv.prodComm
  have hmp_sw : MeasurePreserving esw volume volume := by
    rw [Measure.volume_eq_prod]
    exact Measure.measurePreserving_swap
  have hsw := integral_map_equiv esw
    (fun q' : (ℝ × ℝ) × (ℝ × ℝ) ↦
      conj (wickCoeff1 j G (toC' q'.1)) * wickCoeff1 j L (toC' q'.2) *
        kHol1 (q : ℂ) q'.1 q'.2) (μ := volume)
  rw [hmp_sw.map_eq] at hsw
  rw [hsw]
  refine congrArg (integral _) (funext fun q' ↦ ?_)
  dsimp only [esw, MeasurableEquiv.prodComm, MeasurableEquiv.coe_mk, Equiv.prodComm_apply,
    Prod.swap]
  rw [hsymm_k q'.1 q'.2, kHol1_real ha2 q'.1 q'.2, map_mul, map_mul, Complex.conj_conj,
    Complex.conj_ofReal]
  ring

/-! ### 4. Circle-bound Hardy tail bridge and master projected-quartic & reflected tail theorems -/

private lemma detCost1_pos_of_lt_two {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2) (u : ℝ) :
    0 < detCost1 α u := by
  unfold detCost1
  have h1 : 0 < 1 - α / 2 := by linarith
  have h2 : 0 ≤ α / 2 * u ^ 2 := by positivity
  positivity

private lemma norm_polyKernel_real_le_one {P : ℝ[X]} (hP : l1 P ≤ 1) {t : ℝ}
    (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    ‖polyKernel P (t : ℂ)‖ ≤ 1 := by
  rw [HardyReal.polyKernel_real P ht0, Complex.norm_real, Real.norm_eq_abs]
  exact (HardyReal.abs_mul_eval_le hP ht0 ht1).trans ht1

/-- Generic circle-supremum → Parseval → Hardy `ℓ¹` tail bridge for odd power series:
if `f` is holomorphic on `ball 0 r'` (`1 < ρ < r'`), agrees on `(0, 1)` with the odd series
`∑ h_j t^{2j+1}` (`Summable |h|`), satisfies `‖f z‖ ≤ C` on `sphere 0 ρ`, and
`C ^ 2 * ρ⁻¹ ^ (2 * (2 * K + 1)) ≤ T ^ 2 * (1 - ρ⁻¹ ^ 4)`, then `∑' n, |h (n + K)| ≤ T`. -/
theorem tsum_abs_odd_tail_le_of_sphere_bound {f : ℂ → ℂ} {h : ℕ → ℝ} {ρ r' C T : ℝ} {K : ℕ}
    (hρ1 : 1 < ρ) (hρr : ρ < r') (hT0 : 0 ≤ T)
    (hf : DifferentiableOn ℂ f (Metric.ball 0 r'))
    (hs : Summable fun j ↦ |h j|)
    (hreal : ∀ t : ℝ, 0 < t → t < 1 →
      HasSum (fun j ↦ (h j : ℂ) * (t : ℂ) ^ (2 * j + 1)) (f t))
    (hsph : ∀ z ∈ Metric.sphere (0 : ℂ) ρ, ‖f z‖ ≤ C)
    (hcmp : C ^ 2 * ρ⁻¹ ^ (2 * (2 * K + 1)) ≤ T ^ 2 * (1 - ρ⁻¹ ^ 4)) :
    ∑' n, |h (n + K)| ≤ T := by
  have hρ0 : 0 < ρ := zero_lt_one.trans hρ1
  have hr1 : 1 < r' := hρ1.trans hρr
  have hball := hasSum_odd_of_eqOn_real hr1 hf hs hreal
  have hmaps_sph : ∀ θ : ℝ, (ρ : ℂ) * cexp ((θ : ℂ) * I) ∈ Metric.sphere (0 : ℂ) ρ := fun θ ↦ by
    rw [Metric.mem_sphere, dist_zero_right, norm_mul, Complex.norm_of_nonneg hρ0.le,
      Complex.norm_exp_ofReal_mul_I, mul_one]
  have hmaps_ball : ∀ θ : ℝ, (ρ : ℂ) * cexp ((θ : ℂ) * I) ∈ Metric.ball (0 : ℂ) r' := fun θ ↦ by
    rw [Metric.mem_ball, dist_zero_right, norm_mul, Complex.norm_of_nonneg hρ0.le,
      Complex.norm_exp_ofReal_mul_I, mul_one]
    exact hρr
  have hγ_cont : Continuous (fun θ : ℝ ↦ (ρ : ℂ) * cexp ((θ : ℂ) * I)) := by fun_prop
  have hcont : Continuous (fun θ : ℝ ↦ ‖f ((ρ : ℂ) * cexp ((θ : ℂ) * I))‖ ^ 2) :=
    (continuous_norm.comp (hf.continuousOn.comp_continuous hγ_cont hmaps_ball)).pow 2
  have hmean : (2 * π)⁻¹ * ∫ θ in (0 : ℝ)..2 * π,
      ‖f ((ρ : ℂ) * cexp ((θ : ℂ) * I))‖ ^ 2 ≤ C ^ 2 := by
    have h2pi : (0 : ℝ) < 2 * π := by positivity
    have hint : ∫ θ in (0 : ℝ)..2 * π, ‖f ((ρ : ℂ) * cexp ((θ : ℂ) * I))‖ ^ 2 ≤
        ∫ _ in (0 : ℝ)..2 * π, C ^ 2 :=
      intervalIntegral.integral_mono_on h2pi.le (hcont.intervalIntegrable 0 (2 * π))
        intervalIntegrable_const fun θ _ ↦
          pow_le_pow_left₀ (norm_nonneg _) (hsph _ (hmaps_sph θ)) 2
    rw [intervalIntegral.integral_const, sub_zero, smul_eq_mul] at hint
    calc (2 * π)⁻¹ * ∫ θ in (0 : ℝ)..2 * π, ‖f ((ρ : ℂ) * cexp ((θ : ℂ) * I))‖ ^ 2
        ≤ (2 * π)⁻¹ * ((2 * π) * C ^ 2) :=
          mul_le_mul_of_nonneg_left hint (inv_nonneg.2 h2pi.le)
      _ = C ^ 2 := inv_mul_cancel_left₀ h2pi.ne' (C ^ 2)
  have hB := sum_sq_le_of_mean_le (fun θ ↦ hball _ (hmaps_ball θ))
    (summable_abs_of_hasSum_ball hρ0.le hρr hball) hmean
  exact hardy_tail h ρ hρ1 (C ^ 2) hB K T hT0 hcmp

private lemma tsum_abs_two_split_le {h h₁ h₂ : ℕ → ℝ} {T₁ T₂ : ℝ} (K : ℕ)
    (heq : ∀ j, h j = h₁ j + h₂ j)
    (hs₁ : Summable fun j ↦ |h₁ j|) (hs₂ : Summable fun j ↦ |h₂ j|)
    (hT₁ : ∑' n, |h₁ (n + K)| ≤ T₁) (hT₂ : ∑' n, |h₂ (n + K)| ≤ T₂) :
    ∑' n, |h (n + K)| ≤ T₁ + T₂ := by
  have hs₁' : Summable fun n ↦ |h₁ (n + K)| := (summable_nat_add_iff K).2 hs₁
  have hs₂' : Summable fun n ↦ |h₂ (n + K)| := (summable_nat_add_iff K).2 hs₂
  have hpt : ∀ n, |h (n + K)| ≤ |h₁ (n + K)| + |h₂ (n + K)| := fun n ↦ by
    rw [heq]; exact abs_add_le _ _
  have hs' : Summable fun n ↦ |h (n + K)| :=
    Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) hpt (hs₁'.add hs₂')
  calc ∑' n, |h (n + K)|
      ≤ ∑' n, (|h₁ (n + K)| + |h₂ (n + K)|) := hs'.tsum_le_tsum hpt (hs₁'.add hs₂')
    _ = (∑' n, |h₁ (n + K)|) + ∑' n, |h₂ (n + K)| := hs₁'.tsum_add hs₂'
    _ ≤ T₁ + T₂ := add_le_add hT₁ hT₂

private lemma tsum_abs_four_split_le {h h₁ h₂ h₃ h₄ : ℕ → ℝ} {T₁ T₂ T₃ T₄ : ℝ} (K : ℕ)
    (heq : ∀ j, h j = h₁ j + h₂ j + h₃ j + h₄ j)
    (hs₁ : Summable fun j ↦ |h₁ j|) (hs₂ : Summable fun j ↦ |h₂ j|)
    (hs₃ : Summable fun j ↦ |h₃ j|) (hs₄ : Summable fun j ↦ |h₄ j|)
    (hT₁ : ∑' n, |h₁ (n + K)| ≤ T₁) (hT₂ : ∑' n, |h₂ (n + K)| ≤ T₂)
    (hT₃ : ∑' n, |h₃ (n + K)| ≤ T₃) (hT₄ : ∑' n, |h₄ (n + K)| ≤ T₄) :
    ∑' n, |h (n + K)| ≤ T₁ + T₂ + T₃ + T₄ := by
  have h12 := tsum_abs_two_split_le (h := fun j ↦ h₁ j + h₂ j) K (fun _ ↦ rfl) hs₁ hs₂ hT₁ hT₂
  have h123 := tsum_abs_two_split_le (h := fun j ↦ h₁ j + h₂ j + h₃ j) K (fun _ ↦ rfl)
    (Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) (fun _ ↦ abs_add_le _ _) (hs₁.add hs₂))
    hs₃ h12 hT₃
  exact tsum_abs_two_split_le K heq
    (Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) (fun _ ↦ abs_add_le _ _)
      ((Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) (fun _ ↦ abs_add_le _ _)
        (hs₁.add hs₂)).add hs₃))
    hs₄ h123 hT₄

/-- **Master projected-quartic Hardy tail theorem** (`projection §§2–4`, `joint-cells §3`,
`check.py` `verify_quartic_tail`): combines the phase-split + 2D weighted-Wick decomposition
`F = S + U + E` at rate `α = 2 * jQ` (`0 < α ≤ 1`), the three Q1 degree-2 Taylor-model contour
checks (`weightedQ1Block{1,2,3}OK`), the rectangular `1 × 1`, `2 × 1`, `2 × 2` weighted-`L²` Schur
bounds, and the weighted polynomial `l1w` bound on `S` into a certified `ℓ¹` tail bound
`∑' n, |bivarKernel (ofListQ pl) (ofListQ ql) (energy F_sm) (n + K)| ≤ T₁ + T₂ + T₃ + T_poly`. -/
theorem quartic_projected_tail_le
    {ctQ stQ seQ ceQ : ℚ} (hd : (ctQ : ℝ) ^ 2 + (stQ : ℝ) ^ 2 = 1)
    (he : (seQ : ℝ) ^ 2 + (ceQ : ℝ) ^ 2 = 1)
    {pl ql : List ℚ} (hP : l1 (ofListQ pl) ≤ 1) (hQ : l1 (ofListQ ql) ≤ 1)
    {jQ : ℚ} (hj0 : 0 < (jQ : ℝ)) (hj_half : 2 * (jQ : ℝ) ≤ 1)
    {rho1Q m1Q rho2Q m2Q rho3Q m3Q : ℚ}
    (hrho1 : 1 < (rho1Q : ℝ)) (hrho2 : 1 < (rho2Q : ℝ)) (hrho3 : 1 < (rho3Q : ℝ))
    (hm1_0 : 0 ≤ (m1Q : ℝ)) (hm2_0 : 0 ≤ (m2Q : ℝ)) (hm3_0 : 0 ≤ (m3Q : ℝ))
    {k1 k2 k3 : ℕ} {steps1 steps2 steps3 : List ℕ}
    (hok1 : weightedQ1Block1OK ctQ stQ seQ pl ql rho1Q jQ m1Q k1 steps1 = true)
    (hok2 : weightedQ1Block2OK ctQ stQ seQ pl ql rho2Q jQ m2Q k2 steps2 = true)
    (hok3 : weightedQ1Block3OK ctQ stQ seQ pl ql rho3Q jQ m3Q k3 steps3 = true)
    {F : ℂ × ℂ → ℂ} (hFm : Measurable F) (hF1 : ∀ u, ‖F u‖ ≤ 1)
    (hFch : ∀ c u, ‖c‖ = 1 → F (rot2 c u) = c * F u)
    {N d K : ℕ} (hdN : 2 * N ≤ d + 1)
    {S_idx : Finset Idx2}
    (hS_no_ph : ∀ i ∈ S_idx, i.1.1 ≠ i.1.2 + 1)
    (hS_deg : ∀ i ∈ S_idx, i.1.1 + i.1.2 + i.2.1 + i.2.2 ≤ d)
    (hS_ch : ∀ i ∈ S_idx, i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1)
    {E_phase E_res C_poly : ℝ}
    (hEres0 : 0 ≤ E_res) (hCpoly0 : 0 ≤ C_poly)
    (hEph : ∫ z, ‖phaseRes1 (2 * (jQ : ℝ)) N z‖ ^ 2 ∂(muAlpha (2 * (jQ : ℝ))) ≤ E_phase)
    (hEres : ∫ u, ‖resE2 (2 * (jQ : ℝ)) (2 * (jQ : ℝ)) S_idx F u‖ ^ 2
      ∂(muAlpha2 (2 * (jQ : ℝ)) (2 * (jQ : ℝ))) ≤ E_res)
    (hCpoly : ((2 * (jQ : ℝ))⁻¹ * (2 * (jQ : ℝ))⁻¹) *
      (1 + ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 (2 * (jQ : ℝ)) (2 * (jQ : ℝ)))) ≤ C_poly ^ 2)
    {r_poly b_poly T₁ T₂ T₃ T_poly : ℝ}
    (hT₁0 : 0 ≤ T₁) (hT₂0 : 0 ≤ T₂) (hT₃0 : 0 ≤ T₃)
    (hr_poly1 : 1 ≤ r_poly) (hb_poly1 : 1 ≤ b_poly)
    (hP_w : r_poly * l1w (r_poly ^ 2) (ofListQ pl) ≤ b_poly)
    (hQ_w : r_poly * l1w (r_poly ^ 2) (ofListQ ql) ≤ b_poly)
    (hcmp1 : ((m1Q : ℝ) * E_phase) ^ 2 * (rho1Q : ℝ)⁻¹ ^ (2 * (2 * K + 1)) ≤
      T₁ ^ 2 * (1 - (rho1Q : ℝ)⁻¹ ^ 4))
    (hcmp2 : (2 * (m2Q : ℝ) * √(E_phase * E_res)) ^ 2 * (rho2Q : ℝ)⁻¹ ^ (2 * (2 * K + 1)) ≤
      T₂ ^ 2 * (1 - (rho2Q : ℝ)⁻¹ ^ 4))
    (hcmp3 : ((m3Q : ℝ) * E_res) ^ 2 * (rho3Q : ℝ)⁻¹ ^ (2 * (2 * K + 1)) ≤
      T₃ ^ 2 * (1 - (rho3Q : ℝ)⁻¹ ^ 4))
    (hcmp_poly : (2 * C_poly + C_poly ^ 2) * b_poly ^ d * r_poly⁻¹ ^ (2 * K + 1) ≤ T_poly) :
    ∑' n, |bivarKernel (ofListQ pl) (ofListQ ql)
      (energy ((memLp_smoothMap (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) (ceQ : ℝ) hFm hF1).toLp
        (smoothMap (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) (ceQ : ℝ) F))) (n + K)| ≤
      T₁ + T₂ + T₃ + T_poly := by
  let ct := (ctQ : ℝ); let st := (stQ : ℝ); let se := (seQ : ℝ); let ce := (ceQ : ℝ)
  let P := ofListQ pl; let Q := ofListQ ql
  let α := 2 * (jQ : ℝ)
  have hα0 : 0 < α := by dsimp [α]; linarith
  have hα1 : α ≤ 1 := hj_half
  have hα2 : α < 2 := by linarith
  have hj1 : (jQ : ℝ) < 1 := by linarith
  have := isProbabilityMeasure_muAlpha2 hα0 hα0
  -- Decompose `F = (U + E) + S`
  let u₁ : ℂ → ℂ := phaseRes1 α N
  let U : ℂ × ℂ → ℂ := phaseU2 α N
  let E : ℂ × ℂ → ℂ := resE2 α α S_idx F
  let S : ℂ × ℂ → ℂ := polyS2 α α N S_idx F
  have hu₁_m : Measurable u₁ := measurable_phaseRes1 α N
  have hUm : Measurable U := measurable_phaseU2 α N
  have hEm : Measurable E := measurable_resE2 α α S_idx hFm
  have hSm : Measurable S := measurable_polyS2 α α N S_idx F
  have hFL_mu2 : MemLp F 2 mu2 :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hFL_α : MemLp F 2 (muAlpha2 α α) :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hPL_α : MemLp phase2 2 (muAlpha2 α α) :=
    MemLp.of_bound measurable_phase2.aestronglyMeasurable 1
      (Filter.Eventually.of_forall norm_phase2_le)
  have hu₁_i_α : Integrable (fun z ↦ ‖u₁ z‖ ^ 2) (muAlpha α) :=
    (memLp_phaseRes1 hα0 N).integrable_norm_pow (by norm_num)
  have hu₁L_g : MemLp u₁ 2 gaussC :=
    (memLp_two_iff_integrable_sq_norm hu₁_m.aestronglyMeasurable).2
      (integral_norm_sq_gaussC_le hα0 hα1 hu₁_m hu₁_i_α).1
  have hUL_mu2 : MemLp U 2 mu2 := hu₁L_g.comp_measurePreserving measurePreserving_fst
  have hEL_α : MemLp E 2 (muAlpha2 α α) :=
    (hFL_α.sub hPL_α).sub (memLp_projL2 hα0 hα0 S_idx F)
  have hEi_α : Integrable (fun u ↦ ‖E u‖ ^ 2) (muAlpha2 α α) :=
    hEL_α.integrable_norm_pow (by norm_num)
  have hEL_mu2 : MemLp E 2 mu2 :=
    (memLp_two_iff_integrable_sq_norm hEm.aestronglyMeasurable).2
      (integral_norm_sq_mu2_le hα0 hα1 hα0 hα1 hEm hEi_α).1
  have hS_poly : IsPoly2Deg d S := isPoly2Deg_polyS2 α α hdN hS_deg F
  have hSL_mu2 : MemLp S 2 mu2 := hS_poly.memLp
  -- Smoothed `L²(mu2)` components and charge-1 properties
  have hFsm : MemLp (smoothMap ct st se ce F) 2 mu2 := memLp_smoothMap ct st se ce hFm hF1
  obtain ⟨hUsm, _⟩ := memLp_smoothMap_of_memLp hd he hUm hUL_mu2
  obtain ⟨hEsm, _⟩ := memLp_smoothMap_of_memLp hd he hEm hEL_mu2
  obtain ⟨hSsm, hSsm_le⟩ := memLp_smoothMap_of_memLp hd he hSm hSL_mu2
  obtain ⟨hUEsm, _⟩ := memLp_smoothMap_of_memLp (F := fun u ↦ U u + E u) hd he
    (hUm.add hEm) (hUL_mu2.add hEL_mu2)
  let F_lp := hFsm.toLp (smoothMap ct st se ce F)
  let U_lp := hUsm.toLp (smoothMap ct st se ce U)
  let E_lp := hEsm.toLp (smoothMap ct st se ce E)
  let S_lp := hSsm.toLp (smoothMap ct st se ce S)
  let UE_lp := hUEsm.toLp (smoothMap ct st se ce (fun u ↦ U u + E u))
  have hUE_eq : UE_lp = U_lp + E_lp :=
    toLp_smoothMap_add hd he hUL_mu2 hEL_mu2 hUsm hEsm hUEsm
  have hF_fun_eq : F = fun u ↦ (U u + E u) + S u := by
    funext u; rw [phase_split_decomp α α N S_idx F u]; dsimp only [U, E, S]; ring
  have hF_lp_eq : F_lp = (U_lp + E_lp) + S_lp := by
    have hUEL : MemLp (fun u ↦ U u + E u) 2 mu2 := hUL_mu2.add hEL_mu2
    obtain ⟨hFsm', _⟩ := memLp_smoothMap_of_memLp (F := fun u ↦ (U u + E u) + S u) hd he
      ((hUm.add hEm).add hSm) (hUEL.add hSL_mu2)
    have h1 : F_lp = hFsm'.toLp (smoothMap ct st se ce (fun u ↦ (U u + E u) + S u)) :=
      MemLp.toLp_congr hFsm hFsm'
        (Filter.Eventually.of_forall fun x ↦ by rw [hF_fun_eq])
    rw [h1, toLp_smoothMap_add hd he hUEL hSL_mu2 hUEsm hSsm hFsm']
    exact congrArg (· + S_lp) hUE_eq
  have hU_ch : ChargeOne U_lp :=
    chargeOne_toLp hUsm fun c x hc ↦
      smoothMap_rot2 ct st se ce (fun _ v hc' ↦ phaseU2_rot2 α N hc' v) hc x
  have hE_ch : ChargeOne E_lp :=
    chargeOne_toLp hEsm fun c x hc ↦
      smoothMap_rot2 ct st se ce (fun _ v hc' ↦ resE2_rot2 α α hS_ch hFch hc' v) hc x
  have hS_ch_lp : ChargeOne S_lp :=
    chargeOne_toLp hSsm fun c x hc ↦
      smoothMap_rot2 ct st se ce (fun _ v hc' ↦ polyS2_rot2 α α N hS_ch F hc' v) hc x
  -- Four-term decomposition of `bivarKernel P Q (energy F_lp)`
  have hbk_split : ∀ j, bivarKernel P Q (energy F_lp) j =
      bivarKernel P Q (energy U_lp) j +
        bivarKernel P Q (fun nm ↦ 2 * symCross E_lp U_lp nm) j +
        bivarKernel P Q (energy E_lp) j +
        bivarKernel P Q (polyCross S_lp F_lp) j := fun j ↦ by
    have hadd1 := bivarKernel_energy_add P Q hP hQ (U_lp + E_lp) S_lp j
    rw [← hF_lp_eq] at hadd1
    have hp0 : ‖polyKernel P (0 : ℂ)‖ ≤ 1 := by simp [polyKernel]
    have hq0 : ‖polyKernel Q (0 : ℂ)‖ ≤ 1 := by simp [polyKernel]
    have hadd2 := (hasSum_bivarKernel_two_symCross_real hE_ch hU_ch hP hQ
      le_rfl zero_le_one hp0 hq0).1 j
    rw [hadd1, hadd2]
  -- Rotated residual `Erot` on `muAlpha2 α α`
  let Erot : ℂ × ℂ → ℂ := fun u ↦ E (uRot ct st u)
  have hErot_m : Measurable Erot := hEm.comp (by unfold uRot; fun_prop)
  have hmp_rot_α := measurePreserving_uRot_muAlpha2 (α := α) hα0 hd
  have hErot_i_α : Integrable (fun u ↦ ‖Erot u‖ ^ 2) (muAlpha2 α α) :=
    (hmp_rot_α.integrable_comp (hEm.norm.pow_const 2).aestronglyMeasurable).2 hEi_α
  have hErot_le : ∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α) ≤ E_res := by
    have hm_eq := hmp_rot_α.map_eq
    have heq_int : ∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α) = ∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α α) := by
      symm
      conv_lhs => rw [← hm_eq]
      exact integral_map hmp_rot_α.measurable.aemeasurable
        (by rw [hm_eq]; exact hEi_α.aestronglyMeasurable)
    exact heq_int.trans_le hEres
  -- Differentiability of `RtGen` entries
  let R : ℂ → Sym2C := RtGen (m00Sym ct st se) (m01Sym ct st se) (m11Sym ct st se) P Q
  have hodd_diff : ∀ S : ℝ[X], Differentiable ℂ fun z : ℂ ↦ z * Polynomial.aeval (z ^ 2) S :=
    fun S ↦ by
      have hev : (fun z : ℂ ↦ Polynomial.aeval (z ^ 2) S) =
          fun z : ℂ ↦ (S.map (algebraMap ℝ ℂ)).eval (z ^ 2) := by
        funext z; rw [Polynomial.aeval_def, Polynomial.eval₂_eq_eval_map]
      have h2 : Differentiable ℂ fun z : ℂ ↦ Polynomial.aeval (z ^ 2) S := by
        rw [hev]; simp_rw [Polynomial.eval_eq_sum_range]; fun_prop
      exact differentiable_id.mul h2
  have hRa : Differentiable ℂ fun z ↦ (R z).a :=
    ((differentiable_const _).mul (hodd_diff P)).add ((differentiable_const _).mul (hodd_diff Q))
  have hRb : Differentiable ℂ fun z ↦ (R z).b :=
    ((differentiable_const _).mul (hodd_diff P)).add ((differentiable_const _).mul (hodd_diff Q))
  have hRc : Differentiable ℂ fun z ↦ (R z).c :=
    ((differentiable_const _).mul (hodd_diff P)).add ((differentiable_const _).mul (hodd_diff Q))
  have hxy1_diff : Differentiable ℂ fun z ↦ (projVec21 ct st (R z)).1 :=
    (hRa.const_mul _).add (hRb.const_mul _)
  have hxy2_diff : Differentiable ℂ fun z ↦ (projVec21 ct st (R z)).2 :=
    (hRb.const_mul _).add (hRc.const_mul _)
  have hsc1_diff : Differentiable ℂ fun z ↦ projScal1 ct st (R z) :=
    (hxy1_diff.const_mul _).add (hxy2_diff.const_mul _)
  -- Block 1 (`k = 1`): `energy U_lp`
  have hs_b1 : Summable fun j ↦ |bivarKernel P Q (energy U_lp) j| :=
    summable_abs_bivarKernel P Q hP hQ _ (summable_abs_energy U_lp)
  have hsph1 := sphere_of_weightedQ1Block1OK (zero_lt_one.trans hrho1) hj0 hj1 hok1
  obtain ⟨r1', hr1', hadm1⟩ := exists_ball_admissible1_of_sphere (zero_lt_one.trans hrho1)
    hsc1_diff fun z hz ↦ (hsph1 z hz).1
  have hdiff1 := differentiableOn_Hhol1_weighted hα0 Metric.isOpen_ball
    hsc1_diff.differentiableOn hadm1 hu₁_m hu₁_m hu₁_i_α hu₁_i_α
  have hT1_bound : ∑' n, |bivarKernel P Q (energy U_lp) (n + K)| ≤ T₁ := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hrho1 hr1' hT₁0 hdiff1 hs_b1
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp1
    · have hp := norm_polyKernel_real_le_one hP ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one hQ ht0.le ht1.le
      have hz : ‖(t : ℂ)‖ ≤ 1 := by
        rw [Complex.norm_real, Real.norm_of_nonneg ht0.le]; exact ht1.le
      have hBm := Bm_polyKernel hU_ch hP hQ hz hp hq
      have hId := Bm_smoothMap_fst_fst_eq_Hhol1 hd he hu₁_m hu₁L_g hUsm hP hQ ht0 ht1 hp hq
      have hs := hasSum_radialKernel_real hs_b1 ht0.le ht1.le
      rw [← hBm] at hs
      convert hs using 1
      exact hId.symm
    · obtain ⟨ha, hdc⟩ := hsph1 z hz
      have hschur := norm_Hhol1_le hα0 ha hu₁_m hu₁_m hu₁_i_α hu₁_i_α
      have hA0 : 0 ≤ ∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α) := integral_nonneg fun _ ↦ sq_nonneg _
      calc ‖Hhol1 u₁ u₁ (projScal1 ct st (R z))‖
          ≤ detCost1 α ‖projScal1 ct st (R z)‖ *
              (√(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α)) * √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α))) := by
            simpa only [mul_assoc] using hschur
        _ ≤ (m1Q : ℝ) * (√(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α)) * √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α))) :=
            mul_le_mul_of_nonneg_right hdc (by positivity)
        _ = (m1Q : ℝ) * ∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α) := by rw [Real.mul_self_sqrt hA0]
        _ ≤ (m1Q : ℝ) * E_phase := mul_le_mul_of_nonneg_left hEph hm1_0
  -- Block 2 (`k = 2`): `2 * symCross E_lp U_lp`
  have hs2_sc : Summable fun nm ↦ |2 * symCross E_lp U_lp nm| := by
    simpa only [abs_mul, Nat.abs_ofNat] using (summable_abs_symCross E_lp U_lp).1.mul_left 2
  have hs_b2 : Summable fun j ↦ |bivarKernel P Q (fun nm ↦ 2 * symCross E_lp U_lp nm) j| :=
    summable_abs_bivarKernel P Q hP hQ _ hs2_sc
  have hsph2 := sphere_of_weightedQ1Block2OK (zero_lt_one.trans hrho2) hj0 hj1 hm2_0 hok2
  obtain ⟨r2', hr2', hadm2⟩ := exists_ball_admissible21_of_sphere (zero_lt_one.trans hrho2)
    hxy1_diff hxy2_diff fun z hz ↦ (hsph2 z hz).1
  have hErot_cj_m : Measurable (fun u ↦ conj (Erot u)) :=
    Complex.continuous_conj.measurable.comp hErot_m
  have hu₁_cj_m : Measurable (fun z ↦ conj (u₁ z)) :=
    Complex.continuous_conj.measurable.comp hu₁_m
  have hErot_cj_i : Integrable (fun u ↦ ‖conj (Erot u)‖ ^ 2) (muAlpha2 α α) := by
    simpa only [Complex.norm_conj] using hErot_i_α
  have hu₁_cj_i : Integrable (fun z ↦ ‖conj (u₁ z)‖ ^ 2) (muAlpha α) := by
    simpa only [Complex.norm_conj] using hu₁_i_α
  have hdiff2 : DifferentiableOn ℂ
      (fun z ↦ Hhol21 Erot u₁ (projVec21 ct st (R z)) +
        Hhol21 (fun u ↦ conj (Erot u)) (fun w ↦ conj (u₁ w)) (projVec21 ct st (R z)))
      (Metric.ball 0 r2') :=
    (differentiableOn_Hhol21_weighted hα0 hα2 Metric.isOpen_ball
      hxy1_diff.differentiableOn hxy2_diff.differentiableOn hadm2
      hErot_m hu₁_m hErot_i_α hu₁_i_α).add
    (differentiableOn_Hhol21_weighted hα0 hα2 Metric.isOpen_ball
      hxy1_diff.differentiableOn hxy2_diff.differentiableOn hadm2
      hErot_cj_m hu₁_cj_m hErot_cj_i hu₁_cj_i)
  have hT2_bound : ∑' n,
      |bivarKernel P Q (fun nm ↦ 2 * symCross E_lp U_lp nm) (n + K)| ≤ T₂ := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hrho2 hr2' hT₂0 hdiff2 hs_b2
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp2
    · have hp := norm_polyKernel_real_le_one hP ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one hQ ht0.le ht1.le
      have hs := (hasSum_bivarKernel_two_symCross_real hE_ch hU_ch hP hQ ht0.le ht1.le hp hq).2
      obtain ⟨hId1, hId2⟩ :=
        Bm_smoothMap_fst_eq_Hhol21 hd he hEm hu₁_m hEL_mu2 hu₁L_g hEsm hUsm hP hQ ht0 ht1 hp hq
      convert hs using 1
      exact (congrArg₂ (· + ·) hId1 hId2).symm
    · obtain ⟨ha, hdc⟩ := hsph2 z hz
      have hb_pos := norm_Hhol21_le hα0 hα2 ha hErot_m hu₁_m hErot_i_α hu₁_i_α
      have hb_neg := norm_Hhol21_le hα0 hα2 ha hErot_cj_m hu₁_cj_m hErot_cj_i hu₁_cj_i
      simp only [Complex.norm_conj] at hb_neg
      have hprod_le : √(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) *
          √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α)) ≤ √(E_phase * E_res) := by
        rw [← Real.sqrt_mul (integral_nonneg fun _ ↦ sq_nonneg _), mul_comm E_phase E_res]
        exact Real.sqrt_le_sqrt (mul_le_mul hErot_le hEph
          (integral_nonneg fun _ ↦ sq_nonneg _) hEres0)
      have h1 : ‖Hhol21 Erot u₁ (projVec21 ct st (R z))‖ ≤ (m2Q : ℝ) * √(E_phase * E_res) := by
        calc ‖Hhol21 Erot u₁ (projVec21 ct st (R z))‖
            ≤ detCost21 α (projVec21 ct st (R z)) *
                (√(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) * √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α))) := by
              simpa only [mul_assoc] using hb_pos
          _ ≤ (m2Q : ℝ) *
                (√(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) * √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α))) :=
              mul_le_mul_of_nonneg_right hdc (by positivity)
          _ ≤ (m2Q : ℝ) * √(E_phase * E_res) := mul_le_mul_of_nonneg_left hprod_le hm2_0
      have h2 : ‖Hhol21 (fun u ↦ conj (Erot u)) (fun w ↦ conj (u₁ w)) (projVec21 ct st (R z))‖ ≤
          (m2Q : ℝ) * √(E_phase * E_res) := by
        calc ‖Hhol21 (fun u ↦ conj (Erot u)) (fun w ↦ conj (u₁ w)) (projVec21 ct st (R z))‖
            ≤ detCost21 α (projVec21 ct st (R z)) *
                (√(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) * √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α))) := by
              simpa only [mul_assoc] using hb_neg
          _ ≤ (m2Q : ℝ) *
                (√(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) * √(∫ w, ‖u₁ w‖ ^ 2 ∂(muAlpha α))) :=
              mul_le_mul_of_nonneg_right hdc (by positivity)
          _ ≤ (m2Q : ℝ) * √(E_phase * E_res) := mul_le_mul_of_nonneg_left hprod_le hm2_0
      calc ‖Hhol21 Erot u₁ (projVec21 ct st (R z)) +
              Hhol21 (fun u ↦ conj (Erot u)) (fun w ↦ conj (u₁ w)) (projVec21 ct st (R z))‖
          ≤ ‖Hhol21 Erot u₁ (projVec21 ct st (R z))‖ +
              ‖Hhol21 (fun u ↦ conj (Erot u)) (fun w ↦ conj (u₁ w)) (projVec21 ct st (R z))‖ :=
            norm_add_le _ _
        _ ≤ (m2Q : ℝ) * √(E_phase * E_res) + (m2Q : ℝ) * √(E_phase * E_res) := add_le_add h1 h2
        _ = 2 * (m2Q : ℝ) * √(E_phase * E_res) := by ring
  -- Block 3 (`k = 3`): `energy E_lp`
  have hs_b3 : Summable fun j ↦ |bivarKernel P Q (energy E_lp) j| :=
    summable_abs_bivarKernel P Q hP hQ _ (summable_abs_energy E_lp)
  have hsph3 := sphere_of_weightedQ1Block3OK (zero_lt_one.trans hrho3) hj0 hj1 hok3
  obtain ⟨r3', hr3', hadm3⟩ := exists_ball_admissible22_of_sphere (zero_lt_one.trans hrho3)
    hRa hRb hRc fun z hz ↦ (hsph3 z hz).1
  have hdiff3 := differentiableOn_HholPair_weighted hα0 hα2 Metric.isOpen_ball
    hRa.differentiableOn hRb.differentiableOn hRc.differentiableOn hadm3
    hErot_m hErot_m hErot_i_α hErot_i_α
  have hT3_bound : ∑' n, |bivarKernel P Q (energy E_lp) (n + K)| ≤ T₃ := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hrho3 hr3' hT₃0 hdiff3 hs_b3
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp3
    · have hp := norm_polyKernel_real_le_one hP ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one hQ ht0.le ht1.le
      have hz : ‖(t : ℂ)‖ ≤ 1 := by
        rw [Complex.norm_real, Real.norm_of_nonneg ht0.le]; exact ht1.le
      have hBm := Bm_polyKernel hE_ch hP hQ hz hp hq
      have hId := Bm_smoothMap_eq_HholPair hd he hEm hEm hEL_mu2 hEL_mu2 hEsm hEsm
        hP hQ ht0 ht1 hp hq
      have hs := hasSum_radialKernel_real hs_b3 ht0.le ht1.le
      rwa [← hBm, hId] at hs
    · obtain ⟨ha, hdc⟩ := hsph3 z hz
      have hschur := norm_HholPair_weighted_le hα0 hα2 ha hErot_m hErot_m hErot_i_α hErot_i_α
      have hA0 : 0 ≤ ∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α) := integral_nonneg fun _ ↦ sq_nonneg _
      calc ‖HholPair Erot Erot (R z)‖
          ≤ detCost22 α (R z) *
              (√(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) * √(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α))) := by
            simpa only [mul_assoc] using hschur
        _ ≤ (m3Q : ℝ) *
              (√(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α)) * √(∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α))) :=
            mul_le_mul_of_nonneg_right hdc (by positivity)
        _ = (m3Q : ℝ) * ∫ u, ‖Erot u‖ ^ 2 ∂(muAlpha2 α α) := by rw [Real.mul_self_sqrt hA0]
        _ ≤ (m3Q : ℝ) * E_res := mul_le_mul_of_nonneg_left hErot_le hm3_0
  -- Block 4 (low-degree polynomial): `polyCross S_lp F_lp`
  have hs_b4 : Summable fun j ↦ |bivarKernel P Q (polyCross S_lp F_lp) j| :=
    summable_abs_bivarKernel P Q hP hQ _ (summable_abs_polyCross S_lp F_lp).1
  have hS_norm_le : ‖S_lp‖ ≤ C_poly :=
    norm_toLp_le_of_integral_sq_le hSsm hCpoly0
      (hSsm_le.trans ((integral_norm_polyS2_sq_mu2_le hα0 hα1 hα0 hα1 N hS_no_ph hFL_α).trans
        hCpoly))
  have hF_norm_le : ‖F_lp‖ ≤ 1 :=
    norm_toLp_le_of_integral_sq_le hFsm zero_le_one (by
      calc ∫ x, ‖smoothMap ct st se ce F x‖ ^ 2 ∂mu2
          ≤ ∫ _x, (1 : ℝ) ^ 2 ∂mu2 :=
            integral_mono
              (hFsm.integrable_norm_pow (by norm_num))
              (integrable_const _)
              fun x ↦ pow_le_pow_left₀ (norm_nonneg _) (norm_smoothMap_le ct st se ce hF1 x) 2
        _ = 1 ^ 2 := by simp)
  have hpc_tot : ∑' p, |polyCross S_lp F_lp p| ≤ 2 * C_poly + C_poly ^ 2 := by
    refine (summable_abs_polyCross S_lp F_lp).2.trans ?_
    have hmul : ‖S_lp‖ * ‖F_lp‖ ≤ C_poly * 1 :=
      mul_le_mul hS_norm_le hF_norm_le (norm_nonneg _) hCpoly0
    have hsq : ‖S_lp‖ ^ 2 ≤ C_poly ^ 2 := pow_le_pow_left₀ (norm_nonneg _) hS_norm_le 2
    linarith
  have hTpoly_bound : ∑' n, |bivarKernel P Q (polyCross S_lp F_lp) (n + K)| ≤ T_poly := by
    have h1 := tsum_abs_bivarKernel_deg_le P Q
      (fun p hp ↦ polyCross_eq_zero_of_even hS_ch_lp hp)
      (fun p hp ↦ polyCross_eq_zero_of_gt (hS_poly.smoothMap ct st se ce) hSsm F_lp hp)
      hr_poly1 hb_poly1 hP_w hQ_w K
    refine h1.trans (le_trans ?_ hcmp_poly)
    exact mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hpc_tot (pow_nonneg (zero_le_one.trans hb_poly1) d))
      (pow_nonneg (inv_nonneg.2 (zero_lt_one.trans_le hr_poly1).le) (2 * K + 1))
  exact tsum_abs_four_split_le K hbk_split hs_b1 hs_b2 hs_b3 hs_b4
    hT1_bound hT2_bound hT3_bound hTpoly_bound

/-- Reflected linear-minus-cubic preprocessor `P_s(X) = s - (1 - s) X` so that
`t * P_s(t²) = reflCubic s t = s t - (1 - s) t³`. -/
def reflPoly (s : ℝ) : ℝ[X] :=
  Polynomial.C s - Polynomial.C (1 - s) * Polynomial.X

lemma l1_reflPoly_le_one {s : ℝ} (hs0 : 0 ≤ s) (hs1 : s ≤ 1) :
    l1 (reflPoly s) ≤ 1 := by
  have heq : reflPoly s = Polynomial.C s + Polynomial.C (-(1 - s)) * Polynomial.X := by
    rw [reflPoly, sub_eq_add_neg, ← neg_mul, Polynomial.C_neg]
  rw [heq]
  calc l1 (Polynomial.C s + Polynomial.C (-(1 - s)) * Polynomial.X)
      ≤ l1 (Polynomial.C s) + l1 (Polynomial.C (-(1 - s)) * Polynomial.X) := l1_add_le _ _
    _ ≤ l1 (Polynomial.C s) + l1 (Polynomial.C (-(1 - s))) * l1 (Polynomial.X : ℝ[X]) :=
        add_le_add le_rfl (l1_mul_le _ _)
    _ = |s| + |-(1 - s)| * 1 := by rw [l1_C, l1_C, l1_X]
    _ = 1 := by rw [abs_of_nonneg hs0, abs_neg, abs_of_nonneg (sub_nonneg.2 hs1)]; ring

lemma RtGen_reflPoly (s₁ s₂ : ℝ) (z : ℂ) :
    RtGen 1 0 1 (reflPoly s₁) (reflPoly s₂) z = ⟨reflCubic s₁ z, 0, reflCubic s₂ z⟩ := by
  simp only [RtGen, reflPoly, reflCubic, map_sub, map_mul, Polynomial.aeval_C,
    Polynomial.aeval_X, Complex.coe_algebraMap]
  congr 1 <;> (push_cast; ring)

/-- **Master two-radius reflected Hardy tail theorem** (`joint-cells §4`, `check.py`
`verify_reflected_tail`): splits `F = L + E` via 1st-coordinate conditional weighted-Wick
projection `L = condProj1 α₁ S₁ F` (`E = condRes1 α₁ S₁ F`), bounds the residual `energy E` on
`sphere 0 ρ` via `reflCubic_sphere_admissible1_and_detCost1` + `norm_HholPair_diag_le` at
`(α₁, α₂)`, and bounds the 1st-coordinate degree-`≤ d` block `polyCross L F` on `sphere 0 ρ'`
via `wick1Pair` + `norm_wick1Pair_le` at `(α₁, α')`. -/
theorem reflected_two_radius_tail_le
    {s₁ s₂ α₁ α₂ α' ρ ρ' : ℝ}
    (hs₁0 : 0 ≤ s₁) (hs₁1 : s₁ ≤ 1) (hs₂0 : 0 ≤ s₂) (hs₂1 : s₂ ≤ 1)
    (hα₁0 : 0 < α₁) (hα₁1 : α₁ < 1)
    (hα₂0 : 0 < α₂) (hα₂1 : α₂ < 1)
    (hα'0 : 0 < α') (hα'1 : α' < 1)
    (hρ1 : 1 < ρ) (hρ'1 : 1 < ρ')
    -- Algebraic circle gates for `(s₁, α₁, ρ)`, `(s₂, α₂, ρ)`, and `(s₂, α', ρ')`
    (hb₁_0 : 0 < (1 - s₁) * ρ ^ 3) (hba₁ : (1 - s₁) * ρ ^ 3 < s₁ * ρ)
    (hab₁_1 : s₁ * ρ - (1 - s₁) * ρ ^ 3 < 1)
    (hgate₁ : 4 * α₁ * (s₁ * ρ) * ((1 - s₁) * ρ ^ 3) ≤
      (1 - α₁) * (s₁ * ρ - 9 * ((1 - s₁) * ρ ^ 3)))
    (hb₂_0 : 0 < (1 - s₂) * ρ ^ 3) (hba₂ : (1 - s₂) * ρ ^ 3 < s₂ * ρ)
    (hab₂_1 : s₂ * ρ - (1 - s₂) * ρ ^ 3 < 1)
    (hgate₂ : 4 * α₂ * (s₂ * ρ) * ((1 - s₂) * ρ ^ 3) ≤
      (1 - α₂) * (s₂ * ρ - 9 * ((1 - s₂) * ρ ^ 3)))
    (hb'_0 : 0 < (1 - s₂) * ρ' ^ 3) (hba' : (1 - s₂) * ρ' ^ 3 < s₂ * ρ')
    (hab'_1 : s₂ * ρ' - (1 - s₂) * ρ' ^ 3 < 1)
    (hgate' : 4 * α' * (s₂ * ρ') * ((1 - s₂) * ρ' ^ 3) ≤
      (1 - α') * (s₂ * ρ' - 9 * ((1 - s₂) * ρ' ^ 3)))
    -- Map `F`, 1st-coordinate index set `S₁`, and energy / determinant caps
    {F : ℂ × ℂ → ℂ} (hFm : Measurable F) (hF1 : ∀ u, ‖F u‖ ≤ 1)
    (hFch : ∀ c u, ‖c‖ = 1 → F (rot2 c u) = c * F u)
    {d K : ℕ} {S₁ : Finset (ℕ × ℕ)} (hS₁_deg : ∀ i ∈ S₁, i.1 + i.2 ≤ d)
    {D_cap E_res C_poly T_res T_poly : ℝ}
    (hD0 : 0 ≤ D_cap) (hTres0 : 0 ≤ T_res) (hTpoly0 : 0 ≤ T_poly)
    (hD_le : detCost1 α₁ (s₁ * ρ - (1 - s₁) * ρ ^ 3) *
      detCost1 α₂ (s₂ * ρ - (1 - s₂) * ρ ^ 3) ≤ D_cap)
    (hEres : ∫ u, ‖condRes1 α₁ S₁ F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤ E_res)
    (hCpoly_le : 3 * (detCost1 α' 0 / α₁) ≤ C_poly)
    (hcmp_res : (D_cap * E_res) ^ 2 * ρ⁻¹ ^ (2 * (2 * K + 1)) ≤
      T_res ^ 2 * (1 - ρ⁻¹ ^ 4))
    (hcmp_poly : (C_poly * (s₁ * ρ' + (1 - s₁) * ρ' ^ 3) ^ d) ^ 2 *
        ρ'⁻¹ ^ (2 * (2 * K + 1)) ≤
      T_poly ^ 2 * (1 - ρ'⁻¹ ^ 4)) :
    let hFL : MemLp F 2 mu2 :=
      MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
    ∑' n, |bivarKernel (reflPoly s₁) (reflPoly s₂) (energy (hFL.toLp F)) (n + K)| ≤
      T_res + T_poly := by
  intro hFL
  let P₁ := reflPoly s₁
  let P₂ := reflPoly s₂
  have hP₁ : l1 P₁ ≤ 1 := l1_reflPoly_le_one hs₁0 hs₁1
  have hP₂ : l1 P₂ ≤ 1 := l1_reflPoly_le_one hs₂0 hs₂1
  have hρ0 : 0 < ρ := zero_lt_one.trans hρ1
  have hρ'0 : 0 < ρ' := zero_lt_one.trans hρ'1
  -- `L = condProj1 α₁ S₁ F` and `E = condRes1 α₁ S₁ F` in `L²(muAlpha2 α₁ _)` and `L²(mu2)`
  let L : ℂ × ℂ → ℂ := condProj1 α₁ S₁ F
  let E : ℂ × ℂ → ℂ := condRes1 α₁ S₁ F
  have hLm : Measurable L := measurable_condProj1 α₁ S₁ hFm
  have hEm : Measurable E := measurable_condRes1 α₁ S₁ hFm
  have := isProbabilityMeasure_muAlpha2 hα₁0 hα₂0
  obtain ⟨hc_int_2, _, _⟩ := integral_norm_condRes1_sq (α₂ := α₂) hα₁0 hα₂0 S₁ hFm hF1
  have hLL_12 : MemLp L 2 (muAlpha2 α₁ α₂) := by
    refine memLp_sum_finset S₁ _ fun i hi ↦ ?_
    have := isProbabilityMeasure_muAlpha hα₂0
    have hci : MemLp (condCoeff1 α₁ i F) 2 (muAlpha α₂) :=
      (memLp_two_iff_integrable_sq_norm
        (measurable_condCoeff1 α₁ i hFm).aestronglyMeasurable).2 (hc_int_2 i hi)
    have hp := memLp_prod_mul (memLp_hfunAlpha hα₁0 i) hci
    unfold muAlpha2
    simpa only [mul_comm] using hp
  have hFL_12 : MemLp F 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hEL_12 : MemLp E 2 (muAlpha2 α₁ α₂) := hFL_12.sub hLL_12
  have hEi_12 : Integrable (fun u ↦ ‖E u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hEL_12.integrable_norm_pow (by norm_num)
  have hEL_mu2 : MemLp E 2 mu2 :=
    (memLp_two_iff_integrable_sq_norm hEm.aestronglyMeasurable).2
      (integral_norm_sq_mu2_le hα₁0 hα₁1.le hα₂0 hα₂1.le hEm hEi_12).1
  have hLi_12 : Integrable (fun u ↦ ‖L u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hLL_12.integrable_norm_pow (by norm_num)
  have hLL_mu2 : MemLp L 2 mu2 :=
    (memLp_two_iff_integrable_sq_norm hLm.aestronglyMeasurable).2
      (integral_norm_sq_mu2_le hα₁0 hα₁1.le hα₂0 hα₂1.le hLm hLi_12).1
  -- Same on `muAlpha2 α₁ α'`
  have hprob_1' := isProbabilityMeasure_muAlpha2 hα₁0 hα'0
  obtain ⟨hc_int_', _, _⟩ := integral_norm_condRes1_sq (α₂ := α') hα₁0 hα'0 S₁ hFm hF1
  have hLL_1' : MemLp L 2 (muAlpha2 α₁ α') := by
    refine memLp_sum_finset S₁ _ fun i hi ↦ ?_
    have := isProbabilityMeasure_muAlpha hα'0
    have hci : MemLp (condCoeff1 α₁ i F) 2 (muAlpha α') :=
      (memLp_two_iff_integrable_sq_norm
        (measurable_condCoeff1 α₁ i hFm).aestronglyMeasurable).2 (hc_int_' i hi)
    have hp := memLp_prod_mul (memLp_hfunAlpha hα₁0 i) hci
    unfold muAlpha2
    simpa only [mul_comm] using hp
  have hLi_1' : Integrable (fun u ↦ ‖L u‖ ^ 2) (muAlpha2 α₁ α') :=
    hLL_1'.integrable_norm_pow (by norm_num)
  have hFL_1' : MemLp F 2 (muAlpha2 α₁ α') :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hFi_1' : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α') :=
    hFL_1'.integrable_norm_pow (by norm_num)
  have hF_norm_1' : ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α') ≤ 1 := by
    calc ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α')
        ≤ ∫ _u, (1 : ℝ) ^ 2 ∂(muAlpha2 α₁ α') :=
          integral_mono hFi_1' (integrable_const _)
            fun u ↦ pow_le_pow_left₀ (norm_nonneg _) (hF1 u) 2
      _ = 1 := by simp
  have hL_norm_1' : ∫ u, ‖L u‖ ^ 2 ∂(muAlpha2 α₁ α') ≤ 1 :=
    (integral_norm_condProj1_sq_le hα₁0 hα'0 S₁ hFm hF1).trans hF_norm_1'
  -- `Lp` decomposition `F_lp = E_lp + L_lp` and charge-1
  let F_lp := hFL.toLp F
  let E_lp := hEL_mu2.toLp E
  let L_lp := hLL_mu2.toLp L
  have hF_lp_eq : F_lp = E_lp + L_lp := by
    rw [← MemLp.toLp_add hEL_mu2 hLL_mu2]
    exact MemLp.toLp_congr hFL (hEL_mu2.add hLL_mu2)
      (Filter.Eventually.of_forall fun u ↦ by dsimp only [Pi.add_apply, E, L, condRes1]; ring)
  have hE_ch : ChargeOne E_lp :=
    chargeOne_toLp hEL_mu2 fun c u hc ↦ condRes1_rot2 hα₁0 S₁ hFch hc u
  have hL_ch : ChargeOne L_lp :=
    chargeOne_toLp hLL_mu2 fun c u hc ↦ condProj1_rot2 hα₁0 S₁ hFch hc u
  have hbk_split : ∀ j, bivarKernel P₁ P₂ (energy F_lp) j =
      bivarKernel P₁ P₂ (energy E_lp) j + bivarKernel P₁ P₂ (polyCross L_lp F_lp) j := fun j ↦ by
    have h := bivarKernel_energy_add P₁ P₂ hP₁ hP₂ E_lp L_lp j
    rwa [← hF_lp_eq] at h
  -- Part 1: residual `energy E_lp` on `sphere 0 ρ`
  have hs_res : Summable fun j ↦ |bivarKernel P₁ P₂ (energy E_lp) j| :=
    summable_abs_bivarKernel P₁ P₂ hP₁ hP₂ _ (summable_abs_energy E_lp)
  have hsph_r1 := reflCubic_sphere_admissible1_and_detCost1 hα₁0 hα₁1 hρ0
    hb₁_0 hba₁ hab₁_1 hgate₁
  have hsph_r2 := reflCubic_sphere_admissible1_and_detCost1 hα₂0 hα₂1 hρ0
    hb₂_0 hba₂ hab₂_1 hgate₂
  obtain ⟨r₁, hr₁, hadm_r1⟩ := exists_ball_admissible1_of_sphere hρ0
    (differentiable_reflCubic s₁) fun z hz ↦ (hsph_r1 z hz).1
  obtain ⟨r₂, hr₂, hadm_r2⟩ := exists_ball_admissible1_of_sphere hρ0
    (differentiable_reflCubic s₂) fun z hz ↦ (hsph_r2 z hz).1
  let r_res := min r₁ r₂
  have hρ_rres : ρ < r_res := lt_min hr₁ hr₂
  have hdiff_res : DifferentiableOn ℂ
      (fun z ↦ HholPair E E ⟨reflCubic s₁ z, 0, reflCubic s₂ z⟩)
      (Metric.ball 0 r_res) :=
    differentiableOn_HholPair_diag_weighted hα₁0 hα₂0 Metric.isOpen_ball
      (differentiable_reflCubic s₁).differentiableOn
      (differentiable_reflCubic s₂).differentiableOn
      (fun z hz ↦ hadm_r1 z (Metric.ball_subset_ball (min_le_left _ _) hz))
      (fun z hz ↦ hadm_r2 z (Metric.ball_subset_ball (min_le_right _ _) hz))
      hEm hEm hEi_12 hEi_12
  have hTres_bound : ∑' n, |bivarKernel P₁ P₂ (energy E_lp) (n + K)| ≤ T_res := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hρ1 hρ_rres hTres0 hdiff_res hs_res
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp_res
    · have hp := norm_polyKernel_real_le_one hP₁ ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one hP₂ ht0.le ht1.le
      have hz : ‖(t : ℂ)‖ ≤ 1 := by
        rw [Complex.norm_real, Real.norm_of_nonneg ht0.le]; exact ht1.le
      have hBm := Bm_polyKernel hE_ch hP₁ hP₂ hz hp hq
      have hId := Bm_eq_HholPair_unsmoothed hEm hEm hEL_mu2 hEL_mu2 hP₁ hP₂ ht0 ht1 hp hq
      rw [RtGen_reflPoly] at hId
      have hs := hasSum_radialKernel_real hs_res ht0.le ht1.le
      rwa [← hBm, hId] at hs
    · obtain ⟨ha1, -, hdc1⟩ := hsph_r1 z hz
      obtain ⟨ha2, -, hdc2⟩ := hsph_r2 z hz
      have hschur := norm_HholPair_diag_le hα₁0 hα₂0 ha1 ha2 hEm hEm hEi_12 hEi_12
      have hdc_prod : detCost1 α₁ ‖reflCubic s₁ z‖ * detCost1 α₂ ‖reflCubic s₂ z‖ ≤ D_cap :=
        (mul_le_mul hdc1 hdc2 (detCost1_pos_of_lt_two hα₂0 (by linarith) _).le
          (detCost1_pos_of_lt_two hα₁0 (by linarith) _).le).trans hD_le
      have hA0 : 0 ≤ ∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := integral_nonneg fun _ ↦ sq_nonneg _
      calc ‖HholPair E E ⟨reflCubic s₁ z, 0, reflCubic s₂ z⟩‖
          ≤ (detCost1 α₁ ‖reflCubic s₁ z‖ * detCost1 α₂ ‖reflCubic s₂ z‖) *
              (√(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) * √(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂))) := by
            simpa only [mul_assoc] using hschur
        _ ≤ D_cap *
              (√(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) * √(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂))) :=
            mul_le_mul_of_nonneg_right hdc_prod (by positivity)
        _ = D_cap * ∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by rw [Real.mul_self_sqrt hA0]
        _ ≤ D_cap * E_res := mul_le_mul_of_nonneg_left hEres hD0
  -- Part 2: polynomial block `polyCross L_lp F_lp` on `sphere 0 ρ'`
  have hs_poly : Summable fun j ↦ |bivarKernel P₁ P₂ (polyCross L_lp F_lp) j| :=
    summable_abs_bivarKernel P₁ P₂ hP₁ hP₂ _ (summable_abs_polyCross L_lp F_lp).1
  have hsph_p := reflCubic_sphere_admissible1_and_detCost1 hα'0 hα'1 hρ'0
    hb'_0 hba' hab'_1 hgate'
  obtain ⟨r_p, hr_p, hadm_p⟩ := exists_ball_admissible1_of_sphere hρ'0
    (differentiable_reflCubic s₂) fun z hz ↦ (hsph_p z hz).1
  let f_poly : ℂ → ℂ := fun z ↦
    wick1Pair (deg1Finset d) L F (reflCubic s₁ z) (reflCubic s₂ z) +
      wick1Pair (deg1Finset d) F L (reflCubic s₁ z) (reflCubic s₂ z) -
      wick1Pair (deg1Finset d) L L (reflCubic s₁ z) (reflCubic s₂ z)
  have hdiff_poly : DifferentiableOn ℂ f_poly (Metric.ball 0 r_p) :=
    ((differentiableOn_wick1Pair_weighted hα₁0 hα₁1.le hα'0 Metric.isOpen_ball (deg1Finset d)
        (differentiable_reflCubic s₁).differentiableOn
        (differentiable_reflCubic s₂).differentiableOn hadm_p hLm hFm hLi_1' hFi_1').add
      (differentiableOn_wick1Pair_weighted hα₁0 hα₁1.le hα'0 Metric.isOpen_ball (deg1Finset d)
        (differentiable_reflCubic s₁).differentiableOn
        (differentiable_reflCubic s₂).differentiableOn hadm_p hFm hLm hFi_1' hLi_1')).sub
    (differentiableOn_wick1Pair_weighted hα₁0 hα₁1.le hα'0 Metric.isOpen_ball (deg1Finset d)
      (differentiable_reflCubic s₁).differentiableOn
      (differentiable_reflCubic s₂).differentiableOn hadm_p hLm hLm hLi_1' hLi_1')
  have hvan_L : ∀ j : ℕ × ℕ, d < j.1 + j.2 → ∀ z₂, wickCoeff1 j L z₂ = 0 :=
    fun j hj z₂ ↦ wickCoeff1_condProj1_eq_zero_of_gt α₁ hS₁_deg F hj z₂
  have hTpoly_bound : ∑' n, |bivarKernel P₁ P₂ (polyCross L_lp F_lp) (n + K)| ≤ T_poly := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hρ'1 hr_p hTpoly0 hdiff_poly hs_poly
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp_poly
    · have hp := norm_polyKernel_real_le_one hP₁ ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one hP₂ ht0.le ht1.le
      have hs := hasSum_bivarKernel_polyCross_real hE_ch hL_ch hP₁ hP₂ ht0.le ht1.le hp hq
      rw [← hF_lp_eq] at hs
      let pv := t * P₁.eval (t ^ 2)
      let qv := t * P₂.eval (t ^ 2)
      have hpR : polyKernel P₁ (t : ℂ) = (pv : ℂ) := HardyReal.polyKernel_real P₁ ht0.le
      have hqR : polyKernel P₂ (t : ℂ) = (qv : ℂ) := HardyReal.polyKernel_real P₂ ht0.le
      have hp1 : ‖(pv : ℂ)‖ ≤ 1 := by rwa [← hpR]
      have hq1 : ‖(qv : ℂ)‖ ≤ 1 := by rwa [← hqR]
      have hq_lt : |qv| < 1 :=
        lt_of_le_of_lt (HardyReal.abs_mul_eval_le hP₂ ht0.le ht1.le) ht1
      have hBm_cast : ∀ (A B : Lp ℂ 2 mu2), Bm hp hq A B = Bm hp1 hq1 A B := fun A B ↦ by
        have h1 := mehler_L2 hp hq A B
        have h2 := mehler_L2 hp1 hq1 A B
        refine h1.unique (h2.congr_fun fun i ↦ ?_)
        simp only [lam, hpR, hqR]
      rw [hBm_cast L_lp F_lp, hBm_cast F_lp L_lp, hBm_cast L_lp L_lp] at hs
      obtain ⟨hwLF, hwFL⟩ := Bm_eq_wick1Pair_real hLm hFm hLL_mu2 hFL hvan_L hp1 hq_lt hq1
      obtain ⟨hwLL, _⟩ := Bm_eq_wick1Pair_real hLm hLm hLL_mu2 hLL_mu2 hvan_L hp1 hq_lt hq1
      have hrc1 : (pv : ℂ) = reflCubic s₁ (t : ℂ) := by
        dsimp only [pv, P₁, reflPoly, reflCubic]
        simp only [Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_X]
        push_cast; ring
      have hrc2 : (qv : ℂ) = reflCubic s₂ (t : ℂ) := by
        dsimp only [qv, P₂, reflPoly, reflCubic]
        simp only [Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_X]
        push_cast; ring
      rw [hwLF, hwFL, hwLL, hrc1, hrc2] at hs
      exact hs
    · obtain ⟨ha_p, -, -⟩ := hsph_p z hz
      let G := s₁ * ρ' + (1 - s₁) * ρ' ^ 3
      have hG1 : 1 ≤ G := by
        have hρ'3 : 1 ≤ ρ' ^ 3 := one_le_pow₀ hρ'1.le
        dsimp only [G]
        nlinarith [sub_nonneg.2 hs₁1]
      have hrc1_le : ‖reflCubic s₁ z‖ ≤ G := by
        rw [Metric.mem_sphere, dist_zero_right] at hz
        unfold reflCubic
        refine (norm_sub_le _ _).trans ?_
        rw [norm_mul, norm_mul, norm_pow, Complex.norm_of_nonneg hs₁0,
          Complex.norm_of_nonneg (sub_nonneg.2 hs₁1), hz]
      have hdeg_S : ∀ i ∈ deg1Finset d, i.1 + i.2 ≤ d := fun _ hi ↦ mem_deg1Finset_iff.1 hi
      have hα'2 : α' < 2 := by linarith
      have hdc0_pos : 0 < detCost1 α' 0 := detCost1_pos_of_lt_two hα'0 hα'2 0
      have hG0 : 0 ≤ G ^ d := pow_nonneg (zero_le_one.trans hG1) d
      have hw1 := norm_wick1Pair_le hα₁0 hα₁1.le hα'0 hα'2 hdeg_S hG1 hrc1_le ha_p
        hLm hFm hLi_1' hFi_1'
      have hw2 := norm_wick1Pair_le hα₁0 hα₁1.le hα'0 hα'2 hdeg_S hG1 hrc1_le ha_p
        hFm hLm hFi_1' hLi_1'
      have hw3 := norm_wick1Pair_le hα₁0 hα₁1.le hα'0 hα'2 hdeg_S hG1 hrc1_le ha_p
        hLm hLm hLi_1' hLi_1'
      have havg_le : ∀ {x y : ℝ}, x ≤ 1 → y ≤ 1 →
          detCost1 α' 0 * G ^ d * (α₁⁻¹ * (x + y) / 2) ≤ (detCost1 α' 0 / α₁) * G ^ d :=
        fun {x y} hx hy ↦ by
          have hxy : α₁⁻¹ * (x + y) / 2 ≤ α₁⁻¹ := by
            have : (x + y) / 2 ≤ 1 := by linarith
            calc α₁⁻¹ * (x + y) / 2 = α₁⁻¹ * ((x + y) / 2) := by ring
              _ ≤ α₁⁻¹ * 1 := mul_le_mul_of_nonneg_left this (inv_nonneg.2 hα₁0.le)
              _ = α₁⁻¹ := mul_one _
          calc detCost1 α' 0 * G ^ d * (α₁⁻¹ * (x + y) / 2)
              ≤ detCost1 α' 0 * G ^ d * α₁⁻¹ :=
                mul_le_mul_of_nonneg_left hxy (mul_nonneg hdc0_pos.le hG0)
            _ = (detCost1 α' 0 / α₁) * G ^ d := by ring
      have hb1 : ‖wick1Pair (deg1Finset d) L F (reflCubic s₁ z) (reflCubic s₂ z)‖ ≤
          (detCost1 α' 0 / α₁) * G ^ d := hw1.trans (havg_le hL_norm_1' hF_norm_1')
      have hb2 : ‖wick1Pair (deg1Finset d) F L (reflCubic s₁ z) (reflCubic s₂ z)‖ ≤
          (detCost1 α' 0 / α₁) * G ^ d := hw2.trans (havg_le hF_norm_1' hL_norm_1')
      have hb3 : ‖wick1Pair (deg1Finset d) L L (reflCubic s₁ z) (reflCubic s₂ z)‖ ≤
          (detCost1 α' 0 / α₁) * G ^ d := hw3.trans (havg_le hL_norm_1' hL_norm_1')
      dsimp only [f_poly]
      calc ‖wick1Pair (deg1Finset d) L F (reflCubic s₁ z) (reflCubic s₂ z) +
              wick1Pair (deg1Finset d) F L (reflCubic s₁ z) (reflCubic s₂ z) -
              wick1Pair (deg1Finset d) L L (reflCubic s₁ z) (reflCubic s₂ z)‖
          ≤ ‖wick1Pair (deg1Finset d) L F (reflCubic s₁ z) (reflCubic s₂ z) +
              wick1Pair (deg1Finset d) F L (reflCubic s₁ z) (reflCubic s₂ z)‖ +
              ‖wick1Pair (deg1Finset d) L L (reflCubic s₁ z) (reflCubic s₂ z)‖ :=
            norm_sub_le _ _
        _ ≤ ‖wick1Pair (deg1Finset d) L F (reflCubic s₁ z) (reflCubic s₂ z)‖ +
              ‖wick1Pair (deg1Finset d) F L (reflCubic s₁ z) (reflCubic s₂ z)‖ +
              ‖wick1Pair (deg1Finset d) L L (reflCubic s₁ z) (reflCubic s₂ z)‖ :=
            add_le_add (norm_add_le _ _) le_rfl
        _ ≤ (detCost1 α' 0 / α₁) * G ^ d + (detCost1 α' 0 / α₁) * G ^ d +
              (detCost1 α' 0 / α₁) * G ^ d :=
            add_le_add (add_le_add hb1 hb2) hb3
        _ = (3 * (detCost1 α' 0 / α₁)) * G ^ d := by ring
        _ ≤ C_poly * G ^ d := mul_le_mul_of_nonneg_right hCpoly_le hG0
  exact tsum_abs_two_split_le K hbk_split hs_res hs_poly hTres_bound hTpoly_bound

end

end Grothe.Upper.Weighted
