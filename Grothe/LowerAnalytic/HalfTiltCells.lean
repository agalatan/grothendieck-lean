import Grothe.LowerAnalytic.HalfTiltSpline
import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Piecewise affine corrections from a rational mesh

The checker traverses the cells from left to right, testing both
coordinates at every join. The proof constructs the function in the
opposite direction, starting with the constant zero tail. Prepending
a cell inserts only its left endpoint into the existing knot set.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Set

/-- An interval `[a,b]` and the prescribed values at its two ends. -/
structure AffineCell where
  a : ℚ
  b : ℚ
  y : ℚ
  z : ℚ
  deriving DecidableEq

def AffineCell.slope (c : AffineCell) : ℚ := (c.z - c.y) / (c.b - c.a)

noncomputable def AffineCell.line (c : AffineCell) (t : ℝ) : ℝ :=
  (c.y : ℝ) + (t - (c.a : ℝ)) * (c.slope : ℝ)

theorem AffineCell.line_left (c : AffineCell) : c.line c.a = (c.y : ℝ) := by
  simp [line]

theorem AffineCell.line_right (c : AffineCell) (h : c.a < c.b) :
    c.line c.b = (c.z : ℝ) := by
  have hp : (0 : ℝ) < (c.b : ℝ) - c.a := sub_pos.mpr (by exact_mod_cast h)
  unfold line slope
  push_cast
  field_simp
  ring

theorem AffineCell.line_mem (c : AffineCell) (h : c.a < c.b) (hy : c.z ≤ c.y)
    {t : ℝ} (ht : t ∈ Icc (c.a : ℝ) c.b) : c.line t ∈ Icc (c.z : ℝ) c.y := by
  have hs : (c.slope : ℝ) ≤ 0 := by
    have hh : c.slope ≤ 0 := div_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr hy)
      (sub_nonneg.mpr h.le)
    exact_mod_cast hh
  have hm : Antitone c.line := by
    intro x y hxy
    exact add_le_add le_rfl (mul_le_mul_of_nonpos_right (sub_le_sub hxy le_rfl) hs)
  exact ⟨(c.line_right h).symm.trans_le (hm ht.2), (hm ht.1).trans_eq c.line_left⟩

