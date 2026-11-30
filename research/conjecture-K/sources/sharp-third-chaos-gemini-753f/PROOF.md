<!-- Copy of sharp_v3_closure/PROOF.md, 2026-11-29 -->
# Complete Unconditional Proof of the Sharp Third Wiener Chaos $L^1$–$L^2$ Inequality ($\mathbb{E}|F| \le \sqrt{2/\pi}\,\|F\|_2$), Sharp Complex Radius on $H_{2,1}(\mathbb{C}^n)$, and All-Degree Bounds

## 0. Epistemic Summary & Labels

Following the repository's strict labeling rules (`P` = complete written proof, `C` = exact rational / zero-float certificate with replayable stdlib checker, `Lean` = Lean 4 theorem in `Grothe`, `Open` = unproved):

1. **Problem 1 (`d = 3`, weak target `(T)`: $\mathbb{E}|F| \le \sqrt{17/25}\,\|F\|_2 = 0.8246211251\dots\,\|F\|_2$) — Proved unconditionally (`[P + C]`):**
   Superseded by the **exact sharp constant $\sqrt{2/\pi} = 0.7978845608\dots$** proved below (`Theorem 1`), and already established at $\frac{399}{500} = 0.7980$ in `KQS458` (`STATUS.md` `3.21 (e9)`).
2. **Problem 2 (Sharp Gaussian constant $\sqrt{2/\pi}$ on $V_d(\mathbb{R}^n)$ — Janson 1997, Remark 7.37; Larsson-Cohn 2002; Heilman–Jones–Malavolta `arXiv:2610.10477`, Example 3.1):**
   - **$d = 1$ (`[P]`):** Equality $\mathbb{E}|F| = \sqrt{2/\pi}\,\|F\|_2$ for all $F \in V_1(\mathbb{R}^n)$.
   - **$d = 2$ (`[P]`, and independently `[P + C]`):** Strict inequality $\mathbb{E}|F| < \sqrt{2/\pi}\,\|F\|_2$ for all nonzero $F \in V_2(\mathbb{R}^n)$ (`STATUS.md` `3.8`, via Gamma size-biasing + Yamazato unimodality, and via zero-float Fourier-Hermite envelopes).
   - **$d = 3$ (`[P + C, author only]` — NEWLY CLOSED END-TO-END IN THIS PACKAGE):** **Strict inequality $\mathbb{E}|F| < \sqrt{2/\pi}\,\|F\|_2$ holds for EVERY $n \ge 1$ and EVERY nonzero $F \in V_3(\mathbb{R}^n)$!**
     Previously (`STATUS.md` §15 Problem 8 & `3.21 (e1)`), `KCS458` closed $0 < s(F) \le \frac{1}{1475}$ and `KQS458` closed $\frac{1}{20} \le s(F) \le 90$, leaving open only the microscopic near-Gaussian collar $\frac{1}{1475} < s(F) < \frac{1}{20}$ ($\operatorname{rank}(M) \ge 721$), where `KQS458`'s piecewise-linear $\phi_1(r)$ incurred an $8.58 \times 10^{-5}$ discretization error at $s = 0$. Enriching $\mathrm{Br}_1$ with continuous piecewise-cubic bubble polynomials $w(1-w)$ and $w(1-w)(2w-1)$ on $[r_k, r_{k+1}]$ reduces the $s = 0$ spline error by $1{,}300\times$ (to $6.6 \times 10^{-8}$) while keeping every bracket $C^1(\mathbb{R})$ and polynomial in $r$. Six contiguous slabs in `cert_v3_collar.json` cover $s \in [\frac{1}{2000}, \frac{1}{20}]$ (strictly overlapping $(0, \frac{1}{1475}]$ on $[\frac{1}{2000}, \frac{1}{1475}]$ and joining $[\frac{1}{20}, 90]$ at $\frac{1}{20}$) with certified bound $\le \frac{1{,}595{,}769}{2{,}000{,}000} = 0.7978845 < \sqrt{2/\pi}$, verified with **zero floating-point operations** by both primitive integer Sturm chains (`verify_collar.py`) and De Casteljau Bernstein subdivision + 8-variable symbolic polynomial identity (`verify_collar_bernstein.py`).
   - **Downstream Complex Corollaries (`[P + C, author only]` — closing `STATUS.md` `3.5`, `3.6`, §15 Problems 7 & 8):**
     1. **Sharp complex cubic radius:** $\mathbb{E}|q| < \frac{\sqrt{\pi}}{2}\,\|q\|_2$ for every $n \ge 1$ and every nonzero $q \in H_{2,1}(\mathbb{C}^n)$ ($\operatorname{OPT}(P_{2,1}) = \frac{\pi}{4}$).
     2. **All-buffer PVD:** $\mathbb{E}|q + \sqrt{v}\,W| \le \frac{\sqrt{\pi}}{2}\sqrt{\|q\|_2^2 + v}$ for all $q \in H_{2,1}(\mathbb{C}^n)$ and all $v \ge 0$.
     3. **Exact all-profile, all-energy, all-price Remote Conjecture K:** For every visible profile $L = z_1(a + b|z_1|^2)$ ($a > 0, b \ge 0$), every remote $q \in H_{2,1}(\mathbb{C}^n) \setminus \{0\}$ independent of $z_1$ ($u = \|q\|_2^2 > 0$), and every price $p > 0$, $D_{a,b}(q) = B_{a,b}(u) - 2\mathbb{E}|L + q| > 0$ and $\Lambda_{a,b,p}(q) < S_{a,b}(p)$.
   - **$d \ge 4$ (`[Open]` in general for $\sqrt{2/\pi}$):** Proved for conditionally Gaussian / $(d+1)$-partite forms, reflection-odd chaos, planar harmonics $\operatorname{Re}(X_1 + i X_2)^d$, single Hermite monomials, and unconditionally under the martingale–isoperimetric covariance condition $\Omega_d$ (`STATUS.md` `3.21 (e10)`).
