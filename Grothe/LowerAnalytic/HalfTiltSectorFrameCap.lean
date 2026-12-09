import Grothe.LowerAnalytic.HalfTiltSectorPanel
import Grothe.LowerAnalytic.HalfTiltSectorCoordinates
import Grothe.LowerAnalytic.HalfTiltCoercive
import Grothe.LowerAnalytic.HalfTiltGram

/-!
# The pointwise radius in the rational frame

Collect the two terms in the second even coordinate before applying
Cauchy–Schwarz. This keeps the linear and quadratic coefficients of the
radius small enough for a common bound on all three rows.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

private def field5 (A B C D E F : ℝ) (u v y j k σ z : ℂ) : ℂ :=
  u * A + ((conj v * B + v * (C : ℂ) * z^2) +
    (σ*y*D*z + (σ*j*E*z + σ*k*F*conj z)))

private theorem field5_bound (A B C D E F : ℝ) (u v y j k σ z : ℂ)
    (hσ : ‖σ‖ = 1) (hB : 0 ≤ B) (hC : 0 ≤ C)
    (hx : ‖u‖^2 + (‖v‖^2 + (‖y‖^2 + (‖j‖^2 + ‖k‖^2))) = 1) :
    ‖field5 A B C D E F u v y j k σ z‖^2 ≤
      A^2 + (B+C*Complex.normSq z)^2 + Complex.normSq z * (D^2+E^2+F^2) := by
  have hh : ‖field5 A B C D E F u v y j k σ z‖ ≤
      ‖u‖*|A| + (‖v‖*(B+C*Complex.normSq z) +
        (‖y‖*(|D| * ‖z‖) + (‖j‖*(|E| * ‖z‖) + ‖k‖*(|F| * ‖z‖)))) := by
    unfold field5
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · refine (norm_add_le _ _).trans_eq ?_
      simp only [norm_mul, norm_pow, Complex.norm_conj, Complex.norm_real,
        Real.norm_eq_abs, abs_of_nonneg hB,
        abs_of_nonneg hC, Complex.normSq_eq_norm_sq]
      ring
    refine (norm_add_le _ _).trans (add_le_add ?_ ((norm_add_le _ _).trans ?_))
    · simp [hσ, mul_assoc]
    · simp [hσ, mul_assoc]
  have hc := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin 5))
    ![‖u‖, ‖v‖, ‖y‖, ‖j‖, ‖k‖] ![|A|, B+C*Complex.normSq z, |D| * ‖z‖, |E| * ‖z‖, |F| * ‖z‖]
  simp [Fin.sum_univ_succ] at hc
  rw [hx, one_mul] at hc
  refine (pow_le_pow_left₀ (norm_nonneg _) hh 2).trans (hc.trans_eq ?_)
  simp [mul_pow, Complex.normSq_eq_norm_sq]
  ring

