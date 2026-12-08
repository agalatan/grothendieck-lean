# Matching number two at order five with maximum degree at most 20

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. Paper proof with an
[interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/matching_five.py).
The [all-order Lean proof](Chaos/Core/EntropyStrict.lean) gives strict comparison
for every nonzero fifth chaos in finite dimension. The argument here uses
only the incidence structure and a conditional spectral estimate.

**Theorem.** Let $\mathcal H$ be a finite family of distinct five-sets
with no three pairwise disjoint edges. Suppose each pair of distinct
vertices belongs to at most two edges and each vertex to at most
20 edges. For independent standard Gaussian coordinates and any
real coefficients with $\sum_e a_e^2=1$,
$$
 X_e=\prod_{i\in e}X_i,\qquad
 F=\sum_e a_e X_e,\qquad \mathbb E|F|<c=\sqrt{2/\pi}.
$$
The degree bound is automatic when each vertex leaves two disjoint
edges. Indeed every edge through the vertex meets the union of such
a pair, and counting vertex pairs gives the bound $2\cdot10$.
The counting argument here leaves out vertices incident to more than 20 edges.
All edges avoiding such a vertex must be pairwise intersecting.

The proof bounds the same discounted intersection from both sides.
For the upper bound we condition on one coordinate before applying a
spectral test, which permits a different weight there. For the lower
bound we retain the dependence among the edges meeting a disjoint
pair in exactly one point.

## 1. The sign projection

Suppose $\mathbb E|F|\ge c$. Set $\sigma=\operatorname{sgn} F$,
$s_e=\mathbb E\sigma X_e$, $M=\sum_e s_e^2\ge c^2$ by Cauchy–Schwarz
and $\xi_e=s_e^2/M$. Write
$$
 p_i=\sum_{e\ni i}\xi_e,\qquad p=\max_i p_i,\qquad
 I=\sum_i p_i^2,\qquad J=\sum_e \xi_e^2 .
$$
For any vertex set $U$ call $e$ good when $|e\cap U|$ is one or two.
As in [the sign projection argument](LINEAR_MATCHING.md),
the good mass $b=\sum_{e\text{ good}}\xi_e$ satisfies
$$
 b\le\mathbb E\sqrt{\sum_{e\ {\rm good}}\xi_e X_{e\setminus U}^2}.    \tag{1}
$$
In fact the good projection with coefficients $s_e/\sqrt M$ has
pairing $\sqrt M b$ with $\sigma$. Apply
[the mixed quadratic comparison](MIXED_QUADRATIC.md)
to its first absolute moment on $U$ conditional on the complement,
gaining the factor $c$. Average the remaining signs inside the square
root by Jensen. The conditional second moment only retained cross terms
with the same intersection on $U$, and those have distinct complements.

