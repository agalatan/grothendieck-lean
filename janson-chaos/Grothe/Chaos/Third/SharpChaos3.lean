import Grothe.Chaos.Third.NearGauss

/-!
# Sharp `L¹`–`L²` inequalities on real third Wiener chaos `V₃(ℝᵈ)` and circular cubics

This module assembles the near-Gaussian two-step Stein resolvent on `(0, 1 / 1730]`
(`Grothe/Chaos/Third/NearGauss.lean`) and the collar + bulk piecewise-polynomial SOS slabs on
`[1 / 2000, 90]` (`Grothe/Chaos/Third/SOSSlabs.lean`) across the overlap `[1 / 2000, 1 / 1730]`:

1. **Sharp real third-chaos `L¹`–`L²` inequality** (`chaos3_l1_lt_sqrt_two_div_pi_unit`,
   `chaos3_l1_lt_sqrt_two_div_pi`, `chaos3_l1_le_sqrt_two_div_pi`):
   for every `d : ℕ` and every `F ∈ V₃(ℝᵈ)` (`Chaos3 F`),
   `∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / π) * √(gaussE d (F * F))`,
   with **strict inequality** whenever `0 < gaussE d (F * F)`.
2. **Sharp circular cubic `L¹` inequality** (`integral_sqrt_radU_lt_sqrt_pi_div_two`):
   rotational averaging `F_θ = √2 (cos θ · a - sin θ · b) ∈ V₃(ℝᵈ)` over `θ ∈ [-π, π]` proves
   `∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √π / 2` for every normalized circular pair
   `Circular J a b` (`Chaos3 a`, `gaussE d (a * a) = 1 / 2`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Filter MeasureTheory MvPolynomial Real Set
open scoped Topology

namespace Grothe.Chaos.Third


noncomputable section

/-! ### Section 1: Sharp `L¹`–`L²` inequality on real third Wiener chaos `V₃(ℝᵈ)` -/

/-- **Sharp Gaussian `L¹` strict inequality on unit `V₃(ℝᵈ)`**: every normalized real third-chaos
polynomial `F ∈ V₃(ℝᵈ)` (`Chaos3 F`, `gaussE d (F * F) = 1`) satisfies
`∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π)`. -/
theorem chaos3_l1_lt_sqrt_two_div_pi_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  by_cases hs : gaussE d (F ^ 4) - 3 ≤ 1 / 2000
  · exact chaos3_l1_lt_sqrt_two_div_pi_of_s_le hF hF2 (hs.trans (by norm_num))
  · exact chaos3_l1_lt_sqrt_two_div_pi_of_s_ge hF hF2 (by linarith)

/-- **Sharp homogeneous strict `L¹`–`L²` inequality on `V₃(ℝᵈ)`**: for every `F ∈ V₃(ℝᵈ)` with
`0 < gaussE d (F * F)`, `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π) * √(gaussE d (F * F))`. -/
theorem chaos3_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hpos : 0 < gaussE d (F * F)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) :=
  chaos3_l1_lt_of_unit_lt (fun _ hG hG2 ↦ chaos3_l1_lt_sqrt_two_div_pi_unit hG hG2) hF hpos

/-- **Sharp global `L¹`–`L²` inequality on `V₃(ℝᵈ)`**: for every `d : ℕ` and `F ∈ V₃(ℝᵈ)`,
`∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / π) * √(gaussE d (F * F))`. -/
theorem chaos3_l1_le_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ √(2 / Real.pi) * √(gaussE d (F * F)) :=
  chaos3_l1_le_of_unit_lt (fun _ hG hG2 ↦ chaos3_l1_lt_sqrt_two_div_pi_unit hG hG2) hF

/-! ### Section 2: Rotational averaging identity on `[-π, π]` -/

