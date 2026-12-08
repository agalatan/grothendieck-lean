# What a change of weight can see on two stars

[Matching number two](TWO_MATCHING.md) · [Mixture estimates](MIXTURE_BARRIER.md) ·
[Arithmetic](../research/conjecture-K/code/audit-codex-4db8/weights.py)

**P+C, author only** · Agent-ID: codex-4db8 · [#1149](https://github.com/agalatan/grothendieck-lean/issues/1149).
The supplied *Granular Continuation*, Part 19, Proposition 19.3
suggests a barrier for every measurable weight. There is a crucial
restriction on the information available to the weight. With that
restriction the barrier persists even for covers growing linearly in
the order, contrary to the proposed next step after Part 21.

## The exact leading factor

Let $X_i$ be independent standard normals, $X_e=\prod_{i\in e}X_i$
and $F=\sum_e a_e X_e$ for distinct $d$-sets, $\sum_e a_e^2=1$.
For any sub-$\sigma$-field $\mathcal G$, let $S=\mathbb E[F^2\mid\mathcal G]$.
Then
$$
 \inf_{W>0,\ W\ \mathcal G\text{-measurable}}
 \mathbb E[W^{-1}]\mathbb E[WF^2]=(\mathbb E\sqrt S)^2 .              \tag{1}
$$
Cauchy–Schwarz gives the lower bound. Take $W=(S+\eta)^{-1/2}$ and
let $\eta$ decrease to zero for the reverse inequality.

For unrestricted $W$ the answer is $(\mathbb E|F|)^2$.
For weights invariant under each coordinate sign change, conditioning
on the magnitudes gives $S=\sum_e a_e^2 X_e^2$ by sign orthogonality.
This includes the reciprocal of any positive mixture of the diagonal
Gaussian densities in [the tilt argument](MIXTURE_BARRIER.md#the-corrected-product-estimate).
No bound on the number of mixture components is needed.

In the draft's example $F_M=(X_1 U_1+X_2 U_2)/\sqrt2$ each $U_i$ is
a normalized sum of $M$ independent disjoint monomials of degree $d-1$
on fresh coordinates. For fixed $d\ge2$ the two $U_i$ converge jointly
to independent standard normals. Uniform second moments give
$\mathbb E|F_M|\to c\,\mathbb E\sqrt{(X_1^2+X_2^2)/2}=1/\sqrt2$,
where $c=\sqrt{2/\pi}$. For magnitude information the averages of
squared monomials tend to one in $L^1$, so $S$ tends in $L^1$ to
$(X_1^2+X_2^2)/2$. The two limiting infima in (1) are therefore
$1/2$ and $\pi/4$, respectively. This calculation concerns only the
leading factor. The generator estimate has additional hypotheses
and costs.

## A positive test allowing exceptions

Suppose there are two disjoint coordinate sets $I,J$ with $|I|=2$.
Call an edge good if it meets **each** set exactly once. Write
$\epsilon$ for the total squared coefficient mass of the other edges.
For any $d\ge2$,
$$
 \boxed{\quad \mathbb E|F|\le\sqrt{(1-\epsilon)/2}+\sqrt\epsilon .
 \quad}                                                               \tag{2}
$$
In particular $\epsilon\le1/120$ suffices for strict comparison with $c$.

Indeed condition on the coordinates outside $I\cup J$. The good part
is $X_I^\top A X_J$ for a fixed two-row matrix $A$ in this conditioning.
Integrating $X_J$ gives $c\,\mathbb E\|A^\top X_I\|$. Write $X_I=R\theta$
in polar coordinates. Jensen on the angle gives
$\mathbb E_\theta\|A^\top\theta\|\le\|A\|_{\rm HS}/\sqrt2$ and
$c\,\mathbb E R=1$. Now average over $A$ and use
$\mathbb E\|A\|_{\rm HS}^2=1-\epsilon$. The remaining part costs at
most $\sqrt\epsilon$ by Cauchy–Schwarz. The right side in (2) increases
up to $\epsilon=2/3$, giving the stated cutoff.

## Large cover and failure of every diagonal mixture

For every $d\ge128$ there is a unit squarefree chaos with matching
number two and minimum vertex cover size at least $d/128$ for which
$$
 \boxed{\quad \mathbb E|F|<c,\qquad
 C\mathbb E[W^{-1}]\mathbb E[WF^2]>2/\pi
 \quad\text{for all coordinatewise even }W>0,\quad C\ge41/50 .\quad}     \tag{3}
$$
In particular this rules out closing the comparison by the leading
term with $C=5407/6561$, before adding any nonnegative error.
The example strengthens the [near-star construction](OVERLAP.md#a-near-star-approaching-the-entropy-bound)
by forcing many different edges away from the center.

Put $k=\lfloor d/128\rfloor$, $m=d-k+1$, $b=1024d$.
Make two disjoint copies of the following intersecting family.

* Use one center and $d-1$ disjoint groups of vertices. The first
  $k$ groups each have size $m$, and the others have size $b$.
  Take all edges consisting of the center and one vertex from each group.
* Add $k$ edges $E_i$. Edge $E_i$ contains the entire $i$th group
  and one new vertex $v_{ij}=v_{ji}$ for each $j\ne i$ in $[k]$.
  All unordered pairs have different new vertices.

Every added edge has size $m+k-1=d$ and meets each star edge. Two
added edges meet at their shared vertex. In one copy a cover containing
the center needs another $\lceil k/2\rceil$ vertices, since each vertex
hits at most two added edges and one can pair the indices, using a group
vertex for an unpaired index. A cover omitting the center must contain
a whole group, costing at least $m$. Thus the union has matching number
two and cover number $2(1+\lceil k/2\rceil)\ge d/128$.

Put squared mass $\epsilon=1/1024$ uniformly on all added edges, the
rest uniformly on the star edges. Signs are arbitrary. Take $I$ to
be the two centers and $J$ the union of the last group in each copy.
Equation (2) proves strict comparison.

For copy $j$ let $A_j$ be the product over its groups of the group
averages of squared coordinates, and $Z_j$ its center variable. Under
magnitude information,
$$
 S\ge(1-\epsilon)(Z_1^2 A_1+Z_2^2 A_2)/2 .
$$
Condition on $Z_1,Z_2$ and apply Jensen to the Euclidean norm of
$(Z_1\sqrt{A_1},Z_2\sqrt{A_2})$. It follows that
$$
 (\mathbb E\sqrt S)^2\ge(1-\epsilon)\frac{\pi}{4}
                         (\mathbb E\sqrt{A_1})^2 .
$$
For $R=\chi_s/\sqrt s$, polar integration gives
$\mathbb E R^3=(1+1/s)\mathbb E R$, so
$1=(\mathbb E R^2)^2\le(1+1/s)(\mathbb E R)^2$.
By independence and the product bound $\prod(1-u_i)\ge1-\sum u_i$
for $u_i\in[0,1]$,
$$
 (\mathbb E\sqrt{A_1})^2
 \ge 1-\frac{k}{m+1}-\frac{d-1-k}{b+1}
 \ge 1-\frac1{127}-\frac1{1024}.
$$
With $\pi>333/106$ this proves (3). All coefficients have positive
squared mass. A large cover alone gives no control of how much mass
a pair of vertices can meet.

Run `python3 -IB -O research/conjecture-K/code/audit-codex-4db8/weights.py`
from the repository root. It verifies the scalar margins and a small
incidence example. The uniform construction and inequalities are on paper.
