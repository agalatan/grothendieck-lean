import QuantumXY.Vertex
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Topology.Algebra.InfiniteSum.Order
import Mathlib.Topology.Algebra.InfiniteSum.Ring

/-! Gaussian phase rounding. The input is the published series identity.
The supporting lines below are proved directly from the first eight terms. -/
noncomputable section
namespace QuantumXY

def coeff : ℕ → ℝ
  | 0 => 1
  | k+1 => coeff k * (2*(k : ℝ)+1)^2 / (4*(k+1 : ℝ)*(k+2 : ℝ))

lemma coeff_pos (k : ℕ) : 0 < coeff k := by
  induction k with
  | zero => norm_num [coeff]
  | succ k ih => rw [coeff]; positivity

/-- The data needed from the normalized Gaussian phase identity, including endpoints. -/
structure Phase (F : ℝ → ℝ) : Prop where
  series : ∀ t : ℝ, -1 ≤ t → t ≤ 1 →
    HasSum (fun k : ℕ => Real.pi/4 * coeff k * t^(2*k+1)) (F t)
  one : F 1 = 1

def excess (F : ℝ → ℝ) (t : ℝ) : ℝ := 1 + F t - α*(1+t)

variable {F : ℝ → ℝ}

theorem negative_phase (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 0) : t ≤ F t := by
  have h := hf.series 1 (by norm_num) le_rfl
  simp only [one_pow, mul_one, hf.one] at h
  have h' := h.mul_right t
  rw [one_mul] at h'
  refine hasSum_le (fun k => ?_) h' (hf.series t ht (by linarith))
  have hc := coeff_pos k
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  rw [pow_succ, pow_mul]
  have hs : t^2 ≤ 1 := by nlinarith
  simpa only [one_mul] using
    mul_le_mul_of_nonpos_right (pow_le_one₀ (sq_nonneg t) hs : (t^2)^k ≤ 1) ht'

/-- The tangent inequality for a monomial on the nonnegative half-line. -/
private lemma tangent_pow (n : ℕ) {x r : ℝ} (hx : 0 ≤ x) (hr : 0 ≤ r) :
    r^n * (((n : ℝ)+1)*x - n*r) ≤ x^(n+1) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have h : 0 ≤ (x-r)*(x^(n+1)-r^(n+1)) := by
      rcases le_total r x with h | h
      · exact mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr (pow_le_pow_left₀ hr h _))
      · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr h)
          (sub_nonpos.mpr (pow_le_pow_left₀ hx h _))
    push_cast
    rw [pow_succ x (n+1)]
    rw [pow_succ r n] at h ⊢
    linarith only [h, mul_le_mul_of_nonneg_left ih hr]

private def support (r t : ℝ) : ℝ :=
  1 - α*(1+t) + ∑ k ∈ Finset.range 8,
    31415926/40000000 * coeff k * (r^(2*k)*((2*(k : ℝ)+1)*t - 2*k*r))

private lemma support_le (hf : Phase F) {r t : ℝ} (hr : 0 ≤ r)
    (ht : 0 ≤ t) (ht' : t ≤ 1) : support r t ≤ excess F t := by
  have h := hf.series t (by linarith) ht'
  unfold support excess
  rw [show 1 + F t - α*(1+t) = 1 - α*(1+t) + F t by ring]
  apply add_le_add_right
  have hp : (31415926 : ℝ)/40000000 ≤ Real.pi/4 := by linarith [Real.pi_gt_d20]
  refine le_trans (Finset.sum_le_sum fun k _ => ?_) (sum_le_hasSum _ ?_ h)
  · have hc := coeff_pos k
    have hm := tangent_pow (2*k) ht hr
    push_cast at hm
    exact (mul_le_mul_of_nonneg_left hm (by positivity : 0 ≤ 31415926/40000000*coeff k)).trans
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hp hc.le) (by positivity))
  · intro k _
    have hc := coeff_pos k
    positivity

