import Grothe.LowerAnalytic.RealChaos3Global
import Grothe.LowerAnalytic.RealChaos3NearGaussian
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic

/-!
# Unconditional Sharp Gaussian First-Moment Bound on `V₃(ℝᵈ)` and Circular Cubic Corollary

Unifies the certified bulk/collar SOS bound on `s(F) ≥ (1 / 2000) * E[F²]²`
(`RealChaos3Global.lean`, `Row01`–`Row23`) with the certified two-step Stein–Ornstein–Uhlenbeck
near-Gaussian bound on `0 < s(F) ≤ (1 / 2000) * E[F²]²` (`RealChaos3NearGaussian.lean`) to prove
the unconditional sharp Gaussian inequality on real third Wiener chaos in arbitrary dimension `d`:

1. **`Chaos3.abs_first_moment_lt_sqrt_two_div_pi` (strict for `F ≠ 0`):**
   `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F))`.
2. **`Chaos3.abs_first_moment_le_sqrt_two_div_pi` (for all `Chaos3 F`):**
   `∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F * F))`.
3. **`Circular.first_moment_lt_sqrt_pi_div_two` (strict for `a ≠ 0`) and
   `Circular.first_moment_le_sqrt_pi_div_two`:**
   for every circular complex cubic `q = a + i b` (`Circular J a b`, `Chaos3 a`),
   `∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < (√Real.pi / 2) * √(gaussE d (radU a b))`
   when `a ≠ 0` (sharpening `first_moment_lt_93` on unit-variance `H_{2,1}` from `93 / 100` to the
   sharp Rayleigh constant `√π / 2 ≈ 0.8862269`).

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open Filter MeasureTheory MvPolynomial Real Set
open scoped Topology

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### Part 1: Unconditional Sharp Gaussian Bound on `V₃(ℝᵈ)` -/

/-- **Unconditional strict sharp Gaussian bound on real third Wiener chaos `V₃(ℝᵈ)`:**
every nonzero `Chaos3 F` in any dimension `d` satisfies
`∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hne : F ≠ 0) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) := by
  rcases le_or_gt (rcS (gaussE d) F) ((1 / 2000 : ℝ) * gaussE d (F * F) ^ 2) with hs | hs
  · exact hF.abs_first_moment_lt_sqrt_two_div_pi_of_s_le hne hs
  · exact hF.abs_first_moment_lt_sqrt_two_div_pi_of_s_ge hne hs.le

/-- **Unconditional sharp Gaussian bound on real third Wiener chaos `V₃(ℝᵈ)`:**
every `Chaos3 F` in any dimension `d` satisfies
`∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / π) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F * F)) := by
  by_cases hne : F = 0
  · subst hne; simp
  · exact (hF.abs_first_moment_lt_sqrt_two_div_pi hne).le

/-! ### Part 2: 1D Trigonometric Integral `∫_0^{2π} |u cos θ + v sin θ| dθ = 4 √(u² + v²)` -/

