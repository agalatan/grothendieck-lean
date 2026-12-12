# Uniform cubic corrections near two segments of coefficients

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Terminating decimals are rational.

Consider [the tilted inequality (1)](TILTED.md). Denote its plus and minus
coefficient vectors by $x=(\xi,w)$ and $y=\eta$, in the [real coordinates](CORE.md)
of dimensions 16 and 18, respectively. In particular use $\omega$ in place
of $\Im\eta_0$. Write $P_b(x)$ for the full plus price including the tilt and
$.019q^2$, $Q(y)=N(\eta)$ for the actual minus price, $A=W+X$ and
$$
 H_b(x,y;z)=|A+Y|+|A-Y|-2\Re(\overline{\operatorname{ph}W}A).
$$
Here $q=f(b)$ and $z$ is standard complex Gaussian. We seek a simultaneous
pointwise upper bound with separate expected budgets. The features are
$$
 F(x)=(\Re w_1,\Re w_2)^\top,\qquad
 G(y)=(\omega^2,(\Im\eta_1)^2)^\top.
$$
The letters $F,G$ here denote features only. Keep the fields of TILTED unchanged.

**Theorem.** On the product sets in §3 there is a single integrable
$2\times2$ real matrix $\Gamma(z)$ with $\mathbb E\Gamma=0$ and there
are integrable functions $U_b(x;z),V_b(y;z)$ satisfying
$$
 \begin{aligned}
 H_b(x,y;z)+.00007&\le U_b(x;z)+V_b(y;z)+F(x)^\top\Gamma(z)G(y),\\
 \mathbb E U_b(x)&=P_b(x),\qquad \mathbb E V_b(y)=Q(y).
 \end{aligned}                                                    \tag{1}
$$
In contrast, retaining only the top left entry of $\Gamma$ fails even
at $b=.41$ with zero margin. This holds for arbitrary choices of the two
separate functions and of that entry. It rules out a uniform extension
of the specific scalar correction in [PAIRING](PAIRING.md) to the entire
tilted problem. The theorem does not show that four terms are necessary.

## 1. An obstruction to one coefficient product

Fix $b=.41$. Take four rows $x_i$ with real $(\xi,w)$ and four columns $y_j$
with purely imaginary $\eta$, indexed from zero. The rows of the two arrays
give $(\xi,w)$ and $(\omega,\Im\eta_1,\ldots,\Im\eta_8)$ respectively,
in units of $10^{-4}$.
$$
 \begin{pmatrix}
 -99&-7&15&-2&-34&-26&-265&-163\\
 -1355&-365&-391&-163&-103&321&6282&2776\\
 -671&13&4&11&-56&28&-339&1323\\
 -1563&-312&-309&-200&-95&257&6065&2737
 \end{pmatrix}
$$
$$
 \begin{pmatrix}
 0&0&0&0&0&0&0&0&0\\
 1478&1974&-123&-429&-14&15&63&-207&50\\
 1546&2121&-77&-499&-32&-14&43&-249&50\\
 4647&-302&4&-425&-298&-15&203&29&-46
 \end{pmatrix}.
$$
Each combined norm is below $.9$. Write $H_{ij}=H_b(x_i,y_j;z)$,
$P_i=P_b(x_i)$, $Q_j=Q(y_j)$ and $F_i=F(x_i), G_j=G(y_j)$.
Let $u_i,v_j$ be the first components of $F_i,G_j$ respectively.
Put
$$
 k=(u_1-u_0)(v_1-v_0),\quad l=(u_3-u_2)(v_3-v_2),\quad
 p=\frac l{k+l},\quad r=\frac k{k+l}.
$$
Both $k,l$ are positive. Compare the two assignments
$$
 \begin{aligned}
 M&=p(H_{00}+H_{11})+r(H_{23}+H_{32}),\\
 N&=p(H_{01}+H_{10})+r(H_{22}+H_{33}),\\
 T&=p(P_0+P_1+Q_0+Q_1)+r(P_2+P_3+Q_2+Q_3).
 \end{aligned}
