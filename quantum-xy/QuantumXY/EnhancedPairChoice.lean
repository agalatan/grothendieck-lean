import QuantumXY.EnhancedPair

/-! Exact post-draw comparisons. The signed angle can be irrational, but
its sign and square are rational data. The difference of any two rewards
is affine in the absolute angle once its sign is known. -/
namespace QuantumXY.Qubit.Enhanced

open QuantumXY.Refined
open scoped ComplexConjugate

/-- Decide whether a·|D| + b is nonnegative, given q = D². -/
private def test (a b q : ℚ) : Bool :=
  if 0 ≤ a then decide (0 ≤ b ∨ b^2 ≤ a^2*q)
  else decide (0 ≤ b ∧ a^2*q ≤ b^2)

private lemma test_iff (a b : ℚ) {q : ℚ} {D : ℝ} (hq : (q:ℝ) = D^2) :
    test a b q = true ↔ 0 ≤ (a:ℝ)*|D|+b := by
  have he : (a:ℝ)^2*q = ((a:ℝ)*|D|)^2 := by rw [hq, mul_pow, sq_abs]
  by_cases ha : 0 ≤ a
  · have hx := mul_nonneg (Rat.cast_nonneg.mpr ha : 0 ≤ (a:ℝ)) (abs_nonneg D)
    rw [test, ite_eq_left ha, decide_eq_true_eq, ← Rat.cast_nonneg (K := ℝ),
      ← Rat.cast_le (K := ℝ), Rat.cast_pow, Rat.cast_mul, Rat.cast_pow, he]
    by_cases hb : 0 ≤ (b:ℝ)
    · exact iff_of_true (Or.inl hb) (add_nonneg hx hb)
    rw [or_iff_right hb, ← neg_sq (b:ℝ), sq_le_sq₀ (neg_nonneg.mpr (le_of_not_ge hb)) hx]
    constructor <;> intro h <;> linarith
  have hx := mul_nonpos_of_nonpos_of_nonneg
    (Rat.cast_nonpos.mpr (le_of_not_ge ha) : (a:ℝ) ≤ 0) (abs_nonneg D)
  rw [test, ite_eq_right ha, decide_eq_true_eq, ← Rat.cast_nonneg (K := ℝ),
    ← Rat.cast_le (K := ℝ), Rat.cast_mul, Rat.cast_pow, Rat.cast_pow, he]
  rw [← neg_sq ((a:ℝ)*|D|)]
  constructor
  · rintro ⟨hb,h⟩
    have := (sq_le_sq₀ (neg_nonneg.mpr hx) hb).mp h
    linarith
  intro h
  have hb : 0 ≤ (b:ℝ) := by linarith
  exact ⟨hb, (sq_le_sq₀ (neg_nonneg.mpr hx) hb).mpr (by linarith)⟩

private def rate (k : Fin 270) (b : ℚ) : ℚ :=
  (1-2*(k.val:ℚ)^2/(1000000+(k.val:ℚ)^2))*(1+b^2)/(1-b^2)

private def slope (k : Fin 270) (s b : ℚ) : ℚ :=
  rate k b*(2*b/(1+b^2)) - (1-rate k b)*s

private def intercept (k : Fin 270) (b : ℚ) : ℚ := 2*(1-rate k b)

private def better (k : Fin 270) (s q b c : ℚ) : Bool :=
  test (slope k s b-slope k s c) (intercept k b-intercept k c) q

private lemma affine (k : Fin 270) {s : ℚ} {D : ℝ} (hs : (s:ℝ)*|D| = D) (b : ℚ) :
    (slope k s b:ℝ)*|D| + intercept k b = mixGain k b D := by
  have he : (rate k b:ℝ) = mixRate k b := by
    unfold rate mixRate lossK
    push_cast
    rfl
  unfold slope intercept mixGain
  push_cast
  rw [he]
  linear_combination -(1-mixRate k b) * hs

private lemma better_iff (k : Fin 270) {s q : ℚ} {D : ℝ}
    (hs : (s:ℝ)*|D| = D) (hq : (q:ℝ) = D^2) (b c : ℚ) :
    better k s q b c = true ↔ mixGain k c D ≤ mixGain k b D := by
  rw [better, test_iff _ _ hq, Rat.cast_sub, Rat.cast_sub, ← affine k hs, ← affine k hs]
  constructor <;> intro h <;> linarith

