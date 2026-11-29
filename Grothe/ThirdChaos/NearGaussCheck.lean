import Grothe.ThirdChaos.SOSCheck

/-!
# Computable pure-integer checker for the near-Gaussian third-chaos Stein cone

This module verifies via `decide +kernel` (with zero heavy analysis imports) all finite polynomial
and 256-cell rational quadrature bounds for the oscillation-preserving two-step Ornstein–Uhlenbeck
near-Gaussian expansion on `V₃(ℝᵈ)`:

1. `checkExpSqrtBound`: Bernstein positivity on `[0, 25/16]` of the degree-13 Taylor polynomial
   certifying `1 - exp(-u) ≤ (16 / 25) √u` for all `u ≥ 0`.
2. `checkKPos468`: strict positivity on `[0, 1]` of `z^ℓ · 13440 K_{k/3, ℓ/3}(z⁶)` for every
   `k ∈ {2, 4}` and `ℓ ∈ {4, 6, 8}`.
3. `checkNearGaussScalars`: 257-knot outward upper-bound table `nearGaussWUb` (`10⁶ / √(1 - z_i⁶)`
   at `z_i = 1023 i / 262144`, `i = 0, …, 256`) plus auxiliary scalar square-root bounds.
4. `checkNearGaussEnvelopes`: pure-integer verification of the 10 centered linear envelopes
   `|g_{k,ℓ}(x) - c_{k,ℓ}| ≤ (A_{k,ℓ} + B_{k,ℓ} |x|) · 10⁻⁶`.
5. `checkNearGaussPolyAndThresholds`: whole-interval Bernstein positivity on
   `y = ‖U₄‖₂ / ‖U₂‖₂ ∈ [0, 8661/10000]` certifying `|R_{|x|}(F)| ≤ (29 / 25) s^{3/2}`, which yields
   strict `E|F| < √(2 / π)` across all `0 < s ≤ 1 / 1730` (`⊃ (0, 1 / 2000]`) and
   `E|F| ≤ √(2 / π) (1 - s / 48)` across `0 < s ≤ 1 / 6920`.
-/

namespace Grothe.ThirdChaos


/-- Mesh count `N = 256` on `[0, 1023/1024]`. -/
def nearGaussN : ℕ := 256

/-- Common knot denominator `D = 256 * 1024 = 262144` (`z_i = 1023 * i / D`). -/
def nearGaussD : Int := 262144

/-- Scale `10^6` for `nearGaussWUb` and envelope triples `(A, B, c)`. -/
def nearGaussScale6 : Int := 1000000

/-- Scale `10^8` for `c = √(2 / π) ∈ [79788456 / 10^8, 79788457 / 10^8]`. -/
def nearGaussScale8 : Int := 100000000

def nearGaussCLo : Int := 79788456
def nearGaussCHi : Int := 79788457
def nearGaussInvSqrt2Ub : Int := 707107
def nearGaussTailFacUb : Int := 25547

/-- Outward integer upper bounds `w_i ≥ 10^6 / √(1 - (1023 i / 262144)^6)` for `i = 0, …, 256`. -/
def nearGaussWUb : List Int :=
  [1000000, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001,
   1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001,
   1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000001, 1000002,
   1000002, 1000002, 1000002, 1000003, 1000003, 1000004, 1000004, 1000005, 1000006, 1000007,
   1000008, 1000009, 1000010, 1000012, 1000013, 1000015, 1000017, 1000020, 1000022, 1000025,
   1000028, 1000032, 1000035, 1000040, 1000044, 1000049, 1000055, 1000061, 1000068, 1000075,
   1000083, 1000091, 1000101, 1000111, 1000122, 1000134, 1000146, 1000160, 1000175, 1000191,
   1000208, 1000227, 1000247, 1000268, 1000291, 1000315, 1000341, 1000369, 1000398, 1000430,
   1000464, 1000500, 1000538, 1000578, 1000621, 1000667, 1000716, 1000767, 1000822, 1000879,
   1000940, 1001005, 1001073, 1001145, 1001221, 1001301, 1001386, 1001475, 1001569, 1001667,
   1001771, 1001880, 1001995, 1002116, 1002243, 1002376, 1002515, 1002661, 1002815, 1002975,
   1003144, 1003320, 1003505, 1003698, 1003899, 1004111, 1004331, 1004562, 1004802, 1005053,
   1005316, 1005589, 1005875, 1006172, 1006483, 1006806, 1007143, 1007494, 1007859, 1008239,
   1008635, 1009047, 1009475, 1009921, 1010384, 1010865, 1011366, 1011885, 1012425, 1012986,
   1013569, 1014173, 1014801, 1015452, 1016128, 1016829, 1017556, 1018311, 1019093, 1019904,
   1020744, 1021615, 1022518, 1023454, 1024423, 1025428, 1026468, 1027546, 1028662, 1029817,
   1031014, 1032253, 1033536, 1034864, 1036239, 1037662, 1039135, 1040660, 1042238, 1043871,
   1045562, 1047311, 1049122, 1050995, 1052935, 1054942, 1057019, 1059169, 1061395, 1063698,
   1066082, 1068551, 1071106, 1073752, 1076492, 1079329, 1082267, 1085311, 1088464, 1091730,
   1095115, 1098623, 1102260, 1106030, 1109940, 1113995, 1118202, 1122568, 1127099, 1131804,
   1136691, 1141767, 1147042, 1152526, 1158230, 1164163, 1170339, 1176770, 1183469, 1190450,
   1197731, 1205327, 1213257, 1221541, 1230200, 1239257, 1248737, 1258668, 1269081, 1280006,
   1291481, 1303546, 1316243, 1329620, 1343732, 1358638, 1374403, 1391101, 1408817, 1427644,
   1447688, 1469071, 1491930, 1516426, 1542743, 1571095, 1601733, 1634955, 1671113, 1710631,
   1754024, 1801924, 1855116, 1914588, 1981609, 2057835, 2145475, 2247560, 2368372, 2514205,
   2694762, 2925966, 3236240, 3682788, 4404588, 5880397, 13079901]

