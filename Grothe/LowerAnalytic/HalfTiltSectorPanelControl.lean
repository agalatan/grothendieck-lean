import Grothe.LowerAnalytic.HalfTiltSectorPanelDominance

/-!
# A single translation control

For fixed interval matrices, form the sum of the four transpose products
once and try a finite list of positive Schur parameters. The matrix bound
then holds throughout the unit ball of slopes.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval SectorSOS Finset

variable {n : ℕ}

/-- Store the vector itself. A lambda closing over `Vector.ofFn f` can be
eta-expanded by the compiler and reconstruct the vector on each access. -/
structure Cache (n : ℕ) (α : Type) where
  data : Vector α n

def Cache.fn {α : Type} (v : Cache n α) (i : Fin n) : α := v.data[i.val]

def keep {α : Type} (f : Fin n → α) : Cache n α := ⟨Vector.ofFn f⟩

@[simp] theorem keep_apply {α : Type} (f : Fin n → α) (i : Fin n) : (keep f).fn i = f i := by
  simp [keep, Cache.fn]

structure Stored (n : ℕ) (α : Type) where
  rows : Cache n (Cache n α)

def Stored.fn {α : Type} (A : Stored n α) : Mat n α := fun i j ↦ (A.rows.fn i).fn j

def storeMat {α : Type} (A : Mat n α) : Stored n α := ⟨keep fun i ↦ keep (A i)⟩

@[simp] theorem storeMat_apply {α : Type} (A : Mat n α) (i j : Fin n) :
    (storeMat A).fn i j = A i j := by simp [storeMat, Stored.fn]

def Cache.mats {α : Type} (T : Cache 4 (Stored n α)) : Fin 4 → Mat n α :=
  fun k ↦ (T.fn k).fn

def sumBand (f : Fin n → Ival) : Ival :=
  let v := keep f
  ⟨∑ i, (v.fn i).lo, ∑ i, (v.fn i).hi⟩

theorem mem_sumBand {f : Fin n → Ival} {g : Fin n → ℝ} (h : ∀ i, mem (g i) (f i)) :
    mem (∑ i, g i) (sumBand f) := by
  simp only [mem, sumBand, keep_apply, Int.cast_sum, sum_mul]
  exact ⟨sum_le_sum fun i _ ↦ (h i).1, sum_le_sum fun i _ ↦ (h i).2⟩

theorem form_sum {ι : Type} [Fintype ι] (A : ι → Mat n ℝ) (y : Fin n → ℝ) :
    form2 (fun i j ↦ ∑ k, A k i j) y = ∑ k, form2 (A k) y := by
  simp only [form2, sum_mul, mul_sum]
  rw [sum_comm (f := fun k i ↦ ∑ j, y i * (A k i j * y j))]
  exact sum_congr rfl fun _ _ ↦ sum_comm

theorem form_scale (t : ℝ) (A : Mat n ℝ) (y : Fin n → ℝ) :
    form2 (fun i j ↦ t * A i j) y = t * form2 A y := by
  rw [form2, form2, mul_sum _ _ t]
  refine sum_congr rfl fun i _ ↦ ?_
  rw [mul_left_comm t (y i), mul_sum _ _ t]
  simp only [mul_assoc]

private theorem form_sub (A B : Mat n ℝ) (y : Fin n → ℝ) :
    form2 (fun i j ↦ A i j - B i j) y = form2 A y - form2 B y := by
  simp only [form2, sub_mul, sum_sub_distrib, mul_sub]

private theorem form_diag (t : ℝ) (y : Fin n → ℝ) :
    form2 (fun i j ↦ if i = j then t else 0) y = t * ∑ i, y i^2 := by
  simp only [form2, ite_mul, zero_mul, sum_ite_eq, mem_univ, ite_true, mul_sum]
  refine sum_congr rfl fun _ _ ↦ ?_
  ring

private noncomputable def response (C : Fin 4 → Mat n ℝ) : Mat n ℝ :=
  fun i j ↦ ∑ k, ∑ l, C k l i * C k l j

private theorem form_response (C : Fin 4 → Mat n ℝ) (y : Fin n → ℝ) :
    form2 (response C) y = responseSq C y := by
  unfold response responseSq
  rw [form_sum (fun k i j ↦ ∑ l, C k l i * C k l j)]
  refine sum_congr rfl fun k _ ↦ ?_
  rw [form_sum (fun l i j ↦ C k l i * C k l j)]
  refine sum_congr rfl fun l _ ↦ ?_
  rw [form2, sq, sum_mul_sum]
  refine sum_congr rfl fun i _ ↦ ?_
  rw [mul_sum]
  refine sum_congr rfl fun j _ ↦ ?_
  ring

