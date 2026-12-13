import Grothe.LowerAnalytic.RadialTail.Concavity
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-!
# Rounding the exponential law to the right

The probability remaining after each step is rounded up. For a decreasing
integrand this can only reduce the lower sum. The induction retains the
excess survival probability times the current endpoint value.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Set Real
open Finset (range sum_range_zero sum_range_succ)

theorem exp_step {h : ℝ} (hh : 0 ≤ h) :
    exp (-h) ≤ 1 - h + h^2/2 := by
  rw [exp_neg, inv_le_iff_one_le_mul₀' (exp_pos h)]
  have hp : 0 ≤ 1-h+h^2/2 := by nlinarith [sq_nonneg (h-1)]
  linarith only [mul_le_mul_of_nonneg_right (quadratic_le_exp_of_nonneg hh) hp,
    sq_nonneg (h^2)]

theorem survival {w : ℕ → ℝ} {h : ℝ} (hh : 0 ≤ h) (h₀ : w 0 = 1)
    (step : ∀ i, w i*(1-h+h^2/2) ≤ w (i+1)) (n : ℕ) :
    exp (-(n*h)) ≤ w n := by
  induction n with
  | zero => simp [h₀]
  | succ n ih =>
    rw [Nat.cast_succ, add_mul, one_mul, neg_add, exp_add]
    exact (mul_le_mul ih (exp_step hh) (exp_pos _).le ((exp_pos _).le.trans ih)).trans (step n)

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {T : Ω → ℝ} {f : ℝ → ℝ}

private theorem piece {A : Set Ω} {r : ℝ} (hm : MeasurableSet A)
    (hi : Integrable (fun x ↦ f (T x)) μ) (hc : ∀ x ∈ A, r ≤ f (T x)) :
    μ.real A * r ≤ ∫ x in A, f (T x) ∂μ := by
  have hk : IntegrableOn (fun _ ↦ r) A μ := (integrable_const _).integrableOn
  have h := setIntegral_mono_on hk hi.integrableOn hm hc
  rwa [setIntegral_const, smul_eq_mul] at h

theorem lower_sum {h : ℝ} {w c : ℕ → ℝ} (hh : 0 ≤ h) (hm : Measurable T)
    (hd : ∀ x, 0 ≤ x → mass μ T x = 1-exp (-x)) (hf : Antitone f)
    (hn : ∀ x, 0 ≤ f x) (hi : Integrable (fun x ↦ f (T x)) μ)
    (h₀ : w 0 = 1) (hw : Antitone w) (step : ∀ i, w i*(1-h+h^2/2) ≤ w (i+1))
    (N : ℕ) (hc : ∀ i < N, c i ≤ f (((i+1 : ℕ) : ℝ)*h)) :
    ∑ i ∈ range N, (w i - w (i+1))*c i ≤ ∫ x, f (T x) ∂μ := by
  let A (i : ℕ) := {x | T x ≤ (i:ℝ)*h}
  have ha (i : ℕ) : MeasurableSet (A i) := measurableSet_le hm measurable_const
  have hd' (i : ℕ) : 0 ≤ μ.real (A i) + w i - 1 := by
    change 0 ≤ mass μ T (i*h) + w i - 1
    rw [hd _ (by positivity)]
    linarith only [survival hh h₀ step i]
  have hb (n : ℕ) (hn' : n ≤ N) :
      ∑ i ∈ range n, (w i - w (i+1))*c i + (μ.real (A n) + w n - 1)*f (n*h) ≤
        ∫ x in A n, f (T x) ∂μ := by
    induction n with
    | zero =>
      rw [sum_range_zero, zero_add, h₀, add_sub_cancel_right]
      exact piece (ha 0) hi (fun _ hx ↦ hf hx)
    | succ n ih =>
      have hs : (n:ℝ)*h ≤ ((n+1 : ℕ) : ℝ)*h :=
        mul_le_mul_of_nonneg_right (by exact_mod_cast Nat.le_succ n) hh
      have hsu : A n ⊆ A (n+1) := fun _ hx ↦ le_trans hx hs
      have hm' := (ha (n+1)).diff (ha n)
      have hdif := piece hm' hi (r := f (((n+1 : ℕ) : ℝ)*h)) (fun _ hx ↦ hf hx.1)
      rw [measureReal_sdiff hsu (ha n)] at hdif
      have hu := setIntegral_union disjoint_sdiff_right hm'
        (hi.integrableOn (s := A n)) hi.integrableOn
      rw [union_sdiff_cancel hsu] at hu
      rw [sum_range_succ, hu]
      linarith only [ih (by omega), hdif,
        mul_le_mul_of_nonneg_left (hf hs) (hd' n),
        mul_le_mul_of_nonneg_left (hc n hn') (sub_nonneg.mpr (hw (Nat.le_succ n)))]
  exact le_trans (le_add_of_nonneg_right (mul_nonneg (hd' N) (hn _)))
    ((hb N le_rfl).trans (setIntegral_le_integral hi (Filter.Eventually.of_forall fun _ ↦ hn _)))

end Grothe.LowerAnalytic.RadialTail.Angle
