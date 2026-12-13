import Grothe.LowerAnalytic.RadialTail.Pairing
import Grothe.LowerAnalytic.RadialTail.Retained

/-!
# Two simultaneous estimates of the same pair

The second estimate uses only the remote projection of the cubic. Its
squared error is exactly the nonremote energy charged by the first estimate.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory HalfTilt Grothe.Lower

variable {n : ℕ}

private lemma projected_error (k : L2G (n+1)) :
    ‖(remote n).starProjection (cubic k) - cubic k‖^2 = shellEnergy k := by
  let G := cubic k
  let R := (remote n).starProjection G
  have hR : R ∈ remote n := (remote n).starProjection_apply_mem _
  have hp : inner ℂ R G = inner ℂ R R := by
    conv_rhs =>
      arg 2
      unfold R
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.mpr hR]
  change ‖R-G‖^2 = ‖G‖^2 - ‖R‖^2
  rw [norm_sub_sq (𝕜 := ℂ), hp]
  change ‖R‖^2 - 2*(inner ℂ R R).re + ‖G‖^2 = _
  rw [re_inner_self]
  ring

private lemma shifted_charge {b : Band} (hb : b ∈ bands) (k : L2G (n+1)) :
    profileCoeff * ‖(H21 (n+1)).starProjection k‖^2 =
      (b.scale : ℝ) * (2*(inner ℂ (shifted b k) k).re -
        (b.scale : ℝ)/e * ‖shifted b k‖^2) + shellEnergy k/e := by
  let R := (remote n).starProjection (cubic k)
  have hm := scale_pos hb
  have hn : ((b.scale : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hm.ne'
  have he : ((b.scale : ℝ) : ℂ) • shifted b k = R := smul_inv_smul₀ hn R
  have hi : (b.scale : ℝ)*(inner ℂ (shifted b k) k).re = (inner ℂ R k).re := by
    rw [← he, inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul]
  have hv : (b.scale : ℝ) * ((b.scale : ℝ)/e * ‖shifted b k‖^2) = ‖R‖^2 / profileCoeff := by
    rw [shifted_norm hb, coeff_eq]
    unfold R
    have := coeff_pos
    field_simp
  have hR : R ∈ H21 (n+1) := remote_le n ((remote n).starProjection_apply_mem _)
  have hc := projection_charge (H21 (n+1)) coeff_pos k hR
  change _ = _ + ‖R-cubic k‖^2 / profileCoeff at hc
  rw [projected_error] at hc
  rw [mul_sub, hv, coeff_eq]
  linarith only [hc,hi]

private lemma scaled_visible {f g : L2G (n+1)}
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    {b : Band} (h : b.row = 8) :
    (b.scale : ℝ)*(inner ℂ (visible n TiltRow.peak.l TiltRow.peak.β) (hOf (n+1) f g)).re =
      (b.linear : ℝ)*tOf (n+1) f g +
        b.cubic*(inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
  rw [← aligned_visible hP, ← peak_visible h, inner_smul_left, Complex.conj_ofReal,
    Complex.re_ofReal_mul]

set_option maxHeartbeats 900000 in
private theorem second_bound (hn : 0 < n)
    {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    {i : Central} (hi : i ∈ central)
    (hv : 0 < ‖shifted i.b (kOf (n+1) f g)‖^2) :
    let k := kOf (n+1) f g
    let v := ‖shifted i.b k‖^2
    VOf (n+1) profileCoeff 0 f g - (i.b.scale : ℝ)*i.alpha*‖k‖^2 ≤
      raw i (tOf (n+1) f g) (‖QhOf (n+1) f g‖^2)
        (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re v (peakRice v) + shellEnergy k/e -
          i.b.scale*i.alpha*(benchmark v - 0.0001 - (i.alpha : ℝ)*3.18/4) := by
  let k := kOf (n+1) f g
  have hb := central_mem hi
  obtain ⟨hr,_,_,_,_,ha,ha',_⟩ := central_valid hi
  have ha₀ : (0 : ℝ) ≤ i.alpha := by exact_mod_cast ha
  have ha₁ : (i.alpha : ℝ) ≤ 0.00144 := by
    have := (Rat.cast_le (K := ℝ)).mpr ha'
    push_cast at this
    exact this
  have hu : shifted i.b k ∈ remote n :=
    (remote n).smul_mem _ ((remote n).starProjection_apply_mem _)
  have hs := mul_le_mul_of_nonneg_left (remote_support hn hu hv hf hg ha₀ ha₁) (scale_pos hb).le
  have hc := shifted_charge hb k
  have he := scaled_visible hP hr
  dsimp only
  rw [VOf_zero, QkOf, hc, raw, base, peakRice]
  rw [coeff_eq]
  dsimp only [k] at hs ⊢
  linarith only [hs,he,sq_nonneg ‖PkOf (n+1) f g‖]

private lemma zero_bound {i : Central} (hi : i ∈ central) {H k y x : ℝ}
    (hH : 0 ≤ H) (hk : 0 ≤ k) (h : y ≤ x + i.b.residual*H) :
    y - (i.b.scale : ℝ)*i.alpha*k ≤ x + H/e -
      i.b.scale*i.alpha*(benchmark 0 - 0.0001 - (i.alpha : ℝ)*3.18/4) := by
  have hm := scale_pos (central_mem hi)
  have ha : (0 : ℝ) ≤ i.alpha := by exact_mod_cast (central_valid hi).2.2.2.2.2.1
  have he : (0 : ℝ) < e := by rw [coeff_eq]; exact coeff_pos
  have hr : (i.b.residual : ℝ) ≤ 0 := by exact_mod_cast (central_extra hi).2
  have ht : benchmark 0 - 0.0001 - (i.alpha : ℝ)*3.18/4 ≤ 0 := by
    rw [benchmark, ite_eq_left rfl]
    linarith
  linarith only [h, mul_nonpos_of_nonpos_of_nonneg hr hH, div_nonneg hH he.le,
    mul_nonneg (mul_nonneg hm.le ha) hk, mul_nonpos_of_nonneg_of_nonpos (mul_nonneg hm.le ha) ht]

/-- Supply both estimates and all three prices at the same squared norm,
including at zero where the separation benchmark vanishes. -/
theorem simultaneous (hc : BaseComparison) (hp : RicePrices) (hn : 0 < n)
    {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (hrad : ‖(remote n).starProjection (kOf (n+1) f g)‖^2 + tOf (n+1) f g ^ 2 ≤ Real.pi / 4)
    (i : Central) (hi : i ∈ central) (hl : (i.lo : ℝ) ≤ tOf (n+1) f g) :
    supports i (tOf (n+1) f g) (‖QhOf (n+1) f g‖^2)
      (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re
      (shellEnergy (kOf (n+1) f g)) (‖kOf (n+1) f g‖^2) (VOf (n+1) profileCoeff 0 f g) := by
  let v := ‖shifted i.b (kOf (n+1) f g)‖^2
  have hv : 0 ≤ v := sq_nonneg _
  have hy := retained hc hn hf hg hP hrad hi hl
  obtain ⟨ha,hb,hr,hr'⟩ := auxiliary
  refine ⟨v,peakRice v,benchmark v,peak_price hp (central_mem hi) (central_valid hi).1 hv,
    peak_price hp ha hr hv, peak_price hp hb hr' hv, benchmark_low, benchmark_high, hy, ?_⟩
  rcases hv.eq_or_lt with hz | hz
  · rw [show benchmark v = benchmark 0 by rw [hz]]
    exact zero_bound hi (shellEnergy_nonneg _) (sq_nonneg _) hy
  exact second_bound hn hf hg hP hi hz

end Grothe.LowerAnalytic.RadialTail
