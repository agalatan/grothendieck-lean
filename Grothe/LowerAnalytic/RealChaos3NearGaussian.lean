import Grothe.LowerAnalytic.RealChaos3Kernel
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Certified Near-Gaussian Closure (`0 < s ≤ 1/2000`) for Real Third Wiener Chaos

Closes the near-Gaussian collar `0 < rcS (gaussE d) F ≤ 1 / 2000` on unit-variance `Chaos3 F`
(`gaussE d (F * F) = 1`) by combining:

1. **Master two-step Ornstein–Uhlenbeck scale-mixture expansion
   (`Chaos3.abs_first_moment_two_step_eq`):**
   `∫ |F| dγ = rcC (1 - s/24 + κ₆/240) - (1/27) ∑ E[g̃_{k,l}(F) U W_{k,l}]`.
2. **Universal sixth-cumulant bound (`Chaos3.real_wick6_le_67`):** `κ₆ ≤ 67 s √s`.
3. **Pure-`Int` kernel-checked (`decide +kernel`) dyadic mesh envelopes (`N = 256`, `cut = 152`):**
   for each of the 9 active `(k, l)` channels (`rcWkl _ _ 2 8 = 0`), bounds `rcGklTilde k l y`
   around a constant center within `A + B |y|`, exploiting Wiener-chaos orthogonality
   (`IsChaosOf.orth`) for `l ∈ {0, 6, 8}` so constant shifts drop out identically.
4. **Pure-`Int` 4-slab rational closure over `q = 54 rcU(F) / s ∈ [0, 3/5]`:**
   factors out `s > 0` and verifies `err_coeff(q) * √s < rcC / 24` across all 4 slabs (`≤ 0.9709`),
   yielding strict inequality `∫ |F| dγ < √(2 / π)` down to arbitrarily small `s > 0`.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open Filter MeasureTheory MvPolynomial Real Set
open scoped Topology

namespace Grothe.LowerAnalytic

/-! ### Part 1: Pure-`Int` Mesh Data and `decide +kernel` Certificates -/

private def iabs (x : Int) : Int := if 0 ≤ x then x else -x

private def imax0 (x : Int) : Int := if 0 ≤ x then x else 0

private def divCeilInt (a b : Int) : Int := (a + b - 1) / b

private lemma divCeilInt_spec {a b : Int} (hb : 0 < b) : a ≤ divCeilInt a b * b := by
  unfold divCeilInt
  rw [Int.mul_comm]
  have hdiv := Int.mul_ediv_add_emod (a + b - 1) b
  have hlt := Int.emod_lt_of_pos (a + b - 1) hb
  omega

private def intSum (a : ℕ) : ℕ → (ℕ → Int) → Int
  | 0, _ => 0
  | n + 1, g => intSum a n g + g (a + n)

private def checkAllRange : ℕ → (ℕ → Bool) → Bool
  | 0, _ => true
  | n + 1, p => checkAllRange n p && p n

private lemma checkAllRange_sound {n : ℕ} {p : ℕ → Bool}
    (h : checkAllRange n p = true) {i : ℕ} (hi : i < n) : p i = true := by
  induction n with
  | zero => omega
  | succ n ih =>
    simp only [checkAllRange, Bool.and_eq_true] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hi with hlt | rfl
    · exact ih h.1 hlt
    · exact h.2

private def ngWHiArr : Array Int := #[
  10000, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001,
  10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001,
  10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001,
  10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001,
  10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10001, 10002, 10002,
  10002, 10002, 10002, 10002, 10002, 10003, 10003, 10003, 10003, 10003, 10004, 10004, 10004,
  10004, 10005, 10005, 10005, 10006, 10006, 10007, 10007, 10008, 10008, 10009, 10009, 10010,
  10010, 10011, 10012, 10012, 10013, 10014, 10015, 10016, 10017, 10018, 10019, 10020, 10021,
  10023, 10024, 10025, 10027, 10028, 10030, 10031, 10033, 10035, 10037, 10039, 10041, 10043,
  10045, 10048, 10050, 10053, 10055, 10058, 10061, 10064, 10067, 10071, 10074, 10078, 10081,
  10085, 10089, 10094, 10098, 10102, 10107, 10112, 10117, 10123, 10128, 10134, 10140, 10146,
  10152, 10159, 10166, 10173, 10180, 10188, 10196, 10204, 10213, 10222, 10231, 10240, 10250,
  10260, 10271, 10282, 10293, 10305, 10317, 10330, 10343, 10356, 10370, 10385, 10400, 10415,
  10431, 10448, 10465, 10483, 10501, 10520, 10540, 10560, 10581, 10603, 10625, 10649, 10673,
  10698, 10724, 10751, 10778, 10807, 10837, 10868, 10900, 10933, 10967, 11002, 11039, 11077,
  11117, 11158, 11201, 11245, 11291, 11339, 11388, 11439, 11493, 11548, 11606, 11666, 11729,
  11794, 11862, 11933, 12006, 12083, 12164, 12248, 12335, 12427, 12523, 12624, 12730, 12841,
  12957, 13080, 13208, 13344, 13488, 13639, 13799, 13969, 14149, 14341, 14545, 14763, 14996,
  15245, 15514, 15803, 16116, 16456, 16826, 17231, 17676, 18168, 18716, 19329, 20021, 20810,
  21721, 22785, 24050, 25585, 27500, 29978, 33351, 38317, 46686, 65640]

private def ngWLoArr : Array Int := #[
  10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000,
  10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000,
  10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000,
  10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000,
  10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10000, 10001, 10001,
  10001, 10001, 10001, 10001, 10001, 10002, 10002, 10002, 10002, 10002, 10003, 10003, 10003,
  10003, 10004, 10004, 10004, 10005, 10005, 10006, 10006, 10007, 10007, 10008, 10008, 10009,
  10009, 10010, 10011, 10011, 10012, 10013, 10014, 10015, 10016, 10017, 10018, 10019, 10020,
  10022, 10023, 10024, 10026, 10027, 10029, 10030, 10032, 10034, 10036, 10038, 10040, 10042,
  10044, 10047, 10049, 10052, 10054, 10057, 10060, 10063, 10066, 10070, 10073, 10077, 10080,
  10084, 10088, 10093, 10097, 10101, 10106, 10111, 10116, 10122, 10127, 10133, 10139, 10145,
  10151, 10158, 10165, 10172, 10179, 10187, 10195, 10203, 10212, 10221, 10230, 10239, 10249,
  10259, 10270, 10281, 10292, 10304, 10316, 10329, 10342, 10355, 10369, 10384, 10399, 10414,
  10430, 10447, 10464, 10482, 10500, 10519, 10539, 10559, 10580, 10602, 10624, 10648, 10672,
  10697, 10723, 10750, 10777, 10806, 10836, 10867, 10899, 10932, 10966, 11001, 11038, 11076,
  11116, 11157, 11200, 11244, 11290, 11338, 11387, 11438, 11492, 11547, 11605, 11665, 11728,
  11793, 11861, 11932, 12005, 12082, 12163, 12247, 12334, 12426, 12522, 12623, 12729, 12840,
  12956, 13079, 13207, 13343, 13487, 13638, 13798, 13968, 14148, 14340, 14544, 14762, 14995,
  15244, 15513, 15802, 16115, 16455, 16825, 17230, 17675, 18167, 18715, 19328, 20020, 20809,
  21720, 22784, 24049, 25584, 27499, 29977, 33350, 38316, 46685, 65639]

private def ngDen : Int := 65536

private def ngWHi (i : ℕ) : Int := ngWHiArr[i]?.getD 0

private def ngWLo (i : ℕ) : Int := ngWLoArr[i]?.getD 0

private def checkNgWAt (i : ℕ) : Bool :=
  let wh := ngWHi i
  let wl := ngWLo i
  let zi : Int := 255 * (i : Int)
  decide (0 ≤ wl) && decide (0 ≤ wh)
    && decide (wl * wl * (ngDen ^ 6 - zi ^ 6) ≤ 100000000 * ngDen ^ 6)
    && decide (100000000 * ngDen ^ 6 ≤ wh * wh * (ngDen ^ 6 - zi ^ 6))

private lemma ngW_ok : checkAllRange 257 checkNgWAt = true := by
  decide +kernel

private def ngCoeffs : ℕ → ℕ → Int × Int × Int
  | 2, 0 => (-2520, -2940, 18900)
  | 2, 2 => (-800, -1960, 16200)
  | 2, 4 => (735, -1470, 14175)
  | 2, 6 => (2016, -1176, 12600)
  | 4, 0 => (-5040, 3360, 15120)
  | 4, 2 => (-1200, 1680, 12960)
  | 4, 4 => (980, 1120, 11340)
  | 4, 6 => (2520, 840, 10080)
  | 4, 8 => (3696, 672, 9072)
  | _, _ => (0, 0, 0)

private def ngZ3CellNum (k l i : ℕ) : Int :=
  let c := ngCoeffs k l
  let ib : Int := 255 * ((i : Int) + 1)
  iabs c.1 * ib ^ (8 - l) * ngDen ^ (12 + l)
    + iabs c.2.1 * ib ^ (14 - k) * ngDen ^ (6 + k)
    + c.2.2 * ib ^ 20

private def ngPolyLoNum (k l i : ℕ) : Int :=
  let c := ngCoeffs k l
  let ia : Int := 255 * (i : Int)
  let ib : Int := 255 * ((i : Int) + 1)
  let tbe := (if 0 ≤ c.1 then c.1 * ia ^ (5 - l) else c.1 * ib ^ (5 - l)) * ngDen ^ (12 + l)
  let tal := (if 0 ≤ c.2.1 then c.2.1 * ia ^ (11 - k) else c.2.1 * ib ^ (11 - k)) * ngDen ^ (6 + k)
  tbe + tal + c.2.2 * ia ^ 17

private def ngPolyHiNum (k l i : ℕ) : Int :=
  let c := ngCoeffs k l
  let ia : Int := 255 * (i : Int)
  let ib : Int := 255 * ((i : Int) + 1)
  let tbe := (if 0 ≤ c.1 then c.1 * ib ^ (5 - l) else c.1 * ia ^ (5 - l)) * ngDen ^ (12 + l)
  let tal := (if 0 ≤ c.2.1 then c.2.1 * ib ^ (11 - k) else c.2.1 * ia ^ (11 - k)) * ngDen ^ (6 + k)
  tbe + tal + c.2.2 * ib ^ 17

private def ngHighHiNum (k l i : ℕ) : Int :=
  let c := ngCoeffs k l
  let ia : Int := 255 * (i : Int)
  let ib : Int := 255 * ((i : Int) + 1)
  let tbe := divCeilInt (c.1 * ngDen ^ (12 + l)) (ia ^ (l - 5))
  let tal := (if 0 ≤ c.2.1 then c.2.1 * ib ^ (11 - k) else c.2.1 * ia ^ (11 - k)) * ngDen ^ (6 + k)
  tbe + tal + c.2.2 * ib ^ 17

private structure NgKernelCert where
  k : ℕ
  l : ℕ
  bsI : Int
  endI : Int
  iptI : Int
  intI : Int
  j0LoI : Int
  j0HiI : Int
  cmI : Int
  aI : Int
  bI : Int

private def ngCert20 : NgKernelCert :=
  ⟨2, 0, 13, 13593, 9951, 823, 0, 0, -1821, 2150, 3⟩

private def ngCert22 : NgKernelCert :=
  ⟨2, 2, 15, 13519, 10613, 357, -117, -112, -1102, 2190, 3⟩

private def ngCert24 : NgKernelCert :=
  ⟨2, 4, 50, 13492, 12325, 0, 569, 578, -892, 2461, 10⟩

private def ngCert26 : NgKernelCert :=
  ⟨2, 6, 637, 13490, 16440, 0, 0, 0, 3280, 3280, 116⟩

private def ngCert40 : NgKernelCert :=
  ⟨4, 0, 28, 13539, 10508, 682, 0, 0, -1960, 2233, 6⟩

private def ngCert42 : NgKernelCert :=
  ⟨4, 2, 23, 13455, 11354, 205, -154, -148, -1042, 2308, 5⟩

private def ngCert44 : NgKernelCert :=
  ⟨4, 4, 68, 13440, 13589, 0, 773, 785, -777, 2714, 13⟩

private def ngCert46 : NgKernelCert :=
  ⟨4, 6, 797, 13450, 18417, 0, 0, 0, 3674, 3674, 144⟩

private def ngCert48 : NgKernelCert :=
  ⟨4, 8, 9824, 13484, 28856, 0, 0, 0, 5756, 5756, 1774⟩

private def checkNgKernelCert (c : NgKernelCert) : Bool :=
  let baseOk :=
    decide (0 ≤ c.bsI) && decide (0 ≤ c.endI) && decide (0 ≤ c.iptI)
      && decide (0 ≤ c.intI) && decide (0 ≤ c.aI) && decide (0 ≤ c.bI)
      && decide (255 * intSum 0 152 (fun i ↦ ngZ3CellNum c.k c.l i * (ngWHi (i + 1)) ^ 2)
          ≤ c.bsI * 2240 * 10000 * ngDen ^ 21)
      && decide (797885 * 16 * 70711 * c.bsI ≤ 2 * 25 * 1000000 * 100000 * c.bI)
  if c.l ≤ 4 then
    let tailP :=
      decide (96 * 255 * intSum 152 104 (fun i ↦ imax0 (ngPolyHiNum c.k c.l i) * ngWHi (i + 1))
          + 5 * c.endI * 10000 * ngDen ^ 18 ≤ c.iptI * 96 * 2240 * ngDen ^ 18)
    let tailN :=
      if c.l = 4 then decide (c.intI = 0)
      else decide (255 * intSum 152 104 (fun i ↦ imax0 (-ngPolyLoNum c.k c.l i) * ngWHi (i + 1))
          ≤ c.intI * 2240 * ngDen ^ 18)
    let envOk :=
      if c.l = 2 ∨ c.l = 4 then
        let j0LoOk :=
          decide (c.j0LoI * 2240 * ngDen ^ 18 ≤ 255 * intSum 0 152 (fun i ↦
            let p := ngPolyLoNum c.k c.l i
            p * (if 0 ≤ p then ngWLo i else ngWHi (i + 1))))
        let j0HiOk :=
          decide (255 * intSum 0 152 (fun i ↦
            let p := ngPolyHiNum c.k c.l i
            p * (if 0 ≤ p then ngWHi (i + 1) else ngWLo i)) ≤ c.j0HiI * 2240 * ngDen ^ 18)
        let den0 : Int := 2 * (6 - (c.l : Int)) * (12 - (c.k : Int))
        let rcLoNum : Int := 9 * 20000 - den0 * (c.j0HiI + c.iptI)
        let rcHiNum : Int := 9 * 20000 - den0 * (c.j0LoI - c.intI)
        let cLo : Int := if 0 ≤ rcLoNum then 797884 else 797885
        let cHi : Int := if 0 ≤ rcHiNum then 797885 else 797884
        j0LoOk && j0HiOk
          && decide ((c.cmI - c.aI) * 2000000 * den0 ≤ cLo * rcLoNum)
          && decide (cHi * rcHiNum ≤ (c.cmI + c.aI) * 2000000 * den0)
      else
        decide ((c.cmI - c.aI) * 2000000 ≤ -797885 * c.iptI)
          && decide (797885 * c.intI ≤ (c.cmI + c.aI) * 2000000)
    baseOk && tailP && tailN && envOk
  else
    baseOk
      && decide (96 * 255 * intSum 152 104 (fun i ↦ ngHighHiNum c.k c.l i * ngWHi (i + 1))
          + 5 * c.endI * 10000 * ngDen ^ 18 ≤ c.iptI * 96 * 2240 * ngDen ^ 18)
      && decide (c.cmI = c.aI)
      && decide (797885 * c.iptI ≤ 4000000 * c.aI)

private lemma ngCert20_ok : checkNgKernelCert ngCert20 = true := by decide +kernel
private lemma ngCert22_ok : checkNgKernelCert ngCert22 = true := by decide +kernel
private lemma ngCert24_ok : checkNgKernelCert ngCert24 = true := by decide +kernel
private lemma ngCert26_ok : checkNgKernelCert ngCert26 = true := by decide +kernel
private lemma ngCert40_ok : checkNgKernelCert ngCert40 = true := by decide +kernel
private lemma ngCert42_ok : checkNgKernelCert ngCert42 = true := by decide +kernel
private lemma ngCert44_ok : checkNgKernelCert ngCert44 = true := by decide +kernel
private lemma ngCert46_ok : checkNgKernelCert ngCert46 = true := by decide +kernel
private lemma ngCert48_ok : checkNgKernelCert ngCert48 = true := by decide +kernel

private structure NgSlabCert where
  j : ℕ
  sv2 : Int
  sv4 : Int
  su : Int
  t222 : Int
  t221 : Int
  t220 : Int
  t242 : Int
  t241 : Int
  t240 : Int
  t444 : Int
  t443 : Int
  t442 : Int
  t441 : Int
  t440 : Int

private def ngSlab0 : NgSlabCert :=
  ⟨0, 14143, 3873, 14143, 20000, 56569, 48990, 13417, 30984, 21214,
    1500, 8486, 22046, 26833, 12550⟩

private def ngSlab1 : NgSlabCert :=
  ⟨1, 13039, 5478, 13602, 17000, 48084, 41642, 17493, 40399, 27659,
    3000, 16971, 44091, 53666, 25100⟩

private def ngSlab2 : NgSlabCert :=
  ⟨2, 11833, 6709, 13039, 14000, 39598, 34293, 19443, 44900, 30741,
    4500, 25456, 66137, 80499, 37650⟩

private def ngSlab3 : NgSlabCert :=
  ⟨3, 10489, 7746, 12450, 11000, 31113, 26945, 19900, 45957, 31465,
    6000, 33942, 88182, 107332, 50200⟩

private def ngSlabTermNum (c : NgKernelCert) (sv2 sv4 su sfuNum wI : Int) : Int :=
  let cAbsI : Int := if c.l = 2 ∨ c.l = 4 then iabs c.cmI else 0
  let nulI : Int := if c.l = 2 then sv2 else if c.l = 4 then sv4 else 0
  (10000 * (cAbsI * nulI + c.aI * su) + c.bI * sfuNum) * wI

private def checkNgSlab (sl : NgSlabCert) : Bool :=
  let v2N : Int := 40 - 6 * (sl.j : Int)
  let v4N : Int := 3 * ((sl.j : Int) + 1)
  let uN : Int := 40 - 3 * (sl.j : Int)
  let m : Int := 100000000
  let sfuNum : Int := 25902 * sl.sv2 + 66172 * sl.sv4
  let totNum : Int :=
    ngSlabTermNum ngCert20 sl.sv2 sl.sv4 sl.su sfuNum sl.t222
      + ngSlabTermNum ngCert22 sl.sv2 sl.sv4 sl.su sfuNum (sl.t221 + sl.t242)
      + ngSlabTermNum ngCert24 sl.sv2 sl.sv4 sl.su sfuNum (sl.t220 + sl.t241)
      + ngSlabTermNum ngCert26 sl.sv2 sl.sv4 sl.su sfuNum sl.t240
      + ngSlabTermNum ngCert40 sl.sv2 sl.sv4 sl.su sfuNum sl.t444
      + ngSlabTermNum ngCert42 sl.sv2 sl.sv4 sl.su sfuNum (sl.t242 + sl.t443)
      + ngSlabTermNum ngCert44 sl.sv2 sl.sv4 sl.su sfuNum (sl.t241 + sl.t442)
      + ngSlabTermNum ngCert46 sl.sv2 sl.sv4 sl.su sfuNum (sl.t240 + sl.t441)
      + ngSlabTermNum ngCert48 sl.sv2 sl.sv4 sl.su sfuNum sl.t440
  decide (0 ≤ sl.sv2) && decide (0 ≤ sl.sv4) && decide (0 ≤ sl.su)
    && decide (0 ≤ sl.t222) && decide (0 ≤ sl.t221) && decide (0 ≤ sl.t220)
    && decide (0 ≤ sl.t242) && decide (0 ≤ sl.t241) && decide (0 ≤ sl.t240)
    && decide (0 ≤ sl.t444) && decide (0 ≤ sl.t443) && decide (0 ≤ sl.t442)
    && decide (0 ≤ sl.t441) && decide (0 ≤ sl.t440)
    && decide (v2N * m ≤ 20 * sl.sv2 ^ 2)
    && decide (v4N * m ≤ 20 * sl.sv4 ^ 2)
    && decide (uN * m ≤ 20 * sl.su ^ 2)
    && decide (1 * v2N * v2N * m ≤ 400 * sl.t222 ^ 2)
    && decide (8 * v2N * v2N * m ≤ 400 * sl.t221 ^ 2)
    && decide (6 * v2N * v2N * m ≤ 400 * sl.t220 ^ 2)
    && decide (6 * v2N * v4N * m ≤ 400 * sl.t242 ^ 2)
    && decide (32 * v2N * v4N * m ≤ 400 * sl.t241 ^ 2)
    && decide (15 * v2N * v4N * m ≤ 400 * sl.t240 ^ 2)
    && decide (1 * v4N * v4N * m ≤ 400 * sl.t444 ^ 2)
    && decide (32 * v4N * v4N * m ≤ 400 * sl.t443 ^ 2)
    && decide (216 * v4N * v4N * m ≤ 400 * sl.t442 ^ 2)
    && decide (320 * v4N * v4N * m ≤ 400 * sl.t441 ^ 2)
    && decide (70 * v4N * v4N * m ≤ 400 * sl.t440 ^ 2)
    && decide (797885 * 67 * 27 * (10 : Int) ^ 10 * 22361 + 240 * totNum * 22361
        < 797884 * 10 * 27 * (10 : Int) ^ 16)

private lemma ngSlab0_ok : checkNgSlab ngSlab0 = true := by decide +kernel
private lemma ngSlab1_ok : checkNgSlab ngSlab1 = true := by decide +kernel
private lemma ngSlab2_ok : checkNgSlab ngSlab2 = true := by decide +kernel
private lemma ngSlab3_ok : checkNgSlab ngSlab3 = true := by decide +kernel

noncomputable section

/-! ### Part 2: Numerical Enclosures (`rcC`, `(√2)⁻¹`, `√(1/2000)`) and Mesh Calculus -/

private lemma cast_iabs (x : Int) : ((iabs x : Int) : ℝ) = |(x : ℝ)| := by
  unfold iabs
  split_ifs with h
  · exact (abs_of_nonneg (by exact_mod_cast h)).symm
  · push_cast
    exact (abs_of_neg (by exact_mod_cast lt_of_not_ge h)).symm

private lemma cast_imax0_nonneg (x : Int) : (0 : ℝ) ≤ (imax0 x : ℝ) := by
  unfold imax0
  split_ifs with h
  · exact_mod_cast h
  · norm_num

private lemma le_cast_imax0 (x : Int) : (x : ℝ) ≤ (imax0 x : ℝ) := by
  unfold imax0
  split_ifs with h
  · exact le_rfl
  · have hlt : (x : ℝ) < 0 := by exact_mod_cast lt_of_not_ge h
    simpa using hlt.le

