import Grothe.LowerAnalytic.RadialTail.Sample
import Grothe.LowerAnalytic.RadialTail.Interpolation

/-!
# The angular mean of the real rational test

Writing the reciprocal of the denominator as a Poisson kernel expresses
the integral through a single geometric series. It is enough to assume
orthogonality of the nonnegative powers of the phase.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real
open scoped ComplexConjugate

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ] {Z : Ω → ℂ}

private lemma geometric (hZ : Uniform μ Z) {k : ℝ} (hk : |k| < 1) :
    (∫ u, (1+(k:ℂ)*Z u^2)⁻¹ ∂μ) = 1 := by
  let w (u : Ω) : ℂ := -(k:ℂ)*Z u^2
  have hn (u : Ω) : ‖w u‖ = |k| := by simp [w,hZ.unit]
  have hi (n : ℕ) : Integrable (fun u ↦ w u^n) μ := by
    have hm := hZ.meas
    refine (integrable_const (|k|^n)).mono' (by unfold w; fun_prop) ?_
    exact Filter.Eventually.of_forall fun u ↦ by rw [norm_pow, hn]
  have hs : Summable (fun n : ℕ ↦ ∫ u, ‖w u^n‖ ∂μ) := by
    simp_rw [norm_pow,hn]
    simpa using summable_geometric_of_lt_one (abs_nonneg k) hk
  have he (u : Ω) : (1+(k:ℂ)*Z u^2)⁻¹ = ∑' n : ℕ, w u ^ n := by
    rw [tsum_geometric_of_norm_lt_one (by rwa [hn])]
    simp [w]
  simp_rw [he, ← integral_tsum_of_summable_integral_norm hi hs]
  rw [tsum_eq_single 0]
  · simp
  intro n hn'
  have ho : (∫ u, Z u^(2*n) ∂μ) = 0 := by simpa [hn'] using hZ.ortho (2*n) 0
  simp_rw [w,mul_pow,← pow_mul,integral_const_mul,ho,mul_zero]

def fraction (r x : ℝ) : ℝ := x^2/(r^2+x^2)

private lemma poisson {q d r k x : ℝ} (hr : 0 < r) (hq : 0 < q)
    (he : q^2 = r^2+d^2) (hk : k = (q-r)/(q+r)) :
    fraction r (d*x) = 1 - r/q*(2*((1+k*(2*x^2-1))/(1+k^2+2*(k*(2*x^2-1)))) - 1) := by
  have h₁ : 1+k^2+2*(k*(2*x^2-1)) = 4*(r^2+(d*x)^2)/(q+r)^2 := by
    rw [hk]
    field_simp
    linear_combination 4*x^2*he
  have h₂ : (1+k*(2*x^2-1))*(q+r)^2 = 2*(r^2+(d*x)^2)+2*r*q := by
    rw [hk]
    field_simp
    linear_combination 2*x^2*he
  have h₃ : 0 < r^2+(d*x)^2 := by positivity
  rw [h₁, fraction]
  field_simp
  linear_combination 2*r*h₂

omit [IsProbabilityMeasure μ] in
private lemma fraction_eq (hZ : Uniform μ Z) {q d r k : ℝ} (hr : 0 < r) (hq : 0 < q)
    (he : q^2 = r^2+d^2) (hk : k = (q-r)/(q+r)) (u : Ω) :
    fraction r (d*(Z u).re) = 1 - r/q*(2*((1+(k:ℂ)*Z u^2)⁻¹).re - 1) := by
  have hx : (Z u ^ 2).re = 2*(Z u).re^2-1 := by
    have h := Complex.sq_norm_sub_sq_re (Z u)
    rw [hZ.unit] at h
    rw [sq,Complex.mul_re]
    linarith only [h]
  rw [poisson hr hq he hk, Complex.inv_re, Complex.normSq_add, one_mul, Complex.conj_re,
    Complex.normSq_mul, Complex.normSq_ofReal, Complex.normSq_eq_norm_sq (Z u ^ 2), norm_pow,
    hZ.unit, Complex.add_re, Complex.one_re, Complex.re_ofReal_mul, hx]
  simp [sq]

theorem fraction_mean (hZ : Uniform μ Z) {r : ℝ} (hr : 0 < r) (d : ℝ) :
    (∫ u, fraction r (d*(Z u).re) ∂μ) = point r (d^2) := by
  let q := √(r^2+d^2)
  let k := (q-r)/(q+r)
  have he : q^2 = r^2+d^2 := sq_sqrt (by positivity)
  have hq : 0 < q := by unfold q; positivity
  have hk : |k| < 1 := by
    unfold k
    rw [abs_div, abs_of_pos (add_pos hq hr),
      div_lt_one (add_pos hq hr), abs_lt]
    constructor <;> linarith
  let w (u : Ω) : ℂ := (1+(k:ℂ)*Z u^2)⁻¹
  have hw : (∫ u, w u ∂μ) = 1 := geometric hZ hk
  have hi : Integrable w μ := by
    by_contra hn
    rw [integral_undef hn] at hw
    exact zero_ne_one hw
  simp_rw [fraction_eq hZ hr hq he (show k = (q-r)/(q+r) from rfl)]
  change (∫ u, 1-r/q*(2*(w u).re-1) ∂μ) = _
  erw [integral_sub (integrable_const (1:ℝ)) (((hi.re.const_mul 2).sub (integrable_const 1)).const_mul (r/q)),
    integral_const_mul, integral_sub (hi.re.const_mul 2) (integrable_const 1), integral_const_mul,
    integral_re hi, hw]
  simp [point,q]
  ring

def score (x : ℝ) : ℝ := 0.095*fraction 0.1 x + 0.895*fraction 0.355 x

lemma fraction_range {r : ℝ} (hr : 0 < r) (x : ℝ) : fraction r x ∈ Set.Icc (0:ℝ) 1 :=
  ⟨by unfold fraction; positivity, (div_le_one (by positivity : 0 < r^2+x^2)).mpr
    (le_add_of_nonneg_left (sq_nonneg _))⟩

lemma score_range (x : ℝ) : score x ∈ Set.Icc (0:ℝ) 1 := by
  obtain ⟨ha,hb⟩ := fraction_range (r := 0.1) (by norm_num) x
  obtain ⟨hc,hd⟩ := fraction_range (r := 0.355) (by norm_num) x
  unfold score
  constructor <;> linarith

omit [IsProbabilityMeasure μ] in
lemma Uniform.rotate (hZ : Uniform μ Z) {c : ℂ} (hc : ‖c‖ = 1) :
    Uniform μ (fun u ↦ c*Z u) := by
  refine ⟨fun u ↦ by simp [hc,hZ.unit], measurable_const.mul hZ.meas, ?_⟩
  intro i j
  have he (u : Ω) : (c*Z u)^i * conj ((c*Z u)^j) =
      (c^i * conj (c^j)) * (Z u^i * conj (Z u^j)) := by
    rw [mul_pow,mul_pow,map_mul]
    ring
  simp_rw [he,integral_const_mul,hZ.ortho]
  split
  · rename_i h
    subst j
    rw [Complex.mul_conj']
    simp [hc]
  · ring

theorem score_mean (hZ : Uniform μ Z) (d : ℂ) :
    (∫ u, score (d*Z u).re ∂μ) = model (‖d‖^2) := by
  by_cases hd : d = 0
  · subst d
    have hz : model 0 = 0 := by
      unfold model point
      rw [add_zero,add_zero,Real.sqrt_sq (by norm_num : (0:ℝ) ≤ 0.1),
        Real.sqrt_sq (by norm_num : (0:ℝ) ≤ 0.355)]
      norm_num
    simp [score,fraction,hz]
  let Y (u : Ω) := ph d * Z u
  have hY : Uniform μ Y := hZ.rotate (ph_unit hd)
  have he (u : Ω) : (d*Z u).re = ‖d‖*(Y u).re := by
    have hn : (↑‖d‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.mpr hd
    rw [← Complex.re_ofReal_mul]
    congr 1
    unfold Y ph
    field_simp
  have hi {r : ℝ} (hr : 0 < r) :
      Integrable (fun u ↦ fraction r (‖d‖*(Y u).re)) μ := by
    have hm := hY.meas
    have hm' : Measurable (fun u ↦ fraction r (‖d‖*(Y u).re)) := by
      unfold fraction
      fun_prop
    refine (integrable_const (1:ℝ)).mono' hm'.aestronglyMeasurable ?_
    filter_upwards with u
    rw [Real.norm_eq_abs,abs_of_nonneg (fraction_range hr _).1]
    exact (fraction_range hr _).2
  have h₁ : (0:ℝ) < 0.1 := by norm_num
  have h₂ : (0:ℝ) < 0.355 := by norm_num
  simp_rw [he,score]
  rw [integral_add ((hi h₁).const_mul _) ((hi h₂).const_mul _),
    integral_const_mul, integral_const_mul, fraction_mean hY h₁, fraction_mean hY h₂, model]

end Grothe.LowerAnalytic.RadialTail.Angle