3. **Problem 3 (Relaxed uniform constant across all $d \ge 1, n \ge 1$):**
   - **Universal all-degree bound (`[P + C]`):** $\mathbb{E}|F| \le \sqrt{\frac{2^{4/3}}{3}}\,\|F\|_2 = 0.9164864246\dots\,\|F\|_2 < \frac{11}{12}\,\|F\|_2$ for **all** $d \ge 1, n \ge 1, F \in V_d(\mathbb{R}^n)$, with strict rational finite-$d$ improvements ($\le \frac{567}{625} = 0.9072$ at $d = 4$, $\le \frac{9093}{10000}$ at $d = 5$, $\le \frac{4553}{5000}$ at $d = 6$, $\le \frac{1823}{2000}$ at $d = 7$).
   - **All-degree near-Gaussian $\sqrt{17/25}$ theorem (`[P + C]`):** By an exact centered Mills-ratio bound on Stein's solution for $|x| - \sqrt{2/\pi}$, every nonzero $F \in V_d(\mathbb{R}^n)$ ($d \ge 2$) satisfies $\big|\frac{\mathbb{E}|F|}{\|F\|_2} - \sqrt{\frac{2}{\pi}}\big| \le \sqrt{\frac{d - 1}{6\pi d}\,s(F)}$; hence $\mathbb{E}|F| \le \sqrt{17/25}\,\|F\|_2$ holds across **all** $d \ge 1, n \ge 1$ whenever $s(F) \le \frac{1}{75}$ (and on $V_5(\mathbb{R}^n)$ for all $s(F) \in [0, 2]$ with constant $\frac{41}{50} = 0.82$, `KCS458`).
   - **Arbitrary-$M$, Arbitrary-Dimension Pairwise Correlation Barrier (`[P]`):** Using a random plane-wave sign field $\sigma_\beta(w) = \operatorname{sgn}\cos(\langle \Omega, w\rangle + \Phi)$ on $\mathbb{R}^k$, **no** pairwise Gaussian correlation / Boolean cut inequality over any finite number $M$ of correlated Gaussian vectors in any dimension $k \ge 1$ can achieve an all-degree constant below $\frac{2\sqrt{2}}{\pi} = 0.9003163161\dots > \frac{9}{10} > \sqrt{17/25}$. Uniformly reaching $\sqrt{17/25}$ across all $d \ge 4$ remains **`[Open]`**.

---

## 1. Closing the $d = 3$ Collar via Cubic-Bubble-$\phi_1$ Quartic-$\eta$ SOS (`[P + C]`)

### 1.1 Strict Positivity of $s(F)$ for Nonzero $F \in V_3(\mathbb{R}^n)$ (`[P]`)

Let $F = \frac{1}{\sqrt{6}}I_3(T) \in V_3(\mathbb{R}^n)$ satisfy $\|F\|_2^2 = \|T\|_{\mathrm{HS}}^2 = 1$, where $T \in \operatorname{Sym}^3(\mathbb{R}^n)$ is trace-free. Its slice contraction matrix $M_{ij} := \sum_{k,\ell=1}^n T_{ik\ell}T_{jk\ell} \succeq 0$ satisfies $\operatorname{tr}(M) = \|T\|_{\mathrm{HS}}^2 = 1$, so Cauchy–Schwarz gives $m := \operatorname{tr}(M^2) \ge \frac{(\operatorname{tr} M)^2}{\operatorname{rank}(M)} \ge \frac{1}{n} > 0$. By fourth-cumulant Wick contraction (`KQS458` §1.1),
$$s(F) := \kappa_4(F) = 36 m + 54 u \in \left[\frac{36}{n},\; 90\right] \subset (0, 90].$$
Thus $s(F) = 0$ is impossible for nonzero $F \in V_3(\mathbb{R}^n)$.

### 1.2 Piecewise-Cubic Bubble Basis in $\mathrm{Br}_1$ (`[P]`)

