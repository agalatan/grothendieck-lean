"""Certified fixed five-shell attack versus the two retained complex defenders (gA1)."""

from fractions import Fraction
from functools import lru_cache
from itertools import combinations_with_replacement
from math import comb
from pathlib import Path
from runpy import run_path

from flint import arb, arb_poly, ctx

HERE = Path(__file__).resolve().parent
BASE = run_path(str(HERE.parent / "ga1-spike-deficit-codex-062a/verify.py"))
SC = BASE["SCALE"]
ball, require = SC["ball"], SC["require"]
BUDGET = Fraction(4, 10**12)
X = (-61641, 32309, -38752, 15405, 5050, 101431, 40741)

# Entries give the output, its remote polynomial factors, the corresponding visible
# factors (6,7,8 are defender components), and the polarization multiplicity.
TERMS = [("linear", (i,), (i,), 1) for i in range(4)]
for group in (range(4), range(4, 6)):
    for i, j in combinations_with_replacement(group, 2):
        TERMS.append(("quadratic", (i, j), (i, j), 1 if i == j else 2))
for name, remote, visible, parity in (
    ("def1", 1, 6, range(4)),
    ("def2", 3, 7, range(4)),
    ("def2", 5, 8, range(4, 6)),
):
    if remote < 4:
        TERMS.append((name, (remote,), (visible,), 1))
    for j in parity:
        TERMS.append((name, tuple(sorted((remote, j))), (visible, j), 2))
REMOTE = sorted({form for _, form, _, _ in TERMS})


def visible(row, x, r, cp, sp):
    m, axis, mixed, w = row.radial(r)
    d2 = axis + mixed * cp * cp
    if not d2.real > 0:
        return None
    speed = d2.sqrt()
    t = r * r
    a = 1 - row.a * (t - 1)
    b = -row.b * t / row.sqrt2
    p, q = (a + b) * cp, (a - b) * sp
    c2, s2 = (p * p - q * q) / d2, 2 * p * q / d2
    cm, cp2 = c2 * cp + s2 * sp, c2 * cp - s2 * sp
    sm, sp2 = s2 * cp - c2 * sp, s2 * cp + c2 * sp
    k = (t - 2) / row.sqrt2
    h, h2 = x[3] * k + x[6], x[4] * t / arb(6).sqrt()
    v = (
        x[0] * r * cp,
        r * cp * (x[1] * k + x[5]),
        x[2] * r * cm,
        r * (h * cm + h2 * cp2),
        -x[2] * r * sm,
        -r * (h * sm + h2 * sp2),
        r * cp,
        r * cm,
        -r * sm,
    )
    return m * cp / speed, w, speed, v


def remote(row, sigma, y, co, si):
    s = y * y
    p31 = s * (s - 3) / arb(6).sqrt()
    p20 = s / row.sqrt2
    c2, s2 = co * co - si * si, 2 * si * co
    return (
        sigma * y * (s - 2) * co / (10 * row.sqrt2),
        2 * y * (-s).exp(),
        ((s * s - 4 * s + 2) / 2, s - 1, p31 * c2, p20 * c2, p31 * s2, p20 * s2),
    )


def kernel_bounds(z, distance, tau):
    im = abs(z.imag).upper()
    exponent = ((im * im - distance * distance) / (tau * tau)).max(0)
    if not exponent < 90:
        return None
    e = exponent.exp()
    return 1 + 2 * im * e / tau, e / tau


