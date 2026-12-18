import QuantumXY.Elliptope

/-! Reduction from weak optimization over unit-diagonal PSD matrices
followed by a rational approximate Gram factor. -/
noncomputable section
namespace QuantumXY.Elliptope
open Chord
variable {V : Type*} [Fintype V] {X : Matrix V V ℝ} {G : Graph V}

def objective (G : Graph V) (X : Matrix V V ℝ) := G.arc (fun i j => -X i j)

def Solution (G : Graph V) (X : Matrix V V ℝ) : Prop :=
  Feasible X ∧ ∀ Y : Matrix V V ℝ, Feasible Y →
    objective G Y - objective G X ≤ 1/10^24

def Accurate (X : Matrix V V ℝ) (t : V → V → ℚ) : Prop :=
  ∀ i j, |inner ℝ (factor t i) (factor t j) - X i j| ≤ 1/10^25

theorem exists_solution (G : Graph V) : ∃ X, Solution G X := by
  obtain ⟨v,hv,hm⟩ := G.exists_max
  refine ⟨Matrix.gram ℝ v,gram hv,fun Y hY => ?_⟩
  obtain ⟨u,hu,rfl⟩ := realize hY
  exact (sub_nonpos.mpr (hm u hu)).trans (by norm_num)

lemma close_row {x : EuclideanSpace ℝ V} {q : V → ℚ}
    (h : ∀ j, |(q j:ℝ) - x j| ≤ 1/(100 * scale V : ℝ)) :
    ‖realRow q - x‖ ≤ 1/10^27 := by
  have he : ‖(100:ℝ) • (realRow q - x)‖ ≤ 1/10^25 := by
    refine error _ fun j => ?_
    rw [PiLp.smul_apply,PiLp.sub_apply,realRow_apply,smul_eq_mul,abs_mul,abs_of_pos (by norm_num : (0:ℝ) < 100)]
    have hh := mul_le_mul_of_nonneg_left (h j) (by norm_num : (0:ℝ) ≤ 100)
    exact hh.trans (by rw [← mul_div_assoc,mul_div_mul_left _ _ (by norm_num : (100:ℝ) ≠ 0)])
  rw [norm_smul,Real.norm_eq_abs,abs_of_pos (by norm_num : (0:ℝ) < 100)] at he
  linarith

theorem accurate_of_entries {x : V → EuclideanSpace ℝ V} (hx : ∀ i, ‖x i‖ = 1)
    {t : V → V → ℚ} (ht : ∀ i j, |(t i j:ℝ) - x i j| ≤ 1/(100 * scale V : ℝ)) :
    Accurate (Matrix.gram ℝ x) t := by
  have he (i : V) : ‖factor t i - x i‖ ≤ 1/10^27 := close_row (ht i)
  intro i j
  have hn : ‖factor t i‖ ≤ 2 := by
    linarith [((abs_le.mp (abs_norm_sub_norm_le (factor t i) (x i))).2),hx i,he i]
  have hl := abs_real_inner_le_norm (factor t i - x i) (x j)
  have hr := abs_real_inner_le_norm (factor t i) (factor t j - x j)
  have hb := mul_le_mul hn (he j) (norm_nonneg _) (by norm_num)
  rw [inner_sub_left,hx,mul_one,abs_le] at hl
  rw [inner_sub_right,abs_le] at hr
  rw [Matrix.gram_apply,abs_le]
  constructor <;> linarith only [hl.1,hl.2,hr.1,hr.2,hb,he i]

/-- Relative square-root accuracy suffices even for very small pivots.
The exact factor has entries Lᵢⱼ dⱼ, where dⱼ is the square root of the
j-th diagonal pivot. Zero columns require only the exact estimate zero. -/
theorem accurate_of_pivots {x : V → EuclideanSpace ℝ V} (hx : ∀ i, ‖x i‖ = 1)
    (L : V → V → ℚ) (d : V → ℝ) (r : V → ℚ)
    (hf : ∀ i j, x i j = (L i j : ℝ) * d j)
    (hr : ∀ j, |(r j : ℝ) - d j| ≤ |d j| * (1/(100 * scale V : ℝ))) :
    Accurate (Matrix.gram ℝ x) (fun i j => L i j * r j) := by
  apply accurate_of_entries hx
  intro i j
  have hb : |x i j| ≤ 1 := by
    simpa only [Real.norm_eq_abs] using (PiLp.norm_apply_le (x i) j).trans_eq (hx i)
  rw [Rat.cast_mul, hf, ← mul_sub, abs_mul]
  refine (mul_le_mul_of_nonneg_left (hr j) (abs_nonneg _)).trans ?_
  rw [← mul_assoc, ← abs_mul, ← hf]
  exact mul_le_of_le_one_left (by positivity) hb

theorem exists_accurate (h : Feasible X) : ∃ t : V → V → ℚ, Accurate X t := by
  obtain ⟨x,hx,rfl⟩ := realize h
  have hp : 0 < 1 / (100 * scale V : ℝ) := by unfold scale; positivity
  have hr (i j : V) : ∃ r : ℚ, |(r:ℝ)-x i j| ≤ 1/(100 * scale V : ℝ) := by
    obtain ⟨r,hl,hu⟩ := exists_rat_btwn (lt_add_of_pos_right (x i j) hp)
    exact ⟨r,by rw [abs_of_pos (sub_pos.mpr hl)]; linarith⟩
  choose t ht using hr
  exact ⟨t,accurate_of_entries hx ht⟩

theorem approx {t : V → V → ℚ} (h : Solution G X) (ht : Accurate X t) :
    Approx G t := by
  constructor
  · intro i
    simpa only [real_inner_self_eq_norm_sq,h.1.2] using ht i i
  intro u hu
  have hl : objective G X - G.arc (corr (factor t)) ≤ 1/10^25 := by
    rw [objective,← Graph.arc_sub,← G.arc_const (1/10^25)]
    apply G.arc_mono
    intro i j
    unfold corr
    linarith only [(abs_le.mp (ht i j)).2]
  have hh : G.arc (corr u) - objective G X ≤ 1/10^24 :=
    h.2 (Matrix.gram ℝ u) (gram hu)
  linarith

theorem feasible_rows [DecidableEq V] {t : V → V → ℚ} (h : Solution G X) (ht : Accurate X t) :
    G.Primal (rows (nearest t)) (1/10^22) :=
  repair_factor t (approx h ht)

end QuantumXY.Elliptope
