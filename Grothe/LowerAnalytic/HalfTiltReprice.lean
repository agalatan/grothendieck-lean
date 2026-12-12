import Grothe.LowerAnalytic.HalfTiltSchur
import Grothe.LowerAnalytic.RowGaussian
import Grothe.LowerAnalytic.ThirdChaosBridge

/-!
# Supporting planes for the fourth Gaussian row

Normalize the remote cubic, use its sharp first moment bound, and
charge the change using the positive semidefinite discounted matrix.
For a zero test vector use the first node of row 4 directly.

Agent-ID: codex-4db8, #1245 and #1373. Generalized by codex-c71e, #1309.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt

variable {n : ℕ}

private theorem choose_node (a : TiltPrice) {Ψ : ℝ → ℝ}
    (hc : CapsHold (fun s => Ψ s - capPad) row04.nodeList row04.smax)
    (hi : ∀ q : L2G n, Integrable (fun y => Ψ ‖q y‖) (stdGaussian (n+n)))
    {p : L2G n} (hp : p ∈ H21 n) (hτ : 0 < ‖p‖) :
    ∃ q ∈ H21 n, (∫ y, Ψ ‖q y‖ ∂(stdGaussian (n+n))) ≤
      (a.intercept : ℝ) - 2 * a.radius * ‖p‖ + 2 * (inner ℂ q p).re -
        TiltPrice.discount * ‖q‖^2 + capPad := by
  let u := ((‖p‖ : ℂ)⁻¹) • p
  have hu : u ∈ H21 n := (H21 n).smul_mem _ hp
  have h1 : ‖u‖ = 1 := by
    unfold u
    rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs,
      abs_norm, inv_mul_cancel₀ hτ.ne']
  obtain ⟨A,B,hA,hcirc,hAA,hrep⟩ := law_of_unit_H21 n hu h1
  have hm := gaussian_moments A B hA hAA hcirc
  have hs := steinCut_of_inputs _ hm (gaussian_gramInputs A B hA hAA hcirc)
  have heq : ∀ᵐ y ∂(stdGaussian (n+n)), ‖u y‖ = √(eval y (radU A B)) := by
    filter_upwards [hrep] with y hy
    rw [hy, ← Real.sqrt_sq (norm_nonneg _), Complex.sq_norm, Complex.normSq_mk, radU]
    simp only [map_add, map_mul]
  have hmean : ∫ y, √(eval y (radU A B)) ∂(stdGaussian (n+n)) ≤ TiltPrice.meanCap := by
    have hp : √Real.pi < 2 * (TiltPrice.meanCap : ℝ) :=
      (Real.sqrt_lt' (by norm_num [TiltPrice.meanCap])).mpr (by
        norm_num [TiltPrice.meanCap]
        linarith only [Real.pi_lt_d20])
    linarith only [hp, first_moment_lt_sqrt_pi_div_two_unit A B hA hAA hcirc]
  obtain ⟨hσ, hb⟩ := a.node hm hs hmean hc
  let σ : ℝ := a.radius
  let q := (σ : ℂ) • u
  have hq : ‖q‖ = σ := by
    unfold q
    rw [norm_smul, h1, mul_one, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hσ]
  have hip : (inner ℂ q p).re = σ * ‖p‖ := by
    unfold q u
    rw [inner_smul_left, Complex.conj_ofReal, inner_smul_left, map_inv₀, Complex.conj_ofReal,
      ← Complex.ofReal_inv, Complex.re_ofReal_mul, Complex.re_ofReal_mul, re_inner_self]
    field_simp
  have hscaled : ∀ᵐ y ∂(stdGaussian (n+n)), ‖q y‖ = σ * √(eval y (radU A B)) := by
    filter_upwards [Lp.coeFn_smul (σ : ℂ) u, heq] with y hy hy'
    rw [show q = (σ : ℂ) • u from rfl, hy, Pi.smul_apply, norm_smul, hy',
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos hσ]
  have hif : Integrable (fun y => Ψ (σ * √(eval y (radU A B)))) (stdGaussian (n+n)) :=
    (hi q).congr (hscaled.mono fun _ hy => congrArg Ψ hy)
  have he := hb.integral (hif.sub (integrable_const _))
  rw [integral_sub hif (integrable_const _), integral_const, probReal_univ, one_smul] at he
  refine ⟨q, (H21 n).smul_mem _ hu, ?_⟩
  rw [hq, hip, integral_congr_ae (hscaled.mono fun _ hy => congrArg Ψ hy)]
  dsimp only [σ]
  linarith only [he]

