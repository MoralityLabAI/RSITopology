"""The ramified triple example with d=5. Compute a selected branch over Q."""
from fields import x,y,t,free,primitive,E,S,ROOT,json
from chains import h,chain,QQ


def seed(q):
    if q<3:
        raise ValueError("q >= 3")
    p = free(2)+free(3)
    c = -S.Rational(3*(q+1),q)
    w = free(3*q)*(-6)**q*S.factorial(q)/S.factorial(3*q)
    u = p.diff(x)+c*w
    F = p.subs(y,-y)
    A = primitive(u,F)
    return F,A,c


def trace_triple(q):
    F,A,c = seed(q)
    pars = {t:-h/6,y:-c*h**q/(12*(q+1))+h**(q+1)}
    a,b = [S.Poly(g.subs(pars),x,h,domain=QQ) for g in (F,A)]
    J = [a*b,a*b.diff(x)-b*a.diff(x)]
    # Check all roots away from the local cluster at h=0.
    outer = S.Poly(E(J[0].as_expr().subs(h,0)/x**6),x)
    if not outer.is_sqf or not outer.nth(0):
        raise ValueError("remote collision")
    def choose(H):
        if not H.eval(QQ.one):
            return QQ.one
        return -H.rep.nth(H.degree()-1)/QQ.convert(H.degree())
    # Terms above the final cost at x of order 1/2 can never enter a face
    # on this path. The underlying pair for the cofactor argument is unchanged.
    J = [S.Poly.from_dict({(i,j):v for (i,j),v in p.rep.to_dict().items()
                          if 2*i+4*j<=6*q+9},(x,h),domain=QQ) for p in J]
    edges = chain(J,5,choose)
    return dict(q=q,gamma=f"{2*q+1}/4",B=2*q+4,selected_depth=len(edges),
                levels=[row[0] for row in edges],last_cost=edges[-1][1])


if __name__=="__main__":
    rows = []
    for q in (3,4,5,7):
        row = trace_triple(q)
        print(row,flush=True)
        rows.append(row)
    (ROOT/"triples.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf8")
