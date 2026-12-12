-- Grothe/Upper/Reflected/Mixture.lean
import Grothe.Upper.Reflected.Pairing

/-!
# Five-channel transfer with unequal cutoffs

Absolute values are taken after adding the signed polynomial prefixes.
The error of each channel covers its own prefix and its own omitted tail.
The hypotheses on the Gaussian kernels and finite transform are explicit.
Agent-ID: codex-0ee5, #1346.
-/

set_option warningAsError true

open Finset Grothe.Upper.Optima
namespace Grothe.Upper.Reflected

noncomputable section

def weight (i : Fin 5) : ℝ :=
  (![32847049053,785674343941729,38199557623944,109471777028776,66621474356498] i : ℝ) / 10^15

def count : Fin 5 → ℕ := ![251,1450,2500,2500,2500]

def headError (i : Fin 5) : ℝ := if i = 0 then 0 else 2/10^9

def tailError (i : Fin 5) : ℝ :=
  if i = 0 then 28585964/10^15 else if i = 1 then 149584648/10^15 else 32454158188/10^18

def mix (p : Fin 5 → ℕ → ℝ) (n : ℕ) := ∑ i, weight i * p i n

lemma weight_nonneg (i : Fin 5) : 0 ≤ weight i := by
  fin_cases i <;> norm_num [weight]

lemma weight_sum : ∑ i, weight i = 1 := by
  norm_num [weight, Fin.sum_univ_succ]

lemma weighted_error : ∑ i, weight i * (headError i + tailError i) < 126480386174/10^18 := by
  norm_num [weight, headError, tailError, Fin.sum_univ_succ]

/-- Channel-specific cutoffs, including the zero padding needed for
cancellations between prefixes of unequal lengths. -/
structure Prefix (h p : Fin 5 → ℕ → ℝ) : Prop where
  padded : ∀ i n, count i ≤ n → p i n = 0
  error : ∀ i, ∑ n ∈ range (count i), |h i n - p i n| ≤ headError i
  linear : 712082661404448021/10^18 ≤ mix p 0
  nonlinear : ∑ n ∈ range 2500, |mix p n - if n = 0 then mix p 0 else 0| ≤ 250050921633/10^18

variable {h p : Fin 5 → ℕ → ℝ}

