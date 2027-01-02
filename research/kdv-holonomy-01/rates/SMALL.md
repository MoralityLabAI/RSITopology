# The extra exclusions for five and six

On the regular arcs of [the bound](BOUND.md), the sharp class coefficient at $d=5,6$ is **$3/2$ at five and one at six**. This is a written refinement. Here the weights of both functions after spatial specialization matter. The arithmetic and polynomial inputs are checked by [test_small.py](test_small.py).

## Joint flags

Write $A$ for the function of larger spatial order $m$, and $F$ for the other of order $n$. In the balanced case use the given orientation. After reflecting $y$ and taking the reciprocal wave if necessary, $A/F$ obeys the forward equations on $F$ by [07, section 2](../fixed/GAP.md). Assume the usual monic KP tau normalization on both sides, up to constant factors. In fact the Darboux partner has the KP potentials of $g$, and a spatially monic tau with those potentials satisfies the bilinear equation by integration from infinity.

We can take the two Wronskians in [the first-scale proof](BOUND.md#1-the-field-at-the-first-space-time-scale) to be nested. At a regular spatial point solve $K\phi=A/F$ analytically, with $K$ the monic Wronskian operator for $F$. Both free residuals of $\phi$ lie in the kernel by intertwining. In the free basis of the kernel the residual coefficients form a closed one-form in the two times, since the free operators commute. Subtract the corresponding primitive combination of kernel functions. This gives a free seed extending across the spatial disk by the same Cauchy estimate. Appending it gives $A$ times the same nonzero gauge. A spatially exponential common gauge has no effect on the argument.

If the orders in the first space are $I$ of length $\ell$, the added order is $k=\ell+m-n$ by the Vandermonde formula, with $k\notin I$. A common initial string $0,\ldots,j-1$ may be stripped from the leading **polynomial** spaces by $D^j$, subtracting $j$ from all remaining indices. Both leading Wronskians change only by constants. The remaining indices are $I_i=i+\lambda_i$ with $i$ starting at zero and $\lambda_i$ a nondecreasing partition of $n$. This gives a short exhaustive list.

## At the first space-time scale

For two conjugate disks containing two points of the same sign each we need $m\ge4$ and $m+n\le7$. If $n=0$, the large profile is a heat polynomial. It has multiplicity at most two, and only simple roots when $T=0$. Two disks at a common leading location require order at least four. Two distinct leading locations require a nonzero double root when $T=0$.

For the other possibilities the following table lists **all** cases surviving either test. The code checks the nonzero repeated roots at $Y=1,T=0$ by factorization and a single order-four root by the ideal of the first four derivatives starting at order zero, on $Y=1$ and $T=1$. Weighted rescaling covers every nonzero pair of times.

| $(m,n)$ | Surviving large pivot set | Large polynomial | Small polynomial |
|---|---|---|---|
| $(4,2)$ | $1,2,4$ | $Z^4-4YZ^2-4Y^2$ | $Z^2-2Y$ |
| $(5,2)$ | $1,2,5$ | $Z^5-20Y^2 Z$ | $Z^2-2Y$ |
| $(4,3),(5,1),(6,1)$ | none | | |

Both survivors require $Y=0,T\ne0$, with all roots at zero. For an orbit of three disks containing at least two points each, the same-sign cases require $m\ge6$ and are excluded by the [07 small-background profiles](../fixed/GAP.md#3-exhaustion-of-the-leading-possibilities) including the pure cubic time slice. A mixed pair in all three disks requires orders $(3,3)$ or $(4,3)$. Their leading polynomials have no common triple root and no common root at $Y=0,T=1$, again checked across the flags. No larger orbit can have two points per disk.

## A smaller scale with all large roots retained

In either surviving case center at the mean of the $m$ large roots and take the first exponent $\beta$ at which these roots separate. The mean is analytic in the two times by preparation, and $\beta>\sigma=\nu(t)/3$. The polynomial flag in this zoom has the same **highest** degrees as the original pivot orders, and is invariant under $D^3$.

Here are details of this step. In the rescaled variable $X$ write $x=c(h)+h^\beta X$. All minors of the analytic seed coefficient array in powers of $x-c(h)$ are integral on the arc, and the minor on the original pivot indices is a unit. The scaled minors gain $h^{\beta\sum i}$. Divide by one of least order. A least one exists among indices of bounded sum. The row space then has a convergent polynomial limit by Cramer's rule, including convergence of spatial derivatives on bounded disks. The Wronskian of the limiting independent polynomials is nonzero. Its degree is the sum of their highest echelon degrees minus the triangular number. It must equal $m$, because all $m$ roots stay bounded in this zoom and all other roots are remote, by local factorization. Consequently the original pivot minor survives and is the unique surviving minor of maximal index sum. Minors of larger sum vanish and all other minors of equal sum had positive order before scaling. The nested smaller space limits to a subspace with highest pivot degrees componentwise no larger than its original ones. In the two cases its original indices are precisely the lowest $\ell$ of the larger set, forcing equality by inclusion. If a common initial string was present, the limit contains all polynomials below its length, and the same stripping works also for the limiting free $Y$ deformation.

For invariance, apply $h\partial_h$ to the normalized basis modulo its span. Basis derivatives of the row operations disappear. The resulting operator on the seeds is
$$
 (\beta X+h c' h^{-\beta})D
 +h y' h^{-2\beta}D^2+h t' h^{-3\beta}D^3 .
$$
The differentiated normalized basis stays bounded coefficientwise by Puiseux convergence. The last coefficient has order $3\sigma-3\beta<0$, strictly lower than the others since $\nu c\ge\min(\nu y,\nu t)\ge2\sigma$ and $\nu y>2\sigma$. Dividing by the last coefficient and passing to the limit modulo the convergent spaces proves the assertion. Differentiating instead in an independent transverse displacement $h^{2\beta}\eta$ at fixed center and scale gives the free $D^2$ derivative of each limiting seed. In particular the normalized transverse derivatives of both Wronskians are bounded and computable.

## Why a same-sign pair cannot be isolated

Translate the limiting variable to put its first degree-one basis polynomial at $X$. The small space has basis $X,X^2+a$. Write $b$ for the **first jump** in the Newton path from the integral grid to the half grid, assuming both disks contain a same-sign pair. The conjugate pair centers separate precisely at $b$. We have $\beta\le b$.

For degree four the last polynomial can be taken as $X^4+c$, since invariance rules out the cubic term. The large monic Wronskian is $X^4-2aX^2+c/3$. At a two-pair split this forces $c=3a^2$ with $a\ne0$. The small Wronskian is $X^2-a$. At either center the transverse derivative of the large polynomial is $-8a$ and its second spatial derivative is $8a$, by the free heat derivatives. Thus the small root must stay with the pair. Indeed at the actual critical point of the large polynomial the bilinear wave equation gives
$$
 (A_\eta-A_{XX})F=A(F_\eta+F_{XX})
$$
in scaled coordinates. Common gauges cancel in the identity. The multiplier on the left is a unit, and the other derivatives are bounded. For two roots separated by $\epsilon$ the critical value is $O(\epsilon^2)$ by local factorization. The simple small root is therefore within $O(\epsilon^2)$ of the critical point. As long as both large roots are inside a descendant disk, the small one is too. The incoming weight there is at least two by the residue product (three points, net residue of magnitude one).

For degree five, invariance gives the last polynomial $X^5+B_4 X^4+10aX^3+c$. The monic Wronskian and its derivative are
$$
 J=X^5+B_4 X^4/2-aB_4 X^2-5a^2X+c/6,\qquad
 J'=(X^2-a)(5X^2+2B_4X+5a).
$$
If $\beta=b$, the half-grid symmetry makes the centered polynomial odd. The first linear seed also centers at zero in that variable since its zero is analytic and the mean is analytic. Thus $B_4=0$. But $X(X^2-v)^2$ with $v\ne0$ has a nonzero cubic coefficient. This excludes that split.

If $\beta<b$, four roots are still together at some $s$ and one is separate. When $s=0$, the quartic cluster has $a=c=0$ and $B_4\ne0$. At the next split the quartic argument above applies. In detail, the limiting vanishing indices there are $1,2,4$ and $1,2$. Recenter at the mean of the four roots, analytic on the arc since the separated root is unique. Repeat the scaled-minor argument with these pivots in the first chart. The extra shrinking factor is $h^{b-\beta}$ and the term from differentiating the new center is negligible by its order at least $\sigma$. The resulting quartic flag is again invariant under $D^3$.

For $s\ne0$, a triple zero of $J'$ requires $a=s^2$, $B_4=-5s$. Just one small root stays with the quartet. It cannot follow the two conjugate half-grid centers. This leaves a possible isolated pair in each disk. We now bound its separation, using the time equation in addition to stationary invariance.

## A quantitative obstruction in the last case

Let $\gamma>b$ be the common within-pair separation order. We claim
$$
 2\gamma\le 3b-\beta .
$$
Use the chart at exponent $\beta$, writing $\lambda=h^\beta$. In this paragraph lowercase $z,P,Q$ denote the three **unscaled seeds** after removing any common prefix with the monic Darboux operator of that prefix. Its Wronskian is a unit, so all three solve the same regular dressed equations. Their orders at the base point are $1,2,5$, with leading coefficients normalized to one. Use primes for original spatial derivatives, and dots for differentiation along the arc divided by $t'(h)$ at fixed $x$. Thus
$$
 \dot v=v'''+(dy/dt)v''+l v'+qv
$$
for each seed, with $l$ analytic and $q$ a sum of an analytic term and $dy/dt$ times an analytic term. We have $\lambda\, dy/dt=o(1)$.

Solve $Q'=rP'+jz'$, $Q''=rP''+jz''$. Put
$$
 D=z'P''-z''P',\quad L=D/z',\quad M=zP'/z'-P,\quad H=r',\quad G=Q-rP-jz .
$$
The functions $D,z'$ are units with limits $2,1$, and $G$ is the large Wronskian divided by $D$. Differentiating gives $j'=-P'H/z'$, $G'=MH$ and
$$
 \dot G=L H+qG-\dot rP-\dot jz .
$$
Applying $z'-z\partial_x$ gives the exact identity
$$
 z'\dot G-z(\dot G)' =
 (D-zL'-z^2\dot{(P'/z')})H-zLH'
 +(z'q-zq')G-zqG'+z'M\dot r-zM\dot H .
$$

In the first chart use hats for $G/\lambda^5,M/\lambda^2,H/\lambda^2$. Their limits are $6J,X^2-a,30(X-s)^2$, respectively. This follows by taking the two normalized Wronskians and $G'=MH$, or by the echelon basis directly. The normalization uses spatial leading coefficients one. The first seed satisfies $z/\lambda\to X$, and $\dot r\to60$ in this chart. For the last assertion $r_t$ tends to $5!/2$ by the base orders. Also $r_y=O(\lambda)$, by differentiating the two defining linear equations and using that $Q-rP-jz$ with coefficients frozen at the evaluation point has third and fourth derivatives of orders at least $2\beta,\beta$. These follow from the scaled basis, since the frozen combination has value $O(\lambda^5)$ and first and second derivatives zero, and the two lower pivot minors are units in their scaled bases.

Suppose $2\gamma>3b-\beta$. Write the two roots of $\widehat H$ as $v\pm\delta$, so $v\to s$, $\nu\delta=b-\beta$ and put $u=\delta^2$. To see their separation, rescale the quartet once more around its mean by $h^{b-\beta}$. The monic limiting polynomial has two distinct double roots, so its derivative has two corresponding simple critical roots and one simple midpoint. The single small root is fixed under conjugation and thus goes to the midpoint. The two outer critical roots belong to $\widehat H$ by the factorization. Their values of $\widehat G$ are $O(\delta^2 h^{2(\gamma-\beta)})=o(\delta^5)$, by the same two-root estimate on the last scale with the two remote factors restored. At $v$ the value is $O(\delta^4)$.

At $v$, $\widehat H=-30u+o(u)$ and $\partial_X\widehat H=o(u)$ by factoring off $(X-v)^2-u$ with limiting cofactor 30. Write $M_0=\widehat M(v)$. The time identity divided by $\lambda^2$ now gives
$$
 0=-60u+60 M_0+o(|u|+|M_0|).
$$
For clarity, in scaled variables the differential operator $\lambda^3\dot{\ }$ acting on a normalized germ is a sum of $h\partial_h$, $\partial_X$ and a zeroth-order term with coefficients tending to zero. This follows from $3\beta>\nu t$ and the order of the center, as for the invariant-space argument. At the moving evaluation point $v$ the chain rule only adds another vanishing coefficient times $\partial_X$. Puiseux differentiation $h\partial_h$ preserves order. For $\widehat G$ use its value $O(u^2)$ and $\partial_X\widehat G=\widehat M\widehat H$. For $\partial_X\widehat G$ use this product and its derivative $O(u)$ at $v$. These estimates kill the left hand side. The $q$ terms vanish at the indicated order by $\lambda\,dy/dt=o(1)$, and $\lambda^3\dot{\widehat H}$ with the corresponding scaling correction tends to zero. Hence $M_0=u+o(u)$.

On the other hand integrate $\partial_X\widehat G=\widehat M\widehat H$ between $v-\delta$ and $v+\delta$. Dividing by $30\delta^5$ and using $X=v+\delta w$ gives the nonzero limit
$$
 \int_{-1}^1 (1+w^2)(w^2-1)\,dw=-8/5.
$$
Indeed the linear term of $\widehat M$ integrates to zero against the constant cofactor, while the derivative of that cofactor tends to zero. The quadratic coefficient of $\widehat M$ tends to one. The two endpoint values were $o(\delta^5)$, a contradiction.

### The other quartet in degree five

For $s=0$ and $B_4\ne0$ the same separation bound $2\gamma\le3b-\beta$ holds. Keep the normalization in the first chart, but put the origin at the actual zero of $z$. This is an analytic center by simplicity. The two roots of $\widehat M$ are $v\pm\delta$, with $\nu\delta=b-\beta$ by the quartic split. We have
$$
 \widehat M(X)=M_0+(1+o(1))X^2+o(1)X^3+\cdots,\qquad
 \widehat H(X)=H_0+(12B_4+o(1))X+(30+o(1))X^2+\cdots .
$$
Here the linear coefficient of $\widehat M$ vanishes exactly by differentiating $zP'/z'-P$. Its two roots give $v=o(\delta^2)$ and $M_0=-\delta^2+o(\delta^2)$ by subtraction and addition. If the claimed bound failed, the values of $\widehat G$ at both roots would again be $o(\delta^5)$ by the two-pair estimate. In fact these roots are critical points of $G$ and the quartic limit identifies them as the two outer ones. Also $\widehat G(0)=O(\delta^4)$.

At $z=0$ the time equation for $G$ directly gives $2H_0+60M_0=o(|M_0|+|H_0|)$ after dividing by $\lambda^2$, since $P=-M$ there. For the moving evaluation the correction from the spatial derivative involves $M_0 H_0$, and the other error estimates are as above. Thus $H_0=30\delta^2+o(\delta^2)$. Integration between the two roots gives the same nonzero limit $-8/5$ after division by $30\delta^5$. The linear term of $\widehat H$ is now bounded rather than small, but the odd part of $\widehat M(v+\delta w)$ is $o(\delta^3)$ by the vanishing linear term and the midpoint estimate. This is again a contradiction.

## Counting at the first ramification

Until the first jump, the count through exponent $b$ is at most $b+O(d)$ on the integral grid. Once an orbit has at most one point per disk, remaining cost is at most $b$ by [06](../orbits/PROOF.md). If the grid jumps to $f$ with child weight $n$, all later grids are at most $fn\le m$ for incoming weight $m$. Thus at additional cost $\Delta\le b$ the count is at most $b+m\Delta+O(d)\le mb+\Delta+O(d)$. Here and below a weight drop costs at most one off-grid position.

For entry to grid two with just a mixed pair, the count in [the general bound](BOUND.md#4-the-rest-of-the-tree) gives coefficient one, since $f/2=1$, incoming child weight is at most three and the two-point cap holds. A same-sign pair alone in degree five has child weight one. The cost after entry is at most $b+2(\gamma-b)\le 2b$ more than entry cost $c$, by truncating the product at the separation order, when at most one point remains. The count is at most $b+2\Delta+O(d)\le c+\Delta+O(d)$ since the incoming weight before the two-pair split is at least three. Indeed just below $b$ there are four equal-sign points and any other points in that disk only increase the product weight. The coefficient of lowest order comes from the residue sum and gives at least weight three.

For a triple, entry weight is exactly two. The three positions separate at $\gamma$ into a symmetric pair and its midpoint. Until then the incoming weight stays two, because the net residue is nonzero, and every child continuing the cluster is at its common center. At the split the signed critical numerator is proportional to $X^2+1$ in coordinates with leading positions $-1,0,1$. The two critical directions are simple. The remaining cost is at most $\gamma$ by the product estimate there. Hence
$$
 H\le b+2(\gamma-b)+4\gamma+O(d)=6\gamma-b+O(d).
$$
The least integral Bézout exponent satisfies
$$
 B\ge 4\gamma+E,\quad E=\sum_{\text{outside triple}}\nu(\text{distance to triple}) .
$$
Indeed at the three roots of $P$ the values of the cofactor of $Q$ are $h^B/(\pm P')$, using the residue signs. Their second divided difference must be integral. Its leading coefficient after factoring the outside product is proportional to $1/4-1+1/4\ne0$ from the three positions. The order is $B-E-4\gamma$. This also proves the assertion with a common unit. A path ending before the split has no larger depth than one continued to the split.

For $d=6$ we have $E\ge3b$ from the conjugate triple, and $2\gamma\le3b-\beta$, so $H\le B+O(d)$. For $d=5$ the divided difference gives $H\le 3B/2+O(d)$, and [the construction](TRIPLES.md) makes this coefficient sharp as a supremum over fixed fields. These conclusions use the least Bézout exponent, not the cheaper valuation cap.
