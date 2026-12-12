import Grothe.Upper.Reflected.Energy

set_option warningAsError true

/-!
# Reflected channels with separate rates, disk-valued multipliers, the quartic factor

* `reflPoly r` is `R_r(t) = r t − (1 − r) t³` in the convention of `bivarKernel` (the coefficient of
  `t^(2i+1)` at index `i`); `l1_reflPoly`: its coefficient norm is at most one for `0 ≤ r ≤ 1`.
* `diskKernel_reflected`: every measurable disk-valued charge-one map with the covariance pair
  `(−R_p, R_r)` gives an admissible rounding kernel (an instance of `rounding_diskKernel`, which
  uses independent Gaussian families for the two coordinates). The two rates `p`, `r` are
  arbitrary in `[0, 1]`.
* `measurable_mul_map`, `norm_mul_map_le`, `mul_map_rot2`: a disk-valued charge-one map times a
  phase-invariant multiplier of modulus at most one is again disk-valued and charge one.
* `normSq_quarticFactor`: `p(U) = 1 + 2U + 2U² + (6/5)U³ + (2/5)U⁴` satisfies
  `|p(iθ)|² = 1 − (4/25) θ⁶ (1 − θ²)` for real `θ`, so `|p(iθ)| ≤ 1` when `|θ| ≤ 1`
  (`norm_quarticFactor_le`).

Agent-ID: claude-b9ee
-/

namespace Grothe.Upper.Reflected

open MeasureTheory Polynomial

noncomputable section

/-! ### 1. The cubic covariances `R_r` -/

/-- Coefficients of `R_r(t) = r t − (1 − r) t³`, indexed by `i` for `t^(2i+1)`. -/
def reflList (r : ℚ) : List ℚ := [r, -(1 - r)]

/-- The polynomial of `R_r` in the convention of `bivarKernel` and `polyKernel`. -/
def reflPoly (r : ℚ) : ℝ[X] := ofListQ (reflList r)

lemma reflPoly_eq (r : ℚ) : reflPoly r = C (r : ℝ) - C (1 - (r : ℝ)) * X := by
  simp only [reflPoly, reflList, ofListQ, Rat.cast_neg, Rat.cast_sub, Rat.cast_one, map_neg,
    map_sub, map_one, mul_zero, add_zero]
  ring

/-- On the complex disk the covariance `R_r` acts as `z ↦ z (r − (1 − r)|z|²)`. -/
lemma polyKernel_reflPoly (r : ℚ) (z : ℂ) :
    polyKernel (reflPoly r) z = z * (((r : ℝ) - (1 - (r : ℝ)) * ‖z‖ ^ 2 : ℝ) : ℂ) := by
  rw [polyKernel, reflPoly_eq]
  simp

lemma l1_neg (p : ℝ[X]) : l1 (-p) = l1 p := by
  simp only [l1, Polynomial.sum_def, Polynomial.support_neg, Polynomial.coeff_neg, abs_neg]

theorem l1_reflPoly {r : ℚ} (h0 : 0 ≤ r) (h1 : r ≤ 1) : l1 (reflPoly r) ≤ 1 := by
  refine (l1_ofListQ_le _).trans ?_
  have : ((reflList r).map fun q ↦ |q|).sum = 1 := by
    simp only [reflList, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, abs_neg,
      abs_of_nonneg h0, abs_of_nonneg (sub_nonneg.2 h1)]
    ring
  rw [this, Rat.cast_one]

theorem l1_neg_reflPoly {r : ℚ} (h0 : 0 ≤ r) (h1 : r ≤ 1) : l1 (-reflPoly r) ≤ 1 := by
  rw [l1_neg]; exact l1_reflPoly h0 h1

