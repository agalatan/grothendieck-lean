import Grothe.Lower.Basic
import Grothe.Lower.HalfTiltNode
import Grothe.LowerAnalytic.HalfTiltBlend

/-!
# Middle amplitudes from the current cubic rows and fixed Gaussian trials

Each strip fixes a range of remote norms `τ`. In each amplitude cell we use
a fourth-row estimate and a trial at a specified remote radius `w` for the
new witness. Completing the square after mixing leaves a sum of quadratics
in `t` and `τ`. Both maxima and both covers are checked here.

The conditional input `GridTrials` includes the Rice integral prices. Run
`research/conjecture-K/code/cubic-support-codex-c71e/verify.py` to replay
the outward rounding of those prices and the grid in exact arithmetic.

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1309.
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
  pick : Option TiltPrice
  trial : GridTrial
  y : ℚ

private structure Strip where
  lo : ℚ
  hi : ℚ
  last : ℚ
  cells : List Cell

private def grid : List Strip := [
  ⟨0, 0.052, 0.795, [
    ⟨0.746, 0.795, none, ⟨0.02, 1.322099343⟩, 0.446⟩]⟩,
  ⟨0.052, 0.087, 0.795, [
    ⟨0.746, 0.795, none, ⟨0.05, 1.325190305⟩, 0.446⟩]⟩,
  ⟨0.087, 0.15, 0.795, [
    ⟨0.746, 0.784256, some 0, ⟨0.05, 1.325190305⟩, 0.381⟩,
    ⟨0.784256, 0.795, some 0, ⟨0.08, 1.330889995⟩, 0.68⟩]⟩,
  ⟨0.15, 0.213, 0.795, [
    ⟨0.746, 0.795, some 0, ⟨0.14, 1.349816915⟩, 0.446⟩]⟩,
  ⟨0.213, 0.276, 0.795, [
    ⟨0.746, 0.795, some 1, ⟨0.17, 1.362843767⟩, 0.346⟩]⟩,
  ⟨0.276, 0.298, 0.795, [
    ⟨0.746, 0.795, some 2, ⟨0.207, 1.381956188⟩, 0.445⟩]⟩,
  ⟨0.298, 0.323, 0.795, [
    ⟨0.746, 0.787828, some 2, ⟨0.24, 1.401665086⟩, 0.402⟩,
    ⟨0.787828, 0.795, some 2, ⟨0.24, 1.401665086⟩, 0.702⟩]⟩,
  ⟨0.323, 0.341, 0.795, [
    ⟨0.746, 0.783678, some 3, ⟨0.25, 1.408106867⟩, 0.377⟩,
    ⟨0.783678, 0.795, some 3, ⟨0.25, 1.408106867⟩, 0.676⟩]⟩,
  ⟨0.341, 0.357, 0.795, [
    ⟨0.746, 0.778308, some 3, ⟨0.28, 1.428676313⟩, 0.345⟩,
    ⟨0.778308, 0.795, some 3, ⟨0.27, 1.421616919⟩, 0.643⟩]⟩,
  ⟨0.357, 0.382, 0.795, [
    ⟨0.746, 0.772924, some 4, ⟨0.29, 1.435932793⟩, 0.313⟩,
    ⟨0.772924, 0.789632, some 4, ⟨0.28, 1.428676313⟩, 0.577⟩,
    ⟨0.789632, 0.795, some 4, ⟨0.28, 1.428676313⟩, 0.713⟩]⟩,
  ⟨0.382, 0.4, 0.795, [
    ⟨0.746, 0.760337, some 4, ⟨0.313, 1.453347409⟩, 0.238⟩,
    ⟨0.760337, 0.795, some 4, ⟨0.31, 1.451019909⟩, 0.533⟩]⟩,
  ⟨0.4, 0.425, 0.790822, [
    ⟨0.746, 0.769433, some 5, ⟨0.313, 1.453347409⟩, 0.292⟩,
    ⟨0.769433, 0.790822, some 5, ⟨0.313, 1.453347409⟩, 0.563⟩]⟩,
  ⟨0.425, 0.447, 0.777672, [
    ⟨0.746, 0.762756, some 6, ⟨0.313, 1.453347409⟩, 0.252⟩,
    ⟨0.762756, 0.777672, some 6, ⟨0.313, 1.453347409⟩, 0.443⟩]⟩,
  ⟨0.447, 0.4485, 0.765238, [
    ⟨0.746, 0.76342, some 7, ⟨0.313, 1.453347409⟩, 0.256⟩,
    ⟨0.76342, 0.765238, some 7, ⟨0.313, 1.453347409⟩, 0.371⟩]⟩,
  ⟨0.4485, 0.45, 0.76436, [
    ⟨0.746, 0.763239, some 7, ⟨0.313, 1.453347409⟩, 0.255⟩,
    ⟨0.763239, 0.76436, some 7, ⟨0.313, 1.453347409⟩, 0.365⟩]⟩,
  ⟨0.45, 0.4515, 0.763478, [
    ⟨0.746, 0.762797, some 7, ⟨0.313, 1.453347409⟩, 0.252⟩,
    ⟨0.762797, 0.763478, some 7, ⟨0.313, 1.453347409⟩, 0.357⟩]⟩,
  ⟨0.4515, 0.4526, 0.762592, [
    ⟨0.746, 0.762364, some 7, ⟨0.313, 1.453347409⟩, 0.25⟩,
    ⟨0.762364, 0.762592, some 7, ⟨0.313, 1.453347409⟩, 0.301⟩]⟩,
  ⟨0.4526, 0.4534, 0.76194, [
    ⟨0.746, 0.76194, some 7, ⟨0.313, 1.453347409⟩, 0.247⟩]⟩,
  ⟨0.4534, 0.4543, 0.761464, [
    ⟨0.746, 0.761464, some 7, ⟨0.313, 1.453347409⟩, 0.236⟩]⟩,
  ⟨0.4543, 0.45555, 0.760927, [
    ⟨0.746, 0.760927, some 7, ⟨0.313, 1.453347409⟩, 0.201⟩]⟩,
  ⟨0.45555, 0.45705, 0.76018, [
    ⟨0.746, 0.76018, some 7, ⟨0.313, 1.453347409⟩, 0.164⟩]⟩,
  ⟨0.45705, 0.45855, 0.759279, [
    ⟨0.746, 0.759279, some 7, ⟨0.313, 1.453347409⟩, 0.129⟩]⟩,
  ⟨0.45855, 0.46005, 0.758374, [
    ⟨0.746, 0.758374, some 7, ⟨0.313, 1.453347409⟩, 0.096⟩]⟩,
  ⟨0.46005, 0.46905, 0.757465, [
    ⟨0.746, 0.757465, some 7, ⟨0.313, 1.453347409⟩, 0⟩]⟩,
  ⟨0.46905, 0.479, 0.751925, [
    ⟨0.746, 0.751925, some 7, ⟨0.313, 1.453347409⟩, 0⟩]⟩
]

