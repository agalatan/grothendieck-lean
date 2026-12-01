import Grothe.Chaos.Fourth.SOSSlabs
import Grothe.Chaos.Fourth.SharpChaos4

/-!
# Complex `(3, 1)` and `(2, 2)` quartic Wiener chaos transfer via `U(1)` phase projection

This module transfers real fourth-chaos `L¹`–`L²` inequalities on `V₄(ℝᵈ)` to arbitrary pairs
`(a, b) ∈ V₄(ℝᵈ) × V₄(ℝᵈ)` (covering **both** non-circular `H_{2,2}(ℂⁿ)` and circular
`H_{3,1}(ℂⁿ)`), and proves the exact polynomial Ornstein–Uhlenbeck and complex-rotation identities
for explicit `(3, 1)` and `(2, 2)` Wick quartics on `ℝ^{2n}`:

1. **General `U(1)` phase-projection theorem (`chaos4_pair_l1_lt`, `chaos4_pair_l1_le`)**:
   for any `a, b ∈ V₄(ℝᵈ)` (`Chaos4 a`, `Chaos4 b`), projecting along `F_θ = cos θ · a - sin θ · b`
   over `θ ∈ [-π, π]` yields
   `∫ x, √(a(x)² + b(x)²) ∂γ_d < (π / (2 √2)) · K · √(E[a² + b²])` whenever `0 < E[a² + b²]` and
   every nonzero `F_θ` satisfies `E|F_θ| < K √(E[F_θ²])` (no circularity assumption needed!).
2. **Weight-2 circular invariance on `H_{3,1}(ℂⁿ)` (`CircularWeight2`)**:
   when `D_J a = -2 b` and `D_J b = 2 a` for an antisymmetric `J`, every normalized slice
   `F_θ = √2 (cos θ · a - sin θ · b)` has **constant** second and fourth moments
   `E[F_θ²] = E[a² + b²]` and `E[F_θ⁴] = (3 / 2) E[(a² + b²)²]`, so its real fourth cumulant is
   `E[F_θ⁴] - 3 (E[F_θ²])² = (3 / 2) (E[(a² + b²)²] - 2 (E[a² + b²])²)`.
3. **Complex `(3, 1)` and `(2, 2)` Wick quartic algebra (`CPoly`)**:
   holomorphic/antiholomorphic complex carré-du-champ rules `Γ_ℂ(z_a, z_b) = 0`,
   `Γ_ℂ(z̄_j, z̄_k) = 0`, `Γ_ℂ(z_a, z̄_k) = 2 δ_{ak}` prove `Chaos4` membership of both `(3, 1)` and
   `(2, 2)` Wick quartics and `CircularWeight2` for `(3, 1)` without index case splits.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Filter MeasureTheory MvPolynomial Real Set
open scoped Topology ComplexConjugate

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Trigonometric integrals on `[-π, π]` -/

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

private lemma integral_abs_rot_unit (u v : ℝ) :
    ∫ θ in (-Real.pi)..Real.pi, |Real.cos θ * u - Real.sin θ * v|
      = 4 * √(u ^ 2 + v ^ 2) := by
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
      exact congrArg Real.sqrt (by ring)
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
        |Real.cos θ * u - Real.sin θ * v| = r * |Real.cos (θ + φ)| := fun θ ↦ by
      have htrig : Real.cos θ * u - Real.sin θ * v = r * Real.cos (θ + φ) := by
        rw [hcos_φ, hsin_φ, Real.cos_add]
        ring
      rw [htrig, abs_mul, abs_of_nonneg hr_pos.le]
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

private lemma integral_cos_sq_pi :
    ∫ θ in (-Real.pi)..Real.pi, Real.cos θ ^ 2 = Real.pi := by
  have hd : ∀ θ : ℝ,
      HasDerivAt (fun t : ℝ ↦ t / 2 + Real.sin (2 * t) / 4) (Real.cos θ ^ 2) θ := fun θ ↦ by
    have h2 : HasDerivAt (fun t : ℝ ↦ 2 * t) 2 θ := by
      simpa using (hasDerivAt_id θ).const_mul (2 : ℝ)
    have hs : HasDerivAt (fun t : ℝ ↦ Real.sin (2 * t) / 4) (Real.cos (2 * θ) / 2) θ := by
      convert (h2.sin).div_const 4 using 1
      ring
    refine ((hasDerivAt_id θ).div_const 2).add hs |>.congr_deriv ?_
    rw [Real.cos_two_mul]
    ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun θ _ ↦ hd θ)
    ((Real.continuous_cos.pow 2).intervalIntegrable _ _)]
  have hs1 : Real.sin (2 * Real.pi) = 0 := Real.sin_two_pi
  have hs2 : Real.sin (2 * -Real.pi) = 0 := by
    rw [show 2 * -Real.pi = -(2 * Real.pi) by ring, Real.sin_neg, Real.sin_two_pi, neg_zero]
  rw [hs1, hs2]
  ring

private lemma integral_sin_sq_pi :
    ∫ θ in (-Real.pi)..Real.pi, Real.sin θ ^ 2 = Real.pi := by
  have heq : ∀ θ : ℝ, Real.sin θ ^ 2 = 1 - Real.cos θ ^ 2 := fun θ ↦ by
    linarith [Real.sin_sq_add_cos_sq θ]
  simp_rw [heq]
  have hc2 : IntervalIntegrable (fun θ ↦ Real.cos θ ^ 2) volume (-Real.pi) Real.pi :=
    (by fun_prop : Continuous fun θ ↦ Real.cos θ ^ 2).intervalIntegrable _ _
  rw [intervalIntegral.integral_sub intervalIntegrable_const hc2,
    intervalIntegral.integral_const, smul_eq_mul, integral_cos_sq_pi]
  ring

private lemma integral_two_cos_sin_zero :
    ∫ θ in (-Real.pi)..Real.pi, (2 * Real.cos θ * Real.sin θ) = 0 := by
  have hd : ∀ θ : ℝ,
      HasDerivAt (fun t : ℝ ↦ Real.sin t ^ 2) (2 * Real.cos θ * Real.sin θ) θ := fun θ ↦ by
    convert (Real.hasDerivAt_sin θ).pow 2 using 1
    ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun θ _ ↦ hd θ)
    (((continuous_const.mul Real.continuous_cos).mul Real.continuous_sin).intervalIntegrable _ _),
    Real.sin_neg, Real.sin_pi]
  ring

/-! ### Section 2: General `U(1)` phase-projection bound for any pair `a, b ∈ Chaos4` -/

private lemma intervalIntegral_sq_le_length_mul {a b : ℝ} (hab : a ≤ b) {g : ℝ → ℝ}
    (hg : Continuous g) :
    (∫ θ in a..b, g θ) ^ 2 ≤ (b - a) * ∫ θ in a..b, (g θ) ^ 2 := by
  set L := b - a
  set I := ∫ θ in a..b, g θ
  have hnn : 0 ≤ ∫ θ in a..b, (L * g θ - I) ^ 2 :=
    intervalIntegral.integral_nonneg hab fun θ _ ↦ sq_nonneg _
  have hexp : ∀ θ : ℝ, (L * g θ - I) ^ 2 = L ^ 2 * (g θ) ^ 2 - (2 * L * I) * g θ + I ^ 2 :=
    fun θ ↦ by ring
  simp_rw [hexp] at hnn
  have hi_g2 : IntervalIntegrable (fun θ ↦ L ^ 2 * (g θ) ^ 2) volume a b :=
    ((hg.pow 2).const_mul (L ^ 2)).intervalIntegrable a b
  have hi_g : IntervalIntegrable (fun θ ↦ (2 * L * I) * g θ) volume a b :=
    (hg.const_mul (2 * L * I)).intervalIntegrable a b
  rw [intervalIntegral.integral_add (hi_g2.sub hi_g) intervalIntegrable_const,
    intervalIntegral.integral_sub hi_g2 hi_g,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const, smul_eq_mul] at hnn
  have hkey : 0 ≤ L * (L * (∫ θ in a..b, (g θ) ^ 2) - I ^ 2) := by
    have : L ^ 2 * (∫ θ in a..b, (g θ) ^ 2) - 2 * L * I * I + (b - a) * I ^ 2
        = L * (L * (∫ θ in a..b, (g θ) ^ 2) - I ^ 2) := by
      dsimp only [L]; ring
    linarith
  rcases (sub_nonneg.2 hab).eq_or_lt with hL0 | hLpos
  · have hab_eq : a = b := by linarith
    subst hab_eq
    simp [I]
  · have hsub : 0 ≤ L * (∫ θ in a..b, (g θ) ^ 2) - I ^ 2 :=
      nonneg_of_mul_nonneg_right hkey hLpos
    linarith

