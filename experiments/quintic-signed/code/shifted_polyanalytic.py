"""The sharp inverse-radius price, uniform in a complex shift and in the analytic degree.

The coefficients may depend on independent remote variables.  See the accompanying
derivation for translation and reduction to one radial block.  Agent-ID: codex-a7c4.
"""
from fractions import Fraction as Q
from math import comb, factorial
import sys
from pathlib import Path


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def determinant(a):
    if not a:
        return Q(1)
    return sum((-1)**j * a[0][j] * determinant(
        [r[:j]+r[j+1:] for r in a[1:]]) for j in range(len(a)))


def radial_matrix():
    laguerre = [[Q((-1)**k * comb(j,k), factorial(k)) for k in range(j+1)] for j in range(3)]
    def moment(k):
        return Q(factorial(2*k), 4**k * factorial(k))
    def product(p,q,mom):
        return sum(a*b*mom(i+j) for i,a in enumerate(p) for j,b in enumerate(q))
    basis = [[product(p,q,factorial) for q in laguerre] for p in laguerre]
    require(basis == [[int(i==j) for j in range(3)] for i in range(3)], "Laguerre normalization")
    return [[product(p,q,moment) for q in laguerre] for p in laguerre]


def shifted_pivots(price):
    h=radial_matrix()
    a=[[price*(i==j)-h[i][j] for j in range(3)] for i in range(3)]
    return [determinant([r[:k] for r in a[:k]]) for k in (1,2,3)]


LO, HI = Q("1.695602078"), Q("1.695602079")
RATE=Q("6.010753")


def verify():
    require(all(v>0 for v in shifted_pivots(HI)) and shifted_pivots(LO)[-1]<0,
            "centered inverse-radius pencil")
    require(4*HI**2*Q("3.141592654") < RATE**2, "uniform squared projection price")
    print("Largest radial eigenvalue divided by sqrt(pi) in", LO, HI)
    print("Uniform projected-error coefficient is below", RATE)


def contacts(archive):
    sys.path.insert(0,str(archive.resolve()))
    from gaussian_quadrature_rice import MU_UP, polynomial, majorant, low_sqrt
    from reverse_fifth_planes import ROWS,LAM
    def reverse_support(lo,hi):
        require(hi<=2 and 6*LAM**2<=1, "shape and Gaussian range")
        poly=polynomial(LAM,(lo+hi)/2)
        absolute=low_sqrt(Q("3.141592654")*(1+LAM**2)/4,10**12)+Q(1,10**12)
        return min(absolute,MU_UP*max(majorant(poly,v) for v in (lo,hi)))
    old=Q("6.92821")
    def point(t,r,shape,k,balanced=False):
        gap=reverse_support(*shape)-t-LAM*r
        require(gap>=0,"test rectangle excluded by Rice")
        return min((c+Q(".93")*b+e+(2+shape[1])*f)/(1-eta**2 if balanced else 1)
                   +k*(1/eta if balanced else 1+1/eta)*gap
                   for eta,c,b,e,f in ROWS)
    for tag,t,r,shape in [
        ("new atlas",Q(".83883840"),Q(".27081357"),(Q(".75"),Q("1.2"))),
        ("lower-shape",Q(".83761693583"),Q(".28933333369"),(Q(".10"),Q(".12")))]:
        a,b=point(t,r,shape,old),point(t,r,shape,RATE)
        require(b<a,"lack of strict improvement in fifth penalty")
        print(tag, "old and new bounds on negative fifth energy:",float(a),float(b))
        exact=point(t,r,shape,RATE,True)
        require(exact<b, "balanced fifth projection bound")
        print(tag,"balanced error sharing gives:",float(exact))
        if tag=="new atlas":
            require(b<Q(".155"),"new atlas fifth penalty")
        else:
            require(b<Q(".012"),"low-shape fifth penalty")


if __name__=="__main__":
    verify()
    if len(sys.argv)>1:
        contacts(Path(sys.argv[1]))
