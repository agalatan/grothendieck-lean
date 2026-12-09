import Grothe.LowerAnalytic.HalfTiltHolomorphicWeighted

/-!
# Inversion at the real boundary

Writing b(x²) for the boundary, the one-dimensional Ornstein–Uhlenbeck
calculation requires b + (s−1)b′ − 2sb″. Its difference from the average
of (s²g)′ − 2(s²g)″ is an exact Gaussian divergence. Two independent
squared normal shifts then recover h, up to a constant.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory Filter

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile

variable (p : Profile)

private def adj (s z : ℝ) :=
  3*(z^1*p.primitive.g (s+z^2)) + (3*s)*(z^1*p.primitive.dg (s+z^2)) +
    z^3*p.primitive.dg (s+z^2)

private def adj' (s z : ℝ) :=
  3*p.primitive.g (s+z^2) + (3*s)*p.primitive.dg (s+z^2) +
    9*(z^2*p.primitive.dg (s+z^2)) + (6*s)*(z^2*p.primitive.ddg (s+z^2)) +
    2*(z^4*p.primitive.ddg (s+z^2))

private theorem adj_deriv (s z : ℝ) : HasDerivAt (p.adj s) (p.adj' s z) z := by
  have ht := (hasDerivAt_pow 2 z).const_add s
  have hd := (p.primitive.first _).comp z ht
  have hd' := (p.primitive.second _).comp z ht
  refine (((((hasDerivAt_pow 1 z).mul hd).const_mul 3).add
    (((hasDerivAt_pow 1 z).mul hd').const_mul (3*s))).add
    ((hasDerivAt_pow 3 z).mul hd')).congr_deriv ?_
  unfold adj'
  norm_num
  ring

private theorem divergence (s : ℝ) :
    Integrable (fun z ↦ p.adj' s z - z*p.adj s z) (gaussianReal 0 1) ∧
    (∫ z, p.adj' s z - z*p.adj s z ∂gaussianReal 0 1) = 0 := by
  have h₀ := int_pow_shift p.cont_g p.primitive_bound s
  have h₁ := int_pow_shift p.cont_dg p.primitive_d_bound s
  have h₂ := int_pow_shift p.primitive_bounded.cont p.primitive_dd_bound s
  have hi : Integrable (p.adj s) (gaussianReal 0 1) :=
    (((h₀ 1).const_mul 3).fun_add ((h₁ 1).const_mul (3*s))).fun_add (h₁ 3)
  have hj : Integrable (p.adj' s) (gaussianReal 0 1) :=
    (((((int_shift p.cont_g p.primitive_bound s).const_mul 3).fun_add
      ((int_shift p.cont_dg p.primitive_d_bound s).const_mul (3*s))).fun_add
      ((h₁ 2).const_mul 9)).fun_add ((h₂ 2).const_mul (6*s))).fun_add ((h₂ 4).const_mul 2)
  have hk : Integrable (fun z ↦ z*p.adj s z) (gaussianReal 0 1) := by
    refine ((((h₀ 2).const_mul 3).fun_add ((h₁ 2).const_mul (3*s))).fun_add (h₁ 4)).congr
      (Eventually.of_forall fun z ↦ ?_)
    unfold adj
    ring
  refine ⟨hj.sub hk, ?_⟩
  rw [integral_sub hj hk, stein_scalar (p.adj_deriv s) hi hj hk, sub_self]

private theorem inverse (s : ℝ) :
    (∫ z, (smooth p.h (s+z^2) - 2*smooth p.d (s+z^2)) - smooth p.h 0
      ∂gaussianReal 0 1) = p.h s - smooth p.h 0 := by
  have hc : Continuous p.h := continuous_iff_continuousAt.mpr fun x ↦ (p.first x).continuousAt
  have hi := int_shift (smooth_cont hc p.b₀) (smooth_bound p.b₀) s
  have hj := int_shift (smooth_cont p.cont_d p.b₁) (smooth_bound p.b₁) s
  rw [integral_sub (hi.sub' (hj.const_mul 2)) (integrable_const _),
    integral_const, probReal_univ, one_smul]
  congr 1
  rw [← radial_stein p.first p.cont_d p.b₁ p.b₀ s]
  refine integral_congr_ae (Eventually.of_forall fun z ↦ ?_)
  dsimp only
  rw [integral_sub (int_shift hc p.b₀ _) ((int_shift p.cont_d p.b₁ _).const_mul 2),
    integral_const_mul]
  rfl

set_option maxHeartbeats 800000 in
theorem b_identity (s : ℝ) :
    p.b s + (s-1)*p.b' s - 2*s*p.b'' s = p.h s - smooth p.h 0 := by
  have h₀ := int_shift p.cont_g p.primitive_bound s
  have h₁ := int_shift p.cont_dg p.primitive_d_bound s
  have h₂ := int_shift p.primitive_bounded.cont p.primitive_dd_bound s
  have j₀ := int_pow_shift p.cont_g p.primitive_bound s 2
  have j₁ := int_pow_shift p.cont_dg p.primitive_d_bound s 2
  have j₂ := int_pow_shift p.primitive_bounded.cont p.primitive_dd_bound s 2
  have i₀ := (h₀.const_mul s).sub' j₀
  have i₁ := (h₀.fun_add (h₁.const_mul s)).sub' j₁
  have i₂ := ((h₁.const_mul 2).fun_add (h₂.const_mul s)).sub' j₂
  obtain ⟨hi, he⟩ := p.divergence s
  rw [← p.inverse s]
  unfold b b' b'' weighted smooth
  rw [← integral_const_mul, ← integral_sub (h₀.const_mul s) j₀,
    ← integral_const_mul s, ← integral_add h₀ (h₁.const_mul s),
    ← integral_sub (h₀.fun_add (h₁.const_mul s)) j₁,
    ← integral_const_mul 2, ← integral_const_mul s, ← integral_add (h₁.const_mul 2) (h₂.const_mul s),
    ← integral_sub ((h₁.const_mul 2).fun_add (h₂.const_mul s)) j₂,
    ← integral_const_mul (s-1), ← integral_const_mul (2*s),
    ← integral_add i₀ (i₁.const_mul _), ← integral_sub (i₀.fun_add (i₁.const_mul _)) (i₂.const_mul _)]
  have hs := integral_sub ((i₀.fun_add (i₁.const_mul (s-1))).sub' (i₂.const_mul (2*s))) hi
  rw [he, sub_zero] at hs
  rw [← hs]
  refine integral_congr_ae (Eventually.of_forall fun z ↦ ?_)
  have ha := p.primitive_first (s+z^2)
  have hb := p.primitive_kernel (s+z^2)
  unfold Test.kernel₂ Test.psi Test.kernel at hb
  unfold adj adj'
  unfold smooth at ha hb
  linear_combination ha - 2*hb

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Profile
