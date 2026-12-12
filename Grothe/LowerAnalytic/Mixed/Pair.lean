import Grothe.LowerAnalytic.Mixed.Witness
import Grothe.LowerAnalytic.WitnessCap

/-!
# The mixed witness on one unimodular pair

For a unimodular pair `f, g` with `h = (f+g)/2`, `k = (f−g)/2`, `t = ‖P₁,₀h‖` (the notation of
`WitnessCap.lean`), the payoff of `T = P − eQ + jS` is (`MVOf_eq`)

  `V_{e,j} = t² − e‖Qh‖² − ‖Pk‖² + e‖Qk‖² + j(‖Sh‖² − ‖Sk‖²)`.

* `MVOf_zero`: at `j = 0` it is the payoff `VOf e 0` of the cubic witness.
* `MVOf_mix`: on the same pair, `V_w = (1−w) V_{E,0} + w V_{ε,η}` for
  `(e_w, j_w) = ((1−w)E + wε, wη)`.
* `MVOf_le_relax`: the relaxation (1) of `research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md`,
  `V_{e,j} ≤ j + (1−j)t² − (e+j)‖Qh‖² − ‖Pk‖² + e‖Qk‖² − j‖k‖² − j‖Sk‖²` for `j ≥ 0`,
  from Bessel and `‖h‖² + ‖k‖² = 1`.
* `mixedCap_of_pairs`: a bound on `V_{e,j}` for all unimodular pairs is a scalar cap (rotate the
  phase of `g`).
* `mixedCap_of_split`, `lower_of_split`: the assembly of two-bounds §1. Below a switch `t_*` the
  mixed payoff is bounded directly; above it the cubic payoff by `B₀` and the degree-five payoff
  by `B₅`; then `(1−w)B₀ + wB₅ ≤ B` is a scalar cap of the mixture and `1/B ≤ K`.
  The two caps above the switch are hypotheses here: the cubic one is the Lean pure cubic
  (`Grothe/LowerAnalytic/HalfTiltResult.lean`), the degree-five one is #1340.

Agent-ID: claude-b9ee, #1337 (epic #1329).
-/

namespace Grothe.LowerAnalytic

open MeasureTheory Grothe.Lower

noncomputable section

variable (n : ℕ)

/-- `Sh = P₃,₂ h`. -/
def ShOf (f g : L2G n) : L2G n := (H32 n).starProjection (hOf n f g)

/-- `Sk = P₃,₂ k`. -/
def SkOf (f g : L2G n) : L2G n := (H32 n).starProjection (kOf n f g)

/-- The payoff `Re ⟪f, (P − eQ + jS) g⟫` of the mixed witness. -/
def MVOf (e j : ℝ) (f g : L2G n) : ℝ := (inner ℂ f (mixedWitness n e j g)).re

/-- **The exact payoff of the mixed witness** on a pair. -/
theorem MVOf_eq (e j : ℝ) (f g : L2G n) :
    MVOf n e j f g = tOf n f g ^ 2 - e * ‖QhOf n f g‖ ^ 2 - ‖PkOf n f g‖ ^ 2
      + e * ‖QkOf n f g‖ ^ 2 + j * (‖ShOf n f g‖ ^ 2 - ‖SkOf n f g‖ ^ 2) := by
  have h := re_inner_mixedWitness_polar n e j (hOf n f g) (kOf n f g)
  rw [hOf_add_kOf, hOf_sub_kOf] at h
  unfold MVOf tOf QhOf PkOf QkOf ShOf SkOf
  rw [h]

/-- Without the quintic the payoff is that of the cubic witness without tail. -/
theorem MVOf_zero (e : ℝ) (f g : L2G n) : MVOf n e 0 f g = VOf n e 0 f g := by
  unfold MVOf VOf
  rw [mixedWitness_zero]

/-- **The mixture on one pair.** -/
theorem MVOf_mix (E ε η w : ℝ) (f g : L2G n) :
    MVOf n ((1 - w) * E + w * ε) (w * η) f g = (1 - w) * MVOf n E 0 f g + w * MVOf n ε η f g :=
  re_inner_mixedWitness_mix n E ε η w f g

