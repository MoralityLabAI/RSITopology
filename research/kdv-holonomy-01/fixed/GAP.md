# Why the fourfold hole is exceptional

This is a local result for a fixed rational KP solution **and a fixed auxiliary wave**. Use the [06 conventions](../orbits/PROOF.md). Work at a single finite point translated to $(x,y,t)=(0,0,0)$. Take tau and wave numerator $f,g$ polynomial in $x$ with analytic coefficients in $y,t$, with both spatial specializations nonzero polynomials. Assume the KP and auxiliary equations of [02](../higher/EXAMPLES.md) with $\psi=g/f$. We assume the local divisor splits on a finite Puiseux cover of each arc. Count distinct generic divisor points after reduction. The base field is complex.

For $d\ge3$ put $K=\lfloor(d+1)/2\rfloor$. On arcs with generically simple, disjoint local zeros of $f$ and $g$, **if $d\ne4$ then**
$$
 H\le d+1+(K-1)B .
$$
In fact the proof also works at $d=4$ except possibly when the two specialized orders are $4,1$ in some order. For arcs confined to a fixed exceptional plane-curve germ, the final section gives a separate strict rate gap. The result concerns sequences of arcs at this fixed germ, with $B\to\infty$. The theorem leaves open the best smaller slope at each excluded multiplicity.

## 1. What would be required at the first large denominator?

Let $N$ be the number of distinct local divisor points. As in 05, $d=N-1$ for nonzero sum of residues and $d=N$ otherwise. The residues of the logarithmic derivative are $+1$ at the simple zeros of $g$, $-1$ at those of $f$. Use the least denominator of the nonzero terms already selected in the center. At the first transition from $e<K$ to $F\ge K$, let the absolute exponent be $b$. The $F$ conjugate truncations define disjoint disks of points at order greater than $b$. Conjugation permutes the points preserving signs, so the disks contain identical counts of each sign.

For $F>K$ each disk contains at most one point. For $F=K$, since $N\le2K+1$ and $K\ge2$, each has at most two. If there are two of the same sign per disk, then one of $f,g$ has local order $m\in\{2K,2K+1\}$, and the other has order $\epsilon\in\{0,1\}$. If $\epsilon=1$ then $m=2K$. We show next that this case is impossible except at $m=4,\epsilon=1$.

## 2. The two leading profiles forced by the KP wave equations

Call the larger polynomial $a$ and the smaller $b_0$. If $a=g$ use the given wave on $b_0=f$. If $a=f$, reflect the transverse variable $y\mapsto-y$ and use the reciprocal wave on $b_0=g$. Indeed before reflection the reciprocal solves the adjoint pair with potential $U=2(\log g)_{xx}$ and $W=2(\log g)_{xy}$. Direct substitution uses $R=(\log\psi)_x$, $U=u+2R_x$ and $W=w+2(R_x+R^2+u)_x$. The sign on $W$ in the reciprocal time equation is reversed, as required by reflection.

Give $(x,y,t)$ weights $(1,2,3)$. Under $(x,y,t)=(sZ,s^2Y,s^3T)$ the leading term of $b_0$ is a nonzero scalar times $s^\epsilon Z^\epsilon$. Thus the scaled leading background has potential $-2\epsilon/Z^2$ and transverse potential zero. Let $s^j A(Z,Y,T)$ be the first nonzero weighted part of $a$. Up to a scalar the leading wave $V=A/Z^\epsilon$ satisfies
$$
 V_Y=V_{ZZ}-2\epsilon V/Z^2,\qquad
 V_T=V_{ZZZ}-3\epsilon V_Z/Z^2+3\epsilon V/Z^3.
$$
These equations follow by extracting the lowest weights in the auxiliary pair over the rational function field in $Z$. They determine every Taylor coefficient in $Y,T$ from $V(Z,0,0)$ by recursion. Therefore this initial value cannot vanish identically. It follows that $j=m$ and we may normalize $A(Z,0,0)=Z^m$.

Write $H_m=\exp(Y\partial_Z^2+T\partial_Z^3)Z^m$. The two possibilities are
$$
 A=H_m\quad(\epsilon=0),\qquad
 A=(Z\partial_Z-1)H_m/(m-1)\quad(\epsilon=1).
$$
For the latter, substitution of $(\partial_Z-1/Z)H_m$ into the leading equations verifies the claim. This step uses fixed space-time coefficients. An independent solution parameter could add lower-weight terms.

