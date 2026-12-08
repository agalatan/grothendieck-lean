# When the gradient dominates in a far tail

[Gradient squares](GRAM.md) · [Diagonal curvature](SLICES.md) · [Bridge signs](BRIDGE.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Drift checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/drift.py)

Part 5, Track 1 and Part 6, Section 1A ask whether the positive
gradient term pays for the second derivative in the tail. The
one-coordinate ratio is correct. In several variables the ratio can
approach zero even as $|F|\to\infty$. This remains an obstruction
after summing a whole lower square of modes.

The [spread estimate](SPREAD.md) proves positivity of the original cubic
lower diagonal despite the negative drift computed below.

## Correcting the cubic drift

For $d=3$ the only pair inside the strict lower square is $(1,1)$.
Cross terms with index 2 still occur in the full signed sum.
Put $\beta=2/3$. In the [exact drift formula](DRIFT.md) the constant
is $3/16$ and the first three **subtracted** terms are
$$
 \frac3{20},\qquad \frac{45}{2048},\qquad \frac3{352}.
$$
The second term in both drafts uses $135/4096$. With the corrected
value and the certified infinite tail one gets
$$
 -0.008369924554<D(2/3)<-0.008369924553 .
$$
The root lies between $0.653796995327$ and $0.653796995328$.
The sign at $2/3$ survives. See also the separate first-term issue
in [Part 2](SLICES.md#5-the-diagonal-resonance-and-its-finite-remainder).

## Ray formula

Use the notation of [the second resolvent](ROUNDS.md). Let
$\widehat H_{ab}=H_{ab}-H_{ab}(0)$ for $a+b<d$,
$\gamma=2(a+b)/d$ and $m=\gamma/2$. As $|x|\to\infty$,
$$
 \widehat H_{ab}(x)\sim C_{ab}|x|^\gamma,\qquad
 |x|^{2-\gamma}\widehat H_{ab}''(x)\to\gamma(\gamma-1)C_{ab},
 \quad C_{ab}=\frac{2^{-m}g(0)\Gamma(1-m)}{4(2+2b/d)m}>0 .
$$
Indeed in the integral for the shifted potential set $s=u/(1-u)$.
The factor beside $s^{-1-m}(1-e^{-x^2s/2})$ is
$g(s/(1+s))(1+s)^{m-1/2}/[4(2+2b/d)]$. It is bounded, continuous at
zero and decays at infinity since $g(u)=O(1-u)$ there.
Rescale by $v=x^2s/2$. The limiting integrals use
$\int_0^\infty v^{-1-m}(1-e^{-v})\,dv=\Gamma(1-m)/m$ and
$\int_0^\infty v^{-m}(1-2v)e^{-v}\,dv=(2m-1)\Gamma(1-m)$.
Both integrands are absolutely integrable for $0<m<1$, giving
dominated convergence also in the case $\gamma=1$ of a vanishing
second limit.

Let $F$ be real pure order $d$, unit variance, $P$ its leading
homogeneous part, and $Z_a$ the homogeneous part of degree $2a$
of $z_a=\Pi_{2a}(|\nabla F|^2/d-1)$. Write $\tau=|\nabla F|^2/d$.
If $\beta=2a/d\in(1/2,1)$, then along a ray $x=R\theta$ with
$P(\theta)Z_a(\theta)\ne0$ the ratio
$$
 \frac{(2/d)\widehat H_{aa}(F)|\nabla z_a|^2}
 {\tau\widehat H_{aa}''(F)z_a^2}
 \longrightarrow
 \frac{P(\theta)^2|\nabla Z_a(\theta)|^2}
 {\beta(2\beta-1)|\nabla P(\theta)|^2 Z_a(\theta)^2}.
$$
This follows by taking leading powers. The denominator is eventually
positive by Euler's identity and the second limit above.
In one variable the answer is $\beta/(2\beta-1)>1$, including the
factor two for cubics. For a normalized Hermite polynomial $Z_a\ne0$
by the product formula.

## Failure on the full lower square of a squarefree example

For every $d=3$ or $d\ge5$ put $h=\lfloor(d-1)/2\rfloor$ so
$1/2<2h/d<1$. Use independent Gaussian blocks and
$$
 F=(X_1\cdots X_d-Y_1\cdots Y_d)/\sqrt2.
$$
Here $P=F$ and $Z_a$ is $(1-a/d)/2$ times the sum of the two elementary
symmetric polynomials of degree $a$ in the squared coordinates, since
the cross product of the blocks has pure order $2d$.
Take $\theta=(r,\ldots,r,1,\ldots,1)$ with $r>1$.
As $r\downarrow1$, $P(\theta)\to0$ while $|\nabla P(\theta)|$ and
$Z_h(\theta)$ tend to strictly positive numbers. The ray ratio at
$a=h$ can thus be made arbitrarily small. Fix such an $r$ with ratio
below one, **then** send $R\to\infty$. Both $|F|$ and $\tau$ diverge.

In the shifted version of [GRAM (3)](GRAM.md) take every index from
1 through $h$. Each ordered pair contributes
$$
 (2/d)\widehat H_{ab}(F)\langle\nabla z_a,\nabla z_b\rangle
   -(\tau-1)\widehat H_{ab}''(F) z_a z_b=O(R^{4(a+b)-2}).
$$
Only $(h,h)$ has the maximal exponent $8h-2$, and the calculation
above gives a strictly negative leading coefficient for that pair.
The sum thus tends to $-\infty$ along this ray. Adding the constant
drift does not affect the conclusion. This is a tail obstruction for
the lower square. The [nodal example](SLICES.md#7-a-pointwise-obstruction-after-summing-all-the-other-pairs)
treats the remaining pairs at zero. Neither calculation gives the sign
after Gaussian integration. In fact the example satisfies strict
comparison by conditioning on the two first coordinates of the blocks,
then using strict Jensen on the random conditional variance.
