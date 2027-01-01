"""Exact CPU audit for the half-depth theorem. No numerical root fitting."""
from fractions import Fraction as Q
import hashlib
import json
from pathlib import Path
import sys

import sympy as S

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent/"physical"))
from collisions import depth, first_jet, h, require, t, verify, x, y
from families import heat
from polygon import walk


def universal_jet():
    """Clear denominators for arbitrary f_y=-f_xx, f_t=f_xxx using free f_j."""
    a = S.symbols("a:8")
    f = a[0]
    def D(p, j, shift=1):
        # Numerator for a derivative of p/f^j with denominator f^(j+1).
        p = S.sympify(p)
        require(not any(p.has(z) for z in a[-shift:]), "jet truncated")
        dp = sum(p.diff(z)*a[i+shift] for i,z in enumerate(a[:-shift]))
        return S.expand((-1 if shift == 2 else 1)*(f*dp-j*p*a[shift]))
    u = 2*D(a[1],1)
    w = 2*D(a[1],1,2)
    ux = D(u,2)
    v = D(1,1)
    vxx = D(v,2)
    checks = {
        "bilinear_half": f*a[4]-4*a[1]*a[3]+3*a[2]**2
                         -4*D(a[1],1,3)+3*D(-a[2],1,2),
        "integrated_KP": 4*f**2*D(u,2,3)-6*u*ux-D(D(ux,3),4)-3*f**2*D(w,2,2),
        "potential": D(w,2)-D(u,2,2),
        "wave_y": f*D(1,1,2)-vxx-u,
        "wave_t": 4*f**2*D(1,1,3)-4*D(vxx,3)-6*u*v-3*(ux+f*w),
    }
    for name, residual in checks.items():
        require(S.Poly(residual,*a).is_zero, name)
    return {name:0 for name in checks}


def extend(seed):
    """The label h is frozen when differentiating the solution in x,y,t."""
    f = sum(c*S.factorial(j)*heat(j).subs(y,-y)
            for (j,),c in S.Poly(seed,x).terms()).expand()
    require(S.expand(f.subs({y:0,t:0})-seed)==0, "Cauchy data")
    require(S.expand(f.diff(y)+f.diff(x,2))==0, "adjoint heat")
    require(S.expand(f.diff(t)-f.diff(x,3))==0, "time")
    # The leading coefficient in x of f is independent of y,t.
    # The ratio f_y/f is nonconstant in x for every degree >= 2.
    require(f.diff(y) != 0 and S.degree(f.diff(y),x) < S.degree(f,x), "transversality")
    return f


def trace(P, expected_d):
    row = depth(first_jet(P,S.Integer(1)))
    d, B = row["multiplicity"],row["B"]
    require(d==expected_d and d>=3, "multiplicity")
    K = (d+1)//2
    upper = 1 if B == 1 else 2+K*(B-2)
    require(row["depth"]<=upper and (B==1 or upper<row["jet_bound"]), "strict bound")
    table = []
    for path,n,parent in walk(row["tree"]):
        if parent is None:
            costs = {path:Q(0)}
            continue
        prior = path.rsplit(".",1)[0]
        b = Q(n["level"])
        costs[path] = costs[prior]+n["incoming"]*(b-Q(parent["level"]))
        table.append([path,str(b),n["incoming"],n["copies"],n["flux"],str(costs[path])])
    require(sum(r[3]*r[4] for r in table)==d, "flux")
    # Include a compact fingerprint of cofactors recomputed and checked by depth().
    digest = hashlib.sha256(json.dumps([row["U"],row["V"]]).encode()).hexdigest()
    return dict(d=d,K=K,B=B,H=row["depth"],bound05=row["jet_bound"],bound06=upper,
                largest_cost=str(max(costs.values())),edges=table,cofactor_sha256=digest)


def moduli(K,l,r):
    F = x**K-h*(1+x)**K
    R = F**2+h**(l+2)
    P = x**r*R
    f = extend(P)
    row = trace(P,2*K-1+r)
    require(row["B"]==l+3+r, "minimal exponent")
    require(row["H"]==K*l+2, "chain length")
    require(Q(row["largest_cost"])==l+2+Q(r,K), "contact cap")
    require(S.gcd(S.Poly(P,x,h),S.Poly(P.diff(x),x,h)).degree(x)==0, "generic collision")
    return dict(K=K,l=l,r=r,tau=str(f),**{k:v for k,v in row.items() if k!="K"})


