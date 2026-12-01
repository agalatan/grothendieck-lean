import Grothe.Chaos.Fourth.SharpSOSExt

/-!
# Additive `PURE_RING` syzygy extension of `SharpSOSExt` (`SharpSOSExt2`)

Mirrors `sos_gen_work/ext2_farkas_check.py` bit-for-bit without modifying `SharpSOSCheck`,
`SharpSOSFast`, `SharpSOSSound`, or `SharpSOSExt`:

1. Wraps `SharpSOSCell` into `SharpSOSCellExt2` with 4 optional `by ring` polynomial-syzygy fields
   (`syz4Ext`, `syz3W`, `syz3TailL`, `syz3TailR`), defaulting to `[]`.
2. Adds strictly upper-triangular zero-sum pairs on `SYZ4_EXT_PAIRS3` and `SYZ3_PAIRS8` inside
   `assembleQSegExt2` and `assembleTTailExt2`, scaled by `hMQ := sharpMQ c.base.knotDen / 2`.
3. Proves `evalPMatN_addSyzExt2Q` and `evalPMatN_addSyzExt2T` (pure `by ring` invariance of the
   10×10 quadratic form on `sharpVec10 F ω`), lifting `checkSharpSOSCellExt2` directly to
   `SharpBoxCertified (sharpCellBox c.base)`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open scoped Real
open Finset Filter MeasureTheory MvPolynomial

namespace Grothe.Chaos.Fourth

/-! ### Section 1: `SharpSOSCellExt2`, syzygy assembly, and fast `18×3` checkers -/

/-- Extended `SharpSOSCell` carrying the 3 remaining quartic syzygies (`syz4Ext`) and the 8 cubic
syzygies (`syz3W`, `syz3TailL`, `syz3TailR`). Defaults to `[]` for backward compatibility. -/
structure SharpSOSCellExt2 where
  base : SharpSOSCell
  syz4Ext : List Int := []
  syz3W : List (List (List Int)) := []
  syz3TailL : List (List Int) := []
  syz3TailR : List (List Int) := []

/-- The 3 remaining strictly upper-triangular quartic syzygy pairs in `ℝ¹⁰`:
`(4,9)-(7,8)`, `(5,8)-(7,9)`, `(6,7)-(8,9)`. -/
def syz4ExtPairs3 : List (Fin 10 × Fin 10 × Fin 10 × Fin 10) :=
  [(4, 9, 7, 8), (5, 8, 7, 9), (6, 7, 8, 9)]

/-- The 8 strictly upper-triangular cubic syzygy pairs in `ℝ¹⁰`:
`(2,4)-(1,7)`, `(3,4)-(1,8)`, `(1,5)-(2,7)`, `(3,5)-(2,9)`,
`(1,6)-(3,8)`, `(2,6)-(3,9)`, `(1,9)-(2,8)`, `(1,9)-(3,7)`. -/
def syz3Pairs8 : List (Fin 10 × Fin 10 × Fin 10 × Fin 10) :=
  [(2, 4, 1, 7), (3, 4, 1, 8), (1, 5, 2, 7), (3, 5, 2, 9),
   (1, 6, 3, 8), (2, 6, 3, 9), (1, 9, 2, 8), (1, 9, 3, 7)]

/-- Add the `ext2` quartic and cubic syzygy polynomials to a segment `Q` matrix. -/
def addSyzExt2Q (c : SharpSOSCellExt2) (Q : PMatN 10) (m : ℕ) : PMatN 10 :=
  let hMQ := sharpMQ c.base.knotDen / 2
  let Q1 := (List.finRange 3).foldl (fun acc idx ↦
    let sv := c.syz4Ext.getD idx.1 0
    if sv == 0 then acc
    else
      let (r1, c1, r2, c2) := syz4ExtPairs3.getD idx.1 (4, 9, 7, 8)
      addUpperRawPMN (addUpperRawPMN acc r1 c1 [hMQ * sv]) r2 c2 [-hMQ * sv]) Q
  (List.finRange 8).foldl (fun acc idx ↦
    let pm := (c.syz3W.getD idx.1 []).getD m []
    if pm.isEmpty then acc
    else
      let (r1, c1, r2, c2) := syz3Pairs8.getD idx.1 (2, 4, 1, 7)
      addUpperRawPMN (addUpperRawPMN acc r1 c1 (pScale hMQ pm)) r2 c2 (pScale (-hMQ) pm)) Q1

/-- Add the `ext2` quartic and cubic syzygy polynomials to a tail `T` matrix. -/
def addSyzExt2T (c : SharpSOSCellExt2) (T : PMatN 10) (isRight : Bool) : PMatN 10 :=
  let hMQ := sharpMQ c.base.knotDen / 2
  let T1 := (List.finRange 3).foldl (fun acc idx ↦
    let sv := c.syz4Ext.getD idx.1 0
    if sv == 0 then acc
    else
      let (r1, c1, r2, c2) := syz4ExtPairs3.getD idx.1 (4, 9, 7, 8)
      addUpperRawPMN (addUpperRawPMN acc r1 c1 [hMQ * sv]) r2 c2 [-hMQ * sv]) T
  let s3t := if isRight then c.syz3TailR else c.syz3TailL
  (List.finRange 8).foldl (fun acc idx ↦
    let pt := s3t.getD idx.1 []
    if pt.isEmpty then acc
    else
      let (r1, c1, r2, c2) := syz3Pairs8.getD idx.1 (2, 4, 1, 7)
      addUpperRawPMN (addUpperRawPMN acc r1 c1 (pScale hMQ pt)) r2 c2 (pScale (-hMQ) pt)) T1

/-- Assemble the `ext2` segment `Q` matrix (base `SharpSOSCheck` assembly + `addSyzExt2Q`). -/
def assembleQSegExt2 (cExt : SharpSOSCellExt2) (g0 : List Int)
    (gk hk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6) (m : ℕ) : PMatN 10 :=
  let c := cExt.base
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let sgn : Int := if m < c.k0Idx then -1 else 1
  let rD : List Int := [um, dm]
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
  let t0Wm := c.t0Poly.getD m []
  let scH9 := mq / (12 * D2)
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
  addSyzExt2Q cExt Q m

/-- Assemble the `ext2` tail `T` matrix (base `SharpSOSCheck` assembly + `addSyzExt2T`). -/
def assembleTTailExt2 (cExt : SharpSOSCellExt2) (g0End : Int) (isRight : Bool) : PMatN 10 :=
  let c := cExt.base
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
  addSyzExt2T cExt T isRight

private def assembleASegExt2 (c : SharpSOSCell) (gk : Vector (List Int) 3)
    (g8 h9 : Vector (List Int) 6) (m : ℕ) : PMatN 4 :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let gkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let psikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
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
  addLinProd4PMN le_rfl A (uVec4 0) (uVec4 0) xiw0W hMQ

def checkSharpSegExt2OK (cExt : SharpSOSCellExt2) (g0 : List Int)
    (gk hk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6) (m : ℕ) : Bool :=
  let seg := cExt.base.segs.getD m ⟨[], [], [], [], [], []⟩
  let A := assembleASegExt2 cExt.base gk g8 h9 m
  let RA := subGramRows (subGramRows A [1] decodeRowA0 seg.rowsA0)
    [0, 1, -1] decodeRowA1 seg.rowsA1
  let okA := checkDiagDomSeg RA seg.rBarA
  let Q := assembleQSegExt2 cExt g0 gk hk g8 h9 m
  let RQ := subGramRows (subGramRows Q [1] decodeRowQ0 seg.rowsQ0)
    [0, 1, -1] decodeRowQ1 seg.rowsQ1
  okA && checkDiagDomSeg RQ seg.rBarQ

def checkSharpSegExt2FastOK (cExt : SharpSOSCellExt2) (g0 : List Int)
    (gk hk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6) (m : ℕ) : Bool :=
  let seg := cExt.base.segs.getD m ⟨[], [], [], [], [], []⟩
  let A := assembleASegExt2 cExt.base gk g8 h9 m
  let RA := subGramRows (subGramRows A [1] decodeRowA0 seg.rowsA0)
    [0, 1, -1] decodeRowA1 seg.rowsA1
  let okA := checkDiagDomSegFast RA seg.rBarA
  let Q := assembleQSegExt2 cExt g0 gk hk g8 h9 m
  let RQ := subGramRows (subGramRows Q [1] decodeRowQ0 seg.rowsQ0)
    [0, 1, -1] decodeRowQ1 seg.rowsQ1
  okA && checkDiagDomSegFast RQ seg.rBarQ

lemma checkSharpSegExt2OK_of_fast {cExt : SharpSOSCellExt2} {g0 : List Int}
    {gk hk : Vector (List Int) 3} {g8 h9 : Vector (List Int) 6} {m : ℕ}
    (h : checkSharpSegExt2FastOK cExt g0 gk hk g8 h9 m = true) :
    checkSharpSegExt2OK cExt g0 gk hk g8 h9 m = true := by
  unfold checkSharpSegExt2FastOK at h
  unfold checkSharpSegExt2OK
  dsimp only at h ⊢
  rw [Bool.and_eq_true] at h ⊢
  exact ⟨checkDiagDomSeg_of_fast h.1, checkDiagDomSeg_of_fast h.2⟩

def checkSharpTailExt2OK (cExt : SharpSOSCellExt2) (g0End : Int) (isRight : Bool) : Bool :=
  let tCert := if isRight then cExt.base.tailR else cExt.base.tailL
  let T := assembleTTailExt2 cExt g0End isRight
  let RT := subGramRows (subGramRows T [1] decodeRowT0 tCert.rowsT0)
    [0, 1] decodeRowT1 tCert.rowsT1
  checkDiagDomTail RT tCert.rBarT

def checkSharpTailExt2FastOK (cExt : SharpSOSCellExt2) (g0End : Int) (isRight : Bool) : Bool :=
  let tCert := if isRight then cExt.base.tailR else cExt.base.tailL
  let T := assembleTTailExt2 cExt g0End isRight
  let RT := subGramRows (subGramRows T [1] decodeRowT0 tCert.rowsT0)
    [0, 1] decodeRowT1 tCert.rowsT1
  checkDiagDomTailFast RT tCert.rBarT

lemma checkSharpTailExt2OK_of_fast {cExt : SharpSOSCellExt2} {g0End : Int} {isRight : Bool}
    (h : checkSharpTailExt2FastOK cExt g0End isRight = true) :
    checkSharpTailExt2OK cExt g0End isRight = true := by
  unfold checkSharpTailExt2FastOK at h
  unfold checkSharpTailExt2OK
  exact checkDiagDomTail_of_fast h

def checkSharpSOSCellExt2 (cExt : SharpSOSCellExt2) : Bool :=
  let c := cExt.base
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
  (List.range K).all (fun m ↦ checkSharpSegExt2OK cExt g0 gk hk g8 h9 m) &&
  checkSharpTailExt2OK cExt (g0.getD 0 0) false &&
  checkSharpTailExt2OK cExt (g0.getD K 0) true &&
  checkCellFarkasExtOK c

def checkSharpSOSCellExt2Fast (cExt : SharpSOSCellExt2) : Bool :=
  let c := cExt.base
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
  (List.range K).all (fun m ↦ checkSharpSegExt2FastOK cExt g0 gk hk g8 h9 m) &&
  checkSharpTailExt2FastOK cExt (g0.getD 0 0) false &&
  checkSharpTailExt2FastOK cExt (g0.getD K 0) true &&
  checkCellFarkasExtOK c

def checkSharpSegRangeExt2FastOK (cExt : SharpSOSCellExt2) (lo cnt : ℕ) : Bool :=
  let c := cExt.base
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
  (List.range cnt).all fun d ↦ checkSharpSegExt2FastOK cExt g0 gk hk g8 h9 (lo + d)

def checkSharpNonSegsExt2FastOK (cExt : SharpSOSCellExt2) : Bool :=
  let c := cExt.base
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
  checkSharpTailExt2FastOK cExt (g0.getD 0 0) false &&
  checkSharpTailExt2FastOK cExt (g0.getD K 0) true &&
  checkCellFarkasExtOK c

theorem checkSharpSOSCellExt2_of_fast (cExt : SharpSOSCellExt2)
    (h : checkSharpSOSCellExt2Fast cExt = true) :
    checkSharpSOSCellExt2 cExt = true := by
  unfold checkSharpSOSCellExt2Fast at h
  unfold checkSharpSOSCellExt2
  dsimp only at h ⊢
  simp only [Bool.and_eq_true, List.all_eq_true] at h ⊢
  refine ⟨⟨⟨⟨h.1.1.1.1, fun m hm ↦ checkSharpSegExt2OK_of_fast (h.1.1.1.2 m hm)⟩,
    checkSharpTailExt2OK_of_fast h.1.1.2⟩,
    checkSharpTailExt2OK_of_fast h.1.2⟩,
    h.2⟩

theorem checkSharpSOSCellExt2_of_batches54 (cExt : SharpSOSCellExt2)
    (hlen : cExt.base.knots.length = 55)
    (h0 : checkSharpSegRangeExt2FastOK cExt 0 9 = true)
    (h1 : checkSharpSegRangeExt2FastOK cExt 9 9 = true)
    (h2 : checkSharpSegRangeExt2FastOK cExt 18 9 = true)
    (h3 : checkSharpSegRangeExt2FastOK cExt 27 9 = true)
    (h4 : checkSharpSegRangeExt2FastOK cExt 36 9 = true)
    (h5 : checkSharpSegRangeExt2FastOK cExt 45 9 = true)
    (hrest : checkSharpNonSegsExt2FastOK cExt = true) :
    checkSharpSOSCellExt2 cExt = true := by
  suffices hfast : checkSharpSOSCellExt2Fast cExt = true from
    checkSharpSOSCellExt2_of_fast cExt hfast
  unfold checkSharpSegRangeExt2FastOK at h0 h1 h2 h3 h4 h5
  unfold checkSharpNonSegsExt2FastOK at hrest
  unfold checkSharpSOSCellExt2Fast
  dsimp only at h0 h1 h2 h3 h4 h5 hrest ⊢
  simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range] at h0 h1 h2 h3 h4 h5 hrest ⊢
  refine ⟨⟨⟨⟨hrest.1.1.1, fun m hm ↦ ?_⟩, hrest.1.1.2⟩, hrest.1.2⟩, hrest.2⟩
  have hm54 : m < 54 := by omega
  by_cases b0 : m < 9
  · simpa using h0 m b0
  · by_cases b1 : m < 18
    · have hd : m - 9 < 9 := by omega
      have heq : 9 + (m - 9) = m := by omega
      simpa [heq] using h1 (m - 9) hd
    · by_cases b2 : m < 27
      · have hd : m - 18 < 9 := by omega
        have heq : 18 + (m - 18) = m := by omega
        simpa [heq] using h2 (m - 18) hd
      · by_cases b3 : m < 36
        · have hd : m - 27 < 9 := by omega
          have heq : 27 + (m - 27) = m := by omega
          simpa [heq] using h3 (m - 27) hd
        · by_cases b4 : m < 45
          · have hd : m - 36 < 9 := by omega
            have heq : 36 + (m - 36) = m := by omega
            simpa [heq] using h4 (m - 36) hd
          · have hd : m - 45 < 9 := by omega
            have heq : 45 + (m - 45) = m := by omega
            simpa [heq] using h5 (m - 45) hd

theorem checkSharpSOSCellExt2_of_batches18x3 (cExt : SharpSOSCellExt2)
    (hlen : cExt.base.knots.length = 55)
    (h0 : checkSharpSegRangeExt2FastOK cExt 0 3 = true)
    (h1 : checkSharpSegRangeExt2FastOK cExt 3 3 = true)
    (h2 : checkSharpSegRangeExt2FastOK cExt 6 3 = true)
    (h3 : checkSharpSegRangeExt2FastOK cExt 9 3 = true)
    (h4 : checkSharpSegRangeExt2FastOK cExt 12 3 = true)
    (h5 : checkSharpSegRangeExt2FastOK cExt 15 3 = true)
    (h6 : checkSharpSegRangeExt2FastOK cExt 18 3 = true)
    (h7 : checkSharpSegRangeExt2FastOK cExt 21 3 = true)
    (h8 : checkSharpSegRangeExt2FastOK cExt 24 3 = true)
    (h9 : checkSharpSegRangeExt2FastOK cExt 27 3 = true)
    (h10 : checkSharpSegRangeExt2FastOK cExt 30 3 = true)
    (h11 : checkSharpSegRangeExt2FastOK cExt 33 3 = true)
    (h12 : checkSharpSegRangeExt2FastOK cExt 36 3 = true)
    (h13 : checkSharpSegRangeExt2FastOK cExt 39 3 = true)
    (h14 : checkSharpSegRangeExt2FastOK cExt 42 3 = true)
    (h15 : checkSharpSegRangeExt2FastOK cExt 45 3 = true)
    (h16 : checkSharpSegRangeExt2FastOK cExt 48 3 = true)
    (h17 : checkSharpSegRangeExt2FastOK cExt 51 3 = true)
    (hrest : checkSharpNonSegsExt2FastOK cExt = true) :
    checkSharpSOSCellExt2 cExt = true := by
  have hb9 (lo : ℕ)
      (ha : checkSharpSegRangeExt2FastOK cExt lo 3 = true)
      (hb : checkSharpSegRangeExt2FastOK cExt (lo + 3) 3 = true)
      (hc : checkSharpSegRangeExt2FastOK cExt (lo + 6) 3 = true) :
      checkSharpSegRangeExt2FastOK cExt lo 9 = true := by
    unfold checkSharpSegRangeExt2FastOK at ha hb hc ⊢
    dsimp only at ha hb hc ⊢
    simp only [List.all_eq_true, List.mem_range] at ha hb hc ⊢
    intro d hd
    by_cases d3 : d < 3
    · exact ha d d3
    · by_cases d6 : d < 6
      · have hsub : d - 3 < 3 := by omega
        have heq : lo + 3 + (d - 3) = lo + d := by omega
        simpa [heq] using hb (d - 3) hsub
      · have hsub : d - 6 < 3 := by omega
        have heq : lo + 6 + (d - 6) = lo + d := by omega
        simpa [heq] using hc (d - 6) hsub
  exact checkSharpSOSCellExt2_of_batches54 cExt hlen
    (hb9 0 h0 h1 h2) (hb9 9 h3 h4 h5) (hb9 18 h6 h7 h8)
    (hb9 27 h9 h10 h11) (hb9 36 h12 h13 h14) (hb9 45 h15 h16 h17) hrest

noncomputable section

private lemma evalPMatN_addSyzPair (M : PMatN 10) (r1 c1 r2 c2 : Fin 10)
    (h1 : r1 < c1) (h2 : r2 < c2) (p q : List Int)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) (t : ℝ)
    (heq_v : sharpVec10 F ω r1 * sharpVec10 F ω c1 = sharpVec10 F ω r2 * sharpVec10 F ω c2)
    (heq_p : evalInt q t = -evalInt p t) :
    evalPMatN (addUpperRawPMN (addUpperRawPMN M r1 c1 p) r2 c2 q) (sharpVec10 F ω) t
      = evalPMatN M (sharpVec10 F ω) t := by
  have hne1 : r1 ≠ c1 := ne_of_lt h1
  have hne2 : r2 ≠ c2 := ne_of_lt h2
  rw [evalPMatN_addUpperRaw, evalPMatN_addUpperRaw]
  simp only [hne1, hne2, ↓reduceIte, heq_p]
  have hterm : 2 * evalInt p t * sharpVec10 F ω r1 * sharpVec10 F ω c1
      = 2 * evalInt p t * sharpVec10 F ω r2 * sharpVec10 F ω c2 := by
    rw [mul_assoc (2 * evalInt p t), heq_v, ← mul_assoc]
  rw [hterm]
  ring

private lemma syz4ExtPairs3_valid (idx : Fin 3)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) :
    let (r1, c1, r2, c2) := syz4ExtPairs3.getD idx.1 (4, 9, 7, 8)
    r1 < c1 ∧ r2 < c2 ∧
      sharpVec10 F ω r1 * sharpVec10 F ω c1 = sharpVec10 F ω r2 * sharpVec10 F ω c2 := by
  fin_cases idx <;>
    (simp only [syz4ExtPairs3, List.getD_eq_getElem?_getD, List.getElem?_cons_zero,
       List.getElem?_cons_succ, Option.getD_some, sharpVec10];
     exact ⟨by decide, by decide, by ring⟩)

private lemma syz3Pairs8_valid (idx : Fin 8)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) :
    let (r1, c1, r2, c2) := syz3Pairs8.getD idx.1 (2, 4, 1, 7)
    r1 < c1 ∧ r2 < c2 ∧
      sharpVec10 F ω r1 * sharpVec10 F ω c1 = sharpVec10 F ω r2 * sharpVec10 F ω c2 := by
  fin_cases idx <;>
    (simp only [syz3Pairs8, List.getD_eq_getElem?_getD, List.getElem?_cons_zero,
       List.getElem?_cons_succ, Option.getD_some, sharpVec10];
     exact ⟨by decide, by decide, by ring⟩)

private lemma foldl_evalPMatN_inv {α : Type*} (step : PMatN 10 → α → PMatN 10)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) (t : ℝ)
    (hstep : ∀ M a, evalPMatN (step M a) (sharpVec10 F ω) t = evalPMatN M (sharpVec10 F ω) t) :
    ∀ (L : List α) (M : PMatN 10),
      evalPMatN (L.foldl step M) (sharpVec10 F ω) t = evalPMatN M (sharpVec10 F ω) t
  | [], M => rfl
  | a :: tl, M => by simp only [List.foldl_cons, foldl_evalPMatN_inv step F ω t hstep tl, hstep]

/-- Pointwise invariance of the 10×10 quadratic form under `addSyzExt2Q` (`by ring`). -/
lemma evalPMatN_addSyzExt2Q (c : SharpSOSCellExt2) (Q : PMatN 10) (m : ℕ)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) (w : ℝ) :
    evalPMatN (addSyzExt2Q c Q m) (sharpVec10 F ω) w = evalPMatN Q (sharpVec10 F ω) w := by
  unfold addSyzExt2Q
  dsimp only
  set hMQ := sharpMQ c.base.knotDen / 2
  rw [foldl_evalPMatN_inv _ F ω w (fun acc idx ↦ by
    split_ifs
    · rfl
    · have hv := syz3Pairs8_valid idx F ω
      dsimp only at hv
      refine evalPMatN_addSyzPair acc _ _ _ _ hv.1 hv.2.1 _ _ F ω w hv.2.2 ?_
      simp only [evalInt_scale, Int.cast_neg]; ring)]
  exact foldl_evalPMatN_inv _ F ω w (fun acc idx ↦ by
    split_ifs
    · rfl
    · have hv := syz4ExtPairs3_valid idx F ω
      dsimp only at hv
      refine evalPMatN_addSyzPair acc _ _ _ _ hv.1 hv.2.1 _ _ F ω w hv.2.2 ?_
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]; push_cast; ring) _ Q

/-- Pointwise invariance of the 10×10 quadratic form under `addSyzExt2T` (`by ring`). -/
lemma evalPMatN_addSyzExt2T (c : SharpSOSCellExt2) (T : PMatN 10) (isRight : Bool)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) (y : ℝ) :
    evalPMatN (addSyzExt2T c T isRight) (sharpVec10 F ω) y = evalPMatN T (sharpVec10 F ω) y := by
  unfold addSyzExt2T
  dsimp only
  set hMQ := sharpMQ c.base.knotDen / 2
  set s3t := if isRight then c.syz3TailR else c.syz3TailL
  rw [foldl_evalPMatN_inv _ F ω y (fun acc idx ↦ by
    split_ifs
    · rfl
    · have hv := syz3Pairs8_valid idx F ω
      dsimp only at hv
      refine evalPMatN_addSyzPair acc _ _ _ _ hv.1 hv.2.1 _ _ F ω y hv.2.2 ?_
      simp only [evalInt_scale, Int.cast_neg]; ring)]
  exact foldl_evalPMatN_inv _ F ω y (fun acc idx ↦ by
    split_ifs
    · rfl
    · have hv := syz4ExtPairs3_valid idx F ω
      dsimp only at hv
      refine evalPMatN_addSyzPair acc _ _ _ _ hv.1 hv.2.1 _ _ F ω y hv.2.2 ?_
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]; push_cast; ring) _ T

/-! ### Section 2: Shared pointwise/bracket/Farkas helpers (private in `SharpSOSSound`) -/

private lemma vec_get_ofFn {α : Type*} {N : ℕ} (f : Fin N → α) (i : Fin N) :
    (Vector.ofFn f).get i = f i := by
  simp [Vector.get, Fin.cast]


private lemma getD_eq_of_lt_sharp {α : Type*} (l : List α) {k : ℕ} (hk : k < l.length)
    (d₁ d₂ : α) : l.getD k d₁ = l.getD k d₂ := by
  rw [List.getD_eq_getElem _ _ hk, List.getD_eq_getElem _ _ hk]


set_option allowUnsafeReducibility true in
attribute [local irreducible] zeroPMatN addUpperRawPMN addSymEntryPMN addLinProd4PMN
  subRank1Outer subGramRows checkDiagDomSeg checkDiagDomTail fullLineGlue
  buildG0Knots buildCubPrimKnots buildH9Knots

private lemma int_ediv_cast_eq {a b k : Int} (hb : b ≠ 0) (heq : a = k * b) :
    ((a / b : Int) : ℝ) = (a : ℝ) / (b : ℝ) := by
  have hbR : (b : ℝ) ≠ 0 := by exact_mod_cast hb
  rw [heq, Int.mul_ediv_cancel k hb]
  push_cast
  field_simp [hbR]

section sharp_div_identities

variable {D : Int} (hD : 0 < D) (hmod : D % 20 = 0)
include hD hmod

omit hD in
private lemma sharpMQ_div_two : ((sharpMQ D / 2 : Int) : ℝ) = (sharpMQ D : ℝ) / 2 := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  exact int_ediv_cast_eq (k := 96000000 * q ^ 6) (by decide) (by unfold sharpMQ; rw [h20]; ring)

omit hmod in
private lemma sharpMQ_div_D : ((sharpMQ D / D : Int) : ℝ) = (sharpMQ D : ℝ) / (D : ℝ) :=
  int_ediv_cast_eq (k := 3 * D ^ 5) hD.ne' (by unfold sharpMQ; ring)

