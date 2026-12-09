import Grothe.LowerAnalytic.HalfTiltHolomorphicRadial
import Grothe.LowerAnalytic.HalfTiltHolomorphicRegular

/-!
# Gaussian smoothing for the inserted identity

For Tu(s) = E u(s+N²), put g = −2T(h−2h′) and ℓ = −h−2s h′.
Then Tg = −2h and 2g′ + s g″ = T(ℓ′ − 2ℓ″ − h′).
The basic smoothing lemmas adapt `janson-chaos/Chaos/Core/MomentApproximation.lean`.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

open ProbabilityTheory MeasureTheory Filter
open scoped Topology

/-- Average after adding an independent squared standard normal. -/
def smooth (f : ℝ → ℝ) (s : ℝ) : ℝ := ∫ z, f (s + z ^ 2) ∂gaussianReal 0 1

variable {J f : ℝ → ℝ} {M N : ℝ}

lemma int_shift (hf : Continuous f) (hb : ∀ x, |f x| ≤ M) (s : ℝ) :
    Integrable (fun z ↦ f (s + z ^ 2)) (gaussianReal 0 1) :=
  (integrable_const M).mono' (by fun_prop)
    (Eventually.of_forall fun z ↦ by rw [Real.norm_eq_abs]; exact hb _)

lemma smooth_cont (hf : Continuous f) (hb : ∀ x, |f x| ≤ M) : Continuous (smooth f) :=
  continuous_of_dominated (F := fun s z : ℝ ↦ f (s + z ^ 2)) (bound := fun _ ↦ M)
    (fun s ↦ (int_shift hf hb s).aestronglyMeasurable)
    (fun _ ↦ Eventually.of_forall fun z ↦ by rw [Real.norm_eq_abs]; exact hb _)
    (integrable_const _) (Eventually.of_forall fun z ↦ by fun_prop)

lemma smooth_bound (hb : ∀ x, |f x| ≤ M) (s : ℝ) : |smooth f s| ≤ M := by
  simpa only [Real.norm_eq_abs, probReal_univ, mul_one, smooth] using
    (norm_integral_le_of_norm_le_const (μ := gaussianReal 0 1) (f := fun z ↦ f (s + z ^ 2))
      (C := M) (Eventually.of_forall fun z ↦ by rw [Real.norm_eq_abs]; exact hb _))

lemma smooth_deriv (hJ : ∀ x, HasDerivAt J (f x) x) (hf : Continuous f)
    (hb : ∀ x, |f x| ≤ M) (hbJ : ∀ x, |J x| ≤ N) (s : ℝ) :
    HasDerivAt (smooth J) (smooth f s) s := by
  have hc : Continuous J := continuous_iff_continuousAt.mpr fun x ↦ (hJ x).continuousAt
  have hd (z t : ℝ) : HasDerivAt (fun u ↦ J (u + z ^ 2)) (f (t + z ^ 2)) t :=
    HasDerivAt.comp_add_const t (z ^ 2) (hJ _)
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := gaussianReal 0 1) (x₀ := s)
    (F := fun t z : ℝ ↦ J (t + z ^ 2)) (F' := fun t z : ℝ ↦ f (t + z ^ 2))
    (s := Set.univ) (bound := fun _ ↦ M) univ_mem
    (Eventually.of_forall fun t ↦ (int_shift hc hbJ t).aestronglyMeasurable)
    (int_shift hc hbJ s) (int_shift hf hb s).aestronglyMeasurable
    (Eventually.of_forall fun z t _ ↦ by rw [Real.norm_eq_abs]; exact hb _)
    (integrable_const _) (Eventually.of_forall fun z t _ ↦ hd z t)).2

private def mix (u v : ℝ → ℝ) (s : ℝ) := -2 * (u s - 2 * v s)

private lemma mix_bound {u v : ℝ → ℝ} (hu : ∀ x, |u x| ≤ M) (hv : ∀ x, |v x| ≤ M)
    (s : ℝ) : |mix u v s| ≤ 6 * M := by
  unfold mix
  rw [abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  have he := abs_sub (u s) (2 * v s)
  rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)] at he
  linarith [hu s, hv s]