private lemma intervalIntegral_pos_of_cont_nonneg {a b θ₀ : ℝ} {h : ℝ → ℝ}
    (hcont : Continuous h) (hnn : ∀ θ, 0 ≤ h θ)
    (hmem : a < θ₀ ∧ θ₀ < b) (hpos : 0 < h θ₀) :
    0 < ∫ θ in a..b, h θ := by
  have hab : a ≤ b := (hmem.1.trans hmem.2).le
  obtain ⟨δ, hδ_pos, hball⟩ := Metric.continuous_iff.1 hcont θ₀ (h θ₀ / 2) (half_pos hpos)
  set r := min (δ / 2) (min ((θ₀ - a) / 2) ((b - θ₀) / 2))
  have hr_pos : 0 < r :=
    lt_min (half_pos hδ_pos) (lt_min (half_pos (sub_pos.2 hmem.1)) (half_pos (sub_pos.2 hmem.2)))
  have ha_lo : a ≤ θ₀ - r := by
    have : r ≤ (θ₀ - a) / 2 := (min_le_right _ _).trans (min_le_left _ _)
    linarith [hmem.1]
  have hlo_hi : θ₀ - r ≤ θ₀ + r := by linarith
  have hhi_b : θ₀ + r ≤ b := by
    have : r ≤ (b - θ₀) / 2 := (min_le_right _ _).trans (min_le_right _ _)
    linarith [hmem.2]
  have hge_mid : ∀ θ ∈ Set.Icc (θ₀ - r) (θ₀ + r), h θ₀ / 2 ≤ h θ := by
    intro θ hθ
    have hdist : dist θ θ₀ < δ := by
      rw [Real.dist_eq, abs_lt]
      have : r ≤ δ / 2 := min_le_left _ _
      constructor <;> linarith [hθ.1, hθ.2]
    have hlt := hball θ hdist
    rw [Real.dist_eq, abs_lt] at hlt
    linarith
  have hint := fun u v ↦ hcont.intervalIntegrable (μ := volume) u v
  have hsplit : ∫ θ in a..b, h θ
      = (∫ θ in a..(θ₀ - r), h θ) + (∫ θ in (θ₀ - r)..(θ₀ + r), h θ)
        + (∫ θ in (θ₀ + r)..b, h θ) := by
    rw [intervalIntegral.integral_add_adjacent_intervals (hint a (θ₀ - r))
      (hint (θ₀ - r) (θ₀ + r)),
      intervalIntegral.integral_add_adjacent_intervals (hint a (θ₀ + r)) (hint (θ₀ + r) b)]
  have h1 : 0 ≤ ∫ θ in a..(θ₀ - r), h θ :=
    intervalIntegral.integral_nonneg ha_lo fun θ _ ↦ hnn θ
  have h3 : 0 ≤ ∫ θ in (θ₀ + r)..b, h θ :=
    intervalIntegral.integral_nonneg hhi_b fun θ _ ↦ hnn θ
  have h2 : 2 * r * (h θ₀ / 2) ≤ ∫ θ in (θ₀ - r)..(θ₀ + r), h θ := by
    have hm := intervalIntegral.integral_mono_on hlo_hi intervalIntegrable_const
      (hint (θ₀ - r) (θ₀ + r)) hge_mid
    rw [intervalIntegral.integral_const, smul_eq_mul] at hm
    linarith
  have hmid_pos : 0 < 2 * r * (h θ₀ / 2) := by positivity
  linarith

