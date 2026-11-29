import Grothe.Upper.Kernel.WideCellKernel
import Grothe.Upper.Kernel.SmoothedStages

set_option warningAsError true

/-!
# Closed-Form Rational-Chebyshev & Algebraic Unit-Disk Kernel (`CayleyCellKernel`)

Pure `Init` + `WideCellKernel` + `SmoothedStages` kernel supporting:
1. Closed-form rational-Chebyshev radial basis evaluator `evalChebBasis32` on dyadic midpoints
   `r_i = (u_i + u_{i+1}) / 512`:
   `φ_p(r) = (36 / (36 + r⁴)) · T_p((5 r - 6) / (5 r + 6))`;
2. Rank-`R` separable harmonic generator `evalRankHarm16` producing the 7 integer harmonic
   slices `(d0, a1, b1, a2, b2, a3, b3)` at scale `2¹⁶ = 65536`, certified by `harmBoundOK`
   (`|d0| + 2(|a1| + |b1| + |a2| + |b2| + |a3| + |b3|) ≤ 65536`);
3. Exact algebraic unit-disk polynomial expander `expandCayleyK1_64` computing the 36 Fourier
   slices (scale `2⁶⁴`, supported on `m ∈ {-11, …, +13}`) of
   `ph(z₁) · (1 + i Θ(w))² · (1 - Θ(w)²)` whose modulus on `S¹` is identically `|1 - Θ(w)⁴| ≤ 1`
   with zero Fejér–Riesz SOS witness and zero megabyte lookup tables;
4. Parametric `computeCayleySmoothedRows` feeding `lagTableDyad256 uArr 18` and `modeOverlapsWide`
   directly into `SmoothedStages` (`gammaCells`, `kBlocks`, `smoothedRows`), plus 32-bit (`2³²`,
   `CAP = 2⁶⁴`) `sosAllOKWide32` and `tigMuWideCheck32` for `WideTiger`.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper.Kernel.CayleyCell

open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell

/-! ### 1. Exact shift constants (`2³²`, `2⁴⁸`, `2⁶⁴`, `2²²⁴`, `2⁷²⁰`) -/

def sh16 : Int := 65536
def sh32 : Int := (2 : Int) ^ 32
def sh48_c : Int := (2 : Int) ^ 48
def sh64_c : Int := (2 : Int) ^ 64
def sh224 : Int := (2 : Int) ^ 224
def sh720 : Int := (2 : Int) ^ 720
def sosCap32 : Int := (2 : Int) ^ 64
def c36_512_4 : Int := 36 * (512 ^ 4)

/-! ### 2. Closed-form rational-Chebyshev basis & rank-`R` harmonic evaluator -/

private def chebStepLoop (numU denU : Int) : Nat → Int → Int → Array Int → Array Int
  | 0, _, _, acc => acc
  | rem + 1, tPrev, tCur, acc =>
    let tNxt := (2 * numU * tCur) / denU - tPrev
    chebStepLoop numU denU rem tCur tNxt (acc.push tNxt)

