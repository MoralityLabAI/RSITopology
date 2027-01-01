# A finite Newton tree for the curvature of a rational line

## Scope and statement

Take a family of projective lines $[P_s(x):Q_s(x)]$ in a fixed Hermitian two-space. Use orthonormal coordinates. The coefficients are germs of **convergent** complex Puiseux series at $s=0$, with one fixed determination for small positive $s$. Clear denominators and cancel the polynomial gcd over the field of germs. Homogenize the resulting coprime pair to degree $D=\max(\deg P,\deg Q)$. After shrinking the punctured parameter interval, there are no common zeros on the sphere. The case $D=0$ has zero curvature.

For the projected first jet of the meromorphic wave $\psi=g/f$, take
$$
 [P:Q]=[fg:fg_x-gf_x].
$$
This is the holomorphic extension of the line across its isolated removable chart defects. The positive curvature measure, in turns, is
$$
 d\mu_s=\frac{|P Q'-Q P'|^2}{\pi(|P|^2+|Q|^2)^2}\,d^2x .
$$
A regular value of a degree-$D$ rational map has $D$ preimages with local multiplicity. Pulling back the unit-mass spherical density $d^2z/(\pi(1+|z|^2)^2)$ gives $\mu_s(\mathbf P^1)=D$. The projected phase in the convention of [experiment 01](../THEORY.md) is $\exp(-2\pi i\mu_s(\mathrm{disk}))$.

**Theorem.** The recursion below terminates. In each chart the reduced initial pair has degree $e$. It gives the smooth limiting density off finitely many points and carries exactly $e$ turns after excluding its descendants. Each outgoing point of multiplicity $m$ sends $m$ turns to its subtree. On every power scale strictly between that point and the next chart, a disk about that center has limiting mass $m$. The sum of all component degrees including the original sphere is $D$. There is no residual positive mass between the listed charts. Up to finite nonzero dilation and bounded recentering in scaled units, every shrinking affine zoom with a nonconstant smooth rational limit off a finite set occurs in this list. Use the reciprocal coordinate at infinity.

This is a statement about limiting **positive mass and profiles**. It does not list subleading pointwise extrema carrying vanishing mass. A circle with a finite nonzero limit of its enclosed mass can occur on many intermediate scales even when the local smooth density there tends to zero.

