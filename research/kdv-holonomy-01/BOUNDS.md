# From pole resolution to a return bound

All matrix norms below are Euclidean operator norms. Reported phase errors are chord errors. A certificate needs both an analytic mesh hypothesis and numerical control. A coarse grid can skip a whole oscillation even with perfect sampled overlaps.

## Sharp stationary test

Write $p=R^2/(R^2+\ell^2)$, $v=p(1-p)$, $h=2\pi/N$. For the concentric stationary circle the exact edge retention is $1-4v\sin^2(h/2)$. At $p=1/2$ this is $\cos^2(h/2)$. Thus a threshold can be solved exactly and equality really occurs. For $B$ Bernoulli with success probability $p$,
$$
 e^{iph}m=\mathbb E e^{-ih(B-p)},\qquad
 |\operatorname{Im}(e^{iph}m)|\le \frac{h^3}{6}v[(1-p)^2+p^2],\qquad
 \operatorname{Re}(e^{iph}m)\ge1-vh^2/2.
$$
Use cancellation of the linear term, $|\sin z-z|\le|z|^3/6$ and $\cos z\ge1-z^2/2$ for real $z$. The real lower bound is positive for $N\ge3$. Bounding the argument by the tangent and summing over edges gives
$$
 |H_N-H|\le\frac{Nh^3v[(1-p)^2+p^2]}{6(1-vh^2/2)} .
$$
The signed argument defect has leading term $Nh^3v(1-2p)/6+O(Nh^5)$, so second order is sharp except at the balanced or degenerate weights. For $p=1/2$ the polygon returns exactly $-1$. No noise premise is used for the exact polygon.

[Fraction receipts](receipts/bounds.json) substitute $h<44/(7N)$ and lower-bound retention by $1-vh^2$. For $p=1/5$ the exact continuum distance from identity is $2\sin(\pi/5)>1$. Even subtracting the mesh upper bound gives a strictly positive distance for every recorded grid. The retrace is exactly identity. This certifies a separation algebraically, independent of the floating-point outputs.

## Why the two admitted cycles must differ

For the [matched cycles](receipts/pinned.json) let $N=127$, $p=1/5$, $h=2\pi/N$. The second weight is the smaller root of $q(1-q)=0.04/\cos^2(\pi/N)$. This gives exactly the same edge retention for steps $h$ and $2h$ by the double-angle identity. Both weights are below $1/2$. Since $\cos(\pi/N)\ge1-(\pi/N)^2/2>0.999$, $q(1-q)<0.041<0.05(1-0.05)$, hence $q<0.05$. Both retentions exceed 0.99 by $\sin t\le t$ for positive arguments here. The limits for one and two turns at these fixed weights have canonical angles $2\pi/5$ and $4\pi q<\pi/5$. Their gap exceeds $\pi/5$. The argument bound above also holds with step $2h$ for the second cycle. Both steps are below 0.1 radians. With $v\le1/4$ and $(1-p)^2+p^2\le1$ (also for $q$), each angular error is less than $127(0.1)^3/[24(1-0.1^2/8)]<0.006$ radians. Folding a signed phase to its distance from zero on the circle cannot increase that error. Thus their exact polygon angles differ by more than $0.61$ radians. This conclusion requires no decimal SVD results.

## General rank and contour

1. **Separation.** For monic $f$ with $d$ simple poles, minimum separation $\delta$, choose a circle of radius $0<r<\delta/2$ about one pole. On it $|f|\ge r(\delta-r)^{d-1}$ and
   $|\partial_x^j u|\le2(j+1)![r^{-j-2}+(d-1)(\delta-r)^{-j-2}]$ by the pole sum. A perturbation $\epsilon$ in the value of $f$ at a simple root has first-order root sensitivity $1/|f'(p)|\le\delta^{1-d}$ (fixed polynomial perturbation direction). For evenly shrinking root clusters this power is attained up to constants. Stable root assignment by nearest displacement is assured if every true step plus both endpoint location errors is less than $\delta/2$. Use continuously labeled lifts. No such assignment is certified through a collision.