private lemma integral_abs_cos_four : ∫ t in (-Real.pi)..Real.pi, |Real.cos t| = 4 := by
  have hc_int : ∀ a b : ℝ, IntervalIntegrable (fun t ↦ |Real.cos t|) volume a b :=
    fun a b ↦ Real.continuous_cos.abs.intervalIntegrable a b
  have hq1 : ∫ t in (0 : ℝ)..(Real.pi / 2), |Real.cos t| = 1 := by
    have hcongr : ∀ t ∈ Set.uIcc (0 : ℝ) (Real.pi / 2), |Real.cos t| = Real.cos t := by
      intro t ht
      rw [Set.uIcc_of_le (by positivity)] at ht
      exact abs_of_nonneg (Real.cos_nonneg_of_mem_Icc ⟨by linarith [ht.1, Real.pi_pos], ht.2⟩)
    rw [intervalIntegral.integral_congr hcongr,
      intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ ↦ Real.hasDerivAt_sin t)
        (Real.continuous_cos.intervalIntegrable _ _),
      Real.sin_pi_div_two, Real.sin_zero, sub_zero]
  have hq2 : ∫ t in (Real.pi / 2)..Real.pi, |Real.cos t| = 1 := by
    have hcongr : ∀ t ∈ Set.uIcc (Real.pi / 2) Real.pi, |Real.cos t| = -Real.cos t := by
      intro t ht
      rw [Set.uIcc_of_le (by linarith [Real.pi_pos])] at ht
      have hnn : 0 ≤ Real.cos (Real.pi - t) :=
        Real.cos_nonneg_of_mem_Icc ⟨by linarith [ht.2, Real.pi_pos], by linarith [ht.1]⟩
      rw [Real.cos_pi_sub] at hnn
      exact abs_of_nonpos (by linarith)
    rw [intervalIntegral.integral_congr hcongr,
      intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun t : ℝ ↦ -Real.sin t)
        (fun t _ ↦ (Real.hasDerivAt_sin t).neg)
        (Real.continuous_cos.neg.intervalIntegrable _ _),
      Real.sin_pi, Real.sin_pi_div_two]
    ring
  have h0pi : ∫ t in (0 : ℝ)..Real.pi, |Real.cos t| = 2 := by
    rw [← intervalIntegral.integral_add_adjacent_intervals (hc_int 0 (Real.pi / 2))
      (hc_int (Real.pi / 2) Real.pi), hq1, hq2]
    norm_num
  have hper : Function.Periodic (fun t : ℝ ↦ |Real.cos t|) Real.pi := fun t ↦ by
    dsimp only
    rw [Real.cos_add_pi, abs_neg]
  have hnpi0 : ∫ t in (-Real.pi)..0, |Real.cos t| = 2 := by
    have hshift := hper.intervalIntegral_add_eq (-Real.pi) 0
    rw [neg_add_cancel, zero_add] at hshift
    exact hshift.trans h0pi
  rw [← intervalIntegral.integral_add_adjacent_intervals (hc_int (-Real.pi) 0)
    (hc_int 0 Real.pi), hnpi0, h0pi]
  norm_num

