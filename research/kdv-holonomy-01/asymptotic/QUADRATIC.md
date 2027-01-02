# A sign test on the quadratic charts

In the regular setting of [SHEARS](SHEARS.md), suppose a supported jump after $\sigma$ has dominant flow $D^2$. Then
$$
 q\ \text{is odd},\qquad (q+1)^2\le a+n.
$$
Here $q$ is the new factor and $a,n$ count the two signs in the closed disk before the jump. The quadratic hook estimate alone allows $q$ almost twice as large. The following exclusion uses the signs of minors in a real matrix even though the arc and the Wronskians are complex.

## The polynomial spaces

Orient the flag by $a\ge n$. If the dimension of the larger space is $l$ and its initial pivot string has length $u$, the omitted degree is at least $l-1\ge u$. Differentiation $u$ times strips the common string from both spaces. Indeed it has a monomial basis of consecutive powers from zero, and expansion along those rows gives the shorter Wronskians up to constants. Closure under $D^2$ now gives the ordered degrees
$$
 I=(1,3,\ldots,2j-1)
$$
and the smaller flag omits the last one, since only that removal preserves closure. Hence $a=j(j+1)/2$, $n=j(j-1)/2$. Rotation invariance survives differentiation and requires $q$ odd by [SHEARS](SHEARS.md).

Assume $q\ge j$. The top degree is strictly less than $2q$. Write $m_i=X^i/i!$. In reduced echelon form the row of degree $i$ is $m_i$ for $i<q$ and
$$
 m_i+c\,m_{i-q}
$$
otherwise. The same complex $c$ occurs in all modified rows, since differentiating twice takes each such row above $q$ to the preceding row by uniqueness. The smaller space consists of all rows except the last. If $c=0$ there is no nonzero root.

## A determinant with simple zeros

Take either of the two lists of odd degrees as $I$ in the calculation that follows. Write $i_h=q+2h$ for the modified indices and $b_h=2h$ for their lower terms, with $0\le h<m$. We have $b_h<q\le i_k$ for all $h,k$. If $m=0$ the Wronskian is monomial. Otherwise divide it by the Wronskian of the pure top degrees. On $X\ne0$ this gives
$$
 \det(1+c X^{-q}M),\qquad
 M_{hk}=\frac{i_h!}{b_h!}\frac{P(b_h)}{(b_h-i_k)P'(i_k)},\qquad P(Y)=\prod_{i\in I}(Y-i).
$$
To see this, extract the row and column powers and top factorials. The original row at $i$ evaluates the falling factorial basis at $i$. Express evaluation at $b_h$ in this basis of evaluation rows by Lagrange interpolation. Unmodified rows reduce the determinant to the displayed submatrix.

Conjugate by $\operatorname{diag}((-1)^h)$ and multiply by $(-1)^{(q-1)/2}$. The resulting matrix is a positive diagonal scaling on the left and right of
$$
 \left(1/(i_k-b_h)\right)_{h,k}.
$$
Indeed the number of pivots above $b_h$ is $|I|-h$, and the number above $i_k$ is $|I|-(q+1)/2-k$. The extra minus sign comes from $b_h-i_k$. The Cauchy determinant formula now shows that every minor of size $r$ taken in increasing row and column order is strictly of sign $(-1)^{r(r-1)/2}$.

For completeness, the $r$-th exterior power in the usual ordered basis therefore has all entries strictly positive after an overall sign. By the positive matrix theorem its eigenvalue of largest modulus is simple and strictly dominant. Triangularizing the original matrix shows that the eigenvalues of the exterior power are all products of $r$ eigenvalues counted with algebraic multiplicity. Equal consecutive moduli at positions $r,r+1$ in decreasing order would violate strict dominance. Thus $M$ has distinct nonzero eigenvalues in modulus. This is the standard [compound matrix argument for strictly sign-regular matrices](https://www-home.htwg-konstanz.de/~garloff/JMAA-4.pdf). All nonzero roots of the Wronskian are simple since $X\mapsto cX^{-q}$ is unramified there.

## Why there is no mixed pair

At a point where a Wronskian of length $j$ vanishes simply, its increasing **vanishing** orders are $0,\ldots,j-2,j$, by summing their excess over the consecutive sequence. The only possible simple-root list for length $j-1$ includes $j-1$, which the larger list omits. This contradicts inclusion of the two spaces. A length-zero Wronskian is constant. Thus the product has only simple nonzero roots, ruling out support. We conclude $q<j$, as claimed.

## A cubic case with one progression

The same proof gives $2q\le h_*$ on a post-initial cubic chart whose larger pivot list after stripping is a **single** progression $a_0,a_0+3,\ldots,h_*$ with $a_0=1$ or $2$. Again only the last pivot can be omitted. If $2q>h_*$, rotation allows only the drop $q$ and $3\nmid q$. The changed rows have indices $i_h=i_0+3h$ starting at the first pivot at least $q$. The lower terms have degrees $b_h=i_h-q$. All coefficients in divided powers agree by $D^3$ invariance. We have $0\le b_h<q\le i_k$, and no $b_h$ is a pivot. As $h$ increases by one, the number of pivots above $b_h$ falls by one, as does the number above $i_h$. Indeed each open interval $(b_h,b_h+3)$ between successive lower degrees contains exactly one pivot. Thus the signs of $M_{hk}$ are a common sign times $(-1)^{h+k}$. The same determinant and simplicity argument applies. With **two** active progressions the counts above the lower degrees can fall by two, so the sign proof does not extend directly to the general cubic chart.

## A count that cannot be realized

Take $j=7$, $q=9$. The two counts $28,21$ would pay for nine copies of the counts $3,1$ at $j=2$. Yet on writing $s=cX^{-9}$, the normalized determinants are
$$
 1+1091475s-15471658125s^2,\quad
 1+6548850s-1327468267125s^2-6272287562165625s^3.
$$
Their product is squarefree even modulo 19 with degree retained. [test_signs09.py](test_signs09.py) checks the determinants separately by expanding the Wronskians, the signs of minors, and this finite obstruction. The argument for general $j$ is analytic and algebraic, outside the Lean audit.
