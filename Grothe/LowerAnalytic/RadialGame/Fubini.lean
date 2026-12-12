import Grothe.LowerAnalytic.FibreIntegral
import Grothe.LowerAnalytic.WitnessCap
import Grothe.LowerAnalytic.RadialGame.Checker

/-!
# A radial estimate with a remote test

Condition first on the visible complex Gaussian. A quarter turn rotates
the visible polynomial and preserves the remote function. On each annulus we can use
either the unit second moment alone or both moments of the remote cubic.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory ProbabilityTheory Grothe.Lower

noncomputable section

variable {n : ℕ}

private lemma sq_int (v : L2G n) :
    Integrable (fun y ↦ ‖v y‖^2) (stdGaussian (n+n)) := by
  simpa only [hre_self] using integrable_hre v v

def center (n : ℕ) (a b : ℝ) : L2G (n+1) :=
  (a : ℂ) • zeta0 n + ((-b/2 : ℝ) : ℂ) • vL (n+1) 0

def vis (a b : ℝ) := Lf a (-b/2)

private lemma vis_norm (a b : ℝ) (z : ℂ) :
    R a b (‖z‖^2) = ‖vis a b z‖^2 := by
  rw [vis, Lf, norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs,
    Complex.normSq_eq_norm_sq]
  unfold R
  ring

private lemma vis_rot (a b : ℝ) (z : ℂ) :
    vis a b (Complex.I*z) = Complex.I*vis a b z := by
  simp [vis, Lf, map_mul, mul_assoc]

private lemma rot_mp :
    MeasurePreserving (fun z ↦ Complex.I*z) gaussC gaussC :=
  ⟨by fun_prop, map_rot_gaussC _ Complex.norm_I⟩

private lemma average {F : ℂ → ℝ} (hi : Integrable F gaussC) :
    Integrable (fun z ↦ (F z + F (Complex.I*z))/2) gaussC ∧
    (∫ z, (F z + F (Complex.I*z))/2 ∂gaussC) = ∫ z, F z ∂gaussC := by
  have hr : Integrable (fun z ↦ F (Complex.I*z)) gaussC :=
    rot_mp.integrable_comp_of_integrable hi
  refine ⟨(hi.add hr).div_const _, ?_⟩
  rw [integral_div, integral_add hi hr, integral_rot_gaussC _ Complex.norm_I F]
  ring

