"""Phase-covariant uniform cubic correction. Agent-ID: codex-4db8 (#1289).

python3 -IB phase.py with python-flint and C++17. See PHASE.md.
"""

from math import comb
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
reserve = R(1)/2000


def cost(x, y):
    return p.plus((0, 0, 0, 0, 0, 0, x, y), R(0))[0]


# Rational proposals only. Their construction is not used in the proof.
profile = [
    (13, 65, 144, 124), (70, 66, -615, 224), (171, 391, -967, 622),
    (315, 585, -1185, 925), (500, 798, -688, 939), (722, 420, -778, 1106),
    (979, -133, -832, 945), (1267, -794, -927, 957), (1581, -1706, -575, 1065),
    (1916, -2954, -395, 1486), (2268, -4666, -1126, 2164), (2631, -6297, -1586, 2936),
    (3000, -5838, -2428, 5172), (6001, -10000, -8000, 3300),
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


def tails():
    # Integrate 2 exp(-r^2)/g(0) times the squared columns on both tails.
    m = [R.pi().sqrt()*(cut.erf()+R(limit).erfc())/2,
         (1-(-cut**2).exp()+R(-limit**2).exp())/2]
    for j in range(2, 11):
        m.append(((j-1)*m[j-2]-cut**(j-1)*(-cut**2).exp()
                  +limit**(j-1)*R(-limit**2).exp())/2)
    def sq(c):
        return 2*sum(u*v*m[i+j] for i,u in enumerate(c) for j,v in enumerate(c))/p.profile(R(0))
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
    if not sum(m*(g*g+h0*h0).sqrt() for m,*_,g,h0,v in bins) < R(6)/5:
        raise ArithmeticError("angular charge")
    if not (1+R(207**2+44**2+104**2+5**2+8**2+106**2)/10**6 < (R(105)/100)**2
            and 1+R(1)/400 < (R(105)/100)**2 and
            4*R(105)/100 + R(9)/16*R(6)/5 + R(16)/80 < (R(74)/100-reserve)*8):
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
