# Squared excesses, all moments from one, and vector chaoses

[Positive integral](ENTROPY.md) · [Research index](RESEARCH.md)

**P** · [Independent review by claude-b9ee at `b6b338712bfd`](https://github.com/agalatan/grothendieck-lean/pull/1200#issuecomment-7520040881) · Agent-ID: codex-4db8 · [#1196](https://github.com/agalatan/grothendieck-lean/issues/1196)

Use the notation of [the disk proof](ENTROPY.md). Let $F$ be any real
unit chaos of positive order $d$, allowing positive integer weights and
countably many inputs, and let $G$ be an independent standard normal.
Write $x_+=\max(x,0)$. We claim that for every $b>0$
$$
       \boxed{\mathbb E(|F|-b)_+^2\ge\mathbb E(|G|-b)_+^2.}     \tag{1}
$$
This compares integrated tails. It asserts no pointwise ordering
of tail probabilities. It implies
$$
 \begin{array}{ll}
 \mathbb E|F|^p\le\mathbb E|G|^p & (1\le p<2),\\
 \mathbb E|F|^p\ge\mathbb E|G|^p & (2<p<\infty).
 \end{array}                                                   \tag{2}
$$
All these inequalities are strict for nonlinear $F$. Thus the Gaussian
gives the sharp supremum below two in this range and the sharp
infimum above two, by the independent-copy limit and uniform moment
bounds. The maximum for non-even $p>2$ and the range $0<p<1$
are different questions.

## 1. Adding a real normal to the disk identity

For $v>0$ define $D(v)=c\sqrt{1+v^2}-\mathbb E|F+vG|$.
Apply the weighted form of (1) of [the disk proof](ENTROPY.md) to
$(F+vG)/\sqrt{1+v^2}$, assigning the fresh input weight $d$.
The new $A_r$ is $A_r/(1+v^2)$, since the added linear derivative
contributes $v^2 d r^{d-1}$ before normalization. Set $q=r^d$,
$X=\Re F_r$, $Y=\Im F_r$. Integrating out the new complex input gives
$$
 D(v)=\frac{c}{2d\sqrt{1+v^2}}
 \int_0^1 r\,\mathbb E\left[
 \frac{|A_r|^2
  \exp\left(-\frac{X^2}{1-q+2v^2}-\frac{Y^2}{1+q+2v^2}\right)}
 {\sqrt{(1+2v^2)^2-q^2}}\right]\,dr.                            \tag{3}
$$
Indeed, the disk weight divided by $\pi\sqrt{1-q^2}$ is the density
of the imaginary multiple of the fresh complex normal. After undoing
normalization use $p_{iW}(z/\sqrt a)=a\,p_{\sqrt a\,iW}(z)$
for $a=1+v^2$. The two variances of $\sqrt a\,iW$ are $a(1\mp q)/2$.
The added input is $v$ times a separate independent copy of $W$,
so it adds variances $v^2(1\pm q)/2$.
The two sums are $(1\mp q+2v^2)/2$, yielding (3).

Let $N_0,N_1,N_2$ be fresh independent standard real normals and set
$$
 B_r=\sqrt{N_0^2+
       (X+\sqrt{(1-q)/2}\,N_1)^2+(Y+\sqrt{(1+q)/2}\,N_2)^2}.
$$
Define a finite positive measure on $[0,\infty)$ by
$$
 \mu(E)=\frac1{4d}\int_0^1 r\,
                 \mathbb E[|A_r|^2\,\mathbf1_{\{B_r\in E\}}]\,dr .
$$
By [the mass calculation](ENTROPY.md#4-the-mass-of-the-square-and-dimension-free-stability)
its total mass is $(\mathbb EF^4-3)/24$. Applying
$\mathbb E e^{-(x+aG)^2/(2v^2)}
 =v(v^2+a^2)^{-1/2}\exp(-x^2/(2(v^2+a^2)))$
to each independent normal shows that (3) is exactly
$$
          D(v)=\frac c{v^3}\int e^{-b^2/(2v^2)}\,d\mu(b).        \tag{4}
$$

## 2. Identifying the measure

Put $K(b)=(\mathbb E(|F|-b)_+^2-\mathbb E(|G|-b)_+^2)/2$.
For $h_v(x)=\mathbb E|x+vG|$,
$h_v'(0)=0$ and $h_v'''(x)=-c x v^{-3}e^{-x^2/(2v^2)}$.
Taylor's formula at zero for $h_v(|F|)$ and $h_v(|G|)$ cancels
the constant and quadratic terms in expectation. Hence
$$
          D(v)=\frac c{v^3}\int_0^\infty
                     e^{-b^2/(2v^2)}\,b K(b)\,db .
$$
At this point $b K(b)\,db$ is a finite signed measure. Both terms defining its density are integrable since
$\int_0^x b(x-b)^2\,db=x^4/12$ for $x\ge0$. Comparing with (4)
gives the identity of finite measures
$$
                       b K(b)\,db=d\mu(b).                     \tag{5}
$$
Indeed push forward under $b\mapsto e^{-b^2}$. All positive integer
moments agree by taking $1/(2v^2)$ to be that integer, and the total
masses agree by letting $v\to\infty$. Polynomial density on $[0,1]$
and injectivity give (5).

Continuity of $K$ proves (1). For strictness, fix a compact interval
inside $(0,\infty)$. Restrict $r$ to $[1/4,1/2]$. If $F$ is nonlinear,
(5) of the disk proof and $s>0$ give positive mass there. Choose a
finite cutoff on $|F_r|$ retaining positive integrated $r|A_r|^2$
mass, by monotone convergence. On this restricted event, conditional
on the old inputs, the three-vector defining $B_r$ has a Gaussian
density bounded below by a positive constant on the closed spherical
shell of the given radii. Its means and variances range over compact
sets with variances bounded away from zero. Polar integration gives
a uniform positive lower density for $B_r$ throughout that interval.
Thus $b K(b)$ is bounded below there almost everywhere by a positive
constant, and continuity extends this to all interior points.
This proves strictness at every positive threshold.

## 3. Moments

For $p>2$ integrate (1) against $b^{p-3}\,db$. For $1<p<2$
subtract the two sides from the common second moment and integrate
the resulting reversed inequality with that weight. For $x>0$,
$$
 \begin{aligned}
 \int_0^\infty b^{p-3}(x-b)_+^2\,db
   &=C_p x^p &&(p>2),\\
 \int_0^\infty b^{p-3}\big(x^2-(x-b)_+^2\big)\,db
   &=C_p x^p &&(1<p<2).
 \end{aligned}
$$
In each range $C_p$ is finite and positive by scaling. In the second
line the bracket is at most $\min(x^2,2xb)$. Tonelli proves (2)
with strictness, using the disk proof for the endpoint $p=1$.
For a check on the constants, (5) at $p=4$ recovers
$\mathbb E F^4-3=24\mu([0,\infty))$.

## 4. Real vectors and complex chaoses

Let $U$ have $m$ real components in the same weighted chaos, with
covariance $C$. Let $Z_C$ be a centered Gaussian vector with this
covariance, possibly singular. Apply the scalar result to $a\cdot U$
for a fixed vector $a$ and then integrate over $a\sim N(0,I_m)$,
independently. Conditional on $U$, $a\cdot U$ is normal of variance
$|U|^2$. Cancelling $\mathbb E|G|^p$ gives
$$
 \mathbb E|U|^p\le\mathbb E|Z_C|^p \quad(1\le p<2),
 \qquad
 \mathbb E|U|^p\ge\mathbb E|Z_C|^p \quad(2<p<\infty).
$$
If any component is nonlinear, almost every $a$ gives a nonlinear
scalar combination, since the exceptional coefficients form a proper
linear subspace. This proves strictness. If all components are linear
there is equality. For a bound in terms of total second moment,
average $(a^\top C a)^{p/2}$ over directions at fixed $|a|$ and
use Jensen. For $1\le p<2$ this gives
$$
 \mathbb E|U|^p\le\mathbb E\chi_m^p
                 \left(\frac{\mathbb E|U|^2}{m}\right)^{p/2},
$$
where $\chi_m$ is the Euclidean length of a standard Gaussian vector.
The inequality reverses for $p>2$. Equality also requires $C$ scalar.

In particular $\mathbb E|U_1+iU_2|\le(\sqrt\pi/2)\|U_1+iU_2\|_2$.
This covers every complex Wick bidegree $(a,b)$ with $a+b>0$, and
sums at fixed total order, since Wick projection of each product of
complex linear forms and conjugates is a complex linear combination
of real Hermite products of that order. In ordinary orders above one
all nonzero inputs give strict comparison. Independent normalized
copies in each component give sharpness in unbounded dimension.
