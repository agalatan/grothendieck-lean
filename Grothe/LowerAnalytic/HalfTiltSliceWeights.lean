import Grothe.LowerAnalytic.HalfTiltSliceFormula
import Grothe.LowerAnalytic.HalfTiltSliceSum

/-!
# Shared table of signed heights

Each row holds upper bounds for the negative density and both signs
of both probe integrands at the two endpoint energies. The table
depends on the profile alone. Its construction is independent of the
observation coordinate v.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Set

structure Signed where
  neg₁ : ℤ
  pos₁ : ℤ
  neg₂ : ℤ
  pos₂ : ℤ

structure Heights where
  negP : ℤ
  left : Signed
  right : Signed

def ceil12 (x : ℚ) : ℤ := ⌊x * 10^12⌋ + 1

theorem ceil12_le {x : ℝ} {a : ℚ} (ha : x ≤ a) : x * 10^12 ≤ (ceil12 a : ℝ) := by
  apply (mul_le_mul_of_nonneg_right ha (by norm_num : (0 : ℝ) ≤ 10^12)).trans
  have he : a * 10^12 ≤ (ceil12 a : ℚ) := by
    rw [ceil12, Int.cast_add, Int.cast_one]
    exact (Int.lt_floor_add_one _).le
  exact_mod_cast he

def signs (s : SliceValues SliceBox) : Signed :=
  ⟨ceil12 (-s.first.lo), ceil12 s.first.hi, ceil12 (-s.second.lo), ceil12 s.second.hi⟩

def pack (P : SliceParam) (T : SliceBox) : Heights :=
  let L := P.box 0 T
  ⟨ceil12 (-L.density.lo), signs L, signs (P.box 0.098 T)⟩

def gridAux (step ratio : ℕ) : ℕ → ℕ → List ℚ
  | 0, _ => []
  | k+1, i =>
    if i ≥ 50000000 then [] else
    let j := min 50000000 (i + max step (i/ratio))
    ((j : ℚ) / 10^6) :: gridAux step ratio k j

def cuts : List ℚ := gridAux 400 500 3500 0

def ordered : ℚ → List ℚ → Bool
  | a, [] => decide (a = 50)
  | a, b :: bs => decide (a ≤ b) && ordered b bs

def cells (P : SliceParam) : ℚ → List ℚ → List (ℚ × Heights)
  | _, [] => []
  | a, b :: bs => (b, P.pack ⟨a,b⟩) :: cells P b bs

def table (P : SliceParam) : List (ℤ × Heights) := P.encodeCuts (P.cells 0 cuts)

def Covers (P : SliceParam) (H : Heights → ℤ) (f : ℝ → ℝ) : Prop :=
  ∀ T : SliceBox, 0 ≤ T.lo → ∀ t : ℝ, T.Has t → f t * 10^12 ≤ H (P.pack T)

variable {P : SliceParam} {H : Heights → ℤ} {f : ℝ → ℝ}

theorem Covers.majorizes (hc : P.Covers H f) {a : ℚ} {bs : List ℚ}
    (ho : ordered a bs = true) (ha : 0 ≤ a) :
    Majorizes H f 50 a (P.cells a bs) := by
  induction bs generalizing a with
  | nil => simpa [cells, Majorizes, ordered] using ho
  | cons b bs ih =>
    simp only [ordered, Bool.and_eq_true, decide_eq_true_eq] at ho
    exact ⟨ho.1, fun t ht => hc ⟨a,b⟩ ha t ⟨ht.1.le, ht.2⟩, ih ho.2 (ha.trans ho.1)⟩

theorem Good.covers_density (h : P.Good) :
    P.Covers Heights.negP (fun t => -(P.values 0 t).density) := by
  intro T hl t ht
  have he := (box_has h hl ht 0).1.1
  rw [Rat.cast_zero] at he
  exact ceil12_le (a := -(P.box 0 T).density.lo) (by rw [Rat.cast_neg]; exact neg_le_neg he)

theorem Good.covers_signs (h : P.Good) {u : ℚ} {S : Heights → Signed}
    (hS : ∀ T, S (P.pack T) = signs (P.box u T)) :
    P.Covers (fun z => (S z).neg₁) (fun t => -(P.values u t).first) ∧
    P.Covers (fun z => (S z).pos₁) (fun t => (P.values u t).first) ∧
    P.Covers (fun z => (S z).neg₂) (fun t => -(P.values u t).second) ∧
    P.Covers (fun z => (S z).pos₂) (fun t => (P.values u t).second) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> intro T hl t ht <;> simp only [hS]
  · exact ceil12_le (a := -(P.box u T).first.lo)
      (by rw [Rat.cast_neg]; exact neg_le_neg (box_has h hl ht u).2.1.1)
  · exact ceil12_le (box_has h hl ht u).2.1.2
  · exact ceil12_le (a := -(P.box u T).second.lo)
      (by rw [Rat.cast_neg]; exact neg_le_neg (box_has h hl ht u).2.2.1)
  · exact ceil12_le (box_has h hl ht u).2.2.2

end Grothe.LowerAnalytic.HalfTilt.SliceParam
