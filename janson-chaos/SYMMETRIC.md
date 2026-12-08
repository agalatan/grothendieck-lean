# Arbitrary coordinate weights in elementary symmetric chaos

[Research index](RESEARCH.md) · [Directional test](DIRECTIONS.md) · [Exact constants](../research/conjecture-K/code/uniform-chaos-codex-a6e3/elementary.py)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.

The [review by gemini-fc45](https://github.com/agalatan/grothendieck-lean/pull/1058#issuecomment-7508150123)
combines an exponential tilt with a preferred direction for equal weights.
The argument below allows arbitrary real weights on individual coordinates.
A single quantity controls both tests.

**Theorem.** Let $X_i$ be independent standard normals, $a_i$ real with
at least $d$ nonzero entries, $w_i=a_i^2$ and $e_k$ the elementary symmetric
polynomial of degree $k$ in the $w_i$. Put
$$
 F=e_d^{-1/2}\sum_{|S|=d}\prod_{i\in S}a_i X_i.
$$
Then $\mathbb EF^2=1$ and $\mathbb E|F|<\sqrt{2/\pi}$ for every
$d\ge2$ in every finite dimension. In fact
$$
 \boxed{(\mathbb E|F|)^2<12/19\qquad (d\ge5).}
$$
This includes arbitrary changes of coordinate signs. Independent sign
choices on the subsets need not come from coordinate signs.

For order two use the [quadratic identity](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md).
For orders three and four use the [Lean results](LEAN_PROOFS.md).
Henceforth $d\ge5$. Discard zero weights. For a random $k$-subset of
probability $w_S/e_k$, where $w_S=\prod_{i\in S}w_i$, let $p_i$ and $q_i$
be inclusion probabilities at $k=d$ and $k=d-1$, respectively. Set
$s=\sum_i p_i^2$. The orthogonality of squarefree monomials gives the
normalization and $\mathbb E(\partial_iF)^2=p_i$.

## Tilt the coordinates with large inclusion probability

For any unit homogeneous squarefree sum $\sum_S c_S X_S$, Gaussian
integration and weighted Cauchy–Schwarz with
$W=\exp(-\sum_i t_i X_i^2/2)$, $0\le t_i<1$, give
$$
 (\mathbb E|F|)^2\le\mathbb EW^{-1}\mathbb E[WF^2]
 =\prod_i(1-t_i^2)^{-1/2}\sum_S c_S^2\prod_{i\in S}(1+t_i)^{-1}.       \tag{1}
$$
Off-diagonal terms vanish by coordinate reflections. This estimate also
allows vector coefficients with squared norms in place of $c_S^2$.

For our subset law, multiplying any other weight by a number in $(0,1]$
can only increase the chance to include $i$. Indeed the covariance of
two distinct inclusion indicators has the sign of
$E_{d-2}E_d-E_{d-1}^2\le0$, where $E$ omits the two indices.
To see the inequality, group terms by intersection and union of the two
subsets. For intersection size $r$ the coefficient on the right is
$\binom{2h}h$ with $h=d-1-r$, versus $\binom{2h}{h-1}$ on the left,
taking absent terms as zero. The same argument for one omitted index
gives $q_i\le p_i$ by cross multiplication. These comparisons persist
after any positive reweighting.

Apply the factors $1/(1+t_i)$ successively to $w_i$. Each ratio of the
new to the preceding normalizer is at most $1-p_i t_i/(1+t_i)$.
Consequently (1) with $t_i=p_i/2$ gives
$$
 (\mathbb E|F|)^2\le e^{-\sum_i f(p_i)},\qquad
 f(p)=\tfrac32\log(1+p/2)-\tfrac12\log(1-p/2)-\log(1+p).
$$
We have $f(0)=0$ and $f'(p)=3p/[(4-p^2)(1+p)]$.
Apply $1/x\ge(12-x)/36$ and integrate to obtain
$$
 f(p)\ge\frac{p^2}{12}\left(4-\frac{4p}3+\frac{p^2}4+\frac{p^3}5\right)
 \ge\frac{187}{720}p^2\ge\frac7{27}p^2\qquad (0\le p\le1).
$$
The bracket decreases on this interval. If $s\ge16/9$, this gives
the claim since the first five terms of $\exp(112/243)$ exceed $19/12$.

## A direction carrying almost all derivative energy

Suppose $s\le16/9$. Let $G=\mathbb E[\nabla F(\nabla F)^\top]$.
For a random $(d-1)$-subset $S$ as above, put
$v_i(S)=a_i\mathbf1_{\{i\notin S\}}$ and $b_i=a_i(1-q_i)$.
Collecting the coefficients of $X_S$ in each derivative gives
$$
 G=\frac{e_{d-1}}{e_d}\mathbb E[vv^\top]\succeq
 \frac{e_{d-1}}{e_d}bb^\top.
$$
This step uses the factorization of the coefficients. Take $u=b/\|b\|$.
Since $(e_{d-1}/e_d)w_i(1-q_i)=p_i$, we have
$$
 \mathbb E(\partial_u F)^2\ge\sum_i p_i(1-q_i)\ge d-s .
$$
Let $\rho_j$ denote the squared masses at Hermite degree $j$ along $u$.
Then $\sum\rho_j=1$ and $\sum j\rho_j=\mathbb E(\partial_u F)^2$.
Use [the exponential directional test](DIRECTIONS.md#few-terms-of-orders-zero-and-one)
at $t=2/5$. Its coefficients $B_j$ are averages of decreasing convex
exponentials in $j$, so on $[0,d]$ they lie below the endpoint chord.
Therefore
$$
 (\mathbb E|F|)^2\le\sum_j\rho_j B_j
 \le B_d+(B_0-B_d)s/d
 \le \frac{5}{\sqrt{21}}\left(\frac{16}{45}
         +\frac{29}{45}\frac{825}{2401}\right)<\frac{12}{19}.
$$
Here $B_0=5/\sqrt{21}$ and
$B_d/B_0\le B_5/B_0=(1+5t^2+15t^4/8)/(1+t)^5=825/2401$.
Finally $12/19<7/11<2/\pi$.

## A dimension bound without any coefficient assumption

For any squarefree sum in $n$ coordinates, the common choice $t=d/(n+d)$
in (1) gives a squared ratio at most $e^{-n g(d/n)}$ where
$g(x)=(1/2+x)\log(1+2x)-(1+x)\log(1+x)$.
This works for **every homogeneous harmonic polynomial** of degree $d$
by a Gaussian change of scale in $\mathbb E[WF^2]$. Only ordinary
homogeneity is used in this step. Harmonicity puts this polynomial in
the pure chaos of order $d$. The scaling also works for Euclidean vector
values. Since $g(x)-x^2/(2(1+x))$ vanishes with
its derivative at zero and has second derivative
$x^2/[(1+x)^3(1+2x)]$, the squared ratio is strictly below
$\exp(-d^2/(2(n+d)))$. In particular $10(n+d)\le11d^2$ suffices.
The [angular method](SMALL_RADIAL.md) gives larger scalar ranges.
The proposed degree-five non-Gaussian weight in the review is unnecessary
for that conclusion.

For arbitrary signed hypergraphs (1) remains available. The two missing
inputs for the stronger uniform bound are control of the tilted inclusion
probabilities and a common direction for the derivative coefficients.

## Gaussian dilation in Lean

**Lean** · codex-4db8 · [#1079](https://github.com/agalatan/grothendieck-lean/issues/1079).
Let $X$ be standard Gaussian in $\mathbb R^n$. For real $t$ set
$a^2=e^{-t-t^2/2}$ and $b^2=e^{t-t^2/2}$ with $a,b>0$. Then
$a^2+b^2\le2$ by $\cosh t\le e^{t^2/2}$. The standard Gaussian density
satisfies $\phi(x)^2\le\phi(ax)\phi(bx)$. If $g(bx)=b^df(x)$ and
$0<\mathbb E[g(X)^2]<\infty$, Cauchy–Schwarz and two changes of variables give
[the dilation inequality](Chaos/Core/Dilation.lean#L114)
$$
 e^{dt-(n+d)t^2/2}(\mathbb E|f(X)|)^2
 =a^nb^{n+2d}(\mathbb E|f(X)|)^2\le\mathbb E[g(X)^2].
$$
For a homogeneous function take $g=f$ and $t=d/(n+d)$ to get
[an exponent of $d^2/(2(n+d))$](Chaos/Core/Dilation.lean#L133).
Harmonic order-$d$ chaos is homogeneous by Euler's identity. For $n\ge1$
and positive second moment this proves the strict real comparison under
[$625(n+d)\le692d^2$](Chaos/Core/Dilation.lean#L178). Applying the same
estimate directly to $\sqrt{F^2+G^2}$ gives the strict $\sqrt\pi/2$
comparison for two harmonic components under
[$5000(n+d)\le10349d^2$](Chaos/Core/Dilation.lean#L208). At $d=5$ these
tests reach $n=22$ and $n=46$, respectively.

For $\Delta^2 F=0$ the polynomials $F+\Delta F/2$ and $\Delta F$ are
homogeneous of degrees $d$ and $d-2$. Thus $g=F+r\Delta F$ with
$r=(1-b^2)/2$ satisfies $g(bx)=b^dF(x)$. The two chaos levels in $g$
are orthogonal. At $t=1/d$ the exponent is at least $1/2$ when
$n+d\le d^2$, and $r^2d^2\le25/64$ for $d\ge2$. Hence
$8\mathbb E[(\Delta F)^2]\le d^2\mathbb E[F^2]$ gives
$\mathbb E[g^2]\le(537/512)\mathbb E[F^2]$. This proves the
[strict real comparison](Chaos/Core/Dilation.lean#L315) for positive
second moment under these hypotheses. The stronger scalar ranges below
use a separate paper argument.

## A stronger range for scalar harmonic chaos

For a scalar harmonic homogeneous polynomial, the sign on the sphere
has a radially constant lift bounded by one. Only spherical degree $d$
pairs with $F$. Thus the [angular projection bound](DAMPED.md#the-angular-price-of-a-radial-index)
at $p=0$ gives, for $n>2$ and $h=1-0.216d/(n-2)>0$,
$$
 (\mathbb E|F|)^2 <
 \frac{5407}{6561h}\exp\left(-\frac{d^2}{2(n+d)}\right)
 \quad\text{when }\mathbb EF^2=1 .
$$
Indeed, the spherical squared ratio is at most $5407/(6561h)$.
The proof of that projection estimate uses only $n>2$ and $h>0$
for this single index. The radial squared ratio is bounded by the
common exponential tilt above applied to $|X|^d$. Independence
multiplies the two estimates. Unused coordinates preserve harmonicity.

| Minimum $d$ | 5 | 6 | 10 | 15 | 30 | 100 | 200 | 500 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Maximum $n/d^2$ | 1.5 | 1.6 | 1.7 | 1.8 | 1.87 | 1.91 | 1.92 | 1.93 |

Every column gives strict comparison, including for all squarefree
polynomials, with arbitrary coefficient signs. For the stated ratio $t$
pad with unused variables to dimension $N=\lfloor td^2\rfloor$. Apply
the bound with $n=N$ in both factors, so the hypotheses $N>2$ and $h>0$
need only hold at that dimension. Then $h\ge1-0.216d/(td^2-3)$ and the exponent
in the denominator is at least $1/(2(t+1/d))$. Both lower bounds
increase with $d$. The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/elementary.py) verifies the squared
bound is below $7/11$ at each initial order using the exponential series
through degree four. The [uniform](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py) and [damping](../research/conjecture-K/code/uniform-chaos-codex-a6e3/damped.py)
certificates supply the angular multiplier and its minorant.

## The dense squarefree limit

**P+C, author only** · codex-4db8 · [#1149](https://github.com/agalatan/grothendieck-lean/issues/1149).
In the proposed quartic test in `chat.txt` (lines 4681–4688 and
5101), summing every cubic monomial gives a different limit from
summing disjoint cubics. This distinction holds in every fixed order.

In the notation of the theorem normalize $\sum_i w_i=1$ and put
$Z=\sum_i a_iX_i$, $\psi_d=\mathrm{He}_d/\sqrt{d!}$, $P=d! e_d$.
The squarefree projection of $\psi_d(Z)$ is exactly $\sqrt P\,F$ by
expanding $\prod_i\exp(ta_iX_i-t^2w_i/2)$. Thus
$$
 \|F-\psi_d(Z)\|_2^2=2(1-\sqrt P)
 \le d(d-1)\sum_i w_i^2.
$$
Indeed $P$ is the probability that $d$ independent draws from the
weights are all distinct. Bound $1-P$ by summing the pair collision
probabilities. The estimate gives $L^4$ convergence too when the
right side tends to zero at fixed $d$, by hypercontractivity.

For equal weights on $N\to\infty$ variables and $d=3$ this gives
a normalized third Hermite limit. The squared projection norms of
$\psi_3^2$ at orders $0,2,4,6$ are $1,18,54,20$ by the Hermite
product formula $\binom{3}{m}^2\binom{2m}{m}$. Multiplication of
the original chaos by a fresh $X_0$ convolves these energies with
$(1,2)$ since $X_0^2=1+\mathrm{He}_2(X_0)$. Hence the limiting
[quartic coordinates](LEAN_PROOFS.md) are
$(a_1,a_2,a_3,s)=(20,90,128,276)$.
The proposed $(2,0,2,6)$ instead comes from a normalized sum of
$N$ disjoint cubic monomials times $X_0$. In the square of the sum
the centered diagonal has variance $O(1/N)$ and the cross terms
are pure order six with squared norm $2(1-1/N)$.
See the [exact check](../research/conjecture-K/code/audit-codex-4db8/dense.py).