/-- **Admissibility of the reflected channel with separate rates.** For every measurable
disk-valued charge-one map `G` and rates `p, r ∈ [0, 1]`, the radial kernel with covariance pair
`(−R_p, R_r)` is realised by disk-valued roundings. -/
theorem diskKernel_reflected {G : ℂ × ℂ → ℂ} (hGm : Measurable G) (hG1 : ∀ u, ‖G u‖ ≤ 1)
    (hch : ∀ c u, ‖c‖ = 1 → G (rot2 c u) = c * G u) (hGL : MemLp G 2 mu2) {p r : ℚ}
    (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (hr0 : 0 ≤ r) (hr1 : r ≤ 1) :
    DiskKernel (radialKernel (bivarKernel (-reflPoly p) (reflPoly r) (energy (hGL.toLp G)))) :=
  rounding_diskKernel hGm hG1 hch hGL (l1_neg_reflPoly hp0 hp1) (l1_reflPoly hr0 hr1)

/-! ### 2. Disk-valued multipliers -/

section Multiplier

variable {F m : ℂ × ℂ → ℂ}

theorem measurable_mul_map (hFm : Measurable F) (hmm : Measurable m) :
    Measurable fun u ↦ F u * m u :=
  hFm.mul hmm

theorem norm_mul_map_le (hF1 : ∀ u, ‖F u‖ ≤ 1) (hm1 : ∀ u, ‖m u‖ ≤ 1) (u : ℂ × ℂ) :
    ‖F u * m u‖ ≤ 1 := by
  rw [norm_mul]
  calc ‖F u‖ * ‖m u‖ ≤ 1 * 1 := mul_le_mul (hF1 u) (hm1 u) (norm_nonneg _) zero_le_one
    _ = 1 := one_mul 1

theorem mul_map_rot2 (hFch : ∀ c u, ‖c‖ = 1 → F (rot2 c u) = c * F u)
    (hminv : ∀ c u, ‖c‖ = 1 → m (rot2 c u) = m u) (c : ℂ) (u : ℂ × ℂ) (hc : ‖c‖ = 1) :
    F (rot2 c u) * m (rot2 c u) = c * (F u * m u) := by
  rw [hFch c u hc, hminv c u hc, mul_assoc]

/-- A measurable map of modulus at most one is square integrable for the Gaussian law. -/
theorem memLp_of_norm_le_one {g : ℂ × ℂ → ℂ} (hgm : Measurable g) (hg1 : ∀ u, ‖g u‖ ≤ 1) :
    MemLp g 2 mu2 :=
  MemLp.of_bound hgm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hg1)

end Multiplier

/-! ### 3. The quartic factor with sixth-order loss -/

/-- `p(U) = 1 + 2U + 2U² + (6/5)U³ + (2/5)U⁴`. -/
def quarticFactor (U : ℂ) : ℂ := 1 + 2 * U + 2 * U ^ 2 + 6 / 5 * U ^ 3 + 2 / 5 * U ^ 4

lemma quarticFactor_I_mul (θ : ℝ) :
    quarticFactor (θ * Complex.I) =
      ⟨1 - 2 * θ ^ 2 + 2 / 5 * θ ^ 4, 2 * θ - 6 / 5 * θ ^ 3⟩ := by
  apply Complex.ext <;>
    simp [quarticFactor, pow_succ, Complex.mul_re, Complex.mul_im] <;> ring

/-- `|p(iθ)|² = 1 − (4/25) θ⁶ (1 − θ²)`. -/
theorem normSq_quarticFactor (θ : ℝ) :
    Complex.normSq (quarticFactor (θ * Complex.I)) = 1 - 4 / 25 * θ ^ 6 * (1 - θ ^ 2) := by
  rw [quarticFactor_I_mul, Complex.normSq_mk]
  ring

theorem norm_quarticFactor_le {θ : ℝ} (h : |θ| ≤ 1) : ‖quarticFactor (θ * Complex.I)‖ ≤ 1 := by
  have hsq : θ ^ 2 ≤ 1 := by
    rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg θ) h
  have hns : Complex.normSq (quarticFactor (θ * Complex.I)) ≤ 1 := by
    rw [normSq_quarticFactor]
    have : 0 ≤ θ ^ 6 * (1 - θ ^ 2) :=
      mul_nonneg (by positivity) (sub_nonneg.2 hsq)
    linarith
  have h2 : ‖quarticFactor (θ * Complex.I)‖ ^ 2 ≤ 1 := by
    rw [← Complex.normSq_eq_norm_sq]; exact hns
  nlinarith [norm_nonneg (quarticFactor (θ * Complex.I))]

end

end Grothe.Upper.Reflected
