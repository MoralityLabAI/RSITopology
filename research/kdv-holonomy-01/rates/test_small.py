"""Symbolic checks for the two exceptional small weights on regular arcs."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from fields import S,x,y,t,heat,E
from sympy.utilities.iterables import partitions


def W(I):
    F = S.wronskian([heat(i) for i in I],x).expand()
    return E(F/S.Poly(F,x).LC())


def flags(m,n):
    for part in partitions(n):
        lam = sorted(k for k,v in part.items() for _ in range(v))
        I = tuple(j+i for i,j in enumerate(lam))
        k = m-n+len(I)
        if k not in I:
            yield I,k


def test_small_flags():
    survivors = []
    for m,n in [(4,2),(4,3),(5,2),(5,1),(6,1)]:
        for I,k in flags(m,n):
            F = W(I+(k,))
            # A nonzero double direction on the half grid?
            P = S.Poly(F.subs({y:1,t:0}),x)
            assert all(p.as_expr()==x or j==1 for p,j in P.factor_list()[1])
            # A quadruple at a single location? Check the two affine time charts.
            for var,val in ((y,1),(t,1)):
                ideal = S.groebner([F.diff(x,j).subs(var,val) for j in range(4)],
                                   x,t if var==y else y)
                if list(ideal)!=[1]:
                    assert list(ideal)==[x,y] or list(ideal)==[x,y**2] or (
                        ideal.reduce(x**4)[1]==0 and ideal.reduce(y**4)[1]==0)
                    survivors.append((I,k,var))
    assert survivors==[((1,2),4,t),((1,2),5,t)]
    for m,n in [(3,3),(4,3)]:
        for I,k in flags(m,n):
            P,F = W(I),W(I+(k,))
            assert S.gcd(P.subs({y:0,t:1}),F.subs({y:0,t:1}))==1
            # Common triple at one location.
            for var in (y,t):
                assert list(S.groebner([G.diff(x,j).subs(var,1) for j in range(3)
                              for G in (P,F)],x,t if var==y else y))==[1]


def test_inner_stationary_profiles():
    a,b,c = S.symbols("a b c")
    V = [x,x**2+a]
    Q = x**4+b*x**3+c
    F = S.wronskian(V+[Q],x)/6
    assert E(F-(x**4-2*a*x**2+c/3+b*(x**3/3-a*x)))==0
    assert E(F.subs({b:0,c:3*a*a})-(x**2-a)**2)==0
    A = V+[Q.subs(b,0)]
    Fy = sum(S.wronskian(A[:i]+[v.diff(x,2)]+A[i+1:],x) for i,v in enumerate(A))/6
    assert E(Fy+4*x**2+4*a)==0
    R = x**5+b*x**4+10*a*x**3+c
    assert E(R.diff(x,3)-60*V[1]-24*b*V[0])==0
    G = S.wronskian(V+[R],x)/12
    assert E(G-x**5-b*x**4/2+a*b*x**2+5*a**2*x-c/6)==0
    assert E(G.diff(x)-(x**2-a)*(5*x**2+2*b*x+5*a))==0
    assert S.integrate((x**2+1)*(x**2-1),(x,-1,1))==-S.Rational(8,5)


def test_triples():
    from triples import trace_triple, seed, ROOT, json
    from fields import verify
    F,A,_ = seed(3)
    assert all(v==0 for v in verify("triple",F,A).values())
    for row in json.loads((ROOT/"triples.json").read_text()):
        q = row["q"]
        assert trace_triple(q)==row
        assert row["selected_depth"]==3*q+2 and row["B"]==2*q+4