private theorem Prefix.error_sum (hp : Prefix h p) (i : Fin 5)
    (hi : Summable fun n => |h i n|) (ht : ∑' n, |h i (n + count i)| ≤ tailError i) :
    Summable (fun n => |h i n - p i n|) ∧
      ∑' n, |h i n - p i n| ≤ headError i + tailError i := by
  have he : (fun n => |h i (n + count i) - p i (n + count i)|) =
      fun n => |h i (n + count i)| := by
    funext n
    rw [hp.padded i _ (Nat.le_add_left _ _), sub_zero]
  have hs : Summable (fun n => |h i n - p i n|) := by
    rw [← summable_nat_add_iff (count i)]
    change Summable (fun n => |h i (n + count i) - p i (n + count i)|)
    rw [he]
    exact (summable_nat_add_iff _).mpr hi
  refine ⟨hs, ?_⟩
  rw [← hs.sum_add_tsum_nat_add (count i), he]
  exact add_le_add (hp.error i) ht

theorem Prefix.mixture_error (hp : Prefix h p) (hi : ∀ i, Summable fun n => |h i n|)
    (ht : ∀ i, ∑' n, |h i (n + count i)| ≤ tailError i) :
    |mix h 0 - mix p 0| + ∑' n, |mix h (n+1)| ≤
      250050921633/10^18 + 126480386174/10^18 := by
  let ε (i : Fin 5) (n : ℕ) := weight i * |h i n - p i n|
  let d (n : ℕ) := |mix p n - if n = 0 then mix p 0 else 0|
  let g (n : ℕ) := |mix h n - if n = 0 then mix p 0 else 0|
  have hε (i : Fin 5) : Summable (ε i) :=
    (hp.error_sum i (hi i) (ht i)).1.mul_left _
  have hd0 (n : ℕ) (hn : n ∉ range 2500) : d n = 0 := by
    have hu : 2500 ≤ n := Nat.le_of_not_gt (fun h => hn (mem_range.mpr h))
    have hcnt (i : Fin 5) : count i ≤ n :=
      le_trans (by fin_cases i <;> decide : count i ≤ 2500) hu
    have hz : mix p n = 0 := sum_eq_zero fun i _ => by rw [hp.padded i n (hcnt i), mul_zero]
    simp [d, hz, show n ≠ 0 by omega]
  have hd : Summable d := summable_of_ne_finset_zero hd0
  have hε' : Summable (fun n => ∑ i, ε i n) := summable_sum fun i _ => hε i
  have hle (n : ℕ) : g n ≤ d n + ∑ i, ε i n := by
    have hdiff : |mix h n - mix p n| ≤ ∑ i, ε i n := by
      unfold mix
      rw [← sum_sub_distrib]
      exact (abs_sum_le_sum_abs _ _).trans_eq (sum_congr rfl fun i _ => by
        rw [← mul_sub, abs_mul, abs_of_nonneg (weight_nonneg i)])
    unfold g d
    rw [show mix h n - (if n = 0 then mix p 0 else 0) =
      (mix p n - if n = 0 then mix p 0 else 0) + (mix h n - mix p n) by ring]
    exact (abs_add_le _ _).trans (add_le_add le_rfl hdiff)
  have hg := Summable.of_nonneg_of_le (fun n => abs_nonneg _) hle (hd.add hε')
  have heq : |mix h 0 - mix p 0| + ∑' n, |mix h (n+1)| = ∑' n, g n := by
    rw [hg.tsum_eq_zero_add]
    simp
  rw [heq]
  refine (hg.tsum_le_tsum hle (hd.add hε')).trans ?_
  rw [hd.tsum_add hε', tsum_eq_sum hd0, Summable.tsum_finsetSum (fun i _ => hε i)]
  refine add_le_add hp.nonlinear (le_trans (sum_le_sum ?_) weighted_error.le)
  intro i _
  unfold ε
  rw [tsum_mul_left]
  exact mul_le_mul_of_nonneg_left (hp.error_sum i (hi i) (ht i)).2 (weight_nonneg i)

/-- Conditional transfer from the analytic kernels and the signed finite
prefixes. The hypotheses keep the remaining Gaussian work visible. -/
theorem upper_of_prefix (hp : Prefix h p)
    (hi₀ : Summable fun n => |h 0 n|) (hi₁ : Summable fun n => |h 1 n|)
    (hdom : ∀ i, DominatedKernel (radialKernel (h i)))
    (ht₀ : ∑' n, |h 0 (n + 251)| ≤ 28585964/10^15)
    (ht₁ : ∑' n, |h 1 (n + 1450)| ≤ 149584648/10^15)
    (h₂ : Split (h 2)) (h₃ : Split (h 3)) (h₄ : Split (h 4)) :
    complexGrothendieckConstant < 1404332085271/10^12 := by
  have hi (i : Fin 5) : Summable fun n => |h i n| := by
    fin_cases i
    · exact hi₀
    · exact hi₁
    · exact h₂.tail.1
    · exact h₃.tail.1
    · exact h₄.tail.1
  have ht (i : Fin 5) : ∑' n, |h i (n + count i)| ≤ tailError i := by
    fin_cases i
    · exact ht₀
    · exact ht₁
    · exact h₂.tail.2.le
    · exact h₃.tail.2.le
    · exact h₄.tail.2.le
  have hs : Summable fun n => |mix h n| := summable_convex_comb weight hi
  have hm : DominatedKernel (radialKernel (mix h)) :=
    dominatedKernel_congr_ball (dominatedKernel_convex_comb weight_nonneg weight_sum hdom)
      fun _ hz => (radialKernel_convex_comb weight hi hz).symm
  have hδ : 250050921633/10^18 + 126480386174/10^18 < mix p 0 :=
    lt_of_lt_of_le (by norm_num) hp.linear
  apply constant_lt_of_upperBelow
  refine ⟨_, transfer _ hs hm hδ (hp.mixture_error hi ht), ?_⟩
  rw [div_lt_iff₀ (sub_pos.mpr hδ)]
  linarith only [hp.linear]

end
end Grothe.Upper.Reflected
