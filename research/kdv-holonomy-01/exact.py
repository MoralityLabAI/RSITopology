"""Algebraic certificates. All variables are formal, with denominators localized."""
import json
from pathlib import Path
import sympy as s

x, y, t, k, a = s.symbols("x y t k a")
X, Y = s.symbols("X Y")
cases = {
    "stationary": (x, 1, 0),
    "cubic": (x**3 - 3*t, x, 0),
    "kp": (X**2 + 2*Y, X, a),
}


def verify():
    rows = {}
    for name, (f, g, q) in cases.items():
        row = {}
        rows[name] = row
        if name == "kp":
            row["coordinates"] = ["X=x+2*a*y+3*a**2*t", "Y=y+3*a*t"]

        def d(expr, *args):
            if name != "kp":
                return s.diff(expr, *args)
            # Compute the pullback in independent coordinates to avoid expansion.
            for var, count in s.Derivative(expr, *args, evaluate=False).variable_count:
                vx, vy = {x:(1,0), y:(2*a,1), t:(3*a**2,3*a)}[var]
                for _ in range(count):
                    expr = vx*s.diff(expr,X) + vy*s.diff(expr,Y)
            return expr

        def zero(label, expr):
            z = s.cancel(expr)
            if z != 0:
                raise ArithmeticError((name, label, z))
            row[label] = str(z)

        def logder(v):
            return s.cancel(2*d(d(f, x)/f, v))

        u, w = logder(x), logder(y)
        for label, expr in [("tau", f), ("u", u), ("w", w),
                            ("discriminant", s.discriminant(f, X if name == "kp" else x)),
                            ("zero_numerator", u.as_numer_denom()[0])]:
            row[label] = str(s.factor(expr))
        zero("Hirota_half", f*d(f,x,4)-4*d(f,x)*d(f,x,3)+3*d(f,x,2)**2
             -4*(f*d(f,x,t)-d(f,x)*d(f,t))+3*(f*d(f,y,2)-d(f,y)**2))
        zero("potential", d(w,x)-d(u,y))
        flow = 4*d(u,t)-6*u*d(u,x)-d(u,x,3)
        zero("KP_integrated", flow-3*d(w,y))
        zero("KP_direct", d(flow,x)-3*d(u,y,2))
        if name != "kp":
            zero("KdV", flow)
        else:
            if s.cancel(d(u,y,2)) == 0 or s.cancel(d(u,t).subs(a,1)) == 0:
                raise ArithmeticError("degenerate KP")
            zero("CM_acceleration", d(s.sqrt(-2*Y),y,2)+8/(2*s.sqrt(-2*Y))**3)

        # Strip exp(l*x + l^2*y + l^3*t) before differentiating.
        def wave(label, h, l):
            dx = lambda v: s.cancel(d(v,x)+l*v)
            h1 = dx(h)
            h2 = dx(h1)
            zero(label+"_heat", d(h,y)+l**2*h-h2-u*h)
            zero(label+"_time", d(h,t)+l**3*h-dx(h2)
                 -s.Rational(3,2)*u*h1-s.Rational(3,4)*(d(u,x)+w)*h)
            return h1

        wave("projected", g/f, q)
        if name == "kp":
            h = k-a-2*X/f
            hp = wave("BA", h, k)
            minus = {k:2*a-k}
            W = h*hp.subs(minus)-hp*h.subs(minus)
            zero("two_mode_determinant", W+2*(k-a)*(2/f-(k-a)**2))
        else:
            h = 1-1/(k*x) if name == "stationary" else 1-3*x**2/(k*f)+3*x/(k**2*f)
            hp = wave("BA", h, k)
            zero("Schrodinger", d(hp,x)+k*hp+(u-k**2)*h)
            zero("Wronskian", h*hp.subs(k,-k)-hp*h.subs(k,-k)+2*k)
            A = s.Matrix([[0,1],[k**2-u,0]])
            b, c = k**2+u/2, -d(u,x)/4
            B = s.Matrix([[c,b],[d(c,x)+b*(k**2-u),c+d(b,x)]])
            for i, e in enumerate(A.diff(t)-B.diff(x)+A*B-B*A):
                zero("flat_"+str(i), e)
            if name == "stationary":
                wave("second_zero_mode", (x**3-3*t)/x, 0)
            else:
                # At any root, x^3=3t. Remove its pole and check no simple pole,
                # no resonance obstruction, and the KdV pole velocity.
                z, p = s.symbols("z p", nonzero=True)
                reg = s.cancel(u.subs({x:p+z,t:p**3/3})+2/z**2)
                zero("AMM_linear_term", d(reg,z).subs(z,0))
                zero("AMM_velocity", 1/p**2 + s.Rational(3,2)*reg.subs(z,0))
        row["wave_prefactor"] = str(h)
    return rows


if __name__ == "__main__":
    out = Path(__file__).parent / "receipts"
    out.mkdir(exist_ok=True)
    rows = verify()
    (out/"exact.json").write_text(json.dumps(rows, indent=2)+"\n", encoding="utf8")
    print("Exact identities passed:", list(rows))
