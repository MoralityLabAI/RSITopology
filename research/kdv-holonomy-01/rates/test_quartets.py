"""Exact first-scale exclusions and stationary split tests at d = 11..17."""
from functools import cache
from math import factorial
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
from test_small import flags, S, x, y, t, W
from fan import interval

R,X,Y,T = S.polys.rings.ring("x,y,t",S.QQ)


@cache
def divided(i):
    return sum((X**(i-2*j-3*k)*Y**j*T**k /
                (factorial(i-2*j-3*k)*factorial(j)*factorial(k))
                for k in range(i//3+1) for j in range((i-3*k)//2+1)), R.zero)


@cache
def wr(I):
    # Expand along derivative zero. A surviving zero pivot must be deleted.
    if not I:
        return R.one
    return sum(((-1)**j*divided(i)*wr(tuple(k-1 for k in I[:j]+I[j+1:]))
                for j,i in enumerate(I) if not j or I[0]>0),R.zero)


@cache
def first(I,r):
    p = wr(I).as_expr(x,y,t)
    assert p.subs({y:0,t:0,x:1}) != 0
    # At p conjugate first locations we need multiplicity at least 2r/p.
    for count,Y0,T0 in [(2,1,0),(3,0,1)]:
        if r%count==0:
            G = S.Poly(p.subs({t:T0,y:Y0}),x)
            for F,j in G.sqf_list()[1]:
                assert F.as_expr()==x or count*j<2*r
    A = [p.diff(x,j) for j in range(2*r)]
    # One nonzero location can be scaled to 1.
    assert list(S.groebner([v.subs(x,1) for v in A],y,t))==[1]
    # One zero location. The two time charts cover all nonzero time data.
    g0 = S.gcd_list([v.subs({x:0,y:1}) for v in A])
    assert g0 != 0 and g0.is_number
    g = S.gcd_list([v.subs({x:0,t:1}) for v in A])
    assert g != 0 and len(S.Poly(g,y).terms())==1
    return g.has(y)


def test_first_scales():
    for I in [(1,2,4,7),(1,4,7),(2,5,8)]:
        P = S.Poly(wr(I).as_expr(x,y,t),x)
        assert P.monic().as_expr().expand()==W(I)
    for d,r,count,survivors in [
        (11,4,12,[(8,(1,2,4),7)]),
        (12,4,18,[(9,(1,4),7)]),
        (13,4,26,[]),
        (15,6,12,[]),
        (16,6,19,[]),
        (16,5,41,[]),
        (17,6,30,[(12,(2,5),8)])]:
        cases = [(m,I,k) for m in range(2*r,d+2) for I,k in flags(m,d+1-m)]
        assert len(cases)==count
        assert [(m,I,k) for m,I,k in cases if first(tuple(sorted(I+(k,))),r)]==survivors
    assert [interval(d) for d in range(11,18)]==[
        (3,3),(3,3),(3,3),(5,5),(3,5),(3,4),(5,5)]


def test_next_scale():
    a,b,c,d,e,f,g = S.symbols("a b c d e f g")
    I8 = [x,x**2+a,x**4+c,x**7+b*x**5+(35*c+10*b*a)*x**3+d]
    I9 = [x,x**4+a*x**2+c,x**7+7*a*x**5/2+35*c*x**3+d*x**2+e]
    I12 = [x**2+a,x**5+b*x**4+10*a*x**3+c*x+d,
           x**8+8*b*x**7/5+28*a*x**6+14*c*x**4+56*d*x**3+e*x+f]
    for I,orbit in [(I8,4),(I9,4),(I12,6)]:
        P = S.Poly(S.wronskian(I,x),x).monic().as_expr()
        assert S.expand(I[-1].diff(x,3)-(
            210*I[2]+60*b*I[1] if I is I8 else (210 if I is I9 else 336)*I[1]))==0
        for p in range(1,orbit+1):
            if orbit%p or (p==1 and I is not I9):
                continue
            target = ((x-g)**p-int(p>1))**(2*orbit//p)
            if I is I9:
                target *= x+8*g
                if p==1:
                    target = target.subs(g,1)
            G = S.groebner(S.Poly(P-target,x).all_coeffs(),e,f,d,b,a,c,g,order="grevlex")
            if I is I8 and p==2:
                assert list(G)!=[1]
                for rel in (g,d,6*a-c-3,2*b-7*c+39,7*c**2-18*c-9):
                    assert G.reduce(rel)[1]==0
            else:
                assert list(G)==[1]


def test_transverse_residue():
    a,b,c = S.symbols("a b c")
    I = [x,x**2+a,x**4+c,x**7+b*x**5+(35*c+10*b*a)*x**3]
    P = S.Poly(S.wronskian(I,x),x)
    F = S.Poly(S.wronskian(I[:-1],x),x).monic().as_expr()
    Y0 = sum(S.wronskian(I[:i]+[v.diff(x,2)]+I[i+1:],x)
             for i,v in enumerate(I))/P.LC()
    subs = {a:c/6+S.Rational(1,2),b:7*c/2-S.Rational(39,2)}
    constraint = 7*c**2-18*c-9
    assert S.rem(Y0.subs(subs)+4*(7*c-9)*(x**2-1)**2/3,constraint,c)==0
    assert S.rem((7*c-9)**2-144,constraint,c)==0
    assert S.expand(F.subs(subs)-(x**2-1)*(x**2-c/3))==0
    assert S.expand(constraint-(c-3)*(7*c+3))==0
    assert S.expand(S.residue(-4*(7*c-9)/(3*(x**2-1)**2),x,1)-(7*c-9)/3)==0
    for root,small,big in [(3,(0,2,3),(0,2,3,5)),(-S.Rational(3,7),(0,1,3),(0,1,3,6))]:
        for center in (-1,1):
            for J,expected in [(I[:-1],small),(I,big)]:
                rows = [[v.subs(subs).subs(c,root).diff(x,i).subs(x,center)
                         for i in range(8)] for v in J]
                assert S.Matrix(rows).rref()[1]==expected
