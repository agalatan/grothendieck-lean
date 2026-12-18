import QuantumXY.Variance

/-! Parameters, vertex square and edge coefficients for the triplet comparison. -/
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

/-- The nonnegative contribution of an edge to the matching constraint. -/
def singlet (x z : ℝ) : ℝ := max 0 ((2*x+z-1)/2)

lemma singlet_bounds {x z : ℝ} (hb : 2*x ≤ 1+z) :
    0 ≤ singlet x z ∧ singlet x z ≤ max z 0 ∧ x ≤ (1-z)/2 + singlet x z := by
  unfold singlet
  have hr := le_max_right (0 : ℝ) ((2*x+z-1)/2)
  exact ⟨le_max_left _ _, max_le (le_max_right _ _) ((by linarith : (2*x+z-1)/2 ≤ z).trans
    (le_max_left _ _)), by linarith⟩

def price (y q : ℝ) : ℝ := 2*K y/(1+y)*q
def scale (y : ℝ) : ℝ := 4*K y/(1+y)

lemma scale_pos {y : ℝ} (hy : 0 ≤ y) : 0 < scale y := by
  have := K_pos y
  unfold scale
  positivity

def race (q r : ℝ) : ℝ := q*r/(q+r-q*r)

end QuantumXY.Refined
