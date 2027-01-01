"""Make exact predictions without importing the measurement code."""
import json
from pathlib import Path
import sys
import sympy as S

from polygon import x, h, predict, spectrum

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent/"higher"))
from families import y, t, heat, staircase, verify


def experiments():
    f = S.expand(24*heat(4))
    g = S.diff(f, x)
    seeds = {"kdv2": (staircase(2), staircase(1)),
             "kdv3": (staircase(3), staircase(2)),
             "kp": (f, g), "partner": (f, f-x*g)}
    checks = {name: verify(name, *seed) for name, seed in seeds.items()}
    paths = [("cubic", "kdv2", 1, h**3/3, 0, 0),
             ("six", "kdv3", 1, h**3/3, 0, 0),
             ("double", "kp", 1, h**3/12, 0, 2*h),
             ("simple", "kp", 1, h**3/12, h**2, 2*h),
             ("axial", "partner", 1, h**3/12, 0, 0)]
    for power in (S.Rational(17, 8), S.Rational(9, 4), S.Rational(5, 2), S.Integer(3), S.Integer(4)):
        M = int(power.q)
        paths.append(("nested_"+str(power).replace("/", "_"), "partner", M,
                      h**(3*M)/12, h**power.p, 0))
    rows = {}
    for label, seed, M, T, Y, shift in paths:
        F, G = [S.expand(v.subs({x: x+shift, t: T, y: Y})) for v in seeds[seed]]
        if S.gcd(F, S.diff(F, x)).has(x):
            raise ArithmeticError("generic multiple pole")
        row = predict(F*G, F*S.diff(G, x)-G*S.diff(F, x), M)
        row.update(seed=seed, t=str(T), y=str(Y), translation=str(shift),
                   F=str(F), G=str(G), spectrum=spectrum(row))
        rows[label] = row
    return dict(seeds={k: dict(f=str(v), g=str(w), checks=checks[k])
                       for k, (v, w) in seeds.items()}, cases=rows)


if __name__ == "__main__":
    data = experiments()
    for key, row in data["cases"].items():
        print(key, row["degree"], row["spectrum"])
    (ROOT/"predictions.json").write_text(json.dumps(data, indent=2)+"\n", encoding="utf8")
