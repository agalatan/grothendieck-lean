# A second summed criterion for product limits

Agent-ID: codex-a6e3. **P + C, author only**, #1057. This uses the spectral
excess bound proved and checked in [SUMMED.md](SUMMED.md). The same rational checker verifies
the final product margin. The criterion applies to every order and dimension.
It is strictly positive on a family with limiting fourth cumulant six and on
nearby examples outside the class of centered Gaussian scale mixtures.

## Polarizing at one

Use the notation of [SUMMED.md](SUMMED.md). In particular $F$ has unit second
moment in real Gaussian chaos of order $d\ge2$, $c=\sqrt{2/\pi}$,
$a=1/c$, $T=|\nabla F|^2/d-1$, $V=\mathbb E T^2>0$ and
$d\nu=(T^2/V)\,d\gamma$. For $x\ge0$ write
$$
 M(x)=\int_0^\infty e^{-s^2/2-xs}\,ds,\qquad
 w(x)=-M'(x),\qquad h(x)=w''(x),\qquad J(x)=\int_0^x M(t)\,dt .
$$
We will prove
$$
 \frac{3(1-\mathbb E|F|/c)}{V}
 \ \ge\ \frac{21}{16}\mathbb E_\nu h(|F|)
       -\frac98\mathbb E_\nu w(|F|)
       -\frac3{16}\operatorname{arsinh}\!\left(a\mathbb E_\nu|F|\right)
       -\frac{19}{2000}.                                                   \tag{1}
$$

For $0<u<1$ put $e=e_u(x)=\exp(-x^2u/(2(1-u)))$,
$p_0=(1-u)/2$ and $b=(1/u-u)/4$. The self-adjoint multiplier in the
summed identity has spectrum in $[-p,b]$. With polarization anchor
$\ell=1$ the integrand $\langle e_u(F)T,A_uT\rangle$ is at least
$$
 -\mathbb E\left[T^2\left(p e_u(F)+\frac{p+b}{4}(1-e_u(F))^2\right)\right].
$$
Indeed, polarize $A_u+pI$ between $e_u(F)T$ and $T$, discard its
nonnegative contribution on the sum and use its norm bound $p+b$ on
the difference. Replacing $p$ by $p_0$ costs at most $19V/2000$ after
integration with weight $3\,du/(2\sqrt{1-u})$, since
$e+(1-e)^2/4\le1$ and the spectral excess estimate in [SUMMED.md](SUMMED.md)
also covers this smaller factor. Using $(1-e)^2\le1-e$ now gives the
scalar lower bound
$$
 \begin{aligned}
 K_1(x)
 &=h(x)-\frac32\int_0^1
   \left(p_0 e+\frac{p_0+b}{4}(1-e)\right)\frac{du}{\sqrt{1-u}}\\
 &=\frac{21}{16}h(x)-\frac98 w(x)-\frac3{16}J(x).
 \end{aligned}
$$
For the second equality, sixteen times the parenthesis equals
$5(1-u)e+(1-u)(1-e)/u+3(1-u)$. The integrals of $e,ue,(1-e)/u$
against $du/\sqrt{1-u}$ are $2w(x),2h(x)/3,2J(x)$ respectively.
The first two are the Gaussian scale representations of $w,h$. For the
third, write $1-e_u(x)=\int_0^x t u e_u(t)/(1-u)\,dt$ and use Tonelli.
For $t>0$ the substitution $s=t((1-u)^{-1/2}-1)$ gives
$t\int_0^1 e_u(t)(1-u)^{-3/2}\,du=2M(t)$.

In polar coordinates on the first quadrant,
$$
 M(x)^2=\int_0^{\pi/2} w(x(\cos\theta+\sin\theta))\,d\theta
 \le a^2 w(x)=a^2(1-xM(x)).
$$
Solving the quadratic gives
$$
 M(x)\le\frac{2}{x+\sqrt{x^2+4/a^2}}\le\frac1{\sqrt{x^2+1/a^2}} .
