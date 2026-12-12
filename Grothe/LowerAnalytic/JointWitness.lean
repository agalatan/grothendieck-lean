-- Grothe/LowerAnalytic/JointWitness.lean
import Grothe.Lower.JointLow
import Grothe.LowerAnalytic.JointFrame
import Grothe.LowerAnalytic.BufferedCubicRadius
import Grothe.LowerAnalytic.Mixed.Directions
import Grothe.LowerAnalytic.Mixed.Pair

/-!
# Low band for the mixed witness P − .7771536 Q + .0649264 S

Identify the two real coefficients in the frame with the orthonormal
quintic directions. The clipped inequality applies to the whole cubic
projection. The displaced trial is needed on just one closed rectangle.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Grothe.Lower Grothe.Lower.Joint
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.Joint

variable {n : ℕ}

private theorem choose_direction (hn : 0 < n) {p : L2G n} (hp : p ∈ H21 n) :
    ∃ Y ∈ H21 n, ‖Y‖ = 1 ∧ p = (‖p‖ : ℂ) • Y := by
  have unit (v : L2G n) (hv : ‖v‖ ≠ 0) : ‖((‖v‖ : ℂ)⁻¹) • v‖ = 1 := by
    rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm, inv_mul_cancel₀ hv]
  by_cases h : ‖p‖ = 0
  · let i : Fin n := ⟨0,hn⟩
    have hv : ‖vL n i‖ ≠ 0 := by
      intro hz
      have hh := norm_vL_sq n i
      rw [hz] at hh
      norm_num at hh
    exact ⟨_, (H21 n).smul_mem _ (vL_mem_H21 n i), unit _ hv, by
      rw [h, Complex.ofReal_zero, zero_smul]; exact norm_eq_zero.mp h⟩
  · refine ⟨_, (H21 n).smul_mem _ hp, unit _ h, ?_⟩
    rw [smul_smul, mul_inv_cancel₀ (by exact_mod_cast h : (‖p‖ : ℂ) ≠ 0), one_smul]

variable {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
  (hfm : Measurable ft) (hgm : Measurable gt)
  (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1)

noncomputable def projected (f g : L2G (n+1)) (Y : L2G n) : Point :=
  frame hfm hgm hfb hgb f g Y (‖ShOf (n+1) f g‖^2) (‖SkOf (n+1) f g‖^2)

theorem feasible {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hfa : ⇑f =ᵐ[stdGaussian ((n+1)+(n+1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n+1)+(n+1))] gt)
    {Y : L2G n} (hY : Y ∈ H21 n) (h1 : ‖Y‖ = 1) :
    Feasible (projected hfm hgm hfb hgb f g Y) := by
  let k := kOf (n+1) f g
  have ht := fun j v => inner_T_left (measurable_kt hfm hgm) (norm_kt_le hfb hgb)
    j v k (kOf_ae f g hfa hga)
  have he (v : L2G n) : inner ℂ Y ((H21 n).starProjection v) = inner ℂ Y v := by
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.mpr hY]
  have hx : (inner ℂ Y (X2e hfm hgm hfb hgb)).re = (inner ℂ (dirA Y) k).re := by
    rw [dirA, ht, X2e, he]
  have hy : (inner ℂ Y (X3e hfm hgm hfb hgb)).re = (inner ℂ (dirB Y) k).re := by
    rw [dirB, ht, X3e, he, ← Complex.conj_re (inner ℂ Y _), ← inner_conjL_conjL, conjL_conjL]
  have hdir : (projected hfm hgm hfb hgb f g Y).directions ≤
      ‖inner ℂ (dirA Y) k‖^2 + ‖inner ℂ (dirB Y) k‖^2 := by
    have hs (z : ℂ) : z.re^2 ≤ ‖z‖^2 := by
      simpa only [sq_abs] using pow_le_pow_left₀ (abs_nonneg _) (Complex.abs_re_le_norm z) 2
    simp only [Point.directions, projected, frame, hx, hy]
    exact add_le_add (hs _) (hs _)
  have hA := dirA_mem_H32 hY
  have hB := dirB_mem_H32 hY
  have h₁ := (norm_dirA Y).trans h1
  have h₂ := (norm_dirB Y).trans h1
  have h₁₂ := inner_dirA_dirB Y
  refine ⟨sq_nonneg _, ?_, ?_, hdir.trans (sq_inner_le_H32 hA hB h₁ h₂ h₁₂ k),
    hdir.trans (sq_inner_le_sub_H21 hA hB h₁ h₂ h₁₂ k),
    clipped_projection_mass _ _ (norm_kOf_le _ hf hg)⟩
  · have h := normSq_inner_le_normSq_starProjection (H21 (n+1)) (hOf (n+1) f g)
      (vL (n+1) 0) (vL_mem_H21 _ _)
    rw [norm_vL_sq] at h
    have hh := (pow_le_pow_left₀ (abs_nonneg _) (Complex.abs_re_le_norm _) 2).trans h
    rw [sq_abs] at hh
    exact hh
  · change ‖ShOf (n+1) f g‖^2 ≤ 1 - ‖kOf (n+1) f g‖^2 - tOf (n+1) f g ^ 2 - ‖QhOf (n+1) f g‖^2
    unfold ShOf tOf QhOf
    linarith only [normSq_H32_le (n+1) (hOf (n+1) f g), normSq_hOf_add_normSq_kOf _ hf hg]

