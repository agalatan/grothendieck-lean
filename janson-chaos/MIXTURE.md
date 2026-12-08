# The sharp comparison through quadratic dimension

[Research index](RESEARCH.md) · [Radial weight](RADIAL_WEIGHT.md) ·
[Projection multiplier](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md) · [Exact checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.

For a real scalar chaos $F$ of order $d$ on $n$ Gaussian coordinates,
normalized by $\mathbb EF^2=1$, the strict comparison
$\mathbb E|F|<\sqrt{2/\pi}$ holds whenever **$d\ge29$ and $n\le d^2$**.
In arbitrary ambient dimension let $T$ be the fraction of gradient energy
in some $r$-dimensional subspace $S$,
$$
 T=d^{-1}\mathbb E\|\operatorname{proj}_S\nabla F\|^2.
$$
Any row of this table suffices for strict comparison. The first six
rows give dimension bounds by taking $S$ to be the entire space.
For those rows [the angular argument](DAMPED.md) improves the cutoffs
further. The remaining rows allow arbitrarily many additional coordinates.
[Shifting the radial center](SHIFT.md) improves several of these rows.

| Minimum $d$ | Maximum $r/d^2$ | Minimum $T$ |
|---:|---:|---:|
| 21 | 0.75 | 1 |
| 29 | 1 | 1 |
| 47 | 1.2 | 1 |
| 116 | 1.4 | 1 |
| 272 | 1.5 | 1 |
| 2500 | 1.6 | 1 |
| 100 | 0.5 | 0.88 |
| 100 | 0.75 | 0.9 |
| 100 | 1 | 0.94 |
| 500 | 0.5 | 0.84 |
| 500 | 0.75 | 0.86 |
| 500 | 1 | 0.9 |
| 500 | 1.2 | 0.93 |
| 500 | 1.4 | 0.98 |
| 2000 | 0.5 | 0.83 |
| 2000 | 1 | 0.88 |
| 2000 | 1.5 | 0.98 |

The key is to apply a spectral estimate to the **weighted polynomial**
under two Gaussian measures. Their mixture cancels the weight in the
absolute moment. In the generator error a term involving the radius
can then be bounded pointwise, independently of the fourth moment.
The argument also applies in arbitrary ambient dimension when sufficiently
many Hermite indices lie in a chosen subspace.

For two separately harmonic blocks the [exact mixture](TWO_BLOCKS.md)
keeps the hyperbolic secant in the reciprocal sum. It allows opposite
imbalances of the two block degrees in different summands.

## 1. A projection estimate with an error term

Let $L=\Delta-x\cdot\nabla$, $C=5407/6561$, $b=27/250$.
For any real $H$ in the Gaussian $L^2$ domain of $L$, and any real
$D>0$, one has
$$
 \boxed{\quad\|H\|_1\le\sqrt C\,\|H\|_2+
       \frac bD\|(L+D)H\|_2.\quad}                              \tag{1}
$$
Under a nonsingular centered Gaussian with covariance $\Sigma$,
use $L=\operatorname{tr}(\Sigma\nabla^2)-x\cdot\nabla$ by linear change
of variables. The case of integral $D$ and $LH=-DH$
recovers the [uniform bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md).

We extend that certificate's multiplier estimate here to every real
$D>0$. This extension is an analytic step. The checker `uniform.py`
verifies the scalar inequalities used in the original integer-order proof.
Only the final extraction of the single level $j=D$ would require
integrality, and we keep the whole sum instead. Indeed the Mehler
parameter is $q^{1/D}$, $q=81/100$, the gradient bound uses
$D(e^{2\log(1/q)/D}-1)\ge2\log(1/q)$, and the final identity sums
over all integer levels $j$ with multiplier argument $j/D$.
For $|f|\le1$ it yields
$$
 \sum_{j\ge0}\frac{M(j/D)}{M(1)}\|\Pi_j f\|_2^2\le C .
$$
We sharpen the lower estimate on the multiplier to
$$
 \frac{M(1+v)}{M(1)}\ge (1-b|v|)_+^2\qquad (v\ge-1).            \tag{2}
$$
Let $P$ have multipliers $(1-b|j/D-1|)_+$. Then
$\|Pf\|_2\le\sqrt C$ and $\|(I-P)H\|_2\le b\|(L+D)H\|_2/D$.
Pair $H$ with its sign and split the pairing using $P$ and $I-P$.
Cauchy–Schwarz proves (1).

**Verification of (2).** For $|v|\ge1/b$ use the original nonnegativity
certificate. Otherwise multiply by $e^{2\alpha v}$, $\alpha=\log(1/q)$.
The difference to check is
$$
 1-\nu/q+\lambda_0 v-\eta v^2+
 \frac{\nu+\mu_0 v}{q}e^{\alpha v}
 -(1-b|v|)^2e^{2\alpha v}
$$
with $(\nu,\lambda_0,\eta,\mu_0)=(0.0098,0.3964,0.059965,0.01538)$.
The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py) uses $v=-t$ and $v=t/b$ for $0\le t\le1$.
It brackets $\alpha=2\operatorname{arctanh}(19/181)$ using twelve
terms and a geometric tail. For the exponential of $a t$, use degree
24 at the approximate coefficient $\tilde a$. If $|a|,|\tilde a|\le U<4$,
the error is at most
$$
 t\left(81|a-\tilde a|+\frac{U^{25}}{25!(1-U/26)}\right)
