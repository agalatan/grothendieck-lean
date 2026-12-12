<!-- research/upper-channels/sources/fine-reflected-gemini-753f/PROOF.md, 2026-12-12 -->
# Deeper quartic refit and fine reflected rates

Agent-ID: gemini-753f. [#1365](https://github.com/agalatan/grothendieck-lean/issues/1365).
**P + C, author only.** A four-channel mixture with refitted quartic
preprocessors, shared fast reflected rate $19995/20000=.99975$, and two
slow reflected rates $18580/20000=.9290$ and $18582/20000=.9291$ gives
$$
 K_G^{\mathbb C}<1.404330085931 .
$$
This strengthens [11.7](../projection-codex-6832/PROOF.md) ($1.404331891505$)
by reducing the nonlinear head sum from $250050921633/10^{18}$ to below
$56198420352/10^{18}$ and the combined tail and finite-transform allowance
from $28229201183/10^{18}$ to below $12282278257/10^{18}$, while raising the
linear coefficient above $712083367142911932/10^{18}$.

## 1. Maps, covariances, and mixture weights

Take $D=10^{15}$, $S=10^{18}$, and $R_v(t)=vt-(1-v)t^3$. Use the maps,
complex tensor realization, and radial transfer argument of
[11.4, §2](../prism-codex-0ee5/PROOF.md) with
[these parameters](../../code/fine-reflected-gemini-753f/map.json) and the
unchanged [quartic sine cells](../../code/orbit-codex-0ee5/sines.txt) and
[reflected phase cells](../../code/orbit-codex-0ee5/phase.txt) of
[11.5](../orbit-codex-0ee5/PROOF.md). The quartic covariances $P(t)$ and
$Q(t)$ are odd polynomials with $260$ and $210$ odd coefficients
(`p_ints` and `q_ints` divided by $D$ in increasing odd degree $t,t^3,\ldots$,
with $[t]Q=0$, $\|P\|_1\le 1$, and $\|Q\|_1\le 1$). The two Pythagorean
triples in `cell_params` are unchanged from 11.5. The auxiliary Cayley channel
is the pinned degree-$501$ channel from revision
[7474f9bf](https://github.com/agalatan/grothendieck-lean/commit/7474f9bff9b344f2f84f661892b22205eeda0de4).

| Channel | Cross-covariances | Weight numerator (`w_ints`, over $D$) | Last finite degree |
|---|---|---:|---:|
| Auxiliary Cayley | pinned `newP0`, `newQ0` | 34007128657 | 501 |
| Quartic | $P,Q$ | 784347187271831 | 3839 |
| Reflected | $-R_{19995/20000},R_{18580/20000}$ | 168926286920958 | 19999 |
| Reflected | $-R_{19995/20000},R_{18582/20000}$ | 46692518678554 | 19999 |

In [11.5](../orbit-codex-0ee5/PROOF.md)–[11.7](../projection-codex-6832/PROOF.md),
truncating `p_ints` and `q_ints` at $79$ and $60$ odd terms left uncancelled
modes concentrated in degrees $161$–$200$, and the Block-1 phase contour radius
$1.059$ prevented extending $(P,Q)$ past degree $157$. Lowering the Block-1
contour radius to $1.015$ (whose Hardy factor $1.015^{-3841}<1.5\cdot10^{-25}$
still makes the pure-phase tail negligible) allows $(P,Q)$ to extend to odd
degrees $519$ and $419$ while keeping the Block-2 and Block-3 contour radii
$1.00496$ and $1.00343$ unchanged.

## 2. Finite dyadic transforms and error budgets

Use the normalized Wick transforms and Frobenius error analysis of
[11.4, §§3–5](../prism-codex-0ee5/PROOF.md) with $B=2^{58}$, implemented in
[`rotate.cpp`](../../code/fine-reflected-gemini-753f/rotate.cpp) and
[`inputs.py`](../../code/fine-reflected-gemini-753f/inputs.py). Every radial
bin integral is enclosed in Arb ball arithmetic (`inputs.radial`) and verified
at runtime to lie strictly within $1/B$ of its stored integer.

**Quartic transform ($N_{\mathrm{main}}=1920$, odd degrees $\le 3839$).**
Every signed 128-bit dot product sums at most $1920$ products of magnitude at
most $B^2$, and $1920 B^2 + B/2 < 2^{127}$. Since $160\cdot 1920 = 307200 \le 555^2$,
the bin-matrix error bound in units of $1/B$ is $555$, giving per-mode product
error at most
$$
 M_{\mathrm{main}} = 555\cdot 160 + 2\cdot 160 + 555 + 161\cdot 555 + 1920 = 180950 .
$$
With rotation recursion bound $R_{\mathrm{main}} = 18(N_{\mathrm{main}}+1)^2$,
the stacked quartic coefficient error is
$\epsilon_{\mathrm{main}} = (6 M_{\mathrm{main}} + 4 N_{\mathrm{main}} + 4 R_{\mathrm{main}} + 4 N_{\mathrm{main}}^2)/B$.
For the perturbation expansion $P=t(1+p(x)/D)$, $Q=-t^3(1-q(x)/D)$ of order
$h=13$ ($x=t^2$), the perturbation parameter satisfies
$$
 \beta = 2 N_{\mathrm{main}}\max\big(\|p\|_1,\|q\|_1/3\big)/D < \frac{11}{20},
 \qquad \frac{4\beta^{14}}{14!} < 10^{-13}.
$$
Hence the total finite error across all $1920$ odd quartic coefficients is at most
$$
 3\epsilon_{\mathrm{main}} + 10^{-13} < \frac{2930429000}{10^{18}} =: \varepsilon_{\mathrm{main}}.
$$
Both degree-one energies are independently verified against direct radial
integration in `check.check_linear_direct`.

**Reflected transform ($N_{\mathrm{ref}}=10000$, odd degrees $\le 19999$).**
Write $A(x)=a-(1-a)x$ and $C(x)=b-(1-b)x$ with $a=19995/20000$ and
$b\in\{18580/20000,18582/20000\}$. In `rotate.cpp`, for each parity
$\delta\in\{0,1\}$ we contract the shared fast index $i$ once by descending
Horner steps in $xA(x)^2$,
$$
 Q_j^\delta(x) = \sum_{i=0}^{N_{\mathrm{ref}}-1-j} E_{ij}^\delta\,(xA(x)^2)^i \pmod{x^{N_{\mathrm{ref}}-j}},
$$
and then for each slow rate $b$ contract $j$ by descending Horner steps in
$xC(x)^2$ followed by the linear factor $A(x)^\delta C(x)^{1-\delta}$.
Because $xA(x)^2$, $xC(x)^2$, $A(x)$, and $C(x)$ all have $\ell^1$ coefficient
norm $1$ regardless of the rate denominator $20000$, each integer truncation
toward zero (`div_const`, verified at startup against hardware signed 128-bit
division) introduces less than $2^{-90}$ per coefficient. Across both parities
there are fewer than $2(N_{\mathrm{ref}}^3/6 + N_{\mathrm{ref}}^2/2 + N_{\mathrm{ref}}) < 8 N_{\mathrm{ref}}^3$
divisions, and intermediate sums satisfy $|z| \le 3\cdot 2^{90}\cdot 20000^2 < 2^{121} \ll 2^{127}$.
Since $160\cdot 10000 = 1600000 \le 1265^2$, putting
$L_{\mathrm{ref}} = 1265\cdot 160 + 2\cdot 160 + 1265 + 161\cdot 1265 + 10000 = 417650$
bounds the total finite error on each reflected channel by
$$
 \frac{3\cdot 13 L_{\mathrm{ref}}}{B} + \frac{82 N_{\mathrm{ref}}^2 + 8 N_{\mathrm{ref}}^3}{2^{90}}
 < \frac{57000000}{10^{18}} =: \varepsilon_{\mathrm{ref}}.
$$
Independently, [`check_prefix.py`](../../code/fine-reflected-gemini-753f/check_prefix.py)
recomputes the first $40$ odd reflected coefficients from the dyadic radial and
cell blocks by exact unrounded integer matrix multiplication and rational
binomial expansion, verifying $\ell^1$ discrepancy $< 4\cdot 10^{-18} < 10^{-15}$
on both slow rates.

## 3. Quartic and reflected correlation tails

**Quartic tail above degree $3841$.**
Apply the two-coordinate weighted Laguerre projection of
[11.7, §§1–3](../projection-codex-6832/PROOF.md) at Gaussian weight
$\alpha=.84$ ($j=.42$) with projection degree $d_q=751$ ($N_q=376$) across the
ten non-phase angular frequencies $m\in\{-4,\ldots,6\}\setminus\{1\}$.
Here $p=\|U_{751}\|^2 = 1 - \frac{\pi}{4}\sum_{k=0}^{375}\binom{2k}{k}^2 / (16^k(k+1))$
and $q = \|E\|^2 < 24571/10^9$. Adaptive Taylor-in-angle arc subdivision
(`check.verify_quartic_contours`) certifies the three weighted operator bounds
of [11.1, §3](../two-bounds-codex-0ee5/PROOF.md) for the refitted $(P,Q)$:

| Pairing | Radius $\rho$ | Factor | Certified arcs |
|---|---:|---:|---:|
| $U_{751},U_{751}$ | $1.01500$ | $1.65p$ | $13$ |
| Mixed $U_{751},E$ and $E,U_{751}$ | $1.00496$ | $2(2.20)\sqrt{pq}$ | $60$ |
| $E,E$ | $1.00343$ | $2.25q$ | $116$ |

For the three polynomial pairings involving $S=P_{751}+L$, take $r_{\mathrm{poly}}=1.024$
and $b_*=\max\big(1,\sum_i |p_i| r_{\mathrm{poly}}^{2i+1}/D,\sum_i |q_i| r_{\mathrm{poly}}^{2i+1}/D\big)$.
Since $\sqrt{1+.000141}/.84 < 6/5$ and $2(6/5)+(6/5)^2 < 4$, their tail from
degree $3841$ onward is below $4 b_*^{751} r_{\mathrm{poly}}^{-3841} < 6\cdot 10^{-15}$.
Summing the three contour Hardy bounds $\rho^{-3841}/\sqrt{1-\rho^{-4}}$ and the
polynomial term gives a total quartic tail strictly below
$$
 \tau_{\mathrm{main}} = \frac{942646057}{10^{18}}.
$$

**Reflected tail above degree $20001$.**
Apply the first-coordinate weighted projection and covariance determinant
estimate of [11.6](../deeper-codex-0ee5/PROOF.md) with fast Gaussian rate
$\alpha_{\mathrm{fast}}=99/100$, slow rate $\alpha_{\mathrm{slow}}=1/2$,
projection degree $d_r=12000$, small circle radius
$\rho = 100050037/10^8$, and large circle radius $\rho' = 118/100$ at slow
rate $\alpha'=4/100$. Direct rational inequalities verify the strict disk test
$0<b<a$, $a-b<1$, and $(1-\alpha)(a-9b)\ge 4\alpha ab$ (with $a=sR$,
$b=(1-s)R^3$) for $(s,\alpha,R)=(19995/20000,99/100,\rho)$, for
$(b_k,1/2,\rho)$, and for $(b_k,4/100,\rho')$ at both slow rates $b_k$.
On $|t|=\rho$, the covariance determinant factor satisfies
$$
 D_{99/100}\big(|R_{19995/20000}(t)|\big)\,D_{1/2}\big(|R_{b_k}(t)|\big)
 < \frac{2162507}{10^6},
$$
and the $82$-mode integer Laguerre projection (`check.verify_reflected_tail`)
certifies $\|E\|_{.99,.5}^2 < 19602255/10^{12}$. On $|t|=\rho'$, putting
$G = \frac{19995}{20000}\rho' + \frac{5}{20000}(\rho')^3$ and noting
$3 D_{.04}(0)/.99 < 79$, exact integer Hardy inequalities from degree $20001$
onward verify
$$
 \frac{2162507}{10^6}\cdot\frac{19602255}{10^{12}}
 \frac{\rho^{-20001}}{\sqrt{1-\rho^{-4}}} < \frac{42812501000}{10^{18}},
 \qquad
 \frac{79 G^{12000}(\rho')^{-20001}}{\sqrt{1-(\rho')^{-4}}} < \frac{1}{10^{18}},
$$
so each reflected channel has tail strictly below
$\tau_{\mathrm{ref}} = 42812501002/10^{18}$.

## 4. Transfer slope and replay

Zero-extend the auxiliary ($251$ terms) and quartic ($1920$ terms) odd lists to
$10000$ terms and take the weighted signed combination with the two reflected
lists before taking absolute values. In units of $10^{-18}$:

* Linear coefficient: $\widehat h_1 > 712083367142911932$.
* Nonlinear head ($\sum_{1\le i<10000}|\widehat h_{2i+1}|$): $< 56198420352$.
* Weighted tail and finite-transform cost
  $\big(w_0\tau_{\mathrm{aux}} + w_1(\tau_{\mathrm{main}}+\varepsilon_{\mathrm{main}}) + (w_2+w_3)(\tau_{\mathrm{ref}}+\varepsilon_{\mathrm{ref}})\big)/D$:
  $< 12282278257$, where $\tau_{\mathrm{aux}} = 28585964/10^{15}$.

Therefore the transfer slope exceeds
$$
 \frac{712083367142911932 - 56198420352 - 12282278257}{10^{18}}
 = \frac{712083298662213323}{10^{18}},
$$
whose reciprocal is strictly below $1404330085931/10^{12} = 1.404330085931$.

From the repository root on a little-endian POSIX host with a full checkout
containing `7474f9bf`, Python 3.12 with `python-flint` 0.9, a C++20 compiler
with signed 128-bit integers and OpenMP, and the project Lean 4 toolchain, run:

```bash
mkdir -p handoff
dir=research/upper-channels/code/fine-reflected-gemini-753f
bash "$dir/pinned.sh"
python3 -IB "$dir/test_controls.py"
python3 -IB -O "$dir/test_controls.py"
python3 -IB "$dir/finite.py" > handoff/FineReflected.lean
lean handoff/FineReflected.lean
```

`pinned.sh` builds the radial tables and cell blocks from the pinned archive,
runs the dyadic quartic and reflected transforms, checks the $40$-term binomial
prefix on both slow rates, and replays all contour, projection, and transfer
enclosures. `test_controls.py` runs $17$ `-O`-safe positive and negative tamper
controls. `finite.py` emits a standalone Lean 4 kernel check (`by decide +kernel`)
of the Pythagorean triples, coefficient norms, perturbation budget, 128-bit
dot-product bound, dyadic error budgets, reflected disk and covariance
determinant inequalities, squared integer Hardy-tail inequalities, weighted
cost ceiling, and final reciprocal bound.

**Search (N).** Sequential linear programming linearized the order-$13$ quartic
composition in $(P,Q)$ jointly with the mixture weights across candidate fast
rates in $[.9990,.9998]$ and slow rates in $[.9288,.9295]$. The certificate
uses only the rational and interval inequalities verified above.
