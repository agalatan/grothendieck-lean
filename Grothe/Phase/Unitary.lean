-- Grothe/Phase/Unitary.lean
import Mathlib.Analysis.InnerProductSpace.LinearMap
import Mathlib.Analysis.SpecialFunctions.Complex.CircleAddChar
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Two settings on one side of a phase game

For two Alice observables, a scalar bound holds even for commuting operators on
an arbitrary complex inner product space.  Pass to the relative unitary and take
finite Fourier sums of its orbits.  The two sums have lengths `N + 1` and `N`:
the diagonal and first off-diagonal of the resulting inner products both have
exactly `N` terms, with no wrap-around.  The estimate loses only one boundary
term, independently of `N`.  No relation between Bob's observables is needed.
-/

namespace Grothe.Phase

open Finset
open ZMod (stdAddChar isPrimitive_stdAddChar)
open scoped ComplexConjugate

noncomputable section

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  {M : ℕ} [NeZero M]

private def orbit (W : H ≃ₗᵢ[ℂ] H) (L : ℕ) (x : H) (k : ZMod M) : H :=
  ∑ i ∈ range L, stdAddChar ((i : ZMod M) * k) • (W : H → H)^[i] x

private lemma char_sum {l i : ℕ} (hl : l < M) (hi : i < M) :
    ∑ k : ZMod M, stdAddChar (((l : ZMod M) - (i : ZMod M)) * k) =
      if i = l then (M : ℂ) else 0 := by
  split_ifs with h
  · simp [h, AddChar.map_zero_eq_one]
  · have hne : (l : ZMod M) - (i : ZMod M) ≠ 0 := by
      intro he
      have hh := congrArg ZMod.val (sub_eq_zero.mp he)
      rw [ZMod.val_natCast_of_lt hl, ZMod.val_natCast_of_lt hi] at hh
      exact h hh.symm
    exact AddChar.sum_eq_zero_of_ne_one (isPrimitive_stdAddChar M hne)