set_option maxHeartbeats 1500000 in
/-- The single supporting line at 0.6171 suffices on [0,1]. -/
theorem excess_nonneg (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    0 ≤ excess F t := by
  rcases le_total t 0 with h | h
  · unfold excess α
    linarith [negative_phase hf ht h]
  refine le_trans ?_ (support_le hf (by norm_num : (0 : ℝ) ≤ 6171/10000) h ht')
  norm_num [support, α, Finset.sum_range_succ, coeff]
  linarith

def loss : ℝ := 2/37
def boost : ℝ := 12/37
def keep : ℝ := 1-2*loss
def surplus (F : ℝ → ℝ) (t : ℝ) : ℝ := J * keep * excess F t

lemma surplus_nonneg (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    0 ≤ surplus F t :=
  mul_nonneg (by norm_num [J, c, keep, loss]) (excess_nonneg hf ht ht')

set_option maxHeartbeats 2000000 in
lemma line45 (hf : Phase F) {t : ℝ} (ht : 0/100 ≤ t) (ht' : t ≤ 45/100) :
    22/1000+24/100*(45/100-t) ≤ surplus F t := by
  have h := mul_le_mul_of_nonneg_left
    (support_le hf (by norm_num : (0 : ℝ) ≤ 45/100) (by linarith : 0 ≤ t) (by linarith))
    (by norm_num [J, c, keep, loss] : 0 ≤ J * keep)
  unfold surplus
  refine le_trans ?_ h
  norm_num [J, c, keep, loss, support, α, Finset.sum_range_succ, coeff]
  linarith

set_option maxHeartbeats 2000000 in
lemma line70 (hf : Phase F) {t : ℝ} (ht : 65/100 ≤ t) (ht' : t ≤ 78/100) :
    77/10000+194/1000*(t-70/100) ≤ surplus F t := by
  have h := mul_le_mul_of_nonneg_left
    (support_le hf (by norm_num : (0 : ℝ) ≤ 70/100) (by linarith : 0 ≤ t) (by linarith))
    (by norm_num [J, c, keep, loss] : 0 ≤ J * keep)
  unfold surplus
  refine le_trans ?_ h
  norm_num [J, c, keep, loss, support, α, Finset.sum_range_succ, coeff]
  linarith

set_option maxHeartbeats 2000000 in
lemma line80 (hf : Phase F) {t : ℝ} (ht : 78/100 ≤ t) (ht' : t ≤ 100/100) :
    435/10000+554/1000*(t-80/100) ≤ surplus F t := by
  have h := mul_le_mul_of_nonneg_left
    (support_le hf (by norm_num : (0 : ℝ) ≤ 80/100) (by linarith : 0 ≤ t) (by linarith))
    (by norm_num [J, c, keep, loss] : 0 ≤ J * keep)
  unfold surplus
  refine le_trans ?_ h
  norm_num [J, c, keep, loss, support, α, Finset.sum_range_succ, coeff]
  linarith

set_option maxHeartbeats 2000000 in
lemma line52 (hf : Phase F) {t : ℝ} (ht : 45/100 ≤ t) (ht' : t ≤ 58/100) :
    82/10000-159/1000*(t-52/100) ≤ surplus F t := by
  have h := mul_le_mul_of_nonneg_left
    (support_le hf (by norm_num : (0 : ℝ) ≤ 52/100) (by linarith : 0 ≤ t) (by linarith))
    (by norm_num [J, c, keep, loss] : 0 ≤ J * keep)
  unfold surplus
  refine le_trans ?_ h
  norm_num [J, c, keep, loss, support, α, Finset.sum_range_succ, coeff]
  linarith

set_option maxHeartbeats 2000000 in
lemma line665 (hf : Phase F) {t : ℝ} (ht : 64/100 ≤ t) (ht' : t ≤ 70/100) :
    25/10000+104/1000*(t-665/1000) ≤ surplus F t := by
  have h := mul_le_mul_of_nonneg_left
    (support_le hf (by norm_num : (0 : ℝ) ≤ 665/1000) (by linarith : 0 ≤ t) (by linarith))
    (by norm_num [J, c, keep, loss] : 0 ≤ J * keep)
  unfold surplus
  refine le_trans ?_ h
  norm_num [J, c, keep, loss, support, α, Finset.sum_range_succ, coeff]
  linarith

end QuantumXY