private lemma sharpMQ_div_two_D :
    ((sharpMQ D / (2 * D) : Int) : ℝ) = (sharpMQ D : ℝ) / (2 * (D : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  refine (int_ediv_cast_eq (k := 4800000 * q ^ 5) (by omega) ?_).trans (by push_cast; rfl)
  unfold sharpMQ; rw [h20]; ring

omit hmod in
private lemma sharpMQ_div_D2 :
    ((sharpMQ D / (D * D) : Int) : ℝ) = (sharpMQ D : ℝ) / ((D : ℝ) ^ 2) := by
  refine (int_ediv_cast_eq (k := 3 * D ^ 4) (mul_pos hD hD).ne' ?_).trans
    (by push_cast; rw [sq])
  unfold sharpMQ; ring

private lemma sharpMQ_div_two_D2 :
    ((sharpMQ D / (2 * (D * D)) : Int) : ℝ) = (sharpMQ D : ℝ) / (2 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 2 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 240000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold sharpMQ; rw [h20]; ring

omit hmod in
private lemma sharpMQ_div_D3 :
    ((sharpMQ D / ((D * D) * D) : Int) : ℝ) = (sharpMQ D : ℝ) / ((D : ℝ) ^ 3) := by
  have hpos : (0 : Int) < (D * D) * D := mul_pos (mul_pos hD hD) hD
  refine (int_ediv_cast_eq (k := 3 * D ^ 3) hpos.ne' ?_).trans
    (by push_cast; congr 1; ring)
  unfold sharpMQ; ring

omit hmod in
private lemma sharpMQ_div_D4 :
    ((sharpMQ D / ((D * D) * (D * D)) : Int) : ℝ) = (sharpMQ D : ℝ) / ((D : ℝ) ^ 4) := by
  have hpos : (0 : Int) < (D * D) * (D * D) := mul_pos (mul_pos hD hD) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 3 * D ^ 2) hpos.ne' ?_).trans
    (by push_cast; congr 1; ring)
  unfold sharpMQ; ring

private lemma sharpMQ_div_15_D2 :
    ((sharpMQ D / (15 * (D * D)) : Int) : ℝ) = (sharpMQ D : ℝ) / (15 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 15 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 32000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold sharpMQ; rw [h20]; ring

private lemma sharpMQ_div_24_D :
    ((sharpMQ D / (24 * D) : Int) : ℝ) = (sharpMQ D : ℝ) / (24 * (D : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  refine (int_ediv_cast_eq (k := 400000 * q ^ 5) (by omega) ?_).trans (by push_cast; rfl)
  unfold sharpMQ; rw [h20]; ring

private lemma sharpMQ_div_12_D :
    ((sharpMQ D / (12 * D) : Int) : ℝ) = (sharpMQ D : ℝ) / (12 * (D : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  refine (int_ediv_cast_eq (k := 800000 * q ^ 5) (by omega) ?_).trans (by push_cast; rfl)
  unfold sharpMQ; rw [h20]; ring

private lemma sharpMQ_div_12_D2 :
    ((sharpMQ D / (12 * (D * D)) : Int) : ℝ) = (sharpMQ D : ℝ) / (12 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 12 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 40000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold sharpMQ; rw [h20]; ring

private lemma sharpMQ_div_6_D2 :
    ((sharpMQ D / (6 * (D * D)) : Int) : ℝ) = (sharpMQ D : ℝ) / (6 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 6 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 80000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold sharpMQ; rw [h20]; ring

private lemma sharpMQ_div_3_D2 :
    ((sharpMQ D / (3 * (D * D)) : Int) : ℝ) = (sharpMQ D : ℝ) / (3 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 3 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 160000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold sharpMQ; rw [h20]; ring

omit hD in
private lemma sharpMQ_div_two_om :
    (((sharpMQ D / sharpOmScale) / 2 : Int) : ℝ)
      = (sharpMQ D : ℝ) / (2 * (sharpOmScale : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have h1 : sharpMQ D / sharpOmScale = 192 * q ^ 6 := by
    have heq : sharpMQ D = (192 * q ^ 6) * sharpOmScale := by
      unfold sharpMQ sharpOmScale; rw [h20]; ring
    rw [heq, Int.mul_ediv_cancel _ (by decide)]
  have h2 : (192 * q ^ 6 : Int) / 2 = 96 * q ^ 6 := by
    rw [show (192 * q ^ 6 : Int) = (96 * q ^ 6) * 2 by ring, Int.mul_ediv_cancel _ (by decide)]
  rw [h1, h2]
  have hR : (sharpMQ D : ℝ) = (96 * (q : ℝ) ^ 6) * (2 * (sharpOmScale : ℝ)) := by
    have h20R : (D : ℝ) = 20 * (q : ℝ) := by exact_mod_cast h20
    unfold sharpMQ sharpOmScale
    push_cast
    rw [h20R]; ring
  rw [hR]
  push_cast
  have hom_ne : (sharpOmScale : ℝ) ≠ 0 := by unfold sharpOmScale; norm_num
  field_simp [hom_ne]

end sharp_div_identities

private lemma quadEig6_div_two (q : Fin 6) :
    ((quadEig6 q / 2 : Int) : ℝ) = (quadEig6 q : ℝ) / 2 := by
  fin_cases q <;> norm_num [quadEig6]

private lemma evalInt_pLinW (v0 v1 : Int) (w : ℝ) :
    evalInt (pLinW v0 v1) w = (v0 : ℝ) + ((v1 : ℝ) - (v0 : ℝ)) * w := by
  simp [pLinW, evalInt]; ring

private lemma evalInt_pLinW_nonneg {v0 v1 : Int} (hv0 : 0 ≤ v0) (hv1 : 0 ≤ v1)
    {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 ≤ evalInt (pLinW v0 v1) w := by
  rw [evalInt_pLinW]
  have h0 : (0 : ℝ) ≤ (v0 : ℝ) := by exact_mod_cast hv0
  have h1 : (0 : ℝ) ≤ (v1 : ℝ) := by exact_mod_cast hv1
  have heq : (v0 : ℝ) + ((v1 : ℝ) - (v0 : ℝ)) * w = (1 - w) * (v0 : ℝ) + w * (v1 : ℝ) := by ring
  rw [heq]
  exact add_nonneg (mul_nonneg (sub_nonneg.2 hw1) h0) (mul_nonneg hw0 h1)

private lemma getD_zero_nonneg_of_neg_one (l : List Int) (k : ℕ)
    (h : 0 ≤ l.getD k (-1)) : 0 ≤ l.getD k 0 := by
  by_cases hk : k < l.length
  · rwa [getD_eq_of_lt_sharp l hk 0 (-1)]
  · rw [List.getD_eq_default _ _ (not_lt.1 hk)]


private lemma dot4_e0_vec10 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) :
    (e0Vec4.get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
      + (e0Vec4.get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
      + (e0Vec4.get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
      + (e0Vec4.get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩ = 1 := by
  rw [show e0Vec4.get 0 = 1 from rfl, show e0Vec4.get 1 = 0 from rfl,
    show e0Vec4.get 2 = 0 from rfl, show e0Vec4.get 3 = 0 from rfl]
  simp [sharpVec10]

private lemma dot4_u_vec10 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (k : Fin 3) (ω : Fin d → ℝ) :
    ((uVec4 k).get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
      + ((uVec4 k).get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
      + ((uVec4 k).get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
      + ((uVec4 k).get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩
      = eval ω (uPoly3 F k) := by
  rcases k with ⟨_ | _ | _ | k, hk⟩
  · rw [show (uVec4 ⟨0, hk⟩).get 0 = 0 from rfl, show (uVec4 ⟨0, hk⟩).get 1 = 3 from rfl,
      show (uVec4 ⟨0, hk⟩).get 2 = 3 from rfl, show (uVec4 ⟨0, hk⟩).get 3 = 1 from rfl]
    simp only [uPoly3, sharpVec10, u1Poly_eq hunit, map_add, map_mul, map_ofNat]
    push_cast; ring
  · rw [show (uVec4 ⟨1, hk⟩).get 0 = 0 from rfl, show (uVec4 ⟨1, hk⟩).get 1 = 2 from rfl,
      show (uVec4 ⟨1, hk⟩).get 2 = 1 from rfl, show (uVec4 ⟨1, hk⟩).get 3 = 0 from rfl]
    simp only [uPoly3, sharpVec10, u2Poly_eq hunit, map_add, map_mul, map_ofNat]
    push_cast; ring
  · rw [show (uVec4 ⟨2, hk⟩).get 0 = 0 from rfl, show (uVec4 ⟨2, hk⟩).get 1 = 1 from rfl,
      show (uVec4 ⟨2, hk⟩).get 2 = 0 from rfl, show (uVec4 ⟨2, hk⟩).get 3 = 0 from rfl]
    simp only [uPoly3, sharpVec10, u3Poly_eq hunit]
    push_cast; ring
  · omega

private lemma dot4_tau_vec10 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (k : Fin 3) (ω : Fin d → ℝ) :
    ((tauVec4 k).get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
      + ((tauVec4 k).get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
      + ((tauVec4 k).get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
      + ((tauVec4 k).get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩
      = eval ω (tauPoly3 F k) := by
  have hu := dot4_u_vec10 hunit k ω
  rcases k with ⟨_ | _ | _ | k, hk⟩
  · rw [show (uVec4 ⟨0, hk⟩).get 0 = 0 from rfl, show (uVec4 ⟨0, hk⟩).get 1 = 3 from rfl,
      show (uVec4 ⟨0, hk⟩).get 2 = 3 from rfl, show (uVec4 ⟨0, hk⟩).get 3 = 1 from rfl] at hu
    rw [show (tauVec4 ⟨0, hk⟩).get 0 = 1 from rfl, show (tauVec4 ⟨0, hk⟩).get 1 = 3 from rfl,
      show (tauVec4 ⟨0, hk⟩).get 2 = 3 from rfl, show (tauVec4 ⟨0, hk⟩).get 3 = 1 from rfl]
    simp only [tauPoly3, uPoly3, u1Poly, sharpVec10, map_sub, map_one] at hu ⊢
    push_cast at hu ⊢; linarith
  · rw [show (uVec4 ⟨1, hk⟩).get 0 = 0 from rfl, show (uVec4 ⟨1, hk⟩).get 1 = 2 from rfl,
      show (uVec4 ⟨1, hk⟩).get 2 = 1 from rfl, show (uVec4 ⟨1, hk⟩).get 3 = 0 from rfl] at hu
    rw [show (tauVec4 ⟨1, hk⟩).get 0 = 1 from rfl, show (tauVec4 ⟨1, hk⟩).get 1 = 2 from rfl,
      show (tauVec4 ⟨1, hk⟩).get 2 = 1 from rfl, show (tauVec4 ⟨1, hk⟩).get 3 = 0 from rfl]
    simp only [tauPoly3, uPoly3, u2Poly, sharpVec10, map_sub, map_one] at hu ⊢
    push_cast at hu ⊢; linarith
  · rw [show (uVec4 ⟨2, hk⟩).get 0 = 0 from rfl, show (uVec4 ⟨2, hk⟩).get 1 = 1 from rfl,
      show (uVec4 ⟨2, hk⟩).get 2 = 0 from rfl, show (uVec4 ⟨2, hk⟩).get 3 = 0 from rfl] at hu
    rw [show (tauVec4 ⟨2, hk⟩).get 0 = 1 from rfl, show (tauVec4 ⟨2, hk⟩).get 1 = 1 from rfl,
      show (tauVec4 ⟨2, hk⟩).get 2 = 0 from rfl, show (tauVec4 ⟨2, hk⟩).get 3 = 0 from rfl]
    simp only [tauPoly3, uPoly3, u3Poly, sharpVec10, map_sub, map_one] at hu ⊢
    push_cast at hu ⊢; linarith
  · omega

private lemma dot4_u0_vec4 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (i : Fin d) (ω : Fin d → ℝ) :
    ((uVec4 0).get 0 : ℝ) * sharpVec4 F i ω ⟨0, by omega⟩
      + ((uVec4 0).get 1 : ℝ) * sharpVec4 F i ω ⟨1, by omega⟩
      + ((uVec4 0).get 2 : ℝ) * sharpVec4 F i ω ⟨2, by omega⟩
      + ((uVec4 0).get 3 : ℝ) * sharpVec4 F i ω ⟨3, by omega⟩
      = eval ω (pderiv i (u1Poly F)) := by
  rw [u1Poly_eq hunit, show (uVec4 0).get 0 = 0 from rfl, show (uVec4 0).get 1 = 3 from rfl,
    show (uVec4 0).get 2 = 3 from rfl, show (uVec4 0).get 3 = 1 from rfl]
  have h3 : (3 : MvPolynomial (Fin d) ℝ) = C 3 := rfl
  simp only [sharpVec4, h3, map_add, pderiv_C_mul, map_mul, eval_C]
  push_cast; ring

private lemma dot4_u1_vec4 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (i : Fin d) (ω : Fin d → ℝ) :
    ((uVec4 1).get 0 : ℝ) * sharpVec4 F i ω ⟨0, by omega⟩
      + ((uVec4 1).get 1 : ℝ) * sharpVec4 F i ω ⟨1, by omega⟩
      + ((uVec4 1).get 2 : ℝ) * sharpVec4 F i ω ⟨2, by omega⟩
      + ((uVec4 1).get 3 : ℝ) * sharpVec4 F i ω ⟨3, by omega⟩
      = eval ω (pderiv i (u2Poly F)) := by
  rw [u2Poly_eq hunit, show (uVec4 1).get 0 = 0 from rfl, show (uVec4 1).get 1 = 2 from rfl,
    show (uVec4 1).get 2 = 1 from rfl, show (uVec4 1).get 3 = 0 from rfl]
  have h2 : (2 : MvPolynomial (Fin d) ℝ) = C 2 := rfl
  simp only [sharpVec4, h2, map_add, pderiv_C_mul, map_mul, eval_C]
  push_cast; ring

private lemma eval_buildGlobalBase10 (c : SharpSOSCell)
    (hD : 0 < (c.knotDen : Int)) (hmod : (c.knotDen : Int) % 20 = 0)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (rD : List Int) (sgn : Int) (ω : Fin d → ℝ) (t : ℝ)
    (hrD : evalInt rD t = (c.knotDen : ℝ) * eval ω F) :
    evalPMatN (buildGlobalBase10 c rD sgn) (sharpVec10 F ω) t
      = (sharpMQ c.knotDen : ℝ) * (sharpParamScale : ℝ)
          * (eval ω (sharpBasePolyNoMw c F) - (sgn : ℝ) * eval ω F) := by
  set D : Int := (c.knotDen : Int)
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_ne : (sharpParamScale : ℝ) ≠ 0 := by unfold sharpParamScale; norm_num
  have hrD_cast : evalInt rD t = (D : ℝ) * eval ω F := by simpa [D] using hrD
  unfold buildGlobalBase10
  simp only [evalPMatN_addUpperRaw, evalPMatN_zero, ↓reduceIte,
    show (1 : Fin 10) ≠ 2 by decide, show (1 : Fin 10) ≠ 3 by decide,
    show (2 : Fin 10) ≠ 3 by decide, show (4 : Fin 10) ≠ 5 by decide,
    show (4 : Fin 10) ≠ 6 by decide, show (5 : Fin 10) ≠ 6 by decide,
    show (1 : Fin 10) ≠ 4 by decide, show (0 : Fin 10) ≠ 1 by decide,
    show (0 : Fin 10) ≠ 2 by decide, show (0 : Fin 10) ≠ 3 by decide,
    evalInt_scale, evalInt_mul, evalInt_cons, evalInt_nil, mul_zero, add_zero]
  change _ = (sharpMQ D : ℝ) * (sharpParamScale : ℝ)
      * (eval ω (sharpBasePolyNoMw c F) - (sgn : ℝ) * eval ω F)
  rw [hrD_cast]
  have hd_hMQ := sharpMQ_div_two hmod
  have hd_D := sharpMQ_div_D hD
  have hd_2D := sharpMQ_div_two_D hD hmod
  have hd_D2 := sharpMQ_div_D2 hD
  have hd_2D2 := sharpMQ_div_two_D2 hD hmod
  have hd_D3 := sharpMQ_div_D3 hD
  have hd_D4 := sharpMQ_div_D4 hD
  have hd_D6 : (3 : ℝ) * (D : ℝ) ^ 6 = (sharpMQ D : ℝ) := by
    unfold sharpMQ; push_cast; ring
  have hbase : (sharpParamScale : ℝ) * eval ω (sharpBasePolyNoMw c F)
      = (c.c0 : ℝ)
        + (c.x1 : ℝ) * eval ω F
        + (c.b2 : ℝ) * ((eval ω F) ^ 2 - 1)
        + ((c.k3P : ℝ) - (c.k3M : ℝ)) * (eval ω F) ^ 3
        - (c.c4 : ℝ) * ((eval ω F) ^ 4 - 3)
        + (c.mr6 : ℝ) * ((eval ω F) ^ 6 - 15)
        + (c.lst1 : ℝ) * (3 * (eval ω F) ^ 2 - (eval ω F) ^ 4
            + 3 * (eval ω F) ^ 2 * (3 * eval ω (J2 (gaussE d) F)
                + 3 * eval ω (J4c (gaussE d) F) + eval ω (J6 (gaussE d) F)))
        + (c.ru2 : ℝ) * ((eval ω F) ^ 2
            * (2 * eval ω (J2 (gaussE d) F) + eval ω (J4c (gaussE d) F)))
        + (c.ru3 : ℝ) * ((eval ω F) ^ 2 * eval ω (J2 (gaussE d) F))
        + (c.xj1 : ℝ) * (eval ω F * eval ω (J2 (gaussE d) F))
        + (c.xj3 : ℝ) * (eval ω F * eval ω (J6 (gaussE d) F))
        + (c.xj2Id : ℝ) * ((eval ω F) ^ 3 - 6 * (eval ω F * eval ω (J4c (gaussE d) F)))
        + (c.mj.getD 0 0 : ℝ) * (eval ω (J2 (gaussE d) F)) ^ 2
        + 2 * (c.mj.getD 1 0 : ℝ) * (eval ω (J2 (gaussE d) F) * eval ω (J4c (gaussE d) F))
        + (c.mj.getD 2 0 : ℝ) * (eval ω (J4c (gaussE d) F)) ^ 2
        + 2 * (c.mj.getD 3 0 : ℝ) * (eval ω (J2 (gaussE d) F) * eval ω (J6 (gaussE d) F))
        + 2 * (c.mj.getD 4 0 : ℝ) * (eval ω (J4c (gaussE d) F) * eval ω (J6 (gaussE d) F))
        + (c.mj.getD 5 0 : ℝ) * (eval ω (J6 (gaussE d) F)) ^ 2
        + (c.qj4.getD 0 0 : ℝ) * (eval ω (J2 (gaussE d) F)) ^ 4
        + (c.qj4.getD 1 0 : ℝ) * (eval ω (J4c (gaussE d) F)) ^ 4
        + (c.qj4.getD 2 0 : ℝ) * (eval ω (J6 (gaussE d) F)) ^ 4
        + (c.qj4.getD 3 0 : ℝ) * ((eval ω (J2 (gaussE d) F)) ^ 2
            * (eval ω (J4c (gaussE d) F)) ^ 2)
        + (c.qj4.getD 4 0 : ℝ) * ((eval ω (J2 (gaussE d) F)) ^ 2
            * (eval ω (J6 (gaussE d) F)) ^ 2)
        + (c.qj4.getD 5 0 : ℝ) * ((eval ω (J4c (gaussE d) F)) ^ 2
            * (eval ω (J6 (gaussE d) F)) ^ 2)
        + ((c.lj13P : ℝ) - (c.lj13M : ℝ)) * (eval ω (J2 (gaussE d) F)) ^ 3 := by
    unfold sharpBasePolyNoMw
    rw [u1Poly_eq hunit, u2Poly_eq hunit, u3Poly_eq hunit]
    simp only [map_add, map_sub, map_mul, map_pow, eval_C, map_one, map_ofNat, Int.cast_sub]
    field_simp [hSR_ne]
  have hRHS : (sharpMQ D : ℝ) * (sharpParamScale : ℝ)
        * (eval ω (sharpBasePolyNoMw c F) - (sgn : ℝ) * eval ω F)
      = (sharpMQ D : ℝ) * ((sharpParamScale : ℝ) * eval ω (sharpBasePolyNoMw c F)
          - (sharpParamScale : ℝ) * (sgn : ℝ) * eval ω F) := by ring
  rw [hRHS, hbase]
  simp only [sharpVec10, Int.cast_mul, Int.cast_add, Int.cast_sub, Int.cast_neg, Int.cast_ofNat]
  rw [hd_hMQ, hd_D, hd_2D, hd_D2, hd_2D2, hd_D3, hd_D4]
  set xR := eval ω F
  set j1R := eval ω (J2 (gaussE d) F)
  set j2R := eval ω (J4c (gaussE d) F)
  set j3R := eval ω (J6 (gaussE d) F)
  set mqR : ℝ := (sharpMQ D : ℝ)
  have hmul6 : (3 : ℝ) * (c.mr6 : ℝ) * (((D : ℝ) * xR * ((D : ℝ) * xR)
        * ((D : ℝ) * xR * ((D : ℝ) * xR))) * ((D : ℝ) * xR * ((D : ℝ) * xR)))
      = mqR * (c.mr6 : ℝ) * xR ^ 6 := by
    calc (3 : ℝ) * (c.mr6 : ℝ) * (((D : ℝ) * xR * ((D : ℝ) * xR)
            * ((D : ℝ) * xR * ((D : ℝ) * xR))) * ((D : ℝ) * xR * ((D : ℝ) * xR)))
        = ((3 : ℝ) * (D : ℝ) ^ 6) * (c.mr6 : ℝ) * xR ^ 6 := by ring
      _ = mqR * (c.mr6 : ℝ) * xR ^ 6 := by rw [hd_D6]
  rw [hmul6]
  field_simp [hDR_ne]
  ring

private lemma evalPMatN_addLinProd4_nonpos {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1)
    (M : PMatN 10) (vA : Vector Int 4) (kB : Fin 3) (p : List Int) (scaleHalf : Int)
    (ω : Fin d → ℝ) (t : ℝ)
    (hp : 0 ≤ evalInt p t) (hsc : scaleHalf ≤ 0)
    (hA : 0 ≤ (vA.get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
            + (vA.get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
            + (vA.get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
            + (vA.get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩) :
    evalPMatN (addLinProd4PMN (by decide) M vA (tauVec4 kB) p scaleHalf) (sharpVec10 F ω) t
      ≤ evalPMatN M (sharpVec10 F ω) t := by
  rw [evalPMatN_addLinProd4, dot4_tau_vec10 hunit kB ω]
  have hB : 0 ≤ eval ω (tauPoly3 F kB) := by
    obtain ⟨h1, h2, h3⟩ := tau_eval_nonneg F ω
    fin_cases kB <;> simpa [tauPoly3]
  have hscR : (scaleHalf : ℝ) ≤ 0 := by exact_mod_cast hsc
  have hprod : 0 ≤ (-2 * (scaleHalf : ℝ)) * evalInt p t
      * ((vA.get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
          + (vA.get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
          + (vA.get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
          + (vA.get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩)
      * eval ω (tauPoly3 F kB) :=
    mul_nonneg (mul_nonneg (mul_nonneg (by linarith) hp) hA) hB
  linarith

private lemma eval_stjSq_step_nonpos {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1)
    {D : Int} (hD : 0 < D) (hmod : D % 20 = 0)
    (acc : PMatN 10) (k bSq : Fin 3) (pSt : List Int) (ω : Fin d → ℝ) (t : ℝ)
    (hp : 0 ≤ evalInt pSt t) :
    let mq := sharpMQ D
    let hMQ := mq / 2
    let uk := uVec4 k
    let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
    let acc3 := addUpperRawPMN acc ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩ (pScale (-mq) pSt)
    let acc4 := addUpperRawPMN acc3 1 cSq (pScale (-uk.get 1 * hMQ) pSt)
    let acc5 := addUpperRawPMN acc4 2 cSq (pScale (-uk.get 2 * hMQ) pSt)
    let acc6 := addUpperRawPMN acc5 3 cSq (pScale (-uk.get 3 * hMQ) pSt)
    evalPMatN acc6 (sharpVec10 F ω) t ≤ evalPMatN acc (sharpVec10 F ω) t := by
  intro mq hMQ uk cSq acc3 acc4 acc5 acc6
  have h1c : (1 : Fin 10) ≠ cSq := fun h ↦ by have := congrArg Fin.val h; dsimp [cSq] at this; omega
  have h2c : (2 : Fin 10) ≠ cSq := fun h ↦ by have := congrArg Fin.val h; dsimp [cSq] at this; omega
  have h3c : (3 : Fin 10) ≠ cSq := fun h ↦ by have := congrArg Fin.val h; dsimp [cSq] at this; omega
  dsimp only [acc6, acc5, acc4, acc3]
  simp only [evalPMatN_addUpperRaw, ↓reduceIte, h1c, h2c, h3c, evalInt_scale]
  have hd_hMQ : (hMQ : ℝ) = (sharpMQ D : ℝ) / 2 := sharpMQ_div_two hmod
  have hsq_eq : sharpVec10 F ω cSq = (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2 := by
    dsimp only [cSq]; fin_cases bSq <;> rfl
  have hu_eq : ((uk.get 1 : ℝ) * sharpVec10 F ω 1 + (uk.get 2 : ℝ) * sharpVec10 F ω 2
        + (uk.get 3 : ℝ) * sharpVec10 F ω 3) = eval ω (uPoly3 F k) := by
    have hu := dot4_u_vec10 hunit k ω
    have hu0 : uk.get 0 = 0 := by dsimp only [uk]; fin_cases k <;> rfl
    change ((uk.get 0 : ℝ) * _ + (uk.get 1 : ℝ) * _ + (uk.get 2 : ℝ) * _ + (uk.get 3 : ℝ) * _) = _
      at hu
    rw [hu0, Int.cast_zero, zero_mul, zero_add] at hu
    exact hu
  have htau_eq : 1 + eval ω (uPoly3 F k) = eval ω (tauPoly3 F k) := by
    fin_cases k <;> simp [uPoly3, tauPoly3, u1Poly, u2Poly, u3Poly]
  have htau_nn : 0 ≤ eval ω (tauPoly3 F k) := by
    obtain ⟨h1, h2, h3⟩ := tau_eval_nonneg F ω
    fin_cases k <;> simpa [tauPoly3]
  have hmq_nn : (0 : ℝ) ≤ (mq : ℝ) := by
    dsimp only [mq]; unfold sharpMQ
    have : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
    push_cast; positivity
  have hsub : evalInt pSt t * (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2
        * (-(mq : ℝ) - 2 * (hMQ : ℝ)
          * ((uk.get 1 : ℝ) * sharpVec10 F ω 1 + (uk.get 2 : ℝ) * sharpVec10 F ω 2
            + (uk.get 3 : ℝ) * sharpVec10 F ω 3))
      = -(mq : ℝ) * evalInt pSt t * (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2
          * eval ω (tauPoly3 F k) := by
    rw [hu_eq, hd_hMQ]
    dsimp only [mq]
    linear_combination -(sharpMQ D : ℝ) * evalInt pSt t
      * (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2 * htau_eq
  have hrew : evalPMatN acc (sharpVec10 F ω) t
        + ((-mq : Int) : ℝ) * evalInt pSt t * (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2
        + 2 * (((-uk.get 1 * hMQ : Int) : ℝ) * evalInt pSt t) * sharpVec10 F ω 1
            * sharpVec10 F ω cSq
        + 2 * (((-uk.get 2 * hMQ : Int) : ℝ) * evalInt pSt t) * sharpVec10 F ω 2
            * sharpVec10 F ω cSq
        + 2 * (((-uk.get 3 * hMQ : Int) : ℝ) * evalInt pSt t) * sharpVec10 F ω 3
            * sharpVec10 F ω cSq
      = evalPMatN acc (sharpVec10 F ω) t
        + evalInt pSt t * (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2
          * (-(mq : ℝ) - 2 * (hMQ : ℝ)
            * ((uk.get 1 : ℝ) * sharpVec10 F ω 1 + (uk.get 2 : ℝ) * sharpVec10 F ω 2
              + (uk.get 3 : ℝ) * sharpVec10 F ω 3)) := by
    rw [hsq_eq]; push_cast; ring
  rw [hrew, hsub]
  have hprod_nn : 0 ≤ (mq : ℝ) * evalInt pSt t * (sharpVec10 F ω ⟨bSq.1 + 1, by omega⟩) ^ 2
      * eval ω (tauPoly3 F k) :=
    mul_nonneg (mul_nonneg (mul_nonneg hmq_nn hp) (sq_nonneg _)) htau_nn
  linarith

private lemma eval_tail_q0c_step {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {D : Int} (hmod : D % 20 = 0)
    (acc : PMatN 10) (q : Fin 6) (qy : List Int) (ω : Fin d → ℝ) (y : ℝ) :
    let mq := sharpMQ D
    let hMQ := mq / 2
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ qy)
    let acc2 := addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) qy) (pScale (-hMQ) qy)
    evalPMatN acc2 (sharpVec10 F ω) y = evalPMatN acc (sharpVec10 F ω) y := by
  have hd_hMQ : ((sharpMQ D / 2 : Int) : ℝ) = (sharpMQ D : ℝ) / 2 := sharpMQ_div_two hmod
  fin_cases q <;>
    simp only [quadPairs6, List.getD, List.getElem?_cons_zero, List.getElem?_cons_succ,
      Option.getD_some, evalPMatN_addSymEntry, evalPMatN_addUpperRaw, Fin.val_zero, Fin.val_one,
      Fin.val_two, Fin.mk.injEq, Nat.reduceEqDiff, ↓reduceIte,
      show (0 : Fin 10) ≠ 4 by decide, show (0 : Fin 10) ≠ 5 by decide,
      show (0 : Fin 10) ≠ 6 by decide, show (0 : Fin 10) ≠ 7 by decide,
      show (0 : Fin 10) ≠ 8 by decide, show (0 : Fin 10) ≠ 9 by decide,
      evalInt_scale, sharpVec10, Int.cast_neg, hd_hMQ] <;>
    ring

private lemma eval_seg_brk_step {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1)
    {D : Int} (hD : 0 < D) (hmod : D % 20 = 0)
    (acc : PMatN 10) (k : Fin 3) (rD pk gkP hkP : List Int) (ω : Fin d → ℝ) (w : ℝ)
    {sharpPhik_val sharpGk_val sharpHk_val : ℝ}
    (hrD : evalInt rD w = (D : ℝ) * eval ω F)
    (hpk : evalInt pk w = (sharpParamScale : ℝ) * sharpPhik_val)
    (hgk : evalInt gkP w = 12 * (D : ℝ) * (sharpParamScale : ℝ) * sharpGk_val)
    (hhk : evalInt hkP w = 12 * (D : ℝ) * (sharpParamScale : ℝ) * sharpHk_val) :
    let mq := sharpMQ D
    let hMQ := mq / 2
    let brk := pAdd (pSub (pScale (mq / (6 * (D * D))) (pMul rD gkP)) (pScale (2 * mq) pk))
                    (pScale (((k.1 + 1 : ℕ) : Int) * (mq / (12 * D))) hkP)
    let acc1 := addUpperRawPMN acc 0 ⟨k.1 + 1, by omega⟩ brk
    let jVec : Vector Int 4 := Vector.ofFn fun u ↦ if u.1 == k.1 + 1 then 1 else 0
    evalPMatN (addLinProd4PMN (by decide) acc1 (uVec4 0) jVec pk (-4 * hMQ)) (sharpVec10 F ω) w
      = evalPMatN acc (sharpVec10 F ω) w
        + (sharpMQ D : ℝ) * (sharpParamScale : ℝ)
          * (-4 * eval ω (tau1 F) * sharpPhik_val
              + 4 * eval ω F * sharpGk_val
              + (2 * ((k.1 : ℝ) + 1)) * sharpHk_val)
          * eval ω (jPoly3 F k) := by
  intro mq hMQ brk acc1 jVec
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have h0k : (0 : Fin 10) ≠ ⟨k.1 + 1, by omega⟩ := fun h ↦ by
    have := congrArg Fin.val h; dsimp at this; omega
  have hj_dot : ((jVec.get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
        + (jVec.get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
        + (jVec.get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
        + (jVec.get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩) = eval ω (jPoly3 F k) := by
    fin_cases k <;>
      (rw [show jVec.get 0 = _ from vec_get_ofFn _ 0, show jVec.get 1 = _ from vec_get_ofFn _ 1,
         show jVec.get 2 = _ from vec_get_ofFn _ 2, show jVec.get 3 = _ from vec_get_ofFn _ 3]
       simp [sharpVec10, jPoly3])
  have hk_vec : sharpVec10 F ω ⟨k.1 + 1, by omega⟩ = eval ω (jPoly3 F k) := by
    fin_cases k <;> rfl
  have hk_zero : sharpVec10 F ω 0 = 1 := rfl
  have hu0 := dot4_u_vec10 hunit 0 ω
  dsimp only [uPoly3] at hu0
  have hut : eval ω (u1Poly F) = eval ω (tau1 F) - 1 := by simp [u1Poly]
  rw [evalPMatN_addLinProd4, hu0, hj_dot]
  dsimp only [acc1, brk]
  simp only [evalPMatN_addUpperRaw, h0k, ↓reduceIte, evalInt_add, evalInt_sub, evalInt_scale,
    evalInt_mul]
  rw [hk_zero, hk_vec, hrD, hpk, hgk, hhk, hut]
  have hd_hMQ : (hMQ : ℝ) = (sharpMQ D : ℝ) / 2 := sharpMQ_div_two hmod
  have hd_6D2 := sharpMQ_div_6_D2 hD hmod
  have hd_12D := sharpMQ_div_12_D hD hmod
  dsimp only [mq]
  push_cast
  rw [hd_hMQ, hd_6D2, hd_12D]
  field_simp [hDR_ne]
  ring

private lemma eval_seg_q89_step {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {D : Int} (hD : 0 < D) (hmod : D % 20 = 0)
    (acc : PMatN 10) (q : Fin 6) (rD q0cm p8 g8P h9P : List Int) (ω : Fin d → ℝ) (w : ℝ)
    {p8_val g8_val h9_val : ℝ}
    (hunit : gaussE d (F ^ 2) = 1)
    (hrD : evalInt rD w = (D : ℝ) * eval ω F)
    (hp8 : evalInt p8 w = (sharpParamScale : ℝ) * p8_val)
    (hg8 : evalInt g8P w = 12 * (D : ℝ) * (sharpParamScale : ℝ) * g8_val)
    (hh9 : evalInt h9P w = 12 * (D : ℝ) * (D : ℝ) * (sharpParamScale : ℝ) * h9_val) :
    let mq := sharpMQ D
    let hMQ := mq / 2
    let scH9 := mq / (12 * (D * D))
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let eig := quadEig6 q
    let p89 := pSub (pSub (pScale (mq / (3 * (D * D))) (pMul rD g8P)) (pScale (4 * mq) p8))
                    (pScale (eig * scH9) h9P)
    let p89Half := pSub (pSub (pScale (mq / (6 * (D * D))) (pMul rD g8P)) (pScale (2 * mq) p8))
                        (pScale ((eig / 2) * scH9) h9P)
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ q0cm)
    let acc2 := addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) q0cm) (pScale (-hMQ) q0cm)
    let acc3 := addSymEntryPMN acc2 aIdx bIdx p89 p89Half
    let acc4 := addUpperRawPMN acc3 1 cCol (pScale (-6 * mq) p8)
    let acc5 := addUpperRawPMN acc4 2 cCol (pScale (-6 * mq) p8)
    let acc6 := addUpperRawPMN acc5 3 cCol (pScale (-2 * mq) p8)
    evalPMatN acc6 (sharpVec10 F ω) w
      = evalPMatN acc (sharpVec10 F ω) w
        + (sharpMQ D : ℝ) * (sharpParamScale : ℝ)
          * (-4 * eval ω (tau1 F) * p8_val + 4 * eval ω F * g8_val - (quadEig6 q : ℝ) * h9_val)
          * (eval ω (jPoly3 F (quadPairAB q).1) * eval ω (jPoly3 F (quadPairAB q).2)) := by
  intro mq hMQ scH9
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hd_hMQ : (hMQ : ℝ) = (sharpMQ D : ℝ) / 2 := sharpMQ_div_two hmod
  have hd_scH9 : (scH9 : ℝ) = (sharpMQ D : ℝ) / (12 * (D : ℝ) ^ 2) := sharpMQ_div_12_D2 hD hmod
  have hd_3D2 := sharpMQ_div_3_D2 hD hmod
  have hd_6D2 := sharpMQ_div_6_D2 hD hmod
  have htau1 : eval ω (tau1 F)
      = 1 + 3 * eval ω (J2 (gaussE d) F) + 3 * eval ω (J4c (gaussE d) F)
          + eval ω (J6 (gaussE d) F) := by
    have hu := u1Poly_eq hunit
    have ht : eval ω (u1Poly F) = eval ω (tau1 F) - 1 := by simp [u1Poly]
    have hev : eval ω (u1Poly F)
        = 3 * eval ω (J2 (gaussE d) F) + 3 * eval ω (J4c (gaussE d) F)
            + eval ω (J6 (gaussE d) F) := by
      rw [hu]; simp [map_add, map_mul, map_ofNat]
    linarith
  rw [htau1]
  rcases q with ⟨_ | _ | _ | _ | _ | _ | q, hq⟩ <;> try omega
  all_goals
    simp only [quadPairs6, quadPairAB, List.getD, List.getElem?_cons_zero,
      List.getElem?_cons_succ, Option.getD_some, evalPMatN_addUpperRaw, evalPMatN_addSymEntry,
      Fin.val_zero, Fin.val_one, Fin.val_two, Fin.mk.injEq, Nat.reduceEqDiff, ↓reduceIte,
      show (0 : Fin 10) ≠ 4 by decide, show (0 : Fin 10) ≠ 5 by decide,
      show (0 : Fin 10) ≠ 6 by decide, show (0 : Fin 10) ≠ 7 by decide,
      show (0 : Fin 10) ≠ 8 by decide, show (0 : Fin 10) ≠ 9 by decide,
      show (1 : Fin 10) ≠ 4 by decide, show (1 : Fin 10) ≠ 5 by decide,
      show (1 : Fin 10) ≠ 6 by decide, show (1 : Fin 10) ≠ 7 by decide,
      show (1 : Fin 10) ≠ 8 by decide, show (1 : Fin 10) ≠ 9 by decide,
      show (2 : Fin 10) ≠ 4 by decide, show (2 : Fin 10) ≠ 5 by decide,
      show (2 : Fin 10) ≠ 6 by decide, show (2 : Fin 10) ≠ 7 by decide,
      show (2 : Fin 10) ≠ 8 by decide, show (2 : Fin 10) ≠ 9 by decide,
      show (3 : Fin 10) ≠ 4 by decide, show (3 : Fin 10) ≠ 5 by decide,
      show (3 : Fin 10) ≠ 6 by decide, show (3 : Fin 10) ≠ 7 by decide,
      show (3 : Fin 10) ≠ 8 by decide, show (3 : Fin 10) ≠ 9 by decide,
      evalInt_sub, evalInt_scale, evalInt_mul, sharpVec10, jPoly3, quadEig6]
    rw [hrD, hp8, hg8, hh9]
    dsimp only [mq]
    norm_num
    rw [hd_hMQ, hd_scH9]
    try rw [hd_3D2]
    try rw [hd_6D2]
    field_simp [hDR_ne]
    ring

/-! #### Extraction of shape, boundary, and cone invariants from `checkSharpShapeAndConesOK` -/

private structure SharpCellShapeFacts (c : SharpSOSCell) : Prop where
  hD : 0 < (c.knotDen : Int)
  hmod : (c.knotDen : Int) % 20 = 0
  hK2 : 2 ≤ c.knots.length - 1
  hk0_pos : 0 < c.k0Idx
  hk0_lt : c.k0Idx < c.knots.length - 1
  hk0_zero : c.knots.getD c.k0Idx 0 = 0
  hmono : ∀ m < c.knots.length - 1, c.knots.getD m 0 < c.knots.getD (m + 1) 0
  hk3P_nn : 0 ≤ c.k3P
  hk3M_nn : 0 ≤ c.k3M
  hqj4_nn : ∀ i < 6, 0 ≤ c.qj4.getD i 0
  hljP_nn : 0 ≤ c.lj13P
  hljM_nn : 0 ≤ c.lj13M
  hmr6_nn : 0 ≤ c.mr6
  hmw1 : 0 < c.mw.getD 0 0
  hmw2 : 0 < c.mw.getD 0 0 * c.mw.getD 2 0 - c.mw.getD 1 0 * c.mw.getD 1 0
  hmw3 : 0 < c.mw.getD 0 0 * (c.mw.getD 2 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 4 0)
    - c.mw.getD 1 0 * (c.mw.getD 1 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 3 0)
    + c.mw.getD 3 0 * (c.mw.getD 1 0 * c.mw.getD 4 0 - c.mw.getD 2 0 * c.mw.getD 3 0)
  hphik_0 : ∀ j : Fin 3, (c.phik.getD j.1 []).getD 0 0 = 0
  hphik_K : ∀ j : Fin 3, (c.phik.getD j.1 []).getD (c.knots.length - 1) 0 = 0
  hgk_K : ∀ j : Fin 3,
    (buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 [])
      (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0
  hpsik_0 : ∀ j : Fin 3, (c.psik.getD j.1 []).getD 0 0 = 0
  hpsik_K : ∀ j : Fin 3, (c.psik.getD j.1 []).getD (c.knots.length - 1) 0 = 0
  hhk_K : ∀ j : Fin 3,
    (buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 [])
      (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0
  hphi8_0 : ∀ q : Fin 6, (c.phi8.getD q.1 []).getD 0 0 = 0
  hphi8_K : ∀ q : Fin 6, (c.phi8.getD q.1 []).getD (c.knots.length - 1) 0 = 0
  hg8_K : ∀ q : Fin 6,
    (buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 [])
      (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0
  hh9_K : ∀ q : Fin 6,
    (let K := c.knots.length - 1
     let g8q := buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
     (buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) g8q K).getD K 0 = 0)
  hxiw1_nn : ∀ k ≤ c.knots.length - 1, 0 ≤ c.xiw1.getD k 0
  hxiw2_nn : ∀ k ≤ c.knots.length - 1, 0 ≤ c.xiw2.getD k 0
  hxiw0_nn : ∀ k ≤ c.knots.length - 1, 0 ≤ c.xiw0.getD k 0
  hstk_nn : ∀ (j : Fin 3) (k : ℕ), k ≤ c.knots.length - 1 → 0 ≤ (c.stk.getD j.1 []).getD k 0
  hstij_nn : ∀ (j : Fin 3) (k : ℕ), k ≤ c.knots.length - 1 → 0 ≤ (c.stij.getD j.1 []).getD k 0
  hstjSq_nn : ∀ (j bSq : Fin 3) (k : ℕ),
    k ≤ c.knots.length - 1 → 0 ≤ ((c.stjSq.getD j.1 []).getD bSq.1 []).getD k 0
  hcone1 : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a1.getD k 0 ∧ 0 ≤ c.b1.getD k 0 ∧
      12 * c.lB1.getD k 0 * c.lB1.getD k 0 ≤ c.a1.getD k 0 * c.b1.getD k 0
  hcone2a : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a2a.getD k 0 ∧ 0 ≤ c.b2a.getD k 0 ∧
      8 * c.lB2a.getD k 0 * c.lB2a.getD k 0 ≤ c.a2a.getD k 0 * c.b2a.getD k 0
  hcone2b : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a2b.getD k 0 ∧ 0 ≤ c.b2b.getD k 0 ∧
      8 * c.lB2b.getD k 0 * c.lB2b.getD k 0 ≤ c.a2b.getD k 0 * c.b2b.getD k 0
  hcone3 : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a3.getD k 0 ∧ 0 ≤ c.b3.getD k 0 ∧
      4 * c.omegaOp * c.lB3.getD k 0 * c.lB3.getD k 0 ≤ sharpOmScale * c.a3.getD k 0 * c.b3.getD k 0
  htailTk0_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTk0.getD s []).getD k.1 0
  htailTk2_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTk2.getD s []).getD k.1 0
  htailTij_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTij.getD s []).getD k.1 0
  htailTjSq_nn : ∀ s < 2, ∀ k bSq : Fin 3, 0 ≤ ((c.tailTjSq.getD s []).getD k.1 []).getD bSq.1 0

private lemma extract_shape_facts (c : SharpSOSCell) :
    let K := c.knots.length - 1
    let gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
      buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
    let hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
      buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
    let g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
      buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
    let h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
      buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
    checkSharpShapeAndConesOK c gk hk g8 h9 = true → SharpCellShapeFacts c := by
  intro K gk hk g8 h9 hok
  dsimp only [checkSharpShapeAndConesOK] at hok
  simp only [Bool.and_eq_true, and_assoc] at hok
  rcases hok with ⟨c1, c2, c3, c4, c5, c6, c7, _c8, _c9, c10, _c11, _c12, _c13, _c14, _c15,
    _c16, c17, c18, _c19, _c20, _c21, _c22, c23, c24, _c25, _c26, _c27, _c28, c29, c30,
    _c31, _c32, _c33, _c34, _c35, _c36, _c37, _c38, _c39, _c40, _c41,
    c42, c43, _c44, c45, c46, _c47, c48, c49, _c50, c51, c52, _c53,
    _c54, _c55, _c56, _c57, _c58, _c59, _c60, _c61, _c62, _c63, _c64, _c65, _c66, _c67,
    _c68, _c69, c70, c71, c72, c73, c74, c75, c76, c77, c78, c79, c80, c81, c82⟩
  simp only [decide_eq_true_eq, beq_iff_eq] at c1 c2 c3 c4 c5 c6 c10 c17 c23 c29
  simp only [decide_eq_true_eq, beq_iff_eq] at c42 c43 c45 c46 c48 c49 c51 c52
  simp only [decide_eq_true_eq] at c70 c71 c73 c74 c75 c76 c77 c78
  have hD : 0 < (c.knotDen : Int) := by exact_mod_cast c1
  have hmod : (c.knotDen : Int) % 20 = 0 := by exact_mod_cast c2
  have hk0_len : c.k0Idx < c.knots.length := Nat.lt_of_lt_of_le c5 (Nat.sub_le _ _)
  have hk0_zero : c.knots.getD c.k0Idx 0 = 0 := by
    rw [getD_eq_of_lt_sharp c.knots hk0_len 0 1]; exact c6
  have hmono : ∀ m < K, c.knots.getD m 0 < c.knots.getD (m + 1) 0 := by
    simp only [List.all_eq_true, List.mem_range, decide_eq_true_eq] at c7; exact c7
  have hqj4_nn : ∀ i < 6, 0 ≤ c.qj4.getD i 0 := fun i hi ↦ by
    simp only [List.all_eq_true, decide_eq_true_eq] at c72
    have hlt : i < c.qj4.length := c10.symm ▸ hi
    rw [List.getD_eq_getElem _ _ hlt]
    exact c72 _ (List.getElem_mem hlt)
  simp only [List.all_eq_true] at c18 c24 c30 c79 c80 c81 c82
  have hphik_len : ∀ j : Fin 3, (c.phik.getD j.1 []).length = K + 1 := fun j ↦ by
    have hj : j.1 < c.phik.length := c17.symm ▸ j.2
    rw [List.getD_eq_getElem _ _ hj]
    simpa [decide_eq_true_eq, beq_iff_eq] using c18 _ (List.getElem_mem hj)
  have hpsik_len : ∀ j : Fin 3, (c.psik.getD j.1 []).length = K + 1 := fun j ↦ by
    have hj : j.1 < c.psik.length := c23.symm ▸ j.2
    rw [List.getD_eq_getElem _ _ hj]
    simpa [decide_eq_true_eq, beq_iff_eq] using c24 _ (List.getElem_mem hj)
  have hphi8_len : ∀ q : Fin 6, (c.phi8.getD q.1 []).length = K + 1 := fun q ↦ by
    have hq : q.1 < c.phi8.length := c29.symm ▸ q.2
    rw [List.getD_eq_getElem _ _ hq]
    simpa [decide_eq_true_eq, beq_iff_eq] using c30 _ (List.getElem_mem hq)
  have hend3 : ∀ j : Fin 3,
      (c.phik.getD j.1 []).getD 0 0 = 0 ∧ (c.phik.getD j.1 []).getD K 0 = 0 ∧
      (gk.get j).getD K 0 = 0 ∧
      (c.psik.getD j.1 []).getD 0 0 = 0 ∧ (c.psik.getD j.1 []).getD K 0 = 0 ∧
      (hk.get j).getD K 0 = 0 := fun j ↦ by
    have hj := c79 j (List.mem_finRange j)
    simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, and_assoc] at hj
    rcases hj with ⟨e1, e2, e3, e4, e5, e6⟩
    have hplen := hphik_len j
    have hslen := hpsik_len j
    have hglen : (gk.get j).length = K + 1 := by
      dsimp only [gk]; rw [vec_get_ofFn]; exact buildCubPrimKnots_length _ _ _ K
    have hhlen : (hk.get j).length = K + 1 := by
      dsimp only [hk]; rw [vec_get_ofFn]; exact buildCubPrimKnots_length _ _ _ K
    exact ⟨(getD_eq_of_lt_sharp (c.phik.getD j.1 []) (hplen ▸ Nat.succ_pos K) 0 1).trans e1,
      (getD_eq_of_lt_sharp (c.phik.getD j.1 []) (hplen ▸ Nat.lt_succ_self K) 0 1).trans e2,
      (getD_eq_of_lt_sharp (gk.get j) (hglen ▸ Nat.lt_succ_self K) 0 1).trans e3,
      (getD_eq_of_lt_sharp (c.psik.getD j.1 []) (hslen ▸ Nat.succ_pos K) 0 1).trans e4,
      (getD_eq_of_lt_sharp (c.psik.getD j.1 []) (hslen ▸ Nat.lt_succ_self K) 0 1).trans e5,
      (getD_eq_of_lt_sharp (hk.get j) (hhlen ▸ Nat.lt_succ_self K) 0 1).trans e6⟩
  have hend6 : ∀ q : Fin 6,
      (c.phi8.getD q.1 []).getD 0 0 = 0 ∧ (c.phi8.getD q.1 []).getD K 0 = 0 ∧
      (g8.get q).getD K 0 = 0 ∧ (h9.get q).getD K 0 = 0 := fun q ↦ by
    have hq := c80 q (List.mem_finRange q)
    simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, and_assoc] at hq
    rcases hq with ⟨e1, e2, e3, e4⟩
    have hplen := hphi8_len q
    have hglen : (g8.get q).length = K + 1 := by
      dsimp only [g8]; rw [vec_get_ofFn]; exact buildCubPrimKnots_length _ _ _ K
    have hhlen : (h9.get q).length = K + 1 := by
      dsimp only [h9]; rw [vec_get_ofFn]; exact buildH9Knots_length _ _ _ _ K
    exact ⟨(getD_eq_of_lt_sharp (c.phi8.getD q.1 []) (hplen ▸ Nat.succ_pos K) 0 1).trans e1,
      (getD_eq_of_lt_sharp (c.phi8.getD q.1 []) (hplen ▸ Nat.lt_succ_self K) 0 1).trans e2,
      (getD_eq_of_lt_sharp (g8.get q) (hglen ▸ Nat.lt_succ_self K) 0 1).trans e3,
      (getD_eq_of_lt_sharp (h9.get q) (hhlen ▸ Nat.lt_succ_self K) 0 1).trans e4⟩
  have hknot : ∀ k ≤ K,
      0 ≤ c.xiw1.getD k 0 ∧ 0 ≤ c.xiw2.getD k 0 ∧ 0 ≤ c.xiw0.getD k 0 ∧
      (∀ j : Fin 3, 0 ≤ (c.stk.getD j.1 []).getD k 0 ∧
        0 ≤ (c.stij.getD j.1 []).getD k 0 ∧
        ∀ bSq : Fin 3, 0 ≤ ((c.stjSq.getD j.1 []).getD bSq.1 []).getD k 0) ∧
      (0 ≤ c.a1.getD k 0 ∧ 0 ≤ c.b1.getD k 0 ∧
        12 * c.lB1.getD k 0 * c.lB1.getD k 0 ≤ c.a1.getD k 0 * c.b1.getD k 0) ∧
      (0 ≤ c.a2a.getD k 0 ∧ 0 ≤ c.b2a.getD k 0 ∧
        8 * c.lB2a.getD k 0 * c.lB2a.getD k 0 ≤ c.a2a.getD k 0 * c.b2a.getD k 0) ∧
      (0 ≤ c.a2b.getD k 0 ∧ 0 ≤ c.b2b.getD k 0 ∧
        8 * c.lB2b.getD k 0 * c.lB2b.getD k 0 ≤ c.a2b.getD k 0 * c.b2b.getD k 0) ∧
      (0 ≤ c.a3.getD k 0 ∧ 0 ≤ c.b3.getD k 0 ∧
        4 * c.omegaOp * c.lB3.getD k 0 * c.lB3.getD k 0
          ≤ sharpOmScale * c.a3.getD k 0 * c.b3.getD k 0) := fun k hk ↦ by
    have hk_lt : k < K + 1 := Nat.lt_succ_of_le hk
    have hk_mem : k ∈ List.range (K + 1) := List.mem_range.2 hk_lt
    have hkk := c81 k hk_mem
    simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.mem_range,
      and_assoc] at hkk
    rcases hkk with ⟨k1, k2, k3, k4, k5, k6, k7, k8, k9, k10, k11, k12, k13, k14, k15, k16⟩
    rw [← getD_eq_of_lt_sharp c.a1 (c42.symm ▸ hk_lt) 0 (-1)] at k5 k7
    rw [← getD_eq_of_lt_sharp c.b1 (c43.symm ▸ hk_lt) 0 (-1)] at k6 k7
    rw [← getD_eq_of_lt_sharp c.a2a (c45.symm ▸ hk_lt) 0 (-1)] at k8 k10
    rw [← getD_eq_of_lt_sharp c.b2a (c46.symm ▸ hk_lt) 0 (-1)] at k9 k10
    rw [← getD_eq_of_lt_sharp c.a2b (c48.symm ▸ hk_lt) 0 (-1)] at k11 k13
    rw [← getD_eq_of_lt_sharp c.b2b (c49.symm ▸ hk_lt) 0 (-1)] at k12 k13
    rw [← getD_eq_of_lt_sharp c.a3 (c51.symm ▸ hk_lt) 0 (-1)] at k14 k16
    rw [← getD_eq_of_lt_sharp c.b3 (c52.symm ▸ hk_lt) 0 (-1)] at k15 k16
    refine ⟨getD_zero_nonneg_of_neg_one _ _ k1, getD_zero_nonneg_of_neg_one _ _ k2,
      getD_zero_nonneg_of_neg_one _ _ k3, fun j ↦ ?_,
      ⟨k5, k6, k7⟩, ⟨k8, k9, k10⟩, ⟨k11, k12, k13⟩, ⟨k14, k15, k16⟩⟩
    obtain ⟨kj1, kj2, kj3⟩ := k4 j.1 j.2
    exact ⟨getD_zero_nonneg_of_neg_one _ _ kj1, getD_zero_nonneg_of_neg_one _ _ kj2,
      fun bSq ↦ getD_zero_nonneg_of_neg_one _ _ (kj3 bSq.1 bSq.2)⟩
  have htail : ∀ s < 2, ∀ k : Fin 3,
      0 ≤ (c.tailTk0.getD s []).getD k.1 0 ∧
      0 ≤ (c.tailTk2.getD s []).getD k.1 0 ∧
      0 ≤ (c.tailTij.getD s []).getD k.1 0 ∧
      ∀ bSq : Fin 3, 0 ≤ ((c.tailTjSq.getD s []).getD k.1 []).getD bSq.1 0 := fun s hs k ↦ by
    have hss := c82 s (List.mem_range.2 hs)
    simp only [List.all_eq_true, List.mem_range, Bool.and_eq_true, decide_eq_true_eq,
      and_assoc] at hss
    obtain ⟨t1, t2, t3, t4⟩ := hss k.1 k.2
    exact ⟨getD_zero_nonneg_of_neg_one _ _ t1, getD_zero_nonneg_of_neg_one _ _ t2,
      getD_zero_nonneg_of_neg_one _ _ t3,
      fun bSq ↦ getD_zero_nonneg_of_neg_one _ _ (t4 bSq.1 bSq.2)⟩
  exact {
    hD := hD, hmod := hmod, hK2 := c3, hk0_pos := c4, hk0_lt := c5, hk0_zero := hk0_zero,
    hmono := hmono, hk3P_nn := c70, hk3M_nn := c71, hqj4_nn := hqj4_nn,
    hljP_nn := c73, hljM_nn := c74, hmr6_nn := c75,
    hmw1 := c76, hmw2 := c77, hmw3 := c78,
    hphik_0 := fun j ↦ (hend3 j).1,
    hphik_K := fun j ↦ (hend3 j).2.1,
    hgk_K := fun j ↦ by have h := (hend3 j).2.2.1; dsimp only [gk] at h; rwa [vec_get_ofFn] at h,
    hpsik_0 := fun j ↦ (hend3 j).2.2.2.1,
    hpsik_K := fun j ↦ (hend3 j).2.2.2.2.1,
    hhk_K := fun j ↦ by
      have h := (hend3 j).2.2.2.2.2; dsimp only [hk] at h; rwa [vec_get_ofFn] at h,
    hphi8_0 := fun q ↦ (hend6 q).1,
    hphi8_K := fun q ↦ (hend6 q).2.1,
    hg8_K := fun q ↦ by have h := (hend6 q).2.2.1; dsimp only [g8] at h; rwa [vec_get_ofFn] at h,
    hh9_K := fun q ↦ by
      have h := (hend6 q).2.2.2
      dsimp only [h9, g8] at h
      rwa [vec_get_ofFn, vec_get_ofFn] at h,
    hxiw1_nn := fun k hk ↦ (hknot k hk).1,
    hxiw2_nn := fun k hk ↦ (hknot k hk).2.1,
    hxiw0_nn := fun k hk ↦ (hknot k hk).2.2.1,
    hstk_nn := fun j k hk ↦ ((hknot k hk).2.2.2.1 j).1,
    hstij_nn := fun j k hk ↦ ((hknot k hk).2.2.2.1 j).2.1,
    hstjSq_nn := fun j bSq k hk ↦ ((hknot k hk).2.2.2.1 j).2.2 bSq,
    hcone1 := fun k hk ↦ (hknot k hk).2.2.2.2.1,
    hcone2a := fun k hk ↦ (hknot k hk).2.2.2.2.2.1,
    hcone2b := fun k hk ↦ (hknot k hk).2.2.2.2.2.2.1,
    hcone3 := fun k hk ↦ (hknot k hk).2.2.2.2.2.2.2,
    htailTk0_nn := fun s hs k ↦ (htail s hs k).1,
    htailTk2_nn := fun s hs k ↦ (htail s hs k).2.1,
    htailTij_nn := fun s hs k ↦ (htail s hs k).2.2.1,
    htailTjSq_nn := fun s hs k bSq ↦ (htail s hs k).2.2.2 bSq
  }

private lemma knotValD_strictMono {D : Int} (hD : 0 < D) {knots : List Int} {K : ℕ}
    (hmono : ∀ m < K, knots.getD m 0 < knots.getD (m + 1) 0) :
    ∀ i j, i < j → j ≤ K → knotValD D knots i < knotValD D knots j := by
  have hstep : ∀ m < K, knotValD D knots m < knotValD D knots (m + 1) := fun m hm ↦ by
    unfold knotValD
    exact div_lt_div_of_pos_right (by exact_mod_cast hmono m hm) (by exact_mod_cast hD)
  intro i j hij hjK
  induction j with
  | zero => omega
  | succ m ih =>
    rcases Nat.lt_succ_iff_lt_or_eq.1 hij with hlt | heq
    · exact (ih hlt (by omega)).trans (hstep m (by omega))
    · subst i; exact hstep m (by omega)

private lemma int_zero_add_sharp {d : ℕ} {f g : (Fin d → ℝ) → ℝ}
    (hf : Integrable f (stdGaussian d) ∧ ∫ ω, f ω ∂(stdGaussian d) = 0)
    (hg : Integrable g (stdGaussian d) ∧ ∫ ω, g ω ∂(stdGaussian d) = 0) :
    Integrable (fun ω ↦ f ω + g ω) (stdGaussian d) ∧
      ∫ ω, (f ω + g ω) ∂(stdGaussian d) = 0 :=
  ⟨hf.1.add hg.1, by rw [integral_add hf.1 hg.1, hf.2, hg.2, add_zero]⟩

private lemma Chaos4.ouL_jPoly3 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (k : Fin 3) :
    ouL (jPoly3 F k) = -(C (2 * ((k.1 : ℝ) + 1)) * jPoly3 F k) := by
  fin_cases k
  · simpa [jPoly3] using hF.ouL_J2_C
  · have h := hF.ouL_J4c_C
    simpa [jPoly3] using (show ouL (J4c (gaussE d) F) = -(C (2 * ((1 : ℝ) + 1)) * J4c (gaussE d) F)
      by norm_num; exact h)
  · have h := hF.ouL_J6_C
    simpa [jPoly3] using (show ouL (J6 (gaussE d) F) = -(C (2 * ((2 : ℝ) + 1)) * J6 (gaussE d) F)
      by norm_num; exact h)

private lemma sharpBrackets_int_zero {c : SharpSOSCell} (hsf : SharpCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    Integrable (sharpTotalBrackets c F) (stdGaussian d) ∧
      ∫ ω, sharpTotalBrackets c F ω ∂(stdGaussian d) = 0 := by
  set K := c.knots.length - 1
  have hK_pos : 0 < K := by have h2 : 2 ≤ c.knots.length - 1 := hsf.hK2; omega
  have ha : ∀ k < K, knotValD c.knotDen c.knots k < knotValD c.knotDen c.knots (k + 1) :=
    fun k hk ↦ knotValD_strictMono hsf.hD hsf.hmono k (k + 1) (Nat.lt_succ_self k) hk
  obtain ⟨⟨M0, _, hp0⟩, _⟩ :=
    g0FullSpline_spec hsf.hD c.knots c.k0Idx K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 ha
  have hb0 : Integrable (br0Term c F) (stdGaussian d) ∧
      ∫ ω, br0Term c F ω ∂(stdGaussian d) = 0 :=
    chaos4_smooth_br0 hF hp0
  have hbk : ∀ k : Fin 3, Integrable (brkTerm c F k) (stdGaussian d) ∧
      ∫ ω, brkTerm c F k ω ∂(stdGaussian d) = 0 := fun k ↦ by
    obtain ⟨⟨M1, _, hpG⟩, _⟩ := cubPrimFullSpline_spec hsf.hD c.knots hK_pos
      (c.phik.getD k.1 []) (c.phikB2.getD k.1 []) (c.phikB3.getD k.1 []) ha
      (hsf.hphik_0 k) (hsf.hphik_K k) (hsf.hgk_K k)
    obtain ⟨⟨M2, _, hpH⟩, _⟩ := cubPrimFullSpline_spec hsf.hD c.knots hK_pos
      (c.psik.getD k.1 []) (c.psikB2.getD k.1 []) (c.psikB3.getD k.1 []) ha
      (hsf.hpsik_0 k) (hsf.hpsik_K k) (hsf.hhk_K k)
    exact chaos4_smooth_brk hF (hF.ouL_jPoly3 k) hpG hpH
  have hb89 : ∀ q : Fin 6, Integrable (br89Term c F q) (stdGaussian d) ∧
      ∫ ω, br89Term c F q ω ∂(stdGaussian d) = 0 := fun q ↦ by
    obtain ⟨⟨M1, _, hpG8⟩, _⟩ := cubPrimFullSpline_spec hsf.hD c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) [] ha
      (hsf.hphi8_0 q) (hsf.hphi8_K q) (hsf.hg8_K q)
    obtain ⟨⟨M2, _, hpH9⟩, _⟩ := h9FullSpline_spec hsf.hD c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) ha (hsf.hg8_K q) (hsf.hh9_K q)
    let ab := quadPairAB q
    have hA := hF.ouL_jPoly3 ab.1
    have hB := hF.ouL_jPoly3 ab.2
    have heig : 2 * ((ab.1.1 : ℝ) + 1) + 2 * ((ab.2.1 : ℝ) + 1) = (quadEig6 q : ℝ) := by
      dsimp only [ab]; fin_cases q <;> norm_num [quadPairAB, quadEig6]
    have h89 := chaos4_smooth_br89 hF hA hB hpG8 hpH9
    rw [heig] at h89
    exact h89
  have hsum := int_zero_add_sharp hb0
    (int_zero_add_sharp (int_zero_add_sharp (hbk 0) (hbk 1)) (hbk 2))
  have hsum2 := int_zero_add_sharp hsum
    (int_zero_add_sharp
      (int_zero_add_sharp
        (int_zero_add_sharp
          (int_zero_add_sharp (int_zero_add_sharp (hb89 0) (hb89 1)) (hb89 2))
          (hb89 3))
        (hb89 4))
      (hb89 5))
  refine ⟨hsum2.1.congr (Eventually.of_forall fun ω ↦ ?_), ?_⟩
  · unfold sharpTotalBrackets; ring
  · rw [← hsum2.2]
    exact integral_congr_ae (Eventually.of_forall fun ω ↦ by unfold sharpTotalBrackets; ring)

private lemma sharpMwPoly_eval_nonneg {c : SharpSOSCell} (hsf : SharpCellShapeFacts c)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) :
    0 ≤ eval ω (sharpMwPoly c F) := by
  set S : ℝ := (sharpParamScale : ℝ)
  have hS_pos : 0 < S := by dsimp only [S]; unfold sharpParamScale; norm_num
  have h1 : 0 < (c.mw.getD 0 0 : ℝ) / S :=
    div_pos (by exact_mod_cast hsf.hmw1) hS_pos
  have h2 : 0 < ((c.mw.getD 0 0 : ℝ) / S) * ((c.mw.getD 2 0 : ℝ) / S)
      - ((c.mw.getD 1 0 : ℝ) / S) ^ 2 := by
    have h2Z : (0 : ℝ)
        < ((c.mw.getD 0 0 * c.mw.getD 2 0 - c.mw.getD 1 0 * c.mw.getD 1 0 : Int) : ℝ) :=
      by exact_mod_cast hsf.hmw2
    have heq : ((c.mw.getD 0 0 : ℝ) / S) * ((c.mw.getD 2 0 : ℝ) / S) - ((c.mw.getD 1 0 : ℝ) / S) ^ 2
        = ((c.mw.getD 0 0 * c.mw.getD 2 0 - c.mw.getD 1 0 * c.mw.getD 1 0 : Int) : ℝ) / S ^ 2 := by
      push_cast; field_simp [hS_pos.ne']
    rw [heq]; exact div_pos h2Z (pow_pos hS_pos 2)
  have h3 : 0 < ((c.mw.getD 0 0 : ℝ) / S)
        * (((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S) - ((c.mw.getD 4 0 : ℝ) / S) ^ 2)
      - ((c.mw.getD 1 0 : ℝ) / S)
        * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S)
          - ((c.mw.getD 4 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S))
      + ((c.mw.getD 3 0 : ℝ) / S)
        * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 4 0 : ℝ) / S)
          - ((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S)) := by
    have h3Z : (0 : ℝ) < ((c.mw.getD 0 0
          * (c.mw.getD 2 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 4 0)
        - c.mw.getD 1 0 * (c.mw.getD 1 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 3 0)
        + c.mw.getD 3 0
          * (c.mw.getD 1 0 * c.mw.getD 4 0 - c.mw.getD 2 0 * c.mw.getD 3 0) : Int) : ℝ) :=
      by exact_mod_cast hsf.hmw3
    have heq : ((c.mw.getD 0 0 : ℝ) / S)
          * (((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S) - ((c.mw.getD 4 0 : ℝ) / S) ^ 2)
        - ((c.mw.getD 1 0 : ℝ) / S)
          * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S)
            - ((c.mw.getD 4 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S))
        + ((c.mw.getD 3 0 : ℝ) / S)
          * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 4 0 : ℝ) / S)
            - ((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S))
        = ((c.mw.getD 0 0 * (c.mw.getD 2 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 4 0)
            - c.mw.getD 1 0 * (c.mw.getD 1 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 3 0)
            + c.mw.getD 3 0 * (c.mw.getD 1 0 * c.mw.getD 4 0
              - c.mw.getD 2 0 * c.mw.getD 3 0) : Int) : ℝ) / S ^ 3 := by
      push_cast; field_simp [hS_pos.ne']
    rw [heq]; exact div_pos h3Z (pow_pos hS_pos 3)
  have hsylv := sylvester3_gam_nonneg F ω h1 h2 h3
  refine hsylv.trans_eq ?_
  unfold sharpMwPoly
  simp only [map_add, map_mul, eval_C]
  dsimp only [S]
  ring

/-! #### Tail, segment, and full-line pointwise majorant lemmas -/

private lemma pointwise_tail_le_ext2 {cExt : SharpSOSCellExt2}
    (hsf : SharpCellShapeFacts cExt.base)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (_hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (isRight : Bool)
    (hok : checkSharpTailExt2OK cExt
      ((buildG0Knots cExt.base.knots cExt.base.k0Idx cExt.base.phi0 cExt.base.phi0B2
        cExt.base.phi0B4 (cExt.base.knots.length - 1)).getD
        (if isRight then cExt.base.knots.length - 1 else 0) 0) isRight = true)
    (ω : Fin d → ℝ)
    (hx : if isRight then knotValD cExt.base.knotDen cExt.base.knots (cExt.base.knots.length - 1)
            ≤ eval ω F
          else eval ω F ≤ knotValD cExt.base.knotDen cExt.base.knots 0) :
    |eval ω F| ≤ eval ω (sharpBasePoly cExt.base F) + sharpTotalBrackets cExt.base F ω := by
  let c : SharpSOSCell := cExt.base
  set D : Int := (c.knotDen : Int)
  set K : ℕ := c.knots.length - 1
  set g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  set g0End := g0.getD (if isRight then K else 0) 0
  have hD_pos : 0 < D := hsf.hD
  have hmod : D % 20 = 0 := hsf.hmod
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_pos : (0 : ℝ) < (sharpParamScale : ℝ) := by unfold sharpParamScale; norm_num
  have hSR_ne : (sharpParamScale : ℝ) ≠ 0 := hSR_pos.ne'
  have hmq_pos : (0 : ℝ) < (sharpMQ D : ℝ) := by
    unfold sharpMQ; push_cast; positivity
  have hK_pos : 0 < K := by have h2 : 2 ≤ c.knots.length - 1 := hsf.hK2; omega
  have ha : ∀ k < K, knotValD D c.knots k < knotValD D c.knots (k + 1) :=
    fun k hk ↦ knotValD_strictMono hD_pos hsf.hmono k (k + 1) (Nat.lt_succ_self k) hk
  have hak0 : knotValD D c.knots c.k0Idx = 0 := by
    unfold knotValD; rw [hsf.hk0_zero]; simp
  set kEnd : ℕ := if isRight then K else 0
  set sSide : ℕ := if isRight then 1 else 0
  set sgn : Int := if isRight then 1 else -1
  set hD_step : Int := if isRight then 4 * D else -4 * D
  set uEnd : Int := c.knots.getD kEnd 0
  set rDY : List Int := [uEnd, hD_step]
  set y : ℝ := if isRight then (eval ω F - knotValD D c.knots K) / 4
               else (eval ω F - knotValD D c.knots 0) / (-4)
  have hsSide_lt : sSide < 2 := by dsimp only [sSide]; cases isRight <;> decide
  have hy_nn : 0 ≤ y := by
    dsimp only [y]
    cases isRight
    · simp only [Bool.false_eq_true, ↓reduceIte] at hx ⊢; linarith
    · simp only [↓reduceIte] at hx ⊢; linarith
  have hrDY_ev : evalInt rDY y = (D : ℝ) * eval ω F := by
    dsimp only [rDY, uEnd, kEnd, hD_step, y]
    cases isRight <;>
      simp only [Bool.false_eq_true, ↓reduceIte, evalInt_cons, evalInt_nil, knotValD] <;>
      push_cast <;>
      (field_simp [hDR_ne]; ring)
  have hsgn_abs : (sgn : ℝ) * eval ω F = |eval ω F| ∧
      (knotValD D c.knots kEnd) ^ 2 ≤ (eval ω F) ^ 2 := by
    dsimp only [sgn, kEnd]
    cases isRight
    · simp only [Bool.false_eq_true, ↓reduceIte] at hx ⊢
      have ha0_neg : knotValD D c.knots 0 < 0 := by
        have hk0_le : c.k0Idx ≤ K := hsf.hk0_lt.le
        rw [← hak0]
        exact knotValD_strictMono hD_pos hsf.hmono 0 c.k0Idx hsf.hk0_pos hk0_le
      have hx_neg : eval ω F < 0 := hx.trans_lt ha0_neg
      refine ⟨by rw [abs_of_neg hx_neg]; push_cast; ring, ?_⟩
      have hprod : 0 ≤ (knotValD D c.knots 0 - eval ω F) * (-knotValD D c.knots 0 - eval ω F) :=
        mul_nonneg (by linarith) (by linarith)
      nlinarith
    · simp only [↓reduceIte] at hx ⊢
      have haK_pos : 0 < knotValD D c.knots K := by
        rw [← hak0]
        exact knotValD_strictMono hD_pos hsf.hmono c.k0Idx K hsf.hk0_lt le_rfl
      have hx_pos : 0 < eval ω F := haK_pos.trans_le hx
      refine ⟨by rw [abs_of_pos hx_pos]; push_cast; ring, ?_⟩
      have hprod : 0 ≤ (eval ω F - knotValD D c.knots K) * (eval ω F + knotValD D c.knots K) :=
        mul_nonneg (by linarith) (by linarith)
      nlinarith
  have hx2Sub_nn : 0 ≤ evalInt (pSub (pMul rDY rDY) [uEnd * uEnd]) y := by
    simp only [evalInt_sub, evalInt_mul, evalInt_cons, evalInt_nil, mul_zero, add_zero, hrDY_ev]
    have hu_eq : (uEnd : ℝ) = (D : ℝ) * knotValD D c.knots kEnd := by
      dsimp only [uEnd, knotValD]; field_simp [hDR_ne]
    push_cast
    rw [hu_eq]
    have hdiff : (D : ℝ) * eval ω F * ((D : ℝ) * eval ω F)
          - (D : ℝ) * knotValD D c.knots kEnd * ((D : ℝ) * knotValD D c.knots kEnd)
        = (D : ℝ) ^ 2 * ((eval ω F) ^ 2 - (knotValD D c.knots kEnd) ^ 2) := by ring
    rw [hdiff]
    exact mul_nonneg (sq_nonneg _) (sub_nonneg.2 hsgn_abs.2)
  have hMQ_nonpos : -(sharpMQ D / 2) ≤ 0 := by
    have : (0 : ℝ) ≤ ((sharpMQ D / 2 : Int) : ℝ) := by
      rw [sharpMQ_div_two hmod]; positivity
    exact neg_nonpos.2 (by exact_mod_cast this)
  have h2D2_nonpos : -(sharpMQ D / (2 * (D * D))) ≤ 0 := by
    have : (0 : ℝ) ≤ ((sharpMQ D / (2 * (D * D)) : Int) : ℝ) := by
      rw [sharpMQ_div_two_D2 hD_pos hmod]; positivity
    exact neg_nonpos.2 (by exact_mod_cast this)
  -- Unpack `checkSharpTailExt2OK` and apply diagonal dominance + Gram row subtraction:
  change checkSharpTailExt2OK cExt g0End isRight = true at hok
  dsimp only [checkSharpTailExt2OK, assembleTTailExt2] at hok
  set qTails := if isRight then c.q0cTailR else c.q0cTailL
  set tCert := if isRight then c.tailR else c.tailL
  set T0 := buildGlobalBase10 c rDY sgn
  set T1 := (List.finRange 6).foldl (fun acc q ↦
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let qy := qTails.getD q.1 []
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale (sharpMQ D / 2) qy)
    addSymEntryPMN acc1 aIdx bIdx (pScale (-sharpMQ D) qy) (pScale (-(sharpMQ D / 2)) qy)) T0
  set phi0End := c.phi0.getD kEnd 0
  set g0TailY : List Int := [g0End, 240 * D * sgn * phi0End]
  set T2 := addUpperRawPMN T1 0 0
    (pSub (pScale (sharpMQ D / (15 * (D * D))) (pMul rDY g0TailY)) [4 * sharpMQ D * phi0End])
  set T3 := addLinProd4PMN (by decide) T2 e0Vec4 (uVec4 0) [phi0End] (-4 * (sharpMQ D / 2))
  set x2SubSq := pSub (pMul rDY rDY) [uEnd * uEnd]
  set tk0 := c.tailTk0.getD sSide []
  set tk2 := c.tailTk2.getD sSide []
  set tij := c.tailTij.getD sSide []
  set tjSq := c.tailTjSq.getD sSide []
  set T4 := (List.finRange 3).foldl (fun acc k ↦
    let acc1 := addLinProd4PMN (by decide) acc e0Vec4 (tauVec4 k) [tk0.getD k.1 0]
      (-(sharpMQ D / 2))
    let acc2 := addLinProd4PMN (by decide) acc1 e0Vec4 (tauVec4 k)
      (pScale (tk2.getD k.1 0) x2SubSq) (-(sharpMQ D / (2 * (D * D))))
    (List.finRange 3).foldl (fun acc3 bSq ↦
      let stVal := (tjSq.getD k.1 []).getD bSq.1 0
      let acc4 := addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
        [-sharpMQ D * stVal]
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
      let acc5 := addUpperRawPMN acc4 1 cSq [-uk.get 1 * (sharpMQ D / 2) * stVal]
      let acc6 := addUpperRawPMN acc5 2 cSq [-uk.get 2 * (sharpMQ D / 2) * stVal]
      addUpperRawPMN acc6 3 cSq [-uk.get 3 * (sharpMQ D / 2) * stVal]) acc2) T3
  set T5 := addLinProd4PMN (by decide)
    (addLinProd4PMN (by decide)
      (addLinProd4PMN (by decide) T4 (tauVec4 0) (tauVec4 1) [tij.getD 0 0] (-(sharpMQ D / 2)))
      (tauVec4 0) (tauVec4 2) [tij.getD 1 0] (-(sharpMQ D / 2)))
    (tauVec4 1) (tauVec4 2) [tij.getD 2 0] (-(sharpMQ D / 2))
  have hRT := checkDiagDomTail_sound hok hy_nn (sharpVec10 F ω)
  have hT5_nn : 0 ≤ evalPMatN T5 (sharpVec10 F ω) y := by
    have hy0 : 0 ≤ evalInt [1] y := by simp only [evalInt_cons, evalInt_nil]; norm_num
    have hy1 : 0 ≤ evalInt [0, 1] y := by simp only [evalInt_cons, evalInt_nil]; push_cast; linarith
    have hT5e : 0 ≤ evalPMatN (addSyzExt2T cExt T5 isRight) (sharpVec10 F ω) y :=
      subGramRows_nonneg_of_res decodeRowT0 tCert.rowsT0 hy0
        (subGramRows_nonneg_of_res decodeRowT1 tCert.rowsT1 hy1 hRT)
    rwa [evalPMatN_addSyzExt2T] at hT5e
  -- Peel off `tij` (`T5 ≤ T4`):
  obtain ⟨htau1_nn, htau2_nn, _⟩ := tau_eval_nonneg F ω
  have hT5_le_T4 : evalPMatN T5 (sharpVec10 F ω) y ≤ evalPMatN T4 (sharpVec10 F ω) y := by
    have htij_nn : ∀ j : Fin 3, 0 ≤ evalInt [tij.getD j.1 0] y := fun j ↦ by
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
      exact_mod_cast hsf.htailTij_nn sSide hsSide_lt j
    have hdot0 : 0 ≤ ((tauVec4 0).get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
        + ((tauVec4 0).get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
        + ((tauVec4 0).get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
        + ((tauVec4 0).get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩ := by
      rw [dot4_tau_vec10 hunit 0 ω]; simpa [tauPoly3] using htau1_nn
    have hdot1 : 0 ≤ ((tauVec4 1).get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
        + ((tauVec4 1).get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
        + ((tauVec4 1).get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
        + ((tauVec4 1).get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩ := by
      rw [dot4_tau_vec10 hunit 1 ω]; simpa [tauPoly3] using htau2_nn
    exact (evalPMatN_addLinProd4_nonpos hunit _ (tauVec4 1) 2 _ _ ω y (htij_nn 2)
      hMQ_nonpos hdot1).trans
      ((evalPMatN_addLinProd4_nonpos hunit _ (tauVec4 0) 2 _ _ ω y (htij_nn 1)
        hMQ_nonpos hdot0).trans
        (evalPMatN_addLinProd4_nonpos hunit _ (tauVec4 0) 1 _ _ ω y (htij_nn 0)
          hMQ_nonpos hdot0))
  -- Peel off `T4 ≤ T3`:
  let stepT4 (acc : PMatN 10) (k : Fin 3) : PMatN 10 :=
    let acc1 := addLinProd4PMN (by decide) acc e0Vec4 (tauVec4 k) [tk0.getD k.1 0]
      (-(sharpMQ D / 2))
    let acc2 := addLinProd4PMN (by decide) acc1 e0Vec4 (tauVec4 k)
      (pScale (tk2.getD k.1 0) x2SubSq) (-(sharpMQ D / (2 * (D * D))))
    (List.finRange 3).foldl (fun acc3 bSq ↦
      let stVal := (tjSq.getD k.1 []).getD bSq.1 0
      let acc4 := addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
        [-sharpMQ D * stVal]
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
      let acc5 := addUpperRawPMN acc4 1 cSq [-uk.get 1 * (sharpMQ D / 2) * stVal]
      let acc6 := addUpperRawPMN acc5 2 cSq [-uk.get 2 * (sharpMQ D / 2) * stVal]
      addUpperRawPMN acc6 3 cSq [-uk.get 3 * (sharpMQ D / 2) * stVal]) acc2
  have hT4_step : ∀ (acc : PMatN 10) (k : Fin 3),
      evalPMatN (stepT4 acc k) (sharpVec10 F ω) y ≤ evalPMatN acc (sharpVec10 F ω) y :=
    fun acc k ↦ by
    dsimp only [stepT4]
    have he0_nn : 0 ≤ (e0Vec4.get 0 : ℝ) * sharpVec10 F ω ⟨0, by omega⟩
        + (e0Vec4.get 1 : ℝ) * sharpVec10 F ω ⟨1, by omega⟩
        + (e0Vec4.get 2 : ℝ) * sharpVec10 F ω ⟨2, by omega⟩
        + (e0Vec4.get 3 : ℝ) * sharpVec10 F ω ⟨3, by omega⟩ := by
      rw [dot4_e0_vec10]; norm_num
    have htk0_nn : 0 ≤ evalInt [tk0.getD k.1 0] y := by
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
      exact_mod_cast hsf.htailTk0_nn sSide hsSide_lt k
    have htk2_nn : 0 ≤ evalInt (pScale (tk2.getD k.1 0) x2SubSq) y := by
      rw [evalInt_scale]
      exact mul_nonneg (by exact_mod_cast hsf.htailTk2_nn sSide hsSide_lt k) hx2Sub_nn
    have hbSq : ∀ (acc3 : PMatN 10) (bSq : Fin 3),
        let stVal := (tjSq.getD k.1 []).getD bSq.1 0
        let acc4 := addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
          [-sharpMQ D * stVal]
        let uk := uVec4 k
        let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
        let acc5 := addUpperRawPMN acc4 1 cSq [-uk.get 1 * (sharpMQ D / 2) * stVal]
        let acc6 := addUpperRawPMN acc5 2 cSq [-uk.get 2 * (sharpMQ D / 2) * stVal]
        let acc7 := addUpperRawPMN acc6 3 cSq [-uk.get 3 * (sharpMQ D / 2) * stVal]
        evalPMatN acc7 (sharpVec10 F ω) y ≤ evalPMatN acc3 (sharpVec10 F ω) y := by
      intro acc3 bSq stVal acc4 uk cSq acc5 acc6 acc7
      have hst_nn : 0 ≤ evalInt [stVal] y := by
        simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
        exact_mod_cast hsf.htailTjSq_nn sSide hsSide_lt k bSq
      have hev_sc : ∀ cInt : Int, evalInt [cInt * stVal] y = evalInt (pScale cInt [stVal]) y :=
        fun cInt ↦ by simp only [evalInt_scale, evalInt_cons, evalInt_nil]; push_cast; ring
      dsimp only [acc7, acc6, acc5, acc4, uk, cSq]
      have heq7 : evalPMatN (addUpperRawPMN
            (addUpperRawPMN
              (addUpperRawPMN
                (addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
                  [-sharpMQ D * stVal])
                1 ⟨4 + bSq.1, by omega⟩ [-(uVec4 k).get 1 * (sharpMQ D / 2) * stVal])
              2 ⟨4 + bSq.1, by omega⟩ [-(uVec4 k).get 2 * (sharpMQ D / 2) * stVal])
            3 ⟨4 + bSq.1, by omega⟩ [-(uVec4 k).get 3 * (sharpMQ D / 2) * stVal])
          (sharpVec10 F ω) y
          = evalPMatN (addUpperRawPMN
            (addUpperRawPMN
              (addUpperRawPMN
                (addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
                  (pScale (-sharpMQ D) [stVal]))
                1 ⟨4 + bSq.1, by omega⟩ (pScale (-(uVec4 k).get 1 * (sharpMQ D / 2)) [stVal]))
              2 ⟨4 + bSq.1, by omega⟩ (pScale (-(uVec4 k).get 2 * (sharpMQ D / 2)) [stVal]))
            3 ⟨4 + bSq.1, by omega⟩ (pScale (-(uVec4 k).get 3 * (sharpMQ D / 2)) [stVal]))
          (sharpVec10 F ω) y := by
        simp only [evalPMatN_addUpperRaw, hev_sc]
      rw [heq7]
      exact eval_stjSq_step_nonpos hunit hD_pos hmod acc3 k bSq [stVal] ω y hst_nn
    rw [show List.finRange 3 = [(0 : Fin 3), 1, 2] from rfl]
    simp only [List.foldl_cons, List.foldl_nil]
    exact (hbSq _ 2).trans ((hbSq _ 1).trans ((hbSq _ 0).trans
      ((evalPMatN_addLinProd4_nonpos hunit _ e0Vec4 k _ _ ω y htk2_nn h2D2_nonpos he0_nn).trans
        (evalPMatN_addLinProd4_nonpos hunit _ e0Vec4 k _ _ ω y htk0_nn hMQ_nonpos he0_nn))))
  have hT4_le_T3 : evalPMatN T4 (sharpVec10 F ω) y ≤ evalPMatN T3 (sharpVec10 F ω) y := by
    dsimp only [T4]
    rw [show List.finRange 3 = [(0 : Fin 3), 1, 2] from rfl]
    simp only [List.foldl_cons, List.foldl_nil]
    exact (hT4_step _ 2).trans ((hT4_step _ 1).trans (hT4_step _ 0))
  have hT3_nn : 0 ≤ evalPMatN T3 (sharpVec10 F ω) y :=
    hT5_nn.trans (hT5_le_T4.trans hT4_le_T3)
  -- Evaluate `T1 = T0` via `eval_tail_q0c_step`:
  have hT1_eq : evalPMatN T1 (sharpVec10 F ω) y = evalPMatN T0 (sharpVec10 F ω) y := by
    let stepT1 (acc : PMatN 10) (q : Fin 6) : PMatN 10 :=
      let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
      let qy := qTails.getD q.1 []
      let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
      let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
      let acc1 := addUpperRawPMN acc 0 cCol (pScale (sharpMQ D / 2) qy)
      addSymEntryPMN acc1 aIdx bIdx (pScale (-sharpMQ D) qy) (pScale (-(sharpMQ D / 2)) qy)
    have hstep : ∀ (acc : PMatN 10) (q : Fin 6),
        evalPMatN (stepT1 acc q) (sharpVec10 F ω) y = evalPMatN acc (sharpVec10 F ω) y :=
      fun acc q ↦ eval_tail_q0c_step F hmod acc q (qTails.getD q.1 []) ω y
    change evalPMatN ((List.finRange 6).foldl stepT1 T0) (sharpVec10 F ω) y = _
    rw [show List.finRange 6 = [(0 : Fin 6), 1, 2, 3, 4, 5] from rfl]
    simp only [List.foldl_cons, List.foldl_nil]
    rw [hstep _ 5, hstep _ 4, hstep _ 3, hstep _ 2, hstep _ 1, hstep _ 0]
  -- Evaluate `T3` and match splines on the tail:
  obtain ⟨_, hg0_left, _, hg0_right⟩ :=
    g0FullSpline_spec hD_pos c.knots c.k0Idx K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 ha
  have hspline_tail :
      evalInt g0TailY y = 60 * (D : ℝ) * (sharpParamScale : ℝ) * sharpG0 c (eval ω F) ∧
      (phi0End : ℝ) = (sharpParamScale : ℝ) * sharpPhi0 c (eval ω F) ∧
      sharpTotalBrackets c F ω = br0Term c F ω := by
    have hbrk0 : ∀ k : Fin 3, brkTerm c F k ω = 0 := fun k ↦ by
      obtain ⟨_, hL1, _, hR1⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
        (c.phik.getD k.1 []) (c.phikB2.getD k.1 []) (c.phikB3.getD k.1 []) ha
        (hsf.hphik_0 k) (hsf.hphik_K k) (hsf.hgk_K k)
      obtain ⟨_, hL2, _, hR2⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
        (c.psik.getD k.1 []) (c.psikB2.getD k.1 []) (c.psikB3.getD k.1 []) ha
        (hsf.hpsik_0 k) (hsf.hpsik_K k) (hsf.hhk_K k)
      cases isRight
      · simp only [Bool.false_eq_true, ↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hL1 (eval ω F) hx
        obtain ⟨z3, z4⟩ := hL2 (eval ω F) hx
        unfold brkTerm sharpGk sharpPhik sharpHk sharpPsik
        dsimp only [D, K] at z1 z2 z3 z4
        rw [z1, z2, z3, z4]; ring
      · simp only [↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hR1 (eval ω F) hx
        obtain ⟨z3, z4⟩ := hR2 (eval ω F) hx
        unfold brkTerm sharpGk sharpPhik sharpHk sharpPsik
        dsimp only [D, K] at z1 z2 z3 z4
        rw [z1, z2, z3, z4]; ring
    have hbr89_0 : ∀ q : Fin 6, br89Term c F q ω = 0 := fun q ↦ by
      obtain ⟨_, hL1, _, hR1⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
        (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) [] ha
        (hsf.hphi8_0 q) (hsf.hphi8_K q) (hsf.hg8_K q)
      obtain ⟨_, hL2, _, hR2⟩ := h9FullSpline_spec hD_pos c.knots hK_pos
        (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) ha (hsf.hg8_K q) (hsf.hh9_K q)
      cases isRight
      · simp only [Bool.false_eq_true, ↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hL1 (eval ω F) hx
        have z3 := hL2 (eval ω F) hx
        unfold br89Term sharpG8 sharpPhi8 sharpH9
        dsimp only [D, K] at z1 z2 z3
        rw [z1, z2, z3]; ring
      · simp only [↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hR1 (eval ω F) hx
        have z3 := hR2 (eval ω F) hx
        unfold br89Term sharpG8 sharpPhi8 sharpH9
        dsimp only [D, K] at z1 z2 z3
        rw [z1, z2, z3]; ring
    have htot : sharpTotalBrackets c F ω = br0Term c F ω := by
      unfold sharpTotalBrackets
      rw [hbrk0 0, hbrk0 1, hbrk0 2, hbr89_0 0, hbr89_0 1, hbr89_0 2,
        hbr89_0 3, hbr89_0 4, hbr89_0 5]
      ring
    cases isRight
    · simp only [Bool.false_eq_true, ↓reduceIte] at hx
      obtain ⟨hgL, hpL⟩ := hg0_left (eval ω F) hx
      have hg_eq : sharpG0 c (eval ω F) = (1 / ((60 * (D : ℝ)) * (sharpParamScale : ℝ)))
          * evalInt g0TailY y := by
        unfold sharpG0; dsimp only [D, K] at hgL ⊢
        rw [hgL]; unfold g0PieceL
        dsimp only [g0TailY, g0End, phi0End, kEnd, sgn, y, D, K, g0]
        simp only [Bool.false_eq_true, ↓reduceIte, evalInt_cons, evalInt_nil]
        push_cast; ring
      have hp_eq : sharpPhi0 c (eval ω F) = (phi0End : ℝ) / (sharpParamScale : ℝ) := by
        unfold sharpPhi0; dsimp only [D, K, phi0End, kEnd] at hpL ⊢
        simpa using hpL
      exact ⟨by rw [hg_eq]; field_simp [hDR_ne, hSR_ne],
        by rw [hp_eq]; field_simp [hSR_ne], htot⟩
    · simp only [↓reduceIte] at hx
      obtain ⟨hgR, hpR⟩ := hg0_right (eval ω F) hx
      have hg_eq : sharpG0 c (eval ω F) = (1 / ((60 * (D : ℝ)) * (sharpParamScale : ℝ)))
          * evalInt g0TailY y := by
        unfold sharpG0; dsimp only [D, K] at hgR ⊢
        rw [hgR]; unfold g0PieceSeg
        dsimp only [g0TailY, g0End, phi0End, kEnd, sgn, y, D, K, g0]
        simp only [lt_irrefl, ↓reduceIte, evalInt_cons, evalInt_nil]
        push_cast; ring
      have hp_eq : sharpPhi0 c (eval ω F) = (phi0End : ℝ) / (sharpParamScale : ℝ) := by
        unfold sharpPhi0; dsimp only [D, K, phi0End, kEnd] at hpR ⊢
        simpa using hpR
      exact ⟨by rw [hg_eq]; field_simp [hDR_ne, hSR_ne],
        by rw [hp_eq]; field_simp [hSR_ne], htot⟩
  have hT3_eq : evalPMatN T3 (sharpVec10 F ω) y
      = (sharpMQ D : ℝ) * (sharpParamScale : ℝ)
          * (eval ω (sharpBasePolyNoMw c F) + sharpTotalBrackets c F ω - |eval ω F|) := by
    dsimp only [T3, T2]
    rw [evalPMatN_addLinProd4, dot4_e0_vec10, dot4_u_vec10 hunit 0 ω, evalPMatN_addUpperRaw]
    simp only [↓reduceIte, evalInt_sub, evalInt_scale, evalInt_mul, evalInt_cons, evalInt_nil,
      mul_zero, add_zero, sharpVec10]
    rw [hT1_eq, eval_buildGlobalBase10 c hD_pos hmod hunit rDY sgn ω y hrDY_ev]
    dsimp only [uPoly3, D]
    have hut : eval ω (u1Poly F) = eval ω (tau1 F) - 1 := by simp [u1Poly]
    have hd_hMQ := sharpMQ_div_two hmod
    have hd_15D2 := sharpMQ_div_15_D2 hD_pos hmod
    change _ = (sharpMQ D : ℝ) * (sharpParamScale : ℝ) * _
    push_cast
    rw [hut, hrDY_ev, hspline_tail.1, hspline_tail.2.1, hspline_tail.2.2, hsgn_abs.1]
    unfold br0Term
    rw [hd_hMQ, hd_15D2]
    field_simp [hDR_ne]
    ring
  rw [hT3_eq] at hT3_nn
  have hnoMw := nonneg_of_mul_nonneg_right hT3_nn (mul_pos hmq_pos hSR_pos)
  have hmw_nn := sharpMwPoly_eval_nonneg hsf F ω
  have hbase_split : eval ω (sharpBasePoly c F)
      = eval ω (sharpBasePolyNoMw c F) + eval ω (sharpMwPoly c F) := by
    unfold sharpBasePoly; simp [map_add]
  linarith

private lemma int_cone12_to_real {a b l : Int} (h : 12 * l * l ≤ a * b) :
    (12 : ℝ) * (l : ℝ) ^ 2 ≤ (a : ℝ) * (b : ℝ) := by
  rw [sq, ← mul_assoc]; exact_mod_cast h

private lemma int_cone8_to_real {a b l : Int} (h : 8 * l * l ≤ a * b) :
    (8 : ℝ) * (l : ℝ) ^ 2 ≤ (a : ℝ) * (b : ℝ) := by
  rw [sq, ← mul_assoc]; exact_mod_cast h

private lemma int_om_cone_to_real {omInt a b l : Int}
    (h : 4 * omInt * l * l ≤ sharpOmScale * a * b) :
    (4 * ((omInt : ℝ) / (sharpOmScale : ℝ))) * (l : ℝ) ^ 2 ≤ (a : ℝ) * (b : ℝ) := by
  have hpos : (0 : ℝ) < (sharpOmScale : ℝ) := by unfold sharpOmScale; norm_num
  have hR : (4 : ℝ) * (omInt : ℝ) * (l : ℝ) * (l : ℝ)
      ≤ (sharpOmScale : ℝ) * (a : ℝ) * (b : ℝ) := by exact_mod_cast h
  rw [show (4 * ((omInt : ℝ) / (sharpOmScale : ℝ))) * (l : ℝ) ^ 2
    = ((4 : ℝ) * (omInt : ℝ) * (l : ℝ) * (l : ℝ)) / (sharpOmScale : ℝ) by ring,
    div_le_iff₀ hpos]
  exact hR.trans_eq (by ring)

private lemma pLinW_cone2_nonneg {a0 b0 l0 a1 b1 l1 : Int} {c w X Y Z : ℝ}
    (hc : 0 ≤ c) (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (ha0 : 0 ≤ a0) (hb0 : 0 ≤ b0) (hl0 : c * (l0 : ℝ) ^ 2 ≤ (a0 : ℝ) * (b0 : ℝ))
    (ha1 : 0 ≤ a1) (hb1 : 0 ≤ b1) (hl1 : c * (l1 : ℝ) ^ 2 ≤ (a1 : ℝ) * (b1 : ℝ))
    (hX : 0 ≤ X) (hY : 0 ≤ Y) (hZ : ((1 / 2 : ℝ) * Z) ^ 2 ≤ c * X * Y) :
    0 ≤ evalInt (pLinW a0 a1) w * X + evalInt (pLinW b0 b1) w * Y
      - evalInt (pLinW l0 l1) w * Z := by
  have h := cone2_interp_nonneg hc hw0 hw1
    (by exact_mod_cast ha0) (by exact_mod_cast hb0) hl0
    (by exact_mod_cast ha1) (by exact_mod_cast hb1) hl1
    hX hY hZ
  rw [evalInt_pLinW, evalInt_pLinW, evalInt_pLinW]
  linarith

private lemma fin3_add1_lt10 (k : Fin 3) : k.1 + 1 < 10 :=
  Nat.lt_trans (Nat.succ_lt_succ k.2) (by decide)

private lemma fin3_add4_lt10 (k : Fin 3) : 4 + k.1 < 10 := by
  have hk := k.2; omega

private def segMatA_raw (c : SharpSOSCell) (gk : Vector (List Int) 3)
    (g8 h9 : Vector (List Int) 6) (m : ℕ) : PMatN 4 :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let gkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let psikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let h9W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
      (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)
  let xiw1W := pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)
  let lB1W := pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)
  let lB2SumW := pAdd (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0))
                      (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0))
  let lB3W := pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)
  let lBOn0 := pAdd (pScale 3 lB1W) (pAdd (pScale 2 lB2SumW) lB3W)
  let lBOn1 := pAdd (pScale 3 lB1W) lB2SumW
  let lBOn2 := lB1W
  let t0Wm := c.t0Poly.getD m []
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
  addUpperRawPMN A 2 3 (pAdd [mq * c.mw.getD 4 0] (pScale scH9 (h9W.get 5)))

private def segMatA (c : SharpSOSCell) (gk : Vector (List Int) 3)
    (g8 h9 : Vector (List Int) 6) (m : ℕ) : PMatN 4 :=
  let hMQ := sharpMQ c.knotDen / 2
  let xiw2W := pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)
  let xiw0W := pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)
  let A := addLinProd4PMN le_rfl (segMatA_raw c gk g8 h9 m) (uVec4 1) (uVec4 1) xiw2W hMQ
  addLinProd4PMN le_rfl A (uVec4 0) (uVec4 0) xiw0W hMQ

private def segMatQ1 (c : SharpSOSCell) (g0 : List Int) (m : ℕ) : PMatN 10 :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let sgn : Int := if m < c.k0Idx then -1 else 1
  let rD : List Int := [um, dm]
  let p00 := c.phi0.getD m 0; let p01 := c.phi0.getD (m + 1) 0
  let b02 := c.phi0B2.getD m 0; let b03 := c.phi0B3.getD m 0; let b04 := c.phi0B4.getD m 0
  let phi0W := pBubbleW p00 p01 b02 b03 b04
  let g0W := g0PolyW (g0.getD m 0) dm p00 p01 b02 b03 b04
  let h4_10 : 4 ≤ 10 := by decide
  let Q := buildGlobalBase10 c rD sgn
  let Q := addUpperRawPMN Q 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rD g0W)) (pScale (4 * mq) phi0W))
  addLinProd4PMN h4_10 Q e0Vec4 (uVec4 0) phi0W (-4 * hMQ)

private def segMatQ2 (c : SharpSOSCell) (gk hk : Vector (List Int) 3)
    (m : ℕ) (acc0 : PMatN 10) : PMatN 10 :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let rD : List Int := [um, dm]
  let phikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let gkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let hkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    cubPrimW ((hk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let h4_10 : 4 ≤ 10 := by decide
  (List.finRange 3).foldl (fun acc k ↦
    let pk := phikW.get k
    let brk := pAdd (pSub (pScale (mq / (6 * D2)) (pMul rD (gkW.get k)))
                          (pScale (2 * mq) pk))
                    (pScale (((k.1 + 1 : ℕ) : Int) * (mq / (12 * D))) (hkW.get k))
    let acc1 := addUpperRawPMN acc 0 ⟨k.1 + 1, fin3_add1_lt10 k⟩ brk
    let jVec : Vector Int 4 := Vector.ofFn fun u ↦ if u.1 == k.1 + 1 then 1 else 0
    addLinProd4PMN h4_10 acc1 (uVec4 0) jVec pk (-4 * hMQ)) acc0

private def segMatQ3 (c : SharpSOSCell) (g8 h9 : Vector (List Int) 6)
    (m : ℕ) (acc0 : PMatN 10) : PMatN 10 :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let scH9 := mq / (12 * D2)
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let rD : List Int := [um, dm]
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
  (List.finRange 6).foldl (fun acc q ↦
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
    let aIdx : Fin 10 := ⟨ai.1 + 1, fin3_add1_lt10 ai⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, fin3_add1_lt10 bi⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ q0cm)
    let acc2 := addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) q0cm) (pScale (-hMQ) q0cm)
    let acc3 := addSymEntryPMN acc2 aIdx bIdx p89 p89Half
    let acc4 := addUpperRawPMN acc3 1 cCol (pScale (-6 * mq) p8)
    let acc5 := addUpperRawPMN acc4 2 cCol (pScale (-6 * mq) p8)
    addUpperRawPMN acc5 3 cCol (pScale (-2 * mq) p8)) acc0

private def segMatQ4a (c : SharpSOSCell) (m : ℕ) (acc0 : PMatN 10) : PMatN 10 :=
  let mq := sharpMQ c.knotDen
  let hMQ := mq / 2
  let h4_10 : 4 ≤ 10 := by decide
  let xiw1W := pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)
  let xiw2W := pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)
  let xiw0W := pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)
  let t0Wm := c.t0Poly.getD m []
  let Q := addLinProd4PMN h4_10 acc0 e0Vec4 (tauVec4 2) xiw1W
    (-4 * ((mq / sharpOmScale) / 2) * c.omegaOp)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2) xiw2W (-8 * hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1) xiw0W (-12 * hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0) t0Wm (-4 * hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 1)
    (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) (-hMQ)
  addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 0)
    (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) (-hMQ)

private def segMatQ4b (c : SharpSOSCell) (m : ℕ) (acc0 : PMatN 10) : PMatN 10 :=
  let hMQ := sharpMQ c.knotDen / 2
  let h4_10 : 4 ≤ 10 := by decide
  let Q := addLinProd4PMN h4_10 acc0 (tauVec4 0) (tauVec4 1)
    (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2)
    (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2)
    (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0)
    (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0)
    (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) (-hMQ)
  addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2)
    (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) (-hMQ)

private def segMatQ5 (c : SharpSOSCell) (m : ℕ) (acc0 : PMatN 10) : PMatN 10 :=
  let mq := sharpMQ c.knotDen
  let hMQ := mq / 2
  let h4_10 : 4 ≤ 10 := by decide
  (List.finRange 3).foldl (fun acc k ↦
    let stkm := c.stk.getD k.1 []
    let acc1 := addLinProd4PMN h4_10 acc e0Vec4 (tauVec4 k)
      (pLinW (stkm.getD m 0) (stkm.getD (m + 1) 0)) (-hMQ)
    (List.finRange 3).foldl (fun acc2 bSq ↦
      let stArr := (c.stjSq.getD k.1 []).getD bSq.1 []
      let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
      let acc3 := addUpperRawPMN acc2 ⟨bSq.1 + 1, fin3_add1_lt10 bSq⟩
        ⟨bSq.1 + 1, fin3_add1_lt10 bSq⟩ (pScale (-mq) pSt)
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, fin3_add4_lt10 bSq⟩
      let acc4 := addUpperRawPMN acc3 1 cSq (pScale (-uk.get 1 * hMQ) pSt)
      let acc5 := addUpperRawPMN acc4 2 cSq (pScale (-uk.get 2 * hMQ) pSt)
      addUpperRawPMN acc5 3 cSq (pScale (-uk.get 3 * hMQ) pSt)) acc1) acc0

private def segMatQ6 (c : SharpSOSCell) (m : ℕ) (acc0 : PMatN 10) : PMatN 10 :=
  let hMQ := sharpMQ c.knotDen / 2
  let h4_10 : 4 ≤ 10 := by decide
  let sij0 := c.stij.getD 0 []; let sij1 := c.stij.getD 1 []; let sij2 := c.stij.getD 2 []
  let Q := addLinProd4PMN h4_10 acc0 (tauVec4 0) (tauVec4 1)
    (pLinW (sij0.getD m 0) (sij0.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 2)
    (pLinW (sij1.getD m 0) (sij1.getD (m + 1) 0)) (-hMQ)
  addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2)
    (pLinW (sij2.getD m 0) (sij2.getD (m + 1) 0)) (-hMQ)

private lemma checkSharpSegExt2OK_eq (cExt : SharpSOSCellExt2) (g0 : List Int)
    (gk hk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6) (m : ℕ) :
    checkSharpSegExt2OK cExt g0 gk hk g8 h9 m =
      (let c := cExt.base
       let seg := c.segs.getD m ⟨[], [], [], [], [], []⟩
       let A := segMatA c gk g8 h9 m
       let RA := subGramRows (subGramRows A [1] decodeRowA0 seg.rowsA0)
         [0, 1, -1] decodeRowA1 seg.rowsA1
       let okA := checkDiagDomSeg RA seg.rBarA
       let Q := addSyzExt2Q cExt (segMatQ6 c m (segMatQ5 c m (segMatQ4b c m (segMatQ4a c m
         (segMatQ3 c g8 h9 m (segMatQ2 c gk hk m (segMatQ1 c g0 m))))))) m
       let RQ := subGramRows (subGramRows Q [1] decodeRowQ0 seg.rowsQ0)
         [0, 1, -1] decodeRowQ1 seg.rowsQ1
       okA && checkDiagDomSeg RQ seg.rBarQ) := rfl

private lemma eval_segMatA_raw_pt (c : SharpSOSCell) (gk : Vector (List Int) 3)
    (g8 h9 : Vector (List Int) 6) (m : ℕ) {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (i : Fin d) (ω : Fin d → ℝ) (w : ℝ) :
    let D : Int := c.knotDen
    let mq := sharpMQ D
    let hMQ := mq / 2
    let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
    let scH9 := mq / (12 * (D * D))
    let scGk := mq / (24 * D)
    let gkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
      let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
      cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) (b3.getD m 0)
    let psikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
      let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
      pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
    let h9W : Vector (List Int) 6 := Vector.ofFn fun q ↦
      let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
      h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
        (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)
    let xiw1W := pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)
    let lB1W := pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)
    let lB2SumW := pAdd (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0))
                        (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0))
    let lB3W := pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)
    let lBOn0 := pAdd (pScale 3 lB1W) (pAdd (pScale 2 lB2SumW) lB3W)
    let lBOn1 := pAdd (pScale 3 lB1W) lB2SumW
    let lBOn2 := lB1W
    let t0Wm := c.t0Poly.getD m []
    evalPMatN (segMatA_raw c gk g8 h9 m) (sharpVec4 F i ω) w
      = (mq : ℝ) * evalInt t0Wm w * (eval ω (pderiv i F)) ^ 2
        + 2 * evalInt (pSub (pScale hMQ (pSub lBOn0 (psikW.get 0))) (pScale scGk (gkW.get 0))) w
            * (eval ω (pderiv i F) * eval ω (pderiv i (J2 (gaussE d) F)))
        + 2 * evalInt (pSub (pScale hMQ (pSub lBOn1 (psikW.get 1))) (pScale scGk (gkW.get 1))) w
            * (eval ω (pderiv i F) * eval ω (pderiv i (J4c (gaussE d) F)))
        + 2 * evalInt (pSub (pScale hMQ (pSub lBOn2 (psikW.get 2))) (pScale scGk (gkW.get 2))) w
            * (eval ω (pderiv i F) * eval ω (pderiv i (J6 (gaussE d) F)))
        + evalInt (pAdd [mq * c.mw.getD 0 0]
            (pAdd (pScale (2 * scH9) (h9W.get 0)) (pScale mq xiw1W))) w
            * (eval ω (pderiv i (J2 (gaussE d) F))) ^ 2
        + evalInt (pAdd [mq * c.mw.getD 2 0] (pScale (2 * scH9) (h9W.get 1))) w
            * (eval ω (pderiv i (J4c (gaussE d) F))) ^ 2
        + evalInt (pAdd [mq * c.mw.getD 5 0] (pScale (2 * scH9) (h9W.get 2))) w
            * (eval ω (pderiv i (J6 (gaussE d) F))) ^ 2
        + 2 * evalInt (pAdd [mq * c.mw.getD 1 0] (pScale scH9 (h9W.get 3))) w
            * (eval ω (pderiv i (J2 (gaussE d) F)) * eval ω (pderiv i (J4c (gaussE d) F)))
        + 2 * evalInt (pAdd [mq * c.mw.getD 3 0] (pScale scH9 (h9W.get 4))) w
            * (eval ω (pderiv i (J2 (gaussE d) F)) * eval ω (pderiv i (J6 (gaussE d) F)))
        + 2 * evalInt (pAdd [mq * c.mw.getD 4 0] (pScale scH9 (h9W.get 5))) w
            * (eval ω (pderiv i (J4c (gaussE d) F)) * eval ω (pderiv i (J6 (gaussE d) F))) := by
  intro D mq hMQ dm scH9 scGk gkW psikW h9W xiw1W lB1W lB2SumW lB3W lBOn0 lBOn1 lBOn2 t0Wm
  unfold segMatA_raw
  simp only [evalPMatN_addUpperRaw, evalPMatN_zero, ↓reduceIte,
    show (0 : Fin 4) ≠ 1 by decide, show (0 : Fin 4) ≠ 2 by decide,
    show (0 : Fin 4) ≠ 3 by decide, show (1 : Fin 4) ≠ 2 by decide,
    show (1 : Fin 4) ≠ 3 by decide, show (2 : Fin 4) ≠ 3 by decide,
    evalInt_scale, sharpVec4]
  ring

private lemma eval_segMatA_sum {c : SharpSOSCell}
    (hD_pos : 0 < (c.knotDen : Int)) (hmod : (c.knotDen : Int) % 20 = 0)
    (gk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6) (m : ℕ)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) (w : ℝ)
    (hgk_ev : ∀ j : Fin 3,
      let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
      let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
      evalInt (cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpGk c j (eval ω F))
    (hpsik_ev : ∀ j : Fin 3,
      let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0) w
        = (sharpParamScale : ℝ) * sharpPsik c j (eval ω F))
    (hh9_ev : ∀ q : Fin 6,
      let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
      let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
      evalInt (h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
        (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)) w
        = 12 * (c.knotDen : ℝ) * (c.knotDen : ℝ) * (sharpParamScale : ℝ)
            * sharpH9 c q (eval ω F)) :
    (∑ i : Fin d, evalPMatN (segMatA c gk g8 h9 m) (sharpVec4 F i ω) w)
      = (sharpMQ c.knotDen : ℝ) * (sharpParamScale : ℝ)
          * (eval ω (sharpMwPoly c F)
            - (sharpGk c 0 (eval ω F) + sharpPsik c 0 (eval ω F)) * eval ω (gam F (jPoly3 F 0))
            - (sharpGk c 1 (eval ω F) + sharpPsik c 1 (eval ω F)) * eval ω (gam F (jPoly3 F 1))
            - (sharpGk c 2 (eval ω F) + sharpPsik c 2 (eval ω F)) * eval ω (gam F (jPoly3 F 2))
            + 2 * sharpH9 c 0 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 0).1) (jPoly3 F (quadPairAB 0).2))
            + 2 * sharpH9 c 1 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 1).1) (jPoly3 F (quadPairAB 1).2))
            + 2 * sharpH9 c 2 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 2).1) (jPoly3 F (quadPairAB 2).2))
            + 2 * sharpH9 c 3 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 3).1) (jPoly3 F (quadPairAB 3).2))
            + 2 * sharpH9 c 4 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 4).1) (jPoly3 F (quadPairAB 4).2))
            + 2 * sharpH9 c 5 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 5).1) (jPoly3 F (quadPairAB 5).2)))
        + (sharpMQ c.knotDen : ℝ)
          * (4 * eval ω (tau1 F) * evalInt (c.t0Poly.getD m []) w
            + evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
                * eval ω (gam (u3Poly F) (u3Poly F))
            + evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
                * eval ω (gam (u2Poly F) (u2Poly F))
            + evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
                * eval ω (gam (u1Poly F) (u1Poly F))
            + evalInt (pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)) w
                * eval ω (gam F (u1Poly F))
            + (evalInt (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0)) w
                + evalInt (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0)) w)
                * eval ω (gam F (u2Poly F))
            + evalInt (pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)) w
                * eval ω (gam F (u3Poly F))) := by
  have hDR_pos : (0 : ℝ) < (c.knotDen : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (c.knotDen : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_ne : (sharpParamScale : ℝ) ≠ 0 := by unfold sharpParamScale; norm_num
  have hpt : ∀ i : Fin d,
      evalPMatN (segMatA c gk g8 h9 m) (sharpVec4 F i ω) w
        = evalPMatN (segMatA_raw c gk g8 h9 m) (sharpVec4 F i ω) w
          + 2 * ((sharpMQ c.knotDen / 2 : Int) : ℝ)
              * evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
              * (eval ω (pderiv i (u2Poly F))) ^ 2
          + 2 * ((sharpMQ c.knotDen / 2 : Int) : ℝ)
              * evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
              * (eval ω (pderiv i (u1Poly F))) ^ 2 := fun i ↦ by
    unfold segMatA
    rw [evalPMatN_addLinProd4, dot4_u0_vec4 hunit i ω,
        evalPMatN_addLinProd4, dot4_u1_vec4 hunit i ω]
    ring
  have hsum_rw : (∑ i : Fin d, evalPMatN (segMatA c gk g8 h9 m) (sharpVec4 F i ω) w)
      = ∑ i : Fin d, _ := Finset.sum_congr rfl fun i _ ↦ by
    rw [hpt i, eval_segMatA_raw_pt]
  rw [hsum_rw]
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
  have hgam_p (P Q : MvPolynomial (Fin d) ℝ) :
      (∑ i : Fin d, eval ω (pderiv i P) * eval ω (pderiv i Q)) = eval ω (gam P Q) := by
    unfold gam; simp [map_sum, map_mul]
  have hgam_s (P : MvPolynomial (Fin d) ℝ) :
      (∑ i : Fin d, (eval ω (pderiv i P)) ^ 2) = eval ω (gam P P) := by
    unfold gam; simp [map_sum, map_mul, sq]
  have hgam_F : eval ω (gam F F) = 4 * eval ω (tau1 F) := by
    unfold tau1; simp [map_mul, eval_C]
  rw [hgam_s F, hgam_F, hgam_p F _, hgam_p F _, hgam_p F _,
    hgam_s (J2 (gaussE d) F), hgam_s (J4c (gaussE d) F), hgam_s (J6 (gaussE d) F),
    hgam_p (J2 (gaussE d) F) (J4c (gaussE d) F),
    hgam_p (J2 (gaussE d) F) (J6 (gaussE d) F),
    hgam_p (J4c (gaussE d) F) (J6 (gaussE d) F),
    hgam_s (u2Poly F), hgam_s (u1Poly F)]
  have hmw_ev : eval ω (sharpMwPoly c F)
      = ((c.mw.getD 0 0 : ℝ) * eval ω (gam (J2 (gaussE d) F) (J2 (gaussE d) F))
        + 2 * (c.mw.getD 1 0 : ℝ) * eval ω (gam (J2 (gaussE d) F) (J4c (gaussE d) F))
        + (c.mw.getD 2 0 : ℝ) * eval ω (gam (J4c (gaussE d) F) (J4c (gaussE d) F))
        + 2 * (c.mw.getD 3 0 : ℝ) * eval ω (gam (J2 (gaussE d) F) (J6 (gaussE d) F))
        + 2 * (c.mw.getD 4 0 : ℝ) * eval ω (gam (J4c (gaussE d) F) (J6 (gaussE d) F))
        + (c.mw.getD 5 0 : ℝ) * eval ω (gam (J6 (gaussE d) F) (J6 (gaussE d) F)))
        / (sharpParamScale : ℝ) := by
    unfold sharpMwPoly; simp only [map_add, map_mul, eval_C]; ring
  have hu1_g : eval ω (gam F (u1Poly F))
      = 3 * eval ω (gam F (J2 (gaussE d) F)) + 3 * eval ω (gam F (J4c (gaussE d) F))
        + eval ω (gam F (J6 (gaussE d) F)) := by
    rw [gam_F_u1_eq_J hunit]; simp [map_add, map_mul, map_ofNat]
  have hu2_g : eval ω (gam F (u2Poly F))
      = 2 * eval ω (gam F (J2 (gaussE d) F)) + eval ω (gam F (J4c (gaussE d) F)) := by
    rw [gam_F_u2_eq_J hunit]; simp [map_add, map_mul, map_ofNat]
  have hu3_g : eval ω (gam F (u3Poly F)) = eval ω (gam F (J2 (gaussE d) F)) :=
    by rw [gam_F_u3_eq_J hunit]
  have hu3_self : eval ω (gam (u3Poly F) (u3Poly F))
      = eval ω (gam (J2 (gaussE d) F) (J2 (gaussE d) F)) := by rw [u3Poly_eq hunit]
  rw [hmw_ev, hu1_g, hu2_g, hu3_g, hu3_self]
  dsimp only [jPoly3, quadPairAB]
  simp only [vec_get_ofFn, evalInt_add, evalInt_sub, evalInt_scale, evalInt_cons, evalInt_nil,
    mul_zero, add_zero]
  have g0e := hgk_ev 0; have g1e := hgk_ev 1; have g2e := hgk_ev 2
  have p0e := hpsik_ev 0; have p1e := hpsik_ev 1; have p2e := hpsik_ev 2
  have h90 := hh9_ev 0; have h91 := hh9_ev 1; have h92 := hh9_ev 2
  have h93 := hh9_ev 3; have h94 := hh9_ev 4; have h95 := hh9_ev 5
  dsimp only [] at g0e g1e g2e p0e p1e p2e h90 h91 h92 h93 h94 h95
  rw [g0e, g1e, g2e, p0e, p1e, p2e, h90, h91, h92, h93, h94, h95]
  have hd_hMQ := sharpMQ_div_two hmod
  have hd_24D := sharpMQ_div_24_D hD_pos hmod
  have hd_12D2 := sharpMQ_div_12_D2 hD_pos hmod
  push_cast at hd_hMQ hd_24D hd_12D2 ⊢
  rw [hd_hMQ, hd_24D, hd_12D2]
  field_simp [hDR_ne, hSR_ne]
  ring

private lemma eval_segMatQ1 {c : SharpSOSCell}
    (hD_pos : 0 < (c.knotDen : Int)) (hmod : (c.knotDen : Int) % 20 = 0)
    (g0 : List Int) (m : ℕ)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) (w : ℝ)
    (hrD_ev : evalInt [c.knots.getD m 0, c.knots.getD (m + 1) 0 - c.knots.getD m 0] w
      = (c.knotDen : ℝ) * eval ω F)
    (hsgn_abs : (Int.cast (if m < c.k0Idx then (-1 : Int) else 1) : ℝ) * eval ω F
      = |eval ω F|)
    (hg0W_ev : evalInt (g0PolyW (g0.getD m 0)
        (c.knots.getD (m + 1) 0 - c.knots.getD m 0)
        (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
        (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = 60 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpG0 c (eval ω F))
    (hphi0W_ev : evalInt (pBubbleW (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
        (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = (sharpParamScale : ℝ) * sharpPhi0 c (eval ω F)) :
    evalPMatN (segMatQ1 c g0 m) (sharpVec10 F ω) w
      = (sharpMQ c.knotDen : ℝ) * (sharpParamScale : ℝ)
          * (eval ω (sharpBasePolyNoMw c F) + br0Term c F ω - |eval ω F|) := by
  have hDR_pos : (0 : ℝ) < (c.knotDen : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (c.knotDen : ℝ) ≠ 0 := hDR_pos.ne'
  unfold segMatQ1
  rw [evalPMatN_addLinProd4, dot4_e0_vec10, dot4_u_vec10 hunit 0 ω, evalPMatN_addUpperRaw]
  simp only [↓reduceIte, evalInt_sub, evalInt_scale, evalInt_mul, sharpVec10]
  rw [eval_buildGlobalBase10 c hD_pos hmod hunit _ _ ω w hrD_ev]
  dsimp only [uPoly3]
  have hut : eval ω (u1Poly F) = eval ω (tau1 F) - 1 := by simp [u1Poly]
  rw [hut, hrD_ev, hg0W_ev, hphi0W_ev, hsgn_abs]
  unfold br0Term
  have hd_hMQ := sharpMQ_div_two hmod
  have hd_15D2 := sharpMQ_div_15_D2 hD_pos hmod
  change _ = (sharpMQ c.knotDen : ℝ) * (sharpParamScale : ℝ) * _
  push_cast at hd_hMQ hd_15D2 ⊢
  rw [hd_hMQ, hd_15D2]
  field_simp [hDR_ne]
  ring

private lemma eval_segMatQ2 {c : SharpSOSCell}
    (hD_pos : 0 < (c.knotDen : Int)) (hmod : (c.knotDen : Int) % 20 = 0)
    (gk hk : Vector (List Int) 3) (m : ℕ) (acc0 : PMatN 10)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) (w : ℝ)
    (hrD_ev : evalInt [c.knots.getD m 0, c.knots.getD (m + 1) 0 - c.knots.getD m 0] w
      = (c.knotDen : ℝ) * eval ω F)
    (hphik_ev : ∀ j : Fin 3,
      let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
      let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
      evalInt (cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpGk c j (eval ω F) ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0) w
        = (sharpParamScale : ℝ) * sharpPhik c j (eval ω F))
    (hhk_ev : ∀ j : Fin 3,
      let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
      let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
      evalInt (cubPrimW ((hk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpHk c j (eval ω F)) :
    evalPMatN (segMatQ2 c gk hk m acc0) (sharpVec10 F ω) w
      = evalPMatN acc0 (sharpVec10 F ω) w
        + (sharpMQ c.knotDen : ℝ) * (sharpParamScale : ℝ)
          * ((-4 * eval ω (tau1 F) * sharpPhik c 0 (eval ω F)
                + 4 * eval ω F * sharpGk c 0 (eval ω F) + 2 * sharpHk c 0 (eval ω F))
              * eval ω (jPoly3 F 0)
            + (-4 * eval ω (tau1 F) * sharpPhik c 1 (eval ω F)
                + 4 * eval ω F * sharpGk c 1 (eval ω F) + 4 * sharpHk c 1 (eval ω F))
              * eval ω (jPoly3 F 1)
            + (-4 * eval ω (tau1 F) * sharpPhik c 2 (eval ω F)
                + 4 * eval ω F * sharpGk c 2 (eval ω F) + 6 * sharpHk c 2 (eval ω F))
              * eval ω (jPoly3 F 2)) := by
  unfold segMatQ2
  have hpk : ∀ k : Fin 3,
      evalInt ((Vector.ofFn fun j : Fin 3 ↦
        let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
        pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0).get k) w
      = (sharpParamScale : ℝ) * sharpPhik c k (eval ω F) := fun k ↦ by
    rw [vec_get_ofFn]; exact (hphik_ev k).2
  have hgk : ∀ k : Fin 3,
      evalInt ((Vector.ofFn fun j : Fin 3 ↦
        let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
        let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
        cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
          (b2.getD m 0) (b3.getD m 0)).get k) w
      = 12 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpGk c k (eval ω F) := fun k ↦ by
    rw [vec_get_ofFn]; exact (hphik_ev k).1
  have hhk : ∀ k : Fin 3,
      evalInt ((Vector.ofFn fun j : Fin 3 ↦
        let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
        let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
        cubPrimW ((hk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
          (b2.getD m 0) (b3.getD m 0)).get k) w
      = 12 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpHk c k (eval ω F) := fun k ↦ by
    rw [vec_get_ofFn]; exact hhk_ev k
  rw [show List.finRange 3 = [(0 : Fin 3), 1, 2] from rfl]
  simp only [List.foldl_cons, List.foldl_nil]
  rw [eval_seg_brk_step hunit hD_pos hmod _ 2 _ _ _ _ ω w hrD_ev (hpk 2) (hgk 2) (hhk 2),
      eval_seg_brk_step hunit hD_pos hmod _ 1 _ _ _ _ ω w hrD_ev (hpk 1) (hgk 1) (hhk 1),
      eval_seg_brk_step hunit hD_pos hmod _ 0 _ _ _ _ ω w hrD_ev (hpk 0) (hgk 0) (hhk 0)]
  simp only [Fin.val_zero, Fin.val_one, Fin.val_two, Nat.cast_zero, Nat.cast_one, Nat.cast_ofNat]
  ring

private lemma eval_segMatQ3 {c : SharpSOSCell}
    (hD_pos : 0 < (c.knotDen : Int)) (hmod : (c.knotDen : Int) % 20 = 0)
    (g8 h9 : Vector (List Int) 6) (m : ℕ) (acc0 : PMatN 10)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) (w : ℝ)
    (hrD_ev : evalInt [c.knots.getD m 0, c.knots.getD (m + 1) 0 - c.knots.getD m 0] w
      = (c.knotDen : ℝ) * eval ω F)
    (h89_ev : ∀ q : Fin 6,
      let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
      let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
      evalInt (cubPrimW ((g8.get q).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) 0) w
        = 12 * (c.knotDen : ℝ) * (sharpParamScale : ℝ) * sharpG8 c q (eval ω F) ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0 0) w
        = (sharpParamScale : ℝ) * sharpPhi8 c q (eval ω F) ∧
      evalInt (h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
        (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)) w
        = 12 * (c.knotDen : ℝ) * (c.knotDen : ℝ) * (sharpParamScale : ℝ)
            * sharpH9 c q (eval ω F)) :
    evalPMatN (segMatQ3 c g8 h9 m acc0) (sharpVec10 F ω) w
      = evalPMatN acc0 (sharpVec10 F ω) w
        + (sharpMQ c.knotDen : ℝ) * (sharpParamScale : ℝ)
          * ((-4 * eval ω (tau1 F) * sharpPhi8 c 0 (eval ω F)
                + 4 * eval ω F * sharpG8 c 0 (eval ω F)
                - (quadEig6 0 : ℝ) * sharpH9 c 0 (eval ω F))
              * (eval ω (jPoly3 F (quadPairAB 0).1) * eval ω (jPoly3 F (quadPairAB 0).2))
            + (-4 * eval ω (tau1 F) * sharpPhi8 c 1 (eval ω F)
                + 4 * eval ω F * sharpG8 c 1 (eval ω F)
                - (quadEig6 1 : ℝ) * sharpH9 c 1 (eval ω F))
              * (eval ω (jPoly3 F (quadPairAB 1).1) * eval ω (jPoly3 F (quadPairAB 1).2))
            + (-4 * eval ω (tau1 F) * sharpPhi8 c 2 (eval ω F)
                + 4 * eval ω F * sharpG8 c 2 (eval ω F)
                - (quadEig6 2 : ℝ) * sharpH9 c 2 (eval ω F))
              * (eval ω (jPoly3 F (quadPairAB 2).1) * eval ω (jPoly3 F (quadPairAB 2).2))
            + (-4 * eval ω (tau1 F) * sharpPhi8 c 3 (eval ω F)
                + 4 * eval ω F * sharpG8 c 3 (eval ω F)
                - (quadEig6 3 : ℝ) * sharpH9 c 3 (eval ω F))
              * (eval ω (jPoly3 F (quadPairAB 3).1) * eval ω (jPoly3 F (quadPairAB 3).2))
            + (-4 * eval ω (tau1 F) * sharpPhi8 c 4 (eval ω F)
                + 4 * eval ω F * sharpG8 c 4 (eval ω F)
                - (quadEig6 4 : ℝ) * sharpH9 c 4 (eval ω F))
              * (eval ω (jPoly3 F (quadPairAB 4).1) * eval ω (jPoly3 F (quadPairAB 4).2))
            + (-4 * eval ω (tau1 F) * sharpPhi8 c 5 (eval ω F)
                + 4 * eval ω F * sharpG8 c 5 (eval ω F)
                - (quadEig6 5 : ℝ) * sharpH9 c 5 (eval ω F))
              * (eval ω (jPoly3 F (quadPairAB 5).1) * eval ω (jPoly3 F (quadPairAB 5).2))) := by
  unfold segMatQ3
  let D : Int := c.knotDen
  let mq := sharpMQ D
  let hMQ := mq / 2
  let scH9 := mq / (12 * (D * D))
  let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
  let rD : List Int := [c.knots.getD m 0, dm]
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
  let stepQ3 (acc : PMatN 10) (q : Fin 6) : PMatN 10 :=
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let q0cm := (c.q0cW.getD q.1 []).getD m []
    let p8 := phi8W.get q
    let eig := quadEig6 q
    let p89 := pSub (pSub (pScale (mq / (3 * (D * D))) (pMul rD (g8W.get q))) (pScale (4 * mq) p8))
                    (pScale (eig * scH9) (h9W.get q))
    let p89Half := pSub (pSub (pScale (mq / (6 * (D * D))) (pMul rD (g8W.get q)))
                        (pScale (2 * mq) p8)) (pScale ((eig / 2) * scH9) (h9W.get q))
    let aIdx : Fin 10 := ⟨ai.1 + 1, fin3_add1_lt10 ai⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, fin3_add1_lt10 bi⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ q0cm)
    let acc2 := addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) q0cm) (pScale (-hMQ) q0cm)
    let acc3 := addSymEntryPMN acc2 aIdx bIdx p89 p89Half
    let acc4 := addUpperRawPMN acc3 1 cCol (pScale (-6 * mq) p8)
    let acc5 := addUpperRawPMN acc4 2 cCol (pScale (-6 * mq) p8)
    addUpperRawPMN acc5 3 cCol (pScale (-2 * mq) p8)
  have hstep : ∀ (acc : PMatN 10) (q : Fin 6),
      evalPMatN (stepQ3 acc q) (sharpVec10 F ω) w
        = evalPMatN acc (sharpVec10 F ω) w
          + (sharpMQ D : ℝ) * (sharpParamScale : ℝ)
            * (-4 * eval ω (tau1 F) * sharpPhi8 c q (eval ω F)
                + 4 * eval ω F * sharpG8 c q (eval ω F)
                - (quadEig6 q : ℝ) * sharpH9 c q (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB q).1) * eval ω (jPoly3 F (quadPairAB q).2)) :=
    fun acc q ↦ eval_seg_q89_step F hD_pos hmod acc q rD ((c.q0cW.getD q.1 []).getD m [])
      (phi8W.get q) (g8W.get q) (h9W.get q) ω w hunit hrD_ev
      (by dsimp only [phi8W]; rw [vec_get_ofFn]; exact (h89_ev q).2.1)
      (by dsimp only [g8W, dm]; rw [vec_get_ofFn]; exact (h89_ev q).1)
      (by dsimp only [h9W, dm]; rw [vec_get_ofFn]; exact (h89_ev q).2.2)
  change evalPMatN ((List.finRange 6).foldl stepQ3 acc0) (sharpVec10 F ω) w = _
  rw [show List.finRange 6 = [(0 : Fin 6), 1, 2, 3, 4, 5] from rfl]
  simp only [List.foldl_cons, List.foldl_nil]
  rw [hstep _ 5, hstep _ 4, hstep _ 3, hstep _ 2, hstep _ 1, hstep _ 0]
  dsimp only [D]
  ring

private lemma eval_segMatQ4a {c : SharpSOSCell} (hmod : (c.knotDen : Int) % 20 = 0)
    (m : ℕ) (acc0 : PMatN 10) {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (ω : Fin d → ℝ) (w : ℝ) :
    evalPMatN (segMatQ4a c m acc0) (sharpVec10 F ω) w
      = evalPMatN acc0 (sharpVec10 F ω) w
        - (sharpMQ c.knotDen : ℝ)
          * (4 * ((c.omegaOp : ℝ) / (sharpOmScale : ℝ)) * eval ω (tau3 F)
              * evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
            + 8 * eval ω (tau2 F) * eval ω (tau3 F)
                * evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
            + 12 * eval ω (tau1 F) * eval ω (tau2 F)
                * evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
            + 4 * eval ω (tau1 F) * evalInt (c.t0Poly.getD m []) w
            + evalInt (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) w * eval ω (tau2 F)
            + evalInt (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) w * (eval ω (tau1 F)) ^ 2) := by
  have homS_ne : (sharpOmScale : ℝ) ≠ 0 := by unfold sharpOmScale; norm_num
  unfold segMatQ4a
  repeat rw [evalPMatN_addLinProd4]
  rw [dot4_e0_vec10, dot4_tau_vec10 hunit 0 ω, dot4_tau_vec10 hunit 1 ω, dot4_tau_vec10 hunit 2 ω]
  dsimp only [tauPoly3]
  have hd_hMQ := sharpMQ_div_two hmod
  have hd_om := sharpMQ_div_two_om hmod
  push_cast at hd_hMQ hd_om ⊢
  rw [hd_hMQ, hd_om]
  field_simp [homS_ne]
  ring

private lemma eval_segMatQ4b {c : SharpSOSCell} (hmod : (c.knotDen : Int) % 20 = 0)
    (m : ℕ) (acc0 : PMatN 10) {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hunit : gaussE d (F ^ 2) = 1) (ω : Fin d → ℝ) (w : ℝ) :
    evalPMatN (segMatQ4b c m acc0) (sharpVec10 F ω) w
      = evalPMatN acc0 (sharpVec10 F ω) w
        - (sharpMQ c.knotDen : ℝ)
          * (evalInt (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) w
              * (eval ω (tau1 F) * eval ω (tau2 F))
            + evalInt (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) w * eval ω (tau3 F)
            + evalInt (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) w
                * (eval ω (tau2 F) * eval ω (tau3 F))
            + evalInt (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) w * eval ω (tau1 F)
            + evalInt (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) w * eval ω (tau1 F)
            + evalInt (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) w * eval ω (tau3 F)) := by
  unfold segMatQ4b
  repeat rw [evalPMatN_addLinProd4]
  rw [dot4_e0_vec10, dot4_tau_vec10 hunit 0 ω, dot4_tau_vec10 hunit 1 ω, dot4_tau_vec10 hunit 2 ω]
  dsimp only [tauPoly3]
  have hd_hMQ := sharpMQ_div_two hmod
  push_cast at hd_hMQ ⊢
  rw [hd_hMQ]
  ring

private lemma eval_segMatQ5_le {c : SharpSOSCell} (hsf : SharpCellShapeFacts c)
    {m : ℕ} (hm : m < c.knots.length - 1) (acc0 : PMatN 10)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    evalPMatN (segMatQ5 c m acc0) (sharpVec10 F ω) w ≤ evalPMatN acc0 (sharpVec10 F ω) w := by
  have hD_pos : 0 < (c.knotDen : Int) := hsf.hD
  have hmod : (c.knotDen : Int) % 20 = 0 := hsf.hmod
  have hMQ_nonpos : -(sharpMQ c.knotDen / 2) ≤ 0 := by
    have : (0 : ℝ) ≤ ((sharpMQ c.knotDen / 2 : Int) : ℝ) := by
      rw [sharpMQ_div_two hmod]; unfold sharpMQ; push_cast; positivity
    exact neg_nonpos.2 (by exact_mod_cast this)
  have he0_nn : 0 ≤ (e0Vec4.get 0 : ℝ) * sharpVec10 F ω ⟨0, by decide⟩
      + (e0Vec4.get 1 : ℝ) * sharpVec10 F ω ⟨1, by decide⟩
      + (e0Vec4.get 2 : ℝ) * sharpVec10 F ω ⟨2, by decide⟩
      + (e0Vec4.get 3 : ℝ) * sharpVec10 F ω ⟨3, by decide⟩ := by
    rw [dot4_e0_vec10]; norm_num
  have hm_le : m ≤ c.knots.length - 1 := hm.le
  have hm1_le : m + 1 ≤ c.knots.length - 1 := hm
  let mq := sharpMQ c.knotDen
  let hMQ := mq / 2
  let stepQ5 (acc : PMatN 10) (k : Fin 3) : PMatN 10 :=
    let stkm := c.stk.getD k.1 []
    let acc1 := addLinProd4PMN (by decide) acc e0Vec4 (tauVec4 k)
      (pLinW (stkm.getD m 0) (stkm.getD (m + 1) 0)) (-hMQ)
    (List.finRange 3).foldl (fun acc2 bSq ↦
      let stArr := (c.stjSq.getD k.1 []).getD bSq.1 []
      let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
      let acc3 := addUpperRawPMN acc2 ⟨bSq.1 + 1, fin3_add1_lt10 bSq⟩
        ⟨bSq.1 + 1, fin3_add1_lt10 bSq⟩ (pScale (-mq) pSt)
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, fin3_add4_lt10 bSq⟩
      let acc4 := addUpperRawPMN acc3 1 cSq (pScale (-uk.get 1 * hMQ) pSt)
      let acc5 := addUpperRawPMN acc4 2 cSq (pScale (-uk.get 2 * hMQ) pSt)
      addUpperRawPMN acc5 3 cSq (pScale (-uk.get 3 * hMQ) pSt)) acc1
  have hstep5 : ∀ (acc : PMatN 10) (k : Fin 3),
      evalPMatN (stepQ5 acc k) (sharpVec10 F ω) w ≤ evalPMatN acc (sharpVec10 F ω) w :=
    fun acc k ↦ by
    dsimp only [stepQ5]
    have hstk_nn := evalInt_pLinW_nonneg (hsf.hstk_nn k m hm_le)
      (hsf.hstk_nn k (m + 1) hm1_le) hw0 hw1
    have hbSq : ∀ (acc2 : PMatN 10) (bSq : Fin 3),
        let stArr := (c.stjSq.getD k.1 []).getD bSq.1 []
        let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
        let acc3 := addUpperRawPMN acc2 ⟨bSq.1 + 1, fin3_add1_lt10 bSq⟩
          ⟨bSq.1 + 1, fin3_add1_lt10 bSq⟩ (pScale (-mq) pSt)
        let uk := uVec4 k
        let cSq : Fin 10 := ⟨4 + bSq.1, fin3_add4_lt10 bSq⟩
        let acc4 := addUpperRawPMN acc3 1 cSq (pScale (-uk.get 1 * hMQ) pSt)
        let acc5 := addUpperRawPMN acc4 2 cSq (pScale (-uk.get 2 * hMQ) pSt)
        let acc6 := addUpperRawPMN acc5 3 cSq (pScale (-uk.get 3 * hMQ) pSt)
        evalPMatN acc6 (sharpVec10 F ω) w ≤ evalPMatN acc2 (sharpVec10 F ω) w :=
      fun acc2 bSq ↦ eval_stjSq_step_nonpos hunit hD_pos hmod acc2 k bSq _ ω w
        (evalInt_pLinW_nonneg (hsf.hstjSq_nn k bSq m hm_le)
          (hsf.hstjSq_nn k bSq (m + 1) hm1_le) hw0 hw1)
    rw [show List.finRange 3 = [(0 : Fin 3), 1, 2] from rfl]
    simp only [List.foldl_cons, List.foldl_nil]
    exact (hbSq _ 2).trans ((hbSq _ 1).trans ((hbSq _ 0).trans
      (evalPMatN_addLinProd4_nonpos hunit _ e0Vec4 k _ _ ω w hstk_nn hMQ_nonpos he0_nn)))
  unfold segMatQ5
  change evalPMatN ((List.finRange 3).foldl stepQ5 acc0) (sharpVec10 F ω) w ≤ _
  rw [show List.finRange 3 = [(0 : Fin 3), 1, 2] from rfl]
  simp only [List.foldl_cons, List.foldl_nil]
  exact (hstep5 _ 2).trans ((hstep5 _ 1).trans (hstep5 _ 0))

private lemma eval_segMatQ6_le {c : SharpSOSCell} (hsf : SharpCellShapeFacts c)
    {m : ℕ} (hm : m < c.knots.length - 1) (acc0 : PMatN 10)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    evalPMatN (segMatQ6 c m acc0) (sharpVec10 F ω) w ≤ evalPMatN acc0 (sharpVec10 F ω) w := by
  have hmod : (c.knotDen : Int) % 20 = 0 := hsf.hmod
  have hMQ_nonpos : -(sharpMQ c.knotDen / 2) ≤ 0 := by
    have : (0 : ℝ) ≤ ((sharpMQ c.knotDen / 2 : Int) : ℝ) := by
      rw [sharpMQ_div_two hmod]; unfold sharpMQ; push_cast; positivity
    exact neg_nonpos.2 (by exact_mod_cast this)
  obtain ⟨htau1_nn, htau2_nn, _⟩ := tau_eval_nonneg F ω
  have hdot0 : 0 ≤ ((tauVec4 0).get 0 : ℝ) * sharpVec10 F ω ⟨0, by decide⟩
      + ((tauVec4 0).get 1 : ℝ) * sharpVec10 F ω ⟨1, by decide⟩
      + ((tauVec4 0).get 2 : ℝ) * sharpVec10 F ω ⟨2, by decide⟩
      + ((tauVec4 0).get 3 : ℝ) * sharpVec10 F ω ⟨3, by decide⟩ := by
    rw [dot4_tau_vec10 hunit 0 ω]; simpa [tauPoly3] using htau1_nn
  have hdot1 : 0 ≤ ((tauVec4 1).get 0 : ℝ) * sharpVec10 F ω ⟨0, by decide⟩
      + ((tauVec4 1).get 1 : ℝ) * sharpVec10 F ω ⟨1, by decide⟩
      + ((tauVec4 1).get 2 : ℝ) * sharpVec10 F ω ⟨2, by decide⟩
      + ((tauVec4 1).get 3 : ℝ) * sharpVec10 F ω ⟨3, by decide⟩ := by
    rw [dot4_tau_vec10 hunit 1 ω]; simpa [tauPoly3] using htau2_nn
  have hm_le : m ≤ c.knots.length - 1 := hm.le
  have hm1_le : m + 1 ≤ c.knots.length - 1 := hm
  have hsij_nn : ∀ j : Fin 3,
      0 ≤ evalInt (pLinW ((c.stij.getD j.1 []).getD m 0)
        ((c.stij.getD j.1 []).getD (m + 1) 0)) w :=
    fun j ↦ evalInt_pLinW_nonneg (hsf.hstij_nn j m hm_le)
      (hsf.hstij_nn j (m + 1) hm1_le) hw0 hw1
  unfold segMatQ6
  exact (evalPMatN_addLinProd4_nonpos hunit _ (tauVec4 1) 2 _ _ ω w (hsij_nn 2)
    hMQ_nonpos hdot1).trans
    ((evalPMatN_addLinProd4_nonpos hunit _ (tauVec4 0) 2 _ _ ω w (hsij_nn 1)
      hMQ_nonpos hdot0).trans
      (evalPMatN_addLinProd4_nonpos hunit _ (tauVec4 0) 1 _ _ ω w (hsij_nn 0)
        hMQ_nonpos hdot0))

attribute [local irreducible] segMatA segMatQ1 segMatQ2 segMatQ3 segMatQ4a segMatQ4b
  segMatQ5 segMatQ6

private lemma seg_splines_eval {c : SharpSOSCell} (hsf : SharpCellShapeFacts c)
    {m : ℕ} (hm : m < c.knots.length - 1) (x : ℝ)
    (hlo : knotValD c.knotDen c.knots m ≤ x)
    (hhi : x ≤ knotValD c.knotDen c.knots (m + 1)) :
    let D : Int := c.knotDen
    let K := c.knots.length - 1
    let w := (x - knotValD D c.knots m) / (knotValD D c.knots (m + 1) - knotValD D c.knots m)
    let dm := c.knots.getD (m + 1) 0 - c.knots.getD m 0
    let g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
    let gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
      buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
    let hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
      buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
    let g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
      buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
    let h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
      buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
    evalInt (g0PolyW (g0.getD m 0) dm (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
        (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = 60 * (D : ℝ) * (sharpParamScale : ℝ) * sharpG0 c x ∧
    evalInt (pBubbleW (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
        (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = (sharpParamScale : ℝ) * sharpPhi0 c x ∧
    (∀ j : Fin 3,
      let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
      evalInt (cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (D : ℝ) * (sharpParamScale : ℝ) * sharpGk c j x ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0) w
        = (sharpParamScale : ℝ) * sharpPhik c j x) ∧
    (∀ j : Fin 3,
      let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
      evalInt (cubPrimW ((hk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (D : ℝ) * (sharpParamScale : ℝ) * sharpHk c j x ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0) w
        = (sharpParamScale : ℝ) * sharpPsik c j x) ∧
    (∀ q : Fin 6,
      let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
      evalInt (cubPrimW ((g8.get q).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
        (b2.getD m 0) 0) w
        = 12 * (D : ℝ) * (sharpParamScale : ℝ) * sharpG8 c q x ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0 0) w
        = (sharpParamScale : ℝ) * sharpPhi8 c q x ∧
      evalInt (h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
        (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (sharpParamScale : ℝ) * sharpH9 c q x) := by
  intro D K w dm g0 gk hk g8 h9
  have hD_pos : 0 < D := hsf.hD
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_ne : (sharpParamScale : ℝ) ≠ 0 := by unfold sharpParamScale; norm_num
  have hK_pos : 0 < K := by have h2 : 2 ≤ c.knots.length - 1 := hsf.hK2; omega
  have ha : ∀ k < K, knotValD D c.knots k < knotValD D c.knots (k + 1) :=
    fun k hk ↦ knotValD_strictMono hD_pos hsf.hmono k (k + 1) (Nat.lt_succ_self k) hk
  obtain ⟨_, _, hg0_seg, _⟩ :=
    g0FullSpline_spec hD_pos c.knots c.k0Idx K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 ha
  obtain ⟨hg0_m, hphi0_m⟩ := hg0_seg m hm x hlo hhi
  have hg0W_ev : evalInt (g0PolyW (g0.getD m 0) dm (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
      (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = 60 * (D : ℝ) * (sharpParamScale : ℝ) * sharpG0 c x := by
    have h1 : sharpG0 c x
        = g0PieceSeg D c.knots c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 g0 K m x := hg0_m
    unfold g0PieceSeg at h1
    dsimp only [D, K] at hm h1
    simp only [hm, ↓reduceIte] at h1
    change sharpG0 c x = (1 / ((60 * (D : ℝ)) * (sharpParamScale : ℝ))) * evalInt _ w at h1
    dsimp only [dm]; rw [h1]; field_simp [hDR_ne, hSR_ne]
  have hphi0W_ev : evalInt (pBubbleW (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
      (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = (sharpParamScale : ℝ) * sharpPhi0 c x := by
    have h1 : sharpPhi0 c x
        = phi0PieceSeg D c.knots c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 K m x := hphi0_m
    unfold phi0PieceSeg at h1
    dsimp only [D, K] at hm h1
    simp only [hm, ↓reduceIte] at h1
    change sharpPhi0 c x = (1 / (sharpParamScale : ℝ)) * evalInt _ w at h1
    rw [h1]; field_simp [hSR_ne]
  refine ⟨hg0W_ev, hphi0W_ev, fun j ↦ ?_, fun j ↦ ?_, fun q ↦ ?_⟩
  · obtain ⟨_, _, hseg, _⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
      (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) (c.phikB3.getD j.1 []) ha
      (hsf.hphik_0 j) (hsf.hphik_K j) (hsf.hgk_K j)
    obtain ⟨h1, h2⟩ := hseg m hm x hlo hhi
    unfold cubPrimPieceSeg at h1; unfold cubBubblePieceSeg at h2
    dsimp only [D, K] at hm h1 h2
    simp only [hm, ↓reduceIte] at h1 h2
    have hs1 : sharpGk c j x = (1 / ((12 * (D : ℝ)) * (sharpParamScale : ℝ)))
        * evalInt (cubPrimW ((gk.get j).getD m 0) dm ((c.phik.getD j.1 []).getD m 0)
            ((c.phik.getD j.1 []).getD (m + 1) 0) ((c.phikB2.getD j.1 []).getD m 0)
            ((c.phikB3.getD j.1 []).getD m 0)) w := by
      unfold sharpGk; dsimp only [D, K, gk, dm, w] at h1 ⊢; rw [h1, vec_get_ofFn]
    have hs2 : sharpPhik c j x = (1 / (sharpParamScale : ℝ))
        * evalInt (pBubbleW ((c.phik.getD j.1 []).getD m 0) ((c.phik.getD j.1 []).getD (m + 1) 0)
            ((c.phikB2.getD j.1 []).getD m 0) ((c.phikB3.getD j.1 []).getD m 0) 0) w := by
      unfold sharpPhik; dsimp only [D, K, w] at h2 ⊢; exact h2
    exact ⟨by rw [hs1]; field_simp [hDR_ne, hSR_ne], by rw [hs2]; field_simp [hSR_ne]⟩
  · obtain ⟨_, _, hseg, _⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
      (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) (c.psikB3.getD j.1 []) ha
      (hsf.hpsik_0 j) (hsf.hpsik_K j) (hsf.hhk_K j)
    obtain ⟨h1, h2⟩ := hseg m hm x hlo hhi
    unfold cubPrimPieceSeg at h1; unfold cubBubblePieceSeg at h2
    dsimp only [D, K] at hm h1 h2
    simp only [hm, ↓reduceIte] at h1 h2
    have hs1 : sharpHk c j x = (1 / ((12 * (D : ℝ)) * (sharpParamScale : ℝ)))
        * evalInt (cubPrimW ((hk.get j).getD m 0) dm ((c.psik.getD j.1 []).getD m 0)
            ((c.psik.getD j.1 []).getD (m + 1) 0) ((c.psikB2.getD j.1 []).getD m 0)
            ((c.psikB3.getD j.1 []).getD m 0)) w := by
      unfold sharpHk; dsimp only [D, K, hk, dm, w] at h1 ⊢; rw [h1, vec_get_ofFn]
    have hs2 : sharpPsik c j x = (1 / (sharpParamScale : ℝ))
        * evalInt (pBubbleW ((c.psik.getD j.1 []).getD m 0) ((c.psik.getD j.1 []).getD (m + 1) 0)
            ((c.psikB2.getD j.1 []).getD m 0) ((c.psikB3.getD j.1 []).getD m 0) 0) w := by
      unfold sharpPsik; dsimp only [D, K, w] at h2 ⊢; exact h2
    exact ⟨by rw [hs1]; field_simp [hDR_ne, hSR_ne], by rw [hs2]; field_simp [hSR_ne]⟩
  · obtain ⟨_, _, hseg1, _⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) [] ha
      (hsf.hphi8_0 q) (hsf.hphi8_K q) (hsf.hg8_K q)
    obtain ⟨_, _, hseg2, _⟩ := h9FullSpline_spec hD_pos c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) ha (hsf.hg8_K q) (hsf.hh9_K q)
    obtain ⟨h1, h2⟩ := hseg1 m hm x hlo hhi
    have h3 := hseg2 m hm x hlo hhi
    unfold cubPrimPieceSeg at h1; unfold cubBubblePieceSeg at h2; unfold h9PieceSeg at h3
    dsimp only [D, K] at hm h1 h2 h3
    simp only [hm, ↓reduceIte, List.getD_nil] at h1 h2
    simp only [hm, ↓reduceIte] at h3
    have hs1 : sharpG8 c q x = (1 / ((12 * (D : ℝ)) * (sharpParamScale : ℝ)))
        * evalInt (cubPrimW ((g8.get q).getD m 0) dm ((c.phi8.getD q.1 []).getD m 0)
            ((c.phi8.getD q.1 []).getD (m + 1) 0) ((c.phi8B2.getD q.1 []).getD m 0) 0) w := by
      unfold sharpG8; dsimp only [D, K, g8, dm, w] at h1 ⊢; rw [h1, vec_get_ofFn]
    have hs2 : sharpPhi8 c q x = (1 / (sharpParamScale : ℝ))
        * evalInt (pBubbleW ((c.phi8.getD q.1 []).getD m 0) ((c.phi8.getD q.1 []).getD (m + 1) 0)
            ((c.phi8B2.getD q.1 []).getD m 0) 0 0) w := by
      unfold sharpPhi8; dsimp only [D, K, w] at h2 ⊢; exact h2
    have hs3 : sharpH9 c q x = (1 / ((12 * (D : ℝ) * (D : ℝ)) * (sharpParamScale : ℝ)))
        * evalInt (h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
            ((c.phi8.getD q.1 []).getD m 0) ((c.phi8.getD q.1 []).getD (m + 1) 0)
            ((c.phi8B2.getD q.1 []).getD m 0)) w := by
      unfold sharpH9; dsimp only [D, K, h9, g8, dm, w] at h3 ⊢
      rw [h3, vec_get_ofFn, vec_get_ofFn]
    exact ⟨by rw [hs1]; field_simp [hDR_ne, hSR_ne], by rw [hs2]; field_simp [hSR_ne],
      by rw [hs3]; field_simp [hDR_ne, hSR_ne]⟩

private lemma pointwise_seg_le_ext2 {cExt : SharpSOSCellExt2}
    (hsf : SharpCellShapeFacts cExt.base)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hom_nn : 0 ≤ cExt.base.omegaOp)
    (hom_sq : a1Param F / 32 ≤ ((cExt.base.omegaOp : ℝ) / (sharpOmScale : ℝ)) ^ 2)
    {m : ℕ} (hm : m < cExt.base.knots.length - 1)
    (hok :
      let c := cExt.base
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
      checkSharpSegExt2OK cExt g0 gk hk g8 h9 m = true)
    (ω : Fin d → ℝ)
    (hlo : knotValD cExt.base.knotDen cExt.base.knots m ≤ eval ω F)
    (hhi : eval ω F ≤ knotValD cExt.base.knotDen cExt.base.knots (m + 1)) :
    |eval ω F| ≤ eval ω (sharpBasePoly cExt.base F) + sharpTotalBrackets cExt.base F ω := by
  let c : SharpSOSCell := cExt.base
  set D : Int := (c.knotDen : Int)
  set K : ℕ := c.knots.length - 1
  set om : ℝ := (c.omegaOp : ℝ) / (sharpOmScale : ℝ)
  have hD_pos : 0 < D := hsf.hD
  have hmod : D % 20 = 0 := hsf.hmod
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_pos : (0 : ℝ) < (sharpParamScale : ℝ) := by unfold sharpParamScale; norm_num
  have homS_pos : (0 : ℝ) < (sharpOmScale : ℝ) := by unfold sharpOmScale; norm_num
  have homR_nn : 0 ≤ om := div_nonneg (by exact_mod_cast hom_nn) homS_pos.le
  have hmq_pos : (0 : ℝ) < (sharpMQ D : ℝ) := by unfold sharpMQ; push_cast; positivity
  have ham_lt : knotValD D c.knots m < knotValD D c.knots (m + 1) :=
    knotValD_strictMono hD_pos hsf.hmono m (m + 1) (Nat.lt_succ_self m) hm
  have hdiff_pos : 0 < knotValD D c.knots (m + 1) - knotValD D c.knots m := sub_pos.2 ham_lt
  have hdiff_ne : knotValD D c.knots (m + 1) - knotValD D c.knots m ≠ 0 := hdiff_pos.ne'
  have hak0 : knotValD D c.knots c.k0Idx = 0 := by
    unfold knotValD; rw [hsf.hk0_zero]; simp
  set w : ℝ :=
    (eval ω F - knotValD D c.knots m) / (knotValD D c.knots (m + 1) - knotValD D c.knots m)
  have hw0 : 0 ≤ w := div_nonneg (sub_nonneg.2 hlo) hdiff_pos.le
  have hw1 : w ≤ 1 := (div_le_one hdiff_pos).2 (by linarith only [hhi])
  have hw_quad : 0 ≤ evalInt [0, 1, -1] w := by
    have heq : evalInt [0, 1, -1] w = w * (1 - w) := by
      simp only [evalInt_cons, evalInt_nil]; push_cast; ring
    rw [heq]; exact mul_nonneg hw0 (sub_nonneg.2 hw1)
  have hw_one : 0 ≤ evalInt [1] w := by simp only [evalInt_cons, evalInt_nil]; norm_num
  have hrD_ev : evalInt [c.knots.getD m 0, c.knots.getD (m + 1) 0 - c.knots.getD m 0] w
      = (D : ℝ) * eval ω F := by
    set dm : Int := c.knots.getD (m + 1) 0 - c.knots.getD m 0
    have hdm_eq : knotValD D c.knots (m + 1) - knotValD D c.knots m = (dm : ℝ) / (D : ℝ) := by
      dsimp only [dm]; unfold knotValD; push_cast; ring
    have hdm_ne : (dm : ℝ) ≠ 0 := by
      intro hz; rw [hz, zero_div] at hdm_eq; exact hdiff_ne hdm_eq
    dsimp only [w]
    simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [hdm_eq]
    unfold knotValD
    field_simp [hDR_ne, hdm_ne]
    ring
  have hsgn_abs : (Int.cast (if m < c.k0Idx then (-1 : Int) else 1) : ℝ) * eval ω F
      = |eval ω F| := by
    by_cases hlt : m < c.k0Idx
    · simp only [hlt, ↓reduceIte]
      have hk0_le : c.k0Idx ≤ K := hsf.hk0_lt.le
      have hm1_le : knotValD D c.knots (m + 1) ≤ 0 := by
        rw [← hak0]
        rcases Nat.lt_or_eq_of_le (Nat.succ_le_of_lt hlt) with hlt2 | heq
        · exact (knotValD_strictMono hD_pos hsf.hmono (m + 1) c.k0Idx hlt2 hk0_le).le
        · have heq' : m + 1 = c.k0Idx := heq; rw [heq']
      rw [abs_of_nonpos (hhi.trans hm1_le)]; push_cast; ring
    · simp only [hlt, ↓reduceIte]
      have hm_ge : 0 ≤ knotValD D c.knots m := by
        rw [← hak0]
        rcases Nat.lt_or_eq_of_le (not_lt.1 hlt) with hlt2 | heq
        · exact (knotValD_strictMono hD_pos hsf.hmono c.k0Idx m hlt2 hm.le).le
        · rw [heq]
      rw [abs_of_nonneg (hm_ge.trans hlo), Int.cast_one, one_mul]
  set g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  set gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
  set hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
  set g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
  set h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
  change checkSharpSegExt2OK cExt g0 gk hk g8 h9 m = true at hok
  rw [checkSharpSegExt2OK_eq] at hok
  dsimp only [] at hok
  rw [Bool.and_eq_true] at hok
  obtain ⟨hokA, hokQ⟩ := hok
  set seg := c.segs.getD m ⟨[], [], [], [], [], []⟩
  have hA_nn : 0 ≤ ∑ i : Fin d, evalPMatN (segMatA c gk g8 h9 m) (sharpVec4 F i ω) w :=
    Finset.sum_nonneg fun i _ ↦
      subGramRows_nonneg_of_res decodeRowA0 seg.rowsA0 hw_one
        (subGramRows_nonneg_of_res decodeRowA1 seg.rowsA1 hw_quad
          (checkDiagDomSeg_sound hokA hw0 hw1 (sharpVec4 F i ω)))
  set Q4 := segMatQ4b c m (segMatQ4a c m (segMatQ3 c g8 h9 m (segMatQ2 c gk hk m
    (segMatQ1 c g0 m))))
  have hQ6_nn : 0 ≤ evalPMatN (segMatQ6 c m (segMatQ5 c m Q4)) (sharpVec10 F ω) w := by
    have hQ6e : 0 ≤ evalPMatN
        (addSyzExt2Q cExt (segMatQ6 c m (segMatQ5 c m Q4)) m) (sharpVec10 F ω) w :=
      subGramRows_nonneg_of_res decodeRowQ0 seg.rowsQ0 hw_one
        (subGramRows_nonneg_of_res decodeRowQ1 seg.rowsQ1 hw_quad
          (checkDiagDomSeg_sound hokQ hw0 hw1 (sharpVec10 F ω)))
    rwa [evalPMatN_addSyzExt2Q] at hQ6e
  have hQ4_nn : 0 ≤ evalPMatN Q4 (sharpVec10 F ω) w :=
    hQ6_nn.trans ((eval_segMatQ6_le hsf hm _ hunit ω hw0 hw1).trans
      (eval_segMatQ5_le hsf hm _ hunit ω hw0 hw1))
  have hsum_AQ_nn : 0 ≤ (∑ i : Fin d, evalPMatN (segMatA c gk g8 h9 m) (sharpVec4 F i ω) w)
      + evalPMatN Q4 (sharpVec10 F ω) w := add_nonneg hA_nn hQ4_nn
  obtain ⟨hg0W_ev, hphi0W_ev, hphik_ev, hpsik_ev, h89_ev⟩ :=
    seg_splines_eval hsf hm (eval ω F) hlo hhi
  have hA_eq := eval_segMatA_sum hD_pos hmod gk g8 h9 m hunit ω w
    (fun j ↦ (hphik_ev j).1) (fun j ↦ (hpsik_ev j).2) (fun q ↦ (h89_ev q).2.2)
  have hQ4_eq : evalPMatN Q4 (sharpVec10 F ω) w
      = evalPMatN (segMatQ3 c g8 h9 m (segMatQ2 c gk hk m (segMatQ1 c g0 m))) (sharpVec10 F ω) w
        - (sharpMQ D : ℝ)
          * (4 * om * eval ω (tau3 F) * evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
            + 8 * eval ω (tau2 F) * eval ω (tau3 F)
                * evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
            + 12 * eval ω (tau1 F) * eval ω (tau2 F)
                * evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
            + 4 * eval ω (tau1 F) * evalInt (c.t0Poly.getD m []) w
            + evalInt (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) w * eval ω (tau2 F)
            + evalInt (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) w * (eval ω (tau1 F)) ^ 2
            + evalInt (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) w
                * (eval ω (tau1 F) * eval ω (tau2 F))
            + evalInt (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) w * eval ω (tau3 F)
            + evalInt (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) w
                * (eval ω (tau2 F) * eval ω (tau3 F))
            + evalInt (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) w * eval ω (tau1 F)
            + evalInt (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) w * eval ω (tau1 F)
            + evalInt (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) w * eval ω (tau3 F)) := by
    dsimp only [Q4, D, om]
    rw [eval_segMatQ4b hmod m _ hunit ω w, eval_segMatQ4a hmod m _ hunit ω w]
    ring
  have hQ3_eq := eval_segMatQ3 hD_pos hmod g8 h9 m (segMatQ2 c gk hk m (segMatQ1 c g0 m))
    hunit ω w hrD_ev h89_ev
  have hQ2_eq := eval_segMatQ2 hD_pos hmod gk hk m (segMatQ1 c g0 m) hunit ω w hrD_ev
    hphik_ev (fun j ↦ (hpsik_ev j).1)
  have hQ1_eq := eval_segMatQ1 hD_pos hmod g0 m hunit ω w hrD_ev hsgn_abs hg0W_ev hphi0W_ev
  obtain ⟨htau1_nn, htau2_nn, htau3_nn⟩ := tau_eval_nonneg F ω
  have hm_le : m ≤ K := hm.le
  have hm1_le : m + 1 ≤ K := hm
  have hc_xiw1 : 0 ≤ evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
      * (4 * om * eval ω (tau3 F) - eval ω (gam (u3Poly F) (u3Poly F))) :=
    mul_nonneg (evalInt_pLinW_nonneg (hsf.hxiw1_nn m hm_le) (hsf.hxiw1_nn (m + 1) hm1_le) hw0 hw1)
      (sub_nonneg.2 (w33_eval_le hF homR_nn hom_sq ω))
  have hc_xiw2 : 0 ≤ evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
      * (8 * eval ω (tau2 F) * eval ω (tau3 F) - eval ω (gam (u2Poly F) (u2Poly F))) :=
    mul_nonneg (evalInt_pLinW_nonneg (hsf.hxiw2_nn m hm_le) (hsf.hxiw2_nn (m + 1) hm1_le) hw0 hw1)
      (sub_nonneg.2 (gam_u2_eval_le F ω))
  have hc_xiw0 : 0 ≤ evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
      * (12 * eval ω (tau1 F) * eval ω (tau2 F) - eval ω (gam (u1Poly F) (u1Poly F))) :=
    mul_nonneg (evalInt_pLinW_nonneg (hsf.hxiw0_nn m hm_le) (hsf.hxiw0_nn (m + 1) hm1_le) hw0 hw1)
      (sub_nonneg.2 (gam_u1_eval_le F ω))
  have hc1 : 0 ≤ evalInt (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) w * eval ω (tau2 F)
      + evalInt (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) w * (eval ω (tau1 F)) ^ 2
      - evalInt (pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)) w * eval ω (gam F (u1Poly F)) :=
    pLinW_cone2_nonneg (c := 12) (by norm_num) hw0 hw1
      (hsf.hcone1 m hm_le).1 (hsf.hcone1 m hm_le).2.1
      (int_cone12_to_real (hsf.hcone1 m hm_le).2.2)
      (hsf.hcone1 (m + 1) hm1_le).1 (hsf.hcone1 (m + 1) hm1_le).2.1
      (int_cone12_to_real (hsf.hcone1 (m + 1) hm1_le).2.2)
      htau2_nn (sq_nonneg _) (by linarith only [half_gam_F_u1_sq_le F ω])
  have hc2a : 0 ≤ evalInt (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) w
        * (eval ω (tau1 F) * eval ω (tau2 F))
      + evalInt (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) w * eval ω (tau3 F)
      - evalInt (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0)) w * eval ω (gam F (u2Poly F)) :=
    pLinW_cone2_nonneg (c := 8) (by norm_num) hw0 hw1
      (hsf.hcone2a m hm_le).1 (hsf.hcone2a m hm_le).2.1
      (int_cone8_to_real (hsf.hcone2a m hm_le).2.2)
      (hsf.hcone2a (m + 1) hm1_le).1 (hsf.hcone2a (m + 1) hm1_le).2.1
      (int_cone8_to_real (hsf.hcone2a (m + 1) hm1_le).2.2)
      (mul_nonneg htau1_nn htau2_nn) htau3_nn (by linarith only [half_gam_F_u2_sq_le F ω])
  have hc2b : 0 ≤ evalInt (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) w
        * (eval ω (tau2 F) * eval ω (tau3 F))
      + evalInt (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) w * eval ω (tau1 F)
      - evalInt (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0)) w * eval ω (gam F (u2Poly F)) :=
    pLinW_cone2_nonneg (c := 8) (by norm_num) hw0 hw1
      (hsf.hcone2b m hm_le).1 (hsf.hcone2b m hm_le).2.1
      (int_cone8_to_real (hsf.hcone2b m hm_le).2.2)
      (hsf.hcone2b (m + 1) hm1_le).1 (hsf.hcone2b (m + 1) hm1_le).2.1
      (int_cone8_to_real (hsf.hcone2b (m + 1) hm1_le).2.2)
      (mul_nonneg htau2_nn htau3_nn) htau1_nn (by linarith only [half_gam_F_u2_sq_le F ω])
  have hc3 : 0 ≤ evalInt (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) w * eval ω (tau1 F)
      + evalInt (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) w * eval ω (tau3 F)
      - evalInt (pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)) w * eval ω (gam F (u3Poly F)) :=
    pLinW_cone2_nonneg (c := 4 * om) (by positivity) hw0 hw1
      (hsf.hcone3 m hm_le).1 (hsf.hcone3 m hm_le).2.1
      (int_om_cone_to_real (hsf.hcone3 m hm_le).2.2)
      (hsf.hcone3 (m + 1) hm1_le).1 (hsf.hcone3 (m + 1) hm1_le).2.1
      (int_om_cone_to_real (hsf.hcone3 (m + 1) hm1_le).2.2)
      htau1_nn htau3_nn (by linarith only [half_gam_F_u3_sq_le hF homR_nn hom_sq ω])
  have hcones_nn := mul_nonneg hmq_pos.le
    (add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg
      hc_xiw1 hc_xiw2) hc_xiw0) hc1) hc2a) hc2b) hc3)
  have hbase_split : eval ω (sharpBasePoly c F)
      = eval ω (sharpBasePolyNoMw c F) + eval ω (sharpMwPoly c F) := by
    unfold sharpBasePoly; simp [map_add]
  have hbr_eq : sharpTotalBrackets c F ω
      = br0Term c F ω
        + (((-4 * eval ω (tau1 F) * sharpPhik c 0 (eval ω F)
              + 4 * eval ω F * sharpGk c 0 (eval ω F) + 2 * sharpHk c 0 (eval ω F))
            * eval ω (jPoly3 F 0)
            - (sharpGk c 0 (eval ω F) + sharpPsik c 0 (eval ω F)) * eval ω (gam F (jPoly3 F 0)))
          + ((-4 * eval ω (tau1 F) * sharpPhik c 1 (eval ω F)
              + 4 * eval ω F * sharpGk c 1 (eval ω F) + 4 * sharpHk c 1 (eval ω F))
            * eval ω (jPoly3 F 1)
            - (sharpGk c 1 (eval ω F) + sharpPsik c 1 (eval ω F)) * eval ω (gam F (jPoly3 F 1)))
          + ((-4 * eval ω (tau1 F) * sharpPhik c 2 (eval ω F)
              + 4 * eval ω F * sharpGk c 2 (eval ω F) + 6 * sharpHk c 2 (eval ω F))
            * eval ω (jPoly3 F 2)
            - (sharpGk c 2 (eval ω F) + sharpPsik c 2 (eval ω F)) * eval ω (gam F (jPoly3 F 2))))
        + (((-4 * eval ω (tau1 F) * sharpPhi8 c 0 (eval ω F)
              + 4 * eval ω F * sharpG8 c 0 (eval ω F) - (quadEig6 0 : ℝ) * sharpH9 c 0 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 0).1) * eval ω (jPoly3 F (quadPairAB 0).2))
            + 2 * sharpH9 c 0 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 0).1) (jPoly3 F (quadPairAB 0).2)))
          + ((-4 * eval ω (tau1 F) * sharpPhi8 c 1 (eval ω F)
              + 4 * eval ω F * sharpG8 c 1 (eval ω F) - (quadEig6 1 : ℝ) * sharpH9 c 1 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 1).1) * eval ω (jPoly3 F (quadPairAB 1).2))
            + 2 * sharpH9 c 1 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 1).1) (jPoly3 F (quadPairAB 1).2)))
          + ((-4 * eval ω (tau1 F) * sharpPhi8 c 2 (eval ω F)
              + 4 * eval ω F * sharpG8 c 2 (eval ω F) - (quadEig6 2 : ℝ) * sharpH9 c 2 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 2).1) * eval ω (jPoly3 F (quadPairAB 2).2))
            + 2 * sharpH9 c 2 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 2).1) (jPoly3 F (quadPairAB 2).2)))
          + ((-4 * eval ω (tau1 F) * sharpPhi8 c 3 (eval ω F)
              + 4 * eval ω F * sharpG8 c 3 (eval ω F) - (quadEig6 3 : ℝ) * sharpH9 c 3 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 3).1) * eval ω (jPoly3 F (quadPairAB 3).2))
            + 2 * sharpH9 c 3 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 3).1) (jPoly3 F (quadPairAB 3).2)))
          + ((-4 * eval ω (tau1 F) * sharpPhi8 c 4 (eval ω F)
              + 4 * eval ω F * sharpG8 c 4 (eval ω F) - (quadEig6 4 : ℝ) * sharpH9 c 4 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 4).1) * eval ω (jPoly3 F (quadPairAB 4).2))
            + 2 * sharpH9 c 4 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 4).1) (jPoly3 F (quadPairAB 4).2)))
          + ((-4 * eval ω (tau1 F) * sharpPhi8 c 5 (eval ω F)
              + 4 * eval ω F * sharpG8 c 5 (eval ω F) - (quadEig6 5 : ℝ) * sharpH9 c 5 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 5).1) * eval ω (jPoly3 F (quadPairAB 5).2))
            + 2 * sharpH9 c 5 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 5).1) (jPoly3 F (quadPairAB 5).2)))) := by
    unfold sharpTotalBrackets brkTerm br89Term
    simp only [Fin.val_zero, Fin.val_one, Fin.val_two, Nat.cast_zero, Nat.cast_one, Nat.cast_ofNat]
    ring
  have hprod_nn : 0 ≤ ((sharpMQ D : ℝ) * (sharpParamScale : ℝ))
      * (eval ω (sharpBasePoly c F) + sharpTotalBrackets c F ω - |eval ω F|) := by
    have hsum := add_nonneg hsum_AQ_nn hcones_nn
    dsimp only [D, om] at hsum hQ4_eq ⊢
    rw [hA_eq, hQ4_eq, hQ3_eq, hQ2_eq, hQ1_eq] at hsum
    rw [hbase_split, hbr_eq]
    exact hsum.trans_eq (by ring)
  exact sub_nonneg.1 (nonneg_of_mul_nonneg_right hprod_nn (mul_pos hmq_pos hSR_pos))

