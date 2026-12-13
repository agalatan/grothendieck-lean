import Grothe.LowerAnalytic.Gaussian
import Grothe.LowerAnalytic.RadialTail.Probe

/-!
# Two lower bounds on the rational test against a real standard Gaussian

The integer probes give pointwise polynomial minorants. The Gaussian integration
by parts formula evaluates their means without quadrature.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail.Probe

open MeasureTheory ProbabilityTheory

noncomputable section

local notation "γ" => gaussianReal 0 1

private def Mean (f : ℝ → ℝ) (r : ℝ) : Prop :=
  Integrable f γ ∧ (∫ x, f x ∂γ) = r

private theorem Mean.add {f g : ℝ → ℝ} {a b : ℝ} (hf : Mean f a) (hg : Mean g b) :
    Mean (fun x ↦ f x + g x) (a+b) :=
  ⟨hf.1.add hg.1, by rw [integral_add hf.1 hg.1, hf.2, hg.2]⟩

private theorem Mean.scale {f : ℝ → ℝ} {a : ℝ} (hf : Mean f a) (c : ℝ) :
    Mean (fun x ↦ c * f x) (c*a) :=
  ⟨hf.1.const_mul c, by rw [integral_const_mul, hf.2]⟩

private theorem Mean.zero : Mean (fun _ ↦ 0) 0 :=
  ⟨integrable_zero _ _ _, integral_zero _ _⟩

private theorem powers (k : ℕ) : Mean (fun x ↦ (x^2)^k) (moment k) := by
  simp_rw [← pow_mul]
  refine ⟨integrable_pow_gaussian _, ?_⟩
  induction k with
  | zero => simp [moment]
  | succ k ih =>
    have H := stein_scalar (f := fun x ↦ x^(2*k+1))
      (f' := fun x ↦ ((2*k+1 : ℕ) : ℝ) * x^(2*k))
      (fun x ↦ by simpa using hasDerivAt_pow (2*k+1) x)
      (integrable_pow_gaussian _) ((integrable_pow_gaussian _).const_mul _)
      (by simp_rw [← pow_succ']; exact integrable_pow_gaussian _)
    simp_rw [← pow_succ'] at H
    rw [show 2*(k+1) = 2*k+1+1 by omega, H, integral_const_mul, ih, moment]
    push_cast
    rfl

def poly : List ℤ → ℝ → ℝ
  | [], _ => 0
  | a :: l, x => a + x^2*poly l x

private theorem lin_mean (l : List ℤ) (k : ℕ) :
    Mean (fun x ↦ (x^2)^k*poly l x) (linear k l) := by
  induction l generalizing k with
  | nil => simpa [poly, linear] using Mean.zero
  | cons a l ih =>
    rw [linear, Int.cast_add, Int.cast_mul]
    convert ((powers k).scale a).add (ih (k+1)) using 1
    ext x
    rw [poly, pow_succ]
    ring

private theorem quad_mean (l q : List ℤ) (k : ℕ) :
    Mean (fun x ↦ (x^2)^k*poly l x*poly q x) (quad q k l) := by
  induction l generalizing k with
  | nil => simpa [poly, quad] using Mean.zero
  | cons a l ih =>
    rw [quad, Int.cast_add, Int.cast_mul]
    convert ((lin_mean q k).scale a).add (ih (k+1)) using 1
    ext x
    rw [poly, pow_succ]
    ring

def ratio (a x : ℝ) : ℝ := x^2/(a+x^2)

theorem ratio_int {a : ℝ} (ha : 0 < a) : Integrable (ratio a) γ := by
  refine (integrable_const (1 : ℝ)).mono' (by
    have H : Continuous (ratio a) := (continuous_id.pow 2).div
      (continuous_const.add (continuous_id.pow 2)) (fun x ↦ (add_pos_of_pos_of_nonneg ha
        (sq_nonneg _)).ne')
    exact H.aestronglyMeasurable) ?_
  refine Filter.Eventually.of_forall fun x ↦ ?_
  rw [Real.norm_eq_abs, ratio, abs_of_nonneg (by positivity)]
  exact (div_le_one (by positivity)).mpr (by linarith)

theorem price_le (p : Trial) (hp : p.den ≠ 0) {a : ℚ} (ha : 0 < a) :
    (p.price a : ℝ) ≤ ∫ x, ratio a x ∂γ := by
  have ha' : (0 : ℝ) < a := by exact_mod_cast ha
  have hp' : (p.den : ℝ) ≠ 0 := by exact_mod_cast hp
  have h := ((((lin_mean p.terms 1).scale (2*(p.den : ℝ))).add
    ((quad_mean p.terms p.terms 1).scale (-(a : ℝ)))).add
    ((quad_mean p.terms p.terms 2).scale (-1))).scale ((p.den : ℝ)^2)⁻¹
  refine le_trans (le_of_eq ?_) (integral_mono h.1 (ratio_int ha') ?_)
  · rw [h.2, Trial.price]
    push_cast
    ring
  intro x
  dsimp only [ratio]
  refine le_trans (le_of_eq ?_) (pointwise (x := x) (poly p.terms x / p.den) ha')
  field_simp
  ring

def expectation (v : ℝ) : ℝ :=
  0.095 * (∫ x, ratio (0.02/v) x ∂γ) + 0.895 * (∫ x, ratio (0.25205/v) x ∂γ)

private theorem ratio_mono {u v c : ℝ} (hu : 0 < u) (huv : u ≤ v) (hc : 0 < c) :
    (∫ x, ratio (c/u) x ∂γ) ≤ ∫ x, ratio (c/v) x ∂γ := by
  have hv := hu.trans_le huv
  refine integral_mono (ratio_int (by positivity)) (ratio_int (by positivity)) (fun x ↦ ?_)
  exact div_le_div_of_nonneg_left (sq_nonneg _) (by positivity)
    (add_le_add (div_le_div_of_nonneg_left hc.le hu huv) le_rfl)

theorem expectation_mono {u v : ℝ} (hu : 0 < u) (huv : u ≤ v) :
    expectation u ≤ expectation v := by
  unfold expectation
  exact add_le_add (mul_le_mul_of_nonneg_left (ratio_mono hu huv (by norm_num)) (by norm_num))
    (mul_le_mul_of_nonneg_left (ratio_mono hu huv (by norm_num)) (by norm_num))

private theorem test {v : ℝ} {a b c : ℚ} {p q : Trial}
    (hp : p.den ≠ 0) (hq : q.den ≠ 0) (ha : 0 < a) (hb : 0 < b)
    (h₁ : 0.02/v = a) (h₂ : 0.25205/v = b)
    (hc : c ≤ 0.095*p.price a + 0.895*q.price b) : (c : ℝ) ≤ expectation v := by
  have h := (Rat.cast_le (K := ℝ)).mpr hc
  push_cast at h
  rw [expectation, h₁, h₂]
  linarith only [h, price_le p hp ha, price_le q hq hb]

theorem gaussian_bounds :
    0.14487 ≤ expectation 0.04 ∧ 0.14623 ≤ expectation 0.0406 := by
  obtain ⟨h₁,h₂,h₃,h₄,ha,hb⟩ := checked
  constructor
  · have := test (v := 0.04) h₁ h₂ (by norm_num) (by norm_num)
      (by norm_num) (by norm_num) ha
    norm_num at this ⊢
    exact this
  · have := test (v := 0.0406) h₃ h₄ (by norm_num) (by norm_num)
      (by norm_num) (by norm_num) hb
    norm_num at this ⊢
    exact this

end

end Grothe.LowerAnalytic.RadialTail.Probe
