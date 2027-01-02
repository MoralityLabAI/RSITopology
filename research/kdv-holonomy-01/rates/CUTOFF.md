# A finite stopping rule under a degree cap

For either version of the [sharp coefficient](FORMULA.md), restrict the total degrees of $f,g$ to at most $s$, allowing all their complex coefficients to vary. Write $R_{d,s}$ for this optimum, taking zero for the empty class. Then **$R_{d,s}$ is rational, is attained in any nonempty class, and can be computed by one finite stage**. In particular the unrestricted answer is also
$$
 \rho_d=\sum_{s\ge1}(R_{d,s}-R_{d,s-1}).
$$
This separates the unbounded field degree from every path and cost quantifier. At five the regular values cannot stabilize, by [nonattainment](TRIPLES.md).

The following bounds are deliberately very large. They give a terminating mathematical algorithm. Direct exploration of individual flags and square slices is far less expensive. These bounds do not estimate $\rho_d-R_{d,s}$.

## The cutoff

Assume $3\le d\le D=2s$ since a larger hole is impossible. Put
$$
 e=D!,\quad L=100(D+1)^{D+5},\quad T=L^2+L+3,\quad A=(L+1)2^T,
 \qquad J=4eA^2 .
$$
Choose
$$
 M=(4e^2 A+2d+1)J^2,\qquad N=10 e(M+1) A^2.
$$
Use the polynomial tests in [FORMULA](FORMULA.md) for stage $N$, keeping the **two field degree bounds** at $s$ and all other cutoffs at $N$. Let $a$ be the largest successful score or zero. Then $R_{d,s}$ is the unique rational with reduced denominator at most $J$ in
$$
 \boxed{[a,\ a+J^{-2})}.
$$
The following proof includes all constants so one can substitute smaller certified bounds for a particular family. In particular $J$ is a bound on the denominator of the optimum, not on every individual test score.

## Bounding the plane divisor

For a datum with regular arcs use three monic pencils $P+\lambda Q$ of spatial degree $D_0\le D$, with distinct constants chosen to have local order $d$ and be squarefree over the parameter field. There are finitely many excluded scalars by coprimality and separability of the nonconstant rational function $P/Q$. Include **all** their roots when forming the auxiliary plane divisor for [FAN](FAN.md), keeping only local roots for the depth calculation.

The following products in $y,t$ suffice. Drop identically zero factors.

1. Use the three discriminants and the products of differences between distinct pencils. For the Fourier data take each pencil, each $1\le p\le D_0$ and each character of the $p$-cycle. Form the monic polynomial in a new variable with roots the character sums over all ordered $p$-tuples of the pencil roots, allowing repetition. Remove the maximal power of the variable and use the resulting constant coefficient. This includes every possible first Fourier order, as a single root has cycle length at most $D_0$. A product of the nonzero sums does not require knowing which sums vanish identically.
2. Use the determinant and Cramer numerators for solving multiplication by $Q$ modulo $P$ against the constant one. For the exceptional-curve estimates below we will also bound the degrees of individual minors.

The first products are polynomials by symmetry. Assign weight $j$ to the coefficient at distance $j$ from the leading one. A symmetric polynomial homogeneous of degree $a$ in the roots has weight $a$ in these coefficients, so its degree in the times is at most $Da$ since each coefficient has degree at most $D$. Thus the discriminants and difference products each have degree at most $D^3$ and an individual Fourier product at most $D^{p+1}$. There are at most $3D^2$ Fourier products. The multiplication matrix entries have degree at most $(D+1)D$ by monic division, hence its minors have degree at most $2D^3$. Together the products in 1 and 2 have degree at most $L$.

## A uniform number of blowups

