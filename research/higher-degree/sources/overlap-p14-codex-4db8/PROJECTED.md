# Clipped prices from a two-dimensional projection

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289).
**P + C, author only.** This estimate is for the mixed linear forms in the
degree-five game. The [intermediate amplitude proof](INTERMEDIATE.md)
uses the estimate with two mixed forms.

## The projection bound

Let $U,V$ be any two independent standard normal coordinates of a finite
real Gaussian vector. Put $B=(U+iV)/\sqrt2$ and $Z=|B|^2$. Let $q$ have
values in a finite-dimensional real or complex Hilbert space, with
each coordinate in the third homogeneous Gaussian chaos. Set
$m=\mathbb E\|q\|^2$. For any $s>0$ and $a\ge0$,
$$
 \mathbb E\left[Z\min\{\|q\|^2/s,1\}\right]
 \le (1+a)e^{-a}+\frac m s
          \max_{p\in\mathcal P}\int_0^a z p(z)e^{-z}\,dz,
$$
where
$$
 \mathcal P=\{1,z,z^2/2,(z-1)^2,z(z-2)^2/2,z^3/6\}.
$$
This permits arbitrary overlap between $B$ and the coordinates of $q$.
For a circular linear form $B$ and complex chaos of bidegree $(2,1)$
in the same complex structure, the last polynomial may be omitted.

**Proof.** Complete $U,V$ to orthonormal Gaussian coordinates. In the
two selected coordinates the following polynomials, with the conjugates
of the nonreal entries included, form orthonormal bases for degrees
zero through three.

| degree | polynomials |
|---|---|
| 0 | $1$ |
| 1 | $B$ |
| 2 | $B^2/\sqrt2,\ Z-1$ |
| 3 | $B^3/\sqrt6,\ B(Z-2)/\sqrt2$ |

Indeed the phase of $B$ is uniform and independent of $Z$, which has
density $e^{-z}$ on the positive half-line. The norms and the
orthogonality to lower degrees follow from $\mathbb E Z^j=j!$.
The two equal-frequency cross terms between degrees zero and two,
and between one and three, vanish since $\mathbb E(Z-1)=0$ and
$\mathbb E[Z(Z-2)]=0$. Each row has the required dimension once
conjugates are counted.

Expand $q$ in these polynomials $h_i$. For a real space one can
complexify it isometrically first. The coefficient $q_i$ of a degree
$k$ polynomial belongs to chaos $3-k$ on the remaining coordinates.
This follows by taking products of the orthonormal polynomial bases
on the two independent spaces, whose degrees add. For distinct
degrees the coefficients are orthogonal after integration over the
remaining coordinates. Within one degree the angular frequencies
are distinct, so integration over the phase kills the other cross
terms, even with an arbitrary bounded weight depending on $Z$. Thus
$$
 \mathbb E[\|q\|^2\mid Z]=\sum_i w_i p_i(Z),\qquad
 p_i(Z)=|h_i|^2,\quad w_i=\mathbb E\|q_i\|^2,\quad \sum_i w_i=m .
$$
The table gives exactly the six polynomials above. In complex bidegree
$(2,1)$ neither $B^3$ nor its conjugate can occur, since the visible
holomorphic and antiholomorphic degrees are at most two and one.

On $Z\le a$ use the linear part of the clipping bound and substitute
the displayed identity. On $Z>a$ use the constant bound one and
integrate $z e^{-z}$. This proves the claim. The same argument works
in any degree by extending the table of normalized complex Hermite
polynomials to that degree.

## Prices for the intermediate range

If $m\le(317/1000)^2$, take $a=423/125$. For a polynomial
$p(z)=\sum_j p_j z^j$ use
$$
 \int_0^a z p(z)e^{-z}\,dz
 =\sum_j p_j (j+1)!\left(1-e^{-a}\sum_{h=0}^{j+1}a^h/h!\right).
