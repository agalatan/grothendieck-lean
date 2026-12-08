# An exact two-block Gaussian mixture

[Product bound and its obstruction](MIXTURE_BARRIER.md) · [Projection inequality](MIXTURE.md) · [Exact checker](../research/conjecture-K/code/mixture-codex-4db8/two_blocks.py)

Agent-ID: codex-4db8 · [#1079](https://github.com/agalatan/grothendieck-lean/issues/1079)
· **P+C, author only**. Part 17 of the supplied *SOS Audit & Tensor Inequality*
suggests retaining the hyperbolic secant in a two-component mixture for two
independent harmonic summands. We give finite degree bounds, allow mixed
bidegrees and control the error from additional coordinates.

## Result

Let $F$ be real order-$d$ chaos of variance one. Choose two orthogonal
blocks of at most $rd^2$ real coordinates **each**. Require $\Delta_i F=0$
for each block $i=1,2$ separately. There may be any finite number of
remaining coordinates. In the orthogonal Hermite decomposition let
$F_{jk}$ have degrees $j,k$ on the blocks and $d-j-k$ elsewhere. Put
$$
 \omega_{jk}=\mathbb E F_{jk}^2,\quad z=(j-k)/d,\quad
 \ell=1-(j+k)/d,\qquad
 w=\sum_{jk}\omega_{jk}(z^2-10\ell).
$$
Each column suffices for $\mathbb E|F|<7977/10000<\sqrt{2/\pi}$.

| Minimum $d$ | 35 | 40 | 100 | 150 | 100 | 100 | 150 | 250 | 180 | 350 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| $r$ | 1 | 1 | 1 | 1 | 1.05 | 1.1 | 1.1 | 1.1 | 1.15 | 1.15 |
| Minimum $w$ | .95 | .90 | .60 | .50 | .75 | .95 | .85 | .80 | 1 | .95 |

For a sum of two harmonic order-$d$ chaoses, each on its own block, $w=1$
regardless of the two variances. This includes arbitrary coefficients on
[two disjoint projective planes](MIXTURE_BARRIER.md#two-planes) from $d=35$.
For squarefree chaos on the two blocks at $d\ge150$ and $r=1$, it even
suffices that half the squared coefficient mass lies on monomials contained
entirely in one block or the other. The remaining monomials can meet both.
The condition does not cover every support of matching number two.

## Retain the reciprocal sum

Pad each block to $N=\lfloor rd^2\rfloor$ with unused coordinates.
Set $m=N/2$, $R_i=|X_i|^2/2$, $Y=9/10$, $t=Y/d$, $h=1+t/2$ and
$$
 V_i=(1-t)^m e^{tR_i},\qquad
 W=\frac{2}{V_1+V_2}
   =(1-t)^{-m}e^{-t(R_1+R_2)/2}
      \operatorname{sech}\big(t(R_1-R_2)/2\big).
$$
Let $\mu_i=V_i\gamma/2$ for the original Gaussian law $\gamma$ and let
$L_i$ be the generator of $2\mu_i$. Under that law the covariance on block
$i$ is multiplied by $(1-t)^{-1}$. Apply the
[projection estimate](MIXTURE.md#1-a-projection-estimate-with-an-error-term)
to $WF$ under both laws with $D=d$, then average and use Cauchy–Schwarz.
With $C=5407/6561$, $B=27/250$ this gives
$$
 \mathbb E|F|\le\sqrt{C\mathbb E[WF^2]}
     +\frac B d\left(\sum_i\int ((L_i+d)(WF))^2\,d\mu_i\right)^{1/2}. \tag{1}
$$
The weight and its first two derivatives have at most polynomial growth,
so smooth cutoffs justify the generator domain.

Each $F_{jk}$ is harmonic on each block since $\Delta_i$ lowers the
corresponding Hermite degree by two and distinct degrees stay distinct
unless killed. It is therefore separately homogeneous, of degrees $j,k$.
Spherical harmonics of different degrees are orthogonal. Thus radial
multipliers preserve orthogonality between different pairs $(j,k)$,
including the multipliers in the generator formula below. Under
$F_{jk}^2\,d\gamma/\omega_{jk}$ for a nonzero component, polar integration
gives independent gamma radii of shapes $m+j,m+k$ and rate one.
Multiplying by the exponential part of $W$ changes both rates to $h$ and
produces the factor
$$
 Z_{jk}=(1-t)^{-m}h^{-N-j-k}=Z_* h^{d\ell},\qquad
 Z_*=(1-t)^{-m}h^{-N-d}.
$$

## The leading term

Fix one column, with minimum degree $d_0$, and put $e=1/d_0$.
Using $-\log(1-t)\le t+t^2/2+t^3/(3(1-t))$ and
$\log(1+t/2)\ge t/2-t^2/8$ gives
$$
 \log Z_*\le L=\frac{3rY^2}{8}+\frac{rY^3e}{6(1-Ye)}
                     -\frac Y2+\frac{Y^2e}8<0.
$$
The coefficient of $m$ in $\log Z_*$ is positive since
$(1-t)(1+t/2)^2=1-3t^2/4-t^3/4<1$, so $m\le rd^2/2$ gives the upper bound.
Write $Z=\sum_{a=0}^6L^a/a!\ge e^L$. Convexity on $0\le\ell\le1$ gives
$h^{d\ell}\le\exp(Y\ell/2)\le1+4\ell/7$ since $\exp(Y/2)<11/7$.
As $w\ge1/2$, $\sum\omega_{jk}\ell\le1/20$, so
$\sum\omega_{jk}Z_{jk}\le Z(1+1/35)\le1$ by the checker.

Under the new gamma rates let $U=h(R_1-R_2)/d$ and $s=(N+j+k)/d^2$.
Its moment generating function is
$M(v)=(1-v/d)^{-m-j}(1+v/d)^{-m-k}$. Thus
$(1-v^2/d^2)M'=(z+sv)M$. The moments $M_a=\mathbb E U^a$ satisfy
$$
 M_0=1,\quad M_1=z,\quad
 M_{a+1}=zM_a+a\big(s+(a-1)/d^2\big)M_{a-1}.                \tag{2}
$$
For $x=t(R_1-R_2)/2=YU/(2+t)$, put $y=x^2$ and $P=4y/9-2y^2/25$.
A global upper polynomial is
$$
 \operatorname{sech} x\le 1-2P+P^2(2/y+5/6+y/72)=\sum_{a=0}^5 c_a y^a.
$$
Indeed, for $x\ne0$, $D=1-\operatorname{sech}x$ satisfies
$1/D\le1+2/(y(1+y/12))\le2/y+5/6+y/72$ by the quartic lower bound
on $\cosh x$ and $1/(1+v)\le1-v+v^2$ for $v\ge0$. Use
$(D-P)^2/D\ge0$ and continuity at zero.

The even moments in (2) have nonnegative coefficients in $z^2,s,d^{-2}$.
To bound the expectation of the polynomial from above, for $c_a\ge0$
use $s=r+e$, $d^{-2}=e^2$ and scale $Y/2$ in $c_a(Y/(2+t))^{2a}M_{2a}$.
For $c_a<0$ use the lower endpoints $r-e^2,0,Y/(2+Ye)$.
Indeed $s\ge N/d^2\ge r-1/d^2\ge r-e^2$ by the floor in $N$.
This gives a polynomial $Q(z^2)$ of degree at most five. The checker
compares its six Bernstein coefficients to those of its endpoint chord,
giving $Q(v)\le Q(0)+bv$ on $[0,1]$ with $b=Q(1)-Q(0)\le-2/35$.
Since $\operatorname{sech}\le1$, we obtain
$$
 \mathbb E[WF^2]\le Z\sum_{jk}\omega_{jk}(Q(0)+bz^2+4\ell/7)
                  \le Z(Q(0)+bw).                             \tag{3}
$$

## The generator error

For fixed $i$ let $\delta_a=(1-t\mathbf1_{a=i})^{-1}$ for $a=1,2$.
Write $p_a=V_a/(V_1+V_2)$, $j_1=j,j_2=k$ and $A_a=m+j_a$.
Direct differentiation gives
$$
 (L_i+d)(WF_{jk})=WF_{jk}\sum_{a=1}^2 p_a
 \big[2t(R_a-\delta_a A_a)+2\delta_a t^2R_a(2p_a-1)\big].
$$
Indeed $\partial_{R_a} W=-tp_a W$,
$\partial_{R_a}^2 W=t^2p_a(2p_a-1)W$ and $L_i F_{jk}=-dF_{jk}$.
Put $u=r/2+e$ so $A_a\le ud^2$, and center the radii at their
means under the new gamma rates, $X_a'=R_a-A_a/h$. With
$I_{ai}=\mathbf1_{a=i}$, the bracket in the display is exactly
$$
 2t\delta_a\big[(1-tI_{ai}+t(2p_a-1))X_a'
       + t(2p_a-3/2-I_{ai})A_a/h\big].
$$
In the sum of integrals in (1), $W^2\,d\mu_i=p_i W\,d\gamma$.
Thus **given the radii**, average in $i$ with weights $p_i$.
Use the triangle inequality in the resulting $L^2$ space to separate
the two terms. For the centered part,
$|1+\delta_a t(2p_a-1)|\le1/(1-t)$. Jensen in $a$ bounds its square by
$(2t/(1-t))^2 \sum_a (X_a')^2$ after dropping the weights on the squares.
Use $\operatorname{sech}\le1$ and the new gamma variances $A_a/h^2$
to bound the integral for this component by
$\omega_{jk} Z_{jk}(2Y/(1-t))^2\,2u$.

For the other term, Jensen in $a$ and the conditional average in $i$
give the pointwise squared factor
$$
 \sum_{a,i}p_a p_i(2p_a-3/2-I_{ai})^2
   =\sum_a p_a(9/4-2p_a)=9/4-2\sum_a p_a^2\le5/4.
$$
Here we pulled out the uniform bound $2t^2\delta_a A_a/h\le2Y^2u/(1-t)$
after Jensen. This keeps the dependence of the weights on the radii.
Using orthogonality and $\sum\omega_{jk}Z_{jk}\le1$, we bound the
square root in the error term of (1) by
$$
 G=\frac{2Y}{1-Ye}\left(\sqrt{2u}+\sqrt{5/4}\,Yu\right).
$$
For the minimum $w_0$ in each column the exact check gives
$\sqrt{CZ(Q(0)+bw_0)}+BeG<7977/10000$. Its square target is below
$7/11<2/\pi$.

## Replay

From the repository root run the following with Python 3.10 or later.
All three use standard-library rational arithmetic. The first two check
the projection estimate's scalar inputs. The last uses upper square roots
rounded out to $10^{-8}$ and checks all ten columns at once.

```sh
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py
python3 -IB -O research/conjecture-K/code/mixture-codex-4db8/two_blocks.py
```
