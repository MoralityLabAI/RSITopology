"""Moving logarithmic cuts in the original wave coordinates, CPU only."""
from fractions import Fraction
import json
from math import ceil
import mpmath as mp
from audit import ROOT
from check_flux import roots, evaluate, power, parameters, rational, poly, h, shifted, integrate, walk


def trial(row, k, p, extra=0):
    # Use one context for all comparisons, including very similar centers.
    span = max((Fraction(n["level"])-Fraction(n["center"][0][0]))*n["incoming"]
               for _,n,_ in walk(row["tree"]) if n["center"])
    digits = ceil(k*span)+60+extra
    with mp.workdps(digits):
        u = power(k, Fraction(1,row["M"]))
        pair = [[mp.polyval([rational(c) for c in poly(src,h)],u) for src in v]
                for v in parameters(row)]
        scale = k**p
        edges, groups, totals, disks = [], {}, {}, {}
        def read(c,r):
            return integrate(shifted(pair,c,r))[0]
        for path,n,parent in walk(row["tree"]):
            if parent is None:
                totals[path] = [float(row["degree"])]
                continue
            large = power(k,parent["level"])/scale
            small = power(k,n["level"])*scale
            if not 0 < small < large:
                raise ArithmeticError("overlapping cuts on one edge")
            totals[path] = [None]*n["copies"]
            for i,a in enumerate(roots(n["modulus"],digits)):
                center = sum((evaluate(v,a)*power(k,e) for e,v in n["center"]),mp.mpc(0))
                up = path.rsplit(".",1)[0]
                parent_idx = 0 if parent["copies"] == 1 else i
                siblings = groups.setdefault((up,parent_idx),[])
                if any(abs(z-center) <= r+large for z,r in siblings):
                    raise ArithmeticError("sibling disks intersect")
                siblings.append((center,large))
                if up != "0":
                    z,r = disks[up,parent_idx]
                    if abs(z-center)+large >= r:
                        raise ArithmeticError("child escapes the parent core")
                disks[path,i] = center,small
                inner,outer = read(center,small),read(center,large)
                totals[path][i] = inner
                totals[up][parent_idx] -= outer
                edges.append((inner,outer,n["incoming"]))
        error = max(abs(core-n["flux"]) for path,n,_ in walk(row["tree"]) for core in totals[path])
        return dict(k=k,log_power=p,edges=len(edges),digits=digits,
                    max_disk_error=max(max(abs(x-m),abs(y-m)) for x,y,m in edges),
                    max_core_error=error, min_gap_mass=min(y-x for x,y,_ in edges),
                    absolute_gap_sum=sum(abs(y-x) for x,y,_ in edges),
                    signed_gap_sum=sum(y-x for x,y,_ in edges),
                    captured=sum(map(sum,totals.values())))


def measure():
    cases = json.loads((ROOT.parent/"newton"/"predictions.json").read_text())["cases"]
    results = {}
    for name,p in (("six",1),("nested_17_8",3)):
        results[name] = []
        for k in (128,192,256,384):
            a = trial(cases[name],k,p)
            b = trial(cases[name],k,p,32)
            gap = max(abs(a[key]-b[key]) for key in a if key!="digits")
            if gap > 1e-10:
                raise ArithmeticError("precision retry disagrees")
            b["precision_gap"] = gap
            results[name].append(b)
            print(name,k,b["absolute_gap_sum"],b["captured"],flush=True)
    return results


if __name__ == "__main__":
    (ROOT/"necks.json").write_text(json.dumps(measure(),indent=2)+"\n",encoding="utf8")
