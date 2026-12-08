import Chaos.Core.Radial

/-!
# Comparing absolute moments with a cubic radial weight

The third centered moment under the squared-chaos tilt does not depend on the
Laplacian. A cubic in that centered variable therefore has a known mean
under the tilt by any sum of squared chaos polynomials. A quartic majorant for the
reciprocal needs only the first four moments of the original squared radius.
-/

open MeasureTheory MvPolynomial

namespace Chaos.Core
namespace Radial

noncomputable section

variable {n : ℕ}

private def major (p₀ p₁ p₂ p₃ p₄ t : ℝ) :=
  p₀ + p₁ * t + p₂ * t ^ 2 + p₃ * t ^ 3 + p₄ * t ^ 4

private def weight (c z : ℝ) := 1 + c * z ^ 3 - (3 / 4 * c) * z

private lemma young {p q : ℝ} (hq : 0 < q) (hpq : 1 ≤ p * q) (r : ℝ) {y : ℝ} (hy : 0 ≤ y) :
    2 * r * √y ≤ r ^ 2 * p + q * y := by
  apply le_of_mul_le_mul_left _ hq
  have hs := sq_nonneg (q * √y - r)
  rw [sub_sq, mul_pow, Real.sq_sqrt hy] at hs
  linarith only [hs, mul_le_mul_of_nonneg_left hpq (sq_nonneg r)]

private def upper (p₀ p₂ p₃ p₄ x u : ℝ) :=
  p₀ + p₂ * (2 * x * u) + p₃ * (8 * x * u ^ 2) +
    p₄ * ((12 * x ^ 2 + 48 * x * u) * u ^ 2)

private lemma major_mean (n : ℕ) (p₀ p₁ p₂ p₃ p₄ u : ℝ) :
    let A := shifted n n
    gaussE n (C p₀ + C (p₁ * u) * A + C (p₂ * u ^ 2) * A ^ 2 +
      C (p₃ * u ^ 3) * A ^ 3 + C (p₄ * u ^ 4) * A ^ 4) =
      upper p₀ p₂ p₃ p₄ (n * u) u := by
  dsimp only
  rw [map_add, map_add, map_add, map_add, C_mul_apply, C_mul_apply, C_mul_apply, C_mul_apply,
    (gaussE_isGaussianExpectation n).const, (shift_moments n).1, (shift_moments n).2,
    shift_third, shift_fourth]
  unfold upper
  ring

private lemma weight_mean {F : Poly n} {d : ℝ} (h : ouL F = C (-d) * F) (c u : ℝ) :
    let B := shifted n (n + 2 * d)
    gaussE n ((1 + C (c * u ^ 3) * B ^ 3 - C (3 / 4 * c * u) * B) * (F * F)) =
      (1 + 8 * c * ((n + 2 * d) * u) * u ^ 2) * gaussE n (F * F) := by
  dsimp only
  rw [sub_mul, add_mul, one_mul, mul_assoc (C _), mul_assoc (C _), map_sub, map_add,
    C_mul_apply, C_mul_apply, third_moment h, center h]
  ring