In (1) we may split any squared coordinate into independent copies
between groups of summands, retaining its dependence within groups.
Indeed for nonnegative $a,b_j$ and $B=\sum b_j>0$,
$\sqrt{a+\sum b_j X_j^2}\ge\sum (b_j/B)\sqrt{a+B X_j^2}$.
Take expectations conditionally and repeat for each coordinate.
For $U=\{i\}$ split completely, pad the at most 20 terms with zero
weights and equalize weights by averaging permutations. This gives
$p_i\le(\mathbb E\sqrt{\overline P_{4,20}})^2<.7$, where
$\overline P_{k,n}$ is an average of $n$ independent products of
$k$ independent squared standard normals. The last inequality uses
the [product bins](LINEAR_MATCHING.md#interval-proof-of-the-scalar-bounds).

## 2. A conditional projection bound

Fix a coordinate $x$ attaining $p$, also writing $x$ for its Gaussian
value. On the other coordinates, with Gaussian law $\gamma$, take
$$
 t_i=p_i/(1+p_i),\quad W=\exp(-\sum_{i\ne x}t_i X_i^2/2),
 \quad Z=\mathbb E_\gamma W^{-1},\quad d\mu=W^{-1}d\gamma/Z .
$$
Define $a(e)=\mathbf1_{x\in e}$, $R_e=e\setminus\{x\}$ and
$$
 D_e=Z\mathbb E_\gamma W X_{R_e}^2
  =\prod_{i\ne x}(1-t_i^2)^{-1/2}\prod_{i\in R_e}(1+t_i)^{-1},
 \qquad Y_e=ZW X_{R_e}/\sqrt{D_e}.
$$
The $R_e$ are distinct, since their sizes also determine $a(e)$.
Hence the $Y_e$ are orthonormal in $L^2(\mu)$ and their Hermite
projections remain pairwise orthogonal by parity. Write
$$
 h(s)=(1+2s)\log(1+2s)-2(1+s)\log(1+s),\quad
 u=\sum_{i\ne x}h(p_i),\quad H=u+h(p).
$$
Direct substitution gives $-2\sum_e\xi_e\log D_e=u$.
We use $h(s)\ge s^2/(1+s)$ since
$h''(s)=2/[(1+s)(1+2s)]\ge2/(1+s)^3$ and both values and slopes
agree at zero.

For any positive weight $V(x)$ with finite displayed expectations put
$$
 m_a=\mathbb E V\,\mathbb E[x^{2a}/V],\quad
 b_V=-2((1-p)\log m_0+p\log m_1),\qquad
 Y(x)=\sum_e\frac{s_e}{\sqrt M}\frac{x^{a(e)}}{\sqrt{m_{a(e)}}}Y_e.
$$
Pairing in $\mu$ and averaging over $x$ gives, by Jensen,
$$
 \mathbb E_x\langle \sigma,Y(x)\rangle_\mu
 =\sqrt M\sum_e\xi_e(D_e m_{a(e)})^{-1/2}
 \ge c\,e^{(u+b_V)/4}.                                              \tag{2}
$$
With $V=1$, ordinary Cauchy–Schwarz bounds the left side by one.
Therefore $0\le u\le2\log(1/c^2)<.904$.

An improved choice is $V=\sqrt{1+\lambda x^2}$, $\lambda>0$.
Then $m_0+\lambda m_1=(\mathbb EV)^2$ gives by weighted AM–GM
$$
 b_V\ge 2\left[p\log(\lambda/p)-(1-p)\log(1-p)
                    -2\log\mathbb E\sqrt{1+\lambda x^2}\right].     \tag{3}
$$
This expression is concave in $p$ for fixed $\lambda$.

### Using the finite-scale resolvent on the other coordinates

Set $a=.41$ and $C=(.90743)^2$. For any $|f|\le1$ in a Gaussian
space the [finite-scale resolvent proof](RESOLVENT.md#splitting-the-smoothed-sign)
gives the full inequality
$$
 \sum_{j\ge1}\frac{\|\Pi_j f\|_2^2}{r(j)}\le C,\qquad
 r(j)=e^{-a}(1+a/5)^j(1-a+5a/j).                                    \tag{4}
$$
Indeed use Mehler correlation $(1+a/5)^{-1/2}$ at target five in
the square completion there. The gradient factor is exactly $1/a$
and the multiplier before division by $e^{-a}$ is
$(1+a/5)^{-j}j/(5a+(1-a)j)$. Retain all positive levels.
This applies under $\mu$ by rescaling.

Give the levels of $Y_e$ their squared Hermite masses, choosing
$e$ according to $\xi$ when averaging. The level is
$j=5-a(e)+2K$, where conditionally on $e$ the generating function of
$K$ is
$$
 \prod_{i\ne x}\left(\frac{1-t_i^2}{1-zt_i^2}\right)^{(1+2\mathbf1_{i\in e})/2}.
$$
To verify this, in each standardized coordinate the factor is
proportional to $y^l e^{-p_i y^2/2}$ with $l=\mathbf1_{i\in e}$.
Pair against $e^{s y-s^2/2}$ to obtain a constant times
$s^l e^{-t_i s^2/2}$. The squared Taylor coefficients times
$(2k+l)!$ are proportional to $((1+2l)/2)_k t_i^{2k}/k!$,
with the rising factorial convention. Normalize and multiply.

Apply weighted Cauchy–Schwarz at fixed $x$ to (2) using (4) on the
terms with $K\le17$ and ordinary Cauchy–Schwarz on the rest.
The cutoff separates levels $j\le39$ from $j\ge40$. The projections
of distinct $Y_e$ at each level are orthogonal. For each of the two resulting square
roots use
$$
 \mathbb E_x\sqrt{\sum_e z_e x^{2a(e)}/m_{a(e)}}
 \le\sqrt{\sum_e z_e}\qquad(z_e\ge0),
$$
by Cauchy–Schwarz with $V$. We obtain
$$
 c\,e^{(u+b_V)/4}\le
 \sqrt{C\,\mathbb E[r(j)\mathbf1_{K\le17}]}+\sqrt{\Pr(K\ge18)}.       \tag{5}
$$

Put $i_*=(1+p)u$ so $I_0=\sum_{i\ne x}p_i^2\le i_*$. At $z=4$
each base of the generating function is at most $1+3.3p_i^2$
since $1+2s-3s^2\ge.93$ for $0\le s\le.7$. Thus
$\mathbb E4^K\le e^{4.95I_0}\le e^{4.95\cdot1.7\cdot.904}$,
giving $\sqrt{\Pr(K\ge18)}<.0002$.

Let $B_i=p_i^2/(1+2p_i)$ and $U=\sum_{i\ne x}B_i\le u$.
The conditional mean $m_e'=\sum_{i\ne x}(1+2\mathbf1_{i\in e})B_i/2$
lies between $U/2$ and $3U/2$ and averages to $I_0/2$.
Consequently $\mathbb E(m_e')^2\le(I_0^2+u^2)/4$ by bounding
the variance about the midpoint. The second derivative of the
generating function at one gives
$$
 \mathbb E K(K-1)=\mathbb E(m_e')^2+
   \tfrac12\sum_{i\ne x}(1+2p_i)B_i^2
 \le k_2=\frac{i_*^2+u^2}4+\frac{p^2 i_*}{2(1+2p)}.
$$
The checker verifies the 36 scalar comparisons
$r(5-l+2k)\le .98419+.01865l+.03306k+.037k(k-1)$ for
$l=0,1$, $0\le k\le17$. Combining them with (5) gives
$$
 c\,e^{(u+b_V)/4}\le
 \sqrt{C\left(.98419+.01865p+.03306\,i_*/2+.037 k_2\right)}
   +.0002.                                                         \tag{6}
$$
The right side increases in $p$. As a function of $u$ its logarithmic
derivative is less than $1/4$ on $[0,.904]$. Indeed the derivative
of the expression in parentheses is bounded above by
$.03306\cdot1.7/2+.037((1.7^2+1)\cdot.904/2+.7^2\cdot1.7/2)$,
less than $.98419/2$.

## 3. A square completion with a common threshold

Take $\theta=1.02$, $w(s)=(s-\theta h(s)/s)_+$, $w(0)=0$.
Then $\sum_i w(p_i)\le .91 H$. In fact $w(s)/h(s)$ is the positive
part of $s/h(s)-\theta/s$. For $s\le.2$ use $h(s)\ge s^2/(1+s)$,
giving $s/h(s)-\theta/s\le1-.02/s\le.9$. On $[.2,.7]$ the checker
uses the decreasing function $s/h(s)$ at the left endpoint of each
cell of width $1/10000$ and $-\theta/s$ at the right. The first
monotonicity follows by convexity of $h$.

For any $\tau\ge0$, with $w_i=w(p_i)$, we have
$$
 \begin{aligned}
 I-2J
 &\le\theta H+\tau+\frac18\sum_e\left(\sum_{i\in e}w_i-\tau\right)_+^2\\
 &\le\theta H+\tau+
       \frac H8\,\frac{[20(w(p)-\tau)_+^2-2w(p)^2]_+}{h(p)}
           +\frac{(.91H)^2}4 .                                     \tag{7}
 \end{aligned}
$$
For the first line use $s^2\le\theta h(s)+s w(s)$ and maximize
$z(\sum_{i\in e} w_i-\tau)-2z^2$ over $z\ge0$ for each edge,
using $\sum_e \xi_e=1$. For the second,
$$
 (\sum_{i\in e}w_i-\tau)_+^2
 \le\sum_{i\in e}(w_i-\tau)_+^2+\sum_{i\ne j\in e}w_i w_j .
$$
Indeed $x^2-(x-\tau)_+^2$ is convex and vanishes at zero, hence
superadditive on the nonnegative axis. Bound the first sum over
edges using degree 20 and the second using pair codegree two on
ordered pairs. The resulting single-coordinate positive part divided
by $h(s)$ is increasing. To see it, $h(s)/s^2$ decreases by the
integral Taylor formula since $h''$ decreases. Hence $w(s)$ and
$w(s)/\sqrt{h(s)}$ increase, the latter by writing it as
$(s/\sqrt{h(s)}-\theta\sqrt{h(s)}/s)_+$. For $w(s)>0$ the ratio is
$(w(s)^2/h(s))[20(1-\tau/w(s))_+^2-2]_+$, proving the assertion.

**Finite upper estimate.** The checker combines (6) and (7) to give
$I-2J<.659$. It treats $p\le.15$ first using $V=1$, and partitions
$[.15,.7]$ into intervals $[l,r]$ of width $1/400$. On each such
interval take $\lambda=s(1+s)/(1-s)$ at $s=(l+r)/2$. Bound the
right side of (3) below by its smaller endpoint value, using an
upper bound on $\mathbb EV$. Bin $|x|$ at $j/100$ for $0\le j\le800$
and include the upper tail. A cell of mass $a$ and second moment
integral $b$ contributes at most $\sqrt{a(a+\lambda b)}$ by Jensen,
using the cumulative formulas in Section 6 below.

Use $p=r$ on the right of (6), and this lower bound on $b_V$ on
the left. The checker uses bisection to select one upper bound $u_*$
in $[0,.904]$ and explicitly verifies failure of (6) there. The
logarithmic derivative comparison proves $u<u_*$ over the entire
interval. Substitute $p=r$, $H=u_*+h(r)$ and
$\tau=(r/4-.041)_+$ into the last line of (7), which is increasing
in both arguments for fixed $\tau$. The checker compares these
upper bounds directly against $.659$. The largest is below $.656062$,
with the controlling interval $[213/400,214/400]$.

## 4. Counting the edges with one hit

**Intersecting subfamilies have at most 36 edges.** A common point
gives at most 20. Otherwise all their degrees are at most ten, by
choosing an edge avoiding a vertex and counting pairs through it.
If there are at least 37 edges, retain exactly 37 with this degree
bound. Write $t_i$ for their positive degrees, $v$ for their vertex
count and
$$
 E_f=\sum_{g\ne f}(|f\cap g|-1)=\sum_{i\in f}t_i-41,\qquad
 S_f=\sum_{g\ne f}\binom{|f\cap g|}2 .
$$
The summands of $S_f$ use disjoint sets of vertex pairs. Thus
$E_f\ge\max(S_f/2,S_f-3)$. A four-point intersection saves three in
$S_f-E_f$ and precludes any further triple. With intersection sizes
at most three there are at most three triples by the pair budget.

A degree-ten vertex shares two edges with every distinct vertex
of degree at least three. In fact some edge through the latter
avoids the former and must meet all ten edges through it. Thus
if $k$ degrees on $f$ equal ten and $a$ are at most two,
$S_f\ge10-\binom{5-k}2-ka$. The checker enumerates sorted degree
profiles on $f$ satisfying these inequalities and finds every
degree at least five. Now set $D=\sum_i t_i(10-t_i)$ and
$E=\sum_f E_f$. Then $D+E=37(46-37)=333$, $D\ge5(10v-185)$
and $E\ge17\cdot37-v(v-1)$, since $\sum_f S_f$ counts the
twice-used vertex pairs twice and is at least $20\cdot37-v(v-1)$.
Also $v\ge21$ because $v\le20$ would give every degree at most
$\lfloor 2\cdot19/4\rfloor=9$ and total degree at most $180$.
The bound on $D$ gives $v\le25$, but the combined lower bound on
$D+E$ exceeds 333 for every $21\le v\le25$. This proves the claim.

Fix disjoint edges $e,f$ and put $U=e\cup f$. Every edge meets $U$.
The edges that meet $U$ once split into two sides according to
whether their hit lies in $e$ or in $f$. Consider the first side
$S$. Its members together with $e$ avoid $f$, so this is an
intersecting family. In particular $n=|S|\le35$. Remove the unique
hit from each member of $S$, keeping the resulting four-sets
indexed by members even when there are duplicates.

We claim that for every probability law on this side, with $q_i$
the inclusion probabilities of the outside four-sets,
$$
 \sum_{i\notin U} q_i^2\ge16/V
$$
where $(m,V)$ is the first applicable row.

| Maximum $n$, denoted by $m$ | 19 | 22 | 25 | 28 | 30 | 32 | 34 | 35 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| $V$ | 76 | 26 | 24 | 23 | 21 | 20 | 19 | 18 |

Group the side by the hit point in $e$. If there is a single group,
$n\le19$ since $e$ shares its point. Its outside union has at most
$4n\le76$ points. Otherwise the intersecting family $S\cup\{e\}$
has no common vertex, and every vertex has degree at most ten in it.
A group of size $k$ uses each outside point at most twice by pair
codegree. Each edge of a different group must meet all $k$ members
outside $U$, so $k\le8$ and at least $(k-4)_+$ of its four points
are used twice in this group. Each such doubled point occurs in at
most eight other-group members. Consequently the outside union of
the group has size at most
$$
 4k-\left\lceil (k-4)_+(n-k)/8\right\rceil\le V .
$$
The checker verifies the table for all possible sizes. Within
any group the mean intersection of two outside four-sets is at
least $16/V$ by Cauchy–Schwarz on the inclusion probabilities.
Across different groups it is at least one, and $V\ge16$.
Taking the mixture proves the claim for both sides.

## 5. The lower bound from a disjoint pair

Write $b_1,b_2$ for the masses under $\xi$ on the two single-hit
sides and $y$ for the mass of edges with two hits, so $b=b_1+b_2+y$.
In (1) split shared coordinates between the two sides and the
two-hit terms, preserving **all** dependence within each side.
Delete the factors on the two-hit terms by Jensen. We get
$$
 b\le\mathbb E\sqrt{S_1+S_2+y},\qquad
 S_j=\sum_{h\text{ on side }j}\xi_h X_{h\setminus U}^2               \tag{8}
$$
with independent $S_1,S_2$. Section 6 gives, for each of the 36
unordered pairs of table rows, a constant $\alpha$ such that
$b\le\alpha+y/2$. This includes an empty side by padding with zeros.
Use the largest such $\alpha$ and set $t=3/2-\alpha$.

Put $m_e=\sum_{i\in e}p_i-2\xi_e$. The sum $m_e+m_f$ counts the
expected hits on $U$ with the two selected edges discounted from
five hits each to three. Every edge outside the good set still
counts at least three, so
$$
 m_e+m_f\ge b+y+3(1-b)\ge2t .
$$
Also $m_e\ge1-q_e+2\xi_e$ for $q_e$ the mass disjoint from $e$.
For $0<z<t$ let $a$ be the mass with $m_e<z$ and $a'$ the mass
with $m_e\ge2t-z$. If $a>0$, the low edges are pairwise intersecting,
so at most 36. Choose one with $\xi_e\ge a/36$. All its disjoint
neighbors are high, giving $a'\ge q_e>1-z+2a/36$. As $a+a'\le1$,
we have $a\le z/\kappa$, $\kappa=19/18$, and
$a-a'\le(2z/\kappa-1)_+$ also when $a=0$. Integrate the upper-tail
probabilities of $m_e$ through $2t$, pairing $z$ with $2t-z$.
Since $\kappa/2<t<1$ by the checker, this yields
$$
 I-2J=\mathbb E_\xi m_e\ge t-(t-\kappa/2)^2/\kappa>.659.             \tag{9}
$$
The last expression increases with $t$ in this range. Thus each
row pair may be checked separately. This contradicts Section 3.

## 6. Interval replay for the two sides

Run from the worktree root with the following command.

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/matching_five.py

The checker uses python-flint 0.9.0 with 160-bit Arb intervals and
explicit guards. For the input in (4), also replay
[resolvent.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/resolvent.py)
and [uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
with Python 3 and the flags **-IB -O**.

Here is the analytic implication of the lower-bound computations.
The [general Laplace bound](STAR_SIX.md#a-general-laplace-bound-from-fractional-overlap)
applies to the indexed four-sets, since its proof is unchanged by
repeated sets. Alternatively combine weights of duplicate sets and
pad with zeros. With $Y$ exponential of mean one and
$L=2\sin^2\theta$, $\theta$ uniform on $[0,\pi/2]$, put
$$
 \phi(s)=\mathbb E\exp(-s\prod_{i=1}^4 L_i),\qquad
 \psi(s)=\mathbb E\log\phi(s\prod_{i=1}^4 Y_i)
$$
using independent copies in each product. For a side of mass $b_j$
and row $(m,V)$, the bound with parameter two gives, for $z,r\ge0$,
$$
 \log\mathbb E e^{-z S_j}\ge
 m\psi(z b_j e^{-4r}/m)-V(e^{-r}-1+r).                              \tag{10}
$$
In fact the entropy prefactor is at most $V$ by Section 4.
For an empty side the inequality is immediate. A second lower bound
on $\mathbb E e^{-z S_j}$ is
$\phi_4(zb_j/m)^m$ with $\phi_4$ the Laplace transform of a product
of four independent Gaussian squares. This follows by fully splitting
squared coordinates by convexity of the exponential and then using
convexity of the log Laplace transform to equalize weights.

Use the [bin and tangent construction](STAR_SIX.md#how-the-finite-interval-certificate-works)
with **four** factors in all three products. For clarity, the
cumulative mass and first moment at a bin endpoint are as follows.

* For $Y$, at $x=e^{j/8}$, $-95\le j\le31$, use
  $1-e^{-x}$ and $1-(1+x)e^{-x}$.
* For $L$, at angle $\theta=\arcsin(e^{j/16})$, $-110\le j<0$,
  use $2\theta/\pi$ and $(2\theta-\sin(2\theta))/\pi$.
* For a Gaussian square use absolute normal endpoints $x=e^{j/16}$,
  $-120\le j\le32$, with $\operatorname{erf}(x/\sqrt2)$ and
  $\operatorname{erf}(x/\sqrt2)-cx e^{-x^2/2}$. These cumulative
  formulas also apply on the separate grid in Section 3.

Include both tails. Raise the generating polynomials of bin increments
to the fourth power to get masses and moments of products grouped
by the sum of indices. Retain cells with certified positive moment
and mass greater than $10^{-27}$. For $\phi,\phi_4$ use the lower
sum $\sum a e^{-su}$ on retained cells of mass $a$ and product
mean $u$, valid by Jensen. For $\psi$, tangent lines to the log
of the lower sum for $\phi$ are global minorants of $\log\phi$ by
convexity. For each retained $Y$-product cell average one such line
$A_i-B_i s$ after scaling its argument by the product. On omitted
cells use $\log\phi(s)\ge-s$ for $s\ge0$. This gives the global bound
$\psi(s)\ge A-Bs$, with $A=\sum a_i A_i$ and
$B=1+\sum a_i u_i(B_i-1)$ over the retained cells. The checker
chooses supporting points on $\exp(j/24)$, with integer selection
used only to choose valid lines.

For the variable $S=S_1+S_2+y$ in (8), $\mathbb E S=b\le1$.
Integration by parts and Tonelli give
$$
 \mathbb E\sqrt S=\frac1{\sqrt\pi}\int_0^\infty
                  (1-\mathbb E e^{-x^2 S})\,\frac{dx}{x^2}.
$$
Use the grid $e^{j/12}$, $-75\le j\le95$, with first and last
endpoints $l,r_0$. Bound the two tails by
$T=(l+1/r_0)/\sqrt\pi$ using $\min(x^2,1)$ for the bracket.
For each adjacent pair $a,d$ put $z=ad$ and $w=(1/a-1/d)/\sqrt\pi$.
The mean of $x^2$ under normalized $dx/x^2$ on the cell is $z$.
Concavity of $s\mapsto1-\mathbb E e^{-sS}$ bounds its contribution
by $w(1-\mathbb E e^{-zS})$.

For each cell and side select one Laplace lower bound $L_j(b_j)$.
The candidates are the exponential of (10) with a fixed affine
minorant for $\psi$ and $r=k/96$, $0\le k\le144$, and the binned
fully split bound above. Select at $b_j=.39$ and **hold the choice
fixed** throughout the simplex. Each is a positive mixture of
exponentials of affine functions. Thus
$$
 R(b_1,b_2,y)=T+\sum w(1-e^{-zy} L_1(b_1)L_2(b_2))
$$
is concave and majorizes the right side of (8).
Let $D_1,D_2,D_3$ be its partial derivatives at $(.39,.39,.04)$,
$R_0$ its value there and $D=\max(D_1,D_2)$.
The derivatives sum the cell factors $we^{-zy}L_1 L_2$ multiplied
by $-L'_1/L_1,-L'_2/L_2,z$, respectively. For (10) the negative
logarithmic derivative is $Bz e^{-4r}$. For the fully split bound
it is $z$ times the tilted product mean with weights $a e^{-zb_j u/m}$.
The checker certifies $D<1$ and $2(D_3-D)<1-D$.
The supporting plane gives
$$
 b\le R_0-.39(D_1+D_2)-.04D_3+D b+(D_3-D)y,
$$
so we take $\alpha=(R_0-.39(D_1+D_2)-.04D_3)/(1-D)$ in Section 5.
The checker uses each resulting interval directly in (9). The smallest
lower bound exceeds $.660799$, with both sides in row $(34,19)$.
