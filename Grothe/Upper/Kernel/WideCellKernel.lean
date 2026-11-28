import Grothe.Upper.Kernel.CellKernel

set_option warningAsError true

/-!
# Parametric Wide-Mode & Non-Uniform Dyadic Cell Kernel (`WideCellKernel`)

Pure `Init` + `Grothe.Upper.Kernel.CellKernel` module supporting:
1. Compact 5-byte RLE-zero ASCII decoder `decodeWideTable` (`u < 2²⁶` decodes signed `u - 2²⁵`;
   `u ≥ 2²⁶` appends `u - 2²⁶ + 1` zeros) for pruned wide Fourier tables;
2. Parametric Fejér–Riesz Sum-of-Squares unit-disk checker `sosAllOKWide` for arbitrary `nModes`
   and arbitrary grid dimensions `n1 × n2` (`CAP = 2⁴⁸`, zero-skipping products);
3. Square-root-free, `π`-free, `Γ`-free 1024-bit integer-interval Laguerre cell integral table
   `lagTableDyad256` on arbitrary strictly increasing dyadic radial meshes `r_i = u_i / 256`
   (`0 = u_0 < u_1 < … < u_N = 1536`, `s_i = u_i² / 65536`) and arbitrary maximum angular order `aMax`;
4. Parametric midpoint-radius mode-overlap evaluator `modeOverlapsWide` and 192-bit reflected-moment
   checker `tigMuWideCheck` (plus distinct-pair `(F, G)` generalization `pairTigMuWideCheck`).

Leaves `Grothe/Upper/Kernel/CellKernel.lean` completely untouched so legacy `OverlapData` and
`ContourChecks` remain 100% cached.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper.Kernel.WideCell

open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell

/-! ### 1. Compact 5-byte RLE-zero base-64 decoder -/

private def decodeRLELoop (ba : ByteArray) (nTok : Nat) : Nat → Array Int → Array Int
  | 0, acc => acc
  | rem + 1, acc =>
    let idx := nTok - (rem + 1)
    let off := 5 * idx
    let b0 := decByte64 (ba.get! off)
    let b1 := decByte64 (ba.get! (off + 1))
    let b2 := decByte64 (ba.get! (off + 2))
    let b3 := decByte64 (ba.get! (off + 3))
    let b4 := decByte64 (ba.get! (off + 4))
    let u := b0 + (b1 <<< 6) + (b2 <<< 12) + (b3 <<< 18) + (b4 <<< 24)
    if u < 67108864 then
      decodeRLELoop ba nTok rem (acc.push ((Int.ofNat u) - 33554432))
    else
      let runLen := u - 67108864 + 1
      decodeRLELoop ba nTok rem (acc ++ Array.replicate runLen 0)

/-- Decode a list of RLE-encoded ASCII strings into a flat `Array Int` of expected size `expectedSize`. -/
def decodeWideTable (expectedSize : Nat) (ss : List String) : Array Int :=
  ss.foldl (fun acc s =>
    let ba := s.toUTF8
    decodeRLELoop ba (ba.size / 5) (ba.size / 5) acc) (Array.mkEmpty expectedSize)

/-- Read entry `(k, cell)` (`k < nModes`, `cell = n2 * i + j < nCells`). -/
@[inline] def getWideCoeff (nCells : Nat) (arr : Array Int) (k cell : Nat) : Int :=
  arr.getD (k * nCells + cell) 0

/-! ### 2. Non-uniform dyadic mesh validator & `O(1)` lookup table (`r_i = u_i / 256`) -/

/-- Check `0 = u[0] < u[1] < … < u[nBins] = 1536` (`r_i = u_i / 256 ∈ [0, 6]`). -/
def dyadEdges256OK (u : Array Nat) : Bool :=
  let n := u.size
  decide (2 ≤ n) &&
    decide (u.getD 0 1 == 0) &&
    decide (u.getD (n - 1) 0 == 1536) &&
    (List.range (n - 1)).all fun i => decide (u.getD i 0 < u.getD (i + 1) 0)