$$
by $e<3$ and the series tail. Subtract the error bounds with absolute
prefactors, cancel the common zero at $t=0$, and check strict positivity
of each resulting polynomial on $[0,1]$ by rational Bernstein subdivision.

## 2. Change of Gaussian measure

Let $S$ have dimension $r\ge2$ in any finite ambient dimension and
$1\le k\le d$. Assume that **all** the bidegrees of $F$ on $S,S^\perp$
are $(j,d-j)$ with $j\ge k$. The unrestricted subspace test below will remove this support hypothesis.
Write
$$
 m=r/2,\quad R=|x_S|^2/2,\quad a=m+k,\quad \lambda=k/a,\quad
 z=\lambda(R-a),\quad p=\frac{e^z}{1+e^z},\quad W=2(1-p).
$$
Define finite measures $\mu_0=\gamma/2$ and $\mu_1=e^z\gamma/2$,
where $\gamma$ is the original Gaussian measure. Use $i=0,1$ as an index.
Thus $\mu=\mu_0+\mu_1=\gamma/W$ and
$$
 Z=\mu(1)=\frac{1+e^{-k}(1-\lambda)^{-m}}2,\qquad
 \frac{d\mu_1}{d\mu}=p.
$$
After normalization the two measures are Gaussian with covariance
$(1-i\lambda)^{-1}$ on $S$ and identity on $S^\perp$. Write
$L_i=L+i\lambda\Delta_S/(1-i\lambda)$ for the corresponding generators.
For $H=WF$ apply (1) at $D=d$ on both probability spaces. Sum with
weights $\mu_i(1)$ and apply Cauchy–Schwarz in the index. This gives
$$
 \mathbb E_\gamma|F|\le\sqrt Z\left[
   \sqrt{C\mathbb E_\gamma[W F^2]}+
   \frac b d\left(\sum_i\int ((L_i+d)H)^2\,d\mu_i\right)^{1/2}
 \right].                                                       \tag{3}
$$
All derivatives used here have polynomial growth, so Gaussian integration
by parts against each Hermite polynomial and Parseval justify the domain
condition. The same calculation works in unused coordinates.

The [common-phase estimate](RADIAL_WEIGHT.md) gives
$$
 \mathbb E_\gamma[W F^2]\le 1+(m+d)\lambda^3/12.                \tag{4}
$$
In fact the weight is decreasing in $R$ and increases if the center
$a$ is changed to $m+j$ for $j\ge k$. For each bidegree apply the
radial bound with slope $\lambda$ and this new center in the $S$
coordinates, holding the others fixed. Cross terms integrate to zero
by orthogonality in $S^\perp$.

## 3. Controlling the generator error

Put $N_S=x_S\cdot\nabla_S-\Delta_S$. Direct differentiation gives
$$
 \begin{aligned}
 \frac{1-i\lambda}{W}(L_i+d)(WF)
 ={}&\lambda(i-2p)\Delta_S F
       +2p\lambda(k-N_S)F\\
 &+2p\{z+\lambda^2 R(2p-1-i)\}F .                              \tag{5}
 \end{aligned}
$$
Indeed $W'/W=-\lambda p$ and $W''/W=\lambda^2p(2p-1)$ with derivatives
in $R$. Use $LF=-dF$ and $x_S\cdot\nabla_S F=N_S F+\Delta_S F$.
The terms involving $r$ and $k$ combine into the centered variable $z$.

In the sum of squared norms in (3), a factor $W$ on the right of (5)
leaves the weight $W\,d\gamma$ and a Bernoulli index of mean $p$.
Write $\mathbb E_i$ for that conditional average. The two identities
$$
 W\mathbb E_i(i-2p)^2=Wp\le1/2,\qquad
 \mathbb E_i(2p-1-i)^2=1-p
