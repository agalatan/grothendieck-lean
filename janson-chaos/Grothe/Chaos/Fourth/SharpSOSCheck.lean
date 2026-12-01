import Grothe.Chaos.Fourth.SOSCheck

/-!
# Computable pure-integer checker for sharp fourth-chaos `10 × 10` SOS cell certificates

This module defines the certificate data structures (`SharpSOSCell`, `SharpSOSTree`) and the
pure-integer / `ℚ` Boolean verifier (`checkSharpSOSCell`, `checkSharpSOSTree`) for the signed
`10 × 10` Malliavin–Stein SOS hierarchy certifying `E|F| < 79788456 / 100000000 < √(2 / π)` across
`s = E[F⁴] - 3 ∈ [s₀, 636]`.

Key design properties (for fast `decide +kernel` reduction and compact soundness in
`Grothe/Chaos/Fourth/SharpSOSSound.lean`):
1. **Perfect-square universal scaling**: `sharpMQ = 3 * 80⁶`, `sharpParamScale = 3 * 10¹⁸`, and
   `sharpSqrtScale = 3 * 80³ * 10⁹` satisfy `sharpSqrtScale² = sharpMQ * sharpParamScale`
   identically, so integer Gram factor outer products subtract directly from `sharpMQ * S * M` with
   zero extra rescaling.
2. **Degree-`≤ 6` Gram subtraction + diagonal dominance**: instead of `10 × 10` determinants, each
   matrix SOS block (`A` of size `4 × 4`, `Q` and `T` of size `10 × 10`) subtracts explicit rank-1
   polynomial outer products and certifies positivity of the tiny rounding residual via strict
   Bernstein diagonal dominance (`unitSegStrictOK` on `[0, 1]`, weighted `(1 + y)^{d_i + d_j}`
   `unitRayStrictOK` on `[0, ∞)`).
3. **1D rational secants + LP Farkas duals**: eliminates 3D vertex enumeration in Lean by certifying
   tightened coordinate intervals and both `tr(M³) ∈ [m², m^{3/2}]` branches via nonnegative integer
   Farkas multipliers over the 11-inequality contraction polytope.
-/

namespace Grothe.Chaos.Fourth

/-! ### Fixed integer and rational scales -/

/-- Integer scale `10⁶` for `omegaOp`. -/
def sharpOmScale : Int := 1000000

/-- Universal polynomial matrix multiplier `3 * D⁶` for per-cell knot denominator `D`
(when `20 ∣ D`, e.g. `D = 80` or `D = 240`). -/
def sharpMQ (D : Int) : Int := 3 * D ^ 6

/-- Integer parameter scale `3 * 10¹⁸`. -/
def sharpParamScale : Int := 3000000000000000000

/-- Integer Gram factor scale `3 * D³ * 10⁹`
(`(sharpSqrtScale D)² = sharpMQ D * sharpParamScale`). -/
def sharpSqrtScale (D : Int) : Int := 3 * D ^ 3 * 1000000000

/-- Integer denominator `10¹²` for LP Farkas dual multipliers. -/
def sharpFarkasScale : Int := 1000000000000

/-- Certified rational upper bound `0.79788456 < √(2 / π) = 0.7978845608...`. -/
def sharpBoundRat : ℚ := 79788456 / 100000000

/-! ### Generic `N × N` upper-triangular integer polynomial matrices -/

abbrev PMatN (N : ℕ) := Vector (Vector (List Int) N) N

def zeroPMatN (N : ℕ) : PMatN N :=
  Vector.replicate N (Vector.replicate N [])

def getPMN {N : ℕ} (M : PMatN N) (i j : Fin N) : List Int :=
  (M.get i).get j

/-- Add `c * P` to the symmetric quadratic form (`+c * P` on diagonal, `+(c/2) * P` off-diagonal;
callers pass `p2` already scaled so `addSymHalfPMN` adds `2 * pHalf` on `i = j` and `pHalf` on
`i ≠ j`, avoiding any integer division!). -/
def addSymEntryPMN {N : ℕ} (M : PMatN N) (i j : Fin N) (pDiag pOff : List Int) : PMatN N :=
  if i == j then
    let row := M.get i
    M.set i (row.set i (pAdd (row.get i) pDiag))
  else
    let a : Fin N := if i.1 ≤ j.1 then i else j
    let b : Fin N := if i.1 ≤ j.1 then j else i
    let rowA := M.get a
    M.set a (rowA.set b (pAdd (rowA.get b) pOff))

/-- Add raw upper-triangular entry `p` directly at `(min i j, max i j)`. -/
def addUpperRawPMN {N : ℕ} (M : PMatN N) (i j : Fin N) (p : List Int) : PMatN N :=
  let a : Fin N := if i.1 ≤ j.1 then i else j
  let b : Fin N := if i.1 ≤ j.1 then j else i
  let rowA := M.get a
  M.set a (rowA.set b (pAdd (rowA.get b) p))

/-- Add `scaleHalf * ((vA · z)(vB · z) + (vB · z)(vA · z)) * P` to upper-triangular `M` (`N ≥ 4`),
where `vA, vB : Vector Int 4` act on indices `0..3`: contributes `2 * scaleHalf * vA_i * vB_i * P`
on diagonal `(i, i)` and `scaleHalf * (vA_i * vB_j + vA_j * vB_i) * P` on `i < j`. -/
def addLinProd4PMN {N : ℕ} (hN : 4 ≤ N) (M : PMatN N)
    (vA vB : Vector Int 4) (p : List Int) (scaleHalf : Int) : PMatN N :=
  (List.finRange 4).foldl (fun acc i ↦
    let ai := vA.get i
    (List.finRange 4).foldl (fun acc2 j ↦
      if i.1 ≤ j.1 then
        let c := if i == j then 2 * scaleHalf * ai * vB.get i
                 else scaleHalf * (ai * vB.get j + vA.get j * vB.get i)
        if c == 0 then acc2
        else addUpperRawPMN acc2 ⟨i.1, by omega⟩ ⟨j.1, by omega⟩ (pScale c p)
      else acc2) acc) M

def tauVec4 : Fin 3 → Vector Int 4
  | ⟨0, _⟩ => #v[1, 3, 3, 1]
  | ⟨1, _⟩ => #v[1, 2, 1, 0]
  | ⟨2, _⟩ => #v[1, 1, 0, 0]

def uVec4 : Fin 3 → Vector Int 4
  | ⟨0, _⟩ => #v[0, 3, 3, 1]
  | ⟨1, _⟩ => #v[0, 2, 1, 0]
  | ⟨2, _⟩ => #v[0, 1, 0, 0]

def e0Vec4 : Vector Int 4 := #v[1, 0, 0, 0]

/-! ### Rank-1 Gram outer-product subtraction and basis row decoders -/

/-- Subtract `mult(w) * (∑_i P_i(w) z_i)²` from upper-triangular `M`. -/
def subRank1Outer {N : ℕ} (M : PMatN N) (mult : List Int) (P : Vector (List Int) N) : PMatN N :=
  Vector.ofFn fun i ↦ Vector.ofFn fun j ↦
    if i.1 ≤ j.1 then
      pSub (getPMN M i j) (pMul mult (pMul (P.get i) (P.get j)))
    else []

