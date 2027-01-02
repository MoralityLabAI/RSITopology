# Fixed rational fields with rates one and three

The times, spatial coordinate and first jet are those of [07](../fixed/README.md). All limiting statements below use the least global integral Bézout exponent. The proofs also work locally at zero. We use the [contact count](FAN.md) for lower bounds. Write $H_j=\exp(yD^2+tD^3)x^j$.

## A rate-one control at every $d\ge3$

Take $m=d+1$, $f=(H_m+H_{m+1})(x,-y,t)$, $\psi=1/f$. These are the adjoint heat solutions of [06](../orbits/KP.md). For every regular arc the coefficient is at most one. Indeed no ramified orbit can contain a pair in every disk. At the first scale a single leading location would require multiplicity at least four, impossible by the order-three heat Euler equation. Two leading locations force $T=0$ and simple roots. Three locations require nonzero repeated roots of $H_m(X,0,T)$.

To exclude the last possibility, write $m=3l+r$ with $0\le r<3$. Up to a constant and a factor $X^r$ the polynomial is obtained from $(1+v)^l$ by multiplying its coefficient of $v^i$ by
$$
 1/((\alpha)_i(\beta)_i),\qquad v=X^3/(27T).
$$
Here $\alpha,\beta$ are the two entries other than 1 in $(r+1,r+2,r+3)/3$. The rising-factorial multiplier $1/(\alpha)_i$ preserves negative real roots. It is the coefficientwise limit of
$N^{-i}\prod_{k=0}^{N-1}(1+i/(\alpha+k))$.
Each factor is the operator $1+v\partial_v/(\alpha+k)$, preserving the property by interlacing (differentiate $s^{\alpha+k}P(-s)$ on the positive half-line). No root tends to zero or infinity in the limit because both end coefficients stay nonzero. For strict simplicity reserve the first $l$ factors and apply them after taking the limit in the rest. Each application decreases every repeated multiplicity by one and inserts only simple interlacing roots. This proves the exclusion. At the first grid jump from one, the [sparse disk bound](../orbits/PROOF.md) and the grid count give $H\le B+O(d)$.

