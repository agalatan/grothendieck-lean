import Grothe.LowerAnalytic.HalfTiltHolomorphicPrimitive

/-!
# Derivatives of the real boundary

A weighted Gaussian average keeps track of the single factor y² in
the boundary. All differentiations have integrable Gaussian majorants.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory Filter
open scoped Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

def weighted (f : ℝ → ℝ) (s : ℝ) := ∫ z, z^2*f (s+z^2) ∂gaussianReal 0 1

variable {f g : ℝ → ℝ} {M : ℝ}

theorem int_pow_shift (hf : Continuous f) (hb : ∀ x, |f x| ≤ M) (s : ℝ) (k : ℕ) :
    Integrable (fun z ↦ z^k*f (s+z^2)) (gaussianReal 0 1) := by
  refine ((integrable_pow_gaussian k).abs.mul_const M).mono' (by fun_prop)
    (Eventually.of_forall fun z ↦ ?_)
  rw [Real.norm_eq_abs, abs_mul]
  exact mul_le_mul_of_nonneg_left (hb _) (abs_nonneg _)

theorem weighted_bound (hf : Continuous f) (hb : ∀ x, |f x| ≤ M) (s : ℝ) :
    |weighted f s| ≤ M := by
  rw [weighted, ← Real.norm_eq_abs]
  refine (norm_integral_le_integral_norm _).trans ?_
  have hi := int_pow_shift hf hb s 2
  have he := integral_mono hi.norm ((integrable_pow_gaussian 2).mul_const M)
    (show (fun z ↦ ‖z^2*f (s+z^2)‖) ≤ fun z ↦ z^2*M from fun z ↦ by
      dsimp only
      rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (sq_nonneg z)]
      exact mul_le_mul_of_nonneg_left (hb _) (sq_nonneg z))
  rwa [integral_mul_const, integral_sq_gaussianReal, one_mul] at he

theorem weighted_deriv (hd : ∀ s, HasDerivAt f (g s) s) (hg : Continuous g)
    (hf' : ∀ s, |f s| ≤ M) (hg' : ∀ s, |g s| ≤ M) (s : ℝ) :
    HasDerivAt (weighted f) (weighted g s) s := by
  have hf : Continuous f := continuous_iff_continuousAt.mpr fun x ↦ (hd x).continuousAt
  have he (z t : ℝ) : HasDerivAt (fun u ↦ z^2*f (u+z^2)) (z^2*g (t+z^2)) t :=
    (HasDerivAt.comp_add_const t (z^2) (hd _)).const_mul _
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := gaussianReal 0 1) (x₀ := s)
    (F := fun t z ↦ z^2*f (t+z^2)) (F' := fun t z ↦ z^2*g (t+z^2))
    (s := Set.univ) (bound := fun z ↦ z^2*M) univ_mem
    (Eventually.of_forall fun t ↦ (int_pow_shift hf hf' t 2).aestronglyMeasurable)
    (int_pow_shift hf hf' s 2) (int_pow_shift hg hg' s 2).aestronglyMeasurable
    (Eventually.of_forall fun z t _ ↦ by
      rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (sq_nonneg z)]
      exact mul_le_mul_of_nonneg_left (hg' _) (sq_nonneg z))
    ((integrable_pow_gaussian 2).mul_const _) (Eventually.of_forall fun z t _ ↦ he z t)).2

namespace Profile

variable (p : Profile)

theorem cont_g : Continuous p.primitive.g :=
  continuous_iff_continuousAt.mpr fun s ↦ (p.primitive.first s).continuousAt

theorem cont_dg : Continuous p.primitive.dg :=
  continuous_iff_continuousAt.mpr fun s ↦ (p.primitive.second s).continuousAt

def b (s : ℝ) := s*smooth p.primitive.g s - weighted p.primitive.g s

def b' (s : ℝ) := smooth p.primitive.g s + s*smooth p.primitive.dg s - weighted p.primitive.dg s

def b'' (s : ℝ) := 2*smooth p.primitive.dg s + s*smooth p.primitive.ddg s -
  weighted p.primitive.ddg s

theorem boundary_eq (x : ℝ) : p.primitive.boundary x = p.b (x^2) := by
  simp only [Test.boundary, sub_mul, b, weighted, smooth]
  rw [integral_sub ((int_shift p.cont_g p.primitive_bound (x^2)).const_mul _)
    (int_pow_shift p.cont_g p.primitive_bound (x^2) 2), integral_const_mul]

theorem boundary_bound (x : ℝ) : |p.primitive.boundary x| ≤ p.bound * (1+x^2) := by
  rw [p.boundary_eq, b]
  refine (abs_sub _ _).trans ?_
  rw [abs_mul, abs_of_nonneg (sq_nonneg x)]
  nlinarith only [weighted_bound p.cont_g p.primitive_bound (x^2),
    mul_le_mul_of_nonneg_left (smooth_bound p.primitive_bound (x^2)) (sq_nonneg x)]

theorem b_deriv (s : ℝ) : HasDerivAt p.b (p.b' s) s := by
  have h := smooth_deriv p.primitive.first p.cont_dg p.primitive_d_bound p.primitive_bound s
  refine (((hasDerivAt_id' s).mul h).sub
    (weighted_deriv p.primitive.first p.cont_dg p.primitive_bound p.primitive_d_bound s)).congr_deriv ?_
  simp only [b', one_mul]

theorem b'_deriv (s : ℝ) : HasDerivAt p.b' (p.b'' s) s := by
  have h := smooth_deriv p.primitive.first p.cont_dg p.primitive_d_bound p.primitive_bound s
  have h' := smooth_deriv p.primitive.second p.primitive_bounded.cont
    p.primitive_dd_bound p.primitive_d_bound s
  refine ((h.add ((hasDerivAt_id' s).mul h')).sub
    (weighted_deriv p.primitive.second p.primitive_bounded.cont
      p.primitive_d_bound p.primitive_dd_bound s)).congr_deriv ?_
  unfold b''
  ring

theorem boundary_deriv (x : ℝ) :
    HasDerivAt p.primitive.boundary (2*x*p.b' (x^2)) x := by
  rw [show p.primitive.boundary = fun u ↦ p.b (u^2) from funext p.boundary_eq]
  refine ((p.b_deriv _).comp x (hasDerivAt_pow 2 x)).congr_deriv ?_
  norm_num
  ring

end Profile

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