private lemma integral_abs_cos_two_pi :
    ∫ θ in (0 : ℝ)..(2 * Real.pi), |Real.cos θ| = 4 := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hc_abs : Continuous (fun θ : ℝ ↦ |Real.cos θ|) := by fun_prop
  have hi : ∀ a b : ℝ, IntervalIntegrable (fun θ : ℝ ↦ |Real.cos θ|) volume a b :=
    fun a b ↦ hc_abs.intervalIntegrable a b
  have hsplit1 : ∫ θ in (0 : ℝ)..(2 * Real.pi), |Real.cos θ|
      = (∫ θ in (0 : ℝ)..(3 * Real.pi / 2), |Real.cos θ|)
        + (∫ θ in (3 * Real.pi / 2)..(2 * Real.pi), |Real.cos θ|) :=
    (intervalIntegral.integral_add_adjacent_intervals (hi _ _) (hi _ _)).symm
  have hsplit2 : ∫ θ in (0 : ℝ)..(3 * Real.pi / 2), |Real.cos θ|
      = (∫ θ in (0 : ℝ)..(Real.pi / 2), |Real.cos θ|)
        + (∫ θ in (Real.pi / 2)..(3 * Real.pi / 2), |Real.cos θ|) :=
    (intervalIntegral.integral_add_adjacent_intervals (hi _ _) (hi _ _)).symm
  have hsin_3pi2 : Real.sin (3 * Real.pi / 2) = -1 := by
    rw [show 3 * Real.pi / 2 = Real.pi / 2 + Real.pi by ring, Real.sin_add_pi, Real.sin_pi_div_two]
  have hi1 : ∫ θ in (0 : ℝ)..(Real.pi / 2), |Real.cos θ| = 1 := by
    have hcongr : ∫ θ in (0 : ℝ)..(Real.pi / 2), |Real.cos θ|
        = ∫ θ in (0 : ℝ)..(Real.pi / 2), Real.cos θ := by
      refine intervalIntegral.integral_congr fun θ hθ ↦ ?_
      rw [Set.uIcc_of_le (by positivity)] at hθ
      exact abs_of_nonneg (Real.cos_nonneg_of_mem_Icc ⟨by linarith [hθ.1], hθ.2⟩)
    rw [hcongr, intervalIntegral.integral_eq_sub_of_hasDerivAt
      (fun θ _ ↦ Real.hasDerivAt_sin θ) (Real.continuous_cos.intervalIntegrable _ _),
      Real.sin_pi_div_two, Real.sin_zero, sub_zero]
  have hi2 : ∫ θ in (Real.pi / 2)..(3 * Real.pi / 2), |Real.cos θ| = 2 := by
    have hcongr : ∫ θ in (Real.pi / 2)..(3 * Real.pi / 2), |Real.cos θ|
        = ∫ θ in (Real.pi / 2)..(3 * Real.pi / 2), -Real.cos θ := by
      refine intervalIntegral.integral_congr fun θ hθ ↦ ?_
      rw [Set.uIcc_of_le (by linarith)] at hθ
      have hnp : Real.cos θ ≤ 0 := by
        rw [show θ = (θ - Real.pi) + Real.pi by ring, Real.cos_add_pi]
        linarith [Real.cos_nonneg_of_mem_Icc
          (x := θ - Real.pi) ⟨by linarith [hθ.1], by linarith [hθ.2]⟩]
      exact abs_of_nonpos hnp
    rw [hcongr, intervalIntegral.integral_eq_sub_of_hasDerivAt
      (fun θ _ ↦ (Real.hasDerivAt_sin θ).neg)
      (Real.continuous_cos.neg.intervalIntegrable _ _)]
    simp only [Pi.neg_apply, hsin_3pi2, Real.sin_pi_div_two]
    norm_num
  have hi3 : ∫ θ in (3 * Real.pi / 2)..(2 * Real.pi), |Real.cos θ| = 1 := by
    have hcongr : ∫ θ in (3 * Real.pi / 2)..(2 * Real.pi), |Real.cos θ|
        = ∫ θ in (3 * Real.pi / 2)..(2 * Real.pi), Real.cos θ := by
      refine intervalIntegral.integral_congr fun θ hθ ↦ ?_
      rw [Set.uIcc_of_le (by linarith)] at hθ
      have hnn : 0 ≤ Real.cos θ := by
        rw [show θ = (θ - 2 * Real.pi) + 2 * Real.pi by ring, Real.cos_add_two_pi]
        exact Real.cos_nonneg_of_mem_Icc ⟨by linarith [hθ.1], by linarith [hθ.2]⟩
      exact abs_of_nonneg hnn
    rw [hcongr, intervalIntegral.integral_eq_sub_of_hasDerivAt
      (fun θ _ ↦ Real.hasDerivAt_sin θ) (Real.continuous_cos.intervalIntegrable _ _),
      Real.sin_two_pi, hsin_3pi2]
    norm_num
  rw [hsplit1, hsplit2, hi1, hi2, hi3]
  norm_num

