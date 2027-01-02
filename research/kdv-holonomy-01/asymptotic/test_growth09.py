"""Small exact certificates and negative controls for both arc conventions."""
import sys
from pathlib import Path
from itertools import permutations

sys.path.insert(0,str(Path(__file__).resolve().parent))
from covers import Core, Poly, Q, ROOT, component, heat, json, primitive, record, total, fac


def det(mat):
    n = len(mat)
    return total(product(mat, perm) for perm in permutations(range(n)))


def product(mat, perm):
    p = Poly({(0,0):Q(1)})
    for i,k in enumerate(perm):
        p = p*mat[i][k]
    return p*(-1)**sum(i>j for a,i in enumerate(perm) for j in perm[a+1:])


def test_direct_borders():
    # Do not row reduce in t. The raw polynomial determinant must give
    # exactly the same answer, including the t-only integration constants.
    for rank in (3,4):
        core = Core(rank)
        C = [*core.indices]
        B = [[primitive(i,j) for j in C] for i in C]
        F = det(B)
        assert len(F)==1 and F.order()==2*sum(C)
        for i,j in [(core.M+1,core.M),(core.M+2,core.M+4),(core.M+1,core.M+9)]:
            border = [[primitive(a,b) for b in C+[j]] for a in C+[i]]
            assert det(border)==F*core.L({i:1},{j:1})
            for k,a in enumerate(C+[i]):
                border[k][-1] = heat(a).dx()
            assert det(border)==F*core.P({i:1}).dx()


def test_primitive_constants():
    for i in range(1,15):
        for j in range(1,15):
            u,v = heat(i),heat(j)
            p = primitive(i,j)
            assert p+primitive(j,i)==u*v*2
            assert p.dx()==u.dx()*v*2
            dt = Poly({(a,b-1):b*c for (a,b),c in p.items() if b})
            assert dt==(u.dx().dx().dx()*v-u.dx().dx()*v.dx()+u.dx()*v.dx().dx())*2


def test_axis_samples():
    rows = json.loads((ROOT/"covers.json").read_text("utf8"))
    assert len(rows)==5
    for row in rows:
        assert record(row["rank"],row["n"],row["K"])==row
        r = row["orbit"]
        assert r>row["d"]/5-6
        assert all(k%r==i for i,k in enumerate(row["first_indices"]))


def test_last_component():
    rows = json.loads((ROOT/"components.json").read_text("utf8"))
    assert len(rows)==4
    for row in rows:
        assert component(row["rank"],row["K"])==row
        assert row["d"]==3*row["orbit"]
        assert row["d"]%18==15


def test_rank_and_hook():
    for d in range(55,10000):
        l = (d+35)//30
        a,r = 3*l-5,6*l-7
        n = d-4*r-a+3
        assert l>=3 and n>=3*l+1 and 5*r<=d<5*(r+6)
        assert 2*r+2*r+n+a-3==d and 2-a+2*r+n+a-3-2*r==n-1
    for i in range(20):
        for j in range(20):
            for k in range(20):
                I = {3*t+s for s,b in enumerate((i,j,k)) for t in range(b)}
                if not I:
                    continue
                l = len(I)
                a = sum(I)-l*(l-1)//2
                w,z,v = sorted([3*i-l,3*j+1-l,3*k+2-l])
                assert v+w+z==3 and v*v+w*w+z*z==6*a+5
                h = max(I)-min(set(range(max(I)+2))-I)
                assert h==v-w-3
                for u in (3*i-3,3*j-2,3*k-1):
                    if u in I:
                        n = a-u+l-1
                        assert 6*(a+n)-(h+1)*(h+2)==3*z*(z-1)+6*(v-2-a+n)>=0
