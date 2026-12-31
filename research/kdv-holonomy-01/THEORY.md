# Singularity transport on rational KP jets

## What is being continued?

Work over the complexified regular locus, with real contour parameter. Two coordinates for KdV mean space and hierarchy time. KP adds an independent transverse variable. The examples test a question motivated by the supplied intuition. They do not attribute a precise theorem to Chitra. The projective extension below resolves a coordinate divergence of the observed line. It does not construct a resolution of every singular spectral curve or regularize the PDE at a blowup.

Use $D=\partial_x$, $u=2D^2\log f$, $w=2D\partial_y\log f$ with no integration constant. Set
$$
(D_x^4-4D_xD_t+3D_y^2)f\cdot f=0,\qquad
4u_t=6uu_x+u_{xxx}+3w_y,\quad w_x=u_y .
$$
Here the bilinear derivatives are differences of the two arguments' derivatives. Divide half the bilinear equation by $f^2$ to get
$(\log f)_{xxxx}+6(\log f)_{xx}^2-4(\log f)_{xt}+3(\log f)_{yy}=0$.
Differentiate in $x$ and multiply by two. The $y$-independent reduction gives KdV. Conventional $u_T+6uu_x+u_{xxx}=0$ uses $t=-4T$. The differentiated KP equation tested independently is $(4u_t-6uu_x-u_{xxx})_x=3u_{yy}$.

## Divisors and trajectories

For $f=\prod_j(x-p_j)^{m_j}$ the logarithmic derivative gives $u=-2\sum_jm_j/(x-p_j)^2$. A simple root has velocity $p_s=-f_s/f_x$. Field zeros require $ff_{xx}-f_x^2=0$ after cancellation. With $X=x+2ay+3a^2t$, $Y=y+3at$, $c=2ay+3a^2t$, the finite divisors off the collision locus are

| $f$ | $u$ | poles of $u$ (zeros of $f$) | zeros of $u$ |
|---|---|---|---|
| $x$ | $-2/x^2$ | $0$ | none |
| $x^3-3t$ | $-6x(x^3+6t)/f^2$ | $p^3=3t$ | $0$ and $x^3=-6t$ |
| $X^2+2Y$ | $-4(X^2-2Y)/f^2$ | $-c\pm\sqrt{-2Y}$ | $-c\pm\sqrt{2Y}$ |

All cube roots are included. Infinity is an order-two zero of each field. For cubic nonzero zeros $\dot x=-2/x^2$, for poles $\dot p=1/p^2$. KP velocities are $-c_s\pm(\pm 2Y_s)/(2\sqrt{\pm 2Y})$ with the outer sign choosing the sheet and inner sign choosing zeros (+) or poles (−). In particular $p_{j,yy}=-8/(p_j-p_k)^3$ for the other KP pole. The transverse second derivative is nonzero and for $a=1$ the field moves in time. The shear preserves the bilinear polynomial by substituting $D_y=2aD_X+D_Y$, $D_t=3a^2D_X+3aD_Y$.

At a separated KdV pole, write $u=-2/z^2+b_0+b_1z+\cdots$, $z=x-p$. Matching $z^{-3},z^{-2}$ in KdV gives $\dot p=-3b_0/2=3\sum_{j\ne i}(p_i-p_j)^{-2}$ and $b_1=4\sum_{j\ne i}(p_i-p_j)^{-3}=0$. At $t=0$ the cubic becomes $-6/x^2$, at $Y=0$ the KP pair gives $-4/X^2$. Cancel before counting zeros. The velocity formulas fail at coalescence. On the covers $t=s^3/3$ and $Y=-s^2/2$ the sheets are linear in $s$ up to translation. One circuit of the discriminant in the base cycles three labels or swaps two, while the unordered fields return. This permutation is a different observable from wave transport.

## Three connections and their hypotheses

**1. Analytic continuation.** At fixed KdV time, solve $(D^2+u)\psi=k^2\psi$. For $k\ne0$ a fundamental pair is $e^{\theta(\pm k)}h(\pm k)$ with $\theta(k)=kx+k^2y+k^3t$ and
$$
 h_1=1-\frac1{kx},\qquad h_3=1-\frac{3x^2}{kf}+\frac{3x}{k^2 f}.
$$
These are the ratios from shifting $(x,y,t)$ by $-(1/k,1/(2k^2),1/(3k^3))$ in $f$. The Wronskian after stripping exponentials is $-2k$. Thus the whole solution space returns identically on every such finite contour. Continuity in $k^2$ of normalized fundamental transport on a fixed regular contour extends the result to zero. At stationary $k=0$ a joint pair is $1/x,x^2-3t/x$. At a simple pole the indicial roots $-1,2$ alone would permit a logarithm. The resonance requires $b_1=0$, or one may use the explicit pair. Generic nonintegral exponents or a logarithm can give nonidentity monodromy. The scalar control $dF=\alpha F\,dx/x$ has return $e^{2\pi i\alpha}$ for unit positive winding.

**2. Compatible transport.** KP uses
$$
 \psi_y=L\psi,\quad L=D^2+u,\qquad \psi_t=M\psi,\quad
 M=D^3+\tfrac32uD+\tfrac34(u_x+w).
$$
Expanding $L_t-M_y+[L,M]$ cancels the derivative term by $w_x=u_y$ and leaves the integrated flow divided by four. This is formal operator compatibility, subject to existence of the solutions being continued. Under KdV reduction, on $(\psi,\psi_x)$ use
$$
 A=\begin{pmatrix}0&1\\k^2-u&0\end{pmatrix},\quad
 b=k^2+u/2,\quad c_0=-u_x/4,\quad
 B=\begin{pmatrix}c_0&b\\(c_0)_x+b(k^2-u)&c_0+b_x\end{pmatrix}.