private lemma mix_deriv {u v w : ℝ → ℝ} (hu : ∀ x, HasDerivAt u (v x) x)
    (hv : ∀ x, HasDerivAt v (w x) x) (s : ℝ) :
    HasDerivAt (mix u v) (mix v w s) s :=
  ((hu s).sub ((hv s).const_mul 2)).const_mul (-2)

private lemma mix_cont {u v : ℝ → ℝ} (hu : Continuous u) (hv : Continuous v) :
    Continuous (mix u v) := by unfold mix; fun_prop

/-- A bounded C³ extension of a radial profile. -/
structure Profile where
  h : ℝ → ℝ
  d : ℝ → ℝ
  d₂ : ℝ → ℝ
  d₃ : ℝ → ℝ
  first : ∀ s, HasDerivAt h (d s) s
  second : ∀ s, HasDerivAt d (d₂ s) s
  third : ∀ s, HasDerivAt d₂ (d₃ s) s
  cont : Continuous d₃
  bound : ℝ
  b₀ : ∀ s, |h s| ≤ bound
  b₁ : ∀ s, |d s| ≤ bound
  b₂ : ∀ s, |d₂ s| ≤ bound
  b₃ : ∀ s, |d₃ s| ≤ bound

namespace Profile

variable (p : Profile)

lemma cont_d : Continuous p.d :=
  continuous_iff_continuousAt.mpr fun s ↦ (p.second s).continuousAt

lemma cont_d₂ : Continuous p.d₂ :=
  continuous_iff_continuousAt.mpr fun s ↦ (p.third s).continuousAt

/-- The test function g and both derivatives under the Gaussian integral. -/
def test : Test where
  g := smooth (mix p.h p.d)
  dg := smooth (mix p.d p.d₂)
  ddg := smooth (mix p.d₂ p.d₃)
  first := smooth_deriv (mix_deriv p.first p.second) (mix_cont p.cont_d p.cont_d₂)
    (mix_bound p.b₁ p.b₂) (mix_bound p.b₀ p.b₁)
  second := smooth_deriv (mix_deriv p.second p.third) (mix_cont p.cont_d₂ p.cont)
    (mix_bound p.b₂ p.b₃) (mix_bound p.b₁ p.b₂)

theorem bounded : p.test.Bounded where
  cont := smooth_cont (mix_cont p.cont_d₂ p.cont) (mix_bound p.b₂ p.b₃)
  value := by
    refine ⟨6 * p.bound, fun s hs ↦ ?_⟩
    have hn := (abs_nonneg _).trans (p.b₀ 0)
    exact (smooth_bound (mix_bound p.b₀ p.b₁) s).trans
      (le_mul_of_one_le_right (by positivity) (le_add_of_nonneg_right hs))
  first := ⟨_, fun s _ ↦ smooth_bound (mix_bound p.b₁ p.b₂) s⟩
  second := ⟨_, fun s _ ↦ smooth_bound (mix_bound p.b₂ p.b₃) s⟩

/-- At the real endpoint the second independent square undoes the smoothing. -/
theorem smooth_test (s : ℝ) : smooth p.test.g s = -2 * p.h s := by
  change (∫ y, ∫ z, mix p.h p.d (s + y^2 + z^2) ∂gaussianReal 0 1 ∂gaussianReal 0 1) = _
  simp only [mix, integral_const_mul]
  rw [radial_stein p.first p.cont_d p.b₁ p.b₀]

def ell (s : ℝ) := -p.h s - 2 * s * p.d s
def ell' (s : ℝ) := -3 * p.d s - 2 * s * p.d₂ s
def ell'' (s : ℝ) := -5 * p.d₂ s - 2 * s * p.d₃ s
def kernel (s : ℝ) := p.ell' s - 2 * p.ell'' s - p.d s

