#!/usr/bin/env python3
"""Numerical stress tests for the XY proof. Requires NumPy and SciPy.
These tests use direct diagonalization and small-graph dynamic programming.
They approximate the SDP and continuous angular moments on positive-degree
graphs. The finite sampler's error budget is checked separately in verify.py.
"""
from functools import lru_cache
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import minimize
from scipy.special import hyp2f1
from verify import Refined as R, alpha, abs_scale

alpha, abs_scale = float(alpha), float(abs_scale)
c, L, gamma, target = map(float, (R.c, R.L, R.gamma, R.target))
delta, theta, rho, prob = map(float, (R.delta, R.theta, R.rho, R.prob))
loss, boost = np.array(R.loss, dtype=float), np.array(R.boost, dtype=float)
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
            return 0., ()
        i, rest = vertices[0], vertices[1:]
        best, edges = m(rest)
        for k, j in enumerate(rest):
            if W[i,j] > 0:
                value, pairs = m(rest[:k]+rest[k+1:])
                if W[i,j]+value > best:
                    best, edges = W[i,j]+value, ((i,j),)+pairs
        return best, edges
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
    tier = 1+2*matching(W)[0]
    t = np.clip(T[I,J],-1,1)
    F = np.pi/4*t*hyp2f1(.5,.5,2,t*t)
    prod = 1+dot(F)
    # Compute bids in ascending order. argmax selects the first maximizer.
    q, qp = w/d[I], w/d[J]
    def cost(u):
        return alpha*(1+u)-1+delta*(1-u)/4
    poly = 1+t*t/3+4/45*t**4+64/1575*t**6
    fee = cost(y[I])/q + cost(y[J])/qp - 2*cost(t)
    bids = boost[:,None]*(abs_scale*poly) - loss[:,None]*fee
    k = bids.argmax(axis=0)
    potential = bids[k, np.arange(len(w))]
    attenuation, gain = loss[k], boost[k]
    scores = np.zeros_like(W)
    scores[I,J] = w*potential
    profit, pairs = matching(scores)
    chosen = np.zeros_like(W)
    for i,j in pairs:
        chosen[i,j] = 1
    selected = chosen[I,J]
    local = np.bincount(np.r_[I,J],weights=np.tile(selected*attenuation,2),minlength=n)
    polarization = (1-local[I]+selected*attenuation)*(1-local[J]+selected*attenuation)
    # First four positive terms of the absolute cosine series.
    absolute = (2/np.pi)*poly
    fixed_lb = 1+dot(polarization*F+selected*gain*absolute)
    r, p = dot(t), dot(x)
    excess = 1+F-alpha*(1+t)
    baseline = alpha*(1+r)+theta*dot(excess)

    # The clock and reweighted singlet estimates apply to the same profit.
    zz = z[I,J]
    race = w/(d[I]+d[J]-w)
    singlet = np.maximum(0,(2*x+zz-1)/2)
    clock_lb, singlet_lb = dot(potential*race), dot(potential*singlet)
    enhanced = baseline+(1-rho)*clock_lb+rho*singlet_lb

    # Check the covariance estimate and edge balance on the actual top state.
    gram = np.diag(W@G@W)/d**2
    variance = 2*gram+2*(W**2*z).sum(axis=1)/d**2-4*s**2
    P = (1-c)*alpha*(1+y)**2-gamma*(1+y)-L*y
    B = (2*gamma-2*c)*(1+y)-L*(1-y)
    K = np.maximum(.25,B**2/(4*P)-L)
    center = B/(2*(L+K))
    def covariance(i,u):
        return (1-zz**2)*variance[i]-4*(s[i]*zz-u*x)**2
    def balance(i,u):
        return K[i]/(1+y[i])*(2*u*zz-4*(center[i]*zz-u*x)**2)
    debt = balance(I,q)+balance(J,qp)
    paid = 4*c*np.maximum(zz,0)+4*(1-c)*(theta*excess+
        potential*((1-rho)*race+rho*singlet))

    # The dyadic coin has a 24-bit cutoff. Include the two moment tolerances.
    ideal = (1-c)*fixed_lb+c*tier
    finite = (1-prob)*(fixed_lb-2.e-7)+prob*tier
    checks = {
        "energy": 1.e-9-abs(e-(1+2*p)),
        "Gram matrix": np.linalg.eigvalsh(G)[0],
        "local Gram": (gram-s*s).min(),
        "dual range": min(y.min(),1-y.max()),
        "SDP comparison": r-p,
        "Bell bound": (zz-2*x+1).min(),
        "singlet matching": tier-dot(2*x+np.maximum(0,zz)),
        "variance": variance.min(),
        "Schur": 2*(r-p)-np.sum(np.diag(S@G@S)/(Y+d)),
        "dual minor": (y[I]*y[J]-q*qp).min(),
        "first endpoint": (1-y[I]**2-2*q*(1-y[I]*t)).min(),
        "second endpoint": (1-y[J]**2-2*qp*(1-y[J]*t)).min(),
        "vertex cap": L-K.max(),
        "first covariance": covariance(I,q).min(),
        "second covariance": covariance(J,qp).min(),
        "edge balance": (paid-debt).min(),
        "loss cap": delta-local.max(),
        "zero bid": potential.min(),
        "clock profit": profit-clock_lb,
        "singlet profit": profit-singlet_lb,
        "fixed matching": fixed_lb-baseline-profit,
        "ideal comparison": (1-c)*enhanced+c*tier-gamma*e,
        "dyadic comparison": finite-target*e,
    }
    failed = {key:val for key,val in checks.items() if not np.isfinite(val) or val < -1.e-5}
    if not np.isfinite(gap) or gap>1.e-5 or failed:
        raise ValueError((gap,failed,W))
    strengths = set(k[selected>0])
    return max(fixed_lb,tier)/e, ideal/e, finite/e, gap, fixed_lb-prod, strengths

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
    mixed = sum(len(r[6])>1 for r in results)
    if not mixed:
        raise ValueError("No matching used distinct strengths")
    strengths = set().union(*(r[6] for r in results))
    print(f"PASS {len(results)} graphs ({mixed} mixed matchings, {len(strengths)} strengths)")
    for col,name in [(1,'better candidate'),(2,'ideal mixture'),(3,'dyadic mixture')]:
        row = min(results,key=lambda r:r[col])
        print(f"lowest {name} ratio {row[col]:.9f} on {row[0]}")
    print(f"positive fixed-matching gains over the planar candidate on {sum(r[5]>1.e-8 for r in results)} graphs")
    print(f"maximum numerical SDP gap {max(r[4] for r in results):.2e}")
