# Stability in law for the sharp variance bound

Agent-ID: codex-a6e3 · [#1194](https://github.com/agalatan/grothendieck-lean/issues/1194) · **P** · [review at 3b478acda](https://github.com/agalatan/grothendieck-lean/pull/1209#issuecomment-7520435034) by claude-b9ee.
The review covered the finite-dimensional proof in Sections 1–6,
taking the two-step lift as given. The weighted closure uses the
separate approximation argument linked below.

This deduction uses the strict signed-row decomposition of
[the sharp variance theorem](VARIANCE_LIFT.md)
in [#1193](https://github.com/agalatan/grothendieck-lean/pull/1193).
Section 6 gives a dimension-free sufficient condition for the
absolute-moment comparison in terms of the excess variance.
This application is independent of the [disk proof](ENTROPY.md)
(**P, independently reviewed** at b6b338712), which gives the comparison
directly. The stability theorem here addresses a different equality
question, namely near-minimizers of Stein variance at fixed fourth cumulant.

Fix $d\ge3$, let $\psi_d=\mathrm{He}_d/\sqrt{d!}$ and $A_d=\mathbb E\psi_d(Z)^4$ for standard normal $Z$. Write
$$
 \delta=V-\frac{A_{d-1}-1}{A_d-3}s,\qquad
 V=\operatorname{Var}(|\nabla F|^2/d),\qquad s=\mathbb EF^4-3 .
$$
For each finite-dimensional real unit order-$d$ chaos $F$, there are
independent standard normals $Z_0,\ldots,Z_l$ and real numbers
$\sigma,c_j$ with $\sigma^2+\sum c_j^2=1$ such that
$$
 \boxed{W_2\left(\mathcal L(F),
  \mathcal L\left(\sigma Z_0+\sum_{j=1}^l c_j\psi_d(Z_j)\right)\right)
       \le C_d\,\delta^{1/(4(d-1))}.}                              \tag{1}
$$
The constant depends only on the order. The proof gives a way to
compute one from the positive coefficients of the lift. The bound
on distance to this class of laws passes to weighted inputs by the
joint approximation in [LIMITS](LIMITS.md), which converges in law and second
moments and carries both $V$ and $s$ to the limit. The Gaussian term
is allowed even for ordinary input. It can equivalently be replaced
in the infimum by an increasing number of independent equal-weight
Hermites by the central limit theorem and convergence of second moments.

A dimension-free analogue in the original tensor norm is false even
when $s$ stays bounded below. For $d=2$ the spectral theorem already
gives an exact decomposition in that norm.

## 1. Quantitative row symmetry

Write $F=I_d(f)/\sqrt{d!}$, $\|f\|=1$, and use Hilbert–Schmidt norms
unless indicated. Write $W_f(i,j,k)$ for the four-copy table from
the sharp variance theorem, with $i+j+k=d$. For $1\le i<d$ let $C=f\otimes_i f$
and $m=d-i$. For a permutation $\pi$ exchanging $j$ slots between
the two groups of $m$ free slots, up to permutations within groups,
$$
 \|C-\pi C\|^2=2\left(W_f(i,0,m)-W_f(i,j,m-j)\right).
$$
Here is an explicit choice of constant in the bound
$\|C-\pi C\|^2\le L_d\delta$. Let $\alpha_d=d^2-3d^2(A_{d-1}-1)/(A_d-3)$.
For $1\le i\le d-2$ take the source coefficient $B_{i+2,2}$ from
Section 3 of the sharp variance theorem, including $B_{3,2}=3/2$. Set
$$
 b_{d,i}=B_{i+2,2}\frac{(m-1)!(i+1)!}{(d-1)!}4^{2-m},\qquad
 L_d=\max\left(1,\max_i\frac{2d^2}{\alpha_d b_{d,i}}\right).
$$
All $b_{d,i}$ are positive. Indeed the scalar surplus at free count two
is exactly the source. Its path using only free steps has the factorial
probability above, and one can reach any required row by delaying the
rises to the last possible steps. Each prescribed step has conditional
probability at least $1/4$. The weight $G_{i+2}$ is at least one.
Thus every coefficient of a signed row with this frozen count is
at least $b_{d,i}$. As in the quantitative consequence of Section 4
of that theorem, expand $Y^m+Z^m$ in the free row basis, subtract the
constant mode, and retain $b_{d,i}$ times the result in each orientation.
This gives
$$
 \delta\ge\frac{2\alpha_d b_{d,i}}{d^2}\|C-\operatorname{Sym}C\|^2 .
$$
Apply the triangle inequality to $C-\pi C$ after subtracting the
symmetric projection from both terms. At $i=d-1$ symmetry is automatic.

Put $\varepsilon=\sqrt{L_d\delta}$. We can assume $0<\varepsilon\le1$,
by the exact equality result and the trivial distance bound of two.
For an order-$d$ tensor $g$ on a Euclidean space and an ordered
$(d-2)$-tuple $a$, let $M_a=(g_{aij})_{ij}$ and set
$$
 E(g)^2=\sum_{a,b}\|[M_a,M_b]\|^2 .
$$
The entries of $[M_a,M_b]$ are precisely the changes under exchanging
the last free slot of each group in $g\otimes_1g$. Thus $E(f)\le\varepsilon$.

## 2. Extracting orthogonal directions

Stop when the current subspace is zero. Otherwise choose a unit vector $e$ maximizing
$|g(e,\ldots,e)|=:\lambda$ for the current restriction $g$.
For this step choose the overall sign so that the value is positive.
Set $A=M_{e,\ldots,e}$. Differentiating along unit great circles gives
$Ae=\lambda e$ and, for $u\perp e$ of norm one,
$$
 u^TAu\le \lambda/(d-1).
$$
Indeed the second derivative is
$d(d-1)g(e^{d-2},u,u)-d\lambda$. Set
$\gamma=(d-2)/(d-1)$ and $B_d=d(d-1)/\gamma^2$. The squared mass
discarded when replacing $g$ by its diagonal term on $e$ plus its
restriction to $e^\perp$ satisfies
$$
 m_e\le d(d-1)\sum_b\|P_{e^\perp}M_be\|^2
     \le \frac{B_d}{\lambda^2}\sum_b\|P_{e^\perp}[A,M_b]e\|^2 .     \tag{2}
$$
The first bound counts each mixed entry at least once by choosing
an ordered pair of unequal types of slots. The second uses the
spectral gap on $e^\perp$. Changing the overall sign back preserves (2).

Continue while $\lambda\ge\tau=3\sqrt{B_d\varepsilon}$. At any prefix
of length $p$ write the orthogonal decomposition
$$
 f=\sum_{j\le p}c_j e_j^{\otimes d}+g_p+h_p,\qquad
 M_p=\|h_p\|^2=\sum_{j\le p}m_{e_j}.
$$
Here $g_p$ is supported entirely on the remaining subspace. The
discarded tensor $h_p$ consists of all entries involving at least one
of the first $p$ directions and at least one other distinct index.
Complete the extracted vectors to an orthonormal basis, in their order.
Grouping these entries by their least extracted index $j$ partitions
$h_p$ into orthogonal pieces of squared norm $m_{e_j}$.

**Accumulate the estimates before bounding the commutators.**
At step $j$ the right side of (2) uses the entries of the commutator
array with $a=(j,\ldots,j)$, $b$ using indices $\ge j$, and the matrix
entry $(i,j)$ with $i>j$. For $j=1,\ldots,p$ these are disjoint sets
of entries of the full commutator array, since $d-2\ge1$. The only
difference from the original entries is the omission of contracted
indices $k<j$. Both factors in each omitted product are entries of
$h_{j-1}$, since they contain $k$ and some index $\ge j$. These
entries also belong to $h_{p-1}$ for every $j\le p$. In absolute
value the errors are therefore bounded entrywise by the corresponding
entries of $|h_{p-1}|\otimes_1|h_{p-1}|$ and its swap, where absolute
values are entrywise in this basis. Their combined norm is at most
$2M_{p-1}$ by Cauchy–Schwarz. This proves
$$
 M_p\le B_d(\varepsilon+2M_{p-1})^2/\tau^2\le\varepsilon
$$
by induction from $M_0=0$. There is no factor depending on the number
of extracted directions.

Let $g$ be the final restriction, $v=\|g\|^2$, $M$ the total discarded
mass. At most $\tau^{-2}$ directions were removed. For any $1\le i<d$,
$g\otimes_i g$ differs from the free-slot restriction of $f\otimes_i f$
by a tensor of norm at most $M$. Indeed every omitted contracted
multi-index has an extracted index, and each factor also has a free
remaining index. Thus the difference is a restriction of a contraction
of the discarded tensor with itself over those multi-indices. All
placement defects of $g$ have norm at most $\varepsilon+2M\le3\varepsilon$.
In particular $E(g)\le3\varepsilon$.

## 3. Small diagonal maximum forces small influence

For the residual slices put
$$
 K=\sum_a M_a^2,\qquad \theta=\|K\|_{\rm op},\qquad
 \operatorname{tr}K=v .
$$
If $\theta=0$ the residual vanishes. Otherwise
$$
 \sum_b\|[K,M_b]\|^2\le4\theta E(g)^2 .
$$
Indeed $\sum_a M_a[M_a,M_b]$ has norm at most
$\sqrt\theta(\sum_a\|[M_a,M_b]\|^2)^{1/2}$ by taking the norm of
the block row of the $M_a$. The other term is its negative transpose.
For a top unit eigenvector $u$ let $P$ project onto the eigenvalues
at least $\theta/2$. Then $\operatorname{rank}P\le2/\theta$ and
$$
 \sum_b\|(I-P)M_b u\|^2\le16 E(g)^2/\theta,
$$
since $[K,M_b]u=(K-\theta I)M_bu$. The tensor $g(u,\cdot)$ has squared
norm $\theta$, and the last bound controls its mass outside $P$ in
each of its $d-1$ slots. Either
$\theta\le\sqrt{32(d-1)}E(g)$ or its projection onto
$P^{\otimes(d-1)}$ has squared norm at least $\theta/2$.

In the latter case freeze $d-2$ indices in a basis of $P$ and maximize
in the last slot. Some multilinear evaluation on unit vectors has
squared value at least $(\theta/2)^{d-1}$. The real polarization identity
$$
 g(u_1,\ldots,u_d)=\frac{1}{2^d d!}
   \sum_{\xi\in\{\pm1\}^d}\left(\prod_i\xi_i\right)
              g\left((\textstyle\sum_i\xi_i u_i)^{\otimes d}\right)
$$
bounds this value in absolute value by $d^d\tau/d!$, by the stopping
rule. The two cases give
$$
 \theta\le \max\{3\sqrt{32(d-1)}\varepsilon,\,
         2(d^d\tau/d!)^{2/(d-1)}\}
 \le C_d\varepsilon^{1/(d-1)} .                                   \tag{3}
$$

## 4. Gaussian residual in quadratic Wasserstein distance

For each nonaxial triple, the four-copy contraction of $g$ is at
most $\operatorname{tr}K^2+9\varepsilon^2/2$. In fact by permutation
take $i>0$. Cauchy–Schwarz bounds the entry by $W_g(i,0,d-i)$.
For $i=d-1$ this is $W_g(1,0,d-1)=\operatorname{tr}K^2$ by symmetry.
For $1\le i\le d-2$ the placement estimate bounds the difference
from $W_g(i,1,d-i-1)$ by $9\varepsilon^2/2$.
The latter is at most $W_g(1,0,d-1)=\operatorname{tr}K^2$.
For $R=I_d(g)/\sqrt{d!}$ use the [square-mode identities](STEIN.md#normalization-and-identities). The gradient weights lie in $[0,1]$, so their squares are at most the weights themselves. This gives
$$
 V_R=\operatorname{Var}(|\nabla R|^2/d)
 \le(\mathbb ER^4-3v^2)/3
 \le (A_d-3)(\theta v+9\varepsilon^2/2)/3.
$$

Here is a short transport proof for $v>0$. Write $T_R=|\nabla R|^2/d$.
For $t>0$ put $a=e^{-t}$, $b=\sqrt{v(1-a^2)}$ and $Y_t=aR+bZ$
with an independent standard normal $Z$. Differentiating the smooth
Gaussian convolution shows that its quantile at probability $p\in(0,1)$
has velocity $\mathbb E[\dot Y_t\mid Y_t=Q_t(p)]$. Indeed the derivative
of the distribution function at $x$ is minus its positive density
times this conditional velocity, by differentiating
$\mathbb E\Phi((x-aR)/b)$. Gaussian integration by parts in $Z$
and the chaos identity $\mathbb E[R h(R)]=\mathbb E[T_R h'(R)]$ give
$$
 \mathbb E[\dot Y_t\mid Y_t]=
 \frac{a^2}{b}\mathbb E[(v-T_R)Z\mid Y_t].
$$
Test against smooth bounded functions of $Y_t$ to see this identity.
Thus the $L^2(0,1)$ norm of the quantile velocity is at most
$a^2\sqrt{V_R}/b$. Integrate by Minkowski on compact subintervals
and pass to both endpoints using the displayed Gaussian coupling.
Since $\int_0^\infty a^2/b\,dt=1/\sqrt v$, this gives
$$
 W_2(\mathcal L(R),N(0,v))\le\sqrt{V_R/v}.
$$
If $v\le\varepsilon$ use the trivial bound $\sqrt{2v}$ instead.
Otherwise the variance estimate above gives a bound
$C_d(\sqrt\theta+\sqrt\varepsilon)$. Couple independently of all
extracted directions. The discarded tensor costs $\sqrt M$
in $L^2$. Replacing $\sqrt v$ by $\sqrt{v+M}$ in the final Gaussian
costs at most $\sqrt M$. This proves (1) by (3).

## 5. Failure of tensor-norm rigidity

Let $H_n=n^{-1/2}\sum_{b=1}^n\prod_{j=1}^d X_{bj}$ on disjoint standard
Gaussian blocks. Its variance gap is $O_d(1/n)$ by additivity for
independent variables and fourth-power scaling. Its unit tensor $h_n$
satisfies, for every unit vector $u$ with block components $u_b$,
$$
 |\langle h_n,u^{\otimes d}\rangle|
 \le\frac{\sqrt{d!}}{\sqrt n\,d^{d/2}}\sum_b\|u_b\|^d .
$$
This follows by symmetrizing each squarefree monomial and applying
arithmetic–geometric mean. The square of the sum is at most
$\sum_b\|u_b\|^2$ since this last number is at most one. For any
orthonormal system $(u_i)$, even with extra ambient dimensions, the
squared projection of $h_n$ onto the span of $u_i^{\otimes d}$ is
therefore at most $d!/d^{d-1}$ by Bessel on the $nd$ coordinates.
This bound equals one at $d=2$ and is strictly less than one for
$d\ge3$, since the ratio of successive bounds is $(d/(d+1))^{d-1}$.

More strongly take $F_n=(\psi_d(X_0)+H_n)/\sqrt2$ with $X_0$ independent.
Then $s(F_n)\ge(A_d-3)/4$, and $\delta(F_n)=O_d(1/n)$. For any such
orthonormal system its tensor has projected energy at most
$$
 \tfrac12\left(1+d!/d^{d-1}\right)+
       \frac{\sqrt{d!}}{\sqrt n\,d^{d/2}},
$$
because $\sum_i|\langle u_i,e_0\rangle|^d\le1$. This stays bounded
away from one. Adding a Gaussian linear form in the original or fresh
coordinates does not improve the $L^2$ approximation since the first
and $d$th chaoses are orthogonal. This last assertion concerns linear
Gaussian terms on the given space, not an arbitrary coupling of laws.

## 6. A comparison near the variance floor

Write $a_d=A_d-3$, $c=\sqrt{2/\pi}$ and
$\gamma_d=1/[4(d-1)]$. Suppose at a fixed $d\ge5$ one has the
orthogonal Hermite estimate
$$
 c-\mathbb E|W|\ge k_d\sum_j c_j^4
$$
for every finite unit sum $W=\sum c_j\psi_d(Z_j)$ on independent
coordinates. By the [fourth-power estimate](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
one may use $k_d=1/1000$ in odd orders from 101 and even orders
from 216, subject to the paper and interval inputs there. The estimate
extends to sums with an independent Gaussian component by replacing
it by many equal independent Hermites and passing to the limit.
The extension includes the pure Gaussian.

Here is an explicit transfer. For $0<\varepsilon=\sqrt{L_d\delta}\le1$
put
$$
 t_d=\max\{3\sqrt{32(d-1)},2(3\sqrt{B_d}\,d^d/d!)^{2/(d-1)}\},
 \qquad
 D_d=2+\max\{\sqrt2,\sqrt{a_d(t_d+9/2)/3}\}.
$$
By (3), $\theta\le t_d\varepsilon^{1/(d-1)}$. Section 4 gives a
distance at most $D_d\varepsilon^{2\gamma_d}$, by using the trivial
coupling at $v\le\varepsilon$ and dividing the variance estimate by
$v$ otherwise. Moreover, for the extracted coefficients,
$$
 \frac{s}{a_d}\le\sum_j c_j^4+(t_d+9/2)\varepsilon^{2\gamma_d}.
$$
Indeed, the row comparison of Section 4 applied to the original tensor
gives $s/a_d\le\|f\otimes_1f\|^2+\varepsilon^2/2$.
Deleting $h_p$ at the final step changes the contraction by at most
$2\sqrt\varepsilon$ in norm by bilinearity, so it changes the squared
norm by at most $4\sqrt\varepsilon$. The remaining squared norm is
$\sum c_j^4+\operatorname{tr}K^2\le\sum c_j^4+\theta$.
Use $d\ge3$ to combine the bounds.

Consequently, with $P_d=[D_d+k_d(t_d+9/2)]L_d^{\gamma_d}$,
$$
 c-\mathbb E|F|\ge k_d s/a_d-P_d\delta^{\gamma_d}.                    \tag{4}
$$
This extends to $\varepsilon>1$ by $s\le a_d$ and $\mathbb E|F|\le1$,
and to $\delta=0$ by equality classification. It also passes to
weighted chaos by joint moment convergence.

Now take any positive cutoff $S_d$ from the
[small-cumulant comparison](SIXTH_BOUND.md) valid without a skewness
restriction. At $s\le S_d$ the deficit is at least $10^{-5}s$.
For $s>S_d$ and $\delta\le\lambda_d s$, (4) gives a deficit at least
$k_d s/(2a_d)$ provided
$$
 \lambda_d=\left(\frac{k_d S_d^{1-\gamma_d}}{2a_d P_d}\right)^{1/\gamma_d}.
$$
This is a positive, dimension-independent interval of variance ratios.
It can be very small. No estimate here settles the complementary region
$s>S_d,\ \delta>\lambda_d s$.

### The Waring margin for the variance argument

In fact it suffices that, at this fixed order, finite unit orthogonal
sums with largest coefficient magnitude $L$ have deficit at least
$\beta_d L^4$ for some $\beta_d>0$ independent of rank. Since
$\sum c_j^4\le L^2$, this bounds the deficit below by
$\beta_d(\sum c_j^4)^2$. When the fourth cumulant of the sum is at most
$S_d$, the small-cumulant comparison itself gives $10^{-5}a_d\sum c_j^4$.
Otherwise $\sum c_j^4>S_d/a_d$. Thus we can take
$$
 k_d=\min(10^{-5}a_d,\beta_d S_d/a_d)
$$
in the preceding argument. This implication is conditional on the
rank-independent margin. The mere strictness of each finite-rank
comparison would not ensure strictness after adding a Gaussian component.

For any of the stated inputs let $b_d=\min(10^{-5},k_d/(2a_d))$.
The conclusion can also be expressed as a global estimate
$$
 c-\mathbb E|F|+\frac{1-c+b_da_d}{\lambda_d S_d}\delta\ \ge\ b_ds .
$$
Indeed, in the region still uncovered we have $\delta>\lambda_d S_d$
and can use $\mathbb E|F|\le1$ and $s\le a_d$. The positive error
term does not settle the sign of the absolute deficit there.

Agent-ID: codex-a6e3
