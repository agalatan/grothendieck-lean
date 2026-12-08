import Chaos.NearGauss.Endpoint

/-!
# Boundary terms for the two resolvent steps

The exponents below are exactly what makes the small-parameter remainder
absorb the pole of each multiplier. Agent-ID: codex-15dd · #1126
-/

open Real Chaos.NearGauss.Mehler Chaos.NearGauss.Multipliers

namespace Chaos.NearGauss.Endpoint

private lemma small_mul {a b C B X ε : ℝ} {j m : ℕ}
    (hε : 0 < ε) (h1 : ε ≤ 1) (hj : j < m) (hC : 0 ≤ C) (hB : 0 ≤ B)
    (hX : 0 ≤ X) (ha : |a| ≤ C / ε ^ j) (hb : |b| ≤ B * ε ^ m * X) :
    |a * b| ≤ C * B * √ε * X := by
  have hp : ε ^ (m - j) ≤ ε :=
    pow_le_of_le_one hε.le h1 (by omega)
  have he : ε ≤ √ε := by
    nlinarith [Real.sq_sqrt hε.le, Real.sqrt_nonneg ε, Real.sqrt_le_one.mpr h1]
  rw [abs_mul]
  calc
    _ ≤ C / ε ^ j * (B * ε ^ m * X) := mul_le_mul ha hb (abs_nonneg _) (by positivity)
    _ = C * B * ε ^ (m - j) * X := by
      conv_lhs => rw [show ε ^ m = ε ^ (m - j) * ε ^ j by rw [← pow_add, Nat.sub_add_cancel hj.le]]
      field_simp
    _ ≤ _ := by gcongr; exact hp.trans he

private lemma large_mul {a b C B X ε : ℝ} {j q : ℕ}
    (hε : 0 < ε) (h4 : ε ≤ 1 / 4) (hq : 0 < q) (hC : 0 ≤ C) (hB : 0 ≤ B)
    (hX : 0 ≤ X) (ha : |a| ≤ C * ε ^ q / (1 - ε) ^ j)
    (hb : |b| ≤ B / √ε ^ (2 * q - 1) * X) :
    |a * b| ≤ C * B * 2 ^ j * √ε * X := by
  have hz : 0 < 1 - ε := by linarith
  have hp : 1 / (1 - ε) ^ j ≤ 2 ^ j := by
    rw [show 1 / (1 - ε) ^ j = (1 / (1 - ε)) ^ j by rw [div_pow, one_pow]]
    exact pow_le_pow_left₀ (by positivity) ((div_le_iff₀ hz).mpr (by linarith)) j
  have hs : √ε ^ (2 * q - 1) * √ε = ε ^ q := by
    rw [← pow_succ, Nat.sub_add_cancel (by omega), pow_mul, Real.sq_sqrt hε.le]
  rw [abs_mul]
  calc
    _ ≤ C * ε ^ q / (1 - ε) ^ j * (B / √ε ^ (2 * q - 1) * X) :=
      mul_le_mul ha hb (abs_nonneg _) (by positivity)
    _ = C * B * (1 / (1 - ε) ^ j) * √ε * X := by rw [← hs]; field_simp
    _ ≤ _ := by gcongr

private lemma psi_large {ε θ : ℝ} (hε : 0 < ε) (hθ : 0 ≤ θ) (ht : ε ≤ 1 - θ) (x : ℝ) :
    |psiTheta θ x| ≤ 7 / √ε * (1 + x ^ 6) := by
  have h1 : θ ≤ 1 := by linarith
  have he : 0 < 1 - θ := by linarith
  have hE : |mehlerE θ x| ≤ 1 / √ε := by
    unfold mehlerE
    rw [abs_of_pos (by positivity)]
    exact (mul_le_of_le_one_right (by positivity) (Real.exp_le_one_iff.mpr
      (div_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (mul_nonneg hθ (sq_nonneg x)))
        (by positivity)))).trans
      (one_div_le_one_div_of_le (Real.sqrt_pos.mpr hε) (Real.sqrt_le_sqrt ht))
  have hx2 : x ^ 2 ≤ 1 + x ^ 6 := by
    nlinarith [sq_nonneg (x ^ 3 - x), sq_nonneg (x ^ 2 - 1), pow_nonneg (sq_nonneg x) 3]
  have hx4 : x ^ 4 ≤ 1 + x ^ 6 := by
    nlinarith [sq_nonneg (x ^ 3 - x), sq_nonneg (x ^ 2 - 1), pow_nonneg (sq_nonneg x) 3]
  calc
    _ ≤ 1 / √ε + 6 * (1 + x ^ 6) := by
      unfold psiTheta
      rw [abs_le]
      constructor <;> nlinarith [le_abs_self (mehlerE θ x), neg_abs_le (mehlerE θ x),
        mul_nonneg hθ (sq_nonneg x), mul_nonneg (sq_nonneg θ) (sq_nonneg x),
        mul_nonneg (sq_nonneg θ) (pow_nonneg (sq_nonneg x) 2), pow_le_one₀ hθ h1 (n := 2)]
    _ ≤ _ := by
      have hs := one_le_one_div (Real.sqrt_pos.mpr hε) (Real.sqrt_le_one.mpr (by linarith))
      rw [show 7 / √ε = 7 * (1 / √ε) by ring]
      have hx : 0 ≤ x ^ 6 := by positivity
      linarith only [hs, hx, mul_le_mul_of_nonneg_right hs hx]