def subGramRows {N : ℕ} (M : PMatN N) (mult : List Int)
    (decode : List Int → Vector (List Int) N) (rows : List (List Int)) : PMatN N :=
  rows.foldl (fun acc r ↦ subRank1Outer acc mult (decode r)) M

def decodeRowA0 (r : List Int) : Vector (List Int) 4 :=
  #v[[r.getD 0 0, r.getD 1 0, r.getD 2 0, r.getD 3 0],
     [r.getD 4 0, r.getD 5 0, r.getD 6 0],
     [r.getD 7 0, r.getD 8 0, r.getD 9 0],
     [r.getD 10 0, r.getD 11 0, r.getD 12 0]]

def decodeRowA1 (r : List Int) : Vector (List Int) 4 :=
  #v[[r.getD 0 0, r.getD 1 0, r.getD 2 0],
     [r.getD 3 0, r.getD 4 0],
     [r.getD 5 0, r.getD 6 0],
     [r.getD 7 0, r.getD 8 0]]

def decodeRowQ0 (r : List Int) : Vector (List Int) 10 :=
  #v[[r.getD 0 0, r.getD 1 0, r.getD 2 0, r.getD 3 0],
     [r.getD 4 0, r.getD 5 0, r.getD 6 0],
     [r.getD 7 0, r.getD 8 0, r.getD 9 0],
     [r.getD 10 0, r.getD 11 0, r.getD 12 0],
     [r.getD 13 0], [r.getD 14 0], [r.getD 15 0],
     [r.getD 16 0], [r.getD 17 0], [r.getD 18 0]]

def decodeRowQ1 (r : List Int) : Vector (List Int) 10 :=
  #v[[r.getD 0 0, r.getD 1 0, r.getD 2 0],
     [r.getD 3 0, r.getD 4 0],
     [r.getD 5 0, r.getD 6 0],
     [r.getD 7 0, r.getD 8 0],
     [r.getD 9 0], [r.getD 10 0], [r.getD 11 0],
     [r.getD 12 0], [r.getD 13 0], [r.getD 14 0]]

def decodeRowT0 (r : List Int) : Vector (List Int) 10 :=
  #v[[r.getD 0 0, r.getD 1 0, r.getD 2 0, r.getD 3 0],
     [r.getD 4 0, r.getD 5 0],
     [r.getD 6 0, r.getD 7 0],
     [r.getD 8 0, r.getD 9 0],
     [r.getD 10 0], [r.getD 11 0], [r.getD 12 0],
     [r.getD 13 0], [r.getD 14 0], [r.getD 15 0]]

def decodeRowT1 (r : List Int) : Vector (List Int) 10 :=
  #v[[r.getD 0 0, r.getD 1 0, r.getD 2 0],
     [r.getD 3 0], [r.getD 4 0], [r.getD 5 0],
     [], [], [], [], [], []]

/-! ### Residual diagonal dominance checks on `[0, 1]` and `[0, ∞)` -/

def upperPairIdx (i j : ℕ) : ℕ :=
  let a := min i j
  let b := max i j
  b * (b - 1) / 2 + a

def onePlusYPow : ℕ → List Int
  | 0 => [1]
  | k + 1 => pMul [1, 1] (onePlusYPow k)

def tailDeg10 (i : Fin 10) : ℕ :=
  if i.1 == 0 then 3 else if i.1 ≤ 3 then 1 else 0

/-- Strict polynomial diagonal dominance of `R` on `w ∈ [0, 1]` (`deg ≤ 6`). -/
def checkDiagDomSeg {N : ℕ} (R : PMatN N) (rBar : List Int) : Bool :=
  decide (rBar.length == N * (N - 1) / 2) &&
  rBar.all (fun b ↦ decide (0 ≤ b)) &&
  (List.finRange N).all (fun i ↦
    let rowSum : Int := (List.finRange N).foldl (fun acc j ↦
      if i == j then acc else acc + rBar.getD (upperPairIdx i.1 j.1) 0) 0
    unitSegStrictOK 6 (pSub (getPMN R i i) [rowSum]) &&
    (List.finRange N).all fun j ↦
      if i.1 < j.1 then
        let bij := rBar.getD (upperPairIdx i.1 j.1) 0
        let rij := getPMN R i j
        unitSegStrictOK 6 (pSub [bij] rij) && unitSegStrictOK 6 (pAdd [bij] rij)
      else true)

/-- Strict `(1 + y)^{d_i + d_j}`-weighted polynomial diagonal dominance of `R` on `y ∈ [0, ∞)`. -/
def checkDiagDomTail (R : PMatN 10) (rBar : List Int) : Bool :=
  decide (rBar.length == 45) &&
  rBar.all (fun b ↦ decide (0 ≤ b)) &&
  (List.finRange 10).all (fun i ↦
    let di2 := 2 * tailDeg10 i
    let rowSum : Int := (List.finRange 10).foldl (fun acc j ↦
      if i == j then acc else acc + rBar.getD (upperPairIdx i.1 j.1) 0) 0
    unitRayStrictOK di2 (pSub (getPMN R i i) (pScale rowSum (onePlusYPow di2))) &&
    (List.finRange 10).all fun j ↦
      if i.1 < j.1 then
        let dij := tailDeg10 i + tailDeg10 j
        let bij := rBar.getD (upperPairIdx i.1 j.1) 0
        let cap := pScale bij (onePlusYPow dij)
        let rij := getPMN R i j
        unitRayStrictOK dij (pSub cap rij) && unitRayStrictOK dij (pAdd cap rij)
      else true)

/-! ### Exact integer spline polynomial builders (`knots` at denominator `D`, `k0`) -/

def pBubbleW (v0 v1 b2 b3 b4 : Int) : List Int :=
  [v0, v1 - v0 + b2 - b3, -b2 + 3 * b3 + b4, -2 * b3 - 2 * b4, b4]

def buildG0Knots (knots : List Int) (k0 : ℕ) (phi0 b2 b4 : List Int) (K : ℕ) : List Int :=
  let steps : List Int := (List.range K).map fun m ↦
    let dm := knots.getD (m + 1) 0 - knots.getD m 0
    dm * (30 * (phi0.getD m 0 + phi0.getD (m + 1) 0) + 10 * b2.getD m 0 + 2 * b4.getD m 0)
  let raw := prefixSums steps
  let gAtK0 := raw.getD k0 0
  raw.map (· - gAtK0)

def g0PolyW (g0m dm p0 p1 b2 b3 b4 : Int) : List Int :=
  [g0m, 60 * dm * p0, 30 * dm * (p1 - p0 + b2 - b3),
   20 * dm * (-b2 + 3 * b3 + b4), -30 * dm * (b3 + b4), 12 * dm * b4]

def buildCubPrimKnots (knots v b2 : List Int) (K : ℕ) : List Int :=
  prefixSums <| (List.range K).map fun m ↦
    let dm := knots.getD (m + 1) 0 - knots.getD m 0
    dm * (6 * (v.getD m 0 + v.getD (m + 1) 0) + 2 * b2.getD m 0)

def cubPrimW (gm dm v0 v1 b2 b3 : Int) : List Int :=
  [gm, 12 * dm * v0, 6 * dm * (v1 - v0 + b2 - b3), 4 * dm * (-b2 + 3 * b3), -6 * dm * b3]

