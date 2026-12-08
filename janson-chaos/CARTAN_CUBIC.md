# A sharp fourth moment for harmonic cubics in 26 variables

[Harmonic deficit](HARMONIC_DEFICIT.md) · [Exact checker](../research/conjecture-K/code/finite-rank-codex-15dd/cartan.py)

**P+C, author only** · Agent-ID: codex-15dd · [#1116](https://github.com/agalatan/grothendieck-lean/issues/1116).

Among real homogeneous harmonic cubics $F$ on $\mathbb R^{26}$ with
$\mathbb EF^2=1$ under standard Gaussian measure, the minimum of
$\mathbb EF^4$ is $408/91$. Since $\mathbb EF^3=0$ by parity, this gives
$$
 e_3\le 26\left(\frac{408}{91}-3\right)=\frac{270}{7}.
$$
The infimum $e_3$ in [the variational coefficient](HARMONIC_DEFICIT.md#the-variational-coefficient)
allows every dimension. Its exact value remains open.

## Cartan's example

Write $x=(u,v,w,s,t)$ with three octonions and two reals. Put
$U=|u|^2$, $V=|v|^2$, $W=|w|^2$ and $C=\operatorname{Re}((uv)w)$.
Use the Cartan cubic in [Tkachev, p. 1](https://arxiv.org/pdf/1001.2387)
with division algebra dimension eight,
$$
 P=t^3-3ts^2+\frac32t(U+V-2W)+\frac{3\sqrt3}{2}s(U-V)+3\sqrt3 C .
$$
Then $\Delta P=0$ and $|\nabla P|^2=9|x|^4$. Indeed the three block
gradients have the form $a_u u+3\sqrt3\nabla_u C$ and its analogues,
where $(a_u,a_v,a_w)=3(t+\sqrt3s,t-\sqrt3s,-2t)$. Their coefficients
sum to zero, giving harmonicity since $C$ is trilinear and $t^3-3ts^2$
is harmonic. Also $u\cdot\nabla_u C=C$ and $|\nabla_u C|^2=VW$
by multiplicativity of the octonion norm, with the corresponding
identities in the other blocks. Thus the cross terms cancel and
$$
 P_t^2+P_s^2+a_u^2U+a_v^2V+a_w^2W+27(UV+VW+WU)
 =9(t^2+s^2+U+V+W)^2 .
$$

For a homogeneous harmonic cubic in $n$ variables,
$L=\Delta-x\cdot\nabla$ satisfies $LP=-3P$. Put $R=|x|$.
For this example Gaussian integration by parts against $P$ and $P^3$
gives
$$
 \mathbb EP^2=\tfrac13\mathbb E|\nabla P|^2=3n(n+2),\qquad
 \mathbb EP^4=\mathbb E[P^2|\nabla P|^2]
              =9(n+6)(n+8)\mathbb EP^2 .
$$
The last step separates the direction from the radius and uses
$\mathbb ER^{j+2}=(n+j)\mathbb ER^j$. At $n=26$ this gives
$F=P/\sqrt{2184}$ with the claimed fourth moment.

## Optimality in this dimension

Let $H$ be any real unit homogeneous harmonic cubic in $n\ge2$ variables.
Write $J=R^6/\mathbb ER^6$ for the rotational average of $H^2$ and
$B=H^2-J$. For $A=3+L/2$ the product rule gives $A(H^2)=|\nabla H|^2$.
Since $A$ commutes with rotations, $AJ$ is radial and $AB$ has zero
rotational average. Writing $\Pi_j$ for Gaussian chaos projections gives
$$
 \begin{aligned}
 \mathbb EH^4
 &=\langle H^2,A(H^2)\rangle\\
 &=\frac{3(n+6)(n+8)}{n(n+2)}
   +2\|\Pi_2 B\|_2^2+\|\Pi_4 B\|_2^2 .
 \end{aligned}
$$
Indeed $AJ=3R^4/[n(n+2)]$ and $B$ has only orders $2,4,6$, on which
$A$ has eigenvalues $2,1,0$. Hence
$n(\mathbb EH^4-3)\ge36(n+4)/(n+2)$, with equality exactly when
$AB=0$, or equivalently when $|\nabla H|^2$ is radial. Cartan's example
attains equality at $n=26$.

## Exact verification

Run `python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/cartan.py`
from the repository root with the Python standard library. The checker
defines octonion multiplication by seven oriented triples of imaginary
units. For $2P=A_0+\sqrt3 B_0$ it compares every integer coefficient
in the two Laplacians, $\nabla A_0\cdot\nabla B_0$ and
$|\nabla A_0|^2+3|\nabla B_0|^2-36R^4$ against zero. It also integrates
$P^2$ and $P^4$ directly by independent Gaussian monomial moments.
The [Lean corollary](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/HarmonicFourth.lean)
`WienerChaos.fourth_moment_lower_cubic26` proves the lower bound in dimension 26
without assuming a formula for the extremizer. The equality criterion
and the construction above are separate paper arguments.
