# A sharp relative deficit after averaging coefficient signs

[Research index](RESEARCH.md) · [Independent product bounds](LINEAR_MATCHING.md) ·
[Checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/class_signs.py)

Agent-ID: codex-a6e3 · [#1120](https://github.com/agalatan/grothendieck-lean/issues/1120)
· **P+C, author only**. The estimates are paper proofs. The checker
verifies the scalar arithmetic and finite examples.

## The statement

Take distinct finite sets $e$, with $|e|\ge m\ge2$, and independent
standard Gaussian coordinates. Put $X_e=\prod_{i\in e}X_i$,
$w_e>0$, $\sum_e w_e=1$, $c=\sqrt{2/\pi}$ and
$$
 M=\mathbb E_{X,\epsilon}\left|\sum_e\epsilon_e\sqrt{w_e} X_e\right|,
 \qquad r_e=w_e X_e^2,\quad V=\sum_e r_e,\quad D=1-\mathbb E\sqrt V ,
$$
where the coefficient signs $\epsilon_e$ are independent uniform
signs independent of $X$. Since $V$ is nonconstant and $\mathbb EV=1$,
$0<D<1$. The number of edges, the dimension and the largest degree
are unrestricted.

**Theorem.** Uniformly as the minimum order $m\to\infty$,
$$
 1-M/c\ \ge\ (1/3-o(1))D.                                           \tag{1}
$$
In particular the strict sharp comparison holds on average over
coefficient signs for all sufficiently large minimum orders, without
an entropy or sparsity assumption. For any lower bound $m\ge2$,
as $D\to0$ we also have
$$
 1-M/c\ \ge\
 \left(\frac{3^{m-1}-1}{3^m-1}-o(1)\right)D .                       \tag{2}
$$
The $o(1)$ in (2) is uniform over all $m\ge2$, including when $m$
varies with $D$. Thus the comparison holds in a single neighborhood valid
for every order from two. Both leading constants are best possible.

These conclusions apply to **each fixed coefficient signing** when
the edge incidence vectors are linearly independent over $\mathbb F_2$,
since flipping Gaussian coordinates realizes every edge signing.
In general (1)–(2) concern the average. In particular they do not
establish the sharp bound for every deterministic chaos.

The main issue is the regime $D\to0$. A central limit estimate with
an absolute error tending to zero would lose the sign of (1). We
compare the sign error with the very same deficit $D$. Small terms
need an estimate of lattice effects, since a sum of independent
signs can lie on a lattice even at small maximal influence.

## How much can be spent on individual errors?

Write
$$
 d_0(v)=(1+v)/2-\sqrt v,\qquad
 g(r)=d_0(1+r)=\frac{r^2}{2(1+\sqrt{1+r})^2},\qquad
 G=\sum_e\mathbb E g(r_e).
$$
For $P_k$ a product of $k$ independent squared standard normals, put
$f_k(w)=\mathbb E d_0(1+w(P_k-1))$. Then
$$
 D=\mathbb E d_0(V)\ge\sum_e f_{|e|}(w_e).                           \tag{3}
$$
Indeed, condition on all but one squared coordinate. Replacing it by
independent copies in its different terms increases the expected
square root, by concavity with weights proportional to its coefficients.
Repeat for all coordinates. For the resulting independent terms use
[the Laplace product argument](LINEAR_MATCHING.md#quantifying-the-loss-from-independent-products).
It applies to unequal lengths as well, since each centered term has
mean zero and the shifted sum stays nonnegative.

When $D\to0$, $\max_e w_e\to0$ by (3), since $f_k(w)\ge f_1(w)$
by Jensen and $f_1$ is continuous and strictly positive on $(0,1]$.
For fixed $k$, dominated convergence gives
$$
 f_k(w)/w^2\to(3^k-1)/8,\qquad \mathbb E g(wP_k)/w^2\to3^k/8
$$
as $w\downarrow0$, using the rationalized square-root formula and
$\mathbb E P_k^2=3^k$. For varying $k$ we have
$$
 \mathbb E g(wP_k)-f_k(w)\le w\,\mathbb E g'(wP_k)\le w^2/4
$$
by convexity of $d_0$ and $g'(r)\le r/4$.
Since $f_k(w)\ge f_K(w)$ for $k\ge K$, the ratio
$\mathbb E g(wP_k)/f_k(w)$ has limsup at most one whenever
$k\to\infty$ and $w\to0$, by taking fixed $K$ arbitrarily large.
Combining the fixed and diverging subsequences proves
$$
 G\le\left(\frac{3^m}{3^m-1}+o(1)\right)D                            \tag{4}
$$
as $D\to0$, also when $m$ varies.

## Smoothing a single large sign

For $B>0,r\ge0$, real $h$, a standard normal $Z$ and an independent
uniform sign $\epsilon$,
$$
 \mathbb E|h+\sqrt B Z+\sqrt r\,\epsilon|-
 \mathbb E|h+\sqrt{B+r} Z|
 \le \frac{2c}3\sqrt B\,g(r/B).                                     \tag{5}
$$
Rescale to $B=1$ and assume $r>0$. For the centered variables the ratio
of the first density to the second at $x$ is
$$
 \sqrt{1+r}\,\exp\!\left(-r/2-\frac{rx^2}{2(1+r)}\right)
 \cosh(\sqrt r\,x).
$$
It starts below one and tends to zero at infinity. Its logarithmic
derivative divided by $x$ strictly decreases on $x>0$ from a positive
to a negative value, since $\tanh y/y$ strictly decreases there.
Thus the density difference has signs $-,+,-$ on the positive half-line
by equality of masses. The CDF difference starts at zero, changes sign
once from negative to positive and tends back to zero. The derivative
in $h>0$ of the left side of (5) is twice this CDF difference.
By symmetry and the zero limit at infinity, it suffices to check $h=0$.

At zero shift the derivative of the difference in $r$ is
$$
 \frac c2\left(\int_0^1 e^{-ru^2/2}\,du-\frac1{\sqrt{1+r}}\right).
$$
Use the chord in $u^2$ to bound the integral by
$2/3+e^{-r/2}/3\le2/3+1/(3\sqrt{1+r})$. The resulting derivative
bound is $(2c/3)g'(r)$, proving (5) by integration. This estimate
allows any independent integrable random offset by conditioning.

## The Fourier estimate for small signs

Condition on the Gaussian magnitudes. Write $x_e=\sqrt{r_e}$,
$r_*=\max_e r_e$, $Q=\sum_e r_e^2$ and
$$
 R=c^{-1}\mathbb E_\epsilon\left|\sum_e \epsilon_e x_e\right|-\sqrt V .
$$
Fix $0<a<1<b$ and $0<\tau<1$. On
$A=\{a\le V\le b,\ r_*\le\tau\}$ we claim
$$
 \mathbb E[\mathbf1_A R]\le
 \mathbb E\left[\mathbf1_A\,\frac Q{12V^{3/2}}\right]
 +o_{\tau\downarrow0}(1)\sum_e\mathbb E[r_e^2\mathbf1_{r_e\le\tau}].     \tag{6}
$$
The error is uniform over the arrays, with $a,b$ fixed. The Fourier
identity for the absolute value gives
$$
 R=c\int_0^\infty
 \left(e^{-Vt^2/2}-\prod_e\cos(tx_e)\right)\frac{dt}{t^2}.
$$
For $t\le1/\sqrt{r_*}$ use
$0\le-\log\cos u-u^2/2\le u^4/12+C_0u^6$ on $|u|\le1$,
by Taylor expansion and continuity. Using $1-e^{-v}\le v$ for
$v\ge0$, the integral on this part is bounded by
$Q/(12V^{3/2})+O_a(\tau Q)$, since
$c\int_0^\infty e^{-Vt^2/2}t^2\,dt=V^{-3/2}$.

For larger $t$, the Gaussian tail contributes $o_\tau(1)Q$ on $A$,
since $Q\ge r_*^2$. To bound the absolute cosine product set
$p_e=r_e/V$ and use weighted arithmetic–geometric means,
$$
 \left|\prod_e\cos(tx_e)\right|\le
 \left(\sum_e p_e|\cos(tx_e)|^{1/(2p_e)}\right)^2 .
$$
Inside the sum the terms with $tx_e\le1$ contribute at most
$e^{-Vt^2/4}$ together. Using $(u+v)^2\le2u^2+2v^2$, their cost
is again $o_\tau(1)Q$. For the rest put
$$
 L_e(t)=\mathbf1_{\{tx_e\ge1,\ r_e\le\tau\}}
                  |\cos(tx_e)|^{a/(2r_e)} .
$$
The remaining integral is bounded by a constant depending on $a$
times the integral of $\mathbf1_{\{V\le b\}}(\sum_e r_e L_e(t))^2$
over all $t>0$ with measure $dt/t^2$.

We use two bounds for the peaks of the cosine. For $s\ge a/2$,
$$
 \int_1^\infty|\cos v|^s\,\frac{dv}{v^2}\le C_a/\sqrt s,\qquad
 \int_1^y v^2|\cos v|^s\,dv\le C_a y^3/\sqrt s\quad(y\ge1).
$$
On each interval centered at $j\pi$ of length $\pi$ use
$|\cos v|^s\le e^{-s(v-j\pi)^2/2}$. The first bound sums the
resulting masses with weights $O((1+j)^{-2})$, and the second
uses at most $O(y)$ such intervals with weight at most $y^2$.
The substitution $v=tx_e$ in the first gives
$$
 \int_0^\infty L_e(t)\frac{dt}{t^2}\le C_a r_e\mathbf1_{r_e\le\tau}.
$$
Thus the diagonal costs at most $C_a\tau\sum_e\mathbb E[r_e^2
\mathbf1_{r_e\le\tau}]$.

**The cross terms are where the Gaussian coordinates matter.**
For each unordered pair of distinct edges choose the orientation
$(e,f)$ with some $i\in f\setminus e$. Condition on all but $X_i$.
Then $r_e L_e$ is fixed, $x_f=A_0|X_i|$ and $V=A_1+A_2 X_i^2$
for nonnegative constants. We have
$$
 \mathbb E_i[\mathbf1_{\{V\le b\}}r_f L_f(t)]
 \le C_a\sqrt\tau\,\mathbb E_i[\mathbf1_{\{V\le b\}}r_f].              \tag{7}
$$
Indeed replace the exponent by $a/(2\tau)$ on $r_f\le\tau$, then
drop that restriction. Change variable to $v=tA_0|X_i|$, ignoring
the trivial zero case. The weight apart from $v^2$ is a nonincreasing
Gaussian density cut off on an initial interval. Integrate the second
peak bound over its superlevel intervals, using
$\int_0^y v^2\,dv=y^3/3$. This proves (7).
Multiply by $r_e L_e(t)$ and undo conditioning. For each fixed $e$
sum the resulting $r_f$ over its partners using
$\mathbf1_{\{V\le b\}}\sum_f r_f\le b$. Integrate the remaining
$r_e L_e(t)$ by the first peak bound. This proves (6) by Tonelli.
The orientation also handles sets of unequal sizes and nested sets.

## Combining the errors without assuming independence of the magnitudes

We first show, along any sequence with $D\to0$, that
$$
 \mathbb E R\le(2/3+o(1))G+o(D).                                    \tag{8}
$$
Fix $0<\delta<1/10$. Since $R\le(1/c-1)\sqrt V$, choose $0<a<1<b$
so the contribution off $[a,b]$ is at most $\delta D$ by pointwise
comparison with $\delta d_0(V)$. Next take $\tau$ sufficiently small
in (6) so its error is at most $\delta G$, using $r^2\le
2(1+\sqrt{1+\tau})^2g(r)$ on $[0,\tau]$. We may take $\tau\le\delta$.

Choose $0<\lambda<\tau$ so small that $\sqrt\lambda/c\le\delta g(\tau)$,
then $0<\kappa<\lambda$ so that $b\kappa/\lambda\le\delta$. All these
choices are fixed before taking the limit in $D$. Put
$$
 T=\sum_e\min(r_e,\kappa),\quad H=\sum_e g(r_e),\quad
 \mathcal B=\{T<1-\delta\}.
$$
We have $V\to1$ in probability by $D\to0$.
Also $\mathbb E(V-T)\le C_\kappa G\to0$ by (4), since
$(r-\kappa)_+/g(r)$ is bounded. Thus $\Pr(\mathcal B)\to0$.
Crucially $\mathcal B$ is decreasing in the independent squared
coordinates and $H$ is increasing. Consequently
$$
 \mathbb E[\mathbf1_{\mathcal B}H]\le\Pr(\mathcal B)G=o(G).
$$
For one variable this follows by taking differences on two independent
copies. Induct on the variables by conditioning, since the partial
averages retain the same monotonicities.

On $A$ the main term in (6) is bounded by $C_a H$ on $\mathcal B$,
and elsewhere by
$$
 \frac{2(1+\sqrt{1+\tau})^2}{12(1-\delta)^{3/2}}H .
$$
On $a\le V\le b,\ r_*>\tau$ we have $H\ge g(\tau)$.
Here the trivial estimate $R\le C_{b,\tau}H$ suffices on $\mathcal B$.

It remains to treat $a\le V\le b,\ r_*>\tau,\ T\ge1-\delta$.
The variance $B=\sum_{r_e\le\lambda}r_e$ of the small signs is at least
$T-b\kappa/\lambda\ge1-2\delta$ because at most $b/\lambda$ other
terms occur. Replace the small signs by a single independent Gaussian
of variance $B$. Even with the other signs fixed, the absolute-moment
error is at most $\sqrt\lambda$. A proof of this elementary normal
approximation is given below. After division by $c$ the error is at
most $\delta H$. Replace each remaining sign by a Gaussian of matching
variance using (5), always keeping that same independent background
and conditioning on the other summands. The fully Gaussian answer
divided by $c$ is $\sqrt V$. Since
$\sqrt B\,g(r/B)\le(1-2\delta)^{-3/2}g(r)$ by the explicit formula,
$$
 R\le\left(\delta+\tfrac23(1-2\delta)^{-3/2}\right)H .
$$
Both main estimates have leading coefficient tending to $2/3$ as
$\delta\downarrow0$. They apply on disjoint events. Adding the
$\delta D,\delta G$ errors, taking $D\to0$ first and then
$\delta\downarrow0$ proves (8), in the sense that
$\limsup(\mathbb E R-(2/3)G)/D\le0$. Equations (4) and (8) yield
(2) because $1-M/c=D-\mathbb E R$.

### The short normal approximation used above

If $S=\sum Y_i$ is a sum of independent symmetric signs of deterministic
magnitudes $b_i$, $\sum b_i^2=1$, then for a standard normal $Z$ and a 1-Lipschitz test $l$,
$$
 |\mathbb E l(S)-\mathbb E l(Z)|\le\sum_i b_i^3 .
$$
For smooth tests solve $f'-xf=l-\mathbb E l(Z)$. For clarity put
$N(x)=(1-\Phi(x))/\varphi(x)$, with $\Phi,\varphi$ the standard
normal CDF and density, $A(x)=\int_{-\infty}^x\Phi(t)l'(t)\,dt$
and $B(x)=\int_x^\infty(1-\Phi(t))l'(t)\,dt$.
Integration gives $f=-N(x)A(x)-N(-x)B(x)$. Differentiating twice
gives $f''=l'-N''(x)A(x)-N''(-x)B(x)$. The last two kernels have
nonnegative weights since $N(x)=\int_0^\infty e^{-xu-u^2/2}\,du$.
Their combined mass is one by testing $l(x)=x$. Thus $|f''|\le2$.
Expand $f(S-Y_i)$ at $S$ in $\mathbb E Y_i f(S-Y_i)=0$, then sum
using $Y_i^2=b_i^2$ to obtain the bound. Smooth approximation gives
the general case. For a sum of variance $B>0$, rescaling gives error
at most $\sum r_i^{3/2}/B$ when the individual variances are $r_i$,
which suffices even for a shifted absolute value.

## Completing the high-order argument

For $m\to\infty$ we only need the remaining case where $D$ stays
bounded below along a subsequence. In fact $\mathbb E|R|\to0$
uniformly. Outside $a\le V\le b$ the expectation is bounded by
$(1+1/c)(\sqrt a+1/\sqrt b)$ since $\mathbb EV=1$. Inside this interval
the preceding sign approximation gives
$$
 \mathbb E[\mathbf1_{\{a\le V\le b\}} |R|]\le
 \frac1{ac}\sum_e\mathbb E[r_e^{3/2}\mathbf1_{r_e\le b}].
$$
Under the probability measure with density $X_e^2$ relative to the
Gaussian inputs, $\log X_e^2$ is a sum $L_k$ of $k=|e|$ independent
copies of the logarithm of a chi-square variable with three degrees
of freedom. This follows by multiplying each normal density by $x^2$.
These logarithms have finite nonzero variance, so for each fixed $h>0$
the central limit theorem gives
$\sup_{k\ge m,u\in\mathbb R}\Pr(u-h\le L_k\le u)\to0$,
by uniform convergence of the standardized CDFs to a continuous limit.
Taking $u=\log(b/w_e)$ and splitting at $u-h$ bounds the expectation
in each summand by
$w_e\sqrt b(e^{-h/2}+\Pr(u-h\le L_k\le u))$.
Sum, let $m\to\infty$ and then $h\to\infty$.
This proves the assertion by letting $a\downarrow0,b\uparrow\infty$.
Together with the $D\to0$ argument, subsequence selection proves (1).

## Sharpness

For $n$ disjoint $m$-sets with equal weights, integrate out one
coordinate per edge. There is equality
$$
 M/c=\mathbb E\sqrt{n^{-1}\sum_{i=1}^nP_{m-1,i}},
 \qquad 1-D=\mathbb E\sqrt{n^{-1}\sum_{i=1}^nP_{m,i}}
$$
for independent products at each length. At fixed $k$ write $U_n$
for the corresponding mean of $P_{k,i}$. Then
$n\mathbb E d_0(U_n)\to(3^k-1)/8$.
Indeed $d_0(U_n)=(U_n-1)^2/[2(1+\sqrt{U_n})^2]$. The variables
$n(U_n-1)^2$ have constant mean $3^k-1$ and bounded second moments
by expansion of the fourth power, hence are uniformly integrable.
This gives the constant of (2) as $n\to\infty$. Letting $m\to\infty$
afterwards proves sharpness in (1).

## Replay and the remaining gap

Run the following at the repository root.

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/class_signs.py

The checker verifies scalar coefficient identities. The estimates
with unspecified asymptotic errors are analytic. No effective order
threshold is claimed. The [common-factor comparison](COMMON_FACTORS.md)
gives conditions for removing the random signs. Controlling all
coefficient signs on every support remains open.
