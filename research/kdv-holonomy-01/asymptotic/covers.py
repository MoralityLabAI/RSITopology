"""Exact Laurent calculations on the exceptional axis of COVERS.md.

Sparse polynomials in x,t with rational coefficients. The Schur complements
use the terminal-time monomial basis and include the primitive constants.
"""
from collections import defaultdict
from fractions import Fraction as Q
from functools import cache
from math import factorial as fac
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parent


class Poly(dict):
    def __add__(self, p):
        s = defaultdict(Q, self)
        for pair,v in p.items():
            s[pair] += v
        return Poly((k,v) for k,v in s.items() if v)

    def __sub__(self, p):
        return self+p*(-1)

    def __mul__(self, p):
        if isinstance(p, (int,Q)):
            return Poly({k:v*p for k,v in self.items()} if p else {})
        s = defaultdict(Q)
        for (i,j),u in self.items():
            for (k,l),v in p.items():
                s[i+k,j+l] += u*v
        return Poly((k,v) for k,v in s.items() if v)

    def dx(self):
        return Poly({(i-1,j):v*i for (i,j),v in self.items() if i})

    def shift(self,k,l=0):
        return Poly({(i+k,j+l):v for (i,j),v in self.items()})

    def order(self, origin=False):
        return min(i for i,j in self if not origin or j==0)

    def at_zero(self):
        return Poly({(i,j):v for (i,j),v in self.items() if not j})

    def weight(self,j,r):
        return min(a*j+b*r for a,b in self)


