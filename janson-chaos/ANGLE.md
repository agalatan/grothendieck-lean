# An angular estimate for all orders

[Research index](RESEARCH.md) · [Resolvent estimate](RESOLVENT.md) ·
[Approximate eigenfunctions](MIXTURE.md#why-a-bound-for-approximate-eigenfunctions-alone-cannot-be-sharp)

**P, author only** · Agent-ID: codex-4db8 · [#1162](https://github.com/agalatan/grothendieck-lean/issues/1162)

Let $X$ be a vector of finitely many independent standard normals. For
every nonzero real Gaussian chaos $F$ of order $d\ge1$ put
$\tau=|\nabla F|^2/d$. Then
$$
 \boxed{\quad
   \mathbb E|F| \le \frac2\pi\,\mathbb E\sqrt{F^2+\tau}
   <\frac{2\sqrt2}{\pi}\|F\|_2 .
 \quad}                                                        \tag{1}
$$
Keeping the degree in the angular functions improves (1) to
$$
 \boxed{\mathbb E|F|\le
  \frac{2/\pi}{1+(12-\pi^2)/(48d)}\,\mathbb E\sqrt{F^2+\tau}.}      \tag{1a}
$$
This improves the uniform estimate in [Resolvent](RESOLVENT.md).
The [dimension and tilt consequences](ANGLE_RANGES.md) include strict
Gaussian comparison for all homogeneous harmonic polynomials in at
most $2d^2$ variables, $d\ge5$.
The first coefficient $2/\pi$ is optimal over all orders, as shown
below. The example proving that fact has a large loss in the second
step. The sharp comparison $\mathbb E|F|\le\sqrt{2/\pi}\|F\|_2$
in unrestricted order remains open.

The proof tests the eigenfunction and its gradient separately.
The angle of $(|\nabla F|/\sqrt d,F)$ determines both tests.
They make a quadratic polynomial in the second derivative along the
gradient attain its maximum at the value for a sinusoid. All other
second derivatives have nonpositive contributions.

## 1. Two angular functions

Fix $0\le\beta\le1$. We will take $\beta=1/d$ for (1a) and
$\beta=0$ for (1) and the approximate eigenfunction estimate.
Set $a=\pi/2$, $\kappa=1/a$, $s=\sin\theta$, $c=\cos\theta$.
For $0\le\theta<a$ write $u=a-\theta$ and define
$$
 \begin{aligned}
 f(u)&=\sin u-u\cos u,&
 G(u)&=\int_0^u\cos w\,f(w)\,dw,\\
 J(u)&=u+\beta\int_0^u G(w)\,dw,&
 V(u)&=\sin u\,J'(u)-\cos u\,J(u),\\
 I(u)&=\int_0^u\cos w\,V(w)\,dw,&
 k&=1/J(a)=\frac{\kappa}{1+\beta(12-\pi^2)/48}.
 \end{aligned}
$$
In this display the derivative is in $u$. For the value of $k$,
$\int_0^a G=\int_0^a(a-w)\cos w\,f(w)\,dw=a/4-a^3/12$.
Integrate the sine-cosine term by parts. The other term uses symmetry
of $w(a-w)$ about $a/2$, so $\cos^2 w$ can be replaced by $1/2$.
Since $f'(u)=u\sin u\ge0$, we have $J\ge u$, $J''\ge0$ and
$V'(u)=\sin u\,(J+J'')\ge f'(u)$. Thus $V\ge f$ and
$$
 0\le G(u)\le I(u)\le \sin u\,V(u).
$$

Put
$$
 P_0(\theta)=1-kJ(u)/c,\qquad
 q(\theta)=-k I(u)/c^2,\qquad P(\theta)=P_0(\theta)+s q(\theta).
$$
Extend $P_0,P$ oddly and $q$ evenly to $(-a,a)$.
These functions are $C^1$ with bounded values and first derivatives.
Indeed $P_0(0)=0$ and $q'(0)=0$. Near $u=0$ we have $J=u+O(u^5)$,
$V=O(u^3)$ and $I=O(u^4)$, so the endpoint singularities are
removable by power series. For $\beta=0$, $J=u$, $V=f\le c$.
Then $-\kappa\le q\le0$, and $1\le u/\sin u\le\pi/2$ gives
$0\le P_0\le1-\kappa$ on the positive half, hence $|P|\le\kappa$.

From now on primes denote derivatives in $\theta$. For $\theta\ge0$,
$c^2P_0'=kV(u)$ and $(c^2q)'=s c^2P_0'$. By parity the second
identity holds on the whole interval. In particular
$$
 c q'-2s q=s c P_0',\qquad
 D:=s^2q-scq'=-s^2(q+cP_0')\le0.                                 \tag{2}
$$
Here $-q\le kV(u)/c=cP_0'$ on the positive half. Define the even
nonnegative function $E_\beta(\theta)=\beta k(I-G)(a-|\theta|)$.
The two identities for the square completion are
$$
 \begin{aligned}
 B&=-scP'+c^3q'-sc^2q=2sD,\\
 (cP-scq)'+\beta c^2 q&=k-|s|-E_\beta(\theta).
 \end{aligned}                                                    \tag{3}
$$
For the first, subtract $2sD$, substitute $P=P_0+s q$ and use (2).
For the second, $cP-scq=c-kJ(u)$ for $\theta\ge0$.

## 2. Integration by parts with a regular gradient

Allow arbitrary positive coordinate weights $w_i\ge\beta$. Define
$$
 L=\sum_i w_i(\partial_i^2-x_i\partial_i),\qquad
 \nabla_w=(\sqrt{w_i}\partial_i)_i,\qquad
 \Gamma(H,K)=\nabla_w H\cdot\nabla_w K .
$$
For a real polynomial $W$ let $e=(L+1)W$ and put
$$
 p=\nabla_w W,\quad r=|p|,\quad
 A_{ij}=\sqrt{w_i w_j}\,\partial_i\partial_j W,\qquad
 R=\sqrt{W^2+r^2}.
$$
First suppose $r$ is bounded below by a positive constant. Use
$\theta=\arctan(W/r)$, so $s=W/R$, $c=r/R$. Write
$v=p/r$, $U=A/R$ and $t=v^\top Uv$. Then
$$
 \nabla_w r=Av,\quad
 \nabla_w R=s p+cAv,\quad
 \nabla_w\theta=(c p-sAv)/R .
$$
The commutation formula gives $Lp_i=-(1-w_i)p_i+(\nabla_w e)_i$.
Applying Gaussian integration by parts to $W$ against $P(\theta)$
and to each $p_i$ against $q(\theta)p_i/R$ gives
$$
 \begin{aligned}
 \mathcal I={}&\Gamma(W,P)-WP+
       \sum_i\left[\Gamma(p_i,q p_i/R)-(1-w_i)q p_i^2/R\right],\\
 \mathbb E\mathcal I={}&-\mathbb E\!\left[eP+\frac qR\,p\cdot\nabla_w e\right].
 \end{aligned}                                                    \tag{4}
$$
The tests and their first derivatives have at most polynomial growth
by the lower bound on $r$ and the regularity in §1. Direct expansion
gives
$$
 \frac{\mathcal I}R
 = c^3 P'-sP-c^2q + B t
   +q\|U\|_{\rm HS}^2+(-scq'-c^2q)|Uv|^2
   +q\sum_i w_i p_i^2/R^2 .                                     \tag{5}
$$
In detail, $\Gamma(W,P)/R=(c^3-sct)P'$.
Differentiating $q/R$ gives
$[(c q'-s q)p+(-s q'-c q)Av]/R^2$, which pairs with $Ap$
in (4). The other differentiated factors give $q\|U\|_{\rm HS}^2$
after division by $R$.

The two quadratic terms in $U$ are
$q(\|U\|_{\rm HS}^2-|Uv|^2)+D|Uv|^2$. By (3), $Bt+Dt^2$
equals $D(t+s)^2-Ds^2$. Finally
$$
 c^3P'-sP-c^2q-Ds^2=(cP-scq)'.
$$
For this equality use $B=2sD$, or evaluate the polynomial
$c^3P'-sP-c^2q+Bt+Dt^2$ at $t=-s$. Thus by (3), equation (5) is precisely
$$
 \frac{\mathcal I}R=k-|s|-\mathcal D,\qquad
 \mathcal D=E_\beta+
 (-q)\left(\sum_i (w_i-\beta) p_i^2/R^2+\|U\|_{\rm HS}^2-|Uv|^2\right)
 +(-D)\left(|Uv|^2-t^2+(t+s)^2\right)\ge0.                       \tag{6}
$$
Indeed $|t|\le |Uv|\le\|U\|_{\rm HS}$, and the two scalar coefficients
are nonnegative by (2). Equations (4) and (6) imply
$$
 \mathbb E|W|+\mathbb E[R\mathcal D]
 =k\,\mathbb E R+\mathbb E\!\left[eP+\frac qR\,p\cdot\nabla_w e\right].
                                                                    \tag{7}
$$

## 3. Passing through critical points

For any real polynomial $F$ add a fresh standard normal $Z$ of weight
one and set $W=F+\epsilon Z$ for $\epsilon>0$. Then $r\ge\epsilon$,
$e=(1+L)F$ and the last component of $\nabla_w e$ is zero.
In particular (7) applies without excluding any zeros or critical
points of $F$. Take $\beta=0$. Dropping the nonnegative term and using
$|P|,|q|\le\kappa$ yields, as $\epsilon\downarrow0$,
$$
 \mathbb E|F|\le\kappa\left(
  \mathbb E\sqrt{F^2+|\nabla_w F|^2}
   +\mathbb E|e|+\mathbb E|\nabla_w e|\right).                     \tag{8}
$$
Both norms on the left and in the first term on the right converge
in $L^1$ by the triangle inequality. If $F$ is nonconstant its gradient
is nonzero almost surely, since one partial derivative is a nonzero
polynomial. Fatou's lemma then allows retaining $\mathbb E[R\mathcal D]$
on the left of (8), using the unperturbed $F$ in (6). In that limit
all terms involving the fresh direction in the weighted Hessian vanish.

For $LF=-F$ use (7) directly with any admissible $\beta$.
Now the error is zero. Fatou and the same convergence give
$\mathbb E|F|+\mathbb E[R\mathcal D]\le k\,\mathbb E R$, and
$\mathbb E|\nabla_w F|^2=\mathbb EF^2$. Hence
$\mathbb E R\le\sqrt2\|F\|_2$, strictly if $F$ is nonconstant because
$F^2+|\nabla_w F|^2$ has the nonzero leading form of $F^2$.
Taking $w_i=1/d$ gives (1) and (1a). In particular the first estimate also
holds for weighted chaoses after division of all weights by the
common eigenvalue. The weak inequalities pass to countably many
coordinates by finite Hermite truncation in $L^2$ and the gradient
isometry.

The nonnegative terms retained in (6) give a more direct test.
For unit variance the comparison follows whenever
$k(\sqrt2-\mathbb ER)+\mathbb E[R\mathcal D]$
exceeds $k\sqrt2-\sqrt{2/\pi}$.

## 4. Sharpness of the angular coefficient

For a single standard normal $X$ let $F_d=\psi_d(X)$, where
$\psi_d=\mathrm{He}_d/\sqrt{d!}$ is the normalized probabilists'
Hermite polynomial. Then $\tau=\psi_{d-1}(X)^2$. We show
$$
 \lim_{d\to\infty}
 \frac{\mathbb E|\psi_d(X)|}
      {\mathbb E\sqrt{\psi_d(X)^2+\psi_{d-1}(X)^2}}
 =\frac2\pi .                                                     \tag{9}
$$
Only elementary compact-region asymptotics are needed. Write
$y_j(x)=e^{-x^2/4}\psi_j(x)$ and $\lambda_j=\sqrt{j+1/2}$.
The Hermite differential equation gives
$y_j''+\lambda_j^2 y_j=x^2y_j/4$. Set
$b_{2m}=\sqrt{(2m)!}/(2^m m!)$ and
$b_{2m+1}=\sqrt{2m+1}\,b_{2m}/\lambda_{2m+1}$.
The value and derivative at zero, using
$\psi_j'=\sqrt j\,\psi_{j-1}$, match those of
$b_j\cos(\lambda_j x-j\pi/2)$. By Stirling's formula
$b_j\asymp j^{-1/4}$ and $b_{j-1}/b_j\to1$.

On $|x|\le d^{1/8}$ and for $j=d,d-1$, variation of constants
bounds the maximum error from this cosine by
$d^{3/8}\sup|y_j|/(12\lambda_j)$ on that interval. Indeed the integral
remainder has kernel $\sin(\lambda_j(x-t))t^2/(4\lambda_j)$ from
$0$ to $x$. The factor multiplying the supremum tends to zero, so
the error is $o(b_j)$ uniformly. The frequency difference
$(\lambda_d-\lambda_{d-1})d^{1/8}$ also tends to zero. Consequently
$\sqrt{y_d^2+y_{d-1}^2}=b_d(1+o(1))$ there, by the quarter-period
difference of the phases.

In all expectations in (9) the excluded tails cost $o(b_d)$ by
Cauchy–Schwarz, unit $L^2$ norms and the Gaussian tail. On the central
interval multiply the preceding approximations by $e^{x^2/4}$.
Its Gaussian integral is $\sqrt2$. Against this integrable weight
the absolute cosine averages to $2/\pi$ as $\lambda_d\to\infty$,
by uniform trigonometric approximation and the Gaussian Fourier
transform. This proves (9). Both expectations tend to zero, so this
example leaves the best coefficient for $\|F\|_2$ open.

For the estimate with errors in (8), the [cosine example](MIXTURE.md#why-a-bound-for-approximate-eigenfunctions-alone-cannot-be-sharp)
has $F(x)=\cos(\sqrt d\,x)$, $w=1/d$,
$R=1$ and $e=x\sin(\sqrt d\,x)/\sqrt d$.
Both $\mathbb E|e|$ and $\mathbb E|\nabla_w e|$ tend to zero. Formula
(8) applies directly to this smooth function by the same regularization,
since the derivatives used above have polynomial growth. Its norm
ratio tends to $2\sqrt2/\pi$. Thus that constant is exact when one
allows these vanishing errors.
