import Grothe.LowerAnalytic.HalfTiltBridge
import Grothe.LowerAnalytic.RadialTail.Assembly

/-!
# Keep the radius in the signed cubic estimate

At a central interval the undilated polynomial is precisely the peak
profile. Its modulus is evaluated at the squared norm of the remote
projection before applying any of the three affine Rice bounds.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory HalfTilt Grothe.Lower

theorem coeff_eq : (e : ℝ) = profileCoeff := by norm_num [e,profileCoeff]

theorem coeff_pos : 0 < profileCoeff := by norm_num [profileCoeff]

def peakRice (v : ℝ) : ℝ := rice TiltRow.peak.l TiltRow.peak.β v

private lemma peak_row {b : Band} (h : b.row = 8) :
    b.baseLinear = TiltRow.peak.l ∧ b.baseCubic = TiltRow.peak.β ∧
    b.price = TiltRow.peak.price := by
  norm_num [Band.baseLinear, Band.baseCubic, Band.price, h, TiltRow.peak]

lemma peak_price (hp : RicePrices) {b : Band} (hb : b ∈ bands) (h : b.row = 8)
    {v : ℝ} (hv : 0 ≤ v) : priceAt b v (peakRice v) := by
  obtain ⟨hl,hu,_⟩ := peak_row h
  have ht := hp.ball b hb v hv
  rw [hl,hu] at ht
  rw [priceAt, coeff_eq]
  exact ht

private lemma central_checked :
    central.all (fun i ↦ decide (i.b.energy ≤ TiltRow.peak.limit ∧ i.b.residual ≤ 0)) = true := by
  decide +kernel

lemma central_extra {i : Central} (hi : i ∈ central) :
    i.b.energy ≤ TiltRow.peak.limit ∧ i.b.residual ≤ 0 :=
  of_decide_eq_true (List.all_eq_true.mp central_checked i hi)

lemma central_valid {i : Central} (hi : i ∈ central) : i.valid :=
  of_decide_eq_true (List.all_eq_true.mp arithmetic.1 i hi)

variable {n : ℕ}

def cubic (k : L2G (n+1)) : L2G (n+1) :=
  (profileCoeff : ℂ) • (H21 (n+1)).starProjection k

def shifted (b : Band) (k : L2G (n+1)) : L2G (n+1) :=
  ((b.scale : ℝ) : ℂ)⁻¹ • (remote n).starProjection (cubic k)

lemma shifted_norm {b : Band} (hb : b ∈ bands) (k : L2G (n+1)) :
    ‖shifted b k‖ = ‖(remote n).starProjection (cubic k)‖ / (b.scale : ℝ) := by
  rw [shifted, norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (scale_pos hb),
    div_eq_mul_inv, mul_comm]

lemma peak_visible {b : Band} (h : b.row = 8) :
    ((b.scale : ℝ) : ℂ) • visible n TiltRow.peak.l TiltRow.peak.β =
      visible n b.linear b.cubic := by
  obtain ⟨hl,hu,_⟩ := peak_row h
  rw [visible_scale, Band.linear, Band.cubic, hl, hu, Rat.cast_mul, Rat.cast_mul]

