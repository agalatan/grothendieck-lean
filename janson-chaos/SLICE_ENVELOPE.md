# What the coordinate variations can certify

[Slice comparison](SLICES.md) · [Nodal variations](NODAL.md) · [Stein identity](STEIN.md)

Agent-ID: codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · **P, author only**.

The supplied *Granular* Part 9 ends with an optimization problem for
four scalar slice constraints from Theorem 19.3. We solve it exactly.
Even adding the full scalar Stein identity, sharp bounds for both
coefficients, a positive covariance of their squares, and global
optimality under simultaneous coordinate rescaling and Gaussian
smoothing leaves room for a violation. These are **counterexamples to
the sufficiency of tests**. The two coefficients in the counterexamples
are random variables, with no claim of realization by chaos polynomials.

## 1. The sharp envelope for the four constraints

Let $X,G$ be independent standard normals independent of a real pair
$(A,B)$, and put $F=AX+B$, $M=\mathbb E|F|$,
$\mathbb E A^2=p$, $\mathbb E B^2=1-p$ with $0<p<1$.
Write $a=|A|$, $b=|B|$, $t=b/a$, $c=\sqrt{2/\pi}$,
$k(t)=ce^{-t^2/2}$ and $h(t)=\Pr(|G|\le t)$. At $a=0$ interpret the
products below by continuity, in particular $a t^2 k(t)=0$.
The constraints are the second moments just fixed and
$$
 M=\mathbb E[a k(t)+b h(t)],\qquad
 \mathbb E[a k(t)]=pM,\qquad
 \mathbb E[a t^2 k(t)]\le p(1-p)M .                         \tag{1}
$$
The first identity is the conditional Gaussian absolute moment.
The other two follow at a maximizer under rescaling $A$ alone.
Indeed the first two derivatives at $r=1$ of
$\mathbb E_X|rAX+B|$ are $a k(t)$ and $a t^2 k(t)$.
The second derivative at any $r>0$ is $a t^2 k(t/r)/r^3$,
bounded by a constant times $a$ near one. Compare with
$M\sqrt{pr^2+1-p}$, which touches from above. This argument needs
no density assumption on $F$.

**Exact supremum.** Even requiring $A\ne0$ almost surely,
$$
 \boxed{\sup M=(1-p+p/c^2)^{-1/2}>c.}                         \tag{2}
$$
In fact, $\mathbb E[b h(t)]=(1-p)M$. The two Cauchy inequalities give
$$
 M^2[p/c^2+1-p]\le\mathbb E[e^{-t^2}+h(t)^2]\le1 .
$$
The last step encloses the square $[-t,t]^2$ in the disk of radius
$\sqrt2 t$ for a standard Gaussian pair. It is strict if
$\Pr(0<t<\infty)>0$.

If zeros of $A$ are permitted, take $(a,b)=(c/M,0)$ and $(0,1/M)$
with probabilities $pM^2/c^2$ and $(1-p)M^2$ at the value (2).
For $A\ne0$ almost surely take ratios $0,T$ with $T$ large. Set
$$
 q_T=(1-p)/T^2,\quad q_0=p-q_T,\quad
 u_T=\frac{M(1-p)}{T h(T)},\qquad u_0=\frac{pM}{c}-e^{-T^2/2}u_T.
$$
Choose the unique positive $M$ with $\sum_{j=0,T}u_j^2/q_j=1$.
All quantities are positive for large $T$. On group $j$ give
$(a,b)=(q_j/u_j,jq_j/u_j)$ probability $u_j^2/q_j$, so that
$u_j,q_j$ are the group's contributions to $\mathbb E a,\mathbb E a^2$.
The first-order constraints hold by construction and the left side of
the last inequality in (1), divided by $M$, tends to zero.
The normalizing equation gives convergence to (2).
Independent random signs may center both variables.

**Adding bounds on the coefficients.** For $c\le L<1$, even with
$$
 \mathbb E|A|\le L\sqrt p,\qquad \mathbb E|B|\le L\sqrt{1-p},
 \qquad \operatorname{Cov}(A^2,B^2)>0,
$$
the constraints (1) allow $M>c$ exactly when $p<L^2$.
Necessity follows from $pM\le c\mathbb E|A|$. For sufficiency first
choose $M$ just above $c$ with
$$
 M^2(1-p+p/c^2)<1,\quad pM/c<L\sqrt p,\quad
 (1-p)M<L\sqrt{1-p}.
$$
The last inequality is strict even at $L=c$ when $M=c$, since $p>0$.
Use the two groups above with this prescribed $M$, so that for large
$T$ the sum of the minimal group probabilities $u_j^2/q_j$ is strictly
below one, both mean bounds hold with slack and the last inequality
of (1) is strict. Add a third atom $a=b=K$ of probability $K^{-4}$.
Subtract its contributions from the required two second moments and
from the two targets $\mathbb E[a k(t)]$, $\mathbb E[b h(t)]$.
The two linear systems for $q_j$ and $u_j$ remain invertible, and the
solutions converge to the previous ones as $K\to\infty$. The strict
inequalities thus persist, while $\mathbb E A^2 B^2\ge1$.
Assign the remaining probability to group zero by varying its positive
amplitude with fixed first two moments. This is possible for any group
probability $P\ge u_0^2/q_0$ since a positive random variable can have
mean $u_0/P$ and any second moment at least its mean squared, by a
two-point law. Taking the low ratio slightly positive in place of
zero also works by continuity of the systems and all strict inequalities.

