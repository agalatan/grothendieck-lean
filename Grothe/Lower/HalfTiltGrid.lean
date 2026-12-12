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
  ⟨0, 0.09, 0.799, [
    ⟨0.72583, 0.799, .fixed none, ⟨0.062, 1.3271603898⟩, 0.336, .projection⟩]⟩,
  ⟨0.09, 0.19, 0.799, [
    ⟨0.72583, 0.751234, .fixed (some 0), ⟨0.062, 1.3271603898⟩, 0.052, .projection⟩,
    ⟨0.751234, 0.790561, .fixed (some 0), ⟨0.08, 1.3308899937⟩, 0.44, .projection⟩,
    ⟨0.790561, 0.799, .fixed (some 0), ⟨0.08, 1.3308899937⟩, 0.504, .small⟩]⟩,
  ⟨0.19, 0.225, 0.799, [
    ⟨0.72583, 0.799, .fixed (some 0), ⟨0.17, 1.362843766⟩, 0.3, .small⟩]⟩,
  ⟨0.225, 0.285, 0.799, [
    ⟨0.72583, 0.792018, .fixed (some 1), ⟨0.19, 1.3727698852⟩, 0.256, .small⟩,
    ⟨0.792018, 0.799, .fixed (some 1), ⟨0.19, 1.3727698852⟩, 0.632, .small⟩]⟩,
  ⟨0.285, 0.31, 0.799, [
    ⟨0.72583, 0.786929, .fixed (some 2), ⟨0.24, 1.4016650846⟩, 0.22, .small⟩,
    ⟨0.786929, 0.799, .fixed (some 2), ⟨0.22, 1.3894305507⟩, 0.696, .small⟩]⟩,
  ⟨0.31, 0.3275, 0.799, [
    ⟨0.72583, 0.777264, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.16, .small⟩,
    ⟨0.777264, 0.788335, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.568, .small⟩,
    ⟨0.788335, 0.795363, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.668, .small⟩,
    ⟨0.795363, 0.799, .fixed (some 2), ⟨0.24, 1.4016650846⟩, 0.848, .small⟩]⟩,
  ⟨0.3275, 0.33625, 0.799, [
    ⟨0.72583, 0.778652, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.168, .small⟩,
    ⟨0.778652, 0.79276, .fixed (some 3), ⟨0.25, 1.4081068661⟩, 0.604, .small⟩,
    ⟨0.79276, 0.799, .fixed (some 3), ⟨0.25, 1.4081068661⟩, 0.776, .small⟩]⟩,
  ⟨0.33625, 0.345, 0.799, [
    ⟨0.72583, 0.776456, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.156, .small⟩,
    ⟨0.776456, 0.793514, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.596, .small⟩,
    ⟨0.793514, 0.799, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.816, .small⟩]⟩,
  ⟨0.345, 0.36, 0.799, [
    ⟨0.72583, 0.766632, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.092, .small⟩,
    ⟨0.766632, 0.774006, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.404, .small⟩,
    ⟨0.774006, 0.777455, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.476, .small⟩,
    ⟨0.777455, 0.785751, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.552, .small⟩,
    ⟨0.785751, 0.799, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.764, .small⟩]⟩,
  ⟨0.36, 0.37, 0.799, [
    ⟨0.72583, 0.767387, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.096, .small⟩,
    ⟨0.767387, 0.776769, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.428, .small⟩,
    ⟨0.776769, 0.793822, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.6, .small⟩,
    ⟨0.793822, 0.799, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.936, .small⟩]⟩,
  ⟨0.37, 0.393, 0.799, [
    ⟨0.72583, 0.755715, .fixed (some 4), ⟨0.313, 1.4533474085⟩, 0.08, .projection⟩,
    ⟨0.755715, 0.77321, .fixed (some 4), ⟨0.31, 1.4510199082⟩, 0.328, .small⟩,
    ⟨0.77321, 0.799, .fixed (some 4), ⟨0.3, 1.443382066⟩, 0.612, .small⟩]⟩,
  ⟨0.393, 0.4255, 0.794324, [
    ⟨0.72583, 0.745624, .fixed (some 5), ⟨0.02, 1.3220993417⟩, 0, .projection⟩,
    ⟨0.745624, 0.751448, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.124, .middle⟩,
    ⟨0.751448, 0.753205, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.176, .middle⟩,
    ⟨0.753205, 0.758713, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.224, .middle⟩,
    ⟨0.758713, 0.787517, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.444, .middle⟩,
    ⟨0.787517, 0.794324, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.936, .small⟩]⟩,
  ⟨0.4255, 0.4425, 0.777399, [
    ⟨0.72583, 0.747006, .fixed (some 6), ⟨0.02, 1.3220993417⟩, 0, .projection⟩,
    ⟨0.747006, 0.757268, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.172, .middle⟩,
    ⟨0.757268, 0.777399, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.372, .middle⟩]⟩,
  ⟨0.4425, 0.451875, 0.767849, [
    ⟨0.72583, 0.754552, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.016, .middle⟩,
    ⟨0.754552, 0.758691, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.232, .middle⟩,
    ⟨0.758691, 0.762034, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.28, .middle⟩,
    ⟨0.762034, 0.765824, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.324, .middle⟩,
    ⟨0.765824, 0.767849, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.364, .middle⟩]⟩,
  ⟨0.451875, 0.455, 0.76237, [
    ⟨0.72583, 0.759137, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.048, .middle⟩,
    ⟨0.759137, 0.76237, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.2, .middle⟩]⟩,
  ⟨0.455, 0.46125, 0.760509, [
    ⟨0.72583, 0.760509, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.056, .middle⟩]⟩,
  ⟨0.46125, 0.4675, 0.756735, [
    ⟨0.72583, 0.756735, .fixed (some 7), ⟨0.02, 1.3220993417⟩, 0, .middle⟩]⟩,
  ⟨0.4675, 0.48, 0.75289, [
    ⟨0.72583, 0.75289, .fixed (some 7), ⟨0.02, 1.3220993417⟩, 0, .middle⟩]⟩,
  ⟨0.48, 0.48375, 0.744982, [
    ⟨0.72583, 0.744982, .fixed (some 7), ⟨0.02, 1.3220993417⟩, 0, .large⟩]⟩,
  ⟨0.48375, 0.512, 0.742553, [
    ⟨0.72583, 0.742553, .base, ⟨0.02, 1.3220993417⟩, 0, .large⟩]⟩
]

