import Grothe.Chaos.Fourth.WickJ4cData.Raw0
import Grothe.Chaos.Fourth.WickJ4cData.Raw1
import Grothe.Chaos.Fourth.WickJ4cData.Raw2
import Grothe.Chaos.Fourth.WickJ4cData.Raw3

namespace Grothe.Chaos.Fourth.WickJ4cData

private def rawLeft : RawNode :=
  .node 1405035529960377624281557397397223507968 147 rawTree0 rawTree1

private def rawRight : RawNode :=
  .node 87156150455701615010762206751636076921856 211 rawTree2 rawTree3

def rawRoot : RawNode :=
  .node 43686407309467045081217706087942596854816 74 rawLeft rawRight

private lemma rawPivots_ok :
    checkRawEntry 1405035529960377624281557397397223507968 147 ⟨0, 3, 4, 1, 6, 5, 7, 2⟩ = true ∧
    checkRawEntry 43686407309467045081217706087942596854816 74 ⟨7, 0, 6, 3, 4, 2, 1, 5⟩ = true ∧
    checkRawEntry 87156150455701615010762206751636076921856 211 ⟨7, 1, 0, 5, 6, 2, 3, 4⟩ = true
    := by
  decide +kernel

lemma rawRoot_sound {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es : List (Fin 8 × Fin 8)) (hlen : es.length < 32)
    (hloop : ∀ e ∈ es, e.1 ≠ e.2) (idx : ℕ) (hidx : idx < 232)
    (hlook : lookupRaw rawRoot (graphKey8 es) = idx) :
    gval8 F es = gval8 F (canonGraph232 idx) := by
  have hL := lookupRaw_node_sound F 1405035529960377624281557397397223507968 147
    ⟨0, 3, 4, 1, 6, 5, 7, 2⟩ rawTree0 rawTree1
    rawPivots_ok.1 (rawTree0_sound F) (rawTree1_sound F)
  have hR := lookupRaw_node_sound F 87156150455701615010762206751636076921856 211
    ⟨7, 1, 0, 5, 6, 2, 3, 4⟩ rawTree2 rawTree3
    rawPivots_ok.2.2 (rawTree2_sound F) (rawTree3_sound F)
  exact lookupRaw_node_sound F 43686407309467045081217706087942596854816 74
    ⟨7, 0, 6, 3, 4, 2, 1, 5⟩ rawLeft rawRight
    rawPivots_ok.2.1 hL hR es hlen hloop idx hidx hlook

def checkGramRow (q dim : ℕ) (kL kR : Fin dim → ℕ) (legsL8 : Fin dim → L8)
    (tsL8 : Fin dim → List (L8 × Int)) (trLen : Fin dim → ℕ)
    (rowFn : ℕ → List (ℕ × Int)) (i : Fin dim) : Bool :=
  (List.finRange dim).all fun j ↦
    if i.1 ≤ j.1 then
      let sp := rowFn j.1
      sp.all (fun ic ↦ Nat.ble ic.1 255) &&
      match Nat.ble (Nat.add (trLen i) 1) (trLen j) with
      | true =>
        checkPairGo rawRoot q (Nat.add (kL j) (kR i)) (legsL8 j)
          (sp.map fun ic ↦ (ic.1, -ic.2)) (tsL8 i)
      | false =>
        checkPairGo rawRoot q (Nat.add (kL i) (kR j)) (legsL8 i)
          (sp.map fun ic ↦ (ic.1, -ic.2)) (tsL8 j)
    else true

lemma checkGramRow_sound {d q dim : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (hχ : ∀ g : H, χ g * χ g = 1)
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (normDen : ℕ) (kL kR : Fin dim → ℕ) (legsL8 : Fin dim → L8)
    (tsL8 : Fin dim → List (L8 × Int)) (trLen : Fin dim → ℕ)
    (hpair : ∀ (i j : Fin dim) (expected : List (ℕ × Int)),
      checkPairGo rawRoot q (Nat.add (kL i) (kR j)) (legsL8 i)
        (expected.map fun ic ↦ (ic.1, -ic.2)) (tsL8 j) = true →
      (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) expected)
    (rowFn : ℕ → List (ℕ × Int)) (i : Fin dim)
    (hok : checkGramRow q dim kL kR legsL8 tsL8 trLen rowFn i = true) :
    ∀ j : Fin dim, i.1 ≤ j.1 →
      (∀ ic ∈ rowFn j.1, ic.1 < 256) ∧
      (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (rowFn j.1) := by
  unfold checkGramRow at hok
  simp only [List.all_eq_true, List.mem_finRange, true_implies] at hok
  intro j hij
  have hj := hok j
  simp only [hij, ↓reduceIte, Bool.and_eq_true, List.all_eq_true] at hj
  refine ⟨fun ic hic ↦ ?_, ?_⟩
  · have := Nat.le_of_ble_eq_true (hj.1 ic hic); omega
  · cases hsw : Nat.ble (Nat.add (trLen i) 1) (trLen j) with
    | true =>
      have hchk := hj.2
      simp only [hsw] at hchk
      rw [gramVal_symm F H χ hχ]
      exact hpair j i (rowFn j.1) hchk
    | false =>
      have hchk := hj.2
      simp only [hsw] at hchk
      exact hpair i j (rowFn j.1) hchk

end Grothe.Chaos.Fourth.WickJ4cData
