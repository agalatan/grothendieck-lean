import Grothe.LowerAnalytic.HalfTiltRadialData
import Grothe.LowerAnalytic.HalfTiltRadialTail
import Grothe.LowerAnalytic.HalfTiltSlab

/-!
# Five energy slabs for the extended Row 6 test

The data are signed enclosures at energy 0 and .098, lower bounds for
the density derivative, and rational heights of the five interpolants.
The check covers [0,32] without gaps, verifies all joins and tests
the lower and upper scalar inequalities on every cell. The analytic
enclosures of the two kernels and of the density remain hypotheses.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

structure RadialRow where
  a : ℚ
  b : ℚ
  p : ℚ
  left : KernelBox
  right : KernelBox
  heights : List ℚ

private def parseRow (line : String) : Option RadialRow := do
  let ns ← (line.splitOn " ").mapM String.toInt?
  match ns.map (fun n => (n : ℚ) / 10^12) with
  | [a,b,p,l,h,m,k,L,H,M,K,y₀,y₁,y₂,y₃,y₄] =>
    return ⟨a,b,p,⟨l,h,m,k⟩,⟨L,H,M,K⟩,[y₀,y₁,y₂,y₃,y₄]⟩
  | _ => none

/-- Pair each row with the five heights at its right endpoint. -/
def radialPairs : List (RadialRow × List ℚ) :=
  let rows := (radialData.splitOn "\n").filterMap parseRow
  rows.zip ((rows.drop 1).map RadialRow.heights ++ [[]])

structure EnergySlab where
  index : ℕ
  lo : ℚ
  hi : ℚ

def energySlabs : List EnergySlab :=
  [⟨0,0.064,0.082⟩, ⟨1,0.082,0.090⟩, ⟨2,0.090,0.094⟩,
   ⟨3,0.094,0.096⟩, ⟨4,0.096,0.098⟩]

namespace EnergySlab

def cell (s : EnergySlab) (r : RadialRow × List ℚ) : AffineCell :=
  ⟨r.1.a, r.1.b, r.1.heights[s.index]?.getD 0, r.2[s.index]?.getD 0⟩

def checkRow (s : EnergySlab) (r : RadialRow × List ℚ) : Bool :=
  decide (SlabTest (s.cell r) s.lo s.hi (r.1.left.atEnergy r.1.right s.lo)
    (r.1.left.atEnergy r.1.right s.hi) r.1.p)

def start (s : EnergySlab) : ℚ :=
  (radialPairs.head?.map fun r => (s.cell r).y).getD 0

def check (s : EnergySlab) : Bool :=
  decide (s.hi ≤ 0.098) && cellChain 0 s.start (radialPairs.map s.cell) &&
    radialPairs.all s.checkRow

end EnergySlab

theorem radial_checked : radialPairs.length = 861 ∧ energySlabs.all EnergySlab.check = true := by
  native_decide

theorem energy_cover {u : ℝ} (h : 0.064 ≤ u) (h' : u ≤ 0.098) :
    ∃ s ∈ energySlabs, u ∈ Icc (s.lo : ℝ) s.hi := by
  norm_num [energySlabs, Set.mem_Icc]
  grind

/-- These are the remaining analytic obligations on the kernels.
The enclosures in the bounded region only concern the two endpoint energies. -/
structure RadialEnclosures (f g : ℝ → ℝ → ℝ) (p : ℝ → ℝ) : Prop where
  affine₁ : ∀ v, 0 ≤ v → EnergyAffine (f v)
  affine₂ : ∀ v, 0 ≤ v → EnergyAffine (g v)
  boxes : ∀ r ∈ radialPairs, ∀ v ∈ Icc (r.1.a : ℝ) r.1.b,
    r.1.left.Encloses (f v 0) (g v 0) ∧ r.1.right.Encloses (f v 0.098) (g v 0.098) ∧
      (r.1.p : ℝ) ≤ p v
  tail : ∀ v, 32 ≤ v → ∀ u ∈ Icc (0.064 : ℝ) 0.098,
    |f v u| ≤ 0.006 ∧ |g v u| ≤ 0.006 ∧ 0 ≤ p v

theorem RadialEnclosures.correction {f g : ℝ → ℝ → ℝ} {p : ℝ → ℝ}
    (h : RadialEnclosures f g p) {u : ℝ} (hu : 0.064 ≤ u) (hu' : u ≤ 0.098) :
    ∃ j : Correction, Measurable j.J' ∧ (∃ K : ℝ, ∀ v, 0 ≤ v → |j.J' v| ≤ K) ∧
      ∀ v, 0 ≤ v → v ∉ j.knots →
        j.J v - u * j.J' v ≤ extendedKernel v (f v u) (g v u) ∧
        v * extendedKernel v (f v u) (g v u) - u / 2 * j.J v ≤
          0.274 * p v + 0.000035 * π * (v - 4.459) := by
  obtain ⟨s, hs, hsu⟩ := energy_cover hu hu'
  have hc := List.all_eq_true.mp radial_checked.2 s hs
  simp only [EnergySlab.check, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨hmax, hchain⟩, hall⟩ := hc
  obtain ⟨j, hj⟩ := correction_of_cells hchain
  refine ⟨j, hj.measurable, hj.bounded, ?_⟩
  intro v hv hk
  rcases hj.cover v hv hk with ht | ⟨c, hcm, hvc, hjv, hjv'⟩
  · obtain ⟨h₁, h₂, hp⟩ := h.tail v ht u ⟨hu,hu'⟩
    rw [(j.cutoff v ht).1, (j.cutoff v ht).2, mul_zero, sub_zero, mul_zero, sub_zero]
    exact extended_tail ht h₁ h₂ hp
  · obtain ⟨r, hr, rfl⟩ := List.mem_map.mp hcm
    have hc := List.all_eq_true.mp hall r hr
    unfold EnergySlab.checkRow at hc
    have htest := of_decide_eq_true hc
    have hvc' := Ioo_subset_Icc_self hvc
    obtain ⟨hB,hC,hp⟩ := h.boxes r hr v hvc'
    rw [hjv, hjv']
    exact htest.global_bounds hmax hsu hvc' (h.affine₁ v hv) (h.affine₂ v hv) hB hC hp

end Grothe.LowerAnalytic.HalfTilt
