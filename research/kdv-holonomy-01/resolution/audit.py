"""Independent exact depth, denominator and Bezout audit of the 03 trees."""
from fractions import Fraction as Q
from math import lcm
from pathlib import Path
import json
import sys
import sympy as S

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent/"newton"))
from polygon import x, h, predict


def bezout(row, inverse=False):
    """Polynomial Bezout cofactors over Q(h), then clear their h-adic poles."""
    p, q = map(S.sympify, row["pair"])
    if inverse:
        p, q = (S.expand(x**row["degree"]*v.subs(x, 1/x)) for v in (p, q))
    K = S.QQ.frac_field(h)
    P, R = (S.Poly(v, x, domain=K) for v in (p, q))
    u, v, g = P.gcdex(R)
    if g != P.one or u*P+v*R != P.one:
        raise ArithmeticError("unreduced pair")
    def val(c):
        return min(i for (i,) in S.Poly(c, h).monoms())
    k = max([0]+[val(b)-val(a) for r in (u,v) for c in r.all_coeffs() if c != 0
                 for a,b in [S.fraction(S.cancel(c))]])
    U,V = [S.cancel(h**k*r.as_expr()) for r in (u,v)]
    if S.cancel(U*p+V*q-h**k) != 0:
        raise ArithmeticError("invalid Bezout identity")
    return k, str(U), str(V)


def check_branch(row, top):
    """h=s^(1/M). Levels in file are s-orders. Internally use h-orders."""
    d = top["incoming"]
    B, U, V = bezout(row, top["chart"]=="1/x")
    bound = 1+d*(B-1)
    M = row["M"]
    count = 0
    def descend(node, before, charge, depth):
        nonlocal count
        count += node["copies"]
        b = Q(node["level"])*M
        m = node["incoming"]
        e = lcm(*[(M*Q(t)).denominator for t,_ in node["center"]])
        end = charge + (b-before)*m
        if not (e*m <= d and b > before and end <= B and depth <= bound):
            raise ArithmeticError((node["level"],e,m,end,B,depth,bound))
        # The proof uses an integer k <= e*before. Using its maximum
        # is a necessary check independent of the proof's choice of k.
        intercept = charge-before*m
        if depth-1+d > d*intercept + m + int(e*before):
            raise ArithmeticError("credit invariant")
        return max([depth]+[descend(c,b,end,depth+1) for c in node["children"]])
    depth = descend(top, Q(0), Q(0), 1)
    return dict(chart=top["chart"], multiplicity=d, B=B, bound=bound, depth=depth,
                nodes=count, U=U, V=V)


def audit():
    archive = json.loads((ROOT.parent/"newton"/"predictions.json").read_text("utf8"))
    physical = {}
    for name, row in archive["cases"].items():
        fresh = predict(*map(S.sympify, row["pair"]), row["M"])
        if fresh["tree"] != row["tree"]:
            raise ArithmeticError("tree changed")
        physical[name] = [check_branch(row, top) for top in row["tree"]["children"]]
    witnesses = []
    for d in (1,2,3,4,5,6):
        for B in (1,2,3,5):
            row = predict(x**d-h*(1+x)**d, h**B)
            top, = row["tree"]["children"]
            report = check_branch(row, top)
            if not (report["B"] == B and report["depth"] == report["bound"] == 1+d*(B-1)):
                raise ArithmeticError(report)
            witnesses.append(report)
    return dict(paths=physical,sharp=witnesses)


if __name__ == "__main__":
    out = audit()
    for key, rows in out["paths"].items():
        print(key, [(r["multiplicity"],r["B"],r["depth"],r["bound"]) for r in rows])
    print(len(out["sharp"]), "sharp cases")
    (ROOT/"depth.json").write_text(json.dumps(out,indent=2)+"\n",encoding="utf8")