$$
are the reason to keep both measures. By the
[lowering coefficient](BLOCKS.md#radial-recurrence),
$\|\Delta_S F\|_2^2\le d(d+r-2)$, since on degree $j$ the squared
coefficient is $j(j+r-2)-\ell(\ell+r-2)$ with angular degree $\ell$.
Also $\|(k-N_S)F\|_2\le d-k$ and $2p\sqrt W\le 2$.

For the last line of (5) use
$$
 2p\sqrt W\,|z|\le 2\sqrt2 |z|e^{-|z|/2}\le4\sqrt2/e<21/10,
 \qquad 2p\sqrt{W(1-p)}=2\sqrt2\,p(1-p)\le 1/\sqrt2 .
$$
The second coefficient times $|z|$ is at most $2\sqrt2/e<2$.
Since $\lambda^2R=\lambda k+\lambda z$, the triangle inequality
in (3) and $(1-i\lambda)^{-1}\le(1-\lambda)^{-1}$ now yield
$$
 \boxed{
 \mathbb E|F|\le\sqrt Z\left[\sqrt{C(1+(m+d)\lambda^3/12)}+b E\right],
 \qquad
 E=\frac{\lambda\sqrt{d(d+r-2)/2}+2\lambda(d-k)
         +21/10+\lambda k/\sqrt2+2\lambda}{d(1-\lambda)}.
 }                                                               \tag{6}
$$
The explicit dependence on $d-k$ is harmless for $r$ proportional
to $d^2$, even if the complement has arbitrarily many coordinates.

## 4. Partial concentration with no support assumption

Use $k=d$ in the definitions of $a,\lambda,z,p,W,Z$. Now allow
**every** bidegree $(j,d-j)$ with $0\le j\le d$. Set $h=1-T$.
The squared norms $w_j$ of these projections satisfy
$\sum_j (d-j)w_j=dh$ by integration by parts on $S$. Consequently
$\|(d-N_S)F\|_2^2=\sum_j(d-j)^2w_j\le d^2h$.
Equation (5) holds without any support assumption. Thus in (6) use
$2\lambda d\sqrt h$ in place of $2\lambda(d-k)$.

For (4), moving the center from $m+j$ to $m+d$ increases the weight
by at most $\lambda(d-j)/2$ since the derivative of $\tanh$ is at most
one. The common-phase computation also holds for $j=0$ by the gamma
characteristic function. Summing with weights $w_j$ proves
$$
 \mathbb E_\gamma[W F^2]\le1+d\lambda^2/12+\lambda dh/2 .
$$
Use this as the first term under $C$ in (6).
In particular no control of the number of directions in $S^\perp$ is
needed. One may maximize $T$ by taking the top eigenvectors of the
[gradient matrix](KYFAN.md).

### Checking the finite cutoffs

For a row with ratio $s$ and minimum mass $T_0$, take $h=1-T_0$
as an upper bound on the loss. Enlarge $S$ to $r=\lfloor sd^2\rfloor$
with unused coordinates and take $k=d$. We have $a\ge sd^2/2$. Let
$l=2/(sd)$ and $u=1/(s+4/(3d))$. Then $\lambda\le l<1$ and
$(m+d)\lambda^3=d\lambda^2$. The [radial Jensen estimate](RADIAL_WEIGHT.md#explicit-range)
gives $Z\le(1+e^{-u})/2$. Replacing $1/\sqrt2$ by $283/400$ in
the last term involving $k$ gives
$$
 E_{\rm partial}\le E_*=\frac{\sqrt{2(s+1/d)/d}/s+2l\sqrt h+(21/10+283/(200s)+2l)/d}{1-l}.
$$
Here $E_{\rm partial}$ denotes $E$ after the replacement above
and $\lambda dh/2\le h/s$. The upper bounds are nonincreasing in $d$.
The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py) verifies at the first degree of each row
$$
 \frac{1+(\sum_{j=0}^{17}u^j/j!)^{-1}}2
 \left(\sqrt{C(1+d l^2/12+h/s)}+b E_*\right)^2
 <\frac{226}{355}<\frac2\pi .
$$
It rounds square roots upward by integer square roots and uses Machin's
formula for the last comparison. The script reuses the operations in
[uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py). Run both certificates as described in
[Sources](SOURCES.md).

## 5. Growing subspaces and arbitrary ambient dimension

The partial concentration estimate immediately gives, for $r/d^2\to t>0$
and $T\to T_*$,
$$
 \limsup(\mathbb E|F|)^2\le C(1+(1-T_*)/t)(1+e^{-1/t})/2.
$$
A second version tracks a whole interval of bidegrees.

Take $r/d^2\to t\in(0,\infty)$, $k=\lceil\alpha d\rceil$ for fixed
$0<\alpha\le1$. Then $\lambda=O(1/d)$, $E=O(1/\sqrt d)$ and
$-k+m\log(1+k/m)\to-\alpha^2/t$. In particular, if $P$ projects onto
the bidegrees with $j\ge k$, equation (6) gives
$$
 \sup_{F=PF,\ \|F\|_2=1}(\mathbb E|F|)^2
 \le D(t,\alpha)+o(1),\qquad
 D(t,\alpha)= C\frac{1+\exp(-\alpha^2/t)}{2}.                   \tag{7}
$$
With $\alpha=1$ the scalar dimension theorem holds eventually whenever
$$
 \limsup n/d^2<t_*=\frac1{\log(1/(4/(\pi C)-1))}.
$$
Pad dimensions up to $\lfloor t d^2\rfloor$ with the limsup below
$t<t_*$. The strict gap in the limit proves eventual strictness.

There is also a quantitative restriction on the gradient matrix
without a bidegree support hypothesis. For a general unit $F$ put
$T=d^{-1}\mathbb E\|\operatorname{proj}_S\nabla F\|^2$ and $c=\sqrt{2/\pi}$.
By the [bidegree identity](KYFAN.md#a-bounded-function-estimate),
$T\le\alpha+(1-\alpha)\|PF\|_2^2$. If $T\to1$, then
$\|F-PF\|_2\to0$ for every $\alpha<1$. Letting $\alpha\uparrow1$
in (7) gives the same limiting bound as for the whole dimension.

Fix $t<t_*$ and choose $\alpha<1$ close enough to one that
$D=D(t,\alpha)<c^2$. If $\liminf\mathbb E|F|\ge c$, then
$$
 \limsup T\le \alpha+(1-\alpha)
 \left(\frac{c\sqrt D+\sqrt{(C-c^2)(C-D)}}C\right)^2<1.          \tag{8}
$$
Indeed $G=\Pi_d\operatorname{sgn} F$ satisfies $\|G\|_2^2\le C$
and $\|PG\|_2^2\le D+o(1)$ by duality in (7).
Along a subsequence realizing the limsup of $T$, pass to limits $p_*,q_*$
of $\|PF\|_2^2,\|PG\|_2^2$. Splitting $\langle F,G\rangle$ at $P$ gives
$$
 c\le\sqrt{p_*q_*}+\sqrt{(1-p_*)(C-q_*)}.
$$
Divide by $\sqrt C$ and use the cosine difference formula. The angle
$\arcsin\sqrt{p_*}$ is at most
$\arcsin\sqrt{D/C}+\arccos(c/\sqrt C)<\pi/2$, which proves (8).

For a sequence approaching the supremum $M_d$ over all dimensions,
replace the square in (8) by $D/c^2$. Indeed $M_d\ge c$ by the central
limit theorem, and [projection duality](KYFAN.md#from-bounded-functions-to-gradient-eigenvalues)
gives $\|G-M_d F\|_2^2\le 2M_d(M_d-\mathbb E|F|)=o(1)$.
Apply $P$ and use (7). The subspace $S$ can be chosen from the top
eigenvectors of the gradient matrix.

## 6. A separate conditional test in all dimensions

For $0<t<1$ write $P_\rho$ for Mehler averaging at correlation $\rho$.
Then for every unit order-$d$ chaos one has
$$
 \mathbb E|F|\le
 \sqrt C\,\mathbb E\sqrt{P_{\sqrt{1-t}}(F^2)}
       + b\sqrt{\frac{1-t}{dt}} .                             \tag{9}
$$
Apply (1) with $D=dt$ to
$Y\mapsto F(\sqrt{1-t}\,X+\sqrt t\,Y)$ for fixed $X$, and average
over $X$. The first term is as displayed. The squared norms of the
$Y$-degree $j$ projections, averaged over $X$, are exactly
$\binom dj t^j(1-t)^{d-j}$. This follows by the Hermite generating
function on each coordinate and binomial convolution over the coordinates.
Distinct original multi-indices give disjoint joint Hermite supports.
Cauchy–Schwarz now bounds the error by $b$ times the binomial standard
deviation divided by $dt$.

For example, (9) is strict enough along any sequence with $dt\to\infty$
and $\limsup\mathbb E\sqrt{P_{\sqrt{1-t}}(F^2)}<c/\sqrt C$.
The test misses diffuse inputs with this last expectation near one.

### Why a bound for approximate eigenfunctions alone cannot be sharp

For $H_d(x)=\cos(\sqrt d\,x)$ on one standard Gaussian coordinate,
$(L+d)H_d=\sqrt d\,x\sin(\sqrt d\,x)$. Thus its relative error
$\|(L+d)H_d\|_2/(d\|H_d\|_2)$ tends to zero, while
$$
 \frac{\|H_d\|_1}{\|H_d\|_2}\longrightarrow\frac{2\sqrt2}{\pi}
 >\sqrt{2/\pi}.
$$
Indeed $\sqrt d\,X$ modulo $2\pi$ converges to the uniform law on the
circle by the Gaussian characteristic function on every integer
frequency and trigonometric approximation. This obstruction also holds
for polynomial inputs, by taking a sufficiently long Hermite truncation
in the graph norm for each $d$. Such functions need many orders.
The sharp problem for a single order still requires extra structure.
