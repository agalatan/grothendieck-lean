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
  ⟨0, 0.09625, 0.801, [
    ⟨0.726, 0.765914, .fixed none, ⟨0.065, 1.3277177381⟩, 0.128, .projection⟩,
    ⟨0.765914, 0.801, .fixed none, ⟨0.06, 1.3268031905⟩, 0.606, .projection⟩]⟩,
  ⟨0.09625, 0.19, 0.801, [
    ⟨0.726, 0.772953, .fixed (some 0), ⟨0.065, 1.3277177381⟩, 0.17, .projection⟩,
    ⟨0.772953, 0.801, .fixed (some 0), ⟨0.095, 1.334697578⟩, 0.648, .projection⟩]⟩,
  ⟨0.19, 0.225, 0.801, [
    ⟨0.726, 0.801, .fixed (some 0), ⟨0.16, 1.358248698⟩, 0.336, .projection⟩]⟩,
  ⟨0.225, 0.26, 0.801, [
    ⟨0.726, 0.795636, .fixed (some 1), ⟨0.165, 1.3605150958⟩, 0.304, .projection⟩,
    ⟨0.795636, 0.801, .fixed (some 1), ⟨0.18, 1.3676856728⟩, 0.75, .small⟩]⟩,
  ⟨0.26, 0.285, 0.801, [
    ⟨0.726, 0.792123, .fixed (some 1), ⟨0.21, 1.3836469201⟩, 0.228, .small⟩,
    ⟨0.792123, 0.801, .fixed (some 1), ⟨0.21, 1.3836469201⟩, 0.71, .small⟩]⟩,
  ⟨0.285, 0.31, 0.801, [
    ⟨0.726, 0.785511, .fixed (some 2), ⟨0.235, 1.3985244707⟩, 0.184, .small⟩,
    ⟨0.785511, 0.801, .fixed (some 2), ⟨0.225, 1.3924066335⟩, 0.682, .small⟩]⟩,
  ⟨0.31, 0.3275, 0.801, [
    ⟨0.726, 0.779427, .fixed (some 9), ⟨0.24, 1.4016650846⟩, 0.142, .small⟩,
    ⟨0.779427, 0.790758, .fixed (some 8), ⟨0.245, 1.4048594047⟩, 0.574, .small⟩,
    ⟨0.790758, 0.795657, .fixed (some 8), ⟨0.245, 1.4048594047⟩, 0.682, .small⟩,
    ⟨0.795657, 0.796188, .fixed (some 8), ⟨0.245, 1.4048594047⟩, 0.71, .small⟩,
    ⟨0.796188, 0.801, .fixed (some 2), ⟨0.245, 1.4048594047⟩, 0.786, .small⟩]⟩,
  ⟨0.3275, 0.33625, 0.801, [
    ⟨0.726, 0.776877, .fixed (some 9), ⟨0.26, 1.4147589655⟩, 0.126, .small⟩,
    ⟨0.776877, 0.788673, .fixed (some 9), ⟨0.255, 1.4114069062⟩, 0.542, .small⟩,
    ⟨0.788673, 0.801, .fixed (some 9), ⟨0.255, 1.4114069062⟩, 0.704, .small⟩]⟩,
  ⟨0.33625, 0.345, 0.801, [
    ⟨0.726, 0.774453, .fixed (some 3), ⟨0.265, 1.4181624873⟩, 0.11, .small⟩,
    ⟨0.774453, 0.785473, .fixed (some 3), ⟨0.265, 1.4181624873⟩, 0.506, .small⟩,
    ⟨0.785473, 0.796314, .fixed (some 3), ⟨0.26, 1.4147589655⟩, 0.652, .small⟩,
    ⟨0.796314, 0.801, .fixed (some 9), ⟨0.26, 1.4147589655⟩, 0.864, .small⟩]⟩,
  ⟨0.345, 0.3525, 0.801, [
    ⟨0.726, 0.772295, .fixed (some 10), ⟨0.275, 1.4251217088⟩, 0.096, .small⟩,
    ⟨0.772295, 0.782552, .fixed (some 10), ⟨0.27, 1.4216169184⟩, 0.472, .small⟩,
    ⟨0.782552, 0.794949, .fixed (some 3), ⟨0.27, 1.4216169184⟩, 0.624, .small⟩,
    ⟨0.794949, 0.801, .fixed (some 3), ⟨0.265, 1.4181624873⟩, 0.876, .small⟩]⟩,
  ⟨0.3525, 0.36, 0.801, [
    ⟨0.726, 0.769662, .fixed (some 11), ⟨0.275, 1.4251217088⟩, 0.078, .small⟩,
    ⟨0.769662, 0.783192, .fixed (some 10), ⟨0.28, 1.4286763123⟩, 0.458, .small⟩,
    ⟨0.783192, 0.801, .fixed (some 10), ⟨0.275, 1.4251217088⟩, 0.668, .small⟩]⟩,
  ⟨0.36, 0.38, 0.801, [
    ⟨0.726, 0.764157, .fixed (some 4), ⟨0.305, 1.4471776775⟩, 0.042, .small⟩,
    ⟨0.764157, 0.771463, .fixed (some 11), ⟨0.3, 1.443382066⟩, 0.336, .small⟩,
    ⟨0.771463, 0.776, .fixed (some 11), ⟨0.295, 1.4396335956⟩, 0.398, .small⟩,
    ⟨0.776, 0.791743, .fixed (some 11), ⟨0.288, 1.4344659363⟩, 0.558, .small⟩,
    ⟨0.791743, 0.801, .fixed (some 11), ⟨0.282, 1.4301119797⟩, 0.886, .small⟩]⟩,
  ⟨0.38, 0.406, 0.800624, [
    ⟨0.726, 0.747433, .fixed (some 12), ⟨0.025, 1.3224312673⟩, 0, .projection⟩,
    ⟨0.747433, 0.761777, .fixed (some 12), ⟨0.313, 1.4533474085⟩, 0.168, .small⟩,
    ⟨0.761777, 0.777119, .fixed (some 12), ⟨0.305, 1.4471776775⟩, 0.366, .small⟩,
    ⟨0.777119, 0.800624, .fixed (some 4), ⟨0.305, 1.4471776775⟩, 0.67, .small⟩]⟩,
  ⟨0.406, 0.418, 0.787758, [
    ⟨0.726, 0.752792, .fixed (some 5), ⟨0.025, 1.3224312673⟩, 0, .middle⟩,
    ⟨0.752792, 0.779009, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.32, .small⟩,
    ⟨0.779009, 0.787758, .fixed (some 5), ⟨0.313, 1.4533474085⟩, 0.88, .small⟩]⟩,
  ⟨0.418, 0.43, 0.781457, [
    ⟨0.726, 0.755471, .fixed (some 13), ⟨0.313, 1.4533474085⟩, 0.014, .middle⟩,
    ⟨0.755471, 0.781457, .fixed (some 13), ⟨0.313, 1.4533474085⟩, 0.354, .small⟩]⟩,
  ⟨0.43, 0.445625, 0.774919, [
    ⟨0.726, 0.752811, .fixed (some 6), ⟨0.025, 1.3224312673⟩, 0, .middle⟩,
    ⟨0.752811, 0.76626, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.258, .middle⟩,
    ⟨0.76626, 0.774919, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.402, .middle⟩]⟩,
  ⟨0.445625, 0.44875, 0.76604, [
    ⟨0.726, 0.758218, .fixed (some 6), ⟨0.313, 1.4533474085⟩, 0.032, .middle⟩,
    ⟨0.758218, 0.764281, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.28, .middle⟩,
    ⟨0.764281, 0.76604, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.34, .middle⟩]⟩,
  ⟨0.44875, 0.455, 0.764214, [
    ⟨0.726, 0.759442, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.04, .middle⟩,
    ⟨0.759442, 0.764214, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.254, .middle⟩]⟩,
  ⟨0.455, 0.4675, 0.760509, [
    ⟨0.726, 0.760509, .fixed (some 7), ⟨0.313, 1.4533474085⟩, 0.046, .middle⟩]⟩,
  ⟨0.4675, 0.48, 0.75289, [
    ⟨0.726, 0.75289, .fixed (some 7), ⟨0.025, 1.3224312673⟩, 0, .middle⟩]⟩,
  ⟨0.48, 0.512, 0.744982, [
    ⟨0.726, 0.744982, .base, ⟨0.025, 1.3224312673⟩, 0, .middle⟩]⟩
]

