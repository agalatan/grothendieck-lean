-- Grothe/LowerAnalytic/Mixed/Affine.lean
import Grothe.Janson.Gaussian
import Grothe.LowerAnalytic.Mixed.Slope
import Grothe.LowerAnalytic.RowGaussian

/-!
# Removing one real coordinate from an affine Gaussian chaos

A cubic whose second derivative in the distinguished direction vanishes
splits into two orthogonal cubics. Resample only that coordinate. The
intercept and the slope stay fixed and the slope variance can be subtracted
before applying the weighted comparison.

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

open MeasureTheory MvPolynomial
open ProbabilityTheory hiding stdGaussian

noncomputable section

namespace Grothe.Janson

variable {m : ℕ} {P : MvPolynomial (Fin m) ℝ}

def dropLinear (i : Fin m) (P : MvPolynomial (Fin m) ℝ) := P - X i * pderiv i P

theorem dropLinear_deriv {i : Fin m} (ha : pderiv i (pderiv i P) = 0) :
    pderiv i (dropLinear i P) = 0 := by
  rw [dropLinear, map_sub, pderiv_mul, pderiv_X_self, ha]
  simp

private lemma generator_X (i : Fin m) : ouL (X i : MvPolynomial (Fin m) ℝ) = -X i := by
  rw [ouL_apply, Finset.sum_eq_single i]
  · simp
  · intro j _ hj
    simp [pderiv_X_of_ne hj.symm]
  · simp

theorem WienerChaos.drop {i : Fin m} (hP : WienerChaos 3 P)
    (ha : pderiv i (pderiv i P) = 0) : WienerChaos 3 (dropLinear i P) := by
  have hd : WienerChaos 2 (pderiv i P) := WienerChaos.pderiv (k := 2) hP i
  have hg : gam (X i) (pderiv i P) = 0 := by
    rw [gam, Finset.sum_eq_single i]
    · simp [ha]
    · intro j _ hj
      simp [pderiv_X_of_ne hj.symm]
    · simp
  unfold dropLinear
  apply hP.sub
  apply WienerChaos.of_ouL
  rw [ouL_mul, generator_X, hd.eig, hg]
  push_cast
  ring

theorem dropLinear_variance {i : Fin m} (ha : pderiv i (pderiv i P) = 0) :
    gaussE m ((dropLinear i P)^2) + gaussE m ((pderiv i P)^2) = gaussE m (P^2) := by
  have he := gaussE_isGaussianExpectation m
  have h₁ := he.ibp i (P * pderiv i P)
  have h₂ := he.ibp i (X i * (pderiv i P * pderiv i P))
  simp only [pderiv_mul, pderiv_X_self, ha, mul_zero, zero_mul, add_zero, one_mul] at h₁ h₂
  simp only [← sq] at h₁ h₂
  rw [show (dropLinear i P)^2 = P^2 - X i * (P * pderiv i P) -
      X i * (P * pderiv i P) + X i * (X i * (pderiv i P)^2) by
        unfold dropLinear; ring, map_add, map_sub, map_sub, h₁, h₂]
  ring

private theorem fixed {i : Fin m} (h : pderiv i P = 0) (x : Fin m → ℝ) (s : ℝ) :
    eval (Function.update x i s) P = eval x P := by
  have hd (t : ℝ) : HasDerivAt (fun z ↦ eval (Function.update x i z) P) 0 t := by
    simpa only [h, map_zero] using hasDerivAt_eval_update P x i t
  have he := is_const_of_deriv_eq_zero (fun t ↦ (hd t).differentiableAt)
    (fun t ↦ (hd t).deriv) s (x i)
  simpa only [Function.update_eq_self] using he

theorem resample_affine {i : Fin m} (ha : pderiv i (pderiv i P) = 0)
    (x : Fin m → ℝ) (s : ℝ) :
    eval (Function.update x i s) P = eval x (dropLinear i P) + s * eval x (pderiv i P) := by
  have h := fixed (dropLinear_deriv ha) x s
  change eval (Function.update x i s) (P - X i * pderiv i P) = eval x (dropLinear i P) at h
  rw [map_sub, map_mul, eval_X, Function.update_self, fixed ha] at h
  exact sub_eq_iff_eq_add.mp h

