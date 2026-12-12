import Grothe.LowerAnalytic.HalfTiltRemote
import Grothe.LowerAnalytic.RadialGame.Fubini

/-!
# Energy of the half-difference

Test against the normalized projection onto the remote cubic space.
This yields a plane in the visible amplitude, the visible cubic pairing,
and the remote norm. In particular it uses the same cubic pairing as the
identity-tail and fixed-radius tests.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory ProbabilityTheory Grothe.Lower HalfTilt

noncomputable section

variable {n : ℕ}

private lemma remote_direction (hn : 0 < n) (k : L2G (n+1)) :
    ∃ q ∈ H21 n, ‖q‖ = 1 ∧ (inner ℂ (T n 0 q) k).re = ‖(remote n).starProjection k‖ := by
  let p := (remote n).starProjection k
  have hp : p ∈ remote n := (remote n).starProjection_apply_mem _
  have aux : ∃ v ∈ remote n, ‖v‖ = 1 ∧ (inner ℂ v p).re = ‖p‖ := by
    by_cases hz : p = 0
    · obtain ⟨v,hv,h1⟩ := remote_unit hn
      exact ⟨v,hv,h1,by simp [hz]⟩
    have hpos := norm_pos_iff.mpr hz
    refine ⟨(‖p‖ : ℂ)⁻¹ • p, (remote n).smul_mem _ hp, ?_, ?_⟩
    · rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm,
        inv_mul_cancel₀ hpos.ne']
    · rw [inner_smul_left, map_inv₀, Complex.conj_ofReal, ← Complex.ofReal_inv,
        Complex.re_ofReal_mul, re_inner_self]
      field_simp
  obtain ⟨v,hv,h1,hip⟩ := aux
  have he : inner ℂ v p = inner ℂ v k := by
    unfold p
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.2 hv]
  rw [he] at hip
  obtain ⟨q,hq3,rfl⟩ := Submodule.mem_map.mp hv
  refine ⟨q, hq3, ?_, hip⟩
  rwa [← Real.sqrt_sq (norm_nonneg (T n 0 q)), ← re_inner_self, inner_T, ite_eq_left rfl,
    mul_one, re_inner_self, Real.sqrt_sq (norm_nonneg _)] at h1

private lemma center_sq (a b : ℝ) :
    ‖center n a b‖^2 = a^2 + b^2/2 := by
  have ho : inner ℂ (zeta0 n) (vL (n+1) 0) = 0 :=
    (H21_le_orthogonal (n+1) (vL_mem_H21 _ _)) _ zeta0_mem
  unfold center
  rw [sq, norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero (𝕜 := ℂ)]
  · rw [← sq, ← sq, norm_smul, norm_smul, mul_pow, mul_pow, norm_vL_sq, norm_zeta0,
      Complex.norm_real, Real.norm_eq_abs, sq_abs, Complex.norm_real, Real.norm_eq_abs, sq_abs]
    ring
  · rw [inner_smul_left, inner_smul_right, ho, mul_zero, mul_zero]

/-- A supporting plane, valid simultaneously for every certified radial price. -/
theorem energy_le (hn : 0 < n) {h k : L2G (n+1)}
    (hf : h+k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : h-k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (h1 : ‖h‖^2 + ‖k‖^2 = 1)
    {a b c step g : ℚ} (hb : 0 ≤ b) (hc : 0 < c) (hs : 0 ≤ step)
    (ds : List ℕ) (hh : ds.length * step ≤ 1024) (hfee : fee a b c step 0 ds ≤ g) :
    ‖k‖^2 ≤ (↑(1+a^2+b^2/2+g : ℚ) : ℝ) - 2*a*(inner ℂ (zeta0 n) h).re +
      b*(inner ℂ (vL (n+1) 0) h).re - c*‖(remote n).starProjection k‖ := by
  obtain ⟨q,hq3,hq,hv⟩ := remote_direction hn k
  have hm := (remote_loss hf hg hq hq3 hb hc hs ds hh).trans (Rat.cast_le.mpr hfee)
  rw [hv, norm_sub_rev, norm_sub_sq (𝕜 := ℂ), center_sq] at hm
  have he : (inner ℂ (center n a b) h).re =
      a*(inner ℂ (zeta0 n) h).re + (-(b : ℝ)/2)*(inner ℂ (vL (n+1) 0) h).re := by
    rw [center, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
      Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul]
  change _ - ((a : ℝ)^2 + (b : ℝ)^2/2 - 2*(inner ℂ (center n a b) h).re + ‖h‖^2) ≤ _ at hm
  rw [he] at hm
  push_cast
  linarith only [hm, h1]

end
end Grothe.LowerAnalytic.RadialGame