private theorem AffineCell.line_deriv (c : AffineCell) (t : ℝ) :
    HasDerivAt c.line (c.slope : ℝ) t := by
  have h := (((hasDerivAt_id' t).sub_const (c.a : ℝ)).mul_const (c.slope : ℝ)).const_add
    (c.y : ℝ)
  rw [one_mul] at h
  exact h

/-- The chain starts at `(a,y)`, ends at `(32,0)` and has positive widths. -/
def cellChain (a y : ℚ) : List AffineCell → Bool
  | [] => decide (a = 32 ∧ y = 0)
  | c :: cs => decide (a = c.a ∧ y = c.y ∧ c.a < c.b) && cellChain c.b c.z cs

/-- The extension is constant on the left. All joins are knots, and every
point to the right off the knots belongs to an open cell or the zero tail. -/
structure Interpolates (j : Correction) (a y : ℝ) (cs : List AffineCell) : Prop where
  start : a ∈ j.knots
  le_end : a ≤ 32
  ordered : ∀ c ∈ cs, a ≤ (c.a : ℝ)
  left : ∀ t, t ≤ a → j.J t = y ∧ j.J' t = 0
  knots : ∀ c ∈ cs, (c.a : ℝ) ∈ j.knots ∧ (c.b : ℝ) ∈ j.knots
  value : ∀ c ∈ cs, ∀ t ∈ Icc (c.a : ℝ) c.b, j.J t = c.line t
  slope : ∀ c ∈ cs, ∀ t ∈ Ioo (c.a : ℝ) c.b, j.J' t = (c.slope : ℝ)
  cover : ∀ t, a ≤ t → t ∉ j.knots → 32 ≤ t ∨
    ∃ c ∈ cs, t ∈ Ioo (c.a : ℝ) c.b ∧ j.J t = c.line t ∧ j.J' t = (c.slope : ℝ)
  measurable : Measurable j.J'
  bounded : ∃ K : ℝ, ∀ v, 0 ≤ v → |j.J' v| ≤ K

private theorem zero_tail : ∃ j : Correction, Interpolates j 32 0 [] := by
  let j : Correction := ⟨fun _ ↦ 0, fun _ ↦ 0, {32}, finite_singleton _, continuous_const,
    fun t _ ↦ hasDerivAt_const t 0, fun _ _ ↦ ⟨rfl, rfl⟩⟩
  exact ⟨j, ⟨rfl, le_rfl, by simp, fun _ _ ↦ ⟨rfl, rfl⟩, by simp, by simp, by simp,
    fun _ ht _ ↦ Or.inl ht, measurable_const, 0, fun _ _ ↦ le_of_eq (abs_zero)⟩⟩

private theorem prepend (c : AffineCell) (hab : c.a < c.b) {cs : List AffineCell}
    {j : Correction} (H : Interpolates j c.b c.z cs) :
    ∃ k : Correction, Interpolates k c.a c.y (c :: cs) := by
  have h : (c.a : ℝ) < c.b := by exact_mod_cast hab
  let f (t : ℝ) := if (c.b : ℝ) ≤ t then j.J t else c.line (max (c.a : ℝ) t)
  let g (t : ℝ) := if (c.b : ℝ) ≤ t then j.J' t else if t ≤ c.a then 0 else (c.slope : ℝ)
  have hc : Continuous f := by
    refine Continuous.if_le j.continuous (by unfold AffineCell.line; fun_prop)
      continuous_const continuous_id ?_
    intro t ht
    change (c.b : ℝ) = t at ht
    subst t
    rw [max_eq_right h.le, c.line_right hab, (H.left _ le_rfl).1]
  have hl (t : ℝ) (ht : t ≤ c.a) : f t = (c.y : ℝ) ∧ g t = 0 := by
    have hn := (ht.trans_lt h).not_ge
    simp only [f, g, ite_eq_right hn, ite_eq_left ht, max_eq_left ht, c.line_left, and_self]
  have hr (t : ℝ) (ht : (c.b : ℝ) ≤ t) : f t = j.J t ∧ g t = j.J' t := by
    simp only [f, g, ite_eq_left ht, and_self]
  have hv (t : ℝ) (ht : t ∈ Icc (c.a : ℝ) c.b) : f t = c.line t := by
    rcases ht.2.eq_or_lt with he | hb
    · subst t
      rw [(hr _ le_rfl).1, (H.left _ le_rfl).1, c.line_right hab]
    · unfold f
      rw [ite_eq_right hb.not_ge, max_eq_right ht.1]
  have hd (t : ℝ) (ht : t ∈ Ioo (c.a : ℝ) c.b) : g t = (c.slope : ℝ) := by
    unfold g
    rw [ite_eq_right ht.2.not_ge, ite_eq_right ht.1.not_ge]
  have hderiv (t : ℝ) (ht : t ∉ insert (c.a : ℝ) j.knots) : HasDerivAt f (g t) t := by
    obtain ⟨ha, hk⟩ := not_or.mp (show ¬(t = (c.a : ℝ) ∨ t ∈ j.knots) from ht)
    have hb : t ≠ (c.b : ℝ) := fun he ↦ hk (he.symm ▸ H.start)
    rcases lt_or_gt_of_ne ha with h₁ | h₁
    · rw [(hl _ h₁.le).2]
      refine (hasDerivAt_const t (c.y : ℝ)).congr_of_eventuallyEq ?_
      filter_upwards [Iio_mem_nhds h₁] with v hv'
      exact (hl v (le_of_lt hv')).1
    rcases lt_or_gt_of_ne hb with h₂ | h₂
    · rw [hd t ⟨h₁, h₂⟩]
      refine (c.line_deriv t).congr_of_eventuallyEq ?_
      filter_upwards [Ioo_mem_nhds h₁ h₂] with v hv'
      exact hv v ⟨hv'.1.le, hv'.2.le⟩
    · rw [(hr _ h₂.le).2]
      refine (j.deriv t hk).congr_of_eventuallyEq ?_
      filter_upwards [Ioi_mem_nhds h₂] with v hv'
      exact (hr v (le_of_lt hv')).1
  have hcut (t : ℝ) (ht : 32 ≤ t) : f t = 0 ∧ g t = 0 := by
    obtain ⟨hf, hg⟩ := hr t (H.le_end.trans ht)
    rw [hf, hg]
    exact j.cutoff _ ht
  let k : Correction := ⟨f, g, insert (c.a : ℝ) j.knots, j.finite.insert _, hc, hderiv, hcut⟩
  refine ⟨k, mem_insert _ _, h.le.trans H.le_end, ?_, hl, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro d hd'
    rcases List.mem_cons.mp hd' with rfl | hm
    · exact le_rfl
    · exact h.le.trans (H.ordered d hm)
  · intro d hd'
    rcases List.mem_cons.mp hd' with rfl | hm
    · exact ⟨mem_insert _ _, mem_insert_of_mem _ H.start⟩
    · exact ⟨mem_insert_of_mem _ (H.knots d hm).1, mem_insert_of_mem _ (H.knots d hm).2⟩
  · intro d hd' t ht
    rcases List.mem_cons.mp hd' with rfl | hm
    · exact hv t ht
    · exact (hr t ((H.ordered d hm).trans ht.1)).1.trans (H.value d hm t ht)
  · intro d hd' t ht
    rcases List.mem_cons.mp hd' with rfl | hm
    · exact hd t ht
    · exact (hr t ((H.ordered d hm).trans ht.1.le)).2.trans (H.slope d hm t ht)
  · intro t ht hk
    have ha : (c.a : ℝ) < t := ht.lt_of_ne (fun he ↦ hk (Or.inl he.symm))
    rcases lt_or_ge t (c.b : ℝ) with hb | hb
    · exact Or.inr ⟨c, List.mem_cons_self, ⟨ha, hb⟩, hv t ⟨ht, hb.le⟩, hd t ⟨ha, hb⟩⟩
    rcases H.cover t hb (fun he ↦ hk (Or.inr he)) with hu | ⟨d, hm, hdt, h₁, h₂⟩
    · exact Or.inl hu
    · exact Or.inr ⟨d, List.mem_cons_of_mem _ hm, hdt, (hr t hb).1.trans h₁, (hr t hb).2.trans h₂⟩
  · exact Measurable.ite (measurableSet_le measurable_const measurable_id) H.measurable
      (Measurable.ite (measurableSet_le measurable_id measurable_const) measurable_const measurable_const)
  · obtain ⟨K, hK⟩ := H.bounded
    refine ⟨max K |(c.slope : ℝ)|, fun v hv' ↦ ?_⟩
    change |g v| ≤ _
    unfold g
    split
    · exact (hK v hv').trans (le_max_left _ _)
    · split
      · rw [abs_zero]
        exact (abs_nonneg _).trans (le_max_right _ _)
      · exact le_max_right _ _

private theorem chain_interpolates {a y : ℚ} {cs : List AffineCell}
    (h : cellChain a y cs = true) : ∃ j : Correction, Interpolates j a y cs := by
  induction cs generalizing a y with
  | nil =>
    rw [cellChain, decide_eq_true_eq] at h
    obtain ⟨rfl, rfl⟩ := h
    simpa using zero_tail
  | cons c cs ih =>
    rw [cellChain, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨rfl, rfl, hab⟩, htail⟩ := h
    obtain ⟨j, hj⟩ := ih htail
    exact prepend c hab hj

/-- A finite rational mesh reaching `(32,0)` produces a continuous correction
with a bounded measurable derivative away from the listed knots. -/
theorem correction_of_cells {cs : List AffineCell} {y : ℚ} (h : cellChain 0 y cs = true) :
    ∃ j : Correction, Interpolates j 0 y cs := by
  simpa only [Rat.cast_zero] using chain_interpolates h

end Grothe.LowerAnalytic.HalfTilt
