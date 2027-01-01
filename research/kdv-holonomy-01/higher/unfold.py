"""Break the KP4 symmetry along paths in a single transverse KP solution."""
import json
import numpy as np
import sympy as S
from mpmath import mp
from families import x, y, t, heat, ROOT
from measure import Local, Lens, coeffs


def expansion():
    F = (24*heat(4)).subs(t,S.Rational(1,12))
    G = S.diff(F,x)
    N = S.diff(G,x)*F-G**2
    D = G*F
    e,w = S.symbols("e w")
    num = S.Poly(S.expand(N.subs({x:1+e*w,y:-e**2/2})),e)
    den = S.Poly(S.expand(D.subs({x:1+e*w,y:-e**2/2})),e)
    assert num.nth(0)==num.nth(1)==0 and den.nth(0)==18
    assert S.expand(num.nth(2)/18)==2-2*w**2
    return F,G


def unfolding():
    F,G = expansion()
    result = []
    with mp.workdps(140):
        for p in (S.Rational(1,4),S.Rational(1,2),S.Rational(3,4)):
            rows = []
            for j in (16,24,32,40,48):
                s = S.Rational(1,10**j)
                delta = s**p
                f,g = (z.subs(y,-delta/2) for z in (F,G))
                co = coeffs(S.diff(g,x)*f-g**2)
                h = mp.mpf(10)**(-int(j*p/2))
                for sign in (-1,1):
                    c = mp.findroot(lambda z: mp.polyval(co[::-1],z),
                                    (1+sign*h*mp.mpf(".9"),1+sign*h*mp.mpf("1.1")),
                                    tol=mp.mpf("1e-130"))
                    if abs((c-1)/h-sign) > mp.mpf(".1"):
                        raise ArithmeticError("wrong branch")
                    obj = Local(Lens("unfolded","kp4",c,1),f,g)
                    obj.cap = min(obj.cap,float(h)/4)
                    r = obj.half_radius(10.**(-j),128)
                    ref = float(obj.unshifted(j,r,128))
                    if abs(ref-.5)>1e-10:
                        raise ArithmeticError("failed independent mass check")
                    rows.append(dict(log10_s=-j,sign=sign,offset=mp.nstr(c-1,24),
                                     physical_radius=r,reference_mass=ref))
            alpha = float(2-p/2)
            for sign in (-1,1):
                subset = [r for r in rows if r["sign"]==sign]
                power,pref = np.polyfit([r["log10_s"] for r in subset[-3:]],
                                        np.log10([r["physical_radius"] for r in subset[-3:]]),1)
                result.append(dict(p=str(p),branch=sign,predicted=alpha,slope=float(power),
                                   prefactor=float(10**pref),rows=subset))
                print(p,sign,alpha,power,10**pref)
    return result


if __name__=="__main__":
    (ROOT/"unfold.json").write_text(json.dumps(unfolding(),indent=2,allow_nan=False)+"\n",
                                   encoding="utf8")