/-- Exact integer triple `13440 * (c_β, c_α, c_2)` for `K_{k/3, ℓ/3}(z⁶)`. -/
def nearGaussKCoeffs : ℕ → ℕ → Int × Int × Int
  | 2, 0 => (-2520, -2940, 18900)
  | 2, 2 => (-800, -1960, 16200)
  | 2, 4 => (735, -1470, 14175)
  | 2, 6 => (2016, -1176, 12600)
  | 2, 8 => (3080, -980, 11340)
  | 4, 0 => (-5040, 3360, 15120)
  | 4, 2 => (-1200, 1680, 12960)
  | 4, 4 => (980, 1120, 11340)
  | 4, 6 => (2520, 840, 10080)
  | 4, 8 => (3696, 672, 9072)
  | _, _ => (0, 0, 0)

/-- Certified integer envelope triple `(A, B, c_signed)` (scaled by `10^6`) for `(k, ℓ)`. -/
def nearGaussEnv : ℕ → ℕ → Int × Int × Int
  | 2, 0 => (236128, 0, 0)
  | 2, 2 => (240635, 0, -132028)
  | 2, 4 => (276973, 0, -97447)
  | 2, 6 => (378420, 6866, 0)
  | 2, 8 => (680529, 125270, 0)
  | 4, 0 => (245472, 0, 0)
  | 4, 2 => (253233, 0, -126755)
  | 4, 4 => (306391, 0, -81985)
  | 4, 6 => (425797, 8587, 0)
  | 4, 8 => (778850, 150328, 0)
  | _, _ => (0, 0, 0)

/-- Integer ceiling `⌈a / b⌉` for `a ≥ 0, b > 0` via `(a + b - 1) / b`. -/
def intCeilDiv (a b : Int) : Int :=
  (a + b - 1) / b

/-- Monomial `c * z^deg` as a `List Int` of length `deg + 1`. -/
def pMonom (deg : ℕ) (c : Int) : List Int :=
  List.replicate deg 0 ++ [c]

/-- Check `1 - exp(-t²) ≤ (16 / 25) t` on `t ∈ [0, 25 / 16]` via `126000 * P₁₃(t) > 0`. -/
def checkExpSqrtBound : Bool :=
  let p13 : List Int :=
    [80640, -126000, 0, 63000, 0, -21000, 0, 5250, 0, -1050, 0, 175, 0, -25]
  segRatStrictOK 13 0 (25 / 16) p13 12

