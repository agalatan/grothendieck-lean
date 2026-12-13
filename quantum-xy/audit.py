#!/usr/bin/env python3
"""Additional exact checks for the XY proof. Agent codex-c71e.
The small Pauli matrices use Gaussian integer entries with exact +/-1, +/-i
operations. Scalar checks use Fraction. No solver or external file is needed.
"""
from fractions import Fraction as Q
from itertools import product
from math import comb
from verify import L, c, A, B, alpha, rho, require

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

def hand():
    # The tangent to 1+R at 5/8 dominates the claimed affine function.
    t = Q(5,8)
    a = [Q(157,200)*k for k in (1,Q(1,8),Q(3,64),Q(25,1024))]
    h = sum(k*t**(2*i+1) for i,k in enumerate(a))
    d = sum(k*(2*i+1)*t**(2*i) for i,k in enumerate(a))
    require(1+h-t*d-Q(14,15)>Q(1,2500) and d>Q(14,15))
    # Check cubic identities at four distinct rationals.
    for j in range(4):
        t = Q(j,3)
        for half, row in enumerate(((1419,424,284,324),(324,364,584,309))):
            u = (t+half)/4
            C = Q(7,9)*Q(14,15)-Q(7,10)*(1-u)-Q(2,3)*u*(1-u)
            D = Q(4,9)-Q(14,10)+Q(2,3)*(1-2*u)
            require(2025*(Q(16,3)*C-D*D)==11+(60*u-10)**2)
            cubic = 2025*(4*(Q(2,3)+Q(8,9)*(1-u))*C-D*D)
            bern = sum(v*comb(3,i)*t**i*(1-t)**(3-i) for i,v in enumerate(row))
            require(9*cubic == bern)
    print("Hand proof tangent, square and two cubic expansions passed")

def algebra():
    # Grid check of identities of degree at most two per variable after
    # clearing denominators. Each variable takes more than two values.
    grid = [Q(k,3) for k in range(4)]
    for a,b,beta in product(grid, repeat=3):
        require((1-a)*(1-b)-a*b*(1-beta*a)*(1-beta*b)
                ==(1-beta*a*b)*(1+beta*a*b-a-b))
    for y,q,t in product(grid, repeat=3):
        u, a = y/(1+y), 2*q/(1+y)
        require((1-a-2*u*(1-(1+t)*a/2))*(1+y)**2
                ==(1-q)**2-(y*y-2*y*q*t+q*q))
    for y,s,K in product(grid, repeat=3):
        u,v = y/(1+y),s/(1+y)
        lhs = ((1-c)*alpha*(1+y)+2*c*s-rho*(1+2*s)
               +(L*(y-s)**2+K*s*s)/(1+y)-L*(y-s))
        rhs = ((L+K)*v*v+(L*(1-2*u)+2*c-2*rho)*v
               +(1-c)*alpha-rho*(1-u)-L*u*(1-u))
        require((1-u)*lhs==rhs)
    # Finite precision budget with sqrt(2) < 3/2.
    require((1-c)*alpha*Q(1,10**22)+3280*Q(3,2*10**11)+Q(1,10**6)<rho-Q(709,1000))
    print("Dual edge geometry, quadratic reduction and slack budget passed")

if __name__=="__main__":
    pauli()
    hand()
    algebra()