def tangent_quartic():
    """One fixed transverse KP solution. Verify the selected branch over Q(sqrt(2))."""
    Y,w = S.symbols("Y w")
    beta = (S.sqrt(2)-1)/2
    f = extend(x**4)
    # X=x/a. W and q are the pair after removing a^4 and a^3 respectively.
    W = f.subs({y:Y,t:Y-S.Rational(1,6)}).expand()
    q = -W.diff(x)
    require(S.expand(q+4*(x-1)*(x**2+x+1-6*Y))==0, "critical roots")
    require(S.expand(W.subs(x,1)-3*(4*Y**2+4*Y-1))==0,"near double root")
    q0 = q.subs(Y,beta)
    require(S.simplify(S.discriminant(q0,x))!=0, "multiple critical point")
    require(S.Poly(W.subs(Y,beta),x,extension=True).gcd(
                S.Poly(q0,x,extension=True)).monic().as_expr()==x-1, "second double root")

    u,v,g = S.gcdex(W,q,x)
    require(g==1 and S.cancel(u*W+v*q-1)==0,"scaled Bezout")
    divisor = S.Poly(4*Y**2+4*Y-1,Y,domain=S.QQ)
    def order(c):
        require(c != 0, 'unexpected zero inverse coefficient')
        def multiplicity(poly):
            p = S.Poly(poly,Y,domain=S.QQ)
            m = 0
            while p.rem(divisor).is_zero:
                p = p.exquo(divisor)
                m += 1
            return m
        top,bot = S.fraction(S.cancel(c))
        return multiplicity(top)-multiplicity(bot)
    orders = [[order(c) for c in S.Poly(i,x).all_coeffs()] for i in (u,v)]
    require(len(orders[0])==3 and len(orders[1])==4 and orders[0][0]==-1
            and min(orders[0]+orders[1])==-1,"inverse pole")
    records = []
    for L in (5,7,11):
        # a=h/(1-h), y=a²Y, t=a³(Y-1/6). Work with scaled coordinates.
        exponent = max(shift+j-(L-4)*val for shift,vs in zip((4,3),orders)
                       for j,val in enumerate(reversed(vs)))
        require(exponent==L+2, "exponent")
        charts = []
        for j in range(2,L-1):
            X = 1+h**(j-1)*((1-h)*w-1)

            def lead(expr,k):
                # Clear the unit denominator of Y=beta+(h/(1-h))^(L-4).
                coeffs = S.Poly(expr.subs(x,X),Y)
                num = beta*(1-h)**(L-4)+h**(L-4)
                cleared = sum(c*num**i*(1-h)**((L-4)*(coeffs.degree()-i))
                              for (i,),c in coeffs.terms())
                terms = S.Poly(cleared.expand(),h)
                require(all(terms.nth(i)==0 for i in range(k)), "earlier edge")
                return terms.nth(k)
            pair = (lead(W,j-2), lead(q,j-1))
            expected = (12+24*beta if j==L-2 else 0, -12*(1-2*beta)*(w-1))
            require(all((a-b).expand()==0 for a,b in zip(pair,expected)),"quartic chart")
            charts.append([j,*map(str,pair)])
        records.append(dict(L=L,d=3,H=L-2,B=exponent,charts=charts))
    return dict(tau=str(f),Y="(sqrt(2)-1)/2 + a**(L-4)",a="h/(1-h)",
                coordinates="x=a*X, y=a**2*Y, t=a**3*(Y-1/6)",
                inverse_orders=orders,bezout=[str(S.factor(i)) for i in (u,v)],arcs=records)


def audit():
    out = dict(jet_residuals=universal_jet(), fixed=[], tangent=tangent_quartic(), moduli=[], one_edge=[])
    for N in (4,5,6):
        f = extend(x**N)
        checks = verify("kp",f,S.Integer(1))
        row = trace(f.subs({y:h,t:h}),N-1)
        out["fixed"].append(dict(tau=str(f),residuals=checks,arc="y=t=h",**row))
    for K in (2,3,4):
        for r in (0,1):
            for l in (1,3):
                out["moduli"].append(moduli(K,l,r))
            d = 2*K-1+r
            P = x**(d+1)-h
            extend(P)
            row = trace(P,d)
            require(row["H"]==row["B"]==1, "one-edge control")
            out["one_edge"].append(row)
    return out


if __name__ == "__main__":
    data = audit()
    for family in ("fixed","moduli","one_edge"):
        print(family,"d B H 05 06 cost")
        for row in data[family]:
            print(*(row[k] for k in ("d","B","H","bound05","bound06","largest_cost")))
    (ROOT/"sharpness.json").write_text(json.dumps(data,indent=2)+"\n",encoding="utf8")
