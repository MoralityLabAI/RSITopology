"""Measure physical radii by curvature mass. Exponents are withheld from the search."""
import json
import sys
from pathlib import Path
from dataclasses import dataclass
import numpy as np
import sympy as S
from mpmath import mp
from numpy.polynomial import polynomial as poly

from families import ROOT, families, x, rational_chart
sys.path.insert(0,str(ROOT.parent))
from transport import lineage, realify, phase, distance

LOGS = (6,9,12,15,18,21,24,27,30)


@dataclass
class Lens:
    label: str
    case: str
    center: complex
    order: int
    gap: int = 1
    metric: int = 1
    outer: bool = False


def lenses():
    return [
        Lens("KdV 6 simple","kdv3",mp.root(1+3j,3),1),
        Lens("KdV 6 double","kdv3",mp.mpf(0),2),
        Lens("KdV 21 double","kdv6",mp.mpf(0),2),
        Lens("KP 4 double","kp4",mp.mpf(1),2),
        Lens("KP 4 metric x4","kp4",mp.mpf(1),2,metric=4),
        Lens("KP 4 partner","kp4_partner",mp.mpf(0),4,outer=True),
        Lens("KdV 6 field","kdv3",mp.mpf(0),1,gap=2),
        Lens("KP family 5","exp5",mp.mpf(0),4),
        Lens("KP family 8","exp8",mp.mpf(0),7),
    ]


def coeffs(p):
    return [mp.mpf(int(c.p))/int(c.q) for c in S.Poly(p,x,domain=S.QQ).all_coeffs()[::-1]]


def translate(p,c):
    return [mp.fsum(p[k]*mp.binomial(k,j)*c**(k-j) for k in range(j,len(p)))
            for j in range(len(p))]


class Local:
    def __init__(self, lens, F, G):
        self.lens = lens
        if lens.gap == 2:
            # On a zero-energy KdV wave, psi_xx/psi = -u.
            N,D = S.fraction(S.cancel(-2*S.diff(S.diff(F,x)/F,x)))
        else:
            N,D = rational_chart(F,G)
        if lens.outer:
            N,D = D,N  # smooth reciprocal chart on the whole physical disk
        self.n,self.d = coeffs(N),coeffs(D)
        n,d = [translate(p,lens.center) for p in (self.n,self.d)]
        if not d[0] or not n[lens.order]:
            raise ArithmeticError("wrong chart")
        # Gauge-independent tolerance at nonrational centers. Unshifted
        # multiprecision evaluates the original functions without this cleanup.
        scale = d[0]
        n,d = ([v/scale for v in p] for p in (n,d))
        if lens.outer:
            if len(n)-1 != lens.order:
                raise ArithmeticError("incorrect degree at infinity")
        else:
            if max(map(abs,n[:lens.order])) > abs(d[0])*mp.mpf("1e-90"):
                raise ArithmeticError("wrong multiplicity")
            n[:lens.order] = [0]*lens.order
        self.N,self.D = [np.asarray(p,dtype=complex) for p in (n,d)]
        # Rouché/triangle margin guarantees the affine chart is holomorphic.
        # For the reciprocal partner D is a constant, even on large disks.
        self.cap = 1.
        if lens.outer:
            if len(d)!=1:
                raise ValueError("expected a global reciprocal chart")
        else:
            while sum(abs(d[j])*self.cap**j for j in range(1,len(d)))>abs(d[0])/2:
                self.cap /= 2

    def evaluate(self, s, radius, count):
        L = self.lens
        z = radius/s*np.exp((2j*np.pi/count)*np.arange(count))
        a = s/L.metric if L.outer else L.metric/s**L.gap
        p,q = poly.polyval(z,self.N),poly.polyval(z,self.D)
        b = a*p/q
        db = 1j*z*(a*poly.polyval(z,poly.polyder(self.N))-b*poly.polyval(z,poly.polyder(self.D)))/q
        mass = float(np.mean((b.conj()*db).imag/(1+abs(b)**2)))
        return mass,b

    def half_radius(self,s,count):
        """Bisection in log physical radius. No predicted radius enters the bracket."""
        lo,hi = -110.,np.log10(self.cap*(1. if self.lens.outer else s))
        target = self.lens.order/2
        if not (self.evaluate(s,10.**lo,count)[0] < target <
                self.evaluate(s,10.**hi,count)[0]):
            raise ArithmeticError("mass not bracketed")
        for _ in range(54):
            mid = (hi+lo)/2
            if self.evaluate(s,10.**mid,count)[0] < target:
                lo = mid
            else:
                hi = mid
        return 10.**((hi+lo)/2)

    def unshifted(self, scale, radius, count=128):
        """Unshifted polynomials evaluated directly, including the cancelling terms."""
        L = self.lens
        s = mp.mpf(10)**(-scale)
        a = s/L.metric if L.outer else L.metric/s**L.gap
        def pair(p,z):
            return mp.polyval(p[::-1],z,derivative=True)
        flux = []
        for j in range(count):
            dz = mp.mpf(radius)/s*mp.expjpi(mp.mpf(2*j)/count)
            z = L.center+dz
            n,dn = pair(self.n,z)
            d,dd = pair(self.d,z)
            b = a*n/d
            db = a*1j*dz*(dn*d-n*dd)/d**2
            flux.append(mp.im(mp.conj(b)*db)/(1+abs(b)**2))
        return mp.fsum(flux)/count


