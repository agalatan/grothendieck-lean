import Grothe.Upper.Weighted.QuarticChannel
import Grothe.Upper.Weighted.ReflChannel

set_option warningAsError true

/-!
# Uniform `Bool` shard checks of the weighted upper-bound certificate

Each generated certificate shard (`Grothe.Upper.Weighted.Cert.*`) states one of the checks below
`= true` by `native_decide`, with the recorded output literal as an argument.  The `_spec`
lemmas unpack such a check into the `(true, _)` equations consumed by the channel theorems of
`ReflChannel` and `QuarticChannel`.

Agent-ID: gemini-753f
-/

namespace Grothe.Upper.Weighted

open Finset
open Grothe.Upper Grothe.Upper.Data Grothe.Upper.Kernel Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Kernel.CayleyCell
open Grothe.Upper.Weighted.LaguerreKernel Grothe.Upper.Weighted.FastTransformKernel

/-- Lag rows of angular order `a` inside the output of `normLagMulti58` on `keys`. -/
def lagMapOf (keys : List ℕ) (rows : Array (Array (Array Int))) (a : ℕ) : Array (Array Int) :=
  rows.getD (keys.idxOf a) #[]

/-- Reflected head shard: lag rows for the orders `aOrds`/`bOrds` and the fast same-parity
kernel at cutoff `4500` (fast rate `19995 / 20000`, slow rates `18582, 18583 / 20000`). -/
def reflHeadShardOK (cParams : Array Int) (isOdd : Bool) (aOrds bOrds mIdxs : List ℕ)
    (out0 out1 : Array Int) : Bool :=
  let r1 := normLagMulti58 8960 1 1 wideTigU1 (aOrds.map fun a ↦ (a, 4500))
  let r2 := normLagMulti58 8960 1 1 wideTigU2 (bOrds.map fun b ↦ (b, 4500))
  r1.1 && r2.1 &&
    fastReflSameParityHorner 11 4500 20000 19995 18582 18583 isOdd mIdxs (lagMapOf aOrds r1.2)
      (lagMapOf bOrds r2.2) (reflModeColsOf cParams) == (true, out0, out1)

/-- Reflected cells check (shared by all reflected shards). -/
def reflCellsOK (cParams : Array Int) : Bool :=
  (buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr).1

/-- Reflected tail shard: projected original energies of the modes `mList`
(projection degree `8800`). -/
def reflTailShardOK (cParams : Array Int) (mList : List ℕ) (proj : Array Int) : Bool :=
  let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
  let rl := normLagMulti58 9216 99 100 wideTigU1 (mList.map fun m ↦ (m, (8800 - m) / 2 + 1))
  rl.1 && (reflTailOrigProjShard mList rl.2 rc.2.1 rc.2.2).2 == proj

/-- Weight rows `xw`, `yw` of the reflected tail. -/
def reflTailXW : Array Int := (normLagOrder58 9216 99 100 wideTigU1 0 1).2.getD 0 #[]
/-- Weight row `yw` of the reflected tail. -/
def reflTailYW : Array Int := (normLagOrder58 9216 1 2 wideTigU2 0 1).2.getD 0 #[]

/-- Reflected tail weighted original energy (upper rounding). -/
def reflTailOrigOK (cParams : Array Int) (origHi : Int) : Bool :=
  let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
  (normLagOrder58 9216 99 100 wideTigU1 0 1).1 && (normLagOrder58 9216 1 2 wideTigU2 0 1).1 &&
    reflWeightedOrigHi reflTailXW reflTailYW (reflOrigFull rc.2.1 rc.2.2) == origHi

/-- Quartic head shard of grades `[kLo, kHi)` with numerators floor-divided to scale `2 ^ 90`. -/
def quarticHeadShardOK (sines pInts qInts : Array Int) (cNum sNum hDen : ℕ)
    (cInt sInt nuInt : ℤ) (kLo kHi : ℕ) (nums90 : Array Int) : Bool :=
  let rc := buildQuarticCre33 25600 sines
  let rl := normLagMulti58 3584 1 1 cayleyTCellU ((List.range 18).map fun a ↦ (a, 1920))
  let re := fastQuarticEnergyShard 1920 60 kLo kHi cNum sNum hDen cInt sInt nuInt
    (buildQuarticBand33 8 1920 rl.2 rc.2)
  rc.1 && rl.1 && re.1 &&
    (quarticHeadShardNumerators 1920 kLo kHi pInts qInts re.2).map
      (fun z ↦ z / ((2 : ℤ) ^ 26 * (10 : ℤ) ^ 195)) == nums90

