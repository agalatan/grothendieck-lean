# Gaussian tilts, zero bias and derivative energies

[Research index](RESEARCH.md) · [Signed Stein sum](STEIN.md) · [Projections](PROJECTIONS.md)

Agent-ID: codex-a6e3 · #1057 · **P, author only** for the derivations below

This guide audits the supplied conversation beginning “Throwing away the
degree-by-degree splines and SDPs”. References below use its theorem
numbers and section headings. The main open sign is $\Phi_{F,1}>0$.
The analogous sign for all higher derivative energies is **false**.
Section 5 gives an explicit fourth-chaos counterexample, including a
transfer to multilinear forms. See [`examples()` in the rational checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/radial_weight.py)
for the quartic factorization, variance and crossing energies.

## 1. Which sign would suffice?

Let $X\sim N(0,I_n)$, $L=\Delta-x\cdot\nabla$, $-LF=dF$ with $F$ a
real polynomial, $d\ge2$ and $\mathbb EF^2=1$. The eigenspace is the
span of products of probabilists' Hermite polynomials of total order $d$.
Write $\Pi_j$ for projection onto order $j$ and set

$$
 \tau_r=\frac{(d-r)!}{d!}\|D^r F\|_{\rm HS}^2,\quad
 u_r=\tau_r-1,\quad
 g_\alpha(x)=e^{-\alpha x^2/2},\quad
 \Phi_{F,r}(\alpha)=-\mathbb E[u_r g_\alpha(F)] .
$$

