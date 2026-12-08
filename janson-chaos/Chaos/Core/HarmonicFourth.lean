import Chaos.Core.EnergyBound
import Chaos.Core.RadialPowers

/-!
# The radial fourth moment of a harmonic Wiener chaos

Apply the Gaussian energy inequality at degree twice the order to the
difference between the square and its radial average. The two mixed
terms are exact by radial integration by parts. The lower bound is
attained by a harmonic cubic in dimension 26.

Agent-ID: codex-15dd · #1122
-/

open MvPolynomial

namespace Chaos.Core
namespace Radial

noncomputable section

variable {n d : ℕ} {F : Poly n}

private lemma moment_succ (n k : ℕ) :
    radialMoment n (k + 1) = ((n : ℝ) + 2 * k) * radialMoment n k := by
  rw [radialMoment]

private lemma moment_pos (hn : 0 < n) (k : ℕ) : 0 < radialMoment n k := by
  induction k with
  | zero => simp [radialMoment]
  | succ k ih => rw [radialMoment]; positivity

private lemma moment_add (n d k : ℕ) :
    radialMoment n (d + k) = radialMoment n d * radialMoment (n + 2 * d) k := by
  induction k with
  | zero => simp [radialMoment]
  | succ k ih =>
    rw [← Nat.add_assoc, moment_succ, ih, moment_succ (n + 2 * d) k]
    push_cast
    ring

private lemma residual {X Y : Poly n} {a : ℝ} {k : ℕ}
    (hF : WienerChaos d F) (hv : gaussE n (F ^ 2) = 1) (hd : d ≤ k)
    (hY : gaussE n (Y * F) = 0)
    (ha : 0 < a) (hx : X.totalDegree ≤ k) (hy : Y.totalDegree ≤ k)
    (hxy : gaussE n (Y * Y) = a * gaussE n (Y * X))
    (hgg : gaussE n (gam Y Y) = a * gaussE n (gam Y X)) :
    (k : ℝ) * gaussE n (Y * X) - gaussE n (gam Y X) ≤
      a * (k * gaussE n (X * X) - gaussE n (gam X X) -
        (k - (d : ℝ)) * gaussE n (X * F) ^ 2) := by
  have h := hF.energy_le_perp hv hd (C a * X - Y)
    ((totalDegree_sub _ _).trans (max_le
      ((totalDegree_mul _ _).trans (by rw [totalDegree_C, zero_add]; exact hx)) hy))
  rw [sub_mul (C a * X) Y F, mul_assoc (C a) X F, map_sub, C_mul_apply, hY, sub_zero] at h
  have hright (P : Poly n) : gam P (C a * X) = C a * gam X P := by
    rw [gam_comm, gam_C_mul_left]
  rw [gam_sub_left, gam_sub_right, gam_sub_right, hright, hright, gam_C_mul_left,
    hright Y, gam_comm X Y,
    show (C a * X - Y) * (C a * X - Y) =
      C a * (C a * (X * X)) - C (2 * a) * (Y * X) + Y * Y by
        rw [map_mul, map_ofNat]; ring] at h
  simp only [map_sub, map_add, C_mul_apply, hgg, hxy] at h
  apply le_of_mul_le_mul_left _ ha
  linarith only [h]

private lemma square_energy (hF : WienerChaos d F) :
    gaussE n (gam (F ^ 2) (F ^ 2)) = 4 * (d : ℝ) / 3 * gaussE n (F ^ 4) := by
  have h := (gaussE_isGaussianExpectation n).ibp_ouL (F * F * F) F
  rw [hF.eig, gam_mul_left, gam_mul_left,
    show F * F * F * -((d : Poly n) * F) = -(C (d : ℝ) * F ^ 4) by
      rw [map_natCast]; ring,
    show F * F * gam F F + F * (F * gam F F + F * gam F F) =
      3 * (F * F * gam F F) by ring, map_neg, C_mul_apply, ofNat_mul_apply] at h
  rw [sq F, gam_mul_self, mul_assoc, ofNat_mul_apply]
  linarith only [h]

