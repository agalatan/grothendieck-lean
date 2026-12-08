import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.RCLike.Lemmas
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Prod

/-!
# Unimodal squared-excess domination, `MassRow` threshold identity, and all-order Rice energy cap

This standalone `Mathlib`-only module formalizes four analytic bridges connecting the all-order
one-dimensional squared-excess comparison
`E[(|F| - s)_+²] ≥ E[(σ |G| - s)_+²]` (`∀ s > 0`) to the complex Grothendieck lower-bound
programme across all chaos degrees:

1. **`MassRow` single-threshold squared-excess identity** (`isGreatest_massRowPotential`,
   `massRowPotential_eq_squared_excess`): for `ε > 0`, `c > 0`, `r ≥ 0`,
   `sup_{y ∈ [0, 1]} (2 ε r y - c y²) = (ε² / c) (r² - max (r - c / ε) 0²)`,
   expressing the mass-row potential `φ_c(r)` of `Grothe/Lower/MassRow.lean` in terms of a single
   squared-excess threshold `b_* = c / ε`.
2. **Exact integration-by-parts representation against smooth even densities**
   (`abs_add_add_abs_sub_eq`, `paired_excess_integral_Ioc_eq`, `paired_excess_integral_Ioi_eq`):
   `|x + t| + |x - t| = 2 |x| + 2 max (|t| - |x|) 0` and, for every `C¹` density `ρ` on `[0, ∞)`,
   `2 ∫ u in Ioc 0 |t|, (|t| - u) ρ(u) = ρ(0) t² + ∫ s in Ioi 0, max (|t| - s) 0² ρ'(s)`.
3. **Unimodal convolution domination, buffered PVD, and visible-profile monotonicity**
   (`unimodal_paired_excess_le_of_squared_excess`, `unimodal_paired_excess_lt_of_squared_excess`,
   `hasDerivAt_gaussianBufferDensity`, `visible_profile_cond_ratio_deriv_neg`):
   at matching second moment, `1`D squared-excess domination implies weak (resp. strict) domination
   of `E[2 ∫_{0}^{|F|} (|F| - u) ρ(u) du]` whenever `ρ'(s) ≤ 0` (resp. `ρ'(s) < 0`) on `(0, ∞)`
   with `ρ'` integrable on `(0, ∞)`. Instantiating `ρ` with `gaussianBufferDensity σ` yields
   all-order buffered real PVD without any Lindeberg CLT coordinate swap; for complex polynomial
   visible profiles `L(z₁) = z₁ (a + b |z₁|² + c₅ |z₁|⁴)` (`a > 0`, `b ≥ 0`, `c₅ ≥ 0`, covering
   the entire Conjecture K profile box and monotone degree-`5` profiles), the conditional pushforward
   ratio `p(x) / ∂_x g_y(x)` has strictly negative derivative on `(0, ∞)` for every `y ∈ ℝ`.
4. **All-order Hilbert-space remote Rice energy caps** (`rice_energy_cap_of_buffered_pvd`,
   `single_rounding_pvd_energy_cap`):
   on any probability space `(Ω, μ)`, if `z_vis, q_rem : Ω → ℂ` satisfy complex buffered PVD
   `∫ ω, ‖u * z_vis ω + v * q_rem ω‖ ∂μ ≤ (√π / 2) * √(‖u‖² + ‖v‖²)` for all `u, v : ℂ`, then
   every a.e. unit-disk-valued measurable response pair `f, g : Ω → ℂ` satisfies
   `‖∫ ω, conj(z_vis ω) * ((f ω + g ω) / 2) ∂μ‖² + ‖∫ ω, conj(q_rem ω) * ((f ω - g ω) / 2) ∂μ‖² ≤ π / 4`,
   and every single rounding `f : Ω → ℂ` (`‖f ω‖ ≤ 1` a.e.) satisfies
   `‖∫ ω, conj(z_vis ω) * f ω ∂μ‖² + ‖∫ ω, conj(q_rem ω) * f ω ∂μ‖² ≤ π / 4`.

Agent-ID: gemini-fc45 · #1240
-/

set_option warningAsError true

noncomputable section

open MeasureTheory Set Filter
open scoped Topology ComplexConjugate

namespace Grothe.LowerAnalytic.UnimodalExcess

/-! ### 1. `MassRow` potential as a single squared-excess threshold -/

/-- The mass-row variational potential `φ_c(r) = sup_{y ∈ [0, 1]} (2 ε r y - c y²)` from
`Grothe/Lower/MassRow.lean`. -/
def massRowPotential (ε c r : ℝ) : ℝ :=
  sSup ((fun y : ℝ ↦ 2 * ε * r * y - c * y ^ 2) '' Icc 0 1)

/-- On `[0, 1]`, the quadratic `y ↦ 2 ε r y - c y²` (`ε > 0`, `c > 0`, `r ≥ 0`) attains its
maximum `(ε² / c) * (r² - max (r - c / ε) 0²)` at `y = min (ε r / c) 1`. -/
theorem isGreatest_massRowPotential {ε c r : ℝ} (hε : 0 < ε) (hc : 0 < c) (hr : 0 ≤ r) :
    IsGreatest ((fun y : ℝ ↦ 2 * ε * r * y - c * y ^ 2) '' Icc 0 1)
      ((ε ^ 2 / c) * (r ^ 2 - max (r - c / ε) 0 ^ 2)) := by
  have hεne : ε ≠ 0 := hε.ne'
  have hcne : c ≠ 0 := hc.ne'
  rcases le_or_gt r (c / ε) with hle | hgt
  · have hmax : max (r - c / ε) 0 = 0 := max_eq_right (sub_nonpos.mpr hle)
    rw [hmax]
    refine ⟨⟨ε * r / c, ⟨by positivity, ?_⟩, ?_⟩, ?_⟩
    · have h1 : ε * r ≤ c := by
        have := mul_le_mul_of_nonneg_left hle hε.le
        rwa [mul_div_cancel₀ _ hεne] at this
      exact (div_le_one hc).mpr h1
    · field_simp [hcne]
      ring
    · rintro _ ⟨y, -, rfl⟩
      have hsq : 0 ≤ c * (y - ε * r / c) ^ 2 := by positivity
      have hid : (ε ^ 2 / c) * (r ^ 2 - 0 ^ 2) - (2 * ε * r * y - c * y ^ 2) =
          c * (y - ε * r / c) ^ 2 := by
        field_simp [hcne]
        ring
      linarith
  · have hmax : max (r - c / ε) 0 = r - c / ε := max_eq_left (sub_nonneg.mpr hgt.le)
    rw [hmax]
    have hval : (ε ^ 2 / c) * (r ^ 2 - (r - c / ε) ^ 2) = 2 * ε * r - c := by
      field_simp [hcne, hεne]
      ring
    rw [hval]
    refine ⟨⟨1, ⟨zero_le_one, le_rfl⟩, by ring⟩, ?_⟩
    rintro _ ⟨y, ⟨hy0, hy1⟩, rfl⟩
    have hcr : c < ε * r := by
      have := mul_lt_mul_of_pos_left hgt hε
      rwa [mul_div_cancel₀ _ hεne] at this
    have hfac : 0 ≤ (1 - y) * (2 * ε * r - c * (1 + y)) :=
      mul_nonneg (sub_nonneg.mpr hy1) (by nlinarith)
    linarith [show (2 * ε * r - c) - (2 * ε * r * y - c * y ^ 2) =
      (1 - y) * (2 * ε * r - c * (1 + y)) by ring]

