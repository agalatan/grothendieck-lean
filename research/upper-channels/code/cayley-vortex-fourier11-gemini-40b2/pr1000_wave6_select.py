#!/usr/bin/env python3
"""PR #1000 Wave 6: global selection over Wave 4 + Wave 5 contour candidates, exact 128-bit D30.

For a sweep of part penalties lambda, pick for each channel the candidate (and phase K_cut)
minimizing w_j * tail_j + lambda * parts_j, re-solve the LP, then compute exact D30 with a
fast integer-weight polish. Writes wave6_cert_<parts>.json for each frontier point.
"""
from __future__ import annotations

import json
import math
from fractions import Fraction
from pathlib import Path
import pickle
import sys
import time

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pr1000_wave3_emit_cert as w3  # noqa: E402
import pr1000_wave4_recert as w4  # noqa: E402
import campaign_big_wave5_cert as w5  # noqa: E402
from scipy.optimize import linprog  # noqa: E402

D128 = 1 << 128
HEADLINE_D30 = 712000497577275728893679482975
PR1000_D30 = 712000497586255998863530726815


_JOBS: list = []


def _run_exact(k):
    fn, pick = _JOBS[k]
    return fn(pick)


def log(m: str) -> None:
    print(m, flush=True)


def main() -> None:
    t0 = time.time()
    cert = json.loads((w4.DATA_DIR / "certificate.json").read_text(encoding="utf-8"))
    chs = cert["certified_new"]
    heads = pickle.loads((HERE / "wave4_heads.pkl").read_bytes())
    all_cands = pickle.loads((HERE / "wave5_cands.pkl").read_bytes())
    for i, c in enumerate(chs):
        key = (i, int(c["K_cut"]) if c["kind"] == "phase" else 250)
        all_cands[key] = w4.pareto_front(all_cands.get(key, []) + [c])
    ref = w4.load_ref()
    log(f"[load] {time.time() - t0:.0f}s")

    def iv_f(h):
        return np.array([(lo + hi) / (2.0 * D128) for lo, hi in h], dtype=np.float64)

    head_f = {k: iv_f(v) for k, v in heads.items()}
    base_f = [iv_f(h) for h in ref["base_heads"]]

    def lp_float(hl, tl):
        K = len(hl)
        n = max(len(h) for h in hl)
        H = np.zeros((n, K))
        for j, h in enumerate(hl):
            H[: len(h), j] = h
        c = np.concatenate([-(H[0] - np.array([float(t) for t in tl])), np.ones(n - 1)])
        I = np.eye(n - 1)
        A_ub = np.vstack([np.hstack([H[1:], -I]), np.hstack([-H[1:], -I])])
        A_eq = np.zeros((1, K + n - 1))
        A_eq[0, :K] = 1.0
        r = linprog(c, A_ub=A_ub, b_ub=np.zeros(2 * (n - 1)), A_eq=A_eq, b_eq=[1.0],
                    bounds=[(0, 1)] * K + [(0, None)] * (n - 1), method="highs")
        assert r.success
        return -r.fun, r.x[:K]

    orig_keys = [(i, int(c["K_cut"]) if c["kind"] == "phase" else 250) for i, c in enumerate(chs)]
    D0, w0 = lp_float(base_f + [head_f[k] for k in orig_keys], ref["base_tails"] + [Fraction(*c["tail_cap"]) for c in chs])
    log(f"[baseline] float bound {1 / D0:.13f}, 561 parts")

    def select(lam, w_ref):
        pick = []
        for i in range(len(chs)):
            best = None
            for (j, kc), cl in all_cands.items():
                if j != i:
                    continue
                for cand in cl:
                    cost = float(w_ref[6 + i]) * float(Fraction(*cand["tail_cap"])) + lam * w3.count_parts(cand)
                    if best is None or cost < best[0]:
                        best = (cost, kc, cand)
            pick.append((best[1], best[2]))
        return pick

    def eval_pick(pick):
        hl = base_f + [head_f[(i, kc)] for i, (kc, _) in enumerate(pick)]
        tl = ref["base_tails"] + [Fraction(*c["tail_cap"]) for _, c in pick]
        return lp_float(hl, tl)

    frontier = {}
    for lam in [0.0, 1e-13, 3e-13, 1e-12, 2e-12, 3e-12, 5e-12, 7e-12, 1e-11, 2e-11, 3e-11, 5e-11, 1e-10, 2e-10, 3e-10, 5e-10, 1e-9, 2e-9]:
        pick = select(lam, w0)
        D, wv = eval_pick(pick)
        pick = select(lam, wv)  # one re-weighting pass
        D, wv = eval_pick(pick)
        parts = sum(w3.count_parts(c) for _, c in pick)
        nmax = max(kc for kc, _ in pick)
        if parts not in frontier or 1 / D < frontier[parts][0]:
            frontier[parts] = (1 / D, lam, pick)
        log(f"  lambda={lam:.0e}: parts={parts:4d} n_max={nmax} float bound={1 / D:.13f} ({1 / D - 1 / D0:+.3e} vs PR#1000 float)")
        log("      " + " ".join(f"ch{i}:{w3.count_parts(c)}p/K{kc}" for i, (kc, c) in enumerate(pick)))

    def exact_d30(pick):
        all_heads = ref["base_heads"] + [heads[(i, kc)] for i, (kc, _) in enumerate(pick)]
        all_tails = ref["base_tails"] + [Fraction(*c["tail_cap"]) for _, c in pick]
        _, wl = eval_pick(pick)
        wl = np.maximum(wl, 0)
        wl /= wl.sum()
        K = len(all_heads)
        W = 10**15
        w_ints = [int(round(x * W)) for x in wl]
        w_ints[int(np.argmax(w_ints))] += W - sum(w_ints)

        def ev(wv):
            wq = [Fraction(w, W) for w in wv]
            s_iv = []
            for i in reversed(range(K)):
                if wv[i] == 0:
                    continue
                s_iv = w5.add_l([w5.mul_i(w5.of_rat_i(wq[i]), iv) for iv in all_heads[i]], s_iv)
            one = w5.of_rat_i(Fraction(1))
            a = w5.abs_sum(w5.add_l(s_iv, [(-one[1], -one[0])]))
            hb = (a * W) // D128 + 1
            while w5.of_rat_lo(Fraction(hb, W)) < a:
                hb += 1
            res = Fraction(hb, W) + sum(wq[i] * all_tails[i] for i in range(K))
            d = int((1 - res) * 10**30)
            assert Fraction(d, 10**30) == 1 - res
            return d, hb

        bd, bhb = ev(w_ints)
        big = int(np.argmax(w_ints))
        act = [i for i in range(K) if w_ints[i] > 0 and i != big]
        for step in (10_000, 1_000, 100, 10, 1):
            for i in act:
                for dl in (-step, step):
                    if w_ints[i] + dl < 0:
                        continue
                    cw = list(w_ints)
                    cw[i] += dl
                    cw[big] -= dl
                    d, hb = ev(cw)
                    if d > bd:
                        bd, bhb, w_ints = d, hb, cw
        keep = [i for i in range(6, K) if w_ints[i] > 0]
        return bd, bhb, w_ints

    log("\n--- exact D30 on frontier ---")
    todo = [parts for parts in sorted(frontier) if frontier[parts][0] <= 1 / D0 + 2e-7]
    import multiprocessing as mp
    _JOBS.clear()
    _JOBS.extend([(exact_d30, frontier[p][2]) for p in todo])
    with mp.get_context("fork").Pool(min(len(todo), 20)) as pool:
        exact_res = pool.map(_run_exact, range(len(todo)))
    for parts, (d30, hb, w_ints) in zip(todo, exact_res):
        fb, lam, pick = frontier[parts]
        # drop zero-weight new channels from the certificate (they would only add parts)
        new_chs, new_w = [], list(w_ints[:6])
        for i, (kc, c) in enumerate(pick):
            if w_ints[6 + i] > 0:
                new_chs.append(c)
                new_w.append(w_ints[6 + i])
        out = {"p_scale": 10**15, "w_scale": 10**15, "hb_scale": 10**15, "d_pow": 30,
               "hb_num": hb, "exact_D30": d30, "w_ints": new_w, "certified_new": new_chs}
        real_parts = sum(w3.count_parts(c) for c in new_chs)
        path = HERE / f"wave6_cert_{real_parts:03d}.json"
        path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
        K = 10**30 / d30
        flag = "KEEPS 1.4044934005" if d30 >= HEADLINE_D30 else ""
        log(f"  parts={real_parts:4d} ({len(new_chs)} new ch): exact K<= {K:.13f} ceil10={math.ceil(Fraction(10**40, d30)) / 1e10:.10f} "
            f"({K - 10**30 / PR1000_D30:+.3e} vs PR#1000) {flag} -> {path.name}  [{time.time() - t0:.0f}s]")


if __name__ == "__main__":
    main()
