import Grothe.LowerAnalytic.RadialTail.Monotone
import Grothe.LowerAnalytic.RadialTail.Mesh

/-!
# Directed bounds for a table of angular means

For y = |F|²/s below one, round y up. Above one, round its reciprocal down.
The two bounds meet the same angular response, including y = 1. In each
case the finite polynomial is evaluated only at a number between zero and one.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real
open scoped ComplexConjugate

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ] {Z : Ω → ℂ}

structure Uniform (μ : Measure Ω) (Z : Ω → ℂ) : Prop where
  unit : ∀ u, ‖Z u‖ = 1
  meas : Measurable Z
  ortho : ∀ i j : ℕ, (∫ u, Z u ^ i * conj (Z u ^ j) ∂μ) = if i = j then 1 else 0

private theorem mean_eq (hZ : Uniform μ Z) {r d q x : ℝ} (hd : d ≠ 0)
    (hne : r^2 ≠ d^2) (hq : 0 < q) (hr : scaled q x r d) (hx : |x| < 1) :
    average μ Z (r^2/d^2) = (1-(r^2-d^2)/q*diagonal x)/2 := by
  rw [← split_mean hZ.unit hZ.meas hZ.ortho hq hr hx]
  symm
  apply integral_congr_ae
  filter_upwards with u
  have hr' : ‖(r:ℂ)*Z u‖^2 = r^2 := by simp [hZ.unit]
  have ha : (r:ℂ)*Z u+d ≠ 0 := by
    intro he
    rw [eq_neg_of_add_eq_zero_left he] at hr'
    exact hne (by simpa using hr'.symm)
  have hb : (r:ℂ)*Z u-d ≠ 0 := by
    intro he
    rw [sub_eq_zero.mp he] at hr'
    exact hne (by simpa using hr'.symm)
  exact normalized hd (hZ.unit u) ha hb

private theorem equal : average μ Z 1 = 1/2 := by
  simp [average,response,cosine]

def upperSide (N : ℕ) (x : ℝ) : ℝ := (1+truncation N x)/2
def lowerSide (N : ℕ) (x : ℝ) : ℝ :=
  (1-truncation N x-(coef N*x^N)^2/(1+x))/2

theorem upper_side (hZ : Uniform μ Z) (N : ℕ) {x y : ℝ}
    (hx : 0 ≤ x) (hu : x ≤ 1) (hy : y ≤ x) :
    upperSide N x ≤ average μ Z y := by
  refine le_trans ?_ (average_anti hZ.meas hZ.unit hy)
  rcases hu.eq_or_lt with he | h
  · subst x
    simp [equal,upperSide,truncation]
  have hh := mean_eq (r := √x) (d := 1) (q := 1) (x := x) hZ one_ne_zero
    (by rw [sq_sqrt hx, one_pow]; exact h.ne) zero_lt_one
    (Or.inr ⟨by rw [sq_sqrt hx,one_mul],one_pow _⟩) (by rwa [abs_of_nonneg hx])
  rw [sq_sqrt hx, one_pow, div_one, div_one] at hh
  unfold upperSide
  linarith only [hh, (truncation_bounds N hx hu).1]

theorem lower_side (hZ : Uniform μ Z) (N : ℕ) {x y : ℝ}
    (hx : 0 ≤ x) (hu : x ≤ 1) (hy : y*x ≤ 1) :
    lowerSide N x ≤ average μ Z y := by
  rcases hx.eq_or_lt with he | h
  · subst x
    have hh := (truncation_bounds N (le_refl (0:ℝ)) zero_le_one).2
    have hd : diagonal 0 = 1 := by
      unfold diagonal
      rw [tsum_eq_single 0]
      · simp [coef]
      · intro n hn
        simp [zero_pow hn]
    rw [hd] at hh
    unfold lowerSide
    linarith only [hh, (average_range (μ := μ) hZ.meas hZ.unit y).1]
  refine le_trans ?_ (average_anti hZ.meas hZ.unit ((le_div_iff₀ h).mpr hy))
  rcases hu.eq_or_lt with he | h'
  · subst x
    rw [div_one, equal]
    unfold lowerSide truncation
    rw [sub_self,zero_mul,sub_zero]
    linarith only [show 0 ≤ (coef N*1^N)^2/(1+1) by positivity]
  have hh := mean_eq (r := 1) (d := √x) (q := 1) (x := x) hZ (sqrt_pos.mpr h).ne'
    (by rw [sq_sqrt hx, one_pow]; exact h'.ne') zero_lt_one
    (Or.inl ⟨one_pow _,by rw [sq_sqrt hx,one_mul]⟩) (by rwa [abs_of_nonneg hx])
  rw [sq_sqrt hx, one_pow, div_one] at hh
  unfold lowerSide
  linarith only [hh, (truncation_bounds N hx hu).2]

end Grothe.LowerAnalytic.RadialTail.Angle
