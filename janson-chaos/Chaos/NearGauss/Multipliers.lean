import Chaos.NearGauss.Mehler

/-!
# Resolvent multipliers for arbitrary positive chaos order

Write the multiplier ODEs in terms of the Euler derivative `z ∂_z`. The two
Mehler remainders then use the same product rule after substituting `θ = z^(2d)`.
The second step needs only `k < l + 2d` to keep the two powers distinct.

Agent-ID: codex-15dd · #1126
-/

open Real Chaos.NearGauss.Mehler

namespace Chaos.NearGauss.Multipliers

noncomputable section

/-- First-step Ornstein–Uhlenbeck resolvent multiplier. -/
def multM (d k : ℕ) (z : ℝ) : ℝ :=
  -((d : ℝ) / ((k : ℝ) + 2 * d)) * (1 / z ^ (k + 2 * d) - 1)

/-- Divided difference for the two-step resolvent. -/
def multW (d k l : ℕ) (z : ℝ) : ℝ :=
  ((d : ℝ) ^ 2 / ((l : ℝ) + 2 * d - k))
    * ((1 / z ^ (l + 4 * d) - 1) / ((l : ℝ) + 4 * d)
      - (1 / z ^ (k + 2 * d) - 1) / ((k : ℝ) + 2 * d))

/-- Second-step Ornstein–Uhlenbeck resolvent multiplier. -/
def multQ (d k l : ℕ) (z : ℝ) : ℝ :=
  -z ^ (2 * d) * multW d k l z

