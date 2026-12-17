#!/usr/bin/env python3
"""Additional exact checks for the XY proof.
The small Pauli matrices use Gaussian integer entries with exact +/-1, +/-i
operations. The rational checks use Fraction. The entry point also replays
the edge certificate of the 0.7224 theorem (refinement.py).
"""
from fractions import Fraction as Q
from itertools import permutations, product
from refinement import verify_refinement
from verify import (
    A, L, alpha, boost, c, charge, gradient, intercept, loss, price, require, retain, rho,
    small_boost, small_gradient, small_intercept, small_loss,
)

def matmul(a, b):
    return [[sum(x*y for x,y in zip(row,col)) for col in zip(*b)] for row in a]

def kron(a, b):
    return [[x*y for x in row for y in row2] for row in a for row2 in b]

def combine(*terms):
    n = len(terms[0][1])
    return [[sum(t*m[i][j] for t,m in terms) for j in range(n)] for i in range(n)]

def pauli():
    I, X, Y, Z = [[1,0],[0,1]], [[0,1],[1,0]], [[0,-1j],[1j,0]], [[1,0],[0,-1]]
    XX, YY, ZZ, II = [kron(P,P) for P in [X,Y,Z,I]]
    H = combine((1,XX),(1,YY))
    require(matmul(H,H) == combine((2,II),(-2,ZZ)))
    v = [0,1,1,0]
    require(combine((1,II),(1,H),(-1,ZZ)) == [[2*i*j for j in v] for i in v])
    # Off-diagonal coefficient of q_ij q_ik in the squared local interaction.
    a = kron(H,I)
    b = combine((1,kron(kron(X,I),X)),(1,kron(kron(Y,I),Y)))
    require(combine((1,matmul(a,b)),(1,matmul(b,a))) == kron(I,combine((2,H))))
    print("Pauli squares, cross terms and Bell projector passed")

def pair():
    # Coordinates are in the two local eigenbases. Z is the in-plane
    # longitudinal axis, X the in-plane transverse one in these coordinates.
    I, X, Z = [[1,0],[0,1]], [[0,1],[1,0]], [[1,0],[0,-1]]
    for m, n, attenuation, gain in ((16, 3, loss, boost), (29, 5, small_loss, small_boost)):
        norm_sq = m*m+n*n
        for sign in (-1, 1):
            v = [m, 0, 0, n*sign]
            def expect(P, R):
                M = kron(P,R)
                return Q(sum(v[i]*M[i][j]*v[j] for i in range(4) for j in range(4)), norm_sq)
            require(expect(I,I)==expect(Z,Z)==1)
            require(expect(I,Z)==expect(Z,I)==1-attenuation)
            require(expect(I,X)==expect(X,I)==expect(X,Z)==expect(Z,X)==0)
            require(expect(X,X)==sign*gain)
            # Equal-bit and unequal-bit amplitudes before the common normalization.
            lo, hi = m-n*sign, m+n*sign
            require(lo**2+hi**2 == 2*norm_sq)
            require(Q(lo*hi, norm_sq) == 1-attenuation)
            require(Q(hi**2, norm_sq) == 1+sign*gain)
    print("Both pair profiles, Schmidt signs, polarizations and transverse correlations passed")

def clocks():
    # Enumerate every weighted order on a graph with a triangle, a path
    # and disjoint edges. Compare local winners with the marginal formula.
    weights = {(0,1):2, (0,2):5, (1,2):3, (1,3):7, (2,4):1, (3,4):4}
    incident = {e: {f for f in weights if set(e) & set(f)} for e in weights}
    total = Q(0)
    marginal = dict.fromkeys(weights,Q(0))
    for order in permutations(weights):
        p, left = Q(1), sum(weights.values())
        seen, won = set(), set()
        for e in order:
            p *= Q(weights[e],left)
            left -= weights[e]
            if not (seen & incident[e]):
                require(not (won & incident[e]))
                won.add(e)
            seen.add(e)
        total += p
        for e in won:
            marginal[e] += p
    require(total==1)
    for e, w in weights.items():
        a,b = (Q(w,sum(x for f,x in weights.items() if i in f)) for i in e)
        require(marginal[e]==a*b/(a+b-a*b))
    print("All weighted orders and local winning marginals passed")

