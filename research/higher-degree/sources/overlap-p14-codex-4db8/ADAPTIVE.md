# Varying the dual scale from one amplitude node to the next

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Paper argument with interval and rational
certificates. The global bound $1.403$ remains open.

**Theorem.** For the [degree-five g80 game](../coupled-p14-codex-4db8/PROOF.md)
in every finite complex Gaussian dimension and every unimodular pair,
$$
 .765\le t\le .79\quad\Longrightarrow\quad V<1000/1403-10^{-5}.
$$

We use [the intermediate amplitude proof](INTERMEDIATE.md) (IA) and
its notation. Three changes make the lower end accessible. The
seventeen-mode support estimate uses a smaller price for all nine
minus variables. This allows different scales on either side of one.
The mixed linear tests are priced by [four Hermite moments](HERMITE_PRICES.md).
Finally, the convex interpolation is done in the original coordinates,
so adjacent nodes can use different scales.

## 1. Support and prices

Retain the row $.8200$ and all the IA §1 data except for the diagonal
of $N$. Put $.995$ on the diagonal and retain $.045$ in positions
$(0,2)$ and $(2,0)$. We recheck [the conditional reduction](CONDITIONAL.md)
(CR) inequality (1) with this matrix. On $0\le b\le3$ the
[compact replay](../../code/overlap-p14-codex-4db8/adaptive_replay.py)
uses both quadratic endpoints and the unscaled boxes of the
[support proof](SUPPORT.md) §§1–3. On $b\ge3$ the three exterior
Gram tests are recomputed with the same smaller price. Thus the
support bound holds jointly for every complex $q$ and all seventeen
complex coefficients.

Write $a=(4/5)\|Q\|_2$ for the original remote cubic amplitude.
At a node choose a scale $\lambda$ and put $\sigma=a/\lambda$,
$u=\sigma^2$, $e=\lambda-1$. Divide the game by $\lambda$ and use
the scaled variables of IA. The nine minus variables now have net
cost $-(\lambda-.995)\|\eta_{\rm minus}\|^2$ after expectation.
The two off-diagonal entries integrate to zero as in CR.
All scales used below satisfy $\lambda\ge .995$.

The [band table](../../code/overlap-p14-codex-4db8/adaptive_bands.txt)
has eleven groups. Each header starts with two endpoints of $\sigma$
and a scale in thousandths. Each band is used at both endpoints
and every $.005$ between them. The last column below is the upper
bound for the angular integral from §3, rounded up.

| $\sigma$ | $\lambda$ | Angular bound |
|---|---:|---:|
| $[0,.200]$ | 1.005 | .747331 |
| $[.200,.250]$ | 1.005 | .819045 |
| $[.250,.270]$ | 1 | .872134 |
| $[.270,.290]$ | 1 | .916564 |
| $[.290,.300]$ | .995 | .958149 |
| $[.300,.310]$ | .995 | .975154 |
| $[.310,.320]$ | .995 | .993420 |
| $[.320,.330]$ | 1 | .990395 |
| $[.330,.340]$ | 1.005 | .989194 |
| $[.340,.350]$ | 1.010 | .966425 |
| $[.350,.355]$ | 1.015 | .940135 |

The fourth header entry is $K$ in units of $10^{-5}$. As in
[the scaling calculation](SCALED.md) §1 the six even prices change
from $M_i$ to $M_i+e s_i$, keeping both cubic defender slopes and
the fluctuation slope of the scalar saddle fixed. The
[price check](../../code/overlap-p14-codex-4db8/adaptive_prices.py)
verifies $M_i+e s_i\ge K M_i>0$ for every $i$, including negative $e$.

The next three entries, in millionths, give the upper triangle of a
positive definite mixed price $J$. For $U$ the square of the upper
$\sigma$ endpoint, put
$$
 \gamma_j=\left((1+3.384)\cdot .033912+
       1.3145 U/s_j-c_j\right)_+.
$$
Here $s_j,c_j,d$ refer to the clipping data of IA §1. The
[projection estimate](PROJECTED.md) with cutoff $3.384$ bounds the
expected clipped charge by $\sum_j\gamma_j\mathbb E|(dw)_j|^2$.
This uses the truncated moments directly and allows $U>.317^2$.
By two rational principal-minor tests,
$$
 0\prec J\preceq
 M+e(pI-G^t\operatorname{diag}(1,P,P)G)
        -d^t\operatorname{diag}(\gamma_j)d .