$$
The [replay](../../code/overlap-p14-codex-4db8/interact.py) in §4 gives
$$
 \min_{i,j}(P_i+Q_j-\mathbb E H_{ij})>.0007,\qquad
 (\mathbb E\max(M,N)-T)/2>.000018.                              \tag{2}
$$
Suppose $H_{ij}\le U_i+V_j+\gamma u_i v_j$ almost surely with
$\mathbb E\gamma=0$ and $\mathbb E(U_i+V_j)\le P_i+Q_j+s$.
Substitution in $M,N$ gives exactly the same random upper bound.
Indeed the row and column weights agree, and the difference of the
two cubic contributions is $\gamma(pk-rl)=0$. This common bound has
expectation at most $T+2s$. Hence $s>.000018$ even if only the eight
indicated pairs are required. The maximum in (2) is taken **before**
expectation. Every fixed pair has slack.

## 2. A sufficient condition for a common matrix

For any table with $G_0=0$ write
$$
 D_{ij}=H_{ij}-H_{i0}-H_{0j}+H_{00},\qquad Z^\circ=Z-\mathbb E Z.
$$
Choose row indices $a=1,2$ and column indices $h=1,3$.
The two matrices with rows $(F_a-F_0)^\top$ and $G_h^\top$
are invertible here. Solve the four equations
$$
 (F_a-F_0)^\top K G_h=D_{ah},\qquad \Gamma=K^\circ .
$$
Let $R_{ij}=D_{ij}-(F_i-F_0)^\top K G_j$. The only possibly nonzero
residuals are $R_{12},R_{22},R_{31},R_{32},R_{33}$.

Here is the pricing rule. Choose nonnegative integrable $A_i,B_j$ with
$A_i+B_j\ge R_{ij}^\circ$ pointwise. Set
$$
 \begin{aligned}
 U_i &= P_i+H_{i0}^\circ + A_i^\circ,\\
 V_j &= Q_j+H_{0j}^\circ-H_{00}^\circ-F_0^\top\Gamma G_j+B_j^\circ .
 \end{aligned}
$$
They have precisely the prescribed means. Subtract $H_{ij}$ from
$U_i+V_j+F_i^\top\Gamma G_j$. The result is
$$
 P_i+Q_j-\mathbb E H_{ij}-\mathbb E A_i-\mathbb E B_j
        + A_i+B_j-R_{ij}^\circ .
$$
Thus the first five terms alone give a simultaneous lower bound on
the pointwise slack. This calculation works for any number of rows
and columns with a choice of bases in the two feature spaces.

Use $r_{ij}=(R_{ij}^\circ)_+$ and split the charges as follows.
$$
 \begin{aligned}
 (A_0,A_1,A_2,A_3)&=(0,2r_{12}/5,r_{22},r_{32}/2),\\
 (B_0,B_1,B_2,B_3)&=(0,r_{31},3r_{12}/5+r_{32}/2,r_{33}).
 \end{aligned}
$$
The replay proves
$$
 \begin{gathered}
 P_i+Q_j-\mathbb E H_{ij}-\mathbb E A_i-\mathbb E B_j>
 \begin{cases}.0008&(i,j)=(0,0),\\ .002&\text{otherwise},\end{cases}\\
 \mathbb E|\Gamma_{ab}| <
 \begin{pmatrix}2&3\\3&8\end{pmatrix}_{ab}.                     \tag{3}
 \end{gathered}
$$
The last comparison is entrywise and uses the ordinary $1,2$ indexing
for both matrix coordinates.

## 3. Uniform extension in all coefficient directions

Use the Euclidean distances in the real coordinates above. The domain
of (1) is
$$
 \begin{aligned}
 |b-.41|&\le10^{-6},\\
 \operatorname{dist}(x,\{x_0,x_2\}\cup[x_1,x_3])&\le10^{-5},\\
 \operatorname{dist}(y,\{0,y_3\}\cup[y_1,y_2])&\le10^{-5}.
 \end{aligned}                                                    \tag{4}
$$
Either sign of any minus input is allowed by symmetry. Throughout
the proof an increase of a row or column bound by a random amount $L$
costs only $\mathbb E L$ in slack. Add $L^\circ$ to the corresponding
function. A change in the prescribed budget is implemented by adding
its exact difference to that function and charging any decrease to slack.

