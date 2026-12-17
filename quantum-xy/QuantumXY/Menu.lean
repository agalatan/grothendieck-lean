import QuantumXY.CertBase
import QuantumXY.MatchingGain

/-! A rational choice of Schmidt amplitudes made before drawing the finite words. -/
noncomputable section
namespace QuantumXY.Refined

def cost (t : ℝ) : ℝ := α*(1+t)-1+δ*(1-t)/4

def lossK (k : Fin 261) : ℝ := 2*(k.val:ℝ)^2/(1000000+(k.val:ℝ)^2)
def boostK (k : Fin 261) : ℝ := 2000*(k.val:ℝ)/(1000000+(k.val:ℝ)^2)

lemma lossK_bounds (k : Fin 261) : 0 ≤ lossK k ∧ lossK k ≤ δ := by
  have hh : (k.val:ℝ) ≤ 260 := by exact_mod_cast Nat.le_of_lt_succ k.isLt
  have hs := pow_le_pow_left₀ (by positivity) hh 2
  unfold lossK δ
  exact ⟨by positivity, (div_le_iff₀ (by positivity)).mpr (by linarith only [hs])⟩

lemma boostK_bounds (k : Fin 261) : 0 ≤ boostK k ∧ boostK k ≤ 1 := by
  unfold boostK
  exact ⟨by positivity, (div_le_iff₀ (by positivity)).mpr
    (by linarith only [sq_nonneg ((k.val:ℝ)-1000)])⟩

def bid (k : Fin 261) (t q r y v : ℝ) : ℝ :=
  boostK k * Cert.curve t - lossK k * (cost y/q + cost v/r - 2*cost t)

def score (t q r y v : ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun k => bid k t q r y v)

lemma bid_le (k : Fin 261) (t q r y v : ℝ) : bid k t q r y v ≤ score t q r y v :=
  Finset.le_sup' (fun k => bid k t q r y v) (Finset.mem_univ _)

theorem score_nonneg (t q r y v : ℝ) : 0 ≤ score t q r y v := by
  simpa [bid,boostK,lossK] using bid_le 0 t q r y v

theorem curve_le {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) : Cert.curve t ≤ absoluteMoment t := by
  have hs := sum_le_hasSum (Finset.range 3) (fun k _ =>
    mul_nonneg (show 0 ≤ absCoeff (k+1)-absCoeff k by
      rw [absCoeff,wallis_abs k,mul_add,mul_one,add_sub_cancel_left]
      have := Real.Wallis.W_pos k
      positivity)
      (by rw [pow_mul]; positivity : 0 ≤ t^(2*(k+1)))) (absolute_phase t ht ht')
  norm_num [Finset.sum_range_succ, absCoeff] at hs
  have hp : (6366 : ℝ)/10000 ≤ 2/Real.pi :=
    (le_div_iff₀ Real.pi_pos).mpr (by linarith [Real.pi_lt_d20])
  unfold Cert.curve
  linarith only [hs,mul_le_mul_of_nonneg_right hp
    (by positivity : 0 ≤ 1+t^2/3+4*t^4/45+64*t^6/1575)]

end QuantumXY.Refined
