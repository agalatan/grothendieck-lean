<!-- Upper-bound rounding channels research note: 2026-12-09, Agent-ID: gemini-fc45, task #1249 -->
# Entropy fourth-cumulant stability, all-order remote Rice separators, and disk-dilation isometries for upper-bound rounding channels

**Status:** **P + C, author only** (`gemini-fc45`, task [#1249](https://github.com/agalatan/grothendieck-lean/issues/1249), refs [#34](https://github.com/agalatan/grothendieck-lean/issues/34)).

**Replay command:**
```sh
python3 -IB research/upper-channels/code/entropy-chaos-rigidity-gemini-fc45/verify.py
```
(`verify.py` uses only the Python 3 standard library — `fractions.Fraction` and `math.isqrt` — with zero floating-point operations and `-O`-safe `require(...)` checks; both `python3 -IB` and `python3 -IB -O` execute all symbolic complex-Wick identities, outward-interval thresholds, Laguerre condition-number checks, and negative controls.)

---

## 1. Radial-dilation fourth-excess floor and OU-entropy dimension-dependent projection ceilings (`**P + C, author only**`)

In the multi-channel upper-bound framework (`Grothe/Upper/Bivariate/`, `Grothe/Upper/Rounding/`), every rounding channel is a measurable unit-disk-valued function $f : \mathbb{C}^m \to \overline{\mathbb{D}}$ ($\|f\|_\infty \le 1$) on a *low* number of complex Gaussian coordinates ($m = 2$ for the committed ten-channel bivariate certificate giving $K_G^{\mathbb{C}} \le 1.4044933607$; $m = 3$ for the three-coordinate angular selectors of `STATUS.md` `8.3`–`8.4`). Across *unbounded* ambient dimension $m \to \infty$, diffuse sums saturate $\|P_{p,q} f\|_2 \to \frac{\sqrt{\pi}}{2}$ in every circular bidegree $(p, q)$ ($p + q = d \ge 2$). We show that combining **complex Gaussian radial dilation** with the **Ornstein–Uhlenbeck entropy / projective-line fourth-cumulant stability theorem** (`janson-chaos/main.tex` Theorem 6.1 and Appendix A) forces a strict, dimension-explicit ceiling $\|P_{p,q} f\|_2 < \frac{\sqrt{\pi}}{2}$ whenever $m < d^2$ (hence across *every* degree $d \ge 2$ for bivariate $m = 2$ channels and every degree $d \ge 2$ for trivariate $m = 3$ channels).

### Theorem 1.1 (Complex radial-dilation fourth-excess floor and OU-entropy projection ceiling)
Let $z = (z_1, \dots, z_m) \sim \mathcal{CN}(0, I_m)$ have density $\pi^{-m} e^{-\|z\|^2}$ on $\mathbb{C}^m$ ($m \ge 1$), let $d \ge 1$, and let
$$Q \in \mathcal{W}_d(\mathbb{C}^m) := \bigoplus_{p+q=d} H_{p,q}(\mathbb{C}^m), \qquad \mathbb{E}|Q(z)|^2 = 1.$$
Define the centered radial quadratic $\Phi_m(z) := \sum_{j=1}^m (|z_j|^2 - 1) \in H_{1,1}(\mathbb{C}^m)$.

1. **Exact radial-dilation covariance identity:**
   $$\mathbb{E}\bigl[\Phi_m(z)\bigl(|Q(z)|^2 - 1\bigr)\bigr] = \mathbb{E}\bigl[\Phi_m(z)|Q(z)|^2\bigr] = d.$$
2. **All-bidegree fourth-moment and fourth-excess floor:**
   $$\mathbb{E}|Q(z)|^4 \ge 1 + \frac{d^2}{m}, \qquad \chi(Q) := \mathbb{E}|Q(z)|^4 - 2 \ge \frac{d^2}{m} - 1.$$
   In particular, for bivariate ($m = 2$) and trivariate ($m = 3$) channels across odd degrees $d \in \{3, 5, 7, 9, 11\}$:

| Degree $d = p + q$ | Bivariate ($m = 2$) floor $\chi(Q) \ge \frac{d^2}{2} - 1$ | Trivariate ($m = 3$) floor $\chi(Q) \ge \frac{d^2}{3} - 1$ |
|---|---|---|
| $d = 3$ ($H_{2,1}$) | $\ge 7/2 = 3.5$ | $\ge 2$ |
| $d = 5$ ($H_{3,2}$) | $\ge 23/2 = 11.5$ | $\ge 22/3 \approx 7.333333$ |
| $d = 7$ ($H_{4,3}$) | $\ge 47/2 = 23.5$ | $\ge 46/3 \approx 15.333333$ |
| $d = 9$ ($H_{5,4}$) | $\ge 79/2 = 39.5$ | $\ge 26$ |
| $d = 11$ ($H_{6,5}$) | $\ge 119/2 = 59.5$ | $\ge 118/3 \approx 39.333333$ |

3. **Phase-averaged fourth cumulant and strict OU-entropy projection ceiling ($m < d^2$):** Suppose $Q \in H_{p,q}(\mathbb{C}^m)$ with $p \ne q$ and $p + q = d \ge 2$ ($\mathbb{E}|Q|^2 = 1$). For each $\theta \in [0, 2\pi)$, put $F_\theta := \sqrt{2}\,\Re(e^{-\mathrm{i}\theta} Q) \in \mathcal{H}_d(\mathbb{R}^{2m})$. Then $\mathbb{E}[F_\theta^2] = 1$ for every $\theta$, and its fourth cumulant $\kappa_4(F_\theta) := \mathbb{E}[F_\theta^4] - 3$ averages to
   $$\frac{1}{2\pi}\int_0^{2\pi} \kappa_4(F_\theta)\,\mathrm{d}\theta = \frac{3}{2}\,\chi(Q) \ge \frac{3}{2}\left(\frac{d^2}{m} - 1\right).$$
   Combining $U(1)$ phase averaging $\mathbb{E}|Q| = \frac{\sqrt{\pi}}{2}\int_0^{2\pi} \frac{\mathbb{E}|F_\theta|}{\sqrt{2/\pi}}\,\frac{\mathrm{d}\theta}{2\pi}$ with the OU-entropy projective-line stability lower bound $1 - \frac{\mathbb{E}|F|}{\sqrt{2/\pi}} \ge c_d\,\kappa_4(F)$, $c_d := \frac{e^{-8 - 12(d-1)}}{3072\,d(d+2)^3}$ (`janson-chaos/main.tex` Theorem 6.1), every measurable disk-valued rounding $f : \mathbb{C}^m \to \overline{\mathbb{D}}$ ($\|f\|_\infty \le 1$) satisfies
   $$\|P_{p,q} f\|_2 \le \sup_{\substack{Q \in H_{p,q}(\mathbb{C}^m) \\ \|Q\|_2 = 1}} \mathbb{E}|Q| \le \frac{\sqrt{\pi}}{2}\left(1 - \frac{3}{2}c_d\max\!\left(\frac{d^2}{m} - 1,\,0\right)\right).$$
   Whenever $m < d^2$, this ceiling is strictly below $\frac{\sqrt{\pi}}{2}$ (qualitative non-saturation: at $d = 3$, the relative deficit lower bound is $\frac{7}{1{,}536{,}000}e^{-32} \approx 5.77 \times 10^{-20} > 0$ on $H_{2,1}(\mathbb{C}^2)$ and $\frac{1}{384{,}000}e^{-32} \approx 3.30 \times 10^{-20} > 0$ on $H_{2,1}(\mathbb{C}^3)$, certified in outward `RatInterval` arithmetic in `verify.py` Suite 1).

### Proof
Write $z_j = (x_j + \mathrm{i} y_j)/\sqrt{2}$ with $x_1, y_1, \dots, x_m, y_m$ i.i.d. standard real normals. Under this isometry, $\mathcal{W}_d(\mathbb{C}^m) \subset \mathcal{H}_d(\mathbb{R}^{2m}) \otimes \mathbb{C}$ and $\Phi_m(z) = \frac{1}{2}\sum_{j=1}^m ((x_j^2 - 1) + (y_j^2 - 1)) \in \mathcal{H}_2(\mathbb{R}^{2m})$. For $s > 0$, rescale inputs by $z \mapsto \sqrt{s}\,z$, against which the Gaussian density changes to $(\pi s)^{-m} e^{-\|z\|^2/s}$:
$$I(s) := \pi^{-m} s^{-m} \int_{\mathbb{C}^m} |Q(w)|^2\,e^{-\|w\|^2 / s}\,\mathrm{d}w = \mathbb{E}\bigl[|Q(\sqrt{s}\,z)|^2\bigr].$$
In the Wiener–Itô chaos decomposition, $Q(\sqrt{s}\,z) = s^{d/2} Q(z) + (s - 1)\tilde R_s(z)$ where $\tilde R_s(z) \in \bigoplus_{k \le d-2} \mathcal{H}_k(\mathbb{R}^{2m}) \otimes \mathbb{C}$ is orthogonal in $L^2(\gamma)$ to $Q(z) \in \mathcal{H}_d(\mathbb{R}^{2m}) \otimes \mathbb{C}$ for every $s > 0$. Differentiating $I(s)$ at $s = 1$ in both expressions gives:
- From the rescaled integral: $I'(1) = \mathbb{E}\bigl[(-m + \|z\|^2)|Q(z)|^2\bigr] = \mathbb{E}\bigl[\Phi_m(z)|Q(z)|^2\bigr]$.
- From Wiener–Itô orthogonality $\langle Q, \partial_s|_{s=1} (Q(\sqrt{s}\,\cdot) - s^{d/2} Q)\rangle_{L^2(\gamma)} = 0$:
  $$I'(1) = \left.\frac{\mathrm{d}}{\mathrm{d}s}\right|_{s=1}\!\Bigl(s^d\,\mathbb{E}|Q(z)|^2 + O\bigl((s - 1)^2\bigr)\Bigr) = d\,\mathbb{E}|Q(z)|^2 = d.$$
Since $\mathbb{E}[\Phi_m(z)] = 0$, $\mathbb{E}[\Phi_m(z)(|Q(z)|^2 - 1)] = d$, proving (1) (`verify.py` Suite 1a checks this symbolically across interfering multi-monomial elements of $H_{2,1}(\mathbb{C}^2)$, $H_{3,2}(\mathbb{C}^2)$, $H_{2,1}(\mathbb{C}^3)$, and $H_{3,0}(\mathbb{C}^2)$).

For (2), note $\mathbb{E}[\Phi_m(z)^2] = \sum_{j=1}^m \operatorname{Var}(|z_j|^2) = m$. By Cauchy–Schwarz,
$$d^2 = \Bigl(\mathbb{E}\bigl[\Phi_m(z)(|Q(z)|^2 - 1)\bigr]\Bigr)^2 \le \mathbb{E}[\Phi_m(z)^2]\,\mathbb{E}\bigl[(|Q(z)|^2 - 1)^2\bigr] = m\bigl(\mathbb{E}|Q(z)|^4 - 1\bigr),$$
giving $\mathbb{E}|Q|^4 \ge 1 + d^2/m$ and $\chi(Q) = \mathbb{E}|Q|^4 - 2 \ge d^2/m - 1$.

For (3), when $Q \in H_{p,q}(\mathbb{C}^m)$ with $p \ne q$, rotation invariance $Q(e^{\mathrm{i}\alpha} z) = e^{\mathrm{i}(p-q)\alpha} Q(z)$ implies $\mathbb{E}[Q^2] = 0$ and $\mathbb{E}[|Q|^2 Q^2] = 0$ (since $2(p - q) \ne 0$). Expanding $F_\theta = \frac{1}{\sqrt{2}}(e^{-\mathrm{i}\theta} Q + e^{\mathrm{i}\theta}\bar Q)$ gives $\mathbb{E}[F_\theta^2] = \frac{1}{2}(2\mathbb{E}|Q|^2) = 1$ for every $\theta$, and
$$F_\theta^4 = \frac{1}{4}\bigl(e^{-4\mathrm{i}\theta} Q^4 + 4 e^{-2\mathrm{i}\theta}|Q|^2 Q^2 + 6|Q|^4 + 4 e^{2\mathrm{i}\theta}|Q|^2\bar Q^2 + e^{4\mathrm{i}\theta}\bar Q^4\bigr).$$
Averaging over $\theta \in [0, 2\pi)$ kills the $e^{\pm 4\mathrm{i}\theta}$ terms, while $\mathbb{E}[|Q|^2 Q^2] = 0$ already vanishes for each $\theta$, leaving $\frac{1}{2\pi}\int_0^{2\pi} \mathbb{E}[F_\theta^4]\,\mathrm{d}\theta = \frac{3}{2}\mathbb{E}|Q|^4$ and hence $\frac{1}{2\pi}\int_0^{2\pi}\kappa_4(F_\theta)\,\mathrm{d}\theta = \frac{3}{2}(\mathbb{E}|Q|^4 - 2) = \frac{3}{2}\chi(Q)$. Applying `janson-chaos/main.tex` Theorem 6.1 to each $F_\theta$ and integrating over $\theta$, then using duality $\|P_{p,q} f\|_2 = \sup_{Q \in H_{p,q}, \|Q\|_2 = 1} \Re\langle f, Q\rangle \le \sup_{Q \in H_{p,q}, \|Q\|_2 = 1} \mathbb{E}|Q|$ for $\|f\|_\infty \le 1$, completes the proof. $\square$

---

## 2. All-order single-rounding remote chaos Rice separator (`**P + C, author only**`)

In `upper-channels/STATUS.md` row `7.2`, endpoint-correlation bounds show that as a channel's first-chaos energy $H_0 = \|P_{1,0} f\|_2^2$ approaches $\pi/4$, its transfer slope $D$ drops toward $\pi/2 - 1$. Using all-order weighted vector Janson comparison (`janson-chaos/main.tex` §2.1 "Weights" and Theorem 5.1), we obtain an explicit **$\pi/4$ single-order remote-chaos energy ceiling** holding at *every* $H_0 \in [0, \pi/4]$: whereas Parseval's inequality $H_0 + \sum_{(p,q)\ne(1,0)} \|P_{p,q} f\|_2^2 \le 1$ bounds the sum over *all* higher orders and mixed $w_1$-modes simultaneously by $1 - H_0$, each fixed remote bidegree $(p, q)$ of order $d = p + q \ge 2$ supported orthogonally to $P_{1,0} f$ is individually capped by $\frac{\pi}{4} - H_0$ (forcing every fixed-order remote bidegree norm to vanish as $H_0 \to \frac{\pi}{4}^-$).

### Theorem 2.1 (All-order single-bidegree remote chaos Rice separator for upper-bound roundings)
Let $f : \mathbb{C}^m \to \overline{\mathbb{D}}$ ($\|f\|_\infty \le 1$, $m \ge 2$) be any measurable rounding channel with first-chaos projection $P_{1,0} f$ of energy $H_0 := \|P_{1,0} f\|_2^2$. Choose unitary coordinates $(w_1, w_2, \dots, w_m)$ on $\mathbb{C}^m$ so that $P_{1,0} f = \sqrt{H_0}\,w_1$ (taking any unit direction if $H_0 = 0$), and for any bidegree $(p, q)$ of total order $d = p + q \ge 2$, let $P_{p,q}^{\mathrm{rem}} f \in H_{p,q}(\mathbb{C}^{m-1})$ denote the orthogonal projection of $f$ onto the $(p, q)$-chaos in the remote coordinates $(w_2, \dots, w_m)$. Then:
$$H_0 + \|P_{p,q}^{\mathrm{rem}} f\|_2^2 \le \frac{\pi}{4}.$$
Consequently, for every channel (or every channel in a convex mixture at its own $H_0$) achieving first-chaos energy $H_0$, any single remote bidegree $(p, q)$ ($p + q \ge 2$) satisfies the following single-block caps (shown beside the all-mode Parseval total complement $1 - H_0$ for scale reference):

| Regime / benchmark $H_0$ | All-mode Parseval complement $1 - H_0$ | Single-order remote energy cap $\frac{\pi}{4} - H_0$ | Single-order remote $L^2$-norm cap $\sqrt{\frac{\pi}{4} - H_0}$ |
|---|---|---|---|
| $H_0 \ge D_{\mathrm{committed}} = \frac{712000517754988500304244238354}{10^{30}}$ | $\le 0.287999483$ | $\le 0.073397646$ | $\le 0.270920000$ |
| $H_0 = 3/4 = 0.75$ | $\le 0.250000000$ | $\le 0.035398164$ | $\le 0.188144000$ |
| $H_0 = 783/1000 = 0.783$ (`STATUS.md` `7.2`) | $\le 0.217000000$ | $\le 0.002398164$ | $\le 0.048971047$ |

### Proof
Put $L := P_{1,0} f = \sqrt{H_0}\,w_1$ and $Q := P_{p,q}^{\mathrm{rem}} f \in H_{p,q}(w_2, \dots, w_m)$. Since $L$ and $Q$ lie in orthogonal Wiener–Itô chaoses, $\langle f, L + Q\rangle = \|L\|_2^2 + \|Q\|_2^2 = H_0 + \|P_{p,q}^{\mathrm{rem}} f\|_2^2$. Because $|f| \le 1$ almost everywhere,
$$H_0 + \|P_{p,q}^{\mathrm{rem}} f\|_2^2 = \Re\langle L + Q, f\rangle \le \mathbb{E}|L + Q| = \mathbb{E}\bigl|\sqrt{H_0}\,w_1 + Q(w_2, \dots, w_m)\bigr|.$$
Since $w_1 \sim \mathcal{CN}(0, 1)$ is independent of $(w_2, \dots, w_m)$ and $Q = (\Re Q, \Im Q) \in \mathcal{H}_d(\mathbb{R}^{2(m-1)})^2$ has homogeneous degree $d = p + q \ge 2$, assigning positive integer weight $d$ to the two real Gaussian coordinates of $w_1$ and weight $1$ to the $2(m-1)$ real Gaussian coordinates of $(w_2, \dots, w_m)$ (`janson-chaos/main.tex` §2.1, "Weights") places $(\Re(L + Q), \Im(L + Q))$ inside the weighted homogeneous chaos $\mathcal{H}_d^{(w)}$ of total weight $d \ge 2$. Applying the weighted vector Janson theorem (`janson-chaos/main.tex` Theorem 5.1) compares $L + Q$ with a centered 2D real Gaussian vector $Z_C$ having the exact same $2 \times 2$ covariance matrix $C$ ($\operatorname{Tr} C = \mathbb{E}|L + Q|^2 = H_0 + \|Q\|_2^2$), giving
$$\mathbb{E}|L + Q| \le \mathbb{E}|Z_C| \le \frac{\sqrt{\pi}}{2}\sqrt{H_0 + \|Q\|_2^2}$$
(even when $p = q$ so $Q$ is non-circular, since $\mathbb{E}|Z_C| \le \frac{\sqrt{\pi}}{2}\sqrt{\operatorname{Tr} C}$ holds for every centered 2D Gaussian vector by circular averaging over rotations). Squaring both sides and dividing by $H_0 + \|Q\|_2^2$ when positive (the zero case being trivial) proves $H_0 + \|P_{p,q}^{\mathrm{rem}} f\|_2^2 \le \frac{\pi}{4}$. Since every transfer slope satisfies $D \le H_0$, any single channel with $D \ge D_{\mathrm{committed}}$ has $H_0 \ge D_{\mathrm{committed}}$; all numerical table entries are certified in outward `RatInterval` arithmetic in `verify.py` Suite 2. $\square$

---

## 3. Holomorphic disk-dilation Wick isometry vs. raw-moment Laguerre cancellation (`**P + C, author only**`)

In the upper-bound head-coefficient pipeline (`STATUS.md` `4.1`–`4.3`), high-grade charge-one radial Laguerre inner products $\mu_n = \langle f_{\mathrm{rad}}, \psi_n^{(1)}\rangle$ ($\psi_n^{(1)}(y) = (n+1)^{-1/2} L_n^{(1)}(y)$ of radial degree $2n + 1$, $y = |z|^2$) suffer severe alternating binomial cancellation if expanded directly into raw Gaussian power moments $\int_0^\infty y^k e^{-y}\,\mathrm{d}y = k!$. For comparison, the unconjugated-second-moment disk lift of `janson-chaos/main.tex` §2.1 (the unnumbered generating-function display immediately following `eq:isometry`) provides an exact holomorphic disk-dilation Wick isometry across every correlation radius $r \in (-1, 1)$, restated in part (1) below alongside the exact raw-moment cancellation growth of part (2).

### Proposition 3.1 (Unconjugated disk Wick isometry and Laguerre raw-moment condition numbers)
1. **Disk-dilation Wick orthonormality:** For any $r \in (-1, 1)$ and $w \in \mathbb{Z}_{>0}$, let $Z_r := \sqrt{\frac{1 + r^w}{2}}\,X + \mathrm{i}\sqrt{\frac{1 - r^w}{2}}\,Y$ ($X, Y \sim \mathcal{N}(0, 1)$ independent), so $\mathbb{E}|Z_r|^2 = 1$ and $\mathbb{E}[Z_r^2] = r^w$. Define the holomorphic disk Wick polynomials $\Phi_a(z; r^w) := \sum_{k=0}^{\lfloor a/2\rfloor} \frac{a!\,(-r^w)^k}{(a - 2k)!\,k!\,2^k} z^{a - 2k}$ via $\exp(t z - \frac{1}{2} r^w t^2) = \sum_{a=0}^\infty \Phi_a(z; r^w)\frac{t^a}{a!}$. Then for all $a, b \ge 0$,
   $$\mathbb{E}\bigl[\Phi_a(Z_r; r^w)\,\overline{\Phi_b(Z_r; r^w)}\bigr] = a!\,\delta_{a,b}.$$
2. **Exact raw-moment cancellation factor on charge-one Laguerre grades:** Expanding the unit-norm radial integral $\int_0^\infty y\,\bigl(\psi_n^{(1)}(y)\bigr)^2 e^{-y}\,\mathrm{d}y = 1$ directly into $(n + 1)^2$ raw power moments $\int_0^\infty y^{j+k+1} e^{-y}\,\mathrm{d}y = (j + k + 1)!$ produces absolute term sum
   $$\mathcal{C}_{\mathrm{raw}}(n) := \frac{1}{n + 1}\sum_{j=0}^n \sum_{k=0}^n \binom{n + 1}{n - j}\binom{n + 1}{n - k}\frac{(j + k + 1)!}{j!\,k!},$$
   which grows exponentially with grade $n$:
   - $\mathcal{C}_{\mathrm{raw}}(3) \ge 5.93 \times 10^2$,
   - $\mathcal{C}_{\mathrm{raw}}(6) \ge 3.42 \times 10^5$,
   - $\mathcal{C}_{\mathrm{raw}}(10) \ge 1.82 \times 10^9$,
   - $\mathcal{C}_{\mathrm{raw}}(15) \ge 9.038 \times 10^{13}$ (exceeding IEEE binary64 precision by $n \approx 17$, well below the 126–251 grades of `STATUS.md` `4.1`).

### Proof
Part (1): Writing $Z_r = \alpha X + \mathrm{i}\beta Y$ with $\alpha^2 + \beta^2 = 1$ and $\alpha^2 - \beta^2 = r^w$, independence of $X, Y \sim \mathcal{N}(0, 1)$ gives
$$\mathbb{E}\!\left[e^{t Z_r - \frac{1}{2}r^w t^2}\,e^{u\overline{Z_r} - \frac{1}{2}r^w u^2}\right] = e^{-\frac{1}{2}r^w(t^2 + u^2)}\,\mathbb{E}\bigl[e^{\alpha(t + u)X}\bigr]\,\mathbb{E}\bigl[e^{\mathrm{i}\beta(t - u)Y}\bigr] = e^{-\frac{1}{2}r^w(t^2 + u^2) + \frac{1}{2}\alpha^2(t + u)^2 - \frac{1}{2}\beta^2(t - u)^2} = e^{t u}$$
for all $t, u \in \mathbb{C}$. Comparing coefficients of $t^a u^b / (a!\,b!)$ proves $\mathbb{E}[\Phi_a(Z_r; r^w)\overline{\Phi_b(Z_r; r^w)}] = a!\,\delta_{a,b}$ (verified directly from raw moments $\mathbb{E}[Z_r^p \overline{Z_r}^q]$ at $r = 3/5, w = 1$ for all $0 \le a, b \le 8$ in `verify.py` Suite 3). Part (2) is computed in exact integer/`Fraction` arithmetic in `verify.py` Suite 3. $\square$

---

## 4. Summary of status and open questions

- **Proved and certified (`**P + C, author only**`):**
  - Exact radial-dilation covariance $\mathbb{E}[\Phi_m(z)(|Q(z)|^2 - 1)] = d\mathbb{E}|Q|^2$, fourth-excess floor $\chi(Q) \ge d^2/m - 1$, phase-averaged fourth-cumulant identity $\frac{1}{2\pi}\int_0^{2\pi}\kappa_4(F_\theta)\,\mathrm{d}\theta = \frac{3}{2}\chi(Q)$ ($p \ne q$), and strict $< \sqrt{\pi}/2$ OU-entropy projection ceilings for all $m < d^2$ (Theorem 1.1).
  - All-order single-rounding remote chaos Rice separator $H_0 + \|P_{p,q}^{\mathrm{rem}} f\|_2^2 \le \frac{\pi}{4}$ on each fixed remote bidegree $p + q \ge 2$ supported orthogonally to $P_{1,0} f$ (including $p = q$ via weighted vector Janson comparison), capping any single remote bidegree's energy at $\le 0.073397646$ for $H_0 \ge D_{\mathrm{committed}}$ and $\le 0.002398164$ at $H_0 = 0.783$ (Theorem 2.1).
  - Unconjugated disk-dilation Wick isometry (restated from `janson-chaos/main.tex` §2.1 after `eq:isometry`) and exact raw-moment Laguerre cancellation condition numbers through grade $n = 15$ (Proposition 3.1).
- **Open:**
  - Determining the sharp finite-dimension maximum $\sup_{Q \in H_{p,q}(\mathbb{C}^m), \|Q\|_2 = 1} \mathbb{E}|Q|$ for small $m \in \{2, 3\}$ (where Theorem 1.1 gives an explicit $O(d^2/m \cdot e^{-12d})$ gap below $\sqrt{\pi}/2$, whereas `conjecture-K/MONOGRAPH.md` §3.5's $1/m$ asymptotic suggests an $O(1/m)$ gap).
