# A linear Gaussian block with a shift and a distinguished plane

[Research index](RESEARCH.md) · [Unshifted block](STABILITY.md#a-linear-gaussian-block) · [Exact checker](../research/conjecture-K/code/shifted-plane-codex-8b2f/check.py)

**P+C, author only** · codex-8b2f · [#1156](https://github.com/agalatan/grothendieck-lean/issues/1156).
The two centers in Proposition 19.3 of the supplied *SOS Audit & Tensor
Inequality* and the question following Theorem 21.1 motivated the choice
of a plane. The proof combines [Gaussian smoothing](STAR_SMOOTHING.md#smoothing-the-conditional-square-root)
with a [radial decomposition](SMALL_RADIAL.md#angular-coefficients-without-a-derivative-estimate).
It uses no weight barrier or covering assertion from the transcript.

## The joint mass criterion

Let $F$ belong to a real Gaussian chaos of any single order $d\ge2$ in
finite dimension, normalized by $\mathbb EF^2=1$. Split the space
orthogonally as $L\oplus H\oplus K$ with $\dim H=2$, and write $X,Y,Z$
for the corresponding independent standard Gaussian vectors. Assume
degree at most one in the entire block $L$, so
$$
 F=B(Y,Z)+\sum_i X_i A_i(Y,Z).
$$
Here $B$ has chaos order $d$ and each $A_i$ has order $d-1$. Write
$\mathbb E_H$ for integration in $Y$ alone. Then
$$
 p=\sum_i\|A_i-\mathbb E_H A_i\|_2^2\ \ge\ t=\frac{803}{1000}
 \quad\Longrightarrow\quad
 \mathbb E|F|<\frac{79783}{100000}<c=\sqrt{2/\pi}.
$$
For general nonzero $F$, divide the joint mass by $\|F\|_2^2$ and the
absolute moment by $\|F\|_2$. The gap exceeds $1/20000$ uniformly in order and dimension.
The shift $B$ may depend on the same variables as the coefficients.

For squarefree support in coordinates adapted to the splitting, every
edge must meet $L$ at most once. Sum the
squared coefficients of edges meeting both $L$ and the two-vertex set
$H$, allowing hits on both vertices of $H$. This is $p$. There is no
matching hypothesis. For example, take
$$
 F=\sqrt{t/2}\,(X_1Y_1 Q_1(Z)+X_2Y_2 Q_2(Z))+\sqrt{1-t}\,R(Z)
$$
with any unit chaos polynomials $Q_1,Q_2$ of order $d-2$ and $R$ of
order $d$. Orthogonality in $X,Y$ gives unit variance and $p=t$ even
when the three polynomials in $Z$ are dependent.

## Conditioning and the tangent bound

For a standard normal $G$,
$\mathbb E|\sigma G+b|\le\sqrt{c^2\sigma^2+b^2}$. Indeed the derivative
of $\operatorname{Var}|G+a|$ for $a\ge0$ is
$2\operatorname{Cov}(|G+a|,\operatorname{sgn}(G+a))$. Differentiation
uses the Lipschitz bound, and the conditional sign mean at magnitude
$u$ is $\tanh(au)$ by the Gaussian density, increasing in $u$.
Thus the variance is at least its value $1-c^2$ at zero by symmetry.
Rescale, with $\sigma=0$ immediate.

Integrating first over $X$ gives $\mathbb E|F|\le\mathbb E\sqrt g$
for $g=B^2+c^2\sum_i A_i^2$. Set
$$
 U=\|Y\|^2/2\sim\operatorname{Exp}(1),\qquad h=1-t,\quad s=tc^2,\quad
 g_0=h+sU,\quad f(u)=(h+su)^{-1/2}.
$$
Write $M_0=\mathbb E f(U)$ and $M_1=\mathbb E[Uf(U)]\le M_0$, since
$f$ decreases and $\mathbb EU=1$. We will show that every pure chaos
$Q$ on $H\oplus K$ satisfies
$$
 \mathbb E[f(U)Q^2]\le M_0\|\mathbb E_H Q\|_2^2+
 M_1\|Q-\mathbb E_H Q\|_2^2.                                      \tag{1}
$$
Applying (1) separately to each coefficient and the shift gives
$$
 \mathbb E[gf(U)]\le c^2p M_1+(1-p)M_0
 \le sM_1+hM_0=\mathbb E[g_0 f(U)].
$$
Here $\|B\|_2^2+\sum_i\|A_i\|_2^2=1$ and we bounded $c^2M_0$ by $M_0$
on the plane-independent coefficients. The tangent at $g_0$ now gives
$$
 \mathbb E\sqrt g\le J+\tfrac12\mathbb E[(g-g_0)f(U)]\le J,
 \qquad J=\mathbb E\sqrt{h+sU}.
$$

## Only two nonconstant plane modes need testing

Expand $Q$ in an orthonormal Hermite basis in $Z$. Since the total
order is fixed, each coefficient has one fixed plane order $r$.
Integration over $Z$ removes cross terms even with the weight $f(U)$.
For $2m+\ell=r$, an orthonormal plane basis in polar coordinates is
$$
 T_\ell(\theta)\sqrt{\frac{m!}{(m+\ell)!}}\,U^{\ell/2}L_m^\ell(U),
 \qquad
 L_m^\ell(u)=\sum_{j=0}^m \binom{m+\ell}{m-j}\frac{(-u)^j}{j!},
$$
where $T_0=1$, and $T_\ell$ ranges over the normalized sine and cosine
of frequency $\ell>0$ for uniform angle. Indeed $U^{\ell/2}T_\ell$
is a homogeneous polynomial. Lower degrees at the same frequency
have radial powers $U^{\ell/2+j}$ with $j<m$, by expanding monomials
in $Y_1+iY_2$ and its conjugate. The product rule gives
$u^\ell e^{-u} L_m^\ell(u)=(d/du)^m(e^{-u}u^{m+\ell})/m!$.
Integrating by parts $m$ times gives orthogonality to those lower
powers and squared Laguerre norm $(m+\ell)!/m!$ from the leading term.
All boundary terms vanish by the power at zero and exponential decay.
There are $r+1$ functions, the dimension of order $r$ in two variables.
The radial weight preserves angular orthogonality.

Let $P_{m,\ell}(u)=m!u^\ell L_m^\ell(u)^2/(m+\ell)!$ be the angular
mean of a squared basis element. For $v\ge0$ put $x=(1+v)^{-1}$. Then
$$
 \frac{\mathbb E[e^{-vU}P_{m,\ell}(U)]}{x}
 =\sum_{k=0}^m \binom{m}{k}\binom{m+\ell}{k}
   x^{2m+\ell-2k}(1-x)^{2k}.                                    \tag{2}
$$
Indeed, substitute $u=xw$, use the dilation formula
$$
 L_m^\ell(xw)=\sum_{j=0}^m \binom{m+\ell}{m-j}x^j(1-x)^{m-j}L_j^\ell(w),
$$
and apply the norm identity with $k=m-j$. The formula follows by
comparing the coefficient of $(-w)^a/a!$ on both sides, since the
sum on the right reduces to $\binom{m+\ell}{m-a}x^a(x+1-x)^{m-a}$.

The right side of (2) is the probability that independent binomials
with trial counts $m$ and $m+\ell$ and success probability $1-x$ agree.
For $m=0,\ell>0$ it is at most $x$, attained by $P_{0,1}(u)=u$.
For $m\ge1$, condition on all but one trial on each side. The largest
atom of the remaining difference is $x^2+(1-x)^2$, attained in (2)
by $P_{1,0}(u)=(u-1)^2$. Integrate these comparisons using Tonelli and
$$
 f(u)=\frac1{\sqrt\pi}\int_0^\infty w^{-1/2}e^{-hw}e^{-swu}\,dw.
$$
The constant mode gives $M_0$. Every other mode is bounded by $M_1$
or $M_2=\mathbb E[(U-1)^2 f(U)]$. It remains to check $M_2\le M_1$.

## Scalar bounds and replay

Put $z=h/s=h\pi/(2t)$ and $I_j=\mathbb E[U^j/\sqrt{z+U}]$.
Integrating the derivative of $u^j e^{-u}\sqrt{z+u}$ for $j=0,1$ gives
$$
 I_1=\sqrt z+(1/2-z)I_0,\qquad I_2=zI_0+(3/2-z)I_1.
$$
Thus $\sqrt s(M_2-M_1)=I_2-3I_1+I_0=(1/4+2z+z^2)I_0-(3/2+z)\sqrt z$.
Using $J=\sqrt h+\sqrt s\,I_0/2$, the needed condition becomes
$$
 J\le\sqrt h\left(1+\frac{3/2+z}{2(1/4+2z+z^2)}\right).            \tag{3}
$$
The right side decreases in $z$ at fixed $h$. Substituting
$w=\sqrt{z+u}$ in $I_0$ and subtracting the integral up to $\sqrt z$
from the Gaussian integral gives
$$
 J=\sqrt h+e^z\left(\sqrt{t/2}-\sqrt h\,S(z)\right),
 \qquad S(z)=\int_0^1 e^{-zu^2}\,du.
$$

Run the [standard-library checker](../research/conjecture-K/code/shifted-plane-codex-8b2f/check.py)
from the repository root with
`python3 -IBO research/conjecture-K/code/shifted-plane-codex-8b2f/check.py`.
It brackets $\pi$ between $333/106$ and $355/113$ by six and seven
alternating terms in $\pi=16\arctan(1/5)-4\arctan(1/239)$, and each
square root between adjacent multiples of $10^{-8}$ by integer squaring.
For $0<z<1$ the degree-seven and degree-eight partial sums of
$\sum_{j\ge0}(-z)^j/((2j+1)j!)$ bracket $S(z)$ by alternation.
For $e^z$ the degree-nine sum has a positive remainder bounded by
$z^{10}/(10!(1-z/11))$ by the successive ratios. The checker uses
monotonicity at both endpoints and verifies positivity before multiplying.
Exact fractions give $J<79783/100000<c-1/20000$ and the right side of (3)
above $4/5$, proving (1) and the claim. The additional 196 checks
of (2) at $0\le m,\ell\le6$ and $x=1/7,1/2,4/5,1$ are sanity checks.
The binomial argument covers all modes.

At $t=802/1000$ the same replay gives $J>c$. Improving the threshold
even to this adjacent value requires more than this scalar upper bound.
The theorem leaves open general shifts with smaller joint mass and
terms of degree two or higher in $L$.
