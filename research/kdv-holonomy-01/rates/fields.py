"""Fixed KP examples. Exact binary Darboux data, without numerical root finding."""
from pathlib import Path
import sys
import json
from itertools import count, product
from math import factorial
import sympy as S

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent/"higher"))
from families import heat, verify, x, y, t

E = S.expand
z = S.Symbol("z")


def free(k):
    return factorial(k)*heat(k)


def primitive(u, v):
    """Bilinear primitive normalized by its value zero at the space-time origin."""
    a = 2*u*v
    b = 2*(u.diff(x)*v-u*v.diff(x))
    c = 2*(u.diff(x,2)*v-u.diff(x)*v.diff(x)+u*v.diff(x,2))
    om = E(S.integrate(E(a), (x, 0, x)) + S.integrate(E(b.subs(x, 0)), (y, 0, y))
           + S.integrate(E(c.subs({x: 0, y: 0})), (t, 0, t)))
    if any(E(om.diff(var)-rhs) != 0 for var, rhs in zip((x, y, t), (a, b, c))):
        raise ValueError("incompatible primitive")
    return om


def binary(p, w=None):
    u, v = p.diff(x), p.subs(y, -y)
    f = primitive(u, v)
    return f, E(u if w is None else w*f-u*primitive(w, v)), p.subs(y, 0)


def double(p, i, a=x):
    b = p
    u = S.Matrix([a.diff(x), b.diff(x)])
    v = [a.subs(y, -y), b.subs(y, -y)]
    om = S.Matrix(2, 2, lambda j,k: primitive(u[j], v[k]))
    g = om.adjugate()*u
    return E(om.det()), E(g[0] if i == 0 else g[1]+g[0]), E((om[0,1]-om[1,0]).subs(y,0)/2)


def example(d):
    if d in (7,10,13):
        r = (d+2)//3
        return binary(free(r)+free(r+1))
    if d in (8,9,11):
        return double(free(3 if d == 11 else 2)+free(4), int(d != 9))
    if d >= 12:
        k = d-11
        base = free(3)+free(4)
        for coeff in choices():
            data = binary(base, sum(c*free(k+i) for i,c in enumerate(coeff) if c))
            _,g,p = data
            poly = S.Poly((p*g.subs(y,0)).subs(t,1), x)
            if poly.degree()==S.degree(p,x)+S.degree(g,x) and poly.is_sqf:
                return data
    raise ValueError(d)


def choices():
    """The sparse witness first, then a fair search over integral seeds."""
    yield (1,1,1)
    for size in count(3):
        for coeff in product(range(-size,size+1),repeat=size):
            if not coeff[0]:
                continue
            n = max(i for i,c in enumerate(coeff) if c)
            if n>=2:
                yield coeff[:n+1]


def order(poly):
    return min(i for (i,), _ in S.Poly(poly, x).terms())


def inspect(d, pde=True):
    f, g, p = example(d)
    m,n = (order(r.subs({y:0,t:0})) for r in (f,g))
    if m+n-1 != d or m==n or E(f.subs(y,0)-p**2):
        raise ValueError("hole or square",d)
    g0 = g.subs(y,0)
    # One good specialization with degree preserved proves generic simplicity.
    pol = S.Poly((p*g0).subs(t,1), x)
    # f_y = -f_xx modulo p. This tests splitting at every double root.
    if pol.degree()!=S.degree(p,x)+S.degree(g0,x) or not pol.is_sqf or S.rem((f.diff(y)+f.diff(x,2)).subs(y,0),p,x):
        raise ValueError("not simple or wrong orientation", d, S.factor(p), S.factor(g0))
    for b in (f,g):
        if not S.Poly(b,x).LC().is_number:
            raise ValueError("leading coefficient",d)
    # Normalize t so that the distinguished leading root is x/z = 1.
    q = E(p.subs({x:z,t:t*z**3}))
    j = min(k for (k,),v in S.Poly(q,z).terms())
    T = S.solve(q.coeff(z,j),t)[0]
    w = S.Symbol("w")
    base = E(S.cancel(p.subs({x:z*w,t:T*z**3})/z**j))
    if not T or base.diff(w).subs({w:1,z:0})==0:
        raise ValueError("simple center", d)
    c = z
    seen = {1:1}
    for i in range(2,9):
        trial = E(base.subs(w,c/z+w*z**(i-1)))
        coeff = S.solve(trial.coeff(z,i-1),w)[0]
        c += coeff*z**i
        if coeff:
            seen.setdefault(i%3,i)
        if len(seen)==3:
            break
    if len(seen)!=3:
        raise ValueError("missing residue",d,c)
    result = verify(f"binary{d}",f,g) if pde else None
    return dict(d=d, orders=[m,n], square_root=str(p), time_unit=str(T),
                center=str(c), first_in_classes=[seen[i] for i in range(3)],
                degree=[S.degree(r,x) for r in (f,g)], residuals=result)


if __name__ == "__main__":
    rows = []
    for d in range(7,16):
        row = inspect(d)
        print(d,row["orders"],row["center"],flush=True)
        rows.append(row)
    (ROOT/"fields.json").write_text(json.dumps(rows,indent=2, default=int)+"\n",encoding="utf8")
