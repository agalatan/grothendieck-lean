import Chaos.Core.ComplexTransfer
import Chaos.Core.Dilation
import Chaos.Core.LinearBlock
import Chaos.NearGauss.AbsoluteMoment
import Chaos.NearGauss.Deficit
import Chaos.NearGauss.Wick11

/-!
# Wiener chaos in arbitrary order

Write `d` for the chaos order, `n` for the dimension and `s = E[F⁴]/E[F²]² − 3` for the
standardized fourth cumulant of a nonzero polynomial. In `Chaos.Core.WienerChaos`:

* `abs_moment_deficit` splits the signed deficit into a weighted square and a remainder.
  `l1_lt_of_polynomial_moments` tests its size using only polynomial moments.
  The remainder vanishes for order two, giving `l1_lt_quadratic` and `pair_l1_lt_quadratic`.
  At unit variance `quadratic_abs_moment_gap` bounds the real deficit below by `√(2/π)s/1170`.
* `l1_lt_of_dim_lt_order` proves the strict Gaussian comparison when `1 ≤ n < d`.
  The radial proof applies if `5n(d+5) ≤ 9d²`, or if `8(n+d) ≤ 7d²` and the polynomial
  is harmonic. The cubic radial test gives a uniform gap for `n ≤ d` from order five onwards.
  In particular it covers `n ≤ 2d` for `d ≥ 7` and `n ≤ 7d` for `d ≥ 45`.
  See `CubicRadialRange` and `l1_le_of_cubic_radial_family` for the Euclidean norm bound.
* `l1_lt_of_harmonic_dilation` allows `625(n+d) ≤ 692d²` for harmonic chaos.
  For two harmonic components, `pair_l1_lt_of_harmonic_dilation` gives the complex
  constant under `5000(n+d) ≤ 10349d²`. For biharmonic chaos of order at least two,
  `l1_lt_of_biharmonic` allows `n+d ≤ d²` under a bound on the Laplacian energy.
* `abs_moment_ratio_le` bounds the absolute difference between the norm ratio and
  `√(2/π)` by `√((d−1)s/(6πd))` in all dimensions and positive orders. In particular
  `l1_lt_sqrt17_div_five` gives a strict bound of `√17/5` when `(d−1)s ≤ 0.013474d`.
* `fourth_cumulant_lower` gives `ns ≥ 6d(d−1)` at unit variance for `d > 1`.

The sharp upper bound in unrestricted order and dimension remains open.

The dimension counts real Gaussian coordinates. In particular a pair of real
order-`d` chaos polynomials on `ℝⁿ` is allowed without any circularity assumption.
-/

open MeasureTheory MvPolynomial

namespace Chaos.Core

variable {n d : ℕ} {F a b : MvPolynomial (Fin n) ℝ}

/-- The sharp real comparison holds for every chaos order above the dimension. -/
theorem WienerChaos.l1_lt_of_dim_lt_order (hF : WienerChaos d F)
    (hn : 0 < n) (hnd : n < d) (hv : 0 < gaussE n (F ^ 2)) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  rw [sq] at hv ⊢
  apply hF.l1_lt_of_low_dimension hn hv
  have h : (n : ℝ) + 1 ≤ d := by exact_mod_cast hnd
  have : 5 * (n : ℝ) * (d + 5) ≤ 9 * (d : ℝ) ^ 2 := by
    linarith only [mul_le_mul_of_nonneg_right h (show (0 : ℝ) ≤ d + 5 by positivity),
      sq_nonneg (2 * (d : ℝ) - 5)]
  exact_mod_cast this

