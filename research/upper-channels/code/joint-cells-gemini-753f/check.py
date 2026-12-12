# research/upper-channels/code/joint-cells-gemini-753f/check.py
"""Verify the four-channel upper bound with refitted cells, primitive triples, and (480,420) odd polynomials."""

from functools import lru_cache
import json
from math import comb, factorial
from multiprocessing import get_context
from pathlib import Path
import sys
from flint import acb, acb_poly, arb, ctx, fmpq as Q, fmpz_mat, fmpz_poly

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "two-bounds-codex-0ee5"))
sys.path.insert(0, str(HERE.parent / "bridge-codex-0ee5"))

from check_prefix import read_words, require
from inputs import B, DATA, N_MAIN, NREF, R_DEN, radial, workers

ctx.prec = 160
D = 10**15
S = 10**18
ORD_MAIN = 2 * N_MAIN + 1
ORD_REFL = 2 * NREF + 1

DEG_QUARTIC = 751
RATE_QUARTIC = Q(84, 100)
R_POLY = Q(51, 50)
QUARTIC_BOUNDS = [(101500, 165), (100496, 220), (100338, 225)]

DEG_REFL = 12000
FAST = Q(99, 100)
SLOW = Q(1, 2)
ALPHA_LARGE = Q(4, 100)
SMALL = Q(100050037, 10**8)
LARGE = Q(118, 100)

ERR_MAIN = Q(2930326118, S)
ERR_REFL = Q(57000000, S)
AUX_TAIL_CAP = Q(28585964000, S)
QUARTIC_D_CAP = Q(24345, 10**9)
QUARTIC_TAIL_CAP = Q(1170042485, S)

# Checked against exact N_MAIN=1920, NREF=10000 enclosures on the refitted cell tables:
BUDGETS = {
    "refl_det_num": 2162308,
    "refl_energy_num": 19587502,  # in 10^-12
    "refl_res_tail": 42776342067,  # in 10^-18
    "refl_poly_tail": 1,  # in 10^-18
    "refl_tail": 42776342069,  # in 10^-18
    "linear_floor": 712084682687534276,  # in 10^-18
    "loss_ceil": 21567405217,  # in 10^-18
    "cost_ceil": 12382519555,  # in 10^-18
    "slope_floor": 712084648737609504,  # in 10^-18
    "upper_ceil": 1404327423394,  # in 10^-12
}


def sq(x):
    return x.real**2 + x.imag**2


def contractive(a, b, c):
    x = 1 - sq(a) - sq(b)
    y = 1 - sq(c) - sq(b)
    return bool(x > 0 and x * y > sq(a.conjugate() * b + b.conjugate() * c))


def contour_test(j, M, k, ct, st, a, b, c):
    g = 1 - 2 * j
    u = 1 - j
    x = ct * a + st * b
    y = ct * b + st * c
    if k == 1:
        z = ct * x + st * y
        return bool(
            all(sq(g + sign * 2 * j * z) < 1 for sign in (-1, 1))
            and M * (2 * j) * (u + j * sq(z)) > 1
        )
    if k == 2:
        p, q = 2 * j * x, 2 * j * y
        A = 1 - g * g - sq(p) - sq(q)
        Bm = 1 - g * g - sq(p)
        Cm = 1 - g * g - sq(q)
        X = 2 * g * p.real
        Y = 2 * g * q.real
        Z = -p.conjugate() * q
        det = A * Bm * Cm - A * sq(Z) - Bm * Y**2 - Cm * X**2 + 2 * X * Y * Z.real
        return bool(
            A > 0
            and A * Bm > X**2
            and det > 0
            and M**2 * (2 * j) ** 3 * u * (u + j * (sq(x) + sq(y))) ** 2 > 1
        )
    require(k == 3, "invalid contour block index")
    for sign in (-1, 1):
        m = sign * 2 * j
        if not contractive(g + m * a, m * b, g + m * c):
            return False
    det = u * u + u * j * (sq(a) + 2 * sq(b) + sq(c)) + j * j * sq(a * c - b * b)
    return bool(M * (2 * j) ** 2 * det > 1)


def quartic_residual(edges, cr, j, bits=22):
    n = len(edges) - 1
    require(
        n == 160
        and edges[0] == 0
        and edges[-1] == 1536
        and all(u < v for u, v in zip(edges, edges[1:]))
    )
    c = cr[18]
    require(len(c) == n * n)
    a = [(-arb(2 * j) * arb(Q(x, 256)) ** 2).exp() for x in edges]
    p = [x - y for x, y in zip(a, a[1:])]
    val = sum(p[k] * sum(c[n * k + h] * p[h] for h in range(n)) for k in range(n))
    return 2 * (1 - val / 2 ** (4 * bits))


