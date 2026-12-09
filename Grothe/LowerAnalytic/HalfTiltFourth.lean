import Grothe.Lower.Cert.Row04
import Grothe.LowerAnalytic.RowGaussian

/-!
# The fourth certified row as a supporting plane

The frame identity at visible linear coefficient zero cancels the retained
square and exposes the same cubic pairing as the fixed-radius trials.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open Grothe.Lower

namespace Grothe.LowerAnalytic.HalfTilt

/-- The fourth row in the aligned frame, with its identity-tail cost and node slack. -/
theorem row04_plane (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 0 < n)
    (f g : L2G (n+1)) (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    25/31 * ‖QkOf (n+1) f g‖^2 - ‖PkOf (n+1) f g‖^2 - 94/1953 * ‖kOf (n+1) f g‖^2 ≤
      (row04.cap : ℝ) + capPad - 2 * (row04.ell : ℝ) * tOf (n+1) f g -
      2 * (row04.beta : ℝ) * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
  have he : epsHat (191/250) (47/2000) = ε := by norm_num [epsHat, ε]
  obtain ⟨Ω, m, μ, hμ, U, X₁, X₂, X₃, τ, x, hm, hi, hτ₀, hτ₁, hx, hr⟩ :=
    sharedReduction_frame hn he f g hf hg hP hcaps
  have h := rowOf_of_shared row04 (rowFacts_of_checkRow _ certRow04)
    hm (steinCut_of_inputs μ hm hi) hτ₀ hτ₁ hx (hr row04 (by simp [rowData]))
  have hframe := VhatOf_frame (n+1) f g he 0 row04.beta (zeta0 n) (vL (n+1) 0)
    zeta0_mem norm_zeta0 hP (vL_mem_H21 _ _) (norm_vL_sq _ _)
  unfold RowOf RowHolds Row.env at h
  rw [hframe, Complex.ofReal_zero, zero_smul, zero_add, inner_smul_left,
    Complex.conj_ofReal, Complex.re_ofReal_mul] at h
  push_cast at h
  norm_num [ε, nuHat] at h
  linarith only [h]

end Grothe.LowerAnalytic.HalfTilt
