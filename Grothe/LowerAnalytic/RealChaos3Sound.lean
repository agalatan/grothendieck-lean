import Grothe.LowerAnalytic.RealChaos3Brackets
import Grothe.LowerAnalytic.RealChaos3RowCheck
import Grothe.LowerAnalytic.RadiusCheck

/-!
# Analytic Soundness of the Uniform-Integer Real Third-Chaos SOS Row Checker

This module proves `realChaos3Row_sound`: whenever `checkRealChaos3Row r claimBound = true`, every
nonzero real third Wiener chaos polynomial `F : MvPolynomial (Fin d) ℝ` (`Chaos3 F`) with unit
variance `gaussE d (F * F) = 1` and fourth-cumulant invariant `rcS (gaussE d) F ∈ [r.sLo, r.sHi]`
satisfies the strict `L¹` bound

`∫ x, |eval x F| ∂(stdGaussian d) < (claimBound : ℝ)`.

* **Sylvester Cholesky completion (`quad3_nonneg_of_minors`, `quad4_nonneg_of_minors`):** pure
  polynomial Schur-complement identities certify nonnegativity of `3 × 3` and `4 × 4` symmetric
  quadratic forms from positive leading minors (`M₁, M₂ > 0` and `M₃ ≥ 0`, or `M₁, M₂, M₃ > 0`
  and `M₄ ≥ 0`).
* **Single-pass spline chain soundness (`checkRC3Chain_sound`):** constructs the seven globally
  `C¹(ℝ)` radial test splines (`G₁, G₂, G₃, G₈, H₄, H₇, H₉`) and proves pointwise domination
  `|eval x F| ≤ eval x (rcRawBasePoly r F) + ∑ₖ Brₖ(x)` on all `40` interior cells and the
  infinite tail `[r_K, ∞)`.
* **Expectation and 4-corner envelope (`realChaos3Row_sound`):** integrates under `stdGaussian d`
  via the zero-mean bracket theorems of `RealChaos3Brackets.lean` and the moment inequalities of
  `RealChaos3Moments.lean`, applies algebraic convexity of `s²`, `s^{3/2}`, and `s^{5/2}`, and
  reduces to the four `(s_*, θ_*)` corners verified by `checkRC3Corner`.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open Finset MeasureTheory MvPolynomial

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### Determinants and Sylvester Cholesky Completion (`3 × 3` and `4 × 4`) -/

def det2R (a00 a01 a10 a11 : ℝ) : ℝ :=
  a00 * a11 - a01 * a10

def det3R (a00 a01 a02 a10 a11 a12 a20 a21 a22 : ℝ) : ℝ :=
  a00 * det2R a11 a12 a21 a22 - a01 * det2R a10 a12 a20 a22 + a02 * det2R a10 a11 a20 a21

def det4SymR (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ) : ℝ :=
  a00 * det3R a11 a12 a13 a12 a22 a23 a13 a23 a33
    - a01 * det3R a01 a12 a13 a02 a22 a23 a03 a23 a33
    + a02 * det3R a01 a11 a13 a02 a12 a23 a03 a13 a33
    - a03 * det3R a01 a11 a12 a02 a12 a22 a03 a13 a23

lemma evalInt_pDet2 (a00 a01 a10 a11 : List Int) (x : ℝ) :
    evalInt (pDet2 a00 a01 a10 a11) x
      = det2R (evalInt a00 x) (evalInt a01 x) (evalInt a10 x) (evalInt a11 x) := by
  simp only [pDet2, det2R, evalInt_sub, evalInt_mul]

lemma evalInt_pDet3 (a00 a01 a02 a10 a11 a12 a20 a21 a22 : List Int) (x : ℝ) :
    evalInt (pDet3 a00 a01 a02 a10 a11 a12 a20 a21 a22) x
      = det3R (evalInt a00 x) (evalInt a01 x) (evalInt a02 x)
          (evalInt a10 x) (evalInt a11 x) (evalInt a12 x)
          (evalInt a20 x) (evalInt a21 x) (evalInt a22 x) := by
  simp only [pDet3, det3R, evalInt_add, evalInt_sub, evalInt_mul, evalInt_pDet2]

lemma evalInt_pDet4Sym (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) (x : ℝ) :
    evalInt (pDet4Sym a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) x
      = det4SymR (evalInt a00 x) (evalInt a01 x) (evalInt a02 x) (evalInt a03 x)
          (evalInt a11 x) (evalInt a12 x) (evalInt a13 x)
          (evalInt a22 x) (evalInt a23 x) (evalInt a33 x) := by
  simp only [pDet4Sym, det4SymR, evalInt_add, evalInt_sub, evalInt_mul, evalInt_pDet3]

def quad3SymR (a00 a01 a02 a11 a12 a22 z0 z1 z2 : ℝ) : ℝ :=
  a00 * z0 ^ 2 + a11 * z1 ^ 2 + a22 * z2 ^ 2
    + 2 * a01 * z0 * z1 + 2 * a02 * z0 * z2 + 2 * a12 * z1 * z2

def quad4SymR (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 z0 z1 z2 z3 : ℝ) : ℝ :=
  a00 * z0 ^ 2 + a11 * z1 ^ 2 + a22 * z2 ^ 2 + a33 * z3 ^ 2
    + 2 * a01 * z0 * z1 + 2 * a02 * z0 * z2 + 2 * a03 * z0 * z3
    + 2 * a12 * z1 * z2 + 2 * a13 * z1 * z3 + 2 * a23 * z2 * z3

lemma quad3_nonneg_of_minors {a00 a01 a02 a11 a12 a22 : ℝ}
    (hm1 : 0 < a00) (hm2 : 0 < det2R a00 a01 a01 a11)
    (hm3 : 0 ≤ det3R a00 a01 a02 a01 a11 a12 a02 a12 a22) (z0 z1 z2 : ℝ) :
    0 ≤ quad3SymR a00 a01 a02 a11 a12 a22 z0 z1 z2 := by
  set d2 := det2R a00 a01 a01 a11
  set d3 := det3R a00 a01 a02 a01 a11 a12 a02 a12 a22
  have hpos : 0 < a00 * d2 := mul_pos hm1 hm2
  have hid : (a00 * d2) * quad3SymR a00 a01 a02 a11 a12 a22 z0 z1 z2
      = d2 * (a00 * z0 + a01 * z1 + a02 * z2) ^ 2
        + (d2 * z1 + (a00 * a12 - a01 * a02) * z2) ^ 2
        + a00 * d3 * z2 ^ 2 := by
    simp only [d2, d3, det3R, det2R, quad3SymR]; ring
  have hrhs : 0 ≤ d2 * (a00 * z0 + a01 * z1 + a02 * z2) ^ 2
      + (d2 * z1 + (a00 * a12 - a01 * a02) * z2) ^ 2
      + a00 * d3 * z2 ^ 2 := by
    have : 0 ≤ a00 * d3 * z2 ^ 2 := mul_nonneg (mul_nonneg hm1.le hm3) (sq_nonneg z2)
    positivity
  rw [← hid] at hrhs
  exact nonneg_of_mul_nonneg_right hrhs hpos

lemma quad4_nonneg_of_minors {a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ}
    (hm1 : 0 < a00)
    (hm2 : 0 < det2R a00 a01 a01 a11)
    (hm3 : 0 < det3R a00 a01 a02 a01 a11 a12 a02 a12 a22)
    (hm4 : 0 ≤ det4SymR a00 a01 a02 a03 a11 a12 a13 a22 a23 a33)
    (z0 z1 z2 z3 : ℝ) :
    0 ≤ quad4SymR a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 z0 z1 z2 z3 := by
  let b11 := a00 * a11 - a01 ^ 2
  let b12 := a00 * a12 - a01 * a02
  let b13 := a00 * a13 - a01 * a03
  let b22 := a00 * a22 - a02 ^ 2
  let b23 := a00 * a23 - a02 * a03
  let b33 := a00 * a33 - a03 ^ 2
  have hb1 : 0 < b11 := by simpa [b11, det2R, sq] using hm2
  have hb2 : 0 < det2R b11 b12 b12 b22 := by
    have hid : det2R b11 b12 b12 b22 = a00 * det3R a00 a01 a02 a01 a11 a12 a02 a12 a22 := by
      simp only [b11, b12, b22, det2R, det3R]; ring
    rw [hid]; exact mul_pos hm1 hm3
  have hb3 : 0 ≤ det3R b11 b12 b13 b12 b22 b23 b13 b23 b33 := by
    have hid : det3R b11 b12 b13 b12 b22 b23 b13 b23 b33
        = a00 ^ 2 * det4SymR a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 := by
      simp only [b11, b12, b13, b22, b23, b33, det3R, det2R, det4SymR]; ring
    rw [hid]; exact mul_nonneg (sq_nonneg a00) hm4
  have hq3 := quad3_nonneg_of_minors hb1 hb2 hb3 z1 z2 z3
  have hid : a00 * quad4SymR a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 z0 z1 z2 z3
      = (a00 * z0 + a01 * z1 + a02 * z2 + a03 * z3) ^ 2
        + quad3SymR b11 b12 b13 b22 b23 b33 z1 z2 z3 := by
    simp only [b11, b12, b13, b22, b23, b33, quad4SymR, quad3SymR]; ring
  have hrhs : 0 ≤ (a00 * z0 + a01 * z1 + a02 * z2 + a03 * z3) ^ 2
      + quad3SymR b11 b12 b13 b22 b23 b33 z1 z2 z3 := add_nonneg (sq_nonneg _) hq3
  rw [← hid] at hrhs
  exact nonneg_of_mul_nonneg_right hrhs hm1

/-! ### Real Evaluation of Unreduced Fraction Polynomial Lists (`List UFrac`) -/

def evalUF1 (a : UFrac) : ℝ := (a.num : ℝ) / (a.den : ℝ)

lemma UFrac.den_pos (a : UFrac) : 0 < a.den := Nat.succ_pos a.denPred

lemma UFrac.den_cast_pos (a : UFrac) : (0 : ℝ) < (a.den : ℝ) :=
  Nat.cast_pos.mpr a.den_pos

@[simp] lemma ufMk_num (n : Int) (d : ℕ) : (ufMk n d).num = n := rfl

lemma ufMk_den (n : Int) {d : ℕ} (hd : 0 < d) : (ufMk n d).den = d :=
  Nat.sub_add_cancel hd

@[simp] lemma evalUF1_ofInt (n : Int) : evalUF1 (ufOfInt n) = (n : ℝ) := by
  simp [evalUF1, ufOfInt, UFrac.den]

@[simp] lemma evalUF1_ofRat (q : ℚ) : evalUF1 (ufOfRat q) = (q : ℝ) := by
  simp [evalUF1, ufOfRat, ufMk_den q.num q.den_pos, ufMk_num, Rat.cast_def]

lemma evalUF1_mk (n : Int) {d : ℕ} (hd : 0 < d) :
    evalUF1 (ufMk n d) = (n : ℝ) / (d : ℝ) := by
  simp [evalUF1, ufMk_den n hd, ufMk_num]

@[simp] lemma evalUF1_neg (a : UFrac) : evalUF1 (ufNeg a) = -evalUF1 a := by
  simp [evalUF1, ufNeg, UFrac.den, neg_div]

@[simp] lemma evalUF1_add (a b : UFrac) : evalUF1 (ufAdd a b) = evalUF1 a + evalUF1 b := by
  have hd : 0 < a.den * b.den := Nat.mul_pos a.den_pos b.den_pos
  have ha := a.den_cast_pos.ne'
  have hb := b.den_cast_pos.ne'
  simp only [evalUF1, ufAdd, ufMk_den _ hd, ufMk_num, Int.cast_add, Int.cast_mul,
    Int.cast_natCast, Nat.cast_mul]
  field_simp [ha, hb]

@[simp] lemma evalUF1_sub (a b : UFrac) : evalUF1 (ufSub a b) = evalUF1 a - evalUF1 b := by
  have hd : 0 < a.den * b.den := Nat.mul_pos a.den_pos b.den_pos
  have ha := a.den_cast_pos.ne'
  have hb := b.den_cast_pos.ne'
  simp only [evalUF1, ufSub, ufMk_den _ hd, ufMk_num, Int.cast_sub, Int.cast_mul,
    Int.cast_natCast, Nat.cast_mul]
  field_simp [ha, hb]

@[simp] lemma evalUF1_mul (a b : UFrac) : evalUF1 (ufMul a b) = evalUF1 a * evalUF1 b := by
  have hd : 0 < a.den * b.den := Nat.mul_pos a.den_pos b.den_pos
  simp only [evalUF1, ufMul, ufMk_den _ hd, ufMk_num, Int.cast_mul, Nat.cast_mul, div_mul_div_comm]

lemma ufLe_iff (a b : UFrac) : ufLe a b = true ↔ evalUF1 a ≤ evalUF1 b := by
  unfold ufLe evalUF1
  rw [decide_eq_true_eq, div_le_div_iff₀ a.den_cast_pos b.den_cast_pos]
  exact_mod_cast Iff.rfl

lemma ufLt_iff (a b : UFrac) : ufLt a b = true ↔ evalUF1 a < evalUF1 b := by
  unfold ufLt evalUF1
  rw [decide_eq_true_eq, div_lt_div_iff₀ a.den_cast_pos b.den_cast_pos]
  exact_mod_cast Iff.rfl

def evalUF : List UFrac → ℝ → ℝ
  | [], _ => 0
  | a :: p, x => evalUF1 a + x * evalUF p x

@[simp] lemma evalUF_nil (x : ℝ) : evalUF [] x = 0 := rfl

@[simp] lemma evalUF_cons (a : UFrac) (p : List UFrac) (x : ℝ) :
    evalUF (a :: p) x = evalUF1 a + x * evalUF p x := rfl

lemma evalUF_add : ∀ (p q : List UFrac) (x : ℝ),
    evalUF (pAddUF p q) x = evalUF p x + evalUF q x
  | [], q, _ => by simp [pAddUF]
  | _ :: _, [], _ => by simp [pAddUF]
  | a :: p, b :: q, x => by
    simp only [pAddUF, evalUF_cons, evalUF1_add, evalUF_add p q x]; ring

lemma evalUF_map_neg : ∀ (q : List UFrac) (x : ℝ), evalUF (q.map ufNeg) x = -evalUF q x
  | [], _ => by simp
  | b :: q, x => by
    simp only [List.map_cons, evalUF_cons, evalUF1_neg, evalUF_map_neg q x]; ring

lemma evalUF_sub : ∀ (p q : List UFrac) (x : ℝ),
    evalUF (pSubUF p q) x = evalUF p x - evalUF q x
  | [], q, x => by simp [pSubUF, evalUF_map_neg]
  | _ :: _, [], _ => by simp [pSubUF]
  | a :: p, b :: q, x => by
    simp only [pSubUF, evalUF_cons, evalUF1_sub, evalUF_sub p q x]; ring

lemma evalUF_scale (c : UFrac) : ∀ (p : List UFrac) (x : ℝ),
    evalUF (pScaleUF c p) x = evalUF1 c * evalUF p x
  | [], _ => by simp [pScaleUF]
  | a :: p, x => by
    simp only [pScaleUF, List.map_cons, evalUF_cons, evalUF1_mul]
    rw [← pScaleUF, evalUF_scale]; ring

lemma evalUF_mul : ∀ (p q : List UFrac) (x : ℝ),
    evalUF (pMulUF p q) x = evalUF p x * evalUF q x
  | [], _, _ => by simp [pMulUF]
  | a :: p, q, x => by
    simp only [pMulUF, evalUF_add, evalUF_scale, evalUF_cons, evalUF1_ofInt, Int.cast_zero,
      zero_add, evalUF_mul p q x]
    ring

lemma evalUF_eq_sum : ∀ (p : List UFrac) (x : ℝ),
    evalUF p x = ∑ k ∈ range p.length, evalUF1 (p.getD k (ufOfInt 0)) * x ^ k
  | [], _ => by simp
  | a :: p, x => by
    simp only [evalUF_cons, List.length_cons, evalUF_eq_sum p x, Finset.sum_range_succ',
      List.getD_cons_zero, List.getD_cons_succ, pow_zero, mul_one, pow_succ]
    rw [Finset.mul_sum, add_comm]
    congr 1
    exact Finset.sum_congr rfl fun k _ ↦ by ring

lemma pAddUF_length_le : ∀ (p q : List UFrac), (pAddUF p q).length ≤ max p.length q.length
  | [], _ => by simp [pAddUF]
  | _ :: _, [] => by simp [pAddUF]
  | _ :: p, _ :: q => by
    simp only [pAddUF, List.length_cons]; have := pAddUF_length_le p q; omega

lemma pSubUF_length_le : ∀ (p q : List UFrac), (pSubUF p q).length ≤ max p.length q.length
  | [], _ => by simp [pSubUF]
  | _ :: _, [] => by simp [pSubUF]
  | _ :: p, _ :: q => by
    simp only [pSubUF, List.length_cons]; have := pSubUF_length_le p q; omega

lemma pScaleUF_length (c : UFrac) (p : List UFrac) : (pScaleUF c p).length = p.length := by
  simp [pScaleUF]

lemma pMulUF_length_le : ∀ (p q : List UFrac), q ≠ [] →
    (pMulUF p q).length ≤ p.length + q.length - 1
  | [], _, _ => by simp [pMulUF]
  | [a], q, hq => by
      have hq1 : 1 ≤ q.length := List.length_pos_iff.2 hq
      rw [pMulUF, pMulUF]
      have h := pAddUF_length_le (pScaleUF a q) [ufOfInt 0]
      simp only [pScaleUF_length, List.length_singleton] at h ⊢
      omega
  | a :: b :: p, q, hq => by
      have hq1 : 1 ≤ q.length := List.length_pos_iff.2 hq
      rw [pMulUF]
      have h1 := pAddUF_length_le (pScaleUF a q) (ufOfInt 0 :: pMulUF (b :: p) q)
      have h2 := pMulUF_length_le (b :: p) q hq
      simp only [pScaleUF_length, List.length_cons] at h1 h2 ⊢
      omega

lemma pAddUF_ne_nil_right (p : List UFrac) {b : UFrac} {q : List UFrac} :
    pAddUF p (b :: q) ≠ [] := by
  cases p <;> simp [pAddUF]

lemma evalUF_pAffineUFAux (p : List UFrac) (a w : UFrac) (t : ℝ) :
    ∀ (n : ℕ) (acc : List UFrac),
    evalUF (pAffineUFAux p a w n acc) t
      = evalUF acc t * (evalUF1 a + evalUF1 w * t) ^ n
        + ∑ k ∈ range n, evalUF1 (p.getD k (ufOfInt 0)) * (evalUF1 a + evalUF1 w * t) ^ k
  | 0, acc => by simp [pAffineUFAux]
  | j + 1, acc => by
    simp only [pAffineUFAux, evalUF_pAffineUFAux p a w t j, evalUF_add, evalUF_mul,
      evalUF_cons, evalUF_nil, mul_zero, add_zero, Finset.sum_range_succ, pow_succ]
    ring

lemma evalUF_pAffineUF {p : List UFrac} {d : ℕ} (hlen : p.length ≤ d + 1) (a w : UFrac)
    (t : ℝ) :
    evalUF (pAffineUF p d a w) t = evalUF p (evalUF1 a + evalUF1 w * t) := by
  rw [pAffineUF, evalUF_pAffineUFAux, evalUF_nil, zero_mul, zero_add, evalUF_eq_sum]
  refine (Finset.sum_subset (Finset.range_mono hlen) fun k _ hkn ↦ ?_).symm
  simp only [Finset.mem_range] at hkn
  rw [List.getD_eq_default _ _ (Nat.le_of_not_lt hkn), evalUF1_ofInt, Int.cast_zero, zero_mul]