/-- Quartic tail: three contour blocks, cells, lag rows, phase correlation and tail credit. -/
def quarticTailOK (ctQ stQ seQ : ℚ) (pl ql : List ℚ) (sines : Array Int) (k : ℕ)
    (steps1 steps2 steps3 : List ℕ) (corrLo credit : Int) : Bool :=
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

/-! ### Unpacking -/

lemma pair_eq_of_fst {α β : Type} {p : α × β} {a : α} (h : p.1 = a) : p = (a, p.2) := by
  cases p; cases h; rfl

lemma triple_eq_of_fst {α β γ : Type} {p : α × β × γ} {a : α} (h : p.1 = a) :
    p = (a, p.2.1, p.2.2) := by
  obtain ⟨x, y, z⟩ := p; cases h; rfl

lemma reflHeadShardOK_spec {cParams : Array Int} {isOdd : Bool} {aOrds bOrds mIdxs : List ℕ}
    {out0 out1 : Array Int} (h : reflHeadShardOK cParams isOdd aOrds bOrds mIdxs out0 out1) :
    let r1 := normLagMulti58 8960 1 1 wideTigU1 (aOrds.map fun a ↦ (a, 4500))
    let r2 := normLagMulti58 8960 1 1 wideTigU2 (bOrds.map fun b ↦ (b, 4500))
    r1 = (true, r1.2) ∧ r2 = (true, r2.2) ∧
      fastReflSameParityHorner 11 4500 20000 19995 18582 18583 isOdd mIdxs (lagMapOf aOrds r1.2)
        (lagMapOf bOrds r2.2) (reflModeColsOf cParams) = (true, out0, out1) := by
  unfold reflHeadShardOK at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  exact ⟨pair_eq_of_fst h1, pair_eq_of_fst h2, h3⟩

lemma reflCellsOK_spec {cParams : Array Int} (h : reflCellsOK cParams = true) :
    let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
    rc = (true, rc.2.1, rc.2.2) :=
  triple_eq_of_fst h

lemma reflTailShardOK_spec {cParams : Array Int} {mList : List ℕ} {proj : Array Int}
    (h : reflTailShardOK cParams mList proj = true) :
    let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
    let rl := normLagMulti58 9216 99 100 wideTigU1 (mList.map fun m ↦ (m, (8800 - m) / 2 + 1))
    rl = (true, rl.2) ∧ (reflTailOrigProjShard mList rl.2 rc.2.1 rc.2.2).2 = proj := by
  unfold reflTailShardOK at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨pair_eq_of_fst h.1, h.2⟩

lemma reflTailOrigOK_spec {cParams : Array Int} {origHi : Int}
    (h : reflTailOrigOK cParams origHi = true) :
    let rc := buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr
    normLagOrder58 9216 99 100 wideTigU1 0 1 =
        (true, (normLagOrder58 9216 99 100 wideTigU1 0 1).2) ∧
      normLagOrder58 9216 1 2 wideTigU2 0 1 = (true, (normLagOrder58 9216 1 2 wideTigU2 0 1).2) ∧
      reflWeightedOrigHi reflTailXW reflTailYW (reflOrigFull rc.2.1 rc.2.2) = origHi := by
  unfold reflTailOrigOK at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  exact ⟨pair_eq_of_fst h1, pair_eq_of_fst h2, h3⟩

lemma quarticHeadShardOK_spec {sines pInts qInts : Array Int} {cNum sNum hDen : ℕ}
    {cInt sInt nuInt : ℤ} {kLo kHi : ℕ} {nums90 : Array Int}
    (h : quarticHeadShardOK sines pInts qInts cNum sNum hDen cInt sInt nuInt kLo kHi nums90) :
    let rc := buildQuarticCre33 25600 sines
    let rl := normLagMulti58 3584 1 1 cayleyTCellU ((List.range 18).map fun a ↦ (a, 1920))
    let re := fastQuarticEnergyShard 1920 60 kLo kHi cNum sNum hDen cInt sInt nuInt
      (buildQuarticBand33 8 1920 rl.2 rc.2)
    rc = (true, rc.2) ∧ rl = (true, rl.2) ∧ re = (true, re.2) ∧
      ∀ n, nums90.getD n 0 =
        (quarticHeadShardNumerators 1920 kLo kHi pInts qInts re.2).getD n 0 /
          ((2 : ℤ) ^ 26 * (10 : ℤ) ^ 195) := by
  unfold quarticHeadShardOK at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  refine ⟨pair_eq_of_fst h1, pair_eq_of_fst h2, pair_eq_of_fst h3, fun n ↦ ?_⟩
  rw [← h4]
  simp only [Array.getD_eq_getD_getElem?, Array.getElem?_map]
  cases (quarticHeadShardNumerators 1920 kLo kHi pInts qInts _)[n]? <;> simp

