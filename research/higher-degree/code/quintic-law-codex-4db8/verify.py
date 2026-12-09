#!/usr/bin/env python3
"""Exact parameter and obstruction checks for #1263. Agent-ID: codex-4db8.

Run from any directory with python3 -IB verify.py. No third-party packages.
The last calculation takes the JCLODD witness intervals as input. It does
not recompute the integrals that produced them.
"""
from fractions import Fraction as Q
from hashlib import sha256
import json
from pathlib import Path
import re


SRC = Path(__file__).resolve().parents[1] / "janson-tail-h8-content-gemini-41f5"
RECEIPT = "3fcadbb1f0e733a709304823a7c2af4888b288d2778fe8f461c6c93e6382e979"
CPP = "6954ec3322442e952dfc0f32b526a6dec0f326f57684b1589d93ef0134cf9050"
M = 10**6


def check(ok, msg):
    if not ok:
        raise ValueError(msg)


def pinned(name, digest):
    data = (SRC / name).read_bytes()
    check(sha256(data).hexdigest() == digest, f"source changed: {name}")
    return data.decode("utf-8")


def dy(v):
    sign, mant, power = v
    check(all(type(x) is int for x in v) and sign in (0, 1) and mant >= 0, "dyadic")
    return (-1)**sign * mant * Q(2)**power


def interval(obj):
    a, b = dy(obj["lo_dy"]), dy(obj["hi_dy"])
    check(a <= b, "reversed interval")
    return a, b


def pi_bounds():
    # Machin's identity, with adjacent alternating partial sums.
    def atan(k):
        x = Q(1, k)
        lo = sum((-1)**j*x**(2*j+1)/(2*j+1) for j in range(10))
        return lo, lo+x**21/21

    a, b = atan(5)
    c, d = atan(239)
    check(Q(314, 100) < 16*a-4*d < 16*b-4*c < Q(31415927, 10**7), "pi bounds")


def load():
    pi_bounds()
    data = json.loads(pinned("result.json", RECEIPT))
    source = pinned("certify_janson_h8.cpp", CPP)
    law = source.split("LAW_27 = {{", 1)[1].split("}};", 1)[0]
    matches = re.findall(r'\{"(0\.\d+)",\s*([0-9, \-]+), (?:true|false)\}', law)
    table = [(tag, list(map(int, items.split(",")))) for tag, items in matches]
    check(len(table) == len(dict(table)) == 27, "expected 27 different rows")
    check(table == [(r["tag"], r["ints"]) for r in data["theorem1_law_rows"]],
          "C++ and receipt disagree")
    return data, dict(table)


def margins(row):
    ell, beta, a, b, nu = [Q(i, M) for i in row]
    check(a < 0 and b < 0 and nu >= 0, "wrong parameter signs")
    # 1/sqrt(2) < r and sqrt(3) < t. Enclose every 0 <= v <= nu.
    r, t = Q(71, 100), Q(7, 4)
    check(2*r*r > 1 and t*t > 3, "root bounds")
    A = 1 + a
    B_lo, D_hi = -a + r*b, -a - r*b
    c1_lo, c0_hi = beta - t*nu, ell - 2*beta + t*nu
    vals = (A-4*D_hi, 3*B_lo-D_hi, ell-2*beta, c1_lo, 4*A*c1_lo-D_hi*c0_hi)
    check(min(vals) > 0, "outside the sufficient cone")
    return vals


def leading(data, rows):
    # The first block strictly dominates all other leading blocks, including
    # the conjugate pair taken together. No claim for finite energy.
    records = data["theorem3_ms_rows"]
    check([r["tag"] for r in records] == list(rows)[-14:], "wrong high rows")
    for row in records:
        g = [interval(v) for v in row["g2_origin_iv"]]
        check(len(g) == 5, "mode count")
        lower = [0 if a <= 0 <= b else min(a*a, b*b) for a, b in g]
        upper = [max(a*a, b*b) for a, b in g]
        check(Q(3, 2)*lower[0] > max(3*upper[1], Q(3, 4)*upper[2],
                                       Q(3, 2)*(upper[3]+upper[4])), "ambiguous maximum")


def obstruction(data, rows):
    w = data["theorem3_c3_monomial_witnesses"][0]
    p = data["theorem3_ms_rows"][0]
    check((w["piece"], w["row"], w["gam_1024"]) == ("P14", "0.8300", 454)
          and w["row"] == p["tag"], "wrong P14 witness")
    ell = Q(rows[w["row"]][0], M)
    a, b = Q(w["ta_6"], M), Q(w["tb_6"], M)
    lo, hi = interval(w["t_vis_iv"])
    u0, u1 = interval(w["u_rem_iv"])
    check(ell < a < lo <= hi < b, "wrong amplitude interval")
    # A weaker elementary pi bound suffices at the actual amplitude.
    check(0 < u0 <= u1 < Q(16, 25)*(Q(314, 400) - hi*hi), "remote radius")
    C = dy(p["C_star_g80lc_dy"])
    room = Q(1000, 1403) + ell**2 - (b-ell)**2 - C
    extra = (b-ell)**2 - (lo-ell)**2
    old = dy(w["budget_35_hi_dy"])
    gain = dy(w["gain_cert_lo_dy"])
    # The C++ receipt uses the literal 0.35. Take a lower bound on
    # both adjacent binary64 numbers to account for rounding.
    fraction = Q(349999, M)
    check(fraction < Q(7, 20) - Q(1, 2**54), "split rounding")
    check(0 < room <= old and extra >= 0, "room")
    full = room + extra + (old-room)/fraction
    check(0 < full < Q(6829, M) and gain > Q(10057, M), "endpoint estimates")
    check(gain-full > Q(3229, M) and gain > Q(147, 100)*full, "full deficit")
    print("P14 full budget <", Q(6829, M), "and gain minus budget >", Q(3229, M))
    print("Required curvature multiplier exceeds 147/100 for the same quadratic estimate.")


def main():
    data, rows = load()
    checks = [margins(v) for v in rows.values()]
    print("All 27 rows, from zero to the tabulated quintic coefficient.")
    for name, values in zip(("A-4D", "3B-D", "c0", "c1", "4A c1-D c0"), zip(*checks)):
        print(name, ">=", min(values))
    leading(data, rows)
    print("All 14 upper rows have a unique largest leading block, mode 0.")
    obstruction(data, rows)


if __name__ == "__main__":
    main()