def ring(b, rng):
    frames = np.column_stack((np.ones(len(b)),b))/np.sqrt(1+abs(b)**2)[:,None]
    measured = lineage(realify(frames))
    if measured["status"]!="admitted":
        raise ArithmeticError("unsupported ring")
    phi = phase(frames,"polar")
    random = frames*np.exp(2j*np.pi*rng.random((len(b),1)))
    unitary = frames@np.array([[1,1j],[1j,1]])/np.sqrt(2)
    return dict(retention=measured["retention"],polar=phi,
                eigenphases=measured["eigenphases"],
                gauge_delta=distance(phi,phase(random,"polar")),
                unitary_delta=distance(phi,phase(unitary,"polar")),
                reverse_delta=distance(-phi,phase(frames[::-1],"polar")))


def run():
    rng = np.random.default_rng(20261231)
    data = []
    with mp.workdps(110):
        selected = {l.case for l in lenses()}
        pairs = {k:(f.subs(at),g.subs(at)) for k,f,g,at in families() if k in selected}
        for lens in lenses():
            obj = Local(lens,*pairs[lens.case])
            rows,rejected = [],[]
            for j in LOGS:
                s = 10.**(-j)
                upper = obj.cap*(1. if lens.outer else s)
                available = obj.evaluate(s,upper,128)[0]
                if available <= lens.order/2:
                    rejected.append(dict(log10_s=-j,cap=upper,mass_at_cap=available))
                    continue
                r1,r2 = [obj.half_radius(s,n) for n in (64,128)]
                ref = float(obj.unshifted(j,r2))
                m,b = obj.evaluate(s,r2,512)
                wrong = mp.nstr(obj.unshifted(j,mp.mpf(10)**(-2*j)),16)
                if (abs(r1/r2-1)>1e-10 or abs(ref-lens.order/2)>1e-10
                        or abs(m-ref)>1e-10):
                    raise AssertionError((lens.label,j,r1,r2,m,ref))
                rows.append(dict(log10_s=-j,physical_radius=r2,mesh_delta=abs(r1/r2-1),
                                 reference_mass=ref,mass_at_s2=wrong,**ring(b,rng)))
            # The slope and residuals use the same five smallest s for all lenses.
            if [r["log10_s"] for r in rows[-5:]] != [-j for j in LOGS[-5:]]:
                raise ValueError("insufficient bracketed radii")
            slope,intercept = np.polyfit([r["log10_s"] for r in rows[-5:]],
                                         np.log10([r["physical_radius"] for r in rows[-5:]]),1)
            expected = 1+(-1 if lens.outer else lens.gap)/lens.order
            data.append(dict(label=lens.label,case=lens.case,order=lens.order,metric=lens.metric,
                             scale_exponent=expected,slope=float(slope),
                             fitted_prefactor=float(10**intercept),rejected_brackets=rejected,rows=rows))
            print(lens.label, "slope", format(slope,".10f"),"mass at s^2",rows[-1]["mass_at_s2"])
    return data


if __name__=="__main__":
    (ROOT/"radii.json").write_text(json.dumps(run(),indent=2,allow_nan=False)+"\n",encoding="utf8")
