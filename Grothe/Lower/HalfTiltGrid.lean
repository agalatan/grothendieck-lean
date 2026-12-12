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
`research/conjecture-K/code/cubic-support-codex-c71e/verify.py --current` to replay
the outward rounding of those prices and the grid in exact arithmetic.

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1309 and codex-6832, #1367.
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
  ⟨0, 0.014, 0.797, [
    ⟨0.742, 0.759162, none, ⟨0.02, 1.322099342⟩, 0.202⟩,
    ⟨0.759162, 0.797, none, ⟨0.02, 1.322099342⟩, 0.949⟩]⟩,
  ⟨0.014, 0.118, 0.797, [
    ⟨0.742, 0.797, some 0, ⟨0.02, 1.322099342⟩, 0.459⟩]⟩,
  ⟨0.118, 0.212, 0.797, [
    ⟨0.742, 0.797, some 1, ⟨0.13, 1.345988904⟩, 0.432⟩]⟩,
  ⟨0.212, 0.25, 0.797, [
    ⟨0.742, 0.797, some 2, ⟨0.17, 1.362843766⟩, 0.43⟩]⟩,
  ⟨0.25, 0.273, 0.797, [
    ⟨0.742, 0.797, some 2, ⟨0.22, 1.389430551⟩, 0.306⟩]⟩,
  ⟨0.273, 0.311, 0.797, [
    ⟨0.742, 0.79042, some 3, ⟨0.22, 1.389430551⟩, 0.388⟩,
    ⟨0.79042, 0.797, some 3, ⟨0.22, 1.389430551⟩, 0.727⟩]⟩,
  ⟨0.311, 0.328, 0.797, [
    ⟨0.742, 0.781197, some 3, ⟨0.25, 1.408106867⟩, 0.333⟩,
    ⟨0.781197, 0.789785, some 3, ⟨0.25, 1.408106867⟩, 0.623⟩,
    ⟨0.789785, 0.797, some 3, ⟨0.25, 1.408106867⟩, 0.723⟩]⟩,
  ⟨0.328, 0.344, 0.797, [
    ⟨0.742, 0.781674, some 4, ⟨0.26, 1.414758966⟩, 0.336⟩,
    ⟨0.781674, 0.788559, some 4, ⟨0.26, 1.414758966⟩, 0.618⟩,
    ⟨0.788559, 0.797, some 4, ⟨0.26, 1.414758966⟩, 0.715⟩]⟩,
  ⟨0.344, 0.36, 0.797, [
    ⟨0.742, 0.771645, some 4, ⟨0.28, 1.428676313⟩, 0.276⟩,
    ⟨0.771645, 0.779196, some 4, ⟨0.28, 1.428676313⟩, 0.5⟩,
    ⟨0.779196, 0.783157, some 4, ⟨0.28, 1.428676313⟩, 0.548⟩,
    ⟨0.783157, 0.797, some 4, ⟨0.27, 1.421616919⟩, 0.781⟩]⟩,
  ⟨0.36, 0.388, 0.797, [
    ⟨0.742, 0.766493, some 5, ⟨0.313, 1.453347409⟩, 0.163⟩,
    ⟨0.766493, 0.774798, some 5, ⟨0.29, 1.435932793⟩, 0.442⟩,
    ⟨0.774798, 0.776721, some 5, ⟨0.29, 1.435932793⟩, 0.504⟩,
    ⟨0.776721, 0.784768, some 5, ⟨0.29, 1.435932793⟩, 0.565⟩,
    ⟨0.784768, 0.797, some 5, ⟨0.29, 1.435932793⟩, 0.949⟩]⟩,
  ⟨0.388, 0.423, 0.796778, [
    ⟨0.742, 0.760361, some 6, ⟨0.313, 1.453347409⟩, 0.209⟩,
    ⟨0.760361, 0.775788, some 6, ⟨0.313, 1.453347409⟩, 0.411⟩,
    ⟨0.775788, 0.796778, some 5, ⟨0.313, 1.453347409⟩, 0.949⟩]⟩,
  ⟨0.423, 0.443, 0.778762, [
    ⟨0.742, 0.75283, some 7, ⟨0.313, 1.453347409⟩, 0.164⟩,
    ⟨0.75283, 0.761807, some 7, ⟨0.313, 1.453347409⟩, 0.282⟩,
    ⟨0.761807, 0.778762, some 7, ⟨0.313, 1.453347409⟩, 0.494⟩]⟩,
  ⟨0.443, 0.451, 0.767561, [
    ⟨0.742, 0.762847, some 8, ⟨0.313, 1.453347409⟩, 0.223⟩,
    ⟨0.762847, 0.767561, some 8, ⟨0.313, 1.453347409⟩, 0.378⟩]⟩,
  ⟨0.451, 0.452, 0.762888, [
    ⟨0.742, 0.762437, some 8, ⟨0.313, 1.453347409⟩, 0.221⟩,
    ⟨0.762437, 0.762888, some 8, ⟨0.313, 1.453347409⟩, 0.3⟩]⟩,
  ⟨0.452, 0.4527, 0.762296, [
    ⟨0.742, 0.762103, some 8, ⟨0.313, 1.453347409⟩, 0.219⟩,
    ⟨0.762103, 0.762296, some 8, ⟨0.313, 1.453347409⟩, 0.264⟩]⟩,
  ⟨0.4527, 0.4532, 0.76188, [
    ⟨0.742, 0.761842, some 8, ⟨0.313, 1.453347409⟩, 0.217⟩,
    ⟨0.761842, 0.76188, some 8, ⟨0.313, 1.453347409⟩, 0.244⟩]⟩,
  ⟨0.4532, 0.4537, 0.761583, [
    ⟨0.742, 0.761571, some 8, ⟨0.313, 1.453347409⟩, 0.216⟩,
    ⟨0.761571, 0.761583, some 8, ⟨0.313, 1.453347409⟩, 0.226⟩]⟩,
  ⟨0.4537, 0.45417, 0.761285, [
    ⟨0.742, 0.761285, some 8, ⟨0.313, 1.453347409⟩, 0.211⟩]⟩,
  ⟨0.45417, 0.4547, 0.761005, [
    ⟨0.742, 0.761005, some 8, ⟨0.313, 1.453347409⟩, 0.195⟩]⟩,
  ⟨0.4547, 0.4553, 0.760688, [
    ⟨0.742, 0.760688, some 8, ⟨0.313, 1.453347409⟩, 0.177⟩]⟩,
  ⟨0.4553, 0.4562, 0.760329, [
    ⟨0.742, 0.760329, some 8, ⟨0.313, 1.453347409⟩, 0.153⟩]⟩,
  ⟨0.4562, 0.4576, 0.75979, [
    ⟨0.742, 0.75979, some 8, ⟨0.313, 1.453347409⟩, 0.118⟩]⟩,
  ⟨0.4576, 0.46, 0.758947, [
    ⟨0.742, 0.758947, some 8, ⟨0.313, 1.453347409⟩, 0.062⟩]⟩,
  ⟨0.46, 0.469, 0.757495, [
    ⟨0.742, 0.757495, some 9, ⟨0.313, 1.453347409⟩, 0⟩]⟩,
  ⟨0.469, 0.48, 0.751956, [
    ⟨0.742, 0.751956, some 9, ⟨0.313, 1.453347409⟩, 0⟩]⟩,
  ⟨0.48, 0.485, 0.744982, [
    ⟨0.742, 0.744982, some 9, ⟨0.313, 1.453347409⟩, 0⟩]⟩
]

