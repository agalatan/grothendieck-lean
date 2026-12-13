#!/usr/bin/env python3
"""Numerical stress tests for the XY proof. codex-c71e. Requires NumPy and SciPy.
These tests use direct diagonalization and small-graph dynamic programming.
They are separate from the universal rational certificate in verify.py.
"""
from functools import lru_cache
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import minimize
from scipy.special import hyp2f1
from verify import alpha, c, L, A, B, rho

alpha, c, L, A, B, rho = map(float, (alpha, c, L, A, B, rho))
rng = np.random.default_rng(20261213)

def optimum(n, edges):
    # I - XX - YY on distinct endpoints swaps opposite bits with amplitude -2.
    # Work in the bit-count blocks and retain a normalized maximizing vector.
    energy = -np.inf
    for k in range(n//2+1):
        strings = [s for s in range(1<<n) if bin(s).count('1') == k]
        idx = {s:i for i,s in enumerate(strings)}
        H = np.eye(len(strings))
        for i,j,w in edges:
            for a,s in enumerate(strings):
                b = s ^ (1<<i) ^ (1<<j)
                if b in idx:
                    H[a,idx[b]] -= 2*w
        vals, vecs = eigh(H)
        if vals[-1] > energy:
            energy = vals[-1]
            psi = np.zeros(1<<n)
            psi[strings] = vecs[:,-1]
    inds = np.arange(1<<n)
    G = np.eye(n)
    z = np.zeros((n,n))
    for i in range(n):
        for j in range(i):
            opp = ((inds>>i) ^ (inds>>j)) & 1
            G[i,j] = G[j,i] = np.dot(psi * opp, psi[inds ^ (1<<i) ^ (1<<j)])
            z[i,j] = z[j,i] = np.dot(psi**2, 2*opp-1)
    return energy, G, z

def vector_solution(W):
    n = len(W)
    def func(U):
        V = U.reshape(n,n)
        lengths = np.linalg.norm(V,axis=1,keepdims=True)
        V = V/lengths
        grad = W @ V
        row = np.sum(V*grad,axis=1,keepdims=True)
        return row.sum()/2, ((grad - V*row)/lengths).ravel()
    best = None
    for _ in range(4):
        res = minimize(func, rng.normal(size=n*n), jac=True, method="BFGS",
                       options={"gtol":1.e-11,"maxiter":1200})
        V = res.x.reshape(n,n)
        V = V/np.linalg.norm(V,axis=1,keepdims=True)
        T = -(V@V.T)
        y = (W*T).sum(axis=1)
        S = W+np.diag(y)
        gap = max(0.,-np.linalg.eigvalsh(S)[0])*n/2
        if best is None or gap<best[0]:
            best = (gap,T,y,S)
        if gap < 1.e-8:
            break
    return best

def matching(W):
    @lru_cache(None)
    def m(vertices):
        if not vertices:
            return 0.
        i, rest = vertices[0], vertices[1:]
        return max([m(rest)]+[W[i,j]+m(rest[:k]+rest[k+1:]) for k,j in enumerate(rest)])
    return m(tuple(range(len(W))))

def check(W):
    n = len(W)
    W = W / (W.sum()/2)
    d = W.sum(axis=1)
    I,J = np.where(np.triu(W)>0)
    w = W[I,J]
    dot = lambda x: float(np.dot(w,x))
    e,G,z = optimum(n, list(zip(I.tolist(),J.tolist(),w)))
    x = -G[I,J]
    s = -(W*G).sum(axis=1)/d
    gap,T,Y,S = vector_solution(W)
    y = Y/d
    u = y/(1+y)
    tier = 1+2*matching(W)
    t = np.clip(T[I,J],-1,1)
    F = np.pi/4*t*hyp2f1(.5,.5,2,t*t)
    prod = 1+dot(F)
    K = np.minimum(L,A-B*u)
    r = dot(t)
    p = dot(x)
    a_i = 2*w/(Y[I]+d[I])
    a_j = 2*w/(Y[J]+d[J])
    sla = np.diag(W@G@W)+(W**2*z).sum(axis=1)-2*(d*s)**2
    checks = [
        1.e-9-abs(e-(1+2*p)), np.linalg.eigvalsh(G)[0], r-p,
        (z[I,J]-2*x+1).min(), tier-dot(2*x+np.maximum(0,z[I,J])),
        sla.min(), 2*(r-p)-np.sum(np.diag(S@G@S)/(Y+d)),
        (1+(1+t)*a_i*a_j/2-a_i-a_j).min(),
        (4*c+4*(1-c)*(1+F-alpha*(1+t))-K[I]*a_i-K[J]*a_j).min(),
        (1-c)*prod+c*tier-rho*e]
    if gap>1.e-5 or min(checks)<-1.e-5 or not np.isfinite(checks).all():
        raise ValueError((gap,checks,W))
    return max(prod,tier)/e,(1-c)*prod/e+c*tier/e,gap

def graphs():
    for n in range(2,9):
        for name,edges in [
            ("clique",[(i,j) for i in range(n) for j in range(i)]),
            ("star",[(0,j) for j in range(1,n)]),
            ("cycle",[(i,(i+1)%n) for i in range(n)]),
            ("complete bipartite",[(i,j) for i in range(n//2) for j in range(n//2,n)])]:
            W = np.zeros((n,n))
            for i,j in edges:
                W[i,j] = W[j,i] = 1
            yield f"{name} {n}", W
        for trial in range(10):
            W = np.zeros((n,n))
            for i in range(1,n):
                W[i,rng.integers(i)] = rng.integers(1,21)
            for i in range(1,n):
                for j in range(i):
                    if rng.random()<.38:
                        W[i,j] = rng.integers(1,21)
            yield f"random n={n} instance={trial}", W+W.T

if __name__=="__main__":
    results = [(name,*check(W)) for name,W in graphs()]
    print(f"PASS {len(results)} graphs")
    for col,name in [(1,'better candidate'),(2,'fixed mixture')]:
        row = min(results,key=lambda r:r[col])
        print(f"lowest {name} ratio {row[col]:.9f} on {row[0]}")
    print(f"maximum numerical SDP gap {max(r[3] for r in results):.2e}")
