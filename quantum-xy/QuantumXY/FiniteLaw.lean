import QuantumXY.BoostLaw
import QuantumXY.DyadicLaw
import QuantumXY.GridMoments

/-! A single finite lookup table, independent of all weights and SDP
solutions. It is addressed with fresh independent bits at each vertex. -/
noncomputable section
namespace QuantumXY.Grid
open Gaussian MeasureTheory QuantumXY.Dyadic

variable (V : Type*) [Fintype V]

abbrev depth := bits (Cell (size V)) (size V)
abbrev Letter := Word (depth V)
abbrev Book := Letter V → Cell (size V)
abbrev coin := fair (depth V)
abbrev seeds := iid V (coin V)
def bins := gaussC.map (encode (size V))

instance : IsProbabilityMeasure (bins V) :=
  (Measure.isProbabilityMeasure_map_iff (encode_meas (size V)).aemeasurable).mpr inferInstance

theorem random_bits [DecidableEq V] :
    Fintype.card ((V → Letter V) × Word 24) = 2^(Fintype.card V * depth V + 24) := by
  rw [Fintype.card_prod,Fintype.card_fun,Fintype.card_fin,Fintype.card_fin,
    ← pow_mul,mul_comm (depth V),pow_add]

theorem book_size :
    4*size V*(2*size V*size V+1)^2 < Fintype.card (Letter V) ∧
    Fintype.card (Letter V) ≤ 8*size V*(2*size V*size V+1)^2 := by
  rw [Fintype.card_fin]
  simpa only [Cell,Axis,Fintype.card_prod,Fintype.card_fin,sq] using
    word_bounds (α := Cell (size V)) (size V) (size_pos V)

variable {V}

def Law (c : Book V) : Prop :=
  ∀ a, (1-1/(size V:ℝ))*(bins V).real {a} ≤ ((coin V).map c).real {a}

theorem exists_book (V : Type*) [Fintype V] : ∃ c : Book V, Law c :=
  table (bins V) (size_pos V)

def input (c : Book V) (x : V → Letter V) (i : V) := decode (size V) (c (x i))

variable {v : V → EuclideanSpace ℝ V} {c : Book V}

lemma grid_compare (hc : Law c) (hv : ∀ i, ‖v i‖ = 1) (i j : V) (f : ℝ → ℝ)
    (hf : Measurable f) (hf1 : ∀ t, |t| ≤ 1 → |f t| ≤ 1)
    (lip : ∀ r s, f r - f s ≤ |r-s|) :
    (∫ g, f (observable v i j g) ∂source V) - 1/10^7 ≤
      ∫ x, f (observable v i j (input c x)) ∂seeds V := by
  classical
  have hm := measurable_of_countable c
  have : IsProbabilityMeasure ((coin V).map c) :=
    (Measure.isProbabilityMeasure_map_iff hm.aemeasurable).mpr inferInstance
  let F : (V → Cell (size V)) → ℝ := fun x => f (observable v i j (fun k => decode (size V) (x k)))
  have hb : ∀ x, |F x| ≤ 1 := fun x => hf1 _ (bound i j _)
  have hd := Dyadic.compare (μ := bins V) (ν := (coin V).map c) (size_pos V) hc F hb
  unfold bins at hd
  rw [change_law gaussC _ (encode_meas (size V)) F (measurable_of_countable F),
    change_law (coin V) c hm F (measurable_of_countable F)] at hd
  refine le_trans ?_ hd
  change _ ≤ (∫ g, f (observable v i j (quantize (size V) g)) ∂source V) -
    2*((Fintype.card V:ℝ)/size V)
  linarith only [grid_mean hv i j f hf hf1 lip,size_bound (V := V)]

theorem moments (G : Graph V) (hc : Law c) (hv : ∀ i, ‖v i‖ = 1) :
    Qubit.Moments G v (seeds V) (fun x => draw v (input c x)) where
  unit x := draw_unit _
  integrable _ _ := Integrable.of_finite
  signed i j _ := by
    rw [← signed_draw hv i j]
    exact grid_compare hc hv i j id measurable_id (fun _ h => h) (fun _ _ => le_abs_self _)
  tentIntegrable _ _ _ := Integrable.of_finite
  tent i j k _ := by
    refine le_trans (sub_le_sub (tent_draw hv i j k) (le_refl _)) ?_
    exact grid_compare hc hv i j (Refined.tentGain k) (Refined.tentGain_cont k).measurable
      (tent_abs k) (fun x y => (le_abs_self _).trans (Refined.tentGain_lipschitz k x y))

end QuantumXY.Grid