def buildH9Knots (knots p b2 g8 : List Int) (K : ℕ) : List Int :=
  prefixSums <| (List.range K).map fun m ↦
    let dm := knots.getD (m + 1) 0 - knots.getD m 0
    dm * g8.getD m 0 + dm * dm * (4 * p.getD m 0 + 2 * p.getD (m + 1) 0 + b2.getD m 0)

def h9PolyW (hm gm dm p0 p1 b2 : Int) : List Int :=
  [hm, dm * gm, 6 * dm * dm * p0, 2 * dm * dm * (p1 - p0 + b2), -dm * dm * b2]

/-! ### Certificate structures (`SharpSegCert`, `SharpTailCert`, `SharpSOSCell`, `SharpSOSTree`) -/

structure SharpSegCert where
  rowsA0 : List (List Int)
  rowsA1 : List (List Int)
  rBarA : List Int
  rowsQ0 : List (List Int)
  rowsQ1 : List (List Int)
  rBarQ : List Int

structure SharpTailCert where
  rowsT0 : List (List Int)
  rowsT1 : List (List Int)
  rBarT : List Int

structure SharpSOSCell where
  sLo : ℚ
  sHi : ℚ
  a1Lo : ℚ
  a1Hi : ℚ
  a2Lo : ℚ
  a2Hi : ℚ
  a3Lo : ℚ
  a3Hi : ℚ
  tightLo : List ℚ
  tightHi : List ℚ
  boxDualsLo : List (List Int)
  boxDualsHi : List (List Int)
  smLoUb : ℚ
  smHiUb : ℚ
  qm : ℚ
  qK3 : ℚ
  sn3Ub : ℚ
  sn2Ub : ℚ
  m6Ub : ℚ
  rho12 : ℚ
  rho13 : ℚ
  rho23 : ℚ
  eta0 : List Int
  eta1 : List Int
  knotDen : ℕ
  knots : List Int
  k0Idx : ℕ
  omegaOp : Int
  c0 : Int
  x1 : Int
  b2 : Int
  k3P : Int
  k3M : Int
  c4 : Int
  lst1 : Int
  xj1 : Int
  xj3 : Int
  xj2Id : Int
  ru2 : Int
  ru3 : Int
  mj : List Int
  mw : List Int
  qj4 : List Int
  syz4 : List Int
  lj13P : Int
  lj13M : Int
  mr6 : Int
  phi0 : List Int
  phi0B2 : List Int
  phi0B3 : List Int
  phi0B4 : List Int
  phik : List (List Int)
  phikB2 : List (List Int)
  phikB3 : List (List Int)
  psik : List (List Int)
  psikB2 : List (List Int)
  psikB3 : List (List Int)
  phi8 : List (List Int)
  phi8B2 : List (List Int)
  q0cW : List (List (List Int))
  q0cTailL : List (List Int)
  q0cTailR : List (List Int)
  xiw1 : List Int
  xiw2 : List Int
  xiw0 : List Int
  a1 : List Int
  b1 : List Int
  lB1 : List Int
  a2a : List Int
  b2a : List Int
  lB2a : List Int
  a2b : List Int
  b2b : List Int
  lB2b : List Int
  a3 : List Int
  b3 : List Int
  lB3 : List Int
  stk : List (List Int)
  stij : List (List Int)
  stjSq : List (List (List Int))
  tailTk0 : List (List Int)
  tailTk2 : List (List Int)
  tailTij : List (List Int)
  tailTjSq : List (List (List Int))
  t0Poly : List (List Int)
  segs : List SharpSegCert
  tailL : SharpTailCert
  tailR : SharpTailCert
  symM6 : Option (ℚ × ℚ × ℚ × ℚ) := none

/-- Axis-aligned rational sub-box `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`. -/
structure SharpBox where
  sLo : ℚ
  sHi : ℚ
  a1Lo : ℚ
  a1Hi : ℚ
  a2Lo : ℚ
  a2Hi : ℚ
  a3Lo : ℚ
  a3Hi : ℚ
  deriving DecidableEq, Repr

/-- Extract the bounding box of a `SharpSOSCell`. -/
def sharpCellBox (c : SharpSOSCell) : SharpBox :=
  ⟨c.sLo, c.sHi, c.a1Lo, c.a1Hi, c.a2Lo, c.a2Hi, c.a3Lo, c.a3Hi⟩

/-- Axis of a binary BSP split (`0 = s`, `1 = a₁`, `2 = a₂`, `3 = a₃`). -/
inductive SplitAxis where
  | s | a1 | a2 | a3
  deriving DecidableEq, Repr

/-- Binary space partition covering `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`.
Leaves either hold a `SharpBox` certified by a `SharpSOSCell` theorem, or carry an 11-element
nonnegative Farkas infeasibility witness `yInfeas` proving the sub-box has empty intersection
with the fourth-chaos contraction polytope. -/
inductive SharpSOSTree where
  | leaf (box : SharpBox)
  | empty (box : SharpBox) (yInfeas : List Int)
  | split (axis : SplitAxis) (mid : ℚ) (left right : SharpSOSTree)
  deriving DecidableEq, Repr

/-! ### Global polynomial assembly and segment / tail checkers -/

def quadPairs6 : List (Fin 3 × Fin 3 × Fin 10) :=
  [(0, 0, 4), (1, 1, 5), (2, 2, 6), (0, 1, 7), (0, 2, 8), (1, 2, 9)]

def quadEig6 : Fin 6 → Int
  | ⟨0, _⟩ => 4 | ⟨1, _⟩ => 8 | ⟨2, _⟩ => 12
  | ⟨3, _⟩ => 6 | ⟨4, _⟩ => 8 | ⟨5, _⟩ => 10