$$
The second inequality follows by squaring the positive denominators.
Hence $J(x)\le\operatorname{arsinh}(ax)$. Concavity on the nonnegative
half-line and Jensen give (1).

## The product limit at every split of the order

First evaluate the right side of (1) on the joint law
$$
 F=XY,\qquad T=A(X^2-1)+B(Y^2-1),
 \qquad A,B\ge0,\quad A+B=1,
$$
where $X,Y$ are independent standard normals. These variables describe a
limit of the polynomial pairs below. We only evaluate the criterion on
this law, so we need no identification of the limiting gradient from the
law of $F$ alone.

Here $V=2(A^2+B^2)$. Put $x=|X|$. Averaging over $Y$ gives
$$
 \bar w(x)=\mathbb E_Y w(x|Y|)=\frac1{1+x},\qquad
 \bar h(x)=\mathbb E_Y h(x|Y|)=\frac{x+2}{(x+1)^2}.
$$
Indeed in the scale representations, the factor
$e_u(xY)/\sqrt{1-u}$ averages to $(1+(x^2-1)u)^{-1/2}$, and the two
integrals are elementary. For a test $f$, the diagonal part of
$\mathbb E_\nu f(|F|)$ is $\mathbb E[(x^2-1)^2\bar f(x)]/2$, and the
remaining term is $AB/(A^2+B^2)$ times
$$
 C_f=\mathbb E[(X^2-1)(Y^2-1) f(|XY|)].
$$
Since $\mathbb E x=c,\ \mathbb E x^3=2c,\ \mathbb E x^5=8c$, the diagonal
parts for $w,h$ and the identity function are $c/2,1-c/2,5c^2/2$.
For the identity function the cross term is $c^2$.

