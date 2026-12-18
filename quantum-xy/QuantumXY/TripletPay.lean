import QuantumXY.TripletTest
import QuantumXY.CertUnits

/-! Natural-number tests for supporting planes at the three corners of the
triangle 0 ≤ ω ≤ z ≤ 1. Each endpoint can use its own signed shift and
projection weight. -/
namespace QuantumXY.Refined.Cert

/-- u ≤ q ≤ a, d ≤ scale, x ≤ center ≤ X. The shift is (f−n)/U. -/
structure Tile where
  u : ℕ
  a : ℕ
  d : ℕ
  x : ℕ
  X : ℕ
  f : ℕ
  n : ℕ
  l : ℕ

namespace Tile

def pos (b : Tile) := 2*b.d*b.f*b.x
def neg (b : Tile) := 2*b.d*b.n*b.X
def cost (b : Tile) := b.d*(b.f*b.f+b.n*b.n)
def up (b : Tile) := b.d*b.f*b.a
def dn (b : Tile) := b.d*b.n*b.u
def least (b : Tile) := b.d*b.f*b.u
def most (b : Tile) := b.d*b.n*b.a
def bonus (b : Tile) := b.d*b.l*(b.u+b.x+b.n-b.f)^2/(2*U)

/-- At the middle corner, use the upper transition endpoint when the
projection coefficient increases no faster than the edge price. -/
def capBonus (b : Tile) :=
  let e := b.a+b.x+b.n-b.f
  if 2*b.l*e ≤ U*U then b.d*b.l*e^2/(2*U) else b.bonus

def risk (b : Tile) := 1+b.d*b.l*(U-b.u)^2/(4*(U-b.l))

end Tile

def clearsBox (b g : Tile) (D W S Z : ℕ) : Bool :=
  decide (b.l < U) && decide (g.l < U) &&
  decide (2*(b.most+g.most) ≤ 2*(b.least+g.least)+b.bonus+g.bonus) &&
  decide (b.up+g.up+b.cost+g.cost+b.risk+g.risk ≤ (W+Z)*U+b.dn+g.dn) &&
  decide (D*U+b.neg+g.neg+b.cost+g.cost ≤ W*U+b.pos+g.pos+b.capBonus+g.capBonus) &&
  decide (D*U+b.neg+g.neg+b.cost+g.cost+2*(b.up+g.up) ≤
    (W+S)*U+b.pos+g.pos+2*(b.dn+g.dn))

noncomputable section

def val3 (n : ℕ) : ℝ := (n : ℝ)/1000000000000000000

structure Fits (b : Tile) (y q : ℝ) : Prop where
  lo : val b.u ≤ q
  hi : q ≤ val b.a
  d : val b.d ≤ scale y
  x : val b.x ≤ center y
  X : center y ≤ val b.X
  one : q ≤ 1
  hy : 0 ≤ y

def Tile.bill (b : Tile) (q : ℝ) : ℝ := 2*(val b.f-val b.n)*val b.d*q

def Tile.projected (b : Tile) (y q : ℝ) : ℝ :=
  val b.d*val b.l*(q+center y-(val b.f-val b.n))^2/2

def ProjectRow (b : Tile) (y q x z V : ℝ) : Prop :=
  val3 b.cost + b.bill q*x + val3 b.neg*z + val3 b.risk*(1-z) + scale y*V ≥
    val3 b.pos*z + b.projected y q*((1+z-2*x)/2)

private lemma lambda_lt {l : ℕ} (hl : l < U) : val l < 1 := by
  rw [val_eq, div_lt_iff₀ (by norm_num), one_mul]
  change l < 1000000 at hl
  exact_mod_cast hl

private lemma bonus_floor (d l x : ℕ) :
    val3 (d*l*x^2/(2*U)) ≤ val d*val l*(val x)^2/2 := by
  have h := (Nat.cast_le (α := ℝ)).mpr (Nat.div_mul_le_self (d*l*x^2) (2*U))
  simp only [val3, val_eq, U] at h ⊢
  push_cast at h ⊢
  linarith only [h]

private lemma round_up (n d : ℕ) (hd : 0 < d) : n ≤ (1+n/d)*d := by
  have hm := Nat.mod_lt n hd
  have hs := Nat.div_add_mod n d
  rw [add_mul, one_mul, mul_comm (n/d)]
  omega