set_option maxHeartbeats 800000 in
/-- In the aligned frame, the only external estimates are the existing
node caps and the displaced quintic trial on [.666,.69] × [.42,.58]. -/
theorem low_mixed (hn : 0 < n) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hfa : ⇑f =ᵐ[stdGaussian ((n+1)+(n+1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n+1)+(n+1))] gt)
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (hl : 330/1000 ≤ tOf (n+1) f g) (hh : tOf (n+1) f g ≤ 690/1000)
    (he : 666/1000 < tOf (n+1) f g → 420/1000 ≤ ‖pres hfm hgm hfb hgb‖ →
      ‖pres hfm hgm hfb hgb‖ ≤ 580/1000 →
      MVOf (n+1) (4/5) (1364/10000) f g ≤ 7127/10000 + (690/1000-tOf (n+1) f g) *
        (2*(733/1000 + (15/100)*(1464/10000)) - tOf (n+1) f g - 690/1000) +
        (4/5)*(‖pres hfm hgm hfb hgb‖ - 5031/10000)^2) :
    MVOf (n+1) (7771536/10000000) (649264/10000000) f g < 712933629/1000000000 := by
  obtain ⟨Y,hY,h1,hu⟩ := choose_direction hn (pres_mem hfm hgm hfb hgb)
  have hv := feasible hfm hgm hfb hgb hf hg hfa hga hY h1
  have hp := planes hfm hgm hfb hgb hcaps hf hg hfa hga hP hY h1 hu
    (‖ShOf (n+1) f g‖^2) (‖SkOf (n+1) f g‖^2)
  have hr : tOf (n+1) f g ^ 2 + ‖pres hfm hgm hfb hgb‖ ^ 2 ≤ (radiusSq : ℝ) := by
    norm_num [radiusSq]
    linarith only [Real.pi_lt_d20,
      pres_sq_add_tOf_sq_le_pi_div_four hfm hgm hfb hgb f g hfa hga hP]
  have hd : Displaced (projected hfm hgm hfb hgb f g Y) := by
    intro ht ha hb
    have h := he ht ha hb
    rw [MVOf_eq] at h
    simpa only [Point.value, projected, frame, rate, fifth, Rat.cast_mul, Rat.cast_add,
      Rat.cast_sub, Rat.cast_div, Rat.cast_ofNat, Rat.cast_one, sub_self, zero_mul,
      zero_add, one_mul] using h
  have h := low hv hp hd hr hl hh (norm_nonneg _)
  rw [MVOf_eq]
  norm_num [Point.value, projected, frame, weight, rate, fifth, cap] at h ⊢
  exact h

end Grothe.LowerAnalytic.Joint
