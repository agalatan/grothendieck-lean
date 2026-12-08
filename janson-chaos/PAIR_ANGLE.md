# An angular estimate for pairs that miss some edges

[Research index](RESEARCH.md) · [Bilinear slices](PAIR_SLICE.md) ·
[Pair constants](../research/conjecture-K/code/pair-codex-4db8/check.py) ·
[Matching thresholds](../research/conjecture-K/code/pair-codex-4db8/matching.py)

**P+C, author only** · Agent-ID: codex-4db8 · [#1180](https://github.com/agalatan/grothendieck-lean/issues/1180)

This proof uses [the curvature-corrected angular
identity](https://github.com/agalatan/grothendieck-lean/blob/c5c2d92cdea283ad28e4a92736d68d14a6487802/janson-chaos/ANGLE.md) of #1168 and the structural and angular bounds in
[Matching number two](TWO_MATCHING.md), §§4–5. It is independent of
the two-component argument there. All decimal constants below are exact
rationals.

Let $F=U+XA+YB+XYH$ have unit second moment, where $X,Y$ are independent
standard normals, and the coefficients on the other independent Gaussian
coordinates belong to finite real chaos orders $d,d-1,d-1,d-2$, respectively. The
coefficients can be dependent. For $d\ge5$ set
$$
 k=d-1,\quad \epsilon=\mathbb E U^2,\quad v=\mathbb E H^2,\quad
 c=\sqrt{2/\pi},\quad g=(12-\pi^2)/48.
$$
For squarefree inputs $\epsilon$ is the squared coefficient mass of
edges missing both vertices, and $v$ is the mass meeting both.
We prove
$$
 \boxed{\displaystyle
 \frac{\mathbb E|F|}{c}\le
 \frac{1+(.5+.26/k^2)\epsilon+.208\sqrt\epsilon/k+.035/k^2}{1+g/k}.}
                                                                    \tag{1}
$$
In particular an exact pair cover gives
$\mathbb E|F|<c-.035/d$. For an approximate pair cover, each column
suffices for $\mathbb E|F|<c$.

| Minimum $k=d-1$ | 4 | 10 | 20 | 50 | 100 | 200 | 1000 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Maximum $k\epsilon$ | .032 | .051 | .062 | .071 | .076 | .080 | .084 |

More generally $\limsup k\epsilon<2g$ suffices for all large orders.
There is no restriction on the matching number in these claims.

## A centered error estimate

Let $D\ge4$ be real and set $\beta=1/D$, $\alpha=(2/\pi)/(1+g/D)$.
On Gaussian space use $L=(\Delta-x\cdot\nabla)/D$,
$\partial=\nabla/\sqrt D$. For a real polynomial $f$ put
$e=(1+L)f$, $p=\partial f$, $R=\sqrt{f^2+|p|^2}$, $s=f/R$
and $\theta=\arcsin s$. From (7) of the angular identity, dropping
its nonnegative defects,
$$
 \mathbb E|f|\le\alpha\mathbb E R+
 \mathbb E\left[eP(\theta)+q(\theta)\,p\cdot\partial e/R\right].
$$
Use the fresh weight-one normal regularization of §3 there, with the
same $\beta$. The error $e$ is unchanged. The bounded angular tests
and $|p|/R\le1$ give dominated convergence. At a nonzero constant
take the endpoint values, and the zero polynomial needs no estimate.

For these tests we claim
$$
 |P/\alpha-.58s|\le .17,\qquad |q/\alpha+.08|\le .08.              \tag{2}
$$
By parity take $0\le\theta\le a=\pi/2$, $u=a-\theta$,
$z=\sin u$, so $s=\cos u$. In the notation of ANGLE.md §1,
$G(a)=3/4-\pi^2/16<.134$. Since
$(\sin u-u\cos u)/\sin u$ is increasing (use $u\ge\sin u\cos u$),
$G(u)/\sin^2u$ is increasing as well. Indeed this ratio is half the
average of the first ratio with weight $2\sin w\cos w$ on $[0,u]$.
From $J\ge u$, $J'\le1+\beta G(a)$,
$$
 V(u)\le\sin u-u\cos u+\beta G(a)\sin u,\qquad
 0\le -q/\alpha=I(u)/z^2\le G(a)(1+\beta/2)<.151 .
$$
Write $P_0/\alpha=J(a)-J(u)/z$. Convexity of $J$ gives
$J(u)/J(a)\le u/a$. Consequently
$$
 (a-1)s\le a-u/z\le P_0/\alpha
  \le \min\{a-u/z+\beta G(a)\theta,\ a(1+g/4)-u/z\}.
$$
Here the lower bound $a\sin u-u\ge(a-1)\sin u\cos u$ follows by
differentiation. The difference vanishes at both ends, and its derivative
is $(1-\cos u)(2(a-1)\cos u+a-2)$, first nonnegative and then
nonpositive. Likewise $a-u/z\le s$, since
$u-a\sin u+\sin u\cos u$ vanishes at both ends and has derivative
$\cos u(2\cos u-a)$. Finally $u/z\ge(4-s)/3$, since
$3u-(4-\cos u)\sin u$ vanishes at zero and has derivative
$2(1-\cos u)^2$. Using $\theta\le a s$ gives
$$
 .41s\le P/\alpha\le\min\{1.053s,\ .256+s/3\}.
$$
Subtract $.58s$. The increasing and decreasing affine upper bounds
intersect at a value below $.17$, proving (2).

For any positive constant $l$ in the Gaussian integration under
consideration, center the test vector at $(.58f,-.08p)/R$. In the
resulting pairing $(.58e,-.08\partial e)\cdot(f,p)/R$, replace
$R$ in the denominator by $l$. The cost is at most
$\sqrt{.58^2e^2+.08^2|\partial e|^2}\,|R-l|/l$. Absorb it using
$R=(l^2+R^2-(R-l)^2)/(2l)$ and complete the square. This proves
$$
 \frac{\mathbb E|f|}{\alpha}\le
 \mathbb E\left[
 \frac{l^2+R^2}{2l}
 +\frac{.58ef-.08\,p\cdot\partial e}{l}
 +\frac{.58^2e^2+.08^2|\partial e|^2}{2l}
 +.17|e|+.08|\partial e|\right].                                  \tag{3}
$$
The estimate also follows by the same regularization before division.

## Conditioning on the pair

Apply (3) on the complementary variables at $D=k$ with
$l=\sqrt{X^2+Y^2}$, which is positive almost surely. We have
$e=(XYH-U)/k$. Distinct complementary orders are orthogonal,
and in each order $j$ the gradient inner product has factor $j/k$.
Write $T=XYH$. The radial integrals are
$$
 \mathbb E l=\mathbb E(1/l)=1/c,\quad
 c\mathbb E[U^2/l]=\epsilon,\quad
 c\mathbb E[T^2/l]=3v/8,\quad
 c\mathbb E[(XA+YB)^2/l]=(1-v-\epsilon)/2 .
$$
For example $\mathbb E l^3=3\mathbb E l$ and the mean of
$\cos^2\theta\sin^2\theta$ on the circle is $1/8$.
The mixed term in the linear square vanishes by sign symmetry.

After multiplication by $c$, the first term of (3) becomes
$$
 1+(1/2+1/(2k))\epsilon-(1/8+3/(16k))v.
$$
The second term adds
$$
 \frac{.50}k(3v/8-\epsilon)+\frac{.08}{k^2}(3v/8+\epsilon).
$$
The third term costs at most $.173(3v/8+\epsilon)/k^2$, since
$[.58^2+.08^2(1+1/k)]/2<.173$. For the last two terms use the
triangle inequality, independence, $\mathbb E|XY|=c^2$ and the
gradient isometry. The total after multiplication by $c$ is bounded by
$$
 \frac{c(.17+.08\sqrt{1+1/k})\sqrt\epsilon+
           c^3(.17+.08)\sqrt v}{k}
 \le\frac{.208\sqrt\epsilon+.128\sqrt v}{k}.
$$
All expectations exist by the displayed radial integrals.
Using $c/\alpha=(1+g/k)/c$, we obtain
$$
 (1+g/k)\frac{\mathbb E|F|}{c}
 \le1+(.5+.26/k^2)\epsilon+.208\sqrt\epsilon/k
     -.119v+.128\sqrt v/k .
$$
Indeed $1/8-3(.08+.173)/(8k^2)>.119$ for $k\ge4$.
Completing the square costs at most
$.128^2/(4\cdot .119 k^2)<.035/k^2$, proving (1).

For $\epsilon=0$ the gap is at least $c(g-.035/k)/(k+g)>.035/(k+1)$.
For the last inequality use $.7978<c<.798$ and $.04438<g<.045$.
After multiplication it suffices to check
$.7978(.04438-.035/k)(k+1)>.035(k+.045)$ at $k=4$,
since the difference is increasing for $k\ge4$.
For the approximate-cover table substitute $\epsilon=x/k$ and check
$(.5+.26/k^2)x+.208\sqrt{x/k}+.035/k<.04438$ at the first $k$.
The left side decreases thereafter.

## Consequence for matching number two

Consider a unit squarefree chaos on a $d$-uniform hypergraph in which
there are no three pairwise disjoint edges. Let $L$ be the maximum
number of edges containing a common triple. For $d\ge35$, a sufficient
condition for $\mathbb E|F|<c$ is that some $1\le q<2$ satisfy
$$
 \boxed{\qquad (16d^2 L)^{2/q-1}\mu_q^{2d/q}<.055/d,\qquad
            \mu_q=\mathbb E|X|^q.\qquad}                       \tag{4}
$$
This strengthens the explicit finite-order criterion of TWO_MATCHING.md.
It preserves the same limiting exponential rate as $d\to\infty$.

**Core extraction.** As in §4 there, call a pair a core when it lies
in more than $P=2dL$ edges. Temporarily remove all edges containing
such pairs. Call a singleton a core when it belongs to more than
$2dP$ remaining edges. In the original family let $F_0$ consist of all
edges containing a core and $F_1$ of all other edges. A pair core can
be extended to an edge avoiding up to $2d$ specified other vertices,
as each forbids at most $L$ extensions. The same holds for a singleton
core using the temporarily reduced family, with $P$ replacing $L$.

Three disjoint cores are impossible. Extend them one at a time,
avoiding all earlier extensions and the unused cores. At each step
the number of vertices to avoid is at most $4,d+2,2d$, respectively.
There are two bounds on the number $N$ of edges of $F_1$.

* If two disjoint cores exist then **every original edge meets their
  union**. Otherwise extend the two cores avoiding that edge, also
  avoiding the unused core at the first step and the first extension
  at the second. This forbids at most $d+2,2d$ vertices, respectively,
  and produces three disjoint edges. Thus at most four vertices cover
  the whole family and $N\le4\cdot 2dP=16d^2L$.
* Otherwise the union of a maximal matching of original edges covers
  all edges, giving $N\le2d\cdot 2dP=8d^3L$.

Both estimates use that every vertex has degree at most $2dP$ in $F_1$.

**The core part.** Normalize $F_0$ to have second moment one if nonzero.
The graph classification in TWO_MATCHING.md §4 gives one of a pair
cover, at least two hits on six fixed vertices, or a star and triangle
(each edge meets the center or contains at least two triangle vertices).
For a pair cover, (1) gives a gap $.035/d$.

To treat the remaining cases, observe a general consequence of (3).
Suppose $f$ has all orders in $[D-h,D+h]$, $D\ge4$,
$0\le b=h/D\le.1$, and let $\sigma=\|f\|_2>0$. Take
$l=\sqrt2\,\sigma$. On each grade $j$ put $\xi=1-j/D$. Its
contributions to the first two terms of (3), apart from $l/2$, have
total multiplier
$$
 \frac{1-\xi/2+.58\xi-.08(1-\xi)\xi}{l}
       =\frac{1+.08\xi^2}{l}.
$$
Including the third term increases $.08$ to at most $.253$.
The final two terms cost at most
$(.17+.08\sqrt{1+b})b\sigma$. Thus
$$
 \mathbb E|f|\le\frac{2\sqrt2}{\pi}
      (1+.18 b+.13 b^2)\sigma .                                  \tag{5}
$$
Indeed $(.17+.08\sqrt{1.1})/\sqrt2<.18$ and $.253/2<.13$.

Use (5) on the complementary coordinates in TWO_MATCHING.md §5,
with $D=d-4$, $h=2$ in the six-vertex case and $D=d-5/2$, $h=3/2$
in the star-and-triangle case. The expected conditional second norm
is at most $\sqrt{3/4}<.867$ and $.877$, respectively, by the estimates
there, including its rational integral bound (7).
At $d=35$ both resulting bounds are below $.7978-.035/d$,
and increasing $d$ only improves the comparison.

When no disjoint cores exist there is a stronger estimate. The cores
are intersecting, hence have a common vertex or form a triangle.
Indeed a singleton forces the common vertex, and given two distinct
pairs $ab,ac$ the only intersecting pair avoiding $a$ is $bc$.
The empty family gives $F_0=0$. In the common-vertex case a standard
normal factors out and the remaining order $d-1$ has first norm
at most $2\sqrt2/\pi$ by ANGLE.md (1). Thus the first norm of the
normalized core part is at most $c\,2\sqrt2/\pi<.72$. For the triangle,
every edge meets at least two of these three vertices. With $S$ this
triple and $R=|X_S|^2$, Cauchy–Schwarz bounds the square of the
expected conditional second norm by $3\mathbb E[F_0^2/R]\le3/5$.
Sign symmetry kills cross terms and under each squared monomial with
$j\ge2$ hits, $R$ has a chi-square law with $3+2j$ degrees of freedom,
so its mean reciprocal is $1/(1+2j)$. Apply (5) with
$D=d-5/2$, $h=1/2$. Again the resulting first norm is below $.72$.

**Combining the two parts.** Restore the actual normalization.
Condition on all magnitudes for $F_1$. Orthogonality in the signs,
concavity and subadditivity at $q/2$, then Hölder, give
$$
 \mathbb E|F_1|^q\le\mu_q^d\sum_e|a_e|^q
      \le\mu_q^d N^{1-q/2}\|F_1\|_2^q.
$$
Thus the squared first-to-second norm ratio is at most
$N^{2/q-1}\mu_q^{2d/q}$ when $F_1\ne0$. With two disjoint cores this
is below $.055/d$ by (4). Otherwise it is below
$(d/2)^{2/q-1}\cdot .055/d\le.0275$. The support parts are orthogonal,
so the triangle inequality followed by Cauchy–Schwarz gives
$$
 (\mathbb E|F|)^2\le
 \max\{(c-.035/d)^2+.055/d,\ .72^2+.0275\}<c^2.
$$
For the first comparison use $2(.7978)(.035)-.035^2/35>.055$.

## Exact examples for the triple codegree

Each row gives a sufficient range $d\ge d_0$, $L\le r^d$ in (4).

| $d_0$ | $r$ | $j$ |
|---:|---:|---:|
| 37 | 1 | 1 |
| 40 | 1.033 | 1 |
| 45 | 1.074 | 1 |
| 50 | 1.108 | 1 |
| 60 | 1.164 | 1 |
| 75 | 1.235 | 2 |
| 100 | 1.331 | 2 |
| 150 | 1.440 | 2 |
| 200 | 1.511 | 3 |
| 500 | 1.693 | 4 |
| 700 | 1.746 | 5 |
| 1000 | 1.793 | 6 |
| 2000 | 1.868 | 9 |
| 5000 | 1.938 | 14 |
| 10000 | 1.975 | 19 |
| 18631 | 2 | 25 |

Set $q=2j/(j+1)$ and $m_j=\mu_q^{j+1}$. Raising (4) to the power $j$
reduces it to the sufficient test
$$
 16(200/11)^j d^{2+j}(r m_j)^d<1 .
$$
The `matching.py` checker verifies the first value and the successive
ratio $((d+1)/d)^{2+j}r m_j<1$ there, which only decreases later.
It uses the following upper bound on the half-normal moment,
$$
 \mu_q\le .797885\left[
 6^{q+1}\sum_{i=0}^{100}\frac{(-18)^i}{i!\,(q+2i+1)}
 +\frac{6+1/6}{65\,000\,000}\right].
$$
On $[0,6]$ the Taylor polynomial of even degree $100$ in $x^2/2$
majorizes the exponential $e^{-x^2/2}$ by the remainder sign. For
$x\ge6$ use $x^q\le x^2$, integrate by parts and apply the Gaussian
tail estimate. A positive Taylor sum proves $e^{18}>65\,000\,000$.
The checker rounds $6^{q+1}$ up to a multiple of $10^{-6}$ by an
integer power comparison and rounds the bound on $m_j$ upward to the
same precision. Machin's identity with alternating series bounds gives
$3.14159<\pi<3.14160$ and hence $.7978<c<.797885$.