def algebra():
    grid = [Q(k,3) for k in range(4)]
    for a,b,beta in product(grid, repeat=3):
        require((1-a)*(1-b)-a*b*(1-beta*a)*(1-beta*b)
                ==(1-beta*a*b)*(1+beta*a*b-a-b))
    for y,q,t in product(grid, repeat=3):
        u, a = y/(1+y), 2*q/(1+y)
        require((1-a-2*u*(1-(1+t)*a/2))*(1+y)**2
                ==(1-q)**2-(y*y-2*y*q*t+q*q))
    for y,s in product(grid, repeat=2):
        u,v = y/(1+y),s/(1+y)
        k = price(u)
        require(0 <= k <= A)
        lhs = ((1-c)*alpha*(1+y)+2*c*s-rho*(1+2*s)
               +(L*(y-s)**2+k*s*s)/(1+y)-L*(y-s))
        rhs = ((L+k)*v*v+(L*(1-2*u)+2*c-2*rho)*v
               +(1-c)*alpha-rho*(1-u)-L*u*(1-u))
        require((1-u)*lhs==rhs)
    for y,Y,q,r in product(grid,repeat=4):
        a,b = 2*q/(1+y),2*r/(1+Y)
        x = b*y/(1+y)+a*Y/(1+Y)
        N = (1+y)*(1+Y)/4
        require((2*(a+b)-2*x-a*b)*N == q+r-q*r)
        for s, i, g in ((loss, intercept, gradient), (small_loss, small_intercept, small_gradient)):
            require((i*(a+b)+g*x)*N == charge(y,s)*r+charge(Y,s)*q)
    # Each endpoint may be unmatched, paired weakly or paired strongly.
    # Split the attenuation slack into the surplus, product and square terms.
    for a,b in product([Q(0), small_loss, loss], repeat=2):
        require(a*a+b*b >= 2*a*b)
        for t,ex in product([Q(-1),Q(1)], [Q(0),Q(1)]):
            base = alpha*(1+t)-1
            lhs = (a+b-a*b)*(base+ex)
            rhs = a*charge(t,a)+b*charge(t,b)+(1-retain)*ex
            parts = ((2*loss-a-b+a*b)*ex, a*b*(base+(1-t)/2), (a-b)**2*(1-t)/4)
            require(min(parts) >= 0 and rhs-lhs == sum(parts))
    print("Dual edge geometry, quadratic reduction and race denominator passed")

def check_strips(tex, root):
    """Catch transcription drift between the paper, the replay and Lean."""
    import re
    from refinement import ROWS

    lean = (root/"QuantumXY"/"Bands.lean").read_text()
    phase = (root/"QuantumXY"/"Phase.lean").read_text()
    strips = re.findall(r"^lemma strip(\d+) : Strip (.*?) (true|false) := by", lean, re.M | re.S)
    table = [line for line in tex.splitlines() if line.startswith("$[") and line.count("&") == 5]
    require(len(strips) == len(table) == len(ROWS))
    for i, row in enumerate(ROWS):
        p, q, h, k, center, a, b, r, l, ll, j, jj = row
        label = "-" if center == -1000 else str(center)
        cells = [f"[{p},{q}]", f"{h},{k}", f"{a},{b}", label, f"{l},{ll}", f"{j},{jj}"]
        require(re.findall(r"\$([^$]+)\$", table[i]) == cells)
        if center > 0:
            marker = f"lemma line{center} "
            require(marker in phase)
            proof = phase.split(marker, 1)[1].split("\n\n", 1)[0]
            require(f"({a}/100000)+({b}/100000)*t ≤ surplus F t" in proof)
            require(f"≤ {center}/1000)" in proof)
        index, body, low = strips[i]
        require(int(index) == i and (low == "true") == (q <= 30))
        require(r == (-3 if p < 0 else 0 if p == 0 else 3))
        v = 4*c*10**7+100*a+min(b*p, b*q)
        vv = 4*c*10**7+100*a+b*q
        numerators = (p, q, h, k, a, b, r, l, ll, j, jj, v, vv)
        scales = (100, 100, 10000, 10000, 100000, 100000, 5, 100, 100, 100, 100, 10**7, 10**7)
        require(body.split() == [f"({num}/{den})" for num, den in zip(numerators, scales)])
    print("All certificate rows agree in Lean, the paper and the rational replay")


def article_regressions():
    """Reject missing proof links as well as typos in mathematical sections."""
    from pathlib import Path
    from check_axioms import paper_errors
    from make_arxiv import check_links, proof_links
    check_links()
    tex = Path(__file__).with_name("main.tex").read_text()
    require(not paper_errors(tex))
    check_strips(tex, Path(__file__).parent)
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
    for name in ("Qubit.run_product", "Weights.from_matrix", "Elliptope.feasible_rows"):
        missing = tex.replace(name, "Weights.finite_guarantee")
        require(f"article omits {name}" in paper_errors(missing))
    require(any("no Lean reference" in e for e in paper_errors(tex + "\n\\sect{Unsupported}")))
    print("Article references resolve to required Lean reports")


def audit_regressions():
    """Exercise the report parser on synthetic data without compiling Lean."""
    import re
    import subprocess
    import sys
    from pathlib import Path
    root = Path(__file__).resolve().parent
    names = re.findall(r"^#print axioms (\S+)", (root/"Axioms.lean").read_text(), re.M)
    modules = ["QuantumXY"] + [
        ".".join(p.relative_to(root).with_suffix("").parts)
        for p in sorted((root/"QuantumXY").rglob("*.lean"))
    ]
    clean = "".join(f"'{name}' depends on axioms: [propext]\n" for name in names)
    clean += "".join(f"Audited module {name} declarations 1\n" for name in modules)

    def check(report, error=None):
        p = subprocess.run([sys.executable, str(root/"check_axioms.py")],
                           input=report, capture_output=True, text=True)
        require(p.returncode == (1 if error else 0))
        if error:
            require(error in p.stderr)

    check(clean)
    check(clean.replace(f"Audited module {modules[-1]} declarations 1\n", ""),
          f"no full declaration audit for {modules[-1]}")
    check(clean.replace("[propext]", "[extraAxiom]", 1), "Quot.sound: extraAxiom")
    print("Axiom report rejects missing modules and unapproved dependencies")

if __name__=="__main__":
    article_regressions()
    audit_regressions()
    pauli()
    pair()
    clocks()
    algebra()
    verify_refinement()
