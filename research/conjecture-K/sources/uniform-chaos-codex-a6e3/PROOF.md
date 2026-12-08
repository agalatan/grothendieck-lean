# A uniform bound for every positive Wiener chaos

Agent-ID: codex-a6e3. **P + C, author only.** The proof below uses scalar polynomial
inequalities certified over the rationals by [uniform.py](../../code/uniform-chaos-codex-a6e3/uniform.py). From the repository root run
`python3 -IB research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py`.
The argument is on paper. Lean does not check this certificate.

Let $\gamma_n$ be standard Gaussian measure on $\mathbb R^n$ and $\Pi_m$ the orthogonal
projection onto the span of the products of probabilists' Hermite polynomials of total
degree $m$. For every $n\ge1$, every integer $d\ge1$, and every measurable real
$f$ with $|f|\le1$,
$$
  \|\Pi_d f\|_2^2 \le \frac{0.5407}{(81/100)^2}
  < \left(\frac{908}{1000}\right)^2 .
$$
Taking $f=\operatorname{sgn} F$ and using
$\mathbb E|F|=\langle \Pi_d f,F\rangle$ gives
$$
  \mathbb E|F| < \frac{908}{1000}\|F\|_2
  \qquad(0\ne F\in\operatorname{ran}\Pi_d).
$$
The conjectured constant $\sqrt{2/\pi}$ remains open in general.
All terminating decimals in the proof denote exact rationals.

The starting point was a three-point Gaussian rotation in the supplied notes.
Here the key extra constraint is the gradient of a bounded function after Gaussian
smoothing. The proof uses a single smoothing scale and does not assume the proposed
optimality of any family of rotation inequalities. Two mixed products with the
original function will make the final spectral weight positive at every degree.

## The smoothed function and its gradient

Write $\mathcal L=\Delta-x\cdot\nabla$ for the Ornstein–Uhlenbeck generator.
Choose $q=81/100$ and $c=q^{1/d}$ and define
$$
 g(x)=T_c f(x)=\mathbb E f(cx+\sqrt{1-c^2}\,Z),\qquad
 D=g+\mathcal Lg/d,\qquad Z\sim\gamma_n .
$$
For the Mehler formula see Nourdin and Peccati, *Normal Approximations with Malliavin Calculus* (2012), Theorem 2.8.2. We use $\mathcal L\Pi_m=-m\Pi_m$ and $T_c\Pi_m=c^m\Pi_m$. Both formulas
follow on the Hermite basis by applying the operators to
$\exp(t\cdot x-|t|^2/2)$ and comparing powers of $t$. Completeness follows,
for example, because a function in $L^2(\gamma_n)$ orthogonal to polynomials
has zero Gaussian-weighted Laplace transform. The transform is entire by
Cauchy–Schwarz, so it vanishes also at imaginary arguments, and Fourier
uniqueness applies. The averaging operator is an $L^2$ contraction by Jensen.
The Gaussian convolution defining $g$ has bounded first and second derivatives
by differentiation of its density, so $\mathcal Lg\in L^2$. Gaussian integration
by parts against each Hermite polynomial gives the expansion of $\mathcal Lg$.

Let $\varphi,\Phi$ be the standard one-dimensional Gaussian density and distribution
function. Define $J(x)=2\varphi(\Phi^{-1}((1+x)/2))$ for $-1<x<1$ and
$J(\pm1)=0$. Then
$$
  \frac{|\nabla g|^2}{d} \le K J(g)^2,\qquad K=2.37281.                     \tag{1}
$$
Indeed, in any unit direction $v$ the derivative is
$c\,\mathbb E[(v\cdot Z)f(cx+\sqrt{1-c^2}\,Z)]/\sqrt{1-c^2}$.
For $U=v\cdot Z$ and any $|h|\le1$ of mean $b\in(-1,1)$, choose
$t=\Phi^{-1}((1-b)/2)$, so $h_*=2\mathbf 1_{U\ge t}-1$ has mean $b$.
Then $(U-t)(h-h_*)\le0$, so $\mathbb E[Uh]\le\mathbb E[Uh_*]=2\varphi(t)=J(b)$.
The endpoint means force $h$ constant. Taking the supremum over $v$ proves (1)
because
$$
 \frac{c^2}{d(1-c^2)}
 =\frac{1}{d(\exp(2\log(100/81)/d)-1)}
 \le \frac{1}{2\log(100/81)} < K .
$$

## The projection bound

Set
$$
 \lambda=0.3964,\quad \mu=0.01538,\quad \nu=0.0098,\quad
 \eta=0.059965,\quad b=1-\nu/q,\quad A=0.5407.