The [Newton–Puiseux procedure](https://www.mdpi.com/2227-7390/11/10/2324) motivates repeated translation at face roots. We use the terminology of [DeMarco, §2](https://people.math.harvard.edu/~demarco/M2.pdf#page=5) for a *hole*, a common zero of a limiting homogeneous pair. The proof below concerns the curvature of one projective observation. It requires no rational-map iteration.

## Constructing the charts

1. Divide the pair by its least coefficient power of $s$. Keep the **full** primitive pair and also its specialization at zero. In the starting affine chart write the specialization as $H(A,B)$ with $A,B$ coprime. Record $e=\max(\deg A,\deg B)$. Each root of $H$ gives a hole of its multiplicity. If the maximum specialized degree is $n<D$, the hole at infinity has weight $D-n$. Process it using $x^D(P_s(1/x),Q_s(1/x))$ near zero. A single nonzero coordinate on the face is allowed.
2. At a hole $\alpha$ translate the **full** pair by $x=\alpha+z$. Let $\nu_j$ be the smaller of the valuations of the two coefficients of $z^j$, with zero coefficient assigned $+\infty$. For a hole of weight $m$, $\nu_m=0$ and $\nu_j>0$ for $j<m$. Coprimality gives $\nu_0<\infty$. Form the first joint Newton edge
   $$
   L=\min_{j<m}\frac{\nu_j}{m-j},\qquad
   z=s^L w,\qquad (P_{\rm new},Q_{\rm new})=s^{-mL}(P,Q)(\alpha+s^L w).
   $$
   The joint orders are the orders for a pencil $P+\xi Q$ with indeterminate $\xi$. Keep the actual coefficient **pairs** on the minimizing face.
3. All new orders are nonnegative. The maximum specialized degree is exactly $m$, since index $m$ survives, indices above it have positive order, and at least one lower term survives. If its gcd is $H$, then $m=e+\deg H$. There is no additional outgoing hole at infinity in this child chart. Recurse on finite roots of $H$. The absolute radius exponent adds $L$ to the previous exponent. Each translation adds the root times the previous scale to the center. A degree-zero chart can still split branches or supply a necessary center correction.
4. In a chart of absolute exponent $b$ a profile disk of radius $R$ has physical radius $Rs^b$. Compute its limiting flux from the reduced rational pair plus the multiplicities of the enclosed finite holes, provided none lies on its boundary. This also handles faces that are not monomials. Expansion about a simple root is an optimization, never a reason to discard a shared factor of a specialization.

## Why the recursion terminates

Choose a common parameter lattice $\frac1M\mathbb Z$ for the original primitive coefficients. Along any branch a step at weight $m$ refines the current lattice by a factor at most $m$. There is a useful exception. If a further hole still has the full weight $m$, the face pair is a constant vector times $(w-c)^m$. We have $c\ne0$ because a lower term survived. In characteristic zero the coefficient of $w^{m-1}$ survives too, so $L=\nu_{m-1}$ belongs to the old lattice. Thus genuine refinements are charged to strictly decreasing weights (or the terminal step). The product of the refinement factors is at most $D!$. Every positive step is at least $1/(M D!)$.

In either starting coordinate coprimality gives a polynomial Bézout identity $UP+VQ=s^B$ for some finite $B\ge0$ after clearing coefficient valuations. Here $U,V$ have integral valuation and $P,Q$ are the original primitive pair in that coordinate. Substitute the accumulated translations and dilations. All substituted coefficients of $U,V$ still have nonnegative valuation. The original pair has now gained a common power $\sum m_i L_i$, which cannot exceed $B$. This bounds depth, for instance by $\lfloor B M D!\rfloor$ in that coordinate. Finite branching finishes the argument. The bound is deliberately coarse. Near a path transition the initial ramification $M$ can grow arbitrarily large.

## Proof of the flux assertions

Let $F=(P,Q)$ be a pair with no simultaneous zero on the closed disk. With $z=c+Re^{2\pi i\theta}$, Green's formula gives
$$
 \mu(B(c,R))=\int_0^1
 \frac{\Re\left[(z-c)(\overline P P'+\overline Q Q')\right]}{|P|^2+|Q|^2}\,d\theta .
$$
Indeed $\Delta\log\|F\|^2$ is four times the squared determinant divided by $\|F\|^4$. A constant scalar normalization on a chart cancels in this formula. A common polynomial factor with zeros in the disk must be removed for the identity to represent smooth mass.

On a limiting circle avoiding the common zeros, the normalized pairs and their derivatives converge uniformly, with denominator bounded away from zero. For a specialized pair $H(A,B)$ the integrand splits into the reduced integrand and $\Re((z-c)H'/H)$. Its second mean is the number of enclosed roots with multiplicity by the argument principle. Consequently the limiting measure consists locally of the reduced curvature and point masses at holes. The reciprocal chart supplies the same calculation at infinity.

For $0<l<L$ the strict inequalities $\nu_j+lj>lm$ for $j\ne m$ select the single coefficient pair at $m$. After division by $s^{lm}$ the unit-circle values tend to $w^m v$ with $v\ne0$. The radial Euler derivative tends to $m w^m v$. The boundary mean tends to $m$, also for any fixed positive radius multiplier. At $L$ ties are possible. The new face, including its gcd, determines the answer there.

Use one such intermediate disk per edge, nested inside the incoming disk and disjoint among siblings for all sufficiently small $s$. Subtract all immediate child masses from each incoming mass, using $D$ at the root. The limiting difference is precisely $e$ by the polynomial degree identity. Telescope over the tree. Independently, compact regions of each reduced chart away from holes and the incoming direction have smooth convergence and can exhaust its $e$ turns. Their images at different nodes are eventually disjoint. Positivity and $\sum e=D$ imply that the mass left outside these regions can be made arbitrarily small.

For completeness, suppose another affine zoom has a nonconstant smooth limiting map off finitely many exceptional points. Pass to a subsequence comparing its radius and center to each of the finitely many active charts. With comparable radii and bounded scaled displacement it is equivalent to that chart, after a further subsequence giving a fixed affine transition. Otherwise transitions between the zoom and each chart escape on compact sets except possibly at one point per chart. This follows directly by writing the affine transition as $a_s+b_s w$ and taking limits of $b_s$ and the translated origin in the two coordinates. Use the same local coordinate for charts over a given point of the original sphere. Delete the finite exceptional points in both collections. The extra zoom would have a compact piece carrying positive mass disjoint from pieces already exhausting $D$, a contradiction.

## Which information survives a change of observation?

- A common meromorphic scalar is removed by projective reduction. A constant unitary change preserves the measure pointwise. A fixed invertible linear change preserves the joint coefficient orders, face holes and reduced degrees at every stage by invertibility. It can move half-flux radii by constant factors and distort profiles. The argument extends to parameter-dependent matrices with a convergent invertible limit.
- A singular reweighting can change exponents. For example $[x:s]$ becomes $[x:s^2]$ under multiplication of the second coordinate by $s$. A different wave or a different collection of derivatives changes the pair. The hierarchy belongs to a specified projection and path.
- The Puiseux hypothesis matters. A pair such as $[x:\exp(-1/s)]$ concentrates faster than every positive power of $s$. Finite power-series information cannot resolve that case.
- Integer turns can have identity phase. Neither branch counts nor the full curvature hierarchy imply nontrivial wave monodromy or curvature of the compatible Lax connection.
