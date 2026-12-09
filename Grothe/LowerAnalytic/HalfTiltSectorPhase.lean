import Grothe.LowerAnalytic.HalfTiltReflect

/-!
# Reflection bounds for the even first variation

The sum of two unit directions lies in the disk of radius one about
the direction of any positive linear combination of them. Applying
this to opposite points of the visible Gaussian saves one copy of
the even perturbation, at the cost of only its constant coefficient.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

private def ray (p : ℂ) : ℂ := p / (‖p‖ : ℂ)

private theorem norm_ray {p : ℂ} (h : p ≠ 0) : ‖ray p‖ = 1 := by
  rw [ray, norm_div, Complex.norm_real, Real.norm_eq_abs, abs_norm, div_self (norm_ne_zero_iff.mpr h)]

private theorem ray_scale (p : ℂ) : (‖p‖ : ℂ) * ray p = p := by
  by_cases hp : p = 0
  · simp [hp]
  exact mul_div_cancel₀ _ (Complex.ofReal_ne_zero.mpr (norm_ne_zero_iff.mpr hp))

private theorem ray_pair (p k : ℂ) : hre (ray p) k = hre p k / ‖p‖ := by
  rw [ray, hre, map_div₀, Complex.conj_ofReal, div_mul_eq_mul_div, Complex.div_ofReal_re]
  rfl

