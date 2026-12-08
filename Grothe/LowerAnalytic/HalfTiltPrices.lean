import Grothe.LowerAnalytic.HalfTiltProfiles

/-!
# Scalar prices for the nine upper profile bands

The benchmark `B v` is the sum of the two expected moduli before dilation.
The Rice enclosure supplies a supporting line for `B v - (m/ε) v` and,
in the one band where clipping can occur, a separate endpoint value.
The kernel checks the surcharge for the linear correction and the two
possible costs in each band.

Agent-ID: codex-4db8, #1245.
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

structure RiceTangent where
  x : ℚ
  value : ℚ
  low : ℚ
  high : ℚ

/-- Exact integer endpoints from `calc_rice` in the `upper` replay of
`verify_global.py`. The two Row 6 bands use the same tangent. -/
private def enclosure (x value low high : ℚ) : RiceTangent :=
  ⟨x, value / 10^45, low / 10^45, high / 10^45⟩

def Band.tangent (b : Band) : RiceTangent :=
  if b.lo < 83/100 then
    enclosure (5299929/100000000) 1325094549881375948321186511678338319224504521
      (-526454783583481095849454300898076610746) 1467356838823375647777157029176058961264
  else if b.lo < 21/25 then
    enclosure (445697/10000000) 1351081974509818382140029134308061432554801031
      (-878649688933993984997264000580084815833) 1533457394071932708766143175246446866382
  else if b.lo < 847/1000 then
    enclosure (497357/12500000) 1373905322057837102432406070772524325463362687
      (-734997143720233868175410357647999127452) 2031183472406992371408152138178176594990
  else if b.lo < 4247/5000 then
    enclosure (351939/10000000) 1373504798715165106912724391536145585572091608
      (-198211221228491886841642142944559833439) 591371813993799380435242271468989633457
  else if b.lo < 1701/2000 then
    enclosure (3407097/100000000) 1373412347159892792299445129876990215732553770
      (-98358579420976051981353405468726418007) 265389701454318351854802867904895464527
  else if b.lo < 2131/2500 then
    enclosure (3295817/100000000) 1373323543708689968679060385337368153670435563
      (-215578867110127519080095775698934666554) 634307297776802833751607815432400448331
  else if b.lo < 1717/2000 then
    enclosure (604401/20000000) 1373113525548644864181990605883150075265245171
      (-247015660817629814797295841115467642409) 691511114018286961412898712015722163374
  else
    enclosure (1938171/100000000) 1372425390382079059082452923022173337753210331
      (-1598808231222957516355756585591608570906) 4847444118679925529451583980140460641700

/-- Upper endpoint of the Row 6 enclosure at the full undilated energy. -/
def riceEndpoint : ℚ := 1324713632483111369459586459355395393851052861 / 10^45

/-- Analytic input for one benchmark. The supporting line has a single slope
throughout the interval. Only the first band requires the endpoint estimate. -/
structure TangentEstimate (b : Band) (B : ℝ → ℝ) : Prop where
  support : ∃ d : ℝ, (b.tangent.low : ℝ) ≤ d ∧ d ≤ b.tangent.high ∧
    ∀ v : ℝ, 0 ≤ v → v ≤ b.energy →
      B v - (b.scale : ℝ) / (7519/10000) * v ≤
        b.tangent.value + d * (v - b.tangent.x)
  endpoint : 1 < b.stretch →
    B b.energy - (b.scale : ℝ) / (7519/10000) * b.energy ≤ riceEndpoint

private def Band.upper (b : Band) : ℚ :=
  b.tangent.value + max (-b.tangent.x * b.tangent.low)
    ((b.energy - b.tangent.x) * b.tangent.high)

private def Band.priceOK (b : Band) : Prop :=
  0 < b.scale ∧ 0 < b.energy ∧ b.limit = b.scale^2 * b.energy ∧
  315/1000 * max (b.scale - 1) 0 ≤ b.scale/(7519/10000) - b.price ∧
  1 ≤ b.stretch ∧ 0 ≤ b.tangent.x ∧ b.tangent.x ≤ b.energy ∧
  b.scale * b.upper + 2*(b.scale*b.baseCubic)^2/(7519/10000) ≤ b.c ∧
  (1 < b.stretch → b.scale * riceEndpoint + 2*(b.scale*b.baseCubic)^2/(7519/10000)
    + (b.stretch-1)^2 * b.limit/(7519/10000) ≤ b.c)

