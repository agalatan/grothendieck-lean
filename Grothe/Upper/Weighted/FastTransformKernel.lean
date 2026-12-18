import Grothe.Upper.Weighted.LaguerreKernel

set_option warningAsError true

/-!
# Mathlib-Free `Nat`-SWAR Matrix, Symmetric-Power, and Horner Transform Kernel

Provides fast, single-threaded, Mathlib-free evaluators for the `11.9` weighted upper-bound
certificate, proved bit-for-bit equivalent (or tighter) in `FastTransformSound.lean`:

1. `decodeHexInts`: compact space/comma-separated signed hexadecimal array decoder;
2. `buildQuarticCre33` & `buildReflCreCim82`: executable builders and norm validators for the
   33-mode quartic 4-sine cell map (`sines.txt`) and 82-mode phase-updated reflected cell map
   (`phase.txt` on `WideTigerData`);
3. `packTree` / `unpackTree` / `swarRawDotBlock` / `swarRoundDotBlock`: limb-aligned (`128`-bit
   and `192`-bit) dense `Nat`-SWAR inner products executing GMP `mpn_mul_1` across `2 ^ d` rows per
   interpreter step with `O(2 ^ d · d)` divide-and-conquer binary-tree unpacking;
4. `quarticTailCredit` & `reflTailOrigProj`: unrounded SWAR matrix-projection evaluators for
   `verify_quartic_tail` (`d_q = 751`, `α = 84/100`) and `verify_reflected_tail` (`d_r = 8800`,
   `α₁ = 99/100`, `α₂ = 1/2`);
5. `fastQuarticSymPower` / `fastQuarticGradeRange` / `fastQuarticMoments` and
   `fastReflModePairShard`: streaming bounded-memory evaluators for the `N_MAIN = 1920` quartic
   head and `NREF = 10000` reflected head.
-/

namespace Grothe.Upper.Weighted.FastTransformKernel

open Grothe.Upper.Kernel.Cell
open Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Weighted.LaguerreKernel

/-! ### 1. Compact signed hexadecimal integer array decoder -/

@[inline] def hexDigitVal (b : UInt8) : Option Nat :=
  let n := b.toNat
  if 48 ≤ n ∧ n ≤ 57 then some (n - 48)
  else if 97 ≤ n ∧ n ≤ 102 then some (n - 87)
  else if 65 ≤ n ∧ n ≤ 70 then some (n - 55)
  else none

private def decodeHexLoop (ba : ByteArray) :
    Nat → Nat → Bool → Bool → Nat → Array Int → Array Int
  | 0, _, inTok, isNeg, acc, out =>
    if inTok then
      let v : Int := if isNeg then -(Int.ofNat acc) else Int.ofNat acc
      out.push v
    else out
  | rem + 1, idx, inTok, isNeg, acc, out =>
    let b := ba.get! idx
    if b == 45 then -- '-'
      decodeHexLoop ba rem (idx + 1) true true 0 out
    else
      match hexDigitVal b with
      | some d =>
        decodeHexLoop ba rem (idx + 1) true isNeg (acc * 16 + d) out
      | none =>
        let out' :=
          if inTok then
            let v : Int := if isNeg then -(Int.ofNat acc) else Int.ofNat acc
            out.push v
          else out
        decodeHexLoop ba rem (idx + 1) false false 0 out'

/-- Decode space-, newline-, or comma-separated signed hexadecimal integers. -/
def decodeHexInts (s : String) : Array Int :=
  let ba := s.toUTF8
  decodeHexLoop ba ba.size 0 false false 0 #[]

@[inline] private def decZigzagB64 (u : Nat) : Int :=
  if u % 2 == 0 then Int.ofNat (u / 2) else -(Int.ofNat (u / 2 + 1))

private def decodeVarintB64Loop (ba : ByteArray) (sz : Nat) :
    Nat → Nat → Array Int → Array Int
  | 0, _, acc => acc
  | rem + 1, cur, acc =>
    let idx := sz - (rem + 1)
    let v := decByte64 (ba.get! idx)
    if 32 ≤ v then
      decodeVarintB64Loop ba sz rem ((cur <<< 5) + (v - 32)) acc
    else
      decodeVarintB64Loop ba sz rem 0 (acc.push (decZigzagB64 ((cur <<< 5) + v)))

/-- Decode big-endian 5-bit zigzag base-64 varints across string chunks (`ENC_CHAR64` alphabet). -/
def decodeVarintB64 (ss : List String) : Array Int :=
  ss.foldl (fun acc s ↦
    let ba := s.toUTF8
    decodeVarintB64Loop ba ba.size ba.size 0 acc) #[]

/-! ### 2. Quartic 33-mode and Reflected 82-mode cell builders -/

def polyConvRK (m n : Nat) (A B : Nat → Int) (k : Nat) : Int :=
  sumInt m fun a ↦ if decide (a ≤ k ∧ k - a < n) then A a * B (k - a) else 0

def quarticBase9K (s1 s2 s3 s4 : Int) : Nat → Int
  | 0 => -s4
  | 1 => -s3
  | 2 => -s2
  | 3 => -s1
  | 4 => 0
  | 5 => s1
  | 6 => s2
  | 7 => s3
  | 8 => s4
  | _ => 0

def quarticMode33K (s1 s2 s3 s4 : Int) (k : Nat) : Int :=
  let u1 := quarticBase9K s1 s2 s3 s4
  let u2 := polyConvRK 9 9 u1 u1
  let u3 := polyConvRK 17 9 u2 u1
  let u4 := polyConvRK 25 9 u3 u1
  (if k == 16 then (2 : Int) ^ 88 else 0) +
    (if decide (12 ≤ k ∧ k < 21) then 10 * ((2 : Int) ^ 66) * u1 (k - 12) else 0) +
    (if decide (8 ≤ k ∧ k < 25) then 50 * ((2 : Int) ^ 44) * u2 (k - 8) else 0) +
    (if decide (4 ≤ k ∧ k < 29) then 150 * ((2 : Int) ^ 22) * u3 (k - 4) else 0) +
    (if decide (k < 33) then 250 * u4 k else 0)

/-- Memoized 33-mode quartic cell polynomial builder (`675` ops/cell vs `126,225` unmemoized),
entrywise equal to `quarticMode33K s1 s2 s3 s4 k` for `k < 33`. -/
def buildQuarticModes33Arr (s1 s2 s3 s4 : Int) : Array Int :=
  let u1 := quarticBase9K s1 s2 s3 s4
  let u2Arr : Array Int := Array.ofFn fun (j : Fin 17) ↦ polyConvRK 9 9 u1 u1 j.val
  let u3Arr : Array Int := Array.ofFn fun (j : Fin 25) ↦
    polyConvRK 17 9 (fun a ↦ u2Arr.getD a 0) u1 j.val
  let u4Arr : Array Int := Array.ofFn fun (j : Fin 33) ↦
    polyConvRK 25 9 (fun a ↦ u3Arr.getD a 0) u1 j.val
  Array.ofFn fun (kIdx : Fin 33) ↦
    let k := kIdx.val
    (if k == 16 then (2 : Int) ^ 88 else 0) +
      (if decide (12 ≤ k ∧ k < 21) then 10 * ((2 : Int) ^ 66) * u1 (k - 12) else 0) +
      (if decide (8 ≤ k ∧ k < 25) then 50 * ((2 : Int) ^ 44) * u2Arr.getD (k - 8) 0 else 0) +
      (if decide (4 ≤ k ∧ k < 29) then 150 * ((2 : Int) ^ 22) * u3Arr.getD (k - 4) 0 else 0) +
      250 * u4Arr.getD k 0