/-- The disk bound may shorten a strip at large remote norms. -/
private def coversEnd (u : Strip) : Prop :=
  795/1000 ≤ u.last ∨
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

private def Cell.r0 (v : Cell) : ℚ := v.pick.elim row04.cap TiltPrice.intercept
private def Cell.r1 (v : Cell) : ℚ := v.pick.elim 0 fun a ↦ -2 * a.radius
private def Cell.r2 (v : Cell) : ℚ := v.pick.elim 0 fun _ ↦ 25/31

/-- Upper bound on the whole rectangle after the common square completion. -/
private def price (u : Strip) (v : Cell) : ℚ :=
  let A := (7543/10000-v.y*(94/125))/(25/31)
  quadMax 0 (-2*(A*row04.ell+v.y*(8129036/10000000))) (1-A*(94/1953)) v.lo v.hi +
    quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B) (A*v.r1-2*v.y*v.trial.w)
      (A*v.r2+v.y*(752/1000)) u.lo u.hi +
    2*(A*row04.beta+v.y*(1346442/10000000))^2/(7543/10000+A*(94/1953))

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 957/1000 ∧ (v.pick = none ∨ 0 < u.lo) ∧ price u v ≤ 71314123/100000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 6400000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (479/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (746/1000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.746 ≤ t) (ht' : t ≤ 0.795) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q) (hk : k ≤ 1 - t^2 - q)
    (hprices : ∀ a : TiltPrice, 0 < τ → 25/31*s - p - 94/1953*k ≤
      (a.intercept : ℝ) - 2*a.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.7543*q - p + 0.7543*s ≤ 0.71314123 := by
  have hu' : τ ≤ 0.479 := by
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
    | none => simpa [Cell.r0, Cell.r1, Cell.r2, hr] using h4
    | some a =>
      have hcut : 0 < u.lo := by simpa [hr] using huse
      have h := hprices a ((Rat.cast_pos.mpr hcut).trans_le hl)
      simp [Cell.r0, Cell.r1, Cell.r2, hr, sub_eq_add_neg] at h ⊢
      linarith only [h]
  have hy := (Rat.cast_le (K := ℝ)).mpr hy1
  push_cast at hy
  have hblend := blend_bound (Rat.cast_nonneg.mpr hy0) hy hp hz hk hrow htrial
  refine hblend.trans ?_
  have htarget := Rat.cast_le (K := ℝ) |>.mpr hmax
  let A := (7543/10000-v.y*(94/125))/(25/31)
  have hT := quadVal_le_quadMax 0 (-2*(A*row04.ell+v.y*(8129036/10000000)))
    (1-A*(94/1953)) _ _ t hv1 hv2
  have hU := quadVal_le_quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B)
    (A*v.r1-2*v.y*v.trial.w) (A*v.r2+v.y*(752/1000)) _ _ τ hl hh
  dsimp only [price, A] at hT hU htarget
  push_cast at hT hU htarget
  norm_num at hT hU htarget ⊢
  linarith only [hT, hU, htarget]

end Grothe.LowerAnalytic.HalfTilt
