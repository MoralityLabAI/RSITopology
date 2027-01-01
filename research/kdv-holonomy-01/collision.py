"""Resolve the shrinking curvature regions on the s^2 scale."""
import argparse
from pathlib import Path
import numpy as np
import sympy as sy
from mpmath import mp
from experiment import load_pinned, save, brief, PIN
from transport import TAU, FLOOR, Circle, lineage, phase, realify, distance, reference


def algebra(m):
    a = 3-m
    x,s,z,w = sy.symbols("x s z w")
    P = x*(x**m-s**m)
    Q = a*P-(m-1)*x**m-s**m
    relation = (m-1)*z**m+1
    def leading(v):
        poly = sy.expand(v.subs(x,s*z+s**2*w))
        for j in range(m+1):
            if sy.rem(poly.coeff(s,j),relation,z)!=0:
                raise ArithmeticError("unexpected term")
        return sy.rem(poly.coeff(s,m+1),relation,z)
    slope = (m-1)**2*z**(m-2)
    if sy.rem(leading(Q)-(a+slope*w)*leading(P),relation,z)!=0:
        raise ArithmeticError("wrong zoom")
    def deg(p,q):
        g = sy.gcd(p,q,x)
        return int(max(sy.degree(p,x),sy.degree(q,x))-sy.degree(g,x))
    return dict(P=str(P),Q=str(Q),gcd=str(sy.gcd(P,Q,x)),
                collision_gcd=str(sy.gcd(P.subs(s,0),Q.subs(s,0),x)),
                degree=deg(P,Q),collision_degree=deg(P.subs(s,0),Q.subs(s,0)),
                root_equation=str(relation),leading_P=str(leading(P)),
                leading_Q=str(leading(Q)),slope=str(slope))


def zoom(m,j,s,N):
    """Float64, factored local evaluation without subtracting leading powers."""
    z = np.exp(1j*np.pi*(2*j+1)/m)/(m-1)**(1/m)
    d = (m-1)**2*z**(m-2)
    a = 3-m
    w = -a/d + np.exp(1j*TAU*np.arange(N)/N)/(2*abs(d))
    Z = z+s*w
    P = Z*(Z**m-1)
    D = -(m-1)*sum(Z**(m-1-i)*z**i for i in range(m))
    Q = a*P+w*D
    v = np.stack([P,Q],axis=1)
    norms = np.linalg.norm(v,axis=1)
    if norms.min() < 1e-10*norms.max():
        raise ValueError("zero jet")
    return v/norms[:,None]


def direct(m,j,exponent,N,precision):
    """Direct unscaled pair and its derivative in higher precision."""
    with mp.workdps(precision):
        s = mp.mpf(10)**(-exponent)
        z = mp.expjpi(mp.mpf(2*j+1)/m)/mp.root(m-1,m)
        d = (m-1)**2*z**(m-2)
        a = 3-m
        R = 1/(2*abs(d))
        poles = [s*mp.expjpi(mp.mpf(2*k)/m) for k in range(m)]
        center = s*z-s*s*a/d
        clearance = min(abs(center-p) for p in poles)-s*s*R
        if clearance <= 0:
            raise ArithmeticError("enclosed pole")
        total = 0
        for k in range(N):
            u = s*s*R*mp.expjpi(mp.mpf(2*k)/N)
            x, dx = center+u, 1j*u
            P = x*(x**m-s**m)
            Q = a*P-(m-1)*x**m-s**m
            dP = ((m+1)*x**m-s**m)*dx
            dQ = a*dP-m*(m-1)*x**(m-1)*dx
            total += mp.im(mp.conj(P)*dP+mp.conj(Q)*dQ)/(abs(P)**2+abs(Q)**2)
        return -2*mp.pi*total/N, float(clearance)


def resolve(repo=None):
    if repo:
        hol = load_pinned(repo,"holonomy")
        graph = load_pinned(repo,"bifiltration")
    rows,parity = [],[]
    for m in (2,3):
        for j in range(m):
            for exponent in (1,2,3,5,8,12):
                n = zoom(m,j,10.**(-exponent),512)
                B = realify(n)
                result = lineage(B)
                if result["status"]!="admitted":
                    raise ValueError("broken zoom")
                digits = 36+exponent
                with mp.workdps(digits+20):
                    lo,_ = direct(m,j,exponent,64,digits)
                    hi,clear = direct(m,j,exponent,128,digits+16)
                    delta = abs(mp.expj(lo)-mp.expj(hi))
                    if delta>mp.mpf("1e-23"):
                        raise ArithmeticError((exponent,delta))
                    row = dict(m=m,sheet=j,scale_exponent=exponent,clearance=clear,
                               digits=digits+16,reference=mp.nstr(hi,32),
                               refinement=float(delta),limit_error=float(abs(mp.expj(hi)-mp.expjpi(mp.mpf(-2)/5))),
                               fourier_error=distance(float(hi),phase(n,"fourier")),
                               polar_error=distance(float(hi),phase(n,"polar")),
                               **brief(result))
                    if row["fourier_error"]>1e-12 or row["polar_error"]>1e-4:
                        raise ArithmeticError(row)
                    rows.append(row)
                if repo:
                    ids = [str(i) for i in range(len(B))]
                    edges = []
                    for i,v in enumerate(B):
                        _,sv = hol.procrustes_transport(B[i-1],v)
                        edges.append(graph.BifiltrationEdge(ids[i],ids[i-1],ids[i],float(min(sv)**2)))
                    gate = graph.build_lineage_holonomy_bifiltration(edges=edges,lineage_floor=FLOOR,
                        registered_nodes=ids,loops=[graph.BifiltrationLoop("zoom",tuple(ids))])
                    if not gate.admitted_loop_ids:
                        raise ArithmeticError("pin refused a cycle")
                    err = float(np.linalg.norm(result["H"]-hol.loop_holonomy(B).matrix,2))
                    if err>1e-10:
                        raise ArithmeticError("pin mismatch")
                    parity.append(dict(m=m,sheet=j,scale_exponent=exponent,beta_1=gate.beta_1,error=err))
    if repo:
        save("zoom_pinned.json",dict(pin=PIN,rows=parity))
    pole = {name:{i:reference(Circle(name,"1e-"+str(i)),tol="1e-35")
                  for i in (1,2,3,5,8,12)} for name in ("cubic","kp")}
    save("collision.json",dict(exact={m:algebra(m) for m in (2,3)},rows=rows,
                               pole_circles=pole))
    print("Checked",len(rows),"zoomed circles. Max Fourier error",max(r["fourier_error"] for r in rows))


if __name__=="__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--rsit",type=Path)
    resolve(parser.parse_args().rsit)
