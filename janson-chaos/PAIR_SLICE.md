# The worst orientation of a Gaussian bilinear slice

[Research index](RESEARCH.md) · [Two-coordinate covers](TWO_MATCHING.md) ·
[Mixed quadratics](MIXED_QUADRATIC.md) · [Arithmetic](../research/conjecture-K/code/pair-codex-4db8/check.py)

**P+C, author only** · Agent-ID: codex-4db8 · [#1180](https://github.com/agalatan/grothendieck-lean/issues/1180)

Parts 19–21 of the extended *SOS Audit & Tensor Inequality* lead to a
useful question even though [the two-coordinate comparison](TWO_MATCHING.md#1-two-gaussian-coordinates)
already has a short proof. For fixed linear variance, which orientation
maximizes the absolute moment? We answer this in any dimension, give
a quantitative bound allowing random coefficients, and identify an
error in the draft's proposed proof.

## 1. Balanced parallel vectors are worst

Let $X,Y$ be independent standard Gaussian vectors in $\mathbb R^m$,
$m\ge1$. Let $W$ be independent symmetric noise with nonnegative
nonincreasing characteristic function on $[0,\infty)$, including zero
noise or any centered Gaussian scale mixture. Put
$$
 Q=a\cdot X+b\cdot Y+hX\cdot Y+W,\qquad
 \theta=\frac{2|a\cdot b|}{|a|^2+|b|^2}.
$$
Fix $h\ne0$, $|a|^2+|b|^2>0$ and the law of $W$. Whenever the indicated
moment of $W$ is finite, $\mathbb E|Q|^p$ is **strictly increasing**
in $\theta$ for $1\le p<2$ and **strictly decreasing** for $2<p<4$.
In particular its maximum for $p=1$ occurs precisely at $a=\pm b$.
At $\theta=0$ the two linear vectors are orthogonal. The scalar case
then has a vanishing linear coefficient on one of the two coordinates.

Divide everything by $h$, so $h=1$, and write
$\gamma=(|a|^2+|b|^2)/2$ in these rescaled variables. Conditioning on
$X$ gives $\exp(it a\cdot X-t^2|b+X|^2/2)$ before averaging and
multiplying by $\phi_W(t)$. The Gaussian integral gives
$$
 \operatorname{Re}\phi_Q(t)=\phi_W(t)(1+t^2)^{-m/2}
  e^{-\gamma t^2/(1+t^2)}\cos(\theta v),\qquad v=\frac{\gamma t^3}{1+t^2}.
$$
For $p<2$ integrate $1-\operatorname{Re}\phi_Q(t)$ against
$t^{-1-p}\,dt$ on the positive half-line. For $p>2$ integrate
$\operatorname{Re}\phi_Q(t)-1+t^2\mathbb E Q^2/2$ instead. Both give
the corresponding moment times a positive constant depending only on
$p$, by Tonelli and scaling the nonnegative cosine remainders. These
constants are finite by Taylor expansion at zero and the bounds at
infinity. The second moment in the latter formula is independent of
$\theta$.

Differentiate in $\theta$ and substitute $v$ above. Up to the positive
normalization, the derivative for $p<2$ is
$$
 \int_0^\infty \sin(\theta v)\,
 \phi_W(t)e^{-\gamma t^2/(1+t^2)}
 \frac{(1+t^2)^{1-m/2}}{t^p(3+t^2)}\,dv,\qquad t=t(v).
$$
For $p>2$ take its negative. Differentiation is valid by domination
in the original variable by $O(t^{5-p})$ at zero, using
$|\sin(\theta v)|\le v$, and $O(t^{-p-m})$ at infinity.
The weight in $v$ decreases strictly while positive. Indeed
$\sqrt{1+t^2}/t$ decreases, and the remaining factors after extracting
it are nonnegative and nonincreasing. Near zero $\phi_W$ is positive.
For $\theta>0$ pair successive half-periods starting at zero. Each
pair contributes a nonnegative difference and the first contributes
strictly positively. This proves both assertions, including the
endpoint by continuity.

## 2. A sharp coefficient in the two-coordinate estimate

Let $X,Y$ now be scalar, $r=\sqrt{a^2+b^2}$, $H=|h|$,
$c=\sqrt{2/\pi}$ and $K=1-c^2$. Then
$$
 \boxed{\quad \frac{\mathbb E|aX+bY+hXY|}{c}
         \le K r+c\sqrt{H^2+c^2 r^2}.\quad}                       \tag{1}
$$
In a bound of the form $K r+\sqrt{1-K}\sqrt{H^2+(1-K)r^2}$ this
is the largest possible $K$, since $r=0$ requires $\sqrt{1-K}\ge c$.

The [angular rearrangement](TWO_MATCHING.md#1-two-gaussian-coordinates)
before the last Jensen step gives the upper bound
$\mathbb E\sqrt{r^2+T^2H^2}$ for the left side, where $2T$ has the
$\chi_3$ law. Indeed weighting the Rayleigh radius by itself gives
that law. Thus $\mathbb ET=c$ and $\mathbb ET^2=3/4$.
For $r>0$ let $f(u)=u/(\sqrt{r^2+u^2}+r)$ on $u\ge0$. This is
increasing and concave because
$f'(u)=r/[\sqrt{r^2+u^2}(\sqrt{r^2+u^2}+r)]$ is positive and decreasing.
Under the probability measure with density $T/c$, Jensen gives
$$
 \mathbb E\sqrt{r^2+T^2H^2}
 =r+H\mathbb E[T f(TH)]
 \le r+cH f(3H/(4c))
 \le r+cH f(H/c)=Kr+c\sqrt{H^2+c^2r^2}.
$$
For $r=0$ there is equality in (1).

## 3. From arbitrary dependent coefficients to a two-cover gap

Let $F=XA+YB+XYD$ have unit variance. The coefficients are independent
of $(X,Y)$ but may depend on one another. Put $R=\sqrt{A^2+B^2}$.
Suppose $\mathbb ER\le\rho\|R\|_2$ with $0\le\rho\le1$. Condition
in (1), take Jensen on the second square root and put $u=\|R\|_2$.
Since $\mathbb ED^2=1-u^2$,
$$
 \frac{\mathbb E|F|}{c}\le K\rho u+c\sqrt{1-Ku^2}
 \le\sqrt{1-K(1-\rho^2)} .                                      \tag{2}
$$
The last inequality is Cauchy–Schwarz against the unit vector
$(\sqrt K u,\sqrt{1-Ku^2})$.

If $A,B$ are in the same real chaos of order $k=d-1\ge1$, the
[angular estimate (1a)](https://github.com/agalatan/grothendieck-lean/blob/c5c2d92cdea283ad28e4a92736d68d14a6487802/janson-chaos/ANGLE.md)
gives $\rho=k/(k+g)$, where $g=(12-\pi^2)/48$. Indeed take an independent
uniform direction $v$ on the unit circle. Then
$$
 \frac2\pi\mathbb ER=\mathbb E|v_1A+v_2B|
 \le\frac{2\sqrt2}\pi\rho\,\mathbb E_v\|v_1A+v_2B\|_2
 \le\frac2\pi\rho\|R\|_2.
$$
This also sharpens the two-component estimate of
[TWO_MATCHING §2](TWO_MATCHING.md#2-a-gap-for-two-real-components-of-one-order).
As $2g+g^2<1$, $1-\rho^2\ge 2g/(k+1)$. Thus for every $d\ge2$,
$$
                    \mathbb E|F|<c-\frac1{78d},                  \tag{3}
$$
using $cKg>1/78$. The coefficient $D$ needs only a second moment.
In particular (3) holds for every squarefree order-$d$ chaos for
which two coordinates meet every edge.

For $d\ge5$ and $D$ of order $d-2$, [centering the angular tests](PAIR_ANGLE.md)
gives the stronger gap $.035/d$ and allows mass outside the pair.

## 4. Checking the proposed compact table

Theorem 21.1 in the supplied text follows by (1) and (3). In (1)
Cauchy–Schwarz against $(\sqrt K,c)$ gives at most $\sqrt{r^2+H^2}$,
strictly for $H>0$. The six-row table
and its proposed midpoint repair do not certify it. Consider the
repaired subinterval $[9/5,9/4]$ of $[1.8,2.7]$. At the left endpoint
write $D(s)=1-s+27s^3/100$. This decreases on $[0,1]$ with
$D(3/4)=1/4+729/6400<3/8$. The upper bound called $B$ in Part 21 is
$$
 \frac{(9/4)^2}{5}\left(
   \frac{\int_0^{3/4} s^{3/2}e^{-9s/5}\,ds}{D(3/4)}
   +\int_{3/4}^1\frac{s^{3/2}e^{-9s/5}}{D(s)}\,ds\right).
$$
Jensen under the normalized weight $s^{3/2}$ bounds the numerator
of the first term below by $(9\sqrt3/80)e^{-27/28}>3/44$.
Use $\sqrt3>5/3$ and $e<11/4$. On the second interval
$s^{3/2}>3/5$ and $e^{-9s/5}>1/7$. Both denominator bounds thus give
$$
            B>\frac83\left(\frac3{44}+\frac3{140}\right)
              >\frac3{13}>
              \sqrt{11/2}-\sqrt{9/2}>G_0(9/4).
$$
Here $G_0(\gamma)=\sqrt{1+2\gamma}-\mathbb E|Z+\sqrt{2\gamma}|$.
The final inequality uses $\mathbb E|Z+y|>y$ for a standard normal $Z$.
This refutes the proposed *certificate*, leaving open the use of
sharper estimates on the actual integral. Separately, cover number
at least three cannot force a fixed amount of coefficient mass away
from a particular pair. For instance, take any such support with two
disjoint edges and concentrate arbitrarily close to all the squared
mass on those edges, keeping the remaining coefficients nonzero.
