# A dimension-only formula by finite polynomial tests

The formula below gives the sharp coefficient at **every** multiplicity as a convergent series with nonnegative rational terms. It gives finite witnesses against any smaller coefficient. Evaluation is one-sided for unrestricted field degrees. A [finite stopping rule](CUTOFF.md) applies for each fixed degree bound.

## Quantifiers

A datum $f_0$ consists of one rational KP field, one fixed rational auxiliary wave and one fixed finite point. Use spatially monic polynomial tau and numerator in the three variables, as in the constructions here. Time-independent scalar factors are immaterial. Use the fixed affine first jet after generic cancellation on the arc and the least integral global Bézout exponent in the original integral parameter. Fix the order $d$ of the hole after reduction. For a class of such data the desired rate is
$$
 \rho_d=\inf\{R\ge0:\ \forall f_0\ \exists C_{f_0}\
              \forall\text{ allowed arcs of }f_0,\quad H\le RB+C_{f_0}\}.
$$
This is the supremum of individual fixed-field rates. A supremum need not be attained. The **regular** formula uses generically coprime raw jets, equivalently simple disjoint divisors on the affine line. It gives the same asymptotic coefficient for primitive arcs even if exceptional curves are admitted, by finiteness of those branches for each field. The **full** formula also allows arbitrarily ramified arcs confined to those curves. For a specified field the [finite ray formula](FAN.md) avoids the series entirely.

## The number

Set $a_0=0$. For $a_N$ take the largest of zero and the following finite list of rational numbers, retaining a number only when its polynomial test succeeds.

* Use $1\le B\le N$, $1\le e\le d$, $2\le k\le eB$.
* For each $i=0,\ldots,e-1$ choose a blank or an integer $0<j_i<k$ congruent to $i\bmod e$.
* Record the number
$$
 v=\frac{\sum_{\text{nonblank }i}(k-j_i)}{eB}.
$$

Then
$$
 \boxed{\displaystyle \rho_d=\sum_{N\ge1}(a_N-a_{N-1}).}
$$
The terms require only rational polynomial arithmetic. There is no tree, path length or limiting field among the inputs to a term. Each $a_N$ is rational, increases weakly and is bounded by $d$. The stronger ceilings in [the bound](BOUND.md) and [07](../fixed/GAP.md) apply to the regular version. Partial sums give certified lower bounds. No closed numerical classification is known here for all dimensions.

## Polynomial test

All unknown coefficients range over $\mathbb C$. Test whether the rational equations generate a proper ideal by a Gröbner basis. By the weak Nullstellensatz this is equivalent to existence. Express the disjunction that at least one of $c_i$ is nonzero as $\sum u_i c_i=1$ using fresh variables.

1. For every pair of spatial degrees $r,s\le N$ form monic $f,g$ of those degrees, total degrees at most $N$. Set all coefficients of the cleared KP bilinear equation and both cleared wave equations to zero, as in [profiles.py](profiles.py). These are identities in three independent variables before taking any arc. Form $P=fg,\ Q=fg_x-gf_x$.
2. Take time jets $y,t$ with zero constant through order $B$ in $h$. Use the resulting $P,Q$ modulo $h^{B+1}$. For the full formula also allow the reduction procedure below. In either case demand that both specialized coordinates vanish below index $d$ at the spatial origin, with some nonzero coefficient at $d$.
3. For the reduced pair of first-coordinate degree $D$, demand
$$
 UP+VQ=h^B\pmod {h^{B+1}},\qquad \deg_x U,\deg_x V<D .
$$
This forces generic coprimality and is equivalent to the exact exponent being at most $B$. After lifting, the right side is $h^B(1+hE)$. The parenthesized factor is invertible on the finite free quotient by the monic $P$. Lift its inverse there and divide by $P$ to finish. Conversely reduce the $Q$ cofactor modulo $P$ before truncation. A larger exponent than necessary only weakens the score.
4. Put $h=z^e$. Take a polynomial $Z(z)$ with exponents strictly between zero and $k$. In each live residue its first exponent is $j_i$ with nonzero coefficient. Leave the later coefficients free and the blank residues absent. Substitute $x=Z(z)+z^k X$. Test for some $0\le c\le eB$ at which every coefficient below $z^c$ vanishes and some coefficient of $z^c X^j$, $j>0$, is nonzero in at least one coordinate. The coefficient of $X^0$ at this order is unrestricted.

