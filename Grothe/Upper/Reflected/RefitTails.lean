import Grothe.Upper.Bivariate.SubArcSound

set_option warningAsError true
set_option maxRecDepth 20000

/-!
# Tails of the separate-rate reflected channels of the degree-501 refit

The refit (`research/upper-channels/sources/refit-codex-0ee5/PROOF.md`, #1334) uses two
reflected channels with covariance `diag(−R_p, R_r)`, `R_v(t) = v t − (1 − v) t³`, at
`p = .986` and `r = .929`, `r = .930`. For **every** measurable, disk-valued, charge-one map
`G`, the kernel-checked Hardy budget `11/10` of the diagonal Schur bound
(`hardy_diag_channel_tm_subarcs`, `j = 23/50`) on the circle `|t| = 1.029` gives the tail beyond
degree 501: `∑_{n ≥ 251} |h_{2n+1}| ≤ 1.9 · 10⁻⁶`
(the research price with the sup bound `625/64` on `|t| = 1.0297` is `1.19 · 10⁻⁵`).

Agent-ID: claude-b9ee
-/

namespace Grothe.Upper.Reflected

open MeasureTheory Finset
open Grothe.Upper.Bivariate Grothe.Upper.Kernel.TaylorHardy

/-- `−R_{.986}`, as coefficients of `t, t³`. -/
def reflNeg986 : List ℚ := [-986 / 1000, 14 / 1000]

/-- `R_{.929}`. -/
def refl929 : List ℚ := [929 / 1000, -71 / 1000]

/-- `R_{.930}`. -/
def refl930 : List ℚ := [930 / 1000, -70 / 1000]

/-- Radius of the Hardy circle. -/
def refitReflRho : ℚ := 1029 / 1000

/-- Radius of the disk-positivity region. -/
def refitReflRegion : ℚ := 102965 / 100000

/-- Hardy budget. -/
def refitReflBudget : ℚ := 11 / 10

/-- Tail cap beyond degree 501. -/
def refitReflTailCap : ℚ := 19 / 10 ^ 7

/-- Arcs of the Simpson mean check: one piece, `j = 23/50`. -/
def refitReflArcs : List (Rat × List Nat) := [(23 / 50, List.replicate 128 1)]

theorem reflNeg986_reg :
    regQ1DiagOK reflNeg986 refitReflRegion 8 (List.replicate 256 1) = true := by
  decide +kernel

theorem refl929_reg : regQ1DiagOK refl929 refitReflRegion 6 (List.replicate 64 1) = true := by
  decide +kernel

theorem refl930_reg : regQ1DiagOK refl930 refitReflRegion 6 (List.replicate 64 1) = true := by
  decide +kernel

theorem refit929_mean :
    meanQ1DiagArcsOK reflNeg986 refl929 refitReflRho refitReflBudget 7 refitReflArcs = true := by
  decide +kernel

theorem refit930_mean :
    meanQ1DiagArcsOK reflNeg986 refl930 refitReflRho refitReflBudget 7 refitReflArcs = true := by
  decide +kernel

theorem refitRefl_cmp_rat :
    decide ((refitReflBudget / refitReflRho ^ 4) * refitReflRho⁻¹ ^ (2 * (2 * 250 + 1)) ≤
      refitReflTailCap ^ 2 * (1 - refitReflRho⁻¹ ^ 4)) = true := by
  decide +kernel

lemma refitRefl_cmp :
    (((refitReflBudget : ℝ) - 0) / (refitReflRho : ℝ) ^ 4) *
        (refitReflRho : ℝ)⁻¹ ^ (2 * (2 * 250 + 1)) ≤
      (refitReflTailCap : ℝ) ^ 2 * (1 - (refitReflRho : ℝ)⁻¹ ^ 4) := by
  have q := (Rat.cast_le (K := ℝ)).2 (of_decide_eq_true refitRefl_cmp_rat)
  simpa only [Rat.cast_mul, Rat.cast_pow, Rat.cast_inv, Rat.cast_div, Rat.cast_sub,
    Rat.cast_one, sub_zero] using q

lemma l1_list_le {rl : List ℚ} (h : decide ((rl.map fun q ↦ |q|).sum ≤ 1) = true) :
    l1 (ofListQ rl) ≤ 1 :=
  (l1_ofListQ_le rl).trans (by simpa only [Rat.cast_one] using Rat.cast_le.2 (of_decide_eq_true h))

/-- Tail beyond degree 501 of a diagonal channel `diag(P, Q)` with the refit's Hardy budget. -/
theorem refitRefl_tail {G : ℂ × ℂ → ℂ}
    (hGm : Measurable G) (hG1 : ∀ u, ‖G u‖ ≤ 1)
    (hGch : ∀ c u, ‖c‖ = 1 → G (rot2 c u) = c * G u) (hGL : MemLp G 2 mu2) {ql : List ℚ}
    (hQ : decide ((ql.map fun q ↦ |q|).sum ≤ 1) = true)
    (hregQ : regQ1DiagOK ql refitReflRegion 6 (List.replicate 64 1) = true)
    (hmean : meanQ1DiagArcsOK reflNeg986 ql refitReflRho refitReflBudget 7 refitReflArcs = true) :
    ∑' n, |bivarKernel (ofListQ reflNeg986) (ofListQ ql) (energy (hGL.toLp G))
      (n + (250 + 1))| ≤ (refitReflTailCap : ℝ) :=
  tail_after_parseval _ _ _ 0 _ 250 (by norm_num [refitReflRho])
    (by norm_num [refitReflTailCap])
    (sum_nonneg fun n _ ↦ mul_nonneg (sq_nonneg _) (pow_nonneg (by norm_num [refitReflRho]) _))
    (fun J ↦ hardy_diag_channel_tm_subarcs hGm hG1 hGch hGL (l1_list_le (by decide +kernel))
      (l1_list_le hQ) (by norm_num [refitReflRho])
      (by norm_num [refitReflRho, refitReflRegion]) (by norm_num [refitReflBudget])
      reflNeg986_reg hregQ hmean J)
    refitRefl_cmp

/-- **Tail of the reflected channel `(−R_{.986}, R_{.929})`** beyond degree 501. -/
theorem refitRefl929_tail {G : ℂ × ℂ → ℂ}
    (hGm : Measurable G) (hG1 : ∀ u, ‖G u‖ ≤ 1)
    (hGch : ∀ c u, ‖c‖ = 1 → G (rot2 c u) = c * G u) (hGL : MemLp G 2 mu2) :
    ∑' n, |bivarKernel (ofListQ reflNeg986) (ofListQ refl929) (energy (hGL.toLp G))
      (n + (250 + 1))| ≤ (refitReflTailCap : ℝ) :=
  refitRefl_tail hGm hG1 hGch hGL (by decide +kernel) refl929_reg refit929_mean

/-- **Tail of the reflected channel `(−R_{.986}, R_{.930})`** beyond degree 501. -/
theorem refitRefl930_tail {G : ℂ × ℂ → ℂ}
    (hGm : Measurable G) (hG1 : ∀ u, ‖G u‖ ≤ 1)
    (hGch : ∀ c u, ‖c‖ = 1 → G (rot2 c u) = c * G u) (hGL : MemLp G 2 mu2) :
    ∑' n, |bivarKernel (ofListQ reflNeg986) (ofListQ refl930) (energy (hGL.toLp G))
      (n + (250 + 1))| ≤ (refitReflTailCap : ℝ) :=
  refitRefl_tail hGm hG1 hGch hGL (by decide +kernel) refl930_reg refit930_mean

end Grothe.Upper.Reflected
