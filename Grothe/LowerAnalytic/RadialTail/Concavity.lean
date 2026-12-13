import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.Analysis.Convex.Function
import Mathlib.Tactic.Ring

/-!
# Concavity after averaging an angular response in the squared radius

The visible squared radius A has a concave distribution function. For an
antitone k the superlevel sets of k(A/s) are initial intervals in A. The
layer cake formula therefore transfers concavity to the mean in s.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Set

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {A : Ω → ℝ} {k : ℝ → ℝ}

def mass (μ : Measure Ω) (A : Ω → ℝ) (s : ℝ) : ℝ := μ.real {x | A x ≤ s}

def layer (μ : Measure Ω) (A : Ω → ℝ) (k : ℝ → ℝ) (s t : ℝ) : ℝ :=
  μ.real {x | t ≤ k (A x / s)}

private theorem layer_int (μ : Measure Ω) [IsProbabilityMeasure μ]
    (A : Ω → ℝ) (k : ℝ → ℝ) (s : ℝ) : IntegrableOn (layer μ A k s) (Ioc 0 1) := by
  have ha : Antitone (layer μ A k s) := by
    intro t u h
    exact measureReal_mono (fun _ hx ↦ h.trans hx)
  have hc : IntegrableOn (fun _ : ℝ ↦ (1:ℝ)) (Ioc 0 1) :=
    integrableOn_const (by simp : volume (Ioc (0:ℝ) 1) ≠ ⊤)
  refine hc.mono' ha.measurable.aestronglyMeasurable (Filter.Eventually.of_forall fun x ↦ ?_)
  rw [layer, Real.norm_eq_abs, abs_of_nonneg measureReal_nonneg]
  exact measureReal_le_one

omit [IsProbabilityMeasure μ] in
private theorem layer_eq (hA : ∀ᵐ x ∂μ, 0 < A x)
    (hn : ∀ r : ℝ, ∀ᵐ x ∂μ, A x ≠ r) (hk : Antitone k) (t : ℝ) :
    (∃ q : ℝ, 0 < q ∧ ∀ s : ℝ, 0 < s → layer μ A k s t = mass μ A (q*s)) ∨
    (∃ c : ℝ, ∀ s : ℝ, 0 < s → layer μ A k s t = c) := by
  let D := {y : ℝ | 0 < y ∧ t ≤ k y}
  by_cases hd : D.Nonempty
  · by_cases hb : BddAbove D
    · obtain ⟨z,hz⟩ := hd
      have hq : 0 < sSup D := hz.1.trans_le (le_csSup hb hz)
      refine Or.inl ⟨sSup D, hq, fun s hs ↦ measureReal_congr ?_⟩
      filter_upwards [hA, hn (sSup D*s)] with x hx hne
      refine ⟨fun h ↦ (div_le_iff₀ hs).mp (le_csSup hb (show A x/s ∈ D from
        ⟨div_pos hx hs,h⟩)), fun h ↦ ?_⟩
      have hh := (div_lt_iff₀ hs).mpr (lt_of_le_of_ne h hne)
      obtain ⟨y,hy,hxy⟩ := exists_lt_of_lt_csSup (show D.Nonempty from ⟨z,hz⟩) hh
      exact hy.2.trans (hk hxy.le)
    · refine Or.inr ⟨μ.real Set.univ, fun s _ ↦ measureReal_congr ?_⟩
      filter_upwards with x
      obtain ⟨y,hy,hxy⟩ := not_bddAbove_iff.mp hb (A x/s)
      exact ⟨fun _ ↦ trivial, fun _ ↦ hy.2.trans (hk hxy.le)⟩
  · refine Or.inr ⟨μ.real ∅, fun s hs ↦ measureReal_congr ?_⟩
    filter_upwards [hA] with x hx
    exact ⟨fun h ↦ hd ⟨A x/s, div_pos hx hs, h⟩, fun h ↦ False.elim h⟩

private theorem layer_cake (hm : Measurable A) (hk : Antitone k)
    (hk' : ∀ y, k y ∈ Icc 0 1) (μ : Measure Ω) [IsProbabilityMeasure μ] (s : ℝ) :
    (∫ x, k (A x/s) ∂μ) = ∫ t in Ioc (0:ℝ) 1, layer μ A k s t := by
  have hi : Integrable (fun x ↦ k (A x/s)) μ := by
    refine (integrable_const (1:ℝ)).mono'
      (hk.measurable.comp (hm.div_const s)).aestronglyMeasurable ?_
    refine Filter.Eventually.of_forall fun x ↦ ?_
    rw [Real.norm_eq_abs, abs_of_nonneg (hk' _).1]
    exact (hk' _).2
  exact hi.integral_eq_integral_Ioc_meas_le (Filter.Eventually.of_forall fun _ ↦ (hk' _).1)
    (Filter.Eventually.of_forall fun _ ↦ (hk' _).2)

theorem concave_mean (hA : ∀ᵐ x ∂μ, 0 < A x) (hm : Measurable A)
    (hn : ∀ r : ℝ, ∀ᵐ x ∂μ, A x ≠ r)
    (hc : ConcaveOn ℝ (Ioi 0) (mass μ A)) (hk : Antitone k) (hk' : ∀ y, k y ∈ Icc 0 1) :
    ConcaveOn ℝ (Ioi 0) (fun s : ℝ ↦ ∫ x, k (A x/s) ∂μ) := by
  refine ⟨convex_Ioi _, ?_⟩
  intro l hl u hu a b ha hb he
  have hs : 0 < a*l+b*u := (convex_Ioi (0:ℝ)) hl hu ha hb he
  simp only [smul_eq_mul, layer_cake hm hk hk']
  rw [← integral_const_mul, ← integral_const_mul, ← integral_add
    ((layer_int μ A k l).const_mul a) ((layer_int μ A k u).const_mul b)]
  apply setIntegral_mono_on (((layer_int μ A k l).const_mul a).add
    ((layer_int μ A k u).const_mul b)) (layer_int μ A k _) measurableSet_Ioc
  intro t _
  change a * layer μ A k l t + b * layer μ A k u t ≤ layer μ A k (a*l+b*u) t
  rcases layer_eq hA hn hk t with ⟨q,hq,h⟩ | ⟨c,h⟩
  · rw [h _ hl, h _ hu, h _ hs, show q*(a*l+b*u) = a*(q*l)+b*(q*u) by ring]
    exact hc.2 (mul_pos hq hl) (mul_pos hq hu) ha hb he
  · rw [h _ hl, h _ hu, h _ hs, ← add_mul, he, one_mul]

end Grothe.LowerAnalytic.RadialTail.Angle
