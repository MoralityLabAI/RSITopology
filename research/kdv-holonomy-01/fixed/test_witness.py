"""Recompute the fixed-field receipts and stress the two separate depth counts."""
import json
from fractions import Fraction
import sympy as S
from witness import ROOT, E, P, Q, f, g, x, y, t, h, audit, arc, bezout, predict


def test_exact_receipts():
    rows = audit()
    assert rows == json.loads((ROOT/"witness.json").read_text("utf8"))
    assert not any(rows["solution"]["residuals"].values())
    for row in rows["paths"]:
        L = row["L"]
        assert row["obstructed_powers"]==list(range(L+2,-1,-1))
        assert row["B"]==L+3
        assert row["holes"]["1"]["H"]==L
        local = row["holes"]["4"]
        assert local["H"]==2*L==2*row["B"]-6
        ends = [r for r in local["edges"] if r[-1]]
        assert sorted((Fraction(b),copies,flux) for _,b,_,copies,flux in ends) == [
            (1,2,1),(L,1,1),(L,1,1)]
        assert all(Fraction(b)==(key.count(".")+1)*Fraction(1,2)
                   for key,b,_,_,_ in local["edges"])


def test_divisor_and_simple_critical_limits():
    w,z = S.symbols("w z")
    p0 = x**2*(1+x)
    assert f.subs({y:0,t:0}).expand()==E(p0**2)
    assert g.subs(y,0)==p0.diff(x)
    assert S.Poly(S.gcd(P.subs({y:0,t:0}),Q.subs({y:0,t:0})),x).monic().as_expr()==x**5+x**4
    # c is a sheet of the exact square slice. h=z².
    c = 2*z*(1-z)/(1+3*z**2)
    assert S.cancel(c**2*(1+c)-4*z**2*(1-z**2)**2/(1+3*z**2)**3)==0
    # Limiting roots on the scaled critical chart and the three remote roots.
    q0=(w**2-4)*(-6*w**2-8)
    assert S.discriminant(q0,w)!=0
    remote=S.cancel(Q.subs({y:0,t:0})/x**4)
    assert S.discriminant(remote,x)!=0
    assert S.gcd(remote,P.subs({y:0,t:0}))==x+1
    for L in (2,4):
        a,b=arc(L)
        assert E(b.subs({h:z**2,x:z*w})).coeff(z,4).expand()==q0.expand()
        assert E(a.subs({h:z**2,x:z*w})).coeff(z,5).expand()==E(2*w*(w**2-4)**2)
        assert bezout((a,b),L+4)["B"]==L+3


def test_center_coefficients_and_terminal_charts():
    # The two actual Newton branches have opposite odd coefficients.
    for L in (2,3,5):
        row = predict(*arc(L))
        hole, = [n for n in row["tree"]["children"] if n["incoming"]==4]
        for child in hole["children"]:
            if child["copies"]!=1:
                continue
            sign = int(child["center"][0][1])//2
            assert sign in (-1,1)
            while child["children"]:
                child, = child["children"]
            assert child["level"]==str(L)
            coeffs = [int(v) for _,v in child["center"]]
            assert coeffs[:2]==[2*sign,-2]
            assert len(coeffs)==2*L-1
            assert all(b==-3*a for a,b in zip(coeffs,coeffs[2:]))
            p,q = map(S.sympify,child["initial"])
            assert p!=0 and S.expand(q/p)==x-(-2)*(-3)**(L-1)