private lemma cast_intSum (a : ℕ) :
    ∀ (n : ℕ) (g : ℕ → Int),
      ((intSum a n g : Int) : ℝ) = ∑ k ∈ Finset.range n, ((g (a + k) : Int) : ℝ)
  | 0, _ => by simp [intSum]
  | n + 1, g => by
    simp only [intSum, Int.cast_add, Finset.sum_range_succ, cast_intSum a n g]

private lemma rcC_bounds :
    (797884 / 1000000 : ℝ) ≤ rcC ∧ rcC ≤ 797885 / 1000000 := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_lo : (3.141592 : ℝ) < Real.pi := Real.pi_gt_d6
  have hpi_hi : Real.pi < 3.141593 := Real.pi_lt_d6
  unfold rcC
  constructor
  · rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 797884 / 1000000)]
    refine Real.sqrt_le_sqrt ?_
    rw [le_div_iff₀ hpi_pos]
    calc
      (797884 / 1000000 : ℝ) ^ 2 * Real.pi
        ≤ (797884 / 1000000 : ℝ) ^ 2 * 3.141593 :=
          mul_le_mul_of_nonneg_left hpi_hi.le (by positivity)
      _ ≤ 2 := by norm_num
  · rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 797885 / 1000000)]
    refine Real.sqrt_le_sqrt ?_
    rw [div_le_iff₀ hpi_pos]
    calc
      (2 : ℝ) ≤ (797885 / 1000000 : ℝ) ^ 2 * 3.141592 := by norm_num
      _ ≤ (797885 / 1000000 : ℝ) ^ 2 * Real.pi :=
          mul_le_mul_of_nonneg_left hpi_lo.le (by positivity)

private lemma inv_sqrt_two_le : (√(2 : ℝ))⁻¹ ≤ 70711 / 100000 := by
  have hs2 : 0 < √(2 : ℝ) := Real.sqrt_pos.mpr zero_lt_two
  rw [inv_le_iff_one_le_mul₀' hs2]
  have hsq : (1 : ℝ) ^ 2 ≤ (√(2 : ℝ) * (70711 / 100000)) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt zero_le_two]
    norm_num
  exact (abs_le_of_sq_le_sq' hsq (by positivity)).2

private lemma sqrt_s_le_of_le {s : ℝ} (hs : s ≤ 1 / 2000) :
    √s ≤ 22361 / 1000000 := by
  rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 22361 / 1000000)]
  exact Real.sqrt_le_sqrt (hs.trans (by norm_num))

private lemma ngDen_pos_int : (0 : Int) < ngDen := by decide

private lemma ngDen_pos : (0 : ℝ) < (ngDen : ℝ) := by unfold ngDen; norm_num

private def ngZ (i : ℕ) : ℝ := (255 * (i : ℝ)) / (ngDen : ℝ)

private lemma ngZ_zero : ngZ 0 = 0 := by unfold ngZ; norm_num

private lemma ngZ_nonneg (i : ℕ) : 0 ≤ ngZ i :=
  div_nonneg (by positivity) ngDen_pos.le

private lemma ngZ_pos {i : ℕ} (hi : 0 < i) : 0 < ngZ i :=
  div_pos (by positivity) ngDen_pos

private lemma ngZ_mono {i j : ℕ} (hij : i ≤ j) : ngZ i ≤ ngZ j := by
  unfold ngZ
  exact div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr hij) (by norm_num)) ngDen_pos.le

private lemma ngZ_sub_succ (i : ℕ) : ngZ (i + 1) - ngZ i = 255 / (ngDen : ℝ) := by
  unfold ngZ; push_cast; ring

private lemma ngZ_256 : ngZ 256 = 255 / 256 := by unfold ngZ ngDen; norm_num

private lemma ngZ_lt_one {i : ℕ} (hi : i ≤ 256) : ngZ i < 1 :=
  (ngZ_mono hi).trans_lt (by rw [ngZ_256]; norm_num)

attribute [irreducible] ngDen ngWHi ngWLo

private lemma div_pow_eq_mul_pow_div {x d : ℝ} (hd : d ≠ 0) {p q m : ℕ} (hpq : p + q = m) :
    (x / d) ^ p = (x ^ p * d ^ q) / d ^ m := by
  subst hpq; rw [div_pow, pow_add]; field_simp [hd]

private lemma ngW_point_bounds {i : ℕ} (hi : i ≤ 256) :
    0 ≤ (ngWLo i : ℝ) ∧ 0 ≤ (ngWHi i : ℝ)
      ∧ (ngWLo i : ℝ) / 10000 ≤ (√(1 - ngZ i ^ 6))⁻¹
      ∧ (√(1 - ngZ i ^ 6))⁻¹ ≤ (ngWHi i : ℝ) / 10000 := by
  have hok := checkAllRange_sound ngW_ok (Nat.lt_succ_of_le hi)
  simp only [checkNgWAt, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨⟨hwl0, hwh0⟩, hlo⟩, hhi⟩ := hok
  have hwl0_r : (0 : ℝ) ≤ (ngWLo i : ℝ) := by exact_mod_cast hwl0
  have hwh0_r : (0 : ℝ) ≤ (ngWHi i : ℝ) := by exact_mod_cast hwh0
  have hp : 0 < 1 - ngZ i ^ 6 := one_sub_z6_pos (ngZ_nonneg i) (ngZ_lt_one hi)
  have hs : 0 < √(1 - ngZ i ^ 6) := Real.sqrt_pos.mpr hp
  have hs2 : √(1 - ngZ i ^ 6) ^ 2 = 1 - ngZ i ^ 6 := Real.sq_sqrt hp.le
  have hlo_r : ((ngWLo i : ℝ) * (ngWLo i : ℝ)) * ((ngDen : ℝ) ^ 6 - (255 * (i : ℝ)) ^ 6)
      ≤ 100000000 * (ngDen : ℝ) ^ 6 := by exact_mod_cast hlo
  have hhi_r : 100000000 * (ngDen : ℝ) ^ 6
      ≤ ((ngWHi i : ℝ) * (ngWHi i : ℝ)) * ((ngDen : ℝ) ^ 6 - (255 * (i : ℝ)) ^ 6) := by
    exact_mod_cast hhi
  have h1mz : (1 - ngZ i ^ 6) * (ngDen : ℝ) ^ 6 = (ngDen : ℝ) ^ 6 - (255 * (i : ℝ)) ^ 6 := by
    unfold ngZ
    have hd_ne : (ngDen : ℝ) ≠ 0 := ngDen_pos.ne'
    rw [div_pow]; field_simp [hd_ne]
  rw [← h1mz] at hlo_r hhi_r
  have hd6 : (0 : ℝ) < (ngDen : ℝ) ^ 6 := pow_pos ngDen_pos 6
  refine ⟨hwl0_r, hwh0_r, ?_, ?_⟩
  · rw [inv_eq_one_div, div_le_div_iff₀ (by norm_num) hs, one_mul]
    have hsq : ((ngWLo i : ℝ) * √(1 - ngZ i ^ 6)) ^ 2 ≤ (10000 : ℝ) ^ 2 := by
      rw [mul_pow, hs2]
      nlinarith only [hlo_r, hd6]
    exact (abs_le_of_sq_le_sq' hsq (by norm_num)).2
  · rw [inv_eq_one_div, div_le_div_iff₀ hs (by norm_num), one_mul]
    have hsq : (10000 : ℝ) ^ 2 ≤ ((ngWHi i : ℝ) * √(1 - ngZ i ^ 6)) ^ 2 := by
      rw [mul_pow, hs2]
      nlinarith only [hhi_r, hd6]
    exact (abs_le_of_sq_le_sq' hsq (mul_nonneg hwh0_r hs.le)).2

private lemma ngW_cell_bounds {i : ℕ} (hi : i < 256) {z : ℝ}
    (hz : z ∈ Icc (ngZ i) (ngZ (i + 1))) :
    (ngWLo i : ℝ) / 10000 ≤ (√(1 - z ^ 6))⁻¹
      ∧ (√(1 - z ^ 6))⁻¹ ≤ (ngWHi (i + 1) : ℝ) / 10000 := by
  obtain ⟨_, _, hlo, _⟩ := ngW_point_bounds (Nat.le_of_lt hi)
  obtain ⟨_, _, _, hhi⟩ := ngW_point_bounds (Nat.succ_le_of_lt hi)
  have hz0 : 0 ≤ z := (ngZ_nonneg i).trans hz.1
  have hz_lt1 : z < 1 := hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hi))
  have hp_b : 0 < 1 - ngZ (i + 1) ^ 6 :=
    one_sub_z6_pos (ngZ_nonneg (i + 1)) (ngZ_lt_one (Nat.succ_le_of_lt hi))
  have hp_z : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hz_lt1
  have hs_le1 : √(1 - z ^ 6) ≤ √(1 - ngZ i ^ 6) := by
    refine Real.sqrt_le_sqrt ?_
    have : ngZ i ^ 6 ≤ z ^ 6 := pow_le_pow_left₀ (ngZ_nonneg i) hz.1 6
    linarith
  have hs_le2 : √(1 - ngZ (i + 1) ^ 6) ≤ √(1 - z ^ 6) := by
    refine Real.sqrt_le_sqrt ?_
    have : z ^ 6 ≤ ngZ (i + 1) ^ 6 := pow_le_pow_left₀ hz0 hz.2 6
    linarith
  exact ⟨hlo.trans (inv_anti₀ (Real.sqrt_pos.mpr hp_z) hs_le1),
    (inv_anti₀ (Real.sqrt_pos.mpr hp_b) hs_le2).trans hhi⟩

private lemma intervalIntegrable_ngZ_range {f : ℝ → ℝ} (a : ℕ) :
    ∀ (n : ℕ),
      (∀ k < n, IntervalIntegrable f volume (ngZ (a + k)) (ngZ (a + k + 1))) →
      IntervalIntegrable f volume (ngZ a) (ngZ (a + n))
  | 0, _ => IntervalIntegrable.refl
  | n + 1, hint =>
    (intervalIntegrable_ngZ_range a n fun k hk ↦ hint k (Nat.lt_succ_of_lt hk)).trans
      (by simpa [Nat.add_assoc] using hint n (Nat.lt_succ_self n))

private lemma sum_integral_ngZ {f : ℝ → ℝ} (a : ℕ) :
    ∀ (n : ℕ),
      (∀ k < n, IntervalIntegrable f volume (ngZ (a + k)) (ngZ (a + k + 1))) →
      ∫ z in ngZ a..ngZ (a + n), f z
        = ∑ k ∈ Finset.range n, ∫ z in ngZ (a + k)..ngZ (a + k + 1), f z
  | 0, _ => by simp
  | n + 1, hint => by
    have h1 := intervalIntegrable_ngZ_range a n fun k hk ↦ hint k (Nat.lt_succ_of_lt hk)
    have h2 := hint n (Nat.lt_succ_self n)
    rw [show a + (n + 1) = a + n + 1 by omega,
      ← intervalIntegral.integral_add_adjacent_intervals h1 h2,
      Finset.sum_range_succ,
      sum_integral_ngZ a n fun k hk ↦ hint k (Nat.lt_succ_of_lt hk)]

/-- Tail integral bound `∫_{255/256}^1 (√(1 - z⁶))⁻¹ dz ≤ 5 / 96`. -/
private lemma tail_inv_sqrt_one_sub_z6_le :
    ∫ z in (255 / 256 : ℝ)..1, (√(1 - z ^ 6))⁻¹ ≤ 5 / 96 := by
  have hbase_eq : ∫ z in (255 / 256 : ℝ)..1, (√(1 - z))⁻¹ = 1 / 8 := by
    let F : ℝ → ℝ := fun z ↦ -2 * √(1 - z)
    have hcont : Continuous F := by unfold F; fun_prop
    have hd : ∀ z ∈ Ioo (255 / 256 : ℝ) 1, HasDerivAt F ((√(1 - z))⁻¹) z := fun z hz ↦ by
      have hp : 0 < 1 - z := sub_pos.mpr hz.2
      have hs : √(1 - z) ≠ 0 := (Real.sqrt_pos.mpr hp).ne'
      exact (((hasDerivAt_id' z).const_sub 1).sqrt hp.ne').const_mul (-2 : ℝ)
        |>.congr_deriv (by field_simp [hs])
    have hi : IntervalIntegrable (fun z : ℝ ↦ (√(1 - z))⁻¹) volume (255 / 256) 1 := by
      rw [intervalIntegrable_iff_integrableOn_Ioc_of_le (by norm_num)]
      exact integrableOn_inv_sqrt_one_sub_z.mono_set fun z hz ↦
        ⟨lt_trans (by norm_num) hz.1, hz.2⟩
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto (by norm_num)
      hd hi
      ((hcont.tendsto (255 / 256)).mono_left nhdsWithin_le_nhds)
      ((hcont.tendsto 1).mono_left nhdsWithin_le_nhds)
    rw [hftc]
    dsimp only [F]
    rw [sub_self, Real.sqrt_zero, mul_zero, zero_sub,
      show (1 : ℝ) - 255 / 256 = (1 / 16 : ℝ) ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
    norm_num
  have hi6 := intervalIntegrable_inv_sqrt_one_sub_z6
    (a := 255 / 256) (b := 1) (by norm_num) (by norm_num) le_rfl
  have hi1 : IntervalIntegrable (fun z : ℝ ↦ (5 / 12 : ℝ) * (√(1 - z))⁻¹) volume (255 / 256) 1 := by
    refine IntervalIntegrable.const_mul ?_ _
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le (by norm_num)]
    exact integrableOn_inv_sqrt_one_sub_z.mono_set fun z hz ↦
      ⟨lt_trans (by norm_num) hz.1, hz.2⟩
  have hmono : ∫ z in (255 / 256 : ℝ)..1, (√(1 - z ^ 6))⁻¹
      ≤ ∫ z in (255 / 256 : ℝ)..1, (5 / 12 : ℝ) * (√(1 - z))⁻¹ := by
    refine intervalIntegral.integral_mono_on (by norm_num) hi6 hi1 fun z hz ↦ ?_
    rcases eq_or_lt_of_le hz.2 with rfl | hlt
    · simp
    · have hz0 : 0 ≤ z := le_trans (by norm_num) hz.1
      have hp1 : 0 < 1 - z := sub_pos.mpr hlt
      have hs1 : 0 < √(1 - z) := Real.sqrt_pos.mpr hp1
      have hsum : (12 / 5 : ℝ) ^ 2 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by
        have p1 : (255 / 256 : ℝ) ≤ z := hz.1
        have p2 : (255 / 256 : ℝ) ^ 2 ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) p1 2
        have p3 : (255 / 256 : ℝ) ^ 3 ≤ z ^ 3 := pow_le_pow_left₀ (by norm_num) p1 3
        have p4 : (255 / 256 : ℝ) ^ 4 ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) p1 4
        have p5 : (255 / 256 : ℝ) ^ 5 ≤ z ^ 5 := pow_le_pow_left₀ (by norm_num) p1 5
        linarith
      have h1z6 : ((12 / 5 : ℝ) * √(1 - z)) ^ 2 ≤ 1 - z ^ 6 := by
        rw [mul_pow, Real.sq_sqrt hp1.le,
          show 1 - z ^ 6 = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) by ring]
        nlinarith only [hp1, hsum]
      have hs_le : (12 / 5 : ℝ) * √(1 - z) ≤ √(1 - z ^ 6) := by
        rw [← Real.sqrt_sq (by positivity : (0 : ℝ) ≤ (12 / 5 : ℝ) * √(1 - z))]
        exact Real.sqrt_le_sqrt h1z6
      have hinv := inv_anti₀ (by positivity) hs_le
      simpa [mul_inv, inv_div, mul_comm] using hinv
  rw [intervalIntegral.integral_const_mul, hbase_eq] at hmono
  linarith

/-! ### Part 3: Kernel Algebraic Identities, Cell Bounds, and `ngKernelCert_sound` -/

private lemma ngKz5_poly_eq {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4)
    (z : ℝ) :
    2240 * rcKz5 k l z
      = ((ngCoeffs k l).1 : ℝ) * z ^ (5 - l)
        + ((ngCoeffs k l).2.1 : ℝ) * z ^ (11 - k)
        + ((ngCoeffs k l).2.2 : ℝ) * z ^ 17 := by
  (rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;>
    unfold rcKz5 ngCoeffs <;> norm_num) <;> ring

private lemma ngKz5_high_eq {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 6 ∨ l = 8)
    (hact : ¬(k = 2 ∧ l = 8)) (z : ℝ) :
    2240 * rcKz5 k l z
      = ((ngCoeffs k l).1 : ℝ) / z ^ (l - 5)
        + ((ngCoeffs k l).2.1 : ℝ) * z ^ (11 - k)
        + ((ngCoeffs k l).2.2 : ℝ) * z ^ 17 := by
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · exact absurd ⟨rfl, rfl⟩ hact
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; ring

private lemma ngKz5_z3_eq {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) (hact : ¬(k = 2 ∧ l = 8))
    {z : ℝ} (hz : 0 < z) :
    2240 * rcKz5 k l z * z ^ 3
      = ((ngCoeffs k l).1 : ℝ) * z ^ (8 - l)
        + ((ngCoeffs k l).2.1 : ℝ) * z ^ (14 - k)
        + ((ngCoeffs k l).2.2 : ℝ) * z ^ 20 := by
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; field_simp [hz.ne']; ring
  · exact absurd ⟨rfl, rfl⟩ hact
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; ring
  · unfold rcKz5 ngCoeffs; norm_num; field_simp [hz.ne']; ring
  · unfold rcKz5 ngCoeffs; norm_num; field_simp [hz.ne']; ring

private lemma ngZ3Cell_bound {k l i : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) (hact : ¬(k = 2 ∧ l = 8))
    {z : ℝ} (hz0 : 0 < z) (hzb : z ≤ ngZ (i + 1)) :
    |rcKz5 k l z * z ^ 3| ≤ (ngZ3CellNum k l i : ℝ) / (2240 * (ngDen : ℝ) ^ 20) := by
  have hc2_nn : (0 : ℝ) ≤ ((ngCoeffs k l).2.2 : ℝ) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
      (unfold ngCoeffs; norm_num)
  have h1 := ngKz5_z3_eq hk hl hact hz0
  have habs : |2240 * rcKz5 k l z * z ^ 3|
      ≤ |((ngCoeffs k l).1 : ℝ)| * ngZ (i + 1) ^ (8 - l)
        + |((ngCoeffs k l).2.1 : ℝ)| * ngZ (i + 1) ^ (14 - k)
        + ((ngCoeffs k l).2.2 : ℝ) * ngZ (i + 1) ^ 20 := by
    rw [h1]
    have t1 := abs_add_le
      (((ngCoeffs k l).1 : ℝ) * z ^ (8 - l) + ((ngCoeffs k l).2.1 : ℝ) * z ^ (14 - k))
      (((ngCoeffs k l).2.2 : ℝ) * z ^ 20)
    have t2 := abs_add_le
      (((ngCoeffs k l).1 : ℝ) * z ^ (8 - l))
      (((ngCoeffs k l).2.1 : ℝ) * z ^ (14 - k))
    simp only [abs_mul, abs_of_nonneg (pow_nonneg hz0.le _), abs_of_nonneg hc2_nn] at t1 t2
    have p1 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hz0.le hzb (8 - l))
      (abs_nonneg ((ngCoeffs k l).1 : ℝ))
    have p2 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hz0.le hzb (14 - k))
      (abs_nonneg ((ngCoeffs k l).2.1 : ℝ))
    have p3 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hz0.le hzb 20) hc2_nn
    linarith only [t1, t2, p1, p2, p3]
  have hrhs : |((ngCoeffs k l).1 : ℝ)| * ngZ (i + 1) ^ (8 - l)
        + |((ngCoeffs k l).2.1 : ℝ)| * ngZ (i + 1) ^ (14 - k)
        + ((ngCoeffs k l).2.2 : ℝ) * ngZ (i + 1) ^ 20
      = (ngZ3CellNum k l i : ℝ) / (ngDen : ℝ) ^ 20 := by
    have hl8 : l ≤ 8 := by rcases hl with rfl | rfl | rfl | rfl | rfl <;> decide
    have hk14 : k ≤ 14 := by rcases hk with rfl | rfl <;> decide
    unfold ngZ3CellNum ngZ
    push_cast
    rw [cast_iabs, cast_iabs,
      div_pow_eq_mul_pow_div ngDen_pos.ne' (show 8 - l + (12 + l) = 20 by omega),
      div_pow_eq_mul_pow_div ngDen_pos.ne' (show 14 - k + (6 + k) = 20 by omega),
      div_pow]
    ring
  rw [hrhs, show |2240 * rcKz5 k l z * z ^ 3| = 2240 * |rcKz5 k l z * z ^ 3| by
    rw [mul_assoc, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2240)]] at habs
  have hd20 : (0 : ℝ) < (ngDen : ℝ) ^ 20 := pow_pos ngDen_pos 20
  rw [le_div_iff₀ (mul_pos (by norm_num) hd20)]
  rw [le_div_iff₀ hd20] at habs
  linarith only [habs]

private lemma mono_term_bounds (c : Int) {a b z : ℝ} (ha : 0 ≤ a) (hab : a ≤ z) (hzb : z ≤ b)
    (p : ℕ) :
    ((if 0 ≤ c then c else c) : ℝ) = c ∧
      (if 0 ≤ c then (c : ℝ) * a ^ p else (c : ℝ) * b ^ p) ≤ (c : ℝ) * z ^ p ∧
      (c : ℝ) * z ^ p ≤ (if 0 ≤ c then (c : ℝ) * b ^ p else (c : ℝ) * a ^ p) := by
  have hz0 : 0 ≤ z := ha.trans hab
  have hp1 : a ^ p ≤ z ^ p := pow_le_pow_left₀ ha hab p
  have hp2 : z ^ p ≤ b ^ p := pow_le_pow_left₀ hz0 hzb p
  refine ⟨by split_ifs <;> rfl, ?_, ?_⟩
  · split_ifs with hc
    · exact mul_le_mul_of_nonneg_left hp1 (by exact_mod_cast hc)
    · exact mul_le_mul_of_nonpos_left hp2 (by exact_mod_cast (lt_of_not_ge hc).le)
  · split_ifs with hc
    · exact mul_le_mul_of_nonneg_left hp2 (by exact_mod_cast hc)
    · exact mul_le_mul_of_nonpos_left hp1 (by exact_mod_cast (lt_of_not_ge hc).le)