/-- Check `z^ℓ · 13440 K_{k/3, ℓ/3}(z⁶) > 0` on `z ∈ [0, 1]` for `k ∈ {2, 4}`, `ℓ ∈ {4, 6, 8}`. -/
def checkKPosOne (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let p := pAdd [k1] (pAdd (pMonom (l + 6 - k) k2) (pMonom (l + 12) k3))
  unitSegStrictOK (l + 12) p 12

def checkKPos468 : Bool :=
  [2, 4].all fun k => [4, 6, 8].all fun l => checkKPosOne k l

/-- Check `nearGaussWUb` and auxiliary scalar square-root / rational caps. -/
def checkNearGaussScalars : Bool :=
  let D := nearGaussD
  let S6 : Int :=
    1024 ^ 5 + 1023 * 1024 ^ 4 + 1023 ^ 2 * 1024 ^ 3 + 1023 ^ 3 * 1024 ^ 2
      + 1023 ^ 4 * 1024 + 1023 ^ 5
  (nearGaussWUb.length == nearGaussN + 1) &&
  ((List.range (nearGaussN + 1)).all fun i =>
    let u : Int := 1023 * (i : Int)
    let w : Int := nearGaussWUb.getD i 0
    decide (0 < w) && decide (D ^ 6 * nearGaussScale6 ^ 2 ≤ (D ^ 6 - u ^ 6) * w ^ 2)) &&
  decide (2 * nearGaussInvSqrt2Ub ^ 2 ≥ nearGaussScale6 ^ 2) &&
  decide (nearGaussTailFacUb ^ 2 * 256 * S6 ≥ 1024 ^ 5 * nearGaussScale6 ^ 2) &&
  decide ((8661 : Int) ^ 2 > 75000000) &&
  decide ((33 : Int) ^ 4 * 100 ≥ 301 * 25 ^ 4) &&
  decide ((197 : Int) ^ 4 > 15 * 100 ^ 4) &&
  decide ((503 : Int) ^ 4 > 639 * 100 ^ 4) &&
  decide ((10000000 + 373 * 8661 : Int) ^ 2 ≥ 10000000 ^ 2 + (8661 * 1000) ^ 2)

/-- Positive-part upper contribution on mesh cell `i` (`ℓ ∈ {0, 2, 4}`). -/
def cellLowPos (k l i : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t1a := k1 * ua ^ (5 - l) * D ^ (12 + l)
  let t1b := k1 * ub ^ (5 - l) * D ^ (12 + l)
  let t2a := k2 * ua ^ (11 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (11 - k) * D ^ (6 + k)
  let hi := 6 * (max t1a t1b + max t2a t2b + k3 * ub ^ 17)
  if 0 < hi then hi * nearGaussWUb.getD (i + 1) 0 else 0

/-- Negative-part upper contribution on mesh cell `i` (`ℓ ∈ {0, 2, 4}`). -/
def cellLowNeg (k l i : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t1a := k1 * ua ^ (5 - l) * D ^ (12 + l)
  let t1b := k1 * ub ^ (5 - l) * D ^ (12 + l)
  let t2a := k2 * ua ^ (11 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (11 - k) * D ^ (6 + k)
  let lo := 6 * (min t1a t1b + min t2a t2b + k3 * ua ^ 17)
  if lo < 0 then (-lo) * nearGaussWUb.getD (i + 1) 0 else 0

/-- Sum `(f 0) + (f 1) + … + (f (n - 1))` as a simple structural recursion on `n` (ideal for both
kernel reduction and `Finset.sum_range` induction). -/
def sumIntRange (f : ℕ → Int) : ℕ → Int
  | 0 => 0
  | n + 1 => sumIntRange f n + f n

/-- Verify `(A, 0, c)` for `ℓ ∈ {0, 2, 4}` (`k ∈ {2, 4}`). -/
def checkEnvLow (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let (A, B, cInt) := nearGaussEnv k l
  let D := nearGaussD
  let sumPos := sumIntRange (cellLowPos k l) nearGaussN
  let sumNeg := sumIntRange (cellLowNeg k l) nearGaussN
  let denM : Int := 2 * nearGaussScale8 * 13440 * D ^ 18
  let ipMesh := intCeilDiv (nearGaussCHi * 1023 * sumPos) denM
  let inMesh := intCeilDiv (nearGaussCHi * 1023 * sumNeg) denM
  let dt : Int := 1024
  let t1aT := k1 * 1023 ^ (5 - l) * dt ^ (12 + l)
  let t1bT := k1 * 1024 ^ (5 - l) * dt ^ (12 + l)
  let t2aT := k2 * 1023 ^ (11 - k) * dt ^ (6 + k)
  let t2bT := k2 * 1024 ^ (11 - k) * dt ^ (6 + k)
  let ktLo := 6 * (min t1aT t1bT + min t2aT t2bT + k3 * 1023 ^ 17)
  let ktHi := 6 * (max t1aT t1bT + max t2aT t2bT + k3 * 1024 ^ 17)
  let ipTail := intCeilDiv (nearGaussCHi * ktHi * nearGaussTailFacUb)
    (2 * nearGaussScale8 * 13440 * dt ^ 17)
  let ip := ipMesh + ipTail
  let gDen : Int := 2 * (6 - (l : Int)) * (12 - (k : Int)) * 100
  let gLo : Int := (9 * nearGaussCLo) / gDen
  let gHi : Int := intCeilDiv (9 * nearGaussCHi) gDen
  let loE := gLo - ip
  let hiE := gHi + inMesh
  decide (0 < k3) && decide (0 ≤ ktLo) && decide (loE < hiE) && decide (B == 0) &&
    (if l == 0 then decide (cInt == 0) && decide (hiE - loE ≤ 2 * A)
     else decide (hiE - cInt ≤ A) && decide (cInt - loE ≤ A))

/-- Head-cell contribution on `i < idxCut` for `ℓ ∈ {6, 8}`. -/
def cellHighHead (k l i : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t2a := k2 * ua ^ (14 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (14 - k) * D ^ (6 + k)
  let numHi := k1 * ub ^ (8 - l) * D ^ (12 + l) + max t2a t2b + k3 * ub ^ 20
  let wh := nearGaussWUb.getD (i + 1) 0
  numHi * wh ^ 2

/-- Tail-cell contribution on `i = idxCut + j` for `ℓ ∈ {6, 8}`. -/
def cellHighTail (k l idxCut j : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let i := idxCut + j
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t1Hi := intCeilDiv (k1 * D ^ (17 + l - 5)) (ua ^ (l - 5))
  let t2a := k2 * ua ^ (11 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (11 - k) * D ^ (6 + k)
  let hi := 6 * (t1Hi + max t2a t2b + k3 * ub ^ 17)
  hi * nearGaussWUb.getD (i + 1) 0

/-- Verify `(A, B, 0)` for `ℓ ∈ {6, 8}` (`k ∈ {2, 4}`). -/
def checkEnvHigh (k l idxCut : ℕ) : Bool :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let (A, B, cInt) := nearGaussEnv k l
  let D := nearGaussD
  let sumHead := sumIntRange (cellHighHead k l) idxCut
  let denH : Int := 25 * nearGaussScale8 * nearGaussScale6 ^ 2 * 13440 * D ^ 21
  let sumTail := sumIntRange (cellHighTail k l idxCut) (nearGaussN - idxCut)
  let denM : Int := 2 * nearGaussScale8 * 13440 * D ^ 18
  let itMesh := intCeilDiv (nearGaussCHi * 1023 * sumTail) denM
  let dt : Int := 1024
  let t1HiT := intCeilDiv (k1 * dt ^ (17 + l - 5)) (1023 ^ (l - 5))
  let t2aT := k2 * 1023 ^ (11 - k) * dt ^ (6 + k)
  let t2bT := k2 * 1024 ^ (11 - k) * dt ^ (6 + k)
  let ktHi := 6 * (t1HiT + max t2aT t2bT + k3 * 1024 ^ 17)
  let itTail := intCeilDiv (nearGaussCHi * ktHi * nearGaussTailFacUb)
    (2 * nearGaussScale8 * 13440 * dt ^ 17)
  decide (0 < idxCut) && decide (idxCut < nearGaussN) &&
  decide (0 < k1) && decide (0 < k3) && decide (cInt == 0) &&
  decide (0 ≤ sumHead) && decide (0 ≤ sumTail) && decide (0 ≤ ktHi) &&
  decide (48 * nearGaussCHi * nearGaussInvSqrt2Ub * 1023 * sumHead ≤ denH * B) &&
  decide (itMesh + itTail ≤ 2 * A)

def checkNearGaussEnvelopes : Bool :=
  checkEnvLow 2 0 && checkEnvLow 2 2 && checkEnvLow 2 4 &&
  checkEnvLow 4 0 && checkEnvLow 4 2 && checkEnvLow 4 4 &&
  checkEnvHigh 2 6 128 && checkEnvHigh 4 6 128 &&
  checkEnvHigh 2 8 129 && checkEnvHigh 4 8 129

/-- Contraction upper-bound table `100 * c_{j,k,ℓ}^{\mathrm{ub}}` (`j, k ∈ {2, 4}`,
`ℓ ∈ {0, 2, 4, 6, 8}`) and exact integer verification `(c^{\mathrm{ub}})^2 ≥ c_{j,k,ℓ}^2`. -/
def nearGaussContrUb100 : ℕ → ℕ → ℕ → Int
  | 2, 2, 0 => 100 | 2, 2, 2 => 283 | 2, 2, 4 => 245
  | 2, 4, 2 => 245 | 2, 4, 4 => 566 | 2, 4, 6 => 388
  | 4, 2, 2 => 245 | 4, 2, 4 => 566 | 4, 2, 6 => 388
  | 4, 4, 0 => 100 | 4, 4, 2 => 566 | 4, 4, 4 => 1470 | 4, 4, 6 => 1790 | 4, 4, 8 => 837
  | _, _, _ => 0

/-- Exact integer squared Wiener–Itô contraction constants `c_{j,k,ℓ}^2`. -/
def nearGaussContrSqExact : ℕ → ℕ → ℕ → Int
  | 2, 2, 0 => 1 | 2, 2, 2 => 8  | 2, 2, 4 => 6
  | 2, 4, 2 => 6 | 2, 4, 4 => 32 | 2, 4, 6 => 15
  | 4, 2, 2 => 6 | 4, 2, 4 => 32 | 4, 2, 6 => 15
  | 4, 4, 0 => 1 | 4, 4, 2 => 32 | 4, 4, 4 => 216 | 4, 4, 6 => 320 | 4, 4, 8 => 70
  | _, _, _ => 0

def checkNearGaussContrTable : Bool :=
  [2, 4].all fun j => [2, 4].all fun k => [0, 2, 4, 6, 8].all fun l =>
    decide (nearGaussContrUb100 j k l ≥ 0) &&
    decide ((nearGaussContrUb100 j k l) ^ 2 ≥ 10000 * nearGaussContrSqExact j k l)

/-- Single `(k, ℓ)` summand of `25 * 10^{11} * P_5(y)`. -/
def nearGaussP5Term (k l : ℕ) : List Int :=
  let u2P : List Int := [1000, 373]
  let u4P : List Int := [1970, 5030]
  let yFac (m : ℕ) : List Int := if m == 2 then [1] else [0, 1]
  let cFac : List Int := if l == 2 then [1] else if l == 4 then [0, 1] else []
  let wP : List Int :=
    pAdd (pScale (nearGaussContrUb100 2 k l) (pMul (yFac 2) (yFac k)))
         (pScale (nearGaussContrUb100 4 k l) (pMul (yFac 4) (yFac k)))
  let (A, B, cInt) := nearGaussEnv k l
  let cAbs : Int := Int.natAbs cInt
  let envP : List Int :=
    pAdd (pScale (25000 * cAbs) cFac)
      (pAdd (pScale (25 * A) u2P) (pScale (33 * B) u4P))
  pMul envP wP

/-- Degree-3 polynomial `25 * 10^{11} * P_5(y)` on `y = ‖U₄‖₂ / ‖U₂‖₂ ∈ [0, 8661/10000]`. -/
def nearGaussP5Scaled : List Int :=
  pAdd
    (pAdd (nearGaussP5Term 2 0)
      (pAdd (nearGaussP5Term 2 2)
        (pAdd (nearGaussP5Term 2 4)
          (pAdd (nearGaussP5Term 2 6) (nearGaussP5Term 2 8)))))
    (pAdd (nearGaussP5Term 4 0)
      (pAdd (nearGaussP5Term 4 2)
        (pAdd (nearGaussP5Term 4 4)
          (pAdd (nearGaussP5Term 4 6) (nearGaussP5Term 4 8)))))

/-- Check `(27 * 29 / 25)^2 (1/2 + y^2)^3 > P_5(y)^2` on `[0, 8661/10000]` and final thresholds
`s_1 = 1 / 1730` (`> 1 / 2000`) and `s_0 = 1 / 6920`. -/
def checkNearGaussPolyAndThresholds : Bool :=
  let sP5 : Int := 2500000000000
  let lhsScale : Int := 729 * 841 * ((sP5 * sP5) / 5000)
  let p5 := nearGaussP5Scaled
  let qPos := pSub (pScale lhsScale [1, 0, 6, 0, 12, 0, 8]) (pMul p5 p5)
  let c32Num : Int := 335 * nearGaussCHi + 1392 * nearGaussScale8
  let c24LoNum : Int := 50 * nearGaussCLo
  let c48LoNum : Int := 25 * nearGaussCLo
  decide ((sP5 * sP5) % 5000 == 0) &&
  segRatStrictOK 6 0 (8661 / 10000) qPos 12 &&
  decide (c32Num ^ 2 < 1730 * c24LoNum ^ 2) &&
  decide (c32Num ^ 2 < 6920 * c48LoNum ^ 2)

/-- Master boolean check for the near-Gaussian third-chaos regime. -/
def checkChaos3NearGauss : Bool :=
  checkExpSqrtBound &&
  checkKPos468 &&
  checkNearGaussScalars &&
  checkNearGaussEnvelopes &&
  checkNearGaussContrTable &&
  checkNearGaussPolyAndThresholds

theorem checkChaos3NearGauss_ok : checkChaos3NearGauss = true := by decide +kernel

end Grothe.ThirdChaos
