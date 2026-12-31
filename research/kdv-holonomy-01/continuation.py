"""Independent pole-sum residuals, wave propagation and branched roots."""
from mpmath import mp
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import linear_sum_assignment
from transport import TAU


def residuals():
    rows = []
    with mp.workdps(60):
        for name in ("stationary","cubic","kp"):
            def u(x, y, t):
                if name == "stationary":
                    roots = [0]
                if name == "cubic":
                    roots = [mp.root(3*t,3,j) for j in range(3)]
                if name == "kp":
                    roots = [-2*y-3*t+s*mp.sqrt(-2*(y+3*t)) for s in (-1,1)]
                return -2*mp.fsum(1/(x-p)**2 for p in roots)
            for scale in ["1","0.001"]:
                s = mp.mpf(scale)
                t = s**3/3 if name == "cubic" else mp.mpf(0)
                y = -s**2/2
                for turn in (0, 1, 3):
                    x = s*(1+mp.mpf(".35")*mp.expjpi(mp.mpf(turn)/4))
                    if name == "kp":
                        x += s*s
                    def diff(i,j=0,k=0):
                        return mp.diff(u,(x,y,t),(i,j,k))
                    terms = [4*diff(1,0,1),-6*diff(1)**2,-6*u(x,y,t)*diff(2),
                             -diff(4),-3*diff(0,2)]
                    if name != "kp":
                        terms = [4*diff(0,0,1),-6*u(x,y,t)*diff(1),-diff(3)]
                    residual = abs(mp.fsum(terms))
                    rows.append(dict(case=name, scale=scale, eighths=turn,
                                     absolute=float(residual),
                                     scaled=float(residual/max(1,mp.fsum(abs(v) for v in terms)))))
    return rows


def sheets(m, count=96):
    """Match freshly solved unordered roots by minimum displacement."""
    if m not in (2,3):
        raise ValueError(m)
    start = np.exp(1j*TAU*np.arange(m)/m)
    prev, err = start, 0.
    for j in range(1,count+1):
        arg = TAU*j/count
        roots = np.roots([1]+[0]*(m-1)+[-np.exp(1j*arg)])
        _, order = linear_sum_assignment(abs(prev[:,None]-roots[None,:]))
        prev = roots[order]
        err = max(err, float(max(abs(prev-start*np.exp(1j*arg/m)))))
    return dict(degree=m, steps=count, max_error=err,
                permutation=np.argmin(abs(prev[:,None]-start),axis=1).tolist())


def kdv(angle, family, scale, joint, winding, radius):
    """Scale the second coordinate by s to compare near coalescence."""
    s = scale
    e = np.exp(1j*winding*angle)
    x = s*((family=="cubic")+radius*e)
    xp = 1j*winding*s*radius*e
    t = (s**3/3 if family=="cubic" else 0)
    tp = 0.
    if joint:
        t += 0.03*s**3*np.sin(angle)
        tp = 0.03*s**3*np.cos(angle)
    if family == "stationary":
        u, ux, uxx = -2/x**2,4/x**3,-12/x**4
    else:
        roots = (3*t)**(1/3)*np.exp(1j*TAU*np.arange(3)/3)
        u, ux, uxx = [coef*np.sum((x-roots)**(-p))
                      for p,coef in [(2,-2),(3,4),(4,-12)]]
    k2 = 0.49
    b, c = k2+u/2, -ux/4
    A = np.array([[0,1/s],[s*(k2-u),0]])
    B = np.array([[c,b/s],[s*(-uxx/4+b*(k2-u)),-c]])
    return xp*A+tp*B


def kp(angle, scale, joint, winding, radius):
    """dF F^-1 for k=0,2 via explicit total derivatives along a sheared loop."""
    s = scale
    z = np.exp(1j*winding*angle)
    X, dX = s*(1+radius*z), 1j*winding*s*radius*z
    Y, dY, t, dt = -s*s/2,0,0,0
    if joint:
        Y += .02*s*s*np.cos(angle)
        dY = -.02*s*s*np.sin(angle)
        t, dt = .01*s**3*np.sin(angle), .01*s**3*np.cos(angle)
    dy = dY-3*dt
    dx = dX-2*dy-3*dt
    f, df = X**2+2*Y, 2*X*dX+2*dY
    b, db = 2*X/f, 2*dX/f-2*X*df/f**2
    bx, dbx = 2/f-b**2, -2*df/f**2-2*b*db
    k = np.array([0.,2.])
    h = k-1-b
    G = np.array([h,s*(k*h-bx)])
    dG = np.array([-db+0*k,s*(-k*db-dbx)]) + G*(k*dx+k**2*dy+k**3*dt)
    return np.linalg.solve(G.T,dG.T).T


def integrate(name, scale=1., joint=False, winding=1, radius=.35, tol=1e-11):
    def rhs(angle, v):
        if name == "residue":
            M = 1j*winding*np.diag([.25,-.25])
        elif name == "kp":
            M = kp(angle,scale,joint,winding,radius)
        else:
            M = kdv(angle,name,scale,joint,winding,radius)
        return (M@v.reshape(2,2)).ravel()
    I = np.eye(2, dtype=complex)
    sol = solve_ivp(rhs,(0,TAU),I.ravel(),method="DOP853",rtol=tol,atol=tol*.01)
    if not sol.success:
        raise ArithmeticError(sol.message)
    H = sol.y[:,-1].reshape(2,2)
    truth = np.diag([(1j)**winding,(-1j)**winding]) if name == "residue" else I
    return dict(family=name, scale=scale, joint=joint, winding=winding,
                radius=radius, tol=tol, evaluations=sol.nfev,
                error=float(np.linalg.norm(H-truth,2)),
                identity_distance=float(np.linalg.norm(H-I,2)),
                phases=sorted(float(i) for i in np.angle(np.linalg.eigvals(H))))


def wave_tests():
    rows = [integrate("residue")]
    for name in ("stationary","cubic","kp"):
        for joint in (False,True):
            rows.append(integrate(name,joint=joint))
        rows.append(integrate(name,winding=-1,radius=.48))
        if name != "stationary":
            for tol in (1e-7,1e-11,1e-13):
                rows.append(integrate(name,scale=.001,joint=True,tol=tol))
    return dict(pde=residuals(), sheets=[sheets(m) for m in (2,3)], integrals=rows)