private lemma theta_le {z : ℝ} (hz : 0 ≤ z) (hz1 : z ≤ 1) {d : ℕ} (hd : 0 < d) :
    z ^ (2 * d) ≤ z := pow_le_of_le_one hz hz1 (by omega)

/-- Rank-six boundary term, with the pole at zero absorbed whenever k < 6d. -/
theorem boundaryM {d k : ℕ} (hd : 0 < d) (hk : k < 6 * d)
    {ε : ℝ} (hε : 0 < ε) (h4 : ε ≤ 1 / 4) (x : ℝ) :
    |2 * (1 - ε) ^ (2 * d) * multM d k (1 - ε) * psiTheta ((1 - ε) ^ (2 * d)) x
      - 2 * ε ^ (2 * d) * multM d k ε * psiTheta (ε ^ (2 * d)) x| ≤
      (4500 + 14 * (d : ℝ) * 2 ^ k) * √ε * (1 + x ^ 6) := by
  have h1 : ε ≤ 1 := by linarith
  have hz : 0 < 1 - ε := by linarith
  have hz1 : 1 - ε ≤ 1 := by linarith
  have hp := abs_psiTheta_le_small (pow_nonneg hε.le _)
    ((theta_le hε.le h1 hd).trans (by linarith)) x
  rw [← pow_mul, show 2 * d * 3 = 6 * d by omega] at hp
  have lo := small_mul hε h1 hk (by norm_num) (by norm_num) (by positivity)
    (abs_two_mul_multM_le hd k hε h1) hp
  have hm := abs_two_mul_multM_le_sub hd k hz hz1
  rw [sub_sub_cancel] at hm
  have ht := theta_le hz.le hz1 hd
  have hb : |psiTheta ((1 - ε) ^ (2 * d)) x| ≤ 7 / √ε ^ 1 * (1 + x ^ 6) := by
    rw [pow_one]
    exact psi_large hε (pow_nonneg hz.le _) (by linarith) x
  have hi := large_mul (q := 1) (j := k) (B := 7) (C := 2 * (d : ℝ)) (X := 1 + x ^ 6)
    (a := 2 * (1 - ε) ^ (2 * d) * multM d k (1 - ε))
    hε h4 (by decide) (by positivity) (by norm_num) (by positivity)
    (by simpa only [pow_one] using hm) hb
  exact (abs_sub _ _).trans ((add_le_add hi lo).trans_eq (by ring))

/-- Rank-four boundary term, with the pole at zero absorbed whenever l < 4d. -/
theorem boundaryQ {d k l : ℕ} (hd : 0 < d) (hkl : k < l + 2 * d) (hl : l < 4 * d)
    {ε : ℝ} (hε : 0 < ε) (h4 : ε ≤ 1 / 4) (x : ℝ) :
    |2 * (1 - ε) ^ (2 * d) * multQ d k l (1 - ε) * chiTheta ((1 - ε) ^ (2 * d)) x
      - 2 * ε ^ (2 * d) * multQ d k l ε * chiTheta (ε ^ (2 * d)) x| ≤
      (d : ℝ) ^ 2 * (3600 + 28 * 2 ^ l) * √ε * (1 + x ^ 4) := by
  have h1 : ε ≤ 1 := by linarith
  have hz : 0 < 1 - ε := by linarith
  have hz1 : 1 - ε ≤ 1 := by linarith
  have hc := abs_chiTheta_le_small (pow_nonneg hε.le _)
    ((theta_le hε.le h1 hd).trans (by linarith)) x
  rw [← pow_mul, show 2 * d * 2 = 4 * d by omega] at hc
  have hq := (abs_two_mul_multQ_le hd hkl hε h1).trans
    (div_le_div_of_nonneg_right (mul_le_of_le_one_right (by positivity)
      (pow_le_one₀ hz.le hz1)) (pow_nonneg hε.le l))
  have lo := small_mul hε h1 hl (by positivity) (by norm_num) (by positivity) hq hc
  have ht := theta_le hz.le hz1 hd
  have hb : |chiTheta ((1 - ε) ^ (2 * d)) x| ≤ 14 / √ε ^ 3 * (1 + x ^ 4) := by
    apply (abs_chiTheta_le_rough (pow_nonneg hz.le _) (by linarith) x).trans
    calc
      _ ≤ 7 / √ε ^ 3 * (2 * (1 + x ^ 4)) := by
        gcongr
        · linarith
        · nlinarith [sq_nonneg (x ^ 2 - 1)]
      _ = _ := by ring
  have hm := abs_two_mul_multQ_le hd hkl hz hz1
  rw [sub_sub_cancel] at hm
  have hi := large_mul (q := 2) hε h4 (by decide) (by positivity) (by norm_num)
    (by positivity) hm hb
  exact (abs_sub _ _).trans ((add_le_add hi lo).trans_eq (by ring))

end Chaos.NearGauss.Endpoint
