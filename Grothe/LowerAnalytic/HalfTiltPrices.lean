import Grothe.LowerAnalytic.HalfTiltProfiles

/-!
# Scalar prices for the eight upper profile bands

The benchmark `B v` is the sum of the two expected moduli before dilation.
Three Rice samples bound `B v - (m/ε) v` on the half-line. The kernel checks
each resulting intercept including the cost of the linear correction.

Agent-ID: codex-4db8, #1245, #1260.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- Dilation of the visible profile. -/
def Band.scale (b : Band) : ℚ :=
  if b.lo < 21/25 then 1 else b.b / (-2 * (8456/10000))

def Band.baseLinear (b : Band) : ℚ :=
  if b.lo < 83/100 then 8129036/10000000
  else if b.lo < 21/25 then 8305981/10000000 else 8456/10000

def Band.baseCubic (b : Band) : ℚ :=
  if b.lo < 83/100 then 1346442/10000000
  else if b.lo < 21/25 then 1395547/10000000 else 1432/10000

/-- Upper bound on the remote energy before dilation. -/
def Band.energy (b : Band) : ℚ := if b.lo < 83/100 then 98/1000 else 64/1000

/-- Price per unit of cubic energy in the undilated comparison. -/
def Band.price (b : Band) : ℚ := if b.lo < 21/25 then 1000/752 else 10000/7564

/-- Centre of the three samples and a bound for the whole priced integral. -/
structure RicePeak where
  x : ℚ
  value : ℚ

private def enclosure (x value : ℚ) : RicePeak :=
  ⟨x, value / 10^45⟩

/-- Each proposed bound is checked at the centre and its two neighbours.
The scale and witness coefficient are chosen to preserve the sample prices. -/
def Band.peak (b : Band) : RicePeak :=
  if b.lo < 83/100 then
    enclosure (5299929/100000000) 1325094549881375948321186511678338319224504521
  else if b.lo < 21/25 then
    enclosure (445697/10000000) 1351081974509818382140029134308061432554801031
  else if b.lo < 84713273/100000000 then
    enclosure (497357/12500000) 1373905322057837102432406070772524325463362687
  else if b.lo < 84944093/100000000 then
    enclosure (351939/10000000) 1373504798715165106912724391536145585572091608
  else if b.lo < 85054671/100000000 then
    enclosure (3407097/100000000) 1373412347159892792299445129876990215732553770
  else if b.lo < 8520237/10000000 then
    enclosure (3295817/100000000) 1373323543708689968679060385337368153670435563
  else if b.lo < 1717/2000 then
    enclosure (604401/20000000) 1373113525548644864181990605883150075265245171
  else
    enclosure (1938171/100000000) 1372425390382079059082452923022173337753210331

/-- The uniform estimate holds for every nonnegative variance. -/
def PeakEstimate (b : Band) (B : ℝ → ℝ) : Prop :=
  ∀ v : ℝ, 0 ≤ v → B v - (b.scale : ℝ)/(94/125)*v ≤ b.peak.value

private def Band.priceOK (b : Band) : Prop :=
  0 < b.scale ∧ 0 < b.energy ∧ b.limit = b.scale^2 * b.energy ∧
  315/1000 * max (b.scale - 1) 0 ≤ b.scale/(94/125) - b.price ∧
  b.scale * b.peak.value + 2*(b.scale*b.baseCubic)^2/(94/125) ≤ b.c

private instance (b : Band) : Decidable b.priceOK := by unfold Band.priceOK; infer_instance

private theorem prices_checked : bands.all (fun b => decide b.priceOK) = true := by
  decide +kernel

variable {b : Band}

private theorem price_ok (hb : b ∈ bands) : b.priceOK :=
  of_decide_eq_true (List.all_eq_true.mp prices_checked b hb)

theorem scale_pos (hb : b ∈ bands) : 0 < (b.scale : ℝ) := by
  exact_mod_cast (price_ok hb).1

theorem energy_pos (hb : b ∈ bands) : 0 < (b.energy : ℝ) := by
  exact_mod_cast (price_ok hb).2.1

theorem limit_eq_scale (hb : b ∈ bands) :
    (b.limit : ℝ) = (b.scale : ℝ)^2 * b.energy := by
  simp only [(price_ok hb).2.2.1, Rat.cast_mul, Rat.cast_pow]

theorem scale_price (hb : b ∈ bands) :
    0.315 * max ((b.scale : ℝ) - 1) 0 ≤ (b.scale : ℝ)/(94/125) - b.price := by
  have h := Rat.cast_le (K := ℝ) |>.mpr (price_ok hb).2.2.2.1
  norm_num at h ⊢
  exact h

/-- Add the cost of the scaled cubic to the uniform Rice price. -/
theorem profile_price {B : ℝ → ℝ} {v : ℝ}
    (hb : b ∈ bands) (h : PeakEstimate b B) (hv : 0 ≤ v) :
    (b.scale : ℝ) * (B v - (b.scale : ℝ)/(94/125)*v) +
      2*((b.scale : ℝ)*b.baseCubic)^2/(94/125) ≤ b.c := by
  have hc := Rat.cast_le (K := ℝ) |>.mpr (price_ok hb).2.2.2.2
  push_cast at hc
  exact (add_le_add_left (mul_le_mul_of_nonneg_left (h v hv) (scale_pos hb).le) _).trans hc

end Grothe.LowerAnalytic.HalfTilt