/-- Rational comparisons of the three allowed profiles including the tie rule. -/
def chooseSigned (k : Fin 270) (s q : ℚ) : ℚ :=
  let u := (k.val:ℚ)/1000
  let h := (k.val:ℚ)/2000
  if better k s q u h && better k s q u 0 then u
  else if better k s q h 0 then h else 0

theorem chooseSigned_eq (k : Fin 270) {s q : ℚ} {D : ℝ}
    (hs : (s:ℝ)*|D| = D) (hq : (q:ℝ) = D^2) :
    (chooseSigned k s q : ℝ) = choose k D := by
  unfold choose
  rw [← mixGain_self]
  simp only [chooseSigned, max_le_iff, Bool.and_eq_true, better_iff k hs hq, Rat.cast_div,
    Rat.cast_natCast, Rat.cast_ofNat, Rat.cast_zero]
  split_ifs <;> simp [Rat.cast_div]

/-- Replace a zero projection by the positive real axis before normalization. -/
private def fixZero (x : ℚ × ℚ) : ℚ × ℚ := if x = (0,0) then (1,0) else x

private def lengthSq (x : ℚ × ℚ) : ℚ := x.1^2+x.2^2

private def num (x y : ℚ × ℚ) : ℚ := -(x.1*y.1+x.2*y.2)

/-- The only inputs beyond the fixed index are the two unnormalized
rational projections, each given by its real and imaginary parts. -/
def chooseRat (k : Fin 270) (x y : ℚ × ℚ) : ℚ :=
  let X := fixZero x
  let Y := fixZero y
  let d := num X Y
  chooseSigned k (if 0 ≤ d then 1 else -1) (d^2/(lengthSq X * lengthSq Y))

noncomputable section

def point (x : ℚ × ℚ) : ℂ := ⟨x.1,x.2⟩

def phase (z : ℂ) : ℂ := if z = 0 then 1 else ‖z‖⁻¹ • z

private lemma point_zero (x : ℚ × ℚ) : point x = 0 ↔ x = (0,0) := by
  simp [Complex.ext_iff, point, Prod.ext_iff]

private lemma nonzero (x : ℚ × ℚ) : 0 < ‖point (fixZero x)‖ := by
  rw [norm_pos_iff, Ne, point_zero]
  unfold fixZero
  split
  · simp
  assumption

private lemma phase_eq (x : ℚ × ℚ) :
    phase (point x) = ‖point (fixZero x)‖⁻¹ • point (fixZero x) := by
  simp only [phase, point_zero, fixZero]
  split
  · have ho : point (1,0) = 1 := by simp [Complex.ext_iff, point]
    simp [ho]
  rfl

private lemma length_eq (x : ℚ × ℚ) :
    (lengthSq x:ℝ) = ‖point x‖^2 := by
  rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply, lengthSq]
  push_cast
  simp only [point, sq]

private lemma cosine_eq (x y : ℚ × ℚ) :
    -(conj (phase (point x))*phase (point y)).re =
    (num (fixZero x) (fixZero y) : ℝ)/(‖point (fixZero x)‖ * ‖point (fixZero y)‖) := by
  rw [phase_eq, phase_eq]
  simp only [Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.smul_re,
    Complex.smul_im, smul_eq_mul, num, Rat.cast_neg, Rat.cast_add, Rat.cast_mul, point]
  ring

/-- Exact agreement with the profile selected by the physical block. -/
theorem chooseRat_eq (k : Fin 270) (x y : ℚ × ℚ) :
    (chooseRat k x y : ℝ) = choose k (-(conj (phase (point x))*phase (point y)).re) := by
  rw [cosine_eq]
  unfold chooseRat
  apply chooseSigned_eq
  · have hd := mul_pos (nonzero x) (nonzero y)
    split
    · next h => rw [Rat.cast_one, one_mul, abs_of_nonneg
        (div_nonneg (Rat.cast_nonneg.mpr h) hd.le)]
    · next h => rw [Rat.cast_neg, Rat.cast_one, neg_one_mul,
        abs_of_neg (div_neg_of_neg_of_pos (Rat.cast_lt_zero.mpr (not_le.mp h)) hd), neg_neg]
  rw [Rat.cast_div, Rat.cast_pow, Rat.cast_mul, length_eq, length_eq, div_pow, mul_pow]

end
end QuantumXY.Qubit.Enhanced
