# Exact examples and counterexamples

Keep $u=2(\log f)_{xx}$, $w=2(\log f)_{xy}$, $4u_t=6uu_x+u_{xxx}+3w_y$, $w_x=u_y$. A valid wave solves
$$
 \psi_y=(D^2+u)\psi,\qquad
 \psi_t=(D^3+\tfrac32 uD+\tfrac34(u_x+w))\psi,\qquad D=\partial_x .
$$
Define $h_j$ by $\sum h_j z^j=\exp(xz+yz^2+tz^3)$, with $h_j=0$ for negative $j$. Thus $(h_j)_x=h_{j-1}$ and the free heat and third flows hold. The constructions use [the Adler–Moser/KdV Wronskian correspondence](https://arxiv.org/abs/1709.05632) and [the rational KP Wronskian construction, §II](https://dmpeli.math.mcmaster.ca/PaperBank/JMPrat1.pdf). The new scale arguments below follow by differentiation and local expansion. [Symbolic checks](families.json) cover every tabulated pair in the displayed convention.

## 1. KdV can show two scales in the same first jet

Take the monic normalization $\theta_n=\operatorname{Wr}_x(h_1,h_3,\ldots,h_{2n-1})$, $\theta_0=1$. Its degree is $n(n+1)/2$ by the distinct leading powers. A $y$ derivative of any column replaces it by an earlier column or zero. Hence $\theta_n$ is a KdV tau function independent of $y$. Put $f=\theta_n$ and $\psi=\theta_{n-1}/\theta_n$.

For the wave construction, iterate the monic Darboux operator $D-p$ where $p=\phi_x/\phi$ and $\phi$ is the current transformed seed. The transformed seed at step $n$ is proportional to $\theta_n/\theta_{n-1}$ by the Wronskian determinant identity. It has eigenvalue zero because $D^2h_{2n-1}=h_{2n-3}$ lies in the preceding kernel. Indeed $(D+p)(D-p)=D^2+u$ and the swapped product has potential $\tilde u=u+2p_x$. The time operator intertwines after including $\partial_t(D-p)$, by the seed equation $p_t=\partial_x(up/2-u_x/4)$. Thus the seed reciprocal solves the new pair. Its logarithmic time derivative is $-up/2+u_x/4=-\tilde u p/2-\tilde u_x/4$ since $u=-p_x-p^2$.

With $t=s^3/3$ and $Z=x/s$, write $\psi=s^{-n}H(Z)$, $R=H'/H$, $u=s^{-2}U$. The spatial equation gives $U=-R'-R^2$. The time equation on the zero mode gives
$$
 -n-ZR=\tfrac12 UR-\tfrac14 U',\qquad
 R''=2R^3-4ZR-4n.
$$
Thus $R''=-4n$ at any zero. For $n>0$ only simple and double zeros are possible. The admissible finite first-jet scales on this homogeneous path are therefore $s^2$ and $s^{3/2}$.

There are infinitely many failures of the square law. A pole of the rational logarithmic derivative $R$ is simple. Comparing third-order terms in the last equation forces residue $\pm1$. A zero of $f$ of multiplicity $m$ gives coefficient $-2m$ in $U$. From $U=-R'-R^2$ this is possible only for residue $-1$ and $m=1$. The numerator and denominator therefore share no zeros and each is squarefree. For $3\mid n$, both degrees are multiples of three. Weighted homogeneity at fixed $t$ then permits only powers of $Z^3$ in both polynomials. Neither can vanish at zero by squarefreeness. Hence $R=O(Z^2)$ there, and the equation forces $R=-2nZ^2+O(Z^5)$. This argument gives at least one double zero for every such $n$. It makes no assumption that all other zeros must be simple.

The first counterexample has six separated poles,
$$
 \theta_3=x^6-15tx^3-45t^2,\qquad
 F=Z^6-5Z^3-5,\quad G=Z^3-1,\quad
 R=\frac{-3Z^2(Z^6-2Z^3+10)}{FG}.
$$
The six nonzero critical centers are simple and the origin is double. At $x=s^{3/2}w$ the first-jet chart tends to $-6w^2$. The original $s^2$ lens collapses to zero. The double center contributes $4\pi$ of curvature. Its half-mass radius is asymptotic to $s^{3/2}/\sqrt6$ and its half-mass phase is a full turn. Counting positive flux avoids mistaking that return for a flat disk.

| Staircase index | Field poles | Simple centers | Double centers | Degree of first-jet map |
|---:|---:|---:|---:|---:|
| 2 | 3 | 3 | 0 | 4 |
| 3 | 6 | 6 | 1 | 9 |
| 4 | 10 | 15 | 0 | 16 |
| 5 | 15 | 24 | 0 | 25 |
| 6 | 21 | 33 | 1 | 36 |
| 7 | 28 | 48 | 0 | 49 |
| 8 | 36 | 63 | 0 | 64 |

The table follows from squarefree factorization over the rationals. Globally $R\sim-n/Z$, so the degree is $n^2$ and one unit stays at fixed scale. The inner centers together carry $n^2-1$ units. The alternative observation $[\psi:\psi_{xx}]=[1:-u]$ at the same six-pole solution has $-U=-12 Z+O(Z^4)$ at zero. It selects $k=2,r=1$ and gives radius $s^3/12$ asymptotically. Even for a fixed field and wave, a change of observed derivative matters.

## 2. Transverse KP and a change of wave

Take $f=m! h_m$. For any nonzero free seed $f$, the Darboux transform $D-f_x/f$ acting on a free solution produces a wave of the displayed pair. This follows by expanding the two intertwining identities with $f_y=f_{xx}$ and $f_t=f_{xxx}$. Applying it to $-1$ and $x$ gives two admissible waves $f_x/f$ and $1-xf_x/f$. The full fields have nonzero $u_{yy}$, including those observed on $y=0$.

For $y=Ys^2,t=Ts^3$, write $F=m!h_m(Z,Y,T)$ and $L=F'/F$. The first wave has reduced ratio $R=L'/L$. At a finite zero of $R$, $L$ is regular and nonzero because zeros and poles of $L$ give poles of its logarithmic derivative. Weighted homogeneity gives
$$
 m=ZL+2Y(L'+L^2)+3T(L''+3LL'+L^3).
$$
At a multiple zero $L'=L''=0$. Differentiating yields $0=L+3TL'''$, or $1+3TR''=0$. This excludes multiplicity above two and excludes double zeros entirely at $T=0$. The argument applies to this homogeneous heat-polynomial family and first wave.

For $m=4$ use the same physical solution throughout,
$$
 f=x^4+12yx^2+24tx+12y^2,\qquad y=0,\quad t=s^3/12,\qquad F=Z^4+2Z .
$$
For $\psi=f_x/f$ the ratio is
$$
 R=-\frac{2(Z^3-1)^2}{Z(Z^3+2)(2Z^3+1)}.
$$
All three finite centers are double. At 1 the leading coefficient is $-2$, giving half-mass radius $s^{3/2}/\sqrt2$. The total degree is seven, including the fixed-scale unit. For the second wave, $\psi=-3x^3/(x^3+2s^3)$ after cancellation. Its first-jet ratio is $6s^3/[x(x^3+2s^3)]$. There are no finite zeros in the scaled chart. Exchange coordinates and set $x=s^{3/4}w$ to get the **exact** reciprocal chart
$$
 \frac{x(x^3+2s^3)}{6s^3}=\frac{w^4+2s^{3/4}w}{6}.
$$
The limiting degree is four and the radius is $6^{1/4}s^{3/4}$. These disks contain the shrinking pole cluster. The polynomial reciprocal extends across it. They are not isolating small disks around a single field pole. Both observations use the same metric, same solution and same approach path.

## 3. A continuous range of scales on one KP solution

Keep the first KP wave and $t=s^3/12$. Vary $Y=y/s^2=-s^p/2$ with $0<p<1$. Let $e=s^{p/2}$. At $Z=1+e v$ direct expansion gives
$$
 R(1+e v,-e^2/2)=e^2\{2-2v^2+O(e)\}.
$$
The denominator at $(Z,Y)=(1,0)$ is 18 in the unreduced $FF'$ representation. The quotient by $e^2$ is analytic there in $(e,v)$ and has simple limiting roots $v_\pm=\pm1$. The implicit function theorem continues them to $v_\pm(e)=\pm1+O(e)$. **Recenter at the actual root** $Z_\pm=1+e v_\pm(e)$. An approximate center can miss a small disk entirely.

In the $v$ coordinate, the ratio is $e^2(v-v_\pm(e))$ times a unit tending to $\mp4$. Balance requires $v-v_\pm(e)=s^{1-p}w$. Thus $x=s Z_\pm+s^{2-p/2}w$, with limiting chart $\mp4w$ and half-mass radius $s^{2-p/2}/4$. This is the moving-center theorem with $s=\lambda^m$, $b=mp/2$, $a=mp$, $r=k=1$ and $j=m(1-p)$ for rational $p$ with denominators cleared. The two measured branches approach the same power. At $p=1$ the $s^{3/2}$ chart centered at $Z=1$ instead limits to $2-2w^2$. For $p>1$ it limits to $-2w^2$. A universal list of just two exponents would fail without the fixed homogeneous slice assumption.

## 4. Unbounded orders in a varying family

Here the seed coefficients change with $s$. Take $f_s=\sum_{j=0}^m s^{m-j}h_j(x,y,t)$ and $g_s=(f_s)_x$, with $y=t=0$ after differentiating. Then $F=E_m=\sum_{j=0}^m Z^j/j!$ and $G=F'$. Since $F'=F-Z^m/m!$, the pair is coprime and $F$ has simple roots. Calculation gives
$$
 R=-\frac{Z^{m-1}(mF-ZF')}{m!\,FF'} .
$$
At zero it has order $m-1$ and coefficient $-1/(m-1)!$, so the physical exponent is $1+1/(m-1)$. The remaining factor $C=mF-ZF'$ has degree $m-1$ and satisfies $C'=C-F'$. It cannot share a root with $F'$ or $F$, so it has $m-1$ distinct simple zeros. At $m=8$ the seventh-order center has exponent $8/7$. This family disproves a uniform bound on the order over all such solution families. It does not contradict the fixed homogeneous heat-mode result.

## 5. Analytic continuation

A loop of pole labels is a separate operation from wave continuation. For any positive $s$ the explicit rational waves above return identically on closed contours avoiding poles. For KdV the spatial fundamental pair at nonzero spectral parameter is obtained by applying the finite Darboux chain to $e^{\pm kx}$ with their hierarchy time factors. Every intertwiner multiplies the spatial Wronskian by $-k^2$ and has meromorphic coefficients. Thus the full two-dimensional monodromy is identity. Continuity of normalized transport in $k^2$ on a fixed regular loop includes zero. The explicit KP sectors are single-valued, without a claim that all KP data reduce to a two-dimensional spectral ODE. The projected curvature describes the chosen line in its ambient metric. It supplies no evidence of nonidentity analytic monodromy or of a resolution of a general singular spectral curve.
