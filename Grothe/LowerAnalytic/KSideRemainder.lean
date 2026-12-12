-- Grothe/LowerAnalytic/KSideRemainder.lean
import Grothe.LowerAnalytic.KSide

/-!
# Keeping the projected forms in the fibre estimate

In the radial estimate the coefficients of the linear, cubic and quintic tests in a
common remote direction occur in one quadratic form. Before taking a Schur complement
we can use three parts of the difference in `kside` on these same coefficients.
The two matrices need only be positive on the orthogonal remainders for this step.
-/

open MeasureTheory ProbabilityTheory Real Set Grothe.Lower

namespace Grothe.LowerAnalytic

noncomputable section

variable {n : ℕ}

/-- The linear triple, the constant pair and the remote quadratic pair, respectively.
The ordering of the first pair is visible linear followed by visible cubic. -/
def gateRemainder (E : Sym3) (R : Sym2) (c : Fin 6 → L2G n) : ℝ :=
  formH3 (E.subDiag (-1) ε ε) ((H10 n).starProjection (c 0))
    ((H10 n).starProjection (c 1)) ((H10 n).starProjection (conjL (c 2)))
  + formH2 (R.subDiag (-1) ε) ((Kspace n 4).starProjection (c 3))
    ((Kspace n 4).starProjection (c 4))
  + formH2 (R.subDiag ε 0) ((Kspace n 3).starProjection (c 3))
    ((Kspace n 3).starProjection (c 4))

/-- The subtracted forms are nonnegative for the usual gates. -/
theorem gateRemainder_nonneg (E : Sym3) (R : Sym2) (c : Fin 6 → L2G n)
    (hE1 : (E.subDiag (-1) ε ε).psdOK = true)
    (hR1 : (R.subDiag (-1) ε).psdOK = true) (hR2 : (R.subDiag ε 0).psdOK = true) :
    0 ≤ gateRemainder E R c :=
  add_nonneg (add_nonneg (formH3_nonneg _ hE1 _ _ _) (formH2_nonneg _ hR1 _ _))
    (formH2_nonneg _ hR2 _ _)

/-- The k-side inequality with all three projected forms kept. Their positivity
can be tested together with other quadratic costs after this estimate. -/
theorem kside_with_gate_remainders (E : Sym3) (R : Sym2) (hE : E.psdOK = true)
    (hR : R.psdOK = true) {k : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
    (hkm : Measurable k) (hkb : ∀ x, ‖k x‖ ≤ 1) (u : L2G (n + 1))
    (hu : ⇑u =ᵐ[stdGaussian ((n + 1) + (n + 1))] k) :
    let c := cfL n hkm hkb
    (ε : ℝ) * ‖(H21 (n + 1)).starProjection u‖ ^ 2 - ‖(H10 (n + 1)).starProjection u‖ ^ 2
        + gateRemainder E R c
      ≤ formH3 E (c 0) (c 1) (conjL (c 2)) + formH2 R (c 3) (c 4) + ε * ‖c 5‖ ^ 2
        - formH3 E ((H21 n).starProjection (c 0)) ((H21 n).starProjection (c 1))
            ((H21 n).starProjection (conjL (c 2)))
        + ε * ‖(H21 n).starProjection (c 0)‖ ^ 2 := by
  intro c
  have he : 0 ≤ (ε : ℝ) := by unfold ε; norm_num
  have hc := norm_sq_starProjection_H21_le hkm hkb u hu
  rw [Fin.sum_univ_six, norm_sq_proj_K2] at hc
  change ‖(H21 (n + 1)).starProjection u‖ ^ 2 ≤
    ‖(H21 n).starProjection (c 0)‖ ^ 2 + ‖(H10 n).starProjection (c 1)‖ ^ 2
    + ‖(H10 n).starProjection (conjL (c 2))‖ ^ 2 + ‖(Kspace n 3).starProjection (c 3)‖ ^ 2
    + ‖(Kspace n 4).starProjection (c 4)‖ ^ 2 + ‖(Kspace n 5).starProjection (c 5)‖ ^ 2 at hc
  have hp := norm_sq_P_split2 hkm hkb u hu
  have hf : ‖(Kspace n 5).starProjection (c 5)‖ ^ 2 ≤ ‖c 5‖ ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) (Submodule.norm_starProjection_apply_le _ _) 2
  have h3 := formH3_decomp (H10 n) (H21 n) H10_le_H21_orth E (c 0) (c 1) (conjL (c 2))
  have h2 := formH2_decomp (Kspace n 4) (Kspace n 3) K4_le_K3_orth R (c 3) (c 4)
  have r3 := formH3_nonneg _ hE (remd (H10 n) (H21 n) (c 0))
    (remd (H10 n) (H21 n) (c 1)) (remd (H10 n) (H21 n) (conjL (c 2)))
  have r2 := formH2_nonneg _ hR (remd (Kspace n 4) (Kspace n 3) (c 3))
    (remd (Kspace n 4) (Kspace n 3) (c 4))
  rw [gateRemainder, formH3_subDiag, formH2_subDiag, formH2_subDiag]
  push_cast
  simp only [c] at *
  linarith only [hp, h3, h2, r3, r2, mul_le_mul_of_nonneg_left hc he,
    mul_le_mul_of_nonneg_left hf he]

end

end Grothe.LowerAnalytic
