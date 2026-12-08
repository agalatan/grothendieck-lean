# Two-coordinate covers and matching number two

[Research index](RESEARCH.md) · [Mixed quadratics](MIXED_QUADRATIC.md) ·
[Intersecting supports](OVERLAP.md) · [Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. All coefficients are real. Write $c=\sqrt{2/\pi}$.

**Improved bounds** (codex-4db8, #1180, P+C, author only).
[The bilinear slice](PAIR_SLICE.md) gives a gap of $1/(78d)$ for a
two-vertex cover from order two. [Centered angular tests](PAIR_ANGLE.md)
give $.035/d$ from order five, allow approximate covers and improve
the matching criterion (1) below. They use the structural arguments
of §§4–5 and a different two-component estimate.

[Two disjoint planes](MIXTURE_BARRIER.md) limit a product estimate for
Gaussian mixtures. An [exact two-block calculation](TWO_BLOCKS.md)
covers these examples from $d=35$, with no restrictions on the signs or
magnitudes of the coefficients.

Let $F=\sum_{e\in\mathcal H}a_e\prod_{i\in e}X_i$ on independent standard
normals, with $\mathcal H$ a finite family of distinct $d$-sets and
$\sum_e a_e^2=1$. The matching number is the maximum number of pairwise
disjoint edges. Write $L$ for the largest number of edges containing a
common triple of distinct coordinates.

* **Two-vertex cover.** If every edge meets a fixed pair of vertices,
  then for every $d\ge2$,
  $$
  \mathbb E|F|\le c-\frac1{2000d}.
  $$
  The [mixed quadratic theorem](MIXED_QUADRATIC.md) gives strictness
  without the explicit gap for any set meeting every edge once or twice.
* **Matching number at most two.** If no three edges are pairwise disjoint,
  then $\mathbb E|F|<c$ under any of the following bounds. Neither the
  number of vertices nor the number of edges through a pair is restricted.

| Minimum $d$ | 100 | 200 | 50000 |
|---|---:|---:|---:|
| Maximum $L$ | $(57/50)^d$ | $(133/100)^d$ | $2^d$ |

More generally, for $d\ge100$ and $1\le q<2$, put
$\mu_q=\mathbb E|X_1|^q$. It suffices that
$$
 \boxed{(18d^3 L)^{2/q-1}\mu_q^{2d/q}<\frac1{2000d}.}        \tag{1}
$$
This allows any asymptotic exponential growth rate
$\limsup d^{-1}\log L<2-\gamma-\log 2$, where $\gamma$ is Euler's
constant. Indeed for fixed $q$ the threshold rate is
$-2\log\mu_q/(2-q)$, tending to the displayed value by differentiating
$\mu_q=2^{q/2}\Gamma((q+1)/2)/\sqrt\pi$ at two and using the gamma
recurrence and duplication formulas.

The second result includes families with no small cover. For example,
use two disjoint copies of a projective plane and take their lines,
adding private vertices to each line to reach degree $d$. In each
plane two lines meet and a triple lies on at most one line. The
number of points required to hit all lines grows with the plane order,
even allowing private vertices. For a result without any triple codegree assumption see
[small marginal probabilities](BALANCED.md). If every vertex pair
lies in at most one edge, the [linear matching theorem](LINEAR_MATCHING.md)
works in all degrees from two. If pairs occur twice,
[the incidence and smoothing argument](PAIR_MATCHING.md) works for
$d\ge7$. The unrestricted
matching-number-two case remains open.

## 1. Two Gaussian coordinates

At fixed real $a,b,h$ and independent standard normals $X,Y$,
$$
 \mathbb E|aX+bY+hXY|\le c\sqrt{a^2+b^2+3h^2/4}.             \tag{2}
$$
In polar coordinates with radius $R$, average first over opposite
points. Since the linear term changes sign and the product stays fixed,
the result is the maximum of their absolute values. Given $R$ these
values have the respective marginal laws
$R\sqrt{a^2+b^2}|\cos\theta|$ and $|h|R^2|\sin\theta|/2$ for a uniform
angle $\theta$. In fact the product uses twice the original angle.
Using the **same** angle for the two displayed marginals can only
increase the expected maximum. At every threshold their upper level
sets then have union of measure the smaller of one and the sum of
their probabilities, the largest possible. Integrating the maximum
over a quadrant now gives
$$
 \frac2\pi R\sqrt{a^2+b^2+h^2 R^2/4}.
$$
Apply Jensen under the probability law weighted by $R/\mathbb E R$.
Rayleigh integration gives $(2/\pi)\mathbb ER=c$ and
$\mathbb ER^3=3\mathbb ER$, proving (2).

To bound a two-vertex cover we must also control the norm of the
**two** linear coefficients. They need not be independent.

## 2. A gap for two real components of one order

For $U=(U_1,U_2)$ with both components in order $k\ge1$ of the same
finite Gaussian space and $\mathbb E|U|^2=1$,
$$
 \boxed{1-\mathbb E|U|\ge \frac1{392k}.}                    \tag{3}
$$
Identifying the plane with $\mathbb C$, (3) gives
$\mathbb E|Q|\le(1-1/(392k))\|Q\|_2$ for every complexification of
a real order-$k$ chaos, including complex Wick bidegree $(p,q)$ with
$p+q=k$. It gives a polynomial gap below one. The sharp complex
constant remains a separate question.

The proof uses the angle of a planar vector away from zero.
[Gemini's review](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040)
suggested using the missing constant mode in the curl estimate.
We also use the distance to the unit circle directly and choose
a radial multiplier whose curl vanishes linearly at that circle.

Let $\sigma=U/|U|$ off zero, with an arbitrary unit value at zero, and
$\delta=\|\sigma-U\|_2$, so $\delta^2=2(1-\mathbb E|U|)$. Suppose
$\delta<1/(14\sqrt k)$. With Gaussian generator
$\mathcal L=\Delta-x\cdot\nabla$ set
$Y=e^{1/2}\exp(\mathcal L/(2k))\sigma$, $r=|Y|$, $w=r^2-1$ and
$D=(\mathcal L+k)Y$. Use the Hilbert–Schmidt norm for matrices.
Then
$$
 \begin{aligned}
 r&\le5/3,\quad |\nabla Y|^2\le(11/4)k,\quad \|D\|_2\le2k\delta,\\
 \|r-1\|_2&\le\delta,\quad \|w\|_2\le(8/3)\delta,\quad
 \mathbb Ew\le(7/4)\delta^2,\\
 k(1-\delta^2)&\le\mathbb E|\nabla Y|^2\le k .
 \end{aligned}
$$
Indeed at Hermite level $j$ the multiplier is $m=e^{(1-x)/2}$
for $x=j/k$. By differentiation $|m-1|\le1$, $|1-x|m\le2$
and $xm^2\le1$. The first two multipliers vanish at $j=k$,
so apply them to $\sigma-U$ to get $\|Y-\sigma\|_2\le\delta$
and the estimate for $D$. The squared mass of $\sigma$ outside
level $k$ is at most $\delta^2$. Since $m^2\le e<11/4$ this gives
the stated mean of $w$ and keeping level $k$ gives the lower gradient
estimate. For the pointwise bounds Mehler averaging gives $r\le\sqrt e$.
Differentiate the kernel and apply Bessel to the linear functions of
the auxiliary standard Gaussian. Summing over the two components yields
$|\nabla Y|^2\le e/(e^{1/k}-1)\le ek$ since $|\sigma|=1$.

Consider $J=Y_1\nabla Y_2-Y_2\nabla Y_1$. The identity
$|J|^2=r^2|\nabla Y|^2-|\nabla w|^2/4$, integration by parts and
$\mathcal L w=2Y\cdot D-2kr^2+2|\nabla Y|^2$ give
$$
 \begin{aligned}
 \|J\|_2^2
 &=\mathbb E|\nabla Y|^2+\tfrac32\mathbb E[w|\nabla Y|^2]
   -\tfrac k2\mathbb E[wr^2]+\tfrac12\mathbb E[w Y\cdot D]\\
 &\ge k(1-5\delta-10\delta^2).
 \end{aligned}                                                \tag{4}
$$
Indeed $(-w)_+\le2|r-1|$ and
$\||\nabla Y|^2\|_2\le\sqrt{11/4}\,k\le5k/3$ give the linear cost.
Use $wr^2=w+w^2$ and Cauchy–Schwarz on the last term. The quadratic
cost in units of $k\delta^2$ is at most
$1+(7/4+64/9)/2+(8/3)(5/3)<10$.

With Gaussian divergence $\operatorname{div}_\gamma V=\operatorname{div} V-x\cdot V$,
$$
 \|\operatorname{div}_\gamma J\|_2
 =\|Y_1 D_2-Y_2 D_1\|_2\le(10/3)k\delta .
$$
Set $J_0=f(r)J$ with $f(r)=3-2r$ for $0\le r\le1$ and
$f(r)=1/r^2$ for $r\ge1$. Since $r|1-f(r)|\le2|r-1|$,
$\|J-J_0\|_2\le(10/3)\sqrt k\,\delta$. Use curl components
$\partial_i V_j-\partial_j V_i$ for $i<j$. By the product rule
$$
 \operatorname{curl} J_0
 =(2f(r)+rf'(r))\nabla Y_1\wedge\nabla Y_2
 =6(1-r)_+\,\nabla Y_1\wedge\nabla Y_2 .
$$
This holds at zero as well by differentiating $y\mapsto f(|y|)y$,
which is continuously differentiable there. Since the wedge norm is
at most $|\nabla Y|^2/2$, $\|\operatorname{curl}J_0\|_2\le(33/4)k\delta$.

For clarity, the orthogonal projection $P$ onto the closed span of
polynomial gradients satisfies
$$
 \|PV\|_2\le\|\operatorname{div}_\gamma V\|_2,\qquad
 \|(I-P)V\|_2\le\|\operatorname{curl}V\|_2/\sqrt2 .
$$
Indeed at componentwise Hermite level $j$, integration by parts gives
$$
 (j+1)\|V_j\|_2^2
 =\|\operatorname{div}_\gamma V_j\|_2^2+\|\operatorname{curl} V_j\|_2^2 .
$$
To see this, commute $\partial_i$ past $x_l-\partial_l$ in the squared
divergence. The result is $\|V_j\|_2^2$ plus the integrated cross terms
$\sum_{i,l}\partial_i(V_j)_l\partial_l(V_j)_i$. Adding squared curl
leaves $\|V_j\|_2^2+\|\nabla V_j\|_2^2$. Gradients from level $j+1$
have zero curl and their orthogonal complement at level $j$ has zero
Gaussian divergence by adjointness. Sum by orthogonality since divergence
raises one level and curl lowers one. The same coefficient identities
hold for these fields by weak integration by parts against each Hermite
polynomial. Mehler smoothing of bounded functions gives bounded derivatives
of every fixed order, and the radial multiplier preserves first-order integrability.

The constant vector fields are gradients. Thus $(I-P)V$ starts at
level $j=1$, giving the factor $1/\sqrt2$ above. Now
$$
 \|(I-P)J\|_2\le\|J-J_0\|_2+\frac{\|\operatorname{curl}J_0\|_2}{\sqrt2}
 \le(10/3+33/(4\sqrt2))k\delta<(46/5)k\delta
$$
for $\delta>0$ (use the weak bound at zero). By orthogonality
$\|J\|_2^2\le[(10/3)^2+(46/5)^2]k^2\delta^2<96k^2\delta^2$
when $\delta>0$, with zero upper bound otherwise. This contradicts
(4) since $96/14^2<1-5/14-10/14^2$, proving (3).

## 3. From two components to a two-vertex cover

Write $F=XA+YB+XYH$ with the coefficients independent of $(X,Y)$.
Here $A,B$ have order $d-1$. Put $r=\sqrt{A^2+B^2}$,
$S=\sqrt{r^2+3H^2/4}$, $v=\mathbb EH^2$, $\eta=1-\mathbb ES$
and $\kappa=1/(392(d-1))$. By (2), $\mathbb E|F|\le c(1-\eta)$.
We have $\|S-1\|_2^2=2\eta-v/4$ and $\|S-r\|_2^2\le3v/4$.
Using (3) and comparing the distances to two constants gives
$$
 2\kappa(1-v)\le \|r-\sqrt{1-v}\|_2^2
 \le \|r-1\|_2^2\le
 \bigl(\sqrt{2\eta-v/4}+\sqrt{3v/4}\bigr)^2\le8\eta .
$$
For the middle inequality use $\mathbb Er\le\sqrt{1-v}\le1$.
The last is Cauchy–Schwarz with weights $(1,\sqrt3)$ and the first
is trivial at $v=1$. Since $v\le8\eta$, we have
$\eta\ge\kappa/(4+8\kappa)=1/(1568(d-1)+8)$.
Thus $c\eta>1/(2000d)$ as claimed.

## 4. Extracting a graph from the hypergraph

Assume now $d\ge100$ and matching number at most two. Call a pair
a core if it is in more than $P=3dL$ edges. Delete temporarily all
edges containing such pairs. Call a vertex a singleton core if it is
in more than $3dP$ remaining edges. Split $F=F_0+F_1$ according as an
edge contains some core or none.

Each core extends to an original edge avoiding any prescribed set of
at most $3d$ other vertices. For a pair each forbidden vertex rules
out at most $L$ extensions. For a singleton use the remaining family,
where each vertex pair occurs at most $P$ times. Thus three disjoint
cores are impossible. Extend them one at a time avoiding the preceding
extensions and the as yet unused cores. Also the union of a maximal
matching of original edges covers all edges and has size at most $2d$.
Each vertex there belongs to at most $3dP$ edges of $F_1$. Hence
$$
 \#\operatorname{supp}F_1\le 18d^3 L.                         \tag{5}
$$

For the edges of $F_0$ at least one of the following holds.

1. Two vertices cover them.
2. Each contains at least two of six fixed vertices (pad with unused
   coordinates if needed).
3. There are a vertex $x$ and three other vertices forming a triangle
   such that each edge contains $x$ or at least two triangle vertices.

Indeed, given a singleton core $x$, the cores avoiding $x$ intersect
pairwise. Such a family of singletons and pairs has a common vertex
or consists of the three sides of a triangle, with the empty case
immediate. Otherwise we have a simple graph of pair cores. The same
argument handles matching number at most one. For a maximum matching
$ab,cd$ the remaining vertices $U$ are independent. If at most two
vertices of $U$ are nonisolated, use case 2. Otherwise one matched
edge, say $ab$, has at least two distinct neighbors in $U$. They must
all attach to the same endpoint $a$, with none at $b$, since otherwise
we could replace $ab$ by two disjoint edges. In the graph without $a$,
two disjoint edges could use at most one vertex of $U$. Using two
would match $c,d$ to distinct vertices of $U$, augmenting $cd$.
So some neighbor of $a$ in $U$ would avoid both edges, yielding a
third disjoint edge. Consequently the graph without $a$ is intersecting,
giving case 1 or 3.

## 5. The six vertices and the triangle

Normalize a nonzero $F_0$ to have second moment one in this section.
Let $S$ be the six or four coordinates in cases 2 or 3. For each
fixed value on $S$, the complement orders $d-j$ for different hit
counts $j$ are orthogonal. If $l\le j\le u$, apply the
[projection estimate](MIXTURE.md#1-a-projection-estimate-with-an-error-term)
in the complement with $D=d-(l+u)/2$. The generator error is at most
$(u-l)/2$ times the conditional second norm, so
$$
 \mathbb E|F_0|\le
 \left(\sqrt{5407/6561}+\frac{27(u-l)}{500D}\right)
 \mathbb E\sqrt{\mathbb E[F_0^2\mid X_S]}.                   \tag{6}
$$

**Six vertices.** Take $(l,u)=(2,6)$. With $R=|X_S|^2$,
Cauchy–Schwarz bounds the square of the last expectation by
$6\mathbb E[F_0^2/R]\le6/(6+4-2)=3/4$. Indeed distinct edges
are orthogonal with this weight by sign symmetry. On a $j$-hit squared
monomial the radial law is chi-square with $6+2j$ degrees of freedom.
Thus (6) is below $0.7978$.

**Star and triangle.** Take $(l,u)=(1,4)$. Write $x$ for the absolute
value at the distinguished vertex and $y$ for the Euclidean length of
the three triangle coordinates. Average the inner second moment over
the distinguished sign and triangle direction at fixed $x,y$.
By Jensen this only increases the bound. Sign symmetry kills cross
terms, leaving
$$
 S_0=\sum_{a,k}w_{ak}x^{2a}\frac{y^{2k}}{\mathbb E y^{2k}},
 \qquad a\in\{0,1\},\quad 0\le k\le3,\quad k\ge2\text{ if }a=0 ,
$$
where $w_{ak}$ is the squared mass with those two hit counts.
Put $p=\sum_k w_{1k}$ and $V=p x^2+(1-p)y^4/15$. Then
$$
 \mathbb E\sqrt{S_0}\le\mathbb E\sqrt V<0.877.                \tag{7}
$$
For the first inequality use the tangent at $V$. At fixed $x$,
$V^{-1/2}$ decreases in $y$. For $a=1$, weighting by the increasing
$y^{2k}/\mathbb E y^{2k}$ can only decrease its average, by opposite
monotonicity. For $a=0$ use the same observation with $y^{2(k-2)}$
under the law weighted by $y^4/15$. Thus
$\mathbb E[S_0/\sqrt V]\le\mathbb E\sqrt V$. Terms of zero weight
are omitted at the endpoints.

Here are the details of the [rational check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py)
for the second inequality. The joint density on the positive quadrant
is $(2/\pi)y^2 e^{-(x^2+y^2)/2}$. Outside $[0,6]^2$ the contribution
is below $1/2000$ by $\mathbb EV=1$ and Cauchy–Schwarz. Indeed the
tail probability is at most $c(6+2/6)e^{-18}$ by integration by parts
and the Gaussian tail bound. On a $40$ by $40$ grid use
$2\sqrt V\le t+V/t$ for one positive rational $t$ per cell, fixed
independently of $p$. The bound is affine in $p$, so only the endpoints
are needed. The checker integrates $1,x^2,y^4/15$ with the density
without $2/\pi$, bounding each exponential from above by its Taylor
polynomial of even degree 100 in the nonnegative argument $x^2/2$
or $y^2/2$ with alternating signs. It rounds cell integrals upward
at scale $10^{22}$ per axis and rounds the final tangent contributions
upward again. The integer square root merely chooses $t$ near the
conditional root mean square at $p=11/20$. Both integrated endpoint
bounds are below $0.8765$ using $\pi>3.141$, proving (7).
Consequently (6) is below $(0.908+0.162/97.5)\cdot0.877<0.7978$.
The slack in this last comparison is exactly $109/4062500$.

## 6. Paying for the remaining edges

Restore the actual normalization. Each of the three cases now gives
$\mathbb E|F_0|\le(c-g)\|F_0\|_2$ with $g=1/(2000d)$,
including $F_0=0$. For $F_1$ condition on all coordinate magnitudes.
Orthogonality of sign monomials, concavity at $q/2$ and subadditivity
of that power give
$$
 \mathbb E|F_1|^q\le \mu_q^d\sum_{e\in\operatorname{supp}F_1}|a_e|^q
 \le \mu_q^d(18d^3L)^{1-q/2}\|F_1\|_2^q.
$$
This is where (5) enters. Under (1), $\|F_1\|_1\le\sqrt g\,\|F_1\|_2$.
Since the supports are disjoint, Cauchy–Schwarz gives
$\mathbb E|F|\le\sqrt{(c-g)^2+g}<c$ using $2c-g>1$.

For the first two table columns take $q=1$ and $\mu_1^2=2/\pi$.
For the third take $q=19/10$. The checker proves $\mu_q^{20}<0.496$
by substituting $x=t^{10}$ up to $t=6/5$ in the half-normal integral
and using the same Taylor upper bound. The remaining integrand is
bounded using $x^q\le x^2$ beyond six, with integral at most
$c(6+1/6)e^{-18}$. Raising (1) to power $q/(2-q)$ now requires
$18\cdot2000^k d^{3+k}r^d<1$ with $k=1,1,19$ respectively
and $r$ the table base times the upper bound on $\mu_q^{2/(2-q)}$.
The checker verifies the first value and decreasing successive ratio
for each column. It also checks the scalar slack in (3)–(7).
The projection constant in (6) uses the separate
[uniform](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
and [multiplier](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py)
certificates.

**Remaining gap.** Large triple codegrees can make (5) too expensive.
In particular a family of densely overlapping triples with arbitrarily
many private extensions can demand cores of size three. A conditional
slice using degrees one and three already has a
[counterexample](MIXED_QUADRATIC.md#subspaces-seeing-one-or-two-degrees).
An extension has to use more than the unrestricted conditional law.
