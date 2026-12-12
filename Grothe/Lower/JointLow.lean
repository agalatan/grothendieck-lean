-- Grothe/Lower/JointLow.lean
import Grothe.Lower.JointPlan

/-!
# The low band of the 47.6% mixture

The five plans contain 104 accepted rectangles. On the exceptional
rectangle, interpolate the 35% game with the displaced quintic trial.
All estimates concern the same pair and the same two real coordinates.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint

def weight : ℚ := 476/1000
def cap : ℚ := 712933629/1000000000
def lightCap : ℚ := (325*cap - 63*(722/1000))/262

theorem cover_checked :
    plan5.pass weight cap ⟨330/1000,340/1000,0,830/1000⟩ = true ∧
    plan1.pass weight cap ⟨340/1000,666/1000,0,820/1000⟩ = true ∧
    plan2.pass weight cap ⟨666/1000,690/1000,0,420/1000⟩ = true ∧
    plan3.pass (35/100) lightCap ⟨666/1000,690/1000,420/1000,580/1000⟩ = true ∧
    plan4.pass weight cap ⟨666/1000,690/1000,580/1000,820/1000⟩ = true := by
  native_decide

/-- A single displaced trial on the small rectangle where the light
mixture replaces the target mixture. -/
def Displaced (w : Point) : Prop :=
  666/1000 < w.t → 420/1000 ≤ w.u → w.u ≤ 580/1000 →
    w.value 1 ≤ 7127/10000 + (690/1000-w.t) *
      (2*(733/1000 + (15/100)*(1464/10000)) - w.t - 690/1000) +
      (4/5)*(w.u - 5031/10000)^2

theorem displaced_bound {w : Point} (h : Displaced w) (hl : 666/1000 < w.t)
    (ht : w.t ≤ 690/1000) (hu : 420/1000 ≤ w.u) (hu' : w.u ≤ 580/1000) :
    w.value 1 < 722/1000 := by
  have ht' := ends (b := 733/1000 + (15/100)*(1464/10000)) (a := 1) zero_le_one hl.le ht
  have hv := ends (b := 5031/10000) (a := 1) zero_le_one hu hu'
  norm_num [max_def] at ht' hv
  linarith only [h hl hu hu',ht',hv]

private theorem combine {w : Point} (h : w.value (35/100) < lightCap)
    (h' : w.value 1 < 722/1000) : w.value weight < cap := by
  norm_num [Point.value, rate, fifth, weight, lightCap, cap] at h h' ⊢
  linarith only [h,h']

/-- The box argument needs the row inequalities at the checked trials
and a single displaced estimate. The clipping alternative is in Feasible. -/
theorem low {w : Point} (hw : Feasible w) (hp : PlanesHold w) (he : Displaced w)
    (hr : w.t^2 + w.u^2 ≤ radiusSq) (hl : 330/1000 ≤ w.t) (hh : w.t ≤ 690/1000)
    (hu : 0 ≤ w.u) : w.value weight < cap := by
  rcases le_total w.t (340/1000) with hs | hl
  · have hb : w.u ≤ 830/1000 := by
      norm_num [radiusSq] at hr
      nlinarith only [hr,hl]
    exact Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨hl,hs,hu,hb⟩) cover_checked.1
  have hu' : w.u ≤ 820/1000 := by
    norm_num [radiusSq] at hr
    nlinarith only [hr,hl]
  rcases le_or_gt w.t (666/1000) with ht | ht
  · exact Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨hl,ht,hu,hu'⟩) cover_checked.2.1
  rcases le_total w.u (420/1000) with ha | ha
  · exact Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨ht.le,hh,hu,ha⟩) cover_checked.2.2.1
  rcases le_total w.u (580/1000) with hb | hb
  · exact combine (Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨ht.le,hh,ha,hb⟩)
      cover_checked.2.2.2.1) (displaced_bound he ht hh ha hb)
  · exact Plan.sound hw hp hr (by unfold Box.contains; push_cast; exact ⟨ht.le,hh,hb,hu'⟩) cover_checked.2.2.2.2

end Grothe.Lower.Joint
