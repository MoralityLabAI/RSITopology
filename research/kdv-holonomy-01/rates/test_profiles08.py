"""Small exact instances of the algebraic profile criterion."""
import sys
from pathlib import Path

sys.path.insert(0,str(Path(__file__).resolve().parent))
from profiles import (S,x,y,t,h,marker,feasible,at_origin,kp,cofactor,
                      signatures,score,Rat,regular_stage,regular_feasible)


def test_direction_and_cofactor():
    # Stationary square pair in the local inverse-heat convention.
    P = (x-h)**2+h**5
    Q = -P.diff(x)
    eq,positive = at_origin(P,Q,1)
    assert feasible(eq,positive)
    assert feasible(cofactor(P,Q,5))
    assert not feasible(cofactor(P,Q,4))
    assert any(feasible(a,b) for a,b in marker(P,Q,5,5,(1,)))
    assert not any(feasible(a,b) for a,b in marker(P,Q,5,5,(2,)))
    assert score(5,5,(1,))==Rat(4,5)


def test_ramified_marker():
    P = (x**2-h)**2+h**4
    Q = -P.diff(x)
    assert any(feasible(a,b) for a,b in marker(P,Q,6,6,(0,1)))
    assert not any(feasible(a,b) for a,b in marker(P,Q,6,6,(2,1)))
    assert (6,6,(0,1)) in signatures(3,6)


def test_kp_conditions():
    f = x**4-12*y*x**2+24*t*x+12*y**2
    assert not kp(f,S.Integer(1))
    assert not feasible(kp(f+t,S.Integer(1)))
    # Exhaust the degree-one ansatz with free coefficients and test rejection.
    assert regular_stage(3,1)==0
    assert regular_feasible(1,1,1,1,2,2,(1,)) is False
    # A monic quadratic heat solution can move its center only by a fixed
    # translation. With a cubic seed the linear-in-h translation can occur.
    assert not regular_feasible(1,2,2,0,2,2,(1,))


def test_exceptional_branch():
    from profiles import locus,lift_curve,full_stage,reduced_jet
    # On y=0 the cubic heat field with wave f_x/f has raw gcd x.
    f = x**3+6*x*y+6*t
    g = f.diff(x)/3
    P,Q = f*g,f*g.diff(x)-g*f.diff(x)
    assert feasible(locus(P,Q,y,1))
    assert not feasible(locus(P,Q,y,2))
    subs = {y:S.Integer(0),t:h}
    assert feasible(*lift_curve(y,y,0,6,subs))
    assert not feasible(*lift_curve(y**2-t**3,y,0,6,subs))
    p,q,eq = reduced_jet(P,Q,subs,1,6)
    # Specialize the degree-one gcd, then verify the actual reduced jet.
    p,q = [S.cancel(F.subs(subs)/x) for F in (P,Q)]
    assert eq and feasible(cofactor(p,q,2))
    assert not feasible(cofactor(p,q,1))
    assert any(feasible(a,b) for a,b in marker(p,q,2,2,(0,1,0)))
    assert full_stage(3,1)==0


def test_degree_cap_and_separation():
    from profiles import full_stage, certified_round
    assert regular_stage(3,4,degree=1)==full_stage(3,4,degree=1)==0
    assert not regular_feasible(1,3,2,0,2,2,(1,),degree=2)
    for J in range(2,10):
        for n in range(1,J+1):
            value = Rat(2*n+1,n)
            for loss in (0,Rat(1,2*J**2),Rat(9,10*J**2)):
                assert certified_round(value-loss,J)==value