private lemma conditional {a b c : ℝ} {q : L2G n} (hq : ‖q‖ = 1)
    (hmoment : ∫ y, ‖q y‖ ∂stdGaussian (n+n) ≤ TiltPrice.meanCap)
    {F : (Fin (n+n) → ℝ) → ℂ → ℝ}
    (hi : ∀ᵐ z ∂gaussC, Integrable (fun y ↦ F y z) (stdGaussian (n+n)))
    (hf : ∀ᵐ z ∂gaussC, ∀ᵐ y ∂(stdGaussian (n+n)), ∃ h k, Phases h k ∧
      F y z = loss c (vis a b z) (q y) h k) :
    Priced a b c (fun z ↦ ((∫ y, F y z ∂stdGaussian (n+n)) +
      ∫ y, F y (Complex.I*z) ∂stdGaussian (n+n))/2) := by
  filter_upwards [hi, rot_mp.quasiMeasurePreserving.ae hi, hf,
    rot_mp.quasiMeasurePreserving.ae hf] with z hi₁ hi₂ hz hz'
  intro s d hs hr hd
  rw [vis_norm] at hr
  constructor
  · have hm : ∀ᵐ y ∂stdGaussian (n+n), (F y z + F y (Complex.I*z))/2 ≤
        base s d + rate c s d * ‖q y‖^2 := by
      filter_upwards [hz, hz'] with y hy hy'
      obtain ⟨h,k,hk,e⟩ := hy
      obtain ⟨h',k',hk',e'⟩ := hy'
      rw [e, e', vis_rot]
      exact quarter_turn hk hk' c _ _ hd hs hr
    have he := integral_mono_ae ((hi₁.add hi₂).div_const 2)
      ((integrable_const _).add ((sq_int q).const_mul _)) hm
    simp only [Pi.add_apply] at he
    rw [integral_div, integral_add hi₁ hi₂, integral_add (integrable_const _)
        ((sq_int q).const_mul _), integral_const_mul, ← norm_sq_eq_integral q, hq] at he
    simpa using he
  · intro hs0 hu
    have hm : ∀ᵐ y ∂stdGaussian (n+n), (F y z + F y (Complex.I*z))/2 ≤
        linearCost c s d * ‖q y‖ + squareCost c s d * ‖q y‖^2 := by
      filter_upwards [hz, hz'] with y hy hy'
      obtain ⟨h,k,hk,e⟩ := hy
      obtain ⟨h',k',hk',e'⟩ := hy'
      rw [e, e', vis_rot]
      exact quarter_turn_scaled hk hk' c _ _ hd hs0 hu hr
    have hiY := ((Lp.memLp q).integrable one_le_two).norm
    have he := integral_mono_ae ((hi₁.add hi₂).div_const 2)
      ((hiY.const_mul _).add ((sq_int q).const_mul _)) hm
    simp only [Pi.add_apply] at he
    rw [integral_div, integral_add hi₁ hi₂, integral_add (hiY.const_mul _)
        ((sq_int q).const_mul _), integral_const_mul, integral_const_mul,
        ← norm_sq_eq_integral q, hq, one_pow, mul_one] at he
    refine he.trans (add_le_add (mul_le_mul_of_nonneg_left hmoment ?_) le_rfl)
    unfold linearCost
    have : 0 ≤ 1-s := sub_nonneg.mpr hu
    positivity

/-- A unit remote cubic has first moment below √π/2 by Janson's inequality.
The rational majorant is used only for the scaled trials. -/
theorem remote_loss {h k : L2G (n+1)}
    (hf : h+k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : h-k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    {q : L2G n} (hq : ‖q‖ = 1) (hq3 : q ∈ H21 n)
    {a b c step : ℚ} (hb : 0 ≤ b) (hc : 0 < c) (hs : 0 ≤ step)
    (ds : List ℕ) (hh : ds.length * step ≤ 1024) :
    (c : ℝ)*(inner ℂ (T n 0 q) k).re - ‖h - center n a b‖^2 ≤
      (fee a b c step 0 ds : ℝ) := by
  let W := center n a b
  let V := T n 0 q
  let H := fun x ↦ (c : ℝ)*hre (V x) (k x) - ‖(h-W) x‖^2
  have hH : Integrable H (stdGaussian ((n+1)+(n+1))) :=
    ((integrable_hre V k).const_mul (c : ℝ)).sub (sq_int (h-W))
  have he : (c : ℝ)*(inner ℂ V k).re - ‖h-W‖^2 =
      ∫ x, H x ∂stdGaussian ((n+1)+(n+1)) := by
    unfold H
    rw [integral_sub ((integrable_hre V k).const_mul _) (sq_int (h-W)), integral_const_mul,
      re_inner_eq_integral, norm_sq_eq_integral]
  have hp : ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), Phases (h x) (k x) ∧
      V x = tensorFn n (fibreB 0) q x ∧ W x = Lfun n a (-(b : ℝ)/2) x ∧
      (h-W) x = h x - W x := by
    change ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), ‖(h+k) x‖ = 1 at hf
    change ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), ‖(h-k) x‖ = 1 at hg
    filter_upwards [hf,hg,Lp.coeFn_add h k,Lp.coeFn_sub h k,
      T_ae 0 q (Filter.EventuallyEq.rfl), Lvec_ae (n := n) a (-(b : ℝ)/2),
      Lp.coeFn_sub h W] with x hx hy hadd hsub hv hw hdiff
    rw [hadd, Pi.add_apply] at hx
    rw [hsub, Pi.sub_apply] at hy
    exact ⟨phases_of_norm hx hy, hv, hw, hdiff⟩
  have mp := (measurePreserving_split2 (n := n)).symm split2
  have hI : Integrable (fun p ↦ H (split2.symm p)) (μS n) :=
    mp.integrable_comp_of_integrable hH
  let F := fun y z ↦ H (joinR z y)
  have he' : ∀ᵐ z ∂gaussC, ∀ᵐ y ∂stdGaussian (n+n), ∃ u v, Phases u v ∧
      F y z = loss c (vis a b z) (q y) u v := by
    have hm : MeasurePreserving Prod.swap (gaussC.prod (stdGaussian (n+n))) (μS n) :=
      Measure.measurePreserving_swap
    have hp' := Measure.ae_ae_of_ae_prod ((mp.comp hm).quasiMeasurePreserving.ae hp)
    filter_upwards [hp'] with z hz
    filter_upwards [hz] with y hy
    obtain ⟨hph,hv,hw,hd⟩ := hy
    refine ⟨h (joinR z y),k (joinR z y), hph, ?_⟩
    change V (joinR z y) = tensorFn n (fibreB 0) q (joinR z y) at hv
    change W (joinR z y) = Lfun n a (-(b : ℝ)/2) (joinR z y) at hw
    change (h-W) (joinR z y) = h (joinR z y) - W (joinR z y) at hd
    unfold F H loss
    rw [hd,hw,hv,Lfun_joinR,tensorFn_joinR]
    simp only [fibreB, Matrix.cons_val_zero, Fin.isValue, mul_one]
    rfl
  have ha := average hI.integral_prod_right
  rw [he, ← mp.integral_comp' H, integral_prod_symm _ hI, ← ha.2]
  have hmoment : ∫ y, ‖q y‖ ∂stdGaussian (n+n) ≤ TiltPrice.meanCap := by
    exact (integral_norm_H21_lt_sqrt_pi_div_two_unit n hq3 hq).le.trans
      TiltPrice.sqrt_pi_div_two_le_meanCap
  exact integral_le_fee hb hc hs (conditional hq hmoment hI.prod_left_ae he') ha.1 ds hh

end
end Grothe.LowerAnalytic.RadialGame