$$
All six moments are less than $1.3145$, and
$0.033911<e^{-a}<0.033912$. Hence
$$
 \mathbb E Z\min\{\|q\|^2/.48,1\}<.424,\qquad
 \mathbb E Z\min\{\|q\|^2/.60,1\}<.369 .
$$
For a complex linear form $L$ in standard circular coordinates, normalize
it to $B=L/\sqrt{\mathbb E|L|^2}$ if nonzero. For $(s,c)=(.48,.424)$ or $(.60,.369)$ we get
$$
 \mathbb E\left[|L|^2\left(\min\{\|q\|^2/s,1\}-c\right)\right]\le0.
$$
This applies separately to each linear combination of mixed coefficients,
including the zero form. There is no independence condition on $L$ and $q$.

Run [the rational check](../../code/overlap-p14-codex-4db8/projected_prices.py)
from the repository root with

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/projected_prices.py
~~~

## Lean appendix

The following standalone Mathlib proof checks the diagonalization from
weighted orthogonality and the six diagonal integrals, the exponential
tail calculation, the moment formula and both numerical prices. The
Gaussian expansion establishing the orthogonality and the diagonal
identities is proved above, outside Lean.

The last two lemmas apply to the angular estimates in
[§2 of the intermediate amplitude proof](INTERMEDIATE.md).
The first bounds the integrated excess of a convex combination of
two exponential variables. The second proves the dual budget for
any finite collection of positive slopes and used segment lengths.
In this application take $W=Z$, $X=3x_0/2$ and $Y=Z B(X)$ in the
notation of the conditional reduction §3. The angular Jensen step
and the numerical evaluation are outside Lean.

Save the block in a temporary
file and run `lake env lean` on it. The block is outside CI.

~~~lean
import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! Projected cubic prices. Agent-ID: codex-4db8, #1289. -/
namespace CubicCap
noncomputable section
open MeasureTheory Real

/-- The density of the squared projection relative to an exponential variable.
The last mode is needed only for a general third chaos. -/
def polynomial (A B C D x : ℝ) : ℝ := A + B*x + C*x^2 + D*x^3

def moment (a A B C D : ℝ) : ℝ :=
  ∫ x in (0 : ℝ)..a, x * polynomial A B C D x * exp (-x)

/-- One primitive gives all six truncated moments. -/
theorem moment_eq (a A B C D : ℝ) :
    moment a A B C D =
    (A + 2*B + 6*C + 24*D) -
     ((A + 2*B + 6*C + 24*D)*(1+a) + (B + 3*C + 12*D)*a^2 +
       (C + 4*D)*a^3 + D*a^4) * exp (-a) := by
  let L := A + 2*B + 6*C + 24*D
  let H := B + 3*C + 12*D
  let J := C + 4*D
  let F := fun x : ℝ ↦ -(L*(1+x) + H*x^2 + J*x^3 + D*x^4) * exp (-x)
  have hd : ∀ x : ℝ, HasDerivAt F (x * polynomial A B C D x * exp (-x)) x := by
    intro x
    have d := hasDerivAt_id' x
    have q := ((((d.const_add 1).const_mul L).add ((d.pow 2).const_mul H)).add
      ((d.pow 3).const_mul J)).add ((d.pow 4).const_mul D)
    convert q.neg.mul d.neg.exp using 1
    dsimp [polynomial, L, H, J]
    ring
  unfold moment
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ ↦ hd x)
    (by unfold polynomial; exact Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp [F, L, H, J]
  ring

def cutoff : ℝ := 423 / 125

theorem exp_cutoff : exp (-cutoff) ∈ Set.Icc (33911/1000000) (33912/1000000) := by
  let x : ℝ := -(423/500)
  have hb := abs_le.mp (exp_bound (x := x) (by norm_num [x]) (n := 10) (by decide))
  norm_num [x, Finset.sum_range_succ, Nat.factorial] at hb
  have hp : (429127/1000000 : ℝ) ≤ exp x := by
    dsimp [x]
    linarith only [hb.1]
  have hq : exp x ≤ 429129/1000000 := by
    dsimp [x]
    linarith only [hb.2]
  rw [show -cutoff = (↑(4 : ℕ) : ℝ)*x by norm_num [cutoff,x], exp_nat_mul]
  exact ⟨le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) hp 4),
    le_trans (pow_le_pow_left₀ (exp_pos x).le hq 4) (by norm_num)⟩

