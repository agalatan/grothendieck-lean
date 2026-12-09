import Grothe.LowerAnalytic.HalfTiltSectorReduce
import Mathlib.Data.Nat.Choose.Multinomial
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Multiplicity-weighted sextic residuals

At each degree k the multinomial theorem expands the kth power of the
squared norm. Thus a subfamily of distinct monomials of degrees zero
through six has weighted squared sum at most seven. Cauchy–Schwarz bounds
the residual using an exact rational sum of squares divided by word
multiplicities. No enumeration of the million ordered sextic words is needed.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS

namespace Word

def counts (w : Word) (i : Fin 10) : ℕ := w.count i

def mult (w : Word) : ℕ := Nat.multinomial Finset.univ (counts w)

theorem mult_pos (w : Word) : 0 < mult w := Nat.multinomial_pos _ _

theorem counts_sum (w : Word) : ∑ i, counts w i = w.length := by
  rw [← List.sum_toFinset_count_eq_length w]
  unfold counts
  symm
  exact Finset.sum_subset (Finset.subset_univ _) fun i _ hi ↦
    List.count_eq_zero_of_not_mem (by simpa using hi)

theorem eval_counts (w : Word) (x : Fin 10 → ℝ) :
    eval w x ^ 2 = ∏ i, (x i ^ 2) ^ counts w i := by
  rw [eval, Finset.prod_list_map_count, ← Finset.prod_pow]
  have he (i : Fin 10) : (x i ^ w.count i)^2 = (x i^2)^counts w i := by
    rw [← pow_mul, Nat.mul_comm, pow_mul]; rfl
  simp_rw [he]
  refine Finset.prod_subset (Finset.subset_univ _) fun i _ hi ↦ ?_
  rw [counts, List.count_eq_zero_of_not_mem (by simpa using hi), pow_zero]

theorem sorted_inj {v w : Word} (hv : sort v = v) (hw : sort w = w)
    (he : counts v = counts w) : v = w := by
  have hp : v.Perm w := List.perm_iff_count.mpr fun i ↦ congrFun he i
  have hs (u : Word) (hu : sort u = u) : u.Pairwise (· ≤ ·) := by
    rw [← hu]
    exact List.pairwise_mergeSort' (· ≤ ·) u
  exact hp.eq_of_pairwise' (hs v hv) (hs w hw)

end Word

namespace Poly

/-- An executable support check. The order lets us verify distinctness
by comparing successive words. -/
def valid (p : Poly) : Bool :=
  decide ((p.map Prod.fst).IsChain (· < ·)) &&
    p.all fun t ↦ decide (t.1.length ≤ 6 ∧ Word.sort t.1 = t.1)

theorem valid_spec {p : Poly} (h : valid p = true) :
    (p.map Prod.fst).Nodup ∧ ∀ t ∈ p, t.1.length ≤ 6 ∧ Word.sort t.1 = t.1 := by
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  exact ⟨(List.isChain_iff_pairwise.mp h.1).imp fun he ↦ ne_of_lt he, h.2⟩

private theorem level {p : Poly} (h : valid p = true)
    (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) (k : ℕ) :
    (∑ t ∈ p.toFinset.filter (fun t ↦ t.1.length = k),
      (Word.mult t.1 : ℝ)*Word.eval t.1 x ^ 2) ≤ 1 := by
  have hm := valid_spec h
  have he : (∑ a ∈ Finset.piAntidiag (Finset.univ : Finset (Fin 10)) k,
      (Nat.multinomial Finset.univ a : ℝ) * ∏ i, (x i^2)^a i) = 1 := by
    rw [← Finset.sum_pow_eq_sum_piAntidiag, hx, one_pow]
  rw [← he]
  apply Finset.sum_le_sum_of_injOn (fun t ↦ Word.counts t.1)
  · intro a ha b hb hab
    have ha' := List.mem_toFinset.mp (Finset.mem_filter.mp ha).1
    have hb' := List.mem_toFinset.mp (Finset.mem_filter.mp hb).1
    exact List.inj_on_of_nodup_map hm.1 ha' hb'
      (Word.sorted_inj (hm.2 a ha').2 (hm.2 b hb').2 hab)
  · intro a ha
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp ha
    exact Finset.mem_piAntidiag.mpr ⟨(Word.counts_sum _).trans (Finset.mem_filter.mp ht).2,
      fun i _ ↦ Finset.mem_univ _⟩
  · intro t _
    rw [Word.eval_counts]
    exact le_rfl
  · intro a _ _
    positivity