def gramBand (C : Fin 4 → Mat n Ival) : Stored n Ival :=
  storeMat fun i j ↦ sumBand fun k ↦ sumBand fun l ↦ mulI (C k l i) (C k l j)

private theorem gram_mem {C : Fin 4 → Mat n ℝ} {B : Fin 4 → Mat n Ival}
    (h : ∀ k i j, mem (C k i j) (B k i j)) (i j : Fin n) :
    mem (response C i j) ((gramBand B).fn i j) := by
  rw [gramBand, storeMat_apply, response]
  exact mem_sumBand fun k ↦ mem_sumBand fun l ↦ mem_mul (h k l i) (h k l j)

def schurBand (R η : ℚ) (M G : Mat n Ival) : Stored n Ival :=
  let t := ofRatI (R-η/2)
  let u := ofRatI (1/(2*η))
  storeMat fun i j ↦ addI (addI (if i = j then t else zeroI) (negI (M i j)))
    (negI (mulI u (G i j)))

theorem schur_sound {R η : ℚ} {M : Mat n ℝ} {C : Fin 4 → Mat n ℝ}
    {B : Mat n Ival} {F : Fin 4 → Mat n Ival}
    (hM : ∀ i j, mem (M i j) (B i j)) (hC : ∀ k i j, mem (C k i j) (F k i j))
    (hc : Gram.check (lowMatrix (schurBand R η B (gramBand F).fn).fn) = true)
    (y : Fin n → ℝ) : form2 M y + responseSq C y / (2*(η : ℝ)) ≤
      ((R : ℝ)-η/2) * ∑ i, y i^2 := by
  let A : Mat n ℝ := fun i j ↦ if i = j then (R : ℝ)-η/2 else 0
  let U := 1/(2*(η : ℝ))
  have ht : ∀ i j, mem (A i j - M i j - U * response C i j)
      ((schurBand R η B (gramBand F).fn).fn i j) := by
    intro i j
    rw [schurBand, storeMat_apply, sub_eq_add_neg, sub_eq_add_neg]
    refine mem_add (mem_add ?_ (mem_neg (hM i j)))
      (mem_neg (mem_mul ?_ (gram_mem hC i j)))
    · unfold A
      split_ifs
      · simpa only [Rat.cast_sub, Rat.cast_div, Rat.cast_ofNat] using mem_ofRatI (R-η/2)
      · exact mem_zero
    · simpa only [U, Rat.cast_div, Rat.cast_one, Rat.cast_mul, Rat.cast_ofNat] using
        mem_ofRatI (1/(2*η))
  have hh := low_sound ht hc y
  rw [form_sub (fun i j ↦ A i j - M i j) (fun i j ↦ U * response C i j),
    form_sub A M, form_scale, form_response] at hh
  unfold A U at hh
  rw [form_diag, one_div, inv_mul_eq_div] at hh
  linarith only [hh]

def rates : List ℚ :=
  ([1,5,10,20,25,30,35,40,50,60,80,100,120,150,200,300,400] : List ℚ).map (· / 1000)

def test (R : ℚ) (B : Mat n Ival) (F : Fin 4 → Mat n Ival) : Bool :=
  let G := gramBand F
  rates.any fun η ↦ decide (0 < η) && Gram.check (lowMatrix (schurBand R η B G.fn).fn)

theorem test_sound {R : ℚ} {M : Mat n ℝ} {C : Fin 4 → Mat n ℝ}
    {B : Mat n Ival} {F : Fin 4 → Mat n Ival}
    (hc : test R B F = true) (hM : ∀ i j, mem (M i j) (B i j))
    (hC : ∀ k i j, mem (C k i j) (F k i j))
    (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1) (y : Fin n → ℝ) :
    form2 M y + ∑ k, x k * form2 (C k) y ≤ (R : ℝ) * ∑ i, y i^2 := by
  simp only [test, List.any_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨η,_,hη,hg⟩ := hc
  exact panel_schur M C (η := (η : ℝ)) (by exact_mod_cast hη)
    (schur_sound hM hC hg) x hx y

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
