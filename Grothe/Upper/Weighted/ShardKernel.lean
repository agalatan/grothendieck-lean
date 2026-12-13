/-
Copyright (c) 2026 Grothendieck Formalization Project. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Grothe.Upper.Rounding.Data.CayleyTCellData
import Grothe.Upper.Rounding.Data.WideTigerData
import Grothe.Upper.Weighted.ContourKernel
import Grothe.Upper.Weighted.FastTransformKernel

set_option warningAsError true

/-!
# Mathlib-Free `Bool` Shard Predicates of the Weighted Upper-Bound Certificate

Imports only the Mathlib-free fixed-point and Taylor-model kernels, keeping memory usage of the
34 `Grothe.Upper.Weighted.Cert.*` shard builds and `Plan.lean` minimal (~36 modules total).
Soundness unpacking lemmas live in `Grothe/Upper/Weighted/ShardChecks.lean`.

Agent-ID: gemini-753f
-/

namespace Grothe.Upper.Weighted

open Grothe.Upper.Data Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Weighted.LaguerreKernel Grothe.Upper.Weighted.FastTransformKernel

/-- Lag rows of angular order `a` inside the output of `normLagMulti58` on `keys`. -/
def lagMapOf (keys : List Nat) (rows : Array (Array (Array Int))) (a : Nat) : Array (Array Int) :=
  rows.getD (keys.idxOf a) #[]

/-- Reflected head shard: lag rows for the orders `aOrds`/`bOrds` and the fast same-parity
kernel at cutoff `4500` (fast rate `19995 / 20000`, slow rates `18582, 18583 / 20000`). -/
@[irreducible] def reflHeadShardOK (cParams : Array Int) (isOdd : Bool)
    (aOrds bOrds mIdxs : List Nat) (out0 out1 : Array Int) : Bool :=
  let r1 := normLagMulti58 8960 1 1 wideTigU1 (aOrds.map fun a ↦ (a, 4500))
  let r2 := normLagMulti58 8960 1 1 wideTigU2 (bOrds.map fun b ↦ (b, 4500))
  r1.1 && r2.1 &&
    fastReflSameParityHorner 11 4500 20000 19995 18582 18583 isOdd mIdxs (lagMapOf aOrds r1.2)
      (lagMapOf bOrds r2.2)
      (buildReflModeCols82 20 112 144 cParams wideTigCreArr wideTigCimArr) == (true, out0, out1)

/-- Reflected cells check (shared by all reflected shards). -/
def reflCellsOK (cParams : Array Int) : Bool :=
  (buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr).1

/-- Reflected tail shard: projected original energies of the modes `mList`
(projection degree `8800`). -/
@[irreducible] def reflTailShardOK (cParams : Array Int) (mList : List Nat)
    (proj : Array Int) : Bool :=
  let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
  let rl := normLagMulti58 9216 99 100 wideTigU1 (mList.map fun m ↦ (m, (8800 - m) / 2 + 1))
  rl.1 && (reflTailOrigProjShard mList rl.2 rc.2.1 rc.2.2).2 == proj

/-- Weight row `xw` of the reflected tail. -/
def reflTailXW : Array Int := (normLagOrder58 9216 99 100 wideTigU1 0 1).2.getD 0 #[]
/-- Weight row `yw` of the reflected tail. -/
def reflTailYW : Array Int := (normLagOrder58 9216 1 2 wideTigU2 0 1).2.getD 0 #[]

/-- Reflected tail weighted original energy (upper rounding). -/
def reflTailOrigOK (cParams : Array Int) (origHi : Int) : Bool :=
  let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
  let origFull : Array Int :=
    Array.ofFn fun (c : Fin 16128) ↦
      ((List.range 82).map fun k ↦
        getWideCoeff 16128 rc.2.1 k c ^ 2 + getWideCoeff 16128 rc.2.2 k c ^ 2).sum
  (normLagOrder58 9216 99 100 wideTigU1 0 1).1 && (normLagOrder58 9216 1 2 wideTigU2 0 1).1 &&
    reflWeightedOrigHi reflTailXW reflTailYW origFull == origHi

/-- Quartic head shard of grades `[kLo, kHi)` with numerators floor-divided to scale `2 ^ 90`. -/
@[irreducible] def quarticHeadShardOK (sines pInts qInts : Array Int) (cNum sNum hDen : Nat)
    (cInt sInt nuInt : Int) (kLo kHi : Nat) (nums90 : Array Int) : Bool :=
  let rc := buildQuarticCre33 25600 sines
  let rl := normLagMulti58 3584 1 1 cayleyTCellU ((List.range 18).map fun a ↦ (a, 1920))
  let re := fastQuarticEnergyShard 1920 60 kLo kHi cNum sNum hDen cInt sInt nuInt
    (buildQuarticBand33 8 1920 rl.2 rc.2)
  rc.1 && rl.1 && re.1 &&
    (quarticHeadShardNumerators 1920 kLo kHi pInts qInts re.2).map
      (fun z ↦ z / ((2 : Int) ^ 26 * (10 : Int) ^ 195)) == nums90

/-- Quartic tail: three contour blocks, cells, lag rows, phase correlation and tail credit. -/
def quarticTailOK (ctQ stQ seQ : Rat) (pl ql : List Rat) (sines : Array Int) (k : Nat)
    (steps1 steps2 steps3 : List Nat) (corrLo credit : Int) : Bool :=
  let rc := buildQuarticCre33 25600 sines
  let rl := normLagMulti58 2048 21 25 cayleyTCellU ((List.range 7).map fun a ↦ (a, 376))
  ContourKernel.weightedQ1Block1OK ctQ stQ seQ pl ql (101500 / 100000) (42 / 100) (165 / 100)
      k steps1 &&
    ContourKernel.weightedQ1Block2OK ctQ stQ seQ pl ql (100496 / 100000) (42 / 100) (220 / 100)
      k steps2 &&
    ContourKernel.weightedQ1Block3OK ctQ stQ seQ pl ql (100338 / 100000) (42 / 100) (225 / 100)
      k steps3 &&
    rc.1 && rl.1 && quarticPhaseCorrLo rl.2 rc.2 == corrLo &&
      quarticTailCredit rl.2 rc.2 == credit

end Grothe.Upper.Weighted
