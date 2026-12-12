-- Grothe/Lower/JointSecond.lean
import Grothe.Lower.JointSecondPlan

/-!
# The 51% witness on [.30,.69]

The 96 active leaves use one common set of row planes. In a displaced
leaf the rational upper and lower bounds on √2 are both checked.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint.Second

def Mode.test (m : Mode) (p : Plane) (d : Box) : Bool :=
  match m with
  | .row => Sheet.test Second.row p d
  | .ellipse => Sheet.test Second.ellipse p d
  | .displaced b k =>
    let trial := node (if b then right else left) (k/1000)
    (trial false).test p d && (trial true).test p d

theorem checked : secondPlan.run Mode.test ⟨3/10,69/100,0,84/100⟩ = true := by
  native_decide

theorem low {w : Point} (hw : Feasible w) (hp : PlanesHold w) (hi : Inputs w)
    (hr : w.t^2+w.u^2 ≤ radiusSq) (hl : 3/10 ≤ w.t) (hh : w.t ≤ 69/100)
    (hu : 0 ≤ w.u) : w.value weight < (cap : ℝ) := by
  have hb : w.u ≤ 84/100 := by
    norm_num [radiusSq] at hr
    nlinarith only [hr,hl]
  refine Tree.sound hp ?_ hr (by unfold Box.contains; push_cast; exact ⟨hl,hh,hu,hb⟩) checked
  intro mode p d hd hc h
  cases mode with
  | row => exact Sheet.bound hw hd hc (row_bound hw) h
  | ellipse => exact Sheet.bound hw hd hc (ellipse_bound hw hi.elliptic) h
  | displaced b k =>
    have hn : (if b then right else left).holds w := by
      cases b
      · exact hi.first
      · exact hi.second
    have ht : w.t ≤ (anchor : ℝ) := by simpa [anchor] using hh
    obtain ⟨s,hs⟩ := node_bound hw ht hn (τ := k/1000) (by positivity)
    apply Sheet.bound hw hd hc hs
    simp only [Mode.test, Bool.and_eq_true] at h
    cases s
    · exact h.1
    · exact h.2

end Grothe.Lower.Joint.Second
