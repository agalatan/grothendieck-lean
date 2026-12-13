import QuantumXY.RationalRows

noncomputable section
namespace QuantumXY.Chord
variable {V : Type*} [Fintype V] [DecidableEq V]

def rows (m : V → V → ℤ) (i : V) := realRow (decode i (m i))

def Near (x : V → EuclideanSpace ℝ V) (m : V → V → ℤ) :=
  ∀ i j, |(row (m i) j : ℝ) - x i j| ≤ 1 / (scale V : ℝ)

def Small (m : V → V → ℤ) := ∀ i j, |m i j| ≤ (scale V : ℤ)

omit [DecidableEq V] in
lemma near_exists {x : V → EuclideanSpace ℝ V} (hx : ∀ i, ‖x i‖ = 1) :
    ∃ m, Small m ∧ Near x m := by
  let m := fun i j => ⌊x i j * scale V⌋
  have hp : (0:ℝ) < scale V := by unfold scale; positivity
  refine ⟨m,fun i j => ?_,fun i j => ?_⟩
  · have hb := (PiLp.norm_apply_le (x i) j).trans_eq (hx i)
    rw [Real.norm_eq_abs,abs_le] at hb
    have hl := mul_le_mul_of_nonneg_right hb.1 hp.le
    have hu := mul_le_mul_of_nonneg_right hb.2 hp.le
    rw [abs_le]
    constructor
    · apply Int.le_floor.mpr
      push_cast
      linarith
    have h : (m i j : ℝ) ≤ scale V := (Int.floor_le _).trans (by linarith)
    exact_mod_cast h
  · unfold row
    push_cast
    rw [div_sub' hp.ne',abs_div,abs_of_pos hp,div_le_div_iff_of_pos_right hp,abs_le]
    unfold m
    constructor <;> linarith only [Int.floor_le (x i j * scale V),Int.lt_floor_add_one (x i j * scale V)]

def nearest (t : V → V → ℚ) (i j : V) := ⌊t i j * (scale V:ℚ) + 1/2⌋

omit [DecidableEq V] in
theorem near_of_estimate {x : V → EuclideanSpace ℝ V} (t : V → V → ℚ)
    (ht : ∀ i j, |(t i j:ℝ) - x i j| ≤ 1 / (2 * scale V : ℝ)) :
    Near x (nearest t) := by
  intro i j
  have hp : (0:ℝ) < scale V := by unfold scale; positivity
  have hh := ht i j
  rw [le_div_iff₀ (by positivity),← abs_of_pos (show (0:ℝ) < 2*scale V by positivity),
    ← abs_mul,abs_le] at hh
  have hl : (nearest t i j : ℝ) ≤ (t i j:ℝ)*scale V + 1/2 := by
    have h := (Rat.cast_le (K := ℝ)).mpr (Int.floor_le (t i j * (scale V:ℚ) + 1/2))
    push_cast at h
    exact h
  have hu : (t i j:ℝ)*scale V + 1/2 < (nearest t i j:ℝ) + 1 := by
    have h := (Rat.cast_lt (K := ℝ)).mpr (Int.lt_floor_add_one (t i j * (scale V:ℚ) + 1/2))
    push_cast at h
    exact h
  unfold row
  push_cast
  rw [div_sub' hp.ne',abs_div,abs_of_pos hp,div_le_div_iff_of_pos_right hp,abs_le]
  constructor <;> linarith only [hh.1,hh.2,hl,hu]

theorem primal (G : Graph V) {x : V → EuclideanSpace ℝ V} {m : V → V → ℤ}
    (hx : G.Primal x (1/10^23)) (hm : Near x m) :
    G.Primal (rows m) (1/10^22) := by
  have hu (i : V) : ‖rows m i‖ = 1 := decode_unit i (m i)
  have he (i : V) : ‖rows m i - x i‖ ≤ 4*(1/10^25) := by
    unfold rows
    rw [decode_eq]
    exact stable (pole_ok i _).1 (pole_ok i _).2 (hx.1 i)
      (error _ (hm i)) (by norm_num)
  have hb : G.arc (corr x) - G.arc (corr (rows m)) ≤ 8/10^25 := by
    rw [← Graph.arc_sub,← G.arc_const (8/10^25)]
    apply G.arc_mono
    intro i j
    have hl := abs_real_inner_le_norm (rows m i - x i) (x j)
    have hr := abs_real_inner_le_norm (rows m i) (rows m j - x j)
    rw [inner_sub_left,hx.1,mul_one] at hl
    rw [inner_sub_right,hu,one_mul] at hr
    unfold corr
    linarith only [(abs_le.mp hl).2,(abs_le.mp hr).2,he i,he j]
  exact ⟨hu,fun u h => by linarith only [hb,hx.2 u h]⟩

theorem finite_primal (G : Graph V) :
    ∃ m : V → V → ℤ, Small m ∧ G.Primal (rows m) (1/10^22) := by
  obtain ⟨x,hx⟩ := G.exists_primal (by norm_num : (0:ℝ) ≤ 1/10^23)
  obtain ⟨m,hs,hm⟩ := near_exists hx.1
  exact ⟨m,hs,primal G hx hm⟩

end QuantumXY.Chord
