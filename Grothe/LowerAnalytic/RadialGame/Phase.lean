import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# A phase bound in two orthogonal frames

For the half-sum and half-difference of two phases, completing the square
in the direction perpendicular to the half-difference saves a square.
A second completion charges the remaining two real components separately.
Averaging at W and at iW eliminates the direction of the test vector.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open scoped ComplexConjugate

noncomputable section

def dot (u v : ℂ) : ℝ := (conj u * v).re

theorem dot_eq (u v : ℂ) : dot u v = u.re*v.re + u.im*v.im := by
  simp [dot, Complex.mul_re]

theorem norm_sq (z : ℂ) : ‖z‖^2 = z.re^2+z.im^2 := by
  rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring

/-- Two pointwise identities for the two halves of a unimodular pair. -/
def Phases (h k : ℂ) : Prop := ‖h‖^2+‖k‖^2=1 ∧ dot h k=0

theorem phases_of_norm {h k : ℂ} (hf : ‖h+k‖ = 1) (hg : ‖h-k‖ = 1) : Phases h k := by
  have ha := congrArg (fun t : ℝ ↦ t^2) hf
  have hb := congrArg (fun t : ℝ ↦ t^2) hg
  unfold Phases
  simp only [norm_sq, dot_eq, Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im] at *
  constructor <;> linarith only [ha,hb]