private lemma orbit_pair (W : H ≃ₗᵢ[ℂ] H) (x y : H)
    {d L N : ℕ} (hd : d + N ≤ L) (hL : L ≤ M) :
    ∑ k : ZMod M, stdAddChar ((d : ZMod M) * k) * inner ℂ (orbit W L x k) (orbit W N y k) =
      (M : ℂ) * N * inner ℂ ((W : H → H)^[d] x) y := by
  have hiw (r : ℕ) (v w : H) :
      inner ℂ ((W : H → H)^[r] v) ((W : H → H)^[r] w) = inner ℂ v w := by
    induction r with
    | zero => rfl
    | succ r ih => rw [Function.iterate_succ_apply', Function.iterate_succ_apply',
        W.inner_map_map, ih]
  unfold orbit
  simp_rw [inner_sum, sum_inner, inner_smul_right, inner_smul_left, mul_sum]
  rw [sum_comm]
  calc
    _ = ∑ _j ∈ range N, (M : ℂ) * inner ℂ ((W : H → H)^[d] x) y := by
      refine sum_congr rfl fun j hj => ?_
      have hj' := mem_range.mp hj
      rw [sum_comm]
      have hterm (i : ℕ) (hi : i ∈ range L) :
          ∑ k : ZMod M, stdAddChar ((d : ZMod M) * k) *
            (stdAddChar ((j : ZMod M) * k) * (conj (stdAddChar ((i : ZMod M) * k)) *
              inner ℂ ((W : H → H)^[i] x) ((W : H → H)^[j] y))) =
            (if i = d + j then (M : ℂ) else 0) *
              inner ℂ ((W : H → H)^[i] x) ((W : H → H)^[j] y) := by
        have hi' := mem_range.mp hi
        simp_rw [← mul_assoc, ← AddChar.map_neg_eq_conj, ← AddChar.map_add_eq_mul,
          ← neg_mul, ← add_mul, ← Nat.cast_add, ← sub_eq_add_neg, ← sum_mul]
        rw [char_sum (by omega) (by omega)]
      rw [sum_congr rfl hterm]
      simp only [ite_mul, zero_mul, sum_ite_eq', mem_range, show d + j < L by omega, ite_true]
      rw [Nat.add_comm d j, Function.iterate_add_apply, hiw]
    _ = _ := by rw [sum_const, card_range, nsmul_eq_mul]; ring

private lemma orbit_sq (W : H ≃ₗᵢ[ℂ] H) (x : H) (hx : ‖x‖ = 1) {L : ℕ} (hL : L ≤ M) :
    ∑ k : ZMod M, ‖orbit W L x k‖ ^ 2 = (M : ℝ) * L := by
  have h := orbit_pair W x x (d := 0) (N := L) (by omega) hL
  simp only [Nat.cast_zero, zero_mul, AddChar.map_zero_eq_one, one_mul,
    Function.iterate_zero_apply, inner_self_eq_norm_sq_to_K, hx, RCLike.ofReal_one,
    one_pow, mul_one] at h
  apply Complex.ofReal_injective
  push_cast
  exact h

private lemma orbit_map (W B : H ≃ₗᵢ[ℂ] H) (hc : Function.Commute W B)
    (L : ℕ) (y : H) (k : ZMod M) :
    B (orbit W L y k) = orbit W L (B y) k := by
  simp only [orbit, map_sum, map_smul]
  refine sum_congr rfl fun i _ => ?_
  rw [hc.symm.iterate_right i y]

private lemma orbit_column (W B : H ≃ₗᵢ[ℂ] H) (hc : Function.Commute W B)
    (x y : H) (a b : ℂ) {N : ℕ} (hN : N + 1 = M) :
    ∑ k : ZMod M, (a + b * stdAddChar k) *
        inner ℂ (orbit W M x k) (B (orbit W N y k)) =
      (M : ℂ) * N * (a * inner ℂ x (B y) + b * inner ℂ (W x) (B y)) := by
  have ha := orbit_pair W x (B y) (d := 0) (N := N) (by omega) (le_refl M)
  have hb := orbit_pair W x (B y) (d := 1) (N := N) (by omega) (le_refl M)
  simp only [Nat.cast_zero, zero_mul, AddChar.map_zero_eq_one, one_mul,
    Function.iterate_zero_apply] at ha
  simp only [Nat.cast_one, one_mul, Function.iterate_one] at hb
  simp_rw [orbit_map W B hc, add_mul, mul_assoc, sum_add_distrib, ← mul_sum, ha, hb]
  ring

variable {n : ℕ} {C : ℝ} (a b : Fin n → ℂ)

private lemma column_bound (h : ∀ w : ℂ, ‖w‖ = 1 → ∑ j, ‖a j + b j * w‖ ≤ C)
    (B : Fin n → H ≃ₗᵢ[ℂ] H) (x y : H) (w : ℂ) (hw : ‖w‖ = 1) :
    ‖∑ j, (a j + b j * w) * inner ℂ x (B j y)‖ ≤ C * ((‖x‖ ^ 2 + ‖y‖ ^ 2) / 2) := by
  calc
    _ ≤ ∑ j, ‖a j + b j * w‖ * ((‖x‖ ^ 2 + ‖y‖ ^ 2) / 2) := by
      refine (norm_sum_le _ _).trans (sum_le_sum fun j _ => ?_)
      rw [norm_mul]
      refine mul_le_mul_of_nonneg_left ((norm_inner_le_norm x (B j y)).trans ?_) (norm_nonneg _)
      rw [(B j).norm_map]
      nlinarith [sq_nonneg (‖x‖ - ‖y‖)]
    _ ≤ _ := by
      rw [← sum_mul]
      exact mul_le_mul_of_nonneg_right (h w hw) (by positivity)

private lemma relative_bound (h : ∀ w : ℂ, ‖w‖ = 1 → ∑ j, ‖a j + b j * w‖ ≤ C)
    (W : H ≃ₗᵢ[ℂ] H) (B : Fin n → H ≃ₗᵢ[ℂ] H) (hc : ∀ j, Function.Commute W (B j))
    (x y : H) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    ‖∑ j, (a j * inner ℂ x (B j y) + b j * inner ℂ (W x) (B j y))‖ ≤ C := by
  let S := ∑ j, (a j * inner ℂ x (B j y) + b j * inner ℂ (W x) (B j y))
  change ‖S‖ ≤ C
  by_contra! hgt
  obtain ⟨N, hN⟩ := exists_nat_gt ((C / 2) / (‖S‖ - C))
  have hstrict := (div_lt_iff₀ (sub_pos.mpr hgt)).mp hN
  let R := N + 1
  have : NeZero R := ⟨Nat.succ_ne_zero N⟩
  have hR : N + 1 = R := rfl
  have he : (R : ℂ) * N * S =
      ∑ k : ZMod R, ∑ j, (a j + b j * stdAddChar k) *
        inner ℂ (orbit W R x k) (B j (orbit W N y k)) := by
    rw [sum_comm]
    unfold S
    rw [mul_sum]
    exact sum_congr rfl fun j _ => (orbit_column W (B j) (hc j) x y (a j) (b j) hR).symm
  have hle : (R : ℝ) * N * ‖S‖ ≤ C * (((R : ℝ) * R + (R : ℝ) * N) / 2) := by
    calc
      _ = ‖(R : ℂ) * N * S‖ := by simp
      _ ≤ ∑ k : ZMod R,
          C * ((‖orbit W R x k‖ ^ 2 + ‖orbit W N y k‖ ^ 2) / 2) := by
        rw [he]
        refine (norm_sum_le _ _).trans (sum_le_sum fun k _ => ?_)
        exact column_bound a b h B _ _ _ (by simp [ZMod.stdAddChar_apply])
      _ = _ := by
        rw [← mul_sum, ← sum_div, sum_add_distrib, orbit_sq W x hx (le_refl R),
          orbit_sq W y hy (show N ≤ R by omega)]
  have hr : 0 < (R : ℝ) := by unfold R; positivity
  have heq : (R : ℝ) = N + 1 := by unfold R; simp
  have hb := mul_lt_mul_of_pos_left hstrict hr
  rw [heq] at hb hle
  linarith

/-- Two phase observables on Alice's side do not give a quantum advantage.
The operators may act on a common space. Only cross-party commutation is required. -/
theorem commuting_bound (h : ∀ w : ℂ, ‖w‖ = 1 → ∑ j, ‖a j + b j * w‖ ≤ C)
    (U V : H ≃ₗᵢ[ℂ] H) (B : Fin n → H ≃ₗᵢ[ℂ] H)
    (hU : ∀ j, Function.Commute U (B j)) (hV : ∀ j, Function.Commute V (B j))
    (x y : H) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    ‖∑ j, (a j * inner ℂ (U x) (B j y) + b j * inner ℂ (V x) (B j y))‖ ≤ C := by
  let W := U.symm.trans V
  have hc (j) : Function.Commute W (B j) := by
    intro z
    have hu : U.symm (B j z) = B j (U.symm z) := by
      apply U.injective
      rw [U.apply_symm_apply, hU j, U.apply_symm_apply]
    change V (U.symm (B j z)) = B j (V (U.symm z))
    rw [hu, hV j]
  have hw : W (U x) = V x := by simp [W]
  simpa only [hw] using relative_bound a b h W B hc (U x) y (by simpa using hx) hy

end

end Grothe.Phase