/-- A sharper integer test for the radial criterion. It includes `n = 2d` for `d ≥ 112`
and allows `n/d` to approach `5/2` as the order grows. -/
theorem WienerChaos.l1_lt_of_radial_integer (hF : WienerChaos d F)
    (hn : 0 < n) (hv : 0 < gaussE n (F ^ 2)) (hreg : 56 * n ≤ (5 * d - 2 * n) ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  rw [sq] at hv ⊢
  apply hF.l1_lt_of_radial hn hv
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  have hd : 2 * n < 5 * d := by
    by_contra! h
    rw [Nat.sub_eq_zero_of_le h] at hreg
    simp at hreg
    omega
  have h : 56 * (n : ℝ) ≤ (5 * (d : ℝ) - 2 * n) ^ 2 := by
    have := Nat.cast_le (α := ℝ) |>.mpr hreg
    rw [Nat.cast_pow, Nat.cast_sub hd.le] at this
    push_cast at this
    exact this
  have hd' : 2 * (n : ℝ) < 5 * d := by exact_mod_cast hd
  have hpos : 0 < (d : ℝ) := by linarith
  let a := √(2 * (n : ℝ))
  let b := √(2 * n + 2 * (d : ℝ) * (n + d))
  have ha : a ^ 2 = 2 * (n : ℝ) := Real.sq_sqrt (by positivity)
  have hb : b ^ 2 = 2 * (n : ℝ) + 2 * (d : ℝ) * (n + d) := Real.sq_sqrt (by positivity)
  have h7 : (√7 : ℝ) ^ 2 = 7 := Real.sq_sqrt (by norm_num)
  have haux : 2 * √7 * a ≤ 5 * (d : ℝ) - 2 * n := by
    apply le_of_sq_le_sq _ (by linarith)
    rw [mul_pow, mul_pow, ha, h7]
    linarith only [h]
  have hdiff : 0 ≤ √7 * (d : ℝ) - a := by
    have h1 : (1 : ℝ) ≤ d := by exact_mod_cast (show 1 ≤ d by omega)
    have h2 : 2 * (n : ℝ) ≤ 7 * (d : ℝ) ^ 2 := by nlinarith
    apply sub_nonneg.mpr
    apply le_of_sq_le_sq _ (by positivity)
    rw [ha, mul_pow, h7]
    exact h2
  have hsum : a + b ≤ √7 * (d : ℝ) := by
    rw [add_comm, ← le_sub_iff_add_le]
    apply le_of_sq_le_sq _ hdiff
    rw [sub_sq, mul_pow, h7, ha, hb]
    linarith only [mul_le_mul_of_nonneg_right haux hpos.le]
  have ha' : 0 < a := by unfold a; positivity
  have hb' : 0 ≤ b := by unfold b; positivity
  have hs := pow_le_pow_left₀ (by positivity : 0 ≤ a + b) hsum 2
  rw [mul_pow, h7] at hs
  calc
    _ < 8 / 7 * (a + b) ^ 2 :=
      mul_lt_mul_of_pos_right (by linarith [Real.pi_lt_d4]) (by positivity)
    _ ≤ _ := by linarith only [hs]


/-- For sufficiently large order the strict Gaussian comparison holds up to twice the order. -/
theorem WienerChaos.l1_lt_of_dim_le_twice_order (hF : WienerChaos d F)
    (hn : 0 < n) (hd : 112 ≤ d) (hnd : n ≤ 2 * d) (hv : 0 < gaussE n (F ^ 2)) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  apply hF.l1_lt_of_radial_integer hn hv
  calc
    56 * n ≤ 112 * d := by omega
    _ ≤ d ^ 2 := by rw [sq]; exact Nat.mul_le_mul_right d hd
    _ ≤ (5 * d - 2 * n) ^ 2 := Nat.pow_le_pow_left (by omega) _

/-- Sharp comparison for complex pairs of harmonic chaos polynomials. -/
theorem WienerChaos.pair_l1_lt_of_harmonic (ha : WienerChaos d a) (hb : WienerChaos d b)
    (hn : 0 < n) (hv : 0 < gaussE n (a ^ 2 + b ^ 2))
    (hla : Radial.lap a = 0) (hlb : Radial.lap b = 0) (hreg : 8 * (n + d) ≤ 7 * d ^ 2) :
    (∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂stdGaussian n) <
      √Real.pi / 2 * √(gaussE n (a ^ 2 + b ^ 2)) := by
  refine chaos_pair_l1_lt_sqrt_pi_div_two (fun θ hθ ↦ ?_) hv
  let h := (ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))
  have hl : Radial.lap (C (Real.cos θ) * a - C (Real.sin θ) * b) = 0 := by
    simp only [Radial.lap, map_sub, pderiv_C_mul, Finset.sum_sub_distrib,
      ← Finset.mul_sum] at hla hlb ⊢
    rw [hla, hlb, mul_zero, mul_zero, sub_zero]
  rw [sq] at hθ
  simpa only [sq] using h.l1_lt_of_harmonic_dimension hn hθ hl hreg


/-- Sharp comparison for complex-valued chaos in the full radial range. -/
theorem WienerChaos.pair_l1_lt_of_radial (ha : WienerChaos d a) (hb : WienerChaos d b)
    (hn : 0 < n) (hv : 0 < gaussE n (a ^ 2 + b ^ 2))
    (hreg : (Real.pi - 2) * (√(2 * (n : ℝ)) + √(2 * n + 2 * (d : ℝ) * (n + d))) ^ 2 <
      8 * (d : ℝ) ^ 2) :
    (∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂stdGaussian n) <
      √Real.pi / 2 * √(gaussE n (a ^ 2 + b ^ 2)) := by
  refine chaos_pair_l1_lt_sqrt_pi_div_two (fun θ hθ ↦ ?_) hv
  let h := (ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))
  rw [sq] at hθ
  simpa only [sq] using h.l1_lt_of_radial hn hθ hreg

/-- The Euclidean bound for a complex pair on the same real coordinates. -/
theorem WienerChaos.pair_l1_le_of_cubic_radial (ha : WienerChaos d a) (hb : WienerChaos d b)
    (h : CubicRadialRange n d) (hv : 0 < gaussE n (a ^ 2 + b ^ 2)) :
    (∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂stdGaussian n) ≤
      79784 / 100000 * √(gaussE n (a ^ 2 + b ^ 2)) := by
  have hF : ∀ i : Fin 2, WienerChaos d (![a, b] i) := by
    intro i
    fin_cases i
    · exact ha
    · exact hb
  simpa [Fin.sum_univ_two] using l1_le_of_cubic_radial_family hF h
    (by simpa [Fin.sum_univ_two] using hv)