end Grothe.Janson

namespace Grothe.LowerAnalytic.Seven

private theorem normal_re :
    MeasurePreserving (fun z : ℂ ↦ Real.sqrt 2 * z.re) gaussC (gaussianReal 0 1) :=
  ⟨by fun_prop, map_gaussC_real⟩

def replaceReal {m : ℕ} (i : Fin m) (p : (Fin m → ℝ) × ℂ) :=
  Function.update p.1 i (Real.sqrt 2 * p.2.re)

theorem replaceReal_law {m : ℕ} (i : Fin m) :
    MeasurePreserving (replaceReal i) ((stdGaussian m).prod gaussC) (stdGaussian m) := by
  cases m with
  | zero => exact i.elim0
  | succ n =>
    let e := MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) i
    have h : MeasurePreserving e (stdGaussian (n+1)) ((gaussianReal 0 1).prod (stdGaussian n)) :=
      measurePreserving_piFinSuccAbove (fun _ ↦ gaussianReal 0 1) i
    have hs : MeasurePreserving Prod.snd ((gaussianReal 0 1).prod (stdGaussian n))
        (stdGaussian n) := by
      refine ⟨measurable_snd, ?_⟩
      apply Measure.ext
      intro s hmeas
      rw [Measure.map_apply measurable_snd hmeas,
        show (Prod.snd : ℝ × (Fin n → ℝ) → _) ⁻¹' s = Set.univ ×ˢ s by ext; simp,
        Measure.prod_prod, measure_univ, one_mul]
    have sw : MeasurePreserving Prod.swap ((stdGaussian (n+1)).prod gaussC)
        (gaussC.prod (stdGaussian (n+1))) := Measure.measurePreserving_swap
    have hp := (h.symm _).comp ((normal_re.prod (hs.comp h)).comp sw)
    have he : replaceReal i = e.symm ∘ (Prod.map (fun z : ℂ ↦ Real.sqrt 2*z.re)
        (Prod.snd ∘ e)) ∘ Prod.swap := by
      funext p
      change Function.update p.1 i _ = Fin.insertNth i (Real.sqrt 2*p.2.re) (e p.1).2
      have hh := e.symm_apply_apply p.1
      change Fin.insertNth i (e p.1).1 (e p.1).2 = p.1 at hh
      simpa only [Fin.update_insertNth] using
        (congrArg (fun y ↦ Function.update y i (Real.sqrt 2*p.2.re)) hh).symm
    rw [he]
    exact hp

open Grothe.Lower

variable {n : ℕ} {V h k : L2G (n+1)}
  {P : MvPolynomial (Fin ((n+1)+(n+1))) ℝ}

def visibleIndex (n : ℕ) : Fin ((n+1)+(n+1)) := Fin.castAdd (n+1) 0

def realSlope {m : ℕ} (i : Fin m) (Q : MvPolynomial (Fin m) ℝ) (x : Fin m → ℝ) :=
  Real.sqrt 2 * eval x (pderiv i Q)

/-- A second derivative test suffices to construct the coordinate model. -/
def affineModel (hV : V ∈ H21 (n+1))
    (he : ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), (V x).re = eval x P)
    (ha : pderiv (visibleIndex n) (pderiv (visibleIndex n) P) = 0) :
    Model (zeta0 n) V (Grothe.Janson.dropLinear (visibleIndex n) P) (realSlope (visibleIndex n) P) where
  split := replaceReal (visibleIndex n)
  law := replaceReal_law _
  linear := zeta0_mem n
  cubic := hV
  z := by
    have hu := (replaceReal_law (visibleIndex n)).quasiMeasurePreserving
    filter_upwards [hu.ae (Lp.coeFn_smul (((Real.sqrt 2 : ℝ) : ℂ)⁻¹) (zL (n+1) 0)),
      hu.ae (zL_ae (n+1) 0)] with p hs hz
    rw [zeta0, hs, Pi.smul_apply, smul_eq_mul, hz, ← Complex.ofReal_inv, Complex.re_ofReal_mul]
    change (Real.sqrt 2)⁻¹ * Function.update p.1 (visibleIndex n) (Real.sqrt 2 * p.2.re) (visibleIndex n) = _
    rw [Function.update_self, inv_mul_cancel_left₀ (by positivity)]
  v := by
    filter_upwards [(replaceReal_law (visibleIndex n)).quasiMeasurePreserving.ae he] with p hp
    rw [hp, replaceReal, Grothe.Janson.resample_affine ha, realSlope]
    ring

