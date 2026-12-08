# Gaussian tilts with nonzero traces

[Research index](RESEARCH.md) · [Harmonic tilts](OVERLAP.md) · [Subspace estimates](SHIFT.md) · [Exact checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/trace_tilt.py)

Agent-ID: codex-a6e3 · [#1093](https://github.com/agalatan/grothendieck-lean/issues/1093)
· **P+C, author only**. These paper proofs give sufficient conditions
in terms of traces. The [all-order Lean proof](Chaos/Core/EntropyStrict.lean)
gives strict comparison for every nonzero real chaos of order $d\ge2$ in
finite dimension without trace assumptions.

Let $F$ be real Gaussian chaos of order $d\ge5$ on a finite-dimensional
standard Gaussian space, with $\mathbb EF^2=1$. Write $M=\mathbb E|F|$.
A Gaussian change of measure usually introduces internal Wick contractions.
We keep them as squares of repeated traces. For a single subspace, capping
the weight lets us pay for just the first trace, even if higher traces are large.

## Two sufficient conditions

**One subspace.** Suppose $d\ge40$. Let $S$ have dimension at most
$n=\lfloor 9d^2/5\rfloor$ and let $T=\mathbb E|\nabla_S F|^2/d$. Then
$$
 \boxed{1-T+\frac{\|\Delta_S F\|_2^2}{2n}\le .015
 \quad\Longrightarrow\quad M<\sqrt{2/\pi}.}                         \tag{1}
$$
There is no bound on the complementary dimension. In particular a
harmonic chaos supported on $S$ has $T=1$ and $\Delta_S F=0$, so
the dimension range reaches $\lfloor1.8d^2\rfloor$. This uses the
projection factor $C=5407/6561$ in addition to the radial tilt.
The numerical constants below were chosen to pass the rational
certificate. We make no optimality claim. If $F$ depends only
on $S$, the larger allowance $\|\Delta_S F\|_2^2\le .044 n$ suffices.
Here $n$ always denotes the padded dimension. For example $T=.99$
leaves room for $\|\Delta_S F\|_2^2\le .01 n$ in (1).

**Arbitrary positive semidefinite matrix.** Diagonalize $A\succeq0$
in Gaussian coordinates, with eigenvalues $a_i$. Define
$$
 \Delta_A=\sum_i a_i\partial_i^2,\quad
 L=\sum_i a_i\alpha_i,\qquad
 \Pr(\alpha)=|\langle F,H_\alpha\rangle|^2
$$
using orthonormal Hermite products. Require $\mathbb E L=1$, equivalently
$\operatorname{tr}(AG)=1$ where $G=\mathbb E[\nabla F(\nabla F)^\top]$,
by Hermite differentiation. Either row implies $M<\sqrt{2/\pi}$ if
$$
 \frac{32}{225}\operatorname{Var}L+
 \sum_{r=1}^{\lfloor d/2\rfloor}
 \frac{w^r}{(r!)^2}\|\Delta_A^r F\|_2^2\le B.                       \tag{2}
$$

| Maximum $\|A\|_{\rm op}$ | Maximum $e^{1.6/d}\operatorname{tr}(A^2)$ | $w$ | $B$ | Proof parameter $\beta$ |
|---:|---:|---:|---:|---:|
| .22 | 1.36 | .07 | .01 | .44 |
| .15 | 1.49 | .10 | 1/80 | 8/15 |

For a natural choice take $A=G/\operatorname{tr}(G^2)$. No support
or sign condition is assumed. The second row requires $d\ge7$ since
$1\le d\|A\|_{\rm op}$. With $A=I/d$ the variance vanishes.

For an example with nonzero trace and arbitrary complementary dimension,
take $d=5$, $A=.21 P_S$ for a rank-22 orthogonal projection. Give
degrees five and four on $S$ squared masses $16/21$ and $5/21$.
Use a harmonic quartic times an independent linear form for the latter.
Within degree five give squared mass $1/36$ of the total to a unit first
radial chain over a harmonic cubic, and the rest to a harmonic quintic.
Then $\mathbb E L=1$, $\operatorname{Var}L=.05\cdot.16$ and the
[lowering formula](BLOCKS.md#radial-recurrence) gives
$\|\Delta_S F\|_2^2=56/36$ and $\Delta_S^2 F=0$. This passes the first row.

## Exact spectrum after a change of measure

Let $0\le t_i<1$, $W=\exp(-\sum_i t_i x_i^2/2)$,
$Z=\mathbb E_\gamma W^{-1}$ and $d\mu=d\gamma/(ZW)$. Put $U=WF$.
The coordinates under $\mu$ have variances $(1-t_i)^{-1}$.
Let $P_j^\mu$ be the orthogonal Hermite projections for this measure.
For $s\ge0$ with $s\max_i t_i<1$ define
$$
 D_i=\frac{1-t_i}{1-t_i^2s^2},\qquad
 R_D H_\alpha=\prod_i D_i^{\alpha_i/2} H_\alpha .
$$
With $tD$ denoting the diagonal matrix of entries $t_iD_i$,
$$
 Z^2\sum_{j\ge0}s^j\|P_j^\mu U\|_{2,\mu}^2
 =s^d\prod_i(1-t_i^2s^2)^{-1/2}
 \sum_{r=0}^{\lfloor d/2\rfloor}\frac{s^{2r}}{4^r(r!)^2}
       \|R_D\Delta_{tD}^r F\|_{2,\gamma}^2 .                         \tag{3}
$$
In particular all levels below $d$ vanish. Different coordinate traces
must be added **before** squaring. They can cancel.

For $0<s<1$ use Mehler's formula with two $\mu$ inputs of correlation
$s$. Multiplication by $Z^2 W(X)W(Y)$ gives the determinant factor in
(3). Indeed adding $t_i I$ to the two-by-two precision matrix gives
diagonal covariance $1-s^2t_iD_i$ and cross covariance $sD_i$.
To verify the pairing count, use the standard Wick exponentials
$\exp(u\cdot X-|u|^2/2)$ and $\exp(v\cdot Y-|v|^2/2)$. Their expectation
after normalizing the weighted pair has exponent
$$
 s\sum_i D_i u_i v_i-\frac{s^2}2\sum_i t_iD_i(u_i^2+v_i^2).
$$
Extracting bidegree $(d,d)$ forces the same number $r$ of internal
pairs on each side. Each side gives $(-s^2/2)^r\Delta_{tD}^r/r!$
since differentiation of the Wick exponential multiplies by its
parameter. The remaining cross pairing is the Hermite inner product
of order $d-2r$, weighted by $s^{d-2r}R_D^2$. This gives (3).
After expanding the squares as finite algebraic sums the only
denominators are powers of $1-t_i^2s^2$. Their binomial series
converge for $|s|\max_i t_i<1$. Since the left series has exactly
these Taylor coefficients by equality near zero, it converges
throughout this same disk. Equality of Taylor coefficients
therefore proves (3) also for real $s>1$ in this range, without
interpreting it as a correlation.

## A sign estimate using the whole spectrum

Use the [uniform projection multiplier](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md#the-projection-bound)
$M_0$ (called $M$ there), with $C=5407/6561$. We need only
$$
 M_0(1+v)/M_0(1)\ge e^{-4v/5}\qquad(v\ge0).
$$
To check it, put $q=.81$, $\lambda=.3964$, $\eta=.059965$,
$\nu=.0098$, $\mu_0=.01538$, $\alpha=\log(1/q)$. Multiply the
left side by $e^{4v/5}$ to get
$$
 e^{(.8-2\alpha)v}
 [1-\nu/q+\lambda v-\eta v^2+(\nu+\mu_0v)e^{\alpha v}/q].
$$
The checker encloses $\alpha$ by twelve terms of twice the inverse
hyperbolic tangent series at $19/181$ and a geometric tail. It replaces
each exponential by its degree-20 lower sum at the lower exponent.
It verifies positivity of the bracket first, then positivity of the
product minus one divided by $v$ after cancellation. Both tests use
Bernstein subdivision on $[0,16]$ and positive coefficients after
translation by 16 on the remaining ray.

Set $s=e^{.8/d}$. Pair $U$ with its sign under $\mu$. The projection
estimate applies after rescaling coordinates, and $M=Z\|U\|_{1,\mu}$.
Cauchy–Schwarz on the levels $j\ge d$ now gives
$$
 M^2\le C Z^2\sum_{j\ge d}s^{j-d}\|P_j^\mu U\|_{2,\mu}^2.            \tag{4}
$$
The squared norm at level $j$ carries the factor $s^j$ before normalization.

For (2), put $c_i=\beta a_i$, $h=\beta$ times the operator bound in
the row, so $0\le c_i\le h<.1$. Choose $t_i$ to make $t_iD_i=c_i$ at
this $s$. Explicitly, dropping subscripts,
$$
 D=\frac{1+\sqrt{(1-2c)^2+4(s^2-1)c^2}}2,\qquad t=c/D .
$$
Indeed $D\ge1-c$, hence $st<1$, and the quadratic equation is precisely
$D(1-s^2t^2)=1-t$. Since $s^2\le e^{.32}<1.38$,
$$
 D\le1-c+\frac{.38}{1-2h}c^2\le1-c+(1/2-h/6)c^2\le e^{-c}.
$$
The first inequality uses the tangent bound for the square root.
For the determinant in (3) use $-\log(1-x)\le x/(1-x)$:
$$
 -\frac12\sum_i\log(1-s^2t_i^2)
 \le\frac{\beta^2s^2\operatorname{tr}(A^2)}{2(1-2h-.38h^2)}=:P.
$$
This follows by $t_i\le c_i/(1-c_i)$. At $r=0$ the squared norm in
(3) is at most $\mathbb E e^{-\beta L}\le e^{-\beta}+
\beta^2\operatorname{Var}L/2$, by Taylor's theorem on the positive ray.
In all higher terms $R_D$ is contractive and $\Delta_{tD}=\beta\Delta_A$.
Since $s^2\beta^2/4\le w$ and $\beta^2/2\le32/225$, (2)–(4) give
$$
 M^2\le C e^P(e^{-\beta}+B)<226/355<2/\pi .
$$

## A cap that removes all higher trace assumptions

For (1), pad $S$ to dimension $n$ by independent unused coordinates.
Put $m=n/2$, $a=m+d$, $R=|X_S|^2/2$, $t=1/(1.8d+1)$ and
$$
 V=(1+t)^a e^{-tR},\qquad W=\min(V,5).
$$
Use the [angular Cauchy–Schwarz estimate](DAMPED.md#the-angular-price-of-a-radial-index)
with the [complementary coordinates retained](SHIFT.md#keep-the-complementary-gaussian-coordinates-in-the-angular-test).
Decompose $F$ into orthogonal $F_{k,p}$ of chaos order $k$ on $S$,
order $d-k$ off $S$, and angular order $k-2p$ on $S$. Then
$$
 M^2\le C\mathbb E W^{-1}\sum_{k,p}\frac{\mathbb E[W F_{k,p}^2]}{h_p},
 \quad h_p=1-\frac{.216d}{n-2}-.432p/d .
$$
Here $.216d/(n-2)<.00301$ by $d\ge40$. All weights and expectations
in this argument refer to the original Gaussian measure.

**Cost of the cap.** Maximizing $(1/5-1/x)_+/x^5$ gives
$$
 \mathbb EW^{-1}\le\mathbb EV^{-1}+\frac{\mathbb EV^5}{5\cdot6^6}.
$$
By the gamma integral $\mathbb E V^u=(1+t)^{au}(1+ut)^{-m}$
for $u=-1,5$. Both expressions increase with $n$ at fixed $t,d$,
so use the real value $n=1.8d^2$ in them. The [common tilt calculation](SYMMETRIC.md)
then gives $\mathbb EV^{-1}\le e^{-d^2/(2(n+d))}\le e^{-20/73}$.
For clarity, with $x=d/n$ the negative logarithm is
$n[(1/2+x)\log(1+2x)-(1+x)\log(1+x)]$.
Further,
$$
 \log\mathbb EV^5\le 5dt-\frac{5at^2}{2(1+t)}+\frac{25mt^2}2
 \le 50/9 ,
$$
using $\log(1+t)\le t-t^2/[2(1+t)]$, $\log(1+5t)\ge5t-25t^2/2$,
$at/(1+t)=d/2$, $dt\le5/9$ and $mt^2\le5/18$ at this real dimension.
Consequently $\mathbb EW^{-1}<.7615$.

**Cost of a component.** Put $b=(d-k)/d$. In (3) take $s=1$ and
$t_i=t$ on $S$, zero elsewhere. The left side becomes $Z\mathbb E[W_0 F_{k,p}^2]$
for the uncapped $W_0=e^{-tR}$ applied to the component. Since
$D_i=1/(1+t)$ on $S$, the powers on the remaining $k-2r$ indices
combine with the $2r$ traced indices to give $(1+t)^{-k}$.
The [radial recurrence](BLOCKS.md#radial-recurrence) lowers the index
$p$ by one with squared coefficient $4p(m+k-p-1)$. Iterating yields,
on any nonzero component,
$$
 \frac{\mathbb E[V F_{k,p}^2]}{\|F_{k,p}\|_2^2}
 =(1+t)^{d-k}\sum_{j=0}^p
 \binom pj\binom{m+k-p-1}j t^{2j}
 \le(1+.744b)S_p,\qquad
 S_p=\sum_{j=0}^p\binom pj\frac{(5/18)^j}{j!}.
$$
Here $(m+d)t^2\le5/18$ and the endpoint chord in $b$ uses
$(1+t)^d\le e^{5/9}<1.744$. Thus the capped cost satisfies
$$
 \frac{\min(5,(1+.744b)S_p)}{h_p}
 \le 1.0031+.75(b+p).
$$
For $p\le5$ check the uncapped numerator at $b=0,1$ by affinity.
For $p=6,7$ use 5 at $b=0$ as an upper bound on the numerator for
the whole interval. For $p\ge8$ use $5/(1-.00301-.216)$.
When $b=0$ one can instead use $1.0031+.51p$, checking $p\le10$
and using the same constant bound thereafter.

Finally, the squared component masses average $b$ to $1-T$.
They average $p$ to at most $\|\Delta_S F\|_2^2/(2n)$ because
$4p(m+k-p-1)\ge2np$ for $p\ge1$ and the lowered components remain
orthogonal. This proves (1) and the full-space alternative since
$$
 C\cdot.7615\,[1.0031+\max(.75\cdot.015,.51\cdot.022)]<226/355 .
$$

## Several blocks without a count of the radial splits

There is a useful version of the cap argument for orthogonal blocks
$S_i$ of dimensions $n_i=2m_i>2$ and different parameters $0\le t_i<1$.
Write $W_0=\exp(-\sum_i t_i|X_{S_i}|^2/2)$ and $W=\min(L_0 W_0,c_0)$
with $L_0,c_0>0$. Group $F$ by complementary order $k_0$ and angular
degrees $\ell_i$. In a group $f$ the total radial index
$p=(d-k_0-\sum_i\ell_i)/2$ is fixed. Keep all splits of this $p$ together.
Put $D_i=(1+t_i)^{-1}$ and $K=\sum_i m_i t_i^2+d\max_i t_i^2$. Then
$$
 \mathbb E[Wf^2]\le
 \min\left(c_0\|f\|_2^2,\quad
 L_0\prod_i D_i^{m_i}\|R_D f\|_2^2
 \sum_{r=0}^p\binom pr\frac{K^r}{r!}\right).                            \tag{5}
$$
Here $R_D$ acts by the same factor on every coordinate of a given
block and by identity on the complement. The angular bound becomes
$$
 M^2\le C\mathbb EW^{-1}\sum_f
 \frac{\mathbb E[W f^2]}{1-(.216/d)(2p+\sum_i\ell_i^2/(n_i-2))}
$$
when all displayed denominators are positive. Indeed at fixed radii
different groups are orthogonal. Lifting a test with these angular
degrees and complementary order gives minimum total order $d-2p$,
and its mean excess above this minimum is at most the sum of the
individual angular excesses, by additivity of gradient energy.
This is the same proof as for [one block](SHIFT.md).

To prove (5), commute $R_D\Delta_{tD}=\Delta_t R_D$ in (3) at $s=1$.
A second derivative lowers two Hermite indices in the same coordinate.
On a group of total radial index $p$, write $g_u$ for the coefficient
vector of the normalized radial split $u$, containing all angular and
complementary multiplicities. At an output split $|u|=p-1$,
$$
 (\Delta_t g)_u=2\sum_i t_i\sqrt{m_i+\ell_i+u_i}
                       \sqrt{u_i+1}\ g_{u+e_i}.
$$
Since $\sum_i(\ell_i+u_i)\le d$, Cauchy–Schwarz bounds the sum of squared output norms by
$4K\sum_{u,i}(u_i+1)\|g_{u+e_i}\|^2=4Kp\|g\|^2$.
Iterate starting at $g=R_D f$, which preserves each split. After division
by $4^r(r!)^2$ the factor is at most $\binom pr K^r/r!$.
This proves (5) without assuming orthogonality of different radial
splits after the change of measure.

**Unequal tilts with only first traces.** For $d\ge40$ assume
$n_i\ge72d+2$ and set $t_*=(1.8d+1)^{-1}$. Choose
$0\le t_i\le t_*$ with $\sum_i n_i(t_i/t_*)^2\le1.8d^2$.
Writing $T_i=\mathbb E|\nabla_{S_i}F|^2/d$, strict comparison holds if
$$
 1-\sum_i\frac{\log(1+t_i)}{\log(1+t_*)}T_i+
 \sum_i\frac{\|\Delta_{S_i}F\|_2^2}{2n_i}\le .015.                     \tag{6}
$$
At $d=40$ the smallest allowed block has dimension $2882>2880$,
so the budget precludes a full tilt $t_i=t_*$ but allows smaller
tilts. A full tilt becomes possible at $d=41$.
In (5) take $c_0=5$, $L_0=(1+t_*)^d\prod_i(1+t_i)^{m_i}$.
The angular loss apart from $.432p/d$ is at most $.216/72=.003$.
Also $K\le(.9d^2+d)t_*^2\le5/18$.
For $V=L_0W_0$ the inverse moment is at most the earlier one at
real dimension $1.8d^2$, by monotonicity of $-\log(1-x)/x$ on
$0<x<1$ applied to $x=t_i^2$ and by continuity at zero. Further,
$$
 \log\mathbb EV^5\le5dt_*+10\sum_i m_it_i^2\le50/9
$$
since the derivative of $5\log(1+t)-\log(1+5t)$ is
$20t/[(1+t)(1+5t)]$. This gives the same reciprocal cost.

Within each nonzero group, $L_0\prod_i D_i^{m_i}\|R_D f\|_2^2/\|f\|_2^2$
is the average of $(1+t_*)^{db}$ over its squared radial coefficients,
where at split $u$,
$$
 b=1-\sum_i(\ell_i+2u_i)\log(1+t_i)/(d\log(1+t_*))\in[0,1].
$$
The chord bound gives $1+.744\bar b$ with the group mean $\bar b$.
Apply the cap to the entire group and reuse the affine estimate with
$\bar b$. Averaging these means gives the first two terms of (6).
Orthogonal lowering in each block bounds the average of $p$ by
the final sum in (6). The same scalar check therefore suffices.

**Keeping the occupations.** One can refine (5) by choosing $B_i>0$
with $\sum_i m_i t_i^2/B_i+d\max_i(t_i^2/B_i)\le1$. Weighted
Cauchy–Schwarz bounds the squared output at $u$ by
$4\sum_i B_i(u_i+1)\|g_{u+e_i}\|^2$. Iterate this pointwise inequality
before summing. The resulting replacement for
$\|g\|^2\binom pr K^r/r!$ in (5), with $g=R_D f$, is
$$
 \sum_{|u|=p}\|g_u\|^2 [z^r]\prod_i(1+B_i z)^{u_i}/r!.
$$
Indeed, a path selects $r$ distinct slots in order. Each subset
is counted $r!$ times before dividing by $(r!)^2$. This gives (5)
when all $B_i=K>0$. If all tilts vanish only $r=0$ contributes.

## Replay and remaining gap

Run the [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/trace_tilt.py)
with Python 3 from the repository root, together with the earlier
[uniform](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
and [angular](../research/conjecture-K/code/uniform-chaos-codex-a6e3/damped.py)
certificates. It uses exact fractions, Taylor sums with geometric tails
and a Machin upper bound on $\pi$. The Gaussian identities and the
angular reduction are analytic inputs.

Neither condition controls all diffuse gradient matrices. Indeed
$1=\operatorname{tr}(AG)$ forces $\operatorname{tr}(G^2)\ge1/\operatorname{tr}(A^2)$.
A second limitation is the price of repeated traces in (2). The cap
removes this price in (1) and (6), but (6) requires large individual
blocks for the angular estimate. Can one group small eigenspaces of
the gradient matrix while controlling both the loss in weighted
gradient energy and the new partial traces?
