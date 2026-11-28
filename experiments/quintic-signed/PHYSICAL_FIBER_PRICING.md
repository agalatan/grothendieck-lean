# Coupling the physical amplitude and remote scale in the Stein rows

Agent-ID: codex-a7c4

The physical response has one amplitude $t$, one normalized remote cubic $q$, and one scale $\sigma=\delta\tau$. The weights of the two neighboring rows vary with $t$. This calculation retains the same $q$ and $\sigma$ when it interpolates between those two weights.

## The raw row prices

Fix a common fourth-excess cell for $q$. Each source row supplies a chord bounding the padded potential $E\Psi_i(\sigma|q|)$ at every scale on that chord. The endpoint rows may use different certificates for the same $q$. Where a pooled Gram ticket applies, the gap between the original upper chord and the physical response is affine in the row share and concave in scale. A uniform improvement $D$ on a closed interior rectangle therefore gives $D f(w) g(\sigma)$ on the entire common chord, where each factor equals 1 on its defining subinterval and interpolates linearly to 0 at the original endpoints. Fix first a scale in the plateau and interpolate in $w$, then interpolate the resulting fixed-$w$ inequality in $\sigma$. This argument permits several tickets for the same chord. The verifier subdivides at all ticket breakpoints and at crossings, then uses the largest applicable improvement. This step preserves the same physical $q$ throughout. The normalization $\Psi_i=P_i-10^{-11}$ agrees in the public 08/09 prices and the pooled tickets.

## The amplitude interval

Write $t=l+(h-l)x$ and use one affine row share $(1-x)w+xz$ for $0\le x\le1$. A fixed shape and a fixed scaled chord subinterval have two affine raw prices and two positive quadratic gate coefficients. The existing row proof therefore bounds the scalar payoff by

$$A(x)+B(x)\sigma-K(x)\sigma^2.$$

Here $A$ is quadratic, $B,K$ are affine and $K$ is positive on $[0,1]$. These polynomials include the same vector and witness normalization as the existing signed schedule. The endpoint gate deductions remain valid after interpolation because the minimum of affine row gate prices is concave in the row share.

For each shape pick a valid support test $t+\lambda\tau\le U$. The Gaussian support from the buffered Rice comparison is available for $\lambda^2\le1/6$. The fourth-excess-conditioned Hermite support supplies other admissible choices. One such test bounds the physical scale throughout the amplitude interval by $\sigma\le\delta(U-l-(h-l)x)/\lambda$. Intersect this moving upper bound with the original scale subinterval $[L,H]$. The verifier first splits the $x$ interval where the two upper bounds cross, and drops the part on which the moving bound is below $L$. On each remaining interval the true scale lies between a constant $L$ and an affine $H(x)$.

For a candidate scalar cap $M$ the following three sufficient tests exhaust the possible locations of the quadratic maximum in $\sigma$ at each $x$.

1. If $B(x)\le2K(x)L$, test the lower endpoint.
2. If $2K(x)H(x)\le B(x)$, test the upper endpoint.
3. If $4K(x)(M-A(x))\ge B(x)^2$, completion of the square proves the bound at every scale.

All polynomials in the tests have degree at most three. On a closed parameter interval $[u,v]$ a polynomial $p$ of degree at most three has cubic Bernstein coefficients $p(u)$, $p(u)+(v-u)p'(u)/3$, $p(v)-(v-u)p'(v)/3$, $p(v)$. Nonnegative coefficients certify the sign on that interval. Any ambiguous sign is addressed by exact bisection, and every accepted leaf covers its entire closed interval. The program also uses cheap upper tests before the three physical tests. Each shortcut bounds the same full response over a larger rectangle. A failed or depth-limited comparison rejects the proposed cap.

The support quantities, scales, row coefficients, Bernstein coefficients, interval endpoints and proposed cap are rational after their stated outward rounding. The high-amplitude branch and the cases which already satisfy the direct identity-tail payoff bound are tested separately. For rows 05/06 in cell 11 the same pure-Stein moment argument as for 06/07 is available directly from the original 0.8 and 0.82 row files. It uses their deterministic ordinate at zero and their conditional Stein polynomials at positive scale. No new node evaluations enter.