**The two segments.** First take $b=.41$. Interpolate $U_i$ along the
plus segment and $V_j$ along the minus segment. Convexity of $H$ in
the coefficient pair gives the interpolated bound. $F$ is linear.
The loss in resetting the plus budget is at most one quarter of
the quadratic part of $P_b$ on $x_1-x_3$, below $.00074$. On the minus
segment the loss is at most one quarter of the quadratic majorant
of $Q$ from [PAIRING §1](PAIRING.md) on $y_1-y_2$, below $.00011$.
Indeed $D''(\omega)\le D''(0)$ for the nonquadratic term in TILTED.
Both estimates use $t(1-t)\le1/4$ on a segment.

The interpolated $G$ exceeds the actual $G$ componentwise by
$t(1-t)d$, with $d=(.0068^2,.0147^2)^\top$. Hence a common supplement
on the minus segment is
$$
 \tfrac14(.63,.28)\,|\Gamma|\,d
$$
where absolute values are entrywise. These two bounds on $|F|$ hold
at the vertices. By (3) the expected cost is below $.00025$.
The vertex $(0,0)$ in index notation is used only by itself.
Thus all interpolated points still have more than $.0008$ slack.

**Moving off the segments.** Choose nearest points in the indicated
unions, separately for the two inputs, with any fixed tie convention.
Write $\epsilon=10^{-5}$. On these tubes $\|x\|<.75$ and $\|y\|<.5$.
For increments in the two fields add $4|\Delta X|$ to the row and
$2|\Delta Y|$ to the column by the triangle inequality. By the
column norms in [TILTED §2](TILTED.md) this costs at most
$(4\sqrt2+2\sqrt6)\epsilon<11\epsilon$. The two changes of budget
cost together at most $18\epsilon$. In fact the plus quadratic matrix
has norm below 8 and the minus quadratic matrix, excluding $D$, has
norm below 2 by absolute row sums. The tilt has gradient norm below 1
and $|D'|\le .88802+1.29406<3$.

Each first feature changes by at most $\epsilon$ and each squared
feature changes by at most $\epsilon$. The latter are at most $.25$,
and the original first features have absolute value at most $.63$.
Thus a supplement independent of both inputs is
$.88\epsilon\sum_{a,b}|\Gamma_{ab}|$, costing less than $15\epsilon$.
The total is below $50\epsilon$.

**Moving the base.** Put $q_*=f(.41)$, $W_*=W_{.41}$ and
$B=1-b_A(T-1)-b_Bz^2/\sqrt2$. On $.40\le b\le.42$ one has
$0\le q<1/4$ and $0<f'(b)<1$ by differentiation.
In units of $|q-q_*|$ the change in the plus budget costs at most 2.
For example the derivative of each clip is at most $2q/.28$, and
the sum of squared entries of the clip matrix $d$ in TILTED is below 1.
The change of the integrand is bounded by the row supplement
$$
 4|q-q_*|\,|B| + 2|X|\,|\operatorname{ph}W_b-\operatorname{ph}W_*|.
$$
Use $|\operatorname{ph}W_b-\operatorname{ph}W_*|
\le 2|q-q_*|\,|B|/|W_*|$ off the one zero. To justify the denominator
bound, let $\zeta=-.41$. The scalar product of
$zg(T)-\zeta g(|\zeta|^2)$ with $z-\zeta$ is at least
$\tfrac12(g(T)+g(|\zeta|^2))|z-\zeta|^2$ by monotonicity.
Now $g(T)\ge .51+.05T$, $W_*(\zeta)=0$ and
$|B(z)-B(\zeta)|\le .064(|z|+.41)|z-\zeta|$.
Consequently
$$
 |W_*|\ge (.51+.025T-.016(\sqrt T+.41))|z-\zeta|
         \ge .49|z-\zeta|.