/-- The mass-row potential `φ_c(r)` equals `(ε² / c) * (r² - (r - c / ε)_+²)`. -/
theorem massRowPotential_eq_squared_excess {ε c r : ℝ} (hε : 0 < ε) (hc : 0 < c) (hr : 0 ≤ r) :
    massRowPotential ε c r = (ε ^ 2 / c) * (r ^ 2 - max (r - c / ε) 0 ^ 2) :=
  (isGreatest_massRowPotential hε hc hr).csSup_eq

/-! ### 2. Exact integration-by-parts identity for paired modulus against even densities -/

/-- Pointwise paired-modulus identity `|x + t| + |x - t| = 2 |x| + 2 (|t| - |x|)_+`. -/
theorem abs_add_add_abs_sub_eq (x t : ℝ) :
    |x + t| + |x - t| = 2 * |x| + 2 * max (|t| - |x|) 0 := by
  rcases le_total 0 x with hx | hx <;> rcases le_total 0 t with ht | ht <;>
    rcases le_total 0 (x + t) with hxt | hxt <;> rcases le_total 0 (x - t) with hxm | hxm <;>
    simp only [abs_of_nonneg, abs_of_nonpos, hx, ht, hxt, hxm]
  all_goals
    rcases le_total (|t| - |x|) 0 with hm | hm
    · simp only [abs_of_nonneg, abs_of_nonpos, hx, ht] at hm ⊢
      rw [max_eq_right hm]; linarith
    · simp only [abs_of_nonneg, abs_of_nonpos, hx, ht] at hm ⊢
      rw [max_eq_left hm]; linarith

