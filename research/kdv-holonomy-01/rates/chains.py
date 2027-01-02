"""Follow the chosen cubic sheet exactly. Compute B by a separate Sylvester solve."""
from fractions import Fraction as R
import sys
from fields import ROOT, S, x, y, t, E, example, inspect, json

sys.path.insert(0, str(ROOT.parent/"newton"))
from polygon import QQ, h, translate, scale, face, terms


def pair(d,L,lam=2):
    f,g,_ = example(d)
    T = S.Rational(inspect(d,False)["time_unit"])
    # Clear parameter units, the same on both jet coordinates.
    a,b = [E(S.cancel((1-lam*h)**S.degree(F,t)*F.subs({t:T*h/(1-lam*h),y:h**L})))
           for F in (f,g)]
    return [S.Poly(F,x,h,domain=QQ) for F in (a*b,a*b.diff(x)-b*a.diff(x))]


def chain(jet,d,choose=None):
    """The chart recursion of 03, restricting to the first root +1 at h^(1/3)."""
    state = [terms(F,1) for F in jet]
    level = cost = R(0)
    root = QQ.zero
    m = d
    result = []
    while True:
        shifted = [translate(F,QQ,root) for F in state]
        nu = {}
        for p in shifted:
            for j,r in p:
                nu[j] = min(r,nu.get(j,r))
        if nu[m] or any(nu.get(j)==0 for j in range(m)):
            raise ValueError("bad incoming order")
        step = min(r/(m-j) for j,r in nu.items() if j<m)
        cost += step*m
        level += step
        state = scale(shifted,step,step*m)
        A,C = face(state,QQ)
        H = A.gcd(C).monic()
        if max(A.degree(),C.degree())!=m:
            raise ValueError("lost degree")
        terminal = not H.degree()
        if terminal:
            if m!=1:
                raise ValueError("wrong terminal")
        else:
            root = choose(H) if choose else QQ.one if m>1 else -H.rep.nth(0)
            if H.eval(root):
                raise ValueError(("not a root",level,H,root))
        result.append([str(level),str(cost),None if terminal else str(root),m-H.degree()])
        if terminal:
            return result
        m = 1
        while not H.diff((x,m)).eval(root):
            m += 1


def bezout(jet):
    """DVR row reduction. RHS orders may go negative. Stop at a unit determinant."""
    a,b = jet
    n,m = a.degree(x),b.degree(x)
    size = n+m
    rows = [{} for _ in range(size)]
    for p,offset,width in ((a,0,m),(b,m,n)):
        if not p.rep.to_dict().get((p.degree(x),0)):
            raise ValueError("nonunit lead")
        for (i,k),c in p.rep.to_dict().items():
            for j in range(width):
                rows[i+j][offset+j,k]=c
    rows[0][size,0]=QQ.one
    pivots = {}
    for row in rows:
        while True:
            if not any(i<size for i,k in row):
                raise ArithmeticError("singular Sylvester map")
            shift = min(k for i,k in row if i<size)
            if shift:
                row = {(i,k-shift):c for (i,k),c in row.items()}
            j = min(i for i,k in row if not k and i<size)
            v = row[j,0]
            if j not in pivots:
                pivots[j] = {key:c/v for key,c in row.items()}
                break
            for key,c in pivots[j].items():
                d = row.get(key,QQ.zero)-v*c
                if d:
                    row[key]=d
                else:
                    row.pop(key,None)
    return -min(k for row in pivots.values() for i,k in row if i==size)


def trace(d,L):
    jet = pair(d,L)
    edges = chain(jet,d)
    B = bezout(jet)
    if edges[-1][0]!=str(L) or R(edges[-1][1])>B:
        raise ValueError("terminal or cost")
    return dict(d=d,L=L,B=B,selected_depth=len(edges),edges=edges)


if __name__=="__main__":
    records = []
    for d,L in ((7,3),(7,5),(7,8),(8,4),(9,4),(10,4)):
        row = trace(d,L)
        print(d,L,row["B"],row["selected_depth"],flush=True)
        records.append(row)
    (ROOT/"chains.json").write_text(json.dumps(records,indent=2)+"\n",encoding="utf8")
