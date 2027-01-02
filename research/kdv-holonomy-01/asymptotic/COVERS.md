# Linear growth when exceptional covers are allowed

There are two quantifiers in [08](../rates/FORMULA.md). Write $\rho_d^{\rm full}$ for the one allowing arbitrary integral pullbacks of curves on which the raw affine jet has a common factor. Here the sharp **order of growth** is linear:
$$
 \boxed{\quad d/5-6<\rho_d^{\rm full}\le\lfloor(d+1)/2\rfloor
                  \qquad (d\ge55).\quad}
$$
In particular the square-root lower estimate is not optimal in this version. The constants in this display have not been matched. The upper estimate is [06](../orbits/PROOF.md), applied after generic reduction. We construct fields proving the lower estimate. Their raw spatial orders are quadratic in the rank. The distinction matters for the regular version.

## 1. A background with a persistent root

Use the [binary transform and normalization of 08](../rates/SQUARES.md#square-identity-in-arbitrary-rank), with $H_i=\exp(y\partial_x^2+t\partial_x^3)x^i$. A bar means reflection of $y$. Choose $\ell\ge3$ and put
$$
 A=3\ell-5,\quad M=A+3,\quad r=M+A=6\ell-7,\quad j=2\ell-2 .
$$
Start with the $\ell-1$ core seeds $p_i=H_{3i+1}$, $0\le i\le\ell-2$. Put $u=(p_i')$ as a column, $v=(\bar p_i)$ as a row, $D=\Omega(u,v)$, $F_0=\det D$. A prime denotes $\partial_x$. The primitive has zero initial value at $(0,0,0)$ and its derivatives are
$$
 \Omega_x(a,b)=2ab,\quad
 \Omega_y(a,b)=2(a'b-ab'),\quad
 \Omega_t(a,b)=2(a''b-a'b'+ab'').
$$
Here $a$ is a forward free solution and $b$ is an adjoint one. For another positive-index heat combination $s$ define
$$
 P_s=\bar s-vD^{-1}\Omega(u,\bar s),\qquad
 U_s=s'-\Omega(s',v)D^{-1}u,\qquad
 L(s,b)=\Omega(s',\bar b)-\Omega(s',v)D^{-1}\Omega(u,\bar b).
$$
Thus $L_x(s,b)=2U_s P_b$ by differentiation. In the following slice identities take $y=0$.

* $F_0$ is a nonzero constant times $x^{2\sum_i(3i+1)}$, by triangular reduction of the earlier seeds as in [08](../rates/SQUARES.md#producing-the-orbit).
* $U_s=P_s'$ and $L(s,s)=P_s^2$. Indeed $D+D^t=2v^t v$ and $\Omega(s',v)+\Omega(u,\bar s)^t=2sv$. Substitute these in the derivative of $P_s$ and the Schur complement. Equivalently the augmented matrix has symmetric part the outer product of the augmented seed column with itself.
* For $n>0$ put $C_n=\prod_i(n-3i-1)/(n+3i+1)$. At zero times $P_{H_n}=C_n x^n$. At general $t$, positive and zero powers are obtained by multiplying each monomial $x^b$ in $H_n(x,0,t)$ by $C_b$, using the same product for $C_0$. Negative powers are possible only for $n\equiv2\bmod3$, and then are among $x^{-a_i}$, $a_i=3i+1$.

For the last statement reduce both core indices, with the terminal value of $t$ fixed, to the monomials $x^{a_i}$. The resulting matrix is $\operatorname{diag}(x^{a_i})\,T\,\operatorname{diag}(x^{a_i})$, $T_{ik}=2a_i/(a_i+a_k)$. In the primitive column for $H_n$, the coefficient at a monomial of spatial degree $b$ is multiplied by $2a_i/(a_i+b)$ with a further factor $x^{a_i}$. The subtraction in $P$ gives $C_b$ by the Cauchy identity (simple possible poles at $-a_i$, zeros at $a_i$ and limit one). The only extra terms are the integration constants. For $n=3s_0+2$ their values in the reduced column are
$$
 2(-1)^i a_i!\, n!\ t^{s_0+i+1}/(s_0+i+1)! .
$$
This is the integral along the third flow from [08](../rates/SQUARES.md#producing-the-orbit). They acquire multipliers $-(\mathbf1^t T^{-1})_i x^{-a_i}$. All multipliers are nonzero, as seen by the nonzero simple residues of the rational function $C_b$. In particular the top two negative coefficients as functions of $t$ have nonzero determinant for any two different indices congruent to two modulo three. Their ratios differ by a nonzero constant factor times $1/(s_0+\ell-1)$ as $s_0$ varies.

## 2. Field and wave

Choose
$$
 p=H_M+cH_{M+1}+\eta H_{M+2},\qquad
 b=p+\delta H_{M+3K},\qquad
 w=H_n+\text{a fixed finite higher heat tail},\qquad n\ge M+3.
$$
Here $K$ is a large integer. Take as final tau and numerator
$$
 f=F_0 L(p,b),\qquad
 g=F_0\big(U_w L(p,b)-U_p L(w,b)\big).
$$
These are polynomial border determinants. The field is $2(\log f)_{xx}$ and the wave is $g/f$. Add the last row $p'$ and column $\bar b$ to the original primitive matrix. Block elimination gives the displayed formulas for its determinant and the extra wave from $w'$. The [matrix verification](../rates/SQUARES.md#square-identity-in-arbitrary-rank) uses only the three primitive identities for the PDE and both wave equations. Equality of matching row and column seeds was needed only for the square identity. Nonzero spatial leading coefficients follow by Cauchy determinants on the highest degrees, taking the top index of $w$ distinct from that of $p$. The row and column degree lists need not agree.

Write $P=P_p$. At $\delta=0$ the square root on the slice is $P$ times the monomial square root of $F_0$. The [08 orbit and residue proof](../rates/SQUARES.md#why-no-residue-class-is-lost) applies directly, since division by that monomial preserves the nonzero sheets. Choose $c\ne0$ so that on $t=z^r$ the distinguished root has leading term $x=z^j$. Choose generic nonzero $\eta$ to keep every residue. Locally $P$ has exactly $r$ nonzero roots approaching the origin. Indeed the lowest spatial exponent over $\mathbb C(t)$ is $-A$ and at $t=0$ the order is $M$. The $r$ simple conjugate roots just described exhaust their difference. The other two roots are simple and nonzero already at $t=0$ for generic $\eta$. Thus $P$ is squarefree off zero over the parameter field.

## 3. Counting after cancellation

All orders in this paragraph are for the slice $y=0$. Suppress the common factor $F_0$ and call the resulting Laurent polynomials $F,G$. Their lowest powers of $x$ are
$$
\begin{array}{c|cc}
 & F & G\\ \hline
 t\ \mathrm{generic} & -2A & -3A+2\\
 t=0 & 2M & 2M+n-1 .
\end{array}
$$

For the first column, $F=P^2+\delta L(p,H_{M+3K})$. The perturbing adjoint solution starts at $x^M$ over $\mathbb C(t)$, so the perturbation has no negative powers by the spatial derivative identity. At $t=0$ its order is $2M+3K$. For the lower right entry the leading coefficient is a nonzero multiple of $n(1-2M/(n+M))$ by integration. For the upper right entry subtract a scalar multiple over $\mathbb C(t)$ of the $p$ row from the $w$ row so that the leading $x^{-A}$ coefficient of $P_w$ disappears. This leaves the bordered expression unchanged and the next exponent is $a=-A+3$ for a generic tail, by the two negative coefficients above. Only spatial derivatives are taken in this row operation. The leading coefficient in $G$ is now a nonzero multiple of
$$
 a\left(1-\frac{2(-A)}{a-A}\right).
$$
Indeed the lowest power of the modified $L(w,b)$ follows from its spatial derivative, as $a-A<0$. This proves the table.

Choose the higher tail so that at $\delta=0$, $G$ is squarefree off zero and disjoint from $P$ there over $\mathbb C(t)$. Here are details of the genericity arguments including the remote roots. Fix a nonzero time with simple nonzero roots of $P$. At any $x\ne0$ the values of $w',w''$ and all primitive pairings of $w'$ with the core and the last column can be prescribed by sufficiently high heat coefficients. As in [08](../rates/SQUARES.md#making-the-remaining-divisors-simple), testing a dependence on the exponential generating function produces $e^{xz+tz^3}$ times a Laurent polynomial plus a Laurent polynomial. The negative powers in the exponential multiplier force a constant linear combination of the column seeds. This is impossible by the independent positive starting orders of the seeds and invertibility of the heat flow. The two remaining evaluations are independent. Finite minors suffice uniformly on the punctured line by the gcd criterion in $\mathbb C[x,x^{-1}]$. Off $P=0$ the two conditions $G=G'=0$ have codimension two since the evaluations enter triangularly with nonzero diagonal $F$. At $P=0$ avoid finitely many hyperplanes since $U_p=P'\ne0$. Dimension counting now suffices. At time zero away from the origin the same argument works with $e^{xz}$, including for each perturbed column.

For any large $K$, $F(x,0)$ has simple nonzero roots for generic $\delta$, at which $P'$ is nonzero. In detail $P(x,0)=x^M R(x)$ with $R$ quadratic, and
$$
 F(x,0)=P(x,0)^2+2\delta C_{M+3K}\int_0^x P'(u,0)u^{M+3K}\,du .
$$
At either nonzero simple root of $P$, division of the integral by $x^{M+3K+1}/(M+3K)$ gives a quantity tending to $P'(x,0)\ne0$, by termwise integration. Thus the pencil after stripping its origin factor has no fixed zero. A generic member has only simple zeros in characteristic zero and avoids the finite zeros of $P'$ off the origin. Apply the preceding tail argument at time zero to obtain simple disjoint remote roots for $G$ as well. The tail dimension at zero can be taken independent of $K$: for distinct column monomials at $t=0$, primitive pairings on $H_i'$ have multipliers $2i/(i+b)$ times $x^{i+b}$ for each column monomial degree $b$. Together with $i,i(i-1)$ these are independent rational functions of $i$, with at most $\ell+3$ distinct positive column degrees. Clearing denominators shows that any sufficiently long consecutive block of high indices suffices, uniformly for $x\ne0$. Independent column combinations preserve full rank. One may fix the tail generically once over $\mathbb C$ for the countably many $K$, or impose just the finitely many nonvanishing conditions needed for each $K$ along with the finite valuation tests of the unperturbed pair.

## 4. Why the split can be made arbitrarily late

Let $\alpha=j/r>1/3$ and $Z=P_{H_{M+3K}}$. On $x=t^\alpha X$, $Z$ starts at $t^{K+M\alpha} c_K X^M$, $c_K\ne0$, since each extra three spatial degrees cost $3\alpha-1>0$. Likewise $P$ starts at $t^{M\alpha}c_0(X^M-X^{-A})$. The nonconstant part of $L(p,H_{M+3K})$ is obtained by integrating $2P' Z$ in $x$. At a selected simple sheet it has order $K+2M\alpha$ and nonzero leading coefficient. Up to nonzero factors the value at $X=1$ is
$$
 \frac12+\frac{A}{M-A}.
$$
All leading sheets are conjugate. The possible integration constant is an integral power of $t$ or a sum of such powers, and by homogeneity has order at least $K$ (each seed pair has weight equal to the sum of its two indices). Since $\gcd(j,r)=1$ and $0<2M-r=3<r$, $2M\alpha$ is nonintegral. Hence there is no cancellation. In particular the value of the perturbation on each sheet has order $K+O_\ell(1)$.

For precision about the other scales, the Laurent polynomials $F,G$ after multiplying by their respective clearing powers of $x$ are ordinary polynomials. Every perturbation coefficient tends to zero in $t$-order with increasing $K$ **on shrinking disks**, in the following sense. On $x=t^\lambda X$, $\lambda>0$, $X$ in a compact annulus, the terms from $H_{M+3K}$ have order at least $\min(1,3\lambda)K-O(1)$ by homogeneity, including any fixed number of spatial derivatives. Thus the simple nonzero local roots of the unperturbed $G$ retain their fixed contacts with one another and with the centers. The table of orders accounts for all local roots. The two roots of $F$ near each sheet of $P$ have mutual separation of order $K/2+O(1)$ by the simple-root expansion of $P$ and the nonzero perturbation value. For example, center at the exact root of $P$ and balance the square of its linear term against the perturbation constant. The perturbation derivatives there have order at least $K-O(1)$, so the limiting quadratic has two distinct roots. All constants implicit in these estimates can depend on $\ell,n$ and the unperturbed tail, and are independent of $K$.

The generic reduced wave therefore has one point at zero with signed order $2-A$, together with $2r$ local points from $F$ and $2r+n+A-3$ from $G$. All except the point at zero are generically simple and disjoint. At specialization the signed sum is $n-1\ne0$. The rule of [06](../orbits/PROOF.md) gives
$$
 \boxed{d=4r+n+A-3.}
$$
Choose $r$ largest of the form $6\ell-7$ with $5r\le d$, and put $n=d-4r-A+3$. Then $n\ge M+3$ and $r>d/5-6$.

## 5. Depth, cost and the order of quantifiers

On the primitive time axis first form the reduced first jet. Its first coordinate is the product of the **distinct** divisor factors up to a unit. At each divisor point the second coordinate equals the derivative of the first times the signed order. Interpolation as in [08](../rates/WITNESSES.md#why-the-rate-is-three-on-these-paths) bounds the least Bézout cost by $K+O(1)$ since only one partner at any point has contact growing like $K/2$ and all remote roots are simple and disjoint at specialization. The single point at zero has bounded contacts as well.

On the unperturbed pair at each selected sheet the derivative numerator has a simple root because $F$ has an isolated double zero and $G\ne0$ over the Puiseux field. This remains true using the same spatial powers stripped at zero as in the perturbed pair. Two independent pencil directions with nonzero derivative component have roots within order at least $K-O(1)$ of the sheet by the implicit function estimate. Indeed in the scaled chart the unperturbed derivatives lose bounded order and the perturbations vanish to order $K-O(1)$. The sheet contains every residue class by 08, including the integral class. The [contact argument](../rates/FAN.md) gives volume at least $rK-O(1)$. Hold this field and wave fixed and take $t=h^m$ for $m\equiv1\bmod r$, followed by generic invertible reparametrization. The volume lower bound multiplies by $m$ while the cost is at most $m(K+O(1))$. This proves a fixed-datum rate at least $(rK-O(1))/(K+O(1))$. Only now take the supremum over $K$. In particular every smaller coefficient than $r$ fails in a **single** field against every additive constant.

This calculation uses the large gcd on the exceptional time axis twice, to count $d$ and to bound the cost. Perturbing the axis off that curve restores the earlier large multiplicity and does not establish linear growth of the regular coefficient.

## 6. A larger coefficient on an arithmetic progression

The same fields give
$$
 \boxed{\rho_{18k+33}^{\rm full}\ge (18k+33)/3,\qquad k\ge0.}
$$
Keep $p,b$ and $f$ exactly as above. Replace the auxiliary wave by the last entry of the binary wave column for the bordered matrix, so its numerator is
$$
 g=F_0 U_p .
$$
This follows by solving the last equation after eliminating the core block. Cramer's rule makes it polynomial, with no dependence on the perturbed column. Its spatial top coefficient is nonzero by the same Cauchy evaluation, or by differentiating the top term on the slice and using weighted homogeneity. On the axis the Laurent numerator is precisely $G=P'$. At time zero its two nonzero roots are simple for generic $\eta$, since the quadratic after stripping $x^{M-1}$ has coefficients $M,(M+1),(M+2)$ times those of $R$. They avoid $P$ because the roots of $R$ are simple. The remote test in section 3 gives simplicity and disjointness with $F$ for generic $\delta$.

The orders of $G$ are $-A-1$ at generic time and $M-1$ at zero. All $r$ local noncentral roots of $G$ are simple and avoid the distinguished sheets at leading order. Indeed the leading profile in section 4 differentiates to $X^{-A-1}(M X^r+A)$ up to a scalar. At the persistent center the signed order is now $A-1$, and at specialization the sum is $A-1+r-2r=-M-1$. Both are nonzero, hence $d=3r$. All the hypotheses of the cost and volume argument in section 5 hold unchanged. In particular the $r$ additional roots of $G$ make only bounded contributions as $K$ grows. Taking $\ell=k+3$ gives the stated progression. This shows a limsup of at least $1/3$ for the full ratio $\rho_d^{\rm full}/d$.

[components.json](components.json) records four exact instances. The [Lean proof](../KPCovers.lean) checks the signed count and the slope implication for every $k$ under the same sequence hypothesis.