private lemma exists_seg_of_between (a : ℕ → ℝ) {x : ℝ} :
    ∀ {K : ℕ}, 0 < K → a 0 ≤ x → x ≤ a K → ∃ m < K, a m ≤ x ∧ x ≤ a (m + 1)
  | 0, hK, _, _ => absurd hK (lt_irrefl 0)
  | 1, _, h0, h1 => ⟨0, Nat.zero_lt_one, h0, h1⟩
  | K + 2, _, h0, hK2 => by
    by_cases hle : x ≤ a (K + 1)
    · obtain ⟨m, hm, hlo, hhi⟩ := exists_seg_of_between a (Nat.succ_pos K) h0 hle
      exact ⟨m, Nat.lt_succ_of_lt hm, hlo, hhi⟩
    · exact ⟨K + 1, Nat.lt_succ_self (K + 1), le_of_not_ge hle, hK2⟩

private lemma pointwise_majorant_le_ext2 {cExt : SharpSOSCellExt2}
    (hsf : SharpCellShapeFacts cExt.base)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hom_nn : 0 ≤ cExt.base.omegaOp)
    (hom_sq : a1Param F / 32 ≤ ((cExt.base.omegaOp : ℝ) / (sharpOmScale : ℝ)) ^ 2)
    (hsegs :
      let c := cExt.base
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
      (List.range K).all (fun m ↦ checkSharpSegExt2OK cExt g0 gk hk g8 h9 m) = true)
    (htailL : checkSharpTailExt2OK cExt
      ((buildG0Knots cExt.base.knots cExt.base.k0Idx cExt.base.phi0 cExt.base.phi0B2
        cExt.base.phi0B4 (cExt.base.knots.length - 1)).getD 0 0) false = true)
    (htailR : checkSharpTailExt2OK cExt
      ((buildG0Knots cExt.base.knots cExt.base.k0Idx cExt.base.phi0 cExt.base.phi0B2
        cExt.base.phi0B4 (cExt.base.knots.length - 1)).getD
        (cExt.base.knots.length - 1) 0) true = true)
    (ω : Fin d → ℝ) :
    |eval ω F| ≤ eval ω (sharpBasePoly cExt.base F) + sharpTotalBrackets cExt.base F ω := by
  let c := cExt.base
  set K := c.knots.length - 1
  have hK_pos : 0 < K := by have h2 : 2 ≤ c.knots.length - 1 := hsf.hK2; omega
  by_cases hleft : eval ω F ≤ knotValD c.knotDen c.knots 0
  · exact pointwise_tail_le_ext2 hsf hF hunit false htailL ω (by simpa [c] using hleft)
  · by_cases hright : knotValD c.knotDen c.knots K ≤ eval ω F
    · exact pointwise_tail_le_ext2 hsf hF hunit true htailR ω (by simpa [c, K] using hright)
    · obtain ⟨m, hm, hlo, hhi⟩ := exists_seg_of_between (knotValD c.knotDen c.knots) hK_pos
        (le_of_not_ge hleft) (le_of_not_ge hright)
      have hm_ok :
          (let c := cExt.base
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
           checkSharpSegExt2OK cExt g0 gk hk g8 h9 m = true) := by
        dsimp only [] at hsegs ⊢
        rw [List.all_eq_true] at hsegs
        exact hsegs m (List.mem_range.2 hm)
      exact pointwise_seg_le_ext2 hsf hF hunit hom_nn hom_sq hm hm_ok ω hlo hhi

