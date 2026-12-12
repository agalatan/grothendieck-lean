import Grothe.Lower.Basic
import Grothe.Lower.HalfTiltNode
import Grothe.LowerAnalytic.HalfTiltBlend

/-!
# Middle amplitudes from the current cubic rows and fixed Gaussian trials

Each strip fixes a range of remote norms `τ`. In each amplitude cell we use
one old row together with a trial at a specified remote radius `w` for the
new witness. Completing the square after mixing leaves a sum of quadratics
in `t` and `τ`. Both maxima and both covers are checked here.

The conditional input `GridTrials` includes the Rice integral prices. Run
`research/conjecture-K/code/cubic-envelope-codex-c71e/verify.py` to replay
the outward rounding of those prices and the grid in exact arithmetic.

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1296.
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
  ⟨0.000, 0.100, 0.789, [
    ⟨0.757, 0.789, none, ⟨0.035, 1.323322⟩, 0.502⟩]⟩,
  ⟨0.100, 0.150, 0.789, [
    ⟨0.757, 0.789, none, ⟨0.100, 1.336110⟩, 0.587⟩]⟩,
  ⟨0.150, 0.220, 0.789, [
    ⟨0.757, 0.789, some .low, ⟨0.100, 1.336110⟩, 0.424⟩]⟩,
  ⟨0.220, 0.270, 0.789, [
    ⟨0.757, 0.789, some .low, ⟨0.190, 1.372773⟩, 0.643⟩]⟩,
  ⟨0.270, 0.290, 0.789, [
    ⟨0.757, 0.78705, some .third, ⟨0.207, 1.381959⟩, 0.764⟩,
    ⟨0.78705, 0.789, some .low, ⟨0.207, 1.381959⟩, 0.916⟩]⟩,
  ⟨0.290, 0.310, 0.789, [
    ⟨0.757, 0.78599, some .third, ⟨0.227, 1.393615⟩, 0.761⟩,
    ⟨0.78599, 0.789, some .third, ⟨0.227, 1.393615⟩, 0.911⟩]⟩,
  ⟨0.310, 0.320, 0.789, [
    ⟨0.757, 0.78666, some .third, ⟨0.240, 1.401668⟩, 0.763⟩,
    ⟨0.78666, 0.789, some .third, ⟨0.240, 1.401668⟩, 0.955⟩]⟩,
  ⟨0.320, 0.330, 0.789, [
    ⟨0.757, 0.78464, some .third, ⟨0.250, 1.408109⟩, 0.757⟩,
    ⟨0.78464, 0.789, some .third, ⟨0.250, 1.408109⟩, 0.919⟩]⟩,
  ⟨0.330, 0.345, 0.789, [
    ⟨0.757, 0.77822, some .third, ⟨0.260, 1.414762⟩, 0.739⟩,
    ⟨0.77822, 0.789, some .third, ⟨0.260, 1.414762⟩, 0.842⟩]⟩,
  ⟨0.345, 0.355, 0.789, [
    ⟨0.757, 0.77358, some .third, ⟨0.280, 1.428679⟩, 0.706⟩,
    ⟨0.77358, 0.78097, some .third, ⟨0.270, 1.421619⟩, 0.794⟩,
    ⟨0.78097, 0.789, some .third, ⟨0.270, 1.421619⟩, 0.944⟩]⟩,
  ⟨0.355, 0.360, 0.789, [
    ⟨0.757, 0.77206, some .third, ⟨0.280, 1.428679⟩, 0.721⟩,
    ⟨0.77206, 0.78777, some .third, ⟨0.280, 1.428679⟩, 0.809⟩,
    ⟨0.78777, 0.789, none, ⟨0.280, 1.428679⟩, 0.994⟩]⟩,
  ⟨0.360, 0.363, 0.789, [
    ⟨0.757, 0.76976, some .third, ⟨0.285, 1.432283⟩, 0.715⟩,
    ⟨0.76976, 0.77746, some .third, ⟨0.285, 1.432283⟩, 0.773⟩,
    ⟨0.77746, 0.789, none, ⟨0.280, 1.428679⟩, 0.921⟩]⟩,
  ⟨0.363, 0.364, 0.789, [
    ⟨0.757, 0.76868, some .third, ⟨0.285, 1.432283⟩, 0.712⟩,
    ⟨0.76868, 0.77020, some .third, ⟨0.285, 1.432283⟩, 0.749⟩,
    ⟨0.77020, 0.77554, some .third, ⟨0.285, 1.432283⟩, 0.769⟩,
    ⟨0.77554, 0.789, none, ⟨0.285, 1.432283⟩, 0.870⟩]⟩,
  ⟨0.364, 0.373, 0.789, [
    ⟨0.757, 0.78158, some .high, ⟨0.295, 1.439636⟩, 0.455⟩,
    ⟨0.78158, 0.789, some .high, ⟨0.285, 1.432283⟩, 0.994⟩]⟩,
  ⟨0.373, 0.380, 0.789, [
    ⟨0.757, 0.76845, some .high, ⟨0.305, 1.447180⟩, 0.376⟩,
    ⟨0.76845, 0.789, some .high, ⟨0.295, 1.439636⟩, 0.759⟩]⟩,
  ⟨0.380, 0.400, 0.789, [
    ⟨0.757, 0.78089, none, ⟨0.305, 1.447180⟩, 0.451⟩,
    ⟨0.78089, 0.789, none, ⟨0.305, 1.447180⟩, 0.994⟩]⟩,
  ⟨0.400, 0.450, 0.789, [
    ⟨0.757, 0.78351, none, ⟨0.313, 1.453350⟩, 0.467⟩,
    ⟨0.78351, 0.789, none, ⟨0.313, 1.453350⟩, 0.994⟩]⟩,
  ⟨0.450, 0.455, 0.76348, [
    ⟨0.757, 0.76348, none, ⟨0.313, 1.453350⟩, 0.358⟩]⟩,
  ⟨0.455, 0.456, 0.76051, [
    ⟨0.757, 0.76051, none, ⟨0.313, 1.453350⟩, 0.318⟩]⟩,
  ⟨0.456, 0.457, 0.75991, [
    ⟨0.757, 0.75991, none, ⟨0.313, 1.453350⟩, 0.254⟩]⟩,
  ⟨0.457, 0.458, 0.75931, [
    ⟨0.757, 0.75931, none, ⟨0.313, 1.453350⟩, 0.213⟩]⟩,
  ⟨0.458, 0.459, 0.75871, [
    ⟨0.757, 0.75871, none, ⟨0.313, 1.453350⟩, 0.180⟩]⟩,
  ⟨0.459, 0.460, 0.75811, [
    ⟨0.757, 0.75811, none, ⟨0.313, 1.453350⟩, 0.152⟩]⟩,
  ⟨0.460, 0.461, 0.75750, [
    ⟨0.757, 0.75750, none, ⟨0.313, 1.453350⟩, 0.127⟩]⟩
]

