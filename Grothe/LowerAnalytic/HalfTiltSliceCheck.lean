import Grothe.LowerAnalytic.HalfTiltSliceWeights
import Grothe.LowerAnalytic.HalfTiltMesh

/-!
# Exact radial certificate for the three profiles

All integration is performed by signed integer sums. The two
endpoints of each box include the absolute error of the omitted tail.
The nonnegative density needs only the truncated lower bound.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

def six : SliceParam := ⟨0.5436152, 0.1346442, 0.5092⟩
def seven : SliceParam := ⟨0.5514887, 0.1395547, 0.5067⟩
def peak : SliceParam := ⟨0.5585678, 0.1428161, 0.5053⟩

abbrev Sections := List (Width × Heights)

def cap (zs : Sections) (H : Heights → ℤ) : ℚ := (charge H zs : ℚ) / 10^24

def bounds (zs : Sections) (S : Heights → Signed) : KernelBox :=
  ⟨-cap zs (fun z => (S z).neg₁) - 0.000004, cap zs (fun z => (S z).pos₁) + 0.000004,
   -cap zs (fun z => (S z).neg₂) - 0.000004, cap zs (fun z => (S z).pos₂) + 0.000004⟩

def contained (B C : KernelBox) : Bool :=
  decide (C.lo₁ ≤ B.lo₁ ∧ B.hi₁ ≤ C.hi₁ ∧ C.lo₂ ≤ B.lo₂ ∧ B.hi₂ ≤ C.hi₂)

def extendedTest (r : RadialRow) (zs : Sections) : Bool :=
  contained (bounds zs Heights.left) r.left &&
  contained (bounds zs Heights.right) r.right &&
  decide (r.p ≤ -cap zs Heights.negP)

def rhs (a p : ℚ) : ℚ :=
  0.26 * p + 0.001 * (if 0 ≤ a - 2.92 then 3 else 22/7) * (a - 2.92)

def lhs (a b : ℚ) (B : KernelBox) : ℚ := 3 * b * B.upperSq / (16 * (0.95 + 0.2 * a))

def standardTest (a b p : ℚ) (B C : KernelBox) : Bool :=
  decide (lhs a b B ≤ rhs a p ∧ lhs a b (B.atEnergy C 0.064) ≤ rhs a p)

def checkSix (tab : List (ℤ × Heights)) (r : RadialRow) : Bool :=
  let zs := crossSections r.a r.b tab
  extendedTest r zs && standardTest r.a r.b r.p r.left r.right

def checkSmall (tab : List (ℤ × Heights)) (a b : ℚ) : Bool :=
  let zs := crossSections a b tab
  standardTest a b (-cap zs Heights.negP) (bounds zs Heights.left) (bounds zs Heights.right)

def adjacent : ℚ → List (RadialRow × List ℚ) → Bool
  | a, [] => decide (a = 32)
  | a, r :: rs => decide (r.1.a = a ∧ a ≤ r.1.b ∧ r.1.b ≤ 32) && adjacent r.1.b rs

def checkExtended : Bool :=
  let tab := six.table
  radialPairs.all fun r => checkSix tab r.1

def checkStandard (P : SliceParam) : Bool :=
  let tab := P.table
  radialPairs.all fun r => checkSmall tab r.1.a r.1.b

end Grothe.LowerAnalytic.HalfTilt.SliceParam
