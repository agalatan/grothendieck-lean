import Chaos.NearGauss.Multipliers
import Chaos.NearGauss.Boundary

/-!
# Endpoint estimates for the two resolvent multipliers

Clearing the singular power in the second multiplier leaves a difference of
two geometric averages. Bounding each average by its extreme terms gives
quadratic decay at one, uniformly in the two mode indices.

Agent-ID: codex-15dd · #1126
-/

open Chaos.NearGauss.Multipliers

namespace Chaos.NearGauss.Endpoint

private lemma abs_multM_eq {d : ℕ} (hd : 0 < d) (k : ℕ) {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    |2 * z ^ (2 * d) * multM d k z| =
      (2 * (d : ℝ) / ((k : ℝ) + 2 * d)) * (1 - z ^ (k + 2 * d)) / z ^ k := by
  have heq : 2 * z ^ (2 * d) * multM d k z =
      -((2 * (d : ℝ) / ((k : ℝ) + 2 * d)) * (1 - z ^ (k + 2 * d)) / z ^ k) := by
    unfold multM
    rw [pow_add]
    field_simp
  have hnum : 0 ≤ 1 - z ^ (k + 2 * d) := sub_nonneg.mpr (pow_le_one₀ hz0.le hz1)
  rw [heq, abs_neg, abs_of_nonneg (by positivity)]

/-- The singularity at zero of the first weighted multiplier is at most `z^(-k)`. -/
lemma abs_two_mul_multM_le {d : ℕ} (hd : 0 < d) (k : ℕ) {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    |2 * z ^ (2 * d) * multM d k z| ≤ 1 / z ^ k := by
  rw [abs_multM_eq hd k hz0 hz1]
  apply div_le_div_of_nonneg_right _ (pow_nonneg hz0.le _)
  have hc : 2 * (d : ℝ) / ((k : ℝ) + 2 * d) ≤ 1 :=
    (div_le_one (by positivity)).mpr (le_add_of_nonneg_left (Nat.cast_nonneg k))
  exact (mul_le_of_le_one_left (sub_nonneg.mpr (pow_le_one₀ hz0.le hz1)) hc).trans
    (sub_le_self _ (pow_nonneg hz0.le _))

/-- The first weighted multiplier vanishes at least linearly at one. -/
lemma abs_two_mul_multM_le_sub {d : ℕ} (hd : 0 < d) (k : ℕ) {z : ℝ}
    (hz0 : 0 < z) (hz1 : z ≤ 1) :
    |2 * z ^ (2 * d) * multM d k z| ≤ 2 * (d : ℝ) * (1 - z) / z ^ k := by
  rw [abs_multM_eq hd k hz0 hz1]
  apply div_le_div_of_nonneg_right _ (pow_nonneg hz0.le _)
  have h := Boundary.one_sub_pow_le hz0.le hz1 (k + 2 * d)
  push_cast at h
  exact (mul_le_mul_of_nonneg_left h (by positivity : 0 ≤ 2 * (d : ℝ) / ((k : ℝ) + 2 * d))).trans_eq
    (by field_simp)

private lemma pow_mul_le_one_sub_pow {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z ≤ 1) :
    ∀ n : ℕ, z ^ n * (1 - z) * (n : ℝ) ≤ 1 - z ^ n
  | 0 => by simp
  | n + 1 => by
    have hpow : z ^ (n + 1) ≤ z ^ n := by
      rw [pow_succ]
      exact mul_le_of_le_one_right (pow_nonneg hz0 _) hz1
    have h := mul_le_mul_of_nonneg_right hpow (sub_nonneg.mpr hz1)
    rw [Nat.cast_succ, mul_add, mul_one]
    exact (add_le_add ((mul_le_mul_of_nonneg_right h (Nat.cast_nonneg n)).trans
      (pow_mul_le_one_sub_pow hz0 hz1 n)) h).trans_eq (by ring)

-- For A = r + b, clearing z^(-A) gives (U_r - z^r U_b) / A, where U_n = (1 - z^n) / n.
private lemma scaled_difference_le {r b : ℕ} (hr : 0 < r) (hb : 0 < b)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    |z ^ (r + b) * (1 / (r : ℝ) * ((1 / z ^ (r + b) - 1) / ((r + b : ℕ) : ℝ)
      - (1 / z ^ b - 1) / (b : ℝ)))| ≤ (1 - z) ^ 2 := by
  let U (n : ℕ) := (1 - z ^ n) / (n : ℝ)
  have hU (n : ℕ) (hn : 0 < n) : z ^ n * (1 - z) ≤ U n ∧ U n ≤ 1 - z := by
    have hp : (0 : ℝ) < n := by positivity
    exact ⟨(le_div_iff₀ hp).mpr (pow_mul_le_one_sub_pow hz0.le hz1 n),
      (div_le_iff₀ hp).mpr (by rw [mul_comm (1 - z)]; exact Boundary.one_sub_pow_le hz0.le hz1 n)⟩
  have heq : z ^ (r + b) * (1 / (r : ℝ) * ((1 / z ^ (r + b) - 1) / ((r + b : ℕ) : ℝ)
      - (1 / z ^ b - 1) / (b : ℝ))) = (U r - z ^ r * U b) / ((r + b : ℕ) : ℝ) := by
    dsimp only [U]
    rw [pow_add, Nat.cast_add]
    field_simp
    ring
  obtain ⟨hrlo, hrhi⟩ := hU r hr
  obtain ⟨hblo, hbhi⟩ := hU b hb
  have hzr := pow_nonneg hz0.le r
  have hnonneg := sub_nonneg.mpr ((mul_le_mul_of_nonneg_left hbhi hzr).trans hrlo)
  rw [heq, abs_of_nonneg (div_nonneg hnonneg (by positivity)), div_le_iff₀ (by positivity)]
  calc U r - z ^ r * U b
      ≤ (1 - z) - z ^ r * (z ^ b * (1 - z)) := sub_le_sub hrhi (mul_le_mul_of_nonneg_left hblo hzr)
    _ = (1 - z ^ (r + b)) * (1 - z) := by rw [pow_add]; ring
    _ ≤ (1 - z) ^ 2 * ((r + b : ℕ) : ℝ) :=
      (mul_le_mul_of_nonneg_right (Boundary.one_sub_pow_le hz0.le hz1 (r + b))
        (sub_nonneg.mpr hz1)).trans_eq (by ring)

/-- A single bound for the singularity at zero and the double zero at one. -/
lemma abs_two_mul_multQ_le {d k l : ℕ} (hd : 0 < d) (hkl : k < l + 2 * d)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    |2 * z ^ (2 * d) * multQ d k l z| ≤ 2 * (d : ℝ) ^ 2 * (1 - z) ^ 2 / z ^ l := by
  let r := l + 2 * d - k
  let b := k + 2 * d
  have ha : l + 4 * d = r + b := by dsimp [r, b]; omega
  have hr' : (l : ℝ) + 2 * d - k = (r : ℝ) := by simp [r, Nat.cast_sub hkl.le]
  have hb' : (k : ℝ) + 2 * d = (b : ℝ) := by simp [b]
  have ha' : (l : ℝ) + 4 * d = ((r + b : ℕ) : ℝ) := by exact_mod_cast ha
  have hpow : z ^ (r + b) = z ^ l * z ^ (2 * d) * z ^ (2 * d) := by
    rw [← pow_add, ← pow_add, show r + b = l + 2 * d + 2 * d by omega]
  have heq : 2 * z ^ (2 * d) * multQ d k l z * z ^ l =
      -(2 * (d : ℝ) ^ 2) * (z ^ (r + b) * (1 / (r : ℝ) *
        ((1 / z ^ (r + b) - 1) / ((r + b : ℕ) : ℝ) - (1 / z ^ b - 1) / (b : ℝ)))) := by
    unfold multQ multW
    rw [hr', hb', ha', ha, hpow]
    ring
  rw [le_div_iff₀ (pow_pos hz0 l), ← abs_of_pos (pow_pos hz0 l), ← abs_mul, heq,
    abs_mul, abs_neg, abs_of_nonneg (by positivity : 0 ≤ 2 * (d : ℝ) ^ 2)]
  exact mul_le_mul_of_nonneg_left
    (scaled_difference_le (by dsimp [r]; omega) (by dsimp [b]; omega) hz0 hz1) (by positivity)

end Chaos.NearGauss.Endpoint
