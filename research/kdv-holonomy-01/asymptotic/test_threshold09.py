"""Exact row transfers, discriminants, and two regular KP witness families."""
from itertools import combinations, product
from math import factorial as fac, prod
from pathlib import Path
import sys

import sympy as S

sys.path.insert(0,str(Path(__file__).resolve().parent))
from thresholds import ROOT, json, receipt, sheet
from covers import primitive, total
from test_growth09 import det

u = S.Symbol("u")


def ratios(q,b,m):
    d = [S.Integer(1)]
    for i in range(1,m):
        d.append(S.factor(d[-1]*(q+3*i)*(i-m)*(q+3*i-b)
                          / (i*(3*i-q-3*m)*(3*i-b))))
    return d


def coefficients(q,b,m):
    d = ratios(q,b,m)
    return [S.factor(sum(prod(d[i] for i in J)*prod(
        S.Integer(9*(j-i)**2)/(9*(j-i)**2-q**2) for i,j in combinations(J,2))
        for J in combinations(range(m),k))) for k in range(m+1)]


def test_moved_rows():
    for q in (13,14,19,20):
        for m in (2,3,4):
            for b in range(3*m-1,q+3):
                if b%3!=(3-q%3):
                    continue
                I = sorted([*range(q%3,q+3*m,3),*range(b%3,b,3)])
                # Direct multilinear expansion, without the matrix lemma.
                def top(K):
                    return S.Rational(prod(y-x for x,y in combinations(K,2)),
                                      prod(fac(x) for x in K))
                poly = 0
                for K in product(*[(i,i-q) if i>=q and i%3==q%3 else (i,) for i in I]):
                    poly += u**((sum(I)-sum(K))//q)*top(K)/top(I)
                D = top([i if i!=q else 0 for i in I])/top(I)
                assert S.expand(poly-sum(a*(D*u)**k for k,a in
                                         enumerate(coefficients(q,b,m))))==0


def test_discriminants():
    q,b,z = S.symbols("q b z")
    one,v,w = coefficients(q,b,2)
    delta = v*v-4*w
    assert not S.cancel(delta*(b-3)**2*(q*q-9)-q*q*((2*b-q-6)**2-9))
    one,v,w,k = coefficients(q,(q+9+3*z)/2,3)
    delta = v*v*w*w-4*k*v**3-4*w**3-27*k*k+18*k*v*w
    def F(z):
        return (-q**4+q**2*(4*z**4-16*z**3+6*z**2+36*z+18)
                -117*z**4+468*z**3-378*z**2-324*z-81)
    exact = (34012224*q**6*(-q+3*z+3)**2*F(z)*F(-z) /
             ((q-6)**3*(q-3)**4*(q+3)**2*(q+6)**5*(q+3*z-3)**4*(q+3*z+3)**6))
    assert not S.expand(S.together(delta-exact).as_numer_denom()[0])


def test_pfaffian_laurent():
    for l in (2,3,4):
        for s in (1,2):
            last,I,P = sheet(l,s)
            seeds = [{a:1} for a in I]+[last]
            A = [[total(primitive(i,j)*(c*d) for i,c in p.items() for j,d in v.items())
                  for v in seeds] for p in seeds]
            assert det(A)==det([r[:-1] for r in A[:-1]])*P*P


def test_fields():
    records = json.loads((ROOT/"thresholds.json").read_text("utf8"))
    assert len(records)==10
    for row in records:
        assert receipt(row["rank"],row["initial"])==row
        r = row["orbit"]
        assert all(v%r==i for i,v in enumerate(row["first_indices"]))
        assert 6*(row["d"]+1)==(r+4)*(r+5)
        assert S.isprime(row["checks"]["prime"])
