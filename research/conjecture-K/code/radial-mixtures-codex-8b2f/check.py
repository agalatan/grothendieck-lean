"""Exact examples and coefficient identities for RADIAL_MIXTURES.md (#1152).

Agent-ID: codex-8b2f. Standard library only, no floating point.
These are checks of the algebra. The probabilistic argument is in the note.
"""
from fractions import Fraction as Q
from math import comb, factorial, prod


def require(ok, context):
    if not ok:
        raise ArithmeticError(context)


def rising(x, m):
    return prod(x + j for j in range(m))


def cubic(a, b, c):
    """Coefficients of (x+a)(x+b)(x+c), in ascending order."""
    return [a*b*c, a*b + a*c + b*c, a+b+c, 1]


def row(n, p, q):
    a = Q(n, 2)
    shapes = [(a+r)/p for r in range(p)]
    removed = max(s for s in shapes if s <= q)
    shapes.remove(removed)
    require(len(shapes) == p-1 and 0 < min(shapes) <= max(shapes) < 2, (n, p, q))
    # Compare moments of (R^2/2)^p before and after the beta split.
    for m in range(1, 5):
        beta = rising(removed, m) / rising(q, m)
        mixed = p**(p*m) * beta * rising(q, m) * prod(rising(b, m) for b in shapes)
        require(mixed == rising(a, p*m), (n, p, q, m))
    return shapes


def main():
    lhs = cubic(Q(1, 2), Q(1, 2), Q(5, 4))
    rhs = cubic(1, 1, Q(1, 4))
    require([a-b for a, b in zip(lhs, rhs)] == [Q(1, 16), 0, 0, 0], "Wallis")
    for p in range(2, 17):
        for q in (Q(1, 2), Q(1)):
            for n in range(1, int(2*p*q)+1):
                row(n, p, q)
        planar = row(2, p, Q(1))
        require(planar == [Q(j, p) for j in range(1, p)], p)
        for m in range(1, 7):
            # Polar integration, then independent normal times radial product.
            angle = Q(comb(2*m, m), 4**m)
            polar = Q(2**(p*m)*factorial(p*m), (2**(p-1)*factorial(p))**m) * angle
            normal = Q(factorial(2*m), 2**m * factorial(m))
            scale = Q(p**p, factorial(p))**m * prod(rising(b, m) for b in planar)
            require(polar == normal * scale, (p, m))
            require(scale == Q(factorial(p*m), factorial(p)**m * factorial(m)), (p, m))
    rows = [row(3, 5, Q(1, 2)), row(14, 7, Q(1)), row(2, 4, Q(1))]
    k = len(rows)
    columns = list(zip(*rows))
    require(len(columns) == 3, "minimum degree")
    for col in columns:
        total = sum(col)
        require(total/(total + Q(1, 4)) < Q(8*k, 8*k+1) < 1, col)
        for m in range(1, 5):
            for b in col:
                # The mixed moment testing E[V_i/b_i | T] = T/B against T^m.
                rest = total-b
                mixed = sum(comb(m, r)*rising(b, r+1)*rising(rest, m-r)
                            for r in range(m+1))
                require(mixed/b == rising(total, m+1)/total, (col, m))
    print("PASS Wallis identity, radial and planar moments, unequal column totals")


if __name__ == "__main__":
    main()