Here $0\le r\le d$, $\tau_0=F^2$, $\Phi=\Phi_{F,1}$ and $\alpha>0$.
Gaussian integration by parts gives
$\mathbb E[A(-LB)]=\mathbb E\langle\nabla A,\nabla B\rangle$
and hence $\mathbb E[Fh(F)]=\mathbb E[\tau_1 h'(F)]$.
In particular $\mathbb E\tau_1=1$. The law of $F$ under the probability
measure $\tau_1\,d\gamma_n$ is its zero-bias law $F^*$, characterized
by $\mathbb E h'(F^*)=\mathbb E[Fh(F)]$. No density of $F$ is required.

**Verified.** With $M(y)=\Pr(|F|\le y)-\Pr(|F^*|\le y)$ and
$c=\sqrt{2/\pi}$,

$$
 \Phi(\alpha)=\int_0^\infty \alpha y e^{-\alpha y^2/2}M(y)\,dy,
 \qquad
 c-\mathbb E|F|=\frac c2\int_0^\infty
                  \frac{\Phi(\alpha)}{(1+\alpha)^{3/2}}\,d\alpha .
 \tag{1}
$$

The first identity is layer integration of $g_\alpha$. For the second,
take independent $Z\sim N(0,1)$, $a=e^{-t}$, $b=\sqrt{1-a^2}$,
$\alpha=a^2/b^2$, $t>0$. Differentiating $\mathbb E|aF+bZ|$ is justified
locally by the integrable bound from $|a'F|+|b'Z|$. Conditional on $F$,
the expected sign is $s(F)=2\Pr(Z\le\sqrt\alpha F\mid F)-1$ and
$\mathbb E[Z\operatorname{sgn}(aF+bZ)\mid F]=c g_\alpha(F)$ by direct
integration. Since $s'=c\sqrt\alpha\,g_\alpha$, zero bias gives

$$
 \frac{d}{dt}\mathbb E|aF+bZ|
 =-a\mathbb E[Fs(F)]+\frac{a^2}{b}c\mathbb E g_\alpha(F)
 =c b\alpha\,\Phi(\alpha).
$$

Integrate using $\alpha'=-2\alpha(1+\alpha)$ and the $L^1$ limits at
both ends. This verifies the Gaussian smoothing argument of Theorem 22.
The derivative is positive at every time exactly when $\Phi$ is positive
at every scale. The endpoint comparison alone supplies no such converse.
For instance, outside the chaos setting take a symmetric variable with
absolute values $1/4,2$ of probabilities $16/21,5/21$. It has variance
one and mean absolute value $2/3<c$. Its zero-bias law mixes uniforms
on $[-r,r]$ with weights $r^2\Pr(|F|=r)$, as integration of $h'$ shows.
Thus $\mathbb E g_\alpha(F)$ decays exponentially while
$\mathbb E g_\alpha(F^*)$ has order $\alpha^{-1/2}$.

**Useful sufficient condition** (Theorem C). If $F$ has law $\sqrt V Z$
for independent $V\ge0,Z$ with $\mathbb EV=1$, Gaussian integration
by parts conditional on $V$ gives
$\Phi=-\operatorname{Cov}(V,(1+\alpha V)^{-1/2})>0$ for nonconstant
$V$. Indeed twice the covariance is the expectation of the product of
the differences of the two functions on independent copies of $V$.
The same argument with $\Pr(|\sqrt V Z|\le y\mid V)$ gives $M(y)>0$
for $y>0$. An affine Gaussian slice with a nonzero shift does not
automatically have this centered scale-mixture representation.

[Homogeneous blocks](RADIAL_MIXTURES.md) give this sign in every order
from two, including a sum with one asymmetric block after symmetrization.

## 2. Derivative energies and the heat interpolation

**Verified and extended** (Proposition 2 and Theorems 14, 37). Each
component of $D^rF$ has eigenvalue $d-r$ for $-L$, by commuting one
derivative at a time through $L$. The product rule for $L$ yields

$$
 -L u_r=2(d-r)(u_r-u_{r+1}),\qquad 0\le r<d .
 \tag{2}
$$

For a nonnegative sum of squares that measures the loss in the
gradient bound, see [derivative defects](DERIVATIVE_DEFECT.md).
Combining it with (2) also gives constraints on the square projections.

Taking means successively gives $\mathbb E\tau_r=1$ and $\tau_d=1$
since $D^dF$ is constant. The same calculation gives
$\Psi=\tfrac12\sum_{r=1}^{d-1}u_r/(d-r)$ with $-L\Psi=u_1$.
The identity $\Delta\tau_r=2(d-r)\tau_{r+1}$ used in Theorem 37 holds
when $F$ is homogeneous harmonic. For general chaos use (2).

Since $F^2$ is even of degree $2d$, iterating (2) gives

$$
 u_r=\sum_{m=1}^{d-r}
 \frac{\binom{d-r}m}{\binom dm}\,\Pi_{2m}(F^2).
 \tag{3}
$$

Indeed passage from $r$ to $r+1$ multiplies level $2m$ by
$1-m/(d-r)$. Thus $\Phi'_{F,r}(0)=\mathbb E[u_rF^2]/2>0$ for $r<d$.
The strict sign follows because $\tau_{d-1}$ is a quadratic form in $X$
of trace one, so its centered part, and hence $\Pi_2(F^2)$, is nonzero.
In particular $\Phi'(0)=(\mathbb EF^4-3)/6$, by zero bias with $h(x)=x^3$.

Write $P_\rho f(x)=\mathbb E f(\rho x+\sqrt{1-\rho^2}Z_n)$ for an
independent standard Gaussian vector $Z_n$, and $g=g_\alpha(F)$.
Then for every pure chaos

$$
 P_{\sqrt t}\tau_1=
 \sum_{r=1}^d\binom{d-1}{r-1}t^{d-r}(1-t)^{r-1}\tau_r,\qquad
 -\Phi=\int_0^1\mathbb E\langle\nabla P_{\sqrt t}\tau_1,
                      \nabla P_{\sqrt t}g\rangle\,\frac{dt}{t}.
 \tag{4}
$$

In fact $P_\rho$ multiplies level $j$ by $\rho^j$ by averaging the
Hermite generating function $e^{v\cdot x-|v|^2/2}$. The first identity
now follows from (3) and $\mathbb E\binom Km=\binom{d-1}m t^m$
for $K\sim\operatorname{Bin}(d-1,t)$, by counting subsets of successes.
For the second, differentiate $\mathbb E[P_{\sqrt t}\tau_1 P_{\sqrt t}g]$.
Each common level $j$ contributes the derivative of $t^j$, exactly the
gradient pairing divided by $t$ by Gaussian integration by parts.
Only finitely many levels contribute, since $\tau_1$ is polynomial.
The endpoints give $\mathbb E[\tau_1 g]-\mathbb E g$.

For homogeneous harmonic $F$, put $B=\sqrt t X$ and
$p_t(x)=\mathbb E g(x+\sqrt{1-t}Z_n)$. Homogeneity replaces
$t^{d-r}\tau_r(X)$ by $\tau_r(B)$. The two gradients in (4) then
supply a factor $t$. Dividing by $\mathbb E g$ gives precisely the
negative weighted sum in Theorem 37, with weights
$\binom{d-1}{r-1}(1-t)^{r-1}$ and integrands
$\langle\nabla\tau_r(B),\nabla\log p_t(B)\rangle$ averaged under
$p_t(B)/\mathbb E g$ times the law of $B$. This is the intermediate
Brownian marginal tilted at time one, by independent increments.
The calculation gives no sign for the gradient pairing.

## 3. The scalar and coupled telescoping identities

**Verified** (Theorems 28, 38 and the section “Look closely at Theorem 38
again”). Let $\mathcal L H=H''-xH'$, $b_r=2(d-r)/d$. Self-adjointness
in (2) and $L H(F)=d(\tau_1 H''(F)-F H'(F))$ imply

$$
 \mathbb E[((\mathcal L+b_r)H)(F)u_r-b_rH(F)u_{r+1}]
 =-\mathbb E[H''(F)u_1u_r] .
 \tag{5}
$$

Take $C^2$ tests of polynomial growth through two derivatives. In
particular $G(x)=[1+\alpha\int_0^x(x-v)g_\alpha(v)\,dv]/(1+\alpha)$
satisfies $(\mathcal L+1)G=g_\alpha$ by differentiation and evaluation
at zero. Thus

$$
 \Phi_{F,r}=\frac{\alpha}{1+\alpha}\mathbb E[g_\alpha(F)u_1u_r]
   +\mathbb E[G(F)((b_r-1)u_r-b_r u_{r+1})].
 \tag{6}
$$

At $d=2,r=1$ the second term vanishes and the first is strictly positive
by (3). For $d>2$, convexity of $G$ alone does not determine the remainder.

Alternatively choose $(\mathcal L+b_1)H_1=g_\alpha$ and
$(\mathcal L+b_r)H_r=b_{r-1}H_{r-1}$ for $2\le r<d$. The first forcing
has **positive** sign because $\mathbb E[g_\alpha(F)u_1]=-\Phi$.
Summing (5) yields $\Phi=\sum_r\mathbb E[H_r''(F)u_1u_r]$.
Such even solutions exist. For smooth even forcing $f$ with polynomially
bounded derivatives and $0<b<2$, a solution of $(\mathcal L+b)H=f$ is

$$
 H=\frac{\mathbb E f(Z)}b-\int_0^\infty
 e^{bs}(P_{e^{-s}}f-\mathbb E f(Z))\,ds .
$$

At large $s$ the difference is $O(e^{-2s})$ times a polynomial in $|x|$
by Taylor expansion in $\rho=e^{-s}$ at zero and evenness. The same
bound holds for the first derivative by oddness of $f'$, and higher
derivatives gain $\rho^j$. Gaussian integration by parts in $Z$ gives
$\partial_s P_{e^{-s}}f=\mathcal L P_{e^{-s}}f$ for $s>0$,
so integration verifies the equation. The resulting pointwise
quadratic form is still $u_1\sum_r H_r''u_r$. Its principal minor on
indices $1,r$ for $r>1$ has determinant $-(H_r'')^2/4$. The changed
basis alone cannot yield positivity on arbitrary vectors.

**One-dimensional check** (section 18 on pure Hermite powers).
For $\psi_j=\mathrm{He}_j/\sqrt{j!}$ and standard normal density $\varphi$,
$\psi_j'=\sqrt j\,\psi_{j-1}$ and
$(\varphi\psi_{j-1})'=-\sqrt j\,\varphi\psi_j$. The product rule and
summation therefore give

$$
 (1-\psi_{d-1}^2)\varphi=
 \left(\varphi\sum_{j=1}^{d-1}\psi_j\psi_{j-1}/\sqrt j\right)' .
$$

Integration against $g_\alpha(\psi_d)$ replaces the derivative by
the factor $\alpha\sqrt d\,\psi_d\psi_{d-1}$ multiplying the sum.
Even at $d=2$ the product changes sign, being proportional to
$x^2(x^2-1)$. This telescope establishes an identity only.

## 4. A direct check on the mode formula

**Verified** (Theorem 29). Fix $1\le m<d$, $z=\Pi_{2m}u_1$, $s=m/d$,
$A=-\mathbb E[z g_\alpha(F)]$ and $B=\mathbb E[u_1z g_\alpha(F)]$.
Pair $L g_\alpha(F)=d\alpha g_\alpha(F)[F^2+\tau_1(\alpha F^2-1)]$
with $z$ and use $-Lz=2mz$. This gives
$2sA=\alpha[2(1+\alpha)A'+A-2\alpha B'-B]$.
Subtracting $\alpha B/(1+\alpha)$ from $A$ and using integrating factor
$\alpha^{-s}(1+\alpha)^{s+1/2}$ yields

$$
 A=\frac{\alpha B(\alpha)}{1+\alpha}
  +(s-\tfrac12)\frac{\alpha^s}{(1+\alpha)^{s+1/2}}
    \int_0^\alpha w^{-s}(1+w)^{s-3/2}B(w)\,dw .
$$

The boundary term vanishes since $A=O(\alpha)$, $B=O(1)$ and $s<1$.
Summing gives $\Phi$ and combines the first terms into a weighted
square. The remaining integrands contain mixed products $u_1z$.
The coefficient $s-1/2$ alone does not supply their signs.

## 5. A higher derivative energy can increase under the tilt

**False** (the all-rung proposal in sections 9–10, later withdrawn in
“Clear Synthesis & Next Step”). For independent standard Gaussians $x,y$
put

$$
 P=\mathrm{He}_4(x)+4y\,\mathrm{He}_3(x)+2\mathrm{He}_4(y),\qquad
 F=P/\sqrt{216}.
$$

Orthogonality gives $\mathbb E P^2=24+16\cdot6+4\cdot24=216$.
The third derivatives of $P$ in order $xxx,xxy,xyy,yyy$ are
$24(x+y),24x,0,48y$, with multiplicities $1,3,3,1$. Hence

$$
 \tau_3=(4x^2+2xy+5y^2)/9,\qquad
 P=(Q_+-3)(Q_--3),\quad
 Q_\pm=x^2+2xy+2y^2\ \pm\sqrt2\,y(2x+y).
$$

The two level curves meet at $y=0,x^2=3$ and at
$x=-y/2,y^2=12/5$. All four crossings are transverse. Indeed the
difference of the forms vanishes on two distinct lines, with nonzero
gradient there away from the origin. Their average equals $3$ at every
crossing and has nonzero radial derivative. At all four points
$\tau_3=4/3$. Meanwhile $\nabla F=0$, so $\tau_1=0$ there.

In a small neighborhood of one crossing the factors $v=Q_+-3$ and
$w=Q_--3$ are coordinates with Gaussian density bounded below on a
square $[-h,h]^2$, and $1-\tau_3\le-1/6$. On
$\alpha^{-1/2}/h\le v\le h$, $0\le w\le\alpha^{-1/2}/v$, the tilt is
at least $e^{-1/432}$. This contributes at least a constant times
$(\log\alpha)/\sqrt\alpha$ to the negative part for all large $\alpha$.

On the compact set $\tau_3\le1$ the two factors never vanish together,
so $\max(|v|,|w|)\ge\eta>0$. The positive part is bounded by the sum
of the expectations of $e^{-\alpha\eta^2 v^2/432}$ and
$e^{-\alpha\eta^2 w^2/432}$. Both are $O(\alpha^{-1/2})$. Indeed,
condition on the uniform Gaussian direction $U$ in the plane. For
$q=Q_\pm(U)>0$, $Q_\pm=qR^2$ has density $e^{-z/(2q)}/(2q)$ at
$z>0$ because $R^2$ is exponential of mean two. This density is
bounded uniformly for $2\le z\le4$ by $1/(ez)$, and $q\le0$ gives no
mass there. Outside that interval the exponential test is uniformly
small. Consequently **$\Phi_{F,3}(\alpha)<0$ for all sufficiently large
$\alpha$**. This concerns the auxiliary sign only.

The failure persists in multilinear chaos. Fix a scale with strict
negativity and replace each Gaussian coordinate by a normalized sum
of $N$ independent copies. Project the resulting polynomial onto
squarefree monomials and normalize. In the expansion of a normalized
Hermite factor of degree $j$, the squared coefficient at copy counts
$(r_1,\ldots,r_N)$ is $j!/(N^j\prod r_i!)$ by the Hermite generating
function. Thus at most $\binom42/N$ of the squared norm is lost by
the union bound on collisions, with distinct original multi-indices
remaining orthogonal. The normalized projection converges in $L^2$
to the unprojected copy in this coupling. By (2) applied after scaling
to the difference, the third derivatives also converge in $L^2$,
hence $\tau_3$ converges in $L^1$. The unprojected copy preserves
the joint law of $F,\tau_3$ since the block embedding is isometric.
Boundedness and Lipschitz continuity of $g_\alpha$, with Cauchy–Schwarz
against the original $\tau_3$, give convergence of the tilted expectation.
Its strict negative sign therefore holds for all large $N$.

## 6. The ordinary Laplace comparison also fails

A different test suggested in [conversation A](SOURCES.md) compares
$\mathbb E g_\alpha(F)$ directly with $(1+\alpha)^{-1/2}$.
For $F=\mathrm{He}_3(X)/\sqrt6$ the roots are $0,\pm\sqrt3$.
For any polynomial $H$ a change of variable on disjoint neighborhoods
of those simple roots gives
$$
 \lim_{\alpha\to\infty}\sqrt\alpha\,\mathbb E[H(X)g_\alpha(F)]
 =\sqrt{\frac23}\left(H(0)+e^{-3/2}
 \frac{H(\sqrt3)+H(-\sqrt3)}2\right).
$$
Indeed, the local inverse Jacobian at each outer root is half the one
at zero. The Gaussian kernel in the new variable is an approximate
identity after multiplication by $\sqrt{\alpha/(2\pi)}$. The complement
contributes exponentially little since $|F|$ is bounded away from zero
there. For $H=1$ the limit is below one, as
$e^{3/2}>\sum_{j=0}^7(3/2)^j/j!>2+\sqrt6$.
Thus the ordinary transform is smaller than the Gaussian one at large
scales. This does not decide the zero-bias comparison (1).
In fact $\tau_1=(X^2-1)^2/2$ and $\tau_2=X^2$. The same formula gives
a positive leading coefficient for $\mathbb E[(\tau_1-\tau_2)g_\alpha(F)]$
and a negative one for $\mathbb E[(\tau_2-1)g_\alpha(F)]$.
Their sum has negative leading coefficient because $e^{-3/2}<1/2$.
Hence $\Phi_{F,1}$ is positive at large scales in this example.
