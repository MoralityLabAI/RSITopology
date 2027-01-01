"""Measure the disks specified by a frozen Newton tree.

Use the original tau and wave, not the transformed series. Translate exactly
in x by a high-precision numerical center before doing angular quadrature.
"""
from functools import lru_cache
from math import comb, ceil
from fractions import Fraction
import json
from pathlib import Path
import mpmath as mp
import numpy as np
import sympy as S

from polygon import x, h, a, walk

ROOT = Path(__file__).resolve().parent
STEPS = (32, 64, 128, 256, 384)


@lru_cache(None)
def poly(src, var):
    return S.Poly(src, var, domain=S.QQ).all_coeffs()


def rational(q):
    return mp.mpf(int(q.p))/int(q.q)


def evaluate(src, z):
    return mp.polyval([rational(c) for c in poly(src, a)], z)


@lru_cache(None)
def roots(mod, digits):
    if mod is None:
        return (mp.mpc(0),)
    with mp.workdps(digits):
        coeff = [rational(c) for c in poly(mod, a)]
        result = mp.polyroots(coeff, maxsteps=300, extraprec=100)
        if max(abs(mp.polyval(coeff, z)) for z in result) > 10*mp.sqrt(mp.eps):
            raise ArithmeticError("inaccurate algebraic embedding")
        return tuple(sorted(result, key=lambda z: (mp.nint(z.real*10**12), z.imag)))


def parameters(row):
    F, G = [S.sympify(row[k]) for k in ("F", "G")]
    # Independent projective reduction via rational log differentiation.
    b = S.cancel(S.diff(G, x)/G - S.diff(F, x)/F)
    Q, P = S.fraction(b)
    return [[str(c) for c in S.Poly(v, x).all_coeffs()[::-1]] for v in (P, Q)]


def shifted(pair, center, radius):
    size = max(map(len, pair))
    out = [[sum(v[i]*comb(i, j)*center**(i-j) for i in range(j, len(v)))*radius**j
            for j in range(size)] for v in pair]
    mag = max(abs(z) for v in out for z in v)
    return np.array([[complex(z/mag) for z in v] for v in out])


def quadrature(pair, samples, phase=False):
    """Green boundary mean. Also compute a discrete polar product on request."""
    z = np.exp(2j*np.pi*np.arange(samples)/samples)
    V = np.polynomial.polynomial.polyval(z, pair.T)
    D = np.polynomial.polynomial.polyval(z, (pair*np.arange(pair.shape[1])).T)
    norm2 = np.sum(abs(V)**2, axis=0)
    if norm2.min() < 1e-20:
        raise ArithmeticError("near-zero boundary frame")
    mass = float(np.mean(np.sum((V.conj()*D).real, axis=0)/norm2))
    if not phase:
        return mass
    U = V/np.sqrt(norm2)
    overlaps = (np.roll(U.conj(), -1, axis=1)*U).sum(axis=0)
    if min(abs(overlaps)) < .98:
        raise ArithmeticError("insufficient polar resolution")
    product = np.prod(overlaps/abs(overlaps))
    return mass, float(abs(product-np.exp(-2j*np.pi*mass)))


def integrate(pair):
    last = quadrature(pair, 128)
    for n in (256, 512, 1024, 2048, 4096, 8192):
        now = quadrature(pair, n)
        if abs(now-last) < 1e-11:
            return now, abs(now-last), n
        last = now
    raise ArithmeticError("quadrature did not stabilize")


def power(k, exponent):
    u = Fraction(exponent)
    return mp.power(10, -k*mp.mpf(u.numerator)/u.denominator)


@lru_cache(None)
def face_poly(src):
    return [str(c) for c in S.Poly(src, x).all_coeffs()[::-1]]


def profile(node, alpha, k, slevel, center):
    """Three disks selected using the reduced face. Include its hole mass."""
    P, Q = [[evaluate(c, alpha) for c in face_poly(v)] for v in node["reduced"]]
    e = node["flux"]
    if len(P) == 1:
        P, Q = Q, P
    offset = -P[0]/P[1] if e == 1 else mp.mpc(0)
    ref = abs(Q[0]/P[-1])**(mp.mpf(1)/e)
    # For these paths all nonconstant faces with children have only a
    # hole at zero. Higher order common factors inside contribute full turns.
    if node["common"] != "1" and (S.sympify(node["common"]) != x**(node["incoming"]-e) or offset):
        raise ValueError("profile disk needs a general hole count")
    for factor in (mp.mpf(1)/4, mp.mpf(1), mp.mpf(4)):
        radius = ref*factor**(mp.mpf(1)/(2*e))
        target = integrate(shifted([P, Q], offset, radius))[0]+node["incoming"]-e
        yield center+offset*slevel, radius*slevel, target