private lemma lower_of_orthogonal (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) {P : MvPolynomial (Fin n) ℝ} {u : ℝ}
    (hp : gaussE n (Radial.shifted n n * P) = 0)
    (hu : gaussE n ((gam F F - C (d : ℝ) - P) ^ 2) ≤ (d : ℝ) * (d - 1) * u) :
    2 * (d : ℝ) * (d - 1) ≤ n * u := by
  let G := gam F F - C (d : ℝ) - P
  let R := Radial.shifted n n
  let t := (d : ℝ) * (d - 1)
  have heig : ouL F = C (-(d : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have hr : gaussE n (R ^ 2) = 2 * n := (Radial.shift_moments n).2
  have hc : gaussE n (R * G) = 2 * t := by
    have hg := Radial.radial_gradient heig
    rw [← sq, hv] at hg
    have hzero : gaussE n R = 0 := (Radial.shift_moments n).1
    unfold G
    rw [mul_sub, map_sub, hp, sub_zero, mul_sub, map_sub, mul_comm R (C _), C_mul_apply, hzero]
    unfold R Radial.shifted t
    rw [sub_mul, map_sub, hg, C_mul_apply, hF.gamma_mean hv]
    ring
  have hcs := gE_mul_le_of_sq_le R G (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    (Real.sq_sqrt (gaussE_sq_nonneg R)).symm.le
    (Real.sq_sqrt (gaussE_sq_nonneg G)).symm.le
  have hsq := pow_le_pow_left₀ (abs_nonneg _) hcs 2
  rw [sq_abs, hc, mul_pow (√(gaussE n (R ^ 2))), Real.sq_sqrt (gaussE_sq_nonneg R),
    Real.sq_sqrt (gaussE_sq_nonneg G), hr] at hsq
  change gaussE n (G ^ 2) ≤ t * u at hu
  have hd' : (1 : ℝ) < d := by exact_mod_cast hd
  have ht : 0 < t := mul_pos (by positivity) (sub_pos.mpr hd')
  apply le_of_mul_le_mul_left _ ht
  rw [mul_assoc (2 : ℝ)]
  change t * (2 * t) ≤ _
  linarith only [hsq, mul_le_mul_of_nonneg_left hu (Nat.cast_nonneg n)]

/-- A dimension-dependent lower bound on the fourth cumulant. The projection of the
centered squared gradient onto the centered squared radius already forces this much excess. -/
theorem WienerChaos.fourth_cumulant_lower (hF : WienerChaos d F) (hd : 1 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    6 * (d : ℝ) * (d - 1) ≤ n * (gaussE n (F ^ 4) - 3) := by
  have h := lower_of_orthogonal hF hd hv (P := 0) (u := (gaussE n (F ^ 4) - 3) / 3)
    (by simp) (by
      rw [sub_zero, ← mul_div_assoc, ← div_mul_eq_mul_div]
      exact hF.gamma_variance_le (by omega) hv)
  linarith

/-- Beyond order two, the squared radius is orthogonal to the chaos itself. Thus the
dimension bound and the skewness contribution to the fourth cumulant add. -/
theorem WienerChaos.fourth_cumulant_lower_skew (hF : WienerChaos d F) (hd : 2 < d)
    (hv : gaussE n (F ^ 2) = 1) :
    6 * (d : ℝ) * (d - 1) ≤ n * (gaussE n (F ^ 4) - 3 - 3 / 2 * gaussE n (F ^ 3) ^ 2) := by
  have heig : ouL F = C (-(d : ℝ)) * F := by rw [hF.eig, map_neg, map_natCast, neg_mul]
  have hR : ouL (Radial.shifted n n) = C (-2 : ℝ) * Radial.shifted n n := by
    have hX (i : Fin n) : ouL (X i * X i : MvPolynomial (Fin n) ℝ) = 2 - 2 * (X i * X i) := by
      rw [ouL_apply, Finset.sum_eq_single i]
      · simp [two_mul, mul_add, one_add_one_eq_two]
      · intro j _ hji
        simp [pderiv_X, Ne.symm hji]
      · simp
    rw [Radial.shifted, map_sub, ouL_C, sub_zero, Radial.radius, map_sum]
    simp only [hX, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul,
      Finset.card_univ, Fintype.card_fin, ← Finset.mul_sum, map_neg, map_ofNat, map_natCast]
    ring
  have hdR : (2 : ℝ) < d := by exact_mod_cast hd
  have hRF := (gaussE_isGaussianExpectation n).ortho_eigen
    (show (-2 : ℝ) ≠ -(d : ℝ) by linarith) hR heig
  have h := lower_of_orthogonal hF (by omega) hv
    (P := C ((d : ℝ) / 2 * gaussE n (F ^ 3)) * F)
    (by rw [mul_left_comm, C_mul_apply, hRF, mul_zero]) (hF.gamma_perp_variance_le (by omega) hv)
  linarith only [h]

end Chaos.Core