Here is a direct estimate for a reduced plane polynomial of degree at most $L$. Blow up the origin first and then separate and smooth the strict transform before finishing normal crossings with the exceptional axes. We use the [generic polar](https://webusers.imj-prg.fr/~bernard.teissier/documents/trieste.pdf#page=59) to count singular steps. For a reduced local equation $C$, let
$$
 I=\sum_{\text{branches}}\min(\nu C_x,\nu C_z),
$$
using the normalization parameter of each branch and two local coordinates $x,z$ on the plane. This is independent of local coordinates and multiplication by a unit by the chain rule. Initially $I\le L(L-1)$ by intersection with a generic first polar. Indeed choose the direction attaining the minimum on each branch and avoiding all global component factors, then apply the plane Bézout bound. The intersection count here is the sum of orders on the branches, equivalently the order of the resultant after generic projection. In monic projection each branch of multiplicity $m_i$ contributes $m_i$ conjugate factors of order equal to its normalization order divided by $m_i$.

At a strict-transform point of multiplicity $m$ choose $x$ generic and $C_z$ realizing the minima. In $z=xw$ the strict equation is $C(x,xw)/x^m$. Its $w$ derivative is $C_z/x^{m-1}$ on the transformed curve. The branch orders of $x$ sum to $m$. Hence the sum of the new $I$ values is at most $I-m(m-1)$. Multiplicity never increases since the restriction to the new exceptional line is the degree-$m$ tangent form in the affine chart. This proves a bound of $L^2$ on singular strict-transform steps along every chain. Once a single smooth branch remains, its intersection with each exceptional component through it is at most $L$. At creation this follows from the same tangent form, and later proper transforms only decrease that contact. Blowing up a tangency reduces it by one and creates a transverse new component. At a crossing with both contacts one, one last blowup separates the three directions. Including the first blowup gives the bound $T$.

Each point blowup in translated affine coordinates at most doubles polynomial degrees. Thus all orders on resolved axes of the products above are at most $A$. For each nonzero individual root difference or Fourier sum the same bound holds in base units. On the $e$-th root cover they are holomorphic factors of those products, so have nonnegative orders adding to the pullback order. They are monomials times units and their order coefficients lie in $e^{-1}\mathbb Z$. Coefficient forms for the cost are differences of two base orders, integral with absolute value at most $A$.

## Uniform denominators and near-maximizers

In the regular case every ray of [FAN](FAN.md) can be generated with nonnegative integral entries at most $2A$, by taking a coordinate axis or the equality of two cost forms. Consequently $B(w_*)\le 4A^2$, and the denominator of a positive ray quotient is at most $J$. Arcs contained in the auxiliary divisor but generically coprime can also be perturbed off it beyond any finite order, preserving the positive-index test and the cofactor identity. Equivalently their finite Newton chains and costs persist under such perturbations. Indeed the original polynomial coefficients through order $B$ determine every initial pair of cost at most $B$ after the same translations. The test at $B-1$ also preserves minimality.

For any such ray let $R$ be its quotient. Use the required residue class of integral orders and choose a positive offset $q$ with entries at most $e$ in that class. In a one-axis chart just use one entry. Put $w=eM w_*+q$. We need no control of which adjacent sector this vector lies in. The maximum of the cost forms changes by at most $2eA$ from $eM B(w_*)$, so $M\le B(w)\le N$. Each positive part of the contact minus a first order decreases by at most $2eA$ from its value at $eM w_*$. There are at most $e$ classes and $R\le e$ since the contact is at most the cost. By filling the positions in those classes we realize
$$
 H\ge R B(w)-4e^2 A .
$$
These are paths in the same fixed datum. A primitive choice is available as in the ray proof.

For the full version the genuinely exceptional branches have a similar bound. An irreducible plane component $C$ of the raw resultant has degree at most $L$. On a primitive normalization some partial derivative of $C$ has order at most $L^2$ by Bézout. The reduced Bézout exponent $B_*$ on that branch is also at most $L^2$. To see this, write the raw monic gcd as $G$. Multiplication by $Q$ modulo $P$ has $G$ in its image over the parameter fraction field. Choose a nonzero maximal-rank minor. Solving in independent columns by Cramer costs at most the order of this minor since $G$ is integral. A minor nonzero on the branch has order at most $L^2$ by its degree and Bézout. Clear the power, divide the identity by $G$, and reduce the cofactor modulo $P/G$. For a hole $B_*\ge1$.

On this normalization root orders are in $e^{-1}\mathbb Z$, so the one-dimensional quotient has denominator at most $e B_*\le J$. Passing to a multiple cover can only merge classes and decrease this quotient. Indeed the least integral cost scales exactly by the covering order, by uniqueness of the inverse modulo the monic reduced coordinate. Use a covering order between $M$ and $M+e$ congruent to one modulo $e$ to realize the unmerged quotient. Both the cost and derivative order are at most $N$, so this arc too is covered by the restricted stage. As in the open case we have $B\ge M$ and $H\ge RB-4e^2A$ after reparametrization.

Every fixed-datum rate is thus in a **finite** set of rationals in $[0,d]$ of denominator at most $J$. The class maximum exists whenever there is a datum. For its positive value $R$, combine the constructed path with $H\le aB+2d$ from finite coverage. It gives
$$
 0\le R-a\le(4e^2 A+2d)/M < J^{-2}.
$$
The zero case is immediate. Distinct rationals with these denominator bounds are at least $J^{-2}$ apart by cross multiplication. This proves the stopping rule. The last comparison and separation are checked in [SharpRate.lean](../SharpRate.lean). The resolution and algebraic bounds are written mathematics.

In [profiles.py](profiles.py) the stage functions take the keyword argument **degree** independently of the stage, and **certified_round** recovers the unique rational by finding the best bounded-denominator approximation to the interval midpoint. It checks membership even in a tie. The degree cap alone does not justify rounding a small stage. The cutoff or an independent proof of the requisite error bound is essential.