def measures(row, x, sigma, tau, on_visible):
    scale_box = sigma.union(ball(row.scale))

    # A common panel bound covers each signed summand. Remote Hermite factors
    # have L2 norm at most one, so this is also an integrated visible error bound.
    def bound(rad, u):
        angle = row.pi * u / (2 if on_visible else 1)
        co, si = angle.cos(), angle.sin()
        if on_visible:
            data = visible(row, x, rad, co, si)
            if data is None:
                return None
            z, w, speed, vec = data
            bounds = kernel_bounds(z, (abs(z.real).lower() - 2).max(0), tau)
            if bounds is None:
                return None
            # Enclose every feature at once without comparing overlapping balls.
            attack = sum(abs(v) for v in vec[:6])
            defender = sum(abs(v) for v in vec[6:])
            linear, gauss = bounds
            return abs(w) * (
                (attack + defender) * linear
                + 2 * attack * (attack + defender) * abs(1 / speed) * gauss
            )
        z, w, vec = remote(row, scale_box, rad, co, si)
        bounds = kernel_bounds(z, arb(0), tau)
        if bounds is None:
            return None
        size = sum(abs(v) for v in vec)
        return abs(w) * size * (bounds[0] + size * bounds[1])

    @lru_cache(None)
    def angles(c, d):
        return [
            (
                (row.pi * u / (2 if on_visible else 1)).cos(),
                (row.pi * u / (2 if on_visible else 1)).sin(),
                w,
            )
            for u, w in rule(c, d)
        ]

    rule = BASE["mapped_rule"](SC["ORDER"])
    count = len(TERMS) if on_visible else len(REMOTE)
    bins = {}
    masses = [arb(0) for _ in range(count)]
    radius = ball(BASE["BIN_RADIUS"])
    panel_count = 0
    for a, b, c, d in SC["panels"](bound, ball(BUDGET), limit=5.0):
        panel_count += 1
        for r, wr in rule(a, b):
            for co, si, wu in angles(c, d):
                if on_visible:
                    z, w, speed, v = visible(row, x, r, co, si)
                    mul = wr * wu * w
                    inv = mul / speed
                    weights = [
                        (
                            mul * v[inds[0]]
                            if len(inds) == 1
                            else inv * f * v[inds[0]] * v[inds[1]]
                        )
                        for _, _, inds, f in TERMS
                    ]
                else:
                    z, w, v = remote(row, sigma, r, co, si)
                    require(abs(z) < 2, "remote cutoff in visible kernel bound")
                    mul = wr * wu * w
                    weights = [
                        mul * v[i[0]] if len(i) == 1 else mul * v[i[0]] * v[i[1]]
                        for i in REMOTE
                    ]
                idx = round(float(z) * BASE["BIN_SCALE"])
                dx = z - arb(idx) / BASE["BIN_SCALE"]
                require(abs(dx) < radius, "node outside its bin")
                if idx not in bins:
                    bins[idx] = [[arb(0) for _ in range(6)] for _ in range(count)]
                powers = [arb(1), dx]
                for j in range(2, 6):
                    powers.append(powers[-1] * dx)
                for k, (mom, weight) in enumerate(zip(bins[idx], weights)):
                    masses[k] += abs(weight)
                    mom[0] += weight
                    for j in range(1, 6):
                        mom[j] += weight * powers[j]
    print(
        "visible" if on_visible else "remote",
        panel_count,
        "panels",
        len(bins),
        "bins",
        flush=True,
    )
    first, last = min(bins), max(bins)
    polys = [
        [
            arb_poly(
                [bins[i][k][j] if i in bins else 0 for i in range(first, last + 1)]
            )
            for j in range(6)
        ]
        for k in range(count)
    ]
    return first, polys, masses


def coefficients(z, tau, row):
    inv = 1 / (tau * tau)
    g = [(-(z * z) * inv).exp() / (tau * row.sqrtpi)]
    for n in range(5):
        prev = g[n - 1] if n else 0
        g.append(-2 * inv * (z * g[n] + prev) / (n + 1))
    return [(z / tau).erf(), *[2 * g[n - 1] / n for n in range(1, 6)]], g


def rescale(first, polys, ratio):
    # Keep the lattice fixed. The offset of q*z about center b is q*(z-b)+(q-1)*b.
    result = []
    for family in polys:
        length = max(len(p) for p in family)
        entries = [[] for _ in range(6)]
        for i in range(length):
            shift = (ratio - 1) * arb(first + i) / BASE["BIN_SCALE"]
            old = [ratio**k * p[i] for k, p in enumerate(family)]
            powers = [arb(1)]
            for _ in range(5):
                powers.append(powers[-1] * shift)
            for n in range(6):
                entries[n].append(
                    sum(comb(n, k) * old[k] * powers[n - k] for k in range(n + 1))
                )
        result.append([arb_poly(vals) for vals in entries])
    return result


