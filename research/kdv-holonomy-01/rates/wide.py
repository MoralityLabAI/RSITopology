"""Fixed five- and seven-sheet collision paths. The higher times are zero."""
from fields import x,y,t,z,S,ROOT,json,E,free,double,order


def residuals(f,g):
    """Bilinear KP, f^2 times the heat residual, 4 f^3 times the time residual."""
    a,b,c = (f.diff((x,k)) for k in range(1,4))
    p,q,r = (g.diff((x,k)) for k in range(1,4))
    return (f*f.diff((x,4))-4*a*c+3*b*b-4*(f*f.diff(x,t)-a*f.diff(t))
            +3*(f*f.diff((y,2))-f.diff(y)**2),
            f*g.diff(y)-g*f.diff(y)-f*q+2*a*p-b*g,
            4*f*f*(g.diff(t)-r)-4*f*g*f.diff(t)-2*f*g*c-6*f*g*f.diff(x,y)
            +12*f*a*q+6*g*a*(b+f.diff(y))-12*a*a*p)


def data(r, first=False):
    if r==5:
        return double(free(4)+free(5)/2,int(not first))
    if r==7:
        return double(free(5)-free(7)/7840,1,free(2))
    raise ValueError(r)


def certificate(r,pde=True,first=False):
    f,g,p = data(r,first)
    m,n=(order(F.subs({t:0,y:0})) for F in (f,g))
    if (m,n)!=(2*r,5 if r==5 and not first else 8):
        raise ArithmeticError("orders")
    if E(f.subs(y,0)-p**2) or S.rem((f.diff(y)+f.diff(x,2)).subs(y,0),p,x):
        raise ArithmeticError("square or transverse condition")
    if any(not S.Poly(F,x).LC().is_number for F in (p,g,f)):
        raise ArithmeticError("unit lead")
    if not S.Poly((p*g).subs({t:1,y:0}),x).is_sqf:
        raise ArithmeticError("generic reduction")
    T = S.Rational(1,10) if r==5 else S.Integer(1)
    a = 2 if r==5 else 3
    X = S.Symbol("X")
    poly = S.Poly(E(p.subs({x:z**a*X,t:T*z**r})/z**(a*r)),X,z)
    if poly.eval({X:1,z:0}) or not poly.diff(X).eval({X:1,z:0}):
        raise ArithmeticError("not simple")
    # Lift the simple root one digit at a time.
    R,u = S.polys.rings.ring("u",S.QQ)
    w = R.one
    starts = {a:a}
    for i in range(1,4*r+1):
        val = sum(v*w**j*u**k for (j,k),v in poly.rep.to_dict().items())
        coeff = -val.get((i,),R.domain.zero)/R.domain.convert(poly.diff(X).eval({X:1,z:0}))
        w += coeff*u**i
        if coeff:
            starts.setdefault((i+a)%r,i+a)
        if len(starts)==r:
            break
    if len(starts)!=r:
        raise ArithmeticError("missing Fourier class")
    checks = None
    if pde:
        equations = residuals(*(S.Poly(F,x,y,t,domain=S.QQ) for F in (f,g)))
        if any(not v.is_zero for v in equations):
            raise ArithmeticError("PDE")
        checks = dict(bilinear_half=0,wave_y=0,wave_t=0)
    return dict(d=m+n-1,orders=[m,n],rate=r,root=str(p),time_unit=str(T),
                first_face=str(poly.as_expr()),normalized_center=str(w),
                classes=[starts[i] for i in range(r)],residuals=checks)


if __name__=="__main__":
    rows = []
    for r,first in ((5,False),(5,True),(7,False)):
        row = certificate(r,first=first)
        print(r,row["classes"],flush=True)
        rows.append(row)
    (ROOT/"wide.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf8")
