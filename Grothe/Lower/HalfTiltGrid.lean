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
    ⟨0.72584, 0.799, .fixed none, ⟨0.062, 1.3271603898⟩, 0.336, .projection⟩]⟩,
  ⟨0.09, 0.19, 0.799, [
    ⟨0.72584, 0.752011, .fixed (some 0), ⟨0.062, 1.3271603898⟩, 0.058, .projection⟩,
    ⟨0.752011, 0.796694, .fixed (some 0), ⟨0.08, 1.3308899937⟩, 0.48, .projection⟩,
    ⟨0.796694, 0.799, .fixed (some 0), ⟨0.08, 1.3308899937⟩, 0.506, .small⟩]⟩,
  ⟨0.19, 0.225, 0.799, [
    ⟨0.72584, 0.799, .fixed (some 0), ⟨0.17, 1.362843766⟩, 0.302, .small⟩]⟩,
  ⟨0.225, 0.285, 0.799, [
    ⟨0.72584, 0.794777, .fixed (some 1), ⟨0.19, 1.3727698852⟩, 0.274, .small⟩,
    ⟨0.794777, 0.799, .fixed (some 1), ⟨0.19, 1.3727698852⟩, 0.63, .small⟩]⟩,
  ⟨0.285, 0.31, 0.799, [
    ⟨0.72584, 0.789424, .fixed (some 2), ⟨0.24, 1.4016650846⟩, 0.238, .small⟩,
    ⟨0.789424, 0.799, .fixed (some 2), ⟨0.22, 1.3894305507⟩, 0.714, .small⟩]⟩,
  ⟨0.31, 0.3275, 0.799, [
    ⟨0.72584, 0.779393, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.174, .small⟩,
    ⟨0.779393, 0.789502, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.588, .small⟩,
    ⟨0.789502, 0.795447, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.666, .small⟩,
    ⟨0.795447, 0.799, .fixed (some 2), ⟨0.24, 1.4016650846⟩, 0.85, .small⟩]⟩,
  ⟨0.3275, 0.33625, 0.799, [
    ⟨0.72584, 0.780765, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.182, .small⟩,
    ⟨0.780765, 0.794711, .fixed (some 3), ⟨0.25, 1.4081068661⟩, 0.63, .small⟩,
    ⟨0.794711, 0.799, .fixed (some 3), ⟨0.25, 1.4081068661⟩, 0.834, .small⟩]⟩,
  ⟨0.33625, 0.345, 0.799, [
    ⟨0.72584, 0.778512, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.168, .small⟩,
    ⟨0.778512, 0.796302, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.626, .small⟩,
    ⟨0.796302, 0.799, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.9, .small⟩]⟩,
  ⟨0.345, 0.3525, 0.799, [
    ⟨0.72584, 0.77457, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.142, .small⟩,
    ⟨0.77457, 0.791328, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.568, .small⟩,
    ⟨0.791328, 0.799, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.8, .small⟩]⟩,
  ⟨0.3525, 0.35625, 0.799, [
    ⟨0.72584, 0.771821, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.124, .small⟩,
    ⟨0.771821, 0.785416, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.512, .small⟩,
    ⟨0.785416, 0.799, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.69, .small⟩]⟩,
  ⟨0.35625, 0.358125, 0.799, [
    ⟨0.72584, 0.770177, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.114, .small⟩,
    ⟨0.770177, 0.780607, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.47, .small⟩,
    ⟨0.780607, 0.799, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.658, .small⟩]⟩,
  ⟨0.358125, 0.3590625, 0.799, [
    ⟨0.72584, 0.769261, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.108, .small⟩,
    ⟨0.769261, 0.777565, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.444, .small⟩,
    ⟨0.777565, 0.79562, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.616, .small⟩,
    ⟨0.79562, 0.799, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.936, .small⟩]⟩,
  ⟨0.3590625, 0.36, 0.799, [
    ⟨0.72584, 0.768725, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.104, .small⟩,
    ⟨0.768725, 0.775064, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.424, .small⟩,
    ⟨0.775064, 0.779037, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.492, .small⟩,
    ⟨0.779037, 0.799, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.648, .small⟩]⟩,
  ⟨0.36, 0.37, 0.799, [
    ⟨0.72584, 0.769004, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.106, .small⟩,
    ⟨0.769004, 0.777562, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.442, .small⟩,
    ⟨0.777562, 0.797779, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.63, .small⟩,
    ⟨0.797779, 0.799, .fixed (some 4), ⟨0.28, 1.4286763123⟩, 0.936, .small⟩]⟩,
  ⟨0.37, 0.393, 0.799, [
    ⟨0.72584, 0.756878, .fixed (some 4), ⟨0.313, 1.4533474085⟩, 0.086, .projection⟩,
    ⟨0.756878, 0.774051, .fixed (some 4), ⟨0.31, 1.4510199082⟩, 0.34, .small⟩,
    ⟨0.774051, 0.799, .fixed (some 4), ⟨0.3, 1.443382066⟩, 0.616, .small⟩]⟩,
  ⟨0.393, 0.40925, 0.794324, [
    ⟨0.72584, 0.757581, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.09, .projection⟩,
    ⟨0.757581, 0.784017, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.414, .middle⟩,
    ⟨0.784017, 0.794324, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.936, .small⟩]⟩,
  ⟨0.40925, 0.417375, 0.786075, [
    ⟨0.72584, 0.757914, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.04, .middle⟩,
    ⟨0.757914, 0.786075, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.43, .middle⟩]⟩,
  ⟨0.417375, 0.4214375, 0.781791, [
    ⟨0.72584, 0.754103, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.016, .middle⟩,
    ⟨0.754103, 0.781791, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.378, .middle⟩]⟩,
  ⟨0.4214375, 0.4234688, 0.779608, [
    ⟨0.72584, 0.751624, .fixed (some 5), ⟨0.02, 1.3220993417⟩, 0.0, .middle⟩,
    ⟨0.751624, 0.77073, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.29, .middle⟩,
    ⟨0.77073, 0.779608, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.738, .middle⟩]⟩,
  ⟨0.4234688, 0.4244844, 0.778507, [
    ⟨0.72584, 0.747708, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.03, .projection⟩,
    ⟨0.747708, 0.757612, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.18, .middle⟩,
    ⟨0.757612, 0.778507, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.38, .middle⟩]⟩,
  ⟨0.4244844, 0.4255, 0.777954, [
    ⟨0.72584, 0.746715, .fixed (some 6), ⟨0.02, 1.3220993417⟩, 0.0, .projection⟩,
    ⟨0.746715, 0.752823, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.142, .middle⟩,
    ⟨0.752823, 0.761487, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.238, .middle⟩,
    ⟨0.761487, 0.777954, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.46, .middle⟩]⟩,
  ⟨0.4255, 0.4425, 0.777399, [
    ⟨0.72584, 0.747699, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.026, .projection⟩,
    ⟨0.747699, 0.757635, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.18, .middle⟩,
    ⟨0.757635, 0.777399, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.372, .middle⟩]⟩,
  ⟨0.4425, 0.4471875, 0.767849, [
    ⟨0.72584, 0.757667, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.038, .middle⟩,
    ⟨0.757667, 0.764405, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.288, .middle⟩,
    ⟨0.764405, 0.767849, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.368, .middle⟩]⟩,
  ⟨0.4471875, 0.4495313, 0.765129, [
    ⟨0.72584, 0.75824, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.042, .middle⟩,
    ⟨0.75824, 0.765129, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.296, .middle⟩]⟩,
  ⟨0.4495313, 0.451875, 0.763754, [
    ⟨0.72584, 0.75951, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.05, .middle⟩,
    ⟨0.75951, 0.763754, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.286, .middle⟩]⟩,
  ⟨0.451875, 0.455, 0.76237, [
    ⟨0.72584, 0.760422, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.056, .middle⟩,
    ⟨0.760422, 0.76237, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.2, .middle⟩]⟩,
  ⟨0.455, 0.46125, 0.760509, [
    ⟨0.72584, 0.760509, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.056, .middle⟩]⟩,
  ⟨0.46125, 0.4675, 0.756735, [
    ⟨0.72584, 0.756735, .fixed (some 7), ⟨0.02, 1.3220993417⟩, 0.0, .middle⟩]⟩,
  ⟨0.4675, 0.48, 0.75289, [
    ⟨0.72584, 0.75289, .fixed (some 7), ⟨0.02, 1.3220993417⟩, 0.0, .large⟩]⟩,
  ⟨0.48, 0.48417, 0.744982, [
    ⟨0.72584, 0.744982, .fixed (some 7), ⟨0.02, 1.3220993417⟩, 0.0, .large⟩]⟩,
  ⟨0.48417, 0.512, 0.742279, [
    ⟨0.72584, 0.742279, .base, ⟨0.02, 1.3220993417⟩, 0.0, .large⟩]⟩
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
  let A := (75532/100000-v.y*(94/125))/(25/31)
  let L := A*(94/1953)
  let f := plane v.method
  quadMax 0 (-2*(A*row04.ell+v.y*0.8129036+L*f.a)) (1-L*f.r) v.lo v.hi +
    quadMax (A*(v.r0+capPad)+L*f.D+v.y*v.trial.B) (A*v.r1-L*f.c-2*v.y*v.trial.w)
      (A*v.r2+v.y*0.752) u.lo u.hi +
    2*(A*row04.beta+v.y*0.1346442-L*f.b/2)^2/(75532/100000+L*f.r)

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 938/1000 ∧ (v.pick = .fixed none ∨ 0 < u.lo) ∧ price u v ≤ 713136865/1000000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 9600000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (512/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (72584/100000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.72584 ≤ t) (ht' : t ≤ 0.799) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : ∀ m : Method, let v := plane m
      k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hprices : ∀ a : Option TiltPrice, (a ≠ none → 0 < τ) → 25/31*s - p - 94/1953*k ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2*a.elim (0 : ℚ) TiltPrice.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.75532*q - p + 0.75532*s ≤ 0.713136865 := by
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
  let A := (75532/100000-v.y*(94/125))/(25/31)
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