private lemma radius_degree (n d : ℕ) : (radius n ^ d).totalDegree ≤ 2 * d := by
  have hr : (radius n).totalDegree ≤ 2 := by
    refine totalDegree_finsetSum_le fun i _ ↦ (totalDegree_mul _ _).trans ?_
    simp
  exact (totalDegree_pow _ _).trans ((Nat.mul_le_mul_left _ hr).trans_eq (Nat.mul_comm _ _))

end
end Radial

open Radial

/-- A lower bound in every positive order, keeping the skewness correction and
all radial moments of the square.
The dimension factor on the left is the Gaussian moment of order `2k` of the radius. -/
theorem WienerChaos.fourth_moment_lower_harmonic {n k : ℕ} {F : Poly n}
    (hF : WienerChaos (k + 1) F) (hn : 0 < n) (hl : lap F = 0)
    (hv : gaussE n (F ^ 2) = 1) :
    3 * radialMoment (n + 2 * (k + 1)) k ≤
      radialMoment n k * (gaussE n (F ^ 4) - 3 / 2 * gaussE n (F ^ 3) ^ 2) := by
  have hx : (F ^ 2).totalDegree ≤ 2 * (k + 1) :=
    (totalDegree_pow _ _).trans (Nat.mul_le_mul_left _ hF.deg)
  have he := residual hF hv (by omega : k + 1 ≤ 2 * (k + 1))
    (gaussE_radius_pow_mul hF (by omega) hl (k + 1)) (moment_pos hn (k + 1)) hx (radius_degree n (k + 1))
  have hs : gaussE n (radius n ^ (k + 1) * radius n ^ (k + 1)) =
      radialMoment n (k + 1) * gaussE n (radius n ^ (k + 1) * F ^ 2) := by
    rw [← pow_add, gaussE_radius_pow, moment_add, gaussE_radius_pow_mul_sq hF hl hv]
  have hg : gaussE n (gam (radius n ^ (k + 1)) (radius n ^ (k + 1))) =
      radialMoment n (k + 1) * gaussE n (gam (radius n ^ (k + 1)) (F ^ 2)) := by
    rw [gam_radius_pow, gam_radius_pow_sq hF hl, C_mul_apply, C_mul_apply,
      gaussE_radius_pow, gaussE_radius_pow_mul_sq hF hl hv, show 2*k+1 = k+1+k by omega,
      moment_add n (k + 1) k]
    push_cast
    ring
  specialize he hs hg
  rw [gaussE_radius_pow_mul_sq hF hl hv, gam_radius_pow_sq hF hl, C_mul_apply,
    gaussE_radius_pow_mul_sq hF hl hv, square_energy hF,
    show F ^ 2 * F ^ 2 = F ^ 4 by ring, show F ^ 2 * F = F ^ 3 by ring,
    moment_succ (n + 2 * (k + 1)) k, moment_succ n k] at he
  push_cast at he
  apply le_of_mul_le_mul_left _
    (show 0 < (2 : ℝ) * (k + 1) * (n + 2 * (k : ℝ)) / 3 by positivity)
  linarith only [he]

/-- The sharp fourth moment floor for unit harmonic cubics in 26 dimensions. -/
theorem WienerChaos.fourth_moment_lower_cubic26 {F : Poly 26} (hF : WienerChaos 3 F)
    (hl : lap F = 0) (hv : gaussE 26 (F ^ 2) = 1) :
    408 / 91 ≤ gaussE 26 (F ^ 4) := by
  have h := fourth_moment_lower_harmonic (k := 2) hF (by decide) hl hv
  norm_num [radialMoment] at h
  linarith only [h, sq_nonneg (gaussE 26 (F ^ 3))]

end Chaos.Core
