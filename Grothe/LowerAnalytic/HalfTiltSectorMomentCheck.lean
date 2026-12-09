import Grothe.LowerAnalytic.CapTablesMk
import Grothe.LowerAnalytic.HalfTiltSectorTransform
import Grothe.LowerAnalytic.HalfTiltSectorRadial

/-!
# A fixed-point checker for sector moments

The one-dimensional tables are shared by all prices. Within each price table
the coefficient at each cell is computed once for each power. Each weighted
angular sum is then shared by all powers of the radius. All products use the
outward rounding of the 128-bit interval kernel.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open GrotheKernel Grothe.Interval Real Finset

private def tabulate {α : Type} (n : ℕ) (f : ℕ → α) : Array α :=
  ((List.range n).map f).toArray

private theorem tabulate_at {α : Type} {n i : ℕ} (f : ℕ → α) (a : α) (hi : i < n) :
    (tabulate n f).getD i a = f i := toArray_map_range_getD _ _ _ hi

private def row (a b : ℚ) : Array Ival :=
  let L := CapTab.radEncList a b
  tabulate 19 fun p ↦ toIv (if p ≤ 16 then L.getD p (0,0)
    else raiseRadial a b (p-2) (L.getD (p-2) (0,0)))

private theorem row_at (a b : ℚ) {p : ℕ} (hp : p ≤ 18) :
    (row a b).getD p zeroI = toIv (radialEnc a b p) := by
  unfold row
  rw [tabulate_at _ _ (by omega : p < 19)]
  rfl

/-- Only the positive angular half is needed, with the factor two applied later. -/
private def grid : Tables :=
  let ut := CapTab.unitTable 256
  let h := (6 / 64 : ℚ)
  ⟨tabulate 64 (fun i ↦ row (i*h) ((i+1)*h)),
   tabulate 19 (fun p ↦ toIv (tailEnc 6 p)),
   tabulate 128 (fun s ↦ tabulate 10 (fun k ↦
     let e := angEncWith ut 256 (128+s) (k : ℤ)
     (toIv e.1, toIv e.2)))⟩

private theorem grid_rad {i p : ℕ} (hi : i < 64) (hp : p ≤ 18) :
    mem (radI (i*step) ((i+1)*step) p) (grid.radAt i p) := by
  unfold Tables.radAt grid
  dsimp only
  rw [tabulate_at _ _ hi, row_at _ _ hp]
  have hi' : (i : ℚ) < 64 := by exact_mod_cast hi
  have hh := radialEnc_sound (a := (i : ℚ)*(6/64)) (b := ((i : ℚ)+1)*(6/64))
    (by positivity) (by linarith) (by linarith) hp
  push_cast at hh
  exact mem_toIv hh.1 hh.2

private theorem grid_tail {p : ℕ} (hp : p ≤ 18) : mem (tailI 6 p) (grid.tailAt p) := by
  unfold Tables.tailAt grid
  dsimp only
  rw [tabulate_at _ _ (by omega : p < 19)]
  have hh := tailEnc_any (R := 6) (by norm_num) (by norm_num) p
  push_cast at hh
  exact mem_toIv hh.1 hh.2

private theorem grid_ang {s : ℕ} {k : ℤ} (hs : s < 128) (hk : |k| ≤ 9) :
    mem (angC (thN 256 (128+s)) (thN 256 (128+s+1)) k) (grid.angCAt s k) := by
  have hk' : (k.natAbs : ℤ) ≤ 9 := by rw [Int.natCast_natAbs]; exact hk
  unfold Tables.angCAt grid
  dsimp only
  rw [tabulate_at _ _ hs, tabulate_at _ _ (by omega : k.natAbs < 10),
    GrotheKernel.angEncWith_unitTable (by decide : 0 < 256), angC_natAbs]
  have hh := angEnc_sound (N := 256) (j := 128+s) (n := (k.natAbs : ℤ))
    (by decide) (by decide) (by omega) (by rw [abs_of_nonneg (by positivity)]; omega)
  exact mem_toIv hh.1 hh.2.1