/-- Assemble global polynomial terms + `-sgn * x` in `sharpMQ D * sharpParamScale` units at
`rD(u) = D * x(u)` (`D = c.knotDen`). -/
def buildGlobalBase10 (c : SharpSOSCell) (rD : List Int) (sgn : Int) : PMatN 10 :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let rD_2 := pMul rD rD
  let rD_3 := pMul rD_2 rD
  let rD_4 := pMul rD_2 rD_2
  let rD_6 := pMul rD_4 rD_2
  let M := zeroPMatN 10
  let M := addUpperRawPMN M 0 0 [mq * (c.c0 - c.b2 + 3 * c.c4 - 15 * c.mr6)]
  let M := addUpperRawPMN M 1 1 [mq * c.mj.getD 0 0]
  let M := addUpperRawPMN M 1 2 [mq * c.mj.getD 1 0]
  let M := addUpperRawPMN M 2 2 [mq * c.mj.getD 2 0]
  let M := addUpperRawPMN M 1 3 [mq * c.mj.getD 3 0]
  let M := addUpperRawPMN M 2 3 [mq * c.mj.getD 4 0]
  let M := addUpperRawPMN M 3 3 [mq * c.mj.getD 5 0]
  let M := addUpperRawPMN M 4 4 [mq * c.qj4.getD 0 0]
  let M := addUpperRawPMN M 5 5 [mq * c.qj4.getD 1 0]
  let M := addUpperRawPMN M 6 6 [mq * c.qj4.getD 2 0]
  let M := addUpperRawPMN M 7 7 [mq * (c.qj4.getD 3 0 - c.syz4.getD 0 0)]
  let M := addUpperRawPMN M 8 8 [mq * (c.qj4.getD 4 0 - c.syz4.getD 1 0)]
  let M := addUpperRawPMN M 9 9 [mq * (c.qj4.getD 5 0 - c.syz4.getD 2 0)]
  let M := addUpperRawPMN M 4 5 [hMQ * c.syz4.getD 0 0]
  let M := addUpperRawPMN M 4 6 [hMQ * c.syz4.getD 1 0]
  let M := addUpperRawPMN M 5 6 [hMQ * c.syz4.getD 2 0]
  let M := addUpperRawPMN M 1 4 [hMQ * (c.lj13P - c.lj13M)]
  let M := addUpperRawPMN M 0 0 (pScale ((mq / D) * (c.x1 - sgn * sharpParamScale)) rD)
  let M := addUpperRawPMN M 0 0 (pScale ((mq / D2) * (c.b2 + 3 * c.lst1)) rD_2)
  let M := addUpperRawPMN M 0 0 (pScale ((mq / (D2 * D)) * (c.k3P - c.k3M + c.xj2Id)) rD_3)
  let M := addUpperRawPMN M 0 0 (pScale ((mq / (D2 * D2)) * (-c.c4 - c.lst1)) rD_4)
  let M := addUpperRawPMN M 0 0 (pScale (3 * c.mr6) rD_6)
  let M := addUpperRawPMN M 0 1
    (pScale ((mq / (2 * D2)) * (9 * c.lst1 + 2 * c.ru2 + c.ru3)) rD_2)
  let M := addUpperRawPMN M 0 2 (pScale ((mq / (2 * D2)) * (9 * c.lst1 + c.ru2)) rD_2)
  let M := addUpperRawPMN M 0 3 (pScale ((mq / (2 * D2)) * (3 * c.lst1)) rD_2)
  let M := addUpperRawPMN M 0 1 (pScale ((mq / (2 * D)) * c.xj1) rD)
  let M := addUpperRawPMN M 0 2 (pScale (-3 * (mq / D) * c.xj2Id) rD)
  addUpperRawPMN M 0 3 (pScale ((mq / (2 * D)) * c.xj3) rD)

