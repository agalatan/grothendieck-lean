import Grothe.Lower.Basic
import Grothe.Lower.HalfTiltNode
import Grothe.LowerAnalytic.HalfTiltBlend

/-!
# Middle amplitudes from the current cubic rows and fixed Gaussian trials

Each strip fixes a range of remote norms `τ`. In each amplitude cell we use
a fourth-row estimate and a trial at a specified remote radius `w` for the
new witness. Completing the square after mixing leaves a sum of quadratics
in `t` and `τ`. Both maxima and both covers are checked here.

The Rice prices are checked by HalfTiltCertified and the energy estimates
by RadialGame.Prices.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower RadialGame

/-- The trial radius and an upper bound on the two expected moduli. -/
structure GridTrial where
  w : ℚ
  B : ℚ

private inductive Choice where
  | base
  | fixed (a : Option TiltPrice)
  deriving DecidableEq

private structure Cell where
  lo : ℚ
  hi : ℚ
  pick : Choice
  trial : GridTrial
  y : ℚ
  method : Method

private structure Strip where
  lo : ℚ
  hi : ℚ
  last : ℚ
  cells : List Cell

private def grid : List Strip := [
  ⟨0, 0.09625, 0.8012, [
    ⟨0.726, 0.765381, .fixed none, ⟨0.065, 1.3277177377⟩, 0.124, .projection⟩,
    ⟨0.765381, 0.8012, .fixed none, ⟨0.06, 1.3268031901⟩, 0.606, .projection⟩]⟩,
  ⟨0.09625, 0.19, 0.8012, [
    ⟨0.726, 0.772455, .fixed (some 0), ⟨0.065, 1.3277177377⟩, 0.166, .projection⟩,
    ⟨0.772455, 0.8012, .fixed (some 0), ⟨0.095, 1.3346975776⟩, 0.638, .projection⟩]⟩,
  ⟨0.19, 0.225, 0.8012, [
    ⟨0.726, 0.8012, .fixed (some 0), ⟨0.16, 1.3582486976⟩, 0.338, .projection⟩]⟩,
  ⟨0.225, 0.26, 0.8012, [
    ⟨0.726, 0.795476, .fixed (some 1), ⟨0.165, 1.3605150954⟩, 0.304, .projection⟩,
    ⟨0.795476, 0.8012, .fixed (some 1), ⟨0.18, 1.3676856724⟩, 0.75, .small⟩]⟩,
  ⟨0.26, 0.285, 0.8012, [
    ⟨0.726, 0.791981, .fixed (some 1), ⟨0.21, 1.3836469197⟩, 0.226, .small⟩,
    ⟨0.791981, 0.8012, .fixed (some 1), ⟨0.21, 1.3836469197⟩, 0.71, .small⟩]⟩,
  ⟨0.285, 0.31, 0.8012, [
    ⟨0.726, 0.785353, .fixed (some 2), ⟨0.235, 1.3985244703⟩, 0.182, .small⟩,
    ⟨0.785353, 0.800349, .fixed (some 2), ⟨0.225, 1.3924066331⟩, 0.676, .small⟩,
    ⟨0.800349, 0.8012, .fixed (some 2), ⟨0.225, 1.3924066331⟩, 0.784, .small⟩]⟩,
  ⟨0.31, 0.31875, 0.8012, [
    ⟨0.726, 0.782546, .fixed (some 8), ⟨0.24, 1.4016650842⟩, 0.162, .small⟩,
    ⟨0.782546, 0.798909, .fixed (some 8), ⟨0.24, 1.4016650842⟩, 0.648, .small⟩,
    ⟨0.798909, 0.8012, .fixed (some 2), ⟨0.24, 1.4016650842⟩, 0.818, .small⟩]⟩,
  ⟨0.31875, 0.3275, 0.8012, [
    ⟨0.726, 0.779581, .fixed (some 9), ⟨0.25, 1.4081068657⟩, 0.144, .small⟩,
    ⟨0.779581, 0.791798, .fixed (some 8), ⟨0.25, 1.4081068657⟩, 0.58, .small⟩,
    ⟨0.791798, 0.8012, .fixed (some 9), ⟨0.245, 1.4048594043⟩, 0.726, .small⟩]⟩,
  ⟨0.3275, 0.33625, 0.8012, [
    ⟨0.726, 0.776684, .fixed (some 9), ⟨0.26, 1.4147589651⟩, 0.124, .small⟩,
    ⟨0.776684, 0.787765, .fixed (some 9), ⟨0.255, 1.4114069058⟩, 0.534, .small⟩,
    ⟨0.787765, 0.798098, .fixed (some 9), ⟨0.255, 1.4114069058⟩, 0.678, .small⟩,
    ⟨0.798098, 0.8012, .fixed (some 9), ⟨0.25, 1.4081068657⟩, 0.902, .small⟩]⟩,
  ⟨0.33625, 0.345, 0.8012, [
    ⟨0.726, 0.774205, .fixed (some 3), ⟨0.265, 1.4181624869⟩, 0.108, .small⟩,
    ⟨0.774205, 0.784682, .fixed (some 3), ⟨0.265, 1.4181624869⟩, 0.498, .small⟩,
    ⟨0.784682, 0.789611, .fixed (some 3), ⟨0.26, 1.4147589651⟩, 0.602, .small⟩,
    ⟨0.789611, 0.8012, .fixed (some 3), ⟨0.26, 1.4147589651⟩, 0.712, .small⟩]⟩,
  ⟨0.345, 0.3525, 0.8012, [
    ⟨0.726, 0.772072, .fixed (some 10), ⟨0.275, 1.4251217084⟩, 0.094, .small⟩,
    ⟨0.772072, 0.781613, .fixed (some 10), ⟨0.27, 1.421616918⟩, 0.462, .small⟩,
    ⟨0.781613, 0.783849, .fixed (some 10), ⟨0.27, 1.421616918⟩, 0.542, .small⟩,
    ⟨0.783849, 0.797612, .fixed (some 3), ⟨0.27, 1.421616918⟩, 0.648, .small⟩,
    ⟨0.797612, 0.8012, .fixed (some 3), ⟨0.265, 1.4181624869⟩, 0.918, .small⟩]⟩,
  ⟨0.3525, 0.36, 0.8012, [
    ⟨0.726, 0.769427, .fixed (some 11), ⟨0.275, 1.4251217084⟩, 0.076, .small⟩,
    ⟨0.769427, 0.782292, .fixed (some 10), ⟨0.28, 1.4286763119⟩, 0.45, .small⟩,
    ⟨0.782292, 0.8012, .fixed (some 10), ⟨0.275, 1.4251217084⟩, 0.662, .small⟩]⟩,
  ⟨0.36, 0.38, 0.8012, [
    ⟨0.726, 0.763799, .fixed (some 4), ⟨0.305, 1.4471776771⟩, 0.038, .small⟩,
    ⟨0.763799, 0.770127, .fixed (some 11), ⟨0.3, 1.4433820656⟩, 0.332, .small⟩,
    ⟨0.770127, 0.774804, .fixed (some 11), ⟨0.295, 1.4396335952⟩, 0.398, .small⟩,
    ⟨0.774804, 0.784868, .fixed (some 11), ⟨0.29, 1.4359327918⟩, 0.504, .small⟩,
    ⟨0.784868, 0.8012, .fixed (some 11), ⟨0.283, 1.4308327584⟩, 0.702, .small⟩]⟩,
  ⟨0.38, 0.406, 0.800624, [
    ⟨0.726, 0.746966, .fixed (some 12), ⟨0.025, 1.3224312669⟩, 0, .projection⟩,
    ⟨0.746966, 0.759632, .fixed (some 12), ⟨0.313, 1.4533474081⟩, 0.15, .small⟩,
    ⟨0.759632, 0.770859, .fixed (some 12), ⟨0.31, 1.4510199078⟩, 0.31, .small⟩,
    ⟨0.770859, 0.800624, .fixed (some 4), ⟨0.31, 1.4510199078⟩, 0.582, .small⟩]⟩,
  ⟨0.406, 0.418, 0.787758, [
    ⟨0.726, 0.752282, .fixed (some 5), ⟨0.025, 1.3224312669⟩, 0, .middle⟩,
    ⟨0.752282, 0.775534, .fixed (some 5), ⟨0.313, 1.4533474081⟩, 0.292, .small⟩,
    ⟨0.775534, 0.787758, .fixed (some 5), ⟨0.313, 1.4533474081⟩, 0.778, .small⟩]⟩,
  ⟨0.418, 0.43, 0.781457, [
    ⟨0.726, 0.754983, .fixed (some 13), ⟨0.313, 1.4533474081⟩, 0.01, .middle⟩,
    ⟨0.754983, 0.781457, .fixed (some 13), ⟨0.313, 1.4533474081⟩, 0.35, .small⟩]⟩,
  ⟨0.43, 0.447187, 0.774919, [
    ⟨0.726, 0.752322, .fixed (some 6), ⟨0.025, 1.3224312669⟩, 0, .middle⟩,
    ⟨0.752322, 0.763029, .fixed (some 6), ⟨0.313, 1.4533474081⟩, 0.232, .middle⟩,
    ⟨0.763029, 0.768509, .fixed (some 6), ⟨0.313, 1.4533474081⟩, 0.338, .middle⟩,
    ⟨0.768509, 0.774919, .fixed (some 6), ⟨0.313, 1.4533474081⟩, 0.448, .middle⟩]⟩,
  ⟨0.447187, 0.44875, 0.765129, [
    ⟨0.726, 0.758036, .fixed (some 7), ⟨0.313, 1.4533474081⟩, 0.03, .middle⟩,
    ⟨0.758036, 0.764182, .fixed (some 7), ⟨0.313, 1.4533474081⟩, 0.276, .middle⟩,
    ⟨0.764182, 0.765129, .fixed (some 7), ⟨0.313, 1.4533474081⟩, 0.324, .middle⟩]⟩,
  ⟨0.44875, 0.455, 0.764214, [
    ⟨0.726, 0.759111, .fixed (some 7), ⟨0.313, 1.4533474081⟩, 0.036, .middle⟩,
    ⟨0.759111, 0.764214, .fixed (some 7), ⟨0.313, 1.4533474081⟩, 0.254, .middle⟩]⟩,
  ⟨0.455, 0.4675, 0.760509, [
    ⟨0.726, 0.760509, .fixed (some 7), ⟨0.313, 1.4533474081⟩, 0.046, .middle⟩]⟩,
  ⟨0.4675, 0.48, 0.75289, [
    ⟨0.726, 0.75289, .fixed (some 7), ⟨0.025, 1.3224312669⟩, 0, .middle⟩]⟩,
  ⟨0.48, 0.512, 0.744982, [
    ⟨0.726, 0.744982, .base, ⟨0.025, 1.3224312669⟩, 0, .middle⟩]⟩
]