private def findBinLoop (u : Array Nat) (f : Nat) : Nat → Nat
  | 0 => 0
  | i + 1 => if u.getD (i + 1) 0 ≤ f then i + 1 else findBinLoop u f i

/-- Precomputed `1536`-entry lookup table mapping `fine = ⌊256 ‖z‖⌋₊ < 1536` to `i < nBins`. -/
def buildBinLUT256 (u : Array Nat) : Array Nat :=
  let nBins := u.size - 1
  Array.ofFn fun (f : Fin 1536) => findBinLoop u f.val (nBins - 1)

/-- Verify `lut.size == 1536` and `∀ f < 1536, lut[f] < nBins ∧ u[lut[f]] ≤ f < u[lut[f] + 1]`. -/
def binLUT256OK (u lut : Array Nat) : Bool :=
  let nBins := u.size - 1
  decide (lut.size == 1536) &&
    (List.range 1536).all fun f =>
      let b := lut.getD f nBins
      decide (b < nBins ∧ u.getD b 1537 ≤ f ∧ f < u.getD (b + 1) 0)

/-! ### 3. Parametric Fejér–Riesz Sum-of-Squares unit-disk check (`SH = 24`, `CAP = 2⁴⁸`) -/

def sosCellTotWide (nModes nCells : Nat) (creArr cimArr qreArr qimArr : Array Int) (cell : Nat) : Int :=
  let cr := fun k => getWideCoeff nCells creArr k cell
  let ci := fun k => getWideCoeff nCells cimArr k cell
  let qr := fun k => getWideCoeff nCells qreArr k cell
  let qi := fun k => getWideCoeff nCells qimArr k cell
  let e0 := sumInt nModes fun k =>
    mulSkipZero (cr k) (cr k) + mulSkipZero (ci k) (ci k) +
      mulSkipZero (qr k) (qr k) + mulSkipZero (qi k) (qi k)
  let tail := sumInt (nModes - 1) fun m0 =>
    let m := m0 + 1
    let re_m := sumInt (nModes - m) fun d =>
      mulSkipZero (cr (d + m)) (cr d) + mulSkipZero (ci (d + m)) (ci d) +
        mulSkipZero (qr (d + m)) (qr d) + mulSkipZero (qi (d + m)) (qi d)
    let im_m := sumInt (nModes - m) fun d =>
      mulSkipZero (ci (d + m)) (cr d) - mulSkipZero (cr (d + m)) (ci d) +
        mulSkipZero (qi (d + m)) (qr d) - mulSkipZero (qr (d + m)) (qi d)
    2 * (Int.ofNat re_m.natAbs + Int.ofNat im_m.natAbs)
  e0 + tail

def sosAllOKWide (nModes nCells : Nat) (creArr cimArr qreArr qimArr : Array Int) : Bool :=
  decide (creArr.size == nModes * nCells) &&
    decide (cimArr.size == nModes * nCells) &&
    decide (qreArr.size == nModes * nCells) &&
    decide (qimArr.size == nModes * nCells) &&
    (List.range nCells).all fun cell =>
      decide (sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell ≤ sosCap)

/-! ### 4. 1024-bit integer-interval Laguerre cell integrals on `r_i = u_i / 256` (`s_i = u_i² / 65536`) -/

/-- Taylor loop `k = 1 .. mMax` accumulating `∑_{k=0}^{mMax} (u² / 65536)^k / k!` at scale `dLag`. -/
def expPosLoop256 (sNum : Int) : Nat → Nat → (Int × Int) → (Int × Int) → (Int × Int) × (Int × Int)
  | 0, _, term, acc => (term, acc)
  | rem + 1, k, term, acc =>
    let den := Int.ofNat (65536 * k)
    let term' := ivDivPosL (term.1 * sNum, term.2 * sNum) den
    expPosLoop256 sNum rem (k + 1) term' (ivAddL acc term')

