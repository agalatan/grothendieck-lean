import Grothe.Chaos.Third.Moments
import Grothe.Chaos.Core.Stein
import Grothe.Chaos.SOS.Sylvester

/-!
# Piecewise-`C¹` Gaussian Stein calculus and Sylvester PSD cones for real third chaos

Specializes the shared degree-generic `Core.Stein` integration-by-parts engine (`PolyBoundC1`,
`PolyBoundC1.chaos_stein_F`, `PolyBoundC1.stein_ouL`) and `SOS.Sylvester` PSD completions to
real third Wiener chaos (`d = 3`, `halfLineEven` brackets on `r = |F(x)|`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial Grothe.Chaos.Core Grothe.Chaos.SOS

namespace Grothe.Chaos.Third

export Grothe.Chaos.Core (PolyBoundC1)

noncomputable section

/-! ### Section 1: Real sign function and `C¹` odd/even extensions -/

/-- Real sign function `sgn(t) ∈ {-1, 0, 1}`. -/
def realSgn (t : ℝ) : ℝ :=
  if 0 < t then 1 else if t < 0 then -1 else 0

@[simp] lemma realSgn_zero : realSgn 0 = 0 := by simp [realSgn]

lemma realSgn_of_pos {t : ℝ} (ht : 0 < t) : realSgn t = 1 := by simp [realSgn, ht]

lemma realSgn_of_neg {t : ℝ} (ht : t < 0) : realSgn t = -1 := by
  have hnp : ¬ 0 < t := not_lt.2 ht.le
  simp [realSgn, hnp, ht]

lemma realSgn_sq_le_one (t : ℝ) : realSgn t ^ 2 ≤ 1 := by
  unfold realSgn; split_ifs <;> norm_num

lemma abs_realSgn_le_one (t : ℝ) : |realSgn t| ≤ 1 := by
  unfold realSgn; split_ifs <;> norm_num

lemma mul_realSgn_self (t : ℝ) : t * realSgn t = |t| := by
  rcases lt_trichotomy 0 t with h | rfl | h
  · rw [realSgn_of_pos h, mul_one, abs_of_pos h]
  · simp
  · rw [realSgn_of_neg h, abs_of_neg h]; ring

/-- Odd extension `t ↦ realSgn(t) G(|t|)` of `G : ℝ → ℝ`. -/
def oddExt (G : ℝ → ℝ) (t : ℝ) : ℝ := realSgn t * G |t|

/-- Even extension `t ↦ H(|t|)` of `H : ℝ → ℝ`. -/
def evenExt (H : ℝ → ℝ) (t : ℝ) : ℝ := H |t|

lemma oddExt_eq_core {G : ℝ → ℝ} (hG0 : G 0 = 0) (t : ℝ) :
    oddExt G t = Core.oddExt G t := by
  rcases lt_trichotomy 0 t with hpos | rfl | hneg
  · rw [oddExt, Core.oddExt, realSgn_of_pos hpos, sgnR_of_pos hpos]
  · simp [oddExt, Core.oddExt, hG0]
  · rw [oddExt, Core.oddExt, realSgn_of_neg hneg, sgnR_of_neg hneg]

theorem hasDerivAt_oddExt {G φ : ℝ → ℝ} (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0)
    (t : ℝ) : HasDerivAt (oddExt G) (φ |t|) t := by
  have hfun : oddExt G = Core.oddExt G := funext (oddExt_eq_core hG0)
  rw [hfun]
  exact Core.hasDerivAt_oddExt hG hG0 t

theorem hasDerivAt_evenExt {H ψ : ℝ → ℝ} (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0)
    (t : ℝ) : HasDerivAt (evenExt H) (realSgn t * ψ |t|) t := by
  have hd : HasDerivAt (evenExt H) (sgnR t * ψ |t|) t := Core.hasDerivAt_evenExt hH hψ0 t
  refine hd.congr_deriv ?_
  rcases lt_trichotomy 0 t with hpos | rfl | hneg
  · rw [sgnR_of_pos hpos, realSgn_of_pos hpos]
  · simp [hψ0]
  · rw [sgnR_of_neg hneg, realSgn_of_neg hneg]

lemma polyBoundC1_oddExt {G φ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |G r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |φ r| ≤ M * (1 + r ^ (2 * k))) :
    PolyBoundC1 (oddExt G) (fun t ↦ φ |t|) M k := by
  have hfun : oddExt G = Core.oddExt G := funext (oddExt_eq_core hG0)
  rw [hfun]
  exact Core.polyBoundC1_oddExt hG hG0 hM hb hb'

lemma polyBoundC1_evenExt {H ψ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |H r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |ψ r| ≤ M * (1 + r ^ (2 * k))) :
    PolyBoundC1 (evenExt H) (fun t ↦ realSgn t * ψ |t|) M k where
  deriv := hasDerivAt_evenExt hH hψ0
  nonneg := hM
  bound t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    simpa [evenExt, hpow] using hb |t| (abs_nonneg t)
  bound' t := by
    have hpow : |t| ^ (2 * k) = t ^ (2 * k) := by rw [pow_mul, pow_mul, sq_abs]
    calc |realSgn t * ψ (|t|)| = |realSgn t| * |ψ (|t|)| := abs_mul _ _
      _ ≤ 1 * (M * (1 + |t| ^ (2 * k))) :=
        mul_le_mul (abs_realSgn_le_one t) (hb' |t| (abs_nonneg t)) (abs_nonneg _) zero_le_one
      _ = M * (1 + t ^ (2 * k)) := by rw [one_mul, hpow]

/-! ### Section 2: Third-chaos specialization of universal Stein IBP -/

/-- **Universal Stein Identity A** for `d = 3`: for `ouL F = -3 F` and any polynomial `W`,
`E[(3 τ g'(F) - 3 F g(F)) W + Γ(F, W) g(F)] = 0`. -/
theorem _root_.Grothe.Chaos.Core.PolyBoundC1.chaos3_stein_F {d : ℕ} {g g' : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hg : PolyBoundC1 g g' M k) {F : MvPolynomial (Fin d) ℝ} (hF : ouL F = -(3 * F))
    (W : MvPolynomial (Fin d) ℝ) :
    ∫ x, ((3 * eval x (tauP F) * g' (eval x F) - 3 * eval x F * g (eval x F)) * eval x W
        + eval x (gam F W) * g (eval x F)) ∂(stdGaussian d) = 0 := by
  have hst := hg.chaos_stein_F (m := 3) (by simpa using hF) W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  have htau : 3 * eval x (tauP F) = eval x (gam F F) := by
    unfold tauP; simp only [map_mul, eval_C]; ring
  push_cast
  rw [htau]

/-! ### Section 3: Zero-mean Malliavin–Stein brackets on `r = |F(x)|` -/

section brackets

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ}

theorem chaos3_odd_bracket {G φ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hF : ouL F = -(3 * F)) (W : MvPolynomial (Fin d) ℝ)
    (hG : ∀ r, HasDerivAt G (φ r) r) (hG0 : G 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |G r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |φ r| ≤ M * (1 + r ^ (2 * k))) :
    ∫ x, ((3 * eval x (tauP F) * φ |eval x F| - 3 * |eval x F| * G |eval x F|) * eval x W
        + realSgn (eval x F) * eval x (gam F W) * G |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg := polyBoundC1_oddExt hG hG0 hM hb hb'
  have hst := hg.chaos3_stein_F hF W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  have hmul : eval x F * oddExt G (eval x F) = |eval x F| * G |eval x F| := by
    unfold oddExt
    rw [← mul_assoc, mul_realSgn_self]
  unfold oddExt at *
  linear_combination 3 * eval x W * hmul

theorem chaos3_even_bracket {H ψ : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (F W : MvPolynomial (Fin d) ℝ)
    (hH : ∀ r, HasDerivAt H (ψ r) r) (hψ0 : ψ 0 = 0) (hM : 0 ≤ M)
    (hb : ∀ r, 0 ≤ r → |H r| ≤ M * (1 + r ^ (2 * k)))
    (hb' : ∀ r, 0 ≤ r → |ψ r| ≤ M * (1 + r ^ (2 * k))) :
    ∫ x, (realSgn (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  have hg := polyBoundC1_evenExt hH hψ0 hM hb hb'
  have hst := hg.stein_ouL F W
  refine Eq.trans (integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)) hst
  unfold evenExt; ring

end brackets

/-! ### Section 4: Sylvester leading-minor PSD completions (`2 × 2`, `3 × 3`, `4 × 4`) -/

lemma quad2_nonneg {a00 a01 a11 x0 x1 : ℝ} (hd1 : 0 < a00) (hd2 : 0 ≤ a00 * a11 - a01 ^ 2) :
    0 ≤ a00 * x0 ^ 2 + 2 * a01 * (x0 * x1) + a11 * x1 ^ 2 := by
  have h := sym2_nonneg_of_minors (a00 := a11) (a01 := a01) (a11 := a00) hd1
    (by convert hd2 using 1; ring) x1 x0
  exact h.trans_eq (by ring)

/-- Exact `3 × 3` determinant of a symmetric matrix. -/
def symDet3 (a00 a01 a02 a11 a12 a22 : ℝ) : ℝ :=
  a00 * (a11 * a22 - a12 ^ 2) - a01 * (a01 * a22 - a12 * a02) + a02 * (a01 * a12 - a11 * a02)

lemma quad3_nonneg {a00 a01 a02 a11 a12 a22 x0 x1 x2 : ℝ}
    (hd1 : 0 < a00) (hd2 : 0 < a00 * a11 - a01 ^ 2)
    (hd3 : 0 ≤ symDet3 a00 a01 a02 a11 a12 a22) :
    0 ≤ a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a12 * (x1 * x2) := by
  have h := sym3_nonneg_of_minors (a00 := a22) (a01 := a12) (a02 := a02)
    (a11 := a11) (a12 := a01) (a22 := a00) hd1 (by convert hd2 using 1; ring)
    (by convert hd3 using 1; unfold symDet3; ring) x2 x1 x0
  exact h.trans_eq (by ring)

/-- Exact `4 × 4` determinant of a symmetric matrix. -/
def symDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ) : ℝ :=
  a00 * (a11 * (a22 * a33 - a23 ^ 2) - a12 * (a12 * a33 - a23 * a13)
      + a13 * (a12 * a23 - a22 * a13))
    - a01 * (a01 * (a22 * a33 - a23 ^ 2) - a12 * (a02 * a33 - a23 * a03)
      + a13 * (a02 * a23 - a22 * a03))
    + a02 * (a01 * (a12 * a33 - a13 * a23) - a11 * (a02 * a33 - a03 * a23)
      + a13 * (a02 * a13 - a12 * a03))
    - a03 * (a01 * (a12 * a23 - a22 * a13) - a11 * (a02 * a23 - a22 * a03)
      + a12 * (a02 * a13 - a12 * a03))

lemma quad4_nonneg {a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 x0 x1 x2 x3 : ℝ}
    (hd1 : 0 < a00) (hd2 : 0 < a00 * a11 - a01 ^ 2)
    (hd3 : 0 < symDet3 a00 a01 a02 a11 a12 a22)
    (hd4 : 0 ≤ symDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) :
    0 ≤ a00 * x0 ^ 2 + a11 * x1 ^ 2 + a22 * x2 ^ 2 + a33 * x3 ^ 2
      + 2 * a01 * (x0 * x1) + 2 * a02 * (x0 * x2) + 2 * a03 * (x0 * x3)
      + 2 * a12 * (x1 * x2) + 2 * a13 * (x1 * x3) + 2 * a23 * (x2 * x3) := by
  have h := sym4_nonneg_of_minors (a00 := a33) (a01 := a23) (a02 := a13) (a03 := a03)
    (a11 := a22) (a12 := a12) (a13 := a02) (a22 := a11) (a23 := a01) (a33 := a00)
    hd1 (by convert hd2 using 1; ring) (by convert hd3 using 1; unfold symDet3; ring)
    (by convert hd4 using 1; unfold symDet4; ring) x3 x2 x1 x0
  exact h.trans_eq (by ring)

end

end Grothe.Chaos.Third