/-- At the origin one needs no normalisation, so this also covers p = 0. -/
private theorem choose_trial (a : Option TiltPrice) {Ψ : ℝ → ℝ}
    (hc : CapsHold (fun s => Ψ s - capPad) row04.nodeList row04.smax)
    (hi : ∀ q : L2G n, Integrable (fun y => Ψ ‖q y‖) (stdGaussian (n+n)))
    {p : L2G n} (hp : p ∈ H21 n) (hτ : a ≠ none → 0 < ‖p‖) :
    ∃ q ∈ H21 n, (∫ y, Ψ ‖q y‖ ∂(stdGaussian (n+n))) ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2 * a.elim (0 : ℚ) TiltPrice.radius * ‖p‖ + 2 * (inner ℂ q p).re -
        TiltPrice.discount * ‖q‖^2 + capPad := by
  cases a with
  | some a => exact choose_node a hc hi hp (hτ (by simp))
  | none =>
    have hmem : (0, 610637245059/500000000000) ∈ row04.nodeList := by
      decide +kernel
    have hz := hc.caps _ hmem
    have he : (∫ y, Ψ ‖(0 : L2G n) y‖ ∂stdGaussian (n+n)) = Ψ 0 := by
      trans ∫ _ : Fin (n+n) → ℝ, Ψ 0 ∂stdGaussian (n+n)
      · exact integral_congr_ae (by filter_upwards [Lp.coeFn_zero ℂ 2 (stdGaussian (n+n))]
          with y hy; simp [hy])
      · simp
    refine ⟨0, (H21 n).zero_mem, ?_⟩
    rw [he]
    norm_num at hz ⊢
    linarith only [hz]

section

