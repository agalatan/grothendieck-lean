import Grothe.LowerAnalytic.HalfTiltHolomorphicSecond
import Grothe.LowerAnalytic.HalfTiltHolomorphicSpatial

/-!
# Spatial derivatives for the second insertion

Product rules transfer the two existing first-insertion directional
derivatives to G₂ and B₂. No second differentiation at the degenerate
real boundary is required.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

open MvPolynomial Complex
open scoped ComplexConjugate

variable {n : ℕ} (f : Flow n) {q : ℝ}

private theorem G₂_direction (i : Fin n) {c : ℝ → Sample n} {t : ℝ} {s : ℂ}
    (hz : ∀ j, HasDerivAt (fun r ↦ f.Z q (c r) j) (if j = i then s else 0) t) :
    HasDerivAt (fun r ↦ f.G₂ q (c r))
      (s * f.U₂ i q (c t) + conj s * f.B₂ i q (c t)) t := by
  have hp := conj_deriv (f.val_direction f.P i hz)
  refine (((f.G_direction i hz).mul_const (factor q : ℂ)).mul hp).congr_deriv ?_
  simp only [U₂, B₂, map_mul, p, u]
  ring

private theorem B₂_direction (i : Fin n) {c : ℝ → Sample n} {t : ℝ} {s : ℂ}
    (hz : ∀ j, HasDerivAt (fun r ↦ f.Z q (c r) j) (if j = i then s else 0) t) :
    HasDerivAt (fun r ↦ f.B₂ i q (c r))
      (s * f.T₂ i q (c t) + conj s * f.D₂ i q (c t)) t := by
  have hp := conj_deriv (f.val_direction f.P i hz)
  have hu := conj_deriv (f.val_direction (pderiv i f.P) i hz)
  have hb := ((f.B_direction i hz).mul_const (factor q : ℂ)).mul hp
  have hg := ((f.G_direction i hz).mul_const (factor q : ℂ)).mul hu
  refine (hb.add hg).congr_deriv ?_
  simp only [T₂, D₂, map_mul, p, u, v]
  ring

/-- Differentiate the polarized test along a coordinate of the first real vector. -/
theorem G₂_fst (i : Fin n) (x : Sample n) :
    HasDerivAt (fun t ↦ f.G₂ q (Function.update x.1 i t, x.2))
      (alongX (major (f.w i) q) (f.U₂ i q x) (f.B₂ i q x)) (x.1 i) := by
  simpa only [Function.update_eq_self, conj_ofReal, alongX] using!
    f.G₂_direction (q := q) i (c := fun t ↦ (Function.update x.1 i t, x.2)) (f.Z_fst q i x)

/-- Differentiate the polarized test along a coordinate of the second real vector. -/
theorem G₂_snd (i : Fin n) (x : Sample n) :
    HasDerivAt (fun t ↦ f.G₂ q (x.1, Function.update x.2 i t))
      (alongY (minor (f.w i) q) (f.U₂ i q x) (f.B₂ i q x)) (x.2 i) := by
  simpa only [Function.update_eq_self, map_mul, conj_I, conj_ofReal, neg_mul, alongY,
    sub_eq_add_neg] using!
    f.G₂_direction (q := q) i (c := fun t ↦ (x.1, Function.update x.2 i t)) (f.Z_snd q i x)

/-- The first coordinate derivative of the bar part uses the cross and diagonal terms. -/
theorem B₂_fst (i : Fin n) (x : Sample n) :
    HasDerivAt (fun t ↦ f.B₂ i q (Function.update x.1 i t, x.2))
      (alongX (major (f.w i) q) (f.T₂ i q x) (f.D₂ i q x)) (x.1 i) := by
  simpa only [Function.update_eq_self, conj_ofReal, alongX] using!
    f.B₂_direction (q := q) i (c := fun t ↦ (Function.update x.1 i t, x.2)) (f.Z_fst q i x)

/-- The second coordinate derivative of the bar part uses the imaginary velocity. -/
theorem B₂_snd (i : Fin n) (x : Sample n) :
    HasDerivAt (fun t ↦ f.B₂ i q (x.1, Function.update x.2 i t))
      (alongY (minor (f.w i) q) (f.T₂ i q x) (f.D₂ i q x)) (x.2 i) := by
  simpa only [Function.update_eq_self, map_mul, conj_I, conj_ofReal, neg_mul, alongY,
    sub_eq_add_neg] using!
    f.B₂_direction (q := q) i (c := fun t ↦ (x.1, Function.update x.2 i t)) (f.Z_snd q i x)

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
