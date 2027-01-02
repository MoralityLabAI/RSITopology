# A square-root obstruction at every supported split

Keep the [08 regular arc definition](../rates/README.md), with both wave equations, a polynomial monic field, a fixed rational wave, a finite point and the affine first jet. The arguments use the number of distinct divisor points **before specialization**. They are for simple disjoint generic divisors. By [08](../rates/FAN.md) the class coefficient is unchanged for primitive arcs allowing exceptional curves as well. Arbitrary repeated covers of curves with cancellation are a different problem.

Let $N=d+1$. Follow one branch of the Newton procedure through any target edge. Use the least common denominator $e$ of the terms already selected in the translating center. Count a jump to $eq$ with $q>1$ as supported when the selected open disk still contains at least two divisor points of $fg$. Signs may differ. Stop counting at the first unsupported jump. Disk inclusion prevents later recovery of the pair.

**Theorem.** At every supported jump,
$$
 \boxed{e(q+1)(q+2)\le6N.}
$$
If the supported jumps have product $g$ and number $j$ then
$$
 H\le d+1+gB,\qquad g^{2^j}\le(6N)^{2^j-1}.
$$
Here $H$ is depth to the chosen target and $B$ may even be an integral valuation cap. In particular the exponent is at most $1-2^{-j}$ on paths with at most $j$ such jumps. The bound at one jump has optimal leading constant $\sqrt6$. The [08 Pfaffian paths](../rates/SQUARES.md) have a first center term of order $(2\ell-2)/(6\ell-7)$ on the distinguished branch. Its denominator is $6\ell-7$ immediately and the root of the derivative numerator there stays on that grid until terminal contact. To see the last claim, on the square slice the chosen root of the square root is simple on the indicated cover. In the pencil $Q+\alpha P$ with $P=fg$ and $Q=fg_x-gf_x$, it is still simple there since $g$ is nonzero and $f$ is double. Lifting for sufficiently high transverse order $L$ stays over this cover. The shared center of two such roots has contact $L+O(1)$ and all residue classes. The cost is $L+O(1)$ by interpolation. The terminal edge adds no further translation.

## 1. The closed disk before choosing a child

Write $x=C(h)+h^\beta X$, where $C$ is the common truncation before this edge, $\nu h=1$, and $q$ is the denominator of $e\beta$ in lowest terms. The selected child center has $X\ne0$. The $e$ conjugates of $C$ give disjoint closed disks since distinct conjugates separate strictly before $\beta$. The stabilizer of each disk acts by all $q$-th roots of unity on $X$ by continuation around $h=0$ a multiple of $e$ times. Write $a\ge n$ for the two sign counts in one closed disk, with $a$ belonging to the larger polynomial there. Thus
$$
 e(a+n)\le N,\qquad a+n\ge2q.
$$
For $q=2,3$ these inequalities already give the theorem. In what follows take $q\ge4$.

## 2. A rotating flag in the zoom