private lemma ngPolyCell_bounds {k l i : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4)
    {z : ℝ} (hz : z ∈ Icc (ngZ i) (ngZ (i + 1))) :
    (ngPolyLoNum k l i : ℝ) / (2240 * (ngDen : ℝ) ^ 17) ≤ rcKz5 k l z
      ∧ rcKz5 k l z ≤ (ngPolyHiNum k l i : ℝ) / (2240 * (ngDen : ℝ) ^ 17) := by
  have ha0 : 0 ≤ ngZ i := ngZ_nonneg i
  have hz0 : 0 ≤ z := ha0.trans hz.1
  have hc2_nn : (0 : ℝ) ≤ ((ngCoeffs k l).2.2 : ℝ) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;> (unfold ngCoeffs; norm_num)
  obtain ⟨_, hbe_lo, hbe_hi⟩ := mono_term_bounds (ngCoeffs k l).1 ha0 hz.1 hz.2 (5 - l)
  obtain ⟨_, hal_lo, hal_hi⟩ := mono_term_bounds (ngCoeffs k l).2.1 ha0 hz.1 hz.2 (11 - k)
  have hc2_lo := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ ha0 hz.1 17) hc2_nn
  have hc2_hi := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hz0 hz.2 17) hc2_nn
  have hl5 : l ≤ 5 := by rcases hl with rfl | rfl | rfl <;> decide
  have hk11 : k ≤ 11 := by rcases hk with rfl | rfl <;> decide
  have p_be := show 5 - l + (12 + l) = 17 by omega
  have p_al := show 11 - k + (6 + k) = 17 by omega
  have hlo_eq : (if 0 ≤ (ngCoeffs k l).1 then ((ngCoeffs k l).1 : ℝ) * ngZ i ^ (5 - l)
        else ((ngCoeffs k l).1 : ℝ) * ngZ (i + 1) ^ (5 - l))
      + (if 0 ≤ (ngCoeffs k l).2.1 then ((ngCoeffs k l).2.1 : ℝ) * ngZ i ^ (11 - k)
        else ((ngCoeffs k l).2.1 : ℝ) * ngZ (i + 1) ^ (11 - k))
      + ((ngCoeffs k l).2.2 : ℝ) * ngZ i ^ 17
      = (ngPolyLoNum k l i : ℝ) / (ngDen : ℝ) ^ 17 := by
    unfold ngPolyLoNum ngZ; dsimp only
    split_ifs <;>
      (push_cast
       rw [div_pow_eq_mul_pow_div ngDen_pos.ne' p_be,
         div_pow_eq_mul_pow_div ngDen_pos.ne' p_al, div_pow]
       ring)
  have hhi_eq : (if 0 ≤ (ngCoeffs k l).1 then ((ngCoeffs k l).1 : ℝ) * ngZ (i + 1) ^ (5 - l)
        else ((ngCoeffs k l).1 : ℝ) * ngZ i ^ (5 - l))
      + (if 0 ≤ (ngCoeffs k l).2.1 then ((ngCoeffs k l).2.1 : ℝ) * ngZ (i + 1) ^ (11 - k)
        else ((ngCoeffs k l).2.1 : ℝ) * ngZ i ^ (11 - k))
      + ((ngCoeffs k l).2.2 : ℝ) * ngZ (i + 1) ^ 17
      = (ngPolyHiNum k l i : ℝ) / (ngDen : ℝ) ^ 17 := by
    unfold ngPolyHiNum ngZ; dsimp only
    split_ifs <;>
      (push_cast
       rw [div_pow_eq_mul_pow_div ngDen_pos.ne' p_be,
         div_pow_eq_mul_pow_div ngDen_pos.ne' p_al, div_pow]
       ring)
  have hkz := ngKz5_poly_eq hk hl z
  have hd17 : (0 : ℝ) < (ngDen : ℝ) ^ 17 := pow_pos ngDen_pos 17
  constructor
  · rw [div_le_iff₀ (mul_pos (by norm_num) hd17)]
    have hsum : (ngPolyLoNum k l i : ℝ) / (ngDen : ℝ) ^ 17 ≤ 2240 * rcKz5 k l z := by
      rw [← hlo_eq, hkz]; linarith only [hbe_lo, hal_lo, hc2_lo]
    rw [div_le_iff₀ hd17] at hsum
    linarith only [hsum]
  · rw [le_div_iff₀ (mul_pos (by norm_num) hd17)]
    have hsum : 2240 * rcKz5 k l z ≤ (ngPolyHiNum k l i : ℝ) / (ngDen : ℝ) ^ 17 := by
      rw [← hhi_eq, hkz]; linarith only [hbe_hi, hal_hi, hc2_hi]
    rw [le_div_iff₀ hd17] at hsum
    linarith only [hsum]

private lemma ngHighCell_bound {k l i : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 6 ∨ l = 8)
    (hact : ¬(k = 2 ∧ l = 8)) (hi : 0 < i) {z : ℝ} (hz : z ∈ Icc (ngZ i) (ngZ (i + 1))) :
    rcKz5 k l z ≤ (ngHighHiNum k l i : ℝ) / (2240 * (ngDen : ℝ) ^ 17) := by
  have hia_pos_int : (0 : Int) < (255 * (i : Int)) ^ (l - 5) :=
    pow_pos (by omega) _
  have ha_pos : 0 < ngZ i := ngZ_pos hi
  have hz_pos : 0 < z := ha_pos.trans_le hz.1
  have hcbe_nn : (0 : ℝ) ≤ ((ngCoeffs k l).1 : ℝ) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl
    · unfold ngCoeffs; norm_num
    · exact absurd ⟨rfl, rfl⟩ hact
    · unfold ngCoeffs; norm_num
    · unfold ngCoeffs; norm_num
  have hc2_nn : (0 : ℝ) ≤ ((ngCoeffs k l).2.2 : ℝ) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl
    · unfold ngCoeffs; norm_num
    · exact absurd ⟨rfl, rfl⟩ hact
    · unfold ngCoeffs; norm_num
    · unfold ngCoeffs; norm_num
  have hd17 : (0 : ℝ) < (ngDen : ℝ) ^ 17 := pow_pos ngDen_pos 17
  have hbe_hi : ((ngCoeffs k l).1 : ℝ) / z ^ (l - 5)
      ≤ (divCeilInt ((ngCoeffs k l).1 * ngDen ^ (12 + l))
          ((255 * (i : Int)) ^ (l - 5)) : ℝ) / (ngDen : ℝ) ^ 17 := by
    have hz_ge : ngZ i ^ (l - 5) ≤ z ^ (l - 5) := pow_le_pow_left₀ ha_pos.le hz.1 (l - 5)
    have hdiv1 : ((ngCoeffs k l).1 : ℝ) / z ^ (l - 5)
        ≤ ((ngCoeffs k l).1 : ℝ) / ngZ i ^ (l - 5) :=
      div_le_div_of_nonneg_left hcbe_nn (pow_pos ha_pos _) hz_ge
    refine hdiv1.trans ?_
    have hceil_r : (((ngCoeffs k l).1 : ℝ) * (ngDen : ℝ) ^ (12 + l))
        ≤ (divCeilInt ((ngCoeffs k l).1 * ngDen ^ (12 + l))
            ((255 * (i : Int)) ^ (l - 5)) : ℝ) * (255 * (i : ℝ)) ^ (l - 5) := by
      exact_mod_cast divCeilInt_spec (a := (ngCoeffs k l).1 * ngDen ^ (12 + l)) hia_pos_int
    have hl5 : 5 ≤ l := by rcases hl with rfl | rfl <;> decide
    have e1 : (ngDen : ℝ) ^ 17 * (ngDen : ℝ) ^ (l - 5) = (ngDen : ℝ) ^ (12 + l) := by
      rw [← pow_add, show 17 + (l - 5) = 12 + l by omega]
    unfold ngZ
    rw [div_pow, div_div_eq_mul_div, div_le_div_iff₀ (pow_pos (by positivity) _) hd17]
    linarith only [hceil_r, show ((ngCoeffs k l).1 : ℝ) * (ngDen : ℝ) ^ (l - 5) * (ngDen : ℝ) ^ 17
      = ((ngCoeffs k l).1 : ℝ) * (ngDen : ℝ) ^ (12 + l) by rw [mul_assoc, mul_comm _ (_ ^ 17), e1]]
  obtain ⟨_, _, hal_hi⟩ := mono_term_bounds (ngCoeffs k l).2.1 ha_pos.le hz.1 hz.2 (11 - k)
  have hc2_hi := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hz_pos.le hz.2 17) hc2_nn
  have hk11 : k ≤ 11 := by rcases hk with rfl | rfl <;> decide
  have p_al := show 11 - k + (6 + k) = 17 by omega
  have hrest_eq : (if 0 ≤ (ngCoeffs k l).2.1 then ((ngCoeffs k l).2.1 : ℝ) * ngZ (i + 1) ^ (11 - k)
        else ((ngCoeffs k l).2.1 : ℝ) * ngZ i ^ (11 - k))
      + ((ngCoeffs k l).2.2 : ℝ) * ngZ (i + 1) ^ 17
      = (((if 0 ≤ (ngCoeffs k l).2.1 then (ngCoeffs k l).2.1 * (255 * ((i : Int) + 1)) ^ (11 - k)
            else (ngCoeffs k l).2.1 * (255 * (i : Int)) ^ (11 - k)) * ngDen ^ (6 + k)
          + (ngCoeffs k l).2.2 * (255 * ((i : Int) + 1)) ^ 17 : Int) : ℝ) / (ngDen : ℝ) ^ 17 := by
    unfold ngZ
    split_ifs <;>
      (push_cast
       rw [div_pow_eq_mul_pow_div ngDen_pos.ne' p_al, div_pow]
       ring)
  have hkz := ngKz5_high_eq hk hl hact z
  have hsum : 2240 * rcKz5 k l z ≤ (ngHighHiNum k l i : ℝ) / (ngDen : ℝ) ^ 17 := by
    rw [hkz, add_assoc]
    have hmid := add_le_add hal_hi hc2_hi
    rw [hrest_eq] at hmid
    refine (add_le_add hbe_hi hmid).trans_eq ?_
    unfold ngHighHiNum
    push_cast; ring
  rw [le_div_iff₀ (mul_pos (by norm_num) hd17)]
  rw [le_div_iff₀ hd17] at hsum
  linarith only [hsum]

private lemma bernoulli_256 : ∀ p : ℕ, 1 - (p : ℝ) / 256 ≤ (255 / 256 : ℝ) ^ p
  | 0 => by simp
  | p + 1 => by
    have ih := bernoulli_256 p
    have hp_nn : (0 : ℝ) ≤ p := Nat.cast_nonneg p
    rw [pow_succ]
    have hm := mul_le_mul_of_nonneg_right ih (by norm_num : (0 : ℝ) ≤ 255 / 256)
    push_cast
    linarith only [hm, hp_nn]

private lemma ngTailEnd_bounds {c : NgKernelCert}
    (hc : c = ngCert20 ∨ c = ngCert22 ∨ c = ngCert24 ∨ c = ngCert26 ∨ c = ngCert40
      ∨ c = ngCert42 ∨ c = ngCert44 ∨ c = ngCert46 ∨ c = ngCert48)
    {z : ℝ} (hz : z ∈ Icc (255 / 256 : ℝ) 1) :
    0 ≤ rcKz5 c.k c.l z ∧ 2240 * rcKz5 c.k c.l z ≤ (c.endI : ℝ) := by
  have hz0 : 0 < z := lt_of_lt_of_le (by norm_num) hz.1
  have hz1 : z ≤ 1 := hz.2
  have p17_lo : (239 / 256 : ℝ) ≤ z ^ 17 :=
    (by norm_num : (239 / 256 : ℝ) ≤ 1 - ((17 : ℕ) : ℝ) / 256).trans
      ((bernoulli_256 17).trans (pow_le_pow_left₀ (by norm_num) hz.1 17))
  have p9_lo : (247 / 256 : ℝ) ≤ z ^ 9 :=
    (by norm_num : (247 / 256 : ℝ) ≤ 1 - ((9 : ℕ) : ℝ) / 256).trans
      ((bernoulli_256 9).trans (pow_le_pow_left₀ (by norm_num) hz.1 9))
  have p7_lo : (249 / 256 : ℝ) ≤ z ^ 7 :=
    (by norm_num : (249 / 256 : ℝ) ≤ 1 - ((7 : ℕ) : ℝ) / 256).trans
      ((bernoulli_256 7).trans (pow_le_pow_left₀ (by norm_num) hz.1 7))
  have p5_lo : (251 / 256 : ℝ) ≤ z ^ 5 :=
    (by norm_num : (251 / 256 : ℝ) ≤ 1 - ((5 : ℕ) : ℝ) / 256).trans
      ((bernoulli_256 5).trans (pow_le_pow_left₀ (by norm_num) hz.1 5))
  have p3_lo : (253 / 256 : ℝ) ≤ z ^ 3 :=
    (by norm_num : (253 / 256 : ℝ) ≤ 1 - ((3 : ℕ) : ℝ) / 256).trans
      ((bernoulli_256 3).trans (pow_le_pow_left₀ (by norm_num) hz.1 3))
  have p3_hi : z ^ 3 ≤ 1 := pow_le_one₀ hz0.le hz1
  have p5_hi : z ^ 5 ≤ 1 := pow_le_one₀ hz0.le hz1
  have p7_hi : z ^ 7 ≤ 1 := pow_le_one₀ hz0.le hz1
  have p9_hi : z ^ 9 ≤ 1 := pow_le_one₀ hz0.le hz1
  have p17_hi : z ^ 17 ≤ 1 := pow_le_one₀ hz0.le hz1
  rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · dsimp only [ngCert20]; unfold rcKz5; norm_num
    constructor <;> linarith only [p5_hi, p9_hi, p17_lo, p5_lo, p9_lo, p17_hi]
  · dsimp only [ngCert22]; unfold rcKz5; norm_num
    constructor <;> linarith only [p3_hi, p9_hi, p17_lo, p3_lo, p9_lo, p17_hi]
  · dsimp only [ngCert24]
    refine ⟨rcKz5_nonneg (Or.inl rfl) (Or.inl rfl) hz0 hz1, ?_⟩
    unfold rcKz5; norm_num; linarith only [hz1, p9_lo, p17_hi]
  · dsimp only [ngCert26]
    refine ⟨rcKz5_nonneg (Or.inl rfl) (Or.inr (Or.inl rfl)) hz0 hz1, ?_⟩
    unfold rcKz5; norm_num; rw [div_eq_mul_inv]
    have hinv : z⁻¹ ≤ 256 / 255 := by
      rw [inv_le_iff_one_le_mul₀' hz0]; linarith only [hz.1]
    linarith only [hinv, p9_lo, p17_hi]
  · dsimp only [ngCert40]; unfold rcKz5; norm_num
    constructor <;> linarith only [p5_hi, p7_lo, p17_lo, p5_lo, p7_hi, p17_hi]
  · dsimp only [ngCert42]; unfold rcKz5; norm_num
    constructor <;> linarith only [p3_hi, p7_lo, p17_lo, p3_lo, p7_hi, p17_hi]
  · dsimp only [ngCert44]
    refine ⟨rcKz5_nonneg (Or.inr rfl) (Or.inl rfl) hz0 hz1, ?_⟩
    unfold rcKz5; norm_num; linarith only [hz1, p7_hi, p17_hi]
  · dsimp only [ngCert46]
    refine ⟨rcKz5_nonneg (Or.inr rfl) (Or.inr (Or.inl rfl)) hz0 hz1, ?_⟩
    unfold rcKz5; norm_num; rw [div_eq_mul_inv]
    have hinv : z⁻¹ ≤ 256 / 255 := by
      rw [inv_le_iff_one_le_mul₀' hz0]; linarith only [hz.1]
    linarith only [hinv, p7_hi, p17_hi]
  · dsimp only [ngCert48]
    refine ⟨rcKz5_nonneg (Or.inr rfl) (Or.inr (Or.inr rfl)) hz0 hz1, ?_⟩
    unfold rcKz5; norm_num; rw [div_eq_mul_inv]
    have hinv : (z ^ 3)⁻¹ ≤ 256 / 253 := by
      rw [inv_le_iff_one_le_mul₀' (pow_pos hz0 3)]; linarith only [p3_lo]
    linarith only [hinv, p7_hi, p17_hi]

/-- Low-`z` (`[0, ngZ 152]`) `B * |y|` bound common to all 9 active `(k, l)` pairs. -/
private lemma ngLowZ_diff_bound {c : NgKernelCert}
    (hk : c.k = 2 ∨ c.k = 4) (hl : c.l = 0 ∨ c.l = 2 ∨ c.l = 4 ∨ c.l = 6 ∨ c.l = 8)
    (hact : ¬(c.k = 2 ∧ c.l = 8))
    (hbs_nn : 0 ≤ c.bsI)
    (hbs_sum : 255 * intSum 0 152 (fun i ↦ ngZ3CellNum c.k c.l i * (ngWHi (i + 1)) ^ 2)
      ≤ c.bsI * 2240 * 10000 * ngDen ^ 21)
    (hb_scale : 797885 * 16 * 70711 * c.bsI ≤ 2 * 25 * 1000000 * 100000 * c.bI)
    (y : ℝ) :
    |(rcC / 2) * ∫ z in (0 : ℝ)..ngZ 152,
        (rcKz5 c.k c.l z / √(1 - z ^ 6))
          * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))|
      ≤ ((c.bI : ℝ) / 10000) * |y| := by
  have hd_pos : (0 : ℝ) < (ngDen : ℝ) := ngDen_pos
  have hd20 : (0 : ℝ) < (ngDen : ℝ) ^ 20 := pow_pos ngDen_pos 20
  have hd21 : (0 : ℝ) < (ngDen : ℝ) ^ 21 := pow_pos ngDen_pos 21
  let f : ℝ → ℝ := fun z ↦
    (rcKz5 c.k c.l z / √(1 - z ^ 6)) * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
  have hint : ∀ a b : ℝ, 0 ≤ a → a ≤ b → b ≤ 1 → IntervalIntegrable f volume a b := by
    intro a b ha hab hb
    rcases hl with h0 | h2 | h4 | h6 | h8
    · have i0 := intervalIntegrable_rcGklTilde_low hk (Or.inl h0) 0 ha hab hb
      have iy := intervalIntegrable_rcGklTilde_low hk (Or.inl h0) y ha hab hb
      refine (i0.sub iy).congr fun z _ ↦ ?_
      dsimp only [f]; simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero,
        Real.exp_zero, mul_one]; ring
    · have i0 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inl h2)) 0 ha hab hb
      have iy := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inl h2)) y ha hab hb
      refine (i0.sub iy).congr fun z _ ↦ ?_
      dsimp only [f]; simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero,
        Real.exp_zero, mul_one]; ring
    · have i0 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inr h4)) 0 ha hab hb
      have iy := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inr h4)) y ha hab hb
      refine (i0.sub iy).congr fun z _ ↦ ?_
      dsimp only [f]; simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero,
        Real.exp_zero, mul_one]; ring
    · exact intervalIntegrable_rcGklTilde_high hk (Or.inl h6) y ha hab hb
    · exact intervalIntegrable_rcGklTilde_high hk (Or.inr h8) y ha hab hb
  have habs_int : |∫ z in (0 : ℝ)..ngZ 152, f z|
      ≤ ∫ z in (0 : ℝ)..ngZ 152, |f z| :=
    intervalIntegral.abs_integral_le_integral_abs (ngZ_nonneg 152)
  have htel : ∫ z in (0 : ℝ)..ngZ 152, |f z|
      = ∑ i ∈ Finset.range 152, ∫ z in ngZ i..ngZ (i + 1), |f z| := by
    rw [← ngZ_zero]
    simpa only [Nat.zero_add] using sum_integral_ngZ 0 152 fun i hi ↦ by
      simp only [Nat.zero_add]
      exact (hint (ngZ i) (ngZ (i + 1)) (ngZ_nonneg i) (ngZ_mono (Nat.le_succ i))
        (ngZ_lt_one (by omega)).le).abs
  have hcell : ∀ i ∈ Finset.range 152,
      ∫ z in ngZ i..ngZ (i + 1), |f z|
        ≤ (16 / 25 : ℝ) * (70711 / 100000) * |y|
          * ((255 / (ngDen : ℝ))
            * ((ngZ3CellNum c.k c.l i : ℝ) * (ngWHi (i + 1) : ℝ) ^ 2
              / (2240 * 10000 ^ 2 * (ngDen : ℝ) ^ 20))) := by
    intro i hi
    have hi_lt : i < 256 := by rw [Finset.mem_range] at hi; omega
    let M : ℝ := (16 / 25 : ℝ) * (70711 / 100000) * |y|
      * ((ngZ3CellNum c.k c.l i : ℝ) * (ngWHi (i + 1) : ℝ) ^ 2
        / (2240 * 10000 ^ 2 * (ngDen : ℝ) ^ 20))
    have hcell_nn : (0 : ℝ) ≤ ngZ3CellNum c.k c.l i := by
      have hc2_nn : (0 : Int) ≤ (ngCoeffs c.k c.l).2.2 := by
        rcases hk with h1 | h1 <;> rcases hl with h2 | h2 | h2 | h2 | h2 <;>
          (rw [h1, h2]; unfold ngCoeffs; decide)
      unfold ngZ3CellNum
      have h1 : 0 ≤ iabs (ngCoeffs c.k c.l).1 := by unfold iabs; omega
      have h2 : 0 ≤ iabs (ngCoeffs c.k c.l).2.1 := by unfold iabs; omega
      exact_mod_cast add_nonneg (add_nonneg
        (mul_nonneg (mul_nonneg h1 (pow_nonneg (by omega) _))
          (pow_nonneg ngDen_pos_int.le _))
        (mul_nonneg (mul_nonneg h2 (pow_nonneg (by omega) _))
          (pow_nonneg ngDen_pos_int.le _)))
        (mul_nonneg hc2_nn (pow_nonneg (by omega) _))
    have hM_nn : 0 ≤ M := by
      dsimp only [M]
      positivity
    have hi_f := (hint (ngZ i) (ngZ (i + 1)) (ngZ_nonneg i) (ngZ_mono (Nat.le_succ i))
      (ngZ_lt_one (Nat.succ_le_of_lt hi_lt)).le).abs
    have hm := intervalIntegral.integral_mono_on (ngZ_mono (Nat.le_succ i)) hi_f
      intervalIntegrable_const fun z hz ↦ (show |f z| ≤ M from ?_)
    · rw [intervalIntegral.integral_const, ngZ_sub_succ, smul_eq_mul] at hm
      exact hm.trans_eq (by dsimp only [M]; ring)
    · have hz0 : 0 ≤ z := (ngZ_nonneg i).trans hz.1
      rcases eq_or_lt_of_le hz0 with rfl | hz_pos
      · dsimp only [f]
        simp only [zero_pow (by decide : 6 ≠ 0), zero_mul, zero_div, neg_zero, Real.exp_zero,
          sub_self, mul_zero, abs_zero]
        exact hM_nn
      · have hz_lt1 : z < 1 := hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hi_lt))
        have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hz_lt1
        have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
        have hu_nn : 0 ≤ z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)) := by positivity
        have h1e_nn : 0 ≤ 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
          sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu_nn))
        have hexp := one_sub_exp_neg_le_sqrt hu_nn
        have hsqrt_u : √(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))
            = (√(2 : ℝ))⁻¹ * z ^ 3 * |y| * (√(1 - z ^ 6))⁻¹ := by
          rw [Real.sqrt_div (by positivity), Real.sqrt_mul (by positivity),
            Real.sqrt_mul zero_le_two,
            show z ^ 6 = (z ^ 3) ^ 2 by ring, Real.sqrt_sq (pow_nonneg hz0 3),
            Real.sqrt_sq_eq_abs, div_eq_mul_inv, mul_inv]
          ring
        rw [hsqrt_u] at hexp
        have hz3_bd := ngZ3Cell_bound hk hl hact hz_pos hz.2
        obtain ⟨_, hw_hi⟩ := ngW_cell_bounds hi_lt hz
        dsimp only [f]
        rw [abs_mul, abs_div, abs_of_pos hs, abs_of_nonneg h1e_nn]
        have hprod1 : (|rcKz5 c.k c.l z| / √(1 - z ^ 6))
              * ((16 / 25 : ℝ) * ((√(2 : ℝ))⁻¹ * z ^ 3 * |y| * (√(1 - z ^ 6))⁻¹))
            = ((16 / 25 : ℝ) * |y|)
              * ((√(2 : ℝ))⁻¹ * (|rcKz5 c.k c.l z * z ^ 3| * ((√(1 - z ^ 6))⁻¹) ^ 2)) := by
          rw [abs_mul, abs_of_pos (pow_pos hz_pos 3), div_eq_mul_inv]; ring
        have hm1 := mul_le_mul_of_nonneg_left hexp
          (div_nonneg (abs_nonneg (rcKz5 c.k c.l z)) hs.le)
        rw [hprod1] at hm1
        have hw_sq : ((√(1 - z ^ 6))⁻¹) ^ 2 ≤ ((ngWHi (i + 1) : ℝ) / 10000) ^ 2 :=
          pow_le_pow_left₀ (by positivity) hw_hi 2
        have hm2 := mul_le_mul hz3_bd hw_sq (by positivity) (div_nonneg hcell_nn (by positivity))
        have hm3 := mul_le_mul inv_sqrt_two_le hm2 (by positivity) (by norm_num)
        have hm4 := mul_le_mul_of_nonneg_left hm3 (by positivity : (0 : ℝ) ≤ (16 / 25) * |y|)
        refine hm1.trans (hm4.trans_eq ?_)
        dsimp only [M]; ring
  have hsum_le := Finset.sum_le_sum hcell
  rw [← htel] at hsum_le
  have hrhs_eq : (∑ i ∈ Finset.range 152,
        (16 / 25 : ℝ) * (70711 / 100000) * |y|
          * ((255 / (ngDen : ℝ))
            * ((ngZ3CellNum c.k c.l i : ℝ) * (ngWHi (i + 1) : ℝ) ^ 2
              / (2240 * 10000 ^ 2 * (ngDen : ℝ) ^ 20))))
      = (16 / 25 : ℝ) * (70711 / 100000) * |y|
        * ((255 * (intSum 0 152 (fun i ↦ ngZ3CellNum c.k c.l i * (ngWHi (i + 1)) ^ 2) : ℝ))
          / (2240 * 10000 ^ 2 * (ngDen : ℝ) ^ 21)) := by
    rw [cast_intSum 0 152]
    simp only [Nat.zero_add, Int.cast_mul, Int.cast_pow, ← Finset.mul_sum, ← Finset.sum_div]
    ring
  rw [hrhs_eq] at hsum_le
  have hbs_r : 255 * (intSum 0 152 (fun i ↦ ngZ3CellNum c.k c.l i * (ngWHi (i + 1)) ^ 2) : ℝ)
      ≤ (c.bsI : ℝ) * 2240 * 10000 * (ngDen : ℝ) ^ 21 := by exact_mod_cast hbs_sum
  have hbs_div : (255 * (intSum 0 152 (fun i ↦ ngZ3CellNum c.k c.l i * (ngWHi (i + 1)) ^ 2) : ℝ))
        / (2240 * 10000 ^ 2 * (ngDen : ℝ) ^ 21)
      ≤ (c.bsI : ℝ) / 10000 := by
    rw [div_le_div_iff₀ (by positivity) (by norm_num)]
    linarith only [hbs_r]
  have hint_le : |∫ z in (0 : ℝ)..ngZ 152, f z|
      ≤ (16 / 25 : ℝ) * (70711 / 100000) * ((c.bsI : ℝ) / 10000) * |y| := by
    have hm := mul_le_mul_of_nonneg_left hbs_div
      (by positivity : (0 : ℝ) ≤ (16 / 25) * (70711 / 100000) * |y|)
    linarith only [habs_int, hsum_le, hm,
      show (16 / 25 : ℝ) * (70711 / 100000) * |y| * ((c.bsI : ℝ) / 10000)
        = (16 / 25 : ℝ) * (70711 / 100000) * ((c.bsI : ℝ) / 10000) * |y| by ring]
  rw [abs_mul, abs_of_pos (half_pos rcC_pos)]
  have hrc_hi := rcC_bounds.2
  have hbs_nn_r : (0 : ℝ) ≤ (c.bsI : ℝ) := by exact_mod_cast hbs_nn
  have hb_scale_r : (797885 : ℝ) * 16 * 70711 * (c.bsI : ℝ)
      ≤ 2 * 25 * 1000000 * 100000 * (c.bI : ℝ) := by exact_mod_cast hb_scale
  have hm := mul_le_mul (by linarith only [hrc_hi] : rcC / 2 ≤ (797885 / 1000000 : ℝ) / 2)
    hint_le (abs_nonneg _) (by positivity)
  refine hm.trans ?_
  have hcoef : ((797885 / 1000000 : ℝ) / 2) * ((16 / 25 : ℝ) * (70711 / 100000)
        * ((c.bsI : ℝ) / 10000))
      ≤ (c.bI : ℝ) / 10000 := by linarith only [hb_scale_r]
  have hm2 := mul_le_mul_of_nonneg_right hcoef (abs_nonneg y)
  linarith only [hm2]