/-- **General `U(1)` phase-projection strict bound**: if every nonzero slice
`F_θ = cos θ · a - sin θ · b` satisfies `E|F_θ| < K √(E[F_θ²])` (`K > 0`) and
`0 < gaussE d (a ^ 2 + b ^ 2)`, then
`∫ x, √(a(x)² + b(x)²) ∂γ_d < (π / (2 √2)) · K · √(gaussE d (a ^ 2 + b ^ 2))`. -/
theorem chaos4_pair_l1_lt {d : ℕ} {a b : MvPolynomial (Fin d) ℝ} {K : ℝ} (hK : 0 < K)
    (hslice : ∀ θ : ℝ,
      let Fθ := C (Real.cos θ) * a - C (Real.sin θ) * b
      0 < gaussE d (Fθ ^ 2) →
        ∫ x, |eval x Fθ| ∂(stdGaussian d) < K * √(gaussE d (Fθ ^ 2)))
    (hpos : 0 < gaussE d (a ^ 2 + b ^ 2)) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (Real.pi / (2 * √2)) * K * √(gaussE d (a ^ 2 + b ^ 2)) := by
  let Fθ (θ : ℝ) : MvPolynomial (Fin d) ℝ := C (Real.cos θ) * a - C (Real.sin θ) * b
  let g (θ : ℝ) : ℝ := ∫ x, |eval x (Fθ θ)| ∂(stdGaussian d)
  let v (θ : ℝ) : ℝ := gaussE d (Fθ θ ^ 2)
  have hv_eq : ∀ θ : ℝ, v θ = Real.cos θ ^ 2 * gaussE d (a ^ 2)
      - (2 * Real.cos θ * Real.sin θ) * gaussE d (a * b)
      + Real.sin θ ^ 2 * gaussE d (b ^ 2) := fun θ ↦ by
    have hp : Fθ θ ^ 2 = C (Real.cos θ ^ 2) * a ^ 2
        - C (2 * Real.cos θ * Real.sin θ) * (a * b)
        + C (Real.sin θ ^ 2) * b ^ 2 := by
      dsimp only [Fθ]
      simp only [map_mul, map_pow, map_ofNat]
      ring
    dsimp only [v]
    rw [hp, map_add, map_sub, C_mul_apply, C_mul_apply, C_mul_apply]
  have hv_cont : Continuous v := by
    rw [show v = fun θ ↦ Real.cos θ ^ 2 * gaussE d (a ^ 2)
      - (2 * Real.cos θ * Real.sin θ) * gaussE d (a * b)
      + Real.sin θ ^ 2 * gaussE d (b ^ 2) from funext hv_eq]
    fun_prop
  have heval_Fθ : ∀ (x : Fin d → ℝ) (θ : ℝ),
      eval x (Fθ θ) = Real.cos θ * eval x a - Real.sin θ * eval x b := fun x θ ↦ by
    dsimp only [Fθ]; simp only [map_sub, map_mul, eval_C]
  have hcomb_le : ∀ (x : Fin d → ℝ) (θ : ℝ),
      |Real.cos θ * eval x a - Real.sin θ * eval x b| ≤ |eval x a| + |eval x b| := fun x θ ↦ by
    calc |Real.cos θ * eval x a - Real.sin θ * eval x b|
        ≤ |Real.cos θ * eval x a| + |Real.sin θ * eval x b| := abs_sub _ _
      _ = |Real.cos θ| * |eval x a| + |Real.sin θ| * |eval x b| := by rw [abs_mul, abs_mul]
      _ ≤ 1 * |eval x a| + 1 * |eval x b| := add_le_add
          (mul_le_mul_of_nonneg_right (Real.abs_cos_le_one θ) (abs_nonneg _))
          (mul_le_mul_of_nonneg_right (Real.abs_sin_le_one θ) (abs_nonneg _))
      _ = |eval x a| + |eval x b| := by ring
  have hg_cont : Continuous g := by
    refine MeasureTheory.continuous_of_dominated
      (fun θ ↦ (integrable_eval (Fθ θ)).norm.aestronglyMeasurable)
      (bound := fun x ↦ |eval x a| + |eval x b|)
      (fun θ ↦ Eventually.of_forall fun x ↦ ?_)
      ((integrable_eval a).norm.add (integrable_eval b).norm)
      (Eventually.of_forall fun x ↦ ?_)
    · rw [Real.norm_eq_abs, abs_abs, heval_Fθ]; exact hcomb_le x θ
    · simp_rw [heval_Fθ]; fun_prop
  have hg_nn : ∀ θ : ℝ, 0 ≤ g θ := fun θ ↦ integral_nonneg fun _ ↦ abs_nonneg _
  have hv_nn : ∀ θ : ℝ, 0 ≤ v θ := fun θ ↦ gaussE_sq_nonneg (Fθ θ)
  have hg2_le : ∀ θ : ℝ, (g θ) ^ 2 ≤ K ^ 2 * v θ := fun θ ↦ by
    rcases (hv_nn θ).eq_or_lt with hv0 | hvpos
    · have hzero_sq : ∫ x, (eval x (Fθ θ)) ^ 2 ∂(stdGaussian d) = 0 := by
        simpa [v, gaussE_apply, map_pow] using hv0.symm
      have hae := (integral_eq_zero_iff_of_nonneg (fun _ ↦ sq_nonneg _)
        (integrable_eval (Fθ θ ^ 2) |>.congr
          (Eventually.of_forall fun x ↦ by simp))).1 hzero_sq
      have hg0 : g θ = 0 := by
        refine integral_eq_zero_of_ae (hae.mono fun x hx ↦ ?_)
        dsimp only [Pi.zero_apply] at hx ⊢
        simp [sq_eq_zero_iff.1 hx]
      rw [hg0, ← hv0]; norm_num
    · have hlt := hslice θ hvpos
      have hsq : (g θ) ^ 2 < (K * √(v θ)) ^ 2 :=
        pow_lt_pow_left₀ hlt (hg_nn θ) (by decide)
      rw [mul_pow, Real.sq_sqrt hvpos.le] at hsq
      exact hsq.le
  have hθ_strict : ∃ θ₀ : ℝ, (-Real.pi < θ₀ ∧ θ₀ < Real.pi) ∧ 0 < K ^ 2 * v θ₀ - (g θ₀) ^ 2 := by
    have hsum : 0 < gaussE d (a ^ 2) + gaussE d (b ^ 2) := by rwa [map_add] at hpos
    have hv_strict : ∀ {θ₀ : ℝ}, 0 < v θ₀ → 0 < K ^ 2 * v θ₀ - (g θ₀) ^ 2 := fun {θ₀} hv0 ↦ by
      have hlt := hslice θ₀ hv0
      have hsq : (g θ₀) ^ 2 < (K * √(v θ₀)) ^ 2 :=
        pow_lt_pow_left₀ hlt (hg_nn θ₀) (by decide)
      rw [mul_pow, Real.sq_sqrt hv0.le] at hsq
      linarith
    rcases (gaussE_sq_nonneg a).eq_or_lt with ha0 | hapos
    · have hbpos : 0 < gaussE d (b ^ 2) := by linarith
      refine ⟨Real.pi / 2, ⟨by linarith [Real.pi_pos], by linarith [Real.pi_pos]⟩, hv_strict ?_⟩
      rw [hv_eq (Real.pi / 2), Real.cos_pi_div_two, Real.sin_pi_div_two]
      linarith
    · refine ⟨0, ⟨by linarith [Real.pi_pos], Real.pi_pos⟩, hv_strict ?_⟩
      rw [hv_eq 0, Real.cos_zero, Real.sin_zero]
      linarith
  obtain ⟨θ₀, hθ₀_mem, hθ₀_pos⟩ := hθ_strict
  have hint_diff_pos : 0 < ∫ θ in (-Real.pi)..Real.pi, (K ^ 2 * v θ - (g θ) ^ 2) :=
    intervalIntegral_pos_of_cont_nonneg
      ((hv_cont.const_mul (K ^ 2)).sub (hg_cont.pow 2))
      (fun θ ↦ sub_nonneg.2 (hg2_le θ)) hθ₀_mem hθ₀_pos
  have hint_v : ∫ θ in (-Real.pi)..Real.pi, v θ = Real.pi * gaussE d (a ^ 2 + b ^ 2) := by
    simp_rw [hv_eq]
    have hi1 : IntervalIntegrable (fun θ ↦ Real.cos θ ^ 2 * gaussE d (a ^ 2))
        volume (-Real.pi) Real.pi :=
      ((Real.continuous_cos.pow 2).mul continuous_const).intervalIntegrable _ _
    have hi2 : IntervalIntegrable (fun θ ↦ (2 * Real.cos θ * Real.sin θ) * gaussE d (a * b))
        volume (-Real.pi) Real.pi :=
      (((continuous_const.mul Real.continuous_cos).mul Real.continuous_sin).mul
        continuous_const).intervalIntegrable _ _
    have hi3 : IntervalIntegrable (fun θ ↦ Real.sin θ ^ 2 * gaussE d (b ^ 2))
        volume (-Real.pi) Real.pi :=
      ((Real.continuous_sin.pow 2).mul continuous_const).intervalIntegrable _ _
    rw [intervalIntegral.integral_add (hi1.sub hi2) hi3, intervalIntegral.integral_sub hi1 hi2,
      intervalIntegral.integral_mul_const, intervalIntegral.integral_mul_const,
      intervalIntegral.integral_mul_const,
      integral_cos_sq_pi, integral_sin_sq_pi, integral_two_cos_sin_zero, map_add]
    ring
  have hint_g2_lt : ∫ θ in (-Real.pi)..Real.pi, (g θ) ^ 2
      < K ^ 2 * Real.pi * gaussE d (a ^ 2 + b ^ 2) := by
    have hkv : IntervalIntegrable (fun θ ↦ K ^ 2 * v θ) volume (-Real.pi) Real.pi :=
      (hv_cont.const_mul (K ^ 2)).intervalIntegrable _ _
    have hg2 : IntervalIntegrable (fun θ ↦ (g θ) ^ 2) volume (-Real.pi) Real.pi :=
      (by fun_prop : Continuous fun θ ↦ (g θ) ^ 2).intervalIntegrable _ _
    rw [intervalIntegral.integral_sub hkv hg2,
      intervalIntegral.integral_const_mul, hint_v] at hint_diff_pos
    linarith
  have hpi_le : -Real.pi ≤ Real.pi := by linarith [Real.pi_pos]
  have hcs := intervalIntegral_sq_le_length_mul hpi_le hg_cont
  rw [show Real.pi - -Real.pi = 2 * Real.pi by ring] at hcs
  have hI_sq_lt : (∫ θ in (-Real.pi)..Real.pi, g θ) ^ 2
      < 2 * Real.pi ^ 2 * K ^ 2 * gaussE d (a ^ 2 + b ^ 2) := by
    have hmul := mul_lt_mul_of_pos_left hint_g2_lt (by positivity : 0 < 2 * Real.pi)
    linarith
  let H (x : Fin d → ℝ) (θ : ℝ) : ℝ := |eval x (Fθ θ)|
  have hswap : ∫ x, (∫ θ in (-Real.pi)..Real.pi, H x θ) ∂(stdGaussian d)
      = ∫ θ in (-Real.pi)..Real.pi, g θ := by
    refine integral_stdGaussian_intervalIntegral_swap hpi_le (2 + a ^ 2 + b ^ 2) (C₀ := 1) ?_ ?_
    · have hc_θ : Continuous fun p : (Fin d → ℝ) × ℝ ↦ max (-Real.pi) (min Real.pi p.2) :=
        continuous_const.max (continuous_const.min continuous_snd)
      have hc_a : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 a :=
        (continuous_eval a).comp continuous_fst
      have hc_b : Continuous fun p : (Fin d → ℝ) × ℝ ↦ eval p.1 b :=
        (continuous_eval b).comp continuous_fst
      have heq : (fun p : (Fin d → ℝ) × ℝ ↦ H p.1 (max (-Real.pi) (min Real.pi p.2)))
          = fun p : (Fin d → ℝ) × ℝ ↦
              |Real.cos (max (-Real.pi) (min Real.pi p.2)) * eval p.1 a
                - Real.sin (max (-Real.pi) (min Real.pi p.2)) * eval p.1 b| := by
        ext p; exact congrArg abs (heval_Fθ p.1 _)
      rw [heq]
      exact (((Real.continuous_cos.comp hc_θ).mul hc_a).sub
        ((Real.continuous_sin.comp hc_θ).mul hc_b)).abs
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
      = 4 * ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    dsimp only [H]
    simp_rw [heval_Fθ]
    exact integral_abs_rot_unit (eval x a) (eval x b)
  rw [hlhs_eq] at hswap
  rw [← hswap] at hI_sq_lt
  set L := ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
  set R := (Real.pi / (2 * √2)) * K * √(gaussE d (a ^ 2 + b ^ 2))
  have hL_nn : 0 ≤ L := integral_nonneg fun _ ↦ Real.sqrt_nonneg _
  have hR_pos : 0 < R := by
    dsimp only [R]
    have hpi : 0 < Real.pi := Real.pi_pos
    have hrad : 0 < √(gaussE d (a ^ 2 + b ^ 2)) := Real.sqrt_pos.2 hpos
    positivity
  have hR_sq : 16 * R ^ 2 = 2 * Real.pi ^ 2 * K ^ 2 * gaussE d (a ^ 2 + b ^ 2) := by
    dsimp only [R]
    have hs2 : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
    have hsU : (√(gaussE d (a ^ 2 + b ^ 2))) ^ 2 = gaussE d (a ^ 2 + b ^ 2) :=
      Real.sq_sqrt hpos.le
    calc 16 * ((Real.pi / (2 * √2)) * K * √(gaussE d (a ^ 2 + b ^ 2))) ^ 2
        = (16 / (4 * (√2 : ℝ) ^ 2)) * Real.pi ^ 2 * K ^ 2
            * (√(gaussE d (a ^ 2 + b ^ 2))) ^ 2 := by ring
      _ = 2 * Real.pi ^ 2 * K ^ 2 * gaussE d (a ^ 2 + b ^ 2) := by
          rw [hs2, hsU]; ring
  have hLR_sq : L ^ 2 < R ^ 2 := by
    have : 16 * L ^ 2 < 16 * R ^ 2 := by
      calc 16 * L ^ 2 = (4 * L) ^ 2 := by ring
        _ < 2 * Real.pi ^ 2 * K ^ 2 * gaussE d (a ^ 2 + b ^ 2) := hI_sq_lt
        _ = 16 * R ^ 2 := hR_sq.symm
    linarith
  rw [← Real.sqrt_sq hL_nn, ← Real.sqrt_sq hR_pos.le]
  exact Real.sqrt_lt_sqrt (sq_nonneg L) hLR_sq

/-- **Sharp unconditional complex-pair `L¹`–`L²` bound (`<`) on `Chaos4 × Chaos4`**: whenever
`0 < gaussE d (a ^ 2 + b ^ 2)`,
`∫ x, √(a(x)² + b(x)²) ∂γ_d < (√π / 2) · √(gaussE d (a ^ 2 + b ^ 2))`. -/
theorem chaos4_pair_l1_lt_sqrt_pi_div_two {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2)) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have h := chaos4_pair_l1_lt (K := √(2 / Real.pi)) (by positivity)
    (fun θ hθ ↦ chaos4_l1_lt_sqrt_two_div_pi_sharp
      ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ) hpos
  refine h.trans_eq ?_
  have hpi0 : 0 < Real.pi := Real.pi_pos
  have hsp_ne : √Real.pi ≠ 0 := (Real.sqrt_pos.2 hpi0).ne'
  have hs2_ne : (√2 : ℝ) ≠ 0 := (Real.sqrt_pos.2 (by norm_num)).ne'
  have hpi_sq : Real.pi = √Real.pi * √Real.pi := (Real.mul_self_sqrt hpi0.le).symm
  rw [Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 2)]
  calc (Real.pi / (2 * √2)) * (√2 / √Real.pi) * √(gaussE d (a ^ 2 + b ^ 2))
      = ((√Real.pi * √Real.pi) / (2 * √2)) * (√2 / √Real.pi)
          * √(gaussE d (a ^ 2 + b ^ 2)) := by nth_rw 1 [hpi_sq]
    _ = (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) := by
        field_simp [hsp_ne, hs2_ne]