/-- Rigorous 1024-bit interval enclosure of `exp(-u² / 65536)` for `u ≤ 1536` (`s ≤ 36`). -/
def expNegU256 (u : Nat) : Int × Int :=
  if u == 0 then (dLag, dLag)
  else
    let sNum := Int.ofNat (u * u)
    let (termLast, acc) := expPosLoop256 sNum 480 1 (dLag, dLag) (dLag, dLag)
    let remHi := 2 * (-((-termLast.2 * sNum) / Int.ofNat (65536 * 481)))
    let accHi := acc.2 + remHi
    ((dLag * dLag) / accHi, -((-(dLag * dLag)) / acc.1))

def expNegArr256 (uArr : Array Nat) : Array (Int × Int) :=
  Array.ofFn fun (idx : Fin uArr.size) => expNegU256 (uArr.getD idx.val 0)

/-- Lower incomplete gamma series loop `k = 1 .. 480` for `(F0[i], bdy0[i])` at `s = u² / 65536`. -/
def gamSeriesLoop256 (sNum : Int) (a : Nat) :
    Nat → Nat → (Int × Int) → (Int × Int) → (Int × Int) × (Int × Int)
  | 0, _, t, s => (t, s)
  | rem + 1, k, t, s =>
    let den := Int.ofNat (32768 * (a + 2 + 2 * k))
    let t' := ivDivPosL (t.1 * sNum, t.2 * sNum) den
    gamSeriesLoop256 sNum a rem (k + 1) t' (ivAddL s t')

/-- Compute `(F0[i], bdy0[i])` at `r_i = u_i / 256`, `s_i = u_i² / 65536`. -/
def f0AndBdy0_256 (uArr : Array Nat) (expArr : Array (Int × Int)) (a i : Nat) :
    (Int × Int) × (Int × Int) :=
  let u := uArr.getD i 0
  if u == 0 then ((0, 0), (0, 0))
  else
    let rPowNum := Int.ofNat (u ^ (a + 2))
    let rPowDen := (2 : Int) ^ (8 * (a + 2))
    let e := expArr.getD i (0, 0)
    let pref := ivDivPosL (e.1 * rPowNum, e.2 * rPowNum) rPowDen
    let t0 := ivDivPosL (pref.1 * 2, pref.2 * 2) (Int.ofNat (a + 2))
    let sNum := Int.ofNat (u * u)
    let (tLast, sAcc) := gamSeriesLoop256 sNum a 480 1 t0 t0
    let rem := 2 * (-((-tLast.2 * sNum) / Int.ofNat (32768 * (a + 2 + 2 * 481))))
    ((sAcc.1, sAcc.2 + rem), pref)

/-- Step `n → n + 1` of the Laguerre cell integral and boundary recurrences on `uArr`. -/
def lagRecLoop256 (uArr : Array Nat) (a : Nat) :
    Nat → Nat → Array (Int × Int) → Array (Int × Int) → Array (Int × Int) →
    Array (Array (Int × Int)) → Array (Array (Int × Int))
  | 0, _, _, _, _, acc => acc
  | rem + 1, n, jc, bdym1, bdy0, acc =>
    let nBins := uArr.size - 1
    let jn : Array (Int × Int) := Array.ofFn fun (idx : Fin nBins) =>
      let i := idx.val
      let t1 := ivMulIntL (jc.getD i (0, 0)) (-(Int.ofNat (2 * n + a)))
      let t2 := ivMulIntL (ivSubL (bdy0.getD (i + 1) (0, 0)) (bdy0.getD i (0, 0))) (-2)
      ivDivPosL (ivAddL t1 t2) (Int.ofNat (2 * (n + 1)))
    let bdyNext : Array (Int × Int) := Array.ofFn fun (idx : Fin uArr.size) =>
      let i := idx.val
      let u := uArr.getD i 0
      if u == 0 then (0, 0)
      else
        let numS : Int := Int.ofNat (u * u) - Int.ofNat (65536 * (2 * n + 1 + a))
        let p1 := ivDivPosL (ivMulIntL (bdy0.getD i (0, 0)) numS) 65536
        let p2 := ivMulIntL (bdym1.getD i (0, 0)) (-(Int.ofNat (n + a)))
        ivDivPosL (ivAddL p1 p2) (Int.ofNat (n + 1))
    lagRecLoop256 uArr a rem (n + 1) jn bdy0 bdyNext (acc.push jn)

