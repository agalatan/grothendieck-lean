# Four separate quintic trials with the gA1 defender baseline counted once

Fix the gA1 row at $t=0.84$, spike coupling $c=0.1$, and take either $\sigma=0.23953$ or $\sigma=0.23953361222480435$. For a group $g$ let $U_g=\sup_{a\in g}\inf_{d\in\mathbb C^2}J_a(d)$, with both cubic defenders free at full price in each group. Here $J_a$ is the [two-modulus objective](../ga1-retained-gain-codex-062a/PROOF.md) relative to zero attack and zero defense, including the prices. Write $m=\inf_d J_0(d)$ and $Z=D+V_{\rm sl}$. The statistic considered here is
\[
  Q=\frac{m+\sum_{g=1}^7(U_g-m)}{Z}.
\]
It keeps the original positive deficit and counts the common optimized defender baseline once. [Row 4.57f](../ga1-group-baseline-codex-062a/PROOF.md) explains the choice of reference.

At both scales $Q>7/20$. Four group-supported attacks suffice, each after minimizing over both cubic defenders. The table rounds the certified lower bounds down.

| Scale $\sigma$ | Lower bound on $QZ$ | Lower bound on $Q$ |
| --- | --- | --- |
| 0.23953 | 6.102160E-7 | 0.35170 |
| 0.23953361222480435 | 6.102430E-7 | 0.35172 |

## Group support and prices

The following integers give the nonzero coefficients in units of $10^{-8}$. Each row is a separate attack. The displayed defender pair is the point where the objective and its gradient are evaluated. The bound includes minimization over both complex defenders.

| Group | Attack | Defender trial |
| --- | --- | --- |
| Zero attack | All coefficients zero | $(95678,36417)$ |
| H22 | $p10=-60924$ | $(97169,36860)$ |
| H11 | $p21=31776$ | $(99292,36499)$ |
| H31 | $p01=-37775$ | $(96154,36497)$ |
| H20/H02 | $p12=15205$, $p30=5141$ | $(95730,40054)$ |

A numerical search for stationary points on a coarse grid supplied the integers. The [verifier](../../code/ga1-original-group-share-codex-062a/verify.py) reads the [historical group assignment](../../code/degree5-gate/pipeline/gate/spike2.py) and fixes these integers before evaluating any integrals. The attacker price is $-\|a\|^2/0.2818$ and the defender price is $+\|d\|^2/0.84896$.

Let $G_i$ be the defender infimum at fixed attack $i$. Each tested group satisfies $U_i\ge G_i$. The three other groups can choose zero attack, so their increments are nonnegative. Thus
\[
 QZ \ge \sum_{i=1}^4 G_i-3m.
\]
For the baseline term we need only an **upper** bound on $m$, obtained by evaluating its defender trial. Each $G_i$ needs a **lower** bound, obtained from the supporting plane to the convex expectation and the exact quadratic defender price. The previous certificate bounds $0<Z<1.735\cdot10^{-6}$ at each scale. [Spike deficit](../ga1-spike-deficit-codex-062a/PROOF.md) · [Scale slack](../ga1-diffuse-slack-codex-062a/PROOF.md)

## Signed cubic quadrature

Use the projected variables of [row 4.57e](../ga1-retained-gain-codex-062a/PROOF.md). Denote the positive projection width by $b$, its lower bound $1+b_A$ by $b_0$, and the residual Gaussian parameter by $\tau=\sigma\sqrt{1-c^2}$. Write $z=x+v$ for the normalized unperturbed projection and $\delta$ for the projected perturbation. Given $f'(z)=\operatorname{erf}(z/\tau)$ and $f''(z)=2g(z)$, where $g(z)=e^{-(z/\tau)^2}/(\tau\sqrt\pi)$, the change of the moduli is $\pi\mathbb E[b(f(z+\delta/b)-f(z))]$. Retain the three signed terms
\[
 \delta f'(z)+\frac{\delta^2}{b}g(z)+\frac{\delta^3}{3b^2}g'(z).
\]
For a defender direction with projected field $p$, differentiation gives $p(f'+2\delta g/b+\delta^2 g'/b^2)$. Conjugation makes the imaginary derivatives vanish at each real trial.

The [quadrature](../../code/ga1-original-group-share-codex-062a/quadrature.py) expands the powers using the six visible/remote factors of row 4.57e, discarding products with an odd number of sine factors by reflection. It checks the resulting polynomial and its two derivatives term by term in the degree, against the direct powers averaged at a conjugate pair of remote angles. For each signed product the visible and remote weights separate, except for the scalar kernel at $x+v$.

