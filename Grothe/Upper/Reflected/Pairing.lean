-- Grothe/Upper/Reflected/Pairing.lean
import Grothe.Upper.Reflected.SplitTail
import Grothe.Upper.Reflected.Projection

/-!
# From weighted Gaussian pairing estimates to an odd coefficient bound

The smaller contour controls the residual against itself. The other
three pairings are finite sums over the first Wick index, with weighted
second-coordinate estimates at a different radius. No estimates on the
polynomial's pointwise magnitude are used.
Agent-ID: codex-0ee5, #1346.
-/

set_option warningAsError true

open Finset Metric
namespace Grothe.Upper.Reflected

def Admissible (α : ℝ) (A : ℂ) : Prop :=
  ‖((1-α : ℝ) : ℂ) + α*A‖ < 1 ∧ ‖((1-α : ℝ) : ℂ) - α*A‖ < 1

noncomputable def cost (α : ℝ) := 1/(α*(1-α/2))

/-- The two vectors are the weighted norms of second-coordinate Wick
coefficients. The norm budgets allow one density comparison per vector. -/
def Matched (A w : ℂ) : Prop :=
  ∃ (n : ℕ) (k : Fin n → ℕ) (x y : Fin n → ℝ) (v : Fin n → ℂ),
    (∀ i, k i ≤ 4780) ∧ (∑ i, x i ^ 2) ≤ 20/19 ∧ (∑ i, y i ^ 2) ≤ 20/19 ∧
    (∀ i, ‖v i‖ ≤ cost (4/100) * (x i * y i)) ∧ w = ∑ i, A^(k i)*v i

theorem Matched.bound {A w : ℂ} (h : Matched A w) (ha : ‖A‖ ≤ (growth : ℝ)) :
    ‖w‖ ≤ 27 * (growth : ℝ)^4780 := by
  obtain ⟨n,k,x,y,v,hk,hx,hy,hv,rfl⟩ := h
  have hc : 0 ≤ cost (4/100) := by norm_num [cost]
  have hg : 1 ≤ (growth : ℝ) := by norm_num [growth,large]
  have hxy : (∑ i, x i*y i) ≤ 20/19 := by
    have hz : ∑ i, x i*y i ≤ ∑ i, (x i^2 + y i^2)/2 :=
      sum_le_sum fun i _ => by linarith only [sq_nonneg (x i - y i)]
    rw [← sum_div, sum_add_distrib] at hz
    linarith only [hz,hx,hy]
  have hs : ∑ i, ‖v i‖ ≤ 27 := by
    refine le_trans (sum_le_sum (fun i _ => hv i)) ?_
    rw [← mul_sum]
    exact (mul_le_mul_of_nonneg_left hxy hc).trans (by norm_num [cost])
  calc
    _ ≤ ∑ i, ‖A^(k i)*v i‖ := norm_sum_le _ _
    _ ≤ ∑ i, (growth : ℝ)^4780 * ‖v i‖ := by
      refine sum_le_sum fun i _ => ?_
      rw [norm_mul, norm_pow]
      exact mul_le_mul_of_nonneg_right ((pow_le_pow_left₀ (norm_nonneg _) ha _).trans
        (pow_le_pow_right₀ hg (hk i))) (norm_nonneg _)
    _ ≤ _ := by
      rw [← mul_sum, mul_comm (27 : ℝ)]
      exact mul_le_mul_of_nonneg_left hs (pow_nonneg (zero_le_one.trans hg) _)

/-- The three cross terms can use the large radius even though the fast
coordinate fails its weighted contour test there. -/
theorem polynomial_bound {r : ℝ} (hr : SecondRate r) {t a b c : ℂ} (ht : ‖t‖ ≤ large)
    (h : Admissible (4/100) (cubic r t) →
      Matched (-cubic (999/1000) t) a ∧ Matched (-cubic (999/1000) t) b ∧
      Matched (-cubic (999/1000) t) c) : ‖a+b-c‖ ≤ 81*(growth : ℝ)^4780 := by
  obtain ⟨ha,hb,hc⟩ := h (hr.tests.2.disk ht)
  have hg := first_growth ht
  linarith only [norm_sub_le (a+b) c, norm_add_le a b, ha.bound hg, hb.bound hg, hc.bound hg]

variable {E : Type*} [NormedAddCommGroup E]

/-- The diagonal determinant in the weighted Gaussian estimate. -/
noncomputable def detCost (α u : ℝ) := 1/(α*(1-α/2+α/2*u^2))

