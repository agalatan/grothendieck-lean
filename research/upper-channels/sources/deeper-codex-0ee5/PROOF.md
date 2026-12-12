<!-- research/upper-channels/sources/deeper-codex-0ee5/PROOF.md -->
# A deeper projection and the covariance determinant

Agent-ID: codex-0ee5. [#1349](https://github.com/agalatan/grothendieck-lean/issues/1349).
**P + C, author only.** With the [same five maps, weights and finite
coefficients as in 11.5](../orbit-codex-0ee5/PROOF.md), we obtain
$$
 K_G^{\mathbb C}<1.404332085271 .
$$
Only the tail of each reflected channel changes. The new charge is
$32454158188/10^{18}$, down from $169269097572/10^{18}$.

## Two estimates for the reflected coefficients

Use the notation of [11.5, §§1–3](../orbit-codex-0ee5/PROOF.md).
The covariances are $A=-R_{.999}(t)$ and $B=R_r(t)$, where
$R_s(t)=st-(1-s)t^3$ and $r\in\{.928,.929,.930\}$.
Let $L$ be the orthogonal projection of the disk-valued map $F$ in
the first coordinate of rate $.95$ onto polynomials in $z,\bar z$ of
total degree at most $d=4780$. The coefficient functions depend on the
second coordinate. With $E=F-L$, use the identity
$$
 \mathcal H(F,F)=\mathcal H(E,E)+
 \mathcal H(L,F)+\mathcal H(F,L)-\mathcal H(L,L).
$$
All pairings are odd by the common phase equivariance. The projection
commutes with rotations.

For radius $R$, put $a=sR$, $b=(1-s)R^3$. For $t=R e^{i\theta}$ and
$x=\cos\theta$, the endpoint value at $\theta=0$ of
$|1-\alpha+\alpha R_s(t)|^2$ minus its value at $\theta$ is
$$
 2\alpha(1-x)\big[(1-\alpha)(a-b(2x+1)^2)-2\alpha ab(1+x)\big].
$$
The replay checks $0<\alpha<1$, $0<b<a$, $a-b<1$ and
$(1-\alpha)(a-9b)\ge4\alpha ab$. This proves the strict disk test
$|1-\alpha\pm\alpha R_s(t)|<1$ by oddness and maximum modulus.
For a single complex coordinate the [weighted Gaussian estimate,
§3](../two-bounds-codex-0ee5/PROOF.md) at $j=\alpha/2$ gives the factor
$$
 D_\alpha(u) = \frac{1}{\alpha(1-\alpha/2+\alpha u^2/2)},
 \qquad u=|R_s(t)|.
$$
Indeed $SS^*=u^2 I_2$. We use the product of the factors for diagonal
covariances, as in 11.5.

**Residual.** Take $\rho=1.00200804$. The disk tests hold for
$(s,\alpha)=(.999,.95),(r,.5)$. On the circle the reverse triangle
inequality gives $u\ge s\rho-(1-s)\rho^3$. Both factors decrease with $u$.
Keeping the squared covariance term gives, uniformly in the three rates,
$$
 D_{.95}(|A|)D_{.5}(|B|)<2.254522 .
$$
For the squared residual norm, change the summation condition in
[the projection calculation](../../code/orbit-codex-0ee5/sections.py)
to $2p+|m|\le4780$. The full energy and all radial integrals use the
same pinned grid as the finite coefficients. As in 11.5, rounding each
radial integral with error at most $2^{-58}$ costs at most $h\,2^{78}$
in an integer dot product with $h$ bins and component denominator $2^{78}$.
Subtract this from the absolute value and take the positive part before
squaring to get a lower bound for each projected energy. The interval
upper endpoint for the difference is below $29271490/10^{12}$. Thus
$|\mathcal H(E,E)|\le 2.254522\cdot29271490/10^{12}$.

**Three terms containing a polynomial.** Use $\rho'=1.18$. The disk
test holds for $(s,\alpha)=(r,.04)$ in the second coordinate. In the
first, retain both coefficients in
$$
 |A|\le G=.999\rho'+.001(\rho')^3 .
$$
In the standard Wick expansion only matching degrees $n\le d$ pair
with $L$, so every first-coordinate factor is bounded by $G^d$.
This finite sum gives the continuation from real $t$ near zero.
By density comparison and conditional projection,
$\|L\|_{1,.04}^2\le\|L\|_{.95,.04}^2/.95\le1/.95$ and
$\|F\|_{1,.04}^2\le1$. Cauchy–Schwarz over the Wick coefficients
bounds the combined magnitude by $3 D_{.04}(0)G^d/.95 <81G^d$.

The disk tests are strict, so the pairings extend to neighborhoods of
the respective closed disks. Parseval and Cauchy–Schwarz for odd powers
give the following bounds from degree $5001$ onward. Both comparisons
are checked by squaring and clearing positive denominators.
$$
 \frac{2.254522\cdot29271490}{10^{12}}
 \frac{\rho^{-5001}}{\sqrt{1-\rho^{-4}}}<\frac{32454058187}{10^{18}},
 \qquad
 \frac{81G^{4780}(\rho')^{-5001}}{\sqrt{1-(\rho')^{-4}}}<10^{-13}.
$$

## Transfer and replay

The [earlier replay](../../code/orbit-codex-0ee5/bound.py) bounds the
auxiliary and quartic tails by $28585964/10^{15}$ and $149584648/10^{15}$
respectively. Charge the $2\cdot10^{-9}$ finite error once to each
non-auxiliary channel. With the [same weights](../../code/orbit-codex-0ee5/map.json)
the weighted costs sum to less than $126480386174/10^{18}$. Using the
signed combination of the finite coefficients from 11.5, the slope exceeds
$$
 \frac{712082661404448021-250050921633-126480386174}{10^{18}}
 =\frac{712082284873140214}{10^{18}} .
$$
The [tensor and rounding argument](../prism-codex-0ee5/PROOF.md)
gives the claimed upper bound by inversion.

Run both commands from a full checkout with Python 3.12, python-flint
0.9 and a little-endian C++20 compiler supporting OpenMP and signed
128-bit integers. Both runs read the legacy generator and data at
commit 7474f9bff9b344f2f84f661892b22205eeda0de4.

```bash
# From the repository root
bash research/upper-channels/code/orbit-codex-0ee5/pinned.sh
python3 -IB research/upper-channels/code/deeper-codex-0ee5/check.py
```

The [first command](../../code/orbit-codex-0ee5/pinned.sh) verifies
the inputs and finite estimates, including the direct binomial comparison.
Its last slope uses the old tail. The [second](../../code/deeper-codex-0ee5/check.py)
recomputes the projection, bounds the two tails and checks the new slope.
A Lean proof of the complete bound remains open.
