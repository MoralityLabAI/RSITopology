"""Joint Newton descent for reduced projective pairs over Q[h], h=s**(1/M).

Each orbit is represented over its exact root field. No numerical root solver
is used here. Reject a second nonlinear field extension on a single path.
"""
from fractions import Fraction as R
from math import comb
import sympy as S

x, h, a = S.symbols("x h a")
QQ = S.QQ


def expr(K, value):
    if K == QQ:
        return QQ.to_sympy(value)
    return S.Poly.from_list(value.to_list(), a, domain=QQ).as_expr()


def terms(p, M):
    return {(j, R(i, M)): v for (j, i), v in p.rep.to_dict().items()}


def translate(poly, K, c):
    out = {}
    for (j, r), v in poly.items():
        for i in range(j+1):
            key = i, r
            out[key] = out.get(key, K.zero) + K.convert(v)*comb(j, i)*c**(j-i)
    return {k: v for k, v in out.items() if v}


def scale(pair, step, order):
    return [{(j, r+step*j-order): v for (j, r), v in p.items()} for p in pair]


def face(pair, K):
    if min(r for p in pair for j, r in p) != 0:
        raise ArithmeticError("nonprimitive chart")
    return [S.Poly.from_dict({(j,): v for (j, r), v in p.items() if not r},
                             x, domain=K) for p in pair]


def render(p):
    return str(sum((expr(p.domain, v)*x**j for (j,), v in p.rep.to_dict().items()), S.S.Zero))


def orbits(H):
    K = H.domain
    if H.degree() == 0:
        return
    if K != QQ:
        # Repeated linear root over the current field is allowed.
        m = H.degree()
        c = -H.rep.nth(m-1)/K.convert(m)
        if S.Poly.from_dict({(1,): K.one, (0,): -c}, x, domain=K)**m != H:
            raise ValueError("unsupported additional splitting over an extension")
        yield K, c, m, None, 1
        return
    for f, m in H.factor_list()[1]:
        if f.degree() == 1:
            yield K, -f.monic().rep.nth(0), m, None, 1
        else:
            L = QQ.alg_field_from_poly(f)
            yield L, L.unit, m, str(f.as_expr().subs(x, a)), f.degree()


def descend(pair, K, budget, level, center, chart, copies, modulus, root=False):
    A, B = face(pair, K)
    n = int(max(A.degree(), B.degree()))
    if n > budget or (not root and n != budget):
        raise ArithmeticError("incoming degree mismatch")
    H = A.gcd(B).monic()
    P, Q = A.exquo(H), B.exquo(H)
    e = int(max(P.degree(), Q.degree()))
    node = dict(level=str(level), chart=chart, center=center, modulus=modulus,
                copies=copies, incoming=budget, flux=e, common=render(H),
                initial=[render(A), render(B)], reduced=[render(P), render(Q)], children=[])
    if P.gcd(Q).degree() != 0:
        raise ArithmeticError("face not reduced")

    def branch(local, L, c, m, mod, mult, coord):
        shifted = [translate(p, L, c) for p in local]
        nu = {}
        for p in shifted:
            for j, r in p:
                nu[j] = min(nu.get(j, r), r)
        if 0 not in nu or nu[m] != 0 or any(nu.get(j) == 0 for j in range(m)):
            raise ArithmeticError("invalid hole or unremoved base point")
        step = min(r/(m-j) for j, r in nu.items() if j < m)
        nxt = center + ([[str(level), str(expr(L, c))]] if c else [])
        child = descend(scale(shifted, step, step*m), L, m, level+step, nxt, coord,
                        copies*mult, mod or modulus)
        child["joint_orders"] = {str(j): str(r) for j, r in sorted(nu.items())}
        node["children"].append(child)

    for data in orbits(H):
        branch(pair, *data, chart)
    if root and budget > n:
        inv = [{(budget-j, r): v for (j, r), v in p.items()} for p in pair]
        branch(inv, K, K.zero, budget-n, None, 1, "1/x")
    if copies*(budget-e) != sum(c["copies"]*c["incoming"] for c in node["children"]):
        raise ArithmeticError("lost multiplicity")
    return node


def predict(P, Q, M=1):
    if not isinstance(M, int) or M < 1:
        raise ValueError("positive ramification required")
    p, q = (S.Poly(v, x, h, domain=QQ) for v in (P, Q))
    if p.is_zero and q.is_zero:
        raise ValueError("undefined projective map")
    divisor = p.gcd(q)
    p, q = (v.exquo(divisor) for v in (p, q))
    degree = int(max(p.degree(x), q.degree(x)))
    pair = [terms(v, M) for v in (p, q)]
    tree = descend(pair, QQ, degree, R(0), [], "x", 1, None, True)
    return dict(M=M, cancelled=str(divisor.as_expr()), pair=[str(v.as_expr()) for v in (p, q)],
                degree=degree, tree=tree)


def walk(node, path="0", parent=None):
    yield path, node, parent
    for i, child in enumerate(node["children"]):
        yield from walk(child, path+"."+str(i), node)


def spectrum(row):
    totals = {}
    for _, node, _ in walk(row["tree"]):
        if node["flux"]:
            totals.setdefault(node["level"], []).extend([node["flux"]]*node["copies"])
    return {k: sorted(v) for k, v in totals.items()}
