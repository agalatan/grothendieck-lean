import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Comparing two Gaussian densities

The difference of the densities at fixed spatial coordinate is a difference
of two exponentials. After multiplying each logarithm by its variance the
spatial terms cancel exactly. Concavity of the logarithm then gives a bound
uniform in the spatial coordinate.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open Real Set

noncomputable section

private def gap (u : ℝ) :=
  (3 + 2*u)*log (1+u) - (3 - 2*u)*log (1-u) - 6*u

private lemma gap_deriv {u : ℝ} (hu : 0 ≤ u) (hv : u < 1) :
    HasDerivAt gap (2*(log ((1+u)*(1-u)) - (1-((1+u)*(1-u))⁻¹))) u := by
  have ha : 0 < 1+u := by linarith
  have hb : 0 < 1-u := by linarith
  have hi := hasDerivAt_id' u
  have h₁ := ((hi.const_mul 2).const_add 3).mul ((hi.const_add 1).log ha.ne')
  have h₂ := ((hi.const_mul 2).const_sub 3).mul ((hi.const_sub 1).log hb.ne')
  convert (h₁.sub h₂).sub (hi.const_mul 6) using 1
  · rfl
  rw [Real.log_mul ha.ne' hb.ne']
  field_simp
  ring

private lemma gap_nonneg {u : ℝ} (hu : 0 ≤ u) (hv : u < 1) : 0 ≤ gap u := by
  have hd (x : ℝ) (hx : x ∈ Icc 0 u) := gap_deriv hx.1 (hx.2.trans_lt hv)
  have hm : MonotoneOn gap (Icc 0 u) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 u)
      (fun x hx ↦ (hd x hx).continuousAt.continuousWithinAt)
      (fun x hx ↦ (hd x (interior_subset hx)).differentiableAt.differentiableWithinAt) ?_
    intro x hx
    have h : x ∈ Icc 0 u := interior_subset hx
    rw [(hd x h).deriv]
    have h₁ : 0 < 1+x := by linarith [h.1]
    have h₂ : 0 < 1-x := by linarith [h.2]
    exact mul_nonneg (by norm_num)
      (sub_nonneg.mpr (one_sub_inv_le_log_of_pos (mul_pos h₁ h₂)))
  have hz : gap 0 = 0 := by simp [gap]
  exact hz ▸ hm (left_mem_Icc.mpr hu) (right_mem_Icc.mpr hu) hu

private lemma log_support {p q : ℝ} (hp : 0 < p) (hq : 0 < q) :
    p*(log q - log p) ≤ q-p := by
  have h := log_le_sub_one_of_pos (div_pos hq hp)
  rw [log_div hq.ne' hp.ne'] at h
  have h' := mul_le_mul_of_nonneg_left h hp.le
  rwa [mul_sub p (q/p), mul_div_cancel₀ _ hp.ne', mul_one] at h'

private lemma difference {a b p q c : ℝ} (hb : 0 < b) (hab : b ≤ a)
    (hp : 0 < p) (hq : 0 < q) (hc : 0 < c)
    (h : a*log p - b*log q ≤ (a-b)*log c) :
    a*p - b*q ≤ (a-b)*c := by
  linarith only [mul_le_mul_of_nonneg_left h hp.le,
    mul_le_mul_of_nonneg_left (log_support hp hq) hb.le,
    mul_le_mul_of_nonneg_left (log_support hp hc) (sub_nonneg.mpr hab)]

private def profile (z a : ℝ) := exp (-z/a) / √a / a

private lemma profile_log (z : ℝ) {a : ℝ} (ha : 0 < a) :
    a*log (profile z a) = -z - 3/2 * a * log a := by
  rw [profile, log_div (by positivity) ha.ne', log_div (by positivity) (by positivity),
    log_exp, Real.log_sqrt ha.le]
  field_simp
  ring

/-- Uniform in the exponent. The factor at u = 0 is sharp in the limit. -/
theorem density_difference (z : ℝ) {u : ℝ} (hu : 0 ≤ u) (hv : u < 1) :
    exp (-z/(1+u)) / √(1+u) - exp (-z/(1-u)) / √(1-u) ≤
      2*u * (exp (-(3/2)) / √(√((1+u)*(1-u)))) := by
  have ha : 0 < 1+u := by linarith
  have hb : 0 < 1-u := by linarith
  let c := exp (-(3/2)) / √(√((1+u)*(1-u)))
  have hl : log c = -(3/2) - (log (1+u) + log (1-u))/4 := by
    unfold c
    rw [log_div (by positivity) (by positivity), log_exp,
      Real.log_sqrt (by positivity), Real.log_sqrt (by positivity), log_mul ha.ne' hb.ne']
    ring
  have hh : (1+u)*log (profile z (1+u)) - (1-u)*log (profile z (1-u)) ≤
      ((1+u)-(1-u))*log c := by
    rw [profile_log z ha, profile_log z hb, hl]
    have hg := gap_nonneg hu hv
    unfold gap at hg
    linarith only [hg]
  have h := difference hb (by linarith) (by unfold profile; positivity)
    (by unfold profile; positivity) (by unfold c; positivity) hh
  rw [profile, profile, mul_div_cancel₀ _ ha.ne', mul_div_cancel₀ _ hb.ne',
    show 1+u-(1-u)=2*u by ring] at h
  exact h

end

end Grothe.LowerAnalytic.RadialGame
