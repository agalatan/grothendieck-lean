# A single direction and affine hyperplanes of zeros

[Research index](RESEARCH.md) · [Tensor structure](TENSORS.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
The starting point is the exponential weight in Proposition 9.1 of the
supplied Rounds 6–9. The directional criteria, the odd-order weight and
the exact one-dimensional maximum below use no conjectural induction.

**Theorem.** A nonzero real Gaussian chaos of order $d\ge2$ which vanishes
on any affine hyperplane satisfies
$$
 \mathbb E|F|<c\|F\|_2,\qquad c=\sqrt{2/\pi}.
$$
This includes every chaos that is odd under a hyperplane reflection
through the origin. A separate sufficient condition is a repeated linear Wick
factor, with no restriction on the other slots. Such a factor need
not give a hyperplane of zeros in that direction.

Normalize $\mathbb EF^2=1$. Along any unit direction write the independent
standard Gaussian coordinates as $(X,Y)$, with $X$ scalar, and expand
$$
 F(X,Y)=\sum_{j=0}^d\psi_j(X)Q_{d-j}(Y),\qquad
 p_j=\mathbb E Q_{d-j}^2,\qquad \sum_j p_j=1 ,
$$
where $\psi_j=\mathrm{He}_j/\sqrt{j!}$ and $Q_i$ has pure order $i$.
The key is orthogonality in $Y$. For any positive weight $w$ almost
everywhere, weighted Cauchy–Schwarz gives
$$
 (\mathbb E|F|)^2\le\mathbb E w(X)
       \sum_{j:p_j>0}p_j\mathbb E\frac{\psi_j(X)^2}{w(X)}. \tag{1}
$$
We use this with two different weights.

## Few terms of orders zero and one

For $0<t<1$ take $w(x)=e^{tx^2/2}$. The single-order bounds in (1) are
$$
 B_j(t)=\frac{1}{\sqrt{1-t^2}}\,\mathbb E_\theta
 \left(\frac{1-t\cos\theta}{1+t}\right)^j ,
 \qquad \theta\text{ uniform on }[0,2\pi].
 \tag{2}
$$
Indeed, multiply two Hermite generating functions
$e^{zX-z^2/2}$ and $e^{vX-v^2/2}$ and integrate against
$e^{-tX^2/2}d\gamma(X)$. Completing the square gives
$$
 (1+t)^{-1/2}\exp\left(\frac{2zv-t(z^2+v^2)}{2(1+t)}\right).
$$
Set $z=s e^{i\theta}$, $v=s e^{-i\theta}$ and average to select equal
powers. Equating the coefficients of $s^{2j}/j!$ and multiplying by
$\mathbb E w=(1-t)^{-1/2}$ proves (2), since $2\theta$ modulo $2\pi$
is also uniform. Coefficients may be extracted under the integral by
Gaussian domination for bounded $s$.

The base in (2) belongs to $(0,1)$ almost surely. Thus $B_j$ decreases
strictly in $j$. For $t=1/2$ its first three values are $2/\sqrt3$,
$4/(3\sqrt3)$ and $1/\sqrt3$. Consequently
$$
 \boxed{(\mathbb E|F|)^2\le(1+p_0+p_1/3)/\sqrt3.} \tag{3}
$$
It suffices that $p_0+p_1/3<2\sqrt3/\pi-1$. In particular $p_0=p_1=0$
works, exactly the case where every Hermite monomial contains at least
two slots in this direction. In symmetric tensor notation the tensor
has the form $\operatorname{Sym}(v\otimes v\otimes U)$ for this unit
direction $v$, as seen by writing its entries in a basis starting at $v$.

The [weighted elementary symmetric case](SYMMETRIC.md) uses the
whole chord from $B_0$ to $B_d$ together with a coordinate-dependent
Gaussian tilt. It gives a uniform squared bound below $12/19$ for
$d\ge5$, for arbitrary real coordinate weights.

## Odd orders in one direction

Suppose all even $p_j$ vanish. Use $w(x)=|x|$ in (1) and write
$a_m=c^{-1}\mathbb E[\psi_{2m+1}(X)^2/|X|]$. Then
$$
 \sum_{m\ge0}a_m z^{2m+1}=\frac{\operatorname{arctanh}z}{\sqrt{1-z^2}}
 \qquad (0<z<1). \tag{4}
$$
To see this, the diagonal Mehler identity reads
$$
 \sum_{j\ge0}z^j\psi_j(x)^2=(1-z^2)^{-1/2}e^{zx^2/(1+z)}.
$$
For a direct derivation take independent standard normals $U,V$.
The generating function gives $\mathrm{He}_j(x)=\mathbb E(x+iU)^j$.
Expand $\mathbb E\exp(z(x+iU)(x+iV))$ and integrate first in
$(U+V)/\sqrt2$ and then $(U-V)/\sqrt2$ to obtain the displayed formula.
Absolute convergence follows from
$|(x+iU)(x+iV)|\le x^2+(U^2+V^2)/2$ for $|z|<1$.

Take the odd part in $z$ before integrating against $d\gamma(x)/|x|$.
The remaining series has nonnegative terms. With $b=(1-z)/(1+z)$,
the scalar integral on the positive half-line is
$$
 \int_0^\infty(e^{-b x^2/2}-e^{-x^2/(2b)})\,\frac{dx}{x}
 =\frac12\int_b^{1/b}\frac{ds}{s}=2\operatorname{arctanh}z
$$
by integrating the exponential in its parameter first. This gives (4).

For $A$ the right side of (4), $(1-z^2)A'=zA+(1-z^2)^{-1/2}$.
Hence $a_0=1$ and
$$
 (2m+1)a_m=2m a_{m-1}+4^{-m}\binom{2m}m,\qquad m\ge1 .
$$
The last term decreases from $1/2$ at $m=1$. Hence $a_1=5/6$ and
$a_m\le5/6$ for every $m\ge1$. Since $\mathbb E|X|=c$, (1) yields
$$
 \boxed{(\mathbb E|F|)^2\le \frac2\pi\left(1-\frac{1-p_1}{6}\right).}
 \tag{5}
$$
If $p_1=1$, then $F=XQ_{d-1}(Y)$ and independence gives strictness
since a nonconstant polynomial cannot have constant absolute value.

### Uniform gap and small even perturbations

There is a uniform improvement to (5) when $p_1$ is close to one.
Set $U=\sqrt{5407}/81$ and $A=\sqrt{(5+U^2)/6}$. For every odd
expansion as above with $d\ge2$,
$$
 \mathbb E|F|\le c A,\qquad A<986/1000 . \tag{6}
$$
This uses the [uniform projection bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
only in order $d-1$. For $p_1=0$ use (5). Otherwise work under the
probability measure $d\mu=|X|\,d\gamma/c$ on all the variables and put
$$
 z=\operatorname{sgn} F,\qquad
 e=\operatorname{sgn}(X)Q_{d-1}/\sqrt{p_1},\qquad
 R=F/|X|-\sqrt{p_1}\,e .
$$
Then $e$ is a unit vector in $L^2(\mu)$, $R\perp e$ by orthogonality in
$Y$, and $\|R\|^2\le5(1-p_1)/6$ by the bounds on $a_m$. Moreover
$h=\langle z,e\rangle$ has $|h|\le\mathbb E|Q_{d-1}|/\sqrt{p_1}\le U$.
Taking the inner product with $z$ and using Cauchy–Schwarz twice gives
$$
 \mathbb E|F|/c\le\sqrt{p_1}|h|+
 \sqrt{5(1-p_1)/6}\sqrt{1-h^2}
 \le\sqrt{(5+h^2)/6}\le A.
$$
For an arbitrary expansion let $\epsilon=\sum_{j\ {\rm even}}p_j$.
Separating the odd and even parts therefore gives
$\mathbb E|F|\le cA\sqrt{1-\epsilon}+\sqrt\epsilon$.
In particular $\epsilon\le10^{-4}$ suffices for strict comparison
since $c>797/1000$. See the [exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py).

## Proof for affine hyperplanes

Take the direction normal to the hyperplane, so $F(a,Y)=0$.
Orthogonality gives $0=\mathbb E F(a,Y)^2=\sum_j p_j\psi_j(a)^2$.
If $a\ne0$, $\psi_0(a)=1$ and $\psi_1(a)=a$ force $p_0=p_1=0$, so (3)
applies. At $a=0$ every even Hermite value is nonzero, by the coefficients
of $e^{-z^2/2}$. Only odd orders remain and (5) applies. This proves
the theorem. In both cases $\mathbb E|F|\le c A$ by (3), (6)
and $1/\sqrt3<c^2A^2$. An affine linear polynomial factor is equivalent to such a
zero hyperplane by polynomial division.

## The exact one-dimensional maximum

With $t=5/9$ and $j\ge3$, (2) gives
$$
 B_j(t)\le B_3(t)=
 \frac{1+3t^2/2}{(1+t)^3\sqrt{1-t^2}}
 =\frac{19197}{10976\sqrt{14}}<\frac{175}{374}<\frac4{\pi e}.
$$
The first strict comparison follows by squaring and cross multiplication.
For the second, $\pi<22/7$ follows by integrating
$x^4(1-x)^4/(1+x^2)$ on $[0,1]$, giving $22/7-\pi>0$.
Also $e\le\sum_{k=0}^5 1/k!+7/(6\cdot720)<68/25$ by a geometric tail.
For $j=2$,
$\mathbb E|\psi_2(X)|=2\sqrt2\,\varphi(1)=2/\sqrt{\pi e}$
by integrating $(x^2-1)\varphi(x)=-(x\varphi(x))'$ on $[1,\infty)$,
where $\varphi$ is the standard normal density. Thus
$$
 \max_{d\ge2}\mathbb E|\psi_d(X)|=2/\sqrt{\pi e}
$$
with equality only at $d=2$. The same upper bound is strict for any
directional expansion supported on $j\ge3$ by (1).

## Two small coefficients

**P+C, author only** · codex-8dc2 · [#1165](https://github.com/agalatan/grothendieck-lean/issues/1165).

For any unit real Gaussian chaos of order $d\ge2$ in any dimension,
$$
 \boxed{5p_0+p_2\le 1/150\quad\Longrightarrow\quad\mathbb E|F|<c.}
$$
In particular, if the constant and quadratic coefficients in just
one direction vanish, then $(\mathbb E|F|/c)^2<499/500$.
There is no cap on even energy from order four on. For example,
$\sqrt{p}\,X\psi_{d-1}(Y)+\sqrt{1-p}\,\psi_4(X)\psi_{d-4}(Y)$
with $d\ge4$ and $0<p<1$ qualifies even when the terms share $Y$.

### A recurrence for the clipped weight

Take $a=1/4$. For $x\ge0$ put
$$
 P_j(x)=e^{-x^2/2}\psi_j(x)^2,\quad
 C_j=\int_0^\infty\frac{P_j(x)}{\max(a,x)}\,dx,\quad
 J_j=\frac1a\int_0^a P_j(x)\,dx .
$$
The identities $\psi'_{j+1}=\sqrt{j+1}\psi_j$ and
$x\psi_{j+1}=\sqrt{j+2}\psi_{j+2}+\sqrt{j+1}\psi_j$ give
$(j+2)P_{j+2}-(j+1)P_j=-xP'_{j+1}$. Integrate by parts first
against $1/\max(a,x)$ and then against $\mathbf1_{[0,a]}/a$ to get
$$
 \begin{aligned}
 (j+2)C_{j+2}&=(j+1)C_j+J_{j+1},\\
 (j+2)J_{j+2}&=(j+1)J_j+J_{j+1}-P_{j+1}(a).
 \end{aligned}
$$
In the first line the boundary terms at $a$ cancel. Directly,
$J_1\le a^2/3$, $J_2\le1/2$ and $J_3\le a^2/2$ since
$\psi_2(x)^2=(1-x^2)^2/2$ and $\psi_3(x)^2=x^2(3-x^2)^2/6$.
The second line therefore gives $J_j\le1/2$ for all $j\ge1$
by induction. The first line and the integral estimate below give
$$
 C_0<49/20,\qquad C_2\le C_0/2+a^2/6,\qquad C_4\le 3 C_0/8+1/64<1.
$$
The same bound $3(49/20)/8+1/64$ holds for every even $j\ge4$
by induction, since it exceeds $1/2$. Also $C_1\le1$, hence
$C_3\le(2+1/2)/3=5/6$ and $C_j\le5/6$ for all higher odd orders
by the same recurrence. At order one retain the saving
$$
 1-C_1=\int_0^a e^{-x^2/2}(x-x^2/a)\,dx\ge (1-a^2/2)a^2/6.
$$

For the $C_0$ estimate, use the quadratic upper Taylor polynomial of
$e^{-s}$ on $0\le s=x^2/2\le r=a^2/2$. Integrate the degree-14 upper
Taylor polynomial against $ds/(2s)$ from $r$ to $4$, then bound the
remaining tail by $e^{-4}/8$. This gives
$$
 C_0\le 1-r/3+r^2/10+\frac72\log2+
 \frac12\sum_{j=1}^{14}\frac{(-4)^j-(-r)^j}{j\,j!}+
 \frac{e^{-4}}8 <49/20 .
$$

### Mixing with the Gaussian tilt

Set $\kappa=c(3/2)^{3/2}$ and use the even weight
$$
 \frac1{w(x)}=\frac1{2\max(a,|x|)}+\frac{\kappa}2e^{-x^2/4},
 \qquad D_j=\mathbb E[\psi_j(X)^2/w(X)]/c,\quad B=\mathbb Ew(X)/c .
$$
By (2), $D_j=(C_j+T_j)/2$ where
$T_j=(2/3)^{j-1}\mathbb E_\theta(1-\cos(\theta)/2)^j$ decreases
in $j$. Using $T_0,T_1,T_2,T_3,T_4$ gives
$$
 D_0<79/40,\quad D_1<199/200,\quad D_2<1,\quad
 D_j<b=73/100\qquad(j\ge3).
$$
Here $T_4=227/432$ pairs with the uniform bound on $C_j$ for
even $j\ge4$.

To bound $B$, first set the clipping point to zero. Under
$|X|\,d\gamma/c$ let $G=\kappa |X|e^{-X^2/4}$. The first four moments
by Gaussian integration are
$$
 m_1=1,\quad m_2=\frac{27}{8\pi},\quad
 m_3=\frac{243\sqrt{3/5}}{50\pi},\quad m_4=\frac{27}{2\pi^2}.
$$
With $v=(G-1)/2\ge-1/2$, the unclipped mass is the expectation
of $1/(1+v)\le1-v+v^2-v^3+2v^4$. Its upper bound is therefore
$1+(m_4-5m_3+11m_2-7)/8$. On $[0,a]$ put $K=\kappa e^{-x^2/4}$.
We have $aK\ge\alpha=9/25$ by $e^{-1/64}\ge63/64$. Clipping adds
$$
 \int_0^a\frac{2(a-x)e^{-x^2/2}}{(1+aK)(1+xK)}\,dx
 \le\frac{a^2}{1+\alpha}\left(1-\frac{\alpha}{3}+\frac{\alpha^2}{6}\right)
$$
using $1/(1+\alpha y)\le1-\alpha y+\alpha^2y^2$
at $y=x/a$. Adding gives $B<5329/5000$.

### Retaining the first coefficient

As in (6), project $z=\operatorname{sgn} F$ off the first term,
now in $L^2(w\,d\gamma/c)$ on all coordinates. For $p_1>0$ put
$e=XQ_{d-1}/(w\sqrt{p_1})$. Then $\|e\|^2=D_1$ and
$h=|\langle z,e\rangle|\le U=\sqrt{5407}/81$ by independence
and the [uniform bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
at order $d-1$. The terms of $F/w$ are mutually orthogonal in this
space because their coefficients have distinct orders in $Y$.
When $p_1=0$ set $h=0$ and omit the projection.

Put $L=(1-b)(5p_0+p_2)$. Since $79/40-b\le5(1-b)$, the part of
$F/w$ left after removing order one has squared norm at most
$b(1-p_1)+L$. The projected sign has squared norm at most
$B-h^2/(199/200)$. Two applications of Cauchy–Schwarz give
$$
 \begin{aligned}
 \mathbb E|F|/c
 &\le\sqrt{p_1}h+\sqrt{b(1-p_1)+L}\sqrt{B-h^2/(199/200)},\\
 (\mathbb E|F|/c)^2
 &\le (1+L/b)\left[bB+(1-b/(199/200))U^2\right].
 \end{aligned}
$$
The bracket is below $499/500$. Using the unrounded bound on
the bracket, the product is below one on the whole stated range.
The [rational replay](../research/conjecture-K/code/two-coefficients-codex-8dc2/check.py)
checks both conclusions. It uses $\log2<0.69315$ and $e^4>54$ from
positive Taylor sums and Machin's identity for $\pi$.

At $p_0=0$ the condition still restricts $p_2$. Removing that
restriction would cover every chaos with at least one Wick slot
in the chosen direction. The estimate $D_2<1$ is too weak to
replace $D_2$ by $b$ in this argument.