/-- The disk bound may shorten a strip at large remote norms. -/
private def coversEnd (u : Strip) : Prop :=
  8012/10000 ≤ u.last ∨
    (0 ≤ u.lo ∧ 0 ≤ u.last ∧ 314159265358979323847/10^20 / 4 ≤ u.lo^2 + u.last^2)

private instance (u : Strip) : Decidable (coversEnd u) := by unfold coversEnd; infer_instance

/-- Every trial used in the middle-amplitude proof. -/
def gridTrials : List GridTrial :=
  grid.flatMap fun u => u.cells.map Cell.trial

theorem gridTrial_range {g : GridTrial} (hg : g ∈ gridTrials) :
    0 < (g.w : ℝ) ∧ (g.w : ℝ)^2 ≤ 0.098 := by
  have check : gridTrials.all (fun a => decide (0 < a.w ∧ a.w^2 ≤ 98/1000)) = true := by
    decide +kernel
  obtain ⟨hl, hh⟩ := of_decide_eq_true (List.all_eq_true.mp check g hg)
  have h := Rat.cast_le (K := ℝ) |>.mpr hh
  push_cast at h
  exact ⟨by exact_mod_cast hl, by norm_num at h ⊢; exact h⟩

/-- Fixed-radius trials with the visible pairing retained. -/
def GridTrials (t p s z τ : ℝ) : Prop :=
  ∀ g ∈ gridTrials, 0.752*s - p ≤ (g.B : ℝ) - 2*g.w*τ + 0.752*τ^2 - 2*0.8129036*t - 2*0.1346442*z

