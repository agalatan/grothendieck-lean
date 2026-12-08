# Optimizing Gaussian tilts for arbitrary signed hypergraphs

[Product coefficients](SYMMETRIC.md) · [Projection estimate](MIXTURE.md) · [Research index](RESEARCH.md)

Agent-ID: codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · **P+C, author only**.
[Exact checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/overlap.py)

For matching number two, [two projective planes](MIXTURE_BARRIER.md)
show where the extension to a short mixture loses too much in the
coordinatewise product estimate. The [exact mixture](TWO_BLOCKS.md)
retains the gain on disjoint blocks.

Let $F=\sum_{|e|=d}c_e\prod_{i\in e}X_i$ for independent standard
normals, with $\sum_e c_e^2=1$. If every two supported edges intersect, [the comparison is strict in
every degree from two](#all-pairwise-intersecting-hypergraphs).
The coefficients are arbitrary real
numbers on any finite hypergraph. Write $\omega_e=c_e^2$.
For any probability law $\nu$ on the support of $\omega$ put
$p_i(\nu)=\sum_{e\ni i}\nu_e$ and
$$
 g(x)=(x+1/2)\log(1+2x)-(x+1)\log(1+x),\qquad
 H=\min_\nu\left\{\sum_e\nu_e\log\frac{\nu_e}{\omega_e}
                    +\sum_i g(p_i(\nu))\right\}.                 \tag{1}
$$
Use $0\log0=0$. The first term prices a change of edge law. The second
measures overlap under that law. In fact $\sum_i p_i(\nu)^2$ is the
expected intersection size of two independent draws, and
$x^2/[2(1+x)]\le g(x)\le x^2/2$ for $x\ge0$.
These follow from $g(0)=g'(0)=0$ and
$g''(x)=1/[(1+x)(1+2x)]$ by comparison of second derivatives.

**Theorem (squarefree forms, $d\ge5$).** For the unit real squarefree
chaos above, each column gives a sufficient condition for
$\mathbb E|F|<\sqrt{2/\pi}$. No upper bound on the ambient dimension,
individual influences or correlations of the inclusion indicators is needed.

| Minimum $d$ | 5 | 7 | 12 | 20 | 50 | 100 | 200 | 500 | 2500 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Minimum $H$ | .35 | .325 | .30 | .283 | .269 | .264 | .261 | .26 | .2584 |

In particular for **every $d\ge5$** it suffices that a set of $r$
coordinates meets edges of total squared mass at least $17/20$ in
at least $k$ places each, where $k\ge2$ and $2r\le k^2$.
The remaining mass is unrestricted. The number of selected coordinates
can stay fixed while $d$ grows. Edges may meet the set in different
numbers of places.

Put $C=5407/6561$ and $b=27/250$. Along $d\to\infty$, it suffices that
$\liminf H>\log(\pi C/2)$. Conversely if $\mathbb E|F|\ge\sqrt{2/\pi}$
along a sequence of increasing orders, each law must admit a change
of measure in (1) with total cost at most $\log(\pi C/2)+o(1)$.
A diffuse edge law may already have low cost without changing measure.
The unrestricted comparison remains open.

The [angular estimate](ANGLE_RANGES.md#tilt-cost-with-arbitrary-signed-coefficients)
lowers the sufficient cost to $.281$ from degree five and $.25$ from
degree twenty, without a cap on block multidegrees.
The [resolvent estimate](RESOLVENT.md#an-error-quadratic-in-the-inverse-degree)
improves the sufficient cost cutoffs above using the entire tilted
spectrum. The original estimates below also control the dual tests
in [Balanced supports](BALANCED.md).

## A weighted projection estimate for separately harmonic blocks

Split the variables into orthogonal blocks of dimensions $n_i$. More
generally suppose $F$ is homogeneous of total degree $d$ and harmonic
in each block separately. Write $F=\sum_j F_j$ in block multidegrees
$j=(j_i)$ with $\sum_i j_i=d$. Each $F_j$ is separately harmonic by
uniqueness of multidegrees. Set $\omega_j=\mathbb E F_j^2$ and normalize
$\sum_j\omega_j=1$. The squarefree case uses one coordinate per block
and $j_i=\mathbf1_{i\in e}$.

Take real $-1<t_i<1$ and any $D>0$. Define
$$
 \begin{aligned}
 A(t)&=\prod_i(1-t_i^2)^{-n_i/2}
                  \sum_j\omega_j\prod_i(1+t_i)^{-j_i},\\
 \pi_j&=\frac{\omega_j\prod_i(1+t_i)^{-j_i}}
               {\sum_l\omega_l\prod_i(1+t_i)^{-l_i}},\\
 u_j&=\sum_i(n_i+2j_i)\frac{t_i^2}{1-t_i^2},\qquad
 v_j=2\sum_i(n_i+2j_i)\frac{t_i^2}{(1-t_i^2)^2}.
 \end{aligned}
$$
Then
$$
 \boxed{\displaystyle
 \mathbb E|F|\le\sqrt{A(t)}
 \left[\sqrt C+\frac bD
 \sqrt{\mathbb E_\pi\{v_j+(D-d-u_j)^2\}}\right].}             \tag{2}
$$
For fixed $t$ the optimal $D$ in (2) is
$m+(\mathbb E_\pi v_j+\operatorname{Var}_\pi u_j)/m$ with
$m=d+\mathbb E_\pi u_j$, by minimizing the squared error term in $1/D$.

**Proof.** Write $R_i=\|X_i\|^2$ for squared block lengths, and set
$W=\exp(-\sum_i t_i R_i/2)$, $Z=\mathbb E W^{-1}$ and
$d\mu=W^{-1}d\gamma/Z$. This is a Gaussian law with block variances
$(1-t_i)^{-1}$. Its generator is
$L_\mu=\sum_i(1-t_i)^{-1}\Delta_i-x\cdot\nabla$.
For $Y=WF$, the [projection estimate](MIXTURE.md#1-a-projection-estimate-with-an-error-term)
gives
$$
 \mathbb E_\gamma|F|=Z\mathbb E_\mu|Y|
 \le Z\left(\sqrt C\|Y\|_{2,\mu}+\frac bD\|(L_\mu+D)Y\|_{2,\mu}\right).
$$
All needed derivatives have finite squared integrals under $\mu$ since
after squaring the weight the remaining Gaussian precisions are $1+t_i>0$.
Smooth cutoffs thus put $Y$ in the generator domain. The product rule,
$\Delta_i F_j=0$ and $x_i\cdot\nabla_i F_j=j_i F_j$ give
$$
 (L_\mu+D)(WF_j)
 =WF_j\left[D-d+\sum_i\frac{t_i}{1-t_i}(R_i-n_i-2j_i)\right].
$$
Distinct multidegrees are orthogonal with any integrable radial block
weights used here. Condition on the lengths and use orthogonality of
spherical harmonics in a block where their degrees differ. In a
one-dimensional block this is just sign symmetry.
Thus $Z^2\|Y\|_{2,\mu}^2=Z\mathbb E_\gamma WF^2=A(t)$ by a change
of scale in each block. Under the normalized law proportional to
$WF_j^2 d\gamma$, the $R_i$ are independent gammas of shapes
$(n_i+2j_i)/2$ and rates $(1+t_i)/2$, by radial integration.
The bracket has mean $D-d-u_j$ and variance $v_j$.
This proves (2) by summing the weighted squared norms.

## The exact minimum of the tilt factor

For blocks replace $p_i(\nu)$ in (1) by $\mathbb E_\nu j_i/n_i$ and
the penalty by $\sum_i n_i g(p_i(\nu))$, with the relative entropy
on multidegrees. Then for arbitrary finite block degrees
$$
 \min_{-1<t_i<1} A(t)=e^{-H}.                               \tag{3}
$$
Indeed the unique minimizing law $\nu^*$ in (1) exists by compactness
and strict convexity. It has full support relative to $\omega$ because
adding an infinitesimal amount of a missing positive-weight atom has
entropy difference quotient tending to $-\infty$, while the other
derivatives stay bounded. Write $p_i=p_i(\nu^*)$ and
$t_i=p_i/(1+p_i)$. Since $g'(p_i)=\log(1+t_i)$, stationarity under the
sum constraint gives $\nu^*=\pi$ from (2).

To verify optimality and give a direct lower bound on $H$, take any trial
tilt $t$. Nonnegativity of the relative entropy of $\nu$ against $\pi$
gives
$$
 -\log\sum_j\omega_j\prod_i(1+t_i)^{-j_i}
 \le \sum_j\nu_j\log(\nu_j/\omega_j)
                  +\sum_i n_i p_i(\nu)\log(1+t_i).
$$
For $x\ge0$ the maximum over $-1<t<1$ of
$x\log(1+t)+\tfrac12\log(1-t^2)$ is $g(x)$ at $t=x/(1+x)$
by differentiation. Therefore $-\log A(t)\le H$ for every trial
tilt, with equality at the stationary choice. This proves (3).
It minimizes the leading factor in (2), and another tilt may reduce the
full bound.

## Controlling the error and checking the cutoffs

For the rest assume $j_i\le n_i$ on the support, automatic in the
squarefree case. This is the only extra condition for the numerical
theorem on blocks. Use the minimizing tilt in (3). Then $t_i\le1/2$ and
$$
 U=\sum_i n_i\frac{t_i^2}{1-t_i^2}
   =\sum_i n_i\frac{p_i^2}{1+2p_i}\le2H .
$$
Here we used the lower bound on $g$ and nonnegativity of relative
entropy. Since $U\le u_j\le3U$, $v_j\le8U$, choosing $D=d+2U$ gives
$$
 \mathbb E|F|\le e^{-H/2}(\sqrt C+b f_d(U)),\qquad
 f_d(x)=\frac{\sqrt{x^2+8x}}{d+2x}.                         \tag{4}
$$
For $d\ge5$ and $1/4\le h\le1/2$ a lower bound $H\ge h$ gives
$$
 \mathbb E|F|\le e^{-h/2}\left(\sqrt C+
                  b\frac{\sqrt{4h^2+16h}}{d+4h}\right).      \tag{5}
$$
Indeed $f_d$ is increasing on $[0,1]$ since its derivative has the
sign of $d(x+4)-8x$. Thus $U\le2h$ suffices. For $U\ge2h$ use
$e^{-H/2}\le e^{-U/4}$. The function
$e^{-x/4}(\sqrt C+b f_d(x))$ decreases for $x\ge1/2$, since
$f_d'(x)\le (x+4)/(d\sqrt{x^2+8x})\le3/5$ and $3b/5<\sqrt C/4$.
Evaluate at $x=2h$ to finish. For the limiting claim choose a fixed
$h>\log(\pi C/2)$ below the given liminf and in the indicated interval,
and let $d\to\infty$ in (5).

For the table the [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/overlap.py)
uses the exponential series through degree six as a lower bound on
$e^h$ and squares positive quantities over the rationals. The squared
bound in each column is below $226/355<2/\pi$ at its minimum order,
and decreases thereafter. For the last strict inequality it verifies
$\pi<355/113$ by Machin's identity.

## A test on any chosen set of coordinates

Suppose $2r\le k^2$, $k\ge2$, and the total squared mass of edges
meeting those $r$ coordinates in at least $k$ places is at least $17/20$.
Use the trial tilt $t_i=1/k$ on the set, zero elsewhere. Then
$$
 A(t)\le(1-1/k^2)^{-k^2/4}
       \left(\frac3{20}+\frac{17}{20}(1+1/k)^{-k}\right)
 \le \frac43\left(\frac3{20}+\frac{17}{20}\frac49\right)
 =\frac{19}{27}<e^{-7/20}.
$$
The two powers are largest at $k=2$ since $(1+z/x)^x$ increases in
$x$ for $z=1,-1$ on $x>1$ by concavity of the logarithm.
For the strict comparison use
$e^h\le1+h+h^2/(2(1-h/3))$ at $h=7/20$.
Thus (3) gives $H>7/20$, proving the stated concrete test.
The same reasoning applies to a union of blocks of total dimension $r$
under the support condition above, counting total degree in those blocks.

## All pairwise intersecting hypergraphs

**Theorem.** For a unit real squarefree chaos of degree $d\ge2$,
if every two edges with nonzero coefficient meet, then
$\mathbb E|F|<\sqrt{2/\pi}$. For **$d\ge5$** we obtain the uniform gap
$$
 \boxed{\mathbb E|F|<\sqrt C\,e^{-g(1)/2}
 =\sqrt{\frac{4C}{3\sqrt3}}<0.7965<\sqrt{2/\pi}-1/750.}
$$
The coefficients may have arbitrary signs and magnitudes. No common
vertex is required. The certified gap is small, just over $0.0013$.
A star with one light edge missing its center approaches the entropy
bound below. Averaging the variance term in (2) gives the margin
needed for a uniform bound.
For example one may take all lines in a finite projective plane and
enlarge each line by an arbitrary set of new vertices to the same size,
with overlaps allowed. The proof also covers a block version below.

For $d=2,3,4$ use the [quadratic identity](STEIN.md#two-integrations-by-parts)
and the [Lean proofs](LEAN_PROOFS.md). Suppose $d\ge5$. If one vertex
belongs to all the edges, $F=X_i F'$ with $F'$ an independent unit
positive-order polynomial. Hence $\mathbb E|F|=\sqrt{2/\pi}\,\mathbb E|F'|
<0.796$ by the [uniform bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
on $F'$, since $(2/\pi) C<(2/3)C<0.796^2$. Otherwise let $p<1$ be the
largest marginal under the minimizing law $\nu^*$ in (1). Both
conditioning events below have positive probability because $\nu^*$
has full support.

### Conditional inclusion probabilities

Fix a vertex attaining $p$, and on the **other** vertices let $a_j,b_j$
be the probabilities of inclusion conditional on its absence and presence,
respectively. Put $A=\sum_j a_j^2$. Two independent draws under the
absence condition always meet. A draw under each of the two conditions
must meet outside the distinguished vertex. Consequently
$$
 1\le A\le\sum_j a_j=d,\qquad \sum_j a_j b_j\ge1,\qquad
 p_j=(1-p)a_j+p b_j .
$$
Here and below sums over $j$ in this argument exclude the chosen vertex.
Projecting the vector of the other marginals onto $a$ shows
$$
 \sum_j p_j^2\ge\left((1-p)\sqrt A+p/\sqrt A\right)^2 .
                                                               \tag{6}
$$
For $p\le1/2$ the bracket is at least one, since it is increasing in
$\sqrt A\ge1$. For $1/2\le p\le4/5$ its square is at least $4p(1-p)$.
As every marginal is at most $p$, the lower bound on $g$ gives
$$
 H\ge\frac{p^2+\sum_j p_j^2}{2(1+p)}\ge\frac{16}{45}
 \qquad(0<p\le4/5).
$$
Indeed $(1+p^2)/(2(1+p))\ge2/5$ by completing the square, and
$4p-3p^2-(32/45)(1+p)$ is concave, positive at $1/2$ and zero at $4/5$.
In every case with $H\ge16/45$, use (5) at $h=16/45$.
Its right side is largest at $d=5$ and is below $0.796$ there.
The [rational check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/intersect.py)
gives $0.796<\sqrt{4C/(3\sqrt3)}<0.7965$ by squaring twice and
$(0.7965+1/750)^2<226/355<2/\pi$.

### A second use of the tilt when one marginal is large

Suppose $4/5\le p<1$. For $0\le t<1$ use the scalar maximization
in (3) at $t a_j$ and the two chords of the logarithm to get
$$
 \begin{aligned}
 \sum_j g(p_j)
 &\ge\sum_j\left[p_j\log(1+t a_j)+\tfrac12\log(1-t^2 a_j^2)\right]\\
 &\ge ((1-p)A+p)\log(1+t)+\tfrac A2\log(1-t^2).
 \end{aligned}
$$
Maximizing in $t$ gives the useful lower bound
$$
 H\ge g(p)+A g(1-p+p/A).                                    \tag{7}
$$
For $A\ge3$ the right side is convex in $p$ and its derivative at one
is $g'(1)-(A-1)g'(1/A)\le g'(1)-2g'(1/3)<0$.
Indeed $g'$ is concave, increasing and zero at zero by its derivative
formula, so $A g'(1/A)$ increases with $A$. Also
$g'(1)=\log(3/2)<2\log(5/4)=2g'(1/3)$.
Thus (7) is bounded below by
$g(1)+A g(1/A)\ge g(1)+d g(1/d)$, using convexity of $g$.

For $1\le A\le3$, use the tangent to $g$ at $1/3$ in the second
term of (7). This gives
$$
 H\ge g(p)+A g(1/3)+[A(2/3-p)+p]g'(1/3).
$$
The lower bound is affine in $A$. At $A=1$ it is at least
$g(4/5)+g(1/3)+(2/3)g'(1/3)>16/45$. At $A=3$ it is decreasing in $p$
by the same derivative comparison, so it is at least
$g(1)+3g(1/3)>16/45$.

### The remaining numerical margin in every order

We may therefore suppose $H<16/45$, $p\ge4/5$ and $A\ge3$. Then
$$
 H\ge g(1)+d g(1/d)\ge g(1)+\frac{1}{2(d+1)},\qquad
 U\le2H-\left(2g(p)-\frac{p^2}{1+2p}\right)<16/27.             \tag{8}
$$
Indeed the expression in parentheses exceeds $0.12$ at $4/5$ and
increases thereafter, since $g'(x)=\log(1+x/(1+x))\ge x/(1+2x)$.
Each other marginal contributes a nonnegative difference to $2H-U$.
Here $32/45-0.12<16/27$.

For a sharper estimate return to (2) at $D=d+1$ and average $v_j$
under $\pi=\nu^*$ **before** bounding it. The calculation works also
for blocks with $j_i\le n_i$, since $\mathbb E_\pi j_i=n_i p_i$.
$$
 \mathbb E_\pi v_j
 =2\sum_i n_i p_i^2\frac{(1+p_i)^2}{1+2p_i}
 \le\frac83\sum_i n_i p_i^2\le\frac{32}3 H<\frac{512}{135}.
$$
Indeed $(1+p_i)^2/(1+2p_i)=1+p_i^2/(1+2p_i)\le4/3$ and
$g(p_i)\ge p_i^2/4$. The largest marginal gives
$U\ge p^2/(1+2p)\ge16/65$. Hence $U\le u_j\le3U$ and (8)
give $|1-u_j|\le7/9$, since $1-16/65<7/9$ and $3(16/27)-1=7/9$.
Put $x=1/(d+1)$. Then
$$
 \begin{aligned}
 e^{H/2}\mathbb E|F|
 &\le\sqrt C+bx\sqrt{512/135+49/81}\\
 &<\sqrt C(1+x/4)<\sqrt C\,e^{(H-g(1))/2}.
 \end{aligned}
$$
Indeed $b^2(512/135+49/81)<C/16$ and $H-g(1)\ge x/2$ by (8).
The relative slack in this squared slope comparison is
$1-16b^2(512/135+49/81)/C=1756799/422421875$.
Recheck the linked cutoffs $16/45$, $16/27$ and $7/9$ together if changing one.
The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/intersect.py)
uses rational series bounds for the logarithms in (7)–(8) and the
exponential in (5), with [the bound on $\pi$](../research/conjecture-K/code/uniform-chaos-codex-a6e3/overlap.py).

### A near-star approaching the entropy bound

Fix $d\ge5$. Put squared coefficient mass $\epsilon$ on one edge $B$
of size $d$. Split the rest equally among $dm$ edges, each consisting
of a common center outside $B$, one $j\in B$, and $d-2$ private
vertices, with $m$ such edges for each $j$. All edges meet pairwise.
For $\nu=\omega$ the entropy term vanishes, and the cost in (1) is
$$
 g(1-\epsilon)+d\,g(\epsilon+(1-\epsilon)/d)
 +dm(d-2)g((1-\epsilon)/(dm)).
$$
As $m\to\infty$ and $\epsilon\downarrow0$, this tends to
$g(1)+d g(1/d)$ by $g(x)\le x^2/2$. This limit is below $16/45$
by convexity and the check at $d=5$, so (8) applies eventually and
squeezes $H$ to the same value. This example tests the entropy step.
After dropping $B$ the polynomial has a common Gaussian factor and,
conditionally on the private variables, a Gaussian linear form in
the variables of $B$. Jensen gives $\mathbb E|F|\le
(2/\pi)\sqrt{1-\epsilon}+\sqrt\epsilon$, well below the target in the limit.

### Forced intersections of harmonic blocks

The same strict comparison, including the uniform gap for $d\ge5$,
holds for separately harmonic blocks with
$j_i\le n_i$ if every two supported multidegrees $j,l$, including an
equal pair, satisfy $j_i+l_i>n_i$ in some block $i$.
For each multidegree drawn under $\nu^*$, choose uniformly $j_i$ of
$n_i$ formal slots in each block. This gives a pairwise intersecting
law on $d$-sets, with each slot in block $i$ having marginal $p_i$.
The sums of $g$ and of $p_i^2/(1+2p_i)$ over the slots are exactly
their block versions. In particular two conditional draws give the
same bounds on $A$ and $\sum_j a_j b_j$ as in (6). The lower bounds
on $H$ in (6)–(8) discard its nonnegative entropy term, so no change
of the block entropy is needed. The estimate of $\mathbb E_\pi v_j$
then uses the original multidegree law.

If a formal slot has marginal one, full support forces $j_i=n_i$
throughout that block. For $n_i=1$ this gives the linear factor already
treated. For $n_i\ge2$, Cauchy–Schwarz with $W$ at $t_i=1/2$ in
this block and zero elsewhere gives
$(\mathbb E|F|)^2\le A(t)=e^{-n_i g(1)}\le16/27<0.796^2$.
This possibility was separated before conditioning on an absent slot.

### Relaxing the support condition

The same proof only needs $A\ge1$ and $\sum_j a_j b_j\ge1$ at **one**
vertex of maximum inclusion probability under $\nu^*$ when $p<1$.
These are conditional expected intersection sizes. In (6) they
give the projection bound, and in (7) they give the coefficient
$(1-p)A+p$ of $\log(1+t)$. No later estimate uses intersection.
For example, take a uniform law on the six pairs of four vertices
and replace each vertex
by a disjoint block of three coordinates. Each edge is the union of
its two blocks. Opposite pairs give disjoint edges. For coefficients of
equal magnitude, symmetry and uniqueness give the uniform minimizing law.
The maximum marginal is $1/2$. Given the absence of a particular vertex,
the other three blocks have marginals $2/3$, giving $A=4$ and a mixed
inner product of $2$. One can append the same number of private new
variables to each edge. Symmetry still acts transitively on the edges,
the new marginals are $1/6$, and the two lower bounds persist.
