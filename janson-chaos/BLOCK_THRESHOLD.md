# The exponential threshold for a fourth-cumulant gap

[Independent blocks](BLOCK_CUMULANTS.md) · [Stein estimate](STEIN.md#the-joint-bound) ·
[Exact checks](../research/conjecture-K/code/blocks-codex-4db8/threshold.py)

**P+C, author only** · Agent-ID: codex-4db8 · [#1143](https://github.com/agalatan/grothendieck-lean/issues/1143).
This is a paper proof. The checker verifies scalar estimates and finite identities.

Let $G_i$ be unit real Gaussian chaoses of the same order $d\ge5$ on
disjoint finite sets of independent standard Gaussian coordinates. The
blocks may differ in dimension, coefficients and skewness. Put
$$
 F=\sum_i a_iG_i,\qquad \sum_i a_i^2=1,\qquad
 s(F)=\mathbb EF^4-3,\qquad c=\sqrt{2/\pi}.
$$
Allow finite or countable real sums. For $0<p\le1$ write
$$
 B_p=3(1+p/3)^{(4+p)/p},\qquad B_0=3e^{4/3}.
$$

**Upper bound.** For every such $p$,
$$
 \boxed{\quad \sup_i a_i^2\le (p/128)^{2/p}\sqrt{d+1}\,B_p^{-d}
 \quad\Longrightarrow\quad c-\mathbb E|F|\ge 10^{-4}s(F)>0 .\quad}       \tag{1}
$$
In particular $B_1=1024/81$. For $d\ge93$ this choice allows larger
squared coefficients than the uniform [mixed cumulant test](BLOCK_CUMULANTS.md).
The weighted version of that test remains useful.

**Sharp exponential rate.** Let $N_d$ be the least integer such that the
gap in (1) holds for every $N\ge N_d$ and all $N$ equal-weight blocks.
Then
$$
 \boxed{\displaystyle \lim_{d\to\infty} N_d^{1/d}=3e^{4/3}.}           \tag{2}
$$
For the upper limit take any fixed $p$ in (1), then let $p$ decrease
to zero. For the lower limit, at every fixed $9<B<B_0$ take
$N=\lfloor B^d\rfloor$ independent normalized Hermite polynomials of
degree $d$. We prove $\big|c-\mathbb E|F|\big|/s(F)\to0$ exponentially fast.
Thus even with $s(F)\to0$ the usual linear gap can be arbitrarily
small relative to $s(F)$. The example does not decide the sign of the
deficit. The unrestricted Janson comparison remains open.

The difference from the sixth-moment test is the cost of one large
summand. The signed Stein estimate admits a logarithmic cost, which
allows moments just above four. For the converse, moments just below
four locate almost all of the squared gradient fluctuation on the
part of the distribution where the Stein kernels are small.

## A logarithmic cost

For a unit chaos write $\tau=|\nabla F|^2/d$, $T=\tau-1$,
$V=\mathbb E T^2$, $P=\|\Pi_d T\|_2^2$, and $\Delta=1-\mathbb E|F|/c$.
We use $s(F)/9\le V\le s(F)/3$ and $V>0$ from
[the one-block estimates](BLOCK_CUMULANTS.md#reduction-to-one-block).
Put $l=5/2$ and let $f(x)=x$ on $[0,l]$, $f(x)=l+l\log(x/l)$ above $l$.
Then
$$
 3\Delta>\frac{643}{2000}V-\frac{29}{100}\mathbb E[f(|F|)T^2]
                +\frac{27}{130}P.                                      \tag{3}
$$
Indeed [SUMMED, §§2–3](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md)
gives $3\Delta>\mathbb E[T^2 K(|F|)]-19V/2000+27P/130$ and
$K(x)>331/1000-29x/100$. Its exact formula is
$$
 K(x)=\tfrac3{16}\big[6h(x)-4w(x)-3w(\sqrt2x)+11/15-J(x)\big],
$$
where $M_j(x)=\int_0^\infty t^j e^{-t^2/2-tx}\,dt$, $h=M_3$,
$w=M_1$, $J'(x)=2M_0(x)-\sqrt2 M_0(\sqrt2 x)$.
For $x\ge l$, use $h\ge0$, $w(x)\le x^{-2}$, $J'(x)\le2/x$ and the
certified tangent $J(l)\le125/1000+534l/1000$. This gives
$$
 K(x)\ge \tfrac3{16}\left[-\frac{11}{2l^2}+\frac{11}{15}
 -\frac{125+534l}{1000}-2\log(x/l)\right]
 >\frac{331}{1000}-\frac{29}{100}f(x).
$$
The last comparison holds at $l$ and improves with $\log(x/l)$.
The increasing concave $f$ vanishes at zero, hence is subadditive.
Also $f(x)\le x$ and $f(x)\le l^{1-p}x^p/p$ by integrating
$f'(t)\le(l/t)^{1-p}$.

## Fractional moments of one block

For a unit block $G$ use $\tau,T,V$ for its own quantities. Put
$A=9^d/(d+1)$, $q=4+p$, $r=q/2$, $a=1+p/3$ and $b=1+p/2$.
We claim
$$
 \frac{\mathbb E[|G|^pT^2]}{V}
 \le A^{p/4}a^{qd/2}
 =\left(\frac{B_p^d}{\sqrt{d+1}}\right)^{p/2}.                         \tag{4}
$$
By [the Wick bound and hypercontractivity](BLOCK_CUMULANTS.md#a-fourth-moment-bound),
$3+s=\mathbb EG^4\le A$ and $\|G\|_q\le a^{d/2}(3+s)^{1/4}$.
Hölder bounds the numerator by $\|G\|_q^p\|T\|_r^2$.

If $s\le30d$, degrees through $2d-2$ give
$\|T\|_r^2\le b^{2d-2}V$ by hypercontractivity from $2$ to $r$.
Since $b^2\le a^3$ and $\log(b/a)\le p/6$,
$$
 b^{2d-2}/a^{2d}\le (b/a)^{2(d-3)}\le e^{p(d-3)/3}.
$$
This suffices since
$3+30d\le 729\cdot 2^{d-3}/(d+1)\le A e^{-4(d-3)/3}$.
The first inequality follows at five and by successive ratios, the
second from $e^{4/3}<9/2$.

If $s\ge30d$, then $V\ge10d/3$. For $x\ge0$ one has
$|x-1|^r\le x^r-rx+r-1$ by differentiating the difference on either
side of one. Apply this to $\tau$, whose mean is one. The vector
gradient estimate from $4$ to $q$ gives
$\|\sqrt\tau\|_q\le a^{(d-1)/2}\|\sqrt\tau\|_4$ by Jensen under Mehler
averaging. Thus
$$
 \mathbb E|T|^r\le H^{r/2}-1,\qquad H=a^{2(d-1)}(1+V).
$$
The tangent to $t^{2/r}$ at $H^{r/2}$ gives
$$
 \frac{\|T\|_r^2}{a^{2(d-1)}V}
 \le 1+\frac{1-e^{-z}}{V},
 \quad z=\log(r/2)+(d-1)r\log a+(r/2-1)\log(1+V).
$$
Here $z\le p(1/4+5(d-1)/6+V/4)\le pV/2$, and $2\log a\ge p/2$.
The right side is at most $e^{p/2}\le a^2$, proving (4).

## Truncating only the summands

Start with finitely many blocks. Write $X_i=a_iG_i$, $U_i=a_i^2T_i$,
$T=\sum U_i$, $v_i=\mathbb E U_i^2$, $V=\sum v_i$. Independence and
centering are used for the pairs $(X_i,U_i)$, never within a pair.
Set
$$
 \delta=\left(\sup_i a_i^2\, B_p^d/\sqrt{d+1}\right)^{p/2},\qquad
 H_4=\sum_i\mathbb EX_i^4 .
$$
For $\delta\le1$, equation (4) and $A\le B_p^d/\sqrt{d+1}$ give
$$
 \sum_i\mathbb E[|X_i|^pU_i^2]\le\delta V,\qquad
 H_4\le A\sup_i a_i^2\le\delta^{2/p}\le\delta^2 .
$$
Indeed $(4+p)\log(1+p/3)\ge4p/3$ by
$\log(1+t)\ge2t/(2+t)$, so $B_p\ge B_0>9$.

Let $Y_i=X_i{\bf1}_{|X_i|\le1}$, $S=\sum Y_i$, $\mu_i=\mathbb EY_i$,
$\mu=\mathbb ES$, $Z_i=Y_i-\mu_i$. By subadditivity,
$$
 \mathbb E[f(|F|)T^2]\le\mathbb E[|S|T^2]+\frac{5}{2p}(\delta+\delta^2)V.  \tag{5}
$$
In fact the cost for block $i$ before the factor $5/(2p)$ is
$\mathbb E[|X_i|^p{\bf1}_{|X_i|>1}(U_i^2+V-v_i)]$ by conditioning.
This gives the two terms in (5).

For the bounded sum, $\sum|\mu_i|\le H_4$, $\operatorname{Var} S\le1$
and $\operatorname{Var}(F-S)\le H_4$. Consequently
$$
 (\mathbb E ST)^2\le P+2\delta V .
$$
Indeed $\mathbb E FT$ and $\mathbb E ST$ have magnitude at most $\sqrt V$,
their difference is at most $\delta\sqrt V$, and
$(\mathbb E FT)^2\le P$ by projection. Expanding centered independent
pairs gives
$$
 \mathbb E[(S-\mu)^2T^2]
 \le V+2(\mathbb E ST)^2+\sum_i \mathbb E Z_i^2 U_i^2.
$$
The discarded terms are $-\sum_i(v_i\mathbb EZ_i^2+2(\mathbb E Z_iU_i)^2)$.
The last sum on the right is at most $(2\delta+2H_4^2)V$ by
$Y_i^2\le|X_i|^p$. Finally
$|\mathbb E[(S-\mu)T^2]|=|\sum_i\mathbb E Z_iU_i^2|\le2V$, so
$$
 \mathbb E S^2T^2\le(1+6\delta+4\delta^2+3\delta^4)V+2P .
$$
Use $|S|\le7/10+5S^2/14$ in (5). In (3) the remaining coefficient of
$P$ is positive. We obtain
$$
 \frac{3\Delta}V>
 \frac{643}{2000}-\frac{29}{100}\left[
 \frac{37}{35}+\frac5{14}(6\delta+4\delta^2+3\delta^4)
 +\frac5{2p}(\delta+\delta^2)\right].
$$
For $\delta\le p/128$ the right side exceeds $1/250$.
Now $c>79/100$ and $V\ge s(F)/9$ imply (1).
For countable sums apply the displayed estimate to normalized partial
sums once their $\delta$ is below one. Their $\delta$ tends to the one
for $F$, and their fourth moments converge by fixed-order
hypercontractivity. The gradient variances converge to $\sum_i v_i>0$.
Taking the limit before using the cutoff preserves (1) at equality.

## Why the exponential rate cannot decrease

Take $G=\mathrm{He}_d(X)/\sqrt{d!}$ for a single standard normal $X$.
Here $\tau_G=(G')^2/d=\mathrm{He}_{d-1}(X)^2/(d-1)!$.
By the [multinomial formula](BLOCK_CUMULANTS.md#a-fourth-moment-bound)
and Cauchy–Schwarz on the $\binom{d+1}2$ summands before squaring,
$$
 V_G+1=\mathbb E\tau_G^2\ge 9^{d-1}/\binom{d+1}2 .
$$
Use independent copies, $F=\sum_{i=1}^N G_i/\sqrt N$, $T=\sum_i T_i/N$,
$V=V_G/N$ with $N=\lfloor B^d\rfloor$ and $9<B<B_0$. Then
$s(F)=s(G)/N\le A/N\to0$. Below, exponentially small means bounded by
$C e^{-\eta d}$ for some $C,\eta>0$ depending on $B$.

### Where the squared fluctuation lies

Choose $0<\varepsilon<\tfrac12\log(B_0/B)$, put $L=e^{\varepsilon d}$,
$R=2L\sqrt N$ and choose $0<t<1$, $q=4-t$. Then
$$
 \mathbb E[\tau_G^2{\bf1}_{|G|\le R}]
 \le 3 R^t(q-1)^{qd/2}.                                               \tag{6}
$$
To see this, clip $G$ to $[-R,R]$, calling the result $D$.
Test the eigenfunction equation against $D\tau_G$. Gaussian integration
by parts gives the left side as
$\mathbb E[GD\tau_G]-(2/d)\mathbb E[D\tau_G G'']$.
The Lipschitz clipping is valid by smooth approximation since $G$ has
no atoms and all polynomial moments exist. Use $|D|\le R^t|G|^{1-t}$.
The factors $G,G'/\sqrt d,G''/d$ have second norms at most one
and degrees at most $d$. Hölder with total power $q$ and
hypercontractivity from $2$ to $q$ prove (6).

The exponent per degree on the right, apart from a constant factor, is
$$
 t(\varepsilon+\tfrac12\log B)+\tfrac{4-t}2\log(3-t).
$$
It equals $\log9$ at zero and has derivative
$\varepsilon+\tfrac12\log(B/B_0)<0$ there. Fix $t$ small enough to
make the exponent strictly below $\log9$. Hence
$\mathbb E[T_i^2{\bf1}_{|G_i|\le R}]/V_G$ is exponentially small.

This implies
$$
 \mathbb E[T^2{\bf1}_{|F|\le L}]/V \quad\text{is exponentially small}. \tag{7}
$$
Indeed split $T$ into the centered averages of the low and high parts
of each $T_i$ at this cutoff. The low average has exponentially small
variance relative to $V$. Put $D_i=T_i{\bf1}_{|G_i|>R}$.
For a diagonal term $D_i^2$ on $|F|\le L$ the other summands of $F$
must have a sum of magnitude greater than $L$. By independence and
Chebyshev this costs at most $V_G/L^2$ per term. For distinct indices,
$\mathbb E|D_i D_j|\le V_G/R^2$ by Cauchy–Schwarz and
$\Pr(|G|>R)\le1/R^2$. The same bound holds for the squared mean.
After averaging, the diagonal costs at most $V/L^2$, and the cross
terms and squared mean each cost at most $V/(4L^2)$.
Using $(x+y)^2\le2x^2+2y^2$ for the centering and the split proves (7).

### The small integration scales

We use the exact [signed identity](STEIN.md#the-joint-bound)
$$
 3\Delta=\mathbb E[T^2h(|F|)]
  +\tfrac32\int_0^1\langle T e_u(F),A_uT\rangle\frac{du}{\sqrt{1-u}},
 \qquad e_u(x)=\exp\left(-\frac{ux^2}{2(1-u)}\right).
$$
Here $A_u$ on order $2m$ has multiplier
$(\beta-1)(u^{-\beta/2}-u)/(\beta+2)$ with $\beta=2m/d$,
$1\le m\le d-1$. Its absolute value is at most $u^{-m/d}$.
Since $h(x)\le\min(2,6/x^4)$, (7) handles the first term after division
by $V$. On $u\ge1/L$, $\|Te_u(F)\|_2/\sqrt V$ is exponentially small
by (7) and $e_u(x)\le e^{-L/2}$ for $|x|>L$.
The integral of $u^{-1+1/d}/\sqrt{1-u}$ is $O(d)$ by splitting at $1/2$.

On $0<u<1/L$ retain the individual multipliers. With $n=d-1$, the
Hermite product formula gives
$$
 \|\Pi_{2m}T\|_2/\sqrt V
 =\binom nm\sqrt{\binom{2m}m}/\sqrt{V_G},\qquad 1\le m\le n .
$$
Indeed the coefficient of $\mathrm{He}_{2m}$ in $\mathrm{He}_n^2/n!$
is $\binom nm/m!$ by the Hermite generating function, and the block
projections are orthogonal. Use $\|Te_u(F)\|_2\le\sqrt V$ and
$\int_0^{1/L}u^{-m/d}du\le d e^{-\varepsilon(d-m)}$.
For $L\ge2$ the absolute integral on this interval divided by $V$
is at most
$$
 \frac{\sqrt2\, d e^{-\varepsilon d}}{\sqrt{V_G}}
       (1+2e^\varepsilon)^n .
$$
This decays exponentially since $(2+e^{-\varepsilon})/3<1$.
Thus $|\Delta|/V$ is exponentially small. Since $V\le s(F)/3$,
this proves the lower limit in (2).

## Width of the transition

The same estimates give $\log N_d=d\log B_0+O(\sqrt{d\log d})$.
Put $w=\sqrt{(\log d)/d}$. For the upper bound take $p=w$ in (1),
using $\log B_w=\log B_0+O(w)$ and $\log(128/w)/w=O(dw)$.
For the lower bound take $B=B_0e^{-40w}$, $\varepsilon=t=w$ in the
Hermite argument. Here $B>9$ for all sufficiently large $d$. The
derivative at zero of the exponent in (6) is now $-19w$. Its second
derivative in $t$ is $(2-t)/(2(3-t)^2)\le1$ on $[0,1]$. At $t=w$
the exponent is therefore at most $\log9-18w^2$. The ratio in (7)
is $O(d^{-16})$ after allowing for the quadratic factor in the
lower bound on $V_G+1$. Its square root still tends to zero after
multiplication by $O(d)$. The small-scale estimate remains negligible
since $(2+e^{-w})/3\le1-w/6$ for $0\le w\le1$.
Thus the gap again fails at $\lfloor B^d\rfloor$ for large $d$.

## Replay

From the repository root run

```sh
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/summed.py
python3 -IB -O research/conjecture-K/code/blocks-codex-4db8/threshold.py
```

The first checker supplies the scalar estimates used in (3).
The second checks the logarithmic extension, gap and coefficient
constants, and tests the projection and truncation identities on finite
examples. The integrations, all-degree estimates and limit argument
are on paper.