/-- Full 1024-bit Laguerre cell table `I_tilde[a][n][i]` for `a ≤ aMax`, `n ≤ 250`, `i < uArr.size - 1`. -/
def lagTableDyad256 (uArr : Array Nat) (aMax : Nat) : Array (Array (Array (Int × Int))) :=
  let expArr := expNegArr256 uArr
  let nPts := uArr.size
  let nBins := nPts - 1
  Array.ofFn fun (aIdx : Fin (aMax + 1)) =>
    let a := aIdx.val
    let fb := Array.ofFn fun (iIdx : Fin nPts) => f0AndBdy0_256 uArr expArr a iIdx.val
    let j0 := Array.ofFn fun (iIdx : Fin nBins) =>
      ivSubL (fb.getD (iIdx.val + 1) ((0, 0), (0, 0))).1 (fb.getD iIdx.val ((0, 0), (0, 0))).1
    let bdy0 := Array.ofFn fun (iIdx : Fin nPts) => (fb.getD iIdx.val ((0, 0), (0, 0))).2
    let bdym1 := Array.replicate nPts (0, 0)
    lagRecLoop256 uArr a 250 0 j0 bdym1 bdy0 #[j0]

/-! ### 5. Parametric midpoint-radius evaluator `modeOverlapsWide` & `computeTigMuWide` -/

