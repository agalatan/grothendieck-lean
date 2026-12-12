-- Grothe/Lower/JointLift.lean
import Grothe.Lower.JointSheet

/-!
# Five choices of support for the 51% witness

The remaining analytic inputs on [.30,.69] are an elliptic support and
two displaced estimates. The visible tangent and the lower bound for
the quintic displacement are used only where their signs permit it.
Source: #1354, sections 2–4. Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

namespace Grothe.Lower.Joint.Second

def e : ℚ := rate weight
def j : ℚ := fifth weight
def η : ℚ := 1364/10000
def κ : ℚ := 177/1000
def α : ℚ := (j-C*e/ε)/(κ-C*(4/5)/ε)

def row : Sheet :=
  ⟨factor weight false, reserve weight false, 0, 0, j, 1-j, 0, 0, 0, 0, 0, e+j⟩

def ellipse : Sheet :=
  let A := (e-α*(4/5))/ε
  ⟨A, j/A, 0, 0, j+α*(579158/10^6), 1-j, α*(438/1000)/2, 0, 0, α*(85/10000)/2, 0, e+j⟩

structure Node where
  v : ℚ
  G : ℚ
  b : ℚ
  c : ℚ
  a : ℚ

def left : Node :=
  ⟨360*1118/10^6/(4/5), 712691/10^6, 731936/10^6, 155446/10^6, 9059/10^6⟩

def right : Node :=
  ⟨370*1133/10^6/(4/5), 712666/10^6, 743834/10^6, 156377/10^6, 8686/10^6⟩

def a₀ : ℚ := 1/η - 46/10
def a₂ : ℚ := 5/4 + 1/η - 275/100
def h₀ : ℚ := (145/100-a₂*(6/10))/(a₀*a₂-1)
def h₂ : ℚ := (a₀*(145/100)-6/10)/(a₀*a₂-1)
def anchor : ℚ := 69/100
def o : ℚ := 16/65
def Node.x (n : Node) : ℚ := (4/5)*n.v*(-65846/10^6)
def Node.y (n : Node) : ℚ := (4/5)*n.v*(-37758/10^6)
def rt (upper : Bool) : ℚ :=
  if upper then 14142135624/10^10 else 14142135623/10^10

/-- After taking the tangent, the affine coefficient g + ht of the
quintic displacement contributes to both the t² and tz terms. -/
def node (n : Node) (τ : ℚ) (upper : Bool) : Sheet :=
  let r := j-o*η
  let A := (e-o*(4/5)-r)/(ε-C)
  let g := 2*(h₀*anchor-(5/4)*τ*h₂)
  let h := -2*h₀
  let d := -η*(71022/10^5)-n.a
  ⟨A, (j+r-A*C)/A, -o*n.x/A, -o*n.y/A,
    r+o*(n.G-anchor^2+2*n.b*anchor+(4/5)*n.v^2+(5/4)*(τ^2-2*τ*n.c)+g*d-
      (n.x^2+n.y^2)/η),
    1-r+o*h*η*(3/4), o*n.b-o*(g*η*(3/4)+h*d)/2, o*(4/5), o*(4/5)*n.v,
    o*(g*η/8+rt upper*τ/2), o*h*η/8, e+j-o*(4/5+η)⟩

def Elliptic (w : Point) : Prop :=
  4/5*w.s - 177/1000*w.mass ≤ 579158/10^6 - 438/1000*w.t - 85/10000*w.z

/-- The displaced estimate at the actual visible coefficient W. -/
def Node.holds (n : Node) (w : Point) (W : ℝ) : Prop :=
  let D := (η : ℝ)*W - n.a
  w.value 1 ≤ n.G + w.t^2 - (anchor : ℝ)^2 +
      2*((n.b : ℝ)+h₀*D)*(anchor-w.t) + 4/5*(w.u-n.v)^2 -
      5/4*(2/5*Real.sqrt 2*w.z+n.c+h₂*D)^2 -
      η*((w.x-n.x/(η : ℝ))^2+(w.y-n.y/(η : ℝ))^2)