private theorem detCost_le {α r : ℝ} (hα : 0 < α) (hα' : α ≤ 1) (hr : 0 ≤ r)
    (hr' : r ≤ 1) (hl : 0 ≤ r*small-(1-r)*(small : ℝ)^3)
    {t : ℂ} (ht : ‖t‖ = small) :
    detCost α ‖cubic r t‖ ≤ detCost α (r*small-(1-r)*(small : ℝ)^3) := by
  have hm : r*small-(1-r)*(small : ℝ)^3 ≤ ‖cubic r t‖ := by
    refine le_trans ?_ (norm_sub_norm_le _ _)
    rw [norm_mul, norm_mul, norm_pow, Complex.norm_real, Complex.norm_real,
      Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg hr, abs_of_nonneg (sub_nonneg.mpr hr'), ht]
  have ha : 0 < 1-α/2 := by linarith
  exact one_div_le_one_div_of_le (by positivity) (mul_le_mul_of_nonneg_left
    (add_le_add le_rfl (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hl hm 2)
      (by positivity))) hα.le)

theorem determinant_bound {r : ℝ} (hr : SecondRate r) {t : ℂ} (ht : ‖t‖ = small) :
    detCost (95/100) ‖-cubic (999/1000) t‖ * detCost (1/2) ‖cubic r t‖ ≤
      2254522/10^6 := by
  rw [norm_neg]
  have ha := detCost_le (α := 95/100) (r := 999/1000) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num [small]) ht
  have hb := detCost_le (α := 1/2) (r := r) (by norm_num) (by norm_num)
    (by rcases hr with rfl | rfl | rfl <;> norm_num)
    (by rcases hr with rfl | rfl | rfl <;> norm_num)
    (by rcases hr with rfl | rfl | rfl <;> norm_num [small]) ht
  have pos (u : ℝ) : 0 ≤ detCost (1/2) u := by
    unfold detCost
    norm_num
    positivity
  refine (mul_le_mul ha hb (pos _) (by norm_num [detCost, small])).trans ?_
  rcases hr with rfl | rfl | rfl <;> norm_num [detCost, small]

theorem residual_bound {r : ℝ} (hr : SecondRate r) {t v : ℂ} (ht : ‖t‖ = small)
    {e : E} (he : ‖e‖^2 ≤ energyLimit)
    (h : Admissible (95/100) (-cubic (999/1000) t) → Admissible (1/2) (cubic r t) →
      ‖v‖ ≤ detCost (95/100) ‖-cubic (999/1000) t‖ * detCost (1/2) ‖cubic r t‖ * ‖e‖^2) :
    ‖v‖ ≤ (2254522/10^6) * (energyLimit : ℝ) := by
  have hh : Admissible (95/100) (-cubic (999/1000) t) := by
    obtain ⟨hp,hn⟩ := first_test.disk ht.le
    simpa [Admissible, sub_eq_add_neg] using And.intro hn hp
  refine (h hh (hr.tests.1.disk ht.le)).trans ?_
  exact mul_le_mul (determinant_bound hr ht) he (sq_nonneg _) (by norm_num)

/-- A finite family of weighted radial coefficients. All amounts in the
last comparison refer to the unprojected function and the integer sums. -/
structure EnergyData [InnerProductSpace ℂ E] (S : Submodule ℂ E) (F : E) where
  count : ℕ
  basis : Fin count → E
  orth : Orthonormal ℂ basis
  mem : ∀ j, basis j ∈ S
  mass : Fin count → ℝ
  positive : ∀ j, 0 ≤ mass j
  T : Fin count → Fin 112 → ℝ
  b : Fin count → Fin 112 → ℤ
  x : Fin count → Fin 112 → ℤ
  y : Fin count → Fin 112 → ℤ
  rounding : ∀ j i, |(b j i : ℝ) - (↑(2^58 : ℕ) : ℝ)*T j i| ≤ 1
  real_cap : ∀ j i, (x j i).natAbs ≤ 2^78
  imag_cap : ∀ j i, (y j i).natAbs ≤ 2^78
  coeff : ∀ j, inner ℂ (basis j) F = (Real.sqrt (mass j) : ℂ) *
    (⟨radialDot (2^78) (T j) (x j), radialDot (2^78) (T j) (y j)⟩ : ℂ)
  energy : ‖F‖^2 - (∑ j, mass j * (floorEnergy (2^78) (b j) (x j) (y j) : ℝ)) /
    ((↑(2^58 : ℕ) : ℝ) * (↑(2^78 : ℕ) : ℝ))^2 ≤ (energyLimit : ℝ)

theorem EnergyData.control [InnerProductSpace ℂ E] {S : Submodule ℂ E} [S.HasOrthogonalProjection]
    {F : E} (d : EnergyData S F) : ‖F - S.starProjection F‖^2 ≤ energyLimit :=
  (projection_residual S F d.orth d.mem (B := 2^58) (D := 2^78) (by positivity)
    (by positivity) d.mass d.positive d.T d.b d.x d.y d.rounding d.real_cap d.imag_cap
    d.coeff).trans d.energy

/-- A split at the level of odd coefficients, with one common polynomial
projection across all four pairings. -/
theorem reflected_split [InnerProductSpace ℂ E] {r : ℝ} (hr : SecondRate r)
    {h e p : ℕ → ℝ} (hs : ∀ n, h n = e n + p n)
    {S : Submodule ℂ E} [S.HasOrthogonalProjection] {F : E} (d : EnergyData S F)
    (ee lf fl ll : ℂ → ℂ) {R R' : ℝ} (hR : (small : ℝ) < R) (hR' : (large : ℝ) < R')
    (h₁ : ∀ z ∈ ball (0 : ℂ) R, HasSum (fun j => (e j : ℂ)*z^(2*j+1)) (ee z))
    (h₂ : ∀ z ∈ ball (0 : ℂ) R', HasSum (fun j => (p j : ℂ)*z^(2*j+1))
      (lf z + fl z - ll z))
    (ha : ∀ z : ℂ, ‖z‖ = small → Admissible (95/100) (-cubic (999/1000) z) →
      Admissible (1/2) (cubic r z) → ‖ee z‖ ≤ detCost (95/100) ‖-cubic (999/1000) z‖ *
        detCost (1/2) ‖cubic r z‖ * ‖F - S.starProjection F‖^2)
    (hb : ∀ z : ℂ, ‖z‖ = large → Admissible (4/100) (cubic r z) →
      Matched (-cubic (999/1000) z) (lf z) ∧ Matched (-cubic (999/1000) z) (fl z) ∧
      Matched (-cubic (999/1000) z) (ll z)) :
    Split h :=
  ⟨e,p,hs,⟨ee,R,hR,h₁,fun z hz => residual_bound hr hz d.control (ha z hz)⟩,
    ⟨fun z => lf z + fl z - ll z,R',hR',h₂,fun z hz => polynomial_bound hr hz.le (hb z hz)⟩⟩

end Grothe.Upper.Reflected
