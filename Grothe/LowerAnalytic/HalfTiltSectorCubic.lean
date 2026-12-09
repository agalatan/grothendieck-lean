import Grothe.LowerAnalytic.HalfTiltReflect

/-!
# A two-point polynomial majorant for the sector cost

For positive radii m and n, the cubic in the squared modulus agrees
with twice the modulus, including its derivative, at both radii.
The factorization of the error holds on the entire half-line.
After pairing the opposite signs the odd perturbation occurs only
through its energy and the square of a real pairing.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

/-- Hermite interpolation of twice the square root at two positive nodes. -/
def normCubic (m n u : ℝ) : ℝ :=
  m + u / m + (u - m^2)^2 * (u - m*n - 2*n^2) / (m*n*(m+n)^3)

set_option maxHeartbeats 600000 in
theorem normCubic_gap {m n : ℝ} (hm : 0 < m) (hn : 0 < n) (x : ℝ) :
    normCubic m n (x^2) - 2*x =
      (x-m)^2 * (x-n)^2 * ((x+m+n)^2 + m*n) / (m*n*(m+n)^3) := by
  unfold normCubic
  field_simp
  ring

theorem normCubic_upper {m n : ℝ} (hm : 0 < m) (hn : 0 < n) (x : ℝ) :
    2*x ≤ normCubic m n (x^2) := by
  rw [← sub_nonneg, normCubic_gap hm hn]
  positivity

/-- The derivative in the squared radius of the repeated-node cubic. -/
def phaseCubic (t u : ℝ) : ℝ := (15*t^4 - 10*t^2*u + 3*u^2) / (8*t^5)

theorem phaseCubic_gap {t : ℝ} (ht : 0 < t) (r : ℝ) :
    r * phaseCubic t (r^2) - 1 =
      (r-t)^3 * (3*r^2 + 9*r*t + 8*t^2) / (8*t^5) := by
  unfold phaseCubic
  field_simp
  ring

/-- The error in the first variation is third order in the radius error.
This estimate also covers a cell containing a zero of the reference. -/
theorem phaseCubic_error {t : ℝ} (ht : 0 < t) (x y : ℂ) :
    |phaseCubic t (‖x‖^2) * hre x y - hre x y / ‖x‖| ≤
      |(‖x‖-t)^3 * (3*‖x‖^2 + 9*‖x‖*t + 8*t^2) / (8*t^5)| * ‖y‖ := by
  rw [← phaseCubic_gap ht]
  by_cases hx : x = 0
  · simp [hx, hre]
  have hp := norm_pos_iff.mpr hx
  have he : |hre x y / ‖x‖| ≤ ‖y‖ := by
    rw [abs_div, abs_norm, div_le_iff₀ hp, mul_comm]
    exact abs_hre_le _ _
  rw [show phaseCubic t (‖x‖^2) * hre x y - hre x y / ‖x‖ =
      (‖x‖ * phaseCubic t (‖x‖^2) - 1) * (hre x y / ‖x‖) by field_simp,
    abs_mul]
  exact mul_le_mul_of_nonneg_left he (abs_nonneg _)

/-- The paired polynomial, with the second argument of the pairing odd. -/
def pairedCubic (m n : ℝ) (x y : ℂ) : ℝ :=
  let u := ‖x‖^2 + ‖y‖^2
  normCubic m n u +
    (3*u - 2*m^2 - m*n - 2*n^2) * (2*hre x y)^2 / (m*n*(m+n)^3)

private theorem paired_identity (m n u t : ℝ) :
    normCubic m n (u+t) + normCubic m n (u-t) =
      2 * (normCubic m n u +
        (3*u - 2*m^2 - m*n - 2*n^2) * t^2 / (m*n*(m+n)^3)) := by
  unfold normCubic
  ring

theorem pairedCubic_upper {m n : ℝ} (hm : 0 < m) (hn : 0 < n) (x y : ℂ) :
    ‖x+y‖ + ‖x-y‖ ≤ pairedCubic m n x y := by
  have hp := normCubic_upper hm hn ‖x+y‖
  have hq := normCubic_upper hm hn ‖x-y‖
  have hs : ‖x+y‖^2 = ‖x‖^2 + ‖y‖^2 + 2*hre x y ∧
      ‖x-y‖^2 = ‖x‖^2 + ‖y‖^2 - 2*hre x y := by
    simp only [hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.sub_re, Complex.sub_im]
    constructor <;> ring
  have h := add_le_add hp hq
  rw [hs.1, hs.2, paired_identity] at h
  unfold pairedCubic
  linarith only [h]

/-- At fixed radii the upper bound is polynomial of degree at most six
in the real and imaginary parts of the perturbation coefficients. -/
def cubicField (a : TiltRow) (d : Fin 6 → ℂ) (m n : ℂ → ℝ) (z : ℂ) : ℝ :=
  let e := expansion (evenCoeffs a d) z
  pairedCubic (m z) (n z) (translated a (d 0) z + e) (expansion (perturb a d 1) z - e)

theorem sectionCost_le_cubic {a : TiltRow} {d : Fin 6 → ℂ} {m n : ℂ → ℝ}
    (hm : ∀ᵐ z ∂gaussC, 0 < m z) (hn : ∀ᵐ z ∂gaussC, 0 < n z)
    (hi : Integrable (cubicField a d m n) gaussC) :
    sectionCost a d ≤ ∫ z, cubicField a d m n z ∂gaussC := by
  have hk (s : ℂ) : Integrable
      (fun z ↦ ‖translated a (d 0) z + expansion (perturb a d s) z‖) gaussC :=
    ((translated_int a (d 0)).add (expansion_int (perturb a d s))).norm
  rw [← signedCost_sum, signedCost, signedCost, ← integral_add (hk 1) (hk (-1))]
  refine integral_mono_ae ((hk 1).add (hk (-1))) hi ?_
  filter_upwards [hm, hn] with z hzm hzn
  let e := expansion (evenCoeffs a d) z
  let p := expansion (perturb a d 1) z
  let q := expansion (perturb a d (-1)) z
  let x := translated a (d 0) z
  have h : p+q = 2*e := by
    simp [p, q, e, expansion, evenCoeffs, perturb, Fin.sum_univ_six]
    ring
  change ‖x+p‖ + ‖x+q‖ ≤ pairedCubic (m z) (n z) (x+e) (p-e)
  have he := pairedCubic_upper hzm hzn (x+e) (p-e)
  rw [show x+e+(p-e) = x+p by ring, show x+e-(p-e) = x+q by linear_combination -h] at he
  exact he

end

end Grothe.LowerAnalytic.HalfTilt
