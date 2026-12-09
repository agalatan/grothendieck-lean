import Mathlib.Analysis.Calculus.Deriv.Inv
import Grothe.LowerAnalytic.HalfTiltHolomorphicJet
import Grothe.LowerAnalytic.HalfTiltHolomorphicScale

/-!
# Pointwise polarized flow for a cubic eigenpolynomial

Under elliptic scaling by Q, set e = Q⁻³. Differentiating
H e conj(P) g(e ‖P‖²) leaves just one second bar derivative after
discarding the zero-mean rotation and Gaussian divergence. The derivative
of the holomorphic insertion H belongs entirely to these remainders.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

open MvPolynomial Complex
open scoped ComplexConjugate

abbrev Sample (n : ℕ) := (Fin n → ℝ) × (Fin n → ℝ)

/-- P is the lifted cubic. No eigenvalue equation is needed for the insertion H. -/
structure Flow (n : ℕ) where
  w : Fin n → ℕ
  hw : ∀ i, 0 < w i
  P : MvPolynomial (Fin n) ℂ
  H : MvPolynomial (Fin n) ℂ
  eigen : ∑ i, C (w i : ℂ) * (X i * pderiv i P - pderiv i (pderiv i P)) = C 3 * P
  test : Test

def factor (q : ℝ) := (q ^ 3)⁻¹
def factor' (q : ℝ) := -(3 * q ^ 2) / (q ^ 3) ^ 2

namespace Flow

variable {n : ℕ} (f : Flow n) {q : ℝ}

