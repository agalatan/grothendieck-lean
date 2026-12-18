#!/usr/bin/env python3
"""Independent diagnostics for the 0.745 XY proof.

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
import sys
from check_axioms import PAPER
from verify import Refined as R, require, series

U = 10**6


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
        # Compare the three gains and the two positive parts at all
        # breakpoints, including the two asymmetric negative thresholds.
        if n == 0:
            continue
        u = Q(n, m)
        L0, L1 = 2*u/(2+u), 6*u/((1+u)*(2+u))
        base = (1+u*u)*(4-u*u)
        h0, h1 = 4*u*u*(1-u*u)/base, 12*u*u/base
        require(0 < L0 < L1 <= Q(3, 5))
        integral = sum(h*L*(1 + Q(2189, 8000)*L) for h, L in ((h0, L0), (h1, L1)))
        require(integral >= Q(11, 5) * gain * attenuation)
        for x in (-1, 0, 1, L0, L1, -L0/(1-L0), -L1/(1-L1)):
            def offer(b):
                p = (1-attenuation)*(1+b**2)/(1-b**2)
                require(0 <= p <= 1)
                return p*2*b/(1+b**2)*abs(x) + (1-p)*(2-x)

            def wedge(L):
                return max(0, 1-abs(x)/L + Q(abs(x)-x, 2))

            if n == 200:
                # The plotted curves are affine on each side of zero. Check
                # their values at both endpoints, zero and every switch.
                require((L0, L1, -L0/(1-L0), -L1/(1-L1)) ==
                        (Q(2, 11), Q(5, 11), -Q(2, 9), -Q(5, 6)))
                require(offer(u) == Q(5, 13)*abs(x))
                require(offer(u/2) == Q(80*abs(x) + 25*(2-x), 429))
                require(offer(Q(0)) == Q(2-x, 13))
            reward = max(offer(u), offer(u/2), offer(Q(0)))
            require(reward == gain*abs(x) + h0*wedge(L0) + h1*wedge(L1))
    print(f"All {len(R.indices)} profiles passed the polarization and angular reward checks")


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
        rates = {e: w * (100 - 89 * t[e]) for e, w in weights.items()}
        totals = {i: sum(rates[e] for e in weights if i in e) for i in rows}
        shares = {}
        for i in rows:
            mean = sum(Q(w, rows[i]) * t[e] for e, w in weights.items() if i in e)
            require(totals[i] == rows[i] * (100 - 89 * mean))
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
    # Exact completion of the vertex square, including its constant remainder.
    require(0 < R.c0 < R.c)
    for y, s, t in product((Q(0), Q(1, 3), Q(1)), (Q(-1), Q(0), Q(1, 2)),
                           (Q(-1), Q(0), Q(2, 5))):
        b = s**2 + Q(1, 5)
        residual = ((y - s)**2 + b - s**2) / (1 + y)
        reserve = (b + t) / 2 - s**2 + (s - R.center(y))**2
        lhs = R.gamma * (1 + 2 * s) + (4 * R.L * reserve / (1 + y) + R.credit(y)) / 2
        rhs = ((1 - R.c) * R.alpha * (1 + y) + R.c - R.c0 + 2 * R.c0 * s
               + R.L * (residual - y + s + t / (1 + y)))
        require(R.credit(y) >= 0 and lhs == rhs)
    # Check the two contributions to the mass budget, including negative z.
    for z in (Q(-1), Q(-1, 3), Q(0), Q(1, 3), Q(1)):
        for x in (Q(-1), Q(0), (1 + z) / 2):
            omega = max(0, x + (z - 1) / 2)
            mass = max(omega, x + (abs(z) - 1) / 2)
            used = R.c0 * (2 * x + abs(z)) + (R.c - R.c0) * (1 + 2 * omega)
            slack = (R.c0 * (1 + 2 * mass - 2 * x - abs(z))
                     + 2 * (R.c - R.c0) * (mass - omega))
            require(slack >= 0 and used + slack == R.c * (1 + 2 * mass))
    # Projection at an arbitrary signed shift, including vanishing residuals.
    for a, b, weight in product((Q(-2), Q(0), Q(1, 3)), (Q(0), Q(3, 5)), (Q(0), Q(2, 5), Q(999999, 10**6))):
        gap = (a + b)**2 - weight * a**2 + weight * b**2 / (1 - weight)
        require(gap == ((1 - weight) * a + b)**2 / (1 - weight))
    print("Clipped signed loss, vertex credit, split mass and projection identities passed")


def _cover_decoder():
    """Build the rational checker from the analytic functions in verify.py."""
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

        # Reconstruct the mixed Bernstein coefficient from the midpoint
        # of the unscaled quadratic. This avoids any integer coefficient table.
        def numerator(y):
            return 2 * R.P(y) - R.B(y)**2 / (4 * R.L)

        mid = (lo + hi) / 2
        left, right = numerator(lo), numerator(hi)
        mixed = 2 * numerator(mid) - (left + right) / 2
        # Each pair gives credit and price slope at one polar point.
        forms = tuple((n / (1 + y), 2 * R.L / (1 + y))
                      for n, y in ((left, lo), (mixed, mid), (right, hi)))
        credit = down(max(0, min(c for c, _ in forms)))
        return (forms, down(4 * R.L / (1 + hi)), down(R.center(lo)),
                above(R.center(hi)), credit)

    @lru_cache(65536)
    def debt(l, h, q_hi):
        forms = star(l, h)[0]
        return above(max(0, max(1 + slope * q_hi - c for c, slope in forms)))

    @lru_cache(32768)
    def cap(l, h, t):
        lo, hi, t = Q(l, U), Q(h, U), Q(t, U) - 1
        # The same small offset in both polynomials keeps the denominator
        # positive at y = t = 1. Adding it is valid since q ≤ 1.
        eps = Q(1, U**2)
        return above(min((1 + hi) / 2, max(
            (1 - a * b + Q(4, 100000) + eps) / (2 - (a + b) * t + eps)
            for a, b in ((lo, lo), (lo, hi), (hi, hi)))))

    @lru_cache(32768)
    def reward(l, h, k):
        # The two pieces round down separately at opposite extrema.
        radius = max(1 - Q(l, U), Q(h, U) - 1)
        bonus = down(Q(7, 10) * R.loss[k] * (1 - radius**2))
        return R.boost[k] * (phase(l, h)[0] + bonus)

    @lru_cache(32768)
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
        # At x=0, z=1 the unused price covers a larger bonus if the
        # derivative of the quadratic stays below the price slope.
        end = max(0, q_hi + m - shift)
        capped = down(d * strength * end**2 / 2, U**3) if 2 * strength * end <= 1 else bonus
        return lo, hi, cost, center, bonus, risk, capped

    # Check the slope cutoff at equality and one grid step above it.
    test_row = (Q(1, 4), Q(1, 2), Q(2), Q(1, 2), Q(1, 2), Q(0))
    at_limit = row(*test_row, Q(1, 2))
    beyond = row(*test_row, Q(1, 2) + Q(1, U))
    require(at_limit[4] == Q(9, 32) and at_limit[-1] == Q(1, 2))
    require(beyond[4] == beyond[-1])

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
        # At both z=1 corners the price and credit share a denominator.
        # Remove the two unit offsets after rounding the combined debts.
        owed = max(0, debt(*y, a) + debt(*v, b) - 2 - 4 * R.c0)
        if not owed and tag != 2:
            return
        _, cash = phase(l, h)
        score = Q(0)
        if k == 511:
            score = Q(1, 10)
        elif k and u and w:
            s = R.loss[k]
            cost = (endpoint_charge_up(s, Y, u, a) + endpoint_charge_up(s, V, w, b)
                    - 2 * R.unit_cost(s, Q(l, U) - 1))
            score = down(max(0, reward(l, h, k) - s * cost))
        if score and u and w:
            # Primal row means may be 10^-5 below the dual endpoints.
            tilt = 100 - 89 * (Q(h, U) - 1)
            share = down(min(tilt * u / (100 - 89 * (Q(y[0], U) - Q(1, 100000))),
                             tilt * w / (100 - 89 * (Q(v[0], U) - Q(1, 100000)))))
            cut = down(R.J * (1 - R.rho) * share * score / 2, U**2)
            cash += cut
            owed = max(0, owed - cut)
        if tag != 2:
            if owed > cash:
                raise ArithmeticError(f"unpaid cover leaf {box}, index {k}")
            return
        spec = down(R.J * R.rho * score + 8 * (R.c - R.c0), U**2)
        _, d, x, X, cy = star(*y)
        _, e, z, Z, cv = star(*v)
        reserve = cy + cv
        first = row(u, a, d, x, X, Q(f, U), Q(i, U))
        second = row(w, b, e, z, Z, Q(g, U), Q(j, U))
        low, high, cost, center, bonus, risk, capped = (p + q for p, q in zip(first, second))
        # The slack decreases in the actual XY correlation. Raise it to
        # (1-z)/2 + omega, then use the upper bill at the three corners.
        # The slope uses the base bonus. Only (z, omega) = (1, 0) uses the cap.
        gaps = [2 * low + bonus]
        for zz, omega in ((0, 0), (1, 0), (1, 1)):
            xy = Q(1 - zz, 2) + omega
            gaps.append(cash + spec * omega + (reserve - risk) * (1 - zz)
                        + (center - owed) * zz - cost - 2 * high * xy
                        + capped * (zz - omega))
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

    return decode, split


def leaves(word):
    """The number of leaves that a subtree word encodes, without its witnesses."""
    if word % 8 < 3:
        return 1
    return leaves(word >> 40) + leaves(word >> (40 + ((word >> 24) & 0xffff)))


def stated(n, manuscript):
    """Whether the manuscript gives n as the number of leaves."""
    return "$" + f"{n:,}".replace(",", r"\,") + "$ leaves" in manuscript


def audit_cover(root, witnesses=True):
    """Decode the emitted proof tree and recheck all witnesses over rationals.

    Without witnesses, only count the leaves and check the joins and the manuscript.
    """
    decode, split = _cover_decoder()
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
            if witnesses:
                width, n = decode(box, int(depth), int(code, 16))
                require(int(code, 16) < 1 << width)
            else:
                n = leaves(int(code, 16))
            require(name not in trees)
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
    manuscript = PAPER.read_text()
    require(stated(n, manuscript))
    # A manuscript with another count must fail this comparison.
    wrong = manuscript.replace(f"{n:,}".replace(",", r"\,") + "$ leaves",
                               f"{n + 1:,}".replace(",", r"\,") + "$ leaves")
    longer = manuscript.replace("$" + f"{n:,}".replace(",", r"\,") + "$ leaves",
                                "$1" + f"{n:,}".replace(",", r"\,") + "$ leaves")
    require(wrong != manuscript and not stated(n, wrong) and not stated(n + 2, manuscript))
    require(longer != manuscript and not stated(n, longer))
    if witnesses:
        print(f"All {n:,} leaves and their joins passed the rational replay")
    else:
        print(f"The manuscript states the {n:,} leaves of the committed tree, and the joins match")


def article_regressions():
    """Reject missing proof links as well as typos in mathematical sections."""
    from check_axioms import paper_errors
    from make_arxiv import REV, check_links, proof_links
    check_links()
    tex = PAPER.read_text()
    require(not paper_errors(tex))
    # Compare the public Lean statement independently of the typeset formula.
    lean = Path(__file__).with_name("QuantumXY.lean").read_text()
    statement = lean.split("theorem finite_guarantee ", 1)[1].split(":= by", 1)[0]
    ratio = re.search(r"(\d+)\s*/\s*(\d+)\s*\*\s*W\.energy ψ ≤ meanRun", statement)
    require(ratio and Q(int(ratio[1]), int(ratio[2])) == R.target)
    readme = Path(__file__).with_name("README.md").read_text()
    intro = readme.split("\n## ", 1)[0]
    percentage = re.search(r"([\d.]+)% of the optimum", intro)
    fraction = re.search(r"\\frac\{(\d+)\}\{(\d+)\}\\langle\\psi,", intro)
    headline = re.search(r"\*\*([\d.]+) approximation\*\*", intro)
    title = re.search(r"a \$([\d.]+)\$ approximation", tex)
    require(percentage and Q(percentage[1]) == 100 * R.target)
    require(fraction and Q(int(fraction[1]), int(fraction[2])) == R.target)
    require(headline and title and Q(headline[1]) == Q(title[1]) == R.target)
    require("/tree/" + REV + "/quantum-xy" in readme)
    # Read the decimal constants as fractions so missing leading zeros
    # or a stale coefficient in a displayed formula cannot pass silently.
    fields = re.search(r"\\gamma=([\d.]+),\\quad L=([\d.]+),\\quad c=([\d.]+),\\quad "
                       r"c_0=([\d.]+),\\quad\s+\\rho=([\d.]+),", tex)
    require(fields and tuple(map(Q, fields.groups())) == (R.gamma, R.L, R.c, R.c0, R.rho))
    center = re.search(r"s_\*\(y\)=\((\d+)\+(\d+)y\)/(\d+)", tex)
    require(center)
    a, b, d = map(int, center.groups())
    require(all(Q(a+b*y, d) == R.center(y) for y in (0, 1)))
    require(f"U<{int(2**24 * R.prob)}" in tex)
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
    for name in ("Qubit.run_product", "Gaussian.tent_draw", "Qubit.Enhanced.chooseRat_eq",
                 "Refined.Cert.bonus_bound", "Weights.from_matrix", "Elliptope.feasible_rows",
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
    # In particular, a later clean line must never hide an unapproved axiom.
    check(f"'{names[0]}' depends on axioms: [extraAxiom]\n" + clean,
          f"duplicate axiom report for {names[0]}")
    check(clean + f"'{names[0]}' does not depend on any axioms\n",
          f"duplicate axiom report for {names[0]}")
    check(clean + f"Audited module {modules[0]} declarations 2\n",
          f"duplicate module audit for {modules[0]}")
    check(clean + "Axioms.lean:1:1: error(lean.unknownIdentifier): unknown theorem\n",
          "Lean emitted an error")
    check(clean.replace(f"Audited module {modules[-1]} declarations 1\n", ""),
          f"no full declaration audit for {modules[-1]}")
    check(clean.replace("[propext]", "[extraAxiom]", 1), "Quot.sound: extraAxiom")
    print("Axiom report rejects missing modules and unapproved dependencies")


if __name__ == "__main__":
    if set(sys.argv[1:]) - {"--no-cover"}:
        sys.exit("usage: python3 audit.py [--no-cover]")
    root = Path(__file__).resolve().parent
    pauli()
    pair()
    cuts()
    algebra()
    # The replay of every witness takes most of the time. It is needed only when the
    # committed cover, its generator or its checker changed. The leaf count of the
    # manuscript, the joins and the decoder's own tests are checked in both cases.
    audit_cover(root / "QuantumXY", witnesses="--no-cover" not in sys.argv[1:])
    article_regressions()
    audit_regressions()
