#!/usr/bin/env python3
"""Independent diagnostics for the 0.742 XY proof.

Gaussian integer operations on the small Pauli matrices are exact.
Rational arithmetic rechecks the encoded leaf witnesses directly, without
calling the subdivision generator. The formal certificate is checked in Lean.
"""
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
from math import floor
from pathlib import Path
import re
from verify import Refined as R, require, series


def matmul(a, b):
    return [[sum(x * y for x, y in zip(row, col)) for col in zip(*b)] for row in a]


def kron(a, b):
    return [[x * y for x in row for y in row2] for row in a for row2 in b]


def combine(*terms):
    n = len(terms[0][1])
    return [[sum(t * m[i][j] for t, m in terms) for j in range(n)] for i in range(n)]


def pauli():
    I, X, Y, Z = [[1, 0], [0, 1]], [[0, 1], [1, 0]], [[0, -1j], [1j, 0]], [[1, 0], [0, -1]]
    XX, YY, ZZ, II = [kron(P, P) for P in [X, Y, Z, I]]
    H = combine((1, XX), (1, YY))
    require(matmul(H, H) == combine((2, II), (-2, ZZ)))
    v = [0, 1, 1, 0]
    require(combine((1, II), (1, H), (-1, ZZ)) == [[2 * i * j for j in v] for i in v])
    # Off-diagonal coefficient of q_ij q_ik in the squared local interaction.
    a = kron(H, I)
    b = combine((1, kron(kron(X, I), X)), (1, kron(kron(Y, I), Y)))
    require(combine((1, matmul(a, b)), (1, matmul(b, a))) == kron(I, combine((2, H))))
    # Four times the triplet projection, tensored with a spectator qubit.
    triplet = kron(combine((1, II), (1, H), (-1, ZZ)), I)
    require(matmul(triplet, triplet) == combine((4, triplet)))
    for op in (XX, YY):
        require(matmul(kron(op, I), triplet) == triplet)
    # The two images from a different leaf have opposite XX eigenvalues,
    # and both belong to the ZZ = +1 sector.
    for sign, op in ((1, X), (-1, Y)):
        image = matmul(kron(kron(op, I), op), triplet)
        require(matmul(kron(XX, I), image) == combine((sign, image)))
        require(matmul(kron(ZZ, I), image) == image)
    for i, j, k in product((-1, 1), repeat=3):
        require(1 + i * j + i * k + j * k >= 0)
    print("Pauli squares, cross terms, triplet images and ZZ triangle passed")


def pair():
    # Coordinates are in the two local eigenbases. Z is the in-plane
    # longitudinal axis, X the in-plane transverse one in these coordinates.
    I, X, Z = [[1, 0], [0, 1]], [[0, 1], [1, 0]], [[1, 0], [0, -1]]
    for n in R.indices:
        m, attenuation, gain = 1000, R.loss[n], R.boost[n]
        norm_sq = m * m + n * n
        for sign in (-1, 1):
            v = [m, 0, 0, n * sign]

            def expect(P, Op):
                M = kron(P, Op)
                return Q(sum(v[i] * M[i][j] * v[j] for i in range(4) for j in range(4)), norm_sq)

            require(expect(I, I) == expect(Z, Z) == 1)
            require(expect(I, Z) == expect(Z, I) == 1 - attenuation)
            require(expect(I, X) == expect(X, I) == expect(X, Z) == expect(Z, X) == 0)
            require(expect(X, X) == sign * gain)
            # Equal-bit and unequal-bit amplitudes before the common normalization.
            lo, hi = m - n * sign, m + n * sign
            require(lo**2 + hi**2 == 2 * norm_sq)
            require(Q(lo * hi, norm_sq) == 1 - attenuation)
            require(Q(hi**2, norm_sq) == 1 + sign * gain)
    print(f"All {len(R.indices)} profiles, Schmidt signs, polarizations and transverse correlations passed")


