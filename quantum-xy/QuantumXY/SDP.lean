import Mathlib.Tactic.Abel
import QuantumXY.Dual

/-! From the dual certificate to the geometric constraints and a bound on
the mean error of any nearly optimal solution. -/
noncomputable section
namespace QuantumXY.Graph
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
variable {G : Graph V} {y : V → ℝ}

/-- Standard SDP inputs. The minor is listed explicitly to separate the two
uses of dual positivity. The exact solution w is used only in the analysis. -/
structure Dual (G : Graph V) (y : V → ℝ) (w : V → H) : Prop where
  nonneg : ∀ i, 0 ≤ y i
  psd : ∀ f : V → H, 0 ≤ G.form y f f
  minor : ∀ i j, G.q i j * G.q j i ≤ y i * y j
  unit : ∀ i, ‖w i‖ = 1
  optimal : ∀ i, G.action y w i = 0

lemma nbr_le (G : Graph V) {v : V → H} (hv : ∀ i, ‖v i‖ = 1) (i : V) :
    ‖G.nbr v i‖ ≤ 1 := by
  refine (norm_sum_le _ _).trans ?_
  simp only [norm_smul, hv, mul_one, Real.norm_eq_abs, abs_of_nonneg (G.q0 i _), G.row, le_refl]

lemma omit_one (G : Graph V) {v : V → H} (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    ‖G.nbr v i - G.q i j • v j‖ ≤ 1-G.q i j := by
  classical
  have hm := Finset.mem_univ j
  unfold nbr
  rw [← Finset.sum_erase_add _ (fun k => G.q i k • v k) hm, add_sub_cancel_right]
  refine (norm_sum_le _ _).trans ?_
  simp only [norm_smul, hv, mul_one, Real.norm_eq_abs, abs_of_nonneg (G.q0 i _)]
  have he := Finset.sum_erase_add _ (G.q i) hm
  rw [G.row] at he
  linarith

lemma pair_norm (G : Graph V) {v : V → H} (hv : ∀ i, ‖v i‖ = 1) (y : V → ℝ) (i j : V) :
    ‖y i • v i + G.q i j • v j‖ ≤ 1-G.q i j + G.err y v i := by
  have h := norm_sub_le (G.action y v i) (G.nbr v i - G.q i j • v j)
  rw [show G.action y v i - (G.nbr v i - G.q i j • v j) =
    y i • v i + G.q i j • v j by unfold action; abel] at h
  unfold err
  linarith [G.omit_one hv i j]

variable {w v : V → H}

lemma Dual.upper (D : G.Dual y w) (i : V) : y i ≤ 1 := by
  have h := D.optimal i
  unfold action at h
  have hn := congrArg norm (eq_neg_of_add_eq_zero_left h)
  rw [norm_neg, norm_smul, Real.norm_eq_abs, abs_of_nonneg (D.nonneg i), D.unit, mul_one] at hn
  exact hn.le.trans (G.nbr_le D.unit i)

lemma Dual.cap (D : G.Dual y w) (i j : V) : G.q i j-y i ≤ 1-G.q i j := by
  have h := G.pair_norm D.unit y i j
  rw [err, D.optimal, norm_zero, add_zero, add_comm] at h
  have hh := norm_sub_norm_le (G.q i j • w j) (-(y i • w i))
  rw [sub_neg_eq_add, norm_neg, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_nonneg (G.q0 i j), abs_of_nonneg (D.nonneg i), D.unit, D.unit, mul_one, mul_one] at hh
  exact hh.trans h

theorem Dual.endpoint (D : G.Dual y w) (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    EndPoint (y i) (G.q i j) (corr v i j) (G.err y v i) := by
  have hi := D.nonneg i
  have hq := G.q0 i j
  refine ⟨hi, D.upper i, hq, norm_nonneg _, ?_, D.cap i j, ?_⟩
  · have h := norm_add_le (y i • v i) (G.nbr v i)
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hi, hv, mul_one] at h
    unfold err action
    linarith [G.nbr_le hv i, D.upper i]
  · have h := G.pair_norm hv y i j
    have hh := pow_le_pow_left₀ (norm_nonneg _) h 2
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_of_nonneg hi, abs_of_nonneg hq, hv, hv, real_inner_smul_left, real_inner_smul_right] at hh
    unfold corr
    linarith only [hh]

theorem Dual.value (D : G.Dual y w) : G.arc (corr w) = mean G.μ y := by
  have h := G.form_unit y D.unit
  simp only [form, D.optimal, inner_zero_right, mean_const G.total] at h
  linarith

theorem Dual.stability (D : G.Dual y w) (hv : ∀ i, ‖v i‖ = 1) {ε : ℝ}
    (hgap : mean G.μ y - G.arc (corr v) ≤ ε) :
    mean G.μ (G.err y v) ≤ Real.sqrt (2*ε) := by
  have ht := G.schur D.nonneg D.psd v
  rw [form_unit G y hv] at ht
  have hh : mean G.μ (fun i => (G.err y v i)^2) ≤
      mean G.μ (fun i => 2 * ((G.err y v i)^2 / (1+y i))) := by
    refine mean_mono G.μ0 (fun i => ?_)
    have hp : 0 < 1+y i := by linarith [D.nonneg i]
    rw [← mul_div_assoc, le_div_iff₀ hp]
    exact (mul_le_mul_of_nonneg_left (show 1+y i ≤ 2 by linarith [D.upper i])
      (sq_nonneg _)).trans_eq (mul_comm _ _)
  rw [mean_mul] at hh
  have hs : (mean G.μ (G.err y v))^2 ≤ 2*ε := by
    linarith only [G.square_mean (G.err y v), hh, ht, hgap]
  exact (le_abs_self _).trans (by rw [← Real.sqrt_sq_eq_abs]; exact Real.sqrt_le_sqrt hs)

end QuantumXY.Graph
