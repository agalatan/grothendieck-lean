import QuantumXY.Variance

/-! Parameters, vertex square and edge coefficients for the triplet comparison. -/
noncomputable section
namespace QuantumXY.Refined

def c : ℝ := 36/1000
def c0 : ℝ := 1/1000
def L : ℝ := 890/1000
def γ : ℝ := 74501/100000
def J : ℝ := 4*(1-c)
def ρ : ℝ := 416/1000
def δ : ℝ := 135/1000
def θ : ℝ := 1-δ
def α : ℝ := 9349/10000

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

/-- The constant part of the second singlet estimate is collected in P.
Only the first estimate contributes to the coefficient of the local mean. -/
def P (y : ℝ) : ℝ := (1-c)*α*(1+y)^2-(γ-c+c0)*(1+y)-L*y
def B (y : ℝ) : ℝ := (2*γ-2*c0)*(1+y)-L*(1-y)
def center (y : ℝ) : ℝ := B y/(4*L)

/-- The entire remainder of the vertex square, scaled for one endpoint. -/
def credit (y : ℝ) : ℝ := 2*(P y-(B y)^2/(8*L))/(1+y)

theorem credit_eq (y : ℝ) (hy : 0 ≤ y) :
    credit y = 1904688279/8900000000*(1+y) - 822/1000 + L/(1+y) := by
  unfold credit P B c c0 α γ L
  field_simp
  ring

theorem credit_nonneg {y : ℝ} (hy : 0 ≤ y) : 0 ≤ credit y := by
  rw [credit_eq y hy]
  apply le_of_mul_le_mul_right _ (show 0 < 1+y by positivity)
  rw [add_mul, div_mul_cancel₀ _ (by positivity : 1+y ≠ 0)]
  unfold L
  linarith only [sq_nonneg (y-92/100), sq_nonneg (y-921/1000)]

/-- The nonnegative contribution of an edge to the matching constraint. -/
def singlet (x z : ℝ) : ℝ := max 0 ((2*x+z-1)/2)

lemma singlet_bounds {x z : ℝ} (hb : 2*x ≤ 1+z) :
    0 ≤ singlet x z ∧ singlet x z ≤ max z 0 ∧ x ≤ (1-z)/2 + singlet x z := by
  unfold singlet
  have hr := le_max_right (0 : ℝ) ((2*x+z-1)/2)
  exact ⟨le_max_left _ _, max_le (le_max_right _ _) ((by linarith : (2*x+z-1)/2 ≤ z).trans
    (le_max_left _ _)), by linarith⟩

def price (y q : ℝ) : ℝ := 2*L/(1+y)*q
def scale (y : ℝ) : ℝ := 4*L/(1+y)

lemma scale_pos {y : ℝ} (hy : 0 ≤ y) : 0 < scale y := by
  unfold scale L
  positivity

end QuantumXY.Refined
