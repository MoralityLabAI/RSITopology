# What survives the collision?

**A result for a specified projector.** The full meromorphic auxiliary sector has identity return. For the fixed length $\ell=1$ wave jet of [the theory note](THEORY.md), the limiting projected curvature concentrates at a finer scale than the separation of the field poles. One can predict exactly which contours recover it. This calculation uses the polynomial wave pair and a fixed ambient derivative. It makes no claim of an intrinsic invariant of the PDE alone.

## Degree and flux

Write $x$ locally for $x$ in cubic KdV or $X$ in KP. Put $m=3,a=0,t=s^3/3$ for the cubic or $m=2,a=1,Y=-s^2/2$ for KP, $s>0$. In either case the homogeneous coordinates are
$$
 P_s=x(x^m-s^m),\qquad Q_s=aP_s-(m-1)x^m-s^m.
$$
They describe the normalized line via $[P_s:Q_s]$. A zero of $P_s$ is either zero or satisfies $x^m=s^m$ and in both cases $Q_s\ne0$. In particular the projector extends over each field pole. As a map of the compactified $x$ plane into $\mathbb{CP}^1$ it has degree $m+1$. At $s=0$ cancel the common factor $x^m$ to get $[x:ax-(m-1)]$ of degree one. This is a resolution of the wave-line chart on each slice. The field itself still diverges.

In a chart $[1:b]$ the real connection form is $\mathcal A=\operatorname{Im}(\bar b\,db)/(1+|b|^2)$ and
$$
 d\mathcal A=\frac{2|b'(x)|^2}{(1+|b|^2)^2}\,d\Re x\wedge d\Im x.
$$
This positive form patches on the sphere. The above formula also equals $2|P Q'-Q P'|^2/(|P|^2+|Q|^2)^2$ times area. A generic value has $m+1$ preimages since $Q-bP$ has that degree and no common factors. Change variables off the finitely many branch values and integrate $2/(1+|b|^2)^2$ on the target plane. The total flux is $2\pi(m+1)$ before collision and $2\pi$ on the canceled slice. This uses the positive real form convention, with phase $\exp(-i\int\mathcal A)$. Exponentiating a whole integer flux loses the degree. A single holonomy eigenvalue does not measure that integer.

## Two spatial scales

Set $x=sZ$ and $A(Z)=Z(Z^m-1)$, $B(Z)=-(m-1)Z^m-1$. The line is
$$
 [sA(Z):B(Z)+asA(Z)].
$$
On any fixed compact region avoiding $B=0$, it tends smoothly to the derivative axis. The disk $|Z-1|\le0.35$ contains a field pole but no zero of $B$. In the second-coordinate chart, the derivative of $sA/(B+asA)$ is $O(s)$ there. Its flux and the phase on its boundary are $O(s^2)$.

Now take any $\zeta$ with $B(\zeta)=0$. There are $m$ choices and none is a field pole. In the coordinate $x=s\zeta+s^2w$ divide the pair by $s^{m+1}$ and obtain
$$
 [A(\zeta+sw):aA(\zeta+sw)+wD(\zeta+sw)],\qquad
 D(Z)=-(m-1)\sum_{j=0}^{m-1}Z^{m-1-j}\zeta^j .
$$
This identity uses the divided difference of $B$ and avoids subtracting two leading powers. Since $A(\zeta)\ne0$, the line converges in all derivatives on compact $w$ sets to
$$
 [1:a+d w],\qquad d=B'(\zeta)/A(\zeta)=(m-1)^2\zeta^{m-2}.
$$
The actual wave derivative has a zero at $w=-a/d+O(s)$ by the implicit function theorem. The test circle uses the limiting center, not a fitted zero. Each zoom carries one unit of flux in the limit as the $w$-disk grows. Indeed its limiting coordinate is an affine bijection with target flux $2\pi$. For fixed large disk radii the $m$ physical disks are disjoint for sufficiently small $s$. Outside a fixed neighborhood of zero the canceled map is the smooth limit, including at infinity. Let the neighborhood shrink and the zoom radii grow after $s\to0$. Positivity and the total flux leave no other missing mass. Equivalently the limiting measure in the original coordinate adds $2\pi m$ at zero to the curvature of the canceled slice.

On
$$
 w=-a/d+\frac{e^{i\theta}}{2|d|},
$$
the limit coordinate $a+dw$ is a positively traversed radius-$1/2$ circle. Its projected return is $e^{-2\pi i/5}$. All sufficiently small such loops miss every pole and lie in a regular contractible patch. Their physical radii are $s^2/(2|d|)$ while the pole separations are proportional to $s$. The limiting turn can be varied continuously by changing the prefactor of $s^2$. This is a geometric, scale-dependent effect.

## Checks

[Exact and numerical receipts](receipts/collision.json) include polynomial gcds, leading coefficients modulo the equation of $\zeta$, all five sheets, and six values of $s$ down to $10^{-12}$. At each point a direct high-precision calculation in the original coordinate doubles quadrature size from 64 to 128 and increases working precision by 16 digits. The stable chart supplies independent float64 frames for Fourier and polar integration. At 512 nodes, all 30 circles retained at least 0.99996, with polar chord error below $1.65\cdot10^{-5}$. Across all sheets at $s=10^{-12}$ the high-precision continuum references are within $9.1\cdot10^{-25}$ of the limiting return. That last comparison is distinct from polygon error. The analytic limit does not rely on quadrature.

The [pinned check](receipts/zoom_pinned.json) finds cycle rank one for all 30 rings. Its largest matrix discrepancy against the independent SVD implementation is below $1.5\cdot10^{-13}$. The tested lines are one complex dimension, realified to two. This example needs no noncommutative geometric interpretation.

![Comparison of the two spatial scales](collision.png)