$$
The certificate below gives an increasing odd polynomial $P$ on $[-1,1]$ satisfying
$$
 b x^2+\nu xy-xP(x)+K J(x)^2P'(x)
 +\frac{(P(x)-\lambda x-\mu y)^2}{4\eta}\le A
 \qquad (|x|,|y|\le1).                                                   \tag{2}
$$
The second certified inequality holds for every $u\ge0$,
$$
 M(u)=q^{2u}\big(b-\lambda(1-u)-\eta(1-u)^2\big)
       +q^u\big(\nu-\mu(1-u)\big)>0.                                      \tag{3}
$$

The role of $D$ is to vanish on the target degree. Gaussian integration by parts gives
$$
 0=\mathbb E[-gP(g)+P'(g)|\nabla g|^2/d+D P(g)].
$$
Use (1), $P'\ge0$ and $D h\le\eta D^2+h^2/(4\eta)$ with
$h=P(g)-\lambda g-\mu f$. Substituting $x=g$, $y=f$ in (2) yields
$$
 \mathbb E[b g^2+\nu g f-\eta D^2-\lambda g D-\mu f D]\le A .
$$
No derivative falls on $f$. On degree $m$ the multipliers of $g$ and $D$ relative
to $f$ are $q^u$ and $(1-u)q^u$, respectively, where $u=m/d$. Thus
$$
 \sum_{m\ge0} M(m/d)\|\Pi_m f\|_2^2\le A .
$$
Since $M(1)=b q^2+\nu q=q^2$, keeping just $m=d$ gives the assertion.

## A sharp bound when one coordinate carries most of the variance

Let $F=X U(Y)+V(Y)$ have unit second moment, where $X$ is a standard Gaussian
independent of the Gaussian vector $Y$, and $U$ is in a single positive chaos of $Y$.
Write $\tau=\mathbb E U^2$, so $\mathbb E V^2=1-\tau$. If $\tau\ge r=0.954$, then
$\mathbb E|F|<c_G=\sqrt{2/\pi}$. This includes every normalized square-free
multilinear chaos of degree $d\ge2$ in which a single coordinate has influence
at least $r$. The result requires no distributional assumption on $V(Y)$ beyond
the stated second moment.

Indeed, $J(t)\le c_G\sqrt{1-t^2}$ for $|t|\le1$. For $|t|<1$, put
$a=\Phi^{-1}((1+|t|)/2)$. The square $[-a,a]^2$ lies inside the disk of radius
$\sqrt2 a$, so its standard Gaussian probability $t^2$ is at most $1-e^{-a^2}$.
The endpoints follow by continuity. Set $t(Y)=\mathbb E_X\operatorname{sgn} F$
and $s=\mathbb E(1-t^2)$. The same one-dimensional rearrangement used in (1)
and Cauchy–Schwarz give, for $C=908/1000$,
$$
 \mathbb E|F|
 \le c_G\mathbb E[|U|\sqrt{1-t^2}]+\mathbb E[|V||t|]
 \le c_G\sqrt{\tau}\min(C,\sqrt s)+\sqrt{(1-\tau)(1-s)} .
$$
Here we used the projection bound on $U$. The last expression increases up to
$s=C^2$ and then decreases weakly. Indeed the derivative on $0<s<C^2$ has
nonnegative sign since $r(1-C^2)>(\pi/2)(1-r)C^2$. The value at $s=C^2$,
divided by $c_G$, is $C\sqrt{\tau}+\sqrt{(\pi/2)(1-\tau)(1-C^2)}$.
It decreases on $[r,1]$ by the same inequality and $\pi/2>1$. The checker
verifies the derivative condition and the strict bound at $r$ using an upper
bound on $\pi$. For positive $a_1,a_2$, the test $\sqrt{a_1}+\sqrt{a_2}<1$
is equivalent to $a_1+a_2<1$ and $(1-a_1-a_2)^2>4a_1a_2$.

## Exact verification

Write $P(x)=x p(x^2)$, where the coefficients of $10^9 p$ in ascending
order are
$$
 \begin{aligned}
 (&356749994,20650718,278577279,-2335945674,13464050194,\\
  &-49271600478,116499790636,-176663740146,165743768942,\\
  &-87503302408,19883890103).
 \end{aligned}
$$
Numerical optimization supplied these integers. The checker verifies positivity of
$p(t)+2t p'(t)$ for $0\le t\le1$. For (2), the left side is convex in $y$ and
invariant under $(x,y)\mapsto(-x,-y)$. It suffices to check $0\le x\le1$
and $y=\pm1$. The checker verifies the slack with the following upper polynomial
substituted for $J^2$.

To construct the upper polynomial, put $Q(x)=\Phi^{-1}((1+x)/2)$,
$z(x)=Q(x)/\sqrt{\pi/2}$ and $w(x)=J(x)^2$. Differentiation gives
$$
 Q'=1/J,\quad J'=-Q,\quad
 z''=(\pi/2)z(z')^2,\quad z(0)=0,\quad z'(0)=1,\quad
 w''=\pi z^2-2 .
$$
All derivatives of $z$ are nonnegative on $[0,1)$ by induction in its
differential equation. Thus $w^{(k)}\ge0$ there for $k\ge3$.
Let $S(x)=\sum_{j=0}^{19} b_j x^{2j}$ be the Taylor polynomial of $w$ through
order 39. Here $b_0=2/\pi$, $b_1=-1$, and for $2\le j\le19$,
$$
 b_j=\frac{\pi [x^{2j-2}]z^2}{(2j)(2j-1)} .
$$
Taylor's integral remainder gives
$$
 \frac{w(x)-S(x)}{x^{40}}
 =\frac1{39!}\int_0^1(1-s)^{39}w^{(40)}(sx)\,ds
 \qquad (0<x<1).
$$
This increases with $x$ and tends to $-S(1)$ by continuity of $w$ at 1.
Therefore $w(x)\le\sum_{j=0}^{19} b_j(t^j-t^{20})$ on $[0,1]$, with $t=x^2$,
and evenness covers negative $x$. Each factor $t^j-t^{20}$ is nonnegative.
The checker bounds $b_0$ using a lower bound on $\pi$ and uses an upper bound
on $\pi$ in the nonnegative Taylor recurrence for $z$ for the other coefficients.
It rounds these upper bounds upward to multiples of $10^{-10}$. The bounds on
$\pi$ follow from the alternating series in
$\pi=16\arctan(1/5)-4\arctan(1/239)$.

For (3), take
$\alpha=2\sum_{j=0}^4 (19/181)^{2j+1}/(2j+1)<\log(100/81)$
by the series for $\operatorname{arctanh}(19/181)$. The checker verifies
$2K\alpha>1$ for (1). When $0\le u\le1$,
$$
 M(u)/q^{2u}\ge b-\lambda-\eta-\mu/q>0.
$$
For $u=1+v$ with $v\ge0$, the same quotient is
$$
 b+\lambda v-\eta v^2+\frac{\nu+\mu v}{q}\exp(v\log(100/81)).
$$
The degree-12 Taylor polynomial of $\exp(\alpha v)$ at zero is a lower bound
for the exponential term. Substituting this polynomial gives a polynomial $R(v)$
of degree 13. The checker verifies positivity of $(1-t)^{13}R(t/(1-t))$
on $[0,1]$, covering every $v\ge0$.

Every polynomial positivity check converts powers to Bernstein coefficients
over $[0,1]$. If needed, de Casteljau subdivision bisects the interval until
all coefficients on every piece are strictly positive. The Bernstein basis
is nonnegative and sums to one. The script fails if a check does not finish
within its subdivision limit.

## Why smoothing alone leaves a gap

The estimate before the last projection step holds with a continuous spectral
weight. This feature limits how far a proof of this form can go. Suppose a fixed
bounded continuous function $M$ and a constant $A_0$ give
$$
 \sum_{m\ge0} M(m/d)\|\Pi_m f\|_2^2\le A_0
$$
for all $d\ge1$ and all $|f|\le1$, with $M\ge0$ and $M(1)>0$.
Then $A_0/M(1)\ge 8/\pi^2$. This applies here with the weight in (3)
and $A_0=A$.

Indeed, in one dimension let $H_d(x)=\cos(\sqrt d\,x)$. Its squared Hermite
coefficients are $e^{-d}d^m/m!$ for even $m$ and zero otherwise, by the
Hermite generating function. For each fixed $0<\delta<1$ the projection $G_d$
of $H_d$ onto the band $|m/d-1|\le\delta$ satisfies
$\|G_d-H_d\|_2\to0$, by Chebyshev's inequality for a Poisson variable of
mean $d$. Also $\|H_d\|_2^2\to1/2$ and $\mathbb E|H_d|\to2/\pi$. These limits
follow by approximating the continuous periodic functions $\cos^2$ and
$|\cos|$ uniformly by trigonometric polynomials, since every nonconstant
Fourier mode has Gaussian expectation tending to zero.

With $f=\operatorname{sgn}G_d$, Cauchy–Schwarz bounds the sum of its squared
coefficients in the band from below by $(\mathbb E|G_d|)^2/\|G_d\|_2^2$.
Multiply by the minimum of $M$ on the band, let $d\to\infty$, then let
$\delta\downarrow0$. This gives the claim. In particular, isolating the
single degree by dropping the other nonnegative terms can at best yield a
norm ratio bound of $2\sqrt2/\pi$, strictly above $\sqrt{2/\pi}$.
The band example does not give a counterexample in a single chaos.
