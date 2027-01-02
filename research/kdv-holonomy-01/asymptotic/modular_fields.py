"""Good reduction for fully specified regular fields, including remote roots."""
from covers import heat, primitive

P = 1000003


def reduce(c):
    return c.numerator*pow(c.denominator,-1,P)%P


def sample(terms,degree):
    """Evaluate a univariate polynomial from its sparse x,t terms at t=1."""
    coeff = {}
    for b,weight in terms:
        for (i,_),val in b.items():
            coeff[i] = (coeff.get(i,0)+reduce(val*weight))%P
    row = [coeff.get(i,0) for i in range(1+max(coeff))]
    def evaluate(x):
        y = 0
        for v in reversed(row):
            y = (x*y+v)%P
        return y
    return [evaluate(x) for x in range(degree+1)]


def determinant(rows):
    a = [r.copy() for r in rows]
    d = 1
    for i in range(len(a)):
        if not a[i][i]:
            j = next((j for j in range(i+1,len(a)) if a[j][i]),None)
            if j is None:
                return 0
            a[i],a[j] = a[j],a[i]
            d = -d
        d = d*a[i][i]%P
        inv = pow(a[i][i],-1,P)
        for j in range(i+1,len(a)):
            c = inv*a[j][i]%P
            for k in range(i+1,len(a)):
                a[j][k] = (a[j][k]-c*a[i][k])%P
    return d


def interpolate(values):
    """Newton differences on consecutive integers, then monomial coefficients."""
    d = values.copy()
    n = len(d)
    inv = [0]+[pow(i,-1,P) for i in range(1,n)]
    for j in range(1,n):
        for i in range(n-1,j-1,-1):
            d[i] = (d[i]-d[i-1])*inv[j]%P
    for j in range(n-2,-1,-1):
        for i in range(j,n-1):
            d[i] = (d[i]-j*d[i+1])%P
    return trim(d)


def trim(f):
    while f and not f[-1]:
        f.pop()
    return f


def dx(f):
    return trim([k*c%P for k,c in enumerate(f)][1:])


def gcd(f,g):
    a,b = f.copy(),g.copy()
    while b:
        inv = pow(b[-1],-1,P)
        while len(a)>=len(b):
            c = a[-1]*inv%P
            off = len(a)-len(b)
            for i,x in enumerate(b):
                a[i+off] = (a[i+off]-c*x)%P
            trim(a)
        a,b = b,a
    return a


def verify(last,I,limit,j,r):
    """Use a three-term heat tail in every row, with a deterministic border."""
    seeds = [{a:1} for a in I]+[last.copy()]
    R = sum(I)+I[-1]+3
    s = 3*j-r
    K = 8
    assert 3*K*r-s*R>3*(limit-j)
    for i,row in enumerate(seeds):
        for k in range(3):
            row[min(row)+3*K+k] = (i+1)**(k+1)+k+1
    top = [max(row) for row in seeds]
    assert len(set(top))==len(top)
    degree = 2*sum(top)
    assert degree<P
    u = [sample(((heat(i).dx(),v) for i,v in row.items()),degree) for row in seeds]
    matrix = [[sample(((primitive(i,k),a*b) for i,a in row.items() for k,b in col.items()),
                      degree) for col in seeds] for row in seeds]
    f,g = [],[]
    for x in range(degree+1):
        base = [[p[x] for p in row] for row in matrix]
        f.append(determinant(base))
        for i,row in enumerate(base):
            row.append(u[i][x])
        base.append([P-i-1 for i in range(len(seeds))]+[0])
        g.append(determinant(base))
    f,g = interpolate(f),interpolate(g)
    assert len(f)==degree+1 and len(g)==degree-min(top)
    common = gcd(f,dx(f))
    assert len(common)==degree//2+1
    assert len(gcd(common,dx(common)))==1
    assert len(gcd(g,dx(g)))==1 and len(gcd(f,g))==1
    return dict(tail=K,prime=P,degree_f=degree,degree_g=len(g)-1,
                degree_gcd_f_fx=len(common)-1,degree_gcd_g_gx=0,degree_gcd_f_g=0)