@cache
def heat(n):
    return Poly({(n-3*k,k):Q(fac(n),fac(n-3*k)*fac(k)) for k in range(n//3+1)})


@cache
def primitive(i,j):
    # Omega(H_i', H_j) at y=0. Include integration in t at x=y=0.
    ret = Poly({(a+1,b):2*v/(a+1) for (a,b),v in (heat(i).dx()*heat(j)).items()})
    if (i+j)%3==0:
        k = (i+j)//3
        di = (i-1)%3+1
        ret[0,k] = Q((-1)**(di+1)*2*fac(i)*fac(j),
                     k*fac((i-di)//3)*fac((j-3+di)//3))
    return ret


def total(xs):
    return sum(xs,Poly())


def inverse(matrix):
    n = len(matrix)
    mat = [list(row)+[Q(i==j) for j in range(n)] for i,row in enumerate(matrix)]
    for i in range(n):
        # All leading Cauchy minors are nonzero.
        mat[i] = [u/mat[i][i] for u in mat[i]]
        for j in range(n):
            if i!=j:
                mat[j] = [v-mat[j][i]*u for v,u in zip(mat[j],mat[i])]
    return [row[n:] for row in mat]


class Core:
    def __init__(self,l):
        if l<3:
            raise ValueError("rank below three")
        self.indices = list(range(1,3*l-4,3))
        self.A = self.indices[-1]
        self.M = self.A+3
        self.r = self.A+self.M
        self.j = 2*l-2
        self.inv = inverse([[Q(2*a,a+b) for b in self.indices] for a in self.indices])
        self._cols = {}

    def col(self,n):
        if n not in self._cols:
            rows = []
            for i,a in enumerate(self.indices):
                c = Poly({(b,k):Q(2*a,a+b)*v for (b,k),v in heat(n).items()})
                if n%3==2:
                    power = i+n//3+1
                    c[-a,power] = Q(2*(-1)**i*fac(a)*fac(n),fac(power))
                rows.append(c)
            self._cols[n] = [total(x*v for x,v in zip(rows,row)) for row in self.inv]
        return self._cols[n]

    def P(self,s):
        return total((heat(n)-total(self.col(n)))*v for n,v in s.items())

    def L(self,s,b):
        # Row Omega(s',v) = 2*s*v - Omega(u,s)^T at y=0.
        rhs = [total(self.col(n)[i]*v for n,v in b.items()) for i in range(len(self.indices))]
        prod = total(primitive(n,m)*(v*u) for n,v in s.items() for m,u in b.items())
        row = []
        for i,a in enumerate(self.indices):
            def term(n):
                v = Poly({(j,k):Q(2*j,a+j)*z for (j,k),z in heat(n).items() if j})
                if n%3==2:
                    power = i+n//3+1
                    v[-a,power] = Q(-2*(-1)**i*fac(a)*fac(n),fac(power))
                return v
            row.append(total(term(n)*u for n,u in s.items()))
        ans = prod-total(x*y for x,y in zip(row,rhs))
        assert ans.dx()==self.P(s).dx()*self.P(b)*2
        return ans

    def seeds(self,eta):
        m = self.M
        c = -self.P({m:1})[m,0]/self.P({m+1:1})[-self.A,self.j]
        return {m:1,m+1:c,m+2:eta}


def starts(P,j,r):
    # P(z^j X,z^r) at the simple X=1 root. Clear the negative powers.
    wt,lo = P.weight(j,r),P.order()
    coeff = [(a-lo,a*j+b*r-wt,v) for (a,b),v in P.items()]
    deriv = sum(a*v for a,b,v in coeff if not b)
    assert not sum(v for _,b,v in coeff if not b) and deriv
    # Store ordinary coefficients of X^a. Convolution with X uses
    # the previous power's current coefficient and earlier rows.
    powers = [[Q(1)] for _ in range(max(a for a,_,_ in coeff)+1)]
    live = {j%r:j}
    for k in range(1,5*r+1):
        powers[0].append(Q(0))
        powers[1].append(Q(0))
        for a in range(2,len(powers)):
            powers[a].append(sum(powers[1][h]*powers[a-1][k-h] for h in range(k)))
        v = -sum(u*powers[a][k-b] for a,b,u in coeff if b<=k)/deriv
        for a in range(1,len(powers)):
            powers[a][k] += a*v
        if v:
            live.setdefault((k+j)%r,k+j)
        if len(live)==r:
            return [live[i] for i in range(r)]
    raise ValueError("missing residue")


def squarefree_product(p,q,time,prime=1000003):
    # Exact good reduction certificate for a product off x=0.
    def trim(a):
        while a and not a[-1]:
            a.pop()
        return a
    def vector(poly):
        if time==0:
            poly = poly.at_zero()
        bottom = poly.order()
        v = [0]*(max(i for i,j in poly)-bottom+1)
        for (i,j),a in poly.items():
            val = a.numerator*pow(a.denominator,-1,prime)*pow(time,j,prime)
            v[i-bottom] = (v[i-bottom]+val)%prime
        assert v[0] and v[-1]
        return v
    u,v = vector(p),vector(q)
    a = [0]*(len(u)+len(v)-1)
    for i,c in enumerate(u):
        for j,k in enumerate(v):
            a[i+j] = (a[i+j]+c*k)%prime
    b = trim([i*x%prime for i,x in enumerate(a)][1:])
    while b:
        inv = pow(b[-1],-1,prime)
        while len(a)>=len(b):
            z = inv*a[-1]%prime
            off = len(a)-len(b)
            for j,k in enumerate(b):
                a[off+j] = (a[off+j]-z*k)%prime
            trim(a)
        a,b = b,a
    return len(a)==1


def record(l,n,K):
    core = Core(l)
    A,M,j,r = core.A,core.M,core.j,core.r
    assert n>=M+3 and K>=3
    p = core.seeds(1)
    P = core.P(p)
    assert core.L(p,p)==P*P
    modes = starts(P,j,r)
    w = {n:1,n+1:2,n+2:3,n+3:5}
    wp = core.P(w).dx()
    G0 = wp*P*P-P.dx()*core.L(w,p)
    assert squarefree_product(P,G0,1)
    z = {M+3*K:1}
    err = core.L(p,z)
    F = P*P+err
    G = wp*F-P.dx()*(core.L(w,p)+core.L(w,z))
    assert squarefree_product(F,G,0)
    assert squarefree_product(F,G,1)
    orders = [[F.order(),G.order()],[F.order(True),G.order(True)]]
    assert orders==[[-2*A,-3*A+2],[2*M,2*M+n-1]]
    d = sum(orders[1])-sum(orders[0])
    assert d==4*r+n+A-3
    power = err.weight(j,r)
    assert K*r<=power<=K*r+2*M*j
    assert sum(u for (i,b),u in err.items() if i*j+b*r==power)
    return dict(rank=l,n=n,K=K,d=d,orbit=r,orders=orders,first_indices=modes,
                perturbation_order=str(Q(power,r)),square_identity=True,
                squarefree_mod=1000003)


def component(l, K):
    """Use the last component of the binary wave column."""
    core = Core(l)
    A,M,j,r = core.A,core.M,core.j,core.r
    assert K>=3
    p = core.seeds(1)
    P = core.P(p)
    G = P.dx()
    err = core.L(p,{M+3*K:1})
    F = P*P+err
    assert squarefree_product(P,G,0)
    assert squarefree_product(P,G,1)
    assert squarefree_product(F,G,0)
    assert squarefree_product(F,G,1)
    orders = [[F.order(),G.order()],[F.order(True),G.order(True)]]
    assert orders==[[-2*A,-A-1],[2*M,M-1]]
    d = sum(orders[1])-sum(orders[0])
    assert d==3*r
    assert G.weight(j,r)==(M-1)*j
    assert sum(v for (a,b),v in G.items() if a*j+b*r==(M-1)*j)
    return dict(rank=l,K=K,d=d,orbit=r,orders=orders,first_indices=starts(P,j,r),
                squarefree_mod=1000003)


if __name__=="__main__":
    rows = [record(*key) for key in [(3,10,23),(3,11,47),(3,12,97),(4,13,61),(5,16,73)]]
    (ROOT/"covers.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf8")
    print([(row["d"],row["orbit"]) for row in rows])
    rows = [component(l,K) for l,K in [(3,23),(4,41),(5,65),(6,83)]]
    (ROOT/"components.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf8")
    print([(row["d"],row["orbit"]) for row in rows])