/-- The disk bound may shorten a strip at large remote norms. -/
private def coversEnd (u : Strip) : Prop :=
  799/1000 ≤ u.last ∨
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
  let A := (7553/10000-v.y*(94/125))/(25/31)
  let L := A*(94/1953)
  let f := plane v.method
  quadMax 0 (-2*(A*row04.ell+v.y*0.8129036+L*f.a)) (1-L*f.r) v.lo v.hi +
    quadMax (A*(v.r0+capPad)+L*f.D+v.y*v.trial.B) (A*v.r1-L*f.c-2*v.y*v.trial.w)
      (A*v.r2+v.y*0.752) u.lo u.hi +
    2*(A*row04.beta+v.y*0.1346442-L*f.b/2)^2/(7553/10000+L*f.r)

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 938/1000 ∧ (v.pick = .fixed none ∨ 0 < u.lo) ∧ price u v ≤ 713137/1000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 6400000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (512/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (72583/100000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.72583 ≤ t) (ht' : t ≤ 0.799) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : ∀ m : Method, let v := plane m
      k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hprices : ∀ a : Option TiltPrice, (a ≠ none → 0 < τ) → 25/31*s - p - 94/1953*k ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2*a.elim (0 : ℚ) TiltPrice.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.7553*q - p + 0.7553*s ≤ 0.713137 := by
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
  let A := (7553/10000-v.y*(94/125))/(25/31)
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