/-- Validate `10 * (|s1| + |s2| + |s3| + |s4|) ≤ 2 ^ 22` on every cell and build `cre33`
(`33 * nCells` entries, `getWideCoeff nCells cre33 k cell = quarticMode33K s1 s2 s3 s4 k`). -/
def buildQuarticCre33 (nCells : Nat) (sines : Array Int) : Bool × Array Int :=
  let cap : Nat := 2 ^ 22
  let okSize := decide (sines.size = 4 * nCells)
  let perCell : Array (Bool × Array Int) := Array.ofFn fun (cIdx : Fin nCells) ↦
    let c := cIdx.val
    let s1 := sines.getD (4 * c) 0
    let s2 := sines.getD (4 * c + 1) 0
    let s3 := sines.getD (4 * c + 2) 0
    let s4 := sines.getD (4 * c + 3) 0
    let ok := decide (10 * (s1.natAbs + s2.natAbs + s3.natAbs + s4.natAbs) ≤ cap)
    let modes := buildQuarticModes33Arr s1 s2 s3 s4
    (ok, modes)
  let okCells := (List.range nCells).all fun c ↦ (perCell.getD c (false, #[])).1
  let cre33 := Array.ofFn fun (idx : Fin (33 * nCells)) ↦
    let k := idx.val / nCells
    let c := idx.val % nCells
    ((perCell.getD c (false, #[])).2).getD k 0
  (okSize && okCells, cre33)

def polyConvCK (m n : Nat) (A B : Nat → Int × Int) (k : Nat) : Int × Int :=
  (sumInt m fun a ↦
      if decide (a ≤ k ∧ k - a < n) then (A a).1 * (B (k - a)).1 - (A a).2 * (B (k - a)).2 else 0,
   sumInt m fun a ↦
      if decide (a ≤ k ∧ k - a < n) then (A a).1 * (B (k - a)).2 + (A a).2 * (B (k - a)).1 else 0)

def reflPhaseU0K (c0 c1 c2 c3 c4 c5 c6 : Int) : Nat → Int × Int
  | 0 => (c6, c5)
  | 1 => (c4, c3)
  | 2 => (c2, c1)
  | 3 => (0, c0)
  | 4 => (-c2, c1)
  | 5 => (-c4, c3)
  | 6 => (-c6, c5)
  | _ => (0, 0)

def reflPhaseUK (bPh c0 c1 c2 c3 c4 c5 c6 : Int) (k : Nat) : Int × Int :=
  let p := reflPhaseU0K c0 c1 c2 c3 c4 c5 c6 k
  (p.1 + if k == 3 then bPh else 0, p.2)

def reflPhaseVK (bPh c0 c1 c2 c3 c4 c5 c6 : Int) (k : Nat) : Int × Int :=
  let u0 := reflPhaseU0K c0 c1 c2 c3 c4 c5 c6
  let p := polyConvCK 7 7 u0 u0 k
  (p.1 + if k == 6 then 2 * bPh * bPh else 0, p.2)

def reflPhaseMode82K (bPh c0 c1 c2 c3 c4 c5 c6 : Int) (z64 : Nat → Int × Int) (k : Nat) :
    Int × Int :=
  let uv19 := polyConvCK 7 13
    (reflPhaseUK bPh c0 c1 c2 c3 c4 c5 c6)
    (reflPhaseVK bPh c0 c1 c2 c3 c4 c5 c6)
  polyConvCK 19 64 uv19 z64 k

/-- Memoized 19-tap complex phase multiplier `U * V` (`224` ops/cell vs `931` unmemoized). -/
def buildReflUV19Arr (bPh c0 c1 c2 c3 c4 c5 c6 : Int) : Array (Int × Int) :=
  let u7Arr : Array (Int × Int) := Array.ofFn fun (j : Fin 7) ↦
    reflPhaseUK bPh c0 c1 c2 c3 c4 c5 c6 j.val
  let v13Arr : Array (Int × Int) := Array.ofFn fun (j : Fin 13) ↦
    reflPhaseVK bPh c0 c1 c2 c3 c4 c5 c6 j.val
  Array.ofFn fun (jIdx : Fin 19) ↦
    polyConvCK 7 13 (fun a ↦ u7Arr.getD a (0, 0)) (fun b ↦ v13Arr.getD b (0, 0)) jIdx.val

/-- Validate `|c0| + 2 * (|c1| + … + |c6|) ≤ 2 ^ 15` on every cell and build `(cre82, cim82)`
from `cParams` (`7 * nCells` entries) and `(cre64, cim64)`. -/
def buildReflCreCim82 (nCells : Nat) (cParams cre64 cim64 : Array Int) :
    Bool × Array Int × Array Int :=
  let bPh : Int := (2 : Int) ^ 15
  let cap : Nat := 2 ^ 15
  let okSize := decide (cParams.size = 7 * nCells)
  let perCell : Array (Bool × Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) ↦
    let c := cIdx.val
    let c0 := cParams.getD (7 * c) 0
    let c1 := cParams.getD (7 * c + 1) 0
    let c2 := cParams.getD (7 * c + 2) 0
    let c3 := cParams.getD (7 * c + 3) 0
    let c4 := cParams.getD (7 * c + 4) 0
    let c5 := cParams.getD (7 * c + 5) 0
    let c6 := cParams.getD (7 * c + 6) 0
    let normSum :=
      c0.natAbs +
        2 * (c1.natAbs + c2.natAbs + c3.natAbs + c4.natAbs + c5.natAbs + c6.natAbs)
    let ok := decide (normSum ≤ cap)
    let uv19Arr := buildReflUV19Arr bPh c0 c1 c2 c3 c4 c5 c6
    let z64Arr : Array (Int × Int) := Array.ofFn fun (jIdx : Fin 64) ↦
      (getWideCoeff nCells cre64 jIdx.val c, getWideCoeff nCells cim64 jIdx.val c)
    let modes := Array.ofFn fun (kIdx : Fin 82) ↦
      polyConvCK 19 64 (fun a ↦ uv19Arr.getD a (0, 0)) (fun b ↦ z64Arr.getD b (0, 0)) kIdx.val
    (ok, modes)
  let okCells := (List.range nCells).all fun c ↦ (perCell.getD c (false, #[])).1
  let cre82 := Array.ofFn fun (idx : Fin (82 * nCells)) ↦
    let k := idx.val / nCells
    let c := idx.val % nCells
    (((perCell.getD c (false, #[])).2).getD k (0, 0)).1
  let cim82 := Array.ofFn fun (idx : Fin (82 * nCells)) ↦
    let k := idx.val / nCells
    let c := idx.val % nCells
    (((perCell.getD c (false, #[])).2).getD k (0, 0)).2
  (okSize && okCells, cre82, cim82)

/-- Validate `cParams.size = 7 * nCells` and `|c0| + 2 * (|c1| + … + |c6|) ≤ 2 ^ 15` on all cells,
matching `(buildReflCreCim82 nCells cParams cre64 cim64).1`. -/
def checkReflCells82OK (nCells : Nat) (cParams : Array Int) : Bool :=
  let cap : Nat := 2 ^ 15
  decide (cParams.size = 7 * nCells) &&
    (List.range nCells).all fun c ↦
      let c0 := cParams.getD (7 * c) 0
      let c1 := cParams.getD (7 * c + 1) 0
      let c2 := cParams.getD (7 * c + 2) 0
      let c3 := cParams.getD (7 * c + 3) 0
      let c4 := cParams.getD (7 * c + 4) 0
      let c5 := cParams.getD (7 * c + 5) 0
      let c6 := cParams.getD (7 * c + 6) 0
      let normSum :=
        c0.natAbs +
          2 * (c1.natAbs + c2.natAbs + c3.natAbs + c4.natAbs + c5.natAbs + c6.natAbs)
      decide (normSum ≤ cap)

/-- Directly build `(shiftCellCols shCell h w cre82 idxM, shiftCellCols shCell h w cim82 idxM)`
for a single reflected mode `idxM < 82` without materializing the unused 81 modes. -/
def buildReflModeCols82 (shCell h w : Nat) (cParams cre64 cim64 : Array Int) (idxM : Nat) :
    Array (Array Int) × Array (Array Int) :=
  let bPh : Int := (2 : Int) ^ 15
  let sh : Int := (2 : Int) ^ shCell
  let nCells := h * w
  let cellReIm : Array (Int × Int) := Array.ofFn fun (cIdx : Fin nCells) ↦
    let c := cIdx.val
    let c0 := cParams.getD (7 * c) 0
    let c1 := cParams.getD (7 * c + 1) 0
    let c2 := cParams.getD (7 * c + 2) 0
    let c3 := cParams.getD (7 * c + 3) 0
    let c4 := cParams.getD (7 * c + 4) 0
    let c5 := cParams.getD (7 * c + 5) 0
    let c6 := cParams.getD (7 * c + 6) 0
    let uv19Arr := buildReflUV19Arr bPh c0 c1 c2 c3 c4 c5 c6
    let z64Arr : Array (Int × Int) := Array.ofFn fun (jIdx : Fin 64) ↦
      (getWideCoeff nCells cre64 jIdx.val c, getWideCoeff nCells cim64 jIdx.val c)
    let pair :=
      polyConvCK 19 64 (fun a ↦ uv19Arr.getD a (0, 0)) (fun b ↦ z64Arr.getD b (0, 0)) idxM
    (pair.1 / sh, pair.2 / sh)
  (Array.ofFn fun (lIdx : Fin 160) ↦
    let l := lIdx.val
    Array.ofFn fun (pIdx : Fin 160) ↦
      let p := pIdx.val
      if decide (p < h ∧ l < w) then (cellReIm.getD (w * p + l) (0, 0)).1 else 0,
   Array.ofFn fun (lIdx : Fin 160) ↦
    let l := lIdx.val
    Array.ofFn fun (pIdx : Fin 160) ↦
      let p := pIdx.val
      if decide (p < h ∧ l < w) then (cellReIm.getD (w * p + l) (0, 0)).2 else 0)

/-- Scale a `2^32`-precision SOS cell table to `2^78` (`× 2^46`) for `scaledWideCellFn 54`. -/
def scaleArray46 (arr : Array Int) : Array Int :=
  arr.map (fun x ↦ x * (2 : Int) ^ 46)

/-- Directly build `(shiftCellCols 20 h w (scaleArray46 cre32) idxM,
shiftCellCols 20 h w (scaleArray46 cim32) idxM)` (`× 2^26`) for an 82-mode SOS-32 cell table. -/
def buildReflSosModeCols82 (h w : Nat) (cre32 cim32 : Array Int) (idxM : Nat) :
    Array (Array Int) × Array (Array Int) :=
  let nCells := h * w
  let sh : Int := (2 : Int) ^ 26
  (Array.ofFn fun (lIdx : Fin 160) ↦
    let l := lIdx.val
    Array.ofFn fun (pIdx : Fin 160) ↦
      let p := pIdx.val
      if decide (p < h ∧ l < w) then getWideCoeff nCells cre32 idxM (w * p + l) * sh else 0,
   Array.ofFn fun (lIdx : Fin 160) ↦
    let l := lIdx.val
    Array.ofFn fun (pIdx : Fin 160) ↦
      let p := pIdx.val
      if decide (p < h ∧ l < w) then getWideCoeff nCells cim32 idxM (w * p + l) * sh else 0)

/-- Extract transposed `160 × 160` column-first integer matrix `cols[l][p] = C[p, l] / 2^shCell`
(`shCell = 30` for quartic `2^88 → 2^58`, `shCell = 20` for reflected `2^78 → 2^58`). -/
def shiftCellCols (shCell n1B n2B : Nat) (arr : Array Int) (idxM : Nat) : Array (Array Int) :=
  let sh : Int := (2 : Int) ^ shCell
  let nCells := n1B * n2B
  Array.ofFn fun (lIdx : Fin 160) ↦
    let l := lIdx.val
    Array.ofFn fun (pIdx : Fin 160) ↦
      let p := pIdx.val
      if decide (p < n1B ∧ l < n2B) then
        getWideCoeff nCells arr idxM (n2B * p + l) / sh
      else 0

/-- Extract unshifted transposed `160 × 160` column-first integer matrix `cols[l][p] = C[p, l]`
for exact unrounded tail projections. -/
def rawCellCols (n1B n2B : Nat) (arr : Array Int) (idxM : Nat) : Array (Array Int) :=
  let nCells := n1B * n2B
  Array.ofFn fun (lIdx : Fin 160) ↦
    let l := lIdx.val
    Array.ofFn fun (pIdx : Fin 160) ↦
      let p := pIdx.val
      if decide (p < n1B ∧ l < n2B) then
        getWideCoeff nCells arr idxM (n2B * p + l)
      else 0

/-! ### 3. Fixed-point rounding & `Nat`-SWAR binary-tree matrix contractions -/

@[inline] def clampIntK (B q : Int) : Int :=
  if B < q then B else if q < -B then -B else q

@[inline] def roundFixedK (B x : Int) : Int :=
  clampIntK B ((x + B / 2) / B)

@[inline] def mulFixedK (B a b : Int) : Int :=
  roundFixedK B (a * b)

/-- Binary-tree pack of `2 ^ d` nonnegative integers `< 2 ^ wBits` into one `Nat`:
`packTree wBits d base f = ∑_{c < 2^d} f (base + c) * 2 ^ (wBits * c)`. -/
def packTree (wBits : Nat) : Nat → Nat → (Nat → Nat) → Nat
  | 0, base, f => f base
  | d + 1, base, f =>
    let half := 1 <<< d
    let lo := packTree wBits d base f
    let hi := packTree wBits d (base + half) f
    lo + (hi <<< (wBits * half))

/-- Precompute bitmasks `(1 <<< (wBits * 2^k)) - 1` for `k = 0 .. d`. -/
def buildTreeMasks (wBits d : Nat) : Array Nat :=
  Array.ofFn fun (k : Fin (d + 1)) ↦ (1 <<< (wBits * (1 <<< k.val))) - 1

/-- Divide-and-conquer binary-tree unpack of `2 ^ d` `wBits`-bit lanes in `O(2 ^ d · d)` time. -/
def unpackTreeAux (wBits : Nat) (masks : Array Nat) : Nat → Nat → Array Nat → Array Nat
  | 0, w, acc => acc.push (w &&& masks.getD 0 0)
  | d + 1, w, acc =>
    let halfShift := wBits * (1 <<< d)
    let m := masks.getD d 0
    let acc1 := unpackTreeAux wBits masks d (w &&& m) acc
    unpackTreeAux wBits masks d (w >>> halfShift) acc1

@[inline] def unpackTree (wBits d : Nat) (masks : Array Nat) (w : Nat) : Array Nat :=
  unpackTreeAux wBits masks d w (Array.mkEmpty (1 <<< d))

/-- Pruned divide-and-conquer binary-tree unpack extracting only the first `lim` (`≤ 2 ^ d`)
`wBits`-bit lanes without shifting/allocating inactive upper subtrees. -/
def unpackTreeLimAux (wBits : Nat) (masks : Array Nat) :
    Nat → Nat → Nat → Array Nat → Array Nat
  | _, 0, _, acc => acc
  | 0, _, w, acc => acc.push (w &&& masks.getD 0 0)
  | d + 1, lim, w, acc =>
    let half := 1 <<< d
    let m := masks.getD d 0
    if lim ≤ half then
      unpackTreeLimAux wBits masks d lim (w &&& m) acc
    else
      let halfShift := wBits * half
      let acc1 := unpackTreeLimAux wBits masks d half (w &&& m) acc
      unpackTreeLimAux wBits masks d (lim - half) (w >>> halfShift) acc1

@[inline] def unpackTreeLim (wBits d lim : Nat) (masks : Array Nat) (w : Nat) : Array Nat :=
  unpackTreeLimAux wBits masks d (min lim (1 <<< d)) w (Array.mkEmpty (min lim (1 <<< d)))

/-- Structural `Nat` sum `∑_{l < n} f l` for transparent SWAR accumulation. -/
def sumNat : Nat → (Nat → Nat) → Nat
  | 0, _ => 0
  | n + 1, f => sumNat n f + f n

/-- Pack `2 ^ d` rows starting at `i0` across `nCols` columns with bias `+ biasA` (`0 ≤ A + biasA`),
returning `(packedCols, rowPrefixSums)` where `rowPrefixSums[c][k] = ∑_{l < k} A[i0 + c][l]`. -/
def packRowBlockWithPrefix (wBits d nCols : Nat) (biasA : Int) (aRows : Array (Array Int))
    (i0 : Nat) : Array Nat × Array (Array Int) :=
  let m := 1 <<< d
  let pCols := Array.ofFn fun (lIdx : Fin nCols) ↦
    let l := lIdx.val
    packTree wBits d 0 fun c ↦
      let v := (aRows.getD (i0 + c) #[]).getD l 0
      (v + biasA).toNat
  let prefs := Array.ofFn fun (cIdx : Fin m) ↦
    let row := aRows.getD (i0 + cIdx.val) #[]
    let rec buildPref (k : Nat) (cur : Int) (acc : Array Int) : Array Int :=
      match k with
      | 0 => acc
      | k' + 1 =>
        let l := nCols - (k' + 1)
        let nxt := cur + row.getD l 0
        buildPref k' nxt (acc.push nxt)
    buildPref nCols 0 (#[(0 : Int)])
  (pCols, prefs)

/-- Simpler full-row sum packer when `colOff = 0` and all `nCols` columns are summed. -/
def packRowBlock (wBits d nCols : Nat) (biasA : Int) (aRows : Array (Array Int)) (i0 : Nat) :
    Array Nat × Array Int :=
  let m := 1 <<< d
  let pCols := Array.ofFn fun (lIdx : Fin nCols) ↦
    let l := lIdx.val
    packTree wBits d 0 fun c ↦
      let v := (aRows.getD (i0 + c) #[]).getD l 0
      (v + biasA).toNat
  let sumA := Array.ofFn fun (cIdx : Fin m) ↦
    let row := aRows.getD (i0 + cIdx.val) #[]
    sumInt nCols fun l ↦ row.getD l 0
  (pCols, sumA)

/-- Unrounded exact `2 ^ d`-row dot product `[∑_{l < nCols} A[i0 + c, l] * bRow[l]]` via
`Nat`-SWAR (`0 ≤ A + biasA`, `0 ≤ bRow + biasB`, `(A + biasA)(bRow + biasB)` summed `< 2^wBits`). -/
def swarRawDotBlock (wBits d nCols : Nat) (biasA biasB : Int) (masks : Array Nat)
    (pCols : Array Nat) (sumA : Array Int) (bRow : Array Int) : Array Int :=
  let acc : Nat := sumNat nCols fun l ↦
    let bShift := (bRow.getD l 0 + biasB).toNat
    if bShift == 0 then 0 else pCols.getD l 0 * bShift
  let unp := unpackTree wBits d masks acc
  let sumB : Int := sumInt nCols fun l ↦ bRow.getD l 0
  let constBias : Int := biasA * sumB + Int.ofNat nCols * biasA * biasB
  Array.ofFn fun (cIdx : Fin (1 <<< d)) ↦
    let c := cIdx.val
    Int.ofNat (unp.getD c 0) - biasB * sumA.getD c 0 - constBias

/-- Rounded `2 ^ d`-row dot product `[roundFixedK B (∑_{l < nCols} A[i0 + c, l] * bRow[l])]`. -/
def swarRoundDotBlock (wBits d nCols : Nat) (B : Int) (masks : Array Nat)
    (pCols : Array Nat) (sumA : Array Int) (bRow : Array Int) : Array Int :=
  let raw := swarRawDotBlock wBits d nCols B B masks pCols sumA bRow
  Array.ofFn fun (cIdx : Fin (1 <<< d)) ↦ roundFixedK B (raw.getD cIdx.val 0)

/-- Banded rounded `2 ^ d`-row dot product over `l ∈ [colOff, colOff + bandLen)`. -/
def swarRoundBandBlock (wBits d bandLen : Nat) (B : Int) (masks : Array Nat)
    (pCols : Array Nat) (prefs : Array (Array Int)) (bRow : Array Int) (colOff : Nat) :
    Array Int :=
  let acc : Nat := sumNat bandLen fun l ↦
    let bShift := (bRow.getD l 0 + B).toNat
    if bShift == 0 then 0 else pCols.getD (colOff + l) 0 * bShift
  let unp := unpackTree wBits d masks acc
  let sumB : Int := sumInt bandLen fun l ↦ bRow.getD l 0
  let constBias : Int := B * sumB + Int.ofNat bandLen * B * B
  Array.ofFn fun (cIdx : Fin (1 <<< d)) ↦
    let c := cIdx.val
    let pr := prefs.getD c #[]
    let sA := pr.getD (colOff + bandLen) 0 - pr.getD colOff 0
    roundFixedK B (Int.ofNat (unp.getD c 0) - B * sA - constBias)

/-- Compute the `N × nOutCols` rounded product
`temp[i][j] = roundFixed B (∑_{l < nIn} A[i, l] * B[j, l])`
using `128`-bit `Nat`-SWAR in row blocks of `2 ^ d`. -/
def swarMatMulRound (wBits d N nIn nOutCols : Nat) (B : Int)
    (aRows bRows : Array (Array Int)) : Array (Array Int) :=
  let m := 1 <<< d
  let nBlocks := (N + m - 1) / m
  let masks := buildTreeMasks wBits d
  let blockOut : Array (Array (Array Int)) := Array.ofFn fun (blkIdx : Fin nBlocks) ↦
    let i0 := blkIdx.val * m
    let (pCols, sumA) := packRowBlock wBits d nIn B aRows i0
    Array.ofFn fun (jIdx : Fin nOutCols) ↦
      swarRoundDotBlock wBits d nIn B masks pCols sumA (bRows.getD jIdx.val #[])
  Array.ofFn fun (iIdx : Fin N) ↦
    let blk := iIdx.val / m
    let c := iIdx.val % m
    let bCols := blockOut.getD blk #[]
    Array.ofFn fun (jIdx : Fin nOutCols) ↦
      (bCols.getD jIdx.val #[]).getD c 0

/-- Compute upper-triangular `dyadicMode` (`i < N`, `j < N - i`) via `128`-bit `Nat`-SWAR. -/
def fastDyadicModeUpper (d N nRCols : Nat) (lRows cCols rRows : Array (Array Int)) :
    Array (Array Int) :=
  let temp := swarMatMulRound 128 d N 160 160 b58Int lRows cCols
  let m := 1 <<< d
  let nBlocks := (N + m - 1) / m
  let masks := buildTreeMasks 128 d
  let blockOut : Array (Array (Array Int)) := Array.ofFn fun (blkIdx : Fin nBlocks) ↦
    let i0 := blkIdx.val * m
    let maxJ := N - min N i0
    let (pCols, sumA) := packRowBlock 128 d nRCols b58Int temp i0
    Array.ofFn fun (jIdx : Fin maxJ) ↦
      swarRoundDotBlock 128 d nRCols b58Int masks pCols sumA (rRows.getD jIdx.val #[])
  Array.ofFn fun (iIdx : Fin N) ↦
    let i := iIdx.val
    let blk := i / m
    let c := i % m
    let bCols := blockOut.getD blk #[]
    Array.ofFn fun (jIdx : Fin (N - i)) ↦
      (bCols.getD jIdx.val #[]).getD c 0

/-! ### 4. Unrounded SWAR projection evaluators for quartic & reflected tails -/

/-- Exact unrounded matrix product `M[i][j] = ∑_{l < nIn} A[i, l] * B[j, l]` (`i < nA`, `j < nB`)
via `wBits`-bit `Nat`-SWAR with biases `(biasA, biasB)`. -/
def swarMatMulRaw (wBits d nA nIn nB : Nat) (biasA biasB : Int)
    (aRows bRows : Array (Array Int)) : Array (Array Int) :=
  let m := 1 <<< d
  let nBlocks := (nA + m - 1) / m
  let masks := buildTreeMasks wBits d
  let blockOut : Array (Array (Array Int)) := Array.ofFn fun (blkIdx : Fin nBlocks) ↦
    let i0 := blkIdx.val * m
    let (pCols, sumA) := packRowBlock wBits d nIn biasA aRows i0
    Array.ofFn fun (jIdx : Fin nB) ↦
      swarRawDotBlock wBits d nIn biasA biasB masks pCols sumA (bRows.getD jIdx.val #[])
  Array.ofFn fun (iIdx : Fin nA) ↦
    let blk := iIdx.val / m
    let c := iIdx.val % m
    let bCols := blockOut.getD blk #[]
    Array.ofFn fun (jIdx : Fin nB) ↦
      (bCols.getD jIdx.val #[]).getD c 0

/-- Compute the integer projection `credit` of `verify_quartic_tail` (`check.py` lines 237–251)
across the 10 non-phase angular frequencies `m ∈ {-4, …, 6} \ {1}` (`idxM = m + 15 ≠ 16`).
Here `lag7` holds `normLagMulti58` for `a = 0 .. 6` at `count = 376`, `α = 21/25 = 84/100`. -/
def quarticTailCredit (lag7 : Array (Array (Array Int))) (cre33 : Array Int) : Int :=
  let d88 : Int := (2 : Int) ^ 88
  let err : Int := 160 * (2 * b58Int + 160) * d88
  let modes : List Int := [-4, -3, -2, -1, 0, 2, 3, 4, 5, 6]
  modes.foldl (fun acc (m : Int) ↦
    let idxM := (m + 15).toNat
    let aOrd := m.natAbs
    let bOrd := (1 - m).natAbs
    let nCut := (751 - aOrd - bOrd) / 2 + 1
    let cCols := rawCellCols 160 160 cre33 idxM
    let lA := lag7.getD aOrd #[]
    let lB := lag7.getD bOrd #[]
    -- Step 1: `T1[i][l] = ∑_{p < 160} lA[i][p] * C[p, l]` (`192`-bit SWAR)
    let t1 := swarMatMulRaw 192 7 nCut 160 160 b58Int d88 lA cCols
    -- Step 2: `V[i][k] = ∑_{l < 160} T1[i][l] * lB[k][l]` (`256`-bit SWAR)
    let biasT1 : Int := 160 * b58Int * d88
    let vMat := swarMatMulRaw 256 7 nCut 160 nCut biasT1 b58Int t1 lB
    let addCredit := sumInt nCut fun i ↦
      let vRow := vMat.getD i #[]
      sumInt (nCut - i) fun k ↦
        let mag := Int.ofNat (vRow.getD k 0).natAbs - err
        if 0 < mag then mag * mag else 0
    acc + addCredit) 0

/-- Compute `(origSum, projSum)` of `_refl_proj_worker` (`check.py` lines 296–324) across a list
of angular orders `mList ⊆ {0, …, 41}` on `wideTigU1` (`112` bins) × `wideTigU2` (`144` bins).
Here `lagOrders[idx]` is order `m = mList[idx]` at `count = (8800 - m) / 2 + 1`, `α = 99/100`. -/
def reflTailOrigProjShard (mList : List Nat) (lagOrders : Array (Array (Array Int)))
    (cre82 cim82 : Array Int) : Array Int × Array Int :=
  let h := 112
  let w := 144
  let nCells := h * w
  let den : Int := (2 : Int) ^ 78
  let thresh : Int := Int.ofNat h * den
  let initOrig := Array.replicate nCells (0 : Int)
  let initProj := Array.replicate w (0 : Int)
  (List.range mList.length).foldl (fun (acc : Array Int × Array Int) idx ↦
    let m := mList.getD idx 0
    let nCut := (19600 - m) / 2 + 1
    let leftRows := lagOrders.getD idx #[]
    let kIdxs : List Nat :=
      if m == 0 then [40]
      else if m ≤ 40 then [40 - m, 40 + m]
      else [40 + m]
    kIdxs.foldl (fun (acc2 : Array Int × Array Int) k ↦
      [cre82, cim82].foldl (fun (acc3 : Array Int × Array Int) arr ↦
        let (origCur, projCur) := acc3
        let origNext := Array.ofFn fun (cIdx : Fin nCells) ↦
          let z := getWideCoeff nCells arr k cIdx.val
          origCur.getD cIdx.val 0 + z * z
        let cCols : Array (Array Int) := Array.ofFn fun (jIdx : Fin w) ↦
          let j := jIdx.val
          Array.ofFn fun (iIdx : Fin h) ↦
            getWideCoeff nCells arr k (w * iIdx.val + j)
        -- `|left| ≤ 2^58`, `|C| ≤ 2^78`, `112 * 2^59 * 2^79 < 2^145 < 2^192`
        let prodMat := swarMatMulRaw 192 8 nCut h w b58Int den leftRows cCols
        let projNext := Array.ofFn fun (jIdx : Fin w) ↦
          let j := jIdx.val
          let colAdd := sumInt nCut fun r_i ↦
            let val := Int.ofNat ((prodMat.getD r_i #[]).getD j 0).natAbs - thresh
            if 0 < val then val * val else 0
          projCur.getD j 0 + colAdd
        (origNext, projNext)) acc2) acc) (initOrig, initProj)

/-- Lower bound numerator (at scale `2 ^ 204 = 2 ^ 58 · 2 ^ 88 · 2 ^ 58`) for the `m = 1`
(`idxM = 16`) phase correlation `∑_{p, l < 160} p(p) · C_{16}(p, l) · p(l)` in
`quartic_residual` (`check.py` lines 104–118), using `pRow = lag7[0][0]`. -/
def quarticPhaseCorrLo (lag7 : Array (Array (Array Int))) (cre33 : Array Int) : Int :=
  let d88 : Int := (2 : Int) ^ 88
  let err : Int := 160 * (2 * b58Int + 160) * d88
  let pRow := (lag7.getD 0 #[]).getD 0 #[]
  let raw := sumInt 160 fun l ↦
    (sumInt 160 fun p ↦ pRow.getD p 0 * getWideCoeff 25600 cre33 16 (160 * p + l)) *
      pRow.getD l 0
  raw - err

/-- Upper bound numerator (at scale `2 ^ 272 = 2 ^ 116 · 2 ^ 156`) for `full` in
`verify_reflected_tail` (`check.py` line 357) using `(xwRow[b1] + 1)` and `(ywRow[b2] + 1)`. -/
def reflWeightedOrigHi (xwRow ywRow orig : Array Int) : Int :=
  sumInt 112 fun b1 ↦
    let xHi := max 0 (xwRow.getD b1 0 + 1)
    sumInt 144 fun b2 ↦
      let yHi := max 0 (ywRow.getD b2 0 + 1)
      xHi * yHi * max 0 (orig.getD (144 * b1 + b2) 0)

/-- Lower bound numerator (at scale `2 ^ 330 = 2 ^ 58 · 2 ^ 272`) for `low` in
`verify_reflected_tail` (`check.py` line 358) using `max 0 (ywRow[b2] - 1)`. -/
def reflWeightedProjLo (ywRow proj : Array Int) : Int :=
  sumInt 144 fun b2 ↦
    let yLo := max 0 (ywRow.getD b2 0 - 1)
    yLo * max 0 (proj.getD b2 0)

/-! ### 5. Quartic symmetric-power rotation & order-13 binomial moment head -/

/-- Build Pascal binomial table `choose[u][j]` for `0 ≤ u < maxU`, `0 ≤ j ≤ h`. -/
def buildChooseTable (maxU h : Nat) : Array (Array Int) :=
  let rec loop (rem : Nat) (prev : Array Int) (acc : Array (Array Int)) : Array (Array Int) :=
    match rem with
    | 0 => acc
    | rem' + 1 =>
      let nxt := Array.ofFn fun (jIdx : Fin (h + 1)) ↦
        let j := jIdx.val
        if j == 0 then 1
        else prev.getD (j - 1) 0 + prev.getD j 0
      loop rem' nxt (acc.push nxt)
  if maxU == 0 then #[]
  else
    let row0 := Array.ofFn fun (jIdx : Fin (h + 1)) ↦ if jIdx.val == 0 then (1 : Int) else 0
    loop (maxU - 1) row0 #[row0]

/-- Check `(a X + b) * q(X) == p(X)` on degrees `0 .. n` (`deg q < n`, `deg p ≤ n`). -/
def checkMulLinK (a b : Int) (n : Nat) (q p : Array Int) : Bool :=
  (List.range (n + 1)).all fun j ↦
    let t1 := if 0 < j then a * q.getD (j - 1) 0 else 0
    let t2 := if j < n then b * q.getD j 0 else 0
    decide (t1 + t2 == p.getD j 0)

/-- Multiply degree-`< m` polynomial `q` by `(a X + b)` producing an array of size `m + 1`. -/
def mulLinK (a b : Int) (m : Nat) (q : Array Int) : Array Int :=
  Array.ofFn fun (jIdx : Fin (m + 1)) ↦
    let j := jIdx.val
    let t1 := if 0 < j then a * q.getD (j - 1) 0 else 0
    let t2 := if j < m then b * q.getD j 0 else 0
    t1 + t2

/-- Iterated linear power `(a X + b) ^ n` via `n` applications of `mulLinK`. -/
def powLinLoopK (a b : Int) : Nat → Nat → Array Int → Array Int
  | 0, _, cur => cur
  | rem + 1, step, cur => powLinLoopK a b rem (step + 1) (mulLinK a b (step + 1) cur)

/-- Synthetic division candidate `q(X) = p(X) / (c X - s)` (verified by `checkMulLinK`). -/
def synthDivLinK (cZ sZ : Int) (pCur : Array Int) :
    Nat → Nat → Int → Array Int → Array Int
  | 0, _, _, qAcc => qAcc
  | rem + 1, j, prevQ, qAcc =>
    let num := pCur.getD j 0 - (if 0 < j then cZ * prevQ else 0)
    let qj := -(num / sZ)
    synthDivLinK cZ sZ pCur rem (j + 1) qj (qAcc.push qj)

/-- Round one `directUSymGrade58` entry `(i, j)` (`i ≤ j ≤ n`) and certify `1 / 2^58` accuracy. -/
@[inline] def directUSymEntry58 (divPow hShLo hShHi unit : Int)
    (si ij : Int × Int) (pij : Int) : Bool × Int :=
  let pLo := pij / divPow
  let pHi := pLo + 1
  let m1 := ivMulNonnegR (pLo, pHi) si
  let m2 := ivMulNonnegR m1 ij
  let lo := if 0 ≤ m2.1 then m2.1 / hShHi else -((-m2.1 + hShLo - 1) / hShLo)
  let hi := if 0 ≤ m2.2 then (m2.2 + hShLo - 1) / hShLo else -((-m2.2) / hShHi)
  let k := (lo + hi + unit) / (2 * unit)
  let ok := decide (-b58Int ≤ k ∧ k ≤ b58Int ∧ (k - 1) * unit ≤ lo ∧ hi ≤ (k + 1) * unit)
  (ok, k)

/-- Tail-recursive row builder for `directUSymGrade58` across `i = 0 .. n`. -/
def directUSymRowsLoop (n : Nat) (cZ sZ divPow hShLo hShHi unit : Int)
    (sqB invSqB : Array (Int × Int)) :
    Nat → Nat → Array Int → Bool → Array (Array Int) → Bool × Array (Array Int)
  | 0, _, _, okAcc, rows => (okAcc, rows)
  | rem + 1, i, pCur, okAcc, rows =>
    let si := sqB.getD i (0, 0)
    let pairs : Array (Bool × Int) := Array.ofFn fun (jIdx : Fin (n + 1)) ↦
      let j := jIdx.val
      if j < i then
        (true, (rows.getD j #[]).getD i 0)
      else
        directUSymEntry58 divPow hShLo hShHi unit si (invSqB.getD j (0, 0)) (pCur.getD j 0)
    let okRow := (List.range (n + 1)).all fun j ↦ (pairs.getD j (false, 0)).1
    let row := Array.ofFn fun (jIdx : Fin (n + 1)) ↦ (pairs.getD jIdx.val (false, 0)).2
    let rows' := rows.push row
    if rem == 0 then
      (okAcc && okRow, rows')
    else
      let qArr := synthDivLinK cZ sZ pCur n 0 0 (Array.mkEmpty n)
      let okDiv := checkMulLinK cZ (-sZ) n qArr pCur
      let pNext := mulLinK sZ cZ n qArr
      directUSymRowsLoop n cZ sZ divPow hShLo hShHi unit sqB invSqB
        rem (i + 1) pNext (okAcc && okRow && okDiv) rows'

/-- Directly compute and certify the `(n + 1) × (n + 1)` symmetric-power matrix
`uSym (cNum / hDen) (sNum / hDen) n` at `58`-bit fixed-point scale `B = 2 ^ 58` (within `1 / B`
entrywise) in `O(n²)` operations via verified polynomial stepping `(c X - s)^{n - i} (s X + c)^i`
and transpose symmetry `U[i][j] = U[j][i]`. -/
def directUSymGrade58 (cNum sNum hDen n : Nat) : Bool × Array (Array Int) :=
  if n == 0 then (decide (0 < cNum ∧ 0 < hDen), #[#[b58Int]])
  else
    let cZ : Int := Int.ofNat cNum
    let sZ : Int := Int.ofNat sNum
    let p0 := powLinLoopK cZ (-sZ) n 0 #[1]
    let chooseN := (buildChooseTable (n + 1) n).getD n #[]
    let hPow : Nat := hDen ^ n
    let shDrop : Nat := if 2304 < hPow.log2 then hPow.log2 - 2304 else 0
    let hShLo : Int := Int.ofNat (hPow >>> shDrop)
    let hShHi : Int := hShLo + 1
    let sqB : Array (Int × Int) := Array.ofFn fun (k : Fin (n + 1)) ↦
      let bk := (chooseN.getD k.val 1).toNat <<< 256
      let rt := Nat.sqrt bk
      (Int.ofNat rt, Int.ofNat (rt + 1))
    let invSqB : Array (Int × Int) := Array.ofFn fun (k : Fin (n + 1)) ↦
      let bk := (chooseN.getD k.val 1).toNat
      let num : Nat := 1 <<< 4096
      let qLo := num / bk
      let qHi := (num + bk - 1) / bk
      (Int.ofNat (Nat.sqrt qLo), Int.ofNat (Nat.sqrt qHi + 1))
    let unit : Int := (2 : Int) ^ (128 + 2048 - 58)
    let divPow : Int := (2 : Int) ^ shDrop
    let okInit := decide (0 < cNum ∧ 0 < sNum ∧ 0 < hDen ∧ 0 < hShLo ∧ n ≤ 1920)
    directUSymRowsLoop n cZ sZ divPow hShLo hShHi unit sqB invSqB
      (n + 1) 0 p0 okInit (Array.mkEmpty (n + 1))

/-- Row `n` (`0 ≤ i ≤ n`) of `[⌊√((B² · i) / n)⌋]` matching `inputs.py` line 84. -/
def isqrtSplitRow (n : Nat) : Array Int :=
  if n == 0 then #[0]
  else
    let bSq : Nat := 2 ^ 116
    Array.ofFn fun (iIdx : Fin (n + 1)) ↦
      Int.ofNat (Nat.sqrt ((bSq * iIdx.val) / n))

/-- Single-grade `dyadicAdvance` step (`(n + 1) × (n + 1)` matrix from `n × n` `prev`). -/
def fastAdvanceStep (cInt sInt : Int) (n : Nat) (prev : Array (Array Int)) :
    Array (Array Int) :=
  let roots := isqrtSplitRow n
  Array.ofFn fun (iIdx : Fin (n + 1)) ↦
    let i := iIdx.val
    let ri := roots.getD i 0
    let rni := roots.getD (n - i) 0
    let a := mulFixedK b58Int rni (-sInt)
    let b := mulFixedK b58Int ri cInt
    let d := mulFixedK b58Int rni cInt
    let e := mulFixedK b58Int ri sInt
    let prevI := if i < n then prev.getD i #[] else #[]
    let prevIm1 := if 0 < i then prev.getD (i - 1) #[] else #[]
    let rec loop (rem j : Nat) (hiPrev : Int) (out : Array Int) : Array Int :=
      match rem with
      | 0 => out
      | rem' + 1 =>
        let rj := roots.getD j 0
        let v1 := hiPrev * rj
        if j < n then
          let x := if i < n then prevI.getD j 0 else 0
          let y := if 0 < i then prevIm1.getD j 0 else 0
          let lo := mulFixedK b58Int a x + mulFixedK b58Int b y
          let hi := mulFixedK b58Int d x + mulFixedK b58Int e y
          let rnj := roots.getD (n - j) 0
          let entry := roundFixedK b58Int (v1 + lo * rnj)
          loop rem' (j + 1) hi (out.push entry)
        else
          let entry := roundFixedK b58Int v1
          loop rem' (j + 1) 0 (out.push entry)
    loop (n + 1) 0 0 (Array.mkEmpty (n + 1))

/-- Build `dyadicAtten` array `[B, mul(B, nu), …]` of length `2 * N + 1`. -/
def buildAttenArr (N : Nat) (nuInt : Int) : Array Int :=
  let rec loop (rem : Nat) (cur : Int) (acc : Array Int) : Array Int :=
    match rem with
    | 0 => acc
    | rem' + 1 =>
      let nxt := mulFixedK b58Int cur nuInt
      loop rem' nxt (acc.push nxt)
  loop (2 * N) b58Int #[b58Int]

/-- Build all 33 upper-triangular `N × N` (`j < N - i`) dyadic quartic mode matrices from
`lag18` (`a = 0 .. 17`) and `cre33` (`33 * 25600` entries at scale `2 ^ 88`, shifted by
`2 ^ 30`). -/
def buildQuarticBand33 (d N : Nat) (lag18 : Array (Array (Array Int))) (cre33 : Array Int) :
    Array (Array (Array Int)) :=
  Array.ofFn fun (mIdx : Fin 33) ↦
    let m := mIdx.val
    let mSigned : Int := Int.ofNat m - 15
    let aOrd := mSigned.natAbs
    let bOrd := (1 - mSigned).natAbs
    let lRows := lag18.getD aOrd #[]
    let rRows := lag18.getD bOrd #[]
    let cCols := shiftCellCols 30 160 160 cre33 m
    fastDyadicModeUpper d N 160 lRows cCols rRows

/-- Evaluate grades `k ∈ [kLo, kHi)` (`kHi ≤ N`, `kLo % resetStep == 0`, `0 < resetStep`) of
`dyadicQuarticRot` with periodic `directUSymGrade58` checkpoints at multiples of `resetStep`,
so every shard starts directly at `kLo` in `O(kLo²)` time without re-stepping `0 .. kLo - 1` while
agreeing globally on a single `U_int` across all shard boundaries. -/
def fastQuarticEnergyShard (N resetStep kLo kHi : Nat) (cNum sNum hDen : Nat)
    (cInt sInt nuInt : Int) (band33 : Array (Array (Array Int))) :
    Bool × Array (Array Int) :=
  let okAlign := decide (0 < resetStep ∧ kLo ≤ kHi ∧ kHi ≤ N ∧ kLo % resetStep == 0)
  let atten := buildAttenArr N nuInt
  let masks128 := buildTreeMasks 128 8
  let masks192 := buildTreeMasks 192 8
  let (okInit, uInit) := directUSymGrade58 cNum sNum hDen kLo
  let rec stepGrade (rem k : Nat) (okAcc : Bool) (prev : Array (Array Int))
      (acc : Array (Array Int)) : Bool × Array (Array Int) :=
    match rem with
    | 0 => (okAcc, acc)
    | rem' + 1 =>
      let n := k + 1
      let (okNext, next) :=
        if n % resetStep == 0 then directUSymGrade58 cNum sNum hDen n
        else (true, fastAdvanceStep cInt sInt n prev)
      let width := min (N - k) (n + 1)
      let count := min (2 * k + 2) (N - k)
      let mBlk := 256
      let nBlk := (width + mBlk - 1) / mBlk
      let packedNext := Array.ofFn fun (bIdx : Fin nBlk) ↦
        packRowBlockWithPrefix 128 8 (n + 1) b58Int next (bIdx.val * mBlk)
      let tBlkCols : Array (Array (Array Int)) := Array.ofFn fun (bIdx : Fin nBlk) ↦
        let (pCols, prefs) := packedNext.getD bIdx.val (#[], #[])
        Array.ofFn fun (jIdx : Fin n) ↦
          let j := jIdx.val
          let first := j - 15
          let last := min n (j + 17)
          let bLen := last - first + 1
          let wCol := Array.ofFn fun (idx : Fin bLen) ↦
            let i := first + idx.val
            let m := i + 15 - j
            let p := min i j
            let q := min (n - i) (n - 1 - j)
            let bVal := ((band33.getD m #[]).getD p #[]).getD q 0
            mulFixedK b58Int bVal (atten.getD (2 * k + 1 - i - j) 0)
          swarRoundBandBlock 128 8 bLen b58Int masks128 pCols prefs wCol first
      let tRows : Array (Array Int) := Array.ofFn fun (p2Idx : Fin width) ↦
        let blk := p2Idx.val / mBlk
        let c := p2Idx.val % mBlk
        let cols := tBlkCols.getD blk #[]
        Array.ofFn fun (jIdx : Fin n) ↦ (cols.getD jIdx.val #[]).getD c 0
      let wBitsZ := if n < 1024 then 128 else 192
      let masksZ := if n < 1024 then masks128 else masks192
      let zBlkCols : Array (Array (Array Int)) := Array.ofFn fun (bIdx : Fin nBlk) ↦
        let p2_0 := bIdx.val * mBlk
        let maxQ2 := min n (count - min count p2_0)
        let (pCols, sumT) := packRowBlock wBitsZ 8 n b58Int tRows p2_0
        Array.ofFn fun (q2Idx : Fin maxQ2) ↦
          swarRoundDotBlock wBitsZ 8 n b58Int masksZ pCols sumT (prev.getD q2Idx.val #[])
      let energyK : Array Int := Array.ofFn fun (vIdx : Fin count) ↦
        let v := vIdx.val
        let pLo := v - min v (n - 1)
        let pHi := min (width - 1) v
        if width == 0 || pHi < pLo then 0
        else
          sumInt (pHi - pLo + 1) fun off ↦
            let p2 := pLo + off
            let q2 := v - p2
            let z := ((zBlkCols.getD (p2 / mBlk) #[]).getD q2 #[]).getD (p2 % mBlk) 0
            z * z
      stepGrade rem' (k + 1) (okAcc && okNext) next (acc.push energyK)
  stepGrade (kHi - kLo) kLo (okAlign && okInit) uInit (Array.mkEmpty (kHi - kLo))

/-- Truncated polynomial multiplication modulo `X ^ N`. -/
def polyMulTrunc (N : Nat) (a b : Array Int) : Array Int :=
  let na := min N a.size
  let nb := min N b.size
  Array.ofFn fun (kIdx : Fin N) ↦
    let k := kIdx.val
    let iLo := k - min k (nb - 1)
    let iHi := min (na - 1) k
    if na == 0 || nb == 0 || iHi < iLo then 0
    else
      sumInt (iHi - iLo + 1) fun off ↦
        let i := iLo + off
        a.getD i 0 * b.getD (k - i) 0

/-- Precompute truncated polynomial powers `[1, p, p², …, p^h]` modulo `X ^ N`. -/
def buildPolyPows (N : Nat) (p : Array Int) (h : Nat) : Array (Array Int) :=
  let onePoly : Array Int := Array.ofFn fun (idx : Fin N) ↦ if idx.val == 0 then 1 else 0
  let rec loop (rem : Nat) (cur : Array Int) (acc : Array (Array Int)) : Array (Array Int) :=
    match rem with
    | 0 => acc
    | rem' + 1 =>
      let nxt := polyMulTrunc N cur p
      loop rem' nxt (acc.push nxt)
  loop h onePoly #[onePoly]

/-- Exact integer numerator vector (length `N`, denominator `B² · D^h` where `D = 10^15`, `h = 13`)
of `quarticHeadApprox` restricted to grades `k ∈ [kLo, kHi)`. -/
def quarticHeadShardNumerators (N kLo kHi : Nat) (pInts qInts : Array Int)
    (energies : Array (Array Int)) : Array Int :=
  let d15 : Int := 10 ^ 15
  let h := 13
  let dp : Array Int := Array.ofFn fun (i : Fin pInts.size) ↦
    if i.val == 0 then pInts.getD 0 0 - d15 else pInts.getD i.val 0
  let dqNeg : Array Int := Array.ofFn fun (i : Fin (qInts.size - 1)) ↦
    let v := qInts.getD (i.val + 1) 0
    if i.val == 0 then -(v + d15) else -v
  let choose := buildChooseTable (2 * N) h
  let nGrades := kHi - kLo
  let moments : Array (Array (Array Int)) :=
    Array.ofFn fun (iIdx : Fin (h + 1)) ↦
      let i := iIdx.val
      Array.ofFn fun (jIdx : Fin (h + 1 - i)) ↦
        let j := jIdx.val
        Array.ofFn fun (nIdx : Fin N) ↦
          let n := nIdx.val
          sumInt nGrades fun idx ↦
            let k := kLo + idx
            let count := min (2 * k + 2) (N - k)
            if decide (k ≤ n ∧ n - k < count) then
              let v := n - k
              let w0 := (energies.getD idx #[]).getD v 0
              if w0 == 0 then 0
              else
                let u := 2 * k + 1 - v
                let w := if v % 2 == 1 then -w0 else w0
                let ci := (choose.getD u #[]).getD i 0
                let cj := (choose.getD v #[]).getD j 0
                w * ci * cj
            else 0
  let powP := buildPolyPows N dp h
  let powQ := buildPolyPows N dqNeg h
  let pairProds : Array (Array (Array Int)) :=
    Array.ofFn fun (iIdx : Fin (h + 1)) ↦
      let i := iIdx.val
      let pi := powP.getD i #[]
      Array.ofFn fun (jIdx : Fin (h + 1 - i)) ↦
        let j := jIdx.val
        let pij := polyMulTrunc N pi (powQ.getD j #[])
        let r := (moments.getD i #[]).getD j #[]
        polyMulTrunc N pij r
  Array.ofFn fun (nIdx : Fin N) ↦
    let n := nIdx.val
    sumInt (h + 1) fun i ↦
      sumInt (h + 1 - i) fun j ↦
        let scale := d15 ^ (h - i - j)
        (((pairProds.getD i #[]).getD j #[]).getD n 0) * scale

/-! ### 6. Streaming Reflected Mode-Group Contraction + Descending Horner -/

/-- Build `[2^128, ⌊2^128 · a / rDen⌋, …]` of length `steps + 1`. -/
def buildPowA128Loop (rDen a : Nat) : Nat → Nat → Array Nat → Array Nat
  | 0, _, acc => acc
  | rem + 1, cur, acc =>
    let nxt := (cur * a) / rDen
    buildPowA128Loop rDen a rem nxt (acc.push nxt)

/-- Exact order-`hOrd` (`hOrd = 45`) signed binomial fast-coordinate table `W_signed[i][r]` at
scale `2 ^ 96` (`i < N`, `0 ≤ r ≤ hOrd`), approximating
`(-1)^r * choose(2i, r) * (a / rDen)^{2i - r} * (1 - a / rDen)^r * 2^96`. -/
def buildReflFastWeights96 (N rDen a hOrd : Nat) : Array (Array Int) :=
  let powA := buildPowA128Loop rDen a (2 * N) (2 ^ 128) #[2 ^ 128]
  let choose := buildChooseTable (2 * N + 1) hOrd
  let bDiff := rDen - a
  let powDiff : Array Nat := Array.ofFn fun (r : Fin (hOrd + 1)) ↦ bDiff ^ r.val
  let powDen : Array Nat := Array.ofFn fun (r : Fin (hOrd + 1)) ↦ rDen ^ r.val
  Array.ofFn fun (iIdx : Fin N) ↦
    let i := iIdx.val
    let chRow := choose.getD (2 * i) #[]
    Array.ofFn fun (rIdx : Fin (hOrd + 1)) ↦
      let r := rIdx.val
      if r ≤ 2 * i then
        let pa := powA.getD (2 * i - r) 0
        let ch := (chRow.getD r 0).toNat
        let num := pa * ch * powDiff.getD r 0
        let den := powDen.getD r 1
        let wAbs : Int := Int.ofNat ((num / den) >>> 32)
        if r % 2 == 0 then wAbs else -wAbs
      else 0

/-- One in-place descending Horner `shift` step (`rotate.cpp` lines 126–136) on `p` (length `len`)
using `Int.tdiv` by `rDen²`. -/
def hornerShiftArr (rDen r : Int) (len : Nat) (p : Array Int) : Array Int :=
  let s := r - rDen
  let rr := r * r
  let twoRs := 2 * r * s
  let ss := s * s
  let den2 := rDen * rDen
  Array.ofFn fun (kIdx : Fin p.size) ↦
    let k := kIdx.val
    if k < len then
      if k == 0 then 0
      else if k == 1 then Int.tdiv (p.getD 0 0 * rr) den2
      else if k == 2 then Int.tdiv (p.getD 1 0 * rr + p.getD 0 0 * twoRs) den2
      else Int.tdiv (p.getD (k - 1) 0 * rr + p.getD (k - 2) 0 * twoRs + p.getD (k - 3) 0 * ss) den2
    else
      p.getD k 0

/-- Final linear multiplication by `reflPoly (r / rDen)` via `Int.tdiv` (`rotate.cpp` line 160). -/
def hornerFinalMul (rDen r : Int) (N : Nat) (p : Array Int) : Array Int :=
  let s := r - rDen
  Array.ofFn fun (kIdx : Fin N) ↦
    let k := kIdx.val
    let prev := if 0 < k then s * p.getD (k - 1) 0 else 0
    Int.tdiv (r * p.getD k 0 + prev) rDen

/-- Precompute `(bShiftArr, constBias)` for each row of `rRows` (`v < N`) so `reflModeEnergyCol`
never repeats `Int.toNat` or `sumInt w` across blocks or across `re`/`im`. -/
def prepReflRRows (N w : Nat) (rRows : Array (Array Int)) : Array (Array Nat × Int) :=
  let wBiasSq : Int := Int.ofNat w * b58Int * b58Int
  Array.ofFn fun (vIdx : Fin N) ↦
    let rRow := rRows.getD vIdx.val #[]
    let bShift := Array.ofFn fun (lIdx : Fin w) ↦ (rRow.getD lIdx.val 0 + b58Int).toNat
    let sumB := sumInt w fun l ↦ rRow.getD l 0
    (bShift, b58Int * sumB + wBiasSq)

/-- Pack `2 ^ d` rows starting at `i0` and pre-multiply `negBSumA[c] = -(b58Int * sumA[c])`. -/
def packReflRowBlock (d w : Nat) (aRows : Array (Array Int)) (i0 : Nat) :
    Array Nat × Array Int :=
  let (pCols, sumA) := packRowBlock 128 d w b58Int aRows i0
  (pCols, Array.ofFn fun (cIdx : Fin (1 <<< d)) ↦ -(b58Int * sumA.getD cIdx.val 0))

/-- Fused `active`-row (`active ≤ 2 ^ d`) rounded `(re² + im²) >>> 26` block evaluator, avoiding
all intermediate `swarRawDotBlock` / `swarRoundDotBlock` array allocations and pruning
`unpackTreeLim` on trailing partial blocks. -/
def reflEnergyBlock (d w active : Nat) (masks128 : Array Nat)
    (pReBlk pImBlk : Array Nat × Array Int)
    (bShift : Array Nat) (constBias : Int) : Array Nat :=
  let (cRe, nSumRe) := pReBlk
  let (cIm, nSumIm) := pImBlk
  let accRe : Nat := sumNat w fun l ↦
    let bs := bShift.getD l 0
    if bs == 0 then 0 else cRe.getD l 0 * bs
  let accIm : Nat := sumNat w fun l ↦
    let bs := bShift.getD l 0
    if bs == 0 then 0 else cIm.getD l 0 * bs
  let unpRe := unpackTreeLim 128 d active masks128 accRe
  let unpIm := unpackTreeLim 128 d active masks128 accIm
  Array.ofFn fun (cIdx : Fin active) ↦
    let c := cIdx.val
    let rawRe := Int.ofNat (unpRe.getD c 0) + nSumRe.getD c 0 - constBias
    let rawIm := Int.ofNat (unpIm.getD c 0) + nSumIm.getD c 0 - constBias
    let re := roundFixedK b58Int rawRe
    let im := roundFixedK b58Int rawIm
    (re * re + im * im).toNat >>> 26

/-- Compute `eCol[i] = ⌊(re(i - halfA, j - halfB)² + im(i - halfA, j - halfB)²) / 2^26⌋`
(`i < len = N - j`) for one pre-packed reflected mode at column `j`. -/
def reflModeEnergyCol (d w N : Nat) (masks128 : Array Nat)
    (aOrd bOrd : Nat) (rPreps : Array (Array Nat × Int))
    (pRe pIm : Array (Array Nat × Array Int)) (j : Nat) : Array Nat :=
  let len := N - j
  let halfA := aOrd / 2
  let halfB := bOrd / 2
  if decide (halfB ≤ j ∧ halfA < len) then
    let v := j - halfB
    let (bShift, constBias) := rPreps.getD v (#[], 0)
    let m := 1 <<< d
    let maxU := len - halfA
    let nB := (maxU + m - 1) / m
    let eBlks : Array (Array Nat) := Array.ofFn fun (bIdx : Fin nB) ↦
      let blk := bIdx.val
      let active := min m (maxU - blk * m)
      reflEnergyBlock d w active masks128
        (pRe.getD blk (#[], #[])) (pIm.getD blk (#[], #[]))
        bShift constBias
    Array.ofFn fun (iIdx : Fin len) ↦
      let i := iIdx.val
      if i < halfA then 0
      else
        let u := i - halfA
        (eBlks.getD (u / m) #[]).getD (u % m) 0
  else
    Array.replicate len 0

/-- Tail-recursive `46`-tap `Nat`-SWAR fast-coordinate convolution across `k = 0 .. maxLen - 1`,
producing `convRows[k][c]` (`k < maxLen`, `c < jCnt`). -/
def reflConvRowsLoop (hOrd jD jCnt : Nat) (masks200 : Array Nat)
    (ePacked : Array Nat) (wBias : Array (Array Nat)) :
    Nat → Nat → Nat → Array (Array Int) → Array (Array Int)
  | 0, _, _, acc => acc
  | rem + 1, k, winPrev, acc =>
    let winNext := winPrev + ePacked.getD k 0 -
      (if hOrd + 1 ≤ k then ePacked.getD (k - (hOrd + 1)) 0 else 0)
    let rLim := min (hOrd + 1) (k + 1)
    let uPacked : Nat := sumNat rLim fun r ↦
      let i := k - r
      let ep := ePacked.getD i 0
      if ep == 0 then 0 else ep * ((wBias.getD i #[]).getD r 0)
    let unpU := unpackTreeLim 200 jD jCnt masks200 uPacked
    let unpS := unpackTreeLim 200 jD jCnt masks200 winNext
    let rowK : Array Int := Array.ofFn fun (cIdx : Fin jCnt) ↦
      let c := cIdx.val
      Int.ofNat (unpU.getD c 0 >>> 96) - Int.ofNat (unpS.getD c 0)
    reflConvRowsLoop hOrd jD jCnt masks200 ePacked wBias rem (k + 1) winNext (acc.push rowK)

/-- Fused active-length descending Horner `shift` + column addition (`rotate.cpp` lines 126–139),
taking `p` of active length `len - 1` and producing length `len`. -/
def hornerShiftAddCol (rDen r : Int) (len c : Nat) (convRows : Array (Array Int))
    (p : Array Int) : Array Int :=
  let s := r - rDen
  let rr := r * r
  let twoRs := 2 * r * s
  let ss := s * s
  let den2 := rDen * rDen
  Array.ofFn fun (kIdx : Fin len) ↦
    let k := kIdx.val
    let sh :=
      if k == 0 then 0
      else if k == 1 then Int.tdiv (p.getD 0 0 * rr) den2
      else if k == 2 then Int.tdiv (p.getD 1 0 * rr + p.getD 0 0 * twoRs) den2
      else Int.tdiv (p.getD (k - 1) 0 * rr + p.getD (k - 2) 0 * twoRs + p.getD (k - 3) 0 * ss) den2
    sh + (convRows.getD k #[]).getD c 0

/-- Descending Horner sweep over the `jCnt` columns `j = j0 + c` (`c = jCnt - 1` down to `0`). -/
def reflHornerWithinBlockLoop (N j0 : Nat) (rDenZ b0Z b1Z : Int)
    (convRows : Array (Array Int)) : Nat → Array Int × Array Int → Array Int × Array Int
  | 0, p01 => p01
  | cRem + 1, (p0, p1) =>
    let j := j0 + cRem
    let len := N - j
    let p0' := hornerShiftAddCol rDenZ b0Z len cRem convRows p0
    let p1' := hornerShiftAddCol rDenZ b1Z len cRem convRows p1
    reflHornerWithinBlockLoop N j0 rDenZ b0Z b1Z convRows cRem (p0', p1')

/-- Packed per-mode preprocessing `(aOrd, bOrd, rPreps, pRe, pIm)` of one reflected mode. -/
abbrev ReflModePack :=
  Nat × Nat × Array (Array Nat × Int) × Array (Array Nat × Array Int) × Array (Array Nat × Array Int)

/-- Energy column `j` of one pre-packed reflected mode. -/
def modeEnergyCol (d w N : Nat) (masks128 : Array Nat) (mp : ReflModePack) (j : Nat) : Array Nat :=
  match mp with
  | (aOrd, bOrd, rPreps, pRe, pIm) => reflModeEnergyCol d w N masks128 aOrd bOrd rPreps pRe pIm j

/-- `200`-bit `j`-packed shard energies of the `512`-column block `[j0, j0 + jCnt)`: entry `i` packs
`∑_{modes} energy(i, j0 + c)` in lane `c` (zero when `c ≥ jCnt` or `i ≥ N - (j0 + c)`). -/
def fastShardBlockEPacked (d w N : Nat) (masks128 : Array Nat) (modePacked : Array ReflModePack)
    (j0 jCnt : Nat) : Array Nat :=
  let perModeCols : Array (Array (Array Nat)) := Array.ofFn fun (mPos : Fin modePacked.size) ↦
    Array.ofFn fun (cIdx : Fin jCnt) ↦
      modeEnergyCol d w N masks128 (modePacked.getD mPos.val (0, 0, #[], #[], #[])) (j0 + cIdx.val)
  Array.ofFn fun (iIdx : Fin (N - j0)) ↦
    packTree 200 9 0 fun c ↦
      if decide (c < jCnt ∧ iIdx.val < N - (j0 + c)) then
        sumNat modePacked.size fun mPos ↦ (((perModeCols.getD mPos #[]).getD c #[]).getD iIdx.val 0)
      else 0

/-- One `512`-column block of the streaming reflected Horner: `46`-tap contraction of the block's
packed energies followed by the descending Horner sweep over its columns. -/
def fastShardBlockStep (d w N : Nat) (masks128 : Array Nat) (wBias : Array (Array Nat))
    (modePacked : Array ReflModePack) (rDenZ b0Z b1Z : Int) (jb : Nat)
    (p01 : Array Int × Array Int) : Array Int × Array Int :=
  let j0 := jb * 512
  let jCnt := min 512 (N - j0)
  let ePacked := fastShardBlockEPacked d w N masks128 modePacked j0 jCnt
  let convRows := reflConvRowsLoop 45 9 jCnt (buildTreeMasks 200 9) ePacked wBias
    (N - j0) 0 0 (Array.mkEmpty (N - j0))
  reflHornerWithinBlockLoop N j0 rDenZ b0Z b1Z convRows jCnt p01

/-- Descending loop over the blocks `jb = jbRem - 1, …, 0`. -/
def fastShardBlockLoop (d w N : Nat) (masks128 : Array Nat) (wBias : Array (Array Nat))
    (modePacked : Array ReflModePack) (rDenZ b0Z b1Z : Int) :
    Nat → Array Int × Array Int → Array Int × Array Int
  | 0, p01 => p01
  | jb + 1, p01 =>
    fastShardBlockLoop d w N masks128 wBias modePacked rDenZ b0Z b1Z jb
      (fastShardBlockStep d w N masks128 wBias modePacked rDenZ b0Z b1Z jb p01)

/-- Fast fixed-point weights at scale `2 ^ 96`, biased by `2 ^ 96` for unsigned `Nat`-SWAR. -/
def reflFastWeightsBiased (N rDen aFast : Nat) : Array (Array Nat) :=
  let wFast := buildReflFastWeights96 N rDen aFast 45
  Array.ofFn fun (iIdx : Fin N) ↦
    let row := wFast.getD iIdx.val #[]
    Array.ofFn fun (rIdx : Fin (45 + 1)) ↦ (row.getD rIdx.val 0 + (2 : Int) ^ 96).toNat

/-- Per-mode preprocessing for a same-parity subset `mIdxs` of the 82 reflected modes. -/
def reflModePacks (d N : Nat) (mIdxs : List Nat)
    (lagU1Map lagU2Map : Nat → Array (Array Int))
    (modeCols : Nat → Array (Array Int) × Array (Array Int)) : Array ReflModePack :=
  let w := 144
  let m := 1 <<< d
  let nBlocks := (N + m - 1) / m
  (mIdxs.map fun mIdx ↦
    let mSigned : Int := Int.ofNat mIdx - 40
    let aOrd := mSigned.natAbs
    let bOrd := (1 - mSigned).natAbs
    let lRows := lagU1Map aOrd
    let rPreps := prepReflRRows N w (lagU2Map bOrd)
    let (cColsRe, cColsIm) := modeCols mIdx
    let tempRe := swarMatMulRound 128 d N 160 w b58Int lRows cColsRe
    let tempIm := swarMatMulRound 128 d N 160 w b58Int lRows cColsIm
    let pRe := Array.ofFn fun (bIdx : Fin nBlocks) ↦ packReflRowBlock d w tempRe (bIdx.val * m)
    let pIm := Array.ofFn fun (bIdx : Fin nBlocks) ↦ packReflRowBlock d w tempIm (bIdx.val * m)
    ((aOrd, bOrd, rPreps, pRe, pIm) : ReflModePack)).toArray

/-- Stream columns `j = N - 1` down to `0` in `512`-column `Nat`-SWAR blocks (`< 80 MB` RAM) for a
same-parity subset `mIdxs` of the 82 reflected modes, performing the `46`-tap fast-coordinate
contraction in `200`-bit `j`-packed `Nat`-SWAR and returning `(okParity, rate0Out, rate1Out)` at
scale `2 ^ 90`. -/
def fastReflSameParityHorner (d N : Nat) (rDen aFast bSlow0 bSlow1 : Nat)
    (isOdd : Bool) (mIdxs : List Nat)
    (lagU1Map lagU2Map : Nat → Array (Array Int))
    (modeCols : Nat → Array (Array Int) × Array (Array Int)) :
    Bool × Array Int × Array Int :=
  let masks128 := buildTreeMasks 128 d
  let wBias := reflFastWeightsBiased N rDen aFast
  let okPar := mIdxs.all fun mIdx ↦
    let aOrd := (Int.ofNat mIdx - 40).natAbs
    decide (mIdx < 82 ∧ (decide (aOrd % 2 == 1) == isOdd))
  let modePacked := reflModePacks d N mIdxs lagU1Map lagU2Map modeCols
  let rDenZ := Int.ofNat rDen
  let aZ := Int.ofNat aFast
  let b0Z := Int.ofNat bSlow0
  let b1Z := Int.ofNat bSlow1
  let p01 := fastShardBlockLoop d 144 N masks128 wBias modePacked rDenZ b0Z b1Z
    ((N + 511) / 512) (#[], #[])
  if !isOdd then
    (okPar, hornerFinalMul rDenZ b0Z N p01.1, hornerFinalMul rDenZ b1Z N p01.2)
  else
    let od0 := hornerFinalMul rDenZ aZ N p01.1
    let od1 := hornerFinalMul rDenZ aZ N p01.2
    (okPar,
     Array.ofFn fun (k : Fin N) ↦ -(od0.getD k.val 0),
     Array.ofFn fun (k : Fin N) ↦ -(od1.getD k.val 0))

end Grothe.Upper.Weighted.FastTransformKernel