def Z (q : ℝ) (x : Sample n) (i : Fin n) : ℂ := ellipse (f.w i) q (x.1 i) (x.2 i)
def V (q : ℝ) (x : Sample n) (i : Fin n) : ℂ := speed (f.w i) q (x.1 i) (x.2 i)
def val (P : MvPolynomial (Fin n) ℂ) (q : ℝ) (x : Sample n) : ℂ := eval (f.Z q x) P
def p := f.val f.P
def h := f.val f.H
def u (i : Fin n) := f.val (pderiv i f.P)
def v (i : Fin n) := f.val (pderiv i (pderiv i f.P))
def b (i : Fin n) := f.val (pderiv i f.H)
def A (q : ℝ) (x : Sample n) : ℂ := ∑ i, (f.w i : ℂ) * f.u i q x ^ 2
def G (q : ℝ) (x : Sample n) := f.test.value (factor q) (f.p q x) (f.h q x)
def U (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.test.front (factor q) (f.p q x) (f.h q x) (f.u i q x) (f.b i q x)
def B (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.test.back (factor q) (f.p q x) (f.h q x) (f.u i q x)
def T (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.test.cross (factor q) (f.p q x) (f.h q x) (f.u i q x) (f.b i q x)
def D (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.test.diagonal (factor q) (f.p q x) (f.h q x) (f.u i q x) (f.v i q x)
def G' (q : ℝ) (x : Sample n) : ℂ :=
  f.h q x * factor' q * conj (f.p q x) * f.test.psi (factor q * ‖f.p q x‖^2) +
    ∑ i, (f.V q x i * f.U i q x + conj (f.V q x i) * f.B i q x)
def remainder (i : Fin n) (q : ℝ) (x : Sample n) : ℂ :=
  rotation (f.w i) q * ((x.2 i : ℂ) * alongX (major (f.w i) q) (f.U i q x) (f.B i q x) -
    (x.1 i : ℂ) * alongY (minor (f.w i) q) (f.U i q x) (f.B i q x)) -
    (correction (f.w i) q (x.1 i) (x.2 i) * f.B i q x - f.D i q x)

/-- The sole surviving term. Here kernel s = 2 g′(s) + s g″(s). -/
def source (q : ℝ) (x : Sample n) : ℂ :=
  f.h q x * (factor q : ℂ)^2 * f.p q x * conj (f.A q x) *
    f.test.kernel (factor q * ‖f.p q x‖^2)

theorem hasDerivAt_val (hq : 1 < q) (P : MvPolynomial (Fin n) ℂ) (x : Sample n) :
    HasDerivAt (fun t ↦ f.val P t x)
      (∑ i, f.val (pderiv i P) q x * f.V q x i) q :=
  hasDerivAt_eval P (z := fun t ↦ f.Z t x) (z' := f.V q x)
    (fun i ↦ hasDerivAt_ellipse (f.hw i) hq _ _)

theorem hasDerivAt_G (hq : 1 < q) (x : Sample n) :
    HasDerivAt (fun t ↦ f.G t x) (f.G' q x) q := by
  have hq' : 0 < q := by linarith
  have he : HasDerivAt factor (factor' q) q := by
    simpa [factor'] using! (hasDerivAt_pow 3 q).inv (by positivity)
  refine (f.test.value_path he (f.hasDerivAt_val hq f.P x)
    (f.hasDerivAt_val hq f.H x)).congr_deriv ?_
  unfold G' U B Test.front Test.back h p b u
  simp only [map_sum, map_mul, Finset.sum_mul, Finset.mul_sum, ← Finset.sum_add_distrib, mul_add]
  rw [add_assoc, ← Finset.sum_add_distrib]
  exact congrArg₂ (· + ·) rfl (Finset.sum_congr rfl fun _ _ ↦ by ring)

private theorem eqs (q : ℝ) (x : Sample n) :
    (∑ i, (f.w i : ℂ) * (conj (f.Z q x i) * conj (f.u i q x) - conj (f.v i q x))) =
      3 * conj (f.p q x) ∧
    (∑ i, (f.w i : ℂ) * (conj (f.u i q x) ^ 2)) = conj (f.A q x) := by
  have hn := congrArg (eval (f.Z q x)) f.eigen
  simp only [map_sum, map_mul, eval_C, map_sub, eval_X] at hn
  constructor
  · simpa only [map_sum, map_mul, map_sub, map_natCast, map_ofNat] using!
      congrArg (conj : ℂ → ℂ) hn
  · simp only [A, map_sum, map_mul, map_pow, map_natCast]

private theorem factor_scale (hq : 1 < q) :
    (q : ℂ) * factor' q = -3 * (factor q : ℂ) := by
  have hq' : 0 < q := by linarith
  unfold factor factor'
  have hq0 : (q : ℂ) ≠ 0 := ofReal_ne_zero.mpr hq'.ne'
  push_cast
  field_simp

set_option maxHeartbeats 800000 in
theorem polarized_identity (hq : 1 < q) (x : Sample n) :
    (q : ℂ) * f.G' q x = -f.source q x + ∑ i, (f.w i : ℂ) * f.remainder i q x := by
  obtain ⟨he, ha⟩ := f.eqs q x
  let L : ℂ := f.h q x * factor q * f.test.psi (factor q * ‖f.p q x‖^2)
  let K : ℂ := f.h q x * (factor q : ℂ)^2 * f.p q x *
    f.test.kernel (factor q * ‖f.p q x‖^2)
  have he' : (q : ℂ) * (f.h q x * factor' q * conj (f.p q x) *
      f.test.psi (factor q * ‖f.p q x‖^2)) =
      -L * ∑ i, (f.w i : ℂ) * (conj (f.Z q x i) * conj (f.u i q x) - conj (f.v i q x)) := by
    rw [he]
    unfold L
    linear_combination f.h q x * conj (f.p q x) *
      (f.test.psi (factor q * ‖f.p q x‖^2) : ℂ) * factor_scale hq
  have ha' : -f.source q x = -K * ∑ i, (f.w i : ℂ) * conj (f.u i q x) ^ 2 := by
    rw [ha]
    unfold source K
    ring
  unfold G'
  rw [mul_add, he', ha', Finset.mul_sum, Finset.mul_sum, Finset.mul_sum,
    ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  unfold V
  rw [split_speed (f.hw i) hq]
  unfold remainder Z B D Test.diagonal Test.back L K
  ring

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