def check_errors(n_main=N_MAIN, nref=NREF):
    require(0 < n_main <= 1920 and 0 < nref <= 10000 and B == 2**58)
    # Signed 128-bit dot-product non-overflow check: n_main * B^2 + B/2 < 2^127.
    require(n_main * B * B + B // 2 < 2**127)
    require(555**2 >= n_main * 160)
    a_m = 555 * 160 + 2 * 160 + 555
    mode_m = a_m + 161 * 555 + n_main
    require(mode_m < 182000)
    rot_m = 18 * (n_main + 1) ** 2
    eps_m = Q(6 * mode_m + 4 * n_main + 4 * rot_m + 4 * n_main * n_main, B)
    require(3 * eps_m + Q(1, 10**18) < ERR_MAIN)

    require(1265**2 >= nref * 160)
    a_r = 1265 * 160 + 2 * 160 + 1265
    mode_r = a_r + 161 * 1265 + nref
    eps_r = Q(13 * mode_r, B)
    require(3 * eps_r + Q(82 * nref * nref + 8 * nref**3, 2**90) < ERR_REFL)


def verify_quartic_contours(data=DATA):
    old_prec = ctx.prec
    ctx.prec = 1024
    try:
        ct_i, st_i, h_i, se_i, ce_i, d_i = data["cell_params"]
        require(
            min(ct_i, st_i, h_i, se_i, ce_i, d_i) > 0
            and ct_i**2 + st_i**2 == h_i**2
            and se_i**2 + ce_i**2 == d_i**2
        )
        ct, st, se = arb(Q(ct_i, h_i)), arb(Q(st_i, h_i)), arb(Q(se_i, d_i))
        a = ct * ct + st * st * se
        b = ct * st * (1 - se)
        c = st * st + ct * ct * se

        p_ints, q_ints = data["p_ints"], data["q_ints"]
        require(
            len(p_ints) > 0
            and len(q_ints) > 1
            and q_ints[0] == 0
            and sum(map(abs, p_ints)) <= D
            and sum(map(abs, q_ints)) <= D
        )
        polys = [[Q(x, D) for x in p_ints], [Q(x, D) for x in q_ints]]
        P, Qp = [acb_poly(p) for p in polys]
        j = Q(42, 100)
        for k, (rr, mm) in enumerate(QUARTIC_BOUNDS, 1):
            r = arb(Q(rr, 100000))
            M = arb(Q(mm, 100))
            Dp, Dq = [
                acb_poly([(2 * n + 1) * v for n, v in enumerate(poly)])
                for poly in polys
            ]
            Ap, Aq = [
                sum(
                    abs(arb(v)) * (2 * n + 1) ** 2 * r ** (2 * n + 1)
                    for n, v in enumerate(poly)
                )
                for poly in polys
            ]

            def leaf(v, h_arc):
                si, co = (arb(Q(2 * v + 1, 4 * h_arc)) * arb.pi()).sin_cos()
                t = r * acb(co, si)
                delta = arb.pi() / (4 * h_arc)

                def value(poly, deriv, acc):
                    z = t * poly(t * t)
                    dz = acb(0, 1) * t * deriv(t * t)
                    rem = acc * delta**2 / 2
                    return z + acb(
                        arb(0, abs(dz.real) * delta + rem),
                        arb(0, abs(dz.imag) * delta + rem),
                    )

                pv = value(P, Dp, Ap)
                qv = value(Qp, Dq, Aq)
                return contour_test(
                    arb(j),
                    M,
                    k,
                    ct,
                    st,
                    a * a * pv + b * b * qv,
                    b * (a * pv + c * qv),
                    b * b * pv + c * c * qv,
                )

            def walk(v, h_arc):
                if leaf(v, h_arc):
                    return 1
                require(h_arc < 2**32, f"contour {k} subdivision overflow")
                return walk(2 * v, 2 * h_arc) + walk(2 * v + 1, 2 * h_arc)

            arcs = walk(0, 1)
            print(
                f"Quartic contour block {k} (r={rr/1e5}, M={mm/100}): {arcs} arcs",
                flush=True,
            )
        return polys
    finally:
        ctx.prec = old_prec


def verify_quartic_tail(edges, cr, polys):
    n_q = (DEG_QUARTIC + 1) // 2
    require(DEG_QUARTIC == 2 * n_q - 1)
    h = len(edges) - 1
    require(h == 160 and len(cr) == 36)
    diff = quartic_residual(edges, cr, RATE_QUARTIC / 2, 22)
    require(0 < diff < arb(Q(141, 10**6)))

    @lru_cache(None)
    def table(a_ord):
        row = radial((a_ord, edges, n_q, RATE_QUARTIC))
        require(len(row) == h * n_q)
        return fmpz_mat(n_q, h, row.tolist())

    d88 = 2**88
    err = h * (2 * B + h) * d88
    credit = 0
    for m in range(-4, 7):
        if m == 1:
            continue
        row = cr[17 + m]
        require(len(row) == h * h and max(map(abs, row)) <= d88)
        a_ord, b_ord = abs(m), abs(1 - m)
        v = table(a_ord) * fmpz_mat(h, h, row) * table(b_ord).transpose()
        n = (DEG_QUARTIC - a_ord - b_ord) // 2 + 1
        require(0 < n <= n_q)
        credit += sum(
            max(0, abs(int(v[i, k])) - err) ** 2 for i in range(n) for k in range(n - i)
        )
    ctx.prec = 160
    d = diff - arb(Q(credit, (d88 * B**2) ** 2))
    phase = 1 - arb.pi() / 4 * sum(
        Q(comb(2 * k, k) ** 2, 16**k * (k + 1)) for k in range(n_q)
    )
    require(0 < d < arb(QUARTIC_D_CAP) and 0 < phase <= 2 * (RATE_QUARTIC / 2))

    def tail_fac(rr, mm):
        r = arb(Q(rr, 100000))
        return arb(Q(mm, 100)) * r ** (-ORD_MAIN) / (1 - r ** (-4)).sqrt()

    prices = [
        phase * tail_fac(*QUARTIC_BOUNDS[0]),
        2 * (phase * d).sqrt() * tail_fac(*QUARTIC_BOUNDS[1]),
        d * tail_fac(*QUARTIC_BOUNDS[2]),
    ]
    mass = max(
        [Q(1)]
        + [sum(abs(v) * R_POLY ** (2 * i + 1) for i, v in enumerate(p)) for p in polys]
    )
    require(1 + Q(141, 10**6) < (Q(6, 5) * RATE_QUARTIC) ** 2)
    require(2 * Q(6, 5) + Q(6, 5) ** 2 < 4)
    prices.append(arb(mass) ** DEG_QUARTIC * 4 / arb(R_POLY) ** ORD_MAIN)
    tot = sum(prices)
    print("Quartic projected residual", d, "tail", tot, flush=True)
    require(tot < arb(QUARTIC_TAIL_CAP))
    return tot


def contour_det(rate, alpha, rho):
    a, b = rate * rho, (1 - rate) * rho**3
    require(0 < alpha < 1 and 0 < b < a and a - b < 1)
    require((1 - alpha) * (a - 9 * b) >= 4 * alpha * a * b)
    return 1 / (alpha * (1 - alpha / 2 + alpha * (a - b) ** 2 / 2))


def check_hardy_rat(num_deg, rho, size, limit):
    require(rho > 1 and size > 0 and limit > 0)
    require(size**2 < limit**2 * rho ** (2 * num_deg - 4) * (rho**4 - 1))


_REFL_CTX = {}


def _refl_proj_worker(m):
    u, h, w, den, re, im = (
        _REFL_CTX["u"],
        _REFL_CTX["h"],
        _REFL_CTX["w"],
        _REFL_CTX["den"],
        _REFL_CTX["re"],
        _REFL_CTX["im"],
    )
    n = (DEG_REFL - m) // 2 + 1
    tab = radial((m, u, n, FAST))
    left = fmpz_mat(n, h, [tab[i * 160 + j] for i in range(n) for j in range(h)])
    orig_m = [0] * (h * w)
    proj_m = [0] * w
    thresh = h * den
    for k in sorted({40 + m, 40 - m}):
        if k < 0:
            continue
        for row in (re[k], im[k]):
            require(len(row) == h * w and max(map(abs, row)) <= den)
            for i, z in enumerate(row):
                orig_m[i] += z * z
            prod_mat = left * fmpz_mat(h, w, row)
            for r_i in range(n):
                for c_j in range(w):
                    val = abs(int(prod_mat[r_i, c_j])) - thresh
                    if val > 0:
                        proj_m[c_j] += val * val
    return orig_m, proj_m


def exp_weights(edges, rate):
    y = [(-arb(rate * Q(x * x, 65536))).exp() for x in edges]
    return [a - b for a, b in zip(y, y[1:])]


def verify_reflected_tail(u, v, re, im, data=DATA, budgets=BUDGETS):
    fast_q = Q(data["first"], R_DEN)
    a_det = contour_det(fast_q, FAST, SMALL)
    det_cap = Q(budgets["refl_det_num"], 10**6)
    c_large = Q(1) / (ALPHA_LARGE * (1 - ALPHA_LARGE / 2))
    require(3 * c_large / FAST < 79)
    for r_i in data["r"]:
        rq = Q(r_i, R_DEN)
        b_det = contour_det(rq, SLOW, SMALL)
        require(a_det * b_det < det_cap)
        contour_det(rq, ALPHA_LARGE, LARGE)

    bits = data["bits"]
    require(bits == 15)
    den = 2 ** (33 + 3 * bits)
    h, w = len(u) - 1, len(v) - 1
    require(h <= 160 and len(re) == len(im) == 82)
    _REFL_CTX.update(u=u, h=h, w=w, den=den, re=re, im=im)
    with get_context("fork").Pool(workers()) as pool:
        parts = list(pool.imap(_refl_proj_worker, range(42)))

    ctx.prec = 160
    xw, yw = exp_weights(u, FAST), exp_weights(v, SLOW)
    orig = [sum(p[0][i] for p in parts) for i in range(h * w)]
    proj = [sum(p[1][j] for p in parts) for j in range(w)]
    full = sum(xw[i] * yw[j] * orig[i * w + j] for i in range(h) for j in range(w)) / den**2
    low = sum(bw * z for bw, z in zip(yw, proj)) / (B * den) ** 2
    res_energy = full - low
    energy_cap = Q(budgets["refl_energy_num"], 10**12)
    print("Reflected weighted energy", full, "projection residual", res_energy, flush=True)
    require(0 < res_energy < arb(energy_cap))

    growth = fast_q * LARGE + (1 - fast_q) * LARGE**3
    res_tail_cap = Q(budgets["refl_res_tail"], S)
    poly_tail_cap = Q(budgets["refl_poly_tail"], S)
    tot_cap = Q(budgets["refl_tail"], S)
    check_hardy_rat(ORD_REFL, SMALL, det_cap * energy_cap, res_tail_cap)
    check_hardy_rat(ORD_REFL, LARGE, 79 * growth**DEG_REFL, poly_tail_cap)
    require(res_tail_cap + poly_tail_cap < tot_cap)
    print("Reflected tail <", tot_cap, flush=True)
    return tot_cap


def main_head(path, data=DATA, n_main=N_MAIN):
    p, q = data["p_ints"].copy(), data["q_ints"].copy()
    require(sum(map(abs, p)) <= D and sum(map(abs, q)) <= D and q.pop(0) == 0)
    p[0] -= D
    q[0] += D
    h = 13
    beta = 2 * n_main * max(Q(sum(map(abs, p)), D), Q(sum(map(abs, q)), 3 * D))
    require(beta < Q(1, 6) and 4 * beta ** (h + 1) / factorial(h + 1) < Q(1, 10**18))
    counts = [min(2 * k + 2, n_main - k) for k in range(n_main)]
    weights = read_words(path, sum(counts), False)
    choose = [[comb(i, j) for j in range(h + 1)] for i in range(2 * n_main)]
    moments = [[[0] * n_main for _ in range(h + 1 - i)] for i in range(h + 1)]
    mass = 0
    idx = 0
    first_two = []
    for k, count in enumerate(counts):
        for v in range(count):
            w = weights[idx]
            idx += 1
            if k == 0:
                first_two.append(Q(w, B * B))
            mass += w
            if not w:
                continue
            n = k + v
            u = 2 * k + 1 - v
            if v % 2:
                w = -w
            for i, t in enumerate(choose[u]):
                if not t:
                    break
                z = t * w
                for row, b_c in zip(moments[i], choose[v]):
                    if not b_c:
                        break
                    row[n] += z * b_c
    require(mass < 2 * B * B)
    print("Main head mass", arb(Q(mass, B * B)), "perturbation budget", arb(beta), flush=True)
    x, y = fmpz_poly(p), -fmpz_poly(q)
    total = fmpz_poly([])
    for i, rows in enumerate(moments):
        for j, r in enumerate(rows):
            total += ((x**i) * (y**j) * fmpz_poly(r)).truncate(n_main) * D ** (h - i - j)
    den = B * B * D**h
    return first_two, [Q(total[k], den) for k in range(n_main)]


def check_linear_direct(edges, cr, first_two, data=DATA):
    ctx.prec = 160
    r = [arb(Q(a, 256)) for a in edges]
    mass = [(-x * x).exp() for x in r]
    radial_m = [arb.pi().sqrt() * x.erf() / 2 - x * y for x, y in zip(r, mass)]
    p = [a - b for a, b in zip(mass, mass[1:])]
    m = [b - a for a, b in zip(radial_m, radial_m[1:])]
    x = sum(m[i] * sum(p[j] * cr[18][160 * i + j] for j in range(160)) for i in range(160)) / 2**88
    y = sum(p[i] * sum(m[j] * cr[17][160 * i + j] for j in range(160)) for i in range(160)) / 2**88
    a, b, h, d, _, g = data["cell_params"]
    for est, val in zip(first_two, [(a * x - b * d * y / g) / h, (b * x + a * d * y / g) / h]):
        lo, hi = arb(est - ERR_MAIN), arb(est + ERR_MAIN)
        require(lo <= val * val and val * val <= hi, "degree-one energy check failed")
    print("Both degree-one energies verified by direct integration", flush=True)


def verify_transfer_budgets(a_lin, loss, w_ints, refl_tail_cap, budgets=BUDGETS):
    require(len(w_ints) == 2 + len(DATA["r"]) and min(w_ints) > 0 and sum(w_ints) == D)
    w_aux, w_main = Q(w_ints[0], D), Q(w_ints[1], D)
    w_refl = Q(sum(w_ints[2:]), D)
    cost = (
        w_aux * AUX_TAIL_CAP
        + w_main * (QUARTIC_TAIL_CAP + ERR_MAIN)
        + w_refl * (refl_tail_cap + ERR_REFL)
    )
    cost_ceil = Q(budgets["cost_ceil"], S)
    lin_floor = Q(budgets["linear_floor"], S)
    loss_ceil = Q(budgets["loss_ceil"], S)
    slope_floor = Q(budgets["slope_floor"], S)
    upper_ceil = Q(budgets["upper_ceil"], 10**12)
    require(cost < cost_ceil)
    require(a_lin > arb(lin_floor))
    require(loss < arb(loss_ceil))
    require(lin_floor - loss_ceil - cost_ceil == slope_floor)
    slope = a_lin - loss - arb(cost)
    require(slope_floor > 0 and slope > arb(slope_floor))
    require(1 / slope_floor < upper_ceil and 1 / slope < arb(upper_ceil))
    return cost, slope, upper_ceil


def check(energy_path, signed_path):
    if not __debug__:
        raise RuntimeError("Enable assertions for the archived cell parsers")
    import bridge

    check_errors()
    w_ints = DATA["w_ints"]
    require(sum(w_ints) == D and min(w_ints) > 0 and len(w_ints) == 2 + len(DATA["r"]))
    edges, cr = bridge.coefficients(HERE / "sines.txt")
    polys = verify_quartic_contours(DATA)
    verify_quartic_tail(edges, cr, polys)

    u, v, re, im = bridge.phase.phase_cells(HERE / "phase.txt", DATA["bits"])
    refl_tail_cap = verify_reflected_tail(u, v, re, im, DATA)

    aux, p_aux, q_aux, at_aux = bridge.helpers()[0]
    require(at_aux <= AUX_TAIL_CAP)
    prev = bridge.head(aux, p_aux, q_aux)

    first_two, main_vals = main_head(energy_path, DATA)
    check_linear_direct(edges, cr, first_two, DATA)

    ctx.prec = 160
    total = [prev[2 * i + 1] * w_ints[0] if i <= 250 else arb(0) for i in range(NREF)]
    for i, val in enumerate(main_vals):
        total[i] += arb(val) * w_ints[1]
    signed_vals = read_words(signed_path, NREF * len(DATA["r"]), True)
    for j, weight in enumerate(w_ints[2:]):
        off = j * NREF
        for i in range(NREF):
            total[i] += arb(Q(signed_vals[off + i], 2**90)) * weight

    a_lin = total[0] / D
    loss = sum(map(abs, total[1:])) / D
    cost, slope, upper_ceil = verify_transfer_budgets(a_lin, loss, w_ints, refl_tail_cap)
    u_num = BUDGETS["upper_ceil"]
    dec = f"{u_num // 10**12}.{u_num % 10**12:012d}"
    print("Linear", a_lin, "nonlinear", loss, "cost", arb(cost), flush=True)
    print("Slope", slope, "upper", 1 / slope, flush=True)
    print(f"PASS  K < {dec}", flush=True)


if __name__ == "__main__":
    check(sys.argv[1], sys.argv[2])
