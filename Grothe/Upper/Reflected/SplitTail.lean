-- Grothe/Upper/Reflected/SplitTail.lean
import Grothe.Upper.Rounding.SchurHardy
import Grothe.Upper.Reflected.Contour

/-!
# Odd coefficient tail at two radii

The first variable of the projected part has degree at most 4780.
Use the weighted sum of the two monomial radii for each factor.
The residual uses the smaller radius and the squared residual norm.
Agent-ID: codex-0ee5, #1346.
-/

set_option warningAsError true

open Metric Finset Complex
namespace Grothe.Upper.Reflected

/-- An odd expansion on a neighborhood of the closed disk, with a circle bound. -/
def OnCircle (h : ℕ → ℝ) (ρ M : ℝ) : Prop :=
  ∃ (f : ℂ → ℂ) (R : ℝ), ρ < R ∧
    (∀ z ∈ ball (0 : ℂ) R, HasSum (fun j => (h j : ℂ) * z^(2*j+1)) (f z)) ∧
    (∀ z : ℂ, ‖z‖ = ρ → ‖f z‖ ≤ M)

theorem OnCircle.tail {h : ℕ → ℝ} {ρ M T : ℝ} {K : ℕ}
    (hc : OnCircle h ρ M) (hρ : 1 < ρ) (ht : 0 ≤ T)
    (hcmp : M^2 * ρ⁻¹ ^ (2*(2*K+1)) ≤ T^2 * (1-ρ⁻¹^4)) :
    Summable (fun n => |h (n+K)|) ∧ (∑' n, |h (n+K)|) ≤ T := by
  obtain ⟨f,R,hR,hs,hb⟩ := hc
  have hp := zero_lt_one.trans hρ
  have hn (θ : ℝ) : ‖(ρ : ℂ)*Complex.exp (θ*I)‖ = ρ := by
    rw [norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one, Complex.norm_of_nonneg hp.le]
  have hi : Summable (fun n => |h n|) := by
    simpa using summable_abs_of_hasSum_ball zero_le_one (hρ.trans hR) hs
  refine ⟨(summable_nat_add_iff K).mpr hi, hardy_tail h ρ hρ (M^2) ?_ K T ht hcmp⟩
  apply sum_sq_le_of_mean_le (f := f) (fun θ => hs _ (by rwa [mem_ball, dist_zero_right, hn]))
    (summable_abs_of_hasSum_ball hp.le hR hs)
  have hπ : 0 < 2*Real.pi := by positivity
  have ha := intervalIntegral.norm_integral_le_of_norm_le_const
    (a := 0) (b := 2*Real.pi) (C := M^2)
    (f := fun θ : ℝ => ‖f ((ρ : ℂ)*Complex.exp (θ*I))‖^2) (fun θ _ => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb _ (hn θ)) 2)
  rw [Real.norm_eq_abs, sub_zero, abs_of_pos hπ] at ha
  rw [inv_mul_le_iff₀ hπ, mul_comm (2*Real.pi) (M^2)]
  exact (le_abs_self _).trans ha

def energyLimit : ℚ := 29271490/10^12
def residualCharge : ℚ := 32454058187/10^18
def polyCharge : ℚ := 1/10^13

set_option maxHeartbeats 1000000 in
private theorem small_exact :
    ((2254522/10^6)*energyLimit : ℚ)^2 * small⁻¹ ^ (2*(2*2500+1)) ≤
      residualCharge^2 * (1-small⁻¹^4) := by
  unfold small residualCharge energyLimit
  decide +kernel

set_option maxHeartbeats 1000000 in
private theorem large_exact :
    (81*growth^4780)^2 * large⁻¹ ^ (2*(2*2500+1)) ≤
      polyCharge^2 * (1-large⁻¹^4) := by
  unfold growth large polyCharge
  decide +kernel

/-- Starting at odd degree 5001, with no numerical coefficient or
head-energy assumptions. -/
theorem split_tail {h e p : ℕ → ℝ} (hs : ∀ n, h n = e n + p n)
    (he : OnCircle e small ((2254522/10^6)*energyLimit))
    (hp : OnCircle p large (81*(growth : ℝ)^4780)) :
    Summable (fun n => |h (n+2500)|) ∧
      (∑' n, |h (n+2500)|) < 32454158188/10^18 := by
  have ha := small_exact
  have hb := large_exact
  have hc := (Rat.cast_le (K := ℝ)).mpr ha
  have hd := (Rat.cast_le (K := ℝ)).mpr hb
  push_cast at hc hd
  obtain ⟨ie,ae⟩ := he.tail (K := 2500) (by norm_num [small]) (by norm_num [residualCharge]) hc
  obtain ⟨ip,ap⟩ := hp.tail (K := 2500) (by norm_num [large]) (by norm_num [polyCharge]) hd
  have hle (n : ℕ) : |h (n+2500)| ≤ |e (n+2500)| + |p (n+2500)| := by
    rw [hs]
    exact abs_add_le _ _
  have ih := Summable.of_nonneg_of_le (fun n => abs_nonneg _) hle (ie.add ip)
  refine ⟨ih, lt_of_le_of_lt (ih.tsum_le_tsum hle (ie.add ip)) ?_⟩
  rw [ie.tsum_add ip]
  exact lt_of_le_of_lt (add_le_add ae ap) (by norm_num [residualCharge,polyCharge])

/-- A common interface for all three choices of the second rate. -/
def Split (h : ℕ → ℝ) : Prop :=
  ∃ e p : ℕ → ℝ, (∀ n, h n = e n + p n) ∧
    OnCircle e small ((2254522/10^6)*energyLimit) ∧
    OnCircle p large (81*(growth : ℝ)^4780)

theorem Split.tail {h : ℕ → ℝ} (s : Split h) :
    Summable (fun n => |h n|) ∧ (∑' n, |h (n+2500)|) < 32454158188/10^18 := by
  obtain ⟨e,p,hs,he,hp⟩ := s
  have ht := split_tail hs he hp
  exact ⟨(summable_nat_add_iff 2500).mp ht.1, ht.2⟩

end Grothe.Upper.Reflected
