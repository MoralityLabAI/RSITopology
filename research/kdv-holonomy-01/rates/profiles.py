"""Finite algebraic tests in the regular and full dimension-only rate formulas.

All elimination is over Q with existence over C. The search is finite at
each stage and can be very large. The examples specialize the inputs first.
"""
from fractions import Fraction as Rat
from itertools import product
import sympy as S
from fields import x,y,t,E

h,z = S.symbols("h z")


def feasible(equations, nonzero=()):
    """Each entry of nonzero is a list whose entries must not all vanish."""
    eq = [E(p) for p in equations]
    for row in nonzero:
        eq.append(1-sum(S.Dummy("inverse")*p for p in row))
    eq = [p for p in eq if p!=0]
    if any(p.is_number for p in eq):
        return False
    variables = sorted(set().union(*(p.free_symbols for p in eq)), key=S.default_sort_key)
    return not eq or list(S.groebner(eq,*variables,domain=S.QQ,order="grevlex"))!=[1]


def signatures(d,N):
    """All nonempty residue signatures with B <= N. A zero denotes absence."""
    for B in range(1,N+1):
        for e in range(1,d+1):
            for k in range(2,e*B+1):
                options = [(0,*range(i or e,k,e)) for i in range(e)]
                for starts in product(*options):
                    if any(starts):
                        yield B,k,starts


def score(B,k,starts):
    return Rat(sum(k-i for i in starts if i),len(starts)*B)


def marker(P,Q,B,k,starts):
    """Joint positive-index minimum, tested through order eB in z."""
    e = len(starts)
    if B<1 or not 1<=k<=B*e or any(
            a and (a<1 or a>=k or a%e!=i) for i,a in enumerate(starts)):
        raise ValueError("invalid signature")
    center = 0
    live = []
    for a in starts:
        if a:
            coeffs = [S.Dummy("center") for _ in range(a,k,e)]
            center += z**a*sum(c*z**(e*i) for i,c in enumerate(coeffs))
            live.append([coeffs[0]])
    slots = [[] for _ in range(e*B+1)]
    for U in (P,Q):
        V = S.Poly(U.subs(h,z**e).subs(x,center+z**k*x),x,z)
        for (i,j),a in V.terms():
            if j<=B*e:
                slots[j].append((i,a))
    lower = []
    for row in slots:
        lead = [a for i,a in row if i]
        if lead:
            yield list(lower),live+[lead]
        lower.extend(a for _,a in row)
        if any(a.is_number and a!=0 for a in lower):
            return


def at_origin(P,Q,d):
    low,lead = [],[]
    for p in (P,Q):
        poly = S.Poly(p.subs(h,0),x)
        low.extend(poly.nth(i) for i in range(d))
        lead.append(poly.nth(d))
    return low,[lead]


def unknown_jet(var,order,start=0):
    return sum(S.Dummy("c")*var**j for j in range(start,order+1))


def cofactor(P,Q,B):
    """Unit-leading P. Cofactors are reduced to spatial degrees below deg P."""
    n = S.degree(P,x)
    U,V = (sum(unknown_jet(h,B)*x**i for i in range(n)) for _ in range(2))
    return [v for (_,r),v in S.Poly(U*P+V*Q-h**B,x,h).terms() if r<=B]


def monic(r,N):
    return x**r+sum(S.Dummy("a")*x**i*y**j*t**k
                    for i in range(r) for j in range(N-i+1)
                    for k in range(N-i-j+1))


def kp(f,g):
    """Numerators of KP and the two auxiliary equations."""
    def D(a,k,var=x):
        return f*a.diff(var)-k*a*f.diff(var)
    fx = f.diff(x)
    u,w = 2*D(fx,1),2*D(fx,1,y)
    ux = D(u,2)
    v = D(g,1)
    vv = D(v,2)
    bil = f*f.diff(x,4)-4*fx*f.diff(x,3)+3*f.diff(x,2)**2-4*D(fx,1,t)+3*D(f.diff(y),1,y)
    checks = [bil,f*D(g,1,y)-vv-u*g,4*f**2*D(g,1,t)-4*D(vv,3)-6*u*v-3*(ux+f*w)*g]
    return [c for p in checks for c in S.Poly(p,x,y,t).coeffs() if c!=0]


def regular_feasible(d,N,r,s,B,k,starts,*,degree=None):
    """Test one unrestricted-coefficient, generically coprime stage entry."""
    limit = N if degree is None else degree
    if not (0<=r<=limit and 0<=s<=limit and r+s>=d and B<=N and 1<=len(starts)<=d):
        return False
    f,g = monic(r,limit),monic(s,limit)
    subs = {t:unknown_jet(h,B,1), y:unknown_jet(h,B,1)}
    a,b = f.subs(subs),g.subs(subs)
    P,Q = (sum(c*x**i*h**j for (i,j),c in S.Poly(F,x,h).terms() if j<=B)
           for F in (a*b,a*b.diff(x)-b*a.diff(x)))
    P,Q = S.sympify(P),S.sympify(Q)
    low,lead = at_origin(P,Q,d)
    eq = low+kp(f,g)+cofactor(P,Q,B)
    return any(feasible(eq+extra,lead+live) for extra,live in marker(P,Q,B,k,starts))