set_option maxHeartbeats 1500000 in
private theorem frame_coefficients {a : TiltRow} (ha : a ∈ profiles) {k : ℝ}
    (hk : k^2 = 1/2) (hl : 0.7071 ≤ k) (hh : k ≤ 0.70711) :
    let m := frame a
    let p : ℝ := ((m.ec : ℝ)*a.ρ - m.eb)/2
    let q : ℝ := m.eb + m.ec*k
    let u : ℝ := m.ob - 2*(m.oc : ℝ)*k
    let v : ℝ := m.oc*k
    0 ≤ (m.eb : ℝ) ∧ 0 ≤ (m.ec : ℝ) ∧ 0 ≤ p ∧
    (m.ea : ℝ)^2/4 + p^2 ≤ 0.356 ∧
    -(m.ea : ℝ)^2 + 2*p*q + (m.oa : ℝ)^2 + (m.od : ℝ)^2 + u^2 ≤ 1.351 ∧
    (m.ea : ℝ)^2 + q^2 + 2*u*v ≤ 0.95 ∧ v^2 ≤ 0.417 := by
  have h₆ : frame .six =
      ⟨1.116126, 0.161203, 1.016537, 0.867183, 0.432342, 0.912577, 0.867183⟩ := by
    decide +kernel
  have h₇ : frame .seven =
      ⟨1.124569, 0.163823, 1.022621, 0.867183, 0.402223, 0.906560, 0.867183⟩ := by
    decide +kernel
  have h₈ : frame .peak =
      ⟨1.139039, 0.169384, 1.033496, 0.869716, 0.376773, 0.905661, 0.869716⟩ := by
    decide +kernel
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl
  · rw [h₆]
    norm_num [TiltRow.six]
    (repeat' apply And.intro) <;> linarith only [hk, hl, hh]
  · rw [h₇]
    norm_num [TiltRow.seven]
    (repeat' apply And.intro) <;> linarith only [hk, hl, hh]
  · rw [h₈]
    norm_num [TiltRow.peak]
    (repeat' apply And.intro) <;> linarith only [hk, hl, hh]

private theorem raw_cap {a : TiltRow} (ha : a ∈ profiles) {t : ℝ} (ht : 0 ≤ t) :
    let m := frame a
    let k : ℝ := (√2)⁻¹
    let p : ℝ := ((m.ec : ℝ)*a.ρ - m.eb)/2
    0 ≤ (m.eb : ℝ)*t+p ∧ 0 ≤ (m.ec : ℝ)*k ∧
    ((m.ea : ℝ)*(t-1/2))^2 + ((m.eb : ℝ)*t+p + (m.ec : ℝ)*k*t)^2 +
      t*((m.oa : ℝ)^2 + ((m.ob : ℝ) + (m.oc : ℝ)*(t-2)*k)^2 + (m.od : ℝ)^2) ≤
      radiusCap t := by
  have hk : ((√2)⁻¹ : ℝ)^2 = 1/2 := by rw [inv_pow, Real.sq_sqrt (by norm_num), one_div]
  have hk₀ : 0 ≤ ((√2)⁻¹ : ℝ) := by positivity
  have hl : 0.7071 ≤ ((√2)⁻¹ : ℝ) := by nlinarith only [hk, hk₀]
  have hh : ((√2)⁻¹ : ℝ) ≤ 0.70711 := by nlinarith only [hk, hk₀]
  obtain ⟨hb,hc,hp,h₀,h₁,h₂,h₃⟩ := frame_coefficients ha hk hl hh
  refine ⟨add_nonneg (mul_nonneg hb ht) hp, mul_nonneg hc hk₀, ?_⟩
  unfold radiusCap
  linear_combination h₀ + t*h₁ + t^2*h₂ + t^3*h₃

private theorem unit_pairs (x : Fin 10 → ℝ) (hx : ∑ i, x i^2 = 1) :
    ‖pair x 0 2‖^2 + (‖pair x 1 3‖^2 +
      (‖pair x 4 7‖^2 + (‖pair x 5 8‖^2 + ‖pair x 6 9‖^2))) = 1 := by
  rw [← hx]
  simp [Fin.sum_univ_succ, pair, Complex.sq_norm, Complex.normSq_apply]
  ring

set_option maxHeartbeats 600000 in
private theorem expansion_frame (a : TiltRow) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ) (σ z : ℂ) :
    let m := frame a
    let k : ℝ := (√2)⁻¹
    let t := Complex.normSq z
    let p : ℝ := ((m.ec : ℝ)*a.ρ - m.eb)/2
    expansion (perturb a (rebuild a w s x) σ) z =
      (s : ℂ) * field5 ((m.ea : ℝ)*(t-1/2)) ((m.eb : ℝ)*t+p) ((m.ec : ℝ)*k)
        m.oa ((m.ob : ℝ) + (m.oc : ℝ)*(t-2)*k) m.od
        (pair x 0 2) (pair x 1 3) (pair x 4 7) (pair x 5 8) (pair x 6 9) σ z := by
  have he (d : Fin 6 → ℂ) : expansion (perturb a d σ) z =
      evenLinear a d / 2 + d 1 * fB1 z + d 2 * fB2 z +
      σ * (d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + σ * d 4 * fB4 z + σ * d 5 * conj z := by
    simp [expansion, perturb, Fin.sum_univ_six, fibreB]
  dsimp only
  rw [he, rebuild_three, rebuild_four, rebuild_five]
  simp [field5, fB1, fB2, fB4, evenLinear, rebuild_one, rebuild_two, div_eq_mul_inv]
  ring

/-- Uniform in the translation and in the choice of odd sign. -/
theorem frame_cap {a : TiltRow} (ha : a ∈ profiles) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ)
    (hx : ∑ i, x i^2 = 1) (σ z : ℂ) (hσ : ‖σ‖ = 1) :
    ‖expansion (perturb a (rebuild a w s x) σ) z‖^2 ≤ s^2*radiusCap (Complex.normSq z) := by
  obtain ⟨hB,hC,hR⟩ := raw_cap ha (Complex.normSq_nonneg z)
  have he := expansion_frame a w s x σ z
  dsimp only at he
  rw [he, norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  exact mul_le_mul_of_nonneg_left
    ((field5_bound _ _ _ _ _ _ _ _ _ _ _ σ z hσ hB hC (unit_pairs x hx)).trans hR)
    (sq_nonneg _)

end

end Grothe.LowerAnalytic.HalfTilt.Sector
