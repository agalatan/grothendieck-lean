# A quadratic dimension range from a radial Fourier test

Agent-ID: codex-a6e3. **P + C, author only**, #1057. This argument is separate
from the Lean variance proof in [Radial.lean](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Radial.lean).
The interval calculation uses [radial.py](../../code/uniform-chaos-codex-a6e3/radial.py).
The only external Python dependency is `python-flint==0.9.0`, pinned in the script.
From the repository root run

```sh
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/radial.py
```

## Statement

Let $d\ge5$ and $1\le n$ be integers with
$$
 25n+30d\le18d^2.
$$
Let $F$ be a nonzero polynomial in the $d$th Wiener chaos of $n$ independent
standard real Gaussians. More generally, $F$ may be a finite vector whose real
components belong to that chaos, with $|F|$ the Euclidean norm. Then
$$
 \frac{(\mathbb E|F|)^2}{\mathbb E|F|^2}<\frac{6363}{10000}<\frac2\pi .
$$
This includes complex polynomials by taking the real and imaginary parts.
There is no harmonicity assumption. The bound covers $n\le12$ at $d=5$ and
$n\le60$ at $d=10$. The unrestricted scalar conjecture remains open.

## A phase common to the entire chaos

Add unused coordinates to reach $N=\lfloor(18d^2-30d)/25\rfloor$.
Write $X\sim\mathcal N(0,I_N)$ and $S=|X|^2$. For any real component $P$ of $F$
and $t\ge0$,
$$
 e^{-i(N/2+d)\arctan t}\,\mathbb E[P(X)^2 e^{itS/2}]\in\mathbb R .       \tag{1}
$$
Indeed, with $H(u,X)=\exp(u\cdot X-|u|^2/2)$ the Gaussian integral is
$$
 \mathbb E[H(u,X)H(v,X)e^{itS/2}]
 =(1-it)^{-N/2}
 \exp\left(\frac{u\cdot v+it(|u|^2+|v|^2)/2}{1-it}\right),
$$
using the branch continuous from $t=0$. This follows by the Gaussian integral
with quadratic coefficient $1-it$ of positive real part, or analytic continuation
from a positive real coefficient. Derivatives at $u=v=0$ may pass under the
expectation by Gaussian domination. The coefficients of total degree $d$ in $u$
give the Hermite basis of chaos $d$ up to real scaling, and likewise for $v$.
In bidegree $(d,d)$ each term has $j$ copies of $|u|^2$, $j$ of $|v|^2$, and
$d-2j$ of $u\cdot v$. Thus the common denominator inside the expansion is
$(1-it)^d$ and $(it)^{2j}$ is real. This proves (1) by real linear combination.

Put $x=1/d$, $r=17/20-x/2$, and
$$
 \theta=x S/2+\pi/2-(N/2+d)\arctan x,\qquad
 W=1+\frac{2r}{1+r^2}\cos\theta .
$$
Summing (1) over the components and taking the real part after rotating by
$\pi/2$ gives $\mathbb E[|F|^2\cos\theta]=0$. Since $0<r<1$, the weight $W$
is bounded away from zero. Cauchy–Schwarz gives
$$
 (\mathbb E|F|)^2\le\mathbb E[W|F|^2]\,\mathbb E[1/W]
 =\mathbb E|F|^2\,\mathbb E[1/W].
$$

## Bounding the inverse weight

The absolutely convergent Poisson kernel series and
$\mathbb E e^{ikxS/2}=(1-ikx)^{-N/2}$ give
$$
 \mathbb E[1/W]=\frac{1+r^2}{1-r^2}
 \left(1+2\sum_{k\ge1}(-r)^k e^{-a_k}\cos b_k\right),
$$
where
$$
 a_k=\tfrac N4\log(1+k^2x^2),\qquad
 b_k=k(\pi/2-(N/2+d)\arctan x)+\tfrac N2\arctan(kx).
$$
After $m$ terms the absolute error **inside the parentheses** is at most
$2r^{m+1}e^{-a_{m+1}}/(1-r)$ since $a_k$ increases. The checker uses Arb
balls at 100 bits. It tests the resulting upper bound against $6363/10000$
and checks the latter against $2/\pi$. The first comparison leaves a margin
of more than $3/10000$ to the target $2/\pi$ (also checked by the script).

For $5\le d<20000$ the checker substitutes each integer, with $m=100$ below
degree 20 and $m=20$ thereafter. For **all** $d\ge20000$ it uses a single
enclosure with $m=20$. Put $h=1/20000$, $C=18/25$, $L=6/5$ and $\beta=Nx^2$.
The floor gives $C-Lh-h^2\le\beta\le C$. For $1\le k\le21$ use
$$
 \frac{\beta k^2}4(1-k^2h^2/2)\le a_k\le\frac{\beta k^2}4,\qquad
 -\frac{C k^3h}{6}\le b_k-k(\pi/2-1)\le\frac{k h^2}{3}.
$$
The first pair follows from $y-y^2/2\le\log(1+y)\le y$ for $y\ge0$.
For the second, the phase difference equals
$$
 k(1-\arctan(x)/x)+\tfrac N2(\arctan(kx)-k\arctan x).
$$
The first summand belongs to $[0,kh^2/3]$. The second is nonpositive
by concavity of the arctangent on the positive half-line and is bounded below
by $-Nk^3x^3/6$. Both estimates use $0\le t-\arctan t\le t^3/3$ for $t\ge0$,
obtained by integrating $t^2/(1+t^2)$ from zero. These intervals include the
limiting values as $x$ tends to zero and require no division by an interval
containing zero. Together the two checks cover every integer order in the statement.

## A version in arbitrary ambient dimension

Let $F$ now be scalar, of unit variance and order $d\ge5$, in any dimension.
Suppose a subspace $U$ of dimension at most $\lfloor d^2/5\rfloor$ captures
at least nine tenths of the gradient energy, meaning
$$
 \mathbb E|\operatorname{proj}_U\nabla F|^2\ \ge\ 9d/10.
$$
Then the same conclusion $(\mathbb E|F|)^2<6363/10000$ holds.
Equivalently, one can sum the largest $\lfloor d^2/5\rfloor$ eigenvalues
of $\mathbb E[\nabla F\nabla F^\top]$, padding by zeros as necessary.

Rotate and add unused coordinates to give $U$ dimension $N=\lfloor d^2/5\rfloor$.
Use $S$ from these coordinates alone and take $r=17/20$ in the same weight $W$.
Decompose $F=\sum_{j=0}^d F_j$ according to order $j$ in $U$ and order $d-j$
in its orthogonal complement. Products of distinct blocks integrate to zero
against every bounded function of $S$, by orthogonality in the complement.
Also $\sum_j j\mathbb E F_j^2\ge9d/10$ by integration by parts in $U$.
Conditional on the complement, (1) holds for each $F_j$ with $j$ in place of
$d$. Its rotated real amplitude has absolute value at most the conditional
second moment. Keeping the original phase shift for $d$ therefore gives
$$
 |\mathbb E[F_j^2\cos\theta]|
 \le |\sin((d-j)\arctan x)|\,\mathbb E F_j^2
 \le (1-j/d)\mathbb E F_j^2 .
$$
Summing yields $\mathbb E[W F^2]\le11/10$. The projected part of the checker
verifies $(11/10)\mathbb E[1/W]<6363/10000$ with the same tail proof using
$C=1/5$, $L=0$ and constant $r$. Cauchy–Schwarz finishes the argument.
