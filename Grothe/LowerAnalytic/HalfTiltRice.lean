import Grothe.LowerAnalytic.HalfTiltAngular
import Grothe.LowerAnalytic.HalfTiltBridge
import Grothe.LowerAnalytic.HalfTiltConcave
import Grothe.LowerAnalytic.HalfTiltFormula
import Grothe.LowerAnalytic.HalfTiltSmallBall
import Grothe.LowerAnalytic.HalfTiltThree

/-!
# Concavity of the Gaussian benchmark in its noise variance

Real projection turns the absolute value into a maximum averaged over
the independent noise. For each fixed noise sample the small-ball
inequality for the visible polynomial gives concavity in the variance.
Consequently three scalar samples per distinct peak suffice.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

private theorem fixed_noise {l b : ℝ} (hl : 0 ≤ l - 2*b) (hb : 0 ≤ b) (w : ℂ) :
    ConcaveOn ℝ (Ici (0 : ℝ)) (fun v =>
      ∫ z, max |(Lf l b z).re| (√v * |w.re|) ∂gaussC) := by
  have hc := concave_max_sqrt (lf_re_int l b)
    (Complex.continuous_re.comp (continuous_Lf l b)).abs.measurable
    (fun hs hst => small_ball_scale hl hb hs hst)
  refine ⟨convex_Ici _, ?_⟩
  intro x hx y hy a c ha hc' hac
  change 0 ≤ x at hx
  change 0 ≤ y at hy
  have hz : 0 ≤ a*x + c*y := by positivity
  have h := hc.2 (show x * w.re^2 ∈ Ici (0 : ℝ) from mul_nonneg hx (sq_nonneg _))
    (show y * w.re^2 ∈ Ici (0 : ℝ) from mul_nonneg hy (sq_nonneg _)) ha hc' hac
  simp only [smul_eq_mul] at h ⊢
  rw [show a * (x * w.re^2) + c * (y * w.re^2) = (a*x + c*y) * w.re^2 by ring,
    Real.sqrt_mul hx, Real.sqrt_mul hy, Real.sqrt_mul hz, Real.sqrt_sq_eq_abs] at h
  exact h

/-- Concavity on the closed half-line, including zero variance. -/
theorem rice_concave {l b : ℝ} (hl : 0 ≤ l - 2*b) (hb : 0 ≤ b) :
    ConcaveOn ℝ (Ici (0 : ℝ)) (rice l b) := by
  refine ⟨convex_Ici _, ?_⟩
  intro x hx y hy a c ha hc hac
  have hi := (rice_angular_integrable l b x).const_mul a
  have hj := (rice_angular_integrable l b y).const_mul c
  have h := integral_mono (hi.add hj) (rice_angular_integrable l b (a*x + c*y))
    (fun w => (fixed_noise hl hb w).2 hx hy ha hc hac)
  rw [integral_add' hi hj, integral_const_mul, integral_const_mul] at h
  simp only [smul_eq_mul, rice_angular]
  linarith only [mul_le_mul_of_nonneg_left h Real.pi_pos.le]

/-- Only one complex Gaussian remains. The integrand is an elementary
nonnegative function at all the parameters in the certificate. -/
noncomputable def sample (l b v : ℝ) : ℝ :=
  √π * ∫ z, planeScore (l-2*b) b (√v) z ∂gaussC

/-- Every input here is an estimate on a finite list of scalar integrals.
There is no derivative or continuum of variances in these hypotheses. -/
structure RiceSamples : Prop where
  sphere : ∀ j ∈ gridTrials, sample 0.8129036 0.1346442 ((j.w : ℝ)^2) ≤ (j.B : ℝ)
  peaks : ∀ b ∈ bands.drop 12, Sampled b (sample b.baseLinear b.baseCubic)
  endpoint : ∀ b ∈ bands.drop 12, 1 < b.stretch →
    sample b.baseLinear b.baseCubic b.energy -
      (b.scale : ℝ)/(7519/10000)*b.energy ≤ riceEndpoint

private theorem profile_signs :
    (bands.drop 12).all (fun b => decide
      (0 ≤ b.baseLinear - 2*b.baseCubic ∧ 0 ≤ b.baseCubic ∧
       0 < b.step ∧ b.step < b.tangent.x)) = true := by decide +kernel

theorem prices_of_samples (h : RiceSamples) : RicePrices := by
  constructor
  · intro j hj
    have hw := (gridTrial_range hj).1
    rw [rice_plane (by norm_num) (by norm_num) (by positivity)]
    exact h.sphere j hj
  intro b hb
  obtain ⟨hl, hβ, hs, hx⟩ := of_decide_eq_true (List.all_eq_true.mp profile_signs b hb)
  have hl' := Rat.cast_le (K := ℝ) |>.mpr hl
  push_cast at hl'
  have hβ' : (0 : ℝ) ≤ b.baseCubic := by exact_mod_cast hβ
  have hs' : (0 : ℝ) < b.step := by exact_mod_cast hs
  have hx' : (b.step : ℝ) < b.tangent.x := by exact_mod_cast hx
  have hp := hs'.trans hx'
  have he (v : ℝ) (hv : 0 < v) :
      rice b.baseLinear b.baseCubic v = sample b.baseLinear b.baseCubic v :=
    rice_plane hl' hβ' hv
  refine tangent_of_samples hb (rice_concave hl' hβ') ?_ ?_
  · have H := h.peaks b hb
    unfold Sampled at H ⊢
    obtain ⟨h₁, h₂, h₃, h₄⟩ := H
    constructor
    · rw [he _ (sub_pos.mpr hx'), he _ hp]
      exact h₁
    · rw [he _ (add_pos hp hs'), he _ hp]
      exact h₂
    · rw [he _ hp, he _ (sub_pos.mpr hx')]
      exact h₃
    · rw [he _ hp, he _ (add_pos hp hs')]
      exact h₄
  · rw [he _ (energy_pos hb)]
    exact h.endpoint b hb

end Grothe.LowerAnalytic.HalfTilt
