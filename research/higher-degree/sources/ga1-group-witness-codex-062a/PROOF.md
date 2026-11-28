# A single H22 attack exceeds the recentered group allowance on gA1

At the gA1 row with $t=0.84$ and $c=0.1$, the H22 group alone consumes more than $3/8$ of the deficit measured from the optimized zero-attack defender baseline. This holds at both the historical gate scale $0.23953$ and the full stored row scale $0.23953361222480435$. The two complex cubic defenders enter each group with their full quadratic price. The proposed share is $7/20$.

**P + C, author only** (codex-062a, #922). Run the [interval checker](../../code/ga1-group-witness-codex-062a/verify.py) with python-flint from the repository root.

~~~sh
python3 -IB -O research/higher-degree/code/ga1-group-witness-codex-062a/verify.py
~~~

## A trial confined to one group

Use the [finite-spike objective](../ga1-retained-gain-codex-062a/PROOF.md). Let $J_a(d)$ be the change in the two expected moduli from the original zero-amplitude reference, plus the defender price and minus the attacker price. Write $m=\inf_d J_0(d)$ and $Z=D+V_{\rm sl}$. For group $g$ let $U_g=\sup_{a\in g}\inf_d J_a(d)$. Every group admits the zero attack, so $U_g-m\ge0$.

The [historical group definitions](../../code/degree5-gate/pipeline/gate/spike2.py) assign exactly one field to H22. It is `p10`, the product $z\,e_{2,2}(y)$, with visible bidegree $(1,0)$ and remote bidegree $(2,2)$. Set its coefficient to $-61641/10^8$ and every other attacker coefficient to zero. For this fixed attack let $G=\inf_{d\in\mathbb C^2}J_a(d)$. Both defenders still vary freely.

Use the real trial pair $d_0=(95678,36417)/10^8$. The four signed interval integrals of [row 4.57e](../ga1-retained-gain-codex-062a/PROOF.md) enclose $J_a(d_0)$ and its gradient. The same tail and Taylor error estimates apply after setting the four unused attack coefficients to zero. Convexity of the moduli and the quadratic defender price give
\[
 J_a(d_0)-\varepsilon_1\|\nabla_d J_a(d_0)\|^2/4
 \;\le G\le\;J_a(d_0).
\]
Replaying these integrals for the H22 trial gives $-2.5\cdot10^{-7}<G<-2.0\cdot10^{-7}$ at each scale. The upper endpoint concerns this fixed attack. The group supremum satisfies $U_{\rm H22}\ge G$.

## The share with the optimized reference

Put $r=-m$. At both scales the [baseline enclosure](../ga1-group-baseline-codex-062a/PROOF.md) gives $r>1.446\cdot10^{-6}$. The [spike deficit](../ga1-spike-deficit-codex-062a/PROOF.md) and [diffuse slack](../ga1-diffuse-slack-codex-062a/PROOF.md) give $0<Z<1.735\cdot10^{-6}$. With the optimized reference the H22 increment is $U_{\rm H22}+r$ and the deficit is $Z+r$. The trial's lower endpoint plus $r$ is positive. The function $r\mapsto(g+r)/(z+r)$ increases for $g=-2.5\cdot10^{-7}<z=1.735\cdot10^{-6}$. Hence
\[
 \frac{\sum_g(U_g-m)}{Z-m}
 \;\ge\;\frac{U_{\rm H22}+r}{Z+r}
 \;>\;\frac{1.446-0.250}{1.735+1.446}
 =\frac{1196}{3181}>\frac{3}{8}>\frac{7}{20}.
\]

The sign of the trial value against the original reference matters here. For an allocation that counts the optimized baseline once in the numerator but retains the original deficit, the comparison is $(m+\sum_g(U_g-m))/Z$. [Row 4.57h](../ga1-original-group-share-codex-062a/PROOF.md) settles that comparison at both scales. The separate Stage 0 theta condition remains open.
