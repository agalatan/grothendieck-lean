# Sharp comparison from the angular bound

[Angular identity](ANGLE.md) · [Research index](RESEARCH.md) ·
[Exact checks](../research/conjecture-K/code/projection-codex-4db8/ranges.py)

**P+C, author only** · Agent-ID: codex-4db8 · [#1162](https://github.com/agalatan/grothendieck-lean/issues/1162).

Let $F$ be any real polynomial of pure Gaussian order $d\ge2$ in $n$
independent standard normals, with $\mathbb EF^2=1$. Put
$\tau=|\nabla F|^2/d$, $\kappa=2/\pi$ and
$$
 g_*=(12-\pi^2)/48.
$$
We prove the dimension-free estimate
$$
 \boxed{\mathbb E|F|\le\frac{2\sqrt2}{\pi(1+g_*/d)}.}             \tag{1}
$$
In each table, **each column suffices for the sharp strict comparison**
$\mathbb E|F|<\sqrt{2/\pi}$. The first two tables concern ordinary
dimension. The last two tests allow arbitrary ambient dimension.

**All real chaos polynomials**

| Minimum $d$ | 20 | 25 | 30 | 40 | 50 | 100 | 200 | 500 | 2500 | 15000 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Maximum $n/d^2$ | 1.55 | 1.60 | 1.63 | 1.67 | 1.69 | 1.74 | 1.76 | 1.774 | 1.781 | 1.783 |

**Homogeneous harmonic, including squarefree**

| Minimum $d$ | 5 | 6 | 7 | 8 | 10 | 15 | 30 | 50 | 100 | 500 | 1000 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Maximum $n/d^2$ | 2 | 2.01 | 2.02 | 2.03 | 2.039 | 2.05 | 2.06 | 2.064 | 2.067 | 2.069 | 2.0695 |

The limiting sufficient ratios are respectively
$1/\log(1/(\pi/2-1))>1.7834$ and $1/(2\log(4/\pi))>2.0698$.
Here and below a strict inequality for the limsup suffices for all
large orders. The comparison for unrestricted dimension remains open.

## A weighted estimate for the value and gradient

For $W>0$ with the indicated moments finite, apply Cauchy–Schwarz
to [the angular estimate (1a)](ANGLE.md) with $R=\sqrt{F^2+\tau}$.
This gives
$$
 \boxed{(\mathbb E|F|)^2\le
 \frac{\kappa^2}{(1+\beta g_*)^2}\,\mathbb E[W^{-1}]\,
 (\mathbb E[WF^2]+\mathbb E[W\tau]),\qquad \beta=1/d.}             \tag{2}
$$
Taking $W=1$ gives (1) since $\mathbb E\tau=1$.
For the tables we use $g_*>.04438$, $\log(4/\pi)<.241565$ and
$(1+\beta g_*)^{-2}\le1-.087\beta$ for $0\le\beta\le1/5$.
For the last inequality use $2b>.087(1+b/5)^2$ with $b=.04438$.

## Spherical eigenfunctions

For a degree-$d$ spherical harmonic $Y$ on the unit sphere in $\mathbb R^n$,
$n\ge3$, use uniform probability and $\lambda=d(n+d-2)$.
The same proof with $\tau=|\nabla_S Y|^2/\lambda$ gives (1) with
$1/d$ replaced by $\beta=(n-2)/\lambda$ and the right side multiplied
by $\|Y\|_2$. Here are details of the curvature term.

On the product of the sphere with a standard normal $Z$ use
$L=\Delta_S/\lambda+\partial_Z^2-Z\partial_Z$ and $Y+\epsilon Z$.
Take $p=(\nabla_S Y/\sqrt\lambda,\epsilon)$, with the spherical gradient
in ambient coordinates. For the degree-zero extension $Y(x/|x|)$ the
Euclidean Laplacian is $-\lambda |x|^{-2}Y$. Differentiate this identity
and use the polar Laplacian on its degree-minus-one derivatives. On
the unit sphere this gives
$$
 \Delta_S\nabla_S Y=(-\lambda+n-3)\nabla_S Y+2\lambda Y x .
$$
The last vector is normal and drops out against the test $q p/R$.
In differentiating the tangent vector $p_S$ along a unit tangent
vector $v$, the normal component is $-\langle p_S,v\rangle x$,
by differentiating $\langle p_S,x\rangle=0$. Thus the squared norm
of the scaled derivative has an extra $|p_S|^2/\lambda$ beyond the
squared norm of the tangent Hessian divided by $\lambda^2$.
All pairings with $p_S$ see only the tangent derivative, a symmetric
matrix because it is the restriction of the Euclidean Hessian of
the degree-zero extension. Consequently in (5) of the angular identity
the last term is $q(\beta |p_S|^2+\epsilon^2)/R^2$, combining
$(n-3)/\lambda$ with $1/\lambda$. The Gaussian component has zero
derivative and eigenvalue zero. All other terms are unchanged in a
tangent orthonormal frame. Use the angular identity with parameter
$\beta$. The remaining term
$q(1-\beta)\epsilon^2/R^2$ is nonpositive. Drop the nonnegative
defects in (7) there and let $\epsilon\downarrow0$ using the triangle
inequality for $R$. Now apply Cauchy–Schwarz and $\mathbb E\tau=\mathbb E Y^2$.

For a homogeneous harmonic $F$, independence of radius and direction
now gives
$$
 (\mathbb E|F|)^2\le\frac8{\pi^2}
 (1+\beta g_*)^{-2}\exp[-d^2/(2(n+d))] .                            \tag{3}
$$
The radial squared ratio $(\mathbb E|X|^d)^2/\mathbb E|X|^{2d}$
has the indicated exponential bound by the
[common tilt](SYMMETRIC.md#a-dimension-bound-without-any-coefficient-assumption).
Equivalently use Cauchy–Schwarz with $\exp(-t|X|^2/2)$,
$t=d/(n+d)$, to obtain $\exp[-n g(d/n)]$ with $g$ as in
[Overlap (1)](OVERLAP.md) and $g(z)\ge z^2/(2(1+z))$.

For a harmonic table column $(D,t)$ pad with unused coordinates to
$n=\lfloor td^2\rfloor$. Then $n\ge d^2+2$ and $\beta\ge1/(d+1)$.
It suffices that
$$
 \frac1{2(t+1/d)}+\frac{.087}{d+1}>.241565 .
$$
The left side decreases as a function of $1/d$ since
$1/(2\cdot2.27^2)>.087$, so checking $D$ proves each column.

## Tilt cost with arbitrary signed coefficients

Use the [minimum cost $H$](OVERLAP.md#the-exact-minimum-of-the-tilt-factor)
for separately harmonic blocks with multidegrees $j$ and dimensions $n_i$.
No cap on $j_i$ is needed here. In the minimizing law $\nu$ put
$p_i=\mathbb E_\nu j_i/n_i$, $t_i=p_i/(1+p_i)$ and
$W=\exp(-\sum_i t_i|X_i|^2/2)$. Then
$\mathbb EW^{-1}\mathbb E[WF^2]=e^{-H}$. For a multidegree component
$F_j$, rescale each Gaussian block. Homogeneity and the gradient
isometry before rescaling give
$$
 \mathbb E[W|\nabla_i F_j|^2]=j_i(1+t_i)\mathbb E[W F_j^2].
$$
The derivative is harmonic in each block. Distinct multidegrees stay
orthogonal after differentiation in a fixed coordinate. The proportions
of $\mathbb E[WF_j^2]$ are precisely $\nu_j$, so
$$
 \frac{\mathbb E[W\tau]}{\mathbb E[WF^2]}
 =1+\frac1d\sum_i\frac{n_i p_i^2}{1+p_i}\le1+2H/d .
$$
The last inequality uses the lower bound on $g$ above and nonnegative
relative entropy. Thus (2) gives
$$
 (\mathbb E|F|)^2\le\frac8{\pi^2}(1+g_*/d)^{-2} e^{-H}(1+H/d).         \tag{4}
$$
For $d\ge5$, the condition $H(1-1/d)+.087/d>.241565$ suffices by $1+x\le e^x$.

| Minimum $d$ | 5 | 7 | 10 | 15 | 20 | 30 | 50 | 100 | 500 | 2500 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Minimum $H$ | .281 | .268 | .259 | .253 | .25 | .247 | .245 | .244 | .242 | .24165 |

In particular the limiting sufficient cost $\log(4/\pi)$ is below
$1/4$. The [product-mixture obstruction](MIXTURE_BARRIER.md) to
the earlier projection bound therefore does not apply to (4).

## General chaos and a subspace of high gradient energy

Let $S$ be any subspace of dimension $r>0$,
$T=\mathbb E|\nabla_S F|^2/d$, $m=r/2$, $a=m+d$ and $0<\lambda<1$.
With $s=|X_S|^2/2$ use $W=1-\tanh(\lambda(s-a)/2)$.
By the [common-phase estimate](RADIAL_WEIGHT.md#the-common-phase-controls-odd-tests),
for any unit chaos of order $k$ on $S$, the expectation of $W$
under its square is at most
$$
 1+a\lambda^3/12+(d-k)\lambda/2\qquad(0\le k\le d).
$$
Indeed use the natural center $m+k$, then the Lipschitz bound to
shift the center by $d-k$. For $k=0$ the same phase argument applies
to the gamma law itself.

Split $F$ into degrees $k$ on $S$ and $d-k$ on its complement, with
squared norms $b_k$. Different complementary degrees are orthogonal
even after weighting. The mean missing degree is $\sum_k(d-k)b_k=d(1-T)$.
For $\tau$, differentiation in $S$ moves mass $kb_k/d$ to degree $k-1$
and differentiation outside $S$ leaves $(d-k)b_k/d$ at degree $k$.
These identities use the Gaussian derivative isometry in each block,
expanding in an orthonormal basis on the complement. Thus in (2) we can take
$$
 U=1+a\lambda^3/12+d(1-T)\lambda/2,\qquad V=U+T\lambda/2 .
$$
The gamma integral gives
$\mathbb E W^{-1}=(1+e^{-a\lambda}(1-\lambda)^{-m})/2$. Consequently
with $\lambda=d/a$
$$
 (\mathbb E|F|)^2\le\frac8{\pi^2}(1+g_*/d)^{-2}
 \left(1+\frac{d^3}{12a^2}+\frac{d^2(1-T)}{2a}+\frac{dT}{4a}\right)
 \frac{1+\exp(-d+m\log(1+d/m))}{2}.                              \tag{5}
$$
Taking $S$ to be the entire space gives the first table. For a proper
subspace the remaining dimensions are unrestricted.

| Minimum $d$ | 20 | 50 | 200 | 1000 | 30 | 100 | 500 | 30 | 100 | 500 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Maximum $r/d^2$ | 1 | 1 | 1 | 1 | 1.2 | 1.2 | 1.2 | 1.5 | 1.5 | 1.5 |
| Minimum $T$ | .864 | .843 | .832 | .829 | .899 | .882 | .876 | .967 | .949 | .943 |
| Slope $b$ | 1.34 | 1.41 | 1.45 | 1.46 | 1.28 | 1.33 | 1.35 | 1.16 | 1.20 | 1.22 |

For a column $(D,t)$ of the **first table**, take $T_0=1$ and pad the space with unused coordinates to
$r=\lfloor td^2\rfloor$ and put $b=t-1/D^2$. Then $2a\ge bd^2$.
The [radial Jensen bound](RADIAL_WEIGHT.md#explicit-range) gives
$d-m\log(1+d/m)\ge 1/(t+4/(3D))=:u$. Divide (5) by $2/\pi$ and
use $(1+g_*/d)^{-2}\le1-.087/d$. An upper bound for the ratio is
$$
 \frac2\pi(1+e^{-u})
 \left(1+\frac{1-T_0}b+
       \frac1D\left(\frac1{3b^2}+\frac1{2b}-.087\right)\right).
$$
The coefficient of $1/D$ is positive in every row. At $T=1$ the
limiting bound from (5) gives the first limiting ratio above.

For a column $(D,t,T_0,b)$ of the **subspace table** use $\lambda=b/d$ with the listed slope.
For $d\ge D$, $r\le td^2$, $T\ge T_0$, the negative logarithm of
$e^{-a\lambda}(1-\lambda)^{-m}$ is at least
$$
 z=b-tb^2/4-tb^3/(6(D-b)),
$$
by bounding the terms from degree three onward in $-\log(1-\lambda)$
by $\lambda^3/[3(1-\lambda)]$. Also $(U+V)/2\le u+v/d$ with
$$
 u=1+b(1-T_0)/2,\qquad v=bT_0/4+tb^3/24+b^3/(12D).
$$
Here the coefficient of $T$ in $(U+V)/2$ is negative. The checker
verifies $v>.087u$ and $(u+(v-.087u)/D)(1+e^{-z})<\pi/2$.
This proves each column by (2).

## Replay

Run `python3 -IB -O research/conjecture-K/code/projection-codex-4db8/ranges.py`
from the repository root. The standard-library checker uses rational
arithmetic, alternating arctangent sums in Machin's identity, and
degree-fourteen Taylor lower bounds for positive exponentials.
It checks all columns and the displayed numerical roundings.
The integration-by-parts and limiting arguments are on paper.