private lemma risk_ceil (d l x : ℕ) (hl : l < U) :
    val d*(val l/(1-val l))*(val x)^2/4 ≤ val3 (1+d*l*x^2/(4*(U-l))) := by
  have hp := sub_pos.mpr (lambda_lt hl)
  have hc := (Nat.cast_le (α := ℝ)).mpr
    (round_up (d*l*x^2) (4*(U-l)) (by have := Nat.sub_pos_of_lt hl; positivity))
  simp only [Nat.cast_mul, Nat.cast_sub hl.le] at hc
  apply le_of_mul_le_mul_right _ hp
  rw [div_mul_eq_mul_div, mul_assoc (val d * _), mul_comm ((val x)^2),
    ← mul_assoc, mul_assoc (val d), div_mul_cancel₀ _ hp.ne']
  simp only [val_eq, val3, U] at hc ⊢
  push_cast at hc ⊢
  linarith only [hc]

lemma Fits.bonus_le {b : Tile} {y q : ℝ} (hb : Fits b y q) :
    val3 b.bonus ≤ b.projected y q := by
  unfold Tile.projected
  refine (bonus_floor b.d b.l _).trans (div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left ?_ (mul_nonneg (val_nonneg _) (val_nonneg _))) (by norm_num))
  by_cases hf : b.f ≤ b.u+b.x+b.n
  · apply pow_le_pow_left₀ (val_nonneg _) _ 2
    have hu := hb.lo
    have hx := hb.x
    simp only [val_eq] at hu hx ⊢
    rw [Nat.cast_sub hf, Nat.cast_add, Nat.cast_add]
    linarith only [hu, hx]
  rw [Nat.sub_eq_zero_of_le (le_of_not_ge hf), val_zero]
  simpa using sq_nonneg (q+center y-(val b.f-val b.n))

private lemma Fits.price_gap {b : Tile} {y q : ℝ} (hb : Fits b y q) :
    val b.d*(val b.a-q)/2 ≤ price y (val b.a) - price y q := by
  calc
    _ ≤ scale y*(val b.a-q)/2 := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_right hb.d (sub_nonneg.mpr hb.hi)) (by norm_num)
    _ = _ := by unfold scale price; ring

lemma Fits.price_mono {b : Tile} {y q : ℝ} (hb : Fits b y q) :
    price y q ≤ price y (val b.a) := by
  apply sub_nonneg.mp
  exact le_trans (div_nonneg (mul_nonneg (val_nonneg _) (sub_nonneg.mpr hb.hi))
    (by norm_num)) hb.price_gap

private lemma capped_square {d l e t g : ℝ} (hd : 0 ≤ d) (hl : 0 ≤ l)
    (he : 0 ≤ e) (hg : 0 ≤ g) (hs : 2*l*e ≤ 1) (ht : e ≤ t+g) :
    d*l*e^2/2 ≤ d*l*t^2/2+d*g/2 := by
  have h : l*e^2 ≤ l*t^2+g := by
    linarith only [mul_le_mul_of_nonneg_right hs hg,
      mul_le_mul_of_nonneg_left ht (show 0 ≤ 2*l*e by positivity),
      mul_nonneg hl (sq_nonneg (e-t))]
  linarith only [mul_le_mul_of_nonneg_left h hd]

/-- At the upper endpoint the potential overestimate of the projected
term is absorbed by the change in price. -/
lemma Fits.capBonus_le {b : Tile} {y q : ℝ} (hb : Fits b y q) :
    val3 b.capBonus ≤ b.projected y q + (price y (val b.a) - price y q) := by
  simp only [Tile.capBonus]
  split
  · rename_i h
    have hs : 2*val b.l*val (b.a+b.x+b.n-b.f) ≤ 1 := by
      have hc := (Nat.cast_le (α := ℝ)).mpr h
      simp only [Nat.cast_mul, Nat.cast_ofNat] at hc
      norm_num [val_eq, U] at hc ⊢
      linarith only [hc]
    refine (bonus_floor b.d b.l _).trans ?_
    unfold Tile.projected
    by_cases hf : b.f ≤ b.a+b.x+b.n
    · refine le_trans (capped_square (val_nonneg _) (val_nonneg _) (val_nonneg _)
        (sub_nonneg.mpr hb.hi) hs ?_) (add_le_add le_rfl hb.price_gap)
      have hx := hb.x
      simp only [val_eq] at hx ⊢
      rw [Nat.cast_sub hf, Nat.cast_add, Nat.cast_add]
      linarith only [hx]
    rw [Nat.sub_eq_zero_of_le (le_of_not_ge hf), val_zero]
    have hd := val_nonneg b.d
    have hl := val_nonneg b.l
    have hp := sub_nonneg.mpr hb.price_mono
    rw [zero_pow (by decide : (2 : ℕ) ≠ 0), mul_zero, zero_div]
    exact add_nonneg (by positivity) hp
  · exact hb.bonus_le.trans (le_add_of_nonneg_right (sub_nonneg.mpr hb.price_mono))