lemma evalInt_of_ufPolyToInt {scale : ℕ} {p : List UFrac} {pInt : List Int}
    (h : ufPolyToInt scale p = some pInt) (u : ℝ) :
    evalInt pInt u = (scale : ℝ) * evalUF p u := by
  unfold ufPolyToInt at h
  dsimp only at h
  split_ifs at h with hall
  injection h with h
  subst h
  rw [List.all_eq_true] at hall
  induction p with
  | nil => simp
  | cons f fs ih =>
    have hf := hall f (List.mem_cons_self ..)
    simp only [beq_iff_eq] at hf
    have hed : (f.den : Int) * ((f.num * (scale : Int)) / (f.den : Int))
        = f.num * (scale : Int) := by
      have h1 := Int.emod_def (f.num * (scale : Int)) (f.den : Int)
      linarith only [h1, hf]
    have hedR : (f.den : ℝ) * (((f.num * (scale : Int)) / (f.den : Int) : Int) : ℝ)
        = (f.num : ℝ) * (scale : ℝ) := by
      have := congrArg (fun z : Int ↦ (z : ℝ)) hed
      simpa only [Int.cast_mul, Int.cast_natCast] using this
    have hfR : (((f.num * (scale : Int)) / (f.den : Int) : Int) : ℝ)
        = (scale : ℝ) * evalUF1 f := by
      have hd_ne : (f.den : ℝ) ≠ 0 := f.den_cast_pos.ne'
      unfold evalUF1
      field_simp [hd_ne]
      linarith only [hedR]
    have ih' := ih fun x hx ↦ hall x (List.mem_cons_of_mem _ hx)
    simp only [List.map_cons, evalInt_cons, evalUF_cons, hfR, ih']
    ring

/-! ### Spline Construction and `C¹(ℝ)` Gluing Along `RC3Cell` Chains -/

/-- Convert a quartic polynomial `c0 + c1 w + c2 w² + c3 w³ + c4 w⁴` in `w = a + b r` into a
`CellPoly4` in physical radius `r`. -/
def poly4OfAffine (a b c0 c1 c2 c3 c4 : ℝ) : CellPoly4 where
  c0 := c0 + c1 * a + c2 * a ^ 2 + c3 * a ^ 3 + c4 * a ^ 4
  c1 := b * (c1 + 2 * c2 * a + 3 * c3 * a ^ 2 + 4 * c4 * a ^ 3)
  c2 := b ^ 2 * (c2 + 3 * c3 * a + 6 * c4 * a ^ 2)
  c3 := b ^ 3 * (c3 + 4 * c4 * a)
  c4 := b ^ 4 * c4

lemma eval4_poly4OfAffine (a b c0 c1 c2 c3 c4 r : ℝ) :
    eval4 (poly4OfAffine a b c0 c1 c2 c3 c4) r
      = c0 + c1 * (a + b * r) + c2 * (a + b * r) ^ 2
        + c3 * (a + b * r) ^ 3 + c4 * (a + b * r) ^ 4 := by
  unfold eval4 poly4OfAffine; ring

lemma deriv4_poly4OfAffine (a b c0 c1 c2 c3 c4 r : ℝ) :
    deriv4 (poly4OfAffine a b c0 c1 c2 c3 c4) r
      = b * (c1 + 2 * c2 * (a + b * r) + 3 * c3 * (a + b * r) ^ 2
        + 4 * c4 * (a + b * r) ^ 3) := by
  unfold deriv4 poly4OfAffine; ring

/-- Cell polynomial for `G₁` on `[curr.k / 20, nx.k / 20]`. -/
def mkG1Cell (S : ℝ) (curr nx : RC3Knot) (g1 b2 b3 : Int) : CellPoly4 :=
  let dK : ℝ := (nx.k : ℝ) - (curr.k : ℝ)
  let c1 : Int := nx.phi1 - curr.phi1 + b2 - b3
  let c2 : Int := -b2 + 3 * b3
  let c3 : Int := -2 * b3
  poly4OfAffine (-(curr.k : ℝ) / dK) (20 / dK)
    ((g1 : ℝ) / (240 * S))
    ((12 * dK * (curr.phi1 : ℝ)) / (240 * S))
    ((6 * dK * (c1 : ℝ)) / (240 * S))
    ((4 * dK * (c2 : ℝ)) / (240 * S))
    ((3 * dK * (c3 : ℝ)) / (240 * S))

/-- Cell polynomial for piecewise-linear derivative splines (`G₂, G₃, G₈, H₄, H₇, H₉`). -/
def mkQuadCell (S : ℝ) (k0 k1 : ℕ) (g0 a0 a1 : Int) : CellPoly4 :=
  let dK : ℝ := (k1 : ℝ) - (k0 : ℝ)
  poly4OfAffine (-(k0 : ℝ) / dK) (20 / dK)
    ((g0 : ℝ) / (240 * S))
    ((12 * dK * (a0 : ℝ)) / (240 * S))
    ((6 * dK * ((a1 - a0 : Int) : ℝ)) / (240 * S))
    0 0

/-- Build `(G₁_cells, G₁_tail)` from `(curr, g1, cells)`. -/
def buildG1Spline (S : ℝ) :
    RC3Knot → Int → List RC3Cell → List (ℝ × CellPoly4) × (ℝ × ℝ)
  | last, g1, [] =>
      ([], (((g1 : ℝ) - 12 * (last.k : ℝ) * (last.phi1 : ℝ)) / (240 * S),
        (last.phi1 : ℝ) / S))
  | curr, g1, c :: rest =>
      let nx := c.next
      let dK : Int := (nx.k : Int) - (curr.k : Int)
      let g1' : Int := g1 + dK * (6 * (curr.phi1 + nx.phi1) + 2 * c.b2)
      let (cs, tl) := buildG1Spline S nx g1' rest
      (((nx.k : ℝ) / 20, mkG1Cell S curr nx g1 c.b2 c.b3) :: cs, tl)

/-- Generic builder for the 6 quadratic-cell splines with `(0, 0)` tail. -/
def buildQuadSpline (S : ℝ) (proj : RC3Knot → Int) :
    RC3Knot → Int → List RC3Cell → List (ℝ × CellPoly4)
  | _, _, [] => []
  | curr, g0, c :: rest =>
      let nx := c.next
      let dK : Int := (nx.k : Int) - (curr.k : Int)
      let g0' : Int := g0 + 6 * dK * (proj curr + proj nx)
      ((nx.k : ℝ) / 20, mkQuadCell S curr.k nx.k g0 (proj curr) (proj nx))
        :: buildQuadSpline S proj nx g0' rest

lemma eval4_mkG1Cell_eq {S : ℝ} (hS : S ≠ 0) {curr nx : RC3Knot} (hk : curr.k < nx.k)
    (g1 b2 b3 : Int) (rad : ℝ) :
    let dK : Int := (nx.k : Int) - (curr.k : Int)
    let w : ℝ := (20 * rad - (curr.k : ℝ)) / ((nx.k : ℝ) - (curr.k : ℝ))
    let c1 : Int := nx.phi1 - curr.phi1 + b2 - b3
    let c2 : Int := -b2 + 3 * b3
    let c3 : Int := -2 * b3
    eval4 (mkG1Cell S curr nx g1 b2 b3) rad
      = evalInt [g1, 12 * dK * curr.phi1, 6 * dK * c1, 4 * dK * c2, 3 * dK * c3] w / (240 * S)
    ∧ deriv4 (mkG1Cell S curr nx g1 b2 b3) rad
      = evalInt [curr.phi1, c1, c2, c3] w / S := by
  intro dK w c1 c2 c3
  have hdK : (nx.k : ℝ) - (curr.k : ℝ) ≠ 0 := by
    have : (curr.k : ℝ) < (nx.k : ℝ) := by exact_mod_cast hk
    linarith
  have hw : -(curr.k : ℝ) / ((nx.k : ℝ) - (curr.k : ℝ))
      + 20 / ((nx.k : ℝ) - (curr.k : ℝ)) * rad = w := by simp only [w]; ring
  have hdK_cast : (dK : ℝ) = (nx.k : ℝ) - (curr.k : ℝ) := by simp [dK]
  constructor
  · unfold mkG1Cell
    rw [eval4_poly4OfAffine, hw]
    simp only [evalInt_cons, evalInt_nil, c1, c2, c3, Int.cast_add, Int.cast_sub, Int.cast_neg,
      Int.cast_mul, Int.cast_ofNat, hdK_cast]
    field_simp [hS, hdK]; ring
  · unfold mkG1Cell
    rw [deriv4_poly4OfAffine, hw]
    simp only [evalInt_cons, evalInt_nil, c1, c2, c3, Int.cast_add, Int.cast_sub, Int.cast_neg,
      Int.cast_mul, Int.cast_ofNat]
    field_simp [hS, hdK]; ring

lemma eval4_mkQuadCell_eq {S : ℝ} (hS : S ≠ 0) {k0 k1 : ℕ} (hk : k0 < k1)
    (g0 a0 a1 : Int) (rad : ℝ) :
    let dK : Int := (k1 : Int) - (k0 : Int)
    let w : ℝ := (20 * rad - (k0 : ℝ)) / ((k1 : ℝ) - (k0 : ℝ))
    eval4 (mkQuadCell S k0 k1 g0 a0 a1) rad
      = evalInt [g0, 12 * dK * a0, 6 * dK * (a1 - a0)] w / (240 * S)
    ∧ deriv4 (mkQuadCell S k0 k1 g0 a0 a1) rad
      = evalInt [a0, a1 - a0] w / S := by
  intro dK w
  have hdK : (k1 : ℝ) - (k0 : ℝ) ≠ 0 := by
    have : (k0 : ℝ) < (k1 : ℝ) := by exact_mod_cast hk
    linarith
  have hw : -(k0 : ℝ) / ((k1 : ℝ) - (k0 : ℝ)) + 20 / ((k1 : ℝ) - (k0 : ℝ)) * rad = w := by
    simp only [w]; ring
  have hdK_cast : (dK : ℝ) = (k1 : ℝ) - (k0 : ℝ) := by simp [dK]
  constructor
  · unfold mkQuadCell
    rw [eval4_poly4OfAffine, hw]
    simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_sub, hdK_cast]
    field_simp [hS, hdK]; ring
  · unfold mkQuadCell
    rw [deriv4_poly4OfAffine, hw]
    simp only [evalInt_cons, evalInt_nil, Int.cast_sub]
    field_simp [hS, hdK]; ring

/-- Hypothesis that all knot increments in `cells` starting from `curr` are strictly positive,
and `proj last = 0`, `g_end = 0` for quadratic splines. -/
def ChainKnotsInc : RC3Knot → List RC3Cell → Prop
  | _, [] => True
  | curr, c :: rest => curr.k < c.next.k ∧ ChainKnotsInc c.next rest

lemma buildG1Spline_c1 {S : ℝ} (hS : S ≠ 0) :
    ∀ (curr : RC3Knot) (g1 : Int) (cells : List RC3Cell),
      ChainKnotsInc curr cells →
      let (cs, tl) := buildG1Spline S curr g1 cells
      SplineC1 ((curr.k : ℝ) / 20) cs tl
        ∧ evalSpline cs tl ((curr.k : ℝ) / 20) = (g1 : ℝ) / (240 * S)
        ∧ derivSpline cs tl ((curr.k : ℝ) / 20) = (curr.phi1 : ℝ) / S
  | last, g1, [], _ => by
      simp only [buildG1Spline]
      dsimp only [SplineC1, evalSpline, derivSpline]
      refine ⟨trivial, ?_, rfl⟩
      field_simp [hS]; ring
  | curr, g1, c :: rest, ⟨hk, hrest⟩ => by
      have ih := buildG1Spline_c1 hS c.next
        (g1 + ((c.next.k : Int) - (curr.k : Int)) * (6 * (curr.phi1 + c.next.phi1) + 2 * c.b2))
        rest hrest
      rcases hsp : buildG1Spline S c.next
        (g1 + ((c.next.k : Int) - (curr.k : Int)) * (6 * (curr.phi1 + c.next.phi1) + 2 * c.b2))
        rest with ⟨cs, tl⟩
      rw [hsp] at ih
      obtain ⟨ih_c1, ih_ev, ih_dv⟩ := ih
      simp only [buildG1Spline, hsp]
      have hlt : (curr.k : ℝ) / 20 < (c.next.k : ℝ) / 20 := by
        have : (curr.k : ℝ) < (c.next.k : ℝ) := by exact_mod_cast hk
        linarith
      have hdK : (c.next.k : ℝ) - (curr.k : ℝ) ≠ 0 := by linarith
      have hev1 := eval4_mkG1Cell_eq hS hk g1 c.b2 c.b3 ((c.next.k : ℝ) / 20)
      have hw1 : (20 * ((c.next.k : ℝ) / 20) - (curr.k : ℝ))
          / ((c.next.k : ℝ) - (curr.k : ℝ)) = 1 := by field_simp [hdK]
      have hc1 : SplineC1 ((curr.k : ℝ) / 20)
          (((c.next.k : ℝ) / 20, mkG1Cell S curr c.next g1 c.b2 c.b3) :: cs) tl := by
        refine ⟨hlt, ?_, ?_, ih_c1⟩
        · rw [hev1.1, hw1, ih_ev]
          simp only [evalInt_cons, evalInt_nil, Int.cast_add, Int.cast_sub, Int.cast_mul,
            Int.cast_neg, Int.cast_ofNat]
          field_simp [hS]; ring
        · rw [hev1.2, hw1, ih_dv]
          simp only [evalInt_cons, evalInt_nil, Int.cast_add, Int.cast_sub, Int.cast_mul,
            Int.cast_neg, Int.cast_ofNat]
          field_simp [hS]; ring
      have hev0 := eval4_mkG1Cell_eq hS hk g1 c.b2 c.b3 ((curr.k : ℝ) / 20)
      have hw0 : (20 * ((curr.k : ℝ) / 20) - (curr.k : ℝ)) / ((c.next.k : ℝ) - (curr.k : ℝ))
          = 0 := by ring
      refine ⟨hc1, ?_, ?_⟩
      · simp only [evalSpline, hlt, ↓reduceIte, hev0.1, hw0, evalInt_cons, zero_mul, add_zero]
      · simp only [derivSpline, hlt, ↓reduceIte, hev0.2, hw0, evalInt_cons, zero_mul, add_zero]

/-- Terminal boundary condition for a quadratic spline. -/
def QuadSplineEndZero (proj : RC3Knot → Int) : RC3Knot → Int → List RC3Cell → Prop
  | last, g0, [] => proj last = 0 ∧ g0 = 0
  | curr, g0, c :: rest =>
      let dK : Int := (c.next.k : Int) - (curr.k : Int)
      QuadSplineEndZero proj c.next (g0 + 6 * dK * (proj curr + proj c.next)) rest

lemma buildQuadSpline_c1 {S : ℝ} (hS : S ≠ 0) (proj : RC3Knot → Int) :
    ∀ (curr : RC3Knot) (g0 : Int) (cells : List RC3Cell),
      ChainKnotsInc curr cells → QuadSplineEndZero proj curr g0 cells →
      let cs := buildQuadSpline S proj curr g0 cells
      SplineC1 ((curr.k : ℝ) / 20) cs (0, 0)
        ∧ evalSpline cs (0, 0) ((curr.k : ℝ) / 20) = (g0 : ℝ) / (240 * S)
        ∧ derivSpline cs (0, 0) ((curr.k : ℝ) / 20) = (proj curr : ℝ) / S
  | last, g0, [], _, ⟨hp0, hg0⟩ => by
      simp [buildQuadSpline, SplineC1, evalSpline, derivSpline, hp0, hg0]
  | curr, g0, c :: rest, ⟨hk, hrest⟩, hend => by
      obtain ⟨ih_c1, ih_ev, ih_dv⟩ := buildQuadSpline_c1 hS proj c.next
        (g0 + 6 * ((c.next.k : Int) - (curr.k : Int)) * (proj curr + proj c.next))
        rest hrest hend
      simp only [buildQuadSpline]
      have hlt : (curr.k : ℝ) / 20 < (c.next.k : ℝ) / 20 := by
        have : (curr.k : ℝ) < (c.next.k : ℝ) := by exact_mod_cast hk
        linarith
      have hdK : (c.next.k : ℝ) - (curr.k : ℝ) ≠ 0 := by linarith
      have hev1 := eval4_mkQuadCell_eq hS hk g0 (proj curr) (proj c.next) ((c.next.k : ℝ) / 20)
      have hw1 : (20 * ((c.next.k : ℝ) / 20) - (curr.k : ℝ))
          / ((c.next.k : ℝ) - (curr.k : ℝ)) = 1 := by field_simp [hdK]
      have hc1 : SplineC1 ((curr.k : ℝ) / 20)
          (((c.next.k : ℝ) / 20, mkQuadCell S curr.k c.next.k g0 (proj curr) (proj c.next))
            :: buildQuadSpline S proj c.next
                (g0 + 6 * ((c.next.k : Int) - (curr.k : Int)) * (proj curr + proj c.next)) rest)
          (0, 0) := by
        refine ⟨hlt, ?_, ?_, ih_c1⟩
        · rw [hev1.1, hw1, ih_ev]
          simp only [evalInt_cons, evalInt_nil, Int.cast_add, Int.cast_sub, Int.cast_mul,
            Int.cast_ofNat]
          field_simp [hS]; ring
        · rw [hev1.2, hw1, ih_dv]
          simp only [evalInt_cons, evalInt_nil, Int.cast_sub]
          field_simp [hS]; ring
      have hev0 := eval4_mkQuadCell_eq hS hk g0 (proj curr) (proj c.next) ((curr.k : ℝ) / 20)
      have hw0 : (20 * ((curr.k : ℝ) / 20) - (curr.k : ℝ)) / ((c.next.k : ℝ) - (curr.k : ℝ))
          = 0 := by ring
      refine ⟨hc1, ?_, ?_⟩
      · simp only [evalSpline, hlt, ↓reduceIte, hev0.1, hw0, evalInt_cons, zero_mul, add_zero]
      · simp only [derivSpline, hlt, ↓reduceIte, hev0.2, hw0, evalInt_cons, zero_mul, add_zero]

/-! ### Polynomial Base Majorant and Pointwise Sub-Cones -/

/-- Polynomial part `rcRawBasePoly r F` whose expectation is evaluated in closed form. -/
def rcRawBasePoly {d : ℕ} (r : RealChaos3Row) (F : MvPolynomial (Fin d) ℝ) :
    MvPolynomial (Fin d) ℝ :=
  let S : ℝ := (r.scale : ℝ)
  let tm1 := rcTau F - C 1
  let em1 := rcEta F - C 1
  C ((r.lam0 : ℝ) / S) + C ((r.lam1 : ℝ) / S) * F ^ 2
    + C ((r.lam2 : ℝ) / S) * F ^ 4 + C ((r.lam3 : ℝ) / S) * F ^ 6
    + C ((r.m00 : ℝ) / S) * tm1 ^ 2 + C (2 * (r.m01 : ℝ) / S) * (tm1 * em1)
    + C ((r.m11 : ℝ) / S) * em1 ^ 2
    + C ((r.mu00 : ℝ) / S) * rcWT F + C (2 * (r.mu01 : ℝ) / S) * rcWTE F
    + C ((r.mu11 : ℝ) / S) * rcWE F
    + C ((r.gvt : ℝ) / S) * (F ^ 2 * tm1) + C ((r.gve : ℝ) / S) * (F ^ 2 * em1)
    + C ((r.lamNu2 : ℝ) / S) * rcNuPoly F ^ 2
    + C ((r.lamE3 : ℝ) / S) * em1 ^ 3 + C ((r.lamE4 : ℝ) / S) * em1 ^ 4

lemma eval_linW_pos {a0 a1 : Int} (ha0 : 0 < a0) (ha1 : 0 < a1) {w : ℝ}
    (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 < evalInt [a0, a1 - a0] w := by
  simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub]
  have h0 : (0 : ℝ) < (a0 : ℝ) := by exact_mod_cast ha0
  have h1 : (0 : ℝ) < (a1 : ℝ) := by exact_mod_cast ha1
  have heq : (a0 : ℝ) + w * ((a1 : ℝ) - (a0 : ℝ))
      = (1 - w) * (a0 : ℝ) + w * (a1 : ℝ) := by ring
  rw [heq]
  rcases hw0.eq_or_lt with rfl | hpos
  · linarith
  · exact add_pos_of_nonneg_of_pos (mul_nonneg (by linarith) h0.le) (mul_pos hpos h1)

lemma eval_linW_nonneg {a0 a1 : Int} (ha0 : 0 ≤ a0) (ha1 : 0 ≤ a1) {w : ℝ}
    (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 ≤ evalInt [a0, a1 - a0] w := by
  simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub]
  have h0 : (0 : ℝ) ≤ (a0 : ℝ) := by exact_mod_cast ha0
  have h1 : (0 : ℝ) ≤ (a1 : ℝ) := by exact_mod_cast ha1
  have heq : (a0 : ℝ) + w * ((a1 : ℝ) - (a0 : ℝ))
      = (1 - w) * (a0 : ℝ) + w * (a1 : ℝ) := by ring
  rw [heq]
  exact add_nonneg (mul_nonneg (by linarith) h0) (mul_nonneg hw0 h1)

lemma subcone_CB_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ)
    {ae lb t2 : ℝ} (hae : 0 < ae) (hdb : 0 ≤ 2 * ae * t2 - 3 * lb ^ 2) :
    0 ≤ ae * eval x (rcEta F) + lb * rcSigR F x + t2 * eval x (rcTau F) ^ 2 := by
  have hsig := rcSigR_sq_le F x
  have heta := eval_rcEta_nonneg F x
  rcases (eval_rcTau_nonneg F x).eq_or_lt with h0 | hpos
  · rw [← h0] at hsig ⊢
    have hs0 : rcSigR F x = 0 := sq_eq_zero_iff.mp (le_antisymm (by linarith) (sq_nonneg _))
    rw [hs0]
    simp only [ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero, add_zero]
    exact mul_nonneg hae.le heta
  · have hmul : 0 < 6 * ae * eval x (rcTau F) ^ 2 := by positivity
    have hid : (6 * ae * eval x (rcTau F) ^ 2)
        * (ae * eval x (rcEta F) + lb * rcSigR F x + t2 * eval x (rcTau F) ^ 2)
        = ae ^ 2 * (6 * eval x (rcTau F) ^ 2 * eval x (rcEta F) - rcSigR F x ^ 2)
          + (ae * rcSigR F x + 3 * lb * eval x (rcTau F) ^ 2) ^ 2
          + 3 * (2 * ae * t2 - 3 * lb ^ 2) * eval x (rcTau F) ^ 4 := by ring
    have hrhs : 0 ≤ ae ^ 2 * (6 * eval x (rcTau F) ^ 2 * eval x (rcEta F) - rcSigR F x ^ 2)
        + (ae * rcSigR F x + 3 * lb * eval x (rcTau F) ^ 2) ^ 2
        + 3 * (2 * ae * t2 - 3 * lb ^ 2) * eval x (rcTau F) ^ 4 := by
      have h1 : 0 ≤ 6 * eval x (rcTau F) ^ 2 * eval x (rcEta F) - rcSigR F x ^ 2 := by linarith
      positivity
    rw [← hid] at hrhs
    exact nonneg_of_mul_nonneg_right hrhs hmul

lemma subcone_Cnu0_nonneg {lamNu2 lnu0 nu0Sq nuR : ℝ} (hlam : 0 < lamNu2)
    (hd : 0 ≤ 4 * lamNu2 * nu0Sq - lnu0 ^ 2) :
    0 ≤ lamNu2 * nuR ^ 2 + lnu0 * nuR + nu0Sq := by
  have hpos : 0 < 4 * lamNu2 := by positivity
  have hid : (4 * lamNu2) * (lamNu2 * nuR ^ 2 + lnu0 * nuR + nu0Sq)
      = (2 * lamNu2 * nuR + lnu0) ^ 2 + (4 * lamNu2 * nu0Sq - lnu0 ^ 2) := by ring
  have hrhs : 0 ≤ (2 * lamNu2 * nuR + lnu0) ^ 2 + (4 * lamNu2 * nu0Sq - lnu0 ^ 2) :=
    add_nonneg (sq_nonneg _) hd
  rw [← hid] at hrhs
  exact nonneg_of_mul_nonneg_right hrhs hpos

