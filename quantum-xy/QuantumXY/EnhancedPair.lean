import QuantumXY.EnhancedPairCore
import QuantumXY.TentProfile

/-! On each matched edge the observed angle selects one of three pure blocks.
Their one-site coherences agree exactly, independently of this selection. -/
noncomputable section
namespace QuantumXY.Qubit.Enhanced
open scoped ComplexConjugate
open QuantumXY.Refined

/-- Select the largest exact internal reward, breaking ties in decreasing order of b. -/
def choose (k : Fin 270) (D : ℝ) : ℝ :=
  if max (mixGain k ((k.val:ℝ)/2000) D) (mixGain k 0 D) ≤ boostK k*|D| then
    (k.val:ℝ)/1000
  else if mixGain k 0 D ≤ mixGain k ((k.val:ℝ)/2000) D then
    (k.val:ℝ)/2000
  else 0

lemma choose_bounds (k : Fin 270) (D : ℝ) :
    0 ≤ choose k D ∧ choose k D ≤ (k.val:ℝ)/1000 := by
  have hk := (menu_bounds k).1
  unfold choose
  split_ifs <;> constructor <;> linarith

lemma choose_gain (k : Fin 270) (D : ℝ) :
    mixGain k (choose k D) D = tentGain k D := by
  unfold choose tentGain
  split
  · next h => rw [mixGain_self, max_eq_left h]
  · next h =>
      rw [max_eq_right (le_of_not_ge h)]
      split
      · next h' => rw [max_eq_left h']
      · next h' => rw [max_eq_right (le_of_not_ge h')]

private def base (k : Fin 270) (b : ℝ) : ℝ := √(mixRate k b/(4*(1+b^2)))
private def signed (b D : ℝ) : ℝ := if 0 ≤ D then b else -b
private def lo (k : Fin 270) (b D : ℝ) : ℝ := base k b * (1-signed b D)
private def hi (k : Fin 270) (b D : ℝ) : ℝ := base k b * (1+signed b D)
private def anti (k : Fin 270) (b : ℝ) : ℝ := √((1-mixRate k b)/2)

variable (k : Fin 270) {b : ℝ} (hb : 0 ≤ b) (hu : b ≤ (k.val:ℝ)/1000)

include hb hu in
private lemma base_sq : base k b ^ 2 = mixRate k b/(4*(1+b^2)) := by
  have hm := (mixRate_bounds k hb hu).1
  exact Real.sq_sqrt (by positivity)

include hb hu in
private lemma anti_sq : anti k b ^ 2 = (1-mixRate k b)/2 := by
  have hm := sub_nonneg.mpr (mixRate_bounds k hb hu).2
  exact Real.sq_sqrt (by positivity)

include hb hu in
private lemma normalize (D : ℝ) :
    2*(lo k b D ^ 2 + hi k b D ^ 2 + anti k b ^ 2) = 1 := by
  rw [lo, hi, mul_pow, mul_pow, base_sq k hb hu, anti_sq k hb hu]
  unfold signed
  split <;> field_simp <;> ring

include hb hu in
private lemma retain (D : ℝ) :
    2*lo k b D*hi k b D = (1-lossK k)/2 := by
  have hm := (menu_bounds k).2
  have hn : 0 < 1-b^2 := by nlinarith
  calc
    _ = 2*base k b ^ 2*(1-b^2) := by
      unfold lo hi signed
      split <;> ring
    _ = _ := by
      rw [base_sq k hb hu, mixRate]
      field_simp
      ring

include hb hu in
private lemma reward (D : ℝ) :
    4*hi k b D ^ 2*D + 4*anti k b ^ 2 = D + mixGain k b D := by
  rw [hi, mul_pow, base_sq k hb hu, anti_sq k hb hu, mixGain]
  unfold signed
  split
  · next h => rw [abs_of_nonneg h]; field_simp; ring
  · next h => rw [abs_of_neg (lt_of_not_ge h)]; field_simp; ring

/-- A normalized coherent superposition with common contraction on both sites. -/
def pair (z w : ℂ) : Bool → Bool → ℂ :=
  let D := -(conj z*w).re
  let t := choose k D
  block (lo k t D) (hi k t D) (anti k t) z w

variable {z w : ℂ} (hz : ‖z‖ = 1) (hw : ‖w‖ = 1)
include hz hw

theorem pair_unit :
    ‖pair k z w false false‖^2 + ‖pair k z w false true‖^2 +
    ‖pair k z w true false‖^2 + ‖pair k z w true true‖^2 = 1 := by
  obtain ⟨hl,hh⟩ := choose_bounds k (-(conj z*w).re)
  simp only [pair]
  rw [block_norm _ _ _ hz hw, normalize k hl hh]

theorem pair_left :
    conj (pair k z w false false)*pair k z w true false +
    conj (pair k z w false true)*pair k z w true true = ((1-lossK k:ℝ):ℂ)*z/2 := by
  obtain ⟨hl,hh⟩ := choose_bounds k (-(conj z*w).re)
  simp only [pair]
  rw [block_left _ _ _ hz hw, retain k hl hh, Complex.ofReal_div, Complex.ofReal_ofNat]
  ring

theorem pair_right :
    conj (pair k z w false false)*pair k z w false true +
    conj (pair k z w true false)*pair k z w true true = ((1-lossK k:ℝ):ℂ)*w/2 := by
  obtain ⟨hl,hh⟩ := choose_bounds k (-(conj z*w).re)
  simp only [pair]
  rw [block_right _ _ _ hz hw, retain k hl hh, Complex.ofReal_div, Complex.ofReal_ofNat]
  ring

theorem pair_inner :
    -4*(conj (pair k z w false true)*pair k z w true false).re =
    -(conj z*w).re + tentGain k (-(conj z*w).re) := by
  obtain ⟨hl,hh⟩ := choose_bounds k (-(conj z*w).re)
  simp only [pair]
  rw [block_inner _ _ _ hz hw, reward k hl hh, choose_gain]

end QuantumXY.Qubit.Enhanced
