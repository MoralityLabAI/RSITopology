"""Larger fixed orbits, the symbolic reduced PDE tests and the all-rank arithmetic."""
from pathlib import Path
import sys
from math import gcd
sys.path.insert(0,str(Path(__file__).resolve().parent))
from wide import certificate,residuals,ROOT,json,S,x,y,t
from test_small import W,flags
from fan import bound, interval
from squares import square_data


def test_reduced_wave_checks():
    f,g = (S.Function(v)(x,y,t) for v in ("f","g"))
    _,Y,T = residuals(f,g)
    v = g/f
    U,D = 2*S.log(f).diff(x,2),2*S.log(f).diff(x,y)
    assert not S.cancel(f**2*(v.diff(y)-v.diff(x,2)-U*v)-Y)
    assert not S.cancel(4*f**3*(v.diff(t)-v.diff(x,3)-3*U*v.diff(x)/2
                          -3*(U.diff(x)+D)*v/4)-T)


def test_wide():
    for row in json.loads((ROOT/"wide.json").read_text()):
        assert certificate(row["rate"],first=row["d"]==17)==row


def test_six_disks_excluded_at_fourteen():
    # Six pairs at three leading locations would require four roots of
    # the large polynomial and one of the small at each location.
    seen = 0
    for I,k in flags(12,3):
        a,b = (W(J).subs({t:1,y:0}) for J in (I,I+(k,)))
        assert S.gcd(a,b)==1
        seen += 1
    assert seen==3
    assert bound(21)==7


def test_arbitrary_rank_support():
    for row in json.loads((ROOT/"squares.json").read_text()):
        assert square_data(row["rank"])==row
    for d in range(3,300):
        lo,hi = interval(d)
        assert 1<=lo<=hi
    assert interval(14)==(5,5) and interval(21)==(7,7)
    assert interval(48)[0]==11 and interval(50)[0]==7
    for l in range(2,80):
        r,j,m = 6*l-7,2*l-2,3*l-2
        u = 3*l-4
        assert 3*j-r==1 and gcd(r,j)==gcd(r,u)==1
        assert l*r-j*m==u
        assert 1+3*(2*j-1)==2*r
        # For the leading eta^a coefficient only one residue can vanish.
        for a in range(1,r):
            if (1+a*(r-m))%r==0:
                assert (j+a*u)%r==0
        assert {0}|{(j+a*u)%r for a in range(r) if (1+a*(r-m))%r}==set(range(r))
