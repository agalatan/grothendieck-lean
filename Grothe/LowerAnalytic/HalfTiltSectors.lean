import Grothe.LowerAnalytic.HalfTiltAverage
import Grothe.LowerAnalytic.HalfTiltSections
import Grothe.LowerAnalytic.HalfTiltVariation

/-!
# From a one-coordinate inequality and its first variation to a cubic test

The first estimate is uniform over six complex numbers. In the other estimate
there is one remote cubic and a pair of first-chaos directions. Orthogonality
eliminates the off-diagonal term before the first variation is absorbed.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory

namespace Grothe.LowerAnalytic.HalfTilt

noncomputable section

/-- The six-sector inequality involves a single standard complex Gaussian. -/
def SectorComparison : Prop :=
  ∀ a ∈ profiles, ∀ d : Fin 6 → ℂ,
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d

variable {n : ℕ}

def deficit (a : TiltRow) (q : L2G n) : ℝ :=
  rice a.l a.β (‖q‖^2) - ∫ y, reference a (q y) ∂(stdGaussian (n+n))

def response (a : TiltRow) (q u v : L2G n) : ℝ :=
  ∫ y, variation a (q y) (u y) (v y) ∂(stdGaussian (n+n))

/-- The second direction is conjugated, just as in the coefficient of Z²/√2.
Both directions may depend on every coordinate of the cubic. -/
def VariationComparison : Prop :=
  ∀ a ∈ profiles, ∀ n : ℕ, 0 < n → ∀ q ∈ H21 n, ‖q‖^2 ≤ a.limit →
    ∀ u ∈ H10 n, ∀ v ∈ Kspace n 2, response a q u v ^ 2 ≤
      deficit a q * (a.penalty * (‖u‖^2 + ‖v‖^2))

private theorem constants {a : TiltRow} (ha : a ∈ profiles) :
    0 < a.penalty ∧ 1 + (a.ρ : ℝ)^2 ≤ 4 * 0.315 ∧ (a.α : ℝ)^2 ≤ 0.315 := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;>
    norm_num [TiltRow.penalty, TiltRow.six, TiltRow.seven, TiltRow.peak]

theorem variation_absorbed (hv : VariationComparison) {a : TiltRow} (ha : a ∈ profiles)
    (hn : 0 < n) {q u v : L2G n} (hq : q ∈ H21 n) (hu : ‖q‖^2 ≤ a.limit)
    (h₁ : u ∈ H10 n) (h₂ : v ∈ Kspace n 2) :
    2 * response a q u v ≤ deficit a q + a.penalty * (‖u‖^2 + ‖v‖^2) := by
  have hc := (constants ha).1
  have h := hv a ha n hn q hq hu
  have hd : 0 ≤ deficit a q := by
    let i : Fin n := ⟨0, hn⟩
    have hh := (sq_nonneg _).trans (h (zL n i) (zL_mem_H10 _ _) 0 (Submodule.zero_mem _))
    rw [norm_zL_sq, norm_zero] at hh
    exact nonneg_of_mul_nonneg_left hh (by positivity)
  have he := h u h₁ v h₂
  apply le_of_sq_le_sq _ (by positivity)
  nlinarith only [he, sq_nonneg (deficit a q - a.penalty * (‖u‖^2 + ‖v‖^2))]

set_option maxHeartbeats 1000000 in
theorem sector_average (hs : SectorComparison) (hv : VariationComparison)
    {a : TiltRow} (ha : a ∈ profiles) (hn : 0 < n)
    {r : Fin 6 → L2G n} (hr : ∀ j, r j ∈ Kspace n j) (hu : ‖r 0‖^2 ≤ a.limit) :
    ‖correction a.ρ a.α r‖^2 +
      trialModuli (visible n a.l a.β) ((∑ j, T n j (r j)) - correction a.ρ a.α r) -
        a.price * ‖∑ j, T n j (r j)‖^2 ≤ rice a.l a.β (‖r 0‖^2) - a.price * ‖r 0‖^2 := by
  have hb := variation_absorbed hv ha hn (q := r 0) (u := r 1) (v := r 2)
    (hr 0) hu (hr 1) (hr 2)
  obtain ⟨hi, ha'⟩ := allowance_integral a hr
  have hx := reference_int a (r 0)
  have hy := (variation_int a (r 0) (r 1) (r 2)).const_mul (2 : ℝ)
  have hz : Integrable (fun y => reference a (r 0 y) +
      2 * variation a (r 0 y) (r 1 y) (r 2 y)) (stdGaussian (n+n)) := hx.add hy
  have hm : Integrable (fun y => reference a (r 0 y) +
      2 * variation a (r 0 y) (r 1 y) (r 2 y) + allowance a (atPoint r y))
      (stdGaussian (n+n)) := hz.add hi
  have h := integral_mono (sectionCost_int a r) hm
    (fun y => hs a ha (atPoint r y))
  rw [integral_add hz hi, ha', integral_add hx hy, integral_const_mul] at h
  rw [sectionCost_eq]
  unfold deficit response at hb
  linarith only [h, hb]

/-- Every cubic has the required correction, including when its remote
component is zero. The bound holds before minimizing the correction cost. -/
theorem base_of_sectors (hs : SectorComparison) (hv : VariationComparison) : BaseComparison := by
  intro a ha n hn g hg hu
  obtain ⟨r, hr, rfl⟩ := exists_piece_repr hg
  rw [remote_sum_norm hr] at hu ⊢
  obtain ⟨_, hρ, hα⟩ := constants ha
  exact ⟨_, correction_mem a.ρ a.α hr, norm_sq_correction_le r hρ hα,
    sector_average hs hv ha hn hr hu⟩

end

end Grothe.LowerAnalytic.HalfTilt