def sums(row, left_data, right_data, tau, ratio):
    left, vis, vm = left_data
    right, rem, rm = right_data
    if ratio != 1:
        rem = rescale(right, rem, ratio)
    radius = ball(2 * BASE["BIN_RADIUS"]) + 2 * abs(ratio - 1)

    @lru_cache(None)
    def at(index):
        return coefficients(arb(index) / BASE["BIN_SCALE"], tau, row)

    values = dict.fromkeys(("linear", "quadratic", "def1", "def2"), arb(0))
    # Tails for each complete output are added after summation.
    for k, (name, form, _, _) in enumerate(TERMS):
        h = REMOTE.index(form)
        polys = [
            sum(comb(n, j) * vis[k][j] * rem[h][n - j] for j in range(n + 1))
            for n in range(6)
        ]
        q = len(form) - 1
        value = arb(0)
        for i in range(max(len(p) for p in polys)):
            coeff = at(left + right + i)[q]
            value += sum(p[i] * z for p, z in zip(polys, coeff))
        # Fourier absolute derivative moments of the Gaussian give these
        # sixth-order Taylor remainders, divided by 6!.
        deriv = 1 / (6 * row.sqrtpi * tau**7) if q else 128 / (720 * row.pi * tau**6)
        error = vm[k] * rm[h] * deriv * radius**6 + 10 * ball(BUDGET) * (1 + vm[k])
        values[name] += value + arb(0, error)
    return values


def trial(row):
    """Bind the attack, source row and both prices before checking the gain."""
    import ast
    import json

    source = HERE.parent / "finite-spike-witness-codex-062a/trial.py"
    assignments = [
        stmt.value
        for stmt in ast.parse(source.read_text()).body
        if isinstance(stmt, ast.Assign)
        and any(isinstance(a, ast.Name) and a.id == "TRIAL" for a in stmt.targets)
    ]
    require(
        len(assignments) == 1 and tuple(ast.literal_eval(assignments[0])["gA1"]) == X,
        "fixed #944 trial coordinates",
    )
    data = json.loads(SC["SOURCE"].read_bytes().splitlines()[10], parse_float=Fraction)
    require(
        data["e1"] == Fraction(".84896") and data["eta"] == Fraction(".2818"),
        "row prices",
    )
    require(
        row.a < 0 and row.b < 0 and -row.a + row.b / row.sqrt2 > 0 and 1 + row.a > 0,
        "lower ellipse axis along the positive ray",
    )
    return [arb(i) / 10**8 for i in X], ball(data["e1"]), ball(data["eta"])


def defender_bounds(row, tau, x, eps, eta, values):
    """Enclose the complex defender infimum at a fixed real attack and defender trial."""
    remainder = run_path(str(HERE / "remainder.py"))["remainder"]
    r3, rg, tail2 = remainder(row, x, tau)
    # The moments and both integrals use pi times the Gaussian expectation.
    tailprob = 2 * arb(-25).exp()
    mass = (row.pi * tailprob).sqrt()
    lower_axis = 1 + row.a
    linear_tail = mass * tail2.sqrt()
    quadratic_tail = tail2 / (tau * row.sqrtpi * lower_axis)
    psi_tail = (18 * row.pi * row.pi * tailprob).sqrt()
    grad_tail = mass * psi_tail.sqrt() + 2 * (psi_tail * tail2).sqrt() / (
        tau * row.sqrtpi * lower_axis
    )
    price = sum(i * i for i in x[5:]) / eps - sum(i * i for i in x[:5]) / eta
    objective = price + values["linear"] + values["quadratic"]
    error = r3.upper() + linear_tail + quadratic_tail
    grad1 = abs(values["def1"] + 2 * x[5] / eps).upper() + grad_tail
    grad2 = abs(values["def2"] + 2 * x[6] / eps).upper() + grad_tail
    norm = (grad1 * grad1 + grad2 * grad2).sqrt() + rg.upper()
    lower = objective.lower() - error - eps * norm * norm / 4
    upper = objective.upper() + error
    return lower, upper, r3, rg, norm