private lemma half_energy (hV : V ∈ H21 (n+1))
    (he : ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), (V x).re = eval x P) :
    2 * Grothe.Janson.gaussE ((n+1)+(n+1)) (P^2) = ‖V‖^2 := by
  obtain ⟨A, B, _, _, hA, hv⟩ := poly_rep_H21 (n+1) (Nat.succ_pos n) hV
  have hh : (fun x ↦ eval x (P^2)) =ᵐ[stdGaussian ((n+1)+(n+1))]
      fun x ↦ ‖V‖^2 * eval x A ^ 2 := by
    filter_upwards [he, hv] with x hp hx
    rw [map_pow, ← hp, hx, Complex.re_ofReal_mul, mul_pow]
  rw [Grothe.Janson.gaussE_apply]
  change 2 * (∫ x, eval x (P^2) ∂stdGaussian ((n+1)+(n+1))) = _
  rw [integral_congr_ae hh, integral_const_mul, hA]
  ring

/-- The shared normal inequality, with the original cubic as test.
The only structural restriction on the real part is affinity in coordinate 0. -/
theorem affine_trial (hV : V ∈ H21 (n+1))
    (he : ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), (V x).re = eval x P)
    (hc : Grothe.Janson.WienerChaos 3 P)
    (ha : pderiv (visibleIndex n) (pderiv (visibleIndex n) P) = 0)
    {r : ℝ} (hr : 0 < r)
    (hf : h+k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : h-k ∈ Unimod (stdGaussian ((n+1)+(n+1)))) :
    2 * (r * (inner ℂ (zeta0 n) h).re + (inner ℂ V k).re) ≤
      Real.pi/4 + ‖V‖^2 + r^2 + (0.65205/r-1) *
        (∫ y, realSlope (visibleIndex n) P y ^ 2 ∂stdGaussian ((n+1)+(n+1))) := by
  let i := visibleIndex n
  let m := (n+1)+(n+1)
  have hb : Integrable (realSlope i P) (stdGaussian m) :=
    (integrable_eval _).const_mul _
  have hs : (fun y ↦ realSlope i P y ^ 2) = fun y ↦ 2 * eval y ((pderiv i P)^2) := by
    funext y
    rw [realSlope, mul_pow, Real.sq_sqrt (by norm_num), map_pow]
  have hi : Integrable (fun y ↦ realSlope i P y ^ 2) (stdGaussian m) := by
    rw [hs]
    exact (integrable_eval _).const_mul _
  refine ((affineModel hV he ha).trial (hc.drop ha) (by decide) hb hi hr hf hg).trans ?_
  have hv := Grothe.Janson.dropLinear_variance ha
  have hp := half_energy hV he
  have hE (Q : MvPolynomial (Fin m) ℝ) :
      Grothe.Janson.gaussE m (Q^2) = ∫ y, eval y Q ^ 2 ∂stdGaussian m := by
    change (∫ y, eval y (Q^2) ∂stdGaussian m) = _
    simp_rw [map_pow]
  have hB : (∫ y, realSlope (visibleIndex n) P y ^ 2 ∂stdGaussian m) =
      2 * Grothe.Janson.gaussE m ((pderiv (visibleIndex n) P)^2) := by
    rw [hs, integral_const_mul, Grothe.Janson.gaussE_apply]
    rfl
  rw [← hE, hB]
  linarith only [hv, hp]

end Grothe.LowerAnalytic.Seven

end