/-- **Soundness of `checkNgKernelCert`:** for each certified `(k, l)` channel, `rcGklTilde k l y`
differs from a constant center by at most `(aI / 10000) + (bI / 10000) * |y|`. -/
private theorem ngKernelCert_sound {c : NgKernelCert} (hc : checkNgKernelCert c = true)
    (hmem : c = ngCert20 ∨ c = ngCert22 ∨ c = ngCert24 ∨ c = ngCert26 ∨ c = ngCert40
      ∨ c = ngCert42 ∨ c = ngCert44 ∨ c = ngCert46 ∨ c = ngCert48) :
    ∃ cShift : ℝ, ∀ y : ℝ,
      |rcGklTilde c.k c.l y - ((if c.l = 0 then cShift else 0) + (c.cmI : ℝ) / 10000)|
        ≤ (c.aI : ℝ) / 10000 + ((c.bI : ℝ) / 10000) * |y| := by
  have hk : c.k = 2 ∨ c.k = 4 := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  have hl : c.l = 0 ∨ c.l = 2 ∨ c.l = 4 ∨ c.l = 6 ∨ c.l = 8 := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  have hact : ¬(c.k = 2 ∧ c.l = 8) := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  obtain ⟨hc_lo, hc_hi⟩ := rcC_bounds
  have hd_pos : (0 : ℝ) < (ngDen : ℝ) := ngDen_pos
  have hd17 : (0 : ℝ) < (ngDen : ℝ) ^ 17 := pow_pos ngDen_pos 17
  have hd18 : (0 : ℝ) < (ngDen : ℝ) ^ 18 := pow_pos ngDen_pos 18
  unfold checkNgKernelCert at hc
  by_cases hl4 : c.l ≤ 4
  · simp only [hl4, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hc
    obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hbs0, hend0⟩, hipt0⟩, hint0⟩, ha0⟩, hb0⟩, hbs_sum⟩, hb_sc⟩, htailP⟩,
      htailN⟩, henv⟩ := hc
    have hl3 : c.l = 0 ∨ c.l = 2 ∨ c.l = 4 := by
      rcases hl with h | h | h | h | h <;> omega
    let J0 : ℝ := ∫ z in (0 : ℝ)..ngZ 152, rcKz5 c.k c.l z / √(1 - z ^ 6)
    let c0 : ℝ := 9 / (2 * (6 - (c.l : ℝ)) * (12 - (c.k : ℝ)))
    refine ⟨rcC * (c0 - J0 / 2), fun y ↦ ?_⟩
    have hlow := ngLowZ_diff_bound hk hl hact hbs0 hbs_sum hb_sc y
    -- Split `∫_0^1 (rcKz5 / √) * exp(-u)` at `ngZ 152` and `ngZ 256 = 255 / 256`:
    let fe : ℝ → ℝ := fun z ↦
      (rcKz5 c.k c.l z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
    let f0 : ℝ → ℝ := fun z ↦ rcKz5 c.k c.l z / √(1 - z ^ 6)
    have hife : ∀ a b : ℝ, 0 ≤ a → a ≤ b → b ≤ 1 → IntervalIntegrable fe volume a b :=
      fun a b ha hab hb ↦ intervalIntegrable_rcGklTilde_low hk hl3 y ha hab hb
    have hif0 : ∀ a b : ℝ, 0 ≤ a → a ≤ b → b ≤ 1 → IntervalIntegrable f0 volume a b := by
      intro a b ha hab hb
      simpa [f0] using intervalIntegrable_rcGklTilde_low hk hl3 0 ha hab hb
    have hsplit1 : ∫ z in (0 : ℝ)..1, fe z
        = (∫ z in (0 : ℝ)..ngZ 152, fe z) + (∫ z in ngZ 152..1, fe z) :=
      (intervalIntegral.integral_add_adjacent_intervals
        (hife 0 (ngZ 152) le_rfl (ngZ_nonneg 152) (ngZ_lt_one (by decide)).le)
        (hife (ngZ 152) 1 (ngZ_nonneg 152) (ngZ_lt_one (by decide)).le le_rfl)).symm
    have hdiff_id : ∫ z in (0 : ℝ)..ngZ 152, fe z
        = J0 - ∫ z in (0 : ℝ)..ngZ 152,
            (rcKz5 c.k c.l z / √(1 - z ^ 6))
              * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
      have hi_a := hif0 0 (ngZ 152) le_rfl (ngZ_nonneg 152) (ngZ_lt_one (by decide)).le
      have hi_b := hife 0 (ngZ 152) le_rfl (ngZ_nonneg 152) (ngZ_lt_one (by decide)).le
      have hsub := intervalIntegral.integral_sub hi_a hi_b
      have hcongr : ∫ z in (0 : ℝ)..ngZ 152, (f0 z - fe z)
          = ∫ z in (0 : ℝ)..ngZ 152,
              (rcKz5 c.k c.l z / √(1 - z ^ 6))
                * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) :=
        intervalIntegral.integral_congr fun z _ ↦ by dsimp only [f0, fe]; ring
      rw [hcongr] at hsub
      dsimp only [J0, f0] at hsub ⊢
      linarith only [hsub]
    have hrc_eq : rcGklTilde c.k c.l y
        = rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2)
          + (rcC / 2) * ∫ z in (0 : ℝ)..ngZ 152,
              (rcKz5 c.k c.l z / √(1 - z ^ 6))
                * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
      unfold rcGklTilde
      simp only [hl4, ↓reduceIte]
      change 9 * rcC / (2 * (6 - (c.l : ℝ)) * (12 - (c.k : ℝ)))
        - (rcC / 2) * ∫ z in (0 : ℝ)..1, fe z = _
      rw [hsplit1, hdiff_id]
      dsimp only [c0]; ring
    -- Bound `∫ z in ngZ 152..1, fe z ∈ [-(intI / 10000), iptI / 10000]`:
    have hsplit_tail : ∫ z in ngZ 152..1, fe z
        = (∑ k ∈ Finset.range 104, ∫ z in ngZ (152 + k)..ngZ (152 + k + 1), fe z)
          + ∫ z in (255 / 256 : ℝ)..1, fe z := by
      have h1 := (intervalIntegral.integral_add_adjacent_intervals
        (hife (ngZ 152) (ngZ 256) (ngZ_nonneg 152) (ngZ_mono (by decide))
          (ngZ_lt_one le_rfl).le)
        (hife (ngZ 256) 1 (ngZ_nonneg 256) (ngZ_lt_one le_rfl).le le_rfl)).symm
      have h2 := sum_integral_ngZ 152 104 fun k hk ↦
        hife (ngZ (152 + k)) (ngZ (152 + k + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
          (ngZ_lt_one (by omega)).le
      rw [show 152 + 104 = 256 from rfl] at h2
      rw [h1, h2, ngZ_256]
    have htail_hi : ∫ z in ngZ 152..1, fe z ≤ (c.iptI : ℝ) / 10000 := by
      have hmesh : ∑ k ∈ Finset.range 104, ∫ z in ngZ (152 + k)..ngZ (152 + k + 1), fe z
          ≤ (255 / (ngDen : ℝ)) * ∑ k ∈ Finset.range 104,
              (imax0 (ngPolyHiNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
                / (2240 * 10000 * (ngDen : ℝ) ^ 17) := by
        rw [Finset.mul_sum]
        refine Finset.sum_le_sum fun k hk_mem ↦ ?_
        have hk_lt : 152 + k < 256 := by rw [Finset.mem_range] at hk_mem; omega
        let C : ℝ := (imax0 (ngPolyHiNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
          / (2240 * 10000 * (ngDen : ℝ) ^ 17)
        have hm := intervalIntegral.integral_mono_on (ngZ_mono (Nat.le_succ _))
          (hife (ngZ (152 + k)) (ngZ (152 + k + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
            (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)).le)
          intervalIntegrable_const fun z hz ↦ (show fe z ≤ C from ?_)
        · rw [intervalIntegral.integral_const, ngZ_sub_succ, smul_eq_mul] at hm
          exact hm
        · obtain ⟨_, hp_hi⟩ := ngPolyCell_bounds hk hl3 hz
          obtain ⟨_, hw_hi⟩ := ngW_cell_bounds hk_lt hz
          have hp : 0 < 1 - z ^ 6 :=
            one_sub_z6_pos ((ngZ_nonneg _).trans hz.1)
              (hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)))
          have hexp_le1 : Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
            Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
          have hexp_nn : 0 ≤ Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
            (Real.exp_pos _).le
          have hp_max : rcKz5 c.k c.l z
              ≤ (imax0 (ngPolyHiNum c.k c.l (152 + k)) : ℝ) / (2240 * (ngDen : ℝ) ^ 17) :=
            hp_hi.trans (div_le_div_of_nonneg_right (le_cast_imax0 _) (by positivity))
          have hm1 : rcKz5 c.k c.l z / √(1 - z ^ 6)
              ≤ ((imax0 (ngPolyHiNum c.k c.l (152 + k)) : ℝ) / (2240 * (ngDen : ℝ) ^ 17))
                * ((ngWHi (152 + k + 1) : ℝ) / 10000) := by
            rw [div_eq_mul_inv]
            exact mul_le_mul hp_max hw_hi (by positivity)
              (div_nonneg (cast_imax0_nonneg _) (by positivity))
          dsimp only [fe, C]
          exact (mul_le_mul hm1 hexp_le1 hexp_nn
            (mul_nonneg (div_nonneg (cast_imax0_nonneg _) (by positivity))
              (div_nonneg (ngW_point_bounds (Nat.succ_le_of_lt hk_lt)).2.1
                (by norm_num)))).trans_eq (by ring)
      have hend_int : ∫ z in (255 / 256 : ℝ)..1, fe z
          ≤ (5 / 96 : ℝ) * ((c.endI : ℝ) / 2240) := by
        have hi_w := (intervalIntegrable_inv_sqrt_one_sub_z6
          (a := 255 / 256) (b := 1) (by norm_num) (by norm_num) le_rfl).const_mul
          ((c.endI : ℝ) / 2240)
        have hm := intervalIntegral.integral_mono_on (by norm_num)
          (hife (255 / 256) 1 (by norm_num) (by norm_num) le_rfl) hi_w fun z hz ↦ ?_
        · rw [intervalIntegral.integral_const_mul] at hm
          have hend_nn : (0 : ℝ) ≤ (c.endI : ℝ) / 2240 :=
            div_nonneg (by exact_mod_cast hend0) (by norm_num)
          exact hm.trans ((mul_le_mul_of_nonneg_left tail_inv_sqrt_one_sub_z6_le hend_nn).trans_eq
            (mul_comm _ _))
        · rcases eq_or_lt_of_le hz.2 with rfl | hlt
          · dsimp only [fe]; simp
          · obtain ⟨_, he_hi⟩ := ngTailEnd_bounds hmem hz
            have hz0 : 0 ≤ z := le_trans (by norm_num) hz.1
            have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
            have hexp_le1 : Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
              Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
            have hkz_le : rcKz5 c.k c.l z ≤ (c.endI : ℝ) / 2240 := by linarith only [he_hi]
            dsimp only [fe]
            rw [div_eq_mul_inv]
            have hm1 := mul_le_mul_of_nonneg_right hkz_le (by positivity : 0 ≤ (√(1 - z ^ 6))⁻¹)
            exact (mul_le_mul hm1 hexp_le1 (Real.exp_pos _).le
              (mul_nonneg (div_nonneg (by exact_mod_cast hend0) (by norm_num))
                (by positivity))).trans_eq (mul_one _)
      have htailP_r : 96 * 255 * (intSum 152 104
            (fun i ↦ imax0 (ngPolyHiNum c.k c.l i) * ngWHi (i + 1)) : ℝ)
          + 5 * (c.endI : ℝ) * 10000 * (ngDen : ℝ) ^ 18
        ≤ (c.iptI : ℝ) * 96 * 2240 * (ngDen : ℝ) ^ 18 := by exact_mod_cast htailP
      rw [cast_intSum 152 104] at htailP_r
      simp only [Int.cast_mul, ← Finset.sum_div] at htailP_r hmesh
      rw [hsplit_tail]
      have hcomb : (255 / (ngDen : ℝ)) * ((∑ k ∈ Finset.range 104,
            (imax0 (ngPolyHiNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ))
              / (2240 * 10000 * (ngDen : ℝ) ^ 17))
          + (5 / 96 : ℝ) * ((c.endI : ℝ) / 2240) ≤ (c.iptI : ℝ) / 10000 := by
        rw [div_mul_div_comm, show (ngDen : ℝ) * (2240 * 10000 * (ngDen : ℝ) ^ 17)
          = 2240 * 10000 * (ngDen : ℝ) ^ 18 by ring]
        have hmul := div_le_div_of_nonneg_right htailP_r
          (by positivity : (0 : ℝ) ≤ 96 * 2240 * 10000 * (ngDen : ℝ) ^ 18)
        refine (le_of_eq_of_le ?_ hmul).trans_eq ?_
        · field_simp [hd18.ne']
        · field_simp [hd18.ne']
      linarith only [hmesh, hend_int, hcomb]
    have htail_lo : -((c.intI : ℝ) / 10000) ≤ ∫ z in ngZ 152..1, fe z := by
      by_cases hl_eq4 : c.l = 4
      · simp only [hl_eq4, ↓reduceIte, decide_eq_true_eq] at htailN
        rw [htailN]; simp only [Int.cast_zero, zero_div, neg_zero]
        refine intervalIntegral.integral_nonneg (ngZ_lt_one (by decide)).le fun z hz ↦ ?_
        rcases eq_or_lt_of_le hz.2 with rfl | _
        · dsimp only [fe]; simp
        · have hz_pos : 0 < z := (ngZ_pos (by decide)).trans_le hz.1
          have hkz_nn := rcKz5_nonneg hk (Or.inl hl_eq4) hz_pos hz.2
          dsimp only [fe]; positivity
      · simp only [hl_eq4, ↓reduceIte, decide_eq_true_eq] at htailN
        have hend_nn : 0 ≤ ∫ z in (255 / 256 : ℝ)..1, fe z := by
          refine intervalIntegral.integral_nonneg (by norm_num) fun z hz ↦ ?_
          rcases eq_or_lt_of_le hz.2 with rfl | _
          · dsimp only [fe]; simp
          · obtain ⟨he_nn, _⟩ := ngTailEnd_bounds hmem hz
            dsimp only [fe]; positivity
        have hmesh : -((255 / (ngDen : ℝ)) * ∑ k ∈ Finset.range 104,
              (imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
                / (2240 * 10000 * (ngDen : ℝ) ^ 17))
            ≤ ∑ k ∈ Finset.range 104, ∫ z in ngZ (152 + k)..ngZ (152 + k + 1), fe z := by
          rw [Finset.mul_sum, ← Finset.sum_neg_distrib]
          refine Finset.sum_le_sum fun k hk_mem ↦ ?_
          have hk_lt : 152 + k < 256 := by rw [Finset.mem_range] at hk_mem; omega
          let C : ℝ := -((imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
            / (2240 * 10000 * (ngDen : ℝ) ^ 17))
          have hm := intervalIntegral.integral_mono_on (ngZ_mono (Nat.le_succ _))
            intervalIntegrable_const
            (hife (ngZ (152 + k)) (ngZ (152 + k + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
              (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)).le)
            fun z hz ↦ (show C ≤ fe z from ?_)
          · rw [intervalIntegral.integral_const, ngZ_sub_succ, smul_eq_mul] at hm
            dsimp only [C] at hm
            linarith only [hm]
          · obtain ⟨hp_lo, _⟩ := ngPolyCell_bounds hk hl3 hz
            obtain ⟨_, hw_hi⟩ := ngW_cell_bounds hk_lt hz
            have hp : 0 < 1 - z ^ 6 :=
              one_sub_z6_pos ((ngZ_nonneg _).trans hz.1)
                (hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)))
            have hexp_le1 : Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
              Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
            have hexp_nn : 0 ≤ Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
              (Real.exp_pos _).le
            have hn_le : -rcKz5 c.k c.l z
                ≤ (imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) / (2240 * (ngDen : ℝ) ^ 17) := by
              have h1 : -rcKz5 c.k c.l z
                  ≤ ((-ngPolyLoNum c.k c.l (152 + k) : Int) : ℝ) / (2240 * (ngDen : ℝ) ^ 17) := by
                push_cast; rw [neg_div]; exact neg_le_neg hp_lo
              exact h1.trans (div_le_div_of_nonneg_right (le_cast_imax0 _) (by positivity))
            have hm1 : (-rcKz5 c.k c.l z) / √(1 - z ^ 6)
                ≤ ((imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) / (2240 * (ngDen : ℝ) ^ 17))
                  * ((ngWHi (152 + k + 1) : ℝ) / 10000) := by
              rw [div_eq_mul_inv]
              exact mul_le_mul hn_le hw_hi (by positivity)
                (div_nonneg (cast_imax0_nonneg _) (by positivity))
            have hm2 := mul_le_mul hm1 hexp_le1 hexp_nn
              (mul_nonneg (div_nonneg (cast_imax0_nonneg _) (by positivity))
                (div_nonneg (ngW_point_bounds (Nat.succ_le_of_lt hk_lt)).2.1 (by norm_num)))
            dsimp only [fe, C]
            linarith only [hm2, show ((-rcKz5 c.k c.l z) / √(1 - z ^ 6))
              * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
              = -((rcKz5 c.k c.l z / √(1 - z ^ 6))
                * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) by ring,
              show ((imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) / (2240 * (ngDen : ℝ) ^ 17))
                * ((ngWHi (152 + k + 1) : ℝ) / 10000) * 1
              = (imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
                / (2240 * 10000 * (ngDen : ℝ) ^ 17) by ring]
        have htailN_r : 255 * (intSum 152 104
              (fun i ↦ imax0 (-ngPolyLoNum c.k c.l i) * ngWHi (i + 1)) : ℝ)
            ≤ (c.intI : ℝ) * 2240 * (ngDen : ℝ) ^ 18 := by exact_mod_cast htailN
        rw [cast_intSum 152 104] at htailN_r
        simp only [Int.cast_mul, ← Finset.sum_div] at htailN_r hmesh
        have hcomb : (255 / (ngDen : ℝ)) * ((∑ k ∈ Finset.range 104,
              (imax0 (-ngPolyLoNum c.k c.l (152 + k)) : ℝ) * (ngWHi (152 + k + 1) : ℝ))
                / (2240 * 10000 * (ngDen : ℝ) ^ 17)) ≤ (c.intI : ℝ) / 10000 := by
          rw [div_mul_div_comm, show (ngDen : ℝ) * (2240 * 10000 * (ngDen : ℝ) ^ 17)
            = 2240 * 10000 * (ngDen : ℝ) ^ 18 by ring]
          have hmul := div_le_div_of_nonneg_right htailN_r
            (by positivity : (0 : ℝ) ≤ 2240 * 10000 * (ngDen : ℝ) ^ 18)
          refine (le_of_eq_of_le ?_ hmul).trans_eq ?_
          · field_simp [hd18.ne']
          · field_simp [hd18.ne']
        rw [hsplit_tail]
        linarith only [hmesh, hend_nn, hcomb]
    -- Finish `c.l = 2 ∨ c.l = 4` vs `c.l = 0`:
    by_cases hl24 : c.l = 2 ∨ c.l = 4
    · simp only [hl24, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at henv
      have hl0_false : c.l ≠ 0 := by rcases hl24 with h | h <;> omega
      simp only [hl0_false, ↓reduceIte, zero_add]
      obtain ⟨⟨⟨hj0_lo, hj0_hi⟩, hcm_lo⟩, hcm_hi⟩ := henv
      -- Bound `J0 ∈ [j0LoI / 10000, j0HiI / 10000]`:
      have hJ0_tel : J0 = ∑ i ∈ Finset.range 152, ∫ z in ngZ i..ngZ (i + 1), f0 z := by
        dsimp only [J0]; rw [← ngZ_zero]
        simpa only [Nat.zero_add] using sum_integral_ngZ 0 152 fun i hi ↦ by
          simp only [Nat.zero_add]
          exact hif0 _ _ (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _)) (ngZ_lt_one (by omega)).le
      have hJ0_bounds : (c.j0LoI : ℝ) / 10000 ≤ J0 ∧ J0 ≤ (c.j0HiI : ℝ) / 10000 := by
        have hlo_sum : (255 / (ngDen : ℝ)) * ∑ i ∈ Finset.range 152,
              (((let p := ngPolyLoNum c.k c.l i
                p * (if 0 ≤ p then ngWLo i else ngWHi (i + 1))) : Int) : ℝ)
                / (2240 * 10000 * (ngDen : ℝ) ^ 17)
            ≤ ∑ i ∈ Finset.range 152, ∫ z in ngZ i..ngZ (i + 1), f0 z := by
          rw [Finset.mul_sum]
          refine Finset.sum_le_sum fun i hi ↦ ?_
          have hi_lt : i < 256 := by rw [Finset.mem_range] at hi; omega
          let C : ℝ := (((let p := ngPolyLoNum c.k c.l i
            p * (if 0 ≤ p then ngWLo i else ngWHi (i + 1))) : Int) : ℝ)
            / (2240 * 10000 * (ngDen : ℝ) ^ 17)
          have hm := intervalIntegral.integral_mono_on (ngZ_mono (Nat.le_succ _))
            intervalIntegrable_const
            (hif0 (ngZ i) (ngZ (i + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
              (ngZ_lt_one (Nat.succ_le_of_lt hi_lt)).le)
            fun z hz ↦ (show C ≤ f0 z from ?_)
          · rw [intervalIntegral.integral_const, ngZ_sub_succ, smul_eq_mul] at hm
            exact hm
          · obtain ⟨hp_lo, _⟩ := ngPolyCell_bounds hk hl3 hz
            obtain ⟨hw_lo, hw_hi⟩ := ngW_cell_bounds hi_lt hz
            have hp : 0 < 1 - z ^ 6 :=
              one_sub_z6_pos ((ngZ_nonneg _).trans hz.1)
                (hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hi_lt)))
            dsimp only [f0, C]; rw [div_eq_mul_inv]
            have hm1 := mul_le_mul_of_nonneg_right hp_lo (by positivity : 0 ≤ (√(1 - z ^ 6))⁻¹)
            by_cases hp0 : 0 ≤ ngPolyLoNum c.k c.l i
            · simp only [hp0, ↓reduceIte, Int.cast_mul]
              have hp0_r : (0 : ℝ) ≤ (ngPolyLoNum c.k c.l i : ℝ) := by exact_mod_cast hp0
              have hm2 := mul_le_mul_of_nonneg_left hw_lo
                (div_nonneg hp0_r (by positivity : (0 : ℝ) ≤ 2240 * (ngDen : ℝ) ^ 17))
              exact (hm2.trans hm1).trans_eq' (by ring)
            · simp only [hp0, ↓reduceIte, Int.cast_mul]
              have hp0_r : (ngPolyLoNum c.k c.l i : ℝ) ≤ 0 :=
                by exact_mod_cast (lt_of_not_ge hp0).le
              have hm2 := mul_le_mul_of_nonpos_left hw_hi
                (div_nonpos_of_nonpos_of_nonneg hp0_r
                  (by positivity : (0 : ℝ) ≤ 2240 * (ngDen : ℝ) ^ 17))
              exact (hm2.trans hm1).trans_eq' (by ring)
        have hhi_sum : ∑ i ∈ Finset.range 152, ∫ z in ngZ i..ngZ (i + 1), f0 z
            ≤ (255 / (ngDen : ℝ)) * ∑ i ∈ Finset.range 152,
                (((let p := ngPolyHiNum c.k c.l i
                  p * (if 0 ≤ p then ngWHi (i + 1) else ngWLo i)) : Int) : ℝ)
                  / (2240 * 10000 * (ngDen : ℝ) ^ 17) := by
          rw [Finset.mul_sum]
          refine Finset.sum_le_sum fun i hi ↦ ?_
          have hi_lt : i < 256 := by rw [Finset.mem_range] at hi; omega
          let C : ℝ := (((let p := ngPolyHiNum c.k c.l i
            p * (if 0 ≤ p then ngWHi (i + 1) else ngWLo i)) : Int) : ℝ)
            / (2240 * 10000 * (ngDen : ℝ) ^ 17)
          have hm := intervalIntegral.integral_mono_on (ngZ_mono (Nat.le_succ _))
            (hif0 (ngZ i) (ngZ (i + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
              (ngZ_lt_one (Nat.succ_le_of_lt hi_lt)).le)
            intervalIntegrable_const fun z hz ↦ (show f0 z ≤ C from ?_)
          · rw [intervalIntegral.integral_const, ngZ_sub_succ, smul_eq_mul] at hm
            exact hm
          · obtain ⟨_, hp_hi⟩ := ngPolyCell_bounds hk hl3 hz
            obtain ⟨hw_lo, hw_hi⟩ := ngW_cell_bounds hi_lt hz
            have hp : 0 < 1 - z ^ 6 :=
              one_sub_z6_pos ((ngZ_nonneg _).trans hz.1)
                (hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hi_lt)))
            dsimp only [f0, C]; rw [div_eq_mul_inv]
            have hm1 := mul_le_mul_of_nonneg_right hp_hi (by positivity : 0 ≤ (√(1 - z ^ 6))⁻¹)
            by_cases hp0 : 0 ≤ ngPolyHiNum c.k c.l i
            · simp only [hp0, ↓reduceIte, Int.cast_mul]
              have hp0_r : (0 : ℝ) ≤ (ngPolyHiNum c.k c.l i : ℝ) := by exact_mod_cast hp0
              have hm2 := mul_le_mul_of_nonneg_left hw_hi
                (div_nonneg hp0_r (by positivity : (0 : ℝ) ≤ 2240 * (ngDen : ℝ) ^ 17))
              exact (hm1.trans hm2).trans_eq (by ring)
            · simp only [hp0, ↓reduceIte, Int.cast_mul]
              have hp0_r : (ngPolyHiNum c.k c.l i : ℝ) ≤ 0 :=
                by exact_mod_cast (lt_of_not_ge hp0).le
              have hm2 := mul_le_mul_of_nonpos_left hw_lo
                (div_nonpos_of_nonpos_of_nonneg hp0_r
                  (by positivity : (0 : ℝ) ≤ 2240 * (ngDen : ℝ) ^ 17))
              exact (hm1.trans hm2).trans_eq (by ring)
        have hj0_lo_r : (c.j0LoI : ℝ) * 2240 * (ngDen : ℝ) ^ 18
            ≤ 255 * (intSum 0 152 (fun i ↦
              let p := ngPolyLoNum c.k c.l i
              p * (if 0 ≤ p then ngWLo i else ngWHi (i + 1))) : ℝ) := by exact_mod_cast hj0_lo
        have hj0_hi_r : 255 * (intSum 0 152 (fun i ↦
              let p := ngPolyHiNum c.k c.l i
              p * (if 0 ≤ p then ngWHi (i + 1) else ngWLo i)) : ℝ)
            ≤ (c.j0HiI : ℝ) * 2240 * (ngDen : ℝ) ^ 18 := by exact_mod_cast hj0_hi
        rw [cast_intSum 0 152] at hj0_lo_r hj0_hi_r
        simp only [Nat.zero_add, ← Finset.sum_div] at hj0_lo_r hj0_hi_r hlo_sum hhi_sum
        rw [hJ0_tel]
        constructor
        · refine le_trans ?_ hlo_sum
          rw [div_mul_div_comm, show (ngDen : ℝ) * (2240 * 10000 * (ngDen : ℝ) ^ 17)
            = 2240 * 10000 * (ngDen : ℝ) ^ 18 by ring,
            div_le_div_iff₀ (by norm_num) (by positivity)]
          linarith only [hj0_lo_r]
        · refine hhi_sum.trans ?_
          rw [div_mul_div_comm, show (ngDen : ℝ) * (2240 * 10000 * (ngDen : ℝ) ^ 17)
            = 2240 * 10000 * (ngDen : ℝ) ^ 18 by ring,
            div_le_div_iff₀ (by positivity) (by norm_num)]
          linarith only [hj0_hi_r]
      -- Combine `J0` and `I_tail_low` bounds with `hcm_lo`, `hcm_hi`:
      have hden0_pos : (0 : ℝ) < 2 * (6 - (c.l : ℝ)) * (12 - (c.k : ℝ)) := by
        rcases hk with h1 | h1 <;> rcases hl24 with h2 | h2 <;> (rw [h1, h2]; norm_num)
      set den0_r : ℝ := 2 * (6 - (c.l : ℝ)) * (12 - (c.k : ℝ))
      set rcLoNum : Int := 9 * 20000 - (2 * (6 - (c.l : Int)) * (12 - (c.k : Int)))
        * (c.j0HiI + c.iptI)
      set rcHiNum : Int := 9 * 20000 - (2 * (6 - (c.l : Int)) * (12 - (c.k : Int)))
        * (c.j0LoI - c.intI)
      have hbr_lo : (rcLoNum : ℝ) / (20000 * den0_r)
          ≤ c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2 := by
        have h1 : (rcLoNum : ℝ) / (20000 * den0_r)
            = c0 - (c.j0HiI : ℝ) / 20000 - (c.iptI : ℝ) / 20000 := by
          rw [show c0 = 9 / den0_r from rfl]
          dsimp only [rcLoNum]; push_cast
          rw [show (2 : ℝ) * (6 - (c.l : ℝ)) * (12 - (c.k : ℝ)) = den0_r from rfl]
          field_simp [hden0_pos.ne']; ring
        rw [h1]; linarith only [hJ0_bounds.2, htail_hi]
      have hbr_hi : c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2
          ≤ (rcHiNum : ℝ) / (20000 * den0_r) := by
        have h1 : (rcHiNum : ℝ) / (20000 * den0_r)
            = c0 - (c.j0LoI : ℝ) / 20000 + (c.intI : ℝ) / 20000 := by
          rw [show c0 = 9 / den0_r from rfl]
          dsimp only [rcHiNum]; push_cast
          rw [show (2 : ℝ) * (6 - (c.l : ℝ)) * (12 - (c.k : ℝ)) = den0_r from rfl]
          field_simp [hden0_pos.ne']; ring
        rw [h1]; linarith only [hJ0_bounds.1, htail_lo]
      have hval_lo : (c.cmI - c.aI : ℝ) / 10000
          ≤ rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2) := by
        have hm := mul_le_mul_of_nonneg_left hbr_lo rcC_pos.le
        refine le_trans ?_ hm
        by_cases hsign : 0 ≤ rcLoNum
        · simp only [hsign, ↓reduceIte] at hcm_lo
          have hcm_r : ((c.cmI : ℝ) - c.aI) * 2000000 * den0_r
              ≤ 797884 * (rcLoNum : ℝ) := by
            dsimp only [den0_r]; exact_mod_cast hcm_lo
          have hnn : 0 ≤ (rcLoNum : ℝ) / (20000 * den0_r) :=
            div_nonneg (by exact_mod_cast hsign) (by positivity)
          have hm2 := mul_le_mul_of_nonneg_right hc_lo hnn
          refine le_trans ?_ hm2
          rw [div_mul_div_comm, div_le_div_iff₀ (by norm_num) (by positivity)]
          linarith only [hcm_r]
        · simp only [hsign, ↓reduceIte] at hcm_lo
          have hcm_r : ((c.cmI : ℝ) - c.aI) * 2000000 * den0_r
              ≤ 797885 * (rcLoNum : ℝ) := by
            dsimp only [den0_r]; exact_mod_cast hcm_lo
          have hnp : (rcLoNum : ℝ) / (20000 * den0_r) ≤ 0 :=
            div_nonpos_of_nonpos_of_nonneg (by exact_mod_cast (lt_of_not_ge hsign).le)
              (by positivity)
          have hm2 := mul_le_mul_of_nonpos_right hc_hi hnp
          refine le_trans ?_ hm2
          rw [div_mul_div_comm, div_le_div_iff₀ (by norm_num) (by positivity)]
          linarith only [hcm_r]
      have hval_hi : rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2)
          ≤ (c.cmI + c.aI : ℝ) / 10000 := by
        have hm := mul_le_mul_of_nonneg_left hbr_hi rcC_pos.le
        refine hm.trans ?_
        by_cases hsign : 0 ≤ rcHiNum
        · simp only [hsign, ↓reduceIte] at hcm_hi
          have hcm_r : 797885 * (rcHiNum : ℝ)
              ≤ ((c.cmI : ℝ) + c.aI) * 2000000 * den0_r := by
            dsimp only [den0_r]; exact_mod_cast hcm_hi
          have hnn : 0 ≤ (rcHiNum : ℝ) / (20000 * den0_r) :=
            div_nonneg (by exact_mod_cast hsign) (by positivity)
          have hm2 := mul_le_mul_of_nonneg_right hc_hi hnn
          refine hm2.trans ?_
          rw [div_mul_div_comm, div_le_div_iff₀ (by positivity) (by norm_num)]
          linarith only [hcm_r]
        · simp only [hsign, ↓reduceIte] at hcm_hi
          have hcm_r : 797884 * (rcHiNum : ℝ)
              ≤ ((c.cmI : ℝ) + c.aI) * 2000000 * den0_r := by
            dsimp only [den0_r]; exact_mod_cast hcm_hi
          have hnp : (rcHiNum : ℝ) / (20000 * den0_r) ≤ 0 :=
            div_nonpos_of_nonpos_of_nonneg (by exact_mod_cast (lt_of_not_ge hsign).le)
              (by positivity)
          have hm2 := mul_le_mul_of_nonpos_right hc_lo hnp
          refine hm2.trans ?_
          rw [div_mul_div_comm, div_le_div_iff₀ (by positivity) (by norm_num)]
          linarith only [hcm_r]
      have hmid_abs : |rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2)
          - (c.cmI : ℝ) / 10000| ≤ (c.aI : ℝ) / 10000 := by
        rw [abs_le]
        exact ⟨by linarith only [hval_lo], by linarith only [hval_hi]⟩
      have htri := abs_add_le
        (rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2) - (c.cmI : ℝ) / 10000)
        ((rcC / 2) * ∫ z in (0 : ℝ)..ngZ 152,
          (rcKz5 c.k c.l z / √(1 - z ^ 6))
            * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))))
      have hrew : rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2)
          + (rcC / 2) * (∫ z in (0 : ℝ)..ngZ 152,
              (rcKz5 c.k c.l z / √(1 - z ^ 6))
                * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))))
          - (c.cmI : ℝ) / 10000
          = (rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2) - (c.cmI : ℝ) / 10000)
            + (rcC / 2) * ∫ z in (0 : ℝ)..ngZ 152,
                (rcKz5 c.k c.l z / √(1 - z ^ 6))
                  * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by ring
      rw [hrc_eq, hrew]
      exact htri.trans (add_le_add hmid_abs hlow)
    · simp only [hl24, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at henv
      have hl0_eq : c.l = 0 := by
        rcases hl3 with h | h | h
        · exact h
        all_goals exfalso; exact hl24 (by simp [h])
      have hite : (if c.l = 0 then rcC * (c0 - J0 / 2) else 0) = rcC * (c0 - J0 / 2) := by
        simp [hl0_eq]
      rw [hite]
      obtain ⟨hcm_lo, hcm_hi⟩ := henv
      have hcm_lo_r : ((c.cmI : ℝ) - c.aI) * 2000000 ≤ -797885 * (c.iptI : ℝ) := by
        exact_mod_cast hcm_lo
      have hcm_hi_r : 797885 * (c.intI : ℝ) ≤ ((c.cmI : ℝ) + c.aI) * 2000000 := by
        exact_mod_cast hcm_hi
      have hipt_nn : (0 : ℝ) ≤ (c.iptI : ℝ) := by exact_mod_cast hipt0
      have hint_nn : (0 : ℝ) ≤ (c.intI : ℝ) := by exact_mod_cast hint0
      have hmid_abs : |-(rcC / 2) * (∫ z in ngZ 152..1, fe z) - (c.cmI : ℝ) / 10000|
          ≤ (c.aI : ℝ) / 10000 := by
        rw [abs_le]
        have hm_hi := mul_le_mul_of_nonneg_left htail_hi (half_pos rcC_pos).le
        have hm_lo := mul_le_mul_of_nonneg_left htail_lo (half_pos rcC_pos).le
        have hc1 := mul_le_mul_of_nonneg_right hc_hi
          (div_nonneg hipt_nn (by norm_num : (0 : ℝ) ≤ 10000))
        have hc2 := mul_le_mul_of_nonneg_right hc_hi
          (div_nonneg hint_nn (by norm_num : (0 : ℝ) ≤ 10000))
        constructor <;> linarith only [hm_hi, hm_lo, hc1, hc2, hcm_lo_r, hcm_hi_r]
      rw [hrc_eq]
      have htri := abs_add_le
        (-(rcC / 2) * (∫ z in ngZ 152..1, fe z) - (c.cmI : ℝ) / 10000)
        ((rcC / 2) * ∫ z in (0 : ℝ)..ngZ 152,
          (rcKz5 c.k c.l z / √(1 - z ^ 6))
            * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))))
      have hrew : rcC * (c0 - J0 / 2 - (∫ z in ngZ 152..1, fe z) / 2)
          + (rcC / 2) * (∫ z in (0 : ℝ)..ngZ 152,
              (rcKz5 c.k c.l z / √(1 - z ^ 6))
                * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))))
          - (rcC * (c0 - J0 / 2) + (c.cmI : ℝ) / 10000)
          = (-(rcC / 2) * (∫ z in ngZ 152..1, fe z) - (c.cmI : ℝ) / 10000)
            + (rcC / 2) * ∫ z in (0 : ℝ)..ngZ 152,
                (rcKz5 c.k c.l z / √(1 - z ^ 6))
                  * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by ring
      rw [hrew]
      exact (htri.trans (add_le_add hmid_abs hlow))
  · -- High `l ∈ {6, 8}`:
    simp only [hl4, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hc
    obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hbs0, hend0⟩, hipt0⟩, _⟩, ha0⟩, hb0⟩, hbs_sum⟩, hb_sc⟩, htailP⟩,
      hcm_eq⟩, ha_sc⟩ := hc
    have hl68 : c.l = 6 ∨ c.l = 8 := by rcases hl with h | h | h | h | h <;> omega
    have hl0_ne : c.l ≠ 0 := by omega
    refine ⟨0, fun y ↦ ?_⟩
    simp only [hl0_ne, ↓reduceIte, zero_add]
    have hlow := ngLowZ_diff_bound hk hl hact hbs0 hbs_sum hb_sc y
    let fh : ℝ → ℝ := fun z ↦
      (rcKz5 c.k c.l z / √(1 - z ^ 6)) * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
    have hifh : ∀ a b : ℝ, 0 ≤ a → a ≤ b → b ≤ 1 → IntervalIntegrable fh volume a b :=
      fun a b ha hab hb ↦ intervalIntegrable_rcGklTilde_high hk hl68 y ha hab hb
    have hsplit1 : ∫ z in (0 : ℝ)..1, fh z
        = (∫ z in (0 : ℝ)..ngZ 152, fh z) + (∫ z in ngZ 152..1, fh z) :=
      (intervalIntegral.integral_add_adjacent_intervals
        (hifh 0 (ngZ 152) le_rfl (ngZ_nonneg 152) (ngZ_lt_one (by decide)).le)
        (hifh (ngZ 152) 1 (ngZ_nonneg 152) (ngZ_lt_one (by decide)).le le_rfl)).symm
    have htail_nn : 0 ≤ ∫ z in ngZ 152..1, fh z := by
      refine intervalIntegral.integral_nonneg (ngZ_lt_one (by decide)).le fun z hz ↦ ?_
      rcases eq_or_lt_of_le hz.2 with rfl | hlt
      · dsimp only [fh]; simp
      · have hz_pos : 0 < z := (ngZ_pos (by decide)).trans_le hz.1
        have hkz_nn := rcKz5_nonneg hk (Or.inr hl68) hz_pos hz.2
        have h1e_nn : 0 ≤ 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
          sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr
            (by have := one_sub_z6_pos hz_pos.le hlt; positivity)))
        dsimp only [fh]; positivity
    have hsplit_tail : ∫ z in ngZ 152..1, fh z
        = (∑ k ∈ Finset.range 104, ∫ z in ngZ (152 + k)..ngZ (152 + k + 1), fh z)
          + ∫ z in (255 / 256 : ℝ)..1, fh z := by
      have h1 := (intervalIntegral.integral_add_adjacent_intervals
        (hifh (ngZ 152) (ngZ 256) (ngZ_nonneg 152) (ngZ_mono (by decide))
          (ngZ_lt_one le_rfl).le)
        (hifh (ngZ 256) 1 (ngZ_nonneg 256) (ngZ_lt_one le_rfl).le le_rfl)).symm
      have h2 := sum_integral_ngZ 152 104 fun k hk ↦
        hifh (ngZ (152 + k)) (ngZ (152 + k + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
          (ngZ_lt_one (by omega)).le
      rw [show 152 + 104 = 256 from rfl] at h2
      rw [h1, h2, ngZ_256]
    have htail_hi : ∫ z in ngZ 152..1, fh z ≤ (c.iptI : ℝ) / 10000 := by
      have hmesh : ∑ k ∈ Finset.range 104, ∫ z in ngZ (152 + k)..ngZ (152 + k + 1), fh z
          ≤ (255 / (ngDen : ℝ)) * ∑ k ∈ Finset.range 104,
              (ngHighHiNum c.k c.l (152 + k) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
                / (2240 * 10000 * (ngDen : ℝ) ^ 17) := by
        rw [Finset.mul_sum]
        refine Finset.sum_le_sum fun k hk_mem ↦ ?_
        have hk_lt : 152 + k < 256 := by rw [Finset.mem_range] at hk_mem; omega
        let C : ℝ := (ngHighHiNum c.k c.l (152 + k) : ℝ) * (ngWHi (152 + k + 1) : ℝ)
          / (2240 * 10000 * (ngDen : ℝ) ^ 17)
        have hm := intervalIntegral.integral_mono_on (ngZ_mono (Nat.le_succ _))
          (hifh (ngZ (152 + k)) (ngZ (152 + k + 1)) (ngZ_nonneg _) (ngZ_mono (Nat.le_succ _))
            (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)).le)
          intervalIntegrable_const fun z hz ↦ (show fh z ≤ C from ?_)
        · rw [intervalIntegral.integral_const, ngZ_sub_succ, smul_eq_mul] at hm
          exact hm
        · have hz_pos : 0 < z := (ngZ_pos (by omega)).trans_le hz.1
          have hkz_nn := rcKz5_nonneg hk (Or.inr hl68) hz_pos
            (hz.2.trans (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)).le)
          have hkz_hi := ngHighCell_bound hk hl68 hact (by omega) hz
          obtain ⟨_, hw_hi⟩ := ngW_cell_bounds hk_lt hz
          have hp : 0 < 1 - z ^ 6 :=
            one_sub_z6_pos hz_pos.le (hz.2.trans_lt (ngZ_lt_one (Nat.succ_le_of_lt hk_lt)))
          have h1e_nn : 0 ≤ 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
            sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity)))
          have h1e_le1 : 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 := by
            linarith [Real.exp_pos (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))]
          have hnum_nn : 0 ≤ (ngHighHiNum c.k c.l (152 + k) : ℝ) / (2240 * (ngDen : ℝ) ^ 17) :=
            hkz_nn.trans hkz_hi
          have hm1 : rcKz5 c.k c.l z / √(1 - z ^ 6)
              ≤ ((ngHighHiNum c.k c.l (152 + k) : ℝ) / (2240 * (ngDen : ℝ) ^ 17))
                * ((ngWHi (152 + k + 1) : ℝ) / 10000) := by
            rw [div_eq_mul_inv]
            exact mul_le_mul hkz_hi hw_hi (by positivity) hnum_nn
          dsimp only [fh, C]
          exact (mul_le_mul hm1 h1e_le1 h1e_nn
            (mul_nonneg hnum_nn
              (div_nonneg (ngW_point_bounds (Nat.succ_le_of_lt hk_lt)).2.1
                (by norm_num)))).trans_eq (by ring)
      have hend_int : ∫ z in (255 / 256 : ℝ)..1, fh z
          ≤ (5 / 96 : ℝ) * ((c.endI : ℝ) / 2240) := by
        have hi_w := (intervalIntegrable_inv_sqrt_one_sub_z6
          (a := 255 / 256) (b := 1) (by norm_num) (by norm_num) le_rfl).const_mul
          ((c.endI : ℝ) / 2240)
        have hm := intervalIntegral.integral_mono_on (by norm_num)
          (hifh (255 / 256) 1 (by norm_num) (by norm_num) le_rfl) hi_w fun z hz ↦ ?_
        · rw [intervalIntegral.integral_const_mul] at hm
          have hend_nn : (0 : ℝ) ≤ (c.endI : ℝ) / 2240 :=
            div_nonneg (by exact_mod_cast hend0) (by norm_num)
          exact hm.trans ((mul_le_mul_of_nonneg_left tail_inv_sqrt_one_sub_z6_le hend_nn).trans_eq
            (mul_comm _ _))
        · rcases eq_or_lt_of_le hz.2 with rfl | hlt
          · dsimp only [fh]; simp
          · obtain ⟨_, he_hi⟩ := ngTailEnd_bounds hmem hz
            have hz0 : 0 ≤ z := le_trans (by norm_num) hz.1
            have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
            have h1e_nn : 0 ≤ 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
              sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity)))
            have h1e_le1 : 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 := by
              linarith [Real.exp_pos (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))]
            have hkz_le : rcKz5 c.k c.l z ≤ (c.endI : ℝ) / 2240 := by linarith only [he_hi]
            dsimp only [fh]; rw [div_eq_mul_inv]
            have hm1 := mul_le_mul_of_nonneg_right hkz_le (by positivity : 0 ≤ (√(1 - z ^ 6))⁻¹)
            exact (mul_le_mul hm1 h1e_le1 h1e_nn
              (mul_nonneg (div_nonneg (by exact_mod_cast hend0) (by norm_num))
                (by positivity))).trans_eq (mul_one _)
      have htailP_r : 96 * 255 * (intSum 152 104
            (fun i ↦ ngHighHiNum c.k c.l i * ngWHi (i + 1)) : ℝ)
          + 5 * (c.endI : ℝ) * 10000 * (ngDen : ℝ) ^ 18
        ≤ (c.iptI : ℝ) * 96 * 2240 * (ngDen : ℝ) ^ 18 := by exact_mod_cast htailP
      rw [cast_intSum 152 104] at htailP_r
      simp only [Int.cast_mul, ← Finset.sum_div] at htailP_r hmesh
      rw [hsplit_tail]
      have hcomb : (255 / (ngDen : ℝ)) * ((∑ k ∈ Finset.range 104,
            (ngHighHiNum c.k c.l (152 + k) : ℝ) * (ngWHi (152 + k + 1) : ℝ))
              / (2240 * 10000 * (ngDen : ℝ) ^ 17))
          + (5 / 96 : ℝ) * ((c.endI : ℝ) / 2240) ≤ (c.iptI : ℝ) / 10000 := by
        rw [div_mul_div_comm, show (ngDen : ℝ) * (2240 * 10000 * (ngDen : ℝ) ^ 17)
          = 2240 * 10000 * (ngDen : ℝ) ^ 18 by ring]
        have hmul := div_le_div_of_nonneg_right htailP_r
          (by positivity : (0 : ℝ) ≤ 96 * 2240 * 10000 * (ngDen : ℝ) ^ 18)
        refine (le_of_eq_of_le ?_ hmul).trans_eq ?_
        · field_simp [hd18.ne']
        · field_simp [hd18.ne']
      linarith only [hmesh, hend_int, hcomb]
    have ha_sc_r : (797885 : ℝ) * (c.iptI : ℝ) ≤ 4000000 * (c.aI : ℝ) := by exact_mod_cast ha_sc
    have ha_nn : (0 : ℝ) ≤ (c.aI : ℝ) := by exact_mod_cast ha0
    have hipt_nn : (0 : ℝ) ≤ (c.iptI : ℝ) := by exact_mod_cast hipt0
    have hmid_abs : |(rcC / 2) * (∫ z in ngZ 152..1, fh z) - (c.cmI : ℝ) / 10000|
        ≤ (c.aI : ℝ) / 10000 := by
      rw [hcm_eq, abs_le]
      have hm1 := mul_nonneg (half_pos rcC_pos).le htail_nn
      have hm2 := mul_le_mul_of_nonneg_left htail_hi (half_pos rcC_pos).le
      have hm3 := mul_le_mul_of_nonneg_right hc_hi
        (div_nonneg hipt_nn (by norm_num : (0 : ℝ) ≤ 10000))
      constructor <;> linarith only [hm1, hm2, hm3, ha_sc_r, ha_nn]
    have hrc_eq : rcGklTilde c.k c.l y
        = (rcC / 2) * (∫ z in (0 : ℝ)..ngZ 152, fh z)
          + (rcC / 2) * (∫ z in ngZ 152..1, fh z) := by
      unfold rcGklTilde; simp only [hl4, ↓reduceIte]
      change (rcC / 2) * ∫ z in (0 : ℝ)..1, fh z = _
      rw [hsplit1, mul_add]
    rw [hrc_eq]
    have hrew : (rcC / 2) * (∫ z in (0 : ℝ)..ngZ 152, fh z)
          + (rcC / 2) * (∫ z in ngZ 152..1, fh z) - (c.cmI : ℝ) / 10000
        = ((rcC / 2) * (∫ z in ngZ 152..1, fh z) - (c.cmI : ℝ) / 10000)
          + (rcC / 2) * (∫ z in (0 : ℝ)..ngZ 152, fh z) := by ring
    rw [hrew]
    exact (abs_add_le _ _).trans (add_le_add hmid_abs hlow)

/-! ### Part 4: Cauchy–Schwarz, Chaos Orthogonality, and 4-Slab Near-Gaussian Closure -/

private lemma integral_abs_mul_le_sqrt {d : ℕ} {f g : (Fin d → ℝ) → ℝ}
    (hf : Integrable (fun x ↦ f x ^ 2) (stdGaussian d))
    (hg : Integrable (fun x ↦ g x ^ 2) (stdGaussian d))
    (hfg : Integrable (fun x ↦ |f x * g x|) (stdGaussian d)) :
    ∫ x, |f x * g x| ∂(stdGaussian d)
      ≤ √(∫ x, f x ^ 2 ∂(stdGaussian d)) * √(∫ x, g x ^ 2 ∂(stdGaussian d)) := by
  set P := ∫ x, f x ^ 2 ∂(stdGaussian d)
  set Q := ∫ x, |f x * g x| ∂(stdGaussian d)
  set R := ∫ x, g x ^ 2 ∂(stdGaussian d)
  have hP_nn : 0 ≤ P := integral_nonneg fun x ↦ sq_nonneg _
  have hQ_nn : 0 ≤ Q := integral_nonneg fun x ↦ abs_nonneg _
  have hR_nn : 0 ≤ R := integral_nonneg fun x ↦ sq_nonneg _
  have hquad : ∀ t : ℝ, 0 ≤ t ^ 2 * P - 2 * t * Q + R := fun t ↦ by
    have hi1 : Integrable (fun x ↦ t ^ 2 * f x ^ 2) (stdGaussian d) := hf.const_mul (t ^ 2)
    have hi2 : Integrable (fun x ↦ 2 * t * |f x * g x|) (stdGaussian d) := hfg.const_mul (2 * t)
    have hi12 : Integrable (fun x ↦ t ^ 2 * f x ^ 2 - 2 * t * |f x * g x|) (stdGaussian d) :=
      hi1.sub hi2
    have hnn : 0 ≤ ∫ x, ((t * |f x| - |g x|) ^ 2) ∂(stdGaussian d) :=
      integral_nonneg fun x ↦ sq_nonneg _
    have heq : (fun x ↦ (t * |f x| - |g x|) ^ 2)
        = fun x ↦ (t ^ 2 * f x ^ 2 - 2 * t * |f x * g x|) + g x ^ 2 := by
      funext x; rw [abs_mul]; nlinarith [sq_abs (f x), sq_abs (g x)]
    rw [heq, integral_add hi12 hg, integral_sub hi1 hi2,
      integral_const_mul, integral_const_mul] at hnn
    exact hnn
  have hQ2 : Q ^ 2 ≤ P * R := by
    rcases hP_nn.eq_or_lt with hP0 | hP_pos
    · by_contra hgt
      have hQ_pos : 0 < Q := by nlinarith only [hgt, hP0, hQ_nn, hR_nn]
      have hq := hquad ((R + 1) / (2 * Q))
      rw [← hP0, mul_zero, zero_sub] at hq
      have hcancel : 2 * ((R + 1) / (2 * Q)) * Q = R + 1 := by field_simp [hQ_pos.ne']
      linarith only [hq, hcancel]
    · have hq := hquad (Q / P)
      have hm := mul_nonneg hP_pos.le hq
      have hsimp : P * ((Q / P) ^ 2 * P - 2 * (Q / P) * Q + R) = P * R - Q ^ 2 := by
        field_simp [hP_pos.ne']; ring
      linarith only [hm, hsimp]
  rw [← Real.sqrt_mul hP_nn, ← Real.sqrt_sq hQ_nn]
  exact Real.sqrt_le_sqrt hQ2

private lemma integral_poly_abs_mul_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) :
    ∫ x, |eval x P * eval x Q| ∂(stdGaussian d)
      ≤ √(gaussE d (P * P)) * √(gaussE d (Q * Q)) := by
  have hp : Integrable (fun x ↦ eval x P ^ 2) (stdGaussian d) :=
    (integrable_eval (P * P)).congr (Eventually.of_forall fun x ↦ by simp [sq])
  have hq : Integrable (fun x ↦ eval x Q ^ 2) (stdGaussian d) :=
    (integrable_eval (Q * Q)).congr (Eventually.of_forall fun x ↦ by simp [sq])
  have hpq : Integrable (fun x ↦ |eval x P * eval x Q|) (stdGaussian d) :=
    (integrable_eval (P * Q)).norm.congr (Eventually.of_forall fun x ↦ by
      dsimp only; simp [Real.norm_eq_abs])
  have hcs := integral_abs_mul_le_sqrt hp hq hpq
  have ep : (∫ x, eval x P ^ 2 ∂(stdGaussian d)) = gaussE d (P * P) := by
    rw [gaussE_apply]; exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp [sq])
  have eq : (∫ x, eval x Q ^ 2 ∂(stdGaussian d)) = gaussE d (Q * Q) := by
    rw [gaussE_apply]; exact integral_congr_ae (Eventually.of_forall fun x ↦ by simp [sq])
  rwa [ep, eq] at hcs

private lemma sqrt_gE_le_of_sq {d : ℕ} {P : MvPolynomial (Fin d) ℝ} {B : ℝ}
    (hB : 0 ≤ B) (hle : gaussE d (P * P) ≤ B ^ 2) :
    √(gaussE d (P * P)) ≤ B := by
  rw [← Real.sqrt_sq hB]
  exact Real.sqrt_le_sqrt hle

private lemma sqrt_gE_add_le {d : ℕ} {A B : MvPolynomial (Fin d) ℝ} {t1 t2 : ℝ}
    (ht1 : 0 ≤ t1) (ht2 : 0 ≤ t2)
    (hA : gaussE d (A * A) ≤ t1 ^ 2) (hB : gaussE d (B * B) ≤ t2 ^ 2) :
    √(gaussE d ((A + B) * (A + B))) ≤ t1 + t2 := by
  refine sqrt_gE_le_of_sq (add_nonneg ht1 ht2) ?_
  have hexp : gaussE d ((A + B) * (A + B))
      = gaussE d (A * A) + 2 * gaussE d (A * B) + gaussE d (B * B) := by
    rw [show (A + B) * (A + B) = A * A + 2 * (A * B) + B * B by ring,
      map_add, map_add, ofNat_mul_apply]
  have hab : gaussE d (A * B) ≤ t1 * t2 := by
    rw [gaussE_apply]
    have h1 : ∫ x, eval x (A * B) ∂(stdGaussian d)
        ≤ ∫ x, |eval x A * eval x B| ∂(stdGaussian d) := by
      refine integral_mono (integrable_eval (A * B))
        ((integrable_eval (A * B)).norm.congr (Eventually.of_forall fun x ↦ by
          dsimp only; simp [Real.norm_eq_abs])) fun x ↦ ?_
      simp only [map_mul]; exact le_abs_self _
    have h2 := integral_poly_abs_mul_le A B
    have sa := sqrt_gE_le_of_sq ht1 hA
    have sb := sqrt_gE_le_of_sq ht2 hB
    exact h1.trans (h2.trans (mul_le_mul sa sb (Real.sqrt_nonneg _) ht1))
  rw [hexp]
  nlinarith only [hA, hB, hab]

private lemma fourth_moment_cs_le {d : ℕ} {F P W : MvPolynomial (Fin d) ℝ}
    {K c t s : ℝ}
    (hF4 : gaussE d (F ^ 4) ≤ 6001 / 2000)
    (_hc_nn : 0 ≤ c) (_ht_nn : 0 ≤ t) (hs_nn : 0 ≤ s)
    (hc4 : (6001 / 2000 : ℝ) * K ≤ c ^ 4) (_hK_nn : 0 ≤ K)
    (hP4 : gaussE d (P ^ 4) ≤ K * (t ^ 2 * s) ^ 2) :
    ∫ x, |eval x (F * P) * eval x W| ∂(stdGaussian d)
      ≤ c * t * √s * √(gaussE d (W * W)) := by
  have hcs1 := integral_poly_abs_mul_le (F * P) W
  have hfp2 : gaussE d ((F * P) * (F * P)) ≤ (c * t * √s) ^ 2 := by
    have heq : gaussE d ((F * P) * (F * P))
        = ∫ x, |eval x (F * F) * eval x (P * P)| ∂(stdGaussian d) := by
      rw [gaussE_apply]
      refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
      simp only [map_mul]
      rw [abs_of_nonneg (mul_nonneg (mul_self_nonneg _) (mul_self_nonneg _))]
      ring
    rw [heq]
    have hcs2 := integral_poly_abs_mul_le (F * F) (P * P)
    have hf4' : gaussE d ((F * F) * (F * F)) ≤ 6001 / 2000 := by
      rwa [show (F * F) * (F * F) = F ^ 4 by ring]
    have hp4' : gaussE d ((P * P) * (P * P)) ≤ K * (t ^ 2 * s) ^ 2 := by
      rwa [show (P * P) * (P * P) = P ^ 4 by ring]
    have hmul : gaussE d ((F * F) * (F * F)) * gaussE d ((P * P) * (P * P))
        ≤ ((c * t * √s) ^ 2) ^ 2 := by
      have hm1 := mul_le_mul hf4' hp4' (gaussE_mul_self_nonneg _) (by norm_num)
      have hm2 := mul_le_mul_of_nonneg_right hc4 (sq_nonneg (t ^ 2 * s))
      have hpow : c ^ 4 * (t ^ 2 * s) ^ 2 = ((c * t * √s) ^ 2) ^ 2 := by
        rw [mul_pow, mul_pow, Real.sq_sqrt hs_nn]; ring
      linarith only [hm1, hm2, hpow]
    rw [← Real.sqrt_mul (gaussE_mul_self_nonneg _)] at hcs2
    refine hcs2.trans ?_
    rw [← Real.sqrt_sq (sq_nonneg (c * t * √s))]
    exact Real.sqrt_le_sqrt hmul
  have hsqrt := sqrt_gE_le_of_sq (by positivity) hfp2
  exact hcs1.trans (mul_le_mul_of_nonneg_right hsqrt (Real.sqrt_nonneg _))

/-- Channel expectation bound combining `ngKernelCert_sound` and Cauchy–Schwarz. -/
private lemma ngChannel_bound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    {s : ℝ} (hs_def : s = rcS (gaussE d) F) (hs_nn : 0 ≤ s) (hs_max : s ≤ 1 / 2000)
    {sv2 sv4 su : Int} (hsv2_nn : 0 ≤ sv2) (hsv4_nn : 0 ≤ sv4) (hsu_nn : 0 ≤ su)
    (hu2_le : gaussE d (rcU2 F * rcU2 F) ≤ ((sv2 : ℝ) / 10000) ^ 2 * s)
    (hu4_le : gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F) ≤ ((sv4 : ℝ) / 10000) ^ 2 * s)
    (hu_le : gaussE d ((gam F F - C 3) * (gam F F - C 3)) ≤ ((su : ℝ) / 10000) ^ 2 * s)
    {c : NgKernelCert} (hc : checkNgKernelCert c = true)
    (hmem : c = ngCert20 ∨ c = ngCert22 ∨ c = ngCert24 ∨ c = ngCert26 ∨ c = ngCert40
      ∨ c = ngCert42 ∨ c = ngCert44 ∨ c = ngCert46 ∨ c = ngCert48)
    {wI : Int} (_hwI_nn : 0 ≤ wI)
    (hw_le : √(gaussE d (rcWkl (gaussE d) F c.k c.l * rcWkl (gaussE d) F c.k c.l))
      ≤ ((wI : ℝ) / 10000) * s) :
    |∫ x, rcGklTilde c.k c.l (eval x F) * eval x (gam F F - C 3)
        * eval x (rcWkl (gaussE d) F c.k c.l) ∂(stdGaussian d)|
      ≤ ((ngSlabTermNum c sv2 sv4 su (25902 * sv2 + 66172 * sv4) wI : ℝ) / (10 : ℝ) ^ 16)
        * (s * √s) := by
  have hE := gaussE_isGaussianExpectation d
  have hk : c.k = 2 ∨ c.k = 4 := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  have hl : c.l = 0 ∨ c.l = 2 ∨ c.l = 4 ∨ c.l = 6 ∨ c.l = 8 := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  have haI_nn : (0 : ℝ) ≤ (c.aI : ℝ) := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (dsimp [ngCert20, ngCert22, ngCert24, ngCert26, ngCert40, ngCert42, ngCert44,
        ngCert46, ngCert48]; norm_num)
  have hbI_nn : (0 : ℝ) ≤ (c.bI : ℝ) := by
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (dsimp [ngCert20, ngCert22, ngCert24, ngCert26, ngCert40, ngCert42, ngCert44,
        ngCert46, ngCert48]; norm_num)
  obtain ⟨cShift, henv⟩ := ngKernelCert_sound hc hmem
  set U := gam F F - C 3
  set W := rcWkl (gaussE d) F c.k c.l
  set ctr : ℝ := (if c.l = 0 then cShift else 0) + (c.cmI : ℝ) / 10000
  have hi_tot : Integrable (fun x ↦ rcGklTilde c.k c.l (eval x F) * eval x U * eval x W)
      (stdGaussian d) :=
    (integrable_rcGklTilde_mul hk hl F (U * W)).congr (Eventually.of_forall fun x ↦ by
      simp only [map_mul]; ring)
  have hi_ctr : Integrable (fun x ↦ ctr * eval x (U * W)) (stdGaussian d) :=
    (integrable_eval (U * W)).const_mul ctr
  have hsplit : ∫ x, rcGklTilde c.k c.l (eval x F) * eval x U * eval x W ∂(stdGaussian d)
      = ctr * gaussE d (U * W)
        + ∫ x, (rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W) ∂(stdGaussian d) := by
    have hi_rem : Integrable (fun x ↦ (rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W))
        (stdGaussian d) := by
      refine (hi_tot.sub hi_ctr).congr (Eventually.of_forall fun x ↦ ?_)
      simp only [Pi.sub_apply, map_mul]; ring
    have heq : (fun x ↦ rcGklTilde c.k c.l (eval x F) * eval x U * eval x W)
        = fun x ↦ ctr * eval x (U * W)
          + (rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W) := by
      funext x; simp only [map_mul]; ring
    rw [heq, integral_add hi_ctr hi_rem, integral_const_mul, gaussE_apply]
  have hU_eq := hF.gam_sub_three_eq (E := gaussE d) hF2
  have hcU2 := hF.isChaosOf_rcU2 hE hF2
  have hcU4 := hF.isChaosOf_rcU4 hE hF2
  have hcW := hF.isChaosOf_rcWkl hE hF2 c.k c.l
  -- Bound the center expectation `|ctr * gaussE d (U * W)|`:
  set cAbsI : Int := if c.l = 2 ∨ c.l = 4 then iabs c.cmI else 0
  set nulI : Int := if c.l = 2 then sv2 else if c.l = 4 then sv4 else 0
  have hctr_bd : |ctr * gaussE d (U * W)|
      ≤ ((cAbsI : ℝ) / 10000) * ((nulI : ℝ) / 10000) * √s * √(gaussE d (W * W)) := by
    by_cases hl24 : c.l = 2 ∨ c.l = 4
    · have hl0_ne : c.l ≠ 0 := by rcases hl24 with h | h <;> omega
      dsimp only [ctr, cAbsI, nulI]
      simp only [hl24, hl0_ne, ↓reduceIte, zero_add]
      rw [abs_mul, abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 10000), ← cast_iabs]
      have hiabs_nn : (0 : ℝ) ≤ ((iabs c.cmI : Int) : ℝ) / 10000 :=
        div_nonneg (by rw [cast_iabs]; exact abs_nonneg _) (by norm_num)
      rcases hl24 with hl2 | hl4
      · simp only [hl2, ↓reduceIte]
        have horth4 : gaussE d (rcU4 (gaussE d) F * W) = 0 :=
          hcU4.orth hE (by omega) hcW
        have hUW : gaussE d (U * W) = gaussE d (rcU2 F * W) := by
          dsimp only [U]
          rw [hU_eq, add_mul, map_add, horth4, add_zero]
        rw [hUW]
        have hcs : |gaussE d (rcU2 F * W)|
            ≤ √(gaussE d (rcU2 F * rcU2 F)) * √(gaussE d (W * W)) := by
          rw [gaussE_apply]
          refine (abs_integral_le_integral_abs).trans ?_
          simpa only [map_mul] using integral_poly_abs_mul_le (rcU2 F) W
        have hu2_s : √(gaussE d (rcU2 F * rcU2 F)) ≤ ((sv2 : ℝ) / 10000) * √s :=
          sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast hsv2_nn) (by norm_num))
            (Real.sqrt_nonneg s)) (hu2_le.trans_eq (by rw [mul_pow, Real.sq_sqrt hs_nn]))
        have hm1 := hcs.trans (mul_le_mul_of_nonneg_right hu2_s (Real.sqrt_nonneg _))
        have hm2 := mul_le_mul_of_nonneg_left hm1 hiabs_nn
        exact hm2.trans_eq (by ring)
      · simp only [hl4, show (4 : ℕ) ≠ 2 by decide, ↓reduceIte]
        have horth2 : gaussE d (rcU2 F * W) = 0 :=
          hcU2.orth hE (by omega) hcW
        have hUW : gaussE d (U * W) = gaussE d (rcU4 (gaussE d) F * W) := by
          dsimp only [U]
          rw [hU_eq, add_mul, map_add, horth2, zero_add]
        rw [hUW]
        have hcs : |gaussE d (rcU4 (gaussE d) F * W)|
            ≤ √(gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F)) * √(gaussE d (W * W)) := by
          rw [gaussE_apply]
          refine (abs_integral_le_integral_abs).trans ?_
          simpa only [map_mul] using integral_poly_abs_mul_le (rcU4 (gaussE d) F) W
        have hu4_s : √(gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F))
            ≤ ((sv4 : ℝ) / 10000) * √s :=
          sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast hsv4_nn) (by norm_num))
            (Real.sqrt_nonneg s)) (hu4_le.trans_eq (by rw [mul_pow, Real.sq_sqrt hs_nn]))
        have hm1 := hcs.trans (mul_le_mul_of_nonneg_right hu4_s (Real.sqrt_nonneg _))
        have hm2 := mul_le_mul_of_nonneg_left hm1 hiabs_nn
        exact hm2.trans_eq (by ring)
    · have hl2_ne : c.l ≠ 2 := fun h ↦ hl24 (Or.inl h)
      have hl4_ne : c.l ≠ 4 := fun h ↦ hl24 (Or.inr h)
      have horth2 : gaussE d (rcU2 F * W) = 0 := hcU2.orth hE (Ne.symm hl2_ne) hcW
      have horth4 : gaussE d (rcU4 (gaussE d) F * W) = 0 := hcU4.orth hE (Ne.symm hl4_ne) hcW
      have hUW0 : gaussE d (U * W) = 0 := by
        dsimp only [U]
        rw [hU_eq, add_mul, map_add, horth2, horth4, add_zero]
      rw [hUW0, mul_zero, abs_zero]
      dsimp only [cAbsI]
      simp [hl24]
  -- Bound the remainder integral `|∫ (g̃ - ctr) U W|`:
  have hF4_le : gaussE d (F ^ 4) ≤ 6001 / 2000 := by
    have hrcS : rcS (gaussE d) F = gaussE d (F ^ 4) - 3 := by
      unfold rcS; rw [show F ^ 2 = F * F from sq F, hF2]; ring
    linarith only [hs_def, hs_max, hrcS]
  have hrem_bd : |∫ x, (rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W) ∂(stdGaussian d)|
      ≤ (((c.aI : ℝ) / 10000) * ((su : ℝ) / 10000)
          + ((c.bI : ℝ) / 10000)
            * (((25902 * sv2 + 66172 * sv4 : Int) : ℝ) / 100000000))
        * √s * √(gaussE d (W * W)) := by
    have hi_rem1 : Integrable (fun x ↦ (rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W))
        (stdGaussian d) :=
      (hi_tot.sub hi_ctr).congr (Eventually.of_forall fun x ↦ by
        simp only [Pi.sub_apply, map_mul]; ring)
    have hi_rem : Integrable (fun x ↦ |(rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W)|)
        (stdGaussian d) :=
      hi_rem1.norm.congr (Eventually.of_forall fun x ↦ by dsimp only; rw [Real.norm_eq_abs])
    have hi_uw : Integrable (fun x ↦ |eval x U * eval x W|) (stdGaussian d) :=
      (integrable_eval (U * W)).norm.congr (Eventually.of_forall fun x ↦ by
        dsimp only; simp [Real.norm_eq_abs])
    have hi_fu2 : Integrable (fun x ↦ |eval x (F * rcU2 F) * eval x W|) (stdGaussian d) :=
      (integrable_eval (F * rcU2 F * W)).norm.congr (Eventually.of_forall fun x ↦ by
        dsimp only; simp [Real.norm_eq_abs, mul_assoc])
    have hi_fu4 : Integrable (fun x ↦ |eval x (F * rcU4 (gaussE d) F) * eval x W|)
        (stdGaussian d) :=
      (integrable_eval (F * rcU4 (gaussE d) F * W)).norm.congr (Eventually.of_forall fun x ↦ by
        dsimp only; simp [Real.norm_eq_abs, mul_assoc])
    have hi_fu24 : Integrable (fun x ↦ |eval x (F * rcU2 F) * eval x W|
        + |eval x (F * rcU4 (gaussE d) F) * eval x W|) (stdGaussian d) := hi_fu2.add hi_fu4
    have hi_maj : Integrable (fun x ↦ ((c.aI : ℝ) / 10000) * |eval x U * eval x W|
        + ((c.bI : ℝ) / 10000) * (|eval x (F * rcU2 F) * eval x W|
          + |eval x (F * rcU4 (gaussE d) F) * eval x W|)) (stdGaussian d) :=
      (hi_uw.const_mul ((c.aI : ℝ) / 10000)).add (hi_fu24.const_mul ((c.bI : ℝ) / 10000))
    have hpt_le : ∫ x, |(rcGklTilde c.k c.l (eval x F) - ctr) * eval x (U * W)| ∂(stdGaussian d)
        ≤ ((c.aI : ℝ) / 10000) * (∫ x, |eval x U * eval x W| ∂(stdGaussian d))
          + ((c.bI : ℝ) / 10000)
            * ((∫ x, |eval x (F * rcU2 F) * eval x W| ∂(stdGaussian d))
              + (∫ x, |eval x (F * rcU4 (gaussE d) F) * eval x W| ∂(stdGaussian d))) := by
      have hm := integral_mono hi_rem hi_maj fun x ↦ ?_
      · rw [integral_add (hi_uw.const_mul _) (hi_fu24.const_mul _),
          integral_const_mul, integral_const_mul, integral_add hi_fu2 hi_fu4] at hm
        exact hm
      · dsimp only
        rw [abs_mul, show eval x (U * W) = eval x U * eval x W from map_mul _ _ _]
        have he := henv (eval x F)
        have hu_tri : |eval x U| ≤ |eval x (rcU2 F)| + |eval x (rcU4 (gaussE d) F)| := by
          dsimp only [U]; rw [hU_eq, map_add]; exact abs_add_le _ _
        have hm1 := mul_le_mul_of_nonneg_right he (abs_nonneg (eval x U * eval x W))
        rw [abs_mul (eval x U) (eval x W)] at hm1 ⊢
        have hm2 : |eval x F| * (|eval x U| * |eval x W|)
            ≤ |eval x (F * rcU2 F) * eval x W| + |eval x (F * rcU4 (gaussE d) F) * eval x W| := by
          simp only [map_mul, abs_mul]
          have hm_u := mul_le_mul_of_nonneg_left hu_tri (abs_nonneg (eval x F))
          have hm_w := mul_le_mul_of_nonneg_right hm_u (abs_nonneg (eval x W))
          linarith only [hm_w, show |eval x F| * (|eval x (rcU2 F)| + |eval x (rcU4 (gaussE d) F)|)
            * |eval x W|
            = |eval x F| * |eval x (rcU2 F)| * |eval x W|
              + |eval x F| * |eval x (rcU4 (gaussE d) F)| * |eval x W| by ring]
        have hm3 := mul_le_mul_of_nonneg_left hm2
          (div_nonneg hbI_nn (by norm_num : (0 : ℝ) ≤ 10000))
        linarith only [hm1, hm3]
    have hcs_uw : ∫ x, |eval x U * eval x W| ∂(stdGaussian d)
        ≤ ((su : ℝ) / 10000) * √s * √(gaussE d (W * W)) := by
      have h1 := integral_poly_abs_mul_le U W
      have hu_s : √(gaussE d (U * U)) ≤ ((su : ℝ) / 10000) * √s :=
        sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast hsu_nn) (by norm_num))
          (Real.sqrt_nonneg s)) (hu_le.trans_eq (by rw [mul_pow, Real.sq_sqrt hs_nn]))
      exact h1.trans (mul_le_mul_of_nonneg_right hu_s (Real.sqrt_nonneg _))
    have hcs_fu2 : ∫ x, |eval x (F * rcU2 F) * eval x W| ∂(stdGaussian d)
        ≤ (25902 / 10000 : ℝ) * ((sv2 : ℝ) / 10000) * √s * √(gaussE d (W * W)) := by
      refine fourth_moment_cs_le (K := 15) hF4_le (by norm_num)
        (div_nonneg (by exact_mod_cast hsv2_nn) (by norm_num)) hs_nn (by norm_num) (by norm_num) ?_
      exact (hcU2.pow_four_le_15 hE).trans
        (mul_le_mul_of_nonneg_left
          (pow_le_pow_left₀ (gaussE_mul_self_nonneg _) hu2_le 2) (by norm_num))
    have hcs_fu4 : ∫ x, |eval x (F * rcU4 (gaussE d) F) * eval x W| ∂(stdGaussian d)
        ≤ (66172 / 10000 : ℝ) * ((sv4 : ℝ) / 10000) * √s * √(gaussE d (W * W)) := by
      refine fourth_moment_cs_le (K := 639) hF4_le (by norm_num)
        (div_nonneg (by exact_mod_cast hsv4_nn) (by norm_num)) hs_nn (by norm_num) (by norm_num) ?_
      exact (hcU4.pow_four_le_639 hE).trans
        (mul_le_mul_of_nonneg_left
          (pow_le_pow_left₀ (gaussE_mul_self_nonneg _) hu4_le 2) (by norm_num))
    refine (abs_integral_le_integral_abs.trans hpt_le).trans ?_
    have hm_a := mul_le_mul_of_nonneg_left hcs_uw
      (div_nonneg haI_nn (by norm_num : (0 : ℝ) ≤ 10000))
    have hm_b := mul_le_mul_of_nonneg_left (add_le_add hcs_fu2 hcs_fu4)
      (div_nonneg hbI_nn (by norm_num : (0 : ℝ) ≤ 10000))
    refine (add_le_add hm_a hm_b).trans_eq ?_
    push_cast; ring
  -- Combine `hctr_bd`, `hrem_bd`, and `hw_le`:
  rw [hsplit]
  have hsum := (abs_add_le _ _).trans (add_le_add hctr_bd hrem_bd)
  have hcoef_nn : 0 ≤ (((cAbsI : ℝ) / 10000) * ((nulI : ℝ) / 10000)
      + ((c.aI : ℝ) / 10000) * ((su : ℝ) / 10000)
      + ((c.bI : ℝ) / 10000) * (((25902 * sv2 + 66172 * sv4 : Int) : ℝ) / 100000000)) * √s := by
    have hcAbs_nn : (0 : ℝ) ≤ (cAbsI : ℝ) := by
      dsimp only [cAbsI]; split_ifs
      · rw [cast_iabs]; exact abs_nonneg _
      · norm_num
    have hnul_nn : (0 : ℝ) ≤ (nulI : ℝ) := by
      dsimp only [nulI]; split_ifs
      · exact_mod_cast hsv2_nn
      · exact_mod_cast hsv4_nn
      · norm_num
    have hsfu_nn : (0 : ℝ) ≤ ((25902 * sv2 + 66172 * sv4 : Int) : ℝ) := by
      push_cast
      exact add_nonneg (mul_nonneg (by norm_num) (by exact_mod_cast hsv2_nn))
        (mul_nonneg (by norm_num) (by exact_mod_cast hsv4_nn))
    have hsu_r : (0 : ℝ) ≤ (su : ℝ) := by exact_mod_cast hsu_nn
    positivity
  have hsum_f : ((cAbsI : ℝ) / 10000) * ((nulI : ℝ) / 10000) * √s * √(gaussE d (W * W))
      + (((c.aI : ℝ) / 10000) * ((su : ℝ) / 10000)
          + ((c.bI : ℝ) / 10000) * (((25902 * sv2 + 66172 * sv4 : Int) : ℝ) / 100000000))
        * √s * √(gaussE d (W * W))
      = (((cAbsI : ℝ) / 10000) * ((nulI : ℝ) / 10000)
          + ((c.aI : ℝ) / 10000) * ((su : ℝ) / 10000)
          + ((c.bI : ℝ) / 10000) * (((25902 * sv2 + 66172 * sv4 : Int) : ℝ) / 100000000))
        * √s * √(gaussE d (W * W)) := by ring
  rw [hsum_f] at hsum
  refine hsum.trans ?_
  have hm := mul_le_mul_of_nonneg_left hw_le hcoef_nn
  refine hm.trans_eq ?_
  unfold ngSlabTermNum
  dsimp only [cAbsI, nulI]
  push_cast; ring

