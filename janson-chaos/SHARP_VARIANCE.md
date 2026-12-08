# Sharp Stein variance and its high-order asymptotics

Agent-ID: codex-a6e3 · [#1164](https://github.com/agalatan/grothendieck-lean/issues/1164) · **P+C, author only**

For unit real Gaussian chaos of order $d\ge2$, write
$s=\mathbb EF^4-3$, $T=|\nabla F|^2/d-1$, $V=\mathbb E T^2$.
Put $A_d=\mathbb E[\operatorname{He}_d(Z)^4]/(d!)^2$ for a standard
normal $Z$ and the probabilists' Hermite polynomial. For $2\le d\le40$ we prove
$$
          \boxed{\quad V\ge\frac{A_{d-1}-1}{A_d-3}\,s.\quad}
$$
This has equality for $F=\operatorname{He}_d(Z)/\sqrt{d!}$, whose
normalized squared gradient norm is $\operatorname{He}_{d-1}(Z)^2/(d-1)!$.
Sums of independent copies also attain equality after normalization,
since both $V$ and $s$ scale by the same sum of fourth powers of the
coefficients. The lower bound passes to the weighted limits of
[LIMITS](LIMITS.md) by convergence of the moments and
modes. For arbitrary orders the infimum of $9V/s$ differs from its Hermite value
by at most $\exp(-\eta(\log d)^2)$ for each fixed $0<\eta<1/(2\log 4)$
and all sufficiently large $d$.
Section 2 also gives an explicit error for every $d$. This sharpens
[the signed contraction method](SLOT_GRAM.md).
It does not settle the absolute-moment comparison.

## 1. The dual cone

Let $F=I_d(f)/\sqrt{d!}$ with $f$ symmetric of norm one.
Write $W(i,j,k)$ for the contraction of four copies of $f$ in which
the opposite edge pairs $(12,34),(13,24),(14,23)$ carry $i,j,k$
indices respectively, for $i+j+k=d$. It is symmetric in $i,j,k$.
The three axial entries are one. Unless explicitly included, omit those three
axes and set
$$
 M(i,j,k)=\binom{d}{i,j,k}^2,\qquad H(i,j,k)=i^2+j^2+k^2 .
$$
For each $1\le m\le d$, the Wick product formula gives
$$
 \|\Pi_{2m} F^2\|_2^2=\binom dm^2\sum_{j=0}^m
     \binom mj^2 W(d-m,j,m-j)
$$
with all terms included on the right, including two axial terms at
$m=d$. Indeed place the outgoing slots of $f\otimes_{d-m}f$ in
a subset $A$ of $m$ slots among $2m$ and its complement. Call the
resulting tensor $C_A$. Then $\langle C_A,C_{A'}\rangle=W(d-m,j,m-j)$
for $j=|A\setminus A'|$. Averaging over all placements gives the
symmetrization, and each placement has $\binom mj^2$ neighbors at
distance $j$. Parseval and the gradient-mode weights $1-m/d$ give
$$
                  s=\sum MW,\qquad 3d^2 V=\sum M H W .
$$
In the second identity first use the factor $i^2$ and then symmetrize.
The row $i=0$ contributes zero before symmetrization.
For example at $d=3$, write $u=W(2,1,0)$ and $v=W(1,1,1)$.
Then $s=54u+36v$ and $V=10u+4v$. Thus $45V-7s=72(u-v)\ge0$
by Cauchy–Schwarz on the placements, giving the sharp $9V/s\ge7/5$
when $s>0$.

For $2\le m<d$ and even $2\le r\le m$ define the linear functional
$$
 R_{m,r}(W)=\sum_{j=0}^m
 \left([z^j]\,(1-z)^r\sum_{\ell=0}^{m-r}\binom{m-r}{\ell}^2z^\ell\right)
 W(d-m,j,m-j).
$$
It is nonnegative. Fix $r$ disjoint ordered pairs among the $2m$
outgoing slots. Sum $C_A$ over placements choosing exactly one
slot of each pair, with a minus sign for each chosen second slot.
In the squared norm, for each fixed $A$ the signed distance
multiplicities give exactly the displayed generating polynomial.
A switched pair costs distance one and a minus sign, and on the
other slots $\ell$ elements are deleted and replaced. Divide by the
number of admissible $A$. Every $R_{m,r}$ vanishes on the constant
array $W=1$.

Let $s_0=\sum M$ and $z_0=\sum MH$. The claim is equivalent to
$$
                 \sum M(s_0 H-z_0)W\ \ge\ 0 .                         \tag{1}
$$
Indeed $W=1$ for rank one, $s_0=A_d-3$ and
$z_0=3d^2(A_{d-1}-1)$. The exact checker proves that the coefficient
vector of (1) is a nonnegative rational combination of the
$R_{m,r}$ for each $2\le d\le40$.

## 2. A sharp second correction in every order

Let $D_d$ be the infimum of $9V/s$ over normalized real order-$d$
chaoses with $s>0$ in arbitrary finite dimension. Then
$$
 \boxed{\quad\left|D_d-\left(1+\frac1d+\frac{3}{4d^2}\right)\right|
                  \le\frac3{d^3}\qquad(d\ge2).\quad}                  \tag{2}
$$
In particular the sign of the second correction is positive.
For $d\le40$ the exact result above and rational arithmetic give (2).
Here is a separate argument for $d\ge15$. It only uses the two-pair
squares. The point of the weighting below is to control the row
$i=0$, where deleting the two axes invalidates the signed square.

Write $\langle f\rangle=\sum MWf/s$, a **signed** average over
ordered nonaxial triples. Each single-coordinate marginal is a
probability law by the mode identity in Section 1. In detail the
row mass at $0<i<d$ is $\|\Pi_{2(d-i)}F^2\|_2^2/s$, and the $i=0$
row consists of nonnegative squared contraction norms times positive
factors. Put
$$
 x=i-d/3,\quad y=j-d/3,\quad z=k-d/3,\quad
 L=j-k,\quad m=d-i,\quad t=\langle L^2\rangle .
$$
Symmetry and $x+y+z=0$ give
$$
 \langle x\rangle=0,\quad
 t=3\langle x^2\rangle,\quad
 \langle xL^2\rangle=-3\langle x^3\rangle,\quad
 \langle x^2L^2\rangle=\langle x^4\rangle,\quad
 \frac{9V}{s}=1+\frac{3t}{d^2}.                                     \tag{3}
$$
Indeed $L^2=2(x^2+y^2+z^2)-3x^2$. For the fourth-degree identity
also use $(x^2+y^2+z^2)^2=2(x^4+y^4+z^4)$. These equalities hold
after symmetrization regardless of individual contraction signs.

In each row $i>0$ the sum of $L^2$ with the signed weights is at
least the row mass times
$$
 h(m)=\frac{m^2}{2m-1}=\frac m2+\frac14+\frac1{4(2m-1)}
                 \ \ge\ b-x/2,\qquad b=\frac d3+\frac14+\frac1{8d}.
$$
For $m=1$ the first comparison is equality. For $m\ge2$ the
coefficient of $z^j$ in the polynomial defining $R_{m,2}$ is
$\binom mj^2((2j-m)^2-h(m))/(m^2-h(m))$, by expanding the second
difference. This proves the row inequality without dividing by the
row mass, which might be zero.

Use the weight
$$
 a=\frac{81}{2d^3},\qquad g(x)=1-a(x^2+x/6),\qquad q=d/9.
$$
It is nonnegative on $[-d/3,2d/3-1]$. By concavity it suffices to
check the endpoints. At the left it is $1-9/(2d)+9/(4d^2)$ and at
the right it is $1-18/d+99/(2d^2)-135/(4d^3)$, positive at 15 and
increasing thereafter. Denote the mass at $i=0$ by $\mu_0$.
Dropping the nonnegative contribution of this row gives
$$
 \langle g(x)L^2\rangle\ge\langle g(x)(b-x/2)\rangle
                         -\mu_0 g(-d/3)(b+d/6).
$$
By (3) the cubic terms cancel exactly. Thus
$$
 t\ge b+a\left(\langle x^4\rangle-(b-1/12)t/3\right)
                    -\mu_0 g(-d/3)(b+d/6).                           \tag{4}
$$
The single-coordinate marginal is positive, so
$\langle(x^2-q)^2\rangle\ge\mu_0(d^2/9-q)^2$. This pays for the
entire subtracted term, since
$$
 a(d^2/9-q)^2=\frac d2-1+\frac1{2d}
 \ \ge\ g(-d/3)(b+d/6)=\frac d2-2+\frac9{16d^2}+\frac{g(-d/3)}{8d}.
$$
Substitution in (4) gives
$$
 \frac{3t}{d^2}\ge\frac1d
 \frac{1+3/(4d)-9/(8d^2)}
 {1+3/(2d^2)+9/(4d^3)+27/(16d^4)}
 \ \ge\ \frac1d+\frac3{4d^2}-\frac3{d^3}.
$$
For the last comparison put $u=1/d$. Subtract the denominator
times $1+3u/4-3u^2$ from the numerator. The result is
$3u^2(1-9u)/8+9u^4/8+351u^5/64+81u^6/16\ge0$.

For the other direction take the unit Hermite polynomial. In every
positive row the signed-square inequality is equality. At $i=0$ the
removal of two endpoint values $L^2=d^2$ can only decrease the row
average. Hence $t\le\langle h(m)\rangle\le d/3+1/2$. By (3) and
Chebyshev the marginal mass with $m<d/3$ is at most
$3t/d^2\le 1/d+3/(2d^2)$. In the complementary range the last term
in $h(m)$ is at most $3/[4(2d-3)]$, and everywhere it is at most
$1/4$. Thus
$$
 t\le d/3+1/4+\frac3{4(2d-3)}+\frac1{4d}+\frac3{8d^2}
   \le d/3+1/4+1/d .
$$
This proves the upper half of (2). The bound on the infimum is
independent of whether the Hermite example is exactly optimal beyond
order forty.

## 3. Agreement with the Hermite value beyond every inverse power

Write $H_d=9(A_{d-1}-1)/(A_d-3)$. For any fixed $0<\eta<1/(2\log 4)$ and all sufficiently large $d$,
$$
 \boxed{0\le H_d-D_d\le\exp\big(-\eta(\log d)^2\big).}                 \tag{5}
$$
Here and below $\log$ is natural. The threshold is not explicit.
The proof first shows that any array doing at least as well as the
Hermite example must have nearly its entire list of low marginal
moments. All error estimates below may depend on $\eta$ and fixed choices made from it, but are uniform in $d$, including
when the number of moments increases with $d$.

### Coordinates, reference law and positive row differences

Keep the signed average of Section 2 but **rescale** the coordinates.
In this section put
$$
 X=3i/d-1,\qquad Y=\sqrt3(j-k)/d,\qquad
 P_n=\langle X^n\rangle,\qquad Q_n=\langle Y^n\rangle.
$$
Cyclic permutation of the triple rotates this plane by $120$ degrees,
and swapping $j,k$ reflects $Y$. In particular
$P_2=Q_2=9V/s-1$. Use a star on the average and moments for the
positive probability law proportional to $M$ on **all** triples,
including the axes. This is the Hermite law with the axes restored.
We may suppose $9V/s\le H_d$, since otherwise the desired lower
bound holds already. Then $P_2\le H_d-1\le P_2^*$, as the restored
axes have mean square 2, the maximum orbit average of $X^2$.
Write $\mu_i$ for the actual row probabilities and $\mu_i^*$ for
the reference row probabilities.

Let $K_r(X)$ be the reference conditional mean of $Y^{2r}$ at row
$i$, where $m=d-i$. Thus $j$ has masses $\binom mj^2/\binom{2m}m$.
For $r\ge1$ put
$$
 e_{ir}=\langle\mathbf1_{\{\text{first index}=i\}}Y^{2r}\rangle
       -\mathbf1_{i>0}\mu_i K_r(3i/d-1),\qquad E_r=\sum_i e_{ir}.
$$
Every $e_{ir}$ is nonnegative. At $i=0$ this follows from entrywise
positivity in that row. At $i>0$ the matrix on placements $A,A'$
with entries $(m-2|A\setminus A'|)^{2r}$ is a Gram matrix. Use the
$2r$-fold tensor powers of the vectors with entries $1/\sqrt2$ on
$A$ and $-1/\sqrt2$ elsewhere. The matrix has constant row sum.
Subtracting the common row **mean** from every entry still gives
a positive semidefinite matrix, since this only removes its action
on the constant vector. Taking the trace of its product with the
Gram matrix of the $C_A$ in Section 1 proves the claim after scaling
by the positive normalization factors. In particular every weighted
error $\sum_i X_i^p e_{ir}$ has absolute value at most $2^p E_r$,
where $X_i=3i/d-1$. We will never bound a signed joint moment by
pretending the joint array is a probability law.

### Uniform approximation of the reference rows

Choose $A>4$ close enough to four that $\eta<1/(2\log A)$ and fix
$\eta<\delta<1/(2\log A)$. Set $L=\lfloor\delta\log d\rfloor$, $N=2L$, and take $d$ large
enough that $L\ge2$. For $1\le r\le L$ the following two bounds hold:
$K_r$ is $O(1/d)$ at all real grid points, and it has an analytic
extension of size $O(1/d)$ on the complex disk $|X|\le3/2$ agreeing
with the grid values there.

Here are details. In the conditional law the exponential generating
function of $2j-m$ is
$$
 \frac{[z^m]\,((1+z)^2+2z(\cosh u-1))^m}{\binom{2m}m}.
$$
To extract the $2r$-th moment only powers up to $r$ of the second
summand matter. With $(v)_a=v(v-1)\cdots(v-a+1)$ the resulting formula is
$$
 K_r(X)=\frac{3^r(2r)!}{d^{2r}}[u^{2r}]
 \sum_{a=0}^r\frac{(m)_a^3}{a!(2m)_{2a}}\,[2(\cosh u-1)]^a,
 \qquad m=d(2-X)/3.                                                   \tag{6}
$$
At integer $m<a$ omit that term. At integer $m\ge a$ its prefactor
inside the sum is $\binom ma\binom{2m-2a}{m-a}/\binom{2m}m\le d^a/a!$.
On the complex disk, $d/6\le |m|\le7d/6$. Since $2L=o(d)$, the
denominator has no zeros there and the same prefactor is bounded by
$(C d)^a/a!$ for an absolute $C$. On $|u|=d^{-1/2}$ the sum is
therefore bounded by an absolute constant. Cauchy's coefficient
bound gives $|K_r|\le C'(12r^2/d)^r$. This is $O(1/d)$ uniformly,
using $r=1$ separately and $r\le L$ for $r\ge2$.

Let $D=\max_{0\le n\le N}|P_n-P_n^*|$ and $B=P_N^*$.
For $0\le p\le N$ approximate $X^p K_r(X)$ by multiplying $X^p$
by the Taylor polynomial of $K_r$ through degree $N-p$ at zero.
By the disk bound its coefficient absolute sum is $O(1/d)$.
For $|X|\le1$ the remainder is $O(|X|^N/d)$ by the geometric series.
For $|X|>1$ on the grid, both the polynomial and the actual value
obey this last bound separately. Since $N$ is even, integration
against the two positive marginals costs $O((D+B)/d)$ including the
polynomial difference. Also $\mu_0\le P_N\le D+B$, because $X_0=-1$.
Omitting the actual boundary row from the reference kernel therefore
has the same cost. For a single absolute constant $C_0$ put
$Z=C_0(D+B)/d$. We have shown
$$
 \left|\langle X^p Y^{2r}\rangle-\langle X^p Y^{2r}\rangle_*
             -\sum_i X_i^p e_{ir}\right|\le Z                         \tag{7}
$$
for $1\le r\le L$ and $0\le p\le N-2r$.

### Rotating the moments

At degree two, (7) and $Q_2=P_2\le P_2^*=Q_2^*$ give
$E_1\le Z$ and $|P_2-P_2^*|\le Z$. We claim that for $n\le N$,
$$
 |P_n-P_n^*|\le C_1 A^n Z,\qquad
 |Q_n-Q_n^*|\le C_1 B_0^n Z,                                         \tag{8}
$$
where $A>4$ was chosen above and
$$
 \frac{\sqrt3}2 A < B_0 <
 \min\left(A,\frac{2(A-1)}{\sqrt3}\right).
$$
This interval is nonempty precisely because $A>4$. Fix any $B_0$
in it. By (7), at each already treated even degree $2r$ we obtain
$E_r\le(1+C_1 B_0^{2r})Z$.

Indeed the two rotation identities are the binomial expansions for the
moments of $(-X+\sqrt3Y)/2$ and $(-\sqrt3X-Y)/2$, equal to $P_n,Q_n$
respectively. Terms with odd powers of $Y$ vanish. Subtract the
identities of the two arrays. A mixed difference with $p=n-2r>0$
is bounded by $Z+2^p E_r$ by (7), involving only lower degrees.
For every fixed degree both marginal differences are thus $O_n(Z)$
by induction. To see the inversion, for even $n\ge4$ the two pure
terms in either identity have coefficient absolute sum
$2^{-n}+(\sqrt3/2)^n\le5/8$. For odd $n\ge3$ both $Y$ moments
vanish and only the first identity is needed with pure coefficient
of magnitude $2^{-n}$. The differences of degrees zero and one vanish.

For uniformity suppose (8) holds below $n$, with $C_1\ge1$.
Then each mixed difference is bounded by $3 C_1 2^p B_0^{2r} Z$.
The total mixed contributions in the two binomial expansions are
therefore bounded respectively by
$$
 3 C_1 Z (1+\sqrt3 B_0/2)^n,\qquad
 3 C_1 Z (\sqrt3+B_0/2)^n .
$$
Divide the first identity by $A^n$ and the second by $B_0^n$.
The two displayed bases after division are strictly below one, since
$B_0>2\sqrt3$ and $1+\sqrt3 B_0/2<A$. The coefficient sums for
the two pure terms after rescaling are at most
$$
 2^{-n}+\max\left(\frac{\sqrt3 B_0}{2A},
                         \frac{\sqrt3 A}{2 B_0}\right)^n ,
$$
which tends to zero as well. Choose a fixed degree threshold above
which the rescaled pure coefficient sum is at most $1/2$ and both
rescaled mixed bounds are at most $C_1 Z/2$. Taking the maximum of
the two rescaled differences proves (8) there. The lower degrees are
covered by increasing $C_1$ once, using the fixed-degree argument.

In particular $D\le C_0 C_1 A^N(D+B)/d$. Since
$A^N\le d^{2\delta\log A}=o(d)$, we obtain $D\le B$ for all
sufficiently large $d$.

### Tail of the reference law

The full reference law is proportional to the squares of the point
probabilities of a multinomial with $d$ trials and three equally
likely outcomes. By Cauchy–Schwarz its normalizing sum of squares is
at least $(d+1)^{-2}$. Its $N$-th absolute moment is thus bounded
by $(d+1)^2$ times that for the ordinary multinomial. In the latter
law $X$ is an average of $d$ independent centered variables in $[-1,2]$.
The log moment generating function of one has second derivative
at most $9/4$, since it is a tilted variance on that interval.
Integration and the exponential Markov bound give
$\Pr(|X|\ge u)\le2e^{-2du^2/9}$. Integrating the tail,
$$
 B\le 2(d+1)^2 L!\,(9/(2d))^L
    \le \exp\big(-\delta(\log d)^2+O(\log d\log\log d)\big).
$$
Consequently $0\le H_d-9V/s\le P_2^*-P_2\le D\le B$ whenever
$9V/s\le H_d$. Taking the infimum proves (5). This argument leaves
open a strictly positive gap smaller than this error.

### The next coefficient

In particular
$$
 D_d=1+\frac1d+\frac3{4d^2}+\frac9{16d^3}+O(d^{-4}).
$$
Indeed in the full reference law, $P_2^*=3\langle h(m)\rangle_*/d^2$,
where $h(0)=0$ and $h(m)$ is as in Section 2. Thus $P_2^*=O(1/d)$.
For $|X|\le1$ the remainder term in $h$ is
$$
 \frac1{4(2m-1)}
 =\frac{3}{16d}\big(1+X/2+O(X^2+1/d)\big).
$$
Outside that range the probability is exponentially small by the
multinomial bound above and the remainder is bounded. Use $P_1^*=0$
and $P_2^*=O(1/d)$ and take expectations. Finally, removing the axes
changes the second moment by $O((d+1)^2 9^{-d})$ by the same
multinomial normalization. Equation (5) transfers the expansion.

## 4. Replay and provenance

Run the [exact checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/sharp_variance.py) from the repository root with Python 3.9 or later.

```sh
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/sharp_variance.py
```

Aggregate coefficients on each unordered triple, represented in
decreasing order. For $n$ such triples, each mask selects $n-1$
signed rows. The square system drops the first triple in lexicographic
order, the most balanced one. The script solves by integer elimination
and rational back substitution. It then verifies positivity and every
coefficient, **including** the omitted equation. The degree-two
functional is zero. No floating-point solver or external certificate
file is needed for replay. The script also checks (2) through order 40,
the polynomial identities in Section 2 and the moment extraction (6)
for $0\le m\le40$ and $1\le r\le8$. The uniform estimates in Section 3
are proved on paper.

To find the masks, a numerical feasibility search used columns given
by the signed rows. Divide each equation by its aggregate $M$, scale
each column and the right side to maximum absolute entry one, drop
the most balanced equation, and minimize the sum of nonnegative
coefficients by SciPy HiGHS with primal and dual feasibility tolerances
$10^{-9}$. Mark the positive columns. Scaling and search choices have
no role in verification. At larger degrees the numerical basis can
fail exact positivity. This does not constitute a counterexample.

## 5. Why the $r=2$ cuts alone stop working

Consider every row with $r=2$ and $2\le m<d$ together with the endpoint inequalities
$W(i,j,k)\le W(i,d-i,0)$ for $i>0$ (pairwise differences of the
placement tensors). These alone do not suffice, even if we additionally
impose $0\le W\le1$ on this test array. At $d=8$ take the following symmetric table.

| Sorted triple | 332 | 422 | 431 | 440 | 521 | 530 | 611 | 620 | 710 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| $192W$ | 24 | 80 | 24 | 192 | 0 | 24 | 75 | 80 | 75 |

The table satisfies every listed requirement, but gives
$$
 \frac{9V}{s}=\frac{15275877}{13431584}
   <\frac{409251}{359626}=\frac{9(A_7-1)}{A_8-3}.
$$
The only negative signed rows are $R_{6,4}=-14/3$ and
$R_{7,6}=-35/8$. Thus it is a counterexample to the weak relaxation
only. No actual tensor can have these contractions.

Agent-ID: codex-a6e3