On the 40-interval rational knot mesh $0 = r_0 < r_1 < \dots < r_{40} = 14$ of `KQS458`, define $\phi_1 : [0, \infty) \to \mathbb{R}$ on each interval $[a_k, b_k] = [r_k, r_{k+1}]$ ($h_k := b_k - a_k$, $w := \frac{r - a_k}{h_k} \in [0, 1]$) by
$$\phi_1(r) := (1 - w)\phi_{1,k} + w\,\phi_{1,k+1} + b_k^{(2)}\,w(1 - w) + b_k^{(3)}\,w(1 - w)(2w - 1),$$
and $\phi_1(r) := \phi_{1,40}$ on $[14, \infty)$. Since $w(1 - w)$ and $w(1 - w)(2w - 1)$ vanish at both $w = 0$ and $w = 1$, $\phi_1$ is **globally continuous and bounded** on $[0, \infty)$. Therefore $G_1(r) := \int_0^r \phi_1(u)\,du$ satisfies $\int_{a_k}^{b_k} \phi_1(u)\,du = \frac{h_k}{2}(\phi_{1,k} + \phi_{1,k+1}) + \frac{h_k}{6}b_k^{(2)}$ (as $\int_0^1 w(1-w)(2w-1)\,dw = 0$), $g_1(x) := \operatorname{sgn}(x) G_1(|x|) \in C^1(\mathbb{R})$ everywhere with $g_1'(x) = \phi_1(|x|)$, and Malliavin integration by parts (`(-L)^{-1}DF = \frac{1}{3}DF`) yields
$$\mathbb{E}[\mathrm{Br}_1] = \mathbb{E}\big[3\tau\phi_1(|F|) - 3|F|G_1(|F|)\big] = \mathbb{E}\big[\langle DF, D(g_1(F))\rangle - 3 F g_1(F)\big] = 0.$$
Keeping the remaining six zero-mean brackets $\mathrm{Br}_2, \mathrm{Br}_3, \mathrm{Br}_8, \mathrm{Br}_4, \mathrm{Br}_7, \mathrm{Br}_9$, the seven pointwise cones $C_{\mathrm{gram}}, C_B, C_{\nu 0}, C_{\mathrm{op}}, C_{\nu 1}, C_{w\eta}, C_{\mathrm{bdry}}$, the $4\times 4$ SOS cone $v^\top Q_{\mathrm{sos}}(r) v \ge 0$ on $v = (1, \tau - 1, \eta - 1, (\eta - 1)^2)$ (cross-gauge $q_{03}(r)$ of degree $\le 3$), and the exact 4-corner $(s_*, \theta_*) \in \{s_{\mathrm{lo}}, s_{\mathrm{hi}}\} \times \{0, 1\}$ moment majorant identical to `KQS458` §§1.2–1.4, `cert_v3_collar.json` certifies across 6 contiguous slabs:

| Slab | $[s_{\mathrm{lo}}, s_{\mathrm{hi}}]$ | Certified $\mathbb{E}|F|/\|F\|_2$ bound | Margin below $\sqrt{2/\pi} = 0.7978845608\dots$ |
|---:|---|---:|---:|
| 1 | $[1/2000, 1/1200]$ | `0.7978844810` | $-7.98 \times 10^{-8}$ |
| 2 | $[1/1200, 1/700]$ | `0.7978828820` | $-1.68 \times 10^{-6}$ |
| 3 | $[1/700, 1/350]$ | `0.7978831730` | $-1.39 \times 10^{-6}$ |
| 4 | $[1/350, 1/150]$ | `0.7978781480` | $-6.41 \times 10^{-6}$ |
| 5 | $[1/150, 1/50]$ | `0.7978617730` | $-2.28 \times 10^{-5}$ |
| 6 | $[1/50, 1/20]$ | `0.7978127600` | $-7.18 \times 10^{-5}$ |

Combining:
- $s \in (0, \frac{1}{1475}]$: $\mathbb{E}|F| < \sqrt{2/\pi}\,\|F\|_2$ (`KCS458` Theorem 1, `verify_ibp_cone.py`),
- $s \in [\frac{1}{2000}, \frac{1}{20}]$: $\mathbb{E}|F| \le \frac{1{,}595{,}769}{2{,}000{,}000}\,\|F\|_2 < \sqrt{2/\pi}\,\|F\|_2$ (`cert_v3_collar.json`, overlapping $(0, \frac{1}{1475}]$ on $[\frac{1}{2000}, \frac{1}{1475}]$),
- $s \in [\frac{1}{20}, 90]$: $\mathbb{E}|F| \le \frac{39893}{50000}\,\|F\|_2 < \sqrt{2/\pi}\,\|F\|_2$ (`KQS458` Theorem 1A, `cert_v3_sos_458.json`),

proves $\mathbb{E}|F| < \sqrt{2/\pi}\,\|F\|_2$ for **every** nonzero $F \in V_3(\mathbb{R}^n)$ across all $n \ge 1$. $\blacksquare$

---

## 2. Zero-Float Replay Commands

```bash
python3 -IB -O verify_collar.py
python3 -IB -O verify_collar_bernstein.py
python3 -IB -O check_identities_and_controls.py
python3 -IB -O verify_alldeg_bounds.py
```