private lemma compare {ι : Type*} [Fintype ι] {F : ι → Poly n} {d : ℕ}
    (hF : ∀ i, WienerChaos d (F i))
    (hv : 0 < gaussE n (∑ i, F i ^ 2)) (a u U X c p₀ p₁ p₂ p₃ p₄ : ℝ)
    (hu : 0 < u) (hu' : u ≤ U) (ha : 2 * d * u = a) (hn : (n : ℝ) * u ≤ X)
    (hX : X ≤ 1 - a)
    (hc : 0 ≤ c) (h₂ : 0 ≤ p₂) (h₄ : 0 ≤ p₄)
    (hprod : ∀ t : ℝ, 0 ≤ t + (1 - a) →
      0 < weight c (t - a) ∧ 1 ≤ major p₀ p₁ p₂ p₃ p₄ t * weight c (t - a))
    (hbound : 25 / 16 * upper p₀ p₂ (max p₃ 0) p₄ X U + (1 + 8 * c * U ^ 2) ≤
      5 / 2 * (79784 / 100000)) :
    (∫ x, √(∑ i, eval x (F i) ^ 2) ∂stdGaussian n) ≤
      79784 / 100000 * √(gaussE n (∑ i, F i ^ 2)) := by
  let S := ∑ i, F i ^ 2
  let v := gaussE n S
  let r := 5 / 4 * √v
  let A := shifted n n
  let B := shifted n (n + 2 * (d : ℝ))
  let P := C p₀ + C (p₁ * u) * A + C (p₂ * u ^ 2) * A ^ 2 +
    C (p₃ * u ^ 3) * A ^ 3 + C (p₄ * u ^ 4) * A ^ 4
  let Q := 1 + C (c * u ^ 3) * B ^ 3 - C (3 / 4 * c * u) * B
  have hi : 2 * r * (∫ x, √(∑ i, eval x (F i) ^ 2) ∂stdGaussian n) ≤
      gaussE n (C (r ^ 2) * P + Q * S) := by
    rw [← integral_const_mul]
    have hr : 0 ≤ r := by unfold r; positivity
    refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun x ↦
      mul_nonneg (by positivity) (Real.sqrt_nonneg _)) (integrable_eval _) ?_
    filter_upwards with x
    let t := eval x A * u
    have ht : 0 ≤ t + (1 - a) := by
      have hr : 0 ≤ eval x (radius n) := by
        simp only [radius, map_sum, map_mul, eval_X]
        exact Finset.sum_nonneg fun i _ ↦ mul_self_nonneg _
      simp only [t, A, shifted, map_sub, eval_C]
      linarith only [hn, hX, mul_nonneg hr hu.le]
    have hz : eval x B * u = t - a := by
      simp only [B, t, A, shifted, map_sub, eval_C]
      linarith only [ha]
    have hp : eval x P = major p₀ p₁ p₂ p₃ p₄ t := by
      simp only [P, map_add, map_mul, map_pow, eval_C, major, t]
      ring
    have hq : eval x Q = weight c (t - a) := by
      rw [← hz]
      simp only [Q, map_sub, map_add, map_mul, map_pow, map_one, eval_C, weight]
      ring
    simp only [map_add, map_mul, eval_C, hp, hq, S, map_sum, map_pow]
    exact young (hprod t ht).1 (hprod t ht).2 r (Finset.sum_nonneg fun i _ ↦ sq_nonneg _)
  have hp : gaussE n P ≤ upper p₀ p₂ (max p₃ 0) p₄ X U := by
    rw [show gaussE n P = _ from major_mean n p₀ p₁ p₂ p₃ p₄ u]
    have ha0 : 0 ≤ X := le_trans (by positivity) hn
    have hU := hu.trans_le hu'
    unfold upper
    gcongr
    exact le_max_left _ _
  have hq : gaussE n (Q * S) ≤ (1 + 8 * c * U ^ 2) * v := by
    have he : gaussE n (Q * S) = (1 + 8 * c * ((n + 2 * (d : ℝ)) * u) * u ^ 2) * v := by
      unfold v S
      rw [Finset.mul_sum, map_sum, map_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      have hi' : ouL (F i) = C (-(d : ℝ)) * F i := by
        rw [(hF i).eig, map_neg, map_natCast, neg_mul]
      rw [sq (F i)]
      exact weight_mean hi' c u
    rw [he]
    have hm : (n + 2 * (d : ℝ)) * u ≤ 1 := by linarith only [ha, hn, hX]
    have hmul := mul_le_mul hm (pow_le_pow_left₀ hu.le hu' 2) (sq_nonneg u) zero_le_one
    unfold v
    exact mul_le_mul_of_nonneg_right (by
      linarith only [mul_le_mul_of_nonneg_left hmul hc]) hv.le
  have hr : r ^ 2 = 25 / 16 * v := by
    unfold r
    rw [mul_pow, Real.sq_sqrt (show 0 ≤ v from hv.le)]
    ring
  have hv' : 0 < v := hv
  have hs : 0 < √v := Real.sqrt_pos.mpr hv'
  rw [map_add, C_mul_apply] at hi
  have hfinal := hi.trans (add_le_add (mul_le_mul_of_nonneg_left hp (sq_nonneg r)) hq)
  rw [hr] at hfinal
  apply le_of_mul_le_mul_left _ (show 0 < 2 * r by unfold r; positivity)
  have heq : 2 * r * (79784 / 100000 * √v) = 5 / 2 * (79784 / 100000) * v := by
    unfold r
    linear_combination 79784 / 40000 * Real.sq_sqrt hv'.le
  rw [heq]
  linarith only [hfinal, mul_le_mul_of_nonneg_right hbound hv'.le]

-- With H = z + 1 and G = z - 1/2, take Q = (1 + b H G²) / A and
-- P = A ((1 + s H G)² + s² H / b). Their product exceeds one by a nonnegative multiple of a square.
private lemma reciprocal (H G A b s : ℝ) (hH : 0 ≤ H) (hA : 0 < A) (hb : 0 < b) :
    0 < (1 + b * H * G ^ 2) / A ∧
    1 ≤ A * ((1 + s * H * G) ^ 2 + s ^ 2 * H / b) * ((1 + b * H * G ^ 2) / A) := by
  refine ⟨by positivity, ?_⟩
  rw [mul_comm A, mul_assoc, mul_div_cancel₀ _ hA.ne']
  rw [← sub_nonneg]
  convert mul_nonneg hH (div_nonneg (sq_nonneg (b * G + s * (1 + b * H * G ^ 2))) hb.le)
    using 1
  field_simp
  ring

/-- Scalar test for dimension multiplier N, minimum order D and scale (K + 2)d.
Expand H G as t² + j t + l. The odd cubic term of P can only help when negative. -/
private def admissible (K N D b s : ℝ) : Prop :=
  let a := 2 / (K + 2)
  let U := 1 / ((K + 2) * D)
  let X := N / (K + 2)
  let A := 1 + b / 4
  let j := 1 / 2 - 2 * a
  let l := (1 - a) * (-1 / 2 - a)
  let p₀ := A * ((1 + s * l) ^ 2 + s ^ 2 * (1 - a) / b)
  let p₂ := A * ((s * j) ^ 2 + 2 * s * (1 + s * l))
  let p₃ := A * (2 * s ^ 2 * j)
  let p₄ := A * s ^ 2
  0 ≤ p₂ ∧ 25 / 16 * upper p₀ p₂ (max p₃ 0) p₄ X U +
    (1 + 8 * (b / A) * U ^ 2) ≤ 5 / 2 * (79784 / 100000)

private lemma certificate {ι : Type*} [Fintype ι] {F : ι → Poly n} {d : ℕ}
    (hF : ∀ i, WienerChaos d (F i))
    (hv : 0 < gaussE n (∑ i, F i ^ 2)) (K N D : ℕ) (b s : ℝ)
    (hd : D ≤ d) (hn : n ≤ N * d) (hNK : N ≤ K) (hD : 0 < D) (hb : 0 < b)
    (h : admissible K N D b s) :
    (∫ x, √(∑ i, eval x (F i) ^ 2) ∂stdGaussian n) ≤
      79784 / 100000 * √(gaussE n (∑ i, F i ^ 2)) := by
  let a : ℝ := 2 / (K + 2)
  let A := 1 + b / 4
  let j := 1 / 2 - 2 * a
  let l := (1 - a) * (-1 / 2 - a)
  have hA : 0 < A := by unfold A; positivity
  have hd0 := lt_of_lt_of_le hD hd
  refine compare hF hv a (1 / ((K + 2) * (d : ℝ))) (1 / ((K + 2) * (D : ℝ)))
    (N / ((K : ℝ) + 2)) (b / A)
    (A * ((1 + s * l) ^ 2 + s ^ 2 * (1 - a) / b))
    (A * (2 * s * j * (1 + s * l) + s ^ 2 / b))
    (A * ((s * j) ^ 2 + 2 * s * (1 + s * l))) (A * (2 * s ^ 2 * j)) (A * s ^ 2)
    (by positivity) ?_ ?_ ?_ ?_ (by positivity) h.1 (by positivity) ?_ h.2
  · gcongr
  · unfold a
    field_simp
  · field_simp
    exact_mod_cast (show n ≤ d * N by rwa [Nat.mul_comm])
  · have hNK' : (N : ℝ) ≤ K := by exact_mod_cast hNK
    unfold a
    field_simp
    linarith
  · intro t ht
    let H := t + (1 - a)
    let G := t - a - 1 / 2
    have hq : weight (b / A) (t - a) = (1 + b * H * G ^ 2) / A := by
      unfold weight H G
      field_simp
      unfold A
      ring
    rw [hq]
    refine ⟨(reciprocal H G A b s ht hA hb).1, ?_⟩
    apply (reciprocal H G A b s ht hA hb).2.trans_eq
    congr 1
    unfold major H G j l
    ring

end
end Radial

variable {n d : ℕ} {F : MvPolynomial (Fin n) ℝ}

/-- Seven ranges for arbitrary real chaos. Each pair gives a minimum order and
a maximum dimension as a multiple of that order. -/
def CubicRadialRange (n d : ℕ) : Prop :=
  (5 ≤ d ∧ n ≤ d) ∨ (7 ≤ d ∧ n ≤ 2 * d) ∨ (10 ≤ d ∧ n ≤ 3 * d) ∨
  (12 ≤ d ∧ n ≤ 4 * d) ∨ (15 ≤ d ∧ n ≤ 5 * d) ∨
  (21 ≤ d ∧ n ≤ 6 * d) ∨ (45 ≤ d ∧ n ≤ 7 * d)

/-- A uniform gap for the Euclidean norm of a finite family in the same chaos.
The components may share all variables. -/
theorem l1_le_of_cubic_radial_family {ι : Type*} [Fintype ι]
    {F : ι → MvPolynomial (Fin n) ℝ} (hF : ∀ i, WienerChaos d (F i))
    (h : CubicRadialRange n d) (hv : 0 < gaussE n (∑ i, F i ^ 2)) :
    (∫ x, √(∑ i, eval x (F i) ^ 2) ∂stdGaussian n) ≤
      79784 / 100000 * √(gaussE n (∑ i, F i ^ 2)) := by
  rcases h with ⟨hd, hn⟩ | ⟨hd, hn⟩ | ⟨hd, hn⟩ | ⟨hd, hn⟩ |
    ⟨hd, hn⟩ | ⟨hd, hn⟩ | ⟨hd, hn⟩
  · exact Radial.certificate hF hv 5 1 5 48 (26 / 15) hd (by simpa using hn)
      (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])
  · exact Radial.certificate hF hv 5 2 7 48 (26 / 15) hd hn (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])
  · exact Radial.certificate hF hv 5 3 10 48 (26 / 15) hd hn (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])
  · exact Radial.certificate hF hv 5 4 12 48 (26 / 15) hd hn (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])
  · exact Radial.certificate hF hv 5 5 15 48 (26 / 15) hd hn (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])
  · exact Radial.certificate hF hv 6 6 21 84 (7 / 4) hd hn (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])
  · exact Radial.certificate hF hv 7 7 45 162 (30 / 17) hd hn (by decide) (by decide) (by norm_num)
      (by norm_num [Radial.admissible, Radial.upper, max_def])

/-- The scalar specialization of the Euclidean norm bound. -/
theorem WienerChaos.l1_le_of_cubic_radial (hF : WienerChaos d F)
    (h : CubicRadialRange n d) (hv : 0 < gaussE n (F ^ 2)) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ 79784 / 100000 * √(gaussE n (F ^ 2)) := by
  simpa only [Fintype.sum_unique, Real.sqrt_sq_eq_abs] using
    l1_le_of_cubic_radial_family (F := fun _ : Unit ↦ F) (fun _ ↦ hF) h (by simpa using hv)

/-- Strict Gaussian comparison without a harmonicity or cumulant hypothesis. -/
theorem WienerChaos.l1_lt_of_cubic_radial (hF : WienerChaos d F)
    (h : CubicRadialRange n d) (hv : 0 < gaussE n (F ^ 2)) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  refine (hF.l1_le_of_cubic_radial h hv).trans_lt (mul_lt_mul_of_pos_right ?_
    (Real.sqrt_pos.mpr hv))
  apply Real.lt_sqrt_of_sq_lt
  rw [lt_div_iff₀ Real.pi_pos]
  linarith only [Real.pi_lt_d4]

end Chaos.Core
