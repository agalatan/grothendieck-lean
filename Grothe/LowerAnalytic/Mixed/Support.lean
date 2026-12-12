import Grothe.LowerAnalytic.Mixed.Witness

/-!
# The quintic support inequality

Inequality (2) of `research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md` §2, in the form
that separates the analysis from the certificate. Suppose a pair `h, k` with `‖h‖² + ‖k‖² = 1`
satisfies the support bound

  `2 Re⟪V, h⟫ + 2 Re⟪W₀ + W', k⟫ − ‖h‖² ≤ J`

for a test `V`, a test `W₀` and a quintic direction `W' ∈ H₃,₂`. For unimodular `h ± k` this is
exactly what the certified bound `J` on the expected pointwise supremum gives. Then for
`δ ≥ 0`, `η > 0`,

  `δ‖k‖² − η‖Sk‖² ≤ δ(1 + J − 2 Re⟪V, h⟫ − 2 Re⟪W₀, k⟫) + δ²‖W'‖²/η`   (`support_bound`).

With `V = TZ + FH_Z`, `W₀ = aY` and `W' = d(|Z|²−1)Y + cZ²Ȳ` (`dirA`, `dirB` of `Mixed.Directions`)
the pairings are `Tt + Fz`, `aτ` and `‖W'‖² = d² + 2c²`.

Agent-ID: claude-b9ee, #1338 (epic #1329).
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic

noncomputable section

variable {n : ℕ}

/-- Pairing with a quintic direction only sees the fifth-chaos part. -/
lemma inner_H32_eq {W : L2G n} (hW : W ∈ H32 n) (u : L2G n) :
    inner ℂ W u = inner ℂ W ((H32 n).starProjection u) := by
  rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.2 hW]

/-- **The quintic support inequality** (two-bounds (2)). -/
theorem support_bound {V W₀ W' h k : L2G n} (hW' : W' ∈ H32 n)
    (hhk : ‖h‖ ^ 2 + ‖k‖ ^ 2 = 1) {J δ η : ℝ} (hδ : 0 ≤ δ) (hη : 0 < η)
    (hJ : 2 * (inner ℂ V h).re + 2 * (inner ℂ (W₀ + W') k).re - ‖h‖ ^ 2 ≤ J) :
    δ * ‖k‖ ^ 2 - η * ‖(H32 n).starProjection k‖ ^ 2 ≤
      δ * (1 + J - 2 * (inner ℂ V h).re - 2 * (inner ℂ W₀ k).re) + δ ^ 2 * ‖W'‖ ^ 2 / η := by
  rw [inner_add_left, Complex.add_re, inner_H32_eq hW'] at hJ
  set S := ‖(H32 n).starProjection k‖
  have hcs : -(‖W'‖ * S) ≤ (inner ℂ W' ((H32 n).starProjection k)).re := by
    have := (Complex.abs_re_le_norm (inner ℂ W' ((H32 n).starProjection k))).trans
      (norm_inner_le_norm (𝕜 := ℂ) W' ((H32 n).starProjection k))
    exact neg_le_of_abs_le this
  have hκ : ‖k‖ ^ 2 ≤ 1 + J - 2 * (inner ℂ V h).re - 2 * (inner ℂ W₀ k).re + 2 * (‖W'‖ * S) := by
    linarith only [hJ, hhk, hcs]
  have ham : 2 * δ * (‖W'‖ * S) ≤ δ ^ 2 * ‖W'‖ ^ 2 / η + η * S ^ 2 := by
    rw [div_add' _ _ _ hη.ne', le_div_iff₀ hη]
    nlinarith [sq_nonneg (δ * ‖W'‖ - η * S)]
  have := mul_le_mul_of_nonneg_left hκ hδ
  nlinarith only [this, ham]

end

end Grothe.LowerAnalytic