def checkSharpSegOK (c : SharpSOSCell) (g0 : List Int)
    (gk hk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6)
    (m : ℕ) : Bool :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let sgn : Int := if m < c.k0Idx then -1 else 1
  let rD : List Int := [um, dm]
  let seg := c.segs.getD m ⟨[], [], [], [], [], []⟩
  -- Spline polynomials on segment m:
  let p00 := c.phi0.getD m 0; let p01 := c.phi0.getD (m + 1) 0
  let b02 := c.phi0B2.getD m 0; let b03 := c.phi0B3.getD m 0; let b04 := c.phi0B4.getD m 0
  let phi0W := pBubbleW p00 p01 b02 b03 b04
  let g0W := g0PolyW (g0.getD m 0) dm p00 p01 b02 b03 b04
  let phikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let gkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let psikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let hkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    cubPrimW ((hk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let phi8W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0 0
  let g8W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    cubPrimW ((g8.get q).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0
  let h9W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
      (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)
  let xiw1W := pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)
  let xiw2W := pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)
  let xiw0W := pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)
  let lB1W := pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)
  let lB2SumW := pAdd (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0))
                      (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0))
  let lB3W := pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)
  let lBOn0 := pAdd (pScale 3 lB1W) (pAdd (pScale 2 lB2SumW) lB3W)
  let lBOn1 := pAdd (pScale 3 lB1W) lB2SumW
  let lBOn2 := lB1W
  let t0Wm := c.t0Poly.getD m []
  -- 1. Assemble 4x4 gradient matrix A_m(w) in sharpMQ D * S units:
  let scH9 := mq / (12 * D2)
  let scGk := mq / (24 * D)
  let A := zeroPMatN 4
  let A := addUpperRawPMN A 0 0 (pScale mq t0Wm)
  let A := addUpperRawPMN A 0 1
    (pSub (pScale hMQ (pSub lBOn0 (psikW.get 0))) (pScale scGk (gkW.get 0)))
  let A := addUpperRawPMN A 0 2
    (pSub (pScale hMQ (pSub lBOn1 (psikW.get 1))) (pScale scGk (gkW.get 1)))
  let A := addUpperRawPMN A 0 3
    (pSub (pScale hMQ (pSub lBOn2 (psikW.get 2))) (pScale scGk (gkW.get 2)))
  let A := addUpperRawPMN A 1 1
    (pAdd [mq * c.mw.getD 0 0] (pAdd (pScale (2 * scH9) (h9W.get 0)) (pScale mq xiw1W)))
  let A := addUpperRawPMN A 2 2 (pAdd [mq * c.mw.getD 2 0] (pScale (2 * scH9) (h9W.get 1)))
  let A := addUpperRawPMN A 3 3 (pAdd [mq * c.mw.getD 5 0] (pScale (2 * scH9) (h9W.get 2)))
  let A := addUpperRawPMN A 1 2 (pAdd [mq * c.mw.getD 1 0] (pScale scH9 (h9W.get 3)))
  let A := addUpperRawPMN A 1 3 (pAdd [mq * c.mw.getD 3 0] (pScale scH9 (h9W.get 4)))
  let A := addUpperRawPMN A 2 3 (pAdd [mq * c.mw.getD 4 0] (pScale scH9 (h9W.get 5)))
  let A := addLinProd4PMN le_rfl A (uVec4 1) (uVec4 1) xiw2W hMQ
  let A := addLinProd4PMN le_rfl A (uVec4 0) (uVec4 0) xiw0W hMQ
  let RA := subGramRows (subGramRows A [1] decodeRowA0 seg.rowsA0) [0, 1, -1] decodeRowA1 seg.rowsA1
  let okA := checkDiagDomSeg RA seg.rBarA
  -- 2. Assemble 10x10 polynomial matrix Q_m(w) in sharpMQ D * S units:
  let h4_10 : 4 ≤ 10 := by decide
  let Q := buildGlobalBase10 c rD sgn
  let Q := addUpperRawPMN Q 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rD g0W)) (pScale (4 * mq) phi0W))
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (uVec4 0) phi0W (-4 * hMQ)
  let Q := (List.finRange 3).foldl (fun acc k ↦
    let pk := phikW.get k
    let brk := pAdd (pSub (pScale (mq / (6 * D2)) (pMul rD (gkW.get k)))
                          (pScale (2 * mq) pk))
                    (pScale (((k.1 + 1 : ℕ) : Int) * (mq / (12 * D))) (hkW.get k))
    let acc1 := addUpperRawPMN acc 0 ⟨k.1 + 1, by omega⟩ brk
    let jVec : Vector Int 4 := Vector.ofFn fun u ↦ if u.1 == k.1 + 1 then 1 else 0
    addLinProd4PMN h4_10 acc1 (uVec4 0) jVec pk (-4 * hMQ)) Q
  let Q := (List.finRange 6).foldl (fun acc q ↦
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let q0cm := (c.q0cW.getD q.1 []).getD m []
    let p8 := phi8W.get q
    let eig := quadEig6 q
    let p89 := pSub (pSub (pScale (mq / (3 * D2)) (pMul rD (g8W.get q)))
                          (pScale (4 * mq) p8))
                    (pScale (eig * scH9) (h9W.get q))
    let p89Half := pSub (pSub (pScale (mq / (6 * D2)) (pMul rD (g8W.get q)))
                              (pScale (2 * mq) p8))
                        (pScale ((eig / 2) * scH9) (h9W.get q))
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ q0cm)
    let acc2 := addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) q0cm) (pScale (-hMQ) q0cm)
    let acc3 := addSymEntryPMN acc2 aIdx bIdx p89 p89Half
    let acc4 := addUpperRawPMN acc3 1 cCol (pScale (-6 * mq) p8)
    let acc5 := addUpperRawPMN acc4 2 cCol (pScale (-6 * mq) p8)
    addUpperRawPMN acc5 3 cCol (pScale (-2 * mq) p8)) Q
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2) xiw1W
    (-4 * ((mq / sharpOmScale) / 2) * c.omegaOp)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2) xiw2W (-8 * hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1) xiw0W (-12 * hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0) t0Wm (-4 * hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 1)
    (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 0)
    (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1)
    (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2)
    (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2)
    (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0)
    (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0)
    (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2)
    (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) (-hMQ)
  let Q := (List.finRange 3).foldl (fun acc k ↦
    let stkm := c.stk.getD k.1 []
    let acc1 := addLinProd4PMN h4_10 acc e0Vec4 (tauVec4 k)
      (pLinW (stkm.getD m 0) (stkm.getD (m + 1) 0)) (-hMQ)
    (List.finRange 3).foldl (fun acc2 bSq ↦
      let stArr := (c.stjSq.getD k.1 []).getD bSq.1 []
      let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
      let acc3 := addUpperRawPMN acc2 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
        (pScale (-mq) pSt)
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
      let acc4 := addUpperRawPMN acc3 1 cSq (pScale (-uk.get 1 * hMQ) pSt)
      let acc5 := addUpperRawPMN acc4 2 cSq (pScale (-uk.get 2 * hMQ) pSt)
      addUpperRawPMN acc5 3 cSq (pScale (-uk.get 3 * hMQ) pSt)) acc1) Q
  let sij0 := c.stij.getD 0 []; let sij1 := c.stij.getD 1 []; let sij2 := c.stij.getD 2 []
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1)
    (pLinW (sij0.getD m 0) (sij0.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 2)
    (pLinW (sij1.getD m 0) (sij1.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2)
    (pLinW (sij2.getD m 0) (sij2.getD (m + 1) 0)) (-hMQ)
  let RQ := subGramRows (subGramRows Q [1] decodeRowQ0 seg.rowsQ0) [0, 1, -1] decodeRowQ1 seg.rowsQ1
  okA && checkDiagDomSeg RQ seg.rBarQ

def checkSharpTailOK (c : SharpSOSCell) (g0End : Int) (isRight : Bool) : Bool :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let K := c.knots.length - 1
  let kEnd := if isRight then K else 0
  let sSide := if isRight then 1 else 0
  let sgn : Int := if isRight then 1 else -1
  let hD : Int := if isRight then 4 * D else -4 * D
  let uEnd := c.knots.getD kEnd 0
  let rDY : List Int := [uEnd, hD]
  let rDY2 := pMul rDY rDY
  let qTails := if isRight then c.q0cTailR else c.q0cTailL
  let tCert := if isRight then c.tailR else c.tailL
  let h4_10 : 4 ≤ 10 := by decide
  let T := buildGlobalBase10 c rDY sgn
  let T := (List.finRange 6).foldl (fun acc q ↦
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let qy := qTails.getD q.1 []
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ qy)
    addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) qy) (pScale (-hMQ) qy)) T
  let phi0End := c.phi0.getD kEnd 0
  let g0TailY : List Int := [g0End, 240 * D * sgn * phi0End]
  let T := addUpperRawPMN T 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rDY g0TailY)) [4 * mq * phi0End])
  let T := addLinProd4PMN h4_10 T e0Vec4 (uVec4 0) [phi0End] (-4 * hMQ)
  let x2SubSq := pSub rDY2 [uEnd * uEnd]
  let tk0 := c.tailTk0.getD sSide []
  let tk2 := c.tailTk2.getD sSide []
  let tij := c.tailTij.getD sSide []
  let tjSq := c.tailTjSq.getD sSide []
  let T := (List.finRange 3).foldl (fun acc k ↦
    let acc1 := addLinProd4PMN h4_10 acc e0Vec4 (tauVec4 k) [tk0.getD k.1 0] (-hMQ)
    let acc2 := addLinProd4PMN h4_10 acc1 e0Vec4 (tauVec4 k)
      (pScale (tk2.getD k.1 0) x2SubSq) (-(mq / (2 * D2)))
    (List.finRange 3).foldl (fun acc3 bSq ↦
      let stVal := (tjSq.getD k.1 []).getD bSq.1 0
      let acc4 := addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
        [-mq * stVal]
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
      let acc5 := addUpperRawPMN acc4 1 cSq [-uk.get 1 * hMQ * stVal]
      let acc6 := addUpperRawPMN acc5 2 cSq [-uk.get 2 * hMQ * stVal]
      addUpperRawPMN acc6 3 cSq [-uk.get 3 * hMQ * stVal]) acc2) T
  let T := addLinProd4PMN h4_10 T (tauVec4 0) (tauVec4 1) [tij.getD 0 0] (-hMQ)
  let T := addLinProd4PMN h4_10 T (tauVec4 0) (tauVec4 2) [tij.getD 1 0] (-hMQ)
  let T := addLinProd4PMN h4_10 T (tauVec4 1) (tauVec4 2) [tij.getD 2 0] (-hMQ)
  let RT := subGramRows (subGramRows T [1] decodeRowT0 tCert.rowsT0) [0, 1] decodeRowT1 tCert.rowsT1
  checkDiagDomTail RT tCert.rBarT

/-! ### 11-inequality polytope, 1D secants, and LP Farkas dual checker -/

def polyMatRow (r : ℕ) : ℚ × ℚ × ℚ :=
  match r with
  | 0 => (-1, 0, 0)
  | 1 => (1, 0, 0)
  | 2 => (0, -1, 0)
  | 3 => (0, 1, 0)
  | 4 => (0, 0, -1)
  | 5 => (0, 0, 1)
  | 6 => (-10, 0, 1)
  | 7 => (-3, -4, 3)
  | 8 => (1, 2, -1)
  | 9 => (-9 / 4, -3 / 2, -3 / 4)
  | _ => (9 / 4, 3 / 2, 3 / 4)

def checkFarkasDualGe (bVec : Vector ℚ 11) (y : List Int) (c1 c2 c3 : ℚ) : Bool × ℚ :=
  let F : ℚ := (sharpFarkasScale : ℚ)
  let okLen := decide (y.length == 11) && y.all (fun v ↦ decide (0 ≤ v))
  let lhs1 : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + (polyMatRow r).1 * ((y.getD r 0 : ℚ) / F)) 0
  let lhs2 : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + (polyMatRow r).2.1 * ((y.getD r 0 : ℚ) / F)) 0
  let lhs3 : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + (polyMatRow r).2.2 * ((y.getD r 0 : ℚ) / F)) 0
  let ub : ℚ := (List.finRange 11).foldl
    (fun acc r ↦ acc + bVec.get r * ((y.getD r.1 0 : ℚ) / F)) 0
  (okLen && decide (c1 ≤ lhs1) && decide (c2 ≤ lhs2) && decide (c3 ≤ lhs3), ub)

