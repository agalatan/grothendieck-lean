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
    ⟨0.731, 0.799, .fixed none, ⟨0.06, 1.3268031905⟩, 0.364, .projection⟩]⟩,
  ⟨0.09, 0.19, 0.799, [
    ⟨0.731, 0.749833, .fixed (some 0), ⟨0.06, 1.3268031905⟩, 0.072, .projection⟩,
    ⟨0.749833, 0.789845, .fixed (some 0), ⟨0.07, 1.3287039463⟩, 0.42, .projection⟩,
    ⟨0.789845, 0.799, .fixed (some 0), ⟨0.095, 1.334697578⟩, 0.714, .projection⟩]⟩,
  ⟨0.19, 0.225, 0.799, [
    ⟨0.731, 0.799, .fixed (some 0), ⟨0.16, 1.358248698⟩, 0.364, .projection⟩]⟩,
  ⟨0.225, 0.26, 0.799, [
    ⟨0.731, 0.799, .fixed (some 1), ⟨0.17, 1.362843766⟩, 0.364, .projection⟩]⟩,
  ⟨0.26, 0.285, 0.799, [
    ⟨0.731, 0.794425, .fixed (some 1), ⟨0.21, 1.3836469201⟩, 0.288, .small⟩,
    ⟨0.794425, 0.799, .fixed (some 1), ⟨0.21, 1.3836469201⟩, 0.714, .small⟩]⟩,
  ⟨0.285, 0.31, 0.799, [
    ⟨0.731, 0.787715, .fixed (some 2), ⟨0.23, 1.3954381305⟩, 0.244, .small⟩,
    ⟨0.787715, 0.799, .fixed (some 2), ⟨0.225, 1.3924066335⟩, 0.694, .small⟩]⟩,
  ⟨0.31, 0.3275, 0.799, [
    ⟨0.731, 0.777033, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.174, .small⟩,
    ⟨0.777033, 0.785414, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.534, .small⟩,
    ⟨0.785414, 0.787278, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.602, .small⟩,
    ⟨0.787278, 0.789844, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.632, .small⟩,
    ⟨0.789844, 0.792727, .fixed (some 2), ⟨0.25, 1.4081068661⟩, 0.656, .small⟩,
    ⟨0.792727, 0.799, .fixed (some 2), ⟨0.245, 1.4048594047⟩, 0.772, .small⟩]⟩,
  ⟨0.3275, 0.345, 0.799, [
    ⟨0.731, 0.776805, .fixed (some 3), ⟨0.265, 1.4181624873⟩, 0.172, .small⟩,
    ⟨0.776805, 0.785432, .fixed (some 3), ⟨0.255, 1.4114069062⟩, 0.532, .small⟩,
    ⟨0.785432, 0.79275, .fixed (some 3), ⟨0.255, 1.4114069062⟩, 0.638, .small⟩,
    ⟨0.79275, 0.799, .fixed (some 3), ⟨0.255, 1.4114069062⟩, 0.754, .small⟩]⟩,
  ⟨0.345, 0.359474, 0.799, [
    ⟨0.731, 0.767211, .fixed (some 3), ⟨0.282, 1.4301119797⟩, 0.108, .small⟩,
    ⟨0.767211, 0.773811, .fixed (some 3), ⟨0.282, 1.4301119797⟩, 0.392, .small⟩,
    ⟨0.773811, 0.775258, .fixed (some 3), ⟨0.282, 1.4301119797⟩, 0.446, .small⟩,
    ⟨0.775258, 0.776871, .fixed (some 3), ⟨0.282, 1.4301119797⟩, 0.466, .small⟩,
    ⟨0.776871, 0.784068, .fixed (some 3), ⟨0.28, 1.4286763123⟩, 0.524, .small⟩,
    ⟨0.784068, 0.799, .fixed (some 3), ⟨0.275, 1.4251217088⟩, 0.672, .small⟩]⟩,
  ⟨0.359474, 0.38, 0.799, [
    ⟨0.731, 0.76685, .fixed (some 4), ⟨0.29, 1.4359327922⟩, 0.106, .small⟩,
    ⟨0.76685, 0.77383, .fixed (some 4), ⟨0.282, 1.4301119797⟩, 0.39, .small⟩,
    ⟨0.77383, 0.77562, .fixed (some 4), ⟨0.282, 1.4301119797⟩, 0.448, .small⟩,
    ⟨0.77562, 0.779402, .fixed (some 4), ⟨0.282, 1.4301119797⟩, 0.486, .small⟩,
    ⟨0.779402, 0.799, .fixed (some 4), ⟨0.282, 1.4301119797⟩, 0.64, .small⟩]⟩,
  ⟨0.38, 0.393, 0.799, [
    ⟨0.731, 0.757295, .fixed (some 4), ⟨0.313, 1.4533474085⟩, 0.056, .middle⟩,
    ⟨0.757295, 0.780298, .fixed (some 4), ⟨0.313, 1.4533474085⟩, 0.37, .small⟩,
    ⟨0.780298, 0.799, .fixed (some 4), ⟨0.305, 1.4471776775⟩, 0.732, .small⟩]⟩,
  ⟨0.393, 0.424, 0.794324, [
    ⟨0.731, 0.753501, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.032, .middle⟩,
    ⟨0.753501, 0.773378, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.31, .middle⟩,
    ⟨0.773378, 0.794324, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.694, .small⟩]⟩,
  ⟨0.424, 0.4425, 0.778218, [
    ⟨0.731, 0.750817, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.014, .middle⟩,
    ⟨0.750817, 0.763485, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.228, .middle⟩,
    ⟨0.763485, 0.778218, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.406, .middle⟩]⟩,
  ⟨0.4425, 0.455, 0.767849, [
    ⟨0.731, 0.757302, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.056, .middle⟩,
    ⟨0.757302, 0.767849, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.296, .middle⟩]⟩,
  ⟨0.455, 0.4675, 0.760509, [
    ⟨0.731, 0.760509, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.01, .middle⟩]⟩,
  ⟨0.4675, 0.48, 0.75289, [
    ⟨0.731, 0.75289, .fixed (some 7), ⟨0.025, 1.3224312673⟩, 0, .middle⟩]⟩,
  ⟨0.48, 0.512, 0.744982, [
    ⟨0.731, 0.744982, .base, ⟨0.025, 1.3224312673⟩, 0, .middle⟩]⟩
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
  let A := (7556/10000-v.y*(94/125))/(25/31)
  let L := A*(94/1953)
  let f := plane v.method
  quadMax 0 (-2*(A*row04.ell+v.y*0.8129036+L*f.a)) (1-L*f.r) v.lo v.hi +
    quadMax (A*(v.r0+capPad)+L*f.D+v.y*v.trial.B) (A*v.r1-L*f.c-2*v.y*v.trial.w)
      (A*v.r2+v.y*0.752) u.lo u.hi +
    2*(A*row04.beta+v.y*0.1346442-L*f.b/2)^2/(7556/10000+L*f.r)

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 933/1000 ∧ (v.pick = .fixed none ∨ 0 < u.lo) ∧ price u v ≤ 3565681/5000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 8600000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (512/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (731/1000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.731 ≤ t) (ht' : t ≤ 0.799) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : ∀ m : Method, let v := plane m
      k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hprices : ∀ a : Option TiltPrice, (a ≠ none → 0 < τ) → 25/31*s - p - 94/1953*k ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2*a.elim (0 : ℚ) TiltPrice.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.7556*q - p + 0.7556*s ≤ 0.7131362 := by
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
  let A := (7556/10000-v.y*(94/125))/(25/31)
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
