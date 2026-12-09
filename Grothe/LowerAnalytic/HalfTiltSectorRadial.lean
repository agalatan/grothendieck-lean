import Grothe.LowerAnalytic.CapTables

/-!
# Two more radial Gaussian moments

One integration by parts reduces degrees 17 and 18 to entries in the cap
tables. The tail recurrence already works for every nonnegative degree.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Real GrotheKernel

theorem radI_rec (a b : ℝ) (p : ℕ) :
    radI a b (p+2) = a^(p+2)*exp (-a^2) - b^(p+2)*exp (-b^2) +
      ((p : ℝ)+2)/2*radI a b p := by
  have hh (k : ℕ) : IntervalIntegrable (fun r : ℝ ↦ 2*r^(k+1)*exp (-r^2)) volume a b :=
    Continuous.intervalIntegrable (by fun_prop) a b
  have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := a) (b := b)
    (f := fun r : ℝ ↦ -(r^(p+2)*exp (-r^2)))
    (f' := fun r : ℝ ↦ 2*r^(p+2+1)*exp (-r^2) - ((p : ℝ)+2)/2*(2*r^(p+1)*exp (-r^2)))
    (fun r _ ↦ by
      have he := (hasDerivAt_pow 2 r).neg.exp
      convert ((hasDerivAt_pow (p+1+1) r).mul he).neg using 1
      simp only [Nat.add_sub_cancel, Nat.reduceSub, Pi.neg_apply]
      push_cast
      ring)
    ((hh (p+2)).sub ((hh p).const_mul _))
  rw [intervalIntegral.integral_sub (hh (p+2)) ((hh p).const_mul _),
    intervalIntegral.integral_const_mul] at h
  unfold radI
  linarith only [h]

/-- Use one step of the recurrence, with the supplied enclosure of degree `p`. -/
def raiseRadial (a b : ℚ) (p : ℕ) (I : ℚ × ℚ) : ℚ × ℚ :=
  let L := CapTab.expNegEnc (a^2)
  let H := CapTab.expNegEnc (b^2)
  (a^(p+2)*L.1 - b^(p+2)*H.2 + ((p : ℚ)+2)/2*I.1,
   a^(p+2)*L.2 - b^(p+2)*H.1 + ((p : ℚ)+2)/2*I.2)

private theorem exp_bounds {r : ℚ} (hr : 0 ≤ r) (hr' : r ≤ 16) :
    ((CapTab.expNegEnc (r^2)).1 : ℝ) ≤ exp (-(r : ℝ)^2) ∧
      exp (-(r : ℝ)^2) ≤ (CapTab.expNegEnc (r^2)).2 := by
  have h := CapTab.expNegEnc_sound (sq_nonneg r) (by nlinarith)
  rw [Rat.cast_pow] at h
  exact ⟨h.1, h.2.1⟩

theorem raiseRadial_sound {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 8) (p : ℕ)
    {I : ℚ × ℚ} (h : (I.1 : ℝ) ≤ radI a b p ∧ radI a b p ≤ I.2) :
    ((raiseRadial a b p I).1 : ℝ) ≤ radI a b (p+2) ∧
      radI a b (p+2) ≤ (raiseRadial a b p I).2 := by
  have hL := exp_bounds ha (by linarith)
  have hH := exp_bounds (ha.trans hab) (by linarith)
  have ha' : 0 ≤ (a : ℝ) := by exact_mod_cast ha
  have hb' : 0 ≤ (b : ℝ) := by exact_mod_cast ha.trans hab
  rw [radI_rec]
  simp only [raiseRadial]
  push_cast
  constructor
  · exact add_le_add (sub_le_sub (mul_le_mul_of_nonneg_left hL.1 (by positivity))
      (mul_le_mul_of_nonneg_left hH.2 (by positivity))) (mul_le_mul_of_nonneg_left h.1 (by positivity))
  · exact add_le_add (sub_le_sub (mul_le_mul_of_nonneg_left hL.2 (by positivity))
      (mul_le_mul_of_nonneg_left hH.1 (by positivity))) (mul_le_mul_of_nonneg_left h.2 (by positivity))

def radialEnc (a b : ℚ) (p : ℕ) : ℚ × ℚ :=
  if p ≤ 16 then radEnc a b p else raiseRadial a b (p-2) (radEnc a b (p-2))

theorem radialEnc_sound {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 8)
    {p : ℕ} (hp : p ≤ 18) :
    ((radialEnc a b p).1 : ℝ) ≤ radI a b p ∧ radI a b p ≤ (radialEnc a b p).2 := by
  unfold radialEnc
  split_ifs with h
  · exact radEnc_sound ha hab hb h
  · have hh := raiseRadial_sound ha hab hb (p-2) (radEnc_sound ha hab hb (by omega))
    rwa [Nat.sub_add_cancel (by omega : 2 ≤ p)] at hh

theorem tailEnc_any {R : ℚ} (hR : 1 ≤ R) (hR' : R ≤ 16) (p : ℕ) :
    ((tailEnc R p).1 : ℝ) ≤ tailI R p ∧ tailI R p ≤ (tailEnc R p).2 := by
  have h := exp_bounds (by linarith : 0 ≤ R) hR'
  obtain ⟨-, -, hlo, hhi⟩ := CapTab.tailPair_sound (by linarith : 0 < R) h.1 h.2 p
  exact ⟨CapTab.rdDown_le_real CapTab.prec hlo, CapTab.le_rdUp_real CapTab.prec hhi⟩

end Grothe.LowerAnalytic.HalfTilt.Sector
