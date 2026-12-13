import Grothe.Lower.Basic
import Mathlib.Data.Nat.Sqrt

/-!
# Finite checks for the angular estimate

On the two sides of the unit circle, precompute directed bounds on a mesh
of width 1/2000. Each radial bin then needs one table lookup per node.
The survival probabilities, radii, angular entries and interpolation grid
are all checked separately. No data are read from an external file.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail.Angle.Table

def coeff : ℕ → ℚ
  | 0 => 1
  | n+1 => coeff n * (n + 1/2 : ℚ) / (n+1)

def poly (n : ℕ) (x : ℚ) : ℚ :=
  (1-x) * ((List.range n).map fun i ↦ (coeff i * x^i)^2).sum

def left (x : ℚ) : ℚ := (1+poly 12 x)/2
def right (x : ℚ) : ℚ := (1-poly 12 x-(coeff 12*x^12)^2/(1+x))/2

def floorNat (x : ℚ) : ℕ := x.num.toNat / x.den

def root (r s : ℚ) : ℚ :=
  (Nat.sqrt (floorNat (10^22*r^2/(r^2+s))) : ℚ)/10^11

def modelBound (s : ℚ) : ℚ :=
  0.095*(1-root 0.1 s) + 0.895*(1-root 0.355 s)

def rootOK (r s : ℚ) : Prop :=
  0 ≤ root r s ∧ (root r s)^2 * (r^2+s) ≤ r^2

instance (r s : ℚ) : Decidable (rootOK r s) := by unfold rootOK; infer_instance

structure Data where
  highTable : Array ℕ
  lowTable : Array ℕ
  radTable : Array ℕ
  weightTable : Array ℕ
  nodeTable : Array ℕ

def Data.high (d : Data) (i : ℕ) : ℕ := d.highTable[i]?.getD 0
def Data.low (d : Data) (i : ℕ) : ℕ := d.lowTable[i]?.getD 0
def Data.rad (d : Data) (i : ℕ) : ℕ := d.radTable[i]?.getD 0
def Data.weight (d : Data) (i : ℕ) : ℕ := d.weightTable[i]?.getD 0
def Data.node (d : Data) (i : ℕ) : ℕ := d.nodeTable[i]?.getD 0

def bins := 20000
def last := 388

def Data.checkAngle (d : Data) (i : ℕ) : Bool :=
  decide ((d.high i : ℚ)/10^7 ≤ left (i/2000) ∧ (d.low i : ℚ)/10^7 ≤ right (i/2000))

def Data.checkRadius (d : Data) (i : ℕ) : Bool :=
  let t := ((i+1 : ℕ) : ℚ)/2000
  decide (t*(0.5585678+0.1428161*t)^2 ≤ (d.rad i : ℚ)/10^13 ∧
    d.weight (i+1) ≤ d.weight i ∧ d.weight i * 7996001 ≤ d.weight (i+1)*8000000)

def Data.price (d : Data) (s a : ℕ) : ℕ :=
  if a ≤ s then
    let j := (a*2000+s-1)/s
    if j ≤ 2000 ∧ a*2000 ≤ s*j then d.high j else 0
  else
    let j := s*2000/a
    if j ≤ 2000 ∧ a*j ≤ s*2000 then d.low j else 0

def Data.sum (d : Data) (s : ℕ) : ℕ :=
  ((List.range bins).map fun i ↦
    (d.weight i - d.weight (i+1))*d.price s (d.rad i)).sum

def Data.checkNode (d : Data) (i : ℕ) : Bool :=
  let s := (d.node i : ℚ)/10^13
  let c := (d.sum (d.node i) : ℚ)/10^18
  decide (0 < s ∧ rootOK 0.1 s ∧ rootOK 0.355 s ∧ modelBound s - 0.000025 ≤ c ∧
    (if i = last then 0.99 ≤ c else d.node i ≤ d.node (i+1) ∧
      100*d.node (i+1) ≤ 105*d.node i))

def Valid (d : Data) : Prop :=
  d.node 0 = 10^8 ∧ d.weight 0 = 10^11 ∧
  (List.range 2001).all d.checkAngle = true ∧
  (List.range bins).all d.checkRadius = true ∧
  (List.range (last+1)).all d.checkNode = true

instance (d : Data) : Decidable (Valid d) := by unfold Valid; infer_instance

private def vector (n : ℕ) (f : ℕ → ℕ) : Array ℕ :=
  ((List.range n).map f).toArray

private def sequence (n init : ℕ) (f : ℕ → ℕ) : Array ℕ :=
  (List.range n).foldl (fun (b : Array ℕ) _ ↦ b.push (f b.back!)) #[init]

def data : Data where
  highTable := vector 2001 fun i ↦ floorNat (10^7 * left (i/2000))
  lowTable := vector 2001 fun i ↦ floorNat (10^7 * right (i/2000))
  radTable := vector bins fun i ↦
    let t := ((i+1 : ℕ) : ℚ)/2000
    let a := 10^13*t*(0.5585678+0.1428161*t)^2
    (a.num.toNat+a.den-1)/a.den
  weightTable := sequence bins (10^11) fun x ↦ (x*7996001+7999999)/8000000
  nodeTable := sequence last (10^8) fun x ↦ 105*x/100

end Grothe.LowerAnalytic.RadialTail.Angle.Table
