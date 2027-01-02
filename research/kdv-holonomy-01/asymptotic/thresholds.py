"""Exact square-slice calculation at the strengthened regular threshold."""
from fractions import Fraction as Q
from math import factorial as fac, prod, gcd
from pathlib import Path
import json

from covers import Poly, heat, inverse, starts, total
from modular_fields import verify

ROOT = Path(__file__).resolve().parent


def sheet(l, s):
    """Return the last seed, core indices and reduced Laurent square root."""
    assert l>=2 and s in (1,2)
    I = [s+3*i for i in range(l-1)]
    A = I[-1]
    M = A+3
    r = A+M
    j = (r+s)//3
    assert 3*j==r+s and gcd(j,r)==1
    inv = inverse([[Q(2*a,a+b) for b in I] for a in I])
    sums = [sum(col) for col in zip(*inv)]

    def column(n):
        def C(b):
            return prod(Q(b-a,b+a) for a in I)
        terms = Poly({(b,k):v*C(b) for (b,k),v in heat(n).items() if C(b)})
        if (n+s)%3==0:
            for i,a in enumerate(I):
                power = i+n//3+1
                terms[-a,power] = sums[i]*Q(2*(-1)**(i+s)*fac(a)*fac(n),fac(power))
        return terms

    base,first,second = map(column,(M,M+s,M+2*s))
    assert base==Poly({(M,0):base[M,0]})
    c = -base[M,0]/first[-A,j]
    seed = {M:Q(1),M+s:c,M+2*s:Q(1)}
    assert first[M+s,0] and first[M+s-3,1] and second[0,l+s-1]
    step = (l+s-1)*r-j*M
    assert step==s*(r-1)//2 and gcd(step,r)==1
    return seed,I,total([base,first*c,second])


def receipt(l,s):
    seed,I,P = sheet(l,s)
    M = I[-1]+3
    r = 2*M-3
    j = (r+s)//3
    tau = 2*(sum(I)+M)
    wave = tau-M-1
    assert 6*(tau+wave)==(r+4)*(r+5)
    assert P.order(True)==M and P.order()==-I[-1]
    assert P.weight(j,r)==j*M
    live = starts(P,j,r)
    return dict(rank=l,initial=s,orbit=r,orders=[tau,wave],d=tau+wave-1,
                first_indices=live,c=str(seed[M+s]),eta=1,
                checks=verify(seed,I,max(live),j,r),
                sharp_by_large_split=(r>=32))


if __name__=="__main__":
    data = [receipt(l,s) for l in (2,3,4,7,8) for s in (1,2)]
    (ROOT/"thresholds.json").write_text(json.dumps(data,indent=2)+"\n",encoding="utf8")
    print([(row["d"],row["orbit"]) for row in data])
