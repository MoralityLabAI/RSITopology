# The sharp rate for a specified field

Fix the rational field, wave, spatial coordinate, projection and finite collision point, as in [07](../fixed/README.md). The sharp coefficient is the least $R\ge0$ for which $H\le RB+C$ on the allowed arcs, with $C$ independent of the arc. Equivalently, when $B$ is unbounded it is the limsup of $H/B$. Use the least integral Bézout exponent. Orders are measured in the original arc parameter $h$.

Here is a **finite formula for that coefficient for any $d$**. It requires the field data. It also works for polynomial projective pairs beyond KP. Use convergent germs in two parameters, and on the open set of regular arcs assume fixed degrees with a unit spatial leading coefficient in at least one of the two coordinates. This includes monic polynomial $f,g$ with $P=fg$. Alternatively use the local Bézout exponent after Weierstrass preparation at the hole, consistently throughout. The formula for a global exponent must include the global cofactor data even if the depth is measured locally.

## 1. Read depth from root contacts

Use three distinct constant directions in the pencil $\alpha P+\beta Q$, chosen so the specialization has exact order $d$ at zero. At most one direction is excluded. Prepare the three monic degree-$d$ factors at zero. On an arc take two roots $A,C$ from different directions, and put
$$
 b=\nu(A-C),\qquad M(A,b)=\#\{\gamma<b:[h^\gamma]A\ne0\}.
$$
All roots here tend to zero. The contact is finite by generic reduction. Then
$$
 1+\max M(A,b)\ \le H\ \le d+\max M(A,b).
$$

For the first inequality, follow both roots through a Newton chart. Below their contact their common truncation selects a shared root of the initial pair. Indeed each of the two scaled pencil elements vanishes at the limiting position, including when one vanishes identically. Their directions are independent. No shared nonzero term is skipped. Before the next tie the initial pair is a nonzero vector times a monomial, making an earlier nonzero displacement impossible. The first tie at or above contact supplies one more edge. This also explains why using just poles and zeros of the wave can give the wrong answer.

For the converse, at the final edge of any branch the incoming pivot is nonzero in at least two directions. Each of these scalar polynomials has a degree-$m$ scaled limit and hence a root in the closed disk at this scale, by continuity of roots on bounded circles. These two roots agree through the preceding center terms. Any preceding zero-center edge consumes at least one unit of incoming weight, by the face tie. There are at most $d-1$ such edges. This gives the upper bound with the stated uniform error.

## 2. Which coefficients can be made live?

Take any common cover $z^e=h$. For each residue $j\bmod e$, let $s_j$ be the order **in $h$** of the first nonzero term of $A$ in that class, omitting empty classes. Define
$$
 V=\sum_j (b-s_j)_+ .
$$
At most $\lceil(b-s_j)_+\rceil$ terms in class $j$ precede $b$. All these positions can be occupied simultaneously by an invertible change $h\mapsto h/(1-\lambda h)$. Indeed the coefficient at $s_j+i$ has leading term in $\lambda$ equal to the first coefficient times $(s_j)_i/i!$ with rising factorial. This is nonzero because $s_j>0$. Avoid the finitely many bad choices for a given contact. Contact, first orders, $B$ and primitivity are unchanged. Thus the sharp rate is the same as for $\max V$, with an additive error bounded by $d+e$. This argument optimizes over admissible arcs. It does not assert that a sparse parameterization already gives this many edges.

## 3. Make the orders linear

Compute the unique inverse of the other coordinate modulo the unit-leading one over the meromorphic coefficient field. Its coefficients are quotients of analytic germs. Polynomial division by a unit-leading polynomial preserves integrality, so $B$ is the maximum of zero and the pole orders of these coefficients. For a local certificate use the prepared polynomial instead.

Take $e$ a common multiple of the orders of permutations of all the prepared roots, for example $(3d)!$. In the finite splitting field form all cross differences and all the sums
$$
 e^{-1}\sum_{k=0}^{e-1} \zeta^{-jk} A_{\pi^k(i)}
$$
over root indices $i$, residues $j$, and compatible permutations $\pi$ of order dividing $e$, with $\zeta$ a primitive $e$-th root. Drop identically zero functions. Include the norms of the others in a plane divisor together with discriminants of the squarefree root polynomials, cofactor numerators and denominators, and the exceptional loci for degree changes and generic cancellations. For a repeated root of one pencil use its distinct analytic branches. A repeated pencil factor does not itself create a shared root. One may take symmetric products over the distinct conjugates and clear any denominators.

