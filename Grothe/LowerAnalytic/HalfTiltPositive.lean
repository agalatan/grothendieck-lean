import Grothe.LowerAnalytic.HalfTiltAngular

/-!
# A positive integrand for Rice prices

After integrating out the independent perturbation the only remaining
measure is the law of the visible complex Gaussian. The integrand is
a polynomial times one exponential, with no special-function values.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

noncomputable section

def planeScore (a b r : ℝ) (z : ℂ) : ℝ :=
  (r + (a + b * (Complex.normSq z + 1)) * (a + b * (Complex.normSq z + 2*z.re^2)) / r) *
    exp (-((z.re * (a + b * Complex.normSq z) / r)^2))

theorem planeScore_nonneg {a b r : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hr : 0 < r) (z : ℂ) :
    0 ≤ planeScore a b r z := by
  have ht := Complex.normSq_nonneg z
  unfold planeScore
  positivity

theorem planeScore_int {a b r : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hr : 0 < r) :
    Integrable (planeScore a b r) gaussC := by
  apply integrable_gaussC_of_bound _ (by unfold planeScore; fun_prop)
    (r + (a+b)*a/r) ((4*a*b + 3*b^2)/r) (3*b^2/r) 0
  intro z
  rw [abs_of_nonneg (planeScore_nonneg ha hb hr z)]
  have ht := Complex.normSq_nonneg z
  have hx : z.re^2 ≤ Complex.normSq z := by
    rw [Complex.normSq_apply]
    nlinarith only [sq_nonneg z.im]
  unfold planeScore
  refine (mul_le_of_le_one_right (by positivity) (Real.exp_le_one_iff.mpr (by
    exact neg_nonpos.mpr (sq_nonneg _)))).trans ?_
  calc
    _ ≤ r + (a + b * (Complex.normSq z + 1)) *
        (a + b * (Complex.normSq z + 2*Complex.normSq z)) / r := by gcongr
    _ = _ := by ring

/-- Average the maximum first in the independent noise variable. -/
theorem noise_first (l b v : ℝ) :
    rice l b v = π * ∫ z, ∫ w, max |(Lf l b z).re| (√v * |w.re|) ∂gaussC ∂gaussC := by
  have hi : Integrable (fun p : ℂ × ℂ => max |(Lf l b p.1).re| (√v * |p.2.re|))
      (gaussC.prod gaussC) :=
    ((lf_re_int l b).comp_fst gaussC).sup
      ((integrable_id.re.abs.const_mul (√v)).comp_snd gaussC)
  rw [rice_angular]
  congr 1
  exact (integral_integral_swap (f := fun z w : ℂ => max |(Lf l b z).re| (√v * |w.re|)) hi).symm

end

end Grothe.LowerAnalytic.HalfTilt
