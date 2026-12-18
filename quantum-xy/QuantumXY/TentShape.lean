import QuantumXY.Angle
import Mathlib.Analysis.Real.Pi.Bounds

/-! A geometric-mean estimate for the two opposite halves of a profile increment. -/
noncomputable section
namespace QuantumXY.Gaussian
open Real MeasureTheory Set

def wedge (L x : ℝ) : ℝ := max 0 (1 - |x|/L + (|x|-x)/2)
def paired (L x : ℝ) : ℝ := √(wedge L x * wedge L (-x))

lemma wedge_nonneg (L x : ℝ) : 0 ≤ wedge L x := le_max_left _ _

lemma wedge_cont (L : ℝ) : Continuous (wedge L) := by
  unfold wedge
  fun_prop

lemma paired_cont (L : ℝ) : Continuous (paired L) :=
  ((wedge_cont L).mul ((wedge_cont L).comp continuous_neg)).sqrt

lemma wedge_le {L : ℝ} (hl : 0 < L) (hu : L ≤ 1) (x : ℝ) : wedge L x ≤ 1 := by
  apply max_le zero_le_one
  have he : |x| ≤ |x|/L :=
    (le_div_iff₀ hl).mpr (mul_le_of_le_one_right (abs_nonneg x) hu)
  linarith only [he,neg_le_abs x]

lemma paired_le {L : ℝ} (hl : 0 < L) (hu : L ≤ 1) (x : ℝ) : paired L x ≤ 1 := by
  rw [paired, Real.sqrt_le_iff]
  exact ⟨zero_le_one, by simpa using
    (mul_le_mul (wedge_le hl hu x) (wedge_le hl hu (-x)) (wedge_nonneg _ _) zero_le_one)⟩

lemma paired_neg (L x : ℝ) : paired L (-x) = paired L x := by rw [paired,neg_neg,mul_comm,paired]

private def geom (y : ℝ) : ℝ := 1 + 17/20*y + (17/20*y)^2
private def minorant (L y : ℝ) : ℝ := (1-y)*(1 + L*y/2 * geom y)

private lemma minorant_sq {L y : ℝ} (hl : 0 ≤ L) (hu : L ≤ 3/5)
    (hy : 0 ≤ y) (hy' : y ≤ 1) :
    minorant L y ^ 2 ≤ (1-y)*(1-y+L*y) := by
  have hr : 0 ≤ geom y := by unfold geom; positivity
  have hr' : (1-y)*geom y + 3/20*y*geom y ≤ 1 := by
    unfold geom
    linarith only [show 0 ≤ y^3 by positivity]
  have hr'' : (1-y)*geom y ≤ 1 := by linarith only [hr', mul_nonneg hy hr]
  have hg : (1-y)*geom y + L*y/4*geom y*((1-y)*geom y) ≤ 1 := by
    have hi := mul_le_of_le_one_right (by positivity : 0 ≤ L*y/4*geom y) hr''
    linarith only [hi, hr', mul_le_mul_of_nonneg_right hu (mul_nonneg hy hr)]
  have he := mul_le_mul_of_nonneg_left hg
    (show 0 ≤ (1-y)*(L*y) from mul_nonneg (sub_nonneg.mpr hy') (by positivity))
  unfold minorant
  linarith only [he]

private lemma minorant_le {L y : ℝ} (hl : 0 < L) (hu : L ≤ 3/5)
    (hy : 0 ≤ y) (hy' : y ≤ 1) : minorant L y ≤ paired L (sin (L*y)) := by
  have hs : 0 ≤ sin (L*y) := Real.sin_nonneg_of_nonneg_of_le_pi (by positivity)
    (by nlinarith [Real.pi_gt_three])
  have ht := Real.sin_le (by positivity : 0 ≤ L*y)
  have he : sin (L*y)/L ≤ y := (div_le_iff₀ hl).mpr (by linarith)
  have hf : 1-y ≤ wedge L (sin (L*y)) := by
    apply le_max_of_le_right
    rw [abs_of_nonneg hs]
    linarith
  have hg : 1-y+L*y ≤ wedge L (-sin (L*y)) := by
    apply le_max_of_le_right
    rw [abs_neg,abs_of_nonneg hs]
    have hmul := mul_le_mul_of_nonneg_right he (show 0 ≤ 1-L by linarith)
    have hd := div_mul_cancel₀ (sin (L*y)) hl.ne'
    linarith only [hmul,hd]
  exact Real.le_sqrt_of_sq_le ((minorant_sq hl.le hu hy hy').trans
    (mul_le_mul hf hg (add_nonneg (sub_nonneg.mpr hy') (by positivity)) (wedge_nonneg _ _)))

private lemma minorant_int (L : ℝ) :
    (∫ y in (0:ℝ)..1, minorant L y) = (1 + 2189/8000*L)/2 := by
  have he : minorant L = fun y =>
      1 + (L/2-1)*y^1 + (-3*L/40)*y^2 + (-51*L/800)*y^3 + (-289*L/800)*y^4 := by
    funext y
    unfold minorant geom
    ring
  rw [he]
  repeat' rw [intervalIntegral.integral_add]
  · simp only [intervalIntegral.integral_const_mul, integral_pow, integral_one]
    norm_num
    ring
  all_goals apply Continuous.intervalIntegrable; fun_prop

lemma paired_int {L : ℝ} (hl : 0 < L) (hu : L ≤ 3/5) :
    L*(1 + 2189/8000*L)/2 ≤ ∫ θ in (0:ℝ)..π/2, paired L (cos θ) := by
  have h := (show Continuous (fun x : ℝ => paired L (sin x)) from
    (paired_cont L).comp continuous_sin).intervalIntegrable (μ := volume)
  have ht := intervalIntegral.integral_mono_on (μ := volume) (a := 0) (b := 1)
    zero_le_one ((by unfold minorant geom; fun_prop : Continuous (minorant L)).intervalIntegrable _ _)
    (((paired_cont L).comp (show Continuous (fun y => sin (L*y)) by fun_prop)).intervalIntegrable _ _)
    (fun _ hy => minorant_le hl hu hy.1 hy.2)
  have hm := mul_le_mul_of_nonneg_left ht hl.le
  have scale := intervalIntegral.smul_integral_comp_mul_left
    (a := 0) (b := 1) (fun x => paired L (sin x)) L
  simp only [mul_zero,mul_one,smul_eq_mul] at scale
  simp only [Function.comp_apply] at hm
  rw [minorant_int,scale] at hm
  have hr : 0 ≤ ∫ θ in L..π/2, paired L (sin θ) :=
    intervalIntegral.integral_nonneg (by linarith [Real.pi_gt_three]) (fun x _ => Real.sqrt_nonneg _)
  have he := intervalIntegral.integral_comp_sub_left (a := 0) (b := π/2)
    (fun x => paired L (sin x)) (π/2)
  simp only [Real.sin_pi_div_two_sub, sub_zero,sub_self] at he
  rw [he, ← intervalIntegral.integral_add_adjacent_intervals (h 0 L) (h L (π/2))]
  linarith only [hm,hr]

end QuantumXY.Gaussian
