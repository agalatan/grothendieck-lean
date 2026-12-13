import Chaos.Statement
import Chaos.Core.MomentEven
import Chaos.Core.WickMembership

/-!
# Sharpness at a fixed order

For every order `d ≥ 1` the constants of the moment comparisons cannot be improved:
normalized sums of independent copies of the product `x₁ ⋯ x_d` lie in the chaos of
order `d`, have unit second moment, and their absolute moments and squared excesses
converge to those of a standard Gaussian.

The proof combines Mathlib's central limit theorem, in its characteristic-function
form, with the dimension-free even-moment bound `Core.WienerChaos.even_moment_le`,
which gives the uniform integrability needed to pass from convergence in law to
convergence of moments.

Agent-ID: claude-b9ee · #1417
-/

open MeasureTheory ProbabilityTheory MvPolynomial Filter Topology BoundedContinuousFunction
open ProbabilityTheory hiding stdGaussian

noncomputable section
namespace Chaos

namespace Sharp

/-! ## Moments along a weakly convergent sequence -/

/-- Clipping to `[-M, M]`. -/
def clip (M x : ℝ) : ℝ := max (-M) (min M x)

lemma continuous_clip (M : ℝ) : Continuous (clip M) :=
  continuous_const.max (continuous_const.min continuous_id)

lemma abs_clip_le {M : ℝ} (hM : 0 ≤ M) (x : ℝ) : |clip M x| ≤ M := by
  unfold clip
  rw [abs_le]
  exact ⟨le_max_left _ _, max_le (by linarith) (min_le_left _ _)⟩

lemma clip_of_abs_le {M x : ℝ} (h : |x| ≤ M) : clip M x = x := by
  unfold clip
  rw [abs_le] at h
  rw [min_eq_right h.2, max_eq_right h.1]

lemma nonneg_of_growth {g : ℝ → ℝ} {C p : ℝ} (hgb : ∀ x, |g x| ≤ C * (1 + |x| ^ p)) :
    0 ≤ C := by
  by_contra hC
  rw [not_le] at hC
  have h1 : 0 < 1 + |(0 : ℝ)| ^ p := by positivity
  nlinarith [abs_nonneg (g 0), hgb 0]

/-- Outside `[-M, M]` a function of growth `|x| ^ p` is controlled by `|x| ^ m / M ^ (m - p)`. -/
lemma tail_le {g : ℝ → ℝ} {C p s M : ℝ} {m : ℕ} (hgb : ∀ x, |g x| ≤ C * (1 + |x| ^ p))
    (hp : 0 ≤ p) (hs : 0 < s) (hps : p + s = m) (hM : 1 ≤ M) (x : ℝ) :
    |g x - g (clip M x)| ≤ 4 * C / M ^ s * |x| ^ m := by
  have hC := nonneg_of_growth hgb
  have hMs0 : 0 < M ^ s := Real.rpow_pos_of_pos (by linarith) s
  by_cases hx : |x| ≤ M
  · rw [clip_of_abs_le hx, sub_self, abs_zero]
    positivity
  rw [not_le] at hx
  have hx1 : 1 ≤ |x| := hM.trans hx.le
  have hc : |clip M x| ≤ |x| := (abs_clip_le (by linarith) x).trans hx.le
  have hpow : |clip M x| ^ p ≤ |x| ^ p := Real.rpow_le_rpow (abs_nonneg _) hc hp
  have h1 : 1 ≤ |x| ^ p := Real.one_le_rpow hx1 hp
  have hMs : M ^ s ≤ |x| ^ s := Real.rpow_le_rpow (by linarith) hx.le hs.le
  have hxm : |x| ^ p * |x| ^ s = |x| ^ m := by
    rw [← Real.rpow_add (by linarith), hps, Real.rpow_natCast]
  have key : |g x - g (clip M x)| ≤ 4 * C * |x| ^ p := by
    calc |g x - g (clip M x)| ≤ |g x| + |g (clip M x)| := abs_sub _ _
      _ ≤ C * (1 + |x| ^ p) + C * (1 + |clip M x| ^ p) := add_le_add (hgb _) (hgb _)
      _ ≤ 4 * C * |x| ^ p := by nlinarith
  rw [div_mul_eq_mul_div, le_div_iff₀ hMs0]
  calc |g x - g (clip M x)| * M ^ s ≤ 4 * C * |x| ^ p * |x| ^ s :=
        mul_le_mul key hMs hMs0.le (by positivity)
    _ = 4 * C * |x| ^ m := by rw [mul_assoc, hxm]

