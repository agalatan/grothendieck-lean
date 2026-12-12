"""Phase-covariant uniform cubic correction. Agent-ID: codex-4db8 (#1289).

python3 -IB phase.py with python-flint and C++17. See PHASE.md.
"""

from math import comb, factorial
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from flint import arb as R, ctx

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import interact as h  # noqa: E402

p = h.p
ctx.prec = 176
reserve = R(1)/200


def cost(x, y):
    return p.plus((0, 0, 0, 0, 0, 0, x, y), R(0))[0]


# Rational proposals only. Their construction is not used in the proof.
profile = [
    (13, 65, 144, 124), (70, 66, -615, 224), (171, 483, -912, 620),
    (315, 702, -1062, 967), (500, 828, -519, 1005), (722, 453, -707, 1177),
    (979, -124, -857, 908), (1267, -855, -1062, 916), (1581, -1811, -718, 1105),
    (1916, -3018, -466, 1445), (2268, -4670, -1152, 2139), (2631, -6301, -1591, 2928),
    (3000, -5861, -2422, 5170), (6001, -10001, -8000, 3300),
]


def fit(z):
    r = z*1000
    for a, b in zip(profile, profile[1:]):
        if r < b[0]:
            t = ((r-a[0])/(b[0]-a[0])).max(R(0))
            return [(v+t*(w-v))/1000 for v,w in zip(a[1:], b[1:])]
    raise ArithmeticError("radius")


L = p.P-R(46)/10
knots = [R(j)/256 for j in (0, 2, 5, 9, 14, 21, 30, 41, 54, 69, 86, 105, 124, 144)]
N = 40
cut = R(1)/512
limit = 6


def coeffs(x, y):
    """Ascending powers of r for W, r, B, C, D."""
    a, e, f = p.plus((0, 0, 0, 0, 0, 0, x, y), R(0))[1][8:]
    R0 = [a-x+e, 0, x-2*e, 0, e/2, 0]
    R2 = [0, 0, y/p.sq2-3*f/p.sq6, 0, f/p.sq6, 0]
    return [
        [0, p.profile(R(0)), 0, p.be-6*p.nu/p.sq12, 0, p.nu/p.sq12],
        [0, 1, 0, 0, 0, 0],
        [0, 1-2/(20*p.sq2), 0, 1/(20*p.sq2), 0, 0],
        [u+v for u, v in zip(R0, R2)],
        [u-v for u, v in zip(R0, R2)],
    ]


def bernstein(c, l, u):
    """Degree five Bernstein coefficients, including zeros."""
    a = [sum(c[j]*comb(j, k)*l**(j-k) for j in range(k, 6))*(u-l)**k
         for k in range(6)]
    return [sum(a[k]*comb(i, k)/comb(5, k) for k in range(i+1)) for i in range(6)]


def moments(l, u):
    m0 = ((-l**2).exp()-(-u**2).exp())
    m1 = ((u.erf()-l.erf())*R.pi().sqrt()/2 + l*(-l**2).exp()-u*(-u**2).exp())
    m = [m0, m1]
    for j in range(2, 6):
        m.append(l**j*(-l**2).exp()-u**j*(-u**2).exp()+j*m[j-2]/2)
    return m


def weights(l, u):
    m = moments(l, u)
    w = []
    for i in range(6):
        v = sum(comb(i, j)*(-l)**(i-j)*comb(5-i, k)*(-1)**k*u**(5-i-k)*m[j+k]
                for j in range(i+1) for k in range(6-i))
        w.append(v*comb(5, i)/(u-l)**5)
    if not (all(v > 0 for v in w) and (sum(w)-m[0]).contains(0)):
        raise ArithmeticError("radial weights")
    return w


def radial():
    intervals = [cut, R(1)/128, R(1)/64, R(1)/32, R(1)/16]+[R(j)/8 for j in range(1, 25)]+[R(j)/4 for j in range(13, 25)]
    cs = coeffs(R(1), R(0)) + coeffs(R(0), R(1))[3:]
    for l, u in zip(intervals, intervals[1:]):
        for m,W,r,B,C,D,E,F in zip(weights(l, u), *(bernstein(c, l, u) for c in cs)):
            if not (W > 0 and B > 0 and r > 0):
                raise ArithmeticError("control positivity")
            ga, gb, v = fit(r)
            yield [m, W, r, B, C, D, E, F, ga, gb, v]


