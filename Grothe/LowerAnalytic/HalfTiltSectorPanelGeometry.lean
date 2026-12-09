import Grothe.LowerAnalytic.CapTables
import Grothe.LowerAnalytic.HalfTiltSectorPanelTree
import Grothe.LowerAnalytic.HalfTiltSectorPanelResult

/-!
# A rational test for the geometric hypotheses on each leaf

If the translated radial profile has length L, its squared distance to
the origin is (w-L)² + 2 w L (1+cos θ). The two terms are nonnegative,
so the enclosure remains useful close to the negative real ray.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Real Grothe.Lower

def capQ (t : ℚ) : ℚ := (356+t*(1351+t*(950+417*t)))/1000

def lengthQ (a : TiltRow) (r : ℚ) : ℚ := r * (a.params.a+a.params.b*r^2)

/-- Reuse the dyadic endpoint balls at every node and in every slab. -/
private def circles : Array (Array CapTab.CBall) :=
  ((List.range 8).map (fun d ↦ CapTab.unitTable (16*2^d))).toArray

private def cachedBall (N j d : ℕ) : CapTab.CBall :=
  if d < 8 ∧ j < N ∧ 16*2^d = N then (circles.getD d #[]).getD j ⟨0,0,0⟩
  else CapTab.unitBall N j

private theorem cachedBall_eq (N j d : ℕ) : cachedBall N j d = CapTab.unitBall N j := by
  unfold cachedBall
  split
  · next h =>
      have he : circles.getD d #[] = CapTab.unitTable (16*2^d) := by
        simp [circles, Array.getD, h.1]
      rw [he, h.2.2, CapTab.unitTable_getD h.2.1]
  · rfl

def Cell.cosLo (c : Cell) : ℚ :=
  let B := cachedBall (2*c.N) c.j (c.N.log2-3)
  max 0 (1-(B.re+B.rad))

def Cell.cosHi (c : Cell) : ℚ :=
  let B := cachedBall (2*c.N) (c.j+1) (c.N.log2-3)
  min 2 (1-(B.re-B.rad))

def Slab.lower (B : Slab) (a : TiltRow) (c : Cell) : ℚ :=
  let L := lengthQ a c.lo
  let H := lengthQ a c.hi
  (max 0 (max (L-B.hi) (B.lo-H)))^2 + 2*B.lo*L*c.cosLo

def Slab.upper (B : Slab) (a : TiltRow) (c : Cell) : ℚ :=
  let L := lengthQ a c.lo
  let H := lengthQ a c.hi
  (max (H-B.lo) (B.hi-L))^2 + 2*B.hi*H*c.cosHi

def Slab.test (B : Slab) (a : TiltRow) (c : Cell) (q : Quote) : Bool :=
  decide (0 < q.l ∧ q.l ≤ q.m ∧ 0 ≤ q.g ∧
    q.g * (B.upper a c + B.S^2*capQ (c.hi^2)) ≤ 2 ∧
    (q.l^2 ≤ B.lower a c ∨ (q.l = B.δ ∧ q.g = 0)))

noncomputable section

private theorem hit {c : Cell} {z : ℂ} (hc : c.Valid) (hz : c.ind z = 1) :
    (c.lo : ℝ) ≤ ‖z‖ ∧ ‖z‖ ≤ c.hi ∧ -c.b ≤ |z.arg| ∧ |z.arg| ≤ -c.a := by
  have hh := hc.angles.2.2
  have h : (c.lo : ℝ) ≤ ‖z‖ ∧ ‖z‖ < c.hi ∧
      ((c.a < z.arg ∧ z.arg ≤ c.b) ∨ (-c.b < z.arg ∧ z.arg ≤ -c.a)) := by
    unfold Cell.ind cellInd at hz
    split_ifs at hz <;> grind
  refine ⟨h.1,h.2.1.le,?_⟩
  rcases h.2.2 with ⟨ha,hb⟩ | ⟨ha,hb⟩
  · rw [abs_of_nonpos (hb.trans hh)]
    exact ⟨neg_le_neg hb,neg_le_neg ha.le⟩
  · rw [abs_of_nonneg ((neg_nonneg.mpr hh).trans ha.le)]
    exact ⟨ha.le,hb⟩

private theorem endpoint {N j : ℕ} (hN : 0 < N) (hj : j ≤ N) :
    let B := CapTab.unitBall N j
    (-((B.re : ℝ)+B.rad) ≤ cos (-(thN N j)) ∧ cos (-(thN N j)) ≤ -((B.re : ℝ)-B.rad)) := by
  have h := CapTab.re_mem (CapTab.mem_unitBall hN hj)
  rw [Complex.exp_ofReal_mul_I_re] at h
  dsimp only
  rw [show -(thN N j) = π-2*π*j/N by unfold thN; ring, cos_pi_sub]
  exact ⟨neg_le_neg h.2,neg_le_neg h.1⟩

private theorem angle_bounds {c : Cell} (hc : c.Valid) (θ : ℝ)
    (hl : -c.b ≤ |θ|) (hu : |θ| ≤ -c.a) :
    (c.cosLo : ℝ) ≤ 1 + cos θ ∧ 1 + cos θ ≤ c.cosHi := by
  obtain ⟨ha,-,hb⟩ := hc.angles
  have hj := hc.2.2.2
  have ll := (endpoint (by omega : 0 < 2*c.N) (by omega : c.j ≤ 2*c.N)).1
  have uu := (endpoint (by omega : 0 < 2*c.N) (by omega : c.j+1 ≤ 2*c.N)).2
  have hπ : -c.a ≤ π := by linarith only [ha]
  have h₁ := ll.trans (cos_le_cos_of_nonneg_of_le_pi (abs_nonneg θ) hπ hu)
  have h₂ := (cos_le_cos_of_nonneg_of_le_pi (neg_nonneg.mpr hb)
    (by linarith only [ha,hu]) hl).trans uu
  rw [cos_abs] at h₁ h₂
  simp only [Cell.cosLo, Cell.cosHi, cachedBall_eq]
  push_cast
  refine ⟨max_le ?_ ?_, le_min ?_ ?_⟩
  · linarith only [neg_one_le_cos θ]
  · linarith only [h₁]
  · linarith only [cos_le_one θ]
  · linarith only [h₂]

private def len (a : TiltRow) (r : ℝ) := r * ((a.params.a : ℝ)+a.params.b*r^2)

private theorem dist_eq (a : TiltRow) (w : ℝ) (z : ℂ) :
    ‖translated a w z‖^2 = (w-len a ‖z‖)^2 + 2*w*len a ‖z‖*(1+cos z.arg) := by
  rw [translated, Complex.sq_norm, Complex.normSq_add]
  simp only [Lf, map_mul, Complex.normSq_ofReal, Complex.conj_ofReal, Complex.re_mul_ofReal]
  rw [Complex.normSq_eq_norm_sq, ← Complex.norm_mul_cos_arg z]
  unfold len TiltRow.params
  push_cast
  ring

private theorem lens {a : TiltRow} (ha : a ∈ profiles) {c : Cell} (hc : c.Valid)
    {r : ℝ} (hl : (c.lo : ℝ) ≤ r) (hu : r ≤ c.hi) :
    0 ≤ (lengthQ a c.lo : ℝ) ∧ (lengthQ a c.lo : ℝ) ≤ len a r ∧
    len a r ≤ lengthQ a c.hi := by
  have h₀ : 0 ≤ (c.lo : ℝ) := by exact_mod_cast hc.1
  have hr := h₀.trans hl
  have hr' := hr.trans hu
  have h₁ := (SliceParam.good_params ha).a_pos
  have h₂ := (SliceParam.good_params ha).b_pos
  unfold lengthQ len
  push_cast
  refine ⟨by positivity, ?_, ?_⟩ <;> gcongr

private theorem segment {l h a b w r : ℝ} (hw : w ∈ Set.Icc a b) (hl : l ≤ r) (hh : r ≤ h) :
    (max 0 (max (l-b) (a-h)))^2 ≤ (w-r)^2 ∧ (w-r)^2 ≤ (max (h-a) (b-l))^2 := by
  have h₁ : max 0 (max (l-b) (a-h)) ≤ |w-r| := by
    refine max_le (abs_nonneg _) (max_le ?_ ?_)
    · linarith only [neg_le_abs (w-r), hw.2, hl]
    · linarith only [le_abs_self (w-r), hw.1, hh]
  have h₂ : |w-r| ≤ max (h-a) (b-l) := by
    rw [abs_le]
    constructor
    · linarith only [le_max_left (h-a) (b-l), hw.1, hh]
    · linarith only [le_max_right (h-a) (b-l), hw.2, hl]
  rw [← sq_abs (w-r)]
  exact ⟨pow_le_pow_left₀ (le_max_left _ _) h₁ _, pow_le_pow_left₀ (abs_nonneg _) h₂ _⟩

theorem Slab.bounds {a : TiltRow} (ha : a ∈ profiles) {B : Slab} (hlo : 0 ≤ (B.lo : ℝ))
    {w : ℝ} (hw : w ∈ Set.Icc (B.lo : ℝ) B.hi) {c : Cell} (hc : c.Valid)
    {z : ℂ} (hz : c.ind z = 1) :
    (B.lower a c : ℝ) ≤ ‖translated a w z‖^2 ∧ ‖translated a w z‖^2 ≤ B.upper a c := by
  obtain ⟨hr,hr',hl,hu⟩ := hit hc hz
  obtain ⟨h₀,h₁,h₂⟩ := lens ha hc hr hr'
  obtain ⟨h₃,h₄⟩ := angle_bounds hc z.arg hl hu
  obtain ⟨hs,ht⟩ := segment hw h₁ h₂
  have h₅ : 0 ≤ (c.cosLo : ℝ) := by exact_mod_cast (show 0 ≤ c.cosLo from le_max_left _ _)
  have h₆ := h₅.trans h₃
  have h₇ := hlo.trans hw.1
  have h₈ := h₀.trans h₁
  have h₉ := h₇.trans hw.2
  rw [dist_eq]
  unfold Slab.lower Slab.upper
  push_cast
  refine ⟨add_le_add hs ?_,add_le_add ht ?_⟩
  · exact mul_le_mul (mul_le_mul (mul_le_mul_of_nonneg_left hw.1 (by norm_num)) h₁
      h₀ (by positivity)) h₃ h₅ (by positivity)
  · exact mul_le_mul (mul_le_mul (mul_le_mul_of_nonneg_left hw.2 (by norm_num)) h₂
      h₈ (by positivity)) h₄ h₆ (mul_nonneg (by positivity) (h₈.trans h₂))

private theorem cap_upper {c : Cell} {z : ℂ} (hc : c.Valid) (hz : c.ind z = 1) :
    radiusCap (Complex.normSq z) ≤ capQ (c.hi^2) := by
  have hh := (hit hc hz).2.1
  have he : (capQ (c.hi^2) : ℝ) = radiusCap ((c.hi : ℝ)^2) := by
    unfold capQ radiusCap
    push_cast
    ring
  rw [he, Complex.normSq_eq_norm_sq]
  unfold radiusCap
  gcongr

theorem Slab.test_sound {a : TiltRow} (ha : a ∈ profiles) {B : Slab} (hlo : 0 ≤ (B.lo : ℝ))
    {w : ℝ} (hw : w ∈ Set.Icc (B.lo : ℝ) B.hi) {c : Cell} (hc : c.Valid)
    {z : ℂ} (hz : c.ind z = 1) {q : Quote} (ht : B.test a c q = true) :
    0 < (q.l : ℝ) ∧ (q.l : ℝ) ≤ q.m ∧ 0 ≤ (q.g : ℝ) ∧
    (q.g : ℝ) * (‖translated a w z‖^2 + (B.S : ℝ)^2*radiusCap (Complex.normSq z)) ≤ 2 ∧
    ((q.l : ℝ) ≤ ‖translated a w z‖ ∨ ((q.l : ℝ) = B.δ ∧ (q.g : ℝ) = 0)) := by
  rw [Slab.test, decide_eq_true_eq] at ht
  obtain ⟨hl,hm,hg,hc',hr⟩ := ht
  obtain ⟨hu,hv⟩ := Slab.bounds ha hlo hw hc hz
  have hg' : 0 ≤ (q.g : ℝ) := by exact_mod_cast hg
  refine ⟨by exact_mod_cast hl,by exact_mod_cast hm,hg',?_,?_⟩
  · have hh : (q.g : ℝ) * ((B.upper a c : ℝ) + (B.S : ℝ)^2*capQ (c.hi^2)) ≤ 2 := by
      exact_mod_cast hc'
    exact (mul_le_mul_of_nonneg_left (add_le_add hv
      (mul_le_mul_of_nonneg_left (cap_upper hc hz) (sq_nonneg _))) hg').trans hh
  · rcases hr with h | h
    · have h' : (q.l : ℝ)^2 ≤ B.lower a c := by exact_mod_cast h
      exact Or.inl (le_of_sq_le_sq (h'.trans hu) (norm_nonneg _))
    · exact Or.inr ⟨by exact_mod_cast h.1,by exact_mod_cast h.2⟩

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
