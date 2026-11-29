# `quartic-sos-v3-v12-458-gemini-8732` (Tag `KQS458`, Task `#458`)

Self-contained zero-float, zero-`assert` pure-stdlib verification package for [`../../sources/quartic-sos-v3-v12-458-gemini-8732/PROOF.md`](../../sources/quartic-sos-v3-v12-458-gemini-8732/PROOF.md):

1. **Part I (`cert_v3_sos_458.json`, 190,637 B < 300 KB) — Quartic-$\eta$ Sum-of-Squares Malliavin–Stein Hierarchy on $V_3(\mathbb{R}^n)$ & $H_{2,1}(\mathbb{C}^n)$:**
   - Sharp Gaussian bound on $V_3(\mathbb{R}^n)$ for $s(F) := \kappa_4(F/\|F\|_2) \in [1/20, 90]$ ($F \ne 0$): $\mathbb{E}|F| \le (39893/50000)\|F\|_2 = 0.79786\|F\|_2 < \sqrt{2/\pi}\|F\|_2$ (and $\le 15957/20000$ on $[3/50, 90]$, $\le 3989/5000$ on $[1/10, 90]$);
   - Unconditional global bound across all $n \ge 1$ and all $F \in V_3(\mathbb{R}^n)$: $\mathbb{E}|F| \le (399/500)\|F\|_2 = 0.7980\|F\|_2$;
   - $U(1)$ phase-averaging transfer to $H_{2,1}(\mathbb{C}^n)$: $\mathbb{E}|q| \le (4431/5000)\|q\|_2 = 0.8862\|q\|_2 < (\sqrt{\pi}/2)\|q\|_2$ across $\chi(q) \in [1/30, 42]$ ($q \ne 0$), $\mathbb{E}|q| \le (554/625)\|q\|_2 = 0.8864\|q\|_2$ globally across all $q \in H_{2,1}(\mathbb{C}^n)$, all-buffer PVD / exact all-profile remote Conjecture K across $\chi(q) \ge 49/30$ (with reviewed `3.5a` $s_{\mathrm{buf}} \le 1/6$, or $\chi(q) \ge 169/750$ with `KBRS`), and downstream degree-5/7 cutoffs (`1.12`: `97656250/107650787 > 0.9067`; `4.12`: `48828125/53787029`; `4.18a`: `65181/200000`; `4.18e`: `2286343/5000000`, `4605687/10000000`, `45625847/100000000`; `4.18f`: `11493/25000`).
2. **Part II — Global Single-Jensen Characteristic-Function Envelopes (Lemmas 2.1 & 2.2) & Bounded-Influence Sharp Gaussian Theorem on $V_1(\mathbb{R}^n) \oplus V_2(\mathbb{R}^n)$:**
   - Proves $\mathbb{E}|Q| \le \sqrt{2/\pi}\|Q\|_2 - (1/600)\kappa_4(Q)/\|Q\|_2^3 \le \sqrt{2/\pi}\|Q\|_2$ whenever $\max_{1 \le j \le n}|\lambda_j| \le (1/20)\|Q\|_2$ (in particular whenever $\kappa_4(Q) \le (3/10000)\|Q\|_2^4$), strict whenever $\Pi_2 Q \ne 0$.

## Replay Commands (100% Python 3 stdlib, zero floats, zero `assert`s)

```sh
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/verify.py
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/verify_bernstein.py
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/check_identities_exact.py
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/test_controls.py
```

Offline certificate regeneration (`numpy`, `scipy`, `clarabel`):

```sh
/usr/local/bin/python3 research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/make_cert.py
```
