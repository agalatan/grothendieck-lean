import Grothe.LowerAnalytic.HalfTiltSectorPanelBernstein

/-!
# An interval certificate for a translation slab

The input contains the ordinary monomial coefficients, including the
cubic coefficient before multiplication by the amplitude. At the top
amplitude S we test the entire closed unit ball of slopes. Replacing x
by (s/S)x then covers all intermediate amplitudes, including zero.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval Finset

structure Matrices (n : ℕ) (α : Type) where
  M : Mat n (Fin 10 → α)
  C : Fin 4 → Mat n (Fin 10 → α)

variable {n : ℕ}

def Encloses (B : Matrices n Ival) (A : Matrices n ℝ) : Prop :=
  (∀ i l d, mem (A.M i l d) (B.M i l d)) ∧
  (∀ k i l d, mem (A.C k i l d) (B.C k i l d))

private def controls (a b S R : ℚ) (M : Mat n (Fin 10 → Ival))
    (C : Fin 4 → Mat n (Fin 10 → Ival)) : Bool :=
  let T := weightsI a b
  let u := ofRatI S
  decide (0 < S) && decide (∀ j : Fin 10,
    test R (storeMat fun i l ↦ controlI (T.fn j) (M i l)).fn
      (keep fun k ↦ storeMat fun i l ↦ mulI u (controlI (T.fn j) (C k i l))).mats = true)

/-- Materialize the input once, shared across the ten controls. -/
def check (a b S R : ℚ) (B : Matrices n Ival) : Bool :=
  let M := storeMat fun i l ↦ keep (B.M i l)
  let C := keep fun k ↦ storeMat fun i l ↦ keep (B.C k i l)
  controls a b S R (fun i l ↦ (M.fn i l).fn) (fun k i l ↦ (C.mats k i l).fn)

private theorem check_eq (a b S R : ℚ) (B : Matrices n Ival) :
    check a b S R B = controls a b S R B.M B.C := by
  unfold check
  refine congrArg₂ (controls (n := n) a b S R) ?_ ?_
  · funext i l j
    simp only [storeMat_apply, keep_apply]
  · funext k i l j
    simp only [Cache.mats, keep_apply, storeMat_apply]

private theorem storeTensor_eq {α : Type} (C : Fin 4 → Mat n α) :
    (keep fun k ↦ storeMat (C k)).mats = C := by
  funext k i l
  simp only [Cache.mats, keep_apply, storeMat_apply]

private theorem storeMat_eq {α : Type} (B : Mat n α) : (storeMat B).fn = B :=
  funext fun i ↦ funext (storeMat_apply B i)

private theorem slope_bound {S s : ℝ} (hS : 0 < S) (hs : s ∈ Set.Icc (0 : ℝ) S)
    (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1) : ∑ k, (s/S*x k)^2 ≤ 1 := by
  simp only [mul_pow, ← mul_sum]
  exact (mul_le_of_le_one_right (sq_nonneg _) hx).trans
    (pow_le_one₀ (div_nonneg hs.1 hS.le) ((div_le_one hS).mpr hs.2))

set_option maxHeartbeats 800000 in
private theorem control_bound {a b S R : ℚ} {B : Matrices n Ival} {A : Matrices n ℝ}
    (hc : check a b S R B = true) (h : Encloses B A)
    {s : ℝ} (hs : s ∈ Set.Icc (0 : ℝ) S) (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1)
    (y : Fin n → ℝ) (j : Fin 10) :
    form2 (fun i l ↦ coeff a b j (A.M i l)) y +
      s * ∑ k, x k * form2 (fun i l ↦ coeff a b j (A.C k i l)) y ≤
        (R : ℝ) * ∑ i, y i^2 := by
  rw [check_eq] at hc
  simp only [controls, Bool.and_eq_true, decide_eq_true_eq, storeTensor_eq, storeMat_eq] at hc
  have hS : 0 < (S : ℝ) := by exact_mod_cast hc.1
  have hh := test_sound (hc.2 j)
    (M := fun i l ↦ coeff a b j (A.M i l))
    (C := fun k i l ↦ (S : ℝ) * coeff a b j (A.C k i l))
    (fun i l ↦ coeff_mem (h.1 i l) a b j)
    (fun k i l ↦ mem_mul (mem_ofRatI S) (coeff_mem (h.2 k i l) a b j))
    (fun k ↦ s/S*x k) (slope_bound hS hs x hx) y
  refine le_trans (le_of_eq ?_) hh
  congr 1
  rw [mul_sum]
  refine sum_congr rfl fun k _ ↦ ?_
  rw [form_scale (S : ℝ) (fun i l ↦ coeff a b j (A.C k i l))]
  field_simp

private theorem interpolate {t s r : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1)
    (x : Fin 4 → ℝ) (m : Fin 10 → ℝ) (c : Fin 4 → Fin 10 → ℝ)
    (h : ∀ j, m j + s * ∑ k, x k * c k j ≤ r) :
    (∑ j, weight t j * m j) + s * ∑ k, x k * ∑ j, weight t j * c k j ≤ r := by
  have he := sum_le_sum (s := univ) fun j _ ↦
    mul_le_mul_of_nonneg_left (h j) (weight_nonneg ht ht' j)
  rw [← sum_mul, weight_sum, one_mul] at he
  refine le_trans (le_of_eq ?_) he
  simp only [mul_add, mul_sum, sum_add_distrib]
  congr 1
  rw [sum_comm]
  refine sum_congr rfl fun j _ ↦ sum_congr rfl fun k _ ↦ ?_
  ring

private theorem param {a b w : ℝ} (h : w ∈ Set.Icc a b) :
    ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ (1-t)*a+t*b = w := by
  obtain ⟨hl,hu⟩ := h
  rcases (hl.trans hu).eq_or_lt with he | he
  · exact ⟨0, le_rfl, zero_le_one, by rw [← hl.antisymm (hu.trans_eq he.symm)]; ring⟩
  have hd := sub_pos.mpr he
  exact ⟨(w-a)/(b-a), div_nonneg (sub_nonneg.mpr hl) hd.le,
    (div_le_one hd).mpr (sub_le_sub hu le_rfl), by field_simp; ring⟩

theorem check_sound {a b S R : ℚ} {B : Matrices n Ival} {A : Matrices n ℝ}
    (hc : check a b S R B = true) (h : Encloses B A)
    {w s : ℝ} (hw : w ∈ Set.Icc (a : ℝ) b) (hs : s ∈ Set.Icc (0 : ℝ) S)
    (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1) (y : Fin n → ℝ) :
    form2 (fun i l ↦ eval (A.M i l) w) y +
      s * ∑ k, x k * form2 (fun i l ↦ eval (A.C k i l) w) y ≤
        (R : ℝ) * ∑ i, y i^2 := by
  obtain ⟨t,ht,ht',rfl⟩ := param hw
  simp_rw [form_eval _ y a b t]
  exact interpolate ht ht' x (fun j ↦ form2 (fun i l ↦ coeff a b j (A.M i l)) y)
    (fun k j ↦ form2 (fun i l ↦ coeff a b j (A.C k i l)) y)
    (control_bound hc h hs x hx y)

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
