import Grothe.LowerAnalytic.HalfTiltAligned

/-!
# Three undilated Gaussian comparison problems

The benchmark uses two independent standard complex Gaussians. The first
two polynomials come from Table 1 of the six-sector comparison. The peak
polynomial is retuned for the weight 0.756372.
The upper energy limit for the sixth row includes the prescribed spheres.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

structure TiltRow where
  l : ℚ
  β : ℚ
  price : ℚ
  ρ : ℚ
  iso : ℚ
  α : ℚ
  coupling : ℚ
  limit : ℚ
  deriving DecidableEq

def TiltRow.six : TiltRow :=
  ⟨0.8129036, 0.1346442, 125/94, 0.5092, 0.22, -0.29, -0.63, 0.098⟩

def TiltRow.seven : TiltRow :=
  ⟨0.8305981, 0.1395547, 125/94, 0.5067, 0.23, -0.27, -0.59, 0.064⟩

def TiltRow.peak : TiltRow :=
  ⟨0.8442, 0.1428161, 2500/1891 - 0.00059, 0.5053, 0.2395, -0.28, -0.5497546, 0.064⟩

def profiles : List TiltRow := [.six, .seven, .peak]

noncomputable section

/-- Twice the expected modulus after adding independent Gaussian noise of variance u. -/
def rice (l β u : ℝ) : ℝ :=
  2 * ∫ z, ∫ w, ‖Lf l β z + (√u : ℂ) * w‖ ∂gaussC ∂gaussC

/-- At the natural price of the profile the linear correction can be chosen
with a bound on its norm as well as an upper bound on the functional. -/
def BaseComparison : Prop :=
  ∀ a ∈ profiles, ∀ n : ℕ, 0 < n → ∀ g ∈ H21 (n+1),
    ‖(remote n).starProjection g‖ ^ 2 ≤ a.limit →
    ∃ ξ ∈ H10 (n+1),
      ‖ξ‖^2 ≤ 0.315 * (‖g‖^2 - ‖(remote n).starProjection g‖^2) ∧
      ‖ξ‖^2 + trialModuli (visible n a.l a.β) (g - ξ) - a.price * ‖g‖^2 ≤
        rice a.l a.β (‖(remote n).starProjection g‖^2) -
          a.price * ‖(remote n).starProjection g‖^2

/-- The constant fibre is the orthogonal projection of the six-piece expansion.
The identity is valid without a nonzero assumption on any coefficient. -/
theorem remote_sum {n : ℕ} {r : Fin 6 → L2G n} (hr : ∀ j, r j ∈ Kspace n j) :
    (remote n).starProjection (∑ j, T n j (r j)) = T n 0 (r 0) := by
  refine Submodule.eq_starProjection_of_mem_orthogonal
    (Submodule.mem_map.mpr ⟨_, show r 0 ∈ H21 n from hr 0, rfl⟩) ?_
  rw [Submodule.mem_orthogonal]
  intro u hu
  obtain ⟨q, _, rfl⟩ := Submodule.mem_map.mp hu
  rw [inner_sub_right, inner_sum, sub_eq_zero]
  refine Finset.sum_eq_single_of_mem 0 (Finset.mem_univ _) ?_
  intro j _ hj
  rw [inner_T, ite_eq_right (Ne.symm hj), mul_zero]

theorem remote_sum_norm {n : ℕ} {r : Fin 6 → L2G n} (hr : ∀ j, r j ∈ Kspace n j) :
    ‖(remote n).starProjection (∑ j, T n j (r j))‖ = ‖r 0‖ := by
  rw [remote_sum hr, ← Real.sqrt_sq (norm_nonneg (T n 0 (r 0))), ← re_inner_self, inner_T,
    ite_eq_left rfl, mul_one, re_inner_self, Real.sqrt_sq (norm_nonneg _)]

theorem visible_scale (n : ℕ) (m l β : ℝ) :
    (m : ℂ) • visible n l β = visible n (m*l) (m*β) := by
  rw [visible, visible, smul_add, smul_smul, smul_smul, Complex.ofReal_mul, Complex.ofReal_mul]

end

end Grothe.LowerAnalytic.HalfTilt
