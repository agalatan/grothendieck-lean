import Grothe.LowerAnalytic.HalfTiltHolomorphicFlow

/-!
# The second insertion and its pointwise differential identity

Multiply the first observable by e conj(P). Its second conjugate derivative
contains exactly (s²g)″ = 2(sg)′ + s(sg)″. With insertion H=A this leaves
the nonnegative measure |A|² times a radial test. All polynomial arguments
and Gaussian coordinates are those of the first insertion.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MvPolynomial Complex
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

def Test.kernel₂ (t : Test) (s : ℝ) : ℝ := 2 * t.psi s + s * t.kernel s

namespace Flow

variable {n : ℕ} (f : Flow n) {q : ℝ}

def G₂ (q : ℝ) (x : Sample n) := f.G q x * factor q * conj (f.p q x)
def U₂ (i : Fin n) (q : ℝ) (x : Sample n) := f.U i q x * factor q * conj (f.p q x)
def B₂ (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.B i q x * factor q * conj (f.p q x) + f.G q x * factor q * conj (f.u i q x)
def T₂ (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.T i q x * factor q * conj (f.p q x) + f.U i q x * factor q * conj (f.u i q x)
def D₂ (i : Fin n) (q : ℝ) (x : Sample n) :=
  f.D i q x * factor q * conj (f.p q x) + 2 * (f.B i q x * factor q * conj (f.u i q x)) +
    f.G q x * factor q * conj (f.v i q x)

def G₂' (q : ℝ) (x : Sample n) : ℂ :=
  f.h q x * factor' q * factor q * conj (f.p q x)^2 *
    ((f.test.psi (factor q * ‖f.p q x‖^2) : ℂ) + f.test.g (factor q * ‖f.p q x‖^2)) +
    ∑ i, (f.V q x i * f.U₂ i q x + conj (f.V q x i) * f.B₂ i q x)

def remainder₂ (i : Fin n) (q : ℝ) (x : Sample n) : ℂ :=
  rotation (f.w i) q * ((x.2 i : ℂ) * alongX (major (f.w i) q) (f.U₂ i q x) (f.B₂ i q x) -
    (x.1 i : ℂ) * alongY (minor (f.w i) q) (f.U₂ i q x) (f.B₂ i q x)) -
    (correction (f.w i) q (x.1 i) (x.2 i) * f.B₂ i q x - f.D₂ i q x)

def source₂ (q : ℝ) (x : Sample n) : ℂ :=
  f.h q x * (factor q : ℂ)^2 * conj (f.A q x) *
    f.test.kernel₂ (factor q * ‖f.p q x‖^2)

theorem conj_deriv {F : ℝ → ℂ} {a : ℂ} {t : ℝ} (h : HasDerivAt F a t) :
    HasDerivAt (fun r ↦ conj (F r)) (conj a) t :=
  conjCLE.toContinuousLinearMap.hasFDerivAt.comp_hasDerivAt t h

theorem hasDerivAt_G₂ (hq : 1 < q) (x : Sample n) :
    HasDerivAt (fun t ↦ f.G₂ t x) (f.G₂' q x) q := by
  have hq' : 0 < q := by linarith
  have he : HasDerivAt factor (factor' q) q := by
    simpa [factor'] using! (hasDerivAt_pow 3 q).inv (by positivity)
  have hp := conj_deriv (f.hasDerivAt_val hq f.P x)
  refine (((f.hasDerivAt_G hq x).mul he.ofReal_comp).mul hp).congr_deriv ?_
  have hs : (∑ i, (f.V q x i * f.U₂ i q x + conj (f.V q x i) * f.B₂ i q x)) =
      (∑ i, (f.V q x i * f.U i q x + conj (f.V q x i) * f.B i q x)) *
        (factor q : ℂ) * conj (f.p q x) +
      f.G q x * factor q * conj (∑ i, f.u i q x * f.V q x i) := by
    simp only [map_sum, map_mul, Finset.mul_sum, Finset.sum_mul, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    unfold B₂ U₂
    ring
  rw [G₂', hs]
  simp only [Pi.mul_apply, G', G, Test.value, p, u]
  ring

private theorem eqs₂ (q : ℝ) (x : Sample n) :
    (∑ i, (f.w i : ℂ) * (conj (f.Z q x i) * conj (f.u i q x) - conj (f.v i q x))) =
      3 * conj (f.p q x) ∧
    (∑ i, (f.w i : ℂ) * (conj (f.u i q x) ^ 2)) = conj (f.A q x) := by
  have hn := congrArg (eval (f.Z q x)) f.eigen
  simp only [map_sum, map_mul, eval_C, map_sub, eval_X] at hn
  constructor
  · simpa only [map_sum, map_mul, map_sub, map_natCast, map_ofNat] using!
      congrArg (conj : ℂ → ℂ) hn
  · simp only [A, map_sum, map_mul, map_pow, map_natCast]

private theorem factor_scale₂ (hq : 1 < q) :
    (q : ℂ) * factor' q = -3 * (factor q : ℂ) := by
  have hq' : 0 < q := by linarith
  unfold factor factor'
  have hq0 : (q : ℂ) ≠ 0 := ofReal_ne_zero.mpr hq'.ne'
  push_cast
  field_simp

set_option maxHeartbeats 800000 in
theorem second_identity (hq : 1 < q) (x : Sample n) :
    (q : ℂ) * f.G₂' q x = -f.source₂ q x + ∑ i, (f.w i : ℂ) * f.remainder₂ i q x := by
  obtain ⟨he, ha⟩ := f.eqs₂ q x
  let L : ℂ := f.h q x * (factor q : ℂ)^2 * conj (f.p q x) *
    ((f.test.psi (factor q * ‖f.p q x‖^2) : ℂ) + f.test.g (factor q * ‖f.p q x‖^2))
  let K : ℂ := f.h q x * (factor q : ℂ)^2 * f.test.kernel₂ (factor q * ‖f.p q x‖^2)
  have he' : (q : ℂ) * (f.h q x * factor' q * factor q * conj (f.p q x)^2 *
      ((f.test.psi (factor q * ‖f.p q x‖^2) : ℂ) + f.test.g (factor q * ‖f.p q x‖^2))) =
      -L * ∑ i, (f.w i : ℂ) * (conj (f.Z q x i) * conj (f.u i q x) - conj (f.v i q x)) := by
    rw [he]
    unfold L
    linear_combination f.h q x * (factor q : ℂ) * conj (f.p q x)^2 *
      ((f.test.psi (factor q * ‖f.p q x‖^2) : ℂ) + f.test.g (factor q * ‖f.p q x‖^2)) *
        factor_scale₂ hq
  have ha' : -f.source₂ q x = -K * ∑ i, (f.w i : ℂ) * conj (f.u i q x)^2 := by
    rw [ha]
    unfold source₂ K
    ring
  unfold G₂'
  rw [mul_add, he', ha', Finset.mul_sum, Finset.mul_sum, Finset.mul_sum,
    ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  unfold V
  rw [split_speed (f.hw i) hq]
  unfold remainder₂ Z B₂ D₂ G B D Test.diagonal Test.back Test.value L K Test.kernel₂
  simp only [ofReal_add, ofReal_mul, ofReal_pow, ofReal_ofNat, ← mul_conj']
  ring

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