private def Cell.r0 (v : Cell) : ℚ :=
  match v.pick with
  | .base => row04.cap
  | .fixed a => a.elim 1.2213 TiltPrice.intercept

private def Cell.r1 (v : Cell) : ℚ :=
  match v.pick with
  | .base => 0
  | .fixed a => -2 * a.elim 0 TiltPrice.radius

private def Cell.r2 (v : Cell) : ℚ :=
  match v.pick with
  | .base => 0
  | .fixed _ => 25/31

/-- Upper bound on the whole rectangle after the common square completion. -/
private def price (u : Strip) (v : Cell) : ℚ :=
  let A := (75636/100000-v.y*(94/125))/(25/31)
  let L := A*(94/1953)
  let f := plane v.method
  quadMax 0 (-2*(A*row04.ell+v.y*0.8129036+L*f.a)) (1-L*f.r) v.lo v.hi +
    quadMax (A*(v.r0+capPad)+L*f.D+v.y*v.trial.B) (A*v.r1-L*f.c-2*v.y*v.trial.w)
      (A*v.r2+v.y*0.752) u.lo u.hi +
    2*(A*row04.beta+v.y*0.1346442-L*f.b/2)^2/(75636/100000+L*f.r)

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 918/1000 ∧ (v.pick = .fixed none ∨ 0 < u.lo) ∧ price u v ≤ 891419347/1250000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 8600000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (512/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (726/1000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.726 ≤ t) (ht' : t ≤ 0.8012) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : ∀ m : Method, let v := plane m
      k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hprices : ∀ a : Option TiltPrice, (a ≠ none → 0 < τ) → 25/31*s - p - 94/1953*k ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2*a.elim (0 : ℚ) TiltPrice.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.75636*q - p + 0.75636*s ≤ 0.7131354776 := by
  have hu' : τ ≤ 0.512 := by
    apply le_of_sq_le_sq _ (by norm_num)
    linarith only [hdisk, pow_le_pow_left₀ (by norm_num) ht 2, Real.pi_lt_d20]
  obtain ⟨u, hmem, hl, hh⟩ := chainTo_sound Strip.lo Strip.hi grid _ _ grid_checked.1 τ
    (by simpa using hu) (by norm_num at hu' ⊢; exact hu')
  have hs := List.all_eq_true.mp grid_checked.2 u hmem
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hs
  obtain ⟨⟨hc, hchain⟩, hcells⟩ := hs
  have hend : t ≤ (u.last : ℝ) := by
    rcases hc with h | ⟨h0, h1, hd⟩
    · have h' := (Rat.cast_le (K := ℝ)).mpr h
      push_cast at h'
      linarith only [h', ht']
    · have h' := (Rat.cast_le (K := ℝ)).mpr hd
      push_cast at h'
      apply le_of_sq_le_sq _ (Rat.cast_nonneg.mpr h1)
      linarith only [hdisk, pow_le_pow_left₀ (Rat.cast_nonneg.mpr h0) hl 2, h', Real.pi_lt_d20]
  obtain ⟨v, hvmem, hv1, hv2⟩ := chainTo_sound Cell.lo Cell.hi u.cells _ _ hchain t
    (by norm_num at ht ⊢; exact ht) hend
  obtain ⟨hy0, hy1, huse, hmax⟩ := of_decide_eq_true (List.all_eq_true.mp hcells v hvmem)
  have htrial := h6 v.trial (List.mem_flatMap.mpr ⟨u, hmem, List.mem_map.mpr ⟨v, hvmem, rfl⟩⟩)
  have hrow : 25/31*s - p - 94/1953*k ≤
      (v.r0 + v.r1*τ + v.r2*τ^2 + capPad) - 2*row04.ell*t - 2*row04.beta*z := by
    cases hr : v.pick with
    | base => simpa [Cell.r0, Cell.r1, Cell.r2, hr] using h4
    | fixed a =>
      have h := hprices a (by
        intro ha
        have hcut : 0 < u.lo := by simpa [hr, ha] using huse
        exact (Rat.cast_pos.mpr hcut).trans_le hl)
      simp [Cell.r0, Cell.r1, Cell.r2, hr, sub_eq_add_neg] at h ⊢
      linarith only [h]
  have hy := (Rat.cast_le (K := ℝ)).mpr hy1
  push_cast at hy
  have hblend := blend_bound v.method (Rat.cast_nonneg.mpr hy0) hy hp hz (hk v.method) hrow htrial
  refine hblend.trans ?_
  have htarget := Rat.cast_le (K := ℝ) |>.mpr hmax
  let A := (75636/100000-v.y*(94/125))/(25/31)
  let L := A*(94/1953)
  let f := plane v.method
  have hT := quadVal_le_quadMax 0 (-2*(A*row04.ell+v.y*0.8129036+L*f.a))
    (1-L*f.r) _ _ t hv1 hv2
  have hU := quadVal_le_quadMax (A*(v.r0+capPad)+L*f.D+v.y*v.trial.B)
    (A*v.r1-L*f.c-2*v.y*v.trial.w) (A*v.r2+v.y*0.752) _ _ τ hl hh
  dsimp only [price, A, L, f] at hT hU htarget
  push_cast at hT hU htarget
  norm_num at hT hU htarget ⊢
  linarith only [hT, hU, htarget]

end Grothe.LowerAnalytic.HalfTilt