The fourth test is the simplification that makes the formula possible. A single translated pair, with a positive spatial index at lowest order, certifies the preceding center terms. Two independent constant directions can be chosen with a nonconstant initial polynomial at this scale and exact order $d$ at specialization. This avoids at most two bad projective directions. Each has a root in the closed disk by continuity of the scaled polynomials. The roots agree with $Z$ below $k/e$. The [contact argument](FAN.md#1-read-depth-from-root-contacts) forces every nonzero term as a translation.

## Full formula for exceptional curves

Include the regular cases first. For extra cases choose $1\le j<r+s$ for the raw monic gcd degree. Choose a plane polynomial $C(y,t)$ of total degree at most $N$, a coordinate $w=y$ or $t$ and $0\le a\le N$. Let $L=2B+2$. Choose time jets through order $a+\max(a+1,L)$ with zero constants. Demand
$$
 \nu C\ge a+\max(a+1,L),\qquad \nu C_w=a.
$$
Holding the other coordinate fixed, Newton lifting gives an exact arc in $C=0$ agreeing modulo $h^L$. The correction has order at least $\max(a+1,L)$ and the derivative keeps order $a$, so the excess over $2a$ at least doubles each iteration. The resulting series is algebraic in one parameter and converges.

Before substitution let $D_0=r+s$. Demand that every minor of size $D_0-j+1$ of multiplication by $Q$ modulo $P$ be divisible in $\mathbb C[y,t]$ by $C$. The columns are $x^iQ\bmod P$, $0\le i<D_0$. Use undetermined polynomial quotients of degrees bounded by the degrees of the minors. This enforces gcd degree at least $j$ on the exact arc by kernel dimension. Modulo $h^L$ require
$$
 P=J P_1,\quad Q=J Q_1
$$
with $J,P_1$ monic of degrees $j,D_0-j$ and $\deg Q_1<D_0-j$. Run tests 2 through 4 on $P_1,Q_1$.

The exact gcd $G$ is monic integral since its roots are integral. It divides $h^B J$ modulo $h^L$ by the lifted cofactor identity for $P_1,Q_1$. Reduction by $G$ shows that the remainder of $J$ vanishes modulo $h^{L-B}$. Since $J$ is monic of degree $j$ and $\deg G\ge j$, one has equality of degrees and $G\equiv J\bmod h^{L-B}$. Exact division preserves all tested coefficients. Conversely, an arc with genuine generic degree loss lies on a plane divisor of the raw resultant. This resultant is not identically zero for the nonconstant waves under consideration by [07](../fixed/GAP.md#6-paths-contained-in-exceptional-curves). On the irreducible component containing a nonconstant arc the indicated minors vanish identically. Some partial derivative of that component has finite order along the arc. All required degrees and orders are eventually included with $N$. A constant arc after reduction has no hole.

## Sharpness in both directions

**Coverage.** For an actual target edge take the preceding nonzero translations as $Z$ and the target exponent as $k/e$. By the least-grid rule and terminal tie of [05](../physical/PROOF.md), a common denominator including the target is at most $d$. The cost is at most $B$ and the positive pivot gives test 4. A previous zero-center step strictly decreases the weight. The number of occupied offsets in class $i$ is at most $\lceil(k-j_i)/e\rceil$. Counting also the target and the weight drops gives
$$
 H\le 2d+vB\le 2d+\rho_d B .
$$
Without any nonzero translations $H\le d$ directly. Thus the additive bound is uniform even though the definition permitted arbitrary field-dependent constants. In the Lean comparison one may take the runs with $H>d$ only, since the others are absorbed by increasing the additive constant. Each positive profile realizes unbounded depth within this restricted set.

**Realization.** Starting with a successful test, fix a solution of its coefficient system and keep that field forever. Pull the exact arc back by $h\mapsto h^M$ with $M\equiv1\bmod e$. Bézout cost is at most $MB$, and the positive-index minimum persists at absolute exponent $Mk/e$. The first orders of the live classes multiply by $M$ and their residues remain distinct. The invertible change from [FAN, section 2](FAN.md#2-which-coefficients-can-be-made-live) fills every integer offset below the new contact in each class. Thus
$$
 H_M\ge\sum_i\left\lceil M(k-j_i)/e\right\rceil\ge MvB
$$
over live classes. If $v>0$, the least cost grows by the 04 depth bound. In the regular case one can force primitivity by a transverse perturbation of sufficiently high order. In a parameter making one nonzero coordinate a monomial, add a term to the other at order coprime to the monomial degree, preserving the finite tests. For the full formula the multiple cover is allowed without perturbing it off the exceptional branch.

This proves that **any smaller coefficient fails in one fixed field**, irrespective of its additive constant. To exhibit such a field, enumerate the finite stages until a successful score exceeds the proposal. A nonempty rational polynomial system also has a solution over the algebraic numbers. Recover a witness by elimination or enumeration there. The field can depend on the proposed coefficient, outside the path sequence.

[SharpRate.lean](../SharpRate.lean) proves the support, dilation and least-upper-bound comparison with the field quantified before the unbounded dilations. Its hypotheses are coverage and realization of the finite profiles established here. The polynomial ideal and analytic lifting arguments are written proofs. [profiles.py](profiles.py) implements both stage definitions and exposes the constraints for checking individual witnesses. A failed search at a finite stage only excludes that stage.
