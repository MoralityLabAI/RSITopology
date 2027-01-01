"""Exact polynomial slice and wave audit. No root finding or PDE stepping."""
from functools import cache
import json
from pathlib import Path
import sympy as S

ROOT = Path(__file__).resolve().parent
x, y, t, s = S.symbols("x y t s")
d, E = S.diff, S.expand


@cache
def heat(m):
    """Coefficient of z^m in exp(x z + y z^2 + t z^3)."""
    if m < 0:
        return S.Integer(0)
    if m == 0:
        return S.Integer(1)
    return E((x*heat(m-1)+2*y*heat(m-2)+3*t*heat(m-3))/m)


@cache
def staircase(n):
    if n == 0:
        return S.Integer(1)
    H = S.Matrix(n,n,lambda i,j: heat(2*j+1-i).subs(y,0))
    det = E(H.det(method="domain-ge"))
    return E(det/S.Poly(det,x).LC())


def families():
    for n in range(2,9):
        yield f"kdv{n}", staircase(n),staircase(n-1),{t:S.Rational(1,3)}
    for n in (3,4,5,6,7,8):
        f = E(S.factorial(n)*heat(n))
        yield f"kp{n}", f,d(f,x),{y:int(n in (5,8)),t:S.Rational(1,12)}
    f = E(24*heat(4))
    yield "kp4_oblique", f,d(f,x),{y:1,t:S.Rational(1,12)}
    yield "kp4_partner", f,E(f-x*d(f,x)),{y:0,t:S.Rational(1,12)}
    for m in (3,4,5,6,8):
        # Vary the coefficients of the solution, then restrict to y=t=0.
        # Check the whole orbit by homogeneity from the s=1 representative.
        f = sum(heat(k) for k in range(m+1))
        yield f"exp{m}", f,d(f,x),{y:0,t:0}


def verify(name,f,g):
    """Clear denominators by differentiating polynomials p/f^j recursively."""
    kdv = name.startswith("kdv")
    vars = (x,t) if kdv else (x,y,t)
    f,g = [S.Poly(v,*vars,domain=S.QQ) for v in (f,g)]
    def diff(p,var=x,k=1):
        if var not in vars:
            return p.zero
        return p.diff((var,k))
    fx = diff(f)
    def D(p,j,var=x):
        return f*diff(p,var)-j*p*diff(f,var)
    U = 2*D(fx,1)
    W = 2*D(fx,1,y)
    ux = D(U,2)
    v1 = D(g,1)
    v2 = D(v1,2)
    checks = {
        "bilinear_half":f*diff(f,x,4)-4*fx*diff(f,x,3)+3*diff(f,x,2)**2
                         -4*D(fx,1,t)+3*D(diff(f,y),1,y),
        "integrated_flow":4*f**2*D(U,2,t)-6*U*ux-D(D(ux,3),4)-3*f**2*D(W,2,y),
        "potential":D(W,2)-D(U,2,y),
        "wave_y":f*D(g,1,y)-v2-U*g,
        "wave_t":4*f**2*D(g,1,t)-4*D(v2,3)-6*U*v1-3*(ux+f*W)*g,
    }
    if kdv:
        checks["stationary_spectrum"] = v2+U*g
        if not W.is_zero:
            raise AssertionError(name)
    elif D(D(U,2,y),3,y).is_zero:
        raise AssertionError("no transverse curvature")
    for key,r in checks.items():
        if not r.is_zero:
            raise AssertionError((name,key))
    return {key:0 for key in checks}


def rational_chart(F,G):
    raw = (d(G,x)*F-G*d(F,x))/(F*G)
    return S.fraction(S.cancel(raw))


def degrees(N,D):
    """Count distinct finite zeros by multiplicity, after reduction over Q."""
    p,q = [S.Poly(v,x,domain=S.QQ) for v in (N,D)]
    if S.gcd(p,q).degree()!=0 or p.is_zero:
        raise ValueError("non-reduced or constant zero")
    orders = {int(r):h.degree() for h,r in p.sqf_list()[1]}
    return orders, q.degree()-p.degree(), max(q.degree(),p.degree())


def slice_data(name,f,g,at):
    F,G = [E(h.subs(at)) for h in (f,g)]
    if S.gcd(F,d(F,x)).has(x):
        raise ValueError("multiple pole already on slice")
    N,D = rational_chart(F,G)
    orders,outer,degree = degrees(N,D)
    if outer+sum(r*c for r,c in orders.items()) != degree or outer<1:
        raise ArithmeticError("flux accounting")
    if not name.startswith("exp"):
        for h in (f,g):
            actual = h.subs({x:s*x,**{v:c*s**(2 if v==y else 3) for v,c in at.items()}},
                            simultaneous=True)
            if E(actual-s**S.degree(h,x)*h.subs(at))!=0:
                raise ArithmeticError("slice is not homogeneous")
    else:
        m = int(name[3:])
        M = sum(s**(m-k)*heat(k) for k in range(m+1))
        if S.cancel(s**m*f.subs({x:x/s,y:y/s**2,t:t/s**3})-M)!=0:
            raise ArithmeticError("incorrect family weights")
    if name.startswith("kdv"):
        n = int(name[3:])
        if E(d(N,x,2)*D**2-N*d(D,x,2)*D-2*d(N,x)*d(D,x)*D+
             2*N*d(D,x)**2-2*N**3+4*x*N*D**2+4*n*D**3)!=0:
            raise ArithmeticError("similarity equation")
    return dict(poles=int(S.degree(F,x)),slice={str(k):str(v) for k,v in at.items()},
                F=str(F),G=str(G),N=str(S.factor(N)),D=str(S.factor(D)),
                cancelled=str(S.monic(S.gcd(E(d(G,x)*F-G*d(F,x)),E(F*G)),x)),
                distinct_by_order=orders,infinity_order=outer,degree=degree)


def audit():
    rows = {}
    for name,f,g,at in families():
        row = slice_data(name,f,g,at)
        row["checks"] = verify(name,f,g)
        rows[name] = row
        print(name,row["poles"],row["distinct_by_order"],row["infinity_order"],flush=True)
    return rows


if __name__ == "__main__":
    (ROOT/"families.json").write_text(json.dumps(audit(),indent=2)+"\n",encoding="utf8")
