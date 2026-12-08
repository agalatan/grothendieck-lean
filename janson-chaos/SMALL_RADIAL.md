# Quadratic dimension starting at order five

[Research index](RESEARCH.md) · [Large orders](DAMPED.md) · [Interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/small_radial.py)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.

Let $F$ be any nonzero real element of Gaussian chaos $d$ on $\mathbb R^n$.
The [uniform projection bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
combined with the finite calculation here for $5\le d\le53$ and the
[damped weight](DAMPED.md) for $d\ge54$ gives the strict inequality
$$
 \mathbb E|F|<\sqrt{2/\pi}\,\|F\|_2
 \quad\text{if}\quad
 \begin{cases}
 n\le 6d^2/5 & (d\ge5),\quad\text{or}\\
 n\le 3d^2/2 & (d\ge13).
 \end{cases}
$$
In fact the first few orders have the following individual cutoffs.

| Order $d$ | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Maximum dimension covered here | 30 | 46 | 66 | 90 | 116 | 146 | 178 | 214 | 254 |

For $14\le d\le53$ take the least even $n\ge3d^2/2$. Smaller dimensions
follow by adjoining unused Gaussian coordinates, which preserves the chaos
order and both moments. For $d\ge54$ use the fourth row of the large-order
table. That argument also gives larger cutoffs at higher orders.

## Angular coefficients without a derivative estimate

Normalize $\mathbb E F^2=1$. Put $m=n/2$, $R=|X|^2/2$, $\theta=X/|X|$.
The law factors as the unit-rate gamma law $\gamma_m$ and uniform spherical
probability $\sigma$. Write $(a)_j$ for the rising factorial. For a spherical
harmonic $Y$ of degree $\ell$ and spherical norm one, the normalized order
$\ell+2j$ vector in its [radial chain](BLOCKS.md#radial-recurrence) is, up to sign,
$$
 Y(\theta)\left(\frac{\Gamma(m)j!}{\Gamma(m+\ell+j)}\right)^{1/2}
 R^{\ell/2} L_j^{m+\ell-1}(R).
$$
Indeed Laguerre orthogonality with weight $x^{m+\ell-1}e^{-x}$ gives
the norm and orthogonality to all lower radial powers. The polynomial
$R^{\ell/2}Y$ is homogeneous harmonic up to scale, so the other angular
degrees are orthogonal as well. This gives the full basis by the spherical
harmonic decomposition of homogeneous polynomials.

The lift $Y(\theta)$ has squared mass at order $\ell+2j$ equal to
$$
 w_{\ell j}=
 \frac{\Gamma(m+\ell/2)^2}{\Gamma(m)\Gamma(m+\ell)}
 \frac{(\ell/2)_j^2}{j!(m+\ell)_j}.
$$
To compute the inner product, integrate the Laguerre generating function
$(1-t)^{-m-\ell}\exp(-xt/(1-t))$ against $x^{m+\ell/2-1}e^{-x}dx$.
The answer is $\Gamma(m+\ell/2)(1-t)^{-\ell/2}$. Coefficients may be
taken under the integral by exponential domination near $t=0$.
This also gives $w_{00}=1$ with $w_{0j}=0$ for $j>0$.

For $0\le p\le\lfloor d/2\rfloor$ put $\ell=d-2p$ and
$$
 h_p=\sum_{j=0}^{32}w_{\ell j}\frac{M((\ell+2j)/d)}{M(1)},
 \qquad C=\frac{5407}{6561}.
$$
Use the [uniform projection bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md#the-projection-bound)
on the radially constant lift of any spherical $|f|\le1$. Orthogonality
at each Gaussian order and nonnegativity of the multiplier allow us
to discard the entire tail and all other angular degrees. Thus
$\sum_p h_p\|f_{d-2p}\|_{L^2(\sigma)}^2\le C$. Each $h_p$ is positive.
Here $f_\ell$ denotes spherical projection. We use one common multiplier
for the whole angular test.

## One weight for every radial chain

Partition $[0,\infty)$ into finitely many intervals $I_i$ and put
$$
 y_i=\gamma_m(I_i),\qquad
 r_{pi}=\frac{p!}{(m+\ell)_p}
 \int_{I_i} (L_p^{m+\ell-1}(x))^2\,d\gamma_{m+\ell}(x).
$$
These are respectively the ambient probabilities and the probabilities
under the square of a normalized chain vector with radial index $p$.
Write $F_p$ for the entire component of angular order $d-2p$.
For any positive numbers $z_i$, choose $W=z_i$ on $I_i$. At fixed radius,
take $f$ to be the sign of $F$ and use angular Cauchy–Schwarz. Then use
radial Cauchy–Schwarz with $W$ as in [equation (3)](DAMPED.md).
The radial factor is identical within each angular degree, giving
$\mathbb E[W F_p^2]=\|F_p\|_2^2\sum_i z_i r_{pi}$. Since the squared
norms sum to one,
$$
 \boxed{(\mathbb E|F|)^2\le
 C\left(\sum_i y_i/z_i\right)
 \max_p\frac{\sum_i z_i r_{pi}}{h_p}.}
$$
The maximum is over all radial indices, with no restriction on the
multiplicities or the distribution of energy among them.

## Finite certificate

Use all positive boundaries $m+jd/12$ for integers $-96\le j\le192$,
together with zero and infinity. To evaluate the masses, set $a=m+\ell$,
$b=p!(L_p^{a-1})^2/(a)_p$ and $Q(a,x)=\gamma_a([x,\infty))$.
The tail of $b\,d\gamma_a$ is
$$
 Q(a,x)+e^{-x}\frac{x^a}{\Gamma(a)} B(x),\qquad
 (a-x)B+xB'=1-b.
$$
This follows by differentiation and the zero limit at infinity.
Starting with $B_{2p}=0$ and descending through $k=2p,\ldots,1$,
use $B_{k-1}=(a+k)B_k+b_k$ in coefficient notation. The checker verifies
$aB_0=1-b_0$ exactly. The case $p=0$ has $B=0$. All tails start at one
and end at zero. The script uses the upper incomplete gamma recurrence
$Q(a+1,x)=Q(a,x)+e^{-x}x^a/\Gamma(a+1)$.

For positive integers $s_p$ in the script take
$z_i=\sqrt{y_i\sum_p s_p/\sum_p(s_p r_{pi}/h_p)}$ when the two
quantities under the quotient are certified positive. Otherwise use
$z_i=1$ and still include the interval. These integers came from numerical
search for a convex combination of the chain profiles. Only the displayed
upper bound is needed, so the proof requires no optimization guarantee.

From the repository root replay the [uniform certificate](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
and then run

```sh
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/small_radial.py
```

The script uses rational polynomial coefficients and 512-bit Arb balls
with `python-flint==0.9.0`. It checks every chain separately against
$226/355<2/\pi$ at all 49 orders. No quadrature, omitted radial tail or
floating-point decision enters this check. The finite certificate leaves
arbitrarily large $n/d^2$ open.