def weightQ (j : ℕ) (m n : ℚ) : ℚ :=
  let Z := m*n*(m+n)^3
  match j with
  | 0 => m - m^4*(m*n + 2*n^2)/Z
  | 1 => 1/m + m^2*(m^2 + 2*m*n + 4*n^2)/Z
  | 2 => -(2*m^2 + m*n + 2*n^2)/Z
  | 3 => 1/Z
  | _ => 0

theorem weightQ_cast (j : ℕ) (m n : ℚ) : (weightQ j m n : ℝ) = W j m n := by
  match j with
  | 0 | 1 | 2 | 3 | _+4 => simp [weightQ, W]

private def cellWeights (m n : Price) (j : ℕ) : Array (Array Ival) :=
  tabulate 64 fun i ↦ tabulate 128 fun s ↦ ofRatI (weightQ j (m.cell i s) (n.cell i s))

private def annuli (C : Array (Array Ival)) (k : ℕ) : Array Ival :=
  tabulate 64 fun i ↦
    let r := C.getD i #[]
    sumI (List.range 128) fun s ↦
      let a := grid.angCAt s k
      mulI (r.getD s zeroI) (addI a a)

private theorem annuli_mem (m n : Price) (j : ℕ) (k : ℤ) (hk : |k| ≤ 9)
    {i : ℕ} (hi : i < 64) :
    mem (∑ s ∈ range 128, W j (m.cell i s) (n.cell i s) *
      (2 * angC (thN 256 (128+s)) (thN 256 (128+s+1)) k))
      ((annuli (cellWeights m n j) k.natAbs).getD i zeroI) := by
  unfold annuli
  rw [tabulate_at _ _ hi]
  refine mem_sumI_range _ _ _ fun s hs ↦ mem_mul ?_ ?_
  · unfold cellWeights
    rw [tabulate_at _ _ hi, tabulate_at _ _ hs, ← weightQ_cast]
    exact mem_ofRatI _
  · rw [two_mul]
    have he : grid.angCAt s (k.natAbs : ℤ) = grid.angCAt s k := by
      simp only [Tables.angCAt, Int.natAbs_natCast]
    rw [he]
    exact mem_add (grid_ang hs hk) (grid_ang hs hk)

private def sumAnnuli (A : Array Ival) (T : Ival) (k p : ℕ) : Ival :=
  addI (sumI (List.range 64) (fun i ↦ mulI (grid.radAt i p) (A.getD i zeroI)))
    (mulI T (if k = 0 then grid.tailAt p else zeroI))

def momentI (m n : Price) (j p : ℕ) (k : ℤ) : Ival :=
  sumAnnuli (annuli (cellWeights m n j) k.natAbs) (ofRatI (weightQ j m.tail n.tail)) k.natAbs p

theorem cosMoment_memI (m n : Price) (j p : ℕ) (k : ℤ) (hp : p ≤ 18) (hk : |k| ≤ 9) :
    mem (cosMoment m n j p k) (momentI m n j p k) := by
  rw [cosMoment_eq]
  unfold momentI sumAnnuli
  refine mem_add (mem_sumI_range _ _ _ (fun i hi ↦
    mem_mul (grid_rad hi hp) (annuli_mem m n j k hk hi))) (mem_mul ?_ ?_)
  · rw [← weightQ_cast]
    exact mem_ofRatI _
  · simp only [Int.natAbs_eq_zero]
    split_ifs
    · exact grid_tail hp
    · exact mem_zero

def momentEnc (m n : Price) (j p : ℕ) (k : ℤ) : ℚ × ℚ :=
  let I := momentI m n j p k
  (I.lo / (D : ℚ), I.hi / (D : ℚ))

