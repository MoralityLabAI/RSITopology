# How a local zero sets the concentration scale

## Observable and scope

Use the complex spatial slice, $s>0$ proportional to physical pole separation, $Z=x/s$, and the conventions of [KDV-HOLONOMY-01](../THEORY.md). All the examples are rational, with scaled poles uniformly separated on the paths used. A jet means a wave and some of its spatial derivatives. We observe a complex line in a **fixed** Hermitian space with its ordinary derivative. This fixes both how lengths are compared and how fibers at different points are identified.

Let $b$ denote the second coordinate in the chart $[1:b]$ with a holomorphic representative. The connection form, its positive curvature, and the mass inside a disk $D$ are
$$
 A=\frac{\operatorname{Im}(\bar b\,db)}{1+|b|^2},\quad
 dA=\frac{2|b'|^2}{(1+|b|^2)^2}\,d^2x,\quad
 M(D)=\frac1{2\pi}\int_D dA.
$$
In a regular affine chart throughout the disk, $M=(2\pi)^{-1}\oint A$. The signed horizontal return is $\exp(-2\pi i M)$. A loop cannot distinguish masses differing by an integer. A constant change to the reciprocal chart is unitary. One must account for singular chart transitions before using a boundary integral to recover **unwrapped** mass.

## Local theorem

Suppose the reduced observable at a finite center $\zeta$ is
$$
 b_s(Z)=s^{-k}R(Z),\qquad R(\zeta+z)=z^r U(z),
 \qquad r,k\ge1,\quad c=U(0)\ne0 .
$$
Here $U$ is holomorphic near zero. Cancel common factors first. For the first jet of a self-similar wave $\psi=s^\beta G(Z)/F(Z)$, $k=1$ and
$$
 R=\frac{G'F-GF'}{FG}=\partial_Z\log(G/F).
$$
A constant nonzero weight is absorbed into $U$. The result concerns a zero of this **reduced ratio**, which may have a different multiplicity from any zero of the field or of its tau function.

**The concentration radius is proportional to $s^{1+k/r}$. The mass at this center tends to $r$ in units of $2\pi$.** Indeed, setting $x=s\zeta+s^{1+k/r}w$ gives $b_s=w^r U(s^{k/r}w)\to cw^r$ with its derivative on compact sets. The pulled-back density converges locally uniformly to
$$
 \frac{2r^2 |c|^2 |w|^{2r-2}}{(1+|c|^2|w|^{2r})^2}.
$$
In particular for every fixed $L\ge0$,
$$
 \lim_{s\downarrow0}M\bigl(|x-s\zeta|\le s^{1+k/r}L\bigr)
 =\frac{r|c|^2L^{2r}}{1+|c|^2L^{2r}}.
$$
The integral follows by putting $q=|w|^2$ and differentiating $r-r/(1+|c|^2q^r)$. Taking $L\to\infty$ **after** this limit yields $r$. This is an iterated local limit. To obtain the exact half-mass asymptotic, bracket $|c|^{-1/r}$ by any two nearby positive radii, use the strict increase of the limiting profile and monotonicity of the finite disk masses, and let the bracket contract. This gives
$$
 R_{1/2}=s^{1+k/r}|c|^{-1/r}(1+o(1)).
$$
A competing power $x-s\zeta=s^{1+\gamma}w$, $\gamma>0$, has prefactor $s^{r\gamma-k}$. At every fixed $w\ne0$ the limit is zero for a narrower lens, infinity for a wider lens and nonconstant only at balance. Hence $s^2$ is the simple-zero rule for a first jet.

### Moving zeros and diminishing coefficients

Take $s=\lambda^m$ and allow the center $\zeta(\lambda)$ to move. In a local source coordinate $Z=\zeta(\lambda)+\lambda^b z$ suppose
$$
 b_\lambda=\lambda^{a-mk} z^r U(\lambda,z),\qquad U(0,0)\ne0 .
$$
Require continuity of the unit and its complex $z$ derivative near $(0,0)$. If $j>0$ and $a+jr=mk$, put $z=\lambda^j w$. The same disk profile holds at physical radius $\lambda^{m+b+j}$, or exponent $1+(b+j)/m$ in $s$. The extra chart factor $\lambda^b$ matters when nearby zeros separate. This argument applies to real exponents for positive $\lambda$. The [Lean proof](../Concentration.lean) uses integer weights after clearing rational denominators, and allows complex $\lambda$. It integrates the rescaled density on each fixed disk before taking the growing-disk limit.

### Global accounting and infinity

For a coprime rational ratio $R=N/D$ of degree $d=\max(\deg N,\deg D)$, the projective map on the compactified spatial plane has total mass $d$. The positive area formula above counts the regular target sphere $d$ times. Its exceptional branch values have area zero. The integral of the target density is $2\pi$. This proves the total. If $R\sim c_\infty Z^{-h}$ at infinity with $h>0$, the finite zeros contribute $d-h$. The reciprocal chart at $x=s^{1-k/h}w$ tends to $w^h/c_\infty$ off $w=0$, giving the remaining $h$ units. To avoid a possible inner singularity of this chart, integrate on fixed annuli first. These annuli eventually separate from all finite-center disks. Exhaustion and positivity bound any unaccounted mass by zero. For $h=k$ the outer part stays on a fixed physical scale, for $h>k$ it shrinks more slowly than the pole cluster, and for $h<k$ it escapes. Claims about local finite centers do not automatically describe this part.

## What is invariant?

| Change | What survives |
|---|---|
| Nonzero scalar rephasing or rescaling of a homogeneous pair | The pointwise line, curvature and return. The determinant of the pair and its derivative acquires the square of the scalar, exactly canceled in the normalized density. |
| Constant unitary ambient frame or local orthonormal coordinates within a given fiber | Curvature and conjugacy class of the loop. A real frame reflection can reverse the signed angle. |
| Fixed invertible ambient map with Euclidean metric held fixed | The limiting rational map is postcomposed by a degree-one Möbius map. Local degree, total mass and balanced exponent survive. The pointwise density, radii prefactors and phases generally change. |
| Varying the auxiliary wave, the observed derivative, or the approach path | Centers, apparent order, scale and even the observed degree may change. A singular $s$-dependent metric can change the exponent as well. |
| Physical pole data with the field fixed | The pole divisor and its continuation do not depend on a projected wave. The explicit meromorphic sectors below retain trivial analytic return. |

The invariant local quantity for this observation is the mapping degree carried by its resolved component. It is **relative to the chosen rational map**. Neither the curvature mass nor any individual phase is an invariant supplied by the PDE alone. A point-dependent ambient coordinate change also requires transforming the ambient connection. Differentiating a new moving basis as if it were fixed changes the experiment.

## Limits of the result

A denominator collision, an identically vanishing derivative, or a path lacking the stated local factorization needs a new chart or a different expansion. Omitting a lower-order term whose size is comparable to $s^k$ can invalidate the profile. For example, the critical transition in [the KP unfolding](EXAMPLES.md) gives a translated quadratic target on the resolved scale. No universal claim about arbitrary meromorphic KP data, spectral curves, or full infinite-dimensional parallel transport is made here.
