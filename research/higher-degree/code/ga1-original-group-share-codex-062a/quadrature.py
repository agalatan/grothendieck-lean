"""Signed product quadrature for the cubic folded-normal expansion at gA1."""

from fractions import Fraction
from functools import lru_cache
from itertools import combinations_with_replacement
from math import comb, factorial, prod
from pathlib import Path
from runpy import run_path

from flint import arb, arb_poly

CODE = Path(__file__).resolve().parents[1]
GAIN = run_path(str(CODE / "ga1-retained-gain-codex-062a/verify.py"))
BASE, SC = GAIN["BASE"], GAIN["SC"]
ball, require = SC["ball"], SC["require"]
BUDGET = Fraction(1, 10**13)
ORDER = 18


def terms_for(x, gradient):
    # Visible factors in GAIN.visible multiply the six remote factors of GAIN.remote.
    support = ((0,), (1, 5), (2,), (3, 4, 6), (2,), (3, 4, 6))
    active = [
        i
        for i, indices in enumerate(support)
        if any(not x[j].is_zero() for j in indices)
    ]
    terms = []
    for degree in (1, 2, 3):
        prefixes = [("value", (), (), 1)]
        if gradient:
            prefixes.extend(
                (label, (j,), (i,), degree)
                for label, j, i in (("d1", 1, 6), ("d2", 3, 7), ("d2", 5, 8))
            )
        for label, remote, visible, mult in prefixes:
            free = degree - len(remote)
            for js in combinations_with_replacement(active, free):
                factors = tuple(sorted(remote + js))
                if sum(j >= 4 for j in factors) % 2:
                    continue  # odd in the remote azimuth, integrated against an even kernel
                multiplicity = factorial(free) // prod(
                    factorial(js.count(j)) for j in set(js)
                )
                terms.append((label, factors, visible + js, mult * multiplicity))
    return terms


def check_expansion(row, x, sigma, gradient, terms):
    """Compare every coefficient with the two reflected direct powers."""
    GAIN["projection_control"](row, x, sigma)
    r, y = ball(Fraction(7, 5)), ball(Fraction(17, 10))
    cp, sp = arb(3) / 5, arb(4) / 5
    co, si = arb(5) / 13, arb(12) / 13
    _, _, speed, v = GAIN["visible"](row, x, r, cp, sp)
    values = {}
    for sign in (-1, 1):
        _, _, h = GAIN["remote"](row, sigma, y, co, sign * si)
        delta = sum(a * b for a, b in zip(v[:6], h, strict=True))
        directions = {"d1": v[6] * h[1], "d2": v[7] * h[3] + v[8] * h[5]}
        for power in (1, 2, 3):
            key = ("value", power)
            values[key] = values.get(key, 0) + delta**power / (2 * speed ** (power - 1))
            if gradient:
                for name, direction in directions.items():
                    key = (name, power)
                    values[key] = (
                        values.get(key, 0)
                        + power * direction * (delta / speed) ** (power - 1) / 2
                    )
    _, _, h = GAIN["remote"](row, sigma, y, co, si)
    for name, remote, visible, mult in terms:
        degree = len(remote)
        values[name, degree] -= (
            mult
            * prod(h[j] for j in remote)
            * prod(v[j] for j in visible)
            / speed ** (degree - 1)
        )
    require(
        all(abs(v) < arb("1e-24") for v in values.values()),
        "reflected Taylor polynomial and gradient",
    )


def check_remote_moments():
    # |sin|, |cos| <= 1. Every remote triple has L1 norm below 100 by Hölder.
    s = arb_poly([0, 1])
    polys = (
        (s * s - 4 * s + 2) * (arb(1) / 2),
        s - 1,
        s * (s - 3) * (1 / arb(6).sqrt()),
        s * (1 / arb(2).sqrt()),
    )
    for p in polys:

        def moment(n):
            return sum(c * factorial(i) for i, c in enumerate((p**n).coeffs()))

        require((moment(2) * moment(4)).sqrt() < 100, "remote cubic moment")