/-- **Sharp unconditional complex-pair `L¹`–`L²` bound (`≤`) on `Chaos4 × Chaos4`**:
`∫ x, √(a(x)² + b(x)²) ∂γ_d ≤ (√π / 2) · √(gaussE d (a ^ 2 + b ^ 2))`. -/
theorem chaos4_pair_l1_le_sqrt_pi_div_two {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      ≤ (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have hnn : 0 ≤ gaussE d (a ^ 2 + b ^ 2) := by
    rw [map_add]; exact add_nonneg (gaussE_sq_nonneg a) (gaussE_sq_nonneg b)
  rcases hnn.eq_or_lt with h0 | hpos
  · have hzero : ∫ x, (eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d) = 0 := by
      rw [gaussE_apply] at h0
      simpa only [map_add, map_pow] using h0.symm
    have hae := (integral_eq_zero_iff_of_nonneg
      (fun x ↦ add_nonneg (sq_nonneg (eval x a)) (sq_nonneg (eval x b)))
      (integrable_eval (a ^ 2 + b ^ 2) |>.congr
        (Eventually.of_forall fun x ↦ by simp))).1 hzero
    have hlhs0 : ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d) = 0 := by
      refine integral_eq_zero_of_ae (hae.mono fun x hx ↦ ?_)
      dsimp only [Pi.zero_apply] at hx ⊢
      rw [hx, Real.sqrt_zero]
    rw [hlhs0, ← h0, Real.sqrt_zero, mul_zero]
  · exact (chaos4_pair_l1_lt_sqrt_pi_div_two ha hb hpos).le

/-- Unconditional global complex-pair bound on `Chaos4`:
`∫ x, √(a(x)² + b(x)²) ∂γ_d < (829 π / (2000 √2)) √(gaussE d (a ^ 2 + b ^ 2))` when `> 0`. -/
theorem chaos4_pair_l1_lt_global {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2)) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (829 * Real.pi / (2000 * √2)) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have h := chaos4_pair_l1_lt (K := 829 / 1000) (by norm_num)
    (fun θ hθ ↦ chaos4_l1_lt_829_div_1000
      ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ) hpos
  exact h.trans_eq (by ring)

theorem chaos4_pair_l1_le_global {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      ≤ (829 * Real.pi / (2000 * √2)) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have hnn : 0 ≤ gaussE d (a ^ 2 + b ^ 2) := by
    rw [map_add]; exact add_nonneg (gaussE_sq_nonneg a) (gaussE_sq_nonneg b)
  rcases hnn.eq_or_lt with h0 | hpos
  · have hzero : ∫ x, (eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d) = 0 := by
      rw [gaussE_apply] at h0
      simpa only [map_add, map_pow] using h0.symm
    have hae := (integral_eq_zero_iff_of_nonneg
      (fun x ↦ add_nonneg (sq_nonneg (eval x a)) (sq_nonneg (eval x b)))
      (integrable_eval (a ^ 2 + b ^ 2) |>.congr
        (Eventually.of_forall fun x ↦ by simp))).1 hzero
    have hlhs0 : ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d) = 0 := by
      refine integral_eq_zero_of_ae (hae.mono fun x hx ↦ ?_)
      dsimp only [Pi.zero_apply] at hx ⊢
      rw [hx, Real.sqrt_zero]
    rw [hlhs0, ← h0, Real.sqrt_zero, mul_zero]
  · exact (chaos4_pair_l1_lt_global ha hb hpos).le

lemma const_829_pi_div_2000_sqrt2_lt :
    (829 * Real.pi) / (2000 * √2) < 461 / 500 := by
  have hpi_lt : Real.pi < 31416 / 10000 := by
    have h := Real.pi_lt_d4
    norm_num at h ⊢
    exact h
  have hs2_pos : (0 : ℝ) < 2000 * √2 := by positivity
  rw [div_lt_iff₀ hs2_pos]
  have h1 : 829 * Real.pi < 829 * (31416 / 10000 : ℝ) :=
    mul_lt_mul_of_pos_left hpi_lt (by norm_num)
  have h2 : (829 * (31416 / 10000 : ℝ)) ^ 2 < ((461 / 500 : ℝ) * (2000 * √2)) ^ 2 := by
    simp only [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have hrhs_nn : (0 : ℝ) ≤ (461 / 500 : ℝ) * (2000 * √2) := by positivity
  have hlt2 : 829 * (31416 / 10000 : ℝ) < (461 / 500 : ℝ) * (2000 * √2) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 829 * (31416 / 10000)),
      ← Real.sqrt_sq hrhs_nn]
    exact Real.sqrt_lt_sqrt (by norm_num) h2
  linarith

lemma const_pi_sqrt17_div_10_sqrt2_lt :
    (Real.pi * √17) / (10 * √2) < 916 / 1000 := by
  have hpi_lt : Real.pi < 31416 / 10000 := by
    have h := Real.pi_lt_d4
    norm_num at h ⊢
    exact h
  have hs2_pos : (0 : ℝ) < 10 * √2 := by positivity
  rw [div_lt_iff₀ hs2_pos]
  have h1 : Real.pi * √17 < (31416 / 10000 : ℝ) * √17 :=
    mul_lt_mul_of_pos_right hpi_lt (by positivity)
  have h2 : ((31416 / 10000 : ℝ) * √17) ^ 2 < ((916 / 1000 : ℝ) * (10 * √2)) ^ 2 := by
    simp only [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17),
      Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have h3 : (31416 / 10000 : ℝ) * √17 < (916 / 1000 : ℝ) * (10 * √2) := by
    rw [← Real.sqrt_sq (by positivity : (0 : ℝ) ≤ (31416 / 10000) * √17),
      ← Real.sqrt_sq (by positivity : (0 : ℝ) ≤ (916 / 1000) * (10 * √2))]
    exact Real.sqrt_lt_sqrt (by positivity) h2
  linarith

/-! ### Section 3: Rotation generator `rotD` and weight-2 circular moment identities -/

