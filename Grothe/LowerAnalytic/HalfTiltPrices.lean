import Grothe.LowerAnalytic.HalfTiltProfiles

/-!
# Scalar prices for the nine upper profile bands

The benchmark `B v` is the sum of the two expected moduli before dilation.
Three Rice samples bound `B v - (m/ε) v` uniformly. Only the band where
clipping can occur needs a separate endpoint value.
The kernel checks the surcharge for the linear correction and the two
possible costs in each band.

Agent-ID: codex-4db8, #1245, #1260.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- Dilation of the visible profile. -/
def Band.scale (b : Band) : ℚ :=
  if b.lo < 21/25 then 7519/7520 else b.b / (-2 * (8456/10000))

def Band.baseLinear (b : Band) : ℚ :=
  if b.lo < 83/100 then 8129036/10000000
  else if b.lo < 21/25 then 8305981/10000000 else 8456/10000

def Band.baseCubic (b : Band) : ℚ :=
  if b.lo < 83/100 then 1346442/10000000
  else if b.lo < 21/25 then 1395547/10000000 else 1432/10000

/-- Upper bound on the remote energy before dilation. -/
def Band.energy (b : Band) : ℚ := if b.lo < 83/100 then 72/1000 else 64/1000

/-- Price per unit of cubic energy in the undilated comparison. -/
def Band.price (b : Band) : ℚ := if b.lo < 21/25 then 1000/752 else 10000/7564

/-- Centre of the three samples and a bound for the whole priced integral. -/
structure RicePeak where
  x : ℚ
  value : ℚ

private def enclosure (x value : ℚ) : RicePeak :=
  ⟨x, value / 10^45⟩

/-- Each proposed bound is checked at the centre and its two neighbours.
The Row 6 bands use the same three samples. -/
def Band.peak (b : Band) : RicePeak :=
  if b.lo < 83/100 then
    enclosure (5299929/100000000) 1325094549881375948321186511678338319224504521
  else if b.lo < 21/25 then
    enclosure (445697/10000000) 1351081974509818382140029134308061432554801031
  else if b.lo < 847/1000 then
    enclosure (497357/12500000) 1373905322057837102432406070772524325463362687
  else if b.lo < 4247/5000 then
    enclosure (351939/10000000) 1373504798715165106912724391536145585572091608
  else if b.lo < 8505467/10000000 then
    enclosure (3407097/100000000) 1373412347159892792299445129876990215732553770
  else if b.lo < 2131/2500 then
    enclosure (3295817/100000000) 1373323543708689968679060385337368153670435563
  else if b.lo < 1717/2000 then
    enclosure (604401/20000000) 1373113525548644864181990605883150075265245171
  else
    enclosure (1938171/100000000) 1372425390382079059082452923022173337753210331

/-- Upper endpoint of the Row 6 enclosure at the full undilated energy. -/
def riceEndpoint : ℚ := 1324713632483111369459586459355395393851052861 / 10^45

/-- The priced integral is bounded on the entire half-line. Only the first band
needs a separate estimate for the cost of clipping at the boundary. -/
structure PeakEstimate (b : Band) (B : ℝ → ℝ) : Prop where
  bound : ∀ v : ℝ, 0 ≤ v →
    B v - (b.scale : ℝ)/(7519/10000)*v ≤ b.peak.value
  endpoint : 1 < b.stretch →
    B b.energy - (b.scale : ℝ)/(7519/10000)*b.energy ≤ riceEndpoint

private def Band.priceOK (b : Band) : Prop :=
  0 < b.scale ∧ 0 < b.energy ∧ b.limit = b.scale^2 * b.energy ∧
  315/1000 * max (b.scale - 1) 0 ≤ b.scale/(7519/10000) - b.price ∧
  1 ≤ b.stretch ∧
  b.scale * b.peak.value + 2*(b.scale*b.baseCubic)^2/(7519/10000) ≤ b.c ∧
  (1 < b.stretch → b.scale * riceEndpoint + 2*(b.scale*b.baseCubic)^2/(7519/10000)
    + (b.stretch-1)^2 * b.limit/(7519/10000) ≤ b.c)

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
    0.315 * max ((b.scale : ℝ) - 1) 0 ≤ (b.scale : ℝ)/(7519/10000) - b.price := by
  have h := Rat.cast_le (K := ℝ) |>.mpr (price_ok hb).2.2.2.1
  norm_num at h ⊢
  exact h

/-- At the boundary the endpoint price absorbs the full squared clipping loss.
Elsewhere the uniform bound suffices. -/
theorem profile_price {B : ℝ → ℝ} {v rim : ℝ}
    (hb : b ∈ bands) (h : PeakEstimate b B) (hv : 0 ≤ v)
    (hr : rim = 0 ∨ v = b.energy ∧ rim^2 ≤ ((b.stretch : ℝ)-1)^2 * b.limit) :
    (b.scale : ℝ) * (B v - (b.scale : ℝ)/(7519/10000)*v) +
      2*((b.scale : ℝ)*b.baseCubic)^2/(7519/10000) + rim^2/(7519/10000) ≤ b.c := by
  obtain ⟨_, _, _, _, hstretch, huncut, hcut⟩ := price_ok hb
  have hm := (scale_pos hb).le
  by_cases hz : rim = 0
  · have hc := Rat.cast_le (K := ℝ) |>.mpr huncut
    push_cast at hc
    rw [hz, zero_pow (by decide : 2 ≠ 0), zero_div, add_zero]
    exact (add_le_add_left (mul_le_mul_of_nonneg_left (h.bound v hv) hm) _).trans hc
  obtain ⟨rfl, hdist⟩ := hr.resolve_left hz
  have hs : 1 < b.stretch := by
    refine lt_of_le_of_ne hstretch ?_
    intro heq
    rw [← heq, Rat.cast_one, sub_self, zero_pow (by decide : 2 ≠ 0), zero_mul] at hdist
    exact (sq_pos_of_ne_zero hz).not_ge hdist
  have hc := Rat.cast_le (K := ℝ) |>.mpr (hcut hs)
  push_cast at hc
  exact (add_le_add (add_le_add_left (mul_le_mul_of_nonneg_left (h.endpoint hs) hm) _)
    (div_le_div_of_nonneg_right hdist (by norm_num : (0 : ℝ) ≤ 7519/10000))).trans hc

end Grothe.LowerAnalytic.HalfTilt
