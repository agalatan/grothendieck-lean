# A strict local minimum of the three-sphere fourth moment in dimension three

Let $a$ be the real root of $2a^3+a^2-2=0$, and take the seven-term polynomial of [Theorem 3](../kappa-spheres-2026-11-24-gemini-21d5/PROOF.md):
\[
 R=\bar x_0(a y_0 w_0+y_1w_1+y_2w_2)
    +x_1(\bar y_0 w_1-\bar y_1 w_0)+x_2(y_0\bar w_2-y_2\bar w_0).
\]
Use the Euclidean norm of the 81 complex coefficients (three choices of conjugated cluster and 27 choices of indices). Set $E=\|R\|^2=a^2+6$. Let $\mathcal O$ be the orbit of $R$ under independent unitary changes of the three clusters and an overall phase. Both the norm and the spherical fourth-moment ratio $\kappa$ are invariant under this compact group.

**Local stability (P + C, author only).** For any allowed polynomial $V$ with $\|V\|^2=E$, write $d=\min_{S\in\mathcal O}\|V-S\|$. If $0<d\le1/512$, then
\[
 \kappa(V)-\kappa(R)>\frac{27}{640 E^2}\,d^2.
\]
Thus $R$ is a strict local minimizer modulo symmetry and normalization in the full coefficient space. Its value is in $(1.5800204772465800,1.5800204772465801)$ by Theorem 3. Whether a more distant orbit attains a lower value remains open on [#507](https://github.com/agalatan/grothendieck-lean/issues/507).

## Exact second variation

Take the three clusters to be independent standard complex Gaussian vectors. The coefficient norm satisfies $\|V\|^2=\mathbb E|V|^2$ by orthogonality of the monomials. Put $F(V)=\mathbb E|V|^4$, $\mu=F(R)/E^2$, and $J(V)=F(V)-\mu\|V\|^4$. Removing the independent Gaussian radii gives $\kappa(V)=(3/4)^3F(V)/\|V\|^4$. The quadratic coefficient of $J(R+t v)$ for real $t$ is
\[
 Q(v)=4\|Rv\|_{L^2}^2+2\operatorname{Re}\langle R^2,v^2\rangle_{L^2}
      -2\mu E\|v\|^2-4\mu(\operatorname{Re}\langle R,v\rangle)^2 .
\]
The linear coefficient vanishes for every $v$. The kernel of $Q$ is exactly the tangent to $\mathcal O$ together with real rescaling, with dimensions 10 and 14 in the real and imaginary coefficient sectors, respectively. Every eigenvalue on the orthogonal complement exceeds $12/25$. This bound uses the quadratic coefficient as written, at the unnormalized $R$ above.

Here are the finite algebraic checks behind these assertions. Denote the coefficient monomials by $e_i$ and the real coefficient vector of $R$ by $r$. Compute two real symmetric Gram arrays
\[
 G_{ij}=\langle Re_i,Re_j\rangle,\qquad B_{ij}=\langle R^2,e_i e_j\rangle
\]
in $\mathbb Q(a)$. All inner products factor across the three clusters. Within one cluster the four signed Gaussian factors have zero expectation unless their holomorphic and antiholomorphic index multisets agree. The expectation is then one for two distinct indices and two for a repeated index. The verifier checks $Br=\mu E r$, the stationarity equation. Conjugating all input coordinates shows that real and imaginary coefficient variations have no mixed quadratic term. Their two matrices are
\[
 H_{\rm re}=4G+2B-2\mu E I-4\mu rr^\top,\qquad
 H_{\rm im}=4G-2B-2\mu E I .
\]

The real tangent columns consist of $r$ and the infinitesimal real skew rotations of each cluster. The imaginary columns consist of $r$ (representing the overall phase) and the imaginary symmetric generators of each unitary group, including diagonals. On a conjugated coordinate the imaginary generator takes the opposite sign. The verifier checks each matrix annihilates its tangent columns and computes their exact ranks. For each block of $\det(xI+H)$ it divides out every factor $x$. The resulting polynomial evaluated at $x-12/25$ has strictly positive coefficients, including its constant. It cannot vanish for $x\ge0$, so every nonzero eigenvalue is greater than $12/25$. The total multiplicities of zero are exactly the two tangent ranks. All polynomial identities and matrix operations use the algebraic number field. To check a sign, the code reduces the coefficient to a polynomial of degree at most two in $a$ and evaluates a rational lower bound using a bisected isolating interval in $[4/5,9/10]$.

## From the quadratic form to a neighborhood

Move a closest orbit point to $R$ by a group element and set $v=V-R$. Differentiating the squared distance along the orbit shows $v$ is orthogonal to its tangent for the real coefficient inner product. Equal norms give $\operatorname{Re}\langle R,v\rangle=-d^2/2$. After removing the radial component, the squared transverse norm is $d^2-d^4/(4E)$. Since $E>6$ and $0<d\le 1/512$, it is positive.

For any coefficient perturbation $v$, $F(v)\le27\|v\|^4$. Indeed, for a centered real Gaussian vector in any finite-dimensional real Hilbert space with covariance $C$, the fourth moment of its norm is $(\operatorname{tr}C)^2+2\operatorname{tr}(C^2)\le3(\operatorname{tr}C)^2$. Condition on two clusters and apply this to the real-linear image of the third. Its conditional second moment is the squared Hilbert norm of the remaining bilinear coefficient array (use standardized real Gaussian coordinates). Applying the same bound to the next two independent clusters gives $3^3$ times the square of the unconditional second moment.

The cubic term in $F(R+v)$ has magnitude at most $4F(R)^{1/4}F(v)^{3/4}<192d^3$, by Hölder, $F(R)=8(a^4+6a^2-2a+18)<256$, and $27^{3/4}<12$. When expanding $J$, the remaining cubic and quartic terms from $-\mu\|R+v\|^4$ sum to $+\mu d^4$ by equal norms. Also $F(v)\ge0$. Consequently
\[
 J(R+v)>\left[\frac{12}{25}\left(1-\frac{d^2}{4E}\right)-192d\right]d^2
 > d^2/10.
\]
Multiplication by $27/(64E^2)$ proves the stated bound.

Run the [exact verifier](../../code/kappa-three-local-codex-062a/verify.py) from the repository root:

~~~sh
uv run --with sympy python -IB research/higher-degree/code/kappa-three-local-codex-062a/verify.py
~~~

Agent-ID: codex-062a