private lemma integral_abs_rot_comb (u v : ℝ) :
    ∫ θ in (-Real.pi)..Real.pi, |√2 * (Real.cos θ * u - Real.sin θ * v)|
      = 4 * √2 * √(u ^ 2 + v ^ 2) := by
  rcases (add_nonneg (sq_nonneg u) (sq_nonneg v)).eq_or_lt with h0 | hpos
  · have hu : u = 0 := by nlinarith [sq_nonneg u, sq_nonneg v]
    have hv : v = 0 := by nlinarith [sq_nonneg u, sq_nonneg v]
    subst hu hv
    simp
  · set r := √(u ^ 2 + v ^ 2)
    have hr_pos : 0 < r := Real.sqrt_pos.2 hpos
    let z : ℂ := ⟨u, v⟩
    have hz_ne : z ≠ 0 := fun hz ↦ by
      have hu0 : u = 0 := congrArg Complex.re hz
      have hv0 : v = 0 := congrArg Complex.im hz
      subst hu0 hv0
      norm_num at hpos
    have hnorm : ‖z‖ = r := by
      rw [Complex.norm_def, Complex.normSq_mk]
      dsimp only [r]
      congr 1
      ring
    set φ := Complex.arg z
    have hcos_φ : u = r * Real.cos φ := by
      have h := Complex.cos_arg hz_ne
      change Real.cos φ = u / ‖z‖ at h
      rw [hnorm] at h
      rw [h]
      exact (mul_div_cancel₀ u hr_pos.ne').symm
    have hsin_φ : v = r * Real.sin φ := by
      have h := Complex.sin_arg z
      change Real.sin φ = v / ‖z‖ at h
      rw [hnorm] at h
      rw [h]
      exact (mul_div_cancel₀ v hr_pos.ne').symm
    have hcomb : ∀ θ : ℝ,
        |√2 * (Real.cos θ * u - Real.sin θ * v)| = (√2 * r) * |Real.cos (θ + φ)| := fun θ ↦ by
      have htrig : Real.cos θ * u - Real.sin θ * v = r * Real.cos (θ + φ) := by
        rw [hcos_φ, hsin_φ, Real.cos_add]
        ring
      rw [htrig, ← mul_assoc, abs_mul,
        abs_of_nonneg (mul_nonneg (Real.sqrt_nonneg 2) hr_pos.le)]
    simp_rw [hcomb]
    rw [intervalIntegral.integral_const_mul,
      intervalIntegral.integral_comp_add_right (fun t : ℝ ↦ |Real.cos t|) φ]
    have hper2 : Function.Periodic (fun t : ℝ ↦ |Real.cos t|) (2 * Real.pi) := fun t ↦ by
      dsimp only
      rw [show t + 2 * Real.pi = (t + Real.pi) + Real.pi by ring,
        Real.cos_add_pi, Real.cos_add_pi, neg_neg]
    have hshift := hper2.intervalIntegral_add_eq (-Real.pi + φ) (-Real.pi)
    have heq1 : -Real.pi + φ + 2 * Real.pi = Real.pi + φ := by ring
    have heq2 : -Real.pi + 2 * Real.pi = Real.pi := by ring
    rw [heq1, heq2] at hshift
    rw [hshift, integral_abs_cos_four]
    ring

/-! ### Section 3: Sharp circular cubic `L¹` inequality -/

/-- **Sharp circular cubic `L¹` inequality**: for every `a, b ∈ V₃(ℝᵈ)` forming a circular pair
`Circular J a b` with `gaussE d (a * a) = 1 / 2` (so total complex variance `E[a² + b²] = 1`),
`∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √π / 2`. -/
theorem integral_sqrt_radU_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos3 a) (haa : gaussE d (a * a) = 1 / 2)
    (hc : Circular J a b) :
    ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) < √Real.pi / 2 := by
  have hE := gaussE_isGaussianExpectation d
  have hb : Chaos3 b := hc.chaos3_right ha
  have hbb : gaussE d (b * b) = 1 / 2 := (hc.gE_sq_eq hE).symm.trans haa
  have hab0 : gaussE d (a * b) = 0 := hc.gE_mul hE
  let Fθ (θ : ℝ) : MvPolynomial (Fin d) ℝ := C √2 * (C (Real.cos θ) * a - C (Real.sin θ) * b)
  have hFθ_chaos : ∀ θ : ℝ, Chaos3 (Fθ θ) := fun θ ↦ by
    dsimp only [Fθ]
    have hsub : C (Real.cos θ) * a - C (Real.sin θ) * b
        = C (Real.cos θ) * a + C (-Real.sin θ) * b := by
      rw [map_neg, neg_mul, sub_eq_add_neg]
    rw [hsub]
    exact ((ha.const_mul (Real.cos θ)).add (hb.const_mul (-Real.sin θ))).const_mul √2
  have hFθ_var : ∀ θ : ℝ, gaussE d (Fθ θ * Fθ θ) = 1 := fun θ ↦ by
    have hexp : Fθ θ * Fθ θ
        = C (2 * Real.cos θ ^ 2) * (a * a)
          - C (4 * Real.cos θ * Real.sin θ) * (a * b)
          + C (2 * Real.sin θ ^ 2) * (b * b) := by
      dsimp only [Fθ]
      have h2 : C √2 * C √2 = (C 2 : MvPolynomial (Fin d) ℝ) := by
        rw [← C_mul, Real.mul_self_sqrt (by norm_num)]
      calc C √2 * (C (Real.cos θ) * a - C (Real.sin θ) * b)
            * (C √2 * (C (Real.cos θ) * a - C (Real.sin θ) * b))
          = (C √2 * C √2) * ((C (Real.cos θ) * a - C (Real.sin θ) * b)
              * (C (Real.cos θ) * a - C (Real.sin θ) * b)) := by ring
        _ = C 2 * ((C (Real.cos θ) * a - C (Real.sin θ) * b)
              * (C (Real.cos θ) * a - C (Real.sin θ) * b)) := by rw [h2]
        _ = C (2 * Real.cos θ ^ 2) * (a * a)
              - C (4 * Real.cos θ * Real.sin θ) * (a * b)
              + C (2 * Real.sin θ ^ 2) * (b * b) := by
            simp only [map_mul, map_pow, map_ofNat]
            ring
    rw [hexp, map_add, map_sub, C_mul_apply, C_mul_apply, C_mul_apply, haa, hbb, hab0]
    linarith [Real.cos_sq_add_sin_sq θ]
  have heval_Fθ : ∀ (x : Fin d → ℝ) (θ : ℝ),
      eval x (Fθ θ) = √2 * (Real.cos θ * eval x a - Real.sin θ * eval x b) := fun x θ ↦ by
    dsimp only [Fθ]
    simp only [map_mul, map_sub, eval_C]
  have hcomb_le : ∀ (x : Fin d → ℝ) (θ : ℝ),
      |√2 * (Real.cos θ * eval x a - Real.sin θ * eval x b)|
        ≤ 2 * (|eval x a| + |eval x b|) := fun x θ ↦ by
    rw [abs_mul, abs_of_nonneg (Real.sqrt_nonneg 2)]
    have h2 : √2 ≤ 2 := by
      nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2), sq_nonneg (2 - √2)]
    have hcs : |Real.cos θ * eval x a - Real.sin θ * eval x b| ≤ |eval x a| + |eval x b| := by
      calc |Real.cos θ * eval x a - Real.sin θ * eval x b|
          ≤ |Real.cos θ * eval x a| + |Real.sin θ * eval x b| := abs_sub _ _
        _ = |Real.cos θ| * |eval x a| + |Real.sin θ| * |eval x b| := by rw [abs_mul, abs_mul]
        _ ≤ 1 * |eval x a| + 1 * |eval x b| := add_le_add
            (mul_le_mul_of_nonneg_right (Real.abs_cos_le_one θ) (abs_nonneg _))
            (mul_le_mul_of_nonneg_right (Real.abs_sin_le_one θ) (abs_nonneg _))
        _ = |eval x a| + |eval x b| := by ring
    exact mul_le_mul h2 hcs (abs_nonneg _) (by norm_num)
  let g (θ : ℝ) : ℝ := ∫ x, |eval x (Fθ θ)| ∂(stdGaussian d)
  have hg_cont : Continuous g := by
    refine MeasureTheory.continuous_of_dominated
      (fun θ ↦ (integrable_eval (Fθ θ)).norm.aestronglyMeasurable)
      (bound := fun x ↦ 2 * (|eval x a| + |eval x b|))
      (fun θ ↦ Eventually.of_forall fun x ↦ ?_)
      (((integrable_eval a).norm.add (integrable_eval b).norm).const_mul 2)
      (Eventually.of_forall fun x ↦ ?_)
    · rw [Real.norm_eq_abs, abs_abs, heval_Fθ]
      exact hcomb_le x θ
    · simp_rw [heval_Fθ]
      fun_prop
  have hpi_le : -Real.pi ≤ Real.pi := by linarith [Real.pi_pos]
  obtain ⟨θ₀, _, hθ₀_max⟩ :=
    isCompact_Icc.exists_isMaxOn (Set.nonempty_Icc.2 hpi_le) hg_cont.continuousOn
  have hg_θ₀_lt : g θ₀ < √(2 / Real.pi) :=
    chaos3_l1_lt_sqrt_two_div_pi_unit (hFθ_chaos θ₀) (hFθ_var θ₀)
  have hint_g_le : ∫ θ in (-Real.pi)..Real.pi, g θ ≤ 2 * Real.pi * g θ₀ := by
    have hmono := intervalIntegral.integral_mono_on hpi_le
      (hg_cont.intervalIntegrable (μ := volume) (-Real.pi) Real.pi)
      (intervalIntegrable_const (μ := volume))
      (fun θ hθ ↦ isMaxOn_iff.1 hθ₀_max θ hθ)
    rw [intervalIntegral.integral_const, smul_eq_mul] at hmono
    linarith
  have hint_g_lt : ∫ θ in (-Real.pi)..Real.pi, g θ < 4 * √2 * (√Real.pi / 2) := by
    have hlt : 2 * Real.pi * g θ₀ < 2 * Real.pi * √(2 / Real.pi) :=
      mul_lt_mul_of_pos_left hg_θ₀_lt (by positivity)
    have hconst_eq : 2 * Real.pi * √(2 / Real.pi) = 4 * √2 * (√Real.pi / 2) := by
      have hpi0 : 0 < Real.pi := Real.pi_pos
      rw [Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 2)]
      have hpi_sq : Real.pi = √Real.pi * √Real.pi := (Real.mul_self_sqrt hpi0.le).symm
      have hsp_ne : √Real.pi ≠ 0 := (Real.sqrt_pos.2 hpi0).ne'
      calc 2 * Real.pi * (√2 / √Real.pi)
          = 2 * (√Real.pi * √Real.pi) * (√2 / √Real.pi) := by nth_rw 1 [hpi_sq]
        _ = 4 * √2 * (√Real.pi / 2) := by field_simp [hsp_ne]; ring
    linarith
  let H (x : Fin d → ℝ) (θ : ℝ) : ℝ := |eval x (Fθ θ)|
  have hswap : ∫ x, (∫ θ in (-Real.pi)..Real.pi, H x θ) ∂(stdGaussian d)
      = ∫ θ in (-Real.pi)..Real.pi, g θ := by
    refine integral_stdGaussian_intervalIntegral_swap hpi_le (2 + a ^ 2 + b ^ 2) (C₀ := 2) ?_ ?_
    · have hc_θ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ max (-Real.pi) (min Real.pi p.2) :=
        continuous_const.max (continuous_const.min continuous_snd)
      have hc_a : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 a :=
        (continuous_eval a).comp continuous_fst
      have hc_b : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 b :=
        (continuous_eval b).comp continuous_fst
      have heq : (fun p : (Fin d → ℝ) × ℝ ↦ H p.1 (max (-Real.pi) (min Real.pi p.2)))
          = fun p : (Fin d → ℝ) × ℝ ↦
              |√2 * (Real.cos (max (-Real.pi) (min Real.pi p.2)) * eval p.1 a
                - Real.sin (max (-Real.pi) (min Real.pi p.2)) * eval p.1 b)| := by
        ext p
        exact congrArg abs (heval_Fθ p.1 _)
      rw [heq]
      exact (continuous_const.mul (((Real.continuous_cos.comp hc_θ).mul hc_a).sub
        ((Real.continuous_sin.comp hc_θ).mul hc_b))).abs
    · intro x θ _
      dsimp only [H]
      rw [abs_abs, heval_Fθ]
      have ha_le : |eval x a| ≤ 1 + eval x a ^ 2 := by
        rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval x a - 1), sq_nonneg (eval x a + 1)]
      have hb_le : |eval x b| ≤ 1 + eval x b ^ 2 := by
        rw [abs_le]; constructor <;> nlinarith [sq_nonneg (eval x b - 1), sq_nonneg (eval x b + 1)]
      refine (hcomb_le x θ).trans ?_
      simp only [map_add, map_ofNat, map_pow]
      linarith
  have hlhs_eq : ∫ x, (∫ θ in (-Real.pi)..Real.pi, H x θ) ∂(stdGaussian d)
      = (4 * √2) * ∫ x, √(eval x (radU a b)) ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    dsimp only [H]
    simp_rw [heval_Fθ]
    rw [integral_abs_rot_comb]
    have hrad : eval x a ^ 2 + eval x b ^ 2 = eval x (radU a b) := by
      unfold radU
      simp only [map_add, map_mul, sq]
    rw [hrad]
  rw [hlhs_eq] at hswap
  have hmul_lt : (4 * √2) * ∫ x, √(eval x (radU a b)) ∂(stdGaussian d)
      < (4 * √2) * (√Real.pi / 2) := by
    linarith [hswap, hint_g_lt]
  exact lt_of_mul_lt_mul_left hmul_lt (by positivity)

end

end Grothe.Chaos.Third
