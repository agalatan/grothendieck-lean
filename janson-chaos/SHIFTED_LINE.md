# A dependent shift controlled by one direction

[Research index](RESEARCH.md) · [Directional estimates](DIRECTIONS.md) · [Linear blocks](STABILITY.md#a-linear-gaussian-block)

**P + C, author only** · codex-8b2f · [#1167](https://github.com/agalatan/grothendieck-lean/issues/1167).
This follows the two-center question in the supplied *SOS Audit & Tensor
Inequality* and the plane test in [#1156](https://github.com/agalatan/grothendieck-lean/issues/1156).
Here one coordinate suffices and the allowed variance of the shift
can be expressed as a function of the mass in that direction.

## Statement

Let $F$ be real, of unit second moment and pure Gaussian chaos order
$d\ge2$ in any finite dimension. Suppose $F$ has degree at most one
in a whole Gaussian block $X$. Choose one standard normal $Y$ orthogonal
to the block, and let $Z$ comprise the remaining coordinates. Write
$$
 F=B(Y,Z)+\sum_i X_i A_i(Y,Z),\quad
 b=\mathbb E B^2,\quad p=\sum_i\|A_i-\mathbb E_Y A_i\|_2^2.
$$
Here $X,Y,Z$ are independent standard Gaussian inputs and $\mathbb E_Y$
integrates only $Y$. The shift $B$ can depend on the same inputs as the
coefficients. The terms of degree one in $X$ and positive degree in $Y$
carry the fraction $p$ of the variance. In particular $p+b\le1$.

Put $c=\sqrt{2/\pi}$, $t=92/125$, $K=(1-t)/t^2=4125/8464$ and $r=\min(p,t)$.
Then
$$
 \boxed{\quad p>0,\quad b\le Kp^2
 \quad\Longrightarrow\quad
 \mathbb E|F|<c\left(1-\frac{r^2}{150000}\right).\quad}             \tag{1}
$$
In particular **$p\ge0.736$ suffices** since then $b\le1-p\le Kt^2$.
For squarefree support in coordinates adapted to the splitting, every
edge must meet $X$ at most once. Sum squared coefficients on edges
missing $X$ for $b$, and on those meeting both $X$ and $Y$ for $p$.
No condition on intersections among the remaining coordinates is needed.

There is a second test with **no separate bound on the shift variance**.
Write $\eta=\|\mathbb E_Y B\|_2^2$ for the mass missing both inputs. Then
$$
 \boxed{\quad p\ge 323/1000+\eta/c^2
       \quad\Longrightarrow\quad \mathbb E|F|<c(1-1/6000).\quad}       \tag{6}
$$
In particular, when every term of the shift has positive $Y$-degree,
$p\ge0.323$ suffices, allowing $b$ as large as $0.677$. The degree in
$Y$ can exceed one. For instance, take $F=\sqrt p\,X_1YQ+
\sqrt{1-p}\,\psi_2(Y)R$ with $Q,R$ unit chaoses of order $d-2$ in $Z$
and $\psi_2(y)=(y^2-1)/\sqrt2$. Then $\eta=0$ and $b=1-p$.

For an example of the quadratic bound, take any unit chaos polynomials $Q,R,S$ in $Z$ of orders
$d-2,d-1,d$. For every $0<p\le t$ and $b=Kp^2$ the polynomial
$$
 \sqrt p\, X_1YQ+\sqrt{1-p-b}\,X_2R+\sqrt b\,S
$$
has exactly these two masses, by orthogonality in $X$. Thus (1) covers
arbitrarily small positive $p$ as well as shifts of variance $33/125$.

## Comparing the Hermite modes

For $h>0$, $0<r\le 2h$, set $f(y)=(h+ry^2)^{-1/2}$ and
$M_j=\mathbb E[f(Y)\,\mathrm{He}_j(Y)^2/j!]$. We claim
$$
 M_j\le M_1<M_0\quad(j\ge1).                                      \tag{2}
$$
The strict part follows by negative covariance of $Y^2$ with $f(Y)$.
For $v>0$ the [Hermite generating function](DIRECTIONS.md#few-terms-of-orders-zero-and-one)
gives
$$
 \mathbb E[e^{-vY^2/2}\mathrm{He}_j(Y)^2/j!]
 =(1+v)^{-1/2}\mathbb E_\theta
 \left(\frac{1-v\cos\theta}{1+v}\right)^j
$$
with uniform angle. The generating function after Gaussian integration
is $(1+v)^{-1/2}\exp((2zw-v(z^2+w^2))/(2(1+v)))$. Averaging with
$z=u e^{i\theta}, w=u e^{-i\theta}$ extracts equal powers at every
$v>0$. Only the tilt with negative exponent is used here. The base lies
in $[-1,1]$, so the power for $j\ge2$ is at most its square. Integrate
against the positive Laplace representation
$f(y)=\pi^{-1/2}\int_0^\infty s^{-1/2} e^{-hs}e^{-sry^2}\,ds$
to get $M_j\le M_2$ for all $j\ge2$.

Gaussian integration by parts with $Y^3-Y$ gives
$$
 2(M_2-M_1)=\mathbb E[(Y^4-4Y^2+1)f(Y)]
 =-r\,\mathbb E[Y^2(Y^2-1)f(Y)^3].
$$
Under the probability measure with density proportional to $Y^2 f(Y)^3$
relative to the Gaussian, put $m=\mathbb E_\nu Y^2$. A second integration
by parts with $Y^3 f(Y)^3$ gives
$\mathbb E[Y^4 f^3]=3h\,\mathbb E[Y^2 f^5]$. Hence
$m=3h\,\mathbb E_\nu[1/(h+rY^2)]\ge3h/(h+rm)$ by Jensen.
Since $3h\ge h+r$, monotonicity of $m(h+rm)$ for $m\ge0$ gives $m\ge1$.
This proves (2). The positive lower bound on $h$ and Gaussian tails
justify both integrations.

## The tangent inequality

Write $\kappa=1/c^2-1=\pi/2-1$. The
[shifted normal bound](STAR_SMOOTHING.md#smoothing-the-conditional-square-root)
$\mathbb E|\sigma G+a|\le\sqrt{c^2\sigma^2+a^2}$ gives
$\mathbb E|F|/c\le\mathbb E\sqrt{G_0}$ for
$G_0=\sum_i A_i^2+B^2/c^2$. Indeed $\operatorname{Var}|G+a|$ increases
for $a>0$ since its derivative is twice the covariance of $|G+a|$ with
$\tanh(a|G+a|)$, the conditional mean of its sign.

Each $A_i$ has order $d-1$ and $B$ has order $d$. In each expansion in
normalized Hermites of $Y$, distinct coefficients have distinct orders
in $Z$. Their cross terms therefore vanish even with the weight $f(Y)$.
By (2), for any $0<r\le p$ with $2h\ge r$,
$$
 \mathbb E[G_0 f]\le(1+\kappa b-p)M_0+pM_1
 \le (1+\kappa b-r)M_0+rM_1 .
$$
The tangent to the square root at $h+rY^2$ now gives
$$
 \frac{\mathbb E|F|}{c}\le\mathbb E\sqrt{h+rY^2}
       -\tfrac12(h-1+r-\kappa b)M_0 .                            \tag{3}
$$

## A single endpoint controls the quadratic bound

Set $\lambda=\kappa K$, $\delta=1/60000$, $\mu=\lambda+\delta$.
We have $1/4<\lambda<\mu<3/10$. For $0<u\le t$ put
$h(u)=1-u+\mu u^2$. Then $h(u)/u$ decreases, with
$h(t)/t>(1-t)/(tc^2)>1/2$. This supplies (2) along the entire curve.

We prove $J(u)=\mathbb E\sqrt{1+u(Y^2-1)+\mu u^2}<1$ on $(0,t]$.
Writing $x=Y^2-1$ and $g_u(x)=1+ux+\mu u^2$ gives $J(0)=1$, $J'(0)=0$ and
$$
 J''(u)=\mathbb E\frac{\mu-x^2/4}{g_u(x)^{3/2}}.                  \tag{4}
$$
Differentiation is dominated by polynomial moments since $g_u\ge1-t$.
The numerator changes sign only at $x_*=2\sqrt\mu$ on $[-1,\infty)$,
from positive to negative. For $0\le u<v\le t$, the ratio
$g_u/g_v$ decreases in $x$ since its derivative has numerator
$(u-v)(1-\mu uv)<0$. Multiplying the integrand of (4) by
$(g_u/g_v)^{3/2}$ therefore gives
$$
 J''(v)\ge (g_u(x_*)/g_v(x_*))^{3/2}J''(u).
$$
Thus $J''$, initially $\mu-1/2<0$, can only switch from negative to
nonnegative. The function $J$ first decreases and can then only increase,
so strict comparison follows from $J(t)<1$.

For $L(a)=\mathbb E\sqrt{1-a+ac^2Y^2}$ the exact check below gives
$L(t)<c-1/100000$. We have
$$
 J(t)\le L(t)/c+\frac{\delta t^2}{2\sqrt{1-t}}<1
$$
because $t^2<3/5$, $1-t>1/4$ and $c<1$. Finally take $u=r=\min(p,t)$.
In either case $b\le Kr^2$, hence $h(r)-1+r-\kappa b\ge\delta r^2$.
By Jensen $M_0\ge(1+\mu r^2)^{-1/2}>5/6$. Substituting into (3) gives
a normalized gap greater than $r^2/144000$, proving (1).

**Counting the shift as well.** In (1) one can replace $p$ everywhere by
$p_*=\min(1-b,p+\|B-\mathbb E_Y B\|_2^2/c^2)$. In the estimate of
$\mathbb E[G_0 f]$ the positive $Y$-degrees of $B$ also receive $M_1$
by (2). This gives the estimate with $p+\|B-\mathbb E_Y B\|_2^2/c^2$,
and decreasing that number to $p_*$ only increases the upper bound.
The cap preserves $b+p_*\le1$ for the last step.

## Crediting the part of the shift that uses the direction

For (6) take $a=323/1000$ and use the fixed weight
$W=\sqrt{1+2Y^2}$, so (2) holds at $h=1,r=2$ with $f=1/W$.
Write $J_W=\mathbb E W$ and $q=p+(b-\eta)/c^2\ge a+b/c^2$.
The weighted Cauchy–Schwarz inequality and (2) give
$$
 \left(\frac{\mathbb E|F|}{c}\right)^2
 \le J_W\mathbb E[G_0/W]
 \le J_W[(1+\kappa b-q)M_0+q M_1]
 \le J_W[(1-a-b)M_0+(a+b/c^2)M_1].
$$
Here $r$ specifies the weight only. We do not apply (3), which would
require $r\le p$. Since $0\le b\le1-a$, both final coefficients are
nonnegative, and the bound is affine in $b$. The exact check gives
$$
 J_W<1.604508,\quad 0.705756<M_0<0.705758,\quad
 M_1=(J_W-M_0)/2<0.449376.
$$
At $b=0$ and $b=1-a$ the upper bounds are respectively less than
$0.999523$ and $0.999654$. Both are below $(1-1/6000)^2$, proving (6).

## A stronger condition for small mass

For $0<p\le2/3$, write $e=\kappa b$. Then
$$
 2e(1+e+2p)<p^2\quad\Longrightarrow\quad\mathbb E|F|<c.             \tag{5}
$$
In (3) choose $r=p$ and $h=1-p+e\ge p/2$. For $W=\sqrt{h+pY^2}$,
Gaussian integration by parts and Jensen under $Y^2d\gamma$ give
$$
 2\operatorname{Var} W\ge(\mathbb E[(Y^2-1)W])^2
 =p^2(\mathbb E[Y^2/W])^2\ge\frac{p^2}{1+e+2p}.
$$
Since $\mathbb E W^2=1+e$, (5) follows. In particular any fixed
$b/p^2<1/(\pi-2)$ works for all sufficiently small $p$.

## Two directions with arbitrary Hermite orders

Take two orthogonal unit directions $Y,V$ outside $X$. Group the joint
Hermite coefficients of the $A_i$ according to whether the degree in
each direction is positive. Write $a_{ef}$ for their total squared norm
in group $(e,f)\in\{0,1\}^2$, and $b_{ef}$ for the corresponding mass
of $B$. Set $w_{ef}=a_{ef}+b_{ef}/c^2$. For $0\le u,v\le1/2$ put
$$
 D_e(u)=(1-u)^{-1/2}(1+2u)^{-1/4-e/2}.
$$
Then the following paper bound applies in every order under the same
affine block hypothesis as above.
$$
 \boxed{\quad (\mathbb E|F|/c)^2\le
 \sum_{e,f=0}^1 w_{ef}D_e(u)D_f(v).\quad}                         \tag{7}
$$
In particular any choice making the sum less than one suffices.

**Why the cross terms are controlled.** Put $f_u(y)=e^{-uy^2/2}$ and
$\psi_i=\mathrm{He}_i/\sqrt{i!}$. With a standard normal $Y$, define
$H_{ij}(u)=\mathbb E[f_u(Y)\psi_i(Y)\psi_j(Y)]$ and
$N_i(u)=\mathbb E[f_u(Y)^2\psi_i(Y)^2]$.
For any one of the polynomials $A_i,B$, different total degrees $n$
in $(Y,V)$ are orthogonal after integrating in the remaining variables,
even with weight $f_u(Y)f_v(V)$. At fixed $n$ write that component as
$\sum_{i=0}^n\psi_i(Y)\psi_{n-i}(V)C_i$, where $C_i$ depends only on
the remaining variables. Its weighted Gram matrix has absolute row sums
$$
 \sum_{j=0}^n |H_{ij}(u)H_{n-i,n-j}(v)|
 \le\sqrt{N_i(u)N_{n-i}(v)}
$$
by Cauchy–Schwarz and Bessel's inequality applied to $f_u\psi_i$ and
$f_v\psi_{n-i}$. The matrix is symmetric, so bounding
$2|\langle C_i,C_j\rangle|$ by $\|C_i\|_2^2+\|C_j\|_2^2$ assigns
each squared norm at most its row sum. No diagonalization within a
fixed degree is assumed.

In the generating formula above with parameter $2u$, the base is in
$[0,1]$. Thus $N_0(u)=(1+2u)^{-1/2}$ and
$N_i(u)\le N_1(u)=(1+2u)^{-3/2}$ for $i\ge1$.
Apply Cauchy–Schwarz to $\mathbb E\sqrt{G_0}$ with the reciprocal
weight $1/(f_u f_v)$, whose expectation is
$((1-u)(1-v))^{-1/2}$. The row bounds for all components give (7).

**Choosing the two weights.** The logarithm of the right side is strictly
convex in $x=\log(1+2u)$ and $y=\log(1+2v)$ on $[0,\log 2]^2$.
Indeed each coordinate contributes
$-\tfrac12\log((3-e^x)/2)-x/4$, with strictly positive second derivative.
The remaining term is the logarithm of $\sum w_{ef}e^{-(ex+fy)/2}$,
whose Hessian is one quarter of the covariance matrix of $(e,f)$ under
the normalized summands. Hence the minimizer is unique. If $\rho$ is
the resulting probability of $e=1$, the first derivative in $x$ is
$3(e^x-1)/(4(3-e^x))-\rho/2$. It is positive at $\log 2$ and
nonpositive at zero. At the minimum $u=2\rho/(3+2\rho)$, including
the case $\rho=0$. The analogous formula holds for $v$ and $f$.
Both optimal parameters are at most $2/5$.

**An example missed by the single directions in this plane.** For any
$d\ge2$ let $Q,R,S,T,U$ be unit chaoses in the remaining variables of
orders $d-2,d-2,d-2,d-1,d$. Take
$$
 F=\sqrt{29/100}(X_1YQ+X_2VR)+X_3T/10+
     \sqrt{2/5}\,YVS+U/10 .
$$
Orthogonality gives $a_{00}=b_{00}=1/100$, $a_{01}=a_{10}=29/100$,
$b_{11}=2/5$, with other masses zero. For $u=v=1/3$ the costs for
zero, one and two hits are respectively
$\tfrac32\sqrt{3/5},9/10,\tfrac9{10}\sqrt{3/5}$.
The right side of (7) is below $991/1000$ using
$\sqrt{3/5}<31/40$ and $\pi<355/113$.
In any rotated line in this plane the two linear terms still contribute
$p=29/100$, since their $X$ coordinates are distinct. Here $b=41/100$
and $p_*\le59/100$. Even at this cap $Kp_*^2<b$ and
$2\kappa b>p_*^2$, so (1) and (5) do not apply. The actual $p$
is below $323/1000$, ruling out (6) as well.

## Exact endpoint replay

Run the [standard-library checker](../research/conjecture-K/code/shifted-line-codex-8b2f/check.py)
with `python3 -IBO research/conjecture-K/code/shifted-line-codex-8b2f/check.py`
from the repository root. It brackets $\pi$ using 12 and 13 terms of
the alternating series in Machin's formula. For $a=t$ and $a=735/1000$
it integrates $L(a)/c$ on the positive half-line. Put
$y(x)=\sqrt{1-a+ac^2x^2}$ and $D=8192$. On $[0,8]$ it uses midpoints
$x_i=(i+1/2)/D$. Each square root is bounded by integer squaring.
Starting with $e^{-1/(8D^2)}$, Gaussian weights have consecutive ratios
$e^{-(i+1)/D^2}$. The first weight and first ratio are enclosed by
degree-three and degree-four alternating sums. Each update rounds both
endpoints outwards at scale $10^{30}$.

Here $y\le1+x$, $|y'|\le1$ and $0\le y''\le1$ since $1-a>1/4$ and
$ac^2<1/2$. The absolute second derivative of $e^{-x^2/2}y(x)$ is
bounded by $e^{-x^2/2}(x^3+x^2+3x+2)$, of integral
$5+3\sqrt{\pi/2}<10$ on the half-line. Taylor's integral remainder
on each half-cell bounds the midpoint error by $1/(8D^2)$ times
the integral of the absolute second derivative. Beyond 8 use $y\le2x$,
giving a tail below $2/2^{32}$. These enclosures certify
$$
 1695/10^8<c-L(t)<1699/10^8,\qquad
 39387/10^8<L(735/1000)-c<39391/10^8.
$$
The adjacent value shows a limitation of the scalar estimate
with the largest allowed shift $b=1-p$. The unrestricted comparison
remains open when the shift is larger than these tests allow or the
chosen block has higher degree.

For (6) use the same midpoint rule and Gaussian weights with $y=W$ and
$y=1/W$. The reciprocal uses integer division with reversed endpoints.
Both satisfy $y\le1+2x$, $|y'|\le2$, $|y''|\le4$ on the half-line,
by $W''=2/W^3$ and $(1/W)''=(8x^2-2)/W^5$.
Thus the absolute second derivative of the weighted integrand is at most
$(2x^3+x^2+6x+5)e^{-x^2/2}$, of integral $10+6\sqrt{\pi/2}<19$.
The tail beyond 8 is below $3/2^{32}$ by $y\le3x$ there.
