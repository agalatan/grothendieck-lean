import Grothe.LowerAnalytic.HalfTiltHolomorphicLift
import Grothe.LowerAnalytic.HalfTiltHolomorphicStage
import Grothe.LowerAnalytic.HalfTilt

/-!
# The scalar probe on the product law

Represent all three integrations in the inserted cubic formula by a
single product measure. The signed kernel grows at most linearly in the
physical argument. All required integrability follows from polynomial
majorants and the second moment of the extra normal.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

def noisyLaw (n : ℕ) := (stageLaw n).prod (gaussianReal 0 1)

instance (n : ℕ) : IsProbabilityMeasure (noisyLaw n) := by
  unfold noisyLaw
  infer_instance

namespace Flow

variable {n : ℕ} (f : Flow n) (c : ℝ) (p₀ : Profile)

def argument (z : Stage n × ℝ) := c^2 * (‖f.stageP z.1‖^2 + z.2^2)

def complexProbe (z : Stage n × ℝ) : ℂ :=
  f.pair z.1 * (p₀.physical (f.argument c z) (2*c^2) : ℂ)

theorem measurable_argument : Measurable (f.argument c) := by
  have hm := f.controlled_P.meas
  unfold argument
  fun_prop

theorem integrable_argument_mul {W : Stage n → ℂ} (hw : Controlled W) :
    Integrable (fun z : Stage n × ℝ ↦ W z.1 * (f.argument c z : ℂ)) (noisyLaw n) := by
  have hi := (hw.mul f.controlled_P.norm_sq).integrable.comp_fst (gaussianReal 0 1)
  have hj : Integrable (fun z : Stage n × ℝ ↦ W z.1 * ((z.2^2 : ℝ) : ℂ)) (noisyLaw n) :=
    hw.integrable.mul_prod (integrable_pow_gaussian 2).ofReal
  refine ((hi.fun_add hj).const_mul ((c : ℂ)^2)).congr (Filter.Eventually.of_forall fun z ↦ ?_)
  simp only [argument, Complex.ofReal_mul, Complex.ofReal_pow, Complex.ofReal_add]
  ring

private theorem mul_bounded {W : Stage n × ℝ → ℂ} (hw : Integrable W (noisyLaw n))
    {u : ℝ → ℝ} (hu : Continuous u) (hb : ∀ s, |u s| ≤ p₀.bound) :
    Integrable (fun z ↦ W z * (u (f.argument c z) : ℂ)) (noisyLaw n) := by
  refine hw.mul_bdd (c := p₀.bound) ?_ (Filter.Eventually.of_forall fun z ↦ ?_)
  · exact (Complex.continuous_ofReal.measurable.comp
      (hu.measurable.comp (f.measurable_argument c))).aestronglyMeasurable
  · rw [Complex.norm_real, Real.norm_eq_abs]
    exact hb _

theorem integrable_complexProbe (hd : WDeg f.w 1 f.H) :
    Integrable (f.complexProbe c p₀) (noisyLaw n) := by
  have hi := f.controlled_pair hd
  have hj := f.integrable_argument_mul c hi
  have hk := hi.integrable.comp_fst (gaussianReal 0 1)
  have a := f.mul_bounded c p₀ hk p₀.cont_d p₀.b₁
  have b := f.mul_bounded c p₀ hj p₀.cont_d₂ p₀.b₂
  have e := f.mul_bounded c p₀ hk p₀.cont_d₂ p₀.b₂
  have g := f.mul_bounded c p₀ hj p₀.cont p₀.b₃
  have h := ((a.const_mul (-4)).sub' (b.const_mul 2)).fun_add
    (((e.const_mul 5).fun_add (g.const_mul 2)).const_mul (2 * (c : ℂ)^2))
  refine h.congr (Filter.Eventually.of_forall fun z ↦ ?_)
  simp only [complexProbe, Profile.physical, Profile.ell', Profile.ell'', Complex.ofReal_mul,
    Complex.ofReal_sub, Complex.ofReal_pow, Complex.ofReal_neg, Complex.ofReal_ofNat]
  ring

def realProbe (z : Stage n × ℝ) :=
  probe c (f.stageH z.1) (f.stageA z.1) (f.stageP z.1) (p₀.physical (f.argument c z) (2*c^2))

theorem realProbe_eq (z : Stage n × ℝ) :
    f.realProbe c p₀ z = c * (f.complexProbe c p₀ z).re := by
  unfold realProbe probe complexProbe
  change c * (f.pair z.1).re * _ = c * (f.pair z.1 * (_ : ℂ)).re
  simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero, mul_assoc]

theorem integrable_realProbe (hd : WDeg f.w 1 f.H) :
    Integrable (f.realProbe c p₀) (noisyLaw n) :=
  ((f.integrable_complexProbe c p₀ hd).re.const_mul c).congr
    (Filter.Eventually.of_forall fun z ↦ (f.realProbe_eq c p₀ z).symm)

theorem complexProbe_integral (hd : WDeg f.w 1 f.H) :
    (∫ z, f.complexProbe c p₀ z ∂noisyLaw n) =
      ∫ r in (0 : ℝ)..1, (r : ℂ) * ∫ x, f.liftedH r x * conj (f.liftedA r x) *
        f.liftedP r x * ((∫ t, p₀.physical (c^2 * (‖f.liftedP r x‖^2 + t^2)) (2*c^2)
          ∂gaussianReal 0 1 : ℝ) : ℂ) ∂law n := by
  have hi := f.integrable_complexProbe c p₀ hd
  unfold noisyLaw stageLaw at hi ⊢
  rw [integral_prod _ hi, integral_prod _ hi.integral_prod_left,
    intervalIntegral.integral_of_le zero_le_one]
  refine integral_congr_ae ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [complexProbe, f.pair_eq hr.1.le, argument, stageP, integral_const_mul,
    integral_complex_ofReal, mul_assoc]

theorem realProbe_integral (hd : WDeg f.w 1 f.H) :
    (∫ z, f.realProbe c p₀ z ∂noisyLaw n) = c * (∫ z, f.complexProbe c p₀ z ∂noisyLaw n).re := by
  simp only [f.realProbe_eq, integral_const_mul]
  exact congrArg (c * ·) (integral_re (f.integrable_complexProbe c p₀ hd))

end Flow

/-- The polarizing factor on the product law is c² because `probe` includes c. -/
theorem inserted_probe {n : ℕ} (F H : MvPolynomial (Fin n) ℝ)
    (hF : ouL F = -(3 * F)) (hH : ouL H = -H) (p : Profile) (c : ℝ) :
    let f := cubicFlow F H hF (p.dilate c).test
    (∫ x, eval x H * eval x F * (-2 * (c * p.h (c^2 * eval x F ^ 2))) ∂stdGaussian n) =
      c^2 * ∫ z, f.realProbe c p z ∂noisyLaw (n+1) := by
  let f := cubicFlow F H hF (p.dilate c).test
  have hd : WDeg f.w 1 f.H := linear_degree H hH
  have he := inserted_cubic F H hF hH p c
  dsimp only at he ⊢
  rw [← f.complexProbe_integral c p hd] at he
  refine he.trans ?_
  rw [f.realProbe_integral c p hd, ← Complex.ofReal_pow, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
  ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
