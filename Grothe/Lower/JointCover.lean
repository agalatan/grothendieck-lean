-- Grothe/Lower/JointCover.lean
import Grothe.Lower.JointBox
import Grothe.Lower.JointPrices

/-!
# Checked covers of the visible and remote norms

Each internal node bisects a closed interval. A leaf either proves a
strict bound from two trials or lies outside the radius constraint.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint

def Trial.plane (a : Trial) : Plane := .ofRow a.row a.sigma a.price

def PlanesHold (w : Point) : Prop := ∀ a ∈ trials, w.cost ≤ a.plane.eval w

inductive Tree (β : Type) where
  | outside
  | leaf (i j : ℕ) (weight : ℚ) (mode : β)
  | splitT (left right : Tree β)
  | splitU (left right : Tree β)

def radiusSq : ℚ := 785398164 / 1000000000

def Tree.run {β : Type} (test : β → Plane → Box → Bool) (d : Box) : Tree β → Bool
  | .outside => decide (0 ≤ d.t₀ ∧ 0 ≤ d.u₀ ∧ radiusSq < d.t₀^2 + d.u₀^2)
  | .leaf i j a b =>
    match trials[i]?, trials[j]? with
    | some p, some q =>
      decide (0 ≤ a ∧ a ≤ 1) && test b (p.plane.mix q.plane a) d
    | _, _ => false
  | .splitT x y =>
    let t := (d.t₀ + d.t₁)/2
    x.run test {d with t₁ := t} && y.run test {d with t₀ := t}
  | .splitU x y =>
    let u := (d.u₀ + d.u₁)/2
    x.run test {d with u₁ := u} && y.run test {d with u₀ := u}

theorem Tree.sound {β : Type} {test : β → Plane → Box → Bool} {w : Point}
    {l cap : ℚ} (hp : PlanesHold w)
    (step : ∀ (mode : β) (p : Plane) (d : Box), d.contains w → w.cost ≤ p.eval w →
      test mode p d = true → w.value l < (cap : ℝ))
    (hr : w.t^2 + w.u^2 ≤ radiusSq) {d : Box} (hd : d.contains w)
    {p : Tree β} (h : p.run test d = true) : w.value l < cap := by
  induction p generalizing d with
  | outside =>
    simp only [run, decide_eq_true_eq] at h
    obtain ⟨ht,hu,hout⟩ := h
    have ho : (radiusSq : ℝ) < (d.t₀ : ℝ)^2 + (d.u₀ : ℝ)^2 := by exact_mod_cast hout
    exact (ho.not_ge ((add_le_add (pow_le_pow_left₀ (Rat.cast_nonneg.mpr ht) hd.1 2)
      (pow_le_pow_left₀ (Rat.cast_nonneg.mpr hu) hd.2.2.1 2)).trans hr)).elim
  | leaf i j a b =>
    cases hi : trials[i]? with
    | none => simp [run, hi] at h
    | some x =>
      cases hj : trials[j]? with
      | none => simp [run, hi, hj] at h
      | some y =>
        simp only [run, hi, hj, Bool.and_eq_true, decide_eq_true_eq] at h
        have hxy := Plane.mix_bound h.1.1 h.1.2 (hp x (List.mem_of_getElem? hi))
          (hp y (List.mem_of_getElem? hj))
        exact step b _ d hd hxy h.2
  | splitT _ _ ih₁ ih₂ =>
    simp only [run, Bool.and_eq_true] at h
    rcases le_total w.t (((d.t₀+d.t₁)/2 : ℚ) : ℝ) with hmid | hmid
    · exact ih₁ (d := {d with t₁ := (d.t₀+d.t₁)/2}) ⟨hd.1,hmid,hd.2.2⟩ h.1
    · exact ih₂ (d := {d with t₀ := (d.t₀+d.t₁)/2}) ⟨hmid,hd.2⟩ h.2
  | splitU _ _ ih₁ ih₂ =>
    simp only [run, Bool.and_eq_true] at h
    rcases le_total w.u (((d.u₀+d.u₁)/2 : ℚ) : ℝ) with hmid | hmid
    · exact ih₁ (d := {d with u₁ := (d.u₀+d.u₁)/2}) ⟨hd.1,hd.2.1,hd.2.2.1,hmid⟩ h.1
    · exact ih₂ (d := {d with u₀ := (d.u₀+d.u₁)/2}) ⟨hd.1,hd.2.1,hmid,hd.2.2.2⟩ h.2

abbrev Plan := Tree Bool

def Plan.pass (l cap : ℚ) (d : Box) (p : Plan) : Bool :=
  p.run (fun b r k => r.accept l b k cap) d

theorem Plan.sound {l cap : ℚ} {w : Point} (hw : Feasible w) (hp : PlanesHold w)
    (hr : w.t^2 + w.u^2 ≤ radiusSq) {d : Box} (hd : d.contains w)
    {p : Plan} (h : p.pass l cap d = true) : w.value l < cap := by
  exact Tree.sound (test := fun b r k => r.accept l b k cap) hp
    (fun _ _ _ hd hp h => Plane.bound hw hd hp h) hr hd h

end Grothe.Lower.Joint
