import QuantumXY.Covariance

/-! The covariance and ZZ-Schur refinement. The endpoint charge is reduced by
both the vector-SDP Schur tangent on -⟨ZZ⟩ and the component of the spin
variance detected by the incident ZZ correlation. -/
noncomputable section
namespace QuantumXY.Refined

def c : ℝ := 735/10000
def L : ℝ := 798/1000
def γ : ℝ := 74011/100000
def J : ℝ := 4*(1-c)
def ρ : ℝ := 600/1000
def δ : ℝ := 135/1000
def θ : ℝ := 1-δ
def α : ℝ := 9349/10000
def h0 : ℝ := 156/1000
def t0 : ℝ := 156/1000
def t1 : ℝ := -156/1000

def tau (y : ℝ) : ℝ := t0 + t1*y
def zzCost (y : ℝ) : ℝ := (h0*y + tau y)^2 + h0^2*y
def zeta (y : ℝ) : ℝ := h0^2/2 + h0*tau y/(1+y)
/-- Capping the signed moment at the input correlation bounds the surplus
by (1-α)(1+t), even for nearly antipodal inputs. -/
def excess (F : ℝ → ℝ) (t : ℝ) : ℝ := 1 + min (F t) t - α*(1+t)

lemma excess_nonneg {F : ℝ → ℝ} (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    0 ≤ excess F t := by
  have h := QuantumXY.excess_nonneg hf ht ht'
  unfold QuantumXY.excess QuantumXY.α at h
  unfold excess α
  rcases le_total (F t) t with he | he
  · rw [min_eq_left he]
    linarith only [h, ht]
  · rw [min_eq_right he]
    linarith only [ht]

theorem zeta_bounds {y : ℝ} (hy0 : 0 ≤ y) (hy1 : y ≤ 1) :
    0 ≤ zeta y ∧ zeta y ≤ c/2 := by
  have hp : 0 < 1+y := by linarith
  constructor
  · apply le_of_mul_le_mul_right _ hp
    unfold zeta tau h0 t0 t1
    rw [zero_mul, add_mul, div_mul_cancel₀ _ hp.ne']
    linarith
  · apply le_of_mul_le_mul_right _ hp
    unfold zeta tau h0 t0 t1 c
    rw [add_mul, div_mul_cancel₀ _ hp.ne']
    linarith

def P (y : ℝ) : ℝ := (1-c)*α*(1+y)^2-zzCost y-γ*(1+y)-L*y
def B (y : ℝ) : ℝ := (2*γ-2*c)*(1+y)-L*(1-y)
def K (y : ℝ) : ℝ := max (1/4) ((B y)^2/(4*P y)-L)
def center (y : ℝ) : ℝ := B y/(2*(L+K y))

lemma P_pos (y : ℝ) (hy : 0 ≤ y) : 0 < P y := by
  unfold P zzCost tau c α h0 t0 t1 γ L
  linarith only [hy, sq_nonneg y]

lemma K_pos (y : ℝ) : 0 < K y :=
  lt_of_lt_of_le (by norm_num : (0 : ℝ) < 1/4) (le_max_left _ _)

lemma K_upper (y : ℝ) (hy : 0 ≤ y) : K y ≤ L := by
  have hp := P_pos y hy
  refine max_le (by norm_num [L]) (sub_le_iff_le_add.mpr ((div_le_iff₀ (by positivity)).mpr ?_))
  unfold B P zzCost tau c α h0 t0 t1 γ L
  linarith only [sq_nonneg (y-606/1000), sq_nonneg (y-605/1000)]

theorem square (y s : ℝ) (hy : 0 ≤ y) :
    (L+K y)*(s-center y)^2 ≤ (L+K y)*s^2-B y*s+P y := by
  have hp := P_pos y hy
  have hk : 0 < L+K y := add_pos (by norm_num [L]) (K_pos y)
  have h := (div_le_iff₀ (by positivity : 0 < 4*P y)).mp (sub_le_iff_le_add.mp
    (show (B y)^2/(4*P y)-L ≤ K y from le_max_right _ _))
  have hc : 2*(L+K y)*center y = B y := mul_div_cancel₀ _ (by positivity : 2*(L+K y) ≠ 0)
  rw [← hc] at h ⊢
  apply le_of_mul_le_mul_left _ hk
  linarith only [h]

/-- Covariance and the vertex square together control the deviation at
the center. This argument includes z = ±1 without a division by 1-z². -/
lemma move_center {s z q x V t : ℝ} (hv : 0 ≤ V) (hz : z^2 ≤ 1)
    (hc : 4*(s*z-q*x)^2 ≤ (1-z^2)*V) :
    4*(t*z-q*x)^2 ≤ V+4*(s-t)^2 := by
  rcases hv.eq_or_lt with h | h
  · have hh : s*z-q*x = 0 := by
      rw [← h, mul_zero] at hc
      nlinarith
    rw [← h, show t*z-q*x = (t-s)*z by linarith only [hh]]
    linarith only [mul_le_mul_of_nonneg_left hz (sq_nonneg (t-s))]
  have hm : 4*(s*z-q*x)^2+z^2*V ≤ V := by linarith only [hc]
  apply le_of_mul_le_mul_left _ h
  linarith only [sq_nonneg (4*(s*z-q*x)*(s-t)+z*V),
    mul_le_mul_of_nonneg_right hm (show 0 ≤ V+4*(s-t)^2 by positivity)]

def penalty (y q x z : ℝ) : ℝ := 4*K y/(1+y)*(center y*z-q*x)^2

/-- Single incident edge version of the refined vertex inequality. -/
theorem vertex {y s b T z q x : ℝ} (hy : 0 ≤ y)
    (hgram : s^2 ≤ b) (hvar : 4*s^2 ≤ 2*b + 2*T) (hz : z^2 ≤ 1)
    (hcov : 4*(s*z-q*x)^2 ≤ (1-z^2)*(2*b+2*T-4*s^2)) :
    γ*(1+2*s) + penalty y q x z/2 ≤
      (1-c)*α*(1+y) - zzCost y/(1+y) + 2*c*s + L*residual y s b - L*(y-s) + K y/(1+y)*T := by
  have hm := move_center (t := center y) (sub_nonneg.mpr hvar) hz hcov
  have ht := mul_le_mul_of_nonneg_left hm (K_pos y).le
  have hl := sub_nonneg.mpr (K_upper y hy)
  have hp : 0 < 1+y := by linarith
  have hh := square y s hy
  unfold B P at hh
  unfold penalty residual
  field_simp
  linarith only [hh, ht, mul_nonneg hl (sq_nonneg (s-center y)),
    mul_nonneg hl (sub_nonneg.mpr hgram)]

end QuantumXY.Refined