2. **A computable speed.** For a $C^3$ full-column matrix $V$ let $m=\inf\sigma_{\min}(V)>0$, $J=\sup\|V'\|$, $K=\sup\|V\|/m$. Differentiating the projection gives $P'=(I-P)V'V^\dagger+\mathrm{adjoint}$ with off-diagonal blocks, hence $\|P'\|\le L=J/m$. For a simple wave jet here, $m\ge\inf |g|\,r(\delta-r)^{d-1}$ on an isolating circle. For cubic and KP around the positive root $\inf|g|\ge s-r$. Bound $J$ by the sum of absolute Fourier coefficients of the polynomial jet weighted by their frequency. This connects separation to the mesh without a claim that separation alone controls conditioning. Scalar cancellation or a better chart can improve a pessimistic bound.
3. **Retention.** With $h$ the maximum step, $\|P_{i+1}-P_i\|\le Lh$. For equal rank, worst retention is exactly $1-\|P_{i+1}-P_i\|^2$ by the principal-angle decomposition. In fact for $Lh\le\pi/2$ it is at least $\cos^2(Lh)$. Lift a unit vector horizontally along the subspace. Its spherical arc has length at most $Lh$, so its final real inner product with its start is at least $\cos(Lh)$. Projecting the start onto the final subspace does at least as well. A plane rotating on a single great circle realizes equality. Require $h\le\arccos(\sqrt{\tau})/L$ for retention $\tau$ if $L>0$.
4. **Condition and polar error.** If $\|\Delta V\|\le\epsilon\sup\|V\|$, $\epsilon K<1$ preserves rank by the reverse triangle inequality. One can take the aligned frame error $b=\sqrt{2}\epsilon K/(1-\epsilon K)$ since the perturbed range has sine distance at most $\epsilon K/(1-\epsilon K)$ and $2\sin(\theta/2)\le\sqrt2\sin\theta$. Aligning is permissible when comparing conjugacy data. Frame errors $\le b$ change an overlap by $\le e=2b$ by telescoping. Include extra overlap arithmetic error in $e$. With exact minimum singular value $\ge a>e$, perturbed retention is at least $(a-e)^2$. Enforce $a-e\ge\sqrt{\tau}$ to preserve admission.
5. **Unitary factors.** For square nonsingular $A=U S,B=W T$,
   $S Z+Z T=U^*(A-B)-(A-B)^* W$ with $Z=I-U^*W$. Integrating the right side between $e^{-sS}$ and $e^{-sT}$ over $s\ge0$ solves this Sylvester equation, giving $\|U-W\|\le2\|A-B\|/(\sigma_{\min}A+\sigma_{\min}B)$. The scalar constant is sharp for equal moduli. Thus per-edge error is $\le 2e/(2a-e)$. A unitary product costs at most the sum of its edge errors, capped at two. Errors of matrix multiplications themselves require an additional budget. The same norm bound controls the spectral Hausdorff distance for unitary matrices by the normal resolvent estimate.
6. **Smooth-mesh bias.** In a horizontal orthonormal lift $Q^*Q'=0$, let $M_j=\sup\|Q^{(j)}\|$ on a path of parameter length $T$. Taylor expansion of $Q(t+h)^*Q(t)$ gives $I-h^2Q'^*Q'/2+E$, $\|E\|\le M_3h^3/6$. The positive part has polar identity when $d_0=1-M_1^2h^2/2>0$. If $D=M_3h^3/6<d_0$, the total bias relative to exact horizontal transport is bounded by $T M_3 h^2/[3(2d_0-D)]$ using the square polar estimate on each step. Endpoint identification carries the actual continuum holonomy. Add the numerical edge budget above. With fixed per-edge error, unbounded refinement can make the worst-case guarantee worse.

### Lean scope

[Transport.lean](Transport.lean) proves overlap covariance, the frame-to-overlap error, telescoping gauge conjugation, trace invariance on closure, adjoint retracing, minimum-gain stability and no kernel under a strict gap, contractive products and the linear chain-error bound. Gain tests use matrix right-hand sides (single-vector tests embed by zero padding). Lean takes the input edge covariance and contraction hypotheses where used. The polar inequalities, principal-angle argument, analytic PDE and Taylor estimates are mathematical arguments above or in the theory note. They are outside the Lean proof.