theorem ell_deriv (s : ℝ) : HasDerivAt p.ell (p.ell' s) s := by
  refine ((p.first s).neg.sub (((hasDerivAt_id' s).const_mul 2).mul
    (p.second s))).congr_deriv ?_
  unfold ell'
  ring

theorem ell'_deriv (s : ℝ) : HasDerivAt p.ell' (p.ell'' s) s := by
  refine (((p.second s).const_mul (-3)).sub (((hasDerivAt_id' s).const_mul 2).mul
    (p.third s))).congr_deriv ?_
  unfold ell''
  ring

private lemma int_mul {u : ℝ → ℝ} (hu : Continuous u) (hb : ∀ x, |u x| ≤ p.bound)
    (s : ℝ) (k : ℕ) :
    Integrable (fun z ↦ z ^ k * u (s + z^2)) (gaussianReal 0 1) := by
  refine ((integrable_pow_gaussian k).abs.mul_const p.bound).mono' (by fun_prop)
    (Eventually.of_forall fun z ↦ ?_)
  rw [Real.norm_eq_abs, abs_mul]
  exact mul_le_mul_of_nonneg_left (hb _) (abs_nonneg _)

/-- The discrepancy between the two kernels is an exact Gaussian divergence. -/
private theorem correction (s : ℝ) :
    Integrable (fun z ↦ z^2 * p.d₂ (s + z^2) -
      (p.d₂ (s + z^2) + 2 * (z^2 * p.d₃ (s + z^2)))) (gaussianReal 0 1) ∧
    (∫ z, z^2 * p.d₂ (s + z^2) - (p.d₂ (s + z^2) + 2 * (z^2 * p.d₃ (s + z^2)))
      ∂gaussianReal 0 1) = 0 := by
  have hi := p.int_mul p.cont_d₂ p.b₂ s 2
  have hj := (int_shift p.cont_d₂ p.b₂ s).fun_add ((p.int_mul p.cont p.b₃ s 2).const_mul 2)
  have hk : Integrable (fun z ↦ z * p.d₂ (s + z^2)) (gaussianReal 0 1) := by
    simpa only [pow_one] using p.int_mul p.cont_d₂ p.b₂ s 1
  have hd (z : ℝ) : HasDerivAt (fun t ↦ t * p.d₂ (s + t^2))
      (p.d₂ (s + z^2) + 2 * (z^2 * p.d₃ (s + z^2))) z := by
    refine ((hasDerivAt_id' z).fun_mul ((p.third _).comp z
      ((hasDerivAt_pow 2 z).const_add s))).congr_deriv ?_
    norm_num
    ring
  refine ⟨hi.sub hj, ?_⟩
  rw [integral_sub hi hj]
  have hx : Integrable (fun z ↦ z * (z * p.d₂ (s + z^2))) (gaussianReal 0 1) := by
    simpa only [← mul_assoc, ← sq] using hi
  have he := stein_scalar hd hk hj hx
  simp only [show ∀ z a : ℝ, z * (z * a) = z^2 * a by intros; ring] at he
  exact sub_eq_zero.mpr he

/-- The radial kernel appearing in (4). -/
theorem kernel_eq (s : ℝ) : p.test.kernel s = smooth p.kernel s := by
  have hi := (int_shift (mix_cont p.cont_d p.cont_d₂) (mix_bound p.b₁ p.b₂) s).const_mul 2
  have hj := (int_shift (mix_cont p.cont_d₂ p.cont) (mix_bound p.b₂ p.b₃) s).const_mul s
  obtain ⟨hk, he⟩ := p.correction s
  change 2 * smooth (mix p.d p.d₂) s + s * smooth (mix p.d₂ p.d₃) s = _
  unfold smooth
  rw [← integral_const_mul, ← integral_const_mul, ← integral_add hi hj]
  have hz := congrArg (fun x : ℝ ↦ 2 * x) he
  simp only [mul_zero, ← integral_const_mul] at hz
  have hsub := integral_sub (hi.fun_add hj) (hk.const_mul 2)
  rw [hz, sub_zero] at hsub
  rw [← hsub]
  refine integral_congr_ae (Eventually.of_forall fun z ↦ ?_)
  unfold mix kernel ell' ell''
  ring

end Profile

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
