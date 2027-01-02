"""Recompute the cubic chains. Check both coefficients and the missing-class control."""
import json
import sys
from fractions import Fraction as Q
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT))
from fields import inspect, S, verify, free, x, y, t, E
from chains import trace, bezout, h, QQ
from fan import bounds, bound, dot


def test_fields():
    for row in json.loads((ROOT/"fields.json").read_text()):
        # The standalone generator does the costly cleared PDE recheck for all d.
        check = inspect(row["d"],pde=row["d"] in (7,8,9,10))
        assert all(v==row[k] for k,v in check.items() if v is not None)
        assert set(row["residuals"].values())=={0}
        assert len(set(i%3 for i in row["first_in_classes"]))==3


def test_sheets():
    for row in json.loads((ROOT/"chains.json").read_text()):
        d,L = row["d"],row["L"]
        assert trace(d,L)==row
        assert row["selected_depth"] == 3*L-int(d in (8,9))
        assert row["B"]==L+{7:4,8:4,9:5,10:6}[d]
        assert [v[3] for v in row["edges"]]==[0]*(row["selected_depth"]-1)+[1]
        assert Q(row["edges"][-1][1])==L+Q(d-1,3)


def test_integral_solve():
    for k in (1,3,7):
        p = x**2-h**k
        for a,b in ((p,2*x),((1+h)*p,2*x+p)):
            assert bezout([S.Poly(v,x,h,domain=QQ) for v in (a,b)])==k


def test_envelope():
    assert [bound(i) for i in range(3,12)]==[1,2,2,2,3,3,3,3,4]
    for d in range(7,400):
        R = bound(d)
        assert d<=4*R
        for r in range(R+1,(d+1)//2+1):
            assert (4*r-d-1)**2 > (2 if r%3 else 6)*(d+1)


def test_cones():
    # Maximum at an interior wall rather than a coordinate axis.
    assert bounds([(2,0),(0,2)],(1,1),[(0,0)])[0]==1
    for classes in (1,2,3):
        modes = [(Q(j,3),0) for j in range(1,classes+1)]
        rate,ray = bounds([(5,1)],(1,1),modes)
        assert rate==classes and ray==(0,1)
    # The first starts are additive errors compared to the large contact.
    for n in (8,32):
        assert sum(max(0,n-dot(a,(1,n))) for a in modes)==3*n-2


def test_heat():
    for m in range(4,10):
        f = (free(m)+free(m+1)).subs(y,-y)
        assert all(v==0 for v in verify("control",f,S.Integer(1)).values())
        a = free(m)
        assert E(x*a.diff(x)+2*y*a.diff(x,2)+3*t*a.diff(x,3)-m*a)==0
        disc = S.Poly(S.discriminant(a.subs(t,1),x),y)
        assert disc.degree()==m*(m-1)//2
        assert (disc.nth(0)==0)==(m%3==2)
        assert len(disc.terms())>1