/-- **The relaxation of the quintic of the half-sum** (two-bounds (1)): for a unimodular pair
and `j ≥ 0`, `‖Sh‖² ≤ 1 − ‖k‖² − t² − ‖Qh‖²` gives
`V ≤ j + (1−j)t² − (e+j)‖Qh‖² − ‖Pk‖² + e‖Qk‖² − j‖k‖² − j‖Sk‖²`. -/
theorem MVOf_le_relax {e j : ℝ} (hj : 0 ≤ j) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n))) :
    MVOf n e j f g ≤ j + (1 - j) * tOf n f g ^ 2 - (e + j) * ‖QhOf n f g‖ ^ 2
      - ‖PkOf n f g‖ ^ 2 + e * ‖QkOf n f g‖ ^ 2 - j * ‖kOf n f g‖ ^ 2
      - j * ‖SkOf n f g‖ ^ 2 := by
  rw [MVOf_eq]
  have hS := normSq_H32_le n (hOf n f g)
  have hu := normSq_hOf_add_normSq_kOf n hf hg
  have hS' : ‖ShOf n f g‖ ^ 2 ≤ 1 - ‖kOf n f g‖ ^ 2 - tOf n f g ^ 2 - ‖QhOf n f g‖ ^ 2 := by
    unfold ShOf tOf QhOf
    linarith
  nlinarith [mul_le_mul_of_nonneg_left hS' hj]

/-- A bound on the real payoff over all unimodular pairs is a scalar cap. -/
theorem mixedCap_of_pairs {e j B : ℝ}
    (h : ∀ f ∈ Unimod (stdGaussian (n + n)), ∀ g ∈ Unimod (stdGaussian (n + n)),
      MVOf n e j f g ≤ B) : MixedCap n e j B := by
  intro f hf g hg
  obtain ⟨θ, hθ, hw⟩ := exists_phase (inner ℂ f (mixedWitness n e j g))
  have h' := h f hf (θ • g) (smul_mem_unimod n hθ hg)
  rwa [MVOf, map_smul, inner_smul_right, hw, Complex.ofReal_re] at h'

/-- **The assembly at a switch** (two-bounds §1): below `t_*` a direct bound on the mixed payoff,
above it the exact mixture of a cubic cap `B₀` and a degree-five cap `B₅`. -/
theorem mixedCap_of_split {E ε η w tstar B B₀ B₅ : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (hB : (1 - w) * B₀ + w * B₅ ≤ B)
    (hlow : ∀ f ∈ Unimod (stdGaussian (n + n)), ∀ g ∈ Unimod (stdGaussian (n + n)),
      tOf n f g ≤ tstar → MVOf n ((1 - w) * E + w * ε) (w * η) f g ≤ B)
    (hcub : ∀ f ∈ Unimod (stdGaussian (n + n)), ∀ g ∈ Unimod (stdGaussian (n + n)),
      tstar ≤ tOf n f g → VOf n E 0 f g ≤ B₀)
    (hfive : ∀ f ∈ Unimod (stdGaussian (n + n)), ∀ g ∈ Unimod (stdGaussian (n + n)),
      tstar ≤ tOf n f g → MVOf n ε η f g ≤ B₅) :
    MixedCap n ((1 - w) * E + w * ε) (w * η) B := by
  refine mixedCap_of_pairs n fun f hf g hg => ?_
  rcases le_total (tOf n f g) tstar with ht | ht
  · exact hlow f hf g hg ht
  rw [MVOf_mix, MVOf_zero]
  have h0 := mul_le_mul_of_nonneg_left (hcub f hf g hg ht) (sub_nonneg.2 hw1)
  have h5 := mul_le_mul_of_nonneg_left (hfive f hf g hg ht) hw0
  linarith

/-- **The lower bound from the assembly at a switch**, in all dimensions `n ≥ N`. -/
theorem lower_of_split {E ε η w tstar B B₀ B₅ K : ℝ} (N : ℕ) (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (he : 0 ≤ (1 - w) * E + w * ε) (hη : 0 ≤ η) (hB : (1 - w) * B₀ + w * B₅ ≤ B)
    (hlow : ∀ n, N ≤ n → ∀ f ∈ Unimod (stdGaussian (n + n)), ∀ g ∈ Unimod (stdGaussian (n + n)),
      tOf n f g ≤ tstar → MVOf n ((1 - w) * E + w * ε) (w * η) f g ≤ B)
    (hcub : ∀ n, N ≤ n → ∀ f ∈ Unimod (stdGaussian (n + n)), ∀ g ∈ Unimod (stdGaussian (n + n)),
      tstar ≤ tOf n f g → VOf n E 0 f g ≤ B₀)
    (hfive : ∀ n, N ≤ n → ∀ f ∈ Unimod (stdGaussian (n + n)),
      ∀ g ∈ Unimod (stdGaussian (n + n)), tstar ≤ tOf n f g → MVOf n ε η f g ≤ B₅)
    (hK : IsGrothendieckBound K) : 1 / B ≤ K :=
  lower_of_mixedCap he (mul_nonneg hw0 hη) N
    (fun n hn => mixedCap_of_split n hw0 hw1 hB (hlow n hn) (hcub n hn) (hfive n hn)) hK

end

end Grothe.LowerAnalytic
