"""Three-variable polynomial check of both new waves before any cancellation."""
from functools import cache
from math import factorial

from sympy.polys.rings import ring
from sympy.polys.domains import QQ


R, x, y, t = ring("x,y,t", QQ)


@cache
def H(n, sign=1):
    # e^(y D^2 + t D^3) x^n and the adjoint by direct coefficients.
    return R.from_dict({
        (i,j,k):sign**j*factorial(n)//(factorial(i)*factorial(j)*factorial(k))
        for k in range(n//3+1) for j in range((n-3*k)//2+1)
        for i in (n-3*k-2*j,)
    })


def primitive(a, b):
    # A primitive with zero constant reconstructed from its three gradients.
    ax,bx = a.diff(x),b.diff(x)
    gradient = (2*a*b,2*(ax*b-a*bx),2*(ax.diff(x)*b-ax*bx+a*bx.diff(x)))
    coeff = {}
    for m,part in enumerate(gradient):
        for power,c in part.items():
            exp = list(power)
            exp[m]+=1
            coeff[tuple(exp)] = c/exp[m]
    p = R.from_dict(coeff)
    assert tuple(p.diff(z) for z in (x,y,t))==gradient
    return p


def det(A):
    if len(A)==1:
        return A[0][0]
    return sum((-1)**i*b*det([row[:i]+row[i+1:] for row in A[1:]])
               for i,b in enumerate(A[0]))


def test_bordered_kp():
    # l=3, K=3, c=eta=delta=1. K tests the PDE, not the late split limit.
    def rows(sign):
        return [H(1,sign),H(4,sign),sum(H(n,sign) for n in (7,8,9))]
    u = [p.diff(x) for p in rows(1)]
    v = rows(-1)
    v[-1] += H(16,-1)
    w = H(10).diff(x)
    B = [[primitive(a,b) for b in v]+[a] for a in u+[w]]
    f = det([row[:-1] for row in B[:-1]])
    component = det([row[:2]+row[3:] for row in B[:-1]])
    extra = det(B)
    assert (f.degree(x),component.degree(x),extra.degree(x))==(35,18,44)
    fx,fy,ft = (f.diff(z) for z in (x,y,t))
    f2,f3 = fx.diff(x),fx.diff(x).diff(x)
    assert not (f*f3.diff(x)-4*fx*f3+3*f2*f2-4*(f*fx.diff(t)-fx*ft)
                +3*(f*fy.diff(y)-fy*fy))
    for g in (component,extra):
        gx,gy,gt = (g.diff(z) for z in (x,y,t))
        g2 = gx.diff(x)
        assert not (gy*f-g*fy-(g2*f-2*gx*fx+g*f2))
        assert not (4*(gt*f-g*ft)-(g2.diff(x)*f-3*g2*fx+3*gx*f2-g*f3)
                    -3*(gx.diff(y)*f-gx*fy-gy*fx+g*fx.diff(y)))
