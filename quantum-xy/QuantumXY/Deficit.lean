import QuantumXY.Refined

/-! An upper bound for the edge deficit, independent of the input quantum
state. Only the two nonnegative tangent multipliers and the lower bound on
the matching score need be chosen. -/
noncomputable section
namespace QuantumXY.Refined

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
def slope (y q : ℝ) : ℝ := center y+q/2
def fee (y q f : ℝ) : ℝ := q*f/2+f^2/(4*scale y)

lemma scale_pos {y : ℝ} (hy : 0 ≤ y) : 0 < scale y := by
  have := K_pos y
  unfold scale
  positivity

lemma fee_nonneg {y q f : ℝ} (hy : 0 ≤ y) (hq : 0 ≤ q) (hf : 0 ≤ f) : 0 ≤ fee y q f := by
  have := scale_pos hy
  unfold fee
  positivity

/-- Linear minorant of the covariance saving at one orientation of an edge. -/
theorem tangent {y q f x z : ℝ} (hy : 0 ≤ y) (hq : 0 ≤ q) (hf : 0 ≤ f)
    (hb : 2*x ≤ 1+z) :
    f*slope y q*z - f*q*singlet x z - fee y q f ≤ penalty y q x z := by
  have hp := scale_pos hy
  have h : f*(center y*z-q*x)-f^2/(4*scale y) ≤ penalty y q x z := by
    change _ ≤ scale y*(center y*z-q*x)^2
    field_simp
    linarith only [sq_nonneg (2*scale y*(center y*z-q*x)-f)]
  unfold fee slope
  linarith only [h, mul_le_mul_of_nonneg_left (singlet_bounds hb).2.2 (mul_nonneg hf hq)]

def race (q r : ℝ) : ℝ := q*r/(q+r-q*r)

/-- Pointwise upper bound for the unpaid part after optimizing over all
admissible ZZ and singlet values. No state observables occur on the right. -/
def deficit (y v q r W S f g : ℝ) : ℝ :=
  max 0 (max 0 (price y q+price v r-4*c-f*slope y q-g*slope v r+
      max 0 (f*q+g*r-S)) + fee y q f + fee v r g - W)

theorem edge {y v q r x z W S f g : ℝ}
    (hy : 0 ≤ y) (hv : 0 ≤ v) (hq : 0 ≤ q) (hr : 0 ≤ r)
    (hf : 0 ≤ f) (hg : 0 ≤ g) (hW : 0 ≤ W)
    (hb : 2*x ≤ 1+z) (hz : z ≤ 1) :
    (price y q + price v r)*z - penalty y q x z - penalty v r x z ≤
      4*c*max z 0 + W + S*singlet x z + deficit y v q r W S f g := by
  have hs := singlet_bounds hb
  rcases le_total z 0 with h | h
  · have hn : singlet x z = 0 := le_antisymm (hs.2.1.trans (max_le h le_rfl)) hs.1
    rw [hn, max_eq_right h]
    have hp : 0 ≤ price y q + price v r := by
      have hk := K_pos y
      have hk' := K_pos v
      unfold price
      positivity
    have hu : 0 ≤ penalty y q x z := mul_nonneg (scale_pos hy).le (sq_nonneg _)
    have hw : 0 ≤ penalty v r x z := mul_nonneg (scale_pos hv).le (sq_nonneg _)
    have hd : 0 ≤ deficit y v q r W S f g := le_max_left _ _
    linarith only [hu, hw, hd, hW, mul_nonpos_of_nonneg_of_nonpos hp h]
  rw [max_eq_left h]
  have hl := hs.2.1
  rw [max_eq_left h] at hl
  let d := f*q+g*r-S
  let b := price y q+price v r-4*c-f*slope y q-g*slope v r+max 0 d
  have hd : d*singlet x z ≤ max 0 d*z :=
    mul_le_mul (le_max_right _ _) hl hs.1 (le_max_left _ _)
  have hc : b*z ≤ max 0 b :=
    (mul_le_mul_of_nonneg_right (le_max_right _ _) h).trans (mul_le_of_le_one_right
      (le_max_left _ _) hz)
  have hδ : max 0 b + fee y q f + fee v r g - W ≤ deficit y v q r W S f g :=
    le_max_right _ _
  unfold b d at hc hδ
  unfold d at hd
  linarith only [hc, hd, hδ, tangent hy hq hf hb, tangent hv hr hg hb]

end QuantumXY.Refined
