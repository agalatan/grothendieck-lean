import Grothe.Lower.Basic
import Grothe.Lower.RowData03
import Grothe.Lower.RowData04
import Grothe.LowerAnalytic.HalfTiltBlend

/-!
# Middle amplitudes from the current cubic rows and fixed Gaussian trials

Each strip fixes a range of remote norms `τ`. In each amplitude cell we use
one old row together with a trial at a specified remote radius `w` for the
new witness. Completing the square after mixing leaves a sum of quadratics
in `t` and `τ`. Both maxima and both covers are checked here.

The conditional input `GridTrials` includes the Rice integral prices. Run
`research/conjecture-K/code/half-tilt-codex-4db8/verify_grid.py` to replay
the outward rounding of those prices and the grid in exact arithmetic.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

/-- The trial radius and an upper bound on the two expected moduli. -/
structure GridTrial where
  w : ℚ
  B : ℚ

private structure Cell where
  lo : ℚ
  hi : ℚ
  use3 : Bool
  trial : GridTrial
  y : ℚ

private structure Strip where
  lo : ℚ
  hi : ℚ
  cells : List Cell

private def grid : List Strip := [
  ⟨0.000, 0.100, [
    ⟨0.75840, 0.78900, false, ⟨0.035, 1.323322⟩, 0.583⟩]⟩,
  ⟨0.100, 0.170, [
    ⟨0.75840, 0.78900, false, ⟨0.100, 1.336110⟩, 0.583⟩]⟩,
  ⟨0.170, 0.205, [
    ⟨0.75840, 0.78645, false, ⟨0.138, 1.349033⟩, 0.497⟩,
    ⟨0.78645, 0.78900, false, ⟨0.138, 1.349033⟩, 1.000⟩]⟩,
  ⟨0.205, 0.226, [
    ⟨0.75840, 0.76731, false, ⟨0.161, 1.358700⟩, 0.381⟩,
    ⟨0.76731, 0.78900, false, ⟨0.161, 1.358700⟩, 0.589⟩]⟩,
  ⟨0.226, 0.228, [
    ⟨0.75840, 0.76541, true, ⟨0.161, 1.358700⟩, 0.704⟩,
    ⟨0.76541, 0.77285, false, ⟨0.165, 1.360518⟩, 0.457⟩,
    ⟨0.77285, 0.78900, false, ⟨0.165, 1.360518⟩, 0.849⟩]⟩,
  ⟨0.228, 0.244, [
    ⟨0.75840, 0.77005, true, ⟨0.165, 1.360518⟩, 0.721⟩,
    ⟨0.77005, 0.78620, true, ⟨0.165, 1.360518⟩, 0.800⟩,
    ⟨0.78620, 0.78900, false, ⟨0.173, 1.364273⟩, 1.000⟩]⟩,
  ⟨0.244, 0.273, [
    ⟨0.75840, 0.77596, true, ⟨0.190, 1.372773⟩, 0.738⟩,
    ⟨0.77596, 0.78900, true, ⟨0.190, 1.372773⟩, 0.828⟩]⟩,
  ⟨0.273, 0.295, [
    ⟨0.75840, 0.78605, true, ⟨0.207, 1.381959⟩, 0.766⟩,
    ⟨0.78605, 0.78900, true, ⟨0.207, 1.381959⟩, 0.896⟩]⟩,
  ⟨0.295, 0.316, [
    ⟨0.75840, 0.78451, true, ⟨0.227, 1.393615⟩, 0.762⟩,
    ⟨0.78451, 0.78900, true, ⟨0.227, 1.393615⟩, 0.873⟩]⟩,
  ⟨0.316, 0.337, [
    ⟨0.75840, 0.78236, true, ⟨0.250, 1.408109⟩, 0.756⟩,
    ⟨0.78236, 0.78900, true, ⟨0.250, 1.408109⟩, 0.876⟩]⟩,
  ⟨0.337, 0.352, [
    ⟨0.75840, 0.78023, true, ⟨0.270, 1.421619⟩, 0.750⟩,
    ⟨0.78023, 0.78900, true, ⟨0.270, 1.421619⟩, 0.863⟩]⟩,
  ⟨0.352, 0.362, [
    ⟨0.75840, 0.77460, true, ⟨0.280, 1.428679⟩, 0.734⟩,
    ⟨0.77460, 0.78900, true, ⟨0.280, 1.428679⟩, 0.857⟩]⟩,
  ⟨0.362, 0.370, [
    ⟨0.75840, 0.76717, true, ⟨0.290, 1.435935⟩, 0.713⟩,
    ⟨0.76717, 0.78019, true, ⟨0.290, 1.435935⟩, 0.775⟩,
    ⟨0.78019, 0.78900, false, ⟨0.280, 1.428679⟩, 1.000⟩]⟩,
  ⟨0.370, 0.377, [
    ⟨0.75840, 0.77095, false, ⟨0.290, 1.435935⟩, 0.403⟩,
    ⟨0.77095, 0.78900, false, ⟨0.290, 1.435935⟩, 0.817⟩]⟩,
  ⟨0.377, 0.457, [
    ⟨0.75840, 0.76831, false, ⟨0.313, 1.453350⟩, 0.387⟩,
    ⟨0.76831, 0.78900, false, ⟨0.313, 1.453350⟩, 0.653⟩]⟩,
  ⟨0.457, 0.459, [
    ⟨0.75840, 0.75940, false, ⟨0.313, 1.453350⟩, 0.282⟩]⟩
]

