import Grothe.Chaos.Fourth.WickJ4cData.Core

namespace Grothe.Chaos.Fourth.WickJ4cData

/-! ### Block b00 (q0, q=0, dim=3, normDen=1) -/

abbrev q_00 : ℕ := 0
abbrev dim_00 : ℕ := 3
abbrev normDen_00 : ℕ := 1

def blockOf_00 : Fin 0 → ℕ := fun i ↦ i.elim0

def outer_00 : List (List (Fin 0) × Int) := [
  ([], 1)
]

lemma outer_00_valid : isValidOuter blockOf_00 outer_00 = true := by
  decide +kernel

lemma normDen_00_eq : ginCard blockOf_00 * outer_00.length = normDen_00 := by
  decide +kernel

def eds_00 (i : Fin 3) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 2), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (1, 3)]
  | 1 => [(0, 2), (0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]
  | _ => [(0, 1), (0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]

def legs_00 (_ : Fin 3) : Fin 0 → Fin 4 :=
  fun t ↦ t.elim0

def legsL8_00 (i : Fin 3) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 0, 0, 0, 0, 0⟩
  | 1 => ⟨0, 0, 0, 0, 0, 0, 0, 0⟩
  | _ => ⟨0, 0, 0, 0, 0, 0, 0, 0⟩

def kL_00 (i : Fin 3) : ℕ :=
  match i.1 with
  | 0 => 1202590845984
  | 1 => 2267742734400
  | _ => 36893489315650209825

def kR_00 (i : Fin 3) : ℕ :=
  match i.1 with
  | 0 => 1492764577641328803892003572665460719616
  | 1 => 2810071059839048712560704613373915955200
  | _ => 45005044317734764537105034823566622720000

private def groups_00_0 : List (List (Fin outer_00.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[]])
]

private def tsL8_00_0 : List (L8 × Int) :=
  [(⟨0, 0, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_00_1 : List (List (Fin outer_00.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[]])
]

private def tsL8_00_1 : List (L8 × Int) :=
  [(⟨0, 0, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_00_2 : List (List (Fin outer_00.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[]])
]

private def tsL8_00_2 : List (L8 × Int) :=
  [(⟨0, 0, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_00 (i : Fin 3) : List (List (Fin outer_00.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_00_0
  | 1 => groups_00_1
  | _ => groups_00_2

def tsL8_00 (i : Fin 3) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_00_0
  | 1 => tsL8_00_1
  | _ => tsL8_00_2

def trLen_00 (i : Fin 3) : ℕ :=
  match i.1 with
  | 0 => 1
  | 1 => 1
  | _ => 1

private lemma meta_00_ok :
    (List.finRange dim_00).all (fun i ↦
      decide ((eds_00 i).length == 8) &&
      (eds_00 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_00 i == toL8 (legs_00 i)) &&
      decide (kL_00 i == graphKey8 ((eds_00 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_00 i == graphKey8 ((eds_00 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_00_0_ok :
    (([
      0, 1, 2
    ] : List (Fin dim_00))).all (fun j ↦
      checkOrbitGroupsFast blockOf_00 outer_00
        (legs_00 j) (groups_00 j) &&
      decide (tsL8_00 j ==
        (buildTermsRInt blockOf_00 outer_00
          (groups_00 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_00_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_00))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_00)
        (expected : List (ℕ × Int)),
        checkPairGo root q_00 (Nat.add (kL_00 i) (kR_00 j))
          (legsL8_00 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_00 j) = true →
        (normDen_00 : ℝ) * gramVal F H χ (eds_00 i) (legs_00 i)
          (eds_00 j) (legs_00 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_00 outer_00 outer_00_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_00_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_00 outer_00
      (legs_00 j) (groups_00 j) = true ∧
      tsL8_00 j = (buildTermsRInt blockOf_00 outer_00
        (groups_00 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_00_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_00_eq, hgv F (eds_00 i) (legs_00 i)
    (eds_00 j) (legs_00 j) (groups_00 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_00 outer_00
      outer_00_valid (eds_00 i) (legs_00 i)
      (eds_00 j) (legs_00 j) (groups_00 j) hcg]
  have hlen : (eds_00 i).length + (eds_00 j).length + q_00 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_00 i)
    (legs_00 i) (eds_00 j) hlen hloop_i hloop_j
    (Nat.add (kL_00 i) (kR_00 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_00 outer_00 (groups_00 j))
    (tsL8_00 j) horb.2 expected hok

/-! ### Block b01 (q2_sym, q=2, dim=7, normDen=2) -/

abbrev q_01 : ℕ := 2
abbrev dim_01 : ℕ := 7
abbrev normDen_01 : ℕ := 2

def blockOf_01 (t : Fin 2) : ℕ :=
  match t.1 with | 0 => 0 | _ => 0

def outer_01 : List (List (Fin 2) × Int) := [
  ([0, 1], 1)
]

lemma outer_01_valid : isValidOuter blockOf_01 outer_01 = true := by
  decide +kernel

lemma normDen_01_eq : ginCard blockOf_01 * outer_01.length = normDen_01 := by
  decide +kernel

def eds_01 (i : Fin 7) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 1 => [(0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 2 => [(0, 2), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 3 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 4 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]
  | 5 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (1, 3)]
  | _ => [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]

def legs_01 (i : Fin 7) : Fin 2 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦ match t.1 with | 0 => 0 | _ => 0
  | 1 => fun t ↦ match t.1 with | 0 => 0 | _ => 1
  | 2 => fun t ↦ match t.1 with | 0 => 0 | _ => 0
  | 3 => fun t ↦ match t.1 with | 0 => 0 | _ => 1
  | 4 => fun t ↦ match t.1 with | 0 => 0 | _ => 2
  | 5 => fun t ↦ match t.1 with | 0 => 0 | _ => 3
  | _ => fun t ↦ match t.1 with | 0 => 0 | _ => 1

def legsL8_01 (i : Fin 7) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 0, 0, 0, 0, 0⟩
  | 1 => ⟨0, 1, 0, 0, 0, 0, 0, 0⟩
  | 2 => ⟨0, 0, 0, 0, 0, 0, 0, 0⟩
  | 3 => ⟨0, 1, 0, 0, 0, 0, 0, 0⟩
  | 4 => ⟨0, 2, 0, 0, 0, 0, 0, 0⟩
  | 5 => ⟨0, 3, 0, 0, 0, 0, 0, 0⟩
  | _ => ⟨0, 1, 0, 0, 0, 0, 0, 0⟩

def kL_01 (i : Fin 7) : ℕ :=
  match i.1 with
  | 0 => 36893489350009948160
  | 1 => 36893488250498321408
  | 2 => 36893490415161836576
  | 3 => 36893489315650209824
  | 4 => 2267742734368
  | 5 => 1202590844960
  | _ => 73786977428709573665

def kR_01 (i : Fin 7) : ℕ :=
  match i.1 with
  | 0 => 45047536777150798932710021272900877680640
  | 1 => 43687736537462829994729426650234085179392
  | 2 => 46364843259348518841378722313609332916224
  | 3 => 45005043019660549903398127690942540414976
  | 4 => 2810029521464180433939676369403282194432
  | 5 => 1491435349645543888019099765605180375040
  | _ => 88517322759753985636611158941843702415360

private def groups_01_0 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0]])
]

private def tsL8_01_0 : List (L8 × Int) :=
  [(⟨0, 0, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_01_1 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0], [0, 1]])
]

private def tsL8_01_1 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_01_2 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0]])
]

private def tsL8_01_2 : List (L8 × Int) :=
  [(⟨0, 0, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_01_3 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0], [0, 1]])
]

private def tsL8_01_3 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_01_4 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0], [0, 2]])
]

private def tsL8_01_4 : List (L8 × Int) :=
  [(⟨2, 0, 0, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_01_5 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0], [0, 3]])
]

private def tsL8_01_5 : List (L8 × Int) :=
  [(⟨3, 0, 0, 0, 0, 0, 0, 0⟩, 1), (⟨0, 3, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_01_6 : List (List (Fin outer_01.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0], [0, 1]])
]

private def tsL8_01_6 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 0, 0, 0, 0, 0, 0⟩, 1)]

private def groups_01 (i : Fin 7) : List (List (Fin outer_01.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_01_0
  | 1 => groups_01_1
  | 2 => groups_01_2
  | 3 => groups_01_3
  | 4 => groups_01_4
  | 5 => groups_01_5
  | _ => groups_01_6

def tsL8_01 (i : Fin 7) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_01_0
  | 1 => tsL8_01_1
  | 2 => tsL8_01_2
  | 3 => tsL8_01_3
  | 4 => tsL8_01_4
  | 5 => tsL8_01_5
  | _ => tsL8_01_6

def trLen_01 (i : Fin 7) : ℕ :=
  match i.1 with
  | 0 => 1
  | 1 => 2
  | 2 => 1
  | 3 => 2
  | 4 => 2
  | 5 => 2
  | _ => 2

private lemma meta_01_ok :
    (List.finRange dim_01).all (fun i ↦
      decide ((eds_01 i).length == 7) &&
      (eds_01 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_01 i == toL8 (legs_01 i)) &&
      decide (kL_01 i == graphKey8 ((eds_01 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_01 i == graphKey8 ((eds_01 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_01_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6
    ] : List (Fin dim_01))).all (fun j ↦
      checkOrbitGroupsFast blockOf_01 outer_01
        (legs_01 j) (groups_01 j) &&
      decide (tsL8_01 j ==
        (buildTermsRInt blockOf_01 outer_01
          (groups_01 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_01_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_01))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_01)
        (expected : List (ℕ × Int)),
        checkPairGo root q_01 (Nat.add (kL_01 i) (kR_01 j))
          (legsL8_01 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_01 j) = true →
        (normDen_01 : ℝ) * gramVal F H χ (eds_01 i) (legs_01 i)
          (eds_01 j) (legs_01 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_01 outer_01 outer_01_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_01_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_01 outer_01
      (legs_01 j) (groups_01 j) = true ∧
      tsL8_01 j = (buildTermsRInt blockOf_01 outer_01
        (groups_01 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_01_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_01_eq, hgv F (eds_01 i) (legs_01 i)
    (eds_01 j) (legs_01 j) (groups_01 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_01 outer_01
      outer_01_valid (eds_01 i) (legs_01 i)
      (eds_01 j) (legs_01 j) (groups_01 j) hcg]
  have hlen : (eds_01 i).length + (eds_01 j).length + q_01 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_01 i)
    (legs_01 i) (eds_01 j) hlen hloop_i hloop_j
    (Nat.add (kL_01 i) (kR_01 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_01 outer_01 (groups_01 j))
    (tsL8_01 j) horb.2 expected hok

/-! ### Block b02 (q4_ss_plus, q=4, dim=22, normDen=8) -/

abbrev q_02 : ℕ := 4
abbrev dim_02 : ℕ := 22
abbrev normDen_02 : ℕ := 8

def blockOf_02 (t : Fin 4) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 1

def outer_02 : List (List (Fin 4) × Int) := [
  ([0, 1, 2, 3], 1),
  ([2, 3, 0, 1], 1)
]

lemma outer_02_valid : isValidOuter blockOf_02 outer_02 = true := by
  decide +kernel

lemma normDen_02_eq : ginCard blockOf_02 * outer_02.length = normDen_02 := by
  decide +kernel

def eds_02 (i : Fin 22) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 2 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 3 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 4 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 5 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 6 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 7 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 8 => [(0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 9 => [(0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 10 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 11 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 12 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 13 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 14 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (1, 3)]
  | 15 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (1, 3)]
  | 16 => [(0, 2), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]
  | 17 => [(0, 2), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]
  | 18 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3)]
  | 19 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3)]
  | 20 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3)]
  | _ => [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]

def legs_02 (i : Fin 22) : Fin 4 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | _ => 1
  | 1 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | _ => 3
  | 2 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 1
  | 3 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 1
  | 4 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 2
  | 5 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | 6 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 3
  | 7 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 3
  | 8 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3
  | 9 => fun t ↦ match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | _ => 2
  | 10 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 1
  | 11 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 1
  | 12 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 2
  | 13 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | 14 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | _ => 2
  | 15 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | _ => 2
  | 16 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | _ => 3
  | 17 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | _ => 3
  | 18 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3
  | 19 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | _ => 3
  | 20 => fun t ↦ match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | _ => 2
  | _ => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3

def legsL8_02 (i : Fin 22) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 0, 0, 0, 0⟩
  | 1 => ⟨0, 0, 0, 3, 0, 0, 0, 0⟩
  | 2 => ⟨0, 0, 1, 1, 0, 0, 0, 0⟩
  | 3 => ⟨0, 1, 0, 1, 0, 0, 0, 0⟩
  | 4 => ⟨0, 0, 1, 2, 0, 0, 0, 0⟩
  | 5 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | 6 => ⟨0, 0, 1, 3, 0, 0, 0, 0⟩
  | 7 => ⟨0, 1, 0, 3, 0, 0, 0, 0⟩
  | 8 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 9 => ⟨0, 3, 1, 2, 0, 0, 0, 0⟩
  | 10 => ⟨0, 0, 1, 1, 0, 0, 0, 0⟩
  | 11 => ⟨0, 1, 0, 1, 0, 0, 0, 0⟩
  | 12 => ⟨0, 0, 1, 2, 0, 0, 0, 0⟩
  | 13 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | 14 => ⟨0, 0, 2, 2, 0, 0, 0, 0⟩
  | 15 => ⟨0, 2, 0, 2, 0, 0, 0, 0⟩
  | 16 => ⟨0, 0, 2, 3, 0, 0, 0, 0⟩
  | 17 => ⟨0, 2, 0, 3, 0, 0, 0, 0⟩
  | 18 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 19 => ⟨0, 2, 1, 3, 0, 0, 0, 0⟩
  | 20 => ⟨0, 3, 1, 2, 0, 0, 0, 0⟩
  | _ => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩

def kL_02 (i : Fin 22) : ℕ :=
  match i.1 with
  | 0 => 73786977463069312000
  | 1 => 36893489350009947136
  | 2 => 73786976363557685248
  | 3 => 73786976363557685248
  | 4 => 36893489315650209792
  | 5 => 36893489315650209792
  | 6 => 36893488250498320384
  | 7 => 36893488250498320384
  | 8 => 103079218176
  | 9 => 103079218176
  | 10 => 73786977428709573664
  | 11 => 73786977428709573664
  | 12 => 36893490380802098208
  | 13 => 36893490380802098208
  | 14 => 3332894622752
  | 15 => 3332894622752
  | 16 => 2267742733344
  | 17 => 2267742733344
  | 18 => 1168231106592
  | 19 => 1168231106592
  | 20 => 1168231106592
  | _ => 36893489281290470433

def kR_02 (i : Fin 22) : ℕ :=
  match i.1 with
  | 0 => 88559815219170020032216145391177957376000
  | 1 => 45046207549155014016837117465840597336064
  | 2 => 87200014979482051094235550768511164874752
  | 3 => 87200014979482051094235550768511164874752
  | 4 => 45005001481285681624777099446971906654208
  | 5 => 45005001481285681624777099446971906654208
  | 6 => 43686407309467045078856522843173804834816
  | 7 => 43686407309467045078856522843173804834816
  | 8 => 131593571582706671417476898967754113024
  | 9 => 131593571582706671417476898967754113024
  | 10 => 88517321461679771002904251809219620110336
  | 11 => 88517321461679771002904251809219620110336
  | 12 => 46322307963483401533445800487680361889792
  | 13 => 46322307963483401533445800487680361889792
  | 14 => 4127294465287032063987349166141103669248
  | 15 => 4127294465287032063987349166141103669248
  | 16 => 2808700293468395518066772562343001849856
  | 17 => 2808700293468395518066772562343001849856
  | 18 => 1448900053780426580086177939676209348608
  | 19 => 1448900053780426580086177939676209348608
  | 20 => 1448900053780426580086177939676209348608
  | _ => 44961179793873862313299209190577371348992

private def groups_02_0 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0], [0, 0, 0, 1]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0], [0, 1, 0, 0]])
]

private def tsL8_02_0 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 0, 0, 0, 0⟩, 2), (⟨0, 0, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 0, 0, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_02_1 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0], [0, 0, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0], [0, 3, 0, 0]])
]

private def tsL8_02_1 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 0, 0, 0, 0⟩, 2), (⟨0, 0, 0, 3, 0, 0, 0, 0⟩, 2), (⟨3, 0, 0, 0, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_02_2 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0]])
]

private def tsL8_02_2 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 1, 0, 0, 0, 0, 0, 0⟩, 4)]

private def groups_02_3 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0], [0, 1, 1, 0], [1, 0, 0, 1], [0, 1, 0, 1]])
]

private def tsL8_02_3 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 0, 0, 0, 0⟩, 2), (⟨0, 1, 1, 0, 0, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 0, 0, 0, 0⟩, 2)]

private def groups_02_4 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1], [0, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0], [1, 2, 0, 0]])
]

private def tsL8_02_4 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 0, 0, 0, 0, 0, 0⟩, 2),
    (⟨1, 2, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_02_5 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0], [0, 1, 2, 0], [1, 0, 0, 2], [0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0], [0, 2, 1, 0], [2, 0, 0, 1], [0, 2, 0, 1]])
]

private def tsL8_02_5 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, 1),
    (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 0, 0, 0, 0⟩, 1)]

private def groups_02_6 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1], [0, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0], [1, 3, 0, 0]])
]

private def tsL8_02_6 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 0, 0, 0, 0, 0, 0⟩, 2),
    (⟨1, 3, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_02_7 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0], [0, 1, 3, 0], [1, 0, 0, 3], [0, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0], [0, 3, 1, 0], [3, 0, 0, 1], [0, 3, 0, 1]])
]

private def tsL8_02_7 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨3, 0, 1, 0, 0, 0, 0, 0⟩, 1), (⟨0, 3, 1, 0, 0, 0, 0, 0⟩, 1),
    (⟨3, 0, 0, 1, 0, 0, 0, 0⟩, 1), (⟨0, 3, 0, 1, 0, 0, 0, 0⟩, 1)]

private def groups_02_8 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2], [0, 1, 3, 2], [1, 0, 2, 3], [0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0], [2, 3, 1, 0], [3, 2, 0, 1], [2, 3, 0, 1]])
]

private def tsL8_02_8 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 1), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 1)]

private def groups_02_9 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1], [0, 3, 2, 1], [3, 0, 1, 2], [0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0], [1, 2, 3, 0], [2, 1, 0, 3], [1, 2, 0, 3]])
]

private def tsL8_02_9 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 1), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 1)]

private def groups_02_10 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0]])
]

private def tsL8_02_10 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 1, 0, 0, 0, 0, 0, 0⟩, 4)]

private def groups_02_11 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0], [0, 1, 1, 0], [1, 0, 0, 1], [0, 1, 0, 1]])
]

private def tsL8_02_11 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 0, 0, 0, 0⟩, 2), (⟨0, 1, 1, 0, 0, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 0, 0, 0, 0⟩, 2)]

private def groups_02_12 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1], [0, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0], [1, 2, 0, 0]])
]

private def tsL8_02_12 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 0, 0, 0, 0, 0, 0⟩, 2),
    (⟨1, 2, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_02_13 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0], [0, 1, 2, 0], [1, 0, 0, 2], [0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0], [0, 2, 1, 0], [2, 0, 0, 1], [0, 2, 0, 1]])
]

private def tsL8_02_13 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, 1),
    (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 0, 0, 0, 0⟩, 1)]

private def groups_02_14 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 2]]),
  ([⟨1, by decide⟩],
    [[2, 2, 0, 0]])
]

private def tsL8_02_14 : List (L8 × Int) :=
  [(⟨0, 0, 2, 2, 0, 0, 0, 0⟩, 4), (⟨2, 2, 0, 0, 0, 0, 0, 0⟩, 4)]

private def groups_02_15 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[2, 0, 2, 0], [0, 2, 2, 0], [2, 0, 0, 2], [0, 2, 0, 2]])
]

private def tsL8_02_15 : List (L8 × Int) :=
  [(⟨2, 0, 2, 0, 0, 0, 0, 0⟩, 2), (⟨0, 2, 2, 0, 0, 0, 0, 0⟩, 2), (⟨2, 0, 0, 2, 0, 0, 0, 0⟩, 2),
    (⟨0, 2, 0, 2, 0, 0, 0, 0⟩, 2)]

private def groups_02_16 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2], [0, 0, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0], [2, 3, 0, 0]])
]

private def tsL8_02_16 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 0, 0, 0, 0⟩, 2), (⟨0, 0, 2, 3, 0, 0, 0, 0⟩, 2), (⟨3, 2, 0, 0, 0, 0, 0, 0⟩, 2),
    (⟨2, 3, 0, 0, 0, 0, 0, 0⟩, 2)]

private def groups_02_17 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 0], [0, 2, 3, 0], [2, 0, 0, 3], [0, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 2, 0], [0, 3, 2, 0], [3, 0, 0, 2], [0, 3, 0, 2]])
]

private def tsL8_02_17 : List (L8 × Int) :=
  [(⟨2, 0, 3, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 3, 0, 0, 0, 0, 0⟩, 1), (⟨2, 0, 0, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 2, 0, 3, 0, 0, 0, 0⟩, 1), (⟨3, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 3, 2, 0, 0, 0, 0, 0⟩, 1),
    (⟨3, 0, 0, 2, 0, 0, 0, 0⟩, 1), (⟨0, 3, 0, 2, 0, 0, 0, 0⟩, 1)]

private def groups_02_18 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2], [0, 1, 3, 2], [1, 0, 2, 3], [0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0], [2, 3, 1, 0], [3, 2, 0, 1], [2, 3, 0, 1]])
]

private def tsL8_02_18 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 1), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 1)]

private def groups_02_19 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 1], [0, 2, 3, 1], [2, 0, 1, 3], [0, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 2, 0], [1, 3, 2, 0], [3, 1, 0, 2], [1, 3, 0, 2]])
]

private def tsL8_02_19 : List (L8 × Int) :=
  [(⟨2, 0, 3, 1, 0, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 0, 0, 0⟩, 1), (⟨3, 1, 2, 0, 0, 0, 0, 0⟩, 1), (⟨1, 3, 2, 0, 0, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 0, 0, 0⟩, 1)]

private def groups_02_20 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1], [0, 3, 2, 1], [3, 0, 1, 2], [0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0], [1, 2, 3, 0], [2, 1, 0, 3], [1, 2, 0, 3]])
]

private def tsL8_02_20 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 1), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 1)]

private def groups_02_21 : List (List (Fin outer_02.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2], [0, 1, 3, 2], [1, 0, 2, 3], [0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0], [2, 3, 1, 0], [3, 2, 0, 1], [2, 3, 0, 1]])
]

private def tsL8_02_21 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 1), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 1)]

private def groups_02 (i : Fin 22) : List (List (Fin outer_02.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_02_0
  | 1 => groups_02_1
  | 2 => groups_02_2
  | 3 => groups_02_3
  | 4 => groups_02_4
  | 5 => groups_02_5
  | 6 => groups_02_6
  | 7 => groups_02_7
  | 8 => groups_02_8
  | 9 => groups_02_9
  | 10 => groups_02_10
  | 11 => groups_02_11
  | 12 => groups_02_12
  | 13 => groups_02_13
  | 14 => groups_02_14
  | 15 => groups_02_15
  | 16 => groups_02_16
  | 17 => groups_02_17
  | 18 => groups_02_18
  | 19 => groups_02_19
  | 20 => groups_02_20
  | _ => groups_02_21

def tsL8_02 (i : Fin 22) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_02_0
  | 1 => tsL8_02_1
  | 2 => tsL8_02_2
  | 3 => tsL8_02_3
  | 4 => tsL8_02_4
  | 5 => tsL8_02_5
  | 6 => tsL8_02_6
  | 7 => tsL8_02_7
  | 8 => tsL8_02_8
  | 9 => tsL8_02_9
  | 10 => tsL8_02_10
  | 11 => tsL8_02_11
  | 12 => tsL8_02_12
  | 13 => tsL8_02_13
  | 14 => tsL8_02_14
  | 15 => tsL8_02_15
  | 16 => tsL8_02_16
  | 17 => tsL8_02_17
  | 18 => tsL8_02_18
  | 19 => tsL8_02_19
  | 20 => tsL8_02_20
  | _ => tsL8_02_21

def trLen_02 (i : Fin 22) : ℕ :=
  match i.1 with
  | 0 => 4
  | 1 => 4
  | 2 => 2
  | 3 => 4
  | 4 => 4
  | 5 => 8
  | 6 => 4
  | 7 => 8
  | 8 => 8
  | 9 => 8
  | 10 => 2
  | 11 => 4
  | 12 => 4
  | 13 => 8
  | 14 => 2
  | 15 => 4
  | 16 => 4
  | 17 => 8
  | 18 => 8
  | 19 => 8
  | 20 => 8
  | _ => 8

private lemma meta_02_ok :
    (List.finRange dim_02).all (fun i ↦
      decide ((eds_02 i).length == 6) &&
      (eds_02 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_02 i == toL8 (legs_02 i)) &&
      decide (kL_02 i == graphKey8 ((eds_02 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_02 i == graphKey8 ((eds_02 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_02_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21
    ] : List (Fin dim_02))).all (fun j ↦
      checkOrbitGroupsFast blockOf_02 outer_02
        (legs_02 j) (groups_02 j) &&
      decide (tsL8_02 j ==
        (buildTermsRInt blockOf_02 outer_02
          (groups_02 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_02_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_02))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_02)
        (expected : List (ℕ × Int)),
        checkPairGo root q_02 (Nat.add (kL_02 i) (kR_02 j))
          (legsL8_02 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_02 j) = true →
        (normDen_02 : ℝ) * gramVal F H χ (eds_02 i) (legs_02 i)
          (eds_02 j) (legs_02 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_02 outer_02 outer_02_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_02_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_02 outer_02
      (legs_02 j) (groups_02 j) = true ∧
      tsL8_02 j = (buildTermsRInt blockOf_02 outer_02
        (groups_02 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_02_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_02_eq, hgv F (eds_02 i) (legs_02 i)
    (eds_02 j) (legs_02 j) (groups_02 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_02 outer_02
      outer_02_valid (eds_02 i) (legs_02 i)
      (eds_02 j) (legs_02 j) (groups_02 j) hcg]
  have hlen : (eds_02 i).length + (eds_02 j).length + q_02 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_02 i)
    (legs_02 i) (eds_02 j) hlen hloop_i hloop_j
    (Nat.add (kL_02 i) (kR_02 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_02 outer_02 (groups_02 j))
    (tsL8_02 j) horb.2 expected hok

/-! ### Block b03 (q4_ss_minus, q=4, dim=8, normDen=8) -/

abbrev q_03 : ℕ := 4
abbrev dim_03 : ℕ := 8
abbrev normDen_03 : ℕ := 8

def blockOf_03 (t : Fin 4) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 1

def outer_03 : List (List (Fin 4) × Int) := [
  ([0, 1, 2, 3], 1),
  ([2, 3, 0, 1], -1)
]

lemma outer_03_valid : isValidOuter blockOf_03 outer_03 = true := by
  decide +kernel

lemma normDen_03_eq : ginCard blockOf_03 * outer_03.length = normDen_03 := by
  decide +kernel

def eds_03 (i : Fin 8) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 2 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 3 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 4 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 5 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 6 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]

def legs_03 (i : Fin 8) : Fin 4 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | _ => 1
  | 1 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | _ => 3
  | 2 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 2
  | 3 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 3
  | 4 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 3
  | 5 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 2
  | 6 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | _ => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | _ => 3

def legsL8_03 (i : Fin 8) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 0, 0, 0, 0⟩
  | 1 => ⟨0, 0, 0, 3, 0, 0, 0, 0⟩
  | 2 => ⟨0, 0, 1, 2, 0, 0, 0, 0⟩
  | 3 => ⟨0, 0, 1, 3, 0, 0, 0, 0⟩
  | 4 => ⟨0, 1, 0, 3, 0, 0, 0, 0⟩
  | 5 => ⟨0, 0, 1, 2, 0, 0, 0, 0⟩
  | 6 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | _ => ⟨0, 0, 2, 3, 0, 0, 0, 0⟩

def kL_03 (i : Fin 8) : ℕ :=
  match i.1 with
  | 0 => 73786977463069312000
  | 1 => 36893489350009947136
  | 2 => 36893489315650209792
  | 3 => 36893488250498320384
  | 4 => 36893488250498320384
  | 5 => 36893490380802098208
  | 6 => 36893490380802098208
  | _ => 2267742733344

def kR_03 (i : Fin 8) : ℕ :=
  match i.1 with
  | 0 => 88559815219170020032216145391177957376000
  | 1 => 45046207549155014016837117465840597336064
  | 2 => 45005001481285681624777099446971906654208
  | 3 => 43686407309467045078856522843173804834816
  | 4 => 43686407309467045078856522843173804834816
  | 5 => 46322307963483401533445800487680361889792
  | 6 => 46322307963483401533445800487680361889792
  | _ => 2808700293468395518066772562343001849856

private def groups_03_0 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0], [0, 0, 0, 1]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0], [0, 1, 0, 0]])
]

private def tsL8_03_0 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 0, 0, 0, 0⟩, 2), (⟨0, 0, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 0, 0, 0, 0, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 0, 0, 0, 0⟩, -2)]

private def groups_03_1 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0], [0, 0, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0], [0, 3, 0, 0]])
]

private def tsL8_03_1 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 0, 0, 0, 0⟩, 2), (⟨0, 0, 0, 3, 0, 0, 0, 0⟩, 2), (⟨3, 0, 0, 0, 0, 0, 0, 0⟩, -2),
    (⟨0, 3, 0, 0, 0, 0, 0, 0⟩, -2)]

private def groups_03_2 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1], [0, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0], [1, 2, 0, 0]])
]

private def tsL8_03_2 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 0, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 0, 0, 0, 0⟩, -2)]

private def groups_03_3 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1], [0, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0], [1, 3, 0, 0]])
]

private def tsL8_03_3 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 0, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 0, 0, 0, 0⟩, -2)]

private def groups_03_4 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0], [0, 1, 3, 0], [1, 0, 0, 3], [0, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0], [0, 3, 1, 0], [3, 0, 0, 1], [0, 3, 0, 1]])
]

private def tsL8_03_4 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨3, 0, 1, 0, 0, 0, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 0, 0, 0, 0⟩, -1), (⟨3, 0, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 0, 0, 0, 0⟩, -1)]

private def groups_03_5 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1], [0, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0], [1, 2, 0, 0]])
]

private def tsL8_03_5 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 0, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 0, 0, 0, 0⟩, -2)]

private def groups_03_6 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0], [0, 1, 2, 0], [1, 0, 0, 2], [0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0], [0, 2, 1, 0], [2, 0, 0, 1], [0, 2, 0, 1]])
]

private def tsL8_03_6 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, -1), (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 0, 0, 0, 0⟩, -1)]

private def groups_03_7 : List (List (Fin outer_03.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2], [0, 0, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0], [2, 3, 0, 0]])
]

private def tsL8_03_7 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 0, 0, 0, 0⟩, 2), (⟨0, 0, 2, 3, 0, 0, 0, 0⟩, 2), (⟨3, 2, 0, 0, 0, 0, 0, 0⟩, -2),
    (⟨2, 3, 0, 0, 0, 0, 0, 0⟩, -2)]

private def groups_03 (i : Fin 8) : List (List (Fin outer_03.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_03_0
  | 1 => groups_03_1
  | 2 => groups_03_2
  | 3 => groups_03_3
  | 4 => groups_03_4
  | 5 => groups_03_5
  | 6 => groups_03_6
  | _ => groups_03_7

def tsL8_03 (i : Fin 8) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_03_0
  | 1 => tsL8_03_1
  | 2 => tsL8_03_2
  | 3 => tsL8_03_3
  | 4 => tsL8_03_4
  | 5 => tsL8_03_5
  | 6 => tsL8_03_6
  | _ => tsL8_03_7

def trLen_03 (i : Fin 8) : ℕ :=
  match i.1 with
  | 0 => 4
  | 1 => 4
  | 2 => 4
  | 3 => 4
  | 4 => 8
  | 5 => 4
  | 6 => 8
  | _ => 4

private lemma meta_03_ok :
    (List.finRange dim_03).all (fun i ↦
      decide ((eds_03 i).length == 6) &&
      (eds_03 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_03 i == toL8 (legs_03 i)) &&
      decide (kL_03 i == graphKey8 ((eds_03 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_03 i == graphKey8 ((eds_03 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_03_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7
    ] : List (Fin dim_03))).all (fun j ↦
      checkOrbitGroupsFast blockOf_03 outer_03
        (legs_03 j) (groups_03 j) &&
      decide (tsL8_03 j ==
        (buildTermsRInt blockOf_03 outer_03
          (groups_03 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_03_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_03))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_03)
        (expected : List (ℕ × Int)),
        checkPairGo root q_03 (Nat.add (kL_03 i) (kR_03 j))
          (legsL8_03 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_03 j) = true →
        (normDen_03 : ℝ) * gramVal F H χ (eds_03 i) (legs_03 i)
          (eds_03 j) (legs_03 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_03 outer_03 outer_03_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_03_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_03 outer_03
      (legs_03 j) (groups_03 j) = true ∧
      tsL8_03 j = (buildTermsRInt blockOf_03 outer_03
        (groups_03 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_03_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_03_eq, hgv F (eds_03 i) (legs_03 i)
    (eds_03 j) (legs_03 j) (groups_03 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_03 outer_03
      outer_03_valid (eds_03 i) (legs_03 i)
      (eds_03 j) (legs_03 j) (groups_03 j) hcg]
  have hlen : (eds_03 i).length + (eds_03 j).length + q_03 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_03 i)
    (legs_03 i) (eds_03 j) hlen hloop_i hloop_j
    (Nat.add (kL_03 i) (kR_03 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_03 outer_03 (groups_03 j))
    (tsL8_03 j) horb.2 expected hok

/-! ### Block b04 (q4_kk_plus, q=4, dim=11, normDen=8) -/

abbrev q_04 : ℕ := 4
abbrev dim_04 : ℕ := 11
abbrev normDen_04 : ℕ := 8

def blockOf_04 (t : Fin 4) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3

def outer_04 : List (List (Fin 4) × Int) := [
  ([0, 1, 2, 3], 1),
  ([1, 0, 2, 3], -1),
  ([0, 1, 3, 2], -1),
  ([1, 0, 3, 2], 1),
  ([2, 3, 0, 1], 1),
  ([3, 2, 0, 1], -1),
  ([2, 3, 1, 0], -1),
  ([3, 2, 1, 0], 1)
]

lemma outer_04_valid : isValidOuter blockOf_04 outer_04 = true := by
  decide +kernel

lemma normDen_04_eq : ginCard blockOf_04 * outer_04.length = normDen_04 := by
  decide +kernel

def eds_04 (i : Fin 11) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 1 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 2 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 3 => [(0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 4 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 5 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 6 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (1, 3)]
  | 7 => [(0, 2), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]
  | 8 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3)]
  | 9 => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3)]
  | _ => [(0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3)]

def legs_04 (i : Fin 11) : Fin 4 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 1
  | 1 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | 2 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 3
  | 3 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3
  | 4 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 1
  | 5 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | 6 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | _ => 2
  | 7 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | _ => 3
  | 8 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3
  | 9 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | _ => 3
  | _ => fun t ↦ match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | _ => 2

def legsL8_04 (i : Fin 11) : L8 :=
  match i.1 with
  | 0 => ⟨0, 1, 0, 1, 0, 0, 0, 0⟩
  | 1 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | 2 => ⟨0, 1, 0, 3, 0, 0, 0, 0⟩
  | 3 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 4 => ⟨0, 1, 0, 1, 0, 0, 0, 0⟩
  | 5 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | 6 => ⟨0, 2, 0, 2, 0, 0, 0, 0⟩
  | 7 => ⟨0, 2, 0, 3, 0, 0, 0, 0⟩
  | 8 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 9 => ⟨0, 2, 1, 3, 0, 0, 0, 0⟩
  | _ => ⟨0, 3, 1, 2, 0, 0, 0, 0⟩

def kL_04 (i : Fin 11) : ℕ :=
  match i.1 with
  | 0 => 73786976363557685248
  | 1 => 36893489315650209792
  | 2 => 36893488250498320384
  | 3 => 103079218176
  | 4 => 73786977428709573664
  | 5 => 36893490380802098208
  | 6 => 3332894622752
  | 7 => 2267742733344
  | 8 => 1168231106592
  | 9 => 1168231106592
  | _ => 1168231106592

def kR_04 (i : Fin 11) : ℕ :=
  match i.1 with
  | 0 => 87200014979482051094235550768511164874752
  | 1 => 45005001481285681624777099446971906654208
  | 2 => 43686407309467045078856522843173804834816
  | 3 => 131593571582706671417476898967754113024
  | 4 => 88517321461679771002904251809219620110336
  | 5 => 46322307963483401533445800487680361889792
  | 6 => 4127294465287032063987349166141103669248
  | 7 => 2808700293468395518066772562343001849856
  | 8 => 1448900053780426580086177939676209348608
  | 9 => 1448900053780426580086177939676209348608
  | _ => 1448900053780426580086177939676209348608

private def groups_04_0 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨4, by decide⟩],
    [[0, 1, 0, 1]]),
  ([⟨1, by decide⟩, ⟨5, by decide⟩],
    [[1, 0, 0, 1]]),
  ([⟨2, by decide⟩, ⟨6, by decide⟩],
    [[0, 1, 1, 0]]),
  ([⟨3, by decide⟩, ⟨7, by decide⟩],
    [[1, 0, 1, 0]])
]

private def tsL8_04_0 : List (L8 × Int) :=
  [(⟨0, 1, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 0, 0, 0, 0⟩, -2), (⟨0, 1, 1, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 0, 1, 0, 0, 0, 0, 0⟩, 2)]

private def groups_04_1 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 2]]),
  ([⟨2, by decide⟩],
    [[0, 1, 2, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 2, 0]]),
  ([⟨4, by decide⟩],
    [[0, 2, 0, 1]]),
  ([⟨5, by decide⟩],
    [[2, 0, 0, 1]]),
  ([⟨6, by decide⟩],
    [[0, 2, 1, 0]]),
  ([⟨7, by decide⟩],
    [[2, 0, 1, 0]])
]

private def tsL8_04_1 : List (L8 × Int) :=
  [(⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, -1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 0, 0, 0, 0⟩, 1), (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, -1), (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_2 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 3]]),
  ([⟨2, by decide⟩],
    [[0, 1, 3, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 3, 0]]),
  ([⟨4, by decide⟩],
    [[0, 3, 0, 1]]),
  ([⟨5, by decide⟩],
    [[3, 0, 0, 1]]),
  ([⟨6, by decide⟩],
    [[0, 3, 1, 0]]),
  ([⟨7, by decide⟩],
    [[3, 0, 1, 0]])
]

private def tsL8_04_2 : List (L8 × Int) :=
  [(⟨0, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 0, 0, 0, 0⟩, -1), (⟨0, 1, 3, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 3, 0, 0, 0, 0, 0⟩, 1), (⟨0, 3, 0, 1, 0, 0, 0, 0⟩, 1), (⟨3, 0, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 0, 0, 0, 0⟩, -1), (⟨3, 0, 1, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_3 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 2, 3]]),
  ([⟨2, by decide⟩],
    [[0, 1, 3, 2]]),
  ([⟨3, by decide⟩],
    [[1, 0, 3, 2]]),
  ([⟨4, by decide⟩],
    [[2, 3, 0, 1]]),
  ([⟨5, by decide⟩],
    [[3, 2, 0, 1]]),
  ([⟨6, by decide⟩],
    [[2, 3, 1, 0]]),
  ([⟨7, by decide⟩],
    [[3, 2, 1, 0]])
]

private def tsL8_04_3 : List (L8 × Int) :=
  [(⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, -1), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 1), (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, -1), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_4 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨4, by decide⟩],
    [[0, 1, 0, 1]]),
  ([⟨1, by decide⟩, ⟨5, by decide⟩],
    [[1, 0, 0, 1]]),
  ([⟨2, by decide⟩, ⟨6, by decide⟩],
    [[0, 1, 1, 0]]),
  ([⟨3, by decide⟩, ⟨7, by decide⟩],
    [[1, 0, 1, 0]])
]

private def tsL8_04_4 : List (L8 × Int) :=
  [(⟨0, 1, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 0, 0, 0, 0⟩, -2), (⟨0, 1, 1, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 0, 1, 0, 0, 0, 0, 0⟩, 2)]

private def groups_04_5 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 2]]),
  ([⟨2, by decide⟩],
    [[0, 1, 2, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 2, 0]]),
  ([⟨4, by decide⟩],
    [[0, 2, 0, 1]]),
  ([⟨5, by decide⟩],
    [[2, 0, 0, 1]]),
  ([⟨6, by decide⟩],
    [[0, 2, 1, 0]]),
  ([⟨7, by decide⟩],
    [[2, 0, 1, 0]])
]

private def tsL8_04_5 : List (L8 × Int) :=
  [(⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, -1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 0, 0, 0, 0⟩, 1), (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, -1), (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_6 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨4, by decide⟩],
    [[0, 2, 0, 2]]),
  ([⟨1, by decide⟩, ⟨5, by decide⟩],
    [[2, 0, 0, 2]]),
  ([⟨2, by decide⟩, ⟨6, by decide⟩],
    [[0, 2, 2, 0]]),
  ([⟨3, by decide⟩, ⟨7, by decide⟩],
    [[2, 0, 2, 0]])
]

private def tsL8_04_6 : List (L8 × Int) :=
  [(⟨0, 2, 0, 2, 0, 0, 0, 0⟩, 2), (⟨2, 0, 0, 2, 0, 0, 0, 0⟩, -2), (⟨0, 2, 2, 0, 0, 0, 0, 0⟩, -2),
    (⟨2, 0, 2, 0, 0, 0, 0, 0⟩, 2)]

private def groups_04_7 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 0, 3]]),
  ([⟨2, by decide⟩],
    [[0, 2, 3, 0]]),
  ([⟨3, by decide⟩],
    [[2, 0, 3, 0]]),
  ([⟨4, by decide⟩],
    [[0, 3, 0, 2]]),
  ([⟨5, by decide⟩],
    [[3, 0, 0, 2]]),
  ([⟨6, by decide⟩],
    [[0, 3, 2, 0]]),
  ([⟨7, by decide⟩],
    [[3, 0, 2, 0]])
]

private def tsL8_04_7 : List (L8 × Int) :=
  [(⟨0, 2, 0, 3, 0, 0, 0, 0⟩, 1), (⟨2, 0, 0, 3, 0, 0, 0, 0⟩, -1), (⟨0, 2, 3, 0, 0, 0, 0, 0⟩, -1),
    (⟨2, 0, 3, 0, 0, 0, 0, 0⟩, 1), (⟨0, 3, 0, 2, 0, 0, 0, 0⟩, 1), (⟨3, 0, 0, 2, 0, 0, 0, 0⟩, -1),
    (⟨0, 3, 2, 0, 0, 0, 0, 0⟩, -1), (⟨3, 0, 2, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_8 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 2, 3]]),
  ([⟨2, by decide⟩],
    [[0, 1, 3, 2]]),
  ([⟨3, by decide⟩],
    [[1, 0, 3, 2]]),
  ([⟨4, by decide⟩],
    [[2, 3, 0, 1]]),
  ([⟨5, by decide⟩],
    [[3, 2, 0, 1]]),
  ([⟨6, by decide⟩],
    [[2, 3, 1, 0]]),
  ([⟨7, by decide⟩],
    [[3, 2, 1, 0]])
]

private def tsL8_04_8 : List (L8 × Int) :=
  [(⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, -1), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 1), (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, -1),
    (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, -1), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_9 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 3]]),
  ([⟨2, by decide⟩],
    [[0, 2, 3, 1]]),
  ([⟨3, by decide⟩],
    [[2, 0, 3, 1]]),
  ([⟨4, by decide⟩],
    [[1, 3, 0, 2]]),
  ([⟨5, by decide⟩],
    [[3, 1, 0, 2]]),
  ([⟨6, by decide⟩],
    [[1, 3, 2, 0]]),
  ([⟨7, by decide⟩],
    [[3, 1, 2, 0]])
]

private def tsL8_04_9 : List (L8 × Int) :=
  [(⟨0, 2, 1, 3, 0, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 0, 0, 0⟩, -1), (⟨0, 2, 3, 1, 0, 0, 0, 0⟩, -1),
    (⟨2, 0, 3, 1, 0, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 0, 0, 0⟩, 1), (⟨3, 1, 0, 2, 0, 0, 0, 0⟩, -1),
    (⟨1, 3, 2, 0, 0, 0, 0, 0⟩, -1), (⟨3, 1, 2, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04_10 : List (List (Fin outer_04.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 2]]),
  ([⟨2, by decide⟩],
    [[0, 3, 2, 1]]),
  ([⟨3, by decide⟩],
    [[3, 0, 2, 1]]),
  ([⟨4, by decide⟩],
    [[1, 2, 0, 3]]),
  ([⟨5, by decide⟩],
    [[2, 1, 0, 3]]),
  ([⟨6, by decide⟩],
    [[1, 2, 3, 0]]),
  ([⟨7, by decide⟩],
    [[2, 1, 3, 0]])
]

private def tsL8_04_10 : List (L8 × Int) :=
  [(⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, -1), (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, -1),
    (⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 1), (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, -1),
    (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, -1), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 1)]

private def groups_04 (i : Fin 11) : List (List (Fin outer_04.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_04_0
  | 1 => groups_04_1
  | 2 => groups_04_2
  | 3 => groups_04_3
  | 4 => groups_04_4
  | 5 => groups_04_5
  | 6 => groups_04_6
  | 7 => groups_04_7
  | 8 => groups_04_8
  | 9 => groups_04_9
  | _ => groups_04_10

def tsL8_04 (i : Fin 11) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_04_0
  | 1 => tsL8_04_1
  | 2 => tsL8_04_2
  | 3 => tsL8_04_3
  | 4 => tsL8_04_4
  | 5 => tsL8_04_5
  | 6 => tsL8_04_6
  | 7 => tsL8_04_7
  | 8 => tsL8_04_8
  | 9 => tsL8_04_9
  | _ => tsL8_04_10

def trLen_04 (i : Fin 11) : ℕ :=
  match i.1 with
  | 0 => 4
  | 1 => 8
  | 2 => 8
  | 3 => 8
  | 4 => 4
  | 5 => 8
  | 6 => 4
  | 7 => 8
  | 8 => 8
  | 9 => 8
  | _ => 8

private lemma meta_04_ok :
    (List.finRange dim_04).all (fun i ↦
      decide ((eds_04 i).length == 6) &&
      (eds_04 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_04 i == toL8 (legs_04 i)) &&
      decide (kL_04 i == graphKey8 ((eds_04 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_04 i == graphKey8 ((eds_04 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_04_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    ] : List (Fin dim_04))).all (fun j ↦
      checkOrbitGroupsFast blockOf_04 outer_04
        (legs_04 j) (groups_04 j) &&
      decide (tsL8_04 j ==
        (buildTermsRInt blockOf_04 outer_04
          (groups_04 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_04_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_04))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_04)
        (expected : List (ℕ × Int)),
        checkPairGo root q_04 (Nat.add (kL_04 i) (kR_04 j))
          (legsL8_04 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_04 j) = true →
        (normDen_04 : ℝ) * gramVal F H χ (eds_04 i) (legs_04 i)
          (eds_04 j) (legs_04 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_04 outer_04 outer_04_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_04_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_04 outer_04
      (legs_04 j) (groups_04 j) = true ∧
      tsL8_04 j = (buildTermsRInt blockOf_04 outer_04
        (groups_04 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_04_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_04_eq, hgv F (eds_04 i) (legs_04 i)
    (eds_04 j) (legs_04 j) (groups_04 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_04 outer_04
      outer_04_valid (eds_04 i) (legs_04 i)
      (eds_04 j) (legs_04 j) (groups_04 j) hcg]
  have hlen : (eds_04 i).length + (eds_04 j).length + q_04 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_04 i)
    (legs_04 i) (eds_04 j) hlen hloop_i hloop_j
    (Nat.add (kL_04 i) (kR_04 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_04 outer_04 (groups_04 j))
    (tsL8_04 j) horb.2 expected hok

/-! ### Block b05 (q4_kk_minus, q=4, dim=2, normDen=8) -/

abbrev q_05 : ℕ := 4
abbrev dim_05 : ℕ := 2
abbrev normDen_05 : ℕ := 8

def blockOf_05 (t : Fin 4) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3

def outer_05 : List (List (Fin 4) × Int) := [
  ([0, 1, 2, 3], 1),
  ([1, 0, 2, 3], -1),
  ([0, 1, 3, 2], -1),
  ([1, 0, 3, 2], 1),
  ([2, 3, 0, 1], -1),
  ([3, 2, 0, 1], 1),
  ([2, 3, 1, 0], 1),
  ([3, 2, 1, 0], -1)
]

lemma outer_05_valid : isValidOuter blockOf_05 outer_05 = true := by
  decide +kernel

lemma normDen_05_eq : ginCard blockOf_05 * outer_05.length = normDen_05 := by
  decide +kernel

def eds_05 (i : Fin 2) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]

def legs_05 (i : Fin 2) : Fin 4 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 3
  | _ => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2

def legsL8_05 (i : Fin 2) : L8 :=
  match i.1 with
  | 0 => ⟨0, 1, 0, 3, 0, 0, 0, 0⟩
  | _ => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩

def kL_05 (i : Fin 2) : ℕ :=
  match i.1 with
  | 0 => 36893488250498320384
  | _ => 36893490380802098208

def kR_05 (i : Fin 2) : ℕ :=
  match i.1 with
  | 0 => 43686407309467045078856522843173804834816
  | _ => 46322307963483401533445800487680361889792

private def groups_05_0 : List (List (Fin outer_05.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 3]]),
  ([⟨2, by decide⟩],
    [[0, 1, 3, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 3, 0]]),
  ([⟨4, by decide⟩],
    [[0, 3, 0, 1]]),
  ([⟨5, by decide⟩],
    [[3, 0, 0, 1]]),
  ([⟨6, by decide⟩],
    [[0, 3, 1, 0]]),
  ([⟨7, by decide⟩],
    [[3, 0, 1, 0]])
]

private def tsL8_05_0 : List (L8 × Int) :=
  [(⟨0, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 0, 0, 0, 0⟩, -1), (⟨0, 1, 3, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 3, 0, 0, 0, 0, 0⟩, 1), (⟨0, 3, 0, 1, 0, 0, 0, 0⟩, -1), (⟨3, 0, 0, 1, 0, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 0, 0, 0, 0⟩, 1), (⟨3, 0, 1, 0, 0, 0, 0, 0⟩, -1)]

private def groups_05_1 : List (List (Fin outer_05.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 2]]),
  ([⟨2, by decide⟩],
    [[0, 1, 2, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 2, 0]]),
  ([⟨4, by decide⟩],
    [[0, 2, 0, 1]]),
  ([⟨5, by decide⟩],
    [[2, 0, 0, 1]]),
  ([⟨6, by decide⟩],
    [[0, 2, 1, 0]]),
  ([⟨7, by decide⟩],
    [[2, 0, 1, 0]])
]

private def tsL8_05_1 : List (L8 × Int) :=
  [(⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, -1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 2, 0, 0, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 0, 0, 0, 0⟩, -1), (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, 1), (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, -1)]

private def groups_05 (i : Fin 2) : List (List (Fin outer_05.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_05_0
  | _ => groups_05_1

def tsL8_05 (i : Fin 2) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_05_0
  | _ => tsL8_05_1

def trLen_05 (i : Fin 2) : ℕ :=
  match i.1 with
  | 0 => 8
  | _ => 8

private lemma meta_05_ok :
    (List.finRange dim_05).all (fun i ↦
      decide ((eds_05 i).length == 6) &&
      (eds_05 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_05 i == toL8 (legs_05 i)) &&
      decide (kL_05 i == graphKey8 ((eds_05 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_05 i == graphKey8 ((eds_05 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_05_0_ok :
    (([
      0, 1
    ] : List (Fin dim_05))).all (fun j ↦
      checkOrbitGroupsFast blockOf_05 outer_05
        (legs_05 j) (groups_05 j) &&
      decide (tsL8_05 j ==
        (buildTermsRInt blockOf_05 outer_05
          (groups_05 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_05_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_05))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_05)
        (expected : List (ℕ × Int)),
        checkPairGo root q_05 (Nat.add (kL_05 i) (kR_05 j))
          (legsL8_05 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_05 j) = true →
        (normDen_05 : ℝ) * gramVal F H χ (eds_05 i) (legs_05 i)
          (eds_05 j) (legs_05 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_05 outer_05 outer_05_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_05_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_05 outer_05
      (legs_05 j) (groups_05 j) = true ∧
      tsL8_05 j = (buildTermsRInt blockOf_05 outer_05
        (groups_05 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_05_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_05_eq, hgv F (eds_05 i) (legs_05 i)
    (eds_05 j) (legs_05 j) (groups_05 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_05 outer_05
      outer_05_valid (eds_05 i) (legs_05 i)
      (eds_05 j) (legs_05 j) (groups_05 j) hcg]
  have hlen : (eds_05 i).length + (eds_05 j).length + q_05 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_05 i)
    (legs_05 i) (eds_05 j) hlen hloop_i hloop_j
    (Nat.add (kL_05 i) (kR_05 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_05 outer_05 (groups_05 j))
    (tsL8_05 j) horb.2 expected hok

/-! ### Block b06 (q4_sk_2d, q=4, dim=10, normDen=4) -/

abbrev q_06 : ℕ := 4
abbrev dim_06 : ℕ := 10
abbrev normDen_06 : ℕ := 4

def blockOf_06 (t : Fin 4) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | _ => 3

def outer_06 : List (List (Fin 4) × Int) := [
  ([0, 1, 2, 3], 1),
  ([1, 0, 2, 3], 1),
  ([0, 1, 3, 2], -1),
  ([1, 0, 3, 2], -1)
]

lemma outer_06_valid : isValidOuter blockOf_06 outer_06 = true := by
  decide +kernel

lemma normDen_06_eq : ginCard blockOf_06 * outer_06.length = normDen_06 := by
  decide +kernel

def eds_06 (i : Fin 10) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 2 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 3 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 4 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 5 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 6 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 7 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | 8 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3), (2, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3)]

def legs_06 (i : Fin 10) : Fin 4 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | _ => 1
  | 1 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | _ => 3
  | 2 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | 3 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 3
  | 4 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 3
  | 5 => fun t ↦ match t.1 with | 0 => 0 | 1 => 3 | 2 => 0 | _ => 1
  | 6 => fun t ↦ match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | _ => 2
  | 7 => fun t ↦ match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | _ => 2
  | 8 => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | _ => 1
  | _ => fun t ↦ match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | _ => 3

def legsL8_06 (i : Fin 10) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 0, 0, 0, 0⟩
  | 1 => ⟨0, 0, 0, 3, 0, 0, 0, 0⟩
  | 2 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | 3 => ⟨0, 0, 1, 3, 0, 0, 0, 0⟩
  | 4 => ⟨0, 1, 0, 3, 0, 0, 0, 0⟩
  | 5 => ⟨0, 3, 0, 1, 0, 0, 0, 0⟩
  | 6 => ⟨0, 0, 1, 2, 0, 0, 0, 0⟩
  | 7 => ⟨0, 1, 0, 2, 0, 0, 0, 0⟩
  | 8 => ⟨0, 2, 0, 1, 0, 0, 0, 0⟩
  | _ => ⟨0, 2, 0, 3, 0, 0, 0, 0⟩

def kL_06 (i : Fin 10) : ℕ :=
  match i.1 with
  | 0 => 73786977463069312000
  | 1 => 36893489350009947136
  | 2 => 36893489315650209792
  | 3 => 36893488250498320384
  | 4 => 36893488250498320384
  | 5 => 36893488250498320384
  | 6 => 36893490380802098208
  | 7 => 36893490380802098208
  | 8 => 36893490380802098208
  | _ => 2267742733344

def kR_06 (i : Fin 10) : ℕ :=
  match i.1 with
  | 0 => 88559815219170020032216145391177957376000
  | 1 => 45046207549155014016837117465840597336064
  | 2 => 45005001481285681624777099446971906654208
  | 3 => 43686407309467045078856522843173804834816
  | 4 => 43686407309467045078856522843173804834816
  | 5 => 43686407309467045078856522843173804834816
  | 6 => 46322307963483401533445800487680361889792
  | 7 => 46322307963483401533445800487680361889792
  | 8 => 46322307963483401533445800487680361889792
  | _ => 2808700293468395518066772562343001849856

private def groups_06_0 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[0, 0, 0, 1]]),
  ([⟨2, by decide⟩, ⟨3, by decide⟩],
    [[0, 0, 1, 0]])
]

private def tsL8_06_0 : List (L8 × Int) :=
  [(⟨0, 0, 0, 1, 0, 0, 0, 0⟩, 2), (⟨0, 0, 1, 0, 0, 0, 0, 0⟩, -2)]

private def groups_06_1 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[0, 0, 0, 3]]),
  ([⟨2, by decide⟩, ⟨3, by decide⟩],
    [[0, 0, 3, 0]])
]

private def tsL8_06_1 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 0, 0, 0, 0⟩, 2), (⟨0, 0, 3, 0, 0, 0, 0, 0⟩, -2)]

private def groups_06_2 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 2]]),
  ([⟨2, by decide⟩],
    [[0, 1, 2, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 2, 0]])
]

private def tsL8_06_2 : List (L8 × Int) :=
  [(⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 2, 0, 0, 0, 0, 0⟩, -1)]

private def groups_06_3 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[0, 0, 1, 3]]),
  ([⟨2, by decide⟩, ⟨3, by decide⟩],
    [[0, 0, 3, 1]])
]

private def tsL8_06_3 : List (L8 × Int) :=
  [(⟨0, 0, 1, 3, 0, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 0, 0, 0⟩, -2)]

private def groups_06_4 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 3]]),
  ([⟨2, by decide⟩],
    [[0, 1, 3, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 3, 0]])
]

private def tsL8_06_4 : List (L8 × Int) :=
  [(⟨0, 1, 0, 3, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 0, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 3, 0, 0, 0, 0, 0⟩, -1)]

private def groups_06_5 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 1]]),
  ([⟨2, by decide⟩],
    [[0, 3, 1, 0]]),
  ([⟨3, by decide⟩],
    [[3, 0, 1, 0]])
]

private def tsL8_06_5 : List (L8 × Int) :=
  [(⟨0, 3, 0, 1, 0, 0, 0, 0⟩, 1), (⟨3, 0, 0, 1, 0, 0, 0, 0⟩, 1), (⟨0, 3, 1, 0, 0, 0, 0, 0⟩, -1),
    (⟨3, 0, 1, 0, 0, 0, 0, 0⟩, -1)]

private def groups_06_6 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[0, 0, 1, 2]]),
  ([⟨2, by decide⟩, ⟨3, by decide⟩],
    [[0, 0, 2, 1]])
]

private def tsL8_06_6 : List (L8 × Int) :=
  [(⟨0, 0, 1, 2, 0, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 0, 0, 0⟩, -2)]

private def groups_06_7 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 2]]),
  ([⟨2, by decide⟩],
    [[0, 1, 2, 0]]),
  ([⟨3, by decide⟩],
    [[1, 0, 2, 0]])
]

private def tsL8_06_7 : List (L8 × Int) :=
  [(⟨0, 1, 0, 2, 0, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 0, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 0, 0, 0⟩, -1),
    (⟨1, 0, 2, 0, 0, 0, 0, 0⟩, -1)]

private def groups_06_8 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 0, 0, 1]]),
  ([⟨2, by decide⟩],
    [[0, 2, 1, 0]]),
  ([⟨3, by decide⟩],
    [[2, 0, 1, 0]])
]

private def tsL8_06_8 : List (L8 × Int) :=
  [(⟨0, 2, 0, 1, 0, 0, 0, 0⟩, 1), (⟨2, 0, 0, 1, 0, 0, 0, 0⟩, 1), (⟨0, 2, 1, 0, 0, 0, 0, 0⟩, -1),
    (⟨2, 0, 1, 0, 0, 0, 0, 0⟩, -1)]

private def groups_06_9 : List (List (Fin outer_06.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 0, 3]]),
  ([⟨2, by decide⟩],
    [[0, 2, 3, 0]]),
  ([⟨3, by decide⟩],
    [[2, 0, 3, 0]])
]

private def tsL8_06_9 : List (L8 × Int) :=
  [(⟨0, 2, 0, 3, 0, 0, 0, 0⟩, 1), (⟨2, 0, 0, 3, 0, 0, 0, 0⟩, 1), (⟨0, 2, 3, 0, 0, 0, 0, 0⟩, -1),
    (⟨2, 0, 3, 0, 0, 0, 0, 0⟩, -1)]

private def groups_06 (i : Fin 10) : List (List (Fin outer_06.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_06_0
  | 1 => groups_06_1
  | 2 => groups_06_2
  | 3 => groups_06_3
  | 4 => groups_06_4
  | 5 => groups_06_5
  | 6 => groups_06_6
  | 7 => groups_06_7
  | 8 => groups_06_8
  | _ => groups_06_9

def tsL8_06 (i : Fin 10) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_06_0
  | 1 => tsL8_06_1
  | 2 => tsL8_06_2
  | 3 => tsL8_06_3
  | 4 => tsL8_06_4
  | 5 => tsL8_06_5
  | 6 => tsL8_06_6
  | 7 => tsL8_06_7
  | 8 => tsL8_06_8
  | _ => tsL8_06_9

def trLen_06 (i : Fin 10) : ℕ :=
  match i.1 with
  | 0 => 2
  | 1 => 2
  | 2 => 4
  | 3 => 2
  | 4 => 4
  | 5 => 4
  | 6 => 2
  | 7 => 4
  | 8 => 4
  | _ => 4

private lemma meta_06_ok :
    (List.finRange dim_06).all (fun i ↦
      decide ((eds_06 i).length == 6) &&
      (eds_06 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_06 i == toL8 (legs_06 i)) &&
      decide (kL_06 i == graphKey8 ((eds_06 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_06 i == graphKey8 ((eds_06 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_06_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9
    ] : List (Fin dim_06))).all (fun j ↦
      checkOrbitGroupsFast blockOf_06 outer_06
        (legs_06 j) (groups_06 j) &&
      decide (tsL8_06 j ==
        (buildTermsRInt blockOf_06 outer_06
          (groups_06 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_06_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_06))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_06)
        (expected : List (ℕ × Int)),
        checkPairGo root q_06 (Nat.add (kL_06 i) (kR_06 j))
          (legsL8_06 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_06 j) = true →
        (normDen_06 : ℝ) * gramVal F H χ (eds_06 i) (legs_06 i)
          (eds_06 j) (legs_06 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_06 outer_06 outer_06_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_06_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_06 outer_06
      (legs_06 j) (groups_06 j) = true ∧
      tsL8_06 j = (buildTermsRInt blockOf_06 outer_06
        (groups_06 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_06_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_06_eq, hgv F (eds_06 i) (legs_06 i)
    (eds_06 j) (legs_06 j) (groups_06 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_06 outer_06
      outer_06_valid (eds_06 i) (legs_06 i)
      (eds_06 j) (legs_06 j) (groups_06 j) hcg]
  have hlen : (eds_06 i).length + (eds_06 j).length + q_06 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_06 i)
    (legs_06 i) (eds_06 j) hlen hloop_i hloop_j
    (Nat.add (kL_06 i) (kR_06 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_06 outer_06 (groups_06 j))
    (tsL8_06 j) horb.2 expected hok

/-! ### Block b07 (q6_6, q=6, dim=10, normDen=720) -/

abbrev q_07 : ℕ := 6
abbrev dim_07 : ℕ := 10
abbrev normDen_07 : ℕ := 720

def blockOf_07 (t : Fin 6) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 0 | 4 => 0 | _ => 0

def outer_07 : List (List (Fin 6) × Int) := [
  ([0, 1, 2, 3, 4, 5], 1)
]

lemma outer_07_valid : isValidOuter blockOf_07 outer_07 = true := by
  decide +kernel

lemma normDen_07_eq : ginCard blockOf_07 * outer_07.length = normDen_07 := by
  decide +kernel

def eds_07 (i : Fin 10) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 2 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 3 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 4 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 5 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 6 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 7 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 8 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]

def legs_07 (i : Fin 10) : Fin 6 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1
  | 1 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 2
  | 2 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 3
  | 3 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 4 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 3 | _ => 3
  | 5 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2
  | 6 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 7 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 3 | _ => 3
  | 8 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | _ => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 2 | _ => 3

def legsL8_07 (i : Fin 10) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 1, 1, 0, 0⟩
  | 1 => ⟨0, 0, 0, 1, 1, 2, 0, 0⟩
  | 2 => ⟨0, 0, 0, 1, 1, 3, 0, 0⟩
  | 3 => ⟨0, 0, 0, 1, 2, 3, 0, 0⟩
  | 4 => ⟨0, 0, 0, 1, 3, 3, 0, 0⟩
  | 5 => ⟨0, 0, 1, 1, 2, 2, 0, 0⟩
  | 6 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 7 => ⟨0, 0, 1, 2, 3, 3, 0, 0⟩
  | 8 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | _ => ⟨0, 0, 1, 2, 2, 3, 0, 0⟩

def kL_07 (i : Fin 10) : ℕ :=
  match i.1 with
  | 0 => 110680464476617049088
  | 1 => 73786977428709573632
  | 2 => 73786976363557684224
  | 3 => 36893489315650208768
  | 4 => 36893488250498319360
  | 5 => 36893489281290471424
  | 6 => 36893488216138582016
  | 7 => 103079217152
  | 8 => 36893489281290470432
  | _ => 2233382994976

def kR_07 (i : Fin 10) : ℕ :=
  match i.1 with
  | 0 => 130712293421501272193741674886788244570112
  | 1 => 88517279923304902724283223565248986349568
  | 2 => 87198685751486266178362646961450884530176
  | 3 => 45003672253289896708904195639911626309632
  | 4 => 43685078081471260162983619036113524490240
  | 5 => 44962466185420564316844177621042935627776
  | 6 => 43643872013601927770923601017244833808384
  | 7 => 130264343586921755544573091907473768448
  | 8 => 44961178495799647679592302057953289043968
  | _ => 2766164997603278210133850736414030823424

private def groups_07_0 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 0, 1, 1, 0, 0], [0, 1, 1, 1, 0, 0],
      [1, 1, 0, 0, 1, 0], [1, 0, 1, 0, 1, 0], [0, 1, 1, 0, 1, 0], [1, 0, 0, 1, 1, 0],
      [0, 1, 0, 1, 1, 0], [0, 0, 1, 1, 1, 0], [1, 1, 0, 0, 0, 1], [1, 0, 1, 0, 0, 1],
      [0, 1, 1, 0, 0, 1], [1, 0, 0, 1, 0, 1], [0, 1, 0, 1, 0, 1], [0, 0, 1, 1, 0, 1],
      [1, 0, 0, 0, 1, 1], [0, 1, 0, 0, 1, 1], [0, 0, 1, 0, 1, 1], [0, 0, 0, 1, 1, 1]])
]

private def tsL8_07_0 : List (L8 × Int) :=
  [(⟨1, 1, 1, 0, 0, 0, 0, 0⟩, 36), (⟨1, 1, 0, 1, 0, 0, 0, 0⟩, 36),
    (⟨1, 0, 1, 1, 0, 0, 0, 0⟩, 36), (⟨0, 1, 1, 1, 0, 0, 0, 0⟩, 36),
    (⟨1, 1, 0, 0, 1, 0, 0, 0⟩, 36), (⟨1, 0, 1, 0, 1, 0, 0, 0⟩, 36),
    (⟨0, 1, 1, 0, 1, 0, 0, 0⟩, 36), (⟨1, 0, 0, 1, 1, 0, 0, 0⟩, 36),
    (⟨0, 1, 0, 1, 1, 0, 0, 0⟩, 36), (⟨0, 0, 1, 1, 1, 0, 0, 0⟩, 36),
    (⟨1, 1, 0, 0, 0, 1, 0, 0⟩, 36), (⟨1, 0, 1, 0, 0, 1, 0, 0⟩, 36),
    (⟨0, 1, 1, 0, 0, 1, 0, 0⟩, 36), (⟨1, 0, 0, 1, 0, 1, 0, 0⟩, 36),
    (⟨0, 1, 0, 1, 0, 1, 0, 0⟩, 36), (⟨0, 0, 1, 1, 0, 1, 0, 0⟩, 36),
    (⟨1, 0, 0, 0, 1, 1, 0, 0⟩, 36), (⟨0, 1, 0, 0, 1, 1, 0, 0⟩, 36),
    (⟨0, 0, 1, 0, 1, 1, 0, 0⟩, 36), (⟨0, 0, 0, 1, 1, 1, 0, 0⟩, 36)]

private def groups_07_1 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 1, 0, 0, 0], [1, 2, 1, 0, 0, 0], [1, 1, 2, 0, 0, 0], [2, 1, 0, 1, 0, 0],
      [1, 2, 0, 1, 0, 0], [2, 0, 1, 1, 0, 0], [0, 2, 1, 1, 0, 0], [1, 0, 2, 1, 0, 0],
      [0, 1, 2, 1, 0, 0], [1, 1, 0, 2, 0, 0], [1, 0, 1, 2, 0, 0], [0, 1, 1, 2, 0, 0],
      [2, 1, 0, 0, 1, 0], [1, 2, 0, 0, 1, 0], [2, 0, 1, 0, 1, 0], [0, 2, 1, 0, 1, 0],
      [1, 0, 2, 0, 1, 0], [0, 1, 2, 0, 1, 0], [2, 0, 0, 1, 1, 0], [0, 2, 0, 1, 1, 0],
      [0, 0, 2, 1, 1, 0], [1, 0, 0, 2, 1, 0], [0, 1, 0, 2, 1, 0], [0, 0, 1, 2, 1, 0],
      [1, 1, 0, 0, 2, 0], [1, 0, 1, 0, 2, 0], [0, 1, 1, 0, 2, 0], [1, 0, 0, 1, 2, 0],
      [0, 1, 0, 1, 2, 0], [0, 0, 1, 1, 2, 0], [2, 1, 0, 0, 0, 1], [1, 2, 0, 0, 0, 1],
      [2, 0, 1, 0, 0, 1], [0, 2, 1, 0, 0, 1], [1, 0, 2, 0, 0, 1], [0, 1, 2, 0, 0, 1],
      [2, 0, 0, 1, 0, 1], [0, 2, 0, 1, 0, 1], [0, 0, 2, 1, 0, 1], [1, 0, 0, 2, 0, 1],
      [0, 1, 0, 2, 0, 1], [0, 0, 1, 2, 0, 1], [2, 0, 0, 0, 1, 1], [0, 2, 0, 0, 1, 1],
      [0, 0, 2, 0, 1, 1], [0, 0, 0, 2, 1, 1], [1, 0, 0, 0, 2, 1], [0, 1, 0, 0, 2, 1],
      [0, 0, 1, 0, 2, 1], [0, 0, 0, 1, 2, 1], [1, 1, 0, 0, 0, 2], [1, 0, 1, 0, 0, 2],
      [0, 1, 1, 0, 0, 2], [1, 0, 0, 1, 0, 2], [0, 1, 0, 1, 0, 2], [0, 0, 1, 1, 0, 2],
      [1, 0, 0, 0, 1, 2], [0, 1, 0, 0, 1, 2], [0, 0, 1, 0, 1, 2], [0, 0, 0, 1, 1, 2]])
]

private def tsL8_07_1 : List (L8 × Int) :=
  [(⟨2, 1, 1, 0, 0, 0, 0, 0⟩, 12), (⟨1, 2, 1, 0, 0, 0, 0, 0⟩, 12),
    (⟨1, 1, 2, 0, 0, 0, 0, 0⟩, 12), (⟨2, 1, 0, 1, 0, 0, 0, 0⟩, 12),
    (⟨1, 2, 0, 1, 0, 0, 0, 0⟩, 12), (⟨2, 0, 1, 1, 0, 0, 0, 0⟩, 12),
    (⟨0, 2, 1, 1, 0, 0, 0, 0⟩, 12), (⟨1, 0, 2, 1, 0, 0, 0, 0⟩, 12),
    (⟨0, 1, 2, 1, 0, 0, 0, 0⟩, 12), (⟨1, 1, 0, 2, 0, 0, 0, 0⟩, 12),
    (⟨1, 0, 1, 2, 0, 0, 0, 0⟩, 12), (⟨0, 1, 1, 2, 0, 0, 0, 0⟩, 12),
    (⟨2, 1, 0, 0, 1, 0, 0, 0⟩, 12), (⟨1, 2, 0, 0, 1, 0, 0, 0⟩, 12),
    (⟨2, 0, 1, 0, 1, 0, 0, 0⟩, 12), (⟨0, 2, 1, 0, 1, 0, 0, 0⟩, 12),
    (⟨1, 0, 2, 0, 1, 0, 0, 0⟩, 12), (⟨0, 1, 2, 0, 1, 0, 0, 0⟩, 12),
    (⟨2, 0, 0, 1, 1, 0, 0, 0⟩, 12), (⟨0, 2, 0, 1, 1, 0, 0, 0⟩, 12),
    (⟨0, 0, 2, 1, 1, 0, 0, 0⟩, 12), (⟨1, 0, 0, 2, 1, 0, 0, 0⟩, 12),
    (⟨0, 1, 0, 2, 1, 0, 0, 0⟩, 12), (⟨0, 0, 1, 2, 1, 0, 0, 0⟩, 12),
    (⟨1, 1, 0, 0, 2, 0, 0, 0⟩, 12), (⟨1, 0, 1, 0, 2, 0, 0, 0⟩, 12),
    (⟨0, 1, 1, 0, 2, 0, 0, 0⟩, 12), (⟨1, 0, 0, 1, 2, 0, 0, 0⟩, 12),
    (⟨0, 1, 0, 1, 2, 0, 0, 0⟩, 12), (⟨0, 0, 1, 1, 2, 0, 0, 0⟩, 12),
    (⟨2, 1, 0, 0, 0, 1, 0, 0⟩, 12), (⟨1, 2, 0, 0, 0, 1, 0, 0⟩, 12),
    (⟨2, 0, 1, 0, 0, 1, 0, 0⟩, 12), (⟨0, 2, 1, 0, 0, 1, 0, 0⟩, 12),
    (⟨1, 0, 2, 0, 0, 1, 0, 0⟩, 12), (⟨0, 1, 2, 0, 0, 1, 0, 0⟩, 12),
    (⟨2, 0, 0, 1, 0, 1, 0, 0⟩, 12), (⟨0, 2, 0, 1, 0, 1, 0, 0⟩, 12),
    (⟨0, 0, 2, 1, 0, 1, 0, 0⟩, 12), (⟨1, 0, 0, 2, 0, 1, 0, 0⟩, 12),
    (⟨0, 1, 0, 2, 0, 1, 0, 0⟩, 12), (⟨0, 0, 1, 2, 0, 1, 0, 0⟩, 12),
    (⟨2, 0, 0, 0, 1, 1, 0, 0⟩, 12), (⟨0, 2, 0, 0, 1, 1, 0, 0⟩, 12),
    (⟨0, 0, 2, 0, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 2, 1, 1, 0, 0⟩, 12),
    (⟨1, 0, 0, 0, 2, 1, 0, 0⟩, 12), (⟨0, 1, 0, 0, 2, 1, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 2, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 2, 1, 0, 0⟩, 12),
    (⟨1, 1, 0, 0, 0, 2, 0, 0⟩, 12), (⟨1, 0, 1, 0, 0, 2, 0, 0⟩, 12),
    (⟨0, 1, 1, 0, 0, 2, 0, 0⟩, 12), (⟨1, 0, 0, 1, 0, 2, 0, 0⟩, 12),
    (⟨0, 1, 0, 1, 0, 2, 0, 0⟩, 12), (⟨0, 0, 1, 1, 0, 2, 0, 0⟩, 12),
    (⟨1, 0, 0, 0, 1, 2, 0, 0⟩, 12), (⟨0, 1, 0, 0, 1, 2, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 1, 2, 0, 0⟩, 12), (⟨0, 0, 0, 1, 1, 2, 0, 0⟩, 12)]

private def groups_07_2 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 1, 0, 0, 0], [1, 3, 1, 0, 0, 0], [1, 1, 3, 0, 0, 0], [3, 1, 0, 1, 0, 0],
      [1, 3, 0, 1, 0, 0], [3, 0, 1, 1, 0, 0], [0, 3, 1, 1, 0, 0], [1, 0, 3, 1, 0, 0],
      [0, 1, 3, 1, 0, 0], [1, 1, 0, 3, 0, 0], [1, 0, 1, 3, 0, 0], [0, 1, 1, 3, 0, 0],
      [3, 1, 0, 0, 1, 0], [1, 3, 0, 0, 1, 0], [3, 0, 1, 0, 1, 0], [0, 3, 1, 0, 1, 0],
      [1, 0, 3, 0, 1, 0], [0, 1, 3, 0, 1, 0], [3, 0, 0, 1, 1, 0], [0, 3, 0, 1, 1, 0],
      [0, 0, 3, 1, 1, 0], [1, 0, 0, 3, 1, 0], [0, 1, 0, 3, 1, 0], [0, 0, 1, 3, 1, 0],
      [1, 1, 0, 0, 3, 0], [1, 0, 1, 0, 3, 0], [0, 1, 1, 0, 3, 0], [1, 0, 0, 1, 3, 0],
      [0, 1, 0, 1, 3, 0], [0, 0, 1, 1, 3, 0], [3, 1, 0, 0, 0, 1], [1, 3, 0, 0, 0, 1],
      [3, 0, 1, 0, 0, 1], [0, 3, 1, 0, 0, 1], [1, 0, 3, 0, 0, 1], [0, 1, 3, 0, 0, 1],
      [3, 0, 0, 1, 0, 1], [0, 3, 0, 1, 0, 1], [0, 0, 3, 1, 0, 1], [1, 0, 0, 3, 0, 1],
      [0, 1, 0, 3, 0, 1], [0, 0, 1, 3, 0, 1], [3, 0, 0, 0, 1, 1], [0, 3, 0, 0, 1, 1],
      [0, 0, 3, 0, 1, 1], [0, 0, 0, 3, 1, 1], [1, 0, 0, 0, 3, 1], [0, 1, 0, 0, 3, 1],
      [0, 0, 1, 0, 3, 1], [0, 0, 0, 1, 3, 1], [1, 1, 0, 0, 0, 3], [1, 0, 1, 0, 0, 3],
      [0, 1, 1, 0, 0, 3], [1, 0, 0, 1, 0, 3], [0, 1, 0, 1, 0, 3], [0, 0, 1, 1, 0, 3],
      [1, 0, 0, 0, 1, 3], [0, 1, 0, 0, 1, 3], [0, 0, 1, 0, 1, 3], [0, 0, 0, 1, 1, 3]])
]

private def tsL8_07_2 : List (L8 × Int) :=
  [(⟨3, 1, 1, 0, 0, 0, 0, 0⟩, 12), (⟨1, 3, 1, 0, 0, 0, 0, 0⟩, 12),
    (⟨1, 1, 3, 0, 0, 0, 0, 0⟩, 12), (⟨3, 1, 0, 1, 0, 0, 0, 0⟩, 12),
    (⟨1, 3, 0, 1, 0, 0, 0, 0⟩, 12), (⟨3, 0, 1, 1, 0, 0, 0, 0⟩, 12),
    (⟨0, 3, 1, 1, 0, 0, 0, 0⟩, 12), (⟨1, 0, 3, 1, 0, 0, 0, 0⟩, 12),
    (⟨0, 1, 3, 1, 0, 0, 0, 0⟩, 12), (⟨1, 1, 0, 3, 0, 0, 0, 0⟩, 12),
    (⟨1, 0, 1, 3, 0, 0, 0, 0⟩, 12), (⟨0, 1, 1, 3, 0, 0, 0, 0⟩, 12),
    (⟨3, 1, 0, 0, 1, 0, 0, 0⟩, 12), (⟨1, 3, 0, 0, 1, 0, 0, 0⟩, 12),
    (⟨3, 0, 1, 0, 1, 0, 0, 0⟩, 12), (⟨0, 3, 1, 0, 1, 0, 0, 0⟩, 12),
    (⟨1, 0, 3, 0, 1, 0, 0, 0⟩, 12), (⟨0, 1, 3, 0, 1, 0, 0, 0⟩, 12),
    (⟨3, 0, 0, 1, 1, 0, 0, 0⟩, 12), (⟨0, 3, 0, 1, 1, 0, 0, 0⟩, 12),
    (⟨0, 0, 3, 1, 1, 0, 0, 0⟩, 12), (⟨1, 0, 0, 3, 1, 0, 0, 0⟩, 12),
    (⟨0, 1, 0, 3, 1, 0, 0, 0⟩, 12), (⟨0, 0, 1, 3, 1, 0, 0, 0⟩, 12),
    (⟨1, 1, 0, 0, 3, 0, 0, 0⟩, 12), (⟨1, 0, 1, 0, 3, 0, 0, 0⟩, 12),
    (⟨0, 1, 1, 0, 3, 0, 0, 0⟩, 12), (⟨1, 0, 0, 1, 3, 0, 0, 0⟩, 12),
    (⟨0, 1, 0, 1, 3, 0, 0, 0⟩, 12), (⟨0, 0, 1, 1, 3, 0, 0, 0⟩, 12),
    (⟨3, 1, 0, 0, 0, 1, 0, 0⟩, 12), (⟨1, 3, 0, 0, 0, 1, 0, 0⟩, 12),
    (⟨3, 0, 1, 0, 0, 1, 0, 0⟩, 12), (⟨0, 3, 1, 0, 0, 1, 0, 0⟩, 12),
    (⟨1, 0, 3, 0, 0, 1, 0, 0⟩, 12), (⟨0, 1, 3, 0, 0, 1, 0, 0⟩, 12),
    (⟨3, 0, 0, 1, 0, 1, 0, 0⟩, 12), (⟨0, 3, 0, 1, 0, 1, 0, 0⟩, 12),
    (⟨0, 0, 3, 1, 0, 1, 0, 0⟩, 12), (⟨1, 0, 0, 3, 0, 1, 0, 0⟩, 12),
    (⟨0, 1, 0, 3, 0, 1, 0, 0⟩, 12), (⟨0, 0, 1, 3, 0, 1, 0, 0⟩, 12),
    (⟨3, 0, 0, 0, 1, 1, 0, 0⟩, 12), (⟨0, 3, 0, 0, 1, 1, 0, 0⟩, 12),
    (⟨0, 0, 3, 0, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 3, 1, 1, 0, 0⟩, 12),
    (⟨1, 0, 0, 0, 3, 1, 0, 0⟩, 12), (⟨0, 1, 0, 0, 3, 1, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 3, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 3, 1, 0, 0⟩, 12),
    (⟨1, 1, 0, 0, 0, 3, 0, 0⟩, 12), (⟨1, 0, 1, 0, 0, 3, 0, 0⟩, 12),
    (⟨0, 1, 1, 0, 0, 3, 0, 0⟩, 12), (⟨1, 0, 0, 1, 0, 3, 0, 0⟩, 12),
    (⟨0, 1, 0, 1, 0, 3, 0, 0⟩, 12), (⟨0, 0, 1, 1, 0, 3, 0, 0⟩, 12),
    (⟨1, 0, 0, 0, 1, 3, 0, 0⟩, 12), (⟨0, 1, 0, 0, 1, 3, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 1, 3, 0, 0⟩, 12), (⟨0, 0, 0, 1, 1, 3, 0, 0⟩, 12)]

private def groups_07_3 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 0, 0, 0], [2, 3, 1, 0, 0, 0], [3, 1, 2, 0, 0, 0], [1, 3, 2, 0, 0, 0],
      [2, 1, 3, 0, 0, 0], [1, 2, 3, 0, 0, 0], [3, 2, 0, 1, 0, 0], [2, 3, 0, 1, 0, 0],
      [3, 0, 2, 1, 0, 0], [0, 3, 2, 1, 0, 0], [2, 0, 3, 1, 0, 0], [0, 2, 3, 1, 0, 0],
      [3, 1, 0, 2, 0, 0], [1, 3, 0, 2, 0, 0], [3, 0, 1, 2, 0, 0], [0, 3, 1, 2, 0, 0],
      [1, 0, 3, 2, 0, 0], [0, 1, 3, 2, 0, 0], [2, 1, 0, 3, 0, 0], [1, 2, 0, 3, 0, 0],
      [2, 0, 1, 3, 0, 0], [0, 2, 1, 3, 0, 0], [1, 0, 2, 3, 0, 0], [0, 1, 2, 3, 0, 0],
      [3, 2, 0, 0, 1, 0], [2, 3, 0, 0, 1, 0], [3, 0, 2, 0, 1, 0], [0, 3, 2, 0, 1, 0],
      [2, 0, 3, 0, 1, 0], [0, 2, 3, 0, 1, 0], [3, 0, 0, 2, 1, 0], [0, 3, 0, 2, 1, 0],
      [0, 0, 3, 2, 1, 0], [2, 0, 0, 3, 1, 0], [0, 2, 0, 3, 1, 0], [0, 0, 2, 3, 1, 0],
      [3, 1, 0, 0, 2, 0], [1, 3, 0, 0, 2, 0], [3, 0, 1, 0, 2, 0], [0, 3, 1, 0, 2, 0],
      [1, 0, 3, 0, 2, 0], [0, 1, 3, 0, 2, 0], [3, 0, 0, 1, 2, 0], [0, 3, 0, 1, 2, 0],
      [0, 0, 3, 1, 2, 0], [1, 0, 0, 3, 2, 0], [0, 1, 0, 3, 2, 0], [0, 0, 1, 3, 2, 0],
      [2, 1, 0, 0, 3, 0], [1, 2, 0, 0, 3, 0], [2, 0, 1, 0, 3, 0], [0, 2, 1, 0, 3, 0],
      [1, 0, 2, 0, 3, 0], [0, 1, 2, 0, 3, 0], [2, 0, 0, 1, 3, 0], [0, 2, 0, 1, 3, 0],
      [0, 0, 2, 1, 3, 0], [1, 0, 0, 2, 3, 0], [0, 1, 0, 2, 3, 0], [0, 0, 1, 2, 3, 0]]
    ++ [[3, 2, 0, 0, 0, 1], [2, 3, 0, 0, 0, 1], [3, 0, 2, 0, 0, 1], [0, 3, 2, 0, 0, 1],
      [2, 0, 3, 0, 0, 1], [0, 2, 3, 0, 0, 1], [3, 0, 0, 2, 0, 1], [0, 3, 0, 2, 0, 1],
      [0, 0, 3, 2, 0, 1], [2, 0, 0, 3, 0, 1], [0, 2, 0, 3, 0, 1], [0, 0, 2, 3, 0, 1],
      [3, 0, 0, 0, 2, 1], [0, 3, 0, 0, 2, 1], [0, 0, 3, 0, 2, 1], [0, 0, 0, 3, 2, 1],
      [2, 0, 0, 0, 3, 1], [0, 2, 0, 0, 3, 1], [0, 0, 2, 0, 3, 1], [0, 0, 0, 2, 3, 1],
      [3, 1, 0, 0, 0, 2], [1, 3, 0, 0, 0, 2], [3, 0, 1, 0, 0, 2], [0, 3, 1, 0, 0, 2],
      [1, 0, 3, 0, 0, 2], [0, 1, 3, 0, 0, 2], [3, 0, 0, 1, 0, 2], [0, 3, 0, 1, 0, 2],
      [0, 0, 3, 1, 0, 2], [1, 0, 0, 3, 0, 2], [0, 1, 0, 3, 0, 2], [0, 0, 1, 3, 0, 2],
      [3, 0, 0, 0, 1, 2], [0, 3, 0, 0, 1, 2], [0, 0, 3, 0, 1, 2], [0, 0, 0, 3, 1, 2],
      [1, 0, 0, 0, 3, 2], [0, 1, 0, 0, 3, 2], [0, 0, 1, 0, 3, 2], [0, 0, 0, 1, 3, 2],
      [2, 1, 0, 0, 0, 3], [1, 2, 0, 0, 0, 3], [2, 0, 1, 0, 0, 3], [0, 2, 1, 0, 0, 3],
      [1, 0, 2, 0, 0, 3], [0, 1, 2, 0, 0, 3], [2, 0, 0, 1, 0, 3], [0, 2, 0, 1, 0, 3],
      [0, 0, 2, 1, 0, 3], [1, 0, 0, 2, 0, 3], [0, 1, 0, 2, 0, 3], [0, 0, 1, 2, 0, 3],
      [2, 0, 0, 0, 1, 3], [0, 2, 0, 0, 1, 3], [0, 0, 2, 0, 1, 3], [0, 0, 0, 2, 1, 3],
      [1, 0, 0, 0, 2, 3], [0, 1, 0, 0, 2, 3], [0, 0, 1, 0, 2, 3], [0, 0, 0, 1, 2, 3]])
]

private def tsL8_07_3 : List (L8 × Int) :=
  [(⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 6), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 6), (⟨3, 1, 2, 0, 0, 0, 0, 0⟩, 6),
    (⟨1, 3, 2, 0, 0, 0, 0, 0⟩, 6), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 6), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, 6),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 6), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 6), (⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 6),
    (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 6), (⟨2, 0, 3, 1, 0, 0, 0, 0⟩, 6), (⟨0, 2, 3, 1, 0, 0, 0, 0⟩, 6),
    (⟨3, 1, 0, 2, 0, 0, 0, 0⟩, 6), (⟨1, 3, 0, 2, 0, 0, 0, 0⟩, 6), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, 6),
    (⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 6), (⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 6), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 6),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, 6), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 6), (⟨2, 0, 1, 3, 0, 0, 0, 0⟩, 6),
    (⟨0, 2, 1, 3, 0, 0, 0, 0⟩, 6), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 6), (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 6),
    (⟨3, 2, 0, 0, 1, 0, 0, 0⟩, 6), (⟨2, 3, 0, 0, 1, 0, 0, 0⟩, 6), (⟨3, 0, 2, 0, 1, 0, 0, 0⟩, 6),
    (⟨0, 3, 2, 0, 1, 0, 0, 0⟩, 6), (⟨2, 0, 3, 0, 1, 0, 0, 0⟩, 6), (⟨0, 2, 3, 0, 1, 0, 0, 0⟩, 6),
    (⟨3, 0, 0, 2, 1, 0, 0, 0⟩, 6), (⟨0, 3, 0, 2, 1, 0, 0, 0⟩, 6), (⟨0, 0, 3, 2, 1, 0, 0, 0⟩, 6),
    (⟨2, 0, 0, 3, 1, 0, 0, 0⟩, 6), (⟨0, 2, 0, 3, 1, 0, 0, 0⟩, 6), (⟨0, 0, 2, 3, 1, 0, 0, 0⟩, 6),
    (⟨3, 1, 0, 0, 2, 0, 0, 0⟩, 6), (⟨1, 3, 0, 0, 2, 0, 0, 0⟩, 6), (⟨3, 0, 1, 0, 2, 0, 0, 0⟩, 6),
    (⟨0, 3, 1, 0, 2, 0, 0, 0⟩, 6), (⟨1, 0, 3, 0, 2, 0, 0, 0⟩, 6), (⟨0, 1, 3, 0, 2, 0, 0, 0⟩, 6),
    (⟨3, 0, 0, 1, 2, 0, 0, 0⟩, 6), (⟨0, 3, 0, 1, 2, 0, 0, 0⟩, 6), (⟨0, 0, 3, 1, 2, 0, 0, 0⟩, 6),
    (⟨1, 0, 0, 3, 2, 0, 0, 0⟩, 6), (⟨0, 1, 0, 3, 2, 0, 0, 0⟩, 6), (⟨0, 0, 1, 3, 2, 0, 0, 0⟩, 6),
    (⟨2, 1, 0, 0, 3, 0, 0, 0⟩, 6), (⟨1, 2, 0, 0, 3, 0, 0, 0⟩, 6), (⟨2, 0, 1, 0, 3, 0, 0, 0⟩, 6),
    (⟨0, 2, 1, 0, 3, 0, 0, 0⟩, 6), (⟨1, 0, 2, 0, 3, 0, 0, 0⟩, 6), (⟨0, 1, 2, 0, 3, 0, 0, 0⟩, 6),
    (⟨2, 0, 0, 1, 3, 0, 0, 0⟩, 6), (⟨0, 2, 0, 1, 3, 0, 0, 0⟩, 6), (⟨0, 0, 2, 1, 3, 0, 0, 0⟩, 6),
    (⟨1, 0, 0, 2, 3, 0, 0, 0⟩, 6), (⟨0, 1, 0, 2, 3, 0, 0, 0⟩, 6), (⟨0, 0, 1, 2, 3, 0, 0, 0⟩, 6)]
  ++ [(⟨3, 2, 0, 0, 0, 1, 0, 0⟩, 6), (⟨2, 3, 0, 0, 0, 1, 0, 0⟩, 6),
    (⟨3, 0, 2, 0, 0, 1, 0, 0⟩, 6), (⟨0, 3, 2, 0, 0, 1, 0, 0⟩, 6), (⟨2, 0, 3, 0, 0, 1, 0, 0⟩, 6),
    (⟨0, 2, 3, 0, 0, 1, 0, 0⟩, 6), (⟨3, 0, 0, 2, 0, 1, 0, 0⟩, 6), (⟨0, 3, 0, 2, 0, 1, 0, 0⟩, 6),
    (⟨0, 0, 3, 2, 0, 1, 0, 0⟩, 6), (⟨2, 0, 0, 3, 0, 1, 0, 0⟩, 6), (⟨0, 2, 0, 3, 0, 1, 0, 0⟩, 6),
    (⟨0, 0, 2, 3, 0, 1, 0, 0⟩, 6), (⟨3, 0, 0, 0, 2, 1, 0, 0⟩, 6), (⟨0, 3, 0, 0, 2, 1, 0, 0⟩, 6),
    (⟨0, 0, 3, 0, 2, 1, 0, 0⟩, 6), (⟨0, 0, 0, 3, 2, 1, 0, 0⟩, 6), (⟨2, 0, 0, 0, 3, 1, 0, 0⟩, 6),
    (⟨0, 2, 0, 0, 3, 1, 0, 0⟩, 6), (⟨0, 0, 2, 0, 3, 1, 0, 0⟩, 6), (⟨0, 0, 0, 2, 3, 1, 0, 0⟩, 6),
    (⟨3, 1, 0, 0, 0, 2, 0, 0⟩, 6), (⟨1, 3, 0, 0, 0, 2, 0, 0⟩, 6), (⟨3, 0, 1, 0, 0, 2, 0, 0⟩, 6),
    (⟨0, 3, 1, 0, 0, 2, 0, 0⟩, 6), (⟨1, 0, 3, 0, 0, 2, 0, 0⟩, 6), (⟨0, 1, 3, 0, 0, 2, 0, 0⟩, 6),
    (⟨3, 0, 0, 1, 0, 2, 0, 0⟩, 6), (⟨0, 3, 0, 1, 0, 2, 0, 0⟩, 6), (⟨0, 0, 3, 1, 0, 2, 0, 0⟩, 6),
    (⟨1, 0, 0, 3, 0, 2, 0, 0⟩, 6), (⟨0, 1, 0, 3, 0, 2, 0, 0⟩, 6), (⟨0, 0, 1, 3, 0, 2, 0, 0⟩, 6),
    (⟨3, 0, 0, 0, 1, 2, 0, 0⟩, 6), (⟨0, 3, 0, 0, 1, 2, 0, 0⟩, 6), (⟨0, 0, 3, 0, 1, 2, 0, 0⟩, 6),
    (⟨0, 0, 0, 3, 1, 2, 0, 0⟩, 6), (⟨1, 0, 0, 0, 3, 2, 0, 0⟩, 6), (⟨0, 1, 0, 0, 3, 2, 0, 0⟩, 6),
    (⟨0, 0, 1, 0, 3, 2, 0, 0⟩, 6), (⟨0, 0, 0, 1, 3, 2, 0, 0⟩, 6), (⟨2, 1, 0, 0, 0, 3, 0, 0⟩, 6),
    (⟨1, 2, 0, 0, 0, 3, 0, 0⟩, 6), (⟨2, 0, 1, 0, 0, 3, 0, 0⟩, 6), (⟨0, 2, 1, 0, 0, 3, 0, 0⟩, 6),
    (⟨1, 0, 2, 0, 0, 3, 0, 0⟩, 6), (⟨0, 1, 2, 0, 0, 3, 0, 0⟩, 6), (⟨2, 0, 0, 1, 0, 3, 0, 0⟩, 6),
    (⟨0, 2, 0, 1, 0, 3, 0, 0⟩, 6), (⟨0, 0, 2, 1, 0, 3, 0, 0⟩, 6), (⟨1, 0, 0, 2, 0, 3, 0, 0⟩, 6),
    (⟨0, 1, 0, 2, 0, 3, 0, 0⟩, 6), (⟨0, 0, 1, 2, 0, 3, 0, 0⟩, 6), (⟨2, 0, 0, 0, 1, 3, 0, 0⟩, 6),
    (⟨0, 2, 0, 0, 1, 3, 0, 0⟩, 6), (⟨0, 0, 2, 0, 1, 3, 0, 0⟩, 6), (⟨0, 0, 0, 2, 1, 3, 0, 0⟩, 6),
    (⟨1, 0, 0, 0, 2, 3, 0, 0⟩, 6), (⟨0, 1, 0, 0, 2, 3, 0, 0⟩, 6), (⟨0, 0, 1, 0, 2, 3, 0, 0⟩, 6),
    (⟨0, 0, 0, 1, 2, 3, 0, 0⟩, 6)]

private def groups_07_4 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 3, 1, 0, 0, 0], [3, 1, 3, 0, 0, 0], [1, 3, 3, 0, 0, 0], [3, 3, 0, 1, 0, 0],
      [3, 0, 3, 1, 0, 0], [0, 3, 3, 1, 0, 0], [3, 1, 0, 3, 0, 0], [1, 3, 0, 3, 0, 0],
      [3, 0, 1, 3, 0, 0], [0, 3, 1, 3, 0, 0], [1, 0, 3, 3, 0, 0], [0, 1, 3, 3, 0, 0],
      [3, 3, 0, 0, 1, 0], [3, 0, 3, 0, 1, 0], [0, 3, 3, 0, 1, 0], [3, 0, 0, 3, 1, 0],
      [0, 3, 0, 3, 1, 0], [0, 0, 3, 3, 1, 0], [3, 1, 0, 0, 3, 0], [1, 3, 0, 0, 3, 0],
      [3, 0, 1, 0, 3, 0], [0, 3, 1, 0, 3, 0], [1, 0, 3, 0, 3, 0], [0, 1, 3, 0, 3, 0],
      [3, 0, 0, 1, 3, 0], [0, 3, 0, 1, 3, 0], [0, 0, 3, 1, 3, 0], [1, 0, 0, 3, 3, 0],
      [0, 1, 0, 3, 3, 0], [0, 0, 1, 3, 3, 0], [3, 3, 0, 0, 0, 1], [3, 0, 3, 0, 0, 1],
      [0, 3, 3, 0, 0, 1], [3, 0, 0, 3, 0, 1], [0, 3, 0, 3, 0, 1], [0, 0, 3, 3, 0, 1],
      [3, 0, 0, 0, 3, 1], [0, 3, 0, 0, 3, 1], [0, 0, 3, 0, 3, 1], [0, 0, 0, 3, 3, 1],
      [3, 1, 0, 0, 0, 3], [1, 3, 0, 0, 0, 3], [3, 0, 1, 0, 0, 3], [0, 3, 1, 0, 0, 3],
      [1, 0, 3, 0, 0, 3], [0, 1, 3, 0, 0, 3], [3, 0, 0, 1, 0, 3], [0, 3, 0, 1, 0, 3],
      [0, 0, 3, 1, 0, 3], [1, 0, 0, 3, 0, 3], [0, 1, 0, 3, 0, 3], [0, 0, 1, 3, 0, 3],
      [3, 0, 0, 0, 1, 3], [0, 3, 0, 0, 1, 3], [0, 0, 3, 0, 1, 3], [0, 0, 0, 3, 1, 3],
      [1, 0, 0, 0, 3, 3], [0, 1, 0, 0, 3, 3], [0, 0, 1, 0, 3, 3], [0, 0, 0, 1, 3, 3]])
]

private def tsL8_07_4 : List (L8 × Int) :=
  [(⟨3, 3, 1, 0, 0, 0, 0, 0⟩, 12), (⟨3, 1, 3, 0, 0, 0, 0, 0⟩, 12),
    (⟨1, 3, 3, 0, 0, 0, 0, 0⟩, 12), (⟨3, 3, 0, 1, 0, 0, 0, 0⟩, 12),
    (⟨3, 0, 3, 1, 0, 0, 0, 0⟩, 12), (⟨0, 3, 3, 1, 0, 0, 0, 0⟩, 12),
    (⟨3, 1, 0, 3, 0, 0, 0, 0⟩, 12), (⟨1, 3, 0, 3, 0, 0, 0, 0⟩, 12),
    (⟨3, 0, 1, 3, 0, 0, 0, 0⟩, 12), (⟨0, 3, 1, 3, 0, 0, 0, 0⟩, 12),
    (⟨1, 0, 3, 3, 0, 0, 0, 0⟩, 12), (⟨0, 1, 3, 3, 0, 0, 0, 0⟩, 12),
    (⟨3, 3, 0, 0, 1, 0, 0, 0⟩, 12), (⟨3, 0, 3, 0, 1, 0, 0, 0⟩, 12),
    (⟨0, 3, 3, 0, 1, 0, 0, 0⟩, 12), (⟨3, 0, 0, 3, 1, 0, 0, 0⟩, 12),
    (⟨0, 3, 0, 3, 1, 0, 0, 0⟩, 12), (⟨0, 0, 3, 3, 1, 0, 0, 0⟩, 12),
    (⟨3, 1, 0, 0, 3, 0, 0, 0⟩, 12), (⟨1, 3, 0, 0, 3, 0, 0, 0⟩, 12),
    (⟨3, 0, 1, 0, 3, 0, 0, 0⟩, 12), (⟨0, 3, 1, 0, 3, 0, 0, 0⟩, 12),
    (⟨1, 0, 3, 0, 3, 0, 0, 0⟩, 12), (⟨0, 1, 3, 0, 3, 0, 0, 0⟩, 12),
    (⟨3, 0, 0, 1, 3, 0, 0, 0⟩, 12), (⟨0, 3, 0, 1, 3, 0, 0, 0⟩, 12),
    (⟨0, 0, 3, 1, 3, 0, 0, 0⟩, 12), (⟨1, 0, 0, 3, 3, 0, 0, 0⟩, 12),
    (⟨0, 1, 0, 3, 3, 0, 0, 0⟩, 12), (⟨0, 0, 1, 3, 3, 0, 0, 0⟩, 12),
    (⟨3, 3, 0, 0, 0, 1, 0, 0⟩, 12), (⟨3, 0, 3, 0, 0, 1, 0, 0⟩, 12),
    (⟨0, 3, 3, 0, 0, 1, 0, 0⟩, 12), (⟨3, 0, 0, 3, 0, 1, 0, 0⟩, 12),
    (⟨0, 3, 0, 3, 0, 1, 0, 0⟩, 12), (⟨0, 0, 3, 3, 0, 1, 0, 0⟩, 12),
    (⟨3, 0, 0, 0, 3, 1, 0, 0⟩, 12), (⟨0, 3, 0, 0, 3, 1, 0, 0⟩, 12),
    (⟨0, 0, 3, 0, 3, 1, 0, 0⟩, 12), (⟨0, 0, 0, 3, 3, 1, 0, 0⟩, 12),
    (⟨3, 1, 0, 0, 0, 3, 0, 0⟩, 12), (⟨1, 3, 0, 0, 0, 3, 0, 0⟩, 12),
    (⟨3, 0, 1, 0, 0, 3, 0, 0⟩, 12), (⟨0, 3, 1, 0, 0, 3, 0, 0⟩, 12),
    (⟨1, 0, 3, 0, 0, 3, 0, 0⟩, 12), (⟨0, 1, 3, 0, 0, 3, 0, 0⟩, 12),
    (⟨3, 0, 0, 1, 0, 3, 0, 0⟩, 12), (⟨0, 3, 0, 1, 0, 3, 0, 0⟩, 12),
    (⟨0, 0, 3, 1, 0, 3, 0, 0⟩, 12), (⟨1, 0, 0, 3, 0, 3, 0, 0⟩, 12),
    (⟨0, 1, 0, 3, 0, 3, 0, 0⟩, 12), (⟨0, 0, 1, 3, 0, 3, 0, 0⟩, 12),
    (⟨3, 0, 0, 0, 1, 3, 0, 0⟩, 12), (⟨0, 3, 0, 0, 1, 3, 0, 0⟩, 12),
    (⟨0, 0, 3, 0, 1, 3, 0, 0⟩, 12), (⟨0, 0, 0, 3, 1, 3, 0, 0⟩, 12),
    (⟨1, 0, 0, 0, 3, 3, 0, 0⟩, 12), (⟨0, 1, 0, 0, 3, 3, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 3, 3, 0, 0⟩, 12), (⟨0, 0, 0, 1, 3, 3, 0, 0⟩, 12)]

private def groups_07_5 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 2, 1, 1, 0, 0], [2, 1, 2, 1, 0, 0], [1, 2, 2, 1, 0, 0], [2, 1, 1, 2, 0, 0],
      [1, 2, 1, 2, 0, 0], [1, 1, 2, 2, 0, 0], [2, 2, 1, 0, 1, 0], [2, 1, 2, 0, 1, 0],
      [1, 2, 2, 0, 1, 0], [2, 2, 0, 1, 1, 0], [2, 0, 2, 1, 1, 0], [0, 2, 2, 1, 1, 0],
      [2, 1, 0, 2, 1, 0], [1, 2, 0, 2, 1, 0], [2, 0, 1, 2, 1, 0], [0, 2, 1, 2, 1, 0],
      [1, 0, 2, 2, 1, 0], [0, 1, 2, 2, 1, 0], [2, 1, 1, 0, 2, 0], [1, 2, 1, 0, 2, 0],
      [1, 1, 2, 0, 2, 0], [2, 1, 0, 1, 2, 0], [1, 2, 0, 1, 2, 0], [2, 0, 1, 1, 2, 0],
      [0, 2, 1, 1, 2, 0], [1, 0, 2, 1, 2, 0], [0, 1, 2, 1, 2, 0], [1, 1, 0, 2, 2, 0],
      [1, 0, 1, 2, 2, 0], [0, 1, 1, 2, 2, 0], [2, 2, 1, 0, 0, 1], [2, 1, 2, 0, 0, 1],
      [1, 2, 2, 0, 0, 1], [2, 2, 0, 1, 0, 1], [2, 0, 2, 1, 0, 1], [0, 2, 2, 1, 0, 1],
      [2, 1, 0, 2, 0, 1], [1, 2, 0, 2, 0, 1], [2, 0, 1, 2, 0, 1], [0, 2, 1, 2, 0, 1],
      [1, 0, 2, 2, 0, 1], [0, 1, 2, 2, 0, 1], [2, 2, 0, 0, 1, 1], [2, 0, 2, 0, 1, 1],
      [0, 2, 2, 0, 1, 1], [2, 0, 0, 2, 1, 1], [0, 2, 0, 2, 1, 1], [0, 0, 2, 2, 1, 1],
      [2, 1, 0, 0, 2, 1], [1, 2, 0, 0, 2, 1], [2, 0, 1, 0, 2, 1], [0, 2, 1, 0, 2, 1],
      [1, 0, 2, 0, 2, 1], [0, 1, 2, 0, 2, 1], [2, 0, 0, 1, 2, 1], [0, 2, 0, 1, 2, 1],
      [0, 0, 2, 1, 2, 1], [1, 0, 0, 2, 2, 1], [0, 1, 0, 2, 2, 1], [0, 0, 1, 2, 2, 1]]
    ++ [[2, 1, 1, 0, 0, 2], [1, 2, 1, 0, 0, 2], [1, 1, 2, 0, 0, 2], [2, 1, 0, 1, 0, 2],
      [1, 2, 0, 1, 0, 2], [2, 0, 1, 1, 0, 2], [0, 2, 1, 1, 0, 2], [1, 0, 2, 1, 0, 2],
      [0, 1, 2, 1, 0, 2], [1, 1, 0, 2, 0, 2], [1, 0, 1, 2, 0, 2], [0, 1, 1, 2, 0, 2],
      [2, 1, 0, 0, 1, 2], [1, 2, 0, 0, 1, 2], [2, 0, 1, 0, 1, 2], [0, 2, 1, 0, 1, 2],
      [1, 0, 2, 0, 1, 2], [0, 1, 2, 0, 1, 2], [2, 0, 0, 1, 1, 2], [0, 2, 0, 1, 1, 2],
      [0, 0, 2, 1, 1, 2], [1, 0, 0, 2, 1, 2], [0, 1, 0, 2, 1, 2], [0, 0, 1, 2, 1, 2],
      [1, 1, 0, 0, 2, 2], [1, 0, 1, 0, 2, 2], [0, 1, 1, 0, 2, 2], [1, 0, 0, 1, 2, 2],
      [0, 1, 0, 1, 2, 2], [0, 0, 1, 1, 2, 2]])
]

private def tsL8_07_5 : List (L8 × Int) :=
  [(⟨2, 2, 1, 1, 0, 0, 0, 0⟩, 8), (⟨2, 1, 2, 1, 0, 0, 0, 0⟩, 8), (⟨1, 2, 2, 1, 0, 0, 0, 0⟩, 8),
    (⟨2, 1, 1, 2, 0, 0, 0, 0⟩, 8), (⟨1, 2, 1, 2, 0, 0, 0, 0⟩, 8), (⟨1, 1, 2, 2, 0, 0, 0, 0⟩, 8),
    (⟨2, 2, 1, 0, 1, 0, 0, 0⟩, 8), (⟨2, 1, 2, 0, 1, 0, 0, 0⟩, 8), (⟨1, 2, 2, 0, 1, 0, 0, 0⟩, 8),
    (⟨2, 2, 0, 1, 1, 0, 0, 0⟩, 8), (⟨2, 0, 2, 1, 1, 0, 0, 0⟩, 8), (⟨0, 2, 2, 1, 1, 0, 0, 0⟩, 8),
    (⟨2, 1, 0, 2, 1, 0, 0, 0⟩, 8), (⟨1, 2, 0, 2, 1, 0, 0, 0⟩, 8), (⟨2, 0, 1, 2, 1, 0, 0, 0⟩, 8),
    (⟨0, 2, 1, 2, 1, 0, 0, 0⟩, 8), (⟨1, 0, 2, 2, 1, 0, 0, 0⟩, 8), (⟨0, 1, 2, 2, 1, 0, 0, 0⟩, 8),
    (⟨2, 1, 1, 0, 2, 0, 0, 0⟩, 8), (⟨1, 2, 1, 0, 2, 0, 0, 0⟩, 8), (⟨1, 1, 2, 0, 2, 0, 0, 0⟩, 8),
    (⟨2, 1, 0, 1, 2, 0, 0, 0⟩, 8), (⟨1, 2, 0, 1, 2, 0, 0, 0⟩, 8), (⟨2, 0, 1, 1, 2, 0, 0, 0⟩, 8),
    (⟨0, 2, 1, 1, 2, 0, 0, 0⟩, 8), (⟨1, 0, 2, 1, 2, 0, 0, 0⟩, 8), (⟨0, 1, 2, 1, 2, 0, 0, 0⟩, 8),
    (⟨1, 1, 0, 2, 2, 0, 0, 0⟩, 8), (⟨1, 0, 1, 2, 2, 0, 0, 0⟩, 8), (⟨0, 1, 1, 2, 2, 0, 0, 0⟩, 8),
    (⟨2, 2, 1, 0, 0, 1, 0, 0⟩, 8), (⟨2, 1, 2, 0, 0, 1, 0, 0⟩, 8), (⟨1, 2, 2, 0, 0, 1, 0, 0⟩, 8),
    (⟨2, 2, 0, 1, 0, 1, 0, 0⟩, 8), (⟨2, 0, 2, 1, 0, 1, 0, 0⟩, 8), (⟨0, 2, 2, 1, 0, 1, 0, 0⟩, 8),
    (⟨2, 1, 0, 2, 0, 1, 0, 0⟩, 8), (⟨1, 2, 0, 2, 0, 1, 0, 0⟩, 8), (⟨2, 0, 1, 2, 0, 1, 0, 0⟩, 8),
    (⟨0, 2, 1, 2, 0, 1, 0, 0⟩, 8), (⟨1, 0, 2, 2, 0, 1, 0, 0⟩, 8), (⟨0, 1, 2, 2, 0, 1, 0, 0⟩, 8),
    (⟨2, 2, 0, 0, 1, 1, 0, 0⟩, 8), (⟨2, 0, 2, 0, 1, 1, 0, 0⟩, 8), (⟨0, 2, 2, 0, 1, 1, 0, 0⟩, 8),
    (⟨2, 0, 0, 2, 1, 1, 0, 0⟩, 8), (⟨0, 2, 0, 2, 1, 1, 0, 0⟩, 8), (⟨0, 0, 2, 2, 1, 1, 0, 0⟩, 8),
    (⟨2, 1, 0, 0, 2, 1, 0, 0⟩, 8), (⟨1, 2, 0, 0, 2, 1, 0, 0⟩, 8), (⟨2, 0, 1, 0, 2, 1, 0, 0⟩, 8),
    (⟨0, 2, 1, 0, 2, 1, 0, 0⟩, 8), (⟨1, 0, 2, 0, 2, 1, 0, 0⟩, 8), (⟨0, 1, 2, 0, 2, 1, 0, 0⟩, 8),
    (⟨2, 0, 0, 1, 2, 1, 0, 0⟩, 8), (⟨0, 2, 0, 1, 2, 1, 0, 0⟩, 8), (⟨0, 0, 2, 1, 2, 1, 0, 0⟩, 8),
    (⟨1, 0, 0, 2, 2, 1, 0, 0⟩, 8), (⟨0, 1, 0, 2, 2, 1, 0, 0⟩, 8), (⟨0, 0, 1, 2, 2, 1, 0, 0⟩, 8)]
  ++ [(⟨2, 1, 1, 0, 0, 2, 0, 0⟩, 8), (⟨1, 2, 1, 0, 0, 2, 0, 0⟩, 8),
    (⟨1, 1, 2, 0, 0, 2, 0, 0⟩, 8), (⟨2, 1, 0, 1, 0, 2, 0, 0⟩, 8), (⟨1, 2, 0, 1, 0, 2, 0, 0⟩, 8),
    (⟨2, 0, 1, 1, 0, 2, 0, 0⟩, 8), (⟨0, 2, 1, 1, 0, 2, 0, 0⟩, 8), (⟨1, 0, 2, 1, 0, 2, 0, 0⟩, 8),
    (⟨0, 1, 2, 1, 0, 2, 0, 0⟩, 8), (⟨1, 1, 0, 2, 0, 2, 0, 0⟩, 8), (⟨1, 0, 1, 2, 0, 2, 0, 0⟩, 8),
    (⟨0, 1, 1, 2, 0, 2, 0, 0⟩, 8), (⟨2, 1, 0, 0, 1, 2, 0, 0⟩, 8), (⟨1, 2, 0, 0, 1, 2, 0, 0⟩, 8),
    (⟨2, 0, 1, 0, 1, 2, 0, 0⟩, 8), (⟨0, 2, 1, 0, 1, 2, 0, 0⟩, 8), (⟨1, 0, 2, 0, 1, 2, 0, 0⟩, 8),
    (⟨0, 1, 2, 0, 1, 2, 0, 0⟩, 8), (⟨2, 0, 0, 1, 1, 2, 0, 0⟩, 8), (⟨0, 2, 0, 1, 1, 2, 0, 0⟩, 8),
    (⟨0, 0, 2, 1, 1, 2, 0, 0⟩, 8), (⟨1, 0, 0, 2, 1, 2, 0, 0⟩, 8), (⟨0, 1, 0, 2, 1, 2, 0, 0⟩, 8),
    (⟨0, 0, 1, 2, 1, 2, 0, 0⟩, 8), (⟨1, 1, 0, 0, 2, 2, 0, 0⟩, 8), (⟨1, 0, 1, 0, 2, 2, 0, 0⟩, 8),
    (⟨0, 1, 1, 0, 2, 2, 0, 0⟩, 8), (⟨1, 0, 0, 1, 2, 2, 0, 0⟩, 8), (⟨0, 1, 0, 1, 2, 2, 0, 0⟩, 8),
    (⟨0, 0, 1, 1, 2, 2, 0, 0⟩, 8)]

private def groups_07_6 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 1, 0, 0], [2, 3, 1, 1, 0, 0], [3, 1, 2, 1, 0, 0], [1, 3, 2, 1, 0, 0],
      [2, 1, 3, 1, 0, 0], [1, 2, 3, 1, 0, 0], [3, 1, 1, 2, 0, 0], [1, 3, 1, 2, 0, 0],
      [1, 1, 3, 2, 0, 0], [2, 1, 1, 3, 0, 0], [1, 2, 1, 3, 0, 0], [1, 1, 2, 3, 0, 0],
      [3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0],
      [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 0, 2, 1, 1, 0], [0, 3, 2, 1, 1, 0], [2, 0, 3, 1, 1, 0], [0, 2, 3, 1, 1, 0],
      [3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0],
      [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [3, 1, 1, 0, 2, 0], [1, 3, 1, 0, 2, 0], [1, 1, 3, 0, 2, 0], [3, 1, 0, 1, 2, 0],
      [1, 3, 0, 1, 2, 0], [3, 0, 1, 1, 2, 0], [0, 3, 1, 1, 2, 0], [1, 0, 3, 1, 2, 0],
      [0, 1, 3, 1, 2, 0], [1, 1, 0, 3, 2, 0], [1, 0, 1, 3, 2, 0], [0, 1, 1, 3, 2, 0],
      [2, 1, 1, 0, 3, 0], [1, 2, 1, 0, 3, 0], [1, 1, 2, 0, 3, 0], [2, 1, 0, 1, 3, 0],
      [1, 2, 0, 1, 3, 0], [2, 0, 1, 1, 3, 0], [0, 2, 1, 1, 3, 0], [1, 0, 2, 1, 3, 0],
      [0, 1, 2, 1, 3, 0], [1, 1, 0, 2, 3, 0], [1, 0, 1, 2, 3, 0], [0, 1, 1, 2, 3, 0]]
    ++ [[3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1],
      [3, 0, 2, 1, 0, 1], [0, 3, 2, 1, 0, 1], [2, 0, 3, 1, 0, 1], [0, 2, 3, 1, 0, 1],
      [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1],
      [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1],
      [3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1], [3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1],
      [2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1],
      [0, 0, 3, 2, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1], [0, 0, 2, 3, 1, 1],
      [3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1], [3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1],
      [1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1], [3, 0, 0, 1, 2, 1], [0, 3, 0, 1, 2, 1],
      [0, 0, 3, 1, 2, 1], [1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1],
      [2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1],
      [1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [0, 0, 2, 1, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1]]
    ++ [[3, 1, 1, 0, 0, 2], [1, 3, 1, 0, 0, 2], [1, 1, 3, 0, 0, 2], [3, 1, 0, 1, 0, 2],
      [1, 3, 0, 1, 0, 2], [3, 0, 1, 1, 0, 2], [0, 3, 1, 1, 0, 2], [1, 0, 3, 1, 0, 2],
      [0, 1, 3, 1, 0, 2], [1, 1, 0, 3, 0, 2], [1, 0, 1, 3, 0, 2], [0, 1, 1, 3, 0, 2],
      [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2], [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2],
      [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2], [3, 0, 0, 1, 1, 2], [0, 3, 0, 1, 1, 2],
      [0, 0, 3, 1, 1, 2], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2], [0, 0, 1, 3, 1, 2],
      [1, 1, 0, 0, 3, 2], [1, 0, 1, 0, 3, 2], [0, 1, 1, 0, 3, 2], [1, 0, 0, 1, 3, 2],
      [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2], [2, 1, 1, 0, 0, 3], [1, 2, 1, 0, 0, 3],
      [1, 1, 2, 0, 0, 3], [2, 1, 0, 1, 0, 3], [1, 2, 0, 1, 0, 3], [2, 0, 1, 1, 0, 3],
      [0, 2, 1, 1, 0, 3], [1, 0, 2, 1, 0, 3], [0, 1, 2, 1, 0, 3], [1, 1, 0, 2, 0, 3],
      [1, 0, 1, 2, 0, 3], [0, 1, 1, 2, 0, 3], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3],
      [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3], [0, 0, 2, 1, 1, 3], [1, 0, 0, 2, 1, 3],
      [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3], [1, 1, 0, 0, 2, 3], [1, 0, 1, 0, 2, 3],
      [0, 1, 1, 0, 2, 3], [1, 0, 0, 1, 2, 3], [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]])
]

private def tsL8_07_6 : List (L8 × Int) :=
  [(⟨3, 2, 1, 1, 0, 0, 0, 0⟩, 4), (⟨2, 3, 1, 1, 0, 0, 0, 0⟩, 4), (⟨3, 1, 2, 1, 0, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 1, 3, 1, 0, 0, 0, 0⟩, 4), (⟨1, 2, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 3, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 2, 0, 0, 0, 0⟩, 4),
    (⟨2, 1, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 2, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 1, 2, 3, 0, 0, 0, 0⟩, 4),
    (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 4), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 4), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 4), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 4), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, 4), (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, 4), (⟨3, 0, 2, 1, 1, 0, 0, 0⟩, 4),
    (⟨0, 3, 2, 1, 1, 0, 0, 0⟩, 4), (⟨2, 0, 3, 1, 1, 0, 0, 0⟩, 4), (⟨0, 2, 3, 1, 1, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 4), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 4), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 4), (⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 4), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 4), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 4), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 4), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 4), (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 3, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 2, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 1, 2, 0, 0, 0⟩, 4), (⟨1, 3, 0, 1, 2, 0, 0, 0⟩, 4), (⟨3, 0, 1, 1, 2, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 1, 2, 0, 0, 0⟩, 4), (⟨1, 0, 3, 1, 2, 0, 0, 0⟩, 4), (⟨0, 1, 3, 1, 2, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 3, 2, 0, 0, 0⟩, 4), (⟨1, 0, 1, 3, 2, 0, 0, 0⟩, 4), (⟨0, 1, 1, 3, 2, 0, 0, 0⟩, 4),
    (⟨2, 1, 1, 0, 3, 0, 0, 0⟩, 4), (⟨1, 2, 1, 0, 3, 0, 0, 0⟩, 4), (⟨1, 1, 2, 0, 3, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 1, 3, 0, 0, 0⟩, 4), (⟨1, 2, 0, 1, 3, 0, 0, 0⟩, 4), (⟨2, 0, 1, 1, 3, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 1, 3, 0, 0, 0⟩, 4), (⟨1, 0, 2, 1, 3, 0, 0, 0⟩, 4), (⟨0, 1, 2, 1, 3, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 3, 0, 0, 0⟩, 4), (⟨1, 0, 1, 2, 3, 0, 0, 0⟩, 4), (⟨0, 1, 1, 2, 3, 0, 0, 0⟩, 4)]
  ++ [(⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 4), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 4),
    (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 4), (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 4), (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 4),
    (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, 4), (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 1, 0, 1, 0, 0⟩, 4), (⟨0, 3, 2, 1, 0, 1, 0, 0⟩, 4), (⟨2, 0, 3, 1, 0, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 1, 0, 1, 0, 0⟩, 4), (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 4), (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 4), (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 4), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 4),
    (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 4), (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 4), (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 4),
    (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 4), (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 4), (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 4),
    (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, 4), (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, 4), (⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 4), (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4), (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4), (⟨3, 1, 0, 0, 2, 1, 0, 0⟩, 4), (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, 4), (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, 4), (⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 4), (⟨3, 0, 0, 1, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 2, 1, 0, 0⟩, 4), (⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 4), (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 4), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 4), (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 4), (⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 4), (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 4), (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 4)]
  ++ [(⟨3, 1, 1, 0, 0, 2, 0, 0⟩, 4), (⟨1, 3, 1, 0, 0, 2, 0, 0⟩, 4),
    (⟨1, 1, 3, 0, 0, 2, 0, 0⟩, 4), (⟨3, 1, 0, 1, 0, 2, 0, 0⟩, 4), (⟨1, 3, 0, 1, 0, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 1, 0, 2, 0, 0⟩, 4), (⟨0, 3, 1, 1, 0, 2, 0, 0⟩, 4), (⟨1, 0, 3, 1, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 1, 0, 2, 0, 0⟩, 4), (⟨1, 1, 0, 3, 0, 2, 0, 0⟩, 4), (⟨1, 0, 1, 3, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 1, 3, 0, 2, 0, 0⟩, 4), (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, 4), (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, 4), (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, 4), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 4), (⟨3, 0, 0, 1, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 1, 2, 0, 0⟩, 4), (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 4), (⟨1, 1, 0, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 3, 2, 0, 0⟩, 4),
    (⟨0, 1, 1, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 4), (⟨2, 1, 1, 0, 0, 3, 0, 0⟩, 4), (⟨1, 2, 1, 0, 0, 3, 0, 0⟩, 4),
    (⟨1, 1, 2, 0, 0, 3, 0, 0⟩, 4), (⟨2, 1, 0, 1, 0, 3, 0, 0⟩, 4), (⟨1, 2, 0, 1, 0, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 1, 0, 3, 0, 0⟩, 4), (⟨0, 2, 1, 1, 0, 3, 0, 0⟩, 4), (⟨1, 0, 2, 1, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 1, 0, 3, 0, 0⟩, 4), (⟨1, 1, 0, 2, 0, 3, 0, 0⟩, 4), (⟨1, 0, 1, 2, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 1, 2, 0, 3, 0, 0⟩, 4), (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 4), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 4), (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 4), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 4), (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 4), (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 4), (⟨1, 1, 0, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 3, 0, 0⟩, 4),
    (⟨0, 1, 1, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 4)]

private def groups_07_7 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 3, 2, 1, 0, 0], [3, 2, 3, 1, 0, 0], [2, 3, 3, 1, 0, 0], [3, 3, 1, 2, 0, 0],
      [3, 1, 3, 2, 0, 0], [1, 3, 3, 2, 0, 0], [3, 2, 1, 3, 0, 0], [2, 3, 1, 3, 0, 0],
      [3, 1, 2, 3, 0, 0], [1, 3, 2, 3, 0, 0], [2, 1, 3, 3, 0, 0], [1, 2, 3, 3, 0, 0],
      [3, 3, 2, 0, 1, 0], [3, 2, 3, 0, 1, 0], [2, 3, 3, 0, 1, 0], [3, 3, 0, 2, 1, 0],
      [3, 0, 3, 2, 1, 0], [0, 3, 3, 2, 1, 0], [3, 2, 0, 3, 1, 0], [2, 3, 0, 3, 1, 0],
      [3, 0, 2, 3, 1, 0], [0, 3, 2, 3, 1, 0], [2, 0, 3, 3, 1, 0], [0, 2, 3, 3, 1, 0],
      [3, 3, 1, 0, 2, 0], [3, 1, 3, 0, 2, 0], [1, 3, 3, 0, 2, 0], [3, 3, 0, 1, 2, 0],
      [3, 0, 3, 1, 2, 0], [0, 3, 3, 1, 2, 0], [3, 1, 0, 3, 2, 0], [1, 3, 0, 3, 2, 0],
      [3, 0, 1, 3, 2, 0], [0, 3, 1, 3, 2, 0], [1, 0, 3, 3, 2, 0], [0, 1, 3, 3, 2, 0],
      [3, 2, 1, 0, 3, 0], [2, 3, 1, 0, 3, 0], [3, 1, 2, 0, 3, 0], [1, 3, 2, 0, 3, 0],
      [2, 1, 3, 0, 3, 0], [1, 2, 3, 0, 3, 0], [3, 2, 0, 1, 3, 0], [2, 3, 0, 1, 3, 0],
      [3, 0, 2, 1, 3, 0], [0, 3, 2, 1, 3, 0], [2, 0, 3, 1, 3, 0], [0, 2, 3, 1, 3, 0],
      [3, 1, 0, 2, 3, 0], [1, 3, 0, 2, 3, 0], [3, 0, 1, 2, 3, 0], [0, 3, 1, 2, 3, 0],
      [1, 0, 3, 2, 3, 0], [0, 1, 3, 2, 3, 0], [2, 1, 0, 3, 3, 0], [1, 2, 0, 3, 3, 0],
      [2, 0, 1, 3, 3, 0], [0, 2, 1, 3, 3, 0], [1, 0, 2, 3, 3, 0], [0, 1, 2, 3, 3, 0]]
    ++ [[3, 3, 2, 0, 0, 1], [3, 2, 3, 0, 0, 1], [2, 3, 3, 0, 0, 1], [3, 3, 0, 2, 0, 1],
      [3, 0, 3, 2, 0, 1], [0, 3, 3, 2, 0, 1], [3, 2, 0, 3, 0, 1], [2, 3, 0, 3, 0, 1],
      [3, 0, 2, 3, 0, 1], [0, 3, 2, 3, 0, 1], [2, 0, 3, 3, 0, 1], [0, 2, 3, 3, 0, 1],
      [3, 3, 0, 0, 2, 1], [3, 0, 3, 0, 2, 1], [0, 3, 3, 0, 2, 1], [3, 0, 0, 3, 2, 1],
      [0, 3, 0, 3, 2, 1], [0, 0, 3, 3, 2, 1], [3, 2, 0, 0, 3, 1], [2, 3, 0, 0, 3, 1],
      [3, 0, 2, 0, 3, 1], [0, 3, 2, 0, 3, 1], [2, 0, 3, 0, 3, 1], [0, 2, 3, 0, 3, 1],
      [3, 0, 0, 2, 3, 1], [0, 3, 0, 2, 3, 1], [0, 0, 3, 2, 3, 1], [2, 0, 0, 3, 3, 1],
      [0, 2, 0, 3, 3, 1], [0, 0, 2, 3, 3, 1], [3, 3, 1, 0, 0, 2], [3, 1, 3, 0, 0, 2],
      [1, 3, 3, 0, 0, 2], [3, 3, 0, 1, 0, 2], [3, 0, 3, 1, 0, 2], [0, 3, 3, 1, 0, 2],
      [3, 1, 0, 3, 0, 2], [1, 3, 0, 3, 0, 2], [3, 0, 1, 3, 0, 2], [0, 3, 1, 3, 0, 2],
      [1, 0, 3, 3, 0, 2], [0, 1, 3, 3, 0, 2], [3, 3, 0, 0, 1, 2], [3, 0, 3, 0, 1, 2],
      [0, 3, 3, 0, 1, 2], [3, 0, 0, 3, 1, 2], [0, 3, 0, 3, 1, 2], [0, 0, 3, 3, 1, 2],
      [3, 1, 0, 0, 3, 2], [1, 3, 0, 0, 3, 2], [3, 0, 1, 0, 3, 2], [0, 3, 1, 0, 3, 2],
      [1, 0, 3, 0, 3, 2], [0, 1, 3, 0, 3, 2], [3, 0, 0, 1, 3, 2], [0, 3, 0, 1, 3, 2],
      [0, 0, 3, 1, 3, 2], [1, 0, 0, 3, 3, 2], [0, 1, 0, 3, 3, 2], [0, 0, 1, 3, 3, 2]]
    ++ [[3, 2, 1, 0, 0, 3], [2, 3, 1, 0, 0, 3], [3, 1, 2, 0, 0, 3], [1, 3, 2, 0, 0, 3],
      [2, 1, 3, 0, 0, 3], [1, 2, 3, 0, 0, 3], [3, 2, 0, 1, 0, 3], [2, 3, 0, 1, 0, 3],
      [3, 0, 2, 1, 0, 3], [0, 3, 2, 1, 0, 3], [2, 0, 3, 1, 0, 3], [0, 2, 3, 1, 0, 3],
      [3, 1, 0, 2, 0, 3], [1, 3, 0, 2, 0, 3], [3, 0, 1, 2, 0, 3], [0, 3, 1, 2, 0, 3],
      [1, 0, 3, 2, 0, 3], [0, 1, 3, 2, 0, 3], [2, 1, 0, 3, 0, 3], [1, 2, 0, 3, 0, 3],
      [2, 0, 1, 3, 0, 3], [0, 2, 1, 3, 0, 3], [1, 0, 2, 3, 0, 3], [0, 1, 2, 3, 0, 3],
      [3, 2, 0, 0, 1, 3], [2, 3, 0, 0, 1, 3], [3, 0, 2, 0, 1, 3], [0, 3, 2, 0, 1, 3],
      [2, 0, 3, 0, 1, 3], [0, 2, 3, 0, 1, 3], [3, 0, 0, 2, 1, 3], [0, 3, 0, 2, 1, 3],
      [0, 0, 3, 2, 1, 3], [2, 0, 0, 3, 1, 3], [0, 2, 0, 3, 1, 3], [0, 0, 2, 3, 1, 3],
      [3, 1, 0, 0, 2, 3], [1, 3, 0, 0, 2, 3], [3, 0, 1, 0, 2, 3], [0, 3, 1, 0, 2, 3],
      [1, 0, 3, 0, 2, 3], [0, 1, 3, 0, 2, 3], [3, 0, 0, 1, 2, 3], [0, 3, 0, 1, 2, 3],
      [0, 0, 3, 1, 2, 3], [1, 0, 0, 3, 2, 3], [0, 1, 0, 3, 2, 3], [0, 0, 1, 3, 2, 3],
      [2, 1, 0, 0, 3, 3], [1, 2, 0, 0, 3, 3], [2, 0, 1, 0, 3, 3], [0, 2, 1, 0, 3, 3],
      [1, 0, 2, 0, 3, 3], [0, 1, 2, 0, 3, 3], [2, 0, 0, 1, 3, 3], [0, 2, 0, 1, 3, 3],
      [0, 0, 2, 1, 3, 3], [1, 0, 0, 2, 3, 3], [0, 1, 0, 2, 3, 3], [0, 0, 1, 2, 3, 3]])
]

private def tsL8_07_7 : List (L8 × Int) :=
  [(⟨3, 3, 2, 1, 0, 0, 0, 0⟩, 4), (⟨3, 2, 3, 1, 0, 0, 0, 0⟩, 4), (⟨2, 3, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 3, 1, 2, 0, 0, 0, 0⟩, 4), (⟨3, 1, 3, 2, 0, 0, 0, 0⟩, 4), (⟨1, 3, 3, 2, 0, 0, 0, 0⟩, 4),
    (⟨3, 2, 1, 3, 0, 0, 0, 0⟩, 4), (⟨2, 3, 1, 3, 0, 0, 0, 0⟩, 4), (⟨3, 1, 2, 3, 0, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 3, 0, 0, 0, 0⟩, 4), (⟨2, 1, 3, 3, 0, 0, 0, 0⟩, 4), (⟨1, 2, 3, 3, 0, 0, 0, 0⟩, 4),
    (⟨3, 3, 2, 0, 1, 0, 0, 0⟩, 4), (⟨3, 2, 3, 0, 1, 0, 0, 0⟩, 4), (⟨2, 3, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 2, 1, 0, 0, 0⟩, 4), (⟨3, 0, 3, 2, 1, 0, 0, 0⟩, 4), (⟨0, 3, 3, 2, 1, 0, 0, 0⟩, 4),
    (⟨3, 2, 0, 3, 1, 0, 0, 0⟩, 4), (⟨2, 3, 0, 3, 1, 0, 0, 0⟩, 4), (⟨3, 0, 2, 3, 1, 0, 0, 0⟩, 4),
    (⟨0, 3, 2, 3, 1, 0, 0, 0⟩, 4), (⟨2, 0, 3, 3, 1, 0, 0, 0⟩, 4), (⟨0, 2, 3, 3, 1, 0, 0, 0⟩, 4),
    (⟨3, 3, 1, 0, 2, 0, 0, 0⟩, 4), (⟨3, 1, 3, 0, 2, 0, 0, 0⟩, 4), (⟨1, 3, 3, 0, 2, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 1, 2, 0, 0, 0⟩, 4), (⟨3, 0, 3, 1, 2, 0, 0, 0⟩, 4), (⟨0, 3, 3, 1, 2, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 3, 2, 0, 0, 0⟩, 4), (⟨1, 3, 0, 3, 2, 0, 0, 0⟩, 4), (⟨3, 0, 1, 3, 2, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 3, 2, 0, 0, 0⟩, 4), (⟨1, 0, 3, 3, 2, 0, 0, 0⟩, 4), (⟨0, 1, 3, 3, 2, 0, 0, 0⟩, 4),
    (⟨3, 2, 1, 0, 3, 0, 0, 0⟩, 4), (⟨2, 3, 1, 0, 3, 0, 0, 0⟩, 4), (⟨3, 1, 2, 0, 3, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 0, 3, 0, 0, 0⟩, 4), (⟨2, 1, 3, 0, 3, 0, 0, 0⟩, 4), (⟨1, 2, 3, 0, 3, 0, 0, 0⟩, 4),
    (⟨3, 2, 0, 1, 3, 0, 0, 0⟩, 4), (⟨2, 3, 0, 1, 3, 0, 0, 0⟩, 4), (⟨3, 0, 2, 1, 3, 0, 0, 0⟩, 4),
    (⟨0, 3, 2, 1, 3, 0, 0, 0⟩, 4), (⟨2, 0, 3, 1, 3, 0, 0, 0⟩, 4), (⟨0, 2, 3, 1, 3, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 2, 3, 0, 0, 0⟩, 4), (⟨1, 3, 0, 2, 3, 0, 0, 0⟩, 4), (⟨3, 0, 1, 2, 3, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 2, 3, 0, 0, 0⟩, 4), (⟨1, 0, 3, 2, 3, 0, 0, 0⟩, 4), (⟨0, 1, 3, 2, 3, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 3, 3, 0, 0, 0⟩, 4), (⟨1, 2, 0, 3, 3, 0, 0, 0⟩, 4), (⟨2, 0, 1, 3, 3, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 3, 3, 0, 0, 0⟩, 4), (⟨1, 0, 2, 3, 3, 0, 0, 0⟩, 4), (⟨0, 1, 2, 3, 3, 0, 0, 0⟩, 4)]
  ++ [(⟨3, 3, 2, 0, 0, 1, 0, 0⟩, 4), (⟨3, 2, 3, 0, 0, 1, 0, 0⟩, 4),
    (⟨2, 3, 3, 0, 0, 1, 0, 0⟩, 4), (⟨3, 3, 0, 2, 0, 1, 0, 0⟩, 4), (⟨3, 0, 3, 2, 0, 1, 0, 0⟩, 4),
    (⟨0, 3, 3, 2, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 3, 0, 1, 0, 0⟩, 4), (⟨2, 3, 0, 3, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 3, 0, 1, 0, 0⟩, 4), (⟨0, 3, 2, 3, 0, 1, 0, 0⟩, 4), (⟨2, 0, 3, 3, 0, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 3, 0, 1, 0, 0⟩, 4), (⟨3, 3, 0, 0, 2, 1, 0, 0⟩, 4), (⟨3, 0, 3, 0, 2, 1, 0, 0⟩, 4),
    (⟨0, 3, 3, 0, 2, 1, 0, 0⟩, 4), (⟨3, 0, 0, 3, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 3, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 3, 2, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 3, 1, 0, 0⟩, 4), (⟨2, 3, 0, 0, 3, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 0, 3, 1, 0, 0⟩, 4), (⟨0, 3, 2, 0, 3, 1, 0, 0⟩, 4), (⟨2, 0, 3, 0, 3, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 0, 3, 1, 0, 0⟩, 4), (⟨3, 0, 0, 2, 3, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 2, 3, 1, 0, 0⟩, 4), (⟨2, 0, 0, 3, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 3, 3, 1, 0, 0⟩, 4), (⟨3, 3, 1, 0, 0, 2, 0, 0⟩, 4), (⟨3, 1, 3, 0, 0, 2, 0, 0⟩, 4),
    (⟨1, 3, 3, 0, 0, 2, 0, 0⟩, 4), (⟨3, 3, 0, 1, 0, 2, 0, 0⟩, 4), (⟨3, 0, 3, 1, 0, 2, 0, 0⟩, 4),
    (⟨0, 3, 3, 1, 0, 2, 0, 0⟩, 4), (⟨3, 1, 0, 3, 0, 2, 0, 0⟩, 4), (⟨1, 3, 0, 3, 0, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 3, 0, 2, 0, 0⟩, 4), (⟨0, 3, 1, 3, 0, 2, 0, 0⟩, 4), (⟨1, 0, 3, 3, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 3, 0, 2, 0, 0⟩, 4), (⟨3, 3, 0, 0, 1, 2, 0, 0⟩, 4), (⟨3, 0, 3, 0, 1, 2, 0, 0⟩, 4),
    (⟨0, 3, 3, 0, 1, 2, 0, 0⟩, 4), (⟨3, 0, 0, 3, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 3, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 3, 3, 1, 2, 0, 0⟩, 4), (⟨3, 1, 0, 0, 3, 2, 0, 0⟩, 4), (⟨1, 3, 0, 0, 3, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 3, 2, 0, 0⟩, 4), (⟨0, 3, 1, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 3, 0, 3, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 3, 2, 0, 0⟩, 4), (⟨3, 0, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 3, 2, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 3, 2, 0, 0⟩, 4), (⟨1, 0, 0, 3, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 3, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 3, 2, 0, 0⟩, 4)]
  ++ [(⟨3, 2, 1, 0, 0, 3, 0, 0⟩, 4), (⟨2, 3, 1, 0, 0, 3, 0, 0⟩, 4),
    (⟨3, 1, 2, 0, 0, 3, 0, 0⟩, 4), (⟨1, 3, 2, 0, 0, 3, 0, 0⟩, 4), (⟨2, 1, 3, 0, 0, 3, 0, 0⟩, 4),
    (⟨1, 2, 3, 0, 0, 3, 0, 0⟩, 4), (⟨3, 2, 0, 1, 0, 3, 0, 0⟩, 4), (⟨2, 3, 0, 1, 0, 3, 0, 0⟩, 4),
    (⟨3, 0, 2, 1, 0, 3, 0, 0⟩, 4), (⟨0, 3, 2, 1, 0, 3, 0, 0⟩, 4), (⟨2, 0, 3, 1, 0, 3, 0, 0⟩, 4),
    (⟨0, 2, 3, 1, 0, 3, 0, 0⟩, 4), (⟨3, 1, 0, 2, 0, 3, 0, 0⟩, 4), (⟨1, 3, 0, 2, 0, 3, 0, 0⟩, 4),
    (⟨3, 0, 1, 2, 0, 3, 0, 0⟩, 4), (⟨0, 3, 1, 2, 0, 3, 0, 0⟩, 4), (⟨1, 0, 3, 2, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 3, 2, 0, 3, 0, 0⟩, 4), (⟨2, 1, 0, 3, 0, 3, 0, 0⟩, 4), (⟨1, 2, 0, 3, 0, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 3, 0, 3, 0, 0⟩, 4), (⟨0, 2, 1, 3, 0, 3, 0, 0⟩, 4), (⟨1, 0, 2, 3, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 3, 0, 3, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 3, 0, 0⟩, 4), (⟨2, 3, 0, 0, 1, 3, 0, 0⟩, 4),
    (⟨3, 0, 2, 0, 1, 3, 0, 0⟩, 4), (⟨0, 3, 2, 0, 1, 3, 0, 0⟩, 4), (⟨2, 0, 3, 0, 1, 3, 0, 0⟩, 4),
    (⟨0, 2, 3, 0, 1, 3, 0, 0⟩, 4), (⟨3, 0, 0, 2, 1, 3, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 3, 2, 1, 3, 0, 0⟩, 4), (⟨2, 0, 0, 3, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 2, 3, 1, 3, 0, 0⟩, 4), (⟨3, 1, 0, 0, 2, 3, 0, 0⟩, 4), (⟨1, 3, 0, 0, 2, 3, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 2, 3, 0, 0⟩, 4), (⟨0, 3, 1, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 3, 0, 2, 3, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 2, 3, 0, 0⟩, 4), (⟨3, 0, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 3, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 2, 3, 0, 0⟩, 4), (⟨1, 0, 0, 3, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 2, 3, 0, 0⟩, 4), (⟨2, 1, 0, 0, 3, 3, 0, 0⟩, 4), (⟨1, 2, 0, 0, 3, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 3, 3, 0, 0⟩, 4), (⟨0, 2, 1, 0, 3, 3, 0, 0⟩, 4), (⟨1, 0, 2, 0, 3, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 3, 3, 0, 0⟩, 4), (⟨2, 0, 0, 1, 3, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 3, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 3, 3, 0, 0⟩, 4), (⟨1, 0, 0, 2, 3, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 3, 3, 0, 0⟩, 4)]

private def groups_07_8 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 1, 0, 0], [2, 3, 1, 1, 0, 0], [3, 1, 2, 1, 0, 0], [1, 3, 2, 1, 0, 0],
      [2, 1, 3, 1, 0, 0], [1, 2, 3, 1, 0, 0], [3, 1, 1, 2, 0, 0], [1, 3, 1, 2, 0, 0],
      [1, 1, 3, 2, 0, 0], [2, 1, 1, 3, 0, 0], [1, 2, 1, 3, 0, 0], [1, 1, 2, 3, 0, 0],
      [3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0],
      [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 0, 2, 1, 1, 0], [0, 3, 2, 1, 1, 0], [2, 0, 3, 1, 1, 0], [0, 2, 3, 1, 1, 0],
      [3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0],
      [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [3, 1, 1, 0, 2, 0], [1, 3, 1, 0, 2, 0], [1, 1, 3, 0, 2, 0], [3, 1, 0, 1, 2, 0],
      [1, 3, 0, 1, 2, 0], [3, 0, 1, 1, 2, 0], [0, 3, 1, 1, 2, 0], [1, 0, 3, 1, 2, 0],
      [0, 1, 3, 1, 2, 0], [1, 1, 0, 3, 2, 0], [1, 0, 1, 3, 2, 0], [0, 1, 1, 3, 2, 0],
      [2, 1, 1, 0, 3, 0], [1, 2, 1, 0, 3, 0], [1, 1, 2, 0, 3, 0], [2, 1, 0, 1, 3, 0],
      [1, 2, 0, 1, 3, 0], [2, 0, 1, 1, 3, 0], [0, 2, 1, 1, 3, 0], [1, 0, 2, 1, 3, 0],
      [0, 1, 2, 1, 3, 0], [1, 1, 0, 2, 3, 0], [1, 0, 1, 2, 3, 0], [0, 1, 1, 2, 3, 0]]
    ++ [[3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1],
      [3, 0, 2, 1, 0, 1], [0, 3, 2, 1, 0, 1], [2, 0, 3, 1, 0, 1], [0, 2, 3, 1, 0, 1],
      [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1],
      [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1],
      [3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1], [3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1],
      [2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1],
      [0, 0, 3, 2, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1], [0, 0, 2, 3, 1, 1],
      [3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1], [3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1],
      [1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1], [3, 0, 0, 1, 2, 1], [0, 3, 0, 1, 2, 1],
      [0, 0, 3, 1, 2, 1], [1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1],
      [2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1],
      [1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [0, 0, 2, 1, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1]]
    ++ [[3, 1, 1, 0, 0, 2], [1, 3, 1, 0, 0, 2], [1, 1, 3, 0, 0, 2], [3, 1, 0, 1, 0, 2],
      [1, 3, 0, 1, 0, 2], [3, 0, 1, 1, 0, 2], [0, 3, 1, 1, 0, 2], [1, 0, 3, 1, 0, 2],
      [0, 1, 3, 1, 0, 2], [1, 1, 0, 3, 0, 2], [1, 0, 1, 3, 0, 2], [0, 1, 1, 3, 0, 2],
      [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2], [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2],
      [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2], [3, 0, 0, 1, 1, 2], [0, 3, 0, 1, 1, 2],
      [0, 0, 3, 1, 1, 2], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2], [0, 0, 1, 3, 1, 2],
      [1, 1, 0, 0, 3, 2], [1, 0, 1, 0, 3, 2], [0, 1, 1, 0, 3, 2], [1, 0, 0, 1, 3, 2],
      [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2], [2, 1, 1, 0, 0, 3], [1, 2, 1, 0, 0, 3],
      [1, 1, 2, 0, 0, 3], [2, 1, 0, 1, 0, 3], [1, 2, 0, 1, 0, 3], [2, 0, 1, 1, 0, 3],
      [0, 2, 1, 1, 0, 3], [1, 0, 2, 1, 0, 3], [0, 1, 2, 1, 0, 3], [1, 1, 0, 2, 0, 3],
      [1, 0, 1, 2, 0, 3], [0, 1, 1, 2, 0, 3], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3],
      [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3], [0, 0, 2, 1, 1, 3], [1, 0, 0, 2, 1, 3],
      [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3], [1, 1, 0, 0, 2, 3], [1, 0, 1, 0, 2, 3],
      [0, 1, 1, 0, 2, 3], [1, 0, 0, 1, 2, 3], [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]])
]

private def tsL8_07_8 : List (L8 × Int) :=
  [(⟨3, 2, 1, 1, 0, 0, 0, 0⟩, 4), (⟨2, 3, 1, 1, 0, 0, 0, 0⟩, 4), (⟨3, 1, 2, 1, 0, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 1, 3, 1, 0, 0, 0, 0⟩, 4), (⟨1, 2, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 3, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 2, 0, 0, 0, 0⟩, 4),
    (⟨2, 1, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 2, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 1, 2, 3, 0, 0, 0, 0⟩, 4),
    (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 4), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 4), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 4), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 4), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, 4), (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, 4), (⟨3, 0, 2, 1, 1, 0, 0, 0⟩, 4),
    (⟨0, 3, 2, 1, 1, 0, 0, 0⟩, 4), (⟨2, 0, 3, 1, 1, 0, 0, 0⟩, 4), (⟨0, 2, 3, 1, 1, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 4), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 4), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 4), (⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 4), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 4), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 4), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 4), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 4), (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 3, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 2, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 1, 2, 0, 0, 0⟩, 4), (⟨1, 3, 0, 1, 2, 0, 0, 0⟩, 4), (⟨3, 0, 1, 1, 2, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 1, 2, 0, 0, 0⟩, 4), (⟨1, 0, 3, 1, 2, 0, 0, 0⟩, 4), (⟨0, 1, 3, 1, 2, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 3, 2, 0, 0, 0⟩, 4), (⟨1, 0, 1, 3, 2, 0, 0, 0⟩, 4), (⟨0, 1, 1, 3, 2, 0, 0, 0⟩, 4),
    (⟨2, 1, 1, 0, 3, 0, 0, 0⟩, 4), (⟨1, 2, 1, 0, 3, 0, 0, 0⟩, 4), (⟨1, 1, 2, 0, 3, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 1, 3, 0, 0, 0⟩, 4), (⟨1, 2, 0, 1, 3, 0, 0, 0⟩, 4), (⟨2, 0, 1, 1, 3, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 1, 3, 0, 0, 0⟩, 4), (⟨1, 0, 2, 1, 3, 0, 0, 0⟩, 4), (⟨0, 1, 2, 1, 3, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 3, 0, 0, 0⟩, 4), (⟨1, 0, 1, 2, 3, 0, 0, 0⟩, 4), (⟨0, 1, 1, 2, 3, 0, 0, 0⟩, 4)]
  ++ [(⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 4), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 4),
    (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 4), (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 4), (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 4),
    (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, 4), (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 1, 0, 1, 0, 0⟩, 4), (⟨0, 3, 2, 1, 0, 1, 0, 0⟩, 4), (⟨2, 0, 3, 1, 0, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 1, 0, 1, 0, 0⟩, 4), (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 4), (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 4), (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 4), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 4),
    (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 4), (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 4), (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 4),
    (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 4), (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 4), (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 4),
    (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, 4), (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, 4), (⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 4), (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4), (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4), (⟨3, 1, 0, 0, 2, 1, 0, 0⟩, 4), (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, 4), (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, 4), (⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 4), (⟨3, 0, 0, 1, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 2, 1, 0, 0⟩, 4), (⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 4), (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 4), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 4), (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 4), (⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 4), (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 4), (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 4)]
  ++ [(⟨3, 1, 1, 0, 0, 2, 0, 0⟩, 4), (⟨1, 3, 1, 0, 0, 2, 0, 0⟩, 4),
    (⟨1, 1, 3, 0, 0, 2, 0, 0⟩, 4), (⟨3, 1, 0, 1, 0, 2, 0, 0⟩, 4), (⟨1, 3, 0, 1, 0, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 1, 0, 2, 0, 0⟩, 4), (⟨0, 3, 1, 1, 0, 2, 0, 0⟩, 4), (⟨1, 0, 3, 1, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 1, 0, 2, 0, 0⟩, 4), (⟨1, 1, 0, 3, 0, 2, 0, 0⟩, 4), (⟨1, 0, 1, 3, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 1, 3, 0, 2, 0, 0⟩, 4), (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, 4), (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, 4), (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, 4), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 4), (⟨3, 0, 0, 1, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 1, 2, 0, 0⟩, 4), (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 4), (⟨1, 1, 0, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 3, 2, 0, 0⟩, 4),
    (⟨0, 1, 1, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 4), (⟨2, 1, 1, 0, 0, 3, 0, 0⟩, 4), (⟨1, 2, 1, 0, 0, 3, 0, 0⟩, 4),
    (⟨1, 1, 2, 0, 0, 3, 0, 0⟩, 4), (⟨2, 1, 0, 1, 0, 3, 0, 0⟩, 4), (⟨1, 2, 0, 1, 0, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 1, 0, 3, 0, 0⟩, 4), (⟨0, 2, 1, 1, 0, 3, 0, 0⟩, 4), (⟨1, 0, 2, 1, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 1, 0, 3, 0, 0⟩, 4), (⟨1, 1, 0, 2, 0, 3, 0, 0⟩, 4), (⟨1, 0, 1, 2, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 1, 2, 0, 3, 0, 0⟩, 4), (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 4), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 4), (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 4), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 4), (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 4), (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 4), (⟨1, 1, 0, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 3, 0, 0⟩, 4),
    (⟨0, 1, 1, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 4)]

private def groups_07_9 : List (List (Fin outer_07.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 2, 1, 0, 0], [2, 3, 2, 1, 0, 0], [2, 2, 3, 1, 0, 0], [3, 2, 1, 2, 0, 0],
      [2, 3, 1, 2, 0, 0], [3, 1, 2, 2, 0, 0], [1, 3, 2, 2, 0, 0], [2, 1, 3, 2, 0, 0],
      [1, 2, 3, 2, 0, 0], [2, 2, 1, 3, 0, 0], [2, 1, 2, 3, 0, 0], [1, 2, 2, 3, 0, 0],
      [3, 2, 2, 0, 1, 0], [2, 3, 2, 0, 1, 0], [2, 2, 3, 0, 1, 0], [3, 2, 0, 2, 1, 0],
      [2, 3, 0, 2, 1, 0], [3, 0, 2, 2, 1, 0], [0, 3, 2, 2, 1, 0], [2, 0, 3, 2, 1, 0],
      [0, 2, 3, 2, 1, 0], [2, 2, 0, 3, 1, 0], [2, 0, 2, 3, 1, 0], [0, 2, 2, 3, 1, 0],
      [3, 2, 1, 0, 2, 0], [2, 3, 1, 0, 2, 0], [3, 1, 2, 0, 2, 0], [1, 3, 2, 0, 2, 0],
      [2, 1, 3, 0, 2, 0], [1, 2, 3, 0, 2, 0], [3, 2, 0, 1, 2, 0], [2, 3, 0, 1, 2, 0],
      [3, 0, 2, 1, 2, 0], [0, 3, 2, 1, 2, 0], [2, 0, 3, 1, 2, 0], [0, 2, 3, 1, 2, 0],
      [3, 1, 0, 2, 2, 0], [1, 3, 0, 2, 2, 0], [3, 0, 1, 2, 2, 0], [0, 3, 1, 2, 2, 0],
      [1, 0, 3, 2, 2, 0], [0, 1, 3, 2, 2, 0], [2, 1, 0, 3, 2, 0], [1, 2, 0, 3, 2, 0],
      [2, 0, 1, 3, 2, 0], [0, 2, 1, 3, 2, 0], [1, 0, 2, 3, 2, 0], [0, 1, 2, 3, 2, 0],
      [2, 2, 1, 0, 3, 0], [2, 1, 2, 0, 3, 0], [1, 2, 2, 0, 3, 0], [2, 2, 0, 1, 3, 0],
      [2, 0, 2, 1, 3, 0], [0, 2, 2, 1, 3, 0], [2, 1, 0, 2, 3, 0], [1, 2, 0, 2, 3, 0],
      [2, 0, 1, 2, 3, 0], [0, 2, 1, 2, 3, 0], [1, 0, 2, 2, 3, 0], [0, 1, 2, 2, 3, 0]]
    ++ [[3, 2, 2, 0, 0, 1], [2, 3, 2, 0, 0, 1], [2, 2, 3, 0, 0, 1], [3, 2, 0, 2, 0, 1],
      [2, 3, 0, 2, 0, 1], [3, 0, 2, 2, 0, 1], [0, 3, 2, 2, 0, 1], [2, 0, 3, 2, 0, 1],
      [0, 2, 3, 2, 0, 1], [2, 2, 0, 3, 0, 1], [2, 0, 2, 3, 0, 1], [0, 2, 2, 3, 0, 1],
      [3, 2, 0, 0, 2, 1], [2, 3, 0, 0, 2, 1], [3, 0, 2, 0, 2, 1], [0, 3, 2, 0, 2, 1],
      [2, 0, 3, 0, 2, 1], [0, 2, 3, 0, 2, 1], [3, 0, 0, 2, 2, 1], [0, 3, 0, 2, 2, 1],
      [0, 0, 3, 2, 2, 1], [2, 0, 0, 3, 2, 1], [0, 2, 0, 3, 2, 1], [0, 0, 2, 3, 2, 1],
      [2, 2, 0, 0, 3, 1], [2, 0, 2, 0, 3, 1], [0, 2, 2, 0, 3, 1], [2, 0, 0, 2, 3, 1],
      [0, 2, 0, 2, 3, 1], [0, 0, 2, 2, 3, 1], [3, 2, 1, 0, 0, 2], [2, 3, 1, 0, 0, 2],
      [3, 1, 2, 0, 0, 2], [1, 3, 2, 0, 0, 2], [2, 1, 3, 0, 0, 2], [1, 2, 3, 0, 0, 2],
      [3, 2, 0, 1, 0, 2], [2, 3, 0, 1, 0, 2], [3, 0, 2, 1, 0, 2], [0, 3, 2, 1, 0, 2],
      [2, 0, 3, 1, 0, 2], [0, 2, 3, 1, 0, 2], [3, 1, 0, 2, 0, 2], [1, 3, 0, 2, 0, 2],
      [3, 0, 1, 2, 0, 2], [0, 3, 1, 2, 0, 2], [1, 0, 3, 2, 0, 2], [0, 1, 3, 2, 0, 2],
      [2, 1, 0, 3, 0, 2], [1, 2, 0, 3, 0, 2], [2, 0, 1, 3, 0, 2], [0, 2, 1, 3, 0, 2],
      [1, 0, 2, 3, 0, 2], [0, 1, 2, 3, 0, 2], [3, 2, 0, 0, 1, 2], [2, 3, 0, 0, 1, 2],
      [3, 0, 2, 0, 1, 2], [0, 3, 2, 0, 1, 2], [2, 0, 3, 0, 1, 2], [0, 2, 3, 0, 1, 2]]
    ++ [[3, 0, 0, 2, 1, 2], [0, 3, 0, 2, 1, 2], [0, 0, 3, 2, 1, 2], [2, 0, 0, 3, 1, 2],
      [0, 2, 0, 3, 1, 2], [0, 0, 2, 3, 1, 2], [3, 1, 0, 0, 2, 2], [1, 3, 0, 0, 2, 2],
      [3, 0, 1, 0, 2, 2], [0, 3, 1, 0, 2, 2], [1, 0, 3, 0, 2, 2], [0, 1, 3, 0, 2, 2],
      [3, 0, 0, 1, 2, 2], [0, 3, 0, 1, 2, 2], [0, 0, 3, 1, 2, 2], [1, 0, 0, 3, 2, 2],
      [0, 1, 0, 3, 2, 2], [0, 0, 1, 3, 2, 2], [2, 1, 0, 0, 3, 2], [1, 2, 0, 0, 3, 2],
      [2, 0, 1, 0, 3, 2], [0, 2, 1, 0, 3, 2], [1, 0, 2, 0, 3, 2], [0, 1, 2, 0, 3, 2],
      [2, 0, 0, 1, 3, 2], [0, 2, 0, 1, 3, 2], [0, 0, 2, 1, 3, 2], [1, 0, 0, 2, 3, 2],
      [0, 1, 0, 2, 3, 2], [0, 0, 1, 2, 3, 2], [2, 2, 1, 0, 0, 3], [2, 1, 2, 0, 0, 3],
      [1, 2, 2, 0, 0, 3], [2, 2, 0, 1, 0, 3], [2, 0, 2, 1, 0, 3], [0, 2, 2, 1, 0, 3],
      [2, 1, 0, 2, 0, 3], [1, 2, 0, 2, 0, 3], [2, 0, 1, 2, 0, 3], [0, 2, 1, 2, 0, 3],
      [1, 0, 2, 2, 0, 3], [0, 1, 2, 2, 0, 3], [2, 2, 0, 0, 1, 3], [2, 0, 2, 0, 1, 3],
      [0, 2, 2, 0, 1, 3], [2, 0, 0, 2, 1, 3], [0, 2, 0, 2, 1, 3], [0, 0, 2, 2, 1, 3],
      [2, 1, 0, 0, 2, 3], [1, 2, 0, 0, 2, 3], [2, 0, 1, 0, 2, 3], [0, 2, 1, 0, 2, 3],
      [1, 0, 2, 0, 2, 3], [0, 1, 2, 0, 2, 3], [2, 0, 0, 1, 2, 3], [0, 2, 0, 1, 2, 3],
      [0, 0, 2, 1, 2, 3], [1, 0, 0, 2, 2, 3], [0, 1, 0, 2, 2, 3], [0, 0, 1, 2, 2, 3]])
]

private def tsL8_07_9 : List (L8 × Int) :=
  [(⟨3, 2, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 3, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 2, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 2, 1, 2, 0, 0, 0, 0⟩, 4), (⟨2, 3, 1, 2, 0, 0, 0, 0⟩, 4), (⟨3, 1, 2, 2, 0, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 2, 0, 0, 0, 0⟩, 4), (⟨2, 1, 3, 2, 0, 0, 0, 0⟩, 4), (⟨1, 2, 3, 2, 0, 0, 0, 0⟩, 4),
    (⟨2, 2, 1, 3, 0, 0, 0, 0⟩, 4), (⟨2, 1, 2, 3, 0, 0, 0, 0⟩, 4), (⟨1, 2, 2, 3, 0, 0, 0, 0⟩, 4),
    (⟨3, 2, 2, 0, 1, 0, 0, 0⟩, 4), (⟨2, 3, 2, 0, 1, 0, 0, 0⟩, 4), (⟨2, 2, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 2, 0, 2, 1, 0, 0, 0⟩, 4), (⟨2, 3, 0, 2, 1, 0, 0, 0⟩, 4), (⟨3, 0, 2, 2, 1, 0, 0, 0⟩, 4),
    (⟨0, 3, 2, 2, 1, 0, 0, 0⟩, 4), (⟨2, 0, 3, 2, 1, 0, 0, 0⟩, 4), (⟨0, 2, 3, 2, 1, 0, 0, 0⟩, 4),
    (⟨2, 2, 0, 3, 1, 0, 0, 0⟩, 4), (⟨2, 0, 2, 3, 1, 0, 0, 0⟩, 4), (⟨0, 2, 2, 3, 1, 0, 0, 0⟩, 4),
    (⟨3, 2, 1, 0, 2, 0, 0, 0⟩, 4), (⟨2, 3, 1, 0, 2, 0, 0, 0⟩, 4), (⟨3, 1, 2, 0, 2, 0, 0, 0⟩, 4),
    (⟨1, 3, 2, 0, 2, 0, 0, 0⟩, 4), (⟨2, 1, 3, 0, 2, 0, 0, 0⟩, 4), (⟨1, 2, 3, 0, 2, 0, 0, 0⟩, 4),
    (⟨3, 2, 0, 1, 2, 0, 0, 0⟩, 4), (⟨2, 3, 0, 1, 2, 0, 0, 0⟩, 4), (⟨3, 0, 2, 1, 2, 0, 0, 0⟩, 4),
    (⟨0, 3, 2, 1, 2, 0, 0, 0⟩, 4), (⟨2, 0, 3, 1, 2, 0, 0, 0⟩, 4), (⟨0, 2, 3, 1, 2, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 2, 2, 0, 0, 0⟩, 4), (⟨1, 3, 0, 2, 2, 0, 0, 0⟩, 4), (⟨3, 0, 1, 2, 2, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 2, 2, 0, 0, 0⟩, 4), (⟨1, 0, 3, 2, 2, 0, 0, 0⟩, 4), (⟨0, 1, 3, 2, 2, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 3, 2, 0, 0, 0⟩, 4), (⟨1, 2, 0, 3, 2, 0, 0, 0⟩, 4), (⟨2, 0, 1, 3, 2, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 3, 2, 0, 0, 0⟩, 4), (⟨1, 0, 2, 3, 2, 0, 0, 0⟩, 4), (⟨0, 1, 2, 3, 2, 0, 0, 0⟩, 4),
    (⟨2, 2, 1, 0, 3, 0, 0, 0⟩, 4), (⟨2, 1, 2, 0, 3, 0, 0, 0⟩, 4), (⟨1, 2, 2, 0, 3, 0, 0, 0⟩, 4),
    (⟨2, 2, 0, 1, 3, 0, 0, 0⟩, 4), (⟨2, 0, 2, 1, 3, 0, 0, 0⟩, 4), (⟨0, 2, 2, 1, 3, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 2, 3, 0, 0, 0⟩, 4), (⟨1, 2, 0, 2, 3, 0, 0, 0⟩, 4), (⟨2, 0, 1, 2, 3, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 2, 3, 0, 0, 0⟩, 4), (⟨1, 0, 2, 2, 3, 0, 0, 0⟩, 4), (⟨0, 1, 2, 2, 3, 0, 0, 0⟩, 4)]
  ++ [(⟨3, 2, 2, 0, 0, 1, 0, 0⟩, 4), (⟨2, 3, 2, 0, 0, 1, 0, 0⟩, 4),
    (⟨2, 2, 3, 0, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 2, 0, 1, 0, 0⟩, 4), (⟨2, 3, 0, 2, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 2, 0, 1, 0, 0⟩, 4), (⟨0, 3, 2, 2, 0, 1, 0, 0⟩, 4), (⟨2, 0, 3, 2, 0, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 2, 0, 1, 0, 0⟩, 4), (⟨2, 2, 0, 3, 0, 1, 0, 0⟩, 4), (⟨2, 0, 2, 3, 0, 1, 0, 0⟩, 4),
    (⟨0, 2, 2, 3, 0, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 2, 1, 0, 0⟩, 4), (⟨2, 3, 0, 0, 2, 1, 0, 0⟩, 4),
    (⟨3, 0, 2, 0, 2, 1, 0, 0⟩, 4), (⟨0, 3, 2, 0, 2, 1, 0, 0⟩, 4), (⟨2, 0, 3, 0, 2, 1, 0, 0⟩, 4),
    (⟨0, 2, 3, 0, 2, 1, 0, 0⟩, 4), (⟨3, 0, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 3, 2, 2, 1, 0, 0⟩, 4), (⟨2, 0, 0, 3, 2, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 2, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 3, 2, 1, 0, 0⟩, 4), (⟨2, 2, 0, 0, 3, 1, 0, 0⟩, 4), (⟨2, 0, 2, 0, 3, 1, 0, 0⟩, 4),
    (⟨0, 2, 2, 0, 3, 1, 0, 0⟩, 4), (⟨2, 0, 0, 2, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 2, 3, 1, 0, 0⟩, 4),
    (⟨0, 0, 2, 2, 3, 1, 0, 0⟩, 4), (⟨3, 2, 1, 0, 0, 2, 0, 0⟩, 4), (⟨2, 3, 1, 0, 0, 2, 0, 0⟩, 4),
    (⟨3, 1, 2, 0, 0, 2, 0, 0⟩, 4), (⟨1, 3, 2, 0, 0, 2, 0, 0⟩, 4), (⟨2, 1, 3, 0, 0, 2, 0, 0⟩, 4),
    (⟨1, 2, 3, 0, 0, 2, 0, 0⟩, 4), (⟨3, 2, 0, 1, 0, 2, 0, 0⟩, 4), (⟨2, 3, 0, 1, 0, 2, 0, 0⟩, 4),
    (⟨3, 0, 2, 1, 0, 2, 0, 0⟩, 4), (⟨0, 3, 2, 1, 0, 2, 0, 0⟩, 4), (⟨2, 0, 3, 1, 0, 2, 0, 0⟩, 4),
    (⟨0, 2, 3, 1, 0, 2, 0, 0⟩, 4), (⟨3, 1, 0, 2, 0, 2, 0, 0⟩, 4), (⟨1, 3, 0, 2, 0, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 2, 0, 2, 0, 0⟩, 4), (⟨0, 3, 1, 2, 0, 2, 0, 0⟩, 4), (⟨1, 0, 3, 2, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 2, 0, 2, 0, 0⟩, 4), (⟨2, 1, 0, 3, 0, 2, 0, 0⟩, 4), (⟨1, 2, 0, 3, 0, 2, 0, 0⟩, 4),
    (⟨2, 0, 1, 3, 0, 2, 0, 0⟩, 4), (⟨0, 2, 1, 3, 0, 2, 0, 0⟩, 4), (⟨1, 0, 2, 3, 0, 2, 0, 0⟩, 4),
    (⟨0, 1, 2, 3, 0, 2, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 2, 0, 0⟩, 4), (⟨2, 3, 0, 0, 1, 2, 0, 0⟩, 4),
    (⟨3, 0, 2, 0, 1, 2, 0, 0⟩, 4), (⟨0, 3, 2, 0, 1, 2, 0, 0⟩, 4), (⟨2, 0, 3, 0, 1, 2, 0, 0⟩, 4),
    (⟨0, 2, 3, 0, 1, 2, 0, 0⟩, 4)]
  ++ [(⟨3, 0, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 3, 2, 1, 2, 0, 0⟩, 4), (⟨2, 0, 0, 3, 1, 2, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 2, 0, 0⟩, 4),
    (⟨0, 0, 2, 3, 1, 2, 0, 0⟩, 4), (⟨3, 1, 0, 0, 2, 2, 0, 0⟩, 4), (⟨1, 3, 0, 0, 2, 2, 0, 0⟩, 4),
    (⟨3, 0, 1, 0, 2, 2, 0, 0⟩, 4), (⟨0, 3, 1, 0, 2, 2, 0, 0⟩, 4), (⟨1, 0, 3, 0, 2, 2, 0, 0⟩, 4),
    (⟨0, 1, 3, 0, 2, 2, 0, 0⟩, 4), (⟨3, 0, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 2, 0, 0⟩, 4),
    (⟨0, 0, 3, 1, 2, 2, 0, 0⟩, 4), (⟨1, 0, 0, 3, 2, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 3, 2, 2, 0, 0⟩, 4), (⟨2, 1, 0, 0, 3, 2, 0, 0⟩, 4), (⟨1, 2, 0, 0, 3, 2, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 3, 2, 0, 0⟩, 4), (⟨0, 2, 1, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 2, 0, 3, 2, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 3, 2, 0, 0⟩, 4), (⟨2, 0, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 2, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 3, 2, 0, 0⟩, 4), (⟨1, 0, 0, 2, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 2, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 3, 2, 0, 0⟩, 4), (⟨2, 2, 1, 0, 0, 3, 0, 0⟩, 4), (⟨2, 1, 2, 0, 0, 3, 0, 0⟩, 4),
    (⟨1, 2, 2, 0, 0, 3, 0, 0⟩, 4), (⟨2, 2, 0, 1, 0, 3, 0, 0⟩, 4), (⟨2, 0, 2, 1, 0, 3, 0, 0⟩, 4),
    (⟨0, 2, 2, 1, 0, 3, 0, 0⟩, 4), (⟨2, 1, 0, 2, 0, 3, 0, 0⟩, 4), (⟨1, 2, 0, 2, 0, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 2, 0, 3, 0, 0⟩, 4), (⟨0, 2, 1, 2, 0, 3, 0, 0⟩, 4), (⟨1, 0, 2, 2, 0, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 2, 0, 3, 0, 0⟩, 4), (⟨2, 2, 0, 0, 1, 3, 0, 0⟩, 4), (⟨2, 0, 2, 0, 1, 3, 0, 0⟩, 4),
    (⟨0, 2, 2, 0, 1, 3, 0, 0⟩, 4), (⟨2, 0, 0, 2, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 2, 1, 3, 0, 0⟩, 4),
    (⟨0, 0, 2, 2, 1, 3, 0, 0⟩, 4), (⟨2, 1, 0, 0, 2, 3, 0, 0⟩, 4), (⟨1, 2, 0, 0, 2, 3, 0, 0⟩, 4),
    (⟨2, 0, 1, 0, 2, 3, 0, 0⟩, 4), (⟨0, 2, 1, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 2, 0, 2, 3, 0, 0⟩, 4),
    (⟨0, 1, 2, 0, 2, 3, 0, 0⟩, 4), (⟨2, 0, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 2, 3, 0, 0⟩, 4),
    (⟨0, 0, 2, 1, 2, 3, 0, 0⟩, 4), (⟨1, 0, 0, 2, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 2, 3, 0, 0⟩, 4),
    (⟨0, 0, 1, 2, 2, 3, 0, 0⟩, 4)]

private def groups_07 (i : Fin 10) : List (List (Fin outer_07.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_07_0
  | 1 => groups_07_1
  | 2 => groups_07_2
  | 3 => groups_07_3
  | 4 => groups_07_4
  | 5 => groups_07_5
  | 6 => groups_07_6
  | 7 => groups_07_7
  | 8 => groups_07_8
  | _ => groups_07_9

def tsL8_07 (i : Fin 10) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_07_0
  | 1 => tsL8_07_1
  | 2 => tsL8_07_2
  | 3 => tsL8_07_3
  | 4 => tsL8_07_4
  | 5 => tsL8_07_5
  | 6 => tsL8_07_6
  | 7 => tsL8_07_7
  | 8 => tsL8_07_8
  | _ => tsL8_07_9

def trLen_07 (i : Fin 10) : ℕ :=
  match i.1 with
  | 0 => 20
  | 1 => 60
  | 2 => 60
  | 3 => 120
  | 4 => 60
  | 5 => 90
  | 6 => 180
  | 7 => 180
  | 8 => 180
  | _ => 180

private lemma meta_07_ok :
    (List.finRange dim_07).all (fun i ↦
      decide ((eds_07 i).length == 5) &&
      (eds_07 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_07 i == toL8 (legs_07 i)) &&
      decide (kL_07 i == graphKey8 ((eds_07 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_07 i == graphKey8 ((eds_07 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_07_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6
    ] : List (Fin dim_07))).all (fun j ↦
      checkOrbitGroupsFast blockOf_07 outer_07
        (legs_07 j) (groups_07 j) &&
      decide (tsL8_07 j ==
        (buildTermsRInt blockOf_07 outer_07
          (groups_07 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

private lemma orbChunk_07_1_ok :
    (([
      7, 8, 9
    ] : List (Fin dim_07))).all (fun j ↦
      checkOrbitGroupsFast blockOf_07 outer_07
        (legs_07 j) (groups_07 j) &&
      decide (tsL8_07 j ==
        (buildTermsRInt blockOf_07 outer_07
          (groups_07 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_07_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_07))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_07)
        (expected : List (ℕ × Int)),
        checkPairGo root q_07 (Nat.add (kL_07 i) (kR_07 j))
          (legsL8_07 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_07 j) = true →
        (normDen_07 : ℝ) * gramVal F H χ (eds_07 i) (legs_07 i)
          (eds_07 j) (legs_07 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_07 outer_07 outer_07_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_07_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_07 outer_07
      (legs_07 j) (groups_07 j) = true ∧
      tsL8_07 j = (buildTermsRInt blockOf_07 outer_07
        (groups_07 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    fin_cases j
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨0, by decide⟩ (by decide)
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨1, by decide⟩ (by decide)
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨2, by decide⟩ (by decide)
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨3, by decide⟩ (by decide)
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨4, by decide⟩ (by decide)
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨5, by decide⟩ (by decide)
    · have hc := orbChunk_07_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨6, by decide⟩ (by decide)
    · have hc := orbChunk_07_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨7, by decide⟩ (by decide)
    · have hc := orbChunk_07_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨8, by decide⟩ (by decide)
    · have hc := orbChunk_07_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨9, by decide⟩ (by decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_07_eq, hgv F (eds_07 i) (legs_07 i)
    (eds_07 j) (legs_07 j) (groups_07 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_07 outer_07
      outer_07_valid (eds_07 i) (legs_07 i)
      (eds_07 j) (legs_07 j) (groups_07 j) hcg]
  have hlen : (eds_07 i).length + (eds_07 j).length + q_07 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_07 i)
    (legs_07 i) (eds_07 j) hlen hloop_i hloop_j
    (Nat.add (kL_07 i) (kR_07 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_07 outer_07 (groups_07 j))
    (tsL8_07 j) horb.2 expected hok

/-! ### Block b08 (q6_42, q=6, dim=44, normDen=48) -/

abbrev q_08 : ℕ := 6
abbrev dim_08 : ℕ := 44
abbrev normDen_08 : ℕ := 48

def blockOf_08 (t : Fin 6) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 0 | 4 => 1 | _ => 1

def outer_08 : List (List (Fin 6) × Int) := [
  ([0, 1, 2, 3, 4, 5], 1)
]

lemma outer_08_valid : isValidOuter blockOf_08 outer_08 = true := by
  decide +kernel

lemma normDen_08_eq : ginCard blockOf_08 * outer_08.length = normDen_08 := by
  decide +kernel

def eds_08 (i : Fin 44) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 2 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 3 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 4 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 5 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 6 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 7 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 8 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 9 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 10 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 11 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 12 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 13 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 14 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 15 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 16 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 17 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 18 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 19 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 20 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 21 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 22 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 23 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 24 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 25 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 26 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 27 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 28 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 29 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 30 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 31 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 32 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 33 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 34 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 35 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 36 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 37 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 38 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 39 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 40 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 41 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 42 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]

def legs_08 (i : Fin 44) : Fin 6 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1
  | 1 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 1
  | 2 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 2
  | 3 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 1
  | 4 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 2
  | 5 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 1
  | 6 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 0
  | 7 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 3
  | 8 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 1
  | 9 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 3
  | 10 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 1
  | 11 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 0
  | 12 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 13 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 14 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 3
  | 15 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 2
  | 16 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 0
  | 17 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 3 | _ => 3
  | 18 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 3
  | 19 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 3
  | 20 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 3 | 4 => 0 | _ => 1
  | 21 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 3 | 3 => 3 | 4 => 0 | _ => 0
  | 22 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2
  | 23 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 2
  | 24 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 2
  | 25 => fun t ↦
    match t.1 with | 0 => 1 | 1 => 1 | 2 => 2 | 3 => 2 | 4 => 0 | _ => 0
  | 26 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 27 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 3
  | 28 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 1 | _ => 2
  | 29 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 1
  | 30 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 1
  | 31 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 3 | _ => 3
  | 32 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 2 | _ => 3
  | 33 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 3 | 4 => 1 | _ => 2
  | 34 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 3
  | 35 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 36 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 3
  | 37 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 1
  | 38 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 1
  | 39 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 2 | _ => 3
  | 40 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 2 | _ => 2
  | 41 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 2 | 4 => 1 | _ => 3
  | 42 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 2
  | _ => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 2

def legsL8_08 (i : Fin 44) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 1, 1, 0, 0⟩
  | 1 => ⟨0, 0, 1, 1, 0, 1, 0, 0⟩
  | 2 => ⟨0, 0, 0, 1, 1, 2, 0, 0⟩
  | 3 => ⟨0, 0, 0, 2, 1, 1, 0, 0⟩
  | 4 => ⟨0, 0, 1, 1, 0, 2, 0, 0⟩
  | 5 => ⟨0, 0, 1, 2, 0, 1, 0, 0⟩
  | 6 => ⟨0, 1, 1, 2, 0, 0, 0, 0⟩
  | 7 => ⟨0, 0, 0, 1, 1, 3, 0, 0⟩
  | 8 => ⟨0, 0, 0, 3, 1, 1, 0, 0⟩
  | 9 => ⟨0, 0, 1, 1, 0, 3, 0, 0⟩
  | 10 => ⟨0, 0, 1, 3, 0, 1, 0, 0⟩
  | 11 => ⟨0, 1, 1, 3, 0, 0, 0, 0⟩
  | 12 => ⟨0, 0, 0, 1, 2, 3, 0, 0⟩
  | 13 => ⟨0, 0, 0, 3, 1, 2, 0, 0⟩
  | 14 => ⟨0, 0, 1, 2, 0, 3, 0, 0⟩
  | 15 => ⟨0, 0, 1, 3, 0, 2, 0, 0⟩
  | 16 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 17 => ⟨0, 0, 0, 1, 3, 3, 0, 0⟩
  | 18 => ⟨0, 0, 0, 3, 1, 3, 0, 0⟩
  | 19 => ⟨0, 0, 1, 3, 0, 3, 0, 0⟩
  | 20 => ⟨0, 0, 3, 3, 0, 1, 0, 0⟩
  | 21 => ⟨0, 1, 3, 3, 0, 0, 0, 0⟩
  | 22 => ⟨0, 0, 1, 1, 2, 2, 0, 0⟩
  | 23 => ⟨0, 0, 1, 2, 1, 2, 0, 0⟩
  | 24 => ⟨0, 1, 1, 2, 0, 2, 0, 0⟩
  | 25 => ⟨1, 1, 2, 2, 0, 0, 0, 0⟩
  | 26 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 27 => ⟨0, 0, 1, 2, 1, 3, 0, 0⟩
  | 28 => ⟨0, 0, 1, 3, 1, 2, 0, 0⟩
  | 29 => ⟨0, 0, 2, 3, 1, 1, 0, 0⟩
  | 30 => ⟨0, 1, 2, 3, 0, 1, 0, 0⟩
  | 31 => ⟨0, 0, 1, 2, 3, 3, 0, 0⟩
  | 32 => ⟨0, 0, 1, 3, 2, 3, 0, 0⟩
  | 33 => ⟨0, 0, 3, 3, 1, 2, 0, 0⟩
  | 34 => ⟨0, 1, 2, 3, 0, 3, 0, 0⟩
  | 35 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 36 => ⟨0, 0, 1, 2, 1, 3, 0, 0⟩
  | 37 => ⟨0, 0, 2, 3, 1, 1, 0, 0⟩
  | 38 => ⟨0, 1, 2, 3, 0, 1, 0, 0⟩
  | 39 => ⟨0, 0, 1, 2, 2, 3, 0, 0⟩
  | 40 => ⟨0, 0, 1, 3, 2, 2, 0, 0⟩
  | 41 => ⟨0, 0, 2, 2, 1, 3, 0, 0⟩
  | 42 => ⟨0, 0, 2, 3, 1, 2, 0, 0⟩
  | _ => ⟨0, 1, 2, 3, 0, 2, 0, 0⟩

def kL_08 (i : Fin 44) : ℕ :=
  match i.1 with
  | 0 => 110680464476617049088
  | 1 => 110680464476617049088
  | 2 => 73786977428709573632
  | 3 => 73786977428709573632
  | 4 => 73786977428709573632
  | 5 => 73786977428709573632
  | 6 => 73786977428709573632
  | 7 => 73786976363557684224
  | 8 => 73786976363557684224
  | 9 => 73786976363557684224
  | 10 => 73786976363557684224
  | 11 => 73786976363557684224
  | 12 => 36893489315650208768
  | 13 => 36893489315650208768
  | 14 => 36893489315650208768
  | 15 => 36893489315650208768
  | 16 => 36893489315650208768
  | 17 => 36893488250498319360
  | 18 => 36893488250498319360
  | 19 => 36893488250498319360
  | 20 => 36893488250498319360
  | 21 => 36893488250498319360
  | 22 => 36893489281290471424
  | 23 => 36893489281290471424
  | 24 => 36893489281290471424
  | 25 => 36893489281290471424
  | 26 => 36893488216138582016
  | 27 => 36893488216138582016
  | 28 => 36893488216138582016
  | 29 => 36893488216138582016
  | 30 => 36893488216138582016
  | 31 => 103079217152
  | 32 => 103079217152
  | 33 => 103079217152
  | 34 => 103079217152
  | 35 => 36893489281290470432
  | 36 => 36893489281290470432
  | 37 => 36893489281290470432
  | 38 => 36893489281290470432
  | 39 => 2233382994976
  | 40 => 2233382994976
  | 41 => 2233382994976
  | 42 => 2233382994976
  | _ => 2233382994976

def kR_08 (i : Fin 44) : ℕ :=
  match i.1 with
  | 0 => 130712293421501272193741674886788244570112
  | 1 => 130712293421501272193741674886788244570112
  | 2 => 88517279923304902724283223565248986349568
  | 3 => 88517279923304902724283223565248986349568
  | 4 => 88517279923304902724283223565248986349568
  | 5 => 88517279923304902724283223565248986349568
  | 6 => 88517279923304902724283223565248986349568
  | 7 => 87198685751486266178362646961450884530176
  | 8 => 87198685751486266178362646961450884530176
  | 9 => 87198685751486266178362646961450884530176
  | 10 => 87198685751486266178362646961450884530176
  | 11 => 87198685751486266178362646961450884530176
  | 12 => 45003672253289896708904195639911626309632
  | 13 => 45003672253289896708904195639911626309632
  | 14 => 45003672253289896708904195639911626309632
  | 15 => 45003672253289896708904195639911626309632
  | 16 => 45003672253289896708904195639911626309632
  | 17 => 43685078081471260162983619036113524490240
  | 18 => 43685078081471260162983619036113524490240
  | 19 => 43685078081471260162983619036113524490240
  | 20 => 43685078081471260162983619036113524490240
  | 21 => 43685078081471260162983619036113524490240
  | 22 => 44962466185420564316844177621042935627776
  | 23 => 44962466185420564316844177621042935627776
  | 24 => 44962466185420564316844177621042935627776
  | 25 => 44962466185420564316844177621042935627776
  | 26 => 43643872013601927770923601017244833808384
  | 27 => 43643872013601927770923601017244833808384
  | 28 => 43643872013601927770923601017244833808384
  | 29 => 43643872013601927770923601017244833808384
  | 30 => 43643872013601927770923601017244833808384
  | 31 => 130264343586921755544573091907473768448
  | 32 => 130264343586921755544573091907473768448
  | 33 => 130264343586921755544573091907473768448
  | 34 => 130264343586921755544573091907473768448
  | 35 => 44961178495799647679592302057953289043968
  | 36 => 44961178495799647679592302057953289043968
  | 37 => 44961178495799647679592302057953289043968
  | 38 => 44961178495799647679592302057953289043968
  | 39 => 2766164997603278210133850736414030823424
  | 40 => 2766164997603278210133850736414030823424
  | 41 => 2766164997603278210133850736414030823424
  | 42 => 2766164997603278210133850736414030823424
  | _ => 2766164997603278210133850736414030823424

private def groups_08_0 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 0, 1, 1], [0, 1, 0, 0, 1, 1], [0, 0, 1, 0, 1, 1], [0, 0, 0, 1, 1, 1]])
]

private def tsL8_08_0 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 1, 1, 0, 0⟩, 12), (⟨0, 1, 0, 0, 1, 1, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 1, 1, 0, 0⟩, 12)]

private def groups_08_1 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 0, 1, 0], [1, 0, 1, 0, 1, 0], [0, 1, 1, 0, 1, 0], [1, 0, 0, 1, 1, 0],
      [0, 1, 0, 1, 1, 0], [0, 0, 1, 1, 1, 0], [1, 1, 0, 0, 0, 1], [1, 0, 1, 0, 0, 1],
      [0, 1, 1, 0, 0, 1], [1, 0, 0, 1, 0, 1], [0, 1, 0, 1, 0, 1], [0, 0, 1, 1, 0, 1]])
]

private def tsL8_08_1 : List (L8 × Int) :=
  [(⟨1, 1, 0, 0, 1, 0, 0, 0⟩, 4), (⟨1, 0, 1, 0, 1, 0, 0, 0⟩, 4), (⟨0, 1, 1, 0, 1, 0, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 1, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 1, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 1, 0, 0⟩, 4), (⟨1, 0, 1, 0, 0, 1, 0, 0⟩, 4), (⟨0, 1, 1, 0, 0, 1, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 1, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 1, 0, 0⟩, 4)]

private def groups_08_2 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 0, 2, 1], [0, 1, 0, 0, 2, 1], [0, 0, 1, 0, 2, 1], [0, 0, 0, 1, 2, 1],
      [1, 0, 0, 0, 1, 2], [0, 1, 0, 0, 1, 2], [0, 0, 1, 0, 1, 2], [0, 0, 0, 1, 1, 2]])
]

private def tsL8_08_2 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 2, 1, 0, 0⟩, 6), (⟨0, 1, 0, 0, 2, 1, 0, 0⟩, 6), (⟨0, 0, 1, 0, 2, 1, 0, 0⟩, 6),
    (⟨0, 0, 0, 1, 2, 1, 0, 0⟩, 6), (⟨1, 0, 0, 0, 1, 2, 0, 0⟩, 6), (⟨0, 1, 0, 0, 1, 2, 0, 0⟩, 6),
    (⟨0, 0, 1, 0, 1, 2, 0, 0⟩, 6), (⟨0, 0, 0, 1, 1, 2, 0, 0⟩, 6)]

private def groups_08_3 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 0, 1, 1], [0, 2, 0, 0, 1, 1], [0, 0, 2, 0, 1, 1], [0, 0, 0, 2, 1, 1]])
]

private def tsL8_08_3 : List (L8 × Int) :=
  [(⟨2, 0, 0, 0, 1, 1, 0, 0⟩, 12), (⟨0, 2, 0, 0, 1, 1, 0, 0⟩, 12),
    (⟨0, 0, 2, 0, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 2, 1, 1, 0, 0⟩, 12)]

private def groups_08_4 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 0, 2, 0], [1, 0, 1, 0, 2, 0], [0, 1, 1, 0, 2, 0], [1, 0, 0, 1, 2, 0],
      [0, 1, 0, 1, 2, 0], [0, 0, 1, 1, 2, 0], [1, 1, 0, 0, 0, 2], [1, 0, 1, 0, 0, 2],
      [0, 1, 1, 0, 0, 2], [1, 0, 0, 1, 0, 2], [0, 1, 0, 1, 0, 2], [0, 0, 1, 1, 0, 2]])
]

private def tsL8_08_4 : List (L8 × Int) :=
  [(⟨1, 1, 0, 0, 2, 0, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 0, 0, 0⟩, 4), (⟨0, 1, 1, 0, 2, 0, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 2, 0, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 0, 2, 0, 0⟩, 4), (⟨0, 1, 1, 0, 0, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 0, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 0, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 2, 0, 0⟩, 4)]

private def groups_08_5 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 1, 0], [1, 2, 0, 0, 1, 0], [2, 0, 1, 0, 1, 0], [0, 2, 1, 0, 1, 0],
      [1, 0, 2, 0, 1, 0], [0, 1, 2, 0, 1, 0], [2, 0, 0, 1, 1, 0], [0, 2, 0, 1, 1, 0],
      [0, 0, 2, 1, 1, 0], [1, 0, 0, 2, 1, 0], [0, 1, 0, 2, 1, 0], [0, 0, 1, 2, 1, 0],
      [2, 1, 0, 0, 0, 1], [1, 2, 0, 0, 0, 1], [2, 0, 1, 0, 0, 1], [0, 2, 1, 0, 0, 1],
      [1, 0, 2, 0, 0, 1], [0, 1, 2, 0, 0, 1], [2, 0, 0, 1, 0, 1], [0, 2, 0, 1, 0, 1],
      [0, 0, 2, 1, 0, 1], [1, 0, 0, 2, 0, 1], [0, 1, 0, 2, 0, 1], [0, 0, 1, 2, 0, 1]])
]

private def tsL8_08_5 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 1, 0, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 0, 0, 0⟩, 2), (⟨2, 0, 1, 0, 1, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 1, 0, 0, 0⟩, 2), (⟨1, 0, 2, 0, 1, 0, 0, 0⟩, 2), (⟨0, 1, 2, 0, 1, 0, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 1, 0, 0, 0⟩, 2), (⟨0, 2, 0, 1, 1, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 0, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 0, 1, 0, 0⟩, 2), (⟨2, 0, 1, 0, 0, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 0, 1, 0, 0⟩, 2), (⟨1, 0, 2, 0, 0, 1, 0, 0⟩, 2), (⟨0, 1, 2, 0, 0, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 0, 1, 0, 0⟩, 2), (⟨0, 2, 0, 1, 0, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 1, 0, 0⟩, 2)]

private def groups_08_6 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 1, 0, 0, 0], [1, 2, 1, 0, 0, 0], [1, 1, 2, 0, 0, 0], [2, 1, 0, 1, 0, 0],
      [1, 2, 0, 1, 0, 0], [2, 0, 1, 1, 0, 0], [0, 2, 1, 1, 0, 0], [1, 0, 2, 1, 0, 0],
      [0, 1, 2, 1, 0, 0], [1, 1, 0, 2, 0, 0], [1, 0, 1, 2, 0, 0], [0, 1, 1, 2, 0, 0]])
]

private def tsL8_08_6 : List (L8 × Int) :=
  [(⟨2, 1, 1, 0, 0, 0, 0, 0⟩, 4), (⟨1, 2, 1, 0, 0, 0, 0, 0⟩, 4), (⟨1, 1, 2, 0, 0, 0, 0, 0⟩, 4),
    (⟨2, 1, 0, 1, 0, 0, 0, 0⟩, 4), (⟨1, 2, 0, 1, 0, 0, 0, 0⟩, 4), (⟨2, 0, 1, 1, 0, 0, 0, 0⟩, 4),
    (⟨0, 2, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 0, 2, 1, 0, 0, 0, 0⟩, 4), (⟨0, 1, 2, 1, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 0, 0, 0, 0⟩, 4), (⟨1, 0, 1, 2, 0, 0, 0, 0⟩, 4), (⟨0, 1, 1, 2, 0, 0, 0, 0⟩, 4)]

private def groups_08_7 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 0, 3, 1], [0, 1, 0, 0, 3, 1], [0, 0, 1, 0, 3, 1], [0, 0, 0, 1, 3, 1],
      [1, 0, 0, 0, 1, 3], [0, 1, 0, 0, 1, 3], [0, 0, 1, 0, 1, 3], [0, 0, 0, 1, 1, 3]])
]

private def tsL8_08_7 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 3, 1, 0, 0⟩, 6), (⟨0, 1, 0, 0, 3, 1, 0, 0⟩, 6), (⟨0, 0, 1, 0, 3, 1, 0, 0⟩, 6),
    (⟨0, 0, 0, 1, 3, 1, 0, 0⟩, 6), (⟨1, 0, 0, 0, 1, 3, 0, 0⟩, 6), (⟨0, 1, 0, 0, 1, 3, 0, 0⟩, 6),
    (⟨0, 0, 1, 0, 1, 3, 0, 0⟩, 6), (⟨0, 0, 0, 1, 1, 3, 0, 0⟩, 6)]

private def groups_08_8 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 0, 1, 1], [0, 3, 0, 0, 1, 1], [0, 0, 3, 0, 1, 1], [0, 0, 0, 3, 1, 1]])
]

private def tsL8_08_8 : List (L8 × Int) :=
  [(⟨3, 0, 0, 0, 1, 1, 0, 0⟩, 12), (⟨0, 3, 0, 0, 1, 1, 0, 0⟩, 12),
    (⟨0, 0, 3, 0, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 3, 1, 1, 0, 0⟩, 12)]

private def groups_08_9 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 0, 3, 0], [1, 0, 1, 0, 3, 0], [0, 1, 1, 0, 3, 0], [1, 0, 0, 1, 3, 0],
      [0, 1, 0, 1, 3, 0], [0, 0, 1, 1, 3, 0], [1, 1, 0, 0, 0, 3], [1, 0, 1, 0, 0, 3],
      [0, 1, 1, 0, 0, 3], [1, 0, 0, 1, 0, 3], [0, 1, 0, 1, 0, 3], [0, 0, 1, 1, 0, 3]])
]

private def tsL8_08_9 : List (L8 × Int) :=
  [(⟨1, 1, 0, 0, 3, 0, 0, 0⟩, 4), (⟨1, 0, 1, 0, 3, 0, 0, 0⟩, 4), (⟨0, 1, 1, 0, 3, 0, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 3, 0, 0, 0⟩, 4), (⟨0, 1, 0, 1, 3, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 3, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 3, 0, 0⟩, 4), (⟨1, 0, 1, 0, 0, 3, 0, 0⟩, 4), (⟨0, 1, 1, 0, 0, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 0, 3, 0, 0⟩, 4), (⟨0, 1, 0, 1, 0, 3, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 3, 0, 0⟩, 4)]

private def groups_08_10 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 0, 1, 0], [1, 3, 0, 0, 1, 0], [3, 0, 1, 0, 1, 0], [0, 3, 1, 0, 1, 0],
      [1, 0, 3, 0, 1, 0], [0, 1, 3, 0, 1, 0], [3, 0, 0, 1, 1, 0], [0, 3, 0, 1, 1, 0],
      [0, 0, 3, 1, 1, 0], [1, 0, 0, 3, 1, 0], [0, 1, 0, 3, 1, 0], [0, 0, 1, 3, 1, 0],
      [3, 1, 0, 0, 0, 1], [1, 3, 0, 0, 0, 1], [3, 0, 1, 0, 0, 1], [0, 3, 1, 0, 0, 1],
      [1, 0, 3, 0, 0, 1], [0, 1, 3, 0, 0, 1], [3, 0, 0, 1, 0, 1], [0, 3, 0, 1, 0, 1],
      [0, 0, 3, 1, 0, 1], [1, 0, 0, 3, 0, 1], [0, 1, 0, 3, 0, 1], [0, 0, 1, 3, 0, 1]])
]

private def tsL8_08_10 : List (L8 × Int) :=
  [(⟨3, 1, 0, 0, 1, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 1, 0, 0, 0⟩, 2), (⟨3, 0, 1, 0, 1, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 1, 0, 0, 0⟩, 2), (⟨1, 0, 3, 0, 1, 0, 0, 0⟩, 2), (⟨0, 1, 3, 0, 1, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 1, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 1, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 1, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 1, 0, 0⟩, 2), (⟨3, 0, 1, 0, 0, 1, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 0, 1, 0, 0⟩, 2), (⟨1, 0, 3, 0, 0, 1, 0, 0⟩, 2), (⟨0, 1, 3, 0, 0, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 1, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 1, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 1, 0, 0⟩, 2)]

private def groups_08_11 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 1, 0, 0, 0], [1, 3, 1, 0, 0, 0], [1, 1, 3, 0, 0, 0], [3, 1, 0, 1, 0, 0],
      [1, 3, 0, 1, 0, 0], [3, 0, 1, 1, 0, 0], [0, 3, 1, 1, 0, 0], [1, 0, 3, 1, 0, 0],
      [0, 1, 3, 1, 0, 0], [1, 1, 0, 3, 0, 0], [1, 0, 1, 3, 0, 0], [0, 1, 1, 3, 0, 0]])
]

private def tsL8_08_11 : List (L8 × Int) :=
  [(⟨3, 1, 1, 0, 0, 0, 0, 0⟩, 4), (⟨1, 3, 1, 0, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 0, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 1, 0, 0, 0, 0⟩, 4), (⟨1, 3, 0, 1, 0, 0, 0, 0⟩, 4), (⟨3, 0, 1, 1, 0, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 0, 3, 1, 0, 0, 0, 0⟩, 4), (⟨0, 1, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 3, 0, 0, 0, 0⟩, 4), (⟨1, 0, 1, 3, 0, 0, 0, 0⟩, 4), (⟨0, 1, 1, 3, 0, 0, 0, 0⟩, 4)]

private def groups_08_12 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 0, 3, 2], [0, 1, 0, 0, 3, 2], [0, 0, 1, 0, 3, 2], [0, 0, 0, 1, 3, 2],
      [1, 0, 0, 0, 2, 3], [0, 1, 0, 0, 2, 3], [0, 0, 1, 0, 2, 3], [0, 0, 0, 1, 2, 3]])
]

private def tsL8_08_12 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 3, 2, 0, 0⟩, 6), (⟨0, 1, 0, 0, 3, 2, 0, 0⟩, 6), (⟨0, 0, 1, 0, 3, 2, 0, 0⟩, 6),
    (⟨0, 0, 0, 1, 3, 2, 0, 0⟩, 6), (⟨1, 0, 0, 0, 2, 3, 0, 0⟩, 6), (⟨0, 1, 0, 0, 2, 3, 0, 0⟩, 6),
    (⟨0, 0, 1, 0, 2, 3, 0, 0⟩, 6), (⟨0, 0, 0, 1, 2, 3, 0, 0⟩, 6)]

private def groups_08_13 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 0, 2, 1], [0, 3, 0, 0, 2, 1], [0, 0, 3, 0, 2, 1], [0, 0, 0, 3, 2, 1],
      [3, 0, 0, 0, 1, 2], [0, 3, 0, 0, 1, 2], [0, 0, 3, 0, 1, 2], [0, 0, 0, 3, 1, 2]])
]

private def tsL8_08_13 : List (L8 × Int) :=
  [(⟨3, 0, 0, 0, 2, 1, 0, 0⟩, 6), (⟨0, 3, 0, 0, 2, 1, 0, 0⟩, 6), (⟨0, 0, 3, 0, 2, 1, 0, 0⟩, 6),
    (⟨0, 0, 0, 3, 2, 1, 0, 0⟩, 6), (⟨3, 0, 0, 0, 1, 2, 0, 0⟩, 6), (⟨0, 3, 0, 0, 1, 2, 0, 0⟩, 6),
    (⟨0, 0, 3, 0, 1, 2, 0, 0⟩, 6), (⟨0, 0, 0, 3, 1, 2, 0, 0⟩, 6)]

private def groups_08_14 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 3, 0], [1, 2, 0, 0, 3, 0], [2, 0, 1, 0, 3, 0], [0, 2, 1, 0, 3, 0],
      [1, 0, 2, 0, 3, 0], [0, 1, 2, 0, 3, 0], [2, 0, 0, 1, 3, 0], [0, 2, 0, 1, 3, 0],
      [0, 0, 2, 1, 3, 0], [1, 0, 0, 2, 3, 0], [0, 1, 0, 2, 3, 0], [0, 0, 1, 2, 3, 0],
      [2, 1, 0, 0, 0, 3], [1, 2, 0, 0, 0, 3], [2, 0, 1, 0, 0, 3], [0, 2, 1, 0, 0, 3],
      [1, 0, 2, 0, 0, 3], [0, 1, 2, 0, 0, 3], [2, 0, 0, 1, 0, 3], [0, 2, 0, 1, 0, 3],
      [0, 0, 2, 1, 0, 3], [1, 0, 0, 2, 0, 3], [0, 1, 0, 2, 0, 3], [0, 0, 1, 2, 0, 3]])
]

private def tsL8_08_14 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 3, 0, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 0, 0, 0⟩, 2), (⟨2, 0, 1, 0, 3, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 3, 0, 0, 0⟩, 2), (⟨1, 0, 2, 0, 3, 0, 0, 0⟩, 2), (⟨0, 1, 2, 0, 3, 0, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 3, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 0, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 0, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 0, 3, 0, 0⟩, 2), (⟨2, 0, 1, 0, 0, 3, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 0, 3, 0, 0⟩, 2), (⟨1, 0, 2, 0, 0, 3, 0, 0⟩, 2), (⟨0, 1, 2, 0, 0, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 0, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 3, 0, 0⟩, 2)]

private def groups_08_15 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 0, 2, 0], [1, 3, 0, 0, 2, 0], [3, 0, 1, 0, 2, 0], [0, 3, 1, 0, 2, 0],
      [1, 0, 3, 0, 2, 0], [0, 1, 3, 0, 2, 0], [3, 0, 0, 1, 2, 0], [0, 3, 0, 1, 2, 0],
      [0, 0, 3, 1, 2, 0], [1, 0, 0, 3, 2, 0], [0, 1, 0, 3, 2, 0], [0, 0, 1, 3, 2, 0],
      [3, 1, 0, 0, 0, 2], [1, 3, 0, 0, 0, 2], [3, 0, 1, 0, 0, 2], [0, 3, 1, 0, 0, 2],
      [1, 0, 3, 0, 0, 2], [0, 1, 3, 0, 0, 2], [3, 0, 0, 1, 0, 2], [0, 3, 0, 1, 0, 2],
      [0, 0, 3, 1, 0, 2], [1, 0, 0, 3, 0, 2], [0, 1, 0, 3, 0, 2], [0, 0, 1, 3, 0, 2]])
]

private def tsL8_08_15 : List (L8 × Int) :=
  [(⟨3, 1, 0, 0, 2, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 2, 0, 0, 0⟩, 2), (⟨3, 0, 1, 0, 2, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 2, 0, 0, 0⟩, 2), (⟨1, 0, 3, 0, 2, 0, 0, 0⟩, 2), (⟨0, 1, 3, 0, 2, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 2, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 2, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 2, 0, 0⟩, 2), (⟨3, 0, 1, 0, 0, 2, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 0, 2, 0, 0⟩, 2), (⟨1, 0, 3, 0, 0, 2, 0, 0⟩, 2), (⟨0, 1, 3, 0, 0, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 2, 0, 0⟩, 2)]

private def groups_08_16 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 0, 0, 0], [2, 3, 1, 0, 0, 0], [3, 1, 2, 0, 0, 0], [1, 3, 2, 0, 0, 0],
      [2, 1, 3, 0, 0, 0], [1, 2, 3, 0, 0, 0], [3, 2, 0, 1, 0, 0], [2, 3, 0, 1, 0, 0],
      [3, 0, 2, 1, 0, 0], [0, 3, 2, 1, 0, 0], [2, 0, 3, 1, 0, 0], [0, 2, 3, 1, 0, 0],
      [3, 1, 0, 2, 0, 0], [1, 3, 0, 2, 0, 0], [3, 0, 1, 2, 0, 0], [0, 3, 1, 2, 0, 0],
      [1, 0, 3, 2, 0, 0], [0, 1, 3, 2, 0, 0], [2, 1, 0, 3, 0, 0], [1, 2, 0, 3, 0, 0],
      [2, 0, 1, 3, 0, 0], [0, 2, 1, 3, 0, 0], [1, 0, 2, 3, 0, 0], [0, 1, 2, 3, 0, 0]])
]

private def tsL8_08_16 : List (L8 × Int) :=
  [(⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 2), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 2), (⟨3, 1, 2, 0, 0, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 2), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 2), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 2), (⟨2, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 2, 3, 1, 0, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 2, 0, 0, 0, 0⟩, 2), (⟨1, 3, 0, 2, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 2), (⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, 2), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 2), (⟨2, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 3, 0, 0, 0, 0⟩, 2), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 2), (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 2)]

private def groups_08_17 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 0, 3, 3], [0, 1, 0, 0, 3, 3], [0, 0, 1, 0, 3, 3], [0, 0, 0, 1, 3, 3]])
]

private def tsL8_08_17 : List (L8 × Int) :=
  [(⟨1, 0, 0, 0, 3, 3, 0, 0⟩, 12), (⟨0, 1, 0, 0, 3, 3, 0, 0⟩, 12),
    (⟨0, 0, 1, 0, 3, 3, 0, 0⟩, 12), (⟨0, 0, 0, 1, 3, 3, 0, 0⟩, 12)]

private def groups_08_18 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 0, 3, 1], [0, 3, 0, 0, 3, 1], [0, 0, 3, 0, 3, 1], [0, 0, 0, 3, 3, 1],
      [3, 0, 0, 0, 1, 3], [0, 3, 0, 0, 1, 3], [0, 0, 3, 0, 1, 3], [0, 0, 0, 3, 1, 3]])
]

private def tsL8_08_18 : List (L8 × Int) :=
  [(⟨3, 0, 0, 0, 3, 1, 0, 0⟩, 6), (⟨0, 3, 0, 0, 3, 1, 0, 0⟩, 6), (⟨0, 0, 3, 0, 3, 1, 0, 0⟩, 6),
    (⟨0, 0, 0, 3, 3, 1, 0, 0⟩, 6), (⟨3, 0, 0, 0, 1, 3, 0, 0⟩, 6), (⟨0, 3, 0, 0, 1, 3, 0, 0⟩, 6),
    (⟨0, 0, 3, 0, 1, 3, 0, 0⟩, 6), (⟨0, 0, 0, 3, 1, 3, 0, 0⟩, 6)]

private def groups_08_19 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 0, 3, 0], [1, 3, 0, 0, 3, 0], [3, 0, 1, 0, 3, 0], [0, 3, 1, 0, 3, 0],
      [1, 0, 3, 0, 3, 0], [0, 1, 3, 0, 3, 0], [3, 0, 0, 1, 3, 0], [0, 3, 0, 1, 3, 0],
      [0, 0, 3, 1, 3, 0], [1, 0, 0, 3, 3, 0], [0, 1, 0, 3, 3, 0], [0, 0, 1, 3, 3, 0],
      [3, 1, 0, 0, 0, 3], [1, 3, 0, 0, 0, 3], [3, 0, 1, 0, 0, 3], [0, 3, 1, 0, 0, 3],
      [1, 0, 3, 0, 0, 3], [0, 1, 3, 0, 0, 3], [3, 0, 0, 1, 0, 3], [0, 3, 0, 1, 0, 3],
      [0, 0, 3, 1, 0, 3], [1, 0, 0, 3, 0, 3], [0, 1, 0, 3, 0, 3], [0, 0, 1, 3, 0, 3]])
]

private def tsL8_08_19 : List (L8 × Int) :=
  [(⟨3, 1, 0, 0, 3, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 3, 0, 0, 0⟩, 2), (⟨3, 0, 1, 0, 3, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 3, 0, 0, 0⟩, 2), (⟨1, 0, 3, 0, 3, 0, 0, 0⟩, 2), (⟨0, 1, 3, 0, 3, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 3, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 3, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 3, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 3, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 3, 0, 0⟩, 2), (⟨3, 0, 1, 0, 0, 3, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 0, 3, 0, 0⟩, 2), (⟨1, 0, 3, 0, 0, 3, 0, 0⟩, 2), (⟨0, 1, 3, 0, 0, 3, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 3, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 3, 0, 0⟩, 2)]

private def groups_08_20 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 3, 0, 0, 1, 0], [3, 0, 3, 0, 1, 0], [0, 3, 3, 0, 1, 0], [3, 0, 0, 3, 1, 0],
      [0, 3, 0, 3, 1, 0], [0, 0, 3, 3, 1, 0], [3, 3, 0, 0, 0, 1], [3, 0, 3, 0, 0, 1],
      [0, 3, 3, 0, 0, 1], [3, 0, 0, 3, 0, 1], [0, 3, 0, 3, 0, 1], [0, 0, 3, 3, 0, 1]])
]

private def tsL8_08_20 : List (L8 × Int) :=
  [(⟨3, 3, 0, 0, 1, 0, 0, 0⟩, 4), (⟨3, 0, 3, 0, 1, 0, 0, 0⟩, 4), (⟨0, 3, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 0, 0, 3, 1, 0, 0, 0⟩, 4), (⟨0, 3, 0, 3, 1, 0, 0, 0⟩, 4), (⟨0, 0, 3, 3, 1, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 0, 0, 1, 0, 0⟩, 4), (⟨3, 0, 3, 0, 0, 1, 0, 0⟩, 4), (⟨0, 3, 3, 0, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 3, 0, 1, 0, 0⟩, 4), (⟨0, 3, 0, 3, 0, 1, 0, 0⟩, 4), (⟨0, 0, 3, 3, 0, 1, 0, 0⟩, 4)]

private def groups_08_21 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 3, 1, 0, 0, 0], [3, 1, 3, 0, 0, 0], [1, 3, 3, 0, 0, 0], [3, 3, 0, 1, 0, 0],
      [3, 0, 3, 1, 0, 0], [0, 3, 3, 1, 0, 0], [3, 1, 0, 3, 0, 0], [1, 3, 0, 3, 0, 0],
      [3, 0, 1, 3, 0, 0], [0, 3, 1, 3, 0, 0], [1, 0, 3, 3, 0, 0], [0, 1, 3, 3, 0, 0]])
]

private def tsL8_08_21 : List (L8 × Int) :=
  [(⟨3, 3, 1, 0, 0, 0, 0, 0⟩, 4), (⟨3, 1, 3, 0, 0, 0, 0, 0⟩, 4), (⟨1, 3, 3, 0, 0, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 1, 0, 0, 0, 0⟩, 4), (⟨3, 0, 3, 1, 0, 0, 0, 0⟩, 4), (⟨0, 3, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 1, 0, 3, 0, 0, 0, 0⟩, 4), (⟨1, 3, 0, 3, 0, 0, 0, 0⟩, 4), (⟨3, 0, 1, 3, 0, 0, 0, 0⟩, 4),
    (⟨0, 3, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 0, 3, 3, 0, 0, 0, 0⟩, 4), (⟨0, 1, 3, 3, 0, 0, 0, 0⟩, 4)]

private def groups_08_22 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 0, 2, 2], [1, 0, 1, 0, 2, 2], [0, 1, 1, 0, 2, 2], [1, 0, 0, 1, 2, 2],
      [0, 1, 0, 1, 2, 2], [0, 0, 1, 1, 2, 2]])
]

private def tsL8_08_22 : List (L8 × Int) :=
  [(⟨1, 1, 0, 0, 2, 2, 0, 0⟩, 8), (⟨1, 0, 1, 0, 2, 2, 0, 0⟩, 8), (⟨0, 1, 1, 0, 2, 2, 0, 0⟩, 8),
    (⟨1, 0, 0, 1, 2, 2, 0, 0⟩, 8), (⟨0, 1, 0, 1, 2, 2, 0, 0⟩, 8), (⟨0, 0, 1, 1, 2, 2, 0, 0⟩, 8)]

private def groups_08_23 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 2, 1], [1, 2, 0, 0, 2, 1], [2, 0, 1, 0, 2, 1], [0, 2, 1, 0, 2, 1],
      [1, 0, 2, 0, 2, 1], [0, 1, 2, 0, 2, 1], [2, 0, 0, 1, 2, 1], [0, 2, 0, 1, 2, 1],
      [0, 0, 2, 1, 2, 1], [1, 0, 0, 2, 2, 1], [0, 1, 0, 2, 2, 1], [0, 0, 1, 2, 2, 1],
      [2, 1, 0, 0, 1, 2], [1, 2, 0, 0, 1, 2], [2, 0, 1, 0, 1, 2], [0, 2, 1, 0, 1, 2],
      [1, 0, 2, 0, 1, 2], [0, 1, 2, 0, 1, 2], [2, 0, 0, 1, 1, 2], [0, 2, 0, 1, 1, 2],
      [0, 0, 2, 1, 1, 2], [1, 0, 0, 2, 1, 2], [0, 1, 0, 2, 1, 2], [0, 0, 1, 2, 1, 2]])
]

private def tsL8_08_23 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 2, 1, 0, 0⟩, 2), (⟨2, 0, 1, 0, 2, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 2, 1, 0, 0⟩, 2), (⟨1, 0, 2, 0, 2, 1, 0, 0⟩, 2), (⟨0, 1, 2, 0, 2, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 2, 1, 0, 0⟩, 2), (⟨0, 2, 0, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 2, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 2, 0, 0⟩, 2), (⟨2, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 1, 2, 0, 0⟩, 2), (⟨1, 0, 2, 0, 1, 2, 0, 0⟩, 2), (⟨0, 1, 2, 0, 1, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 1, 2, 0, 0⟩, 2), (⟨0, 2, 0, 1, 1, 2, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 2, 0, 0⟩, 2)]

private def groups_08_24 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 1, 0, 2, 0], [1, 2, 1, 0, 2, 0], [1, 1, 2, 0, 2, 0], [2, 1, 0, 1, 2, 0],
      [1, 2, 0, 1, 2, 0], [2, 0, 1, 1, 2, 0], [0, 2, 1, 1, 2, 0], [1, 0, 2, 1, 2, 0],
      [0, 1, 2, 1, 2, 0], [1, 1, 0, 2, 2, 0], [1, 0, 1, 2, 2, 0], [0, 1, 1, 2, 2, 0],
      [2, 1, 1, 0, 0, 2], [1, 2, 1, 0, 0, 2], [1, 1, 2, 0, 0, 2], [2, 1, 0, 1, 0, 2],
      [1, 2, 0, 1, 0, 2], [2, 0, 1, 1, 0, 2], [0, 2, 1, 1, 0, 2], [1, 0, 2, 1, 0, 2],
      [0, 1, 2, 1, 0, 2], [1, 1, 0, 2, 0, 2], [1, 0, 1, 2, 0, 2], [0, 1, 1, 2, 0, 2]])
]

private def tsL8_08_24 : List (L8 × Int) :=
  [(⟨2, 1, 1, 0, 2, 0, 0, 0⟩, 2), (⟨1, 2, 1, 0, 2, 0, 0, 0⟩, 2), (⟨1, 1, 2, 0, 2, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 2, 0, 0, 0⟩, 2), (⟨1, 2, 0, 1, 2, 0, 0, 0⟩, 2), (⟨2, 0, 1, 1, 2, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 1, 2, 0, 0, 0⟩, 2), (⟨1, 0, 2, 1, 2, 0, 0, 0⟩, 2), (⟨0, 1, 2, 1, 2, 0, 0, 0⟩, 2),
    (⟨1, 1, 0, 2, 2, 0, 0, 0⟩, 2), (⟨1, 0, 1, 2, 2, 0, 0, 0⟩, 2), (⟨0, 1, 1, 2, 2, 0, 0, 0⟩, 2),
    (⟨2, 1, 1, 0, 0, 2, 0, 0⟩, 2), (⟨1, 2, 1, 0, 0, 2, 0, 0⟩, 2), (⟨1, 1, 2, 0, 0, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 0, 2, 0, 0⟩, 2), (⟨1, 2, 0, 1, 0, 2, 0, 0⟩, 2), (⟨2, 0, 1, 1, 0, 2, 0, 0⟩, 2),
    (⟨0, 2, 1, 1, 0, 2, 0, 0⟩, 2), (⟨1, 0, 2, 1, 0, 2, 0, 0⟩, 2), (⟨0, 1, 2, 1, 0, 2, 0, 0⟩, 2),
    (⟨1, 1, 0, 2, 0, 2, 0, 0⟩, 2), (⟨1, 0, 1, 2, 0, 2, 0, 0⟩, 2), (⟨0, 1, 1, 2, 0, 2, 0, 0⟩, 2)]

private def groups_08_25 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 2, 1, 1, 0, 0], [2, 1, 2, 1, 0, 0], [1, 2, 2, 1, 0, 0], [2, 1, 1, 2, 0, 0],
      [1, 2, 1, 2, 0, 0], [1, 1, 2, 2, 0, 0]])
]

private def tsL8_08_25 : List (L8 × Int) :=
  [(⟨2, 2, 1, 1, 0, 0, 0, 0⟩, 8), (⟨2, 1, 2, 1, 0, 0, 0, 0⟩, 8), (⟨1, 2, 2, 1, 0, 0, 0, 0⟩, 8),
    (⟨2, 1, 1, 2, 0, 0, 0, 0⟩, 8), (⟨1, 2, 1, 2, 0, 0, 0, 0⟩, 8), (⟨1, 1, 2, 2, 0, 0, 0, 0⟩, 8)]

private def groups_08_26 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 0, 3, 2], [1, 0, 1, 0, 3, 2], [0, 1, 1, 0, 3, 2], [1, 0, 0, 1, 3, 2],
      [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2], [1, 1, 0, 0, 2, 3], [1, 0, 1, 0, 2, 3],
      [0, 1, 1, 0, 2, 3], [1, 0, 0, 1, 2, 3], [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]])
]

private def tsL8_08_26 : List (L8 × Int) :=
  [(⟨1, 1, 0, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 3, 2, 0, 0⟩, 4), (⟨0, 1, 1, 0, 3, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 3, 0, 0⟩, 4), (⟨0, 1, 1, 0, 2, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 4)]

private def groups_08_27 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1],
      [1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [0, 0, 2, 1, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1],
      [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3], [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3],
      [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3],
      [0, 0, 2, 1, 1, 3], [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3]])
]

private def tsL8_08_27 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 2), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 2), (⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 2), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 2), (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 2), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 2), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2)]

private def groups_08_28 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1], [3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1],
      [1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1], [3, 0, 0, 1, 2, 1], [0, 3, 0, 1, 2, 1],
      [0, 0, 3, 1, 2, 1], [1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1],
      [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2], [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2],
      [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2], [3, 0, 0, 1, 1, 2], [0, 3, 0, 1, 1, 2],
      [0, 0, 3, 1, 1, 2], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2], [0, 0, 1, 3, 1, 2]])
]

private def tsL8_08_28 : List (L8 × Int) :=
  [(⟨3, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, 2), (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, 2), (⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 2), (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, 2), (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, 2), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 2), (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 1, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 1, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2)]

private def groups_08_29 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1], [3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1],
      [2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1],
      [0, 0, 3, 2, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1], [0, 0, 2, 3, 1, 1]])
]

private def tsL8_08_29 : List (L8 × Int) :=
  [(⟨3, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, 4), (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, 4), (⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 4), (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4)]

private def groups_08_30 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0],
      [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 0, 2, 1, 1, 0], [0, 3, 2, 1, 1, 0], [2, 0, 3, 1, 1, 0], [0, 2, 3, 1, 1, 0],
      [3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0],
      [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1],
      [3, 0, 2, 1, 0, 1], [0, 3, 2, 1, 0, 1], [2, 0, 3, 1, 0, 1], [0, 2, 3, 1, 0, 1],
      [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1],
      [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1]])
]

private def tsL8_08_30 : List (L8 × Int) :=
  [(⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 1), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 1), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 1), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 1, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 1, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 1, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 1), (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 1), (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 0, 1, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 1, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 1, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1)]

private def groups_08_31 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 3, 3], [1, 2, 0, 0, 3, 3], [2, 0, 1, 0, 3, 3], [0, 2, 1, 0, 3, 3],
      [1, 0, 2, 0, 3, 3], [0, 1, 2, 0, 3, 3], [2, 0, 0, 1, 3, 3], [0, 2, 0, 1, 3, 3],
      [0, 0, 2, 1, 3, 3], [1, 0, 0, 2, 3, 3], [0, 1, 0, 2, 3, 3], [0, 0, 1, 2, 3, 3]])
]

private def tsL8_08_31 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 3, 3, 0, 0⟩, 4), (⟨1, 2, 0, 0, 3, 3, 0, 0⟩, 4), (⟨2, 0, 1, 0, 3, 3, 0, 0⟩, 4),
    (⟨0, 2, 1, 0, 3, 3, 0, 0⟩, 4), (⟨1, 0, 2, 0, 3, 3, 0, 0⟩, 4), (⟨0, 1, 2, 0, 3, 3, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 3, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 3, 0, 0⟩, 4), (⟨0, 0, 2, 1, 3, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 2, 3, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 3, 0, 0⟩, 4), (⟨0, 0, 1, 2, 3, 3, 0, 0⟩, 4)]

private def groups_08_32 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 0, 3, 2], [1, 3, 0, 0, 3, 2], [3, 0, 1, 0, 3, 2], [0, 3, 1, 0, 3, 2],
      [1, 0, 3, 0, 3, 2], [0, 1, 3, 0, 3, 2], [3, 0, 0, 1, 3, 2], [0, 3, 0, 1, 3, 2],
      [0, 0, 3, 1, 3, 2], [1, 0, 0, 3, 3, 2], [0, 1, 0, 3, 3, 2], [0, 0, 1, 3, 3, 2],
      [3, 1, 0, 0, 2, 3], [1, 3, 0, 0, 2, 3], [3, 0, 1, 0, 2, 3], [0, 3, 1, 0, 2, 3],
      [1, 0, 3, 0, 2, 3], [0, 1, 3, 0, 2, 3], [3, 0, 0, 1, 2, 3], [0, 3, 0, 1, 2, 3],
      [0, 0, 3, 1, 2, 3], [1, 0, 0, 3, 2, 3], [0, 1, 0, 3, 2, 3], [0, 0, 1, 3, 2, 3]])
]

private def tsL8_08_32 : List (L8 × Int) :=
  [(⟨3, 1, 0, 0, 3, 2, 0, 0⟩, 2), (⟨1, 3, 0, 0, 3, 2, 0, 0⟩, 2), (⟨3, 0, 1, 0, 3, 2, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 3, 2, 0, 0⟩, 2), (⟨1, 0, 3, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 3, 0, 3, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 3, 2, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 2, 3, 0, 0⟩, 2), (⟨1, 3, 0, 0, 2, 3, 0, 0⟩, 2), (⟨3, 0, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 2, 3, 0, 0⟩, 2), (⟨1, 0, 3, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 3, 0, 2, 3, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 3, 0, 0⟩, 2)]

private def groups_08_33 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 3, 0, 0, 2, 1], [3, 0, 3, 0, 2, 1], [0, 3, 3, 0, 2, 1], [3, 0, 0, 3, 2, 1],
      [0, 3, 0, 3, 2, 1], [0, 0, 3, 3, 2, 1], [3, 3, 0, 0, 1, 2], [3, 0, 3, 0, 1, 2],
      [0, 3, 3, 0, 1, 2], [3, 0, 0, 3, 1, 2], [0, 3, 0, 3, 1, 2], [0, 0, 3, 3, 1, 2]])
]

private def tsL8_08_33 : List (L8 × Int) :=
  [(⟨3, 3, 0, 0, 2, 1, 0, 0⟩, 4), (⟨3, 0, 3, 0, 2, 1, 0, 0⟩, 4), (⟨0, 3, 3, 0, 2, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 3, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 3, 2, 1, 0, 0⟩, 4), (⟨0, 0, 3, 3, 2, 1, 0, 0⟩, 4),
    (⟨3, 3, 0, 0, 1, 2, 0, 0⟩, 4), (⟨3, 0, 3, 0, 1, 2, 0, 0⟩, 4), (⟨0, 3, 3, 0, 1, 2, 0, 0⟩, 4),
    (⟨3, 0, 0, 3, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 3, 1, 2, 0, 0⟩, 4), (⟨0, 0, 3, 3, 1, 2, 0, 0⟩, 4)]

private def groups_08_34 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 0, 3, 0], [2, 3, 1, 0, 3, 0], [3, 1, 2, 0, 3, 0], [1, 3, 2, 0, 3, 0],
      [2, 1, 3, 0, 3, 0], [1, 2, 3, 0, 3, 0], [3, 2, 0, 1, 3, 0], [2, 3, 0, 1, 3, 0],
      [3, 0, 2, 1, 3, 0], [0, 3, 2, 1, 3, 0], [2, 0, 3, 1, 3, 0], [0, 2, 3, 1, 3, 0],
      [3, 1, 0, 2, 3, 0], [1, 3, 0, 2, 3, 0], [3, 0, 1, 2, 3, 0], [0, 3, 1, 2, 3, 0],
      [1, 0, 3, 2, 3, 0], [0, 1, 3, 2, 3, 0], [2, 1, 0, 3, 3, 0], [1, 2, 0, 3, 3, 0],
      [2, 0, 1, 3, 3, 0], [0, 2, 1, 3, 3, 0], [1, 0, 2, 3, 3, 0], [0, 1, 2, 3, 3, 0],
      [3, 2, 1, 0, 0, 3], [2, 3, 1, 0, 0, 3], [3, 1, 2, 0, 0, 3], [1, 3, 2, 0, 0, 3],
      [2, 1, 3, 0, 0, 3], [1, 2, 3, 0, 0, 3], [3, 2, 0, 1, 0, 3], [2, 3, 0, 1, 0, 3],
      [3, 0, 2, 1, 0, 3], [0, 3, 2, 1, 0, 3], [2, 0, 3, 1, 0, 3], [0, 2, 3, 1, 0, 3],
      [3, 1, 0, 2, 0, 3], [1, 3, 0, 2, 0, 3], [3, 0, 1, 2, 0, 3], [0, 3, 1, 2, 0, 3],
      [1, 0, 3, 2, 0, 3], [0, 1, 3, 2, 0, 3], [2, 1, 0, 3, 0, 3], [1, 2, 0, 3, 0, 3],
      [2, 0, 1, 3, 0, 3], [0, 2, 1, 3, 0, 3], [1, 0, 2, 3, 0, 3], [0, 1, 2, 3, 0, 3]])
]

private def tsL8_08_34 : List (L8 × Int) :=
  [(⟨3, 2, 1, 0, 3, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 3, 0, 0, 0⟩, 1), (⟨3, 1, 2, 0, 3, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 3, 0, 0, 0⟩, 1), (⟨2, 1, 3, 0, 3, 0, 0, 0⟩, 1), (⟨1, 2, 3, 0, 3, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 3, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 3, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 3, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 3, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 3, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 3, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 3, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 3, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 3, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 3, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 3, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 3, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 3, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 3, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 3, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 3, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 3, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 3, 0, 0⟩, 1), (⟨3, 1, 2, 0, 0, 3, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 0, 3, 0, 0⟩, 1), (⟨2, 1, 3, 0, 0, 3, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 3, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 3, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 3, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 3, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 0, 3, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 3, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 3, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 3, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 3, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 3, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 3, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 3, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 3, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 3, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 3, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 3, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 3, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 3, 0, 0⟩, 1)]

private def groups_08_35 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 0, 3, 2], [1, 0, 1, 0, 3, 2], [0, 1, 1, 0, 3, 2], [1, 0, 0, 1, 3, 2],
      [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2], [1, 1, 0, 0, 2, 3], [1, 0, 1, 0, 2, 3],
      [0, 1, 1, 0, 2, 3], [1, 0, 0, 1, 2, 3], [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]])
]

private def tsL8_08_35 : List (L8 × Int) :=
  [(⟨1, 1, 0, 0, 3, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 3, 2, 0, 0⟩, 4), (⟨0, 1, 1, 0, 3, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 2, 3, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 3, 0, 0⟩, 4), (⟨0, 1, 1, 0, 2, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 4)]

private def groups_08_36 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1],
      [1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [0, 0, 2, 1, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1],
      [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3], [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3],
      [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3],
      [0, 0, 2, 1, 1, 3], [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3]])
]

private def tsL8_08_36 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 2), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 2), (⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 2), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 2), (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 2), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 2), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2)]

private def groups_08_37 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1], [3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1],
      [2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1],
      [0, 0, 3, 2, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1], [0, 0, 2, 3, 1, 1]])
]

private def tsL8_08_37 : List (L8 × Int) :=
  [(⟨3, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, 4), (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, 4), (⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 4), (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4)]

private def groups_08_38 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0],
      [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 0, 2, 1, 1, 0], [0, 3, 2, 1, 1, 0], [2, 0, 3, 1, 1, 0], [0, 2, 3, 1, 1, 0],
      [3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0],
      [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1],
      [3, 0, 2, 1, 0, 1], [0, 3, 2, 1, 0, 1], [2, 0, 3, 1, 0, 1], [0, 2, 3, 1, 0, 1],
      [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1],
      [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1]])
]

private def tsL8_08_38 : List (L8 × Int) :=
  [(⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 1), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 1), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 1), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 1, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 1, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 1, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 1), (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 1), (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 0, 1, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 1, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 1, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1)]

private def groups_08_39 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 0, 3, 2], [1, 2, 0, 0, 3, 2], [2, 0, 1, 0, 3, 2], [0, 2, 1, 0, 3, 2],
      [1, 0, 2, 0, 3, 2], [0, 1, 2, 0, 3, 2], [2, 0, 0, 1, 3, 2], [0, 2, 0, 1, 3, 2],
      [0, 0, 2, 1, 3, 2], [1, 0, 0, 2, 3, 2], [0, 1, 0, 2, 3, 2], [0, 0, 1, 2, 3, 2],
      [2, 1, 0, 0, 2, 3], [1, 2, 0, 0, 2, 3], [2, 0, 1, 0, 2, 3], [0, 2, 1, 0, 2, 3],
      [1, 0, 2, 0, 2, 3], [0, 1, 2, 0, 2, 3], [2, 0, 0, 1, 2, 3], [0, 2, 0, 1, 2, 3],
      [0, 0, 2, 1, 2, 3], [1, 0, 0, 2, 2, 3], [0, 1, 0, 2, 2, 3], [0, 0, 1, 2, 2, 3]])
]

private def tsL8_08_39 : List (L8 × Int) :=
  [(⟨2, 1, 0, 0, 3, 2, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 2, 0, 0⟩, 2), (⟨2, 0, 1, 0, 3, 2, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 3, 2, 0, 0⟩, 2), (⟨1, 0, 2, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 2, 0, 3, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 2, 1, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 2, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 2, 3, 0, 0⟩, 2), (⟨2, 0, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 2, 3, 0, 0⟩, 2), (⟨1, 0, 2, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 2, 0, 2, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 2, 1, 2, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 2, 3, 0, 0⟩, 2)]

private def groups_08_40 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 0, 2, 2], [1, 3, 0, 0, 2, 2], [3, 0, 1, 0, 2, 2], [0, 3, 1, 0, 2, 2],
      [1, 0, 3, 0, 2, 2], [0, 1, 3, 0, 2, 2], [3, 0, 0, 1, 2, 2], [0, 3, 0, 1, 2, 2],
      [0, 0, 3, 1, 2, 2], [1, 0, 0, 3, 2, 2], [0, 1, 0, 3, 2, 2], [0, 0, 1, 3, 2, 2]])
]

private def tsL8_08_40 : List (L8 × Int) :=
  [(⟨3, 1, 0, 0, 2, 2, 0, 0⟩, 4), (⟨1, 3, 0, 0, 2, 2, 0, 0⟩, 4), (⟨3, 0, 1, 0, 2, 2, 0, 0⟩, 4),
    (⟨0, 3, 1, 0, 2, 2, 0, 0⟩, 4), (⟨1, 0, 3, 0, 2, 2, 0, 0⟩, 4), (⟨0, 1, 3, 0, 2, 2, 0, 0⟩, 4),
    (⟨3, 0, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 0, 3, 1, 2, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 3, 2, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 2, 0, 0⟩, 4), (⟨0, 0, 1, 3, 2, 2, 0, 0⟩, 4)]

private def groups_08_41 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 2, 0, 0, 3, 1], [2, 0, 2, 0, 3, 1], [0, 2, 2, 0, 3, 1], [2, 0, 0, 2, 3, 1],
      [0, 2, 0, 2, 3, 1], [0, 0, 2, 2, 3, 1], [2, 2, 0, 0, 1, 3], [2, 0, 2, 0, 1, 3],
      [0, 2, 2, 0, 1, 3], [2, 0, 0, 2, 1, 3], [0, 2, 0, 2, 1, 3], [0, 0, 2, 2, 1, 3]])
]

private def tsL8_08_41 : List (L8 × Int) :=
  [(⟨2, 2, 0, 0, 3, 1, 0, 0⟩, 4), (⟨2, 0, 2, 0, 3, 1, 0, 0⟩, 4), (⟨0, 2, 2, 0, 3, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 2, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 2, 3, 1, 0, 0⟩, 4), (⟨0, 0, 2, 2, 3, 1, 0, 0⟩, 4),
    (⟨2, 2, 0, 0, 1, 3, 0, 0⟩, 4), (⟨2, 0, 2, 0, 1, 3, 0, 0⟩, 4), (⟨0, 2, 2, 0, 1, 3, 0, 0⟩, 4),
    (⟨2, 0, 0, 2, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 2, 1, 3, 0, 0⟩, 4), (⟨0, 0, 2, 2, 1, 3, 0, 0⟩, 4)]

private def groups_08_42 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 0, 0, 2, 1], [2, 3, 0, 0, 2, 1], [3, 0, 2, 0, 2, 1], [0, 3, 2, 0, 2, 1],
      [2, 0, 3, 0, 2, 1], [0, 2, 3, 0, 2, 1], [3, 0, 0, 2, 2, 1], [0, 3, 0, 2, 2, 1],
      [0, 0, 3, 2, 2, 1], [2, 0, 0, 3, 2, 1], [0, 2, 0, 3, 2, 1], [0, 0, 2, 3, 2, 1],
      [3, 2, 0, 0, 1, 2], [2, 3, 0, 0, 1, 2], [3, 0, 2, 0, 1, 2], [0, 3, 2, 0, 1, 2],
      [2, 0, 3, 0, 1, 2], [0, 2, 3, 0, 1, 2], [3, 0, 0, 2, 1, 2], [0, 3, 0, 2, 1, 2],
      [0, 0, 3, 2, 1, 2], [2, 0, 0, 3, 1, 2], [0, 2, 0, 3, 1, 2], [0, 0, 2, 3, 1, 2]])
]

private def tsL8_08_42 : List (L8 × Int) :=
  [(⟨3, 2, 0, 0, 2, 1, 0, 0⟩, 2), (⟨2, 3, 0, 0, 2, 1, 0, 0⟩, 2), (⟨3, 0, 2, 0, 2, 1, 0, 0⟩, 2),
    (⟨0, 3, 2, 0, 2, 1, 0, 0⟩, 2), (⟨2, 0, 3, 0, 2, 1, 0, 0⟩, 2), (⟨0, 2, 3, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 2, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 2, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 3, 2, 1, 0, 0⟩, 2),
    (⟨3, 2, 0, 0, 1, 2, 0, 0⟩, 2), (⟨2, 3, 0, 0, 1, 2, 0, 0⟩, 2), (⟨3, 0, 2, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 3, 2, 0, 1, 2, 0, 0⟩, 2), (⟨2, 0, 3, 0, 1, 2, 0, 0⟩, 2), (⟨0, 2, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 2, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 2, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 2, 3, 1, 2, 0, 0⟩, 2)]

private def groups_08_43 : List (List (Fin outer_08.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 2, 1, 0, 2, 0], [2, 3, 1, 0, 2, 0], [3, 1, 2, 0, 2, 0], [1, 3, 2, 0, 2, 0],
      [2, 1, 3, 0, 2, 0], [1, 2, 3, 0, 2, 0], [3, 2, 0, 1, 2, 0], [2, 3, 0, 1, 2, 0],
      [3, 0, 2, 1, 2, 0], [0, 3, 2, 1, 2, 0], [2, 0, 3, 1, 2, 0], [0, 2, 3, 1, 2, 0],
      [3, 1, 0, 2, 2, 0], [1, 3, 0, 2, 2, 0], [3, 0, 1, 2, 2, 0], [0, 3, 1, 2, 2, 0],
      [1, 0, 3, 2, 2, 0], [0, 1, 3, 2, 2, 0], [2, 1, 0, 3, 2, 0], [1, 2, 0, 3, 2, 0],
      [2, 0, 1, 3, 2, 0], [0, 2, 1, 3, 2, 0], [1, 0, 2, 3, 2, 0], [0, 1, 2, 3, 2, 0],
      [3, 2, 1, 0, 0, 2], [2, 3, 1, 0, 0, 2], [3, 1, 2, 0, 0, 2], [1, 3, 2, 0, 0, 2],
      [2, 1, 3, 0, 0, 2], [1, 2, 3, 0, 0, 2], [3, 2, 0, 1, 0, 2], [2, 3, 0, 1, 0, 2],
      [3, 0, 2, 1, 0, 2], [0, 3, 2, 1, 0, 2], [2, 0, 3, 1, 0, 2], [0, 2, 3, 1, 0, 2],
      [3, 1, 0, 2, 0, 2], [1, 3, 0, 2, 0, 2], [3, 0, 1, 2, 0, 2], [0, 3, 1, 2, 0, 2],
      [1, 0, 3, 2, 0, 2], [0, 1, 3, 2, 0, 2], [2, 1, 0, 3, 0, 2], [1, 2, 0, 3, 0, 2],
      [2, 0, 1, 3, 0, 2], [0, 2, 1, 3, 0, 2], [1, 0, 2, 3, 0, 2], [0, 1, 2, 3, 0, 2]])
]

private def tsL8_08_43 : List (L8 × Int) :=
  [(⟨3, 2, 1, 0, 2, 0, 0, 0⟩, 1), (⟨2, 3, 1, 0, 2, 0, 0, 0⟩, 1), (⟨3, 1, 2, 0, 2, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 2, 0, 0, 0⟩, 1), (⟨2, 1, 3, 0, 2, 0, 0, 0⟩, 1), (⟨1, 2, 3, 0, 2, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 2, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 2, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 2, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 2, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 2, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 2, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 2, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 2, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 2, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 2, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 2, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 2, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 2, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 2, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 2, 0, 0⟩, 1), (⟨3, 1, 2, 0, 0, 2, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 0, 2, 0, 0⟩, 1), (⟨2, 1, 3, 0, 0, 2, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 2, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 0, 2, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 2, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 2, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 0, 2, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 2, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 2, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 2, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 2, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 2, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 2, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 2, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 2, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 2, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 2, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 2, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 2, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 2, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 2, 0, 0⟩, 1)]

private def groups_08 (i : Fin 44) : List (List (Fin outer_08.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_08_0
  | 1 => groups_08_1
  | 2 => groups_08_2
  | 3 => groups_08_3
  | 4 => groups_08_4
  | 5 => groups_08_5
  | 6 => groups_08_6
  | 7 => groups_08_7
  | 8 => groups_08_8
  | 9 => groups_08_9
  | 10 => groups_08_10
  | 11 => groups_08_11
  | 12 => groups_08_12
  | 13 => groups_08_13
  | 14 => groups_08_14
  | 15 => groups_08_15
  | 16 => groups_08_16
  | 17 => groups_08_17
  | 18 => groups_08_18
  | 19 => groups_08_19
  | 20 => groups_08_20
  | 21 => groups_08_21
  | 22 => groups_08_22
  | 23 => groups_08_23
  | 24 => groups_08_24
  | 25 => groups_08_25
  | 26 => groups_08_26
  | 27 => groups_08_27
  | 28 => groups_08_28
  | 29 => groups_08_29
  | 30 => groups_08_30
  | 31 => groups_08_31
  | 32 => groups_08_32
  | 33 => groups_08_33
  | 34 => groups_08_34
  | 35 => groups_08_35
  | 36 => groups_08_36
  | 37 => groups_08_37
  | 38 => groups_08_38
  | 39 => groups_08_39
  | 40 => groups_08_40
  | 41 => groups_08_41
  | 42 => groups_08_42
  | _ => groups_08_43

def tsL8_08 (i : Fin 44) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_08_0
  | 1 => tsL8_08_1
  | 2 => tsL8_08_2
  | 3 => tsL8_08_3
  | 4 => tsL8_08_4
  | 5 => tsL8_08_5
  | 6 => tsL8_08_6
  | 7 => tsL8_08_7
  | 8 => tsL8_08_8
  | 9 => tsL8_08_9
  | 10 => tsL8_08_10
  | 11 => tsL8_08_11
  | 12 => tsL8_08_12
  | 13 => tsL8_08_13
  | 14 => tsL8_08_14
  | 15 => tsL8_08_15
  | 16 => tsL8_08_16
  | 17 => tsL8_08_17
  | 18 => tsL8_08_18
  | 19 => tsL8_08_19
  | 20 => tsL8_08_20
  | 21 => tsL8_08_21
  | 22 => tsL8_08_22
  | 23 => tsL8_08_23
  | 24 => tsL8_08_24
  | 25 => tsL8_08_25
  | 26 => tsL8_08_26
  | 27 => tsL8_08_27
  | 28 => tsL8_08_28
  | 29 => tsL8_08_29
  | 30 => tsL8_08_30
  | 31 => tsL8_08_31
  | 32 => tsL8_08_32
  | 33 => tsL8_08_33
  | 34 => tsL8_08_34
  | 35 => tsL8_08_35
  | 36 => tsL8_08_36
  | 37 => tsL8_08_37
  | 38 => tsL8_08_38
  | 39 => tsL8_08_39
  | 40 => tsL8_08_40
  | 41 => tsL8_08_41
  | 42 => tsL8_08_42
  | _ => tsL8_08_43

def trLen_08 (i : Fin 44) : ℕ :=
  match i.1 with
  | 0 => 4
  | 1 => 12
  | 2 => 8
  | 3 => 4
  | 4 => 12
  | 5 => 24
  | 6 => 12
  | 7 => 8
  | 8 => 4
  | 9 => 12
  | 10 => 24
  | 11 => 12
  | 12 => 8
  | 13 => 8
  | 14 => 24
  | 15 => 24
  | 16 => 24
  | 17 => 4
  | 18 => 8
  | 19 => 24
  | 20 => 12
  | 21 => 12
  | 22 => 6
  | 23 => 24
  | 24 => 24
  | 25 => 6
  | 26 => 12
  | 27 => 24
  | 28 => 24
  | 29 => 12
  | 30 => 48
  | 31 => 12
  | 32 => 24
  | 33 => 12
  | 34 => 48
  | 35 => 12
  | 36 => 24
  | 37 => 12
  | 38 => 48
  | 39 => 24
  | 40 => 12
  | 41 => 12
  | 42 => 24
  | _ => 48

private lemma meta_08_ok :
    (List.finRange dim_08).all (fun i ↦
      decide ((eds_08 i).length == 5) &&
      (eds_08 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_08 i == toL8 (legs_08 i)) &&
      decide (kL_08 i == graphKey8 ((eds_08 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_08 i == graphKey8 ((eds_08 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_08_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
      25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36
    ] : List (Fin dim_08))).all (fun j ↦
      checkOrbitGroupsFast blockOf_08 outer_08
        (legs_08 j) (groups_08 j) &&
      decide (tsL8_08 j ==
        (buildTermsRInt blockOf_08 outer_08
          (groups_08 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

private lemma orbChunk_08_1_ok :
    (([
      37, 38, 39, 40, 41, 42, 43
    ] : List (Fin dim_08))).all (fun j ↦
      checkOrbitGroupsFast blockOf_08 outer_08
        (legs_08 j) (groups_08 j) &&
      decide (tsL8_08 j ==
        (buildTermsRInt blockOf_08 outer_08
          (groups_08 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_08_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_08))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_08)
        (expected : List (ℕ × Int)),
        checkPairGo root q_08 (Nat.add (kL_08 i) (kR_08 j))
          (legsL8_08 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_08 j) = true →
        (normDen_08 : ℝ) * gramVal F H χ (eds_08 i) (legs_08 i)
          (eds_08 j) (legs_08 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_08 outer_08 outer_08_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_08_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_08 outer_08
      (legs_08 j) (groups_08 j) = true ∧
      tsL8_08 j = (buildTermsRInt blockOf_08 outer_08
        (groups_08 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    fin_cases j
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨0, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨1, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨2, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨3, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨4, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨5, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨6, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨7, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨8, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨9, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨10, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨11, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨12, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨13, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨14, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨15, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨16, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨17, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨18, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨19, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨20, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨21, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨22, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨23, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨24, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨25, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨26, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨27, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨28, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨29, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨30, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨31, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨32, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨33, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨34, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨35, by decide⟩ (by decide)
    · have hc := orbChunk_08_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨36, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨37, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨38, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨39, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨40, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨41, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨42, by decide⟩ (by decide)
    · have hc := orbChunk_08_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨43, by decide⟩ (by decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_08_eq, hgv F (eds_08 i) (legs_08 i)
    (eds_08 j) (legs_08 j) (groups_08 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_08 outer_08
      outer_08_valid (eds_08 i) (legs_08 i)
      (eds_08 j) (legs_08 j) (groups_08 j) hcg]
  have hlen : (eds_08 i).length + (eds_08 j).length + q_08 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_08 i)
    (legs_08 i) (eds_08 j) hlen hloop_i hloop_j
    (Nat.add (kL_08 i) (kR_08 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_08 outer_08 (groups_08 j))
    (tsL8_08 j) horb.2 expected hok

/-! ### Block b09 (q6_33_plus, q=6, dim=31, normDen=72) -/

abbrev q_09 : ℕ := 6
abbrev dim_09 : ℕ := 31
abbrev normDen_09 : ℕ := 72

def blockOf_09 (t : Fin 6) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1

def outer_09 : List (List (Fin 6) × Int) := [
  ([0, 1, 2, 3, 4, 5], 1),
  ([3, 4, 5, 0, 1, 2], 1)
]

lemma outer_09_valid : isValidOuter blockOf_09 outer_09 = true := by
  decide +kernel

lemma normDen_09_eq : ginCard blockOf_09 * outer_09.length = normDen_09 := by
  decide +kernel

def eds_09 (i : Fin 31) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 2 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 3 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 4 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 5 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 6 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 7 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 8 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 9 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 10 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 11 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 12 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 13 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 14 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 15 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 16 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 17 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 18 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 19 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 20 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 21 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 22 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 23 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 24 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 25 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 26 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 27 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 28 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 29 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]

def legs_09 (i : Fin 31) : Fin 6 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1
  | 1 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 1 | _ => 1
  | 2 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 2
  | 3 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 1 | _ => 2
  | 4 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 0 | 4 => 1 | _ => 1
  | 5 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 3
  | 6 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 1 | _ => 3
  | 7 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 0 | 4 => 1 | _ => 1
  | 8 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 9 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 2 | _ => 3
  | 10 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 0 | 4 => 1 | _ => 2
  | 11 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 3 | _ => 3
  | 12 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 3 | _ => 3
  | 13 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 0 | 4 => 1 | _ => 3
  | 14 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2
  | 15 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 0 | 4 => 2 | _ => 2
  | 16 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 0 | 4 => 1 | _ => 2
  | 17 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 18 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 1 | 4 => 1 | _ => 3
  | 19 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 1 | 4 => 1 | _ => 2
  | 20 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 0 | 4 => 1 | _ => 3
  | 21 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 3 | _ => 3
  | 22 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 1 | 4 => 2 | _ => 3
  | 23 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 3 | 3 => 0 | 4 => 2 | _ => 3
  | 24 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 25 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 1 | 4 => 1 | _ => 3
  | 26 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 0 | 4 => 1 | _ => 3
  | 27 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 2 | _ => 3
  | 28 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 1 | 4 => 2 | _ => 3
  | 29 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 1 | 4 => 2 | _ => 2
  | _ => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 0 | 4 => 2 | _ => 3

def legsL8_09 (i : Fin 31) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 1, 1, 0, 0⟩
  | 1 => ⟨0, 0, 1, 0, 1, 1, 0, 0⟩
  | 2 => ⟨0, 0, 0, 1, 1, 2, 0, 0⟩
  | 3 => ⟨0, 0, 1, 0, 1, 2, 0, 0⟩
  | 4 => ⟨0, 0, 2, 0, 1, 1, 0, 0⟩
  | 5 => ⟨0, 0, 0, 1, 1, 3, 0, 0⟩
  | 6 => ⟨0, 0, 1, 0, 1, 3, 0, 0⟩
  | 7 => ⟨0, 0, 3, 0, 1, 1, 0, 0⟩
  | 8 => ⟨0, 0, 0, 1, 2, 3, 0, 0⟩
  | 9 => ⟨0, 0, 1, 0, 2, 3, 0, 0⟩
  | 10 => ⟨0, 0, 3, 0, 1, 2, 0, 0⟩
  | 11 => ⟨0, 0, 0, 1, 3, 3, 0, 0⟩
  | 12 => ⟨0, 0, 1, 0, 3, 3, 0, 0⟩
  | 13 => ⟨0, 0, 3, 0, 1, 3, 0, 0⟩
  | 14 => ⟨0, 0, 1, 1, 2, 2, 0, 0⟩
  | 15 => ⟨0, 1, 1, 0, 2, 2, 0, 0⟩
  | 16 => ⟨0, 1, 2, 0, 1, 2, 0, 0⟩
  | 17 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 18 => ⟨0, 0, 2, 1, 1, 3, 0, 0⟩
  | 19 => ⟨0, 0, 3, 1, 1, 2, 0, 0⟩
  | 20 => ⟨0, 1, 2, 0, 1, 3, 0, 0⟩
  | 21 => ⟨0, 0, 1, 2, 3, 3, 0, 0⟩
  | 22 => ⟨0, 0, 3, 1, 2, 3, 0, 0⟩
  | 23 => ⟨0, 1, 3, 0, 2, 3, 0, 0⟩
  | 24 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 25 => ⟨0, 0, 2, 1, 1, 3, 0, 0⟩
  | 26 => ⟨0, 1, 2, 0, 1, 3, 0, 0⟩
  | 27 => ⟨0, 0, 1, 2, 2, 3, 0, 0⟩
  | 28 => ⟨0, 0, 2, 1, 2, 3, 0, 0⟩
  | 29 => ⟨0, 0, 3, 1, 2, 2, 0, 0⟩
  | _ => ⟨0, 1, 2, 0, 2, 3, 0, 0⟩

def kL_09 (i : Fin 31) : ℕ :=
  match i.1 with
  | 0 => 110680464476617049088
  | 1 => 110680464476617049088
  | 2 => 73786977428709573632
  | 3 => 73786977428709573632
  | 4 => 73786977428709573632
  | 5 => 73786976363557684224
  | 6 => 73786976363557684224
  | 7 => 73786976363557684224
  | 8 => 36893489315650208768
  | 9 => 36893489315650208768
  | 10 => 36893489315650208768
  | 11 => 36893488250498319360
  | 12 => 36893488250498319360
  | 13 => 36893488250498319360
  | 14 => 36893489281290471424
  | 15 => 36893489281290471424
  | 16 => 36893489281290471424
  | 17 => 36893488216138582016
  | 18 => 36893488216138582016
  | 19 => 36893488216138582016
  | 20 => 36893488216138582016
  | 21 => 103079217152
  | 22 => 103079217152
  | 23 => 103079217152
  | 24 => 36893489281290470432
  | 25 => 36893489281290470432
  | 26 => 36893489281290470432
  | 27 => 2233382994976
  | 28 => 2233382994976
  | 29 => 2233382994976
  | _ => 2233382994976

def kR_09 (i : Fin 31) : ℕ :=
  match i.1 with
  | 0 => 130712293421501272193741674886788244570112
  | 1 => 130712293421501272193741674886788244570112
  | 2 => 88517279923304902724283223565248986349568
  | 3 => 88517279923304902724283223565248986349568
  | 4 => 88517279923304902724283223565248986349568
  | 5 => 87198685751486266178362646961450884530176
  | 6 => 87198685751486266178362646961450884530176
  | 7 => 87198685751486266178362646961450884530176
  | 8 => 45003672253289896708904195639911626309632
  | 9 => 45003672253289896708904195639911626309632
  | 10 => 45003672253289896708904195639911626309632
  | 11 => 43685078081471260162983619036113524490240
  | 12 => 43685078081471260162983619036113524490240
  | 13 => 43685078081471260162983619036113524490240
  | 14 => 44962466185420564316844177621042935627776
  | 15 => 44962466185420564316844177621042935627776
  | 16 => 44962466185420564316844177621042935627776
  | 17 => 43643872013601927770923601017244833808384
  | 18 => 43643872013601927770923601017244833808384
  | 19 => 43643872013601927770923601017244833808384
  | 20 => 43643872013601927770923601017244833808384
  | 21 => 130264343586921755544573091907473768448
  | 22 => 130264343586921755544573091907473768448
  | 23 => 130264343586921755544573091907473768448
  | 24 => 44961178495799647679592302057953289043968
  | 25 => 44961178495799647679592302057953289043968
  | 26 => 44961178495799647679592302057953289043968
  | 27 => 2766164997603278210133850736414030823424
  | 28 => 2766164997603278210133850736414030823424
  | 29 => 2766164997603278210133850736414030823424
  | _ => 2766164997603278210133850736414030823424

private def groups_09_0 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 1, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 1, 0, 0, 0]])
]

private def tsL8_09_0 : List (L8 × Int) :=
  [(⟨0, 0, 0, 1, 1, 1, 0, 0⟩, 36), (⟨1, 1, 1, 0, 0, 0, 0, 0⟩, 36)]

private def groups_09_1 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 1, 1, 0], [0, 1, 0, 1, 1, 0], [0, 0, 1, 1, 1, 0], [1, 0, 0, 1, 0, 1],
      [0, 1, 0, 1, 0, 1], [0, 0, 1, 1, 0, 1], [1, 0, 0, 0, 1, 1], [0, 1, 0, 0, 1, 1],
      [0, 0, 1, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 1, 0, 0], [1, 0, 1, 1, 0, 0], [0, 1, 1, 1, 0, 0], [1, 1, 0, 0, 1, 0],
      [1, 0, 1, 0, 1, 0], [0, 1, 1, 0, 1, 0], [1, 1, 0, 0, 0, 1], [1, 0, 1, 0, 0, 1],
      [0, 1, 1, 0, 0, 1]])
]

private def tsL8_09_1 : List (L8 × Int) :=
  [(⟨1, 0, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 1, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 1, 0, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 1, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 1, 0, 0⟩, 4),
    (⟨1, 0, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 1, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 1, 0, 1, 1, 0, 0⟩, 4),
    (⟨1, 1, 0, 1, 0, 0, 0, 0⟩, 4), (⟨1, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨0, 1, 1, 1, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 1, 0, 0, 0⟩, 4), (⟨1, 0, 1, 0, 1, 0, 0, 0⟩, 4), (⟨0, 1, 1, 0, 1, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 1, 0, 0⟩, 4), (⟨1, 0, 1, 0, 0, 1, 0, 0⟩, 4), (⟨0, 1, 1, 0, 0, 1, 0, 0⟩, 4)]

private def groups_09_2 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 2, 1, 1], [0, 0, 0, 1, 2, 1], [0, 0, 0, 1, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 0, 0, 0], [1, 2, 1, 0, 0, 0], [1, 1, 2, 0, 0, 0]])
]

private def tsL8_09_2 : List (L8 × Int) :=
  [(⟨0, 0, 0, 2, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 2, 1, 0, 0⟩, 12),
    (⟨0, 0, 0, 1, 1, 2, 0, 0⟩, 12), (⟨2, 1, 1, 0, 0, 0, 0, 0⟩, 12),
    (⟨1, 2, 1, 0, 0, 0, 0, 0⟩, 12), (⟨1, 1, 2, 0, 0, 0, 0, 0⟩, 12)]

private def groups_09_3 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 2, 1, 0], [0, 1, 0, 2, 1, 0], [0, 0, 1, 2, 1, 0], [1, 0, 0, 1, 2, 0],
      [0, 1, 0, 1, 2, 0], [0, 0, 1, 1, 2, 0], [1, 0, 0, 2, 0, 1], [0, 1, 0, 2, 0, 1],
      [0, 0, 1, 2, 0, 1], [1, 0, 0, 0, 2, 1], [0, 1, 0, 0, 2, 1], [0, 0, 1, 0, 2, 1],
      [1, 0, 0, 1, 0, 2], [0, 1, 0, 1, 0, 2], [0, 0, 1, 1, 0, 2], [1, 0, 0, 0, 1, 2],
      [0, 1, 0, 0, 1, 2], [0, 0, 1, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 1, 0, 0], [1, 2, 0, 1, 0, 0], [2, 0, 1, 1, 0, 0], [0, 2, 1, 1, 0, 0],
      [1, 0, 2, 1, 0, 0], [0, 1, 2, 1, 0, 0], [2, 1, 0, 0, 1, 0], [1, 2, 0, 0, 1, 0],
      [2, 0, 1, 0, 1, 0], [0, 2, 1, 0, 1, 0], [1, 0, 2, 0, 1, 0], [0, 1, 2, 0, 1, 0],
      [2, 1, 0, 0, 0, 1], [1, 2, 0, 0, 0, 1], [2, 0, 1, 0, 0, 1], [0, 2, 1, 0, 0, 1],
      [1, 0, 2, 0, 0, 1], [0, 1, 2, 0, 0, 1]])
]

private def tsL8_09_3 : List (L8 × Int) :=
  [(⟨1, 0, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 1, 2, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 0, 1, 1, 0, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 2, 0, 1, 0, 0, 0, 0⟩, 2), (⟨2, 0, 1, 1, 0, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 1, 2, 1, 0, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 0, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 0, 0, 0⟩, 2), (⟨2, 0, 1, 0, 1, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 1, 0, 0, 0⟩, 2), (⟨1, 0, 2, 0, 1, 0, 0, 0⟩, 2), (⟨0, 1, 2, 0, 1, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 0, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 0, 1, 0, 0⟩, 2), (⟨2, 0, 1, 0, 0, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 0, 1, 0, 0⟩, 2), (⟨1, 0, 2, 0, 0, 1, 0, 0⟩, 2), (⟨0, 1, 2, 0, 0, 1, 0, 0⟩, 2)]

private def groups_09_4 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 1, 1, 0], [0, 2, 0, 1, 1, 0], [0, 0, 2, 1, 1, 0], [2, 0, 0, 1, 0, 1],
      [0, 2, 0, 1, 0, 1], [0, 0, 2, 1, 0, 1], [2, 0, 0, 0, 1, 1], [0, 2, 0, 0, 1, 1],
      [0, 0, 2, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 2, 0, 0], [1, 0, 1, 2, 0, 0], [0, 1, 1, 2, 0, 0], [1, 1, 0, 0, 2, 0],
      [1, 0, 1, 0, 2, 0], [0, 1, 1, 0, 2, 0], [1, 1, 0, 0, 0, 2], [1, 0, 1, 0, 0, 2],
      [0, 1, 1, 0, 0, 2]])
]

private def tsL8_09_4 : List (L8 × Int) :=
  [(⟨2, 0, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 2, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 2, 1, 1, 0, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 2, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 0, 2, 1, 0, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 0, 1, 1, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 0, 0, 0, 0⟩, 4), (⟨1, 0, 1, 2, 0, 0, 0, 0⟩, 4), (⟨0, 1, 1, 2, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 2, 0, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 0, 0, 0⟩, 4), (⟨0, 1, 1, 0, 2, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 0, 2, 0, 0⟩, 4), (⟨0, 1, 1, 0, 0, 2, 0, 0⟩, 4)]

private def groups_09_5 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 3, 1, 1], [0, 0, 0, 1, 3, 1], [0, 0, 0, 1, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 1, 0, 0, 0], [1, 3, 1, 0, 0, 0], [1, 1, 3, 0, 0, 0]])
]

private def tsL8_09_5 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 3, 1, 0, 0⟩, 12),
    (⟨0, 0, 0, 1, 1, 3, 0, 0⟩, 12), (⟨3, 1, 1, 0, 0, 0, 0, 0⟩, 12),
    (⟨1, 3, 1, 0, 0, 0, 0, 0⟩, 12), (⟨1, 1, 3, 0, 0, 0, 0, 0⟩, 12)]

private def groups_09_6 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 1, 0], [0, 1, 0, 3, 1, 0], [0, 0, 1, 3, 1, 0], [1, 0, 0, 1, 3, 0],
      [0, 1, 0, 1, 3, 0], [0, 0, 1, 1, 3, 0], [1, 0, 0, 3, 0, 1], [0, 1, 0, 3, 0, 1],
      [0, 0, 1, 3, 0, 1], [1, 0, 0, 0, 3, 1], [0, 1, 0, 0, 3, 1], [0, 0, 1, 0, 3, 1],
      [1, 0, 0, 1, 0, 3], [0, 1, 0, 1, 0, 3], [0, 0, 1, 1, 0, 3], [1, 0, 0, 0, 1, 3],
      [0, 1, 0, 0, 1, 3], [0, 0, 1, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 1, 0, 0], [1, 3, 0, 1, 0, 0], [3, 0, 1, 1, 0, 0], [0, 3, 1, 1, 0, 0],
      [1, 0, 3, 1, 0, 0], [0, 1, 3, 1, 0, 0], [3, 1, 0, 0, 1, 0], [1, 3, 0, 0, 1, 0],
      [3, 0, 1, 0, 1, 0], [0, 3, 1, 0, 1, 0], [1, 0, 3, 0, 1, 0], [0, 1, 3, 0, 1, 0],
      [3, 1, 0, 0, 0, 1], [1, 3, 0, 0, 0, 1], [3, 0, 1, 0, 0, 1], [0, 3, 1, 0, 0, 1],
      [1, 0, 3, 0, 0, 1], [0, 1, 3, 0, 0, 1]])
]

private def tsL8_09_6 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 1, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 1, 3, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 0, 1, 1, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 3, 0, 0⟩, 2),
    (⟨3, 1, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 3, 0, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 1, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 1, 0, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 1, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 1, 0, 0, 0⟩, 2), (⟨3, 0, 1, 0, 1, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 1, 0, 0, 0⟩, 2), (⟨1, 0, 3, 0, 1, 0, 0, 0⟩, 2), (⟨0, 1, 3, 0, 1, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 1, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 1, 0, 0⟩, 2), (⟨3, 0, 1, 0, 0, 1, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 0, 1, 0, 0⟩, 2), (⟨1, 0, 3, 0, 0, 1, 0, 0⟩, 2), (⟨0, 1, 3, 0, 0, 1, 0, 0⟩, 2)]

private def groups_09_7 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 1, 1, 0], [0, 3, 0, 1, 1, 0], [0, 0, 3, 1, 1, 0], [3, 0, 0, 1, 0, 1],
      [0, 3, 0, 1, 0, 1], [0, 0, 3, 1, 0, 1], [3, 0, 0, 0, 1, 1], [0, 3, 0, 0, 1, 1],
      [0, 0, 3, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 3, 0, 0], [1, 0, 1, 3, 0, 0], [0, 1, 1, 3, 0, 0], [1, 1, 0, 0, 3, 0],
      [1, 0, 1, 0, 3, 0], [0, 1, 1, 0, 3, 0], [1, 1, 0, 0, 0, 3], [1, 0, 1, 0, 0, 3],
      [0, 1, 1, 0, 0, 3]])
]

private def tsL8_09_7 : List (L8 × Int) :=
  [(⟨3, 0, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 3, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 3, 1, 1, 0, 0, 0⟩, 4),
    (⟨3, 0, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 3, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 0, 3, 1, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 3, 0, 1, 1, 0, 0⟩, 4),
    (⟨1, 1, 0, 3, 0, 0, 0, 0⟩, 4), (⟨1, 0, 1, 3, 0, 0, 0, 0⟩, 4), (⟨0, 1, 1, 3, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 3, 0, 0, 0⟩, 4), (⟨1, 0, 1, 0, 3, 0, 0, 0⟩, 4), (⟨0, 1, 1, 0, 3, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 3, 0, 0⟩, 4), (⟨1, 0, 1, 0, 0, 3, 0, 0⟩, 4), (⟨0, 1, 1, 0, 0, 3, 0, 0⟩, 4)]

private def groups_09_8 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 3, 2, 1], [0, 0, 0, 2, 3, 1], [0, 0, 0, 3, 1, 2], [0, 0, 0, 1, 3, 2],
      [0, 0, 0, 2, 1, 3], [0, 0, 0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 0, 0], [2, 3, 1, 0, 0, 0], [3, 1, 2, 0, 0, 0], [1, 3, 2, 0, 0, 0],
      [2, 1, 3, 0, 0, 0], [1, 2, 3, 0, 0, 0]])
]

private def tsL8_09_8 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 2, 1, 0, 0⟩, 6), (⟨0, 0, 0, 2, 3, 1, 0, 0⟩, 6), (⟨0, 0, 0, 3, 1, 2, 0, 0⟩, 6),
    (⟨0, 0, 0, 1, 3, 2, 0, 0⟩, 6), (⟨0, 0, 0, 2, 1, 3, 0, 0⟩, 6), (⟨0, 0, 0, 1, 2, 3, 0, 0⟩, 6),
    (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 6), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 6), (⟨3, 1, 2, 0, 0, 0, 0, 0⟩, 6),
    (⟨1, 3, 2, 0, 0, 0, 0, 0⟩, 6), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 6), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, 6)]

private def groups_09_9 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 0], [0, 1, 0, 3, 2, 0], [0, 0, 1, 3, 2, 0], [1, 0, 0, 2, 3, 0],
      [0, 1, 0, 2, 3, 0], [0, 0, 1, 2, 3, 0], [1, 0, 0, 3, 0, 2], [0, 1, 0, 3, 0, 2],
      [0, 0, 1, 3, 0, 2], [1, 0, 0, 0, 3, 2], [0, 1, 0, 0, 3, 2], [0, 0, 1, 0, 3, 2],
      [1, 0, 0, 2, 0, 3], [0, 1, 0, 2, 0, 3], [0, 0, 1, 2, 0, 3], [1, 0, 0, 0, 2, 3],
      [0, 1, 0, 0, 2, 3], [0, 0, 1, 0, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 1, 0, 0], [2, 3, 0, 1, 0, 0], [3, 0, 2, 1, 0, 0], [0, 3, 2, 1, 0, 0],
      [2, 0, 3, 1, 0, 0], [0, 2, 3, 1, 0, 0], [3, 2, 0, 0, 1, 0], [2, 3, 0, 0, 1, 0],
      [3, 0, 2, 0, 1, 0], [0, 3, 2, 0, 1, 0], [2, 0, 3, 0, 1, 0], [0, 2, 3, 0, 1, 0],
      [3, 2, 0, 0, 0, 1], [2, 3, 0, 0, 0, 1], [3, 0, 2, 0, 0, 1], [0, 3, 2, 0, 0, 1],
      [2, 0, 3, 0, 0, 1], [0, 2, 3, 0, 0, 1]])
]

private def tsL8_09_9 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 0, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 0, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 0, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 0, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 0, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 2), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 2), (⟨2, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 2, 3, 1, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 0, 0, 1, 0, 0, 0⟩, 2), (⟨2, 3, 0, 0, 1, 0, 0, 0⟩, 2), (⟨3, 0, 2, 0, 1, 0, 0, 0⟩, 2),
    (⟨0, 3, 2, 0, 1, 0, 0, 0⟩, 2), (⟨2, 0, 3, 0, 1, 0, 0, 0⟩, 2), (⟨0, 2, 3, 0, 1, 0, 0, 0⟩, 2),
    (⟨3, 2, 0, 0, 0, 1, 0, 0⟩, 2), (⟨2, 3, 0, 0, 0, 1, 0, 0⟩, 2), (⟨3, 0, 2, 0, 0, 1, 0, 0⟩, 2),
    (⟨0, 3, 2, 0, 0, 1, 0, 0⟩, 2), (⟨2, 0, 3, 0, 0, 1, 0, 0⟩, 2), (⟨0, 2, 3, 0, 0, 1, 0, 0⟩, 2)]

private def groups_09_10 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 2, 1, 0], [0, 3, 0, 2, 1, 0], [0, 0, 3, 2, 1, 0], [3, 0, 0, 1, 2, 0],
      [0, 3, 0, 1, 2, 0], [0, 0, 3, 1, 2, 0], [3, 0, 0, 2, 0, 1], [0, 3, 0, 2, 0, 1],
      [0, 0, 3, 2, 0, 1], [3, 0, 0, 0, 2, 1], [0, 3, 0, 0, 2, 1], [0, 0, 3, 0, 2, 1],
      [3, 0, 0, 1, 0, 2], [0, 3, 0, 1, 0, 2], [0, 0, 3, 1, 0, 2], [3, 0, 0, 0, 1, 2],
      [0, 3, 0, 0, 1, 2], [0, 0, 3, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 3, 0, 0], [1, 2, 0, 3, 0, 0], [2, 0, 1, 3, 0, 0], [0, 2, 1, 3, 0, 0],
      [1, 0, 2, 3, 0, 0], [0, 1, 2, 3, 0, 0], [2, 1, 0, 0, 3, 0], [1, 2, 0, 0, 3, 0],
      [2, 0, 1, 0, 3, 0], [0, 2, 1, 0, 3, 0], [1, 0, 2, 0, 3, 0], [0, 1, 2, 0, 3, 0],
      [2, 1, 0, 0, 0, 3], [1, 2, 0, 0, 0, 3], [2, 0, 1, 0, 0, 3], [0, 2, 1, 0, 0, 3],
      [1, 0, 2, 0, 0, 3], [0, 1, 2, 0, 0, 3]])
]

private def tsL8_09_10 : List (L8 × Int) :=
  [(⟨3, 0, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 0, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, 2), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 2), (⟨2, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 3, 0, 0, 0, 0⟩, 2), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 2), (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 3, 0, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 0, 0, 0⟩, 2), (⟨2, 0, 1, 0, 3, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 3, 0, 0, 0⟩, 2), (⟨1, 0, 2, 0, 3, 0, 0, 0⟩, 2), (⟨0, 1, 2, 0, 3, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 0, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 0, 3, 0, 0⟩, 2), (⟨2, 0, 1, 0, 0, 3, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 0, 3, 0, 0⟩, 2), (⟨1, 0, 2, 0, 0, 3, 0, 0⟩, 2), (⟨0, 1, 2, 0, 0, 3, 0, 0⟩, 2)]

private def groups_09_11 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 3, 3, 1], [0, 0, 0, 3, 1, 3], [0, 0, 0, 1, 3, 3]]),
  ([⟨1, by decide⟩],
    [[3, 3, 1, 0, 0, 0], [3, 1, 3, 0, 0, 0], [1, 3, 3, 0, 0, 0]])
]

private def tsL8_09_11 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 3, 1, 0, 0⟩, 12), (⟨0, 0, 0, 3, 1, 3, 0, 0⟩, 12),
    (⟨0, 0, 0, 1, 3, 3, 0, 0⟩, 12), (⟨3, 3, 1, 0, 0, 0, 0, 0⟩, 12),
    (⟨3, 1, 3, 0, 0, 0, 0, 0⟩, 12), (⟨1, 3, 3, 0, 0, 0, 0, 0⟩, 12)]

private def groups_09_12 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 3, 0], [0, 1, 0, 3, 3, 0], [0, 0, 1, 3, 3, 0], [1, 0, 0, 3, 0, 3],
      [0, 1, 0, 3, 0, 3], [0, 0, 1, 3, 0, 3], [1, 0, 0, 0, 3, 3], [0, 1, 0, 0, 3, 3],
      [0, 0, 1, 0, 3, 3]]),
  ([⟨1, by decide⟩],
    [[3, 3, 0, 1, 0, 0], [3, 0, 3, 1, 0, 0], [0, 3, 3, 1, 0, 0], [3, 3, 0, 0, 1, 0],
      [3, 0, 3, 0, 1, 0], [0, 3, 3, 0, 1, 0], [3, 3, 0, 0, 0, 1], [3, 0, 3, 0, 0, 1],
      [0, 3, 3, 0, 0, 1]])
]

private def tsL8_09_12 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 3, 0, 0, 0⟩, 4), (⟨0, 1, 0, 3, 3, 0, 0, 0⟩, 4), (⟨0, 0, 1, 3, 3, 0, 0, 0⟩, 4),
    (⟨1, 0, 0, 3, 0, 3, 0, 0⟩, 4), (⟨0, 1, 0, 3, 0, 3, 0, 0⟩, 4), (⟨0, 0, 1, 3, 0, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 0, 3, 3, 0, 0⟩, 4), (⟨0, 1, 0, 0, 3, 3, 0, 0⟩, 4), (⟨0, 0, 1, 0, 3, 3, 0, 0⟩, 4),
    (⟨3, 3, 0, 1, 0, 0, 0, 0⟩, 4), (⟨3, 0, 3, 1, 0, 0, 0, 0⟩, 4), (⟨0, 3, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 0, 1, 0, 0, 0⟩, 4), (⟨3, 0, 3, 0, 1, 0, 0, 0⟩, 4), (⟨0, 3, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 0, 0, 1, 0, 0⟩, 4), (⟨3, 0, 3, 0, 0, 1, 0, 0⟩, 4), (⟨0, 3, 3, 0, 0, 1, 0, 0⟩, 4)]

private def groups_09_13 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 3, 1, 0], [0, 3, 0, 3, 1, 0], [0, 0, 3, 3, 1, 0], [3, 0, 0, 1, 3, 0],
      [0, 3, 0, 1, 3, 0], [0, 0, 3, 1, 3, 0], [3, 0, 0, 3, 0, 1], [0, 3, 0, 3, 0, 1],
      [0, 0, 3, 3, 0, 1], [3, 0, 0, 0, 3, 1], [0, 3, 0, 0, 3, 1], [0, 0, 3, 0, 3, 1],
      [3, 0, 0, 1, 0, 3], [0, 3, 0, 1, 0, 3], [0, 0, 3, 1, 0, 3], [3, 0, 0, 0, 1, 3],
      [0, 3, 0, 0, 1, 3], [0, 0, 3, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 3, 0, 0], [1, 3, 0, 3, 0, 0], [3, 0, 1, 3, 0, 0], [0, 3, 1, 3, 0, 0],
      [1, 0, 3, 3, 0, 0], [0, 1, 3, 3, 0, 0], [3, 1, 0, 0, 3, 0], [1, 3, 0, 0, 3, 0],
      [3, 0, 1, 0, 3, 0], [0, 3, 1, 0, 3, 0], [1, 0, 3, 0, 3, 0], [0, 1, 3, 0, 3, 0],
      [3, 1, 0, 0, 0, 3], [1, 3, 0, 0, 0, 3], [3, 0, 1, 0, 0, 3], [0, 3, 1, 0, 0, 3],
      [1, 0, 3, 0, 0, 3], [0, 1, 3, 0, 0, 3]])
]

private def tsL8_09_13 : List (L8 × Int) :=
  [(⟨3, 0, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 3, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 3, 1, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 3, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 3, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 0, 3, 3, 0, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 3, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 3, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 3, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 3, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 3, 0, 0⟩, 2),
    (⟨3, 1, 0, 3, 0, 0, 0, 0⟩, 2), (⟨1, 3, 0, 3, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 3, 0, 0, 0, 0⟩, 2), (⟨1, 0, 3, 3, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 3, 0, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 3, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 3, 0, 0, 0⟩, 2), (⟨3, 0, 1, 0, 3, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 3, 0, 0, 0⟩, 2), (⟨1, 0, 3, 0, 3, 0, 0, 0⟩, 2), (⟨0, 1, 3, 0, 3, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 3, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 3, 0, 0⟩, 2), (⟨3, 0, 1, 0, 0, 3, 0, 0⟩, 2),
    (⟨0, 3, 1, 0, 0, 3, 0, 0⟩, 2), (⟨1, 0, 3, 0, 0, 3, 0, 0⟩, 2), (⟨0, 1, 3, 0, 0, 3, 0, 0⟩, 2)]

private def groups_09_14 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 2, 2, 1], [0, 1, 0, 2, 2, 1], [0, 0, 1, 2, 2, 1], [1, 0, 0, 2, 1, 2],
      [0, 1, 0, 2, 1, 2], [0, 0, 1, 2, 1, 2], [1, 0, 0, 1, 2, 2], [0, 1, 0, 1, 2, 2],
      [0, 0, 1, 1, 2, 2]]),
  ([⟨1, by decide⟩],
    [[2, 2, 1, 1, 0, 0], [2, 1, 2, 1, 0, 0], [1, 2, 2, 1, 0, 0], [2, 2, 1, 0, 1, 0],
      [2, 1, 2, 0, 1, 0], [1, 2, 2, 0, 1, 0], [2, 2, 1, 0, 0, 1], [2, 1, 2, 0, 0, 1],
      [1, 2, 2, 0, 0, 1]])
]

private def tsL8_09_14 : List (L8 × Int) :=
  [(⟨1, 0, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 1, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 0, 1, 2, 2, 1, 0, 0⟩, 4),
    (⟨1, 0, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 1, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 0, 1, 2, 1, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 2, 0, 0⟩, 4),
    (⟨2, 2, 1, 1, 0, 0, 0, 0⟩, 4), (⟨2, 1, 2, 1, 0, 0, 0, 0⟩, 4), (⟨1, 2, 2, 1, 0, 0, 0, 0⟩, 4),
    (⟨2, 2, 1, 0, 1, 0, 0, 0⟩, 4), (⟨2, 1, 2, 0, 1, 0, 0, 0⟩, 4), (⟨1, 2, 2, 0, 1, 0, 0, 0⟩, 4),
    (⟨2, 2, 1, 0, 0, 1, 0, 0⟩, 4), (⟨2, 1, 2, 0, 0, 1, 0, 0⟩, 4), (⟨1, 2, 2, 0, 0, 1, 0, 0⟩, 4)]

private def groups_09_15 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 0, 2, 2, 0], [1, 0, 1, 2, 2, 0], [0, 1, 1, 2, 2, 0], [1, 1, 0, 2, 0, 2],
      [1, 0, 1, 2, 0, 2], [0, 1, 1, 2, 0, 2], [1, 1, 0, 0, 2, 2], [1, 0, 1, 0, 2, 2],
      [0, 1, 1, 0, 2, 2]]),
  ([⟨1, by decide⟩],
    [[2, 2, 0, 1, 1, 0], [2, 0, 2, 1, 1, 0], [0, 2, 2, 1, 1, 0], [2, 2, 0, 1, 0, 1],
      [2, 0, 2, 1, 0, 1], [0, 2, 2, 1, 0, 1], [2, 2, 0, 0, 1, 1], [2, 0, 2, 0, 1, 1],
      [0, 2, 2, 0, 1, 1]])
]

private def tsL8_09_15 : List (L8 × Int) :=
  [(⟨1, 1, 0, 2, 2, 0, 0, 0⟩, 4), (⟨1, 0, 1, 2, 2, 0, 0, 0⟩, 4), (⟨0, 1, 1, 2, 2, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 0, 2, 0, 0⟩, 4), (⟨1, 0, 1, 2, 0, 2, 0, 0⟩, 4), (⟨0, 1, 1, 2, 0, 2, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 2, 2, 0, 0⟩, 4), (⟨1, 0, 1, 0, 2, 2, 0, 0⟩, 4), (⟨0, 1, 1, 0, 2, 2, 0, 0⟩, 4),
    (⟨2, 2, 0, 1, 1, 0, 0, 0⟩, 4), (⟨2, 0, 2, 1, 1, 0, 0, 0⟩, 4), (⟨0, 2, 2, 1, 1, 0, 0, 0⟩, 4),
    (⟨2, 2, 0, 1, 0, 1, 0, 0⟩, 4), (⟨2, 0, 2, 1, 0, 1, 0, 0⟩, 4), (⟨0, 2, 2, 1, 0, 1, 0, 0⟩, 4),
    (⟨2, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨2, 0, 2, 0, 1, 1, 0, 0⟩, 4), (⟨0, 2, 2, 0, 1, 1, 0, 0⟩, 4)]

private def groups_09_16 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[2, 1, 0, 2, 1, 0], [1, 2, 0, 2, 1, 0], [2, 0, 1, 2, 1, 0], [0, 2, 1, 2, 1, 0],
      [1, 0, 2, 2, 1, 0], [0, 1, 2, 2, 1, 0], [2, 1, 0, 1, 2, 0], [1, 2, 0, 1, 2, 0],
      [2, 0, 1, 1, 2, 0], [0, 2, 1, 1, 2, 0], [1, 0, 2, 1, 2, 0], [0, 1, 2, 1, 2, 0],
      [2, 1, 0, 2, 0, 1], [1, 2, 0, 2, 0, 1], [2, 0, 1, 2, 0, 1], [0, 2, 1, 2, 0, 1],
      [1, 0, 2, 2, 0, 1], [0, 1, 2, 2, 0, 1], [2, 1, 0, 0, 2, 1], [1, 2, 0, 0, 2, 1],
      [2, 0, 1, 0, 2, 1], [0, 2, 1, 0, 2, 1], [1, 0, 2, 0, 2, 1], [0, 1, 2, 0, 2, 1],
      [2, 1, 0, 1, 0, 2], [1, 2, 0, 1, 0, 2], [2, 0, 1, 1, 0, 2], [0, 2, 1, 1, 0, 2],
      [1, 0, 2, 1, 0, 2], [0, 1, 2, 1, 0, 2], [2, 1, 0, 0, 1, 2], [1, 2, 0, 0, 1, 2],
      [2, 0, 1, 0, 1, 2], [0, 2, 1, 0, 1, 2], [1, 0, 2, 0, 1, 2], [0, 1, 2, 0, 1, 2]])
]

private def tsL8_09_16 : List (L8 × Int) :=
  [(⟨2, 1, 0, 2, 1, 0, 0, 0⟩, 2), (⟨1, 2, 0, 2, 1, 0, 0, 0⟩, 2), (⟨2, 0, 1, 2, 1, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 2, 1, 0, 0, 0⟩, 2), (⟨1, 0, 2, 2, 1, 0, 0, 0⟩, 2), (⟨0, 1, 2, 2, 1, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 2, 0, 0, 0⟩, 2), (⟨1, 2, 0, 1, 2, 0, 0, 0⟩, 2), (⟨2, 0, 1, 1, 2, 0, 0, 0⟩, 2),
    (⟨0, 2, 1, 1, 2, 0, 0, 0⟩, 2), (⟨1, 0, 2, 1, 2, 0, 0, 0⟩, 2), (⟨0, 1, 2, 1, 2, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 2, 0, 1, 0, 0⟩, 2), (⟨1, 2, 0, 2, 0, 1, 0, 0⟩, 2), (⟨2, 0, 1, 2, 0, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 2, 0, 1, 0, 0⟩, 2), (⟨1, 0, 2, 2, 0, 1, 0, 0⟩, 2), (⟨0, 1, 2, 2, 0, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 2, 1, 0, 0⟩, 2), (⟨2, 0, 1, 0, 2, 1, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 2, 1, 0, 0⟩, 2), (⟨1, 0, 2, 0, 2, 1, 0, 0⟩, 2), (⟨0, 1, 2, 0, 2, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 0, 2, 0, 0⟩, 2), (⟨1, 2, 0, 1, 0, 2, 0, 0⟩, 2), (⟨2, 0, 1, 1, 0, 2, 0, 0⟩, 2),
    (⟨0, 2, 1, 1, 0, 2, 0, 0⟩, 2), (⟨1, 0, 2, 1, 0, 2, 0, 0⟩, 2), (⟨0, 1, 2, 1, 0, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 2, 0, 0⟩, 2), (⟨2, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 2, 1, 0, 1, 2, 0, 0⟩, 2), (⟨1, 0, 2, 0, 1, 2, 0, 0⟩, 2), (⟨0, 1, 2, 0, 1, 2, 0, 0⟩, 2)]

private def groups_09_17 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1], [1, 0, 0, 2, 3, 1],
      [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2],
      [0, 0, 1, 3, 1, 2], [1, 0, 0, 1, 3, 2], [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2],
      [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3], [1, 0, 0, 1, 2, 3],
      [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 1, 0, 0], [2, 3, 1, 1, 0, 0], [3, 1, 2, 1, 0, 0], [1, 3, 2, 1, 0, 0],
      [2, 1, 3, 1, 0, 0], [1, 2, 3, 1, 0, 0], [3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0],
      [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0], [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1]])
]

private def tsL8_09_17 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 1, 0, 0, 0, 0⟩, 2), (⟨2, 3, 1, 1, 0, 0, 0, 0⟩, 2), (⟨3, 1, 2, 1, 0, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 1, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 1, 0, 0, 0, 0⟩, 2), (⟨1, 2, 3, 1, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 2), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 2), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 2), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 2), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 2), (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 2), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 2)]

private def groups_09_18 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1], [0, 0, 2, 3, 1, 1], [2, 0, 0, 1, 3, 1],
      [0, 2, 0, 1, 3, 1], [0, 0, 2, 1, 3, 1], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3],
      [0, 0, 2, 1, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 1, 2, 0, 0], [1, 3, 1, 2, 0, 0], [1, 1, 3, 2, 0, 0], [3, 1, 1, 0, 2, 0],
      [1, 3, 1, 0, 2, 0], [1, 1, 3, 0, 2, 0], [3, 1, 1, 0, 0, 2], [1, 3, 1, 0, 0, 2],
      [1, 1, 3, 0, 0, 2]])
]

private def tsL8_09_18 : List (L8 × Int) :=
  [(⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 4), (⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 4), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 4),
    (⟨3, 1, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 3, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 2, 0, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 3, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 2, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 0, 0, 2, 0, 0⟩, 4), (⟨1, 3, 1, 0, 0, 2, 0, 0⟩, 4), (⟨1, 1, 3, 0, 0, 2, 0, 0⟩, 4)]

private def groups_09_19 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1], [0, 0, 3, 2, 1, 1], [3, 0, 0, 1, 2, 1],
      [0, 3, 0, 1, 2, 1], [0, 0, 3, 1, 2, 1], [3, 0, 0, 1, 1, 2], [0, 3, 0, 1, 1, 2],
      [0, 0, 3, 1, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 3, 0, 0], [1, 2, 1, 3, 0, 0], [1, 1, 2, 3, 0, 0], [2, 1, 1, 0, 3, 0],
      [1, 2, 1, 0, 3, 0], [1, 1, 2, 0, 3, 0], [2, 1, 1, 0, 0, 3], [1, 2, 1, 0, 0, 3],
      [1, 1, 2, 0, 0, 3]])
]

private def tsL8_09_19 : List (L8 × Int) :=
  [(⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 1, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 1, 0, 0⟩, 4), (⟨0, 0, 3, 1, 2, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 1, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 1, 2, 0, 0⟩, 4), (⟨0, 0, 3, 1, 1, 2, 0, 0⟩, 4),
    (⟨2, 1, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 2, 1, 3, 0, 0, 0, 0⟩, 4), (⟨1, 1, 2, 3, 0, 0, 0, 0⟩, 4),
    (⟨2, 1, 1, 0, 3, 0, 0, 0⟩, 4), (⟨1, 2, 1, 0, 3, 0, 0, 0⟩, 4), (⟨1, 1, 2, 0, 3, 0, 0, 0⟩, 4),
    (⟨2, 1, 1, 0, 0, 3, 0, 0⟩, 4), (⟨1, 2, 1, 0, 0, 3, 0, 0⟩, 4), (⟨1, 1, 2, 0, 0, 3, 0, 0⟩, 4)]

private def groups_09_20 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0], [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0],
      [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0], [2, 1, 0, 1, 3, 0], [1, 2, 0, 1, 3, 0],
      [2, 0, 1, 1, 3, 0], [0, 2, 1, 1, 3, 0], [1, 0, 2, 1, 3, 0], [0, 1, 2, 1, 3, 0],
      [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1], [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1],
      [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1], [2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1],
      [2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1], [1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1],
      [2, 1, 0, 1, 0, 3], [1, 2, 0, 1, 0, 3], [2, 0, 1, 1, 0, 3], [0, 2, 1, 1, 0, 3],
      [1, 0, 2, 1, 0, 3], [0, 1, 2, 1, 0, 3], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [3, 1, 0, 1, 2, 0], [1, 3, 0, 1, 2, 0],
      [3, 0, 1, 1, 2, 0], [0, 3, 1, 1, 2, 0], [1, 0, 3, 1, 2, 0], [0, 1, 3, 1, 2, 0],
      [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1],
      [3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1], [1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1],
      [3, 1, 0, 1, 0, 2], [1, 3, 0, 1, 0, 2], [3, 0, 1, 1, 0, 2], [0, 3, 1, 1, 0, 2],
      [1, 0, 3, 1, 0, 2], [0, 1, 3, 1, 0, 2], [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2],
      [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2], [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2]])
]

private def tsL8_09_20 : List (L8 × Int) :=
  [(⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 1, 3, 0, 0, 0⟩, 1), (⟨1, 2, 0, 1, 3, 0, 0, 0⟩, 1), (⟨2, 0, 1, 1, 3, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 1, 3, 0, 0, 0⟩, 1), (⟨1, 0, 2, 1, 3, 0, 0, 0⟩, 1), (⟨0, 1, 2, 1, 3, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1),
    (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 1), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 1),
    (⟨2, 1, 0, 1, 0, 3, 0, 0⟩, 1), (⟨1, 2, 0, 1, 0, 3, 0, 0⟩, 1), (⟨2, 0, 1, 1, 0, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 1, 0, 3, 0, 0⟩, 1), (⟨1, 0, 2, 1, 0, 3, 0, 0⟩, 1), (⟨0, 1, 2, 1, 0, 3, 0, 0⟩, 1),
    (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 1), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 1, 2, 0, 0, 0⟩, 1), (⟨1, 3, 0, 1, 2, 0, 0, 0⟩, 1), (⟨3, 0, 1, 1, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 1, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 1, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 1, 2, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨3, 1, 0, 0, 2, 1, 0, 0⟩, 1), (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, 1), (⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 1)]
  ++ [(⟨3, 1, 0, 1, 0, 2, 0, 0⟩, 1), (⟨1, 3, 0, 1, 0, 2, 0, 0⟩, 1),
    (⟨3, 0, 1, 1, 0, 2, 0, 0⟩, 1), (⟨0, 3, 1, 1, 0, 2, 0, 0⟩, 1), (⟨1, 0, 3, 1, 0, 2, 0, 0⟩, 1),
    (⟨0, 1, 3, 1, 0, 2, 0, 0⟩, 1), (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, 1), (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, 1), (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, 1), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 1)]

private def groups_09_21 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 3, 2], [0, 1, 0, 3, 3, 2], [0, 0, 1, 3, 3, 2], [1, 0, 0, 3, 2, 3],
      [0, 1, 0, 3, 2, 3], [0, 0, 1, 3, 2, 3], [1, 0, 0, 2, 3, 3], [0, 1, 0, 2, 3, 3],
      [0, 0, 1, 2, 3, 3]]),
  ([⟨1, by decide⟩],
    [[3, 3, 2, 1, 0, 0], [3, 2, 3, 1, 0, 0], [2, 3, 3, 1, 0, 0], [3, 3, 2, 0, 1, 0],
      [3, 2, 3, 0, 1, 0], [2, 3, 3, 0, 1, 0], [3, 3, 2, 0, 0, 1], [3, 2, 3, 0, 0, 1],
      [2, 3, 3, 0, 0, 1]])
]

private def tsL8_09_21 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 3, 2, 0, 0⟩, 4), (⟨0, 0, 1, 3, 3, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 3, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 3, 0, 0⟩, 4), (⟨0, 0, 1, 3, 2, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 2, 3, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 3, 0, 0⟩, 4), (⟨0, 0, 1, 2, 3, 3, 0, 0⟩, 4),
    (⟨3, 3, 2, 1, 0, 0, 0, 0⟩, 4), (⟨3, 2, 3, 1, 0, 0, 0, 0⟩, 4), (⟨2, 3, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 3, 2, 0, 1, 0, 0, 0⟩, 4), (⟨3, 2, 3, 0, 1, 0, 0, 0⟩, 4), (⟨2, 3, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 3, 2, 0, 0, 1, 0, 0⟩, 4), (⟨3, 2, 3, 0, 0, 1, 0, 0⟩, 4), (⟨2, 3, 3, 0, 0, 1, 0, 0⟩, 4)]

private def groups_09_22 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 3, 2, 1], [0, 3, 0, 3, 2, 1], [0, 0, 3, 3, 2, 1], [3, 0, 0, 2, 3, 1],
      [0, 3, 0, 2, 3, 1], [0, 0, 3, 2, 3, 1], [3, 0, 0, 3, 1, 2], [0, 3, 0, 3, 1, 2],
      [0, 0, 3, 3, 1, 2], [3, 0, 0, 1, 3, 2], [0, 3, 0, 1, 3, 2], [0, 0, 3, 1, 3, 2],
      [3, 0, 0, 2, 1, 3], [0, 3, 0, 2, 1, 3], [0, 0, 3, 2, 1, 3], [3, 0, 0, 1, 2, 3],
      [0, 3, 0, 1, 2, 3], [0, 0, 3, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 3, 0, 0], [2, 3, 1, 3, 0, 0], [3, 1, 2, 3, 0, 0], [1, 3, 2, 3, 0, 0],
      [2, 1, 3, 3, 0, 0], [1, 2, 3, 3, 0, 0], [3, 2, 1, 0, 3, 0], [2, 3, 1, 0, 3, 0],
      [3, 1, 2, 0, 3, 0], [1, 3, 2, 0, 3, 0], [2, 1, 3, 0, 3, 0], [1, 2, 3, 0, 3, 0],
      [3, 2, 1, 0, 0, 3], [2, 3, 1, 0, 0, 3], [3, 1, 2, 0, 0, 3], [1, 3, 2, 0, 0, 3],
      [2, 1, 3, 0, 0, 3], [1, 2, 3, 0, 0, 3]])
]

private def tsL8_09_22 : List (L8 × Int) :=
  [(⟨3, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 3, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 3, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 3, 3, 1, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 3, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 3, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 3, 0, 0, 0, 0⟩, 2), (⟨2, 3, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 2, 3, 0, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 3, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 3, 0, 0, 0, 0⟩, 2), (⟨1, 2, 3, 3, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 3, 0, 0, 0⟩, 2), (⟨2, 3, 1, 0, 3, 0, 0, 0⟩, 2), (⟨3, 1, 2, 0, 3, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 3, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 3, 0, 0, 0⟩, 2), (⟨1, 2, 3, 0, 3, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 0, 3, 0, 0⟩, 2), (⟨2, 3, 1, 0, 0, 3, 0, 0⟩, 2), (⟨3, 1, 2, 0, 0, 3, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 0, 3, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 3, 0, 0⟩, 2), (⟨1, 2, 3, 0, 0, 3, 0, 0⟩, 2)]

private def groups_09_23 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 1, 0, 3, 2, 0], [1, 3, 0, 3, 2, 0], [3, 0, 1, 3, 2, 0], [0, 3, 1, 3, 2, 0],
      [1, 0, 3, 3, 2, 0], [0, 1, 3, 3, 2, 0], [3, 1, 0, 2, 3, 0], [1, 3, 0, 2, 3, 0],
      [3, 0, 1, 2, 3, 0], [0, 3, 1, 2, 3, 0], [1, 0, 3, 2, 3, 0], [0, 1, 3, 2, 3, 0],
      [3, 1, 0, 3, 0, 2], [1, 3, 0, 3, 0, 2], [3, 0, 1, 3, 0, 2], [0, 3, 1, 3, 0, 2],
      [1, 0, 3, 3, 0, 2], [0, 1, 3, 3, 0, 2], [3, 1, 0, 0, 3, 2], [1, 3, 0, 0, 3, 2],
      [3, 0, 1, 0, 3, 2], [0, 3, 1, 0, 3, 2], [1, 0, 3, 0, 3, 2], [0, 1, 3, 0, 3, 2],
      [3, 1, 0, 2, 0, 3], [1, 3, 0, 2, 0, 3], [3, 0, 1, 2, 0, 3], [0, 3, 1, 2, 0, 3],
      [1, 0, 3, 2, 0, 3], [0, 1, 3, 2, 0, 3], [3, 1, 0, 0, 2, 3], [1, 3, 0, 0, 2, 3],
      [3, 0, 1, 0, 2, 3], [0, 3, 1, 0, 2, 3], [1, 0, 3, 0, 2, 3], [0, 1, 3, 0, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 3, 1, 0], [2, 3, 0, 3, 1, 0], [3, 0, 2, 3, 1, 0], [0, 3, 2, 3, 1, 0],
      [2, 0, 3, 3, 1, 0], [0, 2, 3, 3, 1, 0], [3, 2, 0, 1, 3, 0], [2, 3, 0, 1, 3, 0],
      [3, 0, 2, 1, 3, 0], [0, 3, 2, 1, 3, 0], [2, 0, 3, 1, 3, 0], [0, 2, 3, 1, 3, 0],
      [3, 2, 0, 3, 0, 1], [2, 3, 0, 3, 0, 1], [3, 0, 2, 3, 0, 1], [0, 3, 2, 3, 0, 1],
      [2, 0, 3, 3, 0, 1], [0, 2, 3, 3, 0, 1], [3, 2, 0, 0, 3, 1], [2, 3, 0, 0, 3, 1],
      [3, 0, 2, 0, 3, 1], [0, 3, 2, 0, 3, 1], [2, 0, 3, 0, 3, 1], [0, 2, 3, 0, 3, 1],
      [3, 2, 0, 1, 0, 3], [2, 3, 0, 1, 0, 3], [3, 0, 2, 1, 0, 3], [0, 3, 2, 1, 0, 3],
      [2, 0, 3, 1, 0, 3], [0, 2, 3, 1, 0, 3], [3, 2, 0, 0, 1, 3], [2, 3, 0, 0, 1, 3],
      [3, 0, 2, 0, 1, 3], [0, 3, 2, 0, 1, 3], [2, 0, 3, 0, 1, 3], [0, 2, 3, 0, 1, 3]])
]

private def tsL8_09_23 : List (L8 × Int) :=
  [(⟨3, 1, 0, 3, 2, 0, 0, 0⟩, 1), (⟨1, 3, 0, 3, 2, 0, 0, 0⟩, 1), (⟨3, 0, 1, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 3, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 3, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 3, 2, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 3, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 3, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 3, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 3, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 3, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 3, 0, 2, 0, 0⟩, 1), (⟨1, 3, 0, 3, 0, 2, 0, 0⟩, 1), (⟨3, 0, 1, 3, 0, 2, 0, 0⟩, 1),
    (⟨0, 3, 1, 3, 0, 2, 0, 0⟩, 1), (⟨1, 0, 3, 3, 0, 2, 0, 0⟩, 1), (⟨0, 1, 3, 3, 0, 2, 0, 0⟩, 1),
    (⟨3, 1, 0, 0, 3, 2, 0, 0⟩, 1), (⟨1, 3, 0, 0, 3, 2, 0, 0⟩, 1), (⟨3, 0, 1, 0, 3, 2, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 3, 2, 0, 0⟩, 1), (⟨1, 0, 3, 0, 3, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 3, 2, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 3, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 3, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 3, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 3, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 3, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 3, 0, 0⟩, 1),
    (⟨3, 1, 0, 0, 2, 3, 0, 0⟩, 1), (⟨1, 3, 0, 0, 2, 3, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 3, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 2, 3, 0, 0⟩, 1), (⟨1, 0, 3, 0, 2, 3, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 3, 0, 0⟩, 1),
    (⟨3, 2, 0, 3, 1, 0, 0, 0⟩, 1), (⟨2, 3, 0, 3, 1, 0, 0, 0⟩, 1), (⟨3, 0, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 3, 3, 1, 0, 0, 0⟩, 1), (⟨0, 2, 3, 3, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 3, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 3, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 3, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 3, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 3, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 3, 0, 1, 0, 0⟩, 1), (⟨2, 3, 0, 3, 0, 1, 0, 0⟩, 1), (⟨3, 0, 2, 3, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 3, 0, 1, 0, 0⟩, 1), (⟨2, 0, 3, 3, 0, 1, 0, 0⟩, 1), (⟨0, 2, 3, 3, 0, 1, 0, 0⟩, 1),
    (⟨3, 2, 0, 0, 3, 1, 0, 0⟩, 1), (⟨2, 3, 0, 0, 3, 1, 0, 0⟩, 1), (⟨3, 0, 2, 0, 3, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 0, 3, 1, 0, 0⟩, 1), (⟨2, 0, 3, 0, 3, 1, 0, 0⟩, 1), (⟨0, 2, 3, 0, 3, 1, 0, 0⟩, 1)]
  ++ [(⟨3, 2, 0, 1, 0, 3, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 3, 0, 0⟩, 1),
    (⟨3, 0, 2, 1, 0, 3, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 3, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 3, 0, 0⟩, 1),
    (⟨0, 2, 3, 1, 0, 3, 0, 0⟩, 1), (⟨3, 2, 0, 0, 1, 3, 0, 0⟩, 1), (⟨2, 3, 0, 0, 1, 3, 0, 0⟩, 1),
    (⟨3, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 3, 2, 0, 1, 3, 0, 0⟩, 1), (⟨2, 0, 3, 0, 1, 3, 0, 0⟩, 1),
    (⟨0, 2, 3, 0, 1, 3, 0, 0⟩, 1)]

private def groups_09_24 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1], [1, 0, 0, 2, 3, 1],
      [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2],
      [0, 0, 1, 3, 1, 2], [1, 0, 0, 1, 3, 2], [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2],
      [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3], [1, 0, 0, 1, 2, 3],
      [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 1, 0, 0], [2, 3, 1, 1, 0, 0], [3, 1, 2, 1, 0, 0], [1, 3, 2, 1, 0, 0],
      [2, 1, 3, 1, 0, 0], [1, 2, 3, 1, 0, 0], [3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0],
      [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0], [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1]])
]

private def tsL8_09_24 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 1, 0, 0, 0, 0⟩, 2), (⟨2, 3, 1, 1, 0, 0, 0, 0⟩, 2), (⟨3, 1, 2, 1, 0, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 1, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 1, 0, 0, 0, 0⟩, 2), (⟨1, 2, 3, 1, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 2), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 2), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 2), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 2), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 2), (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 2), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 2)]

private def groups_09_25 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1], [0, 0, 2, 3, 1, 1], [2, 0, 0, 1, 3, 1],
      [0, 2, 0, 1, 3, 1], [0, 0, 2, 1, 3, 1], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3],
      [0, 0, 2, 1, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 1, 2, 0, 0], [1, 3, 1, 2, 0, 0], [1, 1, 3, 2, 0, 0], [3, 1, 1, 0, 2, 0],
      [1, 3, 1, 0, 2, 0], [1, 1, 3, 0, 2, 0], [3, 1, 1, 0, 0, 2], [1, 3, 1, 0, 0, 2],
      [1, 1, 3, 0, 0, 2]])
]

private def tsL8_09_25 : List (L8 × Int) :=
  [(⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 4), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 4), (⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 4), (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 4), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 4),
    (⟨3, 1, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 3, 1, 2, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 2, 0, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 3, 1, 0, 2, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 2, 0, 0, 0⟩, 4),
    (⟨3, 1, 1, 0, 0, 2, 0, 0⟩, 4), (⟨1, 3, 1, 0, 0, 2, 0, 0⟩, 4), (⟨1, 1, 3, 0, 0, 2, 0, 0⟩, 4)]

private def groups_09_26 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0], [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0],
      [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0], [2, 1, 0, 1, 3, 0], [1, 2, 0, 1, 3, 0],
      [2, 0, 1, 1, 3, 0], [0, 2, 1, 1, 3, 0], [1, 0, 2, 1, 3, 0], [0, 1, 2, 1, 3, 0],
      [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1], [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1],
      [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1], [2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1],
      [2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1], [1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1],
      [2, 1, 0, 1, 0, 3], [1, 2, 0, 1, 0, 3], [2, 0, 1, 1, 0, 3], [0, 2, 1, 1, 0, 3],
      [1, 0, 2, 1, 0, 3], [0, 1, 2, 1, 0, 3], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [3, 1, 0, 1, 2, 0], [1, 3, 0, 1, 2, 0],
      [3, 0, 1, 1, 2, 0], [0, 3, 1, 1, 2, 0], [1, 0, 3, 1, 2, 0], [0, 1, 3, 1, 2, 0],
      [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1],
      [3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1], [1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1],
      [3, 1, 0, 1, 0, 2], [1, 3, 0, 1, 0, 2], [3, 0, 1, 1, 0, 2], [0, 3, 1, 1, 0, 2],
      [1, 0, 3, 1, 0, 2], [0, 1, 3, 1, 0, 2], [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2],
      [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2], [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2]])
]

private def tsL8_09_26 : List (L8 × Int) :=
  [(⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 1, 3, 0, 0, 0⟩, 1), (⟨1, 2, 0, 1, 3, 0, 0, 0⟩, 1), (⟨2, 0, 1, 1, 3, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 1, 3, 0, 0, 0⟩, 1), (⟨1, 0, 2, 1, 3, 0, 0, 0⟩, 1), (⟨0, 1, 2, 1, 3, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1),
    (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 1), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 1),
    (⟨2, 1, 0, 1, 0, 3, 0, 0⟩, 1), (⟨1, 2, 0, 1, 0, 3, 0, 0⟩, 1), (⟨2, 0, 1, 1, 0, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 1, 0, 3, 0, 0⟩, 1), (⟨1, 0, 2, 1, 0, 3, 0, 0⟩, 1), (⟨0, 1, 2, 1, 0, 3, 0, 0⟩, 1),
    (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 1), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 1, 2, 0, 0, 0⟩, 1), (⟨1, 3, 0, 1, 2, 0, 0, 0⟩, 1), (⟨3, 0, 1, 1, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 1, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 1, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 1, 2, 0, 0, 0⟩, 1),
    (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 1), (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 1), (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨3, 1, 0, 0, 2, 1, 0, 0⟩, 1), (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, 1), (⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 1)]
  ++ [(⟨3, 1, 0, 1, 0, 2, 0, 0⟩, 1), (⟨1, 3, 0, 1, 0, 2, 0, 0⟩, 1),
    (⟨3, 0, 1, 1, 0, 2, 0, 0⟩, 1), (⟨0, 3, 1, 1, 0, 2, 0, 0⟩, 1), (⟨1, 0, 3, 1, 0, 2, 0, 0⟩, 1),
    (⟨0, 1, 3, 1, 0, 2, 0, 0⟩, 1), (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, 1), (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, 1), (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, 1), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 1)]

private def groups_09_27 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 2], [0, 1, 0, 3, 2, 2], [0, 0, 1, 3, 2, 2], [1, 0, 0, 2, 3, 2],
      [0, 1, 0, 2, 3, 2], [0, 0, 1, 2, 3, 2], [1, 0, 0, 2, 2, 3], [0, 1, 0, 2, 2, 3],
      [0, 0, 1, 2, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 2, 1, 0, 0], [2, 3, 2, 1, 0, 0], [2, 2, 3, 1, 0, 0], [3, 2, 2, 0, 1, 0],
      [2, 3, 2, 0, 1, 0], [2, 2, 3, 0, 1, 0], [3, 2, 2, 0, 0, 1], [2, 3, 2, 0, 0, 1],
      [2, 2, 3, 0, 0, 1]])
]

private def tsL8_09_27 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 2, 0, 0⟩, 4), (⟨0, 1, 0, 3, 2, 2, 0, 0⟩, 4), (⟨0, 0, 1, 3, 2, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 2, 3, 2, 0, 0⟩, 4), (⟨0, 1, 0, 2, 3, 2, 0, 0⟩, 4), (⟨0, 0, 1, 2, 3, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 2, 2, 3, 0, 0⟩, 4), (⟨0, 1, 0, 2, 2, 3, 0, 0⟩, 4), (⟨0, 0, 1, 2, 2, 3, 0, 0⟩, 4),
    (⟨3, 2, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 3, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 2, 3, 1, 0, 0, 0, 0⟩, 4),
    (⟨3, 2, 2, 0, 1, 0, 0, 0⟩, 4), (⟨2, 3, 2, 0, 1, 0, 0, 0⟩, 4), (⟨2, 2, 3, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 2, 2, 0, 0, 1, 0, 0⟩, 4), (⟨2, 3, 2, 0, 0, 1, 0, 0⟩, 4), (⟨2, 2, 3, 0, 0, 1, 0, 0⟩, 4)]

private def groups_09_28 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 3, 2, 1], [0, 2, 0, 3, 2, 1], [0, 0, 2, 3, 2, 1], [2, 0, 0, 2, 3, 1],
      [0, 2, 0, 2, 3, 1], [0, 0, 2, 2, 3, 1], [2, 0, 0, 3, 1, 2], [0, 2, 0, 3, 1, 2],
      [0, 0, 2, 3, 1, 2], [2, 0, 0, 1, 3, 2], [0, 2, 0, 1, 3, 2], [0, 0, 2, 1, 3, 2],
      [2, 0, 0, 2, 1, 3], [0, 2, 0, 2, 1, 3], [0, 0, 2, 2, 1, 3], [2, 0, 0, 1, 2, 3],
      [0, 2, 0, 1, 2, 3], [0, 0, 2, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 2, 0, 0], [2, 3, 1, 2, 0, 0], [3, 1, 2, 2, 0, 0], [1, 3, 2, 2, 0, 0],
      [2, 1, 3, 2, 0, 0], [1, 2, 3, 2, 0, 0], [3, 2, 1, 0, 2, 0], [2, 3, 1, 0, 2, 0],
      [3, 1, 2, 0, 2, 0], [1, 3, 2, 0, 2, 0], [2, 1, 3, 0, 2, 0], [1, 2, 3, 0, 2, 0],
      [3, 2, 1, 0, 0, 2], [2, 3, 1, 0, 0, 2], [3, 1, 2, 0, 0, 2], [1, 3, 2, 0, 0, 2],
      [2, 1, 3, 0, 0, 2], [1, 2, 3, 0, 0, 2]])
]

private def tsL8_09_28 : List (L8 × Int) :=
  [(⟨2, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 2, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 3, 2, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 2, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 2, 3, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 2, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 2, 3, 1, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 2, 1, 3, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 2, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 2, 2, 1, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 2, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 3, 1, 2, 0, 0, 0, 0⟩, 2), (⟨3, 1, 2, 2, 0, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 2, 0, 0, 0, 0⟩, 2), (⟨1, 2, 3, 2, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 2, 0, 0, 0⟩, 2), (⟨2, 3, 1, 0, 2, 0, 0, 0⟩, 2), (⟨3, 1, 2, 0, 2, 0, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 2, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 2, 0, 0, 0⟩, 2), (⟨1, 2, 3, 0, 2, 0, 0, 0⟩, 2),
    (⟨3, 2, 1, 0, 0, 2, 0, 0⟩, 2), (⟨2, 3, 1, 0, 0, 2, 0, 0⟩, 2), (⟨3, 1, 2, 0, 0, 2, 0, 0⟩, 2),
    (⟨1, 3, 2, 0, 0, 2, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 2, 0, 0⟩, 2), (⟨1, 2, 3, 0, 0, 2, 0, 0⟩, 2)]

private def groups_09_29 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 2, 2, 1], [0, 3, 0, 2, 2, 1], [0, 0, 3, 2, 2, 1], [3, 0, 0, 2, 1, 2],
      [0, 3, 0, 2, 1, 2], [0, 0, 3, 2, 1, 2], [3, 0, 0, 1, 2, 2], [0, 3, 0, 1, 2, 2],
      [0, 0, 3, 1, 2, 2]]),
  ([⟨1, by decide⟩],
    [[2, 2, 1, 3, 0, 0], [2, 1, 2, 3, 0, 0], [1, 2, 2, 3, 0, 0], [2, 2, 1, 0, 3, 0],
      [2, 1, 2, 0, 3, 0], [1, 2, 2, 0, 3, 0], [2, 2, 1, 0, 0, 3], [2, 1, 2, 0, 0, 3],
      [1, 2, 2, 0, 0, 3]])
]

private def tsL8_09_29 : List (L8 × Int) :=
  [(⟨3, 0, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 3, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 0, 3, 2, 2, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 3, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 0, 3, 2, 1, 2, 0, 0⟩, 4),
    (⟨3, 0, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 3, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 0, 3, 1, 2, 2, 0, 0⟩, 4),
    (⟨2, 2, 1, 3, 0, 0, 0, 0⟩, 4), (⟨2, 1, 2, 3, 0, 0, 0, 0⟩, 4), (⟨1, 2, 2, 3, 0, 0, 0, 0⟩, 4),
    (⟨2, 2, 1, 0, 3, 0, 0, 0⟩, 4), (⟨2, 1, 2, 0, 3, 0, 0, 0⟩, 4), (⟨1, 2, 2, 0, 3, 0, 0, 0⟩, 4),
    (⟨2, 2, 1, 0, 0, 3, 0, 0⟩, 4), (⟨2, 1, 2, 0, 0, 3, 0, 0⟩, 4), (⟨1, 2, 2, 0, 0, 3, 0, 0⟩, 4)]

private def groups_09_30 : List (List (Fin outer_09.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 1, 0, 3, 2, 0], [1, 2, 0, 3, 2, 0], [2, 0, 1, 3, 2, 0], [0, 2, 1, 3, 2, 0],
      [1, 0, 2, 3, 2, 0], [0, 1, 2, 3, 2, 0], [2, 1, 0, 2, 3, 0], [1, 2, 0, 2, 3, 0],
      [2, 0, 1, 2, 3, 0], [0, 2, 1, 2, 3, 0], [1, 0, 2, 2, 3, 0], [0, 1, 2, 2, 3, 0],
      [2, 1, 0, 3, 0, 2], [1, 2, 0, 3, 0, 2], [2, 0, 1, 3, 0, 2], [0, 2, 1, 3, 0, 2],
      [1, 0, 2, 3, 0, 2], [0, 1, 2, 3, 0, 2], [2, 1, 0, 0, 3, 2], [1, 2, 0, 0, 3, 2],
      [2, 0, 1, 0, 3, 2], [0, 2, 1, 0, 3, 2], [1, 0, 2, 0, 3, 2], [0, 1, 2, 0, 3, 2],
      [2, 1, 0, 2, 0, 3], [1, 2, 0, 2, 0, 3], [2, 0, 1, 2, 0, 3], [0, 2, 1, 2, 0, 3],
      [1, 0, 2, 2, 0, 3], [0, 1, 2, 2, 0, 3], [2, 1, 0, 0, 2, 3], [1, 2, 0, 0, 2, 3],
      [2, 0, 1, 0, 2, 3], [0, 2, 1, 0, 2, 3], [1, 0, 2, 0, 2, 3], [0, 1, 2, 0, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 2, 1, 0], [2, 3, 0, 2, 1, 0], [3, 0, 2, 2, 1, 0], [0, 3, 2, 2, 1, 0],
      [2, 0, 3, 2, 1, 0], [0, 2, 3, 2, 1, 0], [3, 2, 0, 1, 2, 0], [2, 3, 0, 1, 2, 0],
      [3, 0, 2, 1, 2, 0], [0, 3, 2, 1, 2, 0], [2, 0, 3, 1, 2, 0], [0, 2, 3, 1, 2, 0],
      [3, 2, 0, 2, 0, 1], [2, 3, 0, 2, 0, 1], [3, 0, 2, 2, 0, 1], [0, 3, 2, 2, 0, 1],
      [2, 0, 3, 2, 0, 1], [0, 2, 3, 2, 0, 1], [3, 2, 0, 0, 2, 1], [2, 3, 0, 0, 2, 1],
      [3, 0, 2, 0, 2, 1], [0, 3, 2, 0, 2, 1], [2, 0, 3, 0, 2, 1], [0, 2, 3, 0, 2, 1],
      [3, 2, 0, 1, 0, 2], [2, 3, 0, 1, 0, 2], [3, 0, 2, 1, 0, 2], [0, 3, 2, 1, 0, 2],
      [2, 0, 3, 1, 0, 2], [0, 2, 3, 1, 0, 2], [3, 2, 0, 0, 1, 2], [2, 3, 0, 0, 1, 2],
      [3, 0, 2, 0, 1, 2], [0, 3, 2, 0, 1, 2], [2, 0, 3, 0, 1, 2], [0, 2, 3, 0, 1, 2]])
]

private def tsL8_09_30 : List (L8 × Int) :=
  [(⟨2, 1, 0, 3, 2, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 2, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 2, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 2, 0, 0, 0⟩, 1), (⟨0, 1, 2, 3, 2, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 2, 3, 0, 0, 0⟩, 1), (⟨1, 2, 0, 2, 3, 0, 0, 0⟩, 1), (⟨2, 0, 1, 2, 3, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 2, 3, 0, 0, 0⟩, 1), (⟨1, 0, 2, 2, 3, 0, 0, 0⟩, 1), (⟨0, 1, 2, 2, 3, 0, 0, 0⟩, 1),
    (⟨2, 1, 0, 3, 0, 2, 0, 0⟩, 1), (⟨1, 2, 0, 3, 0, 2, 0, 0⟩, 1), (⟨2, 0, 1, 3, 0, 2, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 0, 2, 0, 0⟩, 1), (⟨1, 0, 2, 3, 0, 2, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 2, 0, 0⟩, 1),
    (⟨2, 1, 0, 0, 3, 2, 0, 0⟩, 1), (⟨1, 2, 0, 0, 3, 2, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 2, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 2, 0, 0⟩, 1), (⟨1, 0, 2, 0, 3, 2, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 2, 0, 0⟩, 1),
    (⟨2, 1, 0, 2, 0, 3, 0, 0⟩, 1), (⟨1, 2, 0, 2, 0, 3, 0, 0⟩, 1), (⟨2, 0, 1, 2, 0, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 2, 0, 3, 0, 0⟩, 1), (⟨1, 0, 2, 2, 0, 3, 0, 0⟩, 1), (⟨0, 1, 2, 2, 0, 3, 0, 0⟩, 1),
    (⟨2, 1, 0, 0, 2, 3, 0, 0⟩, 1), (⟨1, 2, 0, 0, 2, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 2, 3, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 2, 3, 0, 0⟩, 1), (⟨1, 0, 2, 0, 2, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 2, 3, 0, 0⟩, 1),
    (⟨3, 2, 0, 2, 1, 0, 0, 0⟩, 1), (⟨2, 3, 0, 2, 1, 0, 0, 0⟩, 1), (⟨3, 0, 2, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 2, 1, 0, 0, 0⟩, 1), (⟨2, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 2, 3, 2, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 1, 2, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 2, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 2, 1, 2, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 2, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 2, 0, 0, 0⟩, 1),
    (⟨3, 2, 0, 2, 0, 1, 0, 0⟩, 1), (⟨2, 3, 0, 2, 0, 1, 0, 0⟩, 1), (⟨3, 0, 2, 2, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 2, 0, 1, 0, 0⟩, 1), (⟨2, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 2, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨3, 2, 0, 0, 2, 1, 0, 0⟩, 1), (⟨2, 3, 0, 0, 2, 1, 0, 0⟩, 1), (⟨3, 0, 2, 0, 2, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 0, 2, 1, 0, 0⟩, 1), (⟨2, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 2, 3, 0, 2, 1, 0, 0⟩, 1)]
  ++ [(⟨3, 2, 0, 1, 0, 2, 0, 0⟩, 1), (⟨2, 3, 0, 1, 0, 2, 0, 0⟩, 1),
    (⟨3, 0, 2, 1, 0, 2, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 2, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 2, 0, 0⟩, 1),
    (⟨0, 2, 3, 1, 0, 2, 0, 0⟩, 1), (⟨3, 2, 0, 0, 1, 2, 0, 0⟩, 1), (⟨2, 3, 0, 0, 1, 2, 0, 0⟩, 1),
    (⟨3, 0, 2, 0, 1, 2, 0, 0⟩, 1), (⟨0, 3, 2, 0, 1, 2, 0, 0⟩, 1), (⟨2, 0, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨0, 2, 3, 0, 1, 2, 0, 0⟩, 1)]

private def groups_09 (i : Fin 31) : List (List (Fin outer_09.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_09_0
  | 1 => groups_09_1
  | 2 => groups_09_2
  | 3 => groups_09_3
  | 4 => groups_09_4
  | 5 => groups_09_5
  | 6 => groups_09_6
  | 7 => groups_09_7
  | 8 => groups_09_8
  | 9 => groups_09_9
  | 10 => groups_09_10
  | 11 => groups_09_11
  | 12 => groups_09_12
  | 13 => groups_09_13
  | 14 => groups_09_14
  | 15 => groups_09_15
  | 16 => groups_09_16
  | 17 => groups_09_17
  | 18 => groups_09_18
  | 19 => groups_09_19
  | 20 => groups_09_20
  | 21 => groups_09_21
  | 22 => groups_09_22
  | 23 => groups_09_23
  | 24 => groups_09_24
  | 25 => groups_09_25
  | 26 => groups_09_26
  | 27 => groups_09_27
  | 28 => groups_09_28
  | 29 => groups_09_29
  | _ => groups_09_30

def tsL8_09 (i : Fin 31) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_09_0
  | 1 => tsL8_09_1
  | 2 => tsL8_09_2
  | 3 => tsL8_09_3
  | 4 => tsL8_09_4
  | 5 => tsL8_09_5
  | 6 => tsL8_09_6
  | 7 => tsL8_09_7
  | 8 => tsL8_09_8
  | 9 => tsL8_09_9
  | 10 => tsL8_09_10
  | 11 => tsL8_09_11
  | 12 => tsL8_09_12
  | 13 => tsL8_09_13
  | 14 => tsL8_09_14
  | 15 => tsL8_09_15
  | 16 => tsL8_09_16
  | 17 => tsL8_09_17
  | 18 => tsL8_09_18
  | 19 => tsL8_09_19
  | 20 => tsL8_09_20
  | 21 => tsL8_09_21
  | 22 => tsL8_09_22
  | 23 => tsL8_09_23
  | 24 => tsL8_09_24
  | 25 => tsL8_09_25
  | 26 => tsL8_09_26
  | 27 => tsL8_09_27
  | 28 => tsL8_09_28
  | 29 => tsL8_09_29
  | _ => tsL8_09_30

def trLen_09 (i : Fin 31) : ℕ :=
  match i.1 with
  | 0 => 2
  | 1 => 18
  | 2 => 6
  | 3 => 36
  | 4 => 18
  | 5 => 6
  | 6 => 36
  | 7 => 18
  | 8 => 12
  | 9 => 36
  | 10 => 36
  | 11 => 6
  | 12 => 18
  | 13 => 36
  | 14 => 18
  | 15 => 18
  | 16 => 36
  | 17 => 36
  | 18 => 18
  | 19 => 18
  | 20 => 72
  | 21 => 18
  | 22 => 36
  | 23 => 72
  | 24 => 36
  | 25 => 18
  | 26 => 72
  | 27 => 18
  | 28 => 36
  | 29 => 18
  | _ => 72

private lemma meta_09_ok :
    (List.finRange dim_09).all (fun i ↦
      decide ((eds_09 i).length == 5) &&
      (eds_09 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_09 i == toL8 (legs_09 i)) &&
      decide (kL_09 i == graphKey8 ((eds_09 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_09 i == graphKey8 ((eds_09 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_09_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22
    ] : List (Fin dim_09))).all (fun j ↦
      checkOrbitGroupsFast blockOf_09 outer_09
        (legs_09 j) (groups_09 j) &&
      decide (tsL8_09 j ==
        (buildTermsRInt blockOf_09 outer_09
          (groups_09 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

private lemma orbChunk_09_1_ok :
    (([
      23, 24, 25, 26, 27, 28, 29, 30
    ] : List (Fin dim_09))).all (fun j ↦
      checkOrbitGroupsFast blockOf_09 outer_09
        (legs_09 j) (groups_09 j) &&
      decide (tsL8_09 j ==
        (buildTermsRInt blockOf_09 outer_09
          (groups_09 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_09_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_09))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_09)
        (expected : List (ℕ × Int)),
        checkPairGo root q_09 (Nat.add (kL_09 i) (kR_09 j))
          (legsL8_09 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_09 j) = true →
        (normDen_09 : ℝ) * gramVal F H χ (eds_09 i) (legs_09 i)
          (eds_09 j) (legs_09 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_09 outer_09 outer_09_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_09_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_09 outer_09
      (legs_09 j) (groups_09 j) = true ∧
      tsL8_09 j = (buildTermsRInt blockOf_09 outer_09
        (groups_09 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    fin_cases j
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨0, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨1, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨2, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨3, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨4, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨5, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨6, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨7, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨8, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨9, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨10, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨11, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨12, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨13, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨14, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨15, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨16, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨17, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨18, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨19, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨20, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨21, by decide⟩ (by decide)
    · have hc := orbChunk_09_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨22, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨23, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨24, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨25, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨26, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨27, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨28, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨29, by decide⟩ (by decide)
    · have hc := orbChunk_09_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨30, by decide⟩ (by decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_09_eq, hgv F (eds_09 i) (legs_09 i)
    (eds_09 j) (legs_09 j) (groups_09 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_09 outer_09
      outer_09_valid (eds_09 i) (legs_09 i)
      (eds_09 j) (legs_09 j) (groups_09 j) hcg]
  have hlen : (eds_09 i).length + (eds_09 j).length + q_09 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_09 i)
    (legs_09 i) (eds_09 j) hlen hloop_i hloop_j
    (Nat.add (kL_09 i) (kR_09 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_09 outer_09 (groups_09 j))
    (tsL8_09 j) horb.2 expected hok

/-! ### Block b10 (q6_33_minus, q=6, dim=17, normDen=72) -/

abbrev q_10 : ℕ := 6
abbrev dim_10 : ℕ := 17
abbrev normDen_10 : ℕ := 72

def blockOf_10 (t : Fin 6) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1

def outer_10 : List (List (Fin 6) × Int) := [
  ([0, 1, 2, 3, 4, 5], 1),
  ([3, 4, 5, 0, 1, 2], -1)
]

lemma outer_10_valid : isValidOuter blockOf_10 outer_10 = true := by
  decide +kernel

lemma normDen_10_eq : ginCard blockOf_10 * outer_10.length = normDen_10 := by
  decide +kernel

def eds_10 (i : Fin 17) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 2 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 3 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 4 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 5 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 6 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 7 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 8 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 9 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 10 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 11 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 12 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 13 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 14 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 15 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]

def legs_10 (i : Fin 17) : Fin 6 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 2
  | 1 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 1 | _ => 2
  | 2 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 0 | 4 => 1 | _ => 1
  | 3 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 3
  | 4 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 1 | _ => 3
  | 5 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 0 | 4 => 1 | _ => 1
  | 6 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 7 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 2 | _ => 3
  | 8 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 0 | 4 => 1 | _ => 2
  | 9 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 3 | _ => 3
  | 10 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 0 | 4 => 3 | _ => 3
  | 11 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 0 | 4 => 1 | _ => 3
  | 12 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2
  | 13 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 14 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 1 | 4 => 2 | _ => 3
  | 15 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | _ => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 1 | 4 => 2 | _ => 3

def legsL8_10 (i : Fin 17) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 1, 2, 0, 0⟩
  | 1 => ⟨0, 0, 1, 0, 1, 2, 0, 0⟩
  | 2 => ⟨0, 0, 2, 0, 1, 1, 0, 0⟩
  | 3 => ⟨0, 0, 0, 1, 1, 3, 0, 0⟩
  | 4 => ⟨0, 0, 1, 0, 1, 3, 0, 0⟩
  | 5 => ⟨0, 0, 3, 0, 1, 1, 0, 0⟩
  | 6 => ⟨0, 0, 0, 1, 2, 3, 0, 0⟩
  | 7 => ⟨0, 0, 1, 0, 2, 3, 0, 0⟩
  | 8 => ⟨0, 0, 3, 0, 1, 2, 0, 0⟩
  | 9 => ⟨0, 0, 0, 1, 3, 3, 0, 0⟩
  | 10 => ⟨0, 0, 1, 0, 3, 3, 0, 0⟩
  | 11 => ⟨0, 0, 3, 0, 1, 3, 0, 0⟩
  | 12 => ⟨0, 0, 1, 1, 2, 2, 0, 0⟩
  | 13 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 14 => ⟨0, 0, 3, 1, 2, 3, 0, 0⟩
  | 15 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | _ => ⟨0, 0, 2, 1, 2, 3, 0, 0⟩

def kL_10 (i : Fin 17) : ℕ :=
  match i.1 with
  | 0 => 73786977428709573632
  | 1 => 73786977428709573632
  | 2 => 73786977428709573632
  | 3 => 73786976363557684224
  | 4 => 73786976363557684224
  | 5 => 73786976363557684224
  | 6 => 36893489315650208768
  | 7 => 36893489315650208768
  | 8 => 36893489315650208768
  | 9 => 36893488250498319360
  | 10 => 36893488250498319360
  | 11 => 36893488250498319360
  | 12 => 36893489281290471424
  | 13 => 36893488216138582016
  | 14 => 103079217152
  | 15 => 36893489281290470432
  | _ => 2233382994976

def kR_10 (i : Fin 17) : ℕ :=
  match i.1 with
  | 0 => 88517279923304902724283223565248986349568
  | 1 => 88517279923304902724283223565248986349568
  | 2 => 88517279923304902724283223565248986349568
  | 3 => 87198685751486266178362646961450884530176
  | 4 => 87198685751486266178362646961450884530176
  | 5 => 87198685751486266178362646961450884530176
  | 6 => 45003672253289896708904195639911626309632
  | 7 => 45003672253289896708904195639911626309632
  | 8 => 45003672253289896708904195639911626309632
  | 9 => 43685078081471260162983619036113524490240
  | 10 => 43685078081471260162983619036113524490240
  | 11 => 43685078081471260162983619036113524490240
  | 12 => 44962466185420564316844177621042935627776
  | 13 => 43643872013601927770923601017244833808384
  | 14 => 130264343586921755544573091907473768448
  | 15 => 44961178495799647679592302057953289043968
  | _ => 2766164997603278210133850736414030823424

private def groups_10_0 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 2, 1, 1], [0, 0, 0, 1, 2, 1], [0, 0, 0, 1, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 0, 0, 0], [1, 2, 1, 0, 0, 0], [1, 1, 2, 0, 0, 0]])
]

private def tsL8_10_0 : List (L8 × Int) :=
  [(⟨0, 0, 0, 2, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 2, 1, 0, 0⟩, 12),
    (⟨0, 0, 0, 1, 1, 2, 0, 0⟩, 12), (⟨2, 1, 1, 0, 0, 0, 0, 0⟩, -12),
    (⟨1, 2, 1, 0, 0, 0, 0, 0⟩, -12), (⟨1, 1, 2, 0, 0, 0, 0, 0⟩, -12)]

private def groups_10_1 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 2, 1, 0], [0, 1, 0, 2, 1, 0], [0, 0, 1, 2, 1, 0], [1, 0, 0, 1, 2, 0],
      [0, 1, 0, 1, 2, 0], [0, 0, 1, 1, 2, 0], [1, 0, 0, 2, 0, 1], [0, 1, 0, 2, 0, 1],
      [0, 0, 1, 2, 0, 1], [1, 0, 0, 0, 2, 1], [0, 1, 0, 0, 2, 1], [0, 0, 1, 0, 2, 1],
      [1, 0, 0, 1, 0, 2], [0, 1, 0, 1, 0, 2], [0, 0, 1, 1, 0, 2], [1, 0, 0, 0, 1, 2],
      [0, 1, 0, 0, 1, 2], [0, 0, 1, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 1, 0, 0], [1, 2, 0, 1, 0, 0], [2, 0, 1, 1, 0, 0], [0, 2, 1, 1, 0, 0],
      [1, 0, 2, 1, 0, 0], [0, 1, 2, 1, 0, 0], [2, 1, 0, 0, 1, 0], [1, 2, 0, 0, 1, 0],
      [2, 0, 1, 0, 1, 0], [0, 2, 1, 0, 1, 0], [1, 0, 2, 0, 1, 0], [0, 1, 2, 0, 1, 0],
      [2, 1, 0, 0, 0, 1], [1, 2, 0, 0, 0, 1], [2, 0, 1, 0, 0, 1], [0, 2, 1, 0, 0, 1],
      [1, 0, 2, 0, 0, 1], [0, 1, 2, 0, 0, 1]])
]

private def tsL8_10_1 : List (L8 × Int) :=
  [(⟨1, 0, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 1, 2, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 0, 1, 1, 0, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 0, 0, 0, 0⟩, -2), (⟨1, 2, 0, 1, 0, 0, 0, 0⟩, -2),
    (⟨2, 0, 1, 1, 0, 0, 0, 0⟩, -2), (⟨0, 2, 1, 1, 0, 0, 0, 0⟩, -2),
    (⟨1, 0, 2, 1, 0, 0, 0, 0⟩, -2), (⟨0, 1, 2, 1, 0, 0, 0, 0⟩, -2),
    (⟨2, 1, 0, 0, 1, 0, 0, 0⟩, -2), (⟨1, 2, 0, 0, 1, 0, 0, 0⟩, -2),
    (⟨2, 0, 1, 0, 1, 0, 0, 0⟩, -2), (⟨0, 2, 1, 0, 1, 0, 0, 0⟩, -2),
    (⟨1, 0, 2, 0, 1, 0, 0, 0⟩, -2), (⟨0, 1, 2, 0, 1, 0, 0, 0⟩, -2),
    (⟨2, 1, 0, 0, 0, 1, 0, 0⟩, -2), (⟨1, 2, 0, 0, 0, 1, 0, 0⟩, -2),
    (⟨2, 0, 1, 0, 0, 1, 0, 0⟩, -2), (⟨0, 2, 1, 0, 0, 1, 0, 0⟩, -2),
    (⟨1, 0, 2, 0, 0, 1, 0, 0⟩, -2), (⟨0, 1, 2, 0, 0, 1, 0, 0⟩, -2)]

private def groups_10_2 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 1, 1, 0], [0, 2, 0, 1, 1, 0], [0, 0, 2, 1, 1, 0], [2, 0, 0, 1, 0, 1],
      [0, 2, 0, 1, 0, 1], [0, 0, 2, 1, 0, 1], [2, 0, 0, 0, 1, 1], [0, 2, 0, 0, 1, 1],
      [0, 0, 2, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 2, 0, 0], [1, 0, 1, 2, 0, 0], [0, 1, 1, 2, 0, 0], [1, 1, 0, 0, 2, 0],
      [1, 0, 1, 0, 2, 0], [0, 1, 1, 0, 2, 0], [1, 1, 0, 0, 0, 2], [1, 0, 1, 0, 0, 2],
      [0, 1, 1, 0, 0, 2]])
]

private def tsL8_10_2 : List (L8 × Int) :=
  [(⟨2, 0, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 2, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 2, 1, 1, 0, 0, 0⟩, 4),
    (⟨2, 0, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 2, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 0, 2, 1, 0, 1, 0, 0⟩, 4),
    (⟨2, 0, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 2, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 0, 1, 1, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 0, 0, 0, 0⟩, -4), (⟨1, 0, 1, 2, 0, 0, 0, 0⟩, -4),
    (⟨0, 1, 1, 2, 0, 0, 0, 0⟩, -4), (⟨1, 1, 0, 0, 2, 0, 0, 0⟩, -4),
    (⟨1, 0, 1, 0, 2, 0, 0, 0⟩, -4), (⟨0, 1, 1, 0, 2, 0, 0, 0⟩, -4),
    (⟨1, 1, 0, 0, 0, 2, 0, 0⟩, -4), (⟨1, 0, 1, 0, 0, 2, 0, 0⟩, -4),
    (⟨0, 1, 1, 0, 0, 2, 0, 0⟩, -4)]

private def groups_10_3 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 3, 1, 1], [0, 0, 0, 1, 3, 1], [0, 0, 0, 1, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 1, 0, 0, 0], [1, 3, 1, 0, 0, 0], [1, 1, 3, 0, 0, 0]])
]

private def tsL8_10_3 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 1, 1, 0, 0⟩, 12), (⟨0, 0, 0, 1, 3, 1, 0, 0⟩, 12),
    (⟨0, 0, 0, 1, 1, 3, 0, 0⟩, 12), (⟨3, 1, 1, 0, 0, 0, 0, 0⟩, -12),
    (⟨1, 3, 1, 0, 0, 0, 0, 0⟩, -12), (⟨1, 1, 3, 0, 0, 0, 0, 0⟩, -12)]

private def groups_10_4 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 1, 0], [0, 1, 0, 3, 1, 0], [0, 0, 1, 3, 1, 0], [1, 0, 0, 1, 3, 0],
      [0, 1, 0, 1, 3, 0], [0, 0, 1, 1, 3, 0], [1, 0, 0, 3, 0, 1], [0, 1, 0, 3, 0, 1],
      [0, 0, 1, 3, 0, 1], [1, 0, 0, 0, 3, 1], [0, 1, 0, 0, 3, 1], [0, 0, 1, 0, 3, 1],
      [1, 0, 0, 1, 0, 3], [0, 1, 0, 1, 0, 3], [0, 0, 1, 1, 0, 3], [1, 0, 0, 0, 1, 3],
      [0, 1, 0, 0, 1, 3], [0, 0, 1, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 1, 0, 0], [1, 3, 0, 1, 0, 0], [3, 0, 1, 1, 0, 0], [0, 3, 1, 1, 0, 0],
      [1, 0, 3, 1, 0, 0], [0, 1, 3, 1, 0, 0], [3, 1, 0, 0, 1, 0], [1, 3, 0, 0, 1, 0],
      [3, 0, 1, 0, 1, 0], [0, 3, 1, 0, 1, 0], [1, 0, 3, 0, 1, 0], [0, 1, 3, 0, 1, 0],
      [3, 1, 0, 0, 0, 1], [1, 3, 0, 0, 0, 1], [3, 0, 1, 0, 0, 1], [0, 3, 1, 0, 0, 1],
      [1, 0, 3, 0, 0, 1], [0, 1, 3, 0, 0, 1]])
]

private def tsL8_10_4 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 1, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 1, 3, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 0, 1, 1, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 3, 0, 0⟩, 2),
    (⟨3, 1, 0, 1, 0, 0, 0, 0⟩, -2), (⟨1, 3, 0, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 0, 1, 1, 0, 0, 0, 0⟩, -2), (⟨0, 3, 1, 1, 0, 0, 0, 0⟩, -2),
    (⟨1, 0, 3, 1, 0, 0, 0, 0⟩, -2), (⟨0, 1, 3, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 1, 0, 0, 1, 0, 0, 0⟩, -2), (⟨1, 3, 0, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 0, 1, 0, 1, 0, 0, 0⟩, -2), (⟨0, 3, 1, 0, 1, 0, 0, 0⟩, -2),
    (⟨1, 0, 3, 0, 1, 0, 0, 0⟩, -2), (⟨0, 1, 3, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 1, 0, 0, 0, 1, 0, 0⟩, -2), (⟨1, 3, 0, 0, 0, 1, 0, 0⟩, -2),
    (⟨3, 0, 1, 0, 0, 1, 0, 0⟩, -2), (⟨0, 3, 1, 0, 0, 1, 0, 0⟩, -2),
    (⟨1, 0, 3, 0, 0, 1, 0, 0⟩, -2), (⟨0, 1, 3, 0, 0, 1, 0, 0⟩, -2)]

private def groups_10_5 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 1, 1, 0], [0, 3, 0, 1, 1, 0], [0, 0, 3, 1, 1, 0], [3, 0, 0, 1, 0, 1],
      [0, 3, 0, 1, 0, 1], [0, 0, 3, 1, 0, 1], [3, 0, 0, 0, 1, 1], [0, 3, 0, 0, 1, 1],
      [0, 0, 3, 0, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 3, 0, 0], [1, 0, 1, 3, 0, 0], [0, 1, 1, 3, 0, 0], [1, 1, 0, 0, 3, 0],
      [1, 0, 1, 0, 3, 0], [0, 1, 1, 0, 3, 0], [1, 1, 0, 0, 0, 3], [1, 0, 1, 0, 0, 3],
      [0, 1, 1, 0, 0, 3]])
]

private def tsL8_10_5 : List (L8 × Int) :=
  [(⟨3, 0, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 3, 0, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 3, 1, 1, 0, 0, 0⟩, 4),
    (⟨3, 0, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 3, 0, 1, 0, 1, 0, 0⟩, 4), (⟨0, 0, 3, 1, 0, 1, 0, 0⟩, 4),
    (⟨3, 0, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 3, 0, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 3, 0, 1, 1, 0, 0⟩, 4),
    (⟨1, 1, 0, 3, 0, 0, 0, 0⟩, -4), (⟨1, 0, 1, 3, 0, 0, 0, 0⟩, -4),
    (⟨0, 1, 1, 3, 0, 0, 0, 0⟩, -4), (⟨1, 1, 0, 0, 3, 0, 0, 0⟩, -4),
    (⟨1, 0, 1, 0, 3, 0, 0, 0⟩, -4), (⟨0, 1, 1, 0, 3, 0, 0, 0⟩, -4),
    (⟨1, 1, 0, 0, 0, 3, 0, 0⟩, -4), (⟨1, 0, 1, 0, 0, 3, 0, 0⟩, -4),
    (⟨0, 1, 1, 0, 0, 3, 0, 0⟩, -4)]

private def groups_10_6 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 3, 2, 1], [0, 0, 0, 2, 3, 1], [0, 0, 0, 3, 1, 2], [0, 0, 0, 1, 3, 2],
      [0, 0, 0, 2, 1, 3], [0, 0, 0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 0, 0], [2, 3, 1, 0, 0, 0], [3, 1, 2, 0, 0, 0], [1, 3, 2, 0, 0, 0],
      [2, 1, 3, 0, 0, 0], [1, 2, 3, 0, 0, 0]])
]

private def tsL8_10_6 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 2, 1, 0, 0⟩, 6), (⟨0, 0, 0, 2, 3, 1, 0, 0⟩, 6), (⟨0, 0, 0, 3, 1, 2, 0, 0⟩, 6),
    (⟨0, 0, 0, 1, 3, 2, 0, 0⟩, 6), (⟨0, 0, 0, 2, 1, 3, 0, 0⟩, 6), (⟨0, 0, 0, 1, 2, 3, 0, 0⟩, 6),
    (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, -6), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, -6),
    (⟨3, 1, 2, 0, 0, 0, 0, 0⟩, -6), (⟨1, 3, 2, 0, 0, 0, 0, 0⟩, -6),
    (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, -6), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, -6)]

private def groups_10_7 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 0], [0, 1, 0, 3, 2, 0], [0, 0, 1, 3, 2, 0], [1, 0, 0, 2, 3, 0],
      [0, 1, 0, 2, 3, 0], [0, 0, 1, 2, 3, 0], [1, 0, 0, 3, 0, 2], [0, 1, 0, 3, 0, 2],
      [0, 0, 1, 3, 0, 2], [1, 0, 0, 0, 3, 2], [0, 1, 0, 0, 3, 2], [0, 0, 1, 0, 3, 2],
      [1, 0, 0, 2, 0, 3], [0, 1, 0, 2, 0, 3], [0, 0, 1, 2, 0, 3], [1, 0, 0, 0, 2, 3],
      [0, 1, 0, 0, 2, 3], [0, 0, 1, 0, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 1, 0, 0], [2, 3, 0, 1, 0, 0], [3, 0, 2, 1, 0, 0], [0, 3, 2, 1, 0, 0],
      [2, 0, 3, 1, 0, 0], [0, 2, 3, 1, 0, 0], [3, 2, 0, 0, 1, 0], [2, 3, 0, 0, 1, 0],
      [3, 0, 2, 0, 1, 0], [0, 3, 2, 0, 1, 0], [2, 0, 3, 0, 1, 0], [0, 2, 3, 0, 1, 0],
      [3, 2, 0, 0, 0, 1], [2, 3, 0, 0, 0, 1], [3, 0, 2, 0, 0, 1], [0, 3, 2, 0, 0, 1],
      [2, 0, 3, 0, 0, 1], [0, 2, 3, 0, 0, 1]])
]

private def tsL8_10_7 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 0, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 0, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 0, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 0, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 0, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 0, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 0, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 0, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 0, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 0, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, -2), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 0, 2, 1, 0, 0, 0, 0⟩, -2), (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, -2),
    (⟨2, 0, 3, 1, 0, 0, 0, 0⟩, -2), (⟨0, 2, 3, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 2, 0, 0, 1, 0, 0, 0⟩, -2), (⟨2, 3, 0, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 0, 2, 0, 1, 0, 0, 0⟩, -2), (⟨0, 3, 2, 0, 1, 0, 0, 0⟩, -2),
    (⟨2, 0, 3, 0, 1, 0, 0, 0⟩, -2), (⟨0, 2, 3, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 2, 0, 0, 0, 1, 0, 0⟩, -2), (⟨2, 3, 0, 0, 0, 1, 0, 0⟩, -2),
    (⟨3, 0, 2, 0, 0, 1, 0, 0⟩, -2), (⟨0, 3, 2, 0, 0, 1, 0, 0⟩, -2),
    (⟨2, 0, 3, 0, 0, 1, 0, 0⟩, -2), (⟨0, 2, 3, 0, 0, 1, 0, 0⟩, -2)]

private def groups_10_8 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 2, 1, 0], [0, 3, 0, 2, 1, 0], [0, 0, 3, 2, 1, 0], [3, 0, 0, 1, 2, 0],
      [0, 3, 0, 1, 2, 0], [0, 0, 3, 1, 2, 0], [3, 0, 0, 2, 0, 1], [0, 3, 0, 2, 0, 1],
      [0, 0, 3, 2, 0, 1], [3, 0, 0, 0, 2, 1], [0, 3, 0, 0, 2, 1], [0, 0, 3, 0, 2, 1],
      [3, 0, 0, 1, 0, 2], [0, 3, 0, 1, 0, 2], [0, 0, 3, 1, 0, 2], [3, 0, 0, 0, 1, 2],
      [0, 3, 0, 0, 1, 2], [0, 0, 3, 0, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 3, 0, 0], [1, 2, 0, 3, 0, 0], [2, 0, 1, 3, 0, 0], [0, 2, 1, 3, 0, 0],
      [1, 0, 2, 3, 0, 0], [0, 1, 2, 3, 0, 0], [2, 1, 0, 0, 3, 0], [1, 2, 0, 0, 3, 0],
      [2, 0, 1, 0, 3, 0], [0, 2, 1, 0, 3, 0], [1, 0, 2, 0, 3, 0], [0, 1, 2, 0, 3, 0],
      [2, 1, 0, 0, 0, 3], [1, 2, 0, 0, 0, 3], [2, 0, 1, 0, 0, 3], [0, 2, 1, 0, 0, 3],
      [1, 0, 2, 0, 0, 3], [0, 1, 2, 0, 0, 3]])
]

private def tsL8_10_8 : List (L8 × Int) :=
  [(⟨3, 0, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 0, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 0, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, -2), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, -2),
    (⟨2, 0, 1, 3, 0, 0, 0, 0⟩, -2), (⟨0, 2, 1, 3, 0, 0, 0, 0⟩, -2),
    (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, -2), (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, -2),
    (⟨2, 1, 0, 0, 3, 0, 0, 0⟩, -2), (⟨1, 2, 0, 0, 3, 0, 0, 0⟩, -2),
    (⟨2, 0, 1, 0, 3, 0, 0, 0⟩, -2), (⟨0, 2, 1, 0, 3, 0, 0, 0⟩, -2),
    (⟨1, 0, 2, 0, 3, 0, 0, 0⟩, -2), (⟨0, 1, 2, 0, 3, 0, 0, 0⟩, -2),
    (⟨2, 1, 0, 0, 0, 3, 0, 0⟩, -2), (⟨1, 2, 0, 0, 0, 3, 0, 0⟩, -2),
    (⟨2, 0, 1, 0, 0, 3, 0, 0⟩, -2), (⟨0, 2, 1, 0, 0, 3, 0, 0⟩, -2),
    (⟨1, 0, 2, 0, 0, 3, 0, 0⟩, -2), (⟨0, 1, 2, 0, 0, 3, 0, 0⟩, -2)]

private def groups_10_9 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 0, 3, 3, 1], [0, 0, 0, 3, 1, 3], [0, 0, 0, 1, 3, 3]]),
  ([⟨1, by decide⟩],
    [[3, 3, 1, 0, 0, 0], [3, 1, 3, 0, 0, 0], [1, 3, 3, 0, 0, 0]])
]

private def tsL8_10_9 : List (L8 × Int) :=
  [(⟨0, 0, 0, 3, 3, 1, 0, 0⟩, 12), (⟨0, 0, 0, 3, 1, 3, 0, 0⟩, 12),
    (⟨0, 0, 0, 1, 3, 3, 0, 0⟩, 12), (⟨3, 3, 1, 0, 0, 0, 0, 0⟩, -12),
    (⟨3, 1, 3, 0, 0, 0, 0, 0⟩, -12), (⟨1, 3, 3, 0, 0, 0, 0, 0⟩, -12)]

private def groups_10_10 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 3, 0], [0, 1, 0, 3, 3, 0], [0, 0, 1, 3, 3, 0], [1, 0, 0, 3, 0, 3],
      [0, 1, 0, 3, 0, 3], [0, 0, 1, 3, 0, 3], [1, 0, 0, 0, 3, 3], [0, 1, 0, 0, 3, 3],
      [0, 0, 1, 0, 3, 3]]),
  ([⟨1, by decide⟩],
    [[3, 3, 0, 1, 0, 0], [3, 0, 3, 1, 0, 0], [0, 3, 3, 1, 0, 0], [3, 3, 0, 0, 1, 0],
      [3, 0, 3, 0, 1, 0], [0, 3, 3, 0, 1, 0], [3, 3, 0, 0, 0, 1], [3, 0, 3, 0, 0, 1],
      [0, 3, 3, 0, 0, 1]])
]

private def tsL8_10_10 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 3, 0, 0, 0⟩, 4), (⟨0, 1, 0, 3, 3, 0, 0, 0⟩, 4), (⟨0, 0, 1, 3, 3, 0, 0, 0⟩, 4),
    (⟨1, 0, 0, 3, 0, 3, 0, 0⟩, 4), (⟨0, 1, 0, 3, 0, 3, 0, 0⟩, 4), (⟨0, 0, 1, 3, 0, 3, 0, 0⟩, 4),
    (⟨1, 0, 0, 0, 3, 3, 0, 0⟩, 4), (⟨0, 1, 0, 0, 3, 3, 0, 0⟩, 4), (⟨0, 0, 1, 0, 3, 3, 0, 0⟩, 4),
    (⟨3, 3, 0, 1, 0, 0, 0, 0⟩, -4), (⟨3, 0, 3, 1, 0, 0, 0, 0⟩, -4),
    (⟨0, 3, 3, 1, 0, 0, 0, 0⟩, -4), (⟨3, 3, 0, 0, 1, 0, 0, 0⟩, -4),
    (⟨3, 0, 3, 0, 1, 0, 0, 0⟩, -4), (⟨0, 3, 3, 0, 1, 0, 0, 0⟩, -4),
    (⟨3, 3, 0, 0, 0, 1, 0, 0⟩, -4), (⟨3, 0, 3, 0, 0, 1, 0, 0⟩, -4),
    (⟨0, 3, 3, 0, 0, 1, 0, 0⟩, -4)]

private def groups_10_11 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 3, 1, 0], [0, 3, 0, 3, 1, 0], [0, 0, 3, 3, 1, 0], [3, 0, 0, 1, 3, 0],
      [0, 3, 0, 1, 3, 0], [0, 0, 3, 1, 3, 0], [3, 0, 0, 3, 0, 1], [0, 3, 0, 3, 0, 1],
      [0, 0, 3, 3, 0, 1], [3, 0, 0, 0, 3, 1], [0, 3, 0, 0, 3, 1], [0, 0, 3, 0, 3, 1],
      [3, 0, 0, 1, 0, 3], [0, 3, 0, 1, 0, 3], [0, 0, 3, 1, 0, 3], [3, 0, 0, 0, 1, 3],
      [0, 3, 0, 0, 1, 3], [0, 0, 3, 0, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 3, 0, 0], [1, 3, 0, 3, 0, 0], [3, 0, 1, 3, 0, 0], [0, 3, 1, 3, 0, 0],
      [1, 0, 3, 3, 0, 0], [0, 1, 3, 3, 0, 0], [3, 1, 0, 0, 3, 0], [1, 3, 0, 0, 3, 0],
      [3, 0, 1, 0, 3, 0], [0, 3, 1, 0, 3, 0], [1, 0, 3, 0, 3, 0], [0, 1, 3, 0, 3, 0],
      [3, 1, 0, 0, 0, 3], [1, 3, 0, 0, 0, 3], [3, 0, 1, 0, 0, 3], [0, 3, 1, 0, 0, 3],
      [1, 0, 3, 0, 0, 3], [0, 1, 3, 0, 0, 3]])
]

private def tsL8_10_11 : List (L8 × Int) :=
  [(⟨3, 0, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 3, 0, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 3, 1, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 3, 0, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 3, 0, 0, 0⟩, 2),
    (⟨3, 0, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 3, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 0, 3, 3, 0, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 3, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 3, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 3, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 3, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 3, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 3, 0, 0⟩, 2),
    (⟨3, 1, 0, 3, 0, 0, 0, 0⟩, -2), (⟨1, 3, 0, 3, 0, 0, 0, 0⟩, -2),
    (⟨3, 0, 1, 3, 0, 0, 0, 0⟩, -2), (⟨0, 3, 1, 3, 0, 0, 0, 0⟩, -2),
    (⟨1, 0, 3, 3, 0, 0, 0, 0⟩, -2), (⟨0, 1, 3, 3, 0, 0, 0, 0⟩, -2),
    (⟨3, 1, 0, 0, 3, 0, 0, 0⟩, -2), (⟨1, 3, 0, 0, 3, 0, 0, 0⟩, -2),
    (⟨3, 0, 1, 0, 3, 0, 0, 0⟩, -2), (⟨0, 3, 1, 0, 3, 0, 0, 0⟩, -2),
    (⟨1, 0, 3, 0, 3, 0, 0, 0⟩, -2), (⟨0, 1, 3, 0, 3, 0, 0, 0⟩, -2),
    (⟨3, 1, 0, 0, 0, 3, 0, 0⟩, -2), (⟨1, 3, 0, 0, 0, 3, 0, 0⟩, -2),
    (⟨3, 0, 1, 0, 0, 3, 0, 0⟩, -2), (⟨0, 3, 1, 0, 0, 3, 0, 0⟩, -2),
    (⟨1, 0, 3, 0, 0, 3, 0, 0⟩, -2), (⟨0, 1, 3, 0, 0, 3, 0, 0⟩, -2)]

private def groups_10_12 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 2, 2, 1], [0, 1, 0, 2, 2, 1], [0, 0, 1, 2, 2, 1], [1, 0, 0, 2, 1, 2],
      [0, 1, 0, 2, 1, 2], [0, 0, 1, 2, 1, 2], [1, 0, 0, 1, 2, 2], [0, 1, 0, 1, 2, 2],
      [0, 0, 1, 1, 2, 2]]),
  ([⟨1, by decide⟩],
    [[2, 2, 1, 1, 0, 0], [2, 1, 2, 1, 0, 0], [1, 2, 2, 1, 0, 0], [2, 2, 1, 0, 1, 0],
      [2, 1, 2, 0, 1, 0], [1, 2, 2, 0, 1, 0], [2, 2, 1, 0, 0, 1], [2, 1, 2, 0, 0, 1],
      [1, 2, 2, 0, 0, 1]])
]

private def tsL8_10_12 : List (L8 × Int) :=
  [(⟨1, 0, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 1, 0, 2, 2, 1, 0, 0⟩, 4), (⟨0, 0, 1, 2, 2, 1, 0, 0⟩, 4),
    (⟨1, 0, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 1, 0, 2, 1, 2, 0, 0⟩, 4), (⟨0, 0, 1, 2, 1, 2, 0, 0⟩, 4),
    (⟨1, 0, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 1, 0, 1, 2, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 2, 0, 0⟩, 4),
    (⟨2, 2, 1, 1, 0, 0, 0, 0⟩, -4), (⟨2, 1, 2, 1, 0, 0, 0, 0⟩, -4),
    (⟨1, 2, 2, 1, 0, 0, 0, 0⟩, -4), (⟨2, 2, 1, 0, 1, 0, 0, 0⟩, -4),
    (⟨2, 1, 2, 0, 1, 0, 0, 0⟩, -4), (⟨1, 2, 2, 0, 1, 0, 0, 0⟩, -4),
    (⟨2, 2, 1, 0, 0, 1, 0, 0⟩, -4), (⟨2, 1, 2, 0, 0, 1, 0, 0⟩, -4),
    (⟨1, 2, 2, 0, 0, 1, 0, 0⟩, -4)]

private def groups_10_13 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1], [1, 0, 0, 2, 3, 1],
      [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2],
      [0, 0, 1, 3, 1, 2], [1, 0, 0, 1, 3, 2], [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2],
      [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3], [1, 0, 0, 1, 2, 3],
      [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 1, 0, 0], [2, 3, 1, 1, 0, 0], [3, 1, 2, 1, 0, 0], [1, 3, 2, 1, 0, 0],
      [2, 1, 3, 1, 0, 0], [1, 2, 3, 1, 0, 0], [3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0],
      [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0], [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1]])
]

private def tsL8_10_13 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 1, 0, 0, 0, 0⟩, -2), (⟨2, 3, 1, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 1, 0, 0, 0, 0⟩, -2), (⟨1, 3, 2, 1, 0, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 1, 0, 0, 0, 0⟩, -2), (⟨1, 2, 3, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, -2), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, -2), (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, -2), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, -2), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, -2), (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, -2), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, -2)]

private def groups_10_14 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 0, 3, 2, 1], [0, 3, 0, 3, 2, 1], [0, 0, 3, 3, 2, 1], [3, 0, 0, 2, 3, 1],
      [0, 3, 0, 2, 3, 1], [0, 0, 3, 2, 3, 1], [3, 0, 0, 3, 1, 2], [0, 3, 0, 3, 1, 2],
      [0, 0, 3, 3, 1, 2], [3, 0, 0, 1, 3, 2], [0, 3, 0, 1, 3, 2], [0, 0, 3, 1, 3, 2],
      [3, 0, 0, 2, 1, 3], [0, 3, 0, 2, 1, 3], [0, 0, 3, 2, 1, 3], [3, 0, 0, 1, 2, 3],
      [0, 3, 0, 1, 2, 3], [0, 0, 3, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 3, 0, 0], [2, 3, 1, 3, 0, 0], [3, 1, 2, 3, 0, 0], [1, 3, 2, 3, 0, 0],
      [2, 1, 3, 3, 0, 0], [1, 2, 3, 3, 0, 0], [3, 2, 1, 0, 3, 0], [2, 3, 1, 0, 3, 0],
      [3, 1, 2, 0, 3, 0], [1, 3, 2, 0, 3, 0], [2, 1, 3, 0, 3, 0], [1, 2, 3, 0, 3, 0],
      [3, 2, 1, 0, 0, 3], [2, 3, 1, 0, 0, 3], [3, 1, 2, 0, 0, 3], [1, 3, 2, 0, 0, 3],
      [2, 1, 3, 0, 0, 3], [1, 2, 3, 0, 0, 3]])
]

private def tsL8_10_14 : List (L8 × Int) :=
  [(⟨3, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 3, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 3, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 3, 3, 1, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 3, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 3, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 3, 0, 0, 0, 0⟩, -2), (⟨2, 3, 1, 3, 0, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 3, 0, 0, 0, 0⟩, -2), (⟨1, 3, 2, 3, 0, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 3, 0, 0, 0, 0⟩, -2), (⟨1, 2, 3, 3, 0, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 3, 0, 0, 0⟩, -2), (⟨2, 3, 1, 0, 3, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 3, 0, 0, 0⟩, -2), (⟨1, 3, 2, 0, 3, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 3, 0, 0, 0⟩, -2), (⟨1, 2, 3, 0, 3, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 0, 3, 0, 0⟩, -2), (⟨2, 3, 1, 0, 0, 3, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 0, 3, 0, 0⟩, -2), (⟨1, 3, 2, 0, 0, 3, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 0, 3, 0, 0⟩, -2), (⟨1, 2, 3, 0, 0, 3, 0, 0⟩, -2)]

private def groups_10_15 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1], [0, 0, 1, 3, 2, 1], [1, 0, 0, 2, 3, 1],
      [0, 1, 0, 2, 3, 1], [0, 0, 1, 2, 3, 1], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2],
      [0, 0, 1, 3, 1, 2], [1, 0, 0, 1, 3, 2], [0, 1, 0, 1, 3, 2], [0, 0, 1, 1, 3, 2],
      [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3], [0, 0, 1, 2, 1, 3], [1, 0, 0, 1, 2, 3],
      [0, 1, 0, 1, 2, 3], [0, 0, 1, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 1, 0, 0], [2, 3, 1, 1, 0, 0], [3, 1, 2, 1, 0, 0], [1, 3, 2, 1, 0, 0],
      [2, 1, 3, 1, 0, 0], [1, 2, 3, 1, 0, 0], [3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0],
      [3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0], [2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1]])
]

private def tsL8_10_15 : List (L8 × Int) :=
  [(⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 1, 0, 0, 0, 0⟩, -2), (⟨2, 3, 1, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 1, 0, 0, 0, 0⟩, -2), (⟨1, 3, 2, 1, 0, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 1, 0, 0, 0, 0⟩, -2), (⟨1, 2, 3, 1, 0, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, -2), (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, -2), (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, -2), (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, -2), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, -2), (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, -2), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, -2)]

private def groups_10_16 : List (List (Fin outer_10.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 0, 3, 2, 1], [0, 2, 0, 3, 2, 1], [0, 0, 2, 3, 2, 1], [2, 0, 0, 2, 3, 1],
      [0, 2, 0, 2, 3, 1], [0, 0, 2, 2, 3, 1], [2, 0, 0, 3, 1, 2], [0, 2, 0, 3, 1, 2],
      [0, 0, 2, 3, 1, 2], [2, 0, 0, 1, 3, 2], [0, 2, 0, 1, 3, 2], [0, 0, 2, 1, 3, 2],
      [2, 0, 0, 2, 1, 3], [0, 2, 0, 2, 1, 3], [0, 0, 2, 2, 1, 3], [2, 0, 0, 1, 2, 3],
      [0, 2, 0, 1, 2, 3], [0, 0, 2, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 2, 0, 0], [2, 3, 1, 2, 0, 0], [3, 1, 2, 2, 0, 0], [1, 3, 2, 2, 0, 0],
      [2, 1, 3, 2, 0, 0], [1, 2, 3, 2, 0, 0], [3, 2, 1, 0, 2, 0], [2, 3, 1, 0, 2, 0],
      [3, 1, 2, 0, 2, 0], [1, 3, 2, 0, 2, 0], [2, 1, 3, 0, 2, 0], [1, 2, 3, 0, 2, 0],
      [3, 2, 1, 0, 0, 2], [2, 3, 1, 0, 0, 2], [3, 1, 2, 0, 0, 2], [1, 3, 2, 0, 0, 2],
      [2, 1, 3, 0, 0, 2], [1, 2, 3, 0, 0, 2]])
]

private def tsL8_10_16 : List (L8 × Int) :=
  [(⟨2, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 2, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 3, 2, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 2, 0, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 2, 3, 1, 0, 0⟩, 2),
    (⟨2, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 2, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 0, 2, 3, 1, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 2, 1, 3, 2, 0, 0⟩, 2),
    (⟨2, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 2, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 0, 2, 2, 1, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 0, 2, 1, 2, 3, 0, 0⟩, 2),
    (⟨3, 2, 1, 2, 0, 0, 0, 0⟩, -2), (⟨2, 3, 1, 2, 0, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 2, 0, 0, 0, 0⟩, -2), (⟨1, 3, 2, 2, 0, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 2, 0, 0, 0, 0⟩, -2), (⟨1, 2, 3, 2, 0, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 2, 0, 0, 0⟩, -2), (⟨2, 3, 1, 0, 2, 0, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 2, 0, 0, 0⟩, -2), (⟨1, 3, 2, 0, 2, 0, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 2, 0, 0, 0⟩, -2), (⟨1, 2, 3, 0, 2, 0, 0, 0⟩, -2),
    (⟨3, 2, 1, 0, 0, 2, 0, 0⟩, -2), (⟨2, 3, 1, 0, 0, 2, 0, 0⟩, -2),
    (⟨3, 1, 2, 0, 0, 2, 0, 0⟩, -2), (⟨1, 3, 2, 0, 0, 2, 0, 0⟩, -2),
    (⟨2, 1, 3, 0, 0, 2, 0, 0⟩, -2), (⟨1, 2, 3, 0, 0, 2, 0, 0⟩, -2)]

private def groups_10 (i : Fin 17) : List (List (Fin outer_10.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_10_0
  | 1 => groups_10_1
  | 2 => groups_10_2
  | 3 => groups_10_3
  | 4 => groups_10_4
  | 5 => groups_10_5
  | 6 => groups_10_6
  | 7 => groups_10_7
  | 8 => groups_10_8
  | 9 => groups_10_9
  | 10 => groups_10_10
  | 11 => groups_10_11
  | 12 => groups_10_12
  | 13 => groups_10_13
  | 14 => groups_10_14
  | 15 => groups_10_15
  | _ => groups_10_16

def tsL8_10 (i : Fin 17) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_10_0
  | 1 => tsL8_10_1
  | 2 => tsL8_10_2
  | 3 => tsL8_10_3
  | 4 => tsL8_10_4
  | 5 => tsL8_10_5
  | 6 => tsL8_10_6
  | 7 => tsL8_10_7
  | 8 => tsL8_10_8
  | 9 => tsL8_10_9
  | 10 => tsL8_10_10
  | 11 => tsL8_10_11
  | 12 => tsL8_10_12
  | 13 => tsL8_10_13
  | 14 => tsL8_10_14
  | 15 => tsL8_10_15
  | _ => tsL8_10_16

def trLen_10 (i : Fin 17) : ℕ :=
  match i.1 with
  | 0 => 6
  | 1 => 36
  | 2 => 18
  | 3 => 6
  | 4 => 36
  | 5 => 18
  | 6 => 12
  | 7 => 36
  | 8 => 36
  | 9 => 6
  | 10 => 18
  | 11 => 36
  | 12 => 18
  | 13 => 36
  | 14 => 36
  | 15 => 36
  | _ => 36

private lemma meta_10_ok :
    (List.finRange dim_10).all (fun i ↦
      decide ((eds_10 i).length == 5) &&
      (eds_10 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_10 i == toL8 (legs_10 i)) &&
      decide (kL_10 i == graphKey8 ((eds_10 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_10 i == graphKey8 ((eds_10 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_10_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16
    ] : List (Fin dim_10))).all (fun j ↦
      checkOrbitGroupsFast blockOf_10 outer_10
        (legs_10 j) (groups_10 j) &&
      decide (tsL8_10 j ==
        (buildTermsRInt blockOf_10 outer_10
          (groups_10 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_10_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_10))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_10)
        (expected : List (ℕ × Int)),
        checkPairGo root q_10 (Nat.add (kL_10 i) (kR_10 j))
          (legsL8_10 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_10 j) = true →
        (normDen_10 : ℝ) * gramVal F H χ (eds_10 i) (legs_10 i)
          (eds_10 j) (legs_10 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_10 outer_10 outer_10_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_10_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_10 outer_10
      (legs_10 j) (groups_10 j) = true ∧
      tsL8_10 j = (buildTermsRInt blockOf_10 outer_10
        (groups_10 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_10_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_10_eq, hgv F (eds_10 i) (legs_10 i)
    (eds_10 j) (legs_10 j) (groups_10 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_10 outer_10
      outer_10_valid (eds_10 i) (legs_10 i)
      (eds_10 j) (legs_10 j) (groups_10 j) hcg]
  have hlen : (eds_10 i).length + (eds_10 j).length + q_10 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_10 i)
    (legs_10 i) (eds_10 j) hlen hloop_i hloop_j
    (Nat.add (kL_10 i) (kR_10 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_10 outer_10 (groups_10 j))
    (tsL8_10 j) horb.2 expected hok

/-! ### Block b11 (q6_222_plus, q=6, dim=81, normDen=16) -/

abbrev q_11 : ℕ := 6
abbrev dim_11 : ℕ := 81
abbrev normDen_11 : ℕ := 16

def blockOf_11 (t : Fin 6) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2

def outer_11 : List (List (Fin 6) × Int) := [
  ([0, 1, 2, 3, 4, 5], 1),
  ([2, 3, 0, 1, 4, 5], 1)
]

lemma outer_11_valid : isValidOuter blockOf_11 outer_11 = true := by
  decide +kernel

lemma normDen_11_eq : ginCard blockOf_11 * outer_11.length = normDen_11 := by
  decide +kernel

def eds_11 (i : Fin 81) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 2 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 3 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 4 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 5 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 6 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 7 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 8 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 9 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 10 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 11 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 12 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 13 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 14 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 15 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 16 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 17 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 18 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 19 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 20 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 21 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 22 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 23 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 24 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 25 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 26 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 27 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 28 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 29 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 30 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 31 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 32 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 33 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 34 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 35 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 36 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 37 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 38 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 39 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 40 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 41 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 42 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 43 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 44 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 45 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 46 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 47 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 48 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 49 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 50 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 51 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 52 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 53 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 54 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 55 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 56 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 57 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 58 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 59 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 60 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 61 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 62 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 63 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 64 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 65 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 66 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 67 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 68 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 69 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 70 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 71 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 72 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 73 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 74 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 75 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 76 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 77 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 78 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 79 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]

def legs_11 (i : Fin 81) : Fin 6 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1
  | 1 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 1
  | 2 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 1 | 4 => 0 | _ => 1
  | 3 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 2
  | 4 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 1
  | 5 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 2
  | 6 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 1
  | 7 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 1 | 4 => 0 | _ => 2
  | 8 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 0 | _ => 1
  | 9 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 0
  | 10 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 0
  | 11 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 3
  | 12 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 1
  | 13 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 3
  | 14 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 1
  | 15 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 1 | 4 => 0 | _ => 3
  | 16 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 1
  | 17 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 0
  | 18 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 0
  | 19 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 20 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 21 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 3
  | 22 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 2
  | 23 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 0 | _ => 3
  | 24 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 2
  | 25 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 0
  | 26 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 0
  | 27 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 3 | _ => 3
  | 28 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 3
  | 29 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 3
  | 30 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 3 | 4 => 0 | _ => 1
  | 31 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 3
  | 32 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 3 | 3 => 3 | 4 => 0 | _ => 0
  | 33 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 1
  | 34 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 0
  | 35 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2
  | 36 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 2
  | 37 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 2
  | 38 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 2
  | 39 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 2
  | 40 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 2 | 4 => 0 | _ => 1
  | 41 => fun t ↦
    match t.1 with | 0 => 1 | 1 => 1 | 2 => 2 | 3 => 2 | 4 => 0 | _ => 0
  | 42 => fun t ↦
    match t.1 with | 0 => 1 | 1 => 2 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 0
  | 43 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 44 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 3
  | 45 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 1 | _ => 2
  | 46 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 1
  | 47 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 48 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 3
  | 49 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 50 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 1
  | 51 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 1
  | 52 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 1
  | 53 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 1
  | 54 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 3 | _ => 3
  | 55 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 2 | _ => 3
  | 56 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 3 | 4 => 1 | _ => 2
  | 57 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 3 | _ => 3
  | 58 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 2 | _ => 3
  | 59 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 3
  | 60 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 61 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 3
  | 62 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 3
  | 63 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 3
  | 64 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 1
  | 65 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 66 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 3
  | 67 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 1
  | 68 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 1
  | 69 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 1
  | 70 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 2 | _ => 3
  | 71 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 2 | _ => 2
  | 72 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 2 | 4 => 1 | _ => 3
  | 73 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 2
  | 74 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 2 | _ => 3
  | 75 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 2 | _ => 2
  | 76 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 2
  | 77 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 3
  | 78 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 79 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 2
  | _ => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 2

def legsL8_11 (i : Fin 81) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 1, 1, 0, 0⟩
  | 1 => ⟨0, 0, 1, 1, 0, 1, 0, 0⟩
  | 2 => ⟨0, 1, 0, 1, 0, 1, 0, 0⟩
  | 3 => ⟨0, 0, 0, 1, 1, 2, 0, 0⟩
  | 4 => ⟨0, 0, 0, 2, 1, 1, 0, 0⟩
  | 5 => ⟨0, 0, 1, 1, 0, 2, 0, 0⟩
  | 6 => ⟨0, 0, 1, 2, 0, 1, 0, 0⟩
  | 7 => ⟨0, 1, 0, 1, 0, 2, 0, 0⟩
  | 8 => ⟨0, 1, 0, 2, 0, 1, 0, 0⟩
  | 9 => ⟨0, 1, 1, 2, 0, 0, 0, 0⟩
  | 10 => ⟨0, 2, 1, 1, 0, 0, 0, 0⟩
  | 11 => ⟨0, 0, 0, 1, 1, 3, 0, 0⟩
  | 12 => ⟨0, 0, 0, 3, 1, 1, 0, 0⟩
  | 13 => ⟨0, 0, 1, 1, 0, 3, 0, 0⟩
  | 14 => ⟨0, 0, 1, 3, 0, 1, 0, 0⟩
  | 15 => ⟨0, 1, 0, 1, 0, 3, 0, 0⟩
  | 16 => ⟨0, 1, 0, 3, 0, 1, 0, 0⟩
  | 17 => ⟨0, 1, 1, 3, 0, 0, 0, 0⟩
  | 18 => ⟨0, 3, 1, 1, 0, 0, 0, 0⟩
  | 19 => ⟨0, 0, 0, 1, 2, 3, 0, 0⟩
  | 20 => ⟨0, 0, 0, 3, 1, 2, 0, 0⟩
  | 21 => ⟨0, 0, 1, 2, 0, 3, 0, 0⟩
  | 22 => ⟨0, 0, 1, 3, 0, 2, 0, 0⟩
  | 23 => ⟨0, 1, 0, 2, 0, 3, 0, 0⟩
  | 24 => ⟨0, 1, 0, 3, 0, 2, 0, 0⟩
  | 25 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 26 => ⟨0, 3, 1, 2, 0, 0, 0, 0⟩
  | 27 => ⟨0, 0, 0, 1, 3, 3, 0, 0⟩
  | 28 => ⟨0, 0, 0, 3, 1, 3, 0, 0⟩
  | 29 => ⟨0, 0, 1, 3, 0, 3, 0, 0⟩
  | 30 => ⟨0, 0, 3, 3, 0, 1, 0, 0⟩
  | 31 => ⟨0, 1, 0, 3, 0, 3, 0, 0⟩
  | 32 => ⟨0, 1, 3, 3, 0, 0, 0, 0⟩
  | 33 => ⟨0, 3, 0, 3, 0, 1, 0, 0⟩
  | 34 => ⟨0, 3, 1, 3, 0, 0, 0, 0⟩
  | 35 => ⟨0, 0, 1, 1, 2, 2, 0, 0⟩
  | 36 => ⟨0, 0, 1, 2, 1, 2, 0, 0⟩
  | 37 => ⟨0, 1, 0, 1, 2, 2, 0, 0⟩
  | 38 => ⟨0, 1, 0, 2, 1, 2, 0, 0⟩
  | 39 => ⟨0, 1, 1, 2, 0, 2, 0, 0⟩
  | 40 => ⟨0, 1, 2, 2, 0, 1, 0, 0⟩
  | 41 => ⟨1, 1, 2, 2, 0, 0, 0, 0⟩
  | 42 => ⟨1, 2, 1, 2, 0, 0, 0, 0⟩
  | 43 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 44 => ⟨0, 0, 1, 2, 1, 3, 0, 0⟩
  | 45 => ⟨0, 0, 1, 3, 1, 2, 0, 0⟩
  | 46 => ⟨0, 0, 2, 3, 1, 1, 0, 0⟩
  | 47 => ⟨0, 1, 0, 1, 2, 3, 0, 0⟩
  | 48 => ⟨0, 1, 0, 2, 1, 3, 0, 0⟩
  | 49 => ⟨0, 1, 0, 3, 1, 2, 0, 0⟩
  | 50 => ⟨0, 1, 2, 3, 0, 1, 0, 0⟩
  | 51 => ⟨0, 2, 0, 3, 1, 1, 0, 0⟩
  | 52 => ⟨0, 2, 1, 3, 0, 1, 0, 0⟩
  | 53 => ⟨0, 3, 1, 2, 0, 1, 0, 0⟩
  | 54 => ⟨0, 0, 1, 2, 3, 3, 0, 0⟩
  | 55 => ⟨0, 0, 1, 3, 2, 3, 0, 0⟩
  | 56 => ⟨0, 0, 3, 3, 1, 2, 0, 0⟩
  | 57 => ⟨0, 1, 0, 2, 3, 3, 0, 0⟩
  | 58 => ⟨0, 1, 0, 3, 2, 3, 0, 0⟩
  | 59 => ⟨0, 1, 2, 3, 0, 3, 0, 0⟩
  | 60 => ⟨0, 3, 0, 3, 1, 2, 0, 0⟩
  | 61 => ⟨0, 3, 1, 2, 0, 3, 0, 0⟩
  | 62 => ⟨0, 0, 1, 1, 2, 3, 0, 0⟩
  | 63 => ⟨0, 0, 1, 2, 1, 3, 0, 0⟩
  | 64 => ⟨0, 0, 2, 3, 1, 1, 0, 0⟩
  | 65 => ⟨0, 1, 0, 1, 2, 3, 0, 0⟩
  | 66 => ⟨0, 1, 0, 2, 1, 3, 0, 0⟩
  | 67 => ⟨0, 1, 2, 3, 0, 1, 0, 0⟩
  | 68 => ⟨0, 2, 0, 3, 1, 1, 0, 0⟩
  | 69 => ⟨0, 2, 1, 3, 0, 1, 0, 0⟩
  | 70 => ⟨0, 0, 1, 2, 2, 3, 0, 0⟩
  | 71 => ⟨0, 0, 1, 3, 2, 2, 0, 0⟩
  | 72 => ⟨0, 0, 2, 2, 1, 3, 0, 0⟩
  | 73 => ⟨0, 0, 2, 3, 1, 2, 0, 0⟩
  | 74 => ⟨0, 1, 0, 2, 2, 3, 0, 0⟩
  | 75 => ⟨0, 1, 0, 3, 2, 2, 0, 0⟩
  | 76 => ⟨0, 1, 2, 3, 0, 2, 0, 0⟩
  | 77 => ⟨0, 2, 0, 2, 1, 3, 0, 0⟩
  | 78 => ⟨0, 2, 0, 3, 1, 2, 0, 0⟩
  | 79 => ⟨0, 2, 1, 3, 0, 2, 0, 0⟩
  | _ => ⟨0, 3, 1, 2, 0, 2, 0, 0⟩

def kL_11 (i : Fin 81) : ℕ :=
  match i.1 with
  | 0 => 110680464476617049088
  | 1 => 110680464476617049088
  | 2 => 110680464476617049088
  | 3 => 73786977428709573632
  | 4 => 73786977428709573632
  | 5 => 73786977428709573632
  | 6 => 73786977428709573632
  | 7 => 73786977428709573632
  | 8 => 73786977428709573632
  | 9 => 73786977428709573632
  | 10 => 73786977428709573632
  | 11 => 73786976363557684224
  | 12 => 73786976363557684224
  | 13 => 73786976363557684224
  | 14 => 73786976363557684224
  | 15 => 73786976363557684224
  | 16 => 73786976363557684224
  | 17 => 73786976363557684224
  | 18 => 73786976363557684224
  | 19 => 36893489315650208768
  | 20 => 36893489315650208768
  | 21 => 36893489315650208768
  | 22 => 36893489315650208768
  | 23 => 36893489315650208768
  | 24 => 36893489315650208768
  | 25 => 36893489315650208768
  | 26 => 36893489315650208768
  | 27 => 36893488250498319360
  | 28 => 36893488250498319360
  | 29 => 36893488250498319360
  | 30 => 36893488250498319360
  | 31 => 36893488250498319360
  | 32 => 36893488250498319360
  | 33 => 36893488250498319360
  | 34 => 36893488250498319360
  | 35 => 36893489281290471424
  | 36 => 36893489281290471424
  | 37 => 36893489281290471424
  | 38 => 36893489281290471424
  | 39 => 36893489281290471424
  | 40 => 36893489281290471424
  | 41 => 36893489281290471424
  | 42 => 36893489281290471424
  | 43 => 36893488216138582016
  | 44 => 36893488216138582016
  | 45 => 36893488216138582016
  | 46 => 36893488216138582016
  | 47 => 36893488216138582016
  | 48 => 36893488216138582016
  | 49 => 36893488216138582016
  | 50 => 36893488216138582016
  | 51 => 36893488216138582016
  | 52 => 36893488216138582016
  | 53 => 36893488216138582016
  | 54 => 103079217152
  | 55 => 103079217152
  | 56 => 103079217152
  | 57 => 103079217152
  | 58 => 103079217152
  | 59 => 103079217152
  | 60 => 103079217152
  | 61 => 103079217152
  | 62 => 36893489281290470432
  | 63 => 36893489281290470432
  | 64 => 36893489281290470432
  | 65 => 36893489281290470432
  | 66 => 36893489281290470432
  | 67 => 36893489281290470432
  | 68 => 36893489281290470432
  | 69 => 36893489281290470432
  | 70 => 2233382994976
  | 71 => 2233382994976
  | 72 => 2233382994976
  | 73 => 2233382994976
  | 74 => 2233382994976
  | 75 => 2233382994976
  | 76 => 2233382994976
  | 77 => 2233382994976
  | 78 => 2233382994976
  | 79 => 2233382994976
  | _ => 2233382994976

def kR_11 (i : Fin 81) : ℕ :=
  match i.1 with
  | 0 => 130712293421501272193741674886788244570112
  | 1 => 130712293421501272193741674886788244570112
  | 2 => 130712293421501272193741674886788244570112
  | 3 => 88517279923304902724283223565248986349568
  | 4 => 88517279923304902724283223565248986349568
  | 5 => 88517279923304902724283223565248986349568
  | 6 => 88517279923304902724283223565248986349568
  | 7 => 88517279923304902724283223565248986349568
  | 8 => 88517279923304902724283223565248986349568
  | 9 => 88517279923304902724283223565248986349568
  | 10 => 88517279923304902724283223565248986349568
  | 11 => 87198685751486266178362646961450884530176
  | 12 => 87198685751486266178362646961450884530176
  | 13 => 87198685751486266178362646961450884530176
  | 14 => 87198685751486266178362646961450884530176
  | 15 => 87198685751486266178362646961450884530176
  | 16 => 87198685751486266178362646961450884530176
  | 17 => 87198685751486266178362646961450884530176
  | 18 => 87198685751486266178362646961450884530176
  | 19 => 45003672253289896708904195639911626309632
  | 20 => 45003672253289896708904195639911626309632
  | 21 => 45003672253289896708904195639911626309632
  | 22 => 45003672253289896708904195639911626309632
  | 23 => 45003672253289896708904195639911626309632
  | 24 => 45003672253289896708904195639911626309632
  | 25 => 45003672253289896708904195639911626309632
  | 26 => 45003672253289896708904195639911626309632
  | 27 => 43685078081471260162983619036113524490240
  | 28 => 43685078081471260162983619036113524490240
  | 29 => 43685078081471260162983619036113524490240
  | 30 => 43685078081471260162983619036113524490240
  | 31 => 43685078081471260162983619036113524490240
  | 32 => 43685078081471260162983619036113524490240
  | 33 => 43685078081471260162983619036113524490240
  | 34 => 43685078081471260162983619036113524490240
  | 35 => 44962466185420564316844177621042935627776
  | 36 => 44962466185420564316844177621042935627776
  | 37 => 44962466185420564316844177621042935627776
  | 38 => 44962466185420564316844177621042935627776
  | 39 => 44962466185420564316844177621042935627776
  | 40 => 44962466185420564316844177621042935627776
  | 41 => 44962466185420564316844177621042935627776
  | 42 => 44962466185420564316844177621042935627776
  | 43 => 43643872013601927770923601017244833808384
  | 44 => 43643872013601927770923601017244833808384
  | 45 => 43643872013601927770923601017244833808384
  | 46 => 43643872013601927770923601017244833808384
  | 47 => 43643872013601927770923601017244833808384
  | 48 => 43643872013601927770923601017244833808384
  | 49 => 43643872013601927770923601017244833808384
  | 50 => 43643872013601927770923601017244833808384
  | 51 => 43643872013601927770923601017244833808384
  | 52 => 43643872013601927770923601017244833808384
  | 53 => 43643872013601927770923601017244833808384
  | 54 => 130264343586921755544573091907473768448
  | 55 => 130264343586921755544573091907473768448
  | 56 => 130264343586921755544573091907473768448
  | 57 => 130264343586921755544573091907473768448
  | 58 => 130264343586921755544573091907473768448
  | 59 => 130264343586921755544573091907473768448
  | 60 => 130264343586921755544573091907473768448
  | 61 => 130264343586921755544573091907473768448
  | 62 => 44961178495799647679592302057953289043968
  | 63 => 44961178495799647679592302057953289043968
  | 64 => 44961178495799647679592302057953289043968
  | 65 => 44961178495799647679592302057953289043968
  | 66 => 44961178495799647679592302057953289043968
  | 67 => 44961178495799647679592302057953289043968
  | 68 => 44961178495799647679592302057953289043968
  | 69 => 44961178495799647679592302057953289043968
  | 70 => 2766164997603278210133850736414030823424
  | 71 => 2766164997603278210133850736414030823424
  | 72 => 2766164997603278210133850736414030823424
  | 73 => 2766164997603278210133850736414030823424
  | 74 => 2766164997603278210133850736414030823424
  | 75 => 2766164997603278210133850736414030823424
  | 76 => 2766164997603278210133850736414030823424
  | 77 => 2766164997603278210133850736414030823424
  | 78 => 2766164997603278210133850736414030823424
  | 79 => 2766164997603278210133850736414030823424
  | _ => 2766164997603278210133850736414030823424

private def groups_11_0 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 1, 1], [0, 0, 0, 1, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 1, 1], [0, 1, 0, 0, 1, 1]])
]

private def tsL8_11_0 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 0, 1, 1, 1, 0, 0⟩, 4), (⟨1, 0, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 1, 0, 0, 1, 1, 0, 0⟩, 4)]

private def groups_11_1 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 1, 0], [0, 0, 1, 1, 0, 1]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 1, 0], [1, 1, 0, 0, 0, 1]])
]

private def tsL8_11_1 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 1, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 1, 0, 0⟩, 4), (⟨1, 1, 0, 0, 1, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 1, 0, 0⟩, 4)]

private def groups_11_2 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0, 1, 0], [0, 1, 1, 0, 1, 0], [1, 0, 0, 1, 1, 0], [0, 1, 0, 1, 1, 0],
      [1, 0, 1, 0, 0, 1], [0, 1, 1, 0, 0, 1], [1, 0, 0, 1, 0, 1], [0, 1, 0, 1, 0, 1]])
]

private def tsL8_11_2 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 1, 0, 0, 0⟩, 2), (⟨0, 1, 1, 0, 1, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 1, 0, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 1, 0, 0, 0⟩, 2), (⟨1, 0, 1, 0, 0, 1, 0, 0⟩, 2), (⟨0, 1, 1, 0, 0, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 1, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 1, 0, 0⟩, 2)]

private def groups_11_3 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 2, 1], [0, 0, 0, 1, 2, 1], [0, 0, 1, 0, 1, 2], [0, 0, 0, 1, 1, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 2, 1], [0, 1, 0, 0, 2, 1], [1, 0, 0, 0, 1, 2], [0, 1, 0, 0, 1, 2]])
]

private def tsL8_11_3 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 0, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 0, 1, 1, 2, 0, 0⟩, 2), (⟨1, 0, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 1, 0, 0, 2, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 1, 0, 0, 1, 2, 0, 0⟩, 2)]

private def groups_11_4 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 0, 1, 1], [0, 0, 0, 2, 1, 1]]),
  ([⟨1, by decide⟩],
    [[2, 0, 0, 0, 1, 1], [0, 2, 0, 0, 1, 1]])
]

private def tsL8_11_4 : List (L8 × Int) :=
  [(⟨0, 0, 2, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨2, 0, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 2, 0, 0, 1, 1, 0, 0⟩, 4)]

private def groups_11_5 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 2, 0], [0, 0, 1, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 2, 0], [1, 1, 0, 0, 0, 2]])
]

private def tsL8_11_5 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 2, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 2, 0, 0⟩, 4), (⟨1, 1, 0, 0, 2, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 2, 0, 0⟩, 4)]

private def groups_11_6 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 1, 0], [0, 0, 1, 2, 1, 0], [0, 0, 2, 1, 0, 1], [0, 0, 1, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 1, 0], [1, 2, 0, 0, 1, 0], [2, 1, 0, 0, 0, 1], [1, 2, 0, 0, 0, 1]])
]

private def tsL8_11_6 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 1, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 0, 1, 0, 0⟩, 2), (⟨2, 1, 0, 0, 1, 0, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 0, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 0, 1, 0, 0⟩, 2)]

private def groups_11_7 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0, 2, 0], [0, 1, 1, 0, 2, 0], [1, 0, 0, 1, 2, 0], [0, 1, 0, 1, 2, 0],
      [1, 0, 1, 0, 0, 2], [0, 1, 1, 0, 0, 2], [1, 0, 0, 1, 0, 2], [0, 1, 0, 1, 0, 2]])
]

private def tsL8_11_7 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 2, 0, 0, 0⟩, 2), (⟨0, 1, 1, 0, 2, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 2, 0, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 2, 0, 0, 0⟩, 2), (⟨1, 0, 1, 0, 0, 2, 0, 0⟩, 2), (⟨0, 1, 1, 0, 0, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 2, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 2, 0, 0⟩, 2)]

private def groups_11_8 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 1, 0], [0, 1, 2, 0, 1, 0], [1, 0, 0, 2, 1, 0], [0, 1, 0, 2, 1, 0],
      [1, 0, 2, 0, 0, 1], [0, 1, 2, 0, 0, 1], [1, 0, 0, 2, 0, 1], [0, 1, 0, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 1, 0], [0, 2, 1, 0, 1, 0], [2, 0, 0, 1, 1, 0], [0, 2, 0, 1, 1, 0],
      [2, 0, 1, 0, 0, 1], [0, 2, 1, 0, 0, 1], [2, 0, 0, 1, 0, 1], [0, 2, 0, 1, 0, 1]])
]

private def tsL8_11_8 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 1, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 0, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 0, 2, 0, 1, 0, 0⟩, 1), (⟨2, 0, 1, 0, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 1, 0, 0, 0⟩, 1), (⟨2, 0, 0, 1, 1, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 1, 0, 0, 0⟩, 1),
    (⟨2, 0, 1, 0, 0, 1, 0, 0⟩, 1), (⟨0, 2, 1, 0, 0, 1, 0, 0⟩, 1), (⟨2, 0, 0, 1, 0, 1, 0, 0⟩, 1),
    (⟨0, 2, 0, 1, 0, 1, 0, 0⟩, 1)]

private def groups_11_9 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 1, 0, 0], [0, 1, 2, 1, 0, 0], [1, 0, 1, 2, 0, 0], [0, 1, 1, 2, 0, 0]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 0, 0, 0], [1, 2, 1, 0, 0, 0], [2, 1, 0, 1, 0, 0], [1, 2, 0, 1, 0, 0]])
]

private def tsL8_11_9 : List (L8 × Int) :=
  [(⟨1, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 1, 2, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 1, 2, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 1, 0, 0, 0, 0, 0⟩, 2), (⟨1, 2, 1, 0, 0, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 2, 0, 1, 0, 0, 0, 0⟩, 2)]

private def groups_11_10 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 1, 1, 0, 0], [0, 2, 1, 1, 0, 0]]),
  ([⟨1, by decide⟩],
    [[1, 1, 2, 0, 0, 0], [1, 1, 0, 2, 0, 0]])
]

private def tsL8_11_10 : List (L8 × Int) :=
  [(⟨2, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨0, 2, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 1, 2, 0, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 2, 0, 0, 0, 0⟩, 4)]

private def groups_11_11 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 3, 1], [0, 0, 0, 1, 3, 1], [0, 0, 1, 0, 1, 3], [0, 0, 0, 1, 1, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 3, 1], [0, 1, 0, 0, 3, 1], [1, 0, 0, 0, 1, 3], [0, 1, 0, 0, 1, 3]])
]

private def tsL8_11_11 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 0, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 0, 1, 1, 3, 0, 0⟩, 2), (⟨1, 0, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 1, 0, 0, 3, 1, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 1, 0, 0, 1, 3, 0, 0⟩, 2)]

private def groups_11_12 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0, 1, 1], [0, 0, 0, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0, 1, 1], [0, 3, 0, 0, 1, 1]])
]

private def tsL8_11_12 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨3, 0, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨0, 3, 0, 0, 1, 1, 0, 0⟩, 4)]

private def groups_11_13 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 3, 0], [0, 0, 1, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 3, 0], [1, 1, 0, 0, 0, 3]])
]

private def tsL8_11_13 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 3, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 3, 0, 0⟩, 4), (⟨1, 1, 0, 0, 3, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 0, 3, 0, 0⟩, 4)]

private def groups_11_14 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 1, 0], [0, 0, 1, 3, 1, 0], [0, 0, 3, 1, 0, 1], [0, 0, 1, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 1, 0], [1, 3, 0, 0, 1, 0], [3, 1, 0, 0, 0, 1], [1, 3, 0, 0, 0, 1]])
]

private def tsL8_11_14 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 1, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 0, 1, 0, 0⟩, 2), (⟨3, 1, 0, 0, 1, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 1, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 1, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 1, 0, 0⟩, 2)]

private def groups_11_15 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0, 3, 0], [0, 1, 1, 0, 3, 0], [1, 0, 0, 1, 3, 0], [0, 1, 0, 1, 3, 0],
      [1, 0, 1, 0, 0, 3], [0, 1, 1, 0, 0, 3], [1, 0, 0, 1, 0, 3], [0, 1, 0, 1, 0, 3]])
]

private def tsL8_11_15 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 3, 0, 0, 0⟩, 2), (⟨0, 1, 1, 0, 3, 0, 0, 0⟩, 2), (⟨1, 0, 0, 1, 3, 0, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 3, 0, 0, 0⟩, 2), (⟨1, 0, 1, 0, 0, 3, 0, 0⟩, 2), (⟨0, 1, 1, 0, 0, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 0, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 0, 3, 0, 0⟩, 2)]

private def groups_11_16 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 1, 0], [0, 1, 3, 0, 1, 0], [1, 0, 0, 3, 1, 0], [0, 1, 0, 3, 1, 0],
      [1, 0, 3, 0, 0, 1], [0, 1, 3, 0, 0, 1], [1, 0, 0, 3, 0, 1], [0, 1, 0, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 1, 0], [0, 3, 1, 0, 1, 0], [3, 0, 0, 1, 1, 0], [0, 3, 0, 1, 1, 0],
      [3, 0, 1, 0, 0, 1], [0, 3, 1, 0, 0, 1], [3, 0, 0, 1, 0, 1], [0, 3, 0, 1, 0, 1]])
]

private def tsL8_11_16 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 1, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 0, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 0, 3, 0, 1, 0, 0⟩, 1), (⟨3, 0, 1, 0, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 1, 0, 0, 0⟩, 1), (⟨3, 0, 0, 1, 1, 0, 0, 0⟩, 1), (⟨0, 3, 0, 1, 1, 0, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 0, 1, 0, 0⟩, 1), (⟨0, 3, 1, 0, 0, 1, 0, 0⟩, 1), (⟨3, 0, 0, 1, 0, 1, 0, 0⟩, 1),
    (⟨0, 3, 0, 1, 0, 1, 0, 0⟩, 1)]

private def groups_11_17 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 1, 0, 0], [0, 1, 3, 1, 0, 0], [1, 0, 1, 3, 0, 0], [0, 1, 1, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 1, 1, 0, 0, 0], [1, 3, 1, 0, 0, 0], [3, 1, 0, 1, 0, 0], [1, 3, 0, 1, 0, 0]])
]

private def tsL8_11_17 : List (L8 × Int) :=
  [(⟨1, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 1, 0, 0, 0, 0, 0⟩, 2), (⟨1, 3, 1, 0, 0, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 1, 0, 0, 0, 0⟩, 2), (⟨1, 3, 0, 1, 0, 0, 0, 0⟩, 2)]

private def groups_11_18 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 1, 1, 0, 0], [0, 3, 1, 1, 0, 0]]),
  ([⟨1, by decide⟩],
    [[1, 1, 3, 0, 0, 0], [1, 1, 0, 3, 0, 0]])
]

private def tsL8_11_18 : List (L8 × Int) :=
  [(⟨3, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨0, 3, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 0, 0, 0, 0⟩, 4),
    (⟨1, 1, 0, 3, 0, 0, 0, 0⟩, 4)]

private def groups_11_19 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 3, 2], [0, 0, 0, 1, 3, 2], [0, 0, 1, 0, 2, 3], [0, 0, 0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 3, 2], [0, 1, 0, 0, 3, 2], [1, 0, 0, 0, 2, 3], [0, 1, 0, 0, 2, 3]])
]

private def tsL8_11_19 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 3, 2, 0, 0⟩, 2), (⟨0, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨0, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨1, 0, 0, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 0, 0, 3, 2, 0, 0⟩, 2),
    (⟨1, 0, 0, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 0, 2, 3, 0, 0⟩, 2)]

private def groups_11_20 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0, 2, 1], [0, 0, 0, 3, 2, 1], [0, 0, 3, 0, 1, 2], [0, 0, 0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0, 2, 1], [0, 3, 0, 0, 2, 1], [3, 0, 0, 0, 1, 2], [0, 3, 0, 0, 1, 2]])
]

private def tsL8_11_20 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨3, 0, 0, 0, 2, 1, 0, 0⟩, 2), (⟨0, 3, 0, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 0, 1, 2, 0, 0⟩, 2)]

private def groups_11_21 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 0], [0, 0, 1, 2, 3, 0], [0, 0, 2, 1, 0, 3], [0, 0, 1, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 0], [1, 2, 0, 0, 3, 0], [2, 1, 0, 0, 0, 3], [1, 2, 0, 0, 0, 3]])
]

private def tsL8_11_21 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 0, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 0, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 0, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 0, 3, 0, 0⟩, 2)]

private def groups_11_22 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 2, 0], [0, 0, 1, 3, 2, 0], [0, 0, 3, 1, 0, 2], [0, 0, 1, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 2, 0], [1, 3, 0, 0, 2, 0], [3, 1, 0, 0, 0, 2], [1, 3, 0, 0, 0, 2]])
]

private def tsL8_11_22 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 2, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 0, 2, 0, 0⟩, 2), (⟨3, 1, 0, 0, 2, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 2, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 2, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 2, 0, 0⟩, 2)]

private def groups_11_23 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 0], [0, 1, 2, 0, 3, 0], [1, 0, 0, 2, 3, 0], [0, 1, 0, 2, 3, 0],
      [1, 0, 2, 0, 0, 3], [0, 1, 2, 0, 0, 3], [1, 0, 0, 2, 0, 3], [0, 1, 0, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 0], [0, 2, 1, 0, 3, 0], [2, 0, 0, 1, 3, 0], [0, 2, 0, 1, 3, 0],
      [2, 0, 1, 0, 0, 3], [0, 2, 1, 0, 0, 3], [2, 0, 0, 1, 0, 3], [0, 2, 0, 1, 0, 3]])
]

private def tsL8_11_23 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 0, 0, 0⟩, 1), (⟨1, 0, 2, 0, 0, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 0, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 0, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 0, 0, 0⟩, 1), (⟨2, 0, 0, 1, 3, 0, 0, 0⟩, 1), (⟨0, 2, 0, 1, 3, 0, 0, 0⟩, 1),
    (⟨2, 0, 1, 0, 0, 3, 0, 0⟩, 1), (⟨0, 2, 1, 0, 0, 3, 0, 0⟩, 1), (⟨2, 0, 0, 1, 0, 3, 0, 0⟩, 1),
    (⟨0, 2, 0, 1, 0, 3, 0, 0⟩, 1)]

private def groups_11_24 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 2, 0], [0, 1, 3, 0, 2, 0], [1, 0, 0, 3, 2, 0], [0, 1, 0, 3, 2, 0],
      [1, 0, 3, 0, 0, 2], [0, 1, 3, 0, 0, 2], [1, 0, 0, 3, 0, 2], [0, 1, 0, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 2, 0], [0, 3, 1, 0, 2, 0], [3, 0, 0, 1, 2, 0], [0, 3, 0, 1, 2, 0],
      [3, 0, 1, 0, 0, 2], [0, 3, 1, 0, 0, 2], [3, 0, 0, 1, 0, 2], [0, 3, 0, 1, 0, 2]])
]

private def tsL8_11_24 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 0, 0, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 2, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 0, 2, 0, 0⟩, 1), (⟨0, 1, 0, 3, 0, 2, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 2, 0, 0, 0⟩, 1), (⟨3, 0, 0, 1, 2, 0, 0, 0⟩, 1), (⟨0, 3, 0, 1, 2, 0, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 0, 2, 0, 0⟩, 1), (⟨0, 3, 1, 0, 0, 2, 0, 0⟩, 1), (⟨3, 0, 0, 1, 0, 2, 0, 0⟩, 1),
    (⟨0, 3, 0, 1, 0, 2, 0, 0⟩, 1)]

private def groups_11_25 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 0, 0], [0, 1, 3, 2, 0, 0], [1, 0, 2, 3, 0, 0], [0, 1, 2, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 0, 0], [2, 3, 1, 0, 0, 0], [3, 2, 0, 1, 0, 0], [2, 3, 0, 1, 0, 0]])
]

private def tsL8_11_25 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 2), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 2), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, 2), (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, 2),
    (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, 2), (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, 2)]

private def groups_11_26 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1, 0, 0], [0, 3, 2, 1, 0, 0], [3, 0, 1, 2, 0, 0], [0, 3, 1, 2, 0, 0]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0, 0, 0], [1, 2, 3, 0, 0, 0], [2, 1, 0, 3, 0, 0], [1, 2, 0, 3, 0, 0]])
]

private def tsL8_11_26 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, 2), (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, 2),
    (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, 2), (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, 2)]

private def groups_11_27 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 3, 3], [0, 0, 0, 1, 3, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 3, 3], [0, 1, 0, 0, 3, 3]])
]

private def tsL8_11_27 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 3, 3, 0, 0⟩, 4), (⟨0, 0, 0, 1, 3, 3, 0, 0⟩, 4), (⟨1, 0, 0, 0, 3, 3, 0, 0⟩, 4),
    (⟨0, 1, 0, 0, 3, 3, 0, 0⟩, 4)]

private def groups_11_28 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0, 3, 1], [0, 0, 0, 3, 3, 1], [0, 0, 3, 0, 1, 3], [0, 0, 0, 3, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0, 3, 1], [0, 3, 0, 0, 3, 1], [3, 0, 0, 0, 1, 3], [0, 3, 0, 0, 1, 3]])
]

private def tsL8_11_28 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 0, 3, 3, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 0, 3, 1, 3, 0, 0⟩, 2), (⟨3, 0, 0, 0, 3, 1, 0, 0⟩, 2), (⟨0, 3, 0, 0, 3, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 0, 1, 3, 0, 0⟩, 2), (⟨0, 3, 0, 0, 1, 3, 0, 0⟩, 2)]

private def groups_11_29 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 3, 0], [0, 0, 1, 3, 3, 0], [0, 0, 3, 1, 0, 3], [0, 0, 1, 3, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 3, 0], [1, 3, 0, 0, 3, 0], [3, 1, 0, 0, 0, 3], [1, 3, 0, 0, 0, 3]])
]

private def tsL8_11_29 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 3, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 0, 3, 0, 0⟩, 2), (⟨3, 1, 0, 0, 3, 0, 0, 0⟩, 2), (⟨1, 3, 0, 0, 3, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 0, 3, 0, 0⟩, 2), (⟨1, 3, 0, 0, 0, 3, 0, 0⟩, 2)]

private def groups_11_30 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 3, 1, 0], [0, 0, 3, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 3, 0, 0, 1, 0], [3, 3, 0, 0, 0, 1]])
]

private def tsL8_11_30 : List (L8 × Int) :=
  [(⟨0, 0, 3, 3, 1, 0, 0, 0⟩, 4), (⟨0, 0, 3, 3, 0, 1, 0, 0⟩, 4), (⟨3, 3, 0, 0, 1, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 0, 0, 1, 0, 0⟩, 4)]

private def groups_11_31 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 3, 0], [0, 1, 3, 0, 3, 0], [1, 0, 0, 3, 3, 0], [0, 1, 0, 3, 3, 0],
      [1, 0, 3, 0, 0, 3], [0, 1, 3, 0, 0, 3], [1, 0, 0, 3, 0, 3], [0, 1, 0, 3, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 3, 0], [0, 3, 1, 0, 3, 0], [3, 0, 0, 1, 3, 0], [0, 3, 0, 1, 3, 0],
      [3, 0, 1, 0, 0, 3], [0, 3, 1, 0, 0, 3], [3, 0, 0, 1, 0, 3], [0, 3, 0, 1, 0, 3]])
]

private def tsL8_11_31 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 3, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 3, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 3, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 3, 0, 0, 0⟩, 1), (⟨1, 0, 3, 0, 0, 3, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 0, 3, 0, 0⟩, 1), (⟨0, 1, 0, 3, 0, 3, 0, 0⟩, 1), (⟨3, 0, 1, 0, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 3, 0, 0, 0⟩, 1), (⟨3, 0, 0, 1, 3, 0, 0, 0⟩, 1), (⟨0, 3, 0, 1, 3, 0, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 0, 3, 0, 0⟩, 1), (⟨0, 3, 1, 0, 0, 3, 0, 0⟩, 1), (⟨3, 0, 0, 1, 0, 3, 0, 0⟩, 1),
    (⟨0, 3, 0, 1, 0, 3, 0, 0⟩, 1)]

private def groups_11_32 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 3, 0, 0], [0, 1, 3, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 3, 1, 0, 0, 0], [3, 3, 0, 1, 0, 0]])
]

private def tsL8_11_32 : List (L8 × Int) :=
  [(⟨1, 0, 3, 3, 0, 0, 0, 0⟩, 4), (⟨0, 1, 3, 3, 0, 0, 0, 0⟩, 4), (⟨3, 3, 1, 0, 0, 0, 0, 0⟩, 4),
    (⟨3, 3, 0, 1, 0, 0, 0, 0⟩, 4)]

private def groups_11_33 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[3, 0, 3, 0, 1, 0], [0, 3, 3, 0, 1, 0], [3, 0, 0, 3, 1, 0], [0, 3, 0, 3, 1, 0],
      [3, 0, 3, 0, 0, 1], [0, 3, 3, 0, 0, 1], [3, 0, 0, 3, 0, 1], [0, 3, 0, 3, 0, 1]])
]

private def tsL8_11_33 : List (L8 × Int) :=
  [(⟨3, 0, 3, 0, 1, 0, 0, 0⟩, 2), (⟨0, 3, 3, 0, 1, 0, 0, 0⟩, 2), (⟨3, 0, 0, 3, 1, 0, 0, 0⟩, 2),
    (⟨0, 3, 0, 3, 1, 0, 0, 0⟩, 2), (⟨3, 0, 3, 0, 0, 1, 0, 0⟩, 2), (⟨0, 3, 3, 0, 0, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 3, 0, 1, 0, 0⟩, 2), (⟨0, 3, 0, 3, 0, 1, 0, 0⟩, 2)]

private def groups_11_34 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 3, 1, 0, 0], [0, 3, 3, 1, 0, 0], [3, 0, 1, 3, 0, 0], [0, 3, 1, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 1, 3, 0, 0, 0], [1, 3, 3, 0, 0, 0], [3, 1, 0, 3, 0, 0], [1, 3, 0, 3, 0, 0]])
]

private def tsL8_11_34 : List (L8 × Int) :=
  [(⟨3, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 3, 3, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 3, 0, 0, 0, 0, 0⟩, 2), (⟨1, 3, 3, 0, 0, 0, 0, 0⟩, 2),
    (⟨3, 1, 0, 3, 0, 0, 0, 0⟩, 2), (⟨1, 3, 0, 3, 0, 0, 0, 0⟩, 2)]

private def groups_11_35 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 2, 2]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 2, 2]])
]

private def tsL8_11_35 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 2, 2, 0, 0⟩, 8), (⟨1, 1, 0, 0, 2, 2, 0, 0⟩, 8)]

private def groups_11_36 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 2, 1], [0, 0, 1, 2, 2, 1], [0, 0, 2, 1, 1, 2], [0, 0, 1, 2, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 2, 1], [1, 2, 0, 0, 2, 1], [2, 1, 0, 0, 1, 2], [1, 2, 0, 0, 1, 2]])
]

private def tsL8_11_36 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 1, 2, 0, 0⟩, 2), (⟨2, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 2, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 2, 0, 0⟩, 2)]

private def groups_11_37 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0, 2, 2], [0, 1, 1, 0, 2, 2], [1, 0, 0, 1, 2, 2], [0, 1, 0, 1, 2, 2]])
]

private def tsL8_11_37 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 2, 2, 0, 0⟩, 4), (⟨0, 1, 1, 0, 2, 2, 0, 0⟩, 4), (⟨1, 0, 0, 1, 2, 2, 0, 0⟩, 4),
    (⟨0, 1, 0, 1, 2, 2, 0, 0⟩, 4)]

private def groups_11_38 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 2, 1], [0, 1, 2, 0, 2, 1], [1, 0, 0, 2, 2, 1], [0, 1, 0, 2, 2, 1],
      [1, 0, 2, 0, 1, 2], [0, 1, 2, 0, 1, 2], [1, 0, 0, 2, 1, 2], [0, 1, 0, 2, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 2, 1], [0, 2, 1, 0, 2, 1], [2, 0, 0, 1, 2, 1], [0, 2, 0, 1, 2, 1],
      [2, 0, 1, 0, 1, 2], [0, 2, 1, 0, 1, 2], [2, 0, 0, 1, 1, 2], [0, 2, 0, 1, 1, 2]])
]

private def tsL8_11_38 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 2, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 2, 1, 0, 0⟩, 1), (⟨1, 0, 0, 2, 2, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 2, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 2, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 2, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 1, 2, 0, 0⟩, 1), (⟨0, 1, 0, 2, 1, 2, 0, 0⟩, 1), (⟨2, 0, 1, 0, 2, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 2, 1, 0, 0⟩, 1), (⟨2, 0, 0, 1, 2, 1, 0, 0⟩, 1), (⟨0, 2, 0, 1, 2, 1, 0, 0⟩, 1),
    (⟨2, 0, 1, 0, 1, 2, 0, 0⟩, 1), (⟨0, 2, 1, 0, 1, 2, 0, 0⟩, 1), (⟨2, 0, 0, 1, 1, 2, 0, 0⟩, 1),
    (⟨0, 2, 0, 1, 1, 2, 0, 0⟩, 1)]

private def groups_11_39 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 1, 2, 0], [0, 1, 2, 1, 2, 0], [1, 0, 1, 2, 2, 0], [0, 1, 1, 2, 2, 0],
      [1, 0, 2, 1, 0, 2], [0, 1, 2, 1, 0, 2], [1, 0, 1, 2, 0, 2], [0, 1, 1, 2, 0, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 0, 2, 0], [1, 2, 1, 0, 2, 0], [2, 1, 0, 1, 2, 0], [1, 2, 0, 1, 2, 0],
      [2, 1, 1, 0, 0, 2], [1, 2, 1, 0, 0, 2], [2, 1, 0, 1, 0, 2], [1, 2, 0, 1, 0, 2]])
]

private def tsL8_11_39 : List (L8 × Int) :=
  [(⟨1, 0, 2, 1, 2, 0, 0, 0⟩, 1), (⟨0, 1, 2, 1, 2, 0, 0, 0⟩, 1), (⟨1, 0, 1, 2, 2, 0, 0, 0⟩, 1),
    (⟨0, 1, 1, 2, 2, 0, 0, 0⟩, 1), (⟨1, 0, 2, 1, 0, 2, 0, 0⟩, 1), (⟨0, 1, 2, 1, 0, 2, 0, 0⟩, 1),
    (⟨1, 0, 1, 2, 0, 2, 0, 0⟩, 1), (⟨0, 1, 1, 2, 0, 2, 0, 0⟩, 1), (⟨2, 1, 1, 0, 2, 0, 0, 0⟩, 1),
    (⟨1, 2, 1, 0, 2, 0, 0, 0⟩, 1), (⟨2, 1, 0, 1, 2, 0, 0, 0⟩, 1), (⟨1, 2, 0, 1, 2, 0, 0, 0⟩, 1),
    (⟨2, 1, 1, 0, 0, 2, 0, 0⟩, 1), (⟨1, 2, 1, 0, 0, 2, 0, 0⟩, 1), (⟨2, 1, 0, 1, 0, 2, 0, 0⟩, 1),
    (⟨1, 2, 0, 1, 0, 2, 0, 0⟩, 1)]

private def groups_11_40 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 2, 1, 0], [0, 1, 2, 2, 1, 0], [1, 0, 2, 2, 0, 1], [0, 1, 2, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 2, 1, 0, 1, 0], [2, 2, 0, 1, 1, 0], [2, 2, 1, 0, 0, 1], [2, 2, 0, 1, 0, 1]])
]

private def tsL8_11_40 : List (L8 × Int) :=
  [(⟨1, 0, 2, 2, 1, 0, 0, 0⟩, 2), (⟨0, 1, 2, 2, 1, 0, 0, 0⟩, 2), (⟨1, 0, 2, 2, 0, 1, 0, 0⟩, 2),
    (⟨0, 1, 2, 2, 0, 1, 0, 0⟩, 2), (⟨2, 2, 1, 0, 1, 0, 0, 0⟩, 2), (⟨2, 2, 0, 1, 1, 0, 0, 0⟩, 2),
    (⟨2, 2, 1, 0, 0, 1, 0, 0⟩, 2), (⟨2, 2, 0, 1, 0, 1, 0, 0⟩, 2)]

private def groups_11_41 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 1, 2, 2, 0, 0]]),
  ([⟨1, by decide⟩],
    [[2, 2, 1, 1, 0, 0]])
]

private def tsL8_11_41 : List (L8 × Int) :=
  [(⟨1, 1, 2, 2, 0, 0, 0, 0⟩, 8), (⟨2, 2, 1, 1, 0, 0, 0, 0⟩, 8)]

private def groups_11_42 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[2, 1, 2, 1, 0, 0], [1, 2, 2, 1, 0, 0], [2, 1, 1, 2, 0, 0], [1, 2, 1, 2, 0, 0]])
]

private def tsL8_11_42 : List (L8 × Int) :=
  [(⟨2, 1, 2, 1, 0, 0, 0, 0⟩, 4), (⟨1, 2, 2, 1, 0, 0, 0, 0⟩, 4), (⟨2, 1, 1, 2, 0, 0, 0, 0⟩, 4),
    (⟨1, 2, 1, 2, 0, 0, 0, 0⟩, 4)]

private def groups_11_43 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 3, 2], [0, 0, 1, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 3, 2], [1, 1, 0, 0, 2, 3]])
]

private def tsL8_11_43 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 4), (⟨1, 1, 0, 0, 3, 2, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 2, 3, 0, 0⟩, 4)]

private def groups_11_44 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 1], [0, 0, 1, 2, 3, 1], [0, 0, 2, 1, 1, 3], [0, 0, 1, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3]])
]

private def tsL8_11_44 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 2)]

private def groups_11_45 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 2, 1], [0, 0, 1, 3, 2, 1], [0, 0, 3, 1, 1, 2], [0, 0, 1, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1], [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2]])
]

private def tsL8_11_45 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 1, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2), (⟨3, 1, 0, 0, 2, 1, 0, 0⟩, 2), (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, 2), (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, 2)]

private def groups_11_46 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2, 1, 1], [0, 0, 2, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1]])
]

private def tsL8_11_46 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, 4)]

private def groups_11_47 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0, 3, 2], [0, 1, 1, 0, 3, 2], [1, 0, 0, 1, 3, 2], [0, 1, 0, 1, 3, 2],
      [1, 0, 1, 0, 2, 3], [0, 1, 1, 0, 2, 3], [1, 0, 0, 1, 2, 3], [0, 1, 0, 1, 2, 3]])
]

private def tsL8_11_47 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 1, 0, 3, 2, 0, 0⟩, 2), (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 2), (⟨1, 0, 1, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 2)]

private def groups_11_48 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1],
      [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3], [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3]])
]

private def tsL8_11_48 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 1), (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 1), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 1),
    (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 1), (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 1), (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 1),
    (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 1)]

private def groups_11_49 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1], [1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1],
      [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1], [3, 0, 0, 1, 2, 1], [0, 3, 0, 1, 2, 1],
      [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2], [3, 0, 0, 1, 1, 2], [0, 3, 0, 1, 1, 2]])
]

private def tsL8_11_49 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 1), (⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 1), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 1), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, 1), (⟨3, 0, 0, 1, 2, 1, 0, 0⟩, 1), (⟨0, 3, 0, 1, 2, 1, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, 1), (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, 1), (⟨3, 0, 0, 1, 1, 2, 0, 0⟩, 1),
    (⟨0, 3, 0, 1, 1, 2, 0, 0⟩, 1)]

private def groups_11_50 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1]])
]

private def tsL8_11_50 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1), (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 1),
    (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 1), (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 1), (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, 1),
    (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, 1)]

private def groups_11_51 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1]])
]

private def tsL8_11_51 : List (L8 × Int) :=
  [(⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 2), (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 2), (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 2),
    (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 2), (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, 2), (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 2)]

private def groups_11_52 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 1, 1, 0], [0, 2, 3, 1, 1, 0], [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0],
      [2, 0, 3, 1, 0, 1], [0, 2, 3, 1, 0, 1], [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0], [3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0],
      [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1], [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1]])
]

private def tsL8_11_52 : List (L8 × Int) :=
  [(⟨2, 0, 3, 1, 1, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 1, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 1, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 1, 0, 0⟩, 1),
    (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 1), (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 1), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 1), (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 1),
    (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 1), (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 1), (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 1),
    (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 1)]

private def groups_11_53 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1, 1, 0], [0, 3, 2, 1, 1, 0], [3, 0, 1, 2, 1, 0], [0, 3, 1, 2, 1, 0],
      [3, 0, 2, 1, 0, 1], [0, 3, 2, 1, 0, 1], [3, 0, 1, 2, 0, 1], [0, 3, 1, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0, 1, 0], [1, 2, 3, 0, 1, 0], [2, 1, 0, 3, 1, 0], [1, 2, 0, 3, 1, 0],
      [2, 1, 3, 0, 0, 1], [1, 2, 3, 0, 0, 1], [2, 1, 0, 3, 0, 1], [1, 2, 0, 3, 0, 1]])
]

private def tsL8_11_53 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 1, 0, 0, 0⟩, 1), (⟨0, 3, 2, 1, 1, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 1, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 1, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 1, 0, 0⟩, 1),
    (⟨3, 0, 1, 2, 0, 1, 0, 0⟩, 1), (⟨0, 3, 1, 2, 0, 1, 0, 0⟩, 1), (⟨2, 1, 3, 0, 1, 0, 0, 0⟩, 1),
    (⟨1, 2, 3, 0, 1, 0, 0, 0⟩, 1), (⟨2, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 1, 0, 0, 0⟩, 1),
    (⟨2, 1, 3, 0, 0, 1, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 1, 0, 0⟩, 1), (⟨2, 1, 0, 3, 0, 1, 0, 0⟩, 1),
    (⟨1, 2, 0, 3, 0, 1, 0, 0⟩, 1)]

private def groups_11_54 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 3], [0, 0, 1, 2, 3, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 3], [1, 2, 0, 0, 3, 3]])
]

private def tsL8_11_54 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 3, 0, 0⟩, 4), (⟨0, 0, 1, 2, 3, 3, 0, 0⟩, 4), (⟨2, 1, 0, 0, 3, 3, 0, 0⟩, 4),
    (⟨1, 2, 0, 0, 3, 3, 0, 0⟩, 4)]

private def groups_11_55 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 3, 2], [0, 0, 1, 3, 3, 2], [0, 0, 3, 1, 2, 3], [0, 0, 1, 3, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 3, 2], [1, 3, 0, 0, 3, 2], [3, 1, 0, 0, 2, 3], [1, 3, 0, 0, 2, 3]])
]

private def tsL8_11_55 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 3, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 2, 3, 0, 0⟩, 2), (⟨3, 1, 0, 0, 3, 2, 0, 0⟩, 2), (⟨1, 3, 0, 0, 3, 2, 0, 0⟩, 2),
    (⟨3, 1, 0, 0, 2, 3, 0, 0⟩, 2), (⟨1, 3, 0, 0, 2, 3, 0, 0⟩, 2)]

private def groups_11_56 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 3, 2, 1], [0, 0, 3, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 3, 0, 0, 2, 1], [3, 3, 0, 0, 1, 2]])
]

private def tsL8_11_56 : List (L8 × Int) :=
  [(⟨0, 0, 3, 3, 2, 1, 0, 0⟩, 4), (⟨0, 0, 3, 3, 1, 2, 0, 0⟩, 4), (⟨3, 3, 0, 0, 2, 1, 0, 0⟩, 4),
    (⟨3, 3, 0, 0, 1, 2, 0, 0⟩, 4)]

private def groups_11_57 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 3], [0, 1, 2, 0, 3, 3], [1, 0, 0, 2, 3, 3], [0, 1, 0, 2, 3, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 3], [0, 2, 1, 0, 3, 3], [2, 0, 0, 1, 3, 3], [0, 2, 0, 1, 3, 3]])
]

private def tsL8_11_57 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 3, 0, 0⟩, 2), (⟨0, 1, 2, 0, 3, 3, 0, 0⟩, 2), (⟨1, 0, 0, 2, 3, 3, 0, 0⟩, 2),
    (⟨0, 1, 0, 2, 3, 3, 0, 0⟩, 2), (⟨2, 0, 1, 0, 3, 3, 0, 0⟩, 2), (⟨0, 2, 1, 0, 3, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 1, 3, 3, 0, 0⟩, 2), (⟨0, 2, 0, 1, 3, 3, 0, 0⟩, 2)]

private def groups_11_58 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 3, 2], [0, 1, 3, 0, 3, 2], [1, 0, 0, 3, 3, 2], [0, 1, 0, 3, 3, 2],
      [1, 0, 3, 0, 2, 3], [0, 1, 3, 0, 2, 3], [1, 0, 0, 3, 2, 3], [0, 1, 0, 3, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 3, 2], [0, 3, 1, 0, 3, 2], [3, 0, 0, 1, 3, 2], [0, 3, 0, 1, 3, 2],
      [3, 0, 1, 0, 2, 3], [0, 3, 1, 0, 2, 3], [3, 0, 0, 1, 2, 3], [0, 3, 0, 1, 2, 3]])
]

private def tsL8_11_58 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 3, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 3, 2, 0, 0⟩, 1), (⟨1, 0, 0, 3, 3, 2, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 3, 2, 0, 0⟩, 1), (⟨1, 0, 3, 0, 2, 3, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 2, 3, 0, 0⟩, 1), (⟨0, 1, 0, 3, 2, 3, 0, 0⟩, 1), (⟨3, 0, 1, 0, 3, 2, 0, 0⟩, 1),
    (⟨0, 3, 1, 0, 3, 2, 0, 0⟩, 1), (⟨3, 0, 0, 1, 3, 2, 0, 0⟩, 1), (⟨0, 3, 0, 1, 3, 2, 0, 0⟩, 1),
    (⟨3, 0, 1, 0, 2, 3, 0, 0⟩, 1), (⟨0, 3, 1, 0, 2, 3, 0, 0⟩, 1), (⟨3, 0, 0, 1, 2, 3, 0, 0⟩, 1),
    (⟨0, 3, 0, 1, 2, 3, 0, 0⟩, 1)]

private def groups_11_59 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 3, 0], [0, 1, 3, 2, 3, 0], [1, 0, 2, 3, 3, 0], [0, 1, 2, 3, 3, 0],
      [1, 0, 3, 2, 0, 3], [0, 1, 3, 2, 0, 3], [1, 0, 2, 3, 0, 3], [0, 1, 2, 3, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 3, 0], [2, 3, 1, 0, 3, 0], [3, 2, 0, 1, 3, 0], [2, 3, 0, 1, 3, 0],
      [3, 2, 1, 0, 0, 3], [2, 3, 1, 0, 0, 3], [3, 2, 0, 1, 0, 3], [2, 3, 0, 1, 0, 3]])
]

private def tsL8_11_59 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 3, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 3, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 3, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 3, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 3, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 3, 0, 0⟩, 1),
    (⟨1, 0, 2, 3, 0, 3, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 3, 0, 0⟩, 1), (⟨3, 2, 1, 0, 3, 0, 0, 0⟩, 1),
    (⟨2, 3, 1, 0, 3, 0, 0, 0⟩, 1), (⟨3, 2, 0, 1, 3, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 3, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 3, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 3, 0, 0⟩, 1), (⟨3, 2, 0, 1, 0, 3, 0, 0⟩, 1),
    (⟨2, 3, 0, 1, 0, 3, 0, 0⟩, 1)]

private def groups_11_60 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[3, 0, 3, 0, 2, 1], [0, 3, 3, 0, 2, 1], [3, 0, 0, 3, 2, 1], [0, 3, 0, 3, 2, 1],
      [3, 0, 3, 0, 1, 2], [0, 3, 3, 0, 1, 2], [3, 0, 0, 3, 1, 2], [0, 3, 0, 3, 1, 2]])
]

private def tsL8_11_60 : List (L8 × Int) :=
  [(⟨3, 0, 3, 0, 2, 1, 0, 0⟩, 2), (⟨0, 3, 3, 0, 2, 1, 0, 0⟩, 2), (⟨3, 0, 0, 3, 2, 1, 0, 0⟩, 2),
    (⟨0, 3, 0, 3, 2, 1, 0, 0⟩, 2), (⟨3, 0, 3, 0, 1, 2, 0, 0⟩, 2), (⟨0, 3, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨0, 3, 0, 3, 1, 2, 0, 0⟩, 2)]

private def groups_11_61 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1, 3, 0], [0, 3, 2, 1, 3, 0], [3, 0, 1, 2, 3, 0], [0, 3, 1, 2, 3, 0],
      [3, 0, 2, 1, 0, 3], [0, 3, 2, 1, 0, 3], [3, 0, 1, 2, 0, 3], [0, 3, 1, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0, 3, 0], [1, 2, 3, 0, 3, 0], [2, 1, 0, 3, 3, 0], [1, 2, 0, 3, 3, 0],
      [2, 1, 3, 0, 0, 3], [1, 2, 3, 0, 0, 3], [2, 1, 0, 3, 0, 3], [1, 2, 0, 3, 0, 3]])
]

private def tsL8_11_61 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 3, 0, 0, 0⟩, 1), (⟨0, 3, 2, 1, 3, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 3, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 3, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 3, 0, 0⟩, 1),
    (⟨3, 0, 1, 2, 0, 3, 0, 0⟩, 1), (⟨0, 3, 1, 2, 0, 3, 0, 0⟩, 1), (⟨2, 1, 3, 0, 3, 0, 0, 0⟩, 1),
    (⟨1, 2, 3, 0, 3, 0, 0, 0⟩, 1), (⟨2, 1, 0, 3, 3, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 3, 0, 0, 0⟩, 1),
    (⟨2, 1, 3, 0, 0, 3, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 3, 0, 0⟩, 1), (⟨2, 1, 0, 3, 0, 3, 0, 0⟩, 1),
    (⟨1, 2, 0, 3, 0, 3, 0, 0⟩, 1)]

private def groups_11_62 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 3, 2], [0, 0, 1, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 3, 2], [1, 1, 0, 0, 2, 3]])
]

private def tsL8_11_62 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 3, 2, 0, 0⟩, 4), (⟨0, 0, 1, 1, 2, 3, 0, 0⟩, 4), (⟨1, 1, 0, 0, 3, 2, 0, 0⟩, 4),
    (⟨1, 1, 0, 0, 2, 3, 0, 0⟩, 4)]

private def groups_11_63 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 1], [0, 0, 1, 2, 3, 1], [0, 0, 2, 1, 1, 3], [0, 0, 1, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3]])
]

private def tsL8_11_63 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, 2)]

private def groups_11_64 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2, 1, 1], [0, 0, 2, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1]])
]

private def tsL8_11_64 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 1, 0, 0⟩, 4),
    (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, 4)]

private def groups_11_65 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[1, 0, 1, 0, 3, 2], [0, 1, 1, 0, 3, 2], [1, 0, 0, 1, 3, 2], [0, 1, 0, 1, 3, 2],
      [1, 0, 1, 0, 2, 3], [0, 1, 1, 0, 2, 3], [1, 0, 0, 1, 2, 3], [0, 1, 0, 1, 2, 3]])
]

private def tsL8_11_65 : List (L8 × Int) :=
  [(⟨1, 0, 1, 0, 3, 2, 0, 0⟩, 2), (⟨0, 1, 1, 0, 3, 2, 0, 0⟩, 2), (⟨1, 0, 0, 1, 3, 2, 0, 0⟩, 2),
    (⟨0, 1, 0, 1, 3, 2, 0, 0⟩, 2), (⟨1, 0, 1, 0, 2, 3, 0, 0⟩, 2), (⟨0, 1, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨1, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨0, 1, 0, 1, 2, 3, 0, 0⟩, 2)]

private def groups_11_66 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1],
      [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3], [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3]])
]

private def tsL8_11_66 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, 1), (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, 1), (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, 1),
    (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, 1), (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, 1), (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, 1),
    (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, 1)]

private def groups_11_67 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1]])
]

private def tsL8_11_67 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1), (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, 1),
    (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, 1), (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, 1), (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, 1),
    (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, 1)]

private def groups_11_68 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1]])
]

private def tsL8_11_68 : List (L8 × Int) :=
  [(⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 2), (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 2), (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 2),
    (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 2), (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, 2), (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, 2),
    (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, 2), (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, 2)]

private def groups_11_69 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 1, 1, 0], [0, 2, 3, 1, 1, 0], [2, 0, 1, 3, 1, 0], [0, 2, 1, 3, 1, 0],
      [2, 0, 3, 1, 0, 1], [0, 2, 3, 1, 0, 1], [2, 0, 1, 3, 0, 1], [0, 2, 1, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 1, 2, 0, 1, 0], [1, 3, 2, 0, 1, 0], [3, 1, 0, 2, 1, 0], [1, 3, 0, 2, 1, 0],
      [3, 1, 2, 0, 0, 1], [1, 3, 2, 0, 0, 1], [3, 1, 0, 2, 0, 1], [1, 3, 0, 2, 0, 1]])
]

private def tsL8_11_69 : List (L8 × Int) :=
  [(⟨2, 0, 3, 1, 1, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 1, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 1, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 1, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 1, 0, 0⟩, 1),
    (⟨2, 0, 1, 3, 0, 1, 0, 0⟩, 1), (⟨0, 2, 1, 3, 0, 1, 0, 0⟩, 1), (⟨3, 1, 2, 0, 1, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 1, 0, 0, 0⟩, 1), (⟨3, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 1, 0, 0, 0⟩, 1),
    (⟨3, 1, 2, 0, 0, 1, 0, 0⟩, 1), (⟨1, 3, 2, 0, 0, 1, 0, 0⟩, 1), (⟨3, 1, 0, 2, 0, 1, 0, 0⟩, 1),
    (⟨1, 3, 0, 2, 0, 1, 0, 0⟩, 1)]

private def groups_11_70 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 2], [0, 0, 1, 2, 3, 2], [0, 0, 2, 1, 2, 3], [0, 0, 1, 2, 2, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 2], [1, 2, 0, 0, 3, 2], [2, 1, 0, 0, 2, 3], [1, 2, 0, 0, 2, 3]])
]

private def tsL8_11_70 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 2, 0, 0⟩, 2), (⟨0, 0, 2, 1, 2, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 2, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 2, 0, 0⟩, 2), (⟨1, 2, 0, 0, 3, 2, 0, 0⟩, 2),
    (⟨2, 1, 0, 0, 2, 3, 0, 0⟩, 2), (⟨1, 2, 0, 0, 2, 3, 0, 0⟩, 2)]

private def groups_11_71 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 2, 2], [0, 0, 1, 3, 2, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 2, 2], [1, 3, 0, 0, 2, 2]])
]

private def tsL8_11_71 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 2, 2, 0, 0⟩, 4), (⟨0, 0, 1, 3, 2, 2, 0, 0⟩, 4), (⟨3, 1, 0, 0, 2, 2, 0, 0⟩, 4),
    (⟨1, 3, 0, 0, 2, 2, 0, 0⟩, 4)]

private def groups_11_72 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 2, 3, 1], [0, 0, 2, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 2, 0, 0, 3, 1], [2, 2, 0, 0, 1, 3]])
]

private def tsL8_11_72 : List (L8 × Int) :=
  [(⟨0, 0, 2, 2, 3, 1, 0, 0⟩, 4), (⟨0, 0, 2, 2, 1, 3, 0, 0⟩, 4), (⟨2, 2, 0, 0, 3, 1, 0, 0⟩, 4),
    (⟨2, 2, 0, 0, 1, 3, 0, 0⟩, 4)]

private def groups_11_73 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2, 2, 1], [0, 0, 2, 3, 2, 1], [0, 0, 3, 2, 1, 2], [0, 0, 2, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0, 2, 1], [2, 3, 0, 0, 2, 1], [3, 2, 0, 0, 1, 2], [2, 3, 0, 0, 1, 2]])
]

private def tsL8_11_73 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 2, 3, 1, 2, 0, 0⟩, 2), (⟨3, 2, 0, 0, 2, 1, 0, 0⟩, 2), (⟨2, 3, 0, 0, 2, 1, 0, 0⟩, 2),
    (⟨3, 2, 0, 0, 1, 2, 0, 0⟩, 2), (⟨2, 3, 0, 0, 1, 2, 0, 0⟩, 2)]

private def groups_11_74 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 2], [0, 1, 2, 0, 3, 2], [1, 0, 0, 2, 3, 2], [0, 1, 0, 2, 3, 2],
      [1, 0, 2, 0, 2, 3], [0, 1, 2, 0, 2, 3], [1, 0, 0, 2, 2, 3], [0, 1, 0, 2, 2, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 2], [0, 2, 1, 0, 3, 2], [2, 0, 0, 1, 3, 2], [0, 2, 0, 1, 3, 2],
      [2, 0, 1, 0, 2, 3], [0, 2, 1, 0, 2, 3], [2, 0, 0, 1, 2, 3], [0, 2, 0, 1, 2, 3]])
]

private def tsL8_11_74 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 2, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 2, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 2, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 2, 0, 0⟩, 1), (⟨1, 0, 2, 0, 2, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 2, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 2, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 2, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 2, 0, 0⟩, 1),
    (⟨0, 2, 1, 0, 3, 2, 0, 0⟩, 1), (⟨2, 0, 0, 1, 3, 2, 0, 0⟩, 1), (⟨0, 2, 0, 1, 3, 2, 0, 0⟩, 1),
    (⟨2, 0, 1, 0, 2, 3, 0, 0⟩, 1), (⟨0, 2, 1, 0, 2, 3, 0, 0⟩, 1), (⟨2, 0, 0, 1, 2, 3, 0, 0⟩, 1),
    (⟨0, 2, 0, 1, 2, 3, 0, 0⟩, 1)]

private def groups_11_75 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 2, 2], [0, 1, 3, 0, 2, 2], [1, 0, 0, 3, 2, 2], [0, 1, 0, 3, 2, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 2, 2], [0, 3, 1, 0, 2, 2], [3, 0, 0, 1, 2, 2], [0, 3, 0, 1, 2, 2]])
]

private def tsL8_11_75 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 2, 2, 0, 0⟩, 2), (⟨0, 1, 3, 0, 2, 2, 0, 0⟩, 2), (⟨1, 0, 0, 3, 2, 2, 0, 0⟩, 2),
    (⟨0, 1, 0, 3, 2, 2, 0, 0⟩, 2), (⟨3, 0, 1, 0, 2, 2, 0, 0⟩, 2), (⟨0, 3, 1, 0, 2, 2, 0, 0⟩, 2),
    (⟨3, 0, 0, 1, 2, 2, 0, 0⟩, 2), (⟨0, 3, 0, 1, 2, 2, 0, 0⟩, 2)]

private def groups_11_76 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 2, 0], [0, 1, 3, 2, 2, 0], [1, 0, 2, 3, 2, 0], [0, 1, 2, 3, 2, 0],
      [1, 0, 3, 2, 0, 2], [0, 1, 3, 2, 0, 2], [1, 0, 2, 3, 0, 2], [0, 1, 2, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 2, 0], [2, 3, 1, 0, 2, 0], [3, 2, 0, 1, 2, 0], [2, 3, 0, 1, 2, 0],
      [3, 2, 1, 0, 0, 2], [2, 3, 1, 0, 0, 2], [3, 2, 0, 1, 0, 2], [2, 3, 0, 1, 0, 2]])
]

private def tsL8_11_76 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 2, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 2, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 2, 0, 0⟩, 1),
    (⟨1, 0, 2, 3, 0, 2, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 2, 0, 0⟩, 1), (⟨3, 2, 1, 0, 2, 0, 0, 0⟩, 1),
    (⟨2, 3, 1, 0, 2, 0, 0, 0⟩, 1), (⟨3, 2, 0, 1, 2, 0, 0, 0⟩, 1), (⟨2, 3, 0, 1, 2, 0, 0, 0⟩, 1),
    (⟨3, 2, 1, 0, 0, 2, 0, 0⟩, 1), (⟨2, 3, 1, 0, 0, 2, 0, 0⟩, 1), (⟨3, 2, 0, 1, 0, 2, 0, 0⟩, 1),
    (⟨2, 3, 0, 1, 0, 2, 0, 0⟩, 1)]

private def groups_11_77 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩, ⟨1, by decide⟩],
    [[2, 0, 2, 0, 3, 1], [0, 2, 2, 0, 3, 1], [2, 0, 0, 2, 3, 1], [0, 2, 0, 2, 3, 1],
      [2, 0, 2, 0, 1, 3], [0, 2, 2, 0, 1, 3], [2, 0, 0, 2, 1, 3], [0, 2, 0, 2, 1, 3]])
]

private def tsL8_11_77 : List (L8 × Int) :=
  [(⟨2, 0, 2, 0, 3, 1, 0, 0⟩, 2), (⟨0, 2, 2, 0, 3, 1, 0, 0⟩, 2), (⟨2, 0, 0, 2, 3, 1, 0, 0⟩, 2),
    (⟨0, 2, 0, 2, 3, 1, 0, 0⟩, 2), (⟨2, 0, 2, 0, 1, 3, 0, 0⟩, 2), (⟨0, 2, 2, 0, 1, 3, 0, 0⟩, 2),
    (⟨2, 0, 0, 2, 1, 3, 0, 0⟩, 2), (⟨0, 2, 0, 2, 1, 3, 0, 0⟩, 2)]

private def groups_11_78 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 0, 2, 1], [0, 2, 3, 0, 2, 1], [2, 0, 0, 3, 2, 1], [0, 2, 0, 3, 2, 1],
      [2, 0, 3, 0, 1, 2], [0, 2, 3, 0, 1, 2], [2, 0, 0, 3, 1, 2], [0, 2, 0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 2, 0, 2, 1], [0, 3, 2, 0, 2, 1], [3, 0, 0, 2, 2, 1], [0, 3, 0, 2, 2, 1],
      [3, 0, 2, 0, 1, 2], [0, 3, 2, 0, 1, 2], [3, 0, 0, 2, 1, 2], [0, 3, 0, 2, 1, 2]])
]

private def tsL8_11_78 : List (L8 × Int) :=
  [(⟨2, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 2, 3, 0, 2, 1, 0, 0⟩, 1), (⟨2, 0, 0, 3, 2, 1, 0, 0⟩, 1),
    (⟨0, 2, 0, 3, 2, 1, 0, 0⟩, 1), (⟨2, 0, 3, 0, 1, 2, 0, 0⟩, 1), (⟨0, 2, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨2, 0, 0, 3, 1, 2, 0, 0⟩, 1), (⟨0, 2, 0, 3, 1, 2, 0, 0⟩, 1), (⟨3, 0, 2, 0, 2, 1, 0, 0⟩, 1),
    (⟨0, 3, 2, 0, 2, 1, 0, 0⟩, 1), (⟨3, 0, 0, 2, 2, 1, 0, 0⟩, 1), (⟨0, 3, 0, 2, 2, 1, 0, 0⟩, 1),
    (⟨3, 0, 2, 0, 1, 2, 0, 0⟩, 1), (⟨0, 3, 2, 0, 1, 2, 0, 0⟩, 1), (⟨3, 0, 0, 2, 1, 2, 0, 0⟩, 1),
    (⟨0, 3, 0, 2, 1, 2, 0, 0⟩, 1)]

private def groups_11_79 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 1, 2, 0], [0, 2, 3, 1, 2, 0], [2, 0, 1, 3, 2, 0], [0, 2, 1, 3, 2, 0],
      [2, 0, 3, 1, 0, 2], [0, 2, 3, 1, 0, 2], [2, 0, 1, 3, 0, 2], [0, 2, 1, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 2, 0, 2, 0], [1, 3, 2, 0, 2, 0], [3, 1, 0, 2, 2, 0], [1, 3, 0, 2, 2, 0],
      [3, 1, 2, 0, 0, 2], [1, 3, 2, 0, 0, 2], [3, 1, 0, 2, 0, 2], [1, 3, 0, 2, 0, 2]])
]

private def tsL8_11_79 : List (L8 × Int) :=
  [(⟨2, 0, 3, 1, 2, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 2, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 2, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 2, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 2, 0, 0⟩, 1),
    (⟨2, 0, 1, 3, 0, 2, 0, 0⟩, 1), (⟨0, 2, 1, 3, 0, 2, 0, 0⟩, 1), (⟨3, 1, 2, 0, 2, 0, 0, 0⟩, 1),
    (⟨1, 3, 2, 0, 2, 0, 0, 0⟩, 1), (⟨3, 1, 0, 2, 2, 0, 0, 0⟩, 1), (⟨1, 3, 0, 2, 2, 0, 0, 0⟩, 1),
    (⟨3, 1, 2, 0, 0, 2, 0, 0⟩, 1), (⟨1, 3, 2, 0, 0, 2, 0, 0⟩, 1), (⟨3, 1, 0, 2, 0, 2, 0, 0⟩, 1),
    (⟨1, 3, 0, 2, 0, 2, 0, 0⟩, 1)]

private def groups_11_80 : List (List (Fin outer_11.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1, 2, 0], [0, 3, 2, 1, 2, 0], [3, 0, 1, 2, 2, 0], [0, 3, 1, 2, 2, 0],
      [3, 0, 2, 1, 0, 2], [0, 3, 2, 1, 0, 2], [3, 0, 1, 2, 0, 2], [0, 3, 1, 2, 0, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0, 2, 0], [1, 2, 3, 0, 2, 0], [2, 1, 0, 3, 2, 0], [1, 2, 0, 3, 2, 0],
      [2, 1, 3, 0, 0, 2], [1, 2, 3, 0, 0, 2], [2, 1, 0, 3, 0, 2], [1, 2, 0, 3, 0, 2]])
]

private def tsL8_11_80 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 2, 0, 0, 0⟩, 1), (⟨0, 3, 2, 1, 2, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 2, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 2, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 2, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 2, 0, 0⟩, 1),
    (⟨3, 0, 1, 2, 0, 2, 0, 0⟩, 1), (⟨0, 3, 1, 2, 0, 2, 0, 0⟩, 1), (⟨2, 1, 3, 0, 2, 0, 0, 0⟩, 1),
    (⟨1, 2, 3, 0, 2, 0, 0, 0⟩, 1), (⟨2, 1, 0, 3, 2, 0, 0, 0⟩, 1), (⟨1, 2, 0, 3, 2, 0, 0, 0⟩, 1),
    (⟨2, 1, 3, 0, 0, 2, 0, 0⟩, 1), (⟨1, 2, 3, 0, 0, 2, 0, 0⟩, 1), (⟨2, 1, 0, 3, 0, 2, 0, 0⟩, 1),
    (⟨1, 2, 0, 3, 0, 2, 0, 0⟩, 1)]

private def groups_11 (i : Fin 81) : List (List (Fin outer_11.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_11_0
  | 1 => groups_11_1
  | 2 => groups_11_2
  | 3 => groups_11_3
  | 4 => groups_11_4
  | 5 => groups_11_5
  | 6 => groups_11_6
  | 7 => groups_11_7
  | 8 => groups_11_8
  | 9 => groups_11_9
  | 10 => groups_11_10
  | 11 => groups_11_11
  | 12 => groups_11_12
  | 13 => groups_11_13
  | 14 => groups_11_14
  | 15 => groups_11_15
  | 16 => groups_11_16
  | 17 => groups_11_17
  | 18 => groups_11_18
  | 19 => groups_11_19
  | 20 => groups_11_20
  | 21 => groups_11_21
  | 22 => groups_11_22
  | 23 => groups_11_23
  | 24 => groups_11_24
  | 25 => groups_11_25
  | 26 => groups_11_26
  | 27 => groups_11_27
  | 28 => groups_11_28
  | 29 => groups_11_29
  | 30 => groups_11_30
  | 31 => groups_11_31
  | 32 => groups_11_32
  | 33 => groups_11_33
  | 34 => groups_11_34
  | 35 => groups_11_35
  | 36 => groups_11_36
  | 37 => groups_11_37
  | 38 => groups_11_38
  | 39 => groups_11_39
  | 40 => groups_11_40
  | 41 => groups_11_41
  | 42 => groups_11_42
  | 43 => groups_11_43
  | 44 => groups_11_44
  | 45 => groups_11_45
  | 46 => groups_11_46
  | 47 => groups_11_47
  | 48 => groups_11_48
  | 49 => groups_11_49
  | 50 => groups_11_50
  | 51 => groups_11_51
  | 52 => groups_11_52
  | 53 => groups_11_53
  | 54 => groups_11_54
  | 55 => groups_11_55
  | 56 => groups_11_56
  | 57 => groups_11_57
  | 58 => groups_11_58
  | 59 => groups_11_59
  | 60 => groups_11_60
  | 61 => groups_11_61
  | 62 => groups_11_62
  | 63 => groups_11_63
  | 64 => groups_11_64
  | 65 => groups_11_65
  | 66 => groups_11_66
  | 67 => groups_11_67
  | 68 => groups_11_68
  | 69 => groups_11_69
  | 70 => groups_11_70
  | 71 => groups_11_71
  | 72 => groups_11_72
  | 73 => groups_11_73
  | 74 => groups_11_74
  | 75 => groups_11_75
  | 76 => groups_11_76
  | 77 => groups_11_77
  | 78 => groups_11_78
  | 79 => groups_11_79
  | _ => groups_11_80

def tsL8_11 (i : Fin 81) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_11_0
  | 1 => tsL8_11_1
  | 2 => tsL8_11_2
  | 3 => tsL8_11_3
  | 4 => tsL8_11_4
  | 5 => tsL8_11_5
  | 6 => tsL8_11_6
  | 7 => tsL8_11_7
  | 8 => tsL8_11_8
  | 9 => tsL8_11_9
  | 10 => tsL8_11_10
  | 11 => tsL8_11_11
  | 12 => tsL8_11_12
  | 13 => tsL8_11_13
  | 14 => tsL8_11_14
  | 15 => tsL8_11_15
  | 16 => tsL8_11_16
  | 17 => tsL8_11_17
  | 18 => tsL8_11_18
  | 19 => tsL8_11_19
  | 20 => tsL8_11_20
  | 21 => tsL8_11_21
  | 22 => tsL8_11_22
  | 23 => tsL8_11_23
  | 24 => tsL8_11_24
  | 25 => tsL8_11_25
  | 26 => tsL8_11_26
  | 27 => tsL8_11_27
  | 28 => tsL8_11_28
  | 29 => tsL8_11_29
  | 30 => tsL8_11_30
  | 31 => tsL8_11_31
  | 32 => tsL8_11_32
  | 33 => tsL8_11_33
  | 34 => tsL8_11_34
  | 35 => tsL8_11_35
  | 36 => tsL8_11_36
  | 37 => tsL8_11_37
  | 38 => tsL8_11_38
  | 39 => tsL8_11_39
  | 40 => tsL8_11_40
  | 41 => tsL8_11_41
  | 42 => tsL8_11_42
  | 43 => tsL8_11_43
  | 44 => tsL8_11_44
  | 45 => tsL8_11_45
  | 46 => tsL8_11_46
  | 47 => tsL8_11_47
  | 48 => tsL8_11_48
  | 49 => tsL8_11_49
  | 50 => tsL8_11_50
  | 51 => tsL8_11_51
  | 52 => tsL8_11_52
  | 53 => tsL8_11_53
  | 54 => tsL8_11_54
  | 55 => tsL8_11_55
  | 56 => tsL8_11_56
  | 57 => tsL8_11_57
  | 58 => tsL8_11_58
  | 59 => tsL8_11_59
  | 60 => tsL8_11_60
  | 61 => tsL8_11_61
  | 62 => tsL8_11_62
  | 63 => tsL8_11_63
  | 64 => tsL8_11_64
  | 65 => tsL8_11_65
  | 66 => tsL8_11_66
  | 67 => tsL8_11_67
  | 68 => tsL8_11_68
  | 69 => tsL8_11_69
  | 70 => tsL8_11_70
  | 71 => tsL8_11_71
  | 72 => tsL8_11_72
  | 73 => tsL8_11_73
  | 74 => tsL8_11_74
  | 75 => tsL8_11_75
  | 76 => tsL8_11_76
  | 77 => tsL8_11_77
  | 78 => tsL8_11_78
  | 79 => tsL8_11_79
  | _ => tsL8_11_80

def trLen_11 (i : Fin 81) : ℕ :=
  match i.1 with
  | 0 => 4
  | 1 => 4
  | 2 => 8
  | 3 => 8
  | 4 => 4
  | 5 => 4
  | 6 => 8
  | 7 => 8
  | 8 => 16
  | 9 => 8
  | 10 => 4
  | 11 => 8
  | 12 => 4
  | 13 => 4
  | 14 => 8
  | 15 => 8
  | 16 => 16
  | 17 => 8
  | 18 => 4
  | 19 => 8
  | 20 => 8
  | 21 => 8
  | 22 => 8
  | 23 => 16
  | 24 => 16
  | 25 => 8
  | 26 => 8
  | 27 => 4
  | 28 => 8
  | 29 => 8
  | 30 => 4
  | 31 => 16
  | 32 => 4
  | 33 => 8
  | 34 => 8
  | 35 => 2
  | 36 => 8
  | 37 => 4
  | 38 => 16
  | 39 => 16
  | 40 => 8
  | 41 => 2
  | 42 => 4
  | 43 => 4
  | 44 => 8
  | 45 => 8
  | 46 => 4
  | 47 => 8
  | 48 => 16
  | 49 => 16
  | 50 => 16
  | 51 => 8
  | 52 => 16
  | 53 => 16
  | 54 => 4
  | 55 => 8
  | 56 => 4
  | 57 => 8
  | 58 => 16
  | 59 => 16
  | 60 => 8
  | 61 => 16
  | 62 => 4
  | 63 => 8
  | 64 => 4
  | 65 => 8
  | 66 => 16
  | 67 => 16
  | 68 => 8
  | 69 => 16
  | 70 => 8
  | 71 => 4
  | 72 => 4
  | 73 => 8
  | 74 => 16
  | 75 => 8
  | 76 => 16
  | 77 => 8
  | 78 => 16
  | 79 => 16
  | _ => 16

private lemma meta_11_ok :
    (List.finRange dim_11).all (fun i ↦
      decide ((eds_11 i).length == 5) &&
      (eds_11 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_11 i == toL8 (legs_11 i)) &&
      decide (kL_11 i == graphKey8 ((eds_11 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_11 i == graphKey8 ((eds_11 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_11_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
      25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46,
      47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68
    ] : List (Fin dim_11))).all (fun j ↦
      checkOrbitGroupsFast blockOf_11 outer_11
        (legs_11 j) (groups_11 j) &&
      decide (tsL8_11 j ==
        (buildTermsRInt blockOf_11 outer_11
          (groups_11 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

private lemma orbChunk_11_1_ok :
    (([
      69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80
    ] : List (Fin dim_11))).all (fun j ↦
      checkOrbitGroupsFast blockOf_11 outer_11
        (legs_11 j) (groups_11 j) &&
      decide (tsL8_11 j ==
        (buildTermsRInt blockOf_11 outer_11
          (groups_11 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_11_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_11))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_11)
        (expected : List (ℕ × Int)),
        checkPairGo root q_11 (Nat.add (kL_11 i) (kR_11 j))
          (legsL8_11 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_11 j) = true →
        (normDen_11 : ℝ) * gramVal F H χ (eds_11 i) (legs_11 i)
          (eds_11 j) (legs_11 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_11 outer_11 outer_11_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_11_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_11 outer_11
      (legs_11 j) (groups_11 j) = true ∧
      tsL8_11 j = (buildTermsRInt blockOf_11 outer_11
        (groups_11 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    fin_cases j
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨0, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨1, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨2, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨3, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨4, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨5, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨6, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨7, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨8, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨9, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨10, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨11, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨12, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨13, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨14, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨15, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨16, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨17, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨18, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨19, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨20, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨21, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨22, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨23, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨24, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨25, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨26, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨27, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨28, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨29, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨30, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨31, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨32, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨33, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨34, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨35, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨36, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨37, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨38, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨39, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨40, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨41, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨42, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨43, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨44, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨45, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨46, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨47, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨48, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨49, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨50, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨51, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨52, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨53, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨54, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨55, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨56, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨57, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨58, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨59, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨60, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨61, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨62, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨63, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨64, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨65, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨66, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨67, by decide⟩ (by decide)
    · have hc := orbChunk_11_0_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨68, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨69, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨70, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨71, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨72, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨73, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨74, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨75, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨76, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨77, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨78, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨79, by decide⟩ (by decide)
    · have hc := orbChunk_11_1_ok
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        beq_iff_eq] at hc
      exact hc ⟨80, by decide⟩ (by decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_11_eq, hgv F (eds_11 i) (legs_11 i)
    (eds_11 j) (legs_11 j) (groups_11 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_11 outer_11
      outer_11_valid (eds_11 i) (legs_11 i)
      (eds_11 j) (legs_11 j) (groups_11 j) hcg]
  have hlen : (eds_11 i).length + (eds_11 j).length + q_11 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_11 i)
    (legs_11 i) (eds_11 j) hlen hloop_i hloop_j
    (Nat.add (kL_11 i) (kR_11 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_11 outer_11 (groups_11 j))
    (tsL8_11 j) horb.2 expected hok

/-! ### Block b12 (q6_222_minus, q=6, dim=55, normDen=16) -/

abbrev q_12 : ℕ := 6
abbrev dim_12 : ℕ := 55
abbrev normDen_12 : ℕ := 16

def blockOf_12 (t : Fin 6) : ℕ :=
  match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2

def outer_12 : List (List (Fin 6) × Int) := [
  ([0, 1, 2, 3, 4, 5], 1),
  ([2, 3, 0, 1, 4, 5], -1)
]

lemma outer_12_valid : isValidOuter blockOf_12 outer_12 = true := by
  decide +kernel

lemma normDen_12_eq : ginCard blockOf_12 * outer_12.length = normDen_12 := by
  decide +kernel

def eds_12 (i : Fin 55) : List (Fin 4 × Fin 4) :=
  match i.1 with
  | 0 => [(0, 3), (1, 2), (2, 3), (2, 3), (2, 3)]
  | 1 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 2 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 3 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 4 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 5 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 6 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 7 => [(0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]
  | 8 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 9 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 10 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 11 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 12 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 13 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 14 => [(0, 3), (1, 2), (1, 2), (2, 3), (2, 3)]
  | 15 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 16 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 17 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 18 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 19 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 20 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 21 => [(0, 3), (1, 2), (1, 2), (1, 3), (2, 3)]
  | 22 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 23 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 24 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 25 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 26 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 27 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 28 => [(0, 3), (1, 2), (1, 2), (1, 2), (2, 3)]
  | 29 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 30 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 31 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 32 => [(0, 3), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 33 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 34 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 35 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 36 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 37 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 38 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 39 => [(0, 3), (0, 3), (1, 2), (1, 2), (2, 3)]
  | 40 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 41 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 42 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 43 => [(0, 3), (0, 3), (1, 2), (1, 2), (1, 2)]
  | 44 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 45 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 46 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 47 => [(0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
  | 48 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 49 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 50 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 51 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 52 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | 53 => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]
  | _ => [(0, 2), (0, 3), (1, 2), (1, 3), (1, 3)]

def legs_12 (i : Fin 55) : Fin 6 → Fin 4 :=
  match i.1 with
  | 0 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 1
  | 1 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 2
  | 2 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 1
  | 3 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 2
  | 4 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 1
  | 5 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 0 | _ => 1
  | 6 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 0
  | 7 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 0
  | 8 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 1 | _ => 3
  | 9 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 1
  | 10 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 3
  | 11 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 1
  | 12 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 1
  | 13 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 0
  | 14 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 1 | 4 => 0 | _ => 0
  | 15 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 2 | _ => 3
  | 16 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 17 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 3
  | 18 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 2
  | 19 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 2
  | 20 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 0
  | 21 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 0
  | 22 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 1 | 4 => 3 | _ => 3
  | 23 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 3
  | 24 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 3
  | 25 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 3 | 3 => 3 | 4 => 0 | _ => 1
  | 26 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 0 | _ => 3
  | 27 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 3 | 3 => 3 | 4 => 0 | _ => 0
  | 28 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 0
  | 29 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 1 | 4 => 2 | _ => 2
  | 30 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 2
  | 31 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 2
  | 32 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 2 | 4 => 0 | _ => 1
  | 33 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 3
  | 34 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 1 | _ => 2
  | 35 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 1
  | 36 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 3
  | 37 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | 38 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 1
  | 39 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 1
  | 40 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 3 | _ => 3
  | 41 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 2 | _ => 3
  | 42 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 2 | _ => 3
  | 43 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 3 | 2 => 1 | 3 => 2 | 4 => 0 | _ => 3
  | 44 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 1 | _ => 3
  | 45 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 1
  | 46 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 1 | _ => 3
  | 47 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 0 | _ => 1
  | 48 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 2 | 4 => 2 | _ => 3
  | 49 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 1 | 3 => 3 | 4 => 2 | _ => 2
  | 50 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 0 | 2 => 2 | 3 => 3 | 4 => 1 | _ => 2
  | 51 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 2 | 4 => 2 | _ => 3
  | 52 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 1 | 2 => 0 | 3 => 3 | 4 => 2 | _ => 2
  | 53 => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 0 | 3 => 3 | 4 => 1 | _ => 2
  | _ => fun t ↦
    match t.1 with | 0 => 0 | 1 => 2 | 2 => 1 | 3 => 3 | 4 => 0 | _ => 2

def legsL8_12 (i : Fin 55) : L8 :=
  match i.1 with
  | 0 => ⟨0, 0, 0, 1, 1, 1, 0, 0⟩
  | 1 => ⟨0, 0, 0, 1, 1, 2, 0, 0⟩
  | 2 => ⟨0, 0, 0, 2, 1, 1, 0, 0⟩
  | 3 => ⟨0, 0, 1, 1, 0, 2, 0, 0⟩
  | 4 => ⟨0, 0, 1, 2, 0, 1, 0, 0⟩
  | 5 => ⟨0, 1, 0, 2, 0, 1, 0, 0⟩
  | 6 => ⟨0, 1, 1, 2, 0, 0, 0, 0⟩
  | 7 => ⟨0, 2, 1, 1, 0, 0, 0, 0⟩
  | 8 => ⟨0, 0, 0, 1, 1, 3, 0, 0⟩
  | 9 => ⟨0, 0, 0, 3, 1, 1, 0, 0⟩
  | 10 => ⟨0, 0, 1, 1, 0, 3, 0, 0⟩
  | 11 => ⟨0, 0, 1, 3, 0, 1, 0, 0⟩
  | 12 => ⟨0, 1, 0, 3, 0, 1, 0, 0⟩
  | 13 => ⟨0, 1, 1, 3, 0, 0, 0, 0⟩
  | 14 => ⟨0, 3, 1, 1, 0, 0, 0, 0⟩
  | 15 => ⟨0, 0, 0, 1, 2, 3, 0, 0⟩
  | 16 => ⟨0, 0, 0, 3, 1, 2, 0, 0⟩
  | 17 => ⟨0, 0, 1, 2, 0, 3, 0, 0⟩
  | 18 => ⟨0, 0, 1, 3, 0, 2, 0, 0⟩
  | 19 => ⟨0, 1, 0, 3, 0, 2, 0, 0⟩
  | 20 => ⟨0, 1, 2, 3, 0, 0, 0, 0⟩
  | 21 => ⟨0, 3, 1, 2, 0, 0, 0, 0⟩
  | 22 => ⟨0, 0, 0, 1, 3, 3, 0, 0⟩
  | 23 => ⟨0, 0, 0, 3, 1, 3, 0, 0⟩
  | 24 => ⟨0, 0, 1, 3, 0, 3, 0, 0⟩
  | 25 => ⟨0, 0, 3, 3, 0, 1, 0, 0⟩
  | 26 => ⟨0, 1, 0, 3, 0, 3, 0, 0⟩
  | 27 => ⟨0, 1, 3, 3, 0, 0, 0, 0⟩
  | 28 => ⟨0, 3, 1, 3, 0, 0, 0, 0⟩
  | 29 => ⟨0, 0, 1, 1, 2, 2, 0, 0⟩
  | 30 => ⟨0, 0, 1, 2, 1, 2, 0, 0⟩
  | 31 => ⟨0, 1, 1, 2, 0, 2, 0, 0⟩
  | 32 => ⟨0, 1, 2, 2, 0, 1, 0, 0⟩
  | 33 => ⟨0, 0, 1, 2, 1, 3, 0, 0⟩
  | 34 => ⟨0, 0, 1, 3, 1, 2, 0, 0⟩
  | 35 => ⟨0, 0, 2, 3, 1, 1, 0, 0⟩
  | 36 => ⟨0, 1, 0, 2, 1, 3, 0, 0⟩
  | 37 => ⟨0, 1, 0, 3, 1, 2, 0, 0⟩
  | 38 => ⟨0, 1, 2, 3, 0, 1, 0, 0⟩
  | 39 => ⟨0, 2, 0, 3, 1, 1, 0, 0⟩
  | 40 => ⟨0, 0, 1, 2, 3, 3, 0, 0⟩
  | 41 => ⟨0, 0, 1, 3, 2, 3, 0, 0⟩
  | 42 => ⟨0, 1, 0, 3, 2, 3, 0, 0⟩
  | 43 => ⟨0, 3, 1, 2, 0, 3, 0, 0⟩
  | 44 => ⟨0, 0, 1, 2, 1, 3, 0, 0⟩
  | 45 => ⟨0, 0, 2, 3, 1, 1, 0, 0⟩
  | 46 => ⟨0, 1, 0, 2, 1, 3, 0, 0⟩
  | 47 => ⟨0, 1, 2, 3, 0, 1, 0, 0⟩
  | 48 => ⟨0, 0, 1, 2, 2, 3, 0, 0⟩
  | 49 => ⟨0, 0, 1, 3, 2, 2, 0, 0⟩
  | 50 => ⟨0, 0, 2, 3, 1, 2, 0, 0⟩
  | 51 => ⟨0, 1, 0, 2, 2, 3, 0, 0⟩
  | 52 => ⟨0, 1, 0, 3, 2, 2, 0, 0⟩
  | 53 => ⟨0, 2, 0, 3, 1, 2, 0, 0⟩
  | _ => ⟨0, 2, 1, 3, 0, 2, 0, 0⟩

def kL_12 (i : Fin 55) : ℕ :=
  match i.1 with
  | 0 => 110680464476617049088
  | 1 => 73786977428709573632
  | 2 => 73786977428709573632
  | 3 => 73786977428709573632
  | 4 => 73786977428709573632
  | 5 => 73786977428709573632
  | 6 => 73786977428709573632
  | 7 => 73786977428709573632
  | 8 => 73786976363557684224
  | 9 => 73786976363557684224
  | 10 => 73786976363557684224
  | 11 => 73786976363557684224
  | 12 => 73786976363557684224
  | 13 => 73786976363557684224
  | 14 => 73786976363557684224
  | 15 => 36893489315650208768
  | 16 => 36893489315650208768
  | 17 => 36893489315650208768
  | 18 => 36893489315650208768
  | 19 => 36893489315650208768
  | 20 => 36893489315650208768
  | 21 => 36893489315650208768
  | 22 => 36893488250498319360
  | 23 => 36893488250498319360
  | 24 => 36893488250498319360
  | 25 => 36893488250498319360
  | 26 => 36893488250498319360
  | 27 => 36893488250498319360
  | 28 => 36893488250498319360
  | 29 => 36893489281290471424
  | 30 => 36893489281290471424
  | 31 => 36893489281290471424
  | 32 => 36893489281290471424
  | 33 => 36893488216138582016
  | 34 => 36893488216138582016
  | 35 => 36893488216138582016
  | 36 => 36893488216138582016
  | 37 => 36893488216138582016
  | 38 => 36893488216138582016
  | 39 => 36893488216138582016
  | 40 => 103079217152
  | 41 => 103079217152
  | 42 => 103079217152
  | 43 => 103079217152
  | 44 => 36893489281290470432
  | 45 => 36893489281290470432
  | 46 => 36893489281290470432
  | 47 => 36893489281290470432
  | 48 => 2233382994976
  | 49 => 2233382994976
  | 50 => 2233382994976
  | 51 => 2233382994976
  | 52 => 2233382994976
  | 53 => 2233382994976
  | _ => 2233382994976

def kR_12 (i : Fin 55) : ℕ :=
  match i.1 with
  | 0 => 130712293421501272193741674886788244570112
  | 1 => 88517279923304902724283223565248986349568
  | 2 => 88517279923304902724283223565248986349568
  | 3 => 88517279923304902724283223565248986349568
  | 4 => 88517279923304902724283223565248986349568
  | 5 => 88517279923304902724283223565248986349568
  | 6 => 88517279923304902724283223565248986349568
  | 7 => 88517279923304902724283223565248986349568
  | 8 => 87198685751486266178362646961450884530176
  | 9 => 87198685751486266178362646961450884530176
  | 10 => 87198685751486266178362646961450884530176
  | 11 => 87198685751486266178362646961450884530176
  | 12 => 87198685751486266178362646961450884530176
  | 13 => 87198685751486266178362646961450884530176
  | 14 => 87198685751486266178362646961450884530176
  | 15 => 45003672253289896708904195639911626309632
  | 16 => 45003672253289896708904195639911626309632
  | 17 => 45003672253289896708904195639911626309632
  | 18 => 45003672253289896708904195639911626309632
  | 19 => 45003672253289896708904195639911626309632
  | 20 => 45003672253289896708904195639911626309632
  | 21 => 45003672253289896708904195639911626309632
  | 22 => 43685078081471260162983619036113524490240
  | 23 => 43685078081471260162983619036113524490240
  | 24 => 43685078081471260162983619036113524490240
  | 25 => 43685078081471260162983619036113524490240
  | 26 => 43685078081471260162983619036113524490240
  | 27 => 43685078081471260162983619036113524490240
  | 28 => 43685078081471260162983619036113524490240
  | 29 => 44962466185420564316844177621042935627776
  | 30 => 44962466185420564316844177621042935627776
  | 31 => 44962466185420564316844177621042935627776
  | 32 => 44962466185420564316844177621042935627776
  | 33 => 43643872013601927770923601017244833808384
  | 34 => 43643872013601927770923601017244833808384
  | 35 => 43643872013601927770923601017244833808384
  | 36 => 43643872013601927770923601017244833808384
  | 37 => 43643872013601927770923601017244833808384
  | 38 => 43643872013601927770923601017244833808384
  | 39 => 43643872013601927770923601017244833808384
  | 40 => 130264343586921755544573091907473768448
  | 41 => 130264343586921755544573091907473768448
  | 42 => 130264343586921755544573091907473768448
  | 43 => 130264343586921755544573091907473768448
  | 44 => 44961178495799647679592302057953289043968
  | 45 => 44961178495799647679592302057953289043968
  | 46 => 44961178495799647679592302057953289043968
  | 47 => 44961178495799647679592302057953289043968
  | 48 => 2766164997603278210133850736414030823424
  | 49 => 2766164997603278210133850736414030823424
  | 50 => 2766164997603278210133850736414030823424
  | 51 => 2766164997603278210133850736414030823424
  | 52 => 2766164997603278210133850736414030823424
  | 53 => 2766164997603278210133850736414030823424
  | _ => 2766164997603278210133850736414030823424

private def groups_12_0 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 1, 1], [0, 0, 0, 1, 1, 1]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 1, 1], [0, 1, 0, 0, 1, 1]])
]

private def tsL8_12_0 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 0, 1, 1, 1, 0, 0⟩, 4), (⟨1, 0, 0, 0, 1, 1, 0, 0⟩, -4),
    (⟨0, 1, 0, 0, 1, 1, 0, 0⟩, -4)]

private def groups_12_1 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 2, 1], [0, 0, 0, 1, 2, 1], [0, 0, 1, 0, 1, 2], [0, 0, 0, 1, 1, 2]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 2, 1], [0, 1, 0, 0, 2, 1], [1, 0, 0, 0, 1, 2], [0, 1, 0, 0, 1, 2]])
]

private def tsL8_12_1 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 0, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 0, 1, 1, 2, 0, 0⟩, 2), (⟨1, 0, 0, 0, 2, 1, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 2, 1, 0, 0⟩, -2), (⟨1, 0, 0, 0, 1, 2, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 1, 2, 0, 0⟩, -2)]

private def groups_12_2 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 0, 1, 1], [0, 0, 0, 2, 1, 1]]),
  ([⟨1, by decide⟩],
    [[2, 0, 0, 0, 1, 1], [0, 2, 0, 0, 1, 1]])
]

private def tsL8_12_2 : List (L8 × Int) :=
  [(⟨0, 0, 2, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 0, 2, 1, 1, 0, 0⟩, 4), (⟨2, 0, 0, 0, 1, 1, 0, 0⟩, -4),
    (⟨0, 2, 0, 0, 1, 1, 0, 0⟩, -4)]

private def groups_12_3 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 2, 0], [0, 0, 1, 1, 0, 2]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 2, 0], [1, 1, 0, 0, 0, 2]])
]

private def tsL8_12_3 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 2, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 2, 0, 0⟩, 4), (⟨1, 1, 0, 0, 2, 0, 0, 0⟩, -4),
    (⟨1, 1, 0, 0, 0, 2, 0, 0⟩, -4)]

private def groups_12_4 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 1, 0], [0, 0, 1, 2, 1, 0], [0, 0, 2, 1, 0, 1], [0, 0, 1, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 1, 0], [1, 2, 0, 0, 1, 0], [2, 1, 0, 0, 0, 1], [1, 2, 0, 0, 0, 1]])
]

private def tsL8_12_4 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 1, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 1, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 0, 1, 0, 0⟩, 2), (⟨2, 1, 0, 0, 1, 0, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 1, 0, 0, 0⟩, -2), (⟨2, 1, 0, 0, 0, 1, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 0, 1, 0, 0⟩, -2)]

private def groups_12_5 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 1, 0], [0, 1, 2, 0, 1, 0], [1, 0, 0, 2, 1, 0], [0, 1, 0, 2, 1, 0],
      [1, 0, 2, 0, 0, 1], [0, 1, 2, 0, 0, 1], [1, 0, 0, 2, 0, 1], [0, 1, 0, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 1, 0], [0, 2, 1, 0, 1, 0], [2, 0, 0, 1, 1, 0], [0, 2, 0, 1, 1, 0],
      [2, 0, 1, 0, 0, 1], [0, 2, 1, 0, 0, 1], [2, 0, 0, 1, 0, 1], [0, 2, 0, 1, 0, 1]])
]

private def tsL8_12_5 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 1, 0, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 0, 0, 0⟩, 1), (⟨1, 0, 0, 2, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 0, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 0, 2, 0, 1, 0, 0⟩, 1), (⟨2, 0, 1, 0, 1, 0, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 1, 0, 0, 0⟩, -1), (⟨2, 0, 0, 1, 1, 0, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 1, 0, 0, 0⟩, -1), (⟨2, 0, 1, 0, 0, 1, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 0, 1, 0, 0⟩, -1), (⟨2, 0, 0, 1, 0, 1, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 0, 1, 0, 0⟩, -1)]

private def groups_12_6 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 1, 0, 0], [0, 1, 2, 1, 0, 0], [1, 0, 1, 2, 0, 0], [0, 1, 1, 2, 0, 0]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 0, 0, 0], [1, 2, 1, 0, 0, 0], [2, 1, 0, 1, 0, 0], [1, 2, 0, 1, 0, 0]])
]

private def tsL8_12_6 : List (L8 × Int) :=
  [(⟨1, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 1, 2, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 1, 2, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 1, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 2, 1, 0, 0, 0, 0, 0⟩, -2), (⟨2, 1, 0, 1, 0, 0, 0, 0⟩, -2),
    (⟨1, 2, 0, 1, 0, 0, 0, 0⟩, -2)]

private def groups_12_7 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 1, 1, 0, 0], [0, 2, 1, 1, 0, 0]]),
  ([⟨1, by decide⟩],
    [[1, 1, 2, 0, 0, 0], [1, 1, 0, 2, 0, 0]])
]

private def tsL8_12_7 : List (L8 × Int) :=
  [(⟨2, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨0, 2, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 1, 2, 0, 0, 0, 0, 0⟩, -4),
    (⟨1, 1, 0, 2, 0, 0, 0, 0⟩, -4)]

private def groups_12_8 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 3, 1], [0, 0, 0, 1, 3, 1], [0, 0, 1, 0, 1, 3], [0, 0, 0, 1, 1, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 3, 1], [0, 1, 0, 0, 3, 1], [1, 0, 0, 0, 1, 3], [0, 1, 0, 0, 1, 3]])
]

private def tsL8_12_8 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 0, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 0, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 0, 1, 1, 3, 0, 0⟩, 2), (⟨1, 0, 0, 0, 3, 1, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 3, 1, 0, 0⟩, -2), (⟨1, 0, 0, 0, 1, 3, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 1, 3, 0, 0⟩, -2)]

private def groups_12_9 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0, 1, 1], [0, 0, 0, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0, 1, 1], [0, 3, 0, 0, 1, 1]])
]

private def tsL8_12_9 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 1, 1, 0, 0⟩, 4), (⟨0, 0, 0, 3, 1, 1, 0, 0⟩, 4), (⟨3, 0, 0, 0, 1, 1, 0, 0⟩, -4),
    (⟨0, 3, 0, 0, 1, 1, 0, 0⟩, -4)]

private def groups_12_10 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 3, 0], [0, 0, 1, 1, 0, 3]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 3, 0], [1, 1, 0, 0, 0, 3]])
]

private def tsL8_12_10 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 3, 0, 0, 0⟩, 4), (⟨0, 0, 1, 1, 0, 3, 0, 0⟩, 4), (⟨1, 1, 0, 0, 3, 0, 0, 0⟩, -4),
    (⟨1, 1, 0, 0, 0, 3, 0, 0⟩, -4)]

private def groups_12_11 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 1, 0], [0, 0, 1, 3, 1, 0], [0, 0, 3, 1, 0, 1], [0, 0, 1, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 1, 0], [1, 3, 0, 0, 1, 0], [3, 1, 0, 0, 0, 1], [1, 3, 0, 0, 0, 1]])
]

private def tsL8_12_11 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 1, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 1, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 1, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 0, 1, 0, 0⟩, 2), (⟨3, 1, 0, 0, 1, 0, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 1, 0, 0, 0⟩, -2), (⟨3, 1, 0, 0, 0, 1, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 0, 1, 0, 0⟩, -2)]

private def groups_12_12 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 1, 0], [0, 1, 3, 0, 1, 0], [1, 0, 0, 3, 1, 0], [0, 1, 0, 3, 1, 0],
      [1, 0, 3, 0, 0, 1], [0, 1, 3, 0, 0, 1], [1, 0, 0, 3, 0, 1], [0, 1, 0, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 1, 0], [0, 3, 1, 0, 1, 0], [3, 0, 0, 1, 1, 0], [0, 3, 0, 1, 1, 0],
      [3, 0, 1, 0, 0, 1], [0, 3, 1, 0, 0, 1], [3, 0, 0, 1, 0, 1], [0, 3, 0, 1, 0, 1]])
]

private def tsL8_12_12 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 1, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 0, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 0, 3, 0, 1, 0, 0⟩, 1), (⟨3, 0, 1, 0, 1, 0, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 1, 0, 0, 0⟩, -1), (⟨3, 0, 0, 1, 1, 0, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 1, 0, 0, 0⟩, -1), (⟨3, 0, 1, 0, 0, 1, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 0, 1, 0, 0⟩, -1), (⟨3, 0, 0, 1, 0, 1, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 0, 1, 0, 0⟩, -1)]

private def groups_12_13 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 1, 0, 0], [0, 1, 3, 1, 0, 0], [1, 0, 1, 3, 0, 0], [0, 1, 1, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 1, 1, 0, 0, 0], [1, 3, 1, 0, 0, 0], [3, 1, 0, 1, 0, 0], [1, 3, 0, 1, 0, 0]])
]

private def tsL8_12_13 : List (L8 × Int) :=
  [(⟨1, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 1, 0, 0, 0, 0⟩, 2), (⟨1, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 1, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 3, 1, 0, 0, 0, 0, 0⟩, -2), (⟨3, 1, 0, 1, 0, 0, 0, 0⟩, -2),
    (⟨1, 3, 0, 1, 0, 0, 0, 0⟩, -2)]

private def groups_12_14 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 1, 1, 0, 0], [0, 3, 1, 1, 0, 0]]),
  ([⟨1, by decide⟩],
    [[1, 1, 3, 0, 0, 0], [1, 1, 0, 3, 0, 0]])
]

private def tsL8_12_14 : List (L8 × Int) :=
  [(⟨3, 0, 1, 1, 0, 0, 0, 0⟩, 4), (⟨0, 3, 1, 1, 0, 0, 0, 0⟩, 4), (⟨1, 1, 3, 0, 0, 0, 0, 0⟩, -4),
    (⟨1, 1, 0, 3, 0, 0, 0, 0⟩, -4)]

private def groups_12_15 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 3, 2], [0, 0, 0, 1, 3, 2], [0, 0, 1, 0, 2, 3], [0, 0, 0, 1, 2, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 3, 2], [0, 1, 0, 0, 3, 2], [1, 0, 0, 0, 2, 3], [0, 1, 0, 0, 2, 3]])
]

private def tsL8_12_15 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 3, 2, 0, 0⟩, 2), (⟨0, 0, 0, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 0, 2, 3, 0, 0⟩, 2),
    (⟨0, 0, 0, 1, 2, 3, 0, 0⟩, 2), (⟨1, 0, 0, 0, 3, 2, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 3, 2, 0, 0⟩, -2), (⟨1, 0, 0, 0, 2, 3, 0, 0⟩, -2),
    (⟨0, 1, 0, 0, 2, 3, 0, 0⟩, -2)]

private def groups_12_16 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0, 2, 1], [0, 0, 0, 3, 2, 1], [0, 0, 3, 0, 1, 2], [0, 0, 0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0, 2, 1], [0, 3, 0, 0, 2, 1], [3, 0, 0, 0, 1, 2], [0, 3, 0, 0, 1, 2]])
]

private def tsL8_12_16 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 2, 1, 0, 0⟩, 2), (⟨0, 0, 0, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 0, 3, 1, 2, 0, 0⟩, 2), (⟨3, 0, 0, 0, 2, 1, 0, 0⟩, -2),
    (⟨0, 3, 0, 0, 2, 1, 0, 0⟩, -2), (⟨3, 0, 0, 0, 1, 2, 0, 0⟩, -2),
    (⟨0, 3, 0, 0, 1, 2, 0, 0⟩, -2)]

private def groups_12_17 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 0], [0, 0, 1, 2, 3, 0], [0, 0, 2, 1, 0, 3], [0, 0, 1, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 0], [1, 2, 0, 0, 3, 0], [2, 1, 0, 0, 0, 3], [1, 2, 0, 0, 0, 3]])
]

private def tsL8_12_17 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 0, 0, 0⟩, 2), (⟨0, 0, 2, 1, 0, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 0, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 0, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 3, 0, 0, 0⟩, -2), (⟨2, 1, 0, 0, 0, 3, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 0, 3, 0, 0⟩, -2)]

private def groups_12_18 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 2, 0], [0, 0, 1, 3, 2, 0], [0, 0, 3, 1, 0, 2], [0, 0, 1, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 2, 0], [1, 3, 0, 0, 2, 0], [3, 1, 0, 0, 0, 2], [1, 3, 0, 0, 0, 2]])
]

private def tsL8_12_18 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 2, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 2, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 0, 2, 0, 0⟩, 2), (⟨3, 1, 0, 0, 2, 0, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 2, 0, 0, 0⟩, -2), (⟨3, 1, 0, 0, 0, 2, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 0, 2, 0, 0⟩, -2)]

private def groups_12_19 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 2, 0], [0, 1, 3, 0, 2, 0], [1, 0, 0, 3, 2, 0], [0, 1, 0, 3, 2, 0],
      [1, 0, 3, 0, 0, 2], [0, 1, 3, 0, 0, 2], [1, 0, 0, 3, 0, 2], [0, 1, 0, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 2, 0], [0, 3, 1, 0, 2, 0], [3, 0, 0, 1, 2, 0], [0, 3, 0, 1, 2, 0],
      [3, 0, 1, 0, 0, 2], [0, 3, 1, 0, 0, 2], [3, 0, 0, 1, 0, 2], [0, 3, 0, 1, 0, 2]])
]

private def tsL8_12_19 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 2, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 2, 0, 0, 0⟩, 1), (⟨1, 0, 3, 0, 0, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 2, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 0, 2, 0, 0⟩, 1), (⟨0, 1, 0, 3, 0, 2, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 0, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 2, 0, 0, 0⟩, -1), (⟨3, 0, 0, 1, 2, 0, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 2, 0, 0, 0⟩, -1), (⟨3, 0, 1, 0, 0, 2, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 0, 2, 0, 0⟩, -1), (⟨3, 0, 0, 1, 0, 2, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 0, 2, 0, 0⟩, -1)]

private def groups_12_20 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 0, 0], [0, 1, 3, 2, 0, 0], [1, 0, 2, 3, 0, 0], [0, 1, 2, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 0, 0], [2, 3, 1, 0, 0, 0], [3, 2, 0, 1, 0, 0], [2, 3, 0, 1, 0, 0]])
]

private def tsL8_12_20 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 0, 0, 0, 0⟩, 2), (⟨0, 1, 3, 2, 0, 0, 0, 0⟩, 2), (⟨1, 0, 2, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 1, 2, 3, 0, 0, 0, 0⟩, 2), (⟨3, 2, 1, 0, 0, 0, 0, 0⟩, -2),
    (⟨2, 3, 1, 0, 0, 0, 0, 0⟩, -2), (⟨3, 2, 0, 1, 0, 0, 0, 0⟩, -2),
    (⟨2, 3, 0, 1, 0, 0, 0, 0⟩, -2)]

private def groups_12_21 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1, 0, 0], [0, 3, 2, 1, 0, 0], [3, 0, 1, 2, 0, 0], [0, 3, 1, 2, 0, 0]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0, 0, 0], [1, 2, 3, 0, 0, 0], [2, 1, 0, 3, 0, 0], [1, 2, 0, 3, 0, 0]])
]

private def tsL8_12_21 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 0, 0, 0, 0⟩, 2), (⟨0, 3, 2, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 2, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 2, 0, 0, 0, 0⟩, 2), (⟨2, 1, 3, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 2, 3, 0, 0, 0, 0, 0⟩, -2), (⟨2, 1, 0, 3, 0, 0, 0, 0⟩, -2),
    (⟨1, 2, 0, 3, 0, 0, 0, 0⟩, -2)]

private def groups_12_22 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 0, 3, 3], [0, 0, 0, 1, 3, 3]]),
  ([⟨1, by decide⟩],
    [[1, 0, 0, 0, 3, 3], [0, 1, 0, 0, 3, 3]])
]

private def tsL8_12_22 : List (L8 × Int) :=
  [(⟨0, 0, 1, 0, 3, 3, 0, 0⟩, 4), (⟨0, 0, 0, 1, 3, 3, 0, 0⟩, 4), (⟨1, 0, 0, 0, 3, 3, 0, 0⟩, -4),
    (⟨0, 1, 0, 0, 3, 3, 0, 0⟩, -4)]

private def groups_12_23 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 0, 3, 1], [0, 0, 0, 3, 3, 1], [0, 0, 3, 0, 1, 3], [0, 0, 0, 3, 1, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 0, 0, 3, 1], [0, 3, 0, 0, 3, 1], [3, 0, 0, 0, 1, 3], [0, 3, 0, 0, 1, 3]])
]

private def tsL8_12_23 : List (L8 × Int) :=
  [(⟨0, 0, 3, 0, 3, 1, 0, 0⟩, 2), (⟨0, 0, 0, 3, 3, 1, 0, 0⟩, 2), (⟨0, 0, 3, 0, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 0, 3, 1, 3, 0, 0⟩, 2), (⟨3, 0, 0, 0, 3, 1, 0, 0⟩, -2),
    (⟨0, 3, 0, 0, 3, 1, 0, 0⟩, -2), (⟨3, 0, 0, 0, 1, 3, 0, 0⟩, -2),
    (⟨0, 3, 0, 0, 1, 3, 0, 0⟩, -2)]

private def groups_12_24 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 3, 0], [0, 0, 1, 3, 3, 0], [0, 0, 3, 1, 0, 3], [0, 0, 1, 3, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 3, 0], [1, 3, 0, 0, 3, 0], [3, 1, 0, 0, 0, 3], [1, 3, 0, 0, 0, 3]])
]

private def tsL8_12_24 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 3, 0, 0, 0⟩, 2), (⟨0, 0, 1, 3, 3, 0, 0, 0⟩, 2), (⟨0, 0, 3, 1, 0, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 0, 3, 0, 0⟩, 2), (⟨3, 1, 0, 0, 3, 0, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 3, 0, 0, 0⟩, -2), (⟨3, 1, 0, 0, 0, 3, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 0, 3, 0, 0⟩, -2)]

private def groups_12_25 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 3, 1, 0], [0, 0, 3, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 3, 0, 0, 1, 0], [3, 3, 0, 0, 0, 1]])
]

private def tsL8_12_25 : List (L8 × Int) :=
  [(⟨0, 0, 3, 3, 1, 0, 0, 0⟩, 4), (⟨0, 0, 3, 3, 0, 1, 0, 0⟩, 4), (⟨3, 3, 0, 0, 1, 0, 0, 0⟩, -4),
    (⟨3, 3, 0, 0, 0, 1, 0, 0⟩, -4)]

private def groups_12_26 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 3, 0], [0, 1, 3, 0, 3, 0], [1, 0, 0, 3, 3, 0], [0, 1, 0, 3, 3, 0],
      [1, 0, 3, 0, 0, 3], [0, 1, 3, 0, 0, 3], [1, 0, 0, 3, 0, 3], [0, 1, 0, 3, 0, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 3, 0], [0, 3, 1, 0, 3, 0], [3, 0, 0, 1, 3, 0], [0, 3, 0, 1, 3, 0],
      [3, 0, 1, 0, 0, 3], [0, 3, 1, 0, 0, 3], [3, 0, 0, 1, 0, 3], [0, 3, 0, 1, 0, 3]])
]

private def tsL8_12_26 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 3, 0, 0, 0⟩, 1), (⟨0, 1, 3, 0, 3, 0, 0, 0⟩, 1), (⟨1, 0, 0, 3, 3, 0, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 3, 0, 0, 0⟩, 1), (⟨1, 0, 3, 0, 0, 3, 0, 0⟩, 1), (⟨0, 1, 3, 0, 0, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 0, 3, 0, 0⟩, 1), (⟨0, 1, 0, 3, 0, 3, 0, 0⟩, 1), (⟨3, 0, 1, 0, 3, 0, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 3, 0, 0, 0⟩, -1), (⟨3, 0, 0, 1, 3, 0, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 3, 0, 0, 0⟩, -1), (⟨3, 0, 1, 0, 0, 3, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 0, 3, 0, 0⟩, -1), (⟨3, 0, 0, 1, 0, 3, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 0, 3, 0, 0⟩, -1)]

private def groups_12_27 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 3, 0, 0], [0, 1, 3, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 3, 1, 0, 0, 0], [3, 3, 0, 1, 0, 0]])
]

private def tsL8_12_27 : List (L8 × Int) :=
  [(⟨1, 0, 3, 3, 0, 0, 0, 0⟩, 4), (⟨0, 1, 3, 3, 0, 0, 0, 0⟩, 4), (⟨3, 3, 1, 0, 0, 0, 0, 0⟩, -4),
    (⟨3, 3, 0, 1, 0, 0, 0, 0⟩, -4)]

private def groups_12_28 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 3, 1, 0, 0], [0, 3, 3, 1, 0, 0], [3, 0, 1, 3, 0, 0], [0, 3, 1, 3, 0, 0]]),
  ([⟨1, by decide⟩],
    [[3, 1, 3, 0, 0, 0], [1, 3, 3, 0, 0, 0], [3, 1, 0, 3, 0, 0], [1, 3, 0, 3, 0, 0]])
]

private def tsL8_12_28 : List (L8 × Int) :=
  [(⟨3, 0, 3, 1, 0, 0, 0, 0⟩, 2), (⟨0, 3, 3, 1, 0, 0, 0, 0⟩, 2), (⟨3, 0, 1, 3, 0, 0, 0, 0⟩, 2),
    (⟨0, 3, 1, 3, 0, 0, 0, 0⟩, 2), (⟨3, 1, 3, 0, 0, 0, 0, 0⟩, -2),
    (⟨1, 3, 3, 0, 0, 0, 0, 0⟩, -2), (⟨3, 1, 0, 3, 0, 0, 0, 0⟩, -2),
    (⟨1, 3, 0, 3, 0, 0, 0, 0⟩, -2)]

private def groups_12_29 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 1, 1, 2, 2]]),
  ([⟨1, by decide⟩],
    [[1, 1, 0, 0, 2, 2]])
]

private def tsL8_12_29 : List (L8 × Int) :=
  [(⟨0, 0, 1, 1, 2, 2, 0, 0⟩, 8), (⟨1, 1, 0, 0, 2, 2, 0, 0⟩, -8)]

private def groups_12_30 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 2, 1], [0, 0, 1, 2, 2, 1], [0, 0, 2, 1, 1, 2], [0, 0, 1, 2, 1, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 2, 1], [1, 2, 0, 0, 2, 1], [2, 1, 0, 0, 1, 2], [1, 2, 0, 0, 1, 2]])
]

private def tsL8_12_30 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 1, 2, 0, 0⟩, 2), (⟨2, 1, 0, 0, 2, 1, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 2, 1, 0, 0⟩, -2), (⟨2, 1, 0, 0, 1, 2, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 1, 2, 0, 0⟩, -2)]

private def groups_12_31 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 1, 2, 0], [0, 1, 2, 1, 2, 0], [1, 0, 1, 2, 2, 0], [0, 1, 1, 2, 2, 0],
      [1, 0, 2, 1, 0, 2], [0, 1, 2, 1, 0, 2], [1, 0, 1, 2, 0, 2], [0, 1, 1, 2, 0, 2]]),
  ([⟨1, by decide⟩],
    [[2, 1, 1, 0, 2, 0], [1, 2, 1, 0, 2, 0], [2, 1, 0, 1, 2, 0], [1, 2, 0, 1, 2, 0],
      [2, 1, 1, 0, 0, 2], [1, 2, 1, 0, 0, 2], [2, 1, 0, 1, 0, 2], [1, 2, 0, 1, 0, 2]])
]

private def tsL8_12_31 : List (L8 × Int) :=
  [(⟨1, 0, 2, 1, 2, 0, 0, 0⟩, 1), (⟨0, 1, 2, 1, 2, 0, 0, 0⟩, 1), (⟨1, 0, 1, 2, 2, 0, 0, 0⟩, 1),
    (⟨0, 1, 1, 2, 2, 0, 0, 0⟩, 1), (⟨1, 0, 2, 1, 0, 2, 0, 0⟩, 1), (⟨0, 1, 2, 1, 0, 2, 0, 0⟩, 1),
    (⟨1, 0, 1, 2, 0, 2, 0, 0⟩, 1), (⟨0, 1, 1, 2, 0, 2, 0, 0⟩, 1), (⟨2, 1, 1, 0, 2, 0, 0, 0⟩, -1),
    (⟨1, 2, 1, 0, 2, 0, 0, 0⟩, -1), (⟨2, 1, 0, 1, 2, 0, 0, 0⟩, -1),
    (⟨1, 2, 0, 1, 2, 0, 0, 0⟩, -1), (⟨2, 1, 1, 0, 0, 2, 0, 0⟩, -1),
    (⟨1, 2, 1, 0, 0, 2, 0, 0⟩, -1), (⟨2, 1, 0, 1, 0, 2, 0, 0⟩, -1),
    (⟨1, 2, 0, 1, 0, 2, 0, 0⟩, -1)]

private def groups_12_32 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 2, 1, 0], [0, 1, 2, 2, 1, 0], [1, 0, 2, 2, 0, 1], [0, 1, 2, 2, 0, 1]]),
  ([⟨1, by decide⟩],
    [[2, 2, 1, 0, 1, 0], [2, 2, 0, 1, 1, 0], [2, 2, 1, 0, 0, 1], [2, 2, 0, 1, 0, 1]])
]

private def tsL8_12_32 : List (L8 × Int) :=
  [(⟨1, 0, 2, 2, 1, 0, 0, 0⟩, 2), (⟨0, 1, 2, 2, 1, 0, 0, 0⟩, 2), (⟨1, 0, 2, 2, 0, 1, 0, 0⟩, 2),
    (⟨0, 1, 2, 2, 0, 1, 0, 0⟩, 2), (⟨2, 2, 1, 0, 1, 0, 0, 0⟩, -2),
    (⟨2, 2, 0, 1, 1, 0, 0, 0⟩, -2), (⟨2, 2, 1, 0, 0, 1, 0, 0⟩, -2),
    (⟨2, 2, 0, 1, 0, 1, 0, 0⟩, -2)]

private def groups_12_33 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 1], [0, 0, 1, 2, 3, 1], [0, 0, 2, 1, 1, 3], [0, 0, 1, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3]])
]

private def tsL8_12_33 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, -2), (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, -2)]

private def groups_12_34 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 2, 1], [0, 0, 1, 3, 2, 1], [0, 0, 3, 1, 1, 2], [0, 0, 1, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 2, 1], [1, 3, 0, 0, 2, 1], [3, 1, 0, 0, 1, 2], [1, 3, 0, 0, 1, 2]])
]

private def tsL8_12_34 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 2, 1, 0, 0⟩, 2), (⟨0, 0, 1, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 1, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 1, 2, 0, 0⟩, 2), (⟨3, 1, 0, 0, 2, 1, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 2, 1, 0, 0⟩, -2), (⟨3, 1, 0, 0, 1, 2, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 1, 2, 0, 0⟩, -2)]

private def groups_12_35 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2, 1, 1], [0, 0, 2, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1]])
]

private def tsL8_12_35 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 1, 0, 0⟩, -4),
    (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, -4)]

private def groups_12_36 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1],
      [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3], [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3]])
]

private def tsL8_12_36 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, -1), (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, -1), (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, -1), (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, -1)]

private def groups_12_37 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 2, 1], [0, 1, 3, 0, 2, 1], [1, 0, 0, 3, 2, 1], [0, 1, 0, 3, 2, 1],
      [1, 0, 3, 0, 1, 2], [0, 1, 3, 0, 1, 2], [1, 0, 0, 3, 1, 2], [0, 1, 0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 2, 1], [0, 3, 1, 0, 2, 1], [3, 0, 0, 1, 2, 1], [0, 3, 0, 1, 2, 1],
      [3, 0, 1, 0, 1, 2], [0, 3, 1, 0, 1, 2], [3, 0, 0, 1, 1, 2], [0, 3, 0, 1, 1, 2]])
]

private def tsL8_12_37 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 1, 0, 0⟩, 1), (⟨1, 0, 0, 3, 2, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 2, 1, 0, 0⟩, 1), (⟨1, 0, 3, 0, 1, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 1, 2, 0, 0⟩, 1), (⟨0, 1, 0, 3, 1, 2, 0, 0⟩, 1), (⟨3, 0, 1, 0, 2, 1, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 2, 1, 0, 0⟩, -1), (⟨3, 0, 0, 1, 2, 1, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 2, 1, 0, 0⟩, -1), (⟨3, 0, 1, 0, 1, 2, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 1, 2, 0, 0⟩, -1), (⟨3, 0, 0, 1, 1, 2, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 1, 2, 0, 0⟩, -1)]

private def groups_12_38 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1]])
]

private def tsL8_12_38 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1), (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, -1),
    (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, -1), (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, -1),
    (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, -1), (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, -1),
    (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, -1), (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, -1),
    (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, -1)]

private def groups_12_39 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 0, 1, 1], [0, 2, 3, 0, 1, 1], [2, 0, 0, 3, 1, 1], [0, 2, 0, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 0, 2, 0, 1, 1], [0, 3, 2, 0, 1, 1], [3, 0, 0, 2, 1, 1], [0, 3, 0, 2, 1, 1]])
]

private def tsL8_12_39 : List (L8 × Int) :=
  [(⟨2, 0, 3, 0, 1, 1, 0, 0⟩, 2), (⟨0, 2, 3, 0, 1, 1, 0, 0⟩, 2), (⟨2, 0, 0, 3, 1, 1, 0, 0⟩, 2),
    (⟨0, 2, 0, 3, 1, 1, 0, 0⟩, 2), (⟨3, 0, 2, 0, 1, 1, 0, 0⟩, -2),
    (⟨0, 3, 2, 0, 1, 1, 0, 0⟩, -2), (⟨3, 0, 0, 2, 1, 1, 0, 0⟩, -2),
    (⟨0, 3, 0, 2, 1, 1, 0, 0⟩, -2)]

private def groups_12_40 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 3], [0, 0, 1, 2, 3, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 3], [1, 2, 0, 0, 3, 3]])
]

private def tsL8_12_40 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 3, 0, 0⟩, 4), (⟨0, 0, 1, 2, 3, 3, 0, 0⟩, 4), (⟨2, 1, 0, 0, 3, 3, 0, 0⟩, -4),
    (⟨1, 2, 0, 0, 3, 3, 0, 0⟩, -4)]

private def groups_12_41 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 3, 2], [0, 0, 1, 3, 3, 2], [0, 0, 3, 1, 2, 3], [0, 0, 1, 3, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 3, 2], [1, 3, 0, 0, 3, 2], [3, 1, 0, 0, 2, 3], [1, 3, 0, 0, 2, 3]])
]

private def tsL8_12_41 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 3, 3, 2, 0, 0⟩, 2), (⟨0, 0, 3, 1, 2, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 3, 2, 3, 0, 0⟩, 2), (⟨3, 1, 0, 0, 3, 2, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 3, 2, 0, 0⟩, -2), (⟨3, 1, 0, 0, 2, 3, 0, 0⟩, -2),
    (⟨1, 3, 0, 0, 2, 3, 0, 0⟩, -2)]

private def groups_12_42 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 3, 2], [0, 1, 3, 0, 3, 2], [1, 0, 0, 3, 3, 2], [0, 1, 0, 3, 3, 2],
      [1, 0, 3, 0, 2, 3], [0, 1, 3, 0, 2, 3], [1, 0, 0, 3, 2, 3], [0, 1, 0, 3, 2, 3]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 3, 2], [0, 3, 1, 0, 3, 2], [3, 0, 0, 1, 3, 2], [0, 3, 0, 1, 3, 2],
      [3, 0, 1, 0, 2, 3], [0, 3, 1, 0, 2, 3], [3, 0, 0, 1, 2, 3], [0, 3, 0, 1, 2, 3]])
]

private def tsL8_12_42 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 3, 2, 0, 0⟩, 1), (⟨0, 1, 3, 0, 3, 2, 0, 0⟩, 1), (⟨1, 0, 0, 3, 3, 2, 0, 0⟩, 1),
    (⟨0, 1, 0, 3, 3, 2, 0, 0⟩, 1), (⟨1, 0, 3, 0, 2, 3, 0, 0⟩, 1), (⟨0, 1, 3, 0, 2, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 3, 2, 3, 0, 0⟩, 1), (⟨0, 1, 0, 3, 2, 3, 0, 0⟩, 1), (⟨3, 0, 1, 0, 3, 2, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 3, 2, 0, 0⟩, -1), (⟨3, 0, 0, 1, 3, 2, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 3, 2, 0, 0⟩, -1), (⟨3, 0, 1, 0, 2, 3, 0, 0⟩, -1),
    (⟨0, 3, 1, 0, 2, 3, 0, 0⟩, -1), (⟨3, 0, 0, 1, 2, 3, 0, 0⟩, -1),
    (⟨0, 3, 0, 1, 2, 3, 0, 0⟩, -1)]

private def groups_12_43 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[3, 0, 2, 1, 3, 0], [0, 3, 2, 1, 3, 0], [3, 0, 1, 2, 3, 0], [0, 3, 1, 2, 3, 0],
      [3, 0, 2, 1, 0, 3], [0, 3, 2, 1, 0, 3], [3, 0, 1, 2, 0, 3], [0, 3, 1, 2, 0, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 3, 0, 3, 0], [1, 2, 3, 0, 3, 0], [2, 1, 0, 3, 3, 0], [1, 2, 0, 3, 3, 0],
      [2, 1, 3, 0, 0, 3], [1, 2, 3, 0, 0, 3], [2, 1, 0, 3, 0, 3], [1, 2, 0, 3, 0, 3]])
]

private def tsL8_12_43 : List (L8 × Int) :=
  [(⟨3, 0, 2, 1, 3, 0, 0, 0⟩, 1), (⟨0, 3, 2, 1, 3, 0, 0, 0⟩, 1), (⟨3, 0, 1, 2, 3, 0, 0, 0⟩, 1),
    (⟨0, 3, 1, 2, 3, 0, 0, 0⟩, 1), (⟨3, 0, 2, 1, 0, 3, 0, 0⟩, 1), (⟨0, 3, 2, 1, 0, 3, 0, 0⟩, 1),
    (⟨3, 0, 1, 2, 0, 3, 0, 0⟩, 1), (⟨0, 3, 1, 2, 0, 3, 0, 0⟩, 1), (⟨2, 1, 3, 0, 3, 0, 0, 0⟩, -1),
    (⟨1, 2, 3, 0, 3, 0, 0, 0⟩, -1), (⟨2, 1, 0, 3, 3, 0, 0, 0⟩, -1),
    (⟨1, 2, 0, 3, 3, 0, 0, 0⟩, -1), (⟨2, 1, 3, 0, 0, 3, 0, 0⟩, -1),
    (⟨1, 2, 3, 0, 0, 3, 0, 0⟩, -1), (⟨2, 1, 0, 3, 0, 3, 0, 0⟩, -1),
    (⟨1, 2, 0, 3, 0, 3, 0, 0⟩, -1)]

private def groups_12_44 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 1], [0, 0, 1, 2, 3, 1], [0, 0, 2, 1, 1, 3], [0, 0, 1, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 1], [1, 2, 0, 0, 3, 1], [2, 1, 0, 0, 1, 3], [1, 2, 0, 0, 1, 3]])
]

private def tsL8_12_44 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 1, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 1, 0, 0⟩, 2), (⟨0, 0, 2, 1, 1, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 1, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 1, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 3, 1, 0, 0⟩, -2), (⟨2, 1, 0, 0, 1, 3, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 1, 3, 0, 0⟩, -2)]

private def groups_12_45 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2, 1, 1], [0, 0, 2, 3, 1, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0, 1, 1], [2, 3, 0, 0, 1, 1]])
]

private def tsL8_12_45 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 1, 1, 0, 0⟩, 4), (⟨0, 0, 2, 3, 1, 1, 0, 0⟩, 4), (⟨3, 2, 0, 0, 1, 1, 0, 0⟩, -4),
    (⟨2, 3, 0, 0, 1, 1, 0, 0⟩, -4)]

private def groups_12_46 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 1], [0, 1, 2, 0, 3, 1], [1, 0, 0, 2, 3, 1], [0, 1, 0, 2, 3, 1],
      [1, 0, 2, 0, 1, 3], [0, 1, 2, 0, 1, 3], [1, 0, 0, 2, 1, 3], [0, 1, 0, 2, 1, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 1], [0, 2, 1, 0, 3, 1], [2, 0, 0, 1, 3, 1], [0, 2, 0, 1, 3, 1],
      [2, 0, 1, 0, 1, 3], [0, 2, 1, 0, 1, 3], [2, 0, 0, 1, 1, 3], [0, 2, 0, 1, 1, 3]])
]

private def tsL8_12_46 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 1, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 1, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 1, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 1, 0, 0⟩, 1), (⟨1, 0, 2, 0, 1, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 1, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 1, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 1, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 1, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 3, 1, 0, 0⟩, -1), (⟨2, 0, 0, 1, 3, 1, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 3, 1, 0, 0⟩, -1), (⟨2, 0, 1, 0, 1, 3, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 1, 3, 0, 0⟩, -1), (⟨2, 0, 0, 1, 1, 3, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 1, 3, 0, 0⟩, -1)]

private def groups_12_47 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 2, 1, 0], [0, 1, 3, 2, 1, 0], [1, 0, 2, 3, 1, 0], [0, 1, 2, 3, 1, 0],
      [1, 0, 3, 2, 0, 1], [0, 1, 3, 2, 0, 1], [1, 0, 2, 3, 0, 1], [0, 1, 2, 3, 0, 1]]),
  ([⟨1, by decide⟩],
    [[3, 2, 1, 0, 1, 0], [2, 3, 1, 0, 1, 0], [3, 2, 0, 1, 1, 0], [2, 3, 0, 1, 1, 0],
      [3, 2, 1, 0, 0, 1], [2, 3, 1, 0, 0, 1], [3, 2, 0, 1, 0, 1], [2, 3, 0, 1, 0, 1]])
]

private def tsL8_12_47 : List (L8 × Int) :=
  [(⟨1, 0, 3, 2, 1, 0, 0, 0⟩, 1), (⟨0, 1, 3, 2, 1, 0, 0, 0⟩, 1), (⟨1, 0, 2, 3, 1, 0, 0, 0⟩, 1),
    (⟨0, 1, 2, 3, 1, 0, 0, 0⟩, 1), (⟨1, 0, 3, 2, 0, 1, 0, 0⟩, 1), (⟨0, 1, 3, 2, 0, 1, 0, 0⟩, 1),
    (⟨1, 0, 2, 3, 0, 1, 0, 0⟩, 1), (⟨0, 1, 2, 3, 0, 1, 0, 0⟩, 1), (⟨3, 2, 1, 0, 1, 0, 0, 0⟩, -1),
    (⟨2, 3, 1, 0, 1, 0, 0, 0⟩, -1), (⟨3, 2, 0, 1, 1, 0, 0, 0⟩, -1),
    (⟨2, 3, 0, 1, 1, 0, 0, 0⟩, -1), (⟨3, 2, 1, 0, 0, 1, 0, 0⟩, -1),
    (⟨2, 3, 1, 0, 0, 1, 0, 0⟩, -1), (⟨3, 2, 0, 1, 0, 1, 0, 0⟩, -1),
    (⟨2, 3, 0, 1, 0, 1, 0, 0⟩, -1)]

private def groups_12_48 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 2, 1, 3, 2], [0, 0, 1, 2, 3, 2], [0, 0, 2, 1, 2, 3], [0, 0, 1, 2, 2, 3]]),
  ([⟨1, by decide⟩],
    [[2, 1, 0, 0, 3, 2], [1, 2, 0, 0, 3, 2], [2, 1, 0, 0, 2, 3], [1, 2, 0, 0, 2, 3]])
]

private def tsL8_12_48 : List (L8 × Int) :=
  [(⟨0, 0, 2, 1, 3, 2, 0, 0⟩, 2), (⟨0, 0, 1, 2, 3, 2, 0, 0⟩, 2), (⟨0, 0, 2, 1, 2, 3, 0, 0⟩, 2),
    (⟨0, 0, 1, 2, 2, 3, 0, 0⟩, 2), (⟨2, 1, 0, 0, 3, 2, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 3, 2, 0, 0⟩, -2), (⟨2, 1, 0, 0, 2, 3, 0, 0⟩, -2),
    (⟨1, 2, 0, 0, 2, 3, 0, 0⟩, -2)]

private def groups_12_49 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 1, 2, 2], [0, 0, 1, 3, 2, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 0, 0, 2, 2], [1, 3, 0, 0, 2, 2]])
]

private def tsL8_12_49 : List (L8 × Int) :=
  [(⟨0, 0, 3, 1, 2, 2, 0, 0⟩, 4), (⟨0, 0, 1, 3, 2, 2, 0, 0⟩, 4), (⟨3, 1, 0, 0, 2, 2, 0, 0⟩, -4),
    (⟨1, 3, 0, 0, 2, 2, 0, 0⟩, -4)]

private def groups_12_50 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[0, 0, 3, 2, 2, 1], [0, 0, 2, 3, 2, 1], [0, 0, 3, 2, 1, 2], [0, 0, 2, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 2, 0, 0, 2, 1], [2, 3, 0, 0, 2, 1], [3, 2, 0, 0, 1, 2], [2, 3, 0, 0, 1, 2]])
]

private def tsL8_12_50 : List (L8 × Int) :=
  [(⟨0, 0, 3, 2, 2, 1, 0, 0⟩, 2), (⟨0, 0, 2, 3, 2, 1, 0, 0⟩, 2), (⟨0, 0, 3, 2, 1, 2, 0, 0⟩, 2),
    (⟨0, 0, 2, 3, 1, 2, 0, 0⟩, 2), (⟨3, 2, 0, 0, 2, 1, 0, 0⟩, -2),
    (⟨2, 3, 0, 0, 2, 1, 0, 0⟩, -2), (⟨3, 2, 0, 0, 1, 2, 0, 0⟩, -2),
    (⟨2, 3, 0, 0, 1, 2, 0, 0⟩, -2)]

private def groups_12_51 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 2, 0, 3, 2], [0, 1, 2, 0, 3, 2], [1, 0, 0, 2, 3, 2], [0, 1, 0, 2, 3, 2],
      [1, 0, 2, 0, 2, 3], [0, 1, 2, 0, 2, 3], [1, 0, 0, 2, 2, 3], [0, 1, 0, 2, 2, 3]]),
  ([⟨1, by decide⟩],
    [[2, 0, 1, 0, 3, 2], [0, 2, 1, 0, 3, 2], [2, 0, 0, 1, 3, 2], [0, 2, 0, 1, 3, 2],
      [2, 0, 1, 0, 2, 3], [0, 2, 1, 0, 2, 3], [2, 0, 0, 1, 2, 3], [0, 2, 0, 1, 2, 3]])
]

private def tsL8_12_51 : List (L8 × Int) :=
  [(⟨1, 0, 2, 0, 3, 2, 0, 0⟩, 1), (⟨0, 1, 2, 0, 3, 2, 0, 0⟩, 1), (⟨1, 0, 0, 2, 3, 2, 0, 0⟩, 1),
    (⟨0, 1, 0, 2, 3, 2, 0, 0⟩, 1), (⟨1, 0, 2, 0, 2, 3, 0, 0⟩, 1), (⟨0, 1, 2, 0, 2, 3, 0, 0⟩, 1),
    (⟨1, 0, 0, 2, 2, 3, 0, 0⟩, 1), (⟨0, 1, 0, 2, 2, 3, 0, 0⟩, 1), (⟨2, 0, 1, 0, 3, 2, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 3, 2, 0, 0⟩, -1), (⟨2, 0, 0, 1, 3, 2, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 3, 2, 0, 0⟩, -1), (⟨2, 0, 1, 0, 2, 3, 0, 0⟩, -1),
    (⟨0, 2, 1, 0, 2, 3, 0, 0⟩, -1), (⟨2, 0, 0, 1, 2, 3, 0, 0⟩, -1),
    (⟨0, 2, 0, 1, 2, 3, 0, 0⟩, -1)]

private def groups_12_52 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[1, 0, 3, 0, 2, 2], [0, 1, 3, 0, 2, 2], [1, 0, 0, 3, 2, 2], [0, 1, 0, 3, 2, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 1, 0, 2, 2], [0, 3, 1, 0, 2, 2], [3, 0, 0, 1, 2, 2], [0, 3, 0, 1, 2, 2]])
]

private def tsL8_12_52 : List (L8 × Int) :=
  [(⟨1, 0, 3, 0, 2, 2, 0, 0⟩, 2), (⟨0, 1, 3, 0, 2, 2, 0, 0⟩, 2), (⟨1, 0, 0, 3, 2, 2, 0, 0⟩, 2),
    (⟨0, 1, 0, 3, 2, 2, 0, 0⟩, 2), (⟨3, 0, 1, 0, 2, 2, 0, 0⟩, -2),
    (⟨0, 3, 1, 0, 2, 2, 0, 0⟩, -2), (⟨3, 0, 0, 1, 2, 2, 0, 0⟩, -2),
    (⟨0, 3, 0, 1, 2, 2, 0, 0⟩, -2)]

private def groups_12_53 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 0, 2, 1], [0, 2, 3, 0, 2, 1], [2, 0, 0, 3, 2, 1], [0, 2, 0, 3, 2, 1],
      [2, 0, 3, 0, 1, 2], [0, 2, 3, 0, 1, 2], [2, 0, 0, 3, 1, 2], [0, 2, 0, 3, 1, 2]]),
  ([⟨1, by decide⟩],
    [[3, 0, 2, 0, 2, 1], [0, 3, 2, 0, 2, 1], [3, 0, 0, 2, 2, 1], [0, 3, 0, 2, 2, 1],
      [3, 0, 2, 0, 1, 2], [0, 3, 2, 0, 1, 2], [3, 0, 0, 2, 1, 2], [0, 3, 0, 2, 1, 2]])
]

private def tsL8_12_53 : List (L8 × Int) :=
  [(⟨2, 0, 3, 0, 2, 1, 0, 0⟩, 1), (⟨0, 2, 3, 0, 2, 1, 0, 0⟩, 1), (⟨2, 0, 0, 3, 2, 1, 0, 0⟩, 1),
    (⟨0, 2, 0, 3, 2, 1, 0, 0⟩, 1), (⟨2, 0, 3, 0, 1, 2, 0, 0⟩, 1), (⟨0, 2, 3, 0, 1, 2, 0, 0⟩, 1),
    (⟨2, 0, 0, 3, 1, 2, 0, 0⟩, 1), (⟨0, 2, 0, 3, 1, 2, 0, 0⟩, 1), (⟨3, 0, 2, 0, 2, 1, 0, 0⟩, -1),
    (⟨0, 3, 2, 0, 2, 1, 0, 0⟩, -1), (⟨3, 0, 0, 2, 2, 1, 0, 0⟩, -1),
    (⟨0, 3, 0, 2, 2, 1, 0, 0⟩, -1), (⟨3, 0, 2, 0, 1, 2, 0, 0⟩, -1),
    (⟨0, 3, 2, 0, 1, 2, 0, 0⟩, -1), (⟨3, 0, 0, 2, 1, 2, 0, 0⟩, -1),
    (⟨0, 3, 0, 2, 1, 2, 0, 0⟩, -1)]

private def groups_12_54 : List (List (Fin outer_12.length) × List (List (Fin 4))) := [
  ([⟨0, by decide⟩],
    [[2, 0, 3, 1, 2, 0], [0, 2, 3, 1, 2, 0], [2, 0, 1, 3, 2, 0], [0, 2, 1, 3, 2, 0],
      [2, 0, 3, 1, 0, 2], [0, 2, 3, 1, 0, 2], [2, 0, 1, 3, 0, 2], [0, 2, 1, 3, 0, 2]]),
  ([⟨1, by decide⟩],
    [[3, 1, 2, 0, 2, 0], [1, 3, 2, 0, 2, 0], [3, 1, 0, 2, 2, 0], [1, 3, 0, 2, 2, 0],
      [3, 1, 2, 0, 0, 2], [1, 3, 2, 0, 0, 2], [3, 1, 0, 2, 0, 2], [1, 3, 0, 2, 0, 2]])
]

private def tsL8_12_54 : List (L8 × Int) :=
  [(⟨2, 0, 3, 1, 2, 0, 0, 0⟩, 1), (⟨0, 2, 3, 1, 2, 0, 0, 0⟩, 1), (⟨2, 0, 1, 3, 2, 0, 0, 0⟩, 1),
    (⟨0, 2, 1, 3, 2, 0, 0, 0⟩, 1), (⟨2, 0, 3, 1, 0, 2, 0, 0⟩, 1), (⟨0, 2, 3, 1, 0, 2, 0, 0⟩, 1),
    (⟨2, 0, 1, 3, 0, 2, 0, 0⟩, 1), (⟨0, 2, 1, 3, 0, 2, 0, 0⟩, 1), (⟨3, 1, 2, 0, 2, 0, 0, 0⟩, -1),
    (⟨1, 3, 2, 0, 2, 0, 0, 0⟩, -1), (⟨3, 1, 0, 2, 2, 0, 0, 0⟩, -1),
    (⟨1, 3, 0, 2, 2, 0, 0, 0⟩, -1), (⟨3, 1, 2, 0, 0, 2, 0, 0⟩, -1),
    (⟨1, 3, 2, 0, 0, 2, 0, 0⟩, -1), (⟨3, 1, 0, 2, 0, 2, 0, 0⟩, -1),
    (⟨1, 3, 0, 2, 0, 2, 0, 0⟩, -1)]

private def groups_12 (i : Fin 55) : List (List (Fin outer_12.length) × List (List (Fin 4))) :=
  match i.1 with
  | 0 => groups_12_0
  | 1 => groups_12_1
  | 2 => groups_12_2
  | 3 => groups_12_3
  | 4 => groups_12_4
  | 5 => groups_12_5
  | 6 => groups_12_6
  | 7 => groups_12_7
  | 8 => groups_12_8
  | 9 => groups_12_9
  | 10 => groups_12_10
  | 11 => groups_12_11
  | 12 => groups_12_12
  | 13 => groups_12_13
  | 14 => groups_12_14
  | 15 => groups_12_15
  | 16 => groups_12_16
  | 17 => groups_12_17
  | 18 => groups_12_18
  | 19 => groups_12_19
  | 20 => groups_12_20
  | 21 => groups_12_21
  | 22 => groups_12_22
  | 23 => groups_12_23
  | 24 => groups_12_24
  | 25 => groups_12_25
  | 26 => groups_12_26
  | 27 => groups_12_27
  | 28 => groups_12_28
  | 29 => groups_12_29
  | 30 => groups_12_30
  | 31 => groups_12_31
  | 32 => groups_12_32
  | 33 => groups_12_33
  | 34 => groups_12_34
  | 35 => groups_12_35
  | 36 => groups_12_36
  | 37 => groups_12_37
  | 38 => groups_12_38
  | 39 => groups_12_39
  | 40 => groups_12_40
  | 41 => groups_12_41
  | 42 => groups_12_42
  | 43 => groups_12_43
  | 44 => groups_12_44
  | 45 => groups_12_45
  | 46 => groups_12_46
  | 47 => groups_12_47
  | 48 => groups_12_48
  | 49 => groups_12_49
  | 50 => groups_12_50
  | 51 => groups_12_51
  | 52 => groups_12_52
  | 53 => groups_12_53
  | _ => groups_12_54

def tsL8_12 (i : Fin 55) : List (L8 × Int) :=
  match i.1 with
  | 0 => tsL8_12_0
  | 1 => tsL8_12_1
  | 2 => tsL8_12_2
  | 3 => tsL8_12_3
  | 4 => tsL8_12_4
  | 5 => tsL8_12_5
  | 6 => tsL8_12_6
  | 7 => tsL8_12_7
  | 8 => tsL8_12_8
  | 9 => tsL8_12_9
  | 10 => tsL8_12_10
  | 11 => tsL8_12_11
  | 12 => tsL8_12_12
  | 13 => tsL8_12_13
  | 14 => tsL8_12_14
  | 15 => tsL8_12_15
  | 16 => tsL8_12_16
  | 17 => tsL8_12_17
  | 18 => tsL8_12_18
  | 19 => tsL8_12_19
  | 20 => tsL8_12_20
  | 21 => tsL8_12_21
  | 22 => tsL8_12_22
  | 23 => tsL8_12_23
  | 24 => tsL8_12_24
  | 25 => tsL8_12_25
  | 26 => tsL8_12_26
  | 27 => tsL8_12_27
  | 28 => tsL8_12_28
  | 29 => tsL8_12_29
  | 30 => tsL8_12_30
  | 31 => tsL8_12_31
  | 32 => tsL8_12_32
  | 33 => tsL8_12_33
  | 34 => tsL8_12_34
  | 35 => tsL8_12_35
  | 36 => tsL8_12_36
  | 37 => tsL8_12_37
  | 38 => tsL8_12_38
  | 39 => tsL8_12_39
  | 40 => tsL8_12_40
  | 41 => tsL8_12_41
  | 42 => tsL8_12_42
  | 43 => tsL8_12_43
  | 44 => tsL8_12_44
  | 45 => tsL8_12_45
  | 46 => tsL8_12_46
  | 47 => tsL8_12_47
  | 48 => tsL8_12_48
  | 49 => tsL8_12_49
  | 50 => tsL8_12_50
  | 51 => tsL8_12_51
  | 52 => tsL8_12_52
  | 53 => tsL8_12_53
  | _ => tsL8_12_54

def trLen_12 (i : Fin 55) : ℕ :=
  match i.1 with
  | 0 => 4
  | 1 => 8
  | 2 => 4
  | 3 => 4
  | 4 => 8
  | 5 => 16
  | 6 => 8
  | 7 => 4
  | 8 => 8
  | 9 => 4
  | 10 => 4
  | 11 => 8
  | 12 => 16
  | 13 => 8
  | 14 => 4
  | 15 => 8
  | 16 => 8
  | 17 => 8
  | 18 => 8
  | 19 => 16
  | 20 => 8
  | 21 => 8
  | 22 => 4
  | 23 => 8
  | 24 => 8
  | 25 => 4
  | 26 => 16
  | 27 => 4
  | 28 => 8
  | 29 => 2
  | 30 => 8
  | 31 => 16
  | 32 => 8
  | 33 => 8
  | 34 => 8
  | 35 => 4
  | 36 => 16
  | 37 => 16
  | 38 => 16
  | 39 => 8
  | 40 => 4
  | 41 => 8
  | 42 => 16
  | 43 => 16
  | 44 => 8
  | 45 => 4
  | 46 => 16
  | 47 => 16
  | 48 => 8
  | 49 => 4
  | 50 => 8
  | 51 => 16
  | 52 => 8
  | 53 => 16
  | _ => 16

private lemma meta_12_ok :
    (List.finRange dim_12).all (fun i ↦
      decide ((eds_12 i).length == 5) &&
      (eds_12 i).all (fun e ↦ e.1 != e.2) &&
      decide (legsL8_12 i == toL8 (legs_12 i)) &&
      decide (kL_12 i == graphKey8 ((eds_12 i).map fun e ↦
        (castL8 e.1, castL8 e.2))) &&
      decide (kR_12 i == graphKey8 ((eds_12 i).map fun e ↦
        (castR8 e.1, castR8 e.2)))) = true := by
  decide +kernel

private lemma orbChunk_12_0_ok :
    (([
      0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
      25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46,
      47, 48, 49, 50, 51, 52, 53, 54
    ] : List (Fin dim_12))).all (fun j ↦
      checkOrbitGroupsFast blockOf_12 outer_12
        (legs_12 j) (groups_12 j) &&
      decide (tsL8_12 j ==
        (buildTermsRInt blockOf_12 outer_12
          (groups_12 j)).map fun vw ↦ (toL8 vw.1, vw.2))) = true := by
  decide +kernel

lemma block_12_setup (root : RawNode)
    (hroot : ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
      (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q_12))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      ∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin dim_12)
        (expected : List (ℕ × Int)),
        checkPairGo root q_12 (Nat.add (kL_12 i) (kR_12 j))
          (legsL8_12 i) (expected.map fun ic ↦ (ic.1, -ic.2))
          (tsL8_12 j) = true →
        (normDen_12 : ℝ) * gramVal F H χ (eds_12 i) (legs_12 i)
          (eds_12 j) (legs_12 j)
          = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected := by
  obtain ⟨H, hfin, χ, hχ, hgv⟩ :=
    outerYoung_exists blockOf_12 outer_12 outer_12_valid
  refine ⟨H, hfin, χ, hχ, fun F i j expected hok ↦ ?_⟩
  have hm := meta_12_ok
  simp only [List.all_eq_true, List.mem_finRange, true_implies, Bool.and_eq_true,
    decide_eq_true_eq, beq_iff_eq, bne_iff_ne] at hm
  obtain ⟨⟨⟨⟨hlen_i, hloop_i⟩, hleg_i⟩, hkL_i⟩, _⟩ := hm i
  obtain ⟨⟨⟨⟨hlen_j, hloop_j⟩, _⟩, _⟩, hkR_j⟩ := hm j
  have horb : checkOrbitGroupsFast blockOf_12 outer_12
      (legs_12 j) (groups_12 j) = true ∧
      tsL8_12 j = (buildTermsRInt blockOf_12 outer_12
        (groups_12 j)).map fun vw ↦ (toL8 vw.1, vw.2) := by
    have hc := orbChunk_12_0_ok
    simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq] at hc
    exact hc j (by fin_cases j <;> decide)
  have hcg := checkOrbitGroups_of_fast _ _ _ _ horb.1
  rw [← normDen_12_eq, hgv F (eds_12 i) (legs_12 i)
    (eds_12 j) (legs_12 j) (groups_12 j) hcg,
    normDen_mul_buildTermsR_eq_buildTermsRInt F blockOf_12 outer_12
      outer_12_valid (eds_12 i) (legs_12 i)
      (eds_12 j) (legs_12 j) (groups_12 j) hcg]
  have hlen : (eds_12 i).length + (eds_12 j).length + q_12 < 32 := by
    rw [hlen_i, hlen_j]; decide
  rw [hleg_i] at hok
  exact checkPairGo_sound F root (hroot F) (by decide) (eds_12 i)
    (legs_12 i) (eds_12 j) hlen hloop_i hloop_j
    (Nat.add (kL_12 i) (kR_12 j))
    (by rw [hkL_i, hkR_j])
    (buildTermsRInt blockOf_12 outer_12 (groups_12 j))
    (tsL8_12 j) horb.2 expected hok

end Grothe.Chaos.Fourth.WickJ4cData