$$
Indeed $M\psi=c_0\psi+b\psi_x$. The matrix one-form $A\,dx+k^2I\,dy+B\,dt$ is flat by $A_t-B_x+[A,B]=0$. The same global meromorphic pair trivializes the return even for joint loops avoiding the divisor. Flatness alone only forces trivial returns on contractible loops.

For KP there is no assumed two-dimensional fixed-$y$ Schrödinger eigenspace. Take the explicit solutions $e^{\theta(k)}(k-a-2X/f)$, obtained by applying $D-a-2X/f$ to free waves. For two modes $k=a\pm\kappa$ form the jet matrix $F$ of these waves and their $x$ derivatives. After stripping exponentials the determinant is $-2\kappa(2/f-\kappa^2)$. Where invertible, $dF\,F^{-1}$ transports this chosen sector and is compatible by construction. Its return is identity by single-valuedness, including joint $x,y,t$ loops. Exclude the extra jet-chart degeneracy $2/f=\kappa^2$. No inference about arbitrary KP initial data follows. In particular inserting a transverse slice into the KdV ODE would change the question.

**3. Orthogonally projected transport.** Fix a wave, a trivial ambient derivative, and a length $\ell>0$ with Euclidean Hermitian norm on $(\psi,\ell\psi_x)$. Use the leading zero-parameter modes $e^{\theta(q)}g/f$ with $(g,q)=(1,0),(x,0),(X,a)$ respectively. These solve both KP equations. In homogeneous coordinates multiply the jet by $f^2e^{-\theta(q)}$ to get
$$
 v=(gf,\ \ell[(g_x+qg)f-gf_x])^T,\quad n=v/\|v\|,\quad P=nn^*.
$$
At a simple pole with $g\ne0$ this extends to the derivative axis. A simultaneous zero of both entries requires a new chart or rejection. On the regular contour, transport by $P\,d(nz)=0$ gives $dz=-n^*dn\,z$. This treats the line as a moving subspace of a **fixed** jet space. Projecting the compatible covariant derivative in a parallel wave frame would instead leave that wave parallel. Changing $\ell$, mode, or ambient trivialization can change this observable. Multiplying by a nonzero scalar does not.

For stationary $v=(x,-\ell)$ one obtains the real connection form
$\mathcal A=\operatorname{Im}(\bar x\,dx)/(|x|^2+\ell^2)$ and
$d\mathcal A=2\ell^2\,d\Re x\wedge d\Im x/(|x|^2+\ell^2)^2$.
It is smooth even at zero. A positive circle $x=c+R e^{i\theta}$ has
$$
 H=e^{-2\pi i p},\quad p=\tfrac12\left(1+\frac{R^2-\ell^2-|c|^2}
 {\sqrt{(\ell^2+(|c|+R)^2)(\ell^2+(|c|-R)^2)}}\right).
$$
Use $\int_0^{2\pi}(A+B\cos\theta)^{-1}d\theta=2\pi/\sqrt{A^2-B^2}$ for $A>|B|$ after rotating $c$. Concentric circles give $p=R^2/(R^2+\ell^2)$. The phase varies within a homotopy class, can be nonzero away from poles, and shrinks to zero with area. There is no singular flux diagnosis here.

## Exactly matched information test

For $c=0$, even $N\ge4$, $h=2\pi/N$, each positive edge has scalar overlap $m=1-p+p e^{-ih}$. The discrete return is $(m/|m|)^N$. Each edge retains
$1-4p(1-p)\sin^2(h/2)$. An excursion over half the circle followed by its reverse has exactly the same ordered retention list, projector spectra, jet norms and generator singular values for KdV $k=0$, but its return is one. The comparison is an ordered closed walk on visit indices. Geometrically the retrace alone encloses no cycle. The positive circle is a genuine cycle. At $R=1/2,\ell=1$, the limiting phase is $-2\pi/5$. The realification uses the two orthonormal columns corresponding to $n,in$ in $\mathbb R^4$, so each edge has both singular values $|m|$ and the spectrum of the loop is $\{H,\bar H\}$. Frame reflections can exchange the two. An oriented complex line retains the signed phase.

**Spectral scope.** Only projector eigenvalues, jet norms, pointwise singular values of $A$ and principal-angle spectra are matched. The complex eigenvalues of $A$ itself vary with $x$, so they are not matched on the retrace. Any statistic with the full ordered projectors can reconstruct this polar transport. This is a separation from specified scalar summaries, not every possible spectral method.

## Source boundary

- [Lineage Before Holonomy](https://www.moralitylab.xyz/papers/Holonomy_Mechinterp.pdf), July 20 application release, §§2–3, local site PDF SHA-256 116ebc98f3aa8b1d106a1873e25c8f54f2d432074509c0f8e713bc7d83689ba3. [Pinned implementation](https://github.com/MoralityLabAI/RSITopology/blob/1490351216907dcced264e1ab088b263fe8ff270/rsi_topology/holonomy.py) fixes the direction of transport.
- [Airault–McKean–Moser](https://doi.org/10.1002/cpa.3160300106) motivates the pole constraints. [Krichever, Example 2](https://www.math.columbia.edu/department/krichever/pdfs/1975-1979/1978-HVBORSATKSEI0.pdf#page=8) treats degenerating curve data. A collision in the space-time divisor here need not be a degeneration of that spectral curve. [Shiota](https://arxiv.org/abs/hep-th/9402021) relates monic polynomial KP tau functions to the rational Calogero–Moser hierarchy. The formulas above are verified directly in the displayed convention.
