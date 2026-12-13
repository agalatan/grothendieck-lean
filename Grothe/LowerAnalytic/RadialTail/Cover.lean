import Grothe.LowerAnalytic.HalfTiltGlobal
import Grothe.LowerAnalytic.RadialTail.Mix

/-!
# Scalar parameters for a positive identity perturbation

Nineteen intervals use three cubic profiles and twenty certified dilations.
The variance in the two comparison rows is evaluated on the same cubic.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

open Grothe.Lower HalfTilt

private def original (n : Fin 13) : Interval :=
  intervals[n.val]'(show n.val < 13 from n.isLt)

private def row (n : Fin 13) : Band := (original n).first

def inside : Band := row 9
def outer : Band := row 10

/-- All dilations already have certified Rice prices. -/
private theorem mem_original (n : Fin 13) : original n ∈ intervals :=
  List.getElem_mem (l := intervals) (n := n.val) n.isLt

private theorem first_mem (n : Fin 13) : row n ∈ bands :=
  (Interval.mem_bands (mem_original n)).1

private theorem second_mem (n : Fin 13) : (original n).second ∈ bands :=
  (Interval.mem_bands (mem_original n)).2

private theorem phase_mem {b : Band} (h : b ∈ phaseBands) : b ∈ bands :=
  List.mem_append_left _ h

theorem auxiliary : inside ∈ bands ∧ outer ∈ bands ∧ inside.row = 8 ∧ outer.row = 8 :=
  ⟨first_mem 9, first_mem 10, rfl, rfl⟩

/-- Mix adjacent rows on the outer intervals before completing the shared square. -/
def ordinary : List Interval :=
  [{original 0 with hi := 0.837077}, {original 1 with lo := 0.837077, weight := 0.607},
   {original 2 with hi := 0.84395},
   ⟨0.84395, 0.844131, 0.068, row 2, shoulderMix⟩,
   ⟨0.845, 0.8455, 1, upperEdge, upperEdge⟩,
   ⟨0.8455, 0.847, 1, row 10, row 10⟩,
   ⟨0.847, 0.8476, 0.8, row 10, row 11⟩,
   {original 11 with lo := 0.8476}, original 12]

theorem ordinary_mem {i : Interval} (hi : i ∈ ordinary) :
    i.first ∈ bands ∧ i.second ∈ bands := by
  simp only [ordinary, List.mem_cons, List.not_mem_nil, or_false] at hi
  rcases hi with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨first_mem 0, second_mem 0⟩
  · exact ⟨first_mem 1, second_mem 1⟩
  · exact ⟨first_mem 2, second_mem 2⟩
  · exact ⟨first_mem 2, phase_mem (by simp [phaseBands])⟩
  · have he : upperEdge ∈ bands := phase_mem (by simp [phaseBands])
    exact ⟨he, he⟩
  · exact ⟨first_mem 10, first_mem 10⟩
  · exact ⟨first_mem 10, first_mem 11⟩
  · exact ⟨first_mem 11, second_mem 11⟩
  · exact ⟨first_mem 12, second_mem 12⟩

structure Central where
  lo : ℚ
  hi : ℚ
  b : Band
  share : ℚ
  split : Bool

def central : List Central :=
  [⟨0.844131, 0.8443, phaseLeft, 0.000543, true⟩,
   ⟨0.8443, 0.84439, row 3, 0.000581, true⟩,
   ⟨0.84439, 0.844434, phaseMid, 0.000654, true⟩,
   ⟨0.844434, 0.844462, row 4, 0.000700, true⟩,
   ⟨0.844462, 0.84447248, row 5, 0.000724, true⟩,
   ⟨0.84447248, 0.84447755, row 6, 0.000730, true⟩,
   ⟨0.84447755, 0.844496, row 7, 0.000740, true⟩,
   ⟨0.844496, 0.84456, row 8, 0.000790, true⟩,
   ⟨0.84456, 0.84468, phaseRight, 0.000885, true⟩,
   ⟨0.84468, 0.845, row 9, 0.001044, false⟩]

