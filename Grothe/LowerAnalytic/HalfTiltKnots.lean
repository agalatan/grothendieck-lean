import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# Integration across finitely many knots

Split the interval at any interior exceptional point. The two boundary
values cancel by continuity, and no derivative at the knot is needed.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Set

private theorem interval_finite_knots {F g : ℝ → ℝ} (hc : Continuous F)
    (hi : Integrable g) (s : Set ℝ) (hs : s.Finite) {a b : ℝ} (hab : a ≤ b)
    (hd : ∀ x ∈ Ioo a b, x ∉ s → HasDerivAt F (g x) x) :
    (∫ x in a..b, g x) = F b - F a := by
  induction s, hs using Set.Finite.induction_on generalizing a b with
  | empty =>
    exact intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hab hc.continuousOn
      (fun x hx ↦ hd x hx (notMem_empty x)) hi.intervalIntegrable
  | @insert c s _ _ ih =>
    have h (x : ℝ) (hx : x ∈ Ioo a b) (hne : x ≠ c) (hs : x ∉ s) :
        HasDerivAt F (g x) x :=
      hd x hx (by simp only [mem_insert_iff, not_or]; exact ⟨hne, hs⟩)
    by_cases hcut : c ∈ Ioo a b
    · have h₁ := ih hcut.1.le fun x hx ↦ h x ⟨hx.1, hx.2.trans hcut.2⟩ hx.2.ne
      have h₂ := ih hcut.2.le fun x hx ↦ h x ⟨hcut.1.trans hx.1, hx.2⟩ hx.1.ne'
      rw [← intervalIntegral.integral_add_adjacent_intervals
        (hi.intervalIntegrable (a := a) (b := c)) hi.intervalIntegrable, h₁, h₂]
      abel
    · exact ih hab fun x hx ↦ h x hx (fun he ↦ hcut (he ▸ hx))

/-- The derivative of a compactly supported continuous function integrates
to zero if it is integrable and agrees with `g` away from finitely many knots. -/
theorem integral_finite_knots {F g : ℝ → ℝ} (hc : Continuous F) (hi : Integrable g)
    (s : Set ℝ) (hs : s.Finite) (hd : ∀ x ∉ s, HasDerivAt F (g x) x)
    {R : ℝ} (hR : 0 < R) (hf : ∀ x : ℝ, R ≤ |x| → F x = 0)
    (hg : ∀ x : ℝ, R ≤ |x| → g x = 0) : (∫ x, g x) = 0 := by
  have hout (x : ℝ) (hx : x ∉ Ioc (-R) R) : g x = 0 := by
    refine hg x (le_of_not_gt fun h ↦ hx ?_)
    exact ⟨(abs_lt.mp h).1, (abs_lt.mp h).2.le⟩
  have hle : -R ≤ R := (neg_nonpos.mpr hR.le).trans hR.le
  rw [← setIntegral_eq_integral_of_forall_compl_eq_zero hout,
    ← intervalIntegral.integral_of_le hle,
    interval_finite_knots hc hi s hs hle (fun x _ ↦ hd x), hf R (le_abs_self _),
    hf (-R) (by rw [abs_neg]; exact le_abs_self _), sub_zero]

end Grothe.LowerAnalytic.HalfTilt