theorem cosMoment_mem (m n : Price) (j p : ℕ) (k : ℤ) (hp : p ≤ 18) (hk : |k| ≤ 9) :
    ((momentEnc m n j p k).1 : ℝ) ≤ cosMoment m n j p k ∧
      cosMoment m n j p k ≤ (momentEnc m n j p k).2 :=
  bounds_of_mem (cosMoment_memI m n j p k hp hk)

structure MomentTable where
  data : Array (Array (Array Ival))

def MomentTable.at (T : MomentTable) (j p : ℕ) (k : ℤ) : Ival :=
  ((T.data.getD j #[]).getD k.natAbs #[]).getD p zeroI

/-- Compute all 760 moments, sharing work across radial powers and frequencies. -/
def moments (m n : Price) : MomentTable :=
  ⟨tabulate 4 fun j ↦
    let C := cellWeights m n j
    let T := ofRatI (weightQ j m.tail n.tail)
    tabulate 10 fun k ↦
      let A := annuli C k
      tabulate 19 (sumAnnuli A T k)⟩

theorem moments_at (m n : Price) (j p : ℕ) (k : ℤ) (hj : j ≤ 3) (hp : p ≤ 18) (hk : |k| ≤ 9) :
    (moments m n).at j p k = momentI m n j p k := by
  have hk' : (k.natAbs : ℤ) ≤ 9 := by rw [Int.natCast_natAbs]; exact hk
  unfold MomentTable.at moments
  dsimp only
  rw [tabulate_at _ _ (by omega : j < 4), tabulate_at _ _ (by omega : k.natAbs < 10),
    tabulate_at _ _ (by omega : p < 19)]
  rfl

theorem mem_moments_at (m n : Price) (j p : ℕ) (k : ℤ) (hj : j ≤ 3)
    (hp : p ≤ 18) (hk : |k| ≤ 9) :
    mem (cosMoment m n j p k) ((moments m n).at j p k) := by
  rw [moments_at m n j p k hj hp hk]
  exact cosMoment_memI m n j p k hp hk

namespace Weighted

private def rootPow : ℕ → Ival
  | 0 => ofRatI 1
  | n+1 => mulI (rootPow n) sqrt2I

private theorem mem_rootPow (n : ℕ) : mem (√2 ^ n) (rootPow n) := by
  induction n with
  | zero => simpa only [rootPow, pow_zero, Rat.cast_one] using mem_ofRatI 1
  | succ n ih =>
    rw [rootPow, pow_succ]
    exact mem_mul ih mem_sqrt2I

private def realPhase (n : ℕ) : ℚ :=
  if n % 4 = 0 then 1 else if n % 4 = 2 then -1 else 0

private theorem realPhase_cast (n : ℕ) : (realPhase n : ℝ) = (Complex.I ^ n).re := by
  unfold realPhase
  rw [Complex.I_pow_eq_pow_mod]
  have h : n % 4 < 4 := Nat.mod_lt _ (by decide)
  generalize n % 4 = k at h ⊢
  interval_cases k <;> simp [Complex.I_sq, Complex.I_pow_three]

/-- Evaluate the scalar part of one Fourier term from the shared moment table. -/
def scalarI (v : Weighted) (T : MomentTable) : Ival :=
  mulI (mulI (mulI (ofRatI v.t.q) (rootPow v.t.half)) (ofRatI (realPhase v.t.imag)))
    (T.at v.j v.t.radial v.t.freq)

theorem scalar_mem (v : Weighted) (m n : Price) (hj : v.j ≤ 3) (hp : v.t.radial ≤ 18)
    (hk : |v.t.freq| ≤ 9) : mem (v.scalar m n) (v.scalarI (moments m n)) := by
  rw [scalar, ← realPhase_cast]
  exact mem_mul (mem_mul (mem_mul (mem_ofRatI _) (mem_rootPow _)) (mem_ofRatI _))
    (mem_moments_at m n _ _ _ hj hp hk)

end Weighted

end Grothe.LowerAnalytic.HalfTilt.Sector