def minus(s):
    v = s/250
    for m, n in [(88802, 683), (129406, 789)]:
        a = R(n)/1000
        v += m*((a*a+s).sqrt()-a)/100000
    return v


def gram(c, d, m):
    """Integrate a product whose odd powers vanish."""
    if any((i+j)%2 and not (a == 0 or b == 0)
           for i,a in enumerate(c) for j,b in enumerate(d)):
        raise ArithmeticError("odd product")
    return sum(a*b*m[(i+j)//2] for i,a in enumerate(c) for j,b in enumerate(d))


def radial_bounds():
    """Check the exterior and inverse-radius norms directly from the radial fields."""
    W, u, B, c, d = coeffs(R(1), R(0))
    _, _, _, e, f = coeffs(R(0), R(1))
    # W/r is a quadratic in T. The same constant term divides the two tails.
    if not (all(W[i] == 0 for i in (0, 2, 4))
            and W[1] > R(1)/2 and W[3] > 0 and W[5] > 0):
        raise ArithmeticError("radial profile")

    def primary(m, bound):
        a = (gram(c,c,m)+gram(d,d,m))/2
        b = (gram(e,e,m)+gram(f,f,m))/2
        h = (gram(c,e,m)+gram(d,f,m))/2
        if not (gram(u,u,m) < bound and gram(B,B,m) < bound
                and a < bound and (bound-a)*(bound-b) > h*h):
            raise ArithmeticError("Gaussian norms")

    primary([factorial(k) for k in range(6)], (R(105)/100)**2)
    # Twice the inverse-radius moments. E[2 T^k/r] = 2 Gamma(k+1/2).
    m = [2*R.pi().sqrt()]
    for k in range(5):
        m.append(m[-1]*(2*k+1)/2)
    primary(m, R(2))

    # Additional fields of TILTED section 1, grouped by angular frequency.
    z = [0, R(1)]
    zl = [0, -p.sq2, 0, 1/p.sq2]
    zl5 = [0, 6/p.sq12, 0, -6/p.sq12, 0, 1/p.sq12]
    n1 = p.p - p.P/400
    if not all(t > 0 for t in (p.P, n1, p.n2, p.n3)):
        raise ArithmeticError("minus normalizations")
    F1 = [0, 1-3/(20*p.sq2), 0, 3/(40*p.sq2)]
    F2 = [0, R(45)/100-p.sq2+R(42)/(100*p.sq12), 0,
          1/p.sq2-R(42)/(100*p.sq12), 0, R(7)/(100*p.sq12)]

    def norm(v):
        return gram(v, v, m)

    even = [[R(1)], [0,0,1/p.sq2], [-1,0,R(1)], [0,0,-3/p.sq6,0,1/p.sq6],
            [0,0,1/p.sq2], [R(1),0,-2,0,R(1)/2]]
    traces = [
        norm(z)+norm(zl),  # E_1, E_3
        norm(zl)+norm(zl5),  # E_2, E_5
        norm([0,0,0,1/p.sq6]),  # E_4
        norm([1+p.bA,0,-p.bA])+norm([0,0,-p.bB/p.sq2]),  # Z
        norm(B)/n1+norm(F2)/p.n3,  # F_0, F_2
        norm(F1)/p.n2,  # F_1
        sum(map(norm, even))/p.P,  # F_3 through F_8
    ]
    if not all(t < 4 for t in traces):
        raise ArithmeticError("perturbation norms")
    return W[1]


def tails():
    g0 = radial_bounds()
    # Integrate 2 exp(-r^2)/g(0) times the squared columns on both tails.
    m = [R.pi().sqrt()*(cut.erf()+R(limit).erfc())/2,
         (1-(-cut**2).exp()+R(-limit**2).exp())/2]
    for j in range(2, 11):
        m.append(((j-1)*m[j-2]-cut**(j-1)*(-cut**2).exp()
                  +limit**(j-1)*R(-limit**2).exp())/2)
    def sq(c):
        return 2*sum(u*v*m[i+j] for i,u in enumerate(c) for j,v in enumerate(c))/g0
    def tc(x,y):
        _, _, _, C, D = coeffs(R(x),R(y))
        return (sq(C)+sq(D))/2
    _, rr, B, _, _ = coeffs(R(1), R(0))
    return sq(rr), sq(B), tc(1,0), tc(0,1), tc(1,1)


def exterior(bins):
    a, b = cost(R(1), R(0)), cost(R(0), R(1))
    c = (cost(R(1), R(1))-a-b)/2
    if not (a-abs(c) > R(74)/100 and b-abs(c) > R(74)/100 and L > 2):
        raise ArithmeticError("price matrix")
    if not sum(m*(g*g+h0*h0).sqrt() for m,*_,g,h0,v in bins) < R(3)/2:
        raise ArithmeticError("angular charge")
    if not 4*R(105)/100 + R(9)/16*R(3)/2 + R(1)/5 < (R(74)/100-reserve)*8:
        raise ArithmeticError("large amplitude")


def obstruction():
    """Lower bound by moment averages on annular sectors, b=0."""
    n = 64
    step = R.pi()/n
    angular = [(step.sin()/step*(2*j*step).cos(), step.sin()/step*(2*j*step).sin())
               for j in range(n)]
    x, y = R(28)/100, R(19)/100
    u, o = -R(1)/10, R(74)/100
    price = 2*(L*u*u+cost(x,y))+minus(o*o)
    cols = coeffs(x, y)
    total = R(0)
    for i in range(6*16):
        m = moments(R(i)/16, R(i+1)/16)
        W, r, B, C, D = [sum(a*b for a,b in zip(row,m)) for row in cols]
        for c, s in angular:
            def pair(sign, omega):
                a, d, b = W+r*u+sign*C*c, sign*D*s, omega*B
                return (a*a+(d+b)**2).sqrt()+(a*a+(d-b)**2).sqrt()-2*a
            first = pair(1, o)+pair(-1, 0)
            second = pair(-1, o)+pair(1, 0)
            total += first.max(second)/n
    excess = (total-price)/2
    if not excess > R(95)/10000:
        raise ArithmeticError("matching obstruction")
    print("matching excess per pair > 0.0095", flush=True)


def generate(path):
    bins = list(radial())
    exterior(bins)
    if not (sum(s[0] for s in bins)+R(-limit**2).exp()-(-cut**2).exp()).contains(0):
        raise ArithmeticError("partition")
    tu, ty, ta, tb, tab = tails()
    vertices = []
    for q0 in bins:
        W, r, B = q0[1:4]
        base = [2*((W*W+B*B*s).sqrt()-W) if j else R(0) for j,s in enumerate(knots)]
        vertices.append(q0+base)
    moment = sum(row[0]*row[10] for row in vertices)
    for j,s in enumerate(knots[1:], 1):
        gap = (minus(s)-s*(ty+reserve)-sum(row[0]*row[11+j] for row in vertices))/moment
        if not gap > 0:
            raise ArithmeticError("minus slack")
        for row in vertices:
            row[11+j] += gap*row[10]
    with path.open("w") as out:
        def line(*vs):
            print(" ".join(h.cell(t) for t in vs), file=out)
        print(len(vertices), len(knots), N, file=out)
        a = cost(R(1), R(0))-ta
        b = cost(R(0), R(1))-tb
        c = (cost(R(1), R(1))-tab-a-b)/2
        line(L-tu-reserve, a-reserve, b-reserve, c)
        line(*knots)
        for j in range(N):
            # Circumscribed regular polygon.
            theta = 2*R.pi()*j/N
            scale = (R.pi()/N).cos()
            line(R(1)/N,
                 theta.cos()/scale, theta.sin()/scale)
        for row in vertices:
            line(*row)


def main():
    obstruction()
    with tempfile.TemporaryDirectory() as td:
        file = Path(td)/"table"
        generate(file)
        exe = Path(td)/"check"
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-frounding-math",
            "-ffp-contract=off", str(HERE/"phase.cpp"), "-o", str(exe)
        ], check=True)
        with file.open("r") as inp:
            subprocess.run([str(exe)], stdin=inp, check=True)


if __name__ == "__main__":
    main()
