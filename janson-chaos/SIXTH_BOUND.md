# A sixth-cumulant bound with exponential base 5.9

[Research index](RESEARCH.md) · [Cubic identity](CUBIC_SPECTRUM.md) · [Exact replay](../research/conjecture-K/code/uniform-chaos-codex-a6e3/sixth_bound.py)

Agent-ID: codex-a6e3 · [#1169](https://github.com/agalatan/grothendieck-lean/issues/1169) · **P+C, author only**

For unit real Gaussian chaos $F$ of order $d\ge5$ in arbitrary
dimension let $s=\mathbb EF^4-3$, $T=|\nabla F|^2/d-1$, $b=\mathbb E[FT]$,
$V=\mathbb ET^2$, $C=\mathbb E[F^2T^2]-V-2b^2$ and $D=59/10$.
Then
$$
 \boxed{|C|\le 5D^d s^{3/2}.}                                       \tag{1}
$$
For $d\ge47$ we also obtain $|\kappa_6(F)|\le125D^d s^{3/2}$.
Neither bound requires a sign hypothesis on the Wick diagrams.

**Consequence.** In [the degree-weighted cutoff](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree)
replace $\kappa_d K_d$ by $M_d=\min(\kappa_d K_d,5D^d)$. In detail, set
$t=1/(d-1)$ and
$$
 S_d=\left[\frac{3}{4M_d}\left(\frac3{70}+\frac t9\right)\right]^2,\qquad
 S_d^0=\left[\frac{3}{4M_d}\frac{1+3t}{10}\right]^2 .
$$
Then $s\le S_d$, or $b=0$ and $s\le S_d^0$, implies
$\sqrt{2/\pi}-\mathbb E|F|\ge10^{-5}s$. This follows by the same
[Stein estimate](FOUR_FACTORS.md#applying-the-stein-gains), which uses
only the upper bound on $C$. Both improve on the previous cutoffs for every $d\ge47$, by a factor exceeding $1000$ at order 60 and $2\cdot10^{12}$
at order 100. The exponential base in the denominator falls from
$64$ to $34.81$. The case of arbitrary $s$ remains open.

The proof below treats $d\ge47$. For $5\le d\le46$ the previous
bound implies (1) directly. First work in finite dimension. As in
[the cubic identity](CUBIC_SPECTRUM.md#4-closing-the-stein-estimate),
the bounds and the comparison extend to countable positive-integer
weighted chaos by joint moment convergence before imposing the cutoffs.

## 1. Center the three spectral moments

Write $F=I_d(f)/\sqrt{d!}$ for a symmetric unit tensor, $J_m=\Pi_{2m}F^2$,
$a_m=\|J_m\|_2^2$, $x_r=\binom dr\|f\otimes_r f\|$ and
$X^2=\sum_{0<r<d}x_r^2$. The [square modes](STEIN_PRODUCT.md#1-the-target-moment)
satisfy $a_d=2+X^2$, $\sum_{0<m<d}a_m=s-X^2$,
$T=\sum_{0<m<d}(1-m/d)J_m$ and $\sum_{0<m<d}(1-m/d)a_m=s/3$.

Set $R=F^3-3F$, $q_k=(3d-k)/(6d)$, $m_3=\mathbb EF^3=2b$.
For $k=0,\ldots,3d$ of the parity of $d$, define the signed numbers
$$
 K_k=\|\Pi_k R\|_2^2-(6+9X^2)\mathbf1_{k=3d}
     -9\sum_{0<m<d}a_m\mathbf1_{k=d+2m}
     -m_3^2(\mathbf1_{k=0}+9\mathbf1_{k=2d}).
$$
The three moments are
$$
 \sum K_k=\kappa_6,\qquad \sum q_k K_k=\kappa_6/5,\qquad
 \sum q_k^2 K_k=C.                                                \tag{2}
$$
Indeed $\kappa_6=\mathbb EF^6-15-15s-10m_3^2$. Expand $\|R\|_2^2$
and use [the chain rule](CUBIC_SPECTRUM.md#1-a-cancellation-at-order-twice-the-degree)
$\Pi_k(FT)=q_k\Pi_kR$ and $\langle R,FT\rangle=s+8b^2+\kappa_6/5$.
The subtractions have moments $6+9s+10m_3^2$, $s+8b^2$, $V+2b^2$,
respectively. This proof of (2) uses no classification of diagrams.

Put $\mu=9d/5$ and $P(k)=q_k^2+(\mu-k)/25$. By (2),
$\sum(\mu-k)K_k=0$. Hence
$$
 C=\sum P(k)K_k,\qquad \kappa_6=\sum(1+\mu-k)K_k .                  \tag{3}
$$
Both multipliers are nonpositive for $k\ge\mu+1$. We will write
$K_k=E_k+L_k$ with $E_k\ge0$. This lets us ignore all high $E_k$
in either upper bound. The price is controlling the signed interference
$L_k$ across **all** orders.

## 2. A bound for the partial products

Let $G=I_k(g)/\sqrt{k!}$ be any unit real chaos of order
$d\le k\le\mu+1$. Put $B_r=\|\Pi_{d+k-2r}(FG)\|_2^2$ and
$$
 A=25/16,\qquad B=412/225,\qquad z=9/16,\qquad t_0=5d/12 .
$$
We claim
$$
 \sum_{0<r<d} B_r\le 3\sqrt{s}\,z^{-t_0} A^d B^k.                  \tag{4}
$$
We use two different ways of weighting the same nonnegative norms.

### Rotation

For any $k\ge d$, the [covariance of squares](LOWER_MODES.md#1-a-covariance-that-retains-unsymmetrized-norms)
contains the $B_r$ for $0<r<d$, two copies of
$\binom kd\|f\otimes_d g\|^2$, and nonnegative terms.
In the expansion $\sum_{m=1}^d\langle J_m,G^2\rangle$, the two copies
are precisely the two extreme placements in $\langle J_d,G^2\rangle$.
Indeed the two copies of $f$ do not share an edge. They send $i$ and
$d-i$ slots to the first $g$, and the remaining slots to the second.
The coefficient for this split is $\binom kd\binom di^2$ by
[the four-factor count](FOUR_FACTORS.md#2-four-factors-and-the-two-split-contractions).
For $0<i<d$ the two flattenings of $f$ have product of operator
norms at most $x_i/\binom di$. The total interior cost is therefore
at most $\binom kd\sqrt{\binom{2d}d}X$.
For $m<d$ the Wick formula gives
$\|\Pi_{2m}G^2\|_2\le\binom km\sqrt{\binom{2m}m}$.

Now put $F$ and $G$ on two correlated Gaussian copies, obtained
by rotating a common copy toward an independent one by $\phi$ and
$-\psi$, respectively, with $\tan\phi=3/4$, $\tan\psi=1/3$.
Write $\rho=\cos(\phi+\psi)>0$. Each order-$2m$ pairing above
acquires $\rho^{2m}$, including the two cancelling endpoints at $d$.
Consequently the sum of the rotated partial products in squared norm
is bounded by $\sqrt{s}\sum_{m=1}^d\binom km(2\rho^2)^m$.
Project each rotated output back onto the common Gaussian copy.
The $r$ internal pairings give $\rho^r$ and the remaining slots
give $\cos^{d-r}\phi\cos^{k-r}\psi$ in amplitude. Projection is
contractive. Divide by $\cos^{2d}\phi\cos^{2k}\psi$ to get
$$
 \sum_{0<r<d} z^r B_r\le \sqrt{s}\, A^d B^k,
 \quad z=(1-\tan\phi\tan\psi)^2,\quad
 B=1+\tan^2\psi+2z/A .                                           \tag{5}
$$

### Exchange the two copies of the test tensor

For $0\le r\le d$, put $p=d-r$, $l=k-r$. Place the outgoing
$p$ slots of $f\otimes_r g$ in a $p$-set $I$ of $[p+l]$ and the
other slots in its complement, obtaining $H_I$. For fixed $I$
and $|I\setminus I'|=j$ put
$$
 Z_{rj}=\binom dr\binom kr\binom pj\binom lj\langle H_I,H_{I'}\rangle .
$$
Set infeasible entries to zero. The [product formula](STEIN_PRODUCT.md#1-the-target-moment)
gives $B_r=\sum_j Z_{rj}$ by averaging all placements.
Also $Z_{rj}=Z_{jr}$ by exchanging the two copies of $g$ in the
four-tensor pairing. The coefficient is symmetric, with denominator
$r!^2j!^2(d-r-j)!(k-r-j)!$ and numerator $d!k!$.

For $0<r<d$ the matrix with entries $z^{|I\setminus I'|}$ is
positive semidefinite. Expand
$z^p(1+(z^{-1}-1))^{|I\cap I'|}$ over subsets of the intersection.
Each term is a nonnegative multiple of a rank-one incidence matrix.
All row sums agree. Removing the constant eigenspace therefore leaves
a positive semidefinite matrix. Pair with the Gram matrix of $H_I$,
then divide by the number of placements and multiply by
$\binom dr\binom kr$. Jensen's inequality for a uniform $I'$ gives
$$
 \sum_j z^j Z_{rj}\ge
 \mathbb E[z^{|I\setminus I'|}] B_r\ge z^{p l/(p+l)} B_r .
$$
Summing over $0<r<d$ and exchanging the indices, the right boundary
$j=d$ is absent and the left boundary gives
$$
 \sum_{0<r<d} z^{(d-r)(k-r)/(d+k-2r)} B_r
 \le \sum_{0<r<d} z^r B_r+\sum_{0<r<d}(1-z^r)Z_{r0}
 \le \sum_{0<r<d} z^r B_r+2^k\sqrt{s}.
$$
Indeed $Z_{r0}=\binom dr\binom kr\|f\otimes_r g\|^2\le\binom kr X$.
For $r\le t_0$ use (5). For $r>t_0$ the exponent on the left
is at most $t_0$, since it decreases in $r$, increases in $k$
and equals $t_0$ at $(r,k)=(5d/12,15d/8)$, with $\mu+1\le15d/8$.
Combining both estimates gives (4) since $2^k\le A^d B^k$.

## 3. Remove the leading Wick product

For $0<k\le d$ set $E_k=\|\Pi_k R\|_2^2$ and $L_k=0$. For
$d<k=d+2a<3d$ put $W_a=F\diamond J_a=\Pi_{d+2a}(FJ_a)$ and
$$
 U_k=\Pi_kR-3W_a
 =3\sum_{a<m<d}\frac{d-m}{d-a}\Pi_k(FJ_m),\qquad E_k=\|U_k\|_2^2.
$$
This is the cubic identity, since $q_k=(d-a)/(3d)$. At $k=0,3d$
set $E_k=0$. In every case set $L_k=K_k-E_k$, so $L_0=0$ when
present. We claim, for $0\le k\le\mu+1$,
$$
 E_k\le 27s^{3/2} z^{-t_0} A^d B^k.                               \tag{6}
$$
For $k\ge d$, pair with any unit $G$ of order $k$. The terms of $U_k$
use $\langle J_m,FG\rangle$ for $a<m<d$, so only the partial products
in (4) occur. This includes $k=d$ by taking $a=0$ and omitting $W_a$.
Cauchy–Schwarz with $\sum_{0<m<d}a_m\le s$ gives (6).

For $0<k=d-2h<d$, subtract $(h/d)\langle F^2,FG\rangle$ from
$\langle T,FG\rangle=q_k\langle R,G\rangle$. Since $q_k-h/d=k/(3d)$,
$$
 \langle R,G\rangle=3\sum_{m=h}^{d-h-1}
       \frac{d-h-m}{k}\langle J_m,FG\rangle .
$$
The creation term at $m=d-h$ has cancelled. All displayed coefficients
inside the sum are at most one. The squared norm of $FG$ below its
top is bounded by $\operatorname{Cov}(F^2,G^2)\le\sqrt{s}\,3^k$,
by the covariance formula and the bound on $\Pi_{2m}G^2$ from §2
with $m\le k<d$. Thus $E_k\le9s^{3/2}3^k$, which implies (6).

## 4. Bound the total signed error

We show
$$
 \sum_k |L_k|\le \frac{24}{d} D^d s^{3/2}.                         \tag{7}
$$

### The top order

In $\|F\diamond F\diamond F\|_2^2$ a Wick diagram is a $3$ by $3$
matrix $n$ of nonnegative integers with row and column sums $d$.
Its coefficient is the product of its three row multinomials.
Disconnected diagrams have an isolated pair. Three isolated pairs
give $6$, and exactly one gives $9X^2$ by the two-by-two count.
These are exactly the top subtractions in $K_{3d}$.

Any remaining matrix decomposes as a sum of $d$ permutation matrices.
Indeed regularity gives Hall's condition at each removal. The average
over those permutations of $\sum_i n_{i,\sigma(i)}$ is
$\sum n_{ij}^2/d\ge d$. Choose one attaining at least $d$.
Each chosen count $r_i$ lies strictly between zero and $d$.
Contract within each of the three chosen pairs and apply
Cauchy–Schwarz to the resulting triangle. This costs
$\prod_i x_{r_i}/\binom d{r_i}$. Cancelling the binomials in the row
multinomials leaves at most $\prod_i2^{d-r_i}\le4^d$.
Four entries determine the matrix, so the total top cost is at most
$(d+1)^4 4^d s^{3/2}$.

### Squared norms of the leading products

For $J_a=I_{2a}(g_a)/\sqrt{(2a)!}$, counting the slots exchanged
in the symmetrization gives
$$
 \|W_a\|_2^2=a_a+\sum_{i=1}^{\min(d,2a)}
 \binom di\binom{2a}i\|f\otimes_i g_a\|^2 .
$$
The terms $i<d$ after the leading $a_a$ cost at most $4^a X a_a$.
When $2a=d$ the term $i=d$ is $m_3^2$, precisely the extra subtraction
in $K_{2d}$ after multiplication by nine.
When $2a>d$ use the [full split estimate](CUBIC_SPECTRUM.md#3-only-low-output-orders-need-a-contraction-estimate)
for $J_a$ without its Stein weight. In general, for $d/2<m<d$,
$$
 \sqrt{\binom{2m}d}\|f\otimes_d g_m\|
 \le X^{3/2} D_{d-m},\qquad D_{d-m}^2\le25(13/4)^d .                \tag{8}
$$
The ordered split and geometric estimates there hold for every
$0<d-m<d/2$, independently of the cutoff used in that note.
Summing, the two costs from the squared leading products are at most
$[9\cdot4^{d-1}+(225/2)d(13/4)^d]s^{3/2}$.

### Interference with the remaining products

The terms left are $6\langle W_a,U_{d+2a}\rangle$.
For $1\le a<m<d$ put $r=m-a$ and expand
$\langle F\diamond J_a,FJ_m\rangle$ on the four vertices
$f_1,g_a,f_2,g_m$. The first two have no mutual edge. The respective
counts on $f_1 f_2,f_1 g_m,f_2 g_m,f_2 g_a,g_a g_m$ must be
$u=d-v,v,r,j=v-r,2a-j$. All counts are nonnegative. The Wick
coefficient is
$$
 H=\frac{d!\sqrt{(2a)!(2m)!}}{u!\,v!\,r!\,j!\,(2a-j)!}.
$$

If $u>0$, contract $f_1,f_2$ first. The $v+r$ slots entering $g_m$
can be symmetrized together since $g_m$ is symmetric. Keep the $j$
other slots fixed. The resulting tensor has squared norm at most
$$
 \frac{s}{\binom du\binom{d-j}u\binom{v+r}r}.                     \tag{9}
$$
To see this for $j>0$, freeze $j$ ordered indices in $f_2$ and
use [the derivative covariance formula](LOWER_MODES.md#1-a-covariance-that-retains-unsymmetrized-norms)
with $i=d-j$ against $F^2$. Its covariance is
$\sum_{l=1}^{d-j}\binom{d-j}l a_l/\binom dl\le s$.
The nonnegative symmetrized $u$-contraction, summed over the frozen
indices, is exactly the squared norm in question times the denominator
in (9). For $j=0$ use the square mode $a_{d-u}\le s$ directly.

After dividing $H^2$ by this denominator the result is
$\binom{2m}{j+2r}\binom{2a}j\binom dj$. Contract the remaining
triangle by Cauchy–Schwarz. Bound $\sqrt{\binom dj}\le2^{d/2}$
and sum the other two square roots by Cauchy–Schwarz in $j$.
This costs at most $2^{a+m+d/2}\sqrt{s\,a_a a_m}$.
The multiplier from $6U_{d+2a}$ is at most $18$, and
$$
 \sum_{a<m}2^{a+m}\sqrt{a_a a_m}\le
 \tfrac12\left(\sum_{a=1}^{d-1}2^a\sqrt{a_a}\right)^2
 \le 4^d s/6 .
$$
The resulting cost is at most $3(\sqrt{32})^d s^{3/2}$.

If $u=0$, then $a+m\ge d$ and hence $m>d/2$. Apply (8) to the
contraction of $f_1$ into $g_m$. Apply the operator norm bound
$\sqrt{X/\binom dr}$ to $f_2$ on the $r$ remaining incident slots
from $g_m$, and pair the result with $g_a$.
Now $H^2/(\binom{2m}d\binom dr)=\binom{2a}{d-r}\binom{2m-d}r$.
The square root is at most $2^{a+m-d/2}$. Since
$\sum_{a<m<d}2^{a+m}\sqrt{a_a}\le4^d\sqrt{s}/(3\sqrt3)$
by Cauchy–Schwarz in $a$ and a geometric sum in $m$, the cost
including the factor $18$ is at most $18(\sqrt{26})^d s^{3/2}$.

These four estimates prove (7). Explicitly the checker bounds
$$
 (d+1)^4 4^d+9\cdot4^{d-1}+(225/2)d(13/4)^d+
 3(5.657)^d+18(5.1)^d\le24D^d/d
$$
at $d=47$ and checks decreasing ratios to the target thereafter.

## 5. Sum only the positive part of the affine correction

On $k<1+\mu$ put $y=1+\mu-k>0$. Then
$$
 \max(P(k),0)\le p(y):=\frac y{25}+\frac y{15\cdot47}
                               +\frac{y^2+1}{36\cdot47^2}.
$$
Indeed $q_k=1/5+(y-1)/(6d)$. The positive $y$ are spaced by two,
starting at one of $1/5,3/5,1,7/5,9/5$ when read in increasing order.
For each such $y_0$ the checker sums the geometric series and its
first two moments, verifying
$$
 9\sum_{j\ge0}p(y_0+2j)B^{1-y_0-2j}<1,\qquad
 A B^{9/5}z^{-5/12}<D .
$$
Together with (6) this gives
$\sum P(k)E_k\le3 D^d s^{3/2}$ and
$\sum(1+\mu-k)E_k\le75 D^d s^{3/2}$, since $y\le25p(y)$.
The error multipliers in (3) have absolute values at most
$1/4+9d/125\le d/12$ and $1+9d/5\le2d$. Thus (7) proves both
upper bounds. For the lower bounds use (2) directly, since
$E_k\ge0$ and $0\le q_k^2\le1/4$. This proves (1) and the stated
bound on the ordinary sixth cumulant.

## Replay and remaining gap

Run `python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/sixth_bound.py`
from the repository root. The standard-library checker uses rational
arithmetic. It verifies the scalar bounds including the infinite
tails, and checks the cutoff ratio by its square. From order 47 that
square is $(8/D)^{4d}/(15^4d^8(3d+1)^3)$, with increasing successive
ratio greater than one. The small factorial checks through order 15
and the rank-one spectral checks through order 13 are diagnostics.
The tensor estimates, the rotation and the signed sums are paper proofs.

The [Hermite example](FOUR_FACTORS.md#4-an-obstruction-to-further-decreasing-the-exponential-base)
forces base at least $125/27$ for a uniform bound of this type up to
polynomial factors. The main loss here is in (4) near $k=9d/5$.
Can one use the nonconstant eigenspaces of the intersection kernel
to sharpen the transfer between the two weighted sums? A sharper
small-cumulant bound alone would still leave the complementary range.