lemma subcone_Cop_nonneg {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (x : Fin d → ℝ)
    {smUb alop lnuOp opC : ℝ} (hsm : √(rcM F) ≤ smUb) (hal : 0 < alop)
    (hd : 0 ≤ 4 * alop * opC - lnuOp ^ 2) :
    0 ≤ (3 * smUb * alop) * eval x (rcTau F) * eval x (rcEta F)
      + lnuOp * rcNuR F x + opC := by
  have hnu : rcNuR F x ^ 2 ≤ 3 * smUb * eval x (rcTau F) * eval x (rcEta F) := by
    have h1 := hF.rcNuR_sq_le_op x
    have hte : 0 ≤ eval x (rcTau F) * eval x (rcEta F) :=
      mul_nonneg (eval_rcTau_nonneg F x) (eval_rcEta_nonneg F x)
    nlinarith
  have hpos : 0 < 4 * alop := by positivity
  have hid : (4 * alop)
      * ((3 * smUb * alop) * eval x (rcTau F) * eval x (rcEta F) + lnuOp * rcNuR F x + opC)
      = 4 * alop ^ 2 * (3 * smUb * eval x (rcTau F) * eval x (rcEta F) - rcNuR F x ^ 2)
        + (2 * alop * rcNuR F x + lnuOp) ^ 2 + (4 * alop * opC - lnuOp ^ 2) := by ring
  have hrhs : 0 ≤ 4 * alop ^ 2 * (3 * smUb * eval x (rcTau F) * eval x (rcEta F) - rcNuR F x ^ 2)
      + (2 * alop * rcNuR F x + lnuOp) ^ 2 + (4 * alop * opC - lnuOp ^ 2) := by
    have : 0 ≤ 3 * smUb * eval x (rcTau F) * eval x (rcEta F) - rcNuR F x ^ 2 := by linarith
    positivity
  rw [← hid] at hrhs
  exact nonneg_of_mul_nonneg_right hrhs hpos

lemma subcone_Cnu1_nonneg {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (x : Fin d → ℝ)
    {smUb al1 lnu1 c1Nu1 : ℝ} (hsmPos : 0 < smUb) (hsm : √(rcM F) ≤ smUb) (hal : 0 < al1)
    (hd : 0 ≤ 4 * al1 * c1Nu1 - lnu1 ^ 2) :
    0 ≤ (3 * smUb * al1) * eval x (rcEta F) * (eval x (rcEta F) - 1) ^ 2
      + lnu1 * (eval x (rcEta F) - 1) * rcNuR F x + c1Nu1 * eval x (rcTau F) := by
  have heta := eval_rcEta_nonneg F x
  rcases (eval_rcTau_nonneg F x).eq_or_lt with h0 | hpos
  · have hnu0 := rcNuR_eq_zero_of_rcTau_zero F x h0.symm
    rw [← h0, hnu0]
    simp only [mul_zero, add_zero]
    positivity
  · have hnu : rcNuR F x ^ 2 ≤ 3 * smUb * eval x (rcTau F) * eval x (rcEta F) := by
      have h1 := hF.rcNuR_sq_le_op x
      have hte : 0 ≤ eval x (rcTau F) * eval x (rcEta F) := mul_nonneg hpos.le heta
      nlinarith
    have hmul : 0 < 4 * al1 * eval x (rcTau F) := by positivity
    set em1 := eval x (rcEta F) - 1
    have hid : (4 * al1 * eval x (rcTau F))
        * ((3 * smUb * al1) * eval x (rcEta F) * em1 ^ 2
            + lnu1 * em1 * rcNuR F x + c1Nu1 * eval x (rcTau F))
        = 4 * al1 ^ 2 * em1 ^ 2
            * (3 * smUb * eval x (rcTau F) * eval x (rcEta F) - rcNuR F x ^ 2)
          + (2 * al1 * em1 * rcNuR F x + lnu1 * eval x (rcTau F)) ^ 2
          + (4 * al1 * c1Nu1 - lnu1 ^ 2) * eval x (rcTau F) ^ 2 := by ring
    have hrhs : 0 ≤ 4 * al1 ^ 2 * em1 ^ 2
            * (3 * smUb * eval x (rcTau F) * eval x (rcEta F) - rcNuR F x ^ 2)
          + (2 * al1 * em1 * rcNuR F x + lnu1 * eval x (rcTau F)) ^ 2
          + (4 * al1 * c1Nu1 - lnu1 ^ 2) * eval x (rcTau F) ^ 2 := by
      have : 0 ≤ 3 * smUb * eval x (rcTau F) * eval x (rcEta F) - rcNuR F x ^ 2 := by linarith
      positivity
    rw [← hid] at hrhs
    exact nonneg_of_mul_nonneg_right hrhs hmul

/-- Pure 8-variable polynomial decomposition on one interior cell. -/
lemma rc3_interior_8var_id
    (lam0 lam1 lam2 lam3 m00 m01 m11 mu00 mu01 mu11 gvt gve lamNu2 lamE3 lamE4
      smUb p1 p2 p3 p8 ps4 ps7 ps9 g1 g2 g3 g8 h4 h7 h9
      lb ae t2 lnu0 lnuOp alop al1 xiWe st se ste see2 ste2
      tau3 nu0Sq opC c1Nu1 q03 rad τ η σ_r ν_r wt wte we : ℝ) :
    let tm1 := τ - 1
    let em1 := η - 1
    let rawNu := lam0 + lam1 * rad ^ 2 + lam2 * rad ^ 4 + lam3 * rad ^ 6
      + m00 * tm1 ^ 2 + 2 * m01 * tm1 * em1 + m11 * em1 ^ 2
      + mu00 * wt + 2 * mu01 * wte + mu11 * we
      + gvt * rad ^ 2 * tm1 + gve * rad ^ 2 * em1
      + lamNu2 * ν_r ^ 2 + lamE3 * em1 ^ 3 + lamE4 * em1 ^ 4
    let br1 := 3 * τ * p1 - 3 * rad * g1
    let br2 := (3 * τ * p2 - 3 * rad * g2) * tm1 + 2 * g2 * σ_r
    let br3 := (3 * τ * p3 - 3 * rad * g3) * em1 + 2 * g3 * ν_r
    let br8 := (3 * τ * p8 - 3 * rad * g8) * em1 ^ 2 + 4 * g8 * em1 * ν_r
    let br4 := 2 * ps4 * σ_r - 4 * h4 * (τ - η)
    let br7 := 2 * ps7 * ν_r - 2 * h7 * em1
    let br9 := 2 * ps9 * em1 * ν_r + h9 * (we - 2 * em1 ^ 2)
    let mu11t := mu11 + xiWe + h9
    let lA := 2 * (g2 + ps4) - lb
    let lnuRem := 2 * (g3 + ps7) - lnu0 - lnuOp
    let lnu1 := 4 * g8 + 2 * ps9
    let cGram := mu00 * wt + 2 * mu01 * wte + mu11t * we + lA * σ_r + lnuRem * ν_r + tau3 * τ
    let cB := ae * η + lb * σ_r + t2 * τ ^ 2
    let cNu0 := lamNu2 * ν_r ^ 2 + lnu0 * ν_r + nu0Sq
    let cOp := (3 * smUb * alop) * τ * η + lnuOp * ν_r + opC
    let cNu1 := (3 * smUb * al1) * η * em1 ^ 2 + lnu1 * em1 * ν_r + c1Nu1 * τ
    let cWe := xiWe * (4 * smUb * η - we)
    let cBdry := st * τ + se * η + ste * τ * η + see2 * η * em1 ^ 2 + ste2 * τ * em1 ^ 2
    let q00 := lam0 - rad + lam1 * rad ^ 2 + lam2 * rad ^ 4 + lam3 * rad ^ 6
      + 3 * (p1 - rad * g1)
      - (nu0Sq + opC + c1Nu1 + tau3 + ae + t2 + 3 * smUb * alop + 4 * smUb * xiWe + st + se + ste)
    let q01 := (1 / 2 : ℝ) * (gvt * rad ^ 2 + 3 * p1 + 3 * (p2 - rad * g2) - 4 * h4
      - (tau3 + c1Nu1 + 2 * t2 + 3 * smUb * alop + st + ste))
    let q02 := (1 / 2 : ℝ) * (gve * rad ^ 2 + 3 * (p3 - rad * g3) + 4 * h4 - 2 * h7
      - (ae + 3 * smUb * alop + 4 * smUb * xiWe + se + ste))
    let q11 := m00 + 3 * p2 - t2
    let q12 := (1 / 2 : ℝ) * (2 * m01 + 3 * p3 - (3 * smUb * alop + ste))
    let q13 := (1 / 2 : ℝ) * (3 * p8 - ste2)
    let q22 := m11 + 3 * (p8 - rad * g8) - 2 * h9 - (3 * smUb * al1 + see2 + ste2) - 2 * q03
    let q23 := (1 / 2 : ℝ) * (lamE3 - (3 * smUb * al1 + see2))
    let q33 := lamE4
    rawNu + br1 + br2 + br3 + br8 + br4 + br7 + br9 - rad
      = cGram + cB + cNu0 + cOp + cNu1 + cWe + cBdry
        + quad4SymR q33 q13 q23 q03 q11 q12 q01 q22 q02 q00 (em1 ^ 2) tm1 em1 1 := by
  intros; unfold quad4SymR; ring

/-- Soundness of `checkRC3OneCell`: pointwise domination on `[curr.k / 20, c.next.k / 20]`. -/
lemma checkRC3OneCell_sound {d : ℕ} {r : RealChaos3Row} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hS_pos : 0 < r.scale) (hM_pos : 0 < r.mScale)
    (hsmPos : 0 < ((r.sqrtM : ℝ) / (r.mScale : ℝ)))
    (hsm : √(rcM F) ≤ (r.sqrtM : ℝ) / (r.mScale : ℝ))
    (hlamNu2 : 0 < r.lamNu2) (hlamE4 : 0 < r.lamE4) (hmu00 : 0 < r.mu00)
    {curr : RC3Knot} {pr : RC3Prims} {c : RC3Cell}
    (hk : curr.k < c.next.k)
    (hkn0 : rc3KnotSignsOK curr = true) (hkn1 : rc3KnotSignsOK c.next = true)
    (hcell : checkRC3OneCell r curr pr c = true)
    {G1 phi1 G2 phi2 G3 phi3 G8 phi8 H4 psi4 H7 psi7 H9 psi9 : ℝ → ℝ}
    (x : Fin d → ℝ)
    (hrad0 : (curr.k : ℝ) / 20 ≤ |eval x F|) (hrad1 : |eval x F| ≤ (c.next.k : ℝ) / 20)
    (hsp1 : G1 |eval x F| = eval4 (mkG1Cell r.scale curr c.next pr.g1 c.b2 c.b3) |eval x F|
      ∧ phi1 |eval x F| = deriv4 (mkG1Cell r.scale curr c.next pr.g1 c.b2 c.b3) |eval x F|)
    (hsp2 : G2 |eval x F| = eval4 (mkQuadCell r.scale curr.k c.next.k pr.g2 curr.phi2 c.next.phi2)
        |eval x F|
      ∧ phi2 |eval x F| = deriv4 (mkQuadCell r.scale curr.k c.next.k pr.g2 curr.phi2 c.next.phi2)
        |eval x F|)
    (hsp3 : G3 |eval x F| = eval4 (mkQuadCell r.scale curr.k c.next.k pr.g3 curr.phi3 c.next.phi3)
        |eval x F|
      ∧ phi3 |eval x F| = deriv4 (mkQuadCell r.scale curr.k c.next.k pr.g3 curr.phi3 c.next.phi3)
        |eval x F|)
    (hsp8 : G8 |eval x F| = eval4 (mkQuadCell r.scale curr.k c.next.k pr.g8 curr.phi8 c.next.phi8)
        |eval x F|
      ∧ phi8 |eval x F| = deriv4 (mkQuadCell r.scale curr.k c.next.k pr.g8 curr.phi8 c.next.phi8)
        |eval x F|)
    (hsp4 : H4 |eval x F| = eval4 (mkQuadCell r.scale curr.k c.next.k pr.h4 curr.psi4 c.next.psi4)
        |eval x F|
      ∧ psi4 |eval x F| = deriv4 (mkQuadCell r.scale curr.k c.next.k pr.h4 curr.psi4 c.next.psi4)
        |eval x F|)
    (hsp7 : H7 |eval x F| = eval4 (mkQuadCell r.scale curr.k c.next.k pr.h7 curr.psi7 c.next.psi7)
        |eval x F|
      ∧ psi7 |eval x F| = deriv4 (mkQuadCell r.scale curr.k c.next.k pr.h7 curr.psi7 c.next.psi7)
        |eval x F|)
    (hsp9 : H9 |eval x F| = eval4 (mkQuadCell r.scale curr.k c.next.k pr.h9 curr.psi9 c.next.psi9)
        |eval x F|
      ∧ psi9 |eval x F| = deriv4 (mkQuadCell r.scale curr.k c.next.k pr.h9 curr.psi9 c.next.psi9)
        |eval x F|) :
    |eval x F| ≤ eval x (rcRawBasePoly r F)
      + rcBr1 F G1 phi1 x + rcBr2 F G2 phi2 x + rcBr3 F G3 phi3 x + rcBr8 F G8 phi8 x
      + rcBr4 F H4 psi4 x + rcBr7 F H7 psi7 x + rcBr9 F H9 psi9 x := by
  set rad := |eval x F|
  set nx := c.next
  set S : ℝ := (r.scale : ℝ)
  set M : ℝ := (r.mScale : ℝ)
  have hSR : 0 < S := Nat.cast_pos.mpr hS_pos
  have hMR : 0 < M := Nat.cast_pos.mpr hM_pos
  have hkR : (curr.k : ℝ) < (nx.k : ℝ) := by exact_mod_cast hk
  have hdKR : 0 < (nx.k : ℝ) - (curr.k : ℝ) := sub_pos.mpr hkR
  obtain ⟨w, hw_def⟩ : ∃ w : ℝ,
      w = (20 * rad - (curr.k : ℝ)) / ((nx.k : ℝ) - (curr.k : ℝ)) :=
    ⟨_, rfl⟩
  have hw0 : 0 ≤ w := hw_def ▸ div_nonneg (by linarith only [hrad0]) hdKR.le
  have hw1 : w ≤ 1 := hw_def ▸ (div_le_one hdKR).2 (by linarith only [hrad1])
  simp only [rc3KnotSignsOK, Bool.and_eq_true, decide_eq_true_eq] at hkn0 hkn1
  rcases hkn0 with
    ⟨⟨⟨⟨⟨⟨⟨⟨hae0, halop0⟩, hal10⟩, hxi0⟩, hst0⟩, hse0⟩, hste0⟩, hsee20⟩, hste20⟩
  rcases hkn1 with
    ⟨⟨⟨⟨⟨⟨⟨⟨hae1, halop1⟩, hal11⟩, hxi1⟩, hst1⟩, hse1⟩, hste1⟩, hsee21⟩, hste21⟩
  unfold checkRC3OneCell seg01DC at hcell
  simp only [Bool.and_eq_true] at hcell
  rcases hcell with
    ⟨⟨⟨⟨⟨⟨⟨⟨hcDB, hcNu0⟩, hcOp⟩, hcNu1⟩, hcDw⟩, hcGram⟩, hcM2⟩, hcM3⟩, hcM4⟩
  have h01 : (0 : ℕ) < 1 := Nat.zero_lt_one
  have bDB := segOK_sound h01 hcDB (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bNu0 := segOK_sound h01 hcNu0 (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bOp := segOK_sound h01 hcOp (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bNu1 := segOK_sound h01 hcNu1 (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bDw := segOK_sound h01 hcDw (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bGram := segOK_sound h01 hcGram (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bM2 := segOK_sound h01 hcM2 (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bM3 := segOK_sound h01 hcM3 (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  have bM4 := segOK_sound h01 hcM4 (x := w) (by norm_num; exact hw0) (by norm_num; exact hw1)
  -- Spline values at `rad` expressed purely in `w`:
  set dK : Int := (nx.k : Int) - (curr.k : Int)
  have hrad_w : rad = ((curr.k : ℝ) + w * (dK : ℝ)) / 20 := by
    simp only [hw_def, dK, Int.cast_sub, Int.cast_natCast]
    field_simp [hdKR.ne']; ring
  set c1_p1 : Int := nx.phi1 - curr.phi1 + c.b2 - c.b3
  set c2_p1 : Int := -c.b2 + 3 * c.b3
  set c3_p1 : Int := -2 * c.b3
  set p1W : List Int := [curr.phi1, c1_p1, c2_p1, c3_p1]
  set g1_240 : List Int :=
    [pr.g1, 12 * dK * curr.phi1, 6 * dK * c1_p1, 4 * dK * c2_p1, 3 * dK * c3_p1]
  have e1 := eval4_mkG1Cell_eq hSR.ne' hk pr.g1 c.b2 c.b3 rad
  have e2 := eval4_mkQuadCell_eq hSR.ne' hk pr.g2 curr.phi2 nx.phi2 rad
  have e3 := eval4_mkQuadCell_eq hSR.ne' hk pr.g3 curr.phi3 nx.phi3 rad
  have e8 := eval4_mkQuadCell_eq hSR.ne' hk pr.g8 curr.phi8 nx.phi8 rad
  have e4 := eval4_mkQuadCell_eq hSR.ne' hk pr.h4 curr.psi4 nx.psi4 rad
  have e7 := eval4_mkQuadCell_eq hSR.ne' hk pr.h7 curr.psi7 nx.psi7 rad
  have e9 := eval4_mkQuadCell_eq hSR.ne' hk pr.h9 curr.psi9 nx.psi9 rad
  rw [show (20 * rad - (curr.k : ℝ)) / ((c.next.k : ℝ) - (curr.k : ℝ)) = w from hw_def.symm]
    at e1 e2 e3 e8 e4 e7 e9
  -- Real values of cell polynomials:
  set ae := evalInt [curr.ae, nx.ae - curr.ae] w / S
  set lb := evalInt [curr.lB, nx.lB - curr.lB] w / S
  set t2 := evalInt [curr.t2, nx.t2 - curr.t2] w / S
  set lnu0 := evalInt [curr.lnu0, nx.lnu0 - curr.lnu0] w / S
  set lnuOp := evalInt [curr.lnuOp, nx.lnuOp - curr.lnuOp] w / S
  set alop := evalInt [curr.alphaOp, nx.alphaOp - curr.alphaOp] w / S
  set al1 := evalInt [curr.alpha1, nx.alpha1 - curr.alpha1] w / S
  set xiWe := evalInt [curr.xiWe, nx.xiWe - curr.xiWe] w / S
  set st := evalInt [curr.st, nx.st - curr.st] w / S
  set se := evalInt [curr.se, nx.se - curr.se] w / S
  set ste := evalInt [curr.ste, nx.ste - curr.ste] w / S
  set see2 := evalInt [curr.see2, nx.see2 - curr.see2] w / S
  set ste2 := evalInt [curr.ste2, nx.ste2 - curr.ste2] w / S
  set tau3 := evalInt c.tau3 w / S
  set nu0Sq := evalInt c.nu0Sq w / S
  set opC := evalInt c.opC w / S
  set c1Nu1 := evalInt c.c1Nu1 w / S
  set q03 := evalInt c.q03 w / S
  set smUb : ℝ := (r.sqrtM : ℝ) / M
  -- Positivity of linear interpolants:
  have hae : 0 < ae := div_pos (eval_linW_pos hae0 hae1 hw0 hw1) hSR
  have halop : 0 < alop := div_pos (eval_linW_pos halop0 halop1 hw0 hw1) hSR
  have hal1 : 0 < al1 := div_pos (eval_linW_pos hal10 hal11 hw0 hw1) hSR
  have hxi : 0 ≤ xiWe := div_nonneg (eval_linW_nonneg hxi0 hxi1 hw0 hw1) hSR.le
  have hst : 0 ≤ st := div_nonneg (eval_linW_nonneg hst0 hst1 hw0 hw1) hSR.le
  have hse : 0 ≤ se := div_nonneg (eval_linW_nonneg hse0 hse1 hw0 hw1) hSR.le
  have hste : 0 ≤ ste := div_nonneg (eval_linW_nonneg hste0 hste1 hw0 hw1) hSR.le
  have hsee2 : 0 ≤ see2 := div_nonneg (eval_linW_nonneg hsee20 hsee21 hw0 hw1) hSR.le
  have hste2 : 0 ≤ ste2 := div_nonneg (eval_linW_nonneg hste20 hste21 hw0 hw1) hSR.le
  -- Sub-cone 1 (`C_B`):
  have hCB : 0 ≤ ae * eval x (rcEta F) + lb * rcSigR F x + t2 * eval x (rcTau F) ^ 2 := by
    refine subcone_CB_nonneg F x hae ?_
    simp only [evalInt_sub, evalInt_scale, evalInt_mul] at bDB
    have hid : 2 * ae * t2 - 3 * lb ^ 2
        = ((2 : Int) * (evalInt [curr.ae, nx.ae - curr.ae] w * evalInt [curr.t2, nx.t2 - curr.t2] w)
            - (3 : Int) * (evalInt [curr.lB, nx.lB - curr.lB] w
              * evalInt [curr.lB, nx.lB - curr.lB] w)) / S ^ 2 := by
      simp only [ae, t2, lb]; field_simp [hSR.ne']; ring
    rw [hid]; exact div_nonneg bDB (sq_nonneg S)
  -- Sub-cone 2 (`C_nu0`):
  have hlamNu2R : 0 < (r.lamNu2 : ℝ) / S := div_pos (by exact_mod_cast hlamNu2) hSR
  have hCnu0 : 0 ≤ ((r.lamNu2 : ℝ) / S) * rcNuR F x ^ 2 + lnu0 * rcNuR F x + nu0Sq := by
    refine subcone_Cnu0_nonneg hlamNu2R ?_
    simp only [evalInt_sub, evalInt_scale, evalInt_mul, Int.cast_mul, Int.cast_ofNat] at bNu0
    have hid : 4 * ((r.lamNu2 : ℝ) / S) * nu0Sq - lnu0 ^ 2
        = (4 * (r.lamNu2 : ℝ) * evalInt c.nu0Sq w
            - evalInt [curr.lnu0, nx.lnu0 - curr.lnu0] w
              * evalInt [curr.lnu0, nx.lnu0 - curr.lnu0] w) / S ^ 2 := by
      simp only [nu0Sq, lnu0]; field_simp [hSR.ne']
    rw [hid]; exact div_nonneg bNu0 (sq_nonneg S)
  -- Sub-cone 3 (`C_op`):
  have hCop : 0 ≤ (3 * smUb * alop) * eval x (rcTau F) * eval x (rcEta F)
      + lnuOp * rcNuR F x + opC := by
    refine subcone_Cop_nonneg hF x hsm halop ?_
    simp only [evalInt_sub, evalInt_scale, evalInt_mul, Int.cast_ofNat] at bOp
    have hid : 4 * alop * opC - lnuOp ^ 2
        = (4 * (evalInt [curr.alphaOp, nx.alphaOp - curr.alphaOp] w * evalInt c.opC w)
            - evalInt [curr.lnuOp, nx.lnuOp - curr.lnuOp] w
              * evalInt [curr.lnuOp, nx.lnuOp - curr.lnuOp] w) / S ^ 2 := by
      simp only [alop, opC, lnuOp]; field_simp [hSR.ne']
    rw [hid]; exact div_nonneg bOp (sq_nonneg S)
  -- Sub-cone 4 (`C_nu1`):
  set lnu1 := 4 * G8 rad + 2 * psi9 rad
  have hCnu1 : 0 ≤ (3 * smUb * al1) * eval x (rcEta F) * (eval x (rcEta F) - 1) ^ 2
      + lnu1 * (eval x (rcEta F) - 1) * rcNuR F x + c1Nu1 * eval x (rcTau F) := by
    refine subcone_Cnu1_nonneg hF x hsmPos hsm hal1 ?_
    simp only [evalInt_sub, evalInt_scale, evalInt_mul, evalInt_add, Int.cast_ofNat] at bNu1
    have hlnu1 : lnu1 = (evalInt [pr.g8, 12 * dK * curr.phi8, 6 * dK * (nx.phi8 - curr.phi8)] w
        + 120 * evalInt [curr.psi9, nx.psi9 - curr.psi9] w) / (60 * S) := by
      simp only [lnu1, hsp8.1, hsp9.2, e8.1, e9.2, dK]
      field_simp [hSR.ne']; ring
    have hid : 4 * al1 * c1Nu1 - lnu1 ^ 2
        = (14400 * (evalInt [curr.alpha1, nx.alpha1 - curr.alpha1] w * evalInt c.c1Nu1 w)
            - (evalInt [pr.g8, 12 * dK * curr.phi8, 6 * dK * (nx.phi8 - curr.phi8)] w
                + 120 * evalInt [curr.psi9, nx.psi9 - curr.psi9] w)
              * (evalInt [pr.g8, 12 * dK * curr.phi8, 6 * dK * (nx.phi8 - curr.phi8)] w
                + 120 * evalInt [curr.psi9, nx.psi9 - curr.psi9] w))
          / (3600 * S ^ 2) := by
      rw [hlnu1]; simp only [al1, c1Nu1]; field_simp [hSR.ne']; ring
    rw [hid]; exact div_nonneg bNu1 (by positivity)
  -- Sub-cone 5 (`C_we`) and 6 (`C_bdry`):
  have hCwe : 0 ≤ xiWe * (4 * smUb * eval x (rcEta F) - eval x (rcWE F)) := by
    have hwe := hF.eval_rcWE_le x
    have heta := eval_rcEta_nonneg F x
    exact mul_nonneg hxi (by nlinarith only [hwe, heta, hsm])
  have hCbdry : 0 ≤ st * eval x (rcTau F) + se * eval x (rcEta F)
      + ste * eval x (rcTau F) * eval x (rcEta F)
      + see2 * eval x (rcEta F) * (eval x (rcEta F) - 1) ^ 2
      + ste2 * eval x (rcTau F) * (eval x (rcEta F) - 1) ^ 2 := by
    have ht := eval_rcTau_nonneg F x
    have he := eval_rcEta_nonneg F x
    positivity
  -- Sub-cone 7 (`C_gram`):
  set mu11t := (r.mu11 : ℝ) / S + xiWe + H9 rad
  set lA := 2 * (G2 rad + psi4 rad) - lb
  set lnuRem := 2 * (G3 rad + psi7 rad) - lnu0 - lnuOp
  have hCgram : 0 ≤ ((r.mu00 : ℝ) / S) * eval x (rcWT F)
      + 2 * ((r.mu01 : ℝ) / S) * eval x (rcWTE F)
      + mu11t * eval x (rcWE F) + lA * rcSigR F x + lnuRem * rcNuR F x
      + tau3 * eval x (rcTau F) := by
    have hmu00R : 0 < (r.mu00 : ℝ) / S := div_pos (by exact_mod_cast hmu00) hSR
    set mu11t_240 := pAdd (pScale 240 (pAdd [r.mu11] [curr.xiWe, nx.xiWe - curr.xiWe]))
      [pr.h9, 12 * dK * curr.psi9, 6 * dK * (nx.psi9 - curr.psi9)]
    have hmu11t_eq : mu11t = evalInt mu11t_240 w / (240 * S) := by
      simp only [mu11t, mu11t_240, xiWe, hsp9.1, e9.1, dK, evalInt_add, evalInt_scale, evalInt_cons,
        evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
        Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne']
    set dwExact := pSub (pScale r.mu00 mu11t_240) [240 * r.mu01 * r.mu01]
    have hdw_eq : ((r.mu00 : ℝ) / S) * mu11t - ((r.mu01 : ℝ) / S) ^ 2
        = evalInt dwExact w / (240 * S ^ 2) := by
      rw [hmu11t_eq]
      simp only [dwExact, evalInt_sub, evalInt_scale, evalInt_cons, evalInt_nil, mul_zero, add_zero,
        Int.cast_mul, Int.cast_ofNat]
      field_simp [hSR.ne']
    have hDw_pos : 0 < ((r.mu00 : ℝ) / S) * mu11t - ((r.mu01 : ℝ) / S) ^ 2 := by
      rw [hdw_eq]
      simp only [evalInt_sub, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_one] at bDw
      exact div_pos (by linarith only [bDw]) (by positivity)
    set lA_120 := pAdd [pr.g2, 12 * dK * curr.phi2, 6 * dK * (nx.phi2 - curr.phi2)]
      (pScale 120 (pSub (pScale 2 [curr.psi4, nx.psi4 - curr.psi4]) [curr.lB, nx.lB - curr.lB]))
    have hlA_eq : lA = evalInt lA_120 w / (120 * S) := by
      simp only [lA, lA_120, lb, hsp2.1, hsp4.2, e2.1, e4.2, dK, evalInt_add, evalInt_sub,
        evalInt_scale, Int.cast_ofNat]
      field_simp [hSR.ne']; ring
    set lnuRem_120 := pAdd [pr.g3, 12 * dK * curr.phi3, 6 * dK * (nx.phi3 - curr.phi3)]
      (pScale 120 (pSub (pScale 2 [curr.psi7, nx.psi7 - curr.psi7])
        (pAdd [curr.lnu0, nx.lnu0 - curr.lnu0] [curr.lnuOp, nx.lnuOp - curr.lnuOp])))
    have hlnuRem_eq : lnuRem = evalInt lnuRem_120 w / (120 * S) := by
      simp only [lnuRem, lnuRem_120, lnu0, lnuOp, hsp3.1, hsp7.2, e3.1, e7.2, dK, evalInt_add,
        evalInt_sub, evalInt_scale, Int.cast_ofNat]
      field_simp [hSR.ne']; ring
    refine rcGram3_nonneg F x hmu00R hDw_pos ?_
    have hdgram_eq : (((r.mu00 : ℝ) / S) * mu11t - ((r.mu01 : ℝ) / S) ^ 2) * tau3
        - (3 / 16 : ℝ) * (mu11t * lA ^ 2 - 2 * ((r.mu01 : ℝ) / S) * lA * lnuRem
          + ((r.mu00 : ℝ) / S) * lnuRem ^ 2)
        = evalInt (pSub (pScale 230400 (pMul dwExact c.tau3))
            (pScale 3 (pAdd (pSub (pMul mu11t_240 (pMul lA_120 lA_120))
              (pScale (480 * r.mu01) (pMul lA_120 lnuRem_120)))
              (pScale (240 * r.mu00) (pMul lnuRem_120 lnuRem_120))))) w
          / (55296000 * S ^ 3) := by
      rw [hdw_eq, hmu11t_eq, hlA_eq, hlnuRem_eq]
      simp only [tau3, evalInt_sub, evalInt_add, evalInt_scale, evalInt_mul, Int.cast_mul,
        Int.cast_ofNat]
      field_simp [hSR.ne']; ring
    rw [hdgram_eq]
    exact div_nonneg bGram (by positivity)
  -- Sub-cone 8 (`4 × 4` Quartic-`η` SOS matrix):
  set r20 : List Int := [(curr.k : Int), dK]
  set r20_2 := pMul r20 r20
  set r20_4 := pMul r20_2 r20_2
  set r20_6 := pMul r20_4 r20_2
  have hr20 : evalInt r20 w = 20 * rad := by
    rw [hrad_w]
    simp only [r20, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_natCast]
    ring
  set A00 : List Int := [6 * r.mScale * r.lamE4]
  set A01 := pScale (3 * r.mScale) (pSub (pScale 3 [curr.phi8, nx.phi8 - curr.phi8])
    [curr.ste2, nx.ste2 - curr.ste2])
  set A11 := pScale (6 * r.mScale) (pSub (pAdd [r.m00] (pScale 3 [curr.phi2, nx.phi2 - curr.phi2]))
    [curr.t2, nx.t2 - curr.t2])
  set A02 := pScale 120 (pSub [r.mScale * r.lamE3]
    (pAdd (pScale (3 * r.sqrtM) [curr.alpha1, nx.alpha1 - curr.alpha1])
      (pScale r.mScale [curr.see2, nx.see2 - curr.see2])))
  set A12 := pScale 120 (pSub
    (pScale r.mScale (pAdd [2 * r.m01] (pScale 3 [curr.phi3, nx.phi3 - curr.phi3])))
    (pAdd (pScale (3 * r.sqrtM) [curr.alphaOp, nx.alphaOp - curr.alphaOp])
      (pScale r.mScale [curr.ste, nx.ste - curr.ste])))
  set A22 := pSub
    (pSub
      (pAdd [9600 * r.mScale * r.m11]
        (pScale (28800 * r.mScale) [curr.phi8, nx.phi8 - curr.phi8]))
      (pAdd
        (pScale (6 * r.mScale)
          (pMul r20 [pr.g8, 12 * dK * curr.phi8, 6 * dK * (nx.phi8 - curr.phi8)]))
        (pScale (80 * r.mScale) [pr.h9, 12 * dK * curr.psi9, 6 * dK * (nx.psi9 - curr.psi9)])))
    (pAdd (pScale (28800 * r.sqrtM) [curr.alpha1, nx.alpha1 - curr.alpha1])
      (pAdd (pScale (9600 * r.mScale)
          (pAdd [curr.see2, nx.see2 - curr.see2] [curr.ste2, nx.ste2 - curr.ste2]))
        (pScale (19200 * r.mScale) c.q03)))
  set A03 := pScale (48000 * r.mScale) c.q03
  set A13 := pScale 5 (pSub
    (pSub (pAdd (pScale (12 * r.mScale * r.gvt) r20_2)
        (pScale (14400 * r.mScale) (pAdd p1W [curr.phi2, nx.phi2 - curr.phi2])))
      (pAdd
        (pScale (3 * r.mScale)
          (pMul r20 [pr.g2, 12 * dK * curr.phi2, 6 * dK * (nx.phi2 - curr.phi2)]))
        (pScale (80 * r.mScale) [pr.h4, 12 * dK * curr.psi4, 6 * dK * (nx.psi4 - curr.psi4)])))
    (pAdd (pScale (4800 * r.mScale) (pAdd c.tau3 (pAdd c.c1Nu1
        (pAdd (pScale 2 [curr.t2, nx.t2 - curr.t2])
          (pAdd [curr.st, nx.st - curr.st] [curr.ste, nx.ste - curr.ste])))))
      (pScale (14400 * r.sqrtM) [curr.alphaOp, nx.alphaOp - curr.alphaOp])))
  set A23 := pScale 200 (pSub
    (pAdd (pAdd (pScale (12 * r.mScale * r.gve) r20_2)
        (pScale (14400 * r.mScale) [curr.phi3, nx.phi3 - curr.phi3]))
      (pSub (pScale (80 * r.mScale) [pr.h4, 12 * dK * curr.psi4, 6 * dK * (nx.psi4 - curr.psi4)])
        (pAdd
          (pScale (3 * r.mScale)
            (pMul r20 [pr.g3, 12 * dK * curr.phi3, 6 * dK * (nx.phi3 - curr.phi3)]))
          (pScale (40 * r.mScale) [pr.h7, 12 * dK * curr.psi7, 6 * dK * (nx.psi7 - curr.psi7)]))))
    (pAdd (pScale (4800 * r.mScale)
        (pAdd [curr.ae, nx.ae - curr.ae]
          (pAdd [curr.se, nx.se - curr.se] [curr.ste, nx.ste - curr.ste])))
      (pScale (4800 * r.sqrtM) (pAdd (pScale 3 [curr.alphaOp, nx.alphaOp - curr.alphaOp])
        (pScale 4 [curr.xiWe, nx.xiWe - curr.xiWe])))))
  set A33 := pScale 2 (pSub
    (pAdd
      (pAdd
        (pSub [192000000 * r.mScale * r.lam0] (pScale (9600000 * r.scale * r.mScale) r20))
        (pAdd (pScale (480000 * r.mScale * r.lam1) r20_2)
          (pAdd (pScale (1200 * r.mScale * r.lam2) r20_4)
            (pScale (3 * r.mScale * r.lam3) r20_6))))
      (pSub (pScale (3 * 192000000 * r.mScale) p1W)
        (pScale (120000 * r.mScale) (pMul r20 g1_240))))
    (pAdd
      (pScale (192000000 * r.mScale) (pAdd c.nu0Sq (pAdd c.opC (pAdd c.c1Nu1
        (pAdd c.tau3 (pAdd [curr.ae, nx.ae - curr.ae] (pAdd [curr.t2, nx.t2 - curr.t2]
          (pAdd [curr.st, nx.st - curr.st]
            (pAdd [curr.se, nx.se - curr.se] [curr.ste, nx.ste - curr.ste])))))))))
      (pScale (192000000 * r.sqrtM) (pAdd (pScale 3 [curr.alphaOp, nx.alphaOp - curr.alphaOp])
        (pScale 4 [curr.xiWe, nx.xiWe - curr.xiWe])))))
  have hA00_pos : 0 < evalInt A00 w := by
    simp only [A00, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_mul,
      Int.cast_natCast, Int.cast_ofNat]
    have : (0 : ℝ) < (r.lamE4 : ℝ) := by exact_mod_cast hlamE4
    positivity
  have hM2_pos : 0 < det2R (evalInt A00 w) (evalInt A01 w) (evalInt A01 w) (evalInt A11 w) :=
    lt_of_lt_of_le zero_lt_one (by
      simpa only [evalInt_sub, evalInt_pDet2, evalInt_cons, evalInt_nil,
        mul_zero, add_zero, Int.cast_one, sub_nonneg] using bM2)
  have hM3_pos : 0 < det3R (evalInt A00 w) (evalInt A01 w) (evalInt A02 w)
      (evalInt A01 w) (evalInt A11 w) (evalInt A12 w)
      (evalInt A02 w) (evalInt A12 w) (evalInt A22 w) :=
    lt_of_lt_of_le zero_lt_one (by
      simpa only [evalInt_sub, evalInt_pDet3, evalInt_cons, evalInt_nil,
        mul_zero, add_zero, Int.cast_one, sub_nonneg] using bM3)
  have hM4_nn : 0 ≤ det4SymR (evalInt A00 w) (evalInt A01 w) (evalInt A02 w) (evalInt A03 w)
      (evalInt A11 w) (evalInt A12 w) (evalInt A13 w)
      (evalInt A22 w) (evalInt A23 w) (evalInt A33 w) := by
    rwa [evalInt_pDet4Sym] at bM4
  set tm1 := eval x (rcTau F) - 1
  set em1 := eval x (rcEta F) - 1
  have hQ4 := quad4_nonneg_of_minors hA00_pos hM2_pos hM3_pos hM4_nn
    (em1 ^ 2) tm1 (em1 / 40) (1 / 8000)
  -- Connect `quad4SymR A` to `6 * S * M * quad4SymR q`:
  set q00 := (r.lam0 : ℝ) / S - rad + ((r.lam1 : ℝ) / S) * rad ^ 2
    + ((r.lam2 : ℝ) / S) * rad ^ 4 + ((r.lam3 : ℝ) / S) * rad ^ 6
    + 3 * (phi1 rad - rad * G1 rad)
    - (nu0Sq + opC + c1Nu1 + tau3 + ae + t2 + 3 * smUb * alop + 4 * smUb * xiWe + st + se + ste)
  set q01 := (1 / 2 : ℝ) * (((r.gvt : ℝ) / S) * rad ^ 2 + 3 * phi1 rad
    + 3 * (phi2 rad - rad * G2 rad) - 4 * H4 rad
    - (tau3 + c1Nu1 + 2 * t2 + 3 * smUb * alop + st + ste))
  set q02 := (1 / 2 : ℝ) * (((r.gve : ℝ) / S) * rad ^ 2 + 3 * (phi3 rad - rad * G3 rad)
    + 4 * H4 rad - 2 * H7 rad - (ae + 3 * smUb * alop + 4 * smUb * xiWe + se + ste))
  set q11 := (r.m00 : ℝ) / S + 3 * phi2 rad - t2
  set q12 := (1 / 2 : ℝ) * (2 * ((r.m01 : ℝ) / S) + 3 * phi3 rad - (3 * smUb * alop + ste))
  set q13 := (1 / 2 : ℝ) * (3 * phi8 rad - ste2)
  set q22 := (r.m11 : ℝ) / S + 3 * (phi8 rad - rad * G8 rad) - 2 * H9 rad
    - (3 * smUb * al1 + see2 + ste2) - 2 * q03
  set q23 := (1 / 2 : ℝ) * ((r.lamE3 : ℝ) / S - (3 * smUb * al1 + see2))
  set q33 := (r.lamE4 : ℝ) / S
  have hr20_2 : evalInt r20_2 w = (20 * rad) ^ 2 := by
    simp only [r20_2, evalInt_mul, hr20]; ring
  have hr20_4 : evalInt r20_4 w = (20 * rad) ^ 4 := by
    simp only [r20_4, evalInt_mul, hr20_2]; ring
  have hr20_6 : evalInt r20_6 w = (20 * rad) ^ 6 := by
    simp only [r20_6, evalInt_mul, hr20_4, hr20_2]; ring
  have hQ_scale : quad4SymR (evalInt A00 w) (evalInt A01 w) (evalInt A02 w) (evalInt A03 w)
      (evalInt A11 w) (evalInt A12 w) (evalInt A13 w)
      (evalInt A22 w) (evalInt A23 w) (evalInt A33 w)
      (em1 ^ 2) tm1 (em1 / 40) (1 / 8000)
      = (6 * S * M) * quad4SymR q33 q13 q23 q03 q11 q12 q01 q22 q02 q00
          (em1 ^ 2) tm1 em1 1 := by
    have hA00e : evalInt A00 w = (6 * S * M) * q33 := by
      simp only [A00, q33, M, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_mul,
        Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne']
    have hA01e : evalInt A01 w = (6 * S * M) * q13 := by
      simp only [A01, q13, M, hsp8.2, e8.2, ste2, evalInt_scale, evalInt_sub, evalInt_cons,
        evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
        Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne']; ring
    have hA11e : evalInt A11 w = (6 * S * M) * q11 := by
      simp only [A11, q11, M, hsp2.2, e2.2, t2, evalInt_scale, evalInt_sub, evalInt_add,
        evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
        Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne']
    have hA02e : evalInt A02 w = 40 * (6 * S * M) * q23 := by
      simp only [A02, q23, smUb, M, al1, see2, evalInt_scale, evalInt_sub, evalInt_add,
        evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
        Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne', hMR.ne']; ring
    have hA12e : evalInt A12 w = 40 * (6 * S * M) * q12 := by
      simp only [A12, q12, smUb, M, hsp3.2, e3.2, alop, ste, evalInt_scale, evalInt_sub,
        evalInt_add, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub,
        Int.cast_mul, Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne', hMR.ne']; ring
    have hA22e : evalInt A22 w = 1600 * (6 * S * M) * q22 := by
      simp only [A22, q22, smUb, M, hsp8.1, hsp8.2, hsp9.1, e8.1, e8.2, e9.1, dK, nx,
        al1, see2, ste2, q03, evalInt_sub, evalInt_add, evalInt_scale, evalInt_mul, hr20,
        evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_mul, Int.cast_natCast,
        Int.cast_ofNat]
      rw [hrad_w]
      field_simp [hSR.ne', hMR.ne']; ring
    have hA03e : evalInt A03 w = 8000 * (6 * S * M) * q03 := by
      simp only [A03, q03, M, evalInt_scale, Int.cast_mul, Int.cast_natCast, Int.cast_ofNat]
      field_simp [hSR.ne']; ring
    have hA13e : evalInt A13 w = 8000 * (6 * S * M) * q01 := by
      simp only [A13, q01, smUb, M, hsp1.2, hsp2.1, hsp2.2, hsp4.1, e1.2, e2.1, e2.2, e4.1,
        p1W, c1_p1, c2_p1, c3_p1, dK, nx, tau3, c1Nu1, t2, st, ste, alop,
        evalInt_scale, evalInt_sub, evalInt_add, evalInt_mul,
        hr20_2, hr20, Int.cast_mul, Int.cast_natCast, Int.cast_ofNat]
      rw [hrad_w]
      field_simp [hSR.ne', hMR.ne']; ring
    have hA23e : evalInt A23 w = 320000 * (6 * S * M) * q02 := by
      simp only [A23, q02, smUb, M, hsp3.1, hsp3.2, hsp4.1, hsp7.1, e3.1, e3.2, e4.1, e7.1,
        dK, nx, ae, se, ste, alop, xiWe, evalInt_scale, evalInt_sub, evalInt_add, evalInt_mul,
        hr20_2, hr20, Int.cast_mul, Int.cast_natCast, Int.cast_ofNat]
      rw [hrad_w]
      field_simp [hSR.ne', hMR.ne']; ring
    have hA33e : evalInt A33 w = 64000000 * (6 * S * M) * q00 := by
      simp only [A33, q00, smUb, S, M, hsp1.1, hsp1.2, e1.1, e1.2,
        p1W, g1_240, c1_p1, c2_p1, c3_p1, dK, nx, nu0Sq, opC, c1Nu1, tau3, ae, t2, st, se, ste,
        alop, xiWe, evalInt_scale, evalInt_sub, evalInt_add, evalInt_mul,
        hr20_6, hr20_4, hr20_2, hr20, Int.cast_mul, Int.cast_natCast, Int.cast_ofNat]
      have hlam0_ev : evalInt [192000000 * ↑r.mScale * r.lam0] w
          = 192000000 * (r.mScale : ℝ) * (r.lam0 : ℝ) := by
        simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_mul,
          Int.cast_natCast, Int.cast_ofNat]
      rw [hlam0_ev, hrad_w]
      field_simp [hSR.ne', hMR.ne']; ring
    rw [hA00e, hA01e, hA11e, hA02e, hA12e, hA22e, hA03e, hA13e, hA23e, hA33e]
    unfold quad4SymR; ring
  have hQ_nn : 0 ≤ quad4SymR q33 q13 q23 q03 q11 q12 q01 q22 q02 q00 (em1 ^ 2) tm1 em1 1 :=
    nonneg_of_mul_nonneg_right (hQ_scale ▸ hQ4) (by positivity : 0 < 6 * S * M)
  -- Assemble the 8-variable identity and `rcNuR² ≤ rcNuPoly²`:
  have hid := rc3_interior_8var_id
    ((r.lam0 : ℝ) / S) ((r.lam1 : ℝ) / S) ((r.lam2 : ℝ) / S) ((r.lam3 : ℝ) / S)
    ((r.m00 : ℝ) / S) ((r.m01 : ℝ) / S) ((r.m11 : ℝ) / S)
    ((r.mu00 : ℝ) / S) ((r.mu01 : ℝ) / S) ((r.mu11 : ℝ) / S)
    ((r.gvt : ℝ) / S) ((r.gve : ℝ) / S) ((r.lamNu2 : ℝ) / S)
    ((r.lamE3 : ℝ) / S) ((r.lamE4 : ℝ) / S) smUb
    (phi1 rad) (phi2 rad) (phi3 rad) (phi8 rad) (psi4 rad) (psi7 rad) (psi9 rad)
    (G1 rad) (G2 rad) (G3 rad) (G8 rad) (H4 rad) (H7 rad) (H9 rad)
    lb ae t2 lnu0 lnuOp alop al1 xiWe st se ste see2 ste2
    tau3 nu0Sq opC c1Nu1 q03 rad
    (eval x (rcTau F)) (eval x (rcEta F)) (rcSigR F x) (rcNuR F x)
    (eval x (rcWT F)) (eval x (rcWTE F)) (eval x (rcWE F))
  have hrad_pows :
      rad ^ 2 = eval x F ^ 2 ∧ rad ^ 4 = eval x F ^ 4 ∧ rad ^ 6 = eval x F ^ 6 := by
    have h2 : rad ^ 2 = eval x F ^ 2 := sq_abs (eval x F)
    refine ⟨h2, ?_, ?_⟩
    · calc rad ^ 4 = (rad ^ 2) ^ 2 := by ring
        _ = (eval x F ^ 2) ^ 2 := by rw [h2]
        _ = eval x F ^ 4 := by ring
    · calc rad ^ 6 = (rad ^ 2) ^ 3 := by ring
        _ = (eval x F ^ 2) ^ 3 := by rw [h2]
        _ = eval x F ^ 6 := by ring
  have hnu_le : ((r.lamNu2 : ℝ) / S) * rcNuR F x ^ 2
      ≤ ((r.lamNu2 : ℝ) / S) * eval x (rcNuPoly F) ^ 2 :=
    mul_le_mul_of_nonneg_left (rcNuR_sq_le_poly F x) hlamNu2R.le
  have hbase_ge : ((r.lam0 : ℝ) / S) + ((r.lam1 : ℝ) / S) * rad ^ 2
        + ((r.lam2 : ℝ) / S) * rad ^ 4 + ((r.lam3 : ℝ) / S) * rad ^ 6
        + ((r.m00 : ℝ) / S) * tm1 ^ 2 + 2 * ((r.m01 : ℝ) / S) * tm1 * em1
        + ((r.m11 : ℝ) / S) * em1 ^ 2
        + ((r.mu00 : ℝ) / S) * eval x (rcWT F) + 2 * ((r.mu01 : ℝ) / S) * eval x (rcWTE F)
        + ((r.mu11 : ℝ) / S) * eval x (rcWE F)
        + ((r.gvt : ℝ) / S) * rad ^ 2 * tm1 + ((r.gve : ℝ) / S) * rad ^ 2 * em1
        + ((r.lamNu2 : ℝ) / S) * rcNuR F x ^ 2
        + ((r.lamE3 : ℝ) / S) * em1 ^ 3 + ((r.lamE4 : ℝ) / S) * em1 ^ 4
      ≤ eval x (rcRawBasePoly r F) := by
    simp only [rcRawBasePoly, map_add, map_mul, map_pow, map_sub, eval_C, S]
    rw [← hrad_pows.1, ← hrad_pows.2.1, ← hrad_pows.2.2]
    dsimp only [tm1, em1]
    have hm01_2 : (2 * (r.m01 : ℝ) / (r.scale : ℝ))
        = 2 * ((r.m01 : ℝ) / (r.scale : ℝ)) := by ring
    have hmu01_2 : (2 * (r.mu01 : ℝ) / (r.scale : ℝ))
        = 2 * ((r.mu01 : ℝ) / (r.scale : ℝ)) := by ring
    rw [hm01_2, hmu01_2]
    linarith only [hnu_le]
  dsimp only [rcBr1, rcBr2, rcBr3, rcBr8, rcBr4, rcBr7, rcBr9]
  change rad ≤ _
  dsimp only at hid
  linarith only [hbase_ge, hid, hCgram, hCB, hCnu0, hCop, hCnu1, hCwe, hCbdry, hQ_nn]

/-- Soundness of `checkRC3Tail`: pointwise domination on `[last.k / 20, ∞)`. -/
lemma checkRC3Tail_sound {d : ℕ} {r : RealChaos3Row} {F : MvPolynomial (Fin d) ℝ}
    (hS_pos : 0 < r.scale) (hlamNu2 : 0 < r.lamNu2)
    (hlamE4 : 0 < r.lamE4) (_hdelta : 0 ≤ r.deltaM11)
    (hetaHigh : r.lamE3 * r.lamE3 ≤ 4 * r.lamE4 * r.deltaM11)
    (hm00 : 0 < r.m00) (hmu00 : 0 < r.mu00) (hmuDet : r.mu01 * r.mu01 < r.mu00 * r.mu11)
    (hxt0 : 0 ≤ r.xt0Tail) (hxt2 : 0 ≤ r.xt2Tail)
    (hxe0 : 0 ≤ r.xe0Tail) (hxe2 : 0 ≤ r.xe2Tail) (hxte : 0 ≤ r.xteTail)
    {last : RC3Knot} {pr : RC3Prims}
    (htail : checkRC3Tail r last pr = true)
    {G1 phi1 G2 phi2 G3 phi3 G8 phi8 H4 psi4 H7 psi7 H9 psi9 : ℝ → ℝ}
    (x : Fin d → ℝ) (hrad : (last.k : ℝ) / 20 ≤ |eval x F|)
    (hsp1 : G1 |eval x F|
        = ((pr.g1 : ℝ) - 12 * (last.k : ℝ) * (last.phi1 : ℝ)) / (240 * (r.scale : ℝ))
          + ((last.phi1 : ℝ) / (r.scale : ℝ)) * |eval x F|
      ∧ phi1 |eval x F| = (last.phi1 : ℝ) / (r.scale : ℝ))
    (hzero : G2 |eval x F| = 0 ∧ phi2 |eval x F| = 0 ∧ G3 |eval x F| = 0 ∧ phi3 |eval x F| = 0
      ∧ G8 |eval x F| = 0 ∧ phi8 |eval x F| = 0 ∧ H4 |eval x F| = 0 ∧ psi4 |eval x F| = 0
      ∧ H7 |eval x F| = 0 ∧ psi7 |eval x F| = 0 ∧ H9 |eval x F| = 0 ∧ psi9 |eval x F| = 0) :
    |eval x F| ≤ eval x (rcRawBasePoly r F)
      + rcBr1 F G1 phi1 x + rcBr2 F G2 phi2 x + rcBr3 F G3 phi3 x + rcBr8 F G8 phi8 x
      + rcBr4 F H4 psi4 x + rcBr7 F H7 psi7 x + rcBr9 F H9 psi9 x := by
  set rad := |eval x F|
  set S : ℝ := (r.scale : ℝ)
  have hSR : 0 < S := Nat.cast_pos.mpr hS_pos
  set R : ℝ := 20 * rad
  have hR_ge : (last.k : ℝ) ≤ R := by simp only [R]; linarith only [hrad]
  unfold checkRC3Tail at htail
  simp only [Bool.and_eq_true, decide_eq_true_eq] at htail
  obtain ⟨hm2Tail, hray⟩ := htail
  have hm3Tail := rayOK_sound hray hR_ge
  set m11Eff : Int := r.m11 - r.deltaM11
  set t00 : List Int := [6 * r.m00]
  set t01 : List Int := [6 * r.m01 - 3 * r.xteTail]
  set t11 : List Int := [6 * m11Eff]
  set t02 : List Int :=
    [24000 * (-2 * r.m00 - 2 * r.m01 + 3 * last.phi1 - r.xt0Tail)
      + 60 * r.xt2Tail * (last.k : Int) * (last.k : Int), 0, 60 * (r.gvt - r.xt2Tail)]
  set t12 : List Int :=
    [24000 * (-2 * r.m01 - 2 * m11Eff - r.xe0Tail)
      + 60 * r.xe2Tail * (last.k : Int) * (last.k : Int), 0, 60 * (r.gve - r.xe2Tail)]
  set t22 : List Int :=
    [384000000 * (r.lam0 + r.m00 + 2 * r.m01 + m11Eff),
     -19200000 * (r.scale : Int) - 240000 * (pr.g1 - 12 * (last.k : Int) * last.phi1),
     960000 * (r.lam1 - r.gvt - r.gve) - 2880000 * last.phi1,
     0, 2400 * r.lam2, 0, 6 * r.lam3]
  have ht00_pos : 0 < evalInt t00 R := by
    simp only [t00, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_mul, Int.cast_ofNat]
    have : (0 : ℝ) < (r.m00 : ℝ) := by exact_mod_cast hm00
    linarith
  have ht_d2 : 0 < det2R (evalInt t00 R) (evalInt t01 R) (evalInt t01 R) (evalInt t11 R) := by
    simp only [det2R, t00, t01, t11, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    have hm2R : (0 : ℝ)
        < ((36 * r.m00 * m11Eff - (6 * r.m01 - 3 * r.xteTail) ^ 2 : Int) : ℝ) := by
      exact_mod_cast hm2Tail
    push_cast at hm2R ⊢
    linarith
  have ht_d3 : 0 ≤ det3R (evalInt t00 R) (evalInt t01 R) (evalInt t02 R)
      (evalInt t01 R) (evalInt t11 R) (evalInt t12 R)
      (evalInt t02 R) (evalInt t12 R) (evalInt t22 R) := by
    rwa [evalInt_pDet3] at hm3Tail
  have hQ3 := quad3_nonneg_of_minors ht00_pos ht_d2 ht_d3
    (eval x (rcTau F)) (eval x (rcEta F)) (1 / 8000)
  -- Nonnegative tail sub-cones:
  have hCw : 0 ≤ ((r.mu00 : ℝ) / S) * eval x (rcWT F)
      + 2 * ((r.mu01 : ℝ) / S) * eval x (rcWTE F)
      + ((r.mu11 : ℝ) / S) * eval x (rcWE F) := by
    have hmu00R : 0 < (r.mu00 : ℝ) / S := div_pos (by exact_mod_cast hmu00) hSR
    have hDw : 0 < ((r.mu00 : ℝ) / S) * ((r.mu11 : ℝ) / S) - ((r.mu01 : ℝ) / S) ^ 2 := by
      have hid : ((r.mu00 : ℝ) / S) * ((r.mu11 : ℝ) / S) - ((r.mu01 : ℝ) / S) ^ 2
          = (((r.mu00 * r.mu11 - r.mu01 * r.mu01 : Int) : ℝ)) / S ^ 2 := by
        push_cast; field_simp [hSR.ne']
      rw [hid]
      have : (0 : ℝ) < ((r.mu00 * r.mu11 - r.mu01 * r.mu01 : Int) : ℝ) := by
        exact_mod_cast Int.sub_pos.mpr hmuDet
      exact div_pos this (sq_pos_of_pos hSR)
    have hg := rcGram3_nonneg F x hmu00R hDw (lA := 0) (lNu := 0) (T3 := 0) (by norm_num)
    simpa using hg
  have hCnu : 0 ≤ ((r.lamNu2 : ℝ) / S) * eval x (rcNuPoly F) ^ 2 :=
    mul_nonneg (div_nonneg (by exact_mod_cast hlamNu2.le) hSR.le) (sq_nonneg _)
  set em1 := eval x (rcEta F) - 1
  have hCeta : 0 ≤ ((r.deltaM11 : ℝ) / S) * em1 ^ 2 + ((r.lamE3 : ℝ) / S) * em1 ^ 3
      + ((r.lamE4 : ℝ) / S) * em1 ^ 4 := by
    have h4pos : 0 < 4 * (r.lamE4 : ℝ) * S := by
      have : (0 : ℝ) < (r.lamE4 : ℝ) := by exact_mod_cast hlamE4
      positivity
    have hdet : 0 ≤ 4 * (r.lamE4 : ℝ) * (r.deltaM11 : ℝ) - (r.lamE3 : ℝ) ^ 2 := by
      have : ((r.lamE3 * r.lamE3 : Int) : ℝ) ≤ ((4 * r.lamE4 * r.deltaM11 : Int) : ℝ) := by
        exact_mod_cast hetaHigh
      push_cast at this; linarith
    have hid : (4 * (r.lamE4 : ℝ) * S)
        * (((r.deltaM11 : ℝ) / S) * em1 ^ 2 + ((r.lamE3 : ℝ) / S) * em1 ^ 3
          + ((r.lamE4 : ℝ) / S) * em1 ^ 4)
        = em1 ^ 2 * ((2 * (r.lamE4 : ℝ) * em1 + (r.lamE3 : ℝ)) ^ 2
          + (4 * (r.lamE4 : ℝ) * (r.deltaM11 : ℝ) - (r.lamE3 : ℝ) ^ 2)) := by
      field_simp [hSR.ne']; ring
    have hrhs : 0 ≤ em1 ^ 2 * ((2 * (r.lamE4 : ℝ) * em1 + (r.lamE3 : ℝ)) ^ 2
        + (4 * (r.lamE4 : ℝ) * (r.deltaM11 : ℝ) - (r.lamE3 : ℝ) ^ 2)) :=
      mul_nonneg (sq_nonneg em1) (add_nonneg (sq_nonneg _) hdet)
    rw [← hid] at hrhs
    exact nonneg_of_mul_nonneg_right hrhs h4pos
  have hrad2_ge : 0 ≤ rad ^ 2 - ((last.k : ℝ) / 20) ^ 2 := by
    have hk0 : 0 ≤ (last.k : ℝ) / 20 := by positivity
    nlinarith
  have hCxi : 0 ≤ (((r.xt0Tail : ℝ) / S)
          + ((r.xt2Tail : ℝ) / S) * (rad ^ 2 - ((last.k : ℝ) / 20) ^ 2))
        * eval x (rcTau F)
      + (((r.xe0Tail : ℝ) / S) + ((r.xe2Tail : ℝ) / S) * (rad ^ 2 - ((last.k : ℝ) / 20) ^ 2))
        * eval x (rcEta F)
      + ((r.xteTail : ℝ) / S) * eval x (rcTau F) * eval x (rcEta F) := by
    have ht := eval_rcTau_nonneg F x
    have he := eval_rcEta_nonneg F x
    have c1 : 0 ≤ (r.xt0Tail : ℝ) / S := div_nonneg (by exact_mod_cast hxt0) hSR.le
    have c2 : 0 ≤ (r.xt2Tail : ℝ) / S := div_nonneg (by exact_mod_cast hxt2) hSR.le
    have c3 : 0 ≤ (r.xe0Tail : ℝ) / S := div_nonneg (by exact_mod_cast hxe0) hSR.le
    have c4 : 0 ≤ (r.xe2Tail : ℝ) / S := div_nonneg (by exact_mod_cast hxe2) hSR.le
    have c5 : 0 ≤ (r.xteTail : ℝ) / S := div_nonneg (by exact_mod_cast hxte) hSR.le
    positivity
  have hrad_pows :
      rad ^ 2 = eval x F ^ 2 ∧ rad ^ 4 = eval x F ^ 4 ∧ rad ^ 6 = eval x F ^ 6 := by
    have h2 : rad ^ 2 = eval x F ^ 2 := sq_abs (eval x F)
    refine ⟨h2, by rw [show rad ^ 4 = (rad ^ 2) ^ 2 by ring, h2]; ring,
      by rw [show rad ^ 6 = (rad ^ 2) ^ 3 by ring, h2]; ring⟩
  have hBrZero : rcBr2 F G2 phi2 x = 0 ∧ rcBr3 F G3 phi3 x = 0 ∧ rcBr8 F G8 phi8 x = 0
      ∧ rcBr4 F H4 psi4 x = 0 ∧ rcBr7 F H7 psi7 x = 0 ∧ rcBr9 F H9 psi9 x = 0 := by
    rcases hzero with ⟨z1, z2, z3, z4, z5, z6, z7, z8, z9, z10, z11, z12⟩
    simp [rcBr2, rcBr3, rcBr8, rcBr4, rcBr7, rcBr9, rad, z1, z2, z3, z4, z5, z6, z7, z8, z9,
      z10, z11, z12]
  rcases hBrZero with ⟨hb2, hb3, hb8, hb4, hb7, hb9⟩
  rw [hb2, hb3, hb8, hb4, hb7, hb9]
  simp only [add_zero]
  have hid : (6 * S) * (eval x (rcRawBasePoly r F) + rcBr1 F G1 phi1 x - rad)
      = (6 * S) * ((((r.mu00 : ℝ) / S) * eval x (rcWT F)
            + 2 * ((r.mu01 : ℝ) / S) * eval x (rcWTE F)
            + ((r.mu11 : ℝ) / S) * eval x (rcWE F))
          + ((r.lamNu2 : ℝ) / S) * eval x (rcNuPoly F) ^ 2
          + (((r.deltaM11 : ℝ) / S) * em1 ^ 2 + ((r.lamE3 : ℝ) / S) * em1 ^ 3
            + ((r.lamE4 : ℝ) / S) * em1 ^ 4)
          + ((((r.xt0Tail : ℝ) / S)
                + ((r.xt2Tail : ℝ) / S) * (rad ^ 2 - ((last.k : ℝ) / 20) ^ 2))
              * eval x (rcTau F)
            + (((r.xe0Tail : ℝ) / S)
                + ((r.xe2Tail : ℝ) / S) * (rad ^ 2 - ((last.k : ℝ) / 20) ^ 2))
              * eval x (rcEta F)
            + ((r.xteTail : ℝ) / S) * eval x (rcTau F) * eval x (rcEta F)))
        + quad3SymR (evalInt t00 R) (evalInt t01 R) (evalInt t02 R)
            (evalInt t11 R) (evalInt t12 R) (evalInt t22 R)
            (eval x (rcTau F)) (eval x (rcEta F)) (1 / 8000) := by
    simp only [rcRawBasePoly, rcBr1, map_add, map_mul, map_pow, map_sub, eval_C]
    rw [← hrad_pows.1, ← hrad_pows.2.1, ← hrad_pows.2.2, hsp1.1, hsp1.2]
    simp only [quad3SymR, t00, t01, t11, t02, t12, t22, m11Eff, em1, R, S,
      evalInt_cons, evalInt_nil, mul_zero, add_zero]
    push_cast
    field_simp [hSR.ne']
    ring
  have h6S : 0 < 6 * S := by positivity
  have hrhs : 0 ≤ (6 * S) * (eval x (rcRawBasePoly r F) + rcBr1 F G1 phi1 x - rad) := by
    rw [hid]
    have hsum : 0 ≤ (((r.mu00 : ℝ) / S) * eval x (rcWT F)
          + 2 * ((r.mu01 : ℝ) / S) * eval x (rcWTE F)
          + ((r.mu11 : ℝ) / S) * eval x (rcWE F))
        + ((r.lamNu2 : ℝ) / S) * eval x (rcNuPoly F) ^ 2
        + (((r.deltaM11 : ℝ) / S) * em1 ^ 2 + ((r.lamE3 : ℝ) / S) * em1 ^ 3
          + ((r.lamE4 : ℝ) / S) * em1 ^ 4)
        + ((((r.xt0Tail : ℝ) / S)
              + ((r.xt2Tail : ℝ) / S) * (rad ^ 2 - ((last.k : ℝ) / 20) ^ 2))
            * eval x (rcTau F)
          + (((r.xe0Tail : ℝ) / S)
              + ((r.xe2Tail : ℝ) / S) * (rad ^ 2 - ((last.k : ℝ) / 20) ^ 2))
            * eval x (rcEta F)
          + ((r.xteTail : ℝ) / S) * eval x (rcTau F) * eval x (rcEta F)) := by
      linarith [hCw, hCnu, hCeta, hCxi]
    exact add_nonneg (mul_nonneg h6S.le hsum) hQ3
  have hdiff := nonneg_of_mul_nonneg_right hrhs h6S
  change rad ≤ _
  linarith

/-! ### Recursive Chain Extraction and Global Pointwise Domination -/

lemma checkRC3Chain_props {r : RealChaos3Row} :
    ∀ (curr : RC3Knot) (pr : RC3Prims) (cells : List RC3Cell),
      checkRC3Chain r curr pr cells = true →
      ChainKnotsInc curr cells
        ∧ QuadSplineEndZero RC3Knot.phi2 curr pr.g2 cells
        ∧ QuadSplineEndZero RC3Knot.phi3 curr pr.g3 cells
        ∧ QuadSplineEndZero RC3Knot.phi8 curr pr.g8 cells
        ∧ QuadSplineEndZero RC3Knot.psi4 curr pr.h4 cells
        ∧ QuadSplineEndZero RC3Knot.psi7 curr pr.h7 cells
        ∧ QuadSplineEndZero RC3Knot.psi9 curr pr.h9 cells
  | last, pr, [] => fun h ↦ by
      unfold checkRC3Chain at h
      simp only [Bool.and_eq_true, and_assoc, beq_iff_eq] at h
      rcases h with ⟨_, hp2, hp3, hp8, hps4, hps7, hps9, hg2, hg3, hg8, hh4, hh7, hh9, _⟩
      exact ⟨trivial, ⟨hp2, hg2⟩, ⟨hp3, hg3⟩, ⟨hp8, hg8⟩, ⟨hps4, hh4⟩,
        ⟨hps7, hh7⟩, ⟨hps9, hh9⟩⟩
  | curr, pr, c :: rest => fun h ↦ by
      unfold checkRC3Chain at h
      simp only [Bool.and_eq_true, and_assoc, decide_eq_true_eq] at h
      rcases h with ⟨hk, _, _, hrest⟩
      obtain ⟨ih1, ih2, ih3, ih4, ih5, ih6, ih7⟩ :=
        checkRC3Chain_props c.next (stepRC3Prims curr c.next c.b2 pr) rest hrest
      exact ⟨⟨hk, ih1⟩, ih2, ih3, ih4, ih5, ih6, ih7⟩

lemma checkRC3Chain_knotSigns_next {r : RealChaos3Row} {pr : RC3Prims}
    {nx : RC3Knot} {rest : List RC3Cell}
    (h : checkRC3Chain r nx pr rest = true) :
    rc3KnotSignsOK nx = true := by
  cases rest with
  | nil =>
      unfold checkRC3Chain at h
      simp only [Bool.and_eq_true, and_assoc] at h
      exact h.1
  | cons c2 rest2 =>
      unfold checkRC3Chain at h
      simp only [Bool.and_eq_true, and_assoc] at h
      exact h.2.1

lemma checkRC3Chain_pointwise {d : ℕ} {r : RealChaos3Row} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hS_pos : 0 < r.scale) (hM_pos : 0 < r.mScale)
    (hsmPos : 0 < ((r.sqrtM : ℝ) / (r.mScale : ℝ)))
    (hsm : √(rcM F) ≤ (r.sqrtM : ℝ) / (r.mScale : ℝ))
    (hlamNu2 : 0 < r.lamNu2) (hlamE4 : 0 < r.lamE4) (hdelta : 0 ≤ r.deltaM11)
    (hetaHigh : r.lamE3 * r.lamE3 ≤ 4 * r.lamE4 * r.deltaM11)
    (hm00 : 0 < r.m00) (hmu00 : 0 < r.mu00) (hmuDet : r.mu01 * r.mu01 < r.mu00 * r.mu11)
    (hxt0 : 0 ≤ r.xt0Tail) (hxt2 : 0 ≤ r.xt2Tail)
    (hxe0 : 0 ≤ r.xe0Tail) (hxe2 : 0 ≤ r.xe2Tail) (hxte : 0 ≤ r.xteTail) :
    ∀ (curr : RC3Knot) (pr : RC3Prims) (cells : List RC3Cell),
      checkRC3Chain r curr pr cells = true →
      ∀ (x : Fin d → ℝ), (curr.k : ℝ) / 20 ≤ |eval x F| →
      let S : ℝ := (r.scale : ℝ)
      let (cs1, tl1) := buildG1Spline S curr pr.g1 cells
      let cs2 := buildQuadSpline S RC3Knot.phi2 curr pr.g2 cells
      let cs3 := buildQuadSpline S RC3Knot.phi3 curr pr.g3 cells
      let cs8 := buildQuadSpline S RC3Knot.phi8 curr pr.g8 cells
      let cs4 := buildQuadSpline S RC3Knot.psi4 curr pr.h4 cells
      let cs7 := buildQuadSpline S RC3Knot.psi7 curr pr.h7 cells
      let cs9 := buildQuadSpline S RC3Knot.psi9 curr pr.h9 cells
      |eval x F| ≤ eval x (rcRawBasePoly r F)
        + rcBr1 F (evalSpline cs1 tl1) (derivSpline cs1 tl1) x
        + rcBr2 F (evalSpline cs2 (0, 0)) (derivSpline cs2 (0, 0)) x
        + rcBr3 F (evalSpline cs3 (0, 0)) (derivSpline cs3 (0, 0)) x
        + rcBr8 F (evalSpline cs8 (0, 0)) (derivSpline cs8 (0, 0)) x
        + rcBr4 F (evalSpline cs4 (0, 0)) (derivSpline cs4 (0, 0)) x
        + rcBr7 F (evalSpline cs7 (0, 0)) (derivSpline cs7 (0, 0)) x
        + rcBr9 F (evalSpline cs9 (0, 0)) (derivSpline cs9 (0, 0)) x
  | last, pr, [] => fun hch x hrad ↦ by
      unfold checkRC3Chain at hch
      simp only [Bool.and_eq_true] at hch
      have htail := hch.2
      simp only [buildG1Spline, buildQuadSpline]
      exact checkRC3Tail_sound hS_pos hlamNu2 hlamE4 hdelta hetaHigh hm00 hmu00 hmuDet
        hxt0 hxt2 hxe0 hxe2 hxte htail x hrad
        ⟨rfl, rfl⟩
        ⟨by simp [evalSpline], by simp [derivSpline], by simp [evalSpline], by simp [derivSpline],
         by simp [evalSpline], by simp [derivSpline], by simp [evalSpline], by simp [derivSpline],
         by simp [evalSpline], by simp [derivSpline], by simp [evalSpline], by simp [derivSpline]⟩
  | curr, pr, c :: rest => fun hch x hrad ↦ by
      unfold checkRC3Chain at hch
      simp only [Bool.and_eq_true, and_assoc, decide_eq_true_eq] at hch
      rcases hch with ⟨hk, hkn0, hcell, hrest⟩
      have hkn1 := checkRC3Chain_knotSigns_next hrest
      by_cases hlt : |eval x F| < (c.next.k : ℝ) / 20
      · rcases hsp1 : buildG1Spline (r.scale : ℝ) c.next
          (pr.g1 + ((c.next.k : Int) - (curr.k : Int)) * (6 * (curr.phi1 + c.next.phi1) + 2 * c.b2))
          rest with ⟨cs1', tl1'⟩
        simp only [buildG1Spline, hsp1, buildQuadSpline]
        exact checkRC3OneCell_sound hF hS_pos hM_pos hsmPos hsm hlamNu2 hlamE4 hmu00 hk hkn0 hkn1
          hcell x hrad hlt.le
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
          ⟨by simp [evalSpline, hlt], by simp [derivSpline, hlt]⟩
      · have hge : (c.next.k : ℝ) / 20 ≤ |eval x F| := not_lt.mp hlt
        have ih := checkRC3Chain_pointwise hF hS_pos hM_pos hsmPos hsm hlamNu2 hlamE4 hdelta
          hetaHigh hm00 hmu00 hmuDet hxt0 hxt2 hxe0 hxe2 hxte c.next
          (stepRC3Prims curr c.next c.b2 pr) rest hrest x hge
        rcases hsp1 : buildG1Spline (r.scale : ℝ) c.next
          (pr.g1 + ((c.next.k : Int) - (curr.k : Int)) * (6 * (curr.phi1 + c.next.phi1) + 2 * c.b2))
          rest with ⟨cs1', tl1'⟩
        simp only [stepRC3Prims, hsp1] at ih
        simp only [buildG1Spline, hsp1, buildQuadSpline,
          rcBr1, rcBr2, rcBr3, rcBr8, rcBr4, rcBr7, rcBr9,
          evalSpline, derivSpline, hlt, ↓reduceIte]
        simpa only [rcBr1, rcBr2, rcBr3, rcBr8, rcBr4, rcBr7, rcBr9] using ih

/-! ### Algebraic Convexity of `s²`, `s^{3/2}`, and `s^{5/2}` and 4-Corner Envelope -/

lemma pow_three_halves_tan_le {s rA : ℝ} (hs : 0 ≤ s) (hrA : 0 ≤ rA) :
    (3 / 2 : ℝ) * rA * s - (1 / 2 : ℝ) * rA ^ 3 ≤ s * √s := by
  have hsq : √s ^ 2 = s := Real.sq_sqrt hs
  have hs0 : 0 ≤ √s := Real.sqrt_nonneg s
  have hid : s * √s - ((3 / 2 : ℝ) * rA * s - (1 / 2 : ℝ) * rA ^ 3)
      = (1 / 2 : ℝ) * (2 * √s + rA) * (√s - rA) ^ 2 := by
    linear_combination ((3 / 2 : ℝ) * rA - √s) * hsq
  have hrhs : 0 ≤ (1 / 2 : ℝ) * (2 * √s + rA) * (√s - rA) ^ 2 := by positivity
  linarith only [hid, hrhs]

lemma pow_three_halves_convex {a b α : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hα0 : 0 ≤ α) (hα1 : α ≤ 1) :
    ((1 - α) * a + α * b) * √((1 - α) * a + α * b)
      ≤ (1 - α) * (a * √a) + α * (b * √b) := by
  set u := √a
  set v := √b
  have hu0 : 0 ≤ u := Real.sqrt_nonneg a
  have hv0 : 0 ≤ v := Real.sqrt_nonneg b
  have hu2 : u ^ 2 = a := Real.sq_sqrt ha
  have hv2 : v ^ 2 = b := Real.sq_sqrt hb
  have h1α : 0 ≤ 1 - α := by linarith only [hα1]
  have hs0 : 0 ≤ (1 - α) * a + α * b := by positivity
  have hlhs0 : 0 ≤ ((1 - α) * a + α * b) * √((1 - α) * a + α * b) :=
    mul_nonneg hs0 (Real.sqrt_nonneg _)
  have hrhs0 : 0 ≤ (1 - α) * (a * √a) + α * (b * √b) := by positivity
  have hsq_lhs : (((1 - α) * a + α * b) * √((1 - α) * a + α * b)) ^ 2
      = ((1 - α) * u ^ 2 + α * v ^ 2) ^ 3 := by
    rw [mul_pow, Real.sq_sqrt hs0, ← hu2, ← hv2]; ring
  have hsq_rhs : ((1 - α) * (a * u) + α * (b * v)) ^ 2
      = ((1 - α) * u ^ 3 + α * v ^ 3) ^ 2 := by
    linear_combination -((1 - α) * (a * u + u ^ 3) + 2 * α * b * v) * (1 - α) * u * hu2
      - (2 * (1 - α) * u ^ 3 + α * (b * v + v ^ 3)) * α * v * hv2
  have hid : ((1 - α) * u ^ 3 + α * v ^ 3) ^ 2 - ((1 - α) * u ^ 2 + α * v ^ 2) ^ 3
      = α * (1 - α) * (u - v) ^ 2
        * ((1 - α) * u ^ 3 * (u + 2 * v) + α * v ^ 3 * (2 * u + v)) := by
    ring
  have hdiff : 0 ≤ ((1 - α) * u ^ 3 + α * v ^ 3) ^ 2 - ((1 - α) * u ^ 2 + α * v ^ 2) ^ 3 := by
    rw [hid]; positivity
  change _ ≤ (1 - α) * (a * u) + α * (b * v)
  nlinarith only [hlhs0, hrhs0, hsq_lhs, hsq_rhs, hdiff,
    sq_nonneg (((1 - α) * (a * u) + α * (b * v))
      - ((1 - α) * a + α * b) * √((1 - α) * a + α * b))]

lemma pow_five_halves_convex {a b α : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hα0 : 0 ≤ α) (hα1 : α ≤ 1) :
    ((1 - α) * a + α * b) ^ 2 * √((1 - α) * a + α * b)
      ≤ (1 - α) * (a ^ 2 * √a) + α * (b ^ 2 * √b) := by
  have h32 := pow_three_halves_convex ha hb hα0 hα1
  set u := √a
  set v := √b
  have hu0 : 0 ≤ u := Real.sqrt_nonneg a
  have hv0 : 0 ≤ v := Real.sqrt_nonneg b
  have hu2 : u ^ 2 = a := Real.sq_sqrt ha
  have hv2 : v ^ 2 = b := Real.sq_sqrt hb
  have h1α : 0 ≤ 1 - α := by linarith only [hα1]
  have hs0 : 0 ≤ (1 - α) * a + α * b := by positivity
  have hmul := mul_le_mul_of_nonneg_left h32 hs0
  have hcheb : ((1 - α) * a + α * b) * ((1 - α) * (a * u) + α * (b * v))
      ≤ (1 - α) * (a ^ 2 * u) + α * (b ^ 2 * v) := by
    have ha_eq : a = u ^ 2 := hu2.symm
    have hb_eq : b = v ^ 2 := hv2.symm
    have hid : ((1 - α) * ((u ^ 2) ^ 2 * u) + α * ((v ^ 2) ^ 2 * v))
        - ((1 - α) * u ^ 2 + α * v ^ 2) * ((1 - α) * (u ^ 2 * u) + α * (v ^ 2 * v))
        = α * (1 - α) * (u - v) ^ 2 * (u + v) * (u ^ 2 + u * v + v ^ 2) := by ring
    have hrhs : 0 ≤ α * (1 - α) * (u - v) ^ 2 * (u + v) * (u ^ 2 + u * v + v ^ 2) := by
      positivity
    have hpos : 0 ≤ ((1 - α) * ((u ^ 2) ^ 2 * u) + α * ((v ^ 2) ^ 2 * v))
        - ((1 - α) * u ^ 2 + α * v ^ 2) * ((1 - α) * (u ^ 2 * u) + α * (v ^ 2 * v)) :=
      hid.symm ▸ hrhs
    rw [← ha_eq, ← hb_eq] at hpos
    linarith only [hpos]
  change _ ≤ (1 - α) * (a ^ 2 * u) + α * (b ^ 2 * v)
  calc
    ((1 - α) * a + α * b) ^ 2 * √((1 - α) * a + α * b)
      = ((1 - α) * a + α * b) * (((1 - α) * a + α * b) * √((1 - α) * a + α * b)) := by ring
    _ ≤ ((1 - α) * a + α * b) * ((1 - α) * (a * u) + α * (b * v)) := hmul
    _ ≤ (1 - α) * (a ^ 2 * u) + α * (b ^ 2 * v) := hcheb

/-- Real corner polynomials `(N(x), R(x))` at `(sEp, sigSec, theta)`. -/
def rc3CornerNR (r : RealChaos3Row) (sEp sigSec theta x : ℝ) : ℝ × ℝ :=
  let S : ℝ := (r.scale : ℝ)
  let lam0 : ℝ := (r.lam0 : ℝ) / S
  let lam1 : ℝ := (r.lam1 : ℝ) / S
  let lam2 : ℝ := (r.lam2 : ℝ) / S
  let lam3 : ℝ := (r.lam3 : ℝ) / S
  let m00 : ℝ := (r.m00 : ℝ) / S
  let m01 : ℝ := (r.m01 : ℝ) / S
  let m11 : ℝ := (r.m11 : ℝ) / S
  let mu00 : ℝ := (r.mu00 : ℝ) / S
  let mu01 : ℝ := (r.mu01 : ℝ) / S
  let mu11 : ℝ := (r.mu11 : ℝ) / S
  let gvt : ℝ := (r.gvt : ℝ) / S
  let gve : ℝ := (r.gve : ℝ) / S
  let lamNu2 : ℝ := (r.lamNu2 : ℝ) / S
  let lamE3 : ℝ := (r.lamE3 : ℝ) / S
  let lamE4 : ℝ := (r.lamE4 : ℝ) / S
  let c0 := lam0 + lam1 + 3 * lam2 + 15 * lam3
  let cs := lam2 + 15 * lam3 + gvt / 3
  let cm := 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
  let cu := 6 * m00 + 24 * mu00
  let q := 36 + 54 * x ^ 2
  let p6 := 32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3
  let sMid : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) / 2
  let le3Pos : ℝ := if 0 < r.lamE3 then lamE3 else 0
  let le3Neg : ℝ := if r.lamE3 < 0 then -lamE3 else 0
  let sigTan : ℝ := (3 / 2 : ℝ) * (r.rAnch : ℝ) * sEp - (1 / 2 : ℝ) * (r.rAnch : ℝ) ^ 3
  let ssqSec : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) * sEp - (r.sLo : ℝ) * (r.sHi : ℝ)
  let ssqTan : ℝ := 2 * sMid * sEp - sMid ^ 2
  let s52Sec : ℝ := sEp * sigSec
  let cQ1Pos : ℝ := (1 - theta) * (4320 * lam3 + 8 * le3Neg) * ssqTan
  let cQ1Neg : ℝ := ((1 - theta) * (9 * lamNu2 + 8 * le3Pos)
    + (12 + 48 * theta) * lamE4) * ssqSec
  let N := ((r.bound : ℝ) - c0 - sEp * cs) * q ^ 3
    - sEp * (cm + cu * x ^ 2) * q ^ 2 + (cQ1Pos - cQ1Neg) * q
  let rQ1 := lam3 * sigSec * p6
    + ((lamNu2 * (6 + 9 * theta) + 8 * theta * le3Pos) * sigSec
      - theta * (4320 * lam3 + 8 * le3Neg) * sigTan)
  let R := rQ1 * q + (1 - theta) * 48 * lamE4 * s52Sec
  (N, R)

private lemma corner_shape_props (A B C D E F G : UFrac) (x : ℝ) :
    let qx : List UFrac := ([36, 0, 54] : List Int).map ufOfInt
    let qx2 : List UFrac := ([1296, 0, 3888, 0, 2916] : List Int).map ufOfInt
    let qx3 : List UFrac := ([46656, 0, 209952, 0, 314928, 0, 157464] : List Int).map ufOfInt
    let p6x : List UFrac := ([0, 32400, 9720, 14580] : List Int).map ufOfInt
    let nx := pAddUF (pSubUF (pScaleUF A qx3) (pMulUF [B, ufOfInt 0, C] qx2)) (pScaleUF D qx)
    let rx := pAddUF (pMulUF (pAddUF (pScaleUF E p6x) [F]) qx) [G]
    nx ≠ [] ∧ nx.length ≤ 7 ∧ rx ≠ [] ∧ rx.length ≤ 6
      ∧ evalUF nx x = evalUF1 A * (36 + 54 * x ^ 2) ^ 3
          - (evalUF1 B + evalUF1 C * x ^ 2) * (36 + 54 * x ^ 2) ^ 2
          + evalUF1 D * (36 + 54 * x ^ 2)
      ∧ evalUF rx x
          = (evalUF1 E * (32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3) + evalUF1 F)
            * (36 + 54 * x ^ 2) + evalUF1 G := by
  intros qx qx2 qx3 p6x nx rx
  refine ⟨pAddUF_ne_nil_right _, ?_, pAddUF_ne_nil_right _, ?_, ?_, ?_⟩
  · have l1 : (pScaleUF A qx3).length = 7 := by simp [qx3, pScaleUF_length]
    have l2 := pMulUF_length_le [B, ufOfInt 0, C] qx2 (by simp [qx2])
    have l3 : (pScaleUF D qx).length = 3 := by simp [qx, pScaleUF_length]
    have l4 := pSubUF_length_le (pScaleUF A qx3) (pMulUF [B, ufOfInt 0, C] qx2)
    have l5 := pAddUF_length_le (pSubUF (pScaleUF A qx3) (pMulUF [B, ufOfInt 0, C] qx2))
      (pScaleUF D qx)
    dsimp only [nx, qx, qx2, qx3] at l1 l2 l3 l4 l5 ⊢
    simp only [List.map_cons, List.map_nil, List.length_cons, List.length_nil]
      at l1 l2 l3 l4 l5 ⊢
    omega
  · have lb1 := pAddUF_length_le (pScaleUF E p6x) [F]
    have lb2 := pMulUF_length_le (pAddUF (pScaleUF E p6x) [F]) qx (by simp [qx])
    have lb3 := pAddUF_length_le (pMulUF (pAddUF (pScaleUF E p6x) [F]) qx) [G]
    dsimp only [rx, qx, p6x] at lb1 lb2 lb3 ⊢
    simp only [pScaleUF_length, List.map_cons, List.map_nil,
      List.length_cons, List.length_nil] at lb1 lb2 lb3 ⊢
    omega
  · dsimp only [nx, qx, qx2, qx3]
    simp only [List.map_cons, List.map_nil, evalUF_add, evalUF_sub, evalUF_scale, evalUF_mul,
      evalUF_cons, evalUF_nil, evalUF1_ofInt]
    push_cast; ring
  · dsimp only [rx, qx, p6x]
    simp only [List.map_cons, List.map_nil, evalUF_add, evalUF_scale, evalUF_mul,
      evalUF_cons, evalUF_nil, evalUF1_ofInt]
    push_cast; ring

private lemma rc3CornerNRUF_props {r : RealChaos3Row} (hS_pos : 0 < r.scale)
    (sEp sigSec : UFrac) (theta : Int) (x : ℝ) :
    let (nx, rx) := rc3CornerNRUF r sEp sigSec theta
    nx ≠ [] ∧ nx.length ≤ 7 ∧ rx ≠ [] ∧ rx.length ≤ 6
      ∧ evalUF nx x = (rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x).1
      ∧ evalUF rx x = (rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x).2 := by
  have h3S_pos : 0 < 3 * r.scale := Nat.mul_pos (by decide) hS_pos
  have hSR_ne : (r.scale : ℝ) ≠ 0 := (Nat.cast_pos.mpr hS_pos).ne'
  have hmkS : ∀ n : Int, evalUF1 (ufMk n r.scale) = (n : ℝ) / (r.scale : ℝ) :=
    fun n ↦ evalUF1_mk n hS_pos
  have hmk3S : ∀ n : Int, evalUF1 (ufMk n (3 * r.scale)) = (n : ℝ) / ((3 * r.scale : ℕ) : ℝ) :=
    fun n ↦ evalUF1_mk n h3S_pos
  have hmk2 : ∀ n : Int, evalUF1 (ufMk n 2) = (n : ℝ) / (2 : ℝ) :=
    fun n ↦ by simpa using evalUF1_mk n (by decide : 0 < 2)
  have hmk4 : ∀ n : Int, evalUF1 (ufMk n 4) = (n : ℝ) / (4 : ℝ) :=
    fun n ↦ by simpa using evalUF1_mk n (by decide : 0 < 4)
  let c0I : Int := r.lam0 + r.lam1 + 3 * r.lam2 + 15 * r.lam3
  let cs3I : Int := 3 * r.lam2 + 45 * r.lam3 + r.gvt
  let cmI : Int := 8 * r.m00 + 8 * r.m01 + 2 * r.m11
    + 16 * r.mu00 + 16 * r.mu01 + 4 * r.mu11 + 6 * r.gve
  let cuI : Int := 6 * r.m00 + 24 * r.mu00
  let le3PosI : Int := if 0 < r.lamE3 then r.lamE3 else 0
  let le3NegI : Int := if r.lamE3 < 0 then -r.lamE3 else 0
  let c0 : UFrac := ufMk c0I r.scale
  let cs : UFrac := ufMk cs3I (3 * r.scale)
  let cm : UFrac := ufMk cmI r.scale
  let cu : UFrac := ufMk cuI r.scale
  let sLoU : UFrac := ufOfRat r.sLo
  let sHiU : UFrac := ufOfRat r.sHi
  let sSum : UFrac := ufAdd sLoU sHiU
  let rAnchU : UFrac := ufOfRat r.rAnch
  let rAnch3 : UFrac := ufMul (ufMul rAnchU rAnchU) rAnchU
  let sigTan : UFrac := ufMul (ufMk 1 2)
    (ufSub (ufMul (ufOfInt 3) (ufMul rAnchU sEp)) rAnch3)
  let ssqSec : UFrac := ufSub (ufMul sSum sEp) (ufMul sLoU sHiU)
  let ssqTan : UFrac := ufSub (ufMul sSum sEp)
    (ufMul (ufMk 1 4) (ufMul sSum sSum))
  let cA : UFrac := ufSub (ufSub (ufOfRat r.bound) c0) (ufMul sEp cs)
  let cB : UFrac := ufMul sEp cm
  let cC : UFrac := ufMul sEp cu
  let cD : UFrac := ufSub
    (ufMul (ufMk ((1 - theta) * (4320 * r.lam3 + 8 * le3NegI)) r.scale) ssqTan)
    (ufMul (ufMk ((1 - theta) * (9 * r.lamNu2 + 8 * le3PosI)
      + (12 + 48 * theta) * r.lamE4) r.scale) ssqSec)
  let cE : UFrac := ufMul (ufMk r.lam3 r.scale) sigSec
  let cF : UFrac := ufSub
    (ufMul (ufMk (r.lamNu2 * (6 + 9 * theta) + 8 * theta * le3PosI) r.scale) sigSec)
    (ufMul (ufMk (theta * (4320 * r.lam3 + 8 * le3NegI)) r.scale) sigTan)
  let cG : UFrac := ufMul (ufMk ((1 - theta) * 48 * r.lamE4) r.scale) (ufMul sEp sigSec)
  have hsh := corner_shape_props cA cB cC cD cE cF cG x
  dsimp only at hsh
  change (rc3CornerNRUF r sEp sigSec theta).1 ≠ []
    ∧ (rc3CornerNRUF r sEp sigSec theta).1.length ≤ 7
    ∧ (rc3CornerNRUF r sEp sigSec theta).2 ≠ []
    ∧ (rc3CornerNRUF r sEp sigSec theta).2.length ≤ 6
    ∧ evalUF (rc3CornerNRUF r sEp sigSec theta).1 x
        = (rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x).1
    ∧ evalUF (rc3CornerNRUF r sEp sigSec theta).2 x
        = (rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x).2
  refine ⟨hsh.1, hsh.2.1, hsh.2.2.1, hsh.2.2.2.1, ?_, ?_⟩
  · refine hsh.2.2.2.2.1.trans ?_
    dsimp only [rc3CornerNR, cA, cB, cC, cD, c0, cs, cm, cu, c0I, cs3I, cmI, cuI,
      le3PosI, le3NegI, sLoU, sHiU, sSum, ssqSec, ssqTan]
    simp only [evalUF1_sub, evalUF1_add, evalUF1_mul, evalUF1_ofRat, hmkS, hmk3S, hmk4]
    push_cast
    by_cases hp : 0 < r.lamE3 <;> by_cases hn : r.lamE3 < 0
      <;> simp only [hp, hn, ↓reduceIte] <;> field_simp [hSR_ne] <;> ring
  · refine hsh.2.2.2.2.2.trans ?_
    dsimp only [rc3CornerNR, cE, cF, cG, le3PosI, le3NegI, rAnchU, rAnch3, sigTan]
    simp only [evalUF1_sub, evalUF1_mul, evalUF1_ofRat, evalUF1_ofInt, hmkS, hmk2]
    push_cast
    by_cases hp : 0 < r.lamE3 <;> by_cases hn : r.lamE3 < 0
      <;> simp only [hp, hn, ↓reduceIte] <;> field_simp [hSR_ne] <;> ring

lemma checkRC3Corner_sound {r : RealChaos3Row} (hS_pos : 0 < r.scale) (hcS_pos : 0 < r.cScale)
    (hxLo1 : (r.xLo : ℝ) < 1) {sEp sigSec : UFrac} {theta : Int} {covN covD : ℕ × Cover1}
    (hok : checkRC3Corner r sEp sigSec theta covN covD = true)
    {x : ℝ} (hx0 : (r.xLo : ℝ) ≤ x) (hx1 : x ≤ 1) :
    let (N, R) := rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x
    0 < N - R * √(36 + 54 * x ^ 2) := by
  unfold checkRC3Corner at hok
  have hNR_props := rc3CornerNRUF_props hS_pos sEp sigSec theta x
  rcases hNR_q : rc3CornerNRUF r sEp sigSec theta with ⟨nx, rx⟩
  rw [hNR_q] at hok hNR_props
  dsimp only at hok hNR_props
  set xNum : Int := r.xLo.num
  set xDenNat : ℕ := r.xLo.den
  set xDen : Int := (xDenNat : Int)
  set xLoU : UFrac := ufMk xNum xDenNat
  set hU : UFrac := ufMk (xDen - xNum) xDenNat
  set nxU := pAffineUF nx 6 xLoU hU
  set rxU := pAffineUF rx 5 xLoU hU
  split_ifs at hok with hdiv
  set rxScale : ℕ := r.cScale / xDenNat
  rcases hN_opt : ufPolyToInt r.cScale nxU with _ | nxInt
  · rw [hN_opt] at hok; exact absurd hok Bool.false_ne_true
  rcases hR_opt : ufPolyToInt rxScale rxU with _ | rxInt
  · rw [hN_opt, hR_opt] at hok; exact absurd hok Bool.false_ne_true
  rw [hN_opt, hR_opt] at hok
  set qxUInt := pAffine [36 * xDen * xDen, 0, 54] 2 xNum (xDen - xNum)
  set dxInt := pSub (pMul nxInt nxInt) (pMul (pMul rxInt rxInt) qxUInt)
  simp only [seg01DC, Bool.and_eq_true] at hok
  rcases hNR_props with ⟨_hnx_ne, hnx_len, _hrx_ne, hrx_len, hnx_ev, hrx_ev⟩
  have hxDen_pos : 0 < xDenNat := r.xLo.den_pos
  have hxDenR_pos : (0 : ℝ) < (xDenNat : ℝ) := Nat.cast_pos.mpr hxDen_pos
  have hxLoU_ev : evalUF1 xLoU = (r.xLo : ℝ) := evalUF1_ofRat r.xLo
  have hhU_ev : evalUF1 hU = 1 - (r.xLo : ℝ) := by
    rw [evalUF1_mk _ hxDen_pos, Int.cast_sub, Int.cast_natCast, sub_div,
      div_self hxDenR_pos.ne', ← Rat.cast_def]
  have hhR : 0 < 1 - (r.xLo : ℝ) := by linarith only [hxLo1]
  set u : ℝ := (x - (r.xLo : ℝ)) / (1 - (r.xLo : ℝ))
  have hu0 : 0 ≤ u := div_nonneg (by linarith only [hx0]) hhR.le
  have hu1 : u ≤ 1 := (div_le_one hhR).2 (by linarith only [hx1])
  have hxu : evalUF1 xLoU + evalUF1 hU * u = x := by
    rw [hxLoU_ev, hhU_ev]; dsimp only [u]; field_simp [hhR.ne']; ring
  have bN := segOK_sound Nat.zero_lt_one hok.1 (x := u) (by norm_num; exact hu0)
    (by norm_num; exact hu1)
  have bD := segOK_sound Nat.zero_lt_one hok.2 (x := u) (by norm_num; exact hu0)
    (by norm_num; exact hu1)
  rw [evalInt_of_ufPolyToInt hN_opt, evalUF_pAffineUF hnx_len, hxu] at bN
  have hR_ev : evalInt rxInt u = (rxScale : ℝ) * evalUF rx x := by
    rw [evalInt_of_ufPolyToInt hR_opt, evalUF_pAffineUF hrx_len, hxu]
  have hqx_trim : pTrimOK 2 ([36 * xDen * xDen, 0, 54] : List Int) = true := rfl
  have hlin_eq : (xNum : ℝ) + ((xDen - xNum : Int) : ℝ) * u = (xDenNat : ℝ) * x := by
    have h1 : (xNum : ℝ) / (xDenNat : ℝ) + (((xDen - xNum : Int) : ℝ) / (xDenNat : ℝ)) * u
        = x := by
      rw [← Rat.cast_def, ← evalUF1_mk (xDen - xNum) hxDen_pos, ← hxLoU_ev]
      exact hxu
    have hne := hxDenR_pos.ne'
    field_simp [hne] at h1
    linarith only [h1]
  have hqxU_ev : evalInt qxUInt u = (xDenNat : ℝ) ^ 2 * (36 + 54 * x ^ 2) := by
    dsimp only [qxUInt]
    rw [evalInt_pAffine hqx_trim, hlin_eq]
    simp only [evalInt_cons, evalInt_nil, xDen, Int.cast_mul, Int.cast_ofNat, Int.cast_natCast,
      Int.cast_zero]
    ring
  have hcS_mul : (rxScale : ℝ) * (xDenNat : ℝ) = (r.cScale : ℝ) := by
    simp only [beq_iff_eq] at hdiv
    have hdvd : r.cScale / xDenNat * xDenNat = r.cScale :=
      Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero hdiv)
    exact_mod_cast hdvd
  have hdx_ev : evalInt dxInt u
      = (r.cScale : ℝ) ^ 2 * (evalUF nx x ^ 2 - evalUF rx x ^ 2 * (36 + 54 * x ^ 2)) := by
    dsimp only [dxInt]
    rw [evalInt_sub, evalInt_mul, evalInt_mul, evalInt_mul,
      evalInt_of_ufPolyToInt hN_opt, evalUF_pAffineUF hnx_len, hxu, hR_ev, hqxU_ev]
    linear_combination (evalUF rx x ^ 2 * (36 + 54 * x ^ 2))
      * ((rxScale : ℝ) * (xDenNat : ℝ) + (r.cScale : ℝ)) * hcS_mul.symm
  rw [evalInt_sub, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_one, hdx_ev] at bD
  have hcSR : 0 < (r.cScale : ℝ) := Nat.cast_pos.mpr hcS_pos
  have hcS2R : 0 < (r.cScale : ℝ) ^ 2 := sq_pos_of_pos hcSR
  have hNx_nn : 0 ≤ evalUF nx x := nonneg_of_mul_nonneg_right bN hcSR
  have hDx_pos : 0 < evalUF nx x ^ 2 - evalUF rx x ^ 2 * (36 + 54 * x ^ 2) :=
    pos_of_mul_pos_right
      (by linarith only [bD] :
        0 < (r.cScale : ℝ) ^ 2 * (evalUF nx x ^ 2 - evalUF rx x ^ 2 * (36 + 54 * x ^ 2)))
      hcS2R.le
  rw [hnx_ev] at hNx_nn
  rw [hnx_ev, hrx_ev] at hDx_pos
  set N := (rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x).1
  set R := (rc3CornerNR r (evalUF1 sEp) (evalUF1 sigSec) (theta : ℝ) x).2
  have hq_pos : 0 < 36 + 54 * x ^ 2 := by positivity
  have hsq_q : √(36 + 54 * x ^ 2) ^ 2 = 36 + 54 * x ^ 2 := Real.sq_sqrt hq_pos.le
  have hsq_pos : 0 < √(36 + 54 * x ^ 2) := Real.sqrt_pos.mpr hq_pos
  change 0 < N - R * √(36 + 54 * x ^ 2)
  have hN_pos : 0 < N := by
    have hr2q : 0 ≤ R ^ 2 * (36 + 54 * x ^ 2) := by positivity
    nlinarith only [hDx_pos, hNx_nn, hr2q]
  by_cases hR : R ≤ 0
  · have hrq : R * √(36 + 54 * x ^ 2) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg hR hsq_pos.le
    linarith only [hN_pos, hrq]
  · have hR_pos : 0 < R := lt_of_not_ge hR
    have hdiff_sq : (R * √(36 + 54 * x ^ 2)) ^ 2 < N ^ 2 := by
      rw [mul_pow, hsq_q]; linarith only [hDx_pos]
    nlinarith only [hN_pos, hR_pos, hsq_pos, hdiff_sq, sq_nonneg (N - R * √(36 + 54 * x ^ 2))]

/-! ### Expectation Bound and Main Row Soundness Theorem -/

lemma gE_rcRawBasePoly_le {d : ℕ} (r : RealChaos3Row) {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hS_pos : 0 < r.scale) (hlam3 : 0 < r.lam3) (hlamNu2 : 0 < r.lamNu2) (hlamE4 : 0 < r.lamE4) :
    let S : ℝ := (r.scale : ℝ)
    let lam0 : ℝ := (r.lam0 : ℝ) / S
    let lam1 : ℝ := (r.lam1 : ℝ) / S
    let lam2 : ℝ := (r.lam2 : ℝ) / S
    let lam3 : ℝ := (r.lam3 : ℝ) / S
    let m00 : ℝ := (r.m00 : ℝ) / S
    let m01 : ℝ := (r.m01 : ℝ) / S
    let m11 : ℝ := (r.m11 : ℝ) / S
    let mu00 : ℝ := (r.mu00 : ℝ) / S
    let mu01 : ℝ := (r.mu01 : ℝ) / S
    let mu11 : ℝ := (r.mu11 : ℝ) / S
    let gvt : ℝ := (r.gvt : ℝ) / S
    let gve : ℝ := (r.gve : ℝ) / S
    let lamNu2 : ℝ := (r.lamNu2 : ℝ) / S
    let lamE3 : ℝ := (r.lamE3 : ℝ) / S
    let lamE4 : ℝ := (r.lamE4 : ℝ) / S
    let c0 := lam0 + lam1 + 3 * lam2 + 15 * lam3
    let cs := lam2 + 15 * lam3 + gvt / 3
    let cm := 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
    let cu := 6 * m00 + 24 * mu00
    let s := rcS (gaussE d) F
    let m := rcM F
    let u := rcU F
    let t3 := rcT3 F
    gaussE d (rcRawBasePoly r F)
      ≤ c0 + cs * s + cm * m + cu * u
        + lam3 * (-4320 * t3 + 32400 * m * √u + 9720 * u * √m + 14580 * u * √u)
        + lamNu2 * (9 * t3 + 6 * m * √m)
        + lamE3 * (8 * t3)
        + lamE4 * (12 * m ^ 2 + 48 * √m * t3) := by
  intros S lam0 lam1 lam2 lam3 m00 m01 m11 mu00 mu01 mu11 gvt gve lamNu2 lamE3 lamE4
    c0 cs cm cu s m u t3
  have hE := gaussE_isGaussianExpectation d
  have hSR : 0 < S := Nat.cast_pos.mpr hS_pos
  have hlam3R : 0 ≤ lam3 := div_nonneg (by exact_mod_cast hlam3.le) hSR.le
  have hlamNu2R : 0 ≤ lamNu2 := div_nonneg (by exact_mod_cast hlamNu2.le) hSR.le
  have hlamE4R : 0 ≤ lamE4 := div_nonneg (by exact_mod_cast hlamE4.le) hSR.le
  have hF2_sq : gaussE d (F ^ 2) = 1 := by rw [sq]; exact hF2
  have hF4 : gaussE d (F ^ 4) = 3 + s := by
    have hs : s = gaussE d (F ^ 4) - 3 * gaussE d (F ^ 2) ^ 2 := rfl
    rw [hF2_sq] at hs; linarith only [hs]
  have hw6 := mul_le_mul_of_nonneg_left (hF.real_wick6_le hE hF2) hlam3R
  have hnu2 := mul_le_mul_of_nonneg_left (hF.gE_rcNuPoly_sq_le hE) hlamNu2R
  have he4 := mul_le_mul_of_nonneg_left (hF.gE_rcEta_sub_one_pow_four_le hE hF2) hlamE4R
  have hexp : gaussE d (rcRawBasePoly r F)
      = c0 + cs * s + cm * m + cu * u
        + lam3 * (gaussE d (F ^ 6) - 15 - 15 * s)
        + lamNu2 * gaussE d (rcNuPoly F ^ 2)
        + lamE3 * (8 * t3)
        + lamE4 * gaussE d ((rcEta F - C 1) ^ 4) := by
    unfold rcRawBasePoly
    simp only [map_add, C_mul_apply, gE_C hE, hF2_sq, hF4,
      hF.gE_rcTau_sub_one_sq hE hF2, hF.gE_rcTau_rcEta_sub_one hE hF2,
      hF.gE_rcEta_sub_one_sq hE hF2, hF.gE_rcWT hE hF2, hF.gE_rcWTE hE hF2, hF.gE_rcWE hE,
      hF.gE_sq_mul_rcTau_sub_one hE hF2, hF.gE_sq_mul_rcEta_sub_one hE hF2,
      hF.gE_rcEta_sub_one_cube hE hF2]
    dsimp only [S, lam0, lam1, lam2, lam3, m00, m01, m11, mu00, mu01, mu11, gvt, gve,
      lamNu2, lamE3, lamE4, c0, cs, cm, cu, s, m, u, t3]
    ring
  rw [hexp]
  linarith only [hw6, hnu2, he4]

/-- Pure 4-variable bilinear identity connecting the 4 corners `rc3CornerNR` to the secant/tangent
majorant at `s = (1 - α) r.sLo + α r.sHi`. -/
private lemma rc3_bilin_id (r : RealChaos3Row) (α θ x : ℝ) :
    let S : ℝ := (r.scale : ℝ)
    let lam3R : ℝ := (r.lam3 : ℝ) / S
    let lamNu2R : ℝ := (r.lamNu2 : ℝ) / S
    let lamE4R : ℝ := (r.lamE4 : ℝ) / S
    let le3Pos : ℝ := if 0 < r.lamE3 then (r.lamE3 : ℝ) / S else 0
    let le3Neg : ℝ := if r.lamE3 < 0 then -((r.lamE3 : ℝ) / S) else 0
    let q : ℝ := 36 + 54 * x ^ 2
    let p6 : ℝ := 32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3
    let s : ℝ := (1 - α) * (r.sLo : ℝ) + α * (r.sHi : ℝ)
    let sMid : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) / 2
    let ssqSecS : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) * s - (r.sLo : ℝ) * (r.sHi : ℝ)
    let ssqTanS : ℝ := 2 * sMid * s - sMid ^ 2
    let sigTanS : ℝ := (3 / 2 : ℝ) * (r.rAnch : ℝ) * s - (1 / 2 : ℝ) * (r.rAnch : ℝ) ^ 3
    let sigSecα : ℝ := (1 - α) * (r.sigLo : ℝ) + α * (r.sigHi : ℝ)
    let s52Secα : ℝ := (1 - α) * ((r.sLo : ℝ) * (r.sigLo : ℝ))
      + α * ((r.sHi : ℝ) * (r.sigHi : ℝ))
    let c1p := (1 - θ) * (9 * lamNu2R + 8 * le3Pos) + (12 + 48 * θ) * lamE4R
    let c1n := (1 - θ) * (4320 * lam3R + 8 * le3Neg)
    let c2p := lam3R * p6 + lamNu2R * (6 + 9 * θ) + 8 * θ * le3Pos
    let c2n := θ * (4320 * lam3R + 8 * le3Neg)
    let c3p := (1 - θ) * 48 * lamE4R
    let linBase := ((r.lam0 : ℝ) / S + (r.lam1 : ℝ) / S + 3 * ((r.lam2 : ℝ) / S) + 15 * lam3R)
      + ((r.lam2 : ℝ) / S + 15 * lam3R + ((r.gvt : ℝ) / S) / 3) * s
      + (8 * ((r.m00 : ℝ) / S) + 8 * ((r.m01 : ℝ) / S) + 2 * ((r.m11 : ℝ) / S)
        + 16 * ((r.mu00 : ℝ) / S) + 16 * ((r.mu01 : ℝ) / S) + 4 * ((r.mu11 : ℝ) / S)
        + 6 * ((r.gve : ℝ) / S)) * (s / q)
      + (6 * ((r.m00 : ℝ) / S) + 24 * ((r.mu00 : ℝ) / S)) * ((s / q) * x ^ 2)
    let p00 := rc3CornerNR r (r.sLo : ℝ) (r.sigLo : ℝ) 0 x
    let p01 := rc3CornerNR r (r.sLo : ℝ) (r.sigLo : ℝ) 1 x
    let p10 := rc3CornerNR r (r.sHi : ℝ) (r.sigHi : ℝ) 0 x
    let p11 := rc3CornerNR r (r.sHi : ℝ) (r.sigHi : ℝ) 1 x
    ((1 - α) * (1 - θ)) * (p00.1 - p00.2 * √q)
        + ((1 - α) * θ) * (p01.1 - p01.2 * √q)
        + (α * (1 - θ)) * (p10.1 - p10.2 * √q)
        + (α * θ) * (p11.1 - p11.2 * √q)
      = q ^ 3 * ((r.bound : ℝ) - linBase)
        - ((c1p * ssqSecS - c1n * ssqTanS) * q
          + (c2p * sigSecα - c2n * sigTanS) * (q * √q)
          + (c3p * s52Secα) * √q) := by
  have hq : (36 + 54 * x ^ 2 : ℝ) ≠ 0 := by positivity
  dsimp only [rc3CornerNR]
  field_simp [hq]
  ring

private lemma integral_sum8 {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {f₀ f₁ f₂ f₃ f₄ f₅ f₆ f₇ : α → ℝ}
    (h₀ : Integrable f₀ μ) (h₁ : Integrable f₁ μ)
    (h₂ : Integrable f₂ μ) (h₃ : Integrable f₃ μ)
    (h₄ : Integrable f₄ μ) (h₅ : Integrable f₅ μ)
    (h₆ : Integrable f₆ μ) (h₇ : Integrable f₇ μ) :
    (∫ x, (f₀ x + f₁ x + f₂ x + f₃ x + f₄ x + f₅ x + f₆ x + f₇ x) ∂μ)
      = (∫ x, f₀ x ∂μ) + (∫ x, f₁ x ∂μ) + (∫ x, f₂ x ∂μ)
        + (∫ x, f₃ x ∂μ) + (∫ x, f₄ x ∂μ) + (∫ x, f₅ x ∂μ)
        + (∫ x, f₆ x ∂μ) + (∫ x, f₇ x ∂μ) := by
  have h01 : Integrable (fun x ↦ f₀ x + f₁ x) μ := h₀.add h₁
  have h02 : Integrable (fun x ↦ f₀ x + f₁ x + f₂ x) μ := h01.add h₂
  have h03 : Integrable (fun x ↦ f₀ x + f₁ x + f₂ x + f₃ x) μ := h02.add h₃
  have h04 : Integrable (fun x ↦ f₀ x + f₁ x + f₂ x + f₃ x + f₄ x) μ := h03.add h₄
  have h05 : Integrable (fun x ↦ f₀ x + f₁ x + f₂ x + f₃ x + f₄ x + f₅ x) μ :=
    h04.add h₅
  have h06 : Integrable (fun x ↦ f₀ x + f₁ x + f₂ x + f₃ x + f₄ x + f₅ x + f₆ x) μ :=
    h05.add h₆
  rw [integral_add h06 h₇, integral_add h05 h₆, integral_add h04 h₅, integral_add h03 h₄,
    integral_add h02 h₃, integral_add h01 h₂, integral_add h₀ h₁]

/-- **Main Analytic Soundness Theorem for `checkRealChaos3Row`:**
If `checkRealChaos3Row r claimBound = true`, then every nonzero `Chaos3 F` with unit variance
`gaussE d (F * F) = 1` and `rcS (gaussE d) F ∈ [r.sLo, r.sHi]` satisfies
`∫ x, |eval x F| ∂(stdGaussian d) < (claimBound : ℝ)`. -/
theorem realChaos3Row_sound {d : ℕ} {r : RealChaos3Row} {claimBound : ℚ}
    (hok : checkRealChaos3Row r claimBound = true)
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) (hne : F ≠ 0)
    (hsLo : (r.sLo : ℝ) ≤ rcS (gaussE d) F) (hsHi : rcS (gaussE d) F ≤ (r.sHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (claimBound : ℝ) := by
  unfold checkRealChaos3Row at hok
  dsimp only at hok
  rcases hcovs : r.cornerCovs with _ | ⟨⟨cN0, cD0⟩, _ | ⟨⟨cN1, cD1⟩,
    _ | ⟨⟨cN2, cD2⟩, _ | ⟨⟨cN3, cD3⟩, _ | ⟨_, _⟩⟩⟩⟩⟩
  · simp only [hcovs, Bool.and_false] at hok; exact absurd hok Bool.false_ne_true
  · simp only [hcovs, Bool.and_false] at hok; exact absurd hok Bool.false_ne_true
  · simp only [hcovs, Bool.and_false] at hok; exact absurd hok Bool.false_ne_true
  · simp only [hcovs, Bool.and_false] at hok; exact absurd hok Bool.false_ne_true
  swap
  · simp only [hcovs, Bool.and_false] at hok; exact absurd hok Bool.false_ne_true
  simp only [hcovs, Bool.and_eq_true, and_assoc, ufLe_iff, ufLt_iff, evalUF1_ofInt,
    evalUF1_ofRat, evalUF1_mul, Int.cast_zero, Int.cast_one, Int.cast_ofNat,
    decide_eq_true_eq, beq_iff_eq] at hok
  rcases hok with ⟨hsLo0, hsLt, _hsHi90, hbd, hS_pos, hM_pos, hcS_pos, hsqrtM_pos, hsmHi,
    hsigLo0, hsigLo2, hsigHi0, hsigHi2, hrA0, _hrALo, _hrAHi, hxLo0, hxLo1, hxLoOr,
    hlam3, hlamNu2, hlamE4, hdelta, hetaHigh, hm00, _hm11Eff, _hmDet,
    hmu00, _hmu11, hmuDet, hxt0, hxt2, hxe0, hxe2, hxte,
    hk0, hkps4, hkps7, hkps9, _hneCells, hch, hc00, hc01, hc10, hc11⟩
  have hE := gaussE_isGaussianExpectation d
  -- Step 1: Bound `√(rcM F) ≤ smUb`
  set smUb : ℝ := (r.sqrtM : ℝ) / (r.mScale : ℝ)
  have hSR : (r.scale : ℝ) ≠ 0 := (Nat.cast_pos.mpr hS_pos).ne'
  have hMR_pos : 0 < (r.mScale : ℝ) := Nat.cast_pos.mpr hM_pos
  have hsmPos : 0 < smUb := div_pos (by exact_mod_cast hsqrtM_pos) hMR_pos
  have hsm : √(rcM F) ≤ smUb := by
    have hs_eq := hF.rcS_eq hE
    have hu_nn := rcU_nonneg (F := F)
    have hsmHiR : (r.sHi : ℝ) ≤ 36 * smUb * smUb := by
      rw [evalUF1_mk _ hM_pos] at hsmHi
      dsimp only [smUb]; linarith only [hsmHi]
    have hm_le : rcM F ≤ smUb ^ 2 := by nlinarith only [hsHi, hs_eq, hu_nn, hsmHiR]
    calc
      √(rcM F) ≤ √(smUb ^ 2) := Real.sqrt_le_sqrt hm_le
      _ = smUb := Real.sqrt_sq hsmPos.le
  -- Step 2: Integrate pointwise spline inequality under `stdGaussian d`
  let pr0 : RC3Prims := ⟨0, 0, 0, 0, r.h4Init, r.h7Init, r.h9Init⟩
  obtain ⟨hinc, he2, he3, he8, he4, he7, he9⟩ := checkRC3Chain_props r.knot0 pr0 r.cells hch
  rcases hsp1 : buildG1Spline (r.scale : ℝ) r.knot0 0 r.cells with ⟨cs1, tl1⟩
  have hc1_1 := buildG1Spline_c1 hSR r.knot0 0 r.cells hinc
  rw [hsp1] at hc1_1
  simp only [hk0, Nat.cast_zero, zero_div, Int.cast_zero] at hc1_1
  let cs2 := buildQuadSpline (r.scale : ℝ) RC3Knot.phi2 r.knot0 0 r.cells
  let cs3 := buildQuadSpline (r.scale : ℝ) RC3Knot.phi3 r.knot0 0 r.cells
  let cs8 := buildQuadSpline (r.scale : ℝ) RC3Knot.phi8 r.knot0 0 r.cells
  let cs4 := buildQuadSpline (r.scale : ℝ) RC3Knot.psi4 r.knot0 r.h4Init r.cells
  let cs7 := buildQuadSpline (r.scale : ℝ) RC3Knot.psi7 r.knot0 r.h7Init r.cells
  let cs9 := buildQuadSpline (r.scale : ℝ) RC3Knot.psi9 r.knot0 r.h9Init r.cells
  have hc1_2 := buildQuadSpline_c1 hSR RC3Knot.phi2 r.knot0 0 r.cells hinc he2
  have hc1_3 := buildQuadSpline_c1 hSR RC3Knot.phi3 r.knot0 0 r.cells hinc he3
  have hc1_8 := buildQuadSpline_c1 hSR RC3Knot.phi8 r.knot0 0 r.cells hinc he8
  have hc1_4 := buildQuadSpline_c1 hSR RC3Knot.psi4 r.knot0 r.h4Init r.cells hinc he4
  have hc1_7 := buildQuadSpline_c1 hSR RC3Knot.psi7 r.knot0 r.h7Init r.cells hinc he7
  have hc1_9 := buildQuadSpline_c1 hSR RC3Knot.psi9 r.knot0 r.h9Init r.cells hinc he9
  simp only [hk0, Nat.cast_zero, zero_div, Int.cast_zero, hkps4, hkps7, hkps9]
    at hc1_2 hc1_3 hc1_8 hc1_4 hc1_7 hc1_9
  obtain ⟨hi1, hz1⟩ := hF.integrable_and_integral_rcBr1
    (OddRadialSpline.of_splineC1 hc1_1.1 hc1_1.2.1)
  obtain ⟨hi2, hz2⟩ := hF.integrable_and_integral_rcBr2
    (OddRadialSpline.of_splineC1 hc1_2.1 hc1_2.2.1)
  obtain ⟨hi3, hz3⟩ := hF.integrable_and_integral_rcBr3
    (OddRadialSpline.of_splineC1 hc1_3.1 hc1_3.2.1)
  obtain ⟨hi8, hz8⟩ := hF.integrable_and_integral_rcBr8
    (OddRadialSpline.of_splineC1 hc1_8.1 hc1_8.2.1)
  obtain ⟨hi4, hz4⟩ := hF.integrable_and_integral_rcBr4
    (EvenRadialSpline.of_splineC1 hc1_4.1 hc1_4.2.2)
  obtain ⟨hi7, hz7⟩ := hF.integrable_and_integral_rcBr7 hF2
    (EvenRadialSpline.of_splineC1 hc1_7.1 hc1_7.2.2)
  obtain ⟨hi9, hz9⟩ := hF.integrable_and_integral_rcBr9 hF2
    (EvenRadialSpline.of_splineC1 hc1_9.1 hc1_9.2.2)
  have hpt : ∀ x : Fin d → ℝ, |eval x F| ≤ eval x (rcRawBasePoly r F)
      + rcBr1 F (evalSpline cs1 tl1) (derivSpline cs1 tl1) x
      + rcBr2 F (evalSpline cs2 (0, 0)) (derivSpline cs2 (0, 0)) x
      + rcBr3 F (evalSpline cs3 (0, 0)) (derivSpline cs3 (0, 0)) x
      + rcBr8 F (evalSpline cs8 (0, 0)) (derivSpline cs8 (0, 0)) x
      + rcBr4 F (evalSpline cs4 (0, 0)) (derivSpline cs4 (0, 0)) x
      + rcBr7 F (evalSpline cs7 (0, 0)) (derivSpline cs7 (0, 0)) x
      + rcBr9 F (evalSpline cs9 (0, 0)) (derivSpline cs9 (0, 0)) x := fun x ↦ by
    have hp := checkRC3Chain_pointwise hF hS_pos hM_pos hsmPos hsm hlamNu2 hlamE4 hdelta hetaHigh
      hm00 hmu00 hmuDet hxt0 hxt2 hxe0 hxe2 hxte r.knot0 pr0 r.cells hch x
      (by simp [hk0, abs_nonneg])
    simpa only [pr0, hsp1] using hp
  have hint_abs : Integrable (fun x ↦ |eval x F|) (stdGaussian d) := (integrable_eval F).norm
  have hint_base : Integrable (fun x ↦ eval x (rcRawBasePoly r F)) (stdGaussian d) :=
    integrable_eval (rcRawBasePoly r F)
  have hint_rhs : Integrable (fun x ↦ eval x (rcRawBasePoly r F)
      + rcBr1 F (evalSpline cs1 tl1) (derivSpline cs1 tl1) x
      + rcBr2 F (evalSpline cs2 (0, 0)) (derivSpline cs2 (0, 0)) x
      + rcBr3 F (evalSpline cs3 (0, 0)) (derivSpline cs3 (0, 0)) x
      + rcBr8 F (evalSpline cs8 (0, 0)) (derivSpline cs8 (0, 0)) x
      + rcBr4 F (evalSpline cs4 (0, 0)) (derivSpline cs4 (0, 0)) x
      + rcBr7 F (evalSpline cs7 (0, 0)) (derivSpline cs7 (0, 0)) x
      + rcBr9 F (evalSpline cs9 (0, 0)) (derivSpline cs9 (0, 0)) x) (stdGaussian d) :=
    (((((((hint_base.add hi1).add hi2).add hi3).add hi8).add hi4).add hi7).add hi9)
  have hint_le : ∫ x, |eval x F| ∂(stdGaussian d)
      ≤ ∫ x, (eval x (rcRawBasePoly r F)
          + rcBr1 F (evalSpline cs1 tl1) (derivSpline cs1 tl1) x
          + rcBr2 F (evalSpline cs2 (0, 0)) (derivSpline cs2 (0, 0)) x
          + rcBr3 F (evalSpline cs3 (0, 0)) (derivSpline cs3 (0, 0)) x
          + rcBr8 F (evalSpline cs8 (0, 0)) (derivSpline cs8 (0, 0)) x
          + rcBr4 F (evalSpline cs4 (0, 0)) (derivSpline cs4 (0, 0)) x
          + rcBr7 F (evalSpline cs7 (0, 0)) (derivSpline cs7 (0, 0)) x
          + rcBr9 F (evalSpline cs9 (0, 0)) (derivSpline cs9 (0, 0)) x) ∂(stdGaussian d) :=
    integral_mono hint_abs hint_rhs hpt
  have hint_eq : ∫ x, (eval x (rcRawBasePoly r F)
      + rcBr1 F (evalSpline cs1 tl1) (derivSpline cs1 tl1) x
      + rcBr2 F (evalSpline cs2 (0, 0)) (derivSpline cs2 (0, 0)) x
      + rcBr3 F (evalSpline cs3 (0, 0)) (derivSpline cs3 (0, 0)) x
      + rcBr8 F (evalSpline cs8 (0, 0)) (derivSpline cs8 (0, 0)) x
      + rcBr4 F (evalSpline cs4 (0, 0)) (derivSpline cs4 (0, 0)) x
      + rcBr7 F (evalSpline cs7 (0, 0)) (derivSpline cs7 (0, 0)) x
      + rcBr9 F (evalSpline cs9 (0, 0)) (derivSpline cs9 (0, 0)) x) ∂(stdGaussian d)
      = gaussE d (rcRawBasePoly r F) := by
    rw [integral_sum8 hint_base hi1 hi2 hi3 hi8 hi4 hi7 hi9,
      hz1, hz2, hz3, hz8, hz4, hz7, hz9]
    simp only [add_zero]; rfl
  rw [hint_eq] at hint_le
  -- Step 3: Parameterize `(x, θ, α)` for `F ≠ 0`
  set s := rcS (gaussE d) F
  set m := rcM F
  set u := rcU F
  set t3 := rcT3 F
  have hs_pos : 0 < s := hF.rcS_pos_of_ne_zero hE hne
  have hs_eq : s = 36 * m + 54 * u := hF.rcS_eq hE
  have hu_le_m : u ≤ m := rcU_le_rcM (F := F)
  have hu_nn : 0 ≤ u := rcU_nonneg (F := F)
  have hm_pos : 0 < m := by linarith only [hs_pos, hs_eq, hu_le_m]
  have hm_le_1 : m ≤ 1 := hF.rcM_le_one hE hF2
  have hsm_pos : 0 < √m := Real.sqrt_pos.mpr hm_pos
  obtain ⟨x, hx_def⟩ : ∃ x : ℝ, x = √u / √m := ⟨_, rfl⟩
  have hx_nn : 0 ≤ x := hx_def ▸ div_nonneg (Real.sqrt_nonneg u) hsm_pos.le
  have hx_le_1 : x ≤ 1 := hx_def ▸ (div_le_one hsm_pos).2 (Real.sqrt_le_sqrt hu_le_m)
  have hx2 : x ^ 2 = u / m := by
    simp only [hx_def, div_pow, Real.sq_sqrt hu_nn, Real.sq_sqrt hm_pos.le]
  have hu_eq : u = m * x ^ 2 := by rw [hx2]; field_simp [hm_pos.ne']
  have hsu_eq : √u = √m * x := by simp only [hx_def]; field_simp [hsm_pos.ne']
  set q : ℝ := 36 + 54 * x ^ 2
  have hq_def : q = 36 + 54 * x ^ 2 := rfl
  have hq_pos : 0 < q := by positivity
  have hsq_pos : 0 < √q := Real.sqrt_pos.mpr hq_pos
  have hs_mq : s = m * q := by simp only [hs_eq, q, hu_eq]; ring
  have hm_eq : m = s / q := by rw [hs_mq]; field_simp [hq_pos.ne']
  have hsm_eq : √m = √s / √q := by
    rw [hm_eq, Real.sqrt_div hs_pos.le]
  have hx_ge_xLo : (r.xLo : ℝ) ≤ x := by
    simp only [Bool.or_eq_true, decide_eq_true_eq, ufLe_iff, evalUF1_add,
      evalUF1_mul, evalUF1_ofInt, evalUF1_ofRat, Int.cast_ofNat] at hxLoOr
    rcases hxLoOr with hx0_eq | hx_slab
    · rw [Rat.num_eq_zero.mp hx0_eq]; simpa using hx_nn
    · have hq_lo : 36 + 54 * (r.xLo : ℝ) ^ 2 ≤ (r.sLo : ℝ) := by
        nlinarith only [hx_slab]
      have hs_le_q : s ≤ q := by nlinarith only [hs_mq, hm_le_1, hq_pos]
      have hx2_ge : (r.xLo : ℝ) ^ 2 ≤ x ^ 2 := by linarith only [hq_lo, hsLo, hs_le_q, hq_def]
      nlinarith only [hx2_ge, hx_nn, hxLo0, sq_nonneg (x - (r.xLo : ℝ))]
  have hθ_ex : ∃ θ : ℝ, 0 ≤ θ ∧ θ ≤ 1 ∧ t3 = (1 - θ) * m ^ 2 + θ * m * √m := by
    have ht_lo : m ^ 2 ≤ t3 := hF.rcT3_lower hE hF2
    have ht_hi : t3 ≤ m * √m := rcT3_upper (F := F)
    by_cases hm1 : m = 1
    · refine ⟨0, le_rfl, zero_le_one, ?_⟩
      have h1 : t3 = 1 := by
        rw [hm1] at ht_lo
        rw [hm1, Real.sqrt_one] at ht_hi
        linarith only [ht_lo, ht_hi]
      rw [hm1, h1]; ring
    · have hm_lt_1 : m < 1 := lt_of_le_of_ne hm_le_1 hm1
      have hm_lt_sm : m < √m := by
        have hsq : m ^ 2 < √m ^ 2 := by
          rw [Real.sq_sqrt hm_pos.le]; nlinarith only [hm_pos, hm_lt_1]
        nlinarith only [hsq, hm_pos, hsm_pos]
      have hden : 0 < m * √m - m ^ 2 := by nlinarith only [hm_pos, hm_lt_sm]
      refine ⟨(t3 - m ^ 2) / (m * √m - m ^ 2), div_nonneg (by linarith only [ht_lo]) hden.le,
        (div_le_one hden).2 (by linarith only [ht_hi]), ?_⟩
      field_simp [hden.ne']; ring
  obtain ⟨θ, hθ0, hθ1, ht3_eq⟩ := hθ_ex
  -- Step 4: Convexity / secant / tangent bounds in `s = (1 - α) sLo + α sHi`
  have hs_span : 0 < (r.sHi : ℝ) - (r.sLo : ℝ) := by linarith only [hsLt]
  set α : ℝ := (s - (r.sLo : ℝ)) / ((r.sHi : ℝ) - (r.sLo : ℝ))
  have hα0 : 0 ≤ α := div_nonneg (by linarith only [hsLo]) hs_span.le
  have hα1 : α ≤ 1 := (div_le_one hs_span).2 (by linarith only [hsHi])
  have h1α : 0 ≤ 1 - α := by linarith only [hα1]
  have hs_conv : s = (1 - α) * (r.sLo : ℝ) + α * (r.sHi : ℝ) := by
    simp only [α]; field_simp [hs_span.ne']; ring
  have hsLoR0 : 0 ≤ (r.sLo : ℝ) := hsLo0
  have hsHiR0 : 0 ≤ (r.sHi : ℝ) := by linarith only [hsLoR0, hs_span]
  have hsigLoR0 : 0 ≤ (r.sigLo : ℝ) := hsigLo0
  have hsigHiR0 : 0 ≤ (r.sigHi : ℝ) := hsigHi0
  have hrAR0 : 0 ≤ (r.rAnch : ℝ) := hrA0
  have hsLo32 : (r.sLo : ℝ) * √(r.sLo : ℝ) ≤ (r.sigLo : ℝ) := by
    have hsq : ((r.sLo : ℝ) * √(r.sLo : ℝ)) ^ 2 ≤ (r.sigLo : ℝ) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hsLoR0]; nlinarith only [hsigLo2]
    nlinarith only [hsq, hsigLoR0, mul_nonneg hsLoR0 (Real.sqrt_nonneg (r.sLo : ℝ))]
  have hsHi32 : (r.sHi : ℝ) * √(r.sHi : ℝ) ≤ (r.sigHi : ℝ) := by
    have hsq : ((r.sHi : ℝ) * √(r.sHi : ℝ)) ^ 2 ≤ (r.sigHi : ℝ) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hsHiR0]; nlinarith only [hsigHi2]
    nlinarith only [hsq, hsigHiR0, mul_nonneg hsHiR0 (Real.sqrt_nonneg (r.sHi : ℝ))]
  set sigSecα : ℝ := (1 - α) * (r.sigLo : ℝ) + α * (r.sigHi : ℝ)
  set s52Secα : ℝ := (1 - α) * ((r.sLo : ℝ) * (r.sigLo : ℝ))
    + α * ((r.sHi : ℝ) * (r.sigHi : ℝ))
  set sigTanS : ℝ := (3 / 2 : ℝ) * (r.rAnch : ℝ) * s - (1 / 2 : ℝ) * (r.rAnch : ℝ) ^ 3
  set sMid : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) / 2
  set ssqSecS : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) * s - (r.sLo : ℝ) * (r.sHi : ℝ)
  set ssqTanS : ℝ := 2 * sMid * s - sMid ^ 2
  have hs2_le : s ^ 2 ≤ ssqSecS := by
    have h1 : ssqSecS - s ^ 2 = (s - (r.sLo : ℝ)) * ((r.sHi : ℝ) - s) := by
      simp only [ssqSecS]; ring
    nlinarith only [h1, mul_nonneg (sub_nonneg.2 hsLo) (sub_nonneg.2 hsHi)]
  have hs2_ge : ssqTanS ≤ s ^ 2 := by
    have h1 : s ^ 2 - ssqTanS = (s - sMid) ^ 2 := by simp only [ssqTanS]; ring
    nlinarith only [h1, sq_nonneg (s - sMid)]
  have hs32_ge : sigTanS ≤ s * √s := pow_three_halves_tan_le hs_pos.le hrAR0
  have hs32_le : s * √s ≤ sigSecα := by
    have hc := pow_three_halves_convex hsLoR0 hsHiR0 hα0 hα1
    rw [← hs_conv] at hc
    have hlo := mul_le_mul_of_nonneg_left hsLo32 h1α
    have hhi := mul_le_mul_of_nonneg_left hsHi32 hα0
    have hdef : sigSecα = (1 - α) * (r.sigLo : ℝ) + α * (r.sigHi : ℝ) := rfl
    linarith only [hc, hlo, hhi, hdef]
  have hs52_le : s ^ 2 * √s ≤ s52Secα := by
    have hc := pow_five_halves_convex hsLoR0 hsHiR0 hα0 hα1
    rw [← hs_conv] at hc
    have hlo : (r.sLo : ℝ) ^ 2 * √(r.sLo : ℝ) ≤ (r.sLo : ℝ) * (r.sigLo : ℝ) := by
      rw [show (r.sLo : ℝ) ^ 2 * √(r.sLo : ℝ)
        = (r.sLo : ℝ) * ((r.sLo : ℝ) * √(r.sLo : ℝ)) by ring]
      exact mul_le_mul_of_nonneg_left hsLo32 hsLoR0
    have hhi : (r.sHi : ℝ) ^ 2 * √(r.sHi : ℝ) ≤ (r.sHi : ℝ) * (r.sigHi : ℝ) := by
      rw [show (r.sHi : ℝ) ^ 2 * √(r.sHi : ℝ)
        = (r.sHi : ℝ) * ((r.sHi : ℝ) * √(r.sHi : ℝ)) by ring]
      exact mul_le_mul_of_nonneg_left hsHi32 hsHiR0
    have hlo' := mul_le_mul_of_nonneg_left hlo h1α
    have hhi' := mul_le_mul_of_nonneg_left hhi hα0
    have hdef : s52Secα = (1 - α) * ((r.sLo : ℝ) * (r.sigLo : ℝ))
        + α * ((r.sHi : ℝ) * (r.sigHi : ℝ)) := rfl
    linarith only [hc, hlo', hhi', hdef]
  -- Step 5: Bilinear 4-corner lower bound on `q³ * (r.bound - gaussE d (rcRawBasePoly r F))`
  have hexp_le := gE_rcRawBasePoly_le r hF hF2 hS_pos hlam3 hlamNu2 hlamE4
  set S : ℝ := (r.scale : ℝ)
  have hSR_pos : 0 < S := Nat.cast_pos.mpr hS_pos
  set lam3R : ℝ := (r.lam3 : ℝ) / S
  set lamNu2R : ℝ := (r.lamNu2 : ℝ) / S
  set lamE3R : ℝ := (r.lamE3 : ℝ) / S
  set lamE4R : ℝ := (r.lamE4 : ℝ) / S
  set le3Pos : ℝ := if 0 < r.lamE3 then lamE3R else 0
  set le3Neg : ℝ := if r.lamE3 < 0 then -lamE3R else 0
  have hle3_decomp : lamE3R = le3Pos - le3Neg ∧ 0 ≤ le3Pos ∧ 0 ≤ le3Neg := by
    dsimp only [le3Pos, le3Neg, lamE3R]
    rcases lt_trichotomy 0 r.lamE3 with hp | h0 | hn
    · have hpR : 0 ≤ (r.lamE3 : ℝ) / S := div_nonneg (by exact_mod_cast hp.le) hSR_pos.le
      have hn' : ¬ r.lamE3 < 0 := by omega
      simp [hp, hn', hpR]
    · simp [← h0]
    · have hnR : 0 ≤ -((r.lamE3 : ℝ) / S) :=
        neg_nonneg.mpr (div_nonpos_of_nonpos_of_nonneg (by exact_mod_cast hn.le) hSR_pos.le)
      have hp' : ¬ 0 < r.lamE3 := by omega
      simp [hp', hn, hnR]
  have hlam3R_nn : 0 ≤ lam3R := div_nonneg (by exact_mod_cast hlam3.le) hSR_pos.le
  have hlamNu2R_nn : 0 ≤ lamNu2R := div_nonneg (by exact_mod_cast hlamNu2.le) hSR_pos.le
  have hlamE4R_nn : 0 ≤ lamE4R := div_nonneg (by exact_mod_cast hlamE4.le) hSR_pos.le
  have h1θ : 0 ≤ 1 - θ := by linarith only [hθ1]
  -- Apply `s²`, `s^{3/2}`, `s^{5/2}` envelopes to the nonlinear terms:
  set p6 : ℝ := 32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3
  have hp6_nn : 0 ≤ p6 := by positivity
  set c1p := (1 - θ) * (9 * lamNu2R + 8 * le3Pos) + (12 + 48 * θ) * lamE4R
  set c1n := (1 - θ) * (4320 * lam3R + 8 * le3Neg)
  set c2p := lam3R * p6 + lamNu2R * (6 + 9 * θ) + 8 * θ * le3Pos
  set c2n := θ * (4320 * lam3R + 8 * le3Neg)
  set c3p := (1 - θ) * 48 * lamE4R
  have hnonlin_id : lam3R * (-4320 * t3 + 32400 * m * √u + 9720 * u * √m + 14580 * u * √u)
        + lamNu2R * (9 * t3 + 6 * m * √m)
        + lamE3R * (8 * t3)
        + lamE4R * (12 * m ^ 2 + 48 * √m * t3)
      = (c1p - c1n) * m ^ 2 + (c2p - c2n) * (m * √m) + c3p * (m ^ 2 * √m) := by
    dsimp only [c1p, c1n, c2p, c2n, c3p, p6]
    rw [hle3_decomp.1, ht3_eq, hsu_eq, hu_eq]
    ring_nf
    rw [Real.sq_sqrt hm_pos.le]
    ring
  have hm2_pow : m ^ 2 = s ^ 2 / q ^ 2 := by rw [hm_eq, div_pow]
  have hm32_pow : m * √m = (s * √s) / (q * √q) := by rw [hsm_eq, hm_eq, div_mul_div_comm]
  have hm52_pow : m ^ 2 * √m = (s ^ 2 * √s) / (q ^ 2 * √q) := by
    rw [hm2_pow, hsm_eq, div_mul_div_comm]
  have hsq_q : √q ^ 2 = q := Real.sq_sqrt hq_pos.le
  set w00 := (1 - α) * (1 - θ)
  set w01 := (1 - α) * θ
  set w10 := α * (1 - θ)
  set w11 := α * θ
  have hw00 : 0 ≤ w00 := mul_nonneg h1α h1θ
  have hw01 : 0 ≤ w01 := mul_nonneg h1α hθ0
  have hw10 : 0 ≤ w10 := mul_nonneg hα0 h1θ
  have hw11 : 0 ≤ w11 := mul_nonneg hα0 hθ0
  have hw_sum : w00 + w01 + w10 + w11 = 1 := by simp only [w00, w01, w10, w11]; ring
  set p00 := rc3CornerNR r (r.sLo : ℝ) (r.sigLo : ℝ) 0 x
  set p01 := rc3CornerNR r (r.sLo : ℝ) (r.sigLo : ℝ) 1 x
  set p10 := rc3CornerNR r (r.sHi : ℝ) (r.sigHi : ℝ) 0 x
  set p11 := rc3CornerNR r (r.sHi : ℝ) (r.sigHi : ℝ) 1 x
  have hq3_gap : w00 * (p00.1 - p00.2 * √q) + w01 * (p01.1 - p01.2 * √q)
        + w10 * (p10.1 - p10.2 * √q) + w11 * (p11.1 - p11.2 * √q)
      ≤ q ^ 3 * ((r.bound : ℝ) - gaussE d (rcRawBasePoly r F)) := by
    have hc1_pos : 0 ≤ c1p := by have := hle3_decomp.2.1; positivity
    have hc1_neg : 0 ≤ c1n := by have := hle3_decomp.2.2; positivity
    have hc2_pos : 0 ≤ c2p := by have := hle3_decomp.2.1; positivity
    have hc2_neg : 0 ≤ c2n := by have := hle3_decomp.2.2; positivity
    have hc3_pos : 0 ≤ c3p := by positivity
    have b1 := mul_le_mul_of_nonneg_left hs2_le hc1_pos
    have b2 := mul_le_mul_of_nonneg_left hs2_ge hc1_neg
    have b3 := mul_le_mul_of_nonneg_left hs32_le hc2_pos
    have b4 := mul_le_mul_of_nonneg_left hs32_ge hc2_neg
    have b5 := mul_le_mul_of_nonneg_left hs52_le hc3_pos
    have m1 := mul_le_mul_of_nonneg_right (sub_le_sub b1 b2) hq_pos.le
    have m2 := mul_le_mul_of_nonneg_right (sub_le_sub b3 b4) (mul_nonneg hq_pos.le hsq_pos.le)
    have m3 := mul_le_mul_of_nonneg_right b5 hsq_pos.le
    obtain ⟨linBase, hlin_def⟩ : ∃ lb : ℝ,
        lb = ((r.lam0 : ℝ) / S + (r.lam1 : ℝ) / S + 3 * ((r.lam2 : ℝ) / S) + 15 * lam3R)
          + ((r.lam2 : ℝ) / S + 15 * lam3R + ((r.gvt : ℝ) / S) / 3) * s
          + (8 * ((r.m00 : ℝ) / S) + 8 * ((r.m01 : ℝ) / S) + 2 * ((r.m11 : ℝ) / S)
            + 16 * ((r.mu00 : ℝ) / S) + 16 * ((r.mu01 : ℝ) / S) + 4 * ((r.mu11 : ℝ) / S)
            + 6 * ((r.gve : ℝ) / S)) * (s / q)
          + (6 * ((r.m00 : ℝ) / S) + 24 * ((r.mu00 : ℝ) / S))
            * ((s / q) * x ^ 2) := ⟨_, rfl⟩
    have hnonlin_eq : lam3R * (-4320 * t3 + 32400 * m * √u + 9720 * u * √m + 14580 * u * √u)
          + lamNu2R * (9 * t3 + 6 * m * √m)
          + lamE3R * (8 * t3)
          + lamE4R * (12 * m ^ 2 + 48 * √m * t3)
        = (c1p - c1n) * (s ^ 2 / q ^ 2)
          + (c2p - c2n) * ((s * √s) / (q * √q))
          + c3p * ((s ^ 2 * √s) / (q ^ 2 * √q)) := by
      rw [hnonlin_id, hm52_pow, hm32_pow, hm2_pow]
    have hbase_eq :
        ((r.lam0 : ℝ) / S + (r.lam1 : ℝ) / S + 3 * ((r.lam2 : ℝ) / S) + 15 * lam3R)
          + ((r.lam2 : ℝ) / S + 15 * lam3R + ((r.gvt : ℝ) / S) / 3) * s
          + (8 * ((r.m00 : ℝ) / S) + 8 * ((r.m01 : ℝ) / S) + 2 * ((r.m11 : ℝ) / S)
            + 16 * ((r.mu00 : ℝ) / S) + 16 * ((r.mu01 : ℝ) / S) + 4 * ((r.mu11 : ℝ) / S)
            + 6 * ((r.gve : ℝ) / S)) * m
          + (6 * ((r.m00 : ℝ) / S) + 24 * ((r.mu00 : ℝ) / S)) * u
        = linBase := by
      rw [hu_eq, hm_eq, hlin_def]
    have hexp_le' : gaussE d (rcRawBasePoly r F)
        ≤ linBase + ((c1p - c1n) * (s ^ 2 / q ^ 2)
          + (c2p - c2n) * ((s * √s) / (q * √q))
          + c3p * ((s ^ 2 * √s) / (q ^ 2 * √q))) := by
      dsimp only at hexp_le
      dsimp only [S, lam3R, lamNu2R, lamE3R, lamE4R, s, m, u, t3] at hnonlin_eq hbase_eq
      linarith only [hexp_le, hnonlin_eq, hbase_eq]
    have hq3_sub := mul_le_mul_of_nonneg_left (sub_le_sub_left hexp_le' (r.bound : ℝ))
      (pow_nonneg hq_pos.le 3)
    have hbilin : w00 * (p00.1 - p00.2 * √q) + w01 * (p01.1 - p01.2 * √q)
          + w10 * (p10.1 - p10.2 * √q) + w11 * (p11.1 - p11.2 * √q)
        = q ^ 3 * ((r.bound : ℝ) - linBase)
          - ((c1p * ssqSecS - c1n * ssqTanS) * q
            + (c2p * sigSecα - c2n * sigTanS) * (q * √q)
            + (c3p * s52Secα) * √q) := by
      have hb := rc3_bilin_id r α θ x
      dsimp only at hb
      rw [← hs_conv] at hb
      rw [hlin_def]
      exact hb
    have hclear : q ^ 3 * ((r.bound : ℝ) - linBase)
          - ((c1p * s ^ 2 - c1n * s ^ 2) * q
            + (c2p * (s * √s) - c2n * (s * √s)) * (q * √q)
            + (c3p * (s ^ 2 * √s)) * √q)
        = q ^ 3 * ((r.bound : ℝ) - (linBase + ((c1p - c1n) * (s ^ 2 / q ^ 2)
            + (c2p - c2n) * ((s * √s) / (q * √q))
            + c3p * ((s ^ 2 * √s) / (q ^ 2 * √q))))) := by
      obtain ⟨sqq, hsqq⟩ : ∃ sqq : ℝ, sqq = √q := ⟨_, rfl⟩
      have hsqq_ne : sqq ≠ 0 := hsqq ▸ hsq_pos.ne'
      have hsqq_sq : sqq ^ 2 = q := hsqq ▸ hsq_q
      rw [← hsqq]
      obtain ⟨q', hq'_def⟩ : ∃ q' : ℝ, q' = q := ⟨_, rfl⟩
      have hq'_ne : q' ≠ 0 := hq'_def ▸ hq_pos.ne'
      rw [← hq'_def] at hsqq_sq ⊢
      field_simp [hq'_ne, hsqq_ne]
      ring_nf
      rw [hsqq_sq]
      ring
    calc
      w00 * (p00.1 - p00.2 * √q) + w01 * (p01.1 - p01.2 * √q)
          + w10 * (p10.1 - p10.2 * √q) + w11 * (p11.1 - p11.2 * √q)
        = q ^ 3 * ((r.bound : ℝ) - linBase)
            - ((c1p * ssqSecS - c1n * ssqTanS) * q
              + (c2p * sigSecα - c2n * sigTanS) * (q * √q)
              + (c3p * s52Secα) * √q) := hbilin
      _ ≤ q ^ 3 * ((r.bound : ℝ) - linBase)
            - ((c1p * s ^ 2 - c1n * s ^ 2) * q
              + (c2p * (s * √s) - c2n * (s * √s)) * (q * √q)
              + (c3p * (s ^ 2 * √s)) * √q) :=
          sub_le_sub_left (add_le_add (add_le_add m1 m2) m3) _
      _ = q ^ 3 * ((r.bound : ℝ) - (linBase + ((c1p - c1n) * (s ^ 2 / q ^ 2)
            + (c2p - c2n) * ((s * √s) / (q * √q))
            + c3p * ((s ^ 2 * √s) / (q ^ 2 * √q))))) := hclear
      _ ≤ q ^ 3 * ((r.bound : ℝ) - gaussE d (rcRawBasePoly r F)) := hq3_sub
  -- Step 6: Conclude strict positivity from the 4 certified corners!
  have g00 : 0 < p00.1 - p00.2 * √q := by
    have h := checkRC3Corner_sound hS_pos hcS_pos hxLo1 hc00 hx_ge_xLo hx_le_1
    simpa only [p00, q, evalUF1_ofRat, Int.cast_zero] using h
  have g01 : 0 < p01.1 - p01.2 * √q := by
    have h := checkRC3Corner_sound hS_pos hcS_pos hxLo1 hc01 hx_ge_xLo hx_le_1
    simpa only [p01, q, evalUF1_ofRat, Int.cast_one] using h
  have g10 : 0 < p10.1 - p10.2 * √q := by
    have h := checkRC3Corner_sound hS_pos hcS_pos hxLo1 hc10 hx_ge_xLo hx_le_1
    simpa only [p10, q, evalUF1_ofRat, Int.cast_zero] using h
  have g11 : 0 < p11.1 - p11.2 * √q := by
    have h := checkRC3Corner_sound hS_pos hcS_pos hxLo1 hc11 hx_ge_xLo hx_le_1
    simpa only [p11, q, evalUF1_ofRat, Int.cast_one] using h
  set gmin := min (min (p00.1 - p00.2 * √q) (p01.1 - p01.2 * √q))
    (min (p10.1 - p10.2 * √q) (p11.1 - p11.2 * √q))
  have hgmin_pos : 0 < gmin := lt_min (lt_min g00 g01) (lt_min g10 g11)
  have hconv_pos : 0 < w00 * (p00.1 - p00.2 * √q) + w01 * (p01.1 - p01.2 * √q)
      + w10 * (p10.1 - p10.2 * √q) + w11 * (p11.1 - p11.2 * √q) := by
    have l00 : gmin ≤ p00.1 - p00.2 * √q := (min_le_left _ _).trans (min_le_left _ _)
    have l01 : gmin ≤ p01.1 - p01.2 * √q := (min_le_left _ _).trans (min_le_right _ _)
    have l10 : gmin ≤ p10.1 - p10.2 * √q := (min_le_right _ _).trans (min_le_left _ _)
    have l11 : gmin ≤ p11.1 - p11.2 * √q := (min_le_right _ _).trans (min_le_right _ _)
    have m00' := mul_le_mul_of_nonneg_left l00 hw00
    have m01' := mul_le_mul_of_nonneg_left l01 hw01
    have m10' := mul_le_mul_of_nonneg_left l10 hw10
    have m11' := mul_le_mul_of_nonneg_left l11 hw11
    have hsum_g : w00 * gmin + w01 * gmin + w10 * gmin + w11 * gmin = gmin := by
      linear_combination gmin * hw_sum
    linarith only [hgmin_pos, m00', m01', m10', m11', hsum_g]
  have hq3_pos : 0 < q ^ 3 := pow_pos hq_pos 3
  have hdiff_pos : 0 < (r.bound : ℝ) - gaussE d (rcRawBasePoly r F) :=
    pos_of_mul_pos_right (lt_of_lt_of_le hconv_pos hq3_gap) hq3_pos.le
  linarith only [hint_le, hdiff_pos, hbd]

end

end Grothe.LowerAnalytic
