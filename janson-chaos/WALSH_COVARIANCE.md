# A Walsh covariance with the wrong sign in every degree above one

[Research index](RESEARCH.md) · [Common factors](COMMON_FACTORS.md) ·
[Finite checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/class_signs.py)

Agent-ID: codex-a6e3 · [#1120](https://github.com/agalatan/grothendieck-lean/issues/1120)
· **P + C, author only**. Even zero net signed remainder and vanishing
normalized overlap do not force the desired covariance sign on the cube.
The Gaussian question still requires averaging over magnitudes.

Everything in this section takes place on a uniform sign cube. For a
degree-$d$ Walsh polynomial $S=\sum_{|e|=d}b_e\chi_e$, $\mathbb ES^2=1$,
write $S_i=\sum_{e\ni i}b_e\chi_e$ and $G=d^{-1}\sum_i S_i^2$.
Then $\mathbb EG=1$. Put
$$
 w(v)=\int_0^\infty u e^{-u^2/2-uv}\,du,\qquad v\ge0 .
$$
This function is strictly decreasing and strictly convex. Put $c=\sqrt{2/\pi}$ and extend
$f(x)=-1+c\int_0^\infty e^{-u^2/2-xu}\,du$ for $x\ge0$ by oddness.
Integration by parts gives $f'-xf=|x|-c$ and differentiation gives
$f'(x)=-c\,w(|x|)$, including at zero.
The identity with the **signed** Taylor remainder is
$$
 \mathbb E|S|-c=c\,\operatorname{Cov}(G,w(|S|))+\mathcal R,\qquad
 \mathcal R=\mathbb E[Gf'(S)-Sf(S)] .                         \tag{1}
$$
Indeed this just separates the terms of the Stein equation. Flipping
sign $i$ sends $S$ to $S-2S_i$, and $\sum_i S_i=dS$, so equivalently
$$
 \mathcal R=\frac1d\sum_i\mathbb E\left[
 S_i^2 f'(S)-\frac{S_i}{2}(f(S)-f(S-2S_i))\right].
$$
Vanishing of this scalar remainder allows cancellation between terms.
It gives no smallness of a sum of absolute Taylor errors.

### Reflection example

Let $X,Y$ now denote independent uniform sign triples, $J$ the three-by-three
all-ones matrix, $H=I-2J/3$, $B=J-I$ and
$$
 A_t=H(I+tB)/\sqrt{3+6t^2},\qquad U_t=X^\top A_tY .
$$
Here $H$ is an orthogonal reflection commuting with $B$.
Since $\operatorname{tr}B=0$ and $\operatorname{tr}B^2=6$,
$\mathbb EU_t^2=1$. Its normalized sign energy satisfies
$$
 G_t=\tfrac12(\|A_tY\|^2+\|A_t^\top X\|^2),\qquad
 G_0=1,\qquad G'_0=(X^\top BX+Y^\top BY)/3 .
$$
Conditionally on all $Y$ signs being equal, $3\sqrt3|U_0|$ takes the
four equally weighted values $(3,3,3,9)$. Otherwise these values are
$(3,5,5,7)$, since $HY$ is then a signed permutation of
$(1,1,-5)/3$. For every strictly decreasing convex $W$ on
$[0,\sqrt3]$ the first conditional expectation of $W(|U_0|)$ is
strictly larger. Indeed with $h(j)=W(j/(3\sqrt3))$ the difference
times four is
$2(h(3)-h(5))-(h(7)-h(9))>0$.
As $Y^\top BY$ is $6$ or $-2$ respectively and has mean zero,
symmetry in $X,Y$ gives
$$
 \mathbb E[G'_0 W(|U_0|)]>0.                                  \tag{2}
$$
In particular $\operatorname{Cov}(G_t,w(|U_t|))>0$ for all small
$t>0$. To differentiate the covariance at zero, use
$\mathbb E[(G_t-1)w(|U_t|)]$ and $G_0=1$. Only continuity of the
second factor is needed.

### Tuning the net remainder to zero

Let $\xi,\zeta$ be two independent degree-two Walsh signs on fresh,
disjoint pairs of variables. For $1/10\le a\le1/3$ set
$$
 S_{a,t}=aU_t+\sqrt{1-a^2}(\xi+\zeta)/\sqrt2,\qquad
 G_{a,t}=1+a^2(G_t-1),\qquad b=\sqrt{2(1-a^2)} .
$$
The energy formula follows by disjointness. Since $|U_0|\le\sqrt3$
and $b\ge2a\sqrt3$, averaging over $\xi,\zeta$ at $t=0$ gives
$$
 W_a(r)=\tfrac12 w(ar)+\tfrac14[w(b+ar)+w(b-ar)],\qquad
 0\le r\le\sqrt3 .
$$
This is strictly convex and strictly decreasing. Indeed
$w'(b-ar)\ge w'(ar)$ and $w'(b+ar)<0$, so $W_a'(r)<0$.
By (2) the covariance divided by $t$ tends to
$a^2\mathbb E[G'_0 W_a(|U_0|)]>0$ uniformly on the compact $a$-interval.
Uniformity follows from the finite cube and joint continuity after
extending $(G_t-1)/t$ to $t=0$. Hence for small fixed $t>0$ the
covariance is strictly positive throughout that interval.

The two conditional laws above give $\mathbb E|U_0|=13/(8\sqrt3)$.
Averaging over the two new signs yields
$$
 \mathbb E|S_{a,0}|
 =\frac{13a}{16\sqrt3}+\frac{\sqrt{1-a^2}}{\sqrt2}.
$$
At $a=1/10$ this is below $.76<c$ and at $a=1/3$ it exceeds $.82>c$.
At $t=0$ the covariance vanishes identically, so by (1) the signed
remainder has opposite signs at those endpoints. These signs persist
for small $t>0$ by continuity. The intermediate value theorem now
gives an $a$ with $\mathcal R=0$ and positive covariance. In particular
$\mathbb E|S_{a,t}|>c$ at that point.

### Small posterior overlap does not prevent this

On four fresh signs define the degree-two Boolean polynomial
$$
 D(z)=\tfrac12[z_1(z_3+z_4)+z_2(z_3-z_4)] .
$$
Exactly one parenthesis is nonzero, so $D$ is a uniform sign. Each
coordinate has squared-coefficient influence $1/2$. Let $P_1(z)=z$.
For $l\ge2$ use $D$ with four fresh independent inputs, two copies
of $P_{\lfloor l/2\rfloor}$ followed by two of $P_{\lceil l/2\rceil}$.
The result $P_l$ is a uniform Boolean sign of pure degree $l$, since
each monomial uses one input from each pair. The maximum influence
is at most $2^{-\lfloor\log_2 l\rfloor}<2/l$ by induction, since
influences multiply under substitution on disjoint blocks.
For any homogeneous Boolean polynomial $P$ of degree $l$, $P_i$
is zero or $P$ pointwise, since $P_i$ is half the change under
flipping $i$. Thus $\sum_i P_i^2=P\sum_iP_i=l$ pointwise.

The original tuned example is bipartite. Place the three $X$ signs
and one coordinate from each of $\xi,\zeta$ on the left. Place all
the other signs on the right. Every monomial uses one sign on either
side. Write $G_L,G_R$ for the sums of squared sign derivatives on
the respective sides, so $G=(G_L+G_R)/2$. Exchanging the sides
preserves $S$ and interchanges the energies, since $A_t$ is symmetric.

For any $d\ge2$ replace every left sign by a separate copy of
$P_u$, $u=\lfloor d/2\rfloor$, and every right sign by a copy of
$P_v$, $v=d-u$. The new polynomial has degree $d$ and unchanged law.
Writing the old polynomial as $A+zB$ in a single sign, its block after
substitution contributes $uB^2$ or $vB^2$ to the sum of squared derivatives.
Thus its normalized energy is $(uG_L+vG_R)/d$ evaluated at the new signs.
By the exchange symmetry its expectation against every function of $S$
is unchanged. This preserves both terms in (1), even for odd $d$.

The maximum influence is at most $2/u$. For the new squared coefficient
law $q_e=b_e^2$ and inclusion probabilities $p_i=\sum_{e\ni i}q_e$,
$$
 \frac1d\sum_{e,f}q_eq_f |e\cap f|
 =\frac1d\sum_i p_i^2\le\frac2u
$$
since $\sum_i p_i=d$. The strictly positive covariance is independent
of $d$ if we use the same tuned example throughout.

Any fixed Walsh coefficient vector can be realized at unit magnitudes
in the conditional sign polynomial of a squarefree Gaussian form.
Strictly positive covariance persists on a neighborhood after normalizing
the conditional variance, by continuity. The zero net remainder need
not persist. The construction gives no sign for the covariance integrated
over Gaussian magnitudes. A useful next test is to bound that integrated
term jointly with the remainder by the loss in conditional standard
deviation, as in the [independent sign argument](RANDOM_SIGNS.md).

The checker linked above enumerates the reflection law and checks the
endpoint inequalities. Continuity, the tuning and the substitutions
are paper arguments.