/-- Soundness of a single `NgSlabCert` on `q = 54 rcU(F) / s ∈ [3j/20, 3(j+1)/20]`. -/
private lemma ngSlab_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    {s : ℝ} (hs_def : s = rcS (gaussE d) F) (hs_pos : 0 < s) (hs_max : s ≤ 1 / 2000)
    {sl : NgSlabCert} (hsl : checkNgSlab sl = true)
    (hq_lo : (3 * (sl.j : ℝ)) / 20 ≤ 54 * rcU F / s)
    (hq_hi : 54 * rcU F / s ≤ (3 * ((sl.j : ℝ) + 1)) / 20) :
    ∫ x, |eval x F| ∂(stdGaussian d) < rcC := by
  have hE := gaussE_isGaussianExpectation d
  unfold checkNgSlab at hsl
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hsl
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hsv2, hsv4⟩, hsu⟩, ht222⟩, ht221⟩, ht220⟩,
    ht242⟩, ht241⟩, ht240⟩, ht444⟩, ht443⟩, ht442⟩, ht441⟩, ht440⟩,
    hv2_sq⟩, hv4_sq⟩, hu_sq⟩,
    hc222⟩, hc221⟩, hc220⟩, hc242⟩, hc241⟩, hc240⟩,
    hc444⟩, hc443⟩, hc442⟩, hc441⟩, hc440⟩, hfin⟩ := hsl
  -- Variances of `U₂`, `U₄`, and `U = U₂ + U₄`:
  set q : ℝ := 54 * rcU F / s
  change (3 * (sl.j : ℝ)) / 20 ≤ q at hq_lo
  change q ≤ (3 * ((sl.j : ℝ) + 1)) / 20 at hq_hi
  have hs_eq : s = 36 * rcM F + 54 * rcU F := hs_def.trans (hF.rcS_eq hE)
  have hu2_eq : gaussE d (rcU2 F * rcU2 F) = 2 * (1 - q) * s := by
    rw [hF.gE_rcU2_sq hE hF2]
    dsimp only [q]; field_simp [hs_pos.ne']; linarith only [hs_eq]
  have hu4_eq : gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F) = q * s := by
    rw [hF.gE_rcU4_sq hE hF2]
    dsimp only [q]; field_simp [hs_pos.ne']
  have hv2_hi : gaussE d (rcU2 F * rcU2 F) ≤ ((40 - 6 * (sl.j : ℝ)) / 20) * s := by
    rw [hu2_eq]
    exact mul_le_mul_of_nonneg_right (by linarith only [hq_lo]) hs_pos.le
  have hv4_hi : gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F)
      ≤ ((3 * ((sl.j : ℝ) + 1)) / 20) * s := by
    rw [hu4_eq]
    exact mul_le_mul_of_nonneg_right hq_hi hs_pos.le
  have hu_hi : gaussE d ((gam F F - C 3) * (gam F F - C 3))
      ≤ ((40 - 3 * (sl.j : ℝ)) / 20) * s := by
    have horth := (hF.isChaosOf_rcU2 hE hF2).orth hE (by decide) (hF.isChaosOf_rcU4 hE hF2)
    have h1 : gaussE d ((gam F F - C 3) * (gam F F - C 3))
        = gaussE d (rcU2 F * rcU2 F) + gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F) := by
      rw [hF.gam_sub_three_eq (E := gaussE d) hF2,
        show (rcU2 F + rcU4 (gaussE d) F) * (rcU2 F + rcU4 (gaussE d) F)
          = rcU2 F * rcU2 F + rcU4 (gaussE d) F * rcU4 (gaussE d) F
            + 2 * (rcU2 F * rcU4 (gaussE d) F) by ring,
        map_add, map_add, ofNat_mul_apply, horth, mul_zero, add_zero]
    rw [h1, hu2_eq, hu4_eq, show 2 * (1 - q) * s + q * s = (2 - q) * s by ring]
    exact mul_le_mul_of_nonneg_right (by linarith only [hq_lo]) hs_pos.le
  have hu2_le : gaussE d (rcU2 F * rcU2 F) ≤ ((sl.sv2 : ℝ) / 10000) ^ 2 * s := by
    refine hv2_hi.trans (mul_le_mul_of_nonneg_right ?_ hs_pos.le)
    have hr : (40 - 6 * (sl.j : ℝ)) * 100000000 ≤ 20 * (sl.sv2 : ℝ) ^ 2 := by
      exact_mod_cast hv2_sq
    linarith only [hr, show ((sl.sv2 : ℝ) / 10000) ^ 2 = (sl.sv2 : ℝ) ^ 2 / 100000000 by ring]
  have hu4_le : gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F)
      ≤ ((sl.sv4 : ℝ) / 10000) ^ 2 * s := by
    refine hv4_hi.trans (mul_le_mul_of_nonneg_right ?_ hs_pos.le)
    have hr : 3 * ((sl.j : ℝ) + 1) * 100000000 ≤ 20 * (sl.sv4 : ℝ) ^ 2 := by
      exact_mod_cast hv4_sq
    linarith only [hr, show ((sl.sv4 : ℝ) / 10000) ^ 2 = (sl.sv4 : ℝ) ^ 2 / 100000000 by ring]
  have hu_le : gaussE d ((gam F F - C 3) * (gam F F - C 3))
      ≤ ((sl.su : ℝ) / 10000) ^ 2 * s := by
    refine hu_hi.trans (mul_le_mul_of_nonneg_right ?_ hs_pos.le)
    have hr : (40 - 3 * (sl.j : ℝ)) * 100000000 ≤ 20 * (sl.su : ℝ) ^ 2 := by
      exact_mod_cast hu_sq
    linarith only [hr, show ((sl.su : ℝ) / 10000) ^ 2 = (sl.su : ℝ) ^ 2 / 100000000 by ring]
  -- Contraction helper for each `chaosProjProd jj kk rr`:
  have hcU2 := hF.isChaosOf_rcU2 hE hF2
  have hcU4 := hF.isChaosOf_rcU4 hE hF2
  have hproj_sq : ∀ {jj kk rr : ℕ} {A B : MvPolynomial (Fin d) ℝ} {vjN vkN cp tI : Int}
      (hA : IsChaosOf jj A) (hB : IsChaosOf kk B) (hrr : rr ≤ min jj kk)
      (hA_le : gaussE d (A * A) ≤ ((vjN : ℝ) / 20) * s)
      (hB_le : gaussE d (B * B) ≤ ((vkN : ℝ) / 20) * s)
      (hcp : (((jj + kk - 2 * rr).choose (jj - rr) : ℝ) ^ 2
          * (jj.factorial : ℝ) * (kk.factorial : ℝ))
          / ((rr.factorial : ℝ) ^ 2 * ((jj + kk - 2 * rr).factorial : ℝ)) = (cp : ℝ))
      (hcp_nn : (0 : ℝ) ≤ (cp : ℝ)) (hvj_nn : (0 : ℝ) ≤ (vjN : ℝ))
      (ht_sq : cp * vjN * vkN * 100000000 ≤ 400 * tI ^ 2),
      gaussE d (chaosProjProd jj kk rr A B * chaosProjProd jj kk rr A B)
        ≤ (((tI : ℝ) / 10000) * s) ^ 2 := by
    intro jj kk rr A B vjN vkN cp tI hA hB hrr hA_le hB_le hcp hcp_nn hvj_nn ht_sq
    have hnorm := chaosProjProd_norm_sq_le hE hA hB hrr
    dsimp only at hnorm
    rw [hcp] at hnorm
    have hmAB : gaussE d (A * A) * gaussE d (B * B)
        ≤ (((vjN : ℝ) / 20) * s) * (((vkN : ℝ) / 20) * s) :=
      mul_le_mul hA_le hB_le (gaussE_mul_self_nonneg _)
        (mul_nonneg (div_nonneg hvj_nn (by norm_num)) hs_pos.le)
    have hm1 : (cp : ℝ) * gaussE d (A * A) * gaussE d (B * B)
        ≤ ((cp : ℝ) * (vjN : ℝ) * (vkN : ℝ) / 400) * s ^ 2 := by
      have hm := mul_le_mul_of_nonneg_left hmAB hcp_nn
      linarith only [hm, show (cp : ℝ) * ((((vjN : ℝ) / 20) * s) * (((vkN : ℝ) / 20) * s))
        = ((cp : ℝ) * (vjN : ℝ) * (vkN : ℝ) / 400) * s ^ 2 by ring]
    have ht_r : (cp : ℝ) * (vjN : ℝ) * (vkN : ℝ) * 100000000 ≤ 400 * (tI : ℝ) ^ 2 := by
      exact_mod_cast ht_sq
    have hcoef : (cp : ℝ) * (vjN : ℝ) * (vkN : ℝ) / 400 ≤ ((tI : ℝ) / 10000) ^ 2 := by
      linarith only [ht_r, show ((tI : ℝ) / 10000) ^ 2 = (tI : ℝ) ^ 2 / 100000000 by ring]
    exact hnorm.trans (hm1.trans
      ((mul_le_mul_of_nonneg_right hcoef (sq_nonneg s)).trans_eq (by ring)))
  have hv2N_nn : (0 : ℝ) ≤ ((40 - 6 * (sl.j : Int) : Int) : ℝ) := by
    push_cast
    have hnn := (gaussE_mul_self_nonneg (rcU2 F)).trans hv2_hi
    nlinarith only [hnn, hs_pos]
  have hv4N_nn : (0 : ℝ) ≤ ((3 * ((sl.j : Int) + 1) : Int) : ℝ) := by
    push_cast; positivity
  have hv2_cast : gaussE d (rcU2 F * rcU2 F)
      ≤ (((40 - 6 * (sl.j : Int) : Int) : ℝ) / 20) * s := by push_cast; exact hv2_hi
  have hv4_cast : gaussE d (rcU4 (gaussE d) F * rcU4 (gaussE d) F)
      ≤ (((3 * ((sl.j : Int) + 1) : Int) : ℝ) / 20) * s := by push_cast; exact hv4_hi
  have b222 := hproj_sq hcU2 hcU2 (rr := 2) (by decide) hv2_cast hv2_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv2N_nn hc222
  have b221 := hproj_sq hcU2 hcU2 (rr := 1) (by decide) hv2_cast hv2_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv2N_nn hc221
  have b220 := hproj_sq hcU2 hcU2 (rr := 0) (by decide) hv2_cast hv2_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv2N_nn hc220
  have b242 := hproj_sq hcU2 hcU4 (rr := 2) (by decide) hv2_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv2N_nn hc242
  have b241 := hproj_sq hcU2 hcU4 (rr := 1) (by decide) hv2_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv2N_nn hc241
  have b240 := hproj_sq hcU2 hcU4 (rr := 0) (by decide) hv2_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv2N_nn hc240
  have b444 := hproj_sq hcU4 hcU4 (rr := 4) (by decide) hv4_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv4N_nn hc444
  have b443 := hproj_sq hcU4 hcU4 (rr := 3) (by decide) hv4_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv4N_nn hc443
  have b442 := hproj_sq hcU4 hcU4 (rr := 2) (by decide) hv4_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv4N_nn hc442
  have b441 := hproj_sq hcU4 hcU4 (rr := 1) (by decide) hv4_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv4N_nn hc441
  have b440 := hproj_sq hcU4 hcU4 (rr := 0) (by decide) hv4_cast hv4_cast
    (by norm_num [Nat.factorial, Nat.choose]) (by norm_num) hv4N_nn hc440
  -- Bound the 9 active `(k, l)` channels:
  have ch20 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert20_ok (Or.inl rfl) ht222
    (sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast ht222) (by norm_num)) hs_pos.le)
      b222)
  have ch22 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert22_ok (Or.inr (Or.inl rfl)) (add_nonneg ht221 ht242)
    ((sqrt_gE_add_le (mul_nonneg (div_nonneg (by exact_mod_cast ht221) (by norm_num)) hs_pos.le)
      (mul_nonneg (div_nonneg (by exact_mod_cast ht242) (by norm_num)) hs_pos.le) b221 b242)
      |>.trans_eq (by push_cast; ring))
  have ch24 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert24_ok (Or.inr (Or.inr (Or.inl rfl))) (add_nonneg ht220 ht241)
    ((sqrt_gE_add_le (mul_nonneg (div_nonneg (by exact_mod_cast ht220) (by norm_num)) hs_pos.le)
      (mul_nonneg (div_nonneg (by exact_mod_cast ht241) (by norm_num)) hs_pos.le) b220 b241)
      |>.trans_eq (by push_cast; ring))
  have ch26 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert26_ok (Or.inr (Or.inr (Or.inr (Or.inl rfl)))) ht240
    (sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast ht240) (by norm_num)) hs_pos.le)
      b240)
  have ch40 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert40_ok (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))) ht444
    (sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast ht444) (by norm_num)) hs_pos.le)
      b444)
  have ch42 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert42_ok (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))))
    (add_nonneg ht242 ht443)
    ((sqrt_gE_add_le (mul_nonneg (div_nonneg (by exact_mod_cast ht242) (by norm_num)) hs_pos.le)
      (mul_nonneg (div_nonneg (by exact_mod_cast ht443) (by norm_num)) hs_pos.le) b242 b443)
      |>.trans_eq (by push_cast; ring))
  have ch44 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert44_ok (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl)))))))
    (add_nonneg ht241 ht442)
    ((sqrt_gE_add_le (mul_nonneg (div_nonneg (by exact_mod_cast ht241) (by norm_num)) hs_pos.le)
      (mul_nonneg (div_nonneg (by exact_mod_cast ht442) (by norm_num)) hs_pos.le) b241 b442)
      |>.trans_eq (by push_cast; ring))
  have ch46 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert46_ok (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))))))
    (add_nonneg ht240 ht441)
    ((sqrt_gE_add_le (mul_nonneg (div_nonneg (by exact_mod_cast ht240) (by norm_num)) hs_pos.le)
      (mul_nonneg (div_nonneg (by exact_mod_cast ht441) (by norm_num)) hs_pos.le) b240 b441)
      |>.trans_eq (by push_cast; ring))
  have ch48 := ngChannel_bound hF hF2 hs_def hs_pos.le hs_max hsv2 hsv4 hsu hu2_le hu4_le hu_le
    ngCert48_ok (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl)))))))) ht440
    (sqrt_gE_le_of_sq (mul_nonneg (div_nonneg (by exact_mod_cast ht440) (by norm_num)) hs_pos.le)
      b440)
  -- Expand the 10-term double sum in `Chaos3.abs_first_moment_two_step_eq`:
  have htwo := hF.abs_first_moment_two_step_eq hF2
  rw [← hs_def] at htwo
  let termFn : ℕ → ℕ → ℝ := fun k l ↦
    ∫ x, rcGklTilde k l (eval x F) * eval x (gam F F - C 3)
      * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d)
  have h28_zero : termFn 2 8 = 0 := by
    dsimp only [termFn]; simp [rcWkl]
  have hsum_exp : (∑ k ∈ ({2, 4} : Finset ℕ), ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), termFn k l)
      = termFn 2 0 + termFn 2 2 + termFn 2 4 + termFn 2 6
        + termFn 4 0 + termFn 4 2 + termFn 4 4 + termFn 4 6 + termFn 4 8 := by
    simp only [Finset.sum_insert (by decide : (2 : ℕ) ∉ ({4} : Finset ℕ)),
      Finset.sum_singleton,
      Finset.sum_insert (by decide : (0 : ℕ) ∉ ({2, 4, 6, 8} : Finset ℕ)),
      Finset.sum_insert (by decide : (2 : ℕ) ∉ ({4, 6, 8} : Finset ℕ)),
      Finset.sum_insert (by decide : (4 : ℕ) ∉ ({6, 8} : Finset ℕ)),
      Finset.sum_insert (by decide : (6 : ℕ) ∉ ({8} : Finset ℕ)),
      h28_zero]
    ring
  change ∫ x, |eval x F| ∂(stdGaussian d)
    = rcC * (1 - s / 24 + (gaussE d (F ^ 6) - 15 - 15 * s) / 240)
      - (1 / 27 : ℝ) * ∑ k ∈ ({2, 4} : Finset ℕ), ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), termFn k l
    at htwo
  rw [hsum_exp] at htwo
  set sfuNum : Int := 25902 * sl.sv2 + 66172 * sl.sv4
  set totNum : Int :=
    ngSlabTermNum ngCert20 sl.sv2 sl.sv4 sl.su sfuNum sl.t222
      + ngSlabTermNum ngCert22 sl.sv2 sl.sv4 sl.su sfuNum (sl.t221 + sl.t242)
      + ngSlabTermNum ngCert24 sl.sv2 sl.sv4 sl.su sfuNum (sl.t220 + sl.t241)
      + ngSlabTermNum ngCert26 sl.sv2 sl.sv4 sl.su sfuNum sl.t240
      + ngSlabTermNum ngCert40 sl.sv2 sl.sv4 sl.su sfuNum sl.t444
      + ngSlabTermNum ngCert42 sl.sv2 sl.sv4 sl.su sfuNum (sl.t242 + sl.t443)
      + ngSlabTermNum ngCert44 sl.sv2 sl.sv4 sl.su sfuNum (sl.t241 + sl.t442)
      + ngSlabTermNum ngCert46 sl.sv2 sl.sv4 sl.su sfuNum (sl.t240 + sl.t441)
      + ngSlabTermNum ngCert48 sl.sv2 sl.sv4 sl.su sfuNum sl.t440
  have hsum_neg : -(termFn 2 0 + termFn 2 2 + termFn 2 4 + termFn 2 6
        + termFn 4 0 + termFn 4 2 + termFn 4 4 + termFn 4 6 + termFn 4 8)
      ≤ ((totNum : ℝ) / (10 : ℝ) ^ 16) * (s * √s) := by
    have l20 := (neg_le_abs (termFn 2 0)).trans ch20
    have l22 := (neg_le_abs (termFn 2 2)).trans ch22
    have l24 := (neg_le_abs (termFn 2 4)).trans ch24
    have l26 := (neg_le_abs (termFn 2 6)).trans ch26
    have l40 := (neg_le_abs (termFn 4 0)).trans ch40
    have l42 := (neg_le_abs (termFn 4 2)).trans ch42
    have l44 := (neg_le_abs (termFn 4 4)).trans ch44
    have l46 := (neg_le_abs (termFn 4 6)).trans ch46
    have l48 := (neg_le_abs (termFn 4 8)).trans ch48
    dsimp only [totNum, sfuNum]
    push_cast
    linarith only [l20, l22, l24, l26, l40, l42, l44, l46, l48]
  -- Combine with `Chaos3.real_wick6_le_67` and `hfin`:
  have hw6 : gaussE d (F ^ 6) - 15 - 15 * s ≤ 67 * s * √s := by
    rw [hs_def]; exact hF.real_wick6_le_67 hE hF2
  obtain ⟨hc_lo, hc_hi⟩ := rcC_bounds
  have hss_nn : 0 ≤ s * √s := by positivity
  have hss_pos : 0 < √s := Real.sqrt_pos.mpr hs_pos
  have hsqrt_s_hi : √s ≤ 22361 / 1000000 := sqrt_s_le_of_le hs_max
  have htot_nn : 0 ≤ (totNum : ℝ) / (10 : ℝ) ^ 16 := by
    have habs_nn : 0 ≤ |termFn 2 0| + |termFn 2 2| + |termFn 2 4| + |termFn 2 6|
        + |termFn 4 0| + |termFn 4 2| + |termFn 4 4| + |termFn 4 6| + |termFn 4 8| := by
      positivity
    have hsum_abs : |termFn 2 0| + |termFn 2 2| + |termFn 2 4| + |termFn 2 6|
        + |termFn 4 0| + |termFn 4 2| + |termFn 4 4| + |termFn 4 6| + |termFn 4 8|
        ≤ ((totNum : ℝ) / (10 : ℝ) ^ 16) * (s * √s) := by
      have a20 : |termFn 2 0| ≤ _ := ch20
      have a22 : |termFn 2 2| ≤ _ := ch22
      have a24 : |termFn 2 4| ≤ _ := ch24
      have a26 : |termFn 2 6| ≤ _ := ch26
      have a40 : |termFn 4 0| ≤ _ := ch40
      have a42 : |termFn 4 2| ≤ _ := ch42
      have a44 : |termFn 4 4| ≤ _ := ch44
      have a46 : |termFn 4 6| ≤ _ := ch46
      have a48 : |termFn 4 8| ≤ _ := ch48
      dsimp only [totNum, sfuNum]; push_cast
      linarith only [a20, a22, a24, a26, a40, a42, a44, a46, a48]
    exact nonneg_of_mul_nonneg_left (habs_nn.trans hsum_abs) (mul_pos hs_pos hss_pos)
  have hfin_r : (797885 : ℝ) * 67 * 27 * (10 : ℝ) ^ 10 * 22361
      + 240 * (totNum : ℝ) * 22361 < 797884 * 10 * 27 * (10 : ℝ) ^ 16 := by
    exact_mod_cast hfin
  have herr_lt : ((797885 / 1000000 : ℝ) * (67 / 240)
        + ((totNum : ℝ) / (10 : ℝ) ^ 16) / 27) * √s < rcC / 24 := by
    have hcoef_err_nn : 0 ≤ (797885 / 1000000 : ℝ) * (67 / 240)
        + ((totNum : ℝ) / (10 : ℝ) ^ 16) / 27 :=
      add_nonneg (by norm_num) (div_nonneg htot_nn (by norm_num))
    have hm1 := mul_le_mul_of_nonneg_left hsqrt_s_hi hcoef_err_nn
    have hlt2 : ((797885 / 1000000 : ℝ) * (67 / 240)
          + ((totNum : ℝ) / (10 : ℝ) ^ 16) / 27) * (22361 / 1000000)
        < (797884 / 1000000 : ℝ) / 24 := by linarith only [hfin_r]
    linarith only [hm1, hlt2, hc_lo]
  have hm_w6 := mul_le_mul_of_nonneg_left
    (div_le_div_of_nonneg_right hw6 (by norm_num : (0 : ℝ) ≤ 240))
    rcC_pos.le
  have hm_c := mul_le_mul_of_nonneg_right hc_hi
    (mul_nonneg (by norm_num : (0 : ℝ) ≤ 67 / 240) hss_nn)
  rw [htwo]
  have hstep1 : rcC * (1 - s / 24 + (gaussE d (F ^ 6) - 15 - 15 * s) / 240)
        - (1 / 27 : ℝ) * (termFn 2 0 + termFn 2 2 + termFn 2 4 + termFn 2 6
          + termFn 4 0 + termFn 4 2 + termFn 4 4 + termFn 4 6 + termFn 4 8)
      ≤ rcC - s * (rcC / 24 - (((797885 / 1000000 : ℝ) * (67 / 240)
          + ((totNum : ℝ) / (10 : ℝ) ^ 16) / 27) * √s)) := by
    linarith only [hm_w6, hm_c, hsum_neg,
      show rcC * ((67 * s * √s) / 240) = rcC * ((67 / 240 : ℝ) * (s * √s)) by ring,
      show (797885 / 1000000 : ℝ) * ((67 / 240 : ℝ) * (s * √s))
        + (1 / 27 : ℝ) * (((totNum : ℝ) / (10 : ℝ) ^ 16) * (s * √s))
        = s * (((797885 / 1000000 : ℝ) * (67 / 240)
          + ((totNum : ℝ) / (10 : ℝ) ^ 16) / 27) * √s) by ring]
  have hgap_pos : 0 < s * (rcC / 24 - (((797885 / 1000000 : ℝ) * (67 / 240)
      + ((totNum : ℝ) / (10 : ℝ) ^ 16) / 27) * √s)) :=
    mul_pos hs_pos (sub_pos.mpr herr_lt)
  linarith only [hstep1, hgap_pos]