/-- The disk bound may shorten a strip at large remote norms. -/
private def coversEnd (u : Strip) : Prop :=
  797/1000 ≤ u.last ∨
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
  let A := (3019/4000-v.y*(94/125))/(25/31)
  quadMax 0 (-2*(A*row04.ell+v.y*(8129036/10000000))) (1-A*(94/1953)) v.lo v.hi +
    quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B) (A*v.r1-2*v.y*v.trial.w)
      (A*v.r2+v.y*(752/1000)) u.lo u.hi +
    2*(A*row04.beta+v.y*(1346442/10000000))^2/(3019/4000+A*(94/1953))

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 949/1000 ∧ (v.pick = none ∨ 0 < u.lo) ∧ price u v ≤ 71313892/100000000

private instance (u : Strip) (v : Cell) : Decidable (valid u v) := by
  unfold valid
  infer_instance

set_option maxHeartbeats 10000000 in
private theorem grid_checked :
    chainTo Strip.lo Strip.hi 0 (485/1000) grid = true ∧
    grid.all (fun u => decide (coversEnd u) && chainTo Cell.lo Cell.hi (742/1000) u.last u.cells &&
      u.cells.all (fun v => decide (valid u v))) = true := by
  decide +kernel

/-- Cover the gap between the transported scalar envelope and the upper profiles. -/
theorem grid_bound {t p q s k z τ : ℝ}
    (ht : 0.742 ≤ t) (ht' : t ≤ 0.797) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q) (hk : k ≤ 1 - t^2 - q)
    (hprices : ∀ a : TiltPrice, 0 < τ → 25/31*s - p - 94/1953*k ≤
      (a.intercept : ℝ) - 2*a.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.75475*q - p + 0.75475*s ≤ 0.71313892 := by
  have hu' : τ ≤ 0.485 := by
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
  let A := (3019/4000-v.y*(94/125))/(25/31)
  have hT := quadVal_le_quadMax 0 (-2*(A*row04.ell+v.y*(8129036/10000000)))
    (1-A*(94/1953)) _ _ t hv1 hv2
  have hU := quadVal_le_quadMax (A*(v.r0+capPad+94/1953)+v.y*v.trial.B)
    (A*v.r1-2*v.y*v.trial.w) (A*v.r2+v.y*(752/1000)) _ _ τ hl hh
  dsimp only [price, A] at hT hU htarget
  push_cast at hT hU htarget
  norm_num at hT hU htarget ⊢
  linarith only [hT, hU, htarget]

end Grothe.LowerAnalytic.HalfTilt