theorem central_mem {i : Central} (hi : i ∈ central) : i.b ∈ bands := by
  simp only [central, List.mem_cons, List.not_mem_nil, or_false] at hi
  rcases hi with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact phase_mem (by simp [phaseBands])
  · exact first_mem 3
  · exact phase_mem (by simp [phaseBands])
  · exact first_mem 4
  · exact first_mem 5
  · exact first_mem 6
  · exact first_mem 7
  · exact first_mem 8
  · exact phase_mem (by simp [phaseBands])
  · exact first_mem 9

namespace Central

def alpha (i : Central) := 2*nu/(i.b.scale*i.share)
def mass (i : Central) (a : ℚ) := 2*nu*(a-0.0001-i.alpha*3.18/4)
def gain (i : Central) (z : Band) (v : ℚ) :=
  i.b.scale*(i.b.peakPrice-z.peakPrice-(z.scale-i.b.scale)/e*v)
def bonus (i : Central) :=
  min (i.gain outer 0.04) (if i.split then
    min (i.mass 0.14487 + i.gain inside 0.0406) (i.mass 0.14623)
    else i.mass 0.14487)
def intercept (i : Central) := i.b.cost + 2*i.b.cubic^2/e - i.bonus
def valid (i : Central) : Prop :=
  i.b.row = 8 ∧ i.b.lo ≤ i.lo ∧ 1 ≤ i.b.scale ∧
  0 ≤ i.share ∧ i.share ≤ 1 ∧ 0 ≤ i.alpha ∧ i.alpha ≤ 0.00144 ∧
  i.share*i.b.scale*i.alpha = 2*nu ∧
  (1-i.share)*i.b.residual + i.share/e ≤ 0 ∧ i.b.scale ≤ outer.scale ∧
  i.b.scale ≤ inside.scale ∧
  quadMax i.intercept (-2*i.b.linear) 1 i.lo i.hi ≤ target

instance (i : Central) : Decidable i.valid := by unfold valid; infer_instance

end Central

def ordinaryOK (i : Interval) : Prop :=
  0 ≤ i.weight ∧ i.weight ≤ 1 ∧ i.first.lo ≤ i.lo ∧ i.second.lo ≤ i.lo ∧
  i.mix Band.residual ≤ 0 ∧ quadMax i.intercept i.slope 1 i.lo i.hi ≤ target

instance (i : Interval) : Decidable (ordinaryOK i) := by unfold ordinaryOK; infer_instance

set_option maxHeartbeats 4600000 in
theorem arithmetic :
    central.all (fun i ↦ decide i.valid) = true ∧
    ordinary.all (fun i ↦ decide (ordinaryOK i)) = true := by
  decide +kernel

theorem coverage {t : ℝ} (ht : 0.8012 ≤ t) (hu : t ≤ 0.887) :
    (∃ i ∈ ordinary, (i.lo : ℝ) ≤ t ∧ t ≤ i.hi) ∨
    (∃ i ∈ central, (i.lo : ℝ) ≤ t ∧ t ≤ i.hi) := by
  rcases le_or_gt t 0.844131 with h | h
  · have c : chainTo Interval.lo Interval.hi 0.8012 0.844131 (ordinary.take 4) = true := by
      decide +kernel
    obtain ⟨i, hi, hl, hr⟩ := chainTo_sound _ _ _ _ _ c t
      (by push_cast; linarith only [ht]) (by push_cast; linarith only [h])
    exact .inl ⟨i, List.mem_of_mem_take hi, hl, hr⟩
  rcases le_or_gt t 0.845 with h' | h'
  · have c : chainTo Central.lo Central.hi 0.844131 0.845 central = true := by decide +kernel
    exact .inr (chainTo_sound _ _ _ _ _ c t
      (by push_cast; linarith only [h]) (by push_cast; linarith only [h']))
  have c : chainTo Interval.lo Interval.hi 0.845 0.887 (ordinary.drop 4) = true := by
    decide +kernel
  obtain ⟨i, hi, hl, hr⟩ := chainTo_sound _ _ _ _ _ c t
    (by push_cast; linarith only [h']) (by push_cast; linarith only [hu])
  exact .inl ⟨i, List.mem_of_mem_drop hi, hl, hr⟩

end Grothe.LowerAnalytic.RadialTail
