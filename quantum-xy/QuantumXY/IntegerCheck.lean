import QuantumXY.StarBounds
import QuantumXY.PhaseBounds
import QuantumXY.TiltPot
import QuantumXY.TripletPay

/-! A five-coordinate cover for the triplet inequality.

The generator chooses only a split or a candidate witness (index, two signed shifts,
and two triplet multipliers). The verifier computes
every interval bound itself in natural-number arithmetic. -/
namespace QuantumXY.Refined.Cert

/-- Adjacent closed rectangles may overlap at a cut. The first coordinate is 1+t. -/
structure Box where
  tl : ℕ
  th : ℕ
  yl : ℕ
  yh : ℕ
  vl : ℕ
  vh : ℕ
  ql : ℕ
  qh : ℕ
  rl : ℕ
  rh : ℕ

def root : Box := ⟨0,2*U,0,U,0,U,0,U,0,U⟩

def leftBox (b : Box) (i p : ℕ) : Box :=
  if i = 3 then {b with th := p} else if i = 4 then {b with yh := p}
  else if i = 5 then {b with vh := p} else if i = 6 then {b with qh := p}
  else {b with rh := p}

def rightBox (b : Box) (i p : ℕ) : Box :=
  if i = 3 then {b with tl := p} else if i = 4 then {b with yl := p}
  else if i = 5 then {b with vl := p} else if i = 6 then {b with ql := p}
  else {b with rl := p}

def limit (m x : ℕ) : ℕ := if x = 0 then U else 1+m/x

def Box.u (b : Box) := max b.ql b.rl

def Box.a (b : Box) := min b.qh
  (min (cap b.yl b.yh b.th) (limit (b.yh*b.vh) b.rl))

def Box.d (b : Box) := min b.rh
  (min b.a (min (cap b.vl b.vh b.th) (limit (b.yh*b.vh) b.u)))

/-- Enclose the price minus the vertex credit together at the two
positive-z corners. Remove the two unit offsets after adding the bounds. -/
def Box.owed (b : Box) :=
  (debtHi b.yl b.yh b.a + debtHi b.vl b.vh b.d - 2004000)*U

def Box.value (b : Box) (k : ℕ) :=
  if k = 511 ∧ 1300000 ≤ b.tl ∧ 400000 ≤ b.u ∧ b.vh ≤ 50000 then 100000
  else gain (ph b.tl b.th + bonus b.tl b.th k) b.tl b.u b.a b.yh b.rl b.d b.vh k

def Box.cut (b : Box) (k : ℕ) :=
  cutLo (tiltLo b.th b.yl b.vl b.u b.rl) (b.value k)

def Box.cash (b : Box) (k : ℕ) := U*ex b.tl b.th + b.cut k

def Box.due (b : Box) (k : ℕ) := b.owed - b.cut k

def Box.reserve (b : Box) :=
  (creditLo b.yl b.yh + creditLo b.vl b.vh)*U

def tile (u a yl yh f l : ℕ) : Tile :=
  let v := f/2
  ⟨u, a, lower yl yh, mid yl yh, midHi yl yh,
    if f%2 = 0 then v else 0, if f%2 = 0 then 0 else v, l⟩

def Box.first (b : Box) (code : ℕ) :=
  tile b.u b.a b.yl b.yh ((code >>> 12)%2097152) ((code >>> 54)%1048576)

def Box.second (b : Box) (code : ℕ) :=
  tile b.rl b.d b.vl b.vh ((code >>> 33)%2097152) ((code >>> 74)%1048576)

def leaf (b : Box) (code : ℕ) : Bool :=
  let k := if code % 8 = 0 then 0 else (code >>> 3) % 512
  decide (b.yh ≤ U) && decide (b.vh ≤ U) && decide (b.th ≤ 2*U) &&
  (decide (b.a < b.u) || decide (b.d < b.rl) || decide (b.yh*b.vh < b.u*b.rl) ||
    if code % 8 = 2 then
      clearsBox (b.first code) (b.second code) (b.due k) (b.cash k) (specLo (b.value k)) b.reserve
    else decide (b.due k ≤ b.cash k))

/-- The code suggests an axis and a cut, or witnesses for a single box.
No assumptions on the encoding, the producer or the cut are required. -/
def check : ℕ → Box → ℕ → Bool
  | 0, _, _ => false
  | n+1, b, w =>
    let i := w % 8
    let p := (w >>> 3) % 2097152
    let len := (w >>> 24) % 65536
    if i < 3 then leaf b w else
      check n (leftBox b i p) (w >>> 40) &&
      check n (rightBox b i p) (w >>> (40+len))

/-- Small subtrees can be evaluated independently. An outer split has
the same semantics as one read by the recursive verifier. -/
inductive Cover : Box → Prop
  | verified {b : Box} (n w : ℕ) (h : check n b w = true) : Cover b
  | join {b : Box} (i k : ℕ) (hl : Cover (leftBox b i k)) (hr : Cover (rightBox b i k)) : Cover b

end QuantumXY.Refined.Cert