/-- Truncation error for one finite measure. -/
lemma trunc_error {g : ℝ → ℝ} (hg : Continuous g) {C p s M : ℝ} {m : ℕ}
    (hgb : ∀ x, |g x| ≤ C * (1 + |x| ^ p)) (hp : 0 ≤ p) (hs : 0 < s) (hps : p + s = m)
    (hM : 1 ≤ M) (ρ : Measure ℝ) [IsFiniteMeasure ρ] (hint : Integrable (fun x ↦ |x| ^ m) ρ) :
    Integrable g ρ ∧ Integrable (fun x ↦ g (clip M x)) ρ ∧
      |∫ x, g x ∂ρ - ∫ x, g (clip M x) ∂ρ| ≤ 4 * C / M ^ s * ∫ x, |x| ^ m ∂ρ := by
  have hC := nonneg_of_growth hgb
  have hgc : Continuous fun x ↦ g (clip M x) := hg.comp (continuous_clip M)
  have hclip : Integrable (fun x ↦ g (clip M x)) ρ := by
    refine (integrable_const (C * (1 + M ^ p))).mono' hgc.aestronglyMeasurable
      (ae_of_all _ fun x ↦ ?_)
    rw [Real.norm_eq_abs]
    refine (hgb _).trans (mul_le_mul_of_nonneg_left ?_ hC)
    have := Real.rpow_le_rpow (abs_nonneg _) (abs_clip_le (M := M) (by linarith) x) hp
    linarith
  have hdiff : Integrable (fun x ↦ g x - g (clip M x)) ρ :=
    (hint.const_mul (4 * C / M ^ s)).mono' (hg.sub hgc).aestronglyMeasurable
      (ae_of_all _ fun x ↦ by rw [Real.norm_eq_abs]; exact tail_le hgb hp hs hps hM x)
  have hgint : Integrable g ρ := (hdiff.add hclip).congr (ae_of_all _ fun x ↦ by simp)
  refine ⟨hgint, hclip, ?_⟩
  rw [← integral_sub hgint hclip, ← integral_const_mul, ← Real.norm_eq_abs]
  exact norm_integral_le_of_norm_le (hint.const_mul _)
    (ae_of_all _ fun x ↦ by rw [Real.norm_eq_abs]; exact tail_le hgb hp hs hps hM x)

