"""Pfaffian slice and residue proof data for any rank >=2, without PDE stepping."""
from functools import lru_cache
from math import factorial as fac
from fractions import Fraction as Q
from fields import ROOT, S, x, t, E, json


def skew(orders):
    """After triangular reduction of the earlier heat seeds on y=0."""
    m = len(orders)
    n = orders[-1]
    last = {n-3*i:fac(n)//(fac(i)*fac(n-3*i))*t**i for i in range(n//3+1)}
    W = S.zeros(m+m%2)
    for i,a in enumerate(orders[:-1]):
        for j,b in enumerate(orders[:m-1]):
            if i<j:
                W[i,j] = S.Rational(a-b,a+b)*x**(a+b)
        W[i,m-1] = sum(S.Rational(a-b,a+b)*c*x**(a+b) for b,c in last.items())
        if n%3==2:
            # 2 integral of p_i'(0,s-t)*p_last''(0,s) from 0 to t
            N = i+n//3+1
            W[i,m-1] += 2*(-1)**i*S.Rational(fac(a)*fac(n),fac(N))*t**N
        if m%2:
            W[i,m]=x**a
    if m%2:
        W[m-1,m]=sum(c*x**b for b,c in last.items())
    return W-W.T


def pf(A):
    @lru_cache(None)
    def go(indices):
        if not indices:
            return S.Integer(1)
        return E(sum((-1)**(k+1)*A[indices[0],indices[k]]*
                     go(indices[1:k]+indices[k+1:]) for k in range(1,len(indices))))
    return go(tuple(range(A.rows)))


def square_data(l):
    if l<2:
        raise ValueError(l)
    r,j,m,u = 6*l-7,2*l-2,3*l-2,3*l-4
    size = l*(3*l-1)//2
    orders = [3*i+1 for i in range(l-1)]
    P,A,B = [S.Poly(pf(skew(orders+[m+i])),x,t) for i in (0,1,2)]
    if P.as_expr()!=P.nth(size,0)*x**size or not P.nth(size,0):
        raise ArithmeticError("initial")
    if any(e+3*f!=size+1 or f>j for e,f in A.monoms()):
        raise ArithmeticError("first edge")
    if any(e+3*f!=size+2 or f>l for e,f in B.monoms()):
        raise ArithmeticError("second perturbation")
    b0,b1,b2,b3 = A.nth(size-r,j),A.nth(size+1,0),A.nth(size-2,1),B.nth(size-m,l)
    if not b0*b1*b2*b3:
        raise ArithmeticError("missing coefficient")
    # Leading eta powers give all nonzero classes. The integer class
    # uses the penultimate coefficient of the square.
    starts = {0:r}
    for i in range(r):
        arg = Q(1+i*(r-m),r)
        if arg.denominator!=1:
            starts[(j+u*i)%r]=j+u*i
    if len(starts)!=r or j+2*j-1!=r:
        raise ArithmeticError("coverage")
    return dict(rank=l,orders=orders+[m],tau_order=2*size,orbit=r,
                coefficients=[str(c) for c in (b0,b1,b2,b3)],
                witnessed_indices=[starts[i] for i in range(r)])


if __name__=="__main__":
    rows = [square_data(l) for l in range(2,9)]
    (ROOT/"squares.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf8")
    print([(s["rank"],s["orbit"]) for s in rows])
