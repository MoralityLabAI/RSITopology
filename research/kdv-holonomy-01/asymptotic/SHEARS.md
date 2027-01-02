# A large rotation with descendants costs extra mass

Use the regular setting and notation of [JUMPS](JUMPS.md). At a supported jump of factor $q$ let $s$ be the product of **later supported factors** along the chosen branch, or one if there are none. Put
$$
 p=\begin{cases}
 1 & s=1,\\
 \max(2,s-1)& s>1 .
 \end{cases}
$$
The extra one in the second line when $s=2$ is significant. For a closed parent containing $a+n$ raw points and incoming denominator $e$, we have
$$
 \boxed{q\ge32p\quad\Longrightarrow\quad
 e(q+3p+1)(q+3p+2)\le 6e(a+n)\le 6(d+1).}
$$
In particular **every** supported jump with $q\ge32$ costs at least $(q+4)(q+5)/6$ points in each parent. If another supported jump follows and $q\ge64$, the lower bound increases to $(q+7)(q+8)/6$. These last two statements use the argument below with $p=1$ and $p=2$ respectively, regardless of how large $s$ is.

## Which symmetries survive

At scales strictly after $\sigma$ the derivative-invariance argument of JUMPS works even for factors two and three. A nonzero coefficient of $D$ in the surviving combination forces consecutive highest degrees, because the top degree drops by one. This contradicts the nonzero root. The characters of $D^2,D^3$ are distinct for every nontrivial rotation. A space closed under both has an initial string followed by at most one further pivot one past the first gap. Its Wronskian has degree at most one. No such space is possible for the larger sign at a supported jump since $a\ge q$.

Thus there is a unique dominant flow $D^b$, $b=2$ or $3$. Its order $\nu y-2\beta$ or $\nu t-3\beta$ is strictly smaller than the other. The order of the center term cannot tie for the minimum. Along a path the only possible change of dominant flow after $\sigma$ is from two to three, by comparing these affine functions of $\beta$. Also $b\nmid q$. Otherwise every lower term of a reduced pivot would be at another pivot by closure under subtracting $b$, impossible. In particular a later jump of two must have a cubic chart. If $\nu t/3\le \nu y/2$, the total supported product contains at most one factor of three, from the first scale itself. When $t=0$ identically, it contains at most one factor of two. [The quadratic sign test](QUADRATIC.md) gives the stronger bound $q^2<a+n$ after the first scale when the second flow dominates.

## Which rows can move

If $b=2$, [the quadratic calculation](JUMPS.md#3-maximal-degree-and-mass) gives $6(a+n)\ge6j^2$ for $q+1\le 2j$, sufficient since $q\ge32p$. For $b=3$ use the shifted gaps $w<z<v$ there. Assume the claimed bound fails. Then
$$
 q+3\le v-w\le q+3p+2,\qquad
 9z(z-1)<9p(2q+3p+3)\le(q-3p-1)(q-3p-4).
$$
Indeed the first two inequalities follow by subtracting the hook bound from the failed estimate, and the last one by $q\ge32p$, $p\ge1$. Thus $|3z|\le q-3p-1$, and the trace gives
$$
 v-z,\ z-w\le q+2,\qquad v-2<q,\qquad v-w-3<2q .
$$

Shift the indices of **both** spaces by the dimension of the larger space. A lower term in its reduced basis must go from a pivot to a missing index by subtraction of a positive multiple of $q$. Thus it can only go from $v-3-3i$ to $w+3k$ with $i,k\ge0$ and $i<p$, and the drop must be exactly $q$. There are at most $p$ such rows. The smaller space omits one pivot at shifted index $a-n-1\ge-1$. No other pivot is $q$ or more above this omitted pivot since $v-2<q$. Consequently its reduced basis is a subset of the larger reduced basis. Indeed to make a row of the smaller space one could only add a multiple of the omitted lower row, and the rotation forbids this.

By multilinearity, after extracting the leading monomial both Wronskians are polynomials in $X^{-q}$ of degree at most $p$. Each nonzero location contains at most $p$ points **of each sign**, counting multiplicity. The $s$ conjugate descendant disks in the chosen child each require at least two points. Thus $s\le p$. This proves the result when $s>p$. Two boundary cases remain.

* **One movable row.** If $p=1$ the only possibility is one point of each sign at the same nonzero root. The changed row must occur in both spaces. For a change from degree $i$ to $b_0=i-q$, the relative coefficient in the larger normalized Wronskian is the one in the smaller multiplied by $(b_0-k_0)/(i-k_0)$, by the Vandermonde product, where $k_0$ is the omitted degree. This multiplier differs from one, so the two normalized binomials have disjoint nonzero roots.
* **Two movable rows and a later split.** If $p=s=2$, the next supported jump must have factor two and retain all four points, two of each sign in its closed parent. Any loss would leave fewer than the required four. Its scale is strictly after $\sigma$, so the chart is cubic. A smaller space of Wronskian degree two has either the pivots $[2]$ or $[1,2]$ after stripping an initial string. The added pivot must equal the original smaller dimension since the degrees of the two Wronskians agree. It is absent only in the first case. The string is common to both spaces and differentiation strips it without changing either Wronskian except by a constant. The pivot sets are now $[2]$ and $[1,2]$. Rotation forces the bases $X^2+c$ and $X,X^2+c$. Their normalized Wronskians are $X^2+c$ and $X^2-c$. All nonzero roots of the product are simple, contrary to support.

[KPShear.lean](../KPShear.lean) checks the narrowing arithmetic, the allowed indices and the two binomial obstructions. The passage from the KP flag to this arithmetic is the written argument above.

## A limitation of counting

Here is a negative control for attempts to iterate just the integer bounds. Take $j_0=10$, $j_{i+1}=3j_i+1$ and give level $i$ the two counts
$$
 A_i=j_i(j_i+1)/2,\qquad N_i=j_i(j_i-1)/2 .
$$
These are valid adjacent quadratic pivot counts. From level $i+1$ to level $i$ use a factor nine. It is odd, at most the available hook $2j_{i+1}-1$, and
$$
 A_{i+1}=9A_i+1,\quad N_{i+1}=9N_i+6j_i.
$$
Thus every individual bound and both sign budgets hold, yet $4(A_k+N_k)<441\cdot9^k$. Even the sign-by-sign inequalities permit products linear in the original mass. These numbers give **no KP example**. They omit the requirement that the nonzero root of the parent Wronskians actually realize the indicated child orders. This illustrates the compatibility problem left by the bounds.