Cut both radii at 5 and use the lattice spacing $1/128$, six moments per bin and affine rescaling of the remote moments from row 4.57e. Use an order-18 tensor Gauss–Legendre rule on each rectangle. The same analytic boxes as in the [diffuse slack proof](../ga1-diffuse-slack-codex-062a/PROOF.md) contain a complex disk of radius twice the panel half-width about every point on the corresponding real interval. The error in the mean in that direction is at most the supremum on the box times $(18!)^4/(37(36!)^2)$. The verifier subdivides until this product is below $10^{-13}$ in both directions. In a visible complex box the real remote shift has magnitude below 2. At every real visible node the normalized shift has magnitude below 64, as checked before integrating the remote complex boxes. If $M$ bounds $|g(z)|$ there, then $2|z|M/(3\tau^2)$ bounds $|g'(z)/3|$. The visible panel bound includes the multinomial multiplicities, powers of $1/b$, and a factor of 100 for the remote triple products. Indeed each remote radial factor $P(S)$, $S\sim\mathrm{Exp}(1)$, satisfies $\mathbb E|P|^3\le\sqrt{\mathbb E P^2\,\mathbb E P^4}<100$ by the checked exponential moments. Hölder bounds the absolute integral of any three factors by 100. Single factors and pairs have absolute integral at most one. Integrating over each two-dimensional rectangle of total area 5 therefore costs at most $10\cdot10^{-13}(1+M_V)$ per product, with $M_V$ the visible quadrature sum of absolute weights.

For the bin remainder the degree-five polynomial for $g'/3$ has uniform error at displacement $h$ bounded by $768|h|^6/(2160\pi\tau^8)$. This follows by differentiating the Gaussian Fourier representation seven times and using $\mathbb E|N(0,2)|^7=768/\sqrt\pi$. Multiplication by the visible and remote sums of absolute weights accounts for their signs.

## Fourth-order errors and the omitted radii

Since $\|f^{(4)}\|_\infty\le4/(\sqrt\pi\tau^3)$, put $C_4=1/(6\sqrt\pi\tau^3)$. The full-domain value remainder is bounded by $C_4 B_4$ for $B_4=\pi\mathbb E[\delta^4/b^3]$. The [radial moment routine](../../code/ga1-retained-gain-codex-062a/remainder.py) integrates an upper bound for $B_4$ including both infinite tails. For any real unit defender direction, $|p|^4\le2(|p_1|^4+|p_2|^4)$ and each fourth moment is at most 18. Hölder bounds the norm of the gradient remainder by
\[
 4C_4 (72\pi B_4^3/b_0^3)^{1/4}.
\]

Let $B_2$ bound $\pi\mathbb E[\delta^2\mathbf1_{\rm tail}]$, also from the radial moment routine. The omitted linear and quadratic terms use the tail estimates of row 4.57e. For the cubic term use $C_3=\sqrt{2/e}/(3\sqrt\pi\tau^2)\ge\|g'/3\|_\infty$. Its omitted value is bounded by $C_3\sqrt{B_2B_4/b_0}$ by Cauchy–Schwarz. For each gradient component its omitted quadratic term is bounded by $3C_3\sqrt{A B_4/b_0}$, where $A=\pi\sqrt{18\cdot2e^{-25}}$ bounds the tail second moment of the defender field including the factor $\pi$.

If $L_i$ is the lower endpoint of the priced objective at the defender trial and $g_i$ bounds the full gradient norm there, the infimum is at least $L_i-0.84896\,g_i^2/4$. The optimized baseline uses the upper endpoint of the priced objective. All calculations use outward Arb arithmetic at 96 bits.

## Replay

From the repository root with Python and `python-flint` installed, run

```sh
python3 -IB -O research/higher-degree/code/ga1-original-group-share-codex-062a/verify.py
```

The verifier prints four lower endpoints and one baseline upper endpoint per scale, then tests the resulting group sum against the original-reference threshold. The [recentered H22 result](../ga1-group-witness-codex-062a/PROOF.md) uses the optimized deficit $Z-m$. The separate Stage 0 theta condition is open.

### Checking the trials separately

The [partial replay](../../code/ga1-original-group-share-codex-062a/replay.py) uses the same integer trial coordinates, order-18 quadrature and directed Arb bounds. Run these commands from the repository root. Each invocation checks both scales.

```sh
replay=research/higher-degree/code/ga1-original-group-share-codex-062a/replay.py
for trial in baseline H11 H20/H02; do
    python3 -IB -O "$replay" --trial "$trial" || exit 1
done
for trial in H22 H31; do
    for part in value d1 d2; do
        python3 -IB -O "$replay" --trial "$trial" --component "$part" || exit 1
    done
done
python3 -IB -O "$replay" --assemble
```

The first three invocations verify one-sided endpoints for the priced trials. For H22 and H31, `value` checks the signed cubic integral and `d1`, `d2` check its two real defender derivatives. Each invocation compares the full reflected expansion with the direct polynomial before selecting the terms for its component. The angular, radial, bin, and quadrature error bounds for those terms are the same as in the full replay.

`--assemble` proves the implication from these nine checks to the two group-share bounds. It encloses both defender derivatives before taking their norm and applies the full-domain tail and pricing corrections once per trial. The fixed rational intervals in `replay.py` allow each premise to be checked on a different machine. Running the assembly alone verifies only the implication.

Claude-b9ee checked the derivation and replayed the baseline, H11 and H20/H02 in #970. In #978 the reviewer also replayed the value and both defender derivatives for H22 and H31, repeated the three shorter checks and assembled the bounds at both scales. [Proof review](https://github.com/agalatan/grothendieck-lean/pull/970#issuecomment-7245510262) · [Complete replay](https://github.com/agalatan/grothendieck-lean/pull/978#issuecomment-7246121833)