lemma aligned_visible {f g : L2G (n+1)}
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (b : Band) :
    (inner ℂ (visible n b.linear b.cubic) (hOf (n+1) f g)).re =
      (b.linear : ℝ)*tOf (n+1) f g +
      b.cubic*(inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re := by
  rw [visible, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
    Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul,
    aligned_inner hP]
  rfl

private theorem peak_domain {k : L2G (n+1)} {t : ℝ}
    (hrad : ‖(remote n).starProjection k‖^2 + t^2 ≤ Real.pi/4)
    {i : Central} (hi : i ∈ central) (hl : (i.lo : ℝ) ≤ t) :
    ‖shifted i.b k‖^2 ≤ (TiltRow.peak.limit : ℝ) := by
  have hb := central_mem hi
  have hr : ‖(remote n).starProjection (cubic k)‖ ≤ Real.sqrt i.b.limit := by
    apply profile_radius hb ((Rat.cast_le.mpr (central_valid hi).2.1).trans hl)
    rw [cubic, map_smul, ← ContinuousLinearMap.comp_apply,
      Submodule.starProjection_comp_starProjection_of_le (remote_le n), norm_smul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos coeff_pos, mul_pow]
    exact mul_le_mul_of_nonneg_left (le_sub_iff_add_le.mpr hrad) (sq_nonneg _)
  have hm := scale_pos hb
  have he := energy_pos hb
  have hu : 0 ≤ (i.b.limit : ℝ) := by rw [limit_eq_scale]; positivity
  refine le_trans ?_ (Rat.cast_le.mpr (central_extra hi).1)
  rw [shifted_norm hb, div_pow, div_le_iff₀ (by positivity)]
  exact (pow_le_pow_left₀ (norm_nonneg _) hr 2).trans_eq
    ((Real.sq_sqrt hu).trans ((limit_eq_scale i.b).trans (mul_comm _ _)))

set_option maxHeartbeats 900000 in
private theorem retained_trial (hc : BaseComparison) (hn : 0 < n)
    {i : Central} (hi : i ∈ central) (k : L2G (n+1))
    (hdom : ‖shifted i.b k‖^2 ≤ (TiltRow.peak.limit : ℝ)) :
    let G := cubic k
    let v := ‖shifted i.b k‖^2
    ∃ ξ ∈ H10 (n+1), ‖ξ‖^2 + trialModuli (visible n i.b.linear i.b.cubic) (G-ξ) -
      ‖G‖^2/profileCoeff ≤ (i.b.scale : ℝ)*(peakRice v - (i.b.scale : ℝ)/e*v) +
        i.b.residual*shellEnergy k := by
  have hb := central_mem hi
  have hr := (central_valid hi).1
  have hbase := hc .peak (by simp [profiles]) n hn
  rw [← (peak_row hr).2.2] at hbase
  have hG : cubic k ∈ H21 (n+1) := (H21 _).smul_mem _ ((H21 _).starProjection_apply_mem _)
  rw [shifted_norm hb] at hdom
  have ht := scale_trial (remote n) coeff_pos (scale_pos hb) (scale_price hb)
    (visible n TiltRow.peak.l TiltRow.peak.β) (cubic k) hG
    (B := peakRice ((‖(remote n).starProjection (cubic k)‖ / (i.b.scale : ℝ))^2)) (by
      intro g hg he
      have h := hbase g hg (by rw [he]; exact hdom)
      rw [← he]
      exact h)
  rw [peak_visible hr] at ht
  dsimp only
  rw [shifted_norm hb, coeff_eq]
  exact ht

set_option maxHeartbeats 900000 in
theorem retained (hc : BaseComparison) (hn : 0 < n)
    {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    (hrad : ‖(remote n).starProjection (kOf (n+1) f g)‖^2 + tOf (n+1) f g ^ 2 ≤ Real.pi / 4)
    {i : Central} (hi : i ∈ central) (hl : (i.lo : ℝ) ≤ tOf (n+1) f g) :
    let k := kOf (n+1) f g
    let v := ‖shifted i.b k‖^2
    VOf (n+1) profileCoeff 0 f g ≤ raw i (tOf (n+1) f g) (‖QhOf (n+1) f g‖^2)
      (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re v (peakRice v) +
      i.b.residual*shellEnergy k := by
  let k := kOf (n+1) f g
  have hG : cubic k ∈ H21 (n+1) := (H21 _).smul_mem _ ((H21 _).starProjection_apply_mem _)
  obtain ⟨ξ, hξ, hcost⟩ := retained_trial hc hn hi k (peak_domain hrad hi hl)
  have hm := raw_trial coeff_pos (h := hOf (n+1) f g) (k := k)
    (by unfold k; rwa [hOf_add_kOf]) (by unfold k; rwa [hOf_sub_kOf])
    (visible n i.b.linear i.b.cubic) hG hξ
  rw [aligned_visible hP] at hm
  change _ ≤ _ + ‖cubic k - cubic k‖^2 / profileCoeff at hm
  rw [sub_self, norm_zero, zero_pow (by decide : 2 ≠ 0), zero_div, add_zero] at hm
  dsimp only
  rw [VOf_zero, raw, base, coeff_eq]
  rw [coeff_eq] at hcost
  unfold QkOf PkOf
  dsimp only [k] at hm hcost
  linarith only [hm, hcost]

end Grothe.LowerAnalytic.RadialTail
