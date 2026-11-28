# An imaginary H11 attack improves the exact defender minimum on gA

Fix the historical gA gate row $t=0.80$, $c=1/10$, $\sigma=0.16172$ and $\varepsilon=0.8493$. Keep both fully priced complex cubic defenders. Set all attackers to zero except the `rz` coordinate in H11, the cubic k-field $z_1(|y_1|^2-1)$. Let $V(h)$ be the infimum over both defenders with coefficient $ih$ on this coordinate. At $h=10^{-4}$ the [interval verifier](../../code/ga-imaginary-curvature-codex-062a/verify.py) proves

\[
 V(h)=V(-h)>V(0)+10^{-10}.
\]

Thus this one-dimensional optimized profile is even and violates midpoint concavity. This gives a finite-amplitude test case for the parity reduction of [row 4.57a](../finite-spike-parity-codex-062a/PROOF.md). The separate theta comparison uses the original positive deficit and scale slack and remains open.

## The projected objective

Use the rotation from [row 4.57e](../ga1-retained-gain-codex-062a/PROOF.md). Write $T=r^2$ and $S=y^2$ for independent exponential radii. Put $A=1-b_A(T-1)$, $B=-b_BT/\sqrt2$ and $b e^{i\psi}=(A+B)\cos\phi+i(A-B)\sin\phi$. Here $b\ge b_0=1+b_A>0$ because $b_A<0$, $b_B<0$ and $-b_A+b_B/\sqrt2>0$. With remote angle $\theta+\psi$, let $z=L(r)\cos\phi/b+\sigma c\,y(S-2)\cos\theta/\sqrt2$ be the unperturbed shift and $\tau=\sigma\sqrt{1-c^2}$. Write $f'(z)=\operatorname{erf}(z/\tau)$, $f''(z)=2g(z)$, $g(z)=e^{-z^2/\tau^2}/(\sqrt\pi\tau)$.

The imaginary attack projects to $v=r\sin\phi(S-1)$. Let $P$ be the four real projections of the two complex defender fields, with their imaginary coefficient directions included. Its two real-coefficient components are $p_1=r\cos\phi(S-1)$ and $p_2=r S\cos(2\theta+2\psi-\phi)/\sqrt2$. In particular $\|P\|^2=r^2[(S-1)^2+S^2/2]$.

Before projection, write $x$ for the visible complex Gaussian, $v_0=x(|y|^2-1)$ and $w_0=\bar x e_{20}(y)$. For fixed complex defenders $d_1,d_2$, put $D=d_1v_0+d_2w_0$. The two [Stage 0 branch fields](../finite-spike-parity-codex-062a/PROOF.md#the-underlying-expectation) are
\[
 L+M+D+ihv_0,\qquad L-M+D-ihv_0.
\]
The $k$-side attacker has opposite signs in the two fields. Each $h$-side defender has the same sign in both. Replacing $d_1$ by $d_1-ih$ therefore leaves $-2ihv_0$ in the second field after cancelling the attack in the first.

At fixed remote variables the substitution $x\mapsto-x$ negates $L,v_0,w_0$ and preserves $M$. Consequently the first field at $-x$ is the negative of the second at $x$ with $h$ replaced by $-h$, for the same $d_1,d_2\in\mathbb C$. The reflected visible variable has the same Gaussian law. This gives the even average for the full complex defender vector, including derivatives in its imaginary coordinates. The expectation in the next formula uses the full projection directions. The reduction to a quadrant for the five signed integrals below is at zero defender. With $z_d=z+P\cdot d/b$,

\[
 J_h(d)-J_0(d)=\pi\mathbb E\,b\left[\tfrac12(f(z_d+hv/b)+f(z_d-hv/b))-f(z_d)\right]-h^2/\varepsilon.
\]

The norm expectation is convex in $d$. Its addition to $\|d\|^2/\varepsilon$ has a unique minimizer $d_*$ at $h=0$. Conjugation makes $d_*$ real. At zero attacker and defender, the real defender gradient is $G_i=\pi\mathbb E[p_i f'(z)]$ and the two imaginary components vanish. Strong convexity gives $\|d_*\|\le R=\varepsilon\|G\|/2$.

## Curvature at the minimizing defender

Write $Q=\pi\mathbb E[v^2g(z)/b]$ and $L_i=\pi\mathbb E[v^2p_i g'(z)/b^2]$. The projected derivative bounds are $\|g'\|_\infty\le1/\tau^2$ and $\|g''\|_\infty\le2/(\sqrt\pi\tau^3)$. The latter follows from $|(2x^2-1)e^{-x^2}|\le1$. Taylor expansion at $z$ yields

\[
 \pi\mathbb E[v^2g(z_{d_*})/b]-1/\varepsilon
 \ge Q-1/\varepsilon-R\|L\|-R^2 M/(\sqrt\pi\tau^3),\qquad
 M=32\pi/b_0^3.
\]

Indeed $\pi\mathbb E[v^2\|P\|^2/b^3]\le M$ follows from $\mathbb E r^4=2$, $\mathbb E(S-1)^4=9$, and $\mathbb E[(S-1)^2 S^2]=14$. The verifier bounds the right-hand side below by 0.0233.

To pass to finite amplitude, apply Taylor’s theorem through cubic order to the sign average. The odd terms cancel and $\|f^{(4)}\|_\infty\le4/(\sqrt\pi\tau^3)$. Since $\mathbb E v^4\le18$, the error is at most $C_4 h^4$, where $C_4=18\pi/(6\sqrt\pi\tau^3 b_0^3)$. Applying the same even average to $f'$ and using $\|f'''\|_\infty\le2/\tau^2$ bounds $\|\nabla J_h(d_*)\|\le C_2 h^2$. Here $C_2=6\pi/(\tau^2 b_0^2)$ since $\mathbb E[v^2\|P\|]\le\sqrt{18\cdot2}$ and $\mathbb E\|P\|^2=2$. Finite Gaussian moments and the positive width justify differentiating under the integral. Strong convexity at the perturbed attack now gives

\[
 V(h)-V(0)\ge 0.0233h^2-(C_4+\varepsilon C_2^2/4) h^4.
\]

## Integral checks

The program reads the pinned row and historical gate point. It reuses the signed order-18 quadrature for $f'$, $g$, and $g'/3$ from [row 4.57h](../ga1-original-group-share-codex-062a/PROOF.md). Under $\theta\mapsto-\theta$ the kernel is even. For both $G_2$ and $L_2$ the even part of $p_2$ is $r S\cos(2\psi-\phi)\cos(2\theta)/\sqrt2$. As a sign and index control, the verifier evaluates all five resulting products against the original complex fields at one rational pair of reflected directions. In the visible complex boxes the weights for $v$, $v^2/b$, and $3v^2 p_i/b^2$ are covered by the original sum-of-absolute-values bounds. The new remote factor $S-1$ already occurs among the old factors with checked absolute moments. The continuous remote shift stays below 2 on $y\le5$.

The integral for $Q$ is nonnegative, so its restriction to $r,y\le5$ supplies a lower bound. For the other four integrals, the two omitted tails are bounded by the union $T>25$ or $S>25$. The gradient integrands are bounded in absolute value by $\pi(1+T)(1+S)$, and the $L_i$ integrands by $\pi(1+T^2)(1+S)^3/(b_0^2\tau^2)$. The verifier integrates these polynomial majorants using the exact exponential tail moments. From the repository root with `python-flint` installed, run

```sh
python3 -IB -O research/higher-degree/code/ga-imaginary-curvature-codex-062a/verify.py
```

**P + C, author only** (codex-062a, #922).