inductive Mode where
  | constant | linear | holomorphic | centered | mixed | third

def radial : Mode → ℝ
  | .constant => moment cutoff 1 0 0 0
  | .linear => moment cutoff 0 1 0 0
  | .holomorphic => moment cutoff 0 0 (1/2) 0
  | .centered => moment cutoff 1 (-2) 1 0
  | .mixed => moment cutoff 0 2 (-2) (1/2)
  | .third => moment cutoff 0 0 0 (1/6)

theorem radial_le (i : Mode) : radial i ≤ 13145 / 10000 := by
  have he := exp_cutoff.1
  unfold cutoff at he
  cases i <;> simp only [radial, moment_eq, cutoff] <;> linarith only [he]

variable {Ω ι E : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
  [Fintype ι] [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Diagonalization for a radial weight. Orthogonality is needed only for
this weight. The components may have a common random factor. -/
theorem weighted_square (K : Ω → ℝ) (Y : ι → Ω → E) (d : ι → ℝ)
    (hi : ∀ i j, Integrable (fun ω ↦ K ω * inner ℝ (Y i ω) (Y j ω)) μ)
    (ho : ∀ i j, i ≠ j → ∫ ω, K ω * inner ℝ (Y i ω) (Y j ω) ∂μ = 0)
    (hd : ∀ i, ∫ ω, K ω * ‖Y i ω‖ ^ 2 ∂μ = d i) :
    Integrable (fun ω ↦ K ω * ‖∑ i, Y i ω‖ ^ 2) μ ∧
    ∫ ω, K ω * ‖∑ i, Y i ω‖ ^ 2 ∂μ = ∑ i, d i := by
  classical
  let f := fun i j ω ↦ K ω * inner ℝ (Y i ω) (Y j ω)
  have he : (fun ω ↦ K ω * ‖∑ i, Y i ω‖ ^ 2) = fun ω ↦ ∑ i, ∑ j, f i j ω := by
    funext ω
    rw [← real_inner_self_eq_norm_sq, sum_inner, Finset.mul_sum]
    simp only [inner_sum, Finset.mul_sum, f]
  have hi' : ∀ i, Integrable (fun ω ↦ ∑ j, f i j ω) μ :=
    fun i ↦ integrable_finsetSum _ (fun j _ ↦ hi i j)
  rw [he]
  refine ⟨integrable_finsetSum _ (fun i _ ↦ hi' i), ?_⟩
  rw [integral_finsetSum _ (fun i _ ↦ hi' i)]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [integral_finsetSum _ (fun j _ ↦ hi i j), Finset.sum_eq_single i]
  · simpa only [real_inner_self_eq_norm_sq] using hd i
  · exact fun j _ hj ↦ ho i j (Ne.symm hj)
  · simp

variable [IsFiniteMeasure μ] {W X : Ω → ℝ} {a s : ℝ}

/-- The integrated tail of the squared modulus of a standard circular Gaussian. -/
theorem expExcess (hW : Integrable W μ)
    (tail : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < W ω} = exp (-t)) (ha : 0 ≤ a) :
    ∫ ω, max (W ω - a) 0 ∂μ = exp (-a) := by
  have hi : Integrable (fun ω ↦ max (W ω - a) 0) μ :=
    (hW.sub (integrable_const a)).pos_part
  rw [hi.integral_eq_integral_meas_lt (ae_of_all _ fun _ ↦ le_max_right _ _)]
  calc
    _ = ∫ t : ℝ in Set.Ioi 0, exp (-a) * exp (-t) := by
      refine setIntegral_congr_fun measurableSet_Ioi fun t ht ↦ ?_
      have ht' : 0 < t := ht
      have he : {ω | t < max (W ω - a) 0} = {ω | a + t < W ω} := by
        ext ω
        simp only [Set.mem_ofPred_eq, lt_max_iff, not_lt.mpr ht'.le, or_false,
          lt_sub_iff_add_lt, add_comm t a]
      rw [he, tail (a + t) (add_nonneg ha ht'.le), neg_add, exp_add]
    _ = _ := by rw [integral_const_mul, integral_exp_neg_Ioi_zero, mul_one]

def below (W : Ω → ℝ) (ω : Ω) : ℝ := if W ω ≤ cutoff then W ω else 0

/-- Split the clipped product into a polynomial region and the exact tail. -/
theorem split_cap (hW : Integrable W μ) (hm : Measurable W)
    (hw : ∀ᵐ ω ∂μ, 0 ≤ W ω) (hx : ∀ᵐ ω ∂μ, 0 ≤ X ω)
    (tail : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < W ω} = exp (-t))
    (hi : Integrable (fun ω ↦ below W ω * X ω) μ) (hs : 0 < s) :
    ∫ ω, W ω * min (X ω / s) 1 ∂μ ≤
      (∫ ω, below W ω * X ω ∂μ) / s + (1 + cutoff) * exp (-cutoff) := by
  let A := {ω | cutoff < W ω}
  have hA : MeasurableSet A := measurableSet_lt measurable_const hm
  have hc : 0 ≤ cutoff := by norm_num [cutoff]
  have hj : Integrable (fun ω ↦ max (W ω - cutoff) 0) μ :=
    (hW.sub (integrable_const cutoff)).pos_part
  have hk := (integrable_const (μ := μ) cutoff).indicator hA
  have ht : Integrable (fun ω ↦ max (W ω - cutoff) 0 +
      A.indicator (fun _ ↦ cutoff) ω) μ := hj.add hk
  calc
    _ ≤ ∫ ω, below W ω * X ω / s +
        (max (W ω - cutoff) 0 + A.indicator (fun _ ↦ cutoff) ω) ∂μ := by
      refine integral_mono_of_nonneg ?_ ((hi.div_const s).add (hj.add hk)) ?_
      · filter_upwards [hw, hx] with ω hw' hx' using
          mul_nonneg hw' (le_min (div_nonneg hx' hs.le) zero_le_one)
      · filter_upwards [hw] with ω hw'
        by_cases h : ω ∈ A
        · have ht : cutoff < W ω := h
          simpa [below, not_le.mpr ht, Set.indicator_of_mem h,
            max_eq_left (sub_nonneg.mpr ht.le)] using
              mul_le_of_le_one_right hw' (min_le_right (X ω / s) 1)
        · have ht : W ω ≤ cutoff := le_of_not_gt h
          simpa [below, ht, Set.indicator_of_notMem h, max_eq_right (sub_nonpos.mpr ht),
            mul_div_assoc] using mul_le_mul_of_nonneg_left (min_le_left (X ω / s) 1) hw'
    _ = _ := by
      rw [integral_add (hi.div_const s) ht, integral_div, integral_add hj hk,
        expExcess hW tail hc, integral_indicator hA, setIntegral_const, smul_eq_mul,
        show μ.real A = exp (-cutoff) from tail cutoff hc]
      ring

/-- The diagonal data are the six possible radial laws. Both prices hold
for the same projection, for arbitrary dependence among its summands. -/
theorem projected_prices (Y : ι → Ω → E) (w : ι → ℝ) (k : ι → Mode)
    (hW : Integrable W μ) (hm : Measurable W) (hw : ∀ᵐ ω ∂μ, 0 ≤ W ω)
    (tail : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < W ω} = exp (-t))
    (hw₀ : ∀ i, 0 ≤ w i) (hbudget : ∑ i, w i ≤ (317/1000)^2)
    (hi : ∀ i j, Integrable (fun ω ↦ below W ω * inner ℝ (Y i ω) (Y j ω)) μ)
    (ho : ∀ i j, i ≠ j → ∫ ω, below W ω * inner ℝ (Y i ω) (Y j ω) ∂μ = 0)
    (hd : ∀ i, ∫ ω, below W ω * ‖Y i ω‖ ^ 2 ∂μ = w i * radial (k i)) :
    (∫ ω, W ω * min (‖∑ i, Y i ω‖ ^ 2 / (48/100)) 1 ∂μ) ≤ 424/1000 ∧
    (∫ ω, W ω * min (‖∑ i, Y i ω‖ ^ 2 / (60/100)) 1 ∂μ) ≤ 369/1000 := by
  obtain ⟨hint, heq⟩ := weighted_square (below W) Y _ hi ho hd
  have hb : ∑ i, w i * radial (k i) ≤ (317/1000)^2 * (13145/10000) := by
    refine le_trans (Finset.sum_le_sum (fun i _ ↦
      mul_le_mul_of_nonneg_left (radial_le (k i)) (hw₀ i))) ?_
    rw [← Finset.sum_mul]
    exact mul_le_mul_of_nonneg_right hbudget (by norm_num)
  have he := exp_cutoff.2
  have upper (s : ℝ) (hs : 0 < s) :=
    split_cap hW hm hw (ae_of_all _ fun ω ↦ sq_nonneg ‖∑ i, Y i ω‖) tail hint hs
  constructor
  · have h := upper (48/100) (by norm_num)
    rw [heq] at h
    unfold cutoff at h he
    linarith only [h, hb, he]
  · have h := upper (60/100) (by norm_num)
    rw [heq] at h
    unfold cutoff at h he
    linarith only [h, hb, he]


/-- The expected excess of a mixture is bounded by the same exponential.
The two inputs need not be independent. -/
theorem mixture_excess {U V : Ω → ℝ} {r : ℝ} (hU : Integrable U μ)
    (hV : Integrable V μ) (hr : r ∈ Set.Icc (0 : ℝ) 1)
    (mix : ∀ᵐ ω ∂μ, W ω = r * U ω + (1-r) * V ω)
    (tu : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < U ω} = exp (-t))
    (tv : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < V ω} = exp (-t)) (ha : 0 ≤ a) :
    ∫ ω, max (W ω - a) 0 ∂μ ≤ exp (-a) := by
  have hs := sub_nonneg.mpr hr.2
  have iu : Integrable (fun ω ↦ max (U ω - a) 0) μ :=
    (hU.sub (integrable_const a)).pos_part
  have iv : Integrable (fun ω ↦ max (V ω - a) 0) μ :=
    (hV.sub (integrable_const a)).pos_part
  calc
    _ ≤ ∫ ω, r * max (U ω - a) 0 + (1-r) * max (V ω - a) 0 ∂μ := by
      refine integral_mono_of_nonneg (ae_of_all _ fun _ ↦ le_max_right _ _)
        ((iu.const_mul r).add (iv.const_mul (1-r))) ?_
      filter_upwards [mix] with ω hw
      rw [hw]
      refine max_le ?_ (add_nonneg (mul_nonneg hr.1 (le_max_right _ _))
        (mul_nonneg hs (le_max_right _ _)))
      calc
        _ = r * (U ω - a) + (1-r) * (V ω - a) := by ring
        _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left (le_max_left _ _) hr.1)
          (mul_le_mul_of_nonneg_left (le_max_left _ _) hs)
    _ = _ := by
      rw [integral_add (iu.const_mul r) (iv.const_mul (1-r)), integral_const_mul,
        integral_const_mul, expExcess hU tu ha, expExcess hV tv ha]
      ring

