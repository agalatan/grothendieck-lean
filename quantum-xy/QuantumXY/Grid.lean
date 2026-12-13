import QuantumXY.GaussianRounding
import Mathlib.MeasureTheory.Function.Floor

/-! A rational square grid for each complex Gaussian coordinate.
Points beyond the cutoff are sent to zero. A quadratic envelope controls
the cost of this truncation without a tail probability estimate. -/
noncomputable section
namespace QuantumXY.Grid
open MeasureTheory
variable (K : ℕ)

abbrev Axis := Fin (2*K*K+1)
abbrev Cell := Axis K × Axis K

def clamp (m : ℕ) : Axis K := ⟨min m (2*K*K),Nat.lt_succ_of_le (min_le_right _ _)⟩
def bin (r : ℝ) : Axis K := clamp K ⌊(r+K)*K⌋₊
def coord (p : Axis K) : ℝ := ((p.val:ℝ) - K*K)/K

def encode (z : ℂ) : Cell K :=
  if max |z.re| |z.im| ≤ K then (bin K z.re,bin K z.im) else (clamp K (K*K),clamp K (K*K))

def decode (p : Cell K) : ℂ := ⟨coord K p.1,coord K p.2⟩

lemma bin_meas : Measurable (bin K) :=
  (measurable_of_countable (clamp K)).comp (by fun_prop :
    Measurable (fun r : ℝ => ⌊(r+K)*K⌋₊))

lemma encode_meas : Measurable (encode K) := by
  unfold encode
  have hm : Measurable (fun z : ℂ => max |z.re| |z.im|) := by fun_prop
  apply Measurable.ite (measurableSet_le hm measurable_const)
  · exact ((bin_meas K).comp Complex.measurable_re).prodMk ((bin_meas K).comp Complex.measurable_im)
  exact measurable_const

variable {K}

lemma coord_error (hK : 0 < K) {r : ℝ} (hr : |r| ≤ K) :
    |r - coord K (bin K r)| ≤ 1 / (K:ℝ) := by
  obtain ⟨hl,hu⟩ := abs_le.mp hr
  have hp : (0:ℝ) < K := by positivity
  have ha : 0 ≤ (r+K)*K := mul_nonneg (by linarith) hp.le
  have hb : ⌊(r+K)*K⌋₊ ≤ 2*K*K := Nat.floor_le_of_le (by push_cast; nlinarith)
  simp only [coord,bin,clamp,min_eq_left hb]
  rw [sub_div' hp.ne',abs_div,abs_of_pos hp,div_le_div_iff_of_pos_right hp,abs_le]
  constructor <;> linarith only [Nat.floor_le ha,Nat.lt_floor_add_one ((r+K)*K)]

lemma quantize_error (hK : 0 < K) (z : ℂ) :
    ‖z - decode K (encode K z)‖ ≤ (2+‖z‖^2)/K := by
  have hp : (0:ℝ) < K := by positivity
  unfold encode
  split
  next h =>
    rw [max_le_iff] at h
    refine (Complex.norm_le_abs_re_add_abs_im _).trans ?_
    simp only [Complex.sub_re,Complex.sub_im,decode]
    refine (add_le_add (coord_error hK h.1)
      (coord_error hK h.2)).trans ?_
    rw [← add_div,div_le_div_iff_of_pos_right hp]
    linarith [sq_nonneg ‖z‖]
  next h =>
    have hz : coord K (clamp K (K*K)) = 0 := by
      have hm : K*K ≤ 2*K*K := by nlinarith
      simp [coord,clamp,min_eq_left hm]
    have he : decode K (clamp K (K*K),clamp K (K*K)) = 0 := by
      apply Complex.ext <;> simp [decode,hz]
    rw [he,sub_zero,le_div_iff₀ hp]
    have hg : (K:ℝ) < ‖z‖ := lt_of_not_ge fun h' => h <| max_le
      ((Complex.abs_re_le_norm z).trans h') ((Complex.abs_im_le_norm z).trans h')
    nlinarith [norm_nonneg z]

end QuantumXY.Grid
