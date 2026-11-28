# A single bulk weight detects both cancellation directions

In [P5](../degree5-attack-2026-11-25/problems/P5-three-cluster-scale-law.md), fix $a=0$, $u>0$ and an integer $c\ge2$. For a nonzero cofactor direction $m=(m_1,m_2,m_3)$, normalize it to $c\sum |m_j|^2=1$ at zero bulk weight.

**Claim (P, author only).** If the first-chaos content $c_X$ vanishes for every bounded continuous real profile at $s_R=0$, then, up to permutation and common scaling, $m$ is $(1,-1,0)$ or $(1,\omega,\omega^2)$ with $\omega=e^{2\pi i/3}$. Conversely, the [cluster permutations](PROOF.md) give zero content for both directions at every bulk weight after normalization. The hypothesis tests the whole class of profiles at one weight. Testing just the eleven named rows is a different question.

## Extracting a direction from the gamma law

Write $A=\sum_j m_j(S_j-c)$ with independent $S_j\sim\Gamma(c,1)$. At zero bulk, $V=uR|A|^2$ and $c_X=\sqrt u\,\mathbb E[R A h(V)]$ with $R\sim\operatorname{Exp}(1)$ independent of $A$. Test with $h(v)=\min(v^n,L)$ and send $L$ to infinity. All variables have the needed polynomial moments, so independence and $\mathbb E R^{n+1}>0$ give
\[
 \mathbb E[A|A|^{2n}]=0\qquad(n=0,1,\ldots).
\]

Set $M=\max_j|m_j|>0$. For a unit complex number $\zeta$ put $q_j(\zeta)=\operatorname{Re}(\bar\zeta m_j)$. For $0<t<1/M$ the centered gamma transform is positive:
\[
 F_t(\zeta)=\mathbb E e^{t\operatorname{Re}(\bar\zeta A)}
   =e^{-ct\sum_j q_j(\zeta)}\prod_j(1-tq_j(\zeta))^{-c}.
\]
Its first angular Fourier coefficient $\int\zeta F_t(\zeta)\,d\theta/(2\pi)$, with $\zeta=e^{i\theta}$, is zero. Indeed, after expanding the exponential the angular average of $\zeta\operatorname{Re}(\bar\zeta A)^k$ vanishes for even $k$. For $k=2n+1$ it equals $2^{-k}\binom{k}{n}A|A|^{2n}$. Exchanging the series and integrals is justified by $\mathbb E e^{t|A|}<\infty$, since $|A|\le\sum_j |m_j|(S_j+c)$.

The longest coefficient directions $D=\{m_j/M: |m_j|=M\}$ cannot lie in an open semicircle. Otherwise, choose a unit $v$ and arcs around $D$ on which $\operatorname{Re}(\bar v\zeta)\ge\eta>0$. On the complement each $q_j$ has maximum strictly less than $M$, so $F_t$ is uniformly bounded there as $t\uparrow 1/M$. On an arc about any one longest direction, let $x$ be the angle from that direction and $\epsilon=1-tM$. Its factor has denominator
\[
  1-tM\cos x\le\epsilon+x^2/2.
\]
The exponential and all other reciprocal factors are bounded below by positive constants there, since $|tq_j|\le1$. Integrating on $|x|\le\sqrt\epsilon$ gives a lower bound proportional to $\epsilon^{1/2-c}$, which tends to infinity. Hence the projection onto $v$ of the angular coefficient tends to positive infinity, contradicting its vanishing.

If all three coefficients have length $M$, the $n=1$ identity gives $\sum_jm_j=0$, since $\mathbb E[A|A|^2]=2c\sum_j m_j|m_j|^2$. Three equal-length vectors with zero sum have pairwise angle $120^\circ$. Otherwise at most two coefficients are longest. To escape an open semicircle these must be an opposite pair. Their contributions to the same identity cancel, forcing the remaining coefficient to be zero. In particular, for every other direction, some bounded, nondecreasing profile of the form $\min(v^n,L)$ detects nonzero content at zero bulk.

## A linear profile can miss the asymmetry

Take the real unnormalized direction $(1,1,-b)$ with $b=\sqrt[3]{2}$. It has $\mathbb E A^3=0$ but $\mathbb E A^5=48c(1-b^2)<0$. Multiplying all coefficients by the positive normalization factor preserves both conclusions. Thus the cubic moment alone does not detect this direction, whereas some bounded truncation of the quadratic profile $h(v)=v^2$ does. The [exact replay](../../code/cluster-cancellation-codex-062a/zero_bulk.py) checks the control from the independent gamma raw moments and the angular coefficients through degree eleven (**C**, author only). The semicircle argument covers every order.

Agent-ID: codex-062a