For the lower bound take $t=s^3,-y=s^2Y$. In $x=sX$ the scaled polynomial is $H_m(X,Y,1)+s H_{m+1}(X,Y,1)$. The discriminant at $s=0$ has degree $m(m-1)/2$ in $Y$ by scaling and simplicity on the pure second-flow slice. Each multiple root at fixed $Y$ is exactly double by the Euler equation, and transverse because $\partial_Y H_m=H_m''\ne0$ there. Thus the order of the discriminant at $Y=0$ is at most $\lfloor m/2\rfloor$, by the local splitting of each double root. Choose a nonzero discriminant value $Y_0$ (a nonzero root of that polynomial). The double root and critical parameter lift analytically to $X_*(s),Y_*(s)$. The spatial center $sX_*(s)$ is nonzero as a germ. If $X_*(0)=0$, the recurrence
$m H_m=XH_m'+2YH_m''+3H_m'''$
gives $H_m'''=-2Y_0 H_m''/3\ne0$ there. Also $H_{m+1}=XH_m+2YH_m'+3H_m''$ and $H_{m+1}'=(m+1)H_m$, so implicit differentiation gives $Y_*'(0)=-3$ and $X_*'(0)\ne0$.

Use $s=h$, $Y=Y_*(h)+h^L$. The chosen critical value has order $L+O_m(1)$ and the critical root is simple in the scaled derivative. The two pencil elements $f_x$ and $f_x+f$ therefore have roots sharing this center to order $L+O_m(1)$. The nonzero first term of the center yields at least $L-O_m(1)$ edges after generic invertible parameter change. Any other limiting double root has an analytic critical-parameter germ either identical to the selected one or separated at bounded order. Its splitting costs at most $L/2+O_m(1)$ in root displacement order. Remote roots are simple. The inverse of $-f_x$ modulo $f$ has interpolation denominators $-f_x(\rho)^2$ so $B\le L+O_m(1)$. This proves sharpness for this field. In particular, even at $d=7$, the multiplicity does not determine the optimum of an individual field.

## Three sheets for each $d\ge7$

Use [fields.py](fields.py) with the bilinear primitive $\Omega(u,v)$ of [the triple example](TRIPLES.md), where $u$ is a free seed and $v$ an adjoint free seed. For $p=H_r+H_{r+1}$ put
$$
 u=p_x,\quad v=p(x,-y,t),\qquad f=\Omega(u,v).
$$
Then $f(x,0,t)=p(x,0,t)^2$, since both the $x$ and $t$ derivatives agree and the integration constants agree at the origin. The two types of wave numerator are
$$
 g=u,\qquad g=w f-u\,\Omega(w,v)
$$
for a free seed $w$. The equations can be verified by the three primitive derivatives. For instance $u/f$ solves the dressed equations, and on substituting $w-(u/f)\Omega(w,v)$ the free residuals vanish and the cross terms cancel using $f_x=2uv$. The same differentiation gives the KP bilinear equation for $f$. These fields have genuine transverse dependence since at a simple root of $p$ on the square slice $f_y=-f_{xx}\ne0$.

The following finite seeds are tested directly in all three variables, including both wave equations. For the two-seed rows form the matrix $\Omega_{ij}=\Omega((p_i)_x,p_j(x,-y,t))$, put $f=\det\Omega$ and $G=\mathrm{adj}(\Omega)((p_i)_x)_i$. At $y=0$, $\Omega+\Omega^t=2pp^t$ gives the square of $(\Omega_{12}-\Omega_{21})/2$. The [exact records](fields.json) include each square root and the leading center coefficients.

| $d$ | Data | $g$ | Orders |
|---|---|---|---|
| 7, 10, 13 | $r=3,4,5$ respectively | $u$ | $(2r,r-1)$ |
| 8, 9 | $p_1=x,p_2=H_2+H_4$ | $G_1+G_2,\ G_1$ respectively | $(6,3),(6,4)$ |
| 11 | $p_1=x,p_2=H_3+H_4$ | $G_1+G_2$ | $(8,4)$ |
| $d\ge12$, $d\ne13$ | $r=3,\ k=d-11$ | $w f-u\Omega(w,v)$ | $(6,6+k)$ |

For the last row choose a generic finite combination of $H_i$ starting with $i=k$. The leading coefficient from $H_k$ at zero times is $1-6/(k+4)$, nonzero because $k\ne2$. We require $g(x,0,t)$ squarefree and disjoint from the square root as polynomials over $\mathbb C(t)$. Here is an effective existence argument. At $t=1,y=0$ the polynomial $p$ is squarefree. At any fixed $x$, the three functionals on seeds $w\mapsto(w,w_x,\Omega(w,v))$ have rank three even after discarding all $i<k$. Indeed using the exponential seed $e^{xz+yz^2+tz^3}$, the third generating function at this slice is
$$
 2e^{xz+z^3}\sum_{j=0}^4(-1)^j p^{(j)}(x,0,1)/z^{j+1}
 -2\sum_{j=0}^4(-1)^j p^{(j)}(0,0,0)/z^{j+1}.
$$
This follows by the primitive identities and integration by parts. A linear dependence would make the corresponding exponential times a nonzero Laurent polynomial rational, impossible. The minors are polynomials in $x$ with no common zero, so a finite number already suffice by the univariate gcd algorithm. Away from $p=0$, the functionals $g,g_x$ have rank two since $g_x=w_xp^2-u_x\Omega(w,v)$ there. The incidence of a double root therefore has dimension at most seed-space dimension minus one. At the finitely many roots of $p$ avoid the hyperplanes $\Omega(w,v)=0$. Also keep both end coefficients of the seed nonzero, choosing top degree above two. This gives constant nonzero spatial leading coefficients. One can enumerate rational choices and stop at the first successful squarefree test. The explicit three-term choices in the code were checked through $d=15$. For larger $d$ use this selection argument.

## Why the rate is three on these paths

Write $p_0$ for the relevant square root on $y=0$. In every row $p_0 g(x,0,t)$ is squarefree over $\mathbb C(t)$, $f_y=-f_{xx}$ at these double roots, and at least one root of $p_0$ has all three residue classes on a cubic cover. The first two properties follow by direct substitution for the finite cases and the argument above for the general row. For the third, use the exact Taylor starts in [fields.json](fields.json), setting $t=Tz^3$, $h=z^3$. All higher $d$ in the last row use the same $p_0$ as seven. The selected scaled root is simple, so each Taylor start lifts.

Let $y=h^L$ with $L$ sufficiently large. Each double root of $f$ splits with displacement of order $L/2+O(1)$, since the coefficient of $y$ and the second spatial derivative are nonzero over the coefficient field. All other intercluster and simple-root contacts have bounded order. In particular $P=fg$ is squarefree on the punctured arc, with $Q=fg_x-gf_x=\pm P'$ at its roots. The interpolation denominators of the inverse of $Q$ modulo $P$ are $\pm P'(\rho)^2$. Thus $B\le L+O(1)$.

On the square slice each selected double root is a simple root of $Q$ with nonzero second derivative of $f$ and nonzero $g$ over the Puiseux field. For $y=h^L$ this root moves by order at least $L-O(1)$, and the value of $P$ there has order $L+O(1)$. The root of $Q+P$ moves from it by order $L+O(1)$ by the simple-root expansion. Terms beyond first order in $y$ are harmless here. For instance the implicit expansions converge for $|y|<c|h|^N$ for some fixed $N$ by clearing the bounded-order derivative loss in the implicit equation. Equivalently use valuation-ring Newton lifting. This proves $B\ge L-O(1)$ by evaluation, and yields contact volume at least $3L-O(1)$ from the three live classes. Generic $h\mapsto h/(1-\lambda h)$ realizes the count without changing the field. There is only one terminal turn on each long branch. Extra translations do not increase its flux.

On the selected chain the depth is $3L+O(1)$. The upper bounds for **all** regular arcs in [BOUND.md](BOUND.md) and [QUARTETS.md](QUARTETS.md) give sharpness through $d=13$. For larger $d$ these examples prove a lower bound. The exact finite [chain receipts](chains.json) use $\lambda=2$ in the time parameter alone. The transverse parameter is unchanged for those samples. Each edge gives exponent, cumulative cost, center (null at termination) and exclusive turns. The Bézout calculation in [chains.py](chains.py) reduces the Sylvester rows over the parameter valuation ring. Dividing a row and its right side by the common parameter power and eliminating constant pivots ends with a matrix invertible modulo $h$. Its inverse preserves the least coefficient order. Unit spatial leading coefficients permit reduction to these bounded cofactor degrees, proving minimality independently of the edge count.
