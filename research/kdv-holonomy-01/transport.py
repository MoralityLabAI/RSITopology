"""Fixed-metric projected transport and explicit admission gates. No accelerators."""
from dataclasses import dataclass
import math
import numpy as np
from mpmath import mp

FLOOR = 0.95
SUPPORT = 1e-10
TAU = 2 * math.pi


@dataclass(frozen=True)
class Circle:
    family: str
    scale: str = "1"
    radius: str = "0.35"
    center: str = "1"
    ell: str = "1"
    time: str = "0"

    def jet(self, z, cast=float):
        """z = exp(i theta). Return homogeneous jet v and theta derivative.

        Cubic and KP circles are specified in units of the pole scale s.
        Evaluate the KP shear in physical coordinates to expose cancellation.
        """
        s, r, c, l, t = map(cast, (self.scale, self.radius, self.center, self.ell, self.time))
        if l <= 0 or r <= 0 or s <= 0:
            raise ValueError("positive length, radius and scale required")
        x, dx = s*(c+r*z), 1j*s*r*z
        if self.family == "stationary":
            return (x, -l+0*z), (dx, 0*z)
        if self.family == "cubic":
            f, fx, fxx, a = x**3-s**3, 3*x*x, 6*x, 0
        elif self.family == "kp":
            a = 1
            y = -3*t-s*s/2
            physical = x-2*y-3*t
            x = physical+2*y+3*t
            f, fx, fxx = x*x+2*(y+3*t), 2*x, 2
        else:
            raise ValueError(self.family)
        return ((x*f, l*((1+a*x)*f-x*fx)),
                (dx*(f+x*fx), l*dx*(a*f+a*x*fx-x*fxx)))

    def clearance(self):
        s, r, c = float(self.scale), float(self.radius), float(self.center)
        poles = {"stationary":[0], "cubic":np.exp(1j*TAU*np.arange(3)/3),
                 "kp":[-1, 1]}[self.family]
        return s*min(abs(abs(c-p)-r) for p in poles)

    def condition(self):
        """Scale estimate for loss of coordinate digits, NOT a rigorous error bound."""
        s, t = float(self.scale), abs(float(self.time))
        return max(1., s/self.clearance(), 6*t/s**2 if self.family == "kp" else 1.)

    def frames(self, count):
        if count < 3 or self.clearance() <= 0:
            raise ValueError("bad mesh or pole on path")
        z = np.exp(1j*TAU*np.arange(count)/count)
        v = np.stack(self.jet(z)[0], axis=-1)
        norm = np.linalg.norm(v, axis=-1)
        if (not np.isfinite(norm).all() or norm.min() <= SUPPORT*norm.max()
                or self.condition()*np.finfo(float).eps > SUPPORT):
            raise ValueError("insufficient support or coordinate precision")
        return v / norm[:, None]

    def stationary_phase(self):
        if self.family != "stationary":
            raise ValueError(self.family)
        l = float(self.ell)
        c, r = [float(k)*float(self.scale) for k in (self.center, self.radius)]
        return -math.pi*(1+(r*r-l*l-c*c)/math.sqrt((l*l+(c+r)**2)*(l*l+(c-r)**2)))


def realify(n):
    return np.stack([np.concatenate([b.real, b.imag], axis=-1) for b in (n, 1j*n)], axis=-1)


