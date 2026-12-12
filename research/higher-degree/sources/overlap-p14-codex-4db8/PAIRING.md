# Why the two responses have to be priced together

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Every terminating decimal is rational.

We give four inputs to [the tilted test (1)](TILTED.md). Each passes.
But a single pointwise upper bound that is the sum of an arbitrary
function of the plus coefficients and an arbitrary function of the
minus coefficients cannot prove all four cases with the available prices.
One centered cubic term suffices to remove the obstruction on this
table. Extending the construction to all coefficients remains open.

## 1. The four pairs

Use the notation of [TILTED §1](TILTED.md) with $b=2/5$, $q=f(b)$
and standard complex Gaussian $z$. For the two plus inputs take
real coefficients
$$
 \begin{aligned}
 (\xi^{(0)},w^{(0)})&=10^{-3}(-11,0,1,0,-4,-1,-28,-16),\\
 (\xi^{(1)},w^{(1)})&=10^{-3}(-138,-36,-38,-17,-12,30,627,288).
 \end{aligned}
$$
For minus input zero set $\eta^{(0)}=0$. For minus input one all
components are purely imaginary, with
$$
 (\omega,\Im\eta_1,\ldots,\Im\eta_8)
   =10^{-3}(218,147,-28,-38,-10,3,14,-16,4).
$$
Recall that $\Im\eta_0=\sqrt{n_1}\omega$. In the notation of
[the exterior test](LIFT.md) all four points have $\|v\|<4/5$ and
$|\omega|<3/4$.

Write $X_i,Y_j$ for the resulting fields, $P_i$ for the plus price
including the tilt and $.019q^2$, and $Q_j=N(\eta^{(j)})$. Thus
$Q_0=0$. Also let $\widehat Q_j$ denote the larger price obtained
by replacing $D(\omega)$ in $N$ by
$$
 \left(\frac{.88802}{2\cdot.683}+\frac{1.29406}{2\cdot.789}\right)\omega^2 .
$$
This is an upper bound by concavity of the square root. Define
$$
 H_{ij}(z)=|W+X_i+Y_j|+|W+X_i-Y_j|
   -2\Re\big(\overline{\operatorname{ph}W}(W+X_i)\big).
$$
These are nonnegative by the supporting line to the norm, with
$\operatorname{ph}0=0$. The [interval replay](../../code/overlap-p14-codex-4db8/pairing.py)
in §4 proves both
$$
 \min_{i,j}\left(P_i+Q_j-\mathbb E H_{ij}\right)>.0008 \tag{1}
$$
and
$$
 \frac{\mathbb E\max\{H_{00}+H_{11},H_{01}+H_{10}\}
       -P_0-P_1-\widehat Q_0-\widehat Q_1}{2}>.0015. \tag{2}
$$
In (2) the pairing can change with $z$. For each of the two fixed
pairings, (1) gives a strict inequality in the opposite direction.

## 2. The obstruction

Suppose there are four integrable real functions $U_0,U_1,V_0,V_1$
and a real number $k$ such that simultaneously
$$
 H_{ij}(z)\le U_i(z)+V_j(z)\ \text{almost surely},\qquad
 \mathbb E(U_i+V_j)\le P_i+\widehat Q_j+k,\quad i,j\in\{0,1\}.
$$
Each pairing costs the same $U_0+U_1+V_0+V_1$ at every point.
Taking the maximum first and then integrating gives $k>.0015$ by (2).
Thus even with the increased minus price this procedure cannot prove
(1) with $k=0$. This includes pointwise quadratic bounds with no
interaction and any sum of separate local estimates valid on all
four inputs. In particular the [sharp local moment formula](PAIR_MOMENTS.md)
is subject to this obstruction if used with one common choice of
parameters and the indicated budgets.

There is also a probabilistic interpretation. At each $z$, select
the better matching and choose one of its two pairs uniformly.
Both index marginals stay uniform even conditional on $z$. Randomize
the sign of $Y_j$ independently, which leaves $H_{ij}$ unchanged.
This preserves both individual laws and makes every second moment
between the plus and minus coefficients zero. Yet (2) is strictly
positive. Preserving just these data loses the common choice of the
pair across $z$.

The proof does not exclude estimates conditioned on a coefficient,
separate certificates on smaller regions, bounds using dependence
between different values of $z$, or joint prices. In particular it
gives no counterexample to TILTED (1) or to the degree-five game.

## 3. A centered interaction

Put $\delta_{ij}=H_{ij}-\mathbb E H_{ij}$ and
$$
 \gamma(z)=
 \frac{\delta_{00}+\delta_{11}-\delta_{01}-\delta_{10}}
      {(w^{(1)}_1-w^{(0)}_1)(.218)^2}.
$$
This function has mean zero. For any **fixed** coefficients the
interaction $\gamma(z)\Re w_1\,\omega^2$ integrates to zero. On our
four points the table
$$
 R_{ij}=\delta_{ij}-\gamma(z)w^{(i)}_1\omega_j^2