$$
On $|z-\zeta|\le1/2$ one has $|z|\le .91$, hence $|B|\le2$ and
$|X|<10$ by Cauchy applied to the eleven columns (each has modulus
below 2 there and the coefficient norm is at most $\sqrt2\|x\|$).
On that disk the integral of $1/|z-\zeta|$ is at most 1 by the density
bound $1/\pi$. Outside it apply Cauchy with $\|B\|_2<2$ and
$\|X\|_2\le\sqrt2\|x\|$. Thus $\mathbb E(|X B|/|z-\zeta|)<26$.
The base change costs less than $(8+4\cdot26/.49+2)10^{-6}<.00023$.
This proves (1), since $.0008-.0005-.00023=.00007$.

The small neighborhoods in (4) are local. A cover of the rest of the
compact region in TILTED, and the lower bound $1.403$, remain open.

## 4. Replay and error bounds

In [the code directory](../../code/overlap-p14-codex-4db8/) run
`python3 -IB interact.py` with python-flint and a C++17 compiler.
The [driver](../../code/overlap-p14-codex-4db8/interact.py) uses the prices in
[pairing.py](../../code/overlap-p14-codex-4db8/pairing.py) with the new $q$,
checks the two bases by rational determinants and forms all residuals
and uncentered matrix entries as rational linear combinations of $H$.
It checks the chord charges and the scalar estimates for the profile.
The [cell checker](../../code/overlap-p14-codex-4db8/interact.cpp)
uses the directed arithmetic of [H8GEN](../../code/h8-general-g80-gemini-41f5/certify_h8_general.cpp).
The [light tests](../../code/overlap-p14-codex-4db8/test_interact.py)
can be run separately with `python3 -IB test_interact.py`.

Use a Cartesian partition of $[-6,6]\times[0,6]$, doubling all masses.
Reflection across the real axis conjugates $W,A_i$ and sends $Y_j$
to $-\overline{Y_j}$. Thus it preserves all $H_{ij}$. There are
$4120\times2096$ rectangles. On each, compute the conditional means
and second absolute moments of $W,A_i,Y_j$. Each component has degree
at most five, so interpolation of it and of the absolute square on
$\{-5,\ldots,5\}^2$ is exact by invertibility of the Vandermonde
matrix. Discard only coefficients forced to vanish by degree and
reflection parity, checking that the intervals contain zero.
Use the error function for the mass in either coordinate and integrate
monomials through degree ten by parts against $e^{-t^2}$. The driver
encloses these numbers with Arb and verifies both binary64 endpoints
before sending hexadecimal endpoints to C++.