/-! ### Part 5: Public Near-Gaussian Sharp Theorems (`s ≤ 1/2000`) -/

/-- **Certified unit-variance near-Gaussian sharp bound (`0 < s ≤ 1/2000`):**
every unit-variance `Chaos3 F` (`gaussE d (F * F) = 1`) with `rcS (gaussE d) F ≤ 1 / 2000`
satisfies `∫ |F| dγ < √(2 / π)`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi_unit_of_s_le {d : ℕ}
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hs_le : rcS (gaussE d) F ≤ 1 / 2000) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  have hE := gaussE_isGaussianExpectation d
  have hne : F ≠ 0 := by
    intro hz; rw [hz, zero_mul, map_zero] at hF2; norm_num at hF2
  set s := rcS (gaussE d) F with hs_def
  have hs_pos : 0 < s := hF.rcS_pos_of_ne_zero hE hne
  set q : ℝ := 54 * rcU F / s
  have hq0 : 0 ≤ q := div_nonneg (mul_nonneg (by norm_num) rcU_nonneg) hs_pos.le
  have hq_max : q ≤ 3 / 5 := by
    dsimp only [q]
    rw [div_le_iff₀ hs_pos, hs_def, hF.rcS_eq hE]
    linarith only [rcU_le_rcM (F := F)]
  change ∫ x, |eval x F| ∂(stdGaussian d) < rcC
  by_cases h1 : q ≤ 3 / 20
  · exact ngSlab_sound hF hF2 hs_def hs_pos hs_le ngSlab0_ok
      (by dsimp [ngSlab0]; linarith only [hq0]) (by dsimp [ngSlab0]; linarith only [h1])
  · by_cases h2 : q ≤ 3 / 10
    · exact ngSlab_sound hF hF2 hs_def hs_pos hs_le ngSlab1_ok
        (by dsimp [ngSlab1]; linarith only [lt_of_not_ge h1])
        (by dsimp [ngSlab1]; linarith only [h2])
    · by_cases h3 : q ≤ 9 / 20
      · exact ngSlab_sound hF hF2 hs_def hs_pos hs_le ngSlab2_ok
          (by dsimp [ngSlab2]; linarith only [lt_of_not_ge h2])
          (by dsimp [ngSlab2]; linarith only [h3])
      · exact ngSlab_sound hF hF2 hs_def hs_pos hs_le ngSlab3_ok
          (by dsimp [ngSlab3]; linarith only [lt_of_not_ge h3])
          (by dsimp [ngSlab3]; linarith only [hq_max])