private lemma Fits.risk_ge {b : Tile} {y q : ℝ} (hb : Fits b y q) (hl : b.l < U) :
    val b.d*(val b.l/(1-val b.l))*(1-q)^2/4 ≤ val3 b.risk := by
  have hu : b.u ≤ U := by
    have h := hb.lo.trans hb.one
    rw [val_eq] at h
    change b.u ≤ 1000000
    have hc : (b.u : ℝ) ≤ 1000000 := by linarith only [h]
    exact_mod_cast hc
  have hh : 1-q ≤ val (U-b.u) := by
    have h := hb.lo
    rw [val_eq] at h
    rw [val_eq, Nat.cast_sub hu]
    norm_num [U]
    linarith only [h]
  refine le_trans ?_ (risk_ceil b.d b.l _ hl)
  exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (sub_nonneg.mpr hb.one) hh 2)
    (mul_nonneg (val_nonneg _) (div_nonneg (val_nonneg _) (sub_pos.mpr (lambda_lt hl)).le)))
    (by norm_num)

private lemma Fits.shift_le {b : Tile} {y q : ℝ} (hb : Fits b y q) :
    val3 b.pos - val3 b.neg ≤ 2*(val b.f-val b.n)*val b.d*center y := by
  have hp := mul_le_mul_of_nonneg_left hb.x (mul_nonneg (val_nonneg b.d) (val_nonneg b.f))
  have hn := mul_le_mul_of_nonneg_left hb.X (mul_nonneg (val_nonneg b.d) (val_nonneg b.n))
  simp only [Tile.pos, Tile.neg, val3, val_eq] at hp hn ⊢
  push_cast
  linarith only [hp, hn]

private lemma Tile.cost_ge (b : Tile) :
    val b.d*(val b.f-val b.n)^2 ≤ val3 b.cost := by
  have hh := mul_nonneg (val_nonneg b.d) (mul_nonneg (val_nonneg b.f) (val_nonneg b.n))
  simp only [Tile.cost, val3, val_eq] at hh ⊢
  push_cast
  linarith only [hh]

private lemma Fits.bill_bounds {b : Tile} {y q : ℝ} (hb : Fits b y q) :
    2*(val3 b.least-val3 b.most) ≤ b.bill q ∧ b.bill q ≤ 2*(val3 b.up-val3 b.dn) := by
  have hp := mul_nonneg (val_nonneg b.d) (val_nonneg b.f)
  have hn := mul_nonneg (val_nonneg b.d) (val_nonneg b.n)
  have h₁ := mul_le_mul_of_nonneg_left hb.lo hp
  have h₂ := mul_le_mul_of_nonneg_left hb.hi hp
  have h₃ := mul_le_mul_of_nonneg_left hb.lo hn
  have h₄ := mul_le_mul_of_nonneg_left hb.hi hn
  simp only [Tile.bill, Tile.least, Tile.most, Tile.up, Tile.dn, val3, val_eq] at h₁ h₂ h₃ h₄ ⊢
  push_cast
  constructor
  · linarith only [h₁, h₄]
  · linarith only [h₂, h₃]

/-- Every tile gives a conservative affine estimate for the projected
variance and encloses the coefficient of the signed XY correlation. -/
theorem Fits.project {b : Tile} {y q x z V : ℝ} (hb : Fits b y q) (hl : b.l < U)
    (hz : 0 ≤ z) (hz1 : z ≤ 1) (_hx : 2*x ≤ 1+z) (hv : Project y q x z V) :
    2*(val3 b.least-val3 b.most) ≤ b.bill q ∧ b.bill q ≤ 2*(val3 b.up-val3 b.dn) ∧
      ProjectRow b y q x z V := by
  refine ⟨hb.bill_bounds.1, hb.bill_bounds.2, ?_⟩
  have hV : 0 ≤ V := by simpa using hv 0 0 le_rfl zero_lt_one
  have hp := (mul_le_mul_of_nonneg_left
    (hv (val b.f-val b.n) (val b.l) (val_nonneg _) (lambda_lt hl)) (val_nonneg b.d)).trans
    (mul_le_mul_of_nonneg_right hb.d hV)
  have hs := mul_le_mul_of_nonneg_right hb.shift_le hz
  have hr := mul_le_mul_of_nonneg_right (hb.risk_ge hl) (sub_nonneg.mpr hz1)
  unfold ProjectRow Tile.bill Tile.projected
  linarith only [hp, hs, hr, b.cost_ge]

end
end QuantumXY.Refined.Cert