def sample(node, parent, params, M, k, idx, digits):
    with mp.workdps(digits):
        alpha = roots(node["modulus"], digits)[idx]
        u = power(k, Fraction(1, M))
        pair = [[mp.polyval([rational(c) for c in poly(src, h)], u) for src in v]
                for v in params]
        shifts = [evaluate(c, alpha)*power(k, r) for r, c in node["center"]]
        center = sum(shifts, mp.mpc(0))
        level = Fraction(node["level"])
        radius = power(k, level)
        quality = []
        def read(z, r):
            data = shifted(pair, z, r)
            mass, err, n = integrate(data)
            quality.append((err, n))
            return mass, data
        if parent is None:
            # Known total on the compact sphere. Only non-root disks are sampled.
            incoming = float(node["incoming"])
        else:
            if node["chart"] != "x":
                raise ValueError("physical audit expects finite holes")
            middle = (level+Fraction(parent["level"]))/2
            incoming = read(center, power(k, middle))[0]
        masses, limits = [], []
        phase_error = None
        if node["flux"]:
            for z, r, target in profile(node, alpha, k, radius, center):
                mass, data = read(z, r)
                masses.append(mass)
                limits.append(target)
                if len(masses) == 1:
                    _, phase_error = quadrature(data, 4096, True)
        missed = None
        if node["flux"] and len(shifts) > 1:
            # Remove just the last Puiseux correction, keeping the very same disk.
            z, r, _ = list(profile(node, alpha, k, radius, center))[1]
            missed = read(z-shifts[-1], r)[0]
        return dict(incoming=incoming, measured=masses, target=limits, truncated=missed,
                    phase_chord=phase_error, doubling=max((q[0] for q in quality), default=0.),
                    samples=max((q[1] for q in quality), default=0))


def checked(node, parent, params, M, k, idx):
    span = Fraction(node["level"])-Fraction(node["center"][0][0]) if node["center"] else 0
    digits = 45+ceil(k*span*node["incoming"])
    first = sample(node, parent, params, M, k, idx, digits)
    second = sample(node, parent, params, M, k, idx, digits+32)
    def values(v):
        return [v["incoming"], *v["measured"], v["truncated"] or 0.]
    gap = max(abs(u-v) for u,v in zip(values(first), values(second)))
    if gap > 1e-10:
        raise ArithmeticError(("increase working precision", k, digits, gap, node["center"]))
    second.update(digits=digits+32, precision_gap=gap)
    return second


def measure(name, row, k):
    params = parameters(row)
    out = {}
    for path, node, parent in walk(row["tree"]):
        values = [checked(node, parent, params, row["M"], k, i) for i in range(node["copies"])]
        out[path] = dict(level=node["level"], flux=node["flux"], budget=node["incoming"],
                         copies=node["copies"], probes=values)
    for path, node, parent in walk(row["tree"]):
        rec = out[path]
        for i, b in enumerate(rec["probes"]):
            children = [out[path+"."+str(j)]["probes"] for j in range(len(node["children"]))]
            outgoing = sum(sum(v["incoming"] for v in group) if len(rec["probes"]) == 1
                           else group[i]["incoming"] for group in children)
            b["exclusive"] = b["incoming"]-outgoing
    return dict(name=name, k=k, nodes=out)


def errors(run):
    probes = [(node, p) for node in run["nodes"].values() for p in node["probes"]]
    return dict(edge=max(abs(p["incoming"]-n["budget"]) for n, p in probes),
                exclusive=max(abs(p["exclusive"]-n["flux"]) for n, p in probes),
                profile=max(abs(m-t) for _, p in probes for m,t in zip(p["measured"],p["target"])),
                polar=max(p["phase_chord"] or 0. for _, p in probes),
                precision=max(p["precision_gap"] for _, p in probes),
                doubling=max(p["doubling"] for _, p in probes))


if __name__ == "__main__":
    cases = json.loads((ROOT/"predictions.json").read_text())["cases"]
    runs = []
    for name, row in cases.items():
        for k in STEPS:
            run = measure(name, row, k)
            run["errors"] = errors(run)
            runs.append(run)
            if k in (STEPS[0], STEPS[-1]):
                print(name, k, *(f"{v:.3g}" for v in run["errors"].values()), flush=True)
    (ROOT/"measurements.json").write_text(json.dumps(runs, indent=1)+"\n", encoding="utf8")