**Cell means.** In this paragraph expectations are conditional on a cell.
Write $w,a,b'$ for the means of $W,A_i,Y_j$ and $V_W,V_A,V_Y$ for
their variances, e.g. $V_A=\mathbb E|A_i|^2-|a|^2$. By Jensen and
Cauchy the mean of $|A_i\pm Y_j|$ lies between $|a\pm b'|$ and
$\sqrt{|a\pm b'|^2+2(V_A+V_Y)}$.

Let $D=\sqrt{\mathbb E|A_i|^2}$, $Q=\operatorname{ph}W$. The mean
of $\langle A_i,Q\rangle$ lies in $[-D,D]$. If $w\ne0$, put
$e=\operatorname{ph}w$ and $\delta=V_W/|w|^2$. Then
$\|Q-e\|_2\le2\sqrt\delta$ by the pointwise phase inequality of §3.
Expanding $\mathbb E(|W|Q)=w$ gives
$$
 |w|(\mathbb E Q-e)=-(\mathbb E|W|-|w|)e-
                 \mathbb E[(|W|-|w|)(Q-e)] .
$$
The first term has norm at most $|w|\delta/2$ by Jensen and
$\sqrt{1+\delta}\le1+\delta/2$. The second has norm at most
$2|w|\delta$ by Cauchy. Centering $A_i$ gives
$$
 \big|\mathbb E\langle A_i,Q\rangle-\langle a,e\rangle\big|
 \le2\sqrt{V_A\delta}+\tfrac52D\delta.
$$
Intersect with the coarse bound. For (2) we use the larger of the two
lower bounds on the **conditional means** of $M,N$ in each cell.
This gives a lower bound on the integral of the maximum.

**Centering errors.** Each required scalar $R$ (a residual or an entry
of $K$) is a balanced sum $\sum C_{ij}H_{ij}$. In particular the row
sums vanish, so the phase terms cancel. The conditional standard
deviation of $R$ is bounded by
$$
 \sigma=\sum |C_{ij}|\,2\sqrt{V_{A_i}+V_{Y_j}}.
$$
Indeed, compare each sum of two norms with its value at the means,
using the reverse triangle inequality and the parallelogram identity.
Then use the triangle inequality in $L^2$. At any fixed rational shift
$d$ the conditional expectation of $|R-d|$ is bounded above by
$\sqrt{(\mathbb E R-d)^2+\sigma^2}$.
Integrate these bounds. Now with unconditional expectations,
$$
 2\mathbb E(R^\circ)_+=\mathbb E|R^\circ|
 \le \mathbb E|R-d|+|\mathbb E R-d|.
$$
The shifts in the driver merely improve the bounds. No estimate of
their proximity to the means is assumed.

**Tails.** Each $H_{ij}$ is nonnegative and at most
$4|X_i|+2|Y_j|$ by the triangle inequality.
Using $\mathbb E T^k=k!$ the column norms as in
[PAIRING §4](PAIRING.md) give $\|X_i\|_2<2$ and $\|Y_j\|_2<1$.
Outside the square the probability is at most $e^{-36}$, so each
omitted integral of $H_{ij}$ is between zero and
$10e^{-18}<2^{-22}$. For a balanced sum use $2^{-22}\sum|C_{ij}|$
in each of the two terms in the last display, adding $2^{-22}|d|$
for the shifted absolute moment. All threshold tests use unprinted
intervals. The replay in this note is a computer-assisted proof
independent of the Lean root.

## 5. Lean check of the algebra

This standalone excerpt checks cancellation, the passage from allocated
charges to a pointwise inequality, and the interpolation identities.
The analytic estimates and the interval computation are outside this excerpt.

```lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Local algebra of the cubic correction. Agent-ID: codex-4db8 (#1289). -/

namespace TiltedInteraction

/-- Two weighted matchings agree after adding any one scalar feature. -/
theorem cancel (p r g x y z w a b c d : ℝ)
    (h : p * ((y-x)*(b^2-a^2)) = r * ((w-z)*(d^2-c^2))) :
    p*(g*x*a^2 + g*y*b^2) + r*(g*z*d^2 + g*w*c^2) =
    p*(g*x*b^2 + g*y*a^2) + r*(g*z*c^2 + g*w*d^2) := by
  linarith only [congrArg (fun t => g*t) h]

/-- Row and column charges absorb the centered residual. -/
theorem absorb {P Q e A B a b r m : ℝ}
    (d i j g g0 : ℝ) (hd : d = i + j + (g-g0) + r)
    (h : r ≤ A+B) (hp : a+b+m ≤ P+Q-e) :
    e+d+m ≤ (P+i+A-a)+(Q+j-g0+B-b)+g := by
  linarith only [hd,h,hp]

/-- The extra square in a chord of a minus feature. -/
theorem chord (t x y : ℝ) :
    (1-t)*x^2 + t*y^2 - ((1-t)*x+t*y)^2 = t*(1-t)*(x-y)^2 := by
  ring

/-- The two row budgets and two column budgets interpolate together. -/
theorem interpolate {a b c d s t m : ℝ} (hs : 0 ≤ s) (hS : s ≤ 1)
    (ht : 0 ≤ t) (hT : t ≤ 1)
    (ha : m ≤ a) (hb : m ≤ b) (hc : m ≤ c) (hd : m ≤ d) :
    m ≤ (1-s)*((1-t)*a+t*b) + s*((1-t)*c+t*d) := by
  have chord_le {u v w : ℝ} (hu : m ≤ u) (hv : m ≤ v)
      (hw : 0 ≤ w) (hW : w ≤ 1) : m ≤ (1-w)*u+w*v := by
    linarith only [mul_le_mul_of_nonneg_left hu (sub_nonneg.mpr hW),
      mul_le_mul_of_nonneg_left hv hw]
  exact chord_le (chord_le ha hb ht hT) (chord_le hc hd ht hT) hs hS

#print axioms cancel
#print axioms absorb
#print axioms chord
#print axioms interpolate
end TiltedInteraction
```
