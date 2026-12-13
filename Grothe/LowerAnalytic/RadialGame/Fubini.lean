import Grothe.LowerAnalytic.RowGaussian
import Mathlib.Analysis.Real.Pi.Bounds
import Grothe.LowerAnalytic.FibreIntegral
import Grothe.LowerAnalytic.WitnessCap
import Grothe.LowerAnalytic.RadialGame.Checker

/-!
# A radial estimate with a remote test

Condition first on the visible complex Gaussian. A quarter turn rotates
the visible polynomial and preserves the remote function. On each annulus we can use
the unit second moment alone or the first moments of two real projections as well.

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

/-- Real Janson applied after an arbitrary complex rotation. Each real
projection has variance one half, so its first absolute moment is at most 1/√π. -/
private theorem axis_moment {q : L2G n} (hq : ‖q‖ = 1) (hq3 : q ∈ H21 n)
    (U : ℂ) (hU : ‖U‖ = 1) :
    Integrable (fun y ↦ |dot U (q y)|) (stdGaussian (n+n)) ∧
    ∫ y, |dot U (q y)| ∂stdGaussian (n+n) ≤ (56419 : ℝ)/100000 := by
  let v := (starRingEnd ℂ U) • q
  have hv : ‖v‖ = 1 := by simp [v, norm_smul, hq, hU]
  have hv3 : v ∈ H21 n := (H21 n).smul_mem _ hq3
  have eq : (fun y ↦ |dot U (q y)|) =ᵐ[stdGaussian (n+n)] fun y ↦ |(v y).re| := by
    filter_upwards [Lp.coeFn_smul (starRingEnd ℂ U) q] with y hy
    simp only [v,hy, Pi.smul_apply, smul_eq_mul, dot]
  refine ⟨((Lp.memLp v).integrable one_le_two).re.abs.congr eq.symm, ?_⟩
  rw [integral_congr_ae eq]
  obtain ⟨A,B,hA,_,hAA,he⟩ := law_of_unit_H21 n hv3 hv
  have hm := hA.abs_first_moment_le_sqrt_two_div_pi
  have hAA' : gaussE (n+n) (A*A) = 1/2 := by
    rw [gaussE_apply, ← hAA]
    exact integral_congr_ae (Filter.Eventually.of_forall fun _ ↦ by simp only [map_mul,sq])
  rw [hAA'] at hm
  refine le_trans (le_of_eq (integral_congr_ae (he.mono fun y hy ↦ ?_))) (hm.trans ?_)
  · simp only at hy ⊢
    rw [hy]
  · apply le_of_sq_le_sq _ (by norm_num)
    rw [mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt (by norm_num), div_mul_eq_mul_div,
      div_le_iff₀ Real.pi_pos]
    linarith only [Real.pi_gt_d20]

private lemma conditional {a b c : ℝ} {q : L2G n} (hq : ‖q‖ = 1)
    (hq3 : q ∈ H21 n)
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
    have hpos : 0 < ‖vis a b z‖ := by
      by_contra! h
      rw [le_antisymm h (norm_nonneg _), zero_pow (by decide)] at hr
      exact hs0.not_ge hr
    let U : ℂ := ((‖vis a b z‖⁻¹ : ℝ) : ℂ) * vis a b z
    have hU : ‖U‖ = 1 := by
      unfold U
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hpos),
        inv_mul_cancel₀ hpos.ne']
    have hw : (‖vis a b z‖ : ℂ)*U = vis a b z := by
      unfold U
      rw [← mul_assoc, ← Complex.ofReal_mul, mul_inv_cancel₀ hpos.ne', Complex.ofReal_one, one_mul]
    have hm : ∀ᵐ y ∂stdGaussian (n+n), (F y z + F y (Complex.I*z))/2 ≤
        linearCost c s d * ((|dot U (q y)| + |dot (Complex.I*U) (q y)|)/2) +
          squareCost c s d * ‖q y‖^2 := by
      filter_upwards [hz, hz'] with y hy hy'
      obtain ⟨h,k,hk,e⟩ := hy
      obtain ⟨h',k',hk',e'⟩ := hy'
      rw [e, e', vis_rot]
      have h := quarter_turn_scaled hk hk' c U (q y) hU hd hs0 hu hr
      rwa [hw] at h
    obtain ⟨i₀,m₀⟩ := axis_moment hq hq3 U hU
    obtain ⟨i₁,m₁⟩ := axis_moment hq hq3 (Complex.I*U) (by rw [norm_mul, Complex.norm_I, hU, mul_one])
    have hiY : Integrable (fun y ↦ (|dot U (q y)| + |dot (Complex.I*U) (q y)|)/2)
        (stdGaussian (n+n)) := (i₀.add i₁).div_const 2
    have hmoment : ∫ y, (|dot U (q y)| + |dot (Complex.I*U) (q y)|)/2 ∂stdGaussian (n+n) ≤
        (56419 : ℝ)/100000 := by
      rw [integral_div, integral_add i₀ i₁]
      linarith only [m₀,m₁]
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

/-- Integrate the better available price on each annulus. -/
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
  exact integral_le_fee hb hc hs (conditional hq hq3 hI.prod_left_ae he') ha.1 ds hh

end
end Grothe.LowerAnalytic.RadialGame
