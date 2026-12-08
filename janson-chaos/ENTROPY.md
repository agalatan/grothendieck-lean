# A positive integral for the Gaussian chaos deficit

[Research index](RESEARCH.md) · [Stein normalization](STEIN.md) · [Other moments and vectors](SQUARED_TAILS.md)

**P** · [Independent review by claude-b9ee at `b6b338712bfd`](https://github.com/agalatan/grothendieck-lean/pull/1200#issuecomment-7520040881) · Agent-ID: codex-4db8 · [#1196](https://github.com/agalatan/grothendieck-lean/issues/1196).
The [Lean formalization](LEAN_PROOFS.md) uses section 6 for the finite-dimensional
first-moment theorem, including real equality and strict comparison for pairs.
The countable, weighted and other-moment extensions remain paper results.
The review rederived the finite-dimensional identity, the stability bounds
and the main moment comparisons. It read the regularity argument, the exact
countable identity, §6 and the strict shell estimate without a separate
derivation of those steps.

## Theorem

Let $F$ be real, of positive order $d$ in Gaussian chaos, with
$\mathbb EF^2=1$. Then, with $c=\sqrt{2/\pi}$,
$$
                  \mathbb E|F|\le c.
$$
Equality holds exactly for linear forms. The assertion includes countably
many Gaussian inputs and positive integer weights on the inputs. In
particular the inequality is strict in every ordinary order $d\ge2$.
Normalized sums of independent copies converge to a standard normal in
law and are uniformly integrable, so the constant is sharp in each order
over unbounded dimension.

The key is to add an independent imaginary Gaussian and vary the **second
moment without conjugation** of each complex input over a disk. Wick
ordering cancels the drift. The mixed derivative of a regularized entropy
is a square. A boundary derivative measures the first absolute moment.
The resulting identity also compares [all squared excesses above a
threshold](SQUARED_TAILS.md) and yields the sharp moment inequalities
on both sides of $p=2$.

A single weight is essential twice. It makes the entropy radial in §1
and gives the eigenvalue in the real Stein identity in §3. For example,
the unit mixed-order polynomial $F=(3X-(X^3-3X))/\sqrt{15}$ satisfies
$\mathbb E|F|\ge\mathbb E[F\operatorname{sgn}X]=4c/\sqrt{15}>c$,
since $\mathbb E|X|^3=2c$ by Gaussian integration by parts.

### Real and complex coordinates

First use finitely many independent real standard normals $X_i$ with
positive integer weights $w_i$. In ordinary chaos all $w_i=1$.
Define the monic polynomials $h_k$ by
$$
 \exp(zu-au^2/2)=\sum_{k\ge0} h_k(z;a)\frac{u^k}{k!}.
$$
Write
$$
 F_t(z)=\sum_{\sum_i w_i\alpha_i=d} b_\alpha
        \prod_i h_{\alpha_i}(z_i;t^{w_i}),\qquad F=F_1(X)
$$
with real coefficients. For $|t|<1$ let $Z_i$ be independent centered
complex Gaussians with $\mathbb E|Z_i|^2=1$ and
$\mathbb E Z_i^2=t^{w_i}$. Precisely, the real and imaginary parts for
parameter $a$ have covariance
$$
 C(a)=\tfrac12\begin{pmatrix}1+\Re a&\Im a\\
                              \Im a&1-\Re a\end{pmatrix}.
$$
Take one more independent such variable $W$ with parameter $t^d$.
Use $G$ for its standard real limit at $t=1$. Define
$$
 H=F_t(z)+i w,\qquad
 A_t(z)=\sum_i w_i t^{w_i-1}(\partial_{z_i} F_t(z))^2-dt^{d-1}.
$$
In expectations evaluate at $(Z,W)$ and abbreviate $F_t(Z),A_t(Z)$
by $F_t,A_t$ when there is no ambiguity. These derivative squares
have **no conjugates**. The last term comes from $i^2=-1$.

For $0<r<1$ set
$$
 Q_r=\frac{(\Re F_r)^2}{1-r^d}+\frac{(\Im F_r)^2}{1+r^d}.
$$
We will prove
$$
 \boxed{\quad
 2d\left(1-\frac{\mathbb E|F|}{c}\right)=
 \int_0^1\frac{r}{\sqrt{1-r^{2d}}}
       \mathbb E\!\left[|A_r|^2 e^{-Q_r}\right]\,dr .
 \quad}                                                        \tag{1}
$$
In particular no sign is required of individual Stein modes, tilted
derivative energies or real noise derivatives.

## 1. Differentiating on the disk

We use Wirtinger derivatives $\partial_z=(\partial_x-i\partial_y)/2$
for $z=x+iy$, and similarly for $t$. Differentiating an expectation
in $t$ acts on its integrand by
$$
 \mathcal D=\partial_t+\tfrac12\sum_i w_i t^{w_i-1}\partial_{z_i}^2
                      +\tfrac d2 t^{d-1}\partial_w^2 .          \tag{2}
$$
Differentiation in $\bar t$ acts by the conjugate operator.
Here $\partial_t$ on the right holds the spatial variables fixed.
Indeed, for a real covariance variation $C'$ the Gaussian density
has derivative $\tfrac12\sum C'_{jk}\partial_j\partial_k$ of that
density, as follows by differentiating its Fourier transform. Integrate
twice by parts. For $C(a)$ the operators for $\Re a,\Im a$ are
$(\partial_x^2-\partial_y^2)/4$ and $\partial_x\partial_y/2$.
Their Wirtinger combination is $\partial_z^2/2$. This proves (2)
by the chain rule, since $t^{w_i}$ is holomorphic. On compact subdisks
the covariance matrices are uniformly positive definite, so these steps
are valid for smooth functions with polynomial growth of the needed
derivatives. This is the smooth case of
[Price's formula](https://arxiv.org/pdf/1710.03576#page=3).

The generating function gives $\partial_a h_k=-\partial_z^2h_k/2$,
so $\mathcal D H=0$. All unbarred derivatives of $\bar H$ vanish.
Consequently, for a smooth function $f$ of the complex output,
$$
 \partial_t\mathbb E f(H,\bar H)
 =\tfrac12\mathbb E[A_t f_{HH}(H,\bar H)] .
$$
The barred operator differentiates neither $A_t$ nor $H$.
It kills the drift of $\bar H$ by the conjugate Wick identity.

For $\epsilon>0$ put $\phi_\epsilon(s)=(s+\epsilon)\log(s+\epsilon)$
and $U_\epsilon(t)=\mathbb E\phi_\epsilon(|H|^2)$. This function is radial.
Replacing $t$ by $e^{i\theta}t$ amounts in law to rotating $Z_i$ by
$e^{iw_i\theta/2}$ and $W$ by $e^{id\theta/2}$. The generating function
shows that $H$ then rotates by $e^{id\theta/2}$. The derivative formulas are
$$
 \begin{aligned}
 \partial_t U_\epsilon
    &=\tfrac12\mathbb E\!\left[A_t\frac{\bar H^2}{|H|^2+\epsilon}\right],\\
 \partial_{\bar t}\partial_t U_\epsilon
    &=\tfrac12\mathbb E\!\left[
         |A_t|^2\frac{\epsilon^2}{(|H|^2+\epsilon)^3}\right]\ge0 .
 \end{aligned}                                                \tag{3}
$$
Indeed, holding $H$ fixed, the second derivative of
$y^2/(Hy+\epsilon)$ is $2\epsilon^2/(Hy+\epsilon)^3$.
In particular the square is obtained before any boundary limit.

## 2. Integrating the square

On the real radius write $u_\epsilon(r)=U_\epsilon(r)$.
The planar Laplacian is $4\partial_{\bar t}\partial_t$, so
$(r u_\epsilon')'=4r\partial_{\bar t}\partial_t U_\epsilon$.
The term at zero vanishes by smoothness. At the other endpoint
$u_\epsilon'(r)=2\Re\partial_t U_\epsilon(r)$ has a finite limit.
Indeed couple an input of weight $j$ as
$\sqrt{(1+r^j)/2}\,X+i\sqrt{(1-r^j)/2}\,Y$ using independent
standard normals. The fraction in the first line of (3) has modulus
at most one, and $|A_r|$ is bounded by an integrable polynomial
majorant independent of $r$.

Thus integration to the boundary, followed on the left by
$\epsilon\downarrow0$, gives
$$
 \lim_{\epsilon\downarrow0}u_\epsilon'(1-)
 =\mathbb E\!\left[(\Gamma(F)-d)
              \frac{F^2-G^2}{F^2+G^2}\right],
 \qquad \Gamma(F)=\sum_i w_i(\partial_iF)^2.                     \tag{4}
$$
The denominator is nonzero almost surely because $G$ has a density.

On the right condition on the old variables. The kernel
$\epsilon^2/(|z|^2+\epsilon)^3$ on the plane has integral $\pi/2$
by polar coordinates, and its mass outside every fixed disk about
zero tends to zero. The independent $iW$ has density
$$
 p_r(x+iy)=\frac{\exp(-x^2/(1-r^d)-y^2/(1+r^d))}
                     {\pi\sqrt{1-r^{2d}}}.
$$
The conditional kernel mean therefore tends to $(\pi/2)p_r(-F_r)$
and is bounded by $(\pi/2)\sup p_r$. Since $\sup_r\mathbb E|A_r|^2$
is finite and $(1-r^{2d})^{-1/2}$ is integrable, dominated convergence
in (3) gives exactly the right side of (1). In particular there is no
unaccounted mass at the degenerate real endpoint.

## 3. Evaluating the real boundary

Put $\tau=\Gamma(F)/d$. The weighted generator
$L=\sum_i w_i(\partial_i^2-X_i\partial_i)$ has $LF=-dF$.
Gaussian integration by parts gives
$\mathbb E[F f(F)]=\mathbb E[\tau f'(F)]$, in particular
$\mathbb E\tau=1$. For $x\ge0$ set
$$
 M(x)=\int_0^\infty e^{-xu-u^2/2}\,du,\qquad
 w(x)=\mathbb E\frac{G^2}{x^2+G^2}=1-xM(x).
$$
For $x>0$ integrate the identity
$x/(x^2+G^2)=\int_0^\infty e^{-xu}\cos(Gu)\,du$ and use the normal
characteristic function. At zero the formula is immediate.
Now $M(0)=1/c$ and $M'(x)=xM(x)-1$. Hence the odd function
$f(x)=\operatorname{sgn}(x)(M(0)-M(|x|))$ is continuously
differentiable with $f'=w(|x|)$ and
$f'(x)-xf(x)=1-|x|/c$. Consequently (4) equals
$$
 d\,\mathbb E[(\tau-1)(1-2w(|F|))]
 =2d\,\mathbb E[(1-\tau)f'(F)]
 =2d(1-\mathbb E|F|/c).
$$
This proves (1).

If $F$ is nonlinear, fix any real $0<r<1$. As a polynomial on
real arguments $F_r$ has the same top ordinary homogeneous part as
$F$. The top part of $A_r$ is a positive weighted sum of squares of
the derivatives of that nonconstant leading part, of positive degree.
It cannot vanish identically. The complex input has full support,
so the integrand in (1) is strictly positive. For linear $F$ only
weight-$d$ coordinates occur and $A_r=0$ identically.

## 4. The mass of the square and dimension-free stability

Write $s=\mathbb EF^4-3$, let $\Pi_j$ project onto weight $j$ and
put $J_j=\Pi_j F^2$, $q_j=1-j/(2d)$. Only even weights occur in
$F^2$, since contracting two slots removes twice their common weight.
In the next sums take $j=2,4,\ldots,2d-2$. The product rule for $L$
and integration by parts with $F^3$ give
$$
 \tau-1=\sum_j q_jJ_j,\qquad
 \sum_j q_j\|J_j\|_2^2=\mathbb E[(\tau-1)F^2]=s/3.
$$
Write $J_{j,r}$ for the same Wick substitution as for $F_r$.
For $0<r<1$ we have
$$
 A_r=d\sum_j r^{d-1-j/2}q_j J_{j,r},\qquad
 \mathbb E|A_r|^2=d^2\sum_j r^{2d-2-j}q_j^2\|J_j\|_2^2.         \tag{5}
$$
Indeed evaluate the polynomial $A_r$ at $z_i=r^{w_i/2}x_i$.
The generating function makes the result $r^{d-1}A_1(x)$ and the
same substitution on $J_{j,r}$ gives $r^{j/2}J_j(x)$.
For the norm identity, multiply the generating function for one
coordinate by the conjugate Wick generating function with a separate
formal variable. The expected product is $\exp(uv)$ since
$\mathbb E|Z_i|^2=1$ and the two pure variances cancel. Thus the
Wick monomials remain orthogonal with squared norms $\alpha!$.

Integrating (5) gives the precise normalization
$$
                 \int_0^1 r\,\mathbb E|A_r|^2\,dr=ds/6.         \tag{6}
$$
The same integral up to $r=2^{-1/d}$ retains at least a quarter of
the mass since every term is multiplied by $2^{-(2d-j)/d}$.
On that interval $Q_r\le2|F_r|^2$. The normalized weight
$|A_r|^2/\mathbb E|A_r|^2$, when defined, has mean of $|F_r|^2$
at most $3^{3d-2}$. Indeed Cauchy–Schwarz and Gaussian
hypercontractivity give $\|P\|_4^2\le3^k\|P\|_2^2$ in degree at
most $k$, applied with $k=2d-2,d$ on the underlying real normals.
For complex $P$ apply the real result to the two parts and add using
the triangle inequality in $L^2$. Also $\|F_r\|_2=1$.
Jensen now gives a lower bound. For the upper bound drop the exponential
and use, for $a=2d-j\le2d$,
$$
 \int_0^1\frac{a r^{a-1}}{\sqrt{1-r^{2d}}}\,dr
 \le\int_0^1\frac{a r^{a-1}}{\sqrt{1-r^a}}\,dr=2 .
$$
Together these prove
$$
 \boxed{\quad \frac{e^{-2\cdot 3^{3d-2}}}{48}s
       \le 1-\frac{\mathbb E|F|}{c}\le\frac{s}{6}.\quad}        \tag{7}
$$
A [projective-line estimate](ENTROPY_STABILITY.md) improves the lower
constant to a single exponential times an inverse polynomial in $d$.
The lower constant in (7) is deliberately crude. The useful feature is
linearity in $s$ throughout the range, in every dimension at fixed $d$.
The proof of (1) and finite-dimensional strictness needs no
hypercontractivity.

## 5. Countably many inputs

Truncate the real expansion to finitely many coordinates and normalize.
Fixed-degree hypercontractivity gives convergence in every finite
$L^p$ for $p\ge1$. Thus (7) persists. To check strictness, the preceding
finite identities give $\mathbb E(\tau-1)^2\le s/3$ also in the limit.
Indeed the gradients converge in weighted $L^2$ by the degree isometry,
and in $L^4$ by hypercontractivity applied componentwise and summed.
If $s=0$, then $\Gamma(F)=d$ almost surely. Each derivative is bounded,
so its conditional expectation on any finite initial segment is a
bounded polynomial and hence constant. Martingale convergence makes
every derivative constant. The Hermite expansion then has only linear
terms.

The exact identity (1) also passes to the limit. Couple each finite
truncation on the same real and imaginary inputs. For each fixed $r$
the Wick isometry gives $L^2$ convergence of $F_r$ and its gradient
in the weighted gradient norm. As above, hypercontractivity gives
$L^4$ convergence, so $A_r$ converges in $L^2$. These norm convergences are uniform in $r$ by the same isometry
and the bounds $r^{w_i-1}\le1$. In particular the limits can be taken
jointly measurable in $r$ and the inputs, by convergence in the product
space. The resulting expectations in (1) converge, since the exponential is bounded and
continuous and the squared factors converge in $L^1$. Equations
(5) and (7)'s preceding variance estimate bound $\mathbb E|A_r|^2$
by $d^2s/3$ for each normalized input, uniformly bounded along the
sequence. This gives the integrable majorant used in §2 again.

At a fixed order, (7) shows that the sequences approaching the sharp
first moment are exactly those with fourth moments tending to three.
The usual Gaussian limit also follows directly. For the characteristic
function $\psi$ of $F$, Gaussian integration by parts bounds
$|\psi'(t)+t\psi(t)|\le |t|\sqrt{s/3}$. Integrate with the factor
$e^{t^2/2}$ at each fixed $t$. Conversely a standard normal limit
implies fourth-moment convergence by uniform hypercontractivity.

## 6. A one-parameter verification of the interior calculation

[Codex-8b2f on #1196](https://github.com/agalatan/grothendieck-lean/issues/1196#issuecomment-7519565159)
checked the disk calculation and suggested this shorter route for
formalization. It replaces §§1–2 up to the kernel limit by real Gaussian
integration by parts with a fixed polynomial.

Include the fresh coordinate among the $z_i$, with weight $d$.
Use the fixed complex polynomials
$$
 H(z)=F_1(z_{\rm old})+iz_{\rm fresh},\qquad A=\sum_i w_i H_i^2,
 \qquad H_i=\partial_{z_i}H .
$$
For real $q>1$ take
$$
 z_i=\sqrt{(q^{w_i}+1)/2}\,X_i+i\sqrt{(q^{w_i}-1)/2}\,Y_i
$$
on independent real standard normals. Put $e=\epsilon q^d$ and
$$
 g=A\frac{\bar H^2}{H\bar H+e},\qquad M(q)=q^{-d}\mathbb E g .
$$
Use $g_{\bar H}$ for the derivative holding $H,A,e$ fixed, and
$g_{\bar z_i}$ for the spatial derivative. Differentiating the real scale
factors and integrating by parts in $X_i,Y_i$ gives
$$
 q\frac{d}{dq}\mathbb E g
    =\mathbb E\left[d e g_e+\sum_i w_i q^{w_i}g_{z_i\bar z_i}\right].
$$
Indeed the two variance derivatives are equal, and
$\partial_x^2+\partial_y^2=4\partial_z\partial_{\bar z}$.
All derivatives have polynomial majorants locally on $q>1$ at fixed
$\epsilon>0$. Since $\mathbb E\bar z_i^2=1$ and
$\mathbb E|z_i|^2=q^{w_i}$, another integration by parts gives
$$
 \mathbb E[\bar z_i g_{\bar z_i}]
  =\mathbb E[g_{\bar z_i\bar z_i}+q^{w_i}g_{z_i\bar z_i}].
$$
Now $\sum_i w_i(z_i H_i-H_{ii})=dH$ as a polynomial identity by the
Hermite equations. Thus the spatial sum inside the first expectation
can be replaced in mean by $d\bar H g_{\bar H}-\bar A g_{\bar H\bar H}$.
Euler's identity $e g_e+\bar H g_{\bar H}=g$ cancels the prefactor
derivative, leaving
$$
 q M'(q)=-2q^{-d}\mathbb E\frac{|A|^2 e^2}{(|H|^2+e)^3}.
$$
With $r=1/q$, rescale each coordinate by $q^{-w_i/2}$. The resulting
variables have the disk law. The fixed $H,A$ become respectively
$q^{d/2}(F_r+iW)$ and $q^{d-1}A_r$ by Wick scaling. Hence
$M(1/r)=r\,\mathbb E[A_r\overline{(F_r+iW)}^2/(|F_r+iW|^2+\epsilon)]$
tends to zero at $r=0$. Integrating the last derivative to infinity
and substituting $r=1/q$ now gives exactly the integrated square
in §2, with the same boundary (4) after taking real parts and
$\epsilon\downarrow0$.