/-- The disk bound may shorten a strip at large remote norms. -/
private def coversEnd (u : Strip) : Prop :=
  801/1000 ≤ u.last ∨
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
  let A := (7563/10000-v.y*(94/125))/(25/31)
  let L := A*(94/1953)
  let f := plane v.method
  quadMax 0 (-2*(A*row04.ell+v.y*0.8129036+L*f.a)) (1-L*f.r) v.lo v.hi +
    quadMax (A*(v.r0+capPad)+L*f.D+v.y*v.trial.B) (A*v.r1-L*f.c-2*v.y*v.trial.w)
      (A*v.r2+v.y*0.752) u.lo u.hi +
    2*(A*row04.beta+v.y*0.1346442-L*f.b/2)^2/(7563/10000+L*f.r)

private def valid (u : Strip) (v : Cell) : Prop :=
  0 ≤ v.y ∧ v.y ≤ 920/1000 ∧ (v.pick = .fixed none ∨ 0 < u.lo) ∧ price u v ≤ 1426271/2000000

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
    (ht : 0.726 ≤ t) (ht' : t ≤ 0.801) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : ∀ m : Method, let v := plane m
      k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hprices : ∀ a : Option TiltPrice, (a ≠ none → 0 < τ) → 25/31*s - p - 94/1953*k ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2*a.elim (0 : ℚ) TiltPrice.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) : t^2 - 0.7563*q - p + 0.7563*s ≤ 0.7131355 := by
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
  let A := (7563/10000-v.y*(94/125))/(25/31)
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