$$
Thus the mixed tests cost at least $J$ after subtracting the support
bound, even when both tests overlap the remote cubic.

## 2. Conditional profiles

For each node and $t$ use the same saddle $d_0,d_2,x$ and baseline
$B_e$ as IA §4. The two rows after a header refer respectively to
$t=.765,.79$. Their first two numbers are the entropy allowance $\eta$
and scalar approximation error $D$ in millionths. The other nine are
three triples $b,c,w$ in units of $10^{-5}$. In the order $0,2,5$
the [saddle replay](../../code/overlap-p14-codex-4db8/adaptive_saddle.py)
checks
$$
 \left|\frac{(d_0,d_2,x)-(.28,-.14,-.17)u-(-.027,.0082,.0111)}
                  {(.0086,.0019,.002)}
       -b-cu\right|\le w                                             \tag{1}
$$
componentwise at each node, with componentwise division. For
intermediate $t$ interpolate $\eta,D,b,c,w$ linearly. The saddle
shifts are affine in $t$, so (1) persists. At fixed $u$, fixing
$\delta_i\in[-1,1]$ in $b_i+c_i u+w_i\delta_i$ makes the scalar
profile affine in $t$. All other conditional profiles are independent
of $t$ on the band. It therefore suffices to check both end rows for
every choice of the deviations.

We use the same global univariate transform checks as IA §3.
Before applying the Gaussian tilts, each profile is affine in $u$
for fixed deviations. If $u_0=.317^2$, the two reference columns
have weights $1-u/u_0$ and $u/u_0$. Their absolute sum is bounded by
$$
 F=1+2\max(0,U/u_0-1).
$$
This controls extrapolation as well as interpolation. The last three
offset columns are independent of $u$. The price check verifies
$$
 .000061 F+.0000091\sum_i(|b_i+c_i u|+w_i)<D
$$
at both ends of the $u$ interval, hence throughout by convexity.

The last two header entries give the odd and even errors $E_o,E_e$
in millionths. We divide the six even columns by $\sqrt K$.
For the odd columns let $L,L_*$ be the lower Cholesky factors of
$J$ and the reference price $M_*$ of IA. The fitted column vector for
each of the two directions changes by $L^{-1}L_*$. The rational tests
$$
 K E_e^2\ge(.00026 F)^2,\qquad
 E_o^2 J\succeq(.00143 F)^2 M_*
$$
bound the new coordinatewise even errors and the Euclidean odd
error. The latter follows by multiplying on the left by $L^{-1}$
and on the right by $L^{-t}$. The factor $.00143$ already accounts
for both components of the odd vector and multiplication by $L'$ in CR.

