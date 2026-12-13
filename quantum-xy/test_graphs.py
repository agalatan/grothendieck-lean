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
from verify import alpha, c, A, boost, loss, rho
from refinement import g, L, A as refined_cap

alpha, c, A, boost, loss, rho = map(float, (alpha, c, A, boost, loss, rho))
g, L, refined_cap = map(float, (g, L, refined_cap))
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
    tier = 1+2*matching(W)
    t = np.clip(T[I,J],-1,1)
    F = np.pi/4*t*hyp2f1(.5,.5,2,t*t)
    prod = 1+dot(F)
    # Reconstruct the eligibility rule and the probability of winning.
    q, qp = w/d[I], w/d[J]
    def charge(x):
        return alpha*(1+x)-1+loss*(1-x)/4
    floor = (7/11)*(1+np.maximum(0,.62*(2*np.abs(t)-.62)/3))
    reward = boost*floor + 2*loss*charge(t)
    potential = reward - loss*(charge(y[I])/q+charge(y[J])/qp)
    race = w/(d[I]+d[J]-w)
    prob = race*(potential>0)
    covered = np.bincount(np.r_[I,J],weights=np.tile(prob,2),minlength=n)
    extra = prob*potential
    excess = 1+F-alpha*(1+t)
    enhanced = prod+dot(extra-2*loss*excess)
    # Exact joint winning probabilities by conditioning on which of two
    # disjoint clocks rings first in the union of their neighborhoods.
    rates = d[I]+d[J]-w
    joint = np.zeros_like(w)
    active = [np.where(((I==i)|(J==i)) & (prob>0))[0] for i in range(n)]
    for k,(i,j) in enumerate(zip(I,J)):
        for f in active[i]:
            for h in active[j]:
                a,b = (I[f],J[f]),(I[h],J[h])
                if set(a)&set(b):
                    continue
                common = sum(W[u,v] for u in a for v in b)
                joint[k] += w[f]*w[h]*(1/rates[f]+1/rates[h])/(rates[f]+rates[h]-common)
    exterior = covered[I]+covered[J]-2*prob
    # Use just the first two positive terms of the absolute cosine series.
    paired_lb = prod+dot(boost*prob*(2/np.pi)*(1+t*t/3)
                         - (loss*exterior-loss**2*joint)*F)
    r = dot(t)
    p = dot(x)
    a_i = 2*w/(Y[I]+d[I])
    a_j = 2*w/(Y[J]+d[J])
    sla = np.diag(W@G@W)+(W**2*z).sum(axis=1)-2*(d*s)**2
    u = y/(1+y)
    price = np.maximum(0,(rho-2*c+2*rho*u)**2/(4*((1-c)*alpha-rho+rho*u*u))-rho)
    cross = a_j*u[I]+a_i*u[J]
    base = (1-c)*alpha-g*(1-u)-L*u*(1-u)
    K = np.maximum(0,(2*c-2*g+L*(1-2*u))**2/(4*base)-L)
    checks = [
        A-price.max(), (cross-a_i*a_j).min(),
        ((a_i+a_j)/2-(1-t)/2*a_i*a_j-cross).min(),
        1.e-9-abs(e-(1+2*p)), np.linalg.eigvalsh(G)[0], r-p,
        (z[I,J]-2*x+1).min(), tier-dot(2*x+np.maximum(0,z[I,J])),
        sla.min(), 2*(r-p)-np.sum(np.diag(S@G@S)/(Y+d)),
        (1+(1+t)*a_i*a_j/2-a_i-a_j).min(),
        (4*c+4*(1-c)*((1-2*loss)*excess+extra)-a_i*price[I]-a_j*price[J]).min(),
        (1-covered).min(), (exterior-2*joint).min(), paired_lb-enhanced,
        (1-c)*enhanced+c*tier-rho*e, refined_cap-K.max(),
        (4*c+4*(1-c)*((1-2*loss)*excess+extra)-a_i*K[I]-a_j*K[J]).min(),
        (1-c)*enhanced+c*tier-g*e]
    # Covariance candidate. Test both orientations against the eigenvector,
    # then compare a maximum score matching with the two witness marginals.
    gamma, c1, L1, cap, mix = .73081, .15, .78, .127, .31
    P1 = (1-c1)*alpha*(1+y)**2-gamma*(1+y)-L1*y
    B1 = (2*gamma-2*c1)*(1+y)-L1*(1-y)
    K1 = np.maximum(.25,B1**2/(4*P1)-L1)
    center = B1/(2*(L1+K1))
    zz = z[I,J]
    spectral = np.maximum(0,(2*x+zz-1)/2)
    kappa = np.full_like(t,.63661)
    h = .63661
    for j in range(7):
        inc = h/((2*j+1)*(2*j+3))
        kappa += inc*t**(2*j+2)
        h += inc
    def tilt(t):
        return alpha*(1+t)-1+cap*(1-t)/4
    cost = tilt(y[I])/q+tilt(y[J])/qp-2*tilt(t)
    k = np.arange(261)[:,None]/1000
    score = np.max((2*k*kappa-2*k**2*cost)/(1+k**2),axis=0)
    weights = np.zeros_like(W)
    weights[I,J] = weights[J,I] = w*score
    best = matching(weights)
    adjusted = prod-2*cap*dot(excess)+best
    witness = ((1-mix)*race+mix*spectral)*score
    debt = (a_i*K1[I]+a_j*K1[J])*zz
    for i,probability in [(I,q),(J,qp)]:
        debt -= 4*K1[i]/(1+y[i])*(center[i]*zz-probability*x)**2
    checks.extend([
        (2*sla[I]/d[I]**2*(1-zz**2)-4*(s[I]*zz-q*x)**2).min(),
        (2*sla[J]/d[J]**2*(1-zz**2)-4*(s[J]*zz-qp*x)**2).min(),
        (np.maximum(0,zz)-spectral).min(), best-dot(spectral*score),
        best-dot(race*score), L1-K1.max(), P1.min(),
        (4*c1*np.maximum(0,zz)+4*(1-c1)*((1-2*cap)*excess+witness)-debt).min(),
        (1-c1)*adjusted+c1*tier-gamma*e,
    ])
    if gap>1.e-5 or min(checks)<-1.e-5 or not np.isfinite(checks).all():
        raise ValueError((gap,checks,W))
    return max(enhanced,tier)/e,((1-c)*enhanced+c*tier)/e,gap,paired_lb-prod,((1-c1)*adjusted+c1*tier)/e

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
    for col,name in [(1,'better candidate'),(2,'fixed mixture'),(5,'covariance candidate')]:
        row = min(results,key=lambda r:r[col])
        print(f"lowest {name} ratio {row[col]:.9f} on {row[0]}")
    print(f"positive pairing lower bounds over the planar candidate on {sum(r[4]>1.e-8 for r in results)} graphs")
    print(f"maximum numerical SDP gap {max(r[3] for r in results):.2e}")