def secant1D (u0 u1 f0 f1 : ℚ) : ℚ × ℚ :=
  if u1 ≤ u0 then (f1, 0)
  else
    let sl := (f1 - f0) / (u1 - u0)
    (f0 - sl * u0, sl)

def symM6Bound (sTop y1 sM sBt sCt sMh sBh : ℚ) : ℚ :=
  15 * sTop + 10 * y1
    + 34560 * sM ^ 2 * sBt + 69120 * sM * sBt ^ 2 + 259200 * sM * sBt * sCt
    + 115200 * sM * sCt ^ 2 + 725760 * sBt ^ 2 * sCt + 1209600 * sBt * sCt ^ 2
    + 768000 * sCt ^ 3 + 5760 * (sM * sBh) ^ 2 + 233280 * (sBt * sMh) ^ 2
    + 345600 * (sBt * sMh) * (sCt * sBh) + 116640 * (sBt * sBh) ^ 2
    + 34560 * (sBt * sBh) * (sCt * sMh) + 259200 * (sCt * sBh) ^ 2
    + 46080 * (sCt * sMh) * (sM * sMh) + 230400 * (sCt * sMh) ^ 2

def checkSymM6Ok (sTop y1 z1 sM sB m6Ub : ℚ) (opt : Option (ℚ × ℚ × ℚ × ℚ)) : Bool :=
  match opt with
  | none => false
  | some (sBt, sCt, sMh, sBh) =>
    decide (0 ≤ sBt) && decide (y1 / 216 ≤ sBt * sBt) &&
    decide (0 ≤ sCt) && decide (z1 / 320 ≤ sCt * sCt) &&
    decide (0 ≤ sMh) && decide (sM ≤ sMh * sMh) &&
    decide (0 ≤ sBh) && decide (sB ≤ sBh * sBh) &&
    decide (symM6Bound sTop y1 sM sBt sCt sMh sBh ≤ m6Ub)

def checkCellFarkasOK (c : SharpSOSCell) : Bool :=
  let S : ℚ := (sharpParamScale : ℚ)
  let bVec : Vector ℚ 11 :=
    #v[-c.a1Lo, c.a1Hi, -c.a2Lo, c.a2Hi, -c.a3Lo, c.a3Hi, 0, 0, 144, -c.sLo, c.sHi]
  let x0 := c.tightLo.getD 0 0; let y0 := c.tightLo.getD 1 0; let z0 := c.tightLo.getD 2 0
  let x1 := c.tightHi.getD 0 0; let y1 := c.tightHi.getD 1 0; let z1 := c.tightHi.getD 2 0
  -- 1. Check tightened box duals:
  let okBox :=
    decide (c.tightLo.length == 3) && decide (c.tightHi.length == 3) &&
    decide (c.boxDualsLo.length == 3) && decide (c.boxDualsHi.length == 3) &&
    (List.range 3).all fun coord ↦
      let tlo := c.tightLo.getD coord 0
      let thi := c.tightHi.getD coord 0
      let e1 : ℚ := if coord == 0 then 1 else 0
      let e2 : ℚ := if coord == 1 then 1 else 0
      let e3 : ℚ := if coord == 2 then 1 else 0
      let (okHi, ubHi) := checkFarkasDualGe bVec (c.boxDualsHi.getD coord []) e1 e2 e3
      let okLo : Bool :=
        if tlo == 0 then true
        else
          let (okL, ubNegL) := checkFarkasDualGe bVec (c.boxDualsLo.getD coord []) (-e1) (-e2) (-e3)
          okL && decide (tlo ≤ -ubNegL)
      decide (0 ≤ tlo) && decide (tlo ≤ thi) && okLo && okHi && decide (ubHi ≤ thi)
  -- 2. Check square-root & m6 witnesses:
  let mLo := x0 / 32; let mHi := x1 / 32; let mMid := (mLo + mHi) / 2
  let omQ : ℚ := (c.omegaOp : ℚ) / (sharpOmScale : ℚ)
  let sTop : ℚ := min c.sHi ((9 / 4 : ℚ) * x1 + (3 / 2 : ℚ) * y1 + (3 / 4 : ℚ) * z1)
  let n3Max : ℚ := 18 * x1
  let n2Max : ℚ := min 576 (max 0 (4 * x1 + 8 * y1 - 4 * z0))
  let m6Formula : ℚ := min 4464660
    (15 * sTop + 10 * y1
      + (140 / 9 : ℚ) * n3Max * c.sn3Ub + (165 / 2 : ℚ) * n3Max * c.sn2Ub
      + (1395 / 8 : ℚ) * c.sn3Ub * n2Max + (795 / 16 : ℚ) * n2Max * c.sn2Ub)
  let okWits :=
    decide (0 ≤ c.smLoUb) && decide (mLo ≤ c.smLoUb * c.smLoUb) &&
    decide (0 ≤ c.smHiUb) && decide (mHi ≤ c.smHiUb * c.smHiUb) &&
    decide (0 ≤ c.qm) && decide (0 < c.qK3) &&
    decide (0 ≤ c.sn3Ub) && decide (n3Max ≤ c.sn3Ub * c.sn3Ub) &&
    decide (0 ≤ c.sn2Ub) && decide (n2Max ≤ c.sn2Ub * c.sn2Ub) &&
    (decide (m6Formula ≤ c.m6Ub) ||
      checkSymM6Ok sTop y1 z1 c.smHiUb (c.sn2Ub / 24) c.m6Ub c.symM6) &&
    decide (0 < c.rho12) && decide (0 < c.rho13) && decide (0 < c.rho23) &&
    decide (0 ≤ c.omegaOp) && decide (mHi ≤ omQ * omQ)
  -- 3. Build 1D secants and check both branch Farkas duals:
  let m2Sec := secant1D x0 x1 (mLo * mLo) (mHi * mHi)
  let m15Sec := secant1D x0 x1 (mLo * c.smLoUb) (mHi * c.smHiUb)
  let m25Sec := secant1D x0 x1 (mLo * mLo * c.smLoUb) (mHi * mHi * c.smHiUb)
  let a2SqSec := secant1D y0 y1 (y0 * y0) (y1 * y1)
  let a3SqSec := secant1D z0 z1 (z0 * z0) (z1 * z1)
  let tr0Lo : ℚ × ℚ := (-(mMid * mMid), (2 * mMid) / 32)
  let tr1Lo : ℚ × ℚ := (-(1 / 2 : ℚ) * c.qm ^ 3, ((3 / 2 : ℚ) * c.qm) / 32)
  let kap3Tan : ℚ × ℚ := (c.qK3 / 2, 1 / (2 * c.qK3))
  let j14_0 : ℚ × ℚ := (12 * m2Sec.1 + 48 * m25Sec.1, 12 * m2Sec.2 + 48 * m25Sec.2)
  let j14_1 : ℚ × ℚ := (60 * m2Sec.1, 60 * m2Sec.2)
  let j24Aff : ℚ × ℚ := ((639 / 1296 : ℚ) * a2SqSec.1, (639 / 1296 : ℚ) * a2SqSec.2)
  let j34Aff : ℚ × ℚ := ((35169 / 256 : ℚ) * a3SqSec.1, (35169 / 256 : ℚ) * a3SqSec.2)
  let pC0 := (c.c0 : ℚ) / S; let pMr6 := (c.mr6 : ℚ) / S; let pC4 := (c.c4 : ℚ) / S
  let pK3 := ((c.k3P + c.k3M : Int) : ℚ) / S
  let q0 := (c.qj4.getD 0 0 : ℚ) / S; let q1 := (c.qj4.getD 1 0 : ℚ) / S
  let q2 := (c.qj4.getD 2 0 : ℚ) / S; let q3 := (c.qj4.getD 3 0 : ℚ) / S
  let q4 := (c.qj4.getD 4 0 : ℚ) / S; let q5 := (c.qj4.getD 5 0 : ℚ) / S
  let pLjP := (c.lj13P : ℚ) / S; let pLjM := (c.lj13M : ℚ) / S
  let pRu2 := (c.ru2 : ℚ) / S; let pRu3 := (c.ru3 : ℚ) / S
  let mj0 := (c.mj.getD 0 0 : ℚ) / S; let mj2 := (c.mj.getD 2 0 : ℚ) / S
  let mj5 := (c.mj.getD 5 0 : ℚ) / S
  let mw0 := (c.mw.getD 0 0 : ℚ) / S; let mw2 := (c.mw.getD 2 0 : ℚ) / S
  let mw5 := (c.mw.getD 5 0 : ℚ) / S
  let checkBranch (trLo trHi j14 : ℚ × ℚ) (eta : List Int) : Bool :=
    let j14Eff := q0 + (q3 * c.rho12 + q4 * c.rho13) / 2
    let j24Eff := q1 + (q3 / c.rho12 + q5 * c.rho23) / 2
    let j34Eff := q2 + (q4 / c.rho13 + q5 / c.rho23) / 2
    let cst : ℚ := pC0 + pMr6 * c.m6Ub + pK3 * kap3Tan.1
      + j14Eff * j14.1 + j24Eff * j24Aff.1 + j34Eff * j34Aff.1
      + 8 * pLjP * trHi.1 - 8 * pLjM * trLo.1
    let c1 : ℚ := -(9 / 4 : ℚ) * pC4 + j14Eff * j14.2 + 8 * pLjP * trHi.2 - 8 * pLjM * trLo.2
      + (1 / 2 : ℚ) * pRu2 + (1 / 4 : ℚ) * pRu3 + (1 / 16 : ℚ) * mj0 + (1 / 8 : ℚ) * mw0
    let c2 : ℚ := -(3 / 2 : ℚ) * pC4 + pK3 * kap3Tan.2 + j24Eff * j24Aff.2
      + (1 / 6 : ℚ) * pRu2 + (1 / 36 : ℚ) * mj2 + (1 / 9 : ℚ) * mw2
    let c3 : ℚ := -(3 / 4 : ℚ) * pC4 + j34Eff * j34Aff.2 + (1 / 16 : ℚ) * mj5 + (3 / 8 : ℚ) * mw5
    let (okD, ubD) := checkFarkasDualGe bVec eta c1 c2 c3
    okD && decide (cst + ubD < sharpBoundRat)
  okBox && okWits && checkBranch tr0Lo m2Sec j14_0 c.eta0 && checkBranch tr1Lo m15Sec j14_1 c.eta1