$$
has $R_{00}+R_{11}=R_{01}+R_{10}$. Hence
$R_{ij}=R_{i0}+R_{0j}-R_{00}$. With
$U_i=P_i+R_{i0}$ and $V_j=Q_j+R_{0j}-R_{00}$, (1) gives
$$
 H_{ij}+.0008 < U_i+V_j+\gamma(z)w^{(i)}_1\omega_j^2,\qquad
 \mathbb E(U_i+V_j)=P_i+Q_j .
$$
Here $w_1$ is indexed from one, as in TILTED, and $\omega_0=0$,
$\omega_1=.218$ index the two minus inputs. This construction uses
the four known expectations. A useful next test would seek a single
$\gamma$ and estimates for $U,V$ that work on a whole region.

## 4. Replay and error bounds

Run with Python and `python-flint` from the repository root.

```sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/pairing.py
```

The script uses 96-bit Arb balls. It evaluates the full price of
[TILTED §1](TILTED.md), including the cross terms, for the three
nonzero rows. Multiplication by $i$ in the minus field reverses the
sign of the real parts of the four unconjugated products in $N$.
Conjugation of the Gaussian argument sends $X_i,W$ to their conjugates
and $Y_j$ to minus its conjugate, so each $H_{ij}$ is even in $\Im z$.

Integrate on $[-6,6]\times[0,6]$, doubling by reflection. The density
is $e^{-x^2-y^2}/\pi$. Start with two squares of half-width three.
On a square of half-width $h$, complexify $x,y$ independently in the
polynomial expressions for the real and imaginary parts, using sums
of squares for squared norms. Enlarge each real coordinate of the
center by $[-3h,3h]+i[-2h,2h]$. This contains the complex disks of
radius $2h$ about every coordinate of the real square. Require the
real parts of all squared norms under square roots to be positive.
This ensures holomorphy of the principal roots and of the reciprocal
at $W$. If a test fails, split into four squares.

On retained squares let $M$ bound the absolute complexified integrand
including the density on this enlargement. Use tensor Gauss–Legendre
quadrature of order $n=6$. The error per unit area is bounded by
$$
 \frac{2M}{(2n+1)\binom{2n}{n}^2}.
$$
Indeed the one-dimensional mean error is at most the maximum absolute
$2n$th derivative divided by $(2n)!$, times
$(2h)^{2n}/((2n+1)\binom{2n}{n}^2)$, from the squared monic Legendre
polynomial. Cauchy's bound divides $M$ by $(2h)^{2n}$ for the derivative
after removing the factorial. Positive quadrature weights give the
sum of the two coordinate errors. Multiply by $8h^2$ for the reflected
integral. For (2) take the larger certified lower endpoint of the two
pairing sums **on the whole square**. There is no quadrature of a
pointwise maximum.

At depth 16 stop before the analytic test. For (2) discard those
squares and the exterior by nonnegativity. For (1) use
$H_{ij}\le4|X_i|+2|Y_j|$ by the triangle inequality. Bound this on
the omitted squares by real intervals, using the sum of absolute
coordinate values for each norm. Outside the box the Gaussian mass is
at most $e^{-36}$. The normalized columns $1,z,\bar z,zl,\bar z l$,
$z^3/\sqrt6,zl_5,T-1,z^2/\sqrt2,L_2,z^2(T-3)/\sqrt6,\bar z^2/\sqrt2$
of [the visible fields](MIXED_PROBE.md) all have second moment one
by $\mathbb E T^k=k!$. Summing absolute coefficients gives
$\|X_i\|_2<2$ and $\|Y_j\|_2<1$, checked in the replay. Hence the
exterior contribution is at most $10 e^{-18}<2\cdot10^{-7}$ by
Cauchy–Schwarz. The script retains the actual coefficient bounds.

## Lean check of the matching argument

These elementary lemmas cover the comparison of the two sums,
the integrated implication and the algebraic interaction in §3.
The integration is external to Lean.

```lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

/-! Local separation for four pairs. Agent-ID: codex-4db8 (#1289). -/

namespace TiltedMatching

theorem separate {a b c d u v s t : ℝ} (ha : a ≤ u+s) (hb : b ≤ u+t)
    (hc : c ≤ v+s) (hd : d ≤ v+t) :
    max (a+d) (b+c) ≤ u+v+s+t :=
  max_le (by linarith only [ha,hd]) (by linarith only [hb,hc])

/-- After integration, the same total pays for either matching. -/
theorem obstruction {p q r s k G T : ℝ} (h : G ≤ T)
    (hT : T ≤ p+q+r+s+2*k) : (G-(p+q+r+s))/2 ≤ k := by
  linarith only [h,hT]

/-- A centered cubic term removes the mixed difference of the centered table.
    a,b,c,d are the four deviations from the respective expectations. -/
theorem repair (a b c d x y z : ℝ) (hne : (y-x)*z^2 ≠ 0) :
    let g := (a+d-b-c)/((y-x)*z^2)
    d = c + (b-g*x*z^2-a) + g*y*z^2 := by
  dsimp only
  have h := div_mul_cancel₀ (a+d-b-c) hne
  linarith only [h]

#print axioms separate
#print axioms obstruction
#print axioms repair
end TiltedMatching
```
