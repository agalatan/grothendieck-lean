# Linear hypergraphs with no three disjoint edges

[Research index](RESEARCH.md) · [General matching tests](TWO_MATCHING.md) ·
[Mixed quadratics](MIXED_QUADRATIC.md) · [Interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. This is a paper proof with certified scalar estimates.

**Theorem.** Let $\mathcal H$ be a finite family of distinct $d$-sets,
$d\ge2$, with no three pairwise disjoint members. Suppose it is
**linear**, meaning that distinct edges intersect in at most one vertex.
For independent standard normals $X_i$ write $X_e=\prod_{i\in e}X_i$.
Then for arbitrary real coefficients, not all zero,
$$
 \boxed{\mathbb E\left|\sum_e a_e X_e\right|
 <c\left(\sum_e a_e^2\right)^{1/2},\qquad c=\sqrt{2/\pi}.}
$$
This includes, for instance, two disjoint projective planes with
arbitrary signs and weights on their lines. A second result for $d\ge5$
needs only squarefreeness and at most
$3d(d-1)/2$ terms, with no restriction on intersections.

For $d=2$ use the [quadratic comparison](STEIN.md#two-integrations-by-parts)
and for $d=3,4$ the [Lean results](LEAN_PROOFS.md). Assume $d\ge5$
and $\sum_e a_e^2=1$ below. We will apply a mixed quadratic estimate
on a set of coordinates that can miss some edges or hit them too
often. A bound on the loss from the remaining independent Gaussian
factors pays for those exceptional edges.

## A necessary probability law for any counterexample

Suppose $\mathbb E|F|\ge c$ for $F=\sum_e a_e X_e$.
Let $\sigma=\operatorname{sgn} F$, $s_e=\mathbb E[\sigma X_e]$ and
$M=\sum_e s_e^2\ge c^2$ by Cauchy–Schwarz. Work with the edge law
$\xi_e=s_e^2/M$. These probabilities come from the sign projection.
They need not equal $a_e^2$.

Let $P_k$ denote the product of $k$ independent squared standard
normals, with $P_0=1$. Each occurrence indexed by a different edge
in a sum below uses an independent copy. For any coordinate set $U$,
let $\mathcal G=\{e:1\le |e\cap U|\le2\}$ and $b=\xi(\mathcal G)>0$.
Then
$$
 \sqrt b\ \le\
 \mathbb E\sqrt{\sum_{e\in\mathcal G}(\xi_e/b)P_{|e\setminus U|,e}}.
                                                                    \tag{1}
$$
To prove it, pair $\sigma$ with $\sum_{\mathcal G}(s_e/\sqrt{Mb})X_e$.
The pairing is $\sqrt{Mb}$. For fixed outside coordinates the sum
is a centered linear plus quadratic polynomial on $U$, whose first
absolute moment is at most $c$ times its second norm by the
[mixed quadratic theorem](MIXED_QUADRATIC.md). Average over the
outside signs inside the square root by Jensen. Cross terms vanish
because edges with the same intersection with $U$ have distinct
complements. This gives the right side with actual products of squares.

Replacing a shared squared coordinate by independent copies in these
products only increases this expectation. Given all other factors the
expression is $\sqrt{A+\sum_i b_i X^2}$ with $A,b_i\ge0$. Jensen with
weights $b_i/\sum_j b_j$ proves the assertion, with the zero sum trivial.
Repeat for each coordinate. Divide the pairing bound by $\sqrt M$
and drop the factor $c/\sqrt M\le1$ on the right to obtain (1).

Two other monotonicities will be useful. Deleting independent
mean-one factors increases the expectation by conditional Jensen.
For products of equal length the uniform weights maximize the
expectation by permutation averaging and concavity. Thus, writing
$$
 R_{n,k}=\mathbb E\sqrt{\frac1n\sum_{j=1}^nP_{k,j}},
$$
$R_{n,k}$ increases weakly with $n$ (append zero weights) and decreases
weakly with $k$. Applying Jensen over all signs directly to $F$ and
separating the squared coordinates as above gives the general bound
$$
 \mathbb E|F|\le R_{N,d},\qquad N=|\mathcal H| .                     \tag{2}
$$
Neither (1) nor (2) uses linearity or the matching hypothesis.

## Quantifying the loss from independent products

Set $f_k(w)=1-\mathbb E\sqrt{1+w(P_k-1)}$ on $[0,1]$. It is convex,
vanishes at zero and is nonnegative. For independent products and
nonnegative weights with $\sum_j w_j\le1$,
$$
 1-\mathbb E\sqrt{1+\sum_j w_j(P_{k,j}-1)}
 \ \ge\ \sum_j f_k(w_j).                                           \tag{3}
$$
Indeed $\sqrt y=(2\sqrt\pi)^{-1}\int_0^\infty(1-e^{-ty})t^{-3/2}dt$
for $y\ge0$ by integration by parts. The factors
$u_j=\mathbb E e^{-tw_j(P_{k,j}-1)}$ are at least one by Jensen.
The inequality follows by integrating
$e^{-t}(\prod u_j-1)\ge e^{-t}\sum(u_j-1)$. The individual square-root
integrals are finite by the first moment bound.

The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py)
proves
$$
 2f_3(w)>\tfrac{16}5 w^2\quad(0<w\le1/29),\qquad
 2f_4(w)>\tfrac{13}4 w^2\quad(0<w\le1/13).                           \tag{4}
$$
It also proves $R_{N,d}<c$ when $N\le3d(d-1)/2$ for all $d\ge5$.
Thus assume $N>3d(d-1)/2$ from now on.

## If one vertex leaves an intersecting family

Suppose all edges avoiding some vertex $x$ intersect pairwise.
Call them the residual family. Edges through $x$ form a star whose
remaining $(d-1)$-sets are disjoint by linearity. The sign law assigns
the star mass at most $c^2$. Indeed every unit linear combination
of the star monomials has first absolute moment at most $c^2$.
Factor out $X_x$, condition on all but one coordinate of each
remaining product, and use the conditional Gaussian first moment
and Jensen. By duality $\sum_{e\ni x}s_e^2\le c^4$ and $M\ge c^2$.
Consequently the residual mass $r$ satisfies $r\ge1-c^2>5/14$.

A pure star is handled by $U=\{x\}$. With one to four residual
edges, we can still hit every edge once or twice. Color each vertex
other than $x$ by its star edge if there
is one, and give every other vertex a distinct fresh color. The colors
on any residual edge are distinct by linearity. Include $x$ and choose
points of distinct colors on the residual edges as follows. For one
edge take any point. Otherwise take an intersection of two edges.
If two edges remain unhit, take a point on one of them avoiding the
first color and the two already hit edges. This forbids at most three
points and leaves each hit edge hit once. If one edge still needs a
point, avoid the at most two used colors. Each edge has now been hit
once or twice. Thus $b=1$ and the
[strict subspace comparison (4)](MIXED_QUADRATIC.md#subspaces-seeing-one-or-two-degrees)
applied directly to $F$ gives the contradiction, including for a pure star.

Otherwise write the residual count as $m+1$ with $m\ge4$. Choose a
residual edge $e$ of least mass $z\le r/(m+1)$ and put $U=e\cup\{x\}$.
Only $e$ is exceptional, by linearity and pairwise intersection
within the residual family. In (1) delete all remaining factors from
the star terms. The $m$ other residual products have length $d-1\ge4$
and total normalized mass $(r-z)/(1-z)$. Shorten them to four factors
and average their weights. The resulting expectation decreases with
their total mass by concavity and its maximum at zero. Thus, with
$w=r/(m+1-r)$,
$$
 (1+w)^{-1/2}=\sqrt{1-r/(m+1)}\le\sqrt{1-z}
 \le\mathbb E\sqrt{1+w\sum_{j=1}^m(P_{4,j}-1)}\le1-mf_4(w).
$$
But $w\ge w_0=5/(14m+9)$, with $w_0\le1/13$ and $mw_0\ge4/13$.
Since $f_4(w)/w$ increases weakly, (4) gives
$mf_4(w)>w/2\ge1-(1+w)^{-1/2}$. This is a contradiction.

## Finding two light disjoint edges

We may now assume every vertex has two disjoint edges avoiding it.
Its degree is at most $2d$ since each incident edge must meet their
union and can share no other point with another incident edge.
Write $a=d^2-d+1$. Every pairwise intersecting subfamily has size
at most $a$. More precisely, if such a family has more than $d$
edges, the collection of **all** edges meeting each of its members
has size at most $a$.

Indeed if there is a common point, every edge meeting all members
must contain it by linearity, giving at most $2d\le a$ choices
since $d\ge3$.
Otherwise for each point choose a family member avoiding it. At most
$d$ edges through the point can meet that member. Counting the
collection through the points of any one member gives at most
$1+d(d-1)$, since the member itself belongs to the collection.

Let $z$ be the minimum of $\xi_e+\xi_f$ over disjoint pairs, which
exist in the present case. Then
$$
 z\le\frac1{\min((N-d)/2,N-a)}\le\frac3{N-2}.                       \tag{5}
$$
To see this, for $0<t<z/2$ let $A_t$ consist of edges of mass below
$t$. They are pairwise intersecting. There are at least $N-d$ edges
of mass at least $t$ if $|A_t|\le d$. Otherwise at least $N-a$ have
mass at least $t$, and at least $N-a$ have mass at least $z-t$,
since every edge of mass below $z-t$ must meet every member of $A_t$.
The sum of the two counts is therefore at least $N-d$ for
$|A_t|\le d$ and at least $2(N-a)$ otherwise. Integrate over
$(0,z/2)$. The integral
is at most the total mass one, giving the first inequality. The case
$z=0$ is immediate. The second uses $N\ge3d(d-1)/2+1$ and $d\ge5$.

Take the union of a minimizing pair for $U$. Every other edge meets
this union by the matching assumption and hits it at most twice by
linearity. Put $n=N-2\ge29$. Applying (1) with $b=1-z$, shortening
the remaining products to three factors, and using (3)–(5) gives
$$
 \sqrt{1-3/n}\le R_{n,3}\le1-nf_3(1/n)<1-\frac8{5n}.
$$
This is impossible since $3/(1+\sqrt{1-3/29})<8/5$. The theorem follows.

## Interval proof of the scalar bounds

From the repository root run

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py

The checker uses python-flint 0.9.0 with 160-bit Arb intervals.
Bin a half-normal variable at $\exp(j/16)$ for $-120\le j\le32$,
including both tails. At endpoint $x$ the cumulative mass is
$\operatorname{erf}(x/\sqrt2)$ and the truncated second moment is
this mass minus $cx e^{-x^2/2}$. Raise each generating polynomial
of consecutive bin integrals to power $k$. At index $j$ the resulting
coefficients are the mass $p$ and first moment $h$ of $P_k$ on the
event that the $k$ bin indices sum to $j$. For any nonnegative convex
test $\psi$, each such cell contributes at least $p\psi(h/p)$ by
Jensen. Cells of uncertain positivity or tiny mass can be omitted
in lower bounds.

For (4), use $2f_k(w)=\mathbb E(\sqrt{1+w(P_k-1)}-1)^2$.
The integrand is convex in $P_k$. At the cell mean $u=h/p$, after
dividing by $w^2$ it equals $(u-1)^2/(1+\sqrt{1+w(u-1)})^2$.
For $u\ge1$ use the largest allowed $w$, and for $u<1$ use zero.
Skip cells whose side of one is undecided.

For (2), put $\phi_k(t)=\mathbb E e^{-tP_k}$. The square-root identity
and independence give
$$
 R_{n,k}=\frac1{\sqrt\pi}\int_0^\infty
        [1-\phi_k(x^2/n)^n]\,\frac{dx}{x^2}.
$$
On successive cells $[a,b]$ of the grid $\exp(j/12)$,
$-75\le j\le95$, the mean of $x^2$ under normalized $dx/x^2$
is $ab$. Use concavity of $t\mapsto1-\phi_k(t/n)^n$ and the cell
lower bound on $\phi_k(ab/n)$. On the two tails use the upper bound
$\min(x^2,1)$ for the bracket. By monotonicity it suffices to check
$(n,k)=(30,5),(45,6),(84,7),(135,9),(234,11)$ through order thirteen.
For $d\ge14$, subadditivity of the square root gives
$R_{N,d}\le\sqrt N c^d$. At $N=3d(d-1)/2$ the squared bound divided by
$c^2$ is below one at fourteen and decreases thereafter.

## The star bound survives pair codegree two

Suppose each pair of distinct vertices belongs to at most two edges.
For any vertex $x$, the star mass is still at most $c^2$ under the
same hypothesis $M\ge c^2$. This uses neither the matching number
nor linearity. Remove $x$ from every edge through $x$ and call the
resulting sets petals. The empty family is trivial. In their incidence
matrix $A$, indexed by petals and their vertices, every column has
one or two ones.

Take a nonnegative solution of $Ay=\mathbf1$ with the smallest number
of positive coordinates. The constant $1/(d-1)$ is feasible for $d\ge2$.
The positive columns are independent, since otherwise one could move
along a dependence until a positive weight first reaches zero. If a
row sees a single positive column, its weight is one. Every row using
that column also sees it alone. Remove all such columns and their
rows. In the remaining matrix with $r$ rows and $s$ positive columns,
there are at least $2r$ incidences and at most $2s$. Independence
persists because the removed rows vanish on these columns. Hence
$s\le r$ and every remaining row has exactly two incidences.

The positive columns therefore select a set meeting every petal once
or twice. For $d\ge3$ apply [the subspace comparison](MIXED_QUADRATIC.md#subspaces-seeing-one-or-two-degrees)
to any unit combination of the petal monomials. For $d=2$ the
combination is itself a standard normal. Multiplication by the
independent $X_x$ gives first absolute moment at most $c^2$ in either
case. Duality gives the claimed mass bound as before.

## What remains

Linearity still controls repeated hits, the lengths of the residual
products after a cut and the count of light disjoint pairs.
For [pair codegree two](PAIR_MATCHING.md), smoothing and a bound on
the sign marginals now handle orders from seven.
The full matching-number-two problem and the unrestricted conjecture
remain open.