def lineage(frames, floor=FLOOR, support=SUPPORT):
    """Admit or abstain on a prescribed cyclic list. No rank truncation."""
    if len(frames) < 3:
        return {"status":"no_cycle"}
    if len({b.shape for b in frames}) != 1:
        return {"status":"rank_or_ambient_mismatch"}
    B = np.asarray(frames)
    if B.ndim != 3 or B.shape[1] < B.shape[2] or not B.shape[2] or not np.isfinite(B).all():
        return {"status":"invalid_support"}
    if not 0 < floor <= 1 or not 0 < support < 1:
        raise ValueError("invalid thresholds")
    u, s, vh = np.linalg.svd(B, full_matrices=False)
    ratio = float(s.min()/s.max()) if s.max() else 0.
    result = dict(rank=B.shape[2], nodes=len(B), support_ratio=ratio)
    if ratio < support:
        return dict(result, status="unsupported")
    Q = u @ vh
    M = np.roll(Q, -1, axis=0).conj().transpose(0, 2, 1) @ Q
    left, sig, right = np.linalg.svd(M)
    retention = float(min(1., sig.min()**2))
    result.update(retention=retention, edge_max_condition=float(np.max(
        sig[:,0]/np.maximum(sig[:,-1], np.finfo(float).tiny))))
    if retention < floor:
        return dict(result, status="broken_cycle")
    H = np.eye(B.shape[2], dtype=B.dtype)
    for edge in left @ right:
        H = edge @ H
    error = float(np.linalg.norm(H.conj().T@H-np.eye(len(H)), 2))
    if error > 1e-9:
        return dict(result, status="nonunitary", unitary_error=error)
    eig = np.linalg.eigvals(H)
    return dict(result, status="admitted", H=H, unitary_error=error,
                eigenphases=sorted(float(p) for p in np.angle(eig)),
                det_real=float(np.linalg.det(H).real),
                loss=float(1-np.trace(H).real/len(H)))


def phase(n, method):
    """Estimate signed phase from a periodic smooth gauge. Polar is gauge covariant."""
    h = TAU/len(n)
    if method == "polar":
        M = np.sum(np.roll(n,-1,axis=0).conj()*n, axis=1)
        if np.min(abs(M))**2 < FLOOR:
            raise ValueError("broken cycle")
        return float(np.angle(np.prod(M/abs(M))))
    if method == "centered":
        dn = (np.roll(n,-1,axis=0)-np.roll(n,1,axis=0))/(2*h)
    elif method == "fourier":
        k = np.fft.fftfreq(len(n), 1/len(n))
        if len(n)%2 == 0:
            k[len(n)//2] = 0
        dn = np.fft.ifft(1j*k[:,None]*np.fft.fft(n, axis=0), axis=0)
    else:
        raise ValueError(method)
    return float(np.angle(np.exp(-1j*h*np.vdot(n,dn).imag)))


def distance(a, b):
    return float(abs(np.exp(1j*a)-np.exp(1j*b)))


def fine(circle, count, digits, polar=False):
    """Arbitrary precision, analytic derivatives or independent discrete product."""
    if circle.clearance() <= 0 or count < 3:
        raise ValueError("invalid contour")
    with mp.workdps(digits):
        total, first, prev, retention = mp.mpf(0), None, None, mp.mpf(1)
        for j in range(count+int(polar)):
            z = mp.expjpi(mp.mpf(2*j)/count)
            v, dv = circle.jet(z, mp.mpf)
            norm2 = abs(v[0])**2+abs(v[1])**2
            if not norm2:
                raise ValueError("zero jet")
            if polar:
                cur = tuple(b/mp.sqrt(norm2) for b in v) if j != count else first
                if j == 0:
                    first = cur
                else:
                    overlap = mp.fdot(prev, cur, conjugate=True)
                    retention = min(retention, abs(overlap)**2)
                    total += mp.arg(overlap)
                prev = cur
            else:
                total -= mp.im(mp.fdot(dv, v, conjugate=True))/norm2
        if polar and retention < FLOOR:
            raise ValueError("broken cycle")
        if not polar:
            total *= 2*mp.pi/count
        return mp.arg(mp.expj(total))


def reference(circle, tol="1e-24"):
    """Require stability after increasing both precision and resolution."""
    with mp.workdps(90):
        digits = max(36, int(math.ceil(math.log10(circle.condition())))-int(mp.log10(mp.mpf(tol)))+12)
        if digits > 74:
            raise ArithmeticError("reference precision budget exceeded")
        prev = fine(circle, 32, digits)
        for count in (64,128,256,512,1024,2048,4096):
            value = fine(circle,count,digits)
            discrepancy = abs(mp.expj(value)-mp.expj(prev))
            if discrepancy < mp.mpf(tol):
                higher = fine(circle,count,digits+16)
                check = abs(mp.expj(higher)-mp.expj(value))
                if check < mp.mpf(tol):
                    return dict(phase=mp.nstr(higher,32), nodes=count, digits=digits+16,
                                mesh_delta=float(discrepancy), precision_delta=float(check))
            prev = value
    raise ArithmeticError("failed to converge")