private instance (b : Band) : Decidable b.priceOK := by unfold Band.priceOK; infer_instance

private theorem prices_checked : (bands.drop 12).all (fun b => decide b.priceOK) = true := by
  decide +kernel

variable {b : Band}

private theorem price_ok (hb : b ∈ bands.drop 12) : b.priceOK :=
  of_decide_eq_true (List.all_eq_true.mp prices_checked b hb)

theorem scale_pos (hb : b ∈ bands.drop 12) : 0 < (b.scale : ℝ) := by
  exact_mod_cast (price_ok hb).1

theorem energy_pos (hb : b ∈ bands.drop 12) : 0 < (b.energy : ℝ) := by
  exact_mod_cast (price_ok hb).2.1

theorem limit_eq_scale (hb : b ∈ bands.drop 12) :
    (b.limit : ℝ) = (b.scale : ℝ)^2 * b.energy := by
  simp only [(price_ok hb).2.2.1, Rat.cast_mul, Rat.cast_pow]

theorem scale_price (hb : b ∈ bands.drop 12) :
    0.315 * max ((b.scale : ℝ) - 1) 0 ≤ (b.scale : ℝ)/(7519/10000) - b.price := by
  have h := Rat.cast_le (K := ℝ) |>.mpr (price_ok hb).2.2.2.1
  norm_num at h ⊢
  exact h

private theorem tangent_bound {B : ℝ → ℝ} {v : ℝ}
    (hb : b ∈ bands.drop 12) (h : TangentEstimate b B) (hv : 0 ≤ v) (hv' : v ≤ b.energy) :
    B v - (b.scale : ℝ)/(7519/10000)*v ≤ b.upper := by
  obtain ⟨_, _, _, _, _, hx, hx', _⟩ := price_ok hb
  have hx₀ : (0 : ℝ) ≤ b.tangent.x := by exact_mod_cast hx
  have hx₁ : (b.tangent.x : ℝ) ≤ b.energy := by exact_mod_cast hx'
  obtain ⟨d, hl, hh, hd⟩ := h.support
  refine (hd v hv hv').trans ?_
  unfold Band.upper
  push_cast
  apply add_le_add_right
  rcases le_total d 0 with hn | hp
  · apply le_max_of_le_left
    calc
      _ ≤ d * (-(b.tangent.x : ℝ)) :=
        mul_le_mul_of_nonpos_left (by linarith only [hv]) hn
      _ ≤ b.tangent.low * (-(b.tangent.x : ℝ)) :=
        mul_le_mul_of_nonpos_right hl (neg_nonpos.mpr hx₀)
      _ = _ := mul_comm _ _
  · apply le_max_of_le_right
    calc
      _ ≤ d * ((b.energy : ℝ) - b.tangent.x) :=
        mul_le_mul_of_nonneg_left (by linarith only [hv']) hp
      _ ≤ b.tangent.high * ((b.energy : ℝ) - b.tangent.x) :=
        mul_le_mul_of_nonneg_right hh (sub_nonneg.mpr hx₁)
      _ = _ := mul_comm _ _

/-- At the boundary the endpoint price absorbs the full squared clipping loss.
Away from it the tangent bound suffices. -/
theorem profile_price {B : ℝ → ℝ} {v rim : ℝ}
    (hb : b ∈ bands.drop 12) (h : TangentEstimate b B) (hv : 0 ≤ v) (hv' : v ≤ b.energy)
    (hr : rim = 0 ∨ v = b.energy ∧ rim^2 ≤ ((b.stretch : ℝ)-1)^2 * b.limit) :
    (b.scale : ℝ) * (B v - (b.scale : ℝ)/(7519/10000)*v) +
      2*((b.scale : ℝ)*b.baseCubic)^2/(7519/10000) + rim^2/(7519/10000) ≤ b.c := by
  obtain ⟨_, _, _, _, hstretch, _, _, huncut, hcut⟩ := price_ok hb
  have hm := (scale_pos hb).le
  by_cases hz : rim = 0
  · have hc := Rat.cast_le (K := ℝ) |>.mpr huncut
    push_cast at hc
    rw [hz, zero_pow (by decide : 2 ≠ 0), zero_div, add_zero]
    exact (add_le_add_left (mul_le_mul_of_nonneg_left (tangent_bound hb h hv hv') hm) _).trans hc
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