theorem frame {p : Poly} (h : valid p = true)
    (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) :
    (∑ t ∈ p.toFinset, (Word.mult t.1 : ℝ)*Word.eval t.1 x ^ 2) ≤ 7 := by
  have hm (t : Word × ℚ) (ht : t ∈ p.toFinset) : t.1.length ∈ Finset.range 7 :=
    Finset.mem_range.mpr (Nat.lt_succ_of_le ((valid_spec h).2 t (List.mem_toFinset.mp ht)).1)
  rw [← Finset.sum_fiberwise_of_maps_to (g := fun t ↦ t.1.length) hm]
  exact (Finset.sum_le_sum (fun k _ ↦ level h x hx k)).trans (by norm_num)

def energy (p : Poly) : ℚ := (p.map fun t ↦ t.2^2 / (Word.mult t.1 : ℚ)).sum

theorem residual_bound (p : Poly) (r : ℚ) (h : valid p = true)
    (hr : 0 ≤ r) (he : 7 * energy p ≤ r^2) (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1) :
    |eval p x| ≤ (r : ℝ) := by
  have hp : p.Nodup := List.Nodup.of_map _ (valid_spec h).1
  let a (t : Word × ℚ) := (t.2 : ℝ) / Real.sqrt (Word.mult t.1)
  let b (t : Word × ℚ) := Real.sqrt (Word.mult t.1) * Word.eval t.1 x
  have hm (t : Word × ℚ) : 0 < (Word.mult t.1 : ℝ) := by exact_mod_cast Word.mult_pos t.1
  have h₀ : (∑ t ∈ p.toFinset, a t*b t) = eval p x := by
    unfold eval
    rw [← List.sum_toFinset _ hp]
    refine Finset.sum_congr rfl fun t _ ↦ ?_
    unfold a b
    rw [← mul_assoc, div_mul_cancel₀ _ (Real.sqrt_pos.mpr (hm t)).ne']
  have h₁ : (∑ t ∈ p.toFinset, a t^2) = (energy p : ℝ) := by
    unfold energy
    rw [← List.sum_toFinset _ hp, Rat.cast_sum]
    refine Finset.sum_congr rfl fun t _ ↦ ?_
    simp only [a, div_pow, Real.sq_sqrt (hm t).le, Rat.cast_div, Rat.cast_pow, Rat.cast_natCast]
  have h₂ : (∑ t ∈ p.toFinset, b t^2) ≤ 7 := by
    refine le_trans (Finset.sum_le_sum (s := p.toFinset) fun t _ ↦ ?_) (frame h x hx)
    simp only [b, mul_pow, Real.sq_sqrt (hm t).le, le_refl]
  have hc := Finset.sum_mul_sq_le_sq_mul_sq p.toFinset a b
  rw [h₀, h₁] at hc
  have ha : 0 ≤ (energy p : ℝ) := by rw [← h₁]; positivity
  have he' : (7 : ℝ) * energy p ≤ (r : ℝ)^2 := by exact_mod_cast he
  apply le_of_sq_le_sq _ (by exact_mod_cast hr)
  rw [sq_abs]
  exact hc.trans ((mul_le_mul_of_nonneg_left h₂ ha).trans ((mul_comm _ _).le.trans he'))

end Poly

end Grothe.LowerAnalytic.HalfTilt.SectorSOS
