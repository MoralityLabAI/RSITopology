"""Fixed rational waves, entire PDE checks and primitive-germ depth receipts."""
from pathlib import Path
import sys
import json
import sympy as S

ROOT = Path(__file__).resolve().parent
sys.path[:0] = [str(ROOT.parent/p) for p in ("higher", "newton", "resolution")]
from families import staircase, heat, verify, x, y, t
from polygon import predict, walk, h
from audit import check_branch


def require(condition, message):
    if not condition:
        raise ArithmeticError(message)


def first_jet(f, g):
    p = f*g
    q = f*g.diff(x)-g*f.diff(x)
    return predict(*[S.cancel(v) for v in (p, q)])


def depth(row):
    top, = row["tree"]["children"]
    require(top["chart"] == "x" and row["tree"]["common"] == str(x**top["incoming"]),
            "expected one finite hole at zero")
    # For a unit leading coefficient in P, reduction modulo P is integral.
    # The unique inverse of Q mod P of degree < deg P certifies minimality.
    p = S.Poly(S.sympify(row["pair"][0]), x)
    require(p.LC().subs(h, 0) != 0, "need a unit leading coefficient")
    info = check_branch(row, top)
    v = S.Poly(S.sympify(info["V"]), x)
    require(v.degree() < p.degree(), "cofactor not reduced")
    require(any(S.cancel(c).subs(h, 0).is_nonzero for c in v.all_coeffs()),
            "minimality witness absent")
    d, B, H = (info[k] for k in ("multiplicity", "B", "depth"))
    new = 1+max(1, d-1)*(B-1)
    require(H <= new <= info["bound"], "depth violation")
    info.update(jet_bound=new, old_equality=H == info["bound"],
                positive_depth=max(path.count(".") for path, node, _ in walk(row["tree"])
                                   if node["flux"]),
                positive_zooms=sum(n["copies"] for _, n, _ in walk(top) if n["flux"]))
    return dict(**info, **row)


def cubic(B, moving=False):
    """Fixed adjoint heat KP. Local x is measured from 1 or the exact center."""
    a = 1/(1-h)
    shift = a if moving else 1
    f = x**3-6*x*y+6*t
    F = f.subs({x:x+shift, y:a**2/2, t:(2*a**3+h**B)/6})
    require(S.cancel(F-((x+shift-a)**2*(x+shift+2*a)+h**B)) == 0, "factorization")
    require(S.cancel(S.discriminant(S.cancel(F), x)+27*h**B*(4*a**3+h**B)) == 0,
            "discriminant")
    data = depth(first_jet(S.cancel((1-h)**3*F), S.Integer(1)))
    require((data["B"], data["depth"], data["multiplicity"]) == (B, 1 if moving else B, 1),
            "cubic bound")
    return data


def study():
    records = {}
    def wave(name, f, g):
        records[name] = dict(tau=str(f), numerator=str(g), residuals=verify(name,f,g), arcs={})
        return records[name]["arcs"]

    arcs = wave("kp_cubic", x**3-6*x*y+6*t, S.Integer(1))
    for B in (1, 2, 3, 5, 8, 13):
        arcs[f"fixed_{B}"] = cubic(B)
    arcs["moving_8"] = cubic(8, True)

    f = x**2+2*y
    arcs = wave("kp_quadratic", f, 2*x)
    arcs["y=h/2"] = depth(first_jet(f.subs(y,h/2), 2*x))

    f = S.expand(24*heat(4))
    g = S.expand(f-x*f.diff(x))
    arcs = wave("kp_quartic", f, g)
    sub = {y:0,t:h/12}
    arcs["y=0,t=h/12"] = depth(first_jet(f.subs(sub),g.subs(sub)))

    for n in range(2,6):
        f, g = staircase(n), staircase(n-1)
        arcs = wave("kdv"+str(n), f, g)
        data = depth(first_jet(f.subs(t,h/3), g.subs(t,h/3)))
        require(data["depth"] == 2 and data["multiplicity"] == n*n-1, "KdV prediction")
        arcs["t=h/3"] = data
    return records


if __name__ == "__main__":
    rows = study()
    print("wave arc d B H old_bound jet_bound")
    for name, row in rows.items():
        for path, record in row["arcs"].items():
            print(name, path, *(record[k] for k in ("multiplicity","B","depth","bound","jet_bound")))
    (ROOT/"collisions.json").write_text(json.dumps(rows, indent=2)+"\n", encoding="utf8")