/-- The disk bound may shorten a strip at large remote norms. -/
private def coversEnd (u : Strip) : Prop :=
  789/1000 ≤ u.last ∨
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

private def Cell.row (v : Cell) : Row := v.pick.elim row04 TiltPrice.row
private def Cell.cut (v : Cell) : ℚ := v.pick.elim 0 TiltPrice.cut
private def Cell.r0 (v : Cell) : ℚ := v.pick.elim row04.cap TiltPrice.intercept
private def Cell.r1 (v : Cell) : ℚ := v.pick.elim 0 fun a ↦ -2 * a.radius
private def Cell.r2 (v : Cell) : ℚ := v.pick.elim 0 fun _ ↦ 25/31

/-- Upper bound on the whole rectangle after the common square completion. -/
private def price (u : Strip) (v : Cell) : ℚ :=
  let A := (7523/10000-v.y*(94/125))/(25/31)
  quadMax 0 (-2*(A*v.row.ell+v.y*(8129036/10000000))) (1-A*(94/1953)) v.lo v.hi +
    quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B) (A*v.r1-2*v.y*v.trial.w)
      (A*v.r2+v.y*(752/1000)) u.lo u.hi +
    2*(A*v.row.beta+v.y*(1346442/10000000))^2/(7523/10000+A*(94/1953))

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 994/1000 ∧ v.cut ≤ u.lo ∧ price u v ≤ 3565793481/5000000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 6400000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (461/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (757/1000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.757 ≤ t) (ht' : t ≤ 0.789) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q) (hk : k ≤ 1 - t^2 - q)
    (hprices : ∀ a : TiltPrice, (a.cut : ℝ) ≤ τ → 25/31*s - p - 94/1953*k ≤
      (a.intercept : ℝ) - 2*a.radius*τ + 25/31*τ^2 + capPad - 2*a.row.ell*t - 2*a.row.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.7523*q - p + 0.7523*s ≤ 0.7131586962 := by
  have hu' : τ ≤ 0.461 := by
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
      (v.r0 + v.r1*τ + v.r2*τ^2 + capPad) - 2*v.row.ell*t - 2*v.row.beta*z := by
    cases hr : v.pick with
    | none => simpa [Cell.row, Cell.r0, Cell.r1, Cell.r2, hr] using h4
    | some a =>
      have hcut : a.cut ≤ u.lo := by simpa [Cell.cut, hr] using huse
      have h := hprices a ((Rat.cast_le.mpr hcut).trans hl)
      simp [Cell.row, Cell.r0, Cell.r1, Cell.r2, hr, sub_eq_add_neg] at h ⊢
      linarith only [h]
  have hy := (Rat.cast_le (K := ℝ)).mpr hy1
  push_cast at hy
  have hblend := blend_bound (Rat.cast_nonneg.mpr hy0) hy hp hz hk hrow htrial
  refine hblend.trans ?_
  have htarget := Rat.cast_le (K := ℝ) |>.mpr hmax
  let A := (7523/10000-v.y*(94/125))/(25/31)
  have hT := quadVal_le_quadMax 0 (-2*(A*v.row.ell+v.y*(8129036/10000000)))
    (1-A*(94/1953)) _ _ t hv1 hv2
  have hU := quadVal_le_quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B)
    (A*v.r1-2*v.y*v.trial.w) (A*v.r2+v.y*(752/1000)) _ _ τ hl hh
  dsimp only [price, A] at hT hU htarget
  push_cast at hT hU htarget
  norm_num at hT hU htarget ⊢
  linarith only [hT, hU, htarget]

end Grothe.LowerAnalytic.HalfTilt
