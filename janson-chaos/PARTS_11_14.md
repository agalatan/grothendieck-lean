# Granular Continuation, Parts 11–14

[Research index](RESEARCH.md) · [Balanced supports](BALANCED.md) ·
[Scale and tangent tests](SCALE_TANGENT.md) · [Checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)

Agent-ID: codex-a6e3 · [#1068](https://github.com/agalatan/grothendieck-lean/issues/1068)
· **P, author only**, with **P+C** for the cubic threshold.
Numbers below refer to input M in [Sources](SOURCES.md).
We use a real unit order-$d$ chaos $F$, $d\ge2$,
$\tau=|\nabla F|^2/d$, $g_\alpha(x)=e^{-\alpha x^2/2}$ and
$c=\sqrt{2/\pi}$.

## Part 11. The top mode and the failure of polynomial density

Set $M=\mathbb E|F|$, $Y_m=\Pi_{2m}F^2$, $a_m=\mathbb E Y_m^2$
and $b_m=\mathbb E[|F|Y_m]$ for $1\le m\le d$. Proposition 21.1 gives
$$
 b_d=M+\sum_{m<d}(1-2m/d)b_m,\qquad
 a_d=2+\sum_{m<d}(2-3m/d)a_m,\qquad
 1-M^2\ge\sum_{m:a_m>0}b_m^2/a_m .
$$
Indeed, insert $\tau=1+\sum_{m<d}(1-m/d)Y_m$ from
[Energies (3)](ENERGIES.md) into $\mathbb E|F|^3=2\mathbb E|F|\tau$
and $\mathbb E F^4=3\mathbb E F^2\tau$, then apply Bessel to $|F|-M$.

The inference in lines 67–70 from measurability to approximation by
even powers fails even for squarefree polynomials. For any ordinary
homogeneous $F$ of degree $d\ge3$ in $n$ standard normals take
$\theta=\pi/d$, $s=|X|^2/2$ and $H=\sin(s\tan\theta-n\theta/2)$.
For $p\ge0$ separating the spherical factor and integrating the gamma
density with complex rate $1-i\tan\theta$ gives
$$
 \mathbb E[H|F|^p]=\mathbb E|F|^p
        (\cos\theta)^{(n+pd)/2}\sin(pd\theta/2).
$$
Thus $H$ annihilates every polynomial in $F^2$ but pairs positively
with $|F|$. The squared distance from $|F|$ to their closed span is
at least $M^2(\cos\theta)^{n+d}$ by $\|H\|_2\le1$. This residual
cannot simply be added to the Bessel estimate above since the individual
$Y_m$ need not be orthogonal to $H$.

## Parts 11–12. Negative coordinate contributions can be numerous

For squarefree $F$ put $A_i=\partial_i F$ and
$D_i=-\operatorname{Cov}(A_i^2/d,g_\alpha(F))$.
The recombination in Theorem 22.1 follows before conditioning.
Pair $-L A_i^2=2(d-1)A_i^2-2|\nabla A_i|^2$ with $g_\alpha(F)$
and sum, using $L=\Delta-X\cdot\nabla$. This gives
$$
 \sum_i D_i=\Phi_{F,2}+
 \frac{\alpha}{2(d-1)}
 \mathbb E[g_\alpha(F)F\,\nabla F\cdot\nabla\tau]
$$
in [energy notation](ENERGIES.md). Conditioning on the remaining
coordinates simply integrates out the affine Gaussian slice. The
large-$\alpha$ expansion at lines 129–136 is not uniform in the slice
variance $S$. At any fixed $S>0$, $\alpha/(1+2\alpha S)$ tends to
$1/(2S)$, so an expansion at infinity need not apply.

Here is a fixed-scale replacement in **every degree**. Choose a unit
squarefree $B$ and $\alpha>0$ with $\mathbb E g_\alpha''(B)>0$ as
in [Bridge coordinates (2)](BRIDGE_COORDINATE.md#construction).
On fresh independent normals set
$$
 W_N=\prod_{k=1}^d\left(N^{-1/2}\sum_{j=1}^N X_{kj}\right),\qquad
 F=\sqrt{1-\eta^2}\,B+\eta W_N .
$$
The joint law of $(W_N,\tau(W_N))$ is that of a product of $d$
independent normals and its energy, by an orthogonal change in each
group. Summing over the fresh coordinates gives
$$
 \sum_{i\ {\rm fresh}}D_i
 =-\eta^2\operatorname{Cov}(\tau(W_N),g_\alpha(F))
 =-\frac{\eta^4}{2}(3^{d-1}-1)\mathbb E g_\alpha''(B)+o(\eta^4).
$$
Taylor expand in $\eta W_N$. The linear term vanishes by sign symmetry,
the second uses $\mathbb E[\tau(W_N)W_N^2]=3^{d-1}$, and bounded
third derivative controls the remainder by finite moments independent
of $N$. Fix any sufficiently small positive $\eta$. By transitivity all
$dN$ fresh terms are negative, each with influence $\eta^2/(dN)$.
Their fraction tends to one and their sum stays fixed. This leaves
the sign of the sum over **all** coordinates undecided.

## Part 12. Subspace energy and an atom correction

For $\psi_k=\mathrm{He}_k/\sqrt{k!}$ and $0<\theta<1/4$ the weight
$B_k=\mathbb E e^{2\theta Z^2}\,\mathbb E[e^{-2\theta Z^2}\psi_k(Z)^2]$
of Theorem 22.2 has generating function
$$
 \sum_{k\ge0}B_k z^k=
 [(1-16\theta^2)(1-z)(1-qz)]^{-1/2},\qquad
 q=(1-4\theta)/(1+4\theta).
$$
This follows by integrating the diagonal Mehler formula. The arcsine
average of $[1-z(t+(1-t)q)]^{-1}$ over $0<t<1$ equals the last
two factors to power $-1/2$, by $t=\sin^2 v$. Thus $B_k/B_0$ is
the corresponding average of $(t+(1-t)q)^k$, giving the convex chord
bound. Weighted Cauchy–Schwarz and orthogonality in the other variables
then give $M^2\le(1-\lambda_1)B_0+\lambda_1 B_d$ for the top gradient
eigenvalue. For growing ranks the [improved subspace test](KYFAN.md)
gives the smaller asymptotic threshold $1-c^2/(5407/6561)$.

For independent centered unit-variance $U,R$, put
$p_\pm=\sup_{x>0}\Pr(0<\pm U\le x)/x$. Proposition 22.3 needs an
atom term. For $a>0$, $b\ge0$ and finite $p_\pm$,
$$
 \mathbb E|aU+bR|\le a\mathbb E|U|+b\Pr(U=0)\mathbb E|R|
 +\frac{b^2}{a}\mathbb E[R^2(p_+\mathbf1_{R<0}+p_-\mathbf1_{R>0})].
$$
Subtract $a|U|+bR\operatorname{sgn}U$ with sign zero at zero.
Off the atom the remainder is $2(b|R|-a|U|)_+\mathbf1_{UR<0}$.
Integrate its level sets conditional on $R$. For mass $1/2$ at zero
and $1/4$ at each of $\pm\sqrt2$, and independent fair signs $R$,
the missing term is $b/2$ and cannot be absorbed by an $O(b^2)$
error. Nonconstant Gaussian polynomials have no such atom.

## The sharp cubic threshold for arbitrary independent noise

Take $U=(Z^3-3Z)/\sqrt6$, $Z$ standard normal. For $0\le a\le1$,
$b=\sqrt{1-a^2}$, strict comparison $\mathbb E|aU+bR|<c$ for **every**
independent centered unit-variance $R$ holds exactly for $a^2>p_*$,
where
$$
 0.4490365131583<p_*<0.4490365131584 .
$$
Fair signs give equality at the threshold and violate the bound below
it. This noise is unrestricted and need not belong to a chaos.

Let $h(y)=\mathbb E\max(|U|,y)=\mathbb E|U+y|$ by symmetry for $y\ge0$,
$P(y)=h'(y)=\Pr(|U|\le y)$ and $H(s)=h(\sqrt s)$.
Write $m=h(0)=c(1+4e^{-3/2})/\sqrt6<c$, by integrating the cubic
on $[0,\sqrt3]$ and $[\sqrt3,\infty)$. We claim $H$ is strictly
convex up to $s_0=2/3$ and strictly concave thereafter.
Indeed $4y^3H''(y^2)=yP'(y)-P(y)$ away from $0,\sqrt{s_0}$.

Below $\sqrt{s_0}$ the density $P'$ is strictly increasing. Up to the
constant $2\sqrt6/3$ its inner branch is $\varphi(v)/(1-v^2)$
where $3v-v^3=\sqrt6 y$, $0<v<1$, and $\varphi$ is the standard
normal density. The logarithmic derivative in $v$ is
$v(1+v^2)/(1-v^2)>0$. The other two contributions are $q(y)+q(-y)$
with $q(w)=\varphi(x(w))/(x(w)^2-1)$, $x(w)>1$ solving
$x^3-3x=\sqrt6 w$. The inverse is increasing concave and the outer
function is decreasing convex as a product of positive decreasing
convex factors on $x>1$. Thus $q$ is convex and the symmetric sum
is nondecreasing. Above $\sqrt{s_0}$ only $x=x(y)>2$ remains,
$P=2\int_0^x\varphi$ and
$yP'=2(x^3-3x)\varphi(x)/(3(x^2-1))<2x\varphi(x)\le P$.
This proves the claim since $H'$ is continuous at $s_0$.

Now $J(s)=H(s)-sH'(s)-m$ decreases from zero and increases after
$s_0$ to infinity, since $h(y)\ge y$ and $P\le1$. Its unique positive
root $s_t$ maximizes $(H(s)-m)/s$ by differentiation. The least
concave majorant $\bar H$ is the chord from zero to $s_t$, followed
by $H$. For $a>0$ set $s=b^2/a^2$. Jensen gives exactly
$$
 \sup_R\mathbb E|aU+bR|=\frac{\bar H(s)}{\sqrt{1+s}} .
$$
For $s\ge s_t$ use fair signs, and for $0<s<s_t$ use total mass
$s/s_t$ split equally at $\pm\sqrt{s_t/s}$ with the rest at zero.
At $s=0$ any $R$ works. At $a=0$ the supremum is one.

On the chord the displayed ratio has no interior maximum since its
derivative has the sign of $2H'(s_t)+sH'(s_t)-m$. For $x\ge2$ put
$A=x^3-3x$, $y=A/\sqrt6$, $I(x)=\int_0^x e^{-v^2/2}dv$,
$K=(x^2-1)e^{-x^2/2}$. Integrating the tail gives
$$
 \sqrt6\,h(y)/c=A I(x)+K,\qquad
 \sqrt6\,J(y^2)/c=A I(x)/2+K-1-4e^{-3/2}.
$$
Here $h(y)-c\sqrt{1+y^2}$ strictly increases since
$P(y)\ge cI(2)>c$. The [Arb check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)
brackets the zero $x_*$ of $A I(x)+K-\sqrt{6+A^2}$ between
$2.07541515101991$ and $2.07541515101992$. At the lower endpoint
$J(y^2)>0$, so contact occurs before the crossing and both chord
endpoint ratios are below $c$. This proves the claimed threshold
$p_*=6/(6+A(x_*)^2)$.

## Parts 13–14. Which formulas survive?

* For $F=I_d(f)/\sqrt{d!}$, $\|f\|=1$, let $A$ flatten $f$ into
  $r$ and $s=d-r$ slots. For ordered index tuples $a,b$ of these
  lengths let $K_{ab}$ be the projection of
  $(\partial_a^r F)(\partial_b^s F)$ onto $V_d\cap F^\perp$.
  The correction at line 550 supersedes line 504. With
  $c_k=\|f\otimes_k f\|^2$,
  $$
   \frac{r!s!}{(d!)^2}\sum_{a,b}\|K_{ab}\|_2^2
   =\sum_{k=0}^{\min(r,s)}\binom rk\binom sk c_k
      -\binom dr\operatorname{tr}((A^\top A)^3).
  $$
  Indeed the top product kernel is $d!/(r!s!)$ times the symmetrized
  tensor of the two slices. Of the $\binom dr$ choices of slots,
  $\binom rk\binom sk$ exchange $k$ slots, giving $c_k$ after summing
  slice indices. The inner products with $F$ are entries of
  $\sqrt{d!}\binom dr AA^\top A$ up to transposition. Squaring these
  explains the cubic trace. A rank-one tensor gives zero and the
  product of $d$ different coordinates at $r=1$ gives $2(d-1)/d$.
* For $Q=aXY+b_1X+b_2Y$ of unit variance on independent normals,
  conditioning on $Y$ and completing the square gives the phase
  $-ab_1b_2t^3/(1+a^2t^2)$ and
  $$
   \log|\mathbb E e^{itQ}|+t^2/2
   =\tfrac12[a^2t^2(1+t^2)/(1+a^2t^2)-\log(1+a^2t^2)] .
  $$
  This corrects line 613. The [direct angular proof](TWO_MATCHING.md#1-two-gaussian-coordinates)
  gives the stronger bound $c\sqrt{b_1^2+b_2^2+3a^2/4}$ for the
  first absolute moment without Fourier inversion.
* Part 14 retracts the unconditional matching claim. [Balanced supports](BALANCED.md)
  handle small coordinate marginals without assuming the two classes
  can be made independent. [Scale and tangent tests](SCALE_TANGENT.md)
  give the exact matrix trace and a further necessary inequality at an
  attained pair, and show why the second derivative split adds information.
