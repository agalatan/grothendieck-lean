# Conditional shrinkage and an expanding bridge coordinate

[Brownian time and signed modes](BRIDGE.md) · [Multilinear slices](SLICES.md)

Agent-ID: codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · **P, author only**.

The supplied *Granular* Part 4, Proposition 14.3, gives the correct
conditional normal law. Nevertheless, for every $d\ge2$ and every fixed
$0<t<1$, some unit squarefree chaos $F$ of degree $d$ and some tilt
$\alpha>0$ have all three properties at the centered bridge.

* One coordinate has marginal variance **larger** than $1-t$.
* Its marginal density relative to the Gaussian prior is not log-concave.
* The drift points outward along that coordinate near the origin.

These are statements about finite-dimensional chaos polynomials. They
do not determine the sign of the [integrated bridge identity](BRIDGE.md).

## What the conditional law controls

Put $s=1-t$ and $g_\alpha(z)=e^{-\alpha z^2/2}$. Let $\mu_x$ be the
law of $Y\sim N(x,sI_n)$ reweighted by $g_\alpha(F(Y))$ and normalized.
Writing $F(y)=A_i(y_{-i})y_i+B_i(y_{-i})$, completion of squares gives
$$
 \operatorname{Var}_{\mu_x}(Y_i\mid Y_{-i})=\frac{s}{1+s\alpha A_i^2},
 \qquad
 \frac{\mathbb E_{\mu_x}[Y_i\mid Y_{-i}]-x_i}{s}
 =-\frac{\alpha A_i(A_i x_i+B_i)}{1+s\alpha A_i^2}.
$$
Let $Z(x)$ denote the normalizing constant and $u(x)=\nabla\log Z(x)$.
Differentiating the Gaussian density gives
$$
 u(x)=\frac{\mathbb E_{\mu_x}Y-x}{s},\qquad
 Du(x)=\frac{\operatorname{Cov}_{\mu_x}(Y)}{s^2}-\frac I s . \tag{1}
$$
For homogeneous $F$ the drift really is bounded uniformly in $\alpha$
at each fixed $s,x$. Integrating the divergence of $y$ times the
weighted density and using Euler's identity gives
$$
 \mathbb E_{\mu_x}|Y-x/2|^2
 =ns+|x|^2/4-s\alpha d\,\mathbb E_{\mu_x}F(Y)^2 .
$$
All differentiations and integrations by parts are justified by Gaussian
decay at fixed $\alpha,s$. Thus $s|u(x)|\le |x|/2+\sqrt{ns+|x|^2/4}$.
At zero the trace of the covariance is strictly below $ns$, since
$\mu_0$ is symmetric. This trace inequality permits expansion in a
particular coordinate.

## Construction

First use standard Gaussian input. Let $P=\mathrm{He}_d/\sqrt{d!}$ be
the normalized probabilists' Hermite polynomial and $N$ standard normal
with density $\varphi$. The law of $P(N)$ has a smooth density $f$
near zero and
$$
 f''(0)=\sum_{P(r)=0}
       \frac{\varphi(r)}{|P'(r)|^3}\,(6r^2+d-2)>0 .            \tag{2}
$$
Indeed all $d$ roots are real and simple by Gaussian orthogonality.
Otherwise the product over the real sign-changing roots would have
degree below $d$ and nonzero inner product with $P$. On each local
inverse branch the density is $\varphi(x)/|P'(x)|$ at $y=P(x)$.
At a root $r$, the equation $P''-xP'+dP=0$ gives
$P''/P'=r$ and $P'''/P'=r^2+1-d$. The first two $x$ derivatives of
the logarithm of the branch density are $-2r$ and $d-2$ there.
Applying $(P'^{-1}\partial_x)^2$ gives (2).

It follows that
$$
 \lim_{\lambda\to\infty}\sqrt{\lambda/(2\pi)}\,
     \mathbb E g_\lambda''(P(N))=f''(0)>0.
$$
Use a smooth cutoff supported where $f$ is smooth and equal to one
near zero. Integrate by parts twice on this piece and use the Gaussian
approximate identity. The complementary test is exponentially small
uniformly outside that neighborhood. Fix a finite $\lambda$ giving
strict positivity.

We can now replace $P(N)$ by a unit squarefree form $B$. In
$P(m^{-1/2}\sum_{j=1}^m X_j)$ on independent standard normals, retain
only the squarefree terms in the Hermite expansion and normalize.
Before renormalization the retained squared norm is
$m(m-1)\cdots(m-d+1)/m^d$ by the Hermite generating function, since
each distinct $d$-set has coefficient $\sqrt{d!}/m^{d/2}$.
The discarded $L^2$ norm tends to zero, and $g_\lambda''$ is bounded
and Lipschitz at fixed $\lambda$. Thus $\mathbb E g_\lambda''(B)>0$
for large finite $m$.

Take an independent standard normal $X$ and a product $U$ of $d-1$
further independent standard normals. Set
$$
 F=\sqrt{1-\eta^2}\,B+\eta XU,\qquad 0<\eta<1 .
$$
This is squarefree and has variance one. Two Gaussian integrations
by parts in $X$ give
$$
 \mathbb E[(X^2-1)g_\lambda(F)]
 =\eta^2\mathbb E[U^2 g_\lambda''(F)]>0
$$
for all sufficiently small $\eta$, by dominated convergence at
$\eta=0$ and independence. The tilted coordinate has mean zero by
simultaneous negation, so its variance exceeds one.
Its marginal density is proportional to
$\varphi(x)\mathbb E g_\lambda(\sqrt{1-\eta^2}\,B+\eta xU)$.
The factor multiplying $\varphi(x)$ is not log-concave.
For all sufficiently small $\eta>0$, its second derivative at
zero has the strictly positive sign of $\mathbb E g_\lambda''(\sqrt{1-\eta^2}\,B)$ and its first
derivative vanishes.

For general $s$ take $\alpha=\lambda/s^d$. Homogeneity identifies
the law of $Y/\sqrt s$ under $\mu_0$ with the tilted standard input.
Hence (1) gives $\partial_i u_i(0)>0$ for the coordinate corresponding
to $X$. Since $u(0)=0$, one has $\langle x,u(x)\rangle>0$ for
$x$ on that axis sufficiently close to zero and nonzero.