Use the [local joint Wronskian construction](../rates/SMALL.md#joint-flags). Reflect $y$ and invert the wave when needed to put the larger count on the space with the added seed. All arguments here concern a **single** zoom. The choice of orientation may depend on that zoom. Both Wronskians are represented up to analytic units by spaces of simultaneous free solutions of the second and third flows near the original point.

Scale both seed spaces by $x=C+h^\beta X$. Take their limits as polynomial subspaces, allowing independent row operations on a Puiseux cover. Here is the justification without any condition that all original roots stay in the zoom. The coefficient of degree $k$ of any seed has order at least $\beta k$. Among the maximal minors of the coefficient matrix a nonzero one of least order exists, because the orders grow with the sum of column indices. Normalize it to the identity. By Cramer's rule every coefficient now has nonnegative order, with growth at least $\beta k-O(1)$, uniformly after shrinking the parameter disk. The bases limit to independent polynomials and derivatives converge on compact spatial sets. Inclusion survives by testing the smaller basis at the pivot columns of the larger one. The Wronskians of the limits are nonzero by the Vandermonde leading coefficient. Their degrees are $n,a$ by local factorization, since roots outside the closed disk give constants in the limit and every root inside contributes a linear factor. In particular the larger Wronskian has a nonzero root. Continuation by $e$ turns preserves both limiting spaces and rotates $X$ by a primitive $q$-th root.

At least one of the following three coefficients has negative order:
$$
 h C'(h) h^{-\beta},\qquad h y'(h)h^{-2\beta},\qquad h t'(h)h^{-3\beta}.
$$
Otherwise $C=0$ since its terms have strictly smaller exponents. A nonzero root at scale $\beta$ would then require $\beta=\min(\nu y/2,\nu t/3)$ by [08's first time scale](../rates/BOUND.md#1-the-field-at-the-first-space-time-scale). Here $e=1$, and $q$ would divide two or three.

Apply $h\partial_h$ to the normalized bases modulo their spans. The row operations differentiate into the same span, and the free time equations give $\beta X\partial_X$ plus the three displayed coefficients times $D,D^2,D^3$ with $D=\partial_X$. The differentiated normalized basis is bounded by convergent Puiseux expansions. Multiply by the power of $h$ which normalizes the most singular coefficients and take limits. This proves invariance under a nonzero constant combination of the three derivatives. For example the passage modulo the span can be performed by subtracting the normalized pivot columns, a projection which converges in this limit. Conjugating by the rotations separates the three characters since $q\ge4$. Thus the two spaces are invariant under at least one common pure $D^p$ for $p=1,2,3$. Invariance under $D$ alone would give consecutive degrees starting at zero and a constant Wronskian. This leaves $p=2$ or $3$.

## 3. Maximal degree and mass

For the larger space of dimension $l$ take its set $I$ of **highest** echelon degrees. It is closed under subtraction of $p$ when the result is nonnegative. The smaller space has a subset missing just one index $k$. Hence
$$
 a=\sum_{i\in I} i-\binom l2,\quad a-n=k-l+1,\quad k+p\notin I.
$$
Let $u$ be the least missing nonnegative index. The space contains every polynomial of degree below $u$. Choose the reduced basis with leading monomials at $I$ and zero coefficients at every other pivot. Rotation forces every non-leading nonzero term in the vector at degree $i$ to be congruent to $i$ modulo $q$ by uniqueness of the basis. At least one such term exists, since a monomial space gives only a monomial Wronskian. Its index is at least $u$, so
$$
 q\le h_*:=\max I-u .
$$

**Third derivative.** In each residue class modulo three let the first missing degree be $g_i=i+3c_i$ for $0\le i<3$. The $c_i$ count the pivots and sum to $l$. Sort $g_i-l$ as $w,z,v$ in increasing order. Summing the three arithmetic progressions gives
$$
 v+w+z=3,\qquad v^2+w^2+z^2=6a+5,\qquad
 h_*=v-w-3,\qquad a-n\le v-2 .
$$
The last bound uses $k+3$ among the gaps. With $D_0=v-w$ the key identity is
$$
 6(a+n)-(D_0-2)(D_0-1)
 =3z(z-1)+6(v-2-a+n)\ge0.
$$
Thus $(q+1)(q+2)\le6(a+n)$. Integer spacing in the middle gap matters.

**Second derivative.** Delete the initial string of $u$ indices and subtract $u$ from the rest. The result is $1,3,\ldots,2j-1$ for some $j\ge1$, by closure under subtraction of two and omission of zero. Thus $h_*=2j-1$, $2a=j(j+1)$ and $a-n\le j$ using $k\le\max I$. It follows that
$$
 (q+1)(q+2)\le2j(2j+1)\le6j^2\le6(a+n).
$$

## 4. Why a split that loses the pair cannot undo the bound

While no unsupported jump has occurred, use the [07 grid count](../fixed/GAP.md#5-counting). With $j_0$ completed edges and incoming weight $m$, one has $j_0+m\le d+k$ for a nonnegative integer $k\le e b_{\rm prev}$. Without an unsupported jump this proves the asserted depth bound directly since every exponent is at most its cost.

Suppose instead that the first unsupported jump occurs at $\beta$ with incoming grid $e$, weight $m$ and cost $c=A+m\beta$, $A\ge0$. For the target let $\Delta$ be its cost minus $c$. By [the sparse disk calculation](../orbits/PROOF.md#1-a-local-estimate-for-a-large-orbit) $\Delta\le\beta$, which uses only the absence of a second close point in the chosen disk. All later grids are multiples of the new one and bounded by $em$ by the least-grid rule. Count from $\beta$, an exact tick of the new grid. Later exponents differ from $\beta$ by at most $\Delta$ since weights are at least one. Grid positions cost at most $em\Delta$ steps and off-grid steps strictly drop weight. The incoming weight budget in the previous count pays for all such drops, giving
$$
 H\le d+1+e\beta+em\Delta\le d+1+e(c+\Delta).
$$
The final inequality follows from $(m-1)\Delta\le(m-1)\beta$. It does not require a bound of three on subsequent weights.

Finally for a supported jump $e\to f$ the inequality is $(f+e)(f+2e)\le6Ne$. Iterating $f^2\le6Ne$ from one proves the claimed exponent. [KPJump.lean](../KPJump.lean) and [KPDepth.lean](../KPDepth.lean) formalize the arithmetic and the recursion under explicit chart and contact hypotheses. In particular the integer bounds apply to the actual Newton tree and include constant translations.