/-- **Homogeneous near-Gaussian sharp bound (`s(F) ≤ (1/2000) E[F²]²`):**
every nonzero `Chaos3 F` with `rcS (gaussE d) F ≤ (1 / 2000) * E[F²]²` satisfies
`∫ |F| dγ < √(2 / π) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi_of_s_le {d : ℕ}
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (hne : F ≠ 0)
    (hs_le : rcS (gaussE d) F ≤ (1 / 2000 : ℝ) * gaussE d (F * F) ^ 2) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) := by
  have hE := gaussE_isGaussianExpectation d
  have hv_pos : 0 < gaussE d (F * F) := by
    have hker := hF.gE_sq_eq_kernel hE
    rcases (gaussE_mul_self_nonneg F).eq_or_lt with h0 | hpos
    · exfalso; apply hne
      apply hF.eq_zero_of_cubicKernel_zero
      intro a b c; by_contra habc
      rw [← h0] at hker
      have hterm : 0 < cubicKernel F a b c ^ 2 := sq_pos_of_ne_zero habc
      have h1 : cubicKernel F a b c ^ 2 ≤ ∑ k, cubicKernel F a b k ^ 2 :=
        Finset.single_le_sum (fun _ _ ↦ sq_nonneg _) (Finset.mem_univ c)
      have h2 : (∑ k, cubicKernel F a b k ^ 2) ≤ ∑ j, ∑ k, cubicKernel F a j k ^ 2 :=
        Finset.single_le_sum (fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _) (Finset.mem_univ b)
      have h3 : (∑ j, ∑ k, cubicKernel F a j k ^ 2)
          ≤ ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 :=
        Finset.single_le_sum
          (fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)
          (Finset.mem_univ a)
      linarith only [hker, hterm, h1, h2, h3]
    · exact hpos
  set σ := √(gaussE d (F * F))
  have hσ_pos : 0 < σ := Real.sqrt_pos.mpr hv_pos
  have hσ_sq : σ ^ 2 = gaussE d (F * F) := Real.sq_sqrt hv_pos.le
  set F₀ : MvPolynomial (Fin d) ℝ := C σ⁻¹ * F
  have hF₀ : Chaos3 F₀ := by
    refine ⟨?_, ?_⟩
    · dsimp only [F₀]; rw [ouL_C_mul, hF.eig]; ring
    · intro i j k; dsimp only [F₀]
      obtain ⟨t, ht⟩ := hF.cubic i j k
      exact ⟨σ⁻¹ * t, by rw [pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, ht, MvPolynomial.C_mul]⟩
  have hF₀2 : gaussE d (F₀ * F₀) = 1 := by
    have hmul : F₀ * F₀ = C (σ⁻¹ ^ 2) * (F * F) := by
      simp only [F₀, sq, C_mul]; ring
    rw [hmul, C_mul_apply, ← hσ_sq]
    field_simp [hσ_pos.ne']
  have hs₀_le : rcS (gaussE d) F₀ ≤ 1 / 2000 := by
    have hrcS_scale : rcS (gaussE d) F₀ = σ⁻¹ ^ 4 * rcS (gaussE d) F := by
      dsimp only [F₀]; unfold rcS
      have hp4 : (C σ⁻¹ * F) ^ 4 = C (σ⁻¹ ^ 4) * F ^ 4 := by rw [mul_pow, ← map_pow]
      have hp2 : (C σ⁻¹ * F) ^ 2 = C (σ⁻¹ ^ 2) * F ^ 2 := by rw [mul_pow, ← map_pow]
      rw [hp4, hp2, C_mul_apply, C_mul_apply]; ring
    rw [hrcS_scale]
    have hpow4 : σ⁻¹ ^ 4 = (gaussE d (F * F) ^ 2)⁻¹ := by
      have hσ4 : σ ^ 4 = gaussE d (F * F) ^ 2 := by rw [← hσ_sq]; ring
      rw [inv_pow, hσ4]
    rw [hpow4]
    have hv2_pos : 0 < gaussE d (F * F) ^ 2 := sq_pos_of_pos hv_pos
    have hmul := mul_le_mul_of_nonneg_left hs_le (inv_nonneg.mpr hv2_pos.le)
    rwa [mul_comm (1 / 2000 : ℝ), ← mul_assoc, inv_mul_cancel₀ hv2_pos.ne', one_mul] at hmul
  have hlt := hF₀.abs_first_moment_lt_sqrt_two_div_pi_unit_of_s_le hF₀2 hs₀_le
  have hscale : (∫ x, |eval x F| ∂(stdGaussian d)) = σ * ∫ x, |eval x F₀| ∂(stdGaussian d) := by
    have hpt : ∀ x, |eval x F| = σ * |eval x F₀| := fun x ↦ by
      have hev : eval x F = σ * eval x F₀ := by
        simp only [F₀, map_mul, eval_C]
        field_simp [hσ_pos.ne']
      rw [hev, abs_mul, abs_of_pos hσ_pos]
    simp_rw [hpt]
    exact integral_const_mul σ _
  rw [hscale, mul_comm √(2 / Real.pi) σ]
  exact mul_lt_mul_of_pos_left hlt hσ_pos

end

end Grothe.LowerAnalytic