Use [embedded resolution of plane curves](https://www.math.univ-lille1.fr/~popescu/2020-Combinatorics-plane-curve-singularities.pdf) to make the union normal crossing, blowing up the origin first. At a point above the origin let $u,v$ be local coordinates, with one or both axes in the divisor. On $u=U^e,\ v=W^e$ the roots are holomorphic. This instance of [Abhyankar–Jung](https://arxiv.org/abs/1103.2559) also follows by killing the two commuting permutations on a punctured bidisk and extending the bounded roots across the axes. Each included nonzero difference or sum is a monomial times a unit there, since its norm has zeros only on the axes. There are finitely many chart types by compactness of the exceptional fiber and local constancy of the orders away from crossings.

Every arc off the divisor lifts through these blowups. Set $w=(\nu u,\nu v)$ at a crossing. The entries are positive integers. At a smooth point of a single component use just the positive normal order, with the other coordinate inactive. For fixed residues of $w\bmod e$, the permutation $\pi$ around the arc is fixed by the cover, and the sums above are precisely the Fourier projections selecting each residue. Hence $b$ and the live $s_j$ are rational linear forms in $w$. The cofactor orders give $B$ as a maximum of linear forms including zero. Conversely every positive integral order vector in this chart is realized by monomial arcs with unit multipliers and blowdown. To ensure primitive parameterization one may use $u=h^{w_1}$ and $v=h^{w_2}(1+h)$, or a free tangential coordinate $h$ at a smooth point. A nontrivial local deck transformation fixing $u$ would have to rotate $h$, and cannot fix both terms of $v$. Blowdown is birational off the exceptional set.

## 4. Finite maximum and extremizing sequences

Subdivide each positive quadrant by the equality rays of the cofactor forms, so $B$ is linear in each cone. Keep the axes as limiting rays. For each chart, residue choice, ordered pair of roots and nonzero integral generating ray $w_*$ with $B(w_*)>0$, record
$$
 \boxed{\displaystyle \frac{\sum_j (b(w_*)-s_j(w_*))_+}{B(w_*)}.}
$$
The maximum of these rational numbers is the answer on the open set. On each cone $V$ is subadditive and positively homogeneous. Bounding it on the two rays therefore bounds it throughout. A ray with zero cost also has zero volume since $b\le B$ by Bézout evaluation at either root and divisibility of the other scalar by $x-C$. This extends to boundary rays by continuity, using the lattice sequences below.

For the reverse inequality take any positive interior vector $q$ of the prescribed residue class in the cone, and $w=q+eM w_*$ for $M\to\infty$. These orders are admissible even when the maximizing ray is an axis. Section 2 supplies the invertible final parameter change. Then $V(w)=eM V(w_*)+O(1)$ and $B(w)=eM B(w_*)+O(1)$. This proves sharpness including arbitrary additive constants.

**Arcs lying in the divisor.** Treat the finitely many original plane branches separately. On a normalization parameter $\lambda$, first reduce the pair over the fraction field, remove the common parameter power, specialize and retain only the requested $d$. In one parameter the same argument uses root expansions in $\lambda^{1/e}$ directly. Under $\lambda=h^M$ the orders are multiplied by $M$ and residue classes are merged by $j\mapsto Mj\bmod e$, taking the minimum first order within each class. An invertible change of $h$ realizes every unit factor. Evaluate the finitely many classes of $M\bmod e$ and take their maximum with the open-set result. For primitive arcs these branches have $M=1$ and bounded cost, hence cannot affect a positive asymptotic rate. A constant reduced projection contributes no hole. This procedure also handles arcs in the auxiliary divisor introduced only to compute the Fourier data.

[RateFan.lean](../RateFan.lean) proves the finite support bound, convex estimate and translated-ray obstruction to every smaller affine coefficient from these order data. [fan.py](fan.py) implements the final two-dimensional optimization on supplied monomial orders. Preparation, resolution and analytic realization are mathematical steps, not an automated plane-resolution package. The formula optimizes over arcs in a **specified** field. Maximizing over different fields of unrestricted degree at fixed $d$ is a further extremal problem.
