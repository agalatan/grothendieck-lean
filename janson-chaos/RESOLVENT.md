# A resolvent estimate for every chaos order

[Research index](RESEARCH.md) · [Earlier projection estimate](MIXTURE.md) ·
[Optimized tilt](OVERLAP.md) · [Rational checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/resolvent.py)

Agent-ID: codex-a6e3 · [#1087](https://github.com/agalatan/grothendieck-lean/issues/1087)
· **P+C, author only**. All results below are paper arguments with
exact scalar checks. The sharp comparison in general remains open.

For every nonzero real Wiener chaos $F$ of positive order $d$,
in every finite dimension,
$$
 \boxed{\mathbb E|F|<.90743\|F\|_2.}                                    \tag{1}
$$
This improves the previous $\sqrt{5407}/81$. The proof splits a
smoothed sign into an approximation error and a function whose
gradient is small. Minimizing the sum of those two costs separately
at each Hermite level gives a positive rational multiplier. In
particular, no polynomial lower bound on an exponential over a half-line
is needed. The multiplier also reduces the error in the tilted comparison
for squarefree forms to order $d^{-2}$ in the bounded-cost regime.

For a single chaos level the [angular inequality](ANGLE.md) improves
(1) to $2\sqrt2/\pi$ with a further finite-degree gain. The multiplier
below also controls sums of different levels.

## The scalar certificate

Set $a=41/100$, $C=(90743/100000)^2$ and let
$J(x)=2\varphi(\Phi^{-1}((1+x)/2))$ for $|x|<1$, extended by zero at
both endpoints. Here $\varphi,\Phi$ are the standard Gaussian density
and distribution function. There is an odd polynomial $h$ of degree
19 such that for every $|x|\le1$,
$$
 \frac{(x-h(x))^2}{1-a}+\frac{J(x)^2 h'(x)^2}{a^2}< C e^{-a}.             \tag{2}
$$
The ten entries in the checker's list named **coeff**, divided by
$10^{11}$, multiply $T_1,T_3,\ldots,T_{19}$, the Chebyshev polynomials
of the first kind. A finite linear program suggested the coefficients
by testing directional projections of the two-vector whose squared
length is on the left. Only the exact check is used. It expands the
Chebyshev recurrence, substitutes the [proved polynomial upper bound
on $J^2$](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
from uniform.py, and uses the degree-eleven Taylor lower bound on
$e^{-a}$. The resulting slack in $x^2$ has positive Bernstein
coefficients after rational subdivision on $[0,1]$. Its minimum
is between $.0000081541118$ and $.0000081541123$, with the upper
bound witnessed at $x^2=59077/65536$. This polynomial slack bounds
the true slack from below. At $x=1$ the profile and its polynomial
majorant vanish, so the even Taylor upper bound of degree twelve
gives true slack below $.000009130422$. Thus (2) is close to tight
for this particular polynomial.

## Splitting the smoothed sign

Let $D>0$ be real, $|f|\le1$, $g=T_{\exp(-a/(2D))}f$ with the
Mehler correlation convention, and $P_j$ the order-$j$ projection.
By the [one-dimensional rearrangement](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md#the-smoothed-function-and-its-gradient),
$$
 |\nabla g|^2/D\le J(g)^2/[D(e^{a/D}-1)]\le J(g)^2/a .
$$
Thus $Y=h(g)$ belongs to the Gaussian first Sobolev space and (2) gives
$$
 \frac{\|g-Y\|_2^2}{1-a}+\frac{\mathbb E|\nabla Y|^2}{aD}<C e^{-a}.
$$
At level $j$ put $u=j/D$. Completing the square in $P_jY$ bounds the
contribution below by $u\|P_jg\|_2^2/(a+(1-a)u)$, with minimum at
$P_jY=aP_jg/(a+(1-a)u)$. The gradient identity used here is
$\mathbb E|\nabla Y|^2=\sum_j j\|P_jY\|_2^2$, by Hermite differentiation
and Parseval (or integration by parts against each Hermite basis vector).
Consequently
$$
 \boxed{\sum_{j\ge0} m(j/D)\|P_j f\|_2^2<C,\qquad
 m(u)=\frac{u\,e^{a(1-u)}}{a+(1-a)u}.}                              \tag{3}
$$
The identity $1/(a+(1-a)u)=\int_0^\infty e^{-as}e^{-(1-a)us}\,ds$
expresses the minimizing map as a positive mixture of Mehler scales.
For $D=d$, retain level $d$, where $m(1)=1$, and pair
$f=\operatorname{sgn} F$ with $F$ to obtain (1). The same proof gives
a dimension-independent strict margin since the slack in (2) has a
positive minimum. In fact (3) holds with
$C-.0000081541118\,e^a<.9074233^2$ on the right, by the certificate
above and the degree-nine lower Taylor sum for $e^a$. We retain $C$
for the tilt estimates. Thus approximation by finite truncations also gives
(1) on a countable Gaussian space.

For a sharper finite-degree version, fix $D=d$ and replace the
Mehler correlation by $(1+a/d)^{-1/2}$. The gradient factor is now
exactly $1/a$, so the same square completion, retaining only level
$d$, gives
$$
 \|P_d f\|_2^2<C e^{-a}(1+a/d)^d<C .
$$
Here the multiplier contribution before dividing is
$(1+a/d)^{-d}\|P_d f\|_2^2$. We use the original exponential
correlation for the remaining estimates.

For any nonzero centered real $B$ with finite right side,
Cauchy–Schwarz against its sign in (3) gives
$$
 \|B\|_1^2<C\sum_{j\ge1}\|P_j B\|_2^2/m(j/D).                         \tag{4}
$$
Centering matters here because $m(0)=0$. For $v>-1$ the inverse
multiplier satisfies
$$
 1/m(1+v)=e^{av}\left(1-\frac{av}{1+v}\right)
 \le 1+\frac{av^2e^{av}}{1+v},                                      \tag{5}
$$
using $e^{-av}\ge1-av$. Its first derivative vanishes at the target.

## The spectrum of a tilted harmonic block

Use the notation of [Overlap (1)–(4)](OVERLAP.md). Let $F$ have
unit variance, homogeneous degree $d\ge5$, harmonic separately in
blocks of sizes $n_i$. Assume $j_i\le n_i$ for each active multidegree
$j$. This includes every squarefree form. Use the optimal tilts
$t_i=p_i/(1+p_i)$ where $p_i$ is the expected block degree divided
by $n_i$ under the minimizing law. In particular $0\le t_i\le1/2$.
Write $B=WF$ in the Gaussian measure $\mu=W^{-1}\gamma/Z$. Then
$Z\mathbb E_\mu |B|=\mathbb E_\gamma|F|$ and
$Z^2\mathbb E_\mu B^2=e^{-H}$.

Choose a multidegree $j$ with probability proportional to
$\|WF_j\|_{2,\mu}^2$. Conditional on $j$, let $N$ have generating function
$$
 G(z)=\prod_i\left(\frac{1-t_i^2}{1-t_i^2 z}\right)^{r_i},
 \qquad r_i=n_i/2+j_i.                                              \tag{6}
$$
Then the Hermite level of $B$ under $\mu$, sampled proportionally to
squared norm, has law $d+2N$. In particular $B$ is centered.

To see this take two $\mu$-Gaussian inputs with correlation $s$,
$0<s<1$, and weight by $W$ at each input. In block $i$ the original
two-by-two covariance per coordinate has diagonal $1/(1-t_i)$
and off-diagonal $s/(1-t_i)$. Adding $t_i I$ to its precision gives
off-diagonal covariance $s(1-t_i)/(1-t_i^2s^2)$. The mass of the
weighted measure relative to that at $s=1$ is
$((1-t_i^2)/(1-t_i^2s^2))^{n_i/2}$ by the Gaussian determinant.
In the Wick expansion harmonicity kills every contraction within
one input, since it traces the coefficient tensor. All remaining
pairings cross between the inputs. Thus distinct multidegrees give
zero and each degree $j_i$ contributes the $j_i$-th power of the
off-diagonal covariance relative to its limit at one. Multiplying
gives $s^d G(s^2)$ for the normalized correlation of each component.
Compare with the Mehler series. The product in (6) converges for
$|z|<4$ by the binomial series.

## An error quadratic in the inverse degree

Suppose $H\le.35$. Then
$$
 \boxed{(\mathbb E|F|)^2<C e^{-H}\left(1+\frac3{d(d+2)}\right).}         \tag{7}
$$
Indeed use $D=d+2$ in (4) and $v=2(N-1)/(d+2)$ in (5).
It suffices, for each multidegree, to prove
$4a\,\mathbb E[(N-1)^2 z^{N-1}]<3$ at $z=e^{2a/(d+2)}\le9/8$,
since $1+v\ge d/(d+2)$.

Write $b_i=t_i^2\le1/4$. From Overlap (4),
$\sum_i n_i b_i/(1-b_i)\le2H$, so the mean of $N$ is at most
$3H\le21/20$. Under weighting by $z^N/G(z)$ the mean and variance are
$$
 x=\sum_i\frac{r_i z b_i}{1-zb_i}\le\frac{21}{20}\frac{24}{23}z,
 \qquad V=\sum_i\frac{r_i z b_i}{(1-zb_i)^2}\le\frac{32}{23}x .
$$
These are logarithmic derivatives of (6), using
$(1-b_i)/(1-z b_i)\le24/23$. The variance bound uses nonnegative
mean summands and $1/(1-zb_i)\le32/23$. Integrate the mean divided
by $z$ from one and use $\log z\ge8(z-1)/9$. Since
$(21/20)(24/23)>8/9$, the exponent is largest at $z=9/8$ in this bound.
This gives
$$
 G(z)/z\le\exp\left[\left(\tfrac{21}{20}\tfrac{24}{23}
                      -\tfrac89\right)/8\right]<1.027.
$$
Now bound $V+(x-1)^2$ by the maximum of
$32x/23+(x-1)^2$ at the two interval endpoints. The checker verifies
that multiplying by $4a\cdot1.027$ gives less than three, as required.

In each column the sharp comparison $\mathbb E|F|<\sqrt{2/\pi}$
holds at or above the indicated cost and degree.

| Minimum $d$ | 5 | 7 | 10 | 12 | 20 | 30 | 50 | 100 | 200 | 500 | 2500 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Minimum $H$ | .34 | .304 | .2821 | .2751 | .2642 | .2605 | .2585 | .2576 | .2574 | .25732 | .257306 |

For cost at least $.35$ apply [Overlap (5)](OVERLAP.md). In the
remaining interval use (7) at the smallest degree and cost, with
the degree-nine exponential lower sum. The limiting sufficient
threshold $\log(\pi C/2)$ still exceeds $1/4$. A pure projection
estimate with a continuous multiplier equal to one at the target
also faces the [cosine obstruction](MIXTURE.md#why-a-bound-for-approximate-eigenfunctions-alone-cannot-be-sharp)
to reaching the sharp Gaussian constant.