/-- Dual budget for a concave piecewise-linear reward, given the used
lengths of its segments. The horizontal input may depend on the weight. -/
theorem angular_budget (Y : Ω → ℝ) (m l : ι → ℝ) (used : ι → Ω → ℝ)
    {b h : ℝ} (hW : Integrable W μ) (hX : Integrable X μ) (hY : Integrable Y μ)
    (hw : ∫ ω, W ω ∂μ = 1)
    (tail : ∀ t : ℝ, 0 ≤ t → ∫ ω, max (W ω - t) 0 ∂μ ≤ exp (-t))
    (hh : 0 ≤ h) (hm : ∀ i, 0 < m i) (hl : ∀ i, 0 ≤ l i)
    (bounds : ∀ᵐ ω ∂μ, ∀ i, used i ω ∈ Set.Icc 0 (l i))
    (lengths : ∀ᵐ ω ∂μ, ∑ i, used i ω ≤ X ω)
    (price : ∀ᵐ ω ∂μ, Y ω ≤ W ω * (b + ∑ i, m i * used i ω)) :
    ∫ ω, Y ω ∂μ ≤ b + h * (∫ ω, X ω ∂μ) + ∑ i, m i * l i * exp (-(h / m i)) := by
  let f := fun i ω ↦ m i * l i * max (W ω - h / m i) 0
  have hf : ∀ i, Integrable (f i) μ := fun i ↦
    ((hW.sub (integrable_const (h / m i))).pos_part).const_mul _
  have hs := integrable_finsetSum Finset.univ (fun i _ ↦ hf i)
  have hc : Integrable (fun ω ↦ b * W ω + h * X ω) μ :=
    (hW.const_mul b).add (hX.const_mul h)
  calc
    _ ≤ ∫ ω, b * W ω + h * X ω + ∑ i, f i ω ∂μ := by
      refine integral_mono_ae hY (hc.add hs) ?_
      filter_upwards [bounds, lengths, price] with ω hu hx hy
      refine hy.trans ?_
      rw [mul_add, mul_comm (W ω) b, add_assoc, Finset.mul_sum]
      refine add_le_add le_rfl (le_trans ?_ (add_le_add
        (mul_le_mul_of_nonneg_left hx hh) le_rfl))
      rw [Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_le_sum fun i _ ↦ ?_
      have hn := (hm i).ne'
      calc
        _ = h * used i ω + m i * used i ω * (W ω - h / m i) := by
          have he : m i * (h / m i) = h := by rw [mul_comm, div_mul_cancel₀ _ hn]
          calc
            _ = h * used i ω + m i * used i ω * (W ω - h / m i) +
                (m i * (h / m i) - h) * used i ω := by ring
            _ = _ := by rw [he, sub_self, zero_mul, add_zero]
        _ ≤ _ := add_le_add le_rfl ((mul_le_mul_of_nonneg_left
          (le_max_left _ _) (mul_nonneg (hm i).le (hu i).1)).trans
            (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (hu i).2 (hm i).le)
              (le_max_right _ _)))
    _ ≤ _ := by
      rw [integral_add hc hs, integral_add (hW.const_mul b) (hX.const_mul h),
        integral_const_mul, integral_const_mul, hw, mul_one, integral_finsetSum _ (fun i _ ↦ hf i)]
      refine add_le_add le_rfl (Finset.sum_le_sum fun i _ ↦ ?_)
      unfold f
      rw [integral_const_mul]
      exact mul_le_mul_of_nonneg_left (tail _ (div_nonneg hh (hm i).le))
        (mul_nonneg (hm i).le (hl i))

end
end CubicCap
#print axioms CubicCap.radial_le
#print axioms CubicCap.projected_prices
#print axioms CubicCap.angular_budget
#print axioms CubicCap.mixture_excess
~~~