/-- A trial with an arbitrary dual coefficient. -/
private theorem two_sq (u v : ℂ) {a : ℝ} (ha : 0 < a) :
    2*dot u v ≤ a*‖v‖^2 + ‖u‖^2/a := by
  rw [dot_eq, norm_sq, norm_sq, ← sub_le_iff_le_add', le_div_iff₀ ha]
  linarith only [sq_nonneg (u.re-a*v.re), sq_nonneg (u.im-a*v.im)]

theorem phase_charge {h k : ℂ} (hk : Phases h k) (W : ℂ) {d : ℝ} (hd : 0 < d) :
    ‖k‖^2 + 2*dot W h - 1 - ‖W‖^2 ≤
      d - d*‖W‖^2/(1+d) - d*‖k‖^2 - (dot W k)^2/(1+d) := by
  let a := dot W k
  have h1 : 0 < 1+d := by positivity
  have he : dot (W-(a : ℂ)*k) h = dot W h := by
    have := hk.2
    rw [dot_eq] at this
    simp only [dot_eq, Complex.sub_re, Complex.sub_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
    linarith only [congrArg (fun z ↦ a*z) this]
  have hw : ‖W-(a : ℂ)*k‖^2 ≤ ‖W‖^2-a^2 := by
    have hka : ‖k‖^2 ≤ 1 := by linarith only [hk.1, sq_nonneg ‖h‖]
    have heq : ‖W-(a : ℂ)*k‖^2 = ‖W‖^2-2*a*dot W k+a^2*‖k‖^2 := by
      simp only [norm_sq, dot_eq, Complex.sub_re, Complex.sub_im,
        Complex.re_ofReal_mul, Complex.im_ofReal_mul]
      ring
    rw [heq]
    change ‖W‖^2-2*a*a+a^2*‖k‖^2 ≤ _
    linarith only [mul_le_mul_of_nonneg_left hka (sq_nonneg a)]
  have hs := (two_sq (W-(a : ℂ)*k) h h1).trans
    (add_le_add_right (div_le_div_of_nonneg_right hw h1.le) _)
  rw [he] at hs
  unfold a at hs
  field_simp at hs ⊢
  linarith only [hs, hk.1, congrArg (fun z ↦ d*z) hk.1, congrArg (fun z ↦ d^2*z) hk.1]

private theorem dual_charge (W V k : ℂ) (c : ℝ) {d : ℝ} (hd : 0 < d) :
    c*dot V k - d*‖k‖^2 - (dot W k)^2/(1+d) ≤
      c^2/(4*d)*(‖V‖^2 - (dot W V)^2/(d*(1+d)+‖W‖^2)) := by
  let b := c*dot W V/(d*(1+d)+‖W‖^2)
  have he : 2*dot (((c : ℂ)*V-(b : ℂ)*W)/2) k = c*dot V k-b*dot W k := by
    simp only [dot_eq, Complex.div_ofNat_re, Complex.div_ofNat_im, Complex.sub_re, Complex.sub_im,
      Complex.re_ofReal_mul, Complex.im_ofReal_mul]
    ring
  have hn : ‖((c : ℂ)*V-(b : ℂ)*W)/2‖^2 =
      (c^2*‖V‖^2-2*c*b*dot W V+b^2*‖W‖^2)/4 := by
    simp only [dot_eq, norm_sq, Complex.div_ofNat_re, Complex.div_ofNat_im, Complex.sub_re,
      Complex.sub_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
    ring
  have hs := two_sq (((c : ℂ)*V-(b : ℂ)*W)/2) k hd
  rw [he, hn] at hs
  have hx : b*dot W k - (dot W k)^2/(1+d) ≤ (1+d)*b^2/4 := by
    have h1 : 0 < 1+d := by positivity
    field_simp
    linarith only [sq_nonneg ((1+d)*b - 2*dot W k)]
  have hid : (c^2*‖V‖^2-2*c*b*dot W V+b^2*‖W‖^2)/4/d+(1+d)*b^2/4 =
      c^2/(4*d)*(‖V‖^2 - (dot W V)^2/(d*(1+d)+‖W‖^2)) := by
    have hu : 0 < d*(1+d)+‖W‖^2 := by positivity
    unfold b
    field_simp
    ring
  rw [← hid]
  linarith only [hs, hx]

/-- The cost tested against the remote cubic V. -/
def loss (c : ℝ) (W V h k : ℂ) : ℝ := c*dot V k - ‖h-W‖^2

private theorem cost {h k : ℂ} (hk : Phases h k) (c : ℝ) (W V : ℂ)
    {d : ℝ} (hd : 0 < d) :
    loss c W V h k ≤ d - d*‖W‖^2/(1+d) +
      c^2/(4*d)*(‖V‖^2 - (dot W V)^2/(d*(1+d)+‖W‖^2)) := by
  have he : ‖h-W‖^2 = ‖h‖^2-2*dot W h+‖W‖^2 := by
    simp only [norm_sq, dot_eq, Complex.sub_re, Complex.sub_im]
    ring
  unfold loss
  linarith only [hk.1, he, phase_charge hk W hd, dual_charge W V k c hd]

def base (s d : ℝ) := d - d*s/(1+d)

def rate (c s d : ℝ) := c^2/8*(1/d + (1+d)/(d*(1+d)+s))

/-- The frame rotates, while the two responses are allowed to vary freely. -/
theorem quarter_turn {h k h' k' : ℂ} (hk : Phases h k) (hk' : Phases h' k')
    (c : ℝ) (W V : ℂ) {d s : ℝ} (hd : 0 < d) (hs : 0 ≤ s) (hw : s ≤ ‖W‖^2) :
    (loss c W V h k + loss c (Complex.I*W) V h' k') / 2 ≤
      base s d + rate c s d * ‖V‖^2 := by
  have ha := cost hk c W V hd
  have hb := cost hk' c (Complex.I*W) V hd
  rw [norm_mul, Complex.norm_I, one_mul] at hb
  have he : (dot W V)^2 + (dot (Complex.I*W) V)^2 = ‖W‖^2*‖V‖^2 := by
    simp only [dot_eq, norm_sq, Complex.I_mul_re, Complex.I_mul_im]
    ring
  have hu : 0 < d*(1+d)+‖W‖^2 := by positivity
  have hl : 0 < d*(1+d)+s := by positivity
  have hc : base (‖W‖^2) d ≤ base s d :=
    sub_le_sub_left (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hw hd.le) (by positivity)) _
  have hr : rate c (‖W‖^2) d ≤ rate c s d :=
    mul_le_mul_of_nonneg_left (add_le_add_right
      (div_le_div_of_nonneg_left (by positivity) hl (add_le_add_right hw _)) _) (by positivity)
  refine le_trans ?_ (add_le_add hc (mul_le_mul_of_nonneg_right hr (sq_nonneg ‖V‖)))
  refine (div_le_div_of_nonneg_right (add_le_add ha hb) (by norm_num : (0 : ℝ) ≤ 2)).trans_eq ?_
  have hi : c^2/(4*d)*(‖V‖^2 - (dot W V)^2/(d*(1+d)+‖W‖^2)) +
      c^2/(4*d)*(‖V‖^2 - (dot (Complex.I*W) V)^2/(d*(1+d)+‖W‖^2)) =
      2 * rate c (‖W‖^2) d * ‖V‖^2 := by
    rw [← mul_add, sub_add_sub_comm, ← add_div, he]
    unfold rate
    field_simp
    ring
  unfold base
  linarith only [hi]

/-- Linear coefficient for a trial scaled by the modulus of the remote cubic. -/
def linearCost (c s d : ℝ) := (1-s)*d + c^2/(8*d)

/-- Quadratic coefficient for the scaled trial. -/
def squareCost (c s d : ℝ) := s*d^2 + c^2/(8*s)

private theorem scaled_cost {c s d y : ℝ} (hd : 0 < d) (hy : 0 < y)
    (hs : 0 < s) (hu : s ≤ 1) :
    base s (d*y) + rate c s (d*y)*y^2 ≤
      linearCost c s d * y + squareCost c s d * y^2 := by
  have hx := mul_pos hd hy
  have hb : base s (d*y) ≤ (1-s)*(d*y) + s*(d*y)^2 := by
    have h : base s (d*y) = (1-s)*(d*y) + s*(d*y)^2/(1+d*y) := by
      unfold base
      field_simp
      ring
    rw [h]
    exact add_le_add le_rfl (div_le_self (by positivity) (by linarith only [hx]))
  have hq : (1+d*y)/(d*y*(1+d*y)+s) ≤ 1/s := by
    rw [div_le_div_iff₀ (by positivity) hs]
    linarith only [mul_le_mul_of_nonneg_left hu hx.le, sq_nonneg (d*y)]
  have hr : rate c s (d*y) ≤ c^2/8*(1/(d*y) + 1/s) :=
    mul_le_mul_of_nonneg_left (add_le_add le_rfl hq) (by positivity)
  refine (add_le_add hb (mul_le_mul_of_nonneg_right hr (sq_nonneg y))).trans_eq ?_
  unfold linearCost squareCost
  field_simp
  ring

/-- For 0 < s ≤ 1 take the dual variable d·‖V‖.
The linear term can now use Janson's first moment estimate. -/
theorem quarter_turn_scaled {h k h' k' : ℂ} (hk : Phases h k) (hk' : Phases h' k')
    (c : ℝ) (W V : ℂ) {d s : ℝ} (hd : 0 < d) (hs : 0 < s) (hu : s ≤ 1)
    (hw : s ≤ ‖W‖^2) :
    (loss c W V h k + loss c (Complex.I*W) V h' k') / 2 ≤
      linearCost c s d * ‖V‖ + squareCost c s d * ‖V‖^2 := by
  rcases eq_or_ne V 0 with rfl | hv
  · simp [loss, dot]
    linarith only [sq_nonneg ‖h-W‖, sq_nonneg ‖h'-Complex.I*W‖]
  have hy := norm_pos_iff.mpr hv
  exact (quarter_turn hk hk' c W V (mul_pos hd hy) hs.le hw).trans (scaled_cost hd hy hs hu)

end
end Grothe.LowerAnalytic.RadialGame
