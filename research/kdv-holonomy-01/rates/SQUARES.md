# Fixed fields with unbounded ramification as d increases

This construction adds the sharp values **5 at $d=14,17$ and 7 at $d=21$** on regular arcs. It also gives a lower bound $\sqrt{6d}-O(1)$ for the class supremum. The field is fixed before the sequence of collision paths is chosen.

## Two fields and three exact witnesses

Use the two-seed construction of [WITNESSES](WITNESSES.md) with $g=G_1+G_2$ at $14,21$, and $g=G_1$ at $17$. The exact check [wide.py](wide.py) verifies the cleared bilinear and wave equations, and the square, squarefreeness and derivative conditions used in the three-sheet argument. The [data](wide.json) give the center coefficients.

| $d$ | Two free seeds | Orders | $h,t$ | First live indices on the cover, in residue order |
|---|---|---|---|---|
| 14 | $H_1,H_4+H_5/2$ | $10,5$ | $z^5,h/10$ | $5,6,2,3,9$ |
| 17 | $H_1,H_4+H_5/2$ | $10,8$ | $z^5,h/10$ | $5,6,2,3,9$ |
| 21 | $H_2,H_5-H_7/7840$ | $14,8$ | $z^7,h$ | $7,15,9,3,11,5,13$ |

Use $y=h^L$ followed by an invertible generic reparametrization. For each row the degree of the cover $r$ gives $H\ge rL-O(1)$ and $B=L+O(1)$ as in the [three-sheet proof](WITNESSES.md#why-the-rate-is-three-on-these-paths). At $d=21$ the [indicial test](BOUND.md) gives seven directly. At $d=14$ the only additional candidate is six. This requires three leading locations with at least four roots of one sign at each, on $Y=0,T\ne0$. The local inequality requires at least one opposite root at each. All fifteen points are used, with orders $12,3$. The small pivot sets in the [joint flag argument](SMALL.md#joint-flags) are $[3],[1,3],[1,2,3]$. Appending respectively $10,11,12$ gives coprime leading polynomials with the corresponding smaller ones at $Y=0,T=1$, checked in [test_wide.py](test_wide.py). This excludes six. The same recursive count applies with threshold five.

At $d=17$ the first and second Wronskian tests in [QUARTETS](QUARTETS.md) exclude six.

## Square identity in arbitrary rank

Choose $\ell$ free polynomial seeds $p_i$ and put $u_i=\partial_x p_i$, $v_i=p_i(x,-y,t)$. Treat $u$ as a column and $v$ as a row. Define $A_{ij}=\Omega(u_i,v_j)$ using [the primitive identities](TRIPLES.md#construction), $f=\det A$, and $V=A^{-1}u$. The column $V$ solves the two wave equations for $f$. For a direct verification put $q=(\log f)_x=2vV$ and $C_i=A^{-1}\partial_x^i u$. Then
$$
 C_{i+1}=C_i'+2V v C_i,\quad
 V_y=C_2-2(C_1v-Vv')V,\quad
 V_t=C_3-2(C_2v-C_1v'+Vv'')V .
$$
Expanding from $C_0=V$ gives $V_y=V''+2q'V$ and $V_t=V'''+3q'V'+\tfrac32(q''+q_y)V$, using $v_y=-v''$. Compatibility gives the KP equation since the residual is scalar and the column is not identically zero. Spatial monicity up to a constant fixes the bilinear integration term at infinity. Also, for any free seed $w$ the wave
$$
 \psi=w-\Omega(w,v)V
$$
satisfies both equations. The terms in $w'$ cancel by $2q'=4(vV)'$ and those in $w$ by $q_y=2(-v''V+vV_y)$.

At $y=0$ write $p$ for the column of the odd-time seeds. Then $A=pp^t+S$ with $S$ skew, since the derivatives in $x,t$ of the symmetric part agree and the initial constants vanish. For even rank put $p_0=\operatorname{Pf}(S)$, and for odd rank use the skew augmentation with last column $p$ and last row $-p^t$. The rank-one determinant identity gives $f=p_0^2$ on this slice. At a simple zero of $p_0$, $f_y=-f_{xx}\ne0$ and $\operatorname{adj}(A)u\ne0$. Indeed $p^t\operatorname{adj}(A)=0$ there. For even rank this follows by expanding $p^t\operatorname{adj}(S+pp^t)=p^t\operatorname{adj}S$ and using singular skew rank. For odd rank the adjugate of $S$ is the outer product of its vector of signed Pfaffian minors, whose pairing with $p$ is $p_0$ up to sign. Differentiating the determinant gives
$$
 f_y+f_{xx}=4p^t\operatorname{adj}(A)p'',\qquad
 f_y-f_{xx}=-4(p')^t\operatorname{adj}(A)p'.
$$
The second derivative term quadratic in $A_x$ vanishes because $A_x$ has rank one.

## Producing the orbit

Let $\ell\ge2$, $a_i=3i+1$ for $0\le i<\ell$, and put
$$
 R=\sum a_i=\ell(3\ell-1)/2,\quad M=3\ell-2,\quad
 r=6\ell-7,\quad j=2\ell-2,\quad U=3\ell-4 .
$$
Use the seeds $H_{a_i}$, replacing the last by $H_M+cH_{M+1}+\eta H_{M+2}$. Higher-degree perturbations will be allowed later. We claim that the square root has spatial order $R$ and an orbit with all $r$ residue classes on $t=z^r$.

Here are the coefficient details. At fixed $t$ row reduce the earlier heat seeds to $x^{a_i}$ by the unit triangular translation of heat time by $-t$. Apply the same constant changes on both indices of the primitive, treating $t$ as the chosen endpoint when integrating along the time variable. Between two reduced monomials the skew entries are
$$
 S_{ab}=\frac{a-b}{a+b}x^{a+b}.
$$
There is no integration constant since $a+b$ is not divisible by three. The Pfaffian with distinct positive indices has nonzero monomial coefficient. For instance its square is the determinant of the Cauchy matrix $2a/(a+b)$, nonsingular by partial fractions. The odd augmentation follows from the same determinant identity. With all original indices, the last seed can also be row reduced, giving just a nonzero multiple of $x^R$.

For a replacement by $H_n$, use the same monomial entries term by term in the last column, including $b=0$ when present. For $n=M+1$ there are additional constants at $x=0$. The entry with $a=3i+1$ has constant
$$
 \frac{2(-1)^i a!\,n!}{(i+\lfloor n/3\rfloor+1)!} t^{i+\lfloor n/3\rfloor+1}.
$$
This follows by integrating the product of the first derivative of the reduced seed at intermediate time $\tau$, proportional to $(\tau-t)^i$, and the second derivative of the last seed, proportional to $\tau^{\lfloor n/3\rfloor}$. The other terms vanish at zero. For $n=M+2$ no such constants occur by weight.

Divide by the original nonzero monomial coefficient. The $c$ term has weight $R+1$, highest $t$ power $j$, from the constant paired with $a_{\ell-2}$. Its coefficient is nonzero because the complementary Pfaffian is a nonzero monomial. For $\ell=2$ this includes the empty Pfaffian. The coefficients at $t^0,t^1$ are also nonzero by the distinct-index test, with last monomial degrees $M+1,M-2$. The $\eta$ term has weight $R+2$ and top $t$ power $\ell$ from the nonzero constant monomial of the last heat seed. Its coefficient is the nonzero complementary monomial with the extra index zero, using entry $1$ against a positive index and the odd augmentation when required.

Set $x=z^j X$. Since $3j-r=1$, after normalization and choice of $c\ne0$ the simple sheet at $X=1$ satisfies
$$
 X^r=B(zX^3)+\eta z^U X^{r-M}D(zX^3),\qquad
 B(0)=1,\quad D(0)\ne0 .
$$
Here $B$ has degree $j$ with its top two coefficients nonzero. The equation follows by removing $X^{R-r}$ locally and using $\ell r-jM=U$. These $r$ directions are conjugate since $\gcd(j,r)=1$.

## Why no residue class is lost

For the term $\eta^a z^{aU}$ of $X$ with $a\ge1$, keep only the constant coefficients of $B,D$. Lagrange inversion on $X^r=1+\eta z^U D(0)X^{r-M}$ gives coefficient
$$
 \frac{D(0)^a}{ra}\binom{(1+a(r-M))/r-1}{a-1}.
$$
This is nonzero whenever $1+a(r-M)$ is not divisible by $r$. As $2U=r-1$, the indices $j+aU$ cover every residue. Since $j(r-M)=U+(\ell-2)r$, the possible exception is precisely the zero residue. The initial coefficient covers $a=0$.

For the remaining class put $\eta=0$ and invert $X^r=B(zX^3)$. The coefficient at index $i$ in $X$ is
$$
 \frac{[v^i]B(v)^{(1+3i)/r}}{1+3i}.
$$
At $i=2j-1$ we have $1+3i=2r$, $j+i=r$. The numerator is twice the product of the two highest coefficients of $B$, nonzero. Generic $\eta$ therefore retains every residue. [KPResidues.lean](../KPResidues.lean) checks the modular arithmetic and rank choice. [squares.py](squares.py) computes the Pfaffian coefficients and [records](squares.json) for ranks two through eight. The indices in this file certify a live coefficient and need not be its first occurrence.

## Making the remaining divisors simple

All tests so far concern finitely many coefficients in $z$. Allow arbitrary sufficiently high heat powers in each seed. Their weights put them beyond all tested orders even after substituting $x=z^jX,t=z^r$. We show that one can arrange squarefreeness of $p_0$ at $t=1$ and simplicity of the auxiliary numerator there.

At each fixed $x$, the values of $p,p'$ and the independent entries of $S$ can be varied with full differential rank. For each seed vary its high-degree tail. The functionals on a variation $\phi$ are evaluation of $\phi,\phi'$ and the skew pairings with the other seeds. For the exponential seed $\phi=e^{xz+tz^3}$ the pairing with a polynomial $P$ is, up to sign,
$$
 e^{xz+z^3}\left(P+2\sum_{a\ge1}(-1)^a P^{(a)}z^{-a}\right)
   +\text{a Laurent polynomial in }z .
$$
This follows from the primitive integral by parts at the two endpoints. A dependence on all sufficiently high coefficients would make this exponential times a Laurent polynomial rational. The negative powers force the corresponding combination of the other seed polynomials to be constant, impossible by their independent positive initial orders and invertibility of the heat flow. Evaluation and first derivative are then independent. Thus we can prescribe the variations of the two evaluations and the skew entries separately. As in [WITNESSES](WITNESSES.md), finite minors already suffice for all $x$ by the univariate gcd criterion at the chosen seed tuple. To avoid any uniformity assumption when the tuple varies, first choose this finite tail space and then vary within it. The full-rank condition can fail at finitely many $x$ for a general tuple. The next paragraph supplies the uniform argument actually needed.

Build the tuple successively. For a fixed previous tuple the linear functionals of the **new** seed have full rank at every $x$ with a sufficiently long finite tail as just proved. Therefore one can avoid any prescribed codimension-two closed condition on the joint data at all $x$, by induction on the number of seeds. Explicitly, project the bad condition in the affine space of evaluations and skew entries to the previous data. The locus where the whole new fiber is bad has codimension at least two, and the locus where the bad fiber has codimension at most one has codimension at least one by the dimension bound. Avoid the first locus everywhere and the closure of the second at $x=0$ by induction. Then the second locus occurs at only finitely many $x$. At those points avoid the proper bad fibers. At the other points the inverse image of the bad condition has codimension at least two in the new seed parameters, so its union over the one-dimensional $x$ line is still avoidable. The induction may include any finite list of proper closed tests at $x=0$, since at that point one first avoids the locus of entire bad fibers and then the remaining proper fibers. This starts with the empty tuple. Leading coefficients can likewise be kept nonzero with distinct increasing degrees.

Apply this to $p_0=\partial_x p_0=0$. The Pfaffian is the generic even skew Pfaffian in these coordinates, using the free column $p$ when augmented. Its zero set is irreducible because it is the closure of the single congruence orbit of skew forms of corank two. The derivative does not vanish identically there. In even rank choose two independent restrictions of $p,p'$ to the two-dimensional kernel and use $S'=p'p^t-p(p')^t$. In odd rank take the augmented kernel spanned by the last basis vector and one coordinate vector, then vary $p'$ in that coordinate. Thus the bad condition has codimension at least two. This proves squarefreeness including all remote roots.

Finally choose $w$ with leading heat index $k\ge0$ distinct from every $a_i-1$, and with generic high tail. At zero times the leading coefficient of $\psi$ at spatial order $k$ is
$$
 \prod_i\frac{k+1-a_i}{k+1+a_i}.
$$
Indeed the Cauchy matrix of the leading terms gives a rational function in $k+1$ with those simple possible poles, limit one at infinity and zeros at the indicated indices by row duplication. The same computation at the top degrees gives unit leading coefficients. At $t=1$ the two evaluations and the primitive pairings of $w$ with all $v_i$ are independent by the same exponential argument, now using the highest negative powers arising from the independent $p_i$. At roots of $p_0$ use $\operatorname{adj}(A)u\ne0$ to avoid $g=f\psi=0$. Elsewhere $g,g_x$ have rank two as functions of the seed data. This gives simple, disjoint generic divisors on the square slice. All generic choices above can be made over the rationals by enumerating finite tails and testing the finitely many nonvanishing conditions.

With $k\ge1$ we have $d=4R+k-1$. Use $t=h=z^r,y=h^L$ and the previous contact and interpolation argument. It gives $B=L+O(1)$ and $H\ge rL-O(1)$ on primitive arcs. For large $d$ take the largest $\ell$ with $2\ell(3\ell-1)\le d$ and decrease it by one if the resulting $k$ is forbidden. This works since the forbidden congruence changes between consecutive ranks. Hence the coefficient grows at least as $\sqrt{6d}-O(1)$. The same extra-wave argument on the seven-sheet field works at $d=28$ using $k=0$ and equal orders, and at $d\ge29$ except $31$ using $k=d-27$ distinct from $1,4$.