def check_witness(sigma, gain, r3, rg, norm):
    require(r3 < arb("2.68e-8") and rg < arb(".0001"), "Taylor remainder controls")
    require(gain > arb("6.13e-7"), f"uncertified attacker gain: {gain}")
    require(arb("6.13e-7") > arb(".3533") * arb("1.735e-6"), "share comparison")
    print(
        "scale",
        sigma.str(8),
        "Taylor error <",
        r3.upper().str(7),
        "defender norm <",
        norm.upper().str(7),
        flush=True,
    )
    print(
        "defender-corrected gain > 6.13e-7 and simultaneous share > 0.3533", flush=True
    )


def projection_control(row, x, sigma):
    """Compare the separated terms with the original Wick fields at both azimuths."""
    from flint import acb

    r, y = ball(Fraction(7, 5)), ball(Fraction(17, 10))
    cp, sp = arb(3) / 5, arb(4) / 5
    co, si = arb(5) / 13, arb(12) / 13
    z, w, speed, v = visible(row, x, r, cp, sp)
    shift, wy, h = remote(row, sigma, y, co, si)
    a, b = 1 - row.a * (r * r - 1), -row.b * r * r / row.sqrt2
    phase = acb((a + b) * cp, (a - b) * sp) / speed
    projection = acb(cp, -sp)
    direct = dict.fromkeys(("linear", "quadratic", "def1", "def2"), arb(0))
    for sign in (-1, 1):
        Y = y * phase * acb(co, sign * si)
        k = r * (r * r - 2) / row.sqrt2
        S = y * y
        polynomials = (
            r * (S * S - 4 * S + 2) / 2,
            k * (S - 1),
            r * Y**2 * (S - 3) / arb(6).sqrt(),
            k * Y**2 / row.sqrt2,
            r**3 * Y.conjugate() ** 2 / row.sqrt12,
            r * (S - 1),
            r * Y**2 / row.sqrt2,
        )
        projected = [(projection * f).real for f in polynomials]
        delta = sum(a0 * f for a0, f in zip(x, projected))
        q = sigma * Y * (S - 2) / (10 * row.sqrt2)
        require(
            abs((projection * (a * q + b * q.conjugate())).real / speed - shift)
            < arb("1e-24"),
            "projected spike azimuth",
        )
        for name, term in (
            ("linear", delta),
            ("quadratic", delta * delta / speed),
            ("def1", projected[5] * (1 + 2 * delta / speed)),
            ("def2", projected[6] * (1 + 2 * delta / speed)),
        ):
            direct[name] += term / 2
    for name, form, inds, f in TERMS:
        term = v[inds[0]] * h[form[0]]
        if len(inds) == 2:
            term *= f * v[inds[1]] * h[form[1]] / speed
        direct[name] -= term
    require(
        all(abs(a) < arb("1e-24") for a in direct.values()), "Wick projection control"
    )


def trial_bounds(row, x, eps, eta):
    """Evaluate the same trial at the archived and full row scales."""
    sigma = ball(SC["S_GATE"])
    tau = sigma * (arb(99) / 100).sqrt()
    require(
        ball(row.scale) * 5 * 23 / (10 * row.sqrt2) < 2 and ball(row.scale) >= sigma,
        "scale range and real shift enclosure",
    )
    projection_control(row, x, sigma)
    left = measures(row, x, sigma, tau, True)
    right = measures(row, x, sigma, tau, False)
    for scale, ratio in (
        (sigma, arb(1)),
        (ball(row.scale), ball(row.scale / SC["S_GATE"])),
    ):
        width = scale * (arb(99) / 100).sqrt()
        values = sums(row, left, right, width, ratio)
        print(values, flush=True)
        yield scale, defender_bounds(row, width, x, eps, eta, values)


def main():
    ctx.prec = 96
    row = SC["Row"]()
    x, eps, eta = trial(row)
    for scale, (lower, _, r3, rg, norm) in trial_bounds(row, x, eps, eta):
        check_witness(scale, lower, r3, rg, norm)


if __name__ == "__main__":
    main()