Set $\sigma=\min(\nu(y)/2,\nu(t)/3)$ along the arc, with $\nu(0)=+\infty$. At scale $s=h^\sigma$ at least one of the leading time coordinates $Y,T$ is nonzero. The monic degree-$m$ polynomial $A$ gives all $m$ limiting roots, counted with multiplicity. For example, this follows by uniform convergence on bounded disks and the argument principle on small circles enclosing its roots. The order-$m$ specialization leaves no other roots approaching zero.

A family of $K$ disjoint same-sign pairs must have $b\ge\sigma$, since all their points have order at least $\sigma$ and if $b<\sigma$ they would lie in the same disk. Thus their leading roots at $\sigma$ agree within each pair. If the scaled centers all approach zero, $A$ has a zero of order at least $2K$. Otherwise the conjugate leading coefficients form one orbit of size $p$ dividing $K$, where $p$ is the denominator of $\sigma$. Each root in that orbit has multiplicity at least $2K/p$. This follows by applying all rotations on a common Puiseux cover. In particular an integral $\sigma$ gives only one leading coefficient, even if later terms in the centers are ramified.

## 3. Exhaustion of the leading possibilities

The commuting heat flows give
$$
 3T H_m'''+2Y H_m''+Z H_m'=m H_m,\qquad
 H_m''=m(m-1)H_{m-2}.
$$
When $T\ne0$, a root of $H_m$ has multiplicity at most two by uniqueness for the third-order equation. For $T=0,Y\ne0$ all roots are simple by the second-order equation. The derivative of the second profile is $Z H_m''/(m-1)$. Thus away from zero the second profile has multiplicity at most three, or at most two when $T=0$. At zero its multiplicity is at most four.

* A single leading coefficient would require multiplicity at least four. The only remaining possibility is the second profile with $2K=m=4$ at zero. There $A=Z^4+4YZ^2-4Y^2$, which becomes $Z^4$ when $Y=0$. The [witness](WITNESS.md) uses precisely this cancellation after reflection.
* If $p=2$, then $T=0$. The required multiplicity is at least $K$. Only $K=2$ and the second profile could work. Its quartic above has four simple roots for $Y\ne0$.
* If $p=3$, then $Y=0$ and $3\mid K$. For $K\ge6$ the required multiplicity is at least four at a nonzero root. For $K=3$ the possibilities at nonzero $Z$, removing a factor $Z$ in degree seven, are
$$
 Z^6+120TZ^3+360T^2,\quad Z^6+210TZ^3+2520T^2,\quad
 Z^6+48TZ^3-72T^2.
$$
Each is a quadratic in $Z^3$ with distinct nonzero roots for $T\ne0$.
* There are no other denominators since $\sigma$ comes from the two KP times.

This eliminates all simultaneous same-sign pairs at entry outside the indicated exception.

## 4. From mixed pairs to the Lean hypotheses

Use $c$ for the normalization cost at entry exponent $b$. Write $W_b=\sum_i\min(\nu(z-a_i),b)$ at a center $z$ in the chosen disk. The [06 product estimate](../orbits/PROOF.md) gives $W_b\le c+b$. If at most one point is in the disk, the product or unique residue already bounds every descendant cost by $c+b$.

Suppose instead that two points of opposite signs remain in the chosen disk. In coordinates centered at the chosen root their factors are $X-u,X-v$ with $\nu(u),\nu(v)>b$. Up to a common unit the pair has the form
$$
 \left(E(X)(X-u)(X-v),\ \pm(u-v)E(X)+(X-u)(X-v)J(X)\right).
$$
Here $E$ is the product from outside the disk, with scaled initial polynomial nonzero at the center, and $J$ collects the remaining terms. After scaling, the first coordinate and last summand have initial polynomials divisible by the square of the centered variable. Whenever the residue difference contributes to the joint initial form it has a nonzero constant term. Therefore a common root at this center has weight at least two. The same argument applies at every later scale as long as both points are still inside the selected disk.

Consequently entry to weight one forces at most one close point and the cost bound $c+b$. If entry has weight two, follow that weight until a transition to weight one at exponent $b'\ge b$ and cost $c'$. At that transition at most one point is still close, so all subsequent costs are at most $W_{b'}$. At most two terms in the truncated product could have increased since entry. Hence
$$
 W_{b'}\le W_b+2(b'-b)\le c+b+2(b'-b)=c'+b .
$$
This is exactly the second rule in `FixedGap.Regular`. It is important to retain the original $b$ in this estimate.

## 5. Counting

[FixedGap.lean](../FixedGap.lean) proves the bound on the actual reachable tree given these two contact rules. Before crossing, with $j$ completed steps, weight $m$, previous exponent $r$ and current grid $e$, there is a nonnegative integer $k\le er$ with $j+m\le d+k$. A grid step consumes a new position. An off-grid zero-center step drops weight. If the target precedes the crossing this immediately gives $H\le d+1+(K-1)B$ since the normalization cost is at least its exponent.

If the first crossing enters weight one, write $\Delta\le b$ for the remaining cost. The remaining number of edges is at most $F\Delta$, because the weight stays one. With incoming weight $m$, $F\le em$ and $c\ge mb$. Thus $eb+F\Delta\le e(c+\Delta)$, giving the same bound.

If the crossing enters weight two, $F=K$, $e\le K/2$ by divisibility and $m\ge4$. Therefore $c\ge4b$. A weight-two segment up to $b'$ uses the $K$ grid. After the step to weight one, the remaining grid is at most $2K$ and the remaining cost $\Delta$ is at most $b$. Counting positions, including boundary ticks as in `double_segment`, gives
$$
 H\le d+1+Kb'-Kb/2+2K\Delta
 \le d+1+(K/2)\big(c+2(b'-b)+\Delta\big).
$$
Here the last inequality uses $\Delta\le b$ and $c\ge4b$. If the target itself still has weight two, take $\Delta=0$. Since $K/2\le K-1$, this proves the asserted estimate.

## 6. Paths contained in exceptional curves

The following extension concerns a fixed polynomial pair in all three variables, or analytic coefficients with a finite local discriminant locus. It is a written asymptotic argument. It covers paths on which cancellation or repeated factors persist before specialization.

For a generic nearby $(y,t)$ the local $f$ roots are simple. At a persisting multiple root the order-five pole in the KP flow forces its multiplicity $p$ to satisfy $48p(1-p)=0$, since time and transverse derivatives have lower order there. At an ordinary point of $u$, a generic zero of $\psi$ is simple by the leading second-derivative term in the auxiliary $y$ equation. At a generic simple $f$ root the indicial possibilities for $\psi$ are $-1,2$. The latter is excluded by the time equation, whose leading coefficient for order two is $-3$ from the spatial terms, with $w$ of pole order at most two. Thus the exceptional parameter set lies in the zero set of a nonzero local discriminant or resultant. Weierstrass preparation can be used to isolate the roots tending to the chosen finite point.

There are finitely many plane-curve branches at the fixed base point. On one such branch use its normalization parameter $\lambda$ and reduce the jet generically there first. A nonconstant input arc contained in it lifts to $\lambda=\lambda(h)$ of positive integral order $M$. Use [Puiseux normalization, Theorem 1.4.13](https://www.jirka.org/scv-mini/scv-mini.pdf#page=18). The inverse on the punctured branch lifts the arc off the origin, and the bounded lift extends across zero. If the reduced pair has a hole and defines a nonconstant projection, fix a finite certificate exponent $B_*$ in $\lambda$ and first exponent $b_*>0$ for that branch. Pullback bounds all costs by $MB_*$ and multiplies the first exponent by $M$, by the coefficient orders in the first face. In particular $b_*\le B_*$. Constant projections have no unresolved finite hole after reduction.

An elementary refinement suffices even without the two contact rules. Count separately the blocks on grids below $K$, at $K$, and above $K$. Off-grid zero steps are bounded by $d$ in total by weight loss. In any block whose grids divide $e$, all nonzero steps occupy distinct positions on the $e$ lattice. Allow $O(d+1)$ edges for these exceptions and boundary steps, uniformly over the arcs. If the path skips $K$, a jump above $K$ enters weight one and the 06 sparse-disk cap applies. The bound is $(K-1)u+O(d+1)$ for target cost $u$.

Otherwise enter $K$ at $b\ge M b_*$ from $e\le K/2$. Entry to weight one costs $c\ge2b$, giving $H\le K u-K b+O(d+1)$ by counting the remaining $K$-grid steps. For entry to weight two, $c\ge4b$. Up to a later drop at $b'$ the count is at most $Kb'-Kb/2+O(d+1)$. If the final grid stays $K$, the remaining count is at most $K\Delta+O(1)$. If it jumps to $2K$, the 06 sparse-disk rule now gives $\Delta\le b'$ and the remaining count is at most $2K\Delta$. In either case $u=c+2(b'-b)+\Delta$ implies $H\le Ku-Kb+O(d+1)$. This also covers a target of weight two by taking $\Delta=0$.

Since $b\ge (b_*/B_*)u$, the rate is at most $\max(K-1,K(1-b_*/B_*))<K$ on that exceptional branch. Finiteness gives a strict gap for their union. Thus such cancellations cannot supply a missing extremal rate. This conclusion does not give a uniform numerical gap across different fields or different base points.