def rotD {ι : Type*} [Fintype ι] (J : ι → ι → ℝ) (P : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ i, ∑ j, C (J j i) * (X j * pderiv i P)

section rot_algebra

variable {ι : Type*} [Fintype ι] (J : ι → ι → ℝ)

lemma rotD_add (P Q : MvPolynomial ι ℝ) : rotD J (P + Q) = rotD J P + rotD J Q := by
  simp only [rotD, map_add, mul_add, Finset.sum_add_distrib]

lemma rotD_sub (P Q : MvPolynomial ι ℝ) : rotD J (P - Q) = rotD J P - rotD J Q := by
  simp only [rotD, map_sub, mul_sub, Finset.sum_sub_distrib]

lemma rotD_neg (P : MvPolynomial ι ℝ) : rotD J (-P) = -rotD J P := by
  simp only [rotD, map_neg, mul_neg, Finset.sum_neg_distrib]

lemma rotD_C (c : ℝ) : rotD J (C c : MvPolynomial ι ℝ) = 0 := by
  simp [rotD]

lemma rotD_C_mul (c : ℝ) (P : MvPolynomial ι ℝ) : rotD J (C c * P) = C c * rotD J P := by
  simp only [rotD, pderiv_C_mul, Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring

lemma rotD_mul (P Q : MvPolynomial ι ℝ) : rotD J (P * Q) = P * rotD J Q + Q * rotD J P := by
  simp only [rotD, pderiv_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring

lemma rotD_finset_sum {κ : Type*} (s : Finset κ) (P : κ → MvPolynomial ι ℝ) :
    rotD J (∑ k ∈ s, P k) = ∑ k ∈ s, rotD J (P k) := by
  simp only [rotD, map_sum, Finset.mul_sum]
  exact (Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm).trans Finset.sum_comm

theorem gE_rotD {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) {J : ι → ι → ℝ}
    (hJ : ∀ i j, J i j = -J j i) (P : MvPolynomial ι ℝ) : E (rotD J P) = 0 := by
  have e : E (rotD J P) = ∑ i, ∑ j, J j i * E (pderiv j (pderiv i P)) := by
    simp only [rotD, map_sum, C_mul_apply, hE.ibp]
  rw [e]
  have hc : ∀ i j, E (pderiv j (pderiv i P)) = E (pderiv i (pderiv j P)) := fun i j ↦ by
    rw [pderiv_pderiv_comm]
  have h : (∑ i, ∑ j, J j i * E (pderiv j (pderiv i P)))
      = -(∑ i, ∑ j, J j i * E (pderiv j (pderiv i P))) := by
    conv_lhs => rw [Finset.sum_comm]
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [hJ i j, hc i j]
    ring
  linarith

end rot_algebra

/-- `q = a + i b` has rotational weight `2` under antisymmetric `J`: `D_J a = -2 b`, `D_J b = 2 a`
(holding for every `(3, 1)`-chaos polynomial on `ℂⁿ`, since `3 - 1 = 2`). -/
structure CircularWeight2 {ι : Type*} [Fintype ι] (J : ι → ι → ℝ)
    (a b : MvPolynomial ι ℝ) : Prop where
  anti : ∀ i j, J i j = -J j i
  da : rotD J a = -(2 * b)
  db : rotD J b = 2 * a

section circular_weight2_moments

variable {ι : Type*} [Fintype ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
  {J : ι → ι → ℝ} {a b : MvPolynomial ι ℝ} (hc : CircularWeight2 J a b)
include hE hc

lemma CircularWeight2.gE_mul : E (a * b) = 0 := by
  have h := gE_rotD hE hc.anti (a * a)
  rw [rotD_mul, hc.da, show a * -(2 * b) + a * -(2 * b) = -(4 * (a * b)) by ring,
    map_neg, ofNat_mul_apply] at h
  linarith

lemma CircularWeight2.gE_sq_eq : E (a ^ 2) = E (b ^ 2) := by
  have h := gE_rotD hE hc.anti (a * b)
  rw [rotD_mul, hc.da, hc.db, show a * (2 * a) + b * -(2 * b) = 2 * a ^ 2 - 2 * b ^ 2 by ring,
    map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith

lemma CircularWeight2.gE_a3_b : E (a ^ 3 * b) = 0 := by
  have h := gE_rotD hE hc.anti (a ^ 2 * a ^ 2)
  rw [rotD_mul, sq, rotD_mul, hc.da,
    show (a * a) * (a * -(2 * b) + a * -(2 * b)) + (a * a) * (a * -(2 * b) + a * -(2 * b))
      = -(8 * (a ^ 3 * b)) by ring, map_neg, ofNat_mul_apply] at h
  linarith

lemma CircularWeight2.gE_a_b3 : E (a * b ^ 3) = 0 := by
  have h := gE_rotD hE hc.anti (b ^ 2 * b ^ 2)
  rw [rotD_mul, sq, rotD_mul, hc.db,
    show (b * b) * (b * (2 * a) + b * (2 * a)) + (b * b) * (b * (2 * a) + b * (2 * a))
      = 8 * (a * b ^ 3) by ring, ofNat_mul_apply] at h
  linarith

lemma CircularWeight2.gE_a4_eq_three_a2b2 : E (a ^ 4) = 3 * E (a ^ 2 * b ^ 2) := by
  have h := gE_rotD hE hc.anti ((a * a * a) * b)
  rw [rotD_mul, rotD_mul, rotD_mul, hc.da, hc.db,
    show a * a * a * (2 * a) + b * (a * a * -(2 * b) + a * (a * -(2 * b) + a * -(2 * b)))
      = 2 * a ^ 4 - 6 * (a ^ 2 * b ^ 2) by ring,
    map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith

lemma CircularWeight2.gE_b4_eq_three_a2b2 : E (b ^ 4) = 3 * E (a ^ 2 * b ^ 2) := by
  have h := gE_rotD hE hc.anti (a * (b * b * b))
  rw [rotD_mul, rotD_mul, rotD_mul, hc.da, hc.db,
    show a * (b * b * (2 * a) + b * (b * (2 * a) + b * (2 * a))) + b * b * b * -(2 * b)
      = 6 * (a ^ 2 * b ^ 2) - 2 * b ^ 4 by ring,
    map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith

/-- For a weight-2 circular pair `(a, b)`, every slice `F_θ = cos θ · a - sin θ · b` has
`E[F_θ²] = (1 / 2) E[a² + b²]` and `E[F_θ⁴] = (3 / 8) E[(a² + b²)²]`. -/
theorem CircularWeight2.slice_moments (θ : ℝ) :
    let Fθ := C (Real.cos θ) * a - C (Real.sin θ) * b
    E (Fθ ^ 2) = (1 / 2 : ℝ) * E (a ^ 2 + b ^ 2) ∧
      E (Fθ ^ 4) = (3 / 8 : ℝ) * E ((a ^ 2 + b ^ 2) ^ 2) := by
  set Fθ := C (Real.cos θ) * a - C (Real.sin θ) * b
  have hab := hc.gE_mul hE
  have ha2b2 := hc.gE_sq_eq hE
  have ha3b := hc.gE_a3_b hE
  have hab3 := hc.gE_a_b3 hE
  have ha4 := hc.gE_a4_eq_three_a2b2 hE
  have hb4 := hc.gE_b4_eq_three_a2b2 hE
  have hcs := Real.cos_sq_add_sin_sq θ
  have h2 : E (Fθ ^ 2) = (1 / 2 : ℝ) * E (a ^ 2 + b ^ 2) := by
    have hp : Fθ ^ 2 = C (Real.cos θ ^ 2) * a ^ 2
        - C (2 * Real.cos θ * Real.sin θ) * (a * b)
        + C (Real.sin θ ^ 2) * b ^ 2 := by
      dsimp only [Fθ]; simp only [map_mul, map_pow, map_ofNat]; ring
    rw [hp, map_add, map_sub, C_mul_apply, C_mul_apply, C_mul_apply, map_add, hab, ha2b2]
    linear_combination E (b ^ 2) * hcs
  have hrad2 : E ((a ^ 2 + b ^ 2) ^ 2) = 8 * E (a ^ 2 * b ^ 2) := by
    have hp : (a ^ 2 + b ^ 2) ^ 2 = a ^ 4 + 2 * (a ^ 2 * b ^ 2) + b ^ 4 := by ring
    rw [hp, map_add, map_add, ofNat_mul_apply, ha4, hb4]
    ring
  have h4 : E (Fθ ^ 4) = (3 / 8 : ℝ) * E ((a ^ 2 + b ^ 2) ^ 2) := by
    have hp : Fθ ^ 4 = C (Real.cos θ ^ 4) * a ^ 4
        - C (4 * Real.cos θ ^ 3 * Real.sin θ) * (a ^ 3 * b)
        + C (6 * Real.cos θ ^ 2 * Real.sin θ ^ 2) * (a ^ 2 * b ^ 2)
        - C (4 * Real.cos θ * Real.sin θ ^ 3) * (a * b ^ 3)
        + C (Real.sin θ ^ 4) * b ^ 4 := by
      dsimp only [Fθ]; simp only [map_mul, map_pow, map_ofNat]; ring
    rw [hp, map_add, map_sub, map_add, map_sub,
      C_mul_apply, C_mul_apply, C_mul_apply, C_mul_apply, C_mul_apply,
      ha3b, hab3, ha4, hb4, hrad2]
    have hcs2 : (Real.cos θ ^ 2 + Real.sin θ ^ 2) ^ 2 = 1 := by rw [hcs]; norm_num
    linear_combination 3 * E (a ^ 2 * b ^ 2) * hcs2
  exact ⟨h2, h4⟩

end circular_weight2_moments

theorem circularWeight2_l1_lt_sqrt17 {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos4 a) (hb : Chaos4 b)
    (hc : CircularWeight2 J a b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2))
    (hchi : gaussE d ((a ^ 2 + b ^ 2) ^ 2) - 2 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
        ≤ 30 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
      ∨ (292 / 3 : ℝ) * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
        ≤ gaussE d ((a ^ 2 + b ^ 2) ^ 2) - 2 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (Real.pi * √17 / (10 * √2)) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have hE := gaussE_isGaussianExpectation d
  have h := chaos4_pair_l1_lt (K := √17 / 5) (by positivity)
    (fun θ hθ ↦ by
      obtain ⟨hm2, hm4⟩ := hc.slice_moments hE θ
      refine chaos4_l1_lt_sqrt17_div_5
        ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ ?_
      rw [hm2, hm4]
      rcases hchi with hle | hge
      · left; linarith
      · right; linarith) hpos
  exact h.trans_eq (by ring)

theorem circularWeight2_l1_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos4 a) (hb : Chaos4 b)
    (hc : CircularWeight2 J a b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2))
    (hchi : 220 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
        ≤ gaussE d ((a ^ 2 + b ^ 2) ^ 2) - 2 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have hE := gaussE_isGaussianExpectation d
  have h := chaos4_pair_l1_lt (K := √(2 / Real.pi)) (by positivity)
    (fun θ hθ ↦ by
      obtain ⟨hm2, hm4⟩ := hc.slice_moments hE θ
      refine chaos4_l1_lt_sqrt_two_div_pi
        ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ ?_
      rw [hm2, hm4]; linarith) hpos
  refine h.trans_eq ?_
  have hpi0 : 0 < Real.pi := Real.pi_pos
  have hsp_ne : √Real.pi ≠ 0 := (Real.sqrt_pos.2 hpi0).ne'
  have hs2_ne : (√2 : ℝ) ≠ 0 := (Real.sqrt_pos.2 (by norm_num)).ne'
  have hpi_sq : Real.pi = √Real.pi * √Real.pi := (Real.mul_self_sqrt hpi0.le).symm
  rw [Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 2)]
  calc (Real.pi / (2 * √2)) * (√2 / √Real.pi) * √(gaussE d (a ^ 2 + b ^ 2))
      = ((√Real.pi * √Real.pi) / (2 * √2)) * (√2 / √Real.pi)
          * √(gaussE d (a ^ 2 + b ^ 2)) := by nth_rw 1 [hpi_sq]
    _ = (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) := by
        field_simp [hsp_ne, hs2_ne]

/-! ### Section 4: Complex polynomial pair algebra `CPoly` for Wick quartics -/

abbrev CPoly (ι : Type*) := MvPolynomial ι ℝ × MvPolynomial ι ℝ

section cpoly_ops

variable {ι : Type*}

def cZero : CPoly ι := (0, 0)
def cAdd (Z W : CPoly ι) : CPoly ι := (Z.1 + W.1, Z.2 + W.2)
def cSub (Z W : CPoly ι) : CPoly ι := (Z.1 - W.1, Z.2 - W.2)
def cScale (r : ℝ) (Z : CPoly ι) : CPoly ι := (C r * Z.1, C r * Z.2)
def cMulC (w : ℂ) (Z : CPoly ι) : CPoly ι :=
  (C w.re * Z.1 - C w.im * Z.2, C w.re * Z.2 + C w.im * Z.1)
def cMul (Z W : CPoly ι) : CPoly ι := (Z.1 * W.1 - Z.2 * W.2, Z.1 * W.2 + Z.2 * W.1)
def cConst (r : ℝ) : CPoly ι := (C r, 0)

def evalCPoly (x : ι → ℝ) (Z : CPoly ι) : ℂ := ⟨eval x Z.1, eval x Z.2⟩

lemma evalCPoly_add (x : ι → ℝ) (Z W : CPoly ι) :
    evalCPoly x (cAdd Z W) = evalCPoly x Z + evalCPoly x W := by
  apply Complex.ext <;> simp [evalCPoly, cAdd]

lemma evalCPoly_sub (x : ι → ℝ) (Z W : CPoly ι) :
    evalCPoly x (cSub Z W) = evalCPoly x Z - evalCPoly x W := by
  apply Complex.ext <;> simp [evalCPoly, cSub]

lemma evalCPoly_scale (x : ι → ℝ) (r : ℝ) (Z : CPoly ι) :
    evalCPoly x (cScale r Z) = (r : ℂ) * evalCPoly x Z := by
  apply Complex.ext <;> simp [evalCPoly, cScale]

lemma evalCPoly_mulC (x : ι → ℝ) (w : ℂ) (Z : CPoly ι) :
    evalCPoly x (cMulC w Z) = w * evalCPoly x Z := by
  apply Complex.ext <;> simp [evalCPoly, cMulC]

lemma evalCPoly_mul (x : ι → ℝ) (Z W : CPoly ι) :
    evalCPoly x (cMul Z W) = evalCPoly x Z * evalCPoly x W := by
  apply Complex.ext <;> simp [evalCPoly, cMul]

lemma evalCPoly_const (x : ι → ℝ) (r : ℝ) :
    evalCPoly x (cConst r) = (r : ℂ) := by
  apply Complex.ext <;> simp [evalCPoly, cConst]

variable [Fintype ι]

def ouLC (Z : CPoly ι) : CPoly ι := (ouL Z.1, ouL Z.2)

def gamC (Z W : CPoly ι) : CPoly ι :=
  (gam Z.1 W.1 - gam Z.2 W.2, gam Z.1 W.2 + gam Z.2 W.1)

lemma ouLC_add (Z W : CPoly ι) : ouLC (cAdd Z W) = cAdd (ouLC Z) (ouLC W) := by
  apply Prod.ext <;> simp [ouLC, cAdd]

lemma ouLC_sub (Z W : CPoly ι) : ouLC (cSub Z W) = cSub (ouLC Z) (ouLC W) := by
  apply Prod.ext <;> simp [ouLC, cSub]

lemma ouLC_scale (r : ℝ) (Z : CPoly ι) : ouLC (cScale r Z) = cScale r (ouLC Z) := by
  apply Prod.ext <;> simp [ouLC, cScale, ouL_C_mul]

lemma ouLC_const (r : ℝ) : ouLC (cConst r : CPoly ι) = cZero := by
  apply Prod.ext <;> simp [ouLC, cConst, cZero, ouL_C]

lemma ouLC_mul (Z W : CPoly ι) :
    ouLC (cMul Z W) = cAdd (cAdd (cMul Z (ouLC W)) (cMul (ouLC Z) W)) (cScale 2 (gamC Z W)) := by
  apply Prod.ext <;> dsimp only [ouLC, cMul, cAdd, cScale, gamC] <;>
    simp only [map_sub, map_add, ouL_mul, map_ofNat] <;> ring

lemma gamC_mul_left (U V W : CPoly ι) :
    gamC (cMul U V) W = cAdd (cMul U (gamC V W)) (cMul V (gamC U W)) := by
  apply Prod.ext <;> dsimp only [gamC, cMul, cAdd] <;>
    simp only [gam_sub_left, gam_add_left, gam_mul_left] <;> ring

lemma gamC_comm (Z W : CPoly ι) : gamC Z W = gamC W Z := by
  apply Prod.ext <;> dsimp only [gamC]
  · rw [gam_comm Z.1, gam_comm Z.2]
  · rw [gam_comm Z.1, gam_comm Z.2, add_comm]

lemma gamC_mul_right (Z U V : CPoly ι) :
    gamC Z (cMul U V) = cAdd (cMul U (gamC Z V)) (cMul V (gamC Z U)) := by
  rw [gamC_comm, gamC_mul_left, gamC_comm V, gamC_comm U]

def rotDC (J : ι → ι → ℝ) (Z : CPoly ι) : CPoly ι := (rotD J Z.1, rotD J Z.2)

lemma rotDC_sub (J : ι → ι → ℝ) (Z W : CPoly ι) :
    rotDC J (cSub Z W) = cSub (rotDC J Z) (rotDC J W) := by
  apply Prod.ext <;> simp [rotDC, cSub, rotD_sub]

lemma rotDC_scale (J : ι → ι → ℝ) (r : ℝ) (Z : CPoly ι) :
    rotDC J (cScale r Z) = cScale r (rotDC J Z) := by
  apply Prod.ext <;> simp [rotDC, cScale, rotD_C_mul]

lemma rotDC_mul (J : ι → ι → ℝ) (Z W : CPoly ι) :
    rotDC J (cMul Z W) = cAdd (cMul Z (rotDC J W)) (cMul (rotDC J Z) W) := by
  apply Prod.ext <;> dsimp only [rotDC, cMul, cAdd] <;>
    simp only [rotD_sub, rotD_add, rotD_mul] <;> ring

end cpoly_ops

section complex_coords

variable (n : ℕ)

private lemma castAdd_ne_natAdd (i l : Fin n) : Fin.castAdd n i ≠ Fin.natAdd n l := by
  intro h
  have := congrArg Fin.val h
  simp only [Fin.val_castAdd, Fin.val_natAdd] at this
  omega

private lemma natAdd_ne_castAdd (l m : Fin n) : Fin.natAdd n l ≠ Fin.castAdd n m :=
  (castAdd_ne_natAdd n m l).symm

private lemma castAdd_inj_iff {i l : Fin n} : Fin.castAdd n i = Fin.castAdd n l ↔ i = l :=
  ⟨fun h ↦ Fin.ext (by simpa using congrArg Fin.val h), fun h ↦ h ▸ rfl⟩

private lemma natAdd_inj_iff {i l : Fin n} : Fin.natAdd n i = Fin.natAdd n l ↔ i = l :=
  ⟨fun h ↦ Fin.ext (by have := congrArg Fin.val h; simp only [Fin.val_natAdd] at this; omega),
    fun h ↦ h ▸ rfl⟩

private lemma pderiv_X' {ι : Type*} [DecidableEq ι] (i j : ι) :
    pderiv i (X j : MvPolynomial ι ℝ) = C (if j = i then 1 else 0) := by
  rw [pderiv_X, Pi.single_apply]; split_ifs <;> simp

private lemma gam_X {ι : Type*} [Fintype ι] [DecidableEq ι] (i j : ι) :
    gam (X i : MvPolynomial ι ℝ) (X j) = C (if i = j then 1 else 0) := by
  simp only [gam, pderiv_X']
  split_ifs with h
  · subst h; simp
  · rw [map_zero]; apply Finset.sum_eq_zero; intro k _
    split_ifs with h1 h2 <;> simp_all

private lemma ouL_X {ι : Type*} [Fintype ι] [DecidableEq ι] (i : ι) :
    ouL (X i : MvPolynomial ι ℝ) = -X i := by
  simp only [ouL_apply, pderiv_X', pderiv_C, zero_sub, Finset.sum_neg_distrib]
  rw [Finset.sum_eq_single i]
  · simp
  · intro j _ hj; simp [Ne.symm hj]
  · simp

abbrev xP (l : Fin n) : MvPolynomial (Fin (n + n)) ℝ := X (Fin.castAdd n l)
abbrev yP (l : Fin n) : MvPolynomial (Fin (n + n)) ℝ := X (Fin.natAdd n l)

/-- Unnormalized holomorphic coordinate `x_l + i y_l` (`= √2 · z_l`). -/
def zTwo (l : Fin n) : CPoly (Fin (n + n)) := (xP n l, yP n l)

/-- Unnormalized antiholomorphic coordinate `x_l - i y_l` (`= √2 · conj(z_l)`). -/
def zbarTwo (l : Fin n) : CPoly (Fin (n + n)) := (xP n l, -yP n l)

lemma ouLC_zTwo (l : Fin n) : ouLC (zTwo n l) = cScale (-1) (zTwo n l) := by
  apply Prod.ext <;> dsimp only [ouLC, zTwo, cScale, xP, yP] <;>
    simp only [ouL_X, map_neg, map_one] <;> ring

lemma ouLC_zbarTwo (l : Fin n) : ouLC (zbarTwo n l) = cScale (-1) (zbarTwo n l) := by
  apply Prod.ext <;> dsimp only [ouLC, zbarTwo, cScale, xP, yP] <;>
    simp only [map_neg, ouL_X, map_one] <;> ring

lemma gamC_zTwo_zTwo (a b : Fin n) : gamC (zTwo n a) (zTwo n b) = cZero := by
  apply Prod.ext
  · dsimp only [gamC, zTwo, cZero, xP, yP]
    rw [gam_X, gam_X]
    simp only [castAdd_inj_iff, natAdd_inj_iff, sub_self]
  · dsimp only [gamC, zTwo, cZero, xP, yP]
    rw [gam_X, gam_X]
    simp only [castAdd_ne_natAdd n, natAdd_ne_castAdd n, ite_false, map_zero, add_zero]

lemma gamC_zbarTwo_zbarTwo (a b : Fin n) : gamC (zbarTwo n a) (zbarTwo n b) = cZero := by
  apply Prod.ext
  · dsimp only [gamC, zbarTwo, cZero, xP, yP]
    have hneg : gam (-X (Fin.natAdd n a) : MvPolynomial (Fin (n + n)) ℝ) (-X (Fin.natAdd n b))
        = gam (X (Fin.natAdd n a)) (X (Fin.natAdd n b)) := by
      simp [gam]
    rw [hneg, gam_X, gam_X]
    simp only [castAdd_inj_iff, natAdd_inj_iff, sub_self]
  · dsimp only [gamC, zbarTwo, cZero, xP, yP]
    have h1 : gam (X (Fin.castAdd n a) : MvPolynomial (Fin (n + n)) ℝ) (-X (Fin.natAdd n b))
        = -gam (X (Fin.castAdd n a)) (X (Fin.natAdd n b)) := by
      simp [gam, ← Finset.sum_neg_distrib]
    have h2 : gam (-X (Fin.natAdd n a) : MvPolynomial (Fin (n + n)) ℝ) (X (Fin.castAdd n b))
        = -gam (X (Fin.natAdd n a)) (X (Fin.castAdd n b)) := by
      simp [gam, ← Finset.sum_neg_distrib]
    rw [h1, h2, gam_X, gam_X]
    simp only [castAdd_ne_natAdd n, natAdd_ne_castAdd n, ite_false, map_zero, neg_zero, add_zero]

lemma gamC_zTwo_zbarTwo (a k : Fin n) :
    gamC (zTwo n a) (zbarTwo n k) = cConst (if a = k then 2 else 0) := by
  apply Prod.ext
  · dsimp only [gamC, zTwo, zbarTwo, cConst, xP, yP]
    have hneg : gam (X (Fin.natAdd n a) : MvPolynomial (Fin (n + n)) ℝ) (-X (Fin.natAdd n k))
        = -gam (X (Fin.natAdd n a)) (X (Fin.natAdd n k)) := by
      simp [gam, ← Finset.sum_neg_distrib]
    rw [hneg, gam_X, gam_X]
    simp only [castAdd_inj_iff, natAdd_inj_iff]
    by_cases h : a = k
    · simp only [h, ite_true, sub_neg_eq_add, ← map_add]
      norm_num
    · simp only [h, ite_false, map_zero, neg_zero, sub_zero]
  · dsimp only [gamC, zTwo, zbarTwo, cConst, xP, yP]
    have hneg : gam (X (Fin.castAdd n a) : MvPolynomial (Fin (n + n)) ℝ) (-X (Fin.natAdd n k))
        = -gam (X (Fin.castAdd n a)) (X (Fin.natAdd n k)) := by
      simp [gam, ← Finset.sum_neg_distrib]
    rw [hneg, gam_X, gam_X]
    simp only [castAdd_ne_natAdd n, natAdd_ne_castAdd n, ite_false, map_zero, neg_zero, add_zero]

/-- Unnormalized `(3, 1)`-Wick basis element `4 · W_{3,1}(a, b, q; k)`. -/
def w31Term (a b q k : Fin n) : CPoly (Fin (n + n)) :=
  cSub
    (cSub
      (cSub (cMul (cMul (cMul (zTwo n a) (zTwo n b)) (zTwo n q)) (zbarTwo n k))
        (cScale (if a = k then 2 else 0) (cMul (zTwo n b) (zTwo n q))))
      (cScale (if b = k then 2 else 0) (cMul (zTwo n a) (zTwo n q))))
    (cScale (if q = k then 2 else 0) (cMul (zTwo n a) (zTwo n b)))

/-- Unnormalized `(2, 2)`-Wick basis element `4 · W_{2,2}(a, b; j, k)`. -/
def w22Term (a b j k : Fin n) : CPoly (Fin (n + n)) :=
  cAdd
    (cAdd
      (cSub
        (cSub
          (cSub
            (cSub (cMul (cMul (zTwo n a) (zTwo n b)) (cMul (zbarTwo n j) (zbarTwo n k)))
              (cScale (if a = j then 2 else 0) (cMul (zTwo n b) (zbarTwo n k))))
            (cScale (if a = k then 2 else 0) (cMul (zTwo n b) (zbarTwo n j))))
          (cScale (if b = j then 2 else 0) (cMul (zTwo n a) (zbarTwo n k))))
        (cScale (if b = k then 2 else 0) (cMul (zTwo n a) (zbarTwo n j))))
      (cConst (if a = j ∧ b = k then 4 else 0)))
    (cConst (if a = k ∧ b = j then 4 else 0))

private lemma ouLC_zz (a b : Fin n) :
    ouLC (cMul (zTwo n a) (zTwo n b)) = cScale (-2) (cMul (zTwo n a) (zTwo n b)) := by
  rw [ouLC_mul, ouLC_zTwo, ouLC_zTwo, gamC_zTwo_zTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cZero] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

private lemma ouLC_zbar_zbar (j k : Fin n) :
    ouLC (cMul (zbarTwo n j) (zbarTwo n k)) = cScale (-2) (cMul (zbarTwo n j) (zbarTwo n k)) := by
  rw [ouLC_mul, ouLC_zbarTwo, ouLC_zbarTwo, gamC_zbarTwo_zbarTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cZero] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

private lemma ouLC_zzz (a b q : Fin n) :
    ouLC (cMul (cMul (zTwo n a) (zTwo n b)) (zTwo n q))
      = cScale (-3) (cMul (cMul (zTwo n a) (zTwo n b)) (zTwo n q)) := by
  rw [ouLC_mul, ouLC_zz, ouLC_zTwo, gamC_mul_left, gamC_zTwo_zTwo, gamC_zTwo_zTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cZero] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

private lemma ouLC_z_zbar (b k : Fin n) :
    ouLC (cMul (zTwo n b) (zbarTwo n k))
      = cAdd (cScale (-2) (cMul (zTwo n b) (zbarTwo n k)))
          (cConst (2 * (if b = k then 2 else 0))) := by
  rw [ouLC_mul, ouLC_zTwo, ouLC_zbarTwo, gamC_zTwo_zbarTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cConst] <;>
    simp only [map_neg, map_one, map_mul, map_ofNat] <;> ring

lemma ouLC_w31Term (a b q k : Fin n) :
    ouLC (w31Term n a b q k) = cScale (-4) (w31Term n a b q k) := by
  unfold w31Term
  rw [ouLC_sub, ouLC_sub, ouLC_sub,
    ouLC_scale, ouLC_scale, ouLC_scale, ouLC_zz, ouLC_zz, ouLC_zz,
    ouLC_mul, ouLC_zzz, ouLC_zbarTwo,
    gamC_mul_left, gamC_mul_left, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo]
  apply Prod.ext <;> dsimp only [cSub, cAdd, cMul, cScale, cConst] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

lemma ouLC_w22Term (a b j k : Fin n) :
    ouLC (w22Term n a b j k) = cScale (-4) (w22Term n a b j k) := by
  unfold w22Term
  rw [ouLC_add, ouLC_add, ouLC_const, ouLC_const,
    ouLC_sub, ouLC_sub, ouLC_sub, ouLC_sub,
    ouLC_scale, ouLC_scale, ouLC_scale, ouLC_scale,
    ouLC_z_zbar, ouLC_z_zbar, ouLC_z_zbar, ouLC_z_zbar,
    ouLC_mul, ouLC_zz, ouLC_zbar_zbar,
    gamC_mul_left, gamC_mul_right, gamC_mul_right,
    gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo]
  have hd1 : (if a = j ∧ b = k then (4 : ℝ) else 0)
      = (if a = j then 2 else 0) * (if b = k then 2 else 0) := by
    by_cases h1 : a = j <;> by_cases h2 : b = k <;> simp [h1, h2]
    norm_num
  have hd2 : (if a = k ∧ b = j then (4 : ℝ) else 0)
      = (if a = k then 2 else 0) * (if b = j then 2 else 0) := by
    by_cases h1 : a = k <;> by_cases h2 : b = j <;> simp [h1, h2]
    norm_num
  rw [hd1, hd2]
  apply Prod.ext <;> dsimp only [cAdd, cSub, cMul, cScale, cConst, cZero] <;>
    simp only [map_neg, map_mul, map_ofNat] <;> ring

/-- Total-degree helper: any `w31Term` or `w22Term` component has `totalDegree ≤ 4`. -/
private lemma totalDegree_zTwo (l : Fin n) :
    (zTwo n l).1.totalDegree ≤ 1 ∧ (zTwo n l).2.totalDegree ≤ 1 := by
  dsimp only [zTwo, xP, yP]
  exact ⟨by rw [X]; exact (totalDegree_monomial_le _ _).trans (by simp),
         by rw [X]; exact (totalDegree_monomial_le _ _).trans (by simp)⟩

private lemma totalDegree_zbarTwo (l : Fin n) :
    (zbarTwo n l).1.totalDegree ≤ 1 ∧ (zbarTwo n l).2.totalDegree ≤ 1 := by
  dsimp only [zbarTwo, xP, yP]
  refine ⟨by rw [X]; exact (totalDegree_monomial_le _ _).trans (by simp), ?_⟩
  rw [totalDegree_neg, X]
  exact (totalDegree_monomial_le _ _).trans (by simp)

omit n in
private lemma totalDegree_cMul {ι : Type*} {Z W : CPoly ι} {d1 d2 : ℕ}
    (hZ : Z.1.totalDegree ≤ d1 ∧ Z.2.totalDegree ≤ d1)
    (hW : W.1.totalDegree ≤ d2 ∧ W.2.totalDegree ≤ d2) :
    (cMul Z W).1.totalDegree ≤ d1 + d2 ∧ (cMul Z W).2.totalDegree ≤ d1 + d2 := by
  dsimp only [cMul]
  refine ⟨(totalDegree_sub _ _).trans (max_le
      ((totalDegree_mul _ _).trans (Nat.add_le_add hZ.1 hW.1))
      ((totalDegree_mul _ _).trans (Nat.add_le_add hZ.2 hW.2))),
    (totalDegree_add _ _).trans (max_le
      ((totalDegree_mul _ _).trans (Nat.add_le_add hZ.1 hW.2))
      ((totalDegree_mul _ _).trans (Nat.add_le_add hZ.2 hW.1)))⟩

omit n in
private lemma totalDegree_cScale {ι : Type*} (r : ℝ) {Z : CPoly ι} {d0 : ℕ}
    (hZ : Z.1.totalDegree ≤ d0 ∧ Z.2.totalDegree ≤ d0) :
    (cScale r Z).1.totalDegree ≤ d0 ∧ (cScale r Z).2.totalDegree ≤ d0 := by
  dsimp only [cScale]
  refine ⟨(totalDegree_mul _ _).trans (by rw [totalDegree_C, zero_add]; exact hZ.1),
          (totalDegree_mul _ _).trans (by rw [totalDegree_C, zero_add]; exact hZ.2)⟩

omit n in
private lemma totalDegree_cSub {ι : Type*} {Z W : CPoly ι} {d0 : ℕ}
    (hZ : Z.1.totalDegree ≤ d0 ∧ Z.2.totalDegree ≤ d0)
    (hW : W.1.totalDegree ≤ d0 ∧ W.2.totalDegree ≤ d0) :
    (cSub Z W).1.totalDegree ≤ d0 ∧ (cSub Z W).2.totalDegree ≤ d0 :=
  ⟨(totalDegree_sub _ _).trans (max_le hZ.1 hW.1),
   (totalDegree_sub _ _).trans (max_le hZ.2 hW.2)⟩

omit n in
private lemma totalDegree_cAdd {ι : Type*} {Z W : CPoly ι} {d0 : ℕ}
    (hZ : Z.1.totalDegree ≤ d0 ∧ Z.2.totalDegree ≤ d0)
    (hW : W.1.totalDegree ≤ d0 ∧ W.2.totalDegree ≤ d0) :
    (cAdd Z W).1.totalDegree ≤ d0 ∧ (cAdd Z W).2.totalDegree ≤ d0 :=
  ⟨(totalDegree_add _ _).trans (max_le hZ.1 hW.1),
   (totalDegree_add _ _).trans (max_le hZ.2 hW.2)⟩

lemma totalDegree_w31Term (a b q k : Fin n) :
    (w31Term n a b q k).1.totalDegree ≤ 4 ∧ (w31Term n a b q k).2.totalDegree ≤ 4 := by
  unfold w31Term
  have h4 := totalDegree_cMul
    (totalDegree_cMul (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n b))
      (totalDegree_zTwo n q)) (totalDegree_zbarTwo n k)
  have h2a := totalDegree_cScale (if a = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n b) (totalDegree_zTwo n q))
  have h2b := totalDegree_cScale (if b = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n q))
  have h2q := totalDegree_cScale (if q = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n b))
  exact totalDegree_cSub (totalDegree_cSub (totalDegree_cSub h4
    ⟨h2a.1.trans (by decide), h2a.2.trans (by decide)⟩)
    ⟨h2b.1.trans (by decide), h2b.2.trans (by decide)⟩)
    ⟨h2q.1.trans (by decide), h2q.2.trans (by decide)⟩

lemma totalDegree_w22Term (a b j k : Fin n) :
    (w22Term n a b j k).1.totalDegree ≤ 4 ∧ (w22Term n a b j k).2.totalDegree ≤ 4 := by
  unfold w22Term
  have h4 := totalDegree_cMul
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n b))
    (totalDegree_cMul (totalDegree_zbarTwo n j) (totalDegree_zbarTwo n k))
  have h1 := totalDegree_cScale (if a = j then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n b) (totalDegree_zbarTwo n k))
  have h2 := totalDegree_cScale (if a = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n b) (totalDegree_zbarTwo n j))
  have h3 := totalDegree_cScale (if b = j then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zbarTwo n k))
  have h4' := totalDegree_cScale (if b = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zbarTwo n j))
  have hc : ∀ r : ℝ, (cConst r : CPoly (Fin (n + n))).1.totalDegree ≤ 4
      ∧ (cConst r : CPoly (Fin (n + n))).2.totalDegree ≤ 4 := fun r ↦ by
    dsimp only [cConst]; simp [totalDegree_C]
  exact totalDegree_cAdd (totalDegree_cAdd
    (totalDegree_cSub (totalDegree_cSub (totalDegree_cSub (totalDegree_cSub h4
      ⟨h1.1.trans (by decide), h1.2.trans (by decide)⟩)
      ⟨h2.1.trans (by decide), h2.2.trans (by decide)⟩)
      ⟨h3.1.trans (by decide), h3.2.trans (by decide)⟩)
      ⟨h4'.1.trans (by decide), h4'.2.trans (by decide)⟩) (hc _)) (hc _)

