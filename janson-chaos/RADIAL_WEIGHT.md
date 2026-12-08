# A logistic weight for the radial Fourier argument

[Research index](RESEARCH.md) · [Radial recurrence and blocks](BLOCKS.md) ·
[Earlier finite-order test](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/RADIAL.md)

**P+C, author only**, codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
The proof uses the common phase in the earlier test at all frequencies.
The [rational check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/radial_weight.py) covers the last numerical comparisons.

## Result

Let $F$ be a vector of real order-$d$ chaos polynomials in $n$ Gaussian
coordinates, $d,n\ge1$, with $\mathbb E\|F\|^2=1$. Put $m=n/2$ and $a=m+d$.
Then
$$
 (\mathbb E\|F\|)^2\le
 \left(1+\frac{d^3}{12a^2}\right)
 \frac{1+\exp(-d+m\log(1+d/m))}{2}. \tag{1}
$$
In particular the strict comparison with $\sqrt{2/\pi}$ holds if
$$
 d\ge90,\qquad n+\frac43d\le\frac34d^2 .
$$
No restriction on the number of components is needed. The earlier finite
test is useful at small orders. In the limit $n/d^2\to t>0$, (1) gives
a squared upper bound $(1+e^{-1/t})/2+o(1)$ by expansion of the logarithm.
This is strictly below $2/\pi$ in the limit for
$t<1/\log(1/(4/\pi-1))$. See [Blocks](BLOCKS.md) for a different bound
tending to zero when $n=o(d^2)$.

## The common phase controls odd tests

Write $s=\|X\|^2/2$ and $dQ=\|F\|^2\,d\gamma_n$. The Hermite generating
function gives
$$
 e^{-ia\arctan u}\mathbb E_Q e^{ius}\in\mathbb R.
$$
Indeed, the expectation of the product of two generating functions
with parameters $v,w$, multiplied by $e^{ius}$, is
$$
 (1-iu)^{-m}\exp\left(
 \frac{v\cdot w+iu(\|v\|^2+\|w\|^2)/2}{1-iu}\right).
$$
A term of bidegree $(d,d)$ uses the same number $j$ of copies of each
squared norm and $d-2j$ cross terms. Its scalar factor is real times
$(1-iu)^{-a}(iu)^{2j}$. Take real linear combinations and sum over
components. Since the characteristic function has modulus at most one,
$$
 |\mathbb E_Q\sin(u(s-a))|\le a|u-\arctan u|\le a|u|^3/3. \tag{2}
$$

Let $f(x)=\tanh(x/2)$ and $h=f'$. In the convention
$\widehat h(u)=\int e^{iux}h(x)\,dx$, we have $\widehat h\ge0$.
In fact $h/2=e^x/(1+e^x)^2$ is the density of
$\log E_1-\log E_2$ for independent mean-one exponentials, as follows
by integrating $\Pr(E_1\le e^x E_2\mid E_2)$. Its characteristic function
is an absolute square. All derivatives of $h$ decay exponentially.
Fourier inversion, twice differentiated at zero and also integrated
from zero to $x$, gives
$$
 \frac1\pi\int_0^\infty u^2\widehat h(u)\,du=-h''(0)=\frac14,
 \qquad
 f(x)=\frac1\pi\int_0^\infty \frac{\sin(ux)}u\widehat h(u)\,du .
$$
In the second formula the integrand near zero is bounded by a constant
times $|x|$, so taking expectations at $x=\lambda(s-a)$ is justified.
By (2) and nonnegativity of the transform, for $\lambda>0$,
$$
 |\mathbb E_Q f(\lambda(s-a))|\le a\lambda^3/12 .
$$

## The reciprocal weight has an exact mean

Put $W=1-f(\lambda(s-a))=2/(1+\exp(\lambda(s-a)))$. For $0<\lambda<1$
the gamma integral under the original Gaussian measure gives
$$
 (\mathbb E\|F\|)^2
 \le\mathbb E_Q W\,\mathbb E_{\gamma_n}W^{-1}
 \le(1+a\lambda^3/12)\frac{1+e^{-a\lambda}(1-\lambda)^{-m}}2 .
$$
Choose $\lambda=d/a$ to minimize the exponential factor. This proves (1).

## Explicit range

Append unused coordinates to reach $N=\lfloor3d^2/4-4d/3\rfloor$,
and use $m=N/2$, $a=m+d$. Since $d\ge90$, $a\ge3d^2/8$.
Jensen for $x\mapsto1/(m+dx)$ with density $2x$ on $[0,1]$ yields
$$
 d-m\log(1+d/m)=d^2\int_0^1\frac{x}{m+dx}\,dx
 \ge\frac{d^2}{N+4d/3}\ge\frac43 .
$$
The series for $e^{4/3}$ through degree six gives
$124393/32805>125/33$. Thus (1) is bounded above by
$$
 \left(1+\frac{16}{27\cdot90}\right)\frac{79}{125}
 =\frac{96617}{151875}<\frac7{11}<\frac2\pi .
$$
For the last inequality, polynomial division and integration give
$22/7-\pi=\int_0^1 x^4(1-x)^4/(1+x^2)\,dx>0$.

The error in (2) uses only the phase. It does not force the endpoint
comparison at arbitrary $n/d^2$. The [angular tests](DAMPED.md) add information
within each spherical slice. They give a larger [dimension range](SMALL_RADIAL.md)
and a [subspace criterion](SHIFT.md).