variable {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
  (hfm : Measurable ft) (hgm : Measurable gt) (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1)

set_option maxHeartbeats 1500000 in
/-- A supporting plane with a visible cubic term at any of the certified scales. -/
theorem repriced (a : Option TiltPrice) (hcaps : TailNodeCaps (nuHat (47/2000)))
    (f g : L2G (n+1)) (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hfa : ⇑f =ᵐ[stdGaussian ((n+1)+(n+1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n+1)+(n+1))] gt)
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) =
      (tOf (n+1) f g : ℂ) • zeta0 n)
    (hτ : a ≠ none → 0 < ‖pres hfm hgm hfb hgb‖) :
    25/31 * ‖QkOf (n+1) f g‖^2 - ‖PkOf (n+1) f g‖^2 - 94/1953 * ‖kOf (n+1) f g‖^2 ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
      2 * a.elim (0 : ℚ) TiltPrice.radius * ‖pres hfm hgm hfb hgb‖ +
      25/31 * ‖pres hfm hgm hfb hgb‖^2 +
      capPad - 2 * (row04.ell : ℝ) * tOf (n+1) f g -
      2 * (row04.beta : ℝ) * (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
  let r := row04
  let i := 3
  let R := rowR i
  let ν := nuHat (47/2000)
  let Ψ := pot r.E R r.ell r.beta (aFib r.b1 r.b2 r.b3) ν
  have hE : r.E.psdOK = true := by unfold r; decide +kernel
  have hE1 : (r.E.subDiag (-1) ε ε).psdOK = true := by unfold r; decide +kernel
  have hR : R.psdOK = true := by unfold R i; decide +kernel
  have hR1 : (R.subDiag (-1) ε).psdOK = true := by unfold R i; decide +kernel
  have hR2 : (R.subDiag ε 0).psdOK = true := by unfold R i; decide +kernel
  have hk : i < rowData.length := by unfold i; decide +kernel
  have hc : CapsHold (fun s => Ψ s - capPad) r.nodeList r.smax := by
    have hr : rowData.getD i row01 = r := by unfold r i; rfl
    have h := capsHold_rowPot ν i hk (hcaps i hk)
    rw [hr] at h
    exact h
  have hi (q : L2G n) : Integrable (fun y => Ψ ‖q y‖) (stdGaussian (n+n)) := by
    simpa [Ψ] using integrable_pot_comp (E := r.E) (R := R) (ℓ := r.ell) (β := r.beta)
      (a := aFib r.b1 r.b2 r.b3) (ν := ν) hE hR (Lp.memLp q).aestronglyMeasurable
      ((Lp.memLp q).integrable one_le_two).norm 1 zero_le_one
  obtain ⟨q, hq, hb⟩ := choose_trial a hc hi (pres_mem hfm hgm hfb hgb) hτ
  have hdisc := discounted_projected r (d := TiltPrice.discount)
    (by decide +kernel) TiltPrice.discounted_psd
    (cK hfm hgm hfb hgb 0) (cK hfm hgm hfb hgb 1) (conjL (cK hfm hgm hfb hgb 2)) q hq
  have hF := fibre_integrated r.E R r.ell r.beta r.b1 r.b2 r.b3 ν hfm hgm hfb hgb hE hR q
  have hT : ν * ((∫ x, conj (ft x) * gt x ∂(stdGaussian ((n+1)+(n+1)))).re - 1)
      = -(94/1953 * ‖kOf (n+1) f g‖^2) := by
    have h : ∫ x, conj (ft x) * gt x ∂(stdGaussian ((n+1)+(n+1))) = inner ℂ f g := by
      rw [inner_L2]
      exact integral_congr_ae (by filter_upwards [hfa,hga] with x h₁ h₂; rw [h₁,h₂])
    rw [h, re_inner_sub_one (n+1) hf hg]
    unfold ν nuHat
    ring
  rw [hT] at hF
  have hK := kside r.E R hE hE1 hR hR1 hR2 (measurable_kt hfm hgm) (norm_kt_le hfb hgb)
    (kOf (n+1) f g) (kOf_ae f g hfa hga)
  have hz : (inner ℂ (zeta0 n) (hOf (n+1) f g)).re = tOf (n+1) f g := by
    have heq : inner ℂ (zeta0 n) ((H10 (n+1)).starProjection (hOf (n+1) f g)) =
        inner ℂ (zeta0 n) (hOf (n+1) f g) := by
      rw [← Submodule.inner_starProjection_left_eq_right,
        Submodule.starProjection_eq_self_iff.2 zeta0_mem]
    rw [← heq, hP, inner_smul_right, Complex.re_ofReal_mul, re_inner_self, norm_zeta0]
    ring
  have hL := inner_L_split r.ell r.beta (hOf (n+1) f g) (hOf_ae f g hfa hga)
  have hLs : (inner ℂ (((r.ell : ℝ) : ℂ) • zeta0 n + ((r.beta : ℝ) : ℂ) • vL (n+1) 0)
      (hOf (n+1) f g)).re = (∫ y, Lsec r.ell r.beta (ft := ft) (gt := gt) y
        ∂(stdGaussian (n+n))).re := by rw [hL]; rfl
  rw [← hLs, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
    Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul, hz] at hF
  unfold Ψ at hb
  unfold aXi at hF
  unfold QkOf PkOf
  norm_num only [ε, Rat.cast_div, Rat.cast_ofNat] at hK hdisc hF
  linarith only [hK, hF, hdisc, hb]

end

end Grothe.LowerAnalytic.HalfTilt