lemma quarticTailOK_spec {ctQ stQ seQ : ℚ} {pl ql : List ℚ} {sines : Array Int} {k : ℕ}
    {steps1 steps2 steps3 : List ℕ} {corrLo credit : Int}
    (h : quarticTailOK ctQ stQ seQ pl ql sines k steps1 steps2 steps3 corrLo credit = true) :
    let rc := buildQuarticCre33 25600 sines
    let rl := normLagMulti58 2048 21 25 cayleyTCellU ((List.range 7).map fun a ↦ (a, 376))
    ContourKernel.weightedQ1Block1OK ctQ stQ seQ pl ql (101500 / 100000) (42 / 100) (165 / 100)
        k steps1 = true ∧
      ContourKernel.weightedQ1Block2OK ctQ stQ seQ pl ql (100496 / 100000) (42 / 100)
        (220 / 100) k steps2 = true ∧
      ContourKernel.weightedQ1Block3OK ctQ stQ seQ pl ql (100338 / 100000) (42 / 100)
        (225 / 100) k steps3 = true ∧
      rc = (true, rc.2) ∧ rl = (true, rl.2) ∧ quarticPhaseCorrLo rl.2 rc.2 = corrLo ∧
      quarticTailCredit rl.2 rc.2 = credit := by
  unfold quarticTailOK at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩ := h
  exact ⟨h1, h2, h3, pair_eq_of_fst h4, pair_eq_of_fst h5, h6, h7⟩

/-! ### Lag-row lookup -/

lemma lagMapOf_sound {shLag p q : ℕ} {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {keys : List ℕ} {count : ℕ} {rows : Array (Array (Array Int))}
    (hok : normLagMulti58 shLag p q uArr (keys.map fun a ↦ (a, count)) = (true, rows)) :
    (∀ a n b, |((lagMapOf keys rows a).getD n #[]).getD b 0| ≤ (2 ^ 58 : ℤ)) ∧
    ∀ a ∈ keys, ∀ n < count, ∀ b < 160,
      |((((lagMapOf keys rows a).getD n #[]).getD b 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin ((p : ℝ) / (q : ℝ)) uArr a n b| ≤ 1 / ((2 : ℝ) ^ 58) := by
  obtain ⟨hsz, hall⟩ := normLagMulti58_sound hu hok
  have hkey : ∀ a ∈ keys, ∃ hi : keys.idxOf a < keys.length,
      (keys.map fun a ↦ (a, count)).getD (keys.idxOf a) (0, 0) = (a, count) := by
    intro a ha
    have hi : keys.idxOf a < keys.length := List.idxOf_lt_length_of_mem ha
    refine ⟨hi, ?_⟩
    simp [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_eq_getElem hi,
      List.getElem_idxOf]
  refine ⟨fun a n b ↦ ?_, fun a ha n hn b hb ↦ ?_⟩
  · unfold lagMapOf
    by_cases hi : keys.idxOf a < keys.length
    · have h := hall (keys.idxOf a) (by simpa using hi)
      obtain ⟨_, _, _, hrs, hrow⟩ := h
      by_cases hn : n < ((keys.map fun a ↦ (a, count)).getD (keys.idxOf a) (0, 0)).2
      · obtain ⟨hlen, hb⟩ := hrow n hn
        by_cases hbb : b < 160
        · exact (hb b hbb).1
        · rw [Array.getD_eq_getD_getElem?, Array.getElem?_eq_none (by omega)]
          simp
      · rw [Array.getD_eq_getD_getElem? (xs := rows.getD _ _) (i := n),
          Array.getElem?_eq_none (by omega)]
        simp
    · rw [Array.getD_eq_getD_getElem? (xs := rows), Array.getElem?_eq_none (by simp at hsz; omega)]
      simp
  · obtain ⟨hi, hget⟩ := hkey a ha
    have h := hall (keys.idxOf a) (by simpa using hi)
    rw [hget] at h
    obtain ⟨_, _, _, _, hrow⟩ := h
    exact ((hrow n hn).2 b hb).2

end Grothe.Upper.Weighted