/-! ### Shape, cone, boundary, and master cell / tree checkers -/

def checkSharpShapeAndConesOK (c : SharpSOSCell) (gk hk : Vector (List Int) 3)
    (g8 h9 : Vector (List Int) 6) : Bool :=
  let K := c.knots.length - 1
  let mw0 := c.mw.getD 0 0; let mw1 := c.mw.getD 1 0; let mw2 := c.mw.getD 2 0
  let mw3 := c.mw.getD 3 0; let mw4 := c.mw.getD 4 0; let mw5 := c.mw.getD 5 0
  let det3Mw := mw0 * (mw2 * mw5 - mw4 * mw4)
    - mw1 * (mw1 * mw5 - mw4 * mw3) + mw3 * (mw1 * mw4 - mw2 * mw3)
  decide (0 < c.knotDen) && decide (c.knotDen % 20 == 0) &&
  decide (2 ≤ K) && decide (0 < c.k0Idx) && decide (c.k0Idx < K) &&
  decide (c.knots.getD c.k0Idx 1 == 0) &&
  (List.range K).all (fun m ↦ decide (c.knots.getD m 0 < c.knots.getD (m + 1) 0)) &&
  decide (c.mj.length == 6) && decide (c.mw.length == 6) &&
  decide (c.qj4.length == 6) && decide (c.syz4.length == 3) &&
  decide (c.segs.length == K) &&
  decide (c.phi0.length == K + 1) && decide (c.phi0B2.length == K) &&
  decide (c.phi0B3.length == K) && decide (c.phi0B4.length == K) &&
  decide (c.phik.length == 3) && c.phik.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (c.phikB2.length == 3) && c.phikB2.all (fun a ↦ decide (a.length == K)) &&
  decide (c.phikB3.length == 3) && c.phikB3.all (fun a ↦ decide (a.length == K)) &&
  decide (c.psik.length == 3) && c.psik.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (c.psikB2.length == 3) && c.psikB2.all (fun a ↦ decide (a.length == K)) &&
  decide (c.psikB3.length == 3) && c.psikB3.all (fun a ↦ decide (a.length == K)) &&
  decide (c.phi8.length == 6) && c.phi8.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (c.phi8B2.length == 6) && c.phi8B2.all (fun a ↦ decide (a.length == K)) &&
  decide (c.q0cW.length == 6) && c.q0cW.all (fun a ↦
    decide (a.length == K) && a.all (fun p ↦ decide (p.length ≤ 5))) &&
  decide (c.q0cTailL.length == 6) && c.q0cTailL.all (fun p ↦ decide (p.length ≤ 3)) &&
  decide (c.q0cTailR.length == 6) && c.q0cTailR.all (fun p ↦ decide (p.length ≤ 3)) &&
  decide (c.xiw1.length == K + 1) && decide (c.xiw2.length == K + 1) &&
  decide (c.xiw0.length == K + 1) &&
  decide (c.a1.length == K + 1) && decide (c.b1.length == K + 1) &&
  decide (c.lB1.length == K + 1) &&
  decide (c.a2a.length == K + 1) && decide (c.b2a.length == K + 1) &&
  decide (c.lB2a.length == K + 1) &&
  decide (c.a2b.length == K + 1) && decide (c.b2b.length == K + 1) &&
  decide (c.lB2b.length == K + 1) &&
  decide (c.a3.length == K + 1) && decide (c.b3.length == K + 1) &&
  decide (c.lB3.length == K + 1) &&
  decide (c.stk.length == 3) && c.stk.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (c.stij.length == 3) && c.stij.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (c.stjSq.length == 3) && c.stjSq.all (fun a ↦
    decide (a.length == 3) && a.all (fun b ↦ decide (b.length == K + 1))) &&
  decide (c.tailTk0.length == 2) && c.tailTk0.all (fun a ↦ decide (a.length == 3)) &&
  decide (c.tailTk2.length == 2) && c.tailTk2.all (fun a ↦ decide (a.length == 3)) &&
  decide (c.tailTij.length == 2) && c.tailTij.all (fun a ↦ decide (a.length == 3)) &&
  decide (c.tailTjSq.length == 2) && c.tailTjSq.all (fun s ↦
    decide (s.length == 3) && s.all (fun a ↦ decide (a.length == 3))) &&
  decide (c.t0Poly.length == K) && c.t0Poly.all (fun p ↦ decide (p.length ≤ 7)) &&
  -- Nonnegativity & Mw 3x3 Sylvester checks:
  decide (0 ≤ c.k3P) && decide (0 ≤ c.k3M) &&
  c.qj4.all (fun v ↦ decide (0 ≤ v)) &&
  decide (0 ≤ c.lj13P) && decide (0 ≤ c.lj13M) && decide (0 ≤ c.mr6) &&
  decide (0 < mw0) && decide (0 < mw0 * mw2 - mw1 * mw1) && decide (0 < det3Mw) &&
  -- Spline boundary vanishing at both endpoints 0 and K:
  (List.finRange 3).all (fun j ↦
    let ph := c.phik.getD j.1 []; let ps := c.psik.getD j.1 []
    decide (ph.getD 0 1 == 0) && decide (ph.getD K 1 == 0) &&
    decide ((gk.get j).getD K 1 == 0) &&
    decide (ps.getD 0 1 == 0) && decide (ps.getD K 1 == 0) &&
    decide ((hk.get j).getD K 1 == 0)) &&
  (List.finRange 6).all (fun q ↦
    let p8 := c.phi8.getD q.1 []
    decide (p8.getD 0 1 == 0) && decide (p8.getD K 1 == 0) &&
    decide ((g8.get q).getD K 1 == 0) && decide ((h9.get q).getD K 1 == 0)) &&
  -- Knotwise cone nonnegativity:
  (List.range (K + 1)).all (fun k ↦
    decide (0 ≤ c.xiw1.getD k (-1)) && decide (0 ≤ c.xiw2.getD k (-1)) &&
    decide (0 ≤ c.xiw0.getD k (-1)) &&
    (List.range 3).all (fun j ↦
      decide (0 ≤ (c.stk.getD j []).getD k (-1)) &&
      decide (0 ≤ (c.stij.getD j []).getD k (-1)) &&
      (List.range 3).all (fun bSq ↦
        decide (0 ≤ ((c.stjSq.getD j []).getD bSq []).getD k (-1)))) &&
    let a1k := c.a1.getD k (-1); let b1k := c.b1.getD k (-1); let l1k := c.lB1.getD k 0
    let a2ak := c.a2a.getD k (-1); let b2ak := c.b2a.getD k (-1); let l2ak := c.lB2a.getD k 0
    let a2bk := c.a2b.getD k (-1); let b2bk := c.b2b.getD k (-1); let l2bk := c.lB2b.getD k 0
    let a3k := c.a3.getD k (-1); let b3k := c.b3.getD k (-1); let l3k := c.lB3.getD k 0
    decide (0 ≤ a1k) && decide (0 ≤ b1k) && decide (12 * l1k * l1k ≤ a1k * b1k) &&
    decide (0 ≤ a2ak) && decide (0 ≤ b2ak) && decide (8 * l2ak * l2ak ≤ a2ak * b2ak) &&
    decide (0 ≤ a2bk) && decide (0 ≤ b2bk) && decide (8 * l2bk * l2bk ≤ a2bk * b2bk) &&
    decide (0 ≤ a3k) && decide (0 ≤ b3k) &&
    decide (4 * c.omegaOp * l3k * l3k ≤ sharpOmScale * a3k * b3k)) &&
  (List.range 2).all fun s ↦
    (List.range 3).all fun k ↦
      decide (0 ≤ (c.tailTk0.getD s []).getD k (-1)) &&
      decide (0 ≤ (c.tailTk2.getD s []).getD k (-1)) &&
      decide (0 ≤ (c.tailTij.getD s []).getD k (-1)) &&
      (List.range 3).all fun bSq ↦
        decide (0 ≤ ((c.tailTjSq.getD s []).getD k []).getD bSq (-1))

