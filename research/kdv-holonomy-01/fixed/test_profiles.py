"""Independent finite checks on the profile and interpolation arguments."""
from witness import S, x, y, t, E, p, g, f, Q, P
from families import heat


def test_small_opposite_order_profiles():
    for m in range(4,12):
        H = S.factorial(m)*heat(m)
        assert E(3*t*H.diff(x,3)+2*y*H.diff(x,2)+x*H.diff(x)-m*H)==0
        V = H.diff(x)-H/x
        assert S.cancel(V.diff(y)-V.diff(x,2)+2*V/x**2)==0
        assert S.cancel(V.diff(t)-V.diff(x,3)+3*V.diff(x)/x**2-3*V/x**3)==0
        if m in (6,7):
            # On the cubic lattice the only possible nonzero orbit has size three.
            A = H.subs({y:0,t:1})
            assert S.discriminant(A,x)!=0
            if m==6:
                assert S.discriminant((x*A.diff(x)-A)/5,x)!=0
    H4 = 24*heat(4)
    A4 = E((x*H4.diff(x)-H4)/3)
    assert A4==x**4+4*x**2*y-4*y**2
    # The seed actually realizes the exceptional reversed-y quartic.
    s=S.Symbol("s")
    weighted=f.subs({x:s*x,y:s**2*y,t:s**3*t}).expand()
    assert weighted.coeff(s,4)==A4.subs(y,-y)
    assert not any(weighted.coeff(s,j) for j in range(4))


def test_inverse_interpolation_coefficient():
    # Qx/z^3 at the two distinguished simple critical sheets.
    w=S.Symbol("w")
    q=(w**2-4)*(-6*w**2-8)
    d=q.diff(w)
    lc=Q.coeff(x,7)
    assert lc==-12
    # P/z^(2L+3) = -2 * (2w)^3 there.
    lead=sum(lc/(-2*(2*v)**3*d.subs(w,v)) for v in (-2,2))
    assert lead==S.Rational(-3,2048)
    # At the backbone p=0 the value is perturbed at first order in y,
    # while the derivative loses the linear term.
    T=-x**2*(1+x)/6
    assert E(Q.subs(t,T)).coeff(y,1)==0
    assert E(P.subs(t,T)).coeff(y,1)==E(-2*p.diff(x)**3)
