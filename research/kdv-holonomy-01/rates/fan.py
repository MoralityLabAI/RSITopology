"""Exact two-axis optimization after monomialization of root and cofactor data."""
from fractions import Fraction as Q
from itertools import combinations


def dot(form, ray):
    return sum(a*b for a,b in zip(form, ray))


def rays(forms):
    # B = max of pole orders and zero. Refine until it is linear per sector.
    yield (1,0)
    yield (0,1)
    for (a,b),(c,d) in combinations([*forms,(0,0)],2):
        if (a-c)*(b-d)<0:
            yield (abs(b-d),abs(a-c))


def bounds(costs, contact, modes):
    """One chart, residue class of the arc orders and ordered pair of roots.

    The first order in each live Fourier class and the cross-contact are
    rational linear forms. Any identically absent class must be omitted.
    """
    best = (Q(0),None)
    for ray in rays(costs):
        B = max(0,*(dot(c,ray) for c in costs))
        b = dot(contact,ray)
        if b<0 or b>B or any(dot(m,ray)<0 for m in modes):
            raise ValueError("inconsistent orders")
        if B:
            V = sum(max(0,b-dot(m,ray)) for m in modes)
            if Q(V,B)>best[0]:
                best = (Q(V,B),ray)
    return best


def bound(d):
    """Largest orbit surviving the indicial test and the 07 regular-arc bound."""
    n = d+1
    r = max(f for f in range(1,n//2+1)
            if max(0,4*f-n)**2 <= (6 if f%3==0 else 2)*n)
    return min(r,n//2-int(d!=4))


def interval(d):
    """Analytic enclosure of the regular-arc supremum, without elimination."""
    if d<3:
        raise ValueError("d >= 3")
    known = {3:1,4:2,5:Q(3,2),6:1,11:3,12:3,13:3,14:5,17:5}
    if d in known:
        return known[d],known[d]
    if d in (15,16):
        return 3, 5 if d==15 else 4
    lo = 3
    if d==21 or (d>=28 and d!=31):
        lo = 7
    # For each rank the first permissible extra wave order is positive.
    from math import isqrt
    l = (1+isqrt(1+6*d))//6
    if l>=2 and d+1-2*l*(3*l-1) in range(0,3*l,3):
        l -= 1
    if l>=2:
        lo = max(lo,6*l-7)
    return lo,bound(d)