/-- Where the additional covers do not already prove the claim. -/
def Needed (t : ℝ) : Prop := 444/1000 < t ∧ (t < 51/100 ∨ 598/1000 < t)

/-- These restricted hypotheses suffice for all of the original 96 leaves. -/
structure Inputs (w : Point) (W : ℝ) : Prop where
  elliptic : w.t < 51/100 → 42/100 ≤ w.u → Elliptic w
  first : 598/1000 < w.t → 147/400 ≤ w.u → w.u ≤ 231/400 → left.holds w W
  second : 3909/6400 ≤ w.t → 21/40 ≤ w.u → w.u ≤ 63/100 → right.holds w W

theorem row_bound {w : Point} (hv : Feasible w) : w.value weight ≤ row.eval w := by
  have h := hv.charge (l := weight) (b := false) (by decide +kernel)
  simpa [row, Sheet.eval, j, e, fee, spent] using h

theorem ellipse_bound {w : Point} (hv : Feasible w) (he : Elliptic w) :
    w.value weight ≤ ellipse.eval w := by
  have h := hv.sum
  have h' := hv.diff
  have hp := hv.linear
  norm_num [Elliptic, Point.value, Point.cost, Sheet.eval, ellipse, e, j, weight, rate, fifth,
    α, κ, C, ε] at he ⊢
  linarith only [h, h', hp, he]

private theorem root_bound (z : ℝ) :
    ∃ b : Bool, (rt b : ℝ)*z ≤ Real.sqrt 2*z := by
  rcases le_total 0 z with h | h
  · refine ⟨false, mul_le_mul_of_nonneg_right ?_ h⟩
    apply Real.le_sqrt_of_sq_le
    norm_num [rt]
  · refine ⟨true, mul_le_mul_of_nonpos_right ?_ h⟩
    apply (Real.sqrt_le_iff.mpr ⟨by norm_num [rt], by norm_num [rt]⟩)

set_option maxHeartbeats 1400000 in
theorem node_bound {w : Point} (hv : Feasible w) (ht : w.t ≤ (anchor : ℝ))
    {n : Node} {W : ℝ} (hn : n.holds w W)
    (hW : 3/4*w.t-1/4*w.z-71022/10^5 ≤ W) {τ : ℚ} (hτ : 0 ≤ τ) :
    ∃ b : Bool, w.value weight ≤ (node n τ b).eval w := by
  obtain ⟨b,hb⟩ := root_bound w.z
  unfold Node.holds at hn
  dsimp only at hn
  set D := (η : ℝ)*W - n.a
  have hD : (η : ℝ)*(3/4*w.t-1/4*w.z-71022/10^5)-n.a ≤ D :=
    sub_le_sub (mul_le_mul_of_nonneg_left hW (by norm_num [η])) le_rfl
  have htau : 0 ≤ (τ : ℝ) := Rat.cast_nonneg.mpr hτ
  have hm : 2*((h₀ : ℝ)*(anchor-w.t)-5/4*τ*h₂) ≤ 0 := by
    have hh : (h₀ : ℝ) < 0 := by norm_num [h₀, a₀, a₂, η]
    have hi : 0 < (h₂ : ℝ) := by norm_num [h₂, a₀, a₂, η]
    linarith only [mul_nonpos_of_nonpos_of_nonneg hh.le (sub_nonneg.mpr ht),
      mul_nonneg htau hi.le]
  have h₁ := mul_le_mul_of_nonpos_left hD hm
  have h₂' := sq_nonneg (2/5*Real.sqrt 2*w.z+n.c+h₂*D-(τ : ℝ))
  have h₃ := mul_le_mul_of_nonneg_left hb htau
  refine ⟨b, ?_⟩
  norm_num [Sheet.eval, node, Point.value, Point.cost, j, e, weight, rate, fifth, C, ε, o,
    η, anchor] at hn h₁ ⊢
  linarith only [hv.sum, hv.diff, hv.bessel, hv.linear, hn, h₁, h₂', h₃,
    show w.directions = w.x^2+w.y^2 from rfl]

end Grothe.Lower.Joint.Second