/-- Finite-interval integration-by-parts identity on `(0, r]` (`r ≥ 0`) for any `C¹` density `ρ`:
`2 ∫ u in Ioc 0 r, (r - u) ρ(u) = ρ(0) r² + ∫ s in Ioc 0 r, (r - s)² ρ'(s)`. -/
theorem paired_excess_integral_Ioc_eq {ρ ρ' : ℝ → ℝ} {r : ℝ} (hr : 0 ≤ r)
    (hderiv : ∀ s ∈ Icc 0 r, HasDerivAt ρ (ρ' s) s) (hcont' : ContinuousOn ρ' (Icc 0 r)) :
    2 * (∫ u in Ioc 0 r, (r - u) * ρ u) =
      ρ 0 * r ^ 2 + ∫ s in Ioc 0 r, (r - s) ^ 2 * ρ' s := by
  have hcont : ContinuousOn ρ (Icc 0 r) := fun s hs ↦
    (hderiv s hs).continuousAt.continuousWithinAt
  let F : ℝ → ℝ := fun s ↦ -((r - s) ^ 2 * ρ s)
  let f1 : ℝ → ℝ := fun s ↦ 2 * ((r - s) * ρ s)
  let f2 : ℝ → ℝ := fun s ↦ (r - s) ^ 2 * ρ' s
  have hF : ∀ s ∈ uIcc 0 r, HasDerivAt F (f1 s - f2 s) s := by
    rw [uIcc_of_le hr]
    intro s hs
    have hsub : HasDerivAt (fun u : ℝ ↦ r - u) (-1) s := by
      convert (hasDerivAt_const s r).sub (hasDerivAt_id' s) using 1
      ring
    have hpow : HasDerivAt (fun u : ℝ ↦ (r - u) ^ 2) (2 * (r - s) * (-1)) s := by
      convert hsub.pow 2 using 1
      ring
    have hmul : HasDerivAt (fun u : ℝ ↦ (r - u) ^ 2 * ρ u)
        (2 * (r - s) * (-1) * ρ s + (r - s) ^ 2 * ρ' s) s :=
      hpow.mul (hderiv s hs)
    convert hmul.neg using 1
    dsimp [f1, f2]
    ring
  have hf1_cont : ContinuousOn f1 (Icc 0 r) :=
    continuousOn_const.mul ((continuousOn_const.sub continuousOn_id).mul hcont)
  have hf2_cont : ContinuousOn f2 (Icc 0 r) :=
    ((continuousOn_const.sub continuousOn_id).pow 2).mul hcont'
  have hf1_int : IntervalIntegrable f1 volume 0 r :=
    (hf1_cont.mono (by rw [uIcc_of_le hr])).intervalIntegrable
  have hf2_int : IntervalIntegrable f2 volume 0 r :=
    (hf2_cont.mono (by rw [uIcc_of_le hr])).intervalIntegrable
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt hF (hf1_int.sub hf2_int)
  rw [intervalIntegral.integral_sub hf1_int hf2_int] at hftc
  have hF_end : F r - F 0 = ρ 0 * r ^ 2 := by
    dsimp [F]
    ring
  rw [hF_end] at hftc
  rw [intervalIntegral.integral_of_le hr, intervalIntegral.integral_of_le hr] at hftc
  have h2 : (∫ s in Ioc 0 r, f1 s) = 2 * ∫ u in Ioc 0 r, (r - u) * ρ u := by
    dsimp [f1]
    exact integral_const_mul 2 _
  linarith

/-- Half-line squared-excess identity on `(0, ∞)` for any `C¹` function `ρ` on `[0, ∞)`:
`2 ∫ u in Ioc 0 |t|, (|t| - u) ρ(u) = ρ(0) t² + ∫ s in Ioi 0, max (|t| - s) 0² ρ'(s)`. -/
theorem paired_excess_integral_Ioi_eq {ρ ρ' : ℝ → ℝ}
    (hderiv : ∀ s : ℝ, 0 ≤ s → HasDerivAt ρ (ρ' s) s)
    (hcont' : ContinuousOn ρ' (Ici 0)) (t : ℝ) :
    2 * (∫ u in Ioc 0 |t|, (|t| - u) * ρ u) =
      ρ 0 * t ^ 2 + ∫ s in Ioi (0 : ℝ), max (|t| - s) 0 ^ 2 * ρ' s := by
  have hr : 0 ≤ |t| := abs_nonneg t
  have hIoc := paired_excess_integral_Ioc_eq hr
    (fun s hs ↦ hderiv s hs.1) (hcont'.mono Icc_subset_Ici_self)
  rw [sq_abs] at hIoc
  rw [hIoc]
  congr 1
  have hsupp : ∀ s ∈ Ioi |t|, max (|t| - s) 0 ^ 2 * ρ' s = 0 := by
    intro s hs
    rw [max_eq_right (sub_nonpos.mpr (mem_Ioi.mp hs).le)]
    ring
  have hint_left : IntegrableOn (fun s ↦ max (|t| - s) 0 ^ 2 * ρ' s) (Ioc 0 |t|) := by
    have hsub_c : ContinuousOn (fun s : ℝ ↦ |t| - s) (Icc 0 |t|) :=
      continuousOn_const.sub continuousOn_id
    have hmax_c : ContinuousOn (fun s : ℝ ↦ max (|t| - s) 0) (Icc 0 |t|) :=
      ContinuousOn.sup hsub_c continuousOn_const
    have hc : ContinuousOn (fun s ↦ max (|t| - s) 0 ^ 2 * ρ' s) (Icc 0 |t|) :=
      (hmax_c.pow 2).mul (hcont'.mono Icc_subset_Ici_self)
    exact (hc.mono (by rw [uIcc_of_le hr])).intervalIntegrable.1
  have hint_right : IntegrableOn (fun s ↦ max (|t| - s) 0 ^ 2 * ρ' s) (Ioi |t|) :=
    integrableOn_zero.congr_fun (fun s hs ↦ (hsupp s hs).symm) measurableSet_Ioi
  rw [← Ioc_union_Ioi_eq_Ioi hr,
    setIntegral_union (Ioc_disjoint_Ioi le_rfl) measurableSet_Ioi hint_left hint_right,
    setIntegral_eq_zero_of_forall_eq_zero hsupp, add_zero]
  refine setIntegral_congr_fun measurableSet_Ioc fun s hs ↦ ?_
  rw [max_eq_left (sub_nonneg.mpr hs.2)]

/-! ### 3. Unimodal convolution domination from `1`D squared-excess domination -/

private lemma positive_near_zero_Ioi {f : ℝ → ℝ} (hi : IntegrableOn f (Ioi 0))
    (h : ∀ b : ℝ, 0 < b → 0 ≤ f b) (hnear : ∀ᶠ b in 𝓝[>] (0 : ℝ), 0 < f b) :
    0 < ∫ b in Ioi (0 : ℝ), f b := by
  apply (integral_pos_iff_support_of_nonneg_ae
    (ae_restrict_of_forall_mem measurableSet_Ioi h) hi).mpr
  obtain ⟨a, ha, hpos⟩ := (nhdsGT_basis _).eventually_iff.mp hnear
  have hs : Ioo (0 : ℝ) a ⊆ Function.support f := fun _ hb ↦ (hpos hb).ne'
  refine lt_of_lt_of_le ?_ (measure_mono hs)
  rw [Measure.restrict_apply measurableSet_Ioo, inter_eq_left.mpr Ioo_subset_Ioi_self,
    Real.volume_Ioo, sub_zero]
  exact ENNReal.ofReal_pos.mpr ha

/-- Paired-excess observable `Φ_ρ(t) = 2 ∫_{0}^{|t|} (|t| - u) ρ(u) du` (= `E_X[|X + t| + |X - t| - 2 |X|]`
when `X` has even density `ρ`). -/
def pairedExcessProfile (ρ : ℝ → ℝ) (t : ℝ) : ℝ :=
  2 * ∫ u in Ioc 0 |t|, (|t| - u) * ρ u

private lemma pairedExcess_fubini {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {F : Ω → ℝ} (mF : Measurable F)
    (sF : Integrable (fun ω ↦ F ω ^ 2) μ)
    {ρ ρ' : ℝ → ℝ} (hderiv : ∀ s : ℝ, 0 ≤ s → HasDerivAt ρ (ρ' s) s)
    (hcont' : ContinuousOn ρ' (Ici 0)) (hρ'_int : IntegrableOn ρ' (Ioi 0)) :
    Integrable (pairedExcessProfile ρ ∘ F) μ ∧
    IntegrableOn (fun s ↦ ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ) (Ioi 0) ∧
    (∫ ω, pairedExcessProfile ρ (F ω) ∂μ) =
      ρ 0 * (∫ ω, F ω ^ 2 ∂μ) +
        ∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ := by
  let ν := volume.restrict (Ioi (0 : ℝ))
  have hm_ρ' : AEStronglyMeasurable ρ' ν :=
    (hcont'.mono Ioi_subset_Ici_self).aestronglyMeasurable measurableSet_Ioi
  have hprod_bound : Integrable (fun p : Ω × ℝ ↦ F p.1 ^ 2 * ρ' p.2) (μ.prod ν) :=
    sF.mul_prod hρ'_int.integrable
  have hm_kern : AEStronglyMeasurable
      (Function.uncurry (fun ω s ↦ max (|F ω| - s) 0 ^ 2 * ρ' s)) (μ.prod ν) := by
    have h1 : Measurable (fun p : Ω × ℝ ↦ max (|F p.1| - p.2) 0 ^ 2) := by fun_prop
    exact h1.aestronglyMeasurable.mul hm_ρ'.comp_snd
  have hprod_int : Integrable
      (Function.uncurry (fun ω s ↦ max (|F ω| - s) 0 ^ 2 * ρ' s)) (μ.prod ν) := by
    refine hprod_bound.norm.mono' hm_kern ?_
    have hae : ∀ᵐ p : Ω × ℝ ∂(μ.prod ν), 0 < p.2 := by
      have h2 : ∀ᵐ s : ℝ ∂ν, 0 < s := ae_restrict_of_forall_mem measurableSet_Ioi fun _ hs ↦ hs
      exact QuasiMeasurePreserving.ae Measure.quasiMeasurePreserving_snd h2
    filter_upwards [hae] with p hp
    dsimp [Function.uncurry]
    rw [abs_mul, abs_mul,
      abs_of_nonneg (sq_nonneg (max (|F p.1| - p.2) 0)),
      abs_of_nonneg (sq_nonneg (F p.1))]
    refine mul_le_mul_of_nonneg_right ?_ (abs_nonneg _)
    rw [← sq_abs (F p.1)]
    exact pow_le_pow_left₀ (le_max_right _ _) (max_le (sub_le_self _ hp.le) (abs_nonneg _)) 2
  have hi_left : Integrable (fun ω ↦ ∫ s in Ioi (0 : ℝ), max (|F ω| - s) 0 ^ 2 * ρ' s) μ :=
    hprod_int.integral_prod_left
  have hi_right : IntegrableOn (fun s ↦ ∫ ω, max (|F ω| - s) 0 ^ 2 * ρ' s ∂μ) (Ioi 0) :=
    hprod_int.integral_prod_right
  have hpoint : ∀ ω, pairedExcessProfile ρ (F ω) =
      ρ 0 * F ω ^ 2 + ∫ s in Ioi (0 : ℝ), max (|F ω| - s) 0 ^ 2 * ρ' s :=
    fun ω ↦ paired_excess_integral_Ioi_eq hderiv hcont' (F ω)
  have hint_prof : Integrable (pairedExcessProfile ρ ∘ F) μ := by
    refine ((sF.const_mul (ρ 0)).add hi_left).congr ?_
    exact Eventually.of_forall fun ω ↦ (hpoint ω).symm
  have hswap := integral_integral_swap hprod_int
  have hrhs_eq : (∫ s in Ioi (0 : ℝ), ∫ ω, max (|F ω| - s) 0 ^ 2 * ρ' s ∂μ) =
      ∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ := by
    refine setIntegral_congr_fun measurableSet_Ioi fun s _ ↦ ?_
    simp_rw [mul_comm _ (ρ' s)]
    exact integral_const_mul (ρ' s) _
  have hint_s : IntegrableOn (fun s ↦ ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ) (Ioi 0) := by
    refine hi_right.congr_fun (fun s _ ↦ ?_) measurableSet_Ioi
    simp_rw [mul_comm _ (ρ' s)]
    exact integral_const_mul (ρ' s) _
  refine ⟨hint_prof, hint_s, ?_⟩
  calc
    (∫ ω, pairedExcessProfile ρ (F ω) ∂μ)
      = ∫ ω, (ρ 0 * F ω ^ 2 + ∫ s in Ioi (0 : ℝ), max (|F ω| - s) 0 ^ 2 * ρ' s) ∂μ :=
        integral_congr_ae (Eventually.of_forall hpoint)
    _ = ρ 0 * (∫ ω, F ω ^ 2 ∂μ) +
          ∫ ω, (∫ s in Ioi (0 : ℝ), max (|F ω| - s) 0 ^ 2 * ρ' s) ∂μ := by
        rw [integral_add (sF.const_mul (ρ 0)) hi_left, integral_const_mul]
    _ = ρ 0 * (∫ ω, F ω ^ 2 ∂μ) +
          ∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ := by
        rw [hswap, hrhs_eq]

/-- **Unimodal convolution domination (weak):** if `F` and `G` have equal second moments, `F`
dominates `G` in `1`D squared excess at every positive threshold, and `ρ` is `C¹` on `[0, ∞)` with
`ρ'(s) ≤ 0` on `(0, ∞)` and `ρ'` integrable on `(0, ∞)`, then `E[Φ_ρ(F)] ≤ E[Φ_ρ(G)]`. -/
theorem unimodal_paired_excess_le_of_squared_excess
    {Ω₁ Ω₂ : Type*} [MeasurableSpace Ω₁] [MeasurableSpace Ω₂]
    {μ₁ : Measure Ω₁} {μ₂ : Measure Ω₂} [IsProbabilityMeasure μ₁] [IsProbabilityMeasure μ₂]
    {F : Ω₁ → ℝ} {G : Ω₂ → ℝ} (mF : Measurable F) (mG : Measurable G)
    (sF : Integrable (fun ω ↦ F ω ^ 2) μ₁) (sG : Integrable (fun ω ↦ G ω ^ 2) μ₂)
    (hvar : (∫ ω, F ω ^ 2 ∂μ₁) = ∫ ω, G ω ^ 2 ∂μ₂)
    (hexcess : ∀ s : ℝ, 0 < s →
      (∫ ω, max (|G ω| - s) 0 ^ 2 ∂μ₂) ≤ ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ₁)
    {ρ ρ' : ℝ → ℝ} (hderiv : ∀ s : ℝ, 0 ≤ s → HasDerivAt ρ (ρ' s) s)
    (hcont' : ContinuousOn ρ' (Ici 0)) (hρ'_int : IntegrableOn ρ' (Ioi 0))
    (hmono : ∀ s : ℝ, 0 < s → ρ' s ≤ 0) :
    (∫ ω, pairedExcessProfile ρ (F ω) ∂μ₁) ≤ ∫ ω, pairedExcessProfile ρ (G ω) ∂μ₂ := by
  obtain ⟨-, iF_s, eqF⟩ := pairedExcess_fubini mF sF hderiv hcont' hρ'_int
  obtain ⟨-, iG_s, eqG⟩ := pairedExcess_fubini mG sG hderiv hcont' hρ'_int
  rw [eqF, eqG, hvar]
  have hle : (∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ₁) ≤
      ∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|G ω| - s) 0 ^ 2 ∂μ₂ := by
    refine integral_mono_ae iF_s iG_s (ae_restrict_of_forall_mem measurableSet_Ioi fun s hs ↦ ?_)
    exact mul_le_mul_of_nonpos_left (hexcess s hs) (hmono s hs)
  linarith

/-- **Unimodal convolution domination (strict):** under the hypotheses of
`unimodal_paired_excess_le_of_squared_excess`, if `ρ'(s) < 0` and the squared-excess inequality is
strict for `s > 0` near `0`, then `E[Φ_ρ(F)] < E[Φ_ρ(G)]` strictly. -/
theorem unimodal_paired_excess_lt_of_squared_excess
    {Ω₁ Ω₂ : Type*} [MeasurableSpace Ω₁] [MeasurableSpace Ω₂]
    {μ₁ : Measure Ω₁} {μ₂ : Measure Ω₂} [IsProbabilityMeasure μ₁] [IsProbabilityMeasure μ₂]
    {F : Ω₁ → ℝ} {G : Ω₂ → ℝ} (mF : Measurable F) (mG : Measurable G)
    (sF : Integrable (fun ω ↦ F ω ^ 2) μ₁) (sG : Integrable (fun ω ↦ G ω ^ 2) μ₂)
    (hvar : (∫ ω, F ω ^ 2 ∂μ₁) = ∫ ω, G ω ^ 2 ∂μ₂)
    (hexcess : ∀ s : ℝ, 0 < s →
      (∫ ω, max (|G ω| - s) 0 ^ 2 ∂μ₂) ≤ ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ₁)
    (hnear : ∀ᶠ s in 𝓝[>] (0 : ℝ),
      (∫ ω, max (|G ω| - s) 0 ^ 2 ∂μ₂) < ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ₁)
    {ρ ρ' : ℝ → ℝ} (hderiv : ∀ s : ℝ, 0 ≤ s → HasDerivAt ρ (ρ' s) s)
    (hcont' : ContinuousOn ρ' (Ici 0)) (hρ'_int : IntegrableOn ρ' (Ioi 0))
    (hmono : ∀ s : ℝ, 0 < s → ρ' s ≤ 0)
    (hmono_near : ∀ᶠ s in 𝓝[>] (0 : ℝ), ρ' s < 0) :
    (∫ ω, pairedExcessProfile ρ (F ω) ∂μ₁) < ∫ ω, pairedExcessProfile ρ (G ω) ∂μ₂ := by
  obtain ⟨-, iF_s, eqF⟩ := pairedExcess_fubini mF sF hderiv hcont' hρ'_int
  obtain ⟨-, iG_s, eqG⟩ := pairedExcess_fubini mG sG hderiv hcont' hρ'_int
  rw [eqF, eqG, hvar]
  have hpos_diff : 0 < (∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|G ω| - s) 0 ^ 2 ∂μ₂) -
      ∫ s in Ioi (0 : ℝ), ρ' s * ∫ ω, max (|F ω| - s) 0 ^ 2 ∂μ₁ := by
    rw [← integral_sub iG_s iF_s]
    refine positive_near_zero_Ioi (iG_s.sub iF_s) (fun s hs ↦ ?_) ?_
    · exact sub_nonneg.mpr (mul_le_mul_of_nonpos_left (hexcess s hs) (hmono s hs))
    · filter_upwards [hnear, hmono_near] with s hs_ex hs_ρ
      exact sub_pos.mpr (mul_lt_mul_of_neg_left hs_ex hs_ρ)
  linarith

/-! ### 4. Gaussian buffer density and monotone polynomial visible profiles -/

/-- Centered real Gaussian density `ρ_σ(s) = (√(2π) σ)⁻¹ exp(-s² / (2 σ²))`. -/
def gaussianBufferDensity (σ s : ℝ) : ℝ :=
  (√(2 * Real.pi) * σ)⁻¹ * Real.exp (-(s ^ 2 / (2 * σ ^ 2)))

/-- Derivative of `gaussianBufferDensity σ`: `ρ_σ'(s) = -(s / σ²) ρ_σ(s)`, strictly negative on
`(0, ∞)` for every `σ > 0` (yielding buffered PVD directly from `1`D squared-excess). -/
theorem hasDerivAt_gaussianBufferDensity {σ : ℝ} (hσ : 0 < σ) (s : ℝ) :
    HasDerivAt (gaussianBufferDensity σ) (-(s / σ ^ 2) * gaussianBufferDensity σ s) s ∧
    (0 < s → -(s / σ ^ 2) * gaussianBufferDensity σ s < 0) := by
  have hsq : HasDerivAt (fun u : ℝ ↦ -(u ^ 2 / (2 * σ ^ 2))) (-(s / σ ^ 2)) s := by
    have h1 : HasDerivAt (fun u : ℝ ↦ u ^ 2) (2 * s) s := by
      convert (hasDerivAt_id' s).pow 2 using 1
      ring
    have h2 := (h1.div_const (2 * σ ^ 2)).neg
    convert h2 using 1
    have hσne : σ ≠ 0 := hσ.ne'
    field_simp [hσne]
  have hexp : HasDerivAt (gaussianBufferDensity σ)
      ((√(2 * Real.pi) * σ)⁻¹ * (Real.exp (-(s ^ 2 / (2 * σ ^ 2))) * -(s / σ ^ 2))) s :=
    (hsq.exp).const_mul (√(2 * Real.pi) * σ)⁻¹
  refine ⟨?_, fun hs ↦ ?_⟩
  · convert hexp using 1
    unfold gaussianBufferDensity
    ring
  · have hpos : 0 < gaussianBufferDensity σ s := by
      unfold gaussianBufferDensity
      positivity
    have hneg : -(s / σ ^ 2) < 0 := neg_neg_of_pos (by positivity)
    exact mul_neg_of_neg_of_pos hneg hpos

/-- For any monotone polynomial visible profile
`g_y(x) = x (a + b (x² + y²) + c₅ (x² + y²)²)` (`a > 0`, `b ≥ 0`, `c₅ ≥ 0`, covering the entire
Conjecture K box `a = ℓ - 2β ≥ 0.44 > 0`, `b = β ≥ 0.12 > 0` as well as monotone degree-`5`
profiles), the conditional pushforward density ratio `x ↦ exp(-x²) / ∂_x g_y(x)` has strictly
negative derivative at every `x > 0` and every `y ∈ ℝ`. -/
theorem visible_profile_cond_ratio_deriv_neg
    {a b c₅ x y : ℝ} (ha : 0 < a) (hb : 0 ≤ b) (hc₅ : 0 ≤ c₅) (hx : 0 < x) :
    let gp := fun u : ℝ ↦
      a + b * (3 * u ^ 2 + y ^ 2) + c₅ * ((u ^ 2 + y ^ 2) ^ 2 + 4 * u ^ 2 * (u ^ 2 + y ^ 2))
    ∃ d : ℝ, d < 0 ∧ HasDerivAt (fun u : ℝ ↦ Real.exp (-(u ^ 2)) / gp u) d x := by
  intro gp
  have hgp_pos : 0 < gp x := by
    dsimp [gp]
    have : 0 ≤ b * (3 * x ^ 2 + y ^ 2) := by positivity
    have : 0 ≤ c₅ * ((x ^ 2 + y ^ 2) ^ 2 + 4 * x ^ 2 * (x ^ 2 + y ^ 2)) := by positivity
    linarith
  have hgp_deriv : HasDerivAt gp (6 * b * x + c₅ * (20 * x ^ 3 + 12 * x * y ^ 2)) x := by
    have hu2 : HasDerivAt (fun u : ℝ ↦ u ^ 2) (2 * x) x := by
      convert (hasDerivAt_id' x).pow 2 using 1
      ring
    have hr2 : HasDerivAt (fun u : ℝ ↦ u ^ 2 + y ^ 2) (2 * x) x := hu2.add_const (y ^ 2)
    have h3 : HasDerivAt (fun u : ℝ ↦ 3 * u ^ 2 + y ^ 2) (6 * x) x := by
      convert (hu2.const_mul 3).add_const (y ^ 2) using 1; ring
    have h5a : HasDerivAt (fun u : ℝ ↦ (u ^ 2 + y ^ 2) ^ 2) (2 * (x ^ 2 + y ^ 2) * (2 * x)) x := by
      convert hr2.pow 2 using 1
      ring
    have h5b : HasDerivAt (fun u : ℝ ↦ 4 * u ^ 2 * (u ^ 2 + y ^ 2))
        (4 * (2 * x) * (x ^ 2 + y ^ 2) + 4 * x ^ 2 * (2 * x)) x := by
      convert (hu2.const_mul 4).mul hr2 using 1
    have hfull := ((hasDerivAt_const x a).add (h3.const_mul b)).add ((h5a.add h5b).const_mul c₅)
    convert hfull using 1
    ring
  have hexp_deriv : HasDerivAt (fun u : ℝ ↦ Real.exp (-(u ^ 2)))
      (-2 * x * Real.exp (-(x ^ 2))) x := by
    have hu2 : HasDerivAt (fun u : ℝ ↦ -(u ^ 2)) (-(2 * x)) x := by
      have h1 : HasDerivAt (fun u : ℝ ↦ u ^ 2) (2 * x) x := by
        convert (hasDerivAt_id' x).pow 2 using 1
        ring
      exact h1.neg
    convert hu2.exp using 1
    ring
  have hquot := hexp_deriv.div hgp_deriv hgp_pos.ne'
  refine ⟨_, ?_, hquot⟩
  have hexp_pos : 0 < Real.exp (-(x ^ 2)) := Real.exp_pos _
  have hgpp_nonneg : 0 ≤ 6 * b * x + c₅ * (20 * x ^ 3 + 12 * x * y ^ 2) := by positivity
  have hnum_neg :
      (-2 * x * Real.exp (-(x ^ 2))) * gp x -
        Real.exp (-(x ^ 2)) * (6 * b * x + c₅ * (20 * x ^ 3 + 12 * x * y ^ 2)) < 0 := by
    have h1 : (-2 * x * Real.exp (-(x ^ 2))) * gp x < 0 := by
      have : -2 * x < 0 := by linarith
      exact mul_neg_of_neg_of_pos (mul_neg_of_neg_of_pos this hexp_pos) hgp_pos
    have h2 : 0 ≤ Real.exp (-(x ^ 2)) * (6 * b * x + c₅ * (20 * x ^ 3 + 12 * x * y ^ 2)) :=
      mul_nonneg hexp_pos.le hgpp_nonneg
    linarith
  exact div_neg_of_neg_of_pos hnum_neg (sq_pos_of_pos hgp_pos)

/-! ### 5. All-order Hilbert-space remote Rice energy cap from complex buffered PVD -/

/-- **All-order Hilbert-space remote Rice energy cap:** on any probability space `(Ω, μ)`, let
`z_vis, q_rem : Ω → ℂ` be in `L²(μ)` and satisfy complex buffered PVD
`∫ ω, ‖u * z_vis ω + v * q_rem ω‖ ∂μ ≤ (√π / 2) * √(‖u‖² + ‖v‖²)` for all `u, v : ℂ`
(supplied for every order `d = 2k + 1 ≥ 3` by weighted/squared-excess Janson PVD when `z_vis` is a
standard complex Gaussian independent of a normalized remote `H_{k+1,k}` chaos element `q_rem`).
Then every a.e. unit-disk-valued measurable response pair `f, g : Ω → ℂ` satisfies
`‖∫ ω, conj(z_vis ω) * ((f ω + g ω) / 2) ∂μ‖² + ‖∫ ω, conj(q_rem ω) * ((f ω - g ω) / 2) ∂μ‖² ≤ π / 4`. -/
theorem rice_energy_cap_of_buffered_pvd
    {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
    {z_vis q_rem f g : Ω → ℂ}
    (hz : MemLp z_vis 2 μ) (hq : MemLp q_rem 2 μ)
    (hf_meas : AEStronglyMeasurable f μ) (hg_meas : AEStronglyMeasurable g μ)
    (hf_le : ∀ᵐ ω ∂μ, ‖f ω‖ ≤ 1) (hg_le : ∀ᵐ ω ∂μ, ‖g ω‖ ≤ 1)
    (hpvd : ∀ u v : ℂ,
      (∫ ω, ‖u * z_vis ω + v * q_rem ω‖ ∂μ) ≤ (√Real.pi / 2) * √(‖u‖ ^ 2 + ‖v‖ ^ 2)) :
    ‖∫ ω, conj (z_vis ω) * ((f ω + g ω) / 2) ∂μ‖ ^ 2 +
      ‖∫ ω, conj (q_rem ω) * ((f ω - g ω) / 2) ∂μ‖ ^ 2 ≤ Real.pi / 4 := by
  let h : Ω → ℂ := fun ω ↦ (f ω + g ω) / 2
  let k : Ω → ℂ := fun ω ↦ (f ω - g ω) / 2
  let u : ℂ := ∫ ω, conj (z_vis ω) * h ω ∂μ
  let v : ℂ := ∫ ω, conj (q_rem ω) * k ω ∂μ
  have hz1 : Integrable z_vis μ := hz.integrable one_le_two
  have hq1 : Integrable q_rem μ := hq.integrable one_le_two
  have hint_prod : ∀ {w r : Ω → ℂ}, Integrable w μ → AEStronglyMeasurable r μ →
      (∀ᵐ ω ∂μ, ‖r ω‖ ≤ 1) → Integrable (fun ω ↦ conj (w ω) * r ω) μ := by
    intro w r hw hr hr_le
    refine hw.norm.mono' ((RCLike.continuous_conj.comp_aestronglyMeasurable
        hw.aestronglyMeasurable).mul hr) ?_
    filter_upwards [hr_le] with ω hω
    rw [norm_mul, RCLike.norm_conj]
    exact mul_le_of_le_one_right (norm_nonneg _) hω
  have hh_meas : AEStronglyMeasurable h μ := by
    simpa [h, div_eq_mul_inv] using (hf_meas.add hg_meas).mul_const (2⁻¹ : ℂ)
  have hk_meas : AEStronglyMeasurable k μ := by
    simpa [k, div_eq_mul_inv] using (hf_meas.sub hg_meas).mul_const (2⁻¹ : ℂ)
  have hh_le : ∀ᵐ ω ∂μ, ‖h ω‖ ≤ 1 := by
    filter_upwards [hf_le, hg_le] with ω hfw hgw
    dsimp [h]
    rw [norm_div, RCLike.norm_ofNat]
    linarith [norm_add_le (f ω) (g ω)]
  have hk_le : ∀ᵐ ω ∂μ, ‖k ω‖ ≤ 1 := by
    filter_upwards [hf_le, hg_le] with ω hfw hgw
    dsimp [k]
    rw [norm_div, RCLike.norm_ofNat]
    linarith [norm_sub_le (f ω) (g ω)]
  have hi_zh : Integrable (fun ω ↦ conj (z_vis ω) * h ω) μ := hint_prod hz1 hh_meas hh_le
  have hi_qk : Integrable (fun ω ↦ conj (q_rem ω) * k ω) μ := hint_prod hq1 hk_meas hk_le
  let T_plus : Ω → ℂ := fun ω ↦ u * z_vis ω + v * q_rem ω
  let T_minus : Ω → ℂ := fun ω ↦ u * z_vis ω - v * q_rem ω
  have hi_Tp : Integrable T_plus μ := (hz1.const_mul u).add (hq1.const_mul v)
  have hi_Tm : Integrable T_minus μ := (hz1.const_mul u).sub (hq1.const_mul v)
  have hi_Tpf : Integrable (fun ω ↦ conj (T_plus ω) * f ω) μ := hint_prod hi_Tp hf_meas hf_le
  have hi_Tmg : Integrable (fun ω ↦ conj (T_minus ω) * g ω) μ := hint_prod hi_Tm hg_meas hg_le
  have hpol : ∀ ω, conj (T_plus ω) * f ω + conj (T_minus ω) * g ω =
      2 * conj u * (conj (z_vis ω) * h ω) + 2 * conj v * (conj (q_rem ω) * k ω) := by
    intro ω
    dsimp [T_plus, T_minus, h, k]
    simp only [map_add, map_sub, map_mul]
    ring
  have hint_eq : (∫ ω, (conj (T_plus ω) * f ω + conj (T_minus ω) * g ω) ∂μ) =
      2 * conj u * u + 2 * conj v * v := by
    rw [integral_congr_ae (Eventually.of_forall hpol),
      integral_add (hi_zh.const_mul (2 * conj u)) (hi_qk.const_mul (2 * conj v)),
      integral_const_mul, integral_const_mul]
  have hre_lhs : (2 * conj u * u + 2 * conj v * v).re = 2 * (‖u‖ ^ 2 + ‖v‖ ^ 2) := by
    have hu_re : (conj u * u).re = ‖u‖ ^ 2 := by
      rw [mul_comm, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
    have hv_re : (conj v * v).re = ‖v‖ ^ 2 := by
      rw [mul_comm, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
    simp only [mul_assoc, Complex.add_re, Complex.mul_re, Complex.re_ofNat, Complex.im_ofNat,
      zero_mul, sub_zero, hu_re, hv_re]
    ring
  have hpair_le : 2 * (‖u‖ ^ 2 + ‖v‖ ^ 2) ≤
      (∫ ω, ‖T_plus ω‖ ∂μ) + ∫ ω, ‖T_minus ω‖ ∂μ := by
    have hsum_int : Integrable (fun ω ↦ conj (T_plus ω) * f ω + conj (T_minus ω) * g ω) μ :=
      hi_Tpf.add hi_Tmg
    have hre_int : RCLike.re (∫ ω, (conj (T_plus ω) * f ω + conj (T_minus ω) * g ω) ∂μ) =
        ∫ ω, RCLike.re (conj (T_plus ω) * f ω + conj (T_minus ω) * g ω) ∂μ :=
      (integral_re hsum_int).symm
    rw [← hre_lhs, ← hint_eq, ← RCLike.re_eq_complex_re, hre_int,
      ← integral_add hi_Tp.norm hi_Tm.norm]
    refine integral_mono_ae hsum_int.re (hi_Tp.norm.add hi_Tm.norm) ?_
    filter_upwards [hf_le, hg_le] with ω hfw hgw
    have h1 : ‖conj (T_plus ω) * f ω + conj (T_minus ω) * g ω‖ ≤ ‖T_plus ω‖ + ‖T_minus ω‖ := by
      calc
        ‖conj (T_plus ω) * f ω + conj (T_minus ω) * g ω‖
          ≤ ‖conj (T_plus ω) * f ω‖ + ‖conj (T_minus ω) * g ω‖ := norm_add_le _ _
        _ = ‖T_plus ω‖ * ‖f ω‖ + ‖T_minus ω‖ * ‖g ω‖ := by
            simp
        _ ≤ ‖T_plus ω‖ * 1 + ‖T_minus ω‖ * 1 :=
            add_le_add (mul_le_mul_of_nonneg_left hfw (norm_nonneg _))
              (mul_le_mul_of_nonneg_left hgw (norm_nonneg _))
        _ = ‖T_plus ω‖ + ‖T_minus ω‖ := by ring
    exact (Complex.re_le_norm _).trans h1
  have hpvd_plus : (∫ ω, ‖T_plus ω‖ ∂μ) ≤ (√Real.pi / 2) * √(‖u‖ ^ 2 + ‖v‖ ^ 2) := hpvd u v
  have hpvd_minus : (∫ ω, ‖T_minus ω‖ ∂μ) ≤ (√Real.pi / 2) * √(‖u‖ ^ 2 + ‖v‖ ^ 2) := by
    have h := hpvd u (-v)
    have hsub : T_minus = fun ω ↦ u * z_vis ω + (-v) * q_rem ω := by
      ext ω; dsimp [T_minus]; ring
    rw [hsub]
    simpa [norm_neg] using h
  set S : ℝ := ‖u‖ ^ 2 + ‖v‖ ^ 2
  have hS_nonneg : 0 ≤ S := by positivity
  have hmain : 2 * S ≤ √Real.pi * √S := by
    have := add_le_add hpvd_plus hpvd_minus
    linarith [hpair_le]
  have hroot : 2 * √S ≤ √Real.pi := by
    rcases hS_nonneg.eq_or_lt with h0 | hpos
    · rw [← h0, Real.sqrt_zero, mul_zero]
      positivity
    · have hS_eq : S = √S * √S := (Real.mul_self_sqrt hS_nonneg).symm
      have hpos_rt : 0 < √S := Real.sqrt_pos.mpr hpos
      nlinarith
  have hsq : (2 * √S) ^ 2 ≤ (√Real.pi) ^ 2 :=
    pow_le_pow_left₀ (by positivity) hroot 2
  rw [mul_pow, Real.sq_sqrt hS_nonneg, Real.sq_sqrt Real.pi_pos.le] at hsq
  linarith

/-- **Single-rounding remote chaos energy ceiling (upper-bound dual separator):** on any probability
space `(Ω, μ)`, if `z_vis, q_rem ∈ L²(μ; ℂ)` satisfy complex buffered PVD
`∫ ω, ‖u * z_vis ω + v * q_rem ω‖ ∂μ ≤ (√π / 2) * √(‖u‖² + ‖v‖²)` for all `u, v : ℂ`, then every
a.e. unit-disk-valued rounding map `f : Ω → ℂ` (`‖f ω‖ ≤ 1` a.e.) satisfies
`‖∫ ω, conj(z_vis ω) * f ω ∂μ‖² + ‖∫ ω, conj(q_rem ω) * f ω ∂μ‖² ≤ π / 4`. -/
theorem single_rounding_pvd_energy_cap
    {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
    {z_vis q_rem f : Ω → ℂ}
    (hz : MemLp z_vis 2 μ) (hq : MemLp q_rem 2 μ)
    (hf_meas : AEStronglyMeasurable f μ) (hf_le : ∀ᵐ ω ∂μ, ‖f ω‖ ≤ 1)
    (hpvd : ∀ u v : ℂ,
      (∫ ω, ‖u * z_vis ω + v * q_rem ω‖ ∂μ) ≤ (√Real.pi / 2) * √(‖u‖ ^ 2 + ‖v‖ ^ 2)) :
    ‖∫ ω, conj (z_vis ω) * f ω ∂μ‖ ^ 2 +
      ‖∫ ω, conj (q_rem ω) * f ω ∂μ‖ ^ 2 ≤ Real.pi / 4 := by
  let u : ℂ := ∫ ω, conj (z_vis ω) * f ω ∂μ
  let v : ℂ := ∫ ω, conj (q_rem ω) * f ω ∂μ
  have hz1 : Integrable z_vis μ := hz.integrable one_le_two
  have hq1 : Integrable q_rem μ := hq.integrable one_le_two
  have hint_prod : ∀ {w : Ω → ℂ}, Integrable w μ →
      Integrable (fun ω ↦ conj (w ω) * f ω) μ := by
    intro w hw
    refine hw.norm.mono' ((RCLike.continuous_conj.comp_aestronglyMeasurable
        hw.aestronglyMeasurable).mul hf_meas) ?_
    filter_upwards [hf_le] with ω hω
    rw [norm_mul, RCLike.norm_conj]
    exact mul_le_of_le_one_right (norm_nonneg _) hω
  have hi_zf : Integrable (fun ω ↦ conj (z_vis ω) * f ω) μ := hint_prod hz1
  have hi_qf : Integrable (fun ω ↦ conj (q_rem ω) * f ω) μ := hint_prod hq1
  let T : Ω → ℂ := fun ω ↦ u * z_vis ω + v * q_rem ω
  have hi_T : Integrable T μ := (hz1.const_mul u).add (hq1.const_mul v)
  have hi_Tf : Integrable (fun ω ↦ conj (T ω) * f ω) μ := hint_prod hi_T
  have hpol : ∀ ω, conj (T ω) * f ω =
      conj u * (conj (z_vis ω) * f ω) + conj v * (conj (q_rem ω) * f ω) := by
    intro ω; dsimp [T]; simp only [map_add, map_mul]; ring
  have hint_eq : (∫ ω, conj (T ω) * f ω ∂μ) = conj u * u + conj v * v := by
    rw [integral_congr_ae (Eventually.of_forall hpol),
      integral_add (hi_zf.const_mul (conj u)) (hi_qf.const_mul (conj v)),
      integral_const_mul, integral_const_mul]
  have hre_lhs : (conj u * u + conj v * v).re = ‖u‖ ^ 2 + ‖v‖ ^ 2 := by
    have hu_re : (conj u * u).re = ‖u‖ ^ 2 := by
      rw [mul_comm, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
    have hv_re : (conj v * v).re = ‖v‖ ^ 2 := by
      rw [mul_comm, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
    simp [hu_re, hv_re]
  have hpair_le : ‖u‖ ^ 2 + ‖v‖ ^ 2 ≤ ∫ ω, ‖T ω‖ ∂μ := by
    have hre_int : RCLike.re (∫ ω, conj (T ω) * f ω ∂μ) =
        ∫ ω, RCLike.re (conj (T ω) * f ω) ∂μ := (integral_re hi_Tf).symm
    rw [← hre_lhs, ← hint_eq, ← RCLike.re_eq_complex_re, hre_int]
    refine integral_mono_ae hi_Tf.re hi_T.norm ?_
    filter_upwards [hf_le] with ω hfw
    have h1 : ‖conj (T ω) * f ω‖ ≤ ‖T ω‖ := by
      rw [norm_mul, RCLike.norm_conj]
      exact mul_le_of_le_one_right (norm_nonneg _) hfw
    exact (Complex.re_le_norm _).trans h1
  set S : ℝ := ‖u‖ ^ 2 + ‖v‖ ^ 2
  have hS_nonneg : 0 ≤ S := by positivity
  have hmain : S ≤ (√Real.pi / 2) * √S := hpair_le.trans (hpvd u v)
  have hroot : 2 * √S ≤ √Real.pi := by
    rcases hS_nonneg.eq_or_lt with h0 | hpos
    · rw [← h0, Real.sqrt_zero, mul_zero]; positivity
    · have hS_eq : S = √S * √S := (Real.mul_self_sqrt hS_nonneg).symm
      have hpos_rt : 0 < √S := Real.sqrt_pos.mpr hpos
      nlinarith
  have hsq : (2 * √S) ^ 2 ≤ (√Real.pi) ^ 2 :=
    pow_le_pow_left₀ (by positivity) hroot 2
  rw [mul_pow, Real.sq_sqrt hS_nonneg, Real.sq_sqrt Real.pi_pos.le] at hsq
  linarith

end Grothe.LowerAnalytic.UnimodalExcess