/-- Standard complex structure `Jstd n` on `ℝ^{2n}` (`D_J = ∑_l (x_l ∂_{y_l} - y_l ∂_{x_l})`). -/
def Jstd : Fin (n + n) → Fin (n + n) → ℝ :=
  Fin.append (fun l ↦ Fin.append (fun _ ↦ 0) (fun m ↦ if m = l then 1 else 0))
    (fun l ↦ Fin.append (fun m ↦ if m = l then -1 else 0) (fun _ ↦ 0))

private lemma fin_add_cases (i : Fin (n + n)) :
    (∃ l, i = Fin.castAdd n l) ∨ (∃ l, i = Fin.natAdd n l) := by
  by_cases h : (i : ℕ) < n
  · exact Or.inl ⟨⟨i, h⟩, Fin.ext (by simp)⟩
  · exact Or.inr ⟨⟨i - n, by omega⟩, Fin.ext (by simp only [Fin.val_natAdd]; omega)⟩

private lemma Jstd_LL (l m : Fin n) : Jstd n (Fin.castAdd n l) (Fin.castAdd n m) = 0 := by
  simp only [Jstd, Fin.append_left]

private lemma Jstd_LR (l m : Fin n) :
    Jstd n (Fin.castAdd n l) (Fin.natAdd n m) = if m = l then 1 else 0 := by
  simp only [Jstd, Fin.append_left, Fin.append_right]

