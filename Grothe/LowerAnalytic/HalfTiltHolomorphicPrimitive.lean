import Grothe.LowerAnalytic.HalfTiltHolomorphicBoundary

/-!
# A twice integrated radial test

For the deficit take g(s) = ∫₀¹ (1−u) T(h′)(us) du. Then
(s²g)′ = T(h)(s) − T(h)(0) and (s²g)″ = T(h′)(s). The integral
representation controls both derivatives at zero without division.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory Filter
open scoped Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

def betaAvg (k : ℕ) (f : ℝ → ℝ) (s : ℝ) : ℝ :=
  ∫ u, (1-u) * u^k * f (u*s) ∂unitLaw

variable {f g : ℝ → ℝ} {M : ℝ}

private theorem beta_le (k : ℕ) (hb : ∀ s, |f s| ≤ M) :
    ∀ᵐ u ∂unitLaw, ∀ s, ‖(1-u) * u^k * f (u*s)‖ ≤ M := by
  unfold unitLaw
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with u hu
  intro s
  rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_nonneg (sub_nonneg.mpr hu.2),
    abs_of_nonneg (pow_nonneg hu.1.le _)]
  exact (mul_le_of_le_one_left (abs_nonneg _) ((mul_le_of_le_one_left
    (pow_nonneg hu.1.le _) (sub_le_self _ hu.1.le)).trans (pow_le_one₀ hu.1.le hu.2))).trans (hb _)

theorem beta_bound (k : ℕ) (hb : ∀ s, |f s| ≤ M) (s : ℝ) : |betaAvg k f s| ≤ M := by
  simpa only [Real.norm_eq_abs, probReal_univ, mul_one, betaAvg] using
    (norm_integral_le_of_norm_le_const (μ := unitLaw)
      (f := fun u ↦ (1-u)*u^k*f (u*s)) (C := M) ((beta_le k hb).mono fun _ h ↦ h s))

theorem beta_cont (k : ℕ) (hf : Continuous f) (hb : ∀ s, |f s| ≤ M) :
    Continuous (betaAvg k f) :=
  continuous_of_dominated (μ := unitLaw) (F := fun s u ↦ (1-u)*u^k*f (u*s))
    (bound := fun _ ↦ M) (fun _ ↦ by fun_prop)
    (fun s ↦ (beta_le k hb).mono fun _ h ↦ h s) (integrable_const _)
    (Eventually.of_forall fun _ ↦ by fun_prop)

theorem beta_integrable (k : ℕ) (hf : Continuous f) (s : ℝ) :
    Integrable (fun u ↦ (1-u)*u^k*f (u*s)) unitLaw :=
  (show Continuous (fun u ↦ (1-u)*u^k*f (u*s)) by fun_prop).integrableOn_Icc.mono_set
    Set.Ioc_subset_Icc_self

