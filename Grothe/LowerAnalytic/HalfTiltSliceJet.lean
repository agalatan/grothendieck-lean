import Grothe.LowerAnalytic.HalfTiltSliceBox
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# The nonsingular divided difference in the angular kernel

Its integral representation makes monotonicity and the endpoint
value immediate. At positive abscissae a primitive gives the formula
used by the rational table.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real MeasureTheory

noncomputable def sliceJet (t : ℝ) : ℝ :=
  ∫ x in (0 : ℝ)..1, x * exp (-(t*x))

theorem sliceJet_anti : Antitone sliceJet := by
  intro t u h
  apply intervalIntegral.integral_mono_on zero_le_one
    (Continuous.intervalIntegrable (by fun_prop) _ _)
    (Continuous.intervalIntegrable (by fun_prop) _ _)
  intro x hx
  exact mul_le_mul_of_nonneg_left (exp_le_exp.mpr
    (neg_le_neg (mul_le_mul_of_nonneg_right h hx.1))) hx.1

theorem sliceJet_nonneg (t : ℝ) : 0 ≤ sliceJet t :=
  intervalIntegral.integral_nonneg zero_le_one fun _ hx =>
    mul_nonneg hx.1 (exp_pos _).le

theorem sliceJet_zero : sliceJet 0 = 1/2 := by
  simp [sliceJet, integral_id]

theorem sliceJet_eq {t : ℝ} (ht : t ≠ 0) :
    sliceJet t = (1 - (1+t)*exp (-t))/t^2 := by
  let F (x : ℝ) := -((1+t*x)*exp (-(t*x)))/t^2
  have hd (x : ℝ) : HasDerivAt F (x * exp (-(t*x))) x := by
    have h := (hasDerivAt_id' x).const_mul t
    convert! (((h.const_add 1).mul h.neg.exp).neg.div_const (t^2)) using 1
    simp only [Pi.neg_apply]
    field_simp
    ring
  unfold sliceJet
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hd x)
    (Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp only [F, mul_one, mul_zero, add_zero, neg_zero, exp_zero]
  ring

namespace SliceBox

def jetAt (t : ℚ) : SliceBox :=
  if t = 0 then pt (1/2) else
    (pt 1 - pt (1+t) * (pt t).expRange) * pt (1/t^2)

def jetRange (s : SliceBox) : SliceBox :=
  ⟨(jetAt s.hi).lo, (jetAt s.lo).hi⟩

theorem jetAt_has {t : ℚ} (ht : 0 ≤ t) : (jetAt t).Has (sliceJet t) := by
  unfold jetAt
  split
  next h =>
    subst t
    simpa only [Rat.cast_zero, Rat.cast_div, Rat.cast_one, Rat.cast_ofNat, sliceJet_zero]
      using point (1/2)
  next h =>
    have he := ((point 1).sub ((point (1+t)).mul ((point t).expRange ht))).mul (point (1/t^2))
    rw [sliceJet_eq (by exact_mod_cast h : (t : ℝ) ≠ 0)]
    simpa only [Rat.cast_div, Rat.cast_add, Rat.cast_one, Rat.cast_pow, mul_one_div] using he

theorem Has.jetRange {s : SliceBox} {x : ℝ} (h : s.Has x) (hs : 0 ≤ s.lo) :
    s.jetRange.Has (sliceJet x) := by
  have ht : s.lo ≤ s.hi := by exact_mod_cast h.1.trans h.2
  exact ⟨(jetAt_has (hs.trans ht)).1.trans (sliceJet_anti h.2),
    (sliceJet_anti h.1).trans (jetAt_has hs).2⟩

end SliceBox

end Grothe.LowerAnalytic.HalfTilt
