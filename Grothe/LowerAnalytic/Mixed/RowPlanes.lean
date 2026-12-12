import Grothe.Lower.Cert.Row01
import Grothe.Lower.Cert.Row02
import Grothe.Lower.Cert.Row03
import Grothe.Lower.Cert.Row04
import Grothe.LowerAnalytic.RowGaussian

/-!
# Every certified row as a supporting plane

The plane (3) of `research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md` §3: for each of
the certified rows 1–4 (constants `ell`, `beta`, `cap` of the row data), in the aligned frame
`P₁,₀h = t ζ₀`,

  `(25/31)‖Qk‖² − ‖Pk‖² − (94/1953)‖k‖² ≤ cap + capPad − 2 ell t − 2 beta Re⟪v₀, h⟫`.

This is `HalfTilt.row04_plane` for an arbitrary row of `rowData` with its row facts; the mixed
game below the switch (#1339) uses rows 1, 2 and 3. Rows 1 and 2 are spectral rows
(`checkSpecRow`), rows 3 and 4 plain rows (`checkRow`).

Agent-ID: claude-b9ee, #1339 (epic #1329).
-/

set_option warningAsError true

open Grothe.Lower

namespace Grothe.LowerAnalytic.HalfTilt

/-- **A certified row in the aligned frame**, with its identity-tail cost and node slack. -/
theorem row_plane (hcaps : TailNodeCaps (nuHat (47/2000))) (r : Row) (hr : r ∈ rowData)
    (hF : RowFacts r) {n : ℕ} (hn : 0 < n)
    (f g : L2G (n+1)) (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    25/31 * ‖QkOf (n+1) f g‖^2 - ‖PkOf (n+1) f g‖^2 - 94/1953 * ‖kOf (n+1) f g‖^2 ≤
      (r.cap : ℝ) + capPad - 2 * (r.ell : ℝ) * tOf (n+1) f g -
      2 * (r.beta : ℝ) * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
  have he : epsHat (191/250) (47/2000) = ε := by norm_num [epsHat, ε]
  obtain ⟨Ω, m, μ, hμ, U, X₁, X₂, X₃, τ, x, hm, hi, hτ₀, hτ₁, hx, hrr⟩ :=
    sharedReduction_frame hn he f g hf hg hP hcaps
  have h := rowOf_of_shared r hF hm (steinCut_of_inputs μ hm hi) hτ₀ hτ₁ hx (hrr r hr)
  have hframe := VhatOf_frame (n+1) f g he 0 r.beta (zeta0 n) (vL (n+1) 0)
    zeta0_mem norm_zeta0 hP (vL_mem_H21 _ _) (norm_vL_sq _ _)
  unfold RowOf RowHolds Row.env at h
  rw [hframe, Complex.ofReal_zero, zero_smul, zero_add, inner_smul_left,
    Complex.conj_ofReal, Complex.re_ofReal_mul] at h
  push_cast at h
  norm_num [ε, nuHat] at h
  linarith only [h]

/-- Row 1 as a plane. -/
theorem row01_plane (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 0 < n)
    (f g : L2G (n+1)) (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    25/31 * ‖QkOf (n+1) f g‖^2 - ‖PkOf (n+1) f g‖^2 - 94/1953 * ‖kOf (n+1) f g‖^2 ≤
      (row01.cap : ℝ) + capPad - 2 * (row01.ell : ℝ) * tOf (n+1) f g -
      2 * (row01.beta : ℝ) * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re :=
  row_plane hcaps row01 (by simp [rowData]) (rowFacts_of_checkSpecRow _ certRow01) hn f g hf hg hP

/-- Row 2 as a plane. -/
theorem row02_plane (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 0 < n)
    (f g : L2G (n+1)) (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    25/31 * ‖QkOf (n+1) f g‖^2 - ‖PkOf (n+1) f g‖^2 - 94/1953 * ‖kOf (n+1) f g‖^2 ≤
      (row02.cap : ℝ) + capPad - 2 * (row02.ell : ℝ) * tOf (n+1) f g -
      2 * (row02.beta : ℝ) * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re :=
  row_plane hcaps row02 (by simp [rowData]) (rowFacts_of_checkSpecRow _ certRow02) hn f g hf hg hP

/-- Row 3 as a plane. -/
theorem row03_plane (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 0 < n)
    (f g : L2G (n+1)) (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    25/31 * ‖QkOf (n+1) f g‖^2 - ‖PkOf (n+1) f g‖^2 - 94/1953 * ‖kOf (n+1) f g‖^2 ≤
      (row03.cap : ℝ) + capPad - 2 * (row03.ell : ℝ) * tOf (n+1) f g -
      2 * (row03.beta : ℝ) * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re :=
  row_plane hcaps row03 (by simp [rowData]) (rowFacts_of_checkRow _ certRow03) hn f g hf hg hP

end Grothe.LowerAnalytic.HalfTilt
