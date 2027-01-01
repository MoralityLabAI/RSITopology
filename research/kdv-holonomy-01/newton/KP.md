# Three scales in one fixed transverse KP solution

Use the normalization and auxiliary equations of [experiment 02](../higher/EXAMPLES.md). The field is $2\partial_x^2\log f$. For the first jet of $\psi=g/f$ the raw homogeneous coordinates are $P=fg$, $Q=fg_x-gf_x$. The [exact predictions](predictions.json) include the full space-time polynomials and residual numerators from [the PDE audit](../higher/families.py). All ten experiments restrict four fixed solution/wave pairs. The parameter $s$ tends to zero along the positive axis.

## A path transition and its fluxes

Fix
$$
 f=x^4+12yx^2+24tx+12y^2,\qquad g=f-x f_x,
 \qquad 12t=s^3,\quad y=s^p,\quad p>2 .
$$
The pole locations have scale $s$ because $s^{-4}f(sZ)\to Z(Z^3+2)$ with distinct roots. The projected flux splits across the following shrinking components. Each table entry gives an exponent $\lambda$ in $s^\lambda$ and a number of **turns exclusive of smaller components**.

| Path | Outer | Detached branch | Four inner branches | Total |
|---|---|---|---|---:|
| $2<p<9/4$ | $p/3$, 3 turns | $12-5p$, 1 turn | $p$, 1 turn each | 8 |
| $p=9/4$ | $3/4$, 4 turns, nonmonomial | merged | $p$, 1 turn each | 8 |
| $p>9/4$ | $3/4$, 4 turns | merged | $p$, 1 turn each | 8 |
| $y=0$ exactly | $3/4$, 4 turns | absent | absent | 4 |

These formulae follow from the balances below for all fixed real $p>2$. The general Puiseux theorem applies directly for rational $p$. At positive small $s$, $f$ is simple. With $y>0$ it has no root at zero and therefore no root shared with $g$. The polynomial $g=-3x^4-12yx^2+12y^2$ also has simple roots. Consequently $P,Q$ are coprime. On the axial path $g=-3x^4$ and an exact $x^4$ cancels from the raw pair before specialization.

### Outer scales

Direct differentiation gives
$$
\begin{aligned}
 P={}&-3x^8-48yx^6-168y^2x^4+144y^4
       +s^3(-6x^5-24yx^3+24y^2x),\\
 Q={}&s^3(-18x^4-24yx^2-24y^2)-48yx^5-192y^2x^3-576y^3x .
\end{aligned}
$$
For $x=s^b w$ and $b<1$, the leading term of $P$ has order $8b$. The smallest order in $Q$ is $\min(3+4b,p+5b)$. The first tie occurs at $b=\min(3/4,p/3)$. Divide out the face gcd **only for displaying the profile**.

| Range | Reduced outer map | Weight left at zero |
|---|---|---:|
| $p<9/4$ | $[w^3:16]$ | 5 |
| $p=9/4$ | $[w^4:6+16w]$ | 4 |
| $p>9/4$ | $[w^4:6]$ | 4 |

For $2<p<9/4$, the next tie is at $b=3-p$. Here $Q$ leads with $-w^4(18+48w)$ and $P$ is smaller by a factor of order $s^{4b-3}$. The simple root at $-3/8$ moves. About its exact continuation the width is $s^{b+4b-3}=s^{12-5p}$ since the leading $P$ is nonzero there after removing its own power. The fourfold zero at zero passes the four remaining turns inward. At $p=9/4$ the exponent gap vanishes, producing the nonmonomial degree-four profile directly. Along $y=0$ the reduced pair is $[x(x^3+2s^3):6s^3]$.

### Inner coordinates and the need for an arbitrarily long expansion

Write $u=s^{p/2}$, $v=s^3$, $d=u^3/v$ and $x=uZ$. Then
$$
 (P,Q)=v u^4 \left(u(P_0(Z)+dP_1(Z)),\,Q_0(Z)+dQ_1(Z)\right)
$$
with
$$
\begin{aligned}
 P_0&=-6Z^5-24Z^3+24Z,& P_1&=-3Z^8-48Z^6-168Z^4+144,\\
 Q_0&=-18Z^4-24Z^2-24,& Q_1&=-48Z^5-192Z^3-576Z .