def regular_stage(d,N,lower=Rat(0),*,degree=None):
    """Improve a certified lower bound, optionally with the field degrees fixed."""
    limit = N if degree is None else degree
    if 2*limit<d:
        return lower
    for B,k,S0 in sorted(signatures(d,N), key=lambda p:score(*p),reverse=True):
        value = score(B,k,S0)
        if value<=lower:
            break
        for r in range(limit+1):
            for s in range(max(0,d-r),limit+1):
                if regular_feasible(d,N,r,s,B,k,S0,degree=limit):
                    return value
    return lower



def poly_xy(N):
    return sum(S.Dummy("p")*y**i*t**j for i in range(N+1) for j in range(N+1-i))


def locus(P,Q,C,j):
    """All minors certifying gcd degree >= j vanish on the plane curve C."""
    from itertools import combinations
    p = S.Poly(P,x)
    D = p.degree()
    if not 1<=j<D:
        raise ValueError("proper cancellation required")
    M = S.Matrix.hstack(*[S.Matrix([S.Poly(S.rem(x**i*Q,P,x),x).nth(l)
                                     for l in range(D)]) for i in range(D)])
    cuts = list(combinations(range(D),D-j+1))
    eq = []
    for rows in cuts:
        for cols in cuts:
            det = S.Poly(M.extract(rows,cols).det(method="domain-ge"),y,t)
            if det.is_zero:
                continue
            diff = det.as_expr()-C*poly_xy(det.total_degree())
            eq.extend(S.Poly(diff,y,t).coeffs())
    return eq


def lift_curve(C,coord,s,L,subs):
    """Hensel criterion with an exact order s derivative and L protected terms."""
    if coord not in (y,t):
        raise ValueError("plane parameter expected")
    F = S.Poly(C.subs(subs),h)
    D = S.Poly(C.diff(coord).subs(subs),h)
    eq = [F.nth(i) for i in range(s+max(s+1,L))]+[D.nth(i) for i in range(s)]
    return eq,[[D.nth(s)]]


def reduced_jet(rawP,rawQ,subs,j,L):
    D = S.degree(rawP,x)
    J = x**j+sum(unknown_jet(h,L-1)*x**i for i in range(j))
    p = x**(D-j)+sum(unknown_jet(h,L-1)*x**i for i in range(D-j))
    q = sum(unknown_jet(h,L-1)*x**i for i in range(D-j))
    eq = [c for diff in (rawP.subs(subs)-J*p,rawQ.subs(subs)-J*q)
          for (_,r),c in S.Poly(diff,x,h).terms() if r<L]
    return p,q,eq


def curve_test(d,f,g,C,coord,s,j,subs,B,k,starts):
    """Also accept prescribed coefficients and parametrizations for regression tests."""
    rawP,rawQ = f*g,f*g.diff(x)-g*f.diff(x)
    L = 2*B+2
    eq,live = lift_curve(C,coord,s,L,subs)
    P,Q,factors = reduced_jet(rawP,rawQ,subs,j,L)
    low,lead = at_origin(P,Q,d)
    # All cofactor and marker conditions see only h^0,...,h^B.
    def cut(F):
        return sum(c*x**i*h**r for (i,r),c in S.Poly(F,x,h).terms() if r<=B)
    P,Q = cut(P),cut(Q)
    eq += factors+low+kp(f,g)+locus(rawP,rawQ,C,j)+cofactor(P,Q,B)
    eq = [p for p in eq if p!=0]
    return any(feasible(eq+extra,live+lead+needed)
               for extra,needed in marker(P,Q,B,k,starts))


def full_stage(d,N,lower=Rat(0),*,degree=None):
    """All integral arcs, including multiple covers of exceptional curves."""
    limit = N if degree is None else degree
    lower = regular_stage(d,N,lower,degree=limit)
    if 2*limit<=d:
        return lower
    for B,k,S0 in sorted(signatures(d,N), key=lambda p:score(*p),reverse=True):
        value = score(B,k,S0)
        if value<=lower:
            break
        for r in range(limit+1):
            for w in range(limit+1):
                for j in range(1,r+w-d+1):
                    for s in range(N+1):
                        cutoff = s+max(s+1,2*B+2)
                        subs = {a:unknown_jet(h,cutoff,1) for a in (y,t)}
                        for coord in (y,t):
                            if curve_test(d,monic(r,limit),monic(w,limit),poly_xy(N),coord,s,
                                          j,subs,B,k,S0):
                                return value
    return lower


def certified_round(a,J):
    """Recover the rational in [a,a+1/J²). Requires the CUTOFF hypotheses."""
    if J<1 or a<0:
        raise ValueError("positive denominator bound and nonnegative score required")
    left = Rat(a)
    width = Rat(1,J*J)
    value = (left+width/2).limit_denominator(J)
    if not left<=value<left+width:
        raise ValueError("no bounded-denominator candidate")
    return value