/-! ### Section 9: Farkas LP dual soundness, 1D secants, cell & BSP tree certification -/

private def sharpBoxBVec (b : SharpBox) : Vector ℚ 11 :=
  #v[-b.a1Lo, b.a1Hi, -b.a2Lo, b.a2Hi, -b.a3Lo, b.a3Hi, 0, 0, 144, -b.sLo, b.sHi]

private def InSharpBox (b : SharpBox) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : Prop :=
  (b.sLo : ℝ) ≤ sParam F ∧ sParam F ≤ (b.sHi : ℝ) ∧
  (b.a1Lo : ℝ) ≤ a1Param F ∧ a1Param F ≤ (b.a1Hi : ℝ) ∧
  (b.a2Lo : ℝ) ≤ a2Param F ∧ a2Param F ≤ (b.a2Hi : ℝ) ∧
  (b.a3Lo : ℝ) ≤ a3Param F ∧ a3Param F ≤ (b.a3Hi : ℝ)

private lemma polyMatRow_le_bVec {b : SharpBox} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hb : InSharpBox b F) (r : Fin 11) :
    ((polyMatRow r.1).1 : ℝ) * a1Param F
      + ((polyMatRow r.1).2.1 : ℝ) * a2Param F
      + ((polyMatRow r.1).2.2 : ℝ) * a3Param F
      ≤ ((sharpBoxBVec b).get r : ℝ) := by
  obtain ⟨hsLo, hsHi, ha1Lo, ha1Hi, ha2Lo, ha2Hi, ha3Lo, ha3Hi⟩ := hb
  have ha3_10 := (a_polytope_bounds hF hunit).2.2.2.2.2
  have hfacet7 := hF.three_a3_le
  have hfacet8 : a1Param F + 2 * a2Param F - a3Param F ≤ 144 := by
    have h := hF.a1_add_two_a2_sub_a3_le; rw [hunit] at h; linarith only [h]
  have hs_eq := sParam_eq hF hunit
  rcases r with ⟨_ | _ | _ | _ | _ | _ | _ | _ | _ | _ | _ | r, hr⟩
  · change ((-1 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ ((-b.a1Lo : ℚ) : ℝ)
    push_cast; linarith only [ha1Lo]
  · change ((1 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ (b.a1Hi : ℝ)
    push_cast; linarith only [ha1Hi]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((-1 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ ((-b.a2Lo : ℚ) : ℝ)
    push_cast; linarith only [ha2Lo]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((1 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ (b.a2Hi : ℝ)
    push_cast; linarith only [ha2Hi]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((-1 : ℚ) : ℝ) * a3Param F
      ≤ ((-b.a3Lo : ℚ) : ℝ)
    push_cast; linarith only [ha3Lo]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((1 : ℚ) : ℝ) * a3Param F
      ≤ (b.a3Hi : ℝ)
    push_cast; linarith only [ha3Hi]
  · change ((-10 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((1 : ℚ) : ℝ) * a3Param F
      ≤ ((0 : ℚ) : ℝ)
    push_cast; linarith only [ha3_10]
  · change ((-3 : ℚ) : ℝ) * a1Param F + ((-4 : ℚ) : ℝ) * a2Param F + ((3 : ℚ) : ℝ) * a3Param F
      ≤ ((0 : ℚ) : ℝ)
    push_cast; linarith only [hfacet7]
  · change ((1 : ℚ) : ℝ) * a1Param F + ((2 : ℚ) : ℝ) * a2Param F + ((-1 : ℚ) : ℝ) * a3Param F
      ≤ ((144 : ℚ) : ℝ)
    push_cast; linarith only [hfacet8]
  · change ((-9 / 4 : ℚ) : ℝ) * a1Param F + ((-3 / 2 : ℚ) : ℝ) * a2Param F
      + ((-3 / 4 : ℚ) : ℝ) * a3Param F ≤ ((-b.sLo : ℚ) : ℝ)
    push_cast; linarith only [hs_eq, hsLo]
  · change ((9 / 4 : ℚ) : ℝ) * a1Param F + ((3 / 2 : ℚ) : ℝ) * a2Param F
      + ((3 / 4 : ℚ) : ℝ) * a3Param F ≤ (b.sHi : ℝ)
    push_cast; linarith only [hs_eq, hsHi]
  · omega

private lemma list_getD_nonneg_of_all {y : List Int}
    (hall : y.all (fun v ↦ decide (0 ≤ v)) = true) (r : ℕ) :
    0 ≤ y.getD r 0 := by
  simp only [List.all_eq_true, decide_eq_true_eq] at hall
  by_cases hlt : r < y.length
  · rw [List.getD_eq_getElem _ _ hlt]
    exact hall _ (List.getElem_mem hlt)
  · simp [List.getD, List.getElem?_eq_none (not_lt.1 hlt)]

private lemma checkFarkasDualGe_sound {b : SharpBox} {y : List Int} {c1 c2 c3 ub : ℚ}
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hb : InSharpBox b F)
    (hok : checkFarkasDualGe (sharpBoxBVec b) y c1 c2 c3 = (true, ub)) :
    (c1 : ℝ) * a1Param F + (c2 : ℝ) * a2Param F + (c3 : ℝ) * a3Param F ≤ (ub : ℝ) := by
  dsimp only [checkFarkasDualGe] at hok
  injection hok with hbool hub
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, and_assoc] at hbool
  rcases hbool with ⟨_hlen, hall, hc1, hc2, hc3⟩
  obtain ⟨ha1_nn, _, ha2_nn, _, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  set Fsc : ℝ := (sharpFarkasScale : ℝ)
  have hFsc_pos : 0 < Fsc := by dsimp only [Fsc]; unfold sharpFarkasScale; norm_num
  let w (r : ℕ) : ℝ := (y.getD r 0 : ℝ) / Fsc
  have hw_nn : ∀ r : ℕ, 0 ≤ w r := fun r ↦
    div_nonneg (by exact_mod_cast list_getD_nonneg_of_all hall r) hFsc_pos.le
  have hrow := polyMatRow_le_bVec hF hunit hb
  have hw_row : ∀ r : Fin 11,
      w r.1 * (((polyMatRow r.1).1 : ℝ) * a1Param F
        + ((polyMatRow r.1).2.1 : ℝ) * a2Param F
        + ((polyMatRow r.1).2.2 : ℝ) * a3Param F)
      ≤ ((sharpBoxBVec b).get r : ℝ) * w r.1 := fun r ↦ by
    have hm := mul_le_mul_of_nonneg_left (hrow r) (hw_nn r.1)
    linarith only [hm]
  have hc1R : (c1 : ℝ) ≤
      ((polyMatRow 0).1 : ℝ) * w 0 + ((polyMatRow 1).1 : ℝ) * w 1
        + ((polyMatRow 2).1 : ℝ) * w 2 + ((polyMatRow 3).1 : ℝ) * w 3
        + ((polyMatRow 4).1 : ℝ) * w 4 + ((polyMatRow 5).1 : ℝ) * w 5
        + ((polyMatRow 6).1 : ℝ) * w 6 + ((polyMatRow 7).1 : ℝ) * w 7
        + ((polyMatRow 8).1 : ℝ) * w 8 + ((polyMatRow 9).1 : ℝ) * w 9
        + ((polyMatRow 10).1 : ℝ) * w 10 := by
    rw [show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl] at hc1
    simp only [List.foldl_cons, List.foldl_nil, zero_add] at hc1
    have hR : (c1 : ℝ) ≤ _ := (Rat.cast_le (K := ℝ)).2 hc1
    dsimp only [w, Fsc]; push_cast at hR; exact hR
  have hc2R : (c2 : ℝ) ≤
      ((polyMatRow 0).2.1 : ℝ) * w 0 + ((polyMatRow 1).2.1 : ℝ) * w 1
        + ((polyMatRow 2).2.1 : ℝ) * w 2 + ((polyMatRow 3).2.1 : ℝ) * w 3
        + ((polyMatRow 4).2.1 : ℝ) * w 4 + ((polyMatRow 5).2.1 : ℝ) * w 5
        + ((polyMatRow 6).2.1 : ℝ) * w 6 + ((polyMatRow 7).2.1 : ℝ) * w 7
        + ((polyMatRow 8).2.1 : ℝ) * w 8 + ((polyMatRow 9).2.1 : ℝ) * w 9
        + ((polyMatRow 10).2.1 : ℝ) * w 10 := by
    rw [show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl] at hc2
    simp only [List.foldl_cons, List.foldl_nil, zero_add] at hc2
    have hR : (c2 : ℝ) ≤ _ := (Rat.cast_le (K := ℝ)).2 hc2
    dsimp only [w, Fsc]; push_cast at hR; exact hR
  have hc3R : (c3 : ℝ) ≤
      ((polyMatRow 0).2.2 : ℝ) * w 0 + ((polyMatRow 1).2.2 : ℝ) * w 1
        + ((polyMatRow 2).2.2 : ℝ) * w 2 + ((polyMatRow 3).2.2 : ℝ) * w 3
        + ((polyMatRow 4).2.2 : ℝ) * w 4 + ((polyMatRow 5).2.2 : ℝ) * w 5
        + ((polyMatRow 6).2.2 : ℝ) * w 6 + ((polyMatRow 7).2.2 : ℝ) * w 7
        + ((polyMatRow 8).2.2 : ℝ) * w 8 + ((polyMatRow 9).2.2 : ℝ) * w 9
        + ((polyMatRow 10).2.2 : ℝ) * w 10 := by
    rw [show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl] at hc3
    simp only [List.foldl_cons, List.foldl_nil, zero_add] at hc3
    have hR : (c3 : ℝ) ≤ _ := (Rat.cast_le (K := ℝ)).2 hc3
    dsimp only [w, Fsc]; push_cast at hR; exact hR
  have hubR : (ub : ℝ) =
      ((sharpBoxBVec b).get 0 : ℝ) * w 0 + ((sharpBoxBVec b).get 1 : ℝ) * w 1
        + ((sharpBoxBVec b).get 2 : ℝ) * w 2 + ((sharpBoxBVec b).get 3 : ℝ) * w 3
        + ((sharpBoxBVec b).get 4 : ℝ) * w 4 + ((sharpBoxBVec b).get 5 : ℝ) * w 5
        + ((sharpBoxBVec b).get 6 : ℝ) * w 6 + ((sharpBoxBVec b).get 7 : ℝ) * w 7
        + ((sharpBoxBVec b).get 8 : ℝ) * w 8 + ((sharpBoxBVec b).get 9 : ℝ) * w 9
        + ((sharpBoxBVec b).get 10 : ℝ) * w 10 := by
    rw [← hub,
      show List.finRange 11 = [(0 : Fin 11), 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl]
    simp only [List.foldl_cons, List.foldl_nil, zero_add]
    dsimp only [w, Fsc]; push_cast; rfl
  have hm1 := mul_le_mul_of_nonneg_right hc1R ha1_nn
  have hm2 := mul_le_mul_of_nonneg_right hc2R ha2_nn
  have hm3 := mul_le_mul_of_nonneg_right hc3R ha3_nn
  let rowLhs (k : ℕ) : ℝ :=
    w k * (((polyMatRow k).1 : ℝ) * a1Param F
      + ((polyMatRow k).2.1 : ℝ) * a2Param F
      + ((polyMatRow k).2.2 : ℝ) * a3Param F)
  have hsum_id :
      (((polyMatRow 0).1 : ℝ) * w 0 + ((polyMatRow 1).1 : ℝ) * w 1
          + ((polyMatRow 2).1 : ℝ) * w 2 + ((polyMatRow 3).1 : ℝ) * w 3
          + ((polyMatRow 4).1 : ℝ) * w 4 + ((polyMatRow 5).1 : ℝ) * w 5
          + ((polyMatRow 6).1 : ℝ) * w 6 + ((polyMatRow 7).1 : ℝ) * w 7
          + ((polyMatRow 8).1 : ℝ) * w 8 + ((polyMatRow 9).1 : ℝ) * w 9
          + ((polyMatRow 10).1 : ℝ) * w 10) * a1Param F
        + (((polyMatRow 0).2.1 : ℝ) * w 0 + ((polyMatRow 1).2.1 : ℝ) * w 1
          + ((polyMatRow 2).2.1 : ℝ) * w 2 + ((polyMatRow 3).2.1 : ℝ) * w 3
          + ((polyMatRow 4).2.1 : ℝ) * w 4 + ((polyMatRow 5).2.1 : ℝ) * w 5
          + ((polyMatRow 6).2.1 : ℝ) * w 6 + ((polyMatRow 7).2.1 : ℝ) * w 7
          + ((polyMatRow 8).2.1 : ℝ) * w 8 + ((polyMatRow 9).2.1 : ℝ) * w 9
          + ((polyMatRow 10).2.1 : ℝ) * w 10) * a2Param F
        + (((polyMatRow 0).2.2 : ℝ) * w 0 + ((polyMatRow 1).2.2 : ℝ) * w 1
          + ((polyMatRow 2).2.2 : ℝ) * w 2 + ((polyMatRow 3).2.2 : ℝ) * w 3
          + ((polyMatRow 4).2.2 : ℝ) * w 4 + ((polyMatRow 5).2.2 : ℝ) * w 5
          + ((polyMatRow 6).2.2 : ℝ) * w 6 + ((polyMatRow 7).2.2 : ℝ) * w 7
          + ((polyMatRow 8).2.2 : ℝ) * w 8 + ((polyMatRow 9).2.2 : ℝ) * w 9
          + ((polyMatRow 10).2.2 : ℝ) * w 10) * a3Param F
      = rowLhs 0 + rowLhs 1 + rowLhs 2 + rowLhs 3 + rowLhs 4 + rowLhs 5
          + rowLhs 6 + rowLhs 7 + rowLhs 8 + rowLhs 9 + rowLhs 10 := by
    dsimp only [rowLhs]; ring
  have r0 : rowLhs 0 ≤ ((sharpBoxBVec b).get 0 : ℝ) * w 0 := hw_row 0
  have r1 : rowLhs 1 ≤ ((sharpBoxBVec b).get 1 : ℝ) * w 1 := hw_row 1
  have r2 : rowLhs 2 ≤ ((sharpBoxBVec b).get 2 : ℝ) * w 2 := hw_row 2
  have r3 : rowLhs 3 ≤ ((sharpBoxBVec b).get 3 : ℝ) * w 3 := hw_row 3
  have r4 : rowLhs 4 ≤ ((sharpBoxBVec b).get 4 : ℝ) * w 4 := hw_row 4
  have r5 : rowLhs 5 ≤ ((sharpBoxBVec b).get 5 : ℝ) * w 5 := hw_row 5
  have r6 : rowLhs 6 ≤ ((sharpBoxBVec b).get 6 : ℝ) * w 6 := hw_row 6
  have r7 : rowLhs 7 ≤ ((sharpBoxBVec b).get 7 : ℝ) * w 7 := hw_row 7
  have r8 : rowLhs 8 ≤ ((sharpBoxBVec b).get 8 : ℝ) * w 8 := hw_row 8
  have r9 : rowLhs 9 ≤ ((sharpBoxBVec b).get 9 : ℝ) * w 9 := hw_row 9
  have r10 : rowLhs 10 ≤ ((sharpBoxBVec b).get 10 : ℝ) * w 10 := hw_row 10
  linarith only [hm1, hm2, hm3, hsum_id, hubR, r0, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10]

private lemma checkSharpBoxEmpty_sound {b : SharpBox} {yInfeas : List Int}
    (hempty : checkSharpBoxEmpty b yInfeas = true)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hb : InSharpBox b F) : False := by
  dsimp only [checkSharpBoxEmpty] at hempty
  change (checkFarkasDualGe (sharpBoxBVec b) yInfeas 0 0 0).1 &&
    decide ((checkFarkasDualGe (sharpBoxBVec b) yInfeas 0 0 0).2 < 0) = true at hempty
  rcases hfd : checkFarkasDualGe (sharpBoxBVec b) yInfeas 0 0 0 with ⟨ok, ub⟩
  rw [hfd] at hempty
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hempty
  obtain ⟨rfl, hub_neg⟩ := hempty
  have hle := checkFarkasDualGe_sound hF hunit hb hfd
  have hubR : (ub : ℝ) < 0 := by exact_mod_cast hub_neg
  push_cast at hle
  linarith only [hle, hubR]

/-! #### 1D `secant1D` upper-bound lemmas (`x²`, `(a₁/32)²`, `(a₁/32)^{3/2}`, `(a₁/32)^{5/2}`) -/

private lemma sq_le_secant1D {u0 u1 : ℚ} {x : ℝ}
    (hlo : (u0 : ℝ) ≤ x) (hhi : x ≤ (u1 : ℝ)) :
    x ^ 2 ≤ ((secant1D u0 u1 (u0 * u0) (u1 * u1)).1 : ℝ)
      + ((secant1D u0 u1 (u0 * u0) (u1 * u1)).2 : ℝ) * x := by
  unfold secant1D
  split_ifs with hle
  · have hu10 : (u1 : ℝ) ≤ (u0 : ℝ) := by exact_mod_cast hle
    have hx : x = (u1 : ℝ) := le_antisymm hhi (hu10.trans hlo)
    subst hx
    push_cast; ring_nf; exact le_rfl
  · have hlt : (u0 : ℝ) < (u1 : ℝ) := by exact_mod_cast not_le.1 hle
    have hne : (u1 : ℝ) - (u0 : ℝ) ≠ 0 := (sub_pos.2 hlt).ne'
    have hrhs : (((u0 * u0 - ((u1 * u1 - u0 * u0) / (u1 - u0)) * u0 : ℚ) : ℝ)
        + (((u1 * u1 - u0 * u0) / (u1 - u0) : ℚ) : ℝ) * x)
        = ((u0 : ℝ) + (u1 : ℝ)) * x - (u0 : ℝ) * (u1 : ℝ) := by
      push_cast; field_simp [hne]; ring
    rw [hrhs]
    exact sq_secant_le hlo hhi

private lemma secant1D_div32_eq_secantVal {x0 x1 f0 f1 : ℚ} {a1 : ℝ}
    (hlt : ¬ x1 ≤ x0) :
    ((secant1D x0 x1 f0 f1).1 : ℝ) + ((secant1D x0 x1 f0 f1).2 : ℝ) * a1
      = secantVal ((x0 / 32 : ℚ) : ℝ) ((x1 / 32 : ℚ) : ℝ) (f0 : ℝ) (f1 : ℝ) (a1 / 32) := by
  have hltQ : x0 < x1 := not_le.1 hlt
  have hltR : ((x0 / 32 : ℚ) : ℝ) < ((x1 / 32 : ℚ) : ℝ) := by
    push_cast; linarith [show (x0 : ℝ) < (x1 : ℝ) by exact_mod_cast hltQ]
  have hne : (x1 : ℝ) - (x0 : ℝ) ≠ 0 :=
    (sub_pos.2 (show (x0 : ℝ) < (x1 : ℝ) by exact_mod_cast hltQ)).ne'
  unfold secant1D secantVal
  simp only [hlt, hltR, ↓reduceIte]
  push_cast
  field_simp [hne]
  ring

private lemma m_sq_le_secant1D {x0 x1 : ℚ} {a1 : ℝ}
    (hlo : (x0 : ℝ) ≤ a1) (hhi : a1 ≤ (x1 : ℝ)) :
    (a1 / 32) ^ 2 ≤ ((secant1D x0 x1 ((x0 / 32) * (x0 / 32)) ((x1 / 32) * (x1 / 32))).1 : ℝ)
      + ((secant1D x0 x1 ((x0 / 32) * (x0 / 32)) ((x1 / 32) * (x1 / 32))).2 : ℝ) * a1 := by
  by_cases hle : x1 ≤ x0
  · unfold secant1D; simp only [hle, ↓reduceIte]
    have hx10 : (x1 : ℝ) ≤ (x0 : ℝ) := by exact_mod_cast hle
    have hx : a1 = (x1 : ℝ) := le_antisymm hhi (hx10.trans hlo)
    subst hx; push_cast; ring_nf; exact le_rfl
  · rw [secant1D_div32_eq_secantVal hle]
    have hltQ : x0 < x1 := not_le.1 hle
    have hltX : (x0 : ℝ) < (x1 : ℝ) := by exact_mod_cast hltQ
    have hneX : (x1 : ℝ) - (x0 : ℝ) ≠ 0 := (sub_pos.2 hltX).ne'
    have hltR : ((x0 / 32 : ℚ) : ℝ) < ((x1 / 32 : ℚ) : ℝ) := by push_cast; linarith
    unfold secantVal
    simp only [hltR, ↓reduceIte]
    set m0 : ℝ := ((x0 / 32 : ℚ) : ℝ)
    set m1 : ℝ := ((x1 / 32 : ℚ) : ℝ)
    have hm_lo : m0 ≤ a1 / 32 := by dsimp only [m0]; push_cast; linarith
    have hm_hi : a1 / 32 ≤ m1 := by dsimp only [m1]; push_cast; linarith
    have hrhs : (((x0 / 32) * (x0 / 32) : ℚ) : ℝ)
          + (((((x1 / 32) * (x1 / 32) : ℚ) : ℝ) - (((x0 / 32) * (x0 / 32) : ℚ) : ℝ))
              / (m1 - m0)) * (a1 / 32 - m0)
        = (m0 + m1) * (a1 / 32) - m0 * m1 := by
      dsimp only [m0, m1]; push_cast; field_simp [hneX]; ring
    rw [hrhs]
    exact sq_secant_le hm_lo hm_hi

private lemma m_pow15_le_secant1D {x0 x1 smLo smHi : ℚ} {a1 : ℝ}
    (hx0_nn : 0 ≤ x0) (hlo : (x0 : ℝ) ≤ a1) (hhi : a1 ≤ (x1 : ℝ))
    (hsmLo_nn : 0 ≤ smLo) (hsmHi_nn : 0 ≤ smHi)
    (hsmLo_sq : x0 / 32 ≤ smLo * smLo) (hsmHi_sq : x1 / 32 ≤ smHi * smHi) :
    (a1 / 32) * √(a1 / 32)
      ≤ ((secant1D x0 x1 ((x0 / 32) * smLo) ((x1 / 32) * smHi)).1 : ℝ)
        + ((secant1D x0 x1 ((x0 / 32) * smLo) ((x1 / 32) * smHi)).2 : ℝ) * a1 := by
  have hm0_nn : (0 : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by exact_mod_cast div_nonneg hx0_nn (by norm_num)
  have hm_lo : ((x0 / 32 : ℚ) : ℝ) ≤ a1 / 32 := by push_cast; linarith
  have hm_hi : a1 / 32 ≤ ((x1 / 32 : ℚ) : ℝ) := by push_cast; linarith
  have hm1_nn : (0 : ℝ) ≤ ((x1 / 32 : ℚ) : ℝ) := hm0_nn.trans (hm_lo.trans hm_hi)
  have huLo_nn : (0 : ℝ) ≤ (((x0 / 32) * smLo : ℚ) : ℝ) :=
    by exact_mod_cast mul_nonneg (div_nonneg hx0_nn (by norm_num)) hsmLo_nn
  have huHi_nn : (0 : ℝ) ≤ (((x1 / 32) * smHi : ℚ) : ℝ) := by
    have hx1_nn : (0 : ℚ) ≤ x1 / 32 := by exact_mod_cast hm1_nn
    exact_mod_cast mul_nonneg hx1_nn hsmHi_nn
  have hcLo : (((x0 / 32 : ℚ) : ℝ)) ^ 3 ≤ ((((x0 / 32) * smLo : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x0 / 32 : ℚ) : ℝ) ≤ (smLo : ℝ) * (smLo : ℝ) := by exact_mod_cast hsmLo_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (sq_nonneg ((x0 / 32 : ℚ) : ℝ))
    push_cast at hm ⊢; linarith
  have hcHi : (((x1 / 32 : ℚ) : ℝ)) ^ 3 ≤ ((((x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x1 / 32 : ℚ) : ℝ) ≤ (smHi : ℝ) * (smHi : ℝ) := by exact_mod_cast hsmHi_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (sq_nonneg ((x1 / 32 : ℚ) : ℝ))
    push_cast at hm ⊢; linarith
  by_cases hle : x1 ≤ x0
  · unfold secant1D; simp only [hle, ↓reduceIte]
    have hx10 : ((x1 / 32 : ℚ) : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by
      exact_mod_cast div_le_div_of_nonneg_right hle (by norm_num : (0 : ℚ) ≤ 32)
    have hx : a1 / 32 = ((x1 / 32 : ℚ) : ℝ) := le_antisymm hm_hi (hx10.trans hm_lo)
    rw [hx]
    have hsq : (((x1 / 32 : ℚ) : ℝ) * √((x1 / 32 : ℚ) : ℝ)) ^ 2
        ≤ ((((x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hm1_nn]; linarith
    rw [← Real.sqrt_sq (by positivity : 0 ≤ ((x1 / 32 : ℚ) : ℝ) * √((x1 / 32 : ℚ) : ℝ)),
      ← Real.sqrt_sq huHi_nn]
    exact (Real.sqrt_le_sqrt hsq).trans_eq (by ring)
  · rw [secant1D_div32_eq_secantVal hle]
    exact pow15_le_secantVal hm0_nn hm_lo hm_hi huLo_nn huHi_nn hcLo hcHi

private lemma m_pow25_le_secant1D {x0 x1 smLo smHi : ℚ} {a1 : ℝ}
    (hx0_nn : 0 ≤ x0) (hlo : (x0 : ℝ) ≤ a1) (hhi : a1 ≤ (x1 : ℝ))
    (hsmLo_nn : 0 ≤ smLo) (hsmHi_nn : 0 ≤ smHi)
    (hsmLo_sq : x0 / 32 ≤ smLo * smLo) (hsmHi_sq : x1 / 32 ≤ smHi * smHi) :
    (a1 / 32) ^ 2 * √(a1 / 32)
      ≤ ((secant1D x0 x1 ((x0 / 32) * (x0 / 32) * smLo) ((x1 / 32) * (x1 / 32) * smHi)).1 : ℝ)
        + ((secant1D x0 x1 ((x0 / 32) * (x0 / 32) * smLo) ((x1 / 32) * (x1 / 32) * smHi)).2 : ℝ)
          * a1 := by
  have hm0_nn : (0 : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by exact_mod_cast div_nonneg hx0_nn (by norm_num)
  have hm_lo : ((x0 / 32 : ℚ) : ℝ) ≤ a1 / 32 := by push_cast; linarith
  have hm_hi : a1 / 32 ≤ ((x1 / 32 : ℚ) : ℝ) := by push_cast; linarith
  have hm1_nn : (0 : ℝ) ≤ ((x1 / 32 : ℚ) : ℝ) := hm0_nn.trans (hm_lo.trans hm_hi)
  have hvLo_nn : (0 : ℝ) ≤ (((x0 / 32) * (x0 / 32) * smLo : ℚ) : ℝ) := by
    have hq : (0 : ℚ) ≤ x0 / 32 := div_nonneg hx0_nn (by norm_num)
    exact_mod_cast mul_nonneg (mul_nonneg hq hq) hsmLo_nn
  have hvHi_nn : (0 : ℝ) ≤ (((x1 / 32) * (x1 / 32) * smHi : ℚ) : ℝ) := by
    have hq : (0 : ℚ) ≤ x1 / 32 := by exact_mod_cast hm1_nn
    exact_mod_cast mul_nonneg (mul_nonneg hq hq) hsmHi_nn
  have hcLo : (((x0 / 32 : ℚ) : ℝ)) ^ 5 ≤ ((((x0 / 32) * (x0 / 32) * smLo : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x0 / 32 : ℚ) : ℝ) ≤ (smLo : ℝ) * (smLo : ℝ) := by exact_mod_cast hsmLo_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (pow_nonneg hm0_nn 4)
    push_cast at hm ⊢; linarith
  have hcHi : (((x1 / 32 : ℚ) : ℝ)) ^ 5 ≤ ((((x1 / 32) * (x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x1 / 32 : ℚ) : ℝ) ≤ (smHi : ℝ) * (smHi : ℝ) := by exact_mod_cast hsmHi_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (pow_nonneg hm1_nn 4)
    push_cast at hm ⊢; linarith
  by_cases hle : x1 ≤ x0
  · unfold secant1D; simp only [hle, ↓reduceIte]
    have hx10 : ((x1 / 32 : ℚ) : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by
      exact_mod_cast div_le_div_of_nonneg_right hle (by norm_num : (0 : ℚ) ≤ 32)
    have hx : a1 / 32 = ((x1 / 32 : ℚ) : ℝ) := le_antisymm hm_hi (hx10.trans hm_lo)
    rw [hx]
    have hsq : (((x1 / 32 : ℚ) : ℝ) ^ 2 * √((x1 / 32 : ℚ) : ℝ)) ^ 2
        ≤ ((((x1 / 32) * (x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hm1_nn]; linarith
    rw [← Real.sqrt_sq (by positivity : 0 ≤ ((x1 / 32 : ℚ) : ℝ) ^ 2 * √((x1 / 32 : ℚ) : ℝ)),
      ← Real.sqrt_sq hvHi_nn]
    exact (Real.sqrt_le_sqrt hsq).trans_eq (by ring)
  · rw [secant1D_div32_eq_secantVal hle]
    exact pow25_le_secantVal hm0_nn hm_lo hm_hi hvLo_nn hvHi_nn hcLo hcHi

/-! #### Exact Gaussian expectation of `sharpBasePoly` and `checkCellFarkasOK` soundness -/

private lemma gaussE_sharpBasePoly_eq (c : SharpSOSCell)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    let S : ℝ := (sharpParamScale : ℝ)
    let J1 := J2 (gaussE d) F
    let J2p := J4c (gaussE d) F
    let J3 := J6 (gaussE d) F
    gaussE d (sharpBasePoly c F)
      = (c.c0 : ℝ) / S
        + (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
        - ((c.c4 : ℝ) / S) * sParam F
        + ((c.mr6 : ℝ) / S) * (gaussE d (F ^ 6) - 15)
        + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1Param F + (1 / 6 : ℝ) * a2Param F)
        + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1Param F)
        + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1Param F)
        + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2Param F)
        + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3Param F)
        + ((c.qj4.getD 0 0 : ℝ) / S) * gaussE d (J1 ^ 4)
        + ((c.qj4.getD 1 0 : ℝ) / S) * gaussE d (J2p ^ 4)
        + ((c.qj4.getD 2 0 : ℝ) / S) * gaussE d (J3 ^ 4)
        + ((c.qj4.getD 3 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J2p ^ 2)
        + ((c.qj4.getD 4 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J3 ^ 2)
        + ((c.qj4.getD 5 0 : ℝ) / S) * gaussE d (J2p ^ 2 * J3 ^ 2)
        + (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * trM3Param F)
        + ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1Param F)
        + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2Param F)
        + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3Param F) := by
  intro S J1 J2p J3
  have hE := gaussE_isGaussianExpectation d
  have houF : ouL F = -(C 4 * F) := by simpa only [map_ofNat] using hF.eig
  have hgF : gaussE d F = 0 := by
    have h := gE_orthog_of_ouL hE (P := 1) (Q := F) (a := 0) (b := 4)
      (by simp [ouL_apply]) houF (by norm_num)
    simpa using h
  have hgF_J1 : gaussE d (F * J1) = 0 :=
    gE_orthog_of_ouL hE houF hF.ouL_J2_C (by norm_num)
  have hgF_J3 : gaussE d (F * J3) = 0 :=
    gE_orthog_of_ouL hE houF hF.ouL_J6_C (by norm_num)
  have hg1 : gaussE d 1 = 1 := by
    rw [show (1 : MvPolynomial (Fin d) ℝ) = C 1 from rfl, gE_C hE]
  have hg3 : gaussE d 3 = 3 := by
    rw [show (3 : MvPolynomial (Fin d) ℝ) = C 3 from map_ofNat C 3, gE_C hE]
  have hg15 : gaussE d 15 = 15 := by
    rw [show (15 : MvPolynomial (Fin d) ℝ) = C 15 from map_ofNat C 15, gE_C hE]
  have hs_def : gaussE d (F ^ 4) - 3 = sParam F := rfl
  have hlst1 : gaussE d (3 * F ^ 2) - gaussE d (F ^ 4) + gaussE d (3 * F ^ 2 * u1Poly F) = 0 := by
    have h := gE_lst1_zero hF; rwa [map_add, map_sub] at h
  have hxj2 : gaussE d (F ^ 3) - gaussE d (6 * (F * J4c (gaussE d) F)) = 0 := by
    have h := hF.gE_F3_sub_six_F_J4c; rwa [map_sub] at h
  have hgJ1_sq : gaussE d (J1 ^ 2) = (1 / 16 : ℝ) * a1Param F := by unfold J1 a1Param; ring
  have hgJ2_sq : gaussE d (J2p ^ 2) = (1 / 36 : ℝ) * a2Param F := by unfold J2p a2Param; ring
  have hgJ3_sq : gaussE d (J3 ^ 2) = (1 / 16 : ℝ) * a3Param F := by unfold J3 a3Param; ring
  have hgJ1_3 : gaussE d (J1 ^ 3) = 8 * trM3Param F := by unfold J1 trM3Param; ring
  have hNoMw : gaussE d (sharpBasePolyNoMw c F)
      = (c.c0 : ℝ) / S
        + (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
        - ((c.c4 : ℝ) / S) * sParam F
        + ((c.mr6 : ℝ) / S) * (gaussE d (F ^ 6) - 15)
        + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1Param F + (1 / 6 : ℝ) * a2Param F)
        + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1Param F)
        + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1Param F)
        + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2Param F)
        + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3Param F)
        + ((c.qj4.getD 0 0 : ℝ) / S) * gaussE d (J1 ^ 4)
        + ((c.qj4.getD 1 0 : ℝ) / S) * gaussE d (J2p ^ 4)
        + ((c.qj4.getD 2 0 : ℝ) / S) * gaussE d (J3 ^ 4)
        + ((c.qj4.getD 3 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J2p ^ 2)
        + ((c.qj4.getD 4 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J3 ^ 2)
        + ((c.qj4.getD 5 0 : ℝ) / S) * gaussE d (J2p ^ 2 * J3 ^ 2)
        + (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * trM3Param F) := by
    unfold sharpBasePolyNoMw
    dsimp only []
    simp only [map_add, map_sub, C_mul_apply, gE_C hE]
    rw [hgF, hunit, hg1, hg3, hg15, hs_def, hlst1,
      gE_F2_u2 hF hunit, gE_F2_u3 hF hunit,
      hgF_J1, hgF_J3, hxj2,
      hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE, hF.orthog_J4c_J6 hE,
      hgJ1_sq, hgJ2_sq, hgJ3_sq, hgJ1_3]
    dsimp only [S, J1, J2p, J3]
    ring
  have hMw : gaussE d (sharpMwPoly c F)
      = ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1Param F)
        + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2Param F)
        + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3Param F) := by
    unfold sharpMwPoly
    dsimp only []
    simp only [map_add, C_mul_apply,
      hF.gE_gam_J2_self, hF.gE_gam_J4c_self, hF.gE_gam_J6_self,
      hF.gE_gam_J2_J4c, hF.gE_gam_J2_J6, hF.gE_gam_J4c_J6]
    dsimp only [S]
    ring
  unfold sharpBasePoly
  rw [map_add, hNoMw, hMw]
  ring

private lemma extract_tightened_box_and_m6 {c : SharpSOSCell}
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hb : InSharpBox (sharpCellBox c) F)
    (hokBox : farkasOkBoxExt c = true) (hokWits : farkasOkWitsExt c = true) :
    let x0 := c.tightLo.getD 0 0; let y0 := c.tightLo.getD 1 0; let z0 := c.tightLo.getD 2 0
    let x1 := c.tightHi.getD 0 0; let y1 := c.tightHi.getD 1 0; let z1 := c.tightHi.getD 2 0
    (0 ≤ x0 ∧ (x0 : ℝ) ≤ a1Param F ∧ a1Param F ≤ (x1 : ℝ)) ∧
    (0 ≤ y0 ∧ (y0 : ℝ) ≤ a2Param F ∧ a2Param F ≤ (y1 : ℝ)) ∧
    (0 ≤ z0 ∧ (z0 : ℝ) ≤ a3Param F ∧ a3Param F ≤ (z1 : ℝ)) ∧
    (0 ≤ c.omegaOp ∧ a1Param F / 32 ≤ ((c.omegaOp : ℝ) / (sharpOmScale : ℝ)) ^ 2) ∧
    gaussE d (F ^ 6) - 15 ≤ (c.m6Ub : ℝ) := by
  intro x0 y0 z0 x1 y1 z1
  dsimp only [farkasOkBoxExt] at hokBox
  simp only [Bool.and_eq_true, and_assoc, List.all_eq_true, List.mem_range] at hokBox
  rcases hokBox with ⟨_tl1, _tl2, _tl3, _tl4, hbox_all⟩
  dsimp only [farkasOkWitsExt] at hokWits
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, and_assoc] at hokWits
  rcases hokWits with ⟨_hw1, _hw2, hw3, hw4, _hw5, _hw6,
    hw7, hw8, hw9, hw10, hw11, _hw12, _hw13, _hw14, hw15, hw16⟩
  obtain ⟨ha1_nn, _, ha2_nn, _, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  have hcoord_bounds : ∀ coord < 3,
      let tlo := c.tightLo.getD coord 0
      let thi := c.tightHi.getD coord 0
      let val : ℝ := if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F
      0 ≤ tlo ∧ (tlo : ℝ) ≤ val ∧ val ≤ (thi : ℝ) := fun coord hlt ↦ by
    have hc := hbox_all coord hlt
    dsimp only at hc ⊢
    set tlo := c.tightLo.getD coord 0
    set thi := c.tightHi.getD coord 0
    set e1 : ℚ := if coord == 0 then 1 else 0
    set e2 : ℚ := if coord == 1 then 1 else 0
    set e3 : ℚ := if coord == 2 then 1 else 0
    rcases hhi_eq : checkFarkasDualGe (sharpBoxBVecExt (sharpCellBox c))
      (c.boxDualsHi.getD coord []) e1 e2 e3 with ⟨okHi, ubHi⟩
    rw [hhi_eq] at hc
    simp only [decide_eq_true_eq] at hc
    rcases hc with ⟨htlo_nn, _hle, hlo_ok, rfl, hub_hi⟩
    have hhi_val := checkFarkasDualGe_sound hF hunit hb
      (show checkFarkasDualGe (sharpBoxBVec (sharpCellBox c))
        (c.boxDualsHi.getD coord []) e1 e2 e3 = (true, ubHi) from hhi_eq)
    have hub_hiR : (ubHi : ℝ) ≤ (thi : ℝ) := by exact_mod_cast hub_hi
    have he_val : (e1 : ℝ) * a1Param F + (e2 : ℝ) * a2Param F + (e3 : ℝ) * a3Param F
        = if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F := by
      rcases coord with _ | _ | _ | coord <;> try omega
      all_goals dsimp only [e1, e2, e3]; simp
    have hval_hi : (if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F)
        ≤ (thi : ℝ) := by linarith only [hhi_val, hub_hiR, he_val]
    have hval_lo : (tlo : ℝ)
        ≤ (if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F) := by
      by_cases hz : tlo = 0
      · rw [hz, Rat.cast_zero]
        rcases coord with _ | _ | _ | coord <;> try omega
        · simpa using ha1_nn
        · simpa using ha2_nn
        · simpa using ha3_nn
      · have hbeq : (tlo == 0) = false := beq_false_of_ne hz
        rw [hbeq] at hlo_ok
        simp only [Bool.false_eq_true, ↓reduceIte] at hlo_ok
        rcases hlo_eq : checkFarkasDualGe (sharpBoxBVecExt (sharpCellBox c))
          (c.boxDualsLo.getD coord []) (-e1) (-e2) (-e3) with ⟨okL, ubNegL⟩
        rw [hlo_eq] at hlo_ok
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hlo_ok
        obtain ⟨rfl, htlo_le⟩ := hlo_ok
        have hlo_val := checkFarkasDualGe_sound hF hunit hb
          (show checkFarkasDualGe (sharpBoxBVec (sharpCellBox c))
            (c.boxDualsLo.getD coord []) (-e1) (-e2) (-e3) = (true, ubNegL) from hlo_eq)
        have htloR : (tlo : ℝ) ≤ -(ubNegL : ℝ) := by exact_mod_cast htlo_le
        push_cast at hlo_val
        linarith only [hlo_val, htloR, he_val]
    exact ⟨htlo_nn, hval_lo, hval_hi⟩
  have hx_b : 0 ≤ x0 ∧ (x0 : ℝ) ≤ a1Param F ∧ a1Param F ≤ (x1 : ℝ) := by
    simpa [x0, x1] using hcoord_bounds 0 (by decide)
  have hy_b : 0 ≤ y0 ∧ (y0 : ℝ) ≤ a2Param F ∧ a2Param F ≤ (y1 : ℝ) := by
    simpa [y0, y1] using hcoord_bounds 1 (by decide)
  have hz_b : 0 ≤ z0 ∧ (z0 : ℝ) ≤ a3Param F ∧ a3Param F ≤ (z1 : ℝ) := by
    simpa [z0, z1] using hcoord_bounds 2 (by decide)
  have hom_sq : a1Param F / 32 ≤ ((c.omegaOp : ℝ) / (sharpOmScale : ℝ)) ^ 2 := by
    have hmHi_le : ((x1 / 32 : ℚ) : ℝ)
        ≤ (((c.omegaOp : ℚ) / (sharpOmScale : ℚ))
            * ((c.omegaOp : ℚ) / (sharpOmScale : ℚ)) : ℝ) := by
      exact_mod_cast hw16
    push_cast at hmHi_le
    linarith only [hx_b.2.2, hmHi_le]
  have hm6_le : gaussE d (F ^ 6) - 15 ≤ (c.m6Ub : ℝ) := by
    have h6_cap := hF.sixth_moment_le_4464675 (gaussE_isGaussianExpectation d) (gaussE_sq_nonneg F)
    rw [hunit] at h6_cap
    have h6_cell := hF.sixth_cumulant_le_cell hunit
    set sTop : ℚ := min c.sHi ((9 / 4 : ℚ) * x1 + (3 / 2 : ℚ) * y1 + (3 / 4 : ℚ) * z1)
    set n3Max : ℚ := 18 * x1
    set n2Max : ℚ := min 576 (max 0 (4 * x1 + 8 * y1 - 4 * z0))
    have hs_le_top : sParam F ≤ (sTop : ℝ) := by
      dsimp only [sTop]; rw [Rat.cast_min]
      refine le_min hb.2.1 ?_
      rw [sParam_eq hF hunit]; push_cast; linarith only [hx_b.2.2, hy_b.2.2, hz_b.2.2]
    have hk3_sq : (gaussE d (F ^ 3)) ^ 2 ≤ (y1 : ℝ) := by
      have h := hF.third_moment_sq_le_a2; rw [hunit, mul_one] at h; linarith only [h, hy_b.2.2]
    have hn3_nn := hF.n3Param_nonneg
    have hn2_nn := hF.n2Param_nonneg
    have hn3_le : n3Param F ≤ (n3Max : ℝ) := by
      unfold n3Param; dsimp only [n3Max]; push_cast; linarith only [hx_b.2.2]
    have hn2_le : n2Param F ≤ (n2Max : ℝ) := by
      dsimp only [n2Max]; rw [Rat.cast_min, Rat.cast_max, Rat.cast_zero]
      refine le_min ?_ (le_max_of_le_right ?_)
      · rw [hF.n2Param_eq_invH2]
        have hinv := hF.invH2_le; rw [hunit] at hinv; push_cast; linarith only [hinv]
      · unfold n2Param; push_cast; linarith only [hx_b.2.2, hy_b.2.2, hz_b.2.1]
    have hsn3_nn : (0 : ℝ) ≤ (c.sn3Ub : ℝ) := by exact_mod_cast hw7
    have hsn2_nn : (0 : ℝ) ≤ (c.sn2Ub : ℝ) := by exact_mod_cast hw9
    have hsn3_le : √(n3Param F) ≤ (c.sn3Ub : ℝ) := by
      have hsq : n3Param F ≤ (c.sn3Ub : ℝ) ^ 2 := by
        have hq : (n3Max : ℝ) ≤ (c.sn3Ub : ℝ) * (c.sn3Ub : ℝ) := by exact_mod_cast hw8
        linarith only [hn3_le, hq]
      rw [← Real.sqrt_sq hsn3_nn]; exact Real.sqrt_le_sqrt hsq
    have hsn2_le : √(n2Param F) ≤ (c.sn2Ub : ℝ) := by
      have hsq : n2Param F ≤ (c.sn2Ub : ℝ) ^ 2 := by
        have hq : (n2Max : ℝ) ≤ (c.sn2Ub : ℝ) * (c.sn2Ub : ℝ) := by exact_mod_cast hw10
        linarith only [hn2_le, hq]
      rw [← Real.sqrt_sq hsn2_nn]; exact Real.sqrt_le_sqrt hsq
    have hp1 : n3Param F * √(n3Param F) ≤ (n3Max : ℝ) * (c.sn3Ub : ℝ) :=
      mul_le_mul hn3_le hsn3_le (Real.sqrt_nonneg _) (hn3_nn.trans hn3_le)
    have hp2 : n3Param F * √(n2Param F) ≤ (n3Max : ℝ) * (c.sn2Ub : ℝ) :=
      mul_le_mul hn3_le hsn2_le (Real.sqrt_nonneg _) (hn3_nn.trans hn3_le)
    have hp3 : √(n3Param F) * n2Param F ≤ (c.sn3Ub : ℝ) * (n2Max : ℝ) :=
      mul_le_mul hsn3_le hn2_le hn2_nn hsn3_nn
    have hp4 : n2Param F * √(n2Param F) ≤ (n2Max : ℝ) * (c.sn2Ub : ℝ) :=
      mul_le_mul hn2_le hsn2_le (Real.sqrt_nonneg _) (hn2_nn.trans hn2_le)
    set rhsQ : ℚ := 15 * sTop + 10 * y1
      + (140 / 9 : ℚ) * n3Max * c.sn3Ub + (165 / 2 : ℚ) * n3Max * c.sn2Ub
      + (1395 / 8 : ℚ) * c.sn3Ub * n2Max + (795 / 16 : ℚ) * n2Max * c.sn2Ub
    have hm6_form : gaussE d (F ^ 6) - 15 ≤ min (4464660 : ℝ) (rhsQ : ℝ) := by
      refine le_min (by linarith only [h6_cap]) ?_
      have hcast : (rhsQ : ℝ)
          = 15 * (sTop : ℝ) + 10 * (y1 : ℝ)
            + (140 / 9 : ℝ) * ((n3Max : ℝ) * (c.sn3Ub : ℝ))
            + (165 / 2 : ℝ) * ((n3Max : ℝ) * (c.sn2Ub : ℝ))
            + (1395 / 8 : ℝ) * ((c.sn3Ub : ℝ) * (n2Max : ℝ))
            + (795 / 16 : ℝ) * ((n2Max : ℝ) * (c.sn2Ub : ℝ)) := by
        dsimp only [rhsQ]; push_cast; ring
      rw [hcast]
      linarith only [h6_cell, hs_le_top, hk3_sq, hp1, hp2, hp3, hp4]
    rcases hw11 with hw11_old | hw11_sym
    · have hw11R : min (4464660 : ℝ) (rhsQ : ℝ) ≤ (c.m6Ub : ℝ) := by
        have hq : ((min (4464660 : ℚ) rhsQ : ℚ) : ℝ) ≤ (c.m6Ub : ℝ) := by exact_mod_cast hw11_old
        have h44 : ((4464660 : ℚ) : ℝ) = 4464660 := by norm_num
        rwa [Rat.cast_min, h44] at hq
      exact hm6_form.trans hw11R
    · rcases hopt : c.symM6 with _ | ⟨sBt, sCt, sMh, sBh⟩
      · simp [checkSymM6Ok, hopt] at hw11_sym
      · simp only [checkSymM6Ok, hopt, Bool.and_eq_true, decide_eq_true_eq, and_assoc] at hw11_sym
        rcases hw11_sym with ⟨hBt0, hBt2, hCt0, hCt2, hMh0, hMh2, hBh0, hBh2, hsym_le⟩
        have hM_nn : (0 : ℝ) ≤ (c.smHiUb : ℝ) := by exact_mod_cast hw3
        have hM_le : √(a1Param F / 32) ≤ (c.smHiUb : ℝ) := by
          have hq : ((x1 / 32 : ℚ) : ℝ) ≤ (c.smHiUb : ℝ) * (c.smHiUb : ℝ) := by exact_mod_cast hw4
          push_cast at hq
          rw [← Real.sqrt_sq hM_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hx_b.2.2, hq])
        have hBt_nn : (0 : ℝ) ≤ (sBt : ℝ) := by exact_mod_cast hBt0
        have hBt_le : √(a2Param F / 216) ≤ (sBt : ℝ) := by
          have hq : ((y1 / 216 : ℚ) : ℝ) ≤ (sBt : ℝ) * (sBt : ℝ) := by exact_mod_cast hBt2
          push_cast at hq
          rw [← Real.sqrt_sq hBt_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hy_b.2.2, hq])
        have hCt_nn : (0 : ℝ) ≤ (sCt : ℝ) := by exact_mod_cast hCt0
        have hCt_le : √(a3Param F / 320) ≤ (sCt : ℝ) := by
          have hq : ((z1 / 320 : ℚ) : ℝ) ≤ (sCt : ℝ) * (sCt : ℝ) := by exact_mod_cast hCt2
          push_cast at hq
          rw [← Real.sqrt_sq hCt_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hz_b.2.2, hq])
        have hB_le : √((a1Param F + 2 * a2Param F - a3Param F) / 144)
            ≤ ((c.sn2Ub / 24 : ℚ) : ℝ) := by
          have hB_nn : (0 : ℝ) ≤ ((c.sn2Ub / 24 : ℚ) : ℝ) := by
            push_cast; linarith only [hsn2_nn]
          have hq : (n2Max : ℝ) ≤ (c.sn2Ub : ℝ) * (c.sn2Ub : ℝ) := by exact_mod_cast hw10
          have hdiv : (a1Param F + 2 * a2Param F - a3Param F) / 144
              ≤ ((c.sn2Ub / 24 : ℚ) : ℝ) ^ 2 := by
            have hn2_eq : n2Param F = 4 * a1Param F + 8 * a2Param F - 4 * a3Param F := rfl
            push_cast
            linarith only [hn2_le, hn2_eq, hq]
          rw [← Real.sqrt_sq hB_nn]
          exact Real.sqrt_le_sqrt hdiv
        have hMh_nn : (0 : ℝ) ≤ (sMh : ℝ) := by exact_mod_cast hMh0
        have hMh_le : √(√(a1Param F / 32)) ≤ (sMh : ℝ) := by
          have hq : (c.smHiUb : ℝ) ≤ (sMh : ℝ) * (sMh : ℝ) := by exact_mod_cast hMh2
          rw [← Real.sqrt_sq hMh_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hM_le, hq])
        have hBh_nn : (0 : ℝ) ≤ (sBh : ℝ) := by exact_mod_cast hBh0
        have hBh_le : √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)) ≤ (sBh : ℝ) := by
          have hq : ((c.sn2Ub / 24 : ℚ) : ℝ) ≤ (sBh : ℝ) * (sBh : ℝ) := by exact_mod_cast hBh2
          rw [← Real.sqrt_sq hBh_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hB_le, hq])
        have h6_sym := hF.sixth_cumulant_le_sym hunit
        dsimp only at h6_sym
        have hsym_ub : gaussE d (F ^ 6) - 15
            ≤ (symM6Bound sTop y1 c.smHiUb sBt sCt sMh sBh : ℝ) := by
          have hmono :
              15 * sParam F + 10 * (gaussE d (F ^ 3)) ^ 2
                + 34560 * (√(a1Param F / 32)) ^ 2 * √(a2Param F / 216)
                + 69120 * √(a1Param F / 32) * (√(a2Param F / 216)) ^ 2
                + 259200 * √(a1Param F / 32) * √(a2Param F / 216) * √(a3Param F / 320)
                + 115200 * √(a1Param F / 32) * (√(a3Param F / 320)) ^ 2
                + 725760 * (√(a2Param F / 216)) ^ 2 * √(a3Param F / 320)
                + 1209600 * √(a2Param F / 216) * (√(a3Param F / 320)) ^ 2
                + 768000 * (√(a3Param F / 320)) ^ 3
                + 5760 * (√(a1Param F / 32)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
                + 233280 * (√(a2Param F / 216) * √(√(a1Param F / 32))) ^ 2
                + 345600 * (√(a2Param F / 216) * √(√(a1Param F / 32)))
                    * (√(a3Param F / 320)
                        * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
                + 116640 * (√(a2Param F / 216)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
                + 34560 * (√(a2Param F / 216)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
                    * (√(a3Param F / 320) * √(√(a1Param F / 32)))
                + 259200 * (√(a3Param F / 320)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
                + 46080 * (√(a3Param F / 320) * √(√(a1Param F / 32)))
                    * (√(a1Param F / 32) * √(√(a1Param F / 32)))
                + 230400 * (√(a3Param F / 320) * √(√(a1Param F / 32))) ^ 2
              ≤ (symM6Bound sTop y1 c.smHiUb sBt sCt sMh sBh : ℝ) := by
            unfold symM6Bound
            push_cast
            gcongr
          linarith only [h6_sym, hmono]
        have hq_m6 : (symM6Bound sTop y1 c.smHiUb sBt sCt sMh sBh : ℝ) ≤ (c.m6Ub : ℝ) := by
          exact_mod_cast hsym_le
        exact hsym_ub.trans hq_m6
  exact ⟨hx_b, hy_b, hz_b, ⟨hw15, hom_sq⟩, hm6_le⟩

/-! ### Section 3: Extended Farkas soundness (`P_J4c`, cross-quartics, `mcAffine`) -/

private lemma aff3Eval_amgm {rho : ℚ} (a b : ℚ × ℚ × ℚ × ℚ) (x y z : ℝ) :
    aff3Eval (amgmAff rho a b) x y z
      = (1 / 2 : ℝ) * ((rho : ℝ) * aff3Eval a x y z + (1 / (rho : ℝ)) * aff3Eval b x y z) := by
  unfold amgmAff
  rw [aff3Eval_add, aff3Eval_scale, aff3Eval_scale]
  push_cast; ring

private lemma j24PolyAff_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    {x0 x1 y0 y1 z0 z1 : ℚ}
    (hx0 : (x0 : ℝ) ≤ a1Param F) (hx1 : a1Param F ≤ (x1 : ℝ))
    (hy0 : (y0 : ℝ) ≤ a2Param F) (hy1 : a2Param F ≤ (y1 : ℝ))
    (hz0 : (z0 : ℝ) ≤ a3Param F) (hz1 : a3Param F ≤ (z1 : ℝ)) :
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ aff3Eval (j24PolyAff x0 x1 y0 y1 z0 z1) (a1Param F) (a2Param F) (a3Param F) := by
  set a1 := a1Param F; set a2 := a2Param F; set a3 := a3Param F
  set M2 : ℝ := a1 / 32
  set B2 : ℝ := (a1 + 2 * a2 - a3) / 144
  set Bt2 : ℝ := a2 / 216
  set Ct2 : ℝ := a3 / 320
  have hM_eq : M2 = ((1 / 32 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    dsimp only [M2]; push_cast; ring
  have hB_eq : B2 = ((1 / 144 : ℚ) : ℝ) * a1 + ((1 / 72 : ℚ) : ℝ) * a2
      + ((-1 / 144 : ℚ) : ℝ) * a3 := by
    dsimp only [B2]; push_cast; ring
  have hBt_eq : Bt2 = ((0 : ℚ) : ℝ) * a1 + ((1 / 216 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    dsimp only [Bt2]; push_cast; ring
  have hCt_eq : Ct2 = ((0 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((1 / 320 : ℚ) : ℝ) * a3 := by
    dsimp only [Ct2]; push_cast; ring
  have hM0 : ((x0 / 32 : ℚ) : ℝ) ≤ M2 := by dsimp only [M2]; push_cast; linarith
  have hM1 : M2 ≤ ((x1 / 32 : ℚ) : ℝ) := by dsimp only [M2]; push_cast; linarith
  have hB_nn : 0 ≤ B2 := by
    dsimp only [B2, a1, a2, a3]
    exact div_nonneg hF.a1_add_two_a2_sub_a3_nonneg (by norm_num)
  have hB_le1 : B2 ≤ 1 := by
    have h := hF.a1_add_two_a2_sub_a3_le; rw [hunit] at h
    dsimp only [B2, a1, a2, a3]; linarith
  have hB0 : ((max 0 ((x0 + 2 * y0 - z1) / 144) : ℚ) : ℝ) ≤ B2 := by
    rw [Rat.cast_max, Rat.cast_zero]
    refine max_le hB_nn ?_
    dsimp only [B2]; push_cast; linarith
  have hB1 : B2 ≤ ((min 1 ((x1 + 2 * y1 - z0) / 144) : ℚ) : ℝ) := by
    rw [Rat.cast_min, Rat.cast_one]
    refine le_min hB_le1 ?_
    dsimp only [B2]; push_cast; linarith
  have hBt0 : ((y0 / 216 : ℚ) : ℝ) ≤ Bt2 := by dsimp only [Bt2]; push_cast; linarith
  have hBt1 : Bt2 ≤ ((y1 / 216 : ℚ) : ℝ) := by dsimp only [Bt2]; push_cast; linarith
  have hCt0 : ((z0 / 320 : ℚ) : ℝ) ≤ Ct2 := by dsimp only [Ct2]; push_cast; linarith
  have hCt1 : Ct2 ≤ ((z1 / 320 : ℚ) : ℝ) := by dsimp only [Ct2]; push_cast; linarith
  have hpoly : gaussE d (J4c (gaussE d) F ^ 4) ≤
      8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
      + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
      + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 := hF.J4c_pow4_le_poly
  have b0 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (1 / 32, 0, 0))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hM_eq ▸ hM0) (hM_eq ▸ hM1)
  have b1 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (1 / 144, 1 / 72, -1 / 144))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hB_eq ▸ hB0) (hB_eq ▸ hB1)
  have b2 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (0, 1 / 216, 0))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1)
  have b3 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  have b4 := mul_le_mcAffineLin
    (uLin := (1 / 144, 1 / 72, -1 / 144)) (vLin := (1 / 144, 1 / 72, -1 / 144))
    (x := a1) (y := a2) (z := a3)
    (hB_eq ▸ hB0) (hB_eq ▸ hB1) (hB_eq ▸ hB0) (hB_eq ▸ hB1)
  have b5 := mul_le_mcAffineLin (uLin := (1 / 144, 1 / 72, -1 / 144)) (vLin := (0, 1 / 216, 0))
    (x := a1) (y := a2) (z := a3)
    (hB_eq ▸ hB0) (hB_eq ▸ hB1) (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1)
  have b6 := mul_le_mcAffineLin (uLin := (1 / 144, 1 / 72, -1 / 144)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hB_eq ▸ hB0) (hB_eq ▸ hB1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  have b7 := mul_le_mcAffineLin (uLin := (0, 1 / 216, 0)) (vLin := (0, 1 / 216, 0))
    (x := a1) (y := a2) (z := a3)
    (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1) (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1)
  have b8 := mul_le_mcAffineLin (uLin := (0, 1 / 216, 0)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  have b9 := mul_le_mcAffineLin (uLin := (0, 0, 1 / 320)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  dsimp only at b0 b1 b2 b3 b4 b5 b6 b7 b8 b9
  simp only [← hM_eq, ← hB_eq, ← hBt_eq, ← hCt_eq] at b0 b1 b2 b3 b4 b5 b6 b7 b8 b9
  unfold j24PolyAff
  dsimp only
  simp only [aff3Eval_add, aff3Eval_scale]
  push_cast
  linarith [sq M2, sq B2, sq Bt2, sq Ct2]

private lemma j24AffExt_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    {x0 x1 y0 y1 z0 z1 : ℚ}
    (hx0 : (x0 : ℝ) ≤ a1Param F) (hx1 : a1Param F ≤ (x1 : ℝ))
    (hy0 : (y0 : ℝ) ≤ a2Param F) (hy1 : a2Param F ≤ (y1 : ℝ))
    (hz0 : (z0 : ℝ) ≤ a3Param F) (hz1 : a3Param F ≤ (z1 : ℝ)) :
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ aff3Eval (j24AffExt x0 x1 y0 y1 z0 z1) (a1Param F) (a2Param F) (a3Param F) := by
  unfold j24AffExt
  dsimp only
  split_ifs
  · exact j24PolyAff_sound hF hunit hx0 hx1 hy0 hy1 hz0 hz1
  · have h1 := hF.J4c_pow4_le
    have h2 := sq_le_secant1D hy0 hy1
    unfold j24ClassicAff aff3Eval
    dsimp only
    push_cast
    linarith

private lemma checkBranchAffExt_sound {c : SharpSOSCell} {br : ℚ × ℚ × ℚ × ℚ}
    {eta : List Int} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hb : InSharpBox (sharpCellBox c) F)
    (hbr : checkBranchAffExt (sharpBoxBVecExt (sharpCellBox c)) br eta = true) :
    aff3Eval br (a1Param F) (a2Param F) (a3Param F) < (sharpBoundRat : ℝ) := by
  dsimp only [checkBranchAffExt] at hbr
  have hbvec_eq : sharpBoxBVecExt (sharpCellBox c) = sharpBoxBVec (sharpCellBox c) := rfl
  rw [hbvec_eq] at hbr
  rcases hfd : checkFarkasDualGe (sharpBoxBVec (sharpCellBox c)) eta br.2.1 br.2.2.1 br.2.2.2
    with ⟨okD, ubD⟩
  rw [hfd] at hbr
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hbr
  obtain ⟨rfl, hlt_rat⟩ := hbr
  have hle := checkFarkasDualGe_sound hF hunit hb hfd
  have hltR := (Rat.cast_lt (K := ℝ)).2 hlt_rat
  rw [Rat.cast_add] at hltR
  unfold aff3Eval
  linarith only [hle, hltR]

private lemma gaussE_sharpBasePoly_lt_ext {c : SharpSOSCell} (hsf : SharpCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hb : InSharpBox (sharpCellBox c) F)
    (hfarkas : checkCellFarkasExtOK c = true) :
    gaussE d (sharpBasePoly c F) < (sharpBoundRat : ℝ) := by
  dsimp only [checkCellFarkasExtOK] at hfarkas
  simp only [Bool.and_eq_true] at hfarkas
  obtain ⟨⟨⟨hokBox, hokWits⟩, hbr0⟩, hbr1⟩ := hfarkas
  obtain ⟨⟨hx0_nn, ha1_lo, ha1_hi⟩, ⟨_, ha2_lo, ha2_hi⟩, ⟨_, ha3_lo, ha3_hi⟩,
    _, hm6_le⟩ := extract_tightened_box_and_m6 hF hunit hb hokBox hokWits
  have hB0_lt := checkBranchAffExt_sound (F := F) hF hunit hb hbr0
  have hB1_lt := checkBranchAffExt_sound (F := F) hF hunit hb hbr1
  dsimp only [farkasOkWitsExt] at hokWits
  simp only [Bool.and_eq_true, decide_eq_true_eq, and_assoc] at hokWits
  rcases hokWits with ⟨hw1, hw2, hw3, hw4, hw5, hw6,
    _hw7, _hw8, _hw9, _hw10, _hw11, hw12, hw13, hw14, _hw15, _hw16⟩
  set S : ℝ := (sharpParamScale : ℝ)
  have hS_pos : 0 < S := by dsimp only [S]; unfold sharpParamScale; norm_num
  set SQ : ℚ := (sharpParamScale : ℚ)
  set x0 := c.tightLo.getD 0 0; set y0 := c.tightLo.getD 1 0; set z0 := c.tightLo.getD 2 0
  set x1 := c.tightHi.getD 0 0; set y1 := c.tightHi.getD 1 0; set z1 := c.tightHi.getD 2 0
  set xm := (x0 + x1) / 2; set ym := (y0 + y1) / 2; set zm := (z0 + z1) / 2
  set mLo := x0 / 32; set mHi := x1 / 32; set mMid := (mLo + mHi) / 2
  set m2Sec := secant1D x0 x1 (mLo * mLo) (mHi * mHi)
  set m15Sec := secant1D x0 x1 (mLo * c.smLoUb) (mHi * c.smHiUb)
  set m25Sec := secant1D x0 x1 (mLo * mLo * c.smLoUb) (mHi * mHi * c.smHiUb)
  set a3SqSec := secant1D z0 z1 (z0 * z0) (z1 * z1)
  set tr0Lo : ℚ × ℚ := (-(mMid * mMid), (2 * mMid) / 32)
  set tr1Lo : ℚ × ℚ := (-(1 / 2 : ℚ) * c.qm ^ 3, ((3 / 2 : ℚ) * c.qm) / 32)
  set kap3Tan : ℚ × ℚ := (c.qK3 / 2, 1 / (2 * c.qK3))
  set j14_0 : ℚ × ℚ × ℚ × ℚ := (12 * m2Sec.1 + 48 * m25Sec.1, 12 * m2Sec.2 + 48 * m25Sec.2, 0, 0)
  set j14_1 : ℚ × ℚ × ℚ × ℚ := (60 * m2Sec.1, 60 * m2Sec.2, 0, 0)
  set j24Aff := j24AffExt x0 x1 y0 y1 z0 z1
  set j34Aff : ℚ × ℚ × ℚ × ℚ := ((35169 / 256 : ℚ) * a3SqSec.1, 0, 0, (35169 / 256 : ℚ) * a3SqSec.2)
  set j12Wi := aff3Scale (53 / 576 : ℚ) (mcAffineLin x0 x1 y0 y1 (1, 0, 0) (0, 1, 0))
  set j13Wi := aff3Scale (115 / 256 : ℚ) (mcAffineLin x0 x1 z0 z1 (1, 0, 0) (0, 0, 1))
  set j23Wi := aff3Scale (3239 / 576 : ℚ) (mcAffineLin y0 y1 z0 z1 (0, 1, 0) (0, 0, 1))
  set j14Mid := (aff3EvalQ j14_0 xm ym zm + aff3EvalQ j14_1 xm ym zm) / 2
  set j24Mid := aff3EvalQ j24Aff xm ym zm
  set j34Mid := aff3EvalQ j34Aff xm ym zm
  set useWi12 := decide (aff3EvalQ j12Wi xm ym zm < (c.rho12 * j14Mid + j24Mid / c.rho12) / 2)
  set useWi13 := decide (aff3EvalQ j13Wi xm ym zm < (c.rho13 * j14Mid + j34Mid / c.rho13) / 2)
  set useWi23 := decide (aff3EvalQ j23Wi xm ym zm < (c.rho23 * j24Mid + j34Mid / c.rho23) / 2)
  set j12_0 := if useWi12 then j12Wi else amgmAff c.rho12 j14_0 j24Aff
  set j12_1 := if useWi12 then j12Wi else amgmAff c.rho12 j14_1 j24Aff
  set j13_0 := if useWi13 then j13Wi else amgmAff c.rho13 j14_0 j34Aff
  set j13_1 := if useWi13 then j13Wi else amgmAff c.rho13 j14_1 j34Aff
  set j23Aff := if useWi23 then j23Wi else amgmAff c.rho23 j24Aff j34Aff
  set br0 := branchCoeffsExt c tr0Lo m2Sec j14_0 j24Aff j34Aff j12_0 j13_0 j23Aff
  set br1 := branchCoeffsExt c tr1Lo m15Sec j14_1 j24Aff j34Aff j12_1 j13_1 j23Aff
  set a1 := a1Param F; set a2 := a2Param F; set a3 := a3Param F
  set pMr6 := (c.mr6 : ℚ) / SQ
  set pK3 := ((c.k3P + c.k3M : Int) : ℚ) / SQ
  set pLjP := (c.lj13P : ℚ) / SQ; set pLjM := (c.lj13M : ℚ) / SQ
  have hmr6_nn : (0 : ℝ) ≤ (pMr6 : ℝ) := by
    dsimp only [pMr6, SQ]; push_cast
    exact div_nonneg (by exact_mod_cast hsf.hmr6_nn) hS_pos.le
  have hm6_term : ((c.mr6 : ℝ) / S) * (gaussE d (F ^ 6) - 15) ≤ (pMr6 : ℝ) * (c.m6Ub : ℝ) := by
    have heq : (c.mr6 : ℝ) / S = (pMr6 : ℝ) := by dsimp only [pMr6, SQ, S]; push_cast; rfl
    rw [heq]; exact mul_le_mul_of_nonneg_left hm6_le hmr6_nn
  have hk3_term : (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
      ≤ (pK3 : ℝ) * ((kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2) := by
    have hkP : (0 : ℝ) ≤ (c.k3P : ℝ) := by exact_mod_cast hsf.hk3P_nn
    have hkM : (0 : ℝ) ≤ (c.k3M : ℝ) := by exact_mod_cast hsf.hk3M_nn
    have hpK3_eq : (pK3 : ℝ) = ((c.k3P + c.k3M : Int) : ℝ) / S := by
      dsimp only [pK3, SQ, S]; push_cast; rfl
    have hpK3_nn : (0 : ℝ) ≤ (pK3 : ℝ) := by rw [hpK3_eq]; push_cast; positivity
    have habs1 : (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
        ≤ (pK3 : ℝ) * |gaussE d (F ^ 3)| := by
      rw [hpK3_eq, div_mul_eq_mul_div, div_mul_eq_mul_div]
      have h1 : -|gaussE d (F ^ 3)| ≤ gaussE d (F ^ 3) := neg_abs_le _
      have h2 : gaussE d (F ^ 3) ≤ |gaussE d (F ^ 3)| := le_abs_self _
      have hnum : ((c.k3P - c.k3M : Int) : ℝ) * gaussE d (F ^ 3)
          ≤ ((c.k3P + c.k3M : Int) : ℝ) * |gaussE d (F ^ 3)| := by
        push_cast
        have d1 := mul_nonneg hkP (sub_nonneg.2 h2)
        have d2 := mul_nonneg hkM
          (by linarith only [h1] : 0 ≤ |gaussE d (F ^ 3)| + gaussE d (F ^ 3))
        linarith only [d1, d2]
      exact div_le_div_of_nonneg_right hnum hS_pos.le
    have hqK3R : (0 : ℝ) < (c.qK3 : ℝ) := by exact_mod_cast hw6
    have hk3_sq : (gaussE d (F ^ 3)) ^ 2 ≤ a2 := by
      have h := hF.third_moment_sq_le_a2; rwa [hunit, mul_one] at h
    have htan := abs_le_tangent_of_sq_le hqK3R hk3_sq
    have htan_eq : (c.qK3 : ℝ) / 2 + a2 / (2 * (c.qK3 : ℝ))
        = (kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2 := by
      dsimp only [kap3Tan]; push_cast; ring
    rw [htan_eq] at htan
    exact habs1.trans (mul_le_mul_of_nonneg_left htan hpK3_nn)
  set J1 := J2 (gaussE d) F; set J2p := J4c (gaussE d) F; set J3 := J6 (gaussE d) F
  have hq_nn : ∀ i < 6, (0 : ℝ) ≤ (c.qj4.getD i 0 : ℝ) / S := fun i hi ↦
    div_nonneg (by exact_mod_cast hsf.hqj4_nn i hi) hS_pos.le
  have hrho12 : (0 : ℝ) < (c.rho12 : ℝ) := by exact_mod_cast hw12
  have hrho13 : (0 : ℝ) < (c.rho13 : ℝ) := by exact_mod_cast hw13
  have hrho23 : (0 : ℝ) < (c.rho23 : ℝ) := by exact_mod_cast hw14
  set m : ℝ := a1 / 32
  have hm_nn : 0 ≤ m := div_nonneg (a_polytope_bounds hF hunit).1 (by norm_num)
  set tr : ℝ := trM3Param F
  have htr_lo : m ^ 2 ≤ tr := hF.m_sq_le_trM3Param hunit
  have htr_hi : tr ≤ m * √m := hF.trM3Param_le_m_three_halves
  set θ : ℝ := if m ^ 2 < m * √m then (tr - m ^ 2) / (m * √m - m ^ 2) else 0
  have hθ_bounds : 0 ≤ θ ∧ θ ≤ 1 ∧ (1 - θ) * m ^ 2 + θ * (m * √m) = tr := by
    dsimp only [θ]
    split_ifs with hlt
    · set d_tr : ℝ := m * √m - m ^ 2
      have hpos : 0 < d_tr := sub_pos.2 hlt
      refine ⟨div_nonneg (sub_nonneg.2 htr_lo) hpos.le,
        (div_le_one hpos).2 (by dsimp only [d_tr]; linarith only [htr_hi]), ?_⟩
      field_simp [hpos.ne']; dsimp only [d_tr]; ring
    · have heq : tr = m ^ 2 := le_antisymm (htr_hi.trans (not_lt.1 hlt)) htr_lo
      exact ⟨le_rfl, by norm_num, by rw [heq]; ring⟩
  obtain ⟨hθ0, hθ1, htr_comb⟩ := hθ_bounds
  have h1mθ : 0 ≤ 1 - θ := sub_nonneg.2 hθ1
  have hm2_sec := m_sq_le_secant1D ha1_lo ha1_hi
  have hm15_sec := m_pow15_le_secant1D hx0_nn ha1_lo ha1_hi hw1 hw3 hw2 hw4
  have hm25_sec := m_pow25_le_secant1D hx0_nn ha1_lo ha1_hi hw1 hw3 hw2 hw4
  have hj14_bound : gaussE d (J1 ^ 4)
      ≤ (1 - θ) * aff3Eval j14_0 a1 a2 a3 + θ * aff3Eval j14_1 a1 a2 a3 := by
    have hj14 := hF.J2_pow4_le_trM3
    change gaussE d (J1 ^ 4) ≤ 12 * m ^ 2 + 48 * √m * tr at hj14
    have hcomb : 12 * m ^ 2 + 48 * √m * tr
        = (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m)) + θ * (60 * m ^ 2) := by
      rw [← htr_comb]
      have hmsq : √m * √m = m := Real.mul_self_sqrt hm_nn
      calc 12 * m ^ 2 + 48 * √m * ((1 - θ) * m ^ 2 + θ * (m * √m))
          = (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m))
            + θ * (12 * m ^ 2 + 48 * m * (√m * √m)) := by ring
        _ = (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m)) + θ * (60 * m ^ 2) := by
            rw [hmsq]; ring
    have hb0 : 12 * m ^ 2 + 48 * (m ^ 2 * √m) ≤ aff3Eval j14_0 a1 a2 a3 := by
      have heq0 : aff3Eval j14_0 a1 a2 a3
          = 12 * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
            + 48 * ((m25Sec.1 : ℝ) + (m25Sec.2 : ℝ) * a1) := by
        dsimp only [j14_0, aff3Eval]; push_cast; ring
      rw [heq0]
      dsimp only [m2Sec, m25Sec, mLo, mHi, m, a1] at hm2_sec hm25_sec ⊢
      linarith only [hm2_sec, hm25_sec]
    have hb1 : 60 * m ^ 2 ≤ aff3Eval j14_1 a1 a2 a3 := by
      have heq1 : aff3Eval j14_1 a1 a2 a3 = 60 * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1) := by
        dsimp only [j14_1, aff3Eval]; push_cast; ring
      rw [heq1]
      dsimp only [m2Sec, mLo, mHi, m, a1] at hm2_sec ⊢
      linarith only [hm2_sec]
    calc gaussE d (J1 ^ 4)
        ≤ (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m)) + θ * (60 * m ^ 2) := hj14.trans_eq hcomb
      _ ≤ (1 - θ) * aff3Eval j14_0 a1 a2 a3 + θ * aff3Eval j14_1 a1 a2 a3 :=
          add_le_add (mul_le_mul_of_nonneg_left hb0 h1mθ) (mul_le_mul_of_nonneg_left hb1 hθ0)
  have hj24_le : gaussE d (J2p ^ 4) ≤ aff3Eval j24Aff a1 a2 a3 :=
    j24AffExt_sound hF hunit ha1_lo ha1_hi ha2_lo ha2_hi ha3_lo ha3_hi
  have hj34_le : gaussE d (J3 ^ 4) ≤ aff3Eval j34Aff a1 a2 a3 := by
    have h1 := hF.J6_pow4_le
    have h2 := sq_le_secant1D ha3_lo ha3_hi
    dsimp only [J3, j34Aff, a3SqSec, aff3Eval, a3]; push_cast; linarith only [h1, h2]
  have ha1_lin : a1 = ((1 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    push_cast; ring
  have ha2_lin : a2 = ((0 : ℚ) : ℝ) * a1 + ((1 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    push_cast; ring
  have ha3_lin : a3 = ((0 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((1 : ℚ) : ℝ) * a3 := by
    push_cast; ring
  have hj12_wi_le : gaussE d (J1 ^ 2 * J2p ^ 2) ≤ aff3Eval j12Wi a1 a2 a3 := by
    have h1 := hF.gE_J2_sq_J4c_sq_le
    have h2 := mul_le_mcAffineLin (uLin := (1, 0, 0)) (vLin := (0, 1, 0))
      (x := a1) (y := a2) (z := a3)
      (ha1_lin ▸ ha1_lo) (ha1_lin ▸ ha1_hi) (ha2_lin ▸ ha2_lo) (ha2_lin ▸ ha2_hi)
    dsimp only at h2; rw [← ha1_lin, ← ha2_lin] at h2
    dsimp only [j12Wi, J1, J2p, a1, a2]
    rw [aff3Eval_scale]; push_cast; linarith only [h1, h2]
  have hj13_wi_le : gaussE d (J1 ^ 2 * J3 ^ 2) ≤ aff3Eval j13Wi a1 a2 a3 := by
    have h1 := hF.gE_J2_sq_J6_sq_le
    have h2 := mul_le_mcAffineLin (uLin := (1, 0, 0)) (vLin := (0, 0, 1))
      (x := a1) (y := a2) (z := a3)
      (ha1_lin ▸ ha1_lo) (ha1_lin ▸ ha1_hi) (ha3_lin ▸ ha3_lo) (ha3_lin ▸ ha3_hi)
    dsimp only at h2; rw [← ha1_lin, ← ha3_lin] at h2
    dsimp only [j13Wi, J1, J3, a1, a3]
    rw [aff3Eval_scale]; push_cast; linarith only [h1, h2]
  have hj23_wi_le : gaussE d (J2p ^ 2 * J3 ^ 2) ≤ aff3Eval j23Wi a1 a2 a3 := by
    have h1 := hF.gE_J4c_sq_J6_sq_le
    have h2 := mul_le_mcAffineLin (uLin := (0, 1, 0)) (vLin := (0, 0, 1))
      (x := a1) (y := a2) (z := a3)
      (ha2_lin ▸ ha2_lo) (ha2_lin ▸ ha2_hi) (ha3_lin ▸ ha3_lo) (ha3_lin ▸ ha3_hi)
    dsimp only at h2; rw [← ha2_lin, ← ha3_lin] at h2
    dsimp only [j23Wi, J2p, J3, a2, a3]
    rw [aff3Eval_scale]; push_cast; linarith only [h1, h2]
  have hj12_bound : gaussE d (J1 ^ 2 * J2p ^ 2)
      ≤ (1 - θ) * aff3Eval j12_0 a1 a2 a3 + θ * aff3Eval j12_1 a1 a2 a3 := by
    dsimp only [j12_0, j12_1]
    split_ifs
    · linarith only [hj12_wi_le]
    · have ham := gE_sq_mul_sq_amgm J1 J2p hrho12
      rw [aff3Eval_amgm, aff3Eval_amgm]
      have hcomb := add_le_add (mul_le_mul_of_nonneg_left hj14_bound hrho12.le)
        (mul_le_mul_of_nonneg_left hj24_le (div_nonneg zero_le_one hrho12.le))
      linarith only [ham, hcomb]
  have hj13_bound : gaussE d (J1 ^ 2 * J3 ^ 2)
      ≤ (1 - θ) * aff3Eval j13_0 a1 a2 a3 + θ * aff3Eval j13_1 a1 a2 a3 := by
    dsimp only [j13_0, j13_1]
    split_ifs
    · linarith only [hj13_wi_le]
    · have ham := gE_sq_mul_sq_amgm J1 J3 hrho13
      rw [aff3Eval_amgm, aff3Eval_amgm]
      have hcomb := add_le_add (mul_le_mul_of_nonneg_left hj14_bound hrho13.le)
        (mul_le_mul_of_nonneg_left hj34_le (div_nonneg zero_le_one hrho13.le))
      linarith only [ham, hcomb]
  have hj23_bound : gaussE d (J2p ^ 2 * J3 ^ 2) ≤ aff3Eval j23Aff a1 a2 a3 := by
    dsimp only [j23Aff]
    split_ifs
    · exact hj23_wi_le
    · have ham := gE_sq_mul_sq_amgm J2p J3 hrho23
      rw [aff3Eval_amgm]
      have hcomb := add_le_add (mul_le_mul_of_nonneg_left hj24_le hrho23.le)
        (mul_le_mul_of_nonneg_left hj34_le (div_nonneg zero_le_one hrho23.le))
      linarith only [ham, hcomb]
  have hpLjP_nn : 0 ≤ (pLjP : ℝ) := by
    dsimp only [pLjP, SQ]; push_cast
    exact div_nonneg (by exact_mod_cast hsf.hljP_nn) hS_pos.le
  have hpLjM_nn : 0 ≤ (pLjM : ℝ) := by
    dsimp only [pLjM, SQ]; push_cast
    exact div_nonneg (by exact_mod_cast hsf.hljM_nn) hS_pos.le
  have htr0_tan : (tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1 ≤ m ^ 2 := by
    have heq : (tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1 = 2 * (mMid : ℝ) * m - (mMid : ℝ) ^ 2 := by
      dsimp only [tr0Lo, m]; push_cast; ring
    rw [heq]; exact sq_tangent_ge (mMid : ℝ) m
  have htr1_tan : (tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1 ≤ m * √m := by
    have hqm_nn : (0 : ℝ) ≤ (c.qm : ℝ) := by exact_mod_cast hw5
    have heq : (tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1
        = (3 / 2 : ℝ) * (c.qm : ℝ) * m - (1 / 2 : ℝ) * (c.qm : ℝ) ^ 3 := by
      dsimp only [tr1Lo, m]; push_cast; ring
    rw [heq]; exact pow15_tangent_ge hm_nn hqm_nn
  have hlj_bound : (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * tr)
      ≤ (1 - θ) * (8 * (pLjP : ℝ) * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1))
        + θ * (8 * (pLjP : ℝ) * ((m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1)) := by
    have hrew : (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * tr)
        = (1 - θ) * (8 * (pLjP : ℝ) * m ^ 2 - 8 * (pLjM : ℝ) * m ^ 2)
          + θ * (8 * (pLjP : ℝ) * (m * √m) - 8 * (pLjM : ℝ) * (m * √m)) := by
      rw [← htr_comb]; dsimp only [pLjP, pLjM, SQ, S]; push_cast; ring
    rw [hrew]
    have u0 : 8 * (pLjP : ℝ) * m ^ 2 - 8 * (pLjM : ℝ) * m ^ 2
        ≤ 8 * (pLjP : ℝ) * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1) := by
      have hm2' : m ^ 2 ≤ (m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1 := hm2_sec
      exact sub_le_sub
        (mul_le_mul_of_nonneg_left hm2' (mul_nonneg (by norm_num) hpLjP_nn))
        (mul_le_mul_of_nonneg_left htr0_tan (mul_nonneg (by norm_num) hpLjM_nn))
    have u1 : 8 * (pLjP : ℝ) * (m * √m) - 8 * (pLjM : ℝ) * (m * √m)
        ≤ 8 * (pLjP : ℝ) * ((m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1) := by
      have hm15' : m * √m ≤ (m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1 := hm15_sec
      exact sub_le_sub
        (mul_le_mul_of_nonneg_left hm15' (mul_nonneg (by norm_num) hpLjP_nn))
        (mul_le_mul_of_nonneg_left htr1_tan (mul_nonneg (by norm_num) hpLjM_nn))
    exact add_le_add (mul_le_mul_of_nonneg_left u0 h1mθ) (mul_le_mul_of_nonneg_left u1 hθ0)
  have htot_le : gaussE d (sharpBasePoly c F)
      ≤ (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3 := by
    have hbase := gaussE_sharpBasePoly_eq c hF hunit
    dsimp only at hbase
    rw [hbase, sParam_eq hF hunit]
    have hq0 := mul_le_mul_of_nonneg_left hj14_bound (hq_nn 0 (by decide))
    have hq1 := mul_le_mul_of_nonneg_left hj24_le (hq_nn 1 (by decide))
    have hq2 := mul_le_mul_of_nonneg_left hj34_le (hq_nn 2 (by decide))
    have hq3 := mul_le_mul_of_nonneg_left hj12_bound (hq_nn 3 (by decide))
    have hq4 := mul_le_mul_of_nonneg_left hj13_bound (hq_nn 4 (by decide))
    have hq5 := mul_le_mul_of_nonneg_left hj23_bound (hq_nn 5 (by decide))
    have hlin_eq :
        ((c.c0 : ℝ) / S)
          + (pK3 : ℝ) * ((kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2)
          - ((c.c4 : ℝ) / S) * ((9 / 4 : ℝ) * a1 + (3 / 2 : ℝ) * a2 + (3 / 4 : ℝ) * a3)
          + (pMr6 : ℝ) * (c.m6Ub : ℝ)
          + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1 + (1 / 6 : ℝ) * a2)
          + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1)
          + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1)
          + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2)
          + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3)
          + ((c.qj4.getD 0 0 : ℝ) / S)
              * ((1 - θ) * aff3Eval j14_0 a1 a2 a3 + θ * aff3Eval j14_1 a1 a2 a3)
          + ((c.qj4.getD 1 0 : ℝ) / S) * aff3Eval j24Aff a1 a2 a3
          + ((c.qj4.getD 2 0 : ℝ) / S) * aff3Eval j34Aff a1 a2 a3
          + ((c.qj4.getD 3 0 : ℝ) / S)
              * ((1 - θ) * aff3Eval j12_0 a1 a2 a3 + θ * aff3Eval j12_1 a1 a2 a3)
          + ((c.qj4.getD 4 0 : ℝ) / S)
              * ((1 - θ) * aff3Eval j13_0 a1 a2 a3 + θ * aff3Eval j13_1 a1 a2 a3)
          + ((c.qj4.getD 5 0 : ℝ) / S) * aff3Eval j23Aff a1 a2 a3
          + ((1 - θ) * (8 * (pLjP : ℝ) * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
                - 8 * (pLjM : ℝ) * ((tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1))
              + θ * (8 * (pLjP : ℝ) * ((m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1)
                - 8 * (pLjM : ℝ) * ((tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1)))
          + ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1)
          + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2)
          + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3)
        = (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3 := by
      dsimp only [br0, br1, branchCoeffsExt, aff3Eval, aff3Add, aff3Scale,
        pMr6, pK3, pLjP, pLjM, kap3Tan, SQ, S]
      push_cast
      ring
    linarith only [hk3_term, hm6_term, hq0, hq1, hq2, hq3, hq4, hq5, hlj_bound, hlin_eq]
  have hcvx_lt : (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3
      < (sharpBoundRat : ℝ) := by
    by_cases h0 : θ = 0
    · rw [h0]; linarith only [hB0_lt]
    · have hpos : 0 < θ := lt_of_le_of_ne hθ0 (Ne.symm h0)
      have h1 : (1 - θ) * aff3Eval br0 a1 a2 a3 ≤ (1 - θ) * (sharpBoundRat : ℝ) :=
        mul_le_mul_of_nonneg_left hB0_lt.le h1mθ
      have h2 : θ * aff3Eval br1 a1 a2 a3 < θ * (sharpBoundRat : ℝ) :=
        mul_lt_mul_of_pos_left hB1_lt hpos
      linarith only [h1, h2]
  exact htot_le.trans_lt hcvx_lt

/-- **Master analytic soundness theorem for a `SharpSOSCellExt2` certificate (`SharpSOSExt2`)**. -/
theorem sharpSOSCellExt2_sound {cExt : SharpSOSCellExt2}
    (hc : checkSharpSOSCellExt2 cExt = true) :
    SharpBoxCertified (sharpCellBox cExt.base) := by
  let c := cExt.base
  intro d F hF hunit hsLo hsHi ha1Lo ha1Hi ha2Lo ha2Hi ha3Lo ha3Hi
  have hb : InSharpBox (sharpCellBox c) F :=
    ⟨hsLo, hsHi, ha1Lo, ha1Hi, ha2Lo, ha2Hi, ha3Lo, ha3Hi⟩
  dsimp only [checkSharpSOSCellExt2] at hc
  simp only [Bool.and_eq_true, and_assoc] at hc
  rcases hc with ⟨hshape, hsegs, htailL, htailR, hfarkas⟩
  have hsf := extract_shape_facts c hshape
  have hf_parts := hfarkas
  dsimp only [checkCellFarkasExtOK] at hf_parts
  simp only [Bool.and_eq_true] at hf_parts
  obtain ⟨⟨⟨hokBox, hokWits⟩, _⟩, _⟩ := hf_parts
  obtain ⟨_, _, _, ⟨hom_nn, hom_sq⟩, _⟩ := extract_tightened_box_and_m6 hF hunit hb hokBox hokWits
  have hpt : ∀ ω : Fin d → ℝ,
      |eval ω F| ≤ eval ω (sharpBasePoly c F) + sharpTotalBrackets c F ω :=
    pointwise_majorant_le_ext2 hsf hF hunit hom_nn hom_sq hsegs htailL htailR
  obtain ⟨hi_br, hz_br⟩ := sharpBrackets_int_zero hsf hF
  have hint_abs : Integrable (fun ω ↦ |eval ω F|) (stdGaussian d) := (integrable_eval F).norm
  have hint_base : Integrable (fun ω ↦ eval ω (sharpBasePoly c F)) (stdGaussian d) :=
    integrable_eval (sharpBasePoly c F)
  have hint_le : ∫ ω, |eval ω F| ∂(stdGaussian d) ≤ gaussE d (sharpBasePoly c F) := by
    have hm := integral_mono hint_abs (hint_base.add hi_br) hpt
    dsimp only [Pi.add_apply] at hm
    rw [integral_add hint_base hi_br, hz_br, add_zero, ← gaussE_apply] at hm
    exact hm
  have hbase_lt := gaussE_sharpBasePoly_lt_ext hsf hF hunit hb hfarkas
  have hbound_eq : (sharpBoundRat : ℝ) = (sharpBoundQ : ℝ) := rfl
  rw [hbound_eq] at hbase_lt
  exact (hint_le.trans_lt hbase_lt).trans sharpBound_lt_sqrt_two_div_pi

end

end Grothe.Chaos.Fourth