def measure(row, x, sigma, tau, terms, forms, visible, visible_field, max_scale):
    scale_box = sigma.union(ball(max_scale))

    def bound(r, u):
        angle = row.pi * u / (2 if visible else 1)
        co, si = angle.cos(), angle.sin()
        if visible:
            data = visible_field(row, x, r, co, si)
            if data is None:
                return None
            z, w, speed, values = data
            distance = (abs(z.real).lower() - 2).max(0)
            attack = sum(abs(v) for v in values[:6])
            defender = sum(abs(v) for v in values[6:])
            inv = abs(1 / speed)
            weights = (
                attack + defender,
                inv * attack * (attack + 2 * defender),
                100 * inv**2 * attack**2 * (attack + 3 * defender),
            )
            zmax = abs(z) + 2
        else:
            z, w, values = GAIN["remote"](row, scale_box, r, co, si)
            distance = arb(0)
            size = sum(abs(v) for v in values)
            weights = (size, size**2, size**3)
            zmax = abs(z) + 64
        kernels = GAIN["kernel_bounds"](z, distance, tau)
        if kernels is None:
            return None
        erf, gauss = kernels
        return abs(w) * (
            weights[0] * erf
            + weights[1] * gauss
            + weights[2] * gauss * 2 * zmax / (3 * tau**2)
        )

    rule = BASE["mapped_rule"](ORDER)

    @lru_cache(None)
    def angles(c, d):
        result = []
        for u, wu in rule(c, d):
            th = row.pi * u / (2 if visible else 1)
            result.append((th.cos(), th.sin(), wu))
        return result

    size = len(terms) if visible else len(forms)
    masses = [arb(0) for _ in range(size)]
    bins = {}
    radius = ball(BASE["BIN_RADIUS"])
    panels = 0
    for a, b, c, d in SC["panels"](bound, ball(BUDGET), limit=5.0, order=ORDER):
        panels += 1
        for r, wr in rule(a, b):
            for co, si, wu in angles(c, d):
                if visible:
                    z, w, speed, vec = visible_field(row, x, r, co, si)
                    require(abs(z) < 64, "visible shift exceeds remote bound")
                    mult = wr * wu * w
                    mults = (mult, mult / speed, mult / speed**2)
                    values = [
                        mults[len(js) - 1] * f * prod(vec[j] for j in js)
                        for _, _, js, f in terms
                    ]
                else:
                    z, w, vec = GAIN["remote"](row, sigma, r, co, si)
                    require(abs(z) < 2, "remote shift exceeds visible bound")
                    mult = wr * wu * w
                    values = [mult * prod(vec[j] for j in js) for js in forms]
                index = round(float(z) * BASE["BIN_SCALE"])
                dx = z - arb(index) / BASE["BIN_SCALE"]
                require(abs(dx) < radius, "bin displacement")
                if index not in bins:
                    bins[index] = [[arb(0) for _ in range(6)] for _ in values]
                powers = [dx]
                for _ in range(4):
                    powers.append(powers[-1] * dx)
                for j, (weight, moments) in enumerate(zip(values, bins[index])):
                    masses[j] += abs(weight)
                    moments[0] += weight
                    for k, power in enumerate(powers, 1):
                        moments[k] += weight * power
    low, high = min(bins), max(bins)
    polys = [
        [
            arb_poly([bins[i][j][k] if i in bins else 0 for i in range(low, high + 1)])
            for k in range(6)
        ]
        for j in range(size)
    ]
    print(
        "visible" if visible else "remote",
        panels,
        "panels",
        size,
        "products",
        flush=True,
    )
    return low, polys, masses


def scales_and_widths(row):
    for scale in (SC["S_GATE"], row.scale):
        yield scale, ball(scale) * (arb(99) / 100).sqrt()


def integrate(row, x, gradient, component=None):
    terms = terms_for(x, gradient)
    check_expansion(row, x, ball(SC["S_GATE"]), gradient, terms)
    if component is not None:
        terms = [term for term in terms if term[0] == component]
        require(terms, f"unknown or empty component {component}")
    scales = (SC["S_GATE"], row.scale)
    yield from product_integrals(row, x, terms, scales, GAIN["visible"])


