import Grothe.LowerAnalytic.HalfTiltSectorPanelControl

/-!
# Schur tests with rational changes of the cubic tensor

Only the fully symmetric part of the even tensor contributes to its
diagonal cubic form. In the odd block the two matrix arguments coincide,
so only their symmetric part contributes. A certificate can alter the
other components before taking the transpose products in the Schur test.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Skew

open GrotheKernel Grothe.Interval SectorSOS Finset

variable {n : ℕ}

abbrev Tensor (n : ℕ) (α : Type) := Fin 4 → Mat n α

/-- Average over all six permutations of the three slots. -/
def sym (H : Tensor 4 ℚ) (k i j : Fin 4) : ℚ :=
  (H k i j + H k j i + H i k j + H i j k + H j k i + H j i k)/6

def evenShift (H : Tensor 4 ℚ) : Tensor 4 ℚ :=
  fun k i j ↦ H k i j - sym H k i j

def oddShift (H : Tensor n ℚ) : Tensor n ℚ :=
  fun k i j ↦ H k i j - H k j i

private noncomputable def value (C : Tensor n ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :=
  ∑ k, x k * form2 (C k) y

private theorem value_add (A B : Tensor n ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    value (fun k i j ↦ A k i j + B k i j) x y = value A x y + value B x y := by
  simp only [value, form2, add_mul, mul_add, sum_add_distrib]

private theorem value_sub (A B : Tensor n ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    value (fun k i j ↦ A k i j - B k i j) x y = value A x y - value B x y := by
  simp only [value, form2, sub_mul, mul_sub, sum_sub_distrib]

private theorem value_div (A : Tensor n ℝ) (r : ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    value (fun k i j ↦ A k i j / r) x y = value A x y / r := by
  simp only [value, form2, div_mul_eq_mul_div, ← Finset.sum_div, ← mul_div_assoc]

private theorem value_scale (A : Tensor n ℝ) (u : ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    value A (fun k ↦ u*x k) y = u * value A x y := by
  simp only [value, mul_assoc, mul_sum]

private theorem swap_first (A : Tensor 4 ℝ) (x : Fin 4 → ℝ) :
    value (fun k i j ↦ A i k j) x x = value A x x := by
  simp only [value, form2, mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun i _ ↦ sum_congr rfl fun k _ ↦ sum_congr rfl fun j _ ↦ ?_
  ring

private theorem swap_last (A : Tensor n ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    value (fun k i j ↦ A k j i) x y = value A x y := by
  unfold value
  refine sum_congr rfl fun k _ ↦ ?_
  congr 1
  simp only [form2, mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun i _ ↦ sum_congr rfl fun j _ ↦ ?_
  ring

private theorem sym_value (H : Tensor 4 ℚ) (x : Fin 4 → ℝ) :
    value (fun k i j ↦ (sym H k i j : ℝ)) x x =
      value (fun k i j ↦ (H k i j : ℝ)) x x := by
  let A : Tensor 4 ℝ := fun k i j ↦ H k i j
  have h₁ := swap_last A x x
  have h₂ := swap_first A x
  have h₃ := (swap_first (fun k i j ↦ A k j i) x).trans h₁
  have h₄ := (swap_last (fun k i j ↦ A i k j) x x).trans h₂
  have h₅ := (swap_first (fun k i j ↦ A j k i) x).trans h₄
  simp only [sym, Rat.cast_div, Rat.cast_ofNat, Rat.cast_add]
  change value (fun k i j ↦
    (A k i j + A k j i + A i k j + A i j k + A j k i + A j i k)/6) x x = value A x x
  rw [value_div, value_add, value_add, value_add, value_add, value_add, h₁, h₂, h₃, h₄, h₅]
  ring

private noncomputable def corrected (C : Tensor n ℝ) (J : Tensor n ℚ) : Tensor n ℝ :=
  fun k i j ↦ C k i j + (J k i j : ℝ)

private theorem even_value (C : Tensor 4 ℝ) (H : Tensor 4 ℚ) (x : Fin 4 → ℝ) :
    value (corrected C (evenShift H)) x x = value C x x := by
  change value (fun k i j ↦ C k i j + ((H k i j - sym H k i j : ℚ) : ℝ)) x x = _
  simp only [Rat.cast_sub]
  rw [value_add, value_sub, sym_value, sub_self, add_zero]

private theorem odd_value (C : Tensor n ℝ) (H : Tensor n ℚ)
    (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    value (corrected C (oddShift H)) x y = value C x y := by
  change value (fun k i j ↦ C k i j + ((H k i j - H k j i : ℚ) : ℝ)) x y = _
  simp only [Rat.cast_sub]
  rw [value_add, value_sub, swap_last (fun k i j ↦ (H k i j : ℝ)), sub_self, add_zero]

/-- With an explicit parameter the checker tests one positive rational.
With none supplied it uses the usual list of rates. -/
def testAt (R : ℚ) (B : Mat n Ival) (F : Tensor n Ival) : Option ℚ → Bool
  | none => test R B F
  | some η => decide (0 < η) && Gram.check (lowMatrix (schurBand R η B (gramBand F).fn).fn)

theorem testAt_sound {R : ℚ} {M : Mat n ℝ} {C : Tensor n ℝ}
    {B : Mat n Ival} {F : Tensor n Ival} {η : Option ℚ}
    (hc : testAt R B F η = true) (hM : ∀ i j, mem (M i j) (B i j))
    (hC : ∀ k i j, mem (C k i j) (F k i j))
    (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1) (y : Fin n → ℝ) :
    form2 M y + ∑ k, x k * form2 (C k) y ≤ (R : ℝ) * ∑ i, y i^2 := by
  cases η with
  | none => exact test_sound hc hM hC x hx y
  | some r =>
    rw [testAt, Bool.and_eq_true, decide_eq_true_eq] at hc
    exact panel_schur M C (η := (r : ℝ)) (by exact_mod_cast hc.1)
      (schur_sound hM hC hc.2) x hx y

private def shift (F : Tensor n Ival) (J : Tensor n ℚ) : Cache 4 (Stored n Ival) :=
  keep fun k ↦ storeMat fun i j ↦ addI (F k i j) (ofRatI (J k i j))

private theorem shift_mem {C : Tensor n ℝ} {F : Tensor n Ival}
    (hC : ∀ k i j, mem (C k i j) (F k i j)) (J : Tensor n ℚ) (k : Fin 4) (i j : Fin n) :
    mem (corrected C J k i j) ((shift F J).mats k i j) := by
  rw [Cache.mats, shift, keep_apply, storeMat_apply]
  exact mem_add (hC k i j) (mem_ofRatI (J k i j))

def testEven (R : ℚ) (B : Mat 4 Ival) (F : Tensor 4 Ival) (H : Tensor 4 ℚ)
    (η : Option ℚ) : Bool :=
  testAt R B (shift F (evenShift H)).mats η

def testOdd (R : ℚ) (B : Mat n Ival) (F : Tensor n Ival) (H : Tensor n ℚ)
    (η : Option ℚ) : Bool :=
  testAt R B (shift F (oddShift H)).mats η

/-- The diagonal cubic identity is unchanged when the first argument
is a scalar multiple of the other two. -/
theorem testEven_scaled {R : ℚ} {M : Mat 4 ℝ} {C : Tensor 4 ℝ}
    {B : Mat 4 Ival} {F : Tensor 4 Ival} {H : Tensor 4 ℚ} {η : Option ℚ}
    (hc : testEven R B F H η = true) (hM : ∀ i j, mem (M i j) (B i j))
    (hC : ∀ k i j, mem (C k i j) (F k i j))
    (u : ℝ) (x : Fin 4 → ℝ) (hx : ∑ k, (u*x k)^2 ≤ 1) :
    form2 M x + ∑ k, (u*x k) * form2 (C k) x ≤ (R : ℝ) * ∑ i, x i^2 := by
  have h := testAt_sound (η := η) (F := (shift F (evenShift H)).mats) hc hM
    (shift_mem hC (evenShift H)) (fun k ↦ u*x k) hx x
  change form2 M x + value (corrected C (evenShift H)) (fun k ↦ u*x k) x ≤ _ at h
  rw [value_scale, even_value, ← value_scale] at h
  exact h

theorem testEven_sound {R : ℚ} {M : Mat 4 ℝ} {C : Tensor 4 ℝ}
    {B : Mat 4 Ival} {F : Tensor 4 Ival} {H : Tensor 4 ℚ} {η : Option ℚ}
    (hc : testEven R B F H η = true) (hM : ∀ i j, mem (M i j) (B i j))
    (hC : ∀ k i j, mem (C k i j) (F k i j))
    (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1) :
    form2 M x + ∑ k, x k * form2 (C k) x ≤ (R : ℝ) * ∑ i, x i^2 := by
  simpa only [one_mul] using testEven_scaled hc hM hC 1 x (by simpa only [one_mul] using hx)

theorem testOdd_sound {R : ℚ} {M : Mat n ℝ} {C : Tensor n ℝ}
    {B : Mat n Ival} {F : Tensor n Ival} {H : Tensor n ℚ} {η : Option ℚ}
    (hc : testOdd R B F H η = true) (hM : ∀ i j, mem (M i j) (B i j))
    (hC : ∀ k i j, mem (C k i j) (F k i j))
    (x : Fin 4 → ℝ) (hx : ∑ k, x k^2 ≤ 1) (y : Fin n → ℝ) :
    form2 M y + ∑ k, x k * form2 (C k) y ≤ (R : ℝ) * ∑ i, y i^2 := by
  have h := testAt_sound (η := η) (F := (shift F (oddShift H)).mats) hc hM
    (shift_mem hC (oddShift H)) x hx y
  change form2 M y + value (corrected C (oddShift H)) x y ≤ _ at h
  rw [odd_value] at h
  exact h

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Skew