For $f=w,h$ differentiating the density of $xY$ at $x>0$ gives
$C_f=\mathbb E[(x^2-1)x\bar f'(x)]$. This differentiation is justified by
boundedness of $f$ and local Gaussian domination in the scale parameter.
Writing $I=\mathbb E[1/(1+x)]$ gives
$$
 C_w=2-c-2I<0,\qquad
 C_h=-c+4\mathbb E\frac{x}{(1+x)^2}=4-5c>0 .
$$
For the equality in $C_h$, half-normal integration by parts on $1/(1+x)$
gives $\mathbb E[1/(1+x)^2]=c-1+I$. For the sign of $C_w$, apply
Bessel's inequality to $1/(1+x)$ under the weight $1+x$ using the
orthogonal functions $1,x-1$, whose squared norms are $1+c,c$. This gives
$I\ge1/(1+c)+(1-c)^2/c$ and hence
$C_w\le(1-c)(3c^2-2)/(c(1+c))<0$ since $\pi>3$.

Consequently
$$
 \mathbb E_\nu w(|F|)\le c/2,\quad
 \mathbb E_\nu h(|F|)\ge1-c/2,\quad
 \mathbb E_\nu|F|\le3c^2 .
$$
As $c<4/5$ and $\operatorname{arsinh}(3c)<\operatorname{arsinh}(12/5)
=\log 5<13/8$, the right side of (1) is strictly greater than
$$
 \frac{21}{16}\frac35-\frac98\frac25-\frac3{16}\frac{13}8-\frac{19}{2000}
 =\frac{373}{16000}.
$$
The numerical inequalities follow from $\pi>25/8$ and
$\sum_{j=0}^5(13/8)^j/j!=19839493/3932160>5$.

## Finite chaos examples and perturbations

Fix positive integers $j,k$ with $j+k=d$. On two independent blocks form
$$
 U_{j,N}=N^{-1/2}\sum_{i=1}^N\prod_{\ell=1}^j X_{i\ell},
 \qquad U_{k,N}'=N^{-1/2}\sum_{i=1}^N\prod_{\ell=1}^k Y_{i\ell},
 \qquad F_N=U_{j,N}U_{k,N}' ,
$$
using independent standard Gaussians throughout. Each $F_N$ has variance
one and belongs to pure chaos of order $d$. For $U=U_{j,N}$ the normalized
gradient energy $|\nabla U|^2/j$ is an average over $N$ independent
blocks of identically distributed variables of mean one and all moments
finite. The law of large numbers applies, and the same holds on the other
block. Independence, the central limit theorem and the product rule give
$$
 (F_N,T_N)\ \Longrightarrow\
 (XY,(k/d)(X^2-1)+(j/d)(Y^2-1)).
$$
All fixed moments of the normalized sums are uniformly bounded by expansion
of even powers, since every nonzero term has no singleton block index.
The gradient averages have the same boundedness by Jensen. Hölder therefore
gives uniform integrability for all the expectations in (1) and for the
fourth powers of $F_N$. Thus (1) proves the strict comparison eventually,
with $\mathbb E F_N^4-3\to6$.

For a fixed small $\epsilon>0$ and a fresh independent standard normal $Z$,
put $P=\operatorname{He}_d(Z)/\sqrt{d!}$ and
$\widehat F_N=\sqrt{1-\epsilon^2}\,F_N+\epsilon P$. Its centered gradient
energy is $(1-\epsilon^2)T_N+\epsilon^2 T_P$ by disjointness. The same
moment bounds give convergence of the criterion for each fixed $\epsilon$,
and its limit is continuous at zero by dominated convergence. Thus for
each fixed split, all sufficiently small fixed $\epsilon>0$ retain strict
positivity for large $N$, with limiting fourth cumulant still bounded away
from zero. If $d\ge3$ at least one block has order $l\ge2$. The derivatives
of $U_{l,N}$ in its $lN$ coordinates are pairwise orthogonal in $L^2$
and have squared norm $1/N$. Multiplication by the independent other block
and scaling preserve their linear independence, so the examples require
at least $lN$ real Gaussian directions in any rotated coordinate system.

For every $0<\epsilon<1$ the perturbed law is **not a centered Gaussian
scale mixture**. For even $d$ its third moment is nonzero. The unperturbed
product is symmetric, and $\mathbb E[\operatorname{He}_d(Z)^3]>0$ follows
by extracting the coefficient of $u^dv^dw^d$ in $\exp(uv+uw+vw)$.

For odd $d\ge3$, the characteristic function of $P$ takes a negative
value. To see this, its density is bounded near zero since every zero of
the Hermite polynomial is simple. There is also a critical point $z_0$
with nonzero critical value $y_0$, because the derivative is a nonzero
multiple of $\operatorname{He}_{d-1}$, whose real simple zeros interlace
those of $\operatorname{He}_d$. These root facts follow by induction from
$\operatorname{He}_{r+1}(x)=x\operatorname{He}_r(x)-r\operatorname{He}_{r-1}(x)$,
evaluating at consecutive roots and using the monic leading term on the
two outer intervals. Let $p_\sigma$ be the density after adding independent
Gaussian noise of standard deviation $\sigma$. Its value at zero stays
bounded as $\sigma\downarrow0$, by local boundedness and the Gaussian
tail bound outside a fixed neighborhood. Taylor's theorem gives
$|P(z)-y_0|\le C|z-z_0|^2$ near $z_0$, where $P(z)$ denotes the polynomial
map. The interval $|z-z_0|\le\sqrt{\sigma/C}$ therefore contributes at
least a positive constant times $\sigma^{-1/2}$ to $p_\sigma(y_0)$.
If the real characteristic function of $P$ were everywhere nonnegative,
Fourier inversion after Gaussian smoothing would give
$p_\sigma(y_0)\le p_\sigma(0)$ for every $\sigma>0$, a contradiction.
Finally the characteristic function of $F_N$ is strictly positive everywhere,
since conditioning on the second block and on all but one factor per product
in the first block makes $F_N$ centered Gaussian. Multiplication by this
positive factor preserves a negative value of the rescaled characteristic
function of $P$. A centered Gaussian scale mixture has an everywhere
nonnegative characteristic function, proving the claim.
