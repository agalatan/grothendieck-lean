# research/higher-degree/code/coupled-codex-0ee5/quadratic.py
"""Scalar comparison for a normal perturbed by its first two Hermite modes."""

from functools import lru_cache, partial
from pathlib import Path
import sys

from flint import fmpq as Q, arb as R, ctx

A = Q(9, 25)
B = Q(8, 5)
FEE = Q(2, 10**5)


def require(cond):
    if not cond:
        raise ArithmeticError("quadratic comparison rejected")


MODES = ("quadratic", "affine")
SHARP = Q(326025, 10**6)
EPS = Q(35, 1000)
CROSS = Q(227, 1000)


def weights(lam, mode):
    require(mode in MODES and lam > 0)
    if mode == "affine":
        a, eps, visible, fee = SHARP, Q(0), Q(0), Q(0)
    else:
        a, eps, fee = A, EPS, FEE
        visible = 1 / (Q(3, 4) * (1 + eps) + B / (4 * lam) + CROSS**2 / (eps * lam**2))
    return (
        1 / (1 + eps),
        lam / (2 * a),
        2 * lam / ((1 + eps) * lam + 2 * a),
        1 / (2 * (1 + eps) + 2 * a / lam),
        visible,
        fee,
    )


def check():
    with ctx.workprec(128):
        root = R(2).sqrt()
        mu = R.pi().sqrt() / 2
        k = R.pi() / (2 * root)
        a, b = R(A), R(B)
        # Exclude high slopes, large quadratic coefficients and the two tails.
        lip = (1 + (-R(3) / 2).exp() * 2) / 2
        require(mu * lip / (2 * root) < R(CROSS))
        # Constants in the sharp affine slope comparison of Excess section 2.
        euler = R(1).exp()
        require(23 / (27 * euler) < 1 - euler / 4 and mu / euler < R(SHARP))
        h = (2 * k * (2 / R.pi()).sqrt() + mu) * (-R(1) / 2).exp()
        require(mu < 8 * a and h < 4 * b)
        require(4 * mu - 16 * a + h**2 / (4 * b) < 0)
        require(2 * h - 4 * b + mu**2 / (4 * a) < 0)
        require(5 * 6 + 2 * 37 < 128)
        require(
            2 * mu * (5 + 2 * (6 + R(1) / 6)) * (-R(18)).exp()
            + 256 * mu * (-R(8192)).exp()
            < R(FEE)
        )

        unit = 2**17

        @lru_cache(None)
        def folded(i, j):
            z, s = R(i) / unit, R(abs(j)) / unit
            if j == 0:
                return k * abs(z)
            u = z / (s * root)
            return k * z * u.erf() + mu * s * (-(u * u)).exp()

        @lru_cache(None)
        def moment(i, j, m):
            if m == 0:
                return folded(i, j)
            z, s, c = R(i) / unit, R(j) / unit, R(m) / unit
            disc = j * j - 4 * m * (i - m)
            if disc <= 0:
                return k * z
            d = R(disc).sqrt() / unit
            lo, hi = (-s - d) / (2 * c), (-s + d) / (2 * c)

            def end(u):
                return mu * (s + c * u) * (-u * u / 2).exp() - k * z * (u / root).erf()

            return k * z + end(hi) - end(lo)

        @lru_cache(None)
        def gap(i, j, m):
            z, y, c = R(i) / unit, R(j) / unit, R(m) / unit
            avg = (moment(i, unit + j, m) + moment(i, unit - j, m)) / 2
            return (
                avg
                - folded(i, unit)
                + mu * z * (-z * z / 2).exp() * c
                - a * y * y
                - b * c * c
            )

        boxes = 0

        def cover(i, j, m, di, dj, dm):
            nonlocal boxes
            z0 = R(max(0, i, -i - di)) / unit
            z1 = R(max(abs(i), abs(i + di))) / unit
            c1 = R(m + dm) / unit
            curv = mu * (1 + c1 * (z1**3 + 3 * z1)) * (-z0 * z0 / 2).exp()
            terms = [curv * di * di, 2 * a * dj * dj, 2 * b * dm * dm]
            limit = R(FEE) - sum(terms) / (8 * unit**2)
            if all(
                gap(x, y, z) < limit
                for x in (i, i + di)
                for y in (j, j + dj)
                for z in (m, m + dm)
            ):
                boxes += 1
                return
            # The choice of splitting direction has no bearing on the proof.
            d = max(range(3), key=lambda x: float(terms[x]))
            start, size = [i, j, m], [di, dj, dm]
            if size[d] % 2:
                raise ArithmeticError(("mesh exhausted", start, size, gap(i, j, m)))
            size[d] //= 2
            cover(*start, *size)
            start[d] += size[d]
            cover(*start, *size)

        cover(-128 * unit, 0, 0, 256 * unit, 4 * unit, 2 * unit)
        print(
            "Quadratic comparison",
            boxes,
            "boxes",
            gap.cache_info().currsize,
            "nodes",
            flush=True,
        )


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("generate", "verify"):
        raise SystemExit("Pass generate or verify, then the local proposal directory")
    if not __debug__:
        raise RuntimeError("Enable assertions in inherited checks")
    import verify as v

    # Use the same search and independent replay as for the original mixture.
    v.projection = sys.modules[__name__]
    v.w = Q(5, 8)
    v.e, v.j = (1 - v.w) * v.E + v.w * v.eps, v.w * v.eta
    v.cap = Q(285149, 400000)
    v.lower = Q(1402775391111, 10**12)
    require((v.e, v.j) == (Q(783650, 10**6), Q(85250, 10**6)))
    folder = Path(sys.argv[2])
    if sys.argv[1] == "generate":
        import generate

        generate.generate(folder)
    else:
        sys.path.insert(0, str(v.HERE.parent / "crest-codex-6832"))
        import peak

        v.replay(
            folder,
            mixed_limit=Q(71299, 10**5),
            peak_test=partial(peak.joint, v.shared.peakhull),
        )


if __name__ == "__main__":
    main()
