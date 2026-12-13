import QuantumXY.RationalPrimal

/-! Accept a factor with a small diagonal defect. The estimates below refer
only to its own rows and objective. No exact unit factor has to be provided. -/
noncomputable section
namespace QuantumXY.Chord
variable {V : Type*} [Fintype V] [DecidableEq V] (t : V → V → ℚ)

def factor (t : V → V → ℚ) (i : V) := realRow (t i)

/-- Only a lower bound on the objective is needed, since the incoming
rows may be slightly longer than one. -/
def Approx (G : Graph V) (t : V → V → ℚ) : Prop :=
  (∀ i, |‖factor t i‖^2 - 1| ≤ 1/10^25) ∧
  ∀ u : V → EuclideanSpace ℝ V, (∀ i, ‖u i‖ = 1) →
    G.arc (corr u) - G.arc (corr (factor t)) ≤ 1/10^23

theorem factor_error (i : V) (hh : |‖factor t i‖^2 - 1| ≤ 1/10^25) :
    ‖factor t i‖ ≤ 2 ∧ ‖rows (nearest t) i - factor t i‖ ≤ 7/10^25 := by
  let y := realRow (row (nearest t i))
  have hs : Near (factor t) (nearest t) := near_of_estimate t (fun j k => by
    rw [factor,realRow_apply,sub_self,abs_zero]
    positivity)
  have he : ‖y - factor t i‖ ≤ 1/10^25 := error _ (hs i)
  have hx : ‖factor t i‖ ≤ 2 := by nlinarith [(abs_le.mp hh).2]
  have hl := (abs_norm_sub_norm_le y (factor t i)).trans he
  have hd : |‖y‖^2 - ‖factor t i‖^2| ≤ 5/10^25 := by
    rw [sq_sub_sq,abs_mul,abs_of_nonneg (by positivity : 0 ≤ ‖y‖ + ‖factor t i‖)]
    nlinarith only [mul_le_mul_of_nonneg_left hl
      (show 0 ≤ ‖y‖ + ‖factor t i‖ by positivity),hx,(abs_le.mp hl).2]
  have hc : |1-‖y‖^2| ≤ 6/10^25 := by
    rw [abs_le]
    constructor <;> linarith only [(abs_le.mp hd).1,(abs_le.mp hd).2,
      (abs_le.mp hh).1,(abs_le.mp hh).2]
  refine ⟨hx, (norm_sub_le_norm_sub_add_norm_sub _ y _).trans ?_⟩
  rw [rows,decode_eq]
  have hb : ‖restore (realRow (pole i (nearest t i))) y - y‖ ≤ 6/10^25 :=
    (repair (pole_ok i _).1 (pole_ok i _).2).trans hc
  exact (add_le_add hb he).trans (by norm_num)

theorem repair_factor {G : Graph V} (ht : Approx G t) :
    G.Primal (rows (nearest t)) (1/10^22) := by
  let v := rows (nearest t)
  have hu (i : V) : ‖v i‖ = 1 := decode_unit i _
  have hb : G.arc (corr (factor t)) - G.arc (corr v) ≤ 21/10^25 := by
    rw [← Graph.arc_sub,← G.arc_const (21/10^25)]
    apply G.arc_mono
    intro i j
    have hl := abs_real_inner_le_norm (v i - factor t i) (factor t j)
    have hr := abs_real_inner_le_norm (v i) (v j - factor t j)
    rw [inner_sub_left] at hl
    rw [inner_sub_right,hu,one_mul] at hr
    have hi : ‖v i - factor t i‖ ≤ 7/10^25 := (factor_error t i (ht.1 i)).2
    have hj : ‖v j - factor t j‖ ≤ 7/10^25 := (factor_error t j (ht.1 j)).2
    have hmul := mul_le_mul hi (factor_error t j (ht.1 j)).1 (norm_nonneg _) (by norm_num)
    unfold corr
    linarith only [(abs_le.mp hl).2,(abs_le.mp hr).2,hmul,hj]
  exact ⟨hu,fun u h => by change G.arc (corr u) - G.arc (corr v) ≤ _; linarith only [hb,ht.2 u h]⟩

end QuantumXY.Chord