private lemma Jstd_RL (l m : Fin n) :
    Jstd n (Fin.natAdd n l) (Fin.castAdd n m) = if m = l then -1 else 0 := by
  simp only [Jstd, Fin.append_left, Fin.append_right]

private lemma Jstd_RR (l m : Fin n) : Jstd n (Fin.natAdd n l) (Fin.natAdd n m) = 0 := by
  simp only [Jstd, Fin.append_right]

lemma Jstd_anti (i j : Fin (n + n)) : Jstd n i j = -Jstd n j i := by
  rcases fin_add_cases n i with ⟨l, rfl⟩ | ⟨l, rfl⟩ <;>
    rcases fin_add_cases n j with ⟨m, rfl⟩ | ⟨m, rfl⟩ <;>
    simp only [Jstd_LL, Jstd_LR, Jstd_RL, Jstd_RR, neg_zero]
  · rcases eq_or_ne l m with rfl | h
    · simp
    · simp [h, Ne.symm h]
  · rcases eq_or_ne l m with rfl | h
    · simp
    · simp [h, Ne.symm h]

private lemma rotD_Jstd (P : MvPolynomial (Fin (n + n)) ℝ) :
    rotD (Jstd n) P
      = ∑ l, (xP n l * pderiv (Fin.natAdd n l) P - yP n l * pderiv (Fin.castAdd n l) P) := by
  simp only [rotD, Fin.sum_univ_add, Jstd_LL, Jstd_LR, Jstd_RL, Jstd_RR, map_zero, zero_mul,
    Finset.sum_const_zero, zero_add, add_zero, apply_ite C, map_neg, map_one, ite_mul, neg_mul,
    one_mul, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

private lemma rotD_xP (m : Fin n) : rotD (Jstd n) (xP n m) = -yP n m := by
  rw [rotD_Jstd]
  simp only [xP, yP, pderiv_X, Pi.single_apply, castAdd_ne_natAdd n, ite_false, mul_zero,
    zero_sub, castAdd_inj_iff, Finset.sum_neg_distrib, mul_ite, mul_one, Finset.sum_ite_eq,
    Finset.mem_univ, ite_true]

private lemma rotD_yP (m : Fin n) : rotD (Jstd n) (yP n m) = xP n m := by
  rw [rotD_Jstd]
  simp only [xP, yP, pderiv_X, Pi.single_apply, natAdd_ne_castAdd n, natAdd_inj_iff, ite_false,
    mul_zero, sub_zero, mul_ite, mul_one, Finset.sum_ite_eq, Finset.mem_univ, ite_true]

lemma rotDC_zTwo (m : Fin n) :
    rotDC (Jstd n) (zTwo n m) = (-(zTwo n m).2, (zTwo n m).1) := by
  apply Prod.ext <;> dsimp only [rotDC, zTwo] <;> simp only [rotD_xP, rotD_yP]

lemma rotDC_zbarTwo (m : Fin n) :
    rotDC (Jstd n) (zbarTwo n m) = ((zbarTwo n m).2, -(zbarTwo n m).1) := by
  apply Prod.ext <;> dsimp only [rotDC, zbarTwo] <;> simp only [rotD_neg, rotD_xP, rotD_yP]

lemma rotDC_w31Term (a b q k : Fin n) :
    rotDC (Jstd n) (w31Term n a b q k)
      = (-(2 * (w31Term n a b q k).2), 2 * (w31Term n a b q k).1) := by
  unfold w31Term
  simp only [rotDC_sub, rotDC_scale, rotDC_mul, rotDC_zTwo, rotDC_zbarTwo]
  apply Prod.ext <;> dsimp only [cSub, cAdd, cMul, cScale] <;> ring

end complex_coords

end

end Grothe.Chaos.Fourth
