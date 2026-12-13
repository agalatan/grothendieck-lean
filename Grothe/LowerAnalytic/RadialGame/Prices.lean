import Grothe.LowerAnalytic.RadialGame.Forms
import Grothe.LowerAnalytic.RadialGame.Energy

/-!
# Explicit energy estimates for the middle range

Each of the two radial trials uses 1,680 intervals of width 1/240 in the
squared radius. The integers encode positive dual variables by trial.
The bounds are checked from rational arithmetic in fee.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory ProbabilityTheory Grothe.Lower HalfTilt

/-- Use a sign test to propose a trial by rational bisection. The
certificate checks the price at the result independently of the test. -/
private def bisect (left : ℚ → Bool) : ℕ → ℚ → ℚ → ℚ
  | 0, l, r => (l+r)/2
  | n+1, l, r =>
    let d := (l+r)/2
    if left d then bisect left n d r else bisect left n l d

private def rounded (test : ℚ → Bool) : ℕ :=
  let d := bisect test 24 (1/1000000) 2
  (Rat.floor (100000*d + 1/2)).toNat - 1

/-- Try the derivatives of both prices when the directional trial is available.
The list still records only one integer per annulus. -/
private def choose (s c : ℚ) : ℕ :=
  let w := c^2/8
  let i := rounded fun d =>
    let u := d + s/(1+d)
    decide ((1-s/(1+d)^2)*(1-w/u^2) < w/d^2)
  if 0 < s ∧ s ≤ 1 then
    let j := rounded fun d => decide ((56419/100000)*(1-s-2*w/d^2) + s*d < 0)
    if price c s (trial j) < price c s (trial i) then j else i
  else i

/-- The two lists can be compared with the independent rational replay. -/
def schedule (m : Method) : List ℕ :=
  if m = .projection then [] else
    let v := plane m
    (List.range 1680).map fun i =>
      choose (radiusMin v.a v.b ((i : ℚ)/240) (((i : ℚ)+1)/240)) v.c

private def good (m : Method) : Bool :=
  let v := plane m
  decide (0 ≤ v.b ∧ 0 < v.c ∧ v.r = 0 ∧ (schedule m).length * (1/240 : ℚ) ≤ 1024 ∧
    1+v.a^2+v.b^2/2 + fee v.a v.b v.c (1/240) 0 (schedule m) ≤ v.D)

/-- Two finite, signed sums with outward rounding. -/
theorem schedules_checked :
    good .small = true ∧ good .middle = true := by
  native_decide

theorem planes {n : ℕ} (hn : 0 < n) {h k : L2G (n+1)}
    (hf : h+k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : h-k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (h1 : ‖h‖^2 + ‖k‖^2 = 1)
    {t q : ℝ} (ht : (inner ℂ (zeta0 n) h).re = t)
    (hp : ‖k‖^2 ≤ 1 - t^2 - q) (m : Method) :
    let v := plane m
    ‖k‖^2 ≤ (v.D : ℝ) - 2*v.a*t + v.b*(inner ℂ (vL (n+1) 0) h).re -
      v.c*‖(remote n).starProjection k‖ - v.r*(t^2+q) := by
  by_cases hm : m = .projection
  · subst m
    simp [plane]
    linarith only [hp]
  have ok : good m = true := by
    obtain ⟨h₂,h₃⟩ := schedules_checked
    cases m
    · contradiction
    · exact h₂
    · exact h₃
  obtain ⟨hb,hc,hr,hl,hf'⟩ := of_decide_eq_true ok
  let v := plane m
  have he : fee v.a v.b v.c (1/240) 0 (schedule m) ≤ v.D-(1+v.a^2+v.b^2/2) :=
    le_sub_iff_add_le'.mpr hf'
  have hu := energy_le hn hf hg h1 hb hc (by norm_num : (0 : ℚ) ≤ 1/240) (schedule m) hl he
  dsimp only
  rw [hr,Rat.cast_zero,zero_mul,sub_zero]
  have hid : 1+v.a^2+v.b^2/2+(v.D-(1+v.a^2+v.b^2/2)) = v.D := by ring
  rw [ht, hid] at hu
  exact hu

end Grothe.LowerAnalytic.RadialGame