private theorem lin_pair (x y k : ℂ) (r s : ℝ) :
    hre ((r : ℂ)*x + (s : ℂ)*y) k = r * hre x k + s * hre y k := by
  simp only [hre_eq, Complex.add_re, Complex.add_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
  ring

private theorem pair_norm (x y : ℂ) :
    ‖x - y‖^2 = ‖x‖^2 + ‖y‖^2 - 2*hre y x := by
  simp only [hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.sub_re, Complex.sub_im]
  ring

private theorem pair_sum_eq {x y : ℂ} (h : ‖x‖ = ‖y‖) :
    2 * hre x (x+y) = ‖x+y‖^2 := by
  have he := congrArg (· ^ 2) h
  simp only [hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im] at he ⊢
  linarith only [he]

private theorem disk (p r : ℂ) : ‖ray p + ray r - ray (p+r)‖ ≤ 1 := by
  by_cases hp : p = 0
  · simp [hp, ray]
  by_cases hr : r = 0
  · simp [hr, ray]
  by_cases h : p+r = 0
  · have he : r = -p := by linear_combination h
    simp [he, ray, neg_div]
  have hw := norm_ray h
  have hu := (norm_ray hp).trans (norm_ray hr).symm
  have huv := pair_sum_eq hu
  have hvu := pair_sum_eq hu.symm
  rw [add_comm (ray r)] at hvu
  let k := ray p + ray r
  have hn : ‖k‖^2 ≤ 2 * hre (ray (p+r)) k := by
    apply le_of_mul_le_mul_left _ (norm_pos_iff.mpr h)
    refine (mul_le_mul_of_nonneg_right (norm_add_le p r) (sq_nonneg ‖k‖)).trans_eq ?_
    have he := lin_pair (ray p) (ray r) k ‖p‖ ‖r‖
    rw [ray_scale, ray_scale] at he
    rw [ray_pair, mul_left_comm, mul_div_cancel₀ _ (norm_ne_zero_iff.mpr h), he]
    dsimp only [k]
    linear_combination -‖p‖ * huv - ‖r‖ * hvu
  apply le_of_sq_le_sq _ (by norm_num)
  rw [pair_norm, hw]
  linarith only [hn]

/-- Reflection about a translation leaves at most one unit of phase error.
The normalized pairings take the value zero where the denominator vanishes. -/
theorem reflected_pair_lower (q l k : ℂ) :
    hre q k / ‖q‖ - ‖k‖ ≤
      hre (l+q) k / ‖l+q‖ + hre (-l+q) k / ‖-l+q‖ := by
  have hh := disk (l+q) (-l+q)
  rw [show l+q+(-l+q) = 2*q by ring,
    show ray (2*q) = ray q by
      unfold ray
      rw [norm_mul, Complex.norm_ofNat, Complex.ofReal_mul, Complex.ofReal_ofNat]
      exact mul_div_mul_left _ _ (by norm_num)] at hh
  have hb := (abs_hre_le _ k).trans (mul_le_mul_of_nonneg_right hh (norm_nonneg k))
  rw [one_mul, hre, map_sub, map_add, sub_mul, add_mul, Complex.sub_re, Complex.add_re] at hb
  rw [← ray_pair, ← ray_pair, ← ray_pair]
  unfold hre
  linarith only [(abs_le.mp hb).1]

theorem expansion_mean (c : Fin 6 → ℂ) : (∫ z, expansion c z ∂gaussC) = c 0 := by
  have he (j : Fin 6) : (∫ z, fibreB j z ∂gaussC) = if 0 = j then 1 else 0 := by
    have hg := fibreGram_eq 0 j
    simp only [fibreGram, show fibreB 0 = fun _ ↦ 1 from rfl, map_one, one_mul] at hg
    exact hg
  unfold expansion
  rw [integral_finsetSum _ (fun j _ ↦ (integrable_fibreB j).const_mul (c j))]
  simp only [integral_const_mul, he, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq,
    Finset.mem_univ, ite_true]

/-- Reflection controls the entire even response by its constant mode and
one copy of the expected norm. -/
theorem variation_reflection (a : TiltRow) (d : Fin 6 → ℂ) :
    hre (d 0) (evenLinear a d / 2) / ‖d 0‖ -
      (∫ z, ‖expansion (evenCoeffs a d) z‖ ∂gaussC) ≤
        2 * variation a (d 0) (d 1) (d 2) := by
  let k := expansion (evenCoeffs a d)
  let x := Lf a.l a.β
  let q := d 0
  have hk : Integrable k gaussC := expansion_int _
  have hx : Integrable x gaussC := integrable_Lf _ _
  have he (z : ℂ) : k z =
      d 1 * fibreB 1 z + d 2 * fibreB 2 z + evenLinear a d / 2 := by
    simp [k, expansion, evenCoeffs, Fin.sum_univ_six, show fibreB 0 z = 1 from rfl]
    ring
  let v (z : ℂ) := hre (x z + q) (k z) / ‖x z + q‖
  let w (z : ℂ) := hre (-x z + q) (k z) / ‖-x z + q‖
  have hv : Integrable v gaussC := normalized_int (hx.add (integrable_const q)) hk
  have hw : Integrable w gaussC := normalized_int (hx.neg.add (integrable_const q)) hk
  have hwv : (∫ z, w z ∂gaussC) = ∫ z, v z ∂gaussC := by
    rw [← integral_rot_gaussC (-1) (by simp) v]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    have hx' : x (-z) = -x z := by simp [x, Lf]
    have hk' : k (-z) = k z := by simp [he, fibreB, fB1, fB2]
    simp only [v, w, neg_one_mul, hx', hk']
  have hv' : (∫ z, v z ∂gaussC) = variation a q (d 1) (d 2) := by
    simp only [v, he, variation, evenLinear, x]
  have hq := (hk.const_mul (conj q)).re.div_const ‖q‖
  have h := integral_mono (hq.sub hk.norm) (hv.add hw)
    (fun z ↦ reflected_pair_lower q (x z) (k z))
  rw [integral_sub' hq hk.norm, integral_add' hv hw, hwv, hv', integral_div,
    integral_re (hk.const_mul (conj q)), integral_const_mul, show (∫ z, k z ∂gaussC) =
      evenLinear a d / 2 from expansion_mean (evenCoeffs a d), ← two_mul] at h
  exact h

end

end Grothe.LowerAnalytic.HalfTilt