def cuts():
    # Check every cut of a weighted nonbipartite example. The comparison
    # matching is unrestricted, while the fractional one uses crossing edges.
    weights = {(0, 1): 2, (0, 2): 5, (1, 2): 3, (1, 3): 7, (2, 4): 1, (3, 4): 4}
    rows = {i: sum(w for e, w in weights.items() if i in e) for i in range(5)}
    matchings = []
    for mask in product((False, True), repeat=len(weights)):
        edges = [e for e, use in zip(weights, mask) if use]
        if len(set().union(*edges)) == 2 * len(edges):
            matchings.append(edges)
    for angles in ((0,) * 6, (-1, Q(-1, 2), 0, Q(1, 2), 1, Q(1, 3))):
        t = dict(zip(weights, angles))
        rates = {e: w * (25 - 18 * t[e]) for e, w in weights.items()}
        totals = {i: sum(rates[e] for e in weights if i in e) for i in rows}
        shares = {}
        for i in rows:
            mean = sum(Q(w, rows[i]) * t[e] for e, w in weights.items() if i in e)
            require(totals[i] == rows[i] * (25 - 18 * mean))
        for e in weights:
            shares[e] = min(Q(rates[e], totals[i]) for i in e)
        for i in rows:
            require(sum(shares[e] for e in weights if i in e) <= 1)
        for scores in ((1,) * 6, (6, 2, 4, 1, 4, 3)):
            profit = {e: weights[e] * s for e, s in zip(weights, scores)}
            best = max(sum(profit[e] for e in m) for m in matchings)
            for signs in product((-1, 1), repeat=len(rows)):
                require(sum(shares[i, j] * profit[i, j] for i, j in weights
                            if signs[i] != signs[j]) <= best)
    print("Both tilt profiles and all cuts passed the matching comparison")


def algebra():
    # The clipped excess ranges from zero to (1-alpha)(1+t). Check
    # signed_loss after multiplication by delta, with unmatched vertices,
    # unequal losses, both clipping branches and the antipodal endpoints.
    require(R.theta == 1 - R.delta and 1 - R.alpha <= R.delta / 2)
    losses = [R.loss[i] for i in (0, 1, 130, 268, 269)] + [R.delta]
    for t in (Q(-1), Q(-999999, 1000000), Q(-1, 2), Q(0), Q(2, 5), Q(1)):
        base = R.alpha * (1 + t) - 1
        moments = [t]
        if -1 < t < 0:
            moments.append(t / 2)
        elif 0 < t < 1:
            moments.extend([base, (base + t) / 2])
        for a, b, moment in product(losses, losses, moments):
            clipped = min(moment, t)
            ex = clipped - base
            require(0 <= ex <= (1 - R.alpha) * (1 + t))
            retained = (1 - a) * (1 - b)
            lhs = clipped - retained * moment
            rhs = R.charge(a, t) + R.charge(b, t) + (1 - R.theta) * ex
            parts = ((R.delta - a) * (R.delta - b) * ex,
                     a * b * (R.delta * (R.alpha - Q(1, 2)) * (1 + t) - R.theta * ex),
                     R.delta * (a - b)**2 * (1 - t) / 4,
                     R.delta * retained * (moment - clipped))
            require(min(parts) >= 0 and R.delta * (rhs - lhs) == sum(parts))
    # ZZ Schur vertex completion identity.
    for y in (Q(0), Q(1, 3), Q(1)):
        for s in (Q(-1), Q(0), Q(1, 2)):
            b_sq = s * s + Q(1, 5)
            res = ((y - s)**2 + b_sq - s**2) / (1 + y)
            lhs = R.h0**2 * y + (2 * R.h0 * R.tau(y) / (1 + y)) * s
            rhs = R.h0**2 * res + R.zz_cost(y) / (1 + y)
            gap = ((R.h0 * (y - s) + R.tau(y))**2 + R.h0**2 * (b_sq - s**2)) / (1 + y)
            require(gap >= 0 and rhs - lhs == gap)
    # Moving the center in the covariance bound needs no division by 1-z^2.
    for u, v, z, h in product([Q(k, 3) for k in range(-3, 4)], repeat=4):
        require((h + 4 * v * v) * (h * (1 - z * z) - 4 * u * u) + (4 * u * v + z * h)**2
                == h * (h + 4 * v * v - 4 * (u - v * z)**2))
    # Projection at an arbitrary signed shift, including vanishing residuals.
    for a, b, weight in product((Q(-2), Q(0), Q(1, 3)), (Q(0), Q(3, 5)), (Q(0), Q(2, 5), Q(999999, 10**6))):
        gap = (a + b)**2 - weight * a**2 + weight * b**2 / (1 - weight)
        require(gap == ((1 - weight) * a + b)**2 / (1 - weight))
    require(R.h0 == R.t0 == -R.t1)
    for y, q in product((Q(0), Q(1, 2), Q(1)), repeat=2):
        numerator = max(0, 2 * R.h0 * q - R.h0 * (1 - y) + R.tau(y))**2
        require(R.zz_credit(y, q) == (numerator / (q * (1 + y)) if q else 0))
    print("Clipped signed loss, ZZ Schur credit, projection and covariance identities passed")