def product_integrals(row, x, terms, scales, visible_field):
    """Integrate grouped products with kernels erf, g, g'/3 by degree.

    The caller verifies the projected products and that the analytic bounds in
    measure dominate their visible factors and multiplicities. The six remote
    factors and the coupling c=1/10 are shared by the two certificates.
    """
    reference = scales[0]
    max_scale = max(scales)
    sigma = ball(reference)
    tau = sigma * (arb(99) / 100).sqrt()
    require(
        min(scales) == reference and ball(max_scale) * 5 * 23 / (10 * row.sqrt2) < 2,
        "continuous remote shift bound",
    )
    forms = sorted({form for _, form, _, _ in terms})
    left, vs, vm = measure(row, x, sigma, tau, terms, forms, True, visible_field, max_scale)
    right, rs, rm = measure(row, x, sigma, tau, terms, forms, False, visible_field, max_scale)
    for scale in scales:
        ratio = ball(scale / reference)
        width = ball(scale) * (arb(99) / 100).sqrt()
        polys = rs if scale == reference else GAIN["rescale"](right, rs, ratio)
        radius = 2 * ball(BASE["BIN_RADIUS"]) + 2 * abs(ratio - 1)

        @lru_cache(None)
        def coefficients(i):
            z = arb(left + right + i) / BASE["BIN_SCALE"]
            e, g = GAIN["coefficients"](z, width, row)
            g6 = -2 * (z * g[5] + g[4]) / (6 * width**2)
            dg = [(n + 1) * v / 3 for n, v in enumerate(g[1:] + [g6])]
            return e, g, dg

        deriv = (
            128 / (720 * row.pi * width**6),
            1 / (6 * row.sqrtpi * width**7),
            768 / (2160 * row.pi * width**8),
        )
        values = {label: arb(0) for label, _, _, _ in terms}
        for j, (label, form, _, _) in enumerate(terms):
            h = forms.index(form)
            n = len(form) - 1
            moments = [
                sum(comb(k, m) * vs[j][m] * polys[h][k - m] for m in range(k + 1))
                for k in range(6)
            ]
            v = sum(
                sum(p[i] * a for p, a in zip(moments, coefficients(i)[n]))
                for i in range(max(len(p) for p in moments))
            )
            err = vm[j] * rm[h] * deriv[n] * radius**6 + 10 * ball(BUDGET) * (1 + vm[j])
            values[label] += v + arb(0, err)
        yield scale, width, values


def corrected_bounds(row, x, eps, eta, gradient, integrals=None):
    if integrals is None:
        integrals = integrate(row, x, gradient)
    moments = run_path(str(CODE / "ga1-retained-gain-codex-062a/remainder.py"))[
        "radial_moments"
    ]
    _, quartic, tail2 = moments(row, x)
    dmin = 1 + row.a
    tail_prob = 2 * arb(-25).exp()
    tail_p2 = row.pi * (18 * tail_prob).sqrt()
    price = sum(t * t for t in x[5:]) / eps - sum(t * t for t in x[:5]) / eta
    for scale, width, values in integrals:
        c3 = (arb(2) / arb(1).exp()).sqrt() / (3 * row.sqrtpi * width**2)
        c4 = 1 / (6 * row.sqrtpi * width**3)
        lin_tail = (row.pi * tail_prob * tail2).sqrt()
        quad_tail = tail2 / (dmin * row.sqrtpi * width)
        cubic_tail = c3 * (tail2 * quartic / dmin).sqrt()
        err = c4 * quartic + lin_tail + quad_tail + cubic_tail
        objective = price + values["value"]
        if gradient:
            p_tail = (row.pi * tail_prob * tail_p2).sqrt()
            p_tail += 2 * (tail_p2 * tail2).sqrt() / (dmin * row.sqrtpi * width)
            p_tail += 3 * c3 * (tail_p2 * quartic / dmin).sqrt()
            g1 = abs(values["d1"] + 2 * x[5] / eps).upper() + p_tail
            g2 = abs(values["d2"] + 2 * x[6] / eps).upper() + p_tail
            rem = 4 * c4 * ((72 * row.pi / dmin**3) * quartic**3).sqrt().sqrt()
            norm = (g1 * g1 + g2 * g2).sqrt() + rem
            lo = objective.lower() - err - eps * norm**2 / 4
        else:
            lo = None
        yield scale, lo, objective.upper() + err
