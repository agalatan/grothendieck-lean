import QuantumXY.StarBounds
import QuantumXY.PhaseBounds
import QuantumXY.PayBounds
import QuantumXY.ScoreBounds

/-! A five-coordinate cover for the covariance inequality.

The generator chooses only a split or a candidate witness (index, two multipliers,
and an optional negative-sign bit for the first multiplier). The verifier computes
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

def Box.owed (b : Box) :=
  upper b.yl b.yh * b.a + upper b.vl b.vh * b.d -
    (432000 + fourZetaLo b.yh + fourZetaLo b.vh)*U

def Box.value (b : Box) (k : ℕ) :=
  gain (ph b.tl b.th) b.tl b.u b.a b.yh b.rl b.d b.vh k

def Box.cash (b : Box) (k : ℕ) :=
  cashLo (ex b.tl b.th) b.u b.rl (b.value k)

def leaf (b : Box) (code : ℕ) : Bool :=
  let k := if code % 8 = 0 then 0 else (code >>> 3) % 512
  let f := (code >>> 12) % 16777216
  let g := (code >>> 36) % 16777216
  let neg := (code >>> 60) % 2 == 1
  decide (b.yh ≤ U) && decide (b.vh ≤ U) && decide (b.th ≤ 2*U) &&
  (decide (b.a < b.u) || decide (b.d < b.rl) || decide (b.yh*b.vh < b.u*b.rl) ||
    if code % 8 = 2 then
      if neg then
        payNeg b.u b.a b.rl b.d (lower b.yl b.yh) (lower b.vl b.vh)
          (midHi b.yl b.yh) (mid b.vl b.vh) f g b.owed (b.cash k) (specLo (b.value k))
      else
        pay b.a b.d (lower b.yl b.yh) (lower b.vl b.vh) (mid b.yl b.yh) (mid b.vl b.vh)
          f g b.owed (b.cash k) (specLo (b.value k))
    else decide (b.owed ≤ b.cash k))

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
