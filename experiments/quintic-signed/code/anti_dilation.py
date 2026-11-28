"""Direct scaling of registered anti-Stein polynomials on normalized circular cubics."""
from fractions import Fraction as Q
from pathlib import Path
from functools import cache
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import continuous_plain as direct
p=direct.p;a=direct.a
@cache
def anti_raw(i,j,s,e):
 n=p.bank(i,False)['bank'][j]
 k=(s/Q(n['sigma']))**2
 p.checked(s>0 and k>0 and min(n['l3s'],n['l3a'],n['l3b'],n['mu5'])>=0,'bad scaled source')
 l0,l1,l2=(Q(n[x],2**62) for x in ('lam0','lam1','lam2'))
 _,coord,m=p.summary(i,None,None,('base',{'kind':'anti','idx':j}),e)
 drift=Q(n['mu1']+n['mu2']+9*n['mu3']+4*n['mu4'],2**50)
 offset=l0+k*l1+k*k*l2*(2+e)+m*k**3*(6+9*e)+(k-1)**2*drift
 return offset,(*(k*k*t for t in coord),m*k**3*p.sparse.sqrt_upper(e))
def price(shape,s,w,j8,j9,bs):
 vals=[]
 for e in shape:
    c,d=anti_raw(8,j8,s,e);b,z=anti_raw(9,j9,s,e)
    co=(1-w)*c+w*b;obj=tuple((1-w)*x+w*y for x,y in zip(d,z))
    old=a.costs(shape,s,w,e)[0]
    vals.append(old-co-(e*min(a.dual(obj,b) for b in bs) if e else 0))
 return min(vals)
def fit(shape,s,w,bs):
 import numpy as np
 f=lambda t:np.array(t,float)
 keys=[[i for i,v in enumerate(p.bank(j,False)['bank']) if Q('.9')*s<=Q(v['sigma'])<=Q('1.1')*s] for j in (8,9)]
 M=f([a.basis(b)[0] for b in bs]);hi=f([a.basis(b)[1] for b in bs]);lo=f([a.basis(b)[2] for b in bs])
 vals=[]
 for e in shape:
    ar=[[anti_raw(j,i,s,e) for i in ids] for j,ids in zip((8,9),keys)]
    c,d=zip(*ar[0]);b,z=zip(*ar[1]);w0=float(1-w);w1=float(w)
    C=w0*f(c)[:,None]+w1*f(b)[None,:];O=w0*f(d)[:,None,:]+w1*f(z)[None,:,:]
    coeff=np.einsum('bki,nmi->nmbk',M,O)
    vals.append(C+float(e)*(np.maximum(coeff,0)*hi+np.minimum(coeff,0)*lo).sum(axis=-1).min(axis=-1))
 idx=np.unravel_index(np.argmin(np.maximum(*vals)),vals[0].shape)
 return [k[i] for k,i in zip(keys,idx)]
if __name__=='__main__':
 bs=a.load_bases()
 for sh,s,w in [((Q('.12'),Q('.18')),Q('.23399854838876663'),Q('.4161')),((Q('.75'),Q('1.2')),Q('.2183980410950941'),Q('.61863836'))]:
    ids=fit(sh,s,w,bs)
    print('actual shape',sh,'active anti nodes',ids,'discount per 10^12',int(price(sh,s,w,*ids,bs)*10**12),flush=True)