/-- Weak convergence together with a uniform bound on a higher absolute moment gives
convergence of the integrals of every continuous function of lower polynomial growth. -/
theorem tendsto_integral_of_moment_bound {μ : ℕ → ProbabilityMeasure ℝ}
    {ν : ProbabilityMeasure ℝ} (hμ : Tendsto μ atTop (𝓝 ν)) {g : ℝ → ℝ} (hg : Continuous g)
    {C p : ℝ} {m : ℕ} (hgb : ∀ x, |g x| ≤ C * (1 + |x| ^ p)) (hp : 0 ≤ p) (hpm : p < m)
    {K : ℝ} (hint : ∀ n, Integrable (fun x ↦ |x| ^ m) (μ n : Measure ℝ))
    (hK : ∀ n, ∫ x, |x| ^ m ∂(μ n : Measure ℝ) ≤ K)
    (hintν : Integrable (fun x ↦ |x| ^ m) (ν : Measure ℝ)) :
    Tendsto (fun n ↦ ∫ x, g x ∂(μ n : Measure ℝ)) atTop (𝓝 (∫ x, g x ∂(ν : Measure ℝ))) := by
  have hC := nonneg_of_growth hgb
  set s : ℝ := (m : ℝ) - p with hs_def
  have hs : 0 < s := sub_pos.2 hpm
  have hps : p + s = m := by rw [hs_def]; ring
  set K' := ∫ x, |x| ^ m ∂(ν : Measure ℝ)
  have hK0 : 0 ≤ K := (integral_nonneg fun x ↦ by positivity).trans (hK 0)
  have hK'0 : 0 ≤ K' := integral_nonneg fun x ↦ by positivity
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨M, hMbig, hM1⟩ :=
    (((tendsto_rpow_atTop hs).eventually_ge_atTop (3 * (4 * C * (K + K') + 1) / ε)).and
      (eventually_ge_atTop 1)).exists
  have hMs0 : 0 < M ^ s := Real.rpow_pos_of_pos (by linarith) s
  have hsmall : 4 * C / M ^ s * K + 4 * C / M ^ s * K' ≤ ε / 3 := by
    rw [← mul_add, div_mul_eq_mul_div, div_le_iff₀ hMs0]
    have := (div_le_iff₀ hε).1 hMbig
    nlinarith
  have hb : ∀ z, |g (clip M z)| ≤ C * (1 + M ^ p) := fun z ↦ by
    refine (hgb _).trans (mul_le_mul_of_nonneg_left ?_ hC)
    have := Real.rpow_le_rpow (abs_nonneg _) (abs_clip_le (M := M) (by linarith) z) hp
    linarith
  let f : ℝ →ᵇ ℝ := BoundedContinuousFunction.mkOfBound
    ⟨fun x ↦ g (clip M x), hg.comp (continuous_clip M)⟩ (2 * (C * (1 + M ^ p)))
    (fun x y ↦ by
      simp only [ContinuousMap.coe_mk, Real.dist_eq]
      calc |g (clip M x) - g (clip M y)| ≤ |g (clip M x)| + |g (clip M y)| := abs_sub _ _
        _ ≤ 2 * (C * (1 + M ^ p)) := by linarith [hb x, hb y])
  have hconv := (ProbabilityMeasure.tendsto_iff_forall_integral_tendsto.1 hμ) f
  rw [Metric.tendsto_atTop] at hconv
  obtain ⟨N, hN⟩ := hconv (ε / 3) (by positivity)
  refine ⟨N, fun n hn ↦ ?_⟩
  have e1 := (trunc_error hg hgb hp hs hps hM1 (μ n : Measure ℝ) (hint n)).2.2
  have e2 := (trunc_error hg hgb hp hs hps hM1 (ν : Measure ℝ) hintν).2.2
  have e3 : |∫ x, g (clip M x) ∂(μ n : Measure ℝ) - ∫ x, g (clip M x) ∂(ν : Measure ℝ)|
      < ε / 3 := by
    simpa [Real.dist_eq, f] using hN n hn
  have hKn : 4 * C / M ^ s * ∫ x, |x| ^ m ∂(μ n : Measure ℝ) ≤ 4 * C / M ^ s * K :=
    mul_le_mul_of_nonneg_left (hK n) (by positivity)
  rw [Real.dist_eq, abs_lt]
  rw [abs_le] at e1 e2
  rw [abs_lt] at e3
  constructor <;> linarith [e1.1, e1.2, e2.1, e2.2, e3.1, e3.2]

/-! ## The polynomials -/

lemma pderiv_prod_X {N : ℕ} (i : Fin N) (l : List (Fin N)) (hi : i ∉ l) :
    pderiv i (l.map (X : Fin N → MvPolynomial (Fin N) ℝ)).prod = 0 := by
  induction l with
  | nil => simp
  | cons j l ih =>
    rw [List.mem_cons, not_or] at hi
    rw [List.map_cons, List.prod_cons, pderiv_mul, pderiv_X_of_ne (fun h ↦ hi.1 h.symm),
      ih hi.2]
    simp

/-- A Wick product of distinct coordinates is their ordinary product. -/
lemma wickWord_eq_prod {N : ℕ} (l : List (Fin N)) (hl : l.Nodup) :
    wickWord l = (l.map X).prod := by
  induction l with
  | nil => rfl
  | cons i l ih =>
    rw [List.nodup_cons] at hl
    rw [wickWord, create, ih hl.2, pderiv_prod_X i l hl.1, sub_zero, List.map_cons,
      List.prod_cons]

lemma wickWord_chaos {N : ℕ} (l : List (Fin N)) : Core.WienerChaos l.length (wickWord l) := by
  induction l with
  | nil => exact Core.WienerChaos.one
  | cons i l ih => exact ih.create i

end Sharp

open Sharp

/-- The coordinate `i` of block `j` among `n + 1` blocks of `d` coordinates. -/
def blockIdx (d n : ℕ) (j : Fin (n + 1)) (i : Fin d) : Fin ((n + 1) * d) :=
  finProdFinEquiv (j, i)

/-- The normalized sum `(n + 1)^(-1/2) ∑_{j ≤ n} ∏_{i < d} x_{j,i}` of `n + 1` independent
copies of the product of `d` distinct coordinates, written as a sum of Wick products. -/
def sharpPoly (d n : ℕ) : MvPolynomial (Fin ((n + 1) * d)) ℝ :=
  ∑ j : Fin (n + 1), C (√((n : ℝ) + 1))⁻¹ * wickWord (List.ofFn (blockIdx d n j))

theorem sharpPoly_chaos (d n : ℕ) : IsRealChaos d (sharpPoly d n) := by
  have h : Core.WienerChaos d (sharpPoly d n) := by
    unfold sharpPoly
    apply Core.WienerChaos.finset_sum
    intro j _
    simpa only [List.length_ofFn] using (wickWord_chaos (List.ofFn (blockIdx d n j))).const_mul _
  exact ⟨h.deg, h.eig⟩

lemma eval_sharpPoly (d n : ℕ) (x : Fin ((n + 1) * d) → ℝ) :
    eval x (sharpPoly d n) =
      (√((n : ℝ) + 1))⁻¹ * ∑ j : Fin (n + 1), ∏ i : Fin d, x (blockIdx d n j i) := by
  have hnd (j : Fin (n + 1)) : (List.ofFn (blockIdx d n j)).Nodup :=
    List.nodup_ofFn.2 fun a b h ↦ (Prod.ext_iff.1 (finProdFinEquiv.injective h)).2
  simp only [sharpPoly, map_sum, map_mul, eval_C, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [wickWord_eq_prod _ (hnd j), map_list_prod, List.map_map, List.map_ofFn, List.prod_ofFn]
  simp

namespace Sharp

/-! ## The polynomial as a sum of independent blocks -/

/-- `n + 1` independent blocks of `d` standard Gaussian coordinates. -/
abbrev blockMeasure (d n : ℕ) : Measure (Fin (n + 1) → Fin d → ℝ) :=
  Measure.pi fun _ ↦ Core.stdGaussian d

/-- Regroup the coordinates into blocks. -/
def toBlocks (d n : ℕ) (x : Fin ((n + 1) * d) → ℝ) : Fin (n + 1) → Fin d → ℝ :=
  fun j i ↦ x (blockIdx d n j i)

lemma measurable_toBlocks (d n : ℕ) : Measurable (toBlocks d n) := by
  unfold toBlocks; fun_prop

lemma measurePreserving_toBlocks (d n : ℕ) :
    MeasurePreserving (toBlocks d n) (Core.stdGaussian ((n + 1) * d)) (blockMeasure d n) := by
  refine ⟨measurable_toBlocks d n, ?_⟩
  symm
  refine Measure.pi_eq_generateFrom
    (C := fun _ ↦ Set.pi Set.univ '' Set.pi Set.univ fun _ ↦ {s : Set ℝ | MeasurableSet s})
    (fun _ ↦ generateFrom_pi) (fun _ ↦ isPiSystem_pi)
    (fun _ ↦ Measure.FiniteSpanningSetsIn.pi fun _ ↦ (gaussianReal 0 1).toFiniteSpanningSetsIn) ?_
  intro s hs
  choose t ht hst using hs
  have hmeas : MeasurableSet (Set.pi Set.univ s) := MeasurableSet.univ_pi fun j ↦ by
    rw [← hst j]; exact MeasurableSet.univ_pi fun i ↦ ht j i (Set.mem_univ i)
  have hpre : toBlocks d n ⁻¹' Set.pi Set.univ s =
      Set.pi Set.univ (fun k ↦ t (finProdFinEquiv.symm k).1 (finProdFinEquiv.symm k).2) := by
    ext x
    simp only [Set.mem_preimage, Set.mem_univ_pi, ← hst, toBlocks, blockIdx]
    constructor
    · intro h k
      have := h (finProdFinEquiv.symm k).1 (finProdFinEquiv.symm k).2
      rwa [Prod.mk.eta, Equiv.apply_symm_apply] at this
    · intro h j i
      have := h (finProdFinEquiv (j, i))
      rwa [Equiv.symm_apply_apply] at this
  rw [Measure.map_apply (measurable_toBlocks d n) hmeas, hpre, Core.stdGaussian, Measure.pi_pi]
  simp only [← hst, Measure.pi_pi]
  rw [← Fintype.prod_prod_type']
  exact Equiv.prod_comp finProdFinEquiv.symm (fun p ↦ gaussianReal 0 1 (t p.1 p.2))

/-- The normalized block sum. -/
def blockSum (d n : ℕ) (ψ : Fin (n + 1) → Fin d → ℝ) : ℝ :=
  (√((n : ℝ) + 1))⁻¹ * ∑ j, ∏ i, ψ j i

lemma continuous_blockSum (d n : ℕ) : Continuous (blockSum d n) := by
  unfold blockSum; fun_prop

lemma eval_sharpPoly_eq (d n : ℕ) (x : Fin ((n + 1) * d) → ℝ) :
    eval x (sharpPoly d n) = blockSum d n (toBlocks d n x) := by
  rw [eval_sharpPoly]; rfl

lemma integral_sharpPoly (d n : ℕ) {h : ℝ → ℝ} (hh : Continuous h) :
    ∫ x, h (eval x (sharpPoly d n)) ∂Core.stdGaussian ((n + 1) * d) =
      ∫ ψ, h (blockSum d n ψ) ∂blockMeasure d n := by
  rw [← (measurePreserving_toBlocks d n).map_eq, integral_map (f := fun ψ ↦ h (blockSum d n ψ))
    (measurable_toBlocks d n).aemeasurable
    (hh.comp (continuous_blockSum d n)).aestronglyMeasurable]
  simp_rw [eval_sharpPoly_eq]

lemma law_eq (d n : ℕ) :
    (Core.stdGaussian ((n + 1) * d)).map (fun x ↦ eval x (sharpPoly d n)) =
      (blockMeasure d n).map (blockSum d n) := by
  rw [← (measurePreserving_toBlocks d n).map_eq,
    Measure.map_map (continuous_blockSum d n).measurable (measurable_toBlocks d n)]
  congr 1
  funext x
  exact eval_sharpPoly_eq d n x

/-! ## One block -/

lemma normal_sq : (∫ x : ℝ, x ^ 2 ∂gaussianReal 0 1) = 1 := by
  have hi := (memLp_id_gaussianReal (μ := 0) (v := 1) 1).integrable (by norm_num)
  have hm : MemLp id 2 (gaussianReal 0 1) := by
    simpa using memLp_id_gaussianReal (μ := 0) (v := 1) 2
  simpa only [id_eq, ← sq, integral_const, probReal_univ, one_smul] using
    Core.stein_scalar (fun x ↦ hasDerivAt_id x) hi (integrable_const 1)
      (by simpa only [sq, id_eq] using hm.integrable_sq)

lemma continuous_prod_coord (d : ℕ) : Continuous fun y : Fin d → ℝ ↦ ∏ i, y i := by fun_prop

lemma measurable_prod_coord (d : ℕ) : Measurable fun y : Fin d → ℝ ↦ ∏ i, y i :=
  (continuous_prod_coord d).measurable

lemma integral_prod_coord {d : ℕ} (hd : 0 < d) :
    ∫ y, ∏ i : Fin d, y i ∂Core.stdGaussian d = 0 := by
  have h := integral_fintype_prod_eq_prod (fun (_ : Fin d) (t : ℝ) ↦ t)
    (μ := fun _ ↦ gaussianReal 0 1)
  simp only [integral_id_gaussianReal, Finset.prod_const, Finset.card_univ, Fintype.card_fin,
    zero_pow hd.ne'] at h
  exact h

lemma integral_prod_coord_sq (d : ℕ) :
    ∫ y, (∏ i : Fin d, y i) ^ 2 ∂Core.stdGaussian d = 1 := by
  have h := integral_fintype_prod_eq_prod (fun (_ : Fin d) (t : ℝ) ↦ t ^ 2)
    (μ := fun _ ↦ gaussianReal 0 1)
  simp only [normal_sq, Finset.prod_const_one] at h
  simpa only [Finset.prod_pow, Core.stdGaussian] using h

lemma memLp_prod_coord (d : ℕ) :
    MemLp (fun y : Fin d → ℝ ↦ ∏ i, y i) 2 (Core.stdGaussian d) := by
  simpa using Core.memLp_eval (∏ i : Fin d, X i)

/-! ## Central limit theorem for the block sums -/

lemma charFun_blockSum (d n : ℕ) (t : ℝ) :
    charFun ((blockMeasure d n).map (blockSum d n)) t =
      charFun ((Core.stdGaussian d).map fun y ↦ ∏ i, y i) ((√((n : ℝ) + 1))⁻¹ * t) ^ (n + 1) := by
  have hY := measurable_prod_coord d
  have hind : iIndepFun (fun (j : Fin (n + 1)) (ψ : Fin (n + 1) → Fin d → ℝ) ↦ ∏ i, ψ j i)
      (blockMeasure d n) :=
    iIndepFun_pi (X := fun _ (y : Fin d → ℝ) ↦ ∏ i, y i) fun _ ↦ hY.aemeasurable
  have hmeas (j : Fin (n + 1)) :
      AEMeasurable (fun ψ : Fin (n + 1) → Fin d → ℝ ↦ ∏ i, ψ j i) (blockMeasure d n) :=
    (hY.comp (measurable_pi_apply j)).aemeasurable
  have hlaw (j : Fin (n + 1)) :
      (blockMeasure d n).map (fun ψ ↦ ∏ i, ψ j i) = (Core.stdGaussian d).map fun y ↦ ∏ i, y i := by
    rw [← (measurePreserving_eval (fun _ ↦ Core.stdGaussian d) j).map_eq,
      Measure.map_map hY (measurable_pi_apply j)]
    rfl
  unfold blockSum
  rw [charFun_map_mul_comp (Finset.aemeasurable_fun_sum _ fun j _ ↦ hmeas j),
    hind.charFun_map_fun_sum_eq_prod hmeas]
  simp only [hlaw, Finset.prod_const, Finset.card_univ, Fintype.card_fin, Pi.pow_apply]

/-- The law of a block sum. -/
def blockLaw (d n : ℕ) : ProbabilityMeasure ℝ := ⟨(blockMeasure d n).map (blockSum d n), inferInstance⟩

/-- The standard Gaussian law. -/
def stdLaw : ProbabilityMeasure ℝ := ⟨gaussianReal 0 1, inferInstance⟩

/-- The laws of the block sums converge weakly to the standard Gaussian. -/
theorem tendsto_law {d : ℕ} (hd : 0 < d) : Tendsto (blockLaw d) atTop (𝓝 stdLaw) := by
  rw [ProbabilityMeasure.tendsto_iff_tendsto_charFun]
  intro t
  have hlim := (tendsto_charFun_inv_sqrt_mul_pow (measurable_prod_coord d).aemeasurable
    (integral_prod_coord hd) (by simpa only [Pi.pow_apply] using integral_prod_coord_sq d)
    t).comp (tendsto_add_atTop_nat 1)
  have hg : charFun (gaussianReal 0 1) t = Complex.exp (-(t : ℂ) ^ 2 / 2) := by
    rw [charFun_gaussianReal]
    congr 1
    push_cast
    ring
  simp only [blockLaw, stdLaw, ProbabilityMeasure.coe_mk, hg]
  refine hlim.congr fun n ↦ ?_
  simp only [Function.comp_apply, charFun_blockSum]
  push_cast
  rfl

/-! ## Second and higher moments -/

lemma blockSum_second {d : ℕ} (hd : 0 < d) (n : ℕ) :
    ∫ ψ, blockSum d n ψ ^ 2 ∂blockMeasure d n = 1 := by
  let Y : Fin (n + 1) → (Fin (n + 1) → Fin d → ℝ) → ℝ := fun j ψ ↦ ∏ i, ψ j i
  have hY := measurable_prod_coord d
  have hind : iIndepFun Y (blockMeasure d n) :=
    iIndepFun_pi (X := fun _ (y : Fin d → ℝ) ↦ ∏ i, y i) fun _ ↦ hY.aemeasurable
  have hev (j : Fin (n + 1)) := measurePreserving_eval (fun _ ↦ Core.stdGaussian d) j
  have hmem (j : Fin (n + 1)) : MemLp (Y j) 2 (blockMeasure d n) :=
    (memLp_prod_coord d).comp_measurePreserving (hev j)
  have hint (j : Fin (n + 1)) {h : ℝ → ℝ} (hh : Continuous h) :
      ∫ ψ, h (Y j ψ) ∂blockMeasure d n = ∫ y, h (∏ i, y i) ∂Core.stdGaussian d := by
    have := integral_map (μ := blockMeasure d n) (measurable_pi_apply j).aemeasurable
      (f := fun y : Fin d → ℝ ↦ h (∏ i, y i))
      (by rw [(hev j).map_eq]; exact (hh.comp (continuous_prod_coord d)).aestronglyMeasurable)
    rw [(hev j).map_eq] at this
    exact this.symm
  have hmean (j : Fin (n + 1)) : ∫ ψ, Y j ψ ∂blockMeasure d n = 0 := by
    simpa using (hint j continuous_id).trans (integral_prod_coord hd)
  have hsq (j : Fin (n + 1)) : ∫ ψ, Y j ψ ^ 2 ∂blockMeasure d n = 1 :=
    (hint j (continuous_pow 2)).trans (integral_prod_coord_sq d)
  have hcov (j k : Fin (n + 1)) :
      cov[Y j, Y k; blockMeasure d n] = if j = k then 1 else 0 := by
    split_ifs with hjk
    · subst hjk
      rw [covariance_self (hmem j).aestronglyMeasurable.aemeasurable, variance_eq_sub (hmem j)]
      simp only [Pi.pow_apply, hsq, hmean]
      norm_num
    · exact (hind.indepFun hjk).covariance_eq_zero (hmem j) (hmem k)
  have hvar : Var[fun ψ ↦ ∑ j, Y j ψ; blockMeasure d n] = (n : ℝ) + 1 := by
    rw [variance_fun_sum hmem]
    simp only [hcov, Finset.sum_ite_eq, Finset.mem_univ, ite_true, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    push_cast
    ring
  have hsum0 : ∫ ψ, ∑ j, Y j ψ ∂blockMeasure d n = 0 := by
    rw [integral_finsetSum _ fun j _ ↦ (hmem j).integrable one_le_two]
    simp [hmean]
  have hsum2 : ∫ ψ, (∑ j, Y j ψ) ^ 2 ∂blockMeasure d n = (n : ℝ) + 1 := by
    rw [← hvar, variance_of_integral_eq_zero
      (Finset.aemeasurable_fun_sum _ fun j _ ↦ (hmem j).aestronglyMeasurable.aemeasurable) hsum0]
  have hc : (√((n : ℝ) + 1))⁻¹ ^ 2 * ((n : ℝ) + 1) = 1 := by
    rw [inv_pow, Real.sq_sqrt (by positivity), inv_mul_cancel₀ (by positivity)]
  unfold blockSum
  simp_rw [mul_pow]
  rw [integral_const_mul]
  exact (congrArg _ hsum2).trans hc

lemma sharpPoly_second {d : ℕ} (hd : 0 < d) (n : ℕ) :
    ∫ x, eval x (sharpPoly d n) ^ 2 ∂Core.stdGaussian ((n + 1) * d) = 1 :=
  (integral_sharpPoly d n (continuous_pow 2)).trans (blockSum_second hd n)

lemma sharpPoly_even_moment {d : ℕ} (hd : 0 < d) (n k : ℕ) :
    ∫ x, |eval x (sharpPoly d n)| ^ (2 * (k + 1)) ∂Core.stdGaussian ((n + 1) * d) ≤
      ((2 * k + 1 : ℝ) ^ d) ^ (k + 1) := by
  have hF : Core.WienerChaos d (sharpPoly d n) := ⟨(sharpPoly_chaos d n).1, (sharpPoly_chaos d n).2⟩
  have h2 : Core.gaussE ((n + 1) * d) (sharpPoly d n ^ 2) = 1 := by
    simpa only [Core.gaussE_apply, map_pow] using sharpPoly_second hd n
  have h := hF.even_moment_le k
  rw [h2, mul_one] at h
  refine le_of_eq_of_le ?_ h
  simp only [Core.gaussE_apply, map_pow]
  congr 1
  funext x
  rw [← pow_mul, (even_two_mul (k + 1)).pow_abs]

end Sharp

/-! ## Sharpness -/

/-- Integrals of continuous functions of polynomial growth along `sharpPoly d n` converge
to their values at a standard Gaussian. -/
theorem sharpPoly_tendsto_integral {d : ℕ} (hd : 0 < d) {g : ℝ → ℝ} (hg : Continuous g)
    {C p : ℝ} (hgb : ∀ x, |g x| ≤ C * (1 + |x| ^ p)) (hp : 0 ≤ p) :
    Tendsto (fun n ↦ ∫ x, g (eval x (sharpPoly d n)) ∂gaussianMeasure ((n + 1) * d)) atTop
      (𝓝 (∫ z, g z ∂gaussianReal 0 1)) := by
  set k := ⌈p⌉₊
  have hpm : p < ((2 * (k + 1) : ℕ) : ℝ) := by
    have := Nat.le_ceil p
    push_cast
    linarith
  have hev : Even (2 * (k + 1)) := even_two_mul (k + 1)
  have hcont : Continuous fun x : ℝ ↦ |x| ^ (2 * (k + 1)) := by fun_prop
  have hint : ∀ n, Integrable (fun x ↦ |x| ^ (2 * (k + 1))) (blockLaw d n : Measure ℝ) := by
    intro n
    simp only [blockLaw, ProbabilityMeasure.coe_mk]
    rw [← law_eq, integrable_map_measure hcont.aestronglyMeasurable
      (MvPolynomial.continuous_eval _).aemeasurable]
    refine (Core.integrable_eval (sharpPoly d n ^ (2 * (k + 1)))).congr
      (ae_of_all _ fun x ↦ ?_)
    simp only [Function.comp_apply, map_pow, hev.pow_abs]
  have hK : ∀ n, ∫ x, |x| ^ (2 * (k + 1)) ∂(blockLaw d n : Measure ℝ) ≤
      ((2 * k + 1 : ℝ) ^ d) ^ (k + 1) := by
    intro n
    simp only [blockLaw, ProbabilityMeasure.coe_mk]
    rw [← law_eq, integral_map (MvPolynomial.continuous_eval _).aemeasurable
      hcont.aestronglyMeasurable]
    exact sharpPoly_even_moment hd n k
  have hν : Integrable (fun x ↦ |x| ^ (2 * (k + 1))) (stdLaw : Measure ℝ) :=
    (Core.integrable_pow_gaussian (2 * (k + 1))).congr
      (ae_of_all _ fun x ↦ (hev.pow_abs x).symm)
  refine (tendsto_integral_of_moment_bound (tendsto_law hd) hg hgb hp hpm hint hK hν).congr
    fun n ↦ ?_
  simp only [blockLaw, ProbabilityMeasure.coe_mk]
  rw [integral_map (continuous_blockSum d n).aemeasurable hg.aestronglyMeasurable]
  exact (integral_sharpPoly d n hg).symm

/-- Absolute moments of `sharpPoly d n` converge to Gaussian absolute moments. -/
theorem sharpPoly_tendsto_moment {d : ℕ} (hd : 0 < d) {p : ℝ} (hp : 0 ≤ p) :
    Tendsto (fun n ↦ ∫ x, |eval x (sharpPoly d n)| ^ p ∂gaussianMeasure ((n + 1) * d)) atTop
      (𝓝 (∫ z, |z| ^ p ∂gaussianReal 0 1)) :=
  sharpPoly_tendsto_integral hd (g := fun z ↦ |z| ^ p) (C := 1)
    (continuous_abs.rpow_const fun _ ↦ Or.inr hp)
    (fun x ↦ by rw [abs_of_nonneg (Real.rpow_nonneg (abs_nonneg x) p)]; linarith) hp

/-- The squared-excess gaps of `sharpPoly d n` tend to zero at every positive threshold. -/
theorem sharpPoly_tendsto_excess {d : ℕ} (hd : 0 < d) {b : ℝ} (hb : 0 < b) :
    Tendsto (fun n ↦ (∫ x, max (|eval x (sharpPoly d n)| - b) 0 ^ 2 ∂gaussianMeasure ((n + 1) * d))
      - ∫ z, max (|z| - b) 0 ^ 2 ∂gaussianReal 0 1) atTop (𝓝 0) := by
  rw [tendsto_sub_nhds_zero_iff]
  refine sharpPoly_tendsto_integral hd (g := fun z ↦ max (|z| - b) 0 ^ 2) (C := 1) (p := 2)
    (by fun_prop) (fun x ↦ ?_) zero_le_two
  rw [abs_of_nonneg (sq_nonneg _), Real.rpow_two]
  have h := pow_le_pow_left₀ (le_max_right (|x| - b) 0)
    (max_le (by linarith) (abs_nonneg x) : max (|x| - b) 0 ≤ |x|) 2
  linarith

/-- **Sharpness at a fixed order.** In every positive order `d` there are normalized
chaos polynomials whose absolute moments, for every finite `p ≥ 1`, converge to those of a
standard Gaussian, and whose squared excesses over every threshold `b > 0` converge to the
Gaussian squared excesses. So the constants of `janson_moments` and
`real_squared_excess` cannot be improved in any order. -/
theorem real_sharp (d : ℕ) (hd : 0 < d) :
    ∃ (N : ℕ → ℕ) (F : (n : ℕ) → MvPolynomial (Fin (N n)) ℝ),
      (∀ n, IsRealChaos d (F n)) ∧
      (∀ n, ∫ x, eval x (F n) ^ 2 ∂gaussianMeasure (N n) = 1) ∧
      (∀ p : ℝ, 1 ≤ p →
        Tendsto (fun n ↦ ∫ x, |eval x (F n)| ^ p ∂gaussianMeasure (N n)) atTop
          (𝓝 (∫ z, |z| ^ p ∂gaussianReal 0 1))) ∧
      (∀ b : ℝ, 0 < b →
        Tendsto (fun n ↦ (∫ x, max (|eval x (F n)| - b) 0 ^ 2 ∂gaussianMeasure (N n)) -
          ∫ z, max (|z| - b) 0 ^ 2 ∂gaussianReal 0 1) atTop (𝓝 0)) :=
  ⟨fun n ↦ (n + 1) * d, sharpPoly d, sharpPoly_chaos d, sharpPoly_second hd,
    fun _ hp ↦ sharpPoly_tendsto_moment hd (by linarith),
    fun _ hb ↦ sharpPoly_tendsto_excess hd hb⟩

end Chaos
