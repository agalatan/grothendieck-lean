import Grothe.LowerAnalytic.HalfTiltHolomorphicRegular
import Grothe.LowerAnalytic.HalfTiltHolomorphicSpatial
import Grothe.LowerAnalytic.HalfTiltHolomorphicStein
import Grothe.LowerAnalytic.HalfTiltHolomorphicDegree

/-!
# Gaussian integration by parts on the weighted complex ellipse

The complex Gaussian pair satisfies E[Zᵢ²]=1 and E[Zᵢ conj Zᵢ]=Q^wᵢ.
Moving Xᵢ−∂ᵢ between the two entries of the polynomial pairing therefore
gives Q^wᵢ ∂ᵢ. In particular the weighted generator is self-adjoint.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial Complex
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) (q : ℝ) (P Q : MvPolynomial (Fin n) ℂ)

def inner (P Q : MvPolynomial (Fin n) ℂ) : ℂ :=
  ∫ x, f.val P q x * conj (f.val Q q x) ∂law n

theorem inner_int :
    Integrable (fun x ↦ f.val P q x * conj (f.val Q q x)) (law n) :=
  ((f.regular_val isCompact_singleton P).mul
    (f.regular_val isCompact_singleton Q).conj).integrable (Set.mem_singleton q)

theorem inner_sub (R : MvPolynomial (Fin n) ℂ) :
    f.inner q (P - Q) R = f.inner q P R - f.inner q Q R := by
  rw [inner, inner, inner, ← integral_sub (f.inner_int q P R) (f.inner_int q Q R)]
  simp only [val, map_sub, sub_mul]

theorem inner_add (R : MvPolynomial (Fin n) ℂ) :
    f.inner q (P + Q) R = f.inner q P R + f.inner q Q R := by
  rw [inner, inner, inner, ← integral_add (f.inner_int q P R) (f.inner_int q Q R)]
  simp only [val, map_add, add_mul]

theorem inner_const (a : ℂ) :
    f.inner q (C a * P) Q = a * f.inner q P Q := by
  simp only [inner, val, map_mul, eval_C, mul_assoc, integral_const_mul]

theorem inner_swap : conj (f.inner q P Q) = f.inner q Q P := by
  rw [inner, inner, ← integral_conj]
  exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by
    simp only [map_mul, starRingEnd_self_apply, mul_comm])

private theorem pair_path (i : Fin n) {c : ℝ → Sample n} {t : ℝ} {a : ℂ}
    (hz : ∀ j, HasDerivAt (fun r ↦ f.Z q (c r) j) (if j = i then a else 0) t) :
    HasDerivAt (fun r ↦ f.val P q (c r) * conj (f.val Q q (c r)))
      (a * (f.val (pderiv i P) q (c t) * conj (f.val Q q (c t))) +
       conj a * (f.val P q (c t) * conj (f.val (pderiv i Q) q (c t)))) t := by
  have hp := f.val_direction P i hz
  have hq := f.val_direction Q i hz
  have hc : HasDerivAt (fun r ↦ conj (f.val Q q (c r)))
      (conj (f.val (pderiv i Q) q (c t) * a)) t :=
    conjCLE.toContinuousLinearMap.hasFDerivAt.comp_hasDerivAt t hq
  refine (hp.fun_mul hc).congr_deriv ?_
  rw [map_mul]
  ring

private theorem inner_aux (i : Fin n) :
    let a := (major (f.w i) q : ℂ)
    let b := I * minor (f.w i) q
    f.inner q (X i * P) Q =
      a * (a * f.inner q (pderiv i P) Q + conj a * f.inner q P (pderiv i Q)) +
      b * (b * f.inner q (pderiv i P) Q + conj b * f.inner q P (pderiv i Q)) := by
  intro a b
  let G (x : Sample n) := f.val P q x * conj (f.val Q q x)
  let U (x : Sample n) := f.val (pderiv i P) q x * conj (f.val Q q x)
  let B (x : Sample n) := f.val P q x * conj (f.val (pderiv i Q) q x)
  let D (s : ℂ) (x : Sample n) := s * U x + conj s * B x
  have hi := f.inner_int q P Q
  have hu := f.inner_int q (pderiv i P) Q
  have hb := f.inner_int q P (pderiv i Q)
  have hd (s : ℂ) : Integrable (D s) (law n) :=
    (hu.const_mul s).add (hb.const_mul (conj s))
  have hg (s : ℂ) : (∫ x, D s x ∂law n) =
      s * f.inner q (pderiv i P) Q + conj s * f.inner q P (pderiv i Q) := by
    unfold D U B inner
    rw [integral_add (hu.const_mul s) (hb.const_mul _), integral_const_mul, integral_const_mul]
  have hs : IsCompact ({q} : Set ℝ) := isCompact_singleton
  have hr := (f.regular_val hs P).mul (f.regular_val hs Q).conj
  have hx := ((Regular.fst i).mul hr).integrable (Set.mem_singleton q)
  have hy := ((Regular.snd i).mul hr).integrable (Set.mem_singleton q)
  have ex := stein_fst i G (D a) hi (hd a) hx fun x ↦ by
    simpa only [G, D, U, B, Function.update_eq_self, a] using!
      f.pair_path q P Q i (c := fun t ↦ (Function.update x.1 i t, x.2)) (f.Z_fst q i x)
  have ey := stein_snd i G (D b) hi (hd b) hy fun x ↦ by
    simpa only [G, D, U, B, Function.update_eq_self, b] using!
      f.pair_path q P Q i (c := fun t ↦ (x.1, Function.update x.2 i t)) (f.Z_snd q i x)
  change (∫ x, D a x ∂law n) = ∫ x, (x.1 i : ℂ) * G x ∂law n at ex
  change (∫ x, D b x ∂law n) = ∫ x, (x.2 i : ℂ) * G x ∂law n at ey
  rw [← hg a, ← hg b, ex, ey, ← integral_const_mul, ← integral_const_mul,
    ← integral_add (hx.const_mul a) (hy.const_mul b), inner]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [val, map_mul, eval_X, Z, ellipse, a, b]
  ring

theorem inner_raise (hq : 1 ≤ q) (i : Fin n) :
    f.inner q (X i * P - pderiv i P) Q =
      (q : ℂ)^f.w i * f.inner q P (pderiv i Q) := by
  have ha : (major (f.w i) q : ℂ)^2 = ((q : ℂ)^f.w i + 1) / 2 := by
    have := one_le_pow₀ hq (n := f.w i)
    rw [← ofReal_pow, major, Real.sq_sqrt (by linarith)]
    simp only [ofReal_div, ofReal_add, ofReal_one, ofReal_pow, ofReal_ofNat]
  have hb : (minor (f.w i) q : ℂ)^2 = ((q : ℂ)^f.w i - 1) / 2 := by
    have := one_le_pow₀ hq (n := f.w i)
    rw [← ofReal_pow, minor, Real.sq_sqrt (by linarith)]
    simp only [ofReal_div, ofReal_sub, ofReal_one, ofReal_pow, ofReal_ofNat]
  rw [inner_sub, inner_aux]
  simp only [conj_ofReal, map_mul, conj_I]
  linear_combination
    (f.inner q (pderiv i P) Q + f.inner q P (pderiv i Q)) * ha +
    Complex.I^2 * (f.inner q (pderiv i P) Q - f.inner q P (pderiv i Q)) * hb +
    (((q : ℂ)^f.w i - 1) / 2 * (f.inner q (pderiv i P) Q - f.inner q P (pderiv i Q))) *
      Complex.I_sq

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
