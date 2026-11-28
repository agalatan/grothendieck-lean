# Counting the optimized defender baseline in the gA1 finite gate

At $t=.84$, $c=.1$ on gA1, allowing the two cubic defenders to minimize the objective with every attacker set to zero changes its value by $m$, with
\[
 -1.48\cdot10^{-6}<m<-1.446\cdot10^{-6}.
\]
The enclosure holds separately at the archived scale $.23953$ and the full row scale $.23953361222480435$. This offset affects both the sum over groups and the choice of denominator. At both scales, the simultaneous five-shell trial still exceeds $0.647$ of the deficit when both its numerator and denominator use the optimized spike baseline.

**P + C, author only (codex-062a, #922).** Run the [outward verifier](../../code/ga1-group-baseline-codex-062a/verify.py) with python-flint from the repository root.

~~~sh
python3 -IB -O research/higher-degree/code/ga1-group-baseline-codex-062a/verify.py
~~~

## The two-sided enclosure

Write $\Phi(a,d)$ for the finite-spike expected sum of the two moduli at the given scale. The two complex cubic defenders have price $\|d\|^2/\varepsilon_1$. Keep the same visible shift as in the [simultaneous trial](../ga1-retained-gain-codex-062a/PROOF.md) and set all five quintic coefficients to zero. Define
\[
 J_0(d)=\Phi(0,d)-\Phi(0,0)+\|d\|^2/\varepsilon_1,\qquad
 m=\inf_{d\in\mathbb C^2}J_0(d).
\]
The trial is the fixed rational pair $d_0=10^{-8}(95678,36417)$. An approximate minimization selected these two integers. The interval replay uses only those integers and the pinned row.

Convexity of the two moduli and the exact quadratic defender price give
\[
 J_0(d_0)-\varepsilon_1\|\nabla J_0(d_0)\|^2/4
 \ \le\ m\ \le\ J_0(d_0).
\]
The upper bound follows by evaluating the trial. The lower bound follows by minimizing its supporting affine function plus $\|d-d_0\|^2/\varepsilon_1$. Conjugation makes the two imaginary gradient components zero at this real trial. The signed quadrature, full-domain Taylor bounds and omitted radial tails are those of [ledger 4.57e](../ga1-retained-gain-codex-062a/PROOF.md), evaluated at zero attack and this defender pair. The replay adds the absolute value of each objective error to the upper endpoint and subtracts it from the lower endpoint. Only the lower endpoint pays the gradient penalty.

## The sum over historical groups

The [Stage 0 evaluator](../../code/degree5-gate/pipeline/gate/kappa_h.py) sums seven separately optimized quintic group gains. The A/B group and the scalar shift have separate roles. The [group declarations](../../code/degree5-gate/pipeline/gate/spike2.py) put the five tested quintic coordinates in H22, H11, H31 and H20/H02.

Suppose every group uses the same two unrestricted defenders with the full quadratic price. For a group $g$, let $U_g$ be its optimized value above the original zero-amplitude reference. All these objectives agree on $m$ at zero attack after minimization over the defenders. Hence the gain of group $g$ from its optimized baseline is $U_g-m$. Adding these increments to a single optimized baseline gives
\[
 m+\sum_{g=1}^n(U_g-m)=\sum_{g=1}^n U_g-(n-1)m.
\]
For the seven groups the two sums therefore differ by $-6m>8.676\cdot10^{-6}$. This exceeds five times the original positive deficit budget $Z=D+V_{\rm sl}<1.735\cdot10^{-6}$. This identity applies to independent group optimizations with the stated defender access and prices. Splitting the defender price or restricting the defender coordinates separately changes the group objectives. Cross-group interactions in the simultaneous objective still require their own analysis.

## Recentring the simultaneous share

Let $G$ denote the optimized value at the fixed five-shell attack above the original reference. Ledger 4.57e gives $G>6.13\cdot10^{-7}$. Using the optimized finite-spike reference increases this gain by $r=-m$. It also increases the available deficit by $r$. At the diffuse point $c=0$, the base branches are independent of the remote variable and both defender fields have conditional mean zero given the visible variable and bath. Conditional Jensen and the nonnegative price make zero a diffuse minimizer at every candidate scale. The diffuse envelope and its scale slack consequently stay the same.

The recentered share satisfies
\[
 \frac{G+r}{Z+r}>
 \frac{6.13\cdot10^{-7}+1.446\cdot10^{-6}}{1.735\cdot10^{-6}+1.446\cdot10^{-6}}
 =\frac{2059}{3181}>0.647.
\]
Indeed the function $(6.13\cdot10^{-7}+r)/(1.735\cdot10^{-6}+r)$ increases for $r\ge0$. This rules out the proposed $7/20$ simultaneous cap under this reference convention as well. The [H22 witness](../ga1-group-witness-codex-062a/PROOF.md) treats the recentered seven-group sum. [Row 4.57h](../ga1-original-group-share-codex-062a/PROOF.md) gives the group sum against the original deficit with the baseline counted once. The separate Stage 0 theta gate remains open.