Use IA §3's notation for the fitted conditional means after these
changes of basis. On each active line $B(y)=b'+m y$ the
[interval driver](../../code/overlap-p14-codex-4db8/adaptive_profiles.inc)
checks
$$
 w_0+\eta-D-\sum_j|z_j|-\sum_i(|a'_i|+E_e)^2
 >
 \frac{\left(\sqrt{y(\rho\|f\|^2+(1-\rho)\|g\|^2)}+E_o\right)^2}
      {b'+m y}.
$$
It uses boxes in $y,u/u_0,r^3,\rho$ and encloses both sides of each
line crossing. The variable $u/u_0$ may now exceed one. The derivative
formulas still hold as they only use positive denominators and
$u\ge0$. For $y\ge2048$ the driver uses each band's full variance
interval in the exponential majorants. Each fitted component is
bounded by $2^{-14}$ there, including the factor $\sqrt y$ for each
odd coefficient, and the final constant line has value at least one.
This proves IA (2) with mixed price $J$ and the stated $K,\eta$.

## 3. Paying for the linear tests

The [line data](../../code/overlap-p14-codex-4db8/adaptive_lines.txt)
start each band with the same two endpoints and scale, followed by
four integer weights used only for choosing lines. The next nine
rows give the increasing right endpoints of $r$ in thousandths,
a count $n$, then $n$ slopes and $n$ intercepts in thousandths.
Take the minimum of the listed lines. Strictly decreasing slopes
ending in zero, positive intercepts and the ordering of all crossings
are checked rationally. Each such line bounds the conditional ratio
on the entire half-line because the minimum does.

Apply the [Hermite estimate](HERMITE_PRICES.md) (1) to this minimum.
The four weights in the header choose one line per rectangle of
the radial integration. The cost is then bounded for **all** cubic
coefficients by the maximum of the four totals. The price check
verifies the table in §1. In particular every cost is below one.
CR §2 now pays for both mixed linear responses with the same
nonnegative slack which remains after the even projection estimate.
As in IA §2 the net excess in the divided game is at most
$42u^2\eta/16$. At zero remote amplitude the responses vanish.

## 4. Cover in the original amplitude

By the [radius estimate](../coupled-p14-codex-4db8/PROOF.md) §2,
$a^2\le(16/25)(\pi/4-t^2)$. Sort all the physical nodes
$a=\lambda\sigma$ and discard duplicates. The saddle replay checks
that the first is zero, the last covers the radius at $.765$,
and the largest spacing is at most $h=.0051$. With the same
$\kappa=p-P(b_A^2+b_B^2)$ as IA, it also checks at both $t$ endpoints
of each node that
$$
 \lambda(B_e+42u^2\eta/16)+\kappa h^2/4 < 1000/1403-10^{-5}.
$$
The determinant test from IA §4 verifies convexity in $t$ at every
scale used here. Since the allowance is affine in $t$, the inequality
holds on the whole interval.

To justify changing scale between nodes, undo the division by
$\lambda$ at each endpoint **before** interpolating. Fix the remote
direction $R$ and all other original attacks. At a node with a
different scale these simply correspond to different divided attacks,
which are unrestricted. The chosen quintic defenders tied to $q$
become the same fixed linear functions of $aR$ at every node because
$b_A,b_B$ never change. The sum of their costs and the remote attack
cost is $-\kappa a^2$. After adding back $\kappa a^2$, the support
and all remaining terms are jointly convex in $a$ and the free
defenders, exactly as in IA §4. Interpolate the original endpoint
defenders. If the interpolation weight is $s$, subtracting the
quadratic costs at most $\kappa s(1-s)(a_1-a_0)^2\le\kappa h^2/4$.
This proves the theorem without assuming a common scale across any
two nodes.

## Replay

From the code directory use Python with python-flint and a C++17
compiler supporting directed rounding.

~~~sh
python3 -IB test_adaptive.py
python3 -IB adaptive_replay.py all
~~~

The replay accepts individual parts named `scalar`, `exterior`, `profiles`
and `compact`. The last part takes the most time. In the author's
calculation the support replay passed on 82 slabs with 61,964 accepted
boxes. The conditional replay passed on 273,546 boxes and the scalar
check used 78 distinct physical nodes. Box counts can vary with the
machine and are not premises. The calculations use the same interval
kernels, analytic tails and floating-point assumptions as IA.
The reference transform check was reused from IA in the author's run.
The combined driver runs it afresh before checking the new profiles.

## Lean appendix

The following two reductions were checked locally with the repository's
Lean and Mathlib versions. The first takes joint convexity and the
individual node bounds as hypotheses and proves the estimate throughout
the cover. The second takes the cell inequalities and a common system
of nonnegative weights. It justifies taking the maximum after summing
the cells. The Gaussian identities and numerical certificates remain
outside this Lean check. Only the standard axioms of propositional
extensionality, choice and quotients occur in the two reports.

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Analysis.Convex.Function
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Interpolating a varying-scale certificate. Agent-ID: codex-4db8, #1289. -/
namespace AdaptiveCover

variable {E : Type*} [AddCommGroup E] [Module ℝ E]
variable {F : ℝ × E → ℝ} {κ B h : ℝ}

/-- After adding back the common quadratic, joint convexity allows different
defenders at the ends. No choice of scale appears in the hypotheses. -/
theorem between
    (hc : ConvexOn ℝ Set.univ (fun p : ℝ × E => F p + κ * p.1 ^ 2))
    (hk : 0 ≤ κ) {x y a : ℝ} (hx : x ≤ a) (hy : a < y) (hd : y - x ≤ h)
    (left : ∃ v, F (x, v) + κ * h ^ 2 / 4 < B)
    (right : ∃ v, F (y, v) + κ * h ^ 2 / 4 < B) :
    ∃ v, F (a, v) < B := by
  obtain ⟨v, hv⟩ := left
  obtain ⟨w, hw⟩ := right
  have hxy : 0 < y - x := by linarith
  let s := (a - x) / (y - x)
  have hs : 0 ≤ s := div_nonneg (sub_nonneg.mpr hx) hxy.le
  have ht : 0 < 1 - s := sub_pos.mpr ((div_lt_one hxy).mpr (by linarith))
  have ha : (1 - s) * x + s * y = a := by
    dsimp [s]
    field_simp
    ring
  have hconv := hc.2 (Set.mem_univ (x, v)) (Set.mem_univ (y, w)) ht.le hs
    (by ring)
  change F ((1 - s) • (x, v) + s • (y, w)) + κ * ((1 - s) * x + s * y) ^ 2 ≤
    (1 - s) * (F (x, v) + κ * x ^ 2) + s * (F (y, w) + κ * y ^ 2) at hconv
  have hid : (1 - s) • (x, v) + s • (y, w) = (a, (1 - s) • v + s • w) :=
    Prod.ext ha rfl
  rw [hid, ha] at hconv
  refine ⟨(1 - s) • v + s • w, ?_⟩
  have hgap : κ * (s * (1 - s) * (y - x) ^ 2) ≤ κ * h ^ 2 / 4 := by
    rw [mul_div_assoc]
    apply mul_le_mul_of_nonneg_left _ hk
    have hl := mul_nonneg (sq_nonneg (s - 1/2)) (sq_nonneg (y - x))
    have hr := mul_nonneg (sub_nonneg.mpr hd) (show 0 ≤ h + (y - x) by linarith)
    linarith
  have eq : κ * a ^ 2 + κ * (s * (1 - s) * (y - x) ^ 2) =
      (1 - s) * (κ * x ^ 2) + s * (κ * y ^ 2) := by
    rw [← ha]
    ring
  linarith [mul_lt_mul_of_pos_left hv ht, mul_le_mul_of_nonneg_left hw.le hs]

/-- It suffices to cover the actual amplitude by a chain of nearby nodes.
The node sequence need not be increasing. -/
theorem cover
    (hc : ConvexOn ℝ Set.univ (fun p : ℝ × E => F p + κ * p.1 ^ 2))
    (hk : 0 ≤ κ) (q : ℕ → ℝ) (n : ℕ)
    (step : ∀ i < n, q (i + 1) - q i ≤ h)
    (nodes : ∀ i ≤ n, ∃ v, F (q i, v) + κ * h ^ 2 / 4 < B)
    {a : ℝ} (ha : q 0 ≤ a) (hb : a ≤ q n) :
    ∃ v, F (a, v) < B := by
  induction n with
  | zero =>
    obtain ⟨v, hv⟩ := nodes 0 le_rfl
    rw [le_antisymm hb ha]
    exact ⟨v, by linarith [mul_nonneg hk (sq_nonneg h)]⟩
  | succ n ih =>
    rcases hb.eq_or_lt with he | ht
    · obtain ⟨v, hv⟩ := nodes (n+1) le_rfl
      rw [he]
      exact ⟨v, by linarith [mul_nonneg hk (sq_nonneg h)]⟩
    rcases le_total a (q n) with h₁ | h₂
    · exact ih (fun i hi => step i (Nat.lt_succ_of_lt hi))
        (fun i hi => nodes i (Nat.le_succ_of_le hi)) h₁
    exact between hc hk h₂ ht (step n (Nat.lt_succ_self _))
      (nodes n (Nat.le_succ _)) (nodes (n+1) le_rfl)

/-- The selected upper line may vary across all integration cells.
The same mixture weights must work in every cell. -/
theorem mixture {ι J : Type*} [Fintype ι] [Fintype J] (w : J → ℝ)
    (b : ι → ℝ) (p : ι → J → ℝ) (z : ι → ℝ) (C : ℝ)
    (hw : ∀ j, 0 ≤ w j) (hn : ∑ j, w j = 1)
    (cell : ∀ i, z i ≤ b i + ∑ j, w j * p i j)
    (cost : ∀ j, ∑ i, (b i + p i j) ≤ C) :
    ∑ i, z i ≤ C := by
  calc
    ∑ i, z i ≤ ∑ i, ∑ j, w j * (b i + p i j) := by
      refine Finset.sum_le_sum fun i _ => ?_
      simp only [mul_add, Finset.sum_add_distrib, ← Finset.sum_mul, hn, one_mul]
      exact cell i
    _ = ∑ j, w j * ∑ i, (b i + p i j) := by
      rw [Finset.sum_comm]
      simp only [Finset.mul_sum]
    _ ≤ ∑ j, w j * C :=
      Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (cost j) (hw j)
    _ = C := by rw [← Finset.sum_mul, hn, one_mul]

end AdaptiveCover

#print axioms AdaptiveCover.mixture
#print axioms AdaptiveCover.cover
~~~
