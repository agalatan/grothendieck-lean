-- Grothe/LowerAnalytic/Mixed/Seven.lean
import Grothe.LowerAnalytic.Mixed.Frame
import Grothe.LowerAnalytic.HalfTiltResult
import Grothe.StatementBridges
import Grothe.Upper.Result

/-!
# Reduction of the strict 1.4027 target to two aligned scalar estimates

Use the proved cubic cap at 0.7543 with weight 0.398. At the other end the
price for the 60% game may be relaxed to 0.71305. Bessel pays for the
coefficient change up to amplitude 0.69. Below 0.3075 the mass row
and the cubic projection estimate suffice. No new Rice quadrature or shared fourth-moment split is used.

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.Seven

open MeasureTheory Grothe.Lower

variable {n : ℕ} {f g : L2G n}

/-- The two signed energy differences lie in a half-plane by Bessel. -/
theorem budget (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    tOf n f g ^ 2 + (‖QkOf n f g‖ ^ 2 - ‖QhOf n f g‖ ^ 2) +
      (‖ShOf n f g‖ ^ 2 - ‖SkOf n f g‖ ^ 2) ≤ 1 := by
  have hh := bessel_three n (hOf n f g)
  have hk := bessel_three n (kOf n f g)
  change tOf n f g ^ 2 + ‖QhOf n f g‖ ^ 2 + ‖ShOf n f g‖ ^ 2 ≤ _ at hh
  change ‖PkOf n f g‖ ^ 2 + ‖QkOf n f g‖ ^ 2 + ‖SkOf n f g‖ ^ 2 ≤ _ at hk
  linarith only [hh, hk, normSq_hOf_add_normSq_kOf n hf hg,
    sq_nonneg ‖QhOf n f g‖, sq_nonneg ‖PkOf n f g‖, sq_nonneg ‖SkOf n f g‖]

private theorem payoff (e j : ℝ) :
    MVOf n e j f g = tOf n f g ^ 2 - ‖PkOf n f g‖ ^ 2 +
      e * (‖QkOf n f g‖ ^ 2 - ‖QhOf n f g‖ ^ 2) +
      j * (‖ShOf n f g‖ ^ 2 - ‖SkOf n f g‖ ^ 2) := by
  rw [MVOf_eq]
  ring

/-- An unconditional cap at the small end, in all dimensions. -/
theorem small (hn : 0 < n) (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 0.3075) :
    MVOf n 0.7818114 0.0821128 f g ≤ 0.71291052 := by
  have hs := pow_le_pow_left₀ (norm_nonneg _) (norm_QkOf_le_sqrt_pi_div_two n hf hg) 2
  rw [div_pow, Real.sq_sqrt Real.pi_pos.le] at hs
  have ht0 : 0 ≤ tOf n f g := norm_nonneg _
  obtain ⟨hi,hprice⟩ := integral_phiMass_QkOf_le n hn hf hg
  have hm := twice_normSq_QkOf_le n epsR_pos massC_pos hf hg hi
  have hc : (25:ℝ)/31 * ‖QkOf n f g‖^2 - (0.5+94/1953)*‖kOf n f g‖^2 ≤ 0.16561 := by
    norm_num [ε, massC, massS] at hm hprice
    linarith only [hm, hprice]
  refine (MVOf_le_relax n (by norm_num) hf hg).trans ?_
  linarith only [hc, hs, Real.pi_lt_d20, pow_le_pow_left₀ ht0 ht 2,
    sq_nonneg ‖QhOf n f g‖, sq_nonneg ‖PkOf n f g‖, sq_nonneg ‖SkOf n f g‖]

/-- Retune the pair using its signed cubic and quintic energies. -/
theorem retune (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 0.69) (hold : MVOf n 0.78256 0.08184 f g ≤ 0.71305) :
    MVOf n 0.7818114 0.0821128 f g ≤ 0.71291052 := by
  have ht0 : 0 ≤ tOf n f g := norm_nonneg _
  rw [payoff] at hold ⊢
  linarith only [hold, budget hf hg, pow_le_pow_left₀ ht0 ht 2, sq_nonneg ‖PkOf n f g‖]

/-- Only one degree-five game bound is needed above the switch. -/
theorem large (hn : 2 ≤ n) (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n)))
    (h5 : MVOf n 0.8 0.1364 f g ≤ 1000/1403 - 4/10000000) :
    MVOf n 0.7818114 0.0821128 f g ≤ 0.71291052 := by
  rw [show (0.7818114:ℝ) = (1-0.602)*(7543/10000)+0.602*0.8 by norm_num,
    show (0.0821128:ℝ) = 0.602*0.1364 by norm_num, MVOf_mix, MVOf_zero]
  linarith only [HalfTilt.cubic_pair_cap hn hf hg, h5]

