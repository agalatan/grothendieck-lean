import Grothe.LowerAnalytic.BufferedCubicRadius
import Grothe.LowerAnalytic.RadialGame.Conditional

/-!
# Projection estimate from the conditional representation of the cubic

This is the reduction in §2 of the radial argument. A proof for an actual
cubic decomposition must still identify the real conditional coefficient,
the shared and independent Gaussian integrals, and the three Hilbert-space
identities in `projection_of_model`. No inequality on those fields is assumed.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory MvPolynomial Real Grothe.Lower HalfTilt

noncomputable section

variable {n m d : ℕ} {h k Z V : L2G n} {r : ℝ}
  {F : MvPolynomial (Fin m) ℝ} {X : (Fin m → ℝ) → ℝ}

/-- The shared trial minus its independent Gaussian version, expressed
in terms of the intercept X and slope F in a single real coordinate. -/
def ConditionalModel (Z V : L2G n) (r : ℝ) (X : (Fin m → ℝ) → ℝ)
    (F : MvPolynomial (Fin m) ℝ) : Prop :=
  trialModuli ((r : ℂ) • Z) V / 2 -
    (∫ y, ∫ z : ℂ, ‖V y + (r : ℂ) * z‖ ∂gaussC ∂stdGaussian (n+n)) =
      ∫ y, increment (X y) r (eval y F) ∂stdGaussian m

/-- Test the two phases with the same cubic. The variance penalty uses
only the real slope of the conditional representation. -/
theorem shared_trial (hf : h+k ∈ Unimod (stdGaussian (n+n)))
    (hg : h-k ∈ Unimod (stdGaussian (n+n))) (hr : 0 < r)
    (hV : V ∈ H21 n) (hX : Integrable X (stdGaussian m)) (hd : 0 < d)
    (hF : Janson.WienerChaos d F) (hm : ConditionalModel Z V r X F) :
    2 * (r * (inner ℂ Z h).re + (inner ℂ V k).re) ≤
      π/4 + r^2 + ‖V‖^2 + 2 * (0.142 * gaussE m (F^2)/r + 0.00208*r) := by
  have ht := HalfTilt.moduli_le hf hg ((r : ℂ) • Z) V
  rw [inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul] at ht
  have hs := conditional_shift hX hd hF hr
  unfold ConditionalModel at hm
  rw [← hm] at hs
  have hb := buffered_norm_H21_le_sqrt_pi_div_two n hV r
  have hp := sq_nonneg (√π/2 - √(‖V‖^2+r^2))
  linarith only [ht, hs, hb, hp, sq_sqrt pi_pos.le, sq_sqrt (by positivity : 0 ≤ ‖V‖^2+r^2)]

def realWeight (r : ℝ) := r/(r+2*0.142)
def pureWeight (r : ℝ) := r/(r+0.142)
def linearWeight (r : ℝ) := r/(3*r+2*0.142)

/-- In the visible decomposition M is the combined energy of the remote
cubic and the imaginary Hermitian part. A and B are the energies of the real
Hermitian and holomorphic quadratics, and J is the squared norm of L − √2 M₁.
Only exact identities for the test cubic and its slope are needed here. -/
theorem projection_of_model (hf : h+k ∈ Unimod (stdGaussian (n+n)))
    (hg : h-k ∈ Unimod (stdGaussian (n+n))) (hr : 0 < r)
    (hV : V ∈ H21 n) (hX : Integrable X (stdGaussian m))
    (hF : Janson.WienerChaos 2 F) (hm : ConditionalModel Z V r X F)
    {M A B J : ℝ}
    (hpair : (inner ℂ V k).re =
      M + realWeight r * A + pureWeight r * B + linearWeight r * J)
    (hnorm : ‖V‖^2 =
      M + realWeight r ^ 2 * A + pureWeight r ^ 2 * B + 3 * linearWeight r ^ 2 * J)
    (hvar : gaussE m (F^2) =
      realWeight r ^ 2 * A + pureWeight r ^ 2 * B/2 + linearWeight r ^ 2 * J) :
    M + realWeight r * A + pureWeight r * B + linearWeight r * J ≤
      π/4 + r^2 - 2*r*(inner ℂ Z h).re + 2*0.00208*r := by
  have ht := shared_trial hf hg hr hV hX (by decide : 0 < 2) hF hm
  rw [hpair, hnorm, hvar] at ht
  have h₁ : (r+2*0.142)*realWeight r = r := by
    unfold realWeight
    exact mul_div_cancel₀ _ (by positivity)
  have h₂ : (r+0.142)*pureWeight r = r := by
    unfold pureWeight
    exact mul_div_cancel₀ _ (by positivity)
  have h₃ : (3*r+2*0.142)*linearWeight r = r := by
    unfold linearWeight
    exact mul_div_cancel₀ _ (by positivity)
  apply le_of_mul_le_mul_left _ hr
  have hu := mul_le_mul_of_nonneg_left ht hr.le
  have cancel (x y : ℝ) :
      r * (x + 2 * (y / r + 0.00208*r)) = r*x + 2 * (y+0.00208*r^2) := by
    field_simp
  rw [cancel] at hu
  linarith only [hu, congrArg (fun z ↦ realWeight r*A*z) h₁,
    congrArg (fun z ↦ pureWeight r*B*z) h₂, congrArg (fun z ↦ linearWeight r*J*z) h₃]

end

end Grothe.LowerAnalytic.RadialGame
