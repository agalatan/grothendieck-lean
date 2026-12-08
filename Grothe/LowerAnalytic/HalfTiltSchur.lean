import Grothe.Lower.HalfTiltNode
import Grothe.LowerAnalytic.KSide

/-!
# A Schur bound for the remote coupling

The discounted matrix controls the full Hilbert-space coupling. Completing
one square costs `d‖q‖²` even when all four functions use the same coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

variable {n : ℕ}

/-- The rank-one part removed from the matrix is exactly the squared norm
of the combined gate direction divided by the discount. -/
theorem discounted_identity (r : Row) (d : ℚ) (p x₂ x₃ : L2G n) :
    formH3 r.E p x₂ x₃ = formH3 (r.discounted d) p x₂ x₃ +
      ‖((r.b1 : ℝ) : ℂ) • p + ((r.b2 : ℝ) : ℂ) • x₂ + ((r.b3 : ℝ) : ℂ) • x₃‖ ^ 2 / (d : ℝ) := by
  have hs (x y : L2G n) : (inner ℂ x y).re = (inner ℂ y x).re := by
    rw [← inner_conj_symm, Complex.conj_re]
  rw [← re_inner_self]
  simp only [formH3, Row.discounted, inner_add_left, inner_add_right, inner_smul_left,
    inner_smul_right, Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul]
  rw [hs x₂ p, hs x₃ p, hs x₃ x₂]
  push_cast
  ring

private theorem coupling_bound {s : ℝ} (hs : 0 < s) (q v : L2G n) :
    -s * ‖q‖ ^ 2 ≤ ‖v‖ ^ 2 / s + 2 * (inner ℂ q v).re := by
  have h := sq_nonneg ‖(s : ℂ) • q + v‖
  rw [norm_add_sq (𝕜 := ℂ), norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hs,
    inner_smul_left, Complex.conj_ofReal, RCLike.re_eq_complex_re, Complex.re_ofReal_mul] at h
  field_simp
  linarith only [h]

/-- A positive semidefinite discount absorbs the coupling to any Gaussian function. -/
theorem discounted_inner (r : Row) {d : ℚ} (hd : 0 < d)
    (h : (r.discounted d).psdOK = true) (p x₂ x₃ q : L2G n) :
    -(d : ℝ) * ‖q‖ ^ 2 ≤ formH3 r.E p x₂ x₃ +
      2 * (inner ℂ q (((r.b1 : ℝ) : ℂ) • p + ((r.b2 : ℝ) : ℂ) • x₂ +
        ((r.b3 : ℝ) : ℂ) • x₃)).re := by
  rw [discounted_identity r d, add_assoc]
  exact (coupling_bound (by exact_mod_cast hd : (0 : ℝ) < d) q _).trans
    (le_add_of_nonneg_left (formH3_nonneg _ h p x₂ x₃))

/-- The Schur inequality expanded in the three coordinates of the Gaussian row. -/
theorem discounted_schur (r : Row) {d : ℚ} (hd : 0 < d)
    (h : (r.discounted d).psdOK = true) (p x₂ x₃ q : L2G n) :
    -(d : ℝ) * ‖q‖ ^ 2 ≤ formH3 r.E p x₂ x₃ +
      2 * (r.b1 * (inner ℂ q p).re + r.b2 * (inner ℂ q x₂).re + r.b3 * (inner ℂ q x₃).re) := by
  simpa only [inner_add_right, inner_smul_right, Complex.add_re, Complex.re_ofReal_mul] using
    discounted_inner r hd h p x₂ x₃ q

/-- For a cubic response the projection may be moved across the pairing.
This keeps the leading coefficient of the fibre coupling separate from its discount. -/
theorem discounted_projected (r : Row) {d : ℚ} (hd : 0 < d)
    (h : (r.discounted d).psdOK = true) (u₁ u₂ u₃ q : L2G n) (hq : q ∈ H21 n) :
    2 * (inner ℂ q ((H21 n).starProjection u₁)).re - (d : ℝ) * ‖q‖ ^ 2 ≤
      formH3 r.E ((H21 n).starProjection u₁) ((H21 n).starProjection u₂)
        ((H21 n).starProjection u₃) +
      2 * (inner ℂ q (((1 + r.b1 : ℝ) : ℂ) • u₁ + ((r.b2 : ℝ) : ℂ) • u₂ +
        ((r.b3 : ℝ) : ℂ) • u₃)).re := by
  have hi (u : L2G n) : inner ℂ q ((H21 n).starProjection u) = inner ℂ q u := by
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.2 hq]
  have hs := discounted_schur r hd h ((H21 n).starProjection u₁)
    ((H21 n).starProjection u₂) ((H21 n).starProjection u₃) q
  simp only [inner_add_right, inner_smul_right, Complex.add_re, Complex.re_ofReal_mul, hi] at hs ⊢
  linarith only [hs]

end Grothe.LowerAnalytic.HalfTilt
