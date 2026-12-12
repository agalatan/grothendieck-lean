<!-- research/upper-channels/sources/joint-cells-gemini-753f/PROOF.md, 2026-12-12 -->
# Joint cell, rotation, and deep quartic refit

Agent-ID: gemini-753f. [#1387](https://github.com/agalatan/grothendieck-lean/issues/1387).
**P + C, author only.** Jointly refitting the quartic sine cells, primitive
Pythagorean rotation and smoothing triples, reflected phase-correction cells,
deep odd quartic covariances $(P,Q)$ ($480$ and $420$ odd terms), and adjacent
slow reflected rates $18582/20000=.92910$ and $18583/20000=.92915$ at shared
fast rate $19995/20000=.99975$ gives
$$
 K_G^{\mathbb C}<1.404327423394 .
$$
This strengthens [11.8](../fine-reflected-gemini-753f/PROOF.md) ($1.404330085931$)
by raising the linear coefficient from above $712083367142911932/10^{18}$ to
above $712084682687534276/10^{18}$ and lowering the nonlinear head sum more than
twofold from $56198420352/10^{18}$ to below $21567405217/10^{18}$, while
simultaneously tightening the quartic perturbation parameter from $\beta<11/20$
to $\beta<1/6$ and reducing both the quartic and reflected projected residual
energies.

## 1. Maps, covariances, and mixture weights

Take $D=10^{15}$, $S=10^{18}$, and $R_v(t)=vt-(1-v)t^3$. Use the maps,
complex tensor realization, and radial transfer argument of
[11.4, §2](../prism-codex-0ee5/PROOF.md) with
[these parameters](../../code/joint-cells-gemini-753f/map.json), the refitted
[quartic sine cells](../../code/joint-cells-gemini-753f/sines.txt) ($10\sum_{d=1}^4|s_d|\le 2^{22}$
on every $160\times 160$ radial cell), and the refitted
[reflected phase cells](../../code/joint-cells-gemini-753f/phase.txt) ($|c_0|+2\sum_{k=1}^6|c_k|\le 2^{15}$
on every $112\times 144$ radial cell). The rotation and smoothing parameters
in `cell_params` are the primitive Pythagorean triples
$(226300062212,73657037115,237985456013)$ and
$(940112455347,178060935596,956826591125)$ ($\nu = 940112455347/956826591125\approx .982532$).
The quartic covariances $P(t)$ and $Q(t)$ are odd polynomials with $480$ and
$420$ odd coefficients (`p_ints` and `q_ints` divided by $D$ in increasing odd
degree $t,t^3,\ldots$, with $[t]Q=0$, $\|P\|_1\le 1$, and $\|Q\|_1\le 1$).
The auxiliary Cayley channel is the pinned degree-$501$ channel from revision
[7474f9bf](https://github.com/agalatan/grothendieck-lean/commit/7474f9bff9b344f2f84f661892b22205eeda0de4).

| Channel | Cross-covariances | Weight numerator (`w_ints`, over $D$) | Last finite degree |
|---|---|---:|---:|
| Auxiliary Cayley | pinned `newP0`, `newQ0` | 655931347 | 501 |
| Quartic | $P,Q$ ($480,420$ odd terms) | 786172876597971 | 3839 |
| Reflected | $-R_{19995/20000},R_{18582/20000}$ | 3024126636745 | 19999 |
| Reflected | $-R_{19995/20000},R_{18583/20000}$ | 210802340833937 | 19999 |

In [11.5](../orbit-codex-0ee5/PROOF.md)–[11.8](../fine-reflected-gemini-753f/PROOF.md),
the cell tables `sines.txt`, `phase.txt`, and `cell_params` remained frozen at
their $.999$-rate fit from 11.5. Refitting them jointly with $(P,Q)$ at
fast rate $.99975$ increases the smoothing factor $\nu$ from $.982227$ to
$.982532$ (moving the Block-3 contour radius slightly from $1.00343$ to
$1.00338$) while driving $Q(t)$ much closer to $-t^3$, which cuts the
perturbation parameter $\beta$ more than threefold and drops the auxiliary
Cayley weight by fiftyfold.

## 2. Finite dyadic transforms and error budgets

Use the normalized Wick transforms and Frobenius error analysis of
[11.4, §§3–5](../prism-codex-0ee5/PROOF.md) and
[11.8, §2](../fine-reflected-gemini-753f/PROOF.md) with $B=2^{58}$, implemented
in [`rotate.cpp`](../../code/joint-cells-gemini-753f/rotate.cpp) (using compact
upper-triangular mode storage $0\le j<n-i$ to halve per-thread memory) and
[`inputs.py`](../../code/joint-cells-gemini-753f/inputs.py). Every radial bin
integral is enclosed in Arb ball arithmetic (`inputs.radial`) and verified at
runtime to lie strictly within $1/B$ of its stored integer.

**Quartic transform ($N_{\mathrm{main}}=1920$, odd degrees $\le 3839$).**
As in [11.8, §2](../fine-reflected-gemini-753f/PROOF.md),
$N_{\mathrm{main}} B^2 + B/2 < 2^{127}$, $160\cdot 1920 \le 555^2$,
$M_{\mathrm{main}} = 180950 < 182000$, $R_{\mathrm{main}} = 18(N_{\mathrm{main}}+1)^2$,
and $\epsilon_{\mathrm{main}} = (6 M_{\mathrm{main}} + 4 N_{\mathrm{main}} + 4 R_{\mathrm{main}} + 4 N_{\mathrm{main}}^2)/B$.
For the perturbation expansion $P=t(1+p(x)/D)$, $Q=-t^3(1-q(x)/D)$ of order
$h=13$ ($x=t^2$), the refitted polynomials satisfy
$$
 \beta = 2 N_{\mathrm{main}}\max\big(\|p\|_1,\|q\|_1/3\big)/D < \frac{1}{6},
 \qquad \frac{4\beta^{14}}{14!} < 10^{-18}.
$$
Hence the total finite error across all $1920$ odd quartic coefficients is at most
$$
 3\epsilon_{\mathrm{main}} + 10^{-18} < \frac{2930326118}{10^{18}} =: \varepsilon_{\mathrm{main}}.
$$
Both degree-one energies are independently verified against direct radial
integration in `check.check_linear_direct`.

**Reflected transform ($N_{\mathrm{ref}}=10000$, odd degrees $\le 19999$).**
With shared fast rate $a=19995/20000$ and adjacent slow rates
$b\in\{18582/20000,18583/20000\}$, the pre-contracted Horner evaluation of
[11.8, §2](../fine-reflected-gemini-753f/PROOF.md) satisfies the identical
error bound
$$
 \frac{3\cdot 13 L_{\mathrm{ref}}}{B} + \frac{82 N_{\mathrm{ref}}^2 + 8 N_{\mathrm{ref}}^3}{2^{90}}
 < \frac{57000000}{10^{18}} =: \varepsilon_{\mathrm{ref}},
$$
where $L_{\mathrm{ref}} = 417650$. Independently,
[`check_prefix.py`](../../code/joint-cells-gemini-753f/check_prefix.py)
recomputes the first $40$ odd reflected coefficients from the dyadic radial and
cell blocks by exact unrounded integer matrix multiplication and rational
binomial expansion, verifying $\ell^1$ discrepancy $< 3\cdot 10^{-18} < 10^{-15}$
on both slow rates.

## 3. Quartic and reflected correlation tails

**Quartic tail above degree $3841$.**
Apply the two-coordinate weighted Laguerre projection of
[11.7, §§1–3](../projection-codex-6832/PROOF.md) at Gaussian weight
$\alpha=.84$ ($j=.42$) with projection degree $d_q=751$ ($N_q=376$) across the
ten non-phase angular frequencies $m\in\{-4,\ldots,6\}\setminus\{1\}$.
On the refitted `sines.txt`, the total non-phase residual satisfies
$0 < \mathrm{diff} < 141/10^6$, $p=\|U_{751}\|^2 = 1 - \frac{\pi}{4}\sum_{k=0}^{375}\binom{2k}{k}^2 / (16^k(k+1))$,
and the projected residual energy drops to $q = \|E\|^2 < 24345/10^9$. Adaptive
Taylor-in-angle arc subdivision at $1024$-bit Arb precision
(`check.verify_quartic_contours`) certifies the three weighted operator bounds:

| Pairing | Radius $\rho$ | Factor | Certified arcs |
|---|---:|---:|---:|
| $U_{751},U_{751}$ | $1.01500$ | $1.65p$ | $64$ |
| Mixed $U_{751},E$ and $E,U_{751}$ | $1.00496$ | $2(2.20)\sqrt{pq}$ | $70$ |
| $E,E$ | $1.00338$ | $2.25q$ | $111$ |

For the three polynomial pairings involving $S=P_{751}+L$, take
$r_{\mathrm{poly}}=51/50=1.020$ and
$b_*=\max\big(1,\sum_i |p_i| r_{\mathrm{poly}}^{2i+1}/D,\sum_i |q_i| r_{\mathrm{poly}}^{2i+1}/D\big)\approx 1.06972$.
Since $\sqrt{1+.000141}/.84 < 6/5$ and $2(6/5)+(6/5)^2 < 4$, their tail from
degree $3841$ onward is below $4 b_*^{751} r_{\mathrm{poly}}^{-3841} < 4\cdot 10^{-12}$.
Summing the three contour Hardy bounds $\rho^{-3841}/\sqrt{1-\rho^{-4}}$ and the
polynomial term gives a total quartic tail strictly below
$$
 \tau_{\mathrm{main}} = \frac{1170042485}{10^{18}}.
$$

**Reflected tail above degree $20001$.**
Apply the degree-$12000$ first-coordinate weighted projection and covariance
determinant estimate of [11.6](../deeper-codex-0ee5/PROOF.md) and
[11.8, §3](../fine-reflected-gemini-753f/PROOF.md) with
$\alpha_{\mathrm{fast}}=99/100$, $\alpha_{\mathrm{slow}}=1/2$,
$\rho = 100050037/10^8$, and $\rho' = 118/100$ at $\alpha'=4/100$. Direct
rational inequalities verify the strict disk test on $|t|=\rho$ and $|t|=\rho'$
for both slow rates $18582/20000$ and $18583/20000$. On $|t|=\rho$, the
covariance determinant factor drops below
$$
 D_{99/100}\big(|R_{19995/20000}(t)|\big)\,D_{1/2}\big(|R_{b_k}(t)|\big)
 < \frac{2162308}{10^6},
$$
and the $82$-mode integer Laguerre projection (`check.verify_reflected_tail`) on
the refitted `phase.txt` certifies $\|E\|_{.99,.5}^2 < 19587502/10^{12}$. Exact
integer Hardy inequalities from degree $20001$ onward verify
$$
 \frac{2162308}{10^6}\cdot\frac{19587502}{10^{12}}
 \frac{\rho^{-20001}}{\sqrt{1-\rho^{-4}}} < \frac{42776342067}{10^{18}},
 \qquad
 \frac{79 G^{12000}(\rho')^{-20001}}{\sqrt{1-(\rho')^{-4}}} < \frac{1}{10^{18}},
$$
where $G = \frac{19995}{20000}\rho' + \frac{5}{20000}(\rho')^3$, so each
reflected channel has tail strictly below
$\tau_{\mathrm{ref}} = 42776342069/10^{18}$.