def audit_cover(root):
    """Decode the emitted proof tree and recheck all witnesses over rationals."""
    U = 10**6
    terms = series()

    # Reconstruct the verifier's outward grid rounding from rational
    # polynomials, without using the generator's integer coefficient tables.
    def down(x, scale=U):
        return Q(floor(x * scale), scale)

    def above(x, scale=U):
        return Q(1 + floor(x * scale), scale)

    @lru_cache(None)
    def phase(l, h):
        lo, hi = Q(l, U) - 1, Q(h, U) - 1
        absolute = R.curve(max(Q(0), lo, -hi))
        bounds = []
        if lo <= 0:
            bounds.append((1 - R.alpha) * (1 + lo))
        if hi >= 0:
            start = max(Q(0), lo)
            r = max(start, min(Q(6164, 10000), hi))
            value = sum(a * r**j for j, a in enumerate(terms))
            slope = sum(j * a * r**(j - 1) for j, a in enumerate(terms) if j)
            tangent = value + min(slope * (t - r) for t in (start, hi))
            bounds.append(max(0, min(tangent, (1 - R.alpha) * (1 + start))))
        return down(absolute), down(R.J * R.theta * min(bounds))

    @lru_cache(None)
    def star(l, h):
        lo, hi = Q(l, U), Q(h, U)

        def B(y):
            return 2 * (R.gamma - R.c) * (1 + y) - R.L * (1 - y)

        def P_pol(a, b):
            return ((1 - R.c) * R.alpha * (1 + a) * (1 + b)
                    - (R.t0 + (R.h0 + R.t1) * a) * (R.t0 + (R.h0 + R.t1) * b)
                    - R.h0**2 * (a + b) / 2
                    - R.gamma * (1 + (a + b) / 2) - R.L * (a + b) / 2)

        centers = []
        for a, b in ((lo, lo), (lo, hi), (hi, hi)):
            p = P_pol(a, b)
            require(p > 0)
            centers.append(4 * p / (B(a) + B(b)))
        ratios4 = []
        for a, b, c in ((lo, lo, lo), (lo, lo, hi), (lo, hi, hi), (hi, hi, hi)):
            n3 = B(a) * B(b) + B(a) * B(c) + B(b) * B(c) - 4 * R.L * (P_pol(a, b) + P_pol(a, c) + P_pol(b, c))
            d3 = (1 + a) * P_pol(b, c) + (1 + b) * P_pol(a, c) + (1 + c) * P_pol(a, b)
            require(d3 > 0)
            ratios4.append(n3 / d3)
        up = min(2 * R.L / (1 + lo), max(Q(1) / (1 + lo), max(ratios4) / 2))
        low_s = max(Q(2) / (1 + hi), min(ratios4))
        center_lo = min(B(lo) / (2 * (R.L + Q(1, 2))), min(centers))
        center_hi = min(B(hi) / (2 * (R.L + Q(1, 2))), max(centers))
        z_lo = 4 * R.zeta(hi)
        return above(up), down(low_s), down(center_lo), above(center_hi), down(z_lo)

    @lru_cache(32768)
    def cap(l, h, t):
        lo, hi, t = Q(l, U), Q(h, U), Q(t, U) - 1
        # The same small offset in both polynomials keeps the denominator
        # positive at y = t = 1. Adding it is valid since q ≤ 1.
        eps = Q(1, U**2)
        return above(min((1 + hi) / 2, max(
            (1 - a * b + Q(4, 100000) + eps) / (2 - (a + b) * t + eps)
            for a, b in ((lo, lo), (lo, hi), (hi, hi)))))

    def endpoint_charge_up(s, y_up, q_lo, q_hi):
        uc = R.unit_cost(s, y_up)
        return above(uc / q_lo) if uc >= 0 else -down(-uc / q_hi)

    # Index 511 stands for a uniform bound using bid 200. Its second
    # endpoint costs at most zero, including totalized division at r = 0.
    s = R.loss[200]
    require(R.alpha > s / 4 and R.unit_cost(s, Q(5, 100)) <= 0 <= R.unit_cost(s, 1))
    require(R.boost[200] * R.curve(0) - R.charge(s, 1) / Q(2, 5)
            + 2 * R.charge(s, Q(3, 10)) >= Q(1, 10))

    def row(q_lo, q_hi, d, m, M, shift, strength):
        # q and m range independently in their enclosures. The sign of
        # the shift chooses which endpoint bounds the linear terms.
        lo, hi = sorted((d * shift * q_lo, d * shift * q_hi))
        cost = d * shift**2
        center = 2 * d * shift * (m if shift >= 0 else M)
        bonus = down(d * strength * max(0, q_lo + m - shift)**2 / 2, U**3)
        risk = above(d * strength * (1 - q_lo)**2 / (4 * (1 - strength)), U**3)
        return lo, hi, cost, center, bonus, risk

    def leaf(box, tag, k, f, g, i, j):
        (l, h), y, v, (u, a), (w, b) = box
        require(i < U and j < U)
        u, w = Q(max(u, w), U), Q(w, U)
        Y, V = Q(y[1], U), Q(v[1], U)
        require(k in R.indices or (k == 511 and l >= 1300000 and u >= Q(2, 5) and V <= Q(5, 100)))
        m = Y * V
        a = min(Q(a, U), cap(*y, h), above(m / w) if w else Q(1))
        b = min(Q(b, U), a, cap(*v, h), above(m / u) if u else Q(1))
        if u > a or w > b or u * w > m:
            return
        A, d, x, X, zy = star(*y)
        B, e, z, Z, zv = star(*v)
        owed = max(0, A * a + B * b - (4 * R.c + zy + zv))
        if not owed and tag != 2:
            return
        absolute, cash = phase(l, h)
        score = Q(0)
        if k == 511:
            score = Q(1, 10)
        elif k and u and w:
            s = R.loss[k]
            cost = (endpoint_charge_up(s, Y, u, a) + endpoint_charge_up(s, V, w, b)
                    - 2 * R.unit_cost(s, Q(l, U) - 1))
            score = down(max(0, R.boost[k] * absolute - s * cost))
        if score and u and w:
            # Primal row means may be 10^-5 below the dual endpoints.
            tilt = 25 - 18 * (Q(h, U) - 1)
            share = down(min(tilt * u / (25 - 18 * (Q(y[0], U) - Q(1, 100000))),
                             tilt * w / (25 - 18 * (Q(v[0], U) - Q(1, 100000)))))
            cut = down(R.J * (1 - R.rho) * share * score / 2, U**2)
            cash += cut
            owed = max(0, owed - cut)
        if tag != 2:
            if owed > cash:
                raise ArithmeticError(f"unpaid cover leaf {box}, index {k}")
            return
        spec = down(R.J * R.rho * score, U**2)
        reserve = down(R.zz_credit(Y, u)) + down(R.zz_credit(V, w))
        first = row(u, a, d, x, X, Q(f, U), Q(i, U))
        second = row(w, b, e, z, Z, Q(g, U), Q(j, U))
        low, high, cost, center, bonus, risk = (p + q for p, q in zip(first, second))
        # The slack decreases in the actual XY correlation. Raise it to
        # (1-z)/2 + omega, then use the upper bill at the three corners.
        gaps = [2 * low + bonus]
        for zz, omega in ((0, 0), (1, 0), (1, 1)):
            xy = Q(1 - zz, 2) + omega
            gaps.append(cash + spec * omega + (reserve - risk) * (1 - zz)
                        + (center - owed) * zz - cost - 2 * high * xy
                        + bonus * ((1 + zz - 2 * xy) / 2))
        if min(gaps) < 0:
            raise ArithmeticError(f"failed triplet leaf {box}, index {k}, "
                                  f"shifts {(f, g)}, strengths {(i, j)}, slacks {gaps}")

    def split(box, axis, pivot):
        require(3 <= axis <= 7)
        i = axis - 3
        lo, hi = box[i]
        require(lo < pivot < hi)
        return (box[:i] + (pair,) + box[i + 1:] for pair in ((lo, pivot), (pivot, hi)))

    def decode(box, depth, code):
        require(depth > 0)
        tag = code & 7
        if tag < 3:
            width = (3, 12, 94)[tag]
            witness = code % (1 << width)

            def shift(offset):
                n = (witness >> offset) & 0x1fffff
                return -(n >> 1) if n & 1 else n >> 1

            leaf(box, tag, (witness >> 3) & 511, shift(12), shift(33),
                 (witness >> 54) & 0xfffff, (witness >> 74) & 0xfffff)
            return width, 1
        left, right = split(box, tag, (code >> 3) & 0x1fffff)
        width, n = decode(left, depth - 1, code >> 40)
        require(width == ((code >> 24) & 0xffff))
        tail, m = decode(right, depth - 1, code >> (40 + width))
        return 40 + width + tail, n + m

    # At t=y=v=q=r=1/2, test both shift signs and the two projection
    # fields. Removing the triplet terms must invalidate this witness.
    triangle = ((3 * U // 2,) * 2,) + ((U // 2,) * 2,) * 4
    shifts = (2001 << 12) | (2000 << 33)
    index = 2 | (269 << 3)
    strengths = (350000 << 54) | (350000 << 74)
    require(decode(triangle, 1, index | shifts | strengths) == (94, 1))
    try:
        decode(triangle, 1, index | shifts)
    except ArithmeticError as exc:
        require("failed triplet leaf" in str(exc))
    else:
        raise AssertionError("an underfunded triplet witness passed")

    # Check that every join in FullCover.lean uses the two indicated subboxes.
    def parse_box(data):
        coords = list(map(int, data.split(',')))
        require(len(coords) == 10)
        box = tuple(zip(coords[::2], coords[1::2]))
        require(all(0 <= lo < hi <= (2 * U if i == 0 else U) for i, (lo, hi) in enumerate(box)))
        return box

    trees = {}
    pattern = r"theorem (\w+) : Cover ⟨([0-9,]+)⟩ :=\s+Cover\.verified (\d+) (0x[0-9a-f]+) \(by decide \+kernel\)"
    text = (root / "FullCover.lean").read_text()
    parts = sorted((root / "Coverage").glob("Part*.lean"))
    imports = re.findall(r"^import QuantumXY\.Coverage\.(\w+)$", text, re.M)
    require(imports and sorted(imports) == [path.stem for path in parts])
    for path in parts:
        source = path.read_text()
        chunks = re.findall(pattern, source)
        require(len(chunks) == source.count("Cover.verified"))
        for name, data, depth, code in chunks:
            box = parse_box(data)
            width, n = decode(box, int(depth), int(code, 16))
            require(int(code, 16) < 1 << width and name not in trees)
            trees[name] = box, n
    pattern = r"theorem (\w+) : Cover ⟨([0-9,]+)⟩ :=\s+Cover\.join (\d+) (\d+) (\w+) (\w+)"
    branches = re.findall(pattern, text)
    require(len(branches) == text.count("Cover.join") == len(trees) - 1)
    for name, data, axis, pivot, left, right in branches:
        box = parse_box(data)
        x, n = trees.pop(left)
        y, m = trees.pop(right)
        require((x, y) == tuple(split(box, int(axis), int(pivot))) and name not in trees)
        trees[name] = box, n + m
    roots = re.findall(r"^theorem full_cover : Cover root := (\w+)$", text, re.M)
    require(len(roots) == 1 and set(trees) == set(roots))
    box, n = trees[roots[0]]
    require(box == ((0, 2 * U),) + ((0, U),) * 4)
    print(f"All {n:,} leaves and their joins passed the rational replay")


def legacy_strips(root):
    """Check the separate 0.7224 replay against its original Lean table."""
    from verify import c
    from refinement import ROWS

    lean = (root / "QuantumXY" / "Bands.lean").read_text()
    phase = (root / "QuantumXY" / "Phase.lean").read_text()
    strips = re.findall(r"^lemma strip(\d+) : Strip (.*?) (true|false) := by", lean, re.M | re.S)
    require(len(strips) == len(ROWS))
    for i, row in enumerate(ROWS):
        p, q, h, k, center, a, b, r, l, ll, j, jj = row
        if center > 0:
            marker = f"lemma line{center} "
            require(marker in phase)
            proof = phase.split(marker, 1)[1].split("\n\n", 1)[0]
            require(f"({a}/100000)+({b}/100000)*t ≤ surplus F t" in proof)
            require(f"≤ {center}/1000)" in proof)
        index, body, low = strips[i]
        require(int(index) == i and (low == "true") == (q <= 30))
        require(r == (-3 if p < 0 else 0 if p == 0 else 3))
        v = 4 * c * 10**7 + 100 * a + min(b * p, b * q)
        vv = 4 * c * 10**7 + 100 * a + b * q
        numerators = (p, q, h, k, a, b, r, l, ll, j, jj, v, vv)
        scales = (100, 100, 10000, 10000, 100000, 100000, 5, 100, 100, 100, 100, 10**7, 10**7)
        require(body.split() == [f"({num}/{den})" for num, den in zip(numerators, scales)])
    print("Historical 0.7224 rows agree in Lean and the rational replay")


def article_regressions():
    """Reject missing proof links as well as typos in mathematical sections."""
    from check_axioms import paper_errors
    from make_arxiv import check_links, proof_links
    check_links()
    tex = Path(__file__).with_name("main.tex").read_text()
    require(not paper_errors(tex))
    # Compare the public Lean statement independently of the typeset formula.
    lean = Path(__file__).with_name("QuantumXY.lean").read_text()
    statement = lean.split("theorem finite_guarantee ", 1)[1].split(":= by", 1)[0]
    ratio = re.search(r"(\d+)\s*/\s*(\d+)\s*\*\s*W\.energy ψ ≤ meanRun", statement)
    require(ratio and Q(int(ratio[1]), int(ratio[2])) == R.target)
    for name in ("Pauli.triplet", "Pauli.cut_pack", "Refined.Cert.Fits.project"):
        require(any(name in (s.strip() for s in row.split(","))
                    for row in re.findall(r"^\\proofref\{([^{}]+)\}$", tex, re.M)))
    # Compare the displayed guarantee and the appendix's padding cost
    # directly with the rational target. Either can change between editions.
    ratio = re.search(r"\\frac\{(\d+)\}\{(\d+)\}\\, E_w\(\\psi\)", tex)
    require(ratio and Q(int(ratio[1]), int(ratio[2])) == R.target)
    padding = re.search(r"Loss from removing padding on both sides & \$\\le ([\d.]+)\\cdot10\^\{-8\}", tex)
    require(padding and Q(padding[1]) == 3 * (1 + R.target))
    bad = tex.replace("Weights.finite_guarantee", "Weights.unproved")
    errors = paper_errors(bad)
    require("untracked article reference QuantumXY.Weights.unproved" in errors)
    require("article omits Weights.finite_guarantee" in errors)
    try:
        proof_links(bad)
    except ValueError as exc:
        require("Weights.unproved" in str(exc))
    else:
        raise AssertionError("an unresolved source link passed")
    for name in ("Qubit.run_product", "Weights.from_matrix", "Elliptope.feasible_rows",
                 "Refined.global_gain", "Refined.Cert.full_cover", "Rational.chosen_eq"):
        missing = tex.replace(name, "Weights.finite_guarantee")
        require(f"article omits {name}" in paper_errors(missing))
    require(any("no Lean reference" in e for e in paper_errors(tex + "\n\\sect{Unsupported}")))
    print("Article references resolve to required Lean reports")


def audit_regressions():
    """Exercise the report parser on synthetic data without compiling Lean."""
    import subprocess
    import sys
    root = Path(__file__).resolve().parent
    names = re.findall(r"^#print axioms (\S+)", (root / "Axioms.lean").read_text(), re.M)
    modules = ["QuantumXY"] + [
        ".".join(p.relative_to(root).with_suffix("").parts)
        for p in sorted((root / "QuantumXY").rglob("*.lean"))
    ]
    clean = "".join(f"'{name}' depends on axioms: [propext]\n" for name in names)
    clean += "".join(f"Audited module {name} declarations 1\n" for name in modules)

    def check(report, error=None):
        p = subprocess.run([sys.executable, str(root / "check_axioms.py")],
                           input=report, capture_output=True, text=True)
        if p.returncode != (1 if error else 0):
            raise AssertionError(p.stderr or f"checker accepted malformed report: {error}")
        if error:
            require(error in p.stderr)

    check(clean)
    check(clean + "Axioms.lean:1:1: error(lean.unknownIdentifier): unknown theorem\n",
          "Lean emitted an error")
    check(clean.replace(f"Audited module {modules[-1]} declarations 1\n", ""),
          f"no full declaration audit for {modules[-1]}")
    check(clean.replace("[propext]", "[extraAxiom]", 1), "Quot.sound: extraAxiom")
    print("Axiom report rejects missing modules and unapproved dependencies")


if __name__ == "__main__":
    root = Path(__file__).resolve().parent
    pauli()
    pair()
    cuts()
    algebra()
    audit_cover(root / "QuantumXY")
    legacy_strips(root)
    article_regressions()
    audit_regressions()