/-- The outstanding part of the radial estimate, in the aligned frame. -/
def RadialRange : Prop :=
  ∀ m : ℕ, 0 < m → ∀ f g : L2G (m+1),
    f ∈ Unimod (stdGaussian ((m+1)+(m+1))) → g ∈ Unimod (stdGaussian ((m+1)+(m+1))) →
    (H10 (m+1)).starProjection (hOf (m+1) f g) = (tOf (m+1) f g : ℂ) • zeta0 m →
    0.3075 < tOf (m+1) f g → tOf (m+1) f g ≤ 0.69 →
    MVOf (m+1) 0.78256 0.08184 f g ≤ 0.71305

/-- The displaced, intermediate and upper estimates have the same conclusion. -/
def FifthRange : Prop :=
  ∀ m : ℕ, 0 < m → ∀ f g : L2G (m+1),
    f ∈ Unimod (stdGaussian ((m+1)+(m+1))) → g ∈ Unimod (stdGaussian ((m+1)+(m+1))) →
    (H10 (m+1)).starProjection (hOf (m+1) f g) = (tOf (m+1) f g : ℂ) • zeta0 m →
    0.69 < tOf (m+1) f g → tOf (m+1) f g ≤ 0.887 →
    MVOf (m+1) 0.8 0.1364 f g ≤ 1000/1403 - 4/10000000

theorem scalar (hr : RadialRange) (h5 : FifthRange) (hn : 2 ≤ n) :
    MixedCap n 0.7818114 0.0821128 0.71291052 := by
  refine mixedCap_of_pairs n fun f hf g hg => ?_
  rcases le_or_gt (tOf n f g) 0.3075 with ht | ht
  · exact small (by omega) hf hg ht
  obtain ⟨m, rfl⟩ : ∃ m, n=m+1 := ⟨n-1, by omega⟩
  obtain ⟨ζ, hζ, hζ1, hP⟩ := exists_frame_vector (m+1) (Nat.succ_pos m) (hOf (m+1) f g)
  obtain ⟨W, hW⟩ := exists_Cop_eq (Nat.succ_pos m) hζ hζ1
  have ha : (H10 (m+1)).starProjection (hOf (m+1) (Cop W f) (Cop W g)) =
      (tOf (m+1) (Cop W f) (Cop W g) : ℂ) • zeta0 m := by
    rw [hOf_Cop, P_Cop, hP, map_smul, hW, tOf_Cop]
    rfl
  have hf' := Cop_unimod W hf
  have hg' := Cop_unimod W hg
  rw [← MVOf_Cop W]
  rcases le_or_gt (tOf (m+1) (Cop W f) (Cop W g)) 0.69 with h | h
  · exact retune hf' hg' h (hr m (by omega) _ _ hf' hg' ha (by rwa [tOf_Cop]) h)
  have hrad := HalfTilt.remote_radius hf' hg' ha
  have hu : tOf (m+1) (Cop W f) (Cop W g) ≤ 0.887 := by
    apply le_of_sq_le_sq _ (by norm_num)
    linarith only [hrad, sq_nonneg ‖(HalfTilt.remote m).starProjection
      (kOf (m+1) (Cop W f) (Cop W g))‖, Real.pi_lt_d20]
  exact large hn hf' hg' (h5 m (by omega) _ _ hf' hg' ha h hu)

theorem lower_of_ranges (hr : RadialRange) (h5 : FifthRange) {K : ℝ}
    (hK : IsGrothendieckBound K) : 1 / 0.71291052 ≤ K :=
  lower_of_mixedCap (by norm_num) (by norm_num) 2 (fun _ hn => scalar hr h5 hn) hK

end Grothe.LowerAnalytic.Seven

namespace Grothe.Statement

open Grothe.LowerAnalytic.Seven

/-- The strict target, with both analytic inputs displayed in the type. -/
theorem seven_of_ranges (hr : RadialRange) (h5 : FifthRange) :
    (1.4027 : ℝ) < complexGrothendieckConstant := by
  have hne : ∃ K, IsBound K := ⟨_, Grothe.Upper.bound⟩
  refine lt_of_lt_of_le (b := (1 / 0.71291052 : ℝ)) (by norm_num) (le_csInf hne ?_)
  intro K hK
  exact lower_of_ranges hr h5 (isBound_iff.mp hK)

end Grothe.Statement
