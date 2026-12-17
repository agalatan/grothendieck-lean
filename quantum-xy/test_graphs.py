#!/usr/bin/env python3
"""Numerical stress tests for the XY proof. Requires NumPy and SciPy.
These tests use direct diagonalization and small-graph dynamic programming.
They are separate from the exact rational certificates in refinement.py and verify.py.
"""
from functools import lru_cache
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import minimize
from scipy.special import hyp2f1
from verify import alpha, c, A, boost, loss, small_boost, small_loss, rho, L, abs_scale

alpha, c, A, rho, L, abs_scale = map(float, (alpha, c, A, rho, L, abs_scale))
loss, boost, small_loss, small_boost = map(float, (loss, boost, small_loss, small_boost))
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
    # Reconstruct the eligibility rule and the probability of winning.
    q, qp = w/d[I], w/d[J]
    def line(r):
        return 1+r*(2*t-r)/3+4/45*r**3*(4*t-3*r)+64/1575*r**5*(6*t-5*r)
    floor = abs_scale*np.maximum(1, np.maximum(line(-.6), line(.6)))
    def net(attenuation, gain):
        def charge(x):
            return alpha*(1+x)-1+attenuation*(1-x)/4
        reward = gain*floor+2*attenuation*charge(t)
        return reward-attenuation*(charge(y[I])/q+charge(y[J])/qp)
    large, small = net(loss, boost), net(small_loss, small_boost)
    potential = np.maximum(large, small)
    # Match the tie rule in Matching.chooseSmall.
    attenuation = np.where(small > large, small_loss, loss)
    gain = np.where(small > large, small_boost, boost)
    race = w/(d[I]+d[J]-w)
    prob = race*(potential>0)
    def incident(values):
        return np.bincount(np.r_[I,J],weights=np.tile(values,2),minlength=n)
    covered = incident(prob)
    expected_loss = incident(prob*attenuation)
    extra = prob*potential
    excess = 1+F-alpha*(1+t)
    enhanced = prod+dot(extra-2*loss*excess)
    # Exact joint winning probabilities by conditioning on which of two
    # disjoint clocks rings first in the union of their neighborhoods.
    rates = d[I]+d[J]-w
    joint_loss = np.zeros_like(w)
    active = [np.where(((I==i)|(J==i)) & (prob>0))[0] for i in range(n)]
    for k,(i,j) in enumerate(zip(I,J)):
        for f in active[i]:
            for h in active[j]:
                a,b = (I[f],J[f]),(I[h],J[h])
                if set(a)&set(b):
                    continue
                common = sum(W[u,v] for u in a for v in b)
                joint = w[f]*w[h]*(1/rates[f]+1/rates[h])/(rates[f]+rates[h]-common)
                joint_loss[k] += attenuation[f]*attenuation[h]*joint
    exterior = expected_loss[I]+expected_loss[J]-2*prob*attenuation
    # Use just the first four positive terms of the absolute cosine series.
    absolute = (2/np.pi)*(1+t*t/3+4/45*t**4+64/1575*t**6)
    paired_lb = prod+dot(gain*prob*absolute-(exterior-joint_loss)*F)
    # Reconstruct the algorithm's deterministic maximum-profit matching.
    scores = np.zeros_like(W)
    scores[I,J] = w*potential
    profit, pairs = matching(scores)
    chosen = np.zeros_like(W)
    for i,j in pairs:
        chosen[i,j] = 1
    selected = chosen[I,J]
    local = incident(selected*attenuation)
    polarization = (1-local[I]+selected*attenuation)*(1-local[J]+selected*attenuation)
    fixed_lb = 1+dot(polarization*F+selected*gain*absolute)
    r = dot(t)
    p = dot(x)
    a_i = 2*w/(Y[I]+d[I])
    a_j = 2*w/(Y[J]+d[J])
    sla = np.diag(W@G@W)+(W**2*z).sum(axis=1)-2*(d*s)**2
    u = y/(1+y)
    cross = a_j*u[I]+a_i*u[J]
    base = (1-c)*alpha-rho*(1-u)-L*u*(1-u)
    price = np.maximum(0,(2*c-2*rho+L*(1-2*u))**2/(4*base)-L)
    checks = [
        A-price.max(), (cross-a_i*a_j).min(),
        ((a_i+a_j)/2-(1-t)/2*a_i*a_j-cross).min(),
        1.e-9-abs(e-(1+2*p)), np.linalg.eigvalsh(G)[0], r-p,
        (z[I,J]-2*x+1).min(), tier-dot(2*x+np.maximum(0,z[I,J])),
        sla.min(), 2*(r-p)-np.sum(np.diag(S@G@S)/(Y+d)),
        (1+(1+t)*a_i*a_j/2-a_i-a_j).min(),
        (4*c+4*(1-c)*((1-2*loss)*excess+extra)-a_i*price[I]-a_j*price[J]).min(),
        (1-covered).min(), (loss*exterior-2*joint_loss).min(), paired_lb-enhanced,
        profit-dot(extra), fixed_lb-(prod+profit-2*loss*dot(excess)),
        (1-c)*enhanced+c*tier-rho*e]
    if gap>1.e-5 or min(checks)<-1.e-5 or not np.isfinite(checks).all():
        raise ValueError((gap,checks,W))
    used_small = int(np.sum(selected*(small > large)))
    return (max(fixed_lb,tier)/e, ((1-c)*fixed_lb+c*tier)/e, gap, fixed_lb-prod,
            0 < used_small < len(pairs))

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
    mixed = sum(r[5] for r in results)
    if not mixed:
        raise ValueError("No graph exercised both pair profiles in one matching")
    print(f"PASS {len(results)} graphs ({mixed} with mixed profiles)")
    for col,name in [(1,'better candidate'),(2,'fixed mixture')]:
        row = min(results,key=lambda r:r[col])
        print(f"lowest {name} ratio {row[col]:.9f} on {row[0]}")
    print(f"positive fixed-matching lower bounds over the planar candidate on {sum(r[4]>1.e-8 for r in results)} graphs")
    print(f"maximum numerical SDP gap {max(r[3] for r in results):.2e}")
