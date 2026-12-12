-- Grothe/Lower/JointSecond.lean
import Grothe.Lower.JointSecondPlan

/-!
# The 51% witness on [.30,.69]

Ten leaves use the tangent to the projection deficit at missing mass .15.
With the two extra row covers this confines the new supports to two
disjoint intervals of visible amplitude. The original 96 active leaves
also certify the ranges of remote amplitude needed within those intervals.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint.Second

/-- Writing m for the mass, the quadratic projection deficit implies
s ≤ radiusSq ((1-d)² + 2 d m) for any d. Take d = .15. -/
def tangent : Sheet :=
  let d := (15/100 : ℚ)
  let a := 1/(2*d*radiusSq)
  let b := (1-d)^2/(2*d)
  let A := (e-a*j)/(ε-a*C)
  ⟨A, j/A, 0, 0, j+(j-A*C)*b, 1-j, 0, 0, 0, 0, 0, e+j⟩

theorem tangent_bound {w : Point} (hv : Feasible w)
    (hs : w.s + (radiusSq : ℝ)*(1-w.mass)^2 ≤ radiusSq) :
    w.value weight ≤ tangent.eval w := by
  norm_num [Point.value, Point.cost, Sheet.eval, tangent, e, j, weight, rate, fifth,
    radiusSq, C, ε] at hs ⊢
  linarith only [hv.sum, hv.diff, hv.linear, hs, sq_nonneg (1-w.mass-15/100)]

def Mode.test (m : Mode) (p : Plane) (d : Box) : Bool :=
  match m with
  | .row => Sheet.test Second.row p d
  | .ellipse =>
    decide (d.t₁ ≤ 831/1600 ∧ 21/50 ≤ d.u₀) && Sheet.test Second.ellipse p d
  | .displaced b k =>
    let trial := node (if b then right else left) (k/1000)
    let localizes := if b then
      decide (3909/6400 ≤ d.t₀ ∧ 21/40 ≤ d.u₀ ∧ d.u₁ ≤ 63/100)
    else
      decide (237/400 ≤ d.t₀ ∧ 147/400 ≤ d.u₀ ∧ d.u₁ ≤ 231/400)
    localizes && ((trial false).test p d && (trial true).test p d)

theorem checked :
    tangentPlan.run (fun _ => tangent.test) ⟨329/1000,345/1000,0,84/100⟩ = true ∧
    firstBand.pass weight cap ⟨345/1000,444/1000,0,84/100⟩ = true ∧
    secondBand.pass weight cap ⟨51/100,598/1000,0,84/100⟩ = true ∧
    secondPlan.run Mode.test ⟨3/10,69/100,0,84/100⟩ = true := by
  native_decide

/-- Neither the elliptic support nor the displaced trials enter these bands. -/
theorem rows {w : Point} (hw : Feasible w) (hp : PlanesHold w)
    (hs : w.s + (radiusSq : ℝ)*(1-w.mass)^2 ≤ radiusSq)
    (hr : w.t^2+w.u^2 ≤ radiusSq) (hl : 329/1000 ≤ w.t) (hu : 0 ≤ w.u)
    (h : ¬ Needed w.t) : w.value weight < (cap : ℝ) := by
  have hb : w.u ≤ 84/100 := by
    norm_num [radiusSq] at hr
    nlinarith only [hr,hl]
  rcases le_total w.t (345/1000) with ht | ht
  · exact Tree.sound (test := fun _ => tangent.test) hp
      (fun _ _ _ hd hc => Sheet.bound hw hd hc (tangent_bound hw hs)) hr
      (by unfold Box.contains; push_cast; exact ⟨hl,ht,hu,hb⟩) checked.1
  rcases le_or_gt w.t (444/1000) with hy | hy
  · exact Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨ht,hy,hu,hb⟩) checked.2.1
  have h₀ : 51/100 ≤ w.t := le_of_not_gt fun h' => h ⟨hy, .inl h'⟩
  have h₁ : w.t ≤ 598/1000 := le_of_not_gt fun h' => h ⟨hy, .inr h'⟩
  exact Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨h₀,h₁,hu,hb⟩) checked.2.2.1

theorem low {w : Point} (hw : Feasible w) (hp : PlanesHold w) {W : ℝ} (hi : Inputs w W)
    (hW : 3/4*w.t-1/4*w.z-71022/10^5 ≤ W)
    (hr : w.t^2+w.u^2 ≤ radiusSq) (hl : Needed w.t) (hh : w.t ≤ 69/100)
    (hu : 0 ≤ w.u) : w.value weight < (cap : ℝ) := by
  have hb : w.u ≤ 84/100 := by
    norm_num [radiusSq] at hr
    nlinarith only [hr,hl.1]
  refine Tree.sound hp ?_ hr
    (by unfold Box.contains; push_cast; exact ⟨by linarith only [hl.1],hh,hu,hb⟩) checked.2.2.2
  intro mode p d hd hc h
  obtain ⟨ht₀,ht₁,hu₀,hu₁⟩ := hd
  cases mode with
  | row => exact Sheet.bound hw ⟨ht₀,ht₁,hu₀,hu₁⟩ hc (row_bound hw) h
  | ellipse =>
    simp only [Mode.test, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨ha,hb⟩,he⟩ := h
    have ht := ht₁.trans (Rat.cast_le.mpr ha)
    have hv := (Rat.cast_le.mpr hb).trans hu₀
    push_cast at ht hv
    have lt : w.t < 51/100 := hl.2.resolve_right (by linarith only [ht])
    exact Sheet.bound hw ⟨ht₀,ht₁,hu₀,hu₁⟩ hc
      (ellipse_bound hw (hi.elliptic lt (by linarith only [hv]))) he
  | displaced b k =>
    simp only [Mode.test, Bool.and_eq_true] at h
    obtain ⟨hrange,hleft,hright⟩ := h
    have hn : (if b then right else left).holds w W := by
      cases b
      · simp only [Bool.false_eq_true, ite_false, decide_eq_true_eq] at hrange
        obtain ⟨ha,hb,hc⟩ := hrange
        have ht := (Rat.cast_le.mpr ha).trans ht₀
        have hy := (Rat.cast_le.mpr hb).trans hu₀
        have hv := hu₁.trans (Rat.cast_le.mpr hc)
        push_cast at ht hy hv
        exact hi.first (hl.2.resolve_left (by linarith only [ht])) hy hv
      · simp only [ite_true, decide_eq_true_eq] at hrange
        obtain ⟨ha,hb,hc⟩ := hrange
        have ht := (Rat.cast_le.mpr ha).trans ht₀
        have hy := (Rat.cast_le.mpr hb).trans hu₀
        have hv := hu₁.trans (Rat.cast_le.mpr hc)
        push_cast at ht hy hv
        exact hi.second ht hy hv
    have ht : w.t ≤ (anchor : ℝ) := by simpa [anchor] using hh
    obtain ⟨s,hs⟩ := node_bound hw ht hn hW (τ := k/1000) (by positivity)
    apply Sheet.bound hw ⟨ht₀,ht₁,hu₀,hu₁⟩ hc hs
    cases s
    · exact hleft
    · exact hright

end Grothe.Lower.Joint.Second
