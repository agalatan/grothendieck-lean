-- Grothe/LowerAnalytic/QuinticSupport.lean
import Grothe.LowerAnalytic.QuinticPrice
import Grothe.LowerAnalytic.RowGaussian

/-!
# A common fifth-order coefficient for the displaced estimates

Pair the residual of the normalized quintic with the actual half-sum.
The L¹ bound applies on each visible fibre before averaging the rest.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.Quintic
noncomputable section

def E₅ (z : ℂ) : ℂ := z * (((‖z‖^4-6*‖z‖^2+6)/√12 : ℝ) : ℂ)

theorem deviation (z : ℂ) : ‖E₅ z - Lf (3/4) (-1/4) z‖ ≤ envelope z := by
  have he : E₅ z - Lf (3/4) (-1/4) z = z * (residual (‖z‖^2) : ℂ) := by
    unfold E₅ Lf residual
    rw [Complex.normSq_eq_norm_sq]
    push_cast
    ring
  rw [he, norm_mul, Complex.norm_real, Real.norm_eq_abs]
  exact dominates z

variable {n : ℕ} (ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ)

/-- Visible coefficient in the first-coordinate frame. -/
def W : ℝ := (∫ y, ∫ z, conj (E₅ z) * ((ft (joinR z y) + gt (joinR z y))/2)
  ∂gaussC ∂stdGaussian (n+n)).re

private def diff (y : Fin (n+n) → ℝ) (z : ℂ) : ℂ :=
  conj (E₅ z - Lf (3/4) (-1/4) z) * ((ft (joinR z y) + gt (joinR z y))/2)

variable {ft gt} (hf : Measurable ft) (hg : Measurable gt)
    (hf₁ : ∀ x, ‖ft x‖ ≤ 1) (hg₁ : ∀ x, ‖gt x‖ ≤ 1)

include hf hg in
private theorem meas_diff : Measurable fun p : (Fin (n+n) → ℝ) × ℂ => diff ft gt p.1 p.2 := by
  have hj : Measurable fun p : (Fin (n+n) → ℝ) × ℂ => joinR p.2 p.1 :=
    split2.symm.measurable.comp (measurable_fst.prodMk measurable_snd)
  have he : Continuous E₅ := by unfold E₅; fun_prop
  exact (((Complex.continuous_conj.comp (he.sub (continuous_Lf _ _))).measurable.comp
    measurable_snd).mul (((hf.comp hj).add (hg.comp hj)).div_const _))

include hf₁ hg₁ in
private theorem le_diff (y : Fin (n+n) → ℝ) (z : ℂ) : ‖diff ft gt y z‖ ≤ envelope z := by
  rw [diff, norm_mul, Complex.norm_conj]
  exact (mul_le_of_le_one_right (norm_nonneg _) (norm_ht_le hf₁ hg₁ _)).trans (deviation _)

include hf hg hf₁ hg₁ in
theorem split_bound :
    (∫ y, Lsec (3/4) (-1/4) (ft := ft) (gt := gt) y ∂stdGaussian (n+n)).re -
      71021572/10^8 ≤ W ft gt := by
  have hm := meas_diff hf hg
  have hid (y : Fin (n+n) → ℝ) : Integrable (diff ft gt y) gaussC := by
    refine price.1.mono' ?_ (Filter.Eventually.of_forall (le_diff hf₁ hg₁ y))
    exact (hm.comp (measurable_const.prodMk measurable_id)).aestronglyMeasurable
  let D (y : Fin (n+n) → ℝ) := ∫ z, diff ft gt y z ∂gaussC
  have hd (y) : ‖D y‖ ≤ 71021572/10^8 := (norm_integral_le_integral_norm _).trans
    ((integral_mono (hid y).norm price.1 (le_diff hf₁ hg₁ y)).trans price.2.le)
  have hi : Integrable D (stdGaussian (n+n)) := by
    exact (integrable_const _).mono' hm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
      (Filter.Eventually.of_forall hd)
  have hs : W ft gt =
      (∫ y, Lsec (3/4) (-1/4) (ft := ft) (gt := gt) y ∂stdGaussian (n+n)).re +
      (∫ y, D y ∂stdGaussian (n+n)).re := by
    rw [← Complex.add_re, ← integral_add (integrable_Lsec _ _ hf hg hf₁ hg₁) hi]
    unfold W
    congr 1
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun y => ?_
    have il : Integrable (fun z => conj (Lf (3/4) (-1/4) z) *
        ((ft (joinR z y) + gt (joinR z y))/2)) gaussC := by
      refine (integrable_Lf (3/4) (-1/4)).norm.mono' ?_ (Filter.Eventually.of_forall fun z => ?_)
      · exact ((Complex.continuous_conj.comp (continuous_Lf _ _)).measurable.mul
          (((hf.comp (measurable_joinR_left y)).add (hg.comp (measurable_joinR_left y))).div_const
            _)).aestronglyMeasurable
      · rw [norm_mul, Complex.norm_conj]
        exact mul_le_of_le_one_right (norm_nonneg _) (norm_ht_le hf₁ hg₁ _)
    unfold Lsec D
    dsimp only
    rw [← integral_add il (hid y)]
    apply integral_congr_ae
    refine Filter.Eventually.of_forall fun z => ?_
    simp only [diff,map_sub]
    ring
  have hD : ‖∫ y, D y ∂stdGaussian (n+n)‖ ≤ 71021572/10^8 := by
    refine (norm_integral_le_integral_norm _).trans ?_
    simpa using integral_mono hi.norm (integrable_const _) hd
  rw [hs]
  linarith only [(abs_le.mp ((Complex.abs_re_le_norm _).trans hD)).1]

include hf hg hf₁ hg₁ in
theorem lower {f g : L2G (n+1)}
    (hfa : ⇑f =ᵐ[stdGaussian ((n+1)+(n+1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n+1)+(n+1))] gt)
    (hp : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n) :
    3/4*tOf (n+1) f g - 1/4*(inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re -
      71021572/10^8 ≤ W ft gt := by
  have hz : (inner ℂ (zeta0 n) (hOf (n+1) f g)).re = tOf (n+1) f g := by
    have heq : inner ℂ (zeta0 n) ((H10 (n+1)).starProjection (hOf (n+1) f g)) =
        inner ℂ (zeta0 n) (hOf (n+1) f g) := by
      rw [← Submodule.inner_starProjection_left_eq_right,
        Submodule.starProjection_eq_self_iff.2 zeta0_mem]
    rw [← heq, hp, inner_smul_right, Complex.re_ofReal_mul, re_inner_self, norm_zeta0]
    ring
  have h := split_bound hf hg hf₁ hg₁
  have hs := inner_L_split (3/4) (-1/4) (hOf (n+1) f g) (hOf_ae f g hfa hga)
  unfold Lsec at h
  rw [← hs, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
    Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul, hz] at h
  linarith only [h]

end
end Grothe.LowerAnalytic.Quintic
