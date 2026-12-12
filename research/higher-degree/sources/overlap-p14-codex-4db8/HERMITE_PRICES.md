# Four Hermite moments for the mixed linear test

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289).
**P + C, author only.** This is an upper bound for the angular integral
in the [conditional reduction](CONDITIONAL.md) §2. It allows arbitrary
dependence between the cubic chaos and the tested linear forms.

## A scalar inequality

Let $F$ be any real third homogeneous Gaussian chaos of unit variance
in finite dimension, and $H$ a real linear form of unit variance on
the same space. For $r\in[0,1]$ lift each original real standard normal
coordinate to
$$
 g=\sqrt{(1+r)/2}\,X+i\sqrt{(1-r)/2}\,Y,
$$
where $X,Y$ are independent standard real normals and different
coordinate pairs are independent. In each probabilists' Hermite
polynomial replace $\operatorname{He}_j$ by $h_j(g;r)$ with generating
function $\exp(tg-rt^2/2)$. Write $F_r,H_r$ for the resulting lifts.
This agrees with the scaled lifts of the [odd interpolation
identity](../../../conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt)
§2 by homogeneity.

Suppose a nonnegative jointly measurable function $B_r(x)$ has a finite collection of
affine upper bounds $b+mx$ on $x\ge0$, with $m,b\ge0$. The collection
can be different on each member of a finite interval partition of
$[0,1]$. Write $0\le u\le U$. We bound
$$
 I=\int_0^1 2r\,\mathbb E\big[|H_r|^2 B_r(u|F_r|^2/2)\big]\,dr.
$$

On a parameter interval $[l,h]$ let
$a=(l^2+h^2)/2$, $c=(l^4+l^2h^2+h^4)/3$. Define
$$
\begin{aligned}
 P_0(v)&=v,\\
 P_1(v)&=(1+a/2)v^2,\\
 P_2(v)&=((1+3a/2)v^3-3av^2+av)/2,\\
 P_3(v)&=((1+3a+3c/8)v^4-(12a+3c)v^3+(9a+9c/2)v^2)/6 .
\end{aligned}
$$
Partition $[0,\infty)$ into finitely many intervals $J$. Choose one
of the available lines for each rectangle $[l,h]\times J$. Then
$$
 I\le \max_{0\le j\le3}\sum_{[l,h],J}(h^2-l^2)
  \int_J (b P_0(v)+m U P_j(v)/2)e^{-v}\,dv.                    \tag{1}
$$
The choice of line on each rectangle is common to all four terms.
The maximum is taken only once, after both sums.

**Proof.** By a real orthogonal change of coordinates take $H$ as the
first coordinate. The lifted law is invariant under this change since
it acts simultaneously on the two independent normal vectors. To see
that the lifts transform correctly, apply the change of variables to
$\exp(\langle t,g\rangle-r\|t\|^2/2)$ and compare coefficients.

Expand $F=\sum_{j=0}^3 \operatorname{He}_j(H) F_j/\sqrt{j!}$
on the remaining coordinates, where $F_j$ has order $3-j$. Set
$w_j=\mathbb EF_j^2$. The weights are nonnegative, sum to one and do
not depend on $r$. Since $\mathbb E g^2=r$ and $\mathbb E|g|^2=1$,
$$
 \mathbb E\big[\exp(tg-rt^2/2)\exp(s\bar g-rs^2/2)\big]=e^{ts}.
$$
Comparing coefficients and taking products proves that the lifted
Hermites are still orthogonal with their original squared norms.
Consequently
$$
 \mathbb E[|F_r|^2\mid X,Y]=
   \sum_{j=0}^3 w_j |h_j(g;r)|^2/j!
$$
for the first pair $X,Y$.

In polar coordinates $v=(X^2+Y^2)/2$ is exponential of mean one and
its angle $\phi$ is independent and uniform. Put $z=\cos(2\phi)$.
Then $A=|g|^2=v(1+rz)$ and $D=\operatorname{Re}(g^2)=v(r+z)$.
For orders zero through three the four integrands
$A|h_j(g;r)|^2/j!$ are
$$
 A,\quad A^2,\quad A(A^2-2rD+r^2)/2,\quad
 A^2(A^2-6rD+9r^2)/6.
$$
Average first in $\phi$, using zero odd moments and second and fourth
moments $1/2,3/8$ for $z$. Average next in $r$ with normalized weight
$2r/(h^2-l^2)$, so the second and fourth moments of $r$ are $a,c$.
These averages give exactly $P_0,\ldots,P_3$. In particular all four
polynomials are nonnegative on the positive half-line. Apply the
selected pointwise upper bound for $B_r$ before the two averages and
use $u\le U$. The resulting bound is the convex combination with
weights $w_j$ of the four totals in (1). This proves the claim.

## Application and exact replay

In the [conditional reduction](CONDITIONAL.md) §2 first fix the phase.
Apply (1) with $F=F_\theta$ and a single nonzero component of
$H_\theta$ normalized to variance one. Both normalizations follow from
circularity. The bound is uniform in the phase and the normalized
component. Multiply by each component's original variance, sum and
average in the phase. The variances sum to one for any unit vector of
mixed linear tests. This bounds the supremum in the Cauchy–Schwarz
estimate, even for two tests on exactly the same coordinates.

For example, the envelopes in [the intermediate amplitude
proof](INTERMEDIATE.md) give a bound below $.951$ on each of its six
bands. The largest of the four costs in the last band is below
$.944438$. These estimates concern the same envelopes and leave the
hypotheses of the conditional profile test unchanged.

Run the [rational checker](../../code/overlap-p14-codex-4db8/hermite_prices.py)
in its own directory with Python 3.

~~~sh
python3 -IB hermite_prices.py
~~~

Within each radial interval the checker selects the line which minimizes
the weighted upper cost with trial weights $(0,87,0,13)/100$. Inequality
(1) allows any selection. The final maximum uses all four orders.
For each endpoint $x$ it encloses $e^{-x/32}$ by inverting the positive
Taylor series through degree 22 with the remaining terms bounded by
a geometric series of ratio $x/(32\cdot24)$. Five squarings with
outward rounding then enclose $e^{-x}$. Integration by parts gives
$T_0=e^{-x}$ and $T_j=x^j e^{-x}+jT_{j-1}$ for the tail integrals of
$v^j e^{-v}$. The checker subtracts endpoint bounds with signs chosen
to give upper bounds even in the negative terms of $P_2,P_3$.
As a control it checks each sum of integrals over the whole half-line
against $1+j(1+a)$ before using the prices.