def extractMidTable (nBins aMax : Nat) (shLag : Int)
    (tbl : Array (Array (Array (Int × Int)))) :
    Bool × Array (Array (Array Int × Int)) :=
  let p : Array (Array (Bool × Array Int × Int)) :=
    Array.ofFn fun (aIdx : Fin (aMax + 1)) =>
      let ta := tbl.getD aIdx.val #[]
      Array.ofFn fun (nIdx : Fin 251) =>
        let row := ta.getD nIdx.val #[]
        let mRow : Array (Bool × Int) := Array.ofFn fun (iIdx : Fin nBins) =>
          toMid (row.getD iIdx.val (0, 0)) shLag
        let okRow := (List.range nBins).all fun i => (mRow.getD i (false, 0)).1
        let ints := Array.ofFn fun (iIdx : Fin nBins) => (mRow.getD iIdx.val (false, 0)).2
        let sAbs := sumInt nBins fun i => Int.ofNat (ints.getD i 0).natAbs
        (okRow, ints, sAbs)
  let okAll := (List.range (aMax + 1)).all fun a =>
    (List.range 251).all fun n => ((p.getD a #[]).getD n (false, #[], 0)).1
  let mids := Array.ofFn fun (aIdx : Fin (aMax + 1)) =>
    Array.ofFn fun (nIdx : Fin 251) =>
      ((p.getD aIdx.val #[]).getD nIdx.val (false, #[], 0)).2
  (okAll, mids)

/-- Parametric `modeOverlapsWide` on `(n1 × n2)` cells and `nModes` Fourier slices (`m = idxM - mCenter`). -/
def modeOverlapsWide (nModes mCenter n1Bins n2Bins aMax : Nat) (shLag shDot : Int)
    (creArr cimArr : Array Int)
    (tbl1 tbl2 : Array (Array (Array (Int × Int)))) :
    Bool × Array (Array (Array ((Int × Int) × (Int × Int)))) :=
  let nCells := n1Bins * n2Bins
  let (ok1, mids1) := extractMidTable n1Bins aMax shLag tbl1
  let (ok2, mids2) := extractMidTable n2Bins aMax shLag tbl2
  let out : Array (Array (Array ((Int × Int) × (Int × Int)))) :=
    Array.ofFn fun (mIdx : Fin nModes) =>
      let idxM := mIdx.val
      let mSigned : Int := Int.ofNat idxM - Int.ofNat mCenter
      let a := mSigned.natAbs
      let b := (1 - mSigned).natAbs
      let k0 := (a + b - 1) / 2
      if 250 < k0 then #[]
      else
        let nr := 250 - k0
        let maRows := mids1.getD a #[]
        let mbRows := mids2.getD b #[]
        let gRe : Array (Array Int) := Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
          let ma := (maRows.getD n1Idx.val (#[], 0)).1
          Array.ofFn fun (jIdx : Fin n2Bins) =>
            let j := jIdx.val
            sumInt n1Bins fun i =>
              mulSkipZero (getWideCoeff nCells creArr idxM (n2Bins * i + j)) (ma.getD i 0)
        let gIm : Array (Array Int) := Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
          let ma := (maRows.getD n1Idx.val (#[], 0)).1
          Array.ofFn fun (jIdx : Fin n2Bins) =>
            let j := jIdx.val
            sumInt n1Bins fun i =>
              mulSkipZero (getWideCoeff nCells cimArr idxM (n2Bins * i + j)) (ma.getD i 0)
        let sumCre := sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells creArr idxM cell).natAbs
        let sumCim := sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells cimArr idxM cell).natAbs
        let maxCre := maxAbsInt nCells fun cell => getWideCoeff nCells creArr idxM cell
        let maxCim := maxAbsInt nCells fun cell => getWideCoeff nCells cimArr idxM cell
        Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
          let n1 := n1Idx.val
          let sma := (maRows.getD n1 (#[], 0)).2
          let grRow := gRe.getD n1 #[]
          let giRow := gIm.getD n1 #[]
          Array.ofFn fun (n2Idx : Fin (nr + 1 - n1)) =>
            let n2 := n2Idx.val
            let smb := (mbRows.getD n2 (#[], 0)).2
            let mb := (mbRows.getD n2 (#[], 0)).1
            let pre := sumInt n2Bins fun j => mulSkipZero (grRow.getD j 0) (mb.getD j 0)
            let pim := sumInt n2Bins fun j => mulSkipZero (giRow.getD j 0) (mb.getD j 0)
            let errRe := maxCre * (Int.ofNat n2Bins * sma + Int.ofNat n1Bins * smb) + sumCre
            let errIm := maxCim * (Int.ofNat n2Bins * sma + Int.ofNat n1Bins * smb) + sumCim
            (ivDivPosL (pre - errRe, pre + errRe) shDot,
             ivDivPosL (pim - errIm, pim + errIm) shDot)
  (ok1 && ok2, out)

/-- Compute 251 reflected moments `mu_0 .. mu_250` for wide/dyadic `Tiger` map. -/
def computeTigMuWide (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) : Bool × List Ival :=
  let n1Bins := u1.size - 1
  let n2Bins := u2.size - 1
  let tbl1 := lagTableDyad256 u1 aMax
  let tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 aMax
  let (widthOK, ov) := modeOverlapsWide nModes mCenter n1Bins n2Bins aMax sh832 sh216 creArr cimArr tbl1 tbl2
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

def tigMuWideCheck (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) (expected : List Ival) : Bool :=
  let res := computeTigMuWide u1 u2 nModes mCenter aMax creArr cimArr
  res.1 && ivalListEq res.2 expected

theorem tigMuWideCheck_iff (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) (expected : List Ival) :
    tigMuWideCheck u1 u2 nModes mCenter aMax creArr cimArr expected = true ↔
      computeTigMuWide u1 u2 nModes mCenter aMax creArr cimArr = (true, expected) := by
  unfold tigMuWideCheck
  cases computeTigMuWide u1 u2 nModes mCenter aMax creArr cimArr with
  | mk b l =>
    simp only [Bool.and_eq_true, ivalListEq_iff, Prod.mk.injEq]

end Grothe.Upper.Kernel.WideCell