\end{aligned}
$$
The four roots $\alpha$ of $3Z^4+4Z^2+4$ are simple and $P_0(\alpha)\ne0$. The identities in [Hierarchy.KP.simple](../Hierarchy.lean) certify both nonvanishings. Each root has a unique analytic continuation $a(d)$ solving $Q_0(a)+dQ_1(a)=0$ for small $d$. Set
$$
 x=u\,a(d)+u^2 w .
$$
After removal of the scalar $v u^5$, the limit is $[P_0(\alpha):Q'_0(\alpha)w]$. Thus the physical radius exponent is $p$, and the disk of scaled radius $L$ has limiting mass
$$
 \frac{L^2 |Q'_0(\alpha)|^2}{|P_0(\alpha)|^2+L^2 |Q'_0(\alpha)|^2}.
$$
The center must be known up to $o(s^p)$ to obtain this centered profile. If $a(d)=\sum a_j d^j$, terms in $u a(d)$ have exponents $p/2+j(3p/2-3)$. Include every nonzero term strictly below $p$. An equality term translates the limiting profile and must also be included for the centered formula. The Newton tree stores equality terms in the affine face itself.

**No fixed truncation length works uniformly as $p\downarrow2$.** The series for $a(d)$ cannot be a polynomial. A nonconstant polynomial of degree $n$ makes $dQ_1(a)$ have degree $5n+1>4n$ in $d$. A constant would have to be a common root of $Q_0,Q_1$, which have gcd one ($Q_1\bmod Q_0=-128Z^3-512Z$). There are infinitely many nonzero coefficients. For any one of them the corresponding exponent lies below $p$ when $p$ is close enough to 2. Missing the first such term displaces a fixed scaled disk by a diverging number of widths. The center can be calculated more efficiently by solving the implicit equation at finite $s$.

### Exact deepest test, $p=17/8$

The exponents carrying flux are $17/24$, $11/8$, $17/8$. The detached center starts at $-3s^{7/8}/8+64s^{5/4}/9$. Each inner center needs the six terms with exponents
$$
 17/16,\quad 5/4,\quad 23/16,\quad 13/8,\quad 29/16,\quad 2 .
$$
Their coefficients in order are
$$
\begin{aligned}
 &\alpha,\quad (20\alpha^2+8)/3,\quad -(416\alpha^3+224\alpha)/9,\\
 &-(27904\alpha^2+24064)/81,\quad
 (424448\alpha^3-11776\alpha)/81,\quad
 (305438720\alpha^2+196198400)/2187 .
\end{aligned}
$$
The next center term is order $s^{35/16}$, just $s^{1/16}$ smaller than one width as a power law. Its large coefficient delays convergence. The [measured fluxes](measurements.json) retain this effect. In particular a correct limiting degree inside a larger disk is insufficient evidence that the smaller disk already has its limiting profile.

## Identical polygons, different mass distributions

For a control keep $f$ and use the other legitimate wave $g=f_x$. Use $12t=s^3$ and translate the origin by $2s$ on **both** paths. For $x=sZ$ the scaled seed is $F=(Z+2)^4+12c(Z+2)^2+2(Z+2)+12c^2$ with $c=0,1$ and $y=cs^2$. Each polynomial $f,g,P,Q$ has exactly the same monomial support on the two paths. On the scale $s$ the pair is proportional to $[s F F':F F''-(F')^2]$. Up to a scalar the second coordinate specializes to
$$
 (Z+1)^2(Z^2+5Z+7)^2 \quad\text{or}\quad
 Z^6+12Z^5+66Z^4+206Z^3+408Z^2+516Z+241 .
$$
The latter is squarefree. The first gives three double centers of exponent $3/2$ and the second gives six simple centers of exponent 2. Both retain one turn on the original sphere. Even the combined support of the two projected coordinates misses the distinction until the face coefficients are used.

The KdV controls use $t=s^3/3$ and the adjacent staircase waves from [experiment 02](../higher/EXAMPLES.md). The cubic has three unit components at exponent 2. Six-pole KdV has six such components and a degree-two component at exponent $3/2$. Both retain one turn at fixed scale. These controls test recovery of the known law. The new multilevel split above is established here for KP.
