import QuantumXY.Tickets
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Data.Fin.Embedding

/-! A fixed number of additional fair bits decides between the two states. -/
noncomputable section
namespace QuantumXY.Dyadic
open MeasureTheory

def initial {k l : ℕ} (h : l ≤ 2^k) : Finset (Word k) := Finset.univ.map (Fin.castLEEmb h)

lemma initial_mem {k l : ℕ} (h : l ≤ 2^k) (w : Word k) : w ∈ initial h ↔ w.val < l := by
  constructor
  · intro hm
    obtain ⟨i,_,rfl⟩ := Finset.mem_map.mp hm
    exact i.isLt
  intro hl
  exact Finset.mem_map.mpr ⟨⟨w.val,hl⟩,Finset.mem_univ _,rfl⟩

lemma mix {k l : ℕ} (h : l ≤ 2^k) (A B : ℝ) :
    (∫ w, if w.val < l then A else B ∂fair k) =
      (1-(l:ℝ)/2^k)*B + ((l:ℝ)/2^k)*A := by
  let s : Set (Word k) := ↑(initial h)
  have he : (fun w : Word k => if w.val < l then A else B) =
      fun w => B + s.indicator (fun _ => A-B) w := by
    funext w
    simp only [s,Set.indicator,Finset.mem_coe,initial_mem]
    split <;> ring
  rw [he,integral_add (integrable_const B) Integrable.of_finite,
    integral_indicator_const _ (Set.to_countable s).measurableSet,
    integral_const,probReal_univ,one_smul,smul_eq_mul]
  unfold s
  rw [fair_mass,initial,Finset.card_map,Finset.card_univ,Fintype.card_fin]
  ring

def prob : ℝ := 1610613 / 2^24

theorem mix24 (A B : ℝ) :
    (∫ w, if w.val < 1610613 then A else B ∂fair 24) = (1-prob)*B + prob*A :=
  mix (by norm_num : 1610613 ≤ 2^24) A B

end QuantumXY.Dyadic