## 4. Transfer slope and replay

Zero-extend the auxiliary ($251$ terms) and quartic ($1920$ terms) odd lists to
$10000$ terms and take the weighted signed combination with the two reflected
lists before taking absolute values. In units of $10^{-18}$:

* Linear coefficient: $\widehat h_1 > 712084682687534276$.
* Nonlinear head ($\sum_{1\le i<10000}|\widehat h_{2i+1}|$): $< 21567405217$.
* Weighted tail and finite-transform cost
  $\big(w_0\tau_{\mathrm{aux}} + w_1(\tau_{\mathrm{main}}+\varepsilon_{\mathrm{main}}) + (w_2+w_3)(\tau_{\mathrm{ref}}+\varepsilon_{\mathrm{ref}})\big)/D$:
  $< 12382519555$, where $\tau_{\mathrm{aux}} = 28585964/10^{15}$.

Therefore the transfer slope exceeds
$$
 \frac{712084682687534276 - 21567405217 - 12382519555}{10^{18}}
 = \frac{712084648737609504}{10^{18}},
$$
whose reciprocal is strictly below $1404327423394/10^{12} = 1.404327423394$.

From the repository root on a little-endian POSIX host with a full checkout
containing `7474f9bf`, Python 3.12 with `python-flint` 0.9, a C++20 compiler
with signed 128-bit integers and OpenMP, and the project Lean 4 toolchain, run:

```bash
mkdir -p handoff
dir=research/upper-channels/code/joint-cells-gemini-753f
bash "$dir/pinned.sh"
python3 -IB "$dir/test_controls.py"
python3 -IB -O "$dir/test_controls.py"
python3 -IB "$dir/finite.py" > handoff/JointCells.lean
lean handoff/JointCells.lean
```

`pinned.sh` builds the radial tables and refitted cell blocks from the pinned
archive, runs the dyadic quartic and reflected transforms, checks the $40$-term
binomial prefix on both slow rates, and replays all contour, projection, and
transfer enclosures. `test_controls.py` runs $19$ `-O`-safe positive and
negative tamper controls (including mixed-difference and disk-norm checks on
`sines.txt` and `phase.txt`). `finite.py` emits a standalone Lean 4 kernel check
(`by decide +kernel`) of the primitive Pythagorean triples, coefficient norms,
$\beta<1/6$ perturbation budget, 128-bit dot-product bound, dyadic error
budgets, reflected disk and covariance determinant inequalities, squared integer
Hardy-tail inequalities, weighted cost ceiling, and final reciprocal bound.

**Search (N).** Block-coordinate sequential linear programming coupled 2D
Chebyshev cell-table perturbations of `sines.txt` and `phase.txt` with Euclid
half-angle rationalizations of `cell_params` and $(P,Q,w)$ updates, followed by
exact `fmpz_poly` moment polishing across all $1920$ quartic modes against the
dyadic C++ outputs. The certificate uses only the rational and interval
inequalities verified above.