/-- Evaluate `φ_p(r_i)` (`p < pMax`, `i < uArr.size - 1`) in `2³²` integer arithmetic. -/
def evalChebBasis32 (uArr : Array Nat) (pMax : Nat) : Array (Array Int) :=
  let nBins := uArr.size - 1
  let cols : Array (Array Int) := Array.ofFn fun (iIdx : Fin nBins) =>
    let i := iIdx.val
    let m : Int := Int.ofNat (uArr.getD i 0 + uArr.getD (i + 1) 0)
    let numU : Int := 5 * m - 3072
    let denU : Int := 5 * m + 3072
    let m2 := m * m
    let denEnv : Int := c36_512_4 + m2 * m2
    let tArr : Array Int :=
      if pMax == 0 then #[]
      else if pMax == 1 then #[sh32]
      else
        let t1 := (sh32 * numU) / denU
        chebStepLoop numU denU (pMax - 2) sh32 t1 #[sh32, t1]
    Array.ofFn fun (pIdx : Fin pMax) =>
      (tArr.getD pIdx.val 0 * c36_512_4) / denEnv
  Array.ofFn fun (pIdx : Fin pMax) =>
    Array.ofFn fun (iIdx : Fin nBins) =>
      (cols.getD iIdx.val #[]).getD pIdx.val 0

/-- Evaluate 7 harmonic slices `harm16[h][cell]` (`h < 7`, `cell < nBins²`) from full `pMax × pMax`
integer matrices `wMat32[h][p][q]` (zero SVD truncation error!). -/
def evalFullHarm16 (nBins pMax : Nat) (phi32 : Array (Array Int))
    (wMat32 : Array (Array (Array Int))) : Array (Array Int) :=
  Array.ofFn fun (hIdx : Fin 7) =>
    let wh := wMat32.getD hIdx.val #[]
    let mTmp : Array (Array Int) := Array.ofFn fun (pIdx : Fin pMax) =>
      let wp := wh.getD pIdx.val #[]
      Array.ofFn fun (jIdx : Fin nBins) =>
        let j := jIdx.val
        (sumInt pMax fun q => wp.getD q 0 * (phi32.getD q #[]).getD j 0) / sh32
    Array.ofFn fun (cIdx : Fin (nBins * nBins)) =>
      let i := cIdx.val / nBins
      let j := cIdx.val % nBins
      (sumInt pMax fun p =>
        (phi32.getD p #[]).getD i 0 * (mTmp.getD p #[]).getD j 0) / sh48_c

/-- Check `|d0| + 2(|a1| + |b1| + |a2| + |b2| + |a3| + |b3|) ≤ 65536` on every cell. -/
def harmBoundOK (nCells : Nat) (harm16 : Array (Array Int)) : Bool :=
  decide (harm16.size == 7) &&
    (List.range 7).all (fun h => decide ((harm16.getD h #[]).size == nCells)) &&
    (List.range nCells).all fun cell =>
      let d0 := (harm16.getD 0 #[]).getD cell 0
      let a1 := (harm16.getD 1 #[]).getD cell 0
      let b1 := (harm16.getD 2 #[]).getD cell 0
      let a2 := (harm16.getD 3 #[]).getD cell 0
      let b2 := (harm16.getD 4 #[]).getD cell 0
      let a3 := (harm16.getD 5 #[]).getD cell 0
      let b3 := (harm16.getD 6 #[]).getD cell 0
      let l1Nat := d0.natAbs +
        2 * (a1.natAbs + b1.natAbs + a2.natAbs + b2.natAbs + a3.natAbs + b3.natAbs)
      decide (l1Nat ≤ 65536)

/-! ### 3. Exact 7-harmonic → 36-mode (`2⁶⁴`) algebraic unit-disk polynomial expansion -/

/-- Compute the 25 complex taps `(kr, ki)` (`v ∈ 0..24`) of `(65536 + i P)² (65536² - P²)` on one cell. -/
def expandCellK1_25 (d0 a1 b1 a2 b2 a3 b3 : Int) : Array (Int × Int) :=
  let pr : Array Int := #[a3, a2, a1, d0, a1, a2, a3]
  let pi : Array Int := #[b3, b2, b1, 0, -b1, -b2, -b3]
  let f12 : Array ((Int × Int) × (Int × Int)) := Array.ofFn fun (uIdx : Fin 13) =>
    let u := uIdx.val
    let sLo := if u ≤ 6 then 0 else u - 6
    let sHi := min 6 u
    let cnt := sHi + 1 - sLo
    let qr := sumInt cnt fun off =>
      let s := sLo + off
      let t := u - s
      pr.getD s 0 * pr.getD t 0 - pi.getD s 0 * pi.getD t 0
    let qi := sumInt cnt fun off =>
      let s := sLo + off
      let t := u - s
      pr.getD s 0 * pi.getD t 0 + pi.getD s 0 * pr.getD t 0
    let f2r := (if u == 6 then sh32 else 0) - qr
    let f2i := -qi
    let f1r := f2r + (if decide (3 ≤ u ∧ u ≤ 9) then -2 * sh16 * pi.getD (u - 3) 0 else 0)
    let f1i := f2i + (if decide (3 ≤ u ∧ u ≤ 9) then 2 * sh16 * pr.getD (u - 3) 0 else 0)
    ((f1r, f1i), (f2r, f2i))
  Array.ofFn fun (vIdx : Fin 25) =>
    let v := vIdx.val
    let uLo := if v ≤ 12 then 0 else v - 12
    let uHi := min 12 v
    let cnt := uHi + 1 - uLo
    let kr := sumInt cnt fun off =>
      let u := uLo + off
      let t := v - u
      let p1 := (f12.getD u ((0, 0), (0, 0))).1
      let p2 := (f12.getD t ((0, 0), (0, 0))).2
      p1.1 * p2.1 - p1.2 * p2.2
    let ki := sumInt cnt fun off =>
      let u := uLo + off
      let t := v - u
      let p1 := (f12.getD u ((0, 0), (0, 0))).1
      let p2 := (f12.getD t ((0, 0), (0, 0))).2
      p1.1 * p2.2 + p1.2 * p2.1
    (kr, ki)

/-- Expand `harm16` across `nCells` into `(creArr64, cimArr64)` of length `36 * nCells`
(`idxM = v + 6 ∈ 6..30`, zeros outside). -/
def expandCayleyK1_64 (nCells : Nat) (harm16 : Array (Array Int)) : Array Int × Array Int :=
  let h0 := harm16.getD 0 #[]
  let h1 := harm16.getD 1 #[]
  let h2 := harm16.getD 2 #[]
  let h3 := harm16.getD 3 #[]
  let h4 := harm16.getD 4 #[]
  let h5 := harm16.getD 5 #[]
  let h6 := harm16.getD 6 #[]
  let cellTaps : Array (Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) =>
    let c := cIdx.val
    expandCellK1_25 (h0.getD c 0) (h1.getD c 0) (h2.getD c 0)
      (h3.getD c 0) (h4.getD c 0) (h5.getD c 0) (h6.getD c 0)
  let creArr := Array.ofFn fun (idx : Fin (36 * nCells)) =>
    let k := idx.val / nCells
    let c := idx.val % nCells
    if decide (6 ≤ k ∧ k ≤ 30) then
      ((cellTaps.getD c #[]).getD (k - 6) (0, 0)).1
    else 0
  let cimArr := Array.ofFn fun (idx : Fin (36 * nCells)) =>
    let k := idx.val / nCells
    let c := idx.val % nCells
    if decide (6 ≤ k ∧ k ≤ 30) then
      ((cellTaps.getD c #[]).getD (k - 6) (0, 0)).2
    else 0
  (creArr, cimArr)

/-! ### 4. Smoothed row evaluator on dyadic `CayleyCell` & 32-bit `WideTiger` checkers -/

/-- Compute `(allOK, rows)` enclosing `energy (toLp (smoothMap ct st se ce fCayley))` on `headIdx 501`. -/
def computeCayleySmoothedRows (uArr : Array Nat) (harm16 : Array (Array Int))
    (cn sn chyp se _ce ehyp : Nat) : Bool × List RowI :=
  let nBins := uArr.size - 1
  let nCells := nBins * nBins
  let binom := binomArr251
  let tbl := lagTableDyad256 uArr 18
  let pair := expandCayleyK1_64 nCells harm16
  let (lagOK, ov560) := modeOverlapsWide 36 17 nBins nBins 18 sh416 sh720 pair.1 pair.2 tbl tbl
  let g := gammaCells binom ov560
  let gm := gammaMids g
  let denM : Int := Int.ofNat (ehyp * chyp)
  let u0N : Int := Int.ofNat (ehyp * cn)
  let u1N : Int := -(Int.ofNat (se * sn))
  let v0N : Int := Int.ofNat (ehyp * sn)
  let v1N : Int := Int.ofNat (se * cn)
  let (bOK, bMid512, bMid400) := extractBMids (bTable1024 u0N u1N v0N v1N denM)
  let ks := kBlocks gm bMid512
  let rows := smoothedRows binom bMid400 ks
  let ok := (List.range 251).all fun k => (ks.getD k (false, #[], #[])).1
  let meshOK := dyadEdges256OK uArr && harmBoundOK nCells harm16
  (decide (0 < ehyp * chyp) && meshOK && lagOK && gammaOK g && bOK && ok, rows)

def cayleySmoothedRowsCheck (uArr : Array Nat) (harm16 : Array (Array Int))
    (cn sn chyp se ce ehyp : Nat) (expected : List RowI) : Bool :=
  let res := computeCayleySmoothedRows uArr harm16 cn sn chyp se ce ehyp
  res.1 && rowListEq res.2 expected

theorem cayleySmoothedRowsCheck_iff (uArr : Array Nat) (harm16 : Array (Array Int))
    (cn sn chyp se ce ehyp : Nat) (expected : List RowI) :
    cayleySmoothedRowsCheck uArr harm16 cn sn chyp se ce ehyp expected = true ↔
      computeCayleySmoothedRows uArr harm16 cn sn chyp se ce ehyp = (true, expected) := by
  unfold cayleySmoothedRowsCheck
  cases computeCayleySmoothedRows uArr harm16 cn sn chyp se ce ehyp with
  | mk b l =>
    simp only [Bool.and_eq_true, rowListEq_iff, Prod.mk.injEq]

/-- 6-byte base-64 RLE decoder (`u < 2³⁵` decodes signed `u - 2³⁴`; `u ≥ 2³⁵` appends `u - 2³⁵ + 1` zeros)
for 32-bit (`2³²`) SOS witnesses. -/
private def decodeRLE32Loop (ba : ByteArray) (nTok : Nat) : Nat → Array Int → Array Int
  | 0, acc => acc
  | rem + 1, acc =>
    let idx := nTok - (rem + 1)
    let off := 6 * idx
    let b0 := decByte64 (ba.get! off)
    let b1 := decByte64 (ba.get! (off + 1))
    let b2 := decByte64 (ba.get! (off + 2))
    let b3 := decByte64 (ba.get! (off + 3))
    let b4 := decByte64 (ba.get! (off + 4))
    let b5 := decByte64 (ba.get! (off + 5))
    let u := b0 + (b1 <<< 6) + (b2 <<< 12) + (b3 <<< 18) + (b4 <<< 24) + (b5 <<< 30)
    if u < 34359738368 then
      decodeRLE32Loop ba nTok rem (acc.push ((Int.ofNat u) - 17179869184))
    else
      let runLen := u - 34359738368 + 1
      decodeRLE32Loop ba nTok rem (acc ++ Array.replicate runLen 0)

def decodeWideTable32 (expectedSize : Nat) (ss : List String) : Array Int :=
  ss.foldl (fun acc s =>
    let ba := s.toUTF8
    decodeRLE32Loop ba (ba.size / 6) (ba.size / 6) acc) (Array.mkEmpty expectedSize)

/-- 32-bit Fejér–Riesz SOS unit-disk check (`SH = 32`, `CAP = 2⁶⁴`). -/
def sosAllOKWide32 (nModes nCells : Nat) (creArr cimArr qreArr qimArr : Array Int) : Bool :=
  decide (creArr.size == nModes * nCells) &&
    decide (cimArr.size == nModes * nCells) &&
    decide (qreArr.size == nModes * nCells) &&
    decide (qimArr.size == nModes * nCells) &&
    (List.range nCells).all fun cell =>
      decide (sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell ≤ sosCap32)

/-- Compute 251 reflected moments `mu_0 .. mu_250` for 32-bit (`2³²`) `WideTiger`. -/
def computeTigMuWide32 (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) : Bool × List Ival :=
  let n1Bins := u1.size - 1
  let n2Bins := u2.size - 1
  let tbl1 := lagTableDyad256 u1 aMax
  let tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 aMax
  let (widthOK, ov) :=
    modeOverlapsWide nModes mCenter n1Bins n2Bins aMax sh832 sh224 creArr cimArr tbl1 tbl2
  let boundsOK :=
    dyadEdges256OK u1 && dyadEdges256OK u2 &&
    (List.range nModes).all fun idxM =>
      let mSigned : Int := Int.ofNat idxM - Int.ofNat mCenter
      decide (mSigned.natAbs ≤ aMax ∧ (1 - mSigned).natAbs ≤ aMax)
  let muList := List.ofFn fun (kkIdx : Fin 251) =>
    let kk := kkIdx.val
    sumIval nModes fun idxM =>
      let mSigned : Int := Int.ofNat idxM - Int.ofNat mCenter
      let a := mSigned.natAbs
      let b := (1 - mSigned).natAbs
      let k0 := (a + b - 1) / 2
      let evenM : Bool := decide (mSigned % 2 == 0)
      if kk < k0 then zeroI
      else
        let mArr := ov.getD idxM #[]
        sumIval (kk - k0 + 1) fun n1 =>
          let n2 := kk - k0 - n1
          let (reIv, imIv) := (mArr.getD n1 #[]).getD n2 ((0, 0), (0, 0))
          let sr := sqIntIval reIv.1 reIv.2
          let si := sqIntIval imIv.1 imIv.2
          let na := Int.ofNat (risingFact n1 a)
          let nb := Int.ofNat (risingFact n2 b)
          let vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
          if evenM then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩
  (boundsOK && widthOK, muList)

def tigMuWideCheck32 (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) (expected : List Ival) : Bool :=
  let res := computeTigMuWide32 u1 u2 nModes mCenter aMax creArr cimArr
  res.1 && ivalListEq res.2 expected

theorem tigMuWideCheck32_iff (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) (expected : List Ival) :
    tigMuWideCheck32 u1 u2 nModes mCenter aMax creArr cimArr expected = true ↔
      computeTigMuWide32 u1 u2 nModes mCenter aMax creArr cimArr = (true, expected) := by
  unfold tigMuWideCheck32
  cases computeTigMuWide32 u1 u2 nModes mCenter aMax creArr cimArr with
  | mk b l =>
    simp only [Bool.and_eq_true, ivalListEq_iff, Prod.mk.injEq]

end Grothe.Upper.Kernel.CayleyCell
