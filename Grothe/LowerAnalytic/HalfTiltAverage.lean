import Grothe.LowerAnalytic.HalfTiltFamily
import Grothe.LowerAnalytic.HalfTiltCorrection

/-!
# Accounting for all six components of a cubic

The off-diagonal entry between a centered quadratic and the constant
vanishes on integration. All other terms are norms. This is the step
that permits a different quadratic form in the one-coordinate estimate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

def TiltRow.penalty (a : TiltRow) : ℝ := (a.iso : ℝ) * (1 + (a.ρ : ℝ)^2)
def TiltRow.cross (a : TiltRow) : ℝ := 2 * ((a.coupling : ℝ) - a.price * (a.α : ℝ))

def evenLinear (a : TiltRow) (d : Fin 6 → ℂ) : ℂ :=
  d 1 + ((a.ρ : ℝ) : ℂ) * conj (d 2)

def allowance (a : TiltRow) (d : Fin 6 → ℂ) : ℝ :=
  (a.price : ℝ) * ((∑ j, ‖d j‖^2) - ‖d 0‖^2) -
  (‖evenLinear a d‖^2 / 4 + (a.α : ℝ)^2 * ‖d 4‖^2) -
  a.penalty * (‖d 1‖^2 + ‖d 2‖^2) + a.cross * hre (d 3) (d 4)

variable {n : ℕ}

abbrev atPoint (r : Fin 6 → L2G n) (y : Fin (n+n) → ℝ) (j : Fin 6) : ℂ := r j y

private lemma isq (u : L2G n) : Integrable (fun y => ‖u y‖^2) (stdGaussian (n+n)) := by
  simpa only [hre_self] using integrable_hre u u

private lemma lin_sq (a : TiltRow) (r : Fin 6 → L2G n) :
    Integrable (fun y => ‖evenLinear a (atPoint r y)‖^2) (stdGaussian (n+n)) ∧
    (∫ y, ‖evenLinear a (atPoint r y)‖^2 ∂(stdGaussian (n+n))) =
      ‖r 1 + ((a.ρ : ℝ) : ℂ) • conjL (r 2)‖^2 := by
  let c := ((a.ρ : ℝ) : ℂ)
  let u := r 1 + c • conjL (r 2)
  have he : (fun y => ‖u y‖^2) =ᵐ[stdGaussian (n+n)] fun y => ‖evenLinear a (atPoint r y)‖^2 := by
    filter_upwards [Lp.coeFn_add (r 1) (c • conjL (r 2)), Lp.coeFn_smul c (conjL (r 2)),
      conjL_ae (r 2)] with y h h' hc
    unfold u
    rw [h, Pi.add_apply, h', Pi.smul_apply, hc]
    rfl
  exact ⟨(isq u).congr he, (integral_congr_ae he).symm.trans (norm_sq_eq_integral u).symm⟩

set_option maxHeartbeats 800000 in
theorem allowance_integral (a : TiltRow) {r : Fin 6 → L2G n} (hr : ∀ j, r j ∈ Kspace n j) :
    Integrable (fun y => allowance a (atPoint r y)) (stdGaussian (n+n)) ∧
    (∫ y, allowance a (atPoint r y) ∂(stdGaussian (n+n))) =
      (a.price : ℝ) * (‖∑ j, T n j (r j)‖^2 - ‖r 0‖^2) -
      ‖correction a.ρ a.α r‖^2 - a.penalty * (‖r 1‖^2 + ‖r 2‖^2) := by
  have ho : inner ℂ (r 3) (r 4) = 0 := by
    have h := K4_le_K3_orth (hr 4)
    rw [Submodule.mem_orthogonal] at h
    exact h _ (hr 3)
  obtain ⟨hi, he⟩ := lin_sq a r
  have hs : Integrable (fun y => ∑ j, ‖r j y‖^2) (stdGaussian (n+n)) :=
    integrable_finsetSum _ fun j _ => isq (r j)
  have h₁ := (hs.sub' (isq (r 0))).const_mul (a.price : ℝ)
  have h₂ : Integrable (fun y => ‖evenLinear a (atPoint r y)‖^2 / 4 +
      (a.α : ℝ)^2 * ‖r 4 y‖^2) (stdGaussian (n+n)) :=
    (hi.div_const 4).add ((isq (r 4)).const_mul _)
  have h₃ : Integrable (fun y => a.penalty * (‖r 1 y‖^2 + ‖r 2 y‖^2))
      (stdGaussian (n+n)) := ((isq (r 1)).add (isq (r 2))).const_mul a.penalty
  have h₄ := (integrable_hre (r 3) (r 4)).const_mul a.cross
  refine ⟨(((h₁.sub h₂).sub h₃).add h₄), ?_⟩
  unfold allowance
  rw [integral_add ((h₁.sub' h₂).sub' h₃) h₄, integral_sub (h₁.sub' h₂) h₃, integral_sub h₁ h₂,
    integral_add (hi.div_const 4) ((isq (r 4)).const_mul ((a.α : ℝ)^2)), integral_div, he]
  simp only [integral_const_mul, integral_sub hs (isq (r 0)),
    integral_add (isq (r 1)) (isq (r 2)), integral_finsetSum _ (fun j _ => isq (r j)),
    ← norm_sq_eq_integral, ← re_inner_eq_integral, ho, Complex.zero_re, mul_zero, add_zero,
    norm_sq_sum_T, norm_sq_correction]

end

end Grothe.LowerAnalytic.HalfTilt
