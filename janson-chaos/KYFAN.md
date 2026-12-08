# How much gradient energy can a maximizer put in a subspace?

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · [#1068](https://github.com/agalatan/grothendieck-lean/issues/1068) · **P+C, author only**.
[Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/round11.py) · [Scope](SOURCES.md)

Let $F$ be a real order-$d$ chaos of unit variance on $\mathbb R^n$,
$d\ge1$. Write
$$
 A_F=\frac1d\mathbb E[\nabla F\nabla F^\top],\qquad
 \lambda_1\ge\cdots\ge\lambda_n\ge0,\qquad \sum_i\lambda_i=1
$$
for its gradient matrix and eigenvalues. The trace identity is Gaussian
integration by parts. Write $M_d$ for the supremum of $\mathbb E|F|$
over all such $F$ in all finite dimensions, and $c=\sqrt{2/\pi}$.
By the central limit theorem $M_d\ge c$.

**Conclusion.** If $\mathbb E|F|=M_d$, then for $1\le r\le n$
$$
 \sum_{i=1}^r\lambda_i\le \frac{B_{d,r}}{M_d^2},\qquad
 B_{d,r}=\min\left\{
 \frac{15}{8}\sqrt{\frac{3r}{d}+\frac{2r^2}{d^2}},\
 \frac92\frac{(d+\max(r,2)/2)^{1/4}}{\sqrt d}\right\}.       \tag{1}
$$
This is conditional on attainment. More generally, if
$\mathbb E|F|\ge M_d-\delta$, replace the right side by
$(\sqrt{B_{d,r}}/M_d+\sqrt{2\delta/M_d})^2$.
Hence along **any** sequence with $d\to\infty$ and $\delta\to0$, every
subspace of dimension $o(d^2)$ carries a vanishing fraction of the
gradient energy. For exact maximizers $\operatorname{tr}(A_F^2)=
O((1+\log d)/d)$ by the first estimate in (1). Indeed for $i\le d$ use
$i\lambda_i\le\sum_{j\le i}\lambda_j$ to obtain
$\lambda_i^2=O(1/(id))$. For $i>d$ use $\lambda_i\le1/d$ and sum.

There is also a test for a single polynomial, independent of optimality.
Let $T=\sum_{i=1}^r\lambda_i$ and put $C=5407/6561$ from the
[uniform estimate](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md).
If $B=B_{d,r}<c^2$ and
$$
 T>\frac{\left(c\sqrt B+\sqrt{(C-c^2)(C-B)}\right)^2}{C^2} ,
                                                               \tag{2}
$$
then $\mathbb E|F|<c$. In particular $\liminf T>1-c^2/C$ suffices for
eventual strictness when $r=o(d^2)$. The total dimension is unrestricted.

[Changing the Gaussian measure](MIXTURE.md) gives further explicit
tests when the rank is comparable to $d^2$. The [shifted angular
estimate](SHIFT.md) works for rank $d^2$ at 90% gradient mass from
order 75, with no restriction on the other coordinates.

Under the stronger hypothesis $\mathbb E|F|\to2\sqrt2/\pi$,
[the angular subspace estimate](ANGLE_RIGIDITY.md) gives vanishing
gradient mass even in $O(d^2)$ directions. Its equation (16) gives
an explicit bound on this mass for each $d\ge4$.

## A bounded-function estimate

Fix an $r$-dimensional subspace $S$ and decompose the order-$d$ projection
of a measurable $|\sigma|\le1$ into bidegrees relative to $S,S^\perp$,
$$
 G=\Pi_d\sigma=\sum_{j=0}^d G_j,\qquad
 G_j=\Pi_{j,d-j}\sigma,\qquad w_j=\|G_j\|_2^2 .
$$
We will prove
$$
 T_S(G):=\frac1d\mathbb E\|\operatorname{proj}_S\nabla G\|^2
       =\sum_j (j/d)w_j\le B_{d,r}.                           \tag{3}
$$
The equality holds for any order-$d$ polynomial by orthogonality and
integration by parts in $S$. We use the following weighted duality
observation. Suppose $W>0$ depends only on the $S$ coordinates, and for
every order-$j$ polynomial $H$ on $S$ one has
$\mathbb E WH^2\le C_j\mathbb E H^2$, $C_j>0$. Then
$$
 \sum_{j\in J} w_j/C_j\le \mathbb E W^{-1}                    \tag{4}
$$
for any subset $J$ of these indices. Indeed apply weighted
Cauchy–Schwarz to $\mathbb E[\sigma\sum_{j\in J} G_j/C_j]$.
This expectation is the left side, while the weighted second moment
of the sum is at most that side. The cross terms vanish by orthogonality
in $S^\perp$, and the pure estimates apply for each fixed complementary
input. Divide if the left side is positive.

## One direction and then a random direction

For a single Gaussian coordinate $x$ take $W=e^{-x^2/3}$, so
$\mathbb E W^{-1}=\sqrt3$. With $\psi_j=\mathrm{He}_j/\sqrt{j!}$ the
diagonal Mehler formula, integrated against $W\,d\gamma_1$, gives for
$0\le z<1$
$$
 \sum_{j\ge0}z^j\mathbb E[W\psi_j^2]
 =\frac{\sqrt{3/5}}{\sqrt{1-z}\sqrt{1-z/5}} .
$$
Indeed the unintegrated sum is
$(1-z^2)^{-1/2}\exp(zx^2/(1+z))$. The coefficients
$h_i=4^{-i}\binom{2i}{i}$ of $(1-z)^{-1/2}$ satisfy
$h_i\le1/\sqrt{i+1}$ by induction. Since
$(j-l+1)(l+1)\ge j+1$ for $0\le l\le j$, the coefficient of order $j$
is at most
$$
 \frac{\sqrt{3/5}}{\sqrt{j+1}}\sum_{l\ge0}5^{-l}\sqrt{l+1}
 \le \frac{\sqrt{3/5}(5/4)^{3/2}}{\sqrt{j+1}} .
$$
The last step is Cauchy–Schwarz for the geometric weights. Thus (4)
gives $\sum_{k=0}^d\sqrt{k+1}\|\Pi_{k,d-k}\sigma\|_2^2\le15/8$
for every choice of one direction. The total order $d$ is fixed.
Each bidegree uses $k$ slots in that direction and $d-k$ in its full
orthogonal complement.

Now pick a uniform unit vector $v$ in $S$. For each $j$ with $w_j>0$,
let $K$ denote the number of Hermite slots in direction $v$ under the
squared coefficients of $G_j/\sqrt{w_j}$, averaging also over $v$.
In particular $\Pr(K=k)$ is its mean squared projection onto order $k$
in $v$ and order $j-k$ in $S\cap v^\perp$. The one-direction bound
averaged over $v$ therefore gives $\sum_j w_j\mathbb E_j\sqrt K\le15/8$,
where $\mathbb E_j$ uses this law at $j$. For $H=G_j/\sqrt{w_j}$,
$$
 \mathbb E_j K=j/r,\qquad
 \mathbb E_j K(K-1)=
 \frac{\|\Delta_S H\|_2^2+2j(j-1)}{r(r+2)} .
$$
These are the squared norms of the first and second directional derivatives,
averaged using $\mathbb E_v v_i v_l=\delta_{il}/r$ and the three pairings
for the fourth moment of $v$ with denominator $r(r+2)$. The latter follows
by separating radius and direction in a standard Gaussian. The Hessian
squared norm in $S$ integrates to $j(j-1)$ by the Hermite derivative rule.

On order $j$, the [radial recurrence](BLOCKS.md#radial-recurrence)
gives $\|\Delta_S H\|_2^2\le j(j+r-2)$ for $j\ge1$. In fact, for
harmonic degree $\ell$ and radial index $p=(j-\ell)/2$ the squared
lowering coefficient is $4p(p+\ell+r/2-1)=j(j+r-2)-\ell(\ell+r-2)$,
and different chains are orthogonal. Consequently
$\mathbb E_jK^2\le3(j/r)^2+2j/r$. Hölder gives
$(\mathbb E_jK)^3\le(\mathbb E_j\sqrt K)^2\mathbb E_jK^2$, whence
$$
 \mathbb E_j\sqrt K\ge\frac{j/r}{\sqrt{3j/r+2}} .
$$
Sum against $w_j$, bounding the denominator by $\sqrt{3d/r+2}$.
This proves the first estimate in (3).

## A radial estimate up to the quadratic dimension scale

Assume $r\ge2$ and set $m=r/2$, $R=|X_S|^2/2$. Take
$$
 W=\frac{1}{1+(R-m)^2/(64m)},\qquad \mathbb E W^{-1}=65/64 .
$$
We show for order $j\ge1$ on $S$ that
$$
 \mathbb E WH^2\le\frac{25\sqrt8}{16}
           \frac{(m+j)^{1/4}}{\sqrt j}\mathbb E H^2 .          \tag{5}
$$
It suffices to check a normalized radial chain vector $e_p$, since
at fixed $j$ different starting harmonics are orthogonal even with
a radial weight. Recall the [recurrence](BLOCKS.md#radial-recurrence)
for the entire chain of harmonic degree $\ell=j-2p$,
$$
 R e_i=b_i e_{i+1}+(2i+\ell+m)e_i+b_{i-1}e_{i-1},\qquad
 b_i=\sqrt{(i+1)(i+\ell+m)},\quad b_{-1}=0 .
$$
Put $P=p+1$, $Q=p+\ell+m=m+j-p$, $b=b_p=\sqrt{PQ}$. Then
$Q\ge P$ and $Q\ge m$. For every integer $l\ge-p-1$,
$$
 |b_{p+l}/b-1|\le |l|/P ,
$$
since $b_{p+l}/b$ is the geometric mean of $1+l/P$ and $1+l/Q$.

To compare with a constant-coefficient recurrence let
$\eta=8/\sqrt P$, $z=-j/b+i\eta$ and let $w_l'$ denote the Fourier
coefficients of $(2\cos t-z)^{-1}$ for normalized measure on the circle.
Use $w'$ as a sequence label. The Fourier identities are
$$
 w'_{l-1}+w'_{l+1}-zw'_l=\mathbf1_{l=0},\qquad
 \|(l w'_l)_l\|_{\ell^2}\le(2/\eta)\|w'\|_{\ell^2}.
$$
The second follows by differentiating the function and applying Parseval.
Set $T=\sum_{l\ge-p}w'_l e_{p+l}$. The coefficients decrease faster
than every power by smoothness. Thus the series and its termwise
product by $R$ converge in $L^2$ by the recurrence, and taking an
almost everywhere convergent subsequence identifies the latter with $RT$.
The recurrence gives
$$
 ((R-m)/b-i\eta)T=e_p+E,\qquad
 \|E\|_2\le\frac{4\|(l w'_l)_l\|_{\ell^2}+\|w'\|_{\ell^2}}P .
$$
Indeed the error coefficient at $p+l$ is
$(2l/b)w'_l+(b_{p+l-1}/b-1)w'_{l-1}+(b_{p+l}/b-1)w'_{l+1}$.
The estimate includes the missing edge at $l=-p$.

Because $b\eta=8\sqrt Q\ge8\sqrt m$,
$\sqrt W\, |(R-m)/b-i\eta|\le\eta$. The triangle inequality now yields
$$
 \|\sqrt W e_p\|_2
 \le \eta\|w'\|_{\ell^2}+\|E\|_2
 \le \left(1+\frac8{P\eta^2}+\frac1{P\eta}\right)\eta\|w'\|_{\ell^2}
 \le\tfrac54\eta\|w'\|_{\ell^2}.
$$
Finally $I(z)=\int_0^{2\pi}(2\cos t-z)^{-1}dt/(2\pi)$ satisfies
$I(z)^2=1/(z^2-4)$ in the upper half-plane. Expand at $|z|>2$
using the even moments $\binom{2a}a$ of $2\cos t$, then continue
analytically. By Parseval,
$$
 \eta^2\|w'\|_{\ell^2}^2=\eta\,\operatorname{Im} I(z)
 \le\frac{\eta}{\sqrt{|z-2||z+2|}}
 \le\sqrt{\frac{\eta b}{j}}
 \le\sqrt8\,\frac{(m+j)^{1/4}}{\sqrt j}.
$$
Here $|z-2|\ge j/b$ and $|z+2|\ge\eta$. This proves (5).
Applying (4) gives
$$
 \sum_{j=1}^d\frac{\sqrt j}{(m+j)^{1/4}}w_j
 \le\frac{65}{64}\frac{25\sqrt8}{16}<\frac92.
$$
Since $j/d\le (\sqrt j/(m+j)^{1/4})(m+d)^{1/4}/\sqrt d$,
this proves the second estimate of (3). For $r=1$ adjoin an unused
coordinate to $S$ and apply the result at $r=2$.

## From bounded functions to gradient eigenvalues

Choose $S$ spanned by the top $r$ eigenvectors of $A_F$. Thus
$T_S(F)=T$. Let $\sigma=\operatorname{sgn} F$ and $G=\Pi_d\sigma$.
[Projection duality](PROJECTIONS.md#a-bounded-function-formulation)
gives $\|G\|_2\le M_d$. Therefore
$$
 \|G-M_dF\|_2^2\le2M_d(M_d-\mathbb E|F|).
$$
The seminorm $\sqrt{T_S}$ is bounded by the $L^2$ norm on order $d$,
so (3) and the triangle inequality give (1) and its near-maximizer
version.

For the individual test, split $\langle F,G\rangle$ across the
bidegrees with weights $j/d$ and $1-j/d$. Use $\|G\|^2\le M_d^2\le C$
in the second part. Cauchy–Schwarz gives
$$
 \mathbb E|F|\le\sqrt{T T_S(G)}
       +\sqrt{(1-T)(C-T_S(G))}.
$$
The right side equals $\sqrt C\cos(\theta-\phi)$ with
$\theta=\arcsin\sqrt T$ and $\phi=\arcsin\sqrt{T_S(G)/C}$.
Since $B<c^2$, the angle $\arcsin\sqrt{B/C}+\arccos(c/\sqrt C)$
lies below $\pi/2$. Its squared sine is the threshold in (2).
Hence (2) forces $\theta>\phi+\arccos(c/\sqrt C)$, proving strictness.
This strengthens the individual test for [Part 12](PARTS_11_14.md).
All the estimates concern ordinary order-$d$ chaoses and their
projections. They leave open a maximizer with gradient energy
distributed over many directions.