/-- Master pure-integer / `ℚ` check for a single `SharpSOSCell`. -/
def checkSharpSOSCell (c : SharpSOSCell) : Bool :=
  let K := c.knots.length - 1
  let g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  let gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
  let hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
  let g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
  let h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
  checkSharpShapeAndConesOK c gk hk g8 h9 &&
  (List.range K).all (fun m ↦ checkSharpSegOK c g0 gk hk g8 h9 m) &&
  checkSharpTailOK c (g0.getD 0 0) false &&
  checkSharpTailOK c (g0.getD K 0) true &&
  checkCellFarkasOK c

/-- Check that `b` covers `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`. -/
def checkSharpBoxCovers (b : SharpBox)
    (sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi : ℚ) : Bool :=
  decide (b.sLo ≤ sLo) && decide (sHi ≤ b.sHi) &&
  decide (b.a1Lo ≤ a1Lo) && decide (a1Hi ≤ b.a1Hi) &&
  decide (b.a2Lo ≤ a2Lo) && decide (a2Hi ≤ b.a2Hi) &&
  decide (b.a3Lo ≤ a3Lo) && decide (a3Hi ≤ b.a3Hi)

/-- Check Farkas infeasibility of `b` intersected with the 11-inequality contraction polytope:
`A^T (y / F) ≥ 0` on `a_i ≥ 0` and `bVec · (y / F) < 0`. -/
def checkSharpBoxEmpty (b : SharpBox) (yInfeas : List Int) : Bool :=
  let bVec : Vector ℚ 11 :=
    #v[-b.a1Lo, b.a1Hi, -b.a2Lo, b.a2Hi, -b.a3Lo, b.a3Hi, 0, 0, 144, -b.sLo, b.sHi]
  let (ok, ub) := checkFarkasDualGe bVec yInfeas 0 0 0
  ok && decide (ub < 0)

/-- Check that a binary BSP tree covers `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`
(with non-empty leaf `SharpSOSCell` certificates verified separately per leaf theorem!). -/
def checkSharpSOSTreeBox : SharpSOSTree → ℚ → ℚ → ℚ → ℚ → ℚ → ℚ → ℚ → ℚ → Bool
  | .leaf b, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkSharpBoxCovers b sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi
  | .empty b yInfeas, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkSharpBoxCovers b sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi &&
    checkSharpBoxEmpty b yInfeas
  | .split .s mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkSharpSOSTreeBox l sLo mid a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi &&
    checkSharpSOSTreeBox r mid sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi
  | .split .a1 mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkSharpSOSTreeBox l sLo sHi a1Lo mid a2Lo a2Hi a3Lo a3Hi &&
    checkSharpSOSTreeBox r sLo sHi mid a1Hi a2Lo a2Hi a3Lo a3Hi
  | .split .a2 mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkSharpSOSTreeBox l sLo sHi a1Lo a1Hi a2Lo mid a3Lo a3Hi &&
    checkSharpSOSTreeBox r sLo sHi a1Lo a1Hi mid a2Hi a3Lo a3Hi
  | .split .a3 mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkSharpSOSTreeBox l sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo mid &&
    checkSharpSOSTreeBox r sLo sHi a1Lo a1Hi a2Lo a2Hi mid a3Hi

/-- Predicate asserting every non-empty `.leaf` box of `tree` satisfies `P`. -/
def SharpSOSTree.AllBoxes (P : SharpBox → Prop) : SharpSOSTree → Prop
  | .leaf b => P b
  | .empty _ _ => True
  | .split _ _ l r => l.AllBoxes P ∧ r.AllBoxes P

end Grothe.Chaos.Fourth
