import Grothe.Upper.Bivariate.SubArcSound

set_option warningAsError true
set_option maxRecDepth 20000

/-!
# Tails of the reflected channels of the bridge generation

The bridge generation (`research/upper-channels/sources/bridge-codex-0ee5/PROOF.md`, §§2–3)
uses two reflected channels with covariance `diag(−R_r, R_r)`, `R_r(t) = r t − (1 − r) t³`,
at `r = .950` and `r = .951`. For **every** measurable, disk-valued, charge-one map `G` (in
particular the phase-corrected wide map of that generation), the kernel-checked Hardy budget
`3` on the circle `|t| = 1.06` gives the tail beyond degree 501:
`∑_{n ≥ 251} |h_{2n+1}| ≤ 10⁻¹²`.

Agent-ID: claude-b9ee
-/

namespace Grothe.Upper.Reflected

open MeasureTheory Finset
open Grothe.Upper.Bivariate Grothe.Upper.Kernel.TaylorHardy

/-- `R_r` for `r = .950`, as coefficients of `t, t³`. -/
def refl950 : List ℚ := [19 / 20, -1 / 20]

/-- `R_r` for `r = .951`. -/
def refl951 : List ℚ := [951 / 1000, -49 / 1000]

/-- Radius of the Hardy circle. -/
def bridgeReflRho : ℚ := 106 / 100

/-- Radius of the disk-positivity region. -/
def bridgeReflRegion : ℚ := 107 / 100

/-- Hardy budget. -/
def bridgeReflBudget : ℚ := 3

/-- Tail cap beyond degree 501. -/
def bridgeReflTailCap : ℚ := 1 / 10 ^ 12

/-- Arcs of the Simpson mean check: one piece, `j = 1/4`. -/
def bridgeReflArcs : List (Rat × List Nat) := [(1 / 4, List.replicate 128 1)]

theorem refl950_reg : regQ1DiagOK refl950 bridgeReflRegion 6 (List.replicate 64 1) = true := by
  decide +kernel

theorem refl951_reg : regQ1DiagOK refl951 bridgeReflRegion 6 (List.replicate 64 1) = true := by
  decide +kernel

theorem refl950_mean :
    meanQ1AntiArcsOK refl950 bridgeReflRho bridgeReflBudget 7 bridgeReflArcs = true := by
  decide +kernel

theorem refl951_mean :
    meanQ1AntiArcsOK refl951 bridgeReflRho bridgeReflBudget 7 bridgeReflArcs = true := by
  decide +kernel

theorem bridgeRefl_cmp_rat :
    decide ((bridgeReflBudget / bridgeReflRho ^ 4) * bridgeReflRho⁻¹ ^ (2 * (2 * 250 + 1)) ≤
      bridgeReflTailCap ^ 2 * (1 - bridgeReflRho⁻¹ ^ 4)) = true := by
  decide +kernel

lemma bridgeRefl_cmp :
    (((bridgeReflBudget : ℝ) - 0) / (bridgeReflRho : ℝ) ^ 4) *
        (bridgeReflRho : ℝ)⁻¹ ^ (2 * (2 * 250 + 1)) ≤
      (bridgeReflTailCap : ℝ) ^ 2 * (1 - (bridgeReflRho : ℝ)⁻¹ ^ 4) := by
  have q := (Rat.cast_le (K := ℝ)).2 (of_decide_eq_true bridgeRefl_cmp_rat)
  simpa only [Rat.cast_mul, Rat.cast_pow, Rat.cast_inv, Rat.cast_div, Rat.cast_sub,
    Rat.cast_one, sub_zero] using q

lemma l1_refl_le {rl : List ℚ} (h : decide ((rl.map fun q ↦ |q|).sum ≤ 1) = true) :
    l1 (ofListQ rl) ≤ 1 :=
  (l1_ofListQ_le rl).trans (by simpa only [Rat.cast_one] using Rat.cast_le.2 (of_decide_eq_true h))

/-- Generic tail beyond degree 501 from a reflected Hardy budget at `ρ = 1.06`. -/
lemma bridgeRefl_tail_of_budget {G : ℂ × ℂ → ℂ} (hGL : MemLp G 2 mu2) {rl : List ℚ}
    (hB : ∀ J, ∑ n ∈ range J, bivarKernel (ofListQ (rl.map (- ·))) (ofListQ rl)
        (energy (hGL.toLp G)) n ^ 2 * (bridgeReflRho : ℝ) ^ (2 * (2 * n + 1)) ≤
      (bridgeReflBudget : ℝ)) :
    ∑' n, |bivarKernel (ofListQ (rl.map (- ·))) (ofListQ rl) (energy (hGL.toLp G))
      (n + (250 + 1))| ≤ (bridgeReflTailCap : ℝ) :=
  tail_after_parseval _ _ _ 0 _ 250 (by norm_num [bridgeReflRho])
    (by norm_num [bridgeReflTailCap])
    (sum_nonneg fun n _ ↦ mul_nonneg (sq_nonneg _) (pow_nonneg (by norm_num [bridgeReflRho]) _))
    hB bridgeRefl_cmp

/-- **Tail of the reflected channel at `r = .950`** beyond degree 501, for every admissible `G`. -/
theorem bridgeRefl950_tail {G : ℂ × ℂ → ℂ}
    (hGm : Measurable G) (hG1 : ∀ u, ‖G u‖ ≤ 1)
    (hGch : ∀ c u, ‖c‖ = 1 → G (rot2 c u) = c * G u) (hGL : MemLp G 2 mu2) :
    ∑' n, |bivarKernel (ofListQ (refl950.map (- ·))) (ofListQ refl950) (energy (hGL.toLp G))
      (n + (250 + 1))| ≤ (bridgeReflTailCap : ℝ) :=
  bridgeRefl_tail_of_budget hGL fun J ↦
    hardy_anti_channel_tm_subarcs hGm hG1 hGch hGL (l1_refl_le (by decide +kernel))
      (by norm_num [bridgeReflRho]) (by norm_num [bridgeReflRho, bridgeReflRegion])
      (by norm_num [bridgeReflBudget]) refl950_reg refl950_mean J

/-- **Tail of the reflected channel at `r = .951`** beyond degree 501, for every admissible `G`. -/
theorem bridgeRefl951_tail {G : ℂ × ℂ → ℂ}
    (hGm : Measurable G) (hG1 : ∀ u, ‖G u‖ ≤ 1)
    (hGch : ∀ c u, ‖c‖ = 1 → G (rot2 c u) = c * G u) (hGL : MemLp G 2 mu2) :
    ∑' n, |bivarKernel (ofListQ (refl951.map (- ·))) (ofListQ refl951) (energy (hGL.toLp G))
      (n + (250 + 1))| ≤ (bridgeReflTailCap : ℝ) :=
  bridgeRefl_tail_of_budget hGL fun J ↦
    hardy_anti_channel_tm_subarcs hGm hG1 hGch hGL (l1_refl_le (by decide +kernel))
      (by norm_num [bridgeReflRho]) (by norm_num [bridgeReflRho, bridgeReflRegion])
      (by norm_num [bridgeReflBudget]) refl951_reg refl951_mean J

end Grothe.Upper.Reflected
