-- Grothe/Lower/JointCharge.lean
import Grothe.Lower.Rows

/-!
# Two charges for the mixed witness

Here t is the linear norm, u the remote cubic norm, z the real visible
cubic coefficient, and x,y the two real quintic coefficients of the
difference. All remaining quantities are squared norms. The common
row expression is independent of the mixture and of the choice of charge.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint

structure Point where
  t : ℝ
  u : ℝ
  z : ℝ
  x : ℝ
  y : ℝ
  q : ℝ
  p : ℝ
  s : ℝ
  mass : ℝ
  sh : ℝ
  sk : ℝ

noncomputable def Point.directions (v : Point) := v.x^2 + v.y^2

structure Feasible (v : Point) : Prop where
  linear : 0 ≤ v.p
  visible : v.z^2 ≤ 2*v.q
  sum : v.sh ≤ 1 - v.mass - v.t^2 - v.q
  diff : v.directions ≤ v.sk
  bessel : v.directions ≤ v.mass - v.s
  clipped : 119/100*v.s - 8433/100000 ≤ v.mass

def rate (l : ℚ) : ℚ := (1-l)*(7564/10000) + l*(4/5)
def fifth (l : ℚ) : ℚ := l*(1364/10000)
def C : ℚ := 94/1953

noncomputable def Point.value (v : Point) (l : ℚ) : ℝ :=
  v.t^2 - rate l*v.q - v.p + rate l*v.s + fifth l*(v.sh-v.sk)

noncomputable def Point.cost (v : Point) : ℝ := ε*v.s - v.p - C*v.mass

def slope (clip : Bool) : ℚ := if clip then 119/100 else 1
def spent (clip : Bool) : ℚ := if clip then 8433/100000 else 0
def retained (clip : Bool) : ℚ := if clip then 0 else 1

def factor (l : ℚ) (clip : Bool) : ℚ :=
  (rate l - slope clip * fifth l) / (ε - slope clip * C)

def delta (l : ℚ) (clip : Bool) : ℚ := fifth l - factor l clip * C

def reserve (l : ℚ) (clip : Bool) : ℚ :=
  (fifth l + delta l clip * retained clip) / factor l clip

def fee (l : ℚ) (clip : Bool) : ℚ := delta l clip * spent clip

def chargeOK (l : ℚ) (b : Bool) : Bool :=
  decide (0 < factor l b ∧ factor l b ≤ 1 ∧ 0 ≤ delta l b ∧
    0 ≤ fifth l ∧ fifth l ≤ 1 ∧ 0 < rate l + fifth l ∧
    rate l - factor l b * ε = slope b * delta l b ∧
    factor l b * reserve l b = fifth l + delta l b * retained b)

theorem charge_facts {l : ℚ} {b : Bool} (h : chargeOK l b = true) :
    0 < (factor l b : ℝ) ∧ (factor l b : ℝ) ≤ 1 ∧ 0 ≤ (delta l b : ℝ) ∧
    0 ≤ (fifth l : ℝ) ∧ (fifth l : ℝ) ≤ 1 ∧ 0 < (rate l : ℝ) + fifth l ∧
    (rate l : ℝ) - factor l b * ε = (slope b : ℝ) * delta l b ∧
    (factor l b : ℝ) * reserve l b = fifth l + (delta l b : ℝ) * retained b := by
  simp only [chargeOK, decide_eq_true_eq] at h
  exact_mod_cast h

/-- Only the Bessel charge retains the additional two-direction penalty. -/
theorem Feasible.charge {v : Point} (hv : Feasible v) {l : ℚ} {b : Bool}
    (h : chargeOK l b = true) :
    v.value l ≤ fifth l + (fee l b : ℝ) + (1 - (fifth l : ℝ))*v.t^2 -
      ((rate l : ℝ) + fifth l)*v.q + factor l b * (v.cost - reserve l b * v.directions) := by
  obtain ⟨_,hA,hd,hj,_,_,he,hr⟩ := charge_facts h
  have hc : slope b*v.s - v.mass + retained b*v.directions ≤ (spent b : ℝ) := by
    cases b
    · norm_num [slope, spent, retained]
      linarith only [hv.bessel]
    · norm_num [slope, spent, retained]
      linarith only [hv.clipped]
  have hδ : (delta l b : ℝ) = fifth l - (factor l b : ℝ)*C := by
    simp only [delta, Rat.cast_sub, Rat.cast_mul]
  unfold Point.value Point.cost fee
  rw [Rat.cast_mul]
  linear_combination
    (fifth l : ℝ) * hv.sum + (fifth l : ℝ) * hv.diff + (delta l b : ℝ) * hc +
      (1 - (factor l b : ℝ)) * hv.linear + v.s * he + v.directions * hr + v.mass * hδ

end Grothe.Lower.Joint