private lemma integral_abs_lin_trig (u v : ℝ) :
    ∫ θ in (0 : ℝ)..(2 * Real.pi), |u * Real.cos θ + v * Real.sin θ| = 4 * √(u ^ 2 + v ^ 2) := by
  set r := √(u ^ 2 + v ^ 2)
  have hr_nn : 0 ≤ r := Real.sqrt_nonneg _
  have hr_sq : r ^ 2 = u ^ 2 + v ^ 2 := Real.sq_sqrt (by positivity)
  rcases hr_nn.eq_or_lt with hr0 | hr_pos
  · have hu0 : u = 0 := by nlinarith only [hr0, hr_sq, sq_nonneg u, sq_nonneg v]
    have hv0 : v = 0 := by nlinarith only [hr0, hr_sq, sq_nonneg u, sq_nonneg v]
    rw [← hr0, hu0, hv0]; simp
  · set c := u / r
    set s := v / r
    have hcs_sq : c ^ 2 + s ^ 2 = 1 := by
      dsimp only [c, s]; field_simp [hr_pos.ne']; linarith only [hr_sq]
    have hc_abs : |c| ≤ 1 := by
      rw [← Real.sqrt_sq_eq_abs]
      exact (Real.sqrt_le_sqrt (by linarith [sq_nonneg s])).trans_eq Real.sqrt_one
    obtain ⟨hc1, hc2⟩ := abs_le.mp hc_abs
    let α : ℝ := if 0 ≤ s then Real.arccos c else -Real.arccos c
    have hcos_α : Real.cos α = c := by
      dsimp only [α]
      split_ifs
      · exact Real.cos_arccos hc1 hc2
      · rw [Real.cos_neg, Real.cos_arccos hc1 hc2]
    have hsin_α : Real.sin α = s := by
      have hs_arc : Real.sin (Real.arccos c) = |s| := by
        rw [Real.sin_arccos, show 1 - c ^ 2 = s ^ 2 by linarith only [hcs_sq], Real.sqrt_sq_eq_abs]
      dsimp only [α]
      split_ifs with hs0
      · rw [hs_arc, abs_of_nonneg hs0]
      · rw [Real.sin_neg, hs_arc, abs_of_neg (lt_of_not_ge hs0), neg_neg]
    have hpt : ∀ θ : ℝ, |u * Real.cos θ + v * Real.sin θ| = r * |Real.cos (θ - α)| := fun θ ↦ by
      have hid : u * Real.cos θ + v * Real.sin θ = r * Real.cos (θ - α) := by
        rw [Real.cos_sub, hcos_α, hsin_α]
        dsimp only [c, s]; field_simp [hr_pos.ne']
      rw [hid, abs_mul, abs_of_pos hr_pos]
    simp_rw [hpt]
    rw [intervalIntegral.integral_const_mul,
      intervalIntegral.integral_comp_sub_right (fun t ↦ |Real.cos t|) α,
      zero_sub, show 2 * Real.pi - α = -α + 2 * Real.pi by ring]
    have hper : Function.Periodic (fun t : ℝ ↦ |Real.cos t|) (2 * Real.pi) :=
      fun t ↦ by simp [Real.cos_add_two_pi]
    rw [hper.intervalIntegral_add_eq (-α) 0, zero_add, integral_abs_cos_two_pi, mul_comm]

/-! ### Part 3: Sharp Circular Complex Cubic First-Moment Bounds -/

private lemma abs_abs_sub_abs_le_sub (x y : ℝ) : |(|x| - |y|)| ≤ |x - y| := by
  rw [abs_le]
  have h1 : |x| ≤ |x - y| + |y| := by
    simpa using abs_add_le (x - y) y
  have h2 : |y| ≤ |x - y| + |x| := by
    have := abs_add_le (y - x) x
    rwa [sub_add_cancel, abs_sub_comm] at this
  exact ⟨by linarith only [h2], by linarith only [h1]⟩

/-- **Sharp Gaussian first-moment bound for circular complex cubics (`q = a + i b ∈ H_{2,1}`):**
every nonzero circular cubic (`Circular J a b`, `Chaos3 a`, `a ≠ 0`) satisfies
`∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < (√π / 2) * √(E[radU a b])`. -/
theorem Circular.first_moment_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) (hne : a ≠ 0) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < (√Real.pi / 2) * √(gaussE d (radU a b)) := by
  have hE := gaussE_isGaussianExpectation d
  have hb : Chaos3 b := hc.chaos3_right ha
  have hab0 : gaussE d (a * b) = 0 := hc.gE_mul hE
  have hbb : gaussE d (b * b) = gaussE d (a * a) := (hc.gE_sq_eq hE).symm
  have haa_pos : 0 < gaussE d (a * a) := ha.gE_sq_pos_of_ne_zero hne
  have hradU_eq : gaussE d (radU a b) = 2 * gaussE d (a * a) := by
    unfold radU; rw [map_add, hbb]; ring
  set V := gaussE d (radU a b)
  have hV_pos : 0 < V := by linarith only [haa_pos, hradU_eq]
  -- Define the real phase family `F_θ = cos θ · a + sin θ · b` and its `L¹` norm `g θ`:
  let Fθ : ℝ → MvPolynomial (Fin d) ℝ := fun θ ↦ C (Real.cos θ) * a + C (Real.sin θ) * b
  let g : ℝ → ℝ := fun θ ↦ ∫ x, |eval x (Fθ θ)| ∂(stdGaussian d)
  have hFθ_chaos : ∀ θ : ℝ, Chaos3 (Fθ θ) := fun θ ↦
    (ha.const_mul_real (Real.cos θ)).add (hb.const_mul_real (Real.sin θ))
  have hFθ_var : ∀ θ : ℝ, gaussE d (Fθ θ * Fθ θ) = (1 / 2 : ℝ) * V := fun θ ↦ by
    have hsq : Fθ θ * Fθ θ
        = C (Real.cos θ ^ 2) * (a * a) + C (2 * Real.cos θ * Real.sin θ) * (a * b)
          + C (Real.sin θ ^ 2) * (b * b) := by
      dsimp only [Fθ]
      simp only [map_pow, C_mul, map_ofNat]
      ring
    rw [hsq, map_add, map_add, C_mul_apply, C_mul_apply, C_mul_apply, hab0, hbb, mul_zero,
      add_zero, ← add_mul, Real.cos_sq_add_sin_sq, one_mul]
    linarith only [hradU_eq]
  have hFθ_ne : ∀ θ : ℝ, Fθ θ ≠ 0 := fun θ hz ↦ by
    have hv := hFθ_var θ
    rw [hz, zero_mul, map_zero] at hv
    linarith only [hv, hV_pos]
  have hg_lt : ∀ θ : ℝ, g θ < √(2 / Real.pi) * √((1 / 2 : ℝ) * V) := fun θ ↦ by
    have h := (hFθ_chaos θ).abs_first_moment_lt_sqrt_two_div_pi (hFθ_ne θ)
    rwa [hFθ_var θ] at h
  -- Prove continuity of `g` via Lipschitz domination by `|cos θ - cos θ₀|` and `|sin θ - sin θ₀|`:
  have hg_cont : Continuous g := by
    rw [continuous_iff_continuousAt]
    intro θ₀
    let Ma : ℝ := ∫ x, |eval x a| ∂(stdGaussian d)
    let Mb : ℝ := ∫ x, |eval x b| ∂(stdGaussian d)
    have hlip : ∀ θ : ℝ, |g θ - g θ₀|
        ≤ |Real.cos θ - Real.cos θ₀| * Ma + |Real.sin θ - Real.sin θ₀| * Mb := fun θ ↦ by
      have hi1 : Integrable (fun x ↦ |eval x (Fθ θ)|) (stdGaussian d) :=
        (integrable_eval (Fθ θ)).norm.congr (Eventually.of_forall fun x ↦ by
          dsimp only; rw [Real.norm_eq_abs])
      have hi0 : Integrable (fun x ↦ |eval x (Fθ θ₀)|) (stdGaussian d) :=
        (integrable_eval (Fθ θ₀)).norm.congr (Eventually.of_forall fun x ↦ by
          dsimp only; rw [Real.norm_eq_abs])
      have hia : Integrable (fun x ↦ |eval x a|) (stdGaussian d) :=
        (integrable_eval a).norm.congr (Eventually.of_forall fun x ↦ by
          dsimp only; rw [Real.norm_eq_abs])
      have hib : Integrable (fun x ↦ |eval x b|) (stdGaussian d) :=
        (integrable_eval b).norm.congr (Eventually.of_forall fun x ↦ by
          dsimp only; rw [Real.norm_eq_abs])
      have hi_diff : Integrable (fun x ↦ |(|eval x (Fθ θ)| - |eval x (Fθ θ₀)|)|)
          (stdGaussian d) :=
        (hi1.sub hi0).norm.congr (Eventually.of_forall fun x ↦ by
          dsimp only [Pi.sub_apply]; rw [Real.norm_eq_abs])
      have hi_maj : Integrable (fun x ↦ |Real.cos θ - Real.cos θ₀| * |eval x a|
          + |Real.sin θ - Real.sin θ₀| * |eval x b|) (stdGaussian d) :=
        (hia.const_mul |Real.cos θ - Real.cos θ₀|).add
          (hib.const_mul |Real.sin θ - Real.sin θ₀|)
      dsimp only [g]
      rw [← integral_sub hi1 hi0]
      refine abs_integral_le_integral_abs.trans ?_
      have hm := integral_mono hi_diff hi_maj fun x ↦ ?_
      · rw [integral_add (hia.const_mul _) (hib.const_mul _),
          integral_const_mul, integral_const_mul] at hm
        exact hm
      · dsimp only
        refine (abs_abs_sub_abs_le_sub _ _).trans ?_
        have hdiff : eval x (Fθ θ) - eval x (Fθ θ₀)
            = (Real.cos θ - Real.cos θ₀) * eval x a
              + (Real.sin θ - Real.sin θ₀) * eval x b := by
          dsimp only [Fθ]; simp only [map_add, map_mul, eval_C]; ring
        rw [hdiff]
        exact (abs_add_le _ _).trans_eq (by rw [abs_mul, abs_mul])
    refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
    have hc_maj : Continuous (fun θ : ℝ ↦
        |Real.cos θ - Real.cos θ₀| * Ma + |Real.sin θ - Real.sin θ₀| * Mb) := by fun_prop
    have ht_maj : Tendsto (fun θ : ℝ ↦
        |Real.cos θ - Real.cos θ₀| * Ma + |Real.sin θ - Real.sin θ₀| * Mb) (𝓝 θ₀) (𝓝 0) := by
      simpa using hc_maj.tendsto θ₀
    filter_upwards [(tendsto_order.mp ht_maj).2 ε hε] with θ hlt
    rw [Real.dist_eq]
    exact (hlip θ).trans_lt hlt
  -- Attain maximum of `g` on compact `Icc 0 (2 * π)`:
  have h2pi_pos : 0 < 2 * Real.pi := by positivity
  obtain ⟨θ₀, _, hmax⟩ := isCompact_Icc.exists_isMaxOn
    ⟨0, left_mem_Icc.mpr h2pi_pos.le⟩ hg_cont.continuousOn
  have hint_le : ∫ θ in (0 : ℝ)..(2 * Real.pi), g θ ≤ (2 * Real.pi) * g θ₀ := by
    have hm := intervalIntegral.integral_mono_on h2pi_pos.le
      (hg_cont.intervalIntegrable (μ := volume) 0 (2 * Real.pi)) intervalIntegrable_const
      fun θ hθ ↦ (show g θ ≤ g θ₀ from hmax hθ)
    simpa [intervalIntegral.integral_const, smul_eq_mul] using hm
  have hint_lt : ∫ θ in (0 : ℝ)..(2 * Real.pi), g θ
      < 4 * ((√Real.pi / 2) * √V) := by
    have h1 : (2 * Real.pi) * g θ₀ < (2 * Real.pi) * (√(2 / Real.pi) * √((1 / 2 : ℝ) * V)) :=
      mul_lt_mul_of_pos_left (hg_lt θ₀) h2pi_pos
    have hconst_eq : (2 * Real.pi) * (√(2 / Real.pi) * √((1 / 2 : ℝ) * V))
        = 4 * ((√Real.pi / 2) * √V) := by
      have hspi_pos : 0 < √Real.pi := Real.sqrt_pos.mpr Real.pi_pos
      have hspi_sq : √Real.pi ^ 2 = Real.pi := Real.sq_sqrt Real.pi_pos.le
      rw [← Real.sqrt_mul (by positivity : (0 : ℝ) ≤ 2 / Real.pi),
        show (2 / Real.pi) * ((1 / 2 : ℝ) * V) = V / Real.pi by ring,
        Real.sqrt_div hV_pos.le]
      field_simp [hspi_pos.ne']
      rw [hspi_sq]; ring
    linarith only [hint_le, h1, hconst_eq]
  -- Fubini swap on `(volume.restrict (Ioc 0 (2π))).prod (stdGaussian d)`:
  let μθ : Measure ℝ := volume.restrict (Ioc (0 : ℝ) (2 * Real.pi))
  have : IsFiniteMeasure μθ :=
    ⟨by rw [Measure.restrict_apply_univ]; exact measure_Ioc_lt_top⟩
  let H : ℝ → (Fin d → ℝ) → ℝ := fun θ x ↦ |eval x a * Real.cos θ + eval x b * Real.sin θ|
  have hH_int : Integrable (Function.uncurry H) (μθ.prod (stdGaussian d)) := by
    have hmaj : Integrable
        (fun p : ℝ × (Fin d → ℝ) ↦ (1 : ℝ) * eval p.2 (C 2 + a * a + b * b))
        (μθ.prod (stdGaussian d)) :=
      (integrable_const (1 : ℝ)).mul_prod (integrable_eval (C 2 + a * a + b * b))
    have hH_cont : Continuous (Function.uncurry H) :=
      (((MvPolynomial.continuous_eval a).comp continuous_snd).mul
        (Real.continuous_cos.comp continuous_fst)
      |>.add (((MvPolynomial.continuous_eval b).comp continuous_snd).mul
        (Real.continuous_sin.comp continuous_fst))).abs
    refine hmaj.mono' hH_cont.aestronglyMeasurable (Eventually.of_forall fun p ↦ ?_)
    dsimp only [Function.uncurry, H]
    rw [Real.norm_eq_abs, abs_abs, one_mul]
    have htri := abs_add_le (eval p.2 a * Real.cos p.1) (eval p.2 b * Real.sin p.1)
    rw [abs_mul, abs_mul] at htri
    have hc1 := mul_le_mul_of_nonneg_left (Real.abs_cos_le_one p.1) (abs_nonneg (eval p.2 a))
    have hs1 := mul_le_mul_of_nonneg_left (Real.abs_sin_le_one p.1) (abs_nonneg (eval p.2 b))
    have qa : |eval p.2 a| ≤ 1 + eval p.2 a ^ 2 := by
      nlinarith [sq_nonneg (|eval p.2 a| - 1), sq_abs (eval p.2 a)]
    have qb : |eval p.2 b| ≤ 1 + eval p.2 b ^ 2 := by
      nlinarith [sq_nonneg (|eval p.2 b| - 1), sq_abs (eval p.2 b)]
    simp only [map_add, map_mul, eval_C]
    rw [← sq, ← sq]
    linarith only [htri, hc1, hs1, qa, qb]
  have hswap := MeasureTheory.integral_integral_swap hH_int
  have hlhs_swap : ∫ θ, (∫ x, H θ x ∂(stdGaussian d)) ∂μθ
      = ∫ θ in (0 : ℝ)..(2 * Real.pi), g θ := by
    rw [intervalIntegral.integral_of_le h2pi_pos.le]
    refine integral_congr_ae (Eventually.of_forall fun θ ↦ ?_)
    dsimp only [g, H, Fθ]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    simp only [map_add, map_mul, eval_C]; congr 1; ring
  have hrhs_swap : ∫ x, (∫ θ, H θ x ∂μθ) ∂(stdGaussian d)
      = 4 * ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    dsimp only
    have h1 : ∫ θ, H θ x ∂μθ = ∫ θ in (0 : ℝ)..(2 * Real.pi), H θ x :=
      (intervalIntegral.integral_of_le h2pi_pos.le).symm
    rw [h1, integral_abs_lin_trig]
    congr 2
    unfold radU; simp only [map_add, map_mul, sq]
  rw [hlhs_swap, hrhs_swap] at hswap
  linarith only [hswap, hint_lt]

/-- **Non-strict sharp Gaussian first-moment bound for all circular complex cubics:**
every circular cubic (`Circular J a b`, `Chaos3 a`) satisfies
`∫ x, √(eval x (radU a b)) ∂(stdGaussian d) ≤ (√π / 2) * √(E[radU a b])`. -/
theorem Circular.first_moment_le_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) ≤ (√Real.pi / 2) * √(gaussE d (radU a b)) := by
  by_cases hne : a = 0
  · have hb0 : b = 0 := by
      have hda := hc.da
      have hr0 : rotD J (0 : MvPolynomial (Fin d) ℝ) = 0 := by simp [rotD]
      rw [hne, hr0] at hda
      exact neg_eq_zero.mp hda.symm
    subst hne; subst hb0
    simp [radU]
  · exact (hc.first_moment_lt_sqrt_pi_div_two ha hne).le

/-- **Unit-normalized circular cubic sharp bound (`< √π / 2`):**
directly sharpens `first_moment_lt_93` (`< 93 / 100`) for normalized circular cubics
(`∫ a² dγ = 1 / 2`) to the sharp Rayleigh constant `√π / 2`. -/
theorem first_moment_lt_sqrt_pi_div_two_unit {d : ℕ} (a b : MvPolynomial (Fin d) ℝ)
    (ha : Chaos3 a) (haa : ∫ x, eval x a ^ 2 ∂(stdGaussian d) = 1 / 2)
    {J : Fin d → Fin d → ℝ} (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √Real.pi / 2 := by
  have haa' : gaussE d (a * a) = 1 / 2 := by
    rw [gaussE_apply, ← haa]
    exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp only [map_mul, sq])
  have hne : a ≠ 0 := by
    intro hz; rw [hz, zero_mul, map_zero] at haa'; norm_num at haa'
  have hradU : gaussE d (radU a b) = 1 := by
    unfold radU
    rw [map_add, ← hc.gE_sq_eq (gaussE_isGaussianExpectation d), haa']
    norm_num
  have hlt := hc.first_moment_lt_sqrt_pi_div_two ha hne
  rwa [hradU, Real.sqrt_one, mul_one] at hlt

end

end Grothe.LowerAnalytic