theorem beta_deriv (k : ℕ) (hd : ∀ s, HasDerivAt f (g s) s) (hg : Continuous g)
    (hb : ∀ s, |g s| ≤ M) (s : ℝ) :
    HasDerivAt (betaAvg k f) (betaAvg (k+1) g s) s := by
  have hf : Continuous f := continuous_iff_continuousAt.mpr fun x ↦ (hd x).continuousAt
  have he (u t : ℝ) : HasDerivAt (fun v ↦ (1-u)*u^k*f (u*v))
      ((1-u)*u^(k+1)*g (u*t)) t := by
    refine (((hd _).comp t ((hasDerivAt_id' t).const_mul u)).const_mul
      ((1-u)*u^k)).congr_deriv ?_
    ring
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := unitLaw) (x₀ := s)
    (F := fun t u ↦ (1-u)*u^k*f (u*t)) (F' := fun t u ↦ (1-u)*u^(k+1)*g (u*t))
    (s := Set.univ) (bound := fun _ ↦ M) univ_mem
    (Eventually.of_forall fun t ↦ (beta_integrable k hf t).aestronglyMeasurable)
    (beta_integrable k hf s) (beta_integrable (k+1) hg s).aestronglyMeasurable
    ((beta_le (k+1) hb).mono fun _ h t _ ↦ h t)
    (integrable_const _) (Eventually.of_forall fun u t _ ↦ he u t)).2

namespace Profile

variable (p : Profile)

def primitive : Test where
  g := betaAvg 0 (smooth p.d)
  dg := betaAvg 1 (smooth p.d₂)
  ddg := betaAvg 2 (smooth p.d₃)
  first := beta_deriv 0 (smooth_deriv p.second p.cont_d₂ p.b₂ p.b₁)
    (smooth_cont p.cont_d₂ p.b₂) (smooth_bound p.b₂)
  second := beta_deriv 1 (smooth_deriv p.third p.cont p.b₃ p.b₂)
    (smooth_cont p.cont p.b₃) (smooth_bound p.b₃)

theorem primitive_bound (s : ℝ) : |p.primitive.g s| ≤ p.bound :=
  beta_bound 0 (smooth_bound p.b₁) s

theorem primitive_d_bound (s : ℝ) : |p.primitive.dg s| ≤ p.bound :=
  beta_bound 1 (smooth_bound p.b₂) s

theorem primitive_dd_bound (s : ℝ) : |p.primitive.ddg s| ≤ p.bound :=
  beta_bound 2 (smooth_bound p.b₃) s

theorem primitive_bounded : p.primitive.Bounded where
  cont := beta_cont _ (smooth_cont p.cont p.b₃) (smooth_bound p.b₃)
  value := ⟨p.bound, fun s hs ↦ (p.primitive_bound s).trans
    (le_mul_of_one_le_right ((abs_nonneg _).trans (p.b₀ 0)) (le_add_of_nonneg_right hs))⟩
  first := ⟨_, fun s _ ↦ p.primitive_d_bound s⟩
  second := ⟨_, fun s _ ↦ p.primitive_dd_bound s⟩

theorem primitive_first (s : ℝ) :
    2*s*p.primitive.g s + s^2*p.primitive.dg s = smooth p.h s - smooth p.h 0 := by
  let A (u : ℝ) := smooth p.h (u*s) + s*u*(1-u)*smooth p.d (u*s)
  let B (u : ℝ) := 2*s*((1-u)*u^0*smooth p.d (u*s)) +
    s^2*((1-u)*u^1*smooth p.d₂ (u*s))
  have hd (u : ℝ) : HasDerivAt A (B u) u := by
    have hu := (hasDerivAt_id' u).mul_const s
    have hv := ((hasDerivAt_id' u).const_mul s).mul ((hasDerivAt_id' u).const_sub 1)
    refine (((smooth_deriv p.first p.cont_d p.b₁ p.b₀ _).comp u hu).add
      (hv.mul ((smooth_deriv p.second p.cont_d₂ p.b₂ p.b₁ _).comp u hu))).congr_deriv ?_
    dsimp [B]
    ring
  have hc : Continuous B := by
    have := smooth_cont p.cont_d p.b₁
    have := smooth_cont p.cont_d₂ p.b₂
    unfold B
    fun_prop
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1)
    (fun u _ ↦ hd u) (hc.intervalIntegrable _ _)
  rw [intervalIntegral.integral_of_le zero_le_one] at he
  change (∫ u, B u ∂unitLaw) = _ at he
  unfold B at he
  rw [integral_add ((beta_integrable 0 (smooth_cont p.cont_d p.b₁) s).const_mul _)
    ((beta_integrable 1 (smooth_cont p.cont_d₂ p.b₂) s).const_mul _),
    integral_const_mul, integral_const_mul] at he
  simpa only [A, one_mul, sub_self, mul_zero, zero_mul, add_zero] using! he

theorem primitive_kernel (s : ℝ) :
    p.primitive.kernel₂ s = smooth p.d s := by
  have he : (fun t ↦ 2*t*p.primitive.g t + t^2*p.primitive.dg t) =
      fun t ↦ smooth p.h t - smooth p.h 0 := funext p.primitive_first
  have hd := (((hasDerivAt_id' s).const_mul 2).mul (p.primitive.first s)).add
    ((hasDerivAt_pow 2 s).mul (p.primitive.second s))
  change HasDerivAt (fun t ↦ 2*t*p.primitive.g t + t^2*p.primitive.dg t) _ s at hd
  rw [he] at hd
  have hh := hd.unique ((smooth_deriv p.first p.cont_d p.b₁ p.b₀ s).sub_const (smooth p.h 0))
  rw [← hh]
  unfold Test.kernel₂ Test.psi Test.kernel
  norm_num
  ring

end Profile

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