/-- The disk bound excludes large amplitudes in the final strip. -/
private def Strip.last (u : Strip) : ℚ :=
  if 457/1000 ≤ u.lo then 3797/5000 else 789/1000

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

private def Cell.row (v : Cell) : Row := if v.use3 then row03 else row04
private def Cell.r0 (v : Cell) : ℚ := if v.use3 then 1161927/1000000 else row04.cap
private def Cell.r1 (v : Cell) : ℚ := if v.use3 then -48/100 else 0
private def Cell.r2 (v : Cell) : ℚ := if v.use3 then 25/31 else 0

/-- Upper bound on the whole rectangle after the common square completion. -/
private def price (u : Strip) (v : Cell) : ℚ :=
  let A := (1-v.y)*(94/125/(25/31))
  quadMax 0 (-2*(A*v.row.ell+v.y*(8129036/10000000))) (1-A*(94/1953)) v.lo v.hi +
    quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B) (A*v.r1-2*v.y*v.trial.w)
      (A*v.r2+v.y*(752/1000)) u.lo u.hi +
    2*(A*v.row.beta+v.y*(1346442/10000000))^2/(94/125+A*(94/1953))

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 1 ∧ (v.use3 = true → 22/100 ≤ u.lo) ∧ price u v ≤ 891453589/1250000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 3200000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (459/1000) grid = true ∧
    grid.all (fun u => chainTo Cell.lo Cell.hi (474/625) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.7584 ≤ t) (ht' : t ≤ 0.789) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q) (hk : k ≤ 1 - t^2 - q)
    (h3 : 0.22 ≤ τ → 25/31*s - p - 94/1953*k ≤
      1.161927 - 0.48*τ + 25/31*τ^2 + capPad - 2*row03.ell*t - 2*row03.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.752*q - p + 0.752*s ≤ 0.7131628712 := by
  have hu' : τ ≤ 0.459 := by
    apply le_of_sq_le_sq _ (by norm_num)
    linarith only [hdisk, pow_le_pow_left₀ (by norm_num) ht 2, Real.pi_lt_d20]
  obtain ⟨u, hmem, hl, hh⟩ := chainTo_sound Strip.lo Strip.hi grid _ _ grid_checked.1 τ
    (by simpa using hu) (by norm_num at hu' ⊢; exact hu')
  obtain ⟨hchain, hcells⟩ := Bool.and_eq_true_iff.mp (List.all_eq_true.mp grid_checked.2 u hmem)
  have hend : t ≤ (u.last : ℝ) := by
    unfold Strip.last
    split
    · rename_i h
      have hcut := (Rat.cast_le (K := ℝ)).mpr h
      push_cast at hcut
      have hm := hcut.trans hl
      apply le_of_sq_le_sq _ (by norm_num)
      push_cast
      linarith only [hdisk, pow_le_pow_left₀ (by norm_num) hm 2, Real.pi_lt_d20]
    · norm_num
      linarith only [ht']
  obtain ⟨v, hvmem, hv1, hv2⟩ := chainTo_sound Cell.lo Cell.hi u.cells _ _ hchain t
    (by norm_num at ht ⊢; exact ht) hend
  obtain ⟨hy0, hy1, huse, hmax⟩ := of_decide_eq_true (List.all_eq_true.mp hcells v hvmem)
  have htrial := h6 v.trial (List.mem_flatMap.mpr ⟨u, hmem, List.mem_map.mpr ⟨v, hvmem, rfl⟩⟩)
  have hrow : 25/31*s - p - 94/1953*k ≤
      (v.r0 + v.r1*τ + v.r2*τ^2 + capPad) - 2*v.row.ell*t - 2*v.row.beta*z := by
    by_cases hr : v.use3 = true
    · have hlow := Rat.cast_le (K := ℝ) |>.mpr (huse hr)
      push_cast at hlow
      have h := h3 (by norm_num; linarith only [hlow, hl])
      norm_num [Cell.row, Cell.r0, Cell.r1, Cell.r2, hr] at h ⊢
      linarith only [h]
    · simpa [Cell.row, Cell.r0, Cell.r1, Cell.r2, hr] using h4
  have hblend := blend_bound (y := (v.y : ℝ)) (by exact_mod_cast hy0)
    (by exact_mod_cast hy1) hp hz hk hrow htrial
  refine hblend.trans ?_
  have htarget := Rat.cast_le (K := ℝ) |>.mpr hmax
  let A := (1-v.y)*(94/125/(25/31))
  have hT := quadVal_le_quadMax 0 (-2*(A*v.row.ell+v.y*(8129036/10000000)))
    (1-A*(94/1953)) _ _ t hv1 hv2
  have hU := quadVal_le_quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B)
    (A*v.r1-2*v.y*v.trial.w) (A*v.r2+v.y*(752/1000)) _ _ τ hl hh
  dsimp only [price, A] at hT hU htarget
  push_cast at hT hU htarget
  norm_num at hT hU htarget ⊢
  linarith only [hT, hU, htarget]

end Grothe.LowerAnalytic.HalfTilt