private lemma pow_pred {n : ℕ} (hn : 0 < n) {z : ℝ} (hz : 0 < z) :
    z ^ (n - 1) = z ^ n / z := by
  apply (eq_div_iff hz.ne').2
  rw [← pow_succ, Nat.sub_add_cancel hn]

private lemma deriv_inv_pow_sub (n : ℕ) (hn : 0 < n) {z : ℝ} (hz : 0 < z) :
    HasDerivAt (fun u : ℝ ↦ 1 / u ^ n - 1) (-(n : ℝ) * (1 / z ^ n) / z) z := by
  refine ((hda_div (hda_const 1 z) (hda_pow n z) (pow_ne_zero n hz.ne')).sub_const 1).congr_deriv ?_
  rw [pow_pred hn hz]
  field_simp [hz.ne']; ring

private lemma derivM {d : ℕ} (hd : 0 < d) (k : ℕ) {z : ℝ} (hz : 0 < z) :
    HasDerivAt (multM d k) (((d : ℝ) * 1 - ((k : ℝ) + 2 * d) * multM d k z) / z) z := by
  refine ((deriv_inv_pow_sub (k + 2 * d) (by omega) hz).const_mul
    (-((d : ℝ) / ((k : ℝ) + 2 * d)))).congr_deriv ?_
  unfold multM
  push_cast
  generalize 1 / z ^ (k + 2 * d) = b
  field_simp; ring

private lemma derivW {d k l : ℕ} (hd : 0 < d) (hkl : k < l + 2 * d)
    {z : ℝ} (hz : 0 < z) :
    HasDerivAt (multW d k l)
      (((d : ℝ) * multM d k z - ((l : ℝ) + 4 * d) * multW d k l z) / z) z := by
  have ha := (deriv_inv_pow_sub (l + 4 * d) (by omega) hz).div_const ((l : ℝ) + 4 * d)
  have hb := (deriv_inv_pow_sub (k + 2 * d) (by omega) hz).div_const ((k : ℝ) + 2 * d)
  refine ((hda_sub ha hb).const_mul ((d : ℝ) ^ 2 / ((l : ℝ) + 2 * d - k))).congr_deriv ?_
  have hpos : (0 : ℝ) < (l : ℝ) + 2 * d - k := sub_pos.mpr (by exact_mod_cast hkl)
  unfold multW multM
  push_cast
  generalize 1 / z ^ (l + 4 * d) = a
  generalize 1 / z ^ (k + 2 * d) = b
  generalize hΔ : (l : ℝ) + 2 * d - k = Δ at hpos ⊢
  field_simp [hpos.ne']
  rw [← hΔ]
  ring

private lemma derivQ {d k l : ℕ} (hd : 0 < d) (hkl : k < l + 2 * d)
    {z : ℝ} (hz : 0 < z) :
    HasDerivAt (multQ d k l)
      (((d : ℝ) * (-z ^ (2 * d) * multM d k z) - ((l : ℝ) + 2 * d) * multQ d k l z) / z) z := by
  refine (hda_mul (hda_neg (hda_pow (2 * d) z)) (derivW hd hkl hz)).congr_deriv ?_
  unfold multQ
  rw [pow_pred (by omega : 0 < 2 * d) hz]
  push_cast
  ring

/-- Combine an Euler multiplier ODE with the Mehler equation `-2θ G' = D`. -/
private lemma deriv_product {d j : ℕ} (hd : 0 < d) {z : ℝ} (hz : 0 < z)
    {A G : ℝ → ℝ} {a D : ℝ}
    (hA : HasDerivAt A (((d : ℝ) * a - ((j : ℝ) + 2 * d) * A z) / z) z)
    (hG : HasDerivAt G (-D / (2 * z ^ (2 * d))) (z ^ (2 * d))) :
    HasDerivAt (fun u ↦ 2 * u ^ (2 * d) * A u * G (u ^ (2 * d)))
      (2 * (d : ℝ) * z ^ (2 * d - 1) * a * G (z ^ (2 * d))
        - 2 * (d : ℝ) * z ^ (2 * d - 1) * A z
            * (D + ((j : ℝ) / d) * G (z ^ (2 * d)))) z := by
  have hp := hda_pow (2 * d) z
  have hcomp := HasDerivAt.comp (h := fun u : ℝ ↦ u ^ (2 * d)) (h₂ := G) z hG hp
  refine (hda_mul (hda_mul (hp.const_mul 2) hA) hcomp).congr_deriv ?_
  simp only [Function.comp_apply]
  rw [pow_pred (by omega : 0 < 2 * d) hz]
  push_cast
  field_simp; ring

/-- Combined derivative of the first multiplier and the rank-six remainder. -/
lemma hasDerivAt_multM_psi {d : ℕ} (hd : 0 < d) (k : ℕ) {z : ℝ}
    (hz0 : 0 < z) (hz1 : z < 1) (x : ℝ) :
    HasDerivAt (fun u ↦ 2 * u ^ (2 * d) * multM d k u * psiTheta (u ^ (2 * d)) x)
      (2 * (d : ℝ) * z ^ (2 * d - 1) * psiTheta (z ^ (2 * d)) x
        - 2 * (d : ℝ) * z ^ (2 * d - 1) * multM d k z
            * (z ^ (2 * d) * chiTheta (z ^ (2 * d)) x - x * psiTheta' (z ^ (2 * d)) x
                + ((k : ℝ) / d) * psiTheta (z ^ (2 * d)) x)) z := by
  have hψ (θ : ℝ) (h0 : 0 < θ) (h1 : θ < 1) :
      HasDerivAt (fun t ↦ psiTheta t x)
        (-(θ * chiTheta θ x - x * psiTheta' θ x) / (2 * θ)) θ := by
    refine (hasDerivAt_psiTheta_theta h1 x).congr_deriv ?_
    have ht := sub_pos.mpr h1
    have hs := Real.sqrt_pos.mpr ht
    obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows ht.le
    unfold chiTheta psiTheta' mehlerE
    rw [hs3]
    field_simp [ht.ne', hs.ne']; ring
  simpa only [mul_one] using deriv_product hd hz0 (derivM hd k hz0)
    (hψ _ (pow_pos hz0 _) (pow_lt_one₀ hz0.le hz1 (by omega)))

/-- Combined derivative of the second multiplier and the rank-four remainder. -/
lemma hasDerivAt_multQ_chi {d k l : ℕ} (hd : 0 < d) (hkl : k < l + 2 * d)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (x : ℝ) :
    HasDerivAt (fun u ↦ 2 * u ^ (2 * d) * multQ d k l u * chiTheta (u ^ (2 * d)) x)
      (2 * (d : ℝ) * z ^ (2 * d - 1) * (-z ^ (2 * d) * multM d k z) * chiTheta (z ^ (2 * d)) x
        - 2 * (d : ℝ) * z ^ (2 * d - 1) * multQ d k l z
            * (chiTheta'' (z ^ (2 * d)) x - x * chiTheta' (z ^ (2 * d)) x
                + ((l : ℝ) / d) * chiTheta (z ^ (2 * d)) x)) z := by
  have hχ (θ : ℝ) (h0 : 0 < θ) (h1 : θ < 1) :
      HasDerivAt (fun t ↦ chiTheta t x)
        (-(chiTheta'' θ x - x * chiTheta' θ x) / (2 * θ)) θ := by
    refine (hasDerivAt_chiTheta_theta h1 x).congr_deriv ?_
    have ht := sub_pos.mpr h1
    have hs := Real.sqrt_pos.mpr ht
    obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows ht.le
    unfold chiTheta'' chiTheta'
    rw [hs3, hs5]
    field_simp [ht.ne', hs.ne']
  exact deriv_product hd hz0 (derivQ hd hkl hz0)
    (hχ _ (pow_pos hz0 _) (pow_lt_one₀ hz0.le hz1 (by omega)))

end

end Chaos.NearGauss.Multipliers