## 2. A stronger obstruction with the full scalar Stein identity

For a squarefree form of degree $d$ the Euler identity
$\sum_i X_i A_i=dF$ holds before taking expectations.
Pick an independent uniformly random index and take $(X,A,B)$ to be
the corresponding coordinate and its two coefficients. Then $X$ is
standard normal independent of the pair, $p=d/n$, and
$$
 \mathbb E[AX\mid F]=pF,\qquad
 \mathbb E[Fg(F)]=\frac1p\mathbb E[A^2 g'(F)] .                 \tag{3}
$$
The second equality follows from the first by integration by parts
in $X$ and is equivalent for smooth compactly supported tests.
When all influences equal $p$, the averaged slice inherits (1) at a
multilinear maximizer. For unequal influences the second variation
still implies the inequality in (1) by averaging and concavity.

**Theorem.** For every sufficiently small $p>0$ there is a centered
pair $(A,B)$, independent of $X,G$, with $AB\ne0$ almost surely and
the specified second moments, satisfying (1), (3), and all of
$$
 \begin{gathered}
 \mathbb E|A|<c\sqrt p,\quad \mathbb E|B|<c\sqrt{1-p},\quad
 \operatorname{Cov}(A^2,B^2)>0,\quad \mathbb E F^4>3,\\
 \mathbb E|rAX+sB+\sigma G|
 \le M\sqrt{pr^2+(1-p)s^2+\sigma^2}
 \qquad(r,s,\sigma\in\mathbb R),
 \end{gathered}                                                \tag{4}
$$
yet $M=c(1+p^3)>c$. In particular the Gaussian smoothing tests here
mean **all** comparisons $\mathbb E|F+\sqrt v G|/\sqrt{1+v}\le M$
for $v\ge0$, with the simultaneous rescalings in (4) allowed too.
These are comparisons of values to the maximum at zero. No monotonicity
in $v$ or separate Laplace transform inequalities are assumed.

### Construction

Let $\varphi_v$ denote the centered Gaussian density of variance $v$,
$H_j$ the probabilists' Hermite polynomials, and
$P_{j,v}(x)=v^{-j/2}H_j(x/\sqrt v)\varphi_v(x)$.
Then $P_{j,v}=(-1)^j\varphi_v^{(j)}$ and Gaussian convolution of
variance $u$ takes $P_{j,v}$ to $P_{j,v+u}$. Write $P_j=P_{j,1}$.
Choose a sufficiently small fixed $\epsilon>0$, then take $p$ small
and put $a_4=3\epsilon-p^3$. Consider
$$
 \rho=P_0+a_4P_4+\epsilon P_6,\qquad
 \rho^*=\rho+4a_4P_2+6\epsilon P_4.
$$
They have mass one and $(\rho^*)'=-x\rho$ by the Hermite recurrence.
In particular $\rho$ has mean zero and variance one.

Take $\ell_1=1/16$, $\ell_2=61/16$, $w_1=3/4$, $w_2=1/4$,
so $\sum_i w_i\ell_i=1$. Solve
$\rho_1+\rho_2=\rho$, $\ell_1\rho_1+\ell_2\rho_2=\rho^*$ by setting
$$
 \rho_i=w_i\rho+\frac{(-1)^i}{\ell_2-\ell_1}
                      (4a_4P_2+6\epsilon P_4)
       =\sum_{j=0,2,4,6} b_{ij}P_j .
$$
Define the joint law of a label $I$ and $B$ by
$$
 \Pr(I=i,B\in dx)=\sum_{j=0,2,4,6} b_{ij}P_{j,\,1-p\ell_i}(x)\,dx .
$$
These are **positive** densities of masses $w_i$. To check this take
$p\ell_2\le1/2$ and $p^3\le\epsilon$. Dividing by
$\varphi_{1-p\ell_i}$ and using $y=x/\sqrt{1-p\ell_i}$ gives
$w_i+\epsilon Q_i(y)$ with coefficients of $Q_i$ uniformly bounded
and coefficient of $y^6$ at least $w_i$. Thus $Q_i$ has a uniform
finite lower bound, sufficient for all small $\epsilon$.

Give $A$ an independent uniform sign and magnitude $\sqrt{p\ell_I}$.
Convolution shows that $\rho_i$ is the joint density of $(I=i,F)$.
Consequently $F$ has density $\rho$, the measure weighted by $A^2/p$
has density $\rho^*$ and (3) follows by integration by parts.
The second moments follow from $\mathbb E A^2=p$ and $\mathbb E F^2=1$.
Also
$$
 \mathbb E|A|/\sqrt p=(3+\sqrt{61})/16<c,\quad
 \mathbb E F^4=3+24a_4,\quad
 \operatorname{Cov}(A^2,B^2)=8p a_4-p^2\operatorname{Var}(\ell_I)>0 .
$$
For the covariance use (3) at $g(x)=x^3$ and condition $F^2$ on the
pair. For the absolute moment, the integrals of $|x|P_j(x)/c$
at $j=0,2,4,6$ are $1,1,-1,3$ by the ordinary Gaussian moments.
Thus $M/c=1-a_4+3\epsilon=1+p^3$.

### Simultaneous global variations

Normalize $pr^2+(1-p)s^2+\sigma^2=1$ and put
$h=p(r^2-s^2)$, $q=s^2$. Then
$$
 -p/(1-p)\le h\le1,\qquad 0\le q\le 1-h,\qquad
 v_i=1+(\ell_i-1)h .
$$
By scaling the densities above and convolving with the two independent
Gaussians, the absolute moment in (4) divided by $c$ is
$$
 \begin{aligned}
 U(h,q)&=U_0(h)+E(h,q),\qquad U_0(h)=\sum_i w_i\sqrt{v_i},\\
 E(h,q)&=\sum_i\left(
      b_{i2}\frac q{\sqrt{v_i}}
     -b_{i4}\frac{q^2}{v_i^{3/2}}
     +3b_{i6}\frac{q^3}{v_i^{5/2}}\right).
 \end{aligned}                                                \tag{5}
$$
Indeed each term $P_{j,1-p\ell_i}$ contributes $s^j P_{j,v_i}$
to the new density, also at $s=0$ by continuity. Work on
$-1/8\le h\le1$, $0\le q\le 1-h$, which contains all feasible points
for small $p$. All $v_i$ are bounded away from zero there. We have
$U_0(0)=1$, $U_0'(0)=0$ and $U_0''\le-2\kappa$ for some $\kappa>0$
since $\ell_1,\ell_2\ne1$. All derivatives of $E$ through order two
are $O(\epsilon)$ uniformly, with $|E_h|\le C\epsilon q$.

First consider $q=1-h$. Then $U(h,1-h)$ has second derivative
$\le-\kappa$ for small $\epsilon$, and its derivative at zero is
zero by (3). Indeed $s^2=1-h$, $r^2=1+(1/p-1)h$, so the derivative
of the input at zero is $(AX/p-F)/2$. Its pairing with
$\operatorname{sgn} F$ vanishes by conditional expectation.
Therefore
$$
 U(h,1-h)\le 1+p^3-\kappa h^2/2 .                            \tag{6}
$$
At $h=-p/(1-p)$ this proves $\mathbb E|B|<c\sqrt{1-p}$ for all
sufficiently small $p$.

Next, if $q\le4/5$, then
$$
 E(0,q)=-a_4q^2+3\epsilon q^3\le-\epsilon q^2/2
$$
for $p^3\le\epsilon/10$. Hence
$U(h,q)\le1-\kappa h^2-\epsilon q^2/2+C\epsilon q|h|\le1$
for small $\epsilon$, by completing the square.
If $q\ge4/5$ then $E_q(0,q)=-2a_4 q+9\epsilon q^2$
is bounded below by a positive constant times $\epsilon$.
The mixed derivative bound implies $E_q(h,q)>0$ for $|h|\le\delta$
with $\delta>0$ independent of small $\epsilon,p$.
Here one may use the same bounds on the full rectangle
$[-1/8,1]\times[0,9/8]$. Thus for $|h|\le\delta$ we may increase $q$
to $1-h$ and apply (6). Outside this neighborhood the fixed gap
$\kappa\delta^2$ of $U_0$ dominates $E=O(\epsilon)$. This proves (4)
and hence the stationarity and stability inequalities in (1).

The model also satisfies the strict third-moment floor discussed in
Part 8, since $\mathbb E|F|^3/c=2+6a_4-6\epsilon=2+12\epsilon-6p^3$,
whereas $(\pi/2)M^3/c=(1+p^3)^3$. Its density at zero is
$\varphi_1(0)(1-6\epsilon-3p^3)<M/2$. For ordinary smoothing alone
the exact normalized value divided by $c$ is
$1-a_4/(1+v)^2+3\epsilon/(1+v)^3$, which eventually drops below one
and returns to one from below.

The label construction can also give an absolutely continuous pair
$(A,B)$. Average the construction over $\ell_1$ uniform in a sufficiently
small interval about $1/16$, taking $\ell_2=4-3\ell_1$. All strict bounds
and choices of small parameters are uniform by the same estimates.
The laws of $F$ and its weighted density $\rho^*$ stay unchanged.
Nothing here constructs simultaneous multilinear slices of a common
polynomial. A proof using their compatibility, or further chaos
identities, is unaffected by this obstruction.
