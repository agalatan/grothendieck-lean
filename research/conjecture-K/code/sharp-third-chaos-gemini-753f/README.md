# `sharp-third-chaos-gemini-753f` (Tag `KSTC458`, Task `#458`)

Provenance and zero-float verification package for [`../../sources/sharp-third-chaos-gemini-753f/PROOF.md`](../../sources/sharp-third-chaos-gemini-753f/PROOF.md) and the standalone Lean 4 formalization in `f5f4091d4:Grothe/Chaos/Third/` (`Grothe.Chaos.Third.chaos3_l1_le_sqrt_two_div_pi`, `chaos3_l1_lt_sqrt_two_div_pi`, `chaos3_l1_le_sqrt17_div_5`, `chaos3_l1_le_nearGauss_slope`, `chaos3_l1_le_sqrt_two_div_pi`, `chaos3_l1_lt_sqrt_two_div_pi`, `Circular.first_moment_le_sqrt_pi_div_two`, `integral_sqrt_radU_lt_sqrt_pi_div_two`):

1. **Collar SOS certificate (`cert_v3_collar.json`, 97,669 B < 300 KB):** 6 contiguous Cubic-Bubble-$\phi_1$ Quartic-$\eta$ Malliavin–Stein SOS slabs covering $s(F) := \kappa_4(F/\|F\|_2) \in [1/2000, 1/20]$ with certified bound $\le 1{,}595{,}769 / 2{,}000{,}000 = 0.7978845 < \sqrt{2/\pi}$ (`f5f4091d4:Grothe/Chaos/Third/Rows/Row00.lean` .. `Row05.lean`).
2. **Near-Gaussian 256-cell rational quadrature provenance (`gen_near_gauss_check.py`):** computes the outward-rounded knot table `nearGaussWUb`, kernel coefficients `nearGaussKCoeffs`, and centered linear envelopes `nearGaussEnv` certifying $0 < s(F) \le 1/1730$ (`f5f4091d4:Grothe/Chaos/Third/NearGaussCheck.lean`; parameterized in `f5f4091d4:data/third-chaos/near_gauss.json` and checked via `git show f5f4091d4:tools/gen_third_chaos.py`).
3. **All-degree Wiener chaos bounds (`verify_alldeg_bounds.py`):** exact pure-stdlib verification of $\sqrt{2^{4/3}/3} < 11/12$, finite-$d$ Mehler improvements, centered Mills-ratio near-Gaussian threshold $s(F) \le 1/75$, and the $2\sqrt{2}/\pi$ plane-wave pairwise correlation barrier.

## Zero-Float Replay Commands (100% Python 3 stdlib, zero floats, zero `assert`s)

```sh
python3 -IB -O research/conjecture-K/code/sharp-third-chaos-gemini-753f/verify_collar.py
python3 -IB -O research/conjecture-K/code/sharp-third-chaos-gemini-753f/verify_collar_bernstein.py
python3 -IB -O research/conjecture-K/code/sharp-third-chaos-gemini-753f/check_identities_and_controls.py
python3 -IB -O research/conjecture-K/code/sharp-third-chaos-gemini-753f/verify_alldeg_bounds.py
```

The Lean formalization and its generator `tools/gen_third_chaos.py` were removed from the build in #1370 (the main
proof now uses Janson's comparison in every order, `Grothe/Janson/`); replay them at master `f5f4091d4`
(`git checkout f5f4091d4 && python3 tools/gen_third_chaos.py --check`).

Offline collar certificate regeneration (`numpy`, `scipy`, `clarabel`):

```sh
python3 research/conjecture-K/code/sharp-third-chaos-gemini-753f/make_collar_cert.py
```
