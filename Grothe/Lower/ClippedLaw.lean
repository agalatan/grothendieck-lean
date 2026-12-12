-- Grothe/Lower/ClippedLaw.lean
import Grothe.Lower.ClippedData
import Grothe.Lower.SteinProfile

/-!
# Three expectation bounds for the conjugate of squared norm on the unit disk

The maximizing radius is min(t,1) for t ≥ 0. The checker uses the hundred
chords of the quadratic on [0,1] and the exact affine tail.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory
namespace Grothe.Lower.Clipped

noncomputable def phi (t : ℝ) : ℝ := 2 * t * min t 1 - min t 1 ^ 2

/-- The support inequality, including both sides of the clipping point. -/
theorem le_phi (t q : ℝ) (hq : q ≤ 1) : 2 * t * q - q^2 ≤ phi t := by
  rcases le_total t 1 with ht | ht
  · rw [phi, min_eq_left ht]
    nlinarith only [sq_nonneg (t - q)]
  · rw [phi, min_eq_right ht]
    nlinarith only [sq_nonneg (1 - q), mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr hq)]

def grid : List (ℚ × ℚ) :=
  -- The sweep must pass the last test knot before entering its tail.
  ((List.range 101).map fun i => let t : ℚ := i / 100; (t, t^2)) ++ [(160,319)]

theorem caps : CapsHold phi grid 2 := by
  constructor
  · refine ⟨convex_Ici _, ?_⟩
    intro x _ y _ a b ha hb hab
    simp only [smul_eq_mul]
    let q := min (a*x + b*y) 1
    have hq : q ≤ 1 := min_le_right _ _
    calc
      phi (a*x+b*y) = a*(2*x*q-q^2) + b*(2*y*q-q^2) := by
        change 2 * (a*x+b*y) * q - q^2 = _
        linear_combination q^2 * hab
      _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left (le_phi x q hq) ha)
        (mul_le_mul_of_nonneg_left (le_phi y q hq) hb)
  · intro p hp
    rcases List.mem_append.mp hp with hp | hp
    · obtain ⟨i, _, rfl⟩ := List.mem_map.mp hp
      dsimp only
      rw [Rat.cast_pow, phi]
      generalize (↑((i : ℚ) / 100) : ℝ) = t
      nlinarith only [sq_nonneg (t - min t 1)]
    · obtain rfl := List.mem_singleton.mp hp
      norm_num [phi, min_def]
  · intro s t _ hst
    have hq := min_le_right t (1 : ℝ)
    rw [Rat.cast_ofNat]
    have h := le_phi s _ hq
    unfold phi at *
    nlinarith only [h, mul_nonneg (sub_nonneg.mpr hst) (sub_nonneg.mpr hq)]

def meanCap : ℚ := 886226926 / 1000000000

/-- All 54 cells, including the final unbounded radial piece of every cut. -/
theorem checked :
    SteinProfile.valid grid 2 meanCap (850/1000) (688690/1000000) at850 = true ∧
    SteinProfile.valid grid 2 meanCap (925/1000) (802768/1000000) at925 = true ∧
    SteinProfile.valid grid 2 meanCap (1025/1000) (962625/1000000) at1025 = true := by
  native_decide

theorem prices {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
    {U : Ω → ℝ} {x : ℝ} (hM : Moments μ U x) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ meanCap) :
    TB μ U phi (850/1000) (688690/1000000) ∧
    TB μ U phi (925/1000) (802768/1000000) ∧
    TB μ U phi (1025/1000) (962625/1000000) := by
  have h₁ := SteinProfile.sound hM hS hm caps checked.1
  have h₂ := SteinProfile.sound hM hS hm caps checked.2.1
  have h₃ := SteinProfile.sound hM hS hm caps checked.2.2
  push_cast at h₁ h₂ h₃
  exact ⟨h₁,h₂,h₃⟩

/-- The last two supporting lines meet at 0.799285. Splitting there
instead of 0.8 saves 0.00007 in the final additive constant. -/
theorem envelope {x κ : ℝ} (hx : 0 ≤ x) (hmax : x ≤ 887/1000) (h0 : x^2 ≤ κ)
    (h1 : 2 * (850/1000) * x - κ ≤ 688690/1000000)
    (h2 : 2 * (925/1000) * x - κ ≤ 802768/1000000)
    (h3 : 2 * (1025/1000) * x - κ ≤ 962625/1000000) :
    119/100 * x^2 - 8433/100000 ≤ κ := by
  rcases le_total x (666/1000) with h | ha
  · linarith only [h0, pow_le_pow_left₀ hx h 2]
  rcases le_total x (759/1000) with h | hb
  · linarith only [h1, ha, h, mul_nonneg (sub_nonneg.mpr ha) (sub_nonneg.mpr h)]
  rcases le_total x (799285/1000000) with h | hc
  · linarith only [h2, hb, h, mul_nonneg (sub_nonneg.mpr hb) (sub_nonneg.mpr h)]
  · linarith only [h3, hc, hmax, mul_nonneg (sub_nonneg.mpr hc) (sub_nonneg.mpr hmax)]

/-- Pass from the radial law to an arbitrary bounded test of radius q.
Here f is the real part of its product with the normalized cubic.
No independence or symmetry is required of the test. -/
theorem mass {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
    {U f q : Ω → ℝ} {y x κ : ℝ} (hM : Moments μ U y) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ meanCap) (hi : Integrable f μ)
    (hq : Integrable (fun ω => q ω ^ 2) μ)
    (hpoint : ∀ᵐ ω ∂μ, q ω ≤ 1 ∧ f ω ≤ √(U ω) * q ω)
    (hf : (∫ ω, f ω ∂μ) = x) (hk : (∫ ω, q ω ^ 2 ∂μ) = κ)
    (hx : 0 ≤ x) (hb : x^2 ≤ κ) :
    119/100 * x^2 - 8433/100000 ≤ κ := by
  have hmax : x ≤ 887/1000 := by
    rw [← hf]
    refine (integral_mono_ae hi hM.ih ?_).trans (hm.trans ?_)
    · filter_upwards [hpoint] with ω h
      exact h.2.trans (mul_le_of_le_one_right (Real.sqrt_nonneg _) h.1)
    · norm_num [meanCap]
  have support {c b : ℝ} (hc : 0 ≤ c) (h : TB μ U phi c b) : 2*c*x - κ ≤ b := by
    obtain ⟨B, iB, hb', hb''⟩ := h
    rw [← hf, ← hk, ← integral_const_mul, ← integral_sub (hi.const_mul _) hq]
    refine (integral_mono_ae ((hi.const_mul _).sub hq) iB ?_).trans hb''
    filter_upwards [hpoint] with ω hω
    refine le_trans ?_ ((le_phi _ _ hω.1).trans (hb' ω))
    change 2*c*f ω - q ω ^ 2 ≤ _
    linarith only [mul_le_mul_of_nonneg_left hω.2 hc]
  obtain ⟨hp, hr, hs⟩ := prices hM hS hm
  exact envelope hx hmax hb (support (by norm_num) hp) (support (by norm_num) hr)
    (support (by norm_num) hs)

end Grothe.Lower.Clipped
